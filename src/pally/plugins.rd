# radix: js
# Pally plugins: the Pally side of Radii Plugins (../radii-plugins.js). Plugins get api.pally to read and change the design, plus the shared api.command / api.on / api.storage. Uncopyright.
def fn_9xpl():
    use strict
    P = window.Palette
    PL = window.PL
    X = window.PallyPro
    R = window.RadiiPlugins
    if not P or not PL or not X or not R:
        return
    def pg():
        d = P.doc()
        return d.pages[d.cur]
    def sel():
        ids = P.sel()
        def keep_e(e):
            return ids.indexOf(e.id) >= 0
        return pg().els.filter(keep_e)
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
    def toast_2(m):
        X.toast(m)
    def examples_2():
        return EX
    def docs_2():
        return "api.pally: doc(), page(), selection(), select(ids), addShape(shape, props), addText(text, props), update(el, props), remove(els), commit(). Events (api.on): \"select\" and \"change\"."
    def presets_2():
        return PRESETS
    def script_2(api):
        cc = None
        def fn_c(c):
            if not cc:
                cc = document.createElement("canvas").getContext("2d")
            cc.fillStyle = "#000"
            cc.fillStyle = String(c)
            v = cc.fillStyle
            if v[0] == "#":
                return [parseInt(v.slice(1, 3), 16), parseInt(v.slice(3, 5), 16), parseInt(v.slice(5, 7), 16)]
            m = regex(r"rgba?\(([^)]+)\)", "").exec(v)
            return m[1].split(",").slice(0, 3).map(parseFloat) if m else [0, 0, 0]
        rgbOf = fn_c
        def fn_r(r):
            def map_n(n):
                n = Math.max(0, Math.min(255, Math.round(n)))
                return ("0" if n < 16 else "") + n.toString(16)
            return "#" + r.map(map_n).join("")
        hex = fn_r
        def page_size_2():
            p = pg()
            return [p.w, p.h]
        def select_2(l):
            def map_x(x):
                return x.id if x and x.id else x
            P.select((l or []).map(map_x))
            return None
        def add_shape_2(kind, o):
            o = o or {}
            e = PL.T.shape(String(kind), o.x or 0, o.y or 0, o.w or 200, o.h or (o.w or 200), "#ff8a1f" if o.fill == undefined else o.fill, o)
            pg().els.push(e)
            return e
        def add_text_2(text, o):
            o = o or {}
            e = PL.T.text(String(text), o.x or 0, o.y or 0, o.w or 600, o.size or 48, o)
            pg().els.push(e)
            return e
        def remove_2(l):
            def map_x_2(x):
                return x.id if x and x.id else x
            ids = (l if Array.isArray(l) else [l]).map(map_x_2)
            p = pg()
            def keep_e_2(e):
                return ids.indexOf(e.id) < 0
            p.els = p.els.filter(keep_e_2)
            return None
        def commit_2():
            P.drawPage()
            P.commit()
            return None
        def hsl_2(h, s, l):
            return "hsl(" + Math.round(h) % 360 + " " + Math.round(s) + "% " + Math.round(l) + "%)"
        def mix_2(a, b, t):
            x = rgbOf(a)
            y = rgbOf(b)
            return hex([x[0] + (y[0] - x[0]) * t, x[1] + (y[1] - x[1]) * t, x[2] + (y[2] - x[2]) * t])
        def darker_2(c, t):
            def map_v(v):
                return v * (1 - (0.2 if t == None else t))
            return hex(rgbOf(c).map(map_v))
        def lighter_2(c, t):
            def map_v_2(v):
                return v + (255 - v) * (0.2 if t == None else t)
            return hex(rgbOf(c).map(map_v_2))
        return {"selection": sel, "page": pg, "page_size": page_size_2, "select": select_2, "add_shape": add_shape_2, "add_text": add_text_2, "remove": remove_2, "commit": commit_2, "hsl": hsl_2, "mix": mix_2, "darker": darker_2, "lighter": lighter_2}
    def api_2(api):
        def doc_2():
            return P.doc()
        def select_3(ids):
            def map_x_3(x):
                return x.id if x and x.id else x
            P.select((ids or []).map(map_x_3))
        def add_shape_3(shape, o):
            o = o or {}
            e = PL.T.shape(shape, o.x or 0, o.y or 0, o.w or 200, o.h or 200, "#ff8a1f" if o.fill == undefined else o.fill, o)
            pg().els.push(e)
            P.drawPage()
            return e
        def add_text_3(text, o):
            o = o or {}
            e = PL.T.text(text, o.x or 0, o.y or 0, o.w or 400, o.size or 48, o)
            pg().els.push(e)
            P.drawPage()
            return e
        def update_2(e, props):
            Object.assign(e, props or {})
            P.drawPage()
        def remove_3(els):
            def map_x_4(x):
                return x.id or x
            ids = (els or []).map(map_x_4)
            p = pg()
            def keep_e_3(e):
                return ids.indexOf(e.id) < 0
            p.els = p.els.filter(keep_e_3)
            P.drawPage()
        def commit_3():
            P.drawPage()
            P.commit()
        return {"pally": {"doc": doc_2, "page": pg, "selection": sel, "select": select_3, "addShape": add_shape_3, "addText": add_text_3, "update": update_2, "remove": remove_3, "commit": commit_3}}
    R.init("pally", {"toast": toast_2, "examples": examples_2, "docs": docs_2, "presets": presets_2, "script": script_2, "api": api_2})
    # events for plugins: the design changed, the selection changed
    oc = P.commit
    os = P.select
    @function
    def commit_4():
        r = oc.apply(this, arguments)
        try:
            R.emit("pally", "change", {"page": pg()})
        except Exception as e:
            # plugins never break the app
            pass
        return r
    P.commit = commit_4
    @function
    def select_4():
        r = os.apply(this, arguments)
        try:
            R.emit("pally", "select", {"selection": sel()})
        except Exception as e:
            # none
            pass
        return r
    P.select = select_4
    def menu(a):
        cmds = R.commands("pally")
        def map_c(c, i):
            return "<button class=\"pro-go\" data-i=\"" + i + "\" title=\"" + (c.plugin or "").replace(regex(r'"', "g"), "") + "\">" + c.label.replace(regex(r"<", "g"), "&lt;") + "</button>"
        def open_fn_p(p):
            def each_b(b):
                def onclick_2():
                    X.closePop and X.closePop()
                    R.runCommand("pally", cmds[+b.dataset.i].id)
                b.onclick = onclick_2
            p.querySelectorAll("#plc [data-i]").forEach(each_b)
            def onclick_3():
                X.closePop and X.closePop()
                R.openManager("pally")
            p.querySelector("#plm").onclick = onclick_3
        X.open(a, "<h5>Plugins</h5>" + ("<div class=\"pro-col\" id=\"plc\">" + cmds.map(map_c).join("") + "</div>" if cmds.length else "<p class=\"pro-none\" style=\"margin-top:0\">No plugin commands yet!</p>") + "<div class=\"pro-row\"><button class=\"pro-go\" id=\"plm\">Manage plugins…</button></div>", open_fn_p)
    X.btn("auto", "Plugins", menu)
    def open_2():
        R.openManager("pally")
    window.PallyPlugins = {"open": open_2}
fn_9xpl()
