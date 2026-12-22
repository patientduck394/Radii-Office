# radix: js
# =====================================================================
# Image on top of the document! Puts a picture (from your computer or from OpenDB) in front of the text,
# anywhere on the page. Click it to select it, drag it to move it, pull the 8 handles to resize it
# (corners keep its shape, edges stretch it), tap it again to swap them for rotate handles (tap once more to go back, Shift snaps to 15 degrees), use the arrow keys to nudge it (Shift for bigger steps)
# and press Delete or the X to remove it. It lives in the note and saves in the Keydown file as
# ![alt](data:...){overlay x=120 y=60 w=240 h=180 r=30}.
# window.DocOverlay = { add, pickFile, pickOpenDB }
# =====================================================================
def _cbtege_1():
    js("'use strict'")
    canvas = document.getElementById("wysiwyg-canvas")
    if not canvas:
        return
    KEY = (window.RADII_COLLAB_APP and window.RADII_COLLAB_APP.key) or ("bitbook" if (location.pathname.indexOf("bitbook") != (-1)) else "writeout")
    ACCENT = "#9333ea" if (KEY == "bitbook") else "#0284c7"
    ACCENT2 = "#d946ef" if (KEY == "bitbook") else "#38bdf8"
    st = document.createElement("style")
    st.id = "kd-overlay-css"
    st.textContent = (((((((((((((((((((((".kd-overlay { cursor: move; user-select: none; -webkit-user-select: none; touch-action: none; line-height: 0; margin: 0; padding: 0; }" + ".kd-overlay img { display: block; width: 100%; height: 100%; object-fit: fill; pointer-events: none; -webkit-user-drag: none; user-select: none; }") + ".kd-ov-ui { position: fixed; left: 0; top: 0; width: 0; height: 0; z-index: 2147482000; pointer-events: none; }") + ".kd-ov-frame { position: fixed; border: 2px solid ") + ACCENT) + "; box-shadow: 0 0 0 1px rgba(255,255,255,0.8), 0 0 12px ") + ACCENT2) + "66; pointer-events: none; box-sizing: border-box; }") + ".kd-ov-h { position: fixed; width: 14px; height: 14px; margin: -7px 0 0 -7px; border-radius: 4px; background: #fff; border: 2px solid ") + ACCENT) + "; box-sizing: border-box; pointer-events: auto; touch-action: none; }") + ".kd-ov-h:hover { background: ") + ACCENT2) + "; }") + ".kd-ov-r { position: fixed; width: 18px; height: 18px; margin: -9px 0 0 -9px; border-radius: 50%; background: ") + ACCENT2) + "; border: 2px solid #fff; box-shadow: 0 0 0 1px ") + ACCENT) + ", 0 2px 6px rgba(0,0,0,0.3); box-sizing: border-box; pointer-events: auto; touch-action: none; cursor: grab; }") + ".kd-ov-r:active { cursor: grabbing; }") + ".kd-ov-x { position: fixed; width: 26px; height: 26px; margin: 0; border-radius: 13px; border: 2px solid #fff; background: linear-gradient(180deg, #fca5a5, #ef4444); color: #fff; font: 800 13px/22px system-ui, sans-serif; text-align: center; cursor: pointer; pointer-events: auto; box-shadow: 0 2px 6px rgba(0,0,0,0.3); padding: 0; }") + ".kd-ov-x:hover { filter: brightness(1.1); }") + "@media print { .kd-ov-ui { display: none !important; } }"
    document.head.appendChild(st)
    # ---------- where things are ----------
    def scaleOf():
        return (canvas.getBoundingClientRect().width / canvas.offsetWidth) if canvas.offsetWidth else 1
    # a point on the screen -> a point on the note (the note may be zoomed or scrolled)
    def toLocal(cx, cy):
        r = canvas.getBoundingClientRect()
        s = scaleOf() or 1
        return {"x": (((cx - r.left) / s) - canvas.clientLeft) + canvas.scrollLeft, "y": (((cy - r.top) / s) - canvas.clientTop) + canvas.scrollTop}
    num = lambda el, p: parseFloat(el.style[p]) or 0
    def changed():
        try:
            canvas.dispatchEvent(new Event("input", {"bubbles": True}))
        except Exception as e:
            pass
        try:
            if (typeof(autoSaveCanvasContent)) == "function":
                autoSaveCanvasContent()
        except Exception as e:
            pass
    def toast(msg):
        try:
            if window.OfficeShell:
                window.OfficeShell.toast(msg)
        except Exception as e:
            pass
    # ---------- making one ----------
    def make(src, alt, x, y, w, h):
        d = document.createElement("div")
        d.className = "kd-overlay"
        d.setAttribute("contenteditable", "false")
        d.setAttribute("data-kd-overlay", "1")
        # (the position is inline, so it works wherever the note is shown)
        d.style.cssText = ((((((("position:absolute;z-index:40;left:" + x) + "px;top:") + y) + "px;width:") + w) + "px;height:") + h) + "px;"
        img = document.createElement("img")
        img.src = src
        img.alt = alt or "Image"
        img.draggable = False
        d.appendChild(img)
        return d
    def add(opts):
        src = opts and opts.src
        if not src:
            return
        probe = new Image()
        def _cbtege_2():
            nw = probe.naturalWidth or 200
            nh = probe.naturalHeight or 150
            # starts small enough to sit on the page (never bigger than the picture itself)
            k = Math.min(1, 300 / nw, 300 / nh, ((canvas.clientWidth * 0.6) or 300) / nw)
            w = Math.max(40, Math.round(nw * k))
            h = Math.max(24, Math.round(nh * k))
            # the middle of what you can see of the note
            box = (canvas.closest(".canvas-scrollbox") or canvas).getBoundingClientRect()
            cr = canvas.getBoundingClientRect()
            cx = (Math.max(box.left, cr.left) + Math.min(box.right, cr.right)) / 2
            cy = (Math.max(box.top, cr.top) + Math.min(box.bottom, cr.bottom)) / 2
            p = toLocal(cx, cy)
            x = Math.round(Math.max(8, Math.min(p.x - (w / 2), (canvas.clientWidth - w) - 8)))
            y = Math.round(Math.max(8, p.y - (h / 2)))
            el = make(src, opts.alt, x, y, w, h)
            canvas.appendChild(el)
            changed()
            select(el)
            toast("Image added on top of the document! Drag it, resize it, or press Delete to remove it!")
        probe.onload = _cbtege_2
        def _cbtege_3():
            toast("That picture could not be opened!")
        probe.onerror = _cbtege_3
        probe.src = src
    # ---------- the picture pickers ----------
    input = document.createElement("input")
    input.type = "file"
    input.accept = "image/*"
    input.hidden = True
    def _cbtege_4():
        f = input.files and input.files[0]
        input.value = ""
        if not f:
            return
        r = new FileReader()
        def _cbtege_5():
            add({"src": String(r.result or ""), "alt": String(f.name or "").replace(regex("\\.[a-z0-9]+$", "i"), "")})
        r.onload = _cbtege_5
        r.readAsDataURL(f)
    input.addEventListener("change", _cbtege_4)
    document.body.appendChild(input)
    def pickFile():
        input.click()
    def pickOpenDB():
        if not window.RadiiImages:
            toast("OpenDB Images is not ready yet, try again in a moment!")
            return
        def _cbtege_6(r):
            add({"src": r.loaded, "alt": r.alt})
        window.RadiiImages.open({"title": "OpenDB Images on top of the document", "accent": ACCENT, "accent2": ACCENT2, "glow": ACCENT + "4d", "onPick": _cbtege_6})
    # ---------- selecting, moving, resizing and rotating ----------
    # Tap an image that is already selected and its resize handles turn into rotate handles (tap again to switch back)
    sel = None
    ui = None
    raf = 0
    mode = "scale"
    DIRS = [["nw", -1, -1], ["n", 0, -1], ["ne", 1, -1], ["e", 1, 0], ["se", 1, 1], ["s", 0, 1], ["sw", -1, 1], ["w", -1, 0]]
    def _cbtege_7(d):
        return d[1] and d[2]
    CORNERS = DIRS.filter(_cbtege_7)
    CURSOR = {"nw": "nwse-resize", "se": "nwse-resize", "ne": "nesw-resize", "sw": "nesw-resize", "n": "ns-resize", "s": "ns-resize", "e": "ew-resize", "w": "ew-resize"}
    rad = lambda d: (d * Math.PI) / 180
    def angleOf(el):
        m = regex("rotate\\((-?[\\d.]+)deg\\)", "").exec(el.style.transform or "")
        return parseFloat(m[1]) if m else 0
    def setAngle(el, deg):
        deg = Math.round(((((deg % 360) + 540) % 360) - 180) * 10) / 10
        # (kept between -180 and 180)
        el.style.transform = (("rotate(" + deg) + "deg)") if deg else ""
    rot = lambda x, y, deg: {"x": (x * Math.cos(rad(deg))) - (y * Math.sin(rad(deg))), "y": (x * Math.sin(rad(deg))) + (y * Math.cos(rad(deg)))}
    # the image's middle (on screen, and in the note's own units), its size and its turn
    def geom(el):
        r = canvas.getBoundingClientRect()
        s = scaleOf() or 1
        w = num(el, "width")
        h = num(el, "height")
        lx = num(el, "left") + (w / 2)
        ly = num(el, "top") + (h / 2)
        return {"s": s, "w": w, "h": h, "lx": lx, "ly": ly, "ang": angleOf(el), "cx": r.left + (((lx - canvas.scrollLeft) + canvas.clientLeft) * s), "cy": r.top + (((ly - canvas.scrollTop) + canvas.clientTop) * s)}
    def buildUi():
        ui = document.createElement("div")
        ui.className = "kd-ov-ui"
        ui.innerHTML = "<div class=\"kd-ov-frame\"></div>"
        def _cbtege_8(d):
            h = document.createElement("div")
            h.className = "kd-ov-h"
            h.setAttribute("data-dir", d[0])
            ui.appendChild(h)
        DIRS.forEach(_cbtege_8)
        def _cbtege_9(d):
            h = document.createElement("div")
            h.className = "kd-ov-r"
            h.setAttribute("data-dir", d[0])
            h.title = "Drag to rotate (hold Shift to snap to 15 degrees)"
            ui.appendChild(h)
        CORNERS.forEach(_cbtege_9)
        x = document.createElement("button")
        x.type = "button"
        x.className = "kd-ov-x"
        x.title = "Remove this image (Delete)"
        x.textContent = "✕"
        def _cbtege_10(e):
            e.stopPropagation()
            remove()
        x.addEventListener("click", _cbtege_10)
        ui.appendChild(x)
        document.body.appendChild(ui)
    def place():
        if (not sel) or (not sel.isConnected):
            select(None)
            return
        g = geom(sel)
        W = g.w * g.s
        H = g.h * g.s
        f = ui.querySelector(".kd-ov-frame")
        f.style.left = (g.cx - (W / 2)) + "px"
        f.style.top = (g.cy - (H / 2)) + "px"
        f.style.width = W + "px"
        f.style.height = H + "px"
        f.style.transform = ("rotate(" + g.ang) + "deg)"
        @arrow
        def _cbtege_11(d):
            o = rot((d[1] * W) / 2, (d[2] * H) / 2, g.ang)
            return {"x": g.cx + o.x, "y": g.cy + o.y}
        at = _cbtege_11
        def _cbtege_12(d):
            h = ui.querySelector((".kd-ov-h[data-dir=\"" + d[0]) + "\"]")
            p = at(d)
            h.style.display = "" if (mode == "scale") else "none"
            h.style.left = p.x + "px"
            h.style.top = p.y + "px"
            # the resize arrow turned with the picture
            a = (((((Math.atan2(d[2] * H, d[1] * W) * 180) / Math.PI) + g.ang) % 180) + 180) % 180
            h.style.cursor = "ew-resize" if ((a < 22.5) or (a >= 157.5)) else ("nwse-resize" if (a < 67.5) else ("ns-resize" if (a < 112.5) else "nesw-resize"))
        DIRS.forEach(_cbtege_12)
        def _cbtege_13(d):
            h = ui.querySelector((".kd-ov-r[data-dir=\"" + d[0]) + "\"]")
            p = at(d)
            h.style.display = "" if (mode == "rotate") else "none"
            h.style.left = p.x + "px"
            h.style.top = p.y + "px"
        CORNERS.forEach(_cbtege_13)
        x = ui.querySelector(".kd-ov-x")
        ne = at(DIRS[2])
        x.style.left = Math.max(4, Math.min(window.innerWidth - 30, ne.x + 8)) + "px"
        x.style.top = Math.max(4, ne.y - 34) + "px"
    def loop():
        raf = 0
        if not sel:
            return
        place()
        raf = requestAnimationFrame(loop)
    def select(el):
        if el != sel:
            mode = "scale"
        # (a newly selected image starts with its resize handles)
        sel = el
        if not el:
            if ui:
                ui.remove()
                ui = None
            if raf:
                cancelAnimationFrame(raf)
                raf = 0
            return
        if not ui:
            buildUi()
        place()
        if not raf:
            raf = requestAnimationFrame(loop)
    def remove():
        if not sel:
            return
        el = sel
        select(None)
        el.remove()
        changed()
    def clamp(el):
        w = num(el, "width")
        h = num(el, "height")
        el.style.left = Math.round(Math.max((-w) + 24, Math.min(num(el, "left"), canvas.clientWidth - 24))) + "px"
        el.style.top = Math.round(Math.max((-h) + 24, num(el, "top"))) + "px"
    # kind is 'move', 'resize' or 'rotate'; wasSelected lets a plain tap on a selected image swap the handles
    def drag(el, e, kind, dir, wasSelected):
        s = scaleOf() or 1
        sx = e.clientX
        sy = e.clientY
        x0 = num(el, "left")
        y0 = num(el, "top")
        w0 = num(el, "width")
        h0 = num(el, "height")
        g0 = geom(el)
        ang0 = g0.ang
        ratio = w0 / (h0 or 1)
        a0 = (Math.atan2(sy - g0.cy, sx - g0.cx) * 180) / Math.PI
        moved = False
        def onMove(ev):
            dx = (ev.clientX - sx) / s
            dy = (ev.clientY - sy) / s
            if (not moved) and (Math.hypot(dx, dy) < 2):
                return
            moved = True
            if kind == "move":
                el.style.left = Math.round(x0 + dx) + "px"
                el.style.top = Math.round(y0 + dy) + "px"
                clamp(el)
                return
            if kind == "rotate":
                let a = ang0 + (((Math.atan2(ev.clientY - g0.cy, ev.clientX - g0.cx) * 180) / Math.PI) - a0)
                if ev.shiftKey:
                    a = Math.round(a / 15) * 15
                setAngle(el, a)
                return
            # resizing happens in the picture's own (turned) directions, and the opposite side stays where it is
            u = rot(dx, dy, -ang0)
            hx = dir[1]
            hy = dir[2]
            w = w0
            h = h0
            if hx:
                w = Math.max(24, w0 + (hx * u.x))
            if hy:
                h = Math.max(24, h0 + (hy * u.y))
            # corners keep the picture's shape (the bigger pull wins), edges stretch it
            if hx and hy:
                const k = Math.max(w / w0, h / h0)
                w = Math.max(24, w0 * k)
                h = Math.max(24, w / ratio)
            A = rot(((-hx) * w0) / 2, ((-hy) * h0) / 2, ang0)
            # the fixed point, from the old middle
            B = rot((hx * w) / 2, (hy * h) / 2, ang0)
            # the same point, from the new middle
            cx = (g0.lx + A.x) + B.x
            cy = (g0.ly + A.y) + B.y
            el.style.width = Math.round(w) + "px"
            el.style.height = Math.round(h) + "px"
            el.style.left = Math.round(cx - (w / 2)) + "px"
            el.style.top = Math.round(cy - (h / 2)) + "px"
        def onUp():
            window.removeEventListener("pointermove", onMove, True)
            window.removeEventListener("pointerup", onUp, True)
            window.removeEventListener("pointercancel", onUp, True)
            if moved:
                changed()
            elif (kind == "move") and wasSelected:
                mode = "scale" if (mode == "rotate") else "rotate"
                place()
        window.addEventListener("pointermove", onMove, True)
        window.addEventListener("pointerup", onUp, True)
        window.addEventListener("pointercancel", onUp, True)
    def _cbtege_14(e):
        if e.button > 0:
            return
        t = e.target
        if (not t) or (not t.closest):
            return
        rh = t.closest(".kd-ov-r")
        if rh and sel:
            e.preventDefault()
            e.stopPropagation()
            drag(sel, e, "rotate")
            return
        handle = t.closest(".kd-ov-h")
        if handle and sel:
            e.preventDefault()
            e.stopPropagation()
            def _cbtege_15(d):
                return d[0] == handle.getAttribute("data-dir")
            drag(sel, e, "resize", DIRS.filter(_cbtege_15)[0])
            return
        if t.closest(".kd-ov-x"):
            return
        ov = t.closest(".kd-overlay")
        if ov and canvas.contains(ov):
            e.preventDefault()
            e.stopPropagation()
            const was = sel == ov
            select(ov)
            drag(ov, e, "move", None, was)
            return
        if sel:
            select(None)
    document.addEventListener("pointerdown", _cbtege_14, True)
    def _cbtege_16(e):
        if not sel:
            return
        if regex("^(Shift|Control|Alt|Meta|CapsLock)$", "").test(e.key):
            return
        # (modifiers alone do nothing, Shift is held for snapping)
        ae = document.activeElement
        if ae and regex("^(INPUT|TEXTAREA|SELECT)$", "").test(ae.tagName):
            return
        if e.key == "Escape":
            select(None)
            return
        if (e.key == "Delete") or (e.key == "Backspace"):
            e.preventDefault()
            e.stopPropagation()
            remove()
            return
        step = 10 if e.shiftKey else 1
        mv = {"ArrowLeft": [-step, 0], "ArrowRight": [step, 0], "ArrowUp": [0, -step], "ArrowDown": [0, step]}[e.key]
        if ((mv and (not e.ctrlKey)) and (not e.metaKey)) and (not e.altKey):
            e.preventDefault()
            e.stopPropagation()
            sel.style.left = (num(sel, "left") + mv[0]) + "px"
            sel.style.top = (num(sel, "top") + mv[1]) + "px"
            clamp(sel)
            changed()
            return
        # any other key goes back to the text
        select(None)
    document.addEventListener("keydown", _cbtege_16, True)
    def _cbtege_17():
        if sel:
            place()
    window.addEventListener("resize", _cbtege_17)
    # a note opened from a file puts overlays inside its lines: they move out to the page itself
    def hoist(n):
        list = []
        if n.nodeType != 1:
            return
        if n.matches and n.matches(".kd-overlay"):
            list.push(n)
        elif n.querySelectorAll:
            def _cbtege_18(x):
                list.push(x)
            n.querySelectorAll(".kd-overlay").forEach(_cbtege_18)
        def _cbtege_19(o):
            if (o.parentNode != canvas) and canvas.contains(o):
                canvas.appendChild(o)
        list.forEach(_cbtege_19)
    try:
        def _cbtege_20(muts):
            def _cbtege_21(m):
                m.addedNodes.forEach(hoist)
            muts.forEach(_cbtege_21)
        new MutationObserver(_cbtege_20).observe(canvas, {"childList": True, "subtree": True})
    except Exception as e:
        pass
    canvas.querySelectorAll(".kd-overlay").forEach(hoist)
    window.DocOverlay = {"add": add, "pickFile": pickFile, "pickOpenDB": pickOpenDB, "select": select}
    # Classic Insert menu: "Image on Top..." and "OpenDB Image on Top..." right under "Image..."!
    base = document.querySelector("#insert-menu-popup [data-insert=\"image\"]")
    if base:
        def _cbtege_22(kind, label):
            b = base.cloneNode(True)
            b.setAttribute("data-insert", kind)
            if b.lastChild and (b.lastChild.nodeType == 3):
                b.lastChild.nodeValue = label
            return b
        const mk = _cbtege_22
        const b2 = mk("topimageopendb", "OpenDB Image on Top...")
        base.after(b2)
        base.after(mk("topimage", "Image on Top..."))
    orig = window.runInsertKind
    if (typeof(orig)) == "function":
        def _cbtege_23(kind):
            if (kind == "topimage") or (kind == "topimageopendb"):
                try:
                    if (typeof(closeInsertMenu)) == "function":
                        closeInsertMenu()
                except Exception as e:
                    pass
                if kind == "topimage":
                    pickFile()
                else:
                    pickOpenDB()
                return
            return orig.apply(this, arguments)
        window.runInsertKind = _cbtege_23
_cbtege_1()
