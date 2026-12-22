# radix: js wrap
# Pally Effects (Unlicense / CC0): a real effect stack for shapes, paths and pictures, drawn with the canvas so the screen and the exported file match.
# e.fxs is a list of { k, on, ... }: drop, inner, oglow, iglow, outline, overlay, bevel, blur. Each is drawn from the element's own alpha shape.
js("'use strict'")
js(r"""var PL = window.PL = window.PL || {};""")
declare PL
PL.FXKINDS = {"drop": {"name": "Drop shadow", "d": {"x": 0, "y": 10, "b": 24, "s": 0, "c": "#000000", "o": 0.35}}, "inner": {"name": "Inner shadow", "d": {"x": 0, "y": 6, "b": 12, "c": "#000000", "o": 0.4}}, "oglow": {"name": "Outer glow", "d": {"b": 24, "i": 1, "c": "#ff8a1f", "o": 0.8}}, "iglow": {"name": "Inner glow", "d": {"b": 16, "c": "#ffffff", "o": 0.7}}, "outline": {"name": "Outline", "d": {"w": 6, "c": "#ffffff", "o": 1}}, "overlay": {"name": "Color overlay", "d": {"c": "#ff8a1f", "o": 0.5}}, "bevel": {"name": "Bevel", "d": {"d": 6, "b": 6, "hi": "#ffffff", "sh": "#000000", "o": 0.55}}, "blur": {"name": "Layer blur", "d": {"r": 6}}, "lshadow": {"name": "Long shadow", "d": {"a": 45, "l": 60, "c": "#000000", "o": 0.3}}, "extrude": {"name": "3D extrude", "d": {"a": 50, "l": 18, "c": "#1e293b", "o": 1}}, "istroke": {"name": "Inside stroke", "d": {"w": 5, "c": "#ffffff", "o": 1}}, "glitch": {"name": "RGB glitch", "d": {"d": 7, "c": "#00e5ff", "c2": "#ff2bd6", "o": 0.85}}, "motion": {"name": "Motion blur", "d": {"a": 0, "l": 36, "o": 1}}, "reflect": {"name": "Reflection", "d": {"g": 6, "h": 55, "o": 0.4}}, "shine": {"name": "Gloss shine", "d": {"a": 120, "w": 34, "p": 40, "o": 0.55, "c": "#ffffff"}}, "pattern": {"name": "Pattern", "d": {"t": 1, "s": 12, "a": 45, "c": "#000000", "o": 0.2}}, "grain": {"name": "Film grain", "d": {"amt": 0.3, "s": 1, "c": "#000000"}}, "pixel": {"name": "Pixelate", "d": {"s": 8}}, "filter": {"name": "Color adjust", "d": {"br": 100, "ct": 100, "sa": 100, "hue": 0, "gray": 0}}, "duotone": {"name": "Duotone", "d": {"c": "#1e1b4b", "c2": "#fbbf24", "o": 1}}, "bgblur": {"name": "Background blur", "d": {"r": 12}}, "bgtint": {"name": "Background tint", "d": {"c": "#ffffff", "o": 0.35}}}
PL.FXLIST = ["drop", "inner", "oglow", "iglow", "outline", "overlay", "bevel", "blur", "lshadow", "extrude", "istroke", "glitch", "motion", "reflect", "shine", "pattern", "grain", "pixel", "filter", "duotone", "bgblur", "bgtint"]
def _cb57wn_1(k):
    return Object.assign({"k": k, "on": True}, JSON.parse(JSON.stringify(PL.FXKINDS[k].d)))
PL.fxNew = _cb57wn_1
def _cb57wn_2(e):
    def _cb57wn_3(f):
        return ((f.on != False) and (f.k != "bgblur")) and (f.k != "bgtint")
    def _cb57wn_4(f):
        return ((f.on != False) and (f.k != "bgblur")) and (f.k != "bgtint")
    def _cb57wn_5(f):
        return ((f.on != False) and (f.k != "bgblur")) and (f.k != "bgtint")
    def _cb57wn_6(f):
        return ((f.on != False) and (f.k != "bgblur")) and (f.k != "bgtint")
    def _cb57wn_7(f):
        return ((f.on != False) and (f.k != "bgblur")) and (f.k != "bgtint")
    def _cb57wn_8(f):
        return ((f.on != False) and (f.k != "bgblur")) and (f.k != "bgtint")
    def _cb57wn_9(f):
        return ((f.on != False) and (f.k != "bgblur")) and (f.k != "bgtint")
    def _cb57wn_10(f):
        return ((f.on != False) and (f.k != "bgblur")) and (f.k != "bgtint")
    return not (not (e and (((PL.warpOn and PL.warpOn(e)) or (e.fxs and e.fxs.some(_cb57wn_10))) or ((e.photo and PL.photoActive) and PL.photoActive(e.photo)))))
PL.hasFxs = _cb57wn_2
# text used to have its own one-pick effects (e.fx); they are turned into stack effects (e.fxs) the first time the text is drawn
def _cb57wn_11(e):
    if ((not e) or (e.type != "text")) or (not e.fx):
        return
    f = e.fx
    add = None
    del e.fx
    if (f.k == "shadow") or (f.k == "lift"):
        add = {"k": "drop", "on": True, "x": 0, "y": f.d or 8, "b": f.b or 14, "s": 0, "c": f.c or "#000000", "o": 0.4 if (f.w == None) else f.w}
    elif ((f.k == "outline") or (f.k == "hollow")) or (f.k == "splice"):
        add = {"k": "outline", "on": True, "w": f.w or 3, "c": f.c or "#14161f", "o": 1}
    elif (f.k == "glow") or (f.k == "neon"):
        add = {"k": "oglow", "on": True, "b": f.b or 22, "i": 2 if (f.k == "neon") else 1, "c": f.c or "#ffd23f", "o": 0.9}
    elif f.k == "glitch":
        add = {"k": "glitch", "on": True, "d": f.d or 5, "c": f.c or "#00e5ff", "c2": f.c2 or "#ff2bd6", "o": 0.85}
    elif f.k == "echo":
        add = {"k": "lshadow", "on": True, "a": 45, "l": (f.d or 8) * 2, "c": f.c or "#ff8a1f", "o": 0.4}
    if add:
        e.fxs = (e.fxs or []).concat([add])
PL.fxMigrate = _cb57wn_11
def active(e):
    def _cb57wn_12(f):
        return (f.on != False) and PL.FXKINDS[f.k]
    return (e.fxs or []).filter(_cb57wn_12)
def _cb57wn_13(e):
    p = 4
    def _cb57wn_14(f):
        v = 0
        if f.k == "drop":
            v = (Math.max(Math.abs(f.x), Math.abs(f.y)) + (f.b * 1.2)) + (f.s or 0)
        elif f.k == "oglow":
            v = f.b * 1.4
        elif f.k == "outline":
            v = f.w + 2
        elif f.k == "blur":
            v = f.r * 3
        elif (f.k == "lshadow") or (f.k == "extrude"):
            v = f.l + 2
        elif f.k == "glitch":
            v = f.d + 2
        elif f.k == "motion":
            v = (f.l / 2) + 2
        elif f.k == "reflect":
            v = (((e.h * f.h) / 100) + f.g) + 4
        p = Math.max(p, v + 6)
    active(e).forEach(_cb57wn_14)
    if PL.warpPad:
        p = Math.max(p, PL.warpPad(e) + 6)
    return Math.ceil(p)
PL.fxPad = _cb57wn_13
def mk(W, H):
    c = document.createElement("canvas")
    c.width = W
    c.height = H
    return c
def tint(B, color):
    c = mk(B.width, B.height)
    x = c.getContext("2d")
    x.drawImage(B, 0, 0)
    x.globalCompositeOperation = "source-in"
    x.fillStyle = color
    x.fillRect(0, 0, c.width, c.height)
    return c
def shifted(B, dx, dy, blur):
    # the alpha of B, moved and softened (drawn as a shadow so only the shadow shows)
    c = mk(B.width, B.height)
    x = c.getContext("2d")
    off = B.width + 50
    x.shadowColor = "#000"
    x.shadowBlur = Math.max(0, blur)
    x.shadowOffsetX = off + dx
    x.shadowOffsetY = dy
    x.drawImage(B, -off, 0)
    return c
def dilate(B, r):
    if r <= 0.5:
        return B
    c = mk(B.width, B.height)
    x = c.getContext("2d")
    n = Math.max(12, Math.min(48, Math.ceil(r * 4)))
    cfor var i = 0; i < n; i += 1:
        var a = ((i / n) * Math.PI) * 2
        x.drawImage(B, Math.cos(a) * r, Math.sin(a) * r)
    x.drawImage(B, 0, 0)
    return c
def inner(B, dx, dy, blur, color, o, into):
    A = shifted(B, dx, dy, blur)
    I = mk(B.width, B.height)
    x = I.getContext("2d")
    x.fillStyle = color
    x.fillRect(0, 0, I.width, I.height)
    x.globalCompositeOperation = "destination-out"
    x.drawImage(A, 0, 0)
    x.globalCompositeOperation = "destination-in"
    x.drawImage(B, 0, 0)
    into.globalAlpha = o
    into.drawImage(I, 0, 0)
    into.globalAlpha = 1
def rgbOf(c):
    m = regex("^#?([0-9a-f]{6})$", "i").exec(String(c or ""))
    if m:
        var n = parseInt(m[1], 16)
        return [(n >> 16) & 255, (n >> 8) & 255, n & 255]
    m = regex("^#?([0-9a-f]{3})$", "i").exec(String(c or ""))
    if m:
        var h = m[1]
        return [parseInt(h[0] + h[0], 16), parseInt(h[1] + h[1], 16), parseInt(h[2] + h[2], 16)]
    m = regex("rgba?\\(\\s*(\\d+)[ ,]+(\\d+)[ ,]+(\\d+)", "").exec(String(c or ""))
    return [+m[1], +m[2], +m[3]] if m else [0, 0, 0]
def withA(c, a):
    r = rgbOf(c)
    return ((((((("rgba(" + r[0]) + ",") + r[1]) + ",") + r[2]) + ",") + a) + ")"
def filtered(B, css):
    c = mk(B.width, B.height)
    x = c.getContext("2d")
    if "filter" in x:
        x.filter = css
    x.drawImage(B, 0, 0)
    return c
def pixelate(B, size):
    s = Math.max(1, Math.round(size))
    w = Math.max(1, Math.ceil(B.width / s))
    h = Math.max(1, Math.ceil(B.height / s))
    sm = mk(w, h)
    sx = sm.getContext("2d")
    sx.drawImage(B, 0, 0, w, h)
    c = mk(B.width, B.height)
    x = c.getContext("2d")
    x.imageSmoothingEnabled = False
    x.drawImage(sm, 0, 0, w, h, 0, 0, w * s, h * s)
    return c
def duotone(B, c1, c2, o):
    c = mk(B.width, B.height)
    x = c.getContext("2d")
    x.drawImage(B, 0, 0)
    d = x.getImageData(0, 0, c.width, c.height)
    px = d.data
    A = rgbOf(c1)
    D = rgbOf(c2)
    cfor var i = 0; i < px.length; i += 4:
        if not px[i + 3]:
            continue
        var l = (((0.2126 * px[i]) + (0.7152 * px[i + 1])) + (0.0722 * px[i + 2])) / 255
        px[i] = A[0] + ((D[0] - A[0]) * l)
        px[i + 1] = A[1] + ((D[1] - A[1]) * l)
        px[i + 2] = A[2] + ((D[2] - A[2]) * l)
    x.putImageData(d, 0, 0)
    if o >= 0.999:
        return c
    out = mk(B.width, B.height)
    ox = out.getContext("2d")
    ox.drawImage(B, 0, 0)
    ox.globalAlpha = o
    ox.globalCompositeOperation = "source-atop"
    ox.drawImage(c, 0, 0)
    return out
def trail(B, color, ang, len, q, step):
    T = mk(B.width, B.height)
    tx = T.getContext("2d")
    tn = tint(B, color)
    a = (ang * Math.PI) / 180
    n = Math.max(1, Math.round((len * q) / (step or 1)))
    cfor var i = n; i >= 0; i -= 1:
        var d = ((i / n) * len) * q
        tx.drawImage(tn, Math.cos(a) * d, Math.sin(a) * d)
    return T
def seeded(seed):
    js(r"""var t = seed >>> 0;""")
    declare t
    def _cb57wn_15():
        t += 0x6D2B79F5
        js(r"""var r = Math.imul(t ^ t >>> 15, 1 | t);""")
        declare r
        js(r"""r ^= r + Math.imul(r ^ r >>> 7, 61 | r);""")
        js(r"""return ((r ^ r >>> 14) >>> 0) / 4294967296;""")
    return _cb57wn_15
def patternTile(f, q):
    S = Math.max(2, f.s * q)
    T = Math.round(S * 2)
    c = mk(T, T)
    x = c.getContext("2d")
    x.fillStyle = f.c
    x.strokeStyle = f.c
    x.lineWidth = Math.max(1, S * 0.35)
    t = Math.round(f.t or 1)
    if t == 2:
        x.beginPath()
        x.arc(T / 2, T / 2, S * 0.4, 0, 7)
        x.fill()
    elif t == 3:
        x.beginPath()
        x.moveTo(0, T / 2)
        x.lineTo(T, T / 2)
        x.moveTo(T / 2, 0)
        x.lineTo(T / 2, T)
        x.stroke()
    else:
        x.fillRect(0, 0, T, S)
    return c
# draws the element with its effects at the current origin (the element's own top-left); drawEl is the plain renderer
def _cb57wn_16(ctx, e, imgs, drawEl):
    t = ctx.getTransform()
    q = Math.max(1, Math.min(4, Math.hypot(t.a, t.b)))
    p = PL.fxPad(e)
    W = Math.ceil((e.w + (2 * p)) * q)
    H = Math.ceil((e.h + (2 * p)) * q)
    B = mk(W, H)
    bc = B.getContext("2d")
    bc.scale(q, q)
    bc.translate(p, p)
    drawEl(bc, Object.assign({}, e, {"x": 0, "y": 0, "rot": 0, "flipX": False, "flipY": False, "opacity": 1, "blend": "normal", "shadow": None, "fxs": None, "photo": None, "warp": None, "blur": 0}), imgs)
    if e.photo and PL.photoProcess:
        B = PL.photoProcess(B, e.photo, q)
    if PL.warpOn and PL.warpOn(e):
        B = PL.warpApply(B, e, q, p)
    # bend it before anything is drawn around it
    R = mk(W, H)
    rc = R.getContext("2d")
    list = active(e)
    blur = 0
    skipBase = False
    # changes to the picture itself come first, in the order of the stack
    def _cb57wn_17(f):
        if f.k == "filter":
            B = filtered(B, ((((((((("brightness(" + f.br) + "%) contrast(") + f.ct) + "%) saturate(") + f.sa) + "%) hue-rotate(") + f.hue) + "deg) grayscale(") + f.gray) + "%)")
        elif f.k == "pixel":
            B = pixelate(B, f.s * q)
        elif f.k == "duotone":
            B = duotone(B, f.c, f.c2, f.o)
    list.forEach(_cb57wn_17)
    # under the picture
    def _cb57wn_18(f):
        if f.k == "drop":
            var m = tint(shifted(dilate(B, (f.s or 0) * q), f.x * q, f.y * q, f.b * q), f.c)
            rc.globalAlpha = f.o
            rc.drawImage(m, 0, 0)
            rc.globalAlpha = 1
        elif f.k == "oglow":
            var g = tint(shifted(B, 0, 0, f.b * q), f.c)
            rc.globalAlpha = Math.min(1, f.o)
            cfor var i = 0; i < Math.max(1, Math.round(f.i or 1)); i += 1:
                rc.drawImage(g, 0, 0)
            rc.globalAlpha = 1
        elif f.k == "outline":
            var d = tint(dilate(B, f.w * q), f.c)
            rc.globalAlpha = f.o
            rc.drawImage(d, 0, 0)
            rc.globalAlpha = 1
        elif f.k == "blur":
            blur += f.r
        elif f.k == "lshadow":
            var ls = trail(B, f.c, f.a, f.l, q, 1.5)
            rc.globalAlpha = f.o
            rc.drawImage(ls, 0, 0)
            rc.globalAlpha = 1
        elif f.k == "extrude":
            var ex = trail(B, f.c, f.a, f.l, q, 1)
            rc.globalAlpha = f.o
            rc.drawImage(ex, 0, 0)
            rc.globalAlpha = 1
        elif f.k == "glitch":
            var an = tint(B, f.c2)
            var bn = tint(B, f.c)
            rc.globalAlpha = f.o
            rc.drawImage(an, f.d * q, 0)
            rc.drawImage(bn, (-f.d) * q, 0)
            rc.globalAlpha = 1
        elif f.k == "reflect":
            var rf = mk(W, H)
            var rx = rf.getContext("2d")
            var top = ((p + e.h) + f.g) * q
            var hh = Math.max(1, ((e.h * f.h) / 100) * q)
            rx.save()
            rx.translate(0, (((p + e.h) * q) * 2) + (f.g * q))
            rx.scale(1, -1)
            rx.drawImage(B, 0, 0)
            rx.restore()
            var gr = rx.createLinearGradient(0, top, 0, top + hh)
            gr.addColorStop(0, ("rgba(0,0,0," + f.o) + ")")
            gr.addColorStop(1, "rgba(0,0,0,0)")
            rx.globalCompositeOperation = "destination-in"
            rx.fillStyle = gr
            rx.fillRect(0, 0, W, H)
            rc.drawImage(rf, 0, 0)
        elif f.k == "motion":
            skipBase = True
    list.forEach(_cb57wn_18)
    def _cb57wn_19(f):
        if f.k != "motion":
            return
        n = Math.max(2, Math.min(28, Math.ceil((f.l * q) / 2)))
        a = (f.a * Math.PI) / 180
        cfor var i = 0; i < n; i += 1:
            var d = (((i / (n - 1)) - 0.5) * f.l) * q
            rc.globalAlpha = (Math.min(1, f.o) / (i + 1)) + (0 if (f.o < 1) else 0)
            rc.drawImage(B, Math.cos(a) * d, Math.sin(a) * d)
        rc.globalAlpha = 1
    list.forEach(_cb57wn_19)
    if not skipBase:
        rc.drawImage(B, 0, 0)
    # over the picture
    def _cb57wn_20(f):
        if f.k == "overlay":
            rc.globalAlpha = f.o
            rc.globalCompositeOperation = "source-atop"
            rc.fillStyle = f.c
            rc.fillRect(0, 0, W, H)
            rc.globalCompositeOperation = "source-over"
            rc.globalAlpha = 1
        elif f.k == "inner":
            inner(B, f.x * q, f.y * q, f.b * q, f.c, f.o, rc)
        elif f.k == "iglow":
            inner(B, 0, 0, f.b * q, f.c, f.o, rc)
        elif f.k == "bevel":
            inner(B, f.d * q, f.d * q, f.b * q, f.hi, f.o, rc)
            inner(B, (-f.d) * q, (-f.d) * q, f.b * q, f.sh, f.o, rc)
        elif f.k == "istroke":
            var iv = mk(W, H)
            var ix = iv.getContext("2d")
            ix.fillStyle = "#000"
            ix.fillRect(0, 0, W, H)
            ix.globalCompositeOperation = "destination-out"
            ix.drawImage(B, 0, 0)
            var ring = tint(dilate(iv, f.w * q), f.c)
            var rx2 = ring.getContext("2d")
            rx2.globalCompositeOperation = "destination-in"
            rx2.drawImage(B, 0, 0)
            rc.globalAlpha = f.o
            rc.drawImage(ring, 0, 0)
            rc.globalAlpha = 1
        elif f.k == "shine":
            var ang = (f.a * Math.PI) / 180
            var ux = Math.cos(ang)
            var uy = Math.sin(ang)
            var bw = e.w * q
            var bh = e.h * q
            var L = (Math.abs(bw * ux) + Math.abs(bh * uy)) or 1
            var cx = ((p * q) + (bw / 2)) + ((ux * ((f.p / 100) - 0.5)) * L)
            var cy = ((p * q) + (bh / 2)) + ((uy * ((f.p / 100) - 0.5)) * L)
            var hw = (f.w / 200) * L
            var g = rc.createLinearGradient(cx - (ux * hw), cy - (uy * hw), cx + (ux * hw), cy + (uy * hw))
            g.addColorStop(0, withA(f.c, 0))
            g.addColorStop(0.5, withA(f.c, 1))
            g.addColorStop(1, withA(f.c, 0))
            rc.globalAlpha = f.o
            rc.globalCompositeOperation = "source-atop"
            rc.fillStyle = g
            rc.fillRect(0, 0, W, H)
            rc.globalCompositeOperation = "source-over"
            rc.globalAlpha = 1
        elif f.k == "pattern":
            var pt = rc.createPattern(patternTile(f, q), "repeat")
            if (pt and pt.setTransform) and window.DOMMatrix:
                pt.setTransform(new DOMMatrix().rotate(f.a))
            rc.globalAlpha = f.o
            rc.globalCompositeOperation = "source-atop"
            rc.fillStyle = pt or f.c
            rc.fillRect(0, 0, W, H)
            rc.globalCompositeOperation = "source-over"
            rc.globalAlpha = 1
        elif f.k == "grain":
            var tile = mk(128, 128)
            var tx = tile.getContext("2d")
            var id = tx.createImageData(128, 128)
            var rnd = seeded(20261210)
            var cc = rgbOf(f.c)
            cfor var gi = 0; gi < id.data.length; gi += 4:
                var white = rnd() > 0.5
                id.data[gi] = 255 if white else cc[0]
                id.data[gi + 1] = 255 if white else cc[1]
                id.data[gi + 2] = 255 if white else cc[2]
                id.data[gi + 3] = Math.round(255 * rnd())
            tx.putImageData(id, 0, 0)
            var gp = rc.createPattern(tile, "repeat")
            if (gp and gp.setTransform) and window.DOMMatrix:
                gp.setTransform(new DOMMatrix().scale(Math.max(0.5, f.s * q)))
            rc.globalAlpha = f.amt
            rc.globalCompositeOperation = "source-atop"
            rc.fillStyle = gp or "#888"
            rc.fillRect(0, 0, W, H)
            rc.globalCompositeOperation = "source-over"
            rc.globalAlpha = 1
    list.forEach(_cb57wn_20)
    ctx.save()
    if (blur > 0) and ("filter" in ctx):
        ctx.filter = ("blur(" + (blur * q)) + "px)"
    ctx.drawImage(R, -p, -p, W / q, H / q)
    ctx.restore()
PL.fxStackDraw = _cb57wn_16
# for the page on screen: a canvas that shows the element with its effects (the element node positions it)
def _cb57wn_21(e, imgs):
    p = PL.fxPad(e)
    q = 2
    c = document.createElement("canvas")
    c.width = Math.ceil((e.w + (2 * p)) * q)
    c.height = Math.ceil((e.h + (2 * p)) * q)
    c.style.cssText = ((((((("position:absolute;left:" + (-p)) + "px;top:") + (-p)) + "px;width:") + (e.w + (2 * p))) + "px;height:") + (e.h + (2 * p))) + "px;pointer-events:none"
    ctx = c.getContext("2d")
    ctx.scale(q, q)
    ctx.translate(p, p)
    PL.drawEl(ctx, Object.assign({}, e, {"x": 0, "y": 0, "rot": 0, "flipX": False, "flipY": False, "opacity": 1, "blend": "normal"}), imgs)
    return c
PL.fxCanvas = _cb57wn_21
