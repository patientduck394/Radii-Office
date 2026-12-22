# radix: js
js("\"use strict\"")
# ========================================================
# INKPATH NOVA: the Nova layout for the vector editor.
# Its own DOM and CSS (nova-inkpath.css), driven by Inkpath's own tools and commands, so nothing is reimplemented:
# a dock of tool groups, a top bar with a command palette, a floating capsule for the selected shape,
# flyout panels, a status pill. The old toolbox, toolbar and inspector stay in the page (hidden or restyled).
# Icons: Vadivam first, then Gravity UI, then Lucide (nova-icons.js, with its licence notices);
# the drawing-tool icons are Inkpath's own.
# Switch: localStorage inkpath_layout = 'nova' (default is the classic layout).
# ========================================================
def _cbeice_1():
    js("'use strict'")
    LAYOUT_KEY = "inkpath_layout"
    DARK_KEY = "inkpath_nova_dark"
    INSP_KEY = "inkpath_nova_inspector"
    ICONS = window.NovaIcons or {}
    def _cbeice_2(name):
        return window[name]
    g = _cbeice_2
    # Inkpath's functions are globals
    def _cbeice_3(s):
        def _cbeice_4(c):
            return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c]
        return String("" if (s == None) else s).replace(regex("[&<>\"]", "g"), _cbeice_4)
    esc = _cbeice_3
    def _cbeice_5(tag, cls, html):
        n = document.createElement(tag)
        if cls:
            n.className = cls
        if html != None:
            n.innerHTML = html
        return n
    el = _cbeice_5
    on = False
    timer = 0
    lastSig = ""
    root = None
    nodes = {}
    flyBtn = None
    # ---------- icons ----------
    def ic(name, cls):
        d = ICONS[name]
        if not d:
            return ""
        if d[0] == "g":
            return ((("<svg class=\"ik-ic ik-g" + ((" " + cls) if cls else "")) + "\" viewBox=\"0 0 16 16\" fill=\"currentColor\" aria-hidden=\"true\">") + d[1]) + "</svg>"
        return ((("<svg class=\"ik-ic" + ((" " + cls) if cls else "")) + "\" viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.8\" stroke-linecap=\"round\" stroke-linejoin=\"round\" aria-hidden=\"true\">") + d[1]) + "</svg>"
    # a drawing tool wears the icon Inkpath already has for it
    def toolIc(tool):
        b = document.getElementById("btn-" + tool)
        s = b and b.querySelector("svg")
        if not s:
            return ic("shapes")
        c = s.cloneNode(True)
        c.setAttribute("class", "ik-ic")
        c.removeAttribute("width")
        c.removeAttribute("height")
        c.setAttribute("aria-hidden", "true")
        return c.outerHTML
    # ---------- the commands (all of them are Inkpath's own functions) ----------
    def _cbeice_6(name):
        a = Array.prototype.slice.call(arguments, 1)
        def _cbeice_7(ev):
            f = g(name)
            if (typeof(f)) == "function":
                return f.apply(None, a.concat([ev] if (ev and ev.type) else []))
        return _cbeice_7
    call = _cbeice_6
    def _cbeice_8(t):
        def _cbeice_9():
            f = g("setTool")
            if (typeof(f)) == "function":
                f(t)
        return _cbeice_9
    tool = _cbeice_8
    def sections():
        def _cbeice_10(id, label):
            return {"id": "tool-" + id, "label": label, "icon": toolIc(id), "tool": id, "run": tool(id)}
        T = _cbeice_10
        def _cbeice_11(ev):
            f = g("toggleFxWindow")
            if (typeof(f)) == "function":
                f(ev)
        def _cbeice_12():
            if window.inkpathAnim:
                window.inkpathAnim.toggle()
        def _cbeice_13():
            if window.RadiiDocs:
                window.RadiiDocs.openDialog()
        def _cbeice_14():
            f = document.getElementById("file-kv")
            if f:
                f.click()
        def _cbeice_15():
            f = document.getElementById("file-svg")
            if f:
                f.click()
        def _cbeice_16():
            f = g("openCssToSvg") or window.openCssToSvg
            if (typeof(f)) == "function":
                f()
        return {"shapes": {"title": "Shapes", "icon": "shapes", "groups": [{"name": "Draw a shape", "items": [T("rect", "Rectangle"), T("circle", "Circle"), T("ellipse", "Ellipse"), T("triangle", "Triangle"), T("polygon", "Star / Polygon"), T("line", "Line")]}]}, "tools": {"title": "More tools", "icon": "wand", "groups": [{"name": "Tools", "items": [T("gradient", "Gradient"), T("eyedropper", "Eyedropper"), T("eraser", "Eraser"), T("zoom", "Zoom / Focus")]}]}, "arrange": {"title": "Shape tools", "icon": "layout", "groups": [{"name": "Edit", "items": [{"id": "undo", "label": "Undo", "icon": ic("undo"), "run": call("undo")}, {"id": "redo", "label": "Redo", "icon": ic("redo"), "run": call("redo")}, {"id": "duplicate", "label": "Duplicate", "icon": ic("duplicate"), "run": call("duplicateSelected"), "sel": True}, {"id": "delete", "label": "Delete", "icon": ic("trash"), "run": call("deleteSelectedObject"), "sel": True}, {"id": "topath", "label": "Convert to Path", "icon": ic("pen"), "run": call("convertToPathMenu"), "sel": True}]}, {"name": "Boolean", "items": [{"id": "union", "label": "Union", "icon": ic("plus"), "run": call("doBooleanOp", "union"), "sel": True}, {"id": "subtract", "label": "Subtract", "icon": ic("minus"), "run": call("doBooleanOp", "subtract"), "sel": True}, {"id": "intersect", "label": "Intersect", "icon": ic("cube"), "run": call("doBooleanOp", "intersect"), "sel": True}, {"id": "exclude", "label": "Exclude", "icon": ic("x"), "run": call("doBooleanOp", "exclude"), "sel": True}]}, {"name": "Clip and mask", "items": [{"id": "clip", "label": "Clip", "icon": ic("capsule"), "run": call("doClip"), "sel": True}, {"id": "mask", "label": "Mask", "icon": ic("eye"), "run": call("doMask"), "sel": True}, {"id": "release", "label": "Release", "icon": ic("reset"), "run": call("releaseOp"), "sel": True}]}, {"name": "Stacking order", "items": [{"id": "front", "label": "To Front", "icon": ic("bringFront"), "run": call("moveLayer", "top"), "sel": True}, {"id": "up", "label": "Forward", "icon": ic("arrowUp"), "run": call("moveLayer", "up"), "sel": True}, {"id": "down", "label": "Backward", "icon": ic("arrowDown"), "run": call("moveLayer", "down"), "sel": True}, {"id": "back", "label": "To Back", "icon": ic("background"), "run": call("moveLayer", "bottom"), "sel": True}]}]}, "effects": {"title": "Effects", "icon": "effects", "groups": [{"name": "Look and motion", "items": [{"id": "filters", "label": "Filters Studio", "icon": ic("droplets"), "run": _cbeice_11}, {"id": "animate", "label": "Animate", "icon": ic("play"), "run": _cbeice_12}]}]}, "file": {"title": "File", "icon": "file", "groups": [{"name": "Drawings", "items": [{"id": "docs", "label": "Documents", "icon": ic("folder"), "run": _cbeice_13}, {"id": "clear", "label": "Clear Canvas", "icon": ic("trash"), "run": call("clearCanvas")}]}, {"name": "Import", "items": [{"id": "impkv", "label": "Import .KV", "icon": ic("import"), "run": _cbeice_14}, {"id": "impsvg", "label": "Import SVG", "icon": ic("import"), "run": _cbeice_15}, {"id": "css", "label": "CSS to SVG", "icon": ic("css"), "run": _cbeice_16}]}, {"name": "Export", "items": [{"id": "expsvg", "label": "Export SVG", "icon": ic("export"), "run": call("exportSVG")}, {"id": "exppng", "label": "Export PNG", "icon": ic("image"), "run": call("exportPNG")}, {"id": "expkv", "label": "Export .KV", "icon": ic("save"), "run": call("exportKV")}]}]}}
    # ---------- the flyout panel ----------
    flyEl = None
    flyKey = ""
    def closeFly():
        if flyEl:
            flyEl.remove()
            flyEl = None
        if flyBtn:
            flyBtn.classList.remove("ik-open")
        flyBtn = None
        flyKey = ""
    def openFly(key, btn):
        if flyKey == key:
            closeFly()
            return
        closeFly()
        sec = sections()[key]
        if not sec:
            return
        p = el("div", "ik ik-fly")
        p.innerHTML = ((((("<div class=\"ik-fly-h\"><span class=\"ik-fly-ic\">" + ic(sec.icon)) + "</span><b>") + esc(sec.title)) + "</b><button type=\"button\" class=\"ik-t ik-sq\" data-x title=\"Close\">") + ic("x")) + "</button></div>"
        def _cbeice_17(gr):
            box = el("div", "ik-card", ("<div class=\"ik-cap\">" + esc(gr.name)) + "</div>")
            grid = el("div", "ik-grid")
            def _cbeice_18(it):
                b = el("button", "ik-t ik-tile", ((it.icon + "<span>") + esc(it.label)) + "</span>")
                b.type = "button"
                b.title = it.label
                b.dataset.id = it.id
                if it.tool:
                    b.dataset.tool = it.tool
                if it.sel:
                    b.dataset.sel = "1"
                def _cbeice_19(e):
                    e.stopPropagation()
                    try:
                        it.run(e)
                    except Exception as err:
                        console.error(err)
                    if (((it.tool or (it.id == "filters")) or (it.id == "animate")) or (it.id == "docs")) or regex("^(imp|exp)", "").test(it.id):
                        closeFly()
                    sync(True)
                b.addEventListener("click", _cbeice_19)
                grid.appendChild(b)
            gr.items.forEach(_cbeice_18)
            box.appendChild(grid)
            p.appendChild(box)
        sec.groups.forEach(_cbeice_17)
        p.querySelector("[data-x]").addEventListener("click", closeFly)
        document.body.appendChild(p)
        r = btn.getBoundingClientRect()
        p.style.left = (r.right + 10) + "px"
        p.style.top = Math.max(8, Math.min((window.innerHeight - p.offsetHeight) - 8, r.top)) + "px"
        flyEl = p
        flyKey = key
        flyBtn = btn
        btn.classList.add("ik-open")
        sync(True)
    # ---------- the command palette ----------
    palEl = None
    def closePalette():
        if palEl:
            palEl.remove()
            palEl = None
    def commandIndex():
        out = []
        S = sections()
        def _cbeice_20(k):
            def _cbeice_21(gr):
                def _cbeice_22(it):
                    out.push({"label": it.label, "where": S[k].title, "icon": it.icon, "run": it.run})
                gr.items.forEach(_cbeice_22)
            S[k].groups.forEach(_cbeice_21)
        Object.keys(S).forEach(_cbeice_20)
        def _cbeice_23(t):
            out.push({"label": t[1], "where": "Tools", "icon": toolIc(t[0]), "run": tool(t[0])})
        [["select", "Select"], ["node", "Edit Nodes"], ["bezier", "Bezier Pen"], ["text", "Text"]].forEach(_cbeice_23)
        out.push({"label": "Dark or light Nova", "where": "Layout", "icon": ic("moon"), "run": toggleDark})
        def _cbeice_24():
            setLayout("classic")
        out.push({"label": "Back to the classic layout", "where": "Layout", "icon": ic("layout"), "run": _cbeice_24})
        out.push({"label": "Show or hide the Inspector", "where": "Layout", "icon": ic("panelRight"), "run": toggleInspector})
        return out
    def openPalette():
        closePalette()
        closeFly()
        all = commandIndex()
        p = el("div", "ik ik-pal-wrap", ("<div class=\"ik-pal\"><div class=\"ik-pal-in\">" + ic("search")) + "<input type=\"text\" placeholder=\"Jump to a tool or command\" spellcheck=\"false\" autocomplete=\"off\"><kbd>esc</kbd></div><div class=\"ik-pal-list\"></div></div>")
        inp = p.querySelector("input")
        list = p.querySelector(".ik-pal-list")
        idx = 0
        shown = []
        def paint():
            q = inp.value.trim().toLowerCase()
            def _cbeice_25(c):
                return (not q) or (((c.label + " ") + c.where).toLowerCase().indexOf(q) != (-1))
            shown = all.filter(_cbeice_25).slice(0, 40)
            if idx >= shown.length:
                idx = Math.max(0, shown.length - 1)
            list.innerHTML = ""
            if not shown.length:
                list.innerHTML = "<div class=\"ik-pal-none\">Nothing matches that!</div>"
            def _cbeice_26(c, i):
                b = el("button", "ik-pal-item" + (" kb" if (i == idx) else ""), ((((("<span class=\"ik-pal-ic\">" + c.icon) + "</span><span class=\"ik-pal-l\">") + esc(c.label)) + "</span><em>") + esc(c.where)) + "</em>")
                b.type = "button"
                def _cbeice_27():
                    idx = i
                    def _cbeice_28(n, j):
                        n.classList.toggle("kb", j == i)
                    list.querySelectorAll(".ik-pal-item").forEach(_cbeice_28)
                b.addEventListener("mouseenter", _cbeice_27)
                def _cbeice_29():
                    run(c)
                b.addEventListener("click", _cbeice_29)
                list.appendChild(b)
            shown.forEach(_cbeice_26)
        def run(c):
            closePalette()
            try:
                c.run({})
            except Exception as e:
                console.error(e)
            sync(True)
        def _cbeice_30():
            idx = 0
            paint()
        inp.addEventListener("input", _cbeice_30)
        def _cbeice_31(e):
            if e.key == "Escape":
                closePalette()
                e.preventDefault()
            elif e.key == "ArrowDown":
                idx = Math.min(shown.length - 1, idx + 1)
                paint()
                e.preventDefault()
            elif e.key == "ArrowUp":
                idx = Math.max(0, idx - 1)
                paint()
                e.preventDefault()
            elif (e.key == "Enter") and shown[idx]:
                run(shown[idx])
                e.preventDefault()
        inp.addEventListener("keydown", _cbeice_31)
        def _cbeice_32(e):
            if e.target == p:
                closePalette()
        p.addEventListener("mousedown", _cbeice_32)
        document.body.appendChild(p)
        palEl = p
        paint()
        inp.focus()
    # ---------- colors and the selected shape ----------
    def sel():
        try:
            def _cbeice_33(i):
                return objects[i]
            return selectedIndices.map(_cbeice_33).filter(Boolean)
        except Exception as e:
            return []
    def hex6(c):
        if ((typeof(c)) != "string") or (not regex("^#", "").test(c)):
            return None
        s = c.slice(1)
        if (s.length == 3) or (s.length == 4):
            def _cbeice_34(x):
                return x + x
            s = s.split("").map(_cbeice_34).join("")
        return ("#" + s.slice(0, 6).toLowerCase()) if (s.length >= 6) else None
    def alphaOf(c):
        return c.slice(7) if (((typeof(c)) == "string") and regex("^#[0-9a-f]{8}$", "i").test(c)) else "ff"
    def paint(prop, rgb):
        objs = sel()
        if not objs.length:
            return
        typeProp = "fillType" if (prop == "fill") else "strokeType"
        def _cbeice_35(o):
            return (o[typeProp] == "none") or (o[prop] == "none")
        if objs.every(_cbeice_35):
            const f = g("setFillType" if (prop == "fill") else "setStrokeType")
            if (typeof(f)) == "function":
                f("color")
        keepA = alphaOf(objs[0][prop])
        pushHistory(True)
        applyColorToProp(prop, rgb + ("ff" if (keepA == "") else keepA))
        render()
    # ---------- the capsule: fill, stroke, width, opacity for whatever is selected ----------
    def buildCapsule():
        c = el("div", "ik ik-capsule")
        in_ = el("div", "ik-capsule-in")
        def swatch(prop, label):
            w = el("label", "ik-sw", ((("<span class=\"ik-swl\">" + label) + "</span><i class=\"ik-chip\"></i><input type=\"color\" aria-label=\"") + label) + " color\">")
            inp = w.querySelector("input")
            def _cbeice_36():
                paint(prop, inp.value)
                w.querySelector(".ik-chip").style.background = inp.value
            inp.addEventListener("input", _cbeice_36)
            nodes[prop] = {"w": w, "inp": inp, "chip": w.querySelector(".ik-chip")}
            return w
        in_.appendChild(swatch("fill", "Fill"))
        in_.appendChild(swatch("stroke", "Stroke"))
        wd = el("label", "ik-num", "<span>Width</span><input type=\"number\" min=\"0\" max=\"50\" step=\"0.5\">")
        def _cbeice_37(e):
            v = parseFloat(e.target.value)
            if isNaN(v):
                return
            pushHistory(False)
            def _cbeice_38(o):
                o.strokeWidth = Math.max(0, Math.min(50, v))
            sel().forEach(_cbeice_38)
            render()
        wd.querySelector("input").addEventListener("input", _cbeice_37)
        nodes.width = wd.querySelector("input")
        in_.appendChild(wd)
        op = el("label", "ik-num ik-op", "<span>Opacity</span><input type=\"range\" min=\"0\" max=\"1\" step=\"0.05\"><b>100</b>")
        def _cbeice_39(e):
            v = parseFloat(e.target.value)
            op.querySelector("b").textContent = Math.round(v * 100)
            pushHistory(False)
            def _cbeice_40(o):
                o.opacity = v
            sel().forEach(_cbeice_40)
            render()
        op.querySelector("input").addEventListener("input", _cbeice_39)
        nodes.opacity = op.querySelector("input")
        nodes.opv = op.querySelector("b")
        in_.appendChild(op)
        in_.appendChild(el("span", "ik-csep"))
        def _cbeice_41(a):
            b = el("button", "ik-t ik-sq", ic(a[1]))
            b.type = "button"
            b.title = a[2]
            def _cbeice_42():
                call("moveLayer", a[3])()
                sync(True)
            b.addEventListener("click", _cbeice_42)
            in_.appendChild(b)
        [["front", "bringFront", "To Front", "top"], ["up", "arrowUp", "Forward", "up"], ["down", "arrowDown", "Backward", "down"], ["back", "background", "To Back", "bottom"]].forEach(_cbeice_41)
        in_.appendChild(el("span", "ik-csep"))
        def _cbeice_43(a):
            b = el("button", "ik-t ik-sq", ic(a[1]))
            b.type = "button"
            b.title = a[2]
            def _cbeice_44():
                call(a[0])()
                sync(True)
            b.addEventListener("click", _cbeice_44)
            in_.appendChild(b)
        [["duplicateSelected", "duplicate", "Duplicate"], ["deleteSelectedObject", "trash", "Delete"]].forEach(_cbeice_43)
        c.appendChild(in_)
        nodes.capsule = c
        return c
    # ---------- the dock ----------
    def dockButton(label, iconHtml, title, handler, key):
        b = el("button", "ik-d", ((iconHtml + "<span>") + esc(label)) + "</span>")
        b.type = "button"
        b.title = title or label
        if key:
            b.dataset.k = key
        def _cbeice_45(e):
            e.stopPropagation()
            handler(b, e)
        b.addEventListener("click", _cbeice_45)
        return b
    def build():
        root = el("div", "ik ik-root")
        # dock
        dock = el("nav", "ik ik-dock")
        dock.id = "ik-dock"
        logo = el("button", "ik-logo", "<img src=\"favicon-96.png\" alt=\"\">")
        logo.type = "button"
        logo.title = "Your drawings"
        def _cbeice_46():
            if window.RadiiDocs:
                window.RadiiDocs.openDialog()
        logo.addEventListener("click", _cbeice_46)
        dock.appendChild(logo)
        main = el("div", "ik-dock-main")
        def _cbeice_47(t, label, title):
            def _cbeice_48():
                closeFly()
                tool(t)()
                sync(True)
            return dockButton(label, toolIc(t), title, _cbeice_48, "tool-" + t)
        toolBtn = _cbeice_47
        main.appendChild(toolBtn("select", "Select", "Select, move and transform"))
        main.appendChild(toolBtn("node", "Nodes", "Edit nodes"))
        main.appendChild(toolBtn("bezier", "Pen", "Bezier pen"))
        def _cbeice_49(b):
            openFly("shapes", b)
        main.appendChild(dockButton("Shapes", ic("shapes"), "Rectangle, circle, star and more", _cbeice_49, "fly-shapes"))
        main.appendChild(toolBtn("text", "Text", "Text tool"))
        def _cbeice_50(b):
            openFly("tools", b)
        main.appendChild(dockButton("Tools", ic("wand"), "Eyedropper, eraser, zoom", _cbeice_50, "fly-tools"))
        def _cbeice_51(b):
            openFly("arrange", b)
        main.appendChild(dockButton("Arrange", ic("layout"), "Edit, boolean ops, clip and mask, stacking", _cbeice_51, "fly-arrange"))
        def _cbeice_52(b):
            openFly("effects", b)
        main.appendChild(dockButton("Effects", ic("effects"), "Filters and animation", _cbeice_52, "fly-effects"))
        def _cbeice_53():
            closeFly()
            if window.inkpathPro:
                window.inkpathPro.toggle()
        main.appendChild(dockButton("Pro", ic("ruler"), "Rulers, guides, align, path tools, artboards and export (Alt+P)", _cbeice_53, "fly-pro"))
        dock.appendChild(main)
        end = el("div", "ik-dock-end")
        def _cbeice_54(b):
            openFly("file", b)
        end.appendChild(dockButton("File", ic("file"), "Documents, import and export", _cbeice_54, "fly-file"))
        def _cbeice_55():
            toggleDark()
        nodes.themeBtn = dockButton("Theme", ic("sun" if document.body.classList.contains("ik-dark") else "moon"), "Light or dark Nova", _cbeice_55)
        end.appendChild(nodes.themeBtn)
        def _cbeice_56():
            setLayout("classic")
        end.appendChild(dockButton("Layout", ic("layout"), "Back to the classic layout", _cbeice_56))
        def _cbeice_57():
            toggleInspector()
        more = dockButton("Panel", ic("panelRight"), "Show or hide the Inspector", _cbeice_57)
        more.classList.add("ik-gray")
        end.appendChild(more)
        dock.appendChild(end)
        root.appendChild(dock)
        # top bar
        bar = el("header", "ik ik-bar")
        bar.id = "ik-bar"
        l = el("div", "ik-bar-l")
        name = el("button", "ik-docname", "Inkpath drawing")
        name.type = "button"
        name.title = "Open your drawings"
        def _cbeice_58():
            if window.RadiiDocs:
                window.RadiiDocs.openDialog()
        name.addEventListener("click", _cbeice_58)
        nodes.saved = el("span", "ik-saved", ic("check") + "<span>Saved</span>")
        l.appendChild(name)
        l.appendChild(nodes.saved)
        search = el("button", "ik-search", ((ic("search") + "<span>Jump to anything</span><kbd>") + ("⌘K" if regex("Mac", "i").test(navigator.platform) else "Ctrl K")) + "</kbd>")
        search.type = "button"
        search.addEventListener("click", openPalette)
        r = el("div", "ik-bar-r")
        def _cbeice_59(icon, title, fn, withLab):
            b = el("button", "ik-t ik-barbtn" + (" ik-withlab" if withLab else ""), ic(icon) + ((("<span>" + esc(withLab)) + "</span>") if withLab else ""))
            b.type = "button"
            b.title = title
            def _cbeice_60(e):
                fn(e)
                sync(True)
            b.addEventListener("click", _cbeice_60)
            return b
        barBtn = _cbeice_59
        r.appendChild(barBtn("undo", "Undo", call("undo")))
        r.appendChild(barBtn("redo", "Redo", call("redo")))
        try:
            if window.RadiiCollab and window.RadiiCollab.shareButton:
                r.appendChild(window.RadiiCollab.shareButton({"cls": "ik-share ik-t"}))
        except Exception as e:
            pass
        r.appendChild(barBtn("export", "Export as SVG", call("exportSVG"), "Export"))
        nodes.inspBtn = barBtn("panelRight", "Show or hide the Inspector", toggleInspector)
        r.appendChild(nodes.inspBtn)
        bar.appendChild(l)
        bar.appendChild(search)
        bar.appendChild(r)
        root.appendChild(bar)
        # capsule
        root.appendChild(buildCapsule())
        # status pill
        st = el("div", "ik ik-status")
        st.id = "ik-status"
        nodes.tool = el("b", "ik-tool", "SELECT")
        zm = el("button", "ik-t ik-sq", ic("minus"))
        zm.type = "button"
        zm.title = "Zoom out"
        def _cbeice_61():
            zoomBy(0.8)
        zm.addEventListener("click", _cbeice_61)
        zp = el("button", "ik-t ik-sq", ic("plus"))
        zp.type = "button"
        zp.title = "Zoom in"
        def _cbeice_62():
            zoomBy(1.25)
        zp.addEventListener("click", _cbeice_62)
        nodes.zoom = el("button", "ik-zoomv", "100%")
        nodes.zoom.type = "button"
        nodes.zoom.title = "Back to 100%"
        def _cbeice_63():
            zoomBy(0)
        nodes.zoom.addEventListener("click", _cbeice_63)
        nodes.xy = el("span", "ik-xy", "x 0 · y 0")
        nodes.count = el("span", "ik-count", "0 shapes")
        st.appendChild(nodes.tool)
        st.appendChild(el("span", "ik-ssep"))
        st.appendChild(zm)
        st.appendChild(nodes.zoom)
        st.appendChild(zp)
        st.appendChild(el("span", "ik-ssep"))
        st.appendChild(nodes.xy)
        st.appendChild(nodes.count)
        root.appendChild(st)
        document.body.appendChild(root)
    def zoomBy(f):
        global zoomLevel
        try:
            const rect = svg.getBoundingClientRect()
            const mx = rect.width / 2
            const my = rect.height / 2
            const wx = (mx - panOffset.x) / zoomLevel
            const wy = (my - panOffset.y) / zoomLevel
            const nz = 1 if (f == 0) else Math.max(0.2, Math.min(5, zoomLevel * f))
            if f == 0:
                panOffset.x = 0
                panOffset.y = 0
            else:
                panOffset.x = mx - (wx * nz)
                panOffset.y = my - (wy * nz)
            zoomLevel = nz
            applyTransform()
        except Exception as e:
            pass
    # ---------- keeping everything in step ----------
    def sync(force):
        if not on:
            return
        cur = "select"
        objs = []
        zl = 1
        try:
            cur = currentTool
            objs = sel()
            zl = zoomLevel
        except Exception as e:
            return
        o = objs[0]
        sig = [cur, selectedIndices.join(","), objects.length, [o.fill, o.stroke, o.strokeWidth, o.opacity, o.fillType, o.strokeType].join("|") if o else "", Math.round(zl * 100), flyKey].join(";")
        if (not force) and (sig == lastSig):
            return
        changedDoc = lastSig and (sig.split(";")[2] != lastSig.split(";")[2])
        lastSig = sig
        def _cbeice_64(b):
            b.classList.toggle("on", b.dataset.k == ("tool-" + cur))
        document.querySelectorAll("#ik-dock .ik-d[data-k^=\"tool-\"]").forEach(_cbeice_64)
        shapeTools = ["rect", "circle", "ellipse", "triangle", "polygon", "line"]
        moreTools = ["eyedropper", "eraser", "zoom"]
        fs = document.querySelector("#ik-dock [data-k=\"fly-shapes\"]")
        ft = document.querySelector("#ik-dock [data-k=\"fly-tools\"]")
        if fs:
            fs.classList.toggle("on", shapeTools.indexOf(cur) != (-1))
        if ft:
            ft.classList.toggle("on", moreTools.indexOf(cur) != (-1))
        if flyEl:
            def _cbeice_65(b):
                if b.dataset.tool:
                    b.classList.toggle("on", b.dataset.tool == cur)
                if b.dataset.sel:
                    b.disabled = not objs.length
            flyEl.querySelectorAll(".ik-tile").forEach(_cbeice_65)
        nodes.tool.textContent = String(cur).toUpperCase()
        nodes.zoom.textContent = Math.round(zl * 100) + "%"
        nodes.count.textContent = (objects.length + (" shape" if (objects.length == 1) else " shapes")) + (((" · " + objs.length) + " selected") if objs.length else "")
        nodes.capsule.classList.toggle("show", not (not objs.length))
        if o:
            def _cbeice_66(p):
                h = hex6(o[p])
                none = (not h) or (o[p + "Type"] == "none")
                n = nodes[p]
                n.chip.style.background = "transparent" if none else (h or "transparent")
                n.chip.classList.toggle("none", none)
                if h:
                    n.inp.value = h
            ["fill", "stroke"].forEach(_cbeice_66)
            if document.activeElement != nodes.width:
                nodes.width.value = "" if (o.strokeWidth == None) else o.strokeWidth
            if document.activeElement != nodes.opacity:
                nodes.opacity.value = 1 if (o.opacity == None) else o.opacity
            nodes.opv.textContent = Math.round((1 if (o.opacity == None) else o.opacity) * 100)
        if changedDoc:
            nodes.saved.classList.remove("blip")
            js(r"""void nodes.saved.offsetWidth;""")
            nodes.saved.classList.add("blip")
    # ---------- layout, dark mode, inspector ----------
    def toggleDark():
        d = not document.body.classList.contains("ik-dark")
        document.body.classList.toggle("ik-dark", d)
        try:
            localStorage.setItem(DARK_KEY, "1" if d else "0")
        except Exception as e:
            pass
        if nodes.themeBtn:
            nodes.themeBtn.querySelector("svg").outerHTML = ic("sun" if d else "moon")
    def toggleInspector():
        open = not document.body.classList.contains("ik-insp")
        document.body.classList.toggle("ik-insp", open)
        try:
            localStorage.setItem(INSP_KEY, "1" if open else "0")
        except Exception as e:
            pass
        if nodes.inspBtn:
            nodes.inspBtn.classList.toggle("on", open)
        try:
            window.dispatchEvent(new Event("resize"))
        except Exception as e:
            pass
    def currentLayout():
        try:
            return "classic" if (localStorage.getItem(LAYOUT_KEY) == "classic") else "nova"
        except Exception as e:
            return "nova"
    def setLayout(l):
        try:
            localStorage.setItem(LAYOUT_KEY, l)
        except Exception as e:
            pass
        apply()
    def enter():
        if on:
            return
        on = True
        dark = None
        insp = None
        try:
            dark = localStorage.getItem(DARK_KEY)
            insp = localStorage.getItem(INSP_KEY)
        except Exception as e:
            pass
        document.body.classList.add("ik-nova")
        document.body.classList.toggle("ik-dark", (dark == "1") or (((dark is null) and window.matchMedia) and matchMedia("(prefers-color-scheme: dark)").matches))
        document.body.classList.toggle("ik-insp", insp != "0")
        build()
        nodes.inspBtn.classList.toggle("on", document.body.classList.contains("ik-insp"))
        lastSig = ""
        sync(True)
        def _cbeice_67():
            sync(False)
        timer = setInterval(_cbeice_67, 180)
        try:
            window.dispatchEvent(new Event("resize"))
        except Exception as e:
            pass
    def leave():
        if not on:
            return
        on = False
        clearInterval(timer)
        closeFly()
        closePalette()
        if root:
            root.remove()
        root = None
        document.body.classList.remove("ik-nova", "ik-dark", "ik-insp")
        try:
            window.dispatchEvent(new Event("resize"))
        except Exception as e:
            pass
    def apply():
        # phones keep the classic layout
        if (currentLayout() == "nova") and (window.innerWidth >= 760):
            enter()
        else:
            leave()
        classicSwitch()
    # a way into Nova from the classic layout
    def classicSwitch():
        stack = document.querySelector(".aero-sidebar .pad-selection-stack")
        if not stack:
            return
        b = document.getElementById("ik-to-nova")
        if not b:
            b = el("button", "action-btn", "✨ Nova layout")
            b.id = "ik-to-nova"
            b.type = "button"
            b.title = "Switch to the Nova layout: a dock, a command bar and a floating style capsule"
            def _cbeice_68():
                setLayout("nova")
            b.addEventListener("click", _cbeice_68)
            stack.appendChild(b)
    def _cbeice_69(e):
        if not on:
            return
        if (((e.metaKey or e.ctrlKey) and (not e.shiftKey)) and (not e.altKey)) and (e.key.toLowerCase() == "k"):
            e.preventDefault()
            closePalette() if palEl else openPalette()
            return
        if e.key == "Escape":
            if palEl:
                closePalette()
            elif flyEl:
                closeFly()
    document.addEventListener("keydown", _cbeice_69)
    def _cbeice_70(e):
        if (not on) or (not flyEl):
            return
        if (not e.target.closest(".ik-fly")) and (not e.target.closest(".ik-dock")):
            closeFly()
    document.addEventListener("mousedown", _cbeice_70)
    def _cbeice_71(e):
        if (((not on) or (not nodes.xy)) or (not e.target.closest)) or (not e.target.closest("#viewport")):
            return
        try:
            const p = getMousePos(e)
            nodes.xy.textContent = (("x " + Math.round(p.x)) + " · y ") + Math.round(p.y)
        except Exception as err:
            pass
    document.addEventListener("mousemove", _cbeice_71)
    def _cbeice_72():
        if on and (window.innerWidth < 760):
            # stay: only a fresh load picks the classic layout on phones
            pass
    window.addEventListener("resize", _cbeice_72)
    def _cbeice_73():
        return on
    window.InkpathNova = {"enter": apply, "setLayout": setLayout, "openPalette": openPalette, "layout": currentLayout, "isOn": _cbeice_73}
    if document.readyState == "loading":
        document.addEventListener("DOMContentLoaded", apply)
    else:
        apply()
_cbeice_1()
