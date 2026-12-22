# radix: js wrap
# =====================================================================
# Amber More! Another round of features for Amber:
# Rotate & Flip      turn an object by any angle, flip it sideways or upside down
# Transparency       fade any object from 100% to almost clear
# Shadow             soft, hard, lift and glow shadows for any object
# Align to Slide     left, center, right, top, middle, bottom
# Size & Position    type the exact place, size and angle of an object
# Icons              hundreds of icons from Vadivam (MIT License, github.com/praveenjuge/vadivam), any color and size
# Diagrams           process, list, cycle, pyramid, timeline and hub diagrams from a list of words
# Find & Replace     across every slide at once (also Ctrl/Cmd+F)
# Agenda Slide       a contents slide made from your slide titles
# Deck Stats         slides, words, objects and how long it takes to say it
# Rotation, flip, transparency and shadow are saved with the slide (see applyElFx in slides-app.js).
# =====================================================================
js("'use strict'")
if (not window.OfficeShell) or ((typeof(slides)) == "undefined"):
    return
OS = window.OfficeShell
def _cbzj7l_1(m):
    try:
        OS.toast(m)
    except Exception as e:
        pass
toast = _cbzj7l_1
def _cbzj7l_2(s):
    def _cbzj7l_3(c):
        return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;", "'": "&#39;"}[c]
    return String("" if (s == None) else s).replace(regex("[&<>\"']", "g"), _cbzj7l_3)
esc = _cbzj7l_2
def _cbzj7l_4():
    return slides[activeSlideIndex]
slide = _cbzj7l_4
def _cbzj7l_5():
    def _cbzj7l_6(e):
        return e.id == activeElementId
    def _cbzj7l_7(e):
        return e.id == activeElementId
    return (slide().elements.find(_cbzj7l_7) or None) if activeElementId else None
activeEl = _cbzj7l_5
def _cbzj7l_8():
    try:
        renderThumbnails()
        renderActiveSlide()
        OS.sync()
    except Exception as e:
        pass
    try:
        if (typeof(amberQueueSave)) == "function":
            amberQueueSave()
    except Exception as e:
        pass
redraw = _cbzj7l_8
def _cbzj7l_9(p):
    return (((p + "-") + Date.now().toString(36)) + "-") + Math.random().toString(36).slice(2, 7)
uid = _cbzj7l_9
W = 720
H = 405
css = document.createElement("style")
css.textContent = [".am-mdlg label{display:block;font-size:12px;font-weight:700;margin:8px 0 3px}", ".am-mdlg input[type=text],.am-mdlg input[type=number],.am-mdlg select,.am-mdlg textarea{width:100%;box-sizing:border-box;font:inherit;font-size:13px;padding:6px 8px;border-radius:8px;border:1px solid rgba(120,120,120,.45);background:var(--os-field,#fff);color:inherit}", ".am-mdlg .row{display:flex;gap:8px}.am-mdlg .row>*{flex:1}", ".am-mdlg .chk{display:flex;gap:6px;align-items:center;font-weight:600}.am-mdlg .note{font-size:11px;opacity:.7;margin-top:6px}", ".am-icgrid{display:grid;grid-template-columns:repeat(auto-fill,minmax(44px,1fr));gap:6px;max-height:240px;overflow:auto;margin-top:8px;padding:2px}", ".am-icgrid button{height:44px;border-radius:10px;border:1.5px solid rgba(120,120,120,.35);background:transparent;color:inherit;display:flex;align-items:center;justify-content:center;cursor:pointer;padding:0}", ".am-icgrid button svg{width:22px;height:22px}.am-icgrid button:hover{border-color:var(--os-accent,#d97706)}.am-icgrid button.on{border-color:var(--os-accent,#d97706);background:var(--os-hover,rgba(217,119,6,.15))}", ".am-icprev{display:flex;align-items:center;justify-content:center;height:90px;border-radius:12px;margin-top:8px;background:linear-gradient(135deg,#fbbf24,#d97706)}.am-icprev svg{width:56px;height:56px}", ".am-dgprev{margin-top:8px;border-radius:12px;background:linear-gradient(135deg,#fbbf24,#d97706);padding:6px}.am-dgprev svg{width:100%;height:auto;display:block}"].join("\n")
document.head.appendChild(css)
def needEl(fn):
    e = activeEl()
    if not e:
        toast("Select an object first!")
        return
    fn(e)
def change(fn, msg):
    def _cbzj7l_10(e):
        saveState()
        fn(e)
        redraw()
        if msg:
            toast(msg)
    needEl(_cbzj7l_10)
def numPrompt(title, label, value, okLabel):
    box = document.createElement("div")
    box.className = "am-mdlg"
    box.innerHTML = ((("<label>" + esc(label)) + "</label><input type=\"number\" step=\"any\" value=\"") + esc(value)) + "\">"
    def _cbzj7l_11(b):
        v = parseFloat(b.querySelector("input").value)
        return None if isNaN(v) else v
    return OS.dialog(title, box, [{"label": "Cancel", "value": None}, {"label": okLabel or "OK", "primary": True, "value": _cbzj7l_11}])
# ---------- Rotate, flip, transparency, shadow ----------
def norm(a):
    a = ((a % 360) + 360) % 360
    return (a - 360) if (a > 180) else a
def rotateMenu():
    def _cbzj7l_12(d):
        def _cbzj7l_13():
            def _cbzj7l_14(e):
                e.rotation = norm((e.rotation or 0) + d)
                if not e.rotation:
                    del e.rotation
            change(_cbzj7l_14)
        return _cbzj7l_13
    turn = _cbzj7l_12
    def _cbzj7l_15():
        def _cbzj7l_16(e):
            e.flipX = not e.flipX
        change(_cbzj7l_16)
    def _cbzj7l_17():
        def _cbzj7l_18(e):
            e.flipY = not e.flipY
        change(_cbzj7l_18)
    def _cbzj7l_19():
        def _cbzj7l_20(e):
            def _cbzj7l_21(v):
                if v == None:
                    return
                def _cbzj7l_22(x):
                    x.rotation = norm(v)
                    if not x.rotation:
                        del x.rotation
                change(_cbzj7l_22)
            numPrompt("Exact Angle", "Angle in degrees (-180 to 180)", e.rotation or 0, "Turn").then(_cbzj7l_21)
        needEl(_cbzj7l_20)
    def _cbzj7l_23():
        def _cbzj7l_24(e):
            del e.rotation
            del e.flipX
            del e.flipY
        change(_cbzj7l_24, "Back to normal!")
    return [{"label": "Rotate Right 15°", "icon": "redo", "run": turn(15)}, {"label": "Rotate Left 15°", "icon": "undo", "run": turn(-15)}, {"label": "Rotate Right 90°", "icon": "redo", "run": turn(90)}, {"label": "Rotate Left 90°", "icon": "undo", "run": turn(-90)}, {"sep": True}, {"label": "Flip Sideways", "icon": "aCenter", "checked": not (not (activeEl() and activeEl().flipX)), "run": _cbzj7l_15}, {"label": "Flip Upside Down", "icon": "aJustify", "checked": not (not (activeEl() and activeEl().flipY)), "run": _cbzj7l_17}, {"sep": True}, {"label": "Exact Angle…", "icon": "pen", "run": _cbzj7l_19}, {"label": "Straighten and Unflip", "icon": "trash", "run": _cbzj7l_23}]
def transparencyMenu():
    cur = (1 if (activeEl().opacity == None) else activeEl().opacity) if activeEl() else 1
    def _cbzj7l_25(v):
        def _cbzj7l_26():
            def _cbzj7l_27(e):
                if v == 1:
                    del e.opacity
                else:
                    e.opacity = v
            change(_cbzj7l_27)
        return {"label": (Math.round(v * 100) + "% visible") + (" (normal)" if (v == 1) else ""), "checked": Math.abs(cur - v) < 0.01, "run": _cbzj7l_26}
    return [1, 0.9, 0.75, 0.5, 0.25, 0.1].map(_cbzj7l_25)
def shadowMenu():
    cur = activeEl().shadow if activeEl() else None
    names = {"soft": "Soft", "lift": "Lifted", "hard": "Hard offset", "long": "Long", "glow": "Glow", "ink": "Dark outline"}
    def _cbzj7l_28():
        def _cbzj7l_29(e):
            del e.shadow
        change(_cbzj7l_29)
    items = [{"label": "No Shadow", "checked": not cur, "run": _cbzj7l_28}, {"sep": True}]
    def _cbzj7l_30(k):
        def _cbzj7l_31():
            def _cbzj7l_32(e):
                e.shadow = k
            change(_cbzj7l_32)
        items.push({"label": names[k], "checked": cur == k, "run": _cbzj7l_31})
    Object.keys(names).forEach(_cbzj7l_30)
    return items
# ---------- Align to slide, size and position ----------
def alignMenu():
    def _cbzj7l_33(fn):
        def _cbzj7l_34():
            def _cbzj7l_35(e):
                fn(e)
                e.left = Math.round(e.left)
                e.top = Math.round(e.top)
            change(_cbzj7l_35)
        return _cbzj7l_34
    put = _cbzj7l_33
    def _cbzj7l_36(e):
        e.left = 0
    def _cbzj7l_37(e):
        e.left = (W - (e.width or 120)) / 2
    def _cbzj7l_38(e):
        e.left = W - (e.width or 120)
    def _cbzj7l_39(e):
        e.top = 0
    def _cbzj7l_40(e):
        e.top = (H - (e.height or 60)) / 2
    def _cbzj7l_41(e):
        e.top = H - (e.height or 60)
    def _cbzj7l_42(e):
        e.left = (W - (e.width or 120)) / 2
        e.top = (H - (e.height or 60)) / 2
    def _cbzj7l_43(e):
        e.left = 0
        e.width = W
    return [{"label": "Align Left", "icon": "aLeft", "run": put(_cbzj7l_36)}, {"label": "Align Center", "icon": "aCenter", "run": put(_cbzj7l_37)}, {"label": "Align Right", "icon": "aRight", "run": put(_cbzj7l_38)}, {"sep": True}, {"label": "Align Top", "icon": "aLeft", "run": put(_cbzj7l_39)}, {"label": "Align Middle", "icon": "aJustify", "run": put(_cbzj7l_40)}, {"label": "Align Bottom", "icon": "aRight", "run": put(_cbzj7l_41)}, {"sep": True}, {"label": "Center on the Slide", "icon": "aCenter", "run": put(_cbzj7l_42)}, {"label": "Fill the Slide Width", "icon": "aJustify", "run": put(_cbzj7l_43)}]
def sizeDialog():
    def _cbzj7l_44(e):
        box = document.createElement("div")
        box.className = "am-mdlg"
        def _cbzj7l_45(id, label, v):
            return ((((("<div><label>" + label) + "</label><input type=\"number\" step=\"1\" id=\"sp-") + id) + "\" value=\"") + Math.round(v)) + "\"></div>"
        f = _cbzj7l_45
        box.innerHTML = ((((((((((((("<div class=\"row\">" + f("x", "Left (x)", e.left)) + f("y", "Top (y)", e.top)) + "</div><div class=\"row\">") + f("w", "Width", e.width or 120)) + f("h", "Height", e.height or 60)) + "</div>") + "<div class=\"row\">") + f("r", "Angle (degrees)", e.rotation or 0)) + "<div><label>Slide is</label><input type=\"text\" disabled value=\"") + W) + " × ") + H) + "\"></div></div>") + "<label class=\"chk\"><input type=\"checkbox\" id=\"sp-lock\"> Keep the shape proportions when I change the width</label>"
        ratio = (e.width or 120) / (e.height or 60)
        def _cbzj7l_46():
            if box.querySelector("#sp-lock").checked:
                box.querySelector("#sp-h").value = Math.round(((+this.value) or 10) / ratio)
        box.querySelector("#sp-w").addEventListener("input", _cbzj7l_46)
        def _cbzj7l_47(b):
            def _cbzj7l_48(id):
                return parseFloat(b.querySelector("#sp-" + id).value)
            g = _cbzj7l_48
            return {"x": g("x"), "y": g("y"), "w": g("w"), "h": g("h"), "r": g("r")}
        def _cbzj7l_49(v):
            if not v:
                return
            def _cbzj7l_50(el):
                if not isNaN(v.x):
                    el.left = v.x
                if not isNaN(v.y):
                    el.top = v.y
                if not isNaN(v.w):
                    el.width = Math.max(10, v.w)
                if not isNaN(v.h):
                    el.height = Math.max(10, v.h)
                if not isNaN(v.r):
                    const a = norm(v.r)
                    if a:
                        el.rotation = a
                    else:
                        del el.rotation
            change(_cbzj7l_50)
        OS.dialog("Size & Position", box, [{"label": "Cancel", "value": None}, {"label": "Apply", "primary": True, "value": _cbzj7l_47}]).then(_cbzj7l_49)
    needEl(_cbzj7l_44)
# ---------- Icons from Vadivam ----------
iconsLoading = None
def loadIcons():
    if window.AMBER_ICONS:
        return Promise.resolve(window.AMBER_ICONS)
    if not iconsLoading:
        def _cbzj7l_51(res, rej):
            s = document.createElement("script")
            s.src = "vadivam-icons.js?v=20261219p"
            def _cbzj7l_52():
                res(window.AMBER_ICONS)
            s.onload = _cbzj7l_52
            def _cbzj7l_53():
                iconsLoading = None
                rej(new Error("icons"))
            s.onerror = _cbzj7l_53
            document.head.appendChild(s)
        iconsLoading = new Promise(_cbzj7l_51)
    return iconsLoading
def iconSvg(name, color, sw):
    inner = (window.AMBER_ICONS or {})[name] or ""
    return ((((((("<svg xmlns=\"http://www.w3.org/2000/svg\" class=\"am-icon\" data-icon=\"" + esc(name)) + "\" viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"") + esc(color)) + "\" stroke-width=\"") + sw) + "\" stroke-linecap=\"round\" stroke-linejoin=\"round\" style=\"width:100%;height:100%;display:block\">") + inner) + "</svg>"
def iconOf(el):
    if ((not el) or ((typeof(el.content)) != "string")) or (el.content.indexOf("am-icon") < 0):
        return None
    d = document.createElement("div")
    d.innerHTML = el.content
    s = d.querySelector("svg.am-icon")
    return {"name": s.getAttribute("data-icon"), "color": s.getAttribute("stroke") or "#ffffff", "sw": parseFloat(s.getAttribute("stroke-width")) or 2} if s else None
async def iconDialog(existing):
    global activeElementId, editingElementId
    try:
        await loadIcons()
    except Exception as e:
        toast("The icons did not load, please try again!")
        return
    icons = window.AMBER_ICONS
    names = Object.keys(icons).sort()
    old = iconOf(existing) if existing else None
    cur = {"name": old.name if old else "star", "color": old.color if old else "#ffffff", "sw": old.sw if old else 2, "size": Math.round(existing.width or 96) if existing else 96}
    sizes = [[48, "Small"], [96, "Medium"], [160, "Large"], [260, "Huge"]]
    box = document.createElement("div")
    box.className = "am-mdlg"
    def _cbzj7l_54(n):
        return ((((("<option value=\"" + n) + "\"") + (" selected" if (n == cur.sw) else "")) + ">") + n) + "</option>"
    def _cbzj7l_55(s):
        return ((((("<option value=\"" + s[0]) + "\"") + (" selected" if (s[0] == cur.size) else "")) + ">") + s[1]) + "</option>"
    def _cbzj7l_56(s):
        return ((((("<option value=\"" + s[0]) + "\"") + (" selected" if (s[0] == cur.size) else "")) + ">") + s[1]) + "</option>"
    box.innerHTML = (((((((((("<input type=\"text\" id=\"ic-q\" placeholder=\"Search " + names.length) + " icons: heart, chart, arrow, cloud…\" spellcheck=\"false\"><div class=\"am-icgrid\" id=\"ic-grid\"></div><div class=\"am-icprev\" id=\"ic-prev\"></div>") + "<div class=\"row\"><div><label>Color</label><input type=\"color\" id=\"ic-col\" value=\"") + (cur.color if regex("^#[0-9a-f]{6}$", "i").test(cur.color) else "#ffffff")) + "\"></div>") + "<div><label>Line thickness</label><select id=\"ic-sw\">") + [1, 1.5, 2, 2.5, 3].map(_cbzj7l_54).join("")) + "</select></div>") + ("" if existing else (("<div><label>Size</label><select id=\"ic-size\">" + sizes.map(_cbzj7l_56).join("")) + "</select></div>"))) + "</div>") + "<div class=\"note\">Icons by Vadivam (MIT License)! To change one later, double-click it or use Insert > Icons > Edit Icon!</div>"
    grid = box.querySelector("#ic-grid")
    def _cbzj7l_57():
        cur.color = box.querySelector("#ic-col").value
        cur.sw = +box.querySelector("#ic-sw").value
        s = box.querySelector("#ic-size")
        if s:
            cur.size = +s.value
    read = _cbzj7l_57
    def _cbzj7l_58():
        q = box.querySelector("#ic-q").value.trim().toLowerCase()
        def _cbzj7l_59(n):
            return (not q) or (n.indexOf(q) >= 0)
        hits = names.filter(_cbzj7l_59).slice(0, 260)
        def _cbzj7l_60(n):
            return ((((((("<button type=\"button\" data-n=\"" + n) + "\" title=\"") + n) + "\" class=\"") + ("on" if (n == cur.name) else "")) + "\"><svg viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\">") + icons[n]) + "</svg></button>"
        grid.innerHTML = hits.map(_cbzj7l_60).join("") or "<span style=\"grid-column:1/-1;font-size:12px;opacity:.7\">Nothing matches that, try another word!</span>"
    drawGrid = _cbzj7l_58
    # the grid is only rebuilt when you search, so a click is never lost between press and release
    def _cbzj7l_61():
        def _cbzj7l_62(b):
            b.classList.toggle("on", b.dataset.n == cur.name)
        grid.querySelectorAll("button").forEach(_cbzj7l_62)
        box.querySelector("#ic-prev").innerHTML = iconSvg(cur.name, cur.color, cur.sw)
    draw = _cbzj7l_61
    def _cbzj7l_63(e):
        if e.target.id == "ic-q":
            drawGrid()
        else:
            read()
        draw()
    box.addEventListener("input", _cbzj7l_63)
    def _cbzj7l_64(e):
        if e.target.id == "ic-q":
            return
        read()
        draw()
    box.addEventListener("change", _cbzj7l_64)
    def _cbzj7l_65(e):
        b = e.target.closest("button[data-n]")
        if b:
            cur.name = b.dataset.n
            draw()
    grid.addEventListener("click", _cbzj7l_65)
    drawGrid()
    draw()
    ok = await OS.dialog("Edit Icon" if existing else "Insert Icon", box, [{"label": "Cancel", "value": False}, {"label": "Update" if existing else "Insert", "primary": True, "value": True}])
    if not ok:
        return
    saveState()
    if existing:
        existing.content = iconSvg(cur.name, cur.color, cur.sw)
        existing.color = cur.color
        toast("Icon updated!")
    else:
        const id = uid("el")
        slide().elements.push({"id": id, "type": "text", "content": iconSvg(cur.name, cur.color, cur.sw), "top": Math.round((H - cur.size) / 2), "left": Math.round((W - cur.size) / 2), "width": cur.size, "height": cur.size, "zIndex": slide().elements.length + 1, "fontSize": "16px", "color": cur.color, "textAlign": "center"})
        activeElementId = id
        editingElementId = None
        toast("Icon added! Drag it, resize it, rotate it!")
    redraw()
def editIcon():
    el = activeEl()
    if el and iconOf(el):
        iconDialog(el)
    else:
        toast("Select an icon first!")
def _cbzj7l_66(e):
    n = e.target.closest and e.target.closest("#slide-canvas .slide-element")
    if not n:
        return
    def _cbzj7l_67(x):
        return x.id == n.dataset.elId
    el = slide().elements.find(_cbzj7l_67)
    if el and iconOf(el):
        e.preventDefault()
        e.stopPropagation()
        iconDialog(el)
document.addEventListener("dblclick", _cbzj7l_66, True)
# ---------- Diagrams ----------
DG_KINDS = {"process": "Process (steps in a row)", "list": "List (stacked bars)", "cycle": "Cycle (a ring)", "pyramid": "Pyramid (levels)", "timeline": "Timeline (dots on a line)", "hub": "Hub (one idea in the middle)"}
DG_COLORS = {"amber": ["#f59e0b", "#0ea5e9", "#22c55e", "#a855f7", "#ef4444", "#14b8a6", "#ec4899", "#64748b"], "ocean": ["#0ea5e9", "#0284c7", "#06b6d4", "#0369a1", "#22d3ee", "#075985", "#38bdf8", "#0e7490"], "sunset": ["#f97316", "#ef4444", "#ec4899", "#f59e0b", "#dc2626", "#fb7185", "#ea580c", "#be123c"], "forest": ["#16a34a", "#84cc16", "#0d9488", "#65a30d", "#15803d", "#14b8a6", "#4d7c0f", "#0f766e"], "mono": ["#334155", "#475569", "#64748b", "#1e293b", "#94a3b8", "#0f172a", "#52525b", "#3f3f46"]}
def shapeEl(type, text, left, top, w, h, fill, extra):
    return Object.assign({"id": uid("el"), "type": "shape", "shapeType": type, "content": esc(text), "top": Math.round(top), "left": Math.round(left), "width": Math.round(w), "height": Math.round(h), "zIndex": 1, "fontSize": "16px", "color": "#ffffff", "fillColor": fill, "strokeSync": True, "strokeColor": None, "strokeWidth": 2, "cornerRadius": None, "cornerRx": None, "cornerRy": None, "bgBlur": 0, "innerShadow": None}, extra or {})
def textOnly(text, left, top, w, h, size, color):
    return {"id": uid("el"), "type": "text", "content": esc(text), "top": Math.round(top), "left": Math.round(left), "width": Math.round(w), "height": Math.round(h), "zIndex": 1, "fontSize": size, "color": color, "textAlign": "center"}
def buildDiagram(kind, items, pal):
    def _cbzj7l_68(i):
        return C[i % C.length]
    C = DG_COLORS[pal] or DG_COLORS.amber
    n = items.length
    out = []
    col = _cbzj7l_68
    fs = "13px" if (n > 6) else ("15px" if (n > 4) else "17px")
    if kind == "process":
        const gap = 34
        const bw = Math.min(150, ((W - 60) - (gap * (n - 1))) / n)
        const total = (bw * n) + (gap * (n - 1))
        const x0 = (W - total) / 2
        def _cbzj7l_69(t, i):
            out.push(shapeEl("rounded", t, x0 + (i * (bw + gap)), 150, bw, 100, col(i), {"fontSize": fs}))
            if i < (n - 1):
                out.push(shapeEl("arrow-right", "", ((x0 + (i * (bw + gap))) + bw) + 4, 186, gap - 8, 28, "#ffffff", {"fontSize": "10px", "color": "#92400e"}))
        items.forEach(_cbzj7l_69)
    elif kind == "list":
        const bh = Math.min(58, ((H - 120) / n) - 8)
        const y0 = ((H - ((bh * n) + (8 * (n - 1)))) / 2) + 14
        def _cbzj7l_70(t, i):
            out.push(shapeEl("rounded", t, 110, y0 + (i * (bh + 8)), 500, bh, col(i), {"fontSize": fs}))
        items.forEach(_cbzj7l_70)
    elif kind == "cycle":
        const R = 120
        const cx = W / 2
        const cy = (H / 2) + 14
        const d = Math.min(96, (((2 * Math.PI) * R) / n) - 14)
        def _cbzj7l_71(t, i):
            a = ((-Math.PI) / 2) + (((i * 2) * Math.PI) / n)
            out.push(shapeEl("circle", t, (cx + (R * Math.cos(a))) - (d / 2), (cy + (R * Math.sin(a))) - (d / 2), d, d, col(i), {"fontSize": "11px" if (n > 6) else "13px"}))
        items.forEach(_cbzj7l_71)
        out.push(shapeEl("ring", "", cx - 34, cy - 34, 68, 68, "#ffffff", {"fontSize": "10px"}))
    elif kind == "pyramid":
        const lh = Math.min(62, ((H - 110) / n) - 4)
        const y0 = ((H - ((lh * n) + (4 * (n - 1)))) / 2) + 14
        def _cbzj7l_72(t, i):
            w = 120 + ((500 - 120) * (i / Math.max(1, n - 1)))
            out.push(shapeEl("triangle" if ((i == 0) and (n > 1)) else "rect", t, (W - w) / 2, y0 + (i * (lh + 4)), w, lh, col(i), {"fontSize": fs}))
        items.forEach(_cbzj7l_72)
    elif kind == "timeline":
        const x0 = 70
        const span = W - 140
        out.push(shapeEl("rect", "", x0 - 20, 198, span + 40, 6, "#ffffff"))
        def _cbzj7l_73(t, i):
            x = (W / 2) if (n == 1) else (x0 + ((span * i) / (n - 1)))
            up = (i % 2) == 0
            out.push(shapeEl("circle", String(i + 1), x - 17, 184, 34, 34, col(i), {"fontSize": "14px"}))
            out.push(textOnly(t, x - 60, 120 if up else 228, 120, 50, "14px", "#ffffff"))
        items.forEach(_cbzj7l_73)
    else:
        const cx = W / 2
        const cy = (H / 2) + 14
        const R = 135
        const d = 92
        const m = n - 1
        def _cbzj7l_74(t, i):
            a = ((-Math.PI) / 2) + (((i * 2) * Math.PI) / Math.max(1, m))
            out.push(shapeEl("rounded", t, (cx + ((R * 1.25) * Math.cos(a))) - (d / 2), (cy + ((R * 0.95) * Math.sin(a))) - 28, d, 56, col(i + 1), {"fontSize": "13px"}))
        items.slice(1).forEach(_cbzj7l_74)
        out.push(shapeEl("circle", items[0], cx - 55, cy - 55, 110, 110, col(0), {"fontSize": "17px"}))
    return out
def diagramSvg(kind, items, pal):
    els = buildDiagram(kind, items, pal)
    def _cbzj7l_75(e):
        if e.type == "text":
            return ((((("<text x=\"" + (e.left + (e.width / 2))) + "\" y=\"") + (e.top + 24)) + "\" text-anchor=\"middle\" font-size=\"14\" fill=\"#fff\" font-family=\"system-ui\">") + e.content) + "</text>"
        let g
        if (e.shapeType == "circle") or (e.shapeType == "ring"):
            g = ((((((((("<ellipse cx=\"" + (e.left + (e.width / 2))) + "\" cy=\"") + (e.top + (e.height / 2))) + "\" rx=\"") + (e.width / 2)) + "\" ry=\"") + (e.height / 2)) + "\" fill=\"") + ("none\" stroke=\"#fff\" stroke-width=\"5" if (e.shapeType == "ring") else e.fillColor)) + "\"/>"
        elif e.shapeType == "triangle":
            g = ((((((((((((("<polygon points=\"" + (e.left + (e.width / 2))) + ",") + e.top) + " ") + (e.left + e.width)) + ",") + (e.top + e.height)) + " ") + e.left) + ",") + (e.top + e.height)) + "\" fill=\"") + e.fillColor) + "\"/>"
        else:
            g = ((((((((((("<rect x=\"" + e.left) + "\" y=\"") + e.top) + "\" width=\"") + e.width) + "\" height=\"") + e.height) + "\" rx=\"") + (12 if (e.shapeType == "rounded") else 2)) + "\" fill=\"") + e.fillColor) + "\"/>"
        return g + ((((((("<text x=\"" + (e.left + (e.width / 2))) + "\" y=\"") + ((e.top + (e.height / 2)) + 5)) + "\" text-anchor=\"middle\" font-size=\"13\" fill=\"#fff\" font-family=\"system-ui\">") + e.content.slice(0, 18)) + "</text>") if (e.content and (e.shapeType != "ring")) else "")
    shape = _cbzj7l_75
    return ((((("<svg viewBox=\"0 0 " + W) + " ") + H) + "\">") + els.map(shape).join("")) + "</svg>"
async def diagramDialog():
    global activeElementId, editingElementId
    box = document.createElement("div")
    box.className = "am-mdlg"
    def _cbzj7l_76(k):
        return ((("<option value=\"" + k) + "\">") + DG_KINDS[k]) + "</option>"
    def _cbzj7l_77(k):
        return (((("<option value=\"" + k) + "\">") + k[0].toUpperCase()) + k.slice(1)) + "</option>"
    box.innerHTML = (((((("<div class=\"row\"><div><label>Kind</label><select id=\"dg-kind\">" + Object.keys(DG_KINDS).map(_cbzj7l_76).join("")) + "</select></div>") + "<div><label>Colors</label><select id=\"dg-pal\">") + Object.keys(DG_COLORS).map(_cbzj7l_77).join("")) + "</select></div></div>") + "<label>One word or phrase per line (2 to 8)</label><textarea id=\"dg-items\" rows=\"5\" spellcheck=\"false\">Plan\nBuild\nTest\nLaunch</textarea><div class=\"am-dgprev\" id=\"dg-prev\"></div>") + "<div class=\"note\">The pieces are ordinary shapes, so you can recolor, move, rotate and animate each one!</div>"
    def _cbzj7l_78():
        def _cbzj7l_79(s):
            return s.trim()
        items = box.querySelector("#dg-items").value.split(regex("\\n", "")).map(_cbzj7l_79).filter(Boolean).slice(0, 8)
        return {"kind": box.querySelector("#dg-kind").value, "pal": box.querySelector("#dg-pal").value, "items": items} if (items.length >= 2) else None
    read = _cbzj7l_78
    def _cbzj7l_80():
        const r = read()
        box.querySelector("#dg-prev").innerHTML = diagramSvg(r.kind, r.items, r.pal) if r else "<span style=\"font-size:12px;color:#7c2d12\">Type at least two lines!</span>"
    upd = _cbzj7l_80
    box.addEventListener("input", upd)
    box.addEventListener("change", upd)
    upd()
    def _cbzj7l_81():
        return read() or undefined
    r = await OS.dialog("Insert Diagram", box, [{"label": "Cancel", "value": None}, {"label": "Insert", "primary": True, "value": _cbzj7l_81}])
    if not r:
        return
    saveState()
    els = buildDiagram(r.kind, r.items, r.pal)
    base = slide().elements.length
    def _cbzj7l_82(e, i):
        e.zIndex = (base + i) + 1
        slide().elements.push(e)
    els.forEach(_cbzj7l_82)
    activeElementId = els[0].id
    editingElementId = None
    toast("Diagram added! Each piece is a shape you can change!")
    redraw()
# ---------- Find & Replace ----------
lastFind = {"find": "", "rep": "", "matchCase": False, "whole": False}
def matcher(f):
    if not f.find:
        return None
    src = f.find.replace(regex("[.*+?^${}()|[\\]\\\\]", "g"), "\\$&")
    return new RegExp((("\\b" + src) + "\\b") if f.whole else src, "g" if f.matchCase else "gi")
def eachTextNode(html, fn):
    d = document.createElement("div")
    d.innerHTML = html
    if d.querySelector("svg"):
        return None
    w = document.createTreeWalker(d, NodeFilter.SHOW_TEXT)
    nodes = []
    let n
    js(r"""while ((n = w.nextNode())) nodes.push(n);""")
    hits = 0
    def _cbzj7l_83(t):
        hits += fn(t)
    nodes.forEach(_cbzj7l_83)
    return {"hits": hits, "html": d.innerHTML}
def findAll(f, replace):
    re = matcher(f)
    if not re:
        return {"hits": 0, "slides": 0, "first": -1}
    total = 0
    inSlides = new Set()
    def _cbzj7l_84(s, si):
        def _cbzj7l_85(el):
            if (typeof(el.content)) != "string":
                return
            def _cbzj7l_86(t):
                m = t.nodeValue.match(re)
                if not m:
                    return 0
                if replace:
                    def _cbzj7l_87():
                        return f.rep
                    t.nodeValue = t.nodeValue.replace(re, _cbzj7l_87)
                return m.length
            r = eachTextNode(el.content, _cbzj7l_86)
            if (not r) or (not r.hits):
                return
            total += r.hits
            inSlides.add(si)
            if replace:
                el.content = r.html
        s.elements.forEach(_cbzj7l_85)
    slides.forEach(_cbzj7l_84)
    return {"hits": total, "slides": inSlides.size, "first": Math.min.apply(None, Array.from(inSlides)) if inSlides.size else (-1)}
def findDialog():
    box = document.createElement("div")
    box.className = "am-mdlg"
    box.innerHTML = "<label>Find</label><input type=\"text\" id=\"fr-f\" spellcheck=\"false\"><label>Replace with</label><input type=\"text\" id=\"fr-r\" spellcheck=\"false\">" + "<label class=\"chk\"><input type=\"checkbox\" id=\"fr-c\"> Match upper and lower case</label><label class=\"chk\"><input type=\"checkbox\" id=\"fr-w\"> Whole words only</label><div class=\"note\" id=\"fr-n\">Searches the words on every slide!</div>"
    box.querySelector("#fr-f").value = lastFind.find
    box.querySelector("#fr-r").value = lastFind.rep
    def _cbzj7l_88():
        lastFind = {"find": box.querySelector("#fr-f").value, "rep": box.querySelector("#fr-r").value, "matchCase": box.querySelector("#fr-c").checked, "whole": box.querySelector("#fr-w").checked}
        return lastFind
    read = _cbzj7l_88
    def _cbzj7l_89():
        r = findAll(read(), False)
        box.querySelector("#fr-n").textContent = "Type something to find!" if (not lastFind.find) else ((((((r.hits + " found on ") + r.slides) + " slide") + ("" if (r.slides == 1) else "s")) + "!") if r.hits else "Nothing found!")
        return r
    count = _cbzj7l_89
    box.addEventListener("input", count)
    def _cbzj7l_90():
        global activeSlideIndex
        r = count()
        if r.hits and (r.first >= 0):
            if window.Amber and window.Amber.goToSlide:
                window.Amber.goToSlide(r.first)
            else:
                activeSlideIndex = r.first
                renderThumbnails()
                renderActiveSlide()
    def _cbzj7l_91():
        return read()
    def _cbzj7l_92(f):
        if (not f) or (not f.find):
            return
        saveState()
        r = findAll(f, True)
        redraw()
        toast((((((("Replaced " + r.hits) + " on ") + r.slides) + " slide") + ("" if (r.slides == 1) else "s")) + "!") if r.hits else "Nothing to replace!")
    OS.dialog("Find & Replace", box, [{"label": "Close", "value": None}, {"label": "Go to first", "keep": True, "value": _cbzj7l_90}, {"label": "Replace All", "primary": True, "value": _cbzj7l_91}]).then(_cbzj7l_92)
    def _cbzj7l_93():
        try:
            box.querySelector("#fr-f").focus()
        except Exception as e:
            pass
    setTimeout(_cbzj7l_93, 40)
# ---------- Agenda slide and deck stats ----------
def _cbzj7l_94(html):
    d = document.createElement("div")
    d.innerHTML = String(html or "").replace(regex("<br\\s*\\/?>", "gi"), " ")
    return (d.textContent or "").replace(regex("\\s+", "g"), " ").trim()
plain = _cbzj7l_94
def titleOf(s, i):
    def _cbzj7l_95(e):
        return (((e.type == "text") and ((typeof(e.content)) == "string")) and (e.content.indexOf("<svg") < 0)) and plain(e.content)
    def _cbzj7l_96(a, b):
        return a.top - b.top
    texts = s.elements.filter(_cbzj7l_95).sort(_cbzj7l_96)
    t = plain(texts[0].content) if texts.length else ""
    return ((t or s.title) or ("Slide " + (i + 1))).slice(0, 60)
def agendaSlide():
    global activeSlideIndex, activeElementId, editingElementId
    def _cbzj7l_97(s, i):
        return {"i": i, "t": titleOf(s, i)}
    rows = slides.map(_cbzj7l_97)
    saveState()
    def _cbzj7l_98(r):
        return esc(((r.i + 1) + ".  ") + r.t)
    items = rows.map(_cbzj7l_98).join("<br>")
    cur = slide()
    ns = {"id": uid("slide"), "title": "Agenda", "background": cur.background if cur else "linear-gradient(180deg, #fbbf24 0%, #d97706 100%)", "elements": [{"id": uid("el"), "type": "text", "content": "Agenda", "top": 30, "left": 40, "width": 640, "height": 54, "zIndex": 1, "fontSize": "36px", "color": "#ffffff"}, {"id": uid("el"), "type": "text", "content": items, "top": 100, "left": 60, "width": 600, "height": Math.min(280, 30 + (rows.length * 30)), "zIndex": 2, "fontSize": "16px" if (rows.length > 8) else "20px", "color": "#ffffff", "textAlign": "left", "lineHeight": 1.5}]}
    slides.splice(0, 0, ns)
    activeSlideIndex = 0
    activeElementId = None
    editingElementId = None
    redraw()
    toast(("Agenda slide added at the front, from your " + rows.length) + " slide titles!")
def statsDialog():
    words = 0
    objs = 0
    notesW = 0
    shapes = 0
    icons = 0
    charts = 0
    def _cbzj7l_99(s):
        def _cbzj7l_100(e):
            objs += 1
            if e.type == "shape":
                shapes += 1
            if (typeof(e.content)) == "string":
                if e.content.indexOf("am-chart") >= 0:
                    charts += 1
                elif e.content.indexOf("am-icon") >= 0:
                    icons += 1
                else:
                    const p = plain(e.content)
                    if p:
                        words += p.split(regex("\\s+", "")).length
        s.elements.forEach(_cbzj7l_100)
        if (typeof(s.notes)) == "string":
            notesW += plain(s.notes).split(regex("\\s+", "")).filter(Boolean).length
    slides.forEach(_cbzj7l_99)
    mins = Math.max(1, Math.round((notesW or words) / 130))
    box = document.createElement("div")
    box.className = "am-mdlg"
    def _cbzj7l_101(a, b):
        return ((("<div style=\"display:flex;justify-content:space-between;padding:6px 0;border-bottom:1px solid rgba(120,120,120,.25)\"><span>" + a) + "</span><b>") + b) + "</b></div>"
    row = _cbzj7l_101
    box.innerHTML = ((((row("Slides", slides.length) + row("Objects", ((((((objs + " (") + shapes) + " shapes, ") + charts) + " charts, ") + icons) + " icons)")) + row("Words on the slides", words)) + row("Words in the speaker notes", notesW)) + row("Time to present", (("about " + mins) + " minute") + ("" if (mins == 1) else "s"))) + "<div class=\"note\">Counted at a relaxed 130 words a minute, using your notes when you wrote some!</div>"
    OS.dialog("Deck Stats", box, [{"label": "Nice!", "primary": True, "value": True}])
def _cbzj7l_102():
    iconDialog()
window.AmberMore = {"rotateMenu": rotateMenu, "transparencyMenu": transparencyMenu, "shadowMenu": shadowMenu, "alignMenu": alignMenu, "sizeDialog": sizeDialog, "iconDialog": _cbzj7l_102, "editIcon": editIcon, "diagramDialog": diagramDialog, "findDialog": findDialog, "agendaSlide": agendaSlide, "statsDialog": statsDialog}
def _cbzj7l_103(e):
    if ((((e.metaKey or e.ctrlKey) and (not e.shiftKey)) and (e.key.toLowerCase() == "f")) and (not e.target.closest("input, textarea, [contenteditable=\"true\"]"))) and document.getElementById("slide-canvas"):
        e.preventDefault()
        findDialog()
document.addEventListener("keydown", _cbzj7l_103)
