# radix: js wrap
# Pally extras: turn lines into paths and strokes into shapes, give lines dashes and arrowheads, make charts and tables, and recolor a page. Uncopyright.
js("'use strict'")
P = window.Palette
X = window.PallyPro
PL = window.PL
if ((not P) or (not X)) or (not PL):
    return
ICO = {"convert": "<circle cx=\"5\" cy=\"18\" r=\"2\"/><circle cx=\"19\" cy=\"6\" r=\"2\"/><path d=\"M7 17C12 16 12 8 17 7\"/>", "chart": "<path d=\"M4 4v16h16M8 16v-5M12 16V7M16 16v-7\"/>", "table": "<path d=\"M4 5h16v14H4zM4 10h16M4 14.5h16M10 10v9\"/>", "recolor": "<path d=\"M12 3a9 9 0 1 0 0 18c2 0 2-1.5 1.5-2.5S14 16 16 16h2a3 3 0 0 0 3-3c0-5.5-4-10-9-10z\"/><circle cx=\"8\" cy=\"10\" r=\"1\"/><circle cx=\"12\" cy=\"7.5\" r=\"1\"/><circle cx=\"16\" cy=\"10\" r=\"1\"/>"}
def mk(ic, label, fn):
    b = X.btn("auto", label, fn)
    b.querySelector("svg").innerHTML = ICO[ic]
    return b
def pg():
    d = P.doc()
    return d.pages[d.cur]
def shapes():
    def _cbo4pu_1(e):
        return e.type == "shape"
    return X.sels().filter(_cbo4pu_1)
def done(ids, msg):
    P.drawPage()
    P.select(ids)
    P.commit()
    P.render and P.render()
    X.toast(msg)
def swap(old, ne):
    p = pg()
    i = p.els.indexOf(old)
    if i >= 0:
        if old.g:
            ne.g = old.g
        p.els[i] = ne
# ---------- lines and paths ----------
# a Line is a thin filled box: it becomes a two point path with a stroke, so its ends can be moved and bent in the Node editor
def lineToPath(e):
    if e.shape != "line":
        return False
    half = Math.min(e.h / 2, e.w / 2) / e.w
    e.shape = "path"
    e.pn = [[half, 0.5, 0, 0], [1 - half, 0.5, 0, 0]]
    e.open = True
    e.stroke = e.fill or "#16181d"
    e.sw = e.h
    e.fill = None
    e.radius = 0
    return True
def convert():
    l = shapes()
    if not l.length:
        X.toast("Select a line or a shape first!")
        return
    ids = []
    n = 0
    def _cbo4pu_2(e):
        if lineToPath(e) or ((((e.shape != "path") and (e.shape != "compound")) and window.PallyNode) and PallyNode.toPath(e)):
            n += 1
        ids.push(e.id)
    l.forEach(_cbo4pu_2)
    if not n:
        X.toast("Those are paths already!")
        return
    done(ids, "Converted to a path! Press A to edit its points!")
def outline():
    def _cbo4pu_3(e):
        return (e.shape == "line") or ((e.sw > 0) and e.stroke)
    l = shapes().filter(_cbo4pu_3)
    if not l.length:
        X.toast("Select a line or something with a stroke!")
        return
    ids = []
    fail = 0
    def _cbo4pu_4(e):
        if e.shape == "line":
            if window.PallyNode and PallyNode.toPath(e):
                ids.push(e.id)
            return
        ne = window.PallyBool and PallyBool.outline(e)
        if not ne:
            fail += 1
            return
        swap(e, ne)
        ids.push(ne.id)
    l.forEach(_cbo4pu_4)
    if not ids.length:
        X.toast("That line is too detailed to turn into a shape!")
        return
    done(ids, "The stroke is a filled shape now!" + (" Some were skipped!" if fail else ""))
def setDash(v):
    l = shapes()
    if not l.length:
        X.toast("Select a line first!")
        return
    def _cbo4pu_5(e):
        lineToPath(e)
        if not e.stroke:
            e.stroke = "#16181d"
        if not (e.sw > 0):
            e.sw = 4
        if v:
            e.dash = v
        else:
            del e.dash
    l.forEach(_cbo4pu_5)
    def _cbo4pu_6(e):
        return e.id
    done(l.map(_cbo4pu_6), "Line style changed!")
def arrowHeads(both):
    def _cbo4pu_7(e):
        return (e.shape == "line") or ((e.shape == "path") and e.open)
    l = shapes().filter(_cbo4pu_7)
    if not l.length:
        X.toast("Select a line first!")
        return
    ids = []
    p = pg()
    def _cbo4pu_8(e):
        lineToPath(e)
        t = clone(e)
        PallyNode.toPath(t)
        pts = PallyOffset._flatten(t).pts
        if pts.length < 2:
            return
        def _cbo4pu_9(tip, from_):
            a = Math.atan2(tip[1] - from_[1], tip[0] - from_[0])
            s = Math.max(14, e.sw * 3.2)
            cx = tip[0] - ((Math.cos(a) * s) * 0.25)
            cy = tip[1] - ((Math.sin(a) * s) * 0.25)
            h = PL.T.shape("tri", Math.round(cx - (s / 2)), Math.round(cy - (s / 2)), Math.round(s), Math.round(s), e.stroke, {"rot": Math.round((((a * 180) / Math.PI) + 90) * 10) / 10})
            p.els.splice(p.els.indexOf(e) + 1, 0, h)
            ids.push(h.id)
        head = _cbo4pu_9
        def _cbo4pu_10(list):
            tip = list[0]
            want = Math.max(4, e.sw)
            cfor var i = 1; i < list.length; i += 1:
                if Math.hypot(list[i][0] - tip[0], list[i][1] - tip[1]) >= want:
                    return list[i]
            return list[list.length - 1]
        back = _cbo4pu_10
        rev = pts.slice().reverse()
        head(rev[0], back(rev))
        if both:
            head(pts[0], back(pts))
        ids.push(e.id)
        if PL.groupEls:
            def _cbo4pu_11(x):
                return ids.indexOf(x.id) >= 0
            PL.groupEls(p, p.els.filter(_cbo4pu_11))
    l.forEach(_cbo4pu_8)
    done(ids, "Arrow added!")
def clone(o):
    return JSON.parse(JSON.stringify(o))
def _cbo4pu_12(a):
    def _cbo4pu_13(p):
        def _cbo4pu_14(b):
            def _cbo4pu_15():
                X.closePop()
                js(r"""({ path: convert, outline: outline, arrow: function () { arrowHeads(false); }, arrows: function () { arrowHeads(true); } })[b.dataset.a]();""")
            b.onclick = _cbo4pu_15
        p.querySelectorAll("[data-a]").forEach(_cbo4pu_14)
        def _cbo4pu_20(b):
            def _cbo4pu_21():
                setDash(b.dataset.d)
            b.onclick = _cbo4pu_21
        p.querySelectorAll("[data-d]").forEach(_cbo4pu_20)
    X.open(a, "<h5>Lines and paths</h5><div class=\"pro-row\"><button class=\"pro-go\" data-a=\"path\">Convert to path</button><button class=\"pro-go\" data-a=\"outline\">Stroke to shape</button></div><h5>Line style</h5><div class=\"pro-seg\"><button data-d=\"\">Solid</button><button data-d=\"dashed\">Dashed</button><button data-d=\"dotted\">Dotted</button></div><div class=\"pro-row\"><button class=\"pro-go\" data-a=\"arrow\">Add arrow</button><button class=\"pro-go\" data-a=\"arrows\">Arrows on both ends</button></div><p class=\"pro-none\">Turn a line into a path to bend it, or turn a stroke into a shape to fill and combine it!</p>", _cbo4pu_13)
mk("convert", "Convert", _cbo4pu_12)
# ---------- color sets for charts, tables and recoloring ----------
SETS = [["Candy", ["#ff5d8f", "#ffb703", "#37c9a7", "#4d8dff", "#9b5de5"]], ["Ocean", ["#03045e", "#0077b6", "#00b4d8", "#90e0ef", "#caf0f8"]], ["Forest", ["#1b4332", "#2d6a4f", "#52b788", "#d9a441", "#f4ecd8"]], ["Sunset", ["#3d1e6d", "#8b2f97", "#e8488a", "#ff8a3d", "#ffd166"]], ["Office", ["#1f2a44", "#3d5a80", "#98c1d9", "#ee6c4d", "#f4f4f1"]], ["Mono", ["#111111", "#444444", "#777777", "#bbbbbb", "#eeeeee"]]]
opt = {"set": 0}
def setPicker():
    def _cbo4pu_22(s, i):
        def _cbo4pu_23(c):
            return ("<i style=\"background:" + c) + "\"></i>"
        return ((((((("<button type=\"button\" data-s=\"" + i) + "\" title=\"") + s[0]) + "\"") + (" class=\"on\"" if (opt.set == i) else "")) + ">") + s[1].map(_cbo4pu_23).join("")) + "</button>"
    return ("<div class=\"ex-sets\">" + SETS.map(_cbo4pu_22).join("")) + "</div>"
def wireSets(p, after):
    def _cbo4pu_24(b):
        def _cbo4pu_25():
            opt.set = +b.dataset.s
            def _cbo4pu_26(x):
                x.classList.toggle("on", x == b)
            p.querySelectorAll("[data-s]").forEach(_cbo4pu_26)
            if after:
                after()
        b.onclick = _cbo4pu_25
    p.querySelectorAll("[data-s]").forEach(_cbo4pu_24)
def place(list, w, h, msg):
    p = pg()
    page = {"w": 1600, "h": 1000} if p.wb else p
    k = Math.min(1, (page.w * 0.86) / w, (page.h * 0.86) / h)
    ox = (page.w - (w * k)) / 2
    oy = (page.h - (h * k)) / 2
    if p.wb:
        var sc = document.getElementById("scroll")
        ox += (sc.scrollLeft / P.getZoom()) * 0.5
        oy += (sc.scrollTop / P.getZoom()) * 0.5
    def _cbo4pu_27(e):
        e.x = Math.round(ox + (e.x * k))
        e.y = Math.round(oy + (e.y * k))
        e.w = Math.max(2, Math.round(e.w * k))
        e.h = Math.max(2, Math.round(e.h * k))
        if e.size:
            e.size = Math.max(8, Math.round(e.size * k))
        if e.sw:
            e.sw = Math.max(1, Math.round(e.sw * k))
        p.els.push(e)
    list.forEach(_cbo4pu_27)
    if PL.groupEls:
        PL.groupEls(p, list)
    def _cbo4pu_28(e):
        return e.id
    done(list.map(_cbo4pu_28), msg)
def _cbo4pu_29(text, x, y, w, size, o):
    return PL.T.text(text, x, y, w, size, o)
T = _cbo4pu_29
def chart(kind, rows, title):
    def _cbo4pu_30(r):
        return r[1]
    def _cbo4pu_31(a, r):
        return a + r[1]
    cols = SETS[opt.set][1]
    els = []
    W = 900
    H = 600
    max = Math.max.apply(None, rows.map(_cbo4pu_30)) or 1
    sum = rows.reduce(_cbo4pu_31, 0) or 1
    if title:
        els.push(T(title, 0, 0, W, 40, {"bold": True, "align": "center"}))
    if kind == "bar":
        var step = W / rows.length
        var bw = step * 0.62
        def _cbo4pu_32(r, i):
            bh = Math.max(4, (r[1] / max) * 420)
            els.push(PL.T.shape("rect", (i * step) + ((step - bw) / 2), 520 - bh, bw, bh, cols[i % cols.length], {"radius": 10}))
            els.push(T(String(r[1]), i * step, (520 - bh) - 34, step, 24, {"bold": True, "align": "center"}))
            els.push(T(r[0], i * step, 535, step, 22, {"align": "center"}))
        rows.forEach(_cbo4pu_32)
        els.push(PL.T.shape("rect", 0, 520, W, 3, "#9aa1aa"))
    elif kind == "line":
        def _cbo4pu_33(r, i):
            return [40 + ((i * (W - 80)) / Math.max(1, rows.length - 1)), 510 - ((r[1] / max) * 400)]
        var gap = W / Math.max(1, (rows.length - 1) or 1)
        var pts = rows.map(_cbo4pu_33)
        def _cbo4pu_34(q):
            return q[1]
        var ys = pts.map(_cbo4pu_34)
        var y0 = Math.min.apply(None, ys)
        var y1 = Math.max.apply(None, ys)
        var hh = Math.max(1, y1 - y0)
        els.push(PL.T.shape("rect", 0, 520, W, 3, "#9aa1aa"))
        def _cbo4pu_35(q):
            return [(q[0] - 40) / (W - 80), (q[1] - y0) / hh, 0, 0]
        els.push(PL.T.shape("path", 40, y0, W - 80, hh, None, {"open": True, "stroke": cols[0], "sw": 6, "pn": pts.map(_cbo4pu_35)}))
        def _cbo4pu_36(r, i):
            els.push(PL.T.shape("circle", pts[i][0] - 9, pts[i][1] - 9, 18, 18, cols[1]))
            els.push(T(String(r[1]), pts[i][0] - 60, pts[i][1] - 42, 120, 22, {"bold": True, "align": "center"}))
            lw = Math.min(gap, 80)
            els.push(T(r[0], pts[i][0] - (lw / 2), 535, lw, 20, {"align": "center"}))
        rows.forEach(_cbo4pu_36)
    else:
        var at = (-Math.PI) / 2
        var cx = 260
        var cy = 340
        var R = 230
        var hole = 125 if (kind == "donut") else 0
        def _cbo4pu_37(r, i):
            a2 = at + ((Math.min(0.9999, r[1] / sum) * Math.PI) * 2)
            n = Math.max(3, Math.ceil((a2 - at) / 0.08))
            poly = []
            cfor var k = 0; k <= n; k += 1:
                var t = at + (((a2 - at) * k) / n)
                poly.push([cx + (Math.cos(t) * R), cy + (Math.sin(t) * R)])
            if hole:
                cfor var j = n; j >= 0; j -= 1:
                    var u = at + (((a2 - at) * j) / n)
                    poly.push([cx + (Math.cos(u) * hole), cy + (Math.sin(u) * hole)])
            else:
                poly.push([cx, cy])
            def _cbo4pu_38(q):
                return q[0]
            def _cbo4pu_39(q):
                return q[1]
            xs = poly.map(_cbo4pu_38)
            yy = poly.map(_cbo4pu_39)
            x1 = Math.min.apply(None, xs)
            t1 = Math.min.apply(None, yy)
            w = Math.max(1, Math.max.apply(None, xs) - x1)
            h = Math.max(1, Math.max.apply(None, yy) - t1)
            def _cbo4pu_40(q):
                return [(q[0] - x1) / w, (q[1] - t1) / h, 0, 0]
            els.push(PL.T.shape("path", x1, t1, w, h, cols[i % cols.length], {"open": False, "pn": poly.map(_cbo4pu_40)}))
            els.push(PL.T.shape("round", 540, 150 + (i * 52), 30, 30, cols[i % cols.length], {"radius": 8}))
            els.push(T(((r[0] + "  ") + Math.round((r[1] / sum) * 100)) + "%", 586, 150 + (i * 52), 320, 26))
            at = a2
        rows.forEach(_cbo4pu_37)
    place(els, W, H, "Chart added! It is made of real shapes you can restyle!")
def _cbo4pu_41(a):
    def _cbo4pu_42(p):
        wireSets(p)
        def _cbo4pu_43(b):
            def _cbo4pu_44():
                def _cbo4pu_45(l):
                    i = l.lastIndexOf(",")
                    return None if (i < 0) else [l.slice(0, i).trim(), Math.abs(parseFloat(l.slice(i + 1)))]
                def _cbo4pu_46(r):
                    return r and isFinite(r[1])
                rows = p.querySelector("#excd").value.split("\n").map(_cbo4pu_45).filter(_cbo4pu_46).slice(0, 12)
                if not rows.length:
                    X.toast("Type rows like: Jan, 12!")
                    return
                title = p.querySelector("#exct").value.trim()
                X.closePop()
                chart(b.dataset.k, rows, title)
            b.onclick = _cbo4pu_44
        p.querySelectorAll("[data-k]").forEach(_cbo4pu_43)
    X.open(a, ("<h5>Chart maker</h5><input type=\"text\" id=\"exct\" placeholder=\"Title\" value=\"My chart\"><textarea id=\"excd\" rows=\"6\" spellcheck=\"false\">Jan, 12\nFeb, 19\nMar, 15\nApr, 27</textarea>" + setPicker()) + "<div class=\"pro-row\"><button class=\"pro-go\" data-k=\"bar\">Bars</button><button class=\"pro-go\" data-k=\"line\">Line</button><button class=\"pro-go\" data-k=\"pie\">Pie</button><button class=\"pro-go\" data-k=\"donut\">Donut</button></div><p class=\"pro-none\">One row each: a name, a comma and a number!</p>", _cbo4pu_42)
mk("chart", "Chart", _cbo4pu_41)
def _cbo4pu_47(a):
    def _cbo4pu_48(p):
        wireSets(p)
        def _cbo4pu_49():
            def _cbo4pu_50(l):
                return l.trim()
            def _cbo4pu_51(l):
                def _cbo4pu_52(c):
                    return c.trim()
                return l.split("|").map(_cbo4pu_52).slice(0, 8)
            rows = p.querySelector("#extd").value.split("\n").filter(_cbo4pu_50).slice(0, 14).map(_cbo4pu_51)
            if not rows.length:
                return
            def _cbo4pu_53(r):
                return r.length
            n = Math.max.apply(None, rows.map(_cbo4pu_53))
            cw = Math.min(260, 900 / n)
            rh = 56
            c = SETS[opt.set][1]
            els = []
            def _cbo4pu_54(r, y):
                els.push(PL.T.shape("rect", 0, y * rh, cw * n, rh - 3, c[0] if (y == 0) else ("#f4f5f7" if (y % 2) else "#e8eaee"), {"radius": 6}))
                cfor var x = 0; x < n; x += 1:
                    els.push(T(r[x] or "", (x * cw) + 16, (y * rh) + 14, cw - 24, 22, {"bold": y == 0, "color": "#ffffff" if (y == 0) else "#16181d"}))
            rows.forEach(_cbo4pu_54)
            X.closePop()
            place(els, cw * n, rows.length * rh, "Table added!")
        p.querySelector("#extgo").onclick = _cbo4pu_49
    X.open(a, ("<h5>Table maker</h5><textarea id=\"extd\" rows=\"6\" spellcheck=\"false\">Task | Owner | Due\nDesign | Sam | Mon\nBuild | Ari | Wed\nShip | Lee | Fri</textarea>" + setPicker()) + "<button class=\"pro-go\" id=\"extgo\">Add table</button><p class=\"pro-none\">One row per line, with | between the cells. The first row is the header!</p>", _cbo4pu_48)
mk("table", "Table", _cbo4pu_47)
# swaps every flat color on the page for one from the set, keeping light colors light and dark colors dark
def lum(c):
    m = regex("^#([0-9a-f]{6})", "i").exec(c)
    if not m:
        return None
    v = parseInt(m[1], 16)
    return (((0.299 * ((v >> 16) & 255)) + (0.587 * ((v >> 8) & 255))) + (0.114 * (v & 255))) / 255
def recolor(shuffle):
    p = pg()
    list = X.sels()
    if not list.length:
        list = p.els
    seen = []
    def _cbo4pu_55(e):
        return ["color"] if (e.type == "text") else (["fill", "stroke"] if (e.type == "shape") else [])
    get = _cbo4pu_55
    def _cbo4pu_56(e):
        def _cbo4pu_57(k):
            if (((typeof(e[k])) == "string") and (lum(e[k]) != None)) and (seen.indexOf(e[k].toLowerCase()) < 0):
                seen.push(e[k].toLowerCase())
        get(e).forEach(_cbo4pu_57)
    list.forEach(_cbo4pu_56)
    if not seen.length:
        X.toast("There are no plain colors to change here!")
        return
    def _cbo4pu_58(a, b):
        return lum(a) - lum(b)
    def _cbo4pu_59(a, b):
        return lum(a) - lum(b)
    set = SETS[opt.set][1].slice().sort(_cbo4pu_58)
    by = seen.slice().sort(_cbo4pu_59)
    map = {}
    turn = (1 + Math.floor(Math.random() * (set.length - 1))) if shuffle else 0
    def _cbo4pu_60(c, i):
        at = 2 if (by.length == 1) else Math.round((i * (set.length - 1)) / (by.length - 1))
        map[c] = set[(at + turn) % set.length]
    by.forEach(_cbo4pu_60)
    def _cbo4pu_61(e):
        def _cbo4pu_62(k):
            if ((typeof(e[k])) == "string") and map[e[k].toLowerCase()]:
                e[k] = map[e[k].toLowerCase()]
        get(e).forEach(_cbo4pu_62)
    list.forEach(_cbo4pu_61)
    def _cbo4pu_63(e):
        return e.id
    done(X.sels().map(_cbo4pu_63), "Recolored!")
def _cbo4pu_64(a):
    def _cbo4pu_65(p):
        wireSets(p)
        def _cbo4pu_66():
            recolor(False)
        p.querySelector("#exr").onclick = _cbo4pu_66
        def _cbo4pu_67():
            recolor(True)
        p.querySelector("#exs").onclick = _cbo4pu_67
    X.open(a, ("<h5>Recolor</h5>" + setPicker()) + "<div class=\"pro-row\"><button class=\"pro-go\" id=\"exr\">Apply colors</button><button class=\"pro-go\" id=\"exs\">Shuffle</button></div><p class=\"pro-none\">Changes the selection, or the whole page when nothing is selected!</p>", _cbo4pu_65)
mk("recolor", "Recolor", _cbo4pu_64)
css = document.createElement("style")
css.textContent = ".ex-sets{display:grid;grid-template-columns:repeat(3,1fr);gap:6px;margin:8px 0}.ex-sets button{display:flex;height:24px;padding:0;border:2px solid transparent;border-radius:7px;overflow:hidden;cursor:pointer;background:none}.ex-sets button i{flex:1}.ex-sets button.on{border-color:#ff8a1f}.pro-pop textarea,.pro-pop input#exct{width:100%;box-sizing:border-box;margin-top:6px;padding:8px;border-radius:8px;border:1px solid rgba(128,128,128,.35);background:rgba(128,128,128,.12);color:inherit;font:13px ui-monospace,monospace}"
document.head.appendChild(css)
