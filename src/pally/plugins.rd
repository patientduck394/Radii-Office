# radix: js
# Pally plugins: the Pally side of Radii Plugins (../radii-plugins.js). Plugins get api.pally to read and change the design, plus the shared api.command / api.on / api.storage. Uncopyright.
def _cb9xpl_1():
    js("'use strict'")
    P = window.Palette
    PL = window.PL
    X = window.PallyPro
    R = window.RadiiPlugins
    if (((not P) or (not PL)) or (not X)) or (not R):
        return
    def pg():
        d = P.doc()
        return d.pages[d.cur]
    def sel():
        ids = P.sel()
        def _cb9xpl_2(e):
            return ids.indexOf(e.id) >= 0
        return pg().els.filter(_cb9xpl_2)
    EX = [{"name": "Random colors", "about": "Gives every picked shape a new random color (one command).", "code": "// ==Plugin==\n// @name Random colors\n// @description Gives every picked shape a new random color\n// @version 1.0\n// @license = Unlicense\n// ==/Plugin==\napi.command({ label: \"Random colors for the picked shapes\", run: function () {\n  var els = api.pally.selection().filter(function (e) { return e.type === \"shape\"; });\n  if (!els.length) return api.toast(\"Pick some shapes first!\");\n  els.forEach(function (e) { e.fill = \"hsl(\" + Math.floor(Math.random() * 360) + \" 80% 55%)\"; });\n  api.pally.commit();\n  api.toast(\"Colored \" + els.length + \" shapes!\");\n} });"}, {"name": "Rainbow circles", "about": "Adds a row of rainbow circles to the page.", "code": "// ==Plugin==\n// @name Rainbow circles\n// @description Adds a row of rainbow circles\n// @version 1.0\n// @license = Unlicense\n// ==/Plugin==\napi.command({ label: \"Add rainbow circles\", run: function () {\n  var p = api.pally.page(), n = 7, d = Math.min(p.w / (n + 1), 160);\n  for (var i = 0; i < n; i++) api.pally.addShape(\"circle\", { x: (p.w - n * d) / 2 + i * d, y: p.h / 2 - d / 2, w: d * 0.9, h: d * 0.9, fill: \"hsl(\" + (i * 360 / n) + \" 85% 55%)\" });\n  api.pally.commit();\n} });"}, {"name": "Count things", "about": "Shows how many layers are on the page whenever you press its command.", "code": "// ==Plugin==\n// @name Count things\n// @description Counts what is on the page\n// @version 1.0\n// @license = Unlicense\n// ==/Plugin==\napi.command({ label: \"How many things are on this page?\", run: function () {\n  var els = api.pally.page().els, kinds = {};\n  els.forEach(function (e) { kinds[e.type] = (kinds[e.type] || 0) + 1; });\n  api.toast(els.length + \" layers: \" + Object.keys(kinds).map(function (k) { return kinds[k] + \" \" + k; }).join(\", \"));\n} });"}]
    # presets: ready-made plugins written in PluginScript
    js(r"""var PRESETS = [
    { name: 'Shape tools', tag: 'more tools', about: 'Grids of shapes, rings of dots, rainbow stripes and confetti, one command each.', code: String.raw`# ==Plugin==
# @name Shape tools
# @description Grids, rings, stripes and confetti
# @version 1.0
# @license = Unlicense
# ==/Plugin==

helping Pally

def ask_number(question, fallback):
    answer = ask(question, str(fallback))
    if answer is None:
        return None
    try:
        return int(answer)
    except e:
        toast("That is not a number!")
        return None

@command("Grid of squares...")
def grid():
    cols = ask_number("How many columns?", 4)
    rows = ask_number("How many rows?", 4)
    if cols is None or rows is None:
        return
    w, h = page_size()
    size = min(w / (cols + 1), h / (rows + 1)) * 0.85
    gap = size * 0.18
    x0 = (w - (cols * (size + gap) - gap)) / 2
    y0 = (h - (rows * (size + gap) - gap)) / 2
    made = []
    for r in range(rows):
        for c in range(cols):
            made.append(add_shape("round", x=x0 + c * (size + gap), y=y0 + r * (size + gap), w=size, h=size, fill=hsl((r * cols + c) * 360 / (rows * cols), 80, 60)))
    select(made)
    commit()

@command("Ring of dots...")
def ring():
    n = ask_number("How many dots?", 12)
    if n is None:
        return
    w, h = page_size()
    radius = min(w, h) * 0.32
    dot = radius * 2 * pi / n * 0.6
    made = []
    for i in range(n):
        a = 2 * pi * i / n
        made.append(add_shape("circle", x=w / 2 + cos(a) * radius - dot / 2, y=h / 2 + sin(a) * radius - dot / 2, w=dot, h=dot, fill=hsl(i * 360 / n, 85, 58)))
    select(made)
    commit()

@command("Rainbow stripes")
def stripes():
    w, h = page_size()
    colors = 7
    made = []
    for i in range(colors):
        made.append(add_shape("rect", x=0, y=i * h / colors, w=w, h=h / colors + 1, fill=hsl(i * 360 / colors, 85, 55)))
    select(made)
    commit()

@command("Confetti")
def confetti():
    w, h = page_size()
    made = []
    for i in range(60):
        size = randint(14, 56)
        kind = choice(["circle", "rect", "tri", "star"])
        made.append(add_shape(kind, x=random() * (w - size), y=random() * (h - size), w=size, h=size, fill=hsl(randint(0, 360), 85, 58), rot=randint(0, 359)))
    select(made)
    commit()
` },
    { name: 'Color tools', tag: 'more tools', about: 'Random colors, rainbow fills, darker and lighter, and swap fill with outline for the picked shapes.', code: String.raw`# ==Plugin==
# @name Color tools
# @description Recolor the picked shapes in one click
# @version 1.0
# @license = Unlicense
# ==/Plugin==

helping Pally

def shapes():
    found = [e for e in selection() if e.type == "shape"]
    if not found:
        toast("Pick some shapes first!")
    return found

@command("Random colors")
def random_colors():
    for e in shapes():
        e.fill = hsl(randint(0, 360), 80, 58)
    commit()

@command("Rainbow across the selection")
def rainbow():
    found = shapes()
    n = max(len(found), 1)
    for i, e in enumerate(found):
        e.fill = hsl(i * 300 / n, 85, 56)
    commit()

@command("Darker")
def darker_fill():
    for e in shapes():
        if e.fill is not None and type(e.fill) == "str":
            e.fill = darker(e.fill, 0.15)
    commit()

@command("Lighter")
def lighter_fill():
    for e in shapes():
        if e.fill is not None and type(e.fill) == "str":
            e.fill = lighter(e.fill, 0.15)
    commit()

@command("Swap fill and outline")
def swap():
    for e in shapes():
        if type(e.fill) == "str" and e.stroke is not None:
            old = e.fill
            e.fill = e.stroke
            e.stroke = old
    commit()
` },
    { name: 'Arrange tools', tag: 'more tools', about: 'Align, distribute and match the size of the picked layers, or center them on the page.', code: String.raw`# ==Plugin==
# @name Arrange tools
# @description Align, distribute, match size, center on page
# @version 1.0
# @license = Unlicense
# ==/Plugin==

helping Pally

def picked(minimum):
    found = selection()
    if len(found) < minimum:
        toast("Pick at least " + str(minimum) + " layers first!")
        return []
    return found

@command("Align left edges")
def align_left():
    found = picked(2)
    if found:
        left = min([e.x for e in found])
        for e in found:
            e.x = left
        commit()

@command("Align top edges")
def align_top():
    found = picked(2)
    if found:
        top = min([e.y for e in found])
        for e in found:
            e.y = top
        commit()

@command("Space out horizontally")
def distribute_x():
    found = sorted(picked(3), key=lambda e: e.x)
    if found:
        first = found[0].x
        last = found[-1].x
        step = (last - first) / (len(found) - 1)
        for i, e in enumerate(found):
            e.x = first + step * i
        commit()

@command("Space out vertically")
def distribute_y():
    found = sorted(picked(3), key=lambda e: e.y)
    if found:
        first = found[0].y
        last = found[-1].y
        step = (last - first) / (len(found) - 1)
        for i, e in enumerate(found):
            e.y = first + step * i
        commit()

@command("Same size as the first")
def same_size():
    found = picked(2)
    if found:
        for e in found[1:]:
            e.w = found[0].w
            e.h = found[0].h
        commit()

@command("Center on the page")
def center():
    found = picked(1)
    w, h = page_size()
    for e in found:
        e.x = (w - e.w) / 2
        e.y = (h - e.h) / 2
    commit()
` },
    { name: 'Text tools', tag: 'more tools', about: 'UPPERCASE, lowercase, Title Case and a lorem ipsum paragraph for text layers.', code: String.raw`# ==Plugin==
# @name Text tools
# @description Change the case of text layers, add lorem ipsum
# @version 1.0
# @license = Unlicense
# ==/Plugin==

helping Pally

def texts():
    found = [e for e in selection() if e.type == "text"]
    if not found:
        toast("Pick some text first!")
    return found

@command("UPPERCASE the picked text")
def shout():
    for e in texts():
        e.text = e.text.upper()
    commit()

@command("lowercase the picked text")
def whisper():
    for e in texts():
        e.text = e.text.lower()
    commit()

@command("Title Case the picked text")
def title_case():
    for e in texts():
        e.text = e.text.title()
    commit()

@command("Add a lorem ipsum paragraph")
def lorem():
    w, h = page_size()
    t = add_text("Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.", x=w * 0.1, y=h * 0.4, w=w * 0.8, size=max(24, w / 30), lh=1.4)
    select([t])
    commit()
` }
  ];""")
    declare PRESETS
    def _cb9xpl_3(m):
        X.toast(m)
    def _cb9xpl_4():
        return EX
    def _cb9xpl_5():
        return "api.pally: doc(), page(), selection(), select(ids), addShape(shape, props), addText(text, props), update(el, props), remove(els), commit(). Events (api.on): \"select\" and \"change\"."
    def _cb9xpl_6():
        return PRESETS
    def _cb9xpl_7(api):
        cc = None
        def _cb9xpl_8(c):
            if not cc:
                cc = document.createElement("canvas").getContext("2d")
            cc.fillStyle = "#000"
            cc.fillStyle = String(c)
            v = cc.fillStyle
            if v[0] == "#":
                return [parseInt(v.slice(1, 3), 16), parseInt(v.slice(3, 5), 16), parseInt(v.slice(5, 7), 16)]
            m = regex("rgba?\\(([^)]+)\\)", "").exec(v)
            return m[1].split(",").slice(0, 3).map(parseFloat) if m else [0, 0, 0]
        rgbOf = _cb9xpl_8
        def _cb9xpl_9(r):
            def _cb9xpl_10(n):
                n = Math.max(0, Math.min(255, Math.round(n)))
                return ("0" if (n < 16) else "") + n.toString(16)
            return "#" + r.map(_cb9xpl_10).join("")
        hex = _cb9xpl_9
        def _cb9xpl_11():
            p = pg()
            return [p.w, p.h]
        def _cb9xpl_12(l):
            def _cb9xpl_13(x):
                return x.id if (x and x.id) else x
            P.select((l or []).map(_cb9xpl_13))
            return None
        def _cb9xpl_14(kind, o):
            o = o or {}
            e = PL.T.shape(String(kind), o.x or 0, o.y or 0, o.w or 200, o.h or (o.w or 200), "#ff8a1f" if (o.fill == undefined) else o.fill, o)
            pg().els.push(e)
            return e
        def _cb9xpl_15(text, o):
            o = o or {}
            e = PL.T.text(String(text), o.x or 0, o.y or 0, o.w or 600, o.size or 48, o)
            pg().els.push(e)
            return e
        def _cb9xpl_16(l):
            def _cb9xpl_17(x):
                return x.id if (x and x.id) else x
            ids = (l if Array.isArray(l) else [l]).map(_cb9xpl_17)
            p = pg()
            def _cb9xpl_18(e):
                return ids.indexOf(e.id) < 0
            p.els = p.els.filter(_cb9xpl_18)
            return None
        def _cb9xpl_19():
            P.drawPage()
            P.commit()
            return None
        def _cb9xpl_20(h, s, l):
            return ((((("hsl(" + (Math.round(h) % 360)) + " ") + Math.round(s)) + "% ") + Math.round(l)) + "%)"
        def _cb9xpl_21(a, b, t):
            x = rgbOf(a)
            y = rgbOf(b)
            return hex([x[0] + ((y[0] - x[0]) * t), x[1] + ((y[1] - x[1]) * t), x[2] + ((y[2] - x[2]) * t)])
        def _cb9xpl_22(c, t):
            def _cb9xpl_23(v):
                return v * (1 - (0.2 if (t == None) else t))
            return hex(rgbOf(c).map(_cb9xpl_23))
        def _cb9xpl_24(c, t):
            def _cb9xpl_25(v):
                return v + ((255 - v) * (0.2 if (t == None) else t))
            return hex(rgbOf(c).map(_cb9xpl_25))
        return {"selection": sel, "page": pg, "page_size": _cb9xpl_11, "select": _cb9xpl_12, "add_shape": _cb9xpl_14, "add_text": _cb9xpl_15, "remove": _cb9xpl_16, "commit": _cb9xpl_19, "hsl": _cb9xpl_20, "mix": _cb9xpl_21, "darker": _cb9xpl_22, "lighter": _cb9xpl_24}
    def _cb9xpl_26(api):
        def _cb9xpl_27():
            return P.doc()
        def _cb9xpl_28(ids):
            def _cb9xpl_29(x):
                return x.id if (x and x.id) else x
            P.select((ids or []).map(_cb9xpl_29))
        def _cb9xpl_30(shape, o):
            o = o or {}
            e = PL.T.shape(shape, o.x or 0, o.y or 0, o.w or 200, o.h or 200, "#ff8a1f" if (o.fill == undefined) else o.fill, o)
            pg().els.push(e)
            P.drawPage()
            return e
        def _cb9xpl_31(text, o):
            o = o or {}
            e = PL.T.text(text, o.x or 0, o.y or 0, o.w or 400, o.size or 48, o)
            pg().els.push(e)
            P.drawPage()
            return e
        def _cb9xpl_32(e, props):
            Object.assign(e, props or {})
            P.drawPage()
        def _cb9xpl_33(els):
            def _cb9xpl_34(x):
                return x.id or x
            ids = (els or []).map(_cb9xpl_34)
            p = pg()
            def _cb9xpl_35(e):
                return ids.indexOf(e.id) < 0
            p.els = p.els.filter(_cb9xpl_35)
            P.drawPage()
        def _cb9xpl_36():
            P.drawPage()
            P.commit()
        return {"pally": {"doc": _cb9xpl_27, "page": pg, "selection": sel, "select": _cb9xpl_28, "addShape": _cb9xpl_30, "addText": _cb9xpl_31, "update": _cb9xpl_32, "remove": _cb9xpl_33, "commit": _cb9xpl_36}}
    R.init("pally", {"toast": _cb9xpl_3, "examples": _cb9xpl_4, "docs": _cb9xpl_5, "presets": _cb9xpl_6, "script": _cb9xpl_7, "api": _cb9xpl_26})
    # events for plugins: the design changed, the selection changed
    oc = P.commit
    os = P.select
    def _cb9xpl_37():
        r = oc.apply(this, arguments)
        try:
            R.emit("pally", "change", {"page": pg()})
        except Exception as e:
            # plugins never break the app
            pass
        return r
    P.commit = _cb9xpl_37
    def _cb9xpl_38():
        r = os.apply(this, arguments)
        try:
            R.emit("pally", "select", {"selection": sel()})
        except Exception as e:
            # none
            pass
        return r
    P.select = _cb9xpl_38
    def menu(a):
        cmds = R.commands("pally")
        def _cb9xpl_39(c, i):
            return ((((("<button class=\"pro-go\" data-i=\"" + i) + "\" title=\"") + (c.plugin or "").replace(regex("\"", "g"), "")) + "\">") + c.label.replace(regex("<", "g"), "&lt;")) + "</button>"
        def _cb9xpl_40(c, i):
            return ((((("<button class=\"pro-go\" data-i=\"" + i) + "\" title=\"") + (c.plugin or "").replace(regex("\"", "g"), "")) + "\">") + c.label.replace(regex("<", "g"), "&lt;")) + "</button>"
        def _cb9xpl_41(p):
            def _cb9xpl_42(b):
                def _cb9xpl_43():
                    X.closePop and X.closePop()
                    R.runCommand("pally", cmds[+b.dataset.i].id)
                b.onclick = _cb9xpl_43
            p.querySelectorAll("#plc [data-i]").forEach(_cb9xpl_42)
            def _cb9xpl_44():
                X.closePop and X.closePop()
                R.openManager("pally")
            p.querySelector("#plm").onclick = _cb9xpl_44
        X.open(a, ("<h5>Plugins</h5>" + ((("<div class=\"pro-col\" id=\"plc\">" + cmds.map(_cb9xpl_40).join("")) + "</div>") if cmds.length else "<p class=\"pro-none\" style=\"margin-top:0\">No plugin commands yet!</p>")) + "<div class=\"pro-row\"><button class=\"pro-go\" id=\"plm\">Manage plugins…</button></div>", _cb9xpl_41)
    X.btn("auto", "Plugins", menu)
    def _cb9xpl_45():
        R.openManager("pally")
    window.PallyPlugins = {"open": _cb9xpl_45}
_cb9xpl_1()
