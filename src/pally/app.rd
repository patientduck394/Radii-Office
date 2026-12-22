# radix: js wrap
# Palette: a design studio in the browser. Pages of text, shapes and pictures that you place, resize, rotate and style, with templates, gradients, layers and downloads.
# Data model: doc = { name, pages: [{ id, w, h, bg, els: [ {id, type: 'text'|'shape'|'image', x, y, w, h, rot, opacity, ...} ] }], cur }. Pictures live in IMG (id -> data URL) so history stays small.
js("'use strict'")
def _cbfi6g_1(id):
    return document.getElementById(id)
PL = window.PL
$ = _cbfi6g_1
ICON = {"kd": "<path d=\"M8 8l-4 4 4 4M16 8l4 4-4 4M13.5 6l-3 12\"/>", "cutout": "<circle cx=\"6\" cy=\"6\" r=\"2.6\"/><circle cx=\"6\" cy=\"18\" r=\"2.6\"/><path d=\"M8 7.5L20 18M8 16.5L20 6\"/>", "restore": "<path d=\"M4 12a8 8 0 1 0 3-6.2M4 4v4h4\"/>", "undo": "<path d=\"M9 7H4v5\"/><path d=\"M4 12a8 8 0 1 1 3 6\"/>", "redo": "<path d=\"M15 7h5v5\"/><path d=\"M20 12a8 8 0 1 0-3 6\"/>", "size": "<rect x=\"4\" y=\"4\" width=\"16\" height=\"16\" rx=\"4\"/><path d=\"M9 15l6-6M10 9h5v5\"/>", "open": "<path d=\"M4 8a2 2 0 0 1 2-2h4l2 2h6a2 2 0 0 1 2 2v7a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2z\"/>", "download": "<path d=\"M12 4v11M7 11l5 5 5-5M5 20h14\"/>", "templates": "<rect x=\"4\" y=\"4\" width=\"7\" height=\"9\" rx=\"2\"/><rect x=\"13\" y=\"4\" width=\"7\" height=\"5\" rx=\"2\"/><rect x=\"13\" y=\"11\" width=\"7\" height=\"9\" rx=\"2\"/><rect x=\"4\" y=\"15\" width=\"7\" height=\"5\" rx=\"2\"/>", "elements": "<circle cx=\"8.5\" cy=\"9\" r=\"4\"/><rect x=\"12\" y=\"12\" width=\"8\" height=\"8\" rx=\"2\"/><path d=\"M4 20l4-6 4 6z\"/>", "text": "<path d=\"M5 6V4h14v2M12 4v16M9 20h6\"/>", "upload": "<path d=\"M12 16V5M7 9l5-5 5 5M5 20h14\"/>", "bg": "<path d=\"M12 3c5 0 9 3.6 9 8 0 3-2.4 4-4.5 4-1.3 0-2 .8-2 1.8 0 1.6-1 3.2-3 3.2-4.5 0-8-3.6-8-8.5S7 3 12 3z\"/><circle cx=\"8\" cy=\"11\" r=\"1\"/><circle cx=\"12\" cy=\"8\" r=\"1\"/><circle cx=\"16\" cy=\"11\" r=\"1\"/>", "layers": "<path d=\"M12 4l9 5-9 5-9-5z\"/><path d=\"M3 14l9 5 9-5\"/>", "plus": "<path d=\"M12 5v14M5 12h14\"/>", "trash": "<path d=\"M5 7h14M10 7V4h4v3M7 7l1 13h8l1-13\"/>", "copy": "<rect x=\"9\" y=\"9\" width=\"11\" height=\"11\" rx=\"3\"/><path d=\"M5 15V7a3 3 0 0 1 3-3h8\"/>", "lock": "<rect x=\"5\" y=\"11\" width=\"14\" height=\"9\" rx=\"3\"/><path d=\"M8 11V8a4 4 0 0 1 8 0v3\"/>", "unlock": "<rect x=\"5\" y=\"11\" width=\"14\" height=\"9\" rx=\"3\"/><path d=\"M8 11V8a4 4 0 0 1 7.5-1.5\"/>", "eye": "<path d=\"M2.5 12S6 5.5 12 5.5 21.5 12 21.5 12 18 18.5 12 18.5 2.5 12 2.5 12z\"/><circle cx=\"12\" cy=\"12\" r=\"2.8\"/>", "eyeoff": "<path d=\"M4 4l16 16M9.5 6a9 9 0 0 1 2.5-.5c6 0 9.5 6.5 9.5 6.5a16 16 0 0 1-3 3.7M6.3 8A16 16 0 0 0 2.5 12S6 18.5 12 18.5a8 8 0 0 0 3-.6\"/>", "bold": "<path d=\"M7 5h6a3.5 3.5 0 0 1 0 7H7zM7 12h7a3.5 3.5 0 0 1 0 7H7z\"/>", "italic": "<path d=\"M10 5h8M6 19h8M14 5l-4 14\"/>", "underline": "<path d=\"M7 5v6a5 5 0 0 0 10 0V5M5 20h14\"/>", "alignL": "<path d=\"M4 6h16M4 10h10M4 14h16M4 18h10\"/>", "alignC": "<path d=\"M4 6h16M7 10h10M4 14h16M7 18h10\"/>", "alignR": "<path d=\"M4 6h16M10 10h10M4 14h16M10 18h10\"/>", "caps": "<path d=\"M4 18l5-12 5 12M5.8 14h6.4M15 18l3-7 3 7M16 16h4\"/>", "front": "<rect x=\"4\" y=\"9\" width=\"11\" height=\"11\" rx=\"3\"/><path d=\"M9 5h9a2 2 0 0 1 2 2v9\"/>", "back": "<rect x=\"9\" y=\"4\" width=\"11\" height=\"11\" rx=\"3\"/><path d=\"M15 20H6a2 2 0 0 1-2-2V9\"/>", "up": "<path d=\"M12 19V6M6 11l6-6 6 6\"/>", "down": "<path d=\"M12 5v13M6 13l6 6 6-6\"/>", "flipH": "<path d=\"M12 4v16M8 7 3 17h5zM16 7l5 10h-5z\"/>", "flipV": "<path d=\"M4 12h16M7 8l10-5v5zM7 16l10 5v-5z\"/>", "zoomIn": "<circle cx=\"11\" cy=\"11\" r=\"6\"/><path d=\"M20 20l-4.5-4.5M11 8.5v5M8.5 11h5\"/>", "zoomOut": "<circle cx=\"11\" cy=\"11\" r=\"6\"/><path d=\"M20 20l-4.5-4.5M8.5 11h5\"/>", "close": "<path d=\"M6 6l12 12M18 6 6 18\"/>", "shadow": "<rect x=\"5\" y=\"5\" width=\"11\" height=\"11\" rx=\"3\"/><path d=\"M9 19h9a2 2 0 0 0 2-2V8\"/>", "sliders": "<path d=\"M5 8h9M18 8h1M5 16h1M10 16h9\"/><circle cx=\"16\" cy=\"8\" r=\"2\"/><circle cx=\"8\" cy=\"16\" r=\"2\"/>", "align": "<path d=\"M4 4v16M8 7h12M8 13h7\"/>", "pos": "<path d=\"M12 3v18M3 12h18M9 6l3-3 3 3M9 18l3 3 3-3M6 9l-3 3 3 3M18 9l3 3-3 3\"/>", "opacity": "<path d=\"M12 3c4 5 6 8 6 11a6 6 0 0 1-12 0c0-3 2-6 6-11z\"/>", "stroke": "<rect x=\"5\" y=\"5\" width=\"14\" height=\"14\" rx=\"4\" stroke-dasharray=\"3 3\"/>", "gradient": "<rect x=\"3.5\" y=\"3.5\" width=\"17\" height=\"17\" rx=\"4.5\"/><g fill=\"currentColor\" stroke=\"none\"><circle cx=\"8\" cy=\"8\" r=\".7\"/><circle cx=\"12\" cy=\"8\" r=\"1\"/><circle cx=\"16\" cy=\"8\" r=\"1.3\"/><circle cx=\"8\" cy=\"12\" r=\"1\"/><circle cx=\"12\" cy=\"12\" r=\"1.35\"/><circle cx=\"16\" cy=\"12\" r=\"1.7\"/><circle cx=\"8\" cy=\"16\" r=\"1.3\"/><circle cx=\"12\" cy=\"16\" r=\"1.7\"/><circle cx=\"16\" cy=\"16\" r=\"2.1\"/></g>", "gradpattern": "<rect x=\"3.5\" y=\"3.5\" width=\"17\" height=\"17\" rx=\"4.5\"/><path d=\"M3.5 15.5l12-12M8.5 20.5l12-12M13 20.5l7.500-7.500\" opacity=\".7\"/>", "gradradial": "<circle cx=\"12\" cy=\"12\" r=\"8.5\"/><circle cx=\"12\" cy=\"12\" r=\"5.4\" opacity=\".6\"/><circle cx=\"12\" cy=\"12\" r=\"2.2\" fill=\"currentColor\" stroke=\"none\"/>", "gradlinear": "<rect x=\"3.5\" y=\"3.5\" width=\"17\" height=\"17\" rx=\"4.5\"/><path d=\"M8 20l9-16M12.5 20l6.5-12\" opacity=\".55\"/><path d=\"M5 14.5l5-9\" opacity=\".3\"/>", "radius": "<path d=\"M5 19V9a4 4 0 0 1 4-4h10\"/>"}
# Vadivam icons where the set has one, Pally's own small drawings for the rest
VMAP = {"check": "check", "nofill": "ban", "present": "presentation", "camera": "camera", "heart": "heart", "image": "image", "spline": "spline", "magnet": "magnet", "pointer": "pointer", "users": "users", "home": "house", "search": "search", "fontA": "type", "undo": "undo", "redo": "redo", "open": "folder", "download": "download", "templates": "layout-grid", "elements": "shapes", "text": "type", "upload": "upload", "bg": "palette", "layers": "layers", "plus": "plus", "trash": "trash", "copy": "copy", "lock": "lock", "unlock": "lock-open", "eye": "eye", "cutout": "scissors", "restore": "undo", "size": "expand", "shadow": "droplets", "opacity": "droplet", "sliders": "settings", "radius": "square", "close": "x", "kd": "code", "italic": "italic", "underline": "underline", "bold": "bold", "pos": "move", "stroke": "pen", "up": "arrow-up", "down": "arrow-down", "fx": "sparkles", "group": "boxes", "ungroup": "ungroup", "pickColor": "pipette", "play": "play"}
ICON.fx = ICON.fx or "<path d=\"M12 3l1.8 5.2L19 10l-5.2 1.8L12 17l-1.8-5.2L5 10l5.2-1.8zM19 16v4M17 18h4\"/>"
ICON.group = ICON.group or "<rect x=\"4\" y=\"4\" width=\"9\" height=\"9\" rx=\"2\"/><rect x=\"11\" y=\"11\" width=\"9\" height=\"9\" rx=\"2\"/>"
ICON.ungroup = ICON.ungroup or "<rect x=\"4\" y=\"4\" width=\"7\" height=\"7\" rx=\"2\"/><rect x=\"13\" y=\"13\" width=\"7\" height=\"7\" rx=\"2\"/>"
def _cbfi6g_2(n):
    v = (window.PHV_ALL and VMAP[n]) and window.PHV_ALL[VMAP[n]]
    return ((("<svg viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"" + (1.6 if v else 1.7)) + "\" stroke-linecap=\"round\" stroke-linejoin=\"round\" aria-hidden=\"true\">") + ((v or ICON[n]) or "")) + "</svg>"
ico = _cbfi6g_2
def _cbfi6g_3(root):
    def _cbfi6g_4(e):
        if (not e.firstChild) or (e.dataset.done != "1"):
            e.insertAdjacentHTML("afterbegin", ico(e.dataset.i))
            e.dataset.done = "1"
    [].forEach.call((root or document).querySelectorAll("[data-i]"), _cbfi6g_4)
hydrate = _cbfi6g_3
def _cbfi6g_5(t, c, h):
    e = document.createElement(t)
    if c:
        e.className = c
    if h != None:
        e.innerHTML = h
    return e
el = _cbfi6g_5
def _cbfi6g_6(s):
    def _cbfi6g_7(c):
        return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c]
    return String("" if (s == None) else s).replace(regex("[&<>\"]", "g"), _cbfi6g_7)
esc = _cbfi6g_6
def _cbfi6g_8(v, a, b):
    return Math.max(a, Math.min(b, v))
clamp = _cbfi6g_8
def _cbfi6g_9(d):
    return (d * Math.PI) / 180
rad = _cbfi6g_9
def _cbfi6g_10(t):
    d = el("div", "toast", esc(t))
    document.body.appendChild(d)
    def _cbfi6g_11():
        d.remove()
    setTimeout(_cbfi6g_11, 2300)
toast = _cbfi6g_10
# ---------- state ----------
doc = {"name": "Untitled design", "pages": [PL.page(1080, 1080)], "cur": 0}
IMG = {}
uploads = []
sel = []
Z = 1
PAD = 2400
clip = []
tool = "elements"
hist = []
hpos = -1
def _cbfi6g_12():
    return doc.pages[doc.cur]
pg = _cbfi6g_12
def _cbfi6g_13(id):
    def _cbfi6g_14(e):
        return e.id == id
    return pg().els.filter(_cbfi6g_14)[0]
E = _cbfi6g_13
def _cbfi6g_15():
    return sel.map(E).filter(Boolean)
selEls = _cbfi6g_15
def _cbfi6g_16(e):
    return IMG[e.img]
imgSrc = _cbfi6g_16
# ---------- history and saving ----------
def _cbfi6g_17():
    return JSON.stringify({"name": doc.name, "pages": doc.pages, "cur": doc.cur})
snap = _cbfi6g_17
def commit():
    s = snap()
    if hist[hpos] == s:
        return
    hist = hist.slice(0, hpos + 1)
    hist.push(s)
    if hist.length > 120:
        hist.shift()
    hpos = hist.length - 1
    changed()
def restore(s):
    o = JSON.parse(s)
    doc.name = o.name
    doc.pages = o.pages
    doc.cur = clamp(o.cur, 0, o.pages.length - 1)
    def _cbfi6g_18(id):
        return not (not E(id))
    sel = sel.filter(_cbfi6g_18)
    $("title").value = doc.name
    renderAll()
    changed(True)
def undo():
    if hpos > 0:
        hpos -= 1
        restore(hist[hpos])
def redo():
    if hpos < (hist.length - 1):
        hpos += 1
        restore(hist[hpos])
saveT = 0
thumbT = 0
def changed(quiet):
    $("undo").disabled = hpos <= 0
    $("redo").disabled = hpos >= (hist.length - 1)
    clearTimeout(saveT)
    saveT = setTimeout(save, 600)
    clearTimeout(thumbT)
    thumbT = setTimeout(drawPages, 350)
def idb():
    def _cbfi6g_19(ok, no):
        r = indexedDB.open("palette", 1)
        def _cbfi6g_20():
            r.result.createObjectStore("kv")
        r.onupgradeneeded = _cbfi6g_20
        def _cbfi6g_21():
            ok(r.result)
        r.onsuccess = _cbfi6g_21
        def _cbfi6g_22():
            no(r.error)
        r.onerror = _cbfi6g_22
    return new Promise(_cbfi6g_19)
curId = PL.uid()
designs = []
thumbT2 = 0
# tells the live sharing part that another design is now open (each design has its own links, and a live room belongs to ONE design)
def designOpened():
    try:
        window.dispatchEvent(new CustomEvent("pally-design", {"detail": {"id": curId}}))
    except Exception as e:
        # fine
        pass
async def kvPut(k, v):
    d = await idb()
    def _cbfi6g_23(ok):
        t = d.transaction("kv", "readwrite")
        t.objectStore("kv").put(v, k)
        t.oncomplete = ok
        t.onerror = ok
    return new Promise(_cbfi6g_23)
async def kvGet(k):
    d = await idb()
    def _cbfi6g_24(ok):
        q = d.transaction("kv").objectStore("kv").get(k)
        def _cbfi6g_25():
            ok(q.result or None)
        q.onsuccess = _cbfi6g_25
        def _cbfi6g_26():
            ok(None)
        q.onerror = _cbfi6g_26
    return new Promise(_cbfi6g_24)
async def kvDel(k):
    d = await idb()
    def _cbfi6g_27(ok):
        t = d.transaction("kv", "readwrite")
        t.objectStore("kv").delete(k)
        t.oncomplete = ok
        t.onerror = ok
    return new Promise(_cbfi6g_27)
def entry():
    def _cbfi6g_28(x):
        return x.id == curId
    e = designs.filter(_cbfi6g_28)[0]
    if not e:
        e = {"id": curId}
        designs.unshift(e)
    return e
async def save():
    try:
        var p = doc.pages[0]
        var e = entry()
        e.name = doc.name or "Untitled design"
        e.w = p.w
        e.h = p.h
        e.wb = not (not p.wb)
        e.sl = not (not p.sl)
        e.updated = Date.now()
        e.pages = doc.pages.length
        await kvPut("d:" + curId, JSON.stringify({"doc": doc, "IMG": IMG, "uploads": uploads, "fonts": RadiiFonts.used(fontNames())}))
        await kvPut("designs", JSON.stringify(designs))
        clearTimeout(thumbT2)
        thumbT2 = setTimeout(makeThumb, 1200)
    except Exception as e:
        pass
def fontNames():
    o = []
    def _cbfi6g_29(p):
        def _cbfi6g_30(e):
            if (e.type == "text") and e.font:
                o.push(e.font)
        p.els.forEach(_cbfi6g_30)
    doc.pages.forEach(_cbfi6g_29)
    return o
# a whiteboard has no edges: pictures, thumbnails and PDFs use a page cropped around what is on it
def wbCrop(p):
    if not p.wb:
        return p
    def _cbfi6g_31(e):
        return (e.type != "adjust") and (not e.hidden)
    els = p.els.filter(_cbfi6g_31)
    x1 = 1e9
    y1 = 1e9
    x2 = -1e9
    y2 = -1e9
    m = 80
    def _cbfi6g_32(e):
        x1 = Math.min(x1, e.x)
        y1 = Math.min(y1, e.y)
        x2 = Math.max(x2, e.x + e.w)
        y2 = Math.max(y2, e.y + e.h)
    els.forEach(_cbfi6g_32)
    if not els.length:
        x1 = 0
        y1 = 0
        x2 = 1200
        y2 = 800
        m = 0
    bx = Math.floor(x1 - m)
    by = Math.floor(y1 - m)
    bw = Math.ceil((x2 - x1) + (m * 2))
    bh = Math.ceil((y2 - y1) + (m * 2))
    b = p.bg or {"t": "solid", "c": "#1d1d22"}
    def _cbfi6g_33(e):
        return Object.assign({}, e, {"x": e.x - bx, "y": e.y - by})
    return Object.assign({}, p, {"wb": False, "w": bw, "h": bh, "bg": {"t": "solid", "c": b.c1 or "#1d1d22"} if (b.t == "grad") else b, "els": p.els.map(_cbfi6g_33)})
def wbColor():
    b = pg().bg or {}
    return (b.c1 or "#1d1d22") if (b.t == "grad") else (b.c or "#1d1d22")
async def makeThumb():
    try:
        var p = wbCrop(doc.pages[0])
        var k = 360 / Math.max(p.w, p.h)
        var cv = await PL.renderPage(p, k, imgSrc)
        var c2 = document.createElement("canvas")
        c2.width = cv.width
        c2.height = cv.height
        var x = c2.getContext("2d")
        x.fillStyle = "#fff"
        x.fillRect(0, 0, c2.width, c2.height)
        x.drawImage(cv, 0, 0)
        entry().thumb = c2.toDataURL("image/jpeg", 0.72)
        await kvPut("designs", JSON.stringify(designs))
    except Exception as e:
        pass
async def loadDesigns():
    raw = await kvGet("designs")
    designs = JSON.parse(raw) if raw else []
    if not designs.length:
        var old = await kvGet("doc")
        if old:
            var o = JSON.parse(old)
            if (o and o.doc) and o.doc.pages:
                var id = PL.uid()
                await kvPut("d:" + id, old)
                designs = [{"id": id, "name": o.doc.name or "Untitled design", "w": o.doc.pages[0].w, "h": o.doc.pages[0].h, "updated": Date.now(), "pages": o.doc.pages.length}]
                await kvPut("designs", JSON.stringify(designs))
    return designs
async def openDesign(id):
    raw = await kvGet("d:" + id)
    if not raw:
        toast("That design could not be found.")
        return
    o = JSON.parse(raw)
    if o.fonts:
        await RadiiFonts.adopt(o.fonts)
    curId = id
    designOpened()
    doc = o.doc
    IMG = o.IMG or {}
    uploads = o.uploads or []
    def _cbfi6g_34(k):
        PL.loadImg(k, IMG[k])
    Object.keys(IMG).forEach(_cbfi6g_34)
    sel = []
    hist = [snap()]
    hpos = 0
    $("title").value = doc.name or ""
    renderAll()
    fit()
    changedQuiet()
def changedQuiet():
    $("undo").disabled = True
    $("redo").disabled = True
async def deleteDesign(id):
    def _cbfi6g_35(x):
        return x.id != id
    designs = designs.filter(_cbfi6g_35)
    await kvDel("d:" + id)
    await kvPut("designs", JSON.stringify(designs))
async def load():
    try:
        var d = await idb()
        def _cbfi6g_36(ok):
            q = d.transaction("kv").objectStore("kv").get("doc")
            def _cbfi6g_37():
                ok(JSON.parse(q.result) if q.result else None)
            q.onsuccess = _cbfi6g_37
            def _cbfi6g_38():
                ok(None)
            q.onerror = _cbfi6g_38
        return await new Promise(_cbfi6g_36)
    except Exception as e:
        return None
# ---------- drawing the page ----------
nodes = {}
def elStyle(e):
    s = ((((((((((((("left:" + e.x) + "px;top:") + e.y) + "px;width:") + e.w) + "px;") + ((("min-height:" + (e.size * (e.lh or 1.2))) + "px;") if (e.type == "text") else (("height:" + e.h) + "px;"))) + "transform:rotate(") + (e.rot or 0)) + "deg)") + (((((" scale(" + ((-1) if e.flipX else 1)) + ",") + ((-1) if e.flipY else 1)) + ")") if (e.flipX or e.flipY) else "")) + ";opacity:") + (1 if (e.opacity == None) else e.opacity)) + ";"
    fl = []
    if e.shadow:
        fl.push(((((((("drop-shadow(" + e.shadow.x) + "px ") + e.shadow.y) + "px ") + e.shadow.b) + "px ") + e.shadow.c) + ")")
    if PL.fxFilters:
        fl = fl.concat(PL.fxFilters(e))
    if fl.length:
        s += ("filter:" + fl.join(" ")) + ";"
    if e.blend and (e.blend != "normal"):
        s += ("mix-blend-mode:" + e.blend) + ";"
    if e.hidden:
        s += "display:none;"
    return s
def paintEl(n, e):
    if (e.type == "adjust") and PL.adjPaint:
        PL.adjPaint(n, e)
        return n
    n.style.cssText = elStyle(e)
    n.className = ("el " + ("txt " if (e.type == "text") else "")) + ("locked" if e.locked else "")
    n.dataset.id = e.id
    if e.type == "text":
        n.textContent = e.text
        if e.kd and window.KDText:
            n.classList.add("kd")
            def _cbfi6g_39():
                if n.isConnected and (not n.classList.contains("edit")):
                    n.innerHTML = KDText.html(e.text)
                    measure()
                    drawSel()
            def _cbfi6g_40():
                pass
            KDText.ready().then(_cbfi6g_39, _cbfi6g_40)
        def _cbfi6g_41(m):
            return m
        var f = ("font:" + PL.fontCss(e).replace(regex("^(italic )?(700 |400 )", ""), _cbfi6g_41)) + ";"
        n.style.cssText += ((((((((((((((((((("font-family:" + PL.fontStack(e.font)) + ";font-size:") + e.size) + "px;font-weight:") + (700 if e.bold else 400)) + ";font-style:") + ("italic" if e.italic else "normal")) + ";text-decoration:") + ("underline" if e.underline else "none")) + ";text-align:") + e.align) + ";letter-spacing:") + (e.ls or 0)) + "px;line-height:") + (e.lh or 1.2)) + ";text-transform:") + ("uppercase" if e.upper else "none")) + ";") + ((("background:" + PL.cssGrad(e.color, e.w, e.h)) + ";-webkit-background-clip:text;background-clip:text;color:transparent;-webkit-text-fill-color:transparent;") if (e.color and ((typeof(e.color)) == "object")) else (("color:" + e.color) + ";"))) + ""
    elif e.type == "shape":
        var gid = "g" + e.id
        var def_ = ""
        var fill = "none" if e.fill else "none"
        if e.fill and ((typeof(e.fill)) == "object"):
            def_ = PL.svgGradDef(gid, e.fill, e.w, e.h)
            fill = ("url(#" + gid) + ")"
        elif e.fill:
            fill = e.fill
        var eo = " fill-rule=\"evenodd\"" if PL.evenOdd(e) else ""
        var sd = PL.shapeD(e)
        var out = ""
        var strokePaint = e.stroke
        if e.stroke and ((typeof(e.stroke)) == "object"):
            var sid = "s" + e.id
            def_ += PL.svgGradDef(sid, e.stroke, e.w, e.h)
            strokePaint = ("url(#" + sid) + ")"
        # the outline sits around the shape (outside the edge), and the fill is in front of it
        if e.open:
            out = (((((((("<path d=\"" + sd) + "\" fill=\"none\" stroke=\"") + strokePaint) + "\" stroke-width=\"") + e.sw) + "\" stroke-linecap=\"round\" stroke-linejoin=\"round\"") + ((((" stroke-dasharray=\"" + PL.dashArr(e).join(" ")) + "\"") + (" style=\"stroke-linecap:butt\"" if (e.dash == "dashed") else "")) if e.dash else "")) + "/>") if ((e.sw > 0) and e.stroke) else ""
            fill = "none"
        elif ((e.sw > 0) and e.stroke) and (not e.fill):
            # no fill: the outline is just a line on the edge, with no mask
            out = ((((((("<path d=\"" + sd) + "\" fill=\"none\" stroke=\"") + strokePaint) + "\" stroke-width=\"") + e.sw) + "\" stroke-linejoin=\"round\"") + ((((" stroke-dasharray=\"" + PL.dashArr(e).join(" ")) + "\"") + (" stroke-linecap=\"round\"" if (e.dash == "dotted") else "")) if e.dash else "")) + "/>"
        elif ((e.sw > 0) and e.stroke) and (not PL.strokeOver(e)):
            var S = Math.ceil(e.sw * 2) + 4
            var mid = "m" + e.id
            out = ((((((((((((((((((((((((((((((("<mask id=\"" + mid) + "\" maskUnits=\"userSpaceOnUse\" x=\"") + (-S)) + "\" y=\"") + (-S)) + "\" width=\"") + (e.w + (2 * S))) + "\" height=\"") + (e.h + (2 * S))) + "\"><rect x=\"") + (-S)) + "\" y=\"") + (-S)) + "\" width=\"") + (e.w + (2 * S))) + "\" height=\"") + (e.h + (2 * S))) + "\" fill=\"#fff\"/><path d=\"") + sd) + "\" fill=\"#000\"") + eo) + "/></mask><path d=\"") + sd) + "\" fill=\"none\" stroke=\"") + strokePaint) + "\" stroke-width=\"") + (e.sw * 2)) + "\" stroke-linejoin=\"round\"") + ((((" stroke-dasharray=\"" + PL.dashArr(e).join(" ")) + "\"") + (" stroke-linecap=\"round\"" if (e.dash == "dotted") else "")) if e.dash else "")) + " mask=\"url(#") + mid) + ")\"/>"
        n.innerHTML = (((((((((((((((((("<svg width=\"" + e.w) + "\" height=\"") + e.h) + "\" viewBox=\"0 0 ") + e.w) + " ") + e.h) + "\" style=\"overflow:visible\">") + def_) + out) + "<path d=\"") + sd) + "\" fill=\"") + fill) + "\"") + eo) + "/>") + ((((((((("<path d=\"" + sd) + "\" fill=\"none\" stroke=\"") + strokePaint) + "\" stroke-width=\"") + (e.sw * 2)) + "\" stroke-linejoin=\"round\"") + (((" stroke-dasharray=\"" + PL.dashArr(e).join(" ")) + "\"") if e.dash else "")) + "/>") if PL.strokeOver(e) else "")) + "</svg>"
    elif (e.type == "image") and e.slice:
        var Sc = e.slice
        var bw = [Sc.t * Sc.k, Sc.r * Sc.k, Sc.b * Sc.k, Sc.l * Sc.k]
        var tot = [bw[1] + bw[3], bw[0] + bw[2]]
        if tot[0] > e.w:
            var g1 = e.w / tot[0]
            bw[1] *= g1
            bw[3] *= g1
        if tot[1] > e.h:
            var g2 = e.h / tot[1]
            bw[0] *= g2
            bw[2] *= g2
        def _cbfi6g_42(v):
            return v.toFixed(2) + "px"
        def _cbfi6g_43(v):
            return Math.round(v * (Sc.px or 1))
        def _cbfi6g_44(v):
            return v.toFixed(2) + "px"
        n.innerHTML = ((((((("<div style=\"width:100%;height:100%;box-sizing:border-box;border-style:solid;border-width:" + bw.map(_cbfi6g_42).join(" ")) + ";border-image:url(") + (e.src or "")) + ") ") + [Sc.t, Sc.r, Sc.b, Sc.l].map(_cbfi6g_43).join(" ")) + " fill / ") + bw.map(_cbfi6g_44).join(" ")) + " stretch\"></div>"
    elif e.type == "image":
        n.innerHTML = ((((("<img alt=\"\" draggable=\"false\" src=\"" + ((e.src or IMG[e.img]) or "")) + "\" style=\"") + ((("filter:" + PL.filterCss(e.filter)) + ";") if e.filter else "")) + "border-radius:") + (e.radius or 0)) + "px\">"
    if (e.type == "chip") and PL.chipDom:
        PL.chipDom(n, e, paintEl)
        return n
    if ((e.type == "text") and e.fx) and PL.fxMigrate:
        PL.fxMigrate(e)
    if ((((e.type == "text") and (not e.kd)) and PL.hasFxs) and PL.hasFxs(e)) and (not n.classList.contains("edit")):
        # the words stay in the page (so they keep their size and can be edited) but are hidden; a canvas on top shows them with their effects
        n.style.color = "transparent"
        n.style.webkitTextFillColor = "transparent"
        n.style.background = "none"
        n.style.webkitBackgroundClip = "border-box"
        n.style.backgroundClip = "border-box"
        var tc = PL.fxCanvas(Object.assign({}, e, {"h": Math.max(e.h or 0, n.offsetHeight or 0)}), {})
        tc.className = "fxov"
        n.appendChild(tc)
    if (((((e.type == "text") and e.kd) and PL.warpOn) and PL.warpOn(e)) and window.KDText) and (not n.classList.contains("edit")):
        # Keydown text is made of web page parts, so a warped copy is drawn from its picture and the real words stay hidden underneath
        n.classList.add("warped")
        var kt = String(String(e.text).toUpperCase() if e.upper else e.text)
        var ev = e
        def _cbfi6g_45():
            return KDText.raster(kt, {"w": ev.w, "size": ev.size, "color": ev.color, "font": PL.fontStack(ev.font), "bold": ev.bold, "italic": ev.italic, "align": ev.align, "lh": ev.lh or 1.2, "scale": 2})
        def _cbfi6g_46(r):
            if (not n.isConnected) or n.classList.contains("edit"):
                return
            m = {}
            m[ev.id] = r
            old = n.querySelector(".fxov")
            if old:
                old.remove()
            kc = PL.fxCanvas(Object.assign({}, ev, {"h": Math.max(ev.h or 0, r.h or 0)}), m)
            kc.className = "fxov"
            n.appendChild(kc)
        def _cbfi6g_47():
            pass
        KDText.ready().then(_cbfi6g_45).then(_cbfi6g_46).catch(_cbfi6g_47)
    if ((e.type != "text") and PL.hasFxs) and PL.hasFxs(e):
        var imgs = {}
        var ci = (PL.imgCache and (e.type == "image")) and PL.imgCache[e.img]
        if (ci and ci.im) and ci.im.complete:
            imgs[e.id] = ci.im
        if (e.type == "shape") or imgs[e.id]:
            n.innerHTML = ""
            n.appendChild(PL.fxCanvas(e, imgs))
    if (PL.bgDom and PL.bgOn) and PL.bgOn(e):
        PL.bgDom(n, e)
    return n
def drawPage():
    p = pg()
    box = $("els")
    box.textContent = ""
    nodes = {}
    b = p.bg or {"t": "solid", "c": "#fff"}
    $("page").style.background = PL.cssGrad(b, p.w, p.h) if (b.t == "grad") else b.c
    document.body.classList.toggle("wb", not (not p.wb))
    document.body.classList.toggle("sl", not (not p.sl))
    wkEl = $("work")
    if p.wb:
        wkEl.style.backgroundColor = (b.c1 or "#1d1d22") if (b.t == "grad") else b.c
        $("page").style.background = "transparent"
    else:
        wkEl.style.backgroundColor = ""
    def _cbfi6g_48(e):
        n = paintEl(el("div"), e)
        box.appendChild(n)
        nodes[e.id] = n
    p.els.forEach(_cbfi6g_48)
    def _cbfi6g_49(e):
        return e.type == "adjust"
    if PL.adjDom and p.els.some(_cbfi6g_49):
        PL.adjDom(p, box, nodes)
    elif PL.isoDom:
        PL.isoDom(p, box, nodes)
    measure()
    layoutPage()
def measure():
    p = pg()
    def _cbfi6g_50(e):
        if (e.type == "text") and nodes[e.id]:
            var h = nodes[e.id].offsetHeight
            if h and (Math.abs(h - e.h) > 0.5):
                e.h = h
    p.els.forEach(_cbfi6g_50)
def layoutPage():
    p = pg()
    pageEl = $("page")
    pageEl.style.width = p.w + "px"
    pageEl.style.height = p.h + "px"
    pageEl.style.transform = ((((("translate(" + PAD) + "px,") + PAD) + "px) scale(") + Z) + ")"
    pageEl.style.left = "0"
    pageEl.style.top = "0"
    h = $("holder")
    h.style.width = ((p.w * Z) + (PAD * 2)) + "px"
    h.style.height = ((p.h * Z) + (PAD * 2)) + "px"
    $("zoom").value = Math.round(Z * 100)
    $("zv").textContent = ((+(Z * 100).toFixed(1)) if (Z < 0.1) else Math.round(Z * 100)) + "%"
    o = $("over")
    o.style.cssText = ((((((("left:" + PAD) + "px;top:") + PAD) + "px;width:") + (p.w * Z)) + "px;height:") + (p.h * Z)) + "px"
def setZoom(z):
    s = $("scroll")
    p = pg()
    cx = ((s.scrollLeft + (s.clientWidth / 2)) - PAD) / Z
    cy = ((s.scrollTop + (s.clientHeight / 2)) - PAD) / Z
    Z = clamp(z, 0.01, 4)
    layoutPage()
    s.scrollLeft = ((cx * Z) + PAD) - (s.clientWidth / 2)
    s.scrollTop = ((cy * Z) + PAD) - (s.clientHeight / 2)
    drawSel()
def wbFit():
    def _cbfi6g_51(e):
        return (e.type != "adjust") and (not e.hidden)
    s = $("scroll")
    p = pg()
    els = p.els.filter(_cbfi6g_51)
    x1 = 1e9
    y1 = 1e9
    x2 = -1e9
    y2 = -1e9
    def _cbfi6g_52(e):
        x1 = Math.min(x1, e.x)
        y1 = Math.min(y1, e.y)
        x2 = Math.max(x2, e.x + e.w)
        y2 = Math.max(y2, e.y + e.h)
    els.forEach(_cbfi6g_52)
    if not els.length:
        x1 = (p.w / 2) - 600
        x2 = (p.w / 2) + 600
        y1 = (p.h / 2) - 350
        y2 = (p.h / 2) + 350
        Z = 1
    else:
        Z = clamp(Math.min((s.clientWidth - 140) / Math.max(1, x2 - x1), (s.clientHeight - 140) / Math.max(1, y2 - y1)), 0.01, 1.5)
    layoutPage()
    s.scrollLeft = (PAD + (((x1 + x2) / 2) * Z)) - (s.clientWidth / 2)
    s.scrollTop = (PAD + (((y1 + y2) / 2) * Z)) - (s.clientHeight / 2)
    drawSel()
def fit():
    s = $("scroll")
    p = pg()
    if p.wb:
        wbFit()
        return
    Z = clamp(Math.min((s.clientWidth - 90) / p.w, (s.clientHeight - 90) / p.h), 0.01, 2)
    layoutPage()
    s.scrollLeft = Math.max(0, PAD - ((s.clientWidth - (p.w * Z)) / 2))
    s.scrollTop = Math.max(0, PAD - ((s.clientHeight - (p.h * Z)) / 2))
    drawSel()
# ---------- selection box and handles ----------
def bboxOf(list):
    x0 = 1e9
    y0 = 1e9
    x1 = -1e9
    y1 = -1e9
    def _cbfi6g_53(e):
        cx = e.x + (e.w / 2)
        cy = e.y + (e.h / 2)
        a = rad(e.rot or 0)
        cs = Math.abs(Math.cos(a))
        sn = Math.abs(Math.sin(a))
        hw = ((e.w * cs) + (e.h * sn)) / 2
        hh = ((e.w * sn) + (e.h * cs)) / 2
        x0 = Math.min(x0, cx - hw)
        y0 = Math.min(y0, cy - hh)
        x1 = Math.max(x1, cx + hw)
        y1 = Math.max(y1, cy + hh)
    list.forEach(_cbfi6g_53)
    return {"x": x0, "y": y0, "w": x1 - x0, "h": y1 - y0}
# the four corner radii of a shape, whatever way they are stored
def radiiOf(e):
    if Array.isArray(e.radius):
        def _cbfi6g_54(i):
            return (+e.radius[i]) or 0
        return [0, 1, 2, 3].map(_cbfi6g_54)
    v = ((Math.min(e.w, e.h) * 0.22) if ((e.shape == "round") or (e.shape == "squircle")) else 0) if (e.radius == None) else e.radius
    return [v, v, v, v]
def startRadius(ev, k):
    e = selEls()[0]
    if not e:
        return
    m = (Math.min(e.w, e.h) / 2) / (1.52866483 if (e.shape == "squircle") else 1)
    a = rad(e.rot or 0)
    c = Math.cos(a)
    s = Math.sin(a)
    cx = e.x + (e.w / 2)
    cy = e.y + (e.h / 2)
    fx = (-1) if e.flipX else 1
    fy = (-1) if e.flipY else 1
    base = radiiOf(e)
    def _cbfi6g_55(mv):
        p = pt(mv)
        dx = p.x - cx
        dy = p.y - cy
        lx = (((dx * c) + (dy * s)) * fx) + (e.w / 2)
        ly = ((((-dx) * s) + (dy * c)) * fy) + (e.h / 2)
        ix = lx if ((k == 0) or (k == 3)) else (e.w - lx)
        iy = ly if (k < 2) else (e.h - ly)
        r = Math.round(Math.max(0, Math.min(m, (ix + iy) / 2)) * 10) / 10
        if mv.ctrlKey or mv.metaKey:
            var arr = e.radius.slice() if Array.isArray(e.radius) else base.slice()
            arr[k] = r
            e.radius = arr
        else:
            e.radius = r
        drawPage()
        drawSel()
        if (typeof(drawBar)) == "function":
            drawBar()
    def _cbfi6g_56():
        commit()
    drag(_cbfi6g_55, _cbfi6g_56)
def drawSel():
    o = $("over")
    def _cbfi6g_57(n):
        n.remove()
    [].slice.call(o.querySelectorAll(".sel,.hov,.marq,.gedit")).forEach(_cbfi6g_57)
    def _cbfi6g_58(e):
        return not e.hidden
    list = selEls().filter(_cbfi6g_58)
    if not list.length:
        return
    s = el("div", "sel")
    single = list.length == 1
    e0 = list[0]
    if single:
        s.style.cssText = ((((((((("left:" + (e0.x * Z)) + "px;top:") + (e0.y * Z)) + "px;width:") + (e0.w * Z)) + "px;height:") + (e0.h * Z)) + "px;transform:rotate(") + (e0.rot or 0)) + "deg)"
    else:
        var b = bboxOf(list)
        s.classList.add("multi")
        s.style.cssText = ((((((("left:" + (b.x * Z)) + "px;top:") + (b.y * Z)) + "px;width:") + (b.w * Z)) + "px;height:") + (b.h * Z)) + "px"
    if single and (not e0.locked):
        var H = {"nw": [0, 0], "n": [50, 0], "ne": [100, 0], "e": [100, 50], "se": [100, 100], "s": [50, 100], "sw": [0, 100], "w": [0, 50]}
        def _cbfi6g_59(k):
            if (e0.type == "text") and ((k == "n") or (k == "s")):
                return
            h = el("div", "h")
            h.dataset.h = k
            h.style.left = H[k][0] + "%"
            h.style.top = H[k][1] + "%"
            h.style.cursor = (("nwse" if ((k == "nw") or (k == "se")) else "nesw") if (k.length == 2) else ("ns" if ((k == "n") or (k == "s")) else "ew")) + "-resize"
            s.appendChild(h)
        Object.keys(H).forEach(_cbfi6g_59)
        s.appendChild(el("div", "stem"))
        var r = el("div", "h rot", ico("redo"))
        r.dataset.h = "rot"
        r.style.left = "50%"
        r.style.top = "-22px"
        r.style.background = "#fff"
        r.style.color = "#7c5cff"
        s.appendChild(r)
        s.appendChild(el("div", "tag", (Math.round(e0.w) + " x ") + Math.round(e0.h)))
        # round dots in the corners: drag to round all four, hold Ctrl (or Cmd) to round only the one you grab
        if regex("^(rect|round|squircle)$", "").test(e0.shape) and (not e0.open):
            var rs0 = radiiOf(e0)
            cfor var ck = 0; ck < 4; ck += 1:
                var cd = el("div", "cr")
                cd.dataset.cr = ck
                cd.title = "Drag to round the corners. Hold Ctrl to round just this one."
                var rin = Math.max(rs0[ck], 12 / Z)
                cd.style.left = ((rin if ((ck == 0) or (ck == 3)) else (e0.w - rin)) * Z) + "px"
                cd.style.top = ((rin if (ck < 2) else (e0.h - rin)) * Z) + "px"
                s.appendChild(cd)
    def _cbfi6g_60(x):
        return not x.locked
    if (not single) and list.some(_cbfi6g_60):
        var HM = {"nw": [0, 0], "n": [50, 0], "ne": [100, 0], "e": [100, 50], "se": [100, 100], "s": [50, 100], "sw": [0, 100], "w": [0, 50]}
        def _cbfi6g_61(k):
            h = el("div", "h")
            h.dataset.h = k
            h.style.left = HM[k][0] + "%"
            h.style.top = HM[k][1] + "%"
            h.style.cursor = (("nwse" if ((k == "nw") or (k == "se")) else "nesw") if (k.length == 2) else ("ns" if ((k == "n") or (k == "s")) else "ew")) + "-resize"
            s.appendChild(h)
        Object.keys(HM).forEach(_cbfi6g_61)
        var bb = bboxOf(list)
        s.appendChild(el("div", "tag", (Math.round(bb.w) + " x ") + Math.round(bb.h)))
    o.appendChild(s)
    drawGradNodes()
# resizing several things at once (grouped ones too): the whole selection is scaled like one picture
def startResizeMulti(ev, h, list):
    def _cbfi6g_62(e):
        return (not e.locked) and (not e.hidden)
    list = list.filter(_cbfi6g_62)
    if not list.length:
        return
    def _cbfi6g_63(e):
        return {"e": e, "x": e.x, "y": e.y, "w": e.w, "h": e.h, "size": e.size, "cx": e.x + (e.w / 2), "cy": e.y + (e.h / 2)}
    b0 = bboxOf(list)
    p0 = pt(ev)
    corner = h.length == 2
    var snap = list.map(_cbfi6g_63)
    def _cbfi6g_64(m):
        p1 = pt(m)
        dx = p1.x - p0.x
        dy = p1.y - p0.y
        L = b0.x
        R = b0.x + b0.w
        T = b0.y
        B = b0.y + b0.h
        alt = m.altKey
        prop = corner or m.shiftKey
        bcx = b0.x + (b0.w / 2)
        bcy = b0.y + (b0.h / 2)
        if h.indexOf("e") >= 0:
            R += dx
            if alt:
                L -= dx
        if h.indexOf("w") >= 0:
            L += dx
            if alt:
                R -= dx
        if h.indexOf("s") >= 0:
            B += dy
            if alt:
                T -= dy
        if h.indexOf("n") >= 0:
            T += dy
            if alt:
                B -= dy
        if (R - L) < 24:
            if alt:
                L = bcx - 12
                R = bcx + 12
            elif h.indexOf("e") >= 0:
                R = L + 24
            else:
                L = R - 24
        if (B - T) < 24:
            if alt:
                T = bcy - 12
                B = bcy + 12
            elif h.indexOf("s") >= 0:
                B = T + 24
            else:
                T = B - 24
        if prop:
            var k = Math.max((R - L) / b0.w, (B - T) / b0.h) if corner else (((R - L) / b0.w) if ((h == "e") or (h == "w")) else ((B - T) / b0.h))
            if (not isFinite(k)) or (k <= 0):
                k = 0.05
            var nw = b0.w * k
            var nh = b0.h * k
            if alt:
                L = bcx - (nw / 2)
                R = bcx + (nw / 2)
                T = bcy - (nh / 2)
                B = bcy + (nh / 2)
            else:
                if h.indexOf("e") >= 0:
                    R = L + nw
                elif h.indexOf("w") >= 0:
                    L = R - nw
                else:
                    L = bcx - (nw / 2)
                    R = bcx + (nw / 2)
                if h.indexOf("s") >= 0:
                    B = T + nh
                elif h.indexOf("n") >= 0:
                    T = B - nh
                else:
                    T = bcy - (nh / 2)
                    B = bcy + (nh / 2)
        sx = (R - L) / b0.w
        sy = (B - T) / b0.h
        def _cbfi6g_65(s):
            e = s.e
            ncx = L + ((s.cx - b0.x) * sx)
            ncy = T + ((s.cy - b0.y) * sy)
            e.w = Math.max(4, s.w * sx)
            if e.type == "text":
                e.size = Math.max(6, +(s.size * (sx if prop else 1)).toFixed(1))
                e.x = ncx - (e.w / 2)
                e.y = T + ((s.y - b0.y) * sy)
            else:
                e.h = Math.max(4, s.h * sy)
                e.x = ncx - (e.w / 2)
                e.y = ncy - (e.h / 2)
            redrawOne(e)
        snap.forEach(_cbfi6g_65)
        measure()
        drawSel()
    def _cbfi6g_66():
        commit()
        drawBar()
    drag(_cbfi6g_64, _cbfi6g_66)
# the pink snap lines: shown only while something is being dragged. They are wiped when the drag ends for any reason (a lost pointer, a key press, a redraw, or just time passing with no drag).
dragging = False
guideT = 0
def guidesShow(lines):
    g = $("guides")
    g.textContent = ""
    clearTimeout(guideT)
    def _cbfi6g_67(l):
        if (l[0] == "gx") or (l[0] == "gy"):
            gapMark(g, l)
            return
        d = el("div", "gl " + l[0])
        d.style["left" if (l[0] == "v") else "top"] = l[1] + "px"
        d.style["width" if (l[0] == "v") else "height"] = (1.5 / Z) + "px"
        g.appendChild(d)
    lines.forEach(_cbfi6g_67)
    if lines.length:
        def _cbfi6g_68():
            if not dragging:
                guidesShow([])
        guideT = setTimeout(_cbfi6g_68, 900)
# an equal-gap marker: a pink bar with a tick at each end and the size of the gap in the middle. l = ['gx', from, to, y] (a gap along x) or ['gy', from, to, x]
def gapMark(g, l):
    hz = l[0] == "gx"
    w = 1.5 / Z
    tk = 9 / Z
    a = Math.min(l[1], l[2])
    len = Math.abs(l[2] - l[1])
    bar = el("div", "gl gapbar")
    bar.style.cssText = ((((((("left:" + (a if hz else l[3])) + "px;top:") + (l[3] if hz else a)) + "px;width:") + (len if hz else w)) + "px;height:") + (w if hz else len)) + "px;"
    def _cbfi6g_69(o):
        t = el("div", "gl gaptick")
        t.style.cssText = (((((((("left:" + ((a + o) - (w / 2))) + "px;top:") + ((l[3] - (tk / 2)) + (w / 2))) + "px;width:") + w) + "px;height:") + tk) + "px;") if hz else (((((((("left:" + ((l[3] - (tk / 2)) + (w / 2))) + "px;top:") + ((a + o) - (w / 2))) + "px;width:") + tk) + "px;height:") + w) + "px;")
        g.appendChild(t)
    [0, len].forEach(_cbfi6g_69)
    lab = el("div", "gaplab")
    lab.textContent = String(Math.round(len))
    lab.style.cssText = ((((((((((("left:" + ((a + (len / 2)) if hz else l[3])) + "px;top:") + (l[3] if hz else (a + (len / 2)))) + "px;font-size:") + (11 / Z)) + "px;padding:") + (1 / Z)) + "px ") + (5 / Z)) + "px;border-radius:") + (8 / Z)) + "px;"
    g.appendChild(bar)
    g.appendChild(lab)
# snapping to equal gaps: the box you drag lands so the space next to it is the same as a space already between two other shapes (or so the spaces on both sides of it match)
def gapSnap(others, b, thr, hz):
    lo = "x" if hz else "y"
    sz = "w" if hz else "h"
    ol = "y" if hz else "x"
    os = "h" if hz else "w"
    m0 = b[lo]
    mo0 = b[ol]
    mo1 = b[ol] + b[os]
    def _cbfi6g_70(o):
        return ((o[ol] < mo1) and ((o[ol] + o[os]) > mo0)) and (o[sz] > 0)
    def _cbfi6g_71(o):
        return {"a": o[lo], "z": o[lo] + o[sz], "c": o[ol] + (o[os] / 2)}
    def _cbfi6g_72(p, q):
        return p.a - q.a
    list = others.filter(_cbfi6g_70).map(_cbfi6g_71).sort(_cbfi6g_72)
    def _cbfi6g_73(p, q):
        return (p + q) / 2
    best = None
    mc = (mo0 + mo1) / 2
    mid = _cbfi6g_73
    def cand(pos, marks):
        d = pos - m0
        if (Math.abs(d) < thr) and ((not best) or (Math.abs(d) < Math.abs(best.d))):
            best = {"d": d, "marks": marks}
    cfor var i = 0; (i + 1) < list.length; i += 1:
        var A = list[i]
        var B = list[i + 1]
        var g = B.a - A.z
        var pc = mid(A.c, B.c)
        if g < 1:
            continue
        cand(B.z + g, [[A.z, B.a, pc], [B.z, B.z + g, mid(B.c, mc)]])
        cand((A.a - g) - b[sz], [[A.a - g, A.a, mid(A.c, mc)], [A.z, B.a, pc]])
        if g >= b[sz]:
            var ps = A.z + ((g - b[sz]) / 2)
            cand(ps, [[A.z, ps, mid(A.c, mc)], [ps + b[sz], B.a, mid(B.c, mc)]])
    if not best:
        return None
    def _cbfi6g_74(m):
        return ["gx" if hz else "gy", m[0], m[1], m[2]]
    return {"d": best.d, "lines": best.marks.map(_cbfi6g_74)}
def _cbfi6g_75(t):
    def _cbfi6g_76():
        if (t == "pointerdown") or (not dragging):
            guidesShow([])
        elif ((t == "pointerup") or (t == "pointercancel")) or (t == "blur"):
            def _cbfi6g_77():
                dragging = False
                guidesShow([])
            setTimeout(_cbfi6g_77, 0)
    window.addEventListener(t, _cbfi6g_76, True)
["pointerup", "pointercancel", "blur", "keydown", "pointerdown"].forEach(_cbfi6g_75)
# ---------- pointer work: move, resize, rotate, marquee ----------
def pt(ev):
    r = $("page").getBoundingClientRect()
    return {"x": (ev.clientX - r.left) / Z, "y": (ev.clientY - r.top) / Z}
def drag(onMove, onEnd):
    dragging = True
    def _cbfi6g_78(e):
        onMove(e)
    def _cbfi6g_79(e):
        dragging = False
        document.removeEventListener("pointermove", mv, True)
        document.removeEventListener("pointerup", up, True)
        document.removeEventListener("pointercancel", up, True)
        try:
            if onEnd:
                onEnd(e)
        finally:
            guidesShow([])
    mv = _cbfi6g_78
    up = _cbfi6g_79
    document.addEventListener("pointermove", mv, True)
    document.addEventListener("pointerup", up, True)
    document.addEventListener("pointercancel", up, True)
# the corner points of an element in page coordinates (path nodes for paths, box corners for everything else)
def _cbfi6g_80(e):
    r = ((e.rot or 0) * Math.PI) / 180
    c = Math.cos(r)
    s = Math.sin(r)
    fx = (-1) if e.flipX else 1
    fy = (-1) if e.flipY else 1
    cx = e.x + (e.w / 2)
    cy = e.y + (e.h / 2)
    def _cbfi6g_81(n):
        return [(n[0] * e.w) - (e.w / 2), (n[1] * e.h) - (e.h / 2)]
    L = e.pn.map(_cbfi6g_81) if (((e.type == "shape") and e.pn) and (not e.subs)) else [[(-e.w) / 2, (-e.h) / 2], [e.w / 2, (-e.h) / 2], [e.w / 2, e.h / 2], [(-e.w) / 2, e.h / 2]]
    def _cbfi6g_82(q):
        x = q[0] * fx
        y = q[1] * fy
        return [(cx + (x * c)) - (y * s), (cy + (x * s)) + (y * c)]
    return L.map(_cbfi6g_82)
PL.vertsOf = _cbfi6g_80
def snapMove(list, dx, dy, start):
    if window.PallyNoSnap:
        return [dx, dy]
    # corner to corner first: a point of what you drag lands exactly on a point of another shape, so two shapes meet with no gap
    pgx = pg()
    thrP = 8 / Z
    mineV = []
    theirV = []
    def _cbfi6g_83(e):
        def _cbfi6g_84(q):
            mineV.push(q)
        PL.vertsOf(e).forEach(_cbfi6g_84)
    list.forEach(_cbfi6g_83)
    def _cbfi6g_85(o):
        if ((sel.indexOf(o.id) >= 0) or o.hidden) or (o.type == "adjust"):
            return
        def _cbfi6g_86(q):
            theirV.push(q)
        PL.vertsOf(o).forEach(_cbfi6g_86)
    pgx.els.forEach(_cbfi6g_85)
    bestP = None
    def _cbfi6g_87(m):
        def _cbfi6g_88(t):
            ex = t[0] - (m[0] + dx)
            ey = t[1] - (m[1] + dy)
            d = Math.hypot(ex, ey)
            if (d < thrP) and ((not bestP) or (d < bestP.d)):
                bestP = {"d": d, "ex": ex, "ey": ey, "t": t}
        theirV.forEach(_cbfi6g_88)
    mineV.forEach(_cbfi6g_87)
    if bestP:
        guidesShow([["v", bestP.t[0]], ["h", bestP.t[1]]])
        return [dx + bestP.ex, dy + bestP.ey]
    p = pg()
    thr = 6 / Z
    b = {"x": start.x + dx, "y": start.y + dy, "w": start.w, "h": start.h}
    xs = []
    ys = []
    lines = []
    xs.push(0, p.w / 2, p.w)
    ys.push(0, p.h / 2, p.h)
    def _cbfi6g_89(o):
        if (sel.indexOf(o.id) >= 0) or o.hidden:
            return
        xs.push(o.x, o.x + (o.w / 2), o.x + o.w)
        ys.push(o.y, o.y + (o.h / 2), o.y + o.h)
    p.els.forEach(_cbfi6g_89)
    mine = [b.x, b.x + (b.w / 2), b.x + b.w]
    mineY = [b.y, b.y + (b.h / 2), b.y + b.h]
    bx = None
    by = None
    def _cbfi6g_90(m):
        def _cbfi6g_91(t):
            d = t - m
            if (Math.abs(d) < thr) and ((bx == None) or (Math.abs(d) < Math.abs(bx.d))):
                bx = {"d": d, "t": t}
        xs.forEach(_cbfi6g_91)
    mine.forEach(_cbfi6g_90)
    def _cbfi6g_92(m):
        def _cbfi6g_93(t):
            d = t - m
            if (Math.abs(d) < thr) and ((by == None) or (Math.abs(d) < Math.abs(by.d))):
                by = {"d": d, "t": t}
        ys.forEach(_cbfi6g_93)
    mineY.forEach(_cbfi6g_92)
    if bx:
        dx += bx.d
        lines.push(["v", bx.t])
    if by:
        dy += by.d
        lines.push(["h", by.t])
    def _cbfi6g_94(o):
        return ((sel.indexOf(o.id) < 0) and (not o.hidden)) and (o.type != "adjust")
    others = p.els.filter(_cbfi6g_94)
    gb = {"x": start.x + dx, "y": start.y + dy, "w": start.w, "h": start.h}
    if not bx:
        var gx = gapSnap(others, gb, thr, True)
        if gx:
            dx += gx.d
            gb.x += gx.d
            def _cbfi6g_95(l):
                lines.push(l)
            gx.lines.forEach(_cbfi6g_95)
    if not by:
        var gy = gapSnap(others, gb, thr, False)
        if gy:
            dy += gy.d
            def _cbfi6g_96(l):
                lines.push(l)
            gy.lines.forEach(_cbfi6g_96)
    guidesShow(lines)
    return [dx, dy]
def startMove(ev, hit):
    def _cbfi6g_97(e):
        return (not e.locked) and (not e.lockPos)
    list = selEls().filter(_cbfi6g_97)
    if not list.length:
        return
    def _cbfi6g_98(e):
        return [e.id, e.x, e.y]
    p0 = pt(ev)
    starts = list.map(_cbfi6g_98)
    b0 = bboxOf(list)
    moved = False
    def _cbfi6g_99(m):
        p1 = pt(m)
        dx = p1.x - p0.x
        dy = p1.y - p0.y
        if (not moved) and ((Math.abs(dx) + Math.abs(dy)) < (3 / Z)):
            return
        moved = True
        s = [dx, dy] if m.altKey else snapMove(list, dx, dy, b0)
        def _cbfi6g_100(st):
            e = E(st[0])
            e.x = st[1] + s[0]
            e.y = st[2] + s[1]
            n = nodes[e.id]
            if n:
                n.style.left = e.x + "px"
                n.style.top = e.y + "px"
        starts.forEach(_cbfi6g_100)
        drawSel()
    def _cbfi6g_101():
        guidesShow([])
        if moved:
            commit()
    drag(_cbfi6g_99, _cbfi6g_101)
def startResize(ev, h, e):
    s = {"x": e.x, "y": e.y, "w": e.w, "h": e.h, "rot": e.rot or 0, "size": e.size}
    c0 = {"x": s.x + (s.w / 2), "y": s.y + (s.h / 2)}
    a = rad(s.rot)
    ca = Math.cos(a)
    sa = Math.sin(a)
    p0 = pt(ev)
    corner = h.length == 2
    def _cbfi6g_102(m):
        alt = m.altKey
        ratio = ((corner and (e.type != "shape")) and (e.type != "chip")) or m.shiftKey
        p1 = pt(m)
        dx = p1.x - p0.x
        dy = p1.y - p0.y
        lx = (dx * ca) + (dy * sa)
        ly = ((-dx) * sa) + (dy * ca)
        L = (-s.w) / 2
        R = s.w / 2
        T = (-s.h) / 2
        B = s.h / 2
        if h.indexOf("e") >= 0:
            R += lx
            if alt:
                L -= lx
        if h.indexOf("w") >= 0:
            L += lx
            if alt:
                R -= lx
        if h.indexOf("s") >= 0:
            B += ly
            if alt:
                T -= ly
        if h.indexOf("n") >= 0:
            T += ly
            if alt:
                B -= ly
        mn = 24 if (e.type == "text") else 12
        if (R - L) < mn:
            if alt:
                L = (-mn) / 2
                R = mn / 2
            elif h.indexOf("e") >= 0:
                R = L + mn
            else:
                L = R - mn
        if (e.type != "text") and ((B - T) < 12):
            if alt:
                T = -6
                B = 6
            elif h.indexOf("s") >= 0:
                B = T + 12
            else:
                T = B - 12
        if (ratio and (e.type != "text")) or (ratio and corner):
            var k = Math.max((R - L) / s.w, (B - T) / s.h) if corner else (((R - L) / s.w) if ((h == "e") or (h == "w")) else ((B - T) / s.h))
            if (not isFinite(k)) or (k <= 0):
                k = 0.05
            var nw = s.w * k
            var nh = s.h * k
            if alt:
                L = (-nw) / 2
                R = nw / 2
                T = (-nh) / 2
                B = nh / 2
            else:
                if h.indexOf("e") >= 0:
                    R = L + nw
                elif h.indexOf("w") >= 0:
                    L = R - nw
                else:
                    L = (-nw) / 2
                    R = nw / 2
                if h.indexOf("s") >= 0:
                    B = T + nh
                elif h.indexOf("n") >= 0:
                    T = B - nh
                else:
                    T = (-nh) / 2
                    B = nh / 2
        nw2 = R - L
        nh2 = B - T
        cx = (L + R) / 2
        cy = (T + B) / 2
        gx = (c0.x + (cx * ca)) - (cy * sa)
        gy = (c0.y + (cx * sa)) + (cy * ca)
        e.w = nw2
        e.x = gx - (nw2 / 2)
        if e.type == "text":
            if corner:
                e.size = Math.max(6, +((s.size * nw2) / s.w).toFixed(1))
        else:
            e.h = nh2
            e.y = gy - (nh2 / 2)
        if e.type == "text":
            e.y = s.y
            if h.indexOf("n") >= 0:
                e.y = s.y
        redrawOne(e)
        if e.type == "text":
            measure()
        drawSel()
    def _cbfi6g_103():
        commit()
    drag(_cbfi6g_102, _cbfi6g_103)
def startRotate(ev, e):
    c = {"x": e.x + (e.w / 2), "y": e.y + (e.h / 2)}
    def _cbfi6g_104(m):
        p = pt(m)
        ang = ((Math.atan2(p.y - c.y, p.x - c.x) * 180) / Math.PI) + 90
        if m.shiftKey:
            ang = Math.round(ang / 15) * 15
        else:
            var r = Math.round(ang / 45) * 45
            if Math.abs(ang - r) < 3:
                ang = r
        e.rot = (((Math.round(ang * 10) / 10) % 360) + 360) % 360
        if e.rot > 180:
            e.rot -= 360
        redrawOne(e)
        drawSel()
    def _cbfi6g_105():
        commit()
        drawBar()
    drag(_cbfi6g_104, _cbfi6g_105)
def redrawOne(e):
    old = nodes[e.id]
    if not old:
        return
    n = paintEl(el("div"), e)
    old.replaceWith(n)
    nodes[e.id] = n
def startMarquee(ev):
    p0 = pt(ev)
    box = el("div", "marq")
    $("over").appendChild(box)
    add = ev.shiftKey
    base = sel.slice() if add else []
    moved = False
    if not add:
        sel = []
        drawSel()
        drawBar()
        renderLayers()
    def _cbfi6g_106(m):
        p1 = pt(m)
        x = Math.min(p0.x, p1.x)
        y = Math.min(p0.y, p1.y)
        w = Math.abs(p1.x - p0.x)
        h = Math.abs(p1.y - p0.y)
        if (w + h) > 3:
            moved = True
        box.style.cssText = ((((((("left:" + (x * Z)) + "px;top:") + (y * Z)) + "px;width:") + (w * Z)) + "px;height:") + (h * Z)) + "px"
        def _cbfi6g_107(e):
            b = bboxOf([e])
            return ((((not e.hidden) and (b.x < (x + w))) and ((b.x + b.w) > x)) and (b.y < (y + h))) and ((b.y + b.h) > y)
        def _cbfi6g_108(e):
            return e.id
        sel = base.concat(pg().els.filter(_cbfi6g_107).map(_cbfi6g_108))
        drawSelOnly()
    def _cbfi6g_109():
        box.remove()
        drawSel()
        drawBar()
        renderLayers()
    drag(_cbfi6g_106, _cbfi6g_109)
def drawSelOnly():
    m = $("over").querySelector(".marq")
    drawSel()
    if m:
        $("over").appendChild(m)
hitCtx = None
def strokeHit(ev):
    p = pg()
    q = pt(ev)
    tol = 4 / Z
    if not hitCtx:
        hitCtx = document.createElement("canvas").getContext("2d")
    cfor var i = p.els.length - 1; i >= 0; i -= 1:
        var e = p.els[i]
        if ((e.hidden or (e.type != "shape")) or (not e.stroke)) or (not (e.sw > 0)):
            continue
        var r = ((e.rot or 0) * Math.PI) / 180
        var c = Math.cos(r)
        var s = Math.sin(r)
        var dx = q.x - (e.x + (e.w / 2))
        var dy = q.y - (e.y + (e.h / 2))
        var lx = (((dx * c) + (dy * s)) * ((-1) if e.flipX else 1)) + (e.w / 2)
        var ly = ((((-dx) * s) + (dy * c)) * ((-1) if e.flipY else 1)) + (e.h / 2)
        if (((lx < (((-e.sw) * 2) - 12)) or (ly < (((-e.sw) * 2) - 12))) or (lx > ((e.w + (e.sw * 2)) + 12))) or (ly > ((e.h + (e.sw * 2)) + 12)):
            continue
        var path
        try:
            path = new Path2D(PL.shapeD(e))
        except Exception as x:
            continue
        hitCtx.lineWidth = (e.sw if (e.open or (not e.fill)) else (e.sw * 2)) + (tol * 2)
        hitCtx.lineJoin = "round"
        hitCtx.lineCap = "round"
        if hitCtx.isPointInStroke(path, lx, ly):
            return e
    return None
# pressing on the page
def _cbfi6g_110(ev):
    if ev.button != 0:
        return
    t = ev.target
    if t.closest(".edit"):
        return
    crh = t.closest(".cr")
    if crh and (selEls().length == 1):
        ev.preventDefault()
        startRadius(ev, +crh.dataset.cr)
        return
    h = t.closest(".h")
    if h and (selEls().length > 1):
        ev.preventDefault()
        startResizeMulti(ev, h.dataset.h, selEls())
        return
    if h:
        var e = selEls()[0]
        if not e:
            return
        ev.preventDefault()
        if h.dataset.h == "rot":
            startRotate(ev, e)
        else:
            startResize(ev, h.dataset.h, e)
        return
    n = t.closest(".el")
    # a stroke counts as part of the shape: if the press lands on an outline (even outside the box), that shape is picked, unless something above it is under the pointer
    sh = strokeHit(ev)
    if sh and nodes[sh.id]:
        def _cbfi6g_111(x):
            return x.id
        var ni = pg().els.map(_cbfi6g_111).indexOf(n.dataset.id) if n else (-1)
        var si = pg().els.indexOf(sh)
        if (not n) or (si > ni):
            n = nodes[sh.id]
    if n and (not n.isConnected):
        n = nodes[n.dataset.id]
    # the page was just redrawn because typing ended
    if n:
        var id = n.dataset.id
        var gi = [id] if ev.altKey else grpIds(id)
        if ev.shiftKey:
            def _cbfi6g_112(x):
                return gi.indexOf(x) < 0
            def _cbfi6g_113(x):
                return sel.indexOf(x) < 0
            sel = sel.filter(_cbfi6g_112) if (sel.indexOf(id) >= 0) else sel.concat(gi.filter(_cbfi6g_113))
        elif sel.indexOf(id) < 0:
            sel = gi
        ev.preventDefault()
        drawSel()
        drawBar()
        renderLayers()
        if sel.indexOf(id) >= 0:
            startMove(ev, n)
        return
    ev.preventDefault()
    startMarquee(ev)
$("scroll").addEventListener("pointerdown", _cbfi6g_110)
def _cbfi6g_114(ev):
    n = ev.target.closest(".el.txt")
    if not n:
        return
    e = E(n.dataset.id)
    if (not e) or e.locked:
        return
    sel = [e.id]
    drawSel()
    n.classList.add("edit")
    ov = n.querySelector(".fxov")
    if ov:
        ov.remove()
        n.style.webkitTextFillColor = ""
        n.style.color = e.color if (e.color and ((typeof(e.color)) == "string")) else ""
    if e.kd:
        n.textContent = e.text
    try:
        n.contentEditable = "plaintext-only"
    except Exception as x:
        pass
    if n.contentEditable != "plaintext-only":
        n.contentEditable = "true"
    n.focus()
    r = document.createRange()
    r.selectNodeContents(n)
    s = getSelection()
    s.removeAllRanges()
    s.addRange(r)
    def _cbfi6g_115():
        if over:
            return
        over = True
        n.removeEventListener("blur", done)
        document.removeEventListener("pointerdown", away, True)
        e.text = n.innerText.replace(regex("\\n$", ""), "") or " "
        n.classList.remove("edit")
        n.contentEditable = "false"
        getSelection().removeAllRanges()
        commit()
        drawPage()
        drawSel()
        renderLayers()
    over = False
    done = _cbfi6g_115
    # a press anywhere else ends the typing. It cannot wait for the browser to move the focus, because the page keeps the press to itself (preventDefault)
    def _cbfi6g_116(p):
        if n.contains(p.target):
            return
        n.blur()
        done()
    away = _cbfi6g_116
    document.addEventListener("pointerdown", away, True)
    n.addEventListener("blur", done)
    def _cbfi6g_117(k):
        if k.key == "Escape":
            k.stopPropagation()
            n.blur()
    n.addEventListener("keydown", _cbfi6g_117)
$("scroll").addEventListener("dblclick", _cbfi6g_114)
def _cbfi6g_118(ev):
    if ev.ctrlKey or ev.metaKey:
        ev.preventDefault()
        setZoom(Z * (1.1 if (ev.deltaY < 0) else (1 / 1.1)))
$("scroll").addEventListener("wheel", _cbfi6g_118, {"passive": False})
def _cbfi6g_119(ev):
    n = ev.target.closest(".el")
    if not n:
        return
    ev.preventDefault()
    id = n.dataset.id
    if sel.indexOf(id) < 0:
        sel = [id]
        drawSel()
        drawBar()
    menuAt(ev.clientX, ev.clientY, elementMenu())
$("scroll").addEventListener("contextmenu", _cbfi6g_119)
# ---------- editing actions ----------
def addEl(e, keepPos):
    p = pg()
    if not keepPos:
        if p.wb:
            var sc = $("scroll")
            e.x = Math.round((((sc.scrollLeft + (sc.clientWidth / 2)) - PAD) / Z) - (e.w / 2))
            e.y = Math.round((((sc.scrollTop + (sc.clientHeight / 2)) - PAD) / Z) - (e.h / 2))
        else:
            e.x = Math.round((p.w / 2) - (e.w / 2))
            e.y = Math.round((p.h / 2) - (e.h / 2))
    p.els.push(e)
    sel = [e.id]
    drawPage()
    drawSel()
    drawBar()
    renderLayers()
    commit()
    return e
def _cbfi6g_120():
    return 1000 if pg().wb else Math.min(pg().w, pg().h)
U = _cbfi6g_120
def addText(kind):
    u = U()
    o = {"heading": [u * 0.11, True, "Add a heading"], "sub": [u * 0.06, True, "Add a subheading"], "body": [u * 0.035, False, "Add a little bit of body text"]}[kind]
    e = PL.T.text(o[2], 0, 0, Math.min(1e9 if pg().wb else (pg().w * 0.8), u * 0.9), Math.round(o[0]), {"bold": o[1], "color": contrastInk()})
    e.h = e.size * 1.3
    return addEl(e)
def contrastInk():
    b = pg().bg or {}
    c = b.c1 if (b.t == "grad") else (b.c or "#fff")
    m = regex("^#([0-9a-f]{6})$", "i").exec(c)
    if not m:
        return "#14161f"
    v = parseInt(m[1], 16)
    l = ((0.299 * (v >> 16)) + (0.587 * ((v >> 8) & 255))) + (0.114 * (v & 255))
    return "#ffffff" if (l < 140) else "#14161f"
def addShape(shape, fill):
    u = U()
    w = (u * 0.4) if (shape == "line") else (u * 0.28)
    h = Math.max(4, u * 0.01) if (shape == "line") else (u * 0.28)
    return addEl(PL.T.shape(shape, 0, 0, Math.round(w), Math.round(h), fill or "#ff8a1f", {}))
def addEmoji(ch):
    u = U()
    e = PL.T.text(ch, 0, 0, u * 0.2, Math.round(u * 0.16), {"font": "Inter", "align": "center"})
    e.h = e.size * 1.3
    return addEl(e)
def addImage(src, w0, h0, at):
    id = PL.uid()
    IMG[id] = src
    uploads.push(id)
    u = U()
    k = Math.min((u * 0.7) / Math.max(w0, h0), 1)
    w = Math.round(w0 * k)
    h = Math.round(h0 * k)
    e = {"id": PL.uid(), "type": "image", "img": id, "x": 0, "y": 0, "w": w, "h": h, "rot": 0, "opacity": 1, "radius": 0, "filter": None}
    if at:
        e.x = Math.round(at.x - (w / 2))
        e.y = Math.round(at.y - (h / 2))
    PL.loadImg(id, src)
    addEl(e, not (not at))
def readImage(file, at):
    def _cbfi6g_121(ok):
        fr = new FileReader()
        def _cbfi6g_122():
            im = new Image()
            def _cbfi6g_123():
                max = 1800
                k = Math.min(1, max / Math.max(im.width, im.height))
                src = fr.result
                if (k < 1) or (file.size > 1500000):
                    var c = document.createElement("canvas")
                    c.width = Math.round(im.width * k)
                    c.height = Math.round(im.height * k)
                    c.getContext("2d").drawImage(im, 0, 0, c.width, c.height)
                    src = c.toDataURL("image/png" if regex("png|gif|svg", "").test(file.type) else "image/jpeg", 0.88)
                addImage(src, im.width * k, im.height * k, at)
                ok()
            im.onload = _cbfi6g_123
            im.onerror = ok
            im.src = fr.result
        fr.onload = _cbfi6g_122
        fr.readAsDataURL(file)
    return new Promise(_cbfi6g_121)
def setProps(props, quiet):
    def _cbfi6g_124(e):
        def _cbfi6g_125(k):
            e[k] = props[k]
        Object.keys(props).forEach(_cbfi6g_125)
        redrawOne(e)
    selEls().forEach(_cbfi6g_124)
    measure()
    drawSel()
    if not quiet:
        commit()
def del_():
    ids = sel.slice()
    def _cbfi6g_126(e):
        return (ids.indexOf(e.id) < 0) or e.locked
    pg().els = pg().els.filter(_cbfi6g_126)
    sel = []
    drawPage()
    drawSel()
    drawBar()
    renderLayers()
    commit()
def dup():
    out = []
    made = []
    def _cbfi6g_127(e):
        c = JSON.parse(JSON.stringify(e))
        c.id = PL.uid()
        c.x += 24
        c.y += 24
        made.push(c)
        pg().els.push(c)
        out.push(c.id)
    selEls().forEach(_cbfi6g_127)
    remapGroups(made)
    sel = out
    drawPage()
    drawSel()
    drawBar()
    renderLayers()
    commit()
def copy():
    def _cbfi6g_128(e):
        return JSON.parse(JSON.stringify(e))
    clip = selEls().map(_cbfi6g_128)
    if clip.length:
        toast("Copied!")
def paste():
    if not clip.length:
        return
    out = []
    made = []
    def _cbfi6g_129(e):
        c = JSON.parse(JSON.stringify(e))
        c.id = PL.uid()
        c.x += 24
        c.y += 24
        made.push(c)
        pg().els.push(c)
        out.push(c.id)
    clip.forEach(_cbfi6g_129)
    remapGroups(made)
    def _cbfi6g_130(e):
        c = JSON.parse(JSON.stringify(e))
        c.x += 24
        c.y += 24
        return c
    clip = clip.map(_cbfi6g_130)
    sel = out
    drawPage()
    drawSel()
    drawBar()
    renderLayers()
    commit()
# Paste style (Cmd/Ctrl+Shift+V): the look of the copied object goes onto the selected ones, with the same shadow and effect distances and directions
# (the numbers are copied as they are) and the same gradient placement (gradients are measured in fractions of the box, so they land the same way on the new object)
# a gradient keeps its real size (never shrunk to fit) and, on pieces that touch the copied object, its place on the page: its line is worked out in pixels from the copied object, then measured again against the new object
# (fractions of the box that may sit outside it), so the pieces of a logo that get the same style still share one gradient across the whole logo
def carryGrad(g, src, d):
    c = JSON.parse(JSON.stringify(g))
    if ((((((not g) or ((typeof(g)) != "object")) or (g.kind == "pattern")) or (not (src.w > 0))) or (not (src.h > 0))) or (not (d.w > 0))) or (not (d.h > 0)):
        return c
    # touching or overlapping the copied object (parts of one logo): the gradient stays at its place on the page.
    # far away from it: the gradient keeps its full size and is centered on the new object, so it never ends up shrunk, stretched or out of sight
    over = (((d.x < (src.x + src.w)) and ((d.x + d.w) > src.x)) and (d.y < (src.y + src.h))) and ((d.y + d.h) > src.y)
    def to(x, y):
        return [((x + src.x) - d.x) / d.w, ((y + src.y) - d.y) / d.h] if over else [((x - (src.w / 2)) + (d.w / 2)) / d.w, ((y - (src.h / 2)) + (d.h / 2)) / d.h]
    if g.kind == "radial":
        var G = PL.radialGeo(g, src.w, src.h)
        c.p0 = to(G.cx, G.cy)
        c.p1 = to(G.cx + (Math.cos(G.ang) * G.R), G.cy + (Math.sin(G.ang) * G.R))
    else:
        var l = PL.gradLine(g.a, src.w, src.h, g)
        c.p0 = to(l[0], l[1])
        c.p1 = to(l[2], l[3])
    return c
STYLE_KEYS = ["stroke", "sw", "dash", "opacity", "blend", "shadow", "fxs", "blur", "fx"]
def pasteStyle():
    src = clip[0]
    if not src:
        toast("Copy something first, then select what should get its style!")
        return
    def _cbfi6g_131(e):
        return not e.locked
    list = selEls().filter(_cbfi6g_131)
    if not list.length:
        toast("Select something to paste the style onto!")
        return
    look = src.color if (src.type == "text") else src.fill
    def _cbfi6g_132(d):
        if d.id == src.id:
            return
        key = "color" if (d.type == "text") else ("fill" if (d.type == "shape") else None)
        if key and (look != None):
            d[key] = carryGrad(look, src, d)
        elif (key and (look == None)) and (d.type == "shape"):
            d.fill = None
        def _cbfi6g_133(k):
            if (d.type == "text") and (((k == "stroke") or (k == "sw")) or (k == "dash")):
                return
            if src[k] == undefined:
                del d[k]
            else:
                d[k] = carryGrad(src[k], src, d) if (k == "stroke") else JSON.parse(JSON.stringify(src[k]))
        STYLE_KEYS.forEach(_cbfi6g_133)
        if (d.type == "text") and (src.type == "text"):
            def _cbfi6g_134(k):
                if src[k] != undefined:
                    d[k] = src[k]
            ["font", "bold", "italic", "underline", "align", "lh", "ls"].forEach(_cbfi6g_134)
        if ((d.type == "image") and (src.type == "image")) and (src.photo != undefined):
            d.photo = JSON.parse(JSON.stringify(src.photo))
    list.forEach(_cbfi6g_132)
    drawPage()
    drawSel()
    drawBar()
    renderLayers()
    commit()
    toast("Style pasted!")
def order(how):
    p = pg()
    list = selEls()
    if not list.length:
        return
    def _cbfi6g_135(e):
        return e.id
    ids = list.map(_cbfi6g_135)
    if how == "front":
        def _cbfi6g_136(e):
            return ids.indexOf(e.id) < 0
        p.els = p.els.filter(_cbfi6g_136).concat(list)
    elif how == "back":
        def _cbfi6g_137(e):
            return ids.indexOf(e.id) < 0
        p.els = list.concat(p.els.filter(_cbfi6g_137))
    else:
        var arr = p.els
        cfor var i = (arr.length - 2) if (how == "up") else 1; (i >= 0) if (how == "up") else (i < arr.length); i += (-1) if (how == "up") else 1:
            var j = i + (1 if (how == "up") else (-1))
            if (ids.indexOf(arr[i].id) >= 0) and (ids.indexOf(arr[j].id) < 0):
                var t = arr[i]
                arr[i] = arr[j]
                arr[j] = t
    drawPage()
    drawSel()
    renderLayers()
    commit()
def alignTo(how):
    p = pg()
    list = selEls()
    if not list.length:
        return
    b = bboxOf(list) if (list.length > 1) else {"x": 0, "y": 0, "w": p.w, "h": p.h}
    if list.length == 1:
        b = {"x": 0, "y": 0, "w": p.w, "h": p.h}
    def _cbfi6g_138(e):
        if how == "l":
            e.x = b.x
        if how == "c":
            e.x = b.x + ((b.w - e.w) / 2)
        if how == "r":
            e.x = (b.x + b.w) - e.w
        if how == "t":
            e.y = b.y
        if how == "m":
            e.y = b.y + ((b.h - e.h) / 2)
        if how == "b":
            e.y = (b.y + b.h) - e.h
    list.forEach(_cbfi6g_138)
    drawPage()
    drawSel()
    commit()
def toggleLock():
    l = selEls()
    def _cbfi6g_139(e):
        return e.locked
    to = not l.every(_cbfi6g_139)
    def _cbfi6g_140(e):
        e.locked = to
    l.forEach(_cbfi6g_140)
    drawPage()
    drawSel()
    drawBar()
    renderLayers()
    commit()
# ---------- menus and popovers ----------
openMenu = None
def closeMenu():
    closeColorPop()
    if openMenu:
        openMenu.remove()
        openMenu = None
        document.removeEventListener("pointerdown", outside, True)
def outside(e):
    if (openMenu and (not openMenu.contains(e.target))) and (not (e.target.closest and e.target.closest(".dlg-back, .cpkpop, .gedit"))):
        closeMenu()
        if gradEdit:
            gradEdit = None
            drawGradNodes()
def showMenu(m, x, y):
    closeMenu()
    document.body.appendChild(m)
    r = m.getBoundingClientRect()
    m.style.left = clamp(x, 8, (innerWidth - r.width) - 8) + "px"
    m.style.top = clamp(y, 8, (innerHeight - r.height) - 8) + "px"
    openMenu = m
    def _cbfi6g_141():
        document.addEventListener("pointerdown", outside, True)
    setTimeout(_cbfi6g_141, 0)
def menuAt(x, y, items):
    m = el("div", "menu")
    def _cbfi6g_142(it):
        if it == "-":
            m.appendChild(el("hr"))
            return
        if it.sub:
            m.appendChild(el("div", "sub", esc(it.sub)))
            return
        b = el("button", "", (((ico(it.icon) if it.icon else "") + "<span>") + esc(it.label)) + "</span>")
        b.type = "button"
        def _cbfi6g_143():
            closeMenu()
            it.run()
        b.addEventListener("click", _cbfi6g_143)
        m.appendChild(b)
    items.forEach(_cbfi6g_142)
    showMenu(m, x, y)
def menuFor(btn, items):
    r = btn.getBoundingClientRect()
    menuAt(r.left, r.bottom + 6, items)
def popFor(btn, build):
    m = el("div", "menu pop")
    build(m)
    r = btn.getBoundingClientRect()
    showMenu(m, r.left, r.bottom + 6)
    return m
def elementMenu():
    def _cbfi6g_144():
        order("front")
    def _cbfi6g_145():
        order("back")
    return [{"label": "Copy", "icon": "copy", "run": copy}, {"label": "Paste style (Cmd/Ctrl+Shift+V)", "icon": "copy", "run": pasteStyle}, {"label": "Duplicate", "icon": "copy", "run": dup}, "-", {"label": "Bring to front", "icon": "front", "run": _cbfi6g_144}, {"label": "Send to back", "icon": "back", "run": _cbfi6g_145}, "-", {"label": "Lock or unlock", "icon": "lock", "run": toggleLock}, {"label": "Delete", "icon": "trash", "run": del_}]
def slider(m, label, min, max, step, val, on, fmt):
    r = el("div", "row", ("<label>" + label) + "</label>")
    i = el("input")
    o = el("output")
    i.type = "range"
    i.min = min
    i.max = max
    i.step = step
    i.value = val
    o.textContent = fmt(+val) if fmt else val
    def _cbfi6g_146():
        o.textContent = fmt(+i.value) if fmt else i.value
        on(+i.value, False)
    i.addEventListener("input", _cbfi6g_146)
    def _cbfi6g_147():
        on(+i.value, True)
    i.addEventListener("change", _cbfi6g_147)
    r.append(i, o)
    m.appendChild(r)
    return i
# ---------- the bar above the page ----------
def grp():
    g = el("div", "grp")
    $("bar").appendChild(g)
    return g
def ibtn(g, icon, title, fn, on):
    b = el("button", "ib" + (" on" if on else ""), ico(icon))
    b.type = "button"
    b.title = title
    def _cbfi6g_148(e):
        fn(b, e)
    b.addEventListener("click", _cbfi6g_148)
    g.appendChild(b)
    return b
def docColors():
    o = {}
    def _cbfi6g_149(p):
        if p.bg and p.bg.c:
            o[p.bg.c] = 1
        def _cbfi6g_150(e):
            def _cbfi6g_151(c):
                if ((typeof(c)) == "string") and regex("^#[0-9a-f]{6}([0-9a-f]{2})?$", "i").test(c):
                    o[c.toLowerCase()] = 1
                elif c and ((typeof(c)) == "object"):
                    if c.c1:
                        o[c.c1] = 1
                    if c.c2:
                        o[c.c2] = 1
            [e.color, e.fill, e.stroke].forEach(_cbfi6g_151)
            if e.fx and e.fx.c:
                o[e.fx.c] = 1
        p.els.forEach(_cbfi6g_150)
    doc.pages.forEach(_cbfi6g_149)
    return Object.keys(o).slice(0, 16)
def pickerFor(box, val, fn):
    if window.PallyPicker:
        PallyPicker.build(box, val if regex("^#[0-9a-f]{6}([0-9a-f]{2})?$", "i").test(val) else "#000000", fn, {"doc": docColors(), "palette": PL.COLORS})
# the custom color picker is a small popover next to the swatch (it keeps any open menu open and scrolls when the screen is short)
colorPopEl = None
colorPopOff = None
def closeColorPop():
    if colorPopEl:
        colorPopEl.remove()
        colorPopEl = None
    if colorPopOff:
        colorPopOff()
        colorPopOff = None
def colorDialog(val, fn, title, anchor):
    closeColorPop()
    cur = val if regex("^#[0-9a-f]{6}([0-9a-f]{2})?$", "i").test(val) else "#000000"
    m = el("div", "menu pop cpkpop")
    wrap = el("div", "cpkwrap")
    m.appendChild(el("div", "cpktitle", esc(title or "Color")))
    m.appendChild(wrap)
    pickerFor(wrap, cur, fn)
    document.body.appendChild(m)
    colorPopEl = m
    m.style.maxHeight = (innerHeight - 16) + "px"
    r = anchor.getBoundingClientRect() if anchor else {"left": innerWidth / 2, "right": innerWidth / 2, "top": 80, "bottom": 80}
    w = m.offsetWidth
    h = m.offsetHeight
    x = (r.right + 10) if (((r.right + 10) + w) <= (innerWidth - 8)) else (((r.left - 10) - w) if (((r.left - 10) - w) >= 8) else clamp(r.left, 8, (innerWidth - w) - 8))
    y = clamp(r.top - 8, 8, Math.max(8, (innerHeight - h) - 8))
    if ((x < r.right) and ((x + w) > r.left)) and (((r.bottom + 8) + h) <= innerHeight):
        x = clamp(r.left, 8, (innerWidth - w) - 8)
        y = r.bottom + 8
    m.style.left = x + "px"
    m.style.top = y + "px"
    def _cbfi6g_152(e):
        if (not m.contains(e.target)) and (not (anchor and anchor.contains(e.target))):
            closeColorPop()
    def _cbfi6g_153(e):
        if e.key == "Escape":
            closeColorPop()
    out = _cbfi6g_152
    esc2 = _cbfi6g_153
    def _cbfi6g_154():
        document.addEventListener("pointerdown", out, True)
        document.addEventListener("keydown", esc2, True)
    setTimeout(_cbfi6g_154, 0)
    def _cbfi6g_155():
        document.removeEventListener("pointerdown", out, True)
        document.removeEventListener("keydown", esc2, True)
    colorPopOff = _cbfi6g_155
    return m
# a color swatch that opens the picker popup
def colorIn(g, val, fn, title):
    b = el("button", "cswatch")
    b.type = "button"
    b.title = title or "Color"
    b.setAttribute("aria-label", title or "Color")
    b.style.background = PallyPicker.paint(val if regex("^#[0-9a-f]{6}([0-9a-f]{2})?$", "i").test(val) else "#000000") if window.PallyPicker else val
    b.dataset.v = val
    def _cbfi6g_156():
        if colorPopEl and (colorPopEl._for == b):
            closeColorPop()
            return
        closeMenu()
        def _cbfi6g_157(v, ok):
            b.dataset.v = v
            b.style.background = PallyPicker.paint(v)
            fn(v, ok)
        pm = colorDialog(b.dataset.v, _cbfi6g_157, title, b)
        pm._for = b
    b.addEventListener("click", _cbfi6g_156)
    g.appendChild(b)
    return b
# a labelled color row for menus that hold several colors, it opens the same popup
def inlineColor(m, label, val, fn):
    r = el("div", "row", ("<label>" + label) + "</label>")
    b = el("button", "cswatch")
    b.type = "button"
    b.style.background = PallyPicker.paint(val) if window.PallyPicker else val
    b.dataset.v = val
    def _cbfi6g_158():
        if colorPopEl and (colorPopEl._for == b):
            closeColorPop()
            return
        def _cbfi6g_159(v, ok):
            b.dataset.v = v
            b.style.background = PallyPicker.paint(v) if window.PallyPicker else v
            fn(v, ok)
        pm = colorDialog(b.dataset.v, _cbfi6g_159, label, b)
        pm._for = b
    b.addEventListener("click", _cbfi6g_158)
    r.appendChild(b)
    m.appendChild(r)
    return b
def numIn(g, val, min, max, fn, title):
    i = el("input")
    i.type = "number"
    i.min = min
    i.max = max
    i.value = Math.round(val * 10) / 10
    i.title = title or ""
    def _cbfi6g_160():
        if i.value != "":
            fn(+i.value, False)
    i.addEventListener("input", _cbfi6g_160)
    def _cbfi6g_161():
        fn(clamp((+i.value) or min, min, max), True)
    i.addEventListener("change", _cbfi6g_161)
    g.appendChild(i)
    return i
# ---------- effects, groups and pages ----------
def fxMenu(m, list):
    def _cbfi6g_162(x):
        return x.type == list[0].type
    e = list[0]
    kind = list[0].type if list.every(_cbfi6g_162) else "mixed"
    def _cbfi6g_163():
        m.textContent = ""
        m.appendChild(el("h4", "", "Effects"))
        grid = el("div", "fxgrid")
        cur = (e.fx and e.fx.k) or "none"
        def _cbfi6g_164(k):
            P = PL.FX[k]
            if P.text and (kind != "text"):
                return
            b = el("button", "fxb" + (" on" if (cur == k) else ""))
            b.type = "button"
            pv = el("span", "fxp", "Ag" if (k == "none") else "Ag")
            if (kind == "text") or (kind == "mixed"):
                if k == "bg":
                    pv.style.cssText = PL.fxPreviewCss(k)
                else:
                    pv.style.cssText = PL.fxPreviewCss(k)
            elif k != "none":
                pv.innerHTML = "<span style=\"display:inline-block;width:26px;height:26px;border-radius:7px;background:#7c5cff\"></span>"
                var f = PL.fxFilters({"type": "shape", "fx": PL.fxMake(k), "blur": 0})
                pv.firstChild.style.filter = f.join(" ")
            b.appendChild(pv)
            b.appendChild(el("span", "", P.name))
            def _cbfi6g_165():
                setProps({"fx": PL.fxMake(k)})
                e = selEls()[0]
                draw()
            b.addEventListener("click", _cbfi6g_165)
            grid.appendChild(b)
        PL.fxOrder.forEach(_cbfi6g_164)
        m.appendChild(grid)
        fx = e.fx
        if fx:
            var sub = el("div", "fxsub")
            m.appendChild(sub)
            def _cbfi6g_166(key):
                def _cbfi6g_167(v, ok):
                    n = Object.assign({}, e.fx)
                    n[key] = v
                    setProps({"fx": n}, not ok)
                return _cbfi6g_167
            var upd = _cbfi6g_166
            if fx.c != None:
                inlineColor(sub, "Outline" if (fx.k == "splice") else ("Color 1" if (fx.k == "glitch") else "Color"), fx.c, upd("c"))
            if fx.c2 != None:
                inlineColor(sub, "Shadow" if (fx.k == "splice") else "Color 2", fx.c2, upd("c2"))
            if (fx.w != None) and (((fx.k == "outline") or (fx.k == "hollow")) or (fx.k == "splice")):
                slider(sub, "Thickness", 1, 20, 1, fx.w, upd("w"))
            if (fx.w != None) and ((fx.k == "shadow") or (fx.k == "lift")):
                def _cbfi6g_168(v, ok):
                    upd("w")(v / 100, ok)
                def _cbfi6g_169(v):
                    return v + "%"
                slider(sub, "Strength", 5, 100, 1, Math.round(fx.w * 100), _cbfi6g_168, _cbfi6g_169)
            if fx.d != None:
                slider(sub, "Distance", 1, 40, 1, fx.d, upd("d"))
            if fx.b != None:
                slider(sub, "Blur", 0, 60, 1, fx.b, upd("b"))
            if fx.r != None:
                slider(sub, "Corners", 0, 80, 1, fx.r, upd("r"))
        sub2 = el("div", "fxsub")
        m.appendChild(sub2)
        def _cbfi6g_170(v, ok):
            setProps({"blur": v}, not ok)
        slider(sub2, "Blur the whole thing", 0, 30, 1, e.blur or 0, _cbfi6g_170)
    draw = _cbfi6g_163
    draw()
# groups can sit inside groups: an element knows its innermost group (e.g), and the page keeps gp (group -> the group it is inside) and gn (names)
def _cbfi6g_171(p, e):
    out = []
    g = e and e.g
    gp = p.gp or {}
    n = 0
    js(r"""while (g && n++ < 50) { out.push(g); g = gp[g]; }""")
    return out
PL.gChain = _cbfi6g_171
def _cbfi6g_172(p, e, g):
    return PL.gChain(p, e).indexOf(g) >= 0
PL.gHas = _cbfi6g_172
def _cbfi6g_173(p, g):
    def _cbfi6g_174(x):
        return PL.gHas(p, x, g)
    return p.els.filter(_cbfi6g_174)
PL.gMembers = _cbfi6g_173
def _cbfi6g_175(p, e):
    c = PL.gChain(p, e)
    return c[c.length - 1] if c.length else None
PL.gOuter = _cbfi6g_175
# put the elements into a new group; things that are already in groups go in as whole groups, so the old groups stay inside the new one
def _cbfi6g_176(p, list):
    def _cbfi6g_177(e):
        return PL.gOuter(p, e)
    g = PL.uid()
    done = {}
    outers = list.map(_cbfi6g_177)
    p.gp = p.gp or {}
    # find every outer group first, so changing one does not change what the next one finds
    def _cbfi6g_178(e, i):
        o = outers[i]
        if not o:
            e.g = g
        elif not done[o]:
            done[o] = 1
            p.gp[o] = g
    list.forEach(_cbfi6g_178)
    return g
PL.groupEls = _cbfi6g_176
# take the outermost group of the picked things apart (their inner groups survive)
def _cbfi6g_179(p, list):
    p.gp = p.gp or {}
    gone = {}
    def _cbfi6g_180(e):
        o = PL.gOuter(p, e)
        if o:
            gone[o] = 1
    list.forEach(_cbfi6g_180)
    def _cbfi6g_181(o):
        up = p.gp[o]
        def _cbfi6g_182(x):
            if x.g == o:
                if up:
                    x.g = up
                else:
                    del x.g
        p.els.forEach(_cbfi6g_182)
        def _cbfi6g_183(k):
            if p.gp[k] == o:
                if up:
                    p.gp[k] = up
                else:
                    del p.gp[k]
        Object.keys(p.gp).forEach(_cbfi6g_183)
        del p.gp[o]
        if p.gn:
            del p.gn[o]
    Object.keys(gone).forEach(_cbfi6g_181)
    return Object.keys(gone).length
PL.ungroupEls = _cbfi6g_179
# keep every group's members next to each other in the stack (the group sits where its first member was)
def _cbfi6g_184(p):
    out = []
    placed = {}
    def _cbfi6g_185(e):
        o = PL.gOuter(p, e)
        if not o:
            out.push(e)
            return
        if placed[o]:
            return
        placed[o] = 1
        def _cbfi6g_186(x):
            if PL.gOuter(p, x) == o:
                out.push(x)
        p.els.forEach(_cbfi6g_186)
    p.els.forEach(_cbfi6g_185)
    p.els = out
PL.gNormalize = _cbfi6g_184
def grpIds(id):
    e = E(id)
    p = pg()
    if (not e) or (not e.g):
        return [id]
    o = PL.gOuter(p, e)
    def _cbfi6g_187(x):
        return x.id
    return PL.gMembers(p, o).map(_cbfi6g_187)
# a combined path (from Shape math) becomes one normal, editable path per outline
def releaseCompound():
    e = selEls()[0]
    if ((not e) or (e.shape != "compound")) or (not e.subs):
        return
    p = pg()
    at = p.els.indexOf(e)
    made = []
    def _cbfi6g_188(pn):
        c = JSON.parse(JSON.stringify(e))
        del c.subs
        c.id = PL.uid()
        c.shape = "path"
        c.pn = JSON.parse(JSON.stringify(pn))
        c.open = False
        made.push(c)
    e.subs.forEach(_cbfi6g_188)
    p.els.splice.apply(p.els, [at, 1].concat(made))
    def _cbfi6g_189(c):
        return c.id
    sel = made.map(_cbfi6g_189)
    renderAll()
    commit()
    toast("Released! Each outline is its own path now.")
def group():
    l = selEls()
    if l.length < 2:
        toast("Pick two or more things to group them!")
        return
    PL.groupEls(pg(), l)
    PL.gNormalize(pg())
    drawSel()
    drawBar()
    renderLayers()
    commit()
    toast("Grouped! Click one and they all move together.")
def ungroup():
    l = selEls()
    def _cbfi6g_190(e):
        return e.g
    if not l.some(_cbfi6g_190):
        return
    PL.ungroupEls(pg(), l)
    drawSel()
    drawBar()
    renderLayers()
    commit()
    toast("Ungrouped!")
# copies get their own groups, with the same nesting and names
# repair: a group that (through its parents) ends up inside itself would freeze the page, so cut such links (older saves may have them)
def _cbfi6g_191(p):
    gp = p.gp
    if not gp:
        return
    def _cbfi6g_192(k):
        g = k
        n = 0
        js(r"""while (g && n++ < 200) { g = gp[g]; if (g === k) { delete gp[k]; break; } }""")
        if n >= 200:
            del gp[k]
    Object.keys(gp).forEach(_cbfi6g_192)
PL.gRepair = _cbfi6g_191
def remapGroups(list):
    def _cbfi6g_193(g):
        if not map[g]:
            map[g] = PL.uid()
        return map[g]
    p = pg()
    map = {}
    mk = _cbfi6g_193
    p.gp = p.gp or {}
    p.gn = p.gn or {}
    PL.gRepair(p)
    def _cbfi6g_194(c):
        g = c.g
        n = 0
        js(r"""while (g && n++ < 100) { mk(g); g = p.gp[g]; }""")
        if c.g:
            c.g = map[c.g]
    list.forEach(_cbfi6g_194)
    def _cbfi6g_195(o):
        if p.gp[o] and map[p.gp[o]]:
            p.gp[map[o]] = map[p.gp[o]]
        if p.gn[o]:
            p.gn[map[o]] = p.gn[o] + " copy"
    Object.keys(map).forEach(_cbfi6g_195)
def dupPage(i):
    p = JSON.parse(JSON.stringify(doc.pages[i]))
    p.id = PL.uid()
    m = {}
    def _cbfi6g_196(e):
        e.sk = e.sk or e.id
        e.id = PL.uid()
        if e.g:
            m[e.g] = m[e.g] or PL.uid()
            e.g = m[e.g]
    p.els.forEach(_cbfi6g_196)
    if p.gp or p.gn:
        var gp2 = {}
        var gn2 = {}
        def _cbfi6g_197(k):
            m[k] = m[k] or PL.uid()
            m[p.gp[k]] = m[p.gp[k]] or PL.uid()
            gp2[m[k]] = m[p.gp[k]]
        Object.keys(p.gp or {}).forEach(_cbfi6g_197)
        def _cbfi6g_198(k):
            if m[k]:
                gn2[m[k]] = p.gn[k]
        Object.keys(p.gn or {}).forEach(_cbfi6g_198)
        p.gp = gp2
        p.gn = gn2
    doc.pages.splice(i + 1, 0, p)
    doc.cur = i + 1
    sel = []
    commitAll()
    toast("Page duplicated!")
def movePage(i, d):
    j = i + d
    if (j < 0) or (j >= doc.pages.length):
        return
    t = doc.pages[i]
    doc.pages[i] = doc.pages[j]
    doc.pages[j] = t
    doc.cur = j
    commitAll()
def drawBar():
    b = $("bar")
    b.textContent = ""
    list = selEls()
    e = list[0]
    if not list.length:
        var g0 = grp()
        g0.appendChild(el("span", "lab", "Background"))
        def _cbfi6g_199(v, c):
            pg().bg = {"t": "solid", "c": v}
            drawPage()
            if c:
                commit()
        colorIn(g0, (pg().bg or {}).c or "#ffffff", _cbfi6g_199, "Page color")
        var g1 = grp()
        g1.appendChild(el("span", "hint", ((pg().w + " x ") + pg().h) + " px. Click something to edit it, or add from the left."))
        return
    def _cbfi6g_200(x):
        return x.type == list[0].type
    kind = list[0].type if list.every(_cbfi6g_200) else "mixed"
    if kind == "text":
        var g = grp()
        var fs = el("select")
        def _cbfi6g_201(f):
            o = el("option", "", f[0])
            o.value = f[0]
            o.style.fontFamily = f[1]
            if f[0] == e.font:
                o.selected = True
            fs.appendChild(o)
        PL.FONTS.forEach(_cbfi6g_201)
        def _cbfi6g_202():
            setProps({"font": fs.value})
        fs.addEventListener("change", _cbfi6g_202)
        g.appendChild(fs)
        var fb = el("button", "btn sm", "Fonts…")
        fb.type = "button"
        fb.title = "Add your own fonts"
        def _cbfi6g_203():
            RadiiFonts.dialog()
        fb.addEventListener("click", _cbfi6g_203)
        g.appendChild(fb)
        def _cbfi6g_204(v, c):
            setProps({"size": v}, not c)
        numIn(g, e.size, 6, 600, _cbfi6g_204, "Font size")
        def _cbfi6g_205():
            on = not e.kd
            setProps({"kd": on})
            if on:
                toast("Keydown is on. Double-click the text and write Keydown!")
            drawBar()
        ibtn(g, "kd", "Keydown: write with Keydown tags, like **bold**, #R#highlight# or =B=gel=B=", _cbfi6g_205, not (not e.kd))
        var g2 = grp()
        def _cbfi6g_206(v, c):
            setProps({"color": v}, not c)
        colorIn(g2, e.color if ((typeof(e.color)) == "string") else "#000000", _cbfi6g_206, "Text color")
        def _cbfi6g_207():
            setProps({"bold": not e.bold})
            drawBar()
        ibtn(g2, "bold", "Bold", _cbfi6g_207, e.bold)
        def _cbfi6g_208():
            setProps({"italic": not e.italic})
            drawBar()
        ibtn(g2, "italic", "Italic", _cbfi6g_208, e.italic)
        def _cbfi6g_209():
            setProps({"underline": not e.underline})
            drawBar()
        ibtn(g2, "underline", "Underline", _cbfi6g_209, e.underline)
        def _cbfi6g_210():
            setProps({"upper": not e.upper})
            drawBar()
        ibtn(g2, "caps", "Capital letters", _cbfi6g_210, e.upper)
        var g3 = grp()
        def _cbfi6g_211(a):
            def _cbfi6g_212():
                setProps({"align": a[2]})
                drawBar()
            ibtn(g3, a[1], "Align " + a[2], _cbfi6g_212, e.align == a[2])
        [["l", "alignL", "left"], ["c", "alignC", "center"], ["r", "alignR", "right"]].forEach(_cbfi6g_211)
        def _cbfi6g_213(btn):
            def _cbfi6g_214(m):
                def _cbfi6g_215(v, c):
                    setProps({"ls": v}, not c)
                slider(m, "Letters", -10, 40, 0.5, e.ls or 0, _cbfi6g_215)
                def _cbfi6g_216(v, c):
                    setProps({"lh": v}, not c)
                slider(m, "Lines", 0.7, 2.4, 0.05, e.lh or 1.2, _cbfi6g_216)
            popFor(btn, _cbfi6g_214)
        ibtn(g3, "sliders", "Spacing", _cbfi6g_213)
        def _cbfi6g_217(btn):
            def _cbfi6g_218(m):
                c = e.color if ((typeof(e.color)) == "object") else {"a": 90, "c1": "#7c5cff", "c2": "#00d4ff"}
                def _cbfi6g_219(v, ok):
                    setProps({"color": v}, not ok)
                gradRows(m, c, _cbfi6g_219, "color")
            popFor(btn, _cbfi6g_218)
        var gradT = _cbfi6g_217
        window.PallyGradPop = gradT
        # (the Properties panel has the same button and opens the same popup)
        ibtn(g3, "gradient", "Gradient text", gradT)
    if kind == "chip":
        var gch = grp()
        var dbtn = el("button", "btn pri", "Disassemble")
        dbtn.type = "button"
        dbtn.title = "Break this chip into pieces you can move and change"
        def _cbfi6g_220():
            if window.PallyChip:
                PallyChip.disassemble()
        dbtn.addEventListener("click", _cbfi6g_220)
        var ebtn = el("button", "btn", "Edit words")
        ebtn.type = "button"
        def _cbfi6g_221():
            if window.PallyChip:
                PallyChip.editText(ebtn)
        ebtn.addEventListener("click", _cbfi6g_221)
        var sbtn = el("button", "btn", "Change style")
        sbtn.type = "button"
        def _cbfi6g_222():
            if window.PallyChip:
                PallyChip.restyle()
        sbtn.addEventListener("click", _cbfi6g_222)
        gch.appendChild(dbtn)
        gch.appendChild(ebtn)
        gch.appendChild(sbtn)
    if kind == "shape":
        var g4 = grp()
        g4.appendChild(el("span", "lab", "Fill"))
        def _cbfi6g_223(v, c):
            setProps({"fill": v}, not c)
        colorIn(g4, e.fill if ((typeof(e.fill)) == "string") else ((e.fill and e.fill.c1) or "#7c5cff"), _cbfi6g_223, "Fill color")
        # no fill: turns the fill off (an outline-only shape) and back on with the color you had
        def _cbfi6g_224():
            def _cbfi6g_225(x):
                if x.fill:
                    x._fill0 = x.fill
                    x.fill = None
                    if (not x.stroke) or (not (x.sw > 0)):
                        x.stroke = x._fill0 if ((typeof(x._fill0)) == "string") else (x._fill0.c1 or "#14161f")
                        x.sw = Math.max(x.sw or 0, 4)
                else:
                    x.fill = x._fill0 or "#ff8a1f"
                redrawOne(x)
            selEls().forEach(_cbfi6g_225)
            measure()
            drawSel()
            drawBar()
            renderLayers()
            commit()
        ibtn(g4, "nofill", "No fill" if e.fill else "Put the fill back", _cbfi6g_224, not e.fill)
        def _cbfi6g_226(btn):
            def _cbfi6g_227(m):
                c = e.fill if (e.fill and ((typeof(e.fill)) == "object")) else {"a": 135, "c1": "#7c5cff", "c2": "#00d4ff"}
                def _cbfi6g_228(v, ok):
                    setProps({"fill": v}, not ok)
                gradRows(m, c, _cbfi6g_228, "fill")
            popFor(btn, _cbfi6g_227)
        var gradF = _cbfi6g_226
        window.PallyGradPop = gradF
        ibtn(g4, "gradient", "Gradient fill", gradF)
        var g5 = grp()
        g5.appendChild(el("span", "lab", "Outline"))
        def _cbfi6g_229(v, c):
            setProps({"stroke": v, "sw": e.sw or 4}, not c)
        colorIn(g5, e.stroke if ((typeof(e.stroke)) == "string") else ((e.stroke and e.stroke.c1) or "#14161f"), _cbfi6g_229, "Outline color")
        def _cbfi6g_230(btn):
            def _cbfi6g_231(m):
                c = e.stroke if (e.stroke and ((typeof(e.stroke)) == "object")) else {"a": 135, "c1": "#7c5cff", "c2": "#00d4ff"}
                def _cbfi6g_232(v, ok):
                    setProps({"stroke": v, "sw": e.sw or 6}, not ok)
                gradRows(m, c, _cbfi6g_232, "stroke")
            popFor(btn, _cbfi6g_231)
        ibtn(g5, "gradient", "Gradient outline", _cbfi6g_230)
        def _cbfi6g_233(v, c):
            setProps({"sw": v, "stroke": e.stroke or "#14161f"}, not c)
        numIn(g5, e.sw or 0, 0, 80, _cbfi6g_233, "Outline width")
        if ((e.shape == "rect") or (e.shape == "round")) or (e.shape == "squircle"):
            var g6 = grp()
            g6.appendChild(el("span", "lab", "Corners"))
            def _cbfi6g_234(v, c):
                setProps({"radius": v}, not c)
            numIn(g6, Math.max.apply(None, e.radius) if Array.isArray(e.radius) else ((0 if (e.shape == "rect") else Math.round(Math.min(e.w, e.h) * 0.22)) if (e.radius == None) else e.radius), 0, 1000, _cbfi6g_234, "Corner radius")
    if kind == "image":
        var g7 = grp()
        def _cbfi6g_235(btn):
            def _cbfi6g_236(m):
                f = Object.assign({"br": 100, "co": 100, "sa": 100, "gs": 0, "bl": 0, "se": 0}, e.filter or {})
                def _cbfi6g_237(k):
                    def _cbfi6g_238(v, c):
                        f[k] = v
                        setProps({"filter": Object.assign({}, f)}, not c)
                    return _cbfi6g_238
                set = _cbfi6g_237
                slider(m, "Brightness", 40, 180, 1, f.br, set("br"))
                slider(m, "Contrast", 40, 180, 1, f.co, set("co"))
                slider(m, "Color", 0, 220, 1, f.sa, set("sa"))
                slider(m, "Black and white", 0, 100, 1, f.gs, set("gs"))
                slider(m, "Warmth", 0, 100, 1, f.se, set("se"))
                slider(m, "Blur", 0, 20, 0.5, f.bl, set("bl"))
                rs = el("button", "btn sm", "Reset")
                def _cbfi6g_239():
                    setProps({"filter": None})
                    closeMenu()
                rs.addEventListener("click", _cbfi6g_239)
                m.appendChild(rs)
            popFor(btn, _cbfi6g_236)
        ibtn(g7, "sliders", "Picture filters", _cbfi6g_235)
        ibtn(g7, "cutout", "Remove background", removeBg)
        if e.orig:
            ibtn(g7, "restore", "Bring the original picture back", restoreOriginal)
        def _cbfi6g_240():
            setProps({"flipX": not e.flipX})
        ibtn(g7, "flipH", "Flip left to right", _cbfi6g_240)
        def _cbfi6g_241():
            setProps({"flipY": not e.flipY})
        ibtn(g7, "flipV", "Flip top to bottom", _cbfi6g_241)
        var g8 = grp()
        g8.appendChild(el("span", "lab", "Corners"))
        def _cbfi6g_242(v, c):
            setProps({"radius": v}, not c)
        numIn(g8, e.radius or 0, 0, 2000, _cbfi6g_242, "Corner radius")
    gc = grp()
    def _cbfi6g_243(btn):
        def _cbfi6g_244(m):
            def _cbfi6g_245(v, c):
                setProps({"opacity": v / 100}, not c)
            def _cbfi6g_246(v):
                return v + "%"
            slider(m, "Opacity", 0, 100, 1, Math.round((1 if (e.opacity == None) else e.opacity) * 100), _cbfi6g_245, _cbfi6g_246)
            sh = e.shadow or {"x": 0, "y": 8, "b": 20, "c": "rgba(0,0,0,.35)"}
            tog = el("label", "row", "<label style=\"width:auto\"><input type=\"checkbox\"> Shadow</label>")
            tog.querySelector("input").checked = not (not e.shadow)
            def _cbfi6g_247(ev):
                setProps({"shadow": sh if ev.target.checked else None})
            tog.querySelector("input").addEventListener("change", _cbfi6g_247)
            m.appendChild(tog)
            def _cbfi6g_248(v, c):
                sh.b = v
                setProps({"shadow": Object.assign({}, sh)}, not c)
            slider(m, "Blur", 0, 80, 1, sh.b, _cbfi6g_248)
            def _cbfi6g_249(v, c):
                sh.y = v
                sh.x = Math.round(v / 3)
                setProps({"shadow": Object.assign({}, sh)}, not c)
            slider(m, "Distance", 0, 60, 1, sh.y, _cbfi6g_249)
        popFor(btn, _cbfi6g_244)
    ibtn(gc, "opacity", "Transparency and shadow", _cbfi6g_243)
    def _cbfi6g_250(btn):
        rb = $("rail") and $("rail").querySelector("[title=Effects]")
        if rb:
            rb.click()
        else:
            def _cbfi6g_251(m):
                fxMenu(m, list)
            popFor(btn, _cbfi6g_251)
    ibtn(gc, "fx", "Effects: shadow, outline, glow, neon and more", _cbfi6g_250)
    def _cbfi6g_252(btn):
        def _cbfi6g_253(m):
            one = e if (list.length == 1) else Object.assign(bboxOf(list), {"rot": 0})
            def _cbfi6g_254(f):
                r = el("div", "row", ("<label>" + f[1]) + "</label>")
                i = el("input")
                i.type = "number"
                i.value = Math.round((one[f[0]] or 0) * 10) / 10
                def _cbfi6g_255():
                    if list.length == 1:
                        e[f[0]] = +i.value
                        if (e.type == "text") and (f[0] == "h"):
                            e.h = measureOf(e)
                        redrawOne(e)
                        measure()
                        drawSel()
                        commit()
                i.addEventListener("change", _cbfi6g_255)
                if ((list.length > 1) and (f[0] != "x")) and (f[0] != "y"):
                    i.disabled = True
                r.appendChild(i)
                m.appendChild(r)
            [["x", "X"], ["y", "Y"], ["w", "Width"], ["h", "Height"], ["rot", "Rotate"]].forEach(_cbfi6g_254)
        popFor(btn, _cbfi6g_253)
    ibtn(gc, "pos", "Position and size", _cbfi6g_252)
    def _cbfi6g_256(btn):
        def _cbfi6g_257():
            alignTo("l")
        def _cbfi6g_258():
            alignTo("c")
        def _cbfi6g_259():
            alignTo("r")
        def _cbfi6g_260():
            alignTo("t")
        def _cbfi6g_261():
            alignTo("m")
        def _cbfi6g_262():
            alignTo("b")
        menuFor(btn, [{"label": "Left", "icon": "alignL", "run": _cbfi6g_257}, {"label": "Center", "icon": "alignC", "run": _cbfi6g_258}, {"label": "Right", "icon": "alignR", "run": _cbfi6g_259}, "-", {"label": "Top", "icon": "up", "run": _cbfi6g_260}, {"label": "Middle", "icon": "pos", "run": _cbfi6g_261}, {"label": "Bottom", "icon": "down", "run": _cbfi6g_262}])
    ibtn(gc, "align", "Align to the page", _cbfi6g_256)
    def _cbfi6g_263(btn):
        def _cbfi6g_264():
            order("front")
        def _cbfi6g_265():
            order("up")
        def _cbfi6g_266():
            order("down")
        def _cbfi6g_267():
            order("back")
        menuFor(btn, [{"label": "Bring to front", "icon": "front", "run": _cbfi6g_264}, {"label": "Bring forward", "icon": "up", "run": _cbfi6g_265}, {"label": "Send backward", "icon": "down", "run": _cbfi6g_266}, {"label": "Send to back", "icon": "back", "run": _cbfi6g_267}])
    ibtn(gc, "layers", "Order", _cbfi6g_263)
    gd = grp()
    def _cbfi6g_268(x):
        return (x.type == "text") and (not x.kd)
    if list.some(_cbfi6g_268):
        def _cbfi6g_269():
            if window.PallyTextPath:
                def _cbfi6g_270(x):
                    return x.type == "text"
                PallyTextPath.convert(list.filter(_cbfi6g_270))
            else:
                toast("Text to path is not loaded.")
        ibtn(gd, "spline", "Turn the text into a path (the letters become the parts of one path)", _cbfi6g_269)
    if (list.length == 1) and (list[0].shape == "compound"):
        ibtn(gd, "ungroup", "Release the combined path into separate paths", releaseCompound)
    if list.length > 1:
        ibtn(gd, "group", "Group (Ctrl+G)", group)
    def _cbfi6g_271(x):
        return x.g
    if list.some(_cbfi6g_271):
        ibtn(gd, "ungroup", "Ungroup (Ctrl+Shift+G)", ungroup)
    ibtn(gd, "copy", "Duplicate (Ctrl+D)", dup)
    def _cbfi6g_272(x):
        return x.locked
    def _cbfi6g_273(x):
        return x.locked
    ibtn(gd, "lock" if list.every(_cbfi6g_272) else "unlock", "Lock", toggleLock, list.every(_cbfi6g_273))
    ibtn(gd, "trash", "Delete", del_)
# Remove background: the cut-out replaces the picture, and the original is kept so it can come back
def removeBg():
    def _cbfi6g_274(x):
        return x.type == "image"
    e = selEls().filter(_cbfi6g_274)[0]
    if not e:
        return
    if not window.PallyBG:
        toast("The background remover is not loaded.")
        return
    def _cbfi6g_275(url):
        id = PL.uid()
        IMG[id] = url
        PL.loadImg(id, url)
        keep = e.orig or e.img
        e.img = id
        e.orig = keep
        redrawOne(e)
        measure()
        drawSel()
        drawBar()
        commit()
        toast("Background removed! Use the arrow button to bring the original back.")
    PallyBG.open(imgSrc(e), _cbfi6g_275)
def restoreOriginal():
    def _cbfi6g_276(x):
        return (x.type == "image") and x.orig
    e = selEls().filter(_cbfi6g_276)[0]
    if not e:
        return
    e.img = e.orig
    e.orig = None
    redrawOne(e)
    measure()
    drawSel()
    drawBar()
    commit()
    toast("The original is back.")
def measureOf(e):
    n = nodes[e.id]
    return n.offsetHeight if n else e.h
# ---------- gradient stops: a list in the menu and nodes on the picture ----------
gradEdit = None
# { id, key }: the element and property ('fill', 'stroke', 'color') whose gradient shows its nodes on the picture
def gcopy(g):
    return JSON.parse(JSON.stringify(g))
def gnorm(g):
    if g and (g.kind == "pattern"):
        return g
    s = PL.gradStops(g)
    def _cbfi6g_277(x):
        return [x[0], x[1]]
    g.stops = s.map(_cbfi6g_277)
    g.c1 = s[0][1]
    g.c2 = s[s.length - 1][1]
    return g
def gline(g, e):
    l = PL.gradLine(g.a, e.w, e.h, g)
    return {"x0": l[0], "y0": l[1], "x1": l[2], "y1": l[3]}
def gensure(g, e):
    if (not g.p0) or (not g.p1):
        if g.kind == "radial":
            var G = PL.radialGeo({}, e.w, e.h)
            g.p0 = [G.cx / e.w, G.cy / e.h]
            g.p1 = [(G.cx + G.R) / e.w, G.cy / e.h]
        else:
            var l = PL.gradLine(g.a, e.w, e.h)
            g.p0 = [l[0] / e.w, l[1] / e.h]
            g.p1 = [l[2] / e.w, l[3] / e.h]
    return g
def gangle(g, e):
    l = gline(g, e)
    a = (Math.atan2(l.x1 - l.x0, -(l.y1 - l.y0)) * 180) / Math.PI
    return Math.round(((a % 360) + 360) % 360)
def toPage(e, lx, ly):
    a = rad(e.rot or 0)
    c = Math.cos(a)
    s = Math.sin(a)
    dx = lx - (e.w / 2)
    dy = ly - (e.h / 2)
    return {"x": ((e.x + (e.w / 2)) + (dx * c)) - (dy * s), "y": ((e.y + (e.h / 2)) + (dx * s)) + (dy * c)}
def toLocal(e, p):
    a = rad(e.rot or 0)
    c = Math.cos(a)
    s = Math.sin(a)
    dx = p.x - (e.x + (e.w / 2))
    dy = p.y - (e.y + (e.h / 2))
    return {"x": ((dx * c) + (dy * s)) + (e.w / 2), "y": (((-dx) * s) + (dy * c)) + (e.h / 2)}
def gcolorAt(g, t):
    st = PL.gradStops(g)
    i = 0
    while (i < (st.length - 2)) and (st[i + 1][0] < t):
        i += 1
    a = st[i]
    b = st[i + 1]
    k = 0 if (b[0] == a[0]) else clamp((t - a[0]) / (b[0] - a[0]), 0, 1)
    A = PallyPicker.hexToRgb(a[1]) or [0, 0, 0]
    B = PallyPicker.hexToRgb(b[1]) or [0, 0, 0]
    def _cbfi6g_278(n):
        return ("0" + Math.round(A[n] + ((B[n] - A[n]) * k)).toString(16)).slice(-2)
    return "#" + [0, 1, 2].map(_cbfi6g_278).join("")
def gapply(g, live):
    e = E(gradEdit.id)
    if not e:
        return
    o = {}
    o[gradEdit.key] = gcopy(g)
    if gradEdit.key == "stroke":
        o.sw = e.sw or 6
    setProps(o, live)
def drawGradNodes():
    o = $("over")
    def _cbfi6g_279(n):
        n.remove()
    [].slice.call(o.querySelectorAll(".gedit")).forEach(_cbfi6g_279)
    ge = gradEdit
    if not ge:
        return
    e = E(ge.id)
    if ((((not e) or (sel.length != 1)) or (sel[0] != e.id)) or e.hidden) or e.locked:
        return
    g = e[ge.key]
    if ((not g) or ((typeof(g)) != "object")) or (g.kind == "pattern"):
        return
    g = gcopy(g)
    gnorm(g)
    gensure(g, e)
    l = gline(g, e)
    A = toPage(e, l.x0, l.y0)
    B = toPage(e, l.x1, l.y1)
    box = el("div", "gedit")
    ns = "http://www.w3.org/2000/svg"
    svg = document.createElementNS(ns, "svg")
    svg.setAttribute("class", "gsvg")
    def _cbfi6g_280(cls, w):
        ln = document.createElementNS(ns, "line")
        ln.setAttribute("x1", A.x * Z)
        ln.setAttribute("y1", A.y * Z)
        ln.setAttribute("x2", B.x * Z)
        ln.setAttribute("y2", B.y * Z)
        ln.setAttribute("class", cls)
        if w:
            ln.setAttribute("stroke-width", w)
        svg.appendChild(ln)
        return ln
    mk = _cbfi6g_280
    radial = g.kind == "radial"
    rr = g.rr if (g.rr > 0) else 1
    bl = Math.hypot(B.x - A.x, B.y - A.y) or 1
    ux = (B.x - A.x) / bl
    uy = (B.y - A.y) / bl
    deg = (Math.atan2(B.y - A.y, B.x - A.x) * 180) / Math.PI
    if radial:
        def _cbfi6g_281(cls, w):
            en = document.createElementNS(ns, "ellipse")
            en.setAttribute("cx", A.x * Z)
            en.setAttribute("cy", A.y * Z)
            en.setAttribute("rx", bl * Z)
            en.setAttribute("ry", (bl * rr) * Z)
            en.setAttribute("transform", ((((("rotate(" + deg) + " ") + (A.x * Z)) + " ") + (A.y * Z)) + ")")
            en.setAttribute("class", cls)
            en.setAttribute("fill", "none")
            if w:
                en.setAttribute("stroke-width", w)
            svg.appendChild(en)
        var elp = _cbfi6g_281
        elp("gl-dark", 4)
        elp("gl-light", 2)
    mk("gl-dark", 4)
    mk("gl-light", 2)
    hit = mk("gl-hit", 18)
    box.appendChild(svg)
    if radial:
        var Pr = {"x": A.x - ((uy * bl) * rr), "y": A.y + ((ux * bl) * rr)}
        var rn = el("div", "gn gr")
        rn.style.left = (Pr.x * Z) + "px"
        rn.style.top = (Pr.y * Z) + "px"
        rn.title = "Drag to make the circle taller or flatter"
        def _cbfi6g_282(ev):
            ev.preventDefault()
            ev.stopPropagation()
            w = gcopy(g)
            def _cbfi6g_283(m):
                p1 = pt(m)
                dd = Math.abs(((p1.x - A.x) * (-uy)) + ((p1.y - A.y) * ux))
                w.rr = +clamp(dd / bl, 0.05, 6).toFixed(3)
                if Math.abs(w.rr - 1) < 0.03:
                    w.rr = 1
                gapply(w, True)
            def _cbfi6g_284():
                gapply(w, False)
                if gradRefresh:
                    gradRefresh()
            drag(_cbfi6g_283, _cbfi6g_284)
        rn.addEventListener("pointerdown", _cbfi6g_282)
        box.appendChild(rn)
    def _cbfi6g_285(ev):
        ev.preventDefault()
        ev.stopPropagation()
        w = gcopy(g)
        p = toLocal(e, pt(ev))
        var ux = l.x1 - l.x0
        var uy = l.y1 - l.y0
        t = clamp((((p.x - l.x0) * ux) + ((p.y - l.y0) * uy)) / (((ux * ux) + (uy * uy)) or 1), 0.03, 0.97)
        col = gcolorAt(w, t)
        at = 0
        while (at < w.stops.length) and (w.stops[at][0] < t):
            at += 1
        w.stops.splice(at, 0, [+t.toFixed(3), col])
        gnorm(w)
        gapply(w, False)
    hit.addEventListener("pointerdown", _cbfi6g_285)
    def _cbfi6g_286(s, i):
        P = {"x": A.x + ((B.x - A.x) * s[0]), "y": A.y + ((B.y - A.y) * s[0])}
        end = (i == 0) or (i == (g.stops.length - 1))
        n = el("div", "gn" + (" end" if end else ""))
        n.style.left = (P.x * Z) + "px"
        n.style.top = (P.y * Z) + "px"
        n.style.background = s[1]
        n.dataset.i = i
        n.title = (("Drag to move the center, click to change the color" if (i == 0) else "Drag to change the size and turn the circle, click to change the color") if (g.kind == "radial") else "Drag to angle the gradient or move it farther away, click to change the color") if end else "Drag along the line, click to change the color, double-click to remove"
        def _cbfi6g_287(ev):
            ev.preventDefault()
            ev.stopPropagation()
            w = gcopy(g)
            p0 = pt(ev)
            moved = False
            lo = (w.stops[i - 1][0] + 0.01) if (i > 0) else 0
            hi = (w.stops[i + 1][0] - 0.01) if (i < (w.stops.length - 1)) else 1
            def _cbfi6g_288(m):
                p1 = pt(m)
                if ((Math.abs(p1.x - p0.x) + Math.abs(p1.y - p0.y)) < (3 / Z)) and (not moved):
                    return
                moved = True
                q = toLocal(e, p1)
                if end:
                    var other = {"x": l.x1, "y": l.y1} if (i == 0) else {"x": l.x0, "y": l.y0}
                    if m.shiftKey:
                        var dx = q.x - other.x
                        var dy = q.y - other.y
                        var r = Math.sqrt((dx * dx) + (dy * dy))
                        var an = (Math.round(Math.atan2(dy, dx) / (Math.PI / 12)) * Math.PI) / 12
                        q = {"x": other.x + (Math.cos(an) * r), "y": other.y + (Math.sin(an) * r)}
                    var f = [q.x / e.w, q.y / e.h]
                    if (g.kind == "radial") and (i == 0):
                        w.p0 = f
                        w.p1 = [g.p1[0] + (f[0] - g.p0[0]), g.p1[1] + (f[1] - g.p0[1])]
                    elif i == 0:
                        w.p0 = f
                    else:
                        w.p1 = f
                    var L2 = gline(w, e)
                    w.a = Math.round(((((Math.atan2(L2.x1 - L2.x0, -(L2.y1 - L2.y0)) * 180) / Math.PI) % 360) + 360) % 360)
                else:
                    var ux = l.x1 - l.x0
                    var uy = l.y1 - l.y0
                    w.stops[i][0] = +clamp((((q.x - l.x0) * ux) + ((q.y - l.y0) * uy)) / (((ux * ux) + (uy * uy)) or 1), lo, hi).toFixed(3)
                gapply(w, True)
            def _cbfi6g_289():
                if moved:
                    gapply(w, False)
                    if openMenu and gradEdit:
                        # the menu list is rebuilt by its own refresh
                        pass
                    if gradRefresh:
                        gradRefresh()
                    return
                nn = $("over").querySelector((".gn[data-i=\"" + i) + "\"]")
                if not nn:
                    return
                def _cbfi6g_290(v, ok):
                    w.stops[i][1] = v
                    gnorm(w)
                    gapply(w, not ok)
                    if gradRefresh:
                        gradRefresh()
                pm = colorDialog(w.stops[i][1], _cbfi6g_290, "Stop color", nn)
                if not end:
                    var rm = el("button", "btn", "Remove this stop")
                    rm.type = "button"
                    rm.style.marginTop = "10px"
                    def _cbfi6g_291():
                        w.stops.splice(i, 1)
                        gnorm(w)
                        closeColorPop()
                        gapply(w, False)
                        if gradRefresh:
                            gradRefresh()
                    rm.addEventListener("click", _cbfi6g_291)
                    pm.appendChild(rm)
            drag(_cbfi6g_288, _cbfi6g_289)
        n.addEventListener("pointerdown", _cbfi6g_287)
        def _cbfi6g_292(ev):
            if end:
                return
            ev.stopPropagation()
            w = gcopy(g)
            w.stops.splice(i, 1)
            gnorm(w)
            gapply(w, False)
            if gradRefresh:
                gradRefresh()
        n.addEventListener("dblclick", _cbfi6g_292)
        box.appendChild(n)
    g.stops.forEach(_cbfi6g_286)
    o.appendChild(box)
gradRefresh = None
# ---------- pattern fills: a small tile (stripes, dots, grid, or anything a style needs) repeated over the shape ----------
PAT = {"stripes": {"name": "Stripes", "tw": 18, "th": 18, "rot": 45}, "dots": {"name": "Dots", "tw": 20, "th": 20, "rot": 0}, "grid": {"name": "Grid", "tw": 24, "th": 24, "rot": 0}}
def patTile(pp, tw, th):
    def _cbfi6g_293(a, w):
        return {"a": a, "c1": c1, "c2": none, "stops": [[0, c1], [w, c2], [w, none], [1, none]]}
    c1 = pp.c1 or "#ff8a1f"
    c2 = (pp.c2 or "#7c5cff") if pp.grad else c1
    none = "rgba(0,0,0,0)"
    line = _cbfi6g_293
    var out
    if pp.name == "dots":
        out = [{"kind": "radial", "a": 135, "c1": c1, "c2": none, "rr": 1, "p0": [0.5, 0.5], "p1": [0.8, 0.5], "stops": [[0, c1], [0.94, c2], [1, none]]}]
    elif pp.name == "grid":
        out = [line(90, 0.1), line(180, 0.1)]
    else:
        out = [line(90, 0.5)]
    if pp.bg and (pp.bg != "none"):
        out.push(pp.bg)
    return out
def makePattern(name, c1, old):
    P0 = PAT[name] or PAT.stripes
    pp = {"name": name, "c1": c1 or "#ff8a1f", "c2": "#7c5cff", "grad": False, "bg": "#ffffff"}
    f = {"kind": "pattern", "tw": P0.tw, "th": P0.th, "ox": 0, "oy": 0, "rot": P0.rot, "pp": pp}
    f.tile = patTile(pp, f.tw, f.th)
    return f
def firstColor(g):
    if not g:
        return "#ff8a1f"
    if (typeof(g)) == "string":
        return g
    if g.kind == "pattern":
        return (g.pp and g.pp.c1) or "#ff8a1f"
    return g.c1 or "#ff8a1f"
def kindButtons(m, c, on, key, e0):
    row = el("div", "gkind")
    cur0 = "pattern" if (c.kind == "pattern") else ("radial" if (c.kind == "radial") else "linear")
    def _cbfi6g_294(k):
        b = el("button", "on" if (cur0 == k[0]) else "", ((ico(k[2]) + "<span>") + k[1]) + "</span>")
        b.type = "button"
        def _cbfi6g_295():
            ee = (E(e0.id) or e0) if e0 else None
            cur = gcopy(ee[key]) if ((ee and ((typeof(ee[key])) == "object")) and ee[key]) else gcopy(c)
            kind = "pattern" if (cur.kind == "pattern") else ("radial" if (cur.kind == "radial") else "linear")
            if kind == k[0]:
                return
            col = firstColor(cur)
            var nxt
            if k[0] == "pattern":
                nxt = makePattern("stripes", col)
            elif kind == "pattern":
                nxt = {"a": 135, "c1": col, "c2": "#00d4ff", "stops": [[0, col], [1, "#00d4ff"]]}
                if k[0] == "radial":
                    nxt.kind = "radial"
                    nxt.rr = 1
                if ee:
                    gensure(nxt, ee)
            else:
                nxt = cur
                if k[0] == "radial":
                    nxt.kind = "radial"
                    nxt.rr = 1
                else:
                    del nxt.kind
                    del nxt.rr
                del nxt.p0
                del nxt.p1
                if ee:
                    gensure(nxt, ee)
                gnorm(nxt)
            on(gcopy(nxt), False)
            m.textContent = ""
            gradRows(m, nxt, on, key)
        b.addEventListener("click", _cbfi6g_295)
        row.appendChild(b)
    [["linear", "Linear", "gradlinear"], ["radial", "Radial", "gradradial"], ["pattern", "Pattern", "gradpattern"]].forEach(_cbfi6g_294)
    return row
def patternRows(m, c, on, key, e0):
    def _cbfi6g_296(ok, redo):
        if pp:
            c.tile = patTile(pp, c.tw, c.th)
        c.pp = pp
        on(gcopy(c), ok)
        if redo:
            m.textContent = ""
            gradRows(m, c, on, key)
    pp = c.pp
    apply = _cbfi6g_296
    m.appendChild(kindButtons(m, c, on, key, e0))
    if pp:
        var pr = el("div", "gkind")
        def _cbfi6g_297(k):
            b = el("button", "on" if (pp.name == k) else "", ("<span>" + PAT[k].name) + "</span>")
            b.type = "button"
            def _cbfi6g_298():
                P0 = PAT[k]
                pp.name = k
                c.tw = P0.tw
                c.th = P0.th
                c.rot = P0.rot
                apply(False, True)
            b.addEventListener("click", _cbfi6g_298)
            pr.appendChild(b)
        Object.keys(PAT).forEach(_cbfi6g_297)
        m.appendChild(pr)
        def _cbfi6g_299(label, prop):
            r = el("div", "row gs")
            b = el("button", "cswatch")
            b.type = "button"
            b.style.background = "transparent" if (pp[prop] == "none") else pp[prop]
            b.title = label
            def _cbfi6g_300():
                def _cbfi6g_301(v, ok):
                    pp[prop] = v
                    b.style.background = PallyPicker.paint(v) if window.PallyPicker else v
                    apply(not ok)
                pm = colorDialog("#ffffff" if (pp[prop] == "none") else pp[prop], _cbfi6g_301, label, b)
            b.addEventListener("click", _cbfi6g_300)
            r.appendChild(b)
            r.appendChild(el("span", "gpos", label))
            if prop == "bg":
                var nb = el("button", "btn", "None")
                nb.type = "button"
                def _cbfi6g_302():
                    pp.bg = "none"
                    apply(False, True)
                nb.addEventListener("click", _cbfi6g_302)
                r.appendChild(nb)
            m.appendChild(r)
        var sw = _cbfi6g_299
        sw("Pattern color", "c1")
        var g = el("label", "row gs")
        g.innerHTML = ("<input type=\"checkbox\"" + (" checked" if pp.grad else "")) + "><span class=\"gpos\">Gradient</span>"
        def _cbfi6g_303(ev):
            pp.grad = ev.target.checked
            apply(False, True)
        g.querySelector("input").addEventListener("change", _cbfi6g_303)
        m.appendChild(g)
        if pp.grad:
            sw("Gradient end", "c2")
        sw("Background", "bg")
    else:
        m.appendChild(el("p", "ghint", "This pattern came from a style, so its tile is shown as it is. Pick Stripes, Dots or Grid above to make your own!"))
    def _cbfi6g_304(v, ok):
        c.tw = v
        apply(ok)
    slider(m, "Tile width", 4, 200, 1, Math.round(c.tw), _cbfi6g_304)
    def _cbfi6g_305(v, ok):
        c.th = v
        apply(ok)
    slider(m, "Tile height", 4, 200, 1, Math.round(c.th), _cbfi6g_305)
    def _cbfi6g_306(v, ok):
        c.rot = v
        apply(ok)
    def _cbfi6g_307(v):
        return v + "°"
    slider(m, "Turn", 0, 180, 1, Math.round(c.rot or 0), _cbfi6g_306, _cbfi6g_307)
    def _cbfi6g_308(v, ok):
        c.ox = v
        apply(ok)
    slider(m, "Move across", 0, 200, 1, Math.round(c.ox or 0), _cbfi6g_308)
    def _cbfi6g_309(v, ok):
        c.oy = v
        apply(ok)
    slider(m, "Move down", 0, 200, 1, Math.round(c.oy or 0), _cbfi6g_309)
    apply(True)
def gradRows(m, c, on, key):
    e0 = selEls()[0]
    if c.kind == "pattern":
        gradEdit = None
        patternRows(m, c, on, key, e0)
        return
    gnorm(c)
    if e0:
        gensure(c, e0)
    gradEdit = {"id": e0.id, "key": key} if e0 else None
    kindRow = kindButtons(m, c, on, key, e0)
    m.appendChild(kindRow)
    list = el("div", "gstops")
    tools = el("div", "gtools")
    m.appendChild(list)
    def _cbfi6g_310(ok):
        gnorm(c)
        on(gcopy(c), ok)
    apply = _cbfi6g_310
    def _cbfi6g_311():
        list.textContent = ""
        c = gcopy(E(e0.id)[key]) if ((e0 and E(e0.id)) and ((typeof(E(e0.id)[key])) == "object")) else c
        gnorm(c)
        if e0:
            gensure(c, E(e0.id) or e0)
        def _cbfi6g_312(s, i):
            end = (i == 0) or (i == (c.stops.length - 1))
            r = el("div", "row gs")
            var sw = el("button", "cswatch")
            num = el("input")
            rm = el("button", "gx", ico("close"))
            sw.type = "button"
            sw.style.background = PallyPicker.paint(s[1]) if window.PallyPicker else s[1]
            sw.dataset.v = s[1]
            sw.title = "Stop color"
            def _cbfi6g_313():
                if colorPopEl and (colorPopEl._for == sw):
                    closeColorPop()
                    return
                def _cbfi6g_314(v, ok):
                    sw.dataset.v = v
                    sw.style.background = PallyPicker.paint(v) if window.PallyPicker else v
                    c.stops[i][1] = v
                    apply(ok)
                pm = colorDialog(sw.dataset.v, _cbfi6g_314, "Stop " + (i + 1), sw)
                pm._for = sw
            sw.addEventListener("click", _cbfi6g_313)
            num.type = "number"
            num.min = 0
            num.max = 100
            num.value = Math.round(s[0] * 100)
            num.disabled = end
            num.title = "Where along the line, in percent"
            def _cbfi6g_315():
                lo = ((c.stops[i - 1][0] * 100) + 1) if (i > 0) else 0
                hi = ((c.stops[i + 1][0] * 100) - 1) if (i < (c.stops.length - 1)) else 100
                c.stops[i][0] = clamp((+num.value) or 0, lo, hi) / 100
                apply(True)
                build()
            num.addEventListener("change", _cbfi6g_315)
            rm.type = "button"
            rm.title = "Remove this stop"
            rm.disabled = end
            def _cbfi6g_316():
                c.stops.splice(i, 1)
                apply(True)
                build()
            rm.addEventListener("click", _cbfi6g_316)
            r.appendChild(sw)
            r.appendChild(el("span", "gpos", (("Center" if (i == 0) else "Edge") if (c.kind == "radial") else ("Start" if (i == 0) else "End")) if end else "Stop"))
            r.appendChild(num)
            r.appendChild(el("span", "gpc", "%"))
            r.appendChild(rm)
            list.appendChild(r)
        c.stops.forEach(_cbfi6g_312)
        tools.textContent = ""
        add = el("button", "btn", "+ Add a stop")
        add.type = "button"
        def _cbfi6g_317():
            best = 0
            bi = 0
            cfor var k = 0; k < (c.stops.length - 1); k += 1:
                if (c.stops[k + 1][0] - c.stops[k][0]) > best:
                    best = c.stops[k + 1][0] - c.stops[k][0]
                    bi = k
            t = (c.stops[bi][0] + c.stops[bi + 1][0]) / 2
            c.stops.splice(bi + 1, 0, [+t.toFixed(3), gcolorAt(c, t)])
            apply(True)
            build()
        add.addEventListener("click", _cbfi6g_317)
        rev = el("button", "btn", "Reverse")
        rev.type = "button"
        def _cbfi6g_318():
            def _cbfi6g_319(s):
                return [+(1 - s[0]).toFixed(3), s[1]]
            c.stops = c.stops.map(_cbfi6g_319).reverse()
            apply(True)
            build()
        rev.addEventListener("click", _cbfi6g_318)
        rst = el("button", "btn", "Reset line")
        rst.type = "button"
        rst.title = "Put the line back across the middle of the picture"
        def _cbfi6g_320():
            del c.p0
            del c.p1
            if e0:
                gensure(c, E(e0.id) or e0)
            apply(True)
            build()
        rst.addEventListener("click", _cbfi6g_320)
        tools.appendChild(add)
        tools.appendChild(rev)
        tools.appendChild(rst)
    build = _cbfi6g_311
    build()
    m.appendChild(tools)
    def _cbfi6g_321():
        if document.body.contains(m):
            build()
    gradRefresh = _cbfi6g_321
    if c.kind == "radial":
        def _cbfi6g_322(v, ok):
            ee = E(e0.id) or e0
            c = gcopy(ee[key]) if ((typeof(ee[key])) == "object") else c
            c.rr = v / 100
            apply(ok)
        def _cbfi6g_323(v):
            return v + "%"
        slider(m, "Height", 5, 300, 5, Math.round((c.rr if (c.rr > 0) else 1) * 100), _cbfi6g_322, _cbfi6g_323)
    else:
        def _cbfi6g_324(v, ok):
            ee = E(e0.id) or e0
            c = gcopy(ee[key]) if ((typeof(ee[key])) == "object") else c
            gensure(c, ee)
            l = gline(c, ee)
            mx = (l.x0 + l.x1) / 2
            my = (l.y0 + l.y1) / 2
            len = Math.sqrt(Math.pow(l.x1 - l.x0, 2) + Math.pow(l.y1 - l.y0, 2)) / 2
            r = rad(v)
            dx = Math.sin(r) * len
            dy = (-Math.cos(r)) * len
            c.p0 = [(mx - dx) / ee.w, (my - dy) / ee.h]
            c.p1 = [(mx + dx) / ee.w, (my + dy) / ee.h]
            c.a = v
            apply(ok)
        def _cbfi6g_325(v):
            return v + "°"
        var ang = slider(m, "Angle", 0, 360, 5, gangle(c, E(e0.id) or e0) if e0 else c.a, _cbfi6g_324, _cbfi6g_325)
    m.appendChild(el("p", "ghint", "Drag the center dot to move it, the edge dot to resize or turn it, and the square to make it taller or flatter. Click the line to add a stop!" if (c.kind == "radial") else "Drag the dots on the picture. Click the line to add a stop. Drag an end dot farther away to stretch the gradient, or hold Shift to snap its angle."))
    sw = el("div", "swatches")
    def _cbfi6g_326(g):
        b = el("button")
        b.type = "button"
        b.style.background = ((((("linear-gradient(" + g[2]) + "deg,") + g[0]) + ",") + g[1]) + ")"
        def _cbfi6g_327():
            c = {"a": g[2], "c1": g[0], "c2": g[1], "stops": [[0, g[0]], [1, g[1]]]}
            if e0:
                gensure(c, E(e0.id) or e0)
            apply(True)
            build()
        b.addEventListener("click", _cbfi6g_327)
        sw.appendChild(b)
    PL.GRADS.forEach(_cbfi6g_326)
    rsw = el("div", "swatches")
    def _cbfi6g_328(g):
        b = el("button")
        b.type = "button"
        b.title = "Radial"
        b.style.background = ((("radial-gradient(circle," + g[0]) + ",") + g[1]) + ")"
        def _cbfi6g_329():
            c = {"kind": "radial", "rr": 1, "a": g[2], "c1": g[0], "c2": g[1], "stops": [[0, g[0]], [1, g[1]]]}
            if e0:
                gensure(c, E(e0.id) or e0)
            apply(True)
            m.textContent = ""
            gradRows(m, c, on, key)
        b.addEventListener("click", _cbfi6g_329)
        rsw.appendChild(b)
    PL.GRADS.slice(0, 6).forEach(_cbfi6g_328)
    m.appendChild(rsw)
    apply(True)
# ---------- the left toolbar ----------
def drawRail():
    r = $("rail")
    r.textContent = ""
    if window.PallyRail:
        window.PallyRail(r)
def renderLayers():
    box = $("layers")
    if not box:
        return
    box.textContent = ""
    p = pg()
    if not p.els.length:
        box.appendChild(el("p", "", "<span style=\"color:var(--dim)\">Nothing on this page yet.</span>"))
    def _cbfi6g_330(e):
        r = el("div", "layer" + (" on" if (sel.indexOf(e.id) >= 0) else ""))
        th = el("span", "thumb", "T" if (e.type == "text") else ("" if (e.type == "image") else ""))
        if (e.type == "image") and IMG[e.img]:
            th.innerHTML = ("<img alt=\"\" src=\"" + IMG[e.img]) + "\" style=\"width:100%;height:100%;object-fit:cover;border-radius:6px\">"
        if e.type == "shape":
            th.innerHTML = ((("<svg viewBox=\"0 0 24 24\" width=\"18\" height=\"18\"><path d=\"" + PL.SHAPES[e.shape].d(20, 20, 4)) + "\" transform=\"translate(2 2)\" fill=\"") + (e.fill if ((typeof(e.fill)) == "string") else ((e.fill and e.fill.c1) or "#7c5cff"))) + "\"/></svg>"
        nm = el("span", "nm", esc(e.text.slice(0, 28) if (e.type == "text") else ("Picture" if (e.type == "image") else ((e.name or "Chip") if (e.type == "chip") else (PL.SHAPES[e.shape] or {"name": "Shape"}).name))))
        def _cbfi6g_331(ev):
            sel = sel.concat(e.id) if ev.shiftKey else [e.id]
            drawSel()
            drawBar()
            renderLayers()
        nm.addEventListener("click", _cbfi6g_331)
        eye = el("button", "ib sm", ico("eyeoff" if e.hidden else "eye"))
        eye.type = "button"
        eye.title = "Show or hide"
        def _cbfi6g_332():
            e.hidden = not e.hidden
            drawPage()
            drawSel()
            renderLayers()
            commit()
        eye.addEventListener("click", _cbfi6g_332)
        lk = el("button", "ib sm" + (" on" if e.locked else ""), ico("lock" if e.locked else "unlock"))
        lk.type = "button"
        lk.title = "Lock"
        def _cbfi6g_333():
            e.locked = not e.locked
            drawPage()
            drawSel()
            renderLayers()
            commit()
        lk.addEventListener("click", _cbfi6g_333)
        r.append(th, nm, eye, lk)
        box.appendChild(r)
    p.els.slice().reverse().forEach(_cbfi6g_330)
# ---------- pages strip ----------
thumbCache = {}
async def drawPages():
    f = $("pages")
    keep = f.scrollLeft
    f.textContent = ""
    def _cbfi6g_334(p, i):
        b = el("button", "pg" + (" on" if (i == doc.cur) else ""))
        b.type = "button"
        b.title = "Page " + (i + 1)
        cv = document.createElement("canvas")
        cv.width = 10
        cv.height = 10
        b.appendChild(cv)
        b.appendChild(el("span", "n", String(i + 1)))
        dp = el("button", "x dup", ico("copy"))
        dp.type = "button"
        dp.title = "Duplicate this page"
        def _cbfi6g_335(ev):
            ev.stopPropagation()
            dupPage(i)
        dp.addEventListener("click", _cbfi6g_335)
        b.appendChild(dp)
        if doc.pages.length > 1:
            var x = el("button", "x", ico("close"))
            x.type = "button"
            x.title = "Delete this page"
            def _cbfi6g_336(ev):
                ev.stopPropagation()
                delPage(i)
            x.addEventListener("click", _cbfi6g_336)
            b.appendChild(x)
        def _cbfi6g_337():
            gotoPage(i)
        b.addEventListener("click", _cbfi6g_337)
        f.appendChild(b)
        wp0 = wbCrop(p)
        def _cbfi6g_338(c):
            cv.width = c.width
            cv.height = c.height
            cv.getContext("2d").drawImage(c, 0, 0)
        PL.renderPage(wp0, Math.min(150 / wp0.w, 84 / wp0.h) * 1.6, imgSrc).then(_cbfi6g_338)
    doc.pages.forEach(_cbfi6g_334)
    a = el("button", "addpg", ico("plus"))
    a.type = "button"
    a.title = "Add a page"
    a.addEventListener("click", addPage)
    f.appendChild(a)
    f.scrollLeft = keep
def gotoPage(i):
    doc.cur = i
    sel = []
    drawPage()
    drawSel()
    drawBar()
    renderLayers()
    fit()
    drawPages()
def addPage():
    p = pg()
    n = PL.page(p.w, p.h, JSON.parse(JSON.stringify(p.bg)))
    if p.sl:
        n.sl = True
    doc.pages.splice(doc.cur + 1, 0, n)
    doc.cur += 1
    sel = []
    commitAll()
def delPage(i):
    if doc.pages.length < 2:
        return
    doc.pages.splice(i, 1)
    doc.cur = clamp(doc.cur, 0, doc.pages.length - 1)
    sel = []
    commitAll()
def commitAll():
    drawPage()
    drawSel()
    drawBar()
    renderLayers()
    fit()
    commit()
    drawPages()
# ---------- dialogs: new design / resize ----------
def dialog(build):
    back = el("div", "dlg-back")
    d = el("div", "dlg")
    back.appendChild(d)
    def _cbfi6g_339():
        back.remove()
    build(d, _cbfi6g_339)
    def _cbfi6g_340(e):
        if e.target == back:
            back.remove()
    back.addEventListener("pointerdown", _cbfi6g_340)
    document.body.appendChild(back)
    return back
def sizeDialog(isNew):
    def _cbfi6g_341(d, close):
        d.innerHTML = ((("<h2>" + ("What will you design?" if isNew else "Resize the page")) + "</h2><p>") + ("Pick a size to start, or a template from the left afterwards." if isNew else "Pick a new size. Nothing gets stretched: the page grows or shrinks from its bottom right corner.")) + "</p>"
        g = el("div", "sizes")
        def _cbfi6g_342(s):
            b = el("button", "", ((((("<b>" + s[0]) + "</b><small>") + s[1]) + " x ") + s[2]) + " px</small>")
            b.type = "button"
            def _cbfi6g_343():
                applySize(s[1], s[2], isNew)
                close()
            b.addEventListener("click", _cbfi6g_343)
            g.appendChild(b)
        PL.SIZES.forEach(_cbfi6g_342)
        d.appendChild(g)
        r = el("div", "row", "<span style=\"color:var(--dim)\">Custom</span>")
        w = el("input")
        h = el("input")
        w.type = h.type = "number"
        w.value = pg().w
        h.value = pg().h
        w.min = h.min = 50
        w.max = h.max = 8000
        go = el("button", "btn pri", "Create" if isNew else "Resize")
        go.type = "button"
        def _cbfi6g_344():
            applySize(clamp((+w.value) or 1080, 50, 8000), clamp((+h.value) or 1080, 50, 8000), isNew)
            close()
        go.addEventListener("click", _cbfi6g_344)
        r.append(w, el("span", "", "x"), h, go)
        d.appendChild(r)
        if isNew:
            var tp = el("div", "row")
            var rs = el("button", "btn", "Open a saved design")
            rs.type = "button"
            def _cbfi6g_345():
                close()
                $("openfile").click()
            rs.addEventListener("click", _cbfi6g_345)
            tp.appendChild(rs)
            d.appendChild(tp)
    dialog(_cbfi6g_341)
def applySize(w, h, fresh):
    p = pg()
    if fresh:
        hideHome()
        curId = PL.uid()
        designOpened()
        doc.name = "Untitled design"
        $("title").value = doc.name
        IMG = {}
        uploads = []
        doc.pages = [PL.page(w, h)]
        doc.cur = 0
    else:
        # only the page changes: the top left corner and everything on it stay put, so longer means more room on the right
        p.w = w
        p.h = h
    sel = []
    sc = $("scroll")
    keep = None if fresh else [Z, sc.scrollLeft, sc.scrollTop]
    commitAll()
    if keep:
        Z = keep[0]
        layoutPage()
        sc.scrollLeft = keep[1]
        sc.scrollTop = keep[2]
        drawSel()
# ---------- download, open ----------
def download(kind):
    base = (doc.name or "design").replace(regex("[^\\w -]+", "g"), "").trim() or "design"
    if kind == "json":
        var blob = new Blob([JSON.stringify({"format": "pally", "version": 1, "doc": doc, "IMG": usedImages(), "uploads": [], "fonts": RadiiFonts.used(fontNames())})], {"type": "application/json"})
        save2(blob, base + ".pally")
        return
    if kind == "pdf":
        printPdf()
        return
    if (kind == "svg") or (kind == "svgt"):
        if not window.PallySVGOut:
            return
        def _cbfi6g_346(s):
            save2(new Blob([s], {"type": "image/svg+xml"}), ((base + (("-" + (doc.cur + 1)) if (doc.pages.length > 1) else "")) + ("-transparent" if (kind == "svgt") else "")) + ".svg")
        def _cbfi6g_347(x):
            toast("That did not work: " + (x.message or x))
        PallySVGOut.make(wbCrop(pg()), {"bg": kind == "svg", "imgSrc": imgSrc}).then(_cbfi6g_346).catch(_cbfi6g_347)
        return
    tr = (kind == "pngt") or (kind == "pngt2")
    scale = 2 if ((kind == "png2") or (kind == "pngt2")) else 1
    mime = "image/jpeg" if (kind == "jpg") else "image/png"
    def _cbfi6g_348(cv):
        if kind == "jpg":
            var c2 = document.createElement("canvas")
            c2.width = cv.width
            c2.height = cv.height
            var x = c2.getContext("2d")
            x.fillStyle = wbColor() if pg().wb else "#fff"
            x.fillRect(0, 0, c2.width, c2.height)
            x.drawImage(cv, 0, 0)
            cv = c2
        def _cbfi6g_349(b):
            save2(b, ((base + (("-" + (doc.cur + 1)) if (doc.pages.length > 1) else "")) + ("-transparent" if tr else "")) + (".jpg" if (kind == "jpg") else ".png"))
        cv.toBlob(_cbfi6g_349, mime, 0.92)
    PL.renderPage(Object.assign({}, wbCrop(pg()), {"bg": {"t": "solid", "c": "rgba(0,0,0,0)"}}) if tr else wbCrop(pg()), scale, imgSrc).then(_cbfi6g_348)
def usedImages():
    o = {}
    def _cbfi6g_350(p):
        def _cbfi6g_351(e):
            if (e.type == "image") and IMG[e.img]:
                o[e.img] = IMG[e.img]
            if ((e.type == "image") and e.orig) and IMG[e.orig]:
                o[e.orig] = IMG[e.orig]
        p.els.forEach(_cbfi6g_351)
    doc.pages.forEach(_cbfi6g_350)
    return o
def save2(blob, name):
    a = el("a")
    a.href = URL.createObjectURL(blob)
    a.download = name
    document.body.appendChild(a)
    a.click()
    def _cbfi6g_352():
        URL.revokeObjectURL(a.href)
        a.remove()
    setTimeout(_cbfi6g_352, 1500)
    toast(("Downloaded " + name) + "!")
async def printPdf():
    w = window.open("", "_blank")
    if not w:
        toast("Allow pop-ups to print or save as PDF.")
        return
    imgs = []
    cfor var i = 0; i < doc.pages.length; i += 1:
        var wp = wbCrop(doc.pages[i])
        var cv = await PL.renderPage(wp, 1.5, imgSrc)
        imgs.push([cv.toDataURL("image/png"), wp.w, wp.h])
    def _cbfi6g_353(m):
        return ("<img src=\"" + m[0]) + "\">"
    w.document.write((((((((((("<!doctype html><title>" + esc(doc.name)) + "</title><style>@page{margin:0;size:") + imgs[0][1]) + "px ") + imgs[0][2]) + "px}body{margin:0}img{display:block;width:") + imgs[0][1]) + "px;height:") + imgs[0][2]) + "px;page-break-after:always}</style>") + imgs.map(_cbfi6g_353).join(""))
    w.document.close()
    def _cbfi6g_354():
        w.focus()
        w.print()
    setTimeout(_cbfi6g_354, 500)
def openFile(f):
    fr = new FileReader()
    def _cbfi6g_355():
        try:
            var o = JSON.parse(fr.result)
            if (not o) or ((o.format != "pally") and (o.format != "palette")):
                raise new Error("not a design")
            if o.fonts:
                RadiiFonts.adopt(o.fonts)
            curId = PL.uid()
            designOpened()
            hideHome()
            doc = o.doc
            IMG = o.IMG or {}
            uploads = []
            doc.cur = 0
            sel = []
            $("title").value = doc.name
            def _cbfi6g_356(k):
                PL.loadImg(k, IMG[k])
            Object.keys(IMG).forEach(_cbfi6g_356)
            hist = []
            hpos = -1
            commitAll()
            toast(("Opened " + doc.name) + "!")
        except Exception as e:
            toast("That file is not a Palette design.")
    fr.onload = _cbfi6g_355
    fr.readAsText(f)
# ---------- wiring ----------
$("undo").addEventListener("click", undo)
$("redo").addEventListener("click", redo)
def _cbfi6g_357():
    sizeDialog(False)
$("resize").addEventListener("click", _cbfi6g_357)
def _cbfi6g_358():
    $("openfile").click()
$("open").addEventListener("click", _cbfi6g_358)
def _cbfi6g_359(e):
    if e.target.files[0]:
        openFile(e.target.files[0])
    e.target.value = ""
$("openfile").addEventListener("change", _cbfi6g_359)
def _cbfi6g_360(e):
    def _cbfi6g_361():
        download("png")
    def _cbfi6g_362():
        download("png2")
    def _cbfi6g_363():
        download("pngt")
    def _cbfi6g_364():
        download("pngt2")
    def _cbfi6g_365():
        download("jpg")
    def _cbfi6g_366():
        download("svg")
    def _cbfi6g_367():
        download("svgt")
    def _cbfi6g_368():
        if window.PallyProto:
            PallyProto.exportHtml()
    def _cbfi6g_369():
        download("pdf")
    def _cbfi6g_370():
        download("json")
    menuFor(e.currentTarget, [{"sub": "This page"}, {"label": "Picture (PNG)", "icon": "download", "run": _cbfi6g_361}, {"label": "Large picture (PNG, 2x)", "icon": "download", "run": _cbfi6g_362}, {"label": "No background (transparent PNG)", "icon": "download", "run": _cbfi6g_363}, {"label": "No background, large (PNG, 2x)", "icon": "download", "run": _cbfi6g_364}, {"label": "Photo (JPG)", "icon": "download", "run": _cbfi6g_365}, {"label": "Vector (SVG)", "icon": "download", "run": _cbfi6g_366}, {"label": "Vector, no background (SVG)", "icon": "download", "run": _cbfi6g_367}, "-", {"label": "Interactive website (.html)", "icon": "download", "run": _cbfi6g_368}, {"label": "All pages as PDF", "icon": "download", "run": _cbfi6g_369}, {"label": "Design file (.palette)", "icon": "download", "run": _cbfi6g_370}])
$("download").addEventListener("click", _cbfi6g_360)
def _cbfi6g_371(e):
    doc.name = e.target.value
    clearTimeout(saveT)
    saveT = setTimeout(save, 600)
$("title").addEventListener("input", _cbfi6g_371)
$("title").addEventListener("change", commit)
def _cbfi6g_372(e):
    def _cbfi6g_373(f):
        readImage(f)
    [].forEach.call(e.target.files, _cbfi6g_373)
    e.target.value = ""
$("file").addEventListener("change", _cbfi6g_372)
def _cbfi6g_374():
    setZoom(Z * 1.15)
$("zin").addEventListener("click", _cbfi6g_374)
def _cbfi6g_375():
    setZoom(Z / 1.15)
$("zout").addEventListener("click", _cbfi6g_375)
def _cbfi6g_376(e):
    setZoom((+e.target.value) / 100)
$("zoom").addEventListener("input", _cbfi6g_376)
$("fit").addEventListener("click", fit)
def _cbfi6g_377(e):
    items = (e.clipboardData or {}).items or []
    any = False
    def _cbfi6g_378(it):
        if (it.kind == "file") and regex("^image\\/", "").test(it.type):
            any = True
            readImage(it.getAsFile())
    [].forEach.call(items, _cbfi6g_378)
    if any:
        e.preventDefault()
document.addEventListener("paste", _cbfi6g_377)
def _cbfi6g_379(e):
    e.preventDefault()
$("scroll").addEventListener("dragover", _cbfi6g_379)
def _cbfi6g_380(e):
    e.preventDefault()
    at = pt(e)
    def _cbfi6g_381(f):
        if regex("^image\\/", "").test(f.type):
            readImage(f, at)
    [].forEach.call(e.dataTransfer.files, _cbfi6g_381)
$("scroll").addEventListener("drop", _cbfi6g_380)
def _cbfi6g_382(e):
    t = e.target
    if t and (regex("^(INPUT|TEXTAREA|SELECT)$", "").test(t.tagName) or t.isContentEditable):
        return
    mod = e.ctrlKey or e.metaKey
    k = e.key.toLowerCase()
    if mod and (k == "z"):
        e.preventDefault()
        redo() if e.shiftKey else undo()
    elif mod and (k == "y"):
        e.preventDefault()
        redo()
    elif mod and (k == "c"):
        copy()
    elif (mod and (k == "v")) and e.shiftKey:
        e.preventDefault()
        pasteStyle()
    elif mod and (k == "v"):
        if clip.length:
            e.preventDefault()
            paste()
    elif mod and (k == "x"):
        copy()
        del_()
    elif mod and (k == "d"):
        e.preventDefault()
        dup()
    elif mod and (k == "g"):
        e.preventDefault()
        ungroup() if e.shiftKey else group()
    elif mod and (k == "a"):
        e.preventDefault()
        def _cbfi6g_383(x):
            return not x.hidden
        def _cbfi6g_384(x):
            return x.id
        sel = pg().els.filter(_cbfi6g_383).map(_cbfi6g_384)
        drawSel()
        drawBar()
        renderLayers()
    elif (k == "delete") or (k == "backspace"):
        if sel.length:
            e.preventDefault()
            del_()
    elif k == "escape":
        sel = []
        drawSel()
        drawBar()
        renderLayers()
        closeMenu()
    elif mod and (k == "]"):
        e.preventDefault()
        order("front" if e.shiftKey else "up")
    elif mod and (k == "["):
        e.preventDefault()
        order("back" if e.shiftKey else "down")
    elif (k.indexOf("arrow") == 0) and sel.length:
        e.preventDefault()
        var d = 10 if e.shiftKey else 1
        def _cbfi6g_385(x):
            if x.locked:
                return
            if k == "arrowleft":
                x.x -= d
            if k == "arrowright":
                x.x += d
            if k == "arrowup":
                x.y -= d
            if k == "arrowdown":
                x.y += d
            redrawOne(x)
        selEls().forEach(_cbfi6g_385)
        drawSel()
        clearTimeout(nudgeT)
        nudgeT = setTimeout(commit, 400)
document.addEventListener("keydown", _cbfi6g_382)
nudgeT = 0
def _cbfi6g_386():
    layoutPage()
    drawSel()
window.addEventListener("resize", _cbfi6g_386)
def renderAll():
    drawRail()
    drawPage()
    drawSel()
    drawBar()
    drawPages()
def _cbfi6g_387():
    return curId
def _cbfi6g_388(d, img):
    curId = PL.uid()
    designOpened()
    doc = d
    IMG = img or {}
    uploads = []
    def _cbfi6g_389(k):
        PL.loadImg(k, IMG[k])
    Object.keys(IMG).forEach(_cbfi6g_389)
    sel = []
    hist = []
    hpos = -1
    $("title").value = doc.name or ""
    hideHome()
    commitAll()
    fit()
def _cbfi6g_390(z):
    setZoom(z)
def _cbfi6g_391():
    return Z
def _cbfi6g_392(d, img):
    doc = d
    IMG = img or {}
    uploads = []
    def _cbfi6g_393(k):
        PL.loadImg(k, IMG[k])
    Object.keys(IMG).forEach(_cbfi6g_393)
    sel = []
    hist = [snap()]
    hpos = 0
    $("title").value = doc.name or ""
    hideHome()
    renderAll()
    fit()
def _cbfi6g_394():
    drawPage()
    drawSel()
    renderLayers()
    drawPages()
def _cbfi6g_395():
    return doc
def _cbfi6g_396():
    return IMG
def _cbfi6g_397():
    return sel
def _cbfi6g_398(ids):
    sel = ids
    drawSel()
    drawBar()
    renderLayers()
window.Palette = {"curId": _cbfi6g_387, "openDoc": _cbfi6g_388, "setZoom": _cbfi6g_390, "getZoom": _cbfi6g_391, "newWhiteboard": newWhiteboard, "newSlides": newSlides, "setDoc": _cbfi6g_392, "redrawQuiet": _cbfi6g_394, "doc": _cbfi6g_395, "IMG": _cbfi6g_396, "sel": _cbfi6g_397, "select": _cbfi6g_398, "addText": addText, "addShape": addShape, "addEl": addEl, "undo": undo, "redo": redo, "commit": commit, "fit": fit, "drawPage": drawPage, "download": download, "setProps": setProps, "render": renderAll, "applySize": applySize}
window.Palette.ico = ico
window.Palette.removeBg = removeBg
window.Palette.restoreOriginal = restoreOriginal
# ---------- Home: the first screen (create, search, templates, your designs) ----------
ICON.home = "<path d=\"M4 11l8-7 8 7v8a1 1 0 0 1-1 1h-4v-6H9v6H5a1 1 0 0 1-1-1z\"/>"
ICON.folder = "<path d=\"M3 7a2 2 0 0 1 2-2h4l2 2h8a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z\"/>"
ICON.fontA = "<path d=\"M5 19l5-14 5 14M7 14h6M17 9h3M18.5 9v10\"/>"
ICON.search = "<circle cx=\"11\" cy=\"11\" r=\"6.5\"/><path d=\"M20 20l-4.2-4.2\"/>"
ICON.x = "<path d=\"M6 6l12 12M18 6L6 18\"/>"
homeView = "home"
homeQ = ""
homeFresh = True
homeSelecting = False
homeSel = {}
def ago(t):
    s = Math.max(1, (Date.now() - t) / 1000)
    if s < 60:
        return "just now"
    if s < 3600:
        return Math.round(s / 60) + " min ago"
    if s < 86400:
        return Math.round(s / 3600) + " h ago"
    return Math.round(s / 86400) + " d ago"
# a size tile: a detailed little picture of the design (see create.js), its name and its size
KIND_ICON = {"ig": "heart", "igstory": "heart", "tiktok": "heart", "pin": "heart", "xpost": "heart", "fb": "heart", "fbcover": "heart", "yt": "copy", "ytbanner": "copy", "pres": "present", "photo": "camera", "poster": "text", "flyer": "text", "card": "text", "postcard": "text", "a4": "text", "resume": "text", "cover": "text"}
def typeTile(s, i, kind):
    b = el("button", "ht")
    b.type = "button"
    b.title = ((((s[0] + " (") + s[1]) + " x ") + s[2]) + " px)"
    b.innerHTML = ((((((((((("<span class=\"hti\"><span class=\"rat\" style=\"aspect-ratio:" + s[1]) + "/") + s[2]) + "\">") + ico(KIND_ICON[kind] or "image")) + "</span></span><b>") + esc(s[0])) + "</b><small>") + s[1]) + " × ") + s[2]) + " px</small>"
    def _cbfi6g_399():
        newDesign(s[1], s[2])
    b.addEventListener("click", _cbfi6g_399)
    return b
# start from one of your pictures: the page takes the picture's shape and the picture fills it
def pickPhoto():
    inp = document.createElement("input")
    inp.type = "file"
    inp.accept = "image/*"
    def _cbfi6g_400():
        f = inp.files[0]
        if not f:
            return
        url = URL.createObjectURL(f)
        im = new Image()
        def _cbfi6g_401():
            k = Math.min(1, 4000 / Math.max(im.width, im.height))
            w = Math.max(50, Math.round(im.width * k))
            h = Math.max(50, Math.round(im.height * k))
            URL.revokeObjectURL(url)
            applySize(w, h, True)
            def _cbfi6g_402():
                p = pg()
                e = p.els[p.els.length - 1]
                if e and (e.type == "image"):
                    e.x = 0
                    e.y = 0
                    e.w = p.w
                    e.h = p.h
                hist = [snap()]
                hpos = 0
                renderAll()
                fit()
                changed()
            readImage(f).then(_cbfi6g_402)
        im.onload = _cbfi6g_401
        def _cbfi6g_403():
            URL.revokeObjectURL(url)
            alert("That file could not be opened as a picture.")
        im.onerror = _cbfi6g_403
        im.src = url
    inp.addEventListener("change", _cbfi6g_400)
    inp.click()
def newDesign(w, h, tpl):
    applySize(w, h, True)
    if tpl:
        doc.name = tpl[0]
        $("title").value = doc.name
        doc.pages[0] = Object.assign(tpl[2](w, h), {"id": doc.pages[0].id})
    hideHome()
    hist = [snap()]
    hpos = 0
    renderAll()
    fit()
    changed()
def newWhiteboard():
    applySize(20000, 20000, True)
    p = pg()
    p.wb = True
    p.bg = {"t": "solid", "c": "#1d1d22"}
    doc.name = "Untitled whiteboard"
    $("title").value = doc.name
    hideHome()
    hist = [snap()]
    hpos = 0
    renderAll()
    fit()
    changed()
def newSlides(first):
    applySize(1920, 1080, True)
    p = pg()
    p.sl = True
    doc.name = "Untitled slides"
    $("title").value = doc.name
    p.els = [PL.T.text("Click to add a title", 160, 380, 1600, 128, {"bold": True, "align": "center", "color": "#14161f"}), PL.T.text("Add a subtitle", 160, 600, 1600, 56, {"align": "center", "color": "#6b7280"})]
    def _cbfi6g_404(e):
        e.h = e.size * 1.3
    p.els.forEach(_cbfi6g_404)
    hideHome()
    hist = [snap()]
    hpos = 0
    renderAll()
    fit()
    changed()
def designCard(d):
    c = el("div", "dc")
    b = el("button", "dct")
    b.type = "button"
    b.style.aspectRatio = "4/3"
    if d.thumb:
        b.innerHTML = ("<img alt=\"\" src=\"" + d.thumb) + "\">"
    else:
        b.innerHTML = ("<span class=\"dcn\">" + esc((d.name or "U").slice(0, 1).toUpperCase())) + "</span>"
    mark = None
    if homeSelecting:
        mark = el("span", "dcsel", ico("check"))
        c.classList.toggle("picked", not (not homeSel[d.id]))
    async def _cbfi6g_405():
        if homeSelecting:
            homeSel[d.id] = not homeSel[d.id]
            homeFresh = False
            renderHome()
            return
        await openDesign(d.id)
        hideHome()
        setTimeout(fit, 30)
    b.addEventListener("click", _cbfi6g_405)
    x = el("button", "dcx", ico("x"))
    x.type = "button"
    x.title = "Delete this design"
    async def _cbfi6g_406(e):
        e.stopPropagation()
        if confirm(("Delete \"" + (d.name or "Untitled")) + "\"?"):
            await deleteDesign(d.id)
            renderHome()
    x.addEventListener("click", _cbfi6g_406)
    c.appendChild(b)
    if mark:
        c.appendChild(mark)
    else:
        c.appendChild(x)
    if d.shared and (not homeSelecting):
        c.appendChild(el("span", "dcshared", "Shared"))
    c.appendChild(el("b", "dcname", esc(d.name or "Untitled design")))
    c.appendChild(el("span", "dcmeta", (("Whiteboard" if d.wb else (("Slides · " + (d.pages or 1)) if d.sl else esc((d.w + " x ") + d.h))) + " · ") + ago(d.updated or Date.now())))
    return c
def tplGrid(list):
    g = el("div", "tg")
    def _cbfi6g_407(tp):
        s = PL.SIZES[tp[1]]
        b = el("button", "tgt")
        b.type = "button"
        b.title = tp[0]
        cv = document.createElement("canvas")
        def _cbfi6g_408():
            return None
        def _cbfi6g_409(c):
            cv.width = c.width
            cv.height = c.height
            cv.getContext("2d").drawImage(c, 0, 0)
        PL.renderPage(tp[2](s[1], s[2]), Math.min(220 / s[1], 220 / s[2]), _cbfi6g_408).then(_cbfi6g_409)
        b.appendChild(cv)
        w = el("div", "tgc")
        w.appendChild(b)
        w.appendChild(el("b", "dcname", esc(tp[0])))
        def _cbfi6g_410():
            newDesign(s[1], s[2], tp)
        b.addEventListener("click", _cbfi6g_410)
        g.appendChild(w)
    list.forEach(_cbfi6g_407)
    return g
# share several saved designs at once: each gets its own live copy, and every link ends up in one list
async def shareSelected(list):
    if (not window.PallyLive) or (not PallyLive.shareMany):
        toast("Sharing is not ready yet.")
        return
    items = []
    cfor var i = 0; i < list.length; i += 1:
        var raw = await kvGet("d:" + list[i].id)
        if not raw:
            continue
        var o = JSON.parse(raw)
        items.push({"id": list[i].id, "name": (o.doc.name or list[i].name) or "Untitled design", "doc": Object.assign({}, o.doc, {"cur": 0}), "IMG": o.IMG or {}})
    if not items.length:
        toast("Those designs could not be found.")
        return
    async def _cbfi6g_411(results):
        def _cbfi6g_412(r):
            def _cbfi6g_413(x):
                return x.id == r.id
            var e = designs.filter(_cbfi6g_413)[0]
            if e and r.link:
                e.shared = {"id": r.link.id, "view": r.link.view, "edit": r.link.edit, "at": Date.now()}
        results.forEach(_cbfi6g_412)
        try:
            await kvPut("designs", JSON.stringify(designs))
        except Exception as e:
            pass
        homeSelecting = False
        homeSel = {}
        homeFresh = False
        renderHome()
    PallyLive.shareMany(items, _cbfi6g_411)
def renderHome():
    H = $("home")
    q = homeQ.trim().toLowerCase()
    H.innerHTML = ""
    left = el("section", "hl")
    right = el("section", "hr2")
    left.innerHTML = "<div class=\"hbl\" style=\"--d:0\"><h1>Pally Studio <small>by Radii Office</small></h1><p>Create a new design or open an existing file.</p></div>"
    btns = el("div", "hbtns hbl")
    btns.style.setProperty("--d", 1)
    nb = el("button", "hbtn pri", ico("plus") + "<span>New design</span><kbd>Ctrl N</kbd>")
    nb.type = "button"
    def _cbfi6g_414():
        sizeDialog(True)
    nb.addEventListener("click", _cbfi6g_414)
    ob = el("button", "hbtn", ico("open") + "<span>Open...</span><kbd>Ctrl O</kbd>")
    ob.type = "button"
    def _cbfi6g_415():
        $("openfile").click()
    ob.addEventListener("click", _cbfi6g_415)
    wbb = el("button", "hbtn", ico("plus") + "<span>New whiteboard</span>")
    wbb.type = "button"
    wbb.addEventListener("click", newWhiteboard)
    slb = el("button", "hbtn", ico("plus") + "<span>New slides</span>")
    slb.type = "button"
    def _cbfi6g_416():
        newSlides()
    slb.addEventListener("click", _cbfi6g_416)
    svb = el("button", "hbtn", ico("open") + "<span>Open SVG...</span>")
    svb.type = "button"
    def _cbfi6g_417():
        if window.PallySVG:
            PallySVG.pick("open")
    svb.addEventListener("click", _cbfi6g_417)
    btns.appendChild(nb)
    btns.appendChild(slb)
    btns.appendChild(wbb)
    btns.appendChild(ob)
    btns.appendChild(svb)
    left.appendChild(btns)
    hint = el("p", "hhint hbl", ico("image") + "Drop a picture or a design file anywhere to open it.")
    hint.style.setProperty("--d", 2)
    left.appendChild(hint)
    qs = el("div", "hq hbl")
    qs.style.setProperty("--d", 3)
    qs.appendChild(el("h3", "", "Quick start"))
    flat = []
    def _cbfi6g_418(c):
        def _cbfi6g_419(z):
            flat.push(z)
        (c.sizes or []).forEach(_cbfi6g_419)
    PallyCreate.CATS.forEach(_cbfi6g_418)
    def _cbfi6g_420(n):
        def _cbfi6g_421(f):
            return f[0] == n
        z = flat.filter(_cbfi6g_421)[0]
        if not z:
            return
        b = el("button", "hqb", ((((("<b>" + esc(z[0])) + "</b><small>") + z[1]) + " × ") + z[2]) + " px</small>")
        b.type = "button"
        def _cbfi6g_422():
            if z[0] == "Presentation 16:9":
                newSlides()
            else:
                newDesign(z[1], z[2])
        b.addEventListener("click", _cbfi6g_422)
        qs.appendChild(b)
    ["Presentation 16:9", "Instagram post", "Instagram story", "YouTube thumbnail", "Poster", "Business card", "A4 document", "Photo 6 x 4"].forEach(_cbfi6g_420)
    left.appendChild(qs)
    head = el("div", "hrh hbl")
    head.style.setProperty("--d", 1)
    tabs = el("div", "hrt")
    def _cbfi6g_423(t):
        b = el("button", "on" if ((homeView == t[0]) or ((t[0] == "recent") and (homeView != "templates"))) else "", t[1])
        b.type = "button"
        def _cbfi6g_424():
            homeView = t[0]
            homeFresh = True
            renderHome()
        b.addEventListener("click", _cbfi6g_424)
        tabs.appendChild(b)
    [["recent", "Open recent"], ["templates", "Templates"]].forEach(_cbfi6g_423)
    head.appendChild(tabs)
    def _cbfi6g_425(a, b):
        return (b.updated or 0) - (a.updated or 0)
    def _cbfi6g_426(d):
        return (not q) or ((d.name or "").toLowerCase().indexOf(q) >= 0)
    mine = designs.slice().sort(_cbfi6g_425).filter(_cbfi6g_426)
    def _cbfi6g_427(t):
        return (not q) or (t[0].toLowerCase().indexOf(q) >= 0)
    tpls = PL.TEMPLATES.filter(_cbfi6g_427)
    cnt = el("span", "hrc", (tpls.length + " templates") if (homeView == "templates") else (mine.length + (" design" if (mine.length == 1) else " designs")))
    head.appendChild(cnt)
    if (homeView != "templates") and mine.length:
        var sbt = el("button", "hsel" + (" on" if homeSelecting else ""), "Done" if homeSelecting else "Select")
        sbt.type = "button"
        sbt.title = "Pick several designs to share at once"
        def _cbfi6g_428():
            homeSelecting = not homeSelecting
            homeSel = {}
            homeFresh = False
            renderHome()
        sbt.addEventListener("click", _cbfi6g_428)
        head.appendChild(sbt)
    right.appendChild(head)
    if homeSelecting and (homeView != "templates"):
        def _cbfi6g_429(d):
            return homeSel[d.id]
        var picked = mine.filter(_cbfi6g_429)
        var bar = el("div", "hselbar")
        bar.appendChild(el("span", "", picked.length + " selected"))
        var all = el("button", "", "Select none" if (picked.length == mine.length) else "Select all")
        all.type = "button"
        def _cbfi6g_430():
            on = picked.length != mine.length
            homeSel = {}
            if on:
                def _cbfi6g_431(d):
                    homeSel[d.id] = True
                mine.forEach(_cbfi6g_431)
            homeFresh = False
            renderHome()
        all.addEventListener("click", _cbfi6g_430)
        bar.appendChild(all)
        var sh = el("button", "go", ("Share " + picked.length) + (" design" if (picked.length == 1) else " designs"))
        sh.type = "button"
        sh.disabled = not picked.length
        def _cbfi6g_432():
            shareSelected(picked)
        sh.addEventListener("click", _cbfi6g_432)
        bar.appendChild(sh)
        right.appendChild(bar)
    sb = el("label", "hsrch hbl", ico("search"))
    sb.style.setProperty("--d", 2)
    inp = el("input")
    inp.type = "search"
    inp.placeholder = "Search templates" if (homeView == "templates") else "Search recent files"
    inp.value = homeQ
    inp.setAttribute("aria-label", "Search")
    sb.appendChild(inp)
    right.appendChild(sb)
    def _cbfi6g_433():
        homeQ = inp.value
        pos = inp.selectionStart
        homeFresh = False
        renderHome()
        n = $("home").querySelector(".hsrch input")
        n.focus()
        n.setSelectionRange(pos, pos)
    inp.addEventListener("input", _cbfi6g_433)
    body = el("div", "hgrid")
    if homeView == "templates":
        body.appendChild(tplGrid(tpls) if tpls.length else el("p", "hnone", "No templates match that."))
    elif mine.length:
        var g = el("div", "dg")
        def _cbfi6g_434(d):
            g.appendChild(designCard(d))
        mine.forEach(_cbfi6g_434)
        body.appendChild(g)
    else:
        body.appendChild(el("div", "hempty", (("<b>" + ("Nothing matches that" if q else "Your designs show up here")) + "</b>") + ("" if q else "Press New design or pick a quick start to begin.")))
    right.appendChild(body)
    H.appendChild(left)
    H.appendChild(right)
    def _cbfi6g_435(c, i):
        c.style.setProperty("--d", Math.min(i, 14) + 3)
        c.classList.add("hbl")
    [].forEach.call(H.querySelectorAll(".dc, .tgc"), _cbfi6g_435)
    if homeFresh:
        homeFresh = False
        H.classList.remove("go")
        js(r"""void H.offsetWidth;""")
        H.classList.add("go")
    else:
        H.classList.add("go", "still")
def _cbfi6g_436(e):
    if (not $("home").hidden) and (e.ctrlKey or e.metaKey):
        var k = e.key.toLowerCase()
        if k == "n":
            e.preventDefault()
            sizeDialog(True)
        elif k == "o":
            e.preventDefault()
            $("openfile").click()
document.addEventListener("keydown", _cbfi6g_436)
def showHome():
    homeFresh = True
    renderHome()
    $("home").hidden = False
def hideHome():
    $("home").hidden = True
async def _cbfi6g_437():
    await save()
    await loadDesigns()
    homeView = "home"
    showHome()
$("gohome").addEventListener("click", _cbfi6g_437)
window.Pally = window.Palette
# start: show Home (your designs are listed there), with an empty page waiting behind it
async def _cbfi6g_438():
    hydrate()
    drawRail()
    await RadiiFonts.ready()
    await loadDesigns()
    renderAll()
    hist = [snap()]
    hpos = 0
    changedQuiet()
    setTimeout(fit, 30)
    def _cbfi6g_439():
        drawPage()
        drawBar()
    RadiiFonts.onChange(_cbfi6g_439)
    showHome()
_cbfi6g_438()
