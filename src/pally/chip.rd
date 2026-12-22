# radix: js wrap
# Pally Chip: one element that holds several pieces (a base, shine, border, text...). It resizes like a single thing, and Disassemble turns it into a group of
# normal shapes and text you can move and change one by one. The pieces are stored for the chip's design size (W0 x H0) and scaled to the box. Unlicense.
js("'use strict'")
js(r"""var PL = window.PL = window.PL || {};""")
declare PL
def clone(o):
    return JSON.parse(JSON.stringify(o))
SCALE_FX = {"drop": ["x", "y", "b", "s"], "inner": ["x", "y", "b"], "oglow": ["b"], "iglow": ["b"], "outline": ["w"], "bevel": ["d", "b"], "blur": ["r"], "lshadow": ["l"], "extrude": ["l"], "istroke": ["w"], "glitch": ["d"], "motion": ["l"], "reflect": ["g"], "pattern": ["s"], "pixel": ["s"]}
# the pieces, scaled to the chip's box. Positions are relative to the chip's top-left corner (no ids: they are not elements).
# assembled, a chip made from a real style shows the style's own look (a picture drawn by the real CSS) with its text on top; taken apart, the pieces are used
def _cboxy1_1(e, apart):
    W0 = e.W0 or e.w
    H0 = e.H0 or e.h
    sx = e.w / W0
    sy = e.h / H0
    ks = Math.min(sx, sy)
    out = []
    ex = ((not apart) and e.kd) and e.kd.exact
    # assembled, a chip made from a real style STRETCHES: its corners and text keep their size and only the middle grows (that is how you make it longer or wider).
    # sc0 is the size the chip was made at; everything is drawn at that size, and the extra width and height are added in the middle
    js(r"""var sc0 = ex ? (e.kd.sc0 || (e.kd.sc0 = (Math.abs(sx - sy) < 0.02 ? sx : ks))) : 0, dw = ex ? e.w - W0 * sc0 : 0, dh = ex ? e.h - H0 * sc0 : 0;""")
    declare sc0, dw, dh
    if ex:
        var capX = Math.max(4, Math.min((W0 / 2) - 2, (H0 / 2) + 4))
        var capY = Math.max(4, Math.min((H0 / 2) - 2, (H0 / 2) + 2))
        var M = 24
        out.push({"type": "image", "src": ex.src, "name": "Style look", "x": ex.x * sc0, "y": ex.y * sc0, "w": Math.max(2, (ex.w * sc0) + dw), "h": Math.max(2, (ex.h * sc0) + dh), "rot": 0, "opacity": 1, "radius": 0, "id": e.id + ".x", "slice": {"l": M + capX, "r": M + capX, "t": M + capY, "b": M + capY, "k": sc0, "px": ex.px or 3}})
    def _cboxy1_2(p, i):
        if ex and (p.type != "text"):
            return
        if ex and (p.type == "text"):
            var t0 = Object.assign({}, p)
            if p.shadow:
                t0.shadow = clone(p.shadow)
            t0.size = Math.max(1, +(p.size * sc0).toFixed(2))
            t0.w = p.w * sc0
            t0.h = t0.size * 1.3
            if t0.ls:
                t0.ls = p.ls * sc0
            t0.x = (((p.x + (p.w / 2)) * sc0) + (dw / 2)) - (t0.w / 2)
            t0.y = (((p.y + (p.h / 2)) * sc0) + (dh / 2)) - (t0.h / 2)
            t0.id = (e.id + ".") + i
            out.push(t0)
            return
        q = Object.assign({}, p)
        if p.fxs:
            q.fxs = clone(p.fxs)
        if p.shadow:
            q.shadow = clone(p.shadow)
        q.x = p.x * sx
        q.y = p.y * sy
        q.w = p.w * sx
        q.h = p.h * sy
        if q.type == "text":
            q.size = Math.max(1, +(p.size * ks).toFixed(2))
            q.w = p.w * ks
            q.h = q.size * 1.3
            q.x = ((p.x + (p.w / 2)) * sx) - (q.w / 2)
            q.y = ((p.y + (p.h / 2)) * sy) - (q.h / 2)
            if q.ls:
                q.ls = p.ls * ks
            if q.shadow:
                q.shadow.x *= ks
                q.shadow.y *= ks
                q.shadow.b *= ks
        else:
            if Array.isArray(p.radius):
                def _cboxy1_3(v):
                    return v * ks
                q.radius = p.radius.map(_cboxy1_3)
            elif q.radius != None:
                q.radius = p.radius * ks
            if q.sw:
                q.sw = p.sw * ks
        def _cboxy1_4(f):
            def _cboxy1_5(k):
                if f[k] != None:
                    f[k] = f[k] * ks
            (SCALE_FX[f.k] or []).forEach(_cboxy1_5)
        (q.fxs or []).forEach(_cboxy1_4)
        q.id = (e.id + ".") + i
        out.push(q)
    (e.parts or []).forEach(_cboxy1_2)
    return out
PL.chipParts = _cboxy1_1
# canvas: the chip is drawn in its own frame (drawEl has already moved to the chip's top-left corner)
def _cboxy1_6(ctx, e, imgs, drawEl):
    def _cboxy1_7(p):
        drawEl(ctx, p, imgs)
    PL.chipParts(e).forEach(_cboxy1_7)
PL.chipDraw = _cboxy1_6
# page on screen: the pieces go inside the chip's box
def _cboxy1_8(n, e, paint):
    n.textContent = ""
    def _cboxy1_9(p):
        c = paint(document.createElement("div"), p)
        c.className = "cp" + (" ptxt" if (p.type == "text") else "")
        c.removeAttribute("data-id")
        c.style.pointerEvents = "none"
        n.appendChild(c)
    PL.chipParts(e).forEach(_cboxy1_9)
PL.chipDom = _cboxy1_8
# the pieces as normal elements on the page (what Disassemble makes)
def _cboxy1_10(e):
    rad = ((e.rot or 0) * Math.PI) / 180
    c = Math.cos(rad)
    s = Math.sin(rad)
    cx = e.x + (e.w / 2)
    cy = e.y + (e.h / 2)
    fx = (-1) if e.flipX else 1
    fy = (-1) if e.flipY else 1
    g = PL.uid()
    def _cboxy1_11(p):
        q = clone(p)
        mx = ((p.x + (p.w / 2)) - (e.w / 2)) * fx
        my = ((p.y + (p.h / 2)) - (e.h / 2)) * fy
        X = (cx + (mx * c)) - (my * s)
        Y = (cy + (mx * s)) + (my * c)
        q.id = PL.uid()
        q.x = X - (q.w / 2)
        q.y = Y - (q.h / 2)
        q.rot = ((((p.rot or 0) * fx) * fy) + (e.rot or 0)) % 360
        if fx < 0:
            q.flipX = not p.flipX
        if fy < 0:
            q.flipY = not p.flipY
        q.opacity = (1 if (p.opacity == None) else p.opacity) * (1 if (e.opacity == None) else e.opacity)
        q.g = g
        q.blend = e.blend or p.blend
        q.name = p.name or (p.text if (p.type == "text") else "Piece")
        return q
    return PL.chipParts(e, True).map(_cboxy1_11)
PL.chipExpand = _cboxy1_10
def _cboxy1_12(o):
    e = Object.assign({"id": PL.uid(), "type": "chip", "x": 0, "y": 0, "w": o.W0, "h": o.H0, "rot": 0, "opacity": 1, "name": "Chip"}, o)
    return e
PL.chipNew = _cboxy1_12
