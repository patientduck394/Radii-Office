# radix: js wrap
# Pally Command search (Unlicense / CC0): press Ctrl K (or /) to find any tool or command by name. Arrow keys move, Enter runs, Esc closes.
js("'use strict'")
P = window.Palette
X = window.PallyPro
if (not P) or (not X):
    return
def _cb0yfy_1(id):
    return document.getElementById(id)
$ = _cb0yfy_1
def V(n):
    p = window.PHV_ALL and window.PHV_ALL[n]
    return ("<svg viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.6\" stroke-linecap=\"round\" stroke-linejoin=\"round\" aria-hidden=\"true\">" + (p or "")) + "</svg>"
def click(sel):
    var b = document.querySelector(sel)
    if b:
        b.click()
def tool(t):
    def _cb0yfy_2():
        if window.PallyTools:
            PallyTools.set(t)
    return _cb0yfy_2
def railBtn(title):
    def _cb0yfy_3():
        var b = document.querySelector(("#rail button[title=\"" + title) + "\"]")
        if b:
            b.click()
    return _cb0yfy_3
def key(k, o):
    def _cb0yfy_4():
        document.dispatchEvent(new KeyboardEvent("keydown", Object.assign({"key": k, "bubbles": True}, o or {})))
    return _cb0yfy_4
def cmds():
    def _cb0yfy_5():
        click("#file") or (document.getElementById("file") and document.getElementById("file").click())
    def _cb0yfy_6():
        if window.PallyLayerStyle:
            PallyLayerStyle()
    def _cb0yfy_7():
        if window.PallyLayerStyle:
            PallyLayerStyle("drop")
    def _cb0yfy_8():
        if window.PallyLayerStyle:
            PallyLayerStyle("inner")
    def _cb0yfy_9():
        if window.PallyLayerStyle:
            PallyLayerStyle("oglow")
    def _cb0yfy_10():
        if window.PallyLayerStyle:
            PallyLayerStyle("iglow")
    def _cb0yfy_11():
        if window.PallyLayerStyle:
            PallyLayerStyle("outline")
    def _cb0yfy_12():
        if window.PallyLayerStyle:
            PallyLayerStyle("overlay")
    def _cb0yfy_13():
        if window.PallyLayerStyle:
            PallyLayerStyle("bevel")
    def _cb0yfy_14():
        if window.PallyLayerStyle:
            PallyLayerStyle("blur")
    def _cb0yfy_15():
        var b = document.querySelector("#rail button[title=\"Photo\"]")
        if b:
            b.click()
    def _cb0yfy_16():
        if window.PallyTextPath:
            PallyTextPath.convert()
    def _cb0yfy_17():
        if window.PallyTools:
            PallyTools.set("node")
    def _cb0yfy_18():
        if Palette.newWhiteboard:
            Palette.newWhiteboard()
    def _cb0yfy_19():
        if Palette.newSlides:
            Palette.newSlides()
    def _cb0yfy_20():
        if window.PallySlides:
            PallySlides.present()
    def _cb0yfy_21():
        if window.PallySlides:
            PallySlides.background()
    def _cb0yfy_22():
        if window.PallySlides:
            PallySlides.add()
    def _cb0yfy_23():
        if window.PallyLive:
            PallyLive.namePanel(document.getElementById("sharebtn") or document.body)
    def _cb0yfy_24():
        if window.PallyLive:
            if PallyLive.isShared():
                PallyLive.stop()
            elif window.PallyPro and PallyPro.toast:
                PallyPro.toast("This design is not shared right now!")
    def _cb0yfy_25():
        Palette.download("pngt")
    def _cb0yfy_26():
        if window.PallyOffset:
            PallyOffset.panel(document.getElementById("rail") or document.body)
    def _cb0yfy_27():
        if window.PallyChip:
            PallyChip.open()
    def _cb0yfy_28():
        if window.PallyChip:
            PallyChip.disassemble()
    def _cb0yfy_29():
        var b = document.getElementById("osnapset")
        if b and window.PallyPen:
            PallyPen.snapSettings(b)
    def _cb0yfy_30():
        if window.PallyThemes:
            PallyThemes.open()
    def _cb0yfy_31():
        if window.PallyThemes:
            PallyThemes.arrange(True)
    def _cb0yfy_32():
        if window.PallyThemes:
            PallyThemes.reset()
    def _cb0yfy_33():
        if window.PallyAdjustAdd:
            PallyAdjustAdd("huesat")
    def _cb0yfy_34():
        if window.PallyAdjustAdd:
            PallyAdjustAdd("bc")
    def _cb0yfy_35():
        if window.PallyAdjustAdd:
            PallyAdjustAdd("bw")
    def _cb0yfy_36():
        if window.PallyAdjustAdd:
            PallyAdjustAdd("invert")
    def _cb0yfy_37():
        if window.PallyAdjustAdd:
            PallyAdjustAdd("sepia")
    def _cb0yfy_38():
        if window.PallyAdjustAdd:
            PallyAdjustAdd("blur")
    def _cb0yfy_39():
        if window.PallyAdjustAdd:
            PallyAdjustAdd("clear")
    def _cb0yfy_40():
        if window.PallyProto:
            PallyProto.play()
    def _cb0yfy_41():
        if window.PallyProto:
            PallyProto.exportHtml()
    def _cb0yfy_42():
        P.undo()
    def _cb0yfy_43():
        P.redo()
    def _cb0yfy_44():
        click("#sharebtn")
    def _cb0yfy_45():
        click("#resize")
    def _cb0yfy_46():
        click("#open")
    def _cb0yfy_47():
        P.download("png")
    def _cb0yfy_48():
        P.download("png2")
    def _cb0yfy_49():
        P.download("jpg")
    def _cb0yfy_50():
        P.download("pdf")
    def _cb0yfy_51():
        P.download("json")
    def _cb0yfy_52():
        click("#fit")
    def _cb0yfy_53():
        click("#zin")
    def _cb0yfy_54():
        click("#zout")
    def _cb0yfy_55():
        click("#pages .addpg")
    def _cb0yfy_56():
        click("#gohome")
    c = [["Select", "move", "V", tool("select")], ["Hand", "hand", "H", tool("hand")], ["Pen", "spline", "P", tool("pen")], ["Rectangle", "square", "R", tool("rect")], ["Ellipse", "circle", "O", tool("ellipse")], ["Line", "minus", "L", tool("line")], ["Text", "type", "T", tool("text")], ["Eyedropper", "pipette", "I", tool("eyedrop")], ["Image", "image", "U", _cb0yfy_5], ["Layer Style (effects)", "sparkles", "", _cb0yfy_6], ["Drop Shadow", "sparkles", "", _cb0yfy_7], ["Inner Shadow", "sparkles", "", _cb0yfy_8], ["Outer Glow", "sparkles", "", _cb0yfy_9], ["Inner Glow", "sparkles", "", _cb0yfy_10], ["Outline effect", "sparkles", "", _cb0yfy_11], ["Color Overlay", "sparkles", "", _cb0yfy_12], ["Bevel and Emboss", "sparkles", "", _cb0yfy_13], ["Gaussian Blur", "sparkles", "", _cb0yfy_14], ["Transform", "maximize", "", railBtn("Transform")], ["Arrange", "blocks", "", railBtn("Arrange")], ["Repeat", "repeat", "", railBtn("Repeat")], ["Mask", "crop", "", railBtn("Mask")], ["Adjust picture", "contrast", "", railBtn("Adjust")], ["Blend modes", "blend", "", railBtn("Blend")], ["Shape math", "combine", "", railBtn("Shape math")], ["Auto layout", "layout-grid", "Ctrl Shift A", railBtn("Auto layout")], ["Components", "component", "Ctrl Alt K", railBtn("Components")], ["Color styles", "palette", "", railBtn("Styles")], ["Grid and guides", "ruler", "", railBtn("Grid")], ["Pen snaps", "magnet", "", railBtn("Snaps")], ["Inspect (copy CSS)", "code", "", railBtn("Inspect")], ["Send to Flowbin", "share", "", railBtn("Flowbin")], ["Photo edit (light, color, curves)", "camera", "", _cb0yfy_15], ["Text to path", "spline", "", _cb0yfy_16], ["Node editor (A)", "contrast", "", _cb0yfy_17], ["New whiteboard", "contrast", "", _cb0yfy_18], ["New slides", "contrast", "", _cb0yfy_19], ["Present slides (F5)", "contrast", "", _cb0yfy_20], ["Slide background", "contrast", "", _cb0yfy_21], ["Add a slide", "contrast", "", _cb0yfy_22], ["Change my name", "contrast", "", _cb0yfy_23], ["Stop sharing this design", "contrast", "", _cb0yfy_24], ["Download with no background (transparent PNG)", "contrast", "", _cb0yfy_25], ["Inset / Outset path", "contrast", "", _cb0yfy_26], ["Keydown Insert (ask Lib)", "contrast", "", _cb0yfy_27], ["Disassemble chip", "contrast", "", _cb0yfy_28], ["Snap settings", "contrast", "", _cb0yfy_29], ["Themes and layout", "contrast", "", _cb0yfy_30], ["Show panel grips (move panels)", "contrast", "", _cb0yfy_31], ["Put panels back", "contrast", "", _cb0yfy_32], ["Hue/Saturation layer", "contrast", "", _cb0yfy_33], ["Brightness/Contrast layer", "contrast", "", _cb0yfy_34], ["Black and White layer", "contrast", "", _cb0yfy_35], ["Invert layer", "contrast", "", _cb0yfy_36], ["Sepia layer", "contrast", "", _cb0yfy_37], ["Blur layer", "contrast", "", _cb0yfy_38], ["Clear layer (stops adjustments above)", "contrast", "", _cb0yfy_39], ["Brush", "paintbrush", "B", tool("brush")], ["Eraser", "eraser", "E", tool("eraser")], ["Crop the page", "frame", "C", tool("crop")], ["Zoom", "search", "Z", tool("zoom")], ["Play animations (prototype)", "play", "", _cb0yfy_40], ["Interactive website (.html)", "download", "", _cb0yfy_41], ["Undo", "undo", "Ctrl Z", _cb0yfy_42], ["Redo", "redo", "Ctrl Shift Z", _cb0yfy_43], ["Share live", "users", "", _cb0yfy_44], ["Resize the page", "expand", "", _cb0yfy_45], ["Open a design file", "folder", "", _cb0yfy_46], ["Download PNG", "download", "", _cb0yfy_47], ["Download PNG 2x", "download", "", _cb0yfy_48], ["Download JPG", "download", "", _cb0yfy_49], ["Download all pages as PDF", "download", "", _cb0yfy_50], ["Save the design file", "download", "", _cb0yfy_51], ["Fit the page", "scan", "", _cb0yfy_52], ["Zoom in", "plus", "", _cb0yfy_53], ["Zoom out", "minus", "", _cb0yfy_54], ["Select all", "copy", "Ctrl A", key("a", {"ctrlKey": True})], ["Duplicate", "copy", "Ctrl D", key("d", {"ctrlKey": True})], ["Group", "group", "Ctrl G", key("g", {"ctrlKey": True})], ["Ungroup", "ungroup", "Ctrl Shift G", key("g", {"ctrlKey": True, "shiftKey": True})], ["Delete", "trash", "Delete", key("Delete")], ["Add a page", "plus", "", _cb0yfy_55], ["Go to Home", "house", "", _cb0yfy_56]]
    return c
def score(name, q):
    name = name.toLowerCase()
    if not q:
        return 1
    if name == q:
        return 100
    if name.indexOf(q) == 0:
        return 80
    def _cb0yfy_57(w):
        return w.indexOf(q) == 0
    if name.split(regex("\\s+", "")).some(_cb0yfy_57):
        return 60
    if name.indexOf(q) >= 0:
        return 40
    i = 0
    cfor var k = 0; (k < name.length) and (i < q.length); k += 1:
        if name[k] == q[i]:
            i += 1
    return 10 if (i == q.length) else 0
open = False
back = None
sel = 0
shown = []
def close():
    if not back:
        return
    var b = back
    back = None
    open = False
    b.classList.remove("in")
    b.classList.add("out")
    def _cb0yfy_58():
        b.remove()
    setTimeout(_cb0yfy_58, 180)
    document.removeEventListener("keydown", onKey, True)
def show():
    if open:
        return
    open = True
    back = document.createElement("div")
    back.className = "cmdk-back"
    back.innerHTML = ("<div class=\"cmdk\" role=\"dialog\" aria-label=\"Command search\"><div class=\"cmdk-in\">" + V("search")) + "<input type=\"text\" placeholder=\"Search tools and commands\" spellcheck=\"false\" autocomplete=\"off\"><button class=\"cmdk-x\" type=\"button\">esc</button></div><div class=\"cmdk-h\"></div><div class=\"cmdk-l\"></div><div class=\"cmdk-f\">↑↓ to navigate · ↵ to run · esc to close</div></div>"
    document.body.appendChild(back)
    def _cb0yfy_59():
        back.classList.add("in")
    requestAnimationFrame(_cb0yfy_59)
    inp = back.querySelector("input")
    inp.focus()
    render("")
    def _cb0yfy_60():
        sel = 0
        render(inp.value.trim().toLowerCase())
    inp.addEventListener("input", _cb0yfy_60)
    def _cb0yfy_61(e):
        if e.target == back:
            close()
    back.addEventListener("pointerdown", _cb0yfy_61)
    back.querySelector(".cmdk-x").onclick = close
    document.addEventListener("keydown", onKey, True)
def render(q):
    def _cb0yfy_62(c):
        return {"c": c, "s": score(c[0], q)}
    def _cb0yfy_63(x):
        return x.s > 0
    def _cb0yfy_64(a, b):
        return b.s - a.s
    all = cmds().map(_cb0yfy_62).filter(_cb0yfy_63).sort(_cb0yfy_64)
    def _cb0yfy_65(x):
        return x.c
    shown = all.map(_cb0yfy_65).slice(0, 40)
    back.querySelector(".cmdk-h").textContent = "Search results" if q else "Tools and commands"
    l = back.querySelector(".cmdk-l")
    def _cb0yfy_66(c, i):
        return ((((((((((("<div class=\"cmdk-i" + (" on" if (i == sel) else "")) + "\" data-i=\"") + i) + "\" style=\"--i:") + Math.min(i, 12)) + "\">") + V(c[1])) + "<b>") + c[0]) + "</b>") + ((("<kbd>" + c[2]) + "</kbd>") if c[2] else "")) + "</div>"
    l.innerHTML = shown.map(_cb0yfy_66).join("") if shown.length else "<div class=\"cmdk-none\">Nothing matches that</div>"
    def _cb0yfy_67(r):
        def _cb0yfy_68():
            sel = +r.dataset.i
            mark()
        r.onmouseenter = _cb0yfy_68
        def _cb0yfy_69():
            run(+r.dataset.i)
        r.onclick = _cb0yfy_69
    l.querySelectorAll(".cmdk-i").forEach(_cb0yfy_67)
def mark():
    def _cb0yfy_70(r, i):
        r.classList.toggle("on", i == sel)
    back.querySelectorAll(".cmdk-i").forEach(_cb0yfy_70)
    on = back.querySelector(".cmdk-i.on")
    if on and on.scrollIntoView:
        on.scrollIntoView({"block": "nearest"})
def run(i):
    c = shown[i]
    if not c:
        return
    close()
    def _cb0yfy_71():
        try:
            c[3]()
        except Exception as e:
            pass
    setTimeout(_cb0yfy_71, 120)
def onKey(e):
    if not open:
        return
    if e.key == "Escape":
        e.preventDefault()
        e.stopPropagation()
        close()
    elif e.key == "ArrowDown":
        e.preventDefault()
        sel = Math.min(shown.length - 1, sel + 1)
        mark()
    elif e.key == "ArrowUp":
        e.preventDefault()
        sel = Math.max(0, sel - 1)
        mark()
    elif e.key == "Enter":
        e.preventDefault()
        e.stopPropagation()
        run(sel)
def _cb0yfy_72(e):
    t = e.target
    typing = t and (regex("^(INPUT|TEXTAREA|SELECT)$", "").test(t.tagName) or t.isContentEditable)
    if (e.ctrlKey or e.metaKey) and (e.key.toLowerCase() == "k"):
        e.preventDefault()
        close() if open else show()
    elif ((((e.key == "/") and (not typing)) and (not e.ctrlKey)) and (not e.metaKey)) and (not open):
        e.preventDefault()
        show()
document.addEventListener("keydown", _cb0yfy_72)
# a small search button in the top bar
top = $("top")
dl = $("resize")
if top and dl:
    var b = document.createElement("button")
    b.className = "btn"
    b.type = "button"
    b.title = "Search tools and commands (Ctrl K)"
    b.innerHTML = V("search") + "<span class=\"kk\">Search</span><kbd class=\"kk2\">Ctrl K</kbd>"
    b.onclick = show
    top.insertBefore(b, dl.previousElementSibling if (dl.previousElementSibling and (dl.previousElementSibling.className == "vr")) else dl)
window.PallyCommand = {"open": show}
