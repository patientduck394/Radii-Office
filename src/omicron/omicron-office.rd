# radix: js
# =====================================================================
# Omicron's Sway layout! A teal ribbon (Home, Insert, Design, View, Help),
# a File screen with a ZIP export (index.html + Style.css), Bitbook note
# import (Tags + Skills included!), the Keydown style packs, and
# Omicron Classic one click away in Settings!
# Loaded after app.js and office-shell.js!
# =====================================================================
def fn_qc4m():
    use strict
    if not window.OfficeShell or typeof(elementsList) == "undefined":
        return
    OS = window.OfficeShell
    page = document.getElementById("wysiwyg-page")
    PREF_KEY = "omicron_sway_prefs"
    TITLE_KEY = "omicron_title"
    def fn():
        try:
            return JSON.parse(localStorage.getItem(PREF_KEY) or "{}") or {}
        except Exception as e:
            return {}
    prefs = Object.assign({"zoom": 1, "outlines": True, "pane": False, "spacing": False}, fn())
    def savePrefs():
        try:
            localStorage.setItem(PREF_KEY, JSON.stringify(prefs))
        except Exception as e:
            pass
    LOGO = "favicon-96.png"
    def office():
        return document.body.classList.contains("os-office")
    def docTitle():
        try:
            return localStorage.getItem(TITLE_KEY) or "My Omicron Page"
        except Exception as e:
            return "My Omicron Page"
    # ---------- Style.css (Keydown + style packs + Skills + Tags) ----------
    styleCss = None
    def loadStyleCss():
        if styleCss:
            return Promise.resolve(styleCss)
        def then_r(r):
            if not r.ok:
                raise Error("HTTP " + r.status)
            return r.text()
        def then_t(t):
            styleCss = t
            return t
        return fetch("export-style.css").then(then_r).then(then_t)
    # The editor shows every library style too (minus the exported page frame)!
    def then_css(css):
        at = css.indexOf("/* ---------- 1.")
        st = document.createElement("style")
        st.id = "om-content-css"
        st.textContent = css if at == -1 else css.substring(at)
        document.head.appendChild(st)
    def on_error():
        pass
    loadStyleCss().then(then_css).catch(on_error)
    # Style packs: every pack's trigger works while you type!
    MKT = []
    def then_r_2(r):
        return r.json()
    def then_packs(packs):
        MKT = packs if Array.isArray(packs) else []
        defs = []
        def each_p(p):
            def each_s(s):
                if s.trigger and s.trigger.open and s.className:
                    defs.push({"open": s.trigger.open, "close": s.trigger.close or s.trigger.open, "className": s.className})
            (p.styles or []).forEach(each_s)
        MKT.forEach(each_p)
        # Longer triggers first, so "~NEO~" never gets eaten by a shorter "~NE~"!
        def compare_a(a, b):
            return b.open.length - a.open.length
        defs.sort(compare_a)
        window.OMICRON_EXTRA_DEFS = defs
        OS.rebuild()
    def on_error_2():
        pass
    fetch("keydown-packs.json").then(then_r_2).then(then_packs).catch(on_error_2)
    US = []
    def then_r_3(r):
        return r.json()
    def then_f(f):
        US = f if Array.isArray(f) else []
    def on_error_3():
        pass
    fetch("unique-styles.json").then(then_r_3).then(then_f).catch(on_error_3)
    # ---------- Blocks ----------
    curId = None
    def on_focusin(e):
        const b = e.target.closest and e.target.closest(".wysiwyg-block")
        if b:
            curId = +b.dataset.id
            markCurrent()
    page.addEventListener("focusin", on_focusin)
    def on_mousedown(e):
        const b = e.target.closest and e.target.closest(".wysiwyg-block")
        if b:
            curId = +b.dataset.id
            markCurrent()
    page.addEventListener("mousedown", on_mousedown)
    def markCurrent():
        def each_b(b):
            b.classList.toggle("om-cur", +b.dataset.id == curId)
        page.querySelectorAll(".wysiwyg-block").forEach(each_b)
        OS.sync()
    def curIndex():
        def find_index_x(x):
            return x.id == curId
        return elementsList.findIndex(find_index_x)
    def blockEl(id):
        return page.querySelector(".wysiwyg-block[data-id=\"" + id + "\"]")
    def focusBlock(id, atEnd):
        const b = blockEl(id)
        if not b:
            return
        curId = id
        markCurrent()
        b.scrollIntoView({"block": "nearest", "behavior": "smooth"})
        ed = b.querySelector("[contenteditable=\"true\"]")
        if not ed:
            return
        ed.focus()
        if atEnd != False:
            r = document.createRange()
            r.selectNodeContents(ed)
            r.collapse(False)
            s = window.getSelection()
            s.removeAllRanges()
            s.addRange(r)
    # Sway-style: new cards land right after the one you're on!
    def addBlock(type, variant, content):
        spawnElement(type, variant)
        item = elementsList[elementsList.length - 1]
        if content != None:
            item.content = content
        # In a flexed page a new line or block gets a row of its own, never squeezed into the one above!
        if pageFlex.dir == "row" or pageFlex.dir == "row-reverse":
            item.style = Object.assign({"width": "100%"}, item.style or {})
            if pageFlex.wrap == "nowrap":
                pageFlex.wrap = "wrap"
        at = curIndex()
        if at != -1 and at < elementsList.length - 2:
            elementsList.pop()
            elementsList.splice(at + 1, 0, item)
        renderDocument()
        focusBlock(item.id)
        return item
    def moveBlock(d):
        i = curIndex()
        j = i + d
        if i == -1:
            OS.toast("Click a card first!")
            return
        if j < 0 or j >= elementsList.length:
            return
        t = elementsList[i]
        elementsList[i] = elementsList[j]
        elementsList[j] = t
        renderDocument()
        focusBlock(curId, False)
    def duplicateBlock():
        i = curIndex()
        if i == -1:
            OS.toast("Click a card first!")
            return
        copy = JSON.parse(JSON.stringify(elementsList[i]))
        copy.id = newBlockId()
        del copy.comments
        elementsList.splice(i + 1, 0, copy)
        renderDocument()
        focusBlock(copy.id)
    def deleteBlock():
        if curIndex() == -1:
            OS.toast("Click a card first!")
            return
        i = curIndex()
        deleteElement(curId)
        next = elementsList[Math.min(i, elementsList.length - 1)]
        curId = next.id if next else None
        markCurrent()
    def curType():
        i = curIndex()
        return "" if i == -1 else elementsList[i].type + ":" + elementsList[i].variant
    def setVariant(type, variant):
        i = curIndex()
        if i == -1 or elementsList[i].type != type:
            addBlock(type, variant)
            return
        elementsList[i].variant = variant
        renderDocument()
        focusBlock(curId, False)
    # ---------- Caret + wrapping ----------
    def editableAt(node):
        e = node and (node if node.nodeType == 1 else node.parentElement)
        h = e and e.closest("[contenteditable=\"true\"]")
        return h if h and page.contains(h) else None
    # A caret inside a card, or a fresh Rich Text card to type into!
    def caretHost():
        OS.restoreSelection()
        s = window.getSelection()
        h = editableAt(s.anchorNode) if s.rangeCount else None
        if h:
            return h
        item = addBlock("rich", "", "")
        const b = blockEl(item.id)
        return b.querySelector("[contenteditable=\"true\"]") if b else None
    def changed(host):
        if host:
            host.dispatchEvent(Event("input", {"bubbles": True}))
    def insertNode(node, space):
        host = caretHost()
        if not host:
            return
        s = window.getSelection()
        r = s.getRangeAt(0)
        r.deleteContents()
        r.insertNode(node)
        after = node
        if space != False:
            after = document.createTextNode(" ")
            node.parentNode.insertBefore(after, node.nextSibling)
        c = document.createRange()
        c.setStartAfter(after)
        c.collapse(True)
        s.removeAllRanges()
        s.addRange(c)
        changed(host)
    # Wrap the selection in a styled span (a bare caret gets a "Text" chip, pre-selected)!
    def wrap(cls, style, attrs):
        host = caretHost()
        if not host:
            return
        s = window.getSelection()
        r = s.getRangeAt(0)
        span = document.createElement(attrs and attrs.__tag or "span")
        span.className = cls
        if style:
            span.setAttribute("style", style)
        def each_k(k):
            if k != "__tag":
                span.setAttribute(k, attrs[k])
        Object.keys(attrs or {}).forEach(each_k)
        if r.collapsed:
            span.textContent = "Text"
            r.insertNode(span)
            const t = document.createRange()
            t.selectNodeContents(span)
            s.removeAllRanges()
            s.addRange(t)
        else:
            span.appendChild(r.extractContents())
            r.insertNode(span)
            const t = document.createRange()
            t.setStartAfter(span)
            t.collapse(True)
            s.removeAllRanges()
            s.addRange(t)
        if span.getAttribute("data-text") == "":
            span.setAttribute("data-text", span.textContent)
        changed(host)
        try:
            playAeroClickSound(850, 0.08)
        except Exception as e:
            pass
    def exec(cmd, val):
        host = caretHost()
        try:
            document.execCommand(cmd, False, val)
        except Exception as e:
            pass
        changed(host)
    def inTag(sel):
        s = window.getSelection()
        n = s.anchorNode if s.rangeCount else None
        e = n and (n if n.nodeType == 1 else n.parentElement)
        return not not (e and page.contains(e) and e.closest(sel))
    # Keydown block macros (::aqua, ::console…) go through Omicron's own parser!
    def blockMacro(m):
        host = caretHost()
        if not host:
            return
        s = window.getSelection()
        r = s.getRangeAt(0)
        t = document.createTextNode(m)
        r.insertNode(t)
        c = document.createRange()
        c.setStart(t, m.length)
        c.collapse(True)
        s.removeAllRanges()
        s.addRange(c)
        host.dispatchEvent(KeyboardEvent("keydown", {"key": " ", "bubbles": True, "cancelable": True}))
        if t.parentNode and not t.nodeValue:
            t.remove()
    # ---------- Keydown style lists ----------
    def map_o(o):
        return {"cls": "gel-orb gel-" + o[0], "label": o[1] + " Gel Orb"}
    ORBS = [["y", "Yellow"], ["r", "Red"], ["g", "Green"], ["c", "Cyan"], ["b", "Blue"], ["v", "Violet"], ["p", "Pink"], ["o", "Orange"], ["mg", "Magenta"], ["lm", "Lime"], ["aq", "Aqua"], ["sl", "Slate"]].map(map_o)
    def map_o_2(o):
        return {"cls": "gel-beacon-chip gel-beacon-" + o[0], "label": o[1] + " Gel Beacon"}
    BEACONS = [["y", "Yellow"], ["r", "Red"], ["g", "Green"], ["c", "Cyan"], ["b", "Blue"], ["v", "Violet"], ["p", "Pink"], ["o", "Orange"], ["mg", "Magenta"], ["lm", "Lime"], ["aq", "Aqua"], ["sl", "Slate"]].map(map_o_2)
    def map_f(f):
        def map_c(c):
            return {"cls": f[0] + "-chip " + f[0] + "-" + c, "label": c.charAt(0).toUpperCase() + c.slice(1) + " " + f[1]}
        return ["red", "orange", "gold", "yellow", "lime", "green", "turquoise", "teal", "cyan", "blue", "purple", "pink", "white", "fog", "slate", "black"].map(map_c)
    def reduce_a(a, b):
        return a.concat(b)
    BUBBLE_COUSINS = [].concat([["gel-ticket", "Ticket"], ["gel-arrow", "Arrow"], ["gel-dogear", "Dogear"], ["gel-keycap", "Keycap"]].map(map_f).reduce(reduce_a, []))
    def map_c_2(c):
        return {"cls": "gel-bubble-chip gel-chip-" + c, "label": c.charAt(0).toUpperCase() + c.slice(1) + " Bubble"}
    BUBBLES = ["cyan", "orange", "green", "red", "purple", "pink", "yellow", "blue", "lime", "teal", "gold", "slate", "white", "black", "fog", "turquoise"].map(map_c_2)
    def map_o_3(o):
        return {"cls": "aero-tag-chip tag-chip-" + o[0], "label": o[1] + " Tag Chip"}
    TAGCHIPS = [["a", "Aqua"], ["g", "Green"], ["o", "Orange"], ["r", "Red"], ["pr", "Purple"], ["pk", "Pink"], ["y", "Yellow"], ["sl", "Slate"]].map(map_o_3)
    def map_c_3(c):
        return {"cls": "gel-chip-pastel pastel-" + c, "label": "Pastel " + c}
    def map_c_4(c):
        return {"cls": "gel-chip-pill-variant pill-" + c, "label": "Pill " + c}
    def map_c_5(c):
        return {"cls": "aero-glass-badge-chip badge-frame-" + c, "label": "Glass Badge " + c}
    def map_c_6(c):
        return {"cls": "gel-chip-droplet-ribbon droplet-ribbon-" + c, "label": "Droplet Ribbon " + c}
    PASTELS = ["yellow", "blue", "green", "pink", "purple", "orange"].map(map_c_3).concat(["sky", "emerald", "orange", "amethyst"].map(map_c_4)).concat(["sky", "emerald", "orange", "crimson", "amethyst", "rose", "gold"].map(map_c_5)).concat(["tangerine", "citrus", "emerald", "sapphire", "amethyst", "fuchsia", "crimson", "slate"].map(map_c_6))
    def map_e(e):
        return {"cls": e[0], "label": e[1]}
    EFFECTS = [["spark-text", "Spark Text"], ["gel-green-flash", "Green Flash"], ["liquid-underline", "Liquid Underline"], ["glossy-border-badge", "Glossy Badge"], ["cyber-glow-spark", "Cyber Glow"], ["liquid-text-glow", "Liquid Glow"], ["embossed-glass-text", "Embossed Glass"], ["effect-shimmer-title", "Shimmer Title"], ["effect-neon-ribbon", "Neon Ribbon"], ["gel-chip-waterdrop", "Waterdrop"], ["gel-chip-solarflare", "Solar Flare"], ["gel-chip-aurorawave", "Aurora Wave"], ["effect-gel-capsule", "Gel Capsule"], ["effect-pearl-orb", "Pearl Orb"], ["effect-glow-tube", "Glow Tube"], ["effect-lens-flare", "Lens Flare"], ["effect-mercury-pearl", "Mercury Pearl"], ["effect-prism-refract", "Prism"], ["effect-plasma-gel", "Plasma Gel"], ["effect-water-bubble", "Water Bubble"], ["dev-chip-function", "Function"], ["dev-chip-variable", "Variable"], ["dev-chip-hex", "Hex"], ["dev-chip-string", "String"], ["jr-chip-date-plate", "Date Plate"], ["jr-chip-mood", "Mood"], ["jr-chip-weather", "Weather"], ["jr-chip-wax-stamp", "Wax Stamp"]].map(map_e)
    # ---------- Highlighter: Bitbook's Annotate styles, in every color ----------
    HL_COLORS = ["red", "orange", "gold", "yellow", "lime", "green", "turquoise", "teal", "cyan", "blue", "purple", "pink", "slate"]
    HL_STYLES = [["hl", "Highlight"], ["ul", "Gel Underline"], ["st", "Gel Strikethrough"], ["bx", "Gel Box"], ["ha", "Halo"], ["cb", "Corner Brackets"], ["gf", "Spotlight"], ["ga", "Gel Accent"], ["gb", "Gel Bubble"], ["dk", "Dusk"], ["pr", "Prism"], ["cm", "Complement"], ["tk", "Ticket"], ["nn", "Neon"], ["sm", "Stamp"], ["tp", "Washi Tape"], ["ck", "Checker"], ["ht", "Halftone"], ["au", "Aurora"], ["ml", "Mild"], ["gw", "Gel Wrap"], ["bt", "Highlight Belt"], ["bk", "Gel Bucket"], ["tr", "Gel Torpedo"], ["bo", "Gel Bottle"], ["pk", "Gel Packet"], ["sl", "Gel Select"], ["cs", "Gel Capsule"], ["fr", "Frost"], ["px", "Pixel"], ["fl", "Gel Flag"], ["gm", "Gel Gem"]]
    def hlClass(c, st):
        return "an-hl an-hl-" + c + ("" if st == "hl" else " an-s-" + st)
    def unmark():
        sel = window.getSelection()
        if not sel.rangeCount:
            return
        host = caretHost()
        n = sel.anchorNode
        m = n and (n if n.nodeType == 1 else n.parentElement) and (n if n.nodeType == 1 else n.parentElement).closest("mark.an-hl")
        if not m:
            OS.toast("Put the caret inside a highlight first!")
            return
        while m.firstChild:
            m.parentNode.insertBefore(m.firstChild, m)
        m.remove()
        changed(host)
    def highlightMenu():
        out = []
        def each_st(st):
            out.push({"header": st[1]})
            def map_c_7(c):
                def run_2():
                    wrap(hlClass(c, st[0]), None, {"__tag": "mark"})
                return {"cls": "om-sw", "html": "<mark class=\"" + hlClass(c, st[0]) + "\">Aa</mark>", "title": c + " " + st[1].toLowerCase(), "run": run_2}
            out.push({"cols": 7, "cls": "om-sw-grid", "swatches": HL_COLORS.map(map_c_7)})
        HL_STYLES.forEach(each_st)
        out.push({"sep": True}, {"label": "Remove highlight", "icon": "clearFormat", "run": unmark})
        return out
    def chipMenu(title, list, cols):
        def map_s(s):
            def run_3():
                wrap(s.cls)
            return {"cls": "om-sw", "html": "<span class=\"" + s.cls + "\">Aa</span>", "title": s.label, "run": run_3}
        return [{"header": title}, {"cols": cols or 4, "cls": "om-sw-grid", "swatches": list.map(map_s)}]
    def marketMenu():
        if not MKT.length:
            return [{"header": "Style Packs"}, {"label": "Loading the style packs…", "disabled": True}]
        out = [{"header": "Style Packs (" + MKT.length + " packs)"}]
        def each_p_2(p):
            def run_4():
                marketPack(p)
            out.push({"label": p.name, "hint": (p.styles or []).length + " style" + ("" if (p.styles or []).length == 1 else "s"), "icon": "store", "run": run_4})
        MKT.forEach(each_p_2)
        return out
    def marketPack(p):
        box = document.createElement("div")
        box.className = "om-pack"
        def each_s_2(s):
            const b = document.createElement("button")
            b.type = "button"
            b.className = "om-pack-item"
            b.innerHTML = "<span class=\"" + OS.esc(s.className) + "\">" + OS.esc(s.name or "Text") + "</span><small>" + (OS.esc(s.trigger.open + "text" + (s.trigger.close or s.trigger.open)) if s.trigger else "") + "</small>"
            def on_click():
                box._pick = s
                def each_x(x):
                    x.classList.toggle("on", x == b)
                box.querySelectorAll(".om-pack-item").forEach(each_x)
            b.addEventListener("click", on_click)
            box.appendChild(b)
        (p.styles or []).forEach(each_s_2)
        def value_2(b):
            return b._pick or (p.styles or [])[0]
        def then_s(s):
            if s:
                wrap(s.className)
        OS.dialog(p.name, box, [{"label": "Cancel", "value": None}, {"label": "Apply style!", "primary": True, "value": value_2}]).then(then_s)
    # ---------- Tags (Bitbook's chips, same markup!) ----------
    SVG_STAR = "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"1em\" height=\"1em\" viewBox=\"0 0 24 24\"><path d=\"M0 0h24v24H0z\" fill=\"none\" /><path fill=\"none\" stroke=\"currentColor\" stroke-linecap=\"round\" stroke-linejoin=\"round\" stroke-width=\"2\" d=\"M7.629 8.662a1.22 1.22 0 0 0 1.136-.826a30.3 30.3 0 0 1 2.286-5.295c.409-.73 1.499-.712 1.898 0a30 30 0 0 1 2.285 5.295c.164.476.634.818 1.137.826a32 32 0 0 1 4.741.473c.861.15 1.184 1.132.572 1.73a35 35 0 0 1-3.789 3.216a1.14 1.14 0 0 0-.42 1.28a30.3 30.3 0 0 1 1.267 5.48c.111.839-.788 1.431-1.567 1.031a31.7 31.7 0 0 1-4.422-2.749a1.3 1.3 0 0 0-1.507 0a32 32 0 0 1-4.422 2.749c-.78.4-1.678-.192-1.566-1.032c.25-1.862.674-3.696 1.266-5.478a1.14 1.14 0 0 0-.42-1.281a34.5 34.5 0 0 1-3.789-3.216c-.61-.598-.287-1.58.573-1.73a33 33 0 0 1 4.74-.473\" /></svg>"
    SVG_IDEA = "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"1em\" height=\"1em\" viewBox=\"0 0 24 24\"><path d=\"M9 18h6M10 21h4\" fill=\"none\" stroke=\"currentColor\" stroke-linecap=\"round\" stroke-width=\"2\" /><path d=\"M12 3a6 6 0 0 0-3.5 10.9c.8.6 1.5 1.6 1.5 2.6h4c0-1 .7-2 1.5-2.6A6 6 0 0 0 12 3\" fill=\"none\" stroke=\"currentColor\" stroke-linecap=\"round\" stroke-linejoin=\"round\" stroke-width=\"2\" /></svg>"
    def chip(cls, html, editable):
        n = document.createElement("span")
        n.className = cls
        n.setAttribute("spellcheck", "false")
        if editable == False:
            n.setAttribute("contenteditable", "false")
        n.innerHTML = html
        return n
    def ask(title, label, value):
        OS.restoreSelection()
        def fn_2():
            s = window.getSelection()
            return s.getRangeAt(0).cloneRange() if s.rangeCount and editableAt(s.anchorNode) else None
        keep = fn_2()
        def then_v(v):
            if keep:
                s = window.getSelection()
                s.removeAllRanges()
                s.addRange(keep)
            return None if v == None or not String(v).trim() else String(v).trim()
        return OS.prompt(title, label, value or "", "Insert").then(then_v)
    def tag(kind):
        E = OS.esc
        if kind == "date":
            insertNode(chip("tag-date-chip", E(Date().toLocaleDateString())))
            return
        q = {"important": ["Important", "Important:"], "idea": ["Idea", "Idea:"], "checkbox": ["To Do", "Checkbox label:", "Task"], "user": ["Person", "Tag user:"], "dropdown": ["Dropdown", "Options (comma-separated):", "To do, Doing, Done"], "hashtag": ["Hashtag", "Hashtag:"], "contact": ["Contact", "Contact info (name, phone, email...):"]}[kind]
        def then_v_2(v):
            if not v:
                return
            if kind == "important":
                insertNode(chip("tag-important-chip", SVG_STAR + E(v)))
            elif kind == "idea":
                insertNode(chip("tag-idea-chip", SVG_IDEA + E(v)))
            elif kind == "checkbox":
                insertNode(chip("tag-check-chip", "<input type=\"checkbox\" class=\"tag-check-box\"><span class=\"tag-check-label\">" + E(v) + "</span>", False))
            elif kind == "user":
                insertNode(chip("tag-user-chip", "@" + E(v)))
            elif kind == "hashtag":
                insertNode(chip("tag-hash-chip", "#" + E(v.replace(regex(r"^#+", ""), ""))))
            elif kind == "contact":
                insertNode(chip("tag-contact-chip", E(v)))
            elif kind == "dropdown":
                def map_s_2(s):
                    return s.trim()
                opts = v.split(",").map(map_s_2).filter(Boolean).slice(0, 20)
                if opts.length:
                    def map_o_4(o):
                        return "<option value=\"" + E(o) + "\">" + E(o) + "</option>"
                    insertNode(chip("tag-drop-chip", "<select class=\"tag-drop-select\">" + opts.map(map_o_4).join("") + "</select>", False))
        ask(q[0], q[1], q[2]).then(then_v_2)
    # Ticks and dropdown picks save (and sync) with the page!
    def on_change(e):
        t = e.target
        if t.matches and t.matches("input.tag-check-box"):
            if t.checked:
                t.setAttribute("checked", "")
            else:
                t.removeAttribute("checked")
        elif t.matches and t.matches("select.tag-drop-select"):
            def call_fn_o(o):
                if o.selected:
                    o.setAttribute("selected", "")
                else:
                    o.removeAttribute("selected")
            [].forEach.call(t.options, call_fn_o)
        else:
            return
        changed(editableAt(t.parentNode))
    page.addEventListener("change", on_change)
    def on_mousedown_2(e):
        if e.target.closest and e.target.closest(".tag-drop-select"):
            e.stopPropagation()
    page.addEventListener("mousedown", on_mousedown_2)
    # ---------- Skills: Uni-Chip, Custom Chip, Unique Styles ----------
    def hexOk(v):
        return regex(r"^#[0-9a-f]{6}$", "i").test(v)
    def skill(which):
        box = document.createElement("div")
        box.className = "om-skill"
        st = {"tab": which or "uni", "uni": "#a78bfa", "cc": "#8b5cf6", "ccs": 1, "us": None, "col": "regular", "q": ""}
        COLS = [["regular", "Regular"], ["aero", "Frutiger Aero"], ["aero2", "Aero 2"], ["aero3", "Aero 3"], ["aero4", "Aero 4"], ["aero5", "Aero 5"], ["pool", "Poolside"], ["pool2", "Poolside 2"], ["pool3", "Poolside 3"], ["pool4", "Poolside 4"], ["pool5", "Poolside 5"]]
        def draw():
            def map_t(t):
                return "<button type=\"button\" data-t=\"" + t[0] + "\" class=\"" + ("on" if st.tab == t[0] else "") + "\">" + t[1] + "</button>"
            h = "<div class=\"os-seg om-skill-tabs\">" + [["uni", "Uni-Chip"], ["cc", "Custom Chip"], ["us", "Unique Styles"]].map(map_t).join("") + "</div>"
            if st.tab == "uni":
                h += "<p class=\"om-skill-hint\">One glossy chip in any color!</p><label class=\"om-skill-row\">Color <input type=\"color\" data-k=\"uni\" value=\"" + st.uni + "\"></label>" + "<div class=\"om-skill-stage\"><span class=\"uni-chip\" style=\"--uni-accent:" + st.uni + "\">Text</span></div>"
            elif st.tab == "cc":
                h += "<p class=\"om-skill-hint\">50 chip shapes, one color of your choice!</p><label class=\"om-skill-row\">Color <input type=\"color\" data-k=\"cc\" value=\"" + st.cc + "\"></label><div class=\"om-skill-grid\">"
                cfor let i = 1; i <= 50; i += 1:
                    h += "<button type=\"button\" data-ccs=\"" + i + "\" class=\"" + ("on" if st.ccs == i else "") + "\"><span class=\"cc-chip cc-s" + i + "\" style=\"--cc:" + st.cc + "\">Aa</span></button>"
                h += "</div>"
            else:
                def map_c_8(c):
                    return "<button type=\"button\" data-col=\"" + c[0] + "\" class=\"" + ("on" if st.col == c[0] else "") + "\">" + c[1] + "</button>"
                h += "<div class=\"os-seg om-skill-cols\">" + COLS.map(map_c_8).join("") + "</div>" + "<input class=\"os-dlg-input om-skill-q\" placeholder=\"Search styles (neon, gold, jelly...)\" value=\"" + OS.esc(st.q) + "\"><div class=\"om-skill-grid om-us-grid\">"
                q = st.q.toLowerCase()
                n = 0
                def each_f(f):
                    if (f[3] or "regular") != st.col and not q:
                        return
                    def each_pal(pal, i):
                        if q and (f[1] + " " + pal).toLowerCase().indexOf(q) == -1:
                            return
                        if (n++) > 240:
                            return
                        cls = "us-chip us-" + f[0] + " us-" + f[0] + "-" + (i + 1)
                        h += "<button type=\"button\" data-us=\"" + cls + "\" title=\"" + OS.esc(f[1] + " · " + pal) + "\" class=\"" + ("on" if st.us == cls else "") + "\"><span class=\"" + cls + "\">Text</span></button>"
                    f[2].forEach(each_pal)
                US.forEach(each_f)
                h += "</div>" + ("" if n else "<p class=\"om-skill-hint\">" + ("No styles match that search!" if US.length else "Loading the styles…") + "</p>")
            box.innerHTML = h
            qi = box.querySelector(".om-skill-q")
            if qi:
                def on_input():
                    st.q = qi.value
                    p = qi.selectionStart
                    draw()
                    n2 = box.querySelector(".om-skill-q")
                    n2.focus()
                    n2.setSelectionRange(p, p)
                qi.addEventListener("input", on_input)
            def each_c(c):
                def on_input_2():
                    if hexOk(c.value):
                        st[c.dataset.k] = c.value
                        draw()
                c.addEventListener("input", on_input_2)
            box.querySelectorAll("input[type=color]").forEach(each_c)
        def on_click_2(e):
            const b = e.target.closest("button")
            if not b:
                return
            if b.dataset.t:
                st.tab = b.dataset.t
            elif b.dataset.ccs:
                st.ccs = +b.dataset.ccs
            elif b.dataset.us:
                st.us = b.dataset.us
            elif b.dataset.col:
                st.col = b.dataset.col
            else:
                return
            draw()
        box.addEventListener("click", on_click_2)
        draw()
        def value_3():
            return Object.assign({}, st)
        def then_v_3(v):
            if not v:
                return
            if v.tab == "uni":
                wrap("uni-chip", "--uni-accent:" + v.uni)
            elif v.tab == "cc":
                wrap("cc-chip cc-s" + v.ccs, "--cc:" + v.cc)
            elif v.us:
                wrap(v.us)
            else:
                OS.toast("Pick a style first!")
        OS.dialog("Skills", box, [{"label": "Cancel", "value": None}, {"label": "Apply style!", "primary": True, "value": value_3}], {"cls": "om-skill-dlg"}).then(then_v_3)
    # ---------- Bitbook notes ----------
    # Imported HTML never brings scripts or inline handlers along!
    def clean(html):
        d = DOMParser().parseFromString("<body>" + html + "</body>", "text/html")
        def each_n(n):
            n.remove()
        d.querySelectorAll("script, iframe, object, embed, link, meta, style[data-skip]").forEach(each_n)
        def each_n_2(n):
            def each_a(a):
                if regex(r"^on", "i").test(a.name) or regex(r"^(href|src|xlink:href)$", "i").test(a.name) and regex(r"^\s*javascript:", "i").test(a.value):
                    n.removeAttribute(a.name)
            [].slice.call(n.attributes).forEach(each_a)
        d.querySelectorAll("*").forEach(each_n_2)
        return d.body.innerHTML
    def parseKn(text):
        body = String(text or "")
        if body.indexOf("---") == 0:
            end = body.indexOf("---", 3)
            if end != -1:
                if regex(r'doc_password:\s*"[^"]+"', "").test(body.substring(3, end)):
                    return {"locked": True}
                body = body.substring(end + 3).trim()
        mark = "\n---tabs---\n"
        at = body.indexOf(mark)
        if at == -1:
            return {"pages": [{"name": "Note", "html": body}]}
        pages = []
        cur = None
        def each_ln(ln):
            m = ln.match(regex(r"^\s*-\s*name:\s*(.*)\s*$", ""))
            if m:
                cur = {"name": "", "html": ""}
                pages.push(cur)
                try:
                    cur.name = JSON.parse(m[1])
                except Exception as e:
                    cur.name = m[1]
                return
            m = ln.match(regex(r"^\s*html:\s*(.*)\s*$", ""))
            if m and cur:
                try:
                    cur.html = JSON.parse(m[1])
                except Exception as e:
                    cur.html = m[1]
        body.substring(at + mark.length).split("\n").forEach(each_ln)
        return {"pages": pages if pages.length else [{"name": "Note", "html": body.substring(0, at)}]}
    def pickFile(accept):
        def fn_res(res):
            i = document.createElement("input")
            i.type = "file"
            i.accept = accept
            def on_change_2():
                res(i.files[0] if i.files and i.files[0] else None)
            i.addEventListener("change", on_change_2)
            i.click()
        return Promise(fn_res)
    def importBitbook():
        def then_f_2(f):
            if not f:
                return
            def then_text(text):
                isHtml = regex(r"\.html?$", "i").test(f.name)
                isTxt = regex(r"\.txt$", "i").test(f.name)
                got = {"pages": [{"name": f.name, "html": (DOMParser().parseFromString(text, "text/html").body or {}).innerHTML or ""}]} if isHtml else ({"pages": [{"name": f.name, "html": OS.esc(text)}]} if isTxt else parseKn(text))
                if got.locked:
                    OS.toast("That note is locked! Unlock it in Bitbook first, then try again!")
                    return
                def keep_p(p):
                    return String(p.html or "").replace(regex(r"<[^>]*>", "g"), "").trim() or regex(r"<(img|svg|input|select)", "i").test(p.html or "")
                pages = got.pages.filter(keep_p)
                if not pages.length:
                    OS.toast("That note looks empty!")
                    return
                def go(list):
                    at = curIndex()
                    def each_p_3(p):
                        add = []
                        if pages.length > 1:
                            add.push({"id": newBlockId(), "type": "heading", "variant": "h2", "content": OS.esc(p.name or "Page")})
                        add.push({"id": newBlockId(), "type": "rich", "variant": "bitbook", "content": clean(p.html)})
                        def each_it(it):
                            if at == -1:
                                elementsList.push(it)
                            else:
                                elementsList.splice((++at), 0, it)
                        add.forEach(each_it)
                    list.forEach(each_p_3)
                    renderDocument()
                    last = elementsList[elementsList.length - 1 if at == -1 else at]
                    if last:
                        focusBlock(last.id, False)
                    OS.toast("Bitbook note added as a paragraph, tags and skills included!" if list.length == 1 else list.length + " Bitbook pages added!")
                if pages.length == 1:
                    go(pages)
                    return
                box = document.createElement("div")
                def map_p(p, i):
                    return "<label><input type=\"checkbox\" checked data-i=\"" + i + "\"> " + OS.esc(p.name or "Page " + (i + 1)) + "</label>"
                box.innerHTML = "<p class=\"os-dlg-text\">This notebook has " + pages.length + " pages! Which ones should come in?</p>" + "<div class=\"om-pages\">" + pages.map(map_p).join("") + "</div>"
                def value_4(b):
                    def call_fn_c(c):
                        return c.checked
                    def map_c_9(c):
                        return pages[+c.dataset.i]
                    return [].filter.call(b.querySelectorAll("input"), call_fn_c).map(map_c_9)
                def then_list(list):
                    if list and list.length:
                        go(list)
                OS.dialog("Insert Bitbook Note", box, [{"label": "Cancel", "value": None}, {"label": "Insert", "primary": True, "value": value_4}]).then(then_list)
            f.text().then(then_text)
        pickFile(".kn,.kd,.html,.htm,.txt").then(then_f_2)
    # ---------- Export: index.html + Style.css in a ZIP ----------
    crcT = None
    def crc32(b):
        if not crcT:
            crcT = Uint32Array(256)
            for n in range(256):
                let c = n
                for k in range(8):
                    c = 0xEDB88320 ^ c >>> 1 if c & 1 else c >>> 1
                crcT[n] = c >>> 0
        let c = 0xFFFFFFFF
        cfor let i = 0; i < b.length; i += 1:
            c = crcT[(c ^ b[i]) & 0xFF] ^ c >>> 8
        return (c ^ 0xFFFFFFFF) >>> 0
    # Stored (uncompressed) ZIP: [{ name, data }] -> Uint8Array!
    def buildZip(files):
        enc = TextEncoder()
        parts = []
        central = []
        offset = 0
        def u16(a, v):
            a.push(v & 0xFF, v >> 8 & 0xFF)
        def u32(a, v):
            a.push(v & 0xFF, v >> 8 & 0xFF, v >> 16 & 0xFF, v >>> 24 & 0xFF)
        def each_f_2(f):
            name = enc.encode(f.name)
            data = enc.encode(f.data) if typeof(f.data) == "string" else f.data
            crc = crc32(data)
            h = [0x50, 0x4B, 0x03, 0x04]
            u16(h, 20)
            u16(h, 0x0800)
            u16(h, 0)
            u16(h, 0)
            u16(h, 0)
            u32(h, crc)
            u32(h, data.length)
            u32(h, data.length)
            u16(h, name.length)
            u16(h, 0)
            parts.push(Uint8Array(h), name, data)
            c = [0x50, 0x4B, 0x01, 0x02]
            u16(c, 20)
            u16(c, 20)
            u16(c, 0x0800)
            u16(c, 0)
            u16(c, 0)
            u16(c, 0)
            u32(c, crc)
            u32(c, data.length)
            u32(c, data.length)
            u16(c, name.length)
            u16(c, 0)
            u16(c, 0)
            u16(c, 0)
            u16(c, 0)
            u32(c, 0)
            u32(c, offset)
            central.push(Uint8Array(c), name)
            offset += h.length + name.length + data.length
        files.forEach(each_f_2)
        csize = 0
        def each_c_2(c):
            csize += c.length
        central.forEach(each_c_2)
        e = [0x50, 0x4B, 0x05, 0x06]
        u16(e, 0)
        u16(e, 0)
        u16(e, files.length)
        u16(e, files.length)
        u32(e, csize)
        u32(e, offset)
        u16(e, 0)
        all = parts.concat(central, [Uint8Array(e)])
        out = Uint8Array(offset + csize + e.length)
        p = 0
        def each_a_2(a):
            out.set(a, p)
            p += a.length
        all.forEach(each_a_2)
        return out
    def download(name, data, type):
        url = URL.createObjectURL(Blob([data], {"type": type}))
        a = document.createElement("a")
        a.href = url
        a.download = name
        document.body.appendChild(a)
        a.click()
        def later_2():
            URL.revokeObjectURL(url)
            a.remove()
        setTimeout(later_2, 1000)
    def slug():
        return docTitle().toLowerCase().replace(regex(r"[^a-z0-9]+", "g"), "-").replace(regex(r"^-|-$", "g"), "") or "omicron-page"
    def pageHTML(inline):
        return generateExportHTML(inline).replace("<title>Exported Webpage</title>", "<title>" + OS.esc(docTitle()) + "</title>")
    def exportZip():
        def then_css_2(css):
            download(slug() + ".zip", buildZip([{"name": "index.html", "data": pageHTML()}, {"name": "Style.css", "data": css}]), "application/zip")
            OS.toast("ZIP ready: index.html + Style.css!")
        def on_error_4():
            OS.toast("Could not read Style.css (open Omicron through a web server or the app)!")
        loadStyleCss().then(then_css_2).catch(on_error_4)
    def exportSingle():
        def then_css_3(css):
            download(slug() + ".html", pageHTML(css), "text/html")
            OS.toast("One HTML file with every style inside!")
        def on_error_5():
            OS.toast("Could not read Style.css!")
        loadStyleCss().then(then_css_3).catch(on_error_5)
    def saveProject():
        download(slug() + ".omicron.json", JSON.stringify({"omicron": 1, "title": docTitle(), "accentColor": accentColor, "width": document.getElementById("canvas-width-select").value, "elementsList": elementsList}, None, 1), "application/json")
        OS.flashSaved("Saved!")
    def openProject():
        def then_f_3(f):
            if not f:
                return
            def then_t_2(t):
                global elementsList
                d = None
                try:
                    d = JSON.parse(t)
                except Exception as e:
                    pass
                if not d or not Array.isArray(d.elementsList):
                    OS.toast("That is not an Omicron project!")
                    return
                def map_x(x):
                    x.content = String(x.content) if x.type == "image" else clean(String(x.content))
                    return x
                elementsList = d.elementsList.map(map_x)
                if d.title:
                    setTitle(d.title)
                if d.width:
                    updateCanvasWidth(d.width)
                setAccent(d.accentColor or "#00D6B6")
                OS.closeBackstage()
                OS.toast("Opened \"" + (d.title or f.name) + "\"!")
            f.text().then(then_t_2)
        pickFile(".json").then(then_f_3)
    # The file "Keep a file on this computer" writes and reads: an Omicron project (.omicron.json)
    def make_2():
        return JSON.stringify({"omicron": 1, "title": docTitle(), "accentColor": accentColor, "width": document.getElementById("canvas-width-select").value, "elementsList": elementsList}, None, 1)
    def load_2(text):
        global elementsList
        d = JSON.parse(text)
        if not d or not Array.isArray(d.elementsList):
            raise Error("That is not an Omicron project")
        def map_x_2(x):
            x.content = String(x.content) if x.type == "image" else clean(String(x.content))
            return x
        elementsList = d.elementsList.map(map_x_2)
        if d.title:
            setTitle(d.title)
        if d.width:
            updateCanvasWidth(d.width)
        setAccent(d.accentColor or "#00D6B6")
    window.radiiFileFormat = {"ext": ".omicron.json", "mime": "application/json", "make": make_2, "load": load_2}
    def setTitle(t):
        try:
            localStorage.setItem(TITLE_KEY, String(t).substring(0, 80))
        except Exception as e:
            pass
        if window.onOmicronChange:
            window.onOmicronChange()
    def setAccent(c):
        global accentColor
        accentColor = c
        i = document.getElementById("accent-color")
        if i:
            i.value = c
        renderDocument()
    def newPage():
        def then_ok(ok):
            global elementsList
            if not ok:
                return
            if window.RadiiDocs:
                RadiiDocs.archive()
            elementsList = [{"id": newBlockId(), "type": "heading", "variant": "h1", "content": "Your Title"}, {"id": newBlockId(), "type": "paragraph", "variant": "standard", "content": "Start typing, or try ::aqua then Space!"}]
            setTitle("My Omicron Page")
            renderDocument()
            OS.closeBackstage()
            OS.toast("Fresh page, ready to build!")
        OS.confirm("New Page", "Start a blank page? The one you have now is kept in File > Documents!", "Start Fresh").then(then_ok)
    def codeView(b):
        b.innerHTML = "<h1>HTML Code</h1><p class=\"om-bs-p\">This is the index.html inside the ZIP (it links Style.css)!</p>"
        ta = document.createElement("textarea")
        ta.className = "om-code"
        ta.readOnly = True
        ta.spellcheck = False
        ta.value = pageHTML()
        b.appendChild(ta)
        def run_5():
            ta.select()
            try:
                navigator.clipboard.writeText(ta.value)
            except Exception as e:
                document.execCommand("copy")
            OS.toast("Copied!")
        b.appendChild(OS.bsCards([{"label": "Copy code", "hint": "To the clipboard!", "icon": "copy", "run": run_5}, {"label": "Download ZIP", "hint": "index.html + Style.css!", "icon": "download", "run": exportZip}]))
    # ---------- File screen ----------
    def stats():
        text = page.innerText or ""
        return {"blocks": elementsList.length, "words": (text.match(regex(r"[^\s]+", "g")) or []).length}
    def greet():
        h = Date().getHours()
        return "Good morning" if h < 12 else ("Good afternoon" if h < 18 else "Good evening")
    def run_6():
        OS.openBackstage("code")
    EXPORTS = [{"label": "Website ZIP", "hint": "index.html + Style.css, ready to host!", "icon": "web", "run": exportZip}, {"label": "Single HTML file", "hint": "Every style inlined into one file!", "icon": "page", "run": exportSingle}, {"label": "HTML code", "hint": "View and copy the code!", "icon": "code", "run": run_6}, {"label": "Omicron project", "hint": "A .json you can open again later!", "icon": "save", "run": saveProject}]
    def render_2(b):
        b.innerHTML = "<h1>" + greet() + "!</h1>"
        def run_7():
            OS.closeBackstage()
            importBitbook()
        b.appendChild(OS.bsCards([{"label": "New page", "hint": "Start a blank page!", "icon": "newDoc", "run": newPage}, {"label": "Insert a Bitbook note", "hint": "A .kn note, tags and skills included!", "icon": "notebook", "run": run_7}, {"label": "Export a website", "hint": "index.html + Style.css in a ZIP!", "icon": "web", "run": exportZip}]))
        s = stats()
        b.insertAdjacentHTML("beforeend", "<h2>This page</h2><div class=\"bb-bs-doc om-bs-doc\"><img src=\"" + LOGO + "\" alt=\"\"><div><b>" + OS.esc(docTitle()) + "</b><span>" + s.blocks + " card" + ("" if s.blocks == 1 else "s") + " · " + s.words.toLocaleString() + " words · saves automatically in this browser!</span></div></div>")
    def render_3(b):
        b.innerHTML = "<h1>New</h1>"
        b.appendChild(OS.bsCards([{"label": "Blank page", "hint": "Clears this page!", "icon": "newDoc", "run": newPage}]))
    def render_4(b):
        b.innerHTML = "<h1>Open</h1>"
        def run_8():
            OS.closeBackstage()
            importBitbook()
        b.appendChild(OS.bsCards([{"label": "Omicron project", "hint": "A .omicron.json file!", "icon": "folder", "run": openProject}, {"label": "Bitbook note", "hint": "Insert a .kn note as a paragraph!", "icon": "notebook", "run": run_8}]))
    def render_5(b):
        b.innerHTML = "<h1>Save a Copy</h1>"
        b.appendChild(OS.bsCards([EXPORTS[3]]))
    def render_6(b):
        b.innerHTML = "<h1>Export</h1>"
        b.appendChild(OS.bsCards(EXPORTS))
    def render_7(b):
        s = stats()
        b.innerHTML = "<h1>Info</h1><table class=\"bb-wc\"><tr><td>Cards</td><td><b>" + s.blocks + "</b></td></tr><tr><td>Words</td><td><b>" + s.words + "</b></td></tr><tr><td>Width</td><td><b>" + OS.esc(document.getElementById("canvas-width-select").value) + "</b></td></tr><tr><td>Accent</td><td><b style=\"color:" + OS.esc(accentColor) + "\">" + OS.esc(accentColor) + "</b></td></tr><tr><td>Style packs</td><td><b>" + MKT.length + "</b></td></tr></table>"
    backstage = [{"id": "home", "label": "Home", "icon": "home", "render": render_2}, {"id": "new", "label": "New", "icon": "newDoc", "render": render_3}, {"id": "open", "label": "Open", "icon": "folder", "render": render_4}, {"id": "save", "label": "Save a Copy", "icon": "save", "render": render_5}, {"id": "export", "label": "Export", "icon": "export", "render": render_6}, {"id": "code", "label": "HTML Code", "icon": "code", "render": codeView}, {"id": "info", "label": "Info", "icon": "info", "render": render_7}]
    def settingsExtra(b):
        b.insertAdjacentHTML("beforeend", "<h2>Omicron</h2>")
        o = document.createElement("div")
        o.className = "os-opts"
        def opt_row_fn():
            return prefs.outlines
        def opt_row_fn_v(v):
            prefs.outlines = v
            savePrefs()
            applyView()
        o.appendChild(OS.optRow("Card outlines", "Show a faint outline around the card you are editing!", opt_row_fn, opt_row_fn_v))
        b.appendChild(o)
    # ---------- View ----------
    def setZoom(z):
        prefs.zoom = Math.max(0.5, Math.min(2, Math.round(z * 100) / 100))
        savePrefs()
        applyView()
    def applyView():
        page.style.zoom = prefs.zoom if office() and prefs.zoom != 1 else ""
        document.body.classList.toggle("om-no-outlines", not prefs.outlines)
        OS.sync()
    # ---------- Ribbon ----------
    ACCENTS = ["#00D6B6", "#0284c7", "#2563eb", "#7c3aed", "#9333ea", "#db2777", "#dc2626", "#ea580c", "#d97706", "#65a30d", "#16a34a", "#0f172a"]
    WIDTHS = [["720px", "Default Desktop (720px)"], ["920px", "Wide Desktop (920px)"], ["420px", "Mobile Frame (420px)"]]
    def currentWidth():
        return document.getElementById("canvas-width-select").value
    MACROS = [["::aqua", "Aqua Box"], ["::glass", "Glass Block"], ["::console", "Debug Console"], ["::code", "Code Block"], ["::alert", "Alert Plate"], ["::foldout", "Foldout Panel"], ["::bubble", "Liquid Bubble"], ["::divider", "Liquid Divider"]]
    def run_9():
        setVariant("heading", "h1")
    def active_2():
        return curType() == "heading:h1"
    def run_10():
        setVariant("heading", "h2")
    def active_3():
        return curType() == "heading:h2"
    def run_11():
        setVariant("heading", "subtitle")
    def active_4():
        return curType() == "heading:subtitle"
    def run_12():
        setVariant("paragraph", "standard")
    def active_5():
        return curType() == "paragraph:standard"
    def run_13():
        setVariant("paragraph", "lead")
    def active_6():
        return curType() == "paragraph:lead"
    def run_14():
        setVariant("paragraph", "quote")
    def active_7():
        return curType() == "paragraph:quote"
    cardsGallery = [{"label": "Title", "preview": "<i class=\"om-gp om-gp-h1\">Aa</i>", "run": run_9, "active": active_2}, {"label": "Heading", "preview": "<i class=\"om-gp om-gp-h2\">Aa</i>", "run": run_10, "active": active_3}, {"label": "Subtitle", "preview": "<i class=\"om-gp om-gp-sub\">Aa</i>", "run": run_11, "active": active_4}, {"label": "Text", "preview": "<i class=\"om-gp om-gp-p\">Aa</i>", "run": run_12, "active": active_5}, {"label": "Lead", "preview": "<i class=\"om-gp om-gp-lead\">Aa</i>", "run": run_13, "active": active_6}, {"label": "Quote", "preview": "<i class=\"om-gp om-gp-q\">Aa</i>", "run": run_14, "active": active_7}]
    def run_15():
        tag("checkbox")
    def run_16():
        tag("important")
    def run_17():
        tag("idea")
    def run_18():
        tag("contact")
    def run_19():
        tag("user")
    def run_20():
        tag("hashtag")
    def run_21():
        tag("date")
    def run_22():
        tag("dropdown")
    tagGallery = [{"label": "To Do", "preview": "<i class=\"bb-tg bb-tg-todo\">☐</i>", "title": "To Do: a checkbox you can tick!", "run": run_15}, {"label": "Important", "preview": "<i class=\"bb-tg bb-tg-imp\">★</i>", "run": run_16}, {"label": "Idea", "preview": "<i class=\"bb-tg bb-tg-idea\">💡</i>", "run": run_17}, {"label": "Contact", "preview": "<i class=\"bb-tg bb-tg-contact\">☎</i>", "run": run_18}, {"label": "Person", "preview": "<i class=\"bb-tg bb-tg-user\">@</i>", "title": "Tag a person (@name)", "run": run_19}, {"label": "Hashtag", "preview": "<i class=\"bb-tg bb-tg-hash\">#</i>", "run": run_20}, {"label": "Date", "preview": "<i class=\"bb-tg bb-tg-date\">📅</i>", "run": run_21}, {"label": "Dropdown", "preview": "<i class=\"bb-tg bb-tg-drop\">▾</i>", "title": "A dropdown chip (To do / Doing / Done)", "run": run_22}]
    def cardMenu(type):
        m = {"heading": [["h1", "Main Hero Title"], ["h2", "Section Heading"], ["subtitle", "Subtitle / Lead"]], "paragraph": [["standard", "Standard Paragraph"], ["lead", "Large Lead Text"], ["quote", "Blockquote Callout"]], "button": [["primary", "Solid Accent Button"], ["glass", "Frosted Glass Button"], ["outline", "Neon Outline Button"]], "image": [["hero", "Wide Hero Banner"], ["card", "Aspect Square Card"], ["avatar", "Circular Avatar"]], "card": [["border", "Left Border Accent"], ["glass", "Full Aero Glass Panel"]]}[type]
        def map_v(v):
            def run_23():
                addBlock(type, v[0])
            return {"label": v[1], "run": run_23}
        return m.map(map_v)
    def insertImage():
        def then_u(u):
            if not u or not regex(r"^(https?:|data:image\/)", "i").test(u.trim()):
                if u:
                    OS.toast("Use an http(s) image address!")
                return
            addBlock("image", "hero", u.trim())
        OS.prompt("Picture", "Image address (URL):", "https://picsum.photos/700/350?random=" + Date.now(), "Insert").then(then_u)
    # ---------- Layout: flexbox, alignment, sizes ----------
    def curItem():
        i = curIndex()
        return None if i == -1 else elementsList[i]
    def styleOf(k):
        it = curItem()
        return it.style[k] if it and it.style and it.style[k] != undefined else ""
    def setStyle(k, v):
        it = curItem()
        if not it:
            OS.toast("Click a card first!")
            return
        it.style = it.style or {}
        if v == "" or v == None:
            del it.style[k]
        else:
            it.style[k] = v
        if not Object.keys(it.style).length:
            del it.style
        renderDocument()
        focusBlock(it.id, False)
    def setFlex(k, v):
        pageFlex[k] = v
        applyPageLayout()
        saveDoc()
        OS.sync()
    WIDTHS_CARD = [["", "Auto"], ["100%", "100%"], ["75%", "75%"], ["66.66%", "2/3"], ["50%", "50%"], ["33.33%", "1/3"], ["25%", "25%"], ["200px", "200px"], ["320px", "320px"], ["480px", "480px"]]
    HEIGHTS_CARD = [["", "Auto"], ["80px", "80px"], ["120px", "120px"], ["200px", "200px"], ["320px", "320px"], ["50vh", "Half screen"], ["100vh", "Full screen"]]
    LINE_H = [["", "Default"], ["1", "1.0"], ["1.2", "1.2"], ["1.4", "1.4"], ["1.6", "1.6"], ["1.8", "1.8"], ["2", "2.0"], ["2.4", "2.4"]]
    FONT_S = [["", "Default"], ["0.8rem", "Small"], ["1rem", "Normal"], ["1.25rem", "Large"], ["1.6rem", "X-Large"], ["2.2rem", "Huge"], ["3rem", "Giant"]]
    # Visual box model: margin around padding around the content size, like browser dev tools!
    def sides(v):
        t = String(v or "").trim().split(regex(r"\s+", "")).filter(Boolean)
        if not t.length:
            return ["", "", "", ""]
        if t.length == 1:
            return [t[0], t[0], t[0], t[0]]
        if t.length == 2:
            return [t[0], t[1], t[0], t[1]]
        if t.length == 3:
            return [t[0], t[1], t[2], t[1]]
        return t.slice(0, 4)
    def cssLen(v):
        v = String(v or "").trim()
        return v + "px" if regex(r"^-?\d+(\.\d+)?$", "").test(v) else v
    def advancedLayout():
        it = curItem()
        if not it:
            OS.toast("Click a card first!")
            return
        st = it.style or {}
        m = sides(st.margin)
        pd = sides(st.padding)
        box = document.createElement("div")
        box.className = "om-adv"
        def side(grp, i, v):
            return "<input class=\"om-bx\" data-g=\"" + grp + "\" data-i=\"" + i + "\" value=\"" + OS.esc(String(v).replace(regex(r"px$", ""), "")) + "\" placeholder=\"0\" title=\"" + grp + " " + ["top", "right", "bottom", "left"][i] + "\">"
        F = [["minWidth", "Min width", "e.g. 200px"], ["maxWidth", "Max width", "e.g. 600px"], ["minHeight", "Min height", ""], ["maxHeight", "Max height", ""], ["fontSize", "Font size", "e.g. 1.25rem"], ["lineHeight", "Line height", "e.g. 1.6"], ["flex", "Flex (grow shrink basis)", "e.g. 1 1 0%"], ["order", "Order", "e.g. 2"]]
        def sel(key, label, options):
            def map_o_5(o):
                return "<option value=\"" + o[0] + "\"" + (" selected" if (st[key] or "") == o[0] else "") + ">" + o[1] + "</option>"
            return "<label><span>" + label + "</span><select data-k=\"" + key + "\">" + options.map(map_o_5).join("") + "</select></label>"
        def map_f_2(f):
            return "<label><span>" + f[1] + "</span><input class=\"os-dlg-input\" data-k=\"" + f[0] + "\" placeholder=\"" + f[2] + "\" value=\"" + OS.esc(st[f[0]] or "") + "\"></label>"
        box.innerHTML = "<p class=\"os-dlg-text\">Type numbers (pixels), or values like <b>50%</b>, <b>auto</b> or <b>2rem</b>! Empty means automatic.</p>" + "<div class=\"om-boxmodel\"><div class=\"om-bm-m\"><b>MARGIN</b><div class=\"om-bm-row\">" + side("m", 0, m[0]) + "</div><div class=\"om-bm-mid\">" + side("m", 3, m[3]) + "<div class=\"om-bm-p\"><b>PADDING</b><div class=\"om-bm-row\">" + side("p", 0, pd[0]) + "</div><div class=\"om-bm-mid\">" + side("p", 3, pd[3]) + "<div class=\"om-bm-c\"><b>SIZE</b><div class=\"om-bm-size\"><input class=\"os-dlg-input\" data-k=\"width\" placeholder=\"auto\" value=\"" + OS.esc(st.width or "") + "\" title=\"Width\"><i>×</i><input class=\"os-dlg-input\" data-k=\"height\" placeholder=\"auto\" value=\"" + OS.esc(st.height or "") + "\" title=\"Height\"></div></div>" + side("p", 1, pd[1]) + "</div><div class=\"om-bm-row\">" + side("p", 2, pd[2]) + "</div></div>" + side("m", 1, m[1]) + "</div><div class=\"om-bm-row\">" + side("m", 2, m[2]) + "</div></div></div>" + "<label class=\"om-link\"><input type=\"checkbox\" class=\"om-linkall\"> Change all four sides together</label>" + "<div class=\"om-adv-grid\">" + F.map(map_f_2).join("") + sel("textAlign", "Text align", [["", "Default"], ["left", "Left"], ["center", "Center"], ["right", "Right"], ["justify", "Justify"]]) + sel("blockAlign", "Card align", [["", "Default"], ["left", "Left"], ["center", "Center"], ["right", "Right"]]) + sel("alignSelf", "Align self (flexbox)", [["", "Auto"], ["flex-start", "Start"], ["center", "Center"], ["flex-end", "End"], ["stretch", "Stretch"]]) + "</div>"
        def on_input_3(e):
            t = e.target
            if t.classList.contains("om-bx") and box.querySelector(".om-linkall").checked:
                def call_fn_x(x):
                    x.value = t.value
                [].forEach.call(box.querySelectorAll(".om-bx[data-g=\"" + t.dataset.g + "\"]"), call_fn_x)
        box.addEventListener("input", on_input_3)
        def join(g):
            def map_i(i):
                return cssLen(box.querySelector(".om-bx[data-g=\"" + g + "\"][data-i=\"" + i + "\"]").value)
            v = [0, 1, 2, 3].map(map_i)
            def all_x(x):
                return x == ""
            if v.every(all_x):
                return ""
            def map_x_3(x):
                return "0" if x == "" else x
            return v.map(map_x_3).join(" ")
        def value_5(b):
            o = {}
            def call_fn_x_2(x):
                if x.value != "":
                    o[x.dataset.k] = cssLen(x.value) if regex(r"^(width|height|minWidth|maxWidth|minHeight|maxHeight)$", "").test(x.dataset.k) else x.value
            [].forEach.call(b.querySelectorAll("[data-k]"), call_fn_x_2)
            mm = join("m")
            pp = join("p")
            if mm:
                o.margin = mm
            if pp:
                o.padding = pp
            return o
        def then_o(o):
            if not o:
                return
            if Object.keys(o).length:
                it.style = o
            else:
                del it.style
            renderDocument()
            focusBlock(it.id, False)
        OS.dialog("Margin, Padding & Size", box, [{"label": "Cancel", "value": None}, {"label": "Apply", "primary": True, "value": value_5}], {"cls": "om-adv-dlg"}).then(then_o)
    def codeDialog(tab):
        box = document.createElement("div")
        box.className = "om-codebox"
        T = [["css", "CSS", "Styles for the whole page (they also apply inside the editor)!", ".my-class { color: tomato; }"], ["js", "JavaScript", "Runs on the exported page and in Preview (not in the editor)!", "document.querySelector('h1').addEventListener('click', () => alert('Hi!'));"], ["head", "Head HTML", "Extra tags for <head>: fonts, meta, links…", "<meta name=\"description\" content=\"My page\">"]]
        cur = tab or "css"
        def map_t_2(t):
            return "<button type=\"button\" data-t=\"" + t[0] + "\">" + t[1] + "</button>"
        def map_t_3(t):
            return "<textarea class=\"om-code-ta\" spellcheck=\"false\" data-t=\"" + t[0] + "\" placeholder=\"" + OS.esc(t[3]) + "\"></textarea>"
        box.innerHTML = "<div class=\"os-seg om-code-tabs\">" + T.map(map_t_2).join("") + "</div><p class=\"om-skill-hint\"></p>" + T.map(map_t_3).join("")
        def call_fn_ta(ta):
            ta.value = pageCode[ta.dataset.t] or ""
            def on_keydown(e):
                if e.key == "Tab":
                    e.preventDefault()
                    document.execCommand("insertText", False, "  ")
            ta.addEventListener("keydown", on_keydown)
        [].forEach.call(box.querySelectorAll("textarea"), call_fn_ta)
        def show():
            def call_fn_x_3(x):
                x.hidden = x.dataset.t != cur
            [].forEach.call(box.querySelectorAll("textarea"), call_fn_x_3)
            def call_fn_x_4(x):
                x.classList.toggle("on", x.dataset.t == cur)
            [].forEach.call(box.querySelectorAll(".om-code-tabs button"), call_fn_x_4)
            def find_t(t):
                return t[0] == cur
            box.querySelector(".om-skill-hint").textContent = T.find(find_t)[2]
        def on_click_3(e):
            const b = e.target.closest("button")
            if b:
                cur = b.dataset.t
                show()
        box.querySelector(".om-code-tabs").addEventListener("click", on_click_3)
        show()
        def value_6(b):
            o = {}
            def call_fn_x_5(x):
                o[x.dataset.t] = x.value
            [].forEach.call(b.querySelectorAll("textarea"), call_fn_x_5)
            return o
        def then_o_2(o):
            global pageCode
            if not o:
                return
            pageCode = {"css": o.css, "js": o.js, "head": o.head}
            renderDocument()
            OS.toast("Page code saved! Use Preview Page to run it!")
        OS.dialog("Page Code", box, [{"label": "Cancel", "value": None}, {"label": "Save code", "primary": True, "value": value_6}], {"cls": "om-code-dlg"}).then(then_o_2)
    def alignBtn(icon, title, val):
        def run_24():
            setStyle("textAlign", "" if styleOf("textAlign") == val else val)
        def checked_2():
            return styleOf("textAlign") == val
        return {"icon": icon, "title": title, "run": run_24, "checked": checked_2}
    def blockBtn(icon, title, val):
        def run_25():
            setStyle("blockAlign", "" if styleOf("blockAlign") == val else val)
        def checked_3():
            return styleOf("blockAlign") == val
        return {"icon": icon, "title": title, "run": run_25, "checked": checked_3}
    # ---------- Easy layouts: content blocks + flexbox presets, drawn as little pictures ----------
    PH = "data:image/svg+xml," + encodeURIComponent("<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 400 300\"><rect width=\"400\" height=\"300\" fill=\"#f1f5f9\"/><circle cx=\"165\" cy=\"115\" r=\"16\" fill=\"#94a3b8\"/><path d=\"M90 210l60-70 40 45 35-35 85 60z\" fill=\"#94a3b8\"/></svg>")
    def ph(extra):
        return "<img data-ph=\"1\" src=\"" + PH + "\" alt=\"Picture\" style=\"width:100%;aspect-ratio:4/3;object-fit:cover;border-radius:12px;display:block" + (extra or "") + "\">"
    def tt(h):
        return "<h3 style=\"margin:10px 0 6px\">" + (h or "Title") + "</h3><p style=\"margin:0;color:#64748b\">Describe this block in a sentence or two.</p>"
    def cap():
        return "<p style=\"margin:8px 0 0;text-align:center;font-weight:700\">Caption</p>"
    def grid(n, inner, gap):
        return "<div style=\"display:grid;grid-template-columns:" + ("repeat(" + n + ",minmax(0,1fr))" if typeof(n) == "number" else n) + ";gap:" + (gap or 18) + "px;align-items:start;width:100%\">" + inner + "</div>"
    def fn_3():
        return grid(2, "<div>" + ph() + "</div><div style=\"align-self:center\">" + tt("Title") + "</div>", 22)
    def fn_4():
        return grid(2, "<div>" + ph() + tt("First") + "</div><div>" + ph() + tt("Second") + "</div>")
    def fn_5():
        return grid("minmax(0,1fr) minmax(0,2fr)", "<div style=\"display:grid;gap:14px\">" + ph() + ph() + "</div><div>" + ph() + "</div>")
    def fn_6():
        return grid(3, "<div>" + ph() + tt("One") + "</div><div>" + ph() + tt("Two") + "</div><div>" + ph() + tt("Three") + "</div>")
    def fn_7():
        return grid(2, "<div style=\"display:grid;grid-template-columns:minmax(0,2fr) minmax(0,3fr);gap:14px;align-items:center\"><div>" + ph() + "</div><div>" + tt("First") + "</div></div><div style=\"display:grid;grid-template-columns:minmax(0,2fr) minmax(0,3fr);gap:14px;align-items:center\"><div>" + ph() + "</div><div>" + tt("Second") + "</div></div>", 26)
    def fn_8():
        return grid(4, "<div>" + ph() + cap() + "</div><div>" + ph() + cap() + "</div><div>" + ph() + cap() + "</div><div>" + ph() + cap() + "</div>", 14)
    CONTENT_BLOCKS = [["Picture + text", "One picture with a title and text beside it", fn_3, "a"], ["Two pictures", "Two pictures, each with a title and text", fn_4, "b"], ["Gallery", "Two small pictures beside one big one", fn_5, "c"], ["Three columns", "Three pictures with titles and text", fn_6, "d"], ["Two features", "Two small pictures, each with text beside it", fn_7, "e"], ["Four pictures", "A row of four pictures with captions", fn_8, "f"]]
    # Little line drawings (like Google Slides' Content Blocks)!
    def dia(kind):
        def R(x, y, w, h):
            return "<rect x=\"" + x + "\" y=\"" + y + "\" width=\"" + w + "\" height=\"" + h + "\" rx=\"2\" fill=\"#f8fafc\" stroke=\"#cbd5e1\"/><circle cx=\"" + (x + w * 0.3) + "\" cy=\"" + (y + h * 0.36) + "\" r=\"" + Math.max(1.5, Math.min(w, h) * 0.09) + "\" fill=\"#64748b\"/><path d=\"M" + (x + w * 0.12) + " " + (y + h * 0.86) + "l" + w * 0.3 + " " + -h * 0.4 + "l" + w * 0.2 + " " + h * 0.24 + "l" + w * 0.16 + " " + -h * 0.16 + "l" + w * 0.2 + " " + h * 0.32 + "z\" fill=\"#64748b\"/>"
        def L(x, y, w, strong):
            return "<rect x=\"" + x + "\" y=\"" + y + "\" width=\"" + w + "\" height=\"" + (2.6 if strong else 1.6) + "\" rx=\"1\" fill=\"" + ("#94a3b8" if strong else "#cbd5e1") + "\"/>"
        def paras(x, y, w):
            return L(x, y, w, True) + L(x, y + 6, w) + L(x, y + 11, w) + L(x, y + 16, w * 0.7)
        W = 72
        H = 50
        let b = ""
        if kind == "a":
            b = R(6, 12, 28, 26) + paras(40, 14, 26)
        elif kind == "b":
            b = R(6, 6, 28, 22) + paras(6, 32, 28) + R(38, 6, 28, 22) + paras(38, 32, 28)
        elif kind == "c":
            b = R(6, 6, 16, 16) + R(6, 26, 16, 16) + R(26, 6, 40, 36)
        elif kind == "d":
            b = R(5, 6, 18, 18) + paras(5, 28, 18) + R(27, 6, 18, 18) + paras(27, 28, 18) + R(49, 6, 18, 18) + paras(49, 28, 18)
        elif kind == "e":
            b = R(6, 14, 14, 14) + paras(23, 14, 11) + R(40, 14, 14, 14) + paras(57, 14, 10)
        elif kind == "f":
            b = R(4, 12, 15, 15) + L(5, 33, 13, True) + R(21, 12, 15, 15) + L(22, 33, 13, True) + R(38, 12, 15, 15) + L(39, 33, 13, True) + R(55, 12, 15, 15) + L(56, 33, 13, True)
        elif kind == "stack":
            b = "<rect x=\"10\" y=\"6\" width=\"52\" height=\"10\" rx=\"2\" fill=\"#99f6e4\" stroke=\"#14b8a6\"/><rect x=\"10\" y=\"20\" width=\"52\" height=\"10\" rx=\"2\" fill=\"#99f6e4\" stroke=\"#14b8a6\"/><rect x=\"10\" y=\"34\" width=\"52\" height=\"10\" rx=\"2\" fill=\"#99f6e4\" stroke=\"#14b8a6\"/>"
        elif kind == "row":
            b = "<rect x=\"5\" y=\"15\" width=\"18\" height=\"20\" rx=\"2\" fill=\"#99f6e4\" stroke=\"#14b8a6\"/><rect x=\"27\" y=\"15\" width=\"18\" height=\"20\" rx=\"2\" fill=\"#99f6e4\" stroke=\"#14b8a6\"/><rect x=\"49\" y=\"15\" width=\"18\" height=\"20\" rx=\"2\" fill=\"#99f6e4\" stroke=\"#14b8a6\"/>"
        elif kind == "wrap":
            b = "<rect x=\"5\" y=\"7\" width=\"18\" height=\"16\" rx=\"2\" fill=\"#99f6e4\" stroke=\"#14b8a6\"/><rect x=\"27\" y=\"7\" width=\"18\" height=\"16\" rx=\"2\" fill=\"#99f6e4\" stroke=\"#14b8a6\"/><rect x=\"49\" y=\"7\" width=\"18\" height=\"16\" rx=\"2\" fill=\"#99f6e4\" stroke=\"#14b8a6\"/><rect x=\"5\" y=\"27\" width=\"18\" height=\"16\" rx=\"2\" fill=\"#99f6e4\" stroke=\"#14b8a6\"/><rect x=\"27\" y=\"27\" width=\"18\" height=\"16\" rx=\"2\" fill=\"#99f6e4\" stroke=\"#14b8a6\"/>"
        elif kind == "c2":
            b = "<rect x=\"6\" y=\"8\" width=\"29\" height=\"14\" rx=\"2\" fill=\"#99f6e4\" stroke=\"#14b8a6\"/><rect x=\"37\" y=\"8\" width=\"29\" height=\"14\" rx=\"2\" fill=\"#99f6e4\" stroke=\"#14b8a6\"/><rect x=\"6\" y=\"28\" width=\"29\" height=\"14\" rx=\"2\" fill=\"#99f6e4\" stroke=\"#14b8a6\"/><rect x=\"37\" y=\"28\" width=\"29\" height=\"14\" rx=\"2\" fill=\"#99f6e4\" stroke=\"#14b8a6\"/>"
        elif kind == "c3":
            def map_x_4(x):
                return "<rect x=\"" + x + "\" y=\"8\" width=\"18\" height=\"14\" rx=\"2\" fill=\"#99f6e4\" stroke=\"#14b8a6\"/><rect x=\"" + x + "\" y=\"28\" width=\"18\" height=\"14\" rx=\"2\" fill=\"#99f6e4\" stroke=\"#14b8a6\"/>"
            b = [5, 27, 49].map(map_x_4).join("")
        elif kind == "c4":
            def map_x_5(x):
                return "<rect x=\"" + x + "\" y=\"12\" width=\"13\" height=\"26\" rx=\"2\" fill=\"#99f6e4\" stroke=\"#14b8a6\"/>"
            b = [3, 21, 39, 57].map(map_x_5).join("")
        elif kind == "center":
            b = "<rect x=\"20\" y=\"6\" width=\"32\" height=\"10\" rx=\"2\" fill=\"#99f6e4\" stroke=\"#14b8a6\"/><rect x=\"14\" y=\"20\" width=\"44\" height=\"10\" rx=\"2\" fill=\"#99f6e4\" stroke=\"#14b8a6\"/><rect x=\"24\" y=\"34\" width=\"24\" height=\"10\" rx=\"2\" fill=\"#99f6e4\" stroke=\"#14b8a6\"/>"
        elif kind == "between":
            b = "<rect x=\"4\" y=\"15\" width=\"14\" height=\"20\" rx=\"2\" fill=\"#99f6e4\" stroke=\"#14b8a6\"/><rect x=\"29\" y=\"15\" width=\"14\" height=\"20\" rx=\"2\" fill=\"#99f6e4\" stroke=\"#14b8a6\"/><rect x=\"54\" y=\"15\" width=\"14\" height=\"20\" rx=\"2\" fill=\"#99f6e4\" stroke=\"#14b8a6\"/>"
        return "<svg viewBox=\"0 0 " + W + " " + H + "\" width=\"64\" height=\"44\" style=\"display:block;background:#fff;border:1px solid #d5dce6;border-radius:4px\">" + b + "</svg>"
    def insertContentBlock(i):
        c = CONTENT_BLOCKS[i]
        item = addBlock("rich", "", c[2]())
        item.style = Object.assign({}, item.style or {}, {"width": "100%"})
        if pageFlex.dir != "column" and pageFlex.wrap == "nowrap":
            pageFlex.wrap = "wrap"
        renderDocument()
        focusBlock(item.id, False)
        OS.toast(c[0] + " added! Double-click a picture to swap it for a free online one!")
        return item
    FLEX_PRESETS = [["Stack", "Cards one under another", "stack", {"dir": "column", "wrap": "nowrap", "justify": "flex-start", "align": "stretch", "gap": 20}, 0], ["Row", "Cards side by side", "row", {"dir": "row", "wrap": "nowrap", "justify": "flex-start", "align": "stretch", "gap": 20}, 0], ["Wrap", "A row that wraps onto new lines", "wrap", {"dir": "row", "wrap": "wrap", "justify": "flex-start", "align": "stretch", "gap": 20}, 0], ["2 Columns", "Every card half the width", "c2", {"dir": "row", "wrap": "wrap", "justify": "flex-start", "align": "stretch", "gap": 20}, 2], ["3 Columns", "Every card a third of the width", "c3", {"dir": "row", "wrap": "wrap", "justify": "flex-start", "align": "stretch", "gap": 20}, 3], ["4 Columns", "Every card a quarter of the width", "c4", {"dir": "row", "wrap": "wrap", "justify": "flex-start", "align": "stretch", "gap": 16}, 4], ["Centered", "Everything centered", "center", {"dir": "column", "wrap": "nowrap", "justify": "flex-start", "align": "center", "gap": 20}, 0], ["Spread", "Space between cards", "between", {"dir": "row", "wrap": "wrap", "justify": "space-between", "align": "center", "gap": 20}, 0]]
    def applyFlexPreset(pr):
        global pageFlex
        pageFlex = Object.assign({}, pageFlex, pr[3])
        n = pr[4]
        def each_x_2(x):
            if n:
                x.style = x.style or {}
                x.style.width = "calc((100% - " + (n - 1) * pr[3].gap + "px) / " + n + ")"
            elif x.style and regex(r"^calc\(", "").test(x.style.width or ""):
                del x.style.width
                if not Object.keys(x.style).length:
                    del x.style
        elementsList.forEach(each_x_2)
        renderDocument()
        OS.sync()
        OS.toast(pr[0] + ": " + pr[1] + "!")
    SPACE = [["None", "0"], ["Small", "8px"], ["Medium", "16px"], ["Large", "32px"], ["Extra large", "64px"]]
    def spaceMenu(key):
        def map_o_6(o):
            def run_26():
                setStyle(key, "" if o[1] == "0" else o[1])
            return {"label": o[0], "hint": o[1], "checked": styleOf(key) == o[1], "run": run_26}
        items = [{"header": "Margin (space outside)" if key == "margin" else "Padding (space inside)"}].concat(SPACE.map(map_o_6))
        if key == "margin":
            def run_27():
                setStyle("margin", "0 auto")
            items.push({"label": "Centered (auto)", "hint": "0 auto", "checked": styleOf("margin") == "0 auto", "run": run_27})
        else:
            def run_28():
                setStyle("padding", "16px 24px")
            items.push({"label": "Comfortable", "hint": "16px 24px", "checked": styleOf("padding") == "16px 24px", "run": run_28})
        items.push({"sep": True}, {"label": "Exact numbers…", "icon": "size", "run": advancedLayout})
        return items
    # Double-click a placeholder (or any picture inside a rich card) to swap it for a free online one!
    def on_dblclick(e):
        img = e.target.closest and e.target.closest(".wysiwyg-rich img")
        if not img or not window.RadiiImages:
            return
        e.preventDefault()
        host = img.closest(".wysiwyg-rich")
        def on_pick(r):
            img.src = r.url
            img.alt = r.alt
            img.removeAttribute("data-ph")
            img.title = r.credit
            if r.withCredit:
                small = document.createElement("p")
                small.style.cssText = "margin:4px 0 0;font-size:.7rem;color:#64748b"
                small.innerHTML = r.creditHtml
                def remove_2():
                    pass
                (img.parentNode.querySelector("p[style*=\"font-size:.7rem\"]") or {"remove": remove_2}).remove()
                img.after(small)
            host.dispatchEvent(Event("input", {"bubbles": True}))
        window.RadiiImages.open({"title": "Swap this picture", "accent": "#00a88f", "accent2": "#00D6B6", "glow": "rgba(0,214,182,.3)", "hotlink": True, "onPick": on_pick})
    page.addEventListener("dblclick", on_dblclick)
    # A fresh full-width line directly below the card you're on (never joins the flexed block above)!
    def lineBelow():
        it = addBlock("paragraph", "standard", "")
        it.style = Object.assign({}, it.style or {}, {"width": "100%"})
        if pageFlex.dir != "column" and pageFlex.wrap == "nowrap":
            pageFlex.wrap = "wrap"
        renderDocument()
        focusBlock(it.id)
        OS.toast("A new line below! It gets a full row of its own!")
        return it
    # ---------- Cards pane: see, reorder and size every card in one list ----------
    TYPE_ICON = {"heading": "font", "paragraph": "page", "rich": "notes", "button": "bubble", "image": "image", "card": "cards", "html": "code"}
    def cardLabel(it):
        t = String("Picture" if it.type == "image" else it.content or "").replace(regex(r"<[^>]*>", "g"), " ").replace(regex(r"\s+", "g"), " ").trim().split("|")[0]
        return t.slice(0, 30) if t else "(empty " + it.type + ")"
    pane = None
    def paneEnsure():
        if pane and pane.isConnected:
            return pane
        pane = document.createElement("div")
        pane.id = "om-pane"
        pane.innerHTML = "<div class=\"omp-head\"><b>Cards</b><span class=\"omp-sub\">Click to select, drag to reorder</span></div><div class=\"omp-list\"></div><div class=\"omp-foot\"></div>"
        const wrap = document.querySelector(".workspace-viewport-wrapper")
        wrap.insertBefore(pane, wrap.firstChild)
        list = pane.querySelector(".omp-list")
        def on_click_4(e):
            row = e.target.closest(".omp-item")
            if not row:
                return
            id = +row.dataset.id
            btn = e.target.closest("button[data-a]")
            if btn:
                curId = id
                a = btn.dataset.a
                if a == "up":
                    moveBlock(-1)
                elif a == "down":
                    moveBlock(1)
                elif a == "dup":
                    duplicateBlock()
                elif a == "del":
                    deleteBlock()
                return
            if e.target.closest("select"):
                return
            focusBlock(id, False)
        list.addEventListener("click", on_click_4)
        def on_change_3(e):
            sel = e.target.closest("select")
            row = e.target.closest(".omp-item")
            if not sel or not row:
                return
            def find_x(x):
                return x.id == +row.dataset.id
            it = elementsList.find(find_x)
            if not it:
                return
            it.style = it.style or {}
            if sel.value == "":
                del it.style.width
            else:
                it.style.width = sel.value
            if not Object.keys(it.style).length:
                del it.style
            renderDocument()
        list.addEventListener("change", on_change_3)
        dragId = None
        def on_dragstart(e):
            row = e.target.closest(".omp-item")
            if row:
                dragId = +row.dataset.id
                e.dataTransfer.effectAllowed = "move"
                try:
                    e.dataTransfer.setData("text/plain", "card")
                except Exception as x:
                    pass
        list.addEventListener("dragstart", on_dragstart)
        def on_dragover(e):
            if dragId == None:
                return
            e.preventDefault()
            row = e.target.closest(".omp-item")
            def call_fn_x_6(x):
                x.classList.remove("omp-over")
            [].forEach.call(list.querySelectorAll(".omp-over"), call_fn_x_6)
            if row:
                row.classList.add("omp-over")
        list.addEventListener("dragover", on_dragover)
        def on_drop(e):
            e.preventDefault()
            row = e.target.closest(".omp-item")
            if dragId == None or not row:
                dragId = None
                return
            def find_index_x_2(x):
                return x.id == dragId
            from_ = elementsList.findIndex(find_index_x_2)
            def find_index_x_3(x):
                return x.id == +row.dataset.id
            to = elementsList.findIndex(find_index_x_3)
            dragId = None
            if from_ == -1 or to == -1 or from_ == to:
                paneRefresh()
                return
            it = elementsList.splice(from_, 1)[0]
            elementsList.splice(to, 0, it)
            renderDocument()
            focusBlock(it.id, False)
        list.addEventListener("drop", on_drop)
        def on_dragend():
            dragId = None
            def call_fn_x_7(x):
                x.classList.remove("omp-over")
            [].forEach.call(list.querySelectorAll(".omp-over"), call_fn_x_7)
        list.addEventListener("dragend", on_dragend)
        return pane
    PANE_W = [["", "Auto"], ["100%", "100%"], ["75%", "75%"], ["50%", "50%"], ["33.33%", "1/3"], ["25%", "25%"]]
    def paneRefresh():
        if not prefs.pane:
            return
        paneEnsure()
        list = pane.querySelector(".omp-list")
        def map_it(it, i):
            w = it.style and it.style.width or ""
            def any_o(o):
                return o[0] == w
            known = PANE_W.some(any_o)
            def map_o_7(o):
                return "<option value=\"" + OS.esc(o[0]) + "\"" + (" selected" if o[0] == w else "") + ">" + OS.esc(o[1]) + "</option>"
            return "<div class=\"omp-item" + (" on" if it.id == curId else "") + "\" draggable=\"true\" data-id=\"" + it.id + "\"><span class=\"omp-ic\">" + OS.ico(TYPE_ICON[it.type] or "page") + "</span><span class=\"omp-t\"><b>" + (i + 1) + "</b> " + OS.esc(cardLabel(it)) + "</span>" + "<select title=\"Width\">" + PANE_W.concat([] if known else [[w, "Custom" if w.length > 12 else w]]).map(map_o_7).join("") + "</select>" + "<span class=\"omp-btns\"><button type=\"button\" data-a=\"up\" title=\"Move up\">▲</button><button type=\"button\" data-a=\"down\" title=\"Move down\">▼</button><button type=\"button\" data-a=\"dup\" title=\"Duplicate\">⧉</button><button type=\"button\" data-a=\"del\" title=\"Delete\">✕</button></span></div>"
        list.innerHTML = elementsList.map(map_it).join("")
        pane.querySelector(".omp-foot").innerHTML = elementsList.length + " card" + ("" if elementsList.length == 1 else "s") + " · <a href=\"#\" class=\"omp-add\">+ Line below</a>"
        add = pane.querySelector(".omp-add")
        if add:
            def onclick_2(e):
                e.preventDefault()
                lineBelow()
            add.onclick = onclick_2
    def setPane(on):
        prefs.pane = not not on
        savePrefs()
        document.body.classList.toggle("om-pane-on", not not on)
        if on:
            paneEnsure().hidden = False
            paneRefresh()
        elif pane:
            pane.hidden = True
        OS.sync()
        setTimeout(placeHandles, 0)
    # ---------- Size handles on the selected card ----------
    HN = [["nw", "nwse-resize"], ["n", "ns-resize"], ["ne", "nesw-resize"], ["e", "ew-resize"], ["se", "nwse-resize"], ["s", "ns-resize"], ["sw", "nesw-resize"], ["w", "ew-resize"]]
    hLayer = None
    hDrag = None
    hQueued = False
    gripDrag = None
    def sidesPx(v):
        def map_x_6(x):
            n = parseFloat(x)
            return Math.max(0, n) if isFinite(n) else 0
        return sides(v).map(map_x_6)
    def ensureHandles():
        if hLayer:
            return hLayer
        hLayer = document.createElement("div")
        hLayer.id = "om-h-layer"
        def each_h(h):
            d = document.createElement("div")
            d.className = "om-h"
            d.dataset.h = h[0]
            d.style.cursor = h[1]
            d.addEventListener("pointerdown", startHandle)
            hLayer.appendChild(d)
        HN.forEach(each_h)
        # Margin (outward, orange) and padding (inward, green): shaded bands with a grip on every side!
        def each_g(g):
            def each_sd(sd):
                band = document.createElement("div")
                band.className = "om-band om-band-" + g
                band.dataset.b = g + "-" + sd
                hLayer.insertBefore(band, hLayer.firstChild)
                gr = document.createElement("div")
                gr.className = "om-grip om-grip-" + g
                gr.dataset.g = g + "-" + sd
                gr.title = ("Margin " if g == "m" else "Padding ") + {"t": "top", "r": "right", "b": "bottom", "l": "left"}[sd] + " (drag; hold Shift for all sides)"
                gr.addEventListener("pointerdown", startGrip)
                hLayer.appendChild(gr)
            ["t", "r", "b", "l"].forEach(each_sd)
        ["m", "p"].forEach(each_g)
        tip = document.createElement("div")
        tip.className = "om-h-tip"
        tip.hidden = True
        hLayer.appendChild(tip)
        document.body.appendChild(hLayer)
        return hLayer
    def placeHandles():
        hQueued = False
        const b = blockEl(curId) if office() and curId != None else None
        if not b:
            if hLayer:
                hLayer.style.display = "none"
            return
        ensureHandles().style.display = "block"
        r = b.getBoundingClientRect()
        # Size handles sit just OUTSIDE the card so they never cover your text!
        o = 8
        pos = {"nw": [r.left - o, r.top - o], "n": [r.left + r.width / 2, r.top - o], "ne": [r.right + o, r.top - o], "e": [r.right + o, r.top + r.height / 2], "se": [r.right + o, r.bottom + o], "s": [r.left + r.width / 2, r.bottom + o], "sw": [r.left - o, r.bottom + o], "w": [r.left - o, r.top + r.height / 2]}
        def call_fn_d(d):
            q = pos[d.dataset.h]
            d.style.left = q[0] + "px"
            d.style.top = q[1] + "px"
        [].forEach.call(hLayer.querySelectorAll(".om-h"), call_fn_d)
        # The margin and padding bands are exactly as thick as the chosen numbers!
        it0 = curItem()
        k0 = r.width / b.offsetWidth if b.offsetWidth else 1
        def map_x_7(x):
            return x * k0
        m = (gripDrag.m if gripDrag else sidesPx(it0 and it0.style and it0.style.margin or "")).map(map_x_7)
        def map_x_8(x):
            return x * k0
        pd = (gripDrag.p if gripDrag else sidesPx(it0 and it0.style and it0.style.padding or "")).map(map_x_8)
        def put(key, x, y, w, h):
            e = hLayer.querySelector("[data-b=\"" + key + "\"]")
            e.style.cssText = "left:" + x + "px;top:" + y + "px;width:" + Math.max(0, w) + "px;height:" + Math.max(0, h) + "px"
        put("m-t", r.left - m[3], r.top - m[0], r.width + m[1] + m[3], m[0])
        put("m-b", r.left - m[3], r.bottom, r.width + m[1] + m[3], m[2])
        put("m-l", r.left - m[3], r.top, m[3], r.height)
        put("m-r", r.right, r.top, m[1], r.height)
        put("p-t", r.left, r.top, r.width, pd[0])
        put("p-b", r.left, r.bottom - pd[2], r.width, pd[2])
        put("p-l", r.left, r.top + pd[0], pd[3], r.height - pd[0] - pd[2])
        put("p-r", r.right - pd[1], r.top + pd[0], pd[1], r.height - pd[0] - pd[2])
        gp = {"m-t": [r.left + r.width * 0.25, r.top - m[0]], "m-b": [r.left + r.width * 0.25, r.bottom + m[2]], "m-l": [r.left - m[3], r.top + r.height * 0.25], "m-r": [r.right + m[1], r.top + r.height * 0.25], "p-t": [r.left + r.width * 0.75, r.top + pd[0]], "p-b": [r.left + r.width * 0.75, r.bottom - pd[2]], "p-l": [r.left + pd[3], r.top + r.height * 0.75], "p-r": [r.right - pd[1], r.top + r.height * 0.75]}
        # Margin + padding guides are opt-in (Layout > Spacing Guides): grips on top of the text got in the way!
        showSpacing = not not (prefs.spacing or gripDrag)
        def call_fn_g(g):
            g.style.display = "" if showSpacing else "none"
        [].forEach.call(hLayer.querySelectorAll(".om-grip, .om-band"), call_fn_g)
        def call_fn_g_2(g):
            q = gp[g.dataset.g]
            g.style.left = q[0] + "px"
            g.style.top = q[1] + "px"
        [].forEach.call(hLayer.querySelectorAll(".om-grip"), call_fn_g_2)
        tip = hLayer.querySelector(".om-h-tip")
        if hDrag or gripDrag:
            tip.hidden = False
            tip.textContent = hDrag.label or "" if hDrag else gripDrag.label
            tip.style.left = r.left + r.width / 2 + "px"
            tip.style.top = r.bottom + (m[2] or 0) + 12 + "px"
        else:
            tip.hidden = True
    # Drag a margin (outward) or padding (inward) grip: only that side changes, Shift changes all four!
    def startGrip(e):
        it = curItem()
        const b = blockEl(curId)
        if not it or not b:
            return
        e.preventDefault()
        e.stopPropagation()
        parts = e.target.dataset.g.split("-")
        st = it.style or {}
        gripDrag = {"g": parts[0], "s": {"t": 0, "r": 1, "b": 2, "l": 3}[parts[1]], "x": e.clientX, "y": e.clientY, "k": b.getBoundingClientRect().width / b.offsetWidth if b.offsetWidth else 1, "m": sidesPx(st.margin), "p": sidesPx(st.padding), "m0": sidesPx(st.margin), "p0": sidesPx(st.padding), "b": b, "it": it, "label": ""}
        e.target.setPointerCapture and e.target.setPointerCapture(e.pointerId)
        document.addEventListener("pointermove", moveGrip)
        document.addEventListener("pointerup", endGrip, {"once": True})
    def moveGrip(e):
        d = gripDrag
        if not d:
            return
        dx = (e.clientX - d.x) / d.k
        dy = (e.clientY - d.y) / d.k
        raw = [-dy, dx, dy, -dx][d.s] if d.g == "m" else [dy, -dx, -dy, dx][d.s]
        arr = d.m if d.g == "m" else d.p
        base = d.m0 if d.g == "m" else d.p0
        v = Math.max(0, Math.min(400, Math.round(base[d.s] + raw)))
        if e.shiftKey:
            for i in range(4):
                arr[i] = v
        else:
            for i in range(4):
                arr[i] = base[i]
            arr[d.s] = v
        def map_x_9(x):
            return x + "px"
        d.b.style["margin" if d.g == "m" else "padding"] = arr.map(map_x_9).join(" ")
        d.label = ("margin " if d.g == "m" else "padding ") + ("all sides" if e.shiftKey else ["top", "right", "bottom", "left"][d.s]) + " " + v + "px"
        placeHandles()
    def endGrip():
        document.removeEventListener("pointermove", moveGrip)
        d = gripDrag
        gripDrag = None
        if d:
            st = (d.it.style := d.it.style or {})
            def fn_arr(arr):
                def all_x_2(x):
                    return x == 0
                def map_x_10(x):
                    return x + "px"
                return "" if arr.every(all_x_2) else arr.map(map_x_10).join(" ")
            out = fn_arr
            mm = out(d.m)
            pp = out(d.p)
            if mm:
                st.margin = mm
            else:
                del st.margin
            if pp:
                st.padding = pp
            else:
                del st.padding
            if not Object.keys(st).length:
                del d.it.style
            saveDoc()
            paneRefresh()
        placeHandles()
        OS.sync()
    def soonHandles():
        if not hQueued:
            hQueued = True
            requestAnimationFrame(placeHandles)
    def startHandle(e):
        const b = blockEl(curId)
        it = curItem()
        if not b or not it:
            return
        e.preventDefault()
        e.stopPropagation()
        cs = getComputedStyle(page)
        pw = page.clientWidth - parseFloat(cs.paddingLeft) - parseFloat(cs.paddingRight)
        r = b.getBoundingClientRect()
        k = r.width / b.offsetWidth if b.offsetWidth else 1
        hDrag = {"h": e.target.dataset.h, "x": e.clientX, "y": e.clientY, "w": b.offsetWidth, "hh": b.offsetHeight, "pw": pw, "k": k or 1, "b": b, "it": it, "label": ""}
        e.target.setPointerCapture and e.target.setPointerCapture(e.pointerId)
        document.addEventListener("pointermove", moveHandle)
        document.addEventListener("pointerup", endHandle, {"once": True})
    def moveHandle(e):
        if not hDrag:
            return
        d = hDrag
        h = d.h
        dx = (e.clientX - d.x) / d.k
        dy = (e.clientY - d.y) / d.k
        label = ""
        if regex(r"e|w", "").test(h):
            w = Math.max(40, d.w + (-dx if regex(r"w", "").test(h) else dx))
            if e.altKey:
                w = Math.round(w)
                d.b.style.width = w + "px"
                label = w + "px"
            else:
                pct = Math.max(5, Math.min(100, Math.round(w / d.pw * 100)))
                d.b.style.width = pct + "%"
                label = pct + "%"
        if regex(r"n|s", "").test(h):
            hh = Math.max(30, Math.round(d.hh + (-dy if regex(r"n", "").test(h) else dy)))
            d.b.style.height = hh + "px"
            label += (" × " if label else "") + hh + "px"
        d.label = label + ("  (hold Alt for px)" if regex(r"e|w", "").test(h) else "")
        placeHandles()
    def endHandle():
        document.removeEventListener("pointermove", moveHandle)
        d = hDrag
        hDrag = None
        if d:
            st = (d.it.style := d.it.style or {})
            if d.b.style.width:
                st.width = d.b.style.width
            if d.b.style.height:
                st.height = d.b.style.height
            saveDoc()
            paneRefresh()
        placeHandles()
        OS.sync()
    document.addEventListener("scroll", soonHandles, True)
    window.addEventListener("resize", soonHandles)
    MutationObserver(soonHandles).observe(page, {"childList": True, "subtree": True, "attributes": True, "attributeFilter": ["style", "class"]})
    origRender = window.renderDocument
    @function
    def render_document():
        r = origRender.apply(this, arguments)
        paneRefresh()
        soonHandles()
        return r
    window.renderDocument = render_document
    def on_mousedown_3():
        def later_3():
            paneRefresh()
            soonHandles()
        setTimeout(later_3, 0)
    page.addEventListener("mousedown", on_mousedown_3)
    def on_focusin_2():
        def later_4():
            paneRefresh()
            soonHandles()
        setTimeout(later_4, 0)
    page.addEventListener("focusin", on_focusin_2)
    # OpenDB Images: free CC0 pictures from OpenDB, linked straight from it!
    def onlinePicture():
        if not window.RadiiImages:
            return
        def on_pick_2(r):
            img = addBlock("image", "hero", r.url)
            if r.withCredit:
                c = addBlock("paragraph", "standard", "<span style=\"font-size:.75rem;color:#64748b\">" + r.creditHtml + "</span>")
            OS.toast("Picture added with its source line!" if r.withCredit else "Picture added!")
        window.RadiiImages.open({"title": "OpenDB Images", "accent": "#00a88f", "accent2": "#00D6B6", "glow": "rgba(0,214,182,.3)", "hotlink": True, "onPick": on_pick_2})
    window.openOnlinePictures = onlinePicture
    def run_29():
        addBlock("heading", "h2")
    def menu_2():
        return cardMenu("heading")
    def run_30():
        addBlock("paragraph", "standard")
    def menu_3():
        return cardMenu("paragraph")
    def run_31():
        addBlock("rich", "", "")
    def run_32():
        addBlock("button", "primary")
    def menu_4():
        return cardMenu("button")
    def menu_5():
        return cardMenu("image")
    def run_33():
        addBlock("card", "border")
    def menu_6():
        return cardMenu("card")
    def run_34():
        addBlock("html", "", "<div style=\"padding:20px;border-radius:12px;background:#f1f5f9\">Hello from your own HTML!</div>")
    CARDS_GROUP = {"label": "Cards", "items": [{"big": True, "icon": "font", "label": "Heading", "run": run_29, "menu": menu_2}, {"big": True, "icon": "page", "label": "Text", "run": run_30, "menu": menu_3}, {"big": True, "icon": "notes", "label": "Rich\nText", "title": "A free-form Keydown card (tags, skills, chips)!", "run": run_31}, {"stack": [{"sm": True, "icon": "bubble", "label": "Button", "run": run_32, "menu": menu_4}, {"sm": True, "icon": "image", "label": "Picture", "run": insertImage, "menu": menu_5}, {"sm": True, "icon": "cards", "label": "Feature Card", "run": run_33, "menu": menu_6}]}, {"big": True, "icon": "search", "label": "OpenDB\nImages", "title": "Pick a free CC0 picture from OpenDB!", "run": onlinePicture}, {"big": True, "icon": "code", "label": "HTML\nBlock", "title": "Your own HTML, with a live preview!", "run": run_34}]}
    def run_35():
        OS.toast("Use ⌘V (Ctrl+V) to paste!")
    def run_36():
        exec("cut")
    def run_37():
        exec("copy")
    def run_38():
        exec("removeFormat")
    def run_39():
        exec("bold")
    def checked_4():
        return inTag("b, strong")
    def run_40():
        exec("italic")
    def checked_5():
        return inTag("i, em")
    def run_41():
        exec("underline")
    def checked_6():
        return inTag("u")
    def run_42():
        exec("strikethrough")
    def checked_7():
        return inTag("s, strike, del")
    def run_43():
        wrapTag("code")
    def checked_8():
        return inTag("code")
    def menu_7():
        return chipMenu("Gel Orbs", ORBS, 4)
        return chipMenu("Gel Orbs", ORBS.concat(BEACONS), 4)
    def menu_8():
        return chipMenu("Gel Bubbles", BUBBLES, 4)
    def menu_9():
        return chipMenu("Bubble Chip Cousins", BUBBLE_COUSINS, 4)
    def menu_10():
        return chipMenu("Tag Chips", TAGCHIPS, 4)
    def menu_11():
        return chipMenu("Keydown Effects", EFFECTS, 4)
    def menu_12():
        return chipMenu("Pastels, Pills & Badges", PASTELS, 5)
    def menu_13():
        def map_g(g):
            return {"label": g.label, "checked": g.active(), "run": g.run}
        return [{"header": "Card Styles"}].concat(cardsGallery.map(map_g))
    def run_44():
        skill("us")
    def menu_14():
        def run_45():
            skill("uni")
        def run_46():
            skill("cc")
        def run_47():
            skill("us")
        return [{"label": "Uni-Chip", "icon": "palette", "run": run_45}, {"label": "Custom Chip", "icon": "bubble", "run": run_46}, {"label": "Unique Styles", "icon": "sparkle", "run": run_47}]
    def run_48():
        moveBlock(-1)
    def run_49():
        moveBlock(1)
    def map_c_10(c, i):
        def run_50():
            insertContentBlock(i)
        return {"label": c[0], "title": c[1], "preview": dia(c[3]), "run": run_50}
    def run_51():
        skill("uni")
    def run_52():
        skill("cc")
    def run_53():
        skill("us")
    def menu_15():
        def map_m(m):
            def run_54():
                blockMacro(m[0])
            return {"label": m[1], "hint": m[0], "run": run_54}
        return MACROS.map(map_m)
    def custom_2(c):
        c.className += " om-accents"
        def each_a_3(a):
            const b = document.createElement("button")
            b.type = "button"
            b.title = a
            b.style.background = a
            def on_click_5():
                setAccent(a)
            b.addEventListener("click", on_click_5)
            c.appendChild(b)
        ACCENTS.forEach(each_a_3)
    def run_55():
        i = document.getElementById("accent-color")
        if i:
            i.click()
    def set_2(v):
        updateCanvasWidth(v)
    def run_56():
        def then_v_4(v):
            if v:
                setTitle(v)
                OS.rebuild()
        OS.prompt("Page Title", "Title (used for the export too):", docTitle(), "Rename").then(then_v_4)
    def map_pr(pr):
        def run_57():
            applyFlexPreset(pr)
        def active_8():
            return pr[4] == 0 and pageFlex.dir == pr[3].dir and pageFlex.wrap == pr[3].wrap and pageFlex.justify == pr[3].justify and pageFlex.align == pr[3].align
        return {"label": pr[0], "title": pr[1], "preview": dia(pr[2]), "run": run_57, "active": active_8}
    def get_2():
        return pageFlex.dir
    def set_3(v):
        setFlex("dir", v)
    def get_3():
        return pageFlex.wrap
    def set_4(v):
        setFlex("wrap", v)
    def get_4():
        return parseInt(pageFlex.gap, 10) or 0
    def set_5(v):
        setFlex("gap", v)
    def get_5():
        return pageFlex.justify
    def set_6(v):
        setFlex("justify", v)
    def get_6():
        return pageFlex.align
    def set_7(v):
        setFlex("align", v)
    def run_58():
        setPane(not prefs.pane)
    def checked_9():
        return prefs.pane
    def menu_16():
        return spaceMenu("margin")
    def menu_17():
        return spaceMenu("padding")
    def run_59():
        prefs.spacing = not prefs.spacing
        savePrefs()
        placeHandles()
        OS.sync()
    def checked_10():
        return prefs.spacing
    def get_7():
        return styleOf("width")
    def set_8(v):
        setStyle("width", v)
    def get_8():
        return styleOf("height")
    def set_9(v):
        setStyle("height", v)
    def get_9():
        return styleOf("fontSize")
    def set_10(v):
        setStyle("fontSize", v)
    def get_10():
        return styleOf("lineHeight")
    def set_11(v):
        setStyle("lineHeight", v)
    def run_60():
        addBlock("html", "", "<div style=\"padding:20px;border-radius:12px;background:#f1f5f9\">Hello from your own HTML!</div>")
    def run_61():
        codeDialog("css")
    def run_62():
        codeDialog("js")
    def run_63():
        codeDialog("head")
    def menu_18():
        def map_z(z):
            def run_64():
                setZoom(z / 100)
            return {"label": z + "%", "checked": Math.round(prefs.zoom * 100) == z, "run": run_64}
        return [50, 75, 90, 100, 125, 150].map(map_z)
    def run_65():
        setZoom(1)
    def get_11():
        return prefs.outlines
    def set_12(v):
        prefs.outlines = v
        savePrefs()
        applyView()
    def get_12():
        return prefs.pane
    def set_13(v):
        setPane(v)
    def menu_19():
        def run_66():
            OS.setLayout("office")
        def run_67():
            OS.setLayout("classic")
        return [{"label": "Sway", "checked": True, "icon": "layout", "run": run_66}, {"label": "Omicron Classic", "icon": "sparkle", "run": run_67}]
    def run_68():
        if window.BitLang:
            BitLang.openDocs()
    tabs = [{"id": "home", "label": "Home", "groups": [{"label": "Clipboard", "items": [{"big": True, "icon": "paste", "label": "Paste", "run": run_35}, {"stack": [{"sm": True, "icon": "cut", "label": "Cut", "run": run_36}, {"sm": True, "icon": "copy", "label": "Copy", "run": run_37}, {"sm": True, "icon": "clearFormat", "label": "Clear Formatting", "run": run_38}]}]}, {"label": "Font", "items": [{"rows": [[{"glyph": "B", "glyphCls": "b", "title": "Bold", "kbd": "⌘B", "run": run_39, "checked": checked_4}, {"glyph": "I", "glyphCls": "it", "title": "Italic", "kbd": "⌘I", "run": run_40, "checked": checked_5}, {"glyph": "U", "glyphCls": "u", "title": "Underline", "kbd": "⌘U", "run": run_41, "checked": checked_6}, {"glyph": "ab", "glyphCls": "s", "title": "Strikethrough", "run": run_42, "checked": checked_7}, {"icon": "code", "title": "Inline Code", "run": run_43, "checked": checked_8}], [{"icon": "highlighter", "title": "Highlighter (Annotate styles: highlight, underline, strike, box, halo, corner brackets, spotlight)", "menu": highlightMenu}, {"icon": "orb", "title": "Gel Orbs", "menu": menu_7}, {"icon": "bubble", "title": "Gel Bubbles", "menu": menu_8}, {"icon": "bubble", "title": "Bubble Cousins (Ticket, Arrow, Dogear, Keycap)", "menu": menu_9}, {"icon": "tag", "title": "Tag Chips", "menu": menu_10}, {"icon": "sparkle", "title": "Effects", "menu": menu_11}, {"icon": "droplets", "title": "Pastels, Pills & Badges", "menu": menu_12}]]}]}, {"label": "Card Styles", "items": [{"gallery": True, "cls": "om-card-gal", "items": cardsGallery, "menu": menu_13}]}, {"label": "Keydown", "items": [{"big": True, "icon": "store", "label": "Style\nPacks", "title": "Every Keydown style pack!", "menu": marketMenu}, {"big": True, "icon": "palette", "label": "Skills", "title": "Uni-Chip, Custom Chip and 4050 Unique Styles!", "run": run_44, "menu": menu_14}]}, {"label": "Arrange", "items": [{"stack": [{"sm": True, "icon": "arrowUp", "label": "Move Up", "run": run_48}, {"sm": True, "icon": "arrowDown", "label": "Move Down", "run": run_49}, {"sm": True, "icon": "duplicate", "label": "Duplicate", "run": duplicateBlock}]}, {"big": True, "icon": "trash", "label": "Delete\nCard", "run": deleteBlock}]}]}, {"id": "insert", "label": "Insert", "groups": [CARDS_GROUP, {"label": "Content Blocks", "items": [{"gallery": True, "cls": "om-cb-gal", "items": CONTENT_BLOCKS.map(map_c_10)}]}, {"label": "Bitbook", "items": [{"big": True, "icon": "notebook", "label": "Bitbook\nNote", "title": "Insert a .kn note as a paragraph (tags + skills included)!", "run": importBitbook}]}, {"label": "Tags", "items": [{"gallery": True, "cls": "bb-tag-gal", "items": tagGallery}]}, {"label": "Skills", "items": [{"big": True, "icon": "palette", "label": "Uni-Chip", "run": run_51}, {"big": True, "icon": "bubble", "label": "Custom\nChip", "run": run_52}, {"big": True, "icon": "sparkle", "label": "Unique\nStyles", "run": run_53}]}, {"label": "Keydown Blocks", "items": [{"big": True, "icon": "shapes", "label": "Blocks", "menu": menu_15}]}]}, {"id": "design", "label": "Design", "groups": [{"label": "Accent", "items": [{"custom": custom_2}, {"big": True, "icon": "palette", "label": "Custom\nColor", "run": run_55}]}, {"label": "Page", "items": [{"select": True, "title": "Page Width", "width": 190, "options": WIDTHS, "get": currentWidth, "set": set_2}]}, {"label": "Page Title", "items": [{"big": True, "icon": "textbox", "label": "Rename", "run": run_56}]}]}, {"id": "layout", "label": "Layout", "groups": [{"label": "Page Layout", "items": [{"gallery": True, "cls": "om-fx-gal", "items": FLEX_PRESETS.map(map_pr)}]}, {"label": "Fine-tune Flexbox", "items": [{"rows": [[{"select": True, "title": "Direction", "width": 110, "options": [["column", "Column ↓"], ["row", "Row →"], ["column-reverse", "Column ↑"], ["row-reverse", "Row ←"]], "get": get_2, "set": set_3}, {"select": True, "title": "Wrap", "width": 92, "options": [["nowrap", "No wrap"], ["wrap", "Wrap"]], "get": get_3, "set": set_4}, {"number": True, "title": "Gap (px)", "width": 46, "min": 0, "max": 200, "get": get_4, "set": set_5}], [{"select": True, "title": "Justify content", "width": 128, "options": [["flex-start", "Start"], ["center", "Center"], ["flex-end", "End"], ["space-between", "Space between"], ["space-around", "Space around"], ["space-evenly", "Space evenly"]], "get": get_5, "set": set_6}, {"select": True, "title": "Align items", "width": 108, "options": [["stretch", "Stretch"], ["flex-start", "Top"], ["center", "Middle"], ["flex-end", "Bottom"], ["baseline", "Baseline"]], "get": get_6, "set": set_7}]]}]}, {"label": "Manage", "items": [{"big": True, "icon": "navPane", "label": "Cards\nList", "title": "A list of every card: select, reorder, resize", "run": run_58, "checked": checked_9}, {"big": True, "icon": "plus", "label": "Line\nBelow", "title": "A new full-width line under this card (it never joins a flexed row)", "run": lineBelow}]}, {"label": "Card Spacing", "items": [{"big": True, "icon": "margins", "label": "Margin", "title": "Space OUTSIDE the card", "menu": menu_16}, {"big": True, "icon": "pageColor", "label": "Padding", "title": "Space INSIDE the card", "menu": menu_17}, {"big": True, "icon": "size", "label": "Box &\nSize…", "title": "Margin, padding and size on one picture", "run": advancedLayout}, {"big": True, "icon": "ruler", "label": "Spacing\nGuides", "title": "Show the orange margin and green padding bands with drag grips", "run": run_59, "checked": checked_10}]}, {"label": "Card Align", "items": [{"rows": [[alignBtn("aLeft", "Text: left", "left"), alignBtn("aCenter", "Text: center", "center"), alignBtn("aRight", "Text: right", "right"), alignBtn("aJustify", "Text: justify", "justify")], [blockBtn("aLeft", "Card: left side", "left"), blockBtn("aCenter", "Card: centered", "center"), blockBtn("aRight", "Card: right side", "right")]]}]}, {"label": "Card Size", "items": [{"rows": [[{"select": True, "title": "Width", "width": 92, "options": WIDTHS_CARD, "get": get_7, "set": set_8}, {"select": True, "title": "Height", "width": 108, "options": HEIGHTS_CARD, "get": get_8, "set": set_9}], [{"select": True, "title": "Font size", "width": 92, "options": FONT_S, "get": get_9, "set": set_10}, {"select": True, "title": "Line height", "width": 108, "options": LINE_H, "get": get_10, "set": set_11}]]}]}]}, {"id": "code", "label": "Code", "groups": [{"label": "Insert", "items": [{"big": True, "icon": "code", "label": "HTML\nBlock", "title": "Your own HTML, with a live preview!", "run": run_60}]}, {"label": "Page Code", "items": [{"big": True, "icon": "css", "label": "CSS", "title": "Styles for the whole page", "run": run_61}, {"big": True, "icon": "js", "label": "JavaScript", "title": "Script for the exported page", "run": run_62}, {"big": True, "icon": "web", "label": "Head\nHTML", "title": "Extra tags for <head>", "run": run_63}]}, {"label": "Run", "items": [{"big": True, "icon": "eye", "label": "Preview\nPage", "title": "Run the page with your CSS and JavaScript", "run": previewPage}]}]}, {"id": "view", "label": "View", "groups": [{"label": "Zoom", "items": [{"big": True, "icon": "zoom", "label": "Zoom", "menu": menu_18}, {"big": True, "glyph": "100", "label": "100%", "run": run_65}]}, {"label": "Show", "items": [{"stack": [{"check": True, "label": "Card Outlines", "get": get_11, "set": set_12}, {"check": True, "label": "Cards List", "get": get_12, "set": set_13}]}]}, {"label": "Preview", "items": [{"big": True, "icon": "eye", "label": "Preview\nPage", "title": "Open the exported page in a new tab!", "run": previewPage}]}, {"label": "Layout", "items": [{"big": True, "icon": "layout", "label": "Layout", "menu": menu_19}]}]}, {"id": "help", "label": "Help", "groups": [{"label": "Help", "items": [{"big": True, "icon": "keyboard", "label": "Keydown\nCheat Sheet", "run": cheatSheet}]}, {"label": "BitLang", "items": [{"big": True, "icon": "code", "label": "BitLang\nGuide", "run": run_68}]}]}]
    def wrapTag(t):
        host = caretHost()
        if not host:
            return
        s = window.getSelection()
        r = s.getRangeAt(0)
        n = document.createElement(t)
        if r.collapsed:
            n.textContent = "code"
        else:
            n.appendChild(r.extractContents())
        r.insertNode(n)
        c = document.createRange()
        c.setStartAfter(n)
        s.removeAllRanges()
        s.addRange(c)
        changed(host)
    def previewPage():
        def then_css_4(css):
            w = window.open("", "_blank")
            if not w:
                OS.toast("Allow pop-ups to preview!")
                return
            w.document.open()
            w.document.write(pageHTML(css))
            w.document.close()
        def on_error_6():
            OS.toast("Could not read Style.css!")
        loadStyleCss().then(then_css_4).catch(on_error_6)
    def cheatSheet():
        rows = [["=Y=text=Y=", "Yellow gel orb (R, G, C, B, V, P, O, MG, LM, AQ, SL too)"], ["#C#text#", "Cyan gel bubble"], ["!#A#text#", "Aqua tag chip"], ["**text**", "Bold"], ["*text*", "Italic"], ["`code`", "Inline code"], ["~W~text~W~", "Kinetic wave"], ["~M~text~M~", "Mirrored text"], ["::aqua", "Aqua box (then Space)"], ["::console", "Debug console"], ["::foldout", "Foldout panel"]]
        def each_d(d):
            rows.push([d.open + "text" + d.close, "Style pack: " + d.className.replace(regex(r"^mkt-", ""), "")])
        (window.OMICRON_EXTRA_DEFS or []).slice(0, 400).forEach(each_d)
        box = document.createElement("div")
        box.className = "om-cheat"
        def map_r(r):
            return "<tr><td><code>" + OS.esc(r[0]) + "</code></td><td>" + OS.esc(r[1]) + "</td></tr>"
        box.innerHTML = "<p class=\"os-dlg-text\">Type a trigger in any card, then press Space!</p><table>" + rows.map(map_r).join("") + "</table>"
        OS.dialog("Keydown Cheat Sheet", box, [{"label": "Done", "primary": True, "value": True}])
    # ---------- Boot ----------
    def editor_2():
        return page
    def rename_2(name):
        setTitle(name)
    def run_69():
        exec("undo")
    def run_70():
        exec("redo")
    def status_2():
        s = stats()
        i = curIndex()
        return [("" if i == -1 else "Card <b>" + (i + 1) + "</b> of ") + "<b>" + s.blocks + "</b> card" + ("" if s.blocks == 1 else "s"), "<b>" + s.words.toLocaleString() + "</b> word" + ("" if s.words == 1 else "s"), "Width <b>" + OS.esc(currentWidth()) + "</b>"]
    def get_13():
        return prefs.zoom
    def search_extra(q):
        out = []
        def each_p_4(p):
            if p.name.toLowerCase().indexOf(q) != -1:
                def run_71():
                    marketPack(p)
                out.push({"label": "Style pack: " + p.name, "icon": "store", "where": "Keydown", "it": {"run": run_71}})
        MKT.forEach(each_p_4)
        return out.slice(0, 6)
    def on_layout():
        applyView()
    OS.init({"app": "Omicron", "officeName": "Sway", "kind": "word", "key": "omicron", "icon": LOGO, "officeHint": "A teal ribbon with cards, styles, tags and skills, and a File screen with a website ZIP export, like Sway!", "classicHint": "The original Omicron: a dark glass sidebar and gel dropdowns!", "classicToast": "Omicron Classic: dark glass and gel!", "nova": True, "theme": {"accent": "#00D6B6", "accent-d": "#00a88f", "accent-l": "#ccfbf1", "title": "#00a88f", "gel1": "#00D6B6", "gel2": "#00a88f", "gel-border": "#7effeb", "gel-glow": "rgba(0, 214, 182, 0.5)", "glow": "rgba(204, 251, 241, 0.9)", "thumb-bg": "#0f172a"}, "editor": editor_2, "keepSelection": True, "title": docTitle, "rename": rename_2, "qat": [{"icon": "save", "title": "Save a copy (.omicron.json)", "run": saveProject}, {"icon": "undo", "title": "Undo (⌘Z)", "run": run_69}, {"icon": "redo", "title": "Redo (⌘⇧Z)", "run": run_70}, {"icon": "web", "title": "Export website ZIP", "run": exportZip}], "tabs": tabs, "backstage": backstage, "settings": settingsExtra, "status": status_2, "zoom": {"get": get_13, "set": setZoom, "min": 50, "max": 200}, "searchExtra": search_extra, "onLayout": on_layout})
    # Omicron Classic gets a Layout button (with the layout cards) too!
    foot = document.querySelector(".aero-sidebar .sidebar-footer-controls")
    if foot:
        b = document.createElement("button")
        b.type = "button"
        b.className = "sidebar-action-btn om-classic-layout"
        b.textContent = "🧩 Layout & Settings"
        def on_click_6():
            box = document.createElement("div")
            box.innerHTML = "<p class=\"os-dlg-text\">Pick a layout! Your page stays exactly the same!</p>"
            box.appendChild(OS.layoutCards())
            OS.dialog("Layout — Sway or Omicron Classic", box, [{"label": "Done", "primary": True, "value": True}], {"cls": "om-layout-dlg"})
            setTimeout(OS.syncLayoutCards, 0)
        b.addEventListener("click", on_click_6)
        foot.insertBefore(b, foot.firstChild)
    # Keep ribbon state + the status bar fresh while typing!
    def on_input_4():
        OS.sync()
    page.addEventListener("input", on_input_4)
    accentInput = document.getElementById("accent-color")
    if accentInput:
        def on_input_5():
            updateAccent(accentInput.value)
        accentInput.addEventListener("input", on_input_5)
    applyView()
    if prefs.pane:
        setPane(True)
    soonHandles()
    window.OmicronSway = {"prefs": prefs, "addBlock": addBlock, "importBitbook": importBitbook, "exportZip": exportZip, "buildZip": buildZip, "pageHTML": pageHTML, "parseKn": parseKn, "skill": skill, "tag": tag, "wrap": wrap, "focusBlock": focusBlock, "docTitle": docTitle, "setTitle": setTitle, "setAccent": setAccent}
fn_qc4m()
# Programs pasted/imported/co-edited into cards come alive too!
def fn_qc4m_2():
    page = document.getElementById("wysiwyg-page")
    if not page or not window.BitLang or not window.MutationObserver:
        return
    def fn_9():
        BitLang.hydrate(page)
    MutationObserver(fn_9).observe(page, {"childList": True, "subtree": True})
fn_qc4m_2()
