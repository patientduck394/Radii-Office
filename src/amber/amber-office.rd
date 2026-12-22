# radix: js
# =====================================================================
# Amber's PowerPoint layout! A ribbon (Home, Insert, Design, Transitions,
# Animations, Slide Show, View), a big zoomed slide, a Notes pane, an
# Animation Pane, a Slide Sorter and drag-to-reorder thumbnails, all on
# top of Amber's own slide engine. Amber Classic stays one click away!
# Loaded after slides-app.js, office-shell.js and
# amber-show.js!
# =====================================================================
def fn_uhkq():
    use strict
    if not window.OfficeShell or not window.AmberShow or typeof(slides) == "undefined":
        return
    OS = window.OfficeShell
    SHOW = window.AmberShow
    FX = SHOW.EFFECTS
    TR = SHOW.TRANSITIONS
    PREF_KEY = "amber_ppt_prefs"
    def fn_2():
        try:
            return JSON.parse(localStorage.getItem(PREF_KEY) or "{}") or {}
        except Exception as e:
            return {}
    prefs = Object.assign({"notes": True, "animPane": False, "zoom": 1, "sorter": False}, fn_2())
    def savePrefs():
        try:
            localStorage.setItem(PREF_KEY, JSON.stringify(prefs))
        except Exception as e:
            pass
    def office():
        return document.body.classList.contains("os-office")
    # ---------- Model helpers ----------
    def PLUS():
        return window.AmberPlus or {}
    def MORE():
        return window.AmberMore or {}
    def KDA():
        return window.AmberKeydown or None
    def slide():
        return slides[activeSlideIndex]
    def activeEl():
        if not activeElementId:
            return None
        def find_e(e):
            return e.id == activeElementId
        return slide().elements.find(find_e) or None
    def refresh():
        renderThumbnails()
        renderActiveSlide()
        OS.sync()
    def needEl(fn):
        def fn_3():
            el = activeEl()
            if not el:
                OS.toast("Select an object on the slide first!")
                return
            fn(el)
        return fn_3
    def uid(p):
        return p + "-" + Date.now().toString(36) + "-" + Math.random().toString(36).slice(2, 7)
    def plain(html):
        d = document.createElement("div")
        d.innerHTML = html or ""
        return (d.textContent or "").trim()
    def editingSpan():
        if editingElementId is null:
            return None
        return document.querySelector("#slide-canvas .slide-element[data-el-id=\"" + editingElementId + "\"] .slide-text-content")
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
        def each_a(a, k):
            a.order = nextOrder() + k
        (c.anims or []).forEach(each_a)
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
    def fn_4():
        return [textEl("CLICK TO ADD TITLE", 130, 110, 500, 64, "40px", {"textAlign": "center"}), textEl("Click to add subtitle", 210, 160, 400, 36, "20px", {"zIndex": 2, "textAlign": "center"})]
    def fn_5():
        return [textEl("Slide Title", 30, 40, 640, 54, "32px"), textEl("• First point<br>• Second point<br>• Third point", 110, 50, 600, 230, "22px", {"zIndex": 2, "textAlign": "left"})]
    def fn_6():
        return [textEl("Section Title", 150, 60, 600, 64, "44px", {"textAlign": "left"}), textEl("A short description", 226, 64, 560, 34, "18px", {"zIndex": 2, "textAlign": "left"})]
    def fn_7():
        return [textEl("Slide Title", 30, 40, 640, 54, "32px"), textEl("• Left point<br>• Left point", 110, 40, 300, 220, "20px", {"zIndex": 2, "textAlign": "left"}), textEl("• Right point<br>• Right point", 110, 380, 300, 220, "20px", {"zIndex": 3, "textAlign": "left"})]
    def fn_8():
        return [textEl("Slide Title", 30, 40, 640, 54, "32px")]
    def fn_9():
        return []
    LAYOUTS = {"title": {"label": "Title Slide", "make": fn_4}, "content": {"label": "Title and Content", "make": fn_5}, "section": {"label": "Section Header", "make": fn_6}, "two": {"label": "Two Content", "make": fn_7}, "titleOnly": {"label": "Title Only", "make": fn_8}, "blank": {"label": "Blank", "make": fn_9}}
    def newSlide(kind):
        global activeSlideIndex, activeElementId, editingElementId
        saveState()
        L = LAYOUTS[kind] or LAYOUTS.content
        cur = slide()
        slides.splice(activeSlideIndex + 1, 0, {"id": uid("slide"), "title": L.label, "background": cur.background if cur else BG_DEFAULT, "elements": L.make(), "transition": JSON.parse(JSON.stringify(cur.transition)) if cur and cur.transition else None, "notes": "", "hidden": False})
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
        def each_el(el):
            el.morphId = el.morphId or el.id
            el.id = uid("el")
        copy.elements.forEach(each_el)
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
        if from_ == to or to < 0 or to >= slides.length:
            return
        saveState()
        const [s] = slides.splice(from_, 1)
        slides.splice(to, 0, s)
        activeSlideIndex = to
        refresh()
    def flyInThumb():
        def frame():
            t = document.querySelectorAll("#thumbnail-strip .thumbnail-card")[activeSlideIndex]
            if t:
                t.classList.remove("am-thumb-in")
                void t.offsetWidth
                t.classList.add("am-thumb-in")
                t.scrollIntoView({"block": "nearest", "behavior": "smooth"})
        requestAnimationFrame(frame)
    # ---------- Text ----------
    FONTS = [["", "Default"], ["JetBrains Mono", "JetBrains Mono"], ["Segoe UI", "Segoe UI"], ["Arial", "Arial"], ["Georgia", "Georgia"], ["Verdana", "Verdana"], ["Trebuchet MS", "Trebuchet MS"], ["Courier New", "Courier New"], ["Impact", "Impact"], ["Comic Sans MS", "Comic Sans MS"]]
    SIZES = [12, 14, 16, 18, 20, 24, 28, 32, 36, 40, 44, 48, 54, 60, 72, 96]
    def setProp(key, val):
        def need_el_fn_el(el):
            saveState()
            if val == "" or val == None:
                del el[key]
            else:
                el[key] = val
            refresh()
        return needEl(need_el_fn_el)
    def bumpSize(d):
        el = activeEl()
        if not el:
            OS.toast("Select a text box or shape first!")
            return
        cur = parseFloat(el.fontSize) or 18
        def find_s(s):
            return s > cur
        def find_s_2(s):
            return s < cur
        n = SIZES.find(find_s) if d > 0 else SIZES.slice().reverse().find(find_s_2)
        if not n:
            n = cur + 12 if d > 0 else Math.max(8, cur - 2)
        changeActiveFontSize(n + "px")
        OS.sync()
    def wrapWhole(el, tag):
        re = new RegExp("^<" + tag + ">([\\s\\S]*)</" + tag + ">$", "i")
        c = String(el.content or "")
        el.content = c.replace(re, "$1") if re.test(c) else "<" + tag + ">" + c + "</" + tag + ">"
    def textStyle(cmd, tag):
        def fn_10():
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
            def need_el_fn_el_2(el):
                saveState()
                wrapWhole(el, tag)
                refresh()
            needEl(need_el_fn_el_2)()
        return fn_10
    def hasTag(tag):
        span = editingSpan()
        if span:
            try:
                return document.queryCommandState({"b": "bold", "i": "italic", "u": "underline", "s": "strikeThrough"}[tag])
            except Exception as e:
                return False
        el = activeEl()
        return not not (el and new RegExp("^<" + tag + ">", "i").test(String(el.content or "")))
    def clearText():
        def need_el_fn_el_3(el):
            saveState()
            el.content = OS.esc(plain(el.content))
            del el.fontFamily
            del el.textAlign
            refresh()
        needEl(need_el_fn_el_3)()
    COLORS = ["#ffffff", "#f8fafc", "#cbd5e1", "#64748b", "#334155", "#0f172a", "#000000", "#fbbf24", "#f59e0b", "#d97706", "#ef4444", "#ec4899", "#a855f7", "#6366f1", "#3b82f6", "#0ea5e9", "#06b6d4", "#14b8a6", "#22c55e", "#84cc16"]
    lastText = "#fbbf24"
    lastFill = "#38bdf8"
    def pickCustom(cur, cb):
        inp = document.createElement("input")
        inp.type = "color"
        inp.value = cur if regex(r"^#[0-9a-f]{6}$", "i").test(cur) else "#ffffff"
        inp.style.cssText = "position:fixed;left:-40px;top:0;opacity:0"
        document.body.appendChild(inp)
        def on_change():
            cb(inp.value)
            inp.remove()
        inp.addEventListener("change", on_change)
        def on_blur():
            def later():
                inp.remove()
            setTimeout(later, 400)
        inp.addEventListener("blur", on_blur)
        inp.click()
    def textColorMenu():
        def map_c(c):
            def fn_11():
                lastText = c
                def need_el_fn():
                    changeActiveTextColor(c)
                needEl(need_el_fn)()
            return {"color": c, "title": c, "run": fn_11}
        def fn_12():
            el = activeEl()
            if not el:
                OS.toast("Select an object first!")
                return
            def pick_custom_fn_c(c):
                lastText = c
                changeActiveTextColor(c)
            pickCustom(el.color, pick_custom_fn_c)
        return [{"header": "Font Color"}, {"swatches": COLORS.map(map_c), "cols": 10}, {"sep": True}, {"label": "More Colors…", "icon": "palette", "run": fn_12}]
    def fillMenu():
        def map_c_2(c):
            def fn_13():
                lastFill = c
                applyFill(c)
            return {"color": c, "title": c, "run": fn_13}
        def fn_14():
            el = activeEl()
            if not el:
                OS.toast("Select a shape first!")
                return
            def pick_custom_fn_c_2(c):
                lastFill = c
                applyFill(c)
            pickCustom(el.fillColor, pick_custom_fn_c_2)
        return [{"header": "Shape Fill"}, {"swatches": COLORS.map(map_c_2), "cols": 10}, {"sep": True}, {"label": "More Colors…", "icon": "palette", "run": fn_14}]
    def applyFill(c):
        el = activeEl()
        if not el or el.type != "shape":
            OS.toast("Select a shape to fill!")
            return
        changeActiveShapeColor(c)
        OS.sync()
    # ---------- Shapes ----------
    SHAPES = [["rect", "Rectangle"], ["rounded", "Rounded Rectangle"], ["circle", "Oval"], ["diamond", "Diamond"], ["triangle", "Triangle"], ["star", "Star"], ["heart", "Heart"], ["hexagon", "Hexagon"], ["arrow-right", "Right Arrow"], ["arrow-left", "Left Arrow"], ["speech", "Speech Bubble"], ["plus", "Plus"], ["chip", "Aero Chip"]]
    def shapeIcon(t):
        p = {"rect": "<rect x=\"3\" y=\"6\" width=\"18\" height=\"12\" rx=\"1\"/>", "rounded": "<rect x=\"3\" y=\"6\" width=\"18\" height=\"12\" rx=\"4\"/>", "circle": "<ellipse cx=\"12\" cy=\"12\" rx=\"9\" ry=\"7\"/>", "diamond": "<path d=\"M12 3l9 9-9 9-9-9z\"/>", "triangle": "<path d=\"M12 4l9 16H3z\"/>", "star": "<path d=\"M12 3l2.7 5.6 6.1.8-4.5 4.2 1.1 6-5.4-2.9-5.4 2.9 1.1-6-4.5-4.2 6.1-.8z\"/>", "heart": "<path d=\"M12 20s-8-5-8-11a4.5 4.5 0 0 1 8-2.5A4.5 4.5 0 0 1 20 9c0 6-8 11-8 11z\"/>", "hexagon": "<path d=\"M7 4h10l5 8-5 8H7l-5-8z\"/>", "arrow-right": "<path d=\"M3 9h11V5l7 7-7 7v-4H3z\"/>", "arrow-left": "<path d=\"M21 9H10V5l-7 7 7 7v-4h11z\"/>", "speech": "<path d=\"M4 5h16v10H10l-5 4v-4H4z\"/>", "plus": "<path d=\"M9 3h6v6h6v6h-6v6H9v-6H3V9h6z\"/>", "chip": "<rect x=\"2\" y=\"8\" width=\"20\" height=\"8\" rx=\"4\"/>"}[t] or ""
        return "<svg class=\"os-ico\" viewBox=\"0 0 24 24\" fill=\"color-mix(in srgb, var(--os-accent) 22%, transparent)\" stroke=\"currentColor\" stroke-width=\"1.6\" stroke-linejoin=\"round\">" + p + "</svg>"
    def shapesMenu():
        def map_s(s):
            def fn_15():
                addShape(s[0])
                OS.sync()
            return {"html": shapeIcon(s[0]), "title": s[1], "run": fn_15}
        return [{"header": "Shapes"}, {"cols": 7, "cls": "am-shape-grid", "swatches": SHAPES.map(map_s)}]
    def arrangeMenu():
        def need_el_fn_2():
            changeLayer("front")
        def need_el_fn_3():
            changeLayer("forward")
        def need_el_fn_4():
            changeLayer("backward")
        def need_el_fn_5():
            changeLayer("back")
        def need_el_fn_el_4(el):
            saveState()
            el.left = Math.round((720 - (el.width or 120)) / 2)
            refresh()
        def need_el_fn_el_5(el):
            saveState()
            el.top = Math.round((405 - (el.height or 60)) / 2)
            refresh()
        return [{"label": "Bring to Front", "icon": "bringFront", "run": needEl(need_el_fn_2)}, {"label": "Bring Forward", "icon": "arrowUp", "run": needEl(need_el_fn_3)}, {"label": "Send Backward", "icon": "arrowDown", "run": needEl(need_el_fn_4)}, {"label": "Send to Back", "icon": "sendBack", "run": needEl(need_el_fn_5)}, {"sep": True}, {"label": "Align Center (horizontal)", "icon": "aCenter", "run": needEl(need_el_fn_el_4)}, {"label": "Align Middle (vertical)", "icon": "aJustify", "run": needEl(need_el_fn_el_5)}]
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
        def map_t(t):
            def fn_16():
                changeBackground(t[1])
                OS.sync()
            def fn_17():
                return slide().background == t[1]
            return {"label": t[0], "title": t[0], "preview": "<i class=\"am-theme-prev\" style=\"background:" + t[1] + "\"><b>Aa</b></i>", "run": fn_16, "active": fn_17}
        return THEMES.map(map_t)
    def applyBgToAll():
        saveState()
        bg = slide().background
        def each_s(s):
            s.background = bg
        slides.forEach(each_s)
        refresh()
        OS.toast("Background applied to all " + slides.length + " slides!")
    def formatBackground():
        cur = slide().background
        m = String(cur).match(regex(r"#[0-9a-f]{6}", "gi")) or ["#fbbf24", "#d97706"]
        box = document.createElement("div")
        box.innerHTML = "<div class=\"am-bg-row\"><label class=\"os-field\"><span>Top color</span><input type=\"color\" id=\"am-bg-a\" value=\"" + m[0] + "\"></label><label class=\"os-field\"><span>Bottom color</span><input type=\"color\" id=\"am-bg-b\" value=\"" + (m[1] or m[0]) + "\"></label></div>" + "<label class=\"os-check\"><input type=\"checkbox\" id=\"am-bg-solid\"><span>Solid color (use the top color only)</span></label><div class=\"am-bg-prev\" id=\"am-bg-prev\"></div>"
        def css():
            a = box.querySelector("#am-bg-a").value
            b = box.querySelector("#am-bg-b").value
            return a if box.querySelector("#am-bg-solid").checked else "linear-gradient(180deg, " + a + " 0%, " + b + " 100%)"
        def upd():
            box.querySelector("#am-bg-prev").style.background = css()
        box.addEventListener("input", upd)
        box.addEventListener("change", upd)
        setTimeout(upd, 0)
        def fn_18():
            return {"all": True, "css": css()}
        def fn_19():
            return {"css": css()}
        def then_v(v):
            if not v:
                return
            changeBackground(v.css)
            if v.all:
                applyBgToAll()
        OS.dialog("Format Background", box, [{"label": "Cancel", "value": None}, {"label": "Apply to All", "value": fn_18}, {"label": "Apply", "primary": True, "value": fn_19}]).then(then_v)
    # ---------- Transitions ----------
    def curTr():
        return slide().transition or None
    def setTransition(type):
        saveState()
        if type == "none":
            slide().transition = None
        else:
            const old = slide().transition or {}
            slide().transition = {"type": type, "dir": old.dir or "left" if TR[type].dirs else "left", "duration": old.duration or (1.2 if type == "morph" else 0.8), "advanceAfter": old.advanceAfter if old.advanceAfter != None else None}
        refresh()
        if type != "none":
            SHOW.preview(activeSlideIndex, {"animations": False})
    def trDirMenu():
        t = curTr()
        if not t or not TR[t.type].dirs:
            return [{"header": "This transition has no direction options!"}]
        names = {"left": "Vertical Out", "up": "Horizontal Out"} if t.type == "split" else {"left": "From Right", "right": "From Left", "up": "From Bottom", "down": "From Top"}
        def map_d(d):
            def fn_20():
                saveState()
                t.dir = d
                refresh()
                SHOW.preview(activeSlideIndex, {"animations": False})
            return {"label": names[d], "icon": {"left": "chevLeft", "right": "chevRight", "up": "arrowUp", "down": "arrowDown"}[d], "checked": t.dir == d, "run": fn_20}
        return Object.keys(names).map(map_d)
    def applyTrToAll():
        saveState()
        t = curTr()
        def each_s_2(s):
            s.transition = JSON.parse(JSON.stringify(t)) if t else None
        slides.forEach(each_s_2)
        refresh()
        OS.toast(TR[t.type].label + " applied to all " + slides.length + " slides!" if t else "Transitions removed from every slide!")
    # Little animated previews of each transition (they play on hover)!
    def trPreview(type):
        return "<i class=\"am-trp am-trp-" + type + "\"><i class=\"a\"></i><i class=\"b\"></i></i>"
    def map_k(k):
        def fn_21():
            setTransition(k)
        def fn_22():
            t = curTr()
            return not t if k == "none" else not not (t and t.type == k)
        return {"label": TR[k].label, "title": TR[k].label + (": matching objects glide between slides!" if k == "morph" else ""), "preview": trPreview(k), "run": fn_21, "active": fn_22}
    trGallery = Object.keys(TR).map(map_k)
    # ---------- Animations (an object can have several, in a row!) ----------
    # Which of the selected object's animations the ribbon edits: {el, idx}!
    pick = {"el": None, "idx": 0}
    def anims(el):
        if not el.anims:
            el.anims = []
        return el.anims
    def hasAnims(el):
        return not not (el and el.anims and el.anims.length)
    # Every animation on the slide, in play order: [{el, a}]!
    def animated():
        return SHOW.entries(slide())
    def nextOrder():
        m = 0
        def each_e(e):
            def each_a_2(a):
                m = Math.max(m, a.order or 0)
            (e.anims or []).forEach(each_a_2)
        slide().elements.forEach(each_e)
        return m + 1
    def renumber():
        def each_en(en, i):
            en.a.order = i + 1
        animated().forEach(each_en)
    def curAnim():
        el = activeEl()
        if not hasAnims(el):
            return None
        idx = Math.min(pick.idx, el.anims.length - 1) if pick.el == el.id else 0
        return el.anims[idx]
    def selectAnim(el, a):
        pick = {"el": el.id, "idx": Math.max(0, el.anims.indexOf(a))}
    def newEntry(effect, from_):
        fx = FX[effect]
        return {"effect": effect, "dir": from_ and from_.dir or ("right" if fx.kind == "exit" else "left") if fx.dirs else "up", "start": from_.start if from_ else "click", "duration": from_.duration if from_ and from_.effect != "appear" and effect != "appear" else fx.dur or 0.6, "delay": from_.delay if from_ else 0, "order": from_.order if from_ else nextOrder()}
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
        def keep_en(en):
            return en.el == el and en.a != entry
        mine = list.filter(keep_en)
        before = list.indexOf(mine[mine.length - 1]) + 1 if mine.length else list.length - 1
        def keep_en_2(en):
            return en.a != entry
        without = list.filter(keep_en_2)
        without.splice(Math.min(before, without.length), 0, {"el": el, "a": entry})
        def each_en_2(en, i):
            en.a.order = i + 1
        without.forEach(each_en_2)
        refresh()
        SHOW.previewElement(el, entry)
        OS.toast(FX[effect].label + " added! This object now has " + el.anims.length + " animation" + ("" if el.anims.length == 1 else "s") + "!")
    def addAnimMenu():
        out = []
        def each_kind(kind):
            out.push({"header": kind[0].toUpperCase() + kind.slice(1)})
            def keep_k(k):
                return FX[k].kind == kind
            def map_k_2(k):
                def fn_23():
                    addAnim(k)
                return {"html": "<b style=\"color:" + KIND_COLOR[kind] + "\">★</b><span>" + OS.esc(FX[k].label) + "</span>", "title": "Add " + FX[k].label, "run": fn_23}
            out.push({"cols": 6, "cls": "am-add-grid", "swatches": Object.keys(FX).filter(keep_k).map(map_k_2)})
        ["entrance", "emphasis", "exit"].forEach(each_kind)
        return out
    def animDirMenu():
        a = curAnim()
        el = activeEl()
        if not a or not FX[a.effect].dirs:
            return [{"header": "Pick Fly In, Wipe or Fly Out for direction options!"}]
        kind = FX[a.effect].kind
        names = {"left": "To Left", "right": "To Right", "up": "To Top", "down": "To Bottom"} if kind == "exit" else {"left": "From Left", "right": "From Right", "up": "From Bottom", "down": "From Top"}
        def map_d_2(d):
            def fn_24():
                saveState()
                a.dir = d
                refresh()
                SHOW.previewElement(el, a)
            return {"label": names[d], "icon": {"left": "chevLeft", "right": "chevRight", "up": "arrowUp", "down": "arrowDown"}[d], "checked": a.dir == d, "run": fn_24}
        return Object.keys(names).map(map_d_2)
    # Move Earlier / Later: shift the picked animation through the slide's play order!
    def moveAnim(d):
        a = curAnim()
        if not a:
            OS.toast("Select an animated object first!")
            return
        list = animated()
        def find_index_en(en):
            return en.a == a
        i = list.findIndex(find_index_en)
        j = i + d
        if j < 0 or j >= list.length:
            return
        saveState()
        const [en] = list.splice(i, 1)
        list.splice(j, 0, en)
        def each_x(x, k):
            x.a.order = k + 1
        list.forEach(each_x)
        refresh()
    KIND_COLOR = {"entrance": "#22c55e", "emphasis": "#f59e0b", "exit": "#ef4444"}
    def animPreview(k):
        f = FX[k]
        return "<i class=\"am-anp\" style=\"--k:" + KIND_COLOR[f.kind] + "\"><b class=\"am-anp-" + k + "\">★</b></i>"
    def fn_25():
        setAnim("none")
    def fn_26():
        e = activeEl()
        return not not e and not hasAnims(e)
    def map_k_3(k):
        def fn_27():
            setAnim(k)
        def fn_28():
            a = curAnim()
            return not not (a and a.effect == k)
        return {"label": FX[k].label, "title": FX[k].label + " (" + FX[k].kind + ")", "cls": "am-k-" + FX[k].kind, "preview": animPreview(k), "run": fn_27, "active": fn_28}
    animGallery = [{"label": "None", "title": "Remove the selected animation", "preview": "<i class=\"am-anp\" style=\"--k:#94a3b8\"><b>∅</b></i>", "run": fn_25, "active": fn_26}].concat(Object.keys(FX).map(map_k_3))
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
        if not c or not stage:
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
        def each_b(b):
            b.remove()
        c.querySelectorAll(".am-badge").forEach(each_b)
        show = office() and (document.querySelector("#os-tabs .os-tab.on[data-tab=\"animations\"]") or prefs.animPane)
        if not show:
            return
        steps = SHOW.buildSteps(slide())
        num = {}
        n = 0
        def each_st(st, i):
            label = 0 if st.auto else (++n)
            def each_it(it):
                (num[it.el.id] := num[it.el.id] or []).push({"n": label, "kind": FX[it.a.effect].kind})
            st.items.forEach(each_it)
        steps.forEach(each_st)
        def each_id(id):
            node = c.querySelector(".slide-element[data-el-id=\"" + id + "\"]")
            if not node:
                return
            b = document.createElement("span")
            b.className = "am-badge am-badge-" + num[id][0].kind
            def map_x(x):
                return x.n
            def keep_n(n, i, arr):
                return arr.indexOf(n) == i
            b.textContent = num[id].map(map_x).filter(keep_n).join(",") + (" ×" + num[id].length if num[id].length > 1 else "")
            node.appendChild(b)
        Object.keys(num).forEach(each_id)
    def decorateThumbs():
        cards = document.querySelectorAll("#thumbnail-strip .thumbnail-card")
        def each_card(card, i):
            s = slides[i]
            if not s:
                return
            card.classList.toggle("am-hidden-slide", not not s.hidden)
            if s.transition or s.elements.some(hasAnims):
                const st = document.createElement("span")
                st.className = "am-thumb-star"
                st.title = (TR[s.transition.type].label + " transition" if s.transition else "") + ((" + " if s.transition else "") + "animations" if s.elements.some(hasAnims) else "")
                st.textContent = "★"
                card.appendChild(st)
            if card._amWired:
                return
            card._amWired = True
            card.draggable = True
            def on_dragstart(e):
                card.classList.add("am-dragging")
                e.dataTransfer.effectAllowed = "move"
                e.dataTransfer.setData("text/amber-slide", String([].indexOf.call(card.parentNode.children, card)))
            card.addEventListener("dragstart", on_dragstart)
            def on_dragend():
                card.classList.remove("am-dragging")
                def each_x_2(x):
                    x.classList.remove("am-drop-before", "am-drop-after")
                document.querySelectorAll(".am-drop-before,.am-drop-after").forEach(each_x_2)
            card.addEventListener("dragend", on_dragend)
            def on_dragover(e):
                if not [].includes.call(e.dataTransfer.types, "text/amber-slide"):
                    return
                e.preventDefault()
                r = card.getBoundingClientRect()
                after = e.clientY > r.top + r.height / 2
                card.classList.toggle("am-drop-after", after)
                card.classList.toggle("am-drop-before", not after)
            card.addEventListener("dragover", on_dragover)
            def on_dragleave():
                card.classList.remove("am-drop-before", "am-drop-after")
            card.addEventListener("dragleave", on_dragleave)
            def on_drop(e):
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
            card.addEventListener("drop", on_drop)
            def on_contextmenu(e):
                e.preventDefault()
                idx = [].indexOf.call(card.parentNode.children, card)
                if idx != activeSlideIndex:
                    card.click()
                def fn_29():
                    newSlide("content")
                def fn_30():
                    moveSlide(activeSlideIndex, activeSlideIndex - 1)
                def fn_31():
                    moveSlide(activeSlideIndex, activeSlideIndex + 1)
                def fn_32():
                    SHOW.start(activeSlideIndex)
                OS.openMenu(None, [{"label": "New Slide", "icon": "newSlide", "run": fn_29}, {"label": "Duplicate Slide", "icon": "duplicate", "run": duplicateSlide}, {"label": "Unhide Slide" if slides[idx] and slides[idx].hidden else "Hide Slide", "icon": "eye", "run": toggleHidden}, {"sep": True}, {"label": "Move Up", "icon": "arrowUp", "run": fn_30}, {"label": "Move Down", "icon": "arrowDown", "run": fn_31}, {"sep": True}, {"label": "Present From Here", "icon": "play", "run": fn_32}, {"label": "Delete Slide", "icon": "trash", "run": deleteSlide}], {"x": e.clientX, "y": e.clientY})
            card.addEventListener("contextmenu", on_contextmenu)
        cards.forEach(each_card)
    def syncNotes():
        ta = document.getElementById("amber-notes-text")
        if ta and document.activeElement != ta:
            ta.value = slide().notes or ""
    def renderAnimPane():
        list = document.getElementById("am-pane-list")
        if not list:
            return
        items = animated()
        steps = SHOW.buildSteps(slide())
        stepOf = new Map()
        n = 0
        def each_st_2(st):
            label = 0 if st.auto else (++n)
            def each_it_2(it):
                stepOf.set(it.a, label)
            st.items.forEach(each_it_2)
        steps.forEach(each_st_2)
        if not items.length:
            list.innerHTML = "<p class=\"am-pane-empty\">No animations yet! Select an object, then pick an effect on the Animations tab! Use <b>Add Animation</b> to give one object several effects in a row!</p>"
            return
        cur = curAnim()
        def map_en(en, i):
            e = en.el
            a = en.a
            f = FX[a.effect]
            txt = plain(e.content) or ((e.shapeType or "Shape").replace(regex(r"-", "g"), " ") if e.type == "shape" else "Text")
            nth = " <i class=\"am-pane-nth\">" + (e.anims.indexOf(a) + 1) + "/" + e.anims.length + "</i>" if e.anims.length > 1 else ""
            together = a.start == "with" and i > 0
            return "<div class=\"am-pane-item" + (" on" if a == cur else "") + (" am-with" if together else "") + "\" data-i=\"" + i + "\"><span class=\"am-pane-num\">" + stepOf.get(a) + "</span><span class=\"am-pane-star\" style=\"color:" + KIND_COLOR[f.kind] + "\">★</span><span class=\"am-pane-name\"><b>" + OS.esc(txt.slice(0, 24)) + nth + "</b><small>" + OS.esc(f.label) + " · " + a.duration + "s" + (" · +" + a.delay + "s" if a.delay else "") + "</small></span>" + "<select class=\"am-pane-start\" data-i=\"" + i + "\" title=\"When it starts\"><option value=\"click\"" + (" selected" if a.start == "click" else "") + ">⦿ On Click</option><option value=\"with\"" + (" selected" if a.start == "with" else "") + ">⇉ With Previous</option><option value=\"after\"" + (" selected" if a.start == "after" else "") + ">⏱ After Previous</option></select>" + "<i class=\"am-pane-bar\" style=\"--k:" + KIND_COLOR[f.kind] + ";--w:" + Math.min(100, a.duration * 40) + "%;--d:" + Math.min(60, (a.delay or 0) * 40) + "%\"></i></div>"
        list.innerHTML = items.map(map_en).join("")
    sorterSig = ""
    def renderSorter():
        box = document.getElementById("amber-sorter")
        if not box or not prefs.sorter or not office():
            return
        sig = JSON.stringify(slides) + activeSlideIndex
        if sig == sorterSig:
            return
        sorterSig = sig
        box.innerHTML = ""
        def each_s_3(s, i):
            card = document.createElement("button")
            card.type = "button"
            card.className = "am-sort-card" + (" on" if i == activeSlideIndex else "") + (" am-hidden-slide" if s.hidden else "")
            card.innerHTML = "<div class=\"am-sort-thumb\"></div><span class=\"am-sort-num\">" + (i + 1) + "</span><span class=\"am-sort-title\">" + OS.esc(s.title or "Slide " + (i + 1)) + "</span>" + ("<span class=\"am-sort-tr\" title=\"Transition\">★ " + OS.esc(TR[s.transition.type].label) + "</span>" if s.transition else "")
            holder = card.querySelector(".am-sort-thumb")
            mini = document.getElementById("thumbnail-strip").children[i]
            if mini:
                const live = mini.querySelector(".thumbnail-live")
                if live:
                    holder.appendChild(live.cloneNode(True))
            card.draggable = True
            def on_click():
                if typeof(activeSlideIndex) != "undefined":
                    window.Amber.goToSlide(i)
                    sorterSig = ""
                    renderSorter()
            card.addEventListener("click", on_click)
            def on_dblclick():
                setSorter(False)
                window.Amber.goToSlide(i)
            card.addEventListener("dblclick", on_dblclick)
            def on_dragstart_2(e):
                e.dataTransfer.setData("text/amber-slide", String(i))
                card.classList.add("am-dragging")
            card.addEventListener("dragstart", on_dragstart_2)
            def on_dragend_2():
                card.classList.remove("am-dragging")
            card.addEventListener("dragend", on_dragend_2)
            def on_dragover_2(e):
                e.preventDefault()
                card.classList.add("am-drop-before")
            card.addEventListener("dragover", on_dragover_2)
            def on_dragleave_2():
                card.classList.remove("am-drop-before")
            card.addEventListener("dragleave", on_dragleave_2)
            def on_drop_2(e):
                e.preventDefault()
                card.classList.remove("am-drop-before")
                from_ = +e.dataTransfer.getData("text/amber-slide")
                to = i
                if from_ < to:
                    to -= 1
                moveSlide(from_, Math.max(0, to))
                sorterSig = ""
                renderSorter()
            card.addEventListener("drop", on_drop_2)
            box.appendChild(card)
        slides.forEach(each_s_3)
    def setSorter(on):
        prefs.sorter = not not on
        savePrefs()
        applyView()
        if on:
            sorterSig = ""
            renderSorter()
    def applyView():
        on = office()
        document.body.classList.toggle("am-notes-on", on and not not prefs.notes)
        document.body.classList.toggle("am-pane-on", on and not not prefs.animPane)
        document.body.classList.toggle("am-sorter", on and not not prefs.sorter)
        fitCanvas()
        badges()
        renderAnimPane()
        renderSorter()
        OS.sync()
    # Wrap Amber's renderers so every redraw keeps the extras fresh!
    origRenderActive = window.renderActiveSlide
    origRenderThumbs = window.renderThumbnails
    def fn_33():
        origRenderActive.apply(this, arguments)
        if not office():
            return
        fitCanvas()
        badges()
        renderAnimPane()
        syncNotes()
        OS.sync()
    window.renderActiveSlide = fn_33
    def fn_34():
        origRenderThumbs.apply(this, arguments)
        decorateThumbs()
        if office():
            renderSorter()
    window.renderThumbnails = fn_34
    # ---------- Extra DOM: notes, animation pane, sorter ----------
    def buildExtras():
        main = document.querySelector(".workspace-viewport-wrapper")
        notes = document.createElement("div")
        notes.id = "amber-notes"
        notes.innerHTML = "<textarea id=\"amber-notes-text\" placeholder=\"Click to add notes\" spellcheck=\"true\"></textarea>"
        main.appendChild(notes)
        ta = notes.querySelector("textarea")
        def on_input():
            slide().notes = ta.value
            if window.Amber.saveNow:
                clearTimeout(ta._t)
                ta._t = setTimeout(window.Amber.saveNow, 300)
        ta.addEventListener("input", on_input)
        sorter = document.createElement("div")
        sorter.id = "amber-sorter"
        main.appendChild(sorter)
        pane = document.createElement("aside")
        pane.id = "amber-anim-pane"
        pane.className = "am-pane"
        pane.innerHTML = "<div class=\"am-pane-head\"><b>Animation Pane</b><button type=\"button\" class=\"am-pane-x\" title=\"Close\">" + OS.ico("x") + "</button></div>" + "<div class=\"am-pane-tools\"><button type=\"button\" class=\"am-pane-play\">" + OS.ico("play") + " Play All</button><button type=\"button\" data-mv=\"-1\" title=\"Move Earlier\">" + OS.ico("arrowUp") + "</button><button type=\"button\" data-mv=\"1\" title=\"Move Later\">" + OS.ico("arrowDown") + "</button></div>" + "<div id=\"am-pane-list\"></div>"
        document.body.appendChild(pane)
        def on_click_2():
            prefs.animPane = False
            savePrefs()
            applyView()
        pane.querySelector(".am-pane-x").addEventListener("click", on_click_2)
        def on_click_3():
            SHOW.preview(activeSlideIndex, {"transition": False})
        pane.querySelector(".am-pane-play").addEventListener("click", on_click_3)
        def on_click_4(e):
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
        pane.addEventListener("click", on_click_4)
        # Each row's Start picker: On Click, With Previous (same time!) or After Previous!
        def on_change_2(e):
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
        pane.addEventListener("change", on_change_2)
    # ---------- File screen ----------
    def greet():
        h = new Date().getHours()
        return "Good morning" if h < 12 else ("Good afternoon" if h < 18 else "Good evening")
    async def newDeck():
        if slides.length > 1 or slides[0].elements.length > 2:
            if not await OS.confirm("New Presentation", "Start a new presentation? The one you have now is kept in File > Documents!", "Start New"):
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
        def map_e(e):
            return "<i style=\"left:" + e.left / 7.2 + "%;top:" + e.top / 4.05 + "%;width:" + e.width / 7.2 + "%;height:" + e.height / 4.05 + "%\"></i>"
        return "<div class=\"os-card-prev am-lay-prev\" style=\"background:" + BG_DEFAULT + "\">" + L.make().map(map_e).join("") + "</div>"
    def fn_b(b):
        b.innerHTML = "<h1>" + greet() + "!</h1>"
        b.appendChild(OS.bsCards([{"label": "Blank Presentation", "hint": "Start a fresh deck!", "preview": "<div class=\"os-card-prev\" style=\"background:" + BG_DEFAULT + "\"></div>", "run": newDeck}, {"label": "Open a .ka file", "hint": "Import an Amber deck!", "icon": "folder", "run": openKa}]))
        def reduce_n(n, s):
            return n + SHOW.entries(s).length
        b.insertAdjacentHTML("beforeend", "<h2>This presentation</h2><div class=\"am-bs-doc\"><img src=\"favicon-96.png\" alt=\"\"><div><b>" + OS.esc(slides[0].title or "Presentation") + "</b><span>" + slides.length + " slide" + ("" if slides.length == 1 else "s") + " · " + slides.reduce(reduce_n, 0) + " animations · saves automatically in this browser!</span></div></div>")
    def fn_b_2(b):
        b.innerHTML = "<h1>New</h1>"
        def map_k_4(k):
            def fn_35():
                newSlide(k)
            return {"label": "Add: " + LAYOUTS[k].label, "hint": "A new slide after this one!", "preview": layoutCardPrev(k), "run": fn_35}
        b.appendChild(OS.bsCards([{"label": "Blank Presentation", "hint": "Replaces this deck (undo with ⌘Z)!", "preview": "<div class=\"os-card-prev\" style=\"background:" + BG_DEFAULT + "\"></div>", "run": newDeck}].concat(Object.keys(LAYOUTS).map(map_k_4))))
    def fn_b_3(b):
        b.innerHTML = "<h1>Open</h1>"
        b.appendChild(OS.bsCards([{"label": "Browse…", "hint": "Open an Amber .ka deck!", "icon": "folder", "run": openKa}]))
        b.insertAdjacentHTML("beforeend", "<p class=\"os-note\">Your deck also saves automatically in this browser!</p>")
    def fn_36():
        exportKaFile()
        OS.flashSaved("Saved!")
    def fn_37():
        SHOW.start(0)
    def fn_b_4(b):
        b.innerHTML = "<h1>About Amber</h1><div class=\"am-bs-doc\"><img src=\"favicon-96.png\" alt=\"\"><div><b>Amber</b><span>Radii Office's slides app: glossy vector shapes, " + (Object.keys(TR).length - 1) + " transitions (including Morph), " + Object.keys(FX).length + " animation effects and a full-screen slide show!</span></div></div>"
    backstage = [{"id": "home", "label": "Home", "icon": "home", "render": fn_b}, {"id": "new", "label": "New", "icon": "newDoc", "render": fn_b_2}, {"id": "open", "label": "Open", "icon": "folder", "render": fn_b_3}, {"id": "save", "label": "Save a Copy", "icon": "save", "action": fn_36}, {"id": "present", "label": "Present", "icon": "play", "action": fn_37}, {"id": "about", "label": "About", "icon": "info", "render": fn_b_4}]
    def settingsExtra(b):
        b.insertAdjacentHTML("beforeend", "<h2>Slide Show</h2>")
        o = document.createElement("div")
        o.className = "os-opts"
        def opt_row_fn():
            return SHOW.prefs.fullscreen
        def opt_row_fn_v(v):
            SHOW.prefs.fullscreen = v
            SHOW.savePrefs()
        o.appendChild(OS.optRow("Full screen", "Slide shows fill the whole screen!", opt_row_fn, opt_row_fn_v))
        def opt_row_fn_2():
            return SHOW.prefs.loop
        def opt_row_fn_v_2(v):
            SHOW.prefs.loop = v
            SHOW.savePrefs()
        o.appendChild(OS.optRow("Loop continuously", "After the last slide, start again!", opt_row_fn_2, opt_row_fn_v_2))
        b.appendChild(o)
        b.insertAdjacentHTML("beforeend", "<h2>Editing</h2>")
        o2 = document.createElement("div")
        o2.className = "os-opts"
        def opt_row_fn_3():
            return snapRules.hCenter
        def opt_row_fn_v_3(v):
            toggleSnapRule("hCenter", v)
            syncSnapBoxes()
        o2.appendChild(OS.optRow("Snap to center (horizontal)", "Guides when you drag near the middle!", opt_row_fn_3, opt_row_fn_v_3))
        def opt_row_fn_4():
            return snapRules.vCenter
        def opt_row_fn_v_4(v):
            toggleSnapRule("vCenter", v)
            syncSnapBoxes()
        o2.appendChild(OS.optRow("Snap to center (vertical)", "", opt_row_fn_4, opt_row_fn_v_4))
        def opt_row_fn_5():
            return snapRules.objects != False
        def opt_row_fn_v_5(v):
            toggleSnapRule("objects", v)
            syncSnapBoxes()
        o2.appendChild(OS.optRow("Smart guides", "Line up with other objects' edges and centers!", opt_row_fn_5, opt_row_fn_v_5))
        def opt_row_fn_6():
            return snapRules.grid
        def opt_row_fn_v_6(v):
            toggleSnapRule("grid", v)
            syncSnapBoxes()
        o2.appendChild(OS.optRow("Snap to grid (20px)", "", opt_row_fn_6, opt_row_fn_v_6))
        b.appendChild(o2)
    def syncSnapBoxes():
        m = {"hCenter": "snap-h-center", "vCenter": "snap-v-center", "grid": "snap-grid", "objects": "snap-objects"}
        def each_k(k):
            b = document.getElementById(m[k])
            if b:
                b.checked = not not snapRules[k]
        Object.keys(m).forEach(each_k)
    def snapCheck(key, label):
        def fn_38():
            return snapRules[key]
        def fn_v(v):
            toggleSnapRule(key, v)
            syncSnapBoxes()
        return {"check": True, "label": label, "get": fn_38, "set": fn_v}
    def helpDeck():
        rows = [["F5 / Present", "Start the slide show"], ["→ Space Enter", "Next animation or slide"], ["← Backspace", "Previous slide"], ["B / W", "Black or white screen"], ["Esc", "End the show"], ["Double-click", "Edit text in a box"], ["Arrow keys", "Nudge the selected object (Shift = 10px)"], ["⌘Z / ⌘⇧Z", "Undo / redo"], ["⌘S", "Save a .ka copy"], ["Drag thumbnails", "Reorder slides"]]
        def map_r(r):
            return "<tr><td><b>" + OS.esc(r[0]) + "</b></td><td>" + OS.esc(r[1]) + "</td></tr>"
        OS.dialog("Help Deck", "<p class=\"os-dlg-text\">Select an object, then use <b>Animations</b> to make it fly, fade or bounce! Use <b>Transitions</b> to animate between slides, and <b>Duplicate Slide + Morph</b> to make objects glide!</p><table class=\"am-keys\">" + rows.map(map_r).join("") + "</table>")
    # ---------- Ribbon ----------
    def fn_39():
        return not clip
    def fn_40():
        copyEl(True)
    def fn_41():
        copyEl(False)
    def fn_42():
        if PLUS().formatPainter:
            PLUS().formatPainter()
    def fn_43():
        return PLUS().painting() if PLUS().painting else False
    def fn_44():
        newSlide("content")
    def fn_45():
        def map_k_5(k):
            def fn_46():
                newSlide(k)
            return {"label": LAYOUTS[k].label, "icon": "slide", "run": fn_46}
        return Object.keys(LAYOUTS).map(map_k_5).concat([{"sep": True}, {"label": "Duplicate Slide", "icon": "duplicate", "run": duplicateSlide}])
    def fn_47():
        return not not slide().hidden
    def fn_48():
        e = activeEl()
        return e.fontFamily or "" if e else ""
    def fn_v_2(v):
        setProp("fontFamily", v)()
    def map_s_2(s):
        return [s + "px", String(s)]
    def fn_49():
        e = activeEl()
        return e.fontSize or "18px" if e else "18px"
    def fn_v_3(v):
        if not activeEl():
            OS.toast("Select a text box first!")
            return
        changeActiveFontSize(v)
    def fn_50():
        bumpSize(1)
    def fn_51():
        bumpSize(-1)
    def fn_52():
        return hasTag("b")
    def fn_53():
        return hasTag("i")
    def fn_54():
        return hasTag("u")
    def fn_55():
        return hasTag("s")
    def fn_56():
        e = activeEl()
        return e.color if e else lastText
    def fn_57():
        def need_el_fn_6():
            changeActiveTextColor(lastText)
        needEl(need_el_fn_6)()
    def fn_58():
        e = activeEl()
        return not not e and e.textAlign == "left"
    def fn_59():
        e = activeEl()
        return not not e and e.textAlign == "center"
    def fn_60():
        e = activeEl()
        return not not e and e.textAlign == "right"
    def fn_61():
        e = activeEl()
        return not not e and e.textAlign == "justify"
    def need_el_fn_el_6(el):
        saveState()
        lines = String(el.content or "").split(regex(r"<br\s*\/?>", "i"))
        def all_l(l):
            return regex(r"^\s*•", "").test(l)
        has = lines.every(all_l)
        def map_l(l):
            return l.replace(regex(r"^\s*•\s?", ""), "") if has else "• " + l
        el.content = lines.map(map_l).join("<br>")
        refresh()
    def fn_62():
        return PLUS().lineSpacingMenu() if PLUS().lineSpacingMenu else []
    def fn_63():
        e = activeEl()
        return e.fillColor if e and e.type == "shape" else lastFill
    def fn_64():
        applyFill(lastFill)
    def fn_65():
        addTextBox()
        OS.sync()
    def need_el_fn_7():
        deleteActiveElement()
        OS.sync()
    def fn_66():
        return MORE().rotateMenu() if MORE().rotateMenu else []
    def fn_67():
        return MORE().transparencyMenu() if MORE().transparencyMenu else []
    def fn_68():
        return MORE().shadowMenu() if MORE().shadowMenu else []
    def fn_69():
        return MORE().alignMenu() if MORE().alignMenu else []
    def fn_70():
        if MORE().sizeDialog:
            MORE().sizeDialog()
    def fn_71():
        if MORE().findDialog:
            MORE().findDialog()
    def fn_72():
        newSlide("content")
    def fn_73():
        def map_k_6(k):
            def fn_74():
                newSlide(k)
            return {"label": LAYOUTS[k].label, "icon": "slide", "run": fn_74}
        return Object.keys(LAYOUTS).map(map_k_6)
    def fn_75():
        if window.amberInsertTable:
            window.amberInsertTable()
    def fn_76():
        if PLUS().chartDialog:
            PLUS().chartDialog()
    def fn_77():
        if PLUS().editChart:
            PLUS().editChart()
    def fn_78():
        if MORE().iconDialog:
            MORE().iconDialog()
    def fn_79():
        if MORE().diagramDialog:
            MORE().diagramDialog()
    def fn_80():
        if MORE().editIcon:
            MORE().editIcon()
    def fn_81():
        if MORE().agendaSlide:
            MORE().agendaSlide()
    def fn_82():
        if MORE().statsDialog:
            MORE().statsDialog()
    def fn_83():
        if PLUS().footerDialog:
            PLUS().footerDialog()
    def fn_84():
        window.openOnlinePictures()
    def fn_85():
        addShape("chip")
        OS.sync()
    def fn_86():
        addTextBox()
        OS.sync()
    def fn_87():
        insertText(new Date().toLocaleDateString(undefined, {"year": "numeric", "month": "long", "day": "numeric"}))
    def fn_88():
        insertText(String(activeSlideIndex + 1), {"left": 640, "top": 360, "width": 60, "height": 32, "textAlign": "right"})
    def fn_89():
        insertText("BIG TITLE", {"fontSize": "48px", "width": 420, "height": 64, "left": 150, "top": 150, "textAlign": "center"})
    def fn_90():
        if window.AmberAnnotate:
            window.AmberAnnotate.start()
    def fn_91():
        return window.AmberAnnotate.isOn() if window.AmberAnnotate else False
    def fn_92():
        if window.AmberAnnotate:
            window.AmberAnnotate.clearSlide()
    def fn_93():
        if window.AmberAnnotate:
            window.AmberAnnotate.clearAll()
    def fn_94():
        if KDA():
            KDA().reformat("slide")
    def fn_95():
        if KDA():
            KDA().reformat("all")
    def fn_96():
        if KDA():
            KDA().reformat("box")
    def fn_97():
        if KDA():
            KDA().onBlur(not KDA().onBlur())
            OS.sync()
    def fn_98():
        return KDA().onBlur() if KDA() else False
    def fn_99():
        if KDA():
            KDA().unformat("slide")
    def fn_100():
        if KDA():
            KDA().unformat("all")
    def fn_101():
        if KDA():
            KDA().unformat("box")
    def fn_102():
        if KDA():
            KDA().textBox()
    def fn_b_5(b):
        return KDA().stylesMenu(b) if KDA() else []
    def fn_103():
        if KDA():
            KDA().guide()
    def fn_104():
        sig = marketThemes().length + ""
        if sig != themeSig:
            themeSig = sig
            return True
        return False
    def fn_105():
        if not curTr():
            OS.toast("Pick a transition first!")
            return
        SHOW.preview(activeSlideIndex, {"animations": False})
    def fn_106():
        t = curTr()
        return not t or not TR[t.type].dirs
    def fn_107():
        t = curTr()
        return t.duration if t else 0.8
    def fn_v_4(v):
        t = curTr()
        if not t:
            OS.toast("Pick a transition first!")
            return
        saveState()
        t.duration = v
        refresh()
    def fn_108():
        t = curTr()
        return not not (t and t.advanceAfter != None)
    def fn_v_5(v):
        t = curTr()
        if not t:
            OS.toast("Pick a transition first (Fade works great)!")
            OS.sync()
            return
        saveState()
        t.advanceAfter = 5 if v else None
        refresh()
    def fn_109():
        t = curTr()
        return t.advanceAfter if t and t.advanceAfter != None else 5
    def fn_v_6(v):
        t = curTr()
        if not t:
            return
        saveState()
        t.advanceAfter = v
        refresh()
    def fn_110():
        if not animated().length:
            OS.toast("Animate an object first!")
            return
        SHOW.preview(activeSlideIndex, {"transition": False})
    def fn_111():
        a = curAnim()
        return not a or not FX[a.effect].dirs
    def fn_112():
        prefs.animPane = not prefs.animPane
        savePrefs()
        applyView()
    def fn_113():
        return prefs.animPane
    def fn_114():
        a = curAnim()
        return a.start if a else "click"
    def fn_v_7(v):
        animProp("start", v)
    def fn_115():
        moveAnim(-1)
    def fn_116():
        a = curAnim()
        return a.duration if a else None
    def fn_v_8(v):
        animProp("duration", v)
    def fn_117():
        moveAnim(1)
    def fn_118():
        a = curAnim()
        return a.delay if a else None
    def fn_v_9(v):
        animProp("delay", v)
    def fn_119():
        setAnim("none")
    def fn_120():
        SHOW.start(0)
    def fn_121():
        SHOW.start(activeSlideIndex)
    def fn_122():
        if PLUS().presenterView:
            PLUS().presenterView()
    def fn_123():
        return not not slide().hidden
    def fn_124():
        return SHOW.prefs.loop
    def fn_v_10(v):
        SHOW.prefs.loop = v
        SHOW.savePrefs()
    def fn_125():
        return SHOW.prefs.fullscreen
    def fn_v_11(v):
        SHOW.prefs.fullscreen = v
        SHOW.savePrefs()
    def fn_126():
        setSorter(False)
    def fn_127():
        return not prefs.sorter
    def fn_128():
        setSorter(True)
    def fn_129():
        return prefs.sorter
    def fn_130():
        prefs.notes = not prefs.notes
        savePrefs()
        applyView()
    def fn_131():
        return prefs.notes
    def fn_132():
        def map_z(z):
            def fn_133():
                prefs.zoom = z / 100
                savePrefs()
                fitCanvas()
                OS.sync()
            return {"label": z + "%", "checked": Math.round(prefs.zoom * 100) == z, "run": fn_133}
        return [50, 75, 100, 125, 150].map(map_z)
    def fn_134():
        prefs.zoom = 1
        savePrefs()
        fitCanvas()
        OS.sync()
    def fn_135():
        def fn_136():
            OS.setLayout("office")
        def fn_137():
            OS.setLayout("classic")
        return [{"label": "PowerPoint", "icon": "layout", "checked": True, "run": fn_136}, {"label": "Amber Classic", "icon": "sparkle", "run": fn_137}]
    tabs = [{"id": "home", "label": "Home", "groups": [{"label": "Clipboard", "items": [{"big": True, "icon": "paste", "label": "Paste", "title": "Paste the copied object", "run": pasteEl, "disabled": fn_39}, {"stack": [{"sm": True, "icon": "cut", "label": "Cut", "run": fn_40}, {"sm": True, "icon": "copy", "label": "Copy", "run": fn_41}, {"sm": True, "icon": "duplicate", "label": "Duplicate", "run": duplicateEl}, {"sm": True, "icon": "brush", "label": "Format Painter", "title": "Copy how the selected object looks, then click another to paint it!", "run": fn_42, "checked": fn_43}]}]}, {"label": "Slides", "items": [{"big": True, "icon": "newSlide", "label": "New\nSlide", "run": fn_44, "menu": fn_45}, {"stack": [{"sm": True, "icon": "duplicate", "label": "Duplicate", "run": duplicateSlide}, {"sm": True, "icon": "trash", "label": "Delete", "run": deleteSlide}, {"sm": True, "icon": "eye", "label": "Hide Slide", "run": toggleHidden, "checked": fn_47}]}]}, {"label": "Font", "items": [{"rows": [[{"select": True, "title": "Font", "width": 128, "options": FONTS, "get": fn_48, "set": fn_v_2, "sel": False}, {"select": True, "title": "Font Size", "width": 62, "options": SIZES.map(map_s_2), "get": fn_49, "set": fn_v_3, "sel": False}, {"icon": "growFont", "title": "Increase Font Size", "run": fn_50}, {"icon": "shrinkFont", "title": "Decrease Font Size", "run": fn_51}], [{"glyph": "B", "glyphCls": "b", "title": "Bold", "run": textStyle("bold", "b"), "checked": fn_52}, {"glyph": "I", "glyphCls": "it", "title": "Italic", "run": textStyle("italic", "i"), "checked": fn_53}, {"glyph": "U", "glyphCls": "u", "title": "Underline", "run": textStyle("underline", "u"), "checked": fn_54}, {"glyph": "ab", "glyphCls": "s", "title": "Strikethrough", "run": textStyle("strikeThrough", "s"), "checked": fn_55}, {"icon": "clearFormat", "title": "Clear Formatting", "run": clearText}, {"sep": True}, {"icon": "fontColor", "title": "Font Color", "bar": fn_56, "run": fn_57, "menu": textColorMenu}]]}]}, {"label": "Paragraph", "items": [{"rows": [[{"icon": "aLeft", "title": "Align Left", "run": setProp("textAlign", "left"), "checked": fn_58}, {"icon": "aCenter", "title": "Center", "run": setProp("textAlign", "center"), "checked": fn_59}, {"icon": "aRight", "title": "Align Right", "run": setProp("textAlign", "right"), "checked": fn_60}, {"icon": "aJustify", "title": "Justify", "run": setProp("textAlign", "justify"), "checked": fn_61}], [{"icon": "bullets", "title": "Bullets (adds • to each line)", "run": needEl(need_el_fn_el_6)}]]}]}, {"label": "Spacing", "items": [{"big": True, "icon": "aJustify", "label": "Line\nSpacing", "menu": fn_62}]}, {"label": "Drawing", "items": [{"big": True, "icon": "shapes", "label": "Shapes", "menu": shapesMenu}, {"big": True, "icon": "bringFront", "label": "Arrange", "menu": arrangeMenu}, {"stack": [{"sm": True, "icon": "palette", "label": "Shape Fill", "bar": fn_63, "run": fn_64, "menu": fillMenu}, {"sm": True, "icon": "textbox", "label": "Text Box", "run": fn_65}, {"sm": True, "icon": "trash", "label": "Delete Object", "run": needEl(need_el_fn_7)}]}]}, {"label": "Object Effects", "items": [{"big": True, "icon": "redo", "label": "Rotate\n& Flip", "title": "Turn the selected object by any angle, or flip it!", "menu": fn_66}, {"stack": [{"sm": True, "icon": "eye", "label": "Transparency", "title": "Fade the selected object!", "menu": fn_67}, {"sm": True, "icon": "shapes", "label": "Shadow", "title": "Soft, hard, lifted and glowing shadows!", "menu": fn_68}, {"sm": True, "icon": "aCenter", "label": "Align to Slide", "title": "Left, center, right, top, middle, bottom!", "menu": fn_69}]}, {"stack": [{"sm": True, "icon": "size", "label": "Size & Position", "title": "Type the exact place, size and angle!", "run": fn_70}, {"sm": True, "icon": "search", "label": "Find & Replace", "title": "Find words on every slide, and swap them! (Ctrl/Cmd+F)", "run": fn_71}]}]}]}, {"id": "insert", "label": "Insert", "groups": [{"label": "Slides", "items": [{"big": True, "icon": "newSlide", "label": "New\nSlide", "run": fn_72, "menu": fn_73}]}, {"label": "Tables", "items": [{"big": True, "icon": "table", "label": "Table", "title": "Insert a table, or bring one in from Imbuer!", "run": fn_75}]}, {"label": "Charts", "items": [{"big": True, "icon": "table", "label": "Chart", "title": "Column, bar, line, area, pie or donut chart from a little table of numbers!", "run": fn_76}, {"stack": [{"sm": True, "icon": "pen", "label": "Edit Chart", "title": "Or just double-click the chart!", "run": fn_77}]}]}, {"label": "Icons & Diagrams", "items": [{"big": True, "icon": "star", "label": "Icons", "title": "Hundreds of icons from Vadivam, any color and size!", "run": fn_78}, {"big": True, "icon": "shapes", "label": "Diagram", "title": "Process, list, cycle, pyramid, timeline or hub from a list of words!", "run": fn_79}, {"stack": [{"sm": True, "icon": "pen", "label": "Edit Icon", "title": "Or just double-click the icon!", "run": fn_80}, {"sm": True, "icon": "numbers", "label": "Agenda Slide", "title": "A contents slide made from your slide titles!", "run": fn_81}, {"sm": True, "icon": "lines", "label": "Deck Stats", "title": "Slides, words and how long it takes to present!", "run": fn_82}]}]}, {"label": "Header & Footer", "items": [{"big": True, "icon": "numbers", "label": "Footer &\nNumbers", "title": "Footer text, slide numbers and the date on every slide!", "run": fn_83}]}, {"label": "Illustrations", "items": [{"big": True, "icon": "search", "label": "OpenDB\nImages", "title": "Pick a free CC0 picture from OpenDB!", "run": fn_84}, {"big": True, "icon": "shapes", "label": "Shapes", "menu": shapesMenu}, {"big": True, "icon": "bubble", "label": "Aero\nChip", "run": fn_85}]}, {"label": "Text", "items": [{"big": True, "icon": "textbox", "label": "Text\nBox", "run": fn_86}, {"stack": [{"sm": True, "icon": "calendar", "label": "Date & Time", "run": fn_87}, {"sm": True, "icon": "numbers", "label": "Slide Number", "run": fn_88}, {"sm": True, "icon": "star", "label": "Big Title", "run": fn_89}]}]}, {"label": "Annotate", "items": [{"big": True, "icon": "annotate", "label": "Annotate\n(Draw)", "title": "Draw right on the slide with Gel Ink, Felt Pen, Highlighter, Neon, Crayon and the Theme Packs!", "run": fn_90, "checked": fn_91}, {"stack": [{"sm": True, "icon": "x", "label": "Clear Slide Drawing", "run": fn_92}, {"sm": True, "icon": "trash", "label": "Clear All Drawings", "run": fn_93}]}]}]}, {"id": "keydown", "label": "Keydown", "groups": [{"label": "Format", "items": [{"big": True, "icon": "sparkle", "label": "Re-format\nSlide", "title": "Format every Keydown tag on this slide, and check them!", "run": fn_94}, {"stack": [{"sm": True, "icon": "pages", "label": "Re-format All Slides", "run": fn_95}, {"sm": True, "icon": "textbox", "label": "Re-format Text Box", "run": fn_96}, {"sm": True, "icon": "check", "label": "Format When I Click Away", "title": "Keydown in a text box formats when you press Enter, and (with this on) when you click away from it!", "run": fn_97, "checked": fn_98}]}]}, {"label": "Un-format", "items": [{"big": True, "icon": "code", "label": "Un-format\nSlide", "title": "Show every Keydown tag on this slide as plain text, so mistakes are easy to fix!", "run": fn_99}, {"stack": [{"sm": True, "icon": "pages", "label": "Un-format All Slides", "run": fn_100}, {"sm": True, "icon": "textbox", "label": "Un-format Text Box", "run": fn_101}]}]}, {"label": "Write", "items": [{"big": True, "icon": "textbox", "label": "Keydown\nText Box", "title": "Write Keydown and see it live, then put it on the slide (or edit the selected box as Keydown)!", "run": fn_102}, {"big": True, "icon": "palette", "label": "Keydown\nStyles", "title": "Every Keydown style, by category: select words in a text box, then pick one!", "menu": fn_b_5}]}, {"label": "Help", "items": [{"big": True, "icon": "help", "label": "Keydown\nGuide", "title": "Every Keydown tag, with a preview!", "run": fn_103}]}]}, {"id": "design", "label": "Design", "groups": [{"label": "Themes", "items": [{"gallery": True, "cls": "am-theme-gal", "items": themeGalleryItems, "refresh": fn_104}]}, {"label": "Customize", "items": [{"big": True, "icon": "background", "label": "Format\nBackground", "run": formatBackground}, {"big": True, "icon": "duplicate", "label": "Apply to\nAll Slides", "run": applyBgToAll}]}]}, {"id": "transitions", "label": "Transitions", "groups": [{"label": "Preview", "items": [{"big": True, "icon": "play", "label": "Preview", "title": "Play this slide's transition", "run": fn_105}]}, {"label": "Transition to This Slide", "items": [{"gallery": True, "cls": "am-tr-gal", "items": trGallery}, {"big": True, "icon": "transition", "label": "Effect\nOptions", "menu": trDirMenu, "disabled": fn_106}]}, {"label": "Timing", "items": [{"rows": [[{"number": True, "label": "Duration", "unit": "s", "width": 56, "min": 0.1, "max": 10, "step": 0.1, "get": fn_107, "set": fn_v_4, "sel": False}], [{"check": True, "label": "After", "get": fn_108, "set": fn_v_5}, {"number": True, "unit": "s", "width": 52, "min": 0, "max": 600, "step": 0.5, "title": "Advance to the next slide after this many seconds", "get": fn_109, "set": fn_v_6, "sel": False}], [{"sm": True, "icon": "duplicate", "label": "Apply To All", "run": applyTrToAll}]]}]}]}, {"id": "animations", "label": "Animations", "groups": [{"label": "Preview", "items": [{"big": True, "icon": "play", "label": "Preview", "title": "Play this slide's animations", "run": fn_110}]}, {"label": "Animation", "items": [{"gallery": True, "cls": "am-an-gal", "items": animGallery}, {"big": True, "icon": "transition", "label": "Effect\nOptions", "menu": animDirMenu, "disabled": fn_111}]}, {"label": "Advanced Animation", "items": [{"big": True, "icon": "plus", "label": "Add\nAnimation", "title": "Give the selected object ANOTHER animation (Float In, then Teeter, then Fade Out...)!", "menu": addAnimMenu, "menuCls": "am-add-menu"}, {"big": True, "icon": "animPane", "label": "Animation\nPane", "run": fn_112, "checked": fn_113}]}, {"label": "Timing", "items": [{"rows": [[{"select": True, "title": "Start", "width": 128, "options": [["click", "On Click"], ["with", "With Previous"], ["after", "After Previous"]], "get": fn_114, "set": fn_v_7, "sel": False, "disabled": noAnim}, {"sm": True, "icon": "arrowUp", "label": "Earlier", "run": fn_115}], [{"number": True, "label": "Duration", "unit": "s", "width": 52, "min": 0.05, "max": 20, "step": 0.05, "get": fn_116, "set": fn_v_8, "sel": False, "disabled": noAnim}, {"sm": True, "icon": "arrowDown", "label": "Later", "run": fn_117}], [{"number": True, "label": "Delay", "unit": "s", "width": 52, "min": 0, "max": 60, "step": 0.25, "get": fn_118, "set": fn_v_9, "sel": False, "disabled": noAnim}, {"sm": True, "icon": "x", "label": "Remove", "run": fn_119}]]}]}]}, {"id": "show", "label": "Slide Show", "groups": [{"label": "Start Slide Show", "items": [{"big": True, "icon": "play", "label": "From\nBeginning", "kbd": "F5", "run": fn_120}, {"big": True, "icon": "playFrom", "label": "From Current\nSlide", "run": fn_121}, {"big": True, "icon": "notes", "label": "Presenter\nView", "title": "A second window with your notes, the next slide and a timer! During the show use L laser, D pen, H highlighter, E erase!", "run": fn_122}]}, {"label": "Set Up", "items": [{"big": True, "icon": "eye", "label": "Hide\nSlide", "run": toggleHidden, "checked": fn_123}, {"stack": [{"check": True, "label": "Loop Continuously", "get": fn_124, "set": fn_v_10}, {"check": True, "label": "Full Screen", "get": fn_125, "set": fn_v_11}]}]}]}, {"id": "view", "label": "View", "groups": [{"label": "Presentation Views", "items": [{"big": True, "icon": "slide", "label": "Normal", "run": fn_126, "checked": fn_127}, {"big": True, "icon": "sorter", "label": "Slide\nSorter", "run": fn_128, "checked": fn_129}, {"big": True, "icon": "notes", "label": "Notes", "run": fn_130, "checked": fn_131}]}, {"label": "Show", "items": [{"stack": [snapCheck("hCenter", "Center Guides ↔"), snapCheck("vCenter", "Center Guides ↕"), snapCheck("objects", "Smart Guides")]}, {"stack": [snapCheck("grid", "Snap to Grid")]}]}, {"label": "Zoom", "items": [{"big": True, "icon": "zoom", "label": "Zoom", "menu": fn_132}, {"big": True, "icon": "fullscreen", "label": "Fit to\nWindow", "run": fn_134}]}, {"label": "Layout", "items": [{"big": True, "icon": "layout", "label": "Layout", "menu": fn_135}]}]}, {"id": "help", "label": "Help", "groups": [{"label": "Help", "items": [{"big": True, "icon": "help", "label": "Help\nDeck", "run": helpDeck}]}]}]
    # ---------- Boot ----------
    buildExtras()
    def fn_138():
        return editingSpan()
    def fn_139():
        return slides[0].title or "Presentation" if slides[0] else "Presentation"
    def fn_name(name):
        saveState()
        slides[0].title = name
        inp = document.getElementById("slide-title-input")
        if inp and activeSlideIndex == 0:
            inp.value = name
        renderThumbnails()
    def fn_140():
        exportKaFile()
        OS.flashSaved("Saved!")
    def fn_141():
        undo()
        OS.sync()
    def fn_142():
        redo()
        OS.sync()
    def fn_143():
        SHOW.start(0)
    def fn_144():
        s = slide()
        n = SHOW.entries(s).length
        return ["Slide <b>" + (activeSlideIndex + 1) + "</b> of <b>" + slides.length + "</b>", "★ " + OS.esc(TR[s.transition.type].label) if s.transition else "No transition", "<b>" + n + "</b> animation" + ("" if n == 1 else "s"), "Hidden slide" if s.hidden else ""].filter(Boolean)
    def fn_145():
        prefs.notes = not prefs.notes
        savePrefs()
        applyView()
    def fn_146():
        return prefs.notes
    def fn_147():
        setSorter(False)
    def fn_148():
        return not prefs.sorter
    def fn_149():
        setSorter(True)
    def fn_150():
        return prefs.sorter
    def fn_151():
        SHOW.start(activeSlideIndex)
    def fn_152():
        return prefs.zoom
    def fn_z(z):
        prefs.zoom = Math.max(0.5, Math.min(1.5, z))
        savePrefs()
        fitCanvas()
    def fn_q(q):
        out = []
        def each_s_4(s, i):
            def map_e_2(e):
                return plain(e.content)
            t = (s.title or "") + " " + s.elements.map(map_e_2).join(" ")
            if t.toLowerCase().indexOf(q) != -1:
                def fn_153():
                    window.Amber.goToSlide(i)
                out.push({"label": "Go to slide " + (i + 1) + ": " + (s.title or ""), "icon": "slide", "where": "Slides", "it": {"run": fn_153}})
        slides.forEach(each_s_4)
        return out.slice(0, 5)
    def fn_154():
        applyView()
        renderThumbnails()
        renderActiveSlide()
    OS.init({"app": "Amber", "officeName": "PowerPoint", "kind": "ppt", "key": "amber", "icon": "favicon-96.png", "officeHint": "A ribbon with Transitions and Animations, a Notes pane and a Slide Sorter, like PowerPoint!", "classicHint": "The original Amber: a glass sidebar, gel tool buttons and a golden toolbar!", "nova": True, "theme": {"accent": "#d97706", "accent-d": "#b45309", "accent-l": "#fef3c7", "title": "#d97706", "gel1": "#fbbf24", "gel2": "#d97706", "gel-border": "#fde68a", "gel-glow": "rgba(217, 119, 6, 0.35)", "glow": "rgba(253, 230, 138, 0.9)", "thumb-bg": "#0f172a"}, "editor": fn_138, "keepSelection": True, "title": fn_139, "rename": fn_name, "qat": [{"icon": "save", "title": "Save a copy (.ka, ⌘S)", "run": fn_140}, {"icon": "undo", "title": "Undo (⌘Z)", "run": fn_141}, {"icon": "redo", "title": "Redo (⌘⇧Z)", "run": fn_142}, {"icon": "play", "title": "Start From Beginning (F5)", "run": fn_143}], "tabs": tabs, "backstage": backstage, "settings": settingsExtra, "status": fn_144, "views": [{"icon": "notes", "title": "Notes", "run": fn_145, "active": fn_146}, {"icon": "slide", "title": "Normal", "run": fn_147, "active": fn_148}, {"icon": "sorter", "title": "Slide Sorter", "run": fn_149, "active": fn_150}, {"icon": "play", "title": "Slide Show (from current slide)", "run": fn_151}], "zoom": {"get": fn_152, "set": fn_z, "min": 50, "max": 150}, "searchExtra": fn_q, "onLayout": fn_154})
    # Amber Classic's dead Help Deck + Settings buttons now work, with layout cards!
    foot = document.querySelectorAll("#sidebar .sidebar-action-btn")
    if foot[0]:
        foot[0].addEventListener("click", helpDeck)
    if foot[1]:
        def on_click_5():
            box = document.createElement("div")
            box.className = "am-classic-settings"
            box.innerHTML = "<h4>Layout</h4>"
            box.appendChild(OS.layoutCards())
            h = document.createElement("h4")
            h.textContent = "Slide Show"
            box.appendChild(h)
            o = document.createElement("div")
            o.className = "os-opts"
            def opt_row_fn_7():
                return SHOW.prefs.fullscreen
            def opt_row_fn_v_7(v):
                SHOW.prefs.fullscreen = v
                SHOW.savePrefs()
            o.appendChild(OS.optRow("Full screen", "Slide shows fill the whole screen!", opt_row_fn_7, opt_row_fn_v_7))
            def opt_row_fn_8():
                return SHOW.prefs.loop
            def opt_row_fn_v_8(v):
                SHOW.prefs.loop = v
                SHOW.savePrefs()
            o.appendChild(OS.optRow("Loop continuously", "After the last slide, start again!", opt_row_fn_8, opt_row_fn_v_8))
            box.appendChild(o)
            OS.dialog("Settings", box, [{"label": "Done", "primary": True, "value": True}], {"cls": "wide am-classic-dlg"})
        foot[1].addEventListener("click", on_click_5)
    # Re-badge when the Animations tab opens; refit the slide on resizes!
    def on_click_6():
        setTimeout(badges, 0)
    document.getElementById("os-tabs").addEventListener("click", on_click_6)
    window.addEventListener("resize", fitCanvas)
    if window.ResizeObserver:
        new ResizeObserver(fitCanvas).observe(document.querySelector(".canvas-stage"))
    def fn_155():
        if office():
            OS.flashSaved("Saved")
    window.Amber.onSaved = fn_155
    def on_keydown(e):
        if not office() or SHOW.isShowing():
            return
        if e.key == "F5":
            e.preventDefault()
            SHOW.start(activeSlideIndex if e.shiftKey else 0)
            return
        t = e.target
        typing = t and (t.isContentEditable or regex(r"^(INPUT|TEXTAREA|SELECT)$", "").test(t.tagName))
        mod = e.metaKey or e.ctrlKey
        if typing:
            return
        if mod and e.key.toLowerCase() == "c" and activeEl():
            e.preventDefault()
            copyEl(False)
        elif mod and e.key.toLowerCase() == "x" and activeEl():
            e.preventDefault()
            copyEl(True)
        elif mod and e.key.toLowerCase() == "v" and clip:
            e.preventDefault()
            pasteEl()
        elif mod and e.key.toLowerCase() == "d" and activeEl():
            e.preventDefault()
            duplicateEl()
        elif mod and e.key.toLowerCase() == "m":
            e.preventDefault()
            newSlide("content")
    document.addEventListener("keydown", on_keydown)
    renderThumbnails()
    renderActiveSlide()
    applyView()
fn_uhkq()
