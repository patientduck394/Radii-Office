# radix: js wrap
# Pally SVG export: the page becomes a real vector file (shapes and paths stay paths, text stays text, gradients and patterns stay gradients and patterns,
# pictures are embedded). Written for Pally. Uncopyright.
js("'use strict'")
PL = window.PL
if not PL:
    return
def _cbdwc1_1(s):
    return String(s).replace(regex("&", "g"), "&amp;").replace(regex("<", "g"), "&lt;").replace(regex(">", "g"), "&gt;").replace(regex("\"", "g"), "&quot;")
esc = _cbdwc1_1
def _cbdwc1_2(v):
    return +(+v).toFixed(3)
n2 = _cbdwc1_2
mctx = None
def metrics(font, text):
    if not mctx:
        mctx = document.createElement("canvas").getContext("2d")
    mctx.font = font
    return mctx.measureText(text)
def wrapLines(e, txt):
    out = []
    def _cbdwc1_3(para):
        words = para.split(" ")
        line = ""
        def _cbdwc1_4(wd):
            t = ((line + " ") + wd) if line else wd
            if (metrics(PL.fontCss(e), t).width > e.w) and line:
                out.push(line)
                line = wd
            else:
                line = t
        words.forEach(_cbdwc1_4)
        out.push(line)
    String(txt).split("\n").forEach(_cbdwc1_3)
    return out
def paint(val, id, w, h, defs):
    if not val:
        return "none"
    if (typeof(val)) == "string":
        return val
    d = PL.svgGradDef(id, val, w, h)
    defs.push(d.replace(regex("^<defs>|<\\/defs>$", "g"), ""))
    return ("url(#" + id) + ")"
# effects that have a real SVG form; the rest are listed as skipped
def filterOf(e, id, defs, skipped):
    def _cbdwc1_5(f):
        return f and (f.on != False)
    parts = []
    fx = (e.fxs or []).filter(_cbdwc1_5)
    if e.shadow and e.shadow.c:
        parts.push(((((((("<feDropShadow dx=\"" + n2(e.shadow.x)) + "\" dy=\"") + n2(e.shadow.y)) + "\" stdDeviation=\"") + n2(e.shadow.b / 2)) + "\" flood-color=\"") + esc(e.shadow.c)) + "\"/>")
    def _cbdwc1_6(f):
        if f.k == "drop":
            parts.push(((((((((("<feDropShadow dx=\"" + n2(f.x or 0)) + "\" dy=\"") + n2(f.y or 0)) + "\" stdDeviation=\"") + n2((f.b or 0) / 2)) + "\" flood-color=\"") + esc(f.c or "#000")) + "\" flood-opacity=\"") + n2(0.5 if (f.o == None) else f.o)) + "\"/>")
        elif f.k == "oglow":
            parts.push(((((("<feDropShadow dx=\"0\" dy=\"0\" stdDeviation=\"" + n2((f.b or 0) / 2)) + "\" flood-color=\"") + esc(f.c or "#fff")) + "\" flood-opacity=\"") + n2(1 if (f.o == None) else f.o)) + "\"/>")
        elif f.k == "blur":
            parts.push(("<feGaussianBlur stdDeviation=\"" + n2(f.r or 0)) + "\"/>")
        else:
            skipped[f.k] = 1
    fx.forEach(_cbdwc1_6)
    if not parts.length:
        return ""
    defs.push(((("<filter id=\"" + id) + "\" x=\"-50%\" y=\"-50%\" width=\"200%\" height=\"200%\" color-interpolation-filters=\"sRGB\">") + parts.join("")) + "</filter>")
    return (" filter=\"url(#" + id) + ")\""
uid = 0
# one element (its own box at 0,0) -> svg text
async def one(e, ctx, inChip):
    if e.hidden or (e.type == "adjust"):
        return ""
    js(r"""var id = 'x' + (++uid), defs = [], body = '', w = Math.max(0.01, e.w), h = Math.max(0.01, e.h);""")
    declare id, defs, body, w, h
    if e.type == "shape":
        var sd = PL.shapeD(e)
        var eo = " fill-rule=\"evenodd\"" if PL.evenOdd(e) else ""
        var fill = paint(e.fill, "f" + id, w, h, defs)
        var stroke = paint(e.stroke, "s" + id, w, h, defs) if e.stroke else "none"
        if e.open:
            body = (((((((((("<path d=\"" + sd) + "\" fill=\"none\" stroke=\"") + esc(stroke)) + "\" stroke-width=\"") + n2(e.sw)) + "\" stroke-linecap=\"") + ("butt" if (e.dash == "dashed") else "round")) + "\" stroke-linejoin=\"round\"") + (((" stroke-dasharray=\"" + PL.dashArr(e).map(n2).join(" ")) + "\"") if e.dash else "")) + "/>") if ((e.sw > 0) and e.stroke) else ""
        else:
            if ((e.sw > 0) and e.stroke) and (not e.fill):
                body += ((((((("<path d=\"" + sd) + "\" fill=\"none\" stroke=\"") + esc(stroke)) + "\" stroke-width=\"") + n2(e.sw)) + "\" stroke-linejoin=\"round\"") + ((((" stroke-dasharray=\"" + PL.dashArr(e).map(n2).join(" ")) + "\"") + (" stroke-linecap=\"round\"" if (e.dash == "dotted") else "")) if e.dash else "")) + "/>"
            elif ((e.sw > 0) and e.stroke) and (not PL.strokeOver(e)):
                var S = Math.ceil(e.sw * 2) + 4
                var mid = "m" + id
                defs.push(((((((((((((((((((((("<mask id=\"" + mid) + "\" maskUnits=\"userSpaceOnUse\" x=\"") + (-S)) + "\" y=\"") + (-S)) + "\" width=\"") + n2(w + (2 * S))) + "\" height=\"") + n2(h + (2 * S))) + "\"><rect x=\"") + (-S)) + "\" y=\"") + (-S)) + "\" width=\"") + n2(w + (2 * S))) + "\" height=\"") + n2(h + (2 * S))) + "\" fill=\"#fff\"/><path d=\"") + sd) + "\" fill=\"#000\"") + eo) + "/></mask>")
                body += ((((((((("<path d=\"" + sd) + "\" fill=\"none\" stroke=\"") + esc(stroke)) + "\" stroke-width=\"") + n2(e.sw * 2)) + "\" stroke-linejoin=\"round\"") + ((((" stroke-dasharray=\"" + PL.dashArr(e).map(n2).join(" ")) + "\"") + (" stroke-linecap=\"round\"" if (e.dash == "dotted") else "")) if e.dash else "")) + " mask=\"url(#") + mid) + ")\"/>"
            body += ((((("<path d=\"" + sd) + "\" fill=\"") + esc(fill)) + "\"") + eo) + "/>"
            if PL.strokeOver(e):
                body += ((((((("<path d=\"" + sd) + "\" fill=\"none\" stroke=\"") + esc(stroke)) + "\" stroke-width=\"") + n2(e.sw * 2)) + "\" stroke-linejoin=\"round\"") + (((" stroke-dasharray=\"" + PL.dashArr(e).map(n2).join(" ")) + "\"") if e.dash else "")) + "/>"
    elif e.type == "text":
        var up = String(e.text).toUpperCase() if e.upper else String(e.text)
        if e.kd and window.KDText:
            try:
                var r = await KDText.raster(up, {"w": e.w, "size": e.size, "color": e.color, "font": PL.fontStack(e.font), "bold": e.bold, "italic": e.italic, "align": e.align, "lh": e.lh or 1.2, "scale": 2})
                body = ((((("<image href=\"" + r.canvas.toDataURL("image/png")) + "\" width=\"") + n2(e.w)) + "\" height=\"") + n2(r.h)) + "\"/>"
            except Exception as x:
                body = ""
        else:
            var lines = wrapLines(e, up)
            var lh = e.size * (e.lh or 1.2)
            var fcss = PL.fontCss(e)
            var fillT = paint(e.color, "t" + id, w, h, defs)
            var anchor = "middle" if (e.align == "center") else ("end" if (e.align == "right") else "start")
            var x = (w / 2) if (e.align == "center") else (w if (e.align == "right") else 0)
            def _cbdwc1_7(ln, i):
                m = metrics(fcss, ln)
                A = m.fontBoundingBoxAscent if (m.fontBoundingBoxAscent != None) else (e.size * 0.8)
                D = m.fontBoundingBoxDescent if (m.fontBoundingBoxDescent != None) else (e.size * 0.2)
                y = ((i * lh) + ((lh - (A + D)) / 2)) + A
                body += ((((((("<text x=\"" + n2(x)) + "\" y=\"") + n2(y)) + "\" text-anchor=\"") + anchor) + "\" xml:space=\"preserve\">") + esc(ln)) + "</text>"
            lines.forEach(_cbdwc1_7)
            body = (((((((((((((("<g font-family=\"" + esc(PL.fontStack(e.font))) + "\" font-size=\"") + n2(e.size)) + "\" font-weight=\"") + (700 if e.bold else 400)) + "\" font-style=\"") + ("italic" if e.italic else "normal")) + "\"") + (((" letter-spacing=\"" + n2(e.ls)) + "\"") if e.ls else "")) + (" text-decoration=\"underline\"" if e.underline else "")) + " fill=\"") + esc(fillT)) + "\">") + body) + "</g>"
    elif e.type == "image":
        var src = e.src or ((ctx.imgSrc(e) or ctx.imgSrc(e.img)) if ctx.imgSrc else None)
        if not src:
            return ""
        var cid = "c" + id
        var flt = ((" style=\"filter:" + esc(PL.filterCss(e.filter))) + "\"") if (e.filter and PL.filterCss) else ""
        if e.radius:
            defs.push(((("<clipPath id=\"" + cid) + "\"><path d=\"") + PL.SHAPES.rect.d(w, h, e.radius)) + "\"/></clipPath>")
            body = ("<g clip-path=\"url(#" + cid) + ")\">"
        body += (((((((("<image href=\"" + src) + "\" width=\"") + n2(w)) + "\" height=\"") + n2(h)) + "\" preserveAspectRatio=\"none\"") + flt) + "/>") + ("</g>" if e.radius else "")
    elif (e.type == "chip") and PL.chipParts:
        var parts = PL.chipParts(e)
        var inner = ""
        cfor var i = 0; i < parts.length; i += 1:
            inner += await one(parts[i], ctx, True)
        body = inner
    else:
        return ""
    if not body:
        return ""
    sk = ctx.skipped
    f = filterOf(e, "fl" + id, defs, sk)
    cx = e.x + (w / 2)
    cy = e.y + (h / 2)
    tr = (((("translate(" + n2(cx)) + " ") + n2(cy)) + ")") if inChip else (((("translate(" + n2(cx)) + " ") + n2(cy)) + ")")
    tr += ((((((((" rotate(" + n2(e.rot)) + ")") if e.rot else "") + (((((" scale(" + ((-1) if e.flipX else 1)) + " ") + ((-1) if e.flipY else 1)) + ")") if (e.flipX or e.flipY) else "")) + " translate(") + n2((-w) / 2)) + " ") + n2((-h) / 2)) + ")"
    if e.type == "chip":
        # a chip's parts already sit inside the chip's own box
        pass
    style = ((" style=\"mix-blend-mode:" + e.blend) + "\"") if (e.blend and (e.blend != "normal")) else ""
    return (((((((((((("<defs>" + defs.join("")) + "</defs>") if defs.length else "") + "<g transform=\"") + tr) + "\"") + (((" opacity=\"" + n2(e.opacity)) + "\"") if ((e.opacity != None) and (e.opacity < 1)) else "")) + f) + style) + (((" data-name=\"" + esc(e.name)) + "\"") if e.name else "")) + ">") + body) + "</g>"
# #rrggbbaa colors are written the way every vector editor reads them: the six digits plus fill-opacity (stroke-opacity, stop-opacity, flood-opacity)
def alphaAttrs(svg):
    def _cbdwc1_8(m, k, rgb, aa):
        o = "stop-opacity" if (k == "stop-color") else ("flood-opacity" if (k == "flood-color") else (k + "-opacity"))
        return ((((((k + "=\"#") + rgb) + "\" ") + o) + "=\"") + (Math.round((parseInt(aa, 16) / 255) * 1000) / 1000)) + "\""
    return svg.replace(regex("\\b(fill|stroke|stop-color|flood-color)=\"#([0-9a-fA-F]{6})([0-9a-fA-F]{2})\"", "g"), _cbdwc1_8)
async def make(pg, opt):
    opt = opt or {}
    ctx = {"imgSrc": opt.imgSrc, "skipped": {}}
    defs = []
    bg = ""
    pgd = pg.gp or {}
    if opt.bg != False:
        var b = pg.bg or {"t": "solid", "c": "#ffffff"}
        if b.t == "grad":
            var d = PL.svgGradDef("pbg", b, pg.w, pg.h)
            defs.push(d.replace(regex("^<defs>|<\\/defs>$", "g"), ""))
            bg = ((("<rect width=\"" + pg.w) + "\" height=\"") + pg.h) + "\" fill=\"url(#pbg)\"/>"
        else:
            bg = ((((("<rect width=\"" + pg.w) + "\" height=\"") + pg.h) + "\" fill=\"") + esc(b.c or "#ffffff")) + "\"/>"
    out = ""
    cfor var i = 0; i < pg.els.length; i += 1:
        out += await one(pg.els[i], ctx, False)
    skipped = Object.keys(ctx.skipped)
    return alphaAttrs((((((((((((("<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"" + n2(pg.w)) + "\" height=\"") + n2(pg.h)) + "\" viewBox=\"0 0 ") + n2(pg.w)) + " ") + n2(pg.h)) + "\">") + ((("<!-- Pally could not write these effects as vectors: " + skipped.join(", ")) + " -->") if skipped.length else "")) + ((("<defs>" + defs.join("")) + "</defs>") if defs.length else "")) + bg) + out) + "</svg>")
window.PallySVGOut = {"make": make}
