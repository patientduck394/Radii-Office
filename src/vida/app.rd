# radix: js strict wrap
# Vida, part 3: the editor. Media bin, preview with on-canvas handles, transport, timeline, inspector with keyframes, export and files.
V = window.Vida
clamp = V.clamp
esc = V.esc
def $(id):
    return document.getElementById(id)
def el(t, c, h):
    e = document.createElement(t)
    if c:
        e.className = c
    if h != None:
        e.innerHTML = h
    return e
def fmt(t):
    t = Math.max(0, t)
    m = Math.floor(t / 60)
    s = Math.floor(t % 60)
    cs = Math.floor(t * 100 % 100)
    return String(m).padStart(2, "0") + ":" + String(s).padStart(2, "0") + "." + String(cs).padStart(2, "0")
def r2(v):
    return Math.round(v * 100) / 100
toastT = 0
def toast(m):
    t = $("toast")
    t.textContent = m
    t.classList.add("on")
    clearTimeout(toastT)
    def later_2():
        return t.classList.remove("on")
    toastT = setTimeout(later_2, 2400)
def each_e(e):
    e.innerHTML = V.icon(e.dataset.i)
document.querySelectorAll("[data-i]").forEach(each_e)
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
def P():
    return V.proj
def selClip():
    return V.clipOf(sel) if sel else None
cv = $("cv")
cx = cv.getContext("2d")
# ---------- redraw plumbing ----------
rf = 0
def requestRender():
    if rf:
        return
    def frame_2():
        rf = 0
        renderNow()
    rf = requestAnimationFrame(frame_2)
if window.KDText:
    def on_ready_fn():
        return requestRender()
    KDText.onReady(on_ready_fn)
# a Keydown text picture finished: show it
if window.RadiiFonts:
    def on_change_fn():
        try:
            renderNow()
            if typeof(renderInspector) == "function":
                renderInspector()
        except Exception as e:
            pass
    RadiiFonts.onChange(on_change_fn)
def renderNow():
    V.drawFrame(cx, T)
    drawOverlay()
    updateTime()
V.onSeeked = requestRender
snapTm = 0
def commitSoon():
    V.autosave()
    clearTimeout(snapTm)
    def later_3():
        return V.snap()
    snapTm = setTimeout(later_3, 350)
def commit():
    V.autosave()
    V.snap()
def on_hist():
    $("undo").disabled = V.histI <= 0
    $("redo").disabled = V.histI >= V.hist.length - 1
V.onHist = on_hist
def on_change():
    if sel and not selClip():
        sel = None
    V.prefetchSound()
    sizeStage()
    buildKfPick()
    buildTimeline()
    renderInspector()
    renderLeft()
    renderNow()
    V.autosave()
V.onChange = on_change
# ---------- the stage ----------
def isFull():
    return document.fullscreenElement == $("viewport") or document.webkitFullscreenElement == $("viewport") or $("viewport").classList.contains("pfs")
def stageScale():
    vp = $("viewport")
    if isFull():
        return Math.max(0.05, Math.min(vp.clientWidth / P().w, vp.clientHeight / P().h))
    fit = Math.min((vp.clientWidth - 36) / P().w, (vp.clientHeight - 36) / P().h)
    return Math.max(0.05, fit if vzoom == None else fit * vzoom)
def sizeStage():
    p = P()
    if cv.width != p.w or cv.height != p.h:
        cv.width = p.w
        cv.height = p.h
    s = stageScale()
    w = $("stagewrap")
    w.style.width = Math.round(p.w * s) + "px"
    w.style.height = Math.round(p.h * s) + "px"
    $("vzoom").textContent = "Fit" if vzoom == None else Math.round(s * 100) + "%"
    w.style.transform = "translate(-50%,-50%)" if isFull() else "translate(-50%,-50%) translate(" + Math.round(panX) + "px," + Math.round(panY) + "px)"
def fn_2():
    sizeStage()
    drawOverlay()
ResizeObserver(fn_2).observe($("viewport"))
# ---------- the camera: move around, zoom to the cursor, jump to a spot (this changes what you see, never the video) ----------
ZMIN = 0.05
ZMAX = 16
def fitScale():
    vp = $("viewport")
    return Math.min((vp.clientWidth - 36) / P().w, (vp.clientHeight - 36) / P().h)
def applyView():
    sizeStage()
    drawOverlay()
    readout()
# zoom to a new level, keeping the spot under (mx, my) (measured from the middle of the preview area) where it is
def zoomTo(z, mx, my):
    fit = fitScale()
    old = 1 if vzoom == None else vzoom
    nz = clamp(z, ZMIN, ZMAX)
    k = nz / old
    panX = mx - (mx - panX) * k
    panY = my - (my - panY) * k
    vzoom = nz
    if Math.abs(nz - 1) < 1e-6 and Math.abs(panX) < 1 and Math.abs(panY) < 1:
        vzoom = None
    applyView()
def zoomBy(f, ev):
    vp = $("viewport").getBoundingClientRect()
    zoomTo((1 if vzoom == None else vzoom) * f, ev.clientX - vp.left - vp.width / 2 if ev else 0, ev.clientY - vp.top - vp.height / 2 if ev else 0)
def viewFit():
    vzoom = None
    panX = panY = 0
    applyView()
def viewActual():
    vzoom = 1 / fitScale()
    panX = panY = 0
    applyView()
# one video pixel per screen pixel
def viewCenter():
    panX = panY = 0
    applyView()
# jump straight to a spot, in video pixels from the top left corner (the middle of the picture is width/2, height/2)
def goTo(x, y, z):
    if z:
        vzoom = clamp(z, ZMIN, ZMAX)
    s = stageScale()
    panX = -(x - P().w / 2) * s
    panY = -(y - P().h / 2) * s
    applyView()
def viewToSel():
    c = selClip()
    if not c:
        toast("Pick a clip first!")
        return
    b = boxOf(c)
    fit = fitScale()
    vp = $("viewport")
    need = Math.min(vp.clientWidth * 0.8 / Math.max(40, b.w * kx(b)), vp.clientHeight * 0.8 / Math.max(40, b.h * ky(b)))
    goTo(b.x, b.y, clamp(need / fit, ZMIN, ZMAX))
def onclick_2():
    return zoomBy(1.25)
$("vzoomin").onclick = onclick_2
def onclick_3():
    return zoomBy(1 / 1.25)
$("vzoomout").onclick = onclick_3
$("vzoom").onclick = viewFit
# the hand, zoom to the picked clip and actual size still work with the H, F and 1 keys
def setHand(on):
    handOn = on
    hb = $("vhand")
    if hb:
        hb.classList.toggle("on", on)
    $("viewport").classList.toggle("handing", on)
# wheel or two finger swipe moves around; Ctrl (or a pinch) zooms to the cursor; Shift swaps the swipe direction
def on_wheel(e):
    if e.target.closest and e.target.closest("input,select,textarea"):
        return
    e.preventDefault()
    if e.ctrlKey or e.metaKey:
        zoomBy(Math.exp(-e.deltaY * (0.05 if e.deltaMode else 0.0025)), e)
        return
    k = 16 if e.deltaMode == 1 else 1
    dx = e.deltaX * k
    dy = e.deltaY * k
    if e.shiftKey and not dx:
        dx = dy
        dy = 0
    panX -= dx
    panY -= dy
    applyView()
$("viewport").addEventListener("wheel", on_wheel, {"passive": False})
# drag to move: the Hand tool, the middle mouse button, or any drag on the empty area around the picture
def on_pointerdown(e):
    if exporting or tool:
        return
    empty = e.target == $("viewport")
    mid = e.button == 1
    if not (mid or e.button == 0 and (handOn or empty)):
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
    def mv(ev):
        panX = p0[0] + ev.clientX - x0
        panY = p0[1] + ev.clientY - y0
        applyView()
    def up():
        vp.classList.remove("panning")
        vp.removeEventListener("pointermove", mv)
        vp.removeEventListener("pointerup", up)
        vp.removeEventListener("pointercancel", up)
    vp.addEventListener("pointermove", mv)
    vp.addEventListener("pointerup", up)
    vp.addEventListener("pointercancel", up)
$("viewport").addEventListener("pointerdown", on_pointerdown, True)
def on_dblclick(e):
    if e.target == $("viewport"):
        viewFit()
$("viewport").addEventListener("dblclick", on_dblclick)
# where the pointer is, in video pixels (so far away spots can be read off exactly)
def readout(ev):
    r = cv.getBoundingClientRect()
    if ev:
        s = r.width / P().w
        $("vpos").textContent = Math.round((ev.clientX - r.left) / s) + ", " + Math.round((ev.clientY - r.top) / s) + " px"
    elif not $("vpos").textContent:
        $("vpos").textContent = "0, 0 px"
$("viewport").addEventListener("pointermove", readout)
$("vpos").title = "Where the pointer is on the video, in pixels. Click to jump somewhere!"
def onclick_4():
    v = prompt("Jump to a spot: x, y and optionally a zoom in percent (like 1200, 300, 200)", Math.round(P().w / 2) + ", " + Math.round(P().h / 2))
    if not v:
        return
    def keep_q(q):
        return Number.isFinite(q)
    const n = v.split(regex(r"[ ,]+", "")).map(Number).filter(keep_q)
    if n.length < 2:
        toast("Type two numbers, like 1200, 300!")
        return
    goTo(n[0], n[1], n[2] / 100 / fitScale() * 1 if n[2] else 0)
$("vpos").onclick = onclick_4
# ---------- on-canvas selection: move, scale and rotate with handles ----------
def kx(b):
    return b.sc * (1 if b.sx == None else b.sx)
def ky(b):
    return b.sc * (1 if b.sy == None else b.sy)
# how much the box is stretched across and down
def boxOf(c):
    b = c._b
    if not b or T < c.start or T >= c.start + c.dur:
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
    if not c or exporting:
        return
    b = boxOf(c)
    if not b:
        return
    if V.cropEdit == c.id:
        drawCropOverlay(ov, c, b)
        return
    s = stageScale()
    w = b.w * kx(b) * s
    h = b.h * ky(b) * s
    d = el("div", "selbox")
    d.style.cssText = "left:" + (b.x * s - w / 2) + "px;top:" + (b.y * s - h / 2) + "px;width:" + w + "px;height:" + h + "px;transform:rotate(" + b.rot + "deg)"
    def each_2([k, px, py]):
        hd = el("i", "hd " + k)
        hd.dataset.h = k
        hd.style.cssText = "left:" + px * 100 + "%;top:" + py * 100 + "%"
        d.appendChild(hd)
    [["nw", 0, 0], ["ne", 1, 0], ["sw", 0, 1], ["se", 1, 1], ["n", 0.5, 0], ["s", 0.5, 1], ["w", 0, 0.5], ["e", 1, 0.5]].forEach(each_2)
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
    fw = b.w / (1 - cp.l - cp.r)
    fh = b.h / (1 - cp.t - cp.b)
    a = b.rot * Math.PI / 180
    ox = (cp.l - cp.r) / 2 * fw * kx(b)
    oy = (cp.t - cp.b) / 2 * fh * ky(b)
    return {"x": b.x - (ox * Math.cos(a) - oy * Math.sin(a)), "y": b.y - (ox * Math.sin(a) + oy * Math.cos(a)), "w": fw, "h": fh, "rot": b.rot, "kx": kx(b), "ky": ky(b)}
def drawCropOverlay(ov, c, b):
    s = stageScale()
    F = fullBoxOf(c, b)
    cp = V.cropOf(c) or {"l": 0, "t": 0, "r": 0, "b": 0}
    w = F.w * F.kx * s
    h = F.h * F.ky * s
    d = el("div", "selbox cropfull")
    d.style.cssText = "left:" + (F.x * s - w / 2) + "px;top:" + (F.y * s - h / 2) + "px;width:" + w + "px;height:" + h + "px;transform:rotate(" + F.rot + "deg)"
    k = el("div", "croprect")
    k.style.cssText = "left:" + cp.l * 100 + "%;top:" + cp.t * 100 + "%;right:" + cp.r * 100 + "%;bottom:" + cp.b * 100 + "%"
    d.appendChild(k)
    def each_3([n, px, py]):
        hd = el("i", "hd " + n + " crophd")
        hd.dataset.h = "c:" + n
        hd.style.cssText = "left:" + px * 100 + "%;top:" + py * 100 + "%"
        k.appendChild(hd)
    [["nw", 0, 0], ["ne", 1, 0], ["sw", 0, 1], ["se", 1, 1], ["n", 0.5, 0], ["s", 0.5, 1], ["w", 0, 0.5], ["e", 1, 0.5]].forEach(each_3)
    d.style.pointerEvents = "none"
    ov.appendChild(d)
def hitClip(px, py):
    # px, py in canvas pixels; the top-most clip under the point
    p = P()
    cfor let ti = 0; ti < p.tracks.length; ti += 1:
        if p.tracks[ti].hidden or p.tracks[ti].locked:
            continue
        def keep_c(c):
            return c.track == ti and c.type != "audio" and T >= c.start and T < c.start + c.dur and c._b
        list = p.clips.filter(keep_c)
        cfor let i = list.length - 1; i >= 0; i -= 1:
            const c = list[i]
            b = c._b
            a = -b.rot * Math.PI / 180
            dx = px - b.x
            dy = py - b.y
            lx = (dx * Math.cos(a) - dy * Math.sin(a)) / Math.max(1e-3, kx(b))
            ly = (dx * Math.sin(a) + dy * Math.cos(a)) / Math.max(1e-3, ky(b))
            if Math.abs(lx) <= b.w / 2 and Math.abs(ly) <= b.h / 2:
                return c
    return None
drag = None
# dragging a side handle stretches the clip one way only (Scale X or Scale Y)
def stretchDrag(c, b, h, px, py):
    axis = "x" if h == "w" or h == "e" else "y"
    a = b.rot * Math.PI / 180
    ux = Math.cos(a) if axis == "x" else -Math.sin(a)
    uy = Math.sin(a) if axis == "x" else Math.cos(a)
    return {"kind": "sxy", "c": c, "axis": axis, "d0": Math.abs((px - b.x) * ux + (py - b.y) * uy), "s0": V.valueAt(c, "sx" if axis == "x" else "sy", T - c.start)}
# a new speed stretches or shrinks the clip so it shows the same piece of film. At 0 (a frozen frame) there is no such length, so it goes back to the length at normal speed
def setSpeed(c, v):
    if v == c.speed:
        return
    if c.speed > 0:
        c.film = c.dur * c.speed
    film = c.film or c.dur
    c.dur = film / v if v > 0 else film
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
        c.hp = 0 if v <= V.FILTER_MIN else v
    elif prop == "lp":
        c.lp = 0 if v >= V.FILTER_MAX else v
    elif prop == "vol" or prop == "round":
        c[prop] = v
    elif (prop == "w" or prop == "h") and c.shape:
        c.shape[prop] = Math.max(2, v)
    else:
        c.p[prop] = v
# ---------- full screen: just the picture on black, with a small bar that hides itself ----------
fsHide = 0
def fsShow():
    b = $("fsbar")
    b.classList.add("show")
    $("viewport").style.cursor = ""
    clearTimeout(fsHide)
    def later_4():
        if playing:
            b.classList.remove("show")
            $("viewport").style.cursor = "none"
    fsHide = setTimeout(later_4, 2500)
def toggleFull():
    vp = $("viewport")
    if vp.classList.contains("pfs"):
        vp.classList.remove("pfs")
        onFull()
        return
    if document.fullscreenElement == vp or document.webkitFullscreenElement == vp:
        (document.exitFullscreen or document.webkitExitFullscreen).call(document)
        return
    if V.cropEdit:
        V.cropEdit = None
        renderInspector()
    # when the browser does not allow real full screen (for example inside another page), the preview fills the window instead
    def fallback():
        vp.classList.add("pfs")
        onFull()
    rq = vp.requestFullscreen or vp.webkitRequestFullscreen
    if not rq:
        fallback()
        return
    try:
        r = rq.call(vp)
        if r and r.catch:
            r.catch(fallback)
    except Exception as e:
        fallback()
def on_keydown(e):
    if e.key == "Escape" and $("viewport").classList.contains("pfs"):
        e.stopPropagation()
        toggleFull()
document.addEventListener("keydown", on_keydown, True)
def onFull():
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
def onclick_5(e):
    e.stopPropagation()
    pause() if playing else play()
    fsShow()
$("fsplay").onclick = onclick_5
def on_input():
    seek(parseFloat($("fsseek").value))
    fsShow()
$("fsseek").addEventListener("input", on_input)
def on_mousemove():
    if isFull():
        fsShow()
$("viewport").addEventListener("mousemove", on_mousemove)
def on_pointerdown_2(e):
    if not isFull():
        return
    e.stopImmediatePropagation()
    e.preventDefault()
    pause() if playing else play()
    fsShow()
$("ov").addEventListener("pointerdown", on_pointerdown_2, True)
def on_keydown_2(e):
    if e.shiftKey and (e.key == "F" or e.key == "f") and not regex(r"INPUT|TEXTAREA|SELECT", "").test((e.target or {}).tagName or ""):
        e.preventDefault()
        toggleFull()
document.addEventListener("keydown", on_keydown_2)
def on_pointerdown_3(e):
    if e.button != 0 or exporting:
        return
    r = cv.getBoundingClientRect()
    s = r.width / P().w
    px = (e.clientX - r.left) / s
    py = (e.clientY - r.top) / s
    h = e.target.dataset and e.target.dataset.h
    c = selClip()
    if h and h.startsWith("c:") and c and c._b:
        $("ov").setPointerCapture(e.pointerId)
        drag = {"kind": "crop", "c": c, "edge": h.slice(2), "F": fullBoxOf(c, c._b), "k0": Object.assign({"l": 0, "t": 0, "r": 0, "b": 0}, c.crop)}
        return
    if h and c and c._b:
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
    if c and c._b and V.cropEdit != c.id:
        def fn_lx(lx, ly):
            X = b.x + lx * Math.cos(a) - ly * Math.sin(a)
            Y = b.y + lx * Math.sin(a) + ly * Math.cos(a)
            return Math.hypot(px - X, py - Y) < 14 / s
        const b = c._b
        a = b.rot * Math.PI / 180
        hw = b.w * kx(b) / 2
        hh = b.h * ky(b) / 2
        near = fn_lx
        if near(0, -hh - 26 / s):
            $("ov").setPointerCapture(e.pointerId)
            drag = {"kind": "rot", "c": c, "a0": Math.atan2(py - b.y, px - b.x), "r0": V.valueAt(c, "rot", T - c.start)}
            return
        for k, lx, ly in [["w", -hw, 0], ["e", hw, 0], ["n", 0, -hh], ["s", 0, hh]]:
            if near(lx, ly):
                $("ov").setPointerCapture(e.pointerId)
                drag = stretchDrag(c, b, k, px, py)
                return
        if near(-hw, -hh) or near(hw, -hh) or near(-hw, hh) or near(hw, hh):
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
$("ov").addEventListener("pointerdown", on_pointerdown_3)
def on_pointermove(e):
    if not drag:
        return
    r = cv.getBoundingClientRect()
    s = r.width / P().w
    px = (e.clientX - r.left) / s
    py = (e.clientY - r.top) / s
    c = drag.c
    if drag.kind == "move":
        nx = drag.x0 + px - drag.px
        ny = drag.y0 + py - drag.py
        tol = 8 / s
        if Math.abs(nx - P().w / 2) < tol:
            nx = P().w / 2
        if Math.abs(ny - P().h / 2) < tol:
            ny = P().h / 2
        setProp(c, "x", Math.round(nx))
        setProp(c, "y", Math.round(ny))
        drag.moved = True
    elif drag.kind == "crop":
        F = drag.F
        const a = -F.rot * Math.PI / 180
        dx = px - F.x
        dy = py - F.y
        lx = (dx * Math.cos(a) - dy * Math.sin(a)) / F.kx / F.w + 0.5
        ly = (dx * Math.sin(a) + dy * Math.cos(a)) / F.ky / F.h + 0.5
        k = c.crop or (c.crop := {"l": 0, "t": 0, "r": 0, "b": 0})
        ed = drag.edge
        g = 0.05
        if ed.includes("w"):
            k.l = clamp(lx, 0, 1 - k.r - g)
        if ed.includes("e"):
            k.r = clamp(1 - lx, 0, 1 - k.l - g)
        if ed.includes("n"):
            k.t = clamp(ly, 0, 1 - k.b - g)
        if ed.includes("s"):
            k.b = clamp(1 - ly, 0, 1 - k.t - g)
        if e.shiftKey and ed.length == 2:
            # keep the shape it had
            pass
        renderNow()
        drawOverlay()
        return
    elif drag.kind == "sxy":
        const b = c._b
        const a = b.rot * Math.PI / 180
        ux = Math.cos(a) if drag.axis == "x" else -Math.sin(a)
        uy = Math.sin(a) if drag.axis == "x" else Math.cos(a)
        now = Math.abs((px - b.x) * ux + (py - b.y) * uy)
        setProp(c, "sx" if drag.axis == "x" else "sy", r2(clamp(drag.s0 * now / Math.max(1, drag.d0), 0.02, 40)))
    elif drag.kind == "sc":
        const b = c._b
        setProp(c, "sc", r2(clamp(drag.s0 * Math.hypot(px - b.x, py - b.y) / Math.max(1, drag.d0), 0.02, 40)))
    else:
        const b = c._b
        rot = drag.r0 + (Math.atan2(py - b.y, px - b.x) - drag.a0) * 180 / Math.PI
        if e.shiftKey:
            rot = Math.round(rot / 15) * 15
        setProp(c, "rot", Math.round(rot))
    renderNow()
    refreshInspectorValues()
$("ov").addEventListener("pointermove", on_pointermove)
def endDrag():
    if not drag:
        return
    drag = None
    commit()
    buildTimeline()
    renderInspector()
$("ov").addEventListener("pointerup", endDrag)
$("ov").addEventListener("pointercancel", endDrag)
# ---------- effects: add them from the FX tab, shape them in the Inspector ----------
def addFx(type):
    c = selClip()
    if not c or c.type == "audio":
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
    def each_f(f, i):
        if V.FX[f.type]:
            s.appendChild(fxCard(c, f, i))
    list.forEach(each_f)
    add = el("button", "btn", V.icon("fx_glow") + "Add an effect")
    def onclick_6():
        ltab = "fx"
        def each_x(x):
            return x.classList.toggle("on", x.dataset.t == "fx")
        document.querySelectorAll("#ltabs button").forEach(each_x)
        renderLeft()
    add.onclick = onclick_6
    s.appendChild(add)
    rbody.appendChild(s)
def fxCard(c, f, i):
    d = V.FX[f.type]
    card = el("div", "fxc" + (" off" if f.on == False else ""))
    head = el("div", "fxh")
    head.appendChild(el("span", "fxi", V.icon(d.icon)))
    head.appendChild(el("b", "", d.name))
    head.appendChild(el("span", "sp"))
    on = el("input")
    on.type = "checkbox"
    on.checked = f.on != False
    on.title = "Turn this effect on or off"
    def onchange_2():
        f.on = on.checked
        card.classList.toggle("off", not f.on)
        commit()
        renderNow()
    on.onchange = onchange_2
    head.appendChild(on)
    def mv(dir):
        def fn_3():
            j = i + dir
            if j < 0 or j >= c.fxs.length:
                return
            js(r"""[c.fxs[i], c.fxs[j]] = [c.fxs[j], c.fxs[i]];""")
            commit()
            renderInspector()
            renderNow()
        return fn_3
    ub = el("button", "ib", V.icon("down"))
    ub.style.transform = "rotate(180deg)"
    ub.title = "Run earlier"
    ub.onclick = mv(-1)
    db = el("button", "ib", V.icon("down"))
    db.title = "Run later"
    db.onclick = mv(1)
    xb = el("button", "ib", V.icon("x"))
    xb.title = "Remove this effect"
    def onclick_7():
        c.fxs.splice(i, 1)
        commit()
        renderInspector()
        renderNow()
    xb.onclick = onclick_7
    head.append(ub, db, xb)
    card.appendChild(head)
    card.appendChild(el("p", "note fxd", d.desc))
    def each_p(p):
        if p.when and not p.when(f):
            return
        if p.kind == "num":
            def num_fn_x(x):
                f[p.k] = clamp(x, p.min, p.max)
                s2.value = f[p.k]
                touchC()
            def sld_fn_x(x):
                f[p.k] = x
                n.value = r2(x)
                touchC()
            const n = num(r2(f[p.k]), num_fn_x, {"step": p.step})
            s2 = sld(f[p.k], p.min, p.max, p.step, sld_fn_x)
            n.classList.add("num")
            w = el("div", "ctl")
            w.append(s2, n)
            card.appendChild(fr(p.label, w))
        elif p.kind == "color":
            const i2 = el("input")
            i2.type = "color"
            i2.value = f[p.k]
            def oninput_2():
                f[p.k] = i2.value
                touchC()
            i2.oninput = oninput_2
            card.appendChild(fr(p.label, i2))
        elif p.kind == "bool":
            const i2 = el("input")
            i2.type = "checkbox"
            i2.checked = not not f[p.k]
            def onchange_3():
                f[p.k] = i2.checked
                touchC()
                def any_q(q):
                    return q.when
                if d.ps.some(any_q):
                    renderInspector()
            i2.onchange = onchange_3
            card.appendChild(fr(p.label, i2))
        elif p.kind == "choice":
            def sel2_fn_v(v):
                if p.k == "unit" and f.type == "punch":
                    if v == "sec" and f.unit != "sec":
                        f.every = Math.max(0.1, Math.min(10, Math.round(60 / (f.bpm or 120) * 100) / 100))
                    elif v != "sec" and f.unit == "sec":
                        f.bpm = Math.max(6, Math.min(600, Math.round(60 / (f.every or 0.5))))
                if p.k == "unit" and (f.type == "wiggle" or f.type == "flip"):
                    lo = 6 if f.type == "flip" else 18
                    if v == "sec" and f.unit != "sec":
                        f.speed = Math.round((f.bpm or (90 if f.type == "flip" else 107)) / 60 * 100) / 100
                    elif v != "sec" and f.unit == "sec":
                        f.bpm = Math.max(lo, Math.min(480, Math.round((f.speed or (1.5 if f.type == "flip" else 1.79)) * 60)))
                f[p.k] = v
                touchC()
                def any_q_2(q):
                    return q.when
                if d.ps.some(any_q_2):
                    renderInspector()
            card.appendChild(fr(p.label, sel2(p.options, f[p.k], sel2_fn_v)))
        elif p.kind == "text":
            const i2 = el("input")
            i2.type = "text"
            i2.maxLength = p.max or 60
            i2.value = "" if f[p.k] == None else f[p.k]
            def oninput_3():
                f[p.k] = i2.value
                touchC()
            i2.oninput = oninput_3
            card.appendChild(fr(p.label, i2))
    d.ps.forEach(each_p)
    if d.pts:
        const row = el("div", "fxrow")
        tr = el("button", "btn pri", V.icon("fx_cut") + "Click points")
        tr.title = "Click around the shape to place a point at every corner"
        def onclick_8():
            return startTrace(c, f, "points")
        tr.onclick = onclick_8
        fr2 = el("button", "btn", "Draw freehand")
        fr2.title = "Drag around the shape with the mouse"
        def onclick_9():
            return startTrace(c, f, "free")
        fr2.onclick = onclick_9
        cl = el("button", "btn", "Clear")
        def onclick_10():
            f.pts = []
            commit()
            renderInspector()
            renderNow()
        cl.onclick = onclick_10
        row.append(tr, fr2)
        if f.pts and f.pts.length >= 3:
            ed = el("button", "btn", "Edit points")
            ed.title = "Drag, add or delete the points of the outline"
            def onclick_11():
                return startEdit(c, f)
            ed.onclick = onclick_11
            row.appendChild(ed)
        row.appendChild(cl)
        card.appendChild(row)
        card.appendChild(el("p", "note fxd", f.pts.length + " points traced. The outline follows the clip if you move or scale it." if f.pts and f.pts.length >= 3 else "Nothing traced yet, so the whole clip shows. Press Click points and click around what you want to keep, one corner at a time. Backspace takes a point back, the orange dot or Enter finishes, Esc cancels. Edit points moves, adds (the small +) or deletes (Alt-click) points later."))
    if d.pick:
        const row = el("div", "fxrow")
        pk = el("button", "btn", V.icon("fx_key") + "Pick the color from the picture")
        def onclick_12():
            return startPick(c, f)
        pk.onclick = onclick_12
        row.appendChild(pk)
        card.appendChild(row)
    return card
# ---------- the stage tools: trace a shape for Cutout, pick a color for Chroma Key ----------
tool = None
def toCanvas(e):
    r = cv.getBoundingClientRect()
    s = r.width / P().w
    return [(e.clientX - r.left) / s, (e.clientY - r.top) / s]
def toLocal(c, p):
    b = c._b
    a = -b.rot * Math.PI / 180
    dx = p[0] - b.x
    dy = p[1] - b.y
    return [(dx * Math.cos(a) - dy * Math.sin(a)) / kx(b) / b.w, (dx * Math.sin(a) + dy * Math.cos(a)) / ky(b) / b.h]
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
    cfor let i = 1; i < pts.length - 1; i += 1:
        d = Math.abs((pts[i][0] - a[0]) * dy - (pts[i][1] - a[1]) * dx) / L
        if d > dmax:
            dmax = d
            idx = i
    if dmax > eps:
        l = rdp(pts.slice(0, idx + 1), eps)
        r = rdp(pts.slice(idx), eps)
        return l.slice(0, -1).concat(r)
    return [a, b]
def startTrace(c, f, mode):
    if not c._b or T < c.start or T >= c.start + c.dur:
        toast("Move the playhead onto the clip first, so you can see it")
        return
    cancelTool()
    f._tr = True
    tool = {"kind": "trace", "mode": mode or "free", "c": c, "f": f, "pts": [], "down": False, "moved": False, "poly": mode == "points", "cur": None}
    renderNow()
    drawOverlay()
# the outline is stored in the clip's own space, so these two turn a stage point into one and back
def fromLocal(c, u):
    b = c._b
    r = b.rot * Math.PI / 180
    dx = u[0] * b.w * kx(b)
    dy = u[1] * b.h * ky(b)
    return [b.x + dx * Math.cos(r) - dy * Math.sin(r), b.y + dx * Math.sin(r) + dy * Math.cos(r)]
def startEdit(c, f):
    if not c._b or T < c.start or T >= c.start + c.dur:
        toast("Move the playhead onto the clip first, so you can see it")
        return
    if not f.pts or f.pts.length < 3:
        toast("Make an outline first")
        return
    cancelTool()
    tool = {"kind": "edit", "c": c, "f": f, "drag": -1, "changed": False}
    drawOverlay()
def hitR():
    return 12 / (cv.getBoundingClientRect().width / P().w)
def editHit(p):
    def map_u(u):
        return fromLocal(t.c, u)
    t = tool
    pts = t.f.pts.map(map_u)
    r = hitR()
    cfor let i = 0; i < pts.length; i += 1:
        if Math.hypot(p[0] - pts[i][0], p[1] - pts[i][1]) <= r:
            return {"pt": i}
    cfor let i = 0; i < pts.length; i += 1:
        q = pts[(i + 1) % pts.length]
        m = [(pts[i][0] + q[0]) / 2, (pts[i][1] + q[1]) / 2]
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
    if not c._b or T < c.start or T >= c.start + c.dur:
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
    if not t or t.pts.length < 3:
        toast("Draw around the shape first (at least 3 points)")
        return
    pts = t.pts if t.mode == "points" else rdp(t.pts, 2.2 / (1 if stageScale() > 0 else 1))
    def map_p(p):
        def map_v(v):
            return Math.round(v * 10000) / 10000
        return toLocal(t.c, p).map(map_v)
    t.f.pts = pts.map(map_p)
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
    msg = "Drag a dot to move it. Click a small + to add a point. Alt-click or double-click a dot to delete it. Press Enter when you are done." if tool.kind == "edit" else ("Click the color you want to remove. Esc cancels." if tool.kind == "pick" else (("Click to place a point at each corner of the shape (" + tool.pts.length + " so far). Backspace takes the last one back. Esc cancels." if tool.pts.length < 3 else tool.pts.length + " points. Click the orange dot, double-click or press Enter to finish. Backspace takes the last point back.") if tool.mode == "points" else ("Click to add corners. Click the first dot, double-click or press Enter to finish. Esc cancels." if tool.poly else "Draw around the part to keep: drag freehand, or click corners. Esc cancels.")))
    if tool.kind == "pick":
        ov.appendChild(el("div", "stagehint", msg))
    # Cutout has no hint bubble over the picture: its card explains the tools
    def mkSvg():
        const svg = document.createElementNS(NS, "svg")
        svg.setAttribute("class", "trace")
        svg.setAttribute("width", w)
        svg.setAttribute("height", h)
        return svg
    def node(svg, tag, attrs):
        const n = document.createElementNS(NS, tag)
        def each_k(k):
            return n.setAttribute(k, attrs[k])
        Object.keys(attrs).forEach(each_k)
        svg.appendChild(n)
        return n
    if tool.kind == "trace" and (tool.pts.length or tool.cur):
        def map_p_2(p):
            return p[0] * s + "," + p[1] * s
        const svg = mkSvg()
        P0 = tool.pts
        const d = P0.map(map_p_2).join(" ")
        if tool.mode == "points" and P0.length >= 3:
            node(svg, "polygon", {"points": d, "class": "tr-fill"})
        node(svg, "polyline", {"points": d, "class": "tr-bg"})
        node(svg, "polyline", {"points": d, "class": "tr-fg"})
        if tool.mode == "points" and tool.cur and P0.length:
            last = P0[P0.length - 1]
            c = tool.cur
            node(svg, "line", {"x1": last[0] * s, "y1": last[1] * s, "x2": c[0] * s, "y2": c[1] * s, "class": "tr-rub"})
            if P0.length >= 2:
                node(svg, "line", {"x1": c[0] * s, "y1": c[1] * s, "x2": P0[0][0] * s, "y2": P0[0][1] * s, "class": "tr-rub faint"})
        if tool.mode == "points":
            def each_p_2(p, i):
                if i:
                    node(svg, "circle", {"cx": p[0] * s, "cy": p[1] * s, "r": 5, "class": "tr-pt"})
            P0.forEach(each_p_2)
        if P0.length:
            node(svg, "circle", {"cx": P0[0][0] * s, "cy": P0[0][1] * s, "r": 7, "class": "tr-dot"})
        ov.appendChild(svg)
    elif tool.kind == "edit":
        def map_u_2(u):
            return fromLocal(tool.c, u)
        def map_p_3(p):
            return p[0] * s + "," + p[1] * s
        const svg = mkSvg()
        pts = tool.f.pts.map(map_u_2)
        const d = pts.map(map_p_3).join(" ")
        node(svg, "polygon", {"points": d, "class": "tr-fill"})
        node(svg, "polygon", {"points": d, "class": "tr-bg tr-poly"})
        node(svg, "polygon", {"points": d, "class": "tr-fg tr-poly"})
        def each_p_3(p, i):
            q = pts[(i + 1) % pts.length]
            node(svg, "circle", {"cx": (p[0] + q[0]) / 2 * s, "cy": (p[1] + q[1]) / 2 * s, "r": 4.5, "class": "tr-mid"})
        pts.forEach(each_p_3)
        def each_p_4(p, i):
            return node(svg, "circle", {"cx": p[0] * s, "cy": p[1] * s, "r": 9 if i == tool.drag else 7, "class": "tr-pt big"})
        pts.forEach(each_p_4)
        ov.appendChild(svg)
def on_pointerdown_4(e):
    if not tool or e.button != 0:
        return
    e.stopImmediatePropagation()
    e.preventDefault()
    p = toCanvas(e)
    if tool.kind == "pick":
        const t = tool
        t.f._skip = True
        tmp = document.createElement("canvas")
        tmp.width = P().w
        tmp.height = P().h
        tc = tmp.getContext("2d", {"willReadFrequently": True})
        V.drawFrame(tc, T)
        del t.f._skip
        d = tc.getImageData(clamp(Math.round(p[0]), 0, tmp.width - 1), clamp(Math.round(p[1]), 0, tmp.height - 1), 1, 1).data
        def map_v_2(v):
            return v.toString(16).padStart(2, "0")
        t.f.color = "#" + [d[0], d[1], d[2]].map(map_v_2).join("")
        tool = None
        commit()
        renderInspector()
        renderNow()
        drawOverlay()
        toast("Key color picked")
        return
    if tool.kind == "edit":
        hit = editHit(p)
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
            def map_v_3(v):
                return Math.round(v * 10000) / 10000
            t.f.pts.splice(hit.mid + 1, 0, toLocal(t.c, p).map(map_v_3))
            t.drag = hit.mid + 1
            t.changed = True
        $("ov").setPointerCapture(e.pointerId)
        renderNow()
        drawOverlay()
        return
    const t = tool
    first = t.pts[0]
    if t.poly and first and t.pts.length >= 3 and Math.hypot(p[0] - first[0], p[1] - first[1]) < 14 / (cv.getBoundingClientRect().width / P().w):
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
$("ov").addEventListener("pointerdown", on_pointerdown_4, True)
def on_pointermove_2(e):
    if tool and tool.kind == "edit" and tool.drag >= 0:
        e.stopImmediatePropagation()
        const p = toCanvas(e)
        def map_v_4(v):
            return Math.round(v * 10000) / 10000
        tool.f.pts[tool.drag] = toLocal(tool.c, p).map(map_v_4)
        tool.changed = True
        renderNow()
        drawOverlay()
        return
    if tool and tool.kind == "trace" and tool.mode == "points":
        e.stopImmediatePropagation()
        tool.cur = toCanvas(e)
        drawOverlay()
        return
    if not tool or tool.kind != "trace" or not tool.down:
        return
    e.stopImmediatePropagation()
    const p = toCanvas(e)
    last = tool.pts[tool.pts.length - 1]
    sc = cv.getBoundingClientRect().width / P().w
    if Math.hypot(p[0] - last[0], p[1] - last[1]) * sc > 5:
        tool.pts.push(p)
        tool.moved = True
        drawOverlay()
$("ov").addEventListener("pointermove", on_pointermove_2, True)
def toolUp(e):
    if tool and tool.kind == "edit":
        e.stopImmediatePropagation()
        tool.drag = -1
        drawOverlay()
        return
    if not tool or tool.kind != "trace" or tool.mode == "points":
        return
    e.stopImmediatePropagation()
    tool.down = False
    if tool.moved and tool.pts.length >= 8:
        finishTrace()
        return
    tool.poly = True
    drawOverlay()
$("ov").addEventListener("pointerup", toolUp, True)
$("ov").addEventListener("pointercancel", toolUp, True)
def on_dblclick_2(e):
    if not tool:
        return
    if tool.kind == "trace":
        e.stopImmediatePropagation()
        if tool.mode == "points" and tool.pts.length > 3:
            tool.pts.pop()
        finishTrace()
    elif tool.kind == "edit":
        e.stopImmediatePropagation()
        hit = editHit(toCanvas(e))
        if hit and hit.pt != None and tool.f.pts.length > 3:
            tool.f.pts.splice(hit.pt, 1)
            tool.changed = True
            renderNow()
            drawOverlay()
$("ov").addEventListener("dblclick", on_dblclick_2, True)
def on_keydown_3(e):
    if e.key == "Enter" or e.key == "Escape":
        if V.cropEdit and not regex(r"INPUT|TEXTAREA|SELECT", "").test((e.target or {}).tagName or ""):
            V.cropEdit = None
            renderNow()
            renderInspector()
            drawOverlay()
document.addEventListener("keydown", on_keydown_3)
def on_keydown_4(e):
    if not tool:
        return
    if e.key == "Escape":
        e.preventDefault()
        e.stopImmediatePropagation()
        cancelTool()
    elif e.key == "Enter" and tool.kind == "trace":
        e.preventDefault()
        e.stopImmediatePropagation()
        finishTrace()
    elif e.key == "Enter" and tool.kind == "edit":
        e.preventDefault()
        e.stopImmediatePropagation()
        finishEdit()
    elif (e.key == "Backspace" or e.key == "Delete" or (e.ctrlKey or e.metaKey) and e.key.toLowerCase() == "z") and tool.kind == "trace":
        e.preventDefault()
        e.stopImmediatePropagation()
        tool.pts.pop()
        drawOverlay()
document.addEventListener("keydown", on_keydown_4, True)
# ---------- selection ----------
def select(id):
    if tool and tool.c and tool.c.id != id:
        cancelTool()
    if V.cropEdit and V.cropEdit != id:
        V.cropEdit = None
        renderNow()
    sel = id
    def each_n(n):
        return n.classList.toggle("sel", n.dataset.id == id)
    document.querySelectorAll(".clip").forEach(each_n)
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
    def each_b(b):
        return b.classList.toggle("on", not not V.keyAt(cam, b.dataset.p.split(",")[0], clamp(T, 0, cam.dur)))
    document.querySelectorAll(".kfb[data-p]").forEach(each_b)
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
    if T >= V.endTime() - 0.02:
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
    if selClip() and Object.keys(selClip().kf or {}).length or sel == "camera":
        refreshInspectorValues()
    requestAnimationFrame(tick)
$("play").onclick = play
def onclick_13():
    pause()
    seek(0)
$("tostart").onclick = onclick_13
def onclick_14():
    pause()
    seek(V.endTime())
$("toend").onclick = onclick_14
def onclick_15():
    loop = not loop
    $("loop").classList.toggle("on", loop)
$("loop").onclick = onclick_15
# ---------- adding things ----------
def trackFree(ti, start, dur, ignoreId):
    def any_c(c):
        return c.track == ti and c.id != ignoreId and c.start < start + dur - 0.001 and c.start + c.dur > start + 0.001
    return not P().clips.some(any_c)
def pickTrack(type, start, dur):
    tr = P().tracks
    const n = tr.length
    if type == "audio":
        cfor let i = n - 1; i >= 0; i -= 1:
            if regex(r"audio", "i").test(tr[i].name) and trackFree(i, start, dur):
                return i
    cfor let i = n - 1; i >= 0; i -= 1:
        if type != "audio" and regex(r"audio", "i").test(tr[i].name):
            continue
        if trackFree(i, start, dur):
            return i
    def each_c(c):
        c.track += 1
    P().clips.forEach(each_c)
    tr.unshift({"id": V.uid(), "name": "Layer " + (n + 1)})
    return 0
def addClip(c, at):
    if window.VidaBg:
        VidaBg.pulse()
    c.start = T if at == None else at
    c.track = pickTrack(c.type, c.start, c.dur)
    P().clips.push(c)
    sel = c.id
    commit()
    buildTimeline()
    renderInspector()
    renderNow()
    return c
def addAssetClip(a, at):
    c = V.makeClip(a.type, {"asset": a.id, "dur": 5 if a.type == "image" else Math.max(0.2, a.dur or 5), "name": a.name})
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
def each_b_2(b):
    def onclick_16():
        ltab = b.dataset.t
        def each_x_2(x):
            return x.classList.toggle("on", x == b)
        document.querySelectorAll("#ltabs button").forEach(each_x_2)
        renderLeft()
    b.onclick = onclick_16
document.querySelectorAll("#ltabs button").forEach(each_b_2)
def renderLeft():
    body = $("lbody")
    body.textContent = ""
    if ltab == "media":
        d = el("div", "drop", V.icon("upload") + "<b>Add media</b><span>Drop videos, pictures and sound here, or click</span>")
        def onclick_17():
            return $("file").click()
        d.onclick = onclick_17
        def ondragover_2(e):
            e.preventDefault()
            d.classList.add("over")
        d.ondragover = ondragover_2
        def ondragleave_2():
            return d.classList.remove("over")
        d.ondragleave = ondragleave_2
        def ondrop_2(e):
            e.preventDefault()
            d.classList.remove("over")
            importFiles(e.dataTransfer.files)
        d.ondrop = ondrop_2
        body.appendChild(d)
        const g = el("div", "assets")
        def each_a(a):
            t = el("div", "asset")
            t.title = a.name + " (click to add at the playhead)"
            th = el("div", "th", V.icon("audio") if a.type == "audio" else "")
            if a.type == "image":
                th.style.backgroundImage = "url(\"" + a.url + "\")"
            elif a.thumb:
                th.style.backgroundImage = "url(\"" + a.thumb + "\")"
            t.appendChild(th)
            t.appendChild(el("div", "nm", esc(a.name)))
            if a.type != "image":
                t.appendChild(el("span", "du", fmt(a.dur or 0).slice(0, 5)))
            x = el("button", "x", V.icon("x"))
            x.title = "Remove from the bin"
            def onclick_18(e):
                e.stopPropagation()
                removeAsset(a.id)
            x.onclick = onclick_18
            t.appendChild(x)
            def onclick_19():
                return addAssetClip(a)
            t.onclick = onclick_19
            t.draggable = True
            def ondragstart_2(e):
                return e.dataTransfer.setData("text/vida-asset", a.id)
            t.ondragstart = ondragstart_2
            g.appendChild(t)
        Object.values(V.assets).forEach(each_a)
        body.appendChild(g)
        if not Object.keys(V.assets).length:
            body.appendChild(el("p", "note", "Your files stay on this computer. They are saved in your browser, and inside the .vida file when you save a project."))
    elif ltab == "add":
        body.appendChild(el("div", "h", "Text"))
        const g = el("div", "grid2")
        def each_4([n, o]):
            t = el("button", "tile", "<span class=\"pv\">" + V.icon("text") + "</span>" + n)
            def onclick_20():
                return addText(o)
            t.onclick = onclick_20
            g.appendChild(t)
        [["Title", {"text": "Big Title", "size": 140}], ["Subtitle", {"text": "A smaller line", "size": 64, "bold": False}], ["Caption", {"text": "Caption text", "size": 48, "bg": "rgba(0,0,0,.6)", "bold": False}], ["Outlined", {"text": "OUTLINE", "size": 150, "color": "rgba(0,0,0,0)", "stroke": 6, "strokeColor": "#22d3ee", "font": "Display"}]].forEach(each_4)
        body.appendChild(g)
        body.appendChild(el("div", "h", "Shapes"))
        s = el("div", "grid2")
        def each_5([n, k, i]):
            t = el("button", "tile or", "<span class=\"pv\">" + V.icon(i) + "</span>" + n)
            def onclick_21():
                return addShape(k)
            t.onclick = onclick_21
            s.appendChild(t)
        [["Rectangle", "rect", "rect"], ["Circle", "circle", "circle"], ["Triangle", "tri", "tri"], ["Star", "star", "star"], ["Heart", "heart", "heart"], ["Arrow", "arrow", "arrow"], ["Line", "line", "line"]].forEach(each_5)
        body.appendChild(s)
        body.appendChild(el("div", "h", "Backgrounds"))
        b = el("div", "grid2")
        def each_6([n, col]):
            t = el("button", "tile", "<span class=\"pv\" style=\"background:" + col + "\"></span>" + n)
            def onclick_22():
                return addClip(V.makeClip("solid", {"color": col, "dur": 5, "name": n + " color"}))
            t.onclick = onclick_22
            b.appendChild(t)
        [["Cyan", "#0e7490"], ["Orange", "#c2410c"], ["Night", "#050a12"], ["White", "#f5fafc"]].forEach(each_6)
        body.appendChild(b)
    elif ltab == "music":
        if window.VidaMango and VidaMango.musicPanel:
            VidaMango.musicPanel(body)
    elif ltab == "fx":
        def each_grp(grp):
            body.appendChild(el("div", "h", grp))
            const g = el("div", "grid2")
            def keep_k(k):
                return V.FX[k].group == grp
            def each_k_2(k):
                const d = V.FX[k]
                t = el("button", "tile" + (" or" if grp == "Break" or grp == "Cut" or grp == "Meme" else ""), "<span class=\"pv\">" + V.icon(d.icon) + "</span>" + d.name)
                t.title = d.desc
                def onclick_23():
                    return addFx(k)
                t.onclick = onclick_23
                g.appendChild(t)
            V.FX_ORDER.filter(keep_k).forEach(each_k_2)
            body.appendChild(g)
        ["Meme", "Break", "Cut", "Look", "Move", "Edge"].forEach(each_grp)
        body.appendChild(el("p", "note", "Select a clip on the timeline, then click an effect to add it. Effects run from the top of the list in the Inspector down, so their order matters. Explosion and Cutout have their own controls there."))
    else:
        body.appendChild(el("div", "h", "Motion templates"))
        const g = el("div", "grid2")
        def each_7([n, f]):
            t = el("button", "tile or", "<span class=\"pv\">" + V.icon("motion") + "</span>" + n)
            t.onclick = f
            g.appendChild(t)
        TEMPLATES.forEach(each_7)
        body.appendChild(g)
        body.appendChild(el("div", "h", "Quick motion for the selected clip"))
        q = el("div", "grid2")
        def each_8([n, f]):
            t = el("button", "tile", "<span class=\"pv\">" + V.icon("key") + "</span>" + n)
            def onclick_24():
                c = selClip()
                if not c:
                    toast("Select a clip first")
                    return
                f(c)
                commit()
                buildTimeline()
                renderInspector()
                renderNow()
            t.onclick = onclick_24
            q.appendChild(t)
        QUICK.forEach(each_8)
        body.appendChild(q)
        body.appendChild(el("p", "note", "Quick motion writes real keyframes, so you can open the Keyframes list in the inspector and change the times, values and easing."))
# ---------- motion templates and quick motion ----------
def K(c, prop, list):
    def each_9([t, v, e]):
        return V.setKey(c, prop, t, v, e)
    return list.forEach(each_9)
def fn_4():
    W = P().w
    H = P().h
    a = addText({"text": "Big Title", "size": 150, "color": "#ffffff"})
    a.animIn = "pop"
    a.dur = 4
    a.p.y = H / 2 - 20
    b = addShape("rect", {"w": 460, "h": 10, "fill": "#ff8a1f", "radius": 5})
    b.start = a.start + 0.35
    b.dur = a.dur - 0.35
    b.p.y = H / 2 + 95
    b.animIn = "slideRight"
    b.track = 1 if a.track == 0 else 0
    commit()
    buildTimeline()
    renderNow()
def fn_5():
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
def fn_6():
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
def fn_7():
    H = P().h
    words = ["MAKE", "IT", "MOVE"]
    def each_w(w, i):
        t = addText({"text": w, "size": 150, "color": "#ff8a1f" if i == 1 else "#ffffff", "font": "Display"})
        t.p.y = H / 2 - 150 + i * 150
        t.start = T + i * 0.45
        t.dur = 3.2 - i * 0.2
        t.animIn = "drop"
        t.animOut = "fade"
        t.animDur = 0.7
    words.forEach(each_w)
    commit()
    buildTimeline()
    renderNow()
def fn_8():
    c = addShape("circle", {"w": 180, "h": 180, "fill": "rgba(0,0,0,0)", "stroke": 10, "strokeColor": "#ff8a1f"})
    c.dur = 3
    c.animIn = "none"
    c.loopAnim = "pulse"
    K(c, "op", [[0, 0, "easeOut"], [0.3, 1, "easeInOut"], [2.6, 1, "easeIn"], [3, 0, "easeIn"]])
    commit()
    buildTimeline()
    renderNow()
TEMPLATES = [["Title pop", fn_4], ["Lower third", fn_5], ["Logo reveal", fn_6], ["Kinetic words", fn_7], ["Callout pulse", fn_8]]
def fn_c(c):
    K(c, "sc", [[0, 1, "easeInOut"], [c.dur, 1.18, "easeInOut"]])
def fn_c_2(c):
    K(c, "sc", [[0, 1.2, "easeInOut"], [c.dur, 1, "easeInOut"]])
def fn_c_3(c):
    K(c, "sc", [[0, 1.15, "linear"], [c.dur, 1.15, "linear"]])
    K(c, "x", [[0, P().w / 2 - 60, "easeInOut"], [c.dur, P().w / 2 + 60, "easeInOut"]])
def fn_c_4(c):
    K(c, "sc", [[0, 0, "backOut"], [0.5, 1, "easeInOut"]])
def fn_c_5(c):
    y = V.base(c, "y")
    K(c, "y", [[0, y - P().h * 0.4, "bounce"], [0.8, y, "easeInOut"]])
    K(c, "op", [[0, 0, "easeOut"], [0.15, 1, "easeInOut"]])
def fn_c_6(c):
    K(c, "rot", [[0, -360, "easeOut"], [0.8, 0, "easeInOut"]])
    K(c, "sc", [[0, 0, "easeOut"], [0.8, 1, "easeInOut"]])
def fn_c_7(c):
    const n = Math.max(1, Math.floor(c.dur / 0.8))
    ks = [[0, 1, "easeOut"]]
    cfor let i = 0; i < n; i += 1:
        ks.push([i * 0.8 + 0.15, 1.12, "easeIn"])
        ks.push([i * 0.8 + 0.4, 1, "easeOut"])
    K(c, "sc", ks)
def fn_c_8(c):
    c.kf = {}
QUICK = [["Slow zoom in", fn_c], ["Slow zoom out", fn_c_2], ["Pan across", fn_c_3], ["Pop in", fn_c_4], ["Bounce in", fn_c_5], ["Spin in", fn_c_6], ["Heartbeat", fn_c_7], ["Clear keyframes", fn_c_8]]
# ---------- media import ----------
def onchange_4(e):
    importFiles(e.target.files)
    e.target.value = ""
$("file").onchange = onchange_4
async def importFiles(files):
    for f in files:
        try:
            await importFile(f)
        except Exception as x:
            toast("Could not read " + f.name)
    renderLeft()
def importFile(file):
    def fn_ok(ok, no):
        type = "video" if file.type.startsWith("video") else ("image" if file.type.startsWith("image") else ("audio" if file.type.startsWith("audio") else None))
        if not type:
            toast(file.name + " is not a video, picture or sound")
            return ok()
        a = {"id": V.uid(), "name": file.name, "type": type, "blob": file, "url": URL.createObjectURL(file), "w": 0, "h": 0, "dur": 0}
        def done():
            V.assets[a.id] = a
            V.store.saveAsset(a)
            renderLeft()
            ok(a)
        if type == "image":
            im = Image()
            def onload_2():
                a.w = im.naturalWidth
                a.h = im.naturalHeight
                done()
            im.onload = onload_2
            im.onerror = no
            im.src = a.url
        else:
            m = document.createElement("video" if type == "video" else "audio")
            m.preload = "metadata"
            m.muted = True
            def fn_9():
                a.dur = m.duration or 0 if isFinite(m.duration) else 0
                a.w = m.videoWidth or 0
                a.h = m.videoHeight or 0
                if type == "video":
                    thumbOf(a).then(done)
                else:
                    done()
            const got = fn_9
            # some recordings have no length written in them (it reads as endless, which froze the timeline): jumping far past the end makes the browser work it out
            def onloadedmetadata_2():
                if isFinite(m.duration):
                    return got()
                t = 0
                def ready():
                    if not isFinite(m.duration) and t:
                        return
                    clearTimeout(t)
                    t = 0
                    m.ondurationchange = None
                    got()
                def later_5():
                    t = 0
                    ready()
                t = setTimeout(later_5, 8000)
                m.ondurationchange = ready
                m.currentTime = 1e101
            m.onloadedmetadata = onloadedmetadata_2
            m.onerror = no
            m.src = a.url
    return Promise(fn_ok)
def thumbOf(a):
    def fn_ok_2(ok):
        v = document.createElement("video")
        v.muted = True
        v.preload = "auto"
        v.src = a.url
        def onloadeddata_2():
            v.currentTime = Math.min(0.5, (a.dur or 1) / 2)
        v.onloadeddata = onloadeddata_2
        def onseeked_2():
            try:
                c = document.createElement("canvas")
                c.width = 160
                c.height = Math.round(160 * (a.h or 90) / (a.w or 160))
                c.getContext("2d").drawImage(v, 0, 0, c.width, c.height)
                a.thumb = c.toDataURL("image/jpeg", 0.7)
            except Exception as e:
                pass
            ok()
        v.onseeked = onseeked_2
        def onerror_2():
            return ok()
        v.onerror = onerror_2
        setTimeout(ok, 4000)
    return Promise(fn_ok_2)
def removeAsset(id):
    def any_c_2(c):
        return c.asset == id
    if P().clips.some(any_c_2) and not confirm("This file is used on the timeline. Remove it and its clips?"):
        return
    def keep_c_2(c):
        return c.asset == id
    def each_c_2(c):
        return V.dropMedia(c.id)
    P().clips.filter(keep_c_2).forEach(each_c_2)
    def keep_c_3(c):
        return c.asset != id
    P().clips = P().clips.filter(keep_c_3)
    URL.revokeObjectURL(V.assets[id].url)
    del V.assets[id]
    V.store.delAsset(id)
    commit()
    renderLeft()
    buildTimeline()
    renderNow()
def on_dragover(e):
    return e.preventDefault()
window.addEventListener("dragover", on_dragover)
def on_drop(e):
    e.preventDefault()
    if e.dataTransfer and e.dataTransfer.files and e.dataTransfer.files.length and not e.dataTransfer.getData("text/vida-asset"):
        importFiles(e.dataTransfer.files)
window.addEventListener("drop", on_drop)
# ---------- the timeline ----------
names = $("tlnames")
scroll = $("tlscroll")
tracksEl = $("tracks")
ruler = $("ruler")
def tlLen():
    return Math.max(V.endTime() + 8, 30)
# ---------- which property's keyframes to look at: all of them, or just one (the rest turn gray and see-through) ----------
kfFocus = None
def grp(pr):
    return "pos" if pr == "x" or pr == "y" else pr
def kfLabel(g):
    return "Position" if g == "pos" else V.PROPS[g].label
def buildKfPick():
    host = $("kfpick")
    if not host:
        return
    host.textContent = ""
    def keep_pr(pr):
        return c.kf[pr].length and V.PROPS[pr]
    c = selClip()
    props = [*Set(Object.keys(c.kf or {}).filter(keep_pr).map(grp))] if c else []
    if kfFocus and not props.includes(kfFocus):
        kfFocus = None
    btn = el("button", "tg kfpick", V.icon("key") + "<span>Keyframes: " + esc(kfLabel(kfFocus) if kfFocus else "All") + "</span><i class=\"ez-car\"></i>")
    btn.type = "button"
    btn.title = "Show the keyframes of one property at a time, so the lines do not mix" if props.length else "Select a clip that has keyframes first"
    btn.disabled = props.length < 2
    if props.length < 2:
        btn.title = "This clip animates only one property" if props.length else btn.title
    pop = None
    def close():
        if not pop:
            return
        pop.remove()
        pop = None
        document.removeEventListener("pointerdown", away, True)
        document.removeEventListener("keydown", key, True)
    def away(e):
        if pop and not pop.contains(e.target) and not btn.contains(e.target):
            close()
    def key(e):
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
    def onclick_25():
        if pop:
            close()
            return
        pop = el("div", "ez-pop kfpop")
        pop.setAttribute("role", "listbox")
        def reduce_n(n, pr):
            return n + (0 if pr == "y" and c.kf.x else c.kf[pr].length)
        def map_pr(pr):
            return [pr, kfLabel(pr), Math.max((c.kf.x or []).length, (c.kf.y or []).length) if pr == "pos" else c.kf[pr].length]
        def each_10([pr, label, n]):
            it = el("button", "ez-item" + (" on" if pr == kfFocus else ""), "<span>" + esc(label) + "</span><small class=\"kfn\">" + n + (" keyframe" if n == 1 else " keyframes") + "</small>")
            it.type = "button"
            it.setAttribute("role", "option")
            def onclick_26():
                kfFocus = pr
                close()
                buildKfPick()
                buildTimeline()
            it.onclick = onclick_26
            pop.appendChild(it)
        [[None, "All properties", Object.keys(c.kf).reduce(reduce_n, 0)]].concat(props.map(map_pr)).forEach(each_10)
        document.body.appendChild(pop)
        r = btn.getBoundingClientRect()
        pop.style.width = "250px"
        pop.style.left = Math.max(8, Math.min(r.left, innerWidth - 258)) + "px"
        pop.style.bottom = innerHeight - r.top + 6 + "px"
        pop.style.maxHeight = Math.max(140, r.top - 14) + "px"
        on = pop.querySelector(".ez-item.on")
        if on:
            on.focus({"preventScroll": True})
        document.addEventListener("pointerdown", away, True)
        document.addEventListener("keydown", key, True)
    btn.onclick = onclick_25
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
    open = not cam or cam.open != False
    lane.textContent = ""
    # name column
    hd = el("div", "tname camname")
    hd.style.height = CAMH + "px"
    tog = el("button", "ib camtog" + (" open" if open else ""), V.icon("play"))
    tog.title = "Fold the camera (hides its layers)" if open else "Open the camera to see its layers"
    def onclick_27(e):
        e.stopPropagation()
        c = V.cam(True)
        c.open = not open
        commit()
        buildTimeline()
    tog.onclick = onclick_27
    hd.append(tog, el("span", "", "Camera"))
    plus = el("button", "ib camplus", V.icon("plus"))
    plus.title = "Add a camera layer (an effect for the whole picture)"
    def onclick_28(e):
        e.stopPropagation()
        camAddMenu(plus)
    plus.onclick = onclick_28
    hd.appendChild(plus)
    on = el("button", "ib" + (" on" if cam and cam.on == False else ""), V.icon("eyeoff" if cam and cam.on == False else "eye"))
    on.title = "Turn the camera on" if cam and cam.on == False else "Turn the camera off"
    def onclick_29(e):
        e.stopPropagation()
        c = V.cam(True)
        c.on = c.on == False
        commit()
        buildTimeline()
        renderNow()
        renderInspector()
    on.onclick = onclick_29
    hd.appendChild(on)
    def onclick_30():
        c = V.cam()
        c.open = c.open == False
        commit()
        buildTimeline()
    hd.onclick = onclick_30
    hd.title = "The Camera group holds the camera layer and the effect layers you add. It is always there and cannot be deleted. Click to open or fold it"
    names.appendChild(hd)
    sumRow = el("div", "camlr camhead")
    sumRow.style.height = CAMH + "px"
    lane.appendChild(sumRow)
    def onclick_31():
        c = V.cam()
        c.open = c.open == False
        commit()
        buildTimeline()
    sumRow.onclick = onclick_31
    def addAt(e, props, row):
        r = row.getBoundingClientRect()
        t = Math.max(0, (e.clientX - r.left) / pps)
        c = V.cam(True)
        def each_pr(pr):
            V.setKey(c, pr, t, V.valueAt(c, pr, t), None, True)
        props.forEach(each_pr)
        seek(t)
        commit()
        buildTimeline()
        renderNow()
        renderInspector()
    def dot(row, pr, k, props):
        d = el("i", "camk" + (" on" if camKey and camKey.k == k else ""))
        d.style.left = k.t * pps + "px"
        d.title = V.PROPS[pr].label + " at " + r2(k.t) + "s. Drag to move it, Delete removes it"
        def onpointerdown_2(e):
            e.stopPropagation()
            e.preventDefault()
            c = V.cam(True)
            camKey = {"prop": pr, "k": k, "props": props}
            if sel != "camera":
                sel = "camera"
                renderInspector()
            seek(k.t)
            def map_q(q):
                def find_z(z):
                    return Math.abs(z.t - t0) < 1e-6
                return [q, V.kfList(c, q).find(find_z)]
            def keep_z(z):
                return z[1]
            x0 = e.clientX
            t0 = k.t
            refs = (props or [pr]).map(map_q).filter(keep_z)
            moved = False
            def mv(ev):
                moved = True
                nt = Math.max(0, t0 + (ev.clientX - x0) / pps)
                def each_11([q, kk]):
                    kk.t = nt
                    def compare_a(a, b):
                        return a.t - b.t
                    V.kfList(c, q).sort(compare_a)
                refs.forEach(each_11)
                buildTimeline()
                renderNow()
            def up():
                window.removeEventListener("pointermove", mv)
                window.removeEventListener("pointerup", up)
                if moved:
                    commit()
                    renderInspector()
                else:
                    buildTimeline()
            window.addEventListener("pointermove", mv)
            window.addEventListener("pointerup", up)
            buildTimeline()
        d.onpointerdown = onpointerdown_2
        row.appendChild(d)
    h = CAMH
    # inside the dropdown, like the timeline: first the camera layer itself (a blue bar over the whole video, with its keyframe diamonds), then the effect layers
    if open:
        nm = el("div", "tname camlay camcore" + (" sel" if sel == "camera" else "") + (" off" if cam.on == False else ""))
        nm.title = "The camera layer: move, zoom, turn and filter the whole picture. Click to edit it in Properties"
        nm.appendChild(el("span", "camli", V.icon("video")))
        nm.appendChild(el("span", "", "Camera"))
        eye0 = el("button", "ib", V.icon("eyeoff" if cam.on == False else "eye"))
        eye0.title = "Turn the camera on" if cam.on == False else "Turn the camera off"
        def onclick_32(e):
            e.stopPropagation()
            cam.on = cam.on == False
            commit()
            buildTimeline()
            renderNow()
            renderInspector()
        eye0.onclick = onclick_32
        nm.appendChild(eye0)
        lk = el("button", "ib", V.icon("lock"))
        lk.title = "The camera cannot be deleted"
        def onclick_33(e):
            e.stopPropagation()
            camRefuse()
        lk.onclick = onclick_33
        nm.appendChild(lk)
        def onclick_34():
            return select("camera")
        nm.onclick = onclick_34
        names.appendChild(nm)
        row = el("div", "trow camtrow")
        def onpointerdown_3(e):
            if e.target == row:
                select("camera")
        row.onpointerdown = onpointerdown_3
        bar = el("div", "clip camclip core" + (" sel" if sel == "camera" else "") + (" off" if cam.on == False else ""), "<span>Camera</span><i class=\"edge l\"></i><i class=\"edge r\"></i>")
        bar.style.left = "0px"
        bar.style.width = Math.max(30, cam.dur * pps) + "px"
        seen = {}
        js(r"""CAMROWS.forEach(([, props]) => V.kfList(cam, props[0]).forEach((k) => { const key = Math.round(k.t * 1000); if (!seen[key]) { seen[key] = 1; const d = el('i', 'camk sum'); d.style.left = k.t * pps + 'px'; d.title = 'A camera keyframe at ' + r2(k.t) + 's'; bar.appendChild(d); } }));""")
        def onpointerdown_4(e):
            e.stopPropagation()
            r = bar.getBoundingClientRect()
            seek(Math.max(0, Math.min(cam.dur, (e.clientX - r.left) / pps)))
            select("camera")
        bar.onpointerdown = onpointerdown_4
        row.appendChild(bar)
        lane.appendChild(row)
        h += ROWH
    # camera layers: effects that act on the whole picture, a blue bar each that you can drag and stretch
    if open:
        def each_f_2(f):
            d = V.FX[f.type]
            if not d:
                return
            id = "cl:" + f.id
            isSel = sel == id
            const nm = el("div", "tname camlay" + (" sel" if isSel else "") + (" off" if f.on == False else ""))
            nm.title = d.name + " camera layer. Click to edit it, Delete removes it"
            nm.appendChild(el("span", "camli", V.icon(d.icon)))
            nm.appendChild(el("span", "", esc(d.name)))
            eye = el("button", "ib", V.icon("eyeoff" if f.on == False else "eye"))
            eye.title = "Turn this camera layer on" if f.on == False else "Turn this camera layer off"
            def onclick_35(e):
                e.stopPropagation()
                f.on = f.on == False
                commit()
                buildTimeline()
                renderNow()
                if sel == id:
                    renderInspector()
            eye.onclick = onclick_35
            nm.appendChild(eye)
            xb = el("button", "ib", V.icon("x"))
            xb.title = "Remove this camera layer"
            def onclick_36(e):
                e.stopPropagation()
                removeCamLayer(f)
            xb.onclick = onclick_36
            nm.appendChild(xb)
            def onclick_37():
                return select(id)
            nm.onclick = onclick_37
            names.appendChild(nm)
            const row = el("div", "trow camtrow")
            def onpointerdown_5(e):
                if e.target == row:
                    select(id)
            row.onpointerdown = onpointerdown_5
            const bar = el("div", "clip camclip" + (" sel" if isSel else "") + (" off" if f.on == False else ""), "<span>" + esc(d.name) + "</span><i class=\"edge l\" data-edge=\"l\"></i><i class=\"edge r\" data-edge=\"r\"></i>")
            def lenOf():
                return f.len or Math.max(0.2, cam.dur - (f.start or 0))
            bar.style.left = (f.start or 0) * pps + "px"
            bar.style.width = Math.max(10, lenOf() * pps) + "px"
            def onpointerdown_6(e):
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
                def mv(ev):
                    moved = True
                    dt = (ev.clientX - x0) / pps
                    if edge == "r":
                        f.len = Math.max(0.1, l0 + dt)
                    elif edge == "l":
                        ns = Math.max(0, Math.min(s0 + l0 - 0.1, s0 + dt))
                        f.len = l0 - (ns - s0)
                        f.start = ns
                    else:
                        f.start = Math.max(0, s0 + dt)
                    f.start = r2(f.start)
                    if f.len:
                        f.len = r2(f.len)
                    buildTimeline()
                    renderNow()
                def up():
                    window.removeEventListener("pointermove", mv)
                    window.removeEventListener("pointerup", up)
                    if moved:
                        commit()
                        renderInspector()
                    else:
                        buildTimeline()
                window.addEventListener("pointermove", mv)
                window.addEventListener("pointerup", up)
                buildTimeline()
            bar.onpointerdown = onpointerdown_6
            row.appendChild(bar)
            lane.appendChild(row)
            h += ROWH
        cam.layers.forEach(each_f_2)
    return h
# the little menu behind the + on the Camera row: pick an effect and it becomes a camera layer
def camAddMenu(anchor):
    def each_n_2(n):
        return n.remove()
    document.querySelectorAll(".camaddmenu").forEach(each_n_2)
    m = el("div", "camaddmenu")
    r = anchor.getBoundingClientRect()
    m.style.left = Math.max(6, r.left) + "px"
    m.style.top = Math.min(r.bottom + 4, innerHeight - 330) + "px"
    m.appendChild(el("div", "camaddh", "Add a camera layer"))
    def each_t(t):
        d = V.FX[t]
        b = el("button", "", V.icon(d.icon) + "<span>" + esc(d.name) + "</span>")
        b.type = "button"
        b.title = d.desc
        def onclick_38():
            m.remove()
            c = V.cam()
            c.open = True
            addCamLayer(t)
        b.onclick = onclick_38
        m.appendChild(b)
    V.camFxTypes().forEach(each_t)
    document.body.appendChild(m)
    def away(e):
        if not m.contains(e.target) and e.target != anchor:
            m.remove()
            document.removeEventListener("pointerdown", away, True)
    def later_6():
        return document.addEventListener("pointerdown", away, True)
    setTimeout(later_6, 0)
    js(r"""document.addEventListener('keydown', function k(e) { if (e.key === 'Escape') { m.remove(); document.removeEventListener('keydown', k, true); } }, true);""")
def camRefuse():
    toast("The camera cannot be deleted. Every video has one! Turn it off with its eye if you do not want it")
    t = document.querySelector(".tname.camname")
    if t:
        t.classList.remove("nope")
        void t.offsetWidth
        t.classList.add("nope")
def removeCamLayer(f):
    c = V.cam()
    i = c.layers.indexOf(f)
    if i < 0:
        return
    c.layers.splice(i, 1)
    if sel == "cl:" + f.id:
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
    rbody.appendChild(el("div", "h", V.icon(d.icon) + " " + esc(d.name) + " (camera layer)"))
    rbody.appendChild(el("p", "note", "This effect acts on the whole picture, on top of everything the camera sees. Drag its blue bar on the timeline to move it, or drag its edges to change how long it lasts!"))
    back = el("button", "btn", V.icon("video") + "Back to the camera")
    back.type = "button"
    def onclick_39():
        return select("camera")
    back.onclick = onclick_39
    rbody.appendChild(back)
    def num_fn_x_2(x):
        f.start = Math.max(0, x)
        touchC()
        buildTimeline()
    def num_fn_x_3(x):
        f.len = Math.max(0, x)
        touchC()
        buildTimeline()
    s = sec("Time")
    st = num(r2(f.start or 0), num_fn_x_2, {"step": 0.1})
    ln = num(r2(f.len or 0), num_fn_x_3, {"step": 0.1})
    st.classList.add("num")
    ln.classList.add("num")
    s.appendChild(fr("Starts at (s)", st))
    s.appendChild(fr("Lasts (s, 0 = to the end)", ln))
    rbody.appendChild(s)
    rbody.appendChild(fxCard({"fxs": c.layers}, f, c.layers.indexOf(f)))
    rm = el("button", "btn", V.icon("trash") + "Remove this camera layer")
    rm.type = "button"
    def onclick_40():
        return removeCamLayer(f)
    rm.onclick = onclick_40
    rbody.appendChild(rm)
def camInspector():
    c = V.cam()
    rbody.appendChild(el("div", "h", V.icon("video") + " camera"))
    rbody.appendChild(el("p", "note", "The camera is a blue layer that is always on the timeline. Open its dropdown there to see its camera layers, and use the + to add one. Move, zoom, turn or filter the camera here, and use the diamond beside a number to keyframe it at the playhead!"))
    on = el("input")
    on.type = "checkbox"
    on.checked = c.on != False
    def onchange_5():
        c.on = on.checked
        commit()
        buildTimeline()
        renderNow()
    on.onchange = onchange_5
    rbody.appendChild(fr("Camera on", on))
    pv = el("input")
    pv.type = "checkbox"
    pv.checked = V.camPreview != False
    def onchange_6():
        V.camPreview = pv.checked
        renderNow()
    pv.onchange = onchange_6
    rbody.appendChild(fr("Show it here", pv))
    rbody.appendChild(el("p", "note", "Turn \"Show it here\" off to drag things around the picture without the camera moving them. The export always uses the camera!"))
    def g(title, list):
        s = sec(title)
        def each_12([pr, lo, hi]):
            return s.appendChild(propRow(c, pr, lo, hi))
        list.forEach(each_12)
        rbody.appendChild(s)
    g("Movement", [["cx", -P().w, P().w], ["cy", -P().h, P().h], ["cz", 0.1, 4], ["cr", -180, 180]])
    g("Filter", [["cb", 0, 2], ["cc", 0, 2], ["cs", 0, 3], ["cbl", 0, 30], ["ch", -180, 180]])
    ls = sec("Camera layers")
    ls.appendChild(el("p", "note", "A camera layer is an effect for the whole picture, like Zoom Punch. Pick one to add it at the playhead!"))
    if c.layers.length:
        list = el("div", "camlist")
        def each_f_3(f):
            d = V.FX[f.type]
            if not d:
                return
            b = el("button", "btn" + (" off" if f.on == False else ""), V.icon(d.icon) + esc(d.name))
            b.type = "button"
            def onclick_41():
                return select("cl:" + f.id)
            b.onclick = onclick_41
            list.appendChild(b)
        c.layers.forEach(each_f_3)
        ls.appendChild(list)
    grid = el("div", "camadd")
    def each_t_2(t):
        d = V.FX[t]
        b = el("button", "btn", V.icon(d.icon) + esc(d.name))
        b.type = "button"
        b.title = d.desc
        def onclick_42():
            return addCamLayer(t)
        b.onclick = onclick_42
        grid.appendChild(b)
    V.camFxTypes().forEach(each_t_2)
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
    def find_s(s):
        return s * pps >= 70
    steps = [0.1, 0.25, 0.5, 1, 2, 5, 10, 15, 30, 60, 120]
    step = steps.find(find_s) or 120
    minor = step / (5 if step >= 1 else 2)
    per = Math.round(step / minor)
    cfor let i = 0; i * minor <= len; i += 1:
        t = i * minor
        major = i % per == 0
        k = el("div", "tick" + ("" if major else " mn"))
        k.style.left = t * pps + "px"
        if major:
            k.appendChild(el("b", "", fmt(Math.round(t * 100) / 100 + 1e-6).slice(0, 8 if step < 1 else 5)))
        ruler.appendChild(k)
    # names + tracks
    def each_n_3(n):
        if n.id != "tlcorner":
            n.remove()
    Array.from(names.children).forEach(each_n_3)
    tracksEl.textContent = ""
    camH = buildCameraRows()
    def each_tr(tr, ti):
        nm = el("div", "tname")
        nm.dataset.t = ti
        nm.appendChild(el("span", "", esc(tr.name)))
        def mk(ic, title, f, on):
            b = el("button", "ib" + (" on" if on else ""), V.icon(ic))
            b.title = title
            b.onclick = f
            nm.appendChild(b)
        def mk_fn():
            tr.hidden = not tr.hidden
            commit()
            buildTimeline()
            renderNow()
        mk("eyeoff" if tr.hidden else "eye", "Show this track" if tr.hidden else "Hide this track", mk_fn, tr.hidden)
        def mk_fn_2():
            tr.muted = not tr.muted
            commit()
            buildTimeline()
        mk("mute" if tr.muted else "vol", "Unmute this track" if tr.muted else "Mute this track", mk_fn_2, tr.muted)
        def mk_fn_3():
            tr.locked = not tr.locked
            commit()
            buildTimeline()
        mk("lock", "Unlock this track" if tr.locked else "Lock this track", mk_fn_3, tr.locked)
        def ondblclick_2():
            const n = prompt("Track name", tr.name)
            if n:
                tr.name = n
                commit()
                buildTimeline()
        nm.firstChild.ondblclick = ondblclick_2
        names.appendChild(nm)
        row = el("div", "trow")
        row.dataset.t = ti
        def ondragover_3(e):
            if e.dataTransfer.types.includes("text/vida-asset"):
                e.preventDefault()
        row.ondragover = ondragover_3
        def ondrop_3(e):
            id = e.dataTransfer.getData("text/vida-asset")
            if not id:
                return
            e.preventDefault()
            x = e.clientX - row.getBoundingClientRect().left
            a = V.assets[id]
            c = V.makeClip(a.type, {"asset": id, "dur": 5 if a.type == "image" else Math.max(0.2, a.dur or 5), "name": a.name})
            c.start = Math.max(0, x / pps)
            c.track = ti
            p.clips.push(c)
            sel = c.id
            commit()
            buildTimeline()
            renderInspector()
            renderNow()
        row.ondrop = ondrop_3
        def keep_c_4(c):
            return c.track == ti
        def each_c_3(c):
            return row.appendChild(clipEl(c))
        p.clips.filter(keep_c_4).forEach(each_c_3)
        tracksEl.appendChild(row)
    p.tracks.forEach(each_tr)
    $("tlinner").style.minHeight = 28 + camH + p.tracks.length * ROWH + "px"
    placePlayhead()
# ---------- little audio lines on sound clips: the file is read once for its loudness, then bars are drawn from the part of the sound the clip uses ----------
def peaksOf(a):
    if not a or not a.blob:
        return None
    if a.peaks:
        return a.peaks if a.peaks.data else None
    if a.peaksBusy:
        return None
    a.peaksBusy = True
    async def fn_10():
        try:
            AC = window.OfflineAudioContext or window.webkitOfflineAudioContext
            ab = await new AC(1, 1, 44100).decodeAudioData(await a.blob.arrayBuffer())
            ch = ab.getChannelData(0)
            per = 50
            const n = Math.max(1, Math.ceil(ab.duration * per))
            size = Math.max(1, Math.floor(ch.length / n))
            step = Math.max(1, size / 48 | 0)
            data = Float32Array(n)
            top = 1e-6
            cfor let i = 0; i < n; i += 1:
                m = 0
                const e = Math.min(ch.length, i * size + size)
                cfor let j = i * size; j < e; j += step:
                    v = Math.abs(ch[j])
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
    fn_10()
    return None
def waveEl(c, a):
    const cv = el("canvas", "wave")
    w = Math.max(4, c.dur * pps - 24)
    h = ROWH - 8
    dpr = Math.min(2, window.devicePixelRatio or 1)
    pw = Math.min(4096, Math.ceil(w * dpr))
    k = pw / w
    cv.width = pw
    cv.height = Math.ceil(h * dpr)
    g = cv.getContext("2d")
    pk = peaksOf(a)
    gap = Math.max(4, w / 1800 * 4)
    g.lineCap = "round"
    g.strokeStyle = "#0891b2"
    g.lineWidth = 2 * Math.min(dpr, k)
    cfor let x = 2; x < w - 1; x += gap:
        let amp
        if pk:
            t = V.srcTime(c, x / w * c.dur)
            i = Math.floor(t * pk.per)
            amp = pk.data[Math.min(pk.data.length - 1, Math.max(0, i))]
        else:
            amp = 0.18 + 0.1 * Math.sin(x * 0.7 + c.start * 5)
        # quiet placeholder bars until the file has been read
        bh = Math.max(3, amp * (h - 10)) * dpr
        X = x * k
        cy = cv.height / 2
        g.beginPath()
        g.moveTo(X, cy - bh / 2)
        g.lineTo(X, cy + bh / 2)
        g.stroke()
    return cv
# ---------- the easing graph between two keyframes: from a button on the row, a chip on the clip, or the Graph button above the timeline ----------
def segAt(c, prop, tl):
    ks = V.kfList(c, prop)
    cfor let i = 0; i < ks.length - 1; i += 1:
        if tl >= ks[i].t - 1e-6 and tl < ks[i + 1].t - 1e-6:
            return {"a": ks[i], "b": ks[i + 1]}
    return None
def graphAtPlayhead():
    c = selClip()
    if not c:
        return toast("Select a clip that has keyframes first")
    def map_pr_2(pr):
        return {"pr": pr, "s": segAt(c, pr, tl)}
    def keep_x(x):
        return x.s
    tl = clamp(T - c.start, 0, c.dur)
    found = Object.keys(c.kf or {}).map(map_pr_2).filter(keep_x)
    if not found.length:
        return toast("Move the playhead between two keyframes first (the orange diamonds)")
    def map_x(x):
        return {"pr": x.pr, "k": x.s.a}
    easeDialog(c, found[0].pr, found[0].s.a, found.map(map_x) if found.length > 1 else None)
$("graphbtn").onclick = graphAtPlayhead
def clipEl(c):
    d = el("div", "clip " + c.type + (" sel" if c.id == sel else ""))
    d.dataset.id = c.id
    d.style.left = c.start * pps + "px"
    d.style.width = Math.max(8, c.dur * pps) + "px"
    a = V.assets[c.asset]
    if a and c.type == "image":
        d.style.backgroundImage = "url(\"" + a.url + "\")"
    elif a and a.thumb:
        d.style.backgroundImage = "url(\"" + a.thumb + "\")"
    if c.type == "audio":
        d.appendChild(waveEl(c, a))
    d.appendChild(el("span", "", esc(c.text.text.split("\n")[0] if c.type == "text" else c.name or c.type)))
    d.appendChild(el("i", "edge l"))
    d.appendChild(el("i", "edge r"))
    if c.id == sel:
        def each_pr_2(pr, pi):
            def each_k_3(k):
                dot = el("i", "kdot" + (" dim" if kfFocus and kfFocus != grp(pr) else ""))
                dot.style.left = k.t * pps + "px"
                d.appendChild(dot)
            c.kf[pr].forEach(each_k_3)
            cfor let i = 0; i < c.kf[pr].length - 1; i += 1:
                a0 = c.kf[pr][i]
                b0 = c.kf[pr][i + 1]
                wpx = (b0.t - a0.t) * pps
                if wpx < 30:
                    continue
                ln = el("i", "ksegline" + (" has" if a0.ep or a0.e and a0.e != "easeInOut" else "") + (" dim" if kfFocus and kfFocus != grp(pr) else ""))
                ln.title = V.PROPS[pr].label + ": a custom curve is set between these keyframes" if a0.ep or a0.e and a0.e != "easeInOut" else ""
                ln.style.left = a0.t * pps + "px"
                ln.style.width = wpx + "px"
                d.appendChild(ln)
                # (the little graph buttons that used to sit here are gone: the Graph button and the inspector rows open the curve editor)
        Object.keys(c.kf or {}).forEach(each_pr_2)
    def on_pointerdown_5(e):
        return clipDown(e, c, d)
    d.addEventListener("pointerdown", on_pointerdown_5)
    return d
# when Snap is on, the playhead also snaps to the start and end of every clip (and to 0); it returns the snapped time and whether it snapped
def snapPlayhead(t):
    if not snapOn:
        return [t, False]
    best = t
    bd = 8 / pps
    hit = False
    def map_c(c):
        return [c.start, c.start + c.dur]
    def each_x_3(x):
        dd = Math.abs(x - t)
        if dd < bd:
            bd = dd
            best = x
            hit = True
    [0].concat(*P().clips.map(map_c)).forEach(each_x_3)
    return [best, hit]
def snapTime(t, skipId, edgeToo):
    if not snapOn:
        return t
    tol = 8 / pps
    best = t
    bd = tol
    cand = [0, T]
    def each_c_4(c):
        if c.id != skipId:
            cand.push(c.start, c.start + c.dur)
    P().clips.forEach(each_c_4)
    def each_x_4(x):
        dd = Math.abs(x - t)
        if dd < bd:
            bd = dd
            best = x
    cand.forEach(each_x_4)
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
    maxSrc = a.dur or 1e9 if a and c.type != "image" else 1e9
    moved = False
    def mv(ev):
        moved = True
        dt = (ev.clientX - x0) / pps
        if edge == "l":
            let ns = snapTime(o.start + dt, c.id)
            delta = ns - o.start
            delta = clamp(delta, -o.start, o.dur - 0.1)
            if c.type == "video" or c.type == "audio":
                delta = Math.max(delta, -o.in / c.speed) if c.speed > 0 else delta
            c.start = o.start + delta
            c.dur = o.dur - delta
            c.in = V.srcTime({"in": o.in, "speed": c.speed, "kf": c.kf}, delta)
        elif edge == "r":
            ne = snapTime(o.start + o.dur + dt, c.id)
            nd = Math.max(0.1, ne - o.start)
            if c.type == "video" or c.type == "audio":
                rate = (V.srcTime(c, o.dur) - c.in) / o.dur
                if rate > 0:
                    nd = Math.min(nd, (maxSrc - o.in) / rate)
            c.dur = nd
        else:
            let ns = Math.max(0, o.start + dt)
            s1 = snapTime(ns, c.id)
            s2 = snapTime(ns + o.dur, c.id) - o.dur
            ns = s1 if Math.abs(s1 - ns) <= Math.abs(s2 - ns) else s2
            c.start = Math.max(0, ns)
            rows = tracksEl.getBoundingClientRect()
            ti = clamp(Math.floor((ev.clientY - rows.top) / ROWH), 0, P().tracks.length - 1)
            if not P().tracks[ti].locked:
                c.track = ti
        buildTimeline()
        updateTime()
        requestRender()
    def up():
        window.removeEventListener("pointermove", mv)
        window.removeEventListener("pointerup", up)
        if moved:
            commit()
            renderInspector()
    window.addEventListener("pointermove", mv)
    window.addEventListener("pointerup", up)
def placePlayhead():
    $("playhead").style.left = T * pps + "px"
def followPlayhead():
    x = T * pps
    l = scroll.scrollLeft
    w = scroll.clientWidth
    if x > l + w - 40:
        scroll.scrollLeft = x - 80
    elif x < l:
        scroll.scrollLeft = Math.max(0, x - 80)
def on_scroll():
    names.scrollTop = scroll.scrollTop
scroll.addEventListener("scroll", on_scroll)
def on_pointerdown_6(e):
    pause()
    def set(ev):
        r = $("tlinner").getBoundingClientRect()
        t, hit = snapPlayhead((ev.clientX - r.left) / pps)
        $("playhead").classList.toggle("snapped", hit)
        seek(t)
    set(e)
    def mv(ev):
        return set(ev)
    def up():
        $("playhead").classList.remove("snapped")
        window.removeEventListener("pointermove", mv)
        window.removeEventListener("pointerup", up)
    window.addEventListener("pointermove", mv)
    window.addEventListener("pointerup", up)
ruler.addEventListener("pointerdown", on_pointerdown_6)
def on_pointerdown_7(e):
    if e.target.classList.contains("trow"):
        select(None)
        r = $("tlinner").getBoundingClientRect()
        pause()
        seek(snapPlayhead((e.clientX - r.left) / pps)[0])
tracksEl.addEventListener("pointerdown", on_pointerdown_7)
def oninput_4(e):
    pps = +e.target.value
    buildTimeline()
$("tzoom").oninput = oninput_4
def onclick_43():
    $("tzoom").value = pps = clamp(pps * 1.3, 10, 400)
    buildTimeline()
$("tzin").onclick = onclick_43
def onclick_44():
    $("tzoom").value = pps = clamp(pps / 1.3, 10, 400)
    buildTimeline()
$("tzout").onclick = onclick_44
def onclick_45():
    snapOn = not snapOn
    $("snap").classList.toggle("on", snapOn)
$("snap").onclick = onclick_45
$("snap").classList.add("on")
def onclick_46():
    autoKey = not autoKey
    $("autokey").classList.toggle("on", autoKey)
    toast("Auto-key is on: changes at the playhead make keyframes" if autoKey else "Auto-key is off")
$("autokey").onclick = onclick_46
def onclick_47():
    P().tracks.unshift({"id": V.uid(), "name": "Layer " + (P().tracks.length + 1)})
    def each_c_5(c):
        return (c.track++)
    P().clips.forEach(each_c_5)
    commit()
    buildTimeline()
$("addtrack").onclick = onclick_47
# split, duplicate, delete
def splitAt():
    pause()
    c = selClip()
    if not c or T <= c.start + 0.03 or T >= c.start + c.dur - 0.03:
        def keep_x_2(x):
            return T > x.start + 0.03 and T < x.start + x.dur - 0.03
        def compare_a_2(a, b):
            return a.track - b.track
        c = P().clips.filter(keep_x_2).sort(compare_a_2)[0]
    if not c:
        toast("Put the playhead inside a clip to split it")
        return
    cut = T - c.start
    b = JSON.parse(JSON.stringify(c))
    b.id = V.uid()
    b.start = T
    b.dur = c.dur - cut
    b.in = V.srcTime(c, cut)
    def each_pr_3(pr):
        def each_k_4(k):
            k.t -= cut
        return b.kf[pr].forEach(each_k_4)
    Object.keys(b.kf or {}).forEach(each_pr_3)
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
def clipDB():
    def fn_ok_3(ok, no):
        r = indexedDB.open("vida-clipboard", 1)
        def onupgradeneeded_2():
            return r.result.createObjectStore("kv")
        r.onupgradeneeded = onupgradeneeded_2
        def onsuccess_2():
            return ok(r.result)
        r.onsuccess = onsuccess_2
        def onerror_3():
            return no(r.error)
        r.onerror = onerror_3
    return Promise(fn_ok_3)
def clipPut(v):
    def then_db(db):
        def fn_ok_4(ok, no):
            t = db.transaction("kv", "readwrite")
            t.objectStore("kv").put(v, "clip")
            def oncomplete_2():
                return ok()
            t.oncomplete = oncomplete_2
            def onerror_4():
                return no(t.error)
            t.onerror = onerror_4
        return Promise(fn_ok_4)
    return clipDB().then(then_db)
def clipGet():
    def then_db_2(db):
        def fn_ok_5(ok, no):
            q = db.transaction("kv", "readonly").objectStore("kv").get("clip")
            def onsuccess_3():
                return ok(q.result)
            q.onsuccess = onsuccess_3
            def onerror_5():
                return no(q.error)
            q.onerror = onerror_5
        return Promise(fn_ok_5)
    return clipDB().then(then_db_2)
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
    toast(("Cut " if cut else "Copied ") + (c.name or c.type) + ". Press Ctrl+V to paste it here or in another video")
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
    if not rec or not rec.clip:
        toast("Copy a clip first (Ctrl+C)")
        return
    b = JSON.parse(JSON.stringify(rec.clip))
    b.id = V.uid()
    if b.fxs:
        def each_f_4(f):
            f.id = V.uid()
        b.fxs.forEach(each_f_4)
    if rec.asset and rec.asset.blob:
        have = V.assets[rec.asset.id]
        if not have or have.name != rec.asset.name:
            na = {"id": V.uid(), "name": rec.asset.name, "type": rec.asset.type, "blob": rec.asset.blob, "url": URL.createObjectURL(rec.asset.blob), "w": rec.asset.w, "h": rec.asset.h, "dur": rec.asset.dur}
            V.assets[na.id] = na
            V.store.saveAsset(na)
            if na.type == "video":
                def then_2():
                    renderLeft()
                    buildTimeline()
                thumbOf(na).then(then_2)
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
    toast("Pasted " + (b.name or b.type) + " at the playhead")
def refreshPasteBtn():
    def then_r(r):
        const pb = document.getElementById("paste")
        if pb:
            pb.disabled = not (r and r.clip)
            pb.title = "Paste " + (r.clip.name or r.clip.type) + " at the playhead (Ctrl+V)" if r and r.clip else "Nothing copied yet (select a clip and press Ctrl+C)"
    def on_error():
        pass
    clipGet().then(then_r).catch(on_error)
def delClip():
    c = selClip()
    if not c:
        return
    V.dropMedia(c.id)
    def keep_x_3(x):
        return x.id != c.id
    P().clips = P().clips.filter(keep_x_3)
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
block:
    cb = $("copy")
    cu = $("cut")
    pb = $("paste")
    cb.innerHTML = V.icon("copy")
    cu.innerHTML = V.icon("cut")
    pb.innerHTML = V.icon("paste")
    def onclick_48():
        return copyClip(False)
    cb.onclick = onclick_48
    def onclick_49():
        return copyClip(True)
    cu.onclick = onclick_49
    pb.onclick = pasteClip
    refreshPasteBtn()
    addEventListener("focus", refreshPasteBtn)
# the timeline height
def on_pointerdown_8(e):
    h0 = $("timeline").getBoundingClientRect().height
    y0 = e.clientY
    def mv(ev):
        document.documentElement.style.setProperty("--tlh", clamp(h0 + (y0 - ev.clientY) + 18, 150, innerHeight - 260) + "px")
        sizeStage()
        drawOverlay()
    def up():
        window.removeEventListener("pointermove", mv)
        window.removeEventListener("pointerup", up)
    window.addEventListener("pointermove", mv)
    window.addEventListener("pointerup", up)
$("vsplit").addEventListener("pointerdown", on_pointerdown_8)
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
    def on_input_2():
        x = parseFloat(i.value)
        if isFinite(x):
            f(x)
    i.addEventListener("input", on_input_2)
    return i
def sld(v, lo, hi, step, f):
    i = el("input")
    i.type = "range"
    i.min = lo
    i.max = hi
    i.step = step
    i.value = v
    def on_input_3():
        return f(parseFloat(i.value))
    i.addEventListener("input", on_input_3)
    return i
def sel2(list, v, f):
    s = el("select")
    def each_o(o):
        op = el("option", "", esc(o[1]))
        op.value = o[0]
        if o[0] == v:
            op.selected = True
        s.appendChild(op)
    list.forEach(each_o)
    def onchange_7():
        return f(s.value)
    s.onchange = onchange_7
    return s
def touchC():
    renderNow()
    commitSoon()
# a Media value: the same diamond and easing button as the Transform values
def mediaRow(c, prop, o):
    def_ = V.PROPS[prop]
    log = not not def_.log
    def now():
        return clamp(T - c.start, 0, c.dur)
    ctl = el("div", "ctl")
    diamond = el("button", "kf", V.icon("key"))
    gbtn = el("button", "eseg", V.icon("curve"))
    def lg(hz):
        return Math.log(hz / V.FILTER_MIN) / Math.log(V.FILTER_MAX / V.FILTER_MIN)
    def hz(t):
        return Math.round(V.FILTER_MIN * Math.pow(V.FILTER_MAX / V.FILTER_MIN, t))
    let n = None
    sl = None
    def show(v):
        if not n or document.activeElement == n:
            return
        n.value = r2(v) if not log else ("Off" if (v <= V.FILTER_MIN if prop == "hp" else v >= V.FILTER_MAX) else (Math.round(v / 100) / 10 + " kHz" if v >= 1000 else Math.round(v) + " Hz"))
    def setDiamond():
        t = now()
        gbtn.style.display = "" if segAt(c, prop, t) else "none"
        diamond.classList.toggle("has", V.kfList(c, prop).length > 0)
        diamond.classList.toggle("on", not not V.keyAt(c, prop, t))
    def put(v):
        setProp(c, prop, v)
        if prop == "speed":
            buildTimeline()
        touchC()
        setDiamond()
        refreshKeyList()
    def update():
        v = V.valueAt(c, prop, now())
        sl.value = lg(v) if log else v
        show(v)
        setDiamond()
    def sld_fn_t(t):
        v = hz(t)
        put(v)
        show(v)
    def sld_fn_x_2(x):
        put(x)
        show(x)
    sl = sld(0, 0, 1, 0.005, sld_fn_t) if log else sld(0, o.lo, o.hi, def_.step, sld_fn_x_2)
    if log:
        n = el("input")
        n.type = "text"
        n.readOnly = True
    elif o.box:
        def num_fn_x_4(x):
            v = clamp(x, o.min, o.max)
            if prop == "speed" and v > 0:
                v = Math.max(0.05, v)
            put(v)
            sl.value = v
        n = num(0, num_fn_x_4, {"step": def_.step})
    gbtn.title = "Easing graph between these two keyframes"
    def onclick_50():
        g = segAt(c, prop, now())
        if g:
            easeDialog(c, prop, g.a)
    gbtn.onclick = onclick_50
    diamond.title = "Keyframe: " + def_.label + " at the playhead"
    def onclick_51():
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
    diamond.onclick = onclick_51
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
    def num_fn_x_5(x):
        setProp(c, prop, x)
        sl.value = x
        touchC()
        setDiamond()
        refreshKeyList()
    def sld_fn_x_3(x):
        setProp(c, prop, x)
        n.value = r2(x)
        touchC()
        setDiamond()
        refreshKeyList()
    v = V.valueAt(c, prop, tl)
    const n = num(r2(v), num_fn_x_5, {"step": def_.step})
    sl = sld(v, lo, hi, def_.step, sld_fn_x_3)
    n.classList.add("num")
    gbtn = el("button", "eseg", V.icon("curve"))
    gbtn.title = "Easing graph between these two keyframes"
    def onclick_52():
        s = segAt(c, prop, clamp(T - c.start, 0, c.dur))
        if s:
            easeDialog(c, prop, s.a)
    gbtn.onclick = onclick_52
    def setDiamond():
        sg = segAt(c, prop, clamp(T - c.start, 0, c.dur))
        gbtn.style.display = "" if sg else "none"
        t = clamp(T - c.start, 0, c.dur)
        diamond.classList.toggle("has", V.kfList(c, prop).length > 0)
        diamond.classList.toggle("on", not not V.keyAt(c, prop, t))
    diamond.title = "Keyframe: " + def_.label + " at the playhead"
    setDiamond()
    def onclick_53():
        t = clamp(T - c.start, 0, c.dur)
        ex = V.keyAt(c, prop, t)
        if ex:
            V.delKey(c, prop, ex)
        else:
            V.setKey(c, prop, t, V.valueAt(c, prop, t))
        setDiamond()
        def each_f_5(f):
            return f()
        valueRefs.forEach(each_f_5)
        touchC()
        buildTimeline()
        refreshKeyList()
    diamond.onclick = onclick_53
    ctl.append(gbtn, diamond, sl, n)
    def push_fn():
        t = clamp(T - c.start, 0, c.dur)
        x = V.valueAt(c, prop, t)
        if document.activeElement != n:
            n.value = r2(x)
        sl.value = x
        setDiamond()
    valueRefs.push(push_fn)
    return fr(def_.label, ctl)
# ---------- crop: cut away the edges of a picture or video (sliders, ready-made shapes, or drag the edges on the canvas) ----------
def cropSection(c):
    s = sec("Crop")
    def cr():
        return c.crop or (c.crop := {"l": 0, "t": 0, "r": 0, "b": 0})
    on = V.cropEdit == c.id
    tb = el("button", "btn" + (" on" if on else ""), "Done cropping" if on else "Crop on the picture")
    tb.type = "button"
    def onclick_54():
        V.cropEdit = None if on else c.id
        renderInspector()
        drawOverlay()
        renderNow()
    tb.onclick = onclick_54
    s.appendChild(fr("Edges", tb))
    rows = {}
    def each_13([k, label]):
        w = el("div", "ctl")
        const n = el("input")
        n.type = "text"
        n.className = "num"
        n.readOnly = True
        def show():
            n.value = Math.round((c.crop and c.crop[k] or 0) * 100) + "%"
        def sld_fn_v(v):
            k2 = cr()
            k2[k] = v
            tot = k2.l + k2.r if k == "l" or k == "r" else k2.t + k2.b
            if tot > 0.95:
                k2[k] = v - (tot - 0.95)
                sl.value = k2[k]
            show()
            touchC()
            drawOverlay()
        sl = sld(c.crop and c.crop[k] or 0, 0, 0.9, 0.005, sld_fn_v)
        rows[k] = {"sl": sl, "show": show}
        w.appendChild(sl)
        show()
        w.appendChild(n)
        s.appendChild(fr(label, w))
    [["l", "Left"], ["t", "Top"], ["r", "Right"], ["b", "Bottom"]].forEach(each_13)
    def sync():
        def each_k_5(k):
            rows[k].sl.value = c.crop and c.crop[k] or 0
            rows[k].show()
        Object.keys(rows).forEach(each_k_5)
        touchC()
        drawOverlay()
    asp = el("div", "ctl")
    asp.style.cssText = "flex-wrap:wrap;gap:4px"
    def each_14([label, A]):
        b = el("button", "btn", label)
        b.type = "button"
        b.title = "Crop to " + label + ", in the middle" if A else "Remove the crop"
        def onclick_55():
            if not A:
                c.crop = None
            else:
                z = V.sizeOf(c)
                F = z.w / z.h
                k = cr()
                k.l = k.r = k.t = k.b = 0
                if A > F:
                    k.t = k.b = (1 - F / A) / 2
                else:
                    k.l = k.r = (1 - A / F) / 2
            sync()
        b.onclick = onclick_55
        asp.appendChild(b)
    [["Free", None], ["1:1", 1], ["16:9", 16 / 9], ["9:16", 9 / 16], ["4:3", 4 / 3], ["3:4", 3 / 4]].forEach(each_14)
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
        def find_q(q):
            return "cl:" + q.id == sel
        lf = V.cam().layers.find(find_q)
        if lf:
            camLayerInspector(lf)
            return
        sel = "camera"
        buildTimeline()
        camInspector()
        return
    c = selClip()
    if not c:
        p = P()
        rbody.appendChild(el("div", "h", "Project"))
        rbody.appendChild(el("p", "note", "Nothing is selected. Click a clip on the timeline or an object in the preview to edit it."))
        rbody.appendChild(fr("Size", el("span", "dim", p.w + " × " + p.h)))
        rbody.appendChild(fr("Frame rate", el("span", "dim", p.fps + " fps")))
        rbody.appendChild(fr("Length", el("span", "dim", fmt(V.endTime()))))
        b = el("button", "btn", V.icon("size") + "Canvas settings")
        b.onclick = canvasDialog
        rbody.appendChild(b)
        rbody.appendChild(el("div", "h", "Shortcuts"))
        rbody.appendChild(el("p", "note", "Space play or pause. S split at the playhead. Left and Right step a frame (hold Shift for a second). Delete removes the clip. Ctrl+D duplicates. Ctrl+C, Ctrl+X and Ctrl+V copy, cut and paste a clip, even into another video. Ctrl+Z undoes. In the preview, drag to move, use the corners to scale and the orange dot to rotate. To look around: H is the Hand tool, the wheel or a two finger swipe moves the view, Ctrl and the wheel zoom to the pointer, + and - zoom, 0 fits, 1 is actual size, F zooms to the picked clip, and clicking the pixel numbers jumps to any spot."))
        return
    nameRow = el("div", "h", V.icon("solid" if c.type == "solid" else c.type) + " " + esc(c.type) + " clip")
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
        ak = el("p", "note", "The orange diamond makes a keyframe at the playhead. Move the playhead, change a value, and Vida animates between the keyframes.")
        rbody.appendChild(ak)
    # type-specific
    if c.type == "text":
        textSection(c)
    elif c.type == "shape":
        shapeSection(c)
    elif c.type == "solid":
        const s = sec("Color")
        i = el("input")
        i.type = "color"
        i.value = c.color or "#22d3ee"
        def oninput_5():
            c.color = i.value
            touchC()
        i.oninput = oninput_5
        s.appendChild(fr("Fill", i))
        rbody.appendChild(s)
    else:
        const s = sec("Sound" if c.type == "audio" else "Media")
        s.appendChild(mediaRow(c, "speed", {"lo": 0, "hi": 4, "box": True, "min": 0, "max": 8}))
        # high-pass (cuts the low rumble) and low-pass (cuts the hiss and the highs); the slider is spaced by pitch, so the middle feels even
        if c.type != "image":
            s.appendChild(mediaRow(c, "hp", {}))
            s.appendChild(mediaRow(c, "lp", {}))
            s.appendChild(mediaRow(c, "vol", {"lo": 0, "hi": 2, "box": True, "min": 0, "max": 2}))
        if c.type != "audio":
            s.appendChild(mediaRow(c, "round", {"lo": 0, "hi": 300}))
        rbody.appendChild(s)
    if c.type == "image" or c.type == "video":
        cropSection(c)
    if c.type != "audio":
        an = sec("Animation")
        def sel2_fn_v_2(v):
            c.animIn = v
            touchC()
        an.appendChild(fr("Intro", sel2(V.ANIMS, c.animIn, sel2_fn_v_2)))
        def sel2_fn_v_3(v):
            c.animOut = v
            touchC()
        an.appendChild(fr("Outro", sel2(V.ANIMS, c.animOut, sel2_fn_v_3)))
        def sel2_fn_v_4(v):
            c.loopAnim = v
            touchC()
        an.appendChild(fr("Loop", sel2(V.LOOPS, c.loopAnim, sel2_fn_v_4)))
        def sld_fn_v_2(v):
            c.animDur = v
            touchC()
        an.appendChild(fr("Speed of intro", sld(c.animDur, 0.1, 2.5, 0.05, sld_fn_v_2)))
        rbody.appendChild(an)
    if c.type != "audio":
        fxSection(c)
    fd = sec("Fades")
    def sld_fn_v_3(v):
        c.fadeIn = v
        touchC()
    fd.appendChild(fr("Fade in", sld(c.fadeIn, 0, Math.min(5, c.dur), 0.05, sld_fn_v_3)))
    def sld_fn_v_4(v):
        c.fadeOut = v
        touchC()
    fd.appendChild(fr("Fade out", sld(c.fadeOut, 0, Math.min(5, c.dur), 0.05, sld_fn_v_4)))
    rbody.appendChild(fd)
    if c.type != "audio":
        fx = sec("Color and blur")
        js(r"""V.FXKEYS.forEach(([, k, lo, hi]) => fx.appendChild(mediaRow(c, 'fx_' + k, { lo: lo, hi: hi })));""")
        def sel2_fn_v_5(v):
            c.blend = v
            touchC()
        fx.appendChild(fr("Blend", sel2([["source-over", "Normal"], ["screen", "Screen"], ["multiply", "Multiply"], ["overlay", "Overlay"], ["lighter", "Add"], ["difference", "Difference"], ["hard-light", "Hard light"]], c.blend, sel2_fn_v_5)))
        rs = el("button", "btn", "Reset effects")
        def onclick_56():
            c.fx = V.defaultFx()
            c.blend = "source-over"
            def each_f_6(f):
                if c.kf:
                    del c.kf["fx_" + f[1]]
            V.FXKEYS.forEach(each_f_6)
            buildTimeline()
            touchC()
            renderInspector()
        rs.onclick = onclick_56
        fx.appendChild(rs)
        rbody.appendChild(fx)
    tm = sec("Timing")
    def num_fn_x_6(x):
        c.start = Math.max(0, x)
        buildTimeline()
        touchC()
    tm.appendChild(fr("Starts at", num(r2(c.start), num_fn_x_6, {"step": 0.1})))
    def num_fn_x_7(x):
        c.dur = Math.max(0.1, x)
        buildTimeline()
        touchC()
    tm.appendChild(fr("Length", num(r2(c.dur), num_fn_x_7, {"step": 0.1})))
    rbody.appendChild(tm)
    kfs = sec("Keyframes")
    kfs.id = "kfsec"
    rbody.appendChild(kfs)
    refreshKeyList()
def refreshKeyList():
    s = document.getElementById("kfsec")
    c = selClip()
    if not s or not c:
        return
    def each_n_4(n):
        return n.remove()
    Array.from(s.querySelectorAll(".kfrow, .note")).forEach(each_n_4)
    any = False
    def each_pr_4(pr):
        def each_k_6(k):
            any = True
            r = el("div", "kfrow kfc")
            hd = el("div", "kfh")
            bd = el("div", "kfb")
            hd.appendChild(el("b", "kfn", V.PROPS[pr].label.replace("Position ", "")))
            def num_fn_x_8(x):
                tw = V.twinKey(c, pr, k)
                nt = Math.max(0, x - c.start)
                k.t = nt
                def compare_a_3(a, b):
                    return a.t - b.t
                c.kf[pr].sort(compare_a_3)
                if tw:
                    tw.t = nt
                    def compare_a_4(a, b):
                        return a.t - b.t
                    c.kf[V.TWIN[pr]].sort(compare_a_4)
                buildTimeline()
                touchC()
            tn = num(r2(k.t + c.start), num_fn_x_8, {"step": 0.05})
            tn.style.height = "26px"
            tn.style.width = "62px"
            tw2 = el("span", "kft")
            tw2.append(el("i", "", "at"), tn, el("i", "", "s"))
            hd.appendChild(el("span", "sp"))
            hd.appendChild(tw2)
            x = el("button", "x", V.icon("x"))
            x.title = "Delete this keyframe"
            def onclick_57():
                V.delKey(c, pr, k)
                buildTimeline()
                touchC()
                renderInspector()
            x.onclick = onclick_57
            hd.appendChild(x)
            def num_fn_x2(x2):
                k.v = x2
                touchC()
            vn = num(r2(k.v), num_fn_x2, {"step": V.PROPS[pr].step})
            vn.style.height = "32px"
            vn.title = "Value at this keyframe"
            gb = el("button", "egb")
            gb.title = "Open the easing graph"
            gb.appendChild(miniCurve(k))
            def onclick_58():
                return easeDialog(c, pr, k)
            gb.onclick = onclick_58
            bd.appendChild(vn)
            def ease_pick_fn_e(e):
                k.e = e
                tw = V.twinKey(c, pr, k)
                if tw:
                    tw.e = e
                    tw.ep = JSON.parse(JSON.stringify(k.ep)) if k.ep else None
                gb.replaceChildren(miniCurve(k))
                touchC()
            bd.appendChild(easePick(k.e, ease_pick_fn_e))
            bd.appendChild(gb)
            r.appendChild(hd)
            r.appendChild(bd)
            s.appendChild(r)
        return c.kf[pr].forEach(each_k_6)
    Object.keys(c.kf or {}).forEach(each_pr_4)
    if not any:
        s.appendChild(el("p", "note", "No keyframes yet. Click an orange diamond next to a value."))
def refreshInspectorValues(force):
    if not force and document.activeElement and regex(r"INPUT|SELECT|TEXTAREA", "").test(document.activeElement.tagName) and rbody.contains(document.activeElement):
        def each_f_7(f):
            return f()
        valueRefs.forEach(each_f_7)
        return
    def each_f_8(f):
        return f()
    valueRefs.forEach(each_f_8)
# ---------- gradient fill for text and shapes (with optional movement) ----------
def gradBlock(host, o, seedA, seedB):
    wrap = el("div", "gradbox")
    host.appendChild(wrap)
    def draw():
        wrap.textContent = ""
        g = o.grad
        on = not not (g and g.on)
        tg = el("button", "btn sm gradtg" + (" on" if on else ""), V.icon("gradient") + ("Gradient fill is on" if on else "Gradient fill"))
        tg.type = "button"
        tg.title = "Fill with a gradient instead of one color"
        def onclick_59():
            if not o.grad:
                o.grad = V.defaultGrad(seedA(), seedB())
            else:
                o.grad.on = not o.grad.on
            touchC()
            draw()
        tg.onclick = onclick_59
        wrap.appendChild(tg)
        if not on:
            return
        const cv = el("canvas", "gradprev")
        cv.width = 240
        cv.height = 34
        wrap.appendChild(cv)
        const cx = cv.getContext("2d")
        t0 = performance.now()
        def fn_11():
            if not cv.isConnected:
                return
            cx.clearRect(0, 0, 240, 34)
            cx.save()
            cx.translate(120, 17)
            cx.fillStyle = V.gradient(cx, g, 240, 34, (performance.now() - t0) / 1000)
            cx.fillRect(-120, -17, 240, 34)
            cx.restore()
            requestAnimationFrame(tick)
        const tick = fn_11
        tick()
        pr = el("div", "gradpre")
        def each_15([n, st]):
            b = el("button", "")
            b.type = "button"
            b.title = n
            b.setAttribute("aria-label", n)
            def map_q_2(q):
                return q[1] + " " + Math.round(q[0] * 100) + "%"
            b.style.background = "linear-gradient(90deg," + st.map(map_q_2).join(",") + ")"
            def onclick_60():
                def map_q_3(q):
                    return q.slice()
                g.stops = st.map(map_q_3)
                touchC()
                draw()
            b.onclick = onclick_60
            pr.appendChild(b)
        V.GRAD_PRESETS.forEach(each_15)
        wrap.appendChild(pr)
        def sel2_fn_v_6(v):
            g.type = v
            touchC()
            draw()
        wrap.appendChild(fr("Shape", sel2([["linear", "Straight line"], ["radial", "Circle from the middle"]], g.type or "linear", sel2_fn_v_6)))
        if (g.type or "linear") == "linear":
            def sld_fn_v_5(v):
                g.angle = v
                touchC()
            wrap.appendChild(fr("Angle", sld(g.angle or 0, 0, 360, 1, sld_fn_v_5)))
        stopsEl = el("div", "gradstops")
        def each_q(q, i):
            row = el("div", "gradstop")
            ci = el("input")
            ci.type = "color"
            ci.value = q[1] if regex(r"^#[0-9a-f]{6}$", "i").test(q[1]) else "#ffffff"
            def oninput_6():
                q[1] = ci.value
                touchC()
            ci.oninput = oninput_6
            def sld_fn_v_6(v):
                q[0] = v
                touchC()
            ps = sld(q[0], 0, 1, 0.01, sld_fn_v_6)
            ps.title = "Where this color sits"
            rm = el("button", "btn sm", V.icon("trash"))
            rm.type = "button"
            rm.title = "Remove this color"
            rm.disabled = g.stops.length <= 2
            def onclick_61():
                g.stops.splice(i, 1)
                touchC()
                draw()
            rm.onclick = onclick_61
            row.append(ci, ps, rm)
            stopsEl.appendChild(row)
        g.stops.forEach(each_q)
        wrap.appendChild(stopsEl)
        add = el("button", "btn sm", V.icon("plus") + "Add a color")
        add.type = "button"
        add.disabled = g.stops.length >= 6
        def onclick_62():
            l = g.stops[g.stops.length - 1]
            g.stops.push([1, l[1]])
            def each_q_2(q, i):
                q[0] = i / (g.stops.length - 1)
            g.stops.forEach(each_q_2)
            touchC()
            draw()
        add.onclick = onclick_62
        wrap.appendChild(add)
        def sel2_fn_v_7(v):
            g.anim = v
            touchC()
            draw()
        wrap.appendChild(fr("Movement", sel2(V.GRAD_ANIMS, g.anim or "none", sel2_fn_v_7)))
        if g.anim and g.anim != "none":
            def sld_fn_v_7(v):
                g.speed = v
                touchC()
            wrap.appendChild(fr("Speed", sld(0.5 if g.speed == None else g.speed, 0.05, 3, 0.05, sld_fn_v_7)))
            wrap.appendChild(el("p", "note", "The moving gradient plays with the video and is in the export. The strip above shows how it moves!"))
    draw()
def textSection(c):
    t = c.text
    s = sec("Text")
    ta = el("textarea")
    ta.value = t.text
    def oninput_7():
        t.text = ta.value
        buildTimeline()
        touchC()
    ta.oninput = oninput_7
    s.appendChild(fr("Words", ta))
    kdb = el("input")
    kdb.type = "checkbox"
    kdb.checked = not not t.kd
    def onchange_8():
        t.kd = kdb.checked
        touchC()
    kdb.onchange = onchange_8
    s.appendChild(fr("Keydown", kdb))
    if t.kd:
        s.appendChild(el("p", "note", "Write Keydown in Words: **bold**, #R#highlight#, =B=gel orb=B=, # Big title and more. It is drawn with the real Keydown styles."))
    def fn_12():
        w = el("div", "ctl")
        def map_f(f):
            return [f[0], f[0]]
        def sel2_fn_v_8(v):
            t.font = v
            touchC()
        w.appendChild(sel2(V.FONTS.map(map_f), t.font, sel2_fn_v_8))
        fb = el("button", "btn sm", "Fonts…")
        fb.type = "button"
        fb.title = "Add your own fonts"
        def onclick_63():
            return RadiiFonts.dialog()
        fb.onclick = onclick_63
        w.appendChild(fb)
        return w
    s.appendChild(fr("Font", fn_12()))
    def fn_13():
        w = el("div", "ctl")
        def num_fn_x_9(x):
            t.size = clamp(x, 6, 600)
            touchC()
        const n = num(t.size, num_fn_x_9)
        def sld_fn_x_4(x):
            t.size = x
            n.value = x
            touchC()
        w.appendChild(sld(t.size, 12, 400, 1, sld_fn_x_4))
        n.classList.add("num")
        w.appendChild(n)
        return w
    s.appendChild(fr("Size", fn_13()))
    col = el("input")
    col.type = "color"
    col.value = t.color if regex(r"^#", "").test(t.color) else "#ffffff"
    def oninput_8():
        t.color = col.value
        touchC()
    col.oninput = oninput_8
    s.appendChild(fr("Color", col))
    if t.kd:
        s.appendChild(el("p", "note", "Gradient fills work on plain text. Turn Keydown off to use one!"))
    else:
        def grad_block_fn():
            return t.color
        def grad_block_fn_2():
            return "#ff8a1f"
        gradBlock(s, t, grad_block_fn, grad_block_fn_2)
    st = el("div", "seg")
    def each_16([k, l]):
        b = el("button", "on" if t[k] else "", l)
        b.style.fontWeight = 900 if k == "bold" else 600
        if k == "italic":
            b.style.fontStyle = "italic"
        def onclick_64():
            t[k] = not t[k]
            b.classList.toggle("on", t[k])
            touchC()
        b.onclick = onclick_64
        st.appendChild(b)
    [["bold", "B"], ["italic", "I"]].forEach(each_16)
    def each_a_2(a):
        b = el("button", "on" if t.align == a else "", a[0].toUpperCase())
        b.title = "Align " + a
        def onclick_65():
            t.align = a
            def each_x_5(x):
                if x.title and x.title.startsWith("Align"):
                    x.classList.toggle("on", x == b)
            Array.from(st.children).forEach(each_x_5)
            touchC()
        b.onclick = onclick_65
        st.appendChild(b)
    ["left", "center", "right"].forEach(each_a_2)
    s.appendChild(fr("Style", st))
    def sld_fn_v_8(v):
        t.spacing = v
        touchC()
    s.appendChild(fr("Spacing", sld(t.spacing or 0, -5, 40, 0.5, sld_fn_v_8)))
    def sld_fn_v_9(v):
        t.stroke = v
        touchC()
    s.appendChild(fr("Outline", sld(t.stroke, 0, 30, 0.5, sld_fn_v_9)))
    sc = el("input")
    sc.type = "color"
    sc.value = t.strokeColor
    def oninput_9():
        t.strokeColor = sc.value
        touchC()
    sc.oninput = oninput_9
    s.appendChild(fr("Outline color", sc))
    def sld_fn_v_10(v):
        t.shadow = v
        touchC()
    s.appendChild(fr("Shadow", sld(t.shadow, 0, 60, 1, sld_fn_v_10)))
    bgOn = el("input")
    bgOn.type = "checkbox"
    bgOn.checked = not not t.bg
    bgc = el("input")
    bgc.type = "color"
    bgc.value = t.bg if regex(r"^#", "").test(t.bg) else "#000000"
    bgw = el("div", "ctl")
    bgw.append(bgOn, bgc)
    def onchange_9():
        t.bg = bgc.value if bgOn.checked else ""
        touchC()
    bgOn.onchange = onchange_9
    def oninput_10():
        if bgOn.checked:
            t.bg = bgc.value
            touchC()
    bgc.oninput = oninput_10
    s.appendChild(fr("Box", bgw))
    rbody.appendChild(s)
def shapeSection(c):
    s0 = c.shape
    s = sec("Shape")
    def sel2_fn_v_9(v):
        s0.kind = v
        touchC()
    s.appendChild(fr("Kind", sel2([["rect", "Rectangle"], ["circle", "Circle"], ["tri", "Triangle"], ["star", "Star"], ["heart", "Heart"], ["arrow", "Arrow"], ["line", "Line"]], s0.kind, sel2_fn_v_9)))
    f1 = el("input")
    f1.type = "color"
    f1.value = s0.fill if regex(r"^#", "").test(s0.fill) else "#22d3ee"
    def oninput_11():
        s0.fill = f1.value
        touchC()
    f1.oninput = oninput_11
    f2 = el("input")
    f2.type = "color"
    f2.value = s0.fill2 if regex(r"^#", "").test(s0.fill2) else "#ff8a1f"
    g2 = el("input")
    g2.type = "checkbox"
    g2.checked = not not s0.fill2
    def oninput_12():
        if g2.checked:
            s0.fill2 = f2.value
            touchC()
    f2.oninput = oninput_12
    def onchange_10():
        s0.fill2 = f2.value if g2.checked else ""
        touchC()
    g2.onchange = onchange_10
    s.appendChild(fr("Fill", f1))
    gw = el("div", "ctl")
    gw.append(g2, f2)
    s.appendChild(fr("Gradient to", gw))
    def grad_block_fn_3():
        return s0.fill
    def grad_block_fn_4():
        return s0.fill2 or "#ff8a1f"
    gradBlock(s, s0, grad_block_fn_3, grad_block_fn_4)
    def sld_fn_v_11(v):
        s0.radius = v
        touchC()
    s.appendChild(fr("Corners", sld(s0.radius, 0, 300, 1, sld_fn_v_11)))
    def sld_fn_v_12(v):
        s0.stroke = v
        touchC()
    s.appendChild(fr("Outline", sld(s0.stroke, 0, 40, 0.5, sld_fn_v_12)))
    sc = el("input")
    sc.type = "color"
    sc.value = s0.strokeColor
    def oninput_13():
        s0.strokeColor = sc.value
        touchC()
    sc.oninput = oninput_13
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
    def each_v(v, i):
        x = 4 + i / 40 * 52
        y = 34 - (v - mn) / (mx - mn or 1) * 28
        g.lineTo(x, y) if i else g.moveTo(x, y)
    pts.forEach(each_v)
    g.stroke()
    return cv
# ---------- the curve picker: a dropdown made here (not the browser's), with a small graph of each curve on the right ----------
# orange graph = an In curve, cyan graph = an Out curve, half and half = In and out
def easeFnByName(n):
    t = V.EASE_TYPES[n]
    def fn_u(u):
        return t.fn(u, t.def)
    return (fn_u) if t else V.EASE[n] or V.EASE.linear
def easeLabel(n):
    def find_x(x):
        return x[0] == n
    return (V.EASE_NAMES.find(find_x) or [n, n])[1]
easeKind = {}
def each_17([g, names, kd]):
    def each_n_5(n):
        easeKind[n] = kd
    return names.forEach(each_n_5)
V.EASE_GROUPS.forEach(each_17)
ezN = 0
def easeMini(n):
    f = easeFnByName(n)
    kd = easeKind[n] or ""
    id = "ezg" + (++ezN)
    d = ""
    cfor let i = 0; i <= 40; i += 1:
        u = i / 40
        v = clamp(f(u), -0.35, 1.35)
        d += ("L" if i else "M") + (4 + u * 56).toFixed(1) + " " + (29 - (v + 0.35) / 1.7 * 24).toFixed(1)
    stroke = "#f97316" if kd == "in" else ("#22d3ee" if kd == "out" else ("url(#" + id + ")" if kd == "inout" else "#64748b"))
    return "<svg class=\"ezm\" viewBox=\"0 0 64 34\" width=\"64\" height=\"34\" aria-hidden=\"true\">" + ("<defs><linearGradient id=\"" + id + "\" x1=\"0\" x2=\"1\"><stop offset=\".42\" stop-color=\"#f97316\"/><stop offset=\".58\" stop-color=\"#22d3ee\"/></linearGradient></defs>" if kd == "inout" else "") + "<rect x=\"4\" y=\"5\" width=\"56\" height=\"24\" rx=\"3\" class=\"ezf\"/><path d=\"" + d + "\" fill=\"none\" stroke=\"" + stroke + "\" stroke-width=\"2.6\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/></svg>"
def easePick(value, onChange):
    btn = el("button", "ez-btn")
    btn.type = "button"
    pop = None
    def paint():
        btn.innerHTML = "<span class=\"ez-name\">" + esc(easeLabel(value)) + "</span>" + easeMini(value) + "<i class=\"ez-car\"></i>"
    paint()
    def away(e):
        if pop and not pop.contains(e.target) and not btn.contains(e.target):
            close()
    def key(e):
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
        def each_18([g, names, kd]):
            pop.appendChild(el("div", "ez-grp " + kd, esc(g)))
            def each_n_6(n):
                it = el("button", "ez-item" + (" on" if n == value else ""), "<span>" + esc(easeLabel(n)) + "</span>" + easeMini(n))
                it.type = "button"
                it.setAttribute("role", "option")
                def onclick_66():
                    value = n
                    paint()
                    close()
                    onChange(n)
                it.onclick = onclick_66
                pop.appendChild(it)
            names.forEach(each_n_6)
        V.EASE_GROUPS.forEach(each_18)
        document.body.appendChild(pop)
        r = btn.getBoundingClientRect()
        h = Math.min(pop.scrollHeight, 360)
        below = innerHeight - r.bottom - 10
        up = below < h and r.top > below
        pop.style.width = Math.max(r.width, 300) + "px"
        pop.style.left = Math.max(8, Math.min(r.left, innerWidth - Math.max(r.width, 300) - 8)) + "px"
        pop.style.maxHeight = Math.max(160, Math.min(360, r.top - 14 if up else below)) + "px"
        if up:
            pop.style.bottom = innerHeight - r.top + 6 + "px"
        else:
            pop.style.top = r.bottom + 6 + "px"
        on = pop.querySelector(".ez-item.on")
        if on:
            pop.scrollTop = on.offsetTop - pop.clientHeight / 2 + 20
            on.focus({"preventScroll": True})
        document.addEventListener("pointerdown", away, True)
        document.addEventListener("keydown", key, True)
    def onclick_67(e):
        e.stopPropagation()
        open()
    btn.onclick = onclick_67
    return btn
def easeDialog(c, pr, k, group):
    kl = V.kfList(c, pr)
    nb = kl[kl.indexOf(k) + 1] or k
    together = group and group.length > 1
    def all_g(g):
        l = V.kfList(c, g.pr)
        n2 = l[l.indexOf(g.k) + 1]
        return n2 and Math.abs(g.k.t - k.t) < 1e-6 and Math.abs(n2.t - nb.t) < 1e-6
    same = together and group.every(all_g)
    def map_g(g):
        return V.PROPS[g.pr].label
    title = group.map(map_g).join(" + ") + (": " + r2(k.t + c.start) + "s to " + r2(nb.t + c.start) + "s" if same else "") if together else V.PROPS[pr].label + ": " + r2(k.t + c.start) + "s to " + r2(nb.t + c.start) + "s"
    m = modal("<h2>" + esc(title) + "</h2><p class=\"note\" style=\"margin:0 0 8px\">" + ("These " + group.length + " things change here, so one curve shapes all of them together. Pick a kind below and shape it." if together else "The curve decides how the value moves from " + r2(k.v) + " to " + r2(nb.v) + ". Pick a kind below and shape it.") + "</p><canvas id=\"egc\" width=\"900\" height=\"520\" style=\"width:100%;border-radius:16px;border:1px solid var(--line);background:#fff;touch-action:none;display:block;margin-bottom:10px\"></canvas><div id=\"egf\"></div><div class=\"row\" style=\"flex-wrap:wrap\"><button class=\"btn\" id=\"egcp\" title=\"Copy this curve so you can paste it on other keyframes, other properties or other layers\">Copy this curve</button><button class=\"btn\" id=\"egps\" title=\"Give this stretch the copied curve\">Paste curve here</button><button class=\"btn\" id=\"egpa\" title=\"Give every stretch between keyframes on this layer the copied curve\">Paste on all of this layer</button><button class=\"btn\" id=\"egd\">Done</button></div>")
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
    def px(u):
        return L + u * (R - L)
    def py(v):
        return B0 - (v - range[0]) / (range[1] - range[0]) * (B0 - T0)
    def unx(x):
        return (x - L) / (R - L)
    def uny(y):
        return range[0] + (B0 - y) / (B0 - T0) * (range[1] - range[0])
    def buildForm():
        form.innerHTML = ""
        def ease_pick_fn_v(v):
            if v == "bezier" and V.EASE_BEZ[k.e]:
                q = V.EASE_BEZ[k.e]
                k.ep = {"x1": q[0], "y1": q[1], "x2": q[2], "y2": q[3]}
            k.e = v
            buildForm()
            buildTimelineSoon()
            touchG()
        form.appendChild(fr("Kind", easePick(k.e, ease_pick_fn_v)))
        t = V.EASE_TYPES[k.e]
        if t:
            p = V.easeParams(k)
            def each_19([key, label, lo, hi, st]):
                def num_fn_x_10(x):
                    k.ep = k.ep or {}
                    k.ep[key] = x
                    s.value = x
                    touchG()
                def sld_fn_x_5(x):
                    k.ep = k.ep or {}
                    k.ep[key] = x
                    n.value = r2(x)
                    touchG()
                w = el("div", "ctl")
                const n = num(r2(p[key]), num_fn_x_10, {"step": st})
                s = sld(p[key], lo, hi, st, sld_fn_x_5)
                n.style.width = "58px"
                w.append(s, n)
                form.appendChild(fr(label, w))
            t.ps.forEach(each_19)
            const rs = el("button", "btn", "Reset this curve")
            def onclick_68():
                k.ep = None
                buildForm()
                touchG()
            rs.onclick = onclick_68
            form.appendChild(rs)
        elif k.e == "cyclic":
            form.appendChild(el("p", "note", "One cycle is drawn by hand and repeated. Drag the yellow dots (the peak, and where the cycle ends) and the white handles (they bend the rise and the fall)."))
            const rs = el("button", "btn", "Reset this curve")
            def onclick_69():
                k.ep = None
                buildForm()
                touchG()
            rs.onclick = onclick_69
            form.appendChild(rs)
        else:
            form.appendChild(el("p", "note", "Drag the two orange handles on the graph to bend this curve into your own." if V.EASE_BEZ[k.e] else "Pick Custom curve, Wave, Spring, Steps or Power under Shape it yourself to design the curve."))
    def touchG():
        if together:
            def each_g(g):
                if g.k != k:
                    g.k.e = k.e
                    g.k.ep = JSON.parse(JSON.stringify(k.ep)) if k.ep else None
            group.forEach(each_g)
        touchC()
    def buildTimelineSoon():
        try:
            buildTimeline()
        except Exception as e:
            pass
    t0 = performance.now()
    def hp():
        return V.easeParams(k) if k.e == "bezier" else ({"x1": V.EASE_BEZ[k.e][0], "y1": V.EASE_BEZ[k.e][1], "x2": V.EASE_BEZ[k.e][2], "y2": V.EASE_BEZ[k.e][3]} if V.EASE_BEZ[k.e] else None)
    # the Cyclic wave's handles, in graph units (time 0 to 1 across, value up): the first cycle is the one that is drawn by hand
    def cyHandles():
        p = V.easeParams(k)
        pk = p.peak * p.period
        x0 = 0
        xe = p.period
        return {"start": [0, 0], "peak": [pk, p.amp], "end": [xe, 0], "rh1": [x0 + p.rx1 * pk, p.ry1 * p.amp], "rh2": [x0 + p.rx2 * pk, p.ry2 * p.amp], "fh1": [pk + p.fx1 * (xe - pk), (1 - p.fy1) * p.amp], "fh2": [pk + p.fx2 * (xe - pk), (1 - p.fy2) * p.amp]}
    def cyHit(q):
        hs = cyHandles()
        best = None
        bd = 40
        def each_n_7(n):
            if n == "start":
                return
            d = Math.hypot(px(hs[n][0]) - q.x, py(hs[n][1]) - q.y)
            if d < bd:
                bd = d
                best = n
        Object.keys(hs).forEach(each_n_7)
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
        elif name == "rh1" or name == "rh2":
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
            const ky = clamp(1 - v / p.amp, -1, 2) if p.amp else 0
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
        step = 1 if range[1] - range[0] > 2.4 else 0.5
        cfor let v = Math.ceil(range[0] / step) * step; v <= range[1] + 1e-6; v += step:
            g.beginPath()
            g.moveTo(L, py(v))
            g.lineTo(R, py(v))
            g.strokeStyle = "#cbd5e1" if v == 0 or v == 1 else "#e2e8f0"
            g.stroke()
            g.fillText(String(Math.round(v * 100) / 100), L - 10, py(v) + 7)
        g.textAlign = "center"
        g.fillText("time between the two keyframes", (L + R) / 2, H - 14)
        g.strokeStyle = "#06b6d4"
        g.lineWidth = 6
        g.lineJoin = "round"
        g.beginPath()
        def each_v_2(v, i):
            x = px(i / 200)
            y = py(v)
            g.lineTo(x, y) if i else g.moveTo(x, y)
        pts.forEach(each_v_2)
        g.stroke()
        g.fillStyle = "#ffffff"
        g.strokeStyle = "#f97316"
        g.lineWidth = 5
        def each_20([u, v]):
            g.beginPath()
            g.arc(px(u), py(v), 11, 0, 7)
            g.fill()
            g.stroke()
        [[0, 0], [1, 1]].forEach(each_20)
        if k.e == "cyclic":
            hs = cyHandles()
            g.strokeStyle = "rgba(100,116,139,.6)"
            g.lineWidth = 2
            g.setLineDash([5, 5])
            pp = V.easeParams(k)
            g.strokeRect(px(0), py(Math.max(pp.amp, 0)), px(pp.period) - px(0), Math.abs(py(0) - py(pp.amp)))
            g.setLineDash([])
            g.strokeStyle = "#94a3b8"
            g.lineWidth = 3
            def each_21([a2, b2]):
                g.beginPath()
                g.moveTo(px(a2[0]), py(a2[1]))
                g.lineTo(px(b2[0]), py(b2[1]))
                g.stroke()
            [[hs.start, hs.rh1], [hs.peak, hs.rh2], [hs.peak, hs.fh1], [hs.end, hs.fh2]].forEach(each_21)
            g.fillStyle = "#10b981"
            g.beginPath()
            g.arc(px(hs.start[0]), py(hs.start[1]), 9, 0, 7)
            g.fill()
            def each_h(h):
                g.fillStyle = "#ffffff"
                g.strokeStyle = "#06b6d4"
                g.lineWidth = 4
                g.beginPath()
                g.arc(px(h[0]), py(h[1]), 13, 0, 7)
                g.fill()
                g.stroke()
            [hs.rh1, hs.rh2, hs.fh1, hs.fh2].forEach(each_h)
            def each_h_2(h):
                g.fillStyle = "#facc15"
                g.beginPath()
                g.arc(px(h[0]), py(h[1]), 15, 0, 7)
                g.fill()
            [hs.peak, hs.end].forEach(each_h_2)
        block:
            p = hp()
            if p:
                g.strokeStyle = "#fdba74"
                g.lineWidth = 3
                g.setLineDash([8, 6])
                def each_22([a, b, x, y]):
                    g.beginPath()
                    g.moveTo(px(a), py(b))
                    g.lineTo(px(x), py(y))
                    g.stroke()
                [[0, 0, p.x1, p.y1], [1, 1, p.x2, p.y2]].forEach(each_22)
                g.setLineDash([])
                def each_23([x, y]):
                    g.fillStyle = "#f97316"
                    g.beginPath()
                    g.arc(px(x), py(y), 14, 0, 7)
                    g.fill()
                    g.fillStyle = "#fff"
                    g.beginPath()
                    g.arc(px(x), py(y), 5, 0, 7)
                    g.fill()
                [[p.x1, p.y1], [p.x2, p.y2]].forEach(each_23)
        const u = (now - t0) / 1800 % 1.35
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
        return {"x": (e.clientX - r.left) / r.width * W, "y": (e.clientY - r.top) / r.height * H}
    cyName = ""
    def on_pointerdown_9(e):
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
            drag = 1 if d1 <= d2 else 2
            cv.setPointerCapture(e.pointerId)
    cv.addEventListener("pointerdown", on_pointerdown_9)
    def on_pointermove_3(e):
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
    cv.addEventListener("pointermove", on_pointermove_3)
    def on_pointerup():
        drag = 0
        cyName = ""
    cv.addEventListener("pointerup", on_pointerup)
    # copy and paste curves: the copied curve (its kind and every setting) waits in V.curveClip, even after you switch to another layer or project
    cpB = m.querySelector("#egcp")
    psB = m.querySelector("#egps")
    paB = m.querySelector("#egpa")
    def clipKind():
        q = V.curveClip
        def find_n(n):
            return n[0] == q.e
        return (V.EASE_NAMES.find(find_n) or [0, q.e])[1] if q else ""
    def syncBtns():
        psB.disabled = paB.disabled = not V.curveClip
        psB.title = "Give this stretch the copied curve (" + clipKind() + ")" if V.curveClip else "Copy a curve first"
        paB.title = "Give every stretch between keyframes on this layer the copied curve (" + clipKind() + ")" if V.curveClip else "Copy a curve first"
    def give(kk):
        kk.e = V.curveClip.e
        kk.ep = JSON.parse(JSON.stringify(V.curveClip.ep)) if V.curveClip.ep else None
    def onclick_70():
        V.curveClip = {"e": k.e, "ep": JSON.parse(JSON.stringify(k.ep)) if k.ep else None}
        try:
            localStorage.setItem("vida.curveClip", JSON.stringify(V.curveClip))
        except Exception as e:
            # private mode
            pass
        syncBtns()
        toast("Curve copied (" + clipKind() + "). Open another stretch, even on another layer, and paste it!")
    cpB.onclick = onclick_70
    def onclick_71():
        if not V.curveClip:
            return
        give(k)
        buildForm()
        buildTimelineSoon()
        touchG()
        toast("Curve pasted!")
    psB.onclick = onclick_71
    def onclick_72():
        if not V.curveClip:
            return
        let n = 0
        def each_q_3(q):
            l = V.kfList(c, q)
            cfor let i = 0; i < l.length - 1; i += 1:
                give(l[i])
                n += 1
        Object.keys(c.kf or {}).forEach(each_q_3)
        buildForm()
        buildTimelineSoon()
        touchC()
        toast("Curve pasted on " + n + (" stretch" if n == 1 else " stretches") + " of this layer!")
    paB.onclick = onclick_72
    if not V.curveClip:
        try:
            V.curveClip = JSON.parse(localStorage.getItem("vida.curveClip") or "null")
        except Exception as e:
            V.curveClip = None
    syncBtns()
    def onclick_73():
        closeModal()
        refreshKeyList()
    m.querySelector("#egd").onclick = onclick_73
    buildForm()
# ---------- canvas settings ----------
def modal(html):
    m = $("modal")
    m.hidden = False
    m.innerHTML = "<div class=\"card\">" + html + "</div>"
    def onclick_74(e):
        if e.target == m:
            closeModal()
    m.onclick = onclick_74
    return m.firstChild
def closeModal():
    $("modal").hidden = True
    $("modal").innerHTML = ""
def canvasDialog():
    p = P()
    c = modal("<h2>Canvas</h2><div class=\"presets\" id=\"szs\"></div><div id=\"szf\"></div><div class=\"row\"><button class=\"btn\" id=\"mc\">Close</button></div>")
    szs = c.querySelector("#szs")
    f = c.querySelector("#szf")
    def each_24([n, w, h, d]):
        b = el("button", "on" if p.w == w and p.h == h else "", n)
        b.title = d
        def onclick_75():
            setCanvas(w, h)
            canvasDialog()
        b.onclick = onclick_75
        szs.appendChild(b)
    V.SIZES.forEach(each_24)
    def num_fn_x_11(x):
        pass
    f.appendChild(fr("Width", num(p.w, num_fn_x_11, {"step": 2})))
    def num_fn():
        pass
    f.appendChild(fr("Height", num(p.h, num_fn, {"step": 2})))
    ins = f.querySelectorAll("input")
    def onchange_11():
        return setCanvas(clamp(Math.round(+ins[0].value) or p.w, 64, 4096), p.h)
    ins[0].onchange = onchange_11
    def onchange_12():
        return setCanvas(p.w, clamp(Math.round(+ins[1].value) or p.h, 64, 4096))
    ins[1].onchange = onchange_12
    def sel2_fn_v_10(v):
        p.fps = +v
        commit()
    f.appendChild(fr("Frame rate", sel2([["24", "24 fps"], ["25", "25 fps"], ["30", "30 fps"], ["60", "60 fps"]], String(p.fps), sel2_fn_v_10)))
    bg = el("input")
    bg.type = "color"
    bg.value = p.bg
    def oninput_14():
        p.bg = bg.value
        renderNow()
        commitSoon()
    bg.oninput = oninput_14
    f.appendChild(fr("Background", bg))
    # the Vida watermark: the logo and the wordmark in a corner of the video. Off by default.
    block:
        wm = (p.watermark := p.watermark or {"on": False, "pos": "br", "show": "both", "size": 7, "opacity": 0.85})
        box = el("div", "wmbox")
        on = el("input")
        on.type = "checkbox"
        on.checked = not not wm.on
        rows = el("div", "wmrows")
        def fn_14():
            rows.hidden = not wm.on
            renderNow()
            commitSoon()
        upd = fn_14
        def onchange_13():
            wm.on = on.checked
            upd()
            f.querySelector(".wmbox").classList.toggle("on", wm.on)
        on.onchange = onchange_13
        f.appendChild(el("div", "h", "Watermark"))
        box.classList.toggle("on", not not wm.on)
        box.appendChild(fr("Vida watermark", on))
        box.appendChild(el("p", "note", "Puts the Vida logo and name in a corner of your video, in the preview and in the export. It is off unless you turn it on."))
        def sel2_fn_v_11(v):
            wm.pos = v
            upd()
        rows.appendChild(fr("Corner", sel2([["tl", "Top left"], ["tr", "Top right"], ["bl", "Bottom left"], ["br", "Bottom right"]], wm.pos, sel2_fn_v_11)))
        def sel2_fn_v_12(v):
            wm.show = v
            upd()
        rows.appendChild(fr("Show", sel2([["both", "Logo and name"], ["logo", "Logo only"], ["word", "Name only"]], wm.show or "both", sel2_fn_v_12)))
        def sld_fn_v_13(v):
            wm.size = v
            renderNow()
            commitSoon()
        rows.appendChild(fr("Size", sld(wm.size or 7, 3, 20, 0.5, sld_fn_v_13)))
        def sld_fn_v_14(v):
            wm.opacity = v
            renderNow()
            commitSoon()
        rows.appendChild(fr("Opacity", sld(0.85 if wm.opacity == None else wm.opacity, 0.1, 1, 0.05, sld_fn_v_14)))
        sh = (wm.shadow := wm.shadow or {"on": True, "color": "#000000", "blur": 18, "dist": 5, "angle": 90, "opacity": 0.35})
        shRows = el("div", "wmsh")
        shOn = el("input")
        shOn.type = "checkbox"
        shOn.checked = sh.on != False
        def fn_15():
            shRows.hidden = sh.on == False
            renderNow()
            commitSoon()
        shUpd = fn_15
        def onchange_14():
            sh.on = shOn.checked
            shUpd()
        shOn.onchange = onchange_14
        rows.appendChild(el("div", "h", "Shadow"))
        rows.appendChild(fr("Shadow", shOn))
        shc = el("input")
        shc.type = "color"
        shc.value = sh.color or "#000000"
        def oninput_15():
            sh.color = shc.value
            renderNow()
            commitSoon()
        shc.oninput = oninput_15
        shRows.appendChild(fr("Color", shc))
        def sld_fn_v_15(v):
            sh.blur = v
            renderNow()
            commitSoon()
        shRows.appendChild(fr("Softness", sld(18 if sh.blur == None else sh.blur, 0, 80, 1, sld_fn_v_15)))
        def sld_fn_v_16(v):
            sh.dist = v
            renderNow()
            commitSoon()
        shRows.appendChild(fr("Distance", sld(5 if sh.dist == None else sh.dist, 0, 50, 0.5, sld_fn_v_16)))
        def sld_fn_v_17(v):
            sh.angle = v
            renderNow()
            commitSoon()
        shRows.appendChild(fr("Direction", sld(90 if sh.angle == None else sh.angle, 0, 360, 1, sld_fn_v_17)))
        def sld_fn_v_18(v):
            sh.opacity = v
            renderNow()
            commitSoon()
        shRows.appendChild(fr("Strength", sld(0.35 if sh.opacity == None else sh.opacity, 0, 1, 0.05, sld_fn_v_18)))
        shRows.hidden = sh.on == False
        rows.appendChild(shRows)
        rows.hidden = not wm.on
        box.appendChild(rows)
        f.appendChild(box)
    c.querySelector("#mc").onclick = closeModal
def setCanvas(w, h):
    p = P()
    sx = w / p.w
    sy = h / p.h
    k = Math.min(sx, sy)
    def each_c_6(c):
        c.p.x *= sx
        c.p.y *= sy
        def each_pr_5(pr):
            if pr == "x":
                def each_q_4(q):
                    q.v *= sx
                c.kf[pr].forEach(each_q_4)
            if pr == "y":
                def each_q_5(q):
                    q.v *= sy
                c.kf[pr].forEach(each_q_5)
        Object.keys(c.kf or {}).forEach(each_pr_5)
    p.clips.forEach(each_c_6)
    p.w = w
    p.h = h
    commit()
    sizeStage()
    renderInspector()
    renderNow()
$("settings").onclick = canvasDialog
# ---------- export ----------
def onclick_76():
    if V.endTime() <= 0:
        toast("Add something to the timeline first")
        return
    pause()
    c = modal("<h2>Export video</h2><p class=\"note\">Vida records the preview in real time, so the export takes as long as your video. Keep this tab open and in front.</p><div class=\"presets\" id=\"exq\"></div><div class=\"bar\" hidden id=\"exbar\"><i></i></div><p class=\"note\" id=\"exmsg\"></p><div class=\"row\"><button class=\"btn\" id=\"exc\">Cancel</button><button class=\"btn\" id=\"exf\">Save a still frame (PNG)</button><button class=\"btn\" id=\"exm\" title=\"Record the video, then send it straight to MangoTube\">Export and send to MangoTube</button><button class=\"btn pri\" id=\"exg\">Start export</button></div>")
    bits = 8e6
    q = c.querySelector("#exq")
    def each_25([n, b], i):
        x = el("button", "on" if i == 1 else "", n)
        def onclick_77():
            bits = b
            def each_y(y):
                return y.classList.toggle("on", y == x)
            Array.from(q.children).forEach(each_y)
        x.onclick = onclick_77
        q.appendChild(x)
    [["Good", 5e6], ["Better", 8e6], ["Best", 14e6]].forEach(each_25)
    def onclick_78():
        if exporting:
            cancelExport = True
        else:
            closeModal()
    c.querySelector("#exc").onclick = onclick_78
    def onclick_79():
        V.drawFrame(cx, T)
        def to_blob_fn_b(b):
            return download(b, (P().name or "frame") + ".png")
        cv.toBlob(to_blob_fn_b, "image/png")
    c.querySelector("#exf").onclick = onclick_79
    def onclick_80():
        return runExport(bits, c)
    c.querySelector("#exg").onclick = onclick_80
    def onclick_81():
        return runExport(bits, c, True)
    c.querySelector("#exm").onclick = onclick_81
    if window.VidaMango and VidaMango.lite:
        VidaMango.dressExport(c)
    if window.VidaMango and VidaMango.linked:
        m = c.querySelector("#exm")
        m.classList.add("pri")
        c.querySelector("#exg").classList.remove("pri")
$("export").onclick = onclick_76
cancelExport = False
def download(blob, name):
    a = el("a")
    a.href = URL.createObjectURL(blob)
    a.download = name.replace(regex(r"[^\w .-]+", "g"), "")
    document.body.appendChild(a)
    a.click()
    def later_7():
        URL.revokeObjectURL(a.href)
        a.remove()
    setTimeout(later_7, 1500)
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
        def each_t_3(t):
            return stream.addTrack(t)
        V.recDest.stream.getAudioTracks().forEach(each_t_3)
    def find_m(m):
        return MediaRecorder.isTypeSupported(m)
    mimes = ["video/mp4;codecs=avc1.42E01E,mp4a.40.2", "video/webm;codecs=vp9,opus", "video/webm;codecs=vp8,opus", "video/webm"]
    mime = mimes.find(find_m) or ""
    rec = MediaRecorder(stream, {"mimeType": mime, "videoBitsPerSecond": bits})
    chunks = []
    def ondataavailable_2(e):
        if e.data and e.data.size:
            chunks.push(e.data)
    rec.ondataavailable = ondataavailable_2
    def fn_ok_6(ok):
        rec.onstop = ok
    stopped = Promise(fn_ok_6)
    T = 0
    V.syncMedia(0, False)
    V.drawFrame(cx, 0)
    def fn_r(r):
        return setTimeout(r, 450)
    await Promise(fn_r)
    rec.start(250)
    t0 = performance.now()
    msg.textContent = "Recording..."
    # the export records in real time. If you switch to another tab the browser stops drawing, so the recording is paused until you come back (no frozen or skipped part in the video)
    hiddenAt = 0
    shift = 0
    paused = 0
    def onVis():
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
    document.addEventListener("visibilitychange", onVis)
    def fn_ok_7(ok):
        def step(now):
            if hiddenAt:
                requestAnimationFrame(step)
                return
            t = (performance.now() - t0 - shift) / 1000
            T = Math.min(t, end)
            V.syncMedia(T, True)
            V.drawFrame(cx, T)
            updateTime()
            bar.firstChild.style.width = Math.min(100, T / end * 100) + "%"
            if cancelExport or t >= end:
                ok()
            else:
                requestAnimationFrame(step)
        requestAnimationFrame(step)
    await Promise(fn_ok_7)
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
    blob = Blob(chunks, {"type": mime.split(";")[0] or "video/webm"})
    ext = "mp4" if regex(r"mp4", "").test(blob.type) else "webm"
    if toMango and window.VidaMango:
        end2 = V.endTime()
        V.drawFrame(cx, Math.min(1, end2 / 4))
        def fn_r_2(r):
            return cv.toBlob(r, "image/jpeg", 0.82)
        thumb = await Promise(fn_r_2)
        closeModal()
        seek(0)
        VidaMango.deliver({"blob": blob, "ext": ext, "name": P().name or "My video", "duration": end2, "w": P().w, "h": P().h, "thumb": thumb})
        return
    download(blob, (P().name or "video") + "." + ext)
    closeModal()
    toast("Exported " + ext.toUpperCase() + " (" + Math.round(blob.size / 1048576 * 10) / 10 + " MB)")
    seek(0)
# ---------- files ----------
async def onclick_82():
    toast("Packing the project...")
    j = await V.toFile()
    download(Blob([j], {"type": "application/json"}), (P().name or "project") + ".vida")
    toast("Saved " + Math.round(j.length / 1048576 * 10) / 10 + " MB")
$("save").onclick = onclick_82
def onclick_83():
    return $("openfile").click()
$("open").onclick = onclick_83
def onchange_15(e):
    f = e.target.files[0]
    e.target.value = ""
    if not f:
        return
    r = FileReader()
    def onload_3():
        try:
            o = JSON.parse(r.result)
            if o.format != "vida":
                raise 0
            if window.RadiiFonts and o.fonts:
                RadiiFonts.adopt(o.fonts)
            loadProject(o.project, o.assets or [])
            toast("Opened " + f.name)
        except Exception as x:
            toast("That is not a Vida project")
    r.onload = onload_3
    r.readAsText(f)
$("openfile").onchange = onchange_15
def loadProject(proj, assets):
    pause()
    def each_id(id):
        URL.revokeObjectURL(V.assets[id].url)
    Object.keys(V.assets).forEach(each_id)
    def each_c_7(c):
        return V.dropMedia(c.id)
    P().clips.forEach(each_c_7)
    V.assets = {}
    V.store.clear()
    def each_a_3(a):
        blob = a.blob or V.fromData(a.data)
        x = {"id": a.id, "name": a.name, "type": a.type, "blob": blob, "url": URL.createObjectURL(blob), "w": a.w, "h": a.h, "dur": a.dur}
        V.assets[a.id] = x
        V.store.saveAsset(x)
        if x.type == "video":
            def then_3():
                renderLeft()
                buildTimeline()
            thumbOf(x).then(then_3)
    assets.forEach(each_a_3)
    V.proj = proj
    sel = None
    T = 0
    $("title").value = proj.name
    V.hist = []
    V.histI = -1
    V.snap()
    V.onChange("load")
    V.store.saveProj()
def onclick_84():
    pause()
    if window.VidaGames:
        VidaGames.open()
$("break").onclick = onclick_84
# Tiv (the code editor) can show Vida in a frame or a tab and hand a .vida file over: #tiv-copy=1
if regex(r"[#&]tiv-copy=1", "").test(location.hash):
    ORIGINS = ["https://tiv.radii-office.com"]
    tivo = regex(r"[#&]tivo=([^&]*)", "").exec(location.hash)
    if regex(r"^(localhost|127\.0\.0\.1)$", "").test(location.hostname) and tivo:
        ORIGINS.push(decodeURIComponent(tivo[1]))
    got = False
    def on_message(e):
        if got or ORIGINS.indexOf(e.origin) < 0 or not e.data or e.data.type != "tiv-file" or typeof(e.data.text) != "string":
            return
        got = True
        try:
            o = JSON.parse(e.data.text)
            if o.format != "vida":
                raise 0
            if window.RadiiFonts and o.fonts:
                RadiiFonts.adopt(o.fonts)
            loadProject(o.project, o.assets or [])
            toast("Opened " + String(e.data.name or "the project") + " from Tiv (a copy: Save writes a file)")
        except Exception as err:
            toast("That is not a Vida project file.")
    addEventListener("message", on_message)
    target = window.opener or (window.parent if window.parent != window else None)
    n = 0
    def fn_16():
        if not target or got or (++n) > 60:
            return
        def each_o_2(o):
            try:
                target.postMessage({"type": "tiv-ready"}, o)
            except Exception as er:
                # gone
                pass
        ORIGINS.forEach(each_o_2)
        setTimeout(ping, 500)
    ping = fn_16
    ping()
def oninput_16(e):
    P().name = e.target.value
    commitSoon()
$("title").oninput = oninput_16
def onclick_85():
    V.undo()
    $("title").value = P().name
$("undo").onclick = onclick_85
def onclick_86():
    V.redo()
    $("title").value = P().name
$("redo").onclick = onclick_86
# ---------- keyboard ----------
def on_keydown_5(e):
    if regex(r"^(INPUT|TEXTAREA|SELECT)$", "").test(e.target.tagName) or exporting or not $("modal").hidden:
        return
    mod = e.ctrlKey or e.metaKey
    k = e.key
    if not mod and not e.altKey and (k == "h" or k == "H"):
        setHand(not handOn)
    elif not mod and (k == "=" or k == "+"):
        e.preventDefault()
        zoomBy(1.25)
    elif not mod and k == "-":
        e.preventDefault()
        zoomBy(1 / 1.25)
    elif not mod and k == "0":
        viewFit()
    elif not mod and k == "1":
        viewActual()
    elif not mod and (k == "f" or k == "F"):
        viewToSel()
    elif k == " ":
        e.preventDefault()
        play()
    elif mod and k.toLowerCase() == "z":
        e.preventDefault()
        $("redo").click() if e.shiftKey else $("undo").click()
    elif mod and k.toLowerCase() == "y":
        e.preventDefault()
        $("redo").click()
    elif mod and k.toLowerCase() == "c":
        e.preventDefault()
        copyClip(False)
    elif mod and k.toLowerCase() == "x":
        e.preventDefault()
        copyClip(True)
    elif mod and k.toLowerCase() == "v":
        e.preventDefault()
        pasteClip()
    elif mod and k.toLowerCase() == "d":
        e.preventDefault()
        dupClip()
    elif k == "s" or k == "S":
        if not mod:
            splitAt()
    elif k == "Delete" or k == "Backspace":
        e.preventDefault()
        if sel == "camera" and camKey:
            c = V.cam(False)
            def each_pr_6(pr):
                def find_z_2(z):
                    return Math.abs(z.t - camKey.k.t) < 1e-6
                kk = V.kfList(c, pr).find(find_z_2)
                if kk:
                    V.delKey(c, pr, kk, True)
            (camKey.props or [camKey.prop]).forEach(each_pr_6)
            camKey = None
            commit()
            buildTimeline()
            renderNow()
            renderInspector()
        elif sel == "camera":
            camRefuse()
        elif sel and sel.startsWith("cl:"):
            def find_q_2(q):
                return "cl:" + q.id == sel
            lf = V.cam().layers.find(find_q_2)
            if lf:
                removeCamLayer(lf)
        else:
            delClip()
    elif k == "ArrowLeft":
        e.preventDefault()
        pause()
        seek(T - (1 if e.shiftKey else 1 / P().fps))
    elif k == "ArrowRight":
        e.preventDefault()
        pause()
        seek(T + (1 if e.shiftKey else 1 / P().fps))
    elif k == "Home":
        pause()
        seek(0)
    elif k == "End":
        pause()
        seek(V.endTime())
document.addEventListener("keydown", on_keydown_5)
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
    if window.parent != window and regex(r"[?&]mango=(render|lite)(&|$)", "").test(location.search):
        def clear_2():
            return Promise.resolve()
        V.store.saveAsset = V.store.saveProj = V.store.clear = clear_2
        def autosave_2():
            pass
        V.autosave = autosave_2
        return
    saved = await V.store.load()
    if saved.proj:
        try:
            proj = JSON.parse(saved.proj)
            if proj and proj.clips:
                def each_a_4(a):
                    x = {"id": a.id, "name": a.name, "type": a.type, "blob": a.blob, "url": URL.createObjectURL(a.blob), "w": a.w, "h": a.h, "dur": a.dur}
                    V.assets[a.id] = x
                    if x.type == "video":
                        def then_4():
                            renderLeft()
                            buildTimeline()
                        thumbOf(x).then(then_4)
                saved.assets.forEach(each_a_4)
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
