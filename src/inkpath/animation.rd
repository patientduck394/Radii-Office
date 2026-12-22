# radix: js
# =====================================================================
# ANIMATION for Inkpath! Keyframes on a timeline, played live, and exported as a REAL animated SVG!
#
# Each shape can carry `anim` tracks: { dx, dy, rot, scale, opacity, fill }, and every track is a list of keyframes
# { t: 0..1 (a fraction of the animation's length), v: the value }. The animation's own settings (length, loop, easing)
# live in the drawing's file under `animation`. Between keyframes the value moves with the chosen easing.
#
# How it is drawn: while the Animate window is open (and when exporting), app.js calls inkpathAnim.after() for every shape,
# which wraps what the shape drew in <g> layers carrying SMIL <animateTransform> / <animate> elements. SMIL is part of
# the SVG itself, so the exported .svg animates in any browser without scripts, and Blur Behind (frosted glass) copies keep
# moving in step with the shapes behind them. The editor plays, pauses and scrubs it with pauseAnimations / setCurrentTime.
# =====================================================================
def fn_root_ad8i(root):
    use strict
    NS = "http://www.w3.org/2000/svg"
    A = {"dur": 3, "loop": True, "ease": "ease-in-out"}
    open = False
    exporting = False
    playing = False
    tNow = 0
    raf = 0
    dock = None
    autoKey = False
    selSig = ""
    snaps = {}
    # idx -> a copy of the shape as it was before you moved it (what a new keyframe is measured against)
    BEZ = {"ease": [0.25, 0.1, 0.25, 1], "ease-in": [0.42, 0, 1, 1], "ease-out": [0, 0, 0.58, 1], "ease-in-out": [0.42, 0, 0.58, 1]}
    PROPS = [{"id": "dx", "label": "Move X", "unit": "px", "def": 0, "min": -1500, "max": 1500, "step": 1}, {"id": "dy", "label": "Move Y", "unit": "px", "def": 0, "min": -1500, "max": 1500, "step": 1}, {"id": "rot", "label": "Rotate", "unit": "°", "def": 0, "min": -1440, "max": 1440, "step": 1}, {"id": "scale", "label": "Scale", "unit": "×", "def": 1, "min": 0, "max": 8, "step": 0.05}, {"id": "opacity", "label": "Opacity", "unit": "×", "def": 1, "min": 0, "max": 1, "step": 0.05}, {"id": "fill", "label": "Fill", "unit": "", "def": None, "color": True}]
    def f3(n):
        return String(+(+n).toFixed(3))
    def clamp(v, a, b):
        return Math.max(a, Math.min(b, v))
    def mk(tag, attrs):
        e = document.createElementNS(NS, tag)
        forin k in attrs or {}:
            e.setAttribute(k, attrs[k])
        return e
    # ---------- the maths: tracks, easing, colours ----------
    def hasTracks(o):
        def any_p(p):
            return o.anim[p.id] and o.anim[p.id].length
        return not not (o and o.anim and PROPS.some(any_p))
    def anyAnimation():
        return typeof(objects) != "undefined" and objects.some(hasTracks)
    def bezier(x1, y1, x2, y2):
        cx = 3 * x1
        bx = 3 * (x2 - x1) - cx
        ax = 1 - cx - bx
        cy = 3 * y1
        by = 3 * (y2 - y1) - cy
        ay = 1 - cy - by
        def X(t):
            return ((ax * t + bx) * t + cx) * t
        def Y(t):
            return ((ay * t + by) * t + cy) * t
        def dX(t):
            return (3 * ax * t + 2 * bx) * t + cx
        def fn_x(x):
            t = x
            cfor let i = 0; i < 8; i += 1:
                e = X(t) - x
                if Math.abs(e) < 1e-6:
                    break
                d = dX(t)
                if Math.abs(d) < 1e-6:
                    break
                t -= e / d
            return Y(clamp(t, 0, 1))
        return fn_x
    def easeFn():
        if A.ease == "linear":
            def fn_u(u):
                return u
            return fn_u
        if A.ease == "discrete":
            def fn():
                return 0
            return fn
        b = BEZ[A.ease] or BEZ["ease-in-out"]
        return bezier(b[0], b[1], b[2], b[3])
    def rgba(c):
        m = regex(r"^#?([0-9a-f]{3,8})$", "i").exec(String(c or "").trim())
        if not m:
            return [128, 128, 128, 1]
        h = m[1]
        if h.length == 3 or h.length == 4:
            def map_x(x):
                return x + x
            h = h.split("").map(map_x).join("")
        return [parseInt(h.slice(0, 2), 16), parseInt(h.slice(2, 4), 16), parseInt(h.slice(4, 6), 16), parseInt(h.slice(6, 8), 16) / 255 if h.length >= 8 else 1]
    def toHex(a):
        def map_i(i):
            return clamp(Math.round(a[i]), 0, 255).toString(16).padStart(2, "0")
        return "#" + [0, 1, 2].map(map_i).join("") + (clamp(Math.round(a[3] * 255), 0, 255).toString(16).padStart(2, "0") if a[3] < 0.999 else "")
    def sorted(keys):
        def compare_a(a, b):
            return a.t - b.t
        return (keys or []).slice().sort(compare_a)
    def valueAt(keys, tf, def_, isColor):
        k = sorted(keys)
        if not k.length:
            return def_
        if tf <= k[0].t:
            return k[0].v
        if tf >= k[k.length - 1].t:
            return k[k.length - 1].v
        i = 0
        while i < k.length - 2 and tf >= k[i + 1].t:
            i += 1
        a = k[i]
        b = k[i + 1]
        u = easeFn()((tf - a.t) / Math.max(1e-6, b.t - a.t))
        if A.ease == "discrete":
            return a.v
        if isColor:
            x = rgba(a.v)
            y = rgba(b.v)
            def map_j(j):
                return x[j] + (y[j] - x[j]) * u
            return toHex([0, 1, 2, 3].map(map_j))
        return a.v + (b.v - a.v) * u
    def defOf(obj, p):
        return obj.fill or "#a305ff" if p.id == "fill" else p.def
    def center(obj):
        try:
            b = shapeBBox(obj)
            return {"x": b.x + b.w / 2, "y": b.y + b.h / 2}
        except Exception as e:
            return {"x": 0, "y": 0}
    # ---------- SMIL ----------
    def timing(el, ts, values):
        el.setAttribute("dur", f3(A.dur) + "s")
        el.setAttribute("begin", "0s")
        el.setAttribute("repeatCount", "indefinite" if A.loop else "1")
        el.setAttribute("fill", "freeze")
        el.setAttribute("keyTimes", ts.map(f3).join(";"))
        el.setAttribute("values", values.join(";"))
        if A.ease == "discrete":
            el.setAttribute("calcMode", "discrete")
        elif A.ease == "linear":
            el.setAttribute("calcMode", "linear")
        else:
            b = BEZ[A.ease] or BEZ["ease-in-out"]
            el.setAttribute("calcMode", "spline")
            def map_2():
                return b.join(" ")
            el.setAttribute("keySplines", ts.slice(1).map(map_2).join(";"))
        return el
    def timesOf(*lists):
        s = Set([0, 1])
        def each_l(l):
            def each_k(k):
                return s.add(clamp(k.t, 0, 1))
            return (l or []).forEach(each_k)
        lists.forEach(each_l)
        def compare_a_2(a, b):
            return a - b
        return Array.from(s).sort(compare_a_2)
    # the motion of a shape as animateTransform elements, grouped by what each pair of layers does (position, rotation, scale)
    def motion(obj, c):
        tr = obj.anim or {}
        out = []
        if tr.dx and tr.dx.length or tr.dy and tr.dy.length:
            const ts = timesOf(tr.dx, tr.dy)
            def map_t(t):
                return f3(valueAt(tr.dx, t, 0)) + " " + f3(valueAt(tr.dy, t, 0))
            out.push([timing(mk("animateTransform", {"attributeName": "transform", "type": "translate", "additive": "sum"}), ts, ts.map(map_t))])
        if tr.rot and tr.rot.length:
            const ts = timesOf(tr.rot)
            def map_t_2(t):
                return f3(valueAt(tr.rot, t, 0)) + " " + f3(c.x) + " " + f3(c.y)
            out.push([timing(mk("animateTransform", {"attributeName": "transform", "type": "rotate", "additive": "sum"}), ts, ts.map(map_t_2))])
        if tr.scale and tr.scale.length:
            # (scale about the shape's centre: a translate that cancels the drift, then the scale)
            def fn_t(t):
                return valueAt(tr.scale, t, 1)
            const ts = timesOf(tr.scale)
            s = fn_t
            def map_t_3(t):
                return f3(c.x * (1 - s(t))) + " " + f3(c.y * (1 - s(t)))
            def map_t_4(t):
                return f3(s(t))
            out.push([timing(mk("animateTransform", {"attributeName": "transform", "type": "translate", "additive": "sum"}), ts, ts.map(map_t_3)), timing(mk("animateTransform", {"attributeName": "transform", "type": "scale", "additive": "sum"}), ts, ts.map(map_t_4))])
        return out
    def active():
        return open or exporting
    # called by app.js right after a shape (and its Blur Behind layer) was drawn
    def after(obj, idx, start, layer):
        if not active() or not hasTracks(obj):
            return
        kids = Array.from(layer.childNodes).slice(start)
        def find_n(n):
            return n.getAttribute and n.getAttribute("data-blur-behind") is not null
        bb = kids.find(find_n)
        def keep_n(n):
            return n != bb
        vis = kids.filter(keep_n)
        if not vis.length:
            return
        c = center(obj)
        groups = motion(obj, c)
        tr = obj.anim
        # the frosted-glass copy keeps pace with the shape: its clip outline gets the same motion
        uses = root.inkpathBB and root.inkpathBB.uses[idx]
        if uses:
            def each_use(use):
                def each_els(els):
                    def each_e(e):
                        return use.appendChild(e)
                    return els.forEach(each_e)
                return motion(obj, c).forEach(each_els)
            uses.forEach(each_use)
        def find_n_2(n):
            return n.classList and n.classList.contains("shape-element")
        leaf = vis.find(find_n_2)
        if tr.fill and tr.fill.length and leaf and (not obj.fillType or obj.fillType == "color"):
            def fn_t_2(t):
                return rgba(valueAt(tr.fill, t, obj.fill or "#a305ff", True))
            const ts = timesOf(tr.fill)
            col = fn_t_2
            def map_t_5(t):
                return toHex(col(t)).slice(0, 7)
            leaf.appendChild(timing(mk("animate", {"attributeName": "fill"}), ts, ts.map(map_t_5)))
            def map_t_6(t):
                return f3(col(t)[3])
            leaf.appendChild(timing(mk("animate", {"attributeName": "fill-opacity"}), ts, ts.map(map_t_6)))
        outer = None
        inner = None
        def nest(g):
            if not outer:
                outer = g
            else:
                inner.appendChild(g)
            inner = g
        if tr.opacity and tr.opacity.length:
            g = mk("g")
            const ts = timesOf(tr.opacity)
            def map_t_7(t):
                return f3(clamp(valueAt(tr.opacity, t, 1), 0, 1))
            g.appendChild(timing(mk("animate", {"attributeName": "opacity"}), ts, ts.map(map_t_7)))
            nest(g)
        def each_els_2(els):
            const g = mk("g")
            def each_e_2(e):
                return g.appendChild(e)
            els.forEach(each_e_2)
            nest(g)
        groups.forEach(each_els_2)
        if not outer:
            return
        layer.insertBefore(outer, vis[0])
        def each_n(n):
            return inner.appendChild(n)
        vis.forEach(each_n)
    # ---------- playing, pausing and scrubbing (the editor drives the SVG's own clock) ----------
    def sv():
        return document.getElementById("viewport")
    def seek(sec):
        tNow = clamp(sec, 0, A.dur)
        snapshotSelection()
        s = sv()
        if s and s.pauseAnimations and active():
            try:
                s.pauseAnimations()
                s.setCurrentTime(tNow)
            except Exception as e:
                pass
        refresh()
    def play():
        if not active() or not anyAnimation():
            note("Add keyframes first: pick a shape and a preset, or press the diamond beside a property!")
            return
        playing = True
        s = sv()
        try:
            s.setCurrentTime(0 if tNow >= A.dur - 0.01 and not A.loop else tNow)
            s.unpauseAnimations()
        except Exception as e:
            pass
        cancelAnimationFrame(raf)
        def tick():
            if not playing:
                return
            cur = 0
            try:
                cur = s.getCurrentTime()
            except Exception as e:
                pass
            tNow = cur % A.dur if A.loop else Math.min(cur, A.dur)
            if not A.loop and cur >= A.dur:
                playing = False
                try:
                    s.pauseAnimations()
                except Exception as e:
                    pass
            refresh(True)
            if playing:
                raf = requestAnimationFrame(tick)
        raf = requestAnimationFrame(tick)
        refresh()
    def pause():
        playing = False
        cancelAnimationFrame(raf)
        try:
            sv().pauseAnimations()
        except Exception as e:
            pass
        refresh()
    def stop():
        pause()
        seek(0)
    # after every render: the SMIL elements are new, so the clock is put back where the playhead is
    def sync():
        if not active():
            return
        sig = (selectedIndices if typeof(selectedIndices) != "undefined" else []).join(",")
        if sig != selSig:
            selSig = sig
            snapshotSelection()
        s = sv()
        if not s:
            return
        try:
            s.setCurrentTime(tNow)
            if playing:
                s.unpauseAnimations()
            else:
                s.pauseAnimations()
        except Exception as e:
            pass
        refresh()
    # ---------- editing tracks ----------
    def target():
        return objects[selectedIndices[0]] if typeof(selectedIndices) != "undefined" and selectedIndices.length else None
    def setKey(obj, pid, tf, v):
        def find_x(x):
            return x.id == pid
        p = PROPS.find(find_x)
        obj.anim = obj.anim or {}
        list = (obj.anim[pid] := obj.anim[pid] or [])
        # the first keyframe of a property set later in the animation also gets the plain value at the start
        if not list.length and tf > 0.001:
            list.push({"t": 0, "v": defOf(obj, p)})
        def find_k(k):
            return Math.abs(k.t - tf) < 0.004
        hit = list.find(find_k)
        if hit:
            hit.v = v
        else:
            list.push({"t": +f3(tf), "v": v})
        def compare_a_3(a, b):
            return a.t - b.t
        list.sort(compare_a_3)
    def removeKey(obj, pid, tf):
        list = obj.anim and obj.anim[pid]
        if not list:
            return
        def find_index_k(k):
            return Math.abs(k.t - tf) < 0.012
        i = list.findIndex(find_index_k)
        if i >= 0:
            list.splice(i, 1)
        if not list.length:
            del obj.anim[pid]
        if not Object.keys(obj.anim).length:
            del obj.anim
    # ---------- Set keyframe: capture what you did to the shape at the playhead ----------
    # The tracks hold how far a shape is from where it is drawn (its base). You drag, turn, resize or recolour a shape on the canvas
    # while the playhead is at a time, then Set keyframe measures the difference against the copy taken before you touched it,
    # adds it to what the animation already does at that time, keys EVERY property there, and puts the base back, so the shape
    # stays exactly where you left it and the animation carries the change.
    def clone(o):
        return JSON.parse(JSON.stringify(o))
    def plain(o):
        c = clone(o)
        del c.anim
        return c
    def snapshot(i):
        if objects[i]:
            snaps[i] = plain(objects[i])
    def snapshotSelection():
        def each_k_2(k):
            return js("delete snaps[k]")
        Object.keys(snaps).forEach(each_k_2)
        (selectedIndices or []).forEach(snapshot)
    def changedSince(i):
        return not not objects[i] and not not snaps[i] and JSON.stringify(plain(objects[i])) != JSON.stringify(snaps[i])
    def capture(i, tf):
        o = objects[i]
        if not o:
            return False
        s0 = snaps[i] or plain(o)
        def cur(pid):
            def find_x_2(x):
                return x.id == pid
            return valueAt(o.anim and o.anim[pid], tf, defOf(s0, PROPS.find(find_x_2)), pid == "fill")
        b0 = {"x": 0, "y": 0, "w": 1, "h": 1}
        b1 = b0
        try:
            b0 = shapeBBox(s0)
            b1 = shapeBBox(o)
        except Exception as e:
            pass
        area0 = Math.max(1e-6, b0.w * b0.h)
        area1 = Math.max(1e-6, b1.w * b1.h)
        vals = {"dx": cur("dx") + (b1.x + b1.w / 2 - (b0.x + b0.w / 2)), "dy": cur("dy") + (b1.y + b1.h / 2 - (b0.y + b0.h / 2)), "rot": cur("rot") + ((o.rotation or 0) - (s0.rotation or 0)), "scale": clamp(cur("scale") * Math.sqrt(area1 / area0), 0, 8), "opacity": clamp(cur("opacity") * (1 if s0.opacity == 0 or s0.opacity == undefined else (1 if o.opacity == undefined else o.opacity) / s0.opacity), 0, 1)}
        solid = not o.fillType or o.fillType == "color"
        if solid:
            vals.fill = o.fill if o.fill != s0.fill else cur("fill")
        def each_pid(pid):
            return setKey(o, pid, tf, +f3(vals[pid]) if typeof(vals[pid]) == "number" else vals[pid])
        Object.keys(vals).forEach(each_pid)
        # the base goes back to what it was: the animation now carries the change
        def each_k_3(k):
            if k != "anim":
                del o[k]
        Object.keys(o).forEach(each_k_3)
        Object.assign(o, clone(s0))
        snapshot(i)
        return True
    def setKeyframe(quiet):
        def keep_i(i):
            return objects[i]
        sel = (selectedIndices or []).filter(keep_i)
        if not sel.length:
            if not quiet:
                note("Pick a shape first, then move it and press Set keyframe!")
            return
        if playing:
            pause()
        pushHistory(True)
        tf = tNow / A.dur if A.dur else 0
        def each_i(i):
            return capture(i, tf)
        sel.forEach(each_i)
        render()
        if not quiet:
            playUISound and playUISound("snap")
            note("Keyframe set at " + tNow.toFixed(2) + "s for " + sel.length + (" shape" if sel.length == 1 else " shapes") + ". Move the playhead, move the shape, and set another!")
    # Auto-key: finishing a drag, a turn or a slider while the Animate window is open keys the change at the playhead
    def maybeAutoKey():
        if not open or not autoKey or playing:
            return
        def keep_i_2(i):
            return changedSince(i)
        sel = (selectedIndices or []).filter(keep_i_2)
        if not sel.length:
            return
        pushHistory(True)
        tf = tNow / A.dur if A.dur else 0
        def each_i_2(i):
            return capture(i, tf)
        sel.forEach(each_i_2)
        render()
        note("Auto-key: keyframe set at " + tNow.toFixed(2) + "s")
    def each_ev(ev):
        def on_e(e):
            if not open or not autoKey or dock and dock.contains(e.target):
                return
            setTimeout(maybeAutoKey, 30)
        return document.addEventListener(ev, on_e, True)
    ["mouseup", "touchend", "change", "keyup"].forEach(each_ev)
    # presets: each makes tracks over the whole animation
    def fade_in():
        return {"opacity": [{"t": 0, "v": 0}, {"t": 0.35, "v": 1}]}
    def fade_out():
        return {"opacity": [{"t": 0.65, "v": 1}, {"t": 1, "v": 0}]}
    def pop_in():
        return {"scale": [{"t": 0, "v": 0}, {"t": 0.3, "v": 1.15}, {"t": 0.45, "v": 1}], "opacity": [{"t": 0, "v": 0}, {"t": 0.15, "v": 1}]}
    def slide_in_from_left():
        return {"dx": [{"t": 0, "v": -300}, {"t": 0.4, "v": 0}], "opacity": [{"t": 0, "v": 0}, {"t": 0.25, "v": 1}]}
    def slide_in_from_right():
        return {"dx": [{"t": 0, "v": 300}, {"t": 0.4, "v": 0}], "opacity": [{"t": 0, "v": 0}, {"t": 0.25, "v": 1}]}
    def drop_in_from_above():
        return {"dy": [{"t": 0, "v": -260}, {"t": 0.4, "v": 0}], "opacity": [{"t": 0, "v": 0}, {"t": 0.25, "v": 1}]}
    def rise_from_below():
        return {"dy": [{"t": 0, "v": 260}, {"t": 0.4, "v": 0}], "opacity": [{"t": 0, "v": 0}, {"t": 0.25, "v": 1}]}
    def spin():
        return {"rot": [{"t": 0, "v": 0}, {"t": 1, "v": 360}]}
    def pulse():
        return {"scale": [{"t": 0, "v": 1}, {"t": 0.5, "v": 1.2}, {"t": 1, "v": 1}]}
    def bounce():
        return {"dy": [{"t": 0, "v": 0}, {"t": 0.25, "v": -90}, {"t": 0.5, "v": 0}, {"t": 0.75, "v": -35}, {"t": 1, "v": 0}]}
    def wiggle():
        return {"rot": [{"t": 0, "v": 0}, {"t": 0.25, "v": -12}, {"t": 0.5, "v": 12}, {"t": 0.75, "v": -12}, {"t": 1, "v": 0}]}
    def float():
        return {"dy": [{"t": 0, "v": 0}, {"t": 0.5, "v": -24}, {"t": 1, "v": 0}]}
    def blink():
        return {"opacity": [{"t": 0, "v": 1}, {"t": 0.5, "v": 0.15}, {"t": 1, "v": 1}]}
    def color_cycle(o):
        return {"fill": [{"t": 0, "v": o.fill or "#22d3ee"}, {"t": 0.33, "v": "#1b7fe0"}, {"t": 0.66, "v": "#ff8a1b"}, {"t": 1, "v": o.fill or "#22d3ee"}]}
    PRESETS = {"Fade in": fade_in, "Fade out": fade_out, "Pop in": pop_in, "Slide in from left": slide_in_from_left, "Slide in from right": slide_in_from_right, "Drop in from above": drop_in_from_above, "Rise from below": rise_from_below, "Spin": spin, "Pulse": pulse, "Bounce": bounce, "Wiggle": wiggle, "Float": float, "Blink": blink, "Color cycle": color_cycle}
    def applyPreset(name):
        if not PRESETS[name] or not selectedIndices.length:
            return
        pushHistory(True)
        def each_i_3(i):
            o = objects[i]
            o.anim = Object.assign({}, o.anim or {}, PRESETS[name](o))
        selectedIndices.forEach(each_i_3)
        render()
        playUISound and playUISound("snap")
        if not playing:
            play()
    # ---------- the Animate window ----------
    def note(msg):
        n = dock and dock.querySelector("#ad-note")
        if n:
            n.textContent = msg
            clearTimeout(note.t)
            def later_2():
                n.textContent = ""
            note.t = setTimeout(later_2, 4000)
    CSS = "\n#anim-dock{position:fixed;left:290px;right:330px;bottom:14px;z-index:1400;background:rgba(15,2,12,.97);border:2px solid rgba(255,96,197,.6);border-radius:14px;padding:8px 12px 10px;color:#ffd2ef;font:11px 'JetBrains Mono',monospace;box-shadow:0 10px 30px rgba(0,0,0,.5);max-height:44vh;overflow:auto}\n#anim-dock[hidden]{display:none}\n#anim-dock .ad-head{display:flex;align-items:center;gap:8px;flex-wrap:wrap}\n#anim-dock b{color:#FF60C5;letter-spacing:1px;text-transform:uppercase}\n#anim-dock button,#anim-dock select,#anim-dock input[type=number],#anim-dock input[type=text]{font:inherit;color:#fff;background:rgba(255,255,255,.08);border:1px solid rgba(255,96,197,.5);border-radius:8px;padding:4px 9px}\n#anim-dock button{cursor:pointer}#anim-dock button:hover{background:rgba(255,96,197,.28)}\n#anim-dock #ad-setkey{background:linear-gradient(180deg,#ff8a1b,#c25e00);border-color:#ffd2a0;font-weight:800}\n#anim-dock .ad-on{background:linear-gradient(180deg,#ff60c5,#c026a0)!important;border-color:#ffd2ef!important}\n#anim-dock #ad-scrub{flex:1;min-width:140px}\n#anim-dock input[type=number]{width:62px}\n#anim-dock .ad-body{margin-top:8px;display:grid;gap:5px}\n#anim-dock .ad-presets{display:flex;gap:8px;align-items:center;flex-wrap:wrap}\n#anim-dock .ad-row{display:grid;grid-template-columns:70px 76px 30px 1fr;gap:8px;align-items:center}\n#anim-dock .ad-row .ad-label{color:#ffd2ef;font-weight:700}\n#anim-dock .ad-track{position:relative;height:22px;border-radius:6px;background:rgba(255,255,255,.07);cursor:pointer;overflow:hidden}\n#anim-dock .ad-dia{position:absolute;top:5px;width:12px;height:12px;margin-left:-6px;background:#38bdf8;transform:rotate(45deg) scale(.8);border:1px solid #fff;cursor:pointer}\n#anim-dock .ad-dia.now{background:#ff8a1b}\n#anim-dock .ad-line{position:absolute;top:0;bottom:0;width:2px;margin-left:-1px;background:#FF60C5;pointer-events:none}\n#anim-dock .ad-key{padding:2px 0;text-align:center}\n#anim-dock .ad-swatch{display:inline-block;width:14px;height:14px;border-radius:4px;border:1px solid #fff;vertical-align:middle;margin-right:4px}\n#anim-dock #ad-note{color:#7dd3fc;min-height:14px}"
    def build():
        if dock:
            return dock
        st = document.createElement("style")
        st.textContent = CSS
        document.head.appendChild(st)
        dock = document.createElement("div")
        dock.id = "anim-dock"
        dock.hidden = True
        def map_k(k):
            return "<option>" + k + "</option>"
        dock.innerHTML = ("<div class=\"ad-head\"><b>Animation</b>\n            <button id=\"ad-setkey\" title=\"Capture the selected shapes (position, rotation, size, opacity, fill) as a keyframe at the playhead\">◆ Set keyframe</button>\n            <button id=\"ad-play\" title=\"Play or pause\">Play</button><button id=\"ad-stop\" title=\"Back to the start\">Stop</button>\n            <input type=\"range\" id=\"ad-scrub\" min=\"0\" max=\"1000\" value=\"0\" title=\"Move the playhead\"><span id=\"ad-time\">0.00s</span>\n            <label>Length <input type=\"number\" id=\"ad-dur\" min=\"0.5\" max=\"120\" step=\"0.5\"> s</label>\n            <label><input type=\"checkbox\" id=\"ad-loop\"> Loop</label>\n            <label title=\"Moving, turning, resizing or recolouring a shape sets a keyframe at the playhead by itself\"><input type=\"checkbox\" id=\"ad-auto\"> Auto-key</label>\n            <label>Easing <select id=\"ad-ease\"><option value=\"ease-in-out\">Ease in out</option><option value=\"ease\">Ease</option><option value=\"ease-in\">Ease in</option><option value=\"ease-out\">Ease out</option><option value=\"linear\">Linear</option><option value=\"discrete\">Steps</option></select></label>\n            <button id=\"ad-export\" title=\"Download an SVG that animates by itself\">Export animated SVG</button><button id=\"ad-close\" title=\"Close\">✕</button></div>\n          <div class=\"ad-body\"><div class=\"ad-presets\"><select id=\"ad-preset\"><option value=\"\">Preset…</option>" + String(Object.keys(PRESETS).map(map_k).join("")) + "</select>\n            <button id=\"ad-apply\" title=\"Give every selected shape this animation\">Apply to selection</button><button id=\"ad-clear\" title=\"Remove the keyframes of the selected shapes\">Clear animation</button><span id=\"ad-note\"></span></div>\n            <div id=\"ad-rows\"></div></div>")
        document.body.appendChild(dock)
        def $(id):
            return dock.querySelector("#" + id)
        def onclick_2():
            return setKeyframe()
        $("ad-setkey").onclick = onclick_2
        def onchange_2(e):
            autoKey = e.target.checked
            note("Auto-key is on: change a shape at the playhead and it is keyed!" if autoKey else "Auto-key is off.")
        $("ad-auto").onchange = onchange_2
        def onclick_3():
            return pause() if playing else play()
        $("ad-play").onclick = onclick_3
        $("ad-stop").onclick = stop
        $("ad-close").onclick = closeDock
        def oninput_2(e):
            if playing:
                pause()
            seek(+e.target.value / 1000 * A.dur)
        $("ad-scrub").oninput = oninput_2
        def onchange_3(e):
            A.dur = clamp(+e.target.value or 3, 0.5, 120)
            render()
        $("ad-dur").onchange = onchange_3
        def onchange_4(e):
            A.loop = e.target.checked
            render()
        $("ad-loop").onchange = onchange_4
        def onchange_5(e):
            A.ease = e.target.value
            render()
        $("ad-ease").onchange = onchange_5
        def onclick_4():
            v = $("ad-preset").value
            if v:
                applyPreset(v)
            else:
                note("Pick a preset first!")
        $("ad-apply").onclick = onclick_4
        def onclick_5():
            if not selectedIndices.length:
                return
            pushHistory(True)
            def each_i_4(i):
                del objects[i].anim
            selectedIndices.forEach(each_i_4)
            render()
        $("ad-clear").onclick = onclick_5
        $("ad-export").onclick = exportAnimated
        ["dx", "dy", "rot", "scale", "opacity", "fill"]
        return dock
    def rowsHtml(o):
        tf = tNow / A.dur if A.dur else 0
        def map_p(p):
            keys = o.anim and o.anim[p.id] or []
            v = valueAt(keys, tf, defOf(o, p), p.color)
            def any_k(k):
                return Math.abs(k.t - tf) < 0.012
            on = keys.some(any_k)
            val = f"<input type=\"text\" class=\"ad-val\" data-p=\"{p.id}\" value=\"{String(v).slice(0, 9)}\" size=\"8\" style=\"width:76px\">" if p.color else f"<input type=\"number\" class=\"ad-val\" data-p=\"{p.id}\" value=\"{f3(v)}\" min=\"{p.min}\" max=\"{p.max}\" step=\"{p.step}\">"
            def map_k_2(k):
                return ("<i class=\"ad-dia" + String(" now" if Math.abs(k.t - tf) < 0.012 else "") + "\" data-p=\"" + String(p.id) + "\" data-t=\"" + String(k.t) + "\" style=\"left:" + String(k.t * 100) + "%\" title=\"" + String(f3(k.t * A.dur)) + "s\"></i>")
            dias = keys.map(map_k_2).join("")
            return ("<div class=\"ad-row\" data-p=\"" + String(p.id) + "\"><span class=\"ad-label\">" + String(p.label) + "</span>" + String(val) + "<button class=\"ad-key" + String(" ad-on" if on else "") + "\" data-p=\"" + String(p.id) + "\" title=\"" + String("Remove the keyframe here" if on else "Add a keyframe at the playhead") + "\">◆</button><div class=\"ad-track\" data-p=\"" + String(p.id) + "\">" + String(dias) + "<b class=\"ad-line\" style=\"left:" + String(tf * 100) + "%\"></b></div></div>")
        return PROPS.map(map_p).join("")
    lastRowsKey = ""
    def refresh(light):
        if not dock or dock.hidden:
            return
        def $(id):
            return dock.querySelector("#" + id)
        tf = tNow / A.dur if A.dur else 0
        $("ad-play").textContent = "Pause" if playing else "Play"
        $("ad-play").classList.toggle("ad-on", playing)
        if document.activeElement != $("ad-scrub"):
            $("ad-scrub").value = Math.round(tf * 1000)
        $("ad-time").textContent = tNow.toFixed(2) + "s"
        if document.activeElement != $("ad-dur"):
            $("ad-dur").value = A.dur
        $("ad-loop").checked = A.loop
        $("ad-ease").value = A.ease
        $("ad-auto").checked = autoKey
        rows = $("ad-rows")
        o = target()
        if not o:
            rows.innerHTML = "<div style=\"color:#ffd2ef;opacity:.8\">Pick a shape to animate it, or apply a preset to the selection. Number boxes and the ◆ buttons make keyframes at the playhead.</div>"
            lastRowsKey = ""
            return
        if light:
            # while playing only the playhead lines move
            def each_l_2(l):
                l.style.left = tf * 100 + "%"
            rows.querySelectorAll(".ad-line").forEach(each_l_2)
            return
        if rows.contains(document.activeElement) and document.activeElement.classList.contains("ad-val"):
            return
        rows.innerHTML = rowsHtml(o)
        wireRows(rows, o)
    def wireRows(rows, o):
        tf = tNow / A.dur if A.dur else 0
        def each_inp(inp):
            def onchange_6():
                def find_x_3(x):
                    return x.id == inp.dataset.p
                p = PROPS.find(find_x_3)
                v = inp.value.trim() if p.color else clamp(parseFloat(inp.value), p.min, p.max)
                if not regex(r"^#[0-9a-f]{3,8}$", "i").test(v) if p.color else isNaN(v):
                    return
                pushHistory(True)
                setKey(o, p.id, tf, v)
                render()
            inp.onchange = onchange_6
        rows.querySelectorAll(".ad-val").forEach(each_inp)
        def each_b(b):
            def onclick_6():
                def find_x_4(x):
                    return x.id == b.dataset.p
                p = PROPS.find(find_x_4)
                keys = o.anim and o.anim[p.id] or []
                pushHistory(True)
                def any_k_2(k):
                    return Math.abs(k.t - tf) < 0.012
                if keys.some(any_k_2):
                    removeKey(o, p.id, tf)
                else:
                    setKey(o, p.id, tf, valueAt(keys, tf, defOf(o, p), p.color))
                render()
            b.onclick = onclick_6
        rows.querySelectorAll(".ad-key").forEach(each_b)
        def each_tr(tr):
            def onmousedown_2(e):
                d = e.target.closest(".ad-dia")
                r = tr.getBoundingClientRect()
                if playing:
                    pause()
                seek(+d.dataset.t * A.dur if d else clamp((e.clientX - r.left) / r.width, 0, 1) * A.dur)
                render()
            tr.onmousedown = onmousedown_2
        rows.querySelectorAll(".ad-track").forEach(each_tr)
    def openDock():
        build()
        snapshotSelection()
        open = True
        dock.hidden = False
        b = document.getElementById("anim-btn")
        if b:
            b.classList.add("active")
        render()
    def closeDock():
        pause()
        open = False
        if dock:
            dock.hidden = True
        b = document.getElementById("anim-btn")
        if b:
            b.classList.remove("active")
        render()
    def toggle():
        if open:
            closeDock()
        else:
            openDock()
    # ---------- export ----------
    def exportAnimated():
        if not anyAnimation():
            note("Nothing is animated yet: add keyframes or a preset first!")
            return
        beginExport()
        text = cleanedExportSvg()
        endExport()
        downloadFile(Blob([text], {"type": "image/svg+xml"}), "animation.svg")
        note("Saved animation.svg: it plays by itself in any browser!")
    # SVG export keeps the animation inside the file: shapes are drawn with it for a moment, then drawn plainly again
    def beginExport():
        exporting = True
        render()
    def endExport():
        exporting = False
        render()
    def mountButton():
        fx = document.getElementById("fx-btn")
        if not fx or document.getElementById("anim-btn"):
            return
        wrap = document.createElement("div")
        wrap.className = "ops-wrap"
        b = document.createElement("button")
        b.id = "anim-btn"
        b.className = "action-btn"
        b.textContent = "Animate"
        b.title = "Keyframe animation: play it, and export it as an animated SVG"
        b.onclick = toggle
        wrap.appendChild(b)
        fx.parentNode.parentNode.insertBefore(wrap, fx.parentNode.nextSibling)
    if document.readyState == "loading":
        document.addEventListener("DOMContentLoaded", mountButton)
    else:
        mountButton()
    def settings_2():
        return {"duration": A.dur, "loop": A.loop, "ease": A.ease} if anyAnimation() else undefined
    def load_2(s):
        if not s:
            return
        A.dur = clamp(+s.duration or 3, 0.5, 120)
        A.loop = s.loop != False
        A.ease = s.ease or "ease-in-out"
    def state_2():
        return {"open": open, "playing": playing, "t": tNow, "A": A}
    root.inkpathAnim = {"after": after, "sync": sync, "toggle": toggle, "open": openDock, "close": closeDock, "play": play, "pause": pause, "seek": seek, "beginExport": beginExport, "endExport": endExport, "anyAnimation": anyAnimation, "settings": settings_2, "load": load_2, "setKeyframe": setKeyframe, "valueAt": valueAt, "state": state_2}
fn_root_ad8i(window if typeof(window) != "undefined" else this)
