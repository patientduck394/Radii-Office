# radix: js
# =====================================================================
# Amber's PowerPoint layout! A ribbon (Home, Insert, Design, Transitions,
# Animations, Slide Show, View), a big zoomed slide, a Notes pane, an
# Animation Pane, a Slide Sorter and drag-to-reorder thumbnails, all on
# top of Amber's own slide engine. Amber Classic stays one click away!
# Loaded after slides-app.js, office-shell.js and
# amber-show.js!
# =====================================================================
def _cbuhkq_1():
    js("'use strict'")
    if ((not window.OfficeShell) or (not window.AmberShow)) or ((typeof(slides)) == "undefined"):
        return
    OS = window.OfficeShell
    SHOW = window.AmberShow
    FX = SHOW.EFFECTS
    TR = SHOW.TRANSITIONS
    PREF_KEY = "amber_ppt_prefs"
    def _cbuhkq_2():
        try:
            return JSON.parse(localStorage.getItem(PREF_KEY) or "{}") or {}
        except Exception as e:
            return {}
    prefs = Object.assign({"notes": True, "animPane": False, "zoom": 1, "sorter": False}, _cbuhkq_2())
    def savePrefs():
        try:
            localStorage.setItem(PREF_KEY, JSON.stringify(prefs))
        except Exception as e:
            pass
    def office():
        return document.body.classList.contains("os-office")
    # ---------- Model helpers ----------
    def _cbuhkq_3():
        return window.AmberPlus or {}
    PLUS = _cbuhkq_3
    def _cbuhkq_4():
        return window.AmberMore or {}
    MORE = _cbuhkq_4
    def _cbuhkq_5():
        return window.AmberKeydown or None
    KDA = _cbuhkq_5
    def slide():
        return slides[activeSlideIndex]
    def activeEl():
        if not activeElementId:
            return None
        def _cbuhkq_6(e):
            return e.id == activeElementId
        return slide().elements.find(_cbuhkq_6) or None
    def refresh():
        renderThumbnails()
        renderActiveSlide()
        OS.sync()
    def needEl(fn):
        def _cbuhkq_7():
            el = activeEl()
            if not el:
                OS.toast("Select an object on the slide first!")
                return
            fn(el)
        return _cbuhkq_7
    def uid(p):
        return (((p + "-") + Date.now().toString(36)) + "-") + Math.random().toString(36).slice(2, 7)
    def plain(html):
        d = document.createElement("div")
        d.innerHTML = html or ""
        return (d.textContent or "").trim()
    def editingSpan():
        if editingElementId is null:
            return None
        return document.querySelector(("#slide-canvas .slide-element[data-el-id=\"" + editingElementId) + "\"] .slide-text-content")
    # ---------- Clipboard (objects) ----------
    clip = None
    def copyEl(cut):
        el = activeEl()
        if not el:
            OS.toast("Select an object to copy!")
            return
        clip = JSON.parse(JSON.stringify(el))
        if cut:
            deleteActiveElement()
            OS.toast("Cut!")
        else:
            OS.toast("Copied!")
        OS.sync()
    def pasteEl():
        global activeElementId, editingElementId
        if not clip:
            OS.toast("Copy an object first!")
            return
        saveState()
        c = JSON.parse(JSON.stringify(clip))
        c.id = uid("el")
        c.morphId = None
        c.left = (c.left or 0) + 20
        c.top = (c.top or 0) + 20
        c.zIndex = slide().elements.length + 1
        def _cbuhkq_8(a, k):
            a.order = nextOrder() + k
        (c.anims or []).forEach(_cbuhkq_8)
        slide().elements.push(c)
        clip.left = c.left
        clip.top = c.top
        activeElementId = c.id
        editingElementId = None
        refresh()
    def duplicateEl():
        el = activeEl()
        if not el:
            OS.toast("Select an object to duplicate!")
            return
        keep = clip
        clip = JSON.parse(JSON.stringify(el))
        pasteEl()
        clip = keep
    # ---------- Slides ----------
    BG_DEFAULT = "linear-gradient(180deg, #fbbf24 0%, #d97706 100%)"
    def textEl(content, top, left, width, height, size, extra):
        return Object.assign({"id": uid("el"), "type": "text", "content": content, "top": top, "left": left, "width": width, "height": height, "zIndex": 1, "fontSize": size, "color": "#ffffff"}, extra or {})
    def _cbuhkq_9():
        return [textEl("CLICK TO ADD TITLE", 130, 110, 500, 64, "40px", {"textAlign": "center"}), textEl("Click to add subtitle", 210, 160, 400, 36, "20px", {"zIndex": 2, "textAlign": "center"})]
    def _cbuhkq_10():
        return [textEl("Slide Title", 30, 40, 640, 54, "32px"), textEl("• First point<br>• Second point<br>• Third point", 110, 50, 600, 230, "22px", {"zIndex": 2, "textAlign": "left"})]
    def _cbuhkq_11():
        return [textEl("Section Title", 150, 60, 600, 64, "44px", {"textAlign": "left"}), textEl("A short description", 226, 64, 560, 34, "18px", {"zIndex": 2, "textAlign": "left"})]
    def _cbuhkq_12():
        return [textEl("Slide Title", 30, 40, 640, 54, "32px"), textEl("• Left point<br>• Left point", 110, 40, 300, 220, "20px", {"zIndex": 2, "textAlign": "left"}), textEl("• Right point<br>• Right point", 110, 380, 300, 220, "20px", {"zIndex": 3, "textAlign": "left"})]
    def _cbuhkq_13():
        return [textEl("Slide Title", 30, 40, 640, 54, "32px")]
    def _cbuhkq_14():
        return []
    LAYOUTS = {"title": {"label": "Title Slide", "make": _cbuhkq_9}, "content": {"label": "Title and Content", "make": _cbuhkq_10}, "section": {"label": "Section Header", "make": _cbuhkq_11}, "two": {"label": "Two Content", "make": _cbuhkq_12}, "titleOnly": {"label": "Title Only", "make": _cbuhkq_13}, "blank": {"label": "Blank", "make": _cbuhkq_14}}
    def newSlide(kind):
        global activeSlideIndex, activeElementId, editingElementId
        saveState()
        L = LAYOUTS[kind] or LAYOUTS.content
        cur = slide()
        slides.splice(activeSlideIndex + 1, 0, {"id": uid("slide"), "title": L.label, "background": cur.background if cur else BG_DEFAULT, "elements": L.make(), "transition": JSON.parse(JSON.stringify(cur.transition)) if (cur and cur.transition) else None, "notes": "", "hidden": False})
        activeSlideIndex += 1
        activeElementId = None
        editingElementId = None
        refresh()
        flyInThumb()
    def duplicateSlide():
        global activeSlideIndex, activeElementId, editingElementId
        saveState()
        copy = JSON.parse(JSON.stringify(slide()))
        copy.id = uid("slide")
        # Morph matches the copies with their originals!
        def _cbuhkq_15(el):
            el.morphId = el.morphId or el.id
            el.id = uid("el")
        copy.elements.forEach(_cbuhkq_15)
        slides.splice(activeSlideIndex + 1, 0, copy)
        activeSlideIndex += 1
        activeElementId = None
        editingElementId = None
        refresh()
        flyInThumb()
        OS.toast("Duplicated! Move things around, then try the Morph transition!")
    def deleteSlide():
        if slides.length <= 1:
            OS.toast("A deck needs at least one slide!")
            return
        deleteCurrentSlide()
        OS.sync()
    def toggleHidden():
        saveState()
        slide().hidden = not slide().hidden
        refresh()
        OS.toast("Hidden slide: it is skipped in the slide show!" if slide().hidden else "Slide unhidden!")
    def moveSlide(from_, to):
        global activeSlideIndex
        if ((from_ == to) or (to < 0)) or (to >= slides.length):
            return
        saveState()
        const [s] = slides.splice(from_, 1)
        slides.splice(to, 0, s)
        activeSlideIndex = to
        refresh()
    def flyInThumb():
        def _cbuhkq_16():
            t = document.querySelectorAll("#thumbnail-strip .thumbnail-card")[activeSlideIndex]
            if t:
                t.classList.remove("am-thumb-in")
                js(r"""void t.offsetWidth;""")
                t.classList.add("am-thumb-in")
                t.scrollIntoView({"block": "nearest", "behavior": "smooth"})
        requestAnimationFrame(_cbuhkq_16)
    # ---------- Text ----------
    FONTS = [["", "Default"], ["JetBrains Mono", "JetBrains Mono"], ["Segoe UI", "Segoe UI"], ["Arial", "Arial"], ["Georgia", "Georgia"], ["Verdana", "Verdana"], ["Trebuchet MS", "Trebuchet MS"], ["Courier New", "Courier New"], ["Impact", "Impact"], ["Comic Sans MS", "Comic Sans MS"]]
    SIZES = [12, 14, 16, 18, 20, 24, 28, 32, 36, 40, 44, 48, 54, 60, 72, 96]
    def setProp(key, val):
        def _cbuhkq_17(el):
            saveState()
            if (val == "") or (val == None):
                del el[key]
            else:
                el[key] = val
            refresh()
        return needEl(_cbuhkq_17)
    def bumpSize(d):
        el = activeEl()
        if not el:
            OS.toast("Select a text box or shape first!")
            return
        cur = parseFloat(el.fontSize) or 18
        def _cbuhkq_18(s):
            return s > cur
        def _cbuhkq_19(s):
            return s < cur
        n = SIZES.find(_cbuhkq_18) if (d > 0) else SIZES.slice().reverse().find(_cbuhkq_19)
        if not n:
            n = (cur + 12) if (d > 0) else Math.max(8, cur - 2)
        changeActiveFontSize(n + "px")
        OS.sync()
    def wrapWhole(el, tag):
        re = new RegExp(((("^<" + tag) + ">([\\s\\S]*)</") + tag) + ">$", "i")
        c = String(el.content or "")
        el.content = c.replace(re, "$1") if re.test(c) else (((((("<" + tag) + ">") + c) + "</") + tag) + ">")
    def textStyle(cmd, tag):
        def _cbuhkq_20():
            span = editingSpan()
            if span:
                OS.restoreSelection()
                try:
                    document.execCommand(cmd)
                except Exception as e:
                    pass
                const el = activeEl()
                if el:
                    el.content = span.innerHTML
                    renderThumbnails()
                return
            def _cbuhkq_21(el):
                saveState()
                wrapWhole(el, tag)
                refresh()
            needEl(_cbuhkq_21)()
        return _cbuhkq_20
    def hasTag(tag):
        span = editingSpan()
        if span:
            try:
                return document.queryCommandState({"b": "bold", "i": "italic", "u": "underline", "s": "strikeThrough"}[tag])
            except Exception as e:
                return False
        el = activeEl()
        return not (not (el and new RegExp(("^<" + tag) + ">", "i").test(String(el.content or ""))))
    def clearText():
        def _cbuhkq_22(el):
            saveState()
            el.content = OS.esc(plain(el.content))
            del el.fontFamily
            del el.textAlign
            refresh()
        needEl(_cbuhkq_22)()
    COLORS = ["#ffffff", "#f8fafc", "#cbd5e1", "#64748b", "#334155", "#0f172a", "#000000", "#fbbf24", "#f59e0b", "#d97706", "#ef4444", "#ec4899", "#a855f7", "#6366f1", "#3b82f6", "#0ea5e9", "#06b6d4", "#14b8a6", "#22c55e", "#84cc16"]
    lastText = "#fbbf24"
    lastFill = "#38bdf8"
    def pickCustom(cur, cb):
        inp = document.createElement("input")
        inp.type = "color"
        inp.value = cur if regex("^#[0-9a-f]{6}$", "i").test(cur) else "#ffffff"
        inp.style.cssText = "position:fixed;left:-40px;top:0;opacity:0"
        document.body.appendChild(inp)
        def _cbuhkq_23():
            cb(inp.value)
            inp.remove()
        inp.addEventListener("change", _cbuhkq_23)
        def _cbuhkq_24():
            def _cbuhkq_25():
                inp.remove()
            setTimeout(_cbuhkq_25, 400)
        inp.addEventListener("blur", _cbuhkq_24)
        inp.click()
    def textColorMenu():
        def _cbuhkq_26(c):
            def _cbuhkq_27():
                lastText = c
                def _cbuhkq_28():
                    changeActiveTextColor(c)
                needEl(_cbuhkq_28)()
            return {"color": c, "title": c, "run": _cbuhkq_27}
        def _cbuhkq_29():
            el = activeEl()
            if not el:
                OS.toast("Select an object first!")
                return
            def _cbuhkq_30(c):
                lastText = c
                changeActiveTextColor(c)
            pickCustom(el.color, _cbuhkq_30)
        return [{"header": "Font Color"}, {"swatches": COLORS.map(_cbuhkq_26), "cols": 10}, {"sep": True}, {"label": "More Colors…", "icon": "palette", "run": _cbuhkq_29}]
    def fillMenu():
        def _cbuhkq_31(c):
            def _cbuhkq_32():
                lastFill = c
                applyFill(c)
            return {"color": c, "title": c, "run": _cbuhkq_32}
        def _cbuhkq_33():
            el = activeEl()
            if not el:
                OS.toast("Select a shape first!")
                return
            def _cbuhkq_34(c):
                lastFill = c
                applyFill(c)
            pickCustom(el.fillColor, _cbuhkq_34)
        return [{"header": "Shape Fill"}, {"swatches": COLORS.map(_cbuhkq_31), "cols": 10}, {"sep": True}, {"label": "More Colors…", "icon": "palette", "run": _cbuhkq_33}]
    def applyFill(c):
        el = activeEl()
        if (not el) or (el.type != "shape"):
            OS.toast("Select a shape to fill!")
            return
        changeActiveShapeColor(c)
        OS.sync()
    # ---------- Shapes ----------
    SHAPES = [["rect", "Rectangle"], ["rounded", "Rounded Rectangle"], ["circle", "Oval"], ["diamond", "Diamond"], ["triangle", "Triangle"], ["star", "Star"], ["heart", "Heart"], ["hexagon", "Hexagon"], ["arrow-right", "Right Arrow"], ["arrow-left", "Left Arrow"], ["speech", "Speech Bubble"], ["plus", "Plus"], ["chip", "Aero Chip"]]
    def shapeIcon(t):
        p = {"rect": "<rect x=\"3\" y=\"6\" width=\"18\" height=\"12\" rx=\"1\"/>", "rounded": "<rect x=\"3\" y=\"6\" width=\"18\" height=\"12\" rx=\"4\"/>", "circle": "<ellipse cx=\"12\" cy=\"12\" rx=\"9\" ry=\"7\"/>", "diamond": "<path d=\"M12 3l9 9-9 9-9-9z\"/>", "triangle": "<path d=\"M12 4l9 16H3z\"/>", "star": "<path d=\"M12 3l2.7 5.6 6.1.8-4.5 4.2 1.1 6-5.4-2.9-5.4 2.9 1.1-6-4.5-4.2 6.1-.8z\"/>", "heart": "<path d=\"M12 20s-8-5-8-11a4.5 4.5 0 0 1 8-2.5A4.5 4.5 0 0 1 20 9c0 6-8 11-8 11z\"/>", "hexagon": "<path d=\"M7 4h10l5 8-5 8H7l-5-8z\"/>", "arrow-right": "<path d=\"M3 9h11V5l7 7-7 7v-4H3z\"/>", "arrow-left": "<path d=\"M21 9H10V5l-7 7 7 7v-4h11z\"/>", "speech": "<path d=\"M4 5h16v10H10l-5 4v-4H4z\"/>", "plus": "<path d=\"M9 3h6v6h6v6h-6v6H9v-6H3V9h6z\"/>", "chip": "<rect x=\"2\" y=\"8\" width=\"20\" height=\"8\" rx=\"4\"/>"}[t] or ""
        return ("<svg class=\"os-ico\" viewBox=\"0 0 24 24\" fill=\"color-mix(in srgb, var(--os-accent) 22%, transparent)\" stroke=\"currentColor\" stroke-width=\"1.6\" stroke-linejoin=\"round\">" + p) + "</svg>"
    def shapesMenu():
        def _cbuhkq_35(s):
            def _cbuhkq_36():
                addShape(s[0])
                OS.sync()
            return {"html": shapeIcon(s[0]), "title": s[1], "run": _cbuhkq_36}
        return [{"header": "Shapes"}, {"cols": 7, "cls": "am-shape-grid", "swatches": SHAPES.map(_cbuhkq_35)}]
    def arrangeMenu():
        def _cbuhkq_37():
            changeLayer("front")
        def _cbuhkq_38():
            changeLayer("forward")
        def _cbuhkq_39():
            changeLayer("backward")
        def _cbuhkq_40():
            changeLayer("back")
        def _cbuhkq_41(el):
            saveState()
            el.left = Math.round((720 - (el.width or 120)) / 2)
            refresh()
        def _cbuhkq_42(el):
            saveState()
            el.top = Math.round((405 - (el.height or 60)) / 2)
            refresh()
        return [{"label": "Bring to Front", "icon": "bringFront", "run": needEl(_cbuhkq_37)}, {"label": "Bring Forward", "icon": "arrowUp", "run": needEl(_cbuhkq_38)}, {"label": "Send Backward", "icon": "arrowDown", "run": needEl(_cbuhkq_39)}, {"label": "Send to Back", "icon": "sendBack", "run": needEl(_cbuhkq_40)}, {"sep": True}, {"label": "Align Center (horizontal)", "icon": "aCenter", "run": needEl(_cbuhkq_41)}, {"label": "Align Middle (vertical)", "icon": "aJustify", "run": needEl(_cbuhkq_42)}]
    def insertText(content, extra):
        global activeElementId, editingElementId
        saveState()
        el = textEl(content, 300, 40, 260, 36, "16px", Object.assign({"zIndex": slide().elements.length + 1}, extra or {}))
        slide().elements.push(el)
        activeElementId = el.id
        editingElementId = None
        refresh()
    # ---------- Design ----------
    THEMES = [["Goldenrod Aero", "linear-gradient(180deg, #fbbf24 0%, #d97706 100%)"], ["Lime Aero", "linear-gradient(180deg, #a3e635 0%, #65a30d 100%)"], ["Aqua Gel", "linear-gradient(180deg, #38bdf8 0%, #0284c7 100%)"], ["Classic Glass", "linear-gradient(180deg, #ffffff 0%, #f1f5f9 100%)"], ["Sunset", "linear-gradient(135deg, #f97316 0%, #db2777 100%)"], ["Ocean", "linear-gradient(160deg, #0ea5e9 0%, #1e3a8a 100%)"], ["Violet", "linear-gradient(180deg, #a855f7 0%, #4c1d95 100%)"], ["Midnight", "linear-gradient(180deg, #1e293b 0%, #0f172a 100%)"], ["Mint", "linear-gradient(180deg, #6ee7b7 0%, #059669 100%)"], ["Rose", "linear-gradient(180deg, #fda4af 0%, #e11d48 100%)"], ["Paper", "linear-gradient(180deg, #fffbeb 0%, #fde68a 100%)"], ["Graphite", "linear-gradient(180deg, #52525b 0%, #18181b 100%)"]]
    themeSig = ""
    def themeGalleryItems():
        def _cbuhkq_43(t):
            def _cbuhkq_44():
                changeBackground(t[1])
                OS.sync()
            def _cbuhkq_45():
                return slide().background == t[1]
            return {"label": t[0], "title": t[0], "preview": ("<i class=\"am-theme-prev\" style=\"background:" + t[1]) + "\"><b>Aa</b></i>", "run": _cbuhkq_44, "active": _cbuhkq_45}
        return THEMES.map(_cbuhkq_43)
    def applyBgToAll():
        saveState()
        bg = slide().background
        def _cbuhkq_46(s):
            s.background = bg
        slides.forEach(_cbuhkq_46)
        refresh()
        OS.toast(("Background applied to all " + slides.length) + " slides!")
    def formatBackground():
        cur = slide().background
        m = String(cur).match(regex("#[0-9a-f]{6}", "gi")) or ["#fbbf24", "#d97706"]
        box = document.createElement("div")
        box.innerHTML = (((("<div class=\"am-bg-row\"><label class=\"os-field\"><span>Top color</span><input type=\"color\" id=\"am-bg-a\" value=\"" + m[0]) + "\"></label><label class=\"os-field\"><span>Bottom color</span><input type=\"color\" id=\"am-bg-b\" value=\"") + (m[1] or m[0])) + "\"></label></div>") + "<label class=\"os-check\"><input type=\"checkbox\" id=\"am-bg-solid\"><span>Solid color (use the top color only)</span></label><div class=\"am-bg-prev\" id=\"am-bg-prev\"></div>"
        def _cbuhkq_47():
            a = box.querySelector("#am-bg-a").value
            b = box.querySelector("#am-bg-b").value
            return a if box.querySelector("#am-bg-solid").checked else (((("linear-gradient(180deg, " + a) + " 0%, ") + b) + " 100%)")
        css = _cbuhkq_47
        def _cbuhkq_48():
            box.querySelector("#am-bg-prev").style.background = css()
        upd = _cbuhkq_48
        box.addEventListener("input", upd)
        box.addEventListener("change", upd)
        setTimeout(upd, 0)
        def _cbuhkq_49():
            return {"all": True, "css": css()}
        def _cbuhkq_50():
            return {"css": css()}
        def _cbuhkq_51(v):
            if not v:
                return
            changeBackground(v.css)
            if v.all:
                applyBgToAll()
        OS.dialog("Format Background", box, [{"label": "Cancel", "value": None}, {"label": "Apply to All", "value": _cbuhkq_49}, {"label": "Apply", "primary": True, "value": _cbuhkq_50}]).then(_cbuhkq_51)
    # ---------- Transitions ----------
    def curTr():
        return slide().transition or None
    def setTransition(type):
        saveState()
        if type == "none":
            slide().transition = None
        else:
            const old = slide().transition or {}
            slide().transition = {"type": type, "dir": (old.dir or "left") if TR[type].dirs else "left", "duration": old.duration or (1.2 if (type == "morph") else 0.8), "advanceAfter": old.advanceAfter if (old.advanceAfter != None) else None}
        refresh()
        if type != "none":
            SHOW.preview(activeSlideIndex, {"animations": False})
    def trDirMenu():
        t = curTr()
        if (not t) or (not TR[t.type].dirs):
            return [{"header": "This transition has no direction options!"}]
        names = {"left": "Vertical Out", "up": "Horizontal Out"} if (t.type == "split") else {"left": "From Right", "right": "From Left", "up": "From Bottom", "down": "From Top"}
        def _cbuhkq_52(d):
            def _cbuhkq_53():
                saveState()
                t.dir = d
                refresh()
                SHOW.preview(activeSlideIndex, {"animations": False})
            return {"label": names[d], "icon": {"left": "chevLeft", "right": "chevRight", "up": "arrowUp", "down": "arrowDown"}[d], "checked": t.dir == d, "run": _cbuhkq_53}
        return Object.keys(names).map(_cbuhkq_52)
    def applyTrToAll():
        saveState()
        t = curTr()
        def _cbuhkq_54(s):
            s.transition = JSON.parse(JSON.stringify(t)) if t else None
        slides.forEach(_cbuhkq_54)
        refresh()
        OS.toast((((TR[t.type].label + " applied to all ") + slides.length) + " slides!") if t else "Transitions removed from every slide!")
    # Little animated previews of each transition (they play on hover)!
    def trPreview(type):
        return ("<i class=\"am-trp am-trp-" + type) + "\"><i class=\"a\"></i><i class=\"b\"></i></i>"
    def _cbuhkq_55(k):
        def _cbuhkq_56():
            setTransition(k)
        def _cbuhkq_57():
            t = curTr()
            return (not t) if (k == "none") else (not (not (t and (t.type == k))))
        return {"label": TR[k].label, "title": TR[k].label + (": matching objects glide between slides!" if (k == "morph") else ""), "preview": trPreview(k), "run": _cbuhkq_56, "active": _cbuhkq_57}
    trGallery = Object.keys(TR).map(_cbuhkq_55)
    # ---------- Animations (an object can have several, in a row!) ----------
    # Which of the selected object's animations the ribbon edits: {el, idx}!
    pick = {"el": None, "idx": 0}
    def anims(el):
        if not el.anims:
            el.anims = []
        return el.anims
    def hasAnims(el):
        return not (not ((el and el.anims) and el.anims.length))
    # Every animation on the slide, in play order: [{el, a}]!
    def animated():
        return SHOW.entries(slide())
    def nextOrder():
        m = 0
        def _cbuhkq_58(e):
            def _cbuhkq_59(a):
                m = Math.max(m, a.order or 0)
            (e.anims or []).forEach(_cbuhkq_59)
        slide().elements.forEach(_cbuhkq_58)
        return m + 1
    def renumber():
        def _cbuhkq_60(en, i):
            en.a.order = i + 1
        animated().forEach(_cbuhkq_60)
    def curAnim():
        el = activeEl()
        if not hasAnims(el):
            return None
        idx = Math.min(pick.idx, el.anims.length - 1) if (pick.el == el.id) else 0
        return el.anims[idx]
    def selectAnim(el, a):
        pick = {"el": el.id, "idx": Math.max(0, el.anims.indexOf(a))}
    def newEntry(effect, from_):
        fx = FX[effect]
        return {"effect": effect, "dir": ((from_ and from_.dir) or ("right" if (fx.kind == "exit") else "left")) if fx.dirs else "up", "start": from_.start if from_ else "click", "duration": from_.duration if ((from_ and (from_.effect != "appear")) and (effect != "appear")) else (fx.dur or 0.6), "delay": from_.delay if from_ else 0, "order": from_.order if from_ else nextOrder()}
    # Gallery click: change the picked animation's effect (or give it its first one)!
    def setAnim(effect):
        el = activeEl()
        if not el:
            OS.toast("Select an object to animate first!")
            return
        saveState()
        cur = curAnim()
        if effect == "none":
            if cur:
                el.anims.splice(el.anims.indexOf(cur), 1)
            pick.idx = Math.max(0, pick.idx - 1)
            renumber()
            refresh()
            return
        entry = newEntry(effect, cur)
        if cur:
            el.anims[el.anims.indexOf(cur)] = entry
        else:
            anims(el).push(entry)
        selectAnim(el, entry)
        refresh()
        SHOW.previewElement(el, entry)
    # Add Animation: stack ANOTHER effect onto the same object (Float In, then Teeter...)!
    def addAnim(effect):
        el = activeEl()
        if not el:
            OS.toast("Select an object to animate first!")
            return
        saveState()
        entry = newEntry(effect, None)
        # Follow-ups play right after the object's previous animation by default!
        if hasAnims(el):
            entry.start = "after"
        anims(el).push(entry)
        selectAnim(el, entry)
        # Slot it right after this object's last animation in the play order!
        list = animated()
        def _cbuhkq_61(en):
            return (en.el == el) and (en.a != entry)
        mine = list.filter(_cbuhkq_61)
        before = (list.indexOf(mine[mine.length - 1]) + 1) if mine.length else (list.length - 1)
        def _cbuhkq_62(en):
            return en.a != entry
        without = list.filter(_cbuhkq_62)
        without.splice(Math.min(before, without.length), 0, {"el": el, "a": entry})
        def _cbuhkq_63(en, i):
            en.a.order = i + 1
        without.forEach(_cbuhkq_63)
        refresh()
        SHOW.previewElement(el, entry)
        OS.toast(((((FX[effect].label + " added! This object now has ") + el.anims.length) + " animation") + ("" if (el.anims.length == 1) else "s")) + "!")
    def addAnimMenu():
        out = []
        def _cbuhkq_64(kind):
            out.push({"header": kind[0].toUpperCase() + kind.slice(1)})
            def _cbuhkq_65(k):
                return FX[k].kind == kind
            def _cbuhkq_66(k):
                def _cbuhkq_67():
                    addAnim(k)
                return {"html": ((("<b style=\"color:" + KIND_COLOR[kind]) + "\">★</b><span>") + OS.esc(FX[k].label)) + "</span>", "title": "Add " + FX[k].label, "run": _cbuhkq_67}
            out.push({"cols": 6, "cls": "am-add-grid", "swatches": Object.keys(FX).filter(_cbuhkq_65).map(_cbuhkq_66)})
        ["entrance", "emphasis", "exit"].forEach(_cbuhkq_64)
        return out
    def animDirMenu():
        a = curAnim()
        el = activeEl()
        if (not a) or (not FX[a.effect].dirs):
            return [{"header": "Pick Fly In, Wipe or Fly Out for direction options!"}]
        kind = FX[a.effect].kind
        names = {"left": "To Left", "right": "To Right", "up": "To Top", "down": "To Bottom"} if (kind == "exit") else {"left": "From Left", "right": "From Right", "up": "From Bottom", "down": "From Top"}
        def _cbuhkq_68(d):
            def _cbuhkq_69():
                saveState()
                a.dir = d
                refresh()
                SHOW.previewElement(el, a)
            return {"label": names[d], "icon": {"left": "chevLeft", "right": "chevRight", "up": "arrowUp", "down": "arrowDown"}[d], "checked": a.dir == d, "run": _cbuhkq_69}
        return Object.keys(names).map(_cbuhkq_68)
    # Move Earlier / Later: shift the picked animation through the slide's play order!
    def moveAnim(d):
        a = curAnim()
        if not a:
            OS.toast("Select an animated object first!")
            return
        list = animated()
        def _cbuhkq_70(en):
            return en.a == a
        i = list.findIndex(_cbuhkq_70)
        j = i + d
        if (j < 0) or (j >= list.length):
            return
        saveState()
        const [en] = list.splice(i, 1)
        list.splice(j, 0, en)
        def _cbuhkq_71(x, k):
            x.a.order = k + 1
        list.forEach(_cbuhkq_71)
        refresh()
    KIND_COLOR = {"entrance": "#22c55e", "emphasis": "#f59e0b", "exit": "#ef4444"}
    def animPreview(k):
        f = FX[k]
        return ((("<i class=\"am-anp\" style=\"--k:" + KIND_COLOR[f.kind]) + "\"><b class=\"am-anp-") + k) + "\">★</b></i>"
    def _cbuhkq_72():
        setAnim("none")
    def _cbuhkq_73():
        e = activeEl()
        return (not (not e)) and (not hasAnims(e))
    def _cbuhkq_74(k):
        def _cbuhkq_75():
            setAnim(k)
        def _cbuhkq_76():
            a = curAnim()
            return not (not (a and (a.effect == k)))
        return {"label": FX[k].label, "title": ((FX[k].label + " (") + FX[k].kind) + ")", "cls": "am-k-" + FX[k].kind, "preview": animPreview(k), "run": _cbuhkq_75, "active": _cbuhkq_76}
    animGallery = [{"label": "None", "title": "Remove the selected animation", "preview": "<i class=\"am-anp\" style=\"--k:#94a3b8\"><b>∅</b></i>", "run": _cbuhkq_72, "active": _cbuhkq_73}].concat(Object.keys(FX).map(_cbuhkq_74))
    def animProp(key, val):
        a = curAnim()
        if not a:
            OS.toast("Give the object an animation first!")
            return
        saveState()
        a[key] = val
        refresh()
    def noAnim():
        return not curAnim()
    # ---------- Editor decorations (zoomed slide, badges, thumbnails) ----------
    def fitCanvas():
        c = document.getElementById("slide-canvas")
        stage = document.querySelector(".canvas-stage")
        if (not c) or (not stage):
            return
        if not office():
            c.style.zoom = ""
            return
        w = stage.clientWidth - 48
        h = stage.clientHeight - 48
        z = Math.max(0.3, Math.min(w / 720, h / 405)) * (prefs.zoom or 1)
        c.style.zoom = String(Math.round(z * 1000) / 1000)
    def badges():
        c = document.getElementById("slide-canvas")
        if not c:
            return
        def _cbuhkq_77(b):
            b.remove()
        c.querySelectorAll(".am-badge").forEach(_cbuhkq_77)
        show = office() and (document.querySelector("#os-tabs .os-tab.on[data-tab=\"animations\"]") or prefs.animPane)
        if not show:
            return
        steps = SHOW.buildSteps(slide())
        num = {}
        n = 0
        def _cbuhkq_78(st, i):
            js(r"""const label = st.auto ? 0 : ++n;""")
            declare label
            def _cbuhkq_79(it):
                js(r"""(num[it.el.id] = num[it.el.id] || []).push({ n: label, kind: FX[it.a.effect].kind });""")
            st.items.forEach(_cbuhkq_79)
        steps.forEach(_cbuhkq_78)
        def _cbuhkq_80(id):
            node = c.querySelector((".slide-element[data-el-id=\"" + id) + "\"]")
            if not node:
                return
            b = document.createElement("span")
            b.className = "am-badge am-badge-" + num[id][0].kind
            def _cbuhkq_81(x):
                return x.n
            def _cbuhkq_82(n, i, arr):
                return arr.indexOf(n) == i
            b.textContent = num[id].map(_cbuhkq_81).filter(_cbuhkq_82).join(",") + ((" ×" + num[id].length) if (num[id].length > 1) else "")
            node.appendChild(b)
        Object.keys(num).forEach(_cbuhkq_80)
    def decorateThumbs():
        cards = document.querySelectorAll("#thumbnail-strip .thumbnail-card")
        def _cbuhkq_83(card, i):
            s = slides[i]
            if not s:
                return
            card.classList.toggle("am-hidden-slide", not (not s.hidden))
            if s.transition or s.elements.some(hasAnims):
                const st = document.createElement("span")
                st.className = "am-thumb-star"
                st.title = ((TR[s.transition.type].label + " transition") if s.transition else "") + (((" + " if s.transition else "") + "animations") if s.elements.some(hasAnims) else "")
                st.textContent = "★"
                card.appendChild(st)
            if card._amWired:
                return
            card._amWired = True
            card.draggable = True
            def _cbuhkq_84(e):
                card.classList.add("am-dragging")
                e.dataTransfer.effectAllowed = "move"
                e.dataTransfer.setData("text/amber-slide", String([].indexOf.call(card.parentNode.children, card)))
            card.addEventListener("dragstart", _cbuhkq_84)
            def _cbuhkq_85():
                card.classList.remove("am-dragging")
                def _cbuhkq_86(x):
                    x.classList.remove("am-drop-before", "am-drop-after")
                document.querySelectorAll(".am-drop-before,.am-drop-after").forEach(_cbuhkq_86)
            card.addEventListener("dragend", _cbuhkq_85)
            def _cbuhkq_87(e):
                if not [].includes.call(e.dataTransfer.types, "text/amber-slide"):
                    return
                e.preventDefault()
                r = card.getBoundingClientRect()
                after = e.clientY > (r.top + (r.height / 2))
                card.classList.toggle("am-drop-after", after)
                card.classList.toggle("am-drop-before", not after)
            card.addEventListener("dragover", _cbuhkq_87)
            def _cbuhkq_88():
                card.classList.remove("am-drop-before", "am-drop-after")
            card.addEventListener("dragleave", _cbuhkq_88)
            def _cbuhkq_89(e):
                e.preventDefault()
                from_ = +e.dataTransfer.getData("text/amber-slide")
                idx = [].indexOf.call(card.parentNode.children, card)
                after = card.classList.contains("am-drop-after")
                card.classList.remove("am-drop-before", "am-drop-after")
                to = idx + (1 if after else 0)
                if from_ < to:
                    to -= 1
                moveSlide(from_, to)
                flyInThumb()
            card.addEventListener("drop", _cbuhkq_89)
            def _cbuhkq_90(e):
                e.preventDefault()
                idx = [].indexOf.call(card.parentNode.children, card)
                if idx != activeSlideIndex:
                    card.click()
                def _cbuhkq_91():
                    newSlide("content")
                def _cbuhkq_92():
                    moveSlide(activeSlideIndex, activeSlideIndex - 1)
                def _cbuhkq_93():
                    moveSlide(activeSlideIndex, activeSlideIndex + 1)
                def _cbuhkq_94():
                    SHOW.start(activeSlideIndex)
                OS.openMenu(None, [{"label": "New Slide", "icon": "newSlide", "run": _cbuhkq_91}, {"label": "Duplicate Slide", "icon": "duplicate", "run": duplicateSlide}, {"label": "Unhide Slide" if (slides[idx] and slides[idx].hidden) else "Hide Slide", "icon": "eye", "run": toggleHidden}, {"sep": True}, {"label": "Move Up", "icon": "arrowUp", "run": _cbuhkq_92}, {"label": "Move Down", "icon": "arrowDown", "run": _cbuhkq_93}, {"sep": True}, {"label": "Present From Here", "icon": "play", "run": _cbuhkq_94}, {"label": "Delete Slide", "icon": "trash", "run": deleteSlide}], {"x": e.clientX, "y": e.clientY})
            card.addEventListener("contextmenu", _cbuhkq_90)
        cards.forEach(_cbuhkq_83)
    def syncNotes():
        ta = document.getElementById("amber-notes-text")
        if ta and (document.activeElement != ta):
            ta.value = slide().notes or ""
    def renderAnimPane():
        list = document.getElementById("am-pane-list")
        if not list:
            return
        items = animated()
        steps = SHOW.buildSteps(slide())
        stepOf = new Map()
        n = 0
        def _cbuhkq_95(st):
            js(r"""const label = st.auto ? 0 : ++n;""")
            declare label
            def _cbuhkq_96(it):
                stepOf.set(it.a, label)
            st.items.forEach(_cbuhkq_96)
        steps.forEach(_cbuhkq_95)
        if not items.length:
            list.innerHTML = "<p class=\"am-pane-empty\">No animations yet! Select an object, then pick an effect on the Animations tab! Use <b>Add Animation</b> to give one object several effects in a row!</p>"
            return
        cur = curAnim()
        def _cbuhkq_97(en, i):
            e = en.el
            a = en.a
            f = FX[a.effect]
            txt = plain(e.content) or ((e.shapeType or "Shape").replace(regex("-", "g"), " ") if (e.type == "shape") else "Text")
            nth = ((((" <i class=\"am-pane-nth\">" + (e.anims.indexOf(a) + 1)) + "/") + e.anims.length) + "</i>") if (e.anims.length > 1) else ""
            together = (a.start == "with") and (i > 0)
            return ((((((((((((((((((((((((((((((((("<div class=\"am-pane-item" + (" on" if (a == cur) else "")) + (" am-with" if together else "")) + "\" data-i=\"") + i) + "\"><span class=\"am-pane-num\">") + stepOf.get(a)) + "</span><span class=\"am-pane-star\" style=\"color:") + KIND_COLOR[f.kind]) + "\">★</span><span class=\"am-pane-name\"><b>") + OS.esc(txt.slice(0, 24))) + nth) + "</b><small>") + OS.esc(f.label)) + " · ") + a.duration) + "s") + (((" · +" + a.delay) + "s") if a.delay else "")) + "</small></span>") + "<select class=\"am-pane-start\" data-i=\"") + i) + "\" title=\"When it starts\"><option value=\"click\"") + (" selected" if (a.start == "click") else "")) + ">⦿ On Click</option><option value=\"with\"") + (" selected" if (a.start == "with") else "")) + ">⇉ With Previous</option><option value=\"after\"") + (" selected" if (a.start == "after") else "")) + ">⏱ After Previous</option></select>") + "<i class=\"am-pane-bar\" style=\"--k:") + KIND_COLOR[f.kind]) + ";--w:") + Math.min(100, a.duration * 40)) + "%;--d:") + Math.min(60, (a.delay or 0) * 40)) + "%\"></i></div>"
        list.innerHTML = items.map(_cbuhkq_97).join("")
    sorterSig = ""
    def renderSorter():
        box = document.getElementById("amber-sorter")
        if ((not box) or (not prefs.sorter)) or (not office()):
            return
        sig = JSON.stringify(slides) + activeSlideIndex
        if sig == sorterSig:
            return
        sorterSig = sig
        box.innerHTML = ""
        def _cbuhkq_98(s, i):
            card = document.createElement("button")
            card.type = "button"
            card.className = ("am-sort-card" + (" on" if (i == activeSlideIndex) else "")) + (" am-hidden-slide" if s.hidden else "")
            card.innerHTML = (((("<div class=\"am-sort-thumb\"></div><span class=\"am-sort-num\">" + (i + 1)) + "</span><span class=\"am-sort-title\">") + OS.esc(s.title or ("Slide " + (i + 1)))) + "</span>") + ((("<span class=\"am-sort-tr\" title=\"Transition\">★ " + OS.esc(TR[s.transition.type].label)) + "</span>") if s.transition else "")
            holder = card.querySelector(".am-sort-thumb")
            mini = document.getElementById("thumbnail-strip").children[i]
            if mini:
                const live = mini.querySelector(".thumbnail-live")
                if live:
                    holder.appendChild(live.cloneNode(True))
            card.draggable = True
            def _cbuhkq_99():
                if (typeof(activeSlideIndex)) != "undefined":
                    window.Amber.goToSlide(i)
                    sorterSig = ""
                    renderSorter()
            card.addEventListener("click", _cbuhkq_99)
            def _cbuhkq_100():
                setSorter(False)
                window.Amber.goToSlide(i)
            card.addEventListener("dblclick", _cbuhkq_100)
            def _cbuhkq_101(e):
                e.dataTransfer.setData("text/amber-slide", String(i))
                card.classList.add("am-dragging")
            card.addEventListener("dragstart", _cbuhkq_101)
            def _cbuhkq_102():
                card.classList.remove("am-dragging")
            card.addEventListener("dragend", _cbuhkq_102)
            def _cbuhkq_103(e):
                e.preventDefault()
                card.classList.add("am-drop-before")
            card.addEventListener("dragover", _cbuhkq_103)
            def _cbuhkq_104():
                card.classList.remove("am-drop-before")
            card.addEventListener("dragleave", _cbuhkq_104)
            def _cbuhkq_105(e):
                e.preventDefault()
                card.classList.remove("am-drop-before")
                from_ = +e.dataTransfer.getData("text/amber-slide")
                to = i
                if from_ < to:
                    to -= 1
                moveSlide(from_, Math.max(0, to))
                sorterSig = ""
                renderSorter()
            card.addEventListener("drop", _cbuhkq_105)
            box.appendChild(card)
        slides.forEach(_cbuhkq_98)
    def setSorter(on):
        prefs.sorter = not (not on)
        savePrefs()
        applyView()
        if on:
            sorterSig = ""
            renderSorter()
    def applyView():
        on = office()
        document.body.classList.toggle("am-notes-on", on and (not (not prefs.notes)))
        document.body.classList.toggle("am-pane-on", on and (not (not prefs.animPane)))
        document.body.classList.toggle("am-sorter", on and (not (not prefs.sorter)))
        fitCanvas()
        badges()
        renderAnimPane()
        renderSorter()
        OS.sync()
    # Wrap Amber's renderers so every redraw keeps the extras fresh!
    origRenderActive = window.renderActiveSlide
    origRenderThumbs = window.renderThumbnails
    def _cbuhkq_106():
        origRenderActive.apply(this, arguments)
        if not office():
            return
        fitCanvas()
        badges()
        renderAnimPane()
        syncNotes()
        OS.sync()
    window.renderActiveSlide = _cbuhkq_106
    def _cbuhkq_107():
        origRenderThumbs.apply(this, arguments)
        decorateThumbs()
        if office():
            renderSorter()
    window.renderThumbnails = _cbuhkq_107
    # ---------- Extra DOM: notes, animation pane, sorter ----------
    def buildExtras():
        main = document.querySelector(".workspace-viewport-wrapper")
        notes = document.createElement("div")
        notes.id = "amber-notes"
        notes.innerHTML = "<textarea id=\"amber-notes-text\" placeholder=\"Click to add notes\" spellcheck=\"true\"></textarea>"
        main.appendChild(notes)
        ta = notes.querySelector("textarea")
        def _cbuhkq_108():
            slide().notes = ta.value
            if window.Amber.saveNow:
                clearTimeout(ta._t)
                ta._t = setTimeout(window.Amber.saveNow, 300)
        ta.addEventListener("input", _cbuhkq_108)
        sorter = document.createElement("div")
        sorter.id = "amber-sorter"
        main.appendChild(sorter)
        pane = document.createElement("aside")
        pane.id = "amber-anim-pane"
        pane.className = "am-pane"
        pane.innerHTML = ((((((((("<div class=\"am-pane-head\"><b>Animation Pane</b><button type=\"button\" class=\"am-pane-x\" title=\"Close\">" + OS.ico("x")) + "</button></div>") + "<div class=\"am-pane-tools\"><button type=\"button\" class=\"am-pane-play\">") + OS.ico("play")) + " Play All</button><button type=\"button\" data-mv=\"-1\" title=\"Move Earlier\">") + OS.ico("arrowUp")) + "</button><button type=\"button\" data-mv=\"1\" title=\"Move Later\">") + OS.ico("arrowDown")) + "</button></div>") + "<div id=\"am-pane-list\"></div>"
        document.body.appendChild(pane)
        def _cbuhkq_109():
            prefs.animPane = False
            savePrefs()
            applyView()
        pane.querySelector(".am-pane-x").addEventListener("click", _cbuhkq_109)
        def _cbuhkq_110():
            SHOW.preview(activeSlideIndex, {"transition": False})
        pane.querySelector(".am-pane-play").addEventListener("click", _cbuhkq_110)
        def _cbuhkq_111(e):
            global activeElementId, editingElementId
            mv = e.target.closest("[data-mv]")
            if mv:
                moveAnim(+mv.dataset.mv)
                return
            if e.target.closest("select"):
                return
            it = e.target.closest(".am-pane-item")
            en = it and animated()[+it.dataset.i]
            if en:
                activeElementId = en.el.id
                editingElementId = None
                selectAnim(en.el, en.a)
                renderActiveSlide()
                SHOW.previewElement(en.el, en.a)
        pane.addEventListener("click", _cbuhkq_111)
        # Each row's Start picker: On Click, With Previous (same time!) or After Previous!
        def _cbuhkq_112(e):
            global activeElementId
            sel = e.target.closest("select.am-pane-start")
            en = sel and animated()[+sel.dataset.i]
            if not en:
                return
            saveState()
            en.a.start = sel.value
            activeElementId = en.el.id
            selectAnim(en.el, en.a)
            refresh()
        pane.addEventListener("change", _cbuhkq_112)
    # ---------- File screen ----------
    def greet():
        h = new Date().getHours()
        return "Good morning" if (h < 12) else ("Good afternoon" if (h < 18) else "Good evening")
    async def newDeck():
        if (slides.length > 1) or (slides[0].elements.length > 2):
            if not (await OS.confirm("New Presentation", "Start a new presentation? The one you have now is kept in File > Documents!", "Start New")):
                return
        if window.RadiiDocs:
            RadiiDocs.archive()
        saveState()
        slides.splice(0, slides.length, {"id": uid("slide"), "title": "Presentation Title", "background": BG_DEFAULT, "elements": LAYOUTS.title.make(), "transition": None, "notes": "", "hidden": False})
        slides[0].elements[0].content = "PRESENTATION TITLE"
        slides[0].elements[1].content = "Your subtitle here!"
        window.Amber.goToSlide(0)
        OS.sync()
    def openKa():
        i = document.getElementById("ka-file-input")
        if i:
            i.click()
    def layoutCardPrev(kind):
        L = LAYOUTS[kind]
        def _cbuhkq_113(e):
            return ((((((("<i style=\"left:" + (e.left / 7.2)) + "%;top:") + (e.top / 4.05)) + "%;width:") + (e.width / 7.2)) + "%;height:") + (e.height / 4.05)) + "%\"></i>"
        return ((("<div class=\"os-card-prev am-lay-prev\" style=\"background:" + BG_DEFAULT) + "\">") + L.make().map(_cbuhkq_113).join("")) + "</div>"
    def _cbuhkq_114(b):
        b.innerHTML = ("<h1>" + greet()) + "!</h1>"
        b.appendChild(OS.bsCards([{"label": "Blank Presentation", "hint": "Start a fresh deck!", "preview": ("<div class=\"os-card-prev\" style=\"background:" + BG_DEFAULT) + "\"></div>", "run": newDeck}, {"label": "Open a .ka file", "hint": "Import an Amber deck!", "icon": "folder", "run": openKa}]))
        def _cbuhkq_115(n, s):
            return n + SHOW.entries(s).length
        b.insertAdjacentHTML("beforeend", ((((((("<h2>This presentation</h2><div class=\"am-bs-doc\"><img src=\"favicon-96.png\" alt=\"\"><div><b>" + OS.esc(slides[0].title or "Presentation")) + "</b><span>") + slides.length) + " slide") + ("" if (slides.length == 1) else "s")) + " · ") + slides.reduce(_cbuhkq_115, 0)) + " animations · saves automatically in this browser!</span></div></div>")
    def _cbuhkq_116(b):
        b.innerHTML = "<h1>New</h1>"
        def _cbuhkq_117(k):
            def _cbuhkq_118():
                newSlide(k)
            return {"label": "Add: " + LAYOUTS[k].label, "hint": "A new slide after this one!", "preview": layoutCardPrev(k), "run": _cbuhkq_118}
        b.appendChild(OS.bsCards([{"label": "Blank Presentation", "hint": "Replaces this deck (undo with ⌘Z)!", "preview": ("<div class=\"os-card-prev\" style=\"background:" + BG_DEFAULT) + "\"></div>", "run": newDeck}].concat(Object.keys(LAYOUTS).map(_cbuhkq_117))))
    def _cbuhkq_119(b):
        b.innerHTML = "<h1>Open</h1>"
        b.appendChild(OS.bsCards([{"label": "Browse…", "hint": "Open an Amber .ka deck!", "icon": "folder", "run": openKa}]))
        b.insertAdjacentHTML("beforeend", "<p class=\"os-note\">Your deck also saves automatically in this browser!</p>")
    def _cbuhkq_120():
        exportKaFile()
        OS.flashSaved("Saved!")
    def _cbuhkq_121():
        SHOW.start(0)
    def _cbuhkq_122(b):
        b.innerHTML = ((("<h1>About Amber</h1><div class=\"am-bs-doc\"><img src=\"favicon-96.png\" alt=\"\"><div><b>Amber</b><span>Radii Office's slides app: glossy vector shapes, " + (Object.keys(TR).length - 1)) + " transitions (including Morph), ") + Object.keys(FX).length) + " animation effects and a full-screen slide show!</span></div></div>"
    backstage = [{"id": "home", "label": "Home", "icon": "home", "render": _cbuhkq_114}, {"id": "new", "label": "New", "icon": "newDoc", "render": _cbuhkq_116}, {"id": "open", "label": "Open", "icon": "folder", "render": _cbuhkq_119}, {"id": "save", "label": "Save a Copy", "icon": "save", "action": _cbuhkq_120}, {"id": "present", "label": "Present", "icon": "play", "action": _cbuhkq_121}, {"id": "about", "label": "About", "icon": "info", "render": _cbuhkq_122}]
    def settingsExtra(b):
        b.insertAdjacentHTML("beforeend", "<h2>Slide Show</h2>")
        o = document.createElement("div")
        o.className = "os-opts"
        def _cbuhkq_123():
            return SHOW.prefs.fullscreen
        def _cbuhkq_124(v):
            SHOW.prefs.fullscreen = v
            SHOW.savePrefs()
        o.appendChild(OS.optRow("Full screen", "Slide shows fill the whole screen!", _cbuhkq_123, _cbuhkq_124))
        def _cbuhkq_125():
            return SHOW.prefs.loop
        def _cbuhkq_126(v):
            SHOW.prefs.loop = v
            SHOW.savePrefs()
        o.appendChild(OS.optRow("Loop continuously", "After the last slide, start again!", _cbuhkq_125, _cbuhkq_126))
        b.appendChild(o)
        b.insertAdjacentHTML("beforeend", "<h2>Editing</h2>")
        o2 = document.createElement("div")
        o2.className = "os-opts"
        def _cbuhkq_127():
            return snapRules.hCenter
        def _cbuhkq_128(v):
            toggleSnapRule("hCenter", v)
            syncSnapBoxes()
        o2.appendChild(OS.optRow("Snap to center (horizontal)", "Guides when you drag near the middle!", _cbuhkq_127, _cbuhkq_128))
        def _cbuhkq_129():
            return snapRules.vCenter
        def _cbuhkq_130(v):
            toggleSnapRule("vCenter", v)
            syncSnapBoxes()
        o2.appendChild(OS.optRow("Snap to center (vertical)", "", _cbuhkq_129, _cbuhkq_130))
        def _cbuhkq_131():
            return snapRules.objects != False
        def _cbuhkq_132(v):
            toggleSnapRule("objects", v)
            syncSnapBoxes()
        o2.appendChild(OS.optRow("Smart guides", "Line up with other objects' edges and centers!", _cbuhkq_131, _cbuhkq_132))
        def _cbuhkq_133():
            return snapRules.grid
        def _cbuhkq_134(v):
            toggleSnapRule("grid", v)
            syncSnapBoxes()
        o2.appendChild(OS.optRow("Snap to grid (20px)", "", _cbuhkq_133, _cbuhkq_134))
        b.appendChild(o2)
    def syncSnapBoxes():
        m = {"hCenter": "snap-h-center", "vCenter": "snap-v-center", "grid": "snap-grid", "objects": "snap-objects"}
        def _cbuhkq_135(k):
            b = document.getElementById(m[k])
            if b:
                b.checked = not (not snapRules[k])
        Object.keys(m).forEach(_cbuhkq_135)
    def snapCheck(key, label):
        def _cbuhkq_136():
            return snapRules[key]
        def _cbuhkq_137(v):
            toggleSnapRule(key, v)
            syncSnapBoxes()
        return {"check": True, "label": label, "get": _cbuhkq_136, "set": _cbuhkq_137}
    def helpDeck():
        rows = [["F5 / Present", "Start the slide show"], ["→ Space Enter", "Next animation or slide"], ["← Backspace", "Previous slide"], ["B / W", "Black or white screen"], ["Esc", "End the show"], ["Double-click", "Edit text in a box"], ["Arrow keys", "Nudge the selected object (Shift = 10px)"], ["⌘Z / ⌘⇧Z", "Undo / redo"], ["⌘S", "Save a .ka copy"], ["Drag thumbnails", "Reorder slides"]]
        def _cbuhkq_138(r):
            return ((("<tr><td><b>" + OS.esc(r[0])) + "</b></td><td>") + OS.esc(r[1])) + "</td></tr>"
        OS.dialog("Help Deck", ("<p class=\"os-dlg-text\">Select an object, then use <b>Animations</b> to make it fly, fade or bounce! Use <b>Transitions</b> to animate between slides, and <b>Duplicate Slide + Morph</b> to make objects glide!</p><table class=\"am-keys\">" + rows.map(_cbuhkq_138).join("")) + "</table>")
    # ---------- Ribbon ----------
    def _cbuhkq_139():
        return not clip
    def _cbuhkq_140():
        copyEl(True)
    def _cbuhkq_141():
        copyEl(False)
    def _cbuhkq_142():
        if PLUS().formatPainter:
            PLUS().formatPainter()
    def _cbuhkq_143():
        return PLUS().painting() if PLUS().painting else False
    def _cbuhkq_144():
        newSlide("content")
    def _cbuhkq_145():
        def _cbuhkq_146(k):
            def _cbuhkq_147():
                newSlide(k)
            return {"label": LAYOUTS[k].label, "icon": "slide", "run": _cbuhkq_147}
        return Object.keys(LAYOUTS).map(_cbuhkq_146).concat([{"sep": True}, {"label": "Duplicate Slide", "icon": "duplicate", "run": duplicateSlide}])
    def _cbuhkq_148():
        return not (not slide().hidden)
    def _cbuhkq_149():
        e = activeEl()
        return (e.fontFamily or "") if e else ""
    def _cbuhkq_150(v):
        setProp("fontFamily", v)()
    def _cbuhkq_151(s):
        return [s + "px", String(s)]
    def _cbuhkq_152():
        e = activeEl()
        return (e.fontSize or "18px") if e else "18px"
    def _cbuhkq_153(v):
        if not activeEl():
            OS.toast("Select a text box first!")
            return
        changeActiveFontSize(v)
    def _cbuhkq_154():
        bumpSize(1)
    def _cbuhkq_155():
        bumpSize(-1)
    def _cbuhkq_156():
        return hasTag("b")
    def _cbuhkq_157():
        return hasTag("i")
    def _cbuhkq_158():
        return hasTag("u")
    def _cbuhkq_159():
        return hasTag("s")
    def _cbuhkq_160():
        e = activeEl()
        return e.color if e else lastText
    def _cbuhkq_161():
        def _cbuhkq_162():
            changeActiveTextColor(lastText)
        needEl(_cbuhkq_162)()
    def _cbuhkq_163():
        e = activeEl()
        return (not (not e)) and (e.textAlign == "left")
    def _cbuhkq_164():
        e = activeEl()
        return (not (not e)) and (e.textAlign == "center")
    def _cbuhkq_165():
        e = activeEl()
        return (not (not e)) and (e.textAlign == "right")
    def _cbuhkq_166():
        e = activeEl()
        return (not (not e)) and (e.textAlign == "justify")
    def _cbuhkq_167(el):
        saveState()
        lines = String(el.content or "").split(regex("<br\\s*\\/?>", "i"))
        def _cbuhkq_168(l):
            return regex("^\\s*•", "").test(l)
        has = lines.every(_cbuhkq_168)
        def _cbuhkq_169(l):
            return l.replace(regex("^\\s*•\\s?", ""), "") if has else ("• " + l)
        el.content = lines.map(_cbuhkq_169).join("<br>")
        refresh()
    def _cbuhkq_170():
        return PLUS().lineSpacingMenu() if PLUS().lineSpacingMenu else []
    def _cbuhkq_171():
        e = activeEl()
        return e.fillColor if (e and (e.type == "shape")) else lastFill
    def _cbuhkq_172():
        applyFill(lastFill)
    def _cbuhkq_173():
        addTextBox()
        OS.sync()
    def _cbuhkq_174():
        deleteActiveElement()
        OS.sync()
    def _cbuhkq_175():
        return MORE().rotateMenu() if MORE().rotateMenu else []
    def _cbuhkq_176():
        return MORE().transparencyMenu() if MORE().transparencyMenu else []
    def _cbuhkq_177():
        return MORE().shadowMenu() if MORE().shadowMenu else []
    def _cbuhkq_178():
        return MORE().alignMenu() if MORE().alignMenu else []
    def _cbuhkq_179():
        if MORE().sizeDialog:
            MORE().sizeDialog()
    def _cbuhkq_180():
        if MORE().findDialog:
            MORE().findDialog()
    def _cbuhkq_181():
        newSlide("content")
    def _cbuhkq_182():
        def _cbuhkq_183(k):
            def _cbuhkq_184():
                newSlide(k)
            return {"label": LAYOUTS[k].label, "icon": "slide", "run": _cbuhkq_184}
        return Object.keys(LAYOUTS).map(_cbuhkq_183)
    def _cbuhkq_185():
        if window.amberInsertTable:
            window.amberInsertTable()
    def _cbuhkq_186():
        if PLUS().chartDialog:
            PLUS().chartDialog()
    def _cbuhkq_187():
        if PLUS().editChart:
            PLUS().editChart()
    def _cbuhkq_188():
        if MORE().iconDialog:
            MORE().iconDialog()
    def _cbuhkq_189():
        if MORE().diagramDialog:
            MORE().diagramDialog()
    def _cbuhkq_190():
        if MORE().editIcon:
            MORE().editIcon()
    def _cbuhkq_191():
        if MORE().agendaSlide:
            MORE().agendaSlide()
    def _cbuhkq_192():
        if MORE().statsDialog:
            MORE().statsDialog()
    def _cbuhkq_193():
        if PLUS().footerDialog:
            PLUS().footerDialog()
    def _cbuhkq_194():
        window.openOnlinePictures()
    def _cbuhkq_195():
        addShape("chip")
        OS.sync()
    def _cbuhkq_196():
        addTextBox()
        OS.sync()
    def _cbuhkq_197():
        insertText(new Date().toLocaleDateString(undefined, {"year": "numeric", "month": "long", "day": "numeric"}))
    def _cbuhkq_198():
        insertText(String(activeSlideIndex + 1), {"left": 640, "top": 360, "width": 60, "height": 32, "textAlign": "right"})
    def _cbuhkq_199():
        insertText("BIG TITLE", {"fontSize": "48px", "width": 420, "height": 64, "left": 150, "top": 150, "textAlign": "center"})
    def _cbuhkq_200():
        if window.AmberAnnotate:
            window.AmberAnnotate.start()
    def _cbuhkq_201():
        return window.AmberAnnotate.isOn() if window.AmberAnnotate else False
    def _cbuhkq_202():
        if window.AmberAnnotate:
            window.AmberAnnotate.clearSlide()
    def _cbuhkq_203():
        if window.AmberAnnotate:
            window.AmberAnnotate.clearAll()
    def _cbuhkq_204():
        if KDA():
            KDA().reformat("slide")
    def _cbuhkq_205():
        if KDA():
            KDA().reformat("all")
    def _cbuhkq_206():
        if KDA():
            KDA().reformat("box")
    def _cbuhkq_207():
        if KDA():
            KDA().onBlur(not KDA().onBlur())
            OS.sync()
    def _cbuhkq_208():
        return KDA().onBlur() if KDA() else False
    def _cbuhkq_209():
        if KDA():
            KDA().unformat("slide")
    def _cbuhkq_210():
        if KDA():
            KDA().unformat("all")
    def _cbuhkq_211():
        if KDA():
            KDA().unformat("box")
    def _cbuhkq_212():
        if KDA():
            KDA().textBox()
    def _cbuhkq_213(b):
        return KDA().stylesMenu(b) if KDA() else []
    def _cbuhkq_214():
        if KDA():
            KDA().guide()
    def _cbuhkq_215():
        sig = marketThemes().length + ""
        if sig != themeSig:
            themeSig = sig
            return True
        return False
    def _cbuhkq_216():
        if not curTr():
            OS.toast("Pick a transition first!")
            return
        SHOW.preview(activeSlideIndex, {"animations": False})
    def _cbuhkq_217():
        t = curTr()
        return (not t) or (not TR[t.type].dirs)
    def _cbuhkq_218():
        t = curTr()
        return t.duration if t else 0.8
    def _cbuhkq_219(v):
        t = curTr()
        if not t:
            OS.toast("Pick a transition first!")
            return
        saveState()
        t.duration = v
        refresh()
    def _cbuhkq_220():
        t = curTr()
        return not (not (t and (t.advanceAfter != None)))
    def _cbuhkq_221(v):
        t = curTr()
        if not t:
            OS.toast("Pick a transition first (Fade works great)!")
            OS.sync()
            return
        saveState()
        t.advanceAfter = 5 if v else None
        refresh()
    def _cbuhkq_222():
        t = curTr()
        return t.advanceAfter if (t and (t.advanceAfter != None)) else 5
    def _cbuhkq_223(v):
        t = curTr()
        if not t:
            return
        saveState()
        t.advanceAfter = v
        refresh()
    def _cbuhkq_224():
        if not animated().length:
            OS.toast("Animate an object first!")
            return
        SHOW.preview(activeSlideIndex, {"transition": False})
    def _cbuhkq_225():
        a = curAnim()
        return (not a) or (not FX[a.effect].dirs)
    def _cbuhkq_226():
        prefs.animPane = not prefs.animPane
        savePrefs()
        applyView()
    def _cbuhkq_227():
        return prefs.animPane
    def _cbuhkq_228():
        a = curAnim()
        return a.start if a else "click"
    def _cbuhkq_229(v):
        animProp("start", v)
    def _cbuhkq_230():
        moveAnim(-1)
    def _cbuhkq_231():
        a = curAnim()
        return a.duration if a else None
    def _cbuhkq_232(v):
        animProp("duration", v)
    def _cbuhkq_233():
        moveAnim(1)
    def _cbuhkq_234():
        a = curAnim()
        return a.delay if a else None
    def _cbuhkq_235(v):
        animProp("delay", v)
    def _cbuhkq_236():
        setAnim("none")
    def _cbuhkq_237():
        SHOW.start(0)
    def _cbuhkq_238():
        SHOW.start(activeSlideIndex)
    def _cbuhkq_239():
        if PLUS().presenterView:
            PLUS().presenterView()
    def _cbuhkq_240():
        return not (not slide().hidden)
    def _cbuhkq_241():
        return SHOW.prefs.loop
    def _cbuhkq_242(v):
        SHOW.prefs.loop = v
        SHOW.savePrefs()
    def _cbuhkq_243():
        return SHOW.prefs.fullscreen
    def _cbuhkq_244(v):
        SHOW.prefs.fullscreen = v
        SHOW.savePrefs()
    def _cbuhkq_245():
        setSorter(False)
    def _cbuhkq_246():
        return not prefs.sorter
    def _cbuhkq_247():
        setSorter(True)
    def _cbuhkq_248():
        return prefs.sorter
    def _cbuhkq_249():
        prefs.notes = not prefs.notes
        savePrefs()
        applyView()
    def _cbuhkq_250():
        return prefs.notes
    def _cbuhkq_251():
        def _cbuhkq_252(z):
            def _cbuhkq_253():
                prefs.zoom = z / 100
                savePrefs()
                fitCanvas()
                OS.sync()
            return {"label": z + "%", "checked": Math.round(prefs.zoom * 100) == z, "run": _cbuhkq_253}
        return [50, 75, 100, 125, 150].map(_cbuhkq_252)
    def _cbuhkq_254():
        prefs.zoom = 1
        savePrefs()
        fitCanvas()
        OS.sync()
    def _cbuhkq_255():
        def _cbuhkq_256():
            OS.setLayout("office")
        def _cbuhkq_257():
            OS.setLayout("classic")
        return [{"label": "PowerPoint", "icon": "layout", "checked": True, "run": _cbuhkq_256}, {"label": "Amber Classic", "icon": "sparkle", "run": _cbuhkq_257}]
    tabs = [{"id": "home", "label": "Home", "groups": [{"label": "Clipboard", "items": [{"big": True, "icon": "paste", "label": "Paste", "title": "Paste the copied object", "run": pasteEl, "disabled": _cbuhkq_139}, {"stack": [{"sm": True, "icon": "cut", "label": "Cut", "run": _cbuhkq_140}, {"sm": True, "icon": "copy", "label": "Copy", "run": _cbuhkq_141}, {"sm": True, "icon": "duplicate", "label": "Duplicate", "run": duplicateEl}, {"sm": True, "icon": "brush", "label": "Format Painter", "title": "Copy how the selected object looks, then click another to paint it!", "run": _cbuhkq_142, "checked": _cbuhkq_143}]}]}, {"label": "Slides", "items": [{"big": True, "icon": "newSlide", "label": "New\nSlide", "run": _cbuhkq_144, "menu": _cbuhkq_145}, {"stack": [{"sm": True, "icon": "duplicate", "label": "Duplicate", "run": duplicateSlide}, {"sm": True, "icon": "trash", "label": "Delete", "run": deleteSlide}, {"sm": True, "icon": "eye", "label": "Hide Slide", "run": toggleHidden, "checked": _cbuhkq_148}]}]}, {"label": "Font", "items": [{"rows": [[{"select": True, "title": "Font", "width": 128, "options": FONTS, "get": _cbuhkq_149, "set": _cbuhkq_150, "sel": False}, {"select": True, "title": "Font Size", "width": 62, "options": SIZES.map(_cbuhkq_151), "get": _cbuhkq_152, "set": _cbuhkq_153, "sel": False}, {"icon": "growFont", "title": "Increase Font Size", "run": _cbuhkq_154}, {"icon": "shrinkFont", "title": "Decrease Font Size", "run": _cbuhkq_155}], [{"glyph": "B", "glyphCls": "b", "title": "Bold", "run": textStyle("bold", "b"), "checked": _cbuhkq_156}, {"glyph": "I", "glyphCls": "it", "title": "Italic", "run": textStyle("italic", "i"), "checked": _cbuhkq_157}, {"glyph": "U", "glyphCls": "u", "title": "Underline", "run": textStyle("underline", "u"), "checked": _cbuhkq_158}, {"glyph": "ab", "glyphCls": "s", "title": "Strikethrough", "run": textStyle("strikeThrough", "s"), "checked": _cbuhkq_159}, {"icon": "clearFormat", "title": "Clear Formatting", "run": clearText}, {"sep": True}, {"icon": "fontColor", "title": "Font Color", "bar": _cbuhkq_160, "run": _cbuhkq_161, "menu": textColorMenu}]]}]}, {"label": "Paragraph", "items": [{"rows": [[{"icon": "aLeft", "title": "Align Left", "run": setProp("textAlign", "left"), "checked": _cbuhkq_163}, {"icon": "aCenter", "title": "Center", "run": setProp("textAlign", "center"), "checked": _cbuhkq_164}, {"icon": "aRight", "title": "Align Right", "run": setProp("textAlign", "right"), "checked": _cbuhkq_165}, {"icon": "aJustify", "title": "Justify", "run": setProp("textAlign", "justify"), "checked": _cbuhkq_166}], [{"icon": "bullets", "title": "Bullets (adds • to each line)", "run": needEl(_cbuhkq_167)}]]}]}, {"label": "Spacing", "items": [{"big": True, "icon": "aJustify", "label": "Line\nSpacing", "menu": _cbuhkq_170}]}, {"label": "Drawing", "items": [{"big": True, "icon": "shapes", "label": "Shapes", "menu": shapesMenu}, {"big": True, "icon": "bringFront", "label": "Arrange", "menu": arrangeMenu}, {"stack": [{"sm": True, "icon": "palette", "label": "Shape Fill", "bar": _cbuhkq_171, "run": _cbuhkq_172, "menu": fillMenu}, {"sm": True, "icon": "textbox", "label": "Text Box", "run": _cbuhkq_173}, {"sm": True, "icon": "trash", "label": "Delete Object", "run": needEl(_cbuhkq_174)}]}]}, {"label": "Object Effects", "items": [{"big": True, "icon": "redo", "label": "Rotate\n& Flip", "title": "Turn the selected object by any angle, or flip it!", "menu": _cbuhkq_175}, {"stack": [{"sm": True, "icon": "eye", "label": "Transparency", "title": "Fade the selected object!", "menu": _cbuhkq_176}, {"sm": True, "icon": "shapes", "label": "Shadow", "title": "Soft, hard, lifted and glowing shadows!", "menu": _cbuhkq_177}, {"sm": True, "icon": "aCenter", "label": "Align to Slide", "title": "Left, center, right, top, middle, bottom!", "menu": _cbuhkq_178}]}, {"stack": [{"sm": True, "icon": "size", "label": "Size & Position", "title": "Type the exact place, size and angle!", "run": _cbuhkq_179}, {"sm": True, "icon": "search", "label": "Find & Replace", "title": "Find words on every slide, and swap them! (Ctrl/Cmd+F)", "run": _cbuhkq_180}]}]}]}, {"id": "insert", "label": "Insert", "groups": [{"label": "Slides", "items": [{"big": True, "icon": "newSlide", "label": "New\nSlide", "run": _cbuhkq_181, "menu": _cbuhkq_182}]}, {"label": "Tables", "items": [{"big": True, "icon": "table", "label": "Table", "title": "Insert a table, or bring one in from Imbuer!", "run": _cbuhkq_185}]}, {"label": "Charts", "items": [{"big": True, "icon": "table", "label": "Chart", "title": "Column, bar, line, area, pie or donut chart from a little table of numbers!", "run": _cbuhkq_186}, {"stack": [{"sm": True, "icon": "pen", "label": "Edit Chart", "title": "Or just double-click the chart!", "run": _cbuhkq_187}]}]}, {"label": "Icons & Diagrams", "items": [{"big": True, "icon": "star", "label": "Icons", "title": "Hundreds of icons from Vadivam, any color and size!", "run": _cbuhkq_188}, {"big": True, "icon": "shapes", "label": "Diagram", "title": "Process, list, cycle, pyramid, timeline or hub from a list of words!", "run": _cbuhkq_189}, {"stack": [{"sm": True, "icon": "pen", "label": "Edit Icon", "title": "Or just double-click the icon!", "run": _cbuhkq_190}, {"sm": True, "icon": "numbers", "label": "Agenda Slide", "title": "A contents slide made from your slide titles!", "run": _cbuhkq_191}, {"sm": True, "icon": "lines", "label": "Deck Stats", "title": "Slides, words and how long it takes to present!", "run": _cbuhkq_192}]}]}, {"label": "Header & Footer", "items": [{"big": True, "icon": "numbers", "label": "Footer &\nNumbers", "title": "Footer text, slide numbers and the date on every slide!", "run": _cbuhkq_193}]}, {"label": "Illustrations", "items": [{"big": True, "icon": "search", "label": "OpenDB\nImages", "title": "Pick a free CC0 picture from OpenDB!", "run": _cbuhkq_194}, {"big": True, "icon": "shapes", "label": "Shapes", "menu": shapesMenu}, {"big": True, "icon": "bubble", "label": "Aero\nChip", "run": _cbuhkq_195}]}, {"label": "Text", "items": [{"big": True, "icon": "textbox", "label": "Text\nBox", "run": _cbuhkq_196}, {"stack": [{"sm": True, "icon": "calendar", "label": "Date & Time", "run": _cbuhkq_197}, {"sm": True, "icon": "numbers", "label": "Slide Number", "run": _cbuhkq_198}, {"sm": True, "icon": "star", "label": "Big Title", "run": _cbuhkq_199}]}]}, {"label": "Annotate", "items": [{"big": True, "icon": "annotate", "label": "Annotate\n(Draw)", "title": "Draw right on the slide with Gel Ink, Felt Pen, Highlighter, Neon, Crayon and the Theme Packs!", "run": _cbuhkq_200, "checked": _cbuhkq_201}, {"stack": [{"sm": True, "icon": "x", "label": "Clear Slide Drawing", "run": _cbuhkq_202}, {"sm": True, "icon": "trash", "label": "Clear All Drawings", "run": _cbuhkq_203}]}]}]}, {"id": "keydown", "label": "Keydown", "groups": [{"label": "Format", "items": [{"big": True, "icon": "sparkle", "label": "Re-format\nSlide", "title": "Format every Keydown tag on this slide, and check them!", "run": _cbuhkq_204}, {"stack": [{"sm": True, "icon": "pages", "label": "Re-format All Slides", "run": _cbuhkq_205}, {"sm": True, "icon": "textbox", "label": "Re-format Text Box", "run": _cbuhkq_206}, {"sm": True, "icon": "check", "label": "Format When I Click Away", "title": "Keydown in a text box formats when you press Enter, and (with this on) when you click away from it!", "run": _cbuhkq_207, "checked": _cbuhkq_208}]}]}, {"label": "Un-format", "items": [{"big": True, "icon": "code", "label": "Un-format\nSlide", "title": "Show every Keydown tag on this slide as plain text, so mistakes are easy to fix!", "run": _cbuhkq_209}, {"stack": [{"sm": True, "icon": "pages", "label": "Un-format All Slides", "run": _cbuhkq_210}, {"sm": True, "icon": "textbox", "label": "Un-format Text Box", "run": _cbuhkq_211}]}]}, {"label": "Write", "items": [{"big": True, "icon": "textbox", "label": "Keydown\nText Box", "title": "Write Keydown and see it live, then put it on the slide (or edit the selected box as Keydown)!", "run": _cbuhkq_212}, {"big": True, "icon": "palette", "label": "Keydown\nStyles", "title": "Every Keydown style, by category: select words in a text box, then pick one!", "menu": _cbuhkq_213}]}, {"label": "Help", "items": [{"big": True, "icon": "help", "label": "Keydown\nGuide", "title": "Every Keydown tag, with a preview!", "run": _cbuhkq_214}]}]}, {"id": "design", "label": "Design", "groups": [{"label": "Themes", "items": [{"gallery": True, "cls": "am-theme-gal", "items": themeGalleryItems, "refresh": _cbuhkq_215}]}, {"label": "Customize", "items": [{"big": True, "icon": "background", "label": "Format\nBackground", "run": formatBackground}, {"big": True, "icon": "duplicate", "label": "Apply to\nAll Slides", "run": applyBgToAll}]}]}, {"id": "transitions", "label": "Transitions", "groups": [{"label": "Preview", "items": [{"big": True, "icon": "play", "label": "Preview", "title": "Play this slide's transition", "run": _cbuhkq_216}]}, {"label": "Transition to This Slide", "items": [{"gallery": True, "cls": "am-tr-gal", "items": trGallery}, {"big": True, "icon": "transition", "label": "Effect\nOptions", "menu": trDirMenu, "disabled": _cbuhkq_217}]}, {"label": "Timing", "items": [{"rows": [[{"number": True, "label": "Duration", "unit": "s", "width": 56, "min": 0.1, "max": 10, "step": 0.1, "get": _cbuhkq_218, "set": _cbuhkq_219, "sel": False}], [{"check": True, "label": "After", "get": _cbuhkq_220, "set": _cbuhkq_221}, {"number": True, "unit": "s", "width": 52, "min": 0, "max": 600, "step": 0.5, "title": "Advance to the next slide after this many seconds", "get": _cbuhkq_222, "set": _cbuhkq_223, "sel": False}], [{"sm": True, "icon": "duplicate", "label": "Apply To All", "run": applyTrToAll}]]}]}]}, {"id": "animations", "label": "Animations", "groups": [{"label": "Preview", "items": [{"big": True, "icon": "play", "label": "Preview", "title": "Play this slide's animations", "run": _cbuhkq_224}]}, {"label": "Animation", "items": [{"gallery": True, "cls": "am-an-gal", "items": animGallery}, {"big": True, "icon": "transition", "label": "Effect\nOptions", "menu": animDirMenu, "disabled": _cbuhkq_225}]}, {"label": "Advanced Animation", "items": [{"big": True, "icon": "plus", "label": "Add\nAnimation", "title": "Give the selected object ANOTHER animation (Float In, then Teeter, then Fade Out...)!", "menu": addAnimMenu, "menuCls": "am-add-menu"}, {"big": True, "icon": "animPane", "label": "Animation\nPane", "run": _cbuhkq_226, "checked": _cbuhkq_227}]}, {"label": "Timing", "items": [{"rows": [[{"select": True, "title": "Start", "width": 128, "options": [["click", "On Click"], ["with", "With Previous"], ["after", "After Previous"]], "get": _cbuhkq_228, "set": _cbuhkq_229, "sel": False, "disabled": noAnim}, {"sm": True, "icon": "arrowUp", "label": "Earlier", "run": _cbuhkq_230}], [{"number": True, "label": "Duration", "unit": "s", "width": 52, "min": 0.05, "max": 20, "step": 0.05, "get": _cbuhkq_231, "set": _cbuhkq_232, "sel": False, "disabled": noAnim}, {"sm": True, "icon": "arrowDown", "label": "Later", "run": _cbuhkq_233}], [{"number": True, "label": "Delay", "unit": "s", "width": 52, "min": 0, "max": 60, "step": 0.25, "get": _cbuhkq_234, "set": _cbuhkq_235, "sel": False, "disabled": noAnim}, {"sm": True, "icon": "x", "label": "Remove", "run": _cbuhkq_236}]]}]}]}, {"id": "show", "label": "Slide Show", "groups": [{"label": "Start Slide Show", "items": [{"big": True, "icon": "play", "label": "From\nBeginning", "kbd": "F5", "run": _cbuhkq_237}, {"big": True, "icon": "playFrom", "label": "From Current\nSlide", "run": _cbuhkq_238}, {"big": True, "icon": "notes", "label": "Presenter\nView", "title": "A second window with your notes, the next slide and a timer! During the show use L laser, D pen, H highlighter, E erase!", "run": _cbuhkq_239}]}, {"label": "Set Up", "items": [{"big": True, "icon": "eye", "label": "Hide\nSlide", "run": toggleHidden, "checked": _cbuhkq_240}, {"stack": [{"check": True, "label": "Loop Continuously", "get": _cbuhkq_241, "set": _cbuhkq_242}, {"check": True, "label": "Full Screen", "get": _cbuhkq_243, "set": _cbuhkq_244}]}]}]}, {"id": "view", "label": "View", "groups": [{"label": "Presentation Views", "items": [{"big": True, "icon": "slide", "label": "Normal", "run": _cbuhkq_245, "checked": _cbuhkq_246}, {"big": True, "icon": "sorter", "label": "Slide\nSorter", "run": _cbuhkq_247, "checked": _cbuhkq_248}, {"big": True, "icon": "notes", "label": "Notes", "run": _cbuhkq_249, "checked": _cbuhkq_250}]}, {"label": "Show", "items": [{"stack": [snapCheck("hCenter", "Center Guides ↔"), snapCheck("vCenter", "Center Guides ↕"), snapCheck("objects", "Smart Guides")]}, {"stack": [snapCheck("grid", "Snap to Grid")]}]}, {"label": "Zoom", "items": [{"big": True, "icon": "zoom", "label": "Zoom", "menu": _cbuhkq_251}, {"big": True, "icon": "fullscreen", "label": "Fit to\nWindow", "run": _cbuhkq_254}]}, {"label": "Layout", "items": [{"big": True, "icon": "layout", "label": "Layout", "menu": _cbuhkq_255}]}]}, {"id": "help", "label": "Help", "groups": [{"label": "Help", "items": [{"big": True, "icon": "help", "label": "Help\nDeck", "run": helpDeck}]}]}]
    # ---------- Boot ----------
    buildExtras()
    def _cbuhkq_258():
        return editingSpan()
    def _cbuhkq_259():
        return (slides[0].title or "Presentation") if slides[0] else "Presentation"
    def _cbuhkq_260(name):
        saveState()
        slides[0].title = name
        inp = document.getElementById("slide-title-input")
        if inp and (activeSlideIndex == 0):
            inp.value = name
        renderThumbnails()
    def _cbuhkq_261():
        exportKaFile()
        OS.flashSaved("Saved!")
    def _cbuhkq_262():
        undo()
        OS.sync()
    def _cbuhkq_263():
        redo()
        OS.sync()
    def _cbuhkq_264():
        SHOW.start(0)
    def _cbuhkq_265():
        s = slide()
        n = SHOW.entries(s).length
        return [((("Slide <b>" + (activeSlideIndex + 1)) + "</b> of <b>") + slides.length) + "</b>", ("★ " + OS.esc(TR[s.transition.type].label)) if s.transition else "No transition", (("<b>" + n) + "</b> animation") + ("" if (n == 1) else "s"), "Hidden slide" if s.hidden else ""].filter(Boolean)
    def _cbuhkq_266():
        prefs.notes = not prefs.notes
        savePrefs()
        applyView()
    def _cbuhkq_267():
        return prefs.notes
    def _cbuhkq_268():
        setSorter(False)
    def _cbuhkq_269():
        return not prefs.sorter
    def _cbuhkq_270():
        setSorter(True)
    def _cbuhkq_271():
        return prefs.sorter
    def _cbuhkq_272():
        SHOW.start(activeSlideIndex)
    def _cbuhkq_273():
        return prefs.zoom
    def _cbuhkq_274(z):
        prefs.zoom = Math.max(0.5, Math.min(1.5, z))
        savePrefs()
        fitCanvas()
    def _cbuhkq_275(q):
        out = []
        def _cbuhkq_276(s, i):
            def _cbuhkq_277(e):
                return plain(e.content)
            t = ((s.title or "") + " ") + s.elements.map(_cbuhkq_277).join(" ")
            if t.toLowerCase().indexOf(q) != (-1):
                def _cbuhkq_278():
                    window.Amber.goToSlide(i)
                out.push({"label": (("Go to slide " + (i + 1)) + ": ") + (s.title or ""), "icon": "slide", "where": "Slides", "it": {"run": _cbuhkq_278}})
        slides.forEach(_cbuhkq_276)
        return out.slice(0, 5)
    def _cbuhkq_279():
        applyView()
        renderThumbnails()
        renderActiveSlide()
    OS.init({"app": "Amber", "officeName": "PowerPoint", "kind": "ppt", "key": "amber", "icon": "favicon-96.png", "officeHint": "A ribbon with Transitions and Animations, a Notes pane and a Slide Sorter, like PowerPoint!", "classicHint": "The original Amber: a glass sidebar, gel tool buttons and a golden toolbar!", "nova": True, "theme": {"accent": "#d97706", "accent-d": "#b45309", "accent-l": "#fef3c7", "title": "#d97706", "gel1": "#fbbf24", "gel2": "#d97706", "gel-border": "#fde68a", "gel-glow": "rgba(217, 119, 6, 0.35)", "glow": "rgba(253, 230, 138, 0.9)", "thumb-bg": "#0f172a"}, "editor": _cbuhkq_258, "keepSelection": True, "title": _cbuhkq_259, "rename": _cbuhkq_260, "qat": [{"icon": "save", "title": "Save a copy (.ka, ⌘S)", "run": _cbuhkq_261}, {"icon": "undo", "title": "Undo (⌘Z)", "run": _cbuhkq_262}, {"icon": "redo", "title": "Redo (⌘⇧Z)", "run": _cbuhkq_263}, {"icon": "play", "title": "Start From Beginning (F5)", "run": _cbuhkq_264}], "tabs": tabs, "backstage": backstage, "settings": settingsExtra, "status": _cbuhkq_265, "views": [{"icon": "notes", "title": "Notes", "run": _cbuhkq_266, "active": _cbuhkq_267}, {"icon": "slide", "title": "Normal", "run": _cbuhkq_268, "active": _cbuhkq_269}, {"icon": "sorter", "title": "Slide Sorter", "run": _cbuhkq_270, "active": _cbuhkq_271}, {"icon": "play", "title": "Slide Show (from current slide)", "run": _cbuhkq_272}], "zoom": {"get": _cbuhkq_273, "set": _cbuhkq_274, "min": 50, "max": 150}, "searchExtra": _cbuhkq_275, "onLayout": _cbuhkq_279})
    # Amber Classic's dead Help Deck + Settings buttons now work, with layout cards!
    foot = document.querySelectorAll("#sidebar .sidebar-action-btn")
    if foot[0]:
        foot[0].addEventListener("click", helpDeck)
    if foot[1]:
        def _cbuhkq_280():
            box = document.createElement("div")
            box.className = "am-classic-settings"
            box.innerHTML = "<h4>Layout</h4>"
            box.appendChild(OS.layoutCards())
            h = document.createElement("h4")
            h.textContent = "Slide Show"
            box.appendChild(h)
            o = document.createElement("div")
            o.className = "os-opts"
            def _cbuhkq_281():
                return SHOW.prefs.fullscreen
            def _cbuhkq_282(v):
                SHOW.prefs.fullscreen = v
                SHOW.savePrefs()
            o.appendChild(OS.optRow("Full screen", "Slide shows fill the whole screen!", _cbuhkq_281, _cbuhkq_282))
            def _cbuhkq_283():
                return SHOW.prefs.loop
            def _cbuhkq_284(v):
                SHOW.prefs.loop = v
                SHOW.savePrefs()
            o.appendChild(OS.optRow("Loop continuously", "After the last slide, start again!", _cbuhkq_283, _cbuhkq_284))
            box.appendChild(o)
            OS.dialog("Settings", box, [{"label": "Done", "primary": True, "value": True}], {"cls": "wide am-classic-dlg"})
        foot[1].addEventListener("click", _cbuhkq_280)
    # Re-badge when the Animations tab opens; refit the slide on resizes!
    def _cbuhkq_285():
        setTimeout(badges, 0)
    document.getElementById("os-tabs").addEventListener("click", _cbuhkq_285)
    window.addEventListener("resize", fitCanvas)
    if window.ResizeObserver:
        new ResizeObserver(fitCanvas).observe(document.querySelector(".canvas-stage"))
    def _cbuhkq_286():
        if office():
            OS.flashSaved("Saved")
    window.Amber.onSaved = _cbuhkq_286
    def _cbuhkq_287(e):
        if (not office()) or SHOW.isShowing():
            return
        if e.key == "F5":
            e.preventDefault()
            SHOW.start(activeSlideIndex if e.shiftKey else 0)
            return
        t = e.target
        typing = t and (t.isContentEditable or regex("^(INPUT|TEXTAREA|SELECT)$", "").test(t.tagName))
        mod = e.metaKey or e.ctrlKey
        if typing:
            return
        if (mod and (e.key.toLowerCase() == "c")) and activeEl():
            e.preventDefault()
            copyEl(False)
        elif (mod and (e.key.toLowerCase() == "x")) and activeEl():
            e.preventDefault()
            copyEl(True)
        elif (mod and (e.key.toLowerCase() == "v")) and clip:
            e.preventDefault()
            pasteEl()
        elif (mod and (e.key.toLowerCase() == "d")) and activeEl():
            e.preventDefault()
            duplicateEl()
        elif mod and (e.key.toLowerCase() == "m"):
            e.preventDefault()
            newSlide("content")
    document.addEventListener("keydown", _cbuhkq_287)
    renderThumbnails()
    renderActiveSlide()
    applyView()
_cbuhkq_1()
