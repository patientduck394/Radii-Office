# radix: js strict wrap
# Pally Adjustments (Unlicense / CC0): adjustment layers (Hue / Saturation, Brightness / Contrast, Black and White, Invert, Sepia, Blur) that change everything beneath them.
# On screen an adjustment layer is a see-through box with a backdrop filter; in a downloaded picture the same filter is applied to what was drawn so far.
PL = (window.PL := window.PL or {})
PL.ADJ = {"huesat": {"name": "Hue/Saturation", "d": {"hue": 0, "sat": 0, "light": 0, "colorize": False}}, "bc": {"name": "Brightness/Contrast", "d": {"br": 0, "co": 0}}, "bw": {"name": "Black & White", "d": {"amt": 100, "co": 10}}, "invert": {"name": "Invert", "d": {"amt": 100}}, "sepia": {"name": "Sepia", "d": {"amt": 80}}, "blur": {"name": "Blur", "d": {"r": 6}}, "clear": {"name": "Clear", "d": {}}}
PL.ADJLIST = ["huesat", "bc", "bw", "invert", "sepia", "blur"]
def adj_css(e):
    k = e.kind or "huesat"
    if k == "huesat":
        return "sepia(1) hue-rotate(" + ((e.hue or 0) - 50) + "deg) saturate(" + (1 + (e.sat or 0) / 50) + ") brightness(" + (1 + (e.light or 0) / 100) + ")" if e.colorize else "hue-rotate(" + (e.hue or 0) + "deg) saturate(" + Math.max(0, 1 + (e.sat or 0) / 100) + ") brightness(" + Math.max(0, 1 + (e.light or 0) / 100) + ")"
    if k == "bc":
        return "brightness(" + Math.max(0, 1 + (e.br or 0) / 100) + ") contrast(" + Math.max(0, 1 + (e.co or 0) / 100) + ")"
    if k == "bw":
        return "grayscale(" + (100 if e.amt == None else e.amt) / 100 + ") contrast(" + (1 + (e.co or 0) / 100) + ")"
    if k == "invert":
        return "invert(" + (100 if e.amt == None else e.amt) / 100 + ")"
    if k == "sepia":
        return "sepia(" + (80 if e.amt == None else e.amt) / 100 + ")"
    if k == "blur":
        return "blur(" + (e.r or 0) + "px)"
    return "none"
PL.adjCss = adj_css
def adj_new(kind, pg):
    k = kind if PL.ADJ[kind] else "huesat"
    return Object.assign({"id": "a" + Math.random().toString(36).slice(2, 9), "type": "adjust", "kind": k, "name": PL.ADJ[k].name, "x": 0, "y": 0, "w": pg.w, "h": pg.h, "rot": 0, "opacity": 1, "locked": False, "apply": "below", "pick": []}, JSON.parse(JSON.stringify(PL.ADJ[k].d)))
PL.adjNew = adj_new
# Which layers an adjustment changes. It never touches the page background. Everything below it (down to the nearest Clear layer), only the layer right below it,
# or just the layers you picked. A Clear layer is a wall: adjustments above it do not reach the layers under it.
def hasId(it, ids):
    def any_k(k):
        return hasId(k, ids)
    return ids.indexOf(it.e.id) >= 0 if it.e else it.kids.some(any_k)
def adj_plan(pg):
    items = []
    def each_e(e):
        if e.hidden:
            return
        items.push({"e": e})
    pg.els.forEach(each_e)
    def fn_it(it):
        return it.e and it.e.type == "adjust" and it.e.kind == "clear"
    isClear = fn_it
    cfor var i = 0; i < items.length; i += 1:
        var e = items[i].e
        if not e or e.type != "adjust" or e.kind == "clear":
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
            def keep_k(k):
                return hasId(items[k], ids)
            cand = cand.filter(keep_k)
        if not cand.length:
            items.splice(i, 1)
            i -= 1
            continue
        def map_k(k):
            return items[k]
        var at = cand[cand.length - 1]
        var grp = {"adj": e, "kids": cand.map(map_k)}
        var gone = cand.concat([i])
        var out = []
        cfor j = 0; j < items.length; j += 1:
            if j == at:
                out.push(grp)
            elif gone.indexOf(j) < 0:
                out.push(items[j])
        items = out
        i = at
    def keep_it(it):
        return not (it.e and it.e.type == "adjust")
    return items.filter(keep_it)
PL.adjPlan = adj_plan
# the screen version: the layers an adjustment reaches are put in a wrapper that carries the filter
def adj_paint(n, e):
    n.className = "el adj"
    n.dataset.id = e.id
    n.innerHTML = ""
    n.style.cssText = "display:none"
    return n
PL.adjPaint = adj_paint
def adj_dom(pg, box, nodes):
    plan = PL.adjPlan(pg)
    box.textContent = ""
    js(r"""(function build(items, parent) { items.forEach(function (it) { if (it.adj) { var g = document.createElement('div'); g.className = 'adjg'; g.style.cssText = 'filter:' + PL.adjCss(it.adj) + ';opacity:' + (it.adj.opacity == null ? 1 : it.adj.opacity); build(it.kids, g); parent.appendChild(g); } else if (nodes[it.e.id]) parent.appendChild(nodes[it.e.id]); }); })(plan, box);""")
    def each_e_2(e):
        if nodes[e.id] and not nodes[e.id].parentNode:
            box.appendChild(nodes[e.id])
    pg.els.forEach(each_e_2)
PL.adjDom = adj_dom
# the picture version: each group is drawn alone on a clear sheet, then put back with the filter
def adj_draw(ctx, items, imgs, pg, scale, drawEl):
    def each_it(it):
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
        ctx.globalAlpha = 1 if it.adj.opacity == None else it.adj.opacity
        ctx.drawImage(off, 0, 0)
        ctx.restore()
    items.forEach(each_it)
PL.adjDraw = adj_draw
