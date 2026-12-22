# radix: js wrap
# Pally Adjustments (Unlicense / CC0): adjustment layers (Hue / Saturation, Brightness / Contrast, Black and White, Invert, Sepia, Blur) that change everything beneath them.
# On screen an adjustment layer is a see-through box with a backdrop filter; in a downloaded picture the same filter is applied to what was drawn so far.
js("'use strict'")
js(r"""var PL = window.PL = window.PL || {};""")
declare PL
PL.ADJ = {"huesat": {"name": "Hue/Saturation", "d": {"hue": 0, "sat": 0, "light": 0, "colorize": False}}, "bc": {"name": "Brightness/Contrast", "d": {"br": 0, "co": 0}}, "bw": {"name": "Black & White", "d": {"amt": 100, "co": 10}}, "invert": {"name": "Invert", "d": {"amt": 100}}, "sepia": {"name": "Sepia", "d": {"amt": 80}}, "blur": {"name": "Blur", "d": {"r": 6}}, "clear": {"name": "Clear", "d": {}}}
PL.ADJLIST = ["huesat", "bc", "bw", "invert", "sepia", "blur"]
def _cbm52u_1(e):
    k = e.kind or "huesat"
    if k == "huesat":
        return (((((("sepia(1) hue-rotate(" + ((e.hue or 0) - 50)) + "deg) saturate(") + (1 + ((e.sat or 0) / 50))) + ") brightness(") + (1 + ((e.light or 0) / 100))) + ")") if e.colorize else (((((("hue-rotate(" + (e.hue or 0)) + "deg) saturate(") + Math.max(0, 1 + ((e.sat or 0) / 100))) + ") brightness(") + Math.max(0, 1 + ((e.light or 0) / 100))) + ")")
    if k == "bc":
        return ((("brightness(" + Math.max(0, 1 + ((e.br or 0) / 100))) + ") contrast(") + Math.max(0, 1 + ((e.co or 0) / 100))) + ")"
    if k == "bw":
        return ((("grayscale(" + ((100 if (e.amt == None) else e.amt) / 100)) + ") contrast(") + (1 + ((e.co or 0) / 100))) + ")"
    if k == "invert":
        return ("invert(" + ((100 if (e.amt == None) else e.amt) / 100)) + ")"
    if k == "sepia":
        return ("sepia(" + ((80 if (e.amt == None) else e.amt) / 100)) + ")"
    if k == "blur":
        return ("blur(" + (e.r or 0)) + "px)"
    return "none"
PL.adjCss = _cbm52u_1
def _cbm52u_2(kind, pg):
    k = kind if PL.ADJ[kind] else "huesat"
    return Object.assign({"id": "a" + Math.random().toString(36).slice(2, 9), "type": "adjust", "kind": k, "name": PL.ADJ[k].name, "x": 0, "y": 0, "w": pg.w, "h": pg.h, "rot": 0, "opacity": 1, "locked": False, "apply": "below", "pick": []}, JSON.parse(JSON.stringify(PL.ADJ[k].d)))
PL.adjNew = _cbm52u_2
# Which layers an adjustment changes. It never touches the page background. Everything below it (down to the nearest Clear layer), only the layer right below it,
# or just the layers you picked. A Clear layer is a wall: adjustments above it do not reach the layers under it.
def hasId(it, ids):
    def _cbm52u_3(k):
        return hasId(k, ids)
    return (ids.indexOf(it.e.id) >= 0) if it.e else it.kids.some(_cbm52u_3)
def _cbm52u_4(pg):
    items = []
    def _cbm52u_5(e):
        if e.hidden:
            return
        items.push({"e": e})
    pg.els.forEach(_cbm52u_5)
    def _cbm52u_6(it):
        return (it.e and (it.e.type == "adjust")) and (it.e.kind == "clear")
    isClear = _cbm52u_6
    cfor var i = 0; i < items.length; i += 1:
        var e = items[i].e
        if ((not e) or (e.type != "adjust")) or (e.kind == "clear"):
            continue
        var lo = 0
        cfor var j = i - 1; j >= 0; j -= 1:
            if isClear(items[j]):
                lo = j + 1
                break
        var cand = []
        cfor j = lo; j < i; j += 1:
            if not isClear(items[j]):
                cand.push(j)
        if e.apply == "layer":
            cand = cand.slice(-1)
        elif e.apply == "pick":
            var ids = e.pick or []
            def _cbm52u_7(k):
                return hasId(items[k], ids)
            cand = cand.filter(_cbm52u_7)
        if not cand.length:
            items.splice(i, 1)
            i -= 1
            continue
        def _cbm52u_8(k):
            return items[k]
        var at = cand[cand.length - 1]
        var grp = {"adj": e, "kids": cand.map(_cbm52u_8)}
        var gone = cand.concat([i])
        var out = []
        cfor j = 0; j < items.length; j += 1:
            if j == at:
                out.push(grp)
            elif gone.indexOf(j) < 0:
                out.push(items[j])
        items = out
        i = at
    def _cbm52u_9(it):
        return not (it.e and (it.e.type == "adjust"))
    return items.filter(_cbm52u_9)
PL.adjPlan = _cbm52u_4
# the screen version: the layers an adjustment reaches are put in a wrapper that carries the filter
def _cbm52u_10(n, e):
    n.className = "el adj"
    n.dataset.id = e.id
    n.innerHTML = ""
    n.style.cssText = "display:none"
    return n
PL.adjPaint = _cbm52u_10
def _cbm52u_11(pg, box, nodes):
    plan = PL.adjPlan(pg)
    box.textContent = ""
    js(r"""(function build(items, parent) { items.forEach(function (it) { if (it.adj) { var g = document.createElement('div'); g.className = 'adjg'; g.style.cssText = 'filter:' + PL.adjCss(it.adj) + ';opacity:' + (it.adj.opacity == null ? 1 : it.adj.opacity); build(it.kids, g); parent.appendChild(g); } else if (nodes[it.e.id]) parent.appendChild(nodes[it.e.id]); }); })(plan, box);""")
    def _cbm52u_12(e):
        if nodes[e.id] and (not nodes[e.id].parentNode):
            box.appendChild(nodes[e.id])
    pg.els.forEach(_cbm52u_12)
PL.adjDom = _cbm52u_11
# the picture version: each group is drawn alone on a clear sheet, then put back with the filter
def _cbm52u_13(ctx, items, imgs, pg, scale, drawEl):
    def _cbm52u_14(it):
        if not it.adj:
            drawEl(ctx, it.e, imgs)
            return
        off = document.createElement("canvas")
        off.width = ctx.canvas.width
        off.height = ctx.canvas.height
        c2 = off.getContext("2d")
        c2.scale(scale, scale)
        PL.adjDraw(c2, it.kids, imgs, pg, scale, drawEl)
        ctx.save()
        ctx.setTransform(1, 0, 0, 1, 0, 0)
        if "filter" in ctx:
            ctx.filter = PL.adjCss(it.adj)
        ctx.globalAlpha = 1 if (it.adj.opacity == None) else it.adj.opacity
        ctx.drawImage(off, 0, 0)
        ctx.restore()
    items.forEach(_cbm52u_14)
PL.adjDraw = _cbm52u_13
