# radix: js
currentTool = "select"
objects = []
selectedIndices = []
# Multi-selection index array
activePathNodes = []
isDrawingShape = False
isMovingShape = False
isScalingShape = False
# Selection handles: 'scale' (8 resize handles) or 'rotate' (4 corner rotate handles); tapping a selected shape again
# switches between them. xfDrag is the handle being dragged; tapToggle is a press on an already selected shape.
transformMode = "scale"
transformKey = ""
xfDrag = None
tapToggle = None
isMultiSelecting = False
selectBoxStart = {"x": 0, "y": 0}
selectBoxCurrent = {"x": 0, "y": 0}
isPencilDrawing = False
pencilPoints = []
startPoint = {"x": 0, "y": 0}
currentDragPos = {"x": 0, "y": 0}
dragTarget = None
# Pending node-handle press (bezier tool): a press-and-release on the FIRST
# node without dragging finishes the path closed instead of moving the node.
nodePress = None
# Bezier pen: click = corner node, drag = symmetric smooth handles.
bezierMode = "bezier"
isBezierPlacing = False
bezierDownPos = {"x": 0, "y": 0}
bezierActive = None
previewAngleSnap = False
# Polygon tool settings.
polySides = 5
polyRatio = 0.5
polyRound = 0
polyVariant = "poly"
# Global Active Palette State
activePrimaryColor = "#A305FF"
activeSecondaryColor = "#38bdf8"
# Inspector panel state: 'design' or 'style' (Stroke & Fill)
inspectorTab = "design"
# Style sub-panel state: 'fill' or 'stroke'
styleTab = "fill"
# Gradient stop selection + drag state (per-object selected stop index)
fillStopSel = {}
strokeStopSel = {}
stopDrag = None
# Guard: marker pointerup rebuilds the track, which can retarget the
# follow-up click onto the track itself (adding a phantom stop).
# Marker interactions set this timestamp; track clicks ignore clicks before it.
suppressTrackClickUntil = 0
# Undo/redo history (snapshots of objects; selection is reset on travel).
undoStack = []
redoStack = []
lastPush = 0
HISTORY_LIMIT = 60
HISTORY_COALESCE_MS = 1000
# Set once a continuous gesture (move/scale/node-drag) first mutates.
gestureDirty = False
def pushHistory(force):
    now = Date.now()
    if (not force) and ((now - lastPush) < HISTORY_COALESCE_MS):
        return
    lastPush = now
    undoStack.push(JSON.stringify(objects))
    if undoStack.length > HISTORY_LIMIT:
        undoStack.shift()
    redoStack.length = 0
def undo():
    if undoStack.length == 0:
        playUISound("delete")
        return
    redoStack.push(JSON.stringify(objects))
    objects = JSON.parse(undoStack.pop())
    selectedIndices = []
    fillStopSel = {}
    strokeStopSel = {}
    colorPickMode = None
    svg.style.cursor = ""
    playUISound("click")
    render()
def redo():
    if redoStack.length == 0:
        playUISound("delete")
        return
    undoStack.push(JSON.stringify(objects))
    objects = JSON.parse(redoStack.pop())
    selectedIndices = []
    fillStopSel = {}
    strokeStopSel = {}
    colorPickMode = None
    svg.style.cursor = ""
    playUISound("click")
    render()
# ---- Filters studio (drop shadow + inner shadow) ----
fxEdit = {"type": "drop", "drop": {"dx": 6, "dy": 6, "blur": 8, "color": "#000000cc"}, "inner": {"dx": 0, "dy": 4, "blur": 6, "color": "#000000cc"}}
fxDrag = None
fxPreviewBg = 0
FX_BG_MODES = [{"name": "Dark", "css": "rgba(0, 0, 0, 0.4)"}, {"name": "Light", "css": "#f5f0fa"}, {"name": "Checker", "css": "repeating-conic-gradient(#888 0% 25%, #ccc 0% 50%) 0 0 / 14px 14px"}]
def fxCurrent():
    return fxEdit[fxEdit.type] or fxEdit.drop
def switchFxType(type):
    fxEdit.type = "inner" if (type == "inner") else "drop"
    playUISound("click")
    syncFxEditor()
def syncFxEditor():
    cur = fxCurrent()
    td = document.getElementById("fx-type-drop")
    ti = document.getElementById("fx-type-inner")
    if td:
        td.classList.toggle("active", fxEdit.type != "inner")
    if ti:
        ti.classList.toggle("active", fxEdit.type == "inner")
    @arrow
    def _cbyi9x_1(id, v):
        el = document.getElementById(id)
        if el and (document.activeElement != el):
            el.value = v
    set = _cbyi9x_1
    set("fx-dx", cur.dx)
    set("fx-dy", cur.dy)
    set("fx-blur", cur.blur)
    hex = document.getElementById("fx-color")
    if hex and (document.activeElement != hex):
        hex.value = cur.color
        hex.placeholder = ""
    vd = document.getElementById("val-fx-dx")
    if vd:
        vd.innerText = cur.dx
    vy = document.getElementById("val-fx-dy")
    if vy:
        vy.innerText = cur.dy
    vb = document.getElementById("val-fx-blur")
    if vb:
        vb.innerText = cur.blur
    syncFxColorUI()
    paintFxSliders()
    paintFxPreview()
def updateFxFromUI():
    cur = fxCurrent()
    @arrow
    def _cbyi9x_2(id, lo, hi, fb):
        el = document.getElementById(id)
        v = parseFloat(el.value) if el else NaN
        return fb if isNaN(v) else clampNum(Math.round(v), lo, hi)
    num = _cbyi9x_2
    cur.dx = num("fx-dx", -30, 30, cur.dx)
    cur.dy = num("fx-dy", -30, 30, cur.dy)
    cur.blur = num("fx-blur", 0, 30, cur.blur)
    vd = document.getElementById("val-fx-dx")
    if vd:
        vd.innerText = cur.dx
    vy = document.getElementById("val-fx-dy")
    if vy:
        vy.innerText = cur.dy
    vb = document.getElementById("val-fx-blur")
    if vb:
        vb.innerText = cur.blur
    paintFxSliders()
    paintFxPreview()
def setFxColorFromHex():
    hexEl = document.getElementById("fx-color")
    if not hexEl:
        return
    hex8 = toHex8String(hexEl.value, "#000000cc")
    if not hex8:
        playUISound("delete")
        syncFxEditor()
        return
    fxCurrent().color = hex8
    playUISound("snap")
    syncFxEditor()
    popup = document.getElementById("fx-popup")
    if popup:
        popup.style.display = "flex"
def updateFxFromHSVA():
    h = parseFloat(document.getElementById("insp-fx-h").value) or 0
    s = parseFloat(document.getElementById("insp-fx-s").value) or 0
    v = parseFloat(document.getElementById("insp-fx-v").value) or 0
    a = parseFloat(document.getElementById("insp-fx-a").value)
    aSafe = 100 if isNaN(a) else a
    colorStr = hsvaToStrokeString(h, s, v, aSafe)
    fxCurrent().color = colorStr
    sw = document.getElementById("fx-swatch")
    if sw:
        sw.style.background = colorStr
        sw.textContent = colorStr
    preview = document.getElementById("fx-color-preview")
    if preview:
        preview.style.background = colorStr
    hexEl = document.getElementById("fx-color")
    if hexEl and (document.activeElement != hexEl):
        hexEl.value = colorStr
        hexEl.placeholder = ""
    vh = document.getElementById("val-fx-h")
    if vh:
        vh.innerText = Math.round(h)
    vs = document.getElementById("val-fx-s")
    if vs:
        vs.innerText = Math.round(s)
    vv = document.getElementById("val-fx-v")
    if vv:
        vv.innerText = Math.round(v)
    va = document.getElementById("val-fx-a")
    if va:
        va.innerText = Math.round(aSafe)
    updateColorSliderGradients("fx", h, s, v)
    paintFxSliders()
    paintFxPreview()
    popup = document.getElementById("fx-popup")
    if popup:
        popup.style.display = "flex"
def syncFxColorUI():
    cur = fxCurrent()
    hEl = document.getElementById("insp-fx-h")
    sEl = document.getElementById("insp-fx-s")
    vEl = document.getElementById("insp-fx-v")
    aEl = document.getElementById("insp-fx-a")
    if (((not hEl) or (not sEl)) or (not vEl)) or (not aEl):
        return
    activeId = document.activeElement and document.activeElement.id
    editing = ((((activeId == "insp-fx-h") or (activeId == "insp-fx-s")) or (activeId == "insp-fx-v")) or (activeId == "insp-fx-a")) or (activeId == "fx-color")
    js(r"""const { r, g, b, a } = parseColorToRgba(cur.color || '#000000cc');""")
    declare r, g, b, a
    js(r"""const { h, s, v } = rgbToHsv(r, g, b);""")
    declare h, s, v
    aPct = Math.round(clampNum(a ?? 1, 0, 1) * 100)
    if not editing:
        hEl.value = Math.round(h)
        sEl.value = Math.round(s * 100)
        vEl.value = Math.round(v * 100)
        aEl.value = aPct
    colorStr = toHex8String(cur.color or "#000000cc", "#000000cc") or "#000000cc"
    sw = document.getElementById("fx-swatch")
    if sw:
        sw.style.background = colorStr
        sw.textContent = colorStr
    preview = document.getElementById("fx-color-preview")
    if preview:
        preview.style.background = colorStr
    hexEl = document.getElementById("fx-color")
    if hexEl and (document.activeElement != hexEl):
        hexEl.value = colorStr
        hexEl.placeholder = ""
    vh = document.getElementById("val-fx-h")
    if vh:
        vh.innerText = Math.round(h)
    vs = document.getElementById("val-fx-s")
    if vs:
        vs.innerText = Math.round(s * 100)
    vv = document.getElementById("val-fx-v")
    if vv:
        vv.innerText = Math.round(v * 100)
    va = document.getElementById("val-fx-a")
    if va:
        va.innerText = aPct
    updateColorSliderGradients("fx", h, s * 100, v * 100)
def toggleFxPopup(evt):
    if evt:
        evt.stopPropagation()
        evt.preventDefault()
    playUISound("click")
    popup = document.getElementById("fx-popup")
    if not popup:
        return
    willShow = (popup.style.display == "none") or (popup.style.display == "")
    @arrow
    def _cbyi9x_3(el):
        el.style.display = "none"
    document.querySelectorAll(".color-popup").forEach(_cbyi9x_3)
    # (every color popup, including the pattern ones)
    if willShow:
        syncFxColorUI()
        popup.style.display = "flex"
async def pickFxFromCanvas(evt):
    if evt:
        evt.stopPropagation()
        evt.preventDefault()
    if window.EyeDropper:
        try:
            const eye = new window.EyeDropper()
            const res = await eye.open()
            const hex8 = toHex8String(res.sRGBHex if (res and res.sRGBHex) else "", "#ffffffff")
            if hex8:
                fxCurrent().color = hex8
                playUISound("snap")
                syncFxEditor()
            const popup = document.getElementById("fx-popup")
            if popup:
                popup.style.display = "flex"
            return
        except Exception as e:
            # fall through to canvas mode
            pass
    colorPickMode = {"prefix": "fx", "prop": "__fx__"}
    playUISound("click")
    document.querySelectorAll(".popup-pick-btn").forEach(lambda b: b.classList.remove("armed"))
    const popup = document.getElementById("fx-popup")
    btn = popup.querySelector(".popup-pick-btn") if popup else None
    if btn:
        btn.classList.add("armed")
    svg.style.cursor = "crosshair"
def paintFxSliders():
    cur = fxCurrent()
    dxEl = document.getElementById("fx-dx")
    dyEl = document.getElementById("fx-dy")
    bEl = document.getElementById("fx-blur")
    if dxEl:
        dxEl.style.background = "linear-gradient(to right, #38bdf8, #0f020c 50%, #FF60C5)"
    if dyEl:
        dyEl.style.background = "linear-gradient(to right, #38bdf8, #0f020c 50%, #FF60C5)"
    if bEl:
        const c = stopStyle(cur.color, "#000000cc")
        bEl.style.background = f"linear-gradient(to right, rgba(255,255,255,0.05), {c.color})"
    sw = document.getElementById("fx-swatch")
    if sw:
        sw.style.background = cur.color
        sw.textContent = cur.color
def paintFxPreview():
    svgEl = document.getElementById("fx-preview")
    defsEl = document.getElementById("fx-preview-defs")
    if (not svgEl) or (not defsEl):
        return
    svgEl.style.background = FX_BG_MODES[fxPreviewBg % FX_BG_MODES.length].css
    bgBtn = document.getElementById("fx-bg-btn")
    if bgBtn:
        bgBtn.textContent = "Background: " + FX_BG_MODES[fxPreviewBg % FX_BG_MODES.length].name
    defsEl.innerHTML = ""
    fx = {}
    fx[fxEdit.type] = {**fxCurrent()}
    url = buildFxFilterInto(defsEl, "fxprev", 0, fx)
    shape = svgEl.querySelector(".fx-sample")
    if not shape:
        shape = document.createElementNS("http://www.w3.org/2000/svg", "rect")
        shape.setAttribute("class", "fx-sample")
        shape.setAttribute("x", 70)
        shape.setAttribute("y", 25)
        shape.setAttribute("width", 80)
        shape.setAttribute("height", 60)
        shape.setAttribute("rx", 10)
        shape.setAttribute("fill", "#A305FF")
        svgEl.appendChild(shape)
    if url:
        shape.setAttribute("filter", url)
    else:
        shape.removeAttribute("filter")
def toggleFxWindow(evt):
    if evt:
        evt.stopPropagation()
        evt.preventDefault()
    playUISound("click")
    w = document.getElementById("fx-window")
    if not w:
        return
    willShow = (w.style.display == "none") or (w.style.display == "")
    if willShow:
        w.style.display = "flex"
        syncFxEditor()
    else:
        w.style.display = "none"
def closeFxWindow():
    w = document.getElementById("fx-window")
    if w:
        w.style.display = "none"
def cycleFxPreviewBg(evt):
    if evt:
        evt.stopPropagation()
    fxPreviewBg = (fxPreviewBg + 1) % FX_BG_MODES.length
    playUISound("click")
    paintFxPreview()
def applyFxToSelection():
    if selectedIndices.length == 0:
        playUISound("delete")
        return
    pushHistory(True)
    src = fxCurrent()
    @arrow
    def _cbyi9x_4(idx):
        o = objects[idx]
        if not o:
            return
        o.effects = o.effects or {}
        o.effects[fxEdit.type] = {"dx": src.dx, "dy": src.dy, "blur": src.blur, "color": src.color}
    selectedIndices.forEach(_cbyi9x_4)
    playUISound("snap")
    render()
def clearFxFromSelection():
    if selectedIndices.length == 0:
        playUISound("delete")
        return
    pushHistory(True)
    @arrow
    def _cbyi9x_5(idx):
        o = objects[idx]
        if (not o) or (not o.effects):
            return
        del o.effects[fxEdit.type]
        if Object.keys(o.effects).length == 0:
            del o.effects
    selectedIndices.forEach(_cbyi9x_5)
    playUISound("delete")
    render()
# Canvas Zoom & Pan
zoomLevel = 1
panOffset = {"x": 0, "y": 0}
isPanning = False
panStart = {"x": 0, "y": 0}
CANVAS_BOUNDS = {"width": 1200, "height": 800}
svg = document.getElementById("viewport")
defs = document.getElementById("svg-defs")
drawLayer = document.getElementById("drawing-layer")
previewLayer = document.getElementById("preview-layer")
uiLayer = document.getElementById("ui-layer")
# Web Audio API Synthesizer
js(r"""const audioCtx = new (window.AudioContext || window.webkitAudioContext)();""")
declare audioCtx
def playUISound(type):
    try:
        if audioCtx.state == "suspended":
            audioCtx.resume()
        const osc = audioCtx.createOscillator()
        const gain = audioCtx.createGain()
        osc.connect(gain)
        gain.connect(audioCtx.destination)
        const now = audioCtx.currentTime
        if type == "click":
            osc.type = "sine"
            osc.frequency.setValueAtTime(800, now)
            osc.frequency.exponentialRampToValueAtTime(400, now + 0.05)
            gain.gain.setValueAtTime(0.15, now)
            gain.gain.linearRampToValueAtTime(0, now + 0.05)
            osc.start(now)
            osc.stop(now + 0.05)
        elif type == "snap":
            osc.type = "triangle"
            osc.frequency.setValueAtTime(1200, now)
            osc.frequency.exponentialRampToValueAtTime(200, now + 0.08)
            gain.gain.setValueAtTime(0.2, now)
            gain.gain.linearRampToValueAtTime(0, now + 0.08)
            osc.start(now)
            osc.stop(now + 0.08)
        elif type == "delete":
            osc.type = "sawtooth"
            osc.frequency.setValueAtTime(300, now)
            osc.frequency.linearRampToValueAtTime(80, now + 0.1)
            gain.gain.setValueAtTime(0.2, now)
            gain.gain.linearRampToValueAtTime(0, now + 0.1)
            osc.start(now)
            osc.stop(now + 0.1)
    except Exception as e:
        pass
def setTool(tool):
    currentTool = tool
    playUISound("click")
    document.querySelectorAll(".tools-grid .pad-toggle-btn").forEach(lambda btn: btn.classList.remove("active"))
    activeBtn = document.getElementById(f"btn-{tool}")
    if activeBtn:
        activeBtn.classList.add("active")
    document.getElementById("current-tool-text").innerText = tool.toUpperCase()
    if ((tool == "node") or (tool == "bezier")) and (selectedIndices.length > 0):
        convertSelectedToPath()
    elif ((tool != "bezier") and (tool != "node")) and (activePathNodes.length > 0):
        finalizeBezierPath()
    render()
def clearCanvas():
    if objects.length and window.RadiiDocs:
        RadiiDocs.archive()
    pushHistory(True)
    playUISound("delete")
    objects = []
    selectedIndices = []
    activePathNodes = []
    render()
def getMousePos(evt):
    rect = svg.getBoundingClientRect()
    rawX = ((evt.clientX - rect.left) - panOffset.x) / zoomLevel
    rawY = ((evt.clientY - rect.top) - panOffset.y) / zoomLevel
    return {"x": Math.max(0, Math.min(CANVAS_BOUNDS.width, rawX)), "y": Math.max(0, Math.min(CANVAS_BOUNDS.height, rawY))}
# Right Click Animation & Context Menu Trigger
@arrow
def _cbyi9x_6():
    @arrow
    def _cbyi9x_7(e):
        e.preventDefault()
        playUISound("click")
        menu = document.getElementById("context-menu")
        if not menu:
            return
        menu.style.left = e.clientX + "px"
        menu.style.top = e.clientY + "px"
        menu.classList.remove("hiding")
        menu.classList.add("show")
    svg.addEventListener("contextmenu", _cbyi9x_7)
    @arrow
    def _cbyi9x_8():
        menu = document.getElementById("context-menu")
        if menu and menu.classList.contains("show"):
            menu.classList.remove("show")
            menu.classList.add("hiding")
            setTimeout(lambda: menu.classList.remove("hiding"), 120)
    document.addEventListener("click", _cbyi9x_8)
    @arrow
    def _cbyi9x_9(e):
        @arrow
        def _cbyi9x_10(id):
            popup = document.getElementById(id)
            if ((not popup) or (popup.style.display == "none")) or (popup.style.display == ""):
                return
            if popup.contains(e.target):
                return
            swatchId = id.replace("popup", "swatch")
            swatch = document.getElementById(swatchId)
            if swatch and swatch.contains(e.target):
                return
            popup.style.display = "none"
        Array.from(document.querySelectorAll(".color-popup")).map(lambda el: el.id).forEach(_cbyi9x_10)
    document.addEventListener("click", _cbyi9x_9)
    aeroTooltip = document.getElementById("aero-tooltip")
    def placeAeroTooltip(x, y):
        if not aeroTooltip:
            return
        pad = 8
        offX = 14
        offY = 18
        w = aeroTooltip.offsetWidth or 0
        h = aeroTooltip.offsetHeight or 0
        lx = x + offX
        ly = y + offY
        lx = Math.max(pad, Math.min((window.innerWidth - w) - pad, lx))
        ly = Math.max(pad, Math.min((window.innerHeight - h) - pad, ly))
        aeroTooltip.style.left = lx + "px"
        aeroTooltip.style.top = ly + "px"
    @arrow
    def _cbyi9x_11(e):
        t = e.target.closest("[data-tooltip]") if (e.target and e.target.closest) else None
        if (not t) or (not aeroTooltip):
            return
        aeroTooltip.textContent = t.getAttribute("data-tooltip") or ""
        aeroTooltip.classList.add("show")
        placeAeroTooltip(e.clientX, e.clientY)
    document.addEventListener("mouseover", _cbyi9x_11)
    @arrow
    def _cbyi9x_12(e):
        if (not aeroTooltip) or (not aeroTooltip.classList.contains("show")):
            return
        t = e.target.closest("[data-tooltip]") if (e.target and e.target.closest) else None
        if not t:
            aeroTooltip.classList.remove("show")
            return
        tip = t.getAttribute("data-tooltip") or ""
        if aeroTooltip.textContent != tip:
            aeroTooltip.textContent = tip
        placeAeroTooltip(e.clientX, e.clientY)
    document.addEventListener("mousemove", _cbyi9x_12)
    @arrow
    def _cbyi9x_13(e):
        t = e.target.closest("[data-tooltip]") if (e.target and e.target.closest) else None
        if (not t) or (not aeroTooltip):
            return
        to = e.relatedTarget.closest("[data-tooltip]") if (e.relatedTarget and e.relatedTarget.closest) else None
        if to == t:
            return
        aeroTooltip.classList.remove("show")
    document.addEventListener("mouseout", _cbyi9x_13)
    @arrow
    def _cbyi9x_14():
        if aeroTooltip:
            aeroTooltip.classList.remove("show")
    document.addEventListener("click", _cbyi9x_14, True)
    fxHead = document.getElementById("fx-head")
    if fxHead:
        @arrow
        def _cbyi9x_15(e):
            w = document.getElementById("fx-window")
            if (not w) or (e.button == 2):
                return
            if (e.target and e.target.closest) and e.target.closest("button"):
                return
            e.preventDefault()
            fxDrag = {"x": e.clientX - w.offsetLeft, "y": e.clientY - w.offsetTop}
            try:
                fxHead.setPointerCapture(e.pointerId)
            except Exception as err:
                pass
            @arrow
            def _cbyi9x_16(ev):
                if not fxDrag:
                    return
                w.style.left = Math.max(0, ev.clientX - fxDrag.x) + "px"
                w.style.top = Math.max(0, ev.clientY - fxDrag.y) + "px"
                w.style.right = "auto"
            onMove = _cbyi9x_16
            @arrow
            def _cbyi9x_17():
                fxHead.removeEventListener("pointermove", onMove)
                fxHead.removeEventListener("pointerup", onUp)
                fxHead.removeEventListener("pointercancel", onUp)
                fxDrag = None
            onUp = _cbyi9x_17
            fxHead.addEventListener("pointermove", onMove)
            fxHead.addEventListener("pointerup", onUp)
            fxHead.addEventListener("pointercancel", onUp)
        fxHead.addEventListener("pointerdown", _cbyi9x_15)
    @arrow
    def _cbyi9x_18(e):
        js(r"""[['ops-popup', 'ops-btn'], ['edit-popup', 'edit-btn']].forEach(([popId, btnId]) => {
            const pop = document.getElementById(popId);
            if (pop && pop.style.display !== 'none' && pop.style.display !== '') {
                const btn = document.getElementById(btnId);
                if (!pop.contains(e.target) && !(btn && btn.contains(e.target))) pop.style.display = 'none';
            }
        });""")
    document.addEventListener("click", _cbyi9x_18)
    @arrow
    def _cbyi9x_19(e):
        if e.key == "Escape":
            closeOpsPopup()
            closeEditPopup()
            @arrow
            def _cbyi9x_20(el):
                el.style.display = "none"
            document.querySelectorAll(".color-popup").forEach(_cbyi9x_20)
            # (every color popup, including the pattern ones)
            return
        t = e.target
        tag = t and t.tagName
        inputType = String(t.type).toLowerCase() if ((tag == "INPUT") and t.type) else ""
        isTextEdit = (((tag == "TEXTAREA") or (t and t.isContentEditable)) or ((tag == "INPUT") and regex("^(text|number|search|password|url|email|tel)$", "").test(inputType))) or (tag == "SELECT")
        kd = (e.key or "").toLowerCase()
        if (kd == "enter") and isTextEdit:
            t.blur()
            return
        # Backspace/Delete belong to the app everywhere except real text
        # editing (plain Backspace must work — no modifier gate here).
        if ((kd == "backspace") or (kd == "delete")) and (not isTextEdit):
            e.preventDefault()
            if selectedIndices.length > 0:
                deleteSelectedObject()
            return
        if (kd == "enter") and (not isTextEdit):
            if (currentTool == "bezier") and (activePathNodes.length >= 2):
                finalizeBezierPath()
            elif (currentTool == "bezier") and (activePathNodes.length > 0):
                playUISound("delete")
                return
            selectedIndices = []
            if currentTool != "select":
                setTool("select")
            else:
                render()
            return
        nudge = {"arrowup": [0, -1], "arrowdown": [0, 1], "arrowleft": [-1, 0], "arrowright": [1, 0]}[kd]
        if (nudge and (not isTextEdit)) and (selectedIndices.length > 0):
            e.preventDefault()
            const amt = 10 if e.shiftKey else 1
            pushHistory(False)
            selectedIndices.forEach(lambda idx: moveObject(objects[idx], nudge[0] * amt, nudge[1] * amt))
            render()
            return
        if isTextEdit:
            return
        if not (e.metaKey or e.ctrlKey):
            return
        if (kd == "z") and (not e.shiftKey):
            e.preventDefault()
            undo()
            return
        if ((kd == "z") and e.shiftKey) or (kd == "y"):
            e.preventDefault()
            redo()
            return
        if (kd == "d") and (not e.shiftKey):
            e.preventDefault()
            duplicateSelected()
            return
        # Union = Cmd/Ctrl + "+" (aka Cmd/Ctrl + Shift + "=") ; Subtract = Cmd/Ctrl + "-"
        if (e.key == "+") or (e.key == "="):
            e.preventDefault()
            doBooleanOp("union")
            return
        if (e.key == "-") or (e.key == "_"):
            e.preventDefault()
            doBooleanOp("subtract")
            return
        if not e.shiftKey:
            return
        k = (e.key or "").toLowerCase()
        opsMap = {"i": lambda: doBooleanOp("intersect"), "x": lambda: doBooleanOp("exclude"), "c": lambda: doMask(), "m": lambda: doClip(), "g": lambda: releaseOp(), "p": lambda: convertToPathMenu()}
        if opsMap[k]:
            e.preventDefault()
            opsMap[k]()
    document.addEventListener("keydown", _cbyi9x_19)
window.addEventListener("DOMContentLoaded", _cbyi9x_6)
@arrow
def _cbyi9x_21(evt):
    evt.preventDefault()
    if evt.ctrlKey or evt.altKey:
        # Pinch-to-zoom (trackpads report it with ctrlKey) or Alt+wheel:
        # cursor-anchored zoom.
        const rect = svg.getBoundingClientRect()
        const mouseX = evt.clientX - rect.left
        const mouseY = evt.clientY - rect.top
        const worldX = (mouseX - panOffset.x) / zoomLevel
        const worldY = (mouseY - panOffset.y) / zoomLevel
        let zoomFactor = Math.exp((-evt.deltaY) * 0.00405)
        zoomFactor = Math.max(0.65, Math.min(1.5, zoomFactor))
        const newZoom = Math.max(0.2, Math.min(5, zoomLevel * zoomFactor))
        panOffset.x = mouseX - (worldX * newZoom)
        panOffset.y = mouseY - (worldY * newZoom)
        zoomLevel = newZoom
        applyTransform()
        return
    # Two-finger scroll / mouse wheel: pan the canvas (natural direction).
    dx = evt.deltaX
    dy = evt.deltaY
    if evt.deltaMode == 1:
        dx *= 16
        dy *= 16
    elif evt.deltaMode == 2:
        const rect = svg.getBoundingClientRect()
        dx *= rect.width
        dy *= rect.height
    panOffset.x -= dx
    panOffset.y -= dy
    applyTransform()
svg.addEventListener("wheel", _cbyi9x_21, {"passive": False})
# Phones and tablets: one finger on the canvas works like the mouse (tap, drag shapes, handles and nodes;
# a quick double tap edits text). Two fingers are left to the browser.
def _cbyi9x_22():
    lastTap = None
    startTarget = None
    fire = lambda type, t, target: target.dispatchEvent(new MouseEvent(type, {"bubbles": True, "cancelable": True, "view": window, "clientX": t.clientX, "clientY": t.clientY, "button": 0}))
    # (the rest of a touch goes to the element it started on, even after render() replaces that element,
    # so the move/end listeners sit on that element itself)
    @arrow
    def _cbyi9x_23(e):
        if (e.touches.length != 1) or (not startTarget):
            return
        e.preventDefault()
        fire("mousemove", e.touches[0], svg)
    onMove = _cbyi9x_23
    @arrow
    def _cbyi9x_24(e):
        el = startTarget
        if not el:
            return
        startTarget = None
        el.removeEventListener("touchmove", onMove)
        el.removeEventListener("touchend", finish)
        el.removeEventListener("touchcancel", finish)
        t = e.changedTouches[0]
        if e.type == "touchcancel":
            fire("mouseup", {"clientX": -1e6, "clientY": -1e6}, svg)
            return
        fire("mouseup", t, svg)
        now = Date.now()
        if (lastTap and ((now - lastTap.t) < 350)) and (Math.hypot(t.clientX - lastTap.x, t.clientY - lastTap.y) < 20):
            const hit = document.elementFromPoint(t.clientX, t.clientY)
            if hit and svg.contains(hit):
                fire("dblclick", t, hit)
            lastTap = None
        else:
            lastTap = {"t": now, "x": t.clientX, "y": t.clientY}
    finish = _cbyi9x_24
    @arrow
    def _cbyi9x_25(e):
        if e.touches.length != 1:
            return
        e.preventDefault()
        startTarget = e.target
        startTarget.addEventListener("touchmove", onMove, {"passive": False})
        startTarget.addEventListener("touchend", finish)
        startTarget.addEventListener("touchcancel", finish)
        fire("mousedown", e.touches[0], e.target)
    svg.addEventListener("touchstart", _cbyi9x_25, {"passive": False})
_cbyi9x_22()
def applyTransform():
    drawLayer.setAttribute("transform", f"translate({panOffset.x}, {panOffset.y}) scale({zoomLevel})")
    previewLayer.setAttribute("transform", f"translate({panOffset.x}, {panOffset.y}) scale({zoomLevel})")
    uiLayer.setAttribute("transform", f"translate({panOffset.x}, {panOffset.y}) scale({zoomLevel})")
def handleCanvasMouseDown(evt):
    if colorPickMode:
        sampleColorFromCanvas(evt)
        if evt.stopPropagation:
            evt.stopPropagation()
        return
    if evt.button == 2:
        return
    # Ignore right clicks for drawing
    gestureDirty = False
    nodePress = None
    pt = getMousePos(evt)
    startPoint = pt
    currentDragPos = pt
    if currentTool == "zoom":
        isPanning = True
        panStart = {"x": evt.clientX - panOffset.x, "y": evt.clientY - panOffset.y}
        return
    if currentTool == "eraser":
        if (selectedIndices.length > 0) and (evt.target != svg):
            deleteSelectedObject()
        return
    if currentTool == "eyedropper":
        if selectedIndices.length > 0:
            const obj = objects[selectedIndices[0]]
            activePrimaryColor = obj.fill if (obj.fill and obj.fill.startsWith("#")) else "#A305FF"
            playUISound("snap")
            setTool("select")
        return
    if currentTool == "pencil":
        isPencilDrawing = True
        pencilPoints = [{"x": pt.x, "y": pt.y, "cx1": pt.x, "cy1": pt.y, "cx2": pt.x, "cy2": pt.y}]
        return
    if currentTool == "select":
        if xfDrag:
            # (a handle was pressed: its own mousedown started the drag)
            pass
        elif ((selectedIndices.length > 0) and (evt.target != svg)) and evt.target.classList.contains("shape-element"):
            isMovingShape = True
        else:
            # Unselect or start multi-select box
            selectBoxStart = pt
            selectBoxCurrent = pt
            isMultiSelecting = True
            if not evt.shiftKey:
                selectedIndices = []
            render()
    elif currentTool == "bezier":
        const selNodes = selectedPathNodes()
        const target = selNodes if (selNodes and (selNodes.length > 0)) else activePathNodes
        const first = target[0] if (target.length >= 3) else None
        if first and (Math.hypot(pt.x - first.x, pt.y - first.y) < (10 / zoomLevel)):
            # Clicked the start point: finish CLOSED.
            finishPathClosed(target)
        else:
            const base = target[target.length - 1] if (target.length > 0) else None
            let ptx = pt.x
            let pty = pt.y
            if (bezierMode == "paraxial") and base:
                if Math.abs(ptx - base.x) > Math.abs(pty - base.y):
                    pty = base.y
                else:
                    ptx = base.x
            elif base and angleSnapOn(evt):
                const sn = snapAngle15(ptx, pty, base.x, base.y)
                ptx = sn[0]
                pty = sn[1]
            const node = {"x": ptx, "y": pty, "cx1": ptx, "cy1": pty, "cx2": ptx, "cy2": pty}
            if selNodes:
                selNodes.push(node)
                bezierActive = {"nodes": selNodes, "index": selNodes.length - 1}
            else:
                activePathNodes.push(node)
                bezierActive = {"nodes": activePathNodes, "index": activePathNodes.length - 1}
            isBezierPlacing = True
            bezierDownPos = {"x": pt.x, "y": pt.y}
            playUISound("snap")
            render()
    elif currentTool == "text":
        const newText = Object.assign({"type": "text", "text": "Inkpath", "fontSize": 28, "fontFamily": "JetBrains Mono", "fontWeight": "bold", "textAlign": "start", "x": pt.x, "y": pt.y, "fill": activePrimaryColor, "fillType": "color", "stroke": "#ffffff", "strokeWidth": 1, "opacity": 1, "blur": 0, "rotation": 0}, loadTextDefaults())
        pushHistory(True)
        objects.push(newText)
        selectedIndices = [objects.length - 1]
        playUISound("snap")
        setTool("select")
    else:
        isDrawingShape = True
def handleCanvasMouseMove(evt):
    if isPanning:
        panOffset.x = evt.clientX - panStart.x
        panOffset.y = evt.clientY - panStart.y
        applyTransform()
        return
    pt = getMousePos(evt)
    if isMultiSelecting:
        selectBoxCurrent = pt
        renderMultiSelectBox()
        return
    if isPencilDrawing:
        pencilPoints.push({"x": pt.x, "y": pt.y, "cx1": pt.x, "cy1": pt.y, "cx2": pt.x, "cy2": pt.y})
        renderPreviewPencil()
        return
    if dragTarget:
        let nodes = selectedPathNodes()
        if not nodes:
            nodes = activePathNodes if (currentTool == "bezier") else (objects[selectedIndices[0]].nodes if (selectedIndices.length > 0) else None)
        if nodes:
            if not gestureDirty:
                pushHistory(True)
                gestureDirty = True
            if dragTarget.kind == "node":
                const node = nodes[dragTarget.index]
                const dx = pt.x - node.x
                const dy = pt.y - node.y
                node.x = pt.x
                node.y = pt.y
                node.cx1 += dx
                node.cy1 += dy
                node.cx2 += dx
                node.cy2 += dy
                if activeCurveMode() != "bezier":
                    node.cx1 = node.x
                    node.cy1 = node.y
                    node.cx2 = node.x
                    node.cy2 = node.y
            elif dragTarget.kind == "control1":
                nodes[dragTarget.index].cx1 = pt.x
                nodes[dragTarget.index].cy1 = pt.y
            elif dragTarget.kind == "control2":
                nodes[dragTarget.index].cx2 = pt.x
                nodes[dragTarget.index].cy2 = pt.y
        render()
        return
    if isMovingShape and (selectedIndices.length > 0):
        const dx = pt.x - currentDragPos.x
        const dy = pt.y - currentDragPos.y
        if not gestureDirty:
            pushHistory(True)
            gestureDirty = True
        selectedIndices.forEach(lambda idx: moveObject(objects[idx], dx, dy))
        currentDragPos = pt
        render()
        return
    if xfDrag:
        updateTransformDrag(pt, evt)
        return
    if (((currentTool == "bezier") and isBezierPlacing) and bezierActive) and (bezierMode == "bezier"):
        const dx = pt.x - bezierDownPos.x
        const dy = pt.y - bezierDownPos.y
        if Math.hypot(dx, dy) > 4:
            const n = bezierActive.nodes[bezierActive.index]
            if n:
                n.cx1 = n.x - dx
                n.cy1 = n.y - dy
                n.cx2 = n.x + dx
                n.cy2 = n.y + dy
    if isDrawingShape or (currentTool == "bezier"):
        currentDragPos = pt
        previewAngleSnap = ((currentTool == "line") or (currentTool == "bezier")) and angleSnapOn(evt)
        renderPreviewShape()
def handleCanvasMouseUp(evt):
    isPanning = False
    gestureDirty = False
    tap = tapToggle
    tapToggle = None
    if xfDrag:
        xfDrag = None
        render()
        return
    # tapping a selected shape again (without dragging it) swaps resize handles for rotate handles, and back
    if (tap and (currentTool == "select")) and (Math.hypot(evt.clientX - tap.x, evt.clientY - tap.y) < 6):
        isMovingShape = False
        transformMode = "scale" if (transformMode == "rotate") else "rotate"
        playUISound("click")
        render()
        return
    isBezierPlacing = False
    bezierActive = None
    press = nodePress
    nodePress = None
    dragTarget = None
    if ((((press and (currentTool == "bezier")) and (press.index == 0)) and (Math.hypot(evt.clientX - press.x, evt.clientY - press.y) < 6)) and press.nodes) and (press.nodes.length >= 3):
        finishPathClosed(press.nodes)
        return
    if isMultiSelecting:
        isMultiSelecting = False
        previewLayer.innerHTML = ""
        calculateBoxMultiSelection()
        render()
        return
    if isPencilDrawing:
        isPencilDrawing = False
        if pencilPoints.length > 1:
            pushHistory(True)
            objects.push({"type": "path", "nodes": pencilPoints, "fill": "none", "fillType": "none", "stroke": activePrimaryColor, "strokeWidth": 3, "opacity": 1, "blur": 0, "rotation": 0})
            selectedIndices = [objects.length - 1]
            playUISound("snap")
        previewLayer.innerHTML = ""
        render()
        return
    if isDrawingShape:
        const endPt = getMousePos(evt)
        if (currentTool == "line") and angleSnapOn(evt):
            const sn = snapAngle15(endPt.x, endPt.y, startPoint.x, startPoint.y)
            endPt.x = sn[0]
            endPt.y = sn[1]
        createShapeFromDrag(startPoint, endPt)
        isDrawingShape = False
        previewLayer.innerHTML = ""
        playUISound("snap")
        render()
    isMovingShape = False
    isScalingShape = False
    dragTarget = None
# ---- Selection handles: resize (8-way) and rotate ----
def noteTap(idx, e):
    tapToggle = {"x": e.clientX, "y": e.clientY} if (((currentTool == "select") and (not e.shiftKey)) and selectedIndices.includes(idx)) else None
def rotPt(p, deg, c):
    a = ((deg or 0) * Math.PI) / 180
    cs = Math.cos(a)
    sn = Math.sin(a)
    dx = p.x - c.x
    dy = p.y - c.y
    return {"x": (c.x + (dx * cs)) - (dy * sn), "y": (c.y + (dx * sn)) + (dy * cs)}
# The frame the handles sit on: one shape uses its own (rotated) box; several shapes share one upright box
def transformFrame():
    list = selectedIndices.map(lambda i: objects[i]).filter(Boolean)
    if list.length == 1:
        const o = list[0]
        return {"box": shapeBBox(o), "rot": parseFloat(o.rotation) or 0, "pivot": getCenter(o)}
    return {"box": unionBBox(list.map(shapeBBox)), "rot": 0, "pivot": None}
def frameToWorld(fr, x, y):
    return rotPt({"x": x, "y": y}, fr.rot, fr.pivot) if fr.pivot else {"x": x, "y": y}
def drawTransformHandles():
    key = selectedIndices.slice().sort(lambda a, b: a - b).join(",")
    if key != transformKey:
        transformKey = key
        transformMode = "scale"
    # (a new selection starts with resize handles)
    fr = transformFrame()
    b = fr.box
    z = zoomLevel or 1
    NS = "http://www.w3.org/2000/svg"
    at = lambda hx, hy: frameToWorld(fr, b.x + ((b.w * (hx + 1)) / 2), b.y + ((b.h * (hy + 1)) / 2))
    outline = document.createElementNS(NS, "polygon")
    js(r"""outline.setAttribute('points', [[-1, -1], [1, -1], [1, 1], [-1, 1]].map(([hx, hy]) => { const p = at(hx, hy); return p.x + ',' + p.y; }).join(' '));""")
    outline.setAttribute("class", "xf-frame")
    outline.style.strokeWidth = (1.5 / z) + "px"
    uiLayer.appendChild(outline)
    spots = [[-1, -1], [1, -1], [1, 1], [-1, 1]] if (transformMode == "rotate") else [[-1, -1], [0, -1], [1, -1], [1, 0], [1, 1], [0, 1], [-1, 1], [-1, 0]]
    js(r"""spots.forEach(([hx, hy]) => {
        const p = at(hx, hy);
        let el;
        if (transformMode === 'rotate') {
            el = document.createElementNS(NS, 'circle');
            el.setAttribute('cx', p.x); el.setAttribute('cy', p.y); el.setAttribute('r', 7 / z);
            el.setAttribute('class', 'xf-rotate');
        } else {
            const r = 5.5 / z;
            el = document.createElementNS(NS, 'rect');
            el.setAttribute('x', p.x - r); el.setAttribute('y', p.y - r); el.setAttribute('width', r * 2); el.setAttribute('height', r * 2);
            el.setAttribute('rx', 1.5 / z);
            el.setAttribute('class', 'scale-handle');
            // the resize cursor that matches the handle's direction (turned with the shape)
            const ang = ((Math.atan2(hy * (b.h || 1), hx * (b.w || 1)) * 180 / Math.PI + fr.rot) % 180 + 180) % 180;
            el.style.cursor = ang < 22.5 || ang >= 157.5 ? 'ew-resize' : ang < 67.5 ? 'nwse-resize' : ang < 112.5 ? 'ns-resize' : 'nesw-resize';
        }
        el.style.strokeWidth = (2 / z) + 'px';
        el.onmousedown = (e) => {
            if (e.button === 2) return;
            e.stopPropagation();
            startTransformDrag(transformMode, hx, hy, getMousePos(e));
        };
        uiLayer.appendChild(el);
    });""")
def startTransformDrag(kind, hx, hy, pt):
    fr = transformFrame()
    gestureDirty = False
    tapToggle = None
    snaps = selectedIndices.map(lambda i: JSON.parse(JSON.stringify(objects[i])))
    # rotating turns everything about the middle of what is selected (as seen on screen)
    mid = frameToWorld(fr, fr.box.x + (fr.box.w / 2), fr.box.y + (fr.box.h / 2))
    xfDrag = {"kind": kind, "hx": hx, "hy": hy, "fr": fr, "snaps": snaps, "mid": mid, "a0": Math.atan2(pt.y - mid.y, pt.x - mid.x)}
# Stretches a shape by sx, sy about (ax, ay), in its own upright space (a circle stretched unevenly becomes an
# ellipse; a polygon or star becomes a path)
def scaleXYAbout(obj, sx, sy, ax, ay):
    if not obj:
        return obj
    px = lambda x: ax + ((x - ax) * sx)
    py = lambda y: ay + ((y - ay) * sy)
    even = Math.abs(sx - sy) < 1e-6
    if ((obj.type == "polygon") or (obj.type == "star")) and (not even):
        const nodes = shapeToNodes(obj)
        if nodes:
            obj = Object.assign(obj, {"type": "path", "pathMode": "bezier", "nodes": nodes})
    if (obj.type == "circle") and (not even):
        obj.type = "ellipse"
        obj.rx = obj.r
        obj.ry = obj.r
        del obj.r
    if isRectLike(obj):
        const x2 = px(obj.x + obj.width)
        const y2 = py(obj.y + obj.height)
        obj.x = px(obj.x)
        obj.y = py(obj.y)
        obj.width = Math.max(1, x2 - obj.x)
        obj.height = Math.max(1, y2 - obj.y)
        if obj.rx:
            obj.rx = obj.rx * Math.min(sx, sy)
    elif obj.type == "text":
        obj.x = px(obj.x)
        obj.y = py(obj.y)
        obj.fontSize = Math.max(1, Math.round((obj.fontSize or 28) * (sx if even else (sy if (Math.abs(sy - 1) > Math.abs(sx - 1)) else sx))))
    elif ((obj.type == "circle") or (obj.type == "polygon")) or (obj.type == "star"):
        obj.cx = px(obj.cx)
        obj.cy = py(obj.cy)
        obj.r = Math.max(0.5, obj.r * sx)
    elif obj.type == "ellipse":
        obj.cx = px(obj.cx)
        obj.cy = py(obj.cy)
        obj.rx = Math.max(0.5, obj.rx * sx)
        obj.ry = Math.max(0.5, obj.ry * sy)
    elif obj.type == "line":
        obj.x1 = px(obj.x1)
        obj.y1 = py(obj.y1)
        obj.x2 = px(obj.x2)
        obj.y2 = py(obj.y2)
    elif (obj.type == "path") and Array.isArray(obj.nodes):
        @arrow
        def _cbyi9x_26(n):
            n.x = px(n.x)
            n.y = py(n.y)
            n.cx1 = px(n.cx1)
            n.cy1 = py(n.cy1)
            n.cx2 = px(n.cx2)
            n.cy2 = py(n.cy2)
        obj.nodes.forEach(_cbyi9x_26)
    elif ((obj.type == "boolean") or (obj.type == "clip")) or (obj.type == "mask"):
        if obj.clip:
            obj.clip = scaleXYAbout(obj.clip, sx, sy, ax, ay)
        if obj.mask:
            obj.mask = scaleXYAbout(obj.mask, sx, sy, ax, ay)
        if Array.isArray(obj.children):
            obj.children = obj.children.map(lambda c: scaleXYAbout(c, sx, sy, ax, ay))
    return obj
# Moves a shape so the point that was at 'was' (on screen) is back there, whatever its rotation centre did
def keepPinned(obj, local_, was):
    r = parseFloat(obj.rotation) or 0
    now = rotPt(local_, r, getCenter(obj)) if r else local_
    moveObject(obj, was.x - now.x, was.y - now.y)
def updateTransformDrag(pt, evt):
    d = xfDrag
    fr = d.fr
    b = fr.box
    if not gestureDirty:
        pushHistory(True)
        gestureDirty = True
    fresh = lambda: d.snaps.map(lambda o: JSON.parse(JSON.stringify(o)))
    if d.kind == "rotate":
        let delta = ((Math.atan2(pt.y - d.mid.y, pt.x - d.mid.x) - d.a0) * 180) / Math.PI
        if evt and evt.shiftKey:
            delta = Math.round(delta / 15) * 15
        const list = fresh()
        @arrow
        def _cbyi9x_27(o, k):
            bb = shapeBBox(d.snaps[k])
            local_ = {"x": bb.x + (bb.w / 2), "y": bb.y + (bb.h / 2)}
            r0 = parseFloat(d.snaps[k].rotation) or 0
            was = rotPt(rotPt(local_, r0, getCenter(d.snaps[k])) if r0 else local_, delta, d.mid)
            o.rotation = Math.round(((r0 + delta) % 360) * 100) / 100
            keepPinned(o, local_, was)
        list.forEach(_cbyi9x_27)
        @arrow
        def _cbyi9x_28(idx, k):
            objects[idx] = list[k]
        selectedIndices.forEach(_cbyi9x_28)
        render()
        return
    # resize: the opposite side (or corner) stays put and the dragged one follows the pointer
    p = rotPt(pt, -fr.rot, fr.pivot) if fr.pivot else pt
    ax = b.x if (d.hx == 1) else ((b.x + b.w) if (d.hx == (-1)) else (b.x + (b.w / 2)))
    ay = b.y if (d.hy == 1) else ((b.y + b.h) if (d.hy == (-1)) else (b.y + (b.h / 2)))
    min = 0.02
    sx = Math.max(min, (d.hx * (p.x - ax)) / (b.w or 1)) if d.hx else 1
    sy = Math.max(min, (d.hy * (p.y - ay)) / (b.h or 1)) if d.hy else 1
    # Shift on a corner keeps the proportions
    if ((evt and evt.shiftKey) and d.hx) and d.hy:
        const k = Math.max(sx, sy)
        sx = k
        sy = k
    anchorWas = frameToWorld(fr, ax, ay)
    @arrow
    def _cbyi9x_29(o, k):
        n = scaleXYAbout(o, sx, sy, ax, ay)
        if fr.pivot:
            keepPinned(n, {"x": ax, "y": ay}, anchorWas)
        # (one rotated shape: the anchor stays on screen)
        return n
    const list = fresh().map(_cbyi9x_29)
    @arrow
    def _cbyi9x_30(idx, k):
        objects[idx] = list[k]
    selectedIndices.forEach(_cbyi9x_30)
    render()
def renderMultiSelectBox():
    previewLayer.innerHTML = ""
    x = Math.min(selectBoxStart.x, selectBoxCurrent.x)
    y = Math.min(selectBoxStart.y, selectBoxCurrent.y)
    w = Math.abs(selectBoxCurrent.x - selectBoxStart.x)
    h = Math.abs(selectBoxCurrent.y - selectBoxStart.y)
    box = document.createElementNS("http://www.w3.org/2000/svg", "rect")
    box.setAttribute("x", x)
    box.setAttribute("y", y)
    box.setAttribute("width", w)
    box.setAttribute("height", h)
    box.setAttribute("fill", "rgba(163, 5, 255, 0.15)")
    box.setAttribute("stroke", "#A305FF")
    box.setAttribute("stroke-width", "1")
    box.setAttribute("stroke-dasharray", "4 4")
    previewLayer.appendChild(box)
def calculateBoxMultiSelection():
    x1 = Math.min(selectBoxStart.x, selectBoxCurrent.x)
    y1 = Math.min(selectBoxStart.y, selectBoxCurrent.y)
    x2 = Math.max(selectBoxStart.x, selectBoxCurrent.x)
    y2 = Math.max(selectBoxStart.y, selectBoxCurrent.y)
    if (Math.abs(x2 - x1) < 4) and (Math.abs(y2 - y1) < 4):
        return
    selectedIndices = []
    @arrow
    def _cbyi9x_31(obj, idx):
        c = getCenter(obj)
        if (((c.x >= x1) and (c.x <= x2)) and (c.y >= y1)) and (c.y <= y2):
            selectedIndices.push(idx)
    objects.forEach(_cbyi9x_31)
    if selectedIndices.length > 0:
        playUISound("snap")
def createShapeFromDrag(p1, p2):
    x = Math.min(p1.x, p2.x)
    y = Math.min(p1.y, p2.y)
    w = Math.abs(p2.x - p1.x)
    h = Math.abs(p2.y - p1.y)
    if ((w < 2) and (h < 2)) and (currentTool != "line"):
        return
    pushHistory(True)
    baseStyle = {"fill": activePrimaryColor, "fill2": activeSecondaryColor, "fillType": "color", "fillAngle": 0, "stroke": "#ffffffff", "stroke2": "#38bdf8ff", "strokeType": "color", "strokeAngle": 0, "strokeWidth": 2, "rx": 6, "opacity": 1, "blur": 0, "rotation": 0}
    newShape = None
    if currentTool == "rect":
        newShape = {"type": "rect", "x": x, "y": y, "width": w, "height": h, **baseStyle}
    elif currentTool == "roundrect":
        newShape = {"type": "rect", "x": x, "y": y, "width": w, "height": h, **baseStyle, "rx": 18}
    elif currentTool == "circle":
        newShape = {"type": "circle", "cx": p1.x, "cy": p1.y, "r": Math.hypot(p2.x - p1.x, p2.y - p1.y), **baseStyle}
    elif currentTool == "ellipse":
        newShape = {**baseStyle, "type": "ellipse", "cx": x + (w / 2), "cy": y + (h / 2), "rx": Math.max(w / 2, 4), "ry": Math.max(h / 2, 4)}
    elif currentTool == "line":
        newShape = {"type": "line", "x1": p1.x, "y1": p1.y, "x2": p2.x, "y2": p2.y, **baseStyle, "fillType": "none", "stroke": activePrimaryColor, "strokeWidth": 3}
    elif currentTool == "triangle":
        newShape = {"type": "polygon", "cx": p1.x, "cy": p1.y, "r": Math.hypot(p2.x - p1.x, p2.y - p1.y), "sides": 3, **baseStyle}
    elif currentTool == "polygon":
        newShape = {"type": "polygon", "cx": p1.x, "cy": p1.y, "r": Math.hypot(p2.x - p1.x, p2.y - p1.y), "sides": polySides, "ratio": polyRatio, "roundness": polyRound, "variant": polyVariant, **baseStyle}
    elif currentTool == "star":
        newShape = {"type": "star", "cx": p1.x, "cy": p1.y, "r": Math.hypot(p2.x - p1.x, p2.y - p1.y), "points": 5, **baseStyle}
    if newShape:
        objects.push(newShape)
        selectedIndices = [objects.length - 1]
# (a picture moves, scales and is measured like a rectangle)
def isRectLike(o):
    return (not (not o)) and ((o.type == "rect") or (o.type == "image"))
def moveObject(obj, dx, dy):
    if not obj:
        return
    if isRectLike(obj) or (obj.type == "text"):
        obj.x += dx
        obj.y += dy
    elif (((obj.type == "circle") or (obj.type == "ellipse")) or (obj.type == "polygon")) or (obj.type == "star"):
        obj.cx += dx
        obj.cy += dy
    elif obj.type == "line":
        obj.x1 += dx
        obj.y1 += dy
        obj.x2 += dx
        obj.y2 += dy
    elif obj.type == "path":
        @arrow
        def _cbyi9x_32(n):
            n.x += dx
            n.y += dy
            n.cx1 += dx
            n.cy1 += dy
            n.cx2 += dx
            n.cy2 += dy
        obj.nodes.forEach(_cbyi9x_32)
    elif (obj.type == "boolean") and Array.isArray(obj.children):
        obj.children.forEach(lambda c: moveObject(c, dx, dy))
    elif (obj.type == "clip") or (obj.type == "mask"):
        if obj.clip:
            moveObject(obj.clip, dx, dy)
        if obj.mask:
            moveObject(obj.mask, dx, dy)
        if Array.isArray(obj.children):
            obj.children.forEach(lambda c: moveObject(c, dx, dy))
def scaleObject(obj, s):
    if ((not obj) or (not isFinite(s))) or (s <= 0):
        return
    if isRectLike(obj):
        obj.width *= s
        obj.height *= s
    elif ((obj.type == "circle") or (obj.type == "polygon")) or (obj.type == "star"):
        obj.r *= s
    elif obj.type == "ellipse":
        obj.rx *= s
        obj.ry *= s
    elif obj.type == "text":
        obj.fontSize = Math.round(obj.fontSize * s)
    elif ((obj.type == "path") and Array.isArray(obj.nodes)) and (obj.nodes.length > 0):
        const bb = shapeBBox(obj)
        scaleObjectAbout(obj, s, bb.x + (bb.w / 2), bb.y + (bb.h / 2))
    elif ((obj.type == "boolean") or (obj.type == "clip")) or (obj.type == "mask"):
        const bb = shapeBBox(obj)
        scaleObjectAbout(obj, s, bb.x + (bb.w / 2), bb.y + (bb.h / 2))
# Scale geometry about a fixed center, so operated groups grow as one whole
# instead of each part growing in place.
def scaleObjectAbout(obj, s, cx, cy):
    if ((not obj) or (not isFinite(s))) or (s <= 0):
        return
    px = lambda x: cx + ((x - cx) * s)
    py = lambda y: cy + ((y - cy) * s)
    if isRectLike(obj) or (obj.type == "text"):
        obj.x = px(obj.x)
        obj.y = py(obj.y)
        if isRectLike(obj):
            obj.width *= s
            obj.height *= s
        else:
            obj.fontSize = Math.max(1, Math.round((obj.fontSize or 28) * s))
    elif (((obj.type == "circle") or (obj.type == "ellipse")) or (obj.type == "polygon")) or (obj.type == "star"):
        obj.cx = px(obj.cx)
        obj.cy = py(obj.cy)
        if ((obj.type == "circle") or (obj.type == "polygon")) or (obj.type == "star"):
            obj.r *= s
        else:
            obj.rx *= s
            obj.ry *= s
    elif obj.type == "line":
        obj.x1 = px(obj.x1)
        obj.y1 = py(obj.y1)
        obj.x2 = px(obj.x2)
        obj.y2 = py(obj.y2)
    elif (obj.type == "path") and Array.isArray(obj.nodes):
        @arrow
        def _cbyi9x_33(n):
            n.x = px(n.x)
            n.y = py(n.y)
            n.cx1 = px(n.cx1)
            n.cy1 = py(n.cy1)
            n.cx2 = px(n.cx2)
            n.cy2 = py(n.cy2)
        obj.nodes.forEach(_cbyi9x_33)
    elif (obj.type == "boolean") and Array.isArray(obj.children):
        obj.children.forEach(lambda c: scaleObjectAbout(c, s, cx, cy))
    elif (obj.type == "clip") or (obj.type == "mask"):
        if obj.clip:
            scaleObjectAbout(obj.clip, s, cx, cy)
        if obj.mask:
            scaleObjectAbout(obj.mask, s, cx, cy)
        if Array.isArray(obj.children):
            obj.children.forEach(lambda c: scaleObjectAbout(c, s, cx, cy))
def shapeToNodes(obj):
    if (not obj) or (obj.type == "path"):
        return None
    P = lambda x, y: {"x": x, "y": y, "cx1": x, "cy1": y, "cx2": x, "cy2": y}
    if obj.type == "rect":
        const x = obj.x or 0
        const y = obj.y or 0
        const w = obj.width or 0
        const h = obj.height or 0
        const rx = clampNum(obj.rx or 0, 0, Math.min(w, h) / 2)
        if not (rx > 0):
            return [{"x": x, "y": y, "cx1": x, "cy1": y, "cx2": x, "cy2": y}, {"x": x + w, "y": y, "cx1": x + w, "cy1": y, "cx2": x + w, "cy2": y}, {"x": x + w, "y": y + h, "cx1": x + w, "cy1": y + h, "cx2": x + w, "cy2": y + h}, {"x": x, "y": y + h, "cx1": x, "cy1": y + h, "cx2": x, "cy2": y + h}]
        # Rounded rectangle: 8 arc/edge nodes plus an explicit closing node so
        # every corner curve (including the wrap segment) is drawn, not chorded.
        const d = 0.5522847498 * rx
        const x0 = x
        const x1 = x + rx
        const x2 = (x + w) - rx
        const x3 = x + w
        const y0 = y
        const y1 = y + rx
        const y2 = (y + h) - rx
        const y3 = y + h
        const S = lambda px, py, ax, ay, bx, by: {"x": px, "y": py, "cx1": ax, "cy1": ay, "cx2": bx, "cy2": by}
        return [S(x2, y0, x2, y0, x2 + d, y0), S(x3, y1, x3, y1 - d, x3, y1), S(x3, y2, x3, y2, x3, y2 + d), S(x2, y3, x2 + d, y3, x2, y3), S(x1, y3, x1, y3, x1 - d, y3), S(x0, y2, x0, y2 + d, x0, y2), S(x0, y1, x0, y1, x0, y1 - d), S(x1, y0, x1 - d, y0, x1, y0), S(x2, y0, x2, y0, x2, y0)]
    if (obj.type == "circle") or (obj.type == "ellipse"):
        const cx = obj.cx or 0
        const cy = obj.cy or 0
        const rx = (obj.r or 0) if (obj.type == "circle") else (obj.rx or 0)
        const ry = (obj.r or 0) if (obj.type == "circle") else (obj.ry or 0)
        const k = 0.5522847498
        const kx = k * rx
        const ky = k * ry
        # Explicit closing node: otherwise the wrap arc is dropped (stroke)
        # or chorded (fill), leaving a visible sliver out of the loop.
        return [{"x": cx + rx, "y": cy, "cx1": cx + rx, "cy1": cy - ky, "cx2": cx + rx, "cy2": cy + ky}, {"x": cx, "y": cy + ry, "cx1": cx + kx, "cy1": cy + ry, "cx2": cx - kx, "cy2": cy + ry}, {"x": cx - rx, "y": cy, "cx1": cx - rx, "cy1": cy + ky, "cx2": cx - rx, "cy2": cy - ky}, {"x": cx, "y": cy - ry, "cx1": cx - kx, "cy1": cy - ry, "cx2": cx + kx, "cy2": cy - ry}, {"x": cx + rx, "y": cy, "cx1": cx + rx, "cy1": cy - ky, "cx2": cx + rx, "cy2": cy + ky}]
    if (obj.type == "polygon") or (obj.type == "star"):
        let pts = polyPoints(obj) if (obj.type == "polygon") else buildStarPoints(obj.cx or 0, obj.cy or 0, obj.points or 5, obj.r or 0, (obj.r or 0) / 2).split(" ").map(lambda p: p.split(",").map(Number))
        if ((obj.variant or "poly") == "squircle") and (pts.length > 32):
            pts = pts.filter(lambda _, i: (i % 2) == 0)
        js(r"""return pts.map(([x, y]) => P(x, y));""")
    if obj.type == "line":
        return [P(obj.x1 or 0, obj.y1 or 0), P(obj.x2 or 0, obj.y2 or 0)]
    return None
# Nodes of the primary selected path (if any) — the Bezier tool extends these.
def selectedPathNodes():
    if selectedIndices.length == 0:
        return None
    obj = objects[selectedIndices[0]]
    if (obj and (obj.type == "path")) and Array.isArray(obj.nodes):
        return obj.nodes
    return None
def convertSelectedToPath():
    if selectedIndices.length == 0:
        return
    if not selectedIndices.some(lambda idx: shapeToNodes(objects[idx])):
        return
    pushHistory(True)
    converted = False
    @arrow
    def _cbyi9x_34(idx):
        obj = objects[idx]
        nodes = shapeToNodes(obj)
        if nodes:
            objects[idx] = {**obj, "type": "path", "nodes": nodes}
            converted = True
    selectedIndices.forEach(_cbyi9x_34)
    if converted:
        playUISound("snap")
# Close a path loop by appending an exact copy of its first node (tangents
# included). Drafts finalize into new objects; selected paths update live.
def finishPathClosed(nodesArray):
    if (not nodesArray) or (nodesArray.length < 3):
        return False
    first = nodesArray[0]
    nodesArray.push({"x": first.x, "y": first.y, "cx1": first.cx1, "cy1": first.cy1, "cx2": first.cx2, "cy2": first.cy2})
    if nodesArray == activePathNodes:
        finalizeBezierPath()
    else:
        playUISound("snap")
        render()
    return True
def finalizeBezierPath():
    if activePathNodes.length > 1:
        pushHistory(True)
        objects.push({"type": "path", "pathMode": bezierMode, "nodes": JSON.parse(JSON.stringify(activePathNodes)), "fill": activePrimaryColor, "fill2": activeSecondaryColor, "fillType": "none", "stroke": activePrimaryColor, "strokeWidth": 4, "opacity": 1, "blur": 0, "rotation": 0})
        selectedIndices = [objects.length - 1]
        playUISound("snap")
    activePathNodes = []
    render()
def renderPreviewPencil():
    previewLayer.innerHTML = ""
    pathEl = document.createElementNS("http://www.w3.org/2000/svg", "path")
    pathEl.setAttribute("d", buildPathData(pencilPoints))
    pathEl.setAttribute("fill", "none")
    pathEl.setAttribute("stroke", activePrimaryColor)
    pathEl.setAttribute("stroke-width", "3")
    previewLayer.appendChild(pathEl)
# Snap a point so the segment from base keeps its length but locks to the
# nearest 15 degrees. Used by the line + bezier tools while Control (or Cmd)
# is held. Returns [x, y].
def snapAngle15(px, py, bx, by):
    dx = px - bx
    dy = py - by
    len = Math.hypot(dx, dy)
    if not (len > 1e-9):
        return [px, py]
    step = Math.PI / 12
    a = Math.round(Math.atan2(dy, dx) / step) * step
    return [bx + (Math.cos(a) * len), by + (Math.sin(a) * len)]
def angleSnapOn(evt):
    return not (not (evt and (evt.ctrlKey or evt.metaKey)))
def renderPreviewShape():
    previewLayer.innerHTML = ""
    p1 = startPoint
    p2 = currentDragPos
    x = Math.min(p1.x, p2.x)
    y = Math.min(p1.y, p2.y)
    w = Math.abs(p2.x - p1.x)
    h = Math.abs(p2.y - p1.y)
    if currentTool == "bezier":
        const draft = activePathNodes if (activePathNodes.length > 0) else selectedPathNodes()
        if draft and (draft.length > 0):
            let gx = p2.x
            let gy = p2.y
            const b0 = draft[draft.length - 1]
            if previewAngleSnap and (bezierMode != "paraxial"):
                const sn = snapAngle15(gx, gy, b0.x, b0.y)
                gx = sn[0]
                gy = sn[1]
            if bezierMode == "paraxial":
                if Math.abs(gx - b0.x) > Math.abs(gy - b0.y):
                    gy = b0.y
                else:
                    gx = b0.x
            # Preview must match what gets committed! Straight/paraxial nodes are
            # stored with degenerate handles (cx1=cx2=x), so preview them the same
            # way — the old code always used ±30 handles and drew a phantom curve!
            # Spiro/bspline are resampled like displayNodesFor() does! Classic
            # bezier mode is corner-aware: click-placed anchors commit straight,
            # so they preview straight — smooth preview only after handles exist!
            let previewNodes
            if (bezierMode == "straight") or (bezierMode == "paraxial"):
                const straightDraft = draft.map(lambda n, i: {**n, "cx2": n.x, "cy2": n.y} if (i == (draft.length - 1)) else n)
                previewNodes = [*straightDraft, {"x": gx, "y": gy, "cx1": gx, "cy1": gy, "cx2": gx, "cy2": gy}]
            elif bezierMode == "spiro":
                previewNodes = catmullRom2bezier([*draft, {"x": gx, "y": gy, "cx1": gx, "cy1": gy, "cx2": gx, "cy2": gy}])
            elif bezierMode == "bspline":
                previewNodes = bsplineToBezier([*draft, {"x": gx, "y": gy, "cx1": gx, "cy1": gy, "cx2": gx, "cy2": gy}])
            else:
                const last = draft[draft.length - 1]
                const hasOutHandle = Math.hypot((last.cx2 ?? last.x) - last.x, (last.cy2 ?? last.y) - last.y) > 0.75
                if hasOutHandle:
                    previewNodes = [*draft, {"x": gx, "y": gy, "cx1": gx - 30, "cy1": gy, "cx2": gx + 30, "cy2": gy}]
                else:
                    previewNodes = [*draft, {"x": gx, "y": gy, "cx1": gx, "cy1": gy, "cx2": gx, "cy2": gy}]
            const pathEl = document.createElementNS("http://www.w3.org/2000/svg", "path")
            pathEl.setAttribute("d", buildPathData(previewNodes))
            pathEl.setAttribute("fill", "none")
            pathEl.setAttribute("stroke", activePrimaryColor)
            pathEl.setAttribute("stroke-width", "2")
            pathEl.setAttribute("stroke-dasharray", "4 4")
            previewLayer.appendChild(pathEl)
            return
    el = document.createElementNS("http://www.w3.org/2000/svg", "rect" if ((currentTool == "rect") or (currentTool == "roundrect")) else ("circle" if (((currentTool == "circle") or (currentTool == "polygon")) or (currentTool == "triangle")) else ("polygon" if (currentTool == "star") else ("ellipse" if (currentTool == "ellipse") else "line"))))
    el.classList.add("preview-shape")
    if (currentTool == "rect") or (currentTool == "roundrect"):
        el.setAttribute("x", x)
        el.setAttribute("y", y)
        el.setAttribute("width", w)
        el.setAttribute("height", h)
    elif ((currentTool == "circle") or (currentTool == "polygon")) or (currentTool == "triangle"):
        el.setAttribute("cx", p1.x)
        el.setAttribute("cy", p1.y)
        el.setAttribute("r", Math.hypot(p2.x - p1.x, p2.y - p1.y))
    elif currentTool == "star":
        el.setAttribute("points", buildStarPoints(p1.x, p1.y, 5, Math.hypot(p2.x - p1.x, p2.y - p1.y), Math.hypot(p2.x - p1.x, p2.y - p1.y) / 2))
    elif currentTool == "ellipse":
        el.setAttribute("cx", x + (w / 2))
        el.setAttribute("cy", y + (h / 2))
        el.setAttribute("rx", Math.max(w / 2, 4))
        el.setAttribute("ry", Math.max(h / 2, 4))
    elif currentTool == "line":
        let lx2 = p2.x
        let ly2 = p2.y
        if previewAngleSnap:
            const sn = snapAngle15(lx2, ly2, p1.x, p1.y)
            lx2 = sn[0]
            ly2 = sn[1]
        el.setAttribute("x1", p1.x)
        el.setAttribute("y1", p1.y)
        el.setAttribute("x2", lx2)
        el.setAttribute("y2", ly2)
    previewLayer.appendChild(el)
# ---- Unified effects filter: blur + inner shadow + drop shadow ----
# Chain: source -> [gaussian blur] -> [inner shadow merged under] -> [drop shadow].
# Returns a filter url, or null when there is nothing to do.
def buildFxFilterInto(defsEl, id, blurVal, fx):
    drop = fx and fx.drop
    inner = fx and fx.inner
    hasBlur = (parseFloat(blurVal) or 0) > 0
    if ((not hasBlur) and (not drop)) and (not inner):
        return None
    NS = "http://www.w3.org/2000/svg"
    @arrow
    def _cbyi9x_35(parent, tag, attrs):
        el = document.createElementNS(NS, tag)
        forin k in attrs:
            el.setAttribute(k, attrs[k])
        parent.appendChild(el)
        return el
    fe = _cbyi9x_35
    f = document.createElementNS(NS, "filter")
    f.setAttribute("id", id)
    f.setAttribute("x", "-60%")
    f.setAttribute("y", "-60%")
    f.setAttribute("width", "220%")
    f.setAttribute("height", "220%")
    cur = "SourceGraphic"
    if hasBlur:
        fe(f, "feGaussianBlur", {"in": "SourceGraphic", "stdDeviation": clampNum(blurVal, 0, 20), "result": "fxs"})
        cur = "fxs"
    if inner:
        let curAlpha = "SourceAlpha"
        if cur != "SourceGraphic":
            fe(f, "feColorMatrix", {"in": cur, "result": "fxsa"}).setAttribute("values", "0 0 0 0 0  0 0 0 0 0  0 0 0 0 0  0 0 0 1 0")
            curAlpha = "fxsa"
        fe(f, "feComponentTransfer", {"in": cur, "result": "fxia"}).appendChild(fe(document.createElementNS(NS, "filter"), "feFuncA", {"type": "table", "tableValues": "1 0"}))
        const sc = stopStyle(inner.color or "#000000cc", "#000000cc")
        fe(f, "feGaussianBlur", {"in": "fxia", "stdDeviation": clampNum(inner.blur, 0, 30), "result": "fxib"})
        fe(f, "feOffset", {"in": "fxib", "dx": inner.dx or 0, "dy": inner.dy or 0, "result": "fxio"})
        fe(f, "feFlood", {"flood-color": sc.color, "flood-opacity": sc.opacity, "result": "fxic"})
        fe(f, "feComposite", {"in": "fxic", "in2": "fxio", "operator": "in", "result": "fxish"})
        fe(f, "feComposite", {"in": "fxish", "in2": curAlpha, "operator": "in", "result": "fxs2"})
        const mg = fe(f, "feMerge", {"result": "fxm"})
        fe(mg, "feMergeNode", {"in": cur})
        fe(mg, "feMergeNode", {"in": "fxs2"})
        cur = "fxm"
    if drop:
        const sc = stopStyle(drop.color or "#00000080", "#00000080")
        fe(f, "feDropShadow", {"in": cur, "dx": drop.dx or 0, "dy": drop.dy or 0, "stdDeviation": clampNum(drop.blur, 0, 30), "flood-color": sc.color, "flood-opacity": sc.opacity})
    defsEl.appendChild(f)
    return f"url(#{id})"
# Gradient angle helpers. Angle convention: 0 = left-to-right (matches the
# classic SVG default look), 90 = top-to-bottom, clockwise positive.
# scale (optional, default 1) stretches the vector, so CSS-converted gradients can span the box like CSS does!
def linearGradientVector(angleDeg, scale):
    a = ((parseFloat(angleDeg) or 0) * Math.PI) / 180
    k = parseFloat(scale) if (parseFloat(scale) > 0) else 1
    dx = Math.cos(a) * k
    dy = Math.sin(a) * k
    r = lambda n: Math.round(n * 1000) / 1000
    return {"x1": r(0.5 - (dx / 2)), "y1": r(0.5 - (dy / 2)), "x2": r(0.5 + (dx / 2)), "y2": r(0.5 + (dy / 2))}
# A radial gradient with its own centre and size (fractions of the shape's box: cx, cy, rx, ry), so it can be an
# oval or sit off-centre, like CSS's radial-gradient(130% 95% at 50% 120%, ...)
def applyRadialShape(gradEl, r):
    n = lambda v, d: parseFloat(v) if isFinite(parseFloat(v)) else d
    gradEl.setAttribute("cx", 0)
    gradEl.setAttribute("cy", 0)
    gradEl.setAttribute("r", 1)
    gradEl.setAttribute("gradientTransform", f"translate({n(r.cx, 0.5)} {n(r.cy, 0.5)}) scale({Math.max(0.0001, n(r.rx, 0.5))} {Math.max(0.0001, n(r.ry, 0.5))})")
# A linear fill gradient: the Gradient tool's own line (fillLine, fractions of the shape's box, past 0 or 1 is fine) or else the angle
def applyFillGradient(gradEl, obj):
    L = obj.fillLine
    if L and [L.x1, L.y1, L.x2, L.y2].every(isFinite):
        const r = lambda n: Math.round(n * 10000) / 10000
        gradEl.setAttribute("x1", r(L.x1))
        gradEl.setAttribute("y1", r(L.y1))
        gradEl.setAttribute("x2", r(L.x2))
        gradEl.setAttribute("y2", r(L.y2))
    else:
        applyGradientAngle(gradEl, obj.fillAngle, obj.fillScale)
def applyGradientAngle(gradEl, angleDeg, scale):
    v = linearGradientVector(angleDeg, scale)
    gradEl.setAttribute("x1", v.x1)
    gradEl.setAttribute("y1", v.y1)
    gradEl.setAttribute("x2", v.x2)
    gradEl.setAttribute("y2", v.y2)
# Standalone leaf painter (used inside boolean/clip/mask groups).
# Mirrors the top-level leaf path in render(); keeps gradients working via unique idp.
# mode: 'both' (default) | 'fill' (suppress stroke) | 'stroke' (suppress fill).
def leafPaintFor(obj, idp, mode):
    fillAttr = obj.fill or activePrimaryColor
    if (obj.fillType == "linear") or (obj.fillType == "radial"):
        const gradId = f"grad-{idp}"
        const grad = document.createElementNS("http://www.w3.org/2000/svg", "linearGradient" if (obj.fillType == "linear") else "radialGradient")
        grad.setAttribute("id", gradId)
        if obj.fillType == "linear":
            applyFillGradient(grad, obj)
        elif obj.fillRadial:
            applyRadialShape(grad, obj.fillRadial)
        @arrow
        def _cbyi9x_36(s):
            st = stopStyle(s.c, activePrimaryColor)
            return f"<stop offset=\"{+(clampNum(s.o, 0, 1) * 100).toFixed(3)}%\" stop-color=\"{st.color}\" stop-opacity=\"{st.opacity}\" />"
        grad.innerHTML = getFillStops(obj).map(_cbyi9x_36).join("")
        defs.appendChild(grad)
        fillAttr = f"url(#{gradId})"
    elif obj.fillType == "none":
        fillAttr = "none"
    if mode == "stroke":
        fillAttr = "none"
    strokeAttr = obj.stroke or "#ffffffff"
    strokeType = obj.strokeType or "color"
    if (strokeType == "linear") or (strokeType == "radial"):
        const sgradId = f"sgrad-{idp}"
        const sgrad = document.createElementNS("http://www.w3.org/2000/svg", "linearGradient" if (strokeType == "linear") else "radialGradient")
        sgrad.setAttribute("id", sgradId)
        if strokeType == "linear":
            applyGradientAngle(sgrad, obj.strokeAngle)
        @arrow
        def _cbyi9x_37(s):
            st = stopStyle(s.c, "#ffffffff")
            return f"<stop offset=\"{+(clampNum(s.o, 0, 1) * 100).toFixed(3)}%\" stop-color=\"{st.color}\" stop-opacity=\"{st.opacity}\" />"
        sgrad.innerHTML = getStrokeStops(obj).map(_cbyi9x_37).join("")
        defs.appendChild(sgrad)
        strokeAttr = f"url(#{sgradId})"
    elif strokeType == "none":
        strokeAttr = "none"
    if mode == "fill":
        strokeAttr = "none"
    filterAttr = buildFxFilterInto(defs, f"fx-{idp}", obj.blur, obj.effects)
    el = None
    if obj.type == "rect":
        el = document.createElementNS("http://www.w3.org/2000/svg", "rect")
        el.setAttribute("x", obj.x)
        el.setAttribute("y", obj.y)
        el.setAttribute("width", obj.width)
        el.setAttribute("height", obj.height)
        el.setAttribute("rx", obj.rx or 0)
    elif obj.type == "circle":
        el = document.createElementNS("http://www.w3.org/2000/svg", "circle")
        el.setAttribute("cx", obj.cx)
        el.setAttribute("cy", obj.cy)
        el.setAttribute("r", obj.r)
    elif obj.type == "ellipse":
        el = document.createElementNS("http://www.w3.org/2000/svg", "ellipse")
        el.setAttribute("cx", obj.cx)
        el.setAttribute("cy", obj.cy)
        el.setAttribute("rx", obj.rx)
        el.setAttribute("ry", obj.ry)
    elif obj.type == "line":
        el = document.createElementNS("http://www.w3.org/2000/svg", "line")
        el.setAttribute("x1", obj.x1)
        el.setAttribute("y1", obj.y1)
        el.setAttribute("x2", obj.x2)
        el.setAttribute("y2", obj.y2)
    elif obj.type == "polygon":
        const pts = polyPoints(obj)
        if ((obj.variant or "poly") == "squircle") or ((obj.roundness or 0) > 0):
            el = document.createElementNS("http://www.w3.org/2000/svg", "path")
            el.setAttribute("d", polyPathFromPoints(pts) if ((obj.variant or "poly") == "squircle") else roundedPolyPath(pts, clampNum(obj.roundness or 0, 0, 1)))
        else:
            el = document.createElementNS("http://www.w3.org/2000/svg", "polygon")
            el.setAttribute("points", pts.map(lambda p: f"{p[0]},{p[1]}").join(" "))
    elif obj.type == "star":
        el = document.createElementNS("http://www.w3.org/2000/svg", "polygon")
        el.setAttribute("points", buildStarPoints(obj.cx, obj.cy, obj.points or 5, obj.r, obj.r / 2))
    elif obj.type == "image":
        el = document.createElementNS("http://www.w3.org/2000/svg", "image")
        el.setAttribute("x", obj.x)
        el.setAttribute("y", obj.y)
        el.setAttribute("width", obj.width)
        el.setAttribute("height", obj.height)
        el.setAttribute("href", obj.href or "")
        el.setAttribute("preserveAspectRatio", obj.aspect or "none")
    elif obj.type == "text":
        el = document.createElementNS("http://www.w3.org/2000/svg", "text")
        el.setAttribute("x", obj.x)
        el.setAttribute("y", obj.y)
        applyTextAttrs(el, obj)
        el.textContent = obj.text or "Inkpath"
    elif obj.type == "path":
        el = document.createElementNS("http://www.w3.org/2000/svg", "path")
        el.setAttribute("d", buildPathData(displayNodesFor(obj)))
    if not el:
        return {"el": None, "filterAttr": None}
    el.classList.add("shape-element")
    el.setAttribute("fill", fillAttr)
    el.setAttribute("stroke", strokeAttr)
    el.setAttribute("stroke-width", obj.strokeWidth ?? 2)
    el.setAttribute("opacity", obj.opacity if (obj.opacity != undefined) else 1)
    if filterAttr:
        el.setAttribute("filter", filterAttr)
    if obj.rotation:
        el.setAttribute("transform", f"rotate({obj.rotation} {getCenter(obj).x} {getCenter(obj).y})")
    if window.inkpathExtras:
        window.inkpathExtras.apply(el, obj, String(idp))
    return {"el": el, "filterAttr": filterAttr}
def selectHandlerFor(topIdx):
    @arrow
    def _cbyi9x_38(e):
        if e.button == 2:
            return
        if (((currentTool == "select") or (currentTool == "node")) or (currentTool == "eyedropper")) or (currentTool == "eraser"):
            e.stopPropagation()
            noteTap(topIdx, e)
            if (not e.shiftKey) and (not selectedIndices.includes(topIdx)):
                selectedIndices = [topIdx]
            elif e.shiftKey:
                if selectedIndices.includes(topIdx):
                    selectedIndices = selectedIndices.filter(lambda i: i != topIdx)
                else:
                    selectedIndices.push(topIdx)
            if currentTool == "node":
                convertSelectedToPath()
            playUISound("click")
            if currentTool == "eraser":
                deleteSelectedObject()
                return
            isMovingShape = currentTool == "select"
            currentDragPos = getMousePos(e)
            render()
    return _cbyi9x_38
def renderChildInto(child, idp, parent, topIdx):
    if not child:
        return
    if ((child.type == "boolean") or (child.type == "clip")) or (child.type == "mask"):
        renderContainerInto(child, idp, parent, topIdx)
        return
    built = leafPaintFor(child, idp)
    if not built.el:
        return
    built.el.dataset.idx = topIdx
    built.el.onmousedown = selectHandlerFor(topIdx)
    parent.appendChild(built.el)
def silhouettePathEl(d, fill, transform):
    p = document.createElementNS("http://www.w3.org/2000/svg", "path")
    p.setAttribute("d", d)
    p.setAttribute("fill", fill)
    if transform:
        p.setAttribute("transform", transform)
    return p
# Silhouette plus the source shape's own rotation, so clip/mask/boolean
# cutouts stay aligned when the source shape is rotated. The center matches
# getCenter(), which is also what leaf rendering rotates about.
def silhouetteWithTransform(obj):
    d = silhouettePathData(obj)
    r = (parseFloat(obj.rotation) or 0) if obj else 0
    if not r:
        return {"d": d, "transform": None}
    c = getCenter(obj)
    return {"d": d, "transform": f"rotate({r} {c.x} {c.y})"}
# Mask region expanded to survive any rotation about a center inside the
# bbox (worst-case reach = full diagonal). Extra area is harmless.
def expandedRegion(bb):
    pad = Math.hypot(Math.max(bb.w, 1), Math.max(bb.h, 1))
    return {"x": bb.x - pad, "y": bb.y - pad, "w": Math.max(bb.w, 1) + (pad * 2), "h": Math.max(bb.h, 1) + (pad * 2)}
def coverRect(region, fill):
    r = document.createElementNS("http://www.w3.org/2000/svg", "rect")
    r.setAttribute("x", region.x)
    r.setAttribute("y", region.y)
    r.setAttribute("width", region.w)
    r.setAttribute("height", region.h)
    r.setAttribute("fill", fill)
    return r
def renderContainerInto(obj, idp, parent, topIdx):
    svgNS = "http://www.w3.org/2000/svg"
    g = document.createElementNS(svgNS, "g")
    g.dataset.idx = topIdx
    g.setAttribute("opacity", obj.opacity if (obj.opacity != undefined) else 1)
    if obj.rotation:
        const c = getCenter(obj)
        g.setAttribute("transform", f"rotate({obj.rotation} {c.x} {c.y})")
    bf = buildFxFilterInto(defs, f"fxc-{idp}", obj.blur, obj.effects)
    if bf:
        g.setAttribute("filter", bf)
    if window.inkpathExtras:
        window.inkpathExtras.applyGroup(g, obj)
    if obj.type == "boolean":
        const kids = obj.children if Array.isArray(obj.children) else []
        if obj.op == "union":
            # True union look: fills merged (no interior strokes), then one
            # outline per leaf drawn only where it lies outside the others.
            const bb = unionBBox(kids.map(shapeBBox))
            const region = expandedRegion(bb)
            @arrow
            def _cbyi9x_39(c, childIdp, mode):
                if (((not c) or (c.type == "boolean")) or (c.type == "clip")) or (c.type == "mask"):
                    return
                built = leafPaintFor(c, childIdp, mode)
                if not built.el:
                    return
                built.el.dataset.idx = topIdx
                built.el.onmousedown = selectHandlerFor(topIdx)
                g.appendChild(built.el)
            const paintKid = _cbyi9x_39
            @arrow
            def _cbyi9x_40(c, i):
                if c and (((c.type == "boolean") or (c.type == "clip")) or (c.type == "mask")):
                    renderChildInto(c, f"{idp}uf{i}", g, topIdx)
                else:
                    paintKid(c, f"{idp}uf{i}", "fill")
            kids.forEach(_cbyi9x_40)
            @arrow
            def _cbyi9x_41(c, i):
                if (((not c) or (c.type == "boolean")) or (c.type == "clip")) or (c.type == "mask"):
                    return
                if ((c.strokeType or "color") == "none") or (not ((c.strokeWidth ?? 2) > 0)):
                    return
                others = kids.filter(lambda o, j: (j != i) and o)
                if others.length == 0:
                    paintKid(c, f"{idp}us{i}", "stroke")
                    return
                const mId = f"bunl-{idp}n{i}"
                const mask = document.createElementNS(svgNS, "mask")
                mask.setAttribute("id", mId)
                mask.setAttribute("maskUnits", "userSpaceOnUse")
                mask.setAttribute("x", region.x)
                mask.setAttribute("y", region.y)
                mask.setAttribute("width", region.w)
                mask.setAttribute("height", region.h)
                mask.appendChild(coverRect(region, "#ffffff"))
                @arrow
                def _cbyi9x_42(o):
                    const cut = silhouetteWithTransform(o)
                    mask.appendChild(silhouettePathEl(cut.d, "#000000", cut.transform))
                others.forEach(_cbyi9x_42)
                defs.appendChild(mask)
                const ga = document.createElementNS(svgNS, "g")
                ga.setAttribute("mask", f"url(#{mId})")
                built = leafPaintFor(c, f"{idp}us{i}", "stroke")
                if built.el:
                    built.el.dataset.idx = topIdx
                    built.el.onmousedown = selectHandlerFor(topIdx)
                    ga.appendChild(built.el)
                g.appendChild(ga)
            kids.forEach(_cbyi9x_41)
        elif (obj.op == "subtract") and (kids.length >= 2):
            const bb = unionBBox(kids.map(shapeBBox))
            const region = expandedRegion(bb)
            const mId = f"bsub-{idp}"
            const mask = document.createElementNS(svgNS, "mask")
            mask.setAttribute("id", mId)
            mask.setAttribute("maskUnits", "userSpaceOnUse")
            mask.setAttribute("x", region.x)
            mask.setAttribute("y", region.y)
            mask.setAttribute("width", region.w)
            mask.setAttribute("height", region.h)
            mask.appendChild(coverRect(region, "#ffffff"))
            const cut = silhouetteWithTransform(kids[1])
            mask.appendChild(silhouettePathEl(cut.d, "#000000", cut.transform))
            defs.appendChild(mask)
            const ga = document.createElementNS(svgNS, "g")
            ga.setAttribute("mask", f"url(#{mId})")
            renderChildInto(kids[0], f"{idp}sa", ga, topIdx)
            g.appendChild(ga)
        elif (obj.op == "intersect") and (kids.length >= 2):
            const cId = f"bint-{idp}"
            const clip = document.createElementNS(svgNS, "clipPath")
            clip.setAttribute("id", cId)
            const area = silhouetteWithTransform(kids[1])
            clip.appendChild(silhouettePathEl(area.d, "#000000", area.transform))
            defs.appendChild(clip)
            const ga = document.createElementNS(svgNS, "g")
            ga.setAttribute("clip-path", f"url(#{cId})")
            renderChildInto(kids[0], f"{idp}ia", ga, topIdx)
            g.appendChild(ga)
        elif (obj.op == "exclude") and (kids.length >= 2):
            const bb = unionBBox(kids.map(shapeBBox))
            const region = expandedRegion(bb)
            js(r"""[['a', kids[0], kids[1]], ['b', kids[1], kids[0]]].forEach(([tag, A, B], k) => {
                const mId = `bexc-${idp}${tag}`;
                const mask = document.createElementNS(svgNS, 'mask');
                mask.setAttribute('id', mId);
                mask.setAttribute('maskUnits', 'userSpaceOnUse');
                mask.setAttribute('x', region.x); mask.setAttribute('y', region.y);
                mask.setAttribute('width', region.w); mask.setAttribute('height', region.h);
                mask.appendChild(coverRect(region, '#ffffff'));
                const cut = silhouetteWithTransform(B);
                mask.appendChild(silhouettePathEl(cut.d, '#000000', cut.transform));
                defs.appendChild(mask);
                const ga = document.createElementNS(svgNS, 'g');
                ga.setAttribute('mask', `url(#${mId})`);
                renderChildInto(A, `${idp}e${k}`, ga, topIdx);
                g.appendChild(ga);
            });""")
        else:
            kids.forEach(lambda c, i: renderChildInto(c, f"{idp}u{i}", g, topIdx))
    elif obj.type == "clip":
        const kids = obj.children if Array.isArray(obj.children) else []
        const cId = f"bclip-{idp}"
        const clip = document.createElementNS(svgNS, "clipPath")
        clip.setAttribute("id", cId)
        const area = silhouetteWithTransform(obj.clip or kids[0])
        clip.appendChild(silhouettePathEl(area.d, "#000000", area.transform))
        defs.appendChild(clip)
        const ga = document.createElementNS(svgNS, "g")
        ga.setAttribute("clip-path", f"url(#{cId})")
        kids.forEach(lambda c, i: renderChildInto(c, f"{idp}c{i}", ga, topIdx))
        g.appendChild(ga)
    elif obj.type == "mask":
        const kids = obj.children if Array.isArray(obj.children) else []
        const bb = unionBBox([shapeBBox(obj.mask) if obj.mask else None, *kids.map(shapeBBox)])
        const region = expandedRegion(bb)
        const mId = f"bmask-{idp}"
        const mask = document.createElementNS(svgNS, "mask")
        mask.setAttribute("id", mId)
        mask.setAttribute("maskUnits", "userSpaceOnUse")
        mask.setAttribute("x", region.x)
        mask.setAttribute("y", region.y)
        mask.setAttribute("width", region.w)
        mask.setAttribute("height", region.h)
        mask.appendChild(coverRect(region, "#000000"))
        const area = silhouetteWithTransform(obj.mask or kids[0])
        mask.appendChild(silhouettePathEl(area.d, "#ffffff", area.transform))
        defs.appendChild(mask)
        const ga = document.createElementNS(svgNS, "g")
        ga.setAttribute("mask", f"url(#{mId})")
        kids.forEach(lambda c, i: renderChildInto(c, f"{idp}m{i}", ga, topIdx))
        g.appendChild(ga)
    if selectedIndices.includes(topIdx):
        g.classList.add("shape-selected")
    g.onmousedown = selectHandlerFor(topIdx)
    parent.appendChild(g)
def render():
    drawLayer.innerHTML = ""
    uiLayer.innerHTML = ""
    defs.innerHTML = ""
    boundaryBox = document.createElementNS("http://www.w3.org/2000/svg", "rect")
    boundaryBox.setAttribute("x", 0)
    boundaryBox.setAttribute("y", 0)
    boundaryBox.setAttribute("width", CANVAS_BOUNDS.width)
    boundaryBox.setAttribute("height", CANVAS_BOUNDS.height)
    boundaryBox.setAttribute("fill", "none")
    boundaryBox.setAttribute("stroke", "rgba(163, 5, 255, 0.4)")
    boundaryBox.setAttribute("stroke-width", "2")
    boundaryBox.setAttribute("stroke-dasharray", "8 8")
    drawLayer.appendChild(boundaryBox)
    @arrow
    def _cbyi9x_43(obj, idx):
        start = drawLayer.childNodes.length
        renderOne(obj, idx)
        # Blur Behind (frosted glass) and animation wrap what the object just drew (inkpath/blur-behind.js, animation.js)
        # (Blur Behind moves the shapes drawn before this one into a masked group, so it says where this shape's nodes start now)
        if window.inkpathBB:
            const at = window.inkpathBB.after(obj, idx, start, drawLayer)
            if (typeof(at)) == "number":
                start = at
        if window.inkpathAnim:
            window.inkpathAnim.after(obj, idx, start, drawLayer)
    objects.forEach(_cbyi9x_43)
    if (selectedIndices.length > 0) and (currentTool == "select"):
        drawTransformHandles()
    if ((currentTool == "node") or (currentTool == "bezier")) and ((selectedIndices.length > 0) or (activePathNodes.length > 0)):
        const nodes = selectedPathNodes() or (activePathNodes if (currentTool == "bezier") else objects[selectedIndices[0]].nodes)
        const showControls = activeCurveMode() == "bezier"
        if nodes:
            @arrow
            def _cbyi9x_44(node, i):
                if showControls:
                    createLine(node.x, node.y, node.cx1, node.cy1, "control-line")
                    createLine(node.x, node.y, node.cx2, node.cy2, "control-line")
                    @arrow
                    def _cbyi9x_45(e):
                        e.stopPropagation()
                        dragTarget = {"kind": "control1", "index": i}
                    createCircle(node.cx1, node.cy1, 5, "control-handle", _cbyi9x_45)
                    @arrow
                    def _cbyi9x_46(e):
                        e.stopPropagation()
                        dragTarget = {"kind": "control2", "index": i}
                    createCircle(node.cx2, node.cy2, 5, "control-handle", _cbyi9x_46)
                @arrow
                def _cbyi9x_47(e):
                    e.stopPropagation()
                    dragTarget = {"kind": "node", "index": i}
                    if currentTool == "bezier":
                        nodePress = {"nodes": nodes, "index": i, "x": e.clientX, "y": e.clientY}
                circle = createCircle(node.x, node.y, 7, "node-handle", _cbyi9x_47)
                @arrow
                def _cbyi9x_48():
                    if nodes.length > 2:
                        nodes.splice(i, 1)
                        playUISound("delete")
                        render()
                circle.ondblclick = _cbyi9x_48
            nodes.forEach(_cbyi9x_44)
    applyTransform()
    syncInspector()
    if window.inkpathExtras:
        window.inkpathExtras.sync()
    if window.inkpathAnim:
        window.inkpathAnim.sync()
def renderOne(obj, idx):
    if ((obj.type == "boolean") or (obj.type == "clip")) or (obj.type == "mask"):
        renderContainerInto(obj, f"{idx}", drawLayer, idx)
        return
    let el
    fillAttr = obj.fill or activePrimaryColor
    if (obj.fillType == "linear") or (obj.fillType == "radial"):
        const gradId = f"grad-{idx}"
        const grad = document.createElementNS("http://www.w3.org/2000/svg", "linearGradient" if (obj.fillType == "linear") else "radialGradient")
        grad.setAttribute("id", gradId)
        if obj.fillType == "linear":
            applyFillGradient(grad, obj)
        elif obj.fillRadial:
            applyRadialShape(grad, obj.fillRadial)
        @arrow
        def _cbyi9x_49(s):
            st = stopStyle(s.c, activePrimaryColor)
            return f"<stop offset=\"{+(clampNum(s.o, 0, 1) * 100).toFixed(3)}%\" stop-color=\"{st.color}\" stop-opacity=\"{st.opacity}\" />"
        grad.innerHTML = getFillStops(obj).map(_cbyi9x_49).join("")
        defs.appendChild(grad)
        fillAttr = f"url(#{gradId})"
    elif obj.fillType == "none":
        fillAttr = "none"
    strokeAttr = obj.stroke or "#ffffffff"
    strokeType = obj.strokeType or "color"
    if (strokeType == "linear") or (strokeType == "radial"):
        const sgradId = f"sgrad-{idx}"
        const sgrad = document.createElementNS("http://www.w3.org/2000/svg", "linearGradient" if (strokeType == "linear") else "radialGradient")
        sgrad.setAttribute("id", sgradId)
        if strokeType == "linear":
            applyGradientAngle(sgrad, obj.strokeAngle)
        @arrow
        def _cbyi9x_50(s):
            st = stopStyle(s.c, "#ffffffff")
            return f"<stop offset=\"{+(clampNum(s.o, 0, 1) * 100).toFixed(3)}%\" stop-color=\"{st.color}\" stop-opacity=\"{st.opacity}\" />"
        sgrad.innerHTML = getStrokeStops(obj).map(_cbyi9x_50).join("")
        defs.appendChild(sgrad)
        strokeAttr = f"url(#{sgradId})"
    elif strokeType == "none":
        strokeAttr = "none"
    filterAttr = buildFxFilterInto(defs, f"fx-{idx}", obj.blur, obj.effects)
    if obj.type == "rect":
        el = document.createElementNS("http://www.w3.org/2000/svg", "rect")
        el.setAttribute("x", obj.x)
        el.setAttribute("y", obj.y)
        el.setAttribute("width", obj.width)
        el.setAttribute("height", obj.height)
        el.setAttribute("rx", obj.rx or 0)
    elif obj.type == "circle":
        el = document.createElementNS("http://www.w3.org/2000/svg", "circle")
        el.setAttribute("cx", obj.cx)
        el.setAttribute("cy", obj.cy)
        el.setAttribute("r", obj.r)
    elif obj.type == "ellipse":
        el = document.createElementNS("http://www.w3.org/2000/svg", "ellipse")
        el.setAttribute("cx", obj.cx)
        el.setAttribute("cy", obj.cy)
        el.setAttribute("rx", obj.rx)
        el.setAttribute("ry", obj.ry)
    elif obj.type == "line":
        el = document.createElementNS("http://www.w3.org/2000/svg", "line")
        el.setAttribute("x1", obj.x1)
        el.setAttribute("y1", obj.y1)
        el.setAttribute("x2", obj.x2)
        el.setAttribute("y2", obj.y2)
    elif obj.type == "polygon":
        const pts = polyPoints(obj)
        if ((obj.variant or "poly") == "squircle") or ((obj.roundness or 0) > 0):
            el = document.createElementNS("http://www.w3.org/2000/svg", "path")
            el.setAttribute("d", polyPathFromPoints(pts) if ((obj.variant or "poly") == "squircle") else roundedPolyPath(pts, clampNum(obj.roundness or 0, 0, 1)))
        else:
            el = document.createElementNS("http://www.w3.org/2000/svg", "polygon")
            el.setAttribute("points", pts.map(lambda p: f"{p[0]},{p[1]}").join(" "))
    elif obj.type == "star":
        el = document.createElementNS("http://www.w3.org/2000/svg", "polygon")
        el.setAttribute("points", buildStarPoints(obj.cx, obj.cy, obj.points or 5, obj.r, obj.r / 2))
    elif obj.type == "image":
        el = document.createElementNS("http://www.w3.org/2000/svg", "image")
        el.setAttribute("x", obj.x)
        el.setAttribute("y", obj.y)
        el.setAttribute("width", obj.width)
        el.setAttribute("height", obj.height)
        el.setAttribute("href", obj.href or "")
        el.setAttribute("preserveAspectRatio", obj.aspect or "none")
    elif obj.type == "text":
        el = document.createElementNS("http://www.w3.org/2000/svg", "text")
        el.setAttribute("x", obj.x)
        el.setAttribute("y", obj.y)
        applyTextAttrs(el, obj)
        el.textContent = obj.text or "Inkpath"
        @arrow
        def _cbyi9x_51(e):
            e.stopPropagation()
            userInput = prompt("Edit Text Content:", obj.text)
            if userInput is not null:
                obj.text = userInput
                render()
        el.ondblclick = _cbyi9x_51
    elif obj.type == "path":
        el = document.createElementNS("http://www.w3.org/2000/svg", "path")
        el.setAttribute("d", buildPathData(displayNodesFor(obj)))
    if el:
        el.classList.add("shape-element")
        el.dataset.idx = idx
        el.setAttribute("fill", fillAttr)
        el.setAttribute("stroke", strokeAttr)
        el.setAttribute("stroke-width", obj.strokeWidth ?? 2)
        el.setAttribute("opacity", obj.opacity if (obj.opacity != undefined) else 1)
        if filterAttr:
            el.setAttribute("filter", filterAttr)
        if obj.rotation:
            el.setAttribute("transform", f"rotate({obj.rotation} {getCenter(obj).x} {getCenter(obj).y})")
        if window.inkpathExtras:
            window.inkpathExtras.apply(el, obj, String(idx))
        if selectedIndices.includes(idx):
            el.classList.add("shape-selected")
        @arrow
        def _cbyi9x_52(e):
            if e.button == 2:
                return
            if (((currentTool == "select") or (currentTool == "node")) or (currentTool == "eyedropper")) or (currentTool == "eraser"):
                e.stopPropagation()
                noteTap(idx, e)
                if (not e.shiftKey) and (not selectedIndices.includes(idx)):
                    selectedIndices = [idx]
                elif e.shiftKey:
                    if selectedIndices.includes(idx):
                        selectedIndices = selectedIndices.filter(lambda i: i != idx)
                    else:
                        selectedIndices.push(idx)
                if currentTool == "node":
                    convertSelectedToPath()
                playUISound("click")
                if currentTool == "eraser":
                    deleteSelectedObject()
                    return
                isMovingShape = currentTool == "select"
                currentDragPos = getMousePos(e)
                render()
        el.onmousedown = _cbyi9x_52
        drawLayer.appendChild(el)
def getCenter(obj):
    if not obj:
        return {"x": 0, "y": 0}
    if isRectLike(obj) or (obj.type == "text"):
        return {"x": obj.x + ((obj.width or 50) / 2), "y": obj.y + ((obj.height or 20) / 2)}
    if (((obj.type == "circle") or (obj.type == "ellipse")) or (obj.type == "polygon")) or (obj.type == "star"):
        return {"x": obj.cx, "y": obj.cy}
    if obj.type == "line":
        return {"x": (obj.x1 + obj.x2) / 2, "y": (obj.y1 + obj.y2) / 2}
    if (obj.type == "path") and (obj.nodes.length > 0):
        return {"x": obj.nodes[0].x, "y": obj.nodes[0].y}
    if ((obj.type == "boolean") or (obj.type == "clip")) or (obj.type == "mask"):
        const bb = shapeBBox(obj)
        return {"x": bb.x + (bb.w / 2), "y": bb.y + (bb.h / 2)}
    return {"x": 0, "y": 0}
# Bounding box + silhouette helpers (power boolean ops, clip/mask, node conversion)
def shapeBBox(obj):
    if not obj:
        return {"x": 0, "y": 0, "w": 10, "h": 10}
    if isRectLike(obj):
        return {"x": obj.x or 0, "y": obj.y or 0, "w": obj.width or 0, "h": obj.height or 0}
    if obj.type == "circle":
        const r = obj.r or 0
        return {"x": (obj.cx or 0) - r, "y": (obj.cy or 0) - r, "w": r * 2, "h": r * 2}
    if obj.type == "ellipse":
        const rx = obj.rx or 0
        const ry = obj.ry or 0
        return {"x": (obj.cx or 0) - rx, "y": (obj.cy or 0) - ry, "w": rx * 2, "h": ry * 2}
    if obj.type == "line":
        const pad = Math.max((obj.strokeWidth or 2) / 2, 1)
        return {"x": Math.min(obj.x1 or 0, obj.x2 or 0) - pad, "y": Math.min(obj.y1 or 0, obj.y2 or 0) - pad, "w": Math.abs((obj.x2 or 0) - (obj.x1 or 0)) + (pad * 2), "h": Math.abs((obj.y2 or 0) - (obj.y1 or 0)) + (pad * 2)}
    if (obj.type == "polygon") or (obj.type == "star"):
        const r = obj.r or 0
        return {"x": (obj.cx or 0) - r, "y": (obj.cy or 0) - r, "w": r * 2, "h": r * 2}
    if obj.type == "text":
        const fs = obj.fontSize or 28
        const t = String(obj.text or "Inkpath")
        const tw = Math.max(measureText(obj), 10)
        const ax = (tw / 2) if (obj.textAlign == "middle") else (tw if (obj.textAlign == "end") else 0)
        return {"x": (obj.x or 0) - ax, "y": (obj.y or 0) - fs, "w": tw, "h": fs * 1.2}
    if ((obj.type == "path") and Array.isArray(obj.nodes)) and (obj.nodes.length > 0):
        let x1 = Infinity
        let y1 = Infinity
        let x2 = -Infinity
        let y2 = -Infinity
        @arrow
        def _cbyi9x_53(n):
            @arrow
            def _cbyi9x_54(x):
                if isFinite(x):
                    x1 = Math.min(x1, x)
                    x2 = Math.max(x2, x)
            [n.x, n.cx1, n.cx2].forEach(_cbyi9x_54)
            @arrow
            def _cbyi9x_55(y):
                if isFinite(y):
                    y1 = Math.min(y1, y)
                    y2 = Math.max(y2, y)
            [n.y, n.cy1, n.cy2].forEach(_cbyi9x_55)
        obj.nodes.forEach(_cbyi9x_53)
        if not isFinite(x1):
            return {"x": 0, "y": 0, "w": 10, "h": 10}
        return {"x": x1, "y": y1, "w": Math.max(x2 - x1, 1), "h": Math.max(y2 - y1, 1)}
    if (obj.type == "boolean") and Array.isArray(obj.children):
        return unionBBox(obj.children.map(shapeBBox))
    if (obj.type == "clip") or (obj.type == "mask"):
        const boxes = []
        if obj.clip:
            boxes.push(shapeBBox(obj.clip))
        if obj.mask:
            boxes.push(shapeBBox(obj.mask))
        (obj.children or []).forEach(lambda c: boxes.push(shapeBBox(c)))
        return unionBBox(boxes)
    return {"x": 0, "y": 0, "w": 10, "h": 10}
def unionBBox(boxes):
    valid = boxes.filter(lambda b: (b and isFinite(b.x)) and isFinite(b.y))
    if valid.length == 0:
        return {"x": 0, "y": 0, "w": 10, "h": 10}
    x1 = Math.min(*valid.map(lambda b: b.x))
    y1 = Math.min(*valid.map(lambda b: b.y))
    x2 = Math.max(*valid.map(lambda b: b.x + (b.w or 0)))
    y2 = Math.max(*valid.map(lambda b: b.y + (b.h or 0)))
    return {"x": x1, "y": y1, "w": Math.max(x2 - x1, 1), "h": Math.max(y2 - y1, 1)}
def rectPathData(x, y, w, h, rx):
    x = x or 0
    y = y or 0
    w = Math.max(w or 0, 0.1)
    h = Math.max(h or 0, 0.1)
    rx = clampNum(rx or 0, 0, Math.min(w, h) / 2)
    if rx <= 0:
        return f"M {x} {y} H {x + w} V {y + h} H {x} Z"
    return f"M {x + rx} {y} H {(x + w) - rx} A {rx} {rx} 0 0 1 {x + w} {y + rx} V {(y + h) - rx} A {rx} {rx} 0 0 1 {(x + w) - rx} {y + h} H {x + rx} A {rx} {rx} 0 0 1 {x} {(y + h) - rx} V {y + rx} A {rx} {rx} 0 0 1 {x + rx} {y} Z"
def ellipsePathData(cx, cy, rx, ry):
    k = 0.5522847498
    kx = k * rx
    ky = k * ry
    return f"M {cx + rx} {cy} C {cx + rx} {cy + ky}, {cx + kx} {cy + ry}, {cx} {cy + ry} C {cx - kx} {cy + ry}, {cx - rx} {cy + ky}, {cx - rx} {cy} C {cx - rx} {cy - ky}, {cx - kx} {cy - ry}, {cx} {cy - ry} C {cx + kx} {cy - ry}, {cx + rx} {cy - ky}, {cx + rx} {cy} Z"
# Closed silhouette path for clip/mask/boolean use (any shape type)
def silhouettePathData(obj):
    if not obj:
        return rectPathData(0, 0, 10, 10, 0)
    if ((obj.type == "path") and Array.isArray(obj.nodes)) and (obj.nodes.length > 0):
        return buildPathData(displayNodesFor(obj)) + " Z"
    if obj.type == "rect":
        return rectPathData(obj.x, obj.y, obj.width, obj.height, obj.rx)
    if obj.type == "circle":
        const r = Math.max(obj.r or 0, 0.1)
        return ellipsePathData(obj.cx or 0, obj.cy or 0, r, r)
    if obj.type == "ellipse":
        return ellipsePathData(obj.cx or 0, obj.cy or 0, Math.max(obj.rx or 0, 0.1), Math.max(obj.ry or 0, 0.1))
    if (obj.type == "polygon") or (obj.type == "star"):
        const pts = polyPoints({**obj, "r": Math.max(obj.r or 0, 0.1)}) if (obj.type == "polygon") else buildStarPoints(obj.cx or 0, obj.cy or 0, obj.points or 5, Math.max(obj.r or 0, 0.1), Math.max(obj.r or 0, 0.1) / 2).split(" ").map(lambda p: p.split(",").map(Number))
        return ("M " + pts.map(lambda p: f"{p[0]} {p[1]}").join(" L ")) + " Z"
    bb = shapeBBox(obj)
    return rectPathData(bb.x, bb.y, bb.w, bb.h, 0)
def polyPoints(obj):
    cx = obj.cx or 0
    cy = obj.cy or 0
    r = Math.max(obj.r or 0, 0.1)
    if (obj.variant or "poly") == "squircle":
        return squirclePoints(cx, cy, r, 4, 64)
    spikes = obj.sides or 5
    ratio = 0.5 if (obj.ratio == undefined) else obj.ratio
    inner = r * ratio
    rot = (Math.PI / 2) * 3
    step = Math.PI / spikes
    pts = []
    cfor let i = 0; i < spikes; i += 1:
        pts.push([cx + (Math.cos(rot) * r), cy + (Math.sin(rot) * r)])
        rot += step
        pts.push([cx + (Math.cos(rot) * inner), cy + (Math.sin(rot) * inner)])
        rot += step
    return pts
def squirclePoints(cx, cy, r, n, count):
    n = Math.max(n or 4, 2)
    count = count or 64
    e = 2 / n
    pts = []
    cfor let i = 0; i < count; i += 1:
        const t = ((i / count) * Math.PI) * 2
        const c = Math.cos(t)
        const s = Math.sin(t)
        pts.push([cx + ((r * Math.sign(c)) * Math.pow(Math.abs(c), e)), cy + ((r * Math.sign(s)) * Math.pow(Math.abs(s), e))])
    return pts
def polyPathFromPoints(pts):
    if (not pts) or (pts.length == 0):
        return ""
    return ("M " + pts.map(lambda p: f"{p[0]} {p[1]}").join(" L ")) + " Z"
def roundedPolyPath(pts, roundness):
    n = pts.length
    if n < 3:
        return polyPathFromPoints(pts)
    dist = lambda a, b: Math.hypot(a[0] - b[0], a[1] - b[1])
    lerp = lambda a, b, t: [a[0] + ((b[0] - a[0]) * t), a[1] + ((b[1] - a[1]) * t)]
    f = lambda v: Math.round(v * 100) / 100
    d = ""
    cfor let i = 0; i < n; i += 1:
        const p = pts[i]
        const prev = pts[((i - 1) + n) % n]
        const next = pts[(i + 1) % n]
        const t = (roundness * Math.min(dist(p, prev), dist(p, next))) / 2
        const a = lerp(p, prev, (t / dist(p, prev)) if (dist(p, prev) > 0) else 0)
        const b = lerp(p, next, (t / dist(p, next)) if (dist(p, next) > 0) else 0)
        d += f"M {f(a[0])} {f(a[1])} " if (i == 0) else f"L {f(a[0])} {f(a[1])} "
        d += f"Q {f(p[0])} {f(p[1])} {f(b[0])} {f(b[1])} "
    return d + "Z"
def buildStarPoints(cx, cy, spikes, outerRadius, innerRadius):
    rot = (Math.PI / 2) * 3
    step = Math.PI / spikes
    pts = []
    cfor let i = 0; i < spikes; i += 1:
        pts.push(f"{cx + (Math.cos(rot) * outerRadius)},{cy + (Math.sin(rot) * outerRadius)}")
        rot += step
        pts.push(f"{cx + (Math.cos(rot) * innerRadius)},{cy + (Math.sin(rot) * innerRadius)}")
        rot += step
    return pts.join(" ")
def buildPathData(nodes):
    if (not nodes) or (nodes.length == 0):
        return ""
    d = f"M {nodes[0].x} {nodes[0].y}"
    cfor let i = 1; i < nodes.length; i += 1:
        d += f" C {nodes[i - 1].cx2} {nodes[i - 1].cy2}, {nodes[i].cx1} {nodes[i].cy1}, {nodes[i].x} {nodes[i].y}"
    return d
# ---- Bezier pen modes ----
# pathMode lives on path objects ('bezier' default). spiro/bspline store raw
# anchors in nodes (controls ignored) and are resampled to cubics for display.
def activeCurveMode():
    if currentTool == "bezier":
        return bezierMode
    if selectedIndices.length > 0:
        const o = objects[selectedIndices[0]]
        if o and (o.type == "path"):
            return o.pathMode or "bezier"
    return "bezier"
def switchBezierMode(mode):
    if not ["bezier", "spiro", "bspline", "straight", "paraxial"].includes(mode):
        return
    bezierMode = mode
    playUISound("click")
    render()
# Polygon tool settings (creation-time; new shapes pick these up).
def setPolySides(v):
    polySides = clampNum(Math.round(parseFloat(v) or 5), 3, 24)
    el = document.getElementById("tool-poly-sides")
    if el:
        el.value = polySides
    paintPolyPreview()
def setPolyRatio(v):
    polyRatio = clampNum((parseFloat(v) or 50) / 100, 0.2, 1)
    paintPolyPreview()
def setPolyRound(v):
    polyRound = clampNum((parseFloat(v) or 0) / 100, 0, 1)
    paintPolyPreview()
def setPolyVariant(v):
    if v != "squircle":
        v = "poly"
    polyVariant = v
    playUISound("click")
    syncToolbarSettings()
    paintPolyPreview()
def syncToolbarSettings():
    showBez = currentTool == "bezier"
    showPoly = currentTool == "polygon"
    bar = document.getElementById("tool-settings-bar")
    if bar:
        bar.style.display = "flex" if (showBez or showPoly) else "none"
    bez = document.getElementById("bezier-mode-seg")
    if bez:
        bez.style.display = "grid" if showBez else "none"
    @arrow
    def _cbyi9x_56(m):
        b = document.getElementById(f"bezmode-{m}")
        if b:
            b.classList.toggle("active", bezierMode == m)
    ["bezier", "spiro", "bspline", "straight", "paraxial"].forEach(_cbyi9x_56)
    poly = document.getElementById("poly-settings")
    if poly:
        poly.style.display = "flex" if (currentTool == "polygon") else "none"
    pv = document.getElementById("polyvar-poly")
    sv = document.getElementById("polyvar-squircle")
    if pv:
        pv.classList.toggle("active", polyVariant != "squircle")
    if sv:
        sv.classList.toggle("active", polyVariant == "squircle")
    roundRow = document.getElementById("lbl-poly-round")
    if roundRow:
        roundRow.style.display = "none" if (polyVariant == "squircle") else "flex"
    if poly and (poly.style.display != "none"):
        paintPolyPreview()
def catmullRom2bezier(pts):
    n = pts.length
    if n == 0:
        return []
    if n == 1:
        const p = pts[0]
        return [{"x": p.x, "y": p.y, "cx1": p.x, "cy1": p.y, "cx2": p.x, "cy2": p.y}]
    P = lambda i: pts[Math.max(0, Math.min(n - 1, i))]
    out = []
    cfor let i = 0; i < n; i += 1:
        const p = P(i)
        const pm = P(i - 1)
        const pp = P(i + 1)
        out.push({"x": p.x, "y": p.y, "cx1": p.x - ((pp.x - pm.x) / 6), "cy1": p.y - ((pp.y - pm.y) / 6), "cx2": p.x + ((pp.x - pm.x) / 6), "cy2": p.y + ((pp.y - pm.y) / 6)})
    out[0].cx1 = pts[0].x
    out[0].cy1 = pts[0].y
    out[n - 1].cx2 = pts[n - 1].x
    out[n - 1].cy2 = pts[n - 1].y
    return out
def bsplineToBezier(pts):
    n = pts.length
    if n == 0:
        return []
    if n <= 2:
        return pts.map(lambda p: {"x": p.x, "y": p.y, "cx1": p.x, "cy1": p.y, "cx2": p.x, "cy2": p.y})
    ext = [pts[0], *pts, pts[n - 1]]
    spans = []
    cfor let j = 0; j < (ext.length - 3); j += 1:
        const A = ext[j]
        const B = ext[j + 1]
        const C = ext[j + 2]
        const D = ext[j + 3]
        spans.push({"b1": {"x": ((4 * B.x) + (2 * C.x)) / 6, "y": ((4 * B.y) + (2 * C.y)) / 6}, "b2": {"x": ((2 * B.x) + (4 * C.x)) / 6, "y": ((2 * B.y) + (4 * C.y)) / 6}, "b3": {"x": ((B.x + (4 * C.x)) + D.x) / 6, "y": ((B.y + (4 * C.y)) + D.y) / 6}})
    out = [{"x": pts[0].x, "y": pts[0].y, "cx1": pts[0].x, "cy1": pts[0].y, "cx2": spans[0].b1.x, "cy2": spans[0].b1.y}]
    cfor let j = 0; j < spans.length; j += 1:
        const s = spans[j]
        const next = spans[j + 1]
        out.push({"x": s.b3.x, "y": s.b3.y, "cx1": s.b2.x, "cy1": s.b2.y, "cx2": next.b1.x if next else s.b3.x, "cy2": next.b1.y if next else s.b3.y})
    out[out.length - 1].x = pts[n - 1].x
    out[out.length - 1].y = pts[n - 1].y
    return out
# Cubic nodes actually drawn for a path object (resamples spiro/bspline).
def displayNodesFor(pathObj):
    nodes = (pathObj and pathObj.nodes) or []
    mode = (pathObj and pathObj.pathMode) or "bezier"
    if mode == "spiro":
        return catmullRom2bezier(nodes)
    if mode == "bspline":
        return bsplineToBezier(nodes)
    return nodes
def createCircle(cx, cy, r, className, onMouseDown):
    c = document.createElementNS("http://www.w3.org/2000/svg", "circle")
    c.setAttribute("cx", cx)
    c.setAttribute("cy", cy)
    c.setAttribute("r", r)
    c.className.baseVal = className
    c.onmousedown = onMouseDown
    uiLayer.appendChild(c)
    return c
def createLine(x1, y1, x2, y2, className):
    l = document.createElementNS("http://www.w3.org/2000/svg", "line")
    l.setAttribute("x1", x1)
    l.setAttribute("y1", y1)
    l.setAttribute("x2", x2)
    l.setAttribute("y2", y2)
    l.className.baseVal = className
    uiLayer.appendChild(l)
# MIXED Property Collision Resolution
# ---------- Font settings for text ----------
FONT_GROUPS = [["Bundled with Radii Office", ["JetBrains Mono", "Roboto", "Space Grotesk", "Comic Neue", "Fairfax HD", "Iosevka", "Unifont", "OpenDyslexic"]], ["On most computers", ["Arial", "Helvetica", "Verdana", "Trebuchet MS", "Tahoma", "Georgia", "Times New Roman", "Palatino", "Garamond", "Courier New", "Impact", "Brush Script MT"]], ["Generic", ["sans-serif", "serif", "monospace", "cursive", "system-ui"]]]
FONT_NAMES = FONT_GROUPS.reduce(lambda a, g: a.concat(g[1]), [])
MONO_FONTS = new Set(["JetBrains Mono", "Fairfax HD", "Iosevka", "Unifont", "Courier New", "monospace"])
SERIF_FONTS = new Set(["Georgia", "Times New Roman", "Palatino", "Garamond", "serif"])
WEIGHTS = [["100", "Thin"], ["200", "Extra light"], ["300", "Light"], ["normal", "Regular"], ["500", "Medium"], ["600", "Semi-bold"], ["bold", "Bold"], ["800", "Extra bold"], ["900", "Black"]]
def primaryFamily(name):
    return String(name or "JetBrains Mono").split(",")[0].replace(regex("['\"]", "g"), "").trim() or "JetBrains Mono"
def fontStack(name):
    n = String(name or "JetBrains Mono").trim()
    if n.indexOf(",") != (-1):
        return n
    if regex("^(sans-serif|serif|monospace|cursive|fantasy|system-ui)$", "i").test(n):
        return n
    fb = "monospace" if MONO_FONTS.has(n) else ("serif" if SERIF_FONTS.has(n) else "sans-serif")
    return (("'" + n.replace(regex("['\"\\\\]", "g"), "")) + "', ") + fb
def applyTextAttrs(el, obj):
    el.setAttribute("font-size", obj.fontSize or 28)
    el.setAttribute("font-family", fontStack(obj.fontFamily))
    el.setAttribute("font-weight", obj.fontWeight or "normal")
    if obj.fontStyle == "italic":
        el.setAttribute("font-style", "italic")
    else:
        el.removeAttribute("font-style")
    deco = ["underline" if obj.underline else "", "line-through" if obj.strike else ""].filter(Boolean).join(" ")
    if deco:
        el.setAttribute("text-decoration", deco)
    else:
        el.removeAttribute("text-decoration")
    if obj.letterSpacing:
        el.setAttribute("letter-spacing", obj.letterSpacing)
    else:
        el.removeAttribute("letter-spacing")
    el.setAttribute("text-anchor", obj.textAlign or "start")
measureCtx = None
def measureText(obj):
    fs = obj.fontSize or 28
    t = String(obj.text or "Inkpath")
    try:
        measureCtx = measureCtx or document.createElement("canvas").getContext("2d")
        measureCtx.font = ((((("italic " if (obj.fontStyle == "italic") else "") + (obj.fontWeight or "normal")) + " ") + fs) + "px ") + fontStack(obj.fontFamily)
        return measureCtx.measureText(t).width + ((obj.letterSpacing or 0) * t.length)
    except Exception as e:
        return (t.length * fs) * 0.6
TEXT_DEFAULTS_KEY = "inkpath_text_defaults"
def loadTextDefaults():
    try:
        return JSON.parse(localStorage.getItem(TEXT_DEFAULTS_KEY) or "{}") or {}
    except Exception as e:
        return {}
def rememberTextDefault(prop, value):
    if ["fontFamily", "fontWeight", "fontStyle", "textAlign", "letterSpacing", "underline", "strike"].indexOf(prop) == (-1):
        return
    try:
        const d = loadTextDefaults()
        if ((value == undefined) or (value == False)) or (value == ""):
            del d[prop]
        else:
            d[prop] = value
        localStorage.setItem(TEXT_DEFAULTS_KEY, JSON.stringify(d))
    except Exception as e:
        pass
def textTargets():
    return selectedIndices.filter(lambda i: objects[i] and (objects[i].type == "text"))
def setTextProp(prop, value):
    targets = textTargets()
    if not targets.length:
        return
    pushHistory(True)
    @arrow
    def _cbyi9x_57(i):
        if ((value == undefined) or (value == False)) or (value == ""):
            del objects[i][prop]
        else:
            objects[i][prop] = value
    targets.forEach(_cbyi9x_57)
    rememberTextDefault(prop, value)
    render()
fontCustomOpen = False
def setFontFamily(value):
    custom = document.getElementById("insp-font-custom")
    if value == "__custom":
        fontCustomOpen = True
        if custom:
            custom.hidden = False
            custom.focus()
        return
    fontCustomOpen = False
    if custom:
        custom.hidden = True
    setTextProp("fontFamily", value)
def toggleTextFlag(kind):
    targets = textTargets()
    if not targets.length:
        return
    key = "fontStyle" if (kind == "italic") else kind
    on = targets.every(lambda i: (objects[i].fontStyle == "italic") if (kind == "italic") else (not (not objects[i][kind])))
    setTextProp(key, ("normal" if on else "italic") if (kind == "italic") else (not on))
def buildFontControls():
    sel = document.getElementById("insp-font-family")
    if sel and (not sel.options.length):
        @arrow
        def _cbyi9x_58(g):
            og = document.createElement("optgroup")
            og.label = g[0]
            @arrow
            def _cbyi9x_59(n):
                o = document.createElement("option")
                o.value = n
                o.textContent = n
                o.style.fontFamily = fontStack(n)
                og.appendChild(o)
            g[1].forEach(_cbyi9x_59)
            sel.appendChild(og)
        FONT_GROUPS.forEach(_cbyi9x_58)
        const oc = document.createElement("option")
        oc.value = "__custom"
        oc.textContent = "Other (type a name)..."
        sel.appendChild(oc)
    w = document.getElementById("insp-font-weight")
    if w and (not w.options.length):
        @arrow
        def _cbyi9x_60(p):
            o = document.createElement("option")
            o.value = p[0]
            o.textContent = p[1]
            w.appendChild(o)
        WEIGHTS.forEach(_cbyi9x_60)
def syncFontControls():
    buildFontControls()
    sel = document.getElementById("insp-font-family")
    custom = document.getElementById("insp-font-custom")
    fam = getMixedProperty("fontFamily")
    if (sel and fontCustomOpen) and (document.activeElement != custom):
        sel.value = "__custom"
        if custom:
            custom.hidden = False
    elif (sel and (document.activeElement != sel)) and (document.activeElement != custom):
        if fam == "MIXED":
            sel.selectedIndex = -1
            if custom:
                custom.hidden = True
        else:
            const name = primaryFamily(fam)
            const known = (FONT_NAMES.indexOf(name) != (-1)) and (String(fam or "").indexOf(",") == (-1))
            const knownLoose = (FONT_NAMES.indexOf(name) != (-1)) and ((not fam) or (String(fam).split(",").length <= 2))
            if known or knownLoose:
                sel.value = name
                if custom:
                    custom.hidden = True
            else:
                sel.value = "__custom"
                if custom:
                    custom.hidden = False
                    custom.value = fam or ""
    w = document.getElementById("insp-font-weight")
    wt = getMixedProperty("fontWeight")
    if w and (document.activeElement != w):
        if wt == "MIXED":
            w.selectedIndex = -1
        else:
            const v = "normal" if ((((wt == undefined) or (wt == "")) or (wt == "normal")) or (wt == "400")) else ("bold" if (wt == "700") else String(wt))
            w.value = v
            if w.value != v:
                w.selectedIndex = -1
    targets = textTargets()
    @arrow
    def _cbyi9x_61(id, on):
        b = document.getElementById(id)
        if b:
            b.classList.toggle("on", not (not on))
    flag = _cbyi9x_61
    flag("fs-italic", targets.length and targets.every(lambda i: objects[i].fontStyle == "italic"))
    flag("fs-underline", targets.length and targets.every(lambda i: objects[i].underline))
    flag("fs-strike", targets.length and targets.every(lambda i: objects[i].strike))
    al = getMixedProperty("textAlign")
    ["start", "middle", "end"].forEach(lambda a: flag("fa-" + a, (al == a) or ((a == "start") and ((al == undefined) or (al == "")))))
    ls = document.getElementById("insp-letter-spacing")
    lsv = getMixedProperty("letterSpacing")
    if ls and (document.activeElement != ls):
        ls.value = ("" if (lsv == "MIXED") else 0) if ((lsv == "MIXED") or (lsv == undefined)) else lsv
        ls.placeholder = "MIXED" if (lsv == "MIXED") else ""
    pv = document.getElementById("font-preview")
    if pv and targets.length:
        const o = objects[targets[0]]
        pv.style.fontFamily = fontStack(o.fontFamily)
        pv.style.fontWeight = o.fontWeight or "normal"
        pv.style.fontStyle = "italic" if (o.fontStyle == "italic") else "normal"
        pv.style.textDecoration = ["underline" if o.underline else "", "line-through" if o.strike else ""].filter(Boolean).join(" ") or "none"
        pv.style.letterSpacing = (o.letterSpacing or 0) + "px"
        pv.style.textAlign = "center" if (o.textAlign == "middle") else ("right" if (o.textAlign == "end") else "left")
def getMixedProperty(propName):
    if selectedIndices.length == 0:
        return ""
    firstVal = objects[selectedIndices[0]][propName]
    isMixed = selectedIndices.some(lambda idx: objects[idx][propName] != firstVal)
    return "MIXED" if isMixed else firstVal
# Stroke HSVA color helpers
def clampNum(v, lo, hi):
    return Math.max(lo, Math.min(hi, v))
def hsvToRgb(h, s, v):
    h = ((h % 360) + 360) % 360
    s = clampNum(s, 0, 1)
    v = clampNum(v, 0, 1)
    c = v * s
    x = c * (1 - Math.abs(((h / 60) % 2) - 1))
    m = v - c
    rp = 0
    gp = 0
    bp = 0
    if h < 60:
        rp = c
        gp = x
    elif h < 120:
        rp = x
        gp = c
    elif h < 180:
        gp = c
        bp = x
    elif h < 240:
        gp = x
        bp = c
    elif h < 300:
        rp = x
        bp = c
    else:
        rp = c
        bp = x
    return {"r": Math.round((rp + m) * 255), "g": Math.round((gp + m) * 255), "b": Math.round((bp + m) * 255)}
def rgbToHsv(r, g, b):
    r /= 255
    g /= 255
    b /= 255
    mx = Math.max(r, g, b)
    mn = Math.min(r, g, b)
    d = mx - mn
    h = 0
    if d != 0:
        if mx == r:
            h = 60 * (((g - b) / d) % 6)
        elif mx == g:
            h = 60 * (((b - r) / d) + 2)
        else:
            h = 60 * (((r - g) / d) + 4)
    if h < 0:
        h += 360
    return {"h": h, "s": 0 if (mx == 0) else (d / mx), "v": mx}
def rgbToHex(r, g, b):
    return "#" + [r, g, b].map(lambda v: clampNum(Math.round(v), 0, 255).toString(16).padStart(2, "0")).join("")
def rgbaToHex8(r, g, b, a=1):
    aa = clampNum(Math.round(clampNum(a, 0, 1) * 255), 0, 255).toString(16).padStart(2, "0")
    return rgbToHex(r, g, b) + aa
def stopStyle(colorStr, fallback):
    js(r"""const { r, g, b, a } = parseColorToRgba(colorStr || fallback);""")
    declare r, g, b, a
    return {"color": rgbToHex(r, g, b), "opacity": Math.round(clampNum(a ?? 1, 0, 1) * 100) / 100}
def toHex8String(str, fallback):
    if (typeof(str)) != "string":
        return None
    s = str.trim()
    if s == "":
        return None
    if s == "MIXED":
        return None
    if (not s.startsWith("#")) and (not regex("^rgba?\\(", "i").test(s)):
        s = "#" + s
    js(r"""const { r, g, b, a } = parseColorToRgba(s);""")
    declare r, g, b, a
    if regex("^#", "").test(s) and (not regex("^#([0-9a-fA-F]{3}|[0-9a-fA-F]{6}|[0-9a-fA-F]{8})$", "").test(s)):
        if not regex("^rgba?\\(", "i").test(s):
            return None
    if ((not isFinite(r)) or (not isFinite(g))) or (not isFinite(b)):
        return None
    return rgbaToHex8(r, g, b, a ?? 1)
def parseColorToRgba(str):
    if (typeof(str)) != "string":
        return {"r": 255, "g": 255, "b": 255, "a": 1}
    str = str.trim()
    let m
    js(r"""if ((m = str.match(/^#([0-9a-fA-F]{3})$/))) {
        return { r: parseInt(m[1][0] + m[1][0], 16), g: parseInt(m[1][1] + m[1][1], 16), b: parseInt(m[1][2] + m[1][2], 16), a: 1 };
    }""")
    js(r"""if ((m = str.match(/^#([0-9a-fA-F]{6})$/))) {
        return { r: parseInt(m[1].slice(0, 2), 16), g: parseInt(m[1].slice(2, 4), 16), b: parseInt(m[1].slice(4, 6), 16), a: 1 };
    }""")
    js(r"""if ((m = str.match(/^#([0-9a-fA-F]{8})$/))) {
        return { r: parseInt(m[1].slice(0, 2), 16), g: parseInt(m[1].slice(2, 4), 16), b: parseInt(m[1].slice(4, 6), 16), a: parseInt(m[1].slice(6, 8), 16) / 255 };
    }""")
    js(r"""if ((m = str.match(/^rgba?\(\s*([^)]+)\)$/i))) {
        const parts = m[1].split(',').map(s => s.trim());
        if (parts.length >= 3) {
            return { r: parseFloat(parts[0]) || 0, g: parseFloat(parts[1]) || 0, b: parseFloat(parts[2]) || 0, a: parts.length >= 4 ? (parseFloat(parts[3]) ?? 1) : 1 };
        }
    }""")
    return {"r": 255, "g": 255, "b": 255, "a": 1}
# Gradient multi-stop system (backward compatible with 2-stop fill/fill2)
# NOTE: normalizes in place to preserve stop object identity (drag/selection rely on it)
def normalizeStops(stops, fallback1, fallback2):
    d1 = toHex8String(fallback1, "#ffffffff") or "#ffffffff"
    d2 = toHex8String(fallback2, "#38bdf8ff") or "#38bdf8ff"
    if (not Array.isArray(stops)) or (stops.length < 2):
        return [{"o": 0, "c": d1}, {"o": 1, "c": d2}]
    cfor let i = stops.length - 1; i >= 0; i -= 1:
        const s = stops[i]
        if ((not s) or (not isFinite(s.o))) or ((typeof(s.c)) != "string"):
            stops.splice(i, 1)
            continue
        s.o = clampNum(parseFloat(s.o) or 0, 0, 1)
        s.c = toHex8String(s.c, d1) or d1
    if stops.length < 2:
        return [{"o": 0, "c": d1}, {"o": 1, "c": d2}]
    stops.sort(lambda a, b: a.o - b.o)
    return stops
def getFillStops(obj):
    stops = normalizeStops(obj.fillStops, obj.fill or activePrimaryColor, obj.fill2 or activeSecondaryColor)
    obj.fillStops = stops
    return stops
def getStrokeStops(obj):
    stops = normalizeStops(obj.strokeStops, obj.stroke or "#ffffffff", obj.stroke2 or "#38bdf8ff")
    obj.strokeStops = stops
    return stops
def mirrorFillStops(obj):
    stops = getFillStops(obj)
    obj.fill = stops[0].c
    obj.fill2 = stops[stops.length - 1].c
def mirrorStrokeStops(obj):
    stops = getStrokeStops(obj)
    obj.stroke = stops[0].c
    obj.stroke2 = stops[stops.length - 1].c
# Paint target: clip groups expose their bottom content shape (children[0])
# for editing — that is the shape actually seen through the clip window.
def paintTarget(obj):
    if obj and (obj.type == "clip"):
        if obj.children and obj.children[0]:
            return obj.children[0]
        return obj
    return obj
def selectedFillStopIdx(objIdx):
    obj = paintTarget(objects[objIdx])
    if not obj:
        return 0
    stops = getFillStops(obj)
    si = fillStopSel[objIdx]
    if not isFinite(si):
        return 0
    return clampNum(Math.round(si), 0, stops.length - 1)
def selectedStrokeStopIdx(objIdx):
    obj = paintTarget(objects[objIdx])
    if not obj:
        return 0
    stops = getStrokeStops(obj)
    si = strokeStopSel[objIdx]
    if not isFinite(si):
        return 0
    return clampNum(Math.round(si), 0, stops.length - 1)
def stopsKey(stops):
    return stops.map(lambda s: f"{Math.round(s.o * 1000)}:{s.c}").join("|")
def sampleGradientAt(stops, t):
    sorted = [*stops].sort(lambda a, b: a.o - b.o)
    t = clampNum(t, 0, 1)
    if t <= sorted[0].o:
        return sorted[0].c
    if t >= sorted[sorted.length - 1].o:
        return sorted[sorted.length - 1].c
    cfor let i = 1; i < sorted.length; i += 1:
        if t <= sorted[i].o:
            const a0 = sorted[i - 1]
            const a1 = sorted[i]
            const span = (a1.o - a0.o) or 1
            const k = (t - a0.o) / span
            const c0 = parseColorToRgba(a0.c)
            const c1 = parseColorToRgba(a1.c)
            return rgbaToHex8(c0.r + ((c1.r - c0.r) * k), c0.g + ((c1.g - c0.g) * k), c0.b + ((c1.b - c0.b) * k), (c0.a ?? 1) + (((c1.a ?? 1) - (c0.a ?? 1)) * k))
    return sorted[sorted.length - 1].c
def applyColorToProp(prop, hex8):
    @arrow
    def _cbyi9x_62(idx):
        o = paintTarget(objects[idx])
        if not o:
            return
        if (prop == "fill") and ((o.fillType == "linear") or (o.fillType == "radial")):
            const stops = getFillStops(o)
            stops[selectedFillStopIdx(idx)].c = hex8
            mirrorFillStops(o)
        elif (prop == "fill2") and ((o.fillType == "linear") or (o.fillType == "radial")):
            const stops = getFillStops(o)
            stops[stops.length - 1].c = hex8
            mirrorFillStops(o)
        elif (prop == "stroke") and ((o.strokeType == "linear") or (o.strokeType == "radial")):
            const stops = getStrokeStops(o)
            stops[selectedStrokeStopIdx(idx)].c = hex8
            mirrorStrokeStops(o)
        elif (prop == "stroke2") and ((o.strokeType == "linear") or (o.strokeType == "radial")):
            const stops = getStrokeStops(o)
            stops[stops.length - 1].c = hex8
            mirrorStrokeStops(o)
        elif regex("^pattern", "").test(prop) and window.inkpathExtras:
            window.inkpathExtras.deep(o, prop, hex8)
        else:
            o[prop] = hex8
    selectedIndices.forEach(_cbyi9x_62)
    if prop == "fill":
        activePrimaryColor = hex8
    if prop == "fill2":
        activeSecondaryColor = hex8
def paintStopTrack(trackEl, stops, kind, selIdx):
    if not trackEl:
        return
    # NOTE: the inspector track always previews left-to-right (never rotated
    # to the gradient angle) so stops stay visually connected while editing.
    trackEl.style.background = ("linear-gradient(to right, " + String(stops.map(lambda s: f"{s.c} {Math.round(s.o * 100)}%").join(", ")) + ")")
    trackEl.innerHTML = ""
    @arrow
    def _cbyi9x_63(s, i):
        m = document.createElement("button")
        m.className = "stop-marker" + (" selected" if (i == selIdx) else "")
        m.style.left = (s.o * 100) + "%"
        m.style.background = s.c
        m.setAttribute("data-tooltip", f"Stop {i + 1} ({Math.round(s.o * 100)}%)")
        m.setAttribute("aria-label", f"Gradient stop {i + 1}")
        # NOTE: indices are resolved live from the DOM (not closures), so
        # events arriving after a re-render can never select the wrong stop.
        m.addEventListener("pointerdown", lambda e: startStopDrag(kind, liveMarkerIndex(e), e))
        @arrow
        def _cbyi9x_64(e):
            e.stopPropagation()
            selectStop(kind, liveMarkerIndex(e))
        m.addEventListener("click", _cbyi9x_64)
        m.addEventListener("focus", lambda: selectStopLight(kind, liveMarkerIndex({"currentTarget": m, "target": m})))
        @arrow
        def _cbyi9x_65(e):
            e.stopPropagation()
            deleteStop(kind, liveMarkerIndex(e))
        m.addEventListener("dblclick", _cbyi9x_65)
        trackEl.appendChild(m)
    stops.forEach(_cbyi9x_63)
# Live marker index: immune to stale closures after track re-renders.
# Returns -1 when the marker is no longer attached (caller must ignore).
def liveMarkerIndex(e):
    m = (e and e.currentTarget) or (e and e.target)
    if ((not m) or (not m.parentNode)) or (not m.parentNode.children):
        return -1
    return Array.prototype.indexOf.call(m.parentNode.children, m)
def renderStopTracks():
    fillGroup = document.getElementById("grp-fill-stops")
    strokeGroup = document.getElementById("grp-stroke-stops")
    fillTrack = document.getElementById("fill-stop-track")
    strokeTrack = document.getElementById("stroke-stop-track")
    if selectedIndices.length == 0:
        if fillGroup:
            fillGroup.style.display = "none"
        if strokeGroup:
            strokeGroup.style.display = "none"
        return
    objIdx = selectedIndices[0]
    obj = paintTarget(objects[objIdx])
    isFillGrad = obj and ((obj.fillType == "linear") or (obj.fillType == "radial"))
    isStrokeGrad = obj and (((obj.strokeType or "color") == "linear") or ((obj.strokeType or "color") == "radial"))
    if fillGroup:
        fillGroup.style.display = "flex" if isFillGrad else "none"
    if strokeGroup:
        strokeGroup.style.display = "flex" if isStrokeGrad else "none"
    if isFillGrad:
        const stops = getFillStops(obj)
        paintStopTrack(fillTrack, stops, "fill", selectedFillStopIdx(objIdx))
    if isStrokeGrad:
        const stops = getStrokeStops(obj)
        paintStopTrack(strokeTrack, stops, "stroke", selectedStrokeStopIdx(objIdx))
def selectStop(kind, i):
    if (not isFinite(i)) or (i < 0):
        return
    if selectedIndices.length == 0:
        return
    objIdx = selectedIndices[0]
    obj = paintTarget(objects[objIdx])
    if not obj:
        return
    if kind == "fill":
        fillStopSel[objIdx] = clampNum(i, 0, getFillStops(obj).length - 1)
    else:
        strokeStopSel[objIdx] = clampNum(i, 0, getStrokeStops(obj).length - 1)
    playUISound("click")
    render()
# Lightweight stop selection (no full render, preserves focus for keyboard users)
def selectStopLight(kind, i):
    if (not isFinite(i)) or (i < 0):
        return
    if selectedIndices.length == 0:
        return
    objIdx = selectedIndices[0]
    obj = paintTarget(objects[objIdx])
    if not obj:
        return
    if kind == "fill":
        fillStopSel[objIdx] = clampNum(i, 0, getFillStops(obj).length - 1)
    else:
        strokeStopSel[objIdx] = clampNum(i, 0, getStrokeStops(obj).length - 1)
    track = document.getElementById("fill-stop-track" if (kind == "fill") else "stroke-stop-track")
    if track:
        Array.from(track.children).forEach(lambda m, mi: m.classList.toggle("selected", mi == i))
    loadStopIntoSliders(kind)
def addStopAt(kind, t):
    if selectedIndices.length == 0:
        return
    objIdx = selectedIndices[0]
    obj = paintTarget(objects[objIdx])
    if not obj:
        return
    t = Math.round(clampNum(t, 0, 1) * 1000) / 1000
    pushHistory(True)
    if kind == "fill":
        const stops = getFillStops(obj)
        const c = sampleGradientAt(stops, t)
        stops.push({"o": t, "c": c})
        stops.sort(lambda a, b: a.o - b.o)
        fillStopSel[objIdx] = stops.findIndex(lambda s: (s.o == t) and (s.c == c))
        mirrorFillStops(obj)
    else:
        const stops = getStrokeStops(obj)
        const c = sampleGradientAt(stops, t)
        stops.push({"o": t, "c": c})
        stops.sort(lambda a, b: a.o - b.o)
        strokeStopSel[objIdx] = stops.findIndex(lambda s: (s.o == t) and (s.c == c))
        mirrorStrokeStops(obj)
    playUISound("snap")
    render()
def fillTrackClick(evt):
    if Date.now() < suppressTrackClickUntil:
        return
    if evt.target != evt.currentTarget:
        return
    track = evt.currentTarget
    rect = track.getBoundingClientRect()
    if not rect.width:
        return
    addStopAt("fill", (evt.clientX - rect.left) / rect.width)
def strokeTrackClick(evt):
    if Date.now() < suppressTrackClickUntil:
        return
    if evt.target != evt.currentTarget:
        return
    track = evt.currentTarget
    rect = track.getBoundingClientRect()
    if not rect.width:
        return
    addStopAt("stroke", (evt.clientX - rect.left) / rect.width)
def deleteStop(kind, which):
    if selectedIndices.length == 0:
        return
    objIdx = selectedIndices[0]
    obj = paintTarget(objects[objIdx])
    if not obj:
        return
    stops = getFillStops(obj) if (kind == "fill") else getStrokeStops(obj)
    if stops.length <= 2:
        playUISound("delete")
        return
    rawSi = which if (which != undefined) else (selectedFillStopIdx(objIdx) if (kind == "fill") else selectedStrokeStopIdx(objIdx))
    if (not isFinite(rawSi)) or (rawSi < 0):
        return
    pushHistory(True)
    si = rawSi
    stops.splice(clampNum(si, 0, stops.length - 1), 1)
    if kind == "fill":
        fillStopSel[objIdx] = clampNum(si, 0, stops.length - 1)
        mirrorFillStops(obj)
    else:
        strokeStopSel[objIdx] = clampNum(si, 0, stops.length - 1)
        mirrorStrokeStops(obj)
    playUISound("delete")
    render()
def deleteFillStop(evt):
    if evt:
        evt.stopPropagation()
    deleteStop("fill")
def deleteStrokeStop(evt):
    if evt:
        evt.stopPropagation()
    deleteStop("stroke")
def loadStopIntoSliders(kind):
    if selectedIndices.length == 0:
        return
    objIdx = selectedIndices[0]
    obj = paintTarget(objects[objIdx])
    if not obj:
        return
    stops = getFillStops(obj) if (kind == "fill") else getStrokeStops(obj)
    si = selectedFillStopIdx(objIdx) if (kind == "fill") else selectedStrokeStopIdx(objIdx)
    js(r"""const { r, g, b, a } = parseColorToRgba(stops[si].c);""")
    declare r, g, b, a
    js(r"""const { h, s, v } = rgbToHsv(r, g, b);""")
    declare h, s, v
    prefix = "fill" if (kind == "fill") else "stroke"
    document.getElementById(f"insp-{prefix}-h").value = Math.round(h)
    document.getElementById(f"insp-{prefix}-s").value = Math.round(s * 100)
    document.getElementById(f"insp-{prefix}-v").value = Math.round(v * 100)
    document.getElementById(f"insp-{prefix}-a").value = Math.round(clampNum(a ?? 1, 0, 1) * 100)
    updateColorSliderGradients(prefix, h, s * 100, v * 100)
    swatch = document.getElementById(f"{prefix}-swatch")
    if swatch:
        swatch.style.background = stops[si].c
        swatch.textContent = stops[si].c
    preview = document.getElementById(f"{prefix}-preview")
    if preview:
        preview.style.background = stops[si].c
    hexEl = document.getElementById(f"{prefix}-hex")
    if hexEl:
        hexEl.value = stops[si].c
        hexEl.placeholder = ""
def startStopDrag(kind, stopIdx, evt):
    evt.stopPropagation()
    evt.preventDefault()
    if selectedIndices.length == 0:
        return
    objIdx = selectedIndices[0]
    obj = paintTarget(objects[objIdx])
    if not obj:
        return
    if (not isFinite(stopIdx)) or (stopIdx < 0):
        return
    pushHistory(True)
    if kind == "fill":
        fillStopSel[objIdx] = stopIdx
    else:
        strokeStopSel[objIdx] = stopIdx
    loadStopIntoSliders(kind)
    track = document.getElementById("fill-stop-track") if (kind == "fill") else document.getElementById("stroke-stop-track")
    if track:
        Array.from(track.children).forEach(lambda m, mi: m.classList.toggle("selected", mi == stopIdx))
    marker = evt.currentTarget
    stopDrag = {"kind": kind, "objIdx": objIdx, "stopIdx": stopIdx}
    try:
        marker.setPointerCapture(evt.pointerId)
    except Exception as e:
        pass
    @arrow
    def _cbyi9x_66(e):
        if (not stopDrag) or (stopDrag.kind != kind):
            return
        o = paintTarget(objects[stopDrag.objIdx])
        if not o:
            return
        rect = track.getBoundingClientRect()
        if not rect.width:
            return
        t = Math.round(clampNum((e.clientX - rect.left) / rect.width, 0, 1) * 1000) / 1000
        stops = getFillStops(o) if (kind == "fill") else getStrokeStops(o)
        stop = stops[stopDrag.stopIdx]
        if not stop:
            return
        stop.o = t
        marker.style.left = (t * 100) + "%"
        marker.setAttribute("data-tooltip", f"Stop {stopDrag.stopIdx + 1} ({Math.round(t * 100)}%)")
        track.style.background = ("linear-gradient(to right, " + String([*stops].sort(lambda a, b: a.o - b.o).map(lambda s: f"{s.c} {Math.round(s.o * 100)}%").join(", ")) + ")")
        gid = f"grad-{stopDrag.objIdx}" if (kind == "fill") else f"sgrad-{stopDrag.objIdx}"
        gradEl = defs.querySelector(f"#{gid}")
        if gradEl and gradEl.children[stopDrag.stopIdx]:
            gradEl.children[stopDrag.stopIdx].setAttribute("offset", f"{Math.round(t * 100)}%")
    onMove = _cbyi9x_66
    @arrow
    def _cbyi9x_67():
        marker.removeEventListener("pointermove", onMove)
        marker.removeEventListener("pointerup", onUp)
        marker.removeEventListener("pointercancel", onUp)
        suppressTrackClickUntil = Date.now() + 400
        if not stopDrag:
            return
        o = paintTarget(objects[stopDrag.objIdx])
        keep = (getFillStops(o)[stopDrag.stopIdx] if (kind == "fill") else getStrokeStops(o)[stopDrag.stopIdx]) if o else None
        if o:
            const stops = getFillStops(o) if (kind == "fill") else getStrokeStops(o)
            stops.sort(lambda a, b: a.o - b.o)
            const ni = stops.indexOf(keep) if keep else stopDrag.stopIdx
            if kind == "fill":
                fillStopSel[stopDrag.objIdx] = Math.max(0, ni)
                mirrorFillStops(o)
            else:
                strokeStopSel[stopDrag.objIdx] = Math.max(0, ni)
                mirrorStrokeStops(o)
        stopDrag = None
        playUISound("snap")
        render()
    onUp = _cbyi9x_67
    marker.addEventListener("pointermove", onMove)
    marker.addEventListener("pointerup", onUp)
    marker.addEventListener("pointercancel", onUp)
def hsvaToStrokeString(h, sPct, vPct, aPct):
    js(r"""const { r, g, b } = hsvToRgb(h, sPct / 100, vPct / 100);""")
    declare r, g, b
    a = clampNum(aPct / 100, 0, 1)
    return rgbaToHex8(r, g, b, a)
def rgbCss(r, g, b, a=1):
    r = clampNum(Math.round(r), 0, 255)
    g = clampNum(Math.round(g), 0, 255)
    b = clampNum(Math.round(b), 0, 255)
    if a >= 0.995:
        return f"rgb({r}, {g}, {b})"
    return f"rgba({r}, {g}, {b}, {Math.round(clampNum(a, 0, 1) * 100) / 100})"
def updateStrokeSliderGradients(h, sPct, vPct):
    updateColorSliderGradients("stroke", h, sPct, vPct)
def toggleStrokePopup(evt):
    toggleColorPopup("stroke-popup", evt)
def closeStrokePopup():
    popup = document.getElementById("stroke-popup")
    if popup:
        popup.style.display = "none"
def updateStrokeFromHSVA():
    colorStr = updateColorFromHSVA("stroke", "stroke")
    if colorStr is null:
        return
    render()
    popup = document.getElementById("stroke-popup")
    if popup:
        popup.style.display = "flex"
def syncStrokePopup(strokeVal):
    syncColorPopup("stroke", strokeVal, "#ffffffff")
def updateColorSliderGradients(prefix, h, sPct, vPct):
    hEl = document.getElementById(f"insp-{prefix}-h")
    sEl = document.getElementById(f"insp-{prefix}-s")
    vEl = document.getElementById(f"insp-{prefix}-v")
    aEl = document.getElementById(f"insp-{prefix}-a")
    if (((not hEl) or (not sEl)) or (not vEl)) or (not aEl):
        return
    h = ((h % 360) + 360) % 360
    sPct = clampNum(sPct, 0, 100)
    vPct = clampNum(vPct, 0, 100)
    hEl.style.background = "linear-gradient(to right, #ff0000 0%, #ffff00 17%, #00ff00 33%, #00ffff 50%, #0000ff 67%, #ff00ff 83%, #ff0000 100%)"
    s0 = hsvToRgb(h, 0, vPct / 100)
    s50 = hsvToRgb(h, 0.5, vPct / 100)
    s100 = hsvToRgb(h, 1, vPct / 100)
    sEl.style.background = f"linear-gradient(to right, {rgbCss(s0.r, s0.g, s0.b)} 0%, {rgbCss(s50.r, s50.g, s50.b)} 50%, {rgbCss(s100.r, s100.g, s100.b)} 100%)"
    v0 = hsvToRgb(h, sPct / 100, 0)
    v50 = hsvToRgb(h, sPct / 100, 0.5)
    v100 = hsvToRgb(h, sPct / 100, 1)
    vEl.style.background = f"linear-gradient(to right, {rgbCss(v0.r, v0.g, v0.b)} 0%, {rgbCss(v50.r, v50.g, v50.b)} 50%, {rgbCss(v100.r, v100.g, v100.b)} 100%)"
    full = hsvToRgb(h, sPct / 100, vPct / 100)
    aEl.style.background = f"linear-gradient(to right, {rgbCss(full.r, full.g, full.b, 0)} 0%, {rgbCss(full.r, full.g, full.b, 1)} 100%), repeating-conic-gradient(#555 0% 25%, #999 0% 50%) 0 0 / 12px 12px"
# Custom property tracks: angle previews the live gradient direction,
# opacity fades over transparency, roundness gets a true shape preview.
def stopsCssList(stops):
    return stops.map(lambda s: f"{s.c} {Math.round(clampNum(s.o, 0, 1) * 100)}%").join(", ")
def paintAngleSliders():
    if selectedIndices.length == 0:
        return
    o = paintTarget(objects[selectedIndices[0]])
    if not o:
        return
    if o.fillType == "linear":
        const fEl = document.getElementById("insp-fill-angle")
        if fEl:
            const css = (((90 + (parseFloat(o.fillAngle) or 0)) % 360) + 360) % 360
            fEl.style.background = f"linear-gradient({css}deg, {stopsCssList(getFillStops(o))})"
    if (o.strokeType or "color") == "linear":
        const sEl = document.getElementById("insp-stroke-angle")
        if sEl:
            const css = (((90 + (parseFloat(o.strokeAngle) or 0)) % 360) + 360) % 360
            sEl.style.background = f"linear-gradient({css}deg, {stopsCssList(getStrokeStops(o))})"
def paintOpacitySlider():
    el = document.getElementById("insp-opacity")
    if not el:
        return
    r = 255
    g = 255
    b = 255
    if selectedIndices.length > 0:
        const o = objects[selectedIndices[0]]
        const c = parseColorToRgba(o.fill if (o and ((typeof(o.fill)) == "string")) else "#ffffff")
        r = c.r
        g = c.g
        b = c.b
    el.style.background = f"linear-gradient(to right, rgba({r},{g},{b},0), rgba({r},{g},{b},1)), repeating-conic-gradient(#555 0% 25%, #999 0% 50%) 0 0 / 12px 12px"
def paintPolyPreview():
    const svg = document.getElementById("poly-preview")
    if not svg:
        return
    pts = polyPoints({"cx": 23, "cy": 15, "r": 12, "sides": polySides, "ratio": polyRatio, "variant": polyVariant})
    d = polyPathFromPoints(pts) if ((polyVariant == "squircle") or (not (polyRound > 0))) else roundedPolyPath(pts, polyRound)
    svg.innerHTML = f"<path d=\"{d}\" fill=\"rgba(255,96,197,0.85)\" stroke=\"#ffffff\" stroke-width=\"1\"/>"
def toggleColorPopup(popupId, evt):
    if evt:
        evt.stopPropagation()
        evt.preventDefault()
    playUISound("click")
    popup = document.getElementById(popupId)
    if not popup:
        return
    willShow = (popup.style.display == "none") or (popup.style.display == "")
    @arrow
    def _cbyi9x_68(el):
        el.style.display = "none"
    document.querySelectorAll(".color-popup").forEach(_cbyi9x_68)
    # (every color popup, including the pattern ones)
    if willShow:
        popup.style.display = "flex"
def toggleFillPopup(evt):
    toggleColorPopup("fill-popup", evt)
def toggleFill2Popup(evt):
    toggleColorPopup("fill2-popup", evt)
def toggleStroke2Popup(evt):
    toggleColorPopup("stroke2-popup", evt)
def updateColorFromHSVA(prefix, prop):
    if selectedIndices.length == 0:
        return None
    pushHistory(False)
    h = parseFloat(document.getElementById(f"insp-{prefix}-h").value) or 0
    s = parseFloat(document.getElementById(f"insp-{prefix}-s").value) or 0
    v = parseFloat(document.getElementById(f"insp-{prefix}-v").value) or 0
    a = parseFloat(document.getElementById(f"insp-{prefix}-a").value)
    aSafe = 100 if isNaN(a) else a
    colorStr = hsvaToStrokeString(h, s, v, aSafe)
    applyColorToProp(prop, colorStr)
    swatch = document.getElementById(f"{prefix}-swatch")
    if swatch:
        swatch.style.background = colorStr
        swatch.textContent = colorStr
    preview = document.getElementById(f"{prefix}-preview")
    if preview:
        preview.style.background = colorStr
    hexEl = document.getElementById(f"{prefix}-hex")
    if hexEl and (document.activeElement != hexEl):
        hexEl.value = colorStr
        hexEl.placeholder = ""
    vh = document.getElementById(f"val-{prefix}-h")
    if vh:
        vh.innerText = Math.round(h)
    vs = document.getElementById(f"val-{prefix}-s")
    if vs:
        vs.innerText = Math.round(s)
    vv = document.getElementById(f"val-{prefix}-v")
    if vv:
        vv.innerText = Math.round(v)
    va = document.getElementById(f"val-{prefix}-a")
    if va:
        va.innerText = Math.round(aSafe)
    updateColorSliderGradients(prefix, h, s, v)
    return colorStr
def setColorFromHex(prefix, prop):
    if selectedIndices.length == 0:
        return
    hexEl = document.getElementById(f"{prefix}-hex")
    if not hexEl:
        return
    fallback = "#a305ffff" if (prop == "fill") else "#38bdf8ff"
    hex8 = toHex8String(hexEl.value, fallback)
    if not hex8:
        playUISound("delete")
        render()
        return
    pushHistory(True)
    applyColorToProp(prop, hex8)
    playUISound("snap")
    render()
    popup = document.getElementById(f"{prefix}-popup")
    if popup:
        popup.style.display = "flex"
    hexAgain = document.getElementById(f"{prefix}-hex")
    if hexAgain:
        hexAgain.focus()
colorPickMode = None
async def pickFromCanvas(prefix, prop, evt):
    if evt:
        evt.stopPropagation()
        evt.preventDefault()
    if selectedIndices.length == 0:
        return
    if window.EyeDropper:
        try:
            const eye = new window.EyeDropper()
            const res = await eye.open()
            const hex8 = toHex8String(res.sRGBHex if (res and res.sRGBHex) else "", "#ffffffff")
            if hex8:
                pushHistory(True)
                applyColorToProp(prop, hex8)
                playUISound("snap")
                render()
            const popup = document.getElementById(f"{prefix}-popup")
            if popup:
                popup.style.display = "flex"
            return
        except Exception as e:
            # user cancelled or failed: fall through to canvas mode
            pass
    colorPickMode = {"prefix": prefix, "prop": prop}
    playUISound("click")
    document.querySelectorAll(".popup-pick-btn").forEach(lambda b: b.classList.remove("armed"))
    const popup = document.getElementById(f"{prefix}-popup")
    btn = popup.querySelector(".popup-pick-btn") if popup else None
    if btn:
        btn.classList.add("armed")
    svg.style.cursor = "crosshair"
def sampleColorFromCanvas(evt):
    mode = colorPickMode
    colorPickMode = None
    svg.style.cursor = ""
    document.querySelectorAll(".popup-pick-btn").forEach(lambda b: b.classList.remove("armed"))
    if (not mode) or (selectedIndices.length == 0):
        render()
        return
    t = evt.target
    srcIdx = parseInt(t.dataset.idx, 10) if ((t and t.dataset) and (t.dataset.idx != undefined)) else NaN
    if isNaN(srcIdx) or (not objects[srcIdx]):
        render()
        return
    if mode.prefix == "fx":
        const src = objects[srcIdx].fill or "#a305ffff"
        const hex8 = toHex8String(src, "#ffffffff") or "#ffffffff"
        fxCurrent().color = hex8
        playUISound("snap")
        syncFxEditor()
        @arrow
        def _cbyi9x_69():
            popup = document.getElementById("fx-popup")
            if popup:
                popup.style.display = "flex"
        setTimeout(_cbyi9x_69, 0)
        return
    fallback = "#a305ffff" if (mode.prop == "fill") else "#38bdf8ff"
    const src = (objects[srcIdx][mode.prop] or objects[srcIdx].fill) or fallback
    const hex8 = toHex8String(src, fallback) or fallback
    pushHistory(True)
    applyColorToProp(mode.prop, hex8)
    playUISound("snap")
    render()
    @arrow
    def _cbyi9x_70():
        popup = document.getElementById(f"{mode.prefix}-popup")
        if popup:
            popup.style.display = "flex"
    setTimeout(_cbyi9x_70, 0)
def updateFillFromHSVA():
    colorStr = updateColorFromHSVA("fill", "fill")
    if colorStr is null:
        return
    render()
    popup = document.getElementById("fill-popup")
    if popup:
        popup.style.display = "flex"
def updateFill2FromHSVA():
    colorStr = updateColorFromHSVA("fill2", "fill2")
    if colorStr is null:
        return
    render()
    popup = document.getElementById("fill2-popup")
    if popup:
        popup.style.display = "flex"
def updateStroke2FromHSVA():
    colorStr = updateColorFromHSVA("stroke2", "stroke2")
    if colorStr is null:
        return
    render()
    popup = document.getElementById("stroke2-popup")
    if popup:
        popup.style.display = "flex"
def syncColorPopup(prefix, colorVal, fallback):
    hEl = document.getElementById(f"insp-{prefix}-h")
    sEl = document.getElementById(f"insp-{prefix}-s")
    vEl = document.getElementById(f"insp-{prefix}-v")
    aEl = document.getElementById(f"insp-{prefix}-a")
    swatch = document.getElementById(f"{prefix}-swatch")
    preview = document.getElementById(f"{prefix}-preview")
    hexEl = document.getElementById(f"{prefix}-hex")
    if (((not hEl) or (not sEl)) or (not vEl)) or (not aEl):
        return
    activeId = document.activeElement and document.activeElement.id
    editing = ((((activeId == f"insp-{prefix}-h") or (activeId == f"insp-{prefix}-s")) or (activeId == f"insp-{prefix}-v")) or (activeId == f"insp-{prefix}-a")) or (activeId == f"{prefix}-hex")
    if colorVal == "MIXED":
        if swatch and (not editing):
            swatch.style.background = "repeating-conic-gradient(#666 0% 25%, #999 0% 50%) 0 0 / 12px 12px"
            swatch.textContent = "MIXED"
        if hexEl and (not editing):
            hexEl.value = ""
            hexEl.placeholder = "MIXED"
        updateColorSliderGradients(prefix, parseFloat(hEl.value) or 0, parseFloat(sEl.value) or 0, parseFloat(vEl.value) or 0)
        return
    js(r"""const { r, g, b, a } = parseColorToRgba(colorVal || fallback);""")
    declare r, g, b, a
    js(r"""const { h, s, v } = rgbToHsv(r, g, b);""")
    declare h, s, v
    aPct = Math.round(clampNum(a ?? 1, 0, 1) * 100)
    if not editing:
        hEl.value = Math.round(h)
        sEl.value = Math.round(s * 100)
        vEl.value = Math.round(v * 100)
        aEl.value = aPct
    colorStr = toHex8String(colorVal or fallback, fallback) or fallback
    if swatch:
        swatch.style.background = colorStr
        swatch.textContent = colorStr
    if preview:
        preview.style.background = colorStr
    if hexEl and (document.activeElement != hexEl):
        hexEl.value = colorStr
        hexEl.placeholder = ""
    vh = document.getElementById(f"val-{prefix}-h")
    if vh:
        vh.innerText = Math.round(h)
    vs = document.getElementById(f"val-{prefix}-s")
    if vs:
        vs.innerText = Math.round(s * 100)
    vv = document.getElementById(f"val-{prefix}-v")
    if vv:
        vv.innerText = Math.round(v * 100)
    va = document.getElementById(f"val-{prefix}-a")
    if va:
        va.innerText = aPct
    updateColorSliderGradients(prefix, h, s * 100, v * 100)
def syncFillPopup(fillVal):
    syncColorPopup("fill", fillVal, "#a305ffff")
def syncFill2Popup(fill2Val):
    syncColorPopup("fill2", fill2Val, "#38bdf8ff")
def syncStroke2Popup(stroke2Val):
    syncColorPopup("stroke2", stroke2Val, "#38bdf8ff")
def setFillType(type):
    if selectedIndices.length == 0:
        return
    if not ["color", "linear", "radial", "none"].includes(type):
        return
    pushHistory(True)
    playUISound("click")
    @arrow
    def _cbyi9x_71(idx):
        t = paintTarget(objects[idx])
        if not t:
            return
        t.fillType = type
        if (type == "linear") or (type == "radial"):
            getFillStops(t)
            if not isFinite(fillStopSel[idx]):
                fillStopSel[idx] = 0
        if (type == "linear") and (not isFinite(t.fillAngle)):
            t.fillAngle = 0
    selectedIndices.forEach(_cbyi9x_71)
    render()
def setStrokeType(type):
    if selectedIndices.length == 0:
        return
    if not ["color", "linear", "radial", "none"].includes(type):
        return
    pushHistory(True)
    playUISound("click")
    @arrow
    def _cbyi9x_72(idx):
        t = paintTarget(objects[idx])
        if not t:
            return
        t.strokeType = type
        if (type == "linear") or (type == "radial"):
            getStrokeStops(t)
            if not isFinite(strokeStopSel[idx]):
                strokeStopSel[idx] = 0
        if (type == "linear") and (not isFinite(t.strokeAngle)):
            t.strokeAngle = 0
    selectedIndices.forEach(_cbyi9x_72)
    render()
def rotateGradientAngle(kind):
    if selectedIndices.length == 0:
        return
    pushHistory(True)
    @arrow
    def _cbyi9x_73(idx):
        o = paintTarget(objects[idx])
        if not o:
            return
        cur = (o.fillAngle or 0) if (kind == "fill") else (o.strokeAngle or 0)
        next = (Math.round(cur) + 90) % 360
        if kind == "fill":
            o.fillAngle = next
            del o.fillLine
        else:
            o.strokeAngle = next
    selectedIndices.forEach(_cbyi9x_73)
    playUISound("snap")
    render()
def updateGradientAngle(kind):
    if selectedIndices.length == 0:
        return
    input = document.getElementById("insp-fill-angle" if (kind == "fill") else "insp-stroke-angle")
    if not input:
        return
    label = document.getElementById("val-fill-angle" if (kind == "fill") else "val-stroke-angle")
    ang = clampNum(Math.round(parseFloat(input.value) or 0), 0, 360)
    if label:
        label.innerText = ang
    pushHistory(False)
    @arrow
    def _cbyi9x_74(idx):
        o = paintTarget(objects[idx])
        if not o:
            return
        if kind == "fill":
            o.fillAngle = ang
            del o.fillLine
        else:
            o.strokeAngle = ang
    selectedIndices.forEach(_cbyi9x_74)
    render()
def switchStyleTab(tab):
    styleTab = "stroke" if (tab == "stroke") else "fill"
    playUISound("click")
    syncInspector()
def switchInspectorTab(tab):
    inspectorTab = tab if ((tab == "style") or (tab == "layers")) else "design"
    playUISound("click")
    syncInspector()
def syncInspector():
    content = document.getElementById("inspector-content")
    empty = document.getElementById("inspector-empty")
    hasSel = selectedIndices.length > 0
    if hasSel or (inspectorTab == "layers"):
        content.style.display = "flex"
        empty.style.display = "none"
        const segDesign = document.getElementById("seg-design")
        const segStyle = document.getElementById("seg-style")
        if segDesign:
            segDesign.classList.toggle("active", inspectorTab == "design")
        if segStyle:
            segStyle.classList.toggle("active", inspectorTab == "style")
        const segLayers = document.getElementById("seg-layers")
        if segLayers:
            segLayers.classList.toggle("active", inspectorTab == "layers")
        const panelDesign = document.getElementById("panel-design")
        const panelStyle = document.getElementById("panel-style")
        if panelDesign:
            panelDesign.style.display = "flex" if (hasSel and (inspectorTab == "design")) else "none"
        if panelStyle:
            panelStyle.style.display = "flex" if (hasSel and (inspectorTab == "style")) else "none"
        const panelLayers = document.getElementById("panel-layers")
        if panelLayers:
            panelLayers.style.display = "flex" if (inspectorTab == "layers") else "none"
        renderLayerList()
        syncToolbarSettings()
        if not hasSel:
            return
        const clipContent = paintTarget(objects[selectedIndices[0]]) if (((selectedIndices.length > 0) and objects[selectedIndices[0]]) and (objects[selectedIndices[0]].type == "clip")) else None
        const fillVal = clipContent.fill if clipContent else getMixedProperty("fill")
        const fill2Val = clipContent.fill2 if clipContent else getMixedProperty("fill2")
        const strokeVal = clipContent.stroke if clipContent else getMixedProperty("stroke")
        const stroke2Val = clipContent.stroke2 if clipContent else getMixedProperty("stroke2")
        const fillTypeVal = (clipContent.fillType or "color") if clipContent else getMixedProperty("fillType")
        const strokeTypeVal = (clipContent.strokeType or "color") if clipContent else getMixedProperty("strokeType")
        const strokeWidthVal = clipContent.strokeWidth if clipContent else getMixedProperty("strokeWidth")
        const isFillGrad = (fillTypeVal == "linear") or (fillTypeVal == "radial")
        const isStrokeGrad = (strokeTypeVal == "linear") or (strokeTypeVal == "radial")
        const segFill = document.getElementById("seg-fill")
        const segStroke = document.getElementById("seg-stroke")
        if segFill:
            segFill.classList.toggle("active", styleTab != "stroke")
        if segStroke:
            segStroke.classList.toggle("active", styleTab == "stroke")
        const subFill = document.getElementById("subpanel-fill")
        const subStroke = document.getElementById("subpanel-stroke")
        if subFill:
            subFill.style.display = "none" if (styleTab == "stroke") else "flex"
        if subStroke:
            subStroke.style.display = "flex" if (styleTab == "stroke") else "none"
        @arrow
        def _cbyi9x_75(t):
            btn = document.getElementById(f"filltype-{t}")
            if btn:
                btn.classList.toggle("active", (fillTypeVal != "MIXED") and ((fillTypeVal or "color") == t))
        ["color", "linear", "radial", "none"].forEach(_cbyi9x_75)
        @arrow
        def _cbyi9x_76(t):
            btn = document.getElementById(f"stroketype-{t}")
            if btn:
                btn.classList.toggle("active", (strokeTypeVal != "MIXED") and ((strokeTypeVal or "color") == t))
        ["color", "linear", "radial", "none"].forEach(_cbyi9x_76)
        const grpFill1 = document.getElementById("grp-fill-color")
        const grpFill2 = document.getElementById("grp-fill-color2")
        if grpFill1:
            grpFill1.style.display = "none" if (fillTypeVal == "none") else "flex"
        if grpFill2:
            grpFill2.style.display = "none"
        const grpStroke1 = document.getElementById("grp-stroke-color")
        const grpStroke2 = document.getElementById("grp-stroke-color2")
        const grpStrokeW = document.getElementById("grp-stroke-width")
        const strokeTypeEff = "color" if (strokeTypeVal == "MIXED") else (strokeTypeVal or "color")
        if grpStroke1:
            grpStroke1.style.display = "none" if (strokeTypeEff == "none") else "flex"
        if grpStroke2:
            grpStroke2.style.display = "none"
        if grpStrokeW:
            grpStrokeW.style.display = "none" if (strokeTypeEff == "none") else "flex"
        const fillLabel = document.getElementById("fill-color-label")
        const strokeLabel = document.getElementById("stroke-color-label")
        let fillDisplayVal = fillVal
        let strokeDisplayVal = strokeVal
        if selectedIndices.length > 0:
            const pObj = paintTarget(objects[selectedIndices[0]])
            if isFillGrad and pObj:
                const pStops = getFillStops(pObj)
                @arrow
                def _cbyi9x_77(idx):
                    t = paintTarget(objects[idx])
                    return t and (stopsKey(getFillStops(t)) == stopsKey(pStops))
                const sameFill = selectedIndices.every(_cbyi9x_77)
                const si = selectedFillStopIdx(selectedIndices[0])
                fillDisplayVal = pStops[clampNum(si, 0, pStops.length - 1)].c if sameFill else "MIXED"
                if fillLabel:
                    fillLabel.innerText = f"Stop {clampNum(si, 0, pStops.length - 1) + 1} of {pStops.length} Color"
            elif fillLabel:
                fillLabel.innerText = "Fill Color 1"
            if isStrokeGrad and pObj:
                const pStops = getStrokeStops(pObj)
                @arrow
                def _cbyi9x_78(idx):
                    t = paintTarget(objects[idx])
                    return t and (stopsKey(getStrokeStops(t)) == stopsKey(pStops))
                const sameStroke = selectedIndices.every(_cbyi9x_78)
                const si = selectedStrokeStopIdx(selectedIndices[0])
                strokeDisplayVal = pStops[clampNum(si, 0, pStops.length - 1)].c if sameStroke else "MIXED"
                if strokeLabel:
                    strokeLabel.innerText = f"Stop {clampNum(si, 0, pStops.length - 1) + 1} of {pStops.length} Color"
            elif strokeLabel:
                strokeLabel.innerText = "Stroke Color 1"
        syncFillPopup(fillDisplayVal)
        syncFill2Popup(fill2Val)
        syncStrokePopup(strokeDisplayVal)
        syncStroke2Popup(stroke2Val)
        const fillAngleVal = clipContent.fillAngle if clipContent else getMixedProperty("fillAngle")
        const strokeAngleVal = clipContent.strokeAngle if clipContent else getMixedProperty("strokeAngle")
        const grpFillAngle = document.getElementById("grp-fill-angle")
        const grpStrokeAngle = document.getElementById("grp-stroke-angle")
        if grpFillAngle:
            grpFillAngle.style.display = "flex" if (fillTypeVal == "linear") else "none"
        if grpStrokeAngle:
            grpStrokeAngle.style.display = "flex" if (strokeTypeVal == "linear") else "none"
        const fillAngleInput = document.getElementById("insp-fill-angle")
        if ((fillAngleInput and (document.activeElement != fillAngleInput)) and (fillAngleVal != "MIXED")) and (fillAngleVal != undefined):
            fillAngleInput.value = fillAngleVal
        const strokeAngleInput = document.getElementById("insp-stroke-angle")
        if ((strokeAngleInput and (document.activeElement != strokeAngleInput)) and (strokeAngleVal != "MIXED")) and (strokeAngleVal != undefined):
            strokeAngleInput.value = strokeAngleVal
        const valFillAngle = document.getElementById("val-fill-angle")
        if (valFillAngle and (fillAngleVal != "MIXED")) and (fillAngleVal != undefined):
            valFillAngle.innerText = Math.round(fillAngleVal)
        const valStrokeAngle = document.getElementById("val-stroke-angle")
        if (valStrokeAngle and (strokeAngleVal != "MIXED")) and (strokeAngleVal != undefined):
            valStrokeAngle.innerText = Math.round(strokeAngleVal)
        paintAngleSliders()
        renderStopTracks()
        const strokeWidthInput = document.getElementById("insp-stroke-width")
        if document.activeElement != strokeWidthInput:
            if ((strokeWidthVal == "MIXED") or (strokeWidthVal == undefined)) or (strokeWidthVal == ""):
                strokeWidthInput.value = ""
                strokeWidthInput.placeholder = "MIXED" if (strokeWidthVal == "MIXED") else ""
            else:
                strokeWidthInput.value = strokeWidthVal
                strokeWidthInput.placeholder = ""
        const cornerVal = clipContent.rx if clipContent else getMixedProperty("rx")
        const cornerInput = document.getElementById("insp-corner-radius")
        if cornerInput and (document.activeElement != cornerInput):
            if ((cornerVal == "MIXED") or (cornerVal == undefined)) or (cornerVal == ""):
                cornerInput.value = ""
                cornerInput.placeholder = "MIXED" if (cornerVal == "MIXED") else ""
            else:
                cornerInput.value = cornerVal
                cornerInput.placeholder = ""
        const opacityVal = getMixedProperty("opacity")
        const blurVal = getMixedProperty("blur")
        const rotationVal = getMixedProperty("rotation")
        const opacityInput = document.getElementById("insp-opacity")
        const blurInput = document.getElementById("insp-blur")
        const rotationInput = document.getElementById("insp-rotation")
        const bbVal = getMixedProperty("blurBehind")
        const bbInput = document.getElementById("insp-blur-behind")
        if bbInput and (document.activeElement != bbInput):
            bbInput.value = 0 if ((bbVal == "MIXED") or (bbVal == undefined)) else bbVal
        const bbLabel = document.getElementById("val-blur-behind")
        if bbLabel:
            bbLabel.innerText = 0 if ((bbVal == "MIXED") or (bbVal == undefined)) else bbVal
        if ((opacityInput and (document.activeElement != opacityInput)) and (opacityVal != "MIXED")) and (opacityVal != undefined):
            opacityInput.value = opacityVal
        if ((blurInput and (document.activeElement != blurInput)) and (blurVal != "MIXED")) and (blurVal != undefined):
            blurInput.value = blurVal
        if ((rotationInput and (document.activeElement != rotationInput)) and (rotationVal != "MIXED")) and (rotationVal != undefined):
            rotationInput.value = rotationVal
        const valOpacity = document.getElementById("val-opacity")
        const valBlur = document.getElementById("val-blur")
        const valRotation = document.getElementById("val-rotation")
        if (valOpacity and (opacityVal != "MIXED")) and (opacityVal != undefined):
            valOpacity.innerText = Math.round(opacityVal * 100)
        if (valBlur and (blurVal != "MIXED")) and (blurVal != undefined):
            valBlur.innerText = blurVal
        if (valRotation and (rotationVal != "MIXED")) and (rotationVal != undefined):
            valRotation.innerText = rotationVal
        paintOpacitySlider()
        const isTextSelection = selectedIndices.every(lambda idx: objects[idx] and (objects[idx].type == "text"))
        const lblText = document.getElementById("lbl-text-section")
        const grpText = document.getElementById("grp-text-content")
        const grpFont = document.getElementById("grp-font-size")
        if lblText:
            lblText.style.display = "" if isTextSelection else "none"
        if grpText:
            grpText.style.display = "" if isTextSelection else "none"
        if grpFont:
            grpFont.style.display = "" if isTextSelection else "none"
        @arrow
        def _cbyi9x_79(id):
            g = document.getElementById(id)
            if g:
                g.style.display = "" if isTextSelection else "none"
        ["grp-font-family", "grp-font-weight", "grp-font-style", "grp-letter-spacing", "grp-font-preview"].forEach(_cbyi9x_79)
        if isTextSelection:
            syncFontControls()
        if isTextSelection:
            const textVal = getMixedProperty("text")
            const fontSizeVal = getMixedProperty("fontSize")
            const textInput = document.getElementById("insp-text-val")
            const fontInput = document.getElementById("insp-font-size")
            if document.activeElement != textInput:
                textInput.value = "" if (textVal == "MIXED") else (textVal ?? "")
                textInput.placeholder = "MIXED" if (textVal == "MIXED") else ""
            if document.activeElement != fontInput:
                if ((fontSizeVal == "MIXED") or (fontSizeVal == undefined)) or (fontSizeVal == ""):
                    fontInput.value = ""
                    fontInput.placeholder = "MIXED" if (fontSizeVal == "MIXED") else ""
                else:
                    fontInput.value = fontSizeVal
                    fontInput.placeholder = ""
    else:
        # No selection and not on Layers: keep the tab bar visible so Layers
        # stays reachable, with all panels hidden behind the empty hint.
        content.style.display = "flex"
        empty.style.display = "block"
        const segDesign = document.getElementById("seg-design")
        const segStyle = document.getElementById("seg-style")
        const segLayers = document.getElementById("seg-layers")
        if segDesign:
            segDesign.classList.toggle("active", inspectorTab == "design")
        if segStyle:
            segStyle.classList.toggle("active", inspectorTab == "style")
        if segLayers:
            segLayers.classList.toggle("active", inspectorTab == "layers")
        const panelDesign = document.getElementById("panel-design")
        const panelStyle = document.getElementById("panel-style")
        const panelLayers = document.getElementById("panel-layers")
        if panelDesign:
            panelDesign.style.display = "none"
        if panelStyle:
            panelStyle.style.display = "none"
        if panelLayers:
            panelLayers.style.display = "none"
        syncToolbarSettings()
def updateSelectedObject():
    if selectedIndices.length == 0:
        return
    pushHistory(False)
    activeId = document.activeElement and document.activeElement.id
    textInput = document.getElementById("insp-text-val")
    fontInput = document.getElementById("insp-font-size")
    strokeWidthInput = document.getElementById("insp-stroke-width")
    cornerInput = document.getElementById("insp-corner-radius")
    opacityInput = document.getElementById("insp-opacity")
    blurInput = document.getElementById("insp-blur")
    bbInput = document.getElementById("insp-blur-behind")
    rotationInput = document.getElementById("insp-rotation")
    newText = textInput.value if textInput else ""
    newFontSize = parseInt(fontInput.value, 10) if fontInput else NaN
    newStrokeWidth = parseFloat(strokeWidthInput.value) if strokeWidthInput else NaN
    newCorner = parseFloat(cornerInput.value) if cornerInput else NaN
    newOpacity = parseFloat(opacityInput.value) if opacityInput else NaN
    newBlur = parseFloat(blurInput.value) if blurInput else NaN
    newBB = parseFloat(bbInput.value) if bbInput else NaN
    bbNow = getMixedProperty("blurBehind")
    newRotation = parseFloat(rotationInput.value) if rotationInput else NaN
    textIsMixedPlaceholder = (textInput and (textInput.placeholder == "MIXED")) and (textInput.value == "")
    fontIsMixedPlaceholder = (fontInput and (fontInput.placeholder == "MIXED")) and (fontInput.value == "")
    strokeWidthIsMixedPlaceholder = (strokeWidthInput and (strokeWidthInput.placeholder == "MIXED")) and (strokeWidthInput.value == "")
    cornerIsMixedPlaceholder = (cornerInput and (cornerInput.placeholder == "MIXED")) and (cornerInput.value == "")
    @arrow
    def _cbyi9x_80(idx):
        obj = objects[idx]
        paint = paintTarget(obj)
        if not paint:
            return
        editingStrokeWidth = (activeId == "insp-stroke-width") or (not strokeWidthIsMixedPlaceholder)
        if editingStrokeWidth and (not isNaN(newStrokeWidth)):
            paint.strokeWidth = Math.max(0, Math.min(50, newStrokeWidth))
        editingCorner = (activeId == "insp-corner-radius") or (not cornerIsMixedPlaceholder)
        if (editingCorner and (not isNaN(newCorner))) and (paint.type == "rect"):
            paint.rx = Math.max(0, Math.min(100, newCorner))
        if not isNaN(newOpacity):
            obj.opacity = Math.max(0, Math.min(1, newOpacity))
        if not isNaN(newBlur):
            obj.blur = Math.max(0, Math.min(20, newBlur))
        if (not isNaN(newBB)) and ((activeId == "insp-blur-behind") or ((bbNow != "MIXED") and (((+bbNow) or 0) != newBB))):
            if newBB > 0:
                obj.blurBehind = Math.min(40, newBB)
            else:
                del obj.blurBehind
        if not isNaN(newRotation):
            obj.rotation = Math.max(0, Math.min(360, newRotation))
        if obj.type == "text":
            const editingText = (activeId == "insp-text-val") or (not textIsMixedPlaceholder)
            const editingFont = (activeId == "insp-font-size") or (not fontIsMixedPlaceholder)
            if editingText:
                obj.text = newText
            if editingFont and (not isNaN(newFontSize)):
                obj.fontSize = Math.max(8, Math.min(200, newFontSize))
    selectedIndices.forEach(_cbyi9x_80)
    render()
    if activeId:
        const refocus = document.getElementById(activeId)
        if (refocus and (document.activeElement != refocus)) and (((activeId == "insp-text-val") or (activeId == "insp-font-size")) or (activeId == "insp-stroke-width")):
            refocus.focus()
            if refocus.setSelectionRange and refocus.value:
                try:
                    refocus.setSelectionRange(refocus.value.length, refocus.value.length)
                except Exception as e:
                    pass
def deleteSelectedObject():
    if selectedIndices.length > 0:
        pushHistory(True)
        playUISound("delete")
        objects = objects.filter(lambda _, idx: not selectedIndices.includes(idx))
        selectedIndices = []
        render()
# ---- Boolean operations / clip / mask ----
def sortedSelected():
    return [*selectedIndices].sort(lambda a, b: a - b)
def replaceSelectedWith(newObj):
    idxs = sortedSelected()
    if idxs.length == 0:
        return -1
    pushHistory(True)
    copies = idxs.map(lambda i: JSON.parse(JSON.stringify(objects[i])))
    cfor let k = idxs.length - 1; k >= 0; k -= 1:
        objects.splice(idxs[k], 1)
    at = Math.min(idxs[0], objects.length)
    objects.splice(at, 0, newObj)
    selectedIndices = [at]
    return at
def doBooleanOp(op):
    if not ["union", "subtract", "intersect", "exclude"].includes(op):
        return
    if selectedIndices.length < 2:
        playUISound("delete")
        closeOpsPopup()
        return
    copies = sortedSelected().map(lambda i: JSON.parse(JSON.stringify(objects[i])))
    acc = {"type": "boolean", "op": op, "children": [copies[0], copies[1]], "opacity": 1, "rotation": 0, "blur": 0}
    cfor let k = 2; k < copies.length; k += 1:
        acc = {"type": "boolean", "op": op, "children": [acc, copies[k]], "opacity": 1, "rotation": 0, "blur": 0}
    replaceSelectedWith(acc)
    playUISound("snap")
    closeOpsPopup()
    render()
def doClip():
    if selectedIndices.length < 2:
        playUISound("delete")
        closeOpsPopup()
        return
    copies = sortedSelected().map(lambda i: JSON.parse(JSON.stringify(objects[i])))
    clipShape = copies[copies.length - 1]
    replaceSelectedWith({"type": "clip", "clip": clipShape, "children": copies.slice(0, -1), "opacity": 1, "rotation": 0, "blur": 0})
    playUISound("snap")
    closeOpsPopup()
    render()
def doMask():
    if selectedIndices.length < 2:
        playUISound("delete")
        closeOpsPopup()
        return
    copies = sortedSelected().map(lambda i: JSON.parse(JSON.stringify(objects[i])))
    maskShape = copies[copies.length - 1]
    replaceSelectedWith({"type": "mask", "mask": maskShape, "children": copies.slice(0, -1), "opacity": 1, "rotation": 0, "blur": 0})
    playUISound("snap")
    closeOpsPopup()
    render()
def releaseOp():
    if selectedIndices.length == 0:
        playUISound("delete")
        closeOpsPopup()
        return
    at = sortedSelected()[0]
    obj = objects[at]
    if (not obj) or (((obj.type != "clip") and (obj.type != "mask")) and (obj.type != "boolean")):
        playUISound("delete")
        closeOpsPopup()
        return
    parts = []
    if obj.type == "clip":
        parts = [obj.clip, *(obj.children or [])].filter(Boolean)
    elif obj.type == "mask":
        parts = [obj.mask, *(obj.children or [])].filter(Boolean)
    else:
        parts = (obj.children or []).slice()
    if parts.length == 0:
        playUISound("delete")
        closeOpsPopup()
        return
    pushHistory(True)
    objects.splice(at, 1)
    parts.forEach(lambda p, k: objects.splice(at + k, 0, p))
    selectedIndices = parts.map(lambda _, k: at + k)
    playUISound("snap")
    closeOpsPopup()
    render()
def convertToPathMenu():
    if selectedIndices.length == 0:
        playUISound("delete")
        closeOpsPopup()
        closeEditPopup()
        return
    hasText = selectedIndices.some(lambda i: objects[i] and (objects[i].type == "text"))
    before = JSON.stringify(objects)
    convertSelectedToPath()
    closeOpsPopup()
    closeEditPopup()
    if hasText and window.convertTextsToPaths:
        # text is traced from the real letters, which takes a moment (the fonts have to be ready first)
        const shapesChanged = JSON.stringify(objects) != before
        @arrow
        def _cbyi9x_81(changed):
            if changed or shapesChanged:
                playUISound("snap")
                render()
            else:
                playUISound("delete")
        window.convertTextsToPaths().then(_cbyi9x_81)
        return
    if JSON.stringify(objects) == before:
        playUISound("delete")
        return
    render()
def toggleOpsPopup(evt):
    if evt:
        evt.stopPropagation()
        evt.preventDefault()
    playUISound("click")
    popup = document.getElementById("ops-popup")
    if not popup:
        return
    popup.style.display = "flex" if ((popup.style.display == "none") or (popup.style.display == "")) else "none"
def closeOpsPopup():
    popup = document.getElementById("ops-popup")
    if popup:
        popup.style.display = "none"
def toggleEditPopup(evt):
    if evt:
        evt.stopPropagation()
        evt.preventDefault()
    playUISound("click")
    popup = document.getElementById("edit-popup")
    if not popup:
        return
    popup.style.display = "flex" if ((popup.style.display == "none") or (popup.style.display == "")) else "none"
def closeEditPopup():
    popup = document.getElementById("edit-popup")
    if popup:
        popup.style.display = "none"
# ---- Layers (fixes the Layer Stacking buttons, powers the Layers panel) ----
def moveLayerByIndex(idx, dir):
    if (not isFinite(idx)) or (not objects[idx]):
        return
    to = idx
    if dir == "top":
        to = objects.length - 1
    elif dir == "bottom":
        to = 0
    elif dir == "up":
        to = Math.min(objects.length - 1, idx + 1)
    elif dir == "down":
        to = Math.max(0, idx - 1)
    else:
        return
    if to == idx:
        return
    pushHistory(True)
    item = objects.splice(idx, 1)[0]
    objects.splice(to, 0, item)
    selectedIndices = selectedIndices.map(lambda i: to if (i == idx) else ((i - 1) if ((idx < i) and (i <= to)) else ((i + 1) if ((to <= i) and (i < idx)) else i)))
    playUISound("snap")
    render()
def moveLayer(dir):
    if selectedIndices.length == 0:
        return
    moveLayerByIndex(selectedIndices[0], dir)
def deleteObjectByIndex(idx):
    if (not isFinite(idx)) or (not objects[idx]):
        return
    pushHistory(True)
    playUISound("delete")
    objects.splice(idx, 1)
    selectedIndices = selectedIndices.filter(lambda i: i != idx).map(lambda i: (i - 1) if (i > idx) else i)
    render()
def duplicateSelected():
    if selectedIndices.length == 0:
        return
    pushHistory(True)
    idxs = [*selectedIndices].sort(lambda a, b: a - b)
    copies = idxs.map(lambda i: JSON.parse(JSON.stringify(objects[i])))
    copies.forEach(lambda c: objects.push(c))
    selectedIndices = copies.map(lambda _, k: (objects.length - copies.length) + k)
    playUISound("snap")
    render()
def layerNameFor(o, i):
    if not o:
        return f"Layer {i + 1}"
    if o.type == "text":
        const t = String(o.text or "Inkpath")
        return ("\"" + String((t.slice(0, 14) + "…") if (t.length > 14) else t) + "\"")
    if o.name:
        return o.name
    if o.type == "path":
        return f"Path ({(o.nodes or []).length} pts)"
    if o.type == "boolean":
        return {"union": "Union", "subtract": "Subtract", "intersect": "Intersect", "exclude": "Exclude", "group": "Group"}[o.op] or "Boolean"
    if o.type == "clip":
        return "Clip group"
    if o.type == "mask":
        return "Mask group"
    return o.type.charAt(0).toUpperCase() + o.type.slice(1)
def layerSwatchFor(o):
    if not o:
        return "rgba(255,255,255,0.25)"
    if ((o.type == "clip") and o.children) and o.children[0]:
        o = o.children[0]
    if ((o.type == "boolean") or (o.type == "clip")) or (o.type == "mask"):
        return "rgba(255,255,255,0.25)"
    f = o.fill
    if ((typeof(f)) == "string") and (f.charAt(0) == "#"):
        return f.slice(0, 7)
    return "#A305FF"
def renderLayerList():
    list = document.getElementById("layer-list")
    if not list:
        return
    list.innerHTML = ""
    if objects.length == 0:
        const d = document.createElement("div")
        d.className = "layer-empty"
        d.textContent = "No layers yet. Draw something!"
        list.appendChild(d)
        return
    cfor let i = objects.length - 1; i >= 0; i -= 1:
        const o = objects[i]
        const row = document.createElement("div")
        row.className = "layer-row" + (" selected" if selectedIndices.includes(i) else "")
        const sw = document.createElement("span")
        sw.className = "layer-swatch"
        sw.style.background = layerSwatchFor(o)
        const nm = document.createElement("span")
        nm.className = "layer-name"
        nm.textContent = layerNameFor(o, i)
        const up = document.createElement("button")
        up.className = "layer-mini"
        up.textContent = "↑"
        up.title = "Move up"
        @arrow
        def _cbyi9x_82(e):
            e.stopPropagation()
            moveLayerByIndex(i, "up")
        up.onclick = _cbyi9x_82
        const down = document.createElement("button")
        down.className = "layer-mini"
        down.textContent = "↓"
        down.title = "Move down"
        @arrow
        def _cbyi9x_83(e):
            e.stopPropagation()
            moveLayerByIndex(i, "down")
        down.onclick = _cbyi9x_83
        const del_ = document.createElement("button")
        del_.className = "layer-mini"
        del_.textContent = "✕"
        del_.title = "Delete"
        @arrow
        def _cbyi9x_84(e):
            e.stopPropagation()
            deleteObjectByIndex(i)
        del_.onclick = _cbyi9x_84
        @arrow
        def _cbyi9x_85(e):
            if e.shiftKey:
                if selectedIndices.includes(i):
                    selectedIndices = selectedIndices.filter(lambda x: x != i)
                else:
                    selectedIndices.push(i)
            else:
                selectedIndices = [i]
            playUISound("click")
            render()
        row.onclick = _cbyi9x_85
        row.appendChild(sw)
        row.appendChild(nm)
        row.appendChild(up)
        row.appendChild(down)
        row.appendChild(del_)
        list.appendChild(row)
def exportKV():
    playUISound("click")
    kvDoc = {"inkpath_version": "2.5", "shapes": objects}
    animSettings = window.inkpathAnim and window.inkpathAnim.settings()
    if animSettings:
        kvDoc.animation = animSettings
    if window.inkpathPro:
        kvDoc.pro = window.inkpathPro.meta()
    # guides, grid, artboards and canvas size
    kvStr = jsyaml.dump(kvDoc)
    downloadFile(new Blob([kvStr], {"type": "text/yaml"}), "drawing.kv")
def importKV(evt):
    file = evt.target.files[0]
    if not file:
        return
    reader = new FileReader()
    @arrow
    def _cbyi9x_86(e):
        doc = jsyaml.load(e.target.result)
        if doc and doc.shapes:
            pushHistory(True)
            objects = doc.shapes
            selectedIndices = []
            if window.inkpathAnim:
                window.inkpathAnim.load(doc.animation)
            if window.inkpathPro:
                window.inkpathPro.loadMeta(doc.pro)
            playUISound("snap")
            render()
    reader.onload = _cbyi9x_86
    reader.readAsText(file)
# The file "Keep a file on this computer" writes and reads: a .kv drawing, the same as Export .KV
def _cbyi9x_87():
    kvDoc = {"inkpath_version": "2.5", "shapes": objects}
    animSettings = window.inkpathAnim and window.inkpathAnim.settings()
    if animSettings:
        kvDoc.animation = animSettings
    return jsyaml.dump(kvDoc)
def _cbyi9x_88(text):
    doc = jsyaml.load(text)
    if (not doc) or (not doc.shapes):
        raise new Error("That is not an Inkpath drawing")
    objects = doc.shapes
    selectedIndices = []
    if window.inkpathAnim:
        window.inkpathAnim.load(doc.animation)
    render()
window.radiiFileFormat = {"ext": ".kv", "mime": "text/yaml", "make": _cbyi9x_87, "load": _cbyi9x_88}
# The drawing as a clean, standalone SVG: the editor's own bits (click handlers, the dashed canvas border, the pan and zoom
# transform, the selection and preview layers) are left out, and it has its namespace and a viewBox, so it opens in any
# browser or editor (the plain outerHTML of the editor's <svg> had none of that, so the exported file was not valid SVG).
def cleanedExportSvg():
    c = svg.cloneNode(True)
    @arrow
    def _cbyi9x_89(sel):
        e = c.querySelector(sel)
        if e:
            e.remove()
    ["#ui-layer", "#preview-layer"].forEach(_cbyi9x_89)
    ["id", "style", "class", "onmousedown", "onmousemove", "onmouseup", "onwheel", "oncontextmenu", "ondblclick"].forEach(lambda a: c.removeAttribute(a))
    c.setAttribute("xmlns", "http://www.w3.org/2000/svg")
    c.setAttribute("viewBox", (("0 0 " + CANVAS_BOUNDS.width) + " ") + CANVAS_BOUNDS.height)
    c.setAttribute("width", CANVAS_BOUNDS.width)
    c.setAttribute("height", CANVAS_BOUNDS.height)
    layer = c.querySelector("#drawing-layer")
    if layer:
        layer.removeAttribute("transform")
        layer.removeAttribute("id")
        const first = layer.firstElementChild
        if first and first.getAttribute("stroke-dasharray"):
            first.remove()
    @arrow
    def _cbyi9x_90(e):
        ["data-idx", "data-blur-behind", "data-bb-keep", "class"].forEach(lambda a: e.removeAttribute(a))
    c.querySelectorAll("[data-idx], [data-blur-behind], [data-bb-keep], [class]").forEach(_cbyi9x_90)
    return new XMLSerializer().serializeToString(c)
def exportSVG():
    playUISound("click")
    # (an animated drawing is exported WITH its animation: the SVG plays by itself)
    if window.inkpathAnim:
        window.inkpathAnim.beginExport()
    text = cleanedExportSvg()
    if window.inkpathAnim:
        window.inkpathAnim.endExport()
    downloadFile(new Blob([text], {"type": "image/svg+xml"}), "export.svg")
def exportPNG():
    playUISound("click")
    svgData = cleanedExportSvg()
    img = new Image()
    img.src = "data:image/svg+xml;charset=utf-8," + encodeURIComponent(svgData)
    @arrow
    def _cbyi9x_91():
        canvas = document.createElement("canvas")
        canvas.width = CANVAS_BOUNDS.width
        canvas.height = CANVAS_BOUNDS.height
        ctx = canvas.getContext("2d")
        ctx.drawImage(img, 0, 0)
        canvas.toBlob(lambda blob: downloadFile(blob, "export.png"))
    img.onload = _cbyi9x_91
def downloadFile(blob, filename):
    a = document.createElement("a")
    a.href = URL.createObjectURL(blob)
    a.download = filename
    a.click()
render()
