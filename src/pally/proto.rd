# radix: js wrap
# Pally Animations (Unlicense / CC0): Figma-style interactions between pages. Every page is a state; a layer can say "on click / while hovering / after a delay / on a key,
# go to that page" and the layers that exist on both pages tween (Smart animate: position, size, turning, see-through, and a cross-fade when they look different).
# Play shows it in a full screen window, and "Interactive website (.html)" saves one single file that runs anywhere (hover, click, keys, links, easing, reduced motion).
# Data model: e.ix / page.ix = [ { on: 'click'|'hover'|'delay'|'key', ms, key, go: pageId|'next'|'prev'|'back'|'url', url, anim, dur, ease, delay } ].
js("'use strict'")
P = window.Palette
PL = window.PL
X = window.PallyPro
if (not P) or (not PL):
    return
def _cbzva9_1(id):
    return document.getElementById(id)
$ = _cbzva9_1
def esc(s):
    def _cbzva9_2(c):
        return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c]
    return String(s).replace(regex("[&<>\"]", "g"), _cbzva9_2)
def toast(m):
    if X and X.toast:
        X.toast(m)
ON = [["click", "On click"], ["hover", "While hovering"], ["delay", "After a delay"], ["key", "On a key press"]]
ON_PAGE = [["click", "On click anywhere"], ["delay", "After a delay"], ["key", "On a key press"]]
ANIMS = [["smart", "Smart animate"], ["dissolve", "Dissolve"], ["instant", "Instant"], ["pushl", "Push left"], ["pushr", "Push right"], ["pushu", "Push up"], ["pushd", "Push down"], ["slidel", "Slide in from right"], ["slider", "Slide in from left"], ["slideu", "Slide in from bottom"], ["slided", "Slide in from top"]]
EASES = [["ease-out", "Ease out"], ["ease-in", "Ease in"], ["ease-in-out", "Ease in and out"], ["ease", "Ease"], ["linear", "Linear"], ["back", "Back (overshoots)"], ["bounce", "Bounce"], ["elastic", "Elastic"], ["spring", "Spring"]]
# ==================================================================================================================================================
# THE PLAYER. It is also copied word for word into the saved website, so it must not use anything from outside itself.
# D = { pages: [ { id, w, h, bc, bgi, ix, els: [ { k, x, y, w, h, rot, op, i, pd, tx, ix } ] } ], imgs: [ data URLs ], start }
def protoPlayer(D, root, opt):
    opt = opt or {}
    doc0 = root.ownerDocument or document
    win = doc0.defaultView or window
    pages = D.pages
    byId = {}
    cur = -1
    busy = False
    queued = None
    hist = []
    timers = []
    keyList = []
    hov = None
    raf = 0
    dead = False
    ptr = None
    reduce = not (not (win.matchMedia and win.matchMedia("(prefers-reduced-motion: reduce)").matches))
    def _cbzva9_3(p, i):
        byId[p.id] = i
    pages.forEach(_cbzva9_3)
    css = (((((".pp-view{position:absolute;left:0;top:0;right:0;bottom:0;overflow:hidden;background:" + (opt.back or "#111")) + ";-webkit-user-select:none;user-select:none;-webkit-tap-highlight-color:transparent}") + ".pp-stage{position:absolute;left:0;top:0;transform-origin:0 0;overflow:hidden}") + ".pp-bg,.pp-layer{position:absolute;left:0;top:0;width:100%;height:100%}") + ".pp-el{position:absolute;transform-origin:50% 50%;pointer-events:none}.pp-el.pp-hit{pointer-events:auto;cursor:pointer}") + ".pp-el img{position:absolute;display:block;pointer-events:none;max-width:none;-webkit-user-drag:none}"
    st = doc0.createElement("style")
    st.textContent = css
    root.appendChild(st)
    view = doc0.createElement("div")
    view.className = "pp-view"
    stage = doc0.createElement("div")
    stage.className = "pp-stage"
    view.appendChild(stage)
    root.appendChild(view)
    # easing
    def bez(a, b, c, d):
        def _cbzva9_4(x):
            if x <= 0:
                return 0
            if x >= 1:
                return 1
            lo = 0
            hi = 1
            t = x
            cfor var n = 0; n < 24; n += 1:
                var cx = (((((3 * a) * t) * (1 - t)) * (1 - t)) + ((((3 * c) * t) * t) * (1 - t))) + ((t * t) * t)
                if Math.abs(cx - x) < 1e-5:
                    break
                if cx < x:
                    lo = t
                else:
                    hi = t
                t = (lo + hi) / 2
            return (((((3 * b) * t) * (1 - t)) * (1 - t)) + ((((3 * d) * t) * t) * (1 - t))) + ((t * t) * t)
        return _cbzva9_4
    def _cbzva9_5(t):
        return t
    def _cbzva9_6(t):
        s = 1.70158
        t -= 1
        return ((t * t) * (((s + 1) * t) + s)) + 1
    def _cbzva9_7(t):
        n = 7.5625
        d = 2.75
        if t < (1 / d):
            return (n * t) * t
        if t < (2 / d):
            t -= 1.5 / d
            return ((n * t) * t) + 0.75
        if t < (2.5 / d):
            t -= 2.25 / d
            return ((n * t) * t) + 0.9375
        t -= 2.625 / d
        return ((n * t) * t) + 0.984375
    def _cbzva9_8(t):
        return t if ((t == 0) or (t == 1)) else ((Math.pow(2, (-10) * t) * Math.sin(((t * 10) - 0.75) * ((2 * Math.PI) / 3))) + 1)
    def _cbzva9_9(t):
        return 1 if (t >= 1) else (1 - (Math.exp((-6.5) * t) * Math.cos(11 * t)))
    EASE = {"linear": _cbzva9_5, "ease": bez(0.25, 0.1, 0.25, 1), "ease-in": bez(0.42, 0, 1, 1), "ease-out": bez(0, 0, 0.58, 1), "ease-in-out": bez(0.42, 0, 0.58, 1), "back": _cbzva9_6, "bounce": _cbzva9_7, "elastic": _cbzva9_8, "spring": _cbzva9_9}
    def _cbzva9_10(v):
        return 0 if (v < 0) else (1 if (v > 1) else v)
    def _cbzva9_11(a, b, t):
        return a + ((b - a) * t)
    clamp = _cbzva9_10
    lerp = _cbzva9_11
    def bgStyle(p):
        return (("url(\"" + D.imgs[p.bgi]) + "\") 0 0/100% 100% no-repeat") if ((p.bgi >= 0) and (p.bgi != None)) else (p.bc or "#fff")
    def bgDiv(p):
        d = doc0.createElement("div")
        d.className = "pp-bg"
        d.style.background = bgStyle(p)
        return d
    def pic(src, el):
        im = doc0.createElement("img")
        w = Math.max(1, el.w)
        h = Math.max(1, el.h)
        pd = el.pd or 0
        im.src = src
        im.alt = ""
        im.draggable = False
        im.style.left = (((-pd) / w) * 100) + "%"
        im.style.top = (((-pd) / h) * 100) + "%"
        im.style.width = (((w + (2 * pd)) / w) * 100) + "%"
        im.style.height = (((h + (2 * pd)) / h) * 100) + "%"
        return im
    def setBox(d, b):
        d.style.left = b.x + "px"
        d.style.top = b.y + "px"
        d.style.width = Math.max(1, b.w) + "px"
        d.style.height = Math.max(1, b.h) + "px"
        d.style.transform = (("rotate(" + b.rot) + "deg)") if b.rot else ""
        d.style.opacity = clamp(b.op)
    def elNode(el):
        d = doc0.createElement("div")
        d.className = "pp-el"
        d.appendChild(pic(D.imgs[el.i], el))
        setBox(d, el)
        return d
    def fit():
        p = pages[0 if (cur < 0) else cur]
        vw = root.clientWidth or win.innerWidth
        vh = root.clientHeight or win.innerHeight
        k = Math.min(vw / p.w, vh / p.h)
        stage.style.width = p.w + "px"
        stage.style.height = p.h + "px"
        stage.style.transform = ("scale(" + k) + ")"
        stage.style.left = Math.round((vw - (p.w * k)) / 2) + "px"
        stage.style.top = Math.round((vh - (p.h * k)) / 2) + "px"
        stage.dataset.k = k
    def clearTimers():
        timers.forEach(clearTimeout)
        timers = []
    # the live page: layers you can click, hover, wait on
    def show(i):
        clearTimers()
        keyList = []
        cur = i
        p = pages[i]
        stage.innerHTML = ""
        stage.appendChild(bgDiv(p))
        fit()
        def _cbzva9_12(el):
            d = elNode(el)
            hit = False
            def _cbzva9_13(x):
                if x.on == "click":
                    hit = True
                    def _cbzva9_14(ev):
                        ev.stopPropagation()
                        fire(x, None)
                    d.addEventListener("click", _cbzva9_14)
                elif x.on == "hover":
                    hit = True
                    def _cbzva9_15():
                        if not hov:
                            fire(x, {"hover": el.k})
                    d.addEventListener("mouseenter", _cbzva9_15)
                    def _cbzva9_16(ev):
                        if not hov:
                            ev.stopPropagation()
                            fire(x, {"hover": el.k})
                    d.addEventListener("click", _cbzva9_16)
                elif x.on == "delay":
                    def _cbzva9_17():
                        fire(x, None)
                    timers.push(setTimeout(_cbzva9_17, x.ms if (x.ms >= 0) else 1000))
                elif x.on == "key":
                    keyList.push(x)
            (el.ix or []).forEach(_cbzva9_13)
            if hit:
                d.className += " pp-hit"
            stage.appendChild(d)
        p.els.forEach(_cbzva9_12)
        def _cbzva9_18(x):
            if x.on == "delay":
                def _cbzva9_19():
                    fire(x, None)
                timers.push(setTimeout(_cbzva9_19, x.ms if (x.ms >= 0) else 1000))
            elif x.on == "key":
                keyList.push(x)
        (p.ix or []).forEach(_cbzva9_18)
        def _cbzva9_20():
            def _cbzva9_21(x):
                if x.on == "click":
                    fire(x, None)
            (p.ix or []).forEach(_cbzva9_21)
        stage.onclick = _cbzva9_20
    def fire(x, extra):
        if dead:
            return
        if busy:
            queued = {"x": x, "extra": extra}
            return
        if not (extra and (extra.hover != None)):
            hov = None
        g = x.go
        to = -1
        back = False
        if g == "url":
            var u = String(x.url or "")
            if regex("^(https?:|mailto:|tel:|\\/|#|\\.)", "i").test(u):
                win.open(u, "_blank", "noopener")
            return
        if g == "next":
            to = cur + 1
        elif g == "prev":
            to = cur - 1
        elif g == "back":
            to = hist.pop() if hist.length else (-1)
            back = True
        elif g in byId:
            to = byId[g]
        if ((to < 0) or (to >= pages.length)) or (to == cur):
            return
        if not back:
            hist.push(cur)
        from_ = cur
        busy = True
        clearTimers()
        def _cbzva9_22():
            busy = False
            if extra and (extra.hover != None):
                hov = {"k": extra.hover, "from": from_, "x": x}
            if queued:
                var q = queued
                queued = None
                fire(q.x, q.extra)
        go(from_, to, x, _cbzva9_22)
    # the transition
    OPP = {"pushl": "pushr", "pushr": "pushl", "pushu": "pushd", "pushd": "pushu", "slidel": "slider", "slider": "slidel", "slideu": "slided", "slided": "slideu"}
    def runTween(dur, ease, frame, end):
        t0 = None
        cancelAnimationFrame(raf)
        js(r"""(function f(now) {
        if (dead) return; if (t0 === null) t0 = now; var r = dur <= 0 ? 1 : Math.min(1, (now - t0) / dur);
        frame(ease(r), r); if (r < 1) raf = requestAnimationFrame(f); else end();
      })(performance.now());""")
    def go(a, b, x, done):
        A = pages[a]
        B = pages[b]
        anim = "instant" if reduce else (x.anim or "smart")
        dur = Math.max(0, (+x.dur) if (x.dur >= 0) else 300)
        ease = EASE[x.ease] or EASE["ease-out"]
        wait = Math.max(0, (+x.delay) or 0)
        def _cbzva9_23():
            show(b)
            done()
        finish = _cbzva9_23
        if (anim == "instant") or (dur == 0):
            setTimeout(finish, wait)
            return
        def _cbzva9_24():
            keys = {}
            stage.innerHTML = ""
            stage.onclick = None
            def _cbzva9_25():
                cur = b
                fit()
                cur = a
            pages[b] and _cbzva9_25()
            if anim == "smart":
                var bgA = bgDiv(A)
                var bgB = bgDiv(B)
                bgB.style.opacity = 0
                stage.appendChild(bgA)
                stage.appendChild(bgB)
                var ma = {}
                def _cbzva9_26(e):
                    ma[e.k] = e
                A.els.forEach(_cbzva9_26)
                var items = []
                var mb = {}
                def _cbzva9_27(eb, j):
                    mb[eb.k] = 1
                    ea = ma[eb.k]
                    d = doc0.createElement("div")
                    d.className = "pp-el"
                    d.style.zIndex = 10000 + j
                    if ea:
                        var ia = pic(D.imgs[ea.i], ea)
                        var ib = None
                        d.appendChild(ia)
                        if ea.i != eb.i:
                            ib = pic(D.imgs[eb.i], eb)
                            ib.style.opacity = 0
                            d.appendChild(ib)
                        items.push({"d": d, "a": ea, "b": eb, "ia": ia if ib else None, "ib": ib, "tx": ea.tx or eb.tx})
                    else:
                        d.appendChild(pic(D.imgs[eb.i], eb))
                        items.push({"d": d, "a": {"x": eb.x, "y": eb.y, "w": eb.w, "h": eb.h, "rot": eb.rot, "op": 0}, "b": eb})
                    stage.appendChild(d)
                B.els.forEach(_cbzva9_27)
                def _cbzva9_28(ea, j):
                    if mb[ea.k]:
                        return
                    d = doc0.createElement("div")
                    d.className = "pp-el"
                    d.style.zIndex = j
                    d.appendChild(pic(D.imgs[ea.i], ea))
                    items.push({"d": d, "a": ea, "b": {"x": ea.x, "y": ea.y, "w": ea.w, "h": ea.h, "rot": ea.rot, "op": 0}})
                    stage.appendChild(d)
                A.els.forEach(_cbzva9_28)
                def _cbzva9_29(t):
                    bgB.style.opacity = clamp(t)
                    def _cbzva9_30(it):
                        s = it.a
                        e = it.b
                        setBox(it.d, {"x": lerp(s.x, e.x, t), "y": lerp(s.y, e.y, t), "w": lerp(s.w, e.w, t), "h": lerp(s.h, e.h, t), "rot": lerp(s.rot or 0, e.rot or 0, t), "op": lerp(s.op, e.op, t)})
                        if it.ib:
                            if it.tx:
                                it.ia.style.opacity = clamp(1 - t)
                                it.ib.style.opacity = clamp(t)
                            else:
                                it.ia.style.opacity = 1 if (t < 0.6) else clamp(1 - ((t - 0.6) / 0.4))
                                it.ib.style.opacity = clamp(t)
                    items.forEach(_cbzva9_30)
                var frame = _cbzva9_29
                frame(0)
                runTween(dur, ease, frame, finish)
                return
            # the other animations move or fade two whole pages
            def layer(p):
                l = doc0.createElement("div")
                l.className = "pp-layer"
                l.appendChild(bgDiv(p))
                def _cbzva9_31(el):
                    l.appendChild(elNode(el))
                p.els.forEach(_cbzva9_31)
                return l
            La = layer(A)
            Lb = layer(B)
            stage.appendChild(La)
            stage.appendChild(Lb)
            W = B.w
            H = B.h
            dir = {"l": [-1, 0], "r": [1, 0], "u": [0, -1], "d": [0, 1]}
            kind = "push" if (anim.slice(0, 4) == "push") else ("slide" if (anim.slice(0, 5) == "slide") else "dissolve")
            v = dir[anim.charAt(anim.length - 1)] or [0, 0]
            if kind == "slide":
                v = [-v[0], -v[1]]
            # "slide in from right" means the page moves left while it arrives
            def _cbzva9_32(t):
                if kind == "dissolve":
                    Lb.style.opacity = clamp(t)
                    return
                sx = v[0] * W
                sy = v[1] * H
                if kind == "push":
                    La.style.transform = ((("translate(" + (sx * t)) + "px,") + (sy * t)) + "px)"
                    Lb.style.transform = ((("translate(" + ((-sx) * (1 - t))) + "px,") + ((-sy) * (1 - t))) + "px)"
                else:
                    Lb.style.transform = ((("translate(" + ((-sx) * (1 - t))) + "px,") + ((-sy) * (1 - t))) + "px)"
            f2 = _cbzva9_32
            if kind == "dissolve":
                Lb.style.opacity = 0
            f2(0)
            runTween(dur, ease, f2, finish)
        var begin = _cbzva9_24
        if wait:
            setTimeout(begin, wait)
        else:
            begin()
    # hover: when the pointer leaves the layer (on the page it left, or the one it went to), return
    def hoverCheck():
        if ((not hov) or busy) or (not ptr):
            return
        k = (+stage.dataset.k) or 1
        r = stage.getBoundingClientRect()
        px = (ptr.x - r.left) / k
        py = (ptr.y - r.top) / k
        inside = False
        def _cbzva9_33(p):
            def _cbzva9_34(e):
                if ((((e.k == hov.k) and (px >= e.x)) and (px <= (e.x + e.w))) and (py >= e.y)) and (py <= (e.y + e.h)):
                    inside = True
            p.els.forEach(_cbzva9_34)
        [pages[cur], pages[hov.from]].forEach(_cbzva9_33)
        if inside:
            return
        h = hov
        hov = None
        x = {}
        forin q in h.x:
            x[q] = h.x[q]
        x.go = "back"
        x.anim = OPP[x.anim] or x.anim
        fire(x, None)
    def _cbzva9_35(e):
        ptr = {"x": e.clientX, "y": e.clientY}
        hoverCheck()
    view.addEventListener("mousemove", _cbzva9_35)
    def _cbzva9_36():
        ptr = {"x": -1e6, "y": -1e6}
        hoverCheck()
    view.addEventListener("mouseleave", _cbzva9_36)
    def onKey(e):
        k = "Space" if (e.key == " ") else e.key
        def _cbzva9_37(x):
            if String(x.key or "").toLowerCase() == String(k).toLowerCase():
                e.preventDefault()
                fire(x, None)
        keyList.slice().forEach(_cbzva9_37)
    doc0.addEventListener("keydown", onKey)
    win.addEventListener("resize", fit)
    # wait for the pictures, then start
    left = D.imgs.length
    started = False
    def begin():
        if started or dead:
            return
        started = True
        show(Math.max(0, Math.min(pages.length - 1, (opt.start or D.start) or 0)))
    if not left:
        begin()
    else:
        def _cbzva9_38(u):
            im = new Image()
            def _cbzva9_39():
                js(r"""if (--left <= 0) begin();""")
            im.onload = im.onerror = _cbzva9_39
            im.src = u
        D.imgs.forEach(_cbzva9_38)
    setTimeout(begin, 4000)
    def _cbzva9_40(id):
        if id in byId:
            clearTimers()
            busy = False
            show(byId[id])
    def _cbzva9_41():
        dead = True
        clearTimers()
        cancelAnimationFrame(raf)
        doc0.removeEventListener("keydown", onKey)
        win.removeEventListener("resize", fit)
        st.remove()
        view.remove()
    return {"go": _cbzva9_40, "destroy": _cbzva9_41}
# ==================================================================================================================================================
# turning the design into player data
def clean(ix):
    def _cbzva9_42(x):
        return x and x.on
    def _cbzva9_43(x):
        return {"on": x.on, "go": x.go or "next", "url": x.url or "", "ms": (+x.ms) if (x.ms >= 0) else 1000, "key": x.key or "", "anim": x.anim or "smart", "dur": (+x.dur) if (x.dur >= 0) else 300, "ease": x.ease or "ease-out", "delay": (+x.delay) if (x.delay >= 0) else 0}
    return (ix or []).filter(_cbzva9_42).map(_cbzva9_43)
def padFor(e, w, h):
    p = (6 + (Math.max(w, h) * 0.06)) + ((e.sw or 0) * 1.2)
    if e.shadow:
        p += (((e.shadow.b or 0) * 2) + Math.abs(e.shadow.x or 0)) + Math.abs(e.shadow.y or 0)
    if PL.hasFxs and PL.hasFxs(e):
        p += 70
    if e.blur:
        p += e.blur * 3
    return Math.round(Math.min(220, p))
def anyInteraction(d):
    def _cbzva9_44(p):
        def _cbzva9_45(e):
            return e.ix and e.ix.length
        return (p.ix and p.ix.length) or p.els.some(_cbzva9_45)
    return d.pages.some(_cbzva9_44)
async def buildData(onStep):
    def _cbzva9_46(id):
        return IMG[id]
    d = P.doc()
    IMG = P.IMG() or {}
    imgs = []
    seen = {}
    made = {}
    imgSrc = _cbzva9_46
    def _cbzva9_47(url):
        if seen[url] == None:
            seen[url] = imgs.length
            imgs.push(url)
        return seen[url]
    put = _cbzva9_47
    out = {"name": d.name or "Untitled design", "start": d.cur or 0, "pages": [], "imgs": imgs}
    cfor var pi = 0; pi < d.pages.length; pi += 1:
        var p = d.pages[pi]
        var pp = {"id": p.id, "w": Math.max(1, Math.round(p.w)), "h": Math.max(1, Math.round(p.h)), "bgi": -1, "bc": "#ffffff", "ix": clean(p.ix), "els": []}
        var counts = {}
        if p.bg and (p.bg.t == "solid"):
            pp.bc = p.bg.c
        else:
            var bgc = await PL.renderPage(Object.assign({}, p, {"els": []}), Math.min(1.5, 2600 / Math.max(p.w, p.h)), imgSrc)
            pp.bgi = put(bgc.toDataURL("image/jpeg", 0.9))
        cfor var j = 0; j < p.els.length; j += 1:
            var e = p.els[j]
            if ((not e) or e.hidden) or (e.type == "adjust"):
                continue
            var w = Math.max(1, e.w or 1)
            var h = Math.max(1, e.h or 1)
            var pd = padFor(e, w, h)
            var sig = (JSON.stringify(Object.assign({}, e, {"x": 0, "y": 0, "rot": 0, "opacity": 1, "id": "", "ix": None, "name": "", "sk": "", "locked": False})) + "|") + pd
            var hit = made[sig]
            if hit == None:
                var s = Math.max(0.25, Math.min(2, 3000 / (Math.max(w, h) + (2 * pd))))
                var c = Object.assign({}, e, {"x": pd, "y": pd, "w": w, "h": h, "rot": 0, "opacity": 1, "ix": undefined})
                var cv = await PL.renderPage({"id": "x", "w": w + (2 * pd), "h": h + (2 * pd), "bg": {"t": "solid", "c": "rgba(0,0,0,0)"}, "els": [c]}, s, imgSrc)
                hit = made[sig] = put(cv.toDataURL("image/png"))
            var base = ((e.name and String(e.name)) or e.sk) or e.id
            counts[base] = (counts[base] or 0) + 1
            pp.els.push({"k": (base + "#") + counts[base], "x": e.x, "y": e.y, "w": w, "h": h, "rot": e.rot or 0, "op": 1 if (e.opacity == None) else e.opacity, "i": hit, "pd": pd, "tx": 1 if (e.type == "text") else 0, "ix": clean(e.ix)})
        out.pages.push(pp)
        if onStep:
            onStep(pi + 1, d.pages.length)
    return out
# ---------- Play ----------
ov = None
ctl = None
def stop():
    if ctl:
        ctl.destroy()
        ctl = None
    if ov:
        ov.remove()
        ov = None
    document.removeEventListener("keydown", onEsc, True)
def onEsc(e):
    if ov and (e.key == "Escape"):
        e.preventDefault()
        e.stopPropagation()
        stop()
async def play():
    if ov:
        return
    def _cbzva9_48(p):
        def _cbzva9_49(e):
            return e.ix and e.ix.length
        return (p.ix and p.ix.length) or p.els.some(_cbzva9_49)
    d = P.doc()
    has = d.pages.some(_cbzva9_48)
    if not has:
        toast("Pick a layer, open Prototype in its properties and press Add interaction first!")
        return
    toast("Getting your animation ready!")
    var D
    try:
        D = await buildData()
    except Exception as err:
        toast("I could not get the animation ready: " + (err.message if (err and err.message) else err))
        return
    if ov:
        return
    ov = document.createElement("div")
    ov.className = "ppov"
    ov.style.cssText = "position:fixed;left:0;top:0;right:0;bottom:0;z-index:9999;background:#000"
    x = document.createElement("button")
    x.type = "button"
    x.title = "Leave (Esc)"
    x.textContent = "×"
    x.style.cssText = "position:absolute;right:14px;top:12px;z-index:5;width:38px;height:38px;border:0;border-radius:50%;background:rgba(255,255,255,.18);color:#fff;font-size:24px;line-height:1;cursor:pointer"
    x.onclick = stop
    ov.appendChild(x)
    document.body.appendChild(ov)
    document.addEventListener("keydown", onEsc, True)
    ctl = protoPlayer(D, ov, {"back": "#0b0b0f", "start": d.cur or 0})
# ---------- Website (.html) ----------
async def exportHtml():
    d = P.doc()
    def _cbzva9_50(p):
        def _cbzva9_51(e):
            return e.ix and e.ix.length
        return (p.ix and p.ix.length) or p.els.some(_cbzva9_51)
    if not d.pages.some(_cbzva9_50):
        toast("Add at least one interaction first: pick a layer, open Prototype and press Add interaction!")
        return
    toast("Building your interactive website!")
    var D
    try:
        D = await buildData()
    except Exception as err:
        toast("I could not build it: " + (err.message if (err and err.message) else err))
        return
    first = D.pages[Math.min(D.start or 0, D.pages.length - 1)]
    back = first.bc if (first and (first.bgi < 0)) else "#0b0b0f"
    html = (((((((((((("<!doctype html>\n<html lang=\"en\"><head><meta charset=\"utf-8\"><meta name=\"viewport\" content=\"width=device-width,initial-scale=1\"><title>" + esc(D.name)) + "</title>") + "<style>html,body{margin:0;height:100%;overflow:hidden;background:") + back) + "}body{position:relative}</style></head><body>\n") + "<script>var D=") + JSON.stringify(D).replace(regex("<", "g"), "\\u003c").replace(regex("\\u2028", "g"), "\\u2028").replace(regex("\\u2029", "g"), "\\u2029")) + ";(") + protoPlayer.toString()) + ")(D,document.body,{back:") + JSON.stringify(back)) + "});</") + "script>\n</body></html>\n"
    a = document.createElement("a")
    name = (D.name or "design").replace(regex("[^\\w\\- ]+", "g"), "").trim() or "design"
    a.href = URL.createObjectURL(new Blob([html], {"type": "text/html"}))
    a.download = name + ".html"
    document.body.appendChild(a)
    a.click()
    def _cbzva9_52():
        URL.revokeObjectURL(a.href)
        a.remove()
    setTimeout(_cbzva9_52, 1500)
    toast(("Downloaded " + name) + ".html! Open it in any browser or put it on a website!")
# ==================================================================================================================================================
# the Prototype section in the properties panel (one layer picked) and in the Pages panel (the page itself)
def target(isPage):
    d = P.doc()
    if isPage:
        return d.pages[d.cur]
    ids = P.sel()
    def _cbzva9_53(e):
        return e.id == ids[0]
    return d.pages[d.cur].els.filter(_cbzva9_53)[0] if (ids.length == 1) else None
def opts(list, v):
    def _cbzva9_54(o):
        return ((((("<option value=\"" + o[0]) + "\"") + (" selected" if (o[0] == v) else "")) + ">") + esc(o[1])) + "</option>"
    return list.map(_cbzva9_54).join("")
def goOptions(x):
    d = P.doc()
    h = ""
    found = False
    def _cbzva9_55(p, i):
        sel = x.go == p.id
        if sel:
            found = True
        h += (((((("<option value=\"" + esc(p.id)) + "\"") + (" selected" if sel else "")) + ">Page ") + (i + 1)) + (" (this page)" if (i == d.cur) else "")) + "</option>"
    d.pages.forEach(_cbzva9_55)
    sp = [["next", "Next page"], ["prev", "Previous page"], ["back", "Back to where you were"], ["url", "Open a link"]]
    def _cbzva9_56(o):
        if o[0] == x.go:
            found = True
        h += ((((("<option value=\"" + o[0]) + "\"") + (" selected" if (o[0] == x.go) else "")) + ">") + o[1]) + "</option>"
    sp.forEach(_cbzva9_56)
    if not found:
        h = "<option value=\"\" selected disabled>That page is gone</option>" + h
    return h
def card(x, i, isPage):
    def _cbzva9_57(inner):
        return ("<div class=\"irow\">" + inner) + "</div>"
    row = _cbzva9_57
    h = (((("<div class=\"pxc\" data-pxi=\"" + i) + "\"") + (" data-pxp=\"1\"" if isPage else "")) + ">") + row(("<label class=\"ifd\"><i>When</i><select data-px=\"on\">" + opts(ON_PAGE if isPage else ON, x.on)) + "</select></label>")
    if x.on == "delay":
        h += row(("<label class=\"ifd\"><i>Wait (ms)</i><input type=\"number\" min=\"0\" step=\"100\" data-px=\"ms\" value=\"" + (x.ms if (x.ms >= 0) else 1000)) + "\"></label>")
    if x.on == "key":
        h += row(("<label class=\"ifd\"><i>Key</i><input type=\"text\" maxlength=\"14\" placeholder=\"Enter, a, Space, ArrowRight\" data-px=\"key\" value=\"" + esc(x.key or "")) + "\"></label>")
    h += row(("<label class=\"ifd\"><i>Go to</i><select data-px=\"go\">" + goOptions(x)) + "</select></label>")
    if x.go == "url":
        h += row(("<label class=\"ifd\"><i>Link</i><input type=\"text\" data-px=\"url\" placeholder=\"https://\" value=\"" + esc(x.url or "")) + "\"></label>")
    h += row(("<label class=\"ifd\"><i>Animation</i><select data-px=\"anim\">" + opts(ANIMS, x.anim or "smart")) + "</select></label>")
    h += row(("<label class=\"ifd\"><i>Easing</i><select data-px=\"ease\">" + opts(EASES, x.ease or "ease-out")) + "</select></label>")
    h += row(((("<label class=\"ifd\"><i>Time (ms)</i><input type=\"number\" min=\"0\" step=\"50\" data-px=\"dur\" value=\"" + (x.dur if (x.dur >= 0) else 300)) + "\"></label><label class=\"ifd\"><i>Start after</i><input type=\"number\" min=\"0\" step=\"50\" data-px=\"delay\" value=\"") + (x.delay if (x.delay >= 0) else 0)) + "\"></label>")
    return (h + row("<button class=\"imini\" data-px-del title=\"Remove this interaction\">Remove</button>")) + "</div>"
def panel(e):
    isPage = not e
    t = e or target(True)
    if not t:
        return ""
    list = t.ix or []
    h = ""
    def _cbzva9_58(x, i):
        h += card(x, i, isPage)
    list.forEach(_cbzva9_58)
    h += ("<div class=\"irow\"><button class=\"imini\" data-px-add>+ Add interaction</button>" + ("" if isPage else "")) + "</div>"
    h += "<div class=\"irow\"><button class=\"imini\" data-px-play title=\"Try the animations\">Play</button><button class=\"imini\" data-px-web title=\"Save one file that works on any website\">Save website</button></div>"
    h += ("<p class=\"ihint\">" + ("Each page is a state. These happen on this page without touching anything!" if isPage else "Layers with the same name, or copied from the same layer when you duplicate a page, animate smoothly between pages. Rename layers in the Layers list to match them up!")) + "</p>"
    return ((("<section class=\"isec\"><h6>Prototype" + ((" · " + list.length) if list.length else "")) + "</h6>") + h) + "</section>"
def bind(box, rerender):
    add = box.querySelector("[data-px-add]")
    if ((not add) and (not box.querySelector("[data-px]"))) and (not box.querySelector("[data-px-play]")):
        return
    isPageBox = not (not box.querySelector("#ipadd"))
    # the Pages panel is the one with the page list
    def _cbzva9_59():
        return target(True) if isPageBox else target(False)
    pick = _cbzva9_59
    if add:
        def _cbzva9_60():
            t = pick()
            if not t:
                return
            t.ix = (t.ix or []).concat([{"on": "delay" if isPageBox else "click", "go": "next", "ms": 1000, "anim": "smart", "dur": 300, "ease": "ease-out", "delay": 0}])
            P.commit()
            rerender()
        add.onclick = _cbzva9_60
    def _cbzva9_61(b):
        def _cbzva9_62():
            c = b.closest("[data-pxi]")
            t = pick()
            if (not t) or (not c):
                return
            def _cbzva9_63(_, i):
                return i != (+c.dataset.pxi)
            t.ix = (t.ix or []).filter(_cbzva9_63)
            if not t.ix.length:
                del t.ix
            P.commit()
            rerender()
        b.onclick = _cbzva9_62
    box.querySelectorAll("[data-px-del]").forEach(_cbzva9_61)
    def _cbzva9_64(i):
        def _cbzva9_65():
            c = i.closest("[data-pxi]")
            t = pick()
            if ((not t) or (not c)) or (not t.ix):
                return
            x = t.ix[+c.dataset.pxi]
            if not x:
                return
            f = i.dataset.px
            v = i.value
            if ((f == "ms") or (f == "dur")) or (f == "delay"):
                v = Math.max(0, Math.round((+v) or 0))
            x[f] = v
            if ((f == "on") and (v == "delay")) and (not (x.ms >= 0)):
                x.ms = 1000
            t.ix = t.ix.slice()
            P.commit()
            if (f == "on") or (f == "go"):
                rerender()
        i.onchange = _cbzva9_65
    box.querySelectorAll("[data-px]").forEach(_cbzva9_64)
    pl = box.querySelector("[data-px-play]")
    if pl:
        def _cbzva9_66():
            play()
        pl.onclick = _cbzva9_66
    wb = box.querySelector("[data-px-web]")
    if wb:
        def _cbzva9_67():
            exportHtml()
        wb.onclick = _cbzva9_67
# the Play button in the top bar
b = $("protoplay")
if b:
    def _cbzva9_68():
        play()
    b.addEventListener("click", _cbzva9_68)
window.PallyProto = {"play": play, "exportHtml": exportHtml, "panel": panel, "bind": bind, "buildData": buildData, "player": protoPlayer, "stop": stop}
