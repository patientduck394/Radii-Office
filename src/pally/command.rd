# radix: js strict wrap
# Pally Command search (Unlicense / CC0): press Ctrl K (or /) to find any tool or command by name. Arrow keys move, Enter runs, Esc closes.
P = window.Palette
X = window.PallyPro
if not P or not X:
    return
def fn_id(id):
    return document.getElementById(id)
$ = fn_id
def V(n):
    p = window.PHV_ALL and window.PHV_ALL[n]
    return "<svg viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.6\" stroke-linecap=\"round\" stroke-linejoin=\"round\" aria-hidden=\"true\">" + (p or "") + "</svg>"
def click(sel):
    var b = document.querySelector(sel)
    if b:
        b.click()
def tool(t):
    def fn():
        if window.PallyTools:
            PallyTools.set(t)
    return fn
def railBtn(title):
    def fn_2():
        var b = document.querySelector("#rail button[title=\"" + title + "\"]")
        if b:
            b.click()
    return fn_2
def key(k, o):
    def fn_3():
        document.dispatchEvent(KeyboardEvent("keydown", Object.assign({"key": k, "bubbles": True}, o or {})))
    return fn_3
def cmds():
    def fn_4():
        click("#file") or document.getElementById("file") and document.getElementById("file").click()
    def fn_5():
        if window.PallyLayerStyle:
            PallyLayerStyle()
    def fn_6():
        if window.PallyLayerStyle:
            PallyLayerStyle("drop")
    def fn_7():
        if window.PallyLayerStyle:
            PallyLayerStyle("inner")
    def fn_8():
        if window.PallyLayerStyle:
            PallyLayerStyle("oglow")
    def fn_9():
        if window.PallyLayerStyle:
            PallyLayerStyle("iglow")
    def fn_10():
        if window.PallyLayerStyle:
            PallyLayerStyle("outline")
    def fn_11():
        if window.PallyLayerStyle:
            PallyLayerStyle("overlay")
    def fn_12():
        if window.PallyLayerStyle:
            PallyLayerStyle("bevel")
    def fn_13():
        if window.PallyLayerStyle:
            PallyLayerStyle("blur")
    def fn_14():
        var b = document.querySelector("#rail button[title=\"Photo\"]")
        if b:
            b.click()
    def fn_15():
        if window.PallyTextPath:
            PallyTextPath.convert()
    def fn_16():
        if window.PallyTools:
            PallyTools.set("node")
    def fn_17():
        if Palette.newWhiteboard:
            Palette.newWhiteboard()
    def fn_18():
        if Palette.newSlides:
            Palette.newSlides()
    def fn_19():
        if window.PallySlides:
            PallySlides.present()
    def fn_20():
        if window.PallySlides:
            PallySlides.background()
    def fn_21():
        if window.PallySlides:
            PallySlides.add()
    def fn_22():
        if window.PallyLive:
            PallyLive.namePanel(document.getElementById("sharebtn") or document.body)
    def fn_23():
        if window.PallyLive:
            if PallyLive.isShared():
                PallyLive.stop()
            elif window.PallyPro and PallyPro.toast:
                PallyPro.toast("This design is not shared right now!")
    def fn_24():
        Palette.download("pngt")
    def fn_25():
        if window.PallyOffset:
            PallyOffset.panel(document.getElementById("rail") or document.body)
    def fn_26():
        if window.PallyChip:
            PallyChip.open()
    def fn_27():
        if window.PallyChip:
            PallyChip.disassemble()
    def fn_28():
        var b = document.getElementById("osnapset")
        if b and window.PallyPen:
            PallyPen.snapSettings(b)
    def fn_29():
        if window.PallyThemes:
            PallyThemes.open()
    def fn_30():
        if window.PallyThemes:
            PallyThemes.arrange(True)
    def fn_31():
        if window.PallyThemes:
            PallyThemes.reset()
    def fn_32():
        if window.PallyAdjustAdd:
            PallyAdjustAdd("huesat")
    def fn_33():
        if window.PallyAdjustAdd:
            PallyAdjustAdd("bc")
    def fn_34():
        if window.PallyAdjustAdd:
            PallyAdjustAdd("bw")
    def fn_35():
        if window.PallyAdjustAdd:
            PallyAdjustAdd("invert")
    def fn_36():
        if window.PallyAdjustAdd:
            PallyAdjustAdd("sepia")
    def fn_37():
        if window.PallyAdjustAdd:
            PallyAdjustAdd("blur")
    def fn_38():
        if window.PallyAdjustAdd:
            PallyAdjustAdd("clear")
    def fn_39():
        if window.PallyProto:
            PallyProto.play()
    def fn_40():
        if window.PallyProto:
            PallyProto.exportHtml()
    def fn_41():
        P.undo()
    def fn_42():
        P.redo()
    def fn_43():
        click("#sharebtn")
    def fn_44():
        click("#resize")
    def fn_45():
        click("#open")
    def fn_46():
        P.download("png")
    def fn_47():
        P.download("png2")
    def fn_48():
        P.download("jpg")
    def fn_49():
        P.download("pdf")
    def fn_50():
        P.download("json")
    def fn_51():
        click("#fit")
    def fn_52():
        click("#zin")
    def fn_53():
        click("#zout")
    def fn_54():
        click("#pages .addpg")
    def fn_55():
        click("#gohome")
    c = [["Select", "move", "V", tool("select")], ["Hand", "hand", "H", tool("hand")], ["Pen", "spline", "P", tool("pen")], ["Rectangle", "square", "R", tool("rect")], ["Ellipse", "circle", "O", tool("ellipse")], ["Line", "minus", "L", tool("line")], ["Text", "type", "T", tool("text")], ["Eyedropper", "pipette", "I", tool("eyedrop")], ["Image", "image", "U", fn_4], ["Layer Style (effects)", "sparkles", "", fn_5], ["Drop Shadow", "sparkles", "", fn_6], ["Inner Shadow", "sparkles", "", fn_7], ["Outer Glow", "sparkles", "", fn_8], ["Inner Glow", "sparkles", "", fn_9], ["Outline effect", "sparkles", "", fn_10], ["Color Overlay", "sparkles", "", fn_11], ["Bevel and Emboss", "sparkles", "", fn_12], ["Gaussian Blur", "sparkles", "", fn_13], ["Transform", "maximize", "", railBtn("Transform")], ["Arrange", "blocks", "", railBtn("Arrange")], ["Repeat", "repeat", "", railBtn("Repeat")], ["Mask", "crop", "", railBtn("Mask")], ["Adjust picture", "contrast", "", railBtn("Adjust")], ["Blend modes", "blend", "", railBtn("Blend")], ["Shape math", "combine", "", railBtn("Shape math")], ["Auto layout", "layout-grid", "Ctrl Shift A", railBtn("Auto layout")], ["Components", "component", "Ctrl Alt K", railBtn("Components")], ["Color styles", "palette", "", railBtn("Styles")], ["Grid and guides", "ruler", "", railBtn("Grid")], ["Pen snaps", "magnet", "", railBtn("Snaps")], ["Inspect (copy CSS)", "code", "", railBtn("Inspect")], ["Send to Flowbin", "share", "", railBtn("Flowbin")], ["Photo edit (light, color, curves)", "camera", "", fn_14], ["Text to path", "spline", "", fn_15], ["Node editor (A)", "contrast", "", fn_16], ["New whiteboard", "contrast", "", fn_17], ["New slides", "contrast", "", fn_18], ["Present slides (F5)", "contrast", "", fn_19], ["Slide background", "contrast", "", fn_20], ["Add a slide", "contrast", "", fn_21], ["Change my name", "contrast", "", fn_22], ["Stop sharing this design", "contrast", "", fn_23], ["Download with no background (transparent PNG)", "contrast", "", fn_24], ["Inset / Outset path", "contrast", "", fn_25], ["Keydown Insert (ask Lib)", "contrast", "", fn_26], ["Disassemble chip", "contrast", "", fn_27], ["Snap settings", "contrast", "", fn_28], ["Themes and layout", "contrast", "", fn_29], ["Show panel grips (move panels)", "contrast", "", fn_30], ["Put panels back", "contrast", "", fn_31], ["Hue/Saturation layer", "contrast", "", fn_32], ["Brightness/Contrast layer", "contrast", "", fn_33], ["Black and White layer", "contrast", "", fn_34], ["Invert layer", "contrast", "", fn_35], ["Sepia layer", "contrast", "", fn_36], ["Blur layer", "contrast", "", fn_37], ["Clear layer (stops adjustments above)", "contrast", "", fn_38], ["Brush", "paintbrush", "B", tool("brush")], ["Eraser", "eraser", "E", tool("eraser")], ["Crop the page", "frame", "C", tool("crop")], ["Zoom", "search", "Z", tool("zoom")], ["Play animations (prototype)", "play", "", fn_39], ["Interactive website (.html)", "download", "", fn_40], ["Undo", "undo", "Ctrl Z", fn_41], ["Redo", "redo", "Ctrl Shift Z", fn_42], ["Share live", "users", "", fn_43], ["Resize the page", "expand", "", fn_44], ["Open a design file", "folder", "", fn_45], ["Download PNG", "download", "", fn_46], ["Download PNG 2x", "download", "", fn_47], ["Download JPG", "download", "", fn_48], ["Download all pages as PDF", "download", "", fn_49], ["Save the design file", "download", "", fn_50], ["Fit the page", "scan", "", fn_51], ["Zoom in", "plus", "", fn_52], ["Zoom out", "minus", "", fn_53], ["Select all", "copy", "Ctrl A", key("a", {"ctrlKey": True})], ["Duplicate", "copy", "Ctrl D", key("d", {"ctrlKey": True})], ["Group", "group", "Ctrl G", key("g", {"ctrlKey": True})], ["Ungroup", "ungroup", "Ctrl Shift G", key("g", {"ctrlKey": True, "shiftKey": True})], ["Delete", "trash", "Delete", key("Delete")], ["Add a page", "plus", "", fn_54], ["Go to Home", "house", "", fn_55]]
    return c
def score(name, q):
    name = name.toLowerCase()
    if not q:
        return 1
    if name == q:
        return 100
    if name.indexOf(q) == 0:
        return 80
    def any_w(w):
        return w.indexOf(q) == 0
    if name.split(regex(r"\s+", "")).some(any_w):
        return 60
    if name.indexOf(q) >= 0:
        return 40
    i = 0
    cfor var k = 0; k < name.length and i < q.length; k += 1:
        if name[k] == q[i]:
            i += 1
    return 10 if i == q.length else 0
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
    def later():
        b.remove()
    setTimeout(later, 180)
    document.removeEventListener("keydown", onKey, True)
def show():
    if open:
        return
    open = True
    back = document.createElement("div")
    back.className = "cmdk-back"
    back.innerHTML = "<div class=\"cmdk\" role=\"dialog\" aria-label=\"Command search\"><div class=\"cmdk-in\">" + V("search") + "<input type=\"text\" placeholder=\"Search tools and commands\" spellcheck=\"false\" autocomplete=\"off\"><button class=\"cmdk-x\" type=\"button\">esc</button></div><div class=\"cmdk-h\"></div><div class=\"cmdk-l\"></div><div class=\"cmdk-f\">↑↓ to navigate · ↵ to run · esc to close</div></div>"
    document.body.appendChild(back)
    def frame_2():
        back.classList.add("in")
    requestAnimationFrame(frame_2)
    inp = back.querySelector("input")
    inp.focus()
    render("")
    def on_input():
        sel = 0
        render(inp.value.trim().toLowerCase())
    inp.addEventListener("input", on_input)
    def on_pointerdown(e):
        if e.target == back:
            close()
    back.addEventListener("pointerdown", on_pointerdown)
    back.querySelector(".cmdk-x").onclick = close
    document.addEventListener("keydown", onKey, True)
def render(q):
    def map_c(c):
        return {"c": c, "s": score(c[0], q)}
    def keep_x(x):
        return x.s > 0
    def compare_a(a, b):
        return b.s - a.s
    all = cmds().map(map_c).filter(keep_x).sort(compare_a)
    def map_x(x):
        return x.c
    shown = all.map(map_x).slice(0, 40)
    back.querySelector(".cmdk-h").textContent = "Search results" if q else "Tools and commands"
    l = back.querySelector(".cmdk-l")
    def map_c_2(c, i):
        return "<div class=\"cmdk-i" + (" on" if i == sel else "") + "\" data-i=\"" + i + "\" style=\"--i:" + Math.min(i, 12) + "\">" + V(c[1]) + "<b>" + c[0] + "</b>" + ("<kbd>" + c[2] + "</kbd>" if c[2] else "") + "</div>"
    l.innerHTML = shown.map(map_c_2).join("") if shown.length else "<div class=\"cmdk-none\">Nothing matches that</div>"
    def each_r(r):
        def onmouseenter_2():
            sel = +r.dataset.i
            mark()
        r.onmouseenter = onmouseenter_2
        def onclick_2():
            run(+r.dataset.i)
        r.onclick = onclick_2
    l.querySelectorAll(".cmdk-i").forEach(each_r)
def mark():
    def each_r_2(r, i):
        r.classList.toggle("on", i == sel)
    back.querySelectorAll(".cmdk-i").forEach(each_r_2)
    on = back.querySelector(".cmdk-i.on")
    if on and on.scrollIntoView:
        on.scrollIntoView({"block": "nearest"})
def run(i):
    c = shown[i]
    if not c:
        return
    close()
    def later_2():
        try:
            c[3]()
        except Exception as e:
            pass
    setTimeout(later_2, 120)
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
def on_keydown(e):
    t = e.target
    typing = t and (regex(r"^(INPUT|TEXTAREA|SELECT)$", "").test(t.tagName) or t.isContentEditable)
    if (e.ctrlKey or e.metaKey) and e.key.toLowerCase() == "k":
        e.preventDefault()
        close() if open else show()
    elif e.key == "/" and not typing and not e.ctrlKey and not e.metaKey and not open:
        e.preventDefault()
        show()
document.addEventListener("keydown", on_keydown)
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
    top.insertBefore(b, dl.previousElementSibling if dl.previousElementSibling and dl.previousElementSibling.className == "vr" else dl)
window.PallyCommand = {"open": show}
