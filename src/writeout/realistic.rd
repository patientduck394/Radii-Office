# radix: js wrap
# Writeout, realistic mode (Unlicense / CC0). Your document lies on a blotter on an office desk. The drawer holds YOUR utensils from the Utensils tab (the same
# pens with the same Keydown styles) plus an eraser: click one to pick it up, then drag across the text. The Supply Room hands out more pens and things for the
# desk (plants, a phone that rings, a fan, a globe, a calculator, a rubber stamp...), and you can put them back.
js("'use strict'")
doc = document
KEY = "wo-realistic"
POSK = "wo-real-pos"
NOTEK = "wo-real-notes"
EXTRA = "wo-real-extra"
def _cbm1ja_1(k, d):
    try:
        const v = localStorage.getItem(k)
        return d if (v == None) else JSON.parse(v)
    except Exception as e:
        return d
def _cbm1ja_2(k, v):
    try:
        localStorage.setItem(k, JSON.stringify(v))
    except Exception as e:
        # no storage
        pass
store = {"get": _cbm1ja_1, "set": _cbm1ja_2}
canvas = None
world = None
scroller = None
side = None
layer = None
drawer = None
tray = None
hint = None
on = False
equipped = None
drag = None
use = None
undo = []
ours = False
tickT = 0
pos = store.get(POSK, {})
extra = store.get(EXTRA, {"staple": False, "night": False})
eraserSvg = "<svg width=\"64\" height=\"32\" viewBox=\"0 0 64 32\"><rect x=\"0\" y=\"4\" width=\"64\" height=\"24\" rx=\"5\" fill=\"#f4a3b4\"/><rect x=\"26\" y=\"4\" width=\"38\" height=\"24\" rx=\"5\" fill=\"#3b6fd1\"/><rect x=\"26\" y=\"4\" width=\"8\" height=\"24\" fill=\"#2a56ac\"/><rect x=\"40\" y=\"10\" width=\"18\" height=\"3\" rx=\"1.5\" fill=\"rgba(255,255,255,.7)\"/></svg>"
padSvg = "<svg width=\"58\" height=\"58\" viewBox=\"0 0 58 58\"><rect x=\"3\" y=\"5\" width=\"52\" height=\"50\" fill=\"#e0c94a\"/><rect x=\"1\" y=\"2\" width=\"52\" height=\"50\" fill=\"#ffe66d\" stroke=\"rgba(0,0,0,.2)\"/><rect x=\"1\" y=\"2\" width=\"52\" height=\"9\" fill=\"rgba(0,0,0,.07)\"/><path d=\"M10 24h34M10 32h26M10 40h30\" stroke=\"rgba(120,90,0,.35)\" stroke-width=\"2\"/></svg>"
staplerSvg = "<svg width=\"96\" height=\"44\" viewBox=\"0 0 96 44\"><path d=\"M4 28h88v10c0 3-2 5-5 5H9c-3 0-5-2-5-5z\" fill=\"#2c3139\"/><path d=\"M8 28V14c0-5 4-9 9-9h66c6 0 10 4 10 9v5L8 28z\" fill=\"#c33a35\"/><path d=\"M16 9h66\" stroke=\"rgba(255,255,255,.45)\" stroke-width=\"3\" stroke-linecap=\"round\"/><rect x=\"6\" y=\"38\" width=\"12\" height=\"4\" fill=\"#111\"/></svg>"
mugSvg = "<svg width=\"64\" height=\"60\" viewBox=\"0 0 64 60\"><path d=\"M46 18c14-2 14 22 0 22\" fill=\"none\" stroke=\"#e8e2d6\" stroke-width=\"7\" stroke-linecap=\"round\"/><path d=\"M6 12h42v32c0 8-6 13-14 13H20C12 57 6 52 6 44z\" fill=\"#f4efe4\" stroke=\"rgba(0,0,0,.2)\"/><ellipse cx=\"27\" cy=\"13\" rx=\"21\" ry=\"5\" fill=\"#5a3416\"/><path d=\"M12 22v26\" stroke=\"rgba(255,255,255,.7)\" stroke-width=\"4\" stroke-linecap=\"round\"/></svg>"
ITEMS = [{"id": "eraser", "name": "Eraser", "kind": "erase", "sel": "rgba(255,120,150,.3)", "svg": eraserSvg, "h": 32}, {"id": "pad", "name": "Sticky notes", "kind": "pad", "svg": padSvg, "h": 58, "still": True}, {"id": "stapler", "name": "Stapler", "kind": "stapler", "svg": staplerSvg, "h": 44, "still": True}, {"id": "mug", "name": "Coffee mug", "kind": "mug", "svg": mugSvg, "h": 60, "still": True}]
U = lambda: window.WriteoutUtensils
PENW = 92
# a utensil drawing is upright, tip at (50%, 94%); in the drawer it lies on its side
def syncPens():
    if not U():
        return
    U().ready()
    list = U().list()
    want = new Set(list.map(lambda h: "pen-" + h.id))
    cfor let i = ITEMS.length - 1; i >= 0; i -= 1:
        if (ITEMS[i].kind == "pen") and (not want.has(ITEMS[i].id)):
            if equipped == ITEMS[i]:
                putDown()
            ITEMS[i].node and ITEMS[i].node.remove()
            del byId[ITEMS[i].id]
            ITEMS.splice(i, 1)
    @arrow
    def _cbm1ja_3(h, k):
        id = "pen-" + h.id
        key = (h.tool + h.tint) + h.name
        it = byId[id]
        if not it:
            it = {"id": id, "kind": "pen", "pen": h.id}
            ITEMS.splice(k, 0, it)
            byId[id] = it
        if it.key != key:
            it.key = key
            it.name = h.name
            it.sel = ("color-mix(in srgb, " + h.tint) + " 45%, transparent)"
            it.svg = U().art(h.tool, h.tint, PENW)
            it.h = PENW
            if it.node:
                it.node.remove()
                it.node = None
    list.forEach(_cbm1ja_3)
def layoutDrawer():
    syncPens()
    n = 0
    @arrow
    def _cbm1ja_4(it):
        if not it.node:
            const node = el("div", "wr-item wr-kind-" + it.kind, ("<div class=\"rot\">" + it.svg) + "</div><i></i>", None)
            node.dataset.id = it.id
            node.title = it.name
            node.querySelector("i").textContent = it.name
            it.node = node
            node.addEventListener("pointerdown", lambda e: down(e, it))
        it.home = {"x": 26 + ((n % 7) * 106), "y": 16 + (Math.floor(n / 7) * 104)}
        n += 1
        if (it != equipped) and (not (drag and (drag.it == it))):
            place(it)
    ITEMS.forEach(_cbm1ja_4)
    tray.style.setProperty("--rows", Math.ceil(n / 7))
byId = Object.fromEntries(ITEMS.map(lambda i: [i.id, i]))
@arrow
def _cbm1ja_5(tag, cls, html, parent):
    e = doc.createElement(tag)
    if cls:
        e.className = cls
    if html != None:
        e.innerHTML = html
    if parent:
        parent.append(e)
    return e
el = _cbm1ja_5
@arrow
def _cbm1ja_6(t, ms):
    if not hint:
        return
    hint.textContent = t
    hint.classList.add("on")
    clearTimeout(hint._t)
    hint._t = setTimeout(lambda: hint.classList.remove("on"), ms or 3200)
say = _cbm1ja_6
# ---------- building the desk ----------
def build():
    if layer:
        return
    canvas = doc.getElementById("wysiwyg-canvas")
    if not canvas:
        return
    layer = el("div", None, None, doc.body)
    layer.id = "wo-real-layer"
    hint = el("div", None, "", doc.body)
    hint.id = "wr-hint"
    el("div", None, "", doc.body).id = "wr-night"
    # the desk itself: whatever lies on it lives inside the scrolling page, so it moves with the paper
    scroller = canvas.closest(".canvas-scrollbox") or canvas.parentElement
    world = el("div", None, "", scroller)
    world.id = "wr-world"
    side = el("div", None, "<button type=\"button\" class=\"wr-tab\" title=\"Open or close the side drawer\">SIDE DRAWER</button><div class=\"wr-side-body\"><p>Drag things in here. They stay put while you scroll!</p></div>", layer)
    side.id = "wr-side"
    side.classList.toggle("open", not (not extra.side))
    side.querySelector(".wr-tab").addEventListener("click", lambda: openSide(not side.classList.contains("open")))
    drawer = el("div", None, "<div class=\"tray\"></div><div class=\"front\" title=\"Open or close the drawer\"><span class=\"label\">MY UTENSILS</span><span class=\"handle\"></span><button type=\"button\" class=\"wr-supply-btn\">Supply Room</button></div>", layer)
    drawer.id = "wr-drawer"
    tray = drawer.querySelector(".tray")
    @arrow
    def _cbm1ja_7(e):
        e.stopPropagation()
        supplyRoom()
    drawer.querySelector(".wr-supply-btn").addEventListener("click", _cbm1ja_7)
    @arrow
    def _cbm1ja_8():
        layoutDrawer()
        drawer.classList.toggle("open")
        if drawer.classList.contains("open"):
            say("Drag a tool out onto the desk, or click it to pick it up and drag across the text")
    drawer.querySelector(".front").addEventListener("click", _cbm1ja_8)
    layoutDrawer()
    # furniture
    @arrow
    def _cbm1ja_9(id, html, act):
        n = el("div", "wr-item wr-thing", html, world)
        n.id = id
        n.style.cursor = "pointer" if act else "grab"
        it = {"id": id, "kind": "thing", "node": n, "act": act}
        things.push(it)
        n.addEventListener("pointerdown", lambda e: down(e, it))
        return n
    mk = _cbm1ja_9
    @arrow
    def _cbm1ja_10():
        extra.night = not extra.night
        store.set(EXTRA, extra)
        applyNight()
        say("Lamp on: it is night in the office" if extra.night else "Lamp off")
    mk("wr-lamp", "<svg width=\"92\" height=\"150\" viewBox=\"0 0 92 150\"><ellipse cx=\"46\" cy=\"140\" rx=\"30\" ry=\"7\" fill=\"#2a2d33\"/><rect x=\"40\" y=\"108\" width=\"12\" height=\"32\" fill=\"#3a3f47\"/><path d=\"M46 110 24 52\" stroke=\"#4a5059\" stroke-width=\"7\" stroke-linecap=\"round\"/><path d=\"M24 52 60 22\" stroke=\"#4a5059\" stroke-width=\"7\" stroke-linecap=\"round\"/><path d=\"M46 8l40 26-26 24z\" fill=\"#1f8a6d\"/><path d=\"M46 8l12 8-4 34-26-16z\" fill=\"#2fb28c\"/><ellipse cx=\"70\" cy=\"46\" rx=\"9\" ry=\"5\" fill=\"#ffe9a8\"/></svg>", _cbm1ja_10)
    mk("wr-clock", ("<svg width=\"84\" height=\"84\" viewBox=\"0 0 84 84\"><circle cx=\"42\" cy=\"42\" r=\"38\" fill=\"#f7f3e8\" stroke=\"#3a2a1a\" stroke-width=\"5\"/><g stroke=\"#444\" stroke-width=\"2.5\" stroke-linecap=\"round\">" + Array.from({"length": 12}, lambda _, i: ((("<line x1=\"42\" y1=\"9\" x2=\"42\" y2=\"" + (13 if (i % 3) else 16)) + "\" transform=\"rotate(") + (i * 30)) + " 42 42)\"/>").join("")) + "</g><line id=\"wr-hh\" x1=\"42\" y1=\"42\" x2=\"42\" y2=\"24\" stroke=\"#222\" stroke-width=\"4\" stroke-linecap=\"round\"/><line id=\"wr-mh\" x1=\"42\" y1=\"42\" x2=\"42\" y2=\"14\" stroke=\"#222\" stroke-width=\"3\" stroke-linecap=\"round\"/><line id=\"wr-sh\" x1=\"42\" y1=\"48\" x2=\"42\" y2=\"12\" stroke=\"#d33\" stroke-width=\"1.5\"/><circle cx=\"42\" cy=\"42\" r=\"3\" fill=\"#d33\"/></svg>")
    mk("wr-plant", "<svg width=\"90\" height=\"130\" viewBox=\"0 0 90 130\"><g class=\"leaves\"><path d=\"M45 80C20 70 14 44 22 22c20 8 28 30 23 58z\" fill=\"#3f9d52\"/><path d=\"M45 80C70 66 78 42 68 18c-20 10-27 34-23 62z\" fill=\"#4db862\"/><path d=\"M45 82C40 56 46 30 58 8c8 24 2 52-13 74z\" fill=\"#2f8444\"/></g><path d=\"M20 84h50l-6 40c-1 4-4 6-8 6H34c-4 0-7-2-8-6z\" fill=\"#c9683a\"/><rect x=\"16\" y=\"78\" width=\"58\" height=\"10\" rx=\"3\" fill=\"#dd7a48\"/></svg>")
    d = new Date()
    mk("wr-cal", ((("<svg width=\"76\" height=\"88\" viewBox=\"0 0 76 88\"><rect x=\"2\" y=\"8\" width=\"72\" height=\"78\" rx=\"5\" fill=\"#fffaf0\" stroke=\"#d6cdb8\"/><rect x=\"2\" y=\"8\" width=\"72\" height=\"22\" rx=\"5\" fill=\"#d9483b\"/><rect x=\"2\" y=\"24\" width=\"72\" height=\"6\" fill=\"#d9483b\"/><text x=\"38\" y=\"25\" text-anchor=\"middle\" font-size=\"13\" font-weight=\"700\" fill=\"#fff\" font-family=\"system-ui\">" + d.toLocaleString("en", {"month": "short"}).toUpperCase()) + "</text><text x=\"38\" y=\"66\" text-anchor=\"middle\" font-size=\"32\" font-weight=\"800\" fill=\"#333\" font-family=\"system-ui\">") + d.getDate()) + "</text><circle cx=\"20\" cy=\"8\" r=\"4\" fill=\"#555\"/><circle cx=\"56\" cy=\"8\" r=\"4\" fill=\"#555\"/></svg>")
    # more of an office: things on the wall and on the desk. All of them can be dragged around, even into the side drawer
    F = lambda w, h, body: ((((((((("<svg width=\"" + w) + "\" height=\"") + h) + "\" viewBox=\"0 0 ") + w) + " ") + h) + "\">") + body) + "</svg>"
    mk("wr-board", F(210, 128, "<rect x=\"2\" y=\"2\" width=\"206\" height=\"112\" rx=\"4\" fill=\"#c4c9d1\"/><rect x=\"7\" y=\"7\" width=\"196\" height=\"102\" fill=\"#fbfcfd\"/><text x=\"16\" y=\"27\" font-size=\"15\" font-weight=\"700\" font-family=\"Marker Felt,Comic Sans MS,cursive\" fill=\"#2b5fd9\">THIS WEEK</text><path d=\"M16 33c30-3 62 2 96-1\" stroke=\"#2b5fd9\" stroke-width=\"2\" fill=\"none\" stroke-linecap=\"round\"/><g font-size=\"11\" font-family=\"Marker Felt,Comic Sans MS,cursive\" fill=\"#33363d\"><rect x=\"16\" y=\"43\" width=\"9\" height=\"9\" fill=\"none\" stroke=\"#d9483b\" stroke-width=\"1.6\"/><path d=\"M17 47l3 3 6-8\" stroke=\"#2f9e5a\" stroke-width=\"2\" fill=\"none\"/><text x=\"31\" y=\"51\">Budget memo</text><rect x=\"16\" y=\"60\" width=\"9\" height=\"9\" fill=\"none\" stroke=\"#d9483b\" stroke-width=\"1.6\"/><path d=\"M17 64l3 3 6-8\" stroke=\"#2f9e5a\" stroke-width=\"2\" fill=\"none\"/><text x=\"31\" y=\"68\">Call the client</text><rect x=\"16\" y=\"77\" width=\"9\" height=\"9\" fill=\"none\" stroke=\"#d9483b\" stroke-width=\"1.6\"/><text x=\"31\" y=\"85\">Print the report</text><rect x=\"16\" y=\"94\" width=\"9\" height=\"9\" fill=\"none\" stroke=\"#d9483b\" stroke-width=\"1.6\"/><text x=\"31\" y=\"102\">Team lunch</text></g><g fill=\"#2f9e5a\"><rect x=\"134\" y=\"82\" width=\"12\" height=\"22\"/><rect x=\"150\" y=\"68\" width=\"12\" height=\"36\" fill=\"#3b6fd1\"/><rect x=\"166\" y=\"54\" width=\"12\" height=\"50\" fill=\"#e0a52d\"/><rect x=\"182\" y=\"44\" width=\"12\" height=\"60\" fill=\"#d9483b\"/></g><path d=\"M130 104h68\" stroke=\"#33363d\" stroke-width=\"1.5\"/><rect x=\"38\" y=\"114\" width=\"134\" height=\"11\" rx=\"2\" fill=\"#a8afb9\"/><rect x=\"48\" y=\"115\" width=\"22\" height=\"5\" rx=\"2\" fill=\"#2b5fd9\"/><rect x=\"76\" y=\"115\" width=\"22\" height=\"5\" rx=\"2\" fill=\"#d9483b\"/><rect x=\"104\" y=\"115\" width=\"22\" height=\"5\" rx=\"2\" fill=\"#2f9e5a\"/>"), lambda: say("The plan for the week. Two things done, two to go"))
    mk("wr-cert", F(66, 82, "<rect x=\"2\" y=\"2\" width=\"62\" height=\"78\" rx=\"3\" fill=\"#7b4a22\"/><rect x=\"6\" y=\"6\" width=\"54\" height=\"70\" fill=\"#f6efd8\"/><rect x=\"9\" y=\"9\" width=\"48\" height=\"64\" fill=\"none\" stroke=\"#c5a24d\" stroke-width=\"1.5\"/><text x=\"33\" y=\"25\" text-anchor=\"middle\" font-size=\"7\" font-weight=\"700\" font-family=\"Georgia,serif\" fill=\"#4a3a1a\">CERTIFICATE</text><g stroke=\"#8a7650\" stroke-width=\"1.6\" stroke-linecap=\"round\"><path d=\"M16 34h34M18 41h30M16 48h34\"/></g><circle cx=\"33\" cy=\"62\" r=\"7\" fill=\"#d9a93a\"/><circle cx=\"33\" cy=\"62\" r=\"4\" fill=\"none\" stroke=\"#fff4c4\" stroke-width=\"1.2\"/><path d=\"M29 67l-2 8 6-3 6 3-2-8\" fill=\"#b4432f\"/>"), lambda: say("Employee of the Month, again"))
    mk("wr-poster", F(68, 94, "<rect x=\"2\" y=\"2\" width=\"64\" height=\"90\" fill=\"#1f3a5f\" stroke=\"#e9edf2\" stroke-width=\"2\"/><circle cx=\"46\" cy=\"24\" r=\"8\" fill=\"#ffd54a\"/><path d=\"M4 64 26 32l14 18 10-12 16 26z\" fill=\"#e9edf2\"/><path d=\"M4 64l22-32 8 11-10 4z\" fill=\"#b8c4d4\"/><rect x=\"4\" y=\"64\" width=\"60\" height=\"26\" fill=\"#10243f\"/><text x=\"34\" y=\"78\" text-anchor=\"middle\" font-size=\"7.5\" font-weight=\"800\" font-family=\"system-ui,sans-serif\" fill=\"#fff\">TEAMWORK</text><text x=\"34\" y=\"86\" text-anchor=\"middle\" font-size=\"4.5\" font-family=\"system-ui,sans-serif\" fill=\"#b8c4d4\">reach the top together</text>"), lambda: say("Teamwork makes the dream work"))
    def _cbm1ja_11():
        n = doc.getElementById("wr-monitor")
        n.classList.toggle("wr-off")
        say("Monitor off" if n.classList.contains("wr-off") else "The screensaver is back")
    mk("wr-monitor", F(180, 156, "<ellipse cx=\"90\" cy=\"148\" rx=\"40\" ry=\"6\" fill=\"#2a2e36\"/><path d=\"M76 122h28l4 24H72z\" fill=\"#3a3f48\"/><rect x=\"2\" y=\"2\" width=\"176\" height=\"122\" rx=\"9\" fill=\"#1d2129\"/><rect x=\"9\" y=\"9\" width=\"162\" height=\"102\" rx=\"3\" fill=\"#0b2a3d\" class=\"scr\"/><g class=\"wr-saver\"><g class=\"wr-bx\"><g class=\"wr-by\"><rect x=\"9\" y=\"9\" width=\"48\" height=\"22\" rx=\"4\" fill=\"#38bdf8\"/><text x=\"33\" y=\"25\" text-anchor=\"middle\" font-size=\"12\" font-weight=\"800\" font-family=\"system-ui,sans-serif\" fill=\"#06283d\">RADII</text></g></g></g><circle cx=\"90\" cy=\"118\" r=\"2.2\" fill=\"#38d46a\"/><rect x=\"2\" y=\"2\" width=\"176\" height=\"122\" rx=\"9\" fill=\"none\" stroke=\"rgba(255,255,255,.12)\"/>"), _cbm1ja_11)
    mk("wr-pens", F(46, 70, "<path d=\"M14 6l4 40M22 2l1 44M31 8l-3 38\" stroke-width=\"3.4\" stroke-linecap=\"round\" fill=\"none\" stroke=\"#2b5fd9\"/><path d=\"M22 2l1 44\" stroke=\"#d9483b\" stroke-width=\"3.4\" stroke-linecap=\"round\"/><path d=\"M31 8l-3 38\" stroke=\"#f0c53a\" stroke-width=\"4\" stroke-linecap=\"round\"/><rect x=\"34\" y=\"4\" width=\"4\" height=\"44\" rx=\"1\" fill=\"#e8d9a6\" stroke=\"#b69a4a\" transform=\"rotate(8 36 26)\"/><path d=\"M5 42h36l-3 22c-.5 4-3 5-6 5H14c-3 0-5.500-1-6-5z\" fill=\"#2f6f6a\"/><path d=\"M5 42h36\" stroke=\"#1f4f4b\" stroke-width=\"3\"/><path d=\"M12 48v14\" stroke=\"rgba(255,255,255,.35)\" stroke-width=\"3\" stroke-linecap=\"round\"/>"), lambda: say("Plenty of pens, and none of them work"))
    mk("wr-inbox", F(116, 92, "<path d=\"M8 66h100l-6 22H14z\" fill=\"#59616d\"/><path d=\"M8 66h100\" stroke=\"#3b414b\" stroke-width=\"3\"/><g fill=\"#fffdf4\" stroke=\"#cfc8b4\"><path d=\"M16 58h84l4 8H12z\"/><path d=\"M18 52h80l4 8H14z\"/></g><text x=\"58\" y=\"82\" text-anchor=\"middle\" font-size=\"9\" font-weight=\"800\" font-family=\"system-ui,sans-serif\" fill=\"#e9edf2\">OUT</text><path d=\"M8 32h100l-6 22H14z\" fill=\"#59616d\"/><path d=\"M8 32h100\" stroke=\"#3b414b\" stroke-width=\"3\"/><g fill=\"#fffdf4\" stroke=\"#cfc8b4\"><path d=\"M18 18h80l4 8H14z\"/><path d=\"M16 24h84l4 8H12z\"/><path d=\"M20 12h76l4 7H16z\"/></g><rect x=\"56\" y=\"3\" width=\"24\" height=\"9\" fill=\"#f4c542\" transform=\"rotate(-8 68 8)\"/><text x=\"58\" y=\"48\" text-anchor=\"middle\" font-size=\"9\" font-weight=\"800\" font-family=\"system-ui,sans-serif\" fill=\"#e9edf2\">IN</text>"), lambda: say("Three new memos in the in tray. Nobody read them"))
    mk("wr-cards", F(64, 44, "<g fill=\"#fff\" stroke=\"#cfd4db\"><rect x=\"14\" y=\"4\" width=\"36\" height=\"24\" rx=\"1.500\" transform=\"rotate(-8 32 16)\"/><rect x=\"14\" y=\"6\" width=\"36\" height=\"24\" rx=\"1.500\" transform=\"rotate(5 32 18)\"/></g><path d=\"M8 18h48l-3 24H11z\" fill=\"#2b2f36\"/><path d=\"M8 18h48\" stroke=\"#161a20\" stroke-width=\"3\"/><path d=\"M20 28h24\" stroke=\"#d9b45a\" stroke-width=\"2\" stroke-linecap=\"round\"/>"), lambda: say("Business cards. Take one!"))
    mk("wr-binders", F(96, 78, "<rect x=\"4\" y=\"52\" width=\"88\" height=\"22\" rx=\"2\" fill=\"#2b5fd9\"/><rect x=\"10\" y=\"58\" width=\"34\" height=\"9\" fill=\"#f4f1e6\"/><rect x=\"8\" y=\"28\" width=\"80\" height=\"22\" rx=\"2\" fill=\"#d9483b\"/><rect x=\"14\" y=\"34\" width=\"34\" height=\"9\" fill=\"#f4f1e6\"/><rect x=\"6\" y=\"4\" width=\"84\" height=\"22\" rx=\"2\" fill=\"#2f9e5a\"/><rect x=\"12\" y=\"10\" width=\"34\" height=\"9\" fill=\"#f4f1e6\"/><g stroke=\"#8a8f98\" stroke-width=\"2\"><path d=\"M80 52v22M78 28v22M80 4v22\"/></g>"), lambda: say("Q3, Q4, and the one nobody opens"))
    # pointer work for tools and notes
    doc.addEventListener("pointermove", move, True)
    doc.addEventListener("pointerup", up, True)
    canvas.addEventListener("pointerdown", useDown, True)
    doc.addEventListener("keydown", keys, True)
    @arrow
    def _cbm1ja_12(e):
        if equipped:
            e.preventDefault()
            putDown()
    doc.addEventListener("contextmenu", _cbm1ja_12, True)
    @arrow
    def _cbm1ja_13():
        if not ours:
            undo.length = 0
    canvas.addEventListener("input", _cbm1ja_13)
    addEventListener("resize", tick)
    scroller.addEventListener("scroll", lampLight, {"passive": True})
    if window.ResizeObserver:
        @arrow
        def _cbm1ja_14():
            if on:
                tick()
        new ResizeObserver(_cbm1ja_14).observe(doc.getElementById("wo-zoomer") or canvas)
    tick()
    # saved sticky notes, and whatever was taken from the Supply Room
    store.get(NOTEK, []).forEach(makeNote)
    @arrow
    def _cbm1ja_15(m):
        if m.a:
            mark(m.c, m.a, m.t)
    store.get(MARKS, []).forEach(_cbm1ja_15)
    drawSupplies()
# Things on the desk are remembered by where they lie next to the paper (from its middle and its top), so they stay with it when you scroll, zoom or resize.
# Things in the side drawer are remembered by their spot in the drawer.
things = []
def paper():
    sheet = doc.querySelector("#wo-sheets .wo-sheet") or canvas
    r = sheet.getBoundingClientRect()
    return {"x": r.left + (r.width / 2), "y": r.top, "w": r.width, "h": r.height, "z": (r.width / sheet.offsetWidth) if sheet.offsetWidth else 1}
@arrow
def _cbm1ja_16(x, y):
    p = paper()
    return {"at": "desk", "dx": Math.round((x - p.x) / p.z), "dy": Math.round((y - p.y) / p.z)}
spot = _cbm1ja_16
def pin(n, a):
    p = paper()
    o = world.getBoundingClientRect()
    n._a = a
    if n.parentNode != world:
        world.append(n)
    n.style.position = "absolute"
    n.style.left = Math.round((p.x + (a.dx * p.z)) - o.left) + "px"
    n.style.top = Math.round((p.y + (a.dy * p.z)) - o.top) + "px"
sideBody = lambda: side.querySelector(".wr-side-body")
def stow(n, a):
    if n.parentNode != sideBody():
        sideBody().append(n)
    n.style.position = "absolute"
    n.style.left = a.x + "px"
    n.style.top = a.y + "px"
# puts a thing where it was saved; older saves only had a screen position
def settle(n, id, fallback):
    a = pos[id]
    if a and (not a.at):
        a = pos[id] = spot(a.x, a.y)
    if a and (a.at == "side"):
        stow(n, a)
    else:
        pin(n, a or fallback)
MARKS = "wo-real-marks"
saveMarks = lambda: store.set(MARKS, Array.from(world.querySelectorAll(".wr-stain,.wr-stamp,.wr-tape")).map(lambda n: {"c": n.className, "a": n._a, "t": n.style.transform}))
def mark(cls, a, turn):
    n = el("div", cls, "APPROVED" if (cls == "wr-stamp") else "", world)
    pin(n, a)
    if turn:
        n.style.transform = turn
    if cls != "wr-stain":
        n.title = "Click to peel it off"
        @arrow
        def _cbm1ja_17():
            n.remove()
            saveMarks()
        n.onclick = _cbm1ja_17
    return n
def openSide(v):
    side.classList.toggle("open", v)
    extra.side = v
    store.set(EXTRA, extra)
@arrow
def _cbm1ja_18(x, y):
    if not side.classList.contains("open"):
        return False
    r = sideBody().getBoundingClientRect()
    return ((x >= (r.left - 6)) and (y >= (r.top - 20))) and (y <= (r.bottom + 20))
overSide = _cbm1ja_18
# lets go of something: into the side drawer, or down on the desk
def drop(it, x, y):
    n = it.node
    left = parseFloat(n.style.left)
    top = parseFloat(n.style.top)
    n.classList.remove("held")
    if overSide(x, y):
        const body = sideBody()
        const b = body.getBoundingClientRect()
        pos[it.id] = {"at": "side", "x": Math.round(Math.max(4, Math.min(left - b.left, (b.width - n.offsetWidth) - 4))), "y": Math.round(Math.max(4, (top - b.top) + body.scrollTop))}
        stow(n, pos[it.id])
    else:
        pos[it.id] = spot(left, top)
        pin(n, pos[it.id])
    store.set(POSK, pos)
def place(it):
    n = it.node
    if pos[it.id] and (not it.stash):
        n.style.cssText = ""
        settle(n, it.id)
        n.classList.remove("held")
        it.onDesk = True
    else:
        tray.append(n)
        n.style.cssText = ((("position:absolute;left:" + it.home.x) + "px;top:") + (it.home.y + 24)) + "px"
        it.onDesk = False
# ---------- dragging things around ----------
def down(e, it):
    if ((not on) or equipped) or e.button:
        return
    e.preventDefault()
    n = it.node
    r = n.getBoundingClientRect()
    n.setPointerCapture and n.setPointerCapture(e.pointerId)
    drag = {"it": it, "sx": e.clientX, "sy": e.clientY, "ox": e.clientX - r.left, "oy": e.clientY - r.top, "moved": False}
def move(e):
    if equipped:
        followHand(e)
        if use:
            extend(e)
        return
    if not drag:
        return
    d = drag
    n = d.it.node
    if (not d.moved) and (Math.hypot(e.clientX - d.sx, e.clientY - d.sy) > 5):
        d.moved = True
        const r = n.getBoundingClientRect()
        layer.append(n)
        n.style.position = "fixed"
        n.style.left = r.left + "px"
        n.style.top = r.top + "px"
        n.classList.add("held")
    if d.moved:
        n.style.left = (e.clientX - d.ox) + "px"
        n.style.top = (e.clientY - d.oy) + "px"
        if e.clientX > (innerWidth - 56):
            openSide(True)
def up(e):
    if equipped:
        if use:
            finishUse(e)
        return
    if not drag:
        return
    d = drag
    it = d.it
    n = it.node
    drag = None
    n.classList.remove("held")
    if not d.moved:
        clicked(it, e)
        return
    dr = drawer.getBoundingClientRect()
    tool = ((((it.kind == "pen") or (it.kind == "erase")) or (it.kind == "pad")) or (it.kind == "stapler")) or (it.kind == "mug")
    if (((tool and (not overSide(e.clientX, e.clientY))) and (e.clientY > (dr.top + 50))) and (e.clientX > dr.left)) and (e.clientX < dr.right):
        del pos[it.id]
        store.set(POSK, pos)
        place(it)
        return
    onPaper = overCanvas(e) and (not overSide(e.clientX, e.clientY))
    drop(it, e.clientX, e.clientY)
    if (it.kind == "mug") and onPaper:
        stain(e.clientX, e.clientY)
@arrow
def _cbm1ja_19(e):
    r = canvas.getBoundingClientRect()
    return (((e.clientX >= r.left) and (e.clientX <= r.right)) and (e.clientY >= r.top)) and (e.clientY <= r.bottom)
overCanvas = _cbm1ja_19
def clicked(it, e):
    if it.kind == "desk":
        return useSupply(it, e)
    if it.kind == "note":
        return
    if it.kind == "thing":
        if it.act:
            it.act()
        return
    if it.kind == "pad":
        makeNote({"id": "n" + Date.now(), "x": Math.max(20, Math.min(e.clientX + 40, innerWidth - 170)), "y": Math.max(80, e.clientY - 200), "text": "", "r": Math.round((Math.random() * 8) - 4)}, True)
        store.set(NOTEK, notes())
        return
    if it.kind == "stapler":
        extra.staple = not extra.staple
        store.set(EXTRA, extra)
        say("Ka-chunk! Your pages are stapled" if extra.staple else "Staple removed")
        tick()
        return
    if (it.kind == "mug") and ((Date.now() - (it.last or 0)) < 450):
        world.querySelectorAll(".wr-stain").forEach(lambda n: n.remove())
        saveMarks()
        say("Wiped clean!")
        return
    if it.kind == "mug":
        it.last = Date.now()
        it.node.classList.remove("steam")
        js(r"""void it.node.offsetWidth;""")
        it.node.classList.add("steam")
        say("Ahh, coffee! Drag the mug onto the paper to leave a ring")
        return
    equip(it, e)
# ---------- holding a tool ----------
def equip(it, e):
    if U() and U().on():
        U().toggle()
    equipped = it
    layer.append(it.node)
    it.node.classList.add("equipped")
    it.node.style.position = "fixed"
    doc.body.classList.add("wo-tool")
    doc.body.style.setProperty("--wo-sel", it.sel or "rgba(255,230,0,.5)")
    followHand(e)
    say("Drag across styled words, or click one, to erase the style. Esc puts the eraser down" if (it.kind == "erase") else (("Drag across words to mark them with " + it.name) + ". Esc puts it down"))
def followHand(e):
    it = equipped
    pen = it.kind == "pen"
    it.node.style.left = (e.clientX - ((PENW / 2) if pen else 3)) + "px"
    it.node.style.top = (e.clientY - ((PENW * .94) if pen else (it.h / 2))) + "px"
def putDown():
    if not equipped:
        return
    it = equipped
    equipped = None
    use = None
    it.node.classList.remove("equipped")
    doc.body.classList.remove("wo-tool")
    place(it)
def keys(e):
    if not on:
        return
    if (e.key == "Escape") and equipped:
        e.preventDefault()
        e.stopPropagation()
        putDown()
        return
    if ((((e.metaKey or e.ctrlKey) and (not e.shiftKey)) and (e.key.toLowerCase() == "z")) and undo.length) and (not (((e.target and (e.target != canvas)) and e.target.closest) and e.target.closest("input,textarea"))):
        e.preventDefault()
        e.stopPropagation()
        canvas.innerHTML = undo.pop()
        fire()
# ---------- using it on the text ----------
def caretAt(x, y):
    n = None
    o = 0
    if doc.caretPositionFromPoint:
        const p = doc.caretPositionFromPoint(x, y)
        if p:
            n = p.offsetNode
            o = p.offset
    elif doc.caretRangeFromPoint:
        const r = doc.caretRangeFromPoint(x, y)
        if r:
            n = r.startContainer
            o = r.startOffset
    return {"n": n, "o": o} if (n and canvas.contains(n)) else None
def useDown(e):
    if ((not on) or (not equipped)) or e.button:
        return
    e.preventDefault()
    e.stopPropagation()
    c = caretAt(e.clientX, e.clientY)
    use = {"a": c, "moved": False, "x": e.clientX, "y": e.clientY}
    s = getSelection()
    if c:
        s.collapse(c.n, c.o)
def extend(e):
    if (not use) or (not use.a):
        return
    c = caretAt(e.clientX, e.clientY)
    if not c:
        return
    use.moved = True
    use.b = c
    getSelection().setBaseAndExtent(use.a.n, use.a.o, c.n, c.o)
def finishUse(e):
    u = use
    use = None
    if (not u) or (not U()):
        return
    it = equipped
    s = getSelection()
    erasing = it.kind == "erase"
    if s.isCollapsed and erasing:
        # a click on one styled word
        const t = doc.elementFromPoint(e.clientX, e.clientY)
        const m = ((t and (t != canvas)) and canvas.contains(t)) and t.closest("[spellcheck=\"false\"], mark")
        if m and canvas.contains(m):
            const r = doc.createRange()
            r.selectNodeContents(m)
            s.removeAllRanges()
            s.addRange(r)
    if s.isCollapsed or (not canvas.contains(s.anchorNode)):
        s.removeAllRanges()
        return
    snapshot()
    before = canvas.innerHTML
    ours = True
    try:
        U().applyWith("eraser" if erasing else it.pen)
    finally:
        ours = False
    s.removeAllRanges()
    if canvas.innerHTML == before:
        undo.pop()
    else:
        fire()
def snapshot():
    undo.push(canvas.innerHTML)
    if undo.length > 30:
        undo.shift()
def fire():
    ours = True
    try:
        canvas.dispatchEvent(new Event("input", {"bubbles": True}))
    finally:
        ours = False
# ---------- the Supply Room: more pens for the drawer, and things for the desk ----------
SKEY = "wo-real-supplies"
S = lambda w, h, body: ((((((((("<svg width=\"" + w) + "\" height=\"") + h) + "\" viewBox=\"0 0 ") + w) + " ") + h) + "\">") + body) + "</svg>"
PEN_SUPPLIES = [["Red lacquer", "gs", "#R.lacquer(text)"], ["Orange marker", "fm", "#O.marker(text)"], ["Cyan glow pen", "gl", "#C.glow(text)"], ["Yellow lasso", "ls", "#Y.lasso(text)"], ["Purple halo", "ha", "#PR.halo(text)"], ["Spotlight", "gf", "#O.spotlight(text)"], ["Pink bubble wand", "mw", "#PK.bubble(text)"], ["Dusk brush", "cb", "#B.dusk(text)"], ["Prism quill", "qu", "#TU.prism(text)"], ["Green accent", "fp", "#G.accent(text)"], ["Blue bingo stamp", "sm", "%bingo.B(text)"], ["Sea sponge", "sg", "%sea.C(text)"]]
DESK_SUPPLIES = [{"id": "cactus", "name": "Cactus", "say": "Careful, it is prickly!", "svg": S(56, 76, "<path d=\"M24 50V14a6 6 0 0 1 12 0v36z\" fill=\"#3f8f4f\"/><path d=\"M24 34h-6a6 6 0 0 1-6-6v-8\" fill=\"none\" stroke=\"#3f8f4f\" stroke-width=\"8\" stroke-linecap=\"round\"/><path d=\"M36 40h4a6 6 0 0 0 6-6v-5\" fill=\"none\" stroke=\"#3f8f4f\" stroke-width=\"8\" stroke-linecap=\"round\"/><path d=\"M12 48h36l-4 24a4 4 0 0 1-4 3H20a4 4 0 0 1-4-3z\" fill=\"#c9683a\"/><rect x=\"10\" y=\"44\" width=\"40\" height=\"8\" rx=\"3\" fill=\"#dd7a48\"/>")}, {"id": "phone", "name": "Desk phone", "ring": True, "say": "Ring ring! It is the front office", "svg": S(104, 68, "<path d=\"M14 26h76l10 34a5 5 0 0 1-5 6H9a5 5 0 0 1-5-6z\" fill=\"#2b2f36\"/><path d=\"M10 14c0-12 84-12 84 0v10c0 4-3 6-7 6h-9c-4 0-6-3-6-7v-4c-12-3-28-3-40 0v4c0 4-2 7-6 7h-9c-4 0-7-2-7-6z\" fill=\"#15181d\"/><g fill=\"#e8e8e8\"><circle cx=\"40\" cy=\"42\" r=\"4\"/><circle cx=\"52\" cy=\"42\" r=\"4\"/><circle cx=\"64\" cy=\"42\" r=\"4\"/><circle cx=\"40\" cy=\"54\" r=\"4\"/><circle cx=\"52\" cy=\"54\" r=\"4\"/><circle cx=\"64\" cy=\"54\" r=\"4\"/></g>")}, {"id": "fan", "name": "Desk fan", "toggle": "spin", "say": "Whirr", "svg": S(84, 100, "<rect x=\"38\" y=\"68\" width=\"8\" height=\"24\" fill=\"#6b7280\"/><ellipse cx=\"42\" cy=\"94\" rx=\"26\" ry=\"6\" fill=\"#4b5563\"/><circle cx=\"42\" cy=\"40\" r=\"36\" fill=\"#e5e7eb\" stroke=\"#6b7280\" stroke-width=\"4\"/><g class=\"blades\" style=\"transform-origin:42px 40px\"><path d=\"M42 40c-4-22 16-30 20-20s-6 16-20 20zM42 40c21 7 18 28 7 28s-12-13-7-28zM42 40c-17 15-33 2-28-8s17-5 28 8z\" fill=\"#60a5fa\"/></g><circle cx=\"42\" cy=\"40\" r=\"6\" fill=\"#374151\"/><g stroke=\"#9ca3af\" fill=\"none\"><circle cx=\"42\" cy=\"40\" r=\"24\"/><path d=\"M6 40h72M42 4v72\"/></g>")}, {"id": "globe", "name": "Globe", "toggle": "turn", "say": "Where to next?", "svg": S(72, 92, "<circle cx=\"36\" cy=\"36\" r=\"28\" fill=\"#3b82f6\"/><g class=\"land\" style=\"transform-origin:36px 36px\"><path d=\"M20 22c8-8 18-6 16 2s-12 6-10 14-12 4-12-4 2-8 6-12zM44 38c8-2 14 2 10 10s-10 10-12 4-4-12 2-14z\" fill=\"#4ade80\"/></g><path d=\"M62 16a34 34 0 0 1-44 52\" fill=\"none\" stroke=\"#b8862f\" stroke-width=\"5\" stroke-linecap=\"round\"/><rect x=\"32\" y=\"68\" width=\"8\" height=\"14\" fill=\"#8b5e34\"/><ellipse cx=\"36\" cy=\"84\" rx=\"22\" ry=\"6\" fill=\"#8b5e34\"/>")}, {"id": "calc", "name": "Calculator", "calc": True, "say": "", "svg": S(58, 78, ("<rect x=\"2\" y=\"2\" width=\"54\" height=\"74\" rx=\"7\" fill=\"#374151\"/><rect x=\"8\" y=\"8\" width=\"42\" height=\"18\" rx=\"3\" fill=\"#b7d8b0\"/><g fill=\"#e5e7eb\">" + [0, 1, 2].map(lambda r: [0, 1, 2, 3].map(lambda c: ((((("<rect x=\"" + (8 + (c * 11))) + "\" y=\"") + (32 + (r * 13))) + "\" width=\"9\" height=\"9\" rx=\"2\"") + (" fill=\"#f59e0b\"" if (c == 3) else "")) + "/>").join("")).join("")) + "</g>")}, {"id": "stamp", "name": "Rubber stamp", "stamp": True, "say": "Stamped APPROVED on your desk copy", "svg": S(56, 70, "<rect x=\"20\" y=\"4\" width=\"16\" height=\"30\" rx=\"8\" fill=\"#8b5e34\"/><rect x=\"12\" y=\"32\" width=\"32\" height=\"14\" rx=\"4\" fill=\"#a87647\"/><rect x=\"4\" y=\"46\" width=\"48\" height=\"14\" rx=\"3\" fill=\"#2b2f36\"/><rect x=\"6\" y=\"60\" width=\"44\" height=\"6\" fill=\"#d9483b\"/>")}, {"id": "tape", "name": "Tape dispenser", "say": "Zzzip! A strip of tape", "svg": S(92, 50, "<path d=\"M6 46h80l-6-22c-2-6-8-6-12-2L56 34H36A22 22 0 0 0 6 46z\" fill=\"#1f2937\"/><circle cx=\"34\" cy=\"24\" r=\"20\" fill=\"rgba(255,240,180,.85)\" stroke=\"#d6b84a\" stroke-width=\"3\"/><circle cx=\"34\" cy=\"24\" r=\"7\" fill=\"#d9483b\"/><path d=\"M74 20l12-4v8z\" fill=\"#cbd5e1\"/>")}, {"id": "tray", "name": "Paper tray", "say": "In, out, and shake it all about", "svg": S(110, 62, "<g fill=\"#fffdf4\" stroke=\"#cfc8b4\"><path d=\"M18 8h70l6 16H24z\"/><path d=\"M12 14h70l6 16H18z\"/></g><path d=\"M4 28h102l-6 14H10z\" fill=\"#9ca3af\"/><path d=\"M10 42h90v14a4 4 0 0 1-4 4H14a4 4 0 0 1-4-4z\" fill=\"#6b7280\"/><rect x=\"38\" y=\"46\" width=\"34\" height=\"9\" rx=\"2\" fill=\"#f5e6c4\"/>")}, {"id": "photo", "name": "Photo frame", "say": "A very good day at the beach", "svg": S(76, 66, "<path d=\"M50 56l12 8H30z\" fill=\"#5c3b20\"/><rect x=\"4\" y=\"2\" width=\"68\" height=\"56\" rx=\"4\" fill=\"#8b5e34\"/><rect x=\"10\" y=\"8\" width=\"56\" height=\"44\" fill=\"#bfe3ff\"/><circle cx=\"52\" cy=\"20\" r=\"7\" fill=\"#ffd54a\"/><path d=\"M10 40c14-8 24 6 36 0s16-2 20-2v14H10z\" fill=\"#3b9fd8\"/><path d=\"M10 46c18-6 36 6 56-2v8H10z\" fill=\"#f2d79b\"/>")}, {"id": "name", "name": "Name plate", "name_": True, "say": "", "svg": S(140, 44, "<path d=\"M10 4h120l8 34H2z\" fill=\"#d9b45a\"/><path d=\"M14 9h112l5 24H9z\" fill=\"#2b2f36\"/><rect y=\"38\" x=\"2\" width=\"136\" height=\"5\" fill=\"#8a6a2a\"/>")}, {"id": "clips", "name": "Paper clip jar", "say": "So many paper clips", "svg": S(48, 62, "<rect x=\"6\" y=\"12\" width=\"36\" height=\"46\" rx=\"8\" fill=\"rgba(190,230,255,.55)\" stroke=\"rgba(80,120,150,.6)\" stroke-width=\"2\"/><rect x=\"8\" y=\"4\" width=\"32\" height=\"10\" rx=\"3\" fill=\"#b8bec6\"/><g fill=\"none\" stroke=\"#6b7280\" stroke-width=\"2\" stroke-linecap=\"round\"><path d=\"M14 44v-12a4 4 0 0 1 8 0v14a6 6 0 0 1-12 0V36M28 52V38a4 4 0 0 1 8 0v12M22 24l10-6\"/></g>")}, {"id": "books", "name": "Books", "say": "Light reading", "svg": S(96, 66, "<rect x=\"6\" y=\"46\" width=\"84\" height=\"16\" rx=\"2\" fill=\"#2f6f4f\"/><rect x=\"12\" y=\"30\" width=\"72\" height=\"16\" rx=\"2\" fill=\"#b4432f\"/><rect x=\"8\" y=\"14\" width=\"78\" height=\"16\" rx=\"2\" fill=\"#2f55a4\"/><g fill=\"#f5e6c4\"><rect x=\"16\" y=\"20\" width=\"40\" height=\"3\"/><rect x=\"22\" y=\"36\" width=\"34\" height=\"3\"/><rect x=\"16\" y=\"52\" width=\"48\" height=\"3\"/></g>")}]
room = None
taken = lambda: store.get(SKEY, [])
def drawSupplies():
    have = taken()
    @arrow
    def _cbm1ja_20(n):
        if not have.includes(n.dataset.id):
            n.remove()
    doc.querySelectorAll(".wr-supply").forEach(_cbm1ja_20)
    @arrow
    def _cbm1ja_21(id, i):
        d = DESK_SUPPLIES.find(lambda x: x.id == id)
        if (not d) or doc.querySelector((".wr-supply[data-id=\"" + id) + "\"]"):
            return
        it = {"id": "sup-" + id, "kind": "desk", "name": d.name, "still": True, "def": d}
        node = el("div", "wr-item wr-supply" + ((" wr-" + d.toggle) if extra["on-" + id] else ""), d.svg + (("<span class=\"wr-plate\" contenteditable=\"true\" spellcheck=\"false\">" + "</span>") if d.name_ else ""), world)
        node.dataset.id = id
        node.title = d.name
        it.node = node
        it.onDesk = True
        sb = scroller.getBoundingClientRect()
        pp = paper()
        right = i % 2
        x = (((pp.x + (pp.w / 2)) + 50) + ((i % 6) * 8)) if right else (((pp.x - (pp.w / 2)) - 140) - ((i % 6) * 8))
        if not pos[it.id]:
            pos[it.id] = spot(Math.max(sb.left + 6, Math.min(x, sb.right - 150)), pp.y + ((300 + (Math.floor(i / 2) * 110)) * pp.z))
        settle(node, it.id)
        @arrow
        def _cbm1ja_22(e):
            if e.target.closest(".wr-plate"):
                return
            down(e, it)
        node.addEventListener("pointerdown", _cbm1ja_22)
        plate = node.querySelector(".wr-plate")
        if plate:
            plate.textContent = store.get("wo-real-name", "Your Name")
            plate.addEventListener("input", lambda: store.set("wo-real-name", plate.textContent.slice(0, 24)))
            @arrow
            def _cbm1ja_23(e):
                if e.key == "Enter":
                    e.preventDefault()
                    plate.blur()
                e.stopPropagation()
            plate.addEventListener("keydown", _cbm1ja_23)
    have.forEach(_cbm1ja_21)
def ringTone():
    try:
        const A = window.AudioContext or window.webkitAudioContext
        const a = new A()
        @arrow
        def _cbm1ja_24(t, i):
            o = a.createOscillator()
            g = a.createGain()
            o.frequency.value = 480 if (i % 2) else 440
            g.gain.value = .05
            o.connect(g)
            g.connect(a.destination)
            o.start(a.currentTime + t)
            o.stop((a.currentTime + t) + .1)
        [0, .12, .24, .5, .62, .74].forEach(_cbm1ja_24)
        setTimeout(lambda: a.close(), 1400)
    except Exception as e:
        # no sound
        pass
def useSupply(it, e):
    d = it.def
    if d.calc:
        return calculator(it)
    if d.toggle:
        extra["on-" + d.id] = not extra["on-" + d.id]
        store.set(EXTRA, extra)
        it.node.classList.toggle("wr-" + d.toggle, extra["on-" + d.id])
    if d.ring:
        it.node.classList.remove("wr-ring")
        js(r"""void it.node.offsetWidth;""")
        it.node.classList.add("wr-ring")
        ringTone()
    if d.stamp:
        const r = canvas.getBoundingClientRect()
        mark("wr-stamp", spot(Math.max(r.left, (r.right - 250) - (Math.random() * 60)), Math.max(90, (r.top + 30) + (Math.random() * 90))))
        saveMarks()
    if d.id == "tape":
        mark("wr-tape", spot(Math.max(20, e.clientX - 140), e.clientY - 60))
        saveMarks()
    if d.say:
        say(d.say)
def calculator(it):
    old = layer.querySelector(".wr-calc")
    if old:
        old.remove()
        return
    box = el("div", "wr-calc", "<output>0</output>", layer)
    out = box.firstChild
    r = it.node.getBoundingClientRect()
    expr = ""
    box.style.left = Math.min(Math.max(10, r.left - 60), innerWidth - 190) + "px"
    box.style.top = Math.max(80, r.top - 250) + "px"
    @arrow
    def _cbm1ja_25(x):
        i = 0
        @arrow
        def _cbm1ja_26():
            m = regex("^-?\\d*\\.?\\d+", "").exec(x.slice(i))
            if not m:
                raise 0
            i += m[0].length
            return +m[0]
        num = _cbm1ja_26
        @arrow
        def _cbm1ja_27():
            let v = num()
            while (x[i] == "*") or (x[i] == "/"):
                js(r"""const o = x[i++], n = num();""")
                declare o, n
                v = (v * n) if (o == "*") else (v / n)
            return v
        term = _cbm1ja_27
        v = term()
        while (x[i] == "+") or (x[i] == "-"):
            js(r"""const o = x[i++], n = term();""")
            declare o, n
            v = (v + n) if (o == "+") else (v - n)
        if i < x.length:
            raise 0
        return v
    run = _cbm1ja_25
    @arrow
    def _cbm1ja_28(k):
        b = el("button", None, "×" if (k == "*") else ("÷" if (k == "/") else k), box)
        b.type = "button"
        @arrow
        def _cbm1ja_29():
            if k == "C":
                expr = ""
            elif k == "=":
                try:
                    expr = String(Math.round(run(expr) * 1e9) / 1e9)
                except Exception as e:
                    expr = ""
                    out.textContent = "Error"
                    return
            else:
                expr += k
            out.textContent = expr or "0"
        b.onclick = _cbm1ja_29
    "789/456*123-0.=+C".split("").forEach(_cbm1ja_28)
def closeSupplies():
    if room:
        room.remove()
        room = None
def supplyRoom():
    closeSupplies()
    if not U():
        return
    U().ready()
    room = el("div", "wr-room", "<div class=\"wr-room-box\" role=\"dialog\" aria-label=\"Supply Room\"><div class=\"wr-sign\">SUPPLY ROOM</div><button type=\"button\" class=\"wr-x\" title=\"Close\">×</button><h4>Pens for your drawer</h4><div class=\"wr-shelf\" data-s=\"pens\"></div><h4>Things for your desk</h4><div class=\"wr-shelf\" data-s=\"desk\"></div></div>", doc.body)
    @arrow
    def _cbm1ja_30(e):
        if e.target == room:
            closeSupplies()
    room.addEventListener("pointerdown", _cbm1ja_30)
    room.querySelector(".wr-x").onclick = closeSupplies
    @arrow
    def _cbm1ja_31(shelf, art, name, has, take, back):
        b = el("button", "wr-card" + (" has" if has else ""), ((("<span class=\"art\">" + art) + "</span><b></b><small>") + ("Put back" if has else "Take")) + "</small>", shelf)
        b.type = "button"
        b.querySelector("b").textContent = name
        @arrow
        def _cbm1ja_32():
            if has:
                back()
            else:
                take()
            supplyRoom()
        b.onclick = _cbm1ja_32
    card = _cbm1ja_31
    pens = room.querySelector("[data-s=\"pens\"]")
    can = new Set(U().syntaxes())
    list = U().list()
    js(r"""PEN_SUPPLIES.filter((p) => can.has(p[2])).forEach(([name, tool, syn]) => {
            const have = list.find((h) => h.name === name);
            const tint = { R: '#ef4444', O: '#f97316', C: '#22d3ee', Y: '#eab308', PR: '#a855f7', PK: '#ec4899', B: '#3b82f6', TU: '#2dd4bf', G: '#22c55e' }[(/[#%](?:\w+\.)?([A-Z]+)/.exec(syn) || [])[1]] || '#f97316';
            card(pens, U().art(tool, have ? have.tint : tint, 56), name, !!have, () => { U().add(name, tool, syn); layoutDrawer(); say(name + ' is in your drawer and in the Utensils tab'); }, () => { U().remove(have.id); layoutDrawer(); });
        });""")
    desk = room.querySelector("[data-s=\"desk\"]")
    have = taken()
    @arrow
    def _cbm1ja_35(d):
        @arrow
        def _cbm1ja_36():
            store.set(SKEY, taken().concat(d.id))
            drawSupplies()
        @arrow
        def _cbm1ja_37():
            store.set(SKEY, taken().filter(lambda x: x != d.id))
            del pos["sup-" + d.id]
            store.set(POSK, pos)
            drawSupplies()
        return card(desk, d.svg, d.name, have.includes(d.id), _cbm1ja_36, _cbm1ja_37)
    DESK_SUPPLIES.forEach(_cbm1ja_35)
# ---------- the playful things ----------
def stain(x, y):
    mark("wr-stain", spot(x - 35, y - 20), ((("rotate(" + Math.round(Math.random() * 360)) + "deg) scale(") + (0.85 + (Math.random() * 0.3)).toFixed(2)) + ")")
    saveMarks()
    say("Oops, a coffee ring on the paper! Double click the mug to wipe rings")
notes = lambda: Array.from(doc.querySelectorAll(".wr-note")).map(lambda n: {"id": n.dataset.id, "text": n.querySelector(".t").textContent, "r": +n.dataset.r})
def makeNote(o, focus):
    n = el("div", "wr-note", "<b title=\"Throw away\">x</b><div class=\"t\" contenteditable=\"true\" spellcheck=\"false\" style=\"outline:none;min-height:80px\"></div>", world)
    n.dataset.id = o.id
    n.dataset.r = o.r or 0
    n.style.setProperty("--r", (o.r or 0) + "deg")
    n.querySelector(".t").textContent = o.text or ""
    if not pos[o.id]:
        pos[o.id] = spot(o.x, o.y)
    settle(n, o.id)
    store.set(POSK, pos)
    @arrow
    def _cbm1ja_38():
        n.remove()
        del pos[o.id]
        store.set(POSK, pos)
        store.set(NOTEK, notes())
    n.querySelector("b").onclick = _cbm1ja_38
    n.querySelector(".t").addEventListener("input", lambda: store.set(NOTEK, notes()))
    it = {"id": o.id, "kind": "note", "node": n}
    @arrow
    def _cbm1ja_39(e):
        if e.target.closest(".t,b"):
            return
        down(e, it)
    n.addEventListener("pointerdown", _cbm1ja_39)
    if focus:
        n.querySelector(".t").focus({"preventScroll": True})
def applyNight():
    doc.body.classList.toggle("wo-night", (not (not extra.night)) and on)
# the lamp's light follows the lamp
def lampLight():
    l = doc.getElementById("wr-lamp")
    if (not l) or (not on):
        return
    r = l.getBoundingClientRect()
    doc.body.style.setProperty("--lx", Math.round(((r.left + (r.width / 2)) / innerWidth) * 100) + "%")
    doc.body.style.setProperty("--ly", Math.round(((r.top + 30) / innerHeight) * 100) + "%")
# the clock and calendar hang on the wall, the lamp and plant stand on the desk, and the clock keeps time
def tick():
    if (not on) or (not layer):
        return
    sr = scroller.getBoundingClientRect()
    p = paper()
    ml = ((p.x - (p.w / 2)) - 30) - sr.left
    mr = (sr.right - (p.x + (p.w / 2))) - 30
    @arrow
    def _cbm1ja_40(id, x, dy, room):
        n = doc.getElementById(id)
        if (not n) or (drag and (drag.it.node == n)):
            return
        n.style.display = "" if (pos[id] or (room > 100)) else "none"
        settle(n, id, {"at": "desk", "dx": Math.round((x - p.x) / p.z), "dy": dy})
    put = _cbm1ja_40
    left = sr.left + (ml / 2)
    right = sr.right - (mr / 2)
    put("wr-clock", p.x - 360, -268, 1000)
    put("wr-plant", left - 45, 270, ml)
    put("wr-lamp", right - 46, -40, mr)
    put("wr-cal", right - 38, -225, mr)
    @arrow
    def _cbm1ja_41(id, dx, dy, ok):
        n = doc.getElementById(id)
        if (not n) or (drag and (drag.it.node == n)):
            return
        n.style.display = "" if (pos[id] or ok) else "none"
        settle(n, id, {"at": "desk", "dx": Math.round(dx), "dy": dy})
    fx = _cbm1ja_41
    hw = (p.w / p.z) / 2
    wall = sr.width > 900
    fx("wr-board", 36, -250, wall)
    fx("wr-cert", -58, -236, wall)
    fx("wr-poster", 258, -250, wall)
    fx("wr-monitor", -350, -176, wall)
    fx("wr-pens", (-hw) - 130, 20, ml > 150)
    fx("wr-inbox", (-hw) - 150, 130, ml > 150)
    fx("wr-cards", hw + 56, 200, mr > 130)
    fx("wr-binders", hw + 44, 290, mr > 130)
    # everything else that lies on the desk
    @arrow
    def _cbm1ja_42(n):
        a = (n.dataset.id and pos[n.dataset.id]) or n._a
        if a and (a.at == "desk"):
            pin(n, a)
    world.querySelectorAll(".wr-supply,.wr-note,.wr-stain,.wr-stamp,.wr-tape,.wr-item:not(.wr-thing)").forEach(_cbm1ja_42)
    lampLight()
    now = new Date()
    hh = doc.getElementById("wr-hh")
    if hh:
        doc.getElementById("wr-hh").setAttribute("transform", ("rotate(" + (((now.getHours() % 12) * 30) + (now.getMinutes() / 2))) + " 42 42)")
        doc.getElementById("wr-mh").setAttribute("transform", ("rotate(" + ((now.getMinutes() * 6) + (now.getSeconds() / 10))) + " 42 42)")
        doc.getElementById("wr-sh").setAttribute("transform", ("rotate(" + (now.getSeconds() * 6)) + " 42 42)")
    # staple and paper clip on the page
    st = doc.getElementById("wr-staple")
    if extra.staple:
        if not st:
            st = el("div", "wr-staple", "", world)
            st.id = "wr-staple"
            st.style.animation = "wrStaple .35s ease"
        pin(st, {"at": "desk", "dx": Math.round(((-p.w) / p.z) / 2) + 16, "dy": 18})
    elif st:
        st.remove()
    cl = doc.getElementById("wr-clip")
    if not cl:
        cl = el("div", "wr-clip", "<svg viewBox=\"0 0 22 60\" width=\"22\" height=\"60\" fill=\"none\" stroke=\"#b9c0c8\" stroke-width=\"2.6\" stroke-linecap=\"round\"><path d=\"M6 40V12a5 5 0 0 1 10 0v36a8 8 0 0 1-16 0V16\"/></svg>", world)
        cl.id = "wr-clip"
    pin(cl, {"at": "desk", "dx": Math.round((p.w / p.z) / 2) - 70, "dy": -8})
def setMode(v):
    v = not (not v)
    if v:
        build()
    if not canvas:
        return
    on = v
    setTimeout(lambda: dispatchEvent(new Event("resize")), 60)
    doc.body.classList.toggle("wo-real", v)
    store.set(KEY, v)
    if not v:
        putDown()
        closeSupplies()
        doc.body.classList.remove("wo-night")
    else:
        layoutDrawer()
        applyNight()
        clearInterval(tickT)
        tickT = setInterval(tick, 300)
        tick()
        setTimeout(lambda: say("Welcome to the office! Utensils are in the bottom drawer. Click Regular layout (or Alt+R) to bring the toolbars back", 5200), 400)
    if not v:
        clearInterval(tickT)
    b = doc.getElementById("wo-real-toggle")
    if b:
        b.lastChild.textContent = "Regular layout" if v else "Realistic"
    b.title = "Bring the toolbars back (Alt+R)" if v else "Realistic mode: write on an office desk (Alt+R)"
def init():
    if doc.getElementById("wo-real-toggle"):
        return
    b = el("button", None, "<svg viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><rect x=\"3\" y=\"10\" width=\"18\" height=\"4\" rx=\"1\"/><path d=\"M5 14v6M19 14v6M8 10V6h8v4\"/></svg><span>Realistic</span>", doc.body)
    b.id = "wo-real-toggle"
    b.type = "button"
    b.title = "Realistic mode: write on an office desk (Alt+R)"
    sb2 = el("button", None, "Supply Room", doc.body)
    sb2.id = "wo-supply-toggle"
    sb2.type = "button"
    sb2.addEventListener("click", lambda: supplyRoom())
    b.addEventListener("click", lambda: setMode(not on))
    @arrow
    def _cbm1ja_43(e):
        if ((e.altKey and (e.key.toLowerCase() == "r")) and (not e.ctrlKey)) and (not e.metaKey):
            e.preventDefault()
            setMode(not on)
    doc.addEventListener("keydown", _cbm1ja_43)
    if store.get(KEY, False):
        setMode(True)
@arrow
def _cbm1ja_44():
    if not on:
        setMode(True)
    supplyRoom()
window.WriteoutRealistic = {"toggle": lambda: setMode(not on), "set": setMode, "isOn": lambda: on, "supplyRoom": _cbm1ja_44}
if doc.readyState == "loading":
    doc.addEventListener("DOMContentLoaded", init)
else:
    init()
