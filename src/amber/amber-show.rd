# radix: js strict wrap
# =====================================================================
# Amber Slide Show engine! Real PowerPoint-style transitions (Fade, Push,
# Wipe, Split, Reveal, Cover, Zoom, Flip, Cube, Gallery, Vortex, Morph)
# and element animations (entrance, emphasis, exit) that start On Click,
# With Previous or After Previous! Works in both layouts (PowerPoint and
# Amber Classic). Slides are rendered at their real 720x405 size and
# scaled to fit, so everything lands exactly where you placed it!
# =====================================================================
V_W = 720
V_H = 405
SPRING = "cubic-bezier(0.2, 0.9, 0.25, 1.08)"
EASE = "cubic-bezier(0.3, 0.7, 0.2, 1)"
# ---------- Effect catalogue ----------
DIRS = {"left": [-1, 0], "right": [1, 0], "up": [0, -1], "down": [0, 1]}
# Entrance "from" offsets: Fly In from the left starts beyond the left edge!
def offscreen(el, dir):
    w = el.width or 120
    h = el.height or 60
    if dir == "left":
        return [-(el.left + w + 30), 0]
    if dir == "right":
        return [V_W - el.left + 30, 0]
    if dir == "up":
        return [0, -(el.top + h + 30)]
    return [0, V_H - el.top + 30]
def wipeFrom(dir):
    return {"left": "inset(0 0 0 100%)", "right": "inset(0 100% 0 0)", "up": "inset(100% 0 0 0)", "down": "inset(0 0 100% 0)"}[dir] or "inset(0 100% 0 0)"
def frames_2():
    return [{"opacity": 0}, {"opacity": 1}]
def frames_3():
    return [{"opacity": 0}, {"opacity": 1}]
def frames_4(el, a):
    o = offscreen(el, "down" if a.dir == "up" else ("up" if a.dir == "down" else ("left" if a.dir == "left" else "right")))
    return [{"transform": "translate(" + o[0] + "px," + o[1] + "px)"}, {"transform": "translate(0,0)"}]
def frames_5():
    return [{"opacity": 0, "transform": "translateY(46px)"}, {"opacity": 1, "transform": "translateY(0)"}]
def frames_6():
    return [{"opacity": 0, "transform": "scale(0.2)"}, {"opacity": 1, "transform": "scale(1)"}]
def frames_7(el, a):
    return [{"clipPath": wipeFrom(a.dir)}, {"clipPath": "inset(0 0 0 0)"}]
def frames_8():
    return [{"opacity": 0, "transform": "translateY(-260px)", "offset": 0, "easing": "cubic-bezier(0.5,0,1,1)"}, {"opacity": 1, "transform": "translateY(0)", "offset": 0.5, "easing": "cubic-bezier(0,0,0.5,1)"}, {"transform": "translateY(-46px)", "offset": 0.68, "easing": "cubic-bezier(0.5,0,1,1)"}, {"transform": "translateY(0)", "offset": 0.82, "easing": "cubic-bezier(0,0,0.5,1)"}, {"transform": "translateY(-12px)", "offset": 0.91, "easing": "cubic-bezier(0.5,0,1,1)"}, {"opacity": 1, "transform": "translateY(0)", "offset": 1}]
def frames_9():
    return [{"opacity": 0, "transform": "rotate(-360deg) scale(0.3)"}, {"opacity": 1, "transform": "rotate(0) scale(1)"}]
def frames_10():
    return [{"opacity": 0, "transform": "scale(0.1) rotate(-90deg)"}, {"opacity": 1, "transform": "scale(1) rotate(0)"}]
def frames_11():
    return [{"transform": "scale(1)"}, {"transform": "scale(1.14)", "offset": 0.5}, {"transform": "scale(1)"}]
def frames_12():
    return [{"transform": "rotate(0)"}, {"transform": "rotate(-6deg)"}, {"transform": "rotate(6deg)"}, {"transform": "rotate(-5deg)"}, {"transform": "rotate(4deg)"}, {"transform": "rotate(0)"}]
def frames_13():
    return [{"transform": "rotate(0)"}, {"transform": "rotate(360deg)"}]
def frames_14():
    return [{"opacity": 1}, {"opacity": 0.15}, {"opacity": 1}, {"opacity": 0.15}, {"opacity": 1}]
def frames_15():
    return [{"opacity": 1}, {"opacity": 0}]
def frames_16(el, a):
    o = offscreen(el, a.dir or "right")
    return [{"transform": "translate(0,0)"}, {"transform": "translate(" + o[0] + "px," + o[1] + "px)"}]
def frames_17():
    return [{"opacity": 1, "transform": "scale(1)"}, {"opacity": 0, "transform": "scale(0.2)"}]
def frames_18(el, a):
    return [{"clipPath": "inset(0 0 0 0)"}, {"clipPath": wipeFrom(a.dir)}]
def frames_19():
    return [{"opacity": 1, "transform": "scale(1) rotate(0)"}, {"opacity": 0, "transform": "scale(0.1) rotate(90deg)"}]
EFFECTS = {"appear": {"label": "Appear", "kind": "entrance", "icon": "✦", "frames": frames_2, "dur": 0.01}, "fade": {"label": "Fade", "kind": "entrance", "icon": "◐", "frames": frames_3}, "fly": {"label": "Fly In", "kind": "entrance", "icon": "➜", "dirs": True, "ease": SPRING, "frames": frames_4}, "float": {"label": "Float In", "kind": "entrance", "icon": "⇡", "ease": EASE, "frames": frames_5}, "zoom": {"label": "Zoom", "kind": "entrance", "icon": "⊕", "ease": SPRING, "frames": frames_6}, "wipe": {"label": "Wipe", "kind": "entrance", "icon": "▤", "dirs": True, "frames": frames_7}, "bounce": {"label": "Bounce", "kind": "entrance", "icon": "⤓", "ease": "linear", "frames": frames_8, "dur": 1.1}, "spin": {"label": "Spin In", "kind": "entrance", "icon": "↻", "ease": SPRING, "frames": frames_9, "dur": 0.9}, "grow": {"label": "Grow & Turn", "kind": "entrance", "icon": "✺", "ease": SPRING, "frames": frames_10}, "pulse": {"label": "Pulse", "kind": "emphasis", "icon": "◎", "ease": "ease-in-out", "frames": frames_11}, "teeter": {"label": "Teeter", "kind": "emphasis", "icon": "⟲", "ease": "ease-in-out", "frames": frames_12, "dur": 0.9}, "emSpin": {"label": "Spin", "kind": "emphasis", "icon": "⟳", "ease": EASE, "frames": frames_13, "dur": 1}, "flash": {"label": "Flash", "kind": "emphasis", "icon": "ϟ", "ease": "linear", "frames": frames_14, "dur": 0.9}, "fadeOut": {"label": "Fade Out", "kind": "exit", "icon": "◑", "frames": frames_15}, "flyOut": {"label": "Fly Out", "kind": "exit", "icon": "⇢", "dirs": True, "ease": "cubic-bezier(0.6,0,0.9,0.5)", "frames": frames_16}, "zoomOut": {"label": "Zoom Out", "kind": "exit", "icon": "⊖", "ease": "cubic-bezier(0.6,0,0.9,0.5)", "frames": frames_17}, "wipeOut": {"label": "Wipe Out", "kind": "exit", "icon": "▥", "dirs": True, "frames": frames_18}, "shrinkOut": {"label": "Shrink & Turn", "kind": "exit", "icon": "✷", "ease": "cubic-bezier(0.6,0,0.9,0.5)", "frames": frames_19}}
TRANSITIONS = {"none": {"label": "None"}, "fade": {"label": "Fade"}, "push": {"label": "Push", "dirs": True}, "wipe": {"label": "Wipe", "dirs": True}, "split": {"label": "Split", "dirs": True}, "reveal": {"label": "Reveal", "dirs": True}, "cover": {"label": "Cover", "dirs": True}, "zoom": {"label": "Zoom"}, "flip": {"label": "Flip", "dirs": True}, "cube": {"label": "Cube", "dirs": True}, "gallery": {"label": "Gallery", "dirs": True}, "vortex": {"label": "Vortex"}, "morph": {"label": "Morph"}}
# ---------- Rendering a slide (same look as the editor!) ----------
def renderSlide(slide):
    root = document.createElement("div")
    root.className = "as-slide"
    bg = document.createElement("div")
    bg.className = "as-bg"
    bg.style.background = slide.background
    root.appendChild(bg)
    map = {}
    def compare_a(a, b):
        return (a.zIndex or 0) - (b.zIndex or 0)
    def each_el(el):
        div = document.createElement("div")
        div.className = "slide-element as-el"
        div.style.top = el.top + "px"
        div.style.left = el.left + "px"
        if el.width:
            div.style.width = el.width + "px"
        if el.height:
            div.style.height = el.height + "px"
        div.style.zIndex = el.zIndex or 1
        div.style.fontSize = el.fontSize or "18px"
        div.style.color = el.color or "#ffffff"
        if el.fontFamily:
            div.style.fontFamily = el.fontFamily
        if el.lineHeight:
            div.style.lineHeight = String(el.lineHeight)
        if typeof(applyElFx) == "function":
            applyElFx(div, el)
        if el.type == "shape" and typeof(getSvgShapeMarkup) == "function":
            svg = document.createElement("div")
            svg.className = "slide-svg-container"
            if el.shapeType == "chip":
                svg.classList.add("chip-glass")
                r = cornerRadiiFor(el)
                svg.style.borderRadius = r.rx + "% / " + r.ry + "%"
            st = computeStrokeFor(el)
            svg.innerHTML = getSvgShapeMarkup(el.shapeType, el.fillColor or "#38bdf8", st.css, st.width, cornerRadiiFor(el), computeInnerFor(el))
            try:
                applyBgBlur(svg, el)
            except Exception as e:
                pass
            div.appendChild(svg)
        span = document.createElement("span")
        span.className = "slide-text-content"
        span.innerHTML = el.content or ""
        if el.textAlign:
            span.style.textAlign = el.textAlign
        div.appendChild(span)
        root.appendChild(div)
        map[el.id] = div
    [*slide.elements].sort(compare_a).forEach(each_el)
    # Keydown Next: live values, custom tags and ::blocks in the show too
    try:
        if window.AmberKeydown and window.AmberKeydown.next:
            window.AmberKeydown.next(root)
    except Exception as e:
        pass
    # the slide's Annotate drawing, on top of everything (amber-annotate.js)
    try:
        if window.AmberAnnotate:
            ink = window.AmberAnnotate.showLayer(slide)
            if ink:
                root.insertAdjacentHTML("beforeend", ink)
    except Exception as e:
        pass
    return {"root": root, "bg": bg, "map": map, "slide": slide}
# ---------- Build the click steps for a slide ----------
# Every animation on the slide, in play order (objects can have several!)
def entries(slide):
    out = []
    def each_el_2(el):
        def each_a(a):
            if a and EFFECTS[a.effect]:
                out.push({"el": el, "a": a})
        (el.anims or []).forEach(each_a)
    slide.elements.forEach(each_el_2)
    def compare_x(x, y):
        return (x.a.order or 0) - (y.a.order or 0)
    return out.sort(compare_x)
def buildSteps(slide):
    steps = []
    cur = None
    lastStart = 0
    lastEnd = 0
    def each_en(en):
        el = en.el
        a = en.a
        if not cur or a.start == "click":
            cur = {"auto": not steps.length and a.start != "click", "items": [], "total": 0}
            steps.push(cur)
            lastStart = 0
            lastEnd = 0
        # With Previous = same start time, After Previous = when the last one ends!
        base = lastEnd if a.start == "after" else (lastStart if a.start == "with" else 0)
        dur = 0.01 if a.effect == "appear" else a.duration
        at = base + (a.delay or 0)
        cur.items.push({"el": el, "a": a, "at": at, "dur": dur})
        lastStart = at
        lastEnd = at + dur
        cur.total = Math.max(cur.total, lastEnd)
    entries(slide).forEach(each_en)
    return steps
# Before anything plays: objects whose FIRST animation is an entrance hide!
def initialState(r, steps):
    seen = {}
    def each_st(st):
        def each_it(it):
            if seen[it.el.id]:
                return
            seen[it.el.id] = True
            if EFFECTS[it.a.effect].kind == "entrance" and r.map[it.el.id]:
                r.map[it.el.id].style.visibility = "hidden"
        st.items.forEach(each_it)
    steps.forEach(each_st)
# "Everything played": an object whose LAST animation is an exit stays gone!
def finalState(r, steps):
    last = {}
    def each_st_2(st):
        def each_it_2(it):
            last[it.el.id] = it
        st.items.forEach(each_it_2)
    steps.forEach(each_st_2)
    def each_id(id):
        n = r.map[id]
        if n:
            n.style.visibility = "hidden" if EFFECTS[last[id].a.effect].kind == "exit" else ""
    Object.keys(last).forEach(each_id)
def playStep(r, step, running):
    promises = []
    def each_it_3(it):
        n = r.map[it.el.id]
        if not n:
            return
        fx = EFFECTS[it.a.effect]
        n.style.visibility = ""
        anim = n.animate(fx.frames(it.el, it.a), {"duration": Math.max(10, it.dur * 1000), "delay": it.at * 1000, "easing": fx.ease or EASE, "fill": "forwards" if fx.kind == "exit" else "backwards"})
        running.push(anim)
        if fx.kind == "exit":
            def then_2():
                n.style.visibility = "hidden"
                anim.cancel()
            def on_error():
                pass
            anim.finished.then(then_2).catch(on_error)
        def on_error_2():
            pass
        promises.push(anim.finished.catch(on_error_2))
    step.items.forEach(each_it_3)
    return Promise.all(promises)
# ---------- Transitions ----------
def morphKey(el):
    return el.morphId or el.id
def runTransition(stage, from_, to, tr, running):
    type = tr.type if tr and tr.type else "none"
    dur = Math.max(100, (tr.duration if tr and tr.duration else 0.8) * 1000)
    d = DIRS[tr and tr.dir or "left"] or DIRS.left
    anims = []
    def A(node, frames, opts):
        a = node.animate(frames, Object.assign({"duration": dur, "easing": EASE, "fill": "both"}, opts or {}))
        anims.push(a)
        running.push(a)
        return a
    def pct(x, y):
        return "translate(" + x * 100 + "%," + y * 100 + "%)"
    to.root.style.zIndex = 2
    if from_:
        from_.root.style.zIndex = 1
    if not from_ or type == "none":
        # No transition: just appear!
        pass
    elif type == "fade":
        A(to.root, [{"opacity": 0}, {"opacity": 1}], {"easing": "ease-in-out"})
    elif type == "push":
        A(from_.root, [{"transform": "none"}, {"transform": pct(d[0], d[1])}])
        A(to.root, [{"transform": pct(-d[0], -d[1])}, {"transform": "none"}])
    elif type == "cover":
        A(to.root, [{"transform": pct(-d[0], -d[1]), "boxShadow": "0 0 0 rgba(0,0,0,0)"}, {"transform": "none", "boxShadow": "0 0 60px rgba(0,0,0,0.5)"}])
    elif type == "reveal":
        from_.root.style.zIndex = 3
        A(from_.root, [{"transform": "none", "opacity": 1}, {"transform": pct(d[0], d[1]), "opacity": 0.6}])
    elif type == "wipe":
        const start = {"-1,0": "inset(0 0 0 100%)", "1,0": "inset(0 100% 0 0)", "0,-1": "inset(100% 0 0 0)", "0,1": "inset(0 0 100% 0)"}[d.join(",")]
        A(to.root, [{"clipPath": start}, {"clipPath": "inset(0 0 0 0)"}])
    elif type == "split":
        const start = "inset(0 50% 0 50%)" if d[0] != 0 else "inset(50% 0 50% 0)"
        A(to.root, [{"clipPath": start}, {"clipPath": "inset(0 0 0 0)"}])
    elif type == "zoom":
        A(from_.root, [{"transform": "scale(1)", "opacity": 1}, {"transform": "scale(1.35)", "opacity": 0}])
        A(to.root, [{"transform": "scale(0.35)", "opacity": 0}, {"transform": "scale(1)", "opacity": 1}], {"easing": SPRING})
    elif type == "flip":
        const ax = "rotateY" if d[0] != 0 else "rotateX"
        sgn = 1 if d[0] + d[1] < 0 else -1
        A(from_.root, [{"transform": "perspective(1400px) " + ax + "(0)"}, {"transform": "perspective(1400px) " + ax + "(" + 90 * sgn + "deg)"}], {"duration": dur / 2, "easing": "ease-in"})
        A(to.root, [{"transform": "perspective(1400px) " + ax + "(" + -90 * sgn + "deg)"}, {"transform": "perspective(1400px) " + ax + "(0)"}], {"duration": dur / 2, "delay": dur / 2, "easing": "ease-out"})
    elif type == "cube":
        horiz = d[0] != 0
        const ax = "rotateY" if horiz else "rotateX"
        s = 1 if d[0] + d[1] < 0 else -1
        from_.root.style.transformOrigin = ("0% 50%" if s > 0 else "100% 50%") if horiz else ("50% 0%" if s > 0 else "50% 100%")
        to.root.style.transformOrigin = ("100% 50%" if s > 0 else "0% 50%") if horiz else ("50% 100%" if s > 0 else "50% 0%")
        def fn_k(k):
            return "translateX(" + k * 100 + "%)" if horiz else "translateY(" + k * 100 + "%)"
        mv = fn_k
        A(from_.root, [{"transform": "perspective(1600px) " + mv(0) + " " + ax + "(0)"}, {"transform": "perspective(1600px) " + mv(-s * (1 if horiz else 1)) + " " + ax + "(" + (-90 * s if horiz else 90 * s) + "deg)"}], {"easing": "ease-in-out"})
        A(to.root, [{"transform": "perspective(1600px) " + mv(s) + " " + ax + "(" + (90 * s if horiz else -90 * s) + "deg)"}, {"transform": "perspective(1600px) " + mv(0) + " " + ax + "(0)"}], {"easing": "ease-in-out"})
    elif type == "gallery":
        A(from_.root, [{"transform": "none"}, {"transform": pct(d[0] * 1.1, d[1] * 1.1) + " scale(0.78)", "offset": 1}])
        A(to.root, [{"transform": pct(-d[0] * 1.1, -d[1] * 1.1) + " scale(0.78)"}, {"transform": "scale(0.78)", "offset": 0.55}, {"transform": "none"}])
    elif type == "vortex":
        A(from_.root, [{"transform": "rotate(0) scale(1)", "opacity": 1, "filter": "blur(0)"}, {"transform": "rotate(200deg) scale(0)", "opacity": 0, "filter": "blur(6px)"}], {"easing": "ease-in"})
        A(to.root, [{"transform": "rotate(-200deg) scale(0)", "opacity": 0}, {"transform": "rotate(0) scale(1)", "opacity": 1}], {"delay": dur * 0.35, "easing": SPRING})
    elif type == "morph":
        # Morph: matching objects glide from their old spot to the new one!
        fromEls = {}
        def each_e(e):
            fromEls[morphKey(e)] = e
        from_.slide.elements.forEach(each_e)
        matched = {}
        def each_e_2(e):
            n = to.map[e.id]
            old = fromEls[morphKey(e)]
            if not n:
                return
            if old:
                matched[old.id] = True
                sx = (old.width or 1) / (e.width or 1)
                sy = (old.height or 1) / (e.height or 1)
                n.style.transformOrigin = "0 0"
                A(n, [{"transform": "translate(" + (old.left - e.left) + "px," + (old.top - e.top) + "px) scale(" + sx + "," + sy + ")", "color": old.color or "#fff"}, {"transform": "none", "color": e.color or "#fff"}], {"easing": "cubic-bezier(0.45,0,0.2,1)"})
            else:
                A(n, [{"opacity": 0}, {"opacity": 1}], {"delay": dur * 0.35, "duration": dur * 0.65})
        to.slide.elements.forEach(each_e_2)
        def each_e_3(e):
            n = from_.map[e.id]
            if not n:
                return
            if matched[e.id]:
                n.style.visibility = "hidden"
            else:
                A(n, [{"opacity": 1}, {"opacity": 0}], {"duration": dur * 0.5})
        from_.slide.elements.forEach(each_e_3)
        A(to.bg, [{"opacity": 0}, {"opacity": 1}], {"easing": "ease-in-out"})
    def map_a(a):
        def on_error_3():
            pass
        return a.finished.catch(on_error_3)
    def then_3():
        def each_a_2(a):
            try:
                a.cancel()
            except Exception as e:
                pass
        anims.forEach(each_a_2)
        to.root.style.transformOrigin = ""
    return Promise.all(anims.map(map_a)).then(then_3)
# ---------- Preferences ----------
PREF_KEY = "amber_show_prefs"
def fn():
    try:
        return JSON.parse(localStorage.getItem(PREF_KEY) or "{}") or {}
    except Exception as e:
        return {}
prefs = Object.assign({"loop": False, "fullscreen": True, "hud": True}, fn())
def savePrefs():
    try:
        localStorage.setItem(PREF_KEY, JSON.stringify(prefs))
    except Exception as e:
        pass
# ---------- The full-screen show ----------
show = None
def deck():
    return window.Amber.getSlides() if window.Amber and window.Amber.getSlides else []
def visibleIndex(i, dir):
    s = deck()
    while i >= 0 and i < s.length and s[i].hidden:
        i += dir
    return i if i >= 0 and i < s.length else -1
def fit(stage, box):
    w = box.width if box else window.innerWidth
    h = box.height if box else window.innerHeight
    sc = Math.min(w / V_W, h / V_H)
    stage.style.transform = "translate(-50%, -50%) scale(" + sc + ")"
def enterSlide(i, withTransition):
    s = deck()
    slide = s[i]
    if not slide:
        return
    clearTimeout(show.timer)
    finishRunning()
    r = renderSlide(slide)
    steps = buildSteps(slide)
    initialState(r, steps)
    show.stage.appendChild(r.root)
    from_ = show.cur
    show.cur = r
    show.index = i
    show.steps = steps
    show.step = 0
    show.counter.textContent = i + 1 + " / " + s.length
    tr = slide.transition if withTransition else None
    show.busy = True
    def then_4():
        if from_ and from_.root.parentNode:
            from_.root.remove()
        show.busy = False
        if show.cur != r:
            return
        if steps[0] and steps[0].auto:
            show.step = 1
            playStep(r, steps[0], show.running).then(scheduleAdvance)
        else:
            scheduleAdvance()
    runTransition(show.stage, from_, r, tr, show.running).then(then_4)
def scheduleAdvance():
    if not show:
        return
    clearTimeout(show.timer)
    slide = deck()[show.index]
    t = slide and slide.transition and slide.transition.advanceAfter
    if t != None:
        def later():
            next()
        show.timer = setTimeout(later, t * 1000)
def finishRunning():
    if not show:
        return
    def each_a_3(a):
        try:
            a.finish()
        except Exception as e:
            pass
    show.running.forEach(each_a_3)
    show.running = []
def next():
    if not show:
        return
    if show.ended:
        exit()
        return
    def any_a(a):
        return a.playState == "running"
    if show.busy or show.running.some(any_a):
        # Clicking mid-animation jumps it to the end, like PowerPoint!
        finishRunning()
        return
    if show.step < show.steps.length:
        st = show.steps[(show.step++)]
        playStep(show.cur, st, show.running).then(scheduleAdvance)
        return
    ni = visibleIndex(show.index + 1, 1)
    if ni == -1 and prefs.loop:
        ni = visibleIndex(0, 1)
    if ni == -1:
        endScreen()
        return
    enterSlide(ni, True)
def prev():
    if not show:
        return
    if show.ended:
        show.ended = False
        show.endEl.hidden = True
        return
    pi = visibleIndex(show.index - 1, -1)
    if pi == -1:
        return
    goTo(pi, True)
def goTo(i, built):
    enterSlide(i, False)
    if built:
        finishRunning()
        finalState(show.cur, show.steps)
        show.step = show.steps.length
def endScreen():
    clearTimeout(show.timer)
    show.ended = True
    show.endEl.hidden = False
    show.endEl.classList.remove("in")
    void show.endEl.offsetWidth
    show.endEl.classList.add("in")
def onKey(e):
    if not show:
        return
    k = e.key
    def stop():
        e.preventDefault()
        e.stopImmediatePropagation()
    if k == "ArrowRight" or k == "ArrowDown" or k == " " or k == "Enter" or k == "PageDown" or k == "n" or k == "N":
        stop()
        next()
    elif k == "ArrowLeft" or k == "ArrowUp" or k == "Backspace" or k == "PageUp" or k == "p" or k == "P":
        stop()
        prev()
    elif k == "Escape":
        stop()
        exit()
    elif k == "Home":
        stop()
        f = visibleIndex(0, 1)
        if f != -1:
            goTo(f, False)
    elif k == "End":
        stop()
        l = visibleIndex(deck().length - 1, -1)
        if l != -1:
            goTo(l, True)
    elif k == "b" or k == "B" or k == ".":
        stop()
        show.el.classList.toggle("as-black")
        show.el.classList.remove("as-white")
    elif k == "w" or k == "W" or k == ",":
        stop()
        show.el.classList.toggle("as-white")
        show.el.classList.remove("as-black")
    elif k == "F5" or (e.metaKey or e.ctrlKey):
        stop()
    else:
        stop()
def start(index):
    if show:
        return
    s = deck()
    if not s.length:
        return
    i = visibleIndex(Math.max(0, Math.min(s.length - 1, index | 0)), 1)
    if i == -1:
        i = visibleIndex(0, 1)
    if i == -1:
        if window.OfficeShell:
            window.OfficeShell.toast("Every slide is hidden! Unhide one to present!")
        return
    try:
        if typeof(playAeroClickSound) == "function":
            playAeroClickSound(850, 0.12)
    except Exception as e:
        pass
    el = document.createElement("div")
    el.className = "amber-show"
    el.innerHTML = "<div class=\"as-stage\"></div><div class=\"as-end\" hidden><b>End of slide show</b><span>Click or press any key to exit!</span></div>" + "<div class=\"as-hud\"><button type=\"button\" data-as=\"prev\" title=\"Previous (←)\">‹</button><span class=\"as-count\"></span><button type=\"button\" data-as=\"next\" title=\"Next (→ or Space)\">›</button><button type=\"button\" data-as=\"black\" title=\"Black screen (B)\">●</button><button type=\"button\" data-as=\"exit\" class=\"as-exit\" title=\"End show (Esc)\">✕ End</button></div>"
    document.body.appendChild(el)
    show = {"el": el, "stage": el.querySelector(".as-stage"), "counter": el.querySelector(".as-count"), "endEl": el.querySelector(".as-end"), "running": [], "cur": None, "index": i, "steps": [], "step": 0, "timer": None, "ended": False, "busy": False}
    fit(show.stage)
    def on_click(e):
        b = e.target.closest("[data-as]")
        if b:
            e.stopPropagation()
            a = b.dataset.as
            if a == "prev":
                prev()
            elif a == "next":
                next()
            elif a == "black":
                el.classList.toggle("as-black")
            else:
                exit()
            return
        next()
    el.addEventListener("click", on_click)
    def on_contextmenu(e):
        e.preventDefault()
        prev()
    el.addEventListener("contextmenu", on_contextmenu)
    idle = None
    def on_mousemove():
        el.classList.add("as-hud-on")
        clearTimeout(idle)
        def later_2():
            el.classList.remove("as-hud-on")
        idle = setTimeout(later_2, 2200)
    el.addEventListener("mousemove", on_mousemove)
    document.addEventListener("keydown", onKey, True)
    window.addEventListener("resize", onResize)
    if prefs.fullscreen and el.requestFullscreen:
        def then_5():
            show and (show.fs := True)
        def on_error_4():
            pass
        el.requestFullscreen().then(then_5).catch(on_error_4)
    document.addEventListener("fullscreenchange", onFs)
    def frame():
        el.classList.add("in")
    requestAnimationFrame(frame)
    enterSlide(i, False)
def onResize():
    if show:
        fit(show.stage)
def onFs():
    if show and show.fs and not document.fullscreenElement:
        exit()
def exit():
    if not show:
        return
    s = show
    show = None
    clearTimeout(s.timer)
    def each_a_4(a):
        try:
            a.cancel()
        except Exception as e:
            pass
    s.running.forEach(each_a_4)
    document.removeEventListener("keydown", onKey, True)
    window.removeEventListener("resize", onResize)
    document.removeEventListener("fullscreenchange", onFs)
    if document.fullscreenElement:
        try:
            document.exitFullscreen()
        except Exception as e:
            pass
    s.el.classList.add("out")
    def later_3():
        s.el.remove()
    setTimeout(later_3, 260)
    try:
        if typeof(playAeroClickSound) == "function":
            playAeroClickSound(450, 0.08)
    except Exception as e:
        pass
    # Land the editor on the slide you ended on, like PowerPoint!
    try:
        if typeof(activeSlideIndex) != "undefined" and s.index != activeSlideIndex and window.Amber and window.Amber.goToSlide:
            window.Amber.goToSlide(s.index)
    except Exception as e:
        pass
# ---------- Previews on the editing canvas ----------
preview = None
def stopPreview():
    if not preview:
        return
    p = preview
    preview = None
    def each_a_5(a):
        try:
            a.cancel()
        except Exception as e:
            pass
    p.running.forEach(each_a_5)
    p.el.classList.add("out")
    def later_4():
        p.el.remove()
    setTimeout(later_4, 220)
# Plays a slide's transition and/or animations right over the editor canvas!
def previewSlide(i, opts):
    opts = opts or {}
    stopPreview()
    canvas = document.getElementById("slide-canvas")
    s = deck()
    if not canvas or not s[i]:
        return
    box = canvas.getBoundingClientRect()
    el = document.createElement("div")
    el.className = "as-preview"
    el.style.left = box.left + "px"
    el.style.top = box.top + "px"
    el.style.width = box.width + "px"
    el.style.height = box.height + "px"
    el.innerHTML = "<div class=\"as-stage\"></div><span class=\"as-prev-tag\">Preview</span>"
    document.body.appendChild(el)
    stage = el.querySelector(".as-stage")
    fit(stage, box)
    p = (preview := {"el": el, "running": []})
    el.addEventListener("click", stopPreview)
    slide = s[i]
    r = renderSlide(slide)
    steps = [] if opts.animations == False else buildSteps(slide)
    initialState(r, steps)
    from_ = None
    if opts.transition != False and slide.transition:
        pi = i - 1 if i > 0 else -1
        from_ = renderSlide(s[pi]) if pi >= 0 else renderSlide({"background": "#000", "elements": []})
        stage.appendChild(from_.root)
    stage.appendChild(r.root)
    def then_6():
        from_.root.remove()
    go = runTransition(stage, from_, r, slide.transition, p.running).then(then_6) if from_ else Promise.resolve()
    def then_7():
        chain = Promise.resolve()
        def each_st_3(st, k):
            def then_8():
                if preview != p:
                    return
                def fn_res(res):
                    setTimeout(res, 0 if k == 0 and st.auto else 280)
                def then_9():
                    if preview == p:
                        return playStep(r, st, p.running)
                return Promise(fn_res).then(then_9)
            chain = chain.then(then_8)
        steps.forEach(each_st_3)
        return chain
    def then_10():
        def later_5():
            if preview == p:
                stopPreview()
        setTimeout(later_5, 650)
    go.then(then_7).then(then_10)
# Plays one of an object's animations right on the canvas!
def previewElement(elData, a):
    canvas = document.getElementById("slide-canvas")
    a = a or elData and elData.anims and elData.anims[0]
    if not canvas or not elData or not a:
        return
    node = canvas.querySelector(".slide-element[data-el-id=\"" + elData.id + "\"]")
    fx = EFFECTS[a.effect]
    if not node or not fx:
        return
    node.animate(fx.frames(elData, a), {"duration": Math.max(10, (0.25 if a.effect == "appear" else a.duration) * 1000), "easing": fx.ease or EASE})
# Hook Amber's own Present buttons into the new show!
def start_presentation():
    start(activeSlideIndex if typeof(activeSlideIndex) != "undefined" else 0)
window.startPresentation = start_presentation
def exit_presentation():
    exit()
window.exitPresentation = exit_presentation
def next_slide():
    next()
window.nextSlide = next_slide
def prev_slide():
    prev()
window.prevSlide = prev_slide
def is_showing():
    return not not show
def state_2():
    return {"index": show.index, "step": show.step, "steps": show.steps.length, "ended": show.ended} if show else None
window.AmberShow = {"start": start, "exit": exit, "next": next, "prev": prev, "preview": previewSlide, "stopPreview": stopPreview, "previewElement": previewElement, "EFFECTS": EFFECTS, "TRANSITIONS": TRANSITIONS, "buildSteps": buildSteps, "entries": entries, "prefs": prefs, "savePrefs": savePrefs, "isShowing": is_showing, "state": state_2}
