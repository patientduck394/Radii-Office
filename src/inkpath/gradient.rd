# radix: js
# =====================================================================
# Inkpath Gradient tool (G)!
# Pick a shape, press G (or the Gradient tool), and its gradient shows up on the canvas as handles you can drag:
# - a linear gradient has a start square, an end circle and a diamond for every color stop on the line between them
# - a radial gradient has a center, a width handle and a height handle, with its stops on the width line
# - drag a handle to move it, drag the line itself to move the whole gradient, double-click the line to add a stop,
# Delete removes the selected stop, drag on the shape to draw a brand new gradient
# - Shift while dragging: the angle snaps (15 degree steps), a moved gradient keeps to one direction, a radial one stays a circle, a stop snaps to tenths
# - the handles can go past the shape (the 100% limit does not exist here): the colors just keep going, like in Inkscape
# The gradient is saved on the shape as fillLine (linear: two points in fractions of the shape's box, which can be below 0 or above 1)
# or fillRadial (center and radii, the same way). app.js paints it (applyFillGradient).
# =====================================================================
def fn_7i3c():
    use strict
    if typeof(svg) == "undefined" or typeof(objects) == "undefined" or typeof(render) != "function":
        return
    NS = "http://www.w3.org/2000/svg"
    layer = None
    drag = None
    createDrag = None
    def el(tag, attrs):
        e = document.createElementNS(NS, tag)
        def each_k(k):
            return e.setAttribute(k, attrs[k])
        Object.keys(attrs or {}).forEach(each_k)
        return e
    def ensureLayer():
        if layer and layer.isConnected:
            return layer
        layer = el("g", {"id": "gradient-layer"})
        svg.appendChild(layer)
        setLayerTransform()
        return layer
    def setLayerTransform():
        if layer:
            layer.setAttribute("transform", "translate(" + panOffset.x + ", " + panOffset.y + ") scale(" + zoomLevel + ")")
    def active():
        return currentTool == "gradient"
    def toast(msg):
        t = document.getElementById("pro-toast")
        if not t:
            t = document.createElement("div")
            t.id = "pro-toast"
            document.body.appendChild(t)
        t.textContent = msg
        t.classList.add("show")
        clearTimeout(t._h)
        def later():
            return t.classList.remove("show")
        t._h = setTimeout(later, 2600)
    # ---------- the shape being edited, and the box its gradient is measured in ----------
    def current():
        if selectedIndices.length != 1:
            return None
        idx = selectedIndices[0]
        top = objects[idx]
        if not top or top.hidden or top.locked:
            return None
        o = paintTarget(top)
        if not o or o.type == "boolean" or o.type == "group" or o.type == "mask" or o.type == "line":
            return None
        return {"idx": idx, "o": o}
    # the box SVG itself uses for the gradient: the drawn shape's own box (without its stroke)
    def boxOf(idx, o):
        e = drawLayer.querySelector(".shape-element[data-idx=\"" + idx + "\"]")
        if e and e.getBBox:
            try:
                const b = e.getBBox()
                if b.width > 0 or b.height > 0:
                    return {"x": b.x, "y": b.y, "w": Math.max(b.width, 0.001), "h": Math.max(b.height, 0.001)}
            except Exception as err:
                # fall through
                pass
        const b = shapeBBox(o)
        return {"x": b.x, "y": b.y, "w": Math.max(b.w, 0.001), "h": Math.max(b.h, 0.001)}
    def frameOf(c):
        return {"box": boxOf(c.idx, c.o), "rot": parseFloat(c.o.rotation) or 0, "pivot": getCenter(c.o)}
    def toWorld(f, fx, fy):
        p = {"x": f.box.x + fx * f.box.w, "y": f.box.y + fy * f.box.h}
        return rotPt(p, f.rot, f.pivot) if f.rot else p
    def toFrac(f, p):
        q = rotPt(p, -f.rot, f.pivot) if f.rot else p
        return {"x": (q.x - f.box.x) / f.box.w, "y": (q.y - f.box.y) / f.box.h}
    # ---------- the gradient of a shape as numbers ----------
    def lineOf(o):
        if o.fillLine and [o.fillLine.x1, o.fillLine.y1, o.fillLine.x2, o.fillLine.y2].every(isFinite):
            return o.fillLine
        return linearGradientVector(o.fillAngle, o.fillScale)
    def radialOf(o):
        r = o.fillRadial or {}
        def n(v, d):
            return parseFloat(v) if isFinite(parseFloat(v)) else d
        return {"cx": n(r.cx, 0.5), "cy": n(r.cy, 0.5), "rx": Math.max(0.001, n(r.rx, 0.5)), "ry": Math.max(0.001, n(r.ry, 0.5))}
    def setLine(o, L):
        def r(v):
            return Math.round(v * 10000) / 10000
        o.fillLine = {"x1": r(L.x1), "y1": r(L.y1), "x2": r(L.x2), "y2": r(L.y2)}
        o.fillAngle = Math.round((Math.atan2(L.y2 - L.y1, L.x2 - L.x1) * 180 / Math.PI % 360 + 360) % 360)
    def setRadial(o, R):
        def r(v):
            return Math.round(v * 10000) / 10000
        o.fillRadial = {"cx": r(R.cx), "cy": r(R.cy), "rx": r(Math.max(0.001, R.rx)), "ry": r(Math.max(0.001, R.ry))}
    # a shape without a gradient yet gets one made from its colors
    def makeGradient(o, type):
        o.fillType = type
        if type == "linear" and not o.fillLine:
            setLine(o, linearGradientVector(o.fillAngle, o.fillScale))
        getFillStops(o)
    # ---------- drawing the handles ----------
    def drawHandles():
        ensureLayer()
        layer.innerHTML = ""
        setLayerTransform()
        if not active():
            return
        c = current()
        if not c:
            return
        o = c.o
        if o.fillType != "linear" and o.fillType != "radial":
            return
        f = frameOf(c)
        z = zoomLevel or 1
        stops = getFillStops(o)
        sel = selectedFillStopIdx(c.idx)
        R1 = 6 / z
        sw = 1.6 / z
        def mk(kind, p, shape, fill, extra):
            def map_q(q):
                return q.join(",")
            h = el("rect", {"x": p.x - R1, "y": p.y - R1, "width": R1 * 2, "height": R1 * 2, "rx": 1.5 / z}) if shape == "sq" else (el("polygon", {"points": [[p.x, p.y - R1 * 1.25], [p.x + R1 * 1.25, p.y], [p.x, p.y + R1 * 1.25], [p.x - R1 * 1.25, p.y]].map(map_q).join(" ")}) if shape == "dia" else el("circle", {"cx": p.x, "cy": p.y, "r": R1}))
            h.setAttribute("fill", fill)
            h.setAttribute("stroke", "#ff2d95" if extra and extra.sel else "#1d1d2b")
            h.setAttribute("stroke-width", sw * 1.8 if extra and extra.sel else sw)
            h.style.cursor = "grab"
            h.setAttribute("class", "gr-handle")
            def on_mousedown(e):
                return down(e, kind, extra)
            h.addEventListener("mousedown", on_mousedown)
            layer.appendChild(h)
            return h
        def stopColor(s):
            st = stopStyle(s.c, activePrimaryColor)
            return st.color
        # the stop whose color the Color panel is editing
        def pickStop(i):
            fillStopSel[c.idx] = i
        if o.fillType == "linear":
            L = lineOf(o)
            p1 = toWorld(f, L.x1, L.y1)
            p2 = toWorld(f, L.x2, L.y2)
            layer.appendChild(el("line", {"x1": p1.x, "y1": p1.y, "x2": p2.x, "y2": p2.y, "stroke": "#ffffff", "stroke-width": 3.4 / z, "pointer-events": "none", "opacity": 0.9}))
            layer.appendChild(el("line", {"x1": p1.x, "y1": p1.y, "x2": p2.x, "y2": p2.y, "stroke": "#1d1d2b", "stroke-width": 1.2 / z, "pointer-events": "none"}))
            const hit = el("line", {"x1": p1.x, "y1": p1.y, "x2": p2.x, "y2": p2.y, "stroke": "rgba(0,0,0,0)", "stroke-width": 12 / z})
            hit.style.cursor = "move"
            def on_mousedown_2(e):
                return down(e, "line", {})
            hit.addEventListener("mousedown", on_mousedown_2)
            layer.appendChild(hit)
            def reduce_a(a, s, i):
                return i if s.o < stops[a].o else a
            def reduce_a_2(a, s, i):
                return i if s.o > stops[a].o else a
            const lo = stops.reduce(reduce_a, 0)
            const hi = stops.reduce(reduce_a_2, 0)
            def each_s(s, i):
                if i == lo or i == hi:
                    return
                def pick_2():
                    return pickStop(i)
                mk("stop", {"x": p1.x + (p2.x - p1.x) * s.o, "y": p1.y + (p2.y - p1.y) * s.o}, "dia", stopColor(s), {"stop": s, "sel": i == sel, "pick": pick_2})
            stops.forEach(each_s)
            def pick_3():
                return pickStop(lo)
            mk("end1", p1, "sq", stopColor(stops[lo]), {"stop": stops[lo], "sel": lo == sel, "pick": pick_3})
            def pick_4():
                return pickStop(hi)
            mk("end2", p2, "circ", stopColor(stops[hi]), {"stop": stops[hi], "sel": hi == sel, "pick": pick_4})
        else:
            R = radialOf(o)
            cW = toWorld(f, R.cx, R.cy)
            xW = toWorld(f, R.cx + R.rx, R.cy)
            yW = toWorld(f, R.cx, R.cy - R.ry)
            ring = el("ellipse", {"cx": 0, "cy": 0, "rx": R.rx * f.box.w, "ry": R.ry * f.box.h, "fill": "none", "stroke": "#1d1d2b", "stroke-width": 1.2 / z, "stroke-dasharray": 5 / z + " " + 4 / z, "pointer-events": "none"})
            lx = f.box.x + R.cx * f.box.w
            ly = f.box.y + R.cy * f.box.h
            ring.setAttribute("transform", "translate(" + lx + " " + ly + ")" + (" rotate(" + f.rot + " " + (f.pivot.x - lx) + " " + (f.pivot.y - ly) + ")" if f.rot else ""))
            layer.appendChild(ring)
            layer.appendChild(el("line", {"x1": cW.x, "y1": cW.y, "x2": xW.x, "y2": xW.y, "stroke": "#ffffff", "stroke-width": 3.4 / z, "pointer-events": "none", "opacity": 0.9}))
            layer.appendChild(el("line", {"x1": cW.x, "y1": cW.y, "x2": xW.x, "y2": xW.y, "stroke": "#1d1d2b", "stroke-width": 1.2 / z, "pointer-events": "none"}))
            const hit = el("line", {"x1": cW.x, "y1": cW.y, "x2": xW.x, "y2": xW.y, "stroke": "rgba(0,0,0,0)", "stroke-width": 12 / z})
            hit.style.cursor = "copy"
            def on_mousedown_3(e):
                return down(e, "rline", {})
            hit.addEventListener("mousedown", on_mousedown_3)
            layer.appendChild(hit)
            def reduce_a_3(a, s, i):
                return i if s.o < stops[a].o else a
            def reduce_a_4(a, s, i):
                return i if s.o > stops[a].o else a
            const lo = stops.reduce(reduce_a_3, 0)
            const hi = stops.reduce(reduce_a_4, 0)
            def each_s_2(s, i):
                if i == lo or i == hi:
                    return
                def pick_5():
                    return pickStop(i)
                mk("stop", {"x": cW.x + (xW.x - cW.x) * s.o, "y": cW.y + (xW.y - cW.y) * s.o}, "dia", stopColor(s), {"stop": s, "sel": i == sel, "pick": pick_5})
            stops.forEach(each_s_2)
            mk("ry", yW, "circ", "#ffffff", {})
            def pick_6():
                return pickStop(hi)
            mk("rx", xW, "sq", stopColor(stops[hi]), {"stop": stops[hi], "sel": hi == sel, "pick": pick_6})
            def pick_7():
                return pickStop(lo)
            mk("center", cW, "circ", stopColor(stops[lo]), {"stop": stops[lo], "sel": lo == sel, "pick": pick_7})
    # ---------- dragging ----------
    def snap15(dx, dy):
        L = Math.hypot(dx, dy)
        a = Math.round(Math.atan2(dy, dx) / (Math.PI / 12)) * (Math.PI / 12)
        return {"x": Math.cos(a) * L, "y": Math.sin(a) * L}
    lastLine = None
    # (the handles are redrawn after every click, so a double-click on the line is spotted here, not with dblclick)
    def down(e, kind, extra):
        if e.button == 2 or not active():
            return
        c = current()
        if not c:
            return
        e.stopPropagation()
        e.preventDefault()
        if kind == "line" or kind == "rline":
            now = Date.now()
            dbl = lastLine and now - lastLine.t < 420 and Math.hypot(e.clientX - lastLine.x, e.clientY - lastLine.y) < 6
            lastLine = {"t": now, "x": e.clientX, "y": e.clientY}
            if dbl:
                lastLine = None
                addStopOnLine(e, c)
                return
            if kind == "rline":
                return
        pushHistory(True)
        if extra and extra.pick:
            extra.pick()
            try:
                syncInspector()
            except Exception as err:
                # ignore
                pass
        f = frameOf(c)
        drag = {"kind": kind, "c": c, "f": f, "extra": extra or {}, "start": toFrac(f, getMousePos(e)), "line0": Object.assign({}, lineOf(c.o)), "rad0": radialOf(c.o), "moved": False}
        window.addEventListener("mousemove", move, True)
        window.addEventListener("mouseup", up, True)
        render()
    def move(e):
        if not drag:
            return
        e.stopImmediatePropagation()
        e.preventDefault()
        js(r"""const { c, f, kind } = drag, o = c.o;""")
        declare c, f, kind, o
        m = getMousePos(e)
        mf = toFrac(f, m)
        drag.moved = True
        W = f.box.w
        H = f.box.h
        if kind == "end1" or kind == "end2":
            const L = drag.line0
            fixed = {"x": L.x2, "y": L.y2} if kind == "end1" else {"x": L.x1, "y": L.y1}
            p = mf
            if e.shiftKey:
                # the angle snaps in 15 degree steps (measured on the page, not in the shape's box)
                fw = toWorld(f, fixed.x, fixed.y)
                const s = snap15(m.x - fw.x, m.y - fw.y)
                p = toFrac(f, {"x": fw.x + s.x, "y": fw.y + s.y})
            setLine(o, {"x1": p.x, "y1": p.y, "x2": L.x2, "y2": L.y2} if kind == "end1" else {"x1": L.x1, "y1": L.y1, "x2": p.x, "y2": p.y})
        elif kind == "line":
            let dx = mf.x - drag.start.x
            let dy = mf.y - drag.start.y
            if e.shiftKey:
                if Math.abs(dx * W) >= Math.abs(dy * H):
                    dy = 0
                else:
                    dx = 0
            const L = drag.line0
            setLine(o, {"x1": L.x1 + dx, "y1": L.y1 + dy, "x2": L.x2 + dx, "y2": L.y2 + dy})
        elif kind == "stop":
            let p1
            let p2
            if o.fillType == "linear":
                const L = lineOf(o)
                p1 = toWorld(f, L.x1, L.y1)
                p2 = toWorld(f, L.x2, L.y2)
            else:
                const R = radialOf(o)
                p1 = toWorld(f, R.cx, R.cy)
                p2 = toWorld(f, R.cx + R.rx, R.cy)
            vx = p2.x - p1.x
            vy = p2.y - p1.y
            len2 = vx * vx + vy * vy or 1
            t = ((m.x - p1.x) * vx + (m.y - p1.y) * vy) / len2
            t = Math.max(0, Math.min(1, t))
            if e.shiftKey:
                t = Math.round(t * 10) / 10
            const s = drag.extra.stop
            s.o = Math.round(t * 1000) / 1000
            getFillStops(o)
            # (sorts them again; the stop keeps its place in the Color panel)
            fillStopSel[c.idx] = o.fillStops.indexOf(s)
            mirrorFillStops(o)
        elif kind == "center":
            let dx = mf.x - drag.start.x
            let dy = mf.y - drag.start.y
            if e.shiftKey:
                if Math.abs(dx * W) >= Math.abs(dy * H):
                    dy = 0
                else:
                    dx = 0
            const R = drag.rad0
            setRadial(o, {"cx": R.cx + dx, "cy": R.cy + dy, "rx": R.rx, "ry": R.ry})
        elif kind == "rx" or kind == "ry":
            const R = drag.rad0
            rx = R.rx
            ry = R.ry
            if kind == "rx":
                rx = Math.max(0.001, Math.abs(mf.x - R.cx))
                if e.shiftKey:
                    ry = rx * W / H
            else:
                ry = Math.max(0.001, Math.abs(mf.y - R.cy))
                if e.shiftKey:
                    rx = ry * H / W
            setRadial(o, {"cx": R.cx, "cy": R.cy, "rx": rx, "ry": ry})
        render()
    def up(e):
        if not drag:
            return
        e.stopImmediatePropagation()
        window.removeEventListener("mousemove", move, True)
        window.removeEventListener("mouseup", up, True)
        drag = None
        try:
            syncInspector()
        except Exception as err:
            # ignore
            pass
        render()
    def addStopOnLine(e, c):
        f = frameOf(c)
        let p1
        let p2
        if c.o.fillType == "linear":
            L = lineOf(c.o)
            p1 = toWorld(f, L.x1, L.y1)
            p2 = toWorld(f, L.x2, L.y2)
        else:
            R = radialOf(c.o)
            p1 = toWorld(f, R.cx, R.cy)
            p2 = toWorld(f, R.cx + R.rx, R.cy)
        m = getMousePos(e)
        vx = p2.x - p1.x
        vy = p2.y - p1.y
        t = Math.max(0.001, Math.min(0.999, ((m.x - p1.x) * vx + (m.y - p1.y) * vy) / (vx * vx + vy * vy or 1)))
        pushHistory(True)
        stops = getFillStops(c.o)
        col = sampleGradientAt(stops, t)
        s = {"o": Math.round(t * 1000) / 1000, "c": col}
        stops.push(s)
        getFillStops(c.o)
        fillStopSel[c.idx] = c.o.fillStops.indexOf(s)
        mirrorFillStops(c.o)
        try:
            syncInspector()
        except Exception as err:
            # ignore
            pass
        render()
    # ---------- the canvas: pick a shape, or draw a new gradient by dragging on it ----------
    def on_mousedown_4(e):
        global selectedIndices
        if not active() or e.button != 0 or not svg.contains(e.target):
            return
        if layer and layer.contains(e.target):
            return
        # (a handle: it handles itself)
        shapeEl = e.target.closest(".shape-element") if e.target.closest else None
        idx = +shapeEl.dataset.idx if shapeEl else -1
        e.stopImmediatePropagation()
        e.preventDefault()
        if idx >= 0 and objects[idx] and not objects[idx].locked:
            if not (selectedIndices.length == 1 and selectedIndices[0] == idx):
                selectedIndices = [idx]
                render()
                try:
                    syncInspector()
                except Exception as err:
                    # ignore
                    pass
            c = current()
            if c:
                createDrag = {"c": c, "f": frameOf(c), "start": getMousePos(e), "made": False}
                window.addEventListener("mousemove", moveCreate, True)
                window.addEventListener("mouseup", upCreate, True)
        elif not shapeEl:
            selectedIndices = []
            render()
            try:
                syncInspector()
            except Exception as err:
                # ignore
                pass
    window.addEventListener("mousedown", on_mousedown_4, True)
    def moveCreate(e):
        if not createDrag:
            return
        e.stopImmediatePropagation()
        e.preventDefault()
        m = getMousePos(e)
        d = createDrag
        if not d.made and Math.hypot(m.x - d.start.x, m.y - d.start.y) < 5 / (zoomLevel or 1):
            return
        if not d.made:
            d.made = True
            pushHistory(True)
            if d.c.o.fillType != "linear" and d.c.o.fillType != "radial":
                d.c.o.fillType = "linear"
                getFillStops(d.c.o)
            elif d.c.o.fillType == "radial":
                d.radial = True
        end = m
        if e.shiftKey:
            s = snap15(m.x - d.start.x, m.y - d.start.y)
            end = {"x": d.start.x + s.x, "y": d.start.y + s.y}
        a = toFrac(d.f, d.start)
        b = toFrac(d.f, end)
        if d.radial:
            r = Math.hypot((b.x - a.x) * d.f.box.w, (b.y - a.y) * d.f.box.h)
            setRadial(d.c.o, {"cx": a.x, "cy": a.y, "rx": r / d.f.box.w, "ry": r / d.f.box.w * d.f.box.w / d.f.box.h if e.shiftKey else r / d.f.box.h})
        else:
            setLine(d.c.o, {"x1": a.x, "y1": a.y, "x2": b.x, "y2": b.y})
        render()
    def upCreate(e):
        if not createDrag:
            return
        e.stopImmediatePropagation()
        window.removeEventListener("mousemove", moveCreate, True)
        window.removeEventListener("mouseup", upCreate, True)
        createDrag = None
        try:
            syncInspector()
        except Exception as err:
            # ignore
            pass
        render()
    # ---------- keys: G picks the tool, Delete removes the selected stop, Esc leaves ----------
    def on_keydown(e):
        t = e.target
        tag = t and t.tagName
        typing = tag == "TEXTAREA" or tag == "SELECT" or t and t.isContentEditable or tag == "INPUT" and regex(r"^(text|number|search|password|url|email|tel)$", "i").test(t.type or "")
        if typing:
            return
        if not active():
            return
        if e.key == "Escape":
            setTool("select")
            return
        if e.key == "Delete" or e.key == "Backspace":
            c = current()
            if not c or c.o.fillType != "linear" and c.o.fillType != "radial":
                return
            e.stopImmediatePropagation()
            e.preventDefault()
            stops = getFillStops(c.o)
            if stops.length <= 2:
                try:
                    toast("A gradient needs at least two colors!")
                except Exception as err:
                    # ignore
                    pass
                return
            pushHistory(True)
            stops.splice(selectedFillStopIdx(c.idx), 1)
            fillStopSel[c.idx] = 0
            mirrorFillStops(c.o)
            try:
                syncInspector()
            except Exception as err:
                # ignore
                pass
            render()
    window.addEventListener("keydown", on_keydown, True)
    def toolOn():
        setTool("gradient")
    # choosing the tool (button or key G) tells what to do next
    def hook_late_fn_orig(orig):
        @function
        def fn_tool(tool):
            r = orig.apply(this, arguments)
            if tool == "gradient" and not current():
                toast("Gradient tool: pick a shape, then drag its handles (or drag on a shape to draw a gradient)!")
            return r
        return fn_tool
    hookLate("setTool", hook_late_fn_orig)
    # draw the handles after every render, and keep them on the canvas when it pans and zooms
    def hookLate(name, make):
        hook(name, make)
    def hook(name, make):
        orig = window[name]
        if typeof(orig) != "function":
            return
        window[name] = make(orig)
    def hook_fn_orig(orig):
        @function
        def fn():
            r = orig.apply(this, arguments)
            try:
                drawHandles()
            except Exception as err:
                console.error(err)
            return r
        return fn
    hook("render", hook_fn_orig)
    def hook_fn_orig_2(orig):
        @function
        def fn_2():
            r = orig.apply(this, arguments)
            try:
                setLayerTransform()
            except Exception as err:
                # ignore
                pass
            return r
        return fn_2
    hook("applyTransform", hook_fn_orig_2)
    window.inkpathGradient = {"on": toolOn}
    try:
        ensureLayer()
    except Exception as err:
        # ignore
        pass
fn_7i3c()
