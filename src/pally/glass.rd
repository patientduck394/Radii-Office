# radix: js wrap
# Pally glass: a background blur and a background tint for shapes and pictures. They only do something when the thing is see-through
# (Opacity under 100 or a fill with transparency), because otherwise nothing behind it can be seen. Unlicense.
js("'use strict'")
PL = window.PL
if not PL:
    return
def alphaOf(c):
    if not c:
        return 1
    if (typeof(c)) == "string":
        var p = PallyPicker.parse(c) if window.PallyPicker else None
        return p.a if p else 1
    return 1
# is there any transparency to see through?
def _cbg83x_1(e):
    if not e:
        return False
    if (e.opacity != None) and (e.opacity < 0.999):
        return True
    f = e.fill
    if not f:
        return False
    if (typeof(f)) == "string":
        return alphaOf(f) < 0.999
    def _cbg83x_2(s):
        return alphaOf(s[1]) < 0.999
    return PL.gradStops(f).some(_cbg83x_2) if PL.gradStops else False
PL.isTrans = _cbg83x_1
# the glass settings are two effects in the effect stack: bgblur { r } and bgtint { c, o }
def migrate(e):
    # the first version kept them as plain properties
    if (e.bgblur == None) and (not e.bgtint):
        del e.bgtinta
        return
    ls = (e.fxs or []).slice()
    if e.bgblur > 0:
        ls.push({"k": "bgblur", "on": True, "r": e.bgblur})
    if e.bgtint:
        var p = PallyPicker.parse(e.bgtint) if window.PallyPicker else None
        ls.push({"k": "bgtint", "on": True, "c": PallyPicker.fmt(p.r, p.g, p.b, 1) if p else "#ffffff", "o": (35 if (e.bgtinta == None) else e.bgtinta) / 100})
    e.fxs = ls
    del e.bgblur
    del e.bgtint
    del e.bgtinta
def _cbg83x_3(e):
    migrate(e)
    r = {"blur": 0, "tint": None, "blurFx": None, "tintFx": None}
    def _cbg83x_4(f):
        if f.k == "bgblur":
            r.blurFx = f
            if f.on != False:
                r.blur += f.r or 0
        elif f.k == "bgtint":
            r.tintFx = f
            if f.on != False:
                r.tint = f
    (e.fxs or []).forEach(_cbg83x_4)
    return r
PL.bgOf = _cbg83x_3
# the new list of effects after changing the blur (px) and/or the tint (color, amount 0 to 1)
def _cbg83x_5(e, patch):
    def _cbg83x_6(f):
        return Object.assign({}, f)
    ls = (e.fxs or []).map(_cbg83x_6)
    bl = None
    ti = None
    def _cbg83x_7(f):
        if f.k == "bgblur":
            bl = f
        elif f.k == "bgtint":
            ti = f
    ls.forEach(_cbg83x_7)
    if "blur" in patch:
        if not bl:
            bl = PL.fxNew("bgblur")
            ls.push(bl)
        bl.r = patch.blur
        bl.on = True
    if ("tintc" in patch) or ("tinto" in patch):
        if not ti:
            ti = PL.fxNew("bgtint")
            ls.push(ti)
        if "tintc" in patch:
            ti.c = patch.tintc
        if "tinto" in patch:
            ti.o = patch.tinto
        ti.on = True
    return ls
PL.bgSet = _cbg83x_5
def _cbg83x_8(e):
    if ((not e) or ((e.type != "shape") and (e.type != "image"))) or e.open:
        return False
    g = PL.bgOf(e)
    return (g.blur > 0) or ((not (not g.tint)) and (g.tint.o > 0))
PL.bgOn = _cbg83x_8
def _cbg83x_9(e):
    return PL.bgOn(e) and PL.isTrans(e)
PL.bgActive = _cbg83x_9
def tintCss(e):
    t = PL.bgOf(e).tint
    if not t:
        return ""
    p = PallyPicker.parse(t.c) if window.PallyPicker else None
    if not p:
        return ""
    a = (0.35 if (t.o == None) else t.o) * (1 if (p.a == None) else p.a)
    return ((((((("rgba(" + Math.round(p.r)) + ",") + Math.round(p.g)) + ",") + Math.round(p.b)) + ",") + (+a.toFixed(3))) + ")"
def shapePath(e):
    if e.type == "shape":
        return PL.shapeD(e)
    r = Math.min(Math.max.apply(None, e.radius) if Array.isArray(e.radius) else (e.radius or 0), e.w / 2, e.h / 2)
    return (((((((((((((((((((((((((((((((((((((("M" + r) + " 0H") + (e.w - r)) + "A") + r) + " ") + r) + " 0 0 1 ") + e.w) + " ") + r) + "V") + (e.h - r)) + "A") + r) + " ") + r) + " 0 0 1 ") + (e.w - r)) + " ") + e.h) + "H") + r) + "A") + r) + " ") + r) + " 0 0 1 0 ") + (e.h - r)) + "V") + r) + "A") + r) + " ") + r) + " 0 0 1 ") + r) + " 0Z") if (r > 0) else (((("M0 0H" + e.w) + "V") + e.h) + "H0Z")
# on screen: the element's own opacity and filter move to an inner layer, so the glass layer can see the page behind it
def _cbg83x_10(n, e):
    if not PL.bgActive(e):
        return
    inner = document.createElement("div")
    inner.className = "bgi"
    inner.style.cssText = (("position:absolute;left:0;top:0;width:100%;height:100%;opacity:" + n.style.opacity) + ";") + ((("filter:" + n.style.filter) + ";") if n.style.filter else "")
    while n.firstChild:
        inner.appendChild(n.firstChild)
    n.style.opacity = "1"
    n.style.filter = ""
    g = document.createElement("div")
    g.className = "bgb"
    eo = (e.type == "shape") and PL.evenOdd(e)
    t = tintCss(e)
    g.style.cssText = ((((("position:absolute;left:0;top:0;width:100%;height:100%;pointer-events:none;clip-path:path(" + ("evenodd," if eo else "")) + "'") + shapePath(e)) + "');") + ((((("-webkit-backdrop-filter:blur(" + PL.bgOf(e).blur) + "px);backdrop-filter:blur(") + PL.bgOf(e).blur) + "px);") if (PL.bgOf(e).blur > 0) else "")) + ((("background:" + t) + ";") if t else "")
    n.appendChild(g)
    n.appendChild(inner)
PL.bgDom = _cbg83x_10
# in a picture: copy what was drawn so far, blur the copy, and put it back inside the shape
def _cbg83x_11(ctx, e):
    if (not PL.bgActive(e)) or (not ctx.getTransform):
        return
    cv = ctx.canvas
    T0 = ctx.getTransform()
    sc = Math.hypot(T0.a, T0.b) or 1
    blur = PL.bgOf(e).blur * sc
    snap = None
    if blur > 0:
        snap = document.createElement("canvas")
        snap.width = cv.width
        snap.height = cv.height
        var s2 = snap.getContext("2d")
        if "filter" in s2:
            s2.filter = ("blur(" + blur) + "px)"
        s2.drawImage(cv, 0, 0)
    ctx.save()
    ctx.translate(e.x + (e.w / 2), e.y + (e.h / 2))
    ctx.rotate(((e.rot or 0) * Math.PI) / 180)
    if e.flipX or e.flipY:
        ctx.scale((-1) if e.flipX else 1, (-1) if e.flipY else 1)
    ctx.translate((-e.w) / 2, (-e.h) / 2)
    eo = (e.type == "shape") and PL.evenOdd(e)
    ctx.clip(new Path2D(shapePath(e)), "evenodd" if eo else "nonzero")
    ctx.setTransform(1, 0, 0, 1, 0, 0)
    if snap:
        ctx.clearRect(0, 0, cv.width, cv.height)
        ctx.drawImage(snap, 0, 0)
    t = tintCss(e)
    if t:
        ctx.fillStyle = t
        ctx.fillRect(0, 0, cv.width, cv.height)
    ctx.restore()
PL.bgDraw = _cbg83x_11
