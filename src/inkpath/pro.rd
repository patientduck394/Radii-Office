# radix: js
# Inkpath Pro: the professional tools.
# Rulers and guides, a grid, snapping with smart guides, align and distribute, a numeric position and size panel, copy and paste,
# a real layers panel (hide, lock, rename, drag to reorder), path tools (simplify, smooth, add nodes, join, offset, outline stroke),
# artboards and export (scale, selection, artboards, optimized SVG, PDF) and a keyboard shortcut sheet.
# It hooks into Inkpath's own functions (render, applyTransform, getMousePos...) and keeps its own layer; everything is also reachable from the "Pro" panel.
# Needs pro-path.js (geometry) and pro-icons.js (icons). Public domain.
def fn_pse1():
    use strict
    NS = "http://www.w3.org/2000/svg"
    def fn_2():
        return ""
    G = window.InkGeom
    IC = window.InkProIcon or (fn_2)
    P = (window.inkpathPro := {})
    st = (P.state := {"rulers": True, "grid": False, "gridSize": 20, "snapGrid": False, "snapObjects": True, "snapGuides": True, "showGuides": True, "guides": [], "artboards": [], "activeArtboard": -1, "lockRatio": False, "alignTo": "selection", "exportScope": "canvas", "exportFormat": "png", "exportScale": 2, "exportBg": "transparent", "exportBgColor": "#ffffff", "simplifyTol": 2, "offsetDist": 8, "offsetJoin": "miter", "tab": "arrange"})
    def g(name):
        return window[name]
    def $(sel, root):
        return (root or document).querySelector(sel)
    def el(tag, cls, html):
        n = document.createElement(tag)
        if cls:
            n.className = cls
        if html != None:
            n.innerHTML = html
        return n
    def sel():
        def keep_i(i):
            return objects[i]
        return selectedIndices.filter(keep_i)
    def selObjs():
        def map_i(i):
            return objects[i]
        return sel().map(map_i)
    def num(v, d):
        v = parseFloat(v)
        return v if isFinite(v) else d or 0
    def round(v, p):
        k = Math.pow(10, 2 if p == undefined else p)
        return Math.round(v * k) / k
    def clone(o):
        return JSON.parse(JSON.stringify(o))
    def history():
        try:
            pushHistory(True)
        except Exception as e:
            # ignore
            pass
    def redraw():
        try:
            render()
        except Exception as e:
            console.error(e)
    def toast(msg):
        t = $("#pro-toast")
        if not t:
            t = el("div")
            t.id = "pro-toast"
            document.body.appendChild(t)
        t.textContent = msg
        t.classList.add("show")
        clearTimeout(t._h)
        def later():
            return t.classList.remove("show")
        t._h = setTimeout(later, 2600)
    P.toast = toast
    # ================= boxes that know about rotation =================
    def vbox(o):
        bb = shapeBBox(o)
        rot = parseFloat(o.rotation) or 0
        if not rot:
            return {"x": bb.x, "y": bb.y, "w": bb.w, "h": bb.h}
        def map_p(p):
            return rotPt({"x": p[0], "y": p[1]}, rot, c)
        c = getCenter(o)
        pts = [[bb.x, bb.y], [bb.x + bb.w, bb.y], [bb.x + bb.w, bb.y + bb.h], [bb.x, bb.y + bb.h]].map(map_p)
        b = G.bounds(pts)
        return {"x": b.x, "y": b.y, "w": b.w, "h": b.h}
    def unionBox(list):
        def map_r(r):
            return r.x
        def map_r_2(r):
            return r.y
        def map_r_3(r):
            return r.x + r.w
        def map_r_4(r):
            return r.y + r.h
        b = list.map(vbox)
        x1 = Math.min(*b.map(map_r))
        y1 = Math.min(*b.map(map_r_2))
        x2 = Math.max(*b.map(map_r_3))
        y2 = Math.max(*b.map(map_r_4))
        return {"x": x1, "y": y1, "w": x2 - x1, "h": y2 - y1}
    P.vbox = vbox
    # ================= document extras: save and load =================
    def proMeta():
        return {"guides": st.guides, "grid": {"on": st.grid, "size": st.gridSize, "snap": st.snapGrid}, "artboards": st.artboards, "canvas": {"w": CANVAS_BOUNDS.width, "h": CANVAS_BOUNDS.height}}
    def loadMeta(m):
        if not m:
            st.guides = []
            st.artboards = []
            st.activeArtboard = -1
            refresh()
            return
        st.guides = m.guides if Array.isArray(m.guides) else []
        st.artboards = m.artboards if Array.isArray(m.artboards) else []
        if m.grid:
            st.grid = not not m.grid.on
            st.gridSize = num(m.grid.size, 20) or 20
            st.snapGrid = not not m.grid.snap
        if m.canvas and m.canvas.w > 0 and m.canvas.h > 0:
            CANVAS_BOUNDS.width = m.canvas.w
            CANVAS_BOUNDS.height = m.canvas.h
        st.activeArtboard = 0 if st.artboards.length else -1
        refresh()
        redraw()
        syncPanel()
    P.meta = proMeta
    P.loadMeta = loadMeta
    # ================= the layer inside the drawing area =================
    let proLayer
    let gridLayer
    let gridPat
    let gridRect
    def ensureLayers():
        if proLayer and proLayer.isConnected:
            return
        gridLayer = document.createElementNS(NS, "g")
        gridLayer.id = "pro-grid"
        gridLayer.setAttribute("pointer-events", "none")
        defsEl = document.createElementNS(NS, "defs")
        gridPat = document.createElementNS(NS, "pattern")
        gridPat.id = "pro-grid-pat"
        gridPat.setAttribute("patternUnits", "userSpaceOnUse")
        defsEl.appendChild(gridPat)
        gridLayer.appendChild(defsEl)
        gridRect = document.createElementNS(NS, "rect")
        gridRect.setAttribute("fill", "url(#pro-grid-pat)")
        gridLayer.appendChild(gridRect)
        svg.insertBefore(gridLayer, drawLayer)
        proLayer = document.createElementNS(NS, "g")
        proLayer.id = "pro-layer"
        svg.appendChild(proLayer)
    def setLayerTransform():
        t = f"translate({panOffset.x}, {panOffset.y}) scale({zoomLevel})"
        if gridLayer:
            gridLayer.setAttribute("transform", t)
        if proLayer:
            proLayer.setAttribute("transform", t)
    def lineEl(x1, y1, x2, y2, stroke, extra):
        l = document.createElementNS(NS, "line")
        l.setAttribute("x1", x1)
        l.setAttribute("y1", y1)
        l.setAttribute("x2", x2)
        l.setAttribute("y2", y2)
        l.setAttribute("stroke", stroke)
        l.setAttribute("stroke-width", 1)
        l.setAttribute("vector-effect", "non-scaling-stroke")
        if extra:
            def each_k(k):
                return l.setAttribute(k, extra[k])
            Object.keys(extra).forEach(each_k)
        return l
    # ================= grid =================
    def drawGrid():
        ensureLayers()
        gridLayer.style.display = "" if st.grid else "none"
        if not st.grid:
            return
        s = Math.max(2, st.gridSize)
        major = s * 5
        gridPat.setAttribute("width", major)
        gridPat.setAttribute("height", major)
        gridPat.innerHTML = ""
        for i in range(5):
            a = i * s
            strong = i == 0
            v = lineEl(a, 0, a, major, "rgba(124,92,255,0.34)" if strong else "rgba(124,92,255,0.16)")
            h = lineEl(0, a, major, a, "rgba(124,92,255,0.34)" if strong else "rgba(124,92,255,0.16)")
            gridPat.appendChild(v)
            gridPat.appendChild(h)
        gridRect.setAttribute("x", 0)
        gridRect.setAttribute("y", 0)
        gridRect.setAttribute("width", CANVAS_BOUNDS.width)
        gridRect.setAttribute("height", CANVAS_BOUNDS.height)
    # ================= guides and artboards drawn on the page =================
    smartLines = []
    def drawLayerContent():
        ensureLayers()
        proLayer.innerHTML = ""
        # artboards
        def each_a(a, i):
            r = document.createElementNS(NS, "rect")
            r.setAttribute("x", a.x)
            r.setAttribute("y", a.y)
            r.setAttribute("width", a.w)
            r.setAttribute("height", a.h)
            r.setAttribute("fill", "none")
            r.setAttribute("stroke", "#7c5cff" if i == st.activeArtboard else "rgba(124,92,255,0.55)")
            r.setAttribute("stroke-width", 1.6 if i == st.activeArtboard else 1)
            r.setAttribute("vector-effect", "non-scaling-stroke")
            r.setAttribute("pointer-events", "none")
            proLayer.appendChild(r)
            t = document.createElementNS(NS, "text")
            t.setAttribute("x", a.x)
            t.setAttribute("y", a.y - 6 / zoomLevel)
            t.setAttribute("font-size", 12 / zoomLevel)
            t.setAttribute("fill", "#7c5cff" if i == st.activeArtboard else "rgba(124,92,255,0.8)")
            t.setAttribute("font-family", "system-ui, sans-serif")
            t.setAttribute("font-weight", "600")
            t.style.cursor = "pointer"
            t.textContent = a.name or "Artboard " + (i + 1)
            def on_mousedown(e):
                e.stopPropagation()
                e.preventDefault()
                st.activeArtboard = i
                startArtboardDrag(i, e)
            t.addEventListener("mousedown", on_mousedown)
            proLayer.appendChild(t)
        st.artboards.forEach(each_a)
        # guides
        if st.showGuides:
            def each_gd(gd, i):
                vert = gd.axis == "x"
                pos = gd.pos
                line = lineEl(pos, 0, pos, CANVAS_BOUNDS.height, "#00b7ff") if vert else lineEl(0, pos, CANVAS_BOUNDS.width, pos, "#00b7ff")
                line.setAttribute("pointer-events", "none")
                proLayer.appendChild(line)
                hit = lineEl(pos, 0, pos, CANVAS_BOUNDS.height, "rgba(0,0,0,0)") if vert else lineEl(0, pos, CANVAS_BOUNDS.width, pos, "rgba(0,0,0,0)")
                hit.setAttribute("stroke-width", 9)
                hit.style.cursor = "ew-resize" if vert else "ns-resize"
                hit.setAttribute("pointer-events", "stroke")
                def on_mousedown_2(e):
                    e.stopPropagation()
                    e.preventDefault()
                    startGuideDrag(i, e)
                hit.addEventListener("mousedown", on_mousedown_2)
                def on_dblclick(e):
                    e.stopPropagation()
                    st.guides.splice(i, 1)
                    refresh()
                hit.addEventListener("dblclick", on_dblclick)
                proLayer.appendChild(hit)
            st.guides.forEach(each_gd)
        # smart guide lines (shown while moving)
        def each_s(s):
            return proLayer.appendChild(lineEl(s.pos, 0, s.pos, CANVAS_BOUNDS.height, "#ff2d95", {"stroke-dasharray": "4 3", "pointer-events": "none"}) if s.axis == "x" else lineEl(0, s.pos, CANVAS_BOUNDS.width, s.pos, "#ff2d95", {"stroke-dasharray": "4 3", "pointer-events": "none"}))
        smartLines.forEach(each_s)
    def startGuideDrag(i, e0):
        gd = st.guides[i]
        vert = gd.axis == "x"
        moved = False
        def onMove(e):
            p = worldFromClient(e.clientX, e.clientY)
            gd.pos = round(p.x if vert else p.y, 1)
            moved = True
            drawLayerContent()
            drawRulers()
        def onUp(e):
            document.removeEventListener("mousemove", onMove)
            document.removeEventListener("mouseup", onUp)
            r = svg.getBoundingClientRect()
            outside = e.clientX < r.left + 18 if vert else e.clientY < r.top + 18
            if moved and outside:
                st.guides.splice(i, 1)
            refresh()
            syncPanel()
        document.addEventListener("mousemove", onMove)
        document.addEventListener("mouseup", onUp)
    def startArtboardDrag(i, e0):
        a = st.artboards[i]
        start = worldFromClient(e0.clientX, e0.clientY)
        ox = a.x
        oy = a.y
        moved = False
        def onMove(e):
            p = worldFromClient(e.clientX, e.clientY)
            a.x = round(ox + p.x - start.x, 0)
            a.y = round(oy + p.y - start.y, 0)
            moved = True
            drawLayerContent()
        def onUp():
            document.removeEventListener("mousemove", onMove)
            document.removeEventListener("mouseup", onUp)
            void moved
            refresh()
            syncPanel()
        document.addEventListener("mousemove", onMove)
        document.addEventListener("mouseup", onUp)
    def worldFromClient(cx, cy):
        r = svg.getBoundingClientRect()
        return {"x": (cx - r.left - panOffset.x) / zoomLevel, "y": (cy - r.top - panOffset.y) / zoomLevel}
    # ================= rulers =================
    let rulerH
    let rulerV
    let rulerCorner
    def niceStep(minWorld):
        pows = [1, 2, 5]
        base = 1
        for k in range(8):
            for m in pows:
                s = m * base
                if s >= minWorld:
                    return s
                if m == 5:
                    base *= 10
        return 1000
    def ensureRulers():
        frame = $(".canvas-frame")
        if not frame or rulerH and rulerH.isConnected:
            return
        if getComputedStyle(frame).position == "static":
            frame.style.position = "relative"
        rulerH = el("canvas", "pro-ruler pro-ruler-h")
        rulerV = el("canvas", "pro-ruler pro-ruler-v")
        rulerCorner = el("div", "pro-ruler-corner")
        frame.appendChild(rulerH)
        frame.appendChild(rulerV)
        frame.appendChild(rulerCorner)
        rulerCorner.title = "Rulers: drag from a ruler onto the page to make a guide. Double-click a guide to remove it."
        def begin(vert):
            def fn_e0(e0):
                e0.preventDefault()
                gd = {"axis": "x" if vert else "y", "pos": 0}
                st.guides.push(gd)
                idx = st.guides.length - 1
                st.showGuides = True
                def onMove(e):
                    p = worldFromClient(e.clientX, e.clientY)
                    gd.pos = round(p.x if vert else p.y, 1)
                    drawLayerContent()
                    drawRulers()
                def onUp(e):
                    document.removeEventListener("mousemove", onMove)
                    document.removeEventListener("mouseup", onUp)
                    r = svg.getBoundingClientRect()
                    outside = e.clientX < r.left + 18 if vert else e.clientY < r.top + 18
                    if outside:
                        st.guides.splice(idx, 1)
                    refresh()
                    syncPanel()
                document.addEventListener("mousemove", onMove)
                document.addEventListener("mouseup", onUp)
            return fn_e0
        rulerH.addEventListener("mousedown", begin(False))
        rulerV.addEventListener("mousedown", begin(True))
        def on_resize():
            return setTimeout(drawRulers, 30)
        window.addEventListener("resize", on_resize)
    def drawRulers():
        ensureRulers()
        if not rulerH:
            return
        on = st.rulers
        def each_n(n):
            n.style.display = "" if on else "none"
        [rulerH, rulerV, rulerCorner].forEach(each_n)
        if not on:
            return
        r = svg.getBoundingClientRect()
        dpr = window.devicePixelRatio or 1
        T = 18
        dark = document.body.classList.contains("ik-dark") or window.matchMedia and matchMedia("(prefers-color-scheme: dark)").matches and not document.body.classList.contains("ik-light")
        bg = "#1b1f2b" if dark else "#eef0f6"
        fg = "#9aa4bd" if dark else "#5b6479"
        tick = "#3a4258" if dark else "#c5cadb"
        def paint(cv, len, horizontal):
            cv.style.width = (len - T if horizontal else T) + "px"
            cv.style.height = (T if horizontal else len - T) + "px"
            w = Math.max(1, Math.round((len - T if horizontal else T) * dpr))
            h = Math.max(1, Math.round((T if horizontal else len - T) * dpr))
            if cv.width != w:
                cv.width = w
            if cv.height != h:
                cv.height = h
            c = cv.getContext("2d")
            c.setTransform(dpr, 0, 0, dpr, 0, 0)
            c.clearRect(0, 0, cv.width, cv.height)
            c.fillStyle = bg
            c.fillRect(0, 0, cv.width, cv.height)
            c.font = "9px system-ui, sans-serif"
            c.fillStyle = fg
            c.strokeStyle = tick
            c.lineWidth = 1
            c.textBaseline = "top"
            step = niceStep(60 / zoomLevel)
            minor = step / 5
            off = panOffset.x if horizontal else panOffset.y
            span = len - T
            first = Math.floor(-off / zoomLevel / minor) * minor
            last = (span - off) / zoomLevel
            cfor let v = first; v <= last + minor; v += minor:
                pos = off + v * zoomLevel - (T if horizontal else T)
                # ruler canvases start after the corner
                px = pos + T
                isMajor = Math.abs(v / step - Math.round(v / step)) < 1e-6
                isMid = Math.abs(v / (step / 2) - Math.round(v / (step / 2))) < 1e-6
                if px < T or px > len:
                    continue
                rel = px - T
                size = T if isMajor else (9 if isMid else 5)
                c.beginPath()
                if horizontal:
                    c.moveTo(rel + 0.5, T - size)
                    c.lineTo(rel + 0.5, T)
                else:
                    c.moveTo(T - size, rel + 0.5)
                    c.lineTo(T, rel + 0.5)
                c.stroke()
                if isMajor:
                    label = String(round(v, 2))
                    if horizontal:
                        c.fillText(label, rel + 3, 1)
                    else:
                        c.save()
                        c.translate(1, rel + 3)
                        c.rotate(-Math.PI / 2)
                        c.fillText(label, -c.measureText(label).width - 1, 0)
                        c.restore()
            # where the pointer is
            if P.pointer:
                c2 = cv.getContext("2d")
                c2.fillStyle = "#7c5cff"
                m = (P.pointer.x if horizontal else P.pointer.y) * zoomLevel + off - 0
                if horizontal:
                    c2.fillRect(m, 0, 1, T)
                else:
                    c2.fillRect(0, m, T, 1)
        rulerH.style.cssText = f"position:absolute;left:{T}px;top:0;height:{T}px;"
        rulerV.style.cssText = f"position:absolute;left:0;top:{T}px;width:{T}px;"
        rulerCorner.style.cssText = f"position:absolute;left:0;top:0;width:{T}px;height:{T}px;background:{bg};"
        paint(rulerH, r.width, True)
        paint(rulerV, r.height, False)
    # ================= snapping =================
    def snapTargets(exclude):
        xs = []
        ys = []
        thr = 6 / zoomLevel
        if st.snapGuides:
            def each_gd_2(gd):
                return (xs if gd.axis == "x" else ys).push({"v": gd.pos, "kind": "guide"})
            st.guides.forEach(each_gd_2)
        if st.snapObjects:
            def each_o(o, i):
                if exclude.indexOf(i) >= 0 or not o or o.hidden:
                    return
                b = vbox(o)
                xs.push({"v": b.x, "kind": "obj"}, {"v": b.x + b.w / 2, "kind": "obj"}, {"v": b.x + b.w, "kind": "obj"})
                ys.push({"v": b.y, "kind": "obj"}, {"v": b.y + b.h / 2, "kind": "obj"}, {"v": b.y + b.h, "kind": "obj"})
            objects.forEach(each_o)
            def each_a_2(a):
                xs.push({"v": a.x, "kind": "art"}, {"v": a.x + a.w / 2, "kind": "art"}, {"v": a.x + a.w, "kind": "art"})
                ys.push({"v": a.y, "kind": "art"}, {"v": a.y + a.h / 2, "kind": "art"}, {"v": a.y + a.h, "kind": "art"})
            st.artboards.forEach(each_a_2)
            xs.push({"v": 0, "kind": "page"}, {"v": CANVAS_BOUNDS.width / 2, "kind": "page"}, {"v": CANVAS_BOUNDS.width, "kind": "page"})
            ys.push({"v": 0, "kind": "page"}, {"v": CANVAS_BOUNDS.height / 2, "kind": "page"}, {"v": CANVAS_BOUNDS.height, "kind": "page"})
        return {"xs": xs, "ys": ys, "thr": thr}
    def bestSnap(values, targets, thr):
        best = None
        def each_v(v):
            def each_t(t):
                d = t.v - v
                if Math.abs(d) <= thr and (not best or Math.abs(d) < Math.abs(best.d)):
                    best = {"d": d, "at": t.v}
            return targets.forEach(each_t)
        values.forEach(each_v)
        return best
    def snapGridValue(v):
        return Math.round(v / st.gridSize) * st.gridSize
    # for the shape being moved: returns { dx, dy, lines } to add so its edges land on something
    def snapBox(b, exclude):
        T = snapTargets(exclude)
        xs = T.xs.slice()
        ys = T.ys.slice()
        if st.snapGrid:
            def each_v_2(v):
                return xs.push({"v": snapGridValue(v), "kind": "grid"})
            [b.x, b.x + b.w / 2, b.x + b.w].forEach(each_v_2)
            def each_v_3(v):
                return ys.push({"v": snapGridValue(v), "kind": "grid"})
            [b.y, b.y + b.h / 2, b.y + b.h].forEach(each_v_3)
        bx = bestSnap([b.x, b.x + b.w / 2, b.x + b.w], xs, T.thr)
        by = bestSnap([b.y, b.y + b.h / 2, b.y + b.h], ys, T.thr)
        lines = []
        if bx:
            lines.push({"axis": "x", "pos": bx.at})
        if by:
            lines.push({"axis": "y", "pos": by.at})
        return {"dx": bx.d if bx else 0, "dy": by.d if by else 0, "lines": lines}
    # for a single point (drawing tools, nodes)
    def snapPoint(p):
        T = snapTargets([])
        xs = T.xs.slice()
        ys = T.ys.slice()
        if st.snapGrid:
            xs.push({"v": snapGridValue(p.x), "kind": "grid"})
            ys.push({"v": snapGridValue(p.y), "kind": "grid"})
        bx = bestSnap([p.x], xs, T.thr)
        by = bestSnap([p.y], ys, T.thr)
        return {"x": bx.at if bx else p.x, "y": by.at if by else p.y, "hit": not not (bx or by)}
    P.snapPoint = snapPoint
    # ================= hooks into Inkpath =================
    corr = None
    def hook(name, make):
        orig = window[name]
        if typeof(orig) != "function":
            return
        window[name] = make(orig)
    def installHooks():
        def hook_fn_orig(orig):
            @function
            def fn_3():
                orig.apply(this, arguments)
                try:
                    setLayerTransform()
                    drawLayerContent()
                    drawRulers()
                except Exception as e:
                    console.error(e)
            return fn_3
        hook("applyTransform", hook_fn_orig)
        def hook_fn_orig_2(orig):
            @function
            def fn_4():
                orig.apply(this, arguments)
                try:
                    drawGrid()
                    drawLayerContent()
                    syncPanel()
                    renderLayerListPro()
                except Exception as e:
                    console.error(e)
            return fn_4
        hook("render", hook_fn_orig_2)
        def hook_fn_orig_3(orig):
            @function
            def fn_obj(obj, idx):
                start = drawLayer.childNodes.length
                orig.apply(this, arguments)
                if obj and obj.type == "text" and obj.onPath:
                    try:
                        applyTextPath(obj, start)
                    except Exception as e:
                        console.error(e)
                if obj and (obj.hidden or obj.locked):
                    cfor let i = start; i < drawLayer.childNodes.length; i += 1:
                        n = drawLayer.childNodes[i]
                        if n.style:
                            if obj.hidden:
                                n.style.display = "none"
                            else:
                                n.style.pointerEvents = "none"
            return fn_obj
        hook("renderOne", hook_fn_orig_3)
        def hook_fn_orig_4(orig):
            @function
            def fn_evt(evt):
                p = orig.apply(this, arguments)
                P.pointer = {"x": p.x, "y": p.y}
                drawing = currentTool != "select" and not ["zoom", "eraser", "eyedropper", "pencil"].includes(currentTool)
                if (drawing or dragTarget) and (st.snapGrid or st.snapGuides) and not (evt and (evt.metaKey or evt.ctrlKey)):
                    s = snapPoint(p)
                    if s.hit:
                        return {"x": s.x, "y": s.y}
                return p
            return fn_evt
        hook("getMousePos", hook_fn_orig_4)
        def hook_fn_orig_5(orig):
            @function
            def fn_evt_2(evt):
                try:
                    if corr and isMovingShape:
                        def each_i(i):
                            return moveObject(objects[i], -corr.x, -corr.y)
                        sel().forEach(each_i)
                        corr = None
                except Exception as e:
                    corr = None
                orig.apply(this, arguments)
                try:
                    if isMovingShape and sel().length and not (evt.metaKey or evt.ctrlKey):
                        exclude = sel()
                        b = unionBox(selObjs())
                        s = snapBox(b, exclude)
                        smartLines = s.lines
                        if s.dx or s.dy:
                            def each_o_2(o):
                                return moveObject(o, s.dx, s.dy)
                            selObjs().forEach(each_o_2)
                            corr = {"x": s.dx, "y": s.dy}
                            redraw()
                        else:
                            drawLayerContent()
                    elif smartLines.length:
                        smartLines = []
                        drawLayerContent()
                    if P.pointer:
                        drawRulers()
                except Exception as e:
                    console.error(e)
            return fn_evt_2
        hook("handleCanvasMouseMove", hook_fn_orig_5)
        def hook_fn_orig_6(orig):
            @function
            def fn_5():
                corr = None
                smartLines = []
                r = orig.apply(this, arguments)
                try:
                    drawLayerContent()
                except Exception as e:
                    # ignore
                    pass
                return r
            return fn_5
        hook("handleCanvasMouseUp", hook_fn_orig_6)
        def hook_fn_orig_7(orig):
            @function
            def fn_6():
                global selectedIndices
                orig.apply(this, arguments)
                def keep_i_2(i):
                    return objects[i] and not objects[i].locked and not objects[i].hidden
                selectedIndices = selectedIndices.filter(keep_i_2)
            return fn_6
        hook("calculateBoxMultiSelection", hook_fn_orig_7)
        def hook_fn():
            def fn_7():
                renderLayerListPro()
            return fn_7
        hook("renderLayerList", hook_fn)
        def hook_fn_orig_8(orig):
            @function
            def fn_8():
                r = orig.apply(this, arguments)
                try:
                    syncPanel()
                except Exception as e:
                    # ignore
                    pass
                return r
            return fn_8
        hook("syncInspector", hook_fn_orig_8)
        def hook_fn_orig_9(orig):
            @function
            def fn_9():
                return orig.apply(this, arguments)
            return fn_9
        hook("exportKV", hook_fn_orig_9)
        # the drawing file carries the guides, grid and artboards too
        if window.radiiFileFormat:
            f = window.radiiFileFormat
            make = f.make
            load = f.load
            @function
            def make_2():
                t = make.apply(this, arguments)
                try:
                    doc = jsyaml.load(t)
                    doc.pro = proMeta()
                    return jsyaml.dump(doc)
                except Exception as e:
                    return t
            f.make = make_2
            @function
            def load_2(text):
                load.apply(this, arguments)
                try:
                    doc = jsyaml.load(text)
                    loadMeta(doc and doc.pro)
                except Exception as e:
                    # ignore
                    pass
            f.load = load_2
    # ================= align, distribute, size =================
    def alignRef():
        objs = selObjs()
        if st.alignTo == "artboard" and st.artboards[st.activeArtboard]:
            a = st.artboards[st.activeArtboard]
            return {"x": a.x, "y": a.y, "w": a.w, "h": a.h}
        if st.alignTo == "canvas" or objs.length < 2:
            return {"x": 0, "y": 0, "w": CANVAS_BOUNDS.width, "h": CANVAS_BOUNDS.height}
        return unionBox(objs)
    def align_2(how):
        objs = selObjs()
        if not objs.length:
            return toast("Select something to align first")
        history()
        ref = alignRef()
        def each_o_3(o):
            b = vbox(o)
            dx = 0
            dy = 0
            if how == "left":
                dx = ref.x - b.x
            elif how == "center":
                dx = ref.x + ref.w / 2 - (b.x + b.w / 2)
            elif how == "right":
                dx = ref.x + ref.w - (b.x + b.w)
            elif how == "top":
                dy = ref.y - b.y
            elif how == "middle":
                dy = ref.y + ref.h / 2 - (b.y + b.h / 2)
            elif how == "bottom":
                dy = ref.y + ref.h - (b.y + b.h)
            moveObject(o, dx, dy)
        objs.forEach(each_o_3)
        redraw()
    P.align = align_2
    def distribute_2(axis):
        idx = sel()
        if idx.length < 3:
            return toast("Select three or more shapes to distribute")
        history()
        def map_i_2(i):
            return {"o": objects[i], "b": vbox(objects[i])}
        items = idx.map(map_i_2)
        horiz = axis == "h"
        def compare_a(a, b):
            return a.b.x - b.b.x if horiz else a.b.y - b.b.y
        items.sort(compare_a)
        first = items[0].b
        last = items[items.length - 1].b
        start = first.x + first.w if horiz else first.y + first.h
        end = last.x if horiz else last.y
        def reduce_s(s, it):
            return s + (it.b.w if horiz else it.b.h)
        total = items.slice(1, -1).reduce(reduce_s, 0)
        gap = (end - start - total) / (items.length - 1)
        pos = start + gap
        def each_it(it):
            cur = it.b.x if horiz else it.b.y
            if horiz:
                moveObject(it.o, pos - cur, 0)
            else:
                moveObject(it.o, 0, pos - cur)
            pos += (it.b.w if horiz else it.b.h) + gap
        items.slice(1, -1).forEach(each_it)
        redraw()
    P.distribute = distribute_2
    def flip_2(axis):
        objs = selObjs()
        if not objs.length:
            return
        history()
        b = unionBox(objs)
        sx = -1 if axis == "h" else 1
        sy = -1 if axis == "v" else 1
        cx = b.x + b.w / 2
        cy = b.y + b.h / 2
        def each_o_4(o):
            return flipObject(o, sx, sy, cx, cy)
        objs.forEach(each_o_4)
        redraw()
    P.flip = flip_2
    def flipObject(o, sx, sy, cx, cy):
        def fx(x):
            return 2 * cx - x
        def fy(y):
            return 2 * cy - y
        nodes = shapeToNodes(o)
        if o.type == "circle" or o.type == "ellipse":
            if sx < 0:
                o.cx = fx(o.cx)
            if sy < 0:
                o.cy = fy(o.cy)
        elif o.type == "line":
            if sx < 0:
                o.x1 = fx(o.x1)
                o.x2 = fx(o.x2)
            if sy < 0:
                o.y1 = fy(o.y1)
                o.y2 = fy(o.y2)
        elif isRectLike(o):
            bb = shapeBBox(o)
            if sx < 0:
                o.x = 2 * cx - (bb.x + bb.w)
            if sy < 0:
                o.y = 2 * cy - (bb.y + bb.h)
            o.flipX = not o.flipX if sx < 0 else o.flipX
            o.flipY = not o.flipY if sy < 0 else o.flipY
        elif o.type == "path" and Array.isArray(o.nodes):
            def each_n_2(n):
                if sx < 0:
                    n.x = fx(n.x)
                    n.cx1 = fx(n.cx1)
                    n.cx2 = fx(n.cx2)
                if sy < 0:
                    n.y = fy(n.y)
                    n.cy1 = fy(n.cy1)
                    n.cy2 = fy(n.cy2)
            o.nodes.forEach(each_n_2)
        elif nodes and (o.type == "polygon" or o.type == "star"):
            Object.assign(o, {"type": "path", "pathMode": "bezier", "nodes": nodes})
            flipObject(o, sx, sy, cx, cy)
            return
        elif o.type == "text":
            if sx < 0:
                o.x = fx(o.x)
            if sy < 0:
                o.y = fy(o.y)
        elif Array.isArray(o.children):
            def each_c(c):
                return flipObject(c, sx, sy, cx, cy)
            o.children.forEach(each_c)
            if o.clip:
                flipObject(o.clip, sx, sy, cx, cy)
            if o.mask:
                flipObject(o.mask, sx, sy, cx, cy)
        if o.rotation:
            r = parseFloat(o.rotation) or 0
            o.rotation = -r if sx * sy < 0 else r
    def set_box(field, value):
        objs = selObjs()
        if not objs.length:
            return
        value = num(value)
        history()
        if field == "rotation":
            if objs.length == 1:
                objs[0].rotation = value
            redraw()
            return
        b = unionBox(objs)
        if field == "x":
            def each_o_5(o):
                return moveObject(o, value - b.x, 0)
            objs.forEach(each_o_5)
        elif field == "y":
            def each_o_6(o):
                return moveObject(o, 0, value - b.y)
            objs.forEach(each_o_6)
        elif field == "w" or field == "h":
            ub = shapeBBox(objs[0]) if objs.length == 1 else b
            sx = Math.max(0.5, value) / Math.max(ub.w, 1) if field == "w" else 1
            sy = Math.max(0.5, value) / Math.max(ub.h, 1) if field == "h" else 1
            if st.lockRatio:
                if field == "w":
                    sy = sx
                else:
                    sx = sy
            def each_o_7(o):
                return scaleXYAbout(o, sx, sy, ub.x, ub.y)
            objs.forEach(each_o_7)
        redraw()
    P.setBox = set_box
    # ================= copy and paste =================
    clip = None
    pasteCount = 0
    def copy_2(cut):
        objs = selObjs()
        if not objs.length:
            return
        clip = objs.map(clone)
        pasteCount = 0
        try:
            navigator.clipboard and navigator.clipboard.writeText("inkpath:" + JSON.stringify(clip))
        except Exception as e:
            # ignore
            pass
        if cut:
            deleteSelectedObject()
            toast("Cut " + objs.length + " shape" + ("s" if objs.length > 1 else ""))
        else:
            toast("Copied " + objs.length + " shape" + ("s" if objs.length > 1 else ""))
    P.copy = copy_2
    def paste_2(inPlace):
        global selectedIndices
        if not clip or not clip.length:
            return toast("Nothing copied yet")
        history()
        pasteCount += 1
        off = 0 if inPlace else 12 * pasteCount
        copies = clip.map(clone)
        def each_c_2(c):
            if off:
                moveObject(c, off, off)
            objects.push(c)
        copies.forEach(each_c_2)
        def map_2(_, k):
            return objects.length - copies.length + k
        selectedIndices = copies.map(map_2)
        redraw()
        toast("Pasted")
    P.paste = paste_2
    def select_all():
        global selectedIndices
        def map_3(_, i):
            return i
        def keep_i_3(i):
            return not objects[i].locked and not objects[i].hidden
        selectedIndices = objects.map(map_3).filter(keep_i_3)
        redraw()
    P.selectAll = select_all
    def toggle_hide():
        global selectedIndices
        o = selObjs()
        if not o.length:
            return
        history()
        def all_x(x):
            return x.hidden
        v = not o.every(all_x)
        def each_x(x):
            x.hidden = v
        o.forEach(each_x)
        if v:
            selectedIndices = []
        redraw()
    P.toggleHide = toggle_hide
    def toggle_lock():
        o = selObjs()
        if not o.length:
            return
        history()
        def all_x_2(x):
            return x.locked
        v = not o.every(all_x_2)
        def each_x_2(x):
            x.locked = v
        o.forEach(each_x_2)
        redraw()
    P.toggleLock = toggle_lock
    def show_all():
        history()
        def each_o_8(o):
            del o.hidden
        objects.forEach(each_o_8)
        redraw()
    P.showAll = show_all
    # ================= path tools =================
    def pathParts(o):
        # { nodes (cubic), closed, copy } for any shape that can be a path
        let nodes
        if o.type == "path":
            nodes = displayNodesFor(o)
        else:
            nodes = shapeToNodes(o)
        if not nodes or nodes.length < 2:
            return None
        def map_n(n):
            return {"x": n.x, "y": n.y, "cx1": n.cx1, "cy1": n.cy1, "cx2": n.cx2, "cy2": n.cy2}
        nodes = nodes.map(map_n)
        f = nodes[0]
        l = nodes[nodes.length - 1]
        duplicate = nodes.length > 2 and Math.hypot(f.x - l.x, f.y - l.y) < 0.01
        # rectangles, circles, ellipses, polygons and stars are closed shapes even when their node list does not repeat the first node
        closed = duplicate or o.type != "path" and regex(r"^(rect|image|circle|ellipse|polygon|star)$", "").test(o.type)
        if duplicate:
            nodes.pop()
        return {"nodes": nodes, "closed": closed}
    def packNodes(nodes, closed):
        def map_n_2(n):
            return {"x": n.x, "y": n.y, "cx1": n.cx1, "cy1": n.cy1, "cx2": n.cx2, "cy2": n.cy2}
        out = nodes.map(map_n_2)
        if closed and out.length:
            f = out[0]
            out.push({"x": f.x, "y": f.y, "cx1": f.cx1, "cy1": f.cy1, "cx2": f.cx2, "cy2": f.cy2})
        return out
    def eachPath(fn, need):
        idx = sel()
        if not idx.length:
            toast("Select a shape first")
            return 0
        history()
        done = 0
        def each_i_2(i):
            o = objects[i]
            pp = pathParts(o)
            if not pp:
                return
            r = fn(o, pp, i)
            if r:
                done += 1
        idx.forEach(each_i_2)
        if not done:
            toast(need or "That tool needs a path or shape")
            return 0
        redraw()
        return done
    def simplify_2():
        before = 0
        after = 0
        def each_path_fn_o(o, pp):
            r = G.simplifyNodes(pp.nodes, pp.closed, st.simplifyTol)
            before += pp.nodes.length
            after += r.nodes.length
            Object.assign(o, {"type": "path", "pathMode": "bezier", "nodes": packNodes(r.nodes, pp.closed)})
            return True
        n = eachPath(each_path_fn_o)
        if n:
            toast("Simplified: " + before + " nodes became " + after)
    P.simplify = simplify_2
    def smooth_2():
        def each_path_fn_o_2(o, pp):
            Object.assign(o, {"type": "path", "pathMode": "bezier", "nodes": packNodes(G.smoothNodes(pp.nodes, pp.closed), pp.closed)})
            return True
        eachPath(each_path_fn_o_2)
    P.smooth = smooth_2
    def sharp_2():
        def each_path_fn_o_3(o, pp):
            Object.assign(o, {"type": "path", "pathMode": "bezier", "nodes": packNodes(G.sharpNodes(pp.nodes), pp.closed)})
            return True
        eachPath(each_path_fn_o_3)
    P.sharp = sharp_2
    def add_nodes():
        def each_path_fn_o_4(o, pp):
            def map_x(x):
                return Object.assign({}, x)
            Object.assign(o, {"type": "path", "pathMode": "bezier", "nodes": packNodes(G.subdivideNodes(pp.nodes.map(map_x), pp.closed), pp.closed)})
            return True
        n = eachPath(each_path_fn_o_4)
        if n:
            toast("Added a node in every segment")
    P.addNodes = add_nodes
    def reverse_2():
        def each_path_fn_o_5(o, pp):
            Object.assign(o, {"type": "path", "pathMode": "bezier", "nodes": packNodes(G.reverseNodes(pp.nodes), pp.closed)})
            return True
        eachPath(each_path_fn_o_5)
    P.reverse = reverse_2
    def close_path():
        def each_path_fn_o_6(o, pp):
            if pp.closed:
                return False
            Object.assign(o, {"type": "path", "pathMode": "bezier", "nodes": packNodes(pp.nodes, True)})
            return True
        eachPath(each_path_fn_o_6, "Pick an open path to close")
    P.closePath = close_path
    def open_path():
        def each_path_fn_o_7(o, pp):
            if not pp.closed:
                return False
            Object.assign(o, {"type": "path", "pathMode": "bezier", "nodes": packNodes(pp.nodes, False)})
            return True
        eachPath(each_path_fn_o_7, "Pick a closed path to open")
    P.openPath = open_path
    def join_2():
        global selectedIndices
        def keep_i_4(i):
            return objects[i].type == "path"
        idx = sel().filter(keep_i_4)
        if idx.length != 2:
            return toast("Select exactly two open paths to join")
        a = pathParts(objects[idx[0]])
        b = pathParts(objects[idx[1]])
        if not a or not b or a.closed or b.closed:
            return toast("Both paths must be open")
        history()
        joined = G.joinNodes(a.nodes, b.nodes)
        keep = Math.min(idx[0], idx[1])
        drop = Math.max(idx[0], idx[1])
        Object.assign(objects[keep], {"nodes": packNodes(joined, False), "pathMode": "bezier"})
        objects.splice(drop, 1)
        selectedIndices = [keep]
        redraw()
        toast("Joined into one path")
    P.join = join_2
    def applyPathLike(src, nodes, extra):
        return Object.assign({"type": "path", "pathMode": "bezier", "nodes": nodes, "fill": "none", "fillType": "none", "stroke": "#000000", "strokeWidth": 0, "opacity": 1 if src.opacity == undefined else src.opacity, "blur": 0, "rotation": 0}, extra or {})
    # turn the stroke into a filled shape of its own
    def outline_stroke():
        global selectedIndices
        idx = sel()
        if not idx.length:
            return toast("Select a shape with a stroke")
        history()
        made = []
        count = 0
        def each_i_3(i):
            o = objects[i]
            pp = pathParts(o)
            if not pp:
                return
            w = num(o.strokeWidth, 0)
            if not w > 0 or not o.stroke or o.stroke == "none":
                return
            pts = G.flattenNodes(pp.nodes, pp.closed, 0.3)
            cap = o.linecap or "butt"
            join = o.linejoin or "miter"
            res = G.strokeOutline(pts, w, pp.closed, cap, join, num(o.miterlimit, 4))
            if not res.contours.length:
                return
            colour = o.stroke
            def mk(poly):
                return applyPathLike(o, packNodes(G.polylineToNodes(poly), True), {"fill": colour, "fillType": "color", "stroke": "none", "strokeWidth": 0})
            let out
            if res.contours.length > 1:
                out = {"type": "boolean", "op": "subtract", "children": [mk(res.contours[0]), mk(res.contours[1])], "opacity": 1 if o.opacity == undefined else o.opacity, "rotation": 0, "blur": 0}
            else:
                out = mk(res.contours[0])
            made.push({"at": i, "out": out, "keepFill": Object.assign(clone(o), {"stroke": "none", "strokeWidth": 0}) if o.fill and o.fill != "none" and o.fillType != "none" else None})
            count += 1
        idx.forEach(each_i_3)
        if not count:
            undoStack.pop()
            return toast("Nothing to outline: the shape needs a stroke with a width")
        def compare_a_2(a, b):
            return b.at - a.at
        def each_m(m):
            objects.splice(m.at, 1, m.out)
            if m.keepFill:
                objects.splice(m.at, 0, m.keepFill)
        made.sort(compare_a_2).forEach(each_m)
        def map_m(m):
            return m.at
        def compare_a_3(a, b):
            return a - b
        selectedIndices = made.map(map_m).sort(compare_a_3)
        redraw()
        toast("Stroke turned into a shape")
    P.outlineStroke = outline_stroke
    # a bigger (or smaller, with a minus) copy of the shape's outline
    def offset_2():
        global selectedIndices
        idx = sel()
        if not idx.length:
            return toast("Select a shape first")
        history()
        added = []
        count = 0
        def each_i_4(i):
            o = objects[i]
            pp = pathParts(o)
            if not pp or not pp.closed:
                return
            pts = G.flattenNodes(pp.nodes, True, 0.3)
            r = G.offsetPolygon(pts, st.offsetDist, st.offsetJoin, 4)
            if r.length < 3:
                return
            smoothOut = G.pointsToNodes(G.rdp(r, 0.4, True), True, {"cornerAngle": 40}) if st.offsetJoin == "round" else G.polylineToNodes(r)
            added.push(applyPathLike(o, packNodes(smoothOut, True), {"fill": o.fill, "fillType": o.fillType, "fillAngle": o.fillAngle, "stroke": o.stroke, "strokeWidth": o.strokeWidth}))
            count += 1
        idx.forEach(each_i_4)
        if not count:
            undoStack.pop()
            return toast("Offset needs a closed shape or path")
        def each_a_3(a):
            return objects.push(a)
        added.forEach(each_a_3)
        def map_4(_, k):
            return objects.length - added.length + k
        selectedIndices = added.map(map_4)
        redraw()
        toast("Offset path made")
    P.offset = offset_2
    # double-click a segment of a path in node mode to add a node there
    def installNodeAdd():
        def on_dblclick_2(e):
            if currentTool != "node" or sel().length != 1:
                return
            o = objects[sel()[0]]
            if not o or o.type != "path":
                return
            p = getMousePos(e)
            pp = pathParts(o)
            if not pp:
                return
            hit = G.nearestOnNodes(pp.nodes if pp.closed else pp.nodes, pp.closed, p.x, p.y)
            if not hit or hit.distance > 10 / zoomLevel:
                return
            e.stopPropagation()
            history()
            o.nodes = packNodes(G.insertNodeAt(pp.nodes, pp.closed, hit.segment, hit.t), pp.closed)
            o.pathMode = "bezier"
            redraw()
            toast("Node added")
        svg.addEventListener("dblclick", on_dblclick_2)
    # ================= text on a path =================
    def uidOf():
        return "p" + Math.random().toString(36).slice(2, 9)
    def text_on_path():
        def find_i(i):
            return objects[i].type == "text"
        def find_i_2(i):
            return objects[i].type == "path"
        idx = sel()
        t = idx.find(find_i)
        p = idx.find(find_i_2)
        if t == undefined or p == undefined:
            return toast("Select one text and one path, then press this")
        history()
        path = objects[p]
        if not path.uid:
            path.uid = uidOf()
        objects[t].onPath = path.uid
        objects[t].pathOffset = num(st.textOffset, 0) + "%"
        redraw()
        toast("The text now follows the path")
    P.textOnPath = text_on_path
    def text_off_path():
        def keep_x(x):
            return x.type == "text" and x.onPath
        o = selObjs().filter(keep_x)
        if not o.length:
            return toast("Select text that sits on a path")
        history()
        def each_x_3(x):
            del x.onPath
            del x.pathOffset
        o.forEach(each_x_3)
        redraw()
    P.textOffPath = text_off_path
    def applyTextPath(obj, start):
        if not obj or obj.type != "text" or not obj.onPath:
            return
        def find_o(o):
            return o and o.uid == obj.onPath and o.type == "path"
        tgt = objects.find(find_o)
        if not tgt:
            return
        pid = "pro-tp-" + obj.onPath
        if not defs.querySelector("#" + pid):
            pe = document.createElementNS(NS, "path")
            pe.id = pid
            pe.setAttribute("d", buildPathData(displayNodesFor(tgt)))
            defs.appendChild(pe)
        cfor let i = start; i < drawLayer.childNodes.length; i += 1:
            n = drawLayer.childNodes[i]
            te = n if n.tagName == "text" else n.querySelector and n.querySelector("text")
            if not te:
                continue
            txt = String(obj.text or "")
            te.textContent = ""
            tp = document.createElementNS(NS, "textPath")
            tp.setAttribute("href", "#" + pid)
            tp.setAttributeNS("http://www.w3.org/1999/xlink", "xlink:href", "#" + pid)
            tp.setAttribute("startOffset", obj.pathOffset or "0%")
            tp.textContent = txt
            te.appendChild(tp)
            te.removeAttribute("x")
            te.removeAttribute("y")
            break
    # ================= the knife =================
    knife = None
    def clipHalf(pts, a, n, keep):
        out = []
        def side(p):
            return ((p.x - a.x) * n.x + (p.y - a.y) * n.y) * keep
        for i in range(pts.length):
            const p = pts[i]
            q = pts[(i + 1) % pts.length]
            sp = side(p)
            sq = side(q)
            if sp >= 0:
                out.push(p)
            if sp > 0 and sq < 0 or sp < 0 and sq > 0:
                t = sp / (sp - sq)
                out.push({"x": p.x + (q.x - p.x) * t, "y": p.y + (q.y - p.y) * t})
        return out
    # how many times the polyline crosses the drawn knife segment (a vertex exactly on the line counts once)
    def crossesSegment(pts, closed, a, b):
        dx = b.x - a.x
        dy = b.y - a.y
        l2 = dx * dx + dy * dy or 1
        nrm = {"x": -dy, "y": dx}
        hits = 0
        n = pts.length if closed else pts.length - 1
        for i in range(n):
            p = pts[i]
            q = pts[(i + 1) % pts.length]
            sp = (p.x - a.x) * nrm.x + (p.y - a.y) * nrm.y
            sq = (q.x - a.x) * nrm.x + (q.y - a.y) * nrm.y
            if (sp >= 0) == (sq >= 0):
                continue
            t = sp / (sp - sq)
            x = p.x + (q.x - p.x) * t
            y = p.y + (q.y - p.y) * t
            along = ((x - a.x) * dx + (y - a.y) * dy) / l2
            if along >= 0 and along <= 1:
                hits += 1
        return hits
    def splitOpen(pts, a, nrm):
        pieces = []
        cur = [pts[0]]
        def side(p):
            return (p.x - a.x) * nrm.x + (p.y - a.y) * nrm.y
        for i in range(1, pts.length):
            const p = pts[i - 1]
            q = pts[i]
            sp = side(p)
            sq = side(q)
            if sp > 0 and sq < 0 or sp < 0 and sq > 0:
                t = sp / (sp - sq)
                x = {"x": p.x + (q.x - p.x) * t, "y": p.y + (q.y - p.y) * t}
                cur.push(x)
                pieces.push(cur)
                cur = [x, q]
            else:
                cur.push(q)
        pieces.push(cur)
        def keep_c(c):
            return c.length > 1
        return pieces.filter(keep_c)
    def cutObject(o, a, b):
        pp = pathParts(o)
        if not pp:
            return None
        pts = G.flattenNodes(pp.nodes, pp.closed, 0.3)
        nrm = {"x": -(b.y - a.y), "y": b.x - a.x}
        if pp.closed:
            if crossesSegment(pts, True, a, b) < 2:
                return None
            s1 = clipHalf(pts, a, nrm, 1)
            s2 = clipHalf(pts, a, nrm, -1)
            out = []
            def each_poly(poly):
                if poly.length >= 3 and Math.abs(G.polyArea(poly)) > 1:
                    nodes = G.pointsToNodes(G.rdp(poly, 0.35, True), True, {"cornerAngle": 38})
                    out.push(Object.assign(clone(o), {"type": "path", "pathMode": "bezier", "nodes": packNodes(nodes, True), "rotation": 0}))
            [s1, s2].forEach(each_poly)
            return out if out.length > 1 else None
        if crossesSegment(pts, False, a, b) < 1:
            return None
        pieces = splitOpen(pts, a, nrm)
        if pieces.length < 2:
            return None
        def map_poly(poly):
            return Object.assign(clone(o), {"type": "path", "pathMode": "bezier", "nodes": packNodes(G.pointsToNodes(G.rdp(poly, 0.35, False), False, {"cornerAngle": 38}), False), "rotation": 0})
        return pieces.map(map_poly)
    def cut_along(a, b, onlySelected):
        global selectedIndices
        history()
        def map_5(_, i):
            return i
        def keep_i_5(i):
            return not objects[i].locked and not objects[i].hidden
        targets = sel() if onlySelected and sel().length else objects.map(map_5).filter(keep_i_5)
        made = []
        cuts = 0
        def compare_x(x, y):
            return y - x
        def each_i_5(i):
            pieces = cutObject(objects[i], a, b)
            if pieces:
                objects.splice(i, 1, *pieces)
                made.push(i)
                cuts += 1
        targets.sort(compare_x).forEach(each_i_5)
        if not cuts:
            undoStack.pop()
            return toast("The line did not cross any shape")
        selectedIndices = []
        redraw()
        toast("Cut " + cuts + " shape" + ("s" if cuts > 1 else ""))
    P.cutAlong = cut_along
    def start_knife():
        if knife:
            return stopKnife()
        knife = {"a": None, "b": None}
        svg.style.cursor = "crosshair"
        toast("Knife: drag a line across the shapes to cut (Esc to stop)")
        def each_b(b):
            return b.classList.add("on")
        document.querySelectorAll("[data-knife]").forEach(each_b)
        svg.addEventListener("mousedown", knifeDown, True)
    P.startKnife = start_knife
    def stopKnife():
        knife = None
        svg.style.cursor = ""
        svg.removeEventListener("mousedown", knifeDown, True)
        drawLayerContent()
        def each_b_2(b):
            return b.classList.remove("on")
        document.querySelectorAll("[data-knife]").forEach(each_b_2)
    def knifeDown(e):
        if not knife or e.button == 2:
            return
        e.stopPropagation()
        e.preventDefault()
        a = worldFromClient(e.clientX, e.clientY)
        b = a
        def onMove(ev):
            b = worldFromClient(ev.clientX, ev.clientY)
            drawLayerContent()
            proLayer.appendChild(lineEl(a.x, a.y, b.x, b.y, "#ff2d95", {"stroke-dasharray": "6 4", "pointer-events": "none"}))
        def onUp():
            document.removeEventListener("mousemove", onMove)
            document.removeEventListener("mouseup", onUp)
            if Math.hypot(b.x - a.x, b.y - a.y) > 4 / zoomLevel:
                P.cutAlong(a, b, False)
            stopKnife()
        document.addEventListener("mousemove", onMove)
        document.addEventListener("mouseup", onUp)
    def on_keydown(e):
        if e.key == "Escape" and knife:
            stopKnife()
    document.addEventListener("keydown", on_keydown)
    # ================= artboards and canvas =================
    PRESETS = {"Icon 24": [24, 24], "Icon 512": [512, 512], "Social post 1080": [1080, 1080], "Story 1080 x 1920": [1080, 1920], "HD 1920 x 1080": [1920, 1080], "A4 (595 x 842)": [595, 842], "Letter (612 x 792)": [612, 792], "Banner 1500 x 500": [1500, 500], "Phone 390 x 844": [390, 844]}
    def add_artboard(w, h, name):
        history()
        w = Math.max(1, Math.round(w or 400))
        h = Math.max(1, Math.round(h or 300))
        def map_a(a):
            return a.x + a.w
        n = st.artboards.length
        x = Math.max(*st.artboards.map(map_a)) + 40 if n else 40
        y = 40
        if x + w > CANVAS_BOUNDS.width:
            CANVAS_BOUNDS.width = x + w + 40
        if y + h > CANVAS_BOUNDS.height:
            CANVAS_BOUNDS.height = y + h + 40
        st.artboards.push({"name": name or "Artboard " + (n + 1), "x": x if n else 40, "y": y, "w": w, "h": h})
        st.activeArtboard = st.artboards.length - 1
        refresh()
        redraw()
        syncPanel()
        applyTransform()
    P.addArtboard = add_artboard
    def artboard_from_selection():
        objs = selObjs()
        if not objs.length:
            return toast("Select something to fit an artboard around")
        b = unionBox(objs)
        pad = 20
        a = {"name": "Artboard " + (st.artboards.length + 1), "x": Math.round(b.x - pad), "y": Math.round(b.y - pad), "w": Math.round(b.w + pad * 2), "h": Math.round(b.h + pad * 2)}
        st.artboards.push(a)
        st.activeArtboard = st.artboards.length - 1
        refresh()
        syncPanel()
    P.artboardFromSelection = artboard_from_selection
    def delete_artboard():
        if st.activeArtboard < 0:
            return
        st.artboards.splice(st.activeArtboard, 1)
        st.activeArtboard = 0 if st.artboards.length else -1
        refresh()
        syncPanel()
    P.deleteArtboard = delete_artboard
    def set_canvas(w, h):
        CANVAS_BOUNDS.width = Math.max(100, Math.round(num(w, 1200)))
        CANVAS_BOUNDS.height = Math.max(100, Math.round(num(h, 800)))
        redraw()
        applyTransform()
    P.setCanvas = set_canvas
    def zoom_fit():
        global zoomLevel
        r = svg.getBoundingClientRect()
        let b
        if sel().length:
            b = unionBox(selObjs())
        elif objects.length:
            def keep_o(o):
                return not o.hidden
            b = unionBox(objects.filter(keep_o))
        else:
            b = {"x": 0, "y": 0, "w": CANVAS_BOUNDS.width, "h": CANVAS_BOUNDS.height}
        pad = 50
        z = Math.max(0.2, Math.min(5, Math.min((r.width - pad * 2) / Math.max(b.w, 1), (r.height - pad * 2) / Math.max(b.h, 1))))
        zoomLevel = z
        panOffset.x = (r.width - b.w * z) / 2 - b.x * z
        panOffset.y = (r.height - b.h * z) / 2 - b.y * z
        applyTransform()
    P.zoomFit = zoom_fit
    def zoom100_2():
        global zoomLevel
        r = svg.getBoundingClientRect()
        c = worldFromClient(r.left + r.width / 2, r.top + r.height / 2)
        zoomLevel = 1
        panOffset.x = r.width / 2 - c.x
        panOffset.y = r.height / 2 - c.y
        applyTransform()
    P.zoom100 = zoom100_2
    # ================= export =================
    def svgFor(region, onlyObjects, scale, bg):
        global objects, selectedIndices
        let text
        if onlyObjects:
            saved = objects
            savedSel = selectedIndices
            try:
                objects = onlyObjects
                selectedIndices = []
                render()
                text = cleanedExportSvg()
            finally:
                objects = saved
                selectedIndices = savedSel
                render()
        else:
            text = cleanedExportSvg()
        doc = DOMParser().parseFromString(text, "image/svg+xml")
        root = doc.documentElement
        root.setAttribute("viewBox", [region.x, region.y, region.w, region.h].join(" "))
        root.setAttribute("width", Math.round(region.w * scale))
        root.setAttribute("height", Math.round(region.h * scale))
        def each_n_3(n):
            return n.remove()
        doc.querySelectorAll("[style*=\"display: none\"], [style*=\"display:none\"]").forEach(each_n_3)
        if bg:
            r = doc.createElementNS(NS, "rect")
            r.setAttribute("x", region.x)
            r.setAttribute("y", region.y)
            r.setAttribute("width", region.w)
            r.setAttribute("height", region.h)
            r.setAttribute("fill", bg)
            root.insertBefore(r, root.querySelector("defs").nextSibling if root.querySelector("defs") else root.firstChild)
        return XMLSerializer().serializeToString(doc)
    def optimize(text):
        def replace_m(m):
            return String(round(parseFloat(m), 2))
        return text.replace(regex(r"(\d+\.\d{3,})", "g"), replace_m).replace(regex(r"\s{2,}", "g"), " ").replace(regex(r">\s+<", "g"), "><").replace(regex(r' (opacity|stroke-opacity|fill-opacity)="1"', "g"), "").replace(regex(r' transform="translate\(0, ?0\) scale\(1\)"', "g"), "")
    def pngBlob(text, w, h):
        def fn_resolve(resolve, reject):
            img = Image()
            def onload_2():
                c = document.createElement("canvas")
                c.width = Math.round(w)
                c.height = Math.round(h)
                x = c.getContext("2d")
                x.drawImage(img, 0, 0, c.width, c.height)
                def to_blob_fn_b(b):
                    return resolve(b) if b else reject(Error("The picture could not be made"))
                c.toBlob(to_blob_fn_b, "image/png")
            img.onload = onload_2
            def onerror_2():
                return reject(Error("The browser could not draw this drawing as a picture"))
            img.onerror = onerror_2
            img.src = "data:image/svg+xml;charset=utf-8," + encodeURIComponent(text)
        return Promise(fn_resolve)
    def printPdf(text, w, h):
        const win = window.open("", "_blank")
        if not win:
            return toast("Your browser blocked the pop-up. Allow pop-ups for this page, then try again.")
        win.document.write("<!doctype html><title>Inkpath PDF</title><style>@page{size:" + w + "px " + h + "px;margin:0}html,body{margin:0}svg{display:block}</style>" + text.replace(regex(r"<\?xml[^>]*\?>", ""), ""))
        win.document.close()
        def later_2():
            try:
                win.focus()
                win.print()
            except Exception as e:
                # the user can print by hand
                pass
        setTimeout(later_2, 400)
        toast("Choose \"Save as PDF\" in the print window")
    async def export_now():
        try:
            scale = num(st.exportScale, 1)
            bg = None if st.exportBg == "transparent" else ("#ffffff" if st.exportBg == "white" else st.exportBgColor)
            jobs = []
            if st.exportScope == "selection":
                objs = selObjs()
                if not objs.length:
                    return toast("Select something to export")
                b = unionBox(objs)
                pad = 4
                jobs.push({"name": "selection", "region": {"x": b.x - pad, "y": b.y - pad, "w": b.w + pad * 2, "h": b.h + pad * 2}, "only": objs.map(clone)})
            elif st.exportScope == "artboard":
                a = st.artboards[st.activeArtboard]
                if not a:
                    return toast("Add an artboard first (Pages tab)")
                jobs.push({"name": a.name, "region": {"x": a.x, "y": a.y, "w": a.w, "h": a.h}})
            elif st.exportScope == "artboards":
                if not st.artboards.length:
                    return toast("Add an artboard first (Pages tab)")
                def each_a_4(a):
                    return jobs.push({"name": a.name, "region": {"x": a.x, "y": a.y, "w": a.w, "h": a.h}})
                st.artboards.forEach(each_a_4)
            else:
                jobs.push({"name": "drawing", "region": {"x": 0, "y": 0, "w": CANVAS_BOUNDS.width, "h": CANVAS_BOUNDS.height}})
            for j in jobs:
                text0 = svgFor(j.region, j.only, scale, bg)
                safe = String(j.name or "drawing").replace(regex(r"[^\w\- ]+", "g"), "").trim().replace(regex(r"\s+", "g"), "-") or "drawing"
                if st.exportFormat == "png":
                    downloadFile(await pngBlob(text0, j.region.w * scale, j.region.h * scale), safe + ("@" + scale + "x" if scale != 1 else "") + ".png")
                elif st.exportFormat == "svg":
                    downloadFile(Blob([text0], {"type": "image/svg+xml"}), safe + ".svg")
                elif st.exportFormat == "svgmin":
                    downloadFile(Blob([optimize(text0)], {"type": "image/svg+xml"}), safe + ".min.svg")
                elif st.exportFormat == "pdf":
                    printPdf(text0, Math.round(j.region.w), Math.round(j.region.h))
            toast("Exported " + jobs.length + " file" + ("s" if jobs.length > 1 else ""))
        except Exception as e:
            console.error(e)
            toast("Export failed: " + e.message)
    P.exportNow = export_now
    P.svgFor = svgFor
    P.optimize = optimize
    # ================= layers panel =================
    lastLayerClick = {"i": -1, "t": 0}
    def startRename(i):
        o = objects[i]
        row = document.querySelector(".pro-layer-row[data-i=\"" + i + "\"]")
        nm = row and row.querySelector(".layer-name")
        if not o or not nm:
            return
        inp = el("input", "pro-rename")
        inp.value = o.name or nm.textContent.replace(regex(r'^"|"$', "g"), "")
        nm.replaceWith(inp)
        inp.focus()
        inp.select()
        finished = False
        def done(ok):
            if finished:
                return
            finished = True
            if ok and inp.value.trim():
                history()
                o.name = inp.value.trim()
            redraw()
        def onkeydown_2(ev):
            ev.stopPropagation()
            if ev.key == "Enter":
                done(True)
            elif ev.key == "Escape":
                done(False)
        inp.onkeydown = onkeydown_2
        def onblur_2():
            return done(True)
        inp.onblur = onblur_2
        def onclick_2(ev):
            return ev.stopPropagation()
        inp.onclick = onclick_2
        def ondblclick_2(ev):
            return ev.stopPropagation()
        inp.ondblclick = ondblclick_2
    def renderLayerListPro():
        list = document.getElementById("layer-list")
        if not list:
            return
        list.innerHTML = ""
        if not objects.length:
            d = el("div", "layer-empty", "No layers yet. Draw something!")
            list.appendChild(d)
            return
        dragFrom = -1
        cfor let i = objects.length - 1; i >= 0; i -= 1:
            const o = objects[i]
            const row = el("div", "layer-row pro-layer-row" + (" selected" if selectedIndices.includes(i) else "") + (" is-hidden" if o.hidden else "") + (" is-locked" if o.locked else ""))
            row.draggable = True
            eye = el("button", "layer-mini pro-lbtn", IC("eyeOff" if o.hidden else "eye", 14))
            eye.title = "Show" if o.hidden else "Hide"
            def onclick_3(e):
                global selectedIndices
                e.stopPropagation()
                history()
                o.hidden = not o.hidden
                if o.hidden:
                    def keep_x_2(x):
                        return x != i
                    selectedIndices = selectedIndices.filter(keep_x_2)
                redraw()
            eye.onclick = onclick_3
            lock = el("button", "layer-mini pro-lbtn", IC("lock" if o.locked else "unlock", 14))
            lock.title = "Unlock" if o.locked else "Lock"
            def onclick_4(e):
                e.stopPropagation()
                history()
                o.locked = not o.locked
                redraw()
            lock.onclick = onclick_4
            sw = el("span", "layer-swatch")
            sw.style.background = layerSwatchFor(o)
            row.dataset.i = i
            nm = el("span", "layer-name")
            nm.textContent = layerNameFor(o, i)
            nm.title = "Double-click to rename"
            def ondblclick_3(e):
                e.stopPropagation()
                startRename(i)
            nm.ondblclick = ondblclick_3
            up = el("button", "layer-mini", "↑")
            up.title = "Move up"
            def onclick_5(e):
                e.stopPropagation()
                moveLayerByIndex(i, "up")
            up.onclick = onclick_5
            down = el("button", "layer-mini", "↓")
            down.title = "Move down"
            def onclick_6(e):
                e.stopPropagation()
                moveLayerByIndex(i, "down")
            down.onclick = onclick_6
            del_ = el("button", "layer-mini", "✕")
            del_.title = "Delete"
            def onclick_7(e):
                e.stopPropagation()
                deleteObjectByIndex(i)
            del_.onclick = onclick_7
            def onclick_8(e):
                global selectedIndices
                # a second click on the name soon after the first is a double-click (the list is rebuilt after the first click, so the browser may not see one)
                now = Date.now()
                if e.target.classList and e.target.classList.contains("layer-name") and lastLayerClick.i == i and now - lastLayerClick.t < 500:
                    lastLayerClick = {"i": -1, "t": 0}
                    startRename(i)
                    return
                lastLayerClick = {"i": i, "t": now}
                if o.locked and not e.shiftKey:
                    selectedIndices = [i]
                elif e.shiftKey or e.metaKey or e.ctrlKey:
                    if selectedIndices.includes(i):
                        def keep_x_3(x):
                            return x != i
                        selectedIndices = selectedIndices.filter(keep_x_3)
                    else:
                        selectedIndices.push(i)
                else:
                    selectedIndices = [i]
                redraw()
            row.onclick = onclick_8
            def on_dragstart(e):
                dragFrom = i
                row.classList.add("dragging")
                try:
                    e.dataTransfer.setData("text/plain", String(i))
                    e.dataTransfer.effectAllowed = "move"
                except Exception as x:
                    # ignore
                    pass
            row.addEventListener("dragstart", on_dragstart)
            def on_dragend():
                dragFrom = -1
                row.classList.remove("dragging")
                def each_n_4(n):
                    return n.classList.remove("drop-above", "drop-below")
                list.querySelectorAll(".drop-above,.drop-below").forEach(each_n_4)
            row.addEventListener("dragend", on_dragend)
            def on_dragover(e):
                if dragFrom < 0:
                    return
                e.preventDefault()
                r = row.getBoundingClientRect()
                above = e.clientY < r.top + r.height / 2
                row.classList.toggle("drop-above", above)
                row.classList.toggle("drop-below", not above)
            row.addEventListener("dragover", on_dragover)
            def on_dragleave():
                return row.classList.remove("drop-above", "drop-below")
            row.addEventListener("dragleave", on_dragleave)
            def on_drop(e):
                global selectedIndices
                e.preventDefault()
                if dragFrom < 0 or dragFrom == i:
                    return
                r = row.getBoundingClientRect()
                above = e.clientY < r.top + r.height / 2
                # the top of the list is the front
                history()
                item = objects.splice(dragFrom, 1)[0]
                to = i
                if dragFrom < i:
                    to = i - 1
                if above:
                    to += 1
                to = Math.max(0, Math.min(objects.length, to))
                objects.splice(to, 0, item)
                selectedIndices = [to]
                dragFrom = -1
                redraw()
            row.addEventListener("drop", on_drop)
            row.appendChild(eye)
            row.appendChild(lock)
            row.appendChild(sw)
            row.appendChild(nm)
            row.appendChild(up)
            row.appendChild(down)
            row.appendChild(del_)
            list.appendChild(row)
    # ================= the Pro panel =================
    let win
    tabs = [["arrange", "Arrange"], ["view", "View"], ["path", "Path"], ["pages", "Pages"]]
    def field(label, id, value, opts):
        opts = opts or {}
        return "<label class=\"pro-f\"><span>" + label + "</span><input id=\"" + id + "\" type=\"number\" step=\"" + (opts.step or 1) + "\" value=\"" + value + "\"" + (" min=\"" + opts.min + "\"" if opts.min != undefined else "") + "></label>"
    def btn(id, icon, label, tip):
        return "<button type=\"button\" class=\"pro-b\" id=\"" + id + "\" title=\"" + (tip or label) + "\">" + IC(icon, 16) + ("<span>" + label + "</span>" if label else "") + "</button>"
    def check(id, label, on):
        return "<label class=\"pro-c\"><input type=\"checkbox\" id=\"" + id + "\"" + (" checked" if on else "") + "><span>" + label + "</span></label>"
    def selectBox(id, items, cur):
        def map_it(it):
            return "<option value=\"" + it[0] + "\"" + (" selected" if it[0] is loosely cur else "") + ">" + it[1] + "</option>"
        return "<select id=\"" + id + "\" class=\"pro-s\">" + items.map(map_it).join("") + "</select>"
    def buildWindow():
        win = el("div", "fx-window pro-window")
        win.id = "pro-window"
        win.style.display = "none"
        def map_t(t):
            return "<button type=\"button\" class=\"pro-tab\" data-tab=\"" + t[0] + "\">" + t[1] + "</button>"
        win.innerHTML = "<div class=\"fx-head pro-head\" id=\"pro-head\"><span class=\"fx-title\">Pro</span><div class=\"pro-tabs\" id=\"pro-tabs\">" + tabs.map(map_t).join("") + "</div><button type=\"button\" class=\"fx-close pro-x\" id=\"pro-close\" title=\"Close\">✕</button></div><div class=\"pro-body\" id=\"pro-body\"></div>"
        document.body.appendChild(win)
        def onclick_9():
            return P.toggle(False)
        $("#pro-close", win).onclick = onclick_9
        def each_b_3(b):
            def onclick_10():
                st.tab = b.dataset.tab
                buildBody()
            b.onclick = onclick_10
        win.querySelectorAll(".pro-tab").forEach(each_b_3)
        # drag by the head
        head = $("#pro-head", win)
        drag = None
        def on_pointerdown(e):
            if e.target.closest("button"):
                return
            drag = {"x": e.clientX - win.offsetLeft, "y": e.clientY - win.offsetTop}
            try:
                head.setPointerCapture(e.pointerId)
            except Exception as x:
                # ignore
                pass
        head.addEventListener("pointerdown", on_pointerdown)
        def on_pointermove(e):
            if not drag:
                return
            win.style.left = Math.max(0, e.clientX - drag.x) + "px"
            win.style.top = Math.max(0, e.clientY - drag.y) + "px"
            win.style.right = "auto"
        head.addEventListener("pointermove", on_pointermove)
        def on_pointerup():
            drag = None
        head.addEventListener("pointerup", on_pointerup)
        buildBody()
    def buildBody():
        body = $("#pro-body", win)
        if not body:
            return
        def each_b_4(b):
            return b.classList.toggle("on", b.dataset.tab == st.tab)
        win.querySelectorAll(".pro-tab").forEach(each_b_4)
        objs = selObjs()
        b = unionBox(objs) if objs.length else {"x": 0, "y": 0, "w": 0, "h": 0}
        one = objs[0] if objs.length == 1 else None
        h = ""
        if st.tab == "arrange":
            h += "<div class=\"pro-sec\"><div class=\"pro-cap\">Position and size</div><div class=\"pro-grid2\">" + field("X", "pro-x", round(b.x, 1)) + field("Y", "pro-y", round(b.y, 1)) + field("W", "pro-w", round(b.w, 1)) + field("H", "pro-h", round(b.h, 1)) + "</div>" + "<div class=\"pro-row\">" + field("Turn °", "pro-rot", round(parseFloat(one.rotation) or 0, 1) if one else 0) + check("pro-ratio", "Keep shape (lock ratio)", st.lockRatio) + "</div></div>" + "<div class=\"pro-sec\"><div class=\"pro-cap\">Align to " + selectBox("pro-alignto", [["selection", "the selection"], ["artboard", "the artboard"], ["canvas", "the canvas"]], st.alignTo) + "</div><div class=\"pro-btns\">" + btn("pro-al-left", "alignLeftEdge", "", "Align left edges") + btn("pro-al-center", "alignCenterH", "", "Align centers (sideways)") + btn("pro-al-right", "alignRightEdge", "", "Align right edges") + btn("pro-al-top", "alignTopEdge", "", "Align tops") + btn("pro-al-middle", "alignMiddleV", "", "Align middles (up and down)") + btn("pro-al-bottom", "alignBottomEdge", "", "Align bottoms") + "</div>" + "<div class=\"pro-btns\">" + btn("pro-dist-h", "distributeH", "Space across", "Even gaps from left to right (3 or more shapes)") + btn("pro-dist-v", "distributeV", "Space down", "Even gaps from top to bottom (3 or more shapes)") + btn("pro-flip-h", "flipHorizontal", "Flip", "Mirror left to right") + btn("pro-flip-v", "flipVertical", "Flip", "Mirror top to bottom") + "</div></div>" + "<div class=\"pro-sec\"><div class=\"pro-cap\">Clipboard and layers</div><div class=\"pro-btns\">" + btn("pro-copy", "copy", "Copy", "Copy (" + mod() + "C)") + btn("pro-cut", "cut", "Cut", "Cut (" + mod() + "X)") + btn("pro-paste", "paste", "Paste", "Paste (" + mod() + "V), Paste in place (" + mod() + "Shift V)") + btn("pro-hide", "eyeOff", "Hide", "Hide or show the selection") + btn("pro-lock", "lock", "Lock", "Lock or unlock the selection") + "</div></div>"
        elif st.tab == "view":
            h += "<div class=\"pro-sec\"><div class=\"pro-cap\">Rulers and guides</div>" + check("pro-rulers", "Show rulers", st.rulers) + check("pro-showguides", "Show guides", st.showGuides) + check("pro-snapguides", "Snap to guides", st.snapGuides) + "<div class=\"pro-row\">" + selectBox("pro-gaxis", [["x", "Vertical guide at"], ["y", "Horizontal guide at"]], "x") + "<input id=\"pro-gpos\" type=\"number\" class=\"pro-n\" value=\"0\"><button type=\"button\" class=\"pro-b\" id=\"pro-gadd\">Add</button></div>" + "<div class=\"pro-hint\">Drag from a ruler to make a guide. Drag a guide to move it, double-click to remove it.</div><div class=\"pro-btns\">" + btn("pro-gclear", "trash", "Clear all guides") + "</div></div>" + "<div class=\"pro-sec\"><div class=\"pro-cap\">Grid and snapping</div>" + check("pro-grid", "Show grid", st.grid) + check("pro-snapgrid", "Snap to grid", st.snapGrid) + check("pro-snapobj", "Smart guides (snap to other shapes)", st.snapObjects) + "<div class=\"pro-row\">" + field("Grid size", "pro-gridsize", st.gridSize, {"min": 2}) + "</div><div class=\"pro-hint\">Hold " + mod() + " while dragging to move without snapping.</div></div>" + "<div class=\"pro-sec\"><div class=\"pro-cap\">Zoom</div><div class=\"pro-btns\">" + btn("pro-fit", "maximize", "Fit everything", "Zoom to fit the selection, or the whole drawing") + btn("pro-100", "resize", "100%") + "</div></div>"
        elif st.tab == "path":
            h += "<div class=\"pro-sec\"><div class=\"pro-cap\">Simplify</div><div class=\"pro-row\">" + field("Tolerance (px)", "pro-tol", st.simplifyTol, {"step": 0.5, "min": 0.2}) + btn("pro-simplify", "sparkles", "Simplify", "Fewer nodes, almost the same shape") + "</div></div>" + "<div class=\"pro-sec\"><div class=\"pro-cap\">Nodes</div><div class=\"pro-btns\">" + btn("pro-smooth", "curve", "Smooth all", "Make every node smooth") + btn("pro-sharp", "lineTool", "Sharp all", "Remove all handles") + btn("pro-addnodes", "anchorPlus", "Add nodes", "A node in the middle of every segment") + btn("pro-reverse", "swapHorizontal", "Reverse") + "</div>" + "<div class=\"pro-btns\">" + btn("pro-join", "nodePath", "Join paths", "Join two selected open paths") + btn("pro-close2", "check", "Close path") + btn("pro-open2", "close", "Open path") + "</div><div class=\"pro-hint\">In Edit Nodes mode, double-click a line to add a node; double-click a node to remove it.</div></div>" + "<div class=\"pro-sec\"><div class=\"pro-cap\">Cut and text</div><div class=\"pro-btns\">" + btn("pro-knife", "knife", "Knife", "Drag a line across shapes to cut them in two") + btn("pro-textpath", "pencil", "Text on path", "Select one text and one path") + btn("pro-textoff", "close", "Release text") + "</div></div>" + "<div class=\"pro-sec\"><div class=\"pro-cap\">Outline and offset</div><div class=\"pro-btns\">" + btn("pro-outline", "strokeStyle", "Outline stroke", "Turn the stroke into a filled shape") + "</div><div class=\"pro-row\">" + field("Distance", "pro-offd", st.offsetDist, {"step": 1}) + selectBox("pro-offj", [["miter", "Sharp corners"], ["round", "Round corners"]], st.offsetJoin) + btn("pro-offset", "pathUnite", "Offset", "A copy of a closed shape, bigger (plus) or smaller (minus)") + "</div></div>"
        else:
            ab = st.artboards[st.activeArtboard]
            def map_a_2(a, i):
                return "<button type=\"button\" class=\"pro-art" + (" on" if i == st.activeArtboard else "") + "\" data-i=\"" + i + "\">" + (a.name or "Artboard") + " <em>" + a.w + " x " + a.h + "</em></button>"
            def map_k(k):
                return [k, k]
            h += "<div class=\"pro-sec\"><div class=\"pro-cap\">Canvas</div><div class=\"pro-row\">" + field("W", "pro-cw", CANVAS_BOUNDS.width, {"min": 100}) + field("H", "pro-ch", CANVAS_BOUNDS.height, {"min": 100}) + btn("pro-csize", "check", "Set") + "</div></div>" + "<div class=\"pro-sec\"><div class=\"pro-cap\">Artboards</div><div class=\"pro-list\">" + (st.artboards.map(map_a_2).join("") if st.artboards.length else "<div class=\"pro-hint\">No artboards yet. An artboard marks the part of the canvas you export.</div>") + "</div>" + "<div class=\"pro-row\">" + selectBox("pro-preset", Object.keys(PRESETS).map(map_k), "HD 1920 x 1080") + btn("pro-addart", "plus", "Add", "Add an artboard of that size") + "</div><div class=\"pro-btns\">" + btn("pro-artsel", "crop", "Fit to selection") + btn("pro-artdel", "trash", "Delete") + "</div>" + ("<div class=\"pro-row\"><label class=\"pro-f\"><span>Name</span><input id=\"pro-aname\" type=\"text\" value=\"" + String(ab.name).replace(regex(r'"', "g"), "&quot;") + "\"></label></div><div class=\"pro-grid2\">" + field("X", "pro-ax", ab.x) + field("Y", "pro-ay", ab.y) + field("W", "pro-aw", ab.w, {"min": 1}) + field("H", "pro-ah", ab.h, {"min": 1}) + "</div>" if ab else "") + "</div>" + "<div class=\"pro-sec\"><div class=\"pro-cap\">Export</div><div class=\"pro-row\">" + selectBox("pro-escope", [["canvas", "Whole canvas"], ["selection", "Selection"], ["artboard", "Active artboard"], ["artboards", "Every artboard"]], st.exportScope) + selectBox("pro-efmt", [["png", "PNG"], ["svg", "SVG"], ["svgmin", "SVG (smaller)"], ["pdf", "PDF (print)"]], st.exportFormat) + "</div>" + "<div class=\"pro-row\">" + selectBox("pro-escale", [["1", "1x"], ["2", "2x"], ["3", "3x"], ["4", "4x"]], String(st.exportScale)) + selectBox("pro-ebg", [["transparent", "Clear background"], ["white", "White"], ["color", "Color"]], st.exportBg) + "<input id=\"pro-ebgc\" type=\"text\" class=\"pro-n\" value=\"" + st.exportBgColor + "\" title=\"Background color\"></div>" + "<div class=\"pro-btns\">" + btn("pro-export", "export", "Export", "Make the file") + "</div></div>"
        body.innerHTML = h
        wireBody(body)
    def mod():
        return "⌘" if regex(r"Mac|iPhone|iPad", "").test(navigator.platform) else "Ctrl+"
    def wireBody(body):
        def on(id, ev, fn):
            n = $("#" + id, body)
            if n:
                n.addEventListener(ev, fn)
        def click(id, fn):
            return on(id, "click", fn)
        def stop(e):
            return e.stopPropagation()
        def each_n_5(n):
            def on_keydown_2(e):
                stop(e)
                if e.key == "Enter":
                    n.blur()
            return n.addEventListener("keydown", on_keydown_2)
        body.querySelectorAll("input[type=number],input[type=text]").forEach(each_n_5)
        def each_f(f):
            def on_fn(e):
                return P.setBox(f, e.target.value)
            return on("pro-" + f, "change", on_fn)
        ["x", "y", "w", "h"].forEach(each_f)
        def on_fn_2(e):
            return P.setBox("rotation", e.target.value)
        on("pro-rot", "change", on_fn_2)
        def on_fn_3(e):
            st.lockRatio = e.target.checked
        on("pro-ratio", "change", on_fn_3)
        def on_fn_4(e):
            st.alignTo = e.target.value
        on("pro-alignto", "change", on_fn_4)
        def each_k_2(k):
            def click_fn():
                return P.align(k)
            return click("pro-al-" + k, click_fn)
        ["left", "center", "right", "top", "middle", "bottom"].forEach(each_k_2)
        def click_fn_2():
            return P.distribute("h")
        click("pro-dist-h", click_fn_2)
        def click_fn_3():
            return P.distribute("v")
        click("pro-dist-v", click_fn_3)
        def click_fn_4():
            return P.flip("h")
        click("pro-flip-h", click_fn_4)
        def click_fn_5():
            return P.flip("v")
        click("pro-flip-v", click_fn_5)
        def click_fn_6():
            return P.copy(False)
        click("pro-copy", click_fn_6)
        def click_fn_7():
            return P.copy(True)
        click("pro-cut", click_fn_7)
        def click_fn_e(e):
            return P.paste(e.shiftKey)
        click("pro-paste", click_fn_e)
        click("pro-hide", P.toggleHide)
        click("pro-lock", P.toggleLock)
        def on_fn_5(e):
            st.rulers = e.target.checked
            refresh()
        on("pro-rulers", "change", on_fn_5)
        def on_fn_6(e):
            st.showGuides = e.target.checked
            refresh()
        on("pro-showguides", "change", on_fn_6)
        def on_fn_7(e):
            st.snapGuides = e.target.checked
        on("pro-snapguides", "change", on_fn_7)
        def on_fn_8(e):
            st.grid = e.target.checked
            refresh()
        on("pro-grid", "change", on_fn_8)
        def on_fn_9(e):
            st.snapGrid = e.target.checked
            if st.snapGrid and not st.grid:
                st.grid = True
                refresh()
                buildBody()
        on("pro-snapgrid", "change", on_fn_9)
        def on_fn_10(e):
            st.snapObjects = e.target.checked
        on("pro-snapobj", "change", on_fn_10)
        def on_fn_11(e):
            st.gridSize = Math.max(2, num(e.target.value, 20))
            refresh()
        on("pro-gridsize", "change", on_fn_11)
        def click_fn_8():
            ax = $("#pro-gaxis", body).value
            pos = num($("#pro-gpos", body).value, 0)
            st.guides.push({"axis": ax, "pos": pos})
            st.showGuides = True
            refresh()
        click("pro-gadd", click_fn_8)
        def click_fn_9():
            st.guides = []
            refresh()
        click("pro-gclear", click_fn_9)
        click("pro-fit", P.zoomFit)
        click("pro-100", P.zoom100)
        def on_fn_12(e):
            st.simplifyTol = Math.max(0.2, num(e.target.value, 2))
        on("pro-tol", "change", on_fn_12)
        click("pro-simplify", P.simplify)
        click("pro-smooth", P.smooth)
        click("pro-sharp", P.sharp)
        click("pro-addnodes", P.addNodes)
        click("pro-reverse", P.reverse)
        click("pro-join", P.join)
        click("pro-close2", P.closePath)
        click("pro-open2", P.openPath)
        click("pro-outline", P.outlineStroke)
        click("pro-knife", P.startKnife)
        click("pro-textpath", P.textOnPath)
        click("pro-textoff", P.textOffPath)
        def on_fn_13(e):
            st.offsetDist = num(e.target.value, 8)
        on("pro-offd", "change", on_fn_13)
        def on_fn_14(e):
            st.offsetJoin = e.target.value
        on("pro-offj", "change", on_fn_14)
        click("pro-offset", P.offset)
        def click_fn_10():
            return P.setCanvas($("#pro-cw", body).value, $("#pro-ch", body).value)
        click("pro-csize", click_fn_10)
        def each_b_5(b):
            def on_click():
                st.activeArtboard = +b.dataset.i
                refresh()
                buildBody()
            return b.addEventListener("click", on_click)
        body.querySelectorAll(".pro-art").forEach(each_b_5)
        def click_fn_11():
            k = $("#pro-preset", body).value
            p = PRESETS[k]
            P.addArtboard(p[0], p[1], k.replace(regex(r" \(.*\)| \d.*$", ""), "") + " " + (st.artboards.length + 1))
            buildBody()
        click("pro-addart", click_fn_11)
        def click_fn_12():
            P.artboardFromSelection()
            buildBody()
        click("pro-artsel", click_fn_12)
        def click_fn_13():
            P.deleteArtboard()
            buildBody()
        click("pro-artdel", click_fn_13)
        def each([id, k]):
            def on_fn_15(e):
                a = st.artboards[st.activeArtboard]
                if a:
                    a[k] = Math.max(1 if k == "w" or k == "h" else -1e5, num(e.target.value))
                    refresh()
            return on("pro-" + id, "change", on_fn_15)
        [["ax", "x"], ["ay", "y"], ["aw", "w"], ["ah", "h"]].forEach(each)
        def on_fn_16(e):
            a = st.artboards[st.activeArtboard]
            if a:
                a.name = e.target.value or "Artboard"
                refresh()
                buildBody()
        on("pro-aname", "change", on_fn_16)
        def on_fn_17(e):
            st.exportScope = e.target.value
        on("pro-escope", "change", on_fn_17)
        def on_fn_18(e):
            st.exportFormat = e.target.value
        on("pro-efmt", "change", on_fn_18)
        def on_fn_19(e):
            st.exportScale = num(e.target.value, 1)
        on("pro-escale", "change", on_fn_19)
        def on_fn_20(e):
            st.exportBg = e.target.value
        on("pro-ebg", "change", on_fn_20)
        def on_fn_21(e):
            st.exportBgColor = e.target.value or "#ffffff"
            st.exportBg = "color"
        on("pro-ebgc", "change", on_fn_21)
        click("pro-export", P.exportNow)
    def syncPanel():
        if not win or win.style.display == "none":
            return
        # only the numbers that follow the selection are refreshed, so typing is never interrupted
        if st.tab == "arrange" and document.activeElement and not win.contains(document.activeElement):
            buildBody()
        elif st.tab == "pages" or st.tab == "path" or st.tab == "view":
            # these do not depend on the selection
            pass
    def refresh():
        try:
            drawGrid()
            drawLayerContent()
            drawRulers()
        except Exception as e:
            console.error(e)
    P.refresh = refresh
    def toggle_2(force):
        if not win:
            buildWindow()
        show = win.style.display == "none" if force == undefined else not not force
        win.style.display = "" if show else "none"
        if show:
            buildBody()
        def each_b_6(b):
            return b.classList.toggle("active", show)
        document.querySelectorAll("[data-pro-toggle]").forEach(each_b_6)
    P.toggle = toggle_2
    def open_tab(t):
        st.tab = t
        if not win:
            buildWindow()
        P.toggle(True)
        buildBody()
    P.openTab = open_tab
    # ================= keyboard =================
    TOOL_KEYS = {"v": "select", "a": "node", "p": "bezier", "t": "text", "r": "rect", "o": "ellipse", "c": "circle", "l": "line", "y": "polygon", "g": "gradient", "e": "eraser", "i": "eyedropper", "z": "zoom"}
    SHORTCUTS = [["Tools", [["V", "Select"], ["A", "Edit nodes"], ["P", "Pen"], ["T", "Text"], ["R", "Rectangle"], ["O", "Ellipse"], ["C", "Circle"], ["L", "Line"], ["Y", "Polygon or star"], ["G", "Gradient (drag its handles; Shift snaps)"], ["E", "Eraser"], ["I", "Eyedropper"], ["Z", "Zoom"]]], ["Edit", [["⌘ Z / ⇧⌘ Z", "Undo and redo"], ["⌘ C / ⌘ X / ⌘ V", "Copy, cut, paste"], ["⇧⌘ V", "Paste in place"], ["⌘ D", "Duplicate"], ["⌘ A", "Select all"], ["Delete", "Delete"], ["Arrows", "Nudge 1 px (Shift: 10 px)"], ["Esc", "Close menus"]]], ["Arrange", [["⌘ ]  /  ⌘ [", "Forward and backward"], ["⇧⌘ ]  /  ⇧⌘ [", "To front and to back"], ["⇧⌘ H", "Hide the selection"], ["⇧⌘ L", "Lock the selection"], ["⌥⌘ H", "Show everything"]]], ["View", [["⌘ '", "Show or hide the grid"], ["⇧⌘ R", "Show or hide the rulers"], ["⇧⌘ 9", "Fit everything on screen"], ["⇧⌘ 1", "Zoom to 100%"], ["Hold ⌘", "Move without snapping"]]], ["Boolean and path", [["⌘ +", "Union"], ["⌘ −", "Subtract"], ["⇧⌘ I / X", "Intersect, exclude"], ["⇧⌘ M / C", "Clip, mask"], ["⇧⌘ P", "Convert to path"], ["⇧⌘ O", "Outline stroke"], ["⇧⌘ S", "Simplify path"], ["⇧⌘ J", "Join two paths"], ["⇧⌘ K", "Knife"]]], ["Pro panel", [["⌥ P", "Open or close the Pro tools"], ["?", "This list"]]]]
    def showShortcuts():
        o = $("#pro-keys")
        if o:
            o.remove()
            return
        o = el("div")
        o.id = "pro-keys"
        m = regex(r"Mac|iPhone|iPad", "").test(navigator.platform)
        def fix(s):
            return s if m else s.replace(regex(r"⇧⌘ ?", "g"), "Ctrl+Shift+").replace(regex(r"⌥⌘ ?", "g"), "Ctrl+Alt+").replace(regex(r"⌘ ?", "g"), "Ctrl+").replace(regex(r"⌥ ?", "g"), "Alt+")
        def map_s(s):
            def map_r_5(r):
                return "<p><kbd>" + fix(r[0]) + "</kbd><span>" + r[1] + "</span></p>"
            return "<div><h4>" + s[0] + "</h4>" + s[1].map(map_r_5).join("") + "</div>"
        o.innerHTML = "<div class=\"pro-keys-box\"><div class=\"pro-keys-h\"><b>Keyboard shortcuts</b><button type=\"button\" id=\"pro-keys-x\">✕</button></div><div class=\"pro-keys-grid\">" + SHORTCUTS.map(map_s).join("") + "</div></div>"
        document.body.appendChild(o)
        def on_click_2(e):
            if e.target == o or e.target.id == "pro-keys-x":
                o.remove()
        o.addEventListener("click", on_click_2)
    P.shortcuts = showShortcuts
    def installKeys():
        def on_keydown_3(e):
            t = e.target
            tag = t and t.tagName
            typing = tag == "TEXTAREA" or t and t.isContentEditable or tag == "SELECT" or tag == "INPUT" and regex(r"^(text|number|search|password|url|email|tel)$", "").test(String(t.type or "").toLowerCase())
            if typing:
                return
            meta = e.metaKey or e.ctrlKey
            k = (e.key or "").toLowerCase()
            code = e.code
            if e.key == "?" or e.code == "Slash" and e.shiftKey and not meta or e.key == "/" and meta:
                e.preventDefault()
                showShortcuts()
                return
            if e.key == "Escape":
                o = $("#pro-keys")
                if o:
                    o.remove()
                return
            if e.altKey and not meta and code == "KeyP":
                e.preventDefault()
                P.toggle()
                return
            if meta and not e.shiftKey and not e.altKey:
                if k == "c":
                    e.preventDefault()
                    P.copy(False)
                    return
                if k == "x":
                    e.preventDefault()
                    P.copy(True)
                    return
                if k == "v":
                    e.preventDefault()
                    P.paste(False)
                    return
                if k == "a":
                    e.preventDefault()
                    P.selectAll()
                    return
                if k == "'":
                    e.preventDefault()
                    st.grid = not st.grid
                    refresh()
                    return
                if code == "BracketRight":
                    e.preventDefault()
                    moveLayer("up")
                    return
                if code == "BracketLeft":
                    e.preventDefault()
                    moveLayer("down")
                    return
            if meta and e.shiftKey:
                if k == "v":
                    e.preventDefault()
                    P.paste(True)
                    return
                if code == "BracketRight":
                    e.preventDefault()
                    moveLayer("top")
                    return
                if code == "BracketLeft":
                    e.preventDefault()
                    moveLayer("bottom")
                    return
                if k == "h":
                    e.preventDefault()
                    P.toggleHide()
                    return
                if k == "l":
                    e.preventDefault()
                    P.toggleLock()
                    return
                if k == "r":
                    e.preventDefault()
                    st.rulers = not st.rulers
                    refresh()
                    return
                if k == "o":
                    e.preventDefault()
                    P.outlineStroke()
                    return
                if k == "s":
                    e.preventDefault()
                    P.simplify()
                    return
                if k == "j":
                    e.preventDefault()
                    P.join()
                    return
                if k == "k":
                    e.preventDefault()
                    P.startKnife()
                    return
                if code == "Digit9" or k == "(":
                    e.preventDefault()
                    P.zoomFit()
                    return
                if code == "Digit1" or k == "!":
                    e.preventDefault()
                    P.zoom100()
                    return
            if meta and e.altKey and k == "h":
                e.preventDefault()
                P.showAll()
                return
            if not meta and not e.altKey and not e.shiftKey and TOOL_KEYS[k] and document.getElementById("btn-" + TOOL_KEYS[k]) or not meta and not e.altKey and not e.shiftKey and k == "v":
                tool = TOOL_KEYS[k]
                if tool and typeof(setTool) == "function":
                    e.preventDefault()
                    setTool(tool)
        document.addEventListener("keydown", on_keydown_3)
    # ================= start =================
    def addEntryPoints():
        # classic layout: a button in the toolbar next to Filters; Nova: the dock calls inkpathPro.toggle()
        wrap = $("#fx-btn") and $("#fx-btn").parentElement
        if wrap and not $("#pro-btn"):
            w = el("div", "ops-wrap")
            b = el("button", "action-btn", "Pro ▾")
            b.id = "pro-btn"
            b.setAttribute("data-pro-toggle", "")
            b.title = "Rulers, guides, align, path tools, artboards and export (Alt+P)"
            def onclick_11(e):
                e.stopPropagation()
                P.toggle()
            b.onclick = onclick_11
            w.appendChild(b)
            wrap.parentElement.insertBefore(w, wrap.nextSibling)
            k = el("button", "action-btn", "?")
            k.title = "Keyboard shortcuts"
            def onclick_12(e):
                e.stopPropagation()
                showShortcuts()
            k.onclick = onclick_12
            w.appendChild(k)
    def init():
        try:
            installHooks()
            installKeys()
            installNodeAdd()
            ensureLayers()
            ensureRulers()
            addEntryPoints()
            setLayerTransform()
            drawGrid()
            drawLayerContent()
            drawRulers()
            renderLayerListPro()
            if not document.getElementById("pro-window"):
                buildWindow()
            def on_resize_2():
                return setTimeout(drawRulers, 50)
            window.addEventListener("resize", on_resize_2)
            def fn_10():
                return drawRulers()
            ResizeObserver(fn_10).observe($(".canvas-frame") or document.body)
        except Exception as e:
            console.error("Inkpath Pro could not start", e)
    if document.readyState == "loading":
        document.addEventListener("DOMContentLoaded", init)
    else:
        init()
fn_pse1()
