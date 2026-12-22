# radix: js
# Flowbin Keydown editor kit (Unlicense / CC0): syntax highlighting under a textarea, a Keydown toolbar and the Chips picker.
# The Chips picker shows every Keydown chip style as a round chip with the letter A, grouped in many categories; clicking a circle shows the SAME style
# in other colors, and clicking a color writes the chip into the text. Styles come from kdcatalog.js (made from Keydown.guide()).
def _cbevmb_1(root):
    js("'use strict'")
    FB = root.Flowbin
    UI = FB.ui
    h = UI.h
    ico = UI.ico
    js(r"""const K = FB.kdUI = {};""")
    declare K
    # ---------- syntax highlighting: a colored copy sits under a see-through textarea ----------
    def _cbevmb_2(ta, cls):
        wrap = h("div", {"class": "kdhlwrap" + ((" " + cls) if cls else "")})
        pre = h("pre", {"class": "kdhl", "aria-hidden": "true"})
        busy = False
        @arrow
        def _cbevmb_3():
            if busy:
                return
            busy = True
            @arrow
            def _cbevmb_4():
                busy = False
                try:
                    pre.innerHTML = (FB.kdhl.highlight(ta.value) if FB.kdhl else String(ta.value).replace(regex("[&<>]", "g"), lambda c: {"&": "&amp;", "<": "&lt;", ">": "&gt;"}[c])) + "\n"
                except Exception as e:
                    pre.textContent = ta.value + "\n"
                pre.style.height = ta.offsetHeight + "px"
            requestAnimationFrame(_cbevmb_4)
        paint = _cbevmb_3
        d = Object.getOwnPropertyDescriptor(HTMLTextAreaElement.prototype, "value")
        def _cbevmb_5():
            return d.get.call(ta)
        def _cbevmb_6(v):
            d.set.call(ta, v)
            paint()
        Object.defineProperty(ta, "value", {"get": _cbevmb_5, "set": _cbevmb_6, "configurable": True})
        ta.classList.add("kdhlta")
        ta.addEventListener("input", paint)
        new ResizeObserver(paint).observe(ta)
        wrap.append(pre, ta)
        paint()
        wrap.repaint = paint
        return wrap
    K.highlight = _cbevmb_2
    # ---------- the catalog of chip styles ----------
    # rainbow order for the color variations of one style
    RAINBOW = {"R": 0, "RD": 0, "O": 1, "OR": 1, "GL": 2, "AM": 2, "Y": 3, "L": 4, "LM": 4, "G": 5, "TU": 6, "T": 7, "AQ": 7.5, "C": 8, "SK": 8.5, "B": 9, "I": 10, "V": 10.5, "P": 11, "PR": 11, "K": 12, "PK": 12, "M": 13, "MG": 13, "W": 20, "SL": 21, "S": 21, "F": 22, "FG": 22, "D": 23, "BK": 24}
    BADGE_RAINBOW = ["red", "orange", "yellow", "lime", "green", "teal", "sky", "blue", "indigo", "purple", "pink", "gray"]
    @arrow
    def _cbevmb_7(code):
        m = regex("[A-Z]{1,2}", "").exec(code.replace(regex("text", ""), ""))
        return RAINBOW[m[0]] if (m and (RAINBOW[m[0]] != None)) else None
    colorRank = _cbevmb_7
    @arrow
    def _cbevmb_8(codes):
        if codes.length < 6:
            return codes
        r = codes.map(lambda c: colorRank(c))
        if r.filter(lambda x: x != None).length < (codes.length * 0.6):
            return codes
        return codes.map(lambda c, i: [c, 99 if (r[i] == None) else r[i], i]).sort(lambda a, b: (a[1] - b[1]) or (a[2] - b[2])).map(lambda x: x[0])
    rainbow = _cbevmb_8
    BADGE_COLORS = ["blue", "sky", "teal", "green", "lime", "yellow", "orange", "red", "pink", "purple", "indigo", "gray"]
    BADGE_STYLES = ["soft", "solid", "outline", "dashed", "pill", "square", "tag", "glow", "gradient", "glass", "dot"]
    cats = None
    CORE = ["Bubble Chips", "Aero Chips", "Gel Orbs", "Gel Highlights", "Gel Boxes", "Jelly Chips", "Gel Flags", "Gel Tabs", "Gel Drops", "Gel Labels", "Gel Tickets", "Gel Speech", "Gel Keycaps", "Gel Dogears", "Gel Underlines", "Gel Strikes", "Corner Brackets", "Gel Selects", "Color Inks", "Double Marker Chips", "Gel Flow", "Squiggle Mark Chips"]
    CORE_NAMES = {"Bubble Chips": "Bubble chip", "Aero Chips": "Aero chip", "Gel Orbs": "Gel orb", "Gel Highlights": "Gel highlight", "Gel Boxes": "Gel box", "Jelly Chips": "Jelly chip", "Gel Flags": "Gel flag", "Gel Tabs": "Gel tab", "Gel Drops": "Gel drop", "Gel Labels": "Gel label", "Gel Tickets": "Gel ticket", "Gel Speech": "Gel speech", "Gel Keycaps": "Gel keycap", "Gel Dogears": "Gel dog-ear", "Gel Underlines": "Gel underline", "Gel Strikes": "Gel strike", "Corner Brackets": "Corner brackets", "Gel Selects": "Gel select", "Color Inks": "Color ink", "Double Marker Chips": "Double marker", "Gel Flow": "Gel flow", "Squiggle Mark Chips": "Squiggle mark"}
    def catalog():
        if cats:
            return cats
        out = new Map()
        @arrow
        def _cbevmb_9(cat, st):
            if not out.has(cat):
                out.set(cat, [])
            out.get(cat).push(st)
        add = _cbevmb_9
        fix = lambda name, codes: codes.map(lambda c: c.replace(regex("^=([A-Z]+)=text$", ""), "=$1=text=$1=")) if (name == "Gel Orbs") else (codes.map(lambda c: c.replace(regex("^;([A-Z]+);text$", ""), ";$1;text;$1;")) if (name == "Gel Stones") else codes)
        js(r"""(root.FBKDCAT || []).forEach(([name, cat, codes]) => { if (cat === 'Blocks') return; codes = fix(name, codes); codes = rainbow(codes); add(cat, { name, codes }); if (CORE.includes(name)) add('Core', { name: CORE_NAMES[name] || name, codes }); });""")
        core = out.get("Core") or []
        core.sort(lambda a, b: CORE.findIndex(lambda n: (CORE_NAMES[n] or n) == a.name) - CORE.findIndex(lambda n: (CORE_NAMES[n] or n) == b.name))
        BADGE_STYLES.forEach(lambda s: add("Badges", {"name": s + " badge", "codes": BADGE_RAINBOW.map(lambda c: ((("{badge text | " + c) + " | ") + s) + "}"), "names": BADGE_RAINBOW}))
        order = ["Core", "Annotate pens", "Orbs and bubbles", "Gel and glass", "Gel shapes", "Gel finishes", "Jelly", "Aero chips", "Aero marks", "Tickets, tags and keys", "More chips", "Unique styles", "Text effects", "Applets", "Dev and journal", "Style packs", "Badges"]
        cats = []
        SIZE = 60
        @arrow
        def _cbevmb_10(c):
            l = out.get(c)
            if l.length <= (SIZE + 10):
                cats.push({"name": c, "styles": l})
            else:
                const n = Math.ceil(l.length / SIZE)
                cfor let i = 0; i < n; i += 1:
                    cats.push({"name": (c + " ") + (i + 1), "group": c, "styles": l.slice(i * SIZE, (i + 1) * SIZE)})
        order.filter(lambda c: out.has(c)).forEach(_cbevmb_10)
        return cats
    K.catalog = catalog
    K.CORE = CORE
    K.CORE_NAMES = CORE_NAMES
    previewCache = new Map()
    def renderChip(code):
        key = code
        if previewCache.has(key):
            return previewCache.get(key)
        el = h("span", {"class": "cpc-kd"})
        try:
            UI.kd(el, code.replace(regex("text", ""), "A"))
        except Exception as e:
            el.textContent = "A"
        previewCache.set(key, el.innerHTML)
        return el.innerHTML
    # the chip is drawn as a circle with an A inside
    @arrow
    def _cbevmb_11(code, title, onclick, cls, i):
        b = h("button", {"class": "cpc" + ((" " + cls) if cls else ""), "data-tip": title, "data-code": code.replace(regex("text", ""), "..."), "aria-label": title, "style": "--i:" + (i or 0), "onclick": onclick})
        inner = h("span", {"class": "cpc-in"})
        inner.innerHTML = renderChip(code)
        b.append(inner)
        return b
    circle = _cbevmb_11
    # ---------- the Chips picker ----------
    def _cbevmb_12(anchor, ta, focusName):
        UI.closeMenu()
        document.querySelector(".cpp") and document.querySelector(".cpp").remove()
        s0 = ta.selectionStart
        e0 = ta.selectionEnd
        selText = ta.value.slice(s0, e0)
        list = catalog()
        cur = 0
        style = None
        q = ""
        body = h("div", {"class": "cpp-body"})
        rail = h("div", {"class": "cpp-rail"})
        head = h("div", {"class": "cpp-head"})
        @arrow
        def _cbevmb_13(e):
            q = e.target.value.trim().toLowerCase()
            style = None
            draw()
        panel = h("div", {"class": "cpp in", "role": "dialog", "aria-label": "Chips"}, h("div", {"class": "cpp-top"}, h("img", {"class": "libmark", "src": "brand/assets/lib-cyan.svg", "width": 34, "height": 24, "alt": "Lib"}), h("b", {"text": "Chips"}), h("input", {"class": "inp sm cpp-q", "placeholder": "Search styles...", "aria-label": "Search chip styles", "oninput": _cbevmb_13}), h("button", {"class": "ibtn", "title": "Close", "aria-label": "Close", "onclick": lambda: close()}, ico("x"))), h("div", {"class": "cpp-main"}, rail, h("div", {"class": "cpp-right"}, head, body)))
        @arrow
        def _cbevmb_14():
            panel.remove()
            document.removeEventListener("pointerdown", off, True)
            document.removeEventListener("keydown", esc, True)
        close = _cbevmb_14
        @arrow
        def _cbevmb_15(e):
            if (not panel.contains(e.target)) and (not anchor.contains(e.target)):
                close()
        off = _cbevmb_15
        @arrow
        def _cbevmb_16(e):
            if e.key == "Escape":
                e.stopPropagation()
                if style:
                    style = None
                    draw()
                else:
                    close()
        esc = _cbevmb_16
        @arrow
        def _cbevmb_17(code):
            text = selText or "text"
            out = code.replace(regex("text", ""), text)
            ta.focus()
            ta.setRangeText(out, s0, e0, "end")
            if not selText:
                const at = s0 + out.indexOf(text)
                ta.setSelectionRange(at, at + text.length)
            ta.dispatchEvent(new Event("input"))
            close()
        put = _cbevmb_17
        def drawRail():
            rail.textContent = ""
            @arrow
            def _cbevmb_19(c, i):
                @arrow
                def _cbevmb_20():
                    cur = i
                    style = None
                    q = ""
                    panel.querySelector(".cpp-q").value = ""
                    draw()
                return rail.append(h("button", {"class": "cpp-cat" + (" on" if ((i == cur) and (not q)) else ""), "onclick": _cbevmb_20}, h("span", {"text": c.name}), h("small", {"text": String(c.styles.length)})))
            list.forEach(_cbevmb_19)
        def draw():
            drawRail()
            body.textContent = ""
            head.textContent = ""
            if style:
                # the same style in other colors
                @arrow
                def _cbevmb_21():
                    style = None
                    draw()
                head.append(h("button", {"class": "btn sm", "onclick": _cbevmb_21}, ico("arrow-left"), "Back"), h("span", {"class": "cpp-title", "text": style.name}), h("span", {"class": "muted", "text": (style.codes.length + " colors: click one to add it") if (style.codes.length > 1) else "Click it to add it"}))
                const g = h("div", {"class": "cpp-grid big"})
                style.codes.forEach(lambda c, i: g.append(circle(c, style.names[i] if style.names else ((style.name + " ") + (i + 1)), lambda: put(c), "", i)))
                body.append(g)
                return
            let items
            if q:
                items = []
                @arrow
                def _cbevmb_23(c):
                    @arrow
                    def _cbevmb_24(s):
                        if ((((s.name + " ") + c.name) + " ") + s.codes[0]).toLowerCase().includes(q):
                            items.push(s)
                    return c.styles.forEach(_cbevmb_24)
                list.forEach(_cbevmb_23)
                head.append(h("span", {"class": "cpp-title", "text": items.length + " styles match"}))
                items = items.slice(0, 120)
                if not items.length:
                    body.append(h("div", {"class": "empty libempty"}, h("img", {"class": "libmark", "src": "brand/assets/lib-cyan.svg", "width": 84, "height": 59, "alt": "Lib"}), h("p", {"text": "Lib could not find that style."}), h("p", {"class": "muted", "text": "Try a shorter word like jelly, glass or aero."})))
                    return
            else:
                const c = list[cur]
                items = c.styles
                head.append(h("span", {"class": "cpp-title", "text": c.group or c.name}), h("span", {"class": "muted", "text": c.styles.length + " styles. Hover for the name, click for more colors."}))
            const g = h("div", {"class": "cpp-grid"})
            @arrow
            def _cbevmb_26(s, i):
                @arrow
                def _cbevmb_27():
                    if s.codes.length == 1:
                        put(s.codes[0])
                    else:
                        style = s
                        draw()
                return g.append(h("div", {"class": "cpp-cell"}, circle(s.codes[0], s.name, _cbevmb_27, "", i)))
            items.forEach(_cbevmb_26)
            body.append(g)
        tip = h("div", {"class": "cpp-tip", "role": "tooltip"}, h("b"), h("code"))
        panel.append(tip)
        @arrow
        def _cbevmb_28(el):
            r = el.getBoundingClientRect()
            pr = panel.getBoundingClientRect()
            tip.firstChild.textContent = el.dataset.tip
            tip.lastChild.textContent = el.dataset.code
            tip.classList.add("on")
            w = tip.offsetWidth
            x = ((r.left - pr.left) + (r.width / 2)) - (w / 2)
            x = Math.max(8, Math.min((pr.width - w) - 8, x))
            y = ((r.top - pr.top) - tip.offsetHeight) - 10
            if y < 56:
                y = (r.bottom - pr.top) + 10
                tip.classList.add("below")
            else:
                tip.classList.remove("below")
            tip.style.left = x + "px"
            tip.style.top = y + "px"
        showTip = _cbevmb_28
        @arrow
        def _cbevmb_29(e):
            c = e.target.closest(".cpc")
            if c:
                showTip(c)
        panel.addEventListener("pointerover", _cbevmb_29)
        @arrow
        def _cbevmb_30(e):
            if e.target.closest(".cpc"):
                tip.classList.remove("on")
        panel.addEventListener("pointerout", _cbevmb_30)
        @arrow
        def _cbevmb_31(e):
            c = e.target.closest(".cpc")
            if c:
                showTip(c)
        panel.addEventListener("focusin", _cbevmb_31)
        panel.addEventListener("focusout", lambda: tip.classList.remove("on"))
        document.body.append(panel)
        draw()
        UI.place(panel, anchor, {})
        if focusName:
            const ci = list.findIndex(lambda c: c.styles.some(lambda s: s.name == focusName))
            if ci >= 0:
                cur = ci
                style = list[ci].styles.find(lambda s: s.name == focusName)
                draw()
        @arrow
        def _cbevmb_32():
            document.addEventListener("pointerdown", off, True)
            document.addEventListener("keydown", esc, True)
        setTimeout(_cbevmb_32, 0)
    K.chipPicker = _cbevmb_12
    # ---------- the Keydown toolbar ----------
    K.HEADINGS = [["Heading 1", "# "], ["Heading 2", "## "], ["Heading 3", "### "], ["Heading 4", "#### "], ["Heading 5", "##### "], ["Heading 6", "###### "], ["Mega header", "#= "], ["Small dim line", "-# "]]
    K.QUOTES = [["Quote", "> "], ["Warning", "!> "], ["Question", "?> "], ["Aside", ">> "], ["Success", "%> "], ["Star", "*> "], ["Plus", "+> "], ["Dash", "-> "], ["Arrow", "=> "], ["Wave", "~> "], ["Money", "$> "], ["Tag", "#> "], ["Caret", "^> "], ["At", "@> "], ["And", "&> "]]
    K.BULLETS = [["Bullet -", "- "], ["Bullet +", "+ "], ["Bullet .", ". "], ["Bullet ~", "~ "], ["Bullet =", "= "], ["Numbered", "1. "], ["Checklist", "- [ ] "], ["One indent step", "|"]]
    K.TEXTSTYLES = [["Underline", "__", "__"], ["Strike through", "-_", "_-"], ["Wavy underline", "~_", "_~"], ["Spoiler", "*sp(", ")"], ["Highlight (yellow gel)", "#Y#", "##"], ["Color ink (red)", "#R(", ")"], ["Subscript", "{sub}", "{/sub}"], ["Superscript", "{sup}", "{/sup}"], ["Mark", "{mark}", "{/mark}"], ["Keyboard key", "{kbd}", "{/kbd}"], ["Monospace", "{mono}", "{/mono}"], ["Spaced letters", "{spaced}", "{/spaced}"], ["Uppercase", "{upper}", "{/upper}"], ["Lowercase", "{lower}", "{/lower}"], ["Drop cap", "{drop}", "{/drop}"], ["Boxed", "{boxed}", "{/boxed}"], ["Math", "$", "$"]]
    K.BLOCKS = (root.FBKDCAT or []).filter(lambda x: x[1] == "Blocks").reduce(lambda a, x: a.concat(x[2]), [])
    def _cbevmb_33(ta, hooks):
        hooks = hooks or {}
        @arrow
        def _cbevmb_34(a, b):
            s = ta.selectionStart
            e = ta.selectionEnd
            sel = ta.value.slice(s, e) or "text"
            ta.setRangeText((a + sel) + b, s, e, "select")
            ta.dispatchEvent(new Event("input"))
            ta.focus()
        wrap = _cbevmb_34
        @arrow
        def _cbevmb_35(txt):
            s = ta.selectionStart
            ta.setRangeText(txt, s, ta.selectionEnd, "end")
            ta.dispatchEvent(new Event("input"))
            ta.focus()
        insert = _cbevmb_35
        @arrow
        def _cbevmb_36(pre):
            s = ta.selectionStart
            ls = ta.value.lastIndexOf("\n", s - 1) + 1
            line = ta.value.slice(ls, ta.value.length if (ta.value.indexOf("\n", ls) < 0) else ta.value.indexOf("\n", ls))
            m = regex("^(#{1,6}|#=|-#|!>|\\?>|>>|%>|\\*>|\\+>|->|=>|~>|\\$>|#>|\\^>|@>|&>|>)\\s", "").exec(line)
            ta.setRangeText(pre, ls, ls + (m[0].length if m else 0), "end")
            ta.dispatchEvent(new Event("input"))
            ta.focus()
        linePrefix = _cbevmb_36
        tb = lambda icon, title, fn, cls: h("button", {"class": "ibtn" + ((" " + cls) if cls else ""), "title": title, "aria-label": title, "onmousedown": lambda e: e.preventDefault(), "onclick": fn}, h("b", {"class": "tbt", "text": icon.slice(1)}) if (icon[0] == "=") else ico(icon))
        dd = lambda label, icon, title, items: h("button", {"class": "btn sm kdd", "title": title, "aria-label": title, "onmousedown": lambda e: e.preventDefault(), "onclick": lambda e: UI.menu(e.currentTarget, items() if ((typeof(items)) == "function") else items)}, ico(icon) if icon else None, h("span", {"text": label}) if label else None, h("i", {"class": "caret"}))
        chipBtn = h("button", {"class": "btn sm chipbtn", "title": "Chips: pick a Keydown chip style", "aria-label": "Chips", "onmousedown": lambda e: e.preventDefault(), "onclick": lambda e: K.chipPicker(e.currentTarget, ta)}, h("span", {"class": "chipdot", "text": "A"}), h("span", {"text": "Chips"}))
        @arrow
        def _cbevmb_37(e):
            btn = e.currentTarget
            UI.askLib({"insert": insert, "chips": lambda n: K.chipPicker(btn, ta, n)})
        tools = h("div", {"class": "etools kde-tools"}, tb("=B", "Bold  **text**", lambda: wrap("**", "**")), tb("italic", "Italic  *text*", lambda: wrap("*", "*")), tb("highlighter", "Highlight  #Y#text##", lambda: wrap("#Y#", "##")), tb("code", "Code  `text`", lambda: wrap("`", "`")), dd("", "type", "More text styles", K.TEXTSTYLES.map(lambda t: {"label": t[0], "sub": (t[1] + "text") + t[2], "onclick": lambda: wrap(t[1], t[2])})), h("i", {"class": "vsep"}), dd("Heading", "h1", "Headings and the small dim line", K.HEADINGS.map(lambda t: {"label": t[0], "sub": t[1].trim(), "onclick": lambda: linePrefix(t[1])})), dd("Quote", "quote", "Quote styles", K.QUOTES.map(lambda t: {"label": t[0], "sub": t[1].trim(), "onclick": lambda: linePrefix(t[1])})), dd("Lists", "list", "Bullet marks, numbers, checklist", K.BULLETS.map(lambda t: {"label": t[0], "sub": t[1].trim(), "onclick": lambda: linePrefix(t[1])})), h("i", {"class": "vsep"}), chipBtn, h("button", {"class": "btn sm libbtn", "title": "Ask Lib about Keydown", "aria-label": "Ask Lib", "onmousedown": lambda e: e.preventDefault(), "onclick": _cbevmb_37}, h("img", {"class": "libmini", "src": "brand/assets/lib-cyan.svg", "width": 22, "height": 16, "alt": ""}), h("span", {"text": "Ask Lib"})), h("i", {"class": "vsep"}), dd("Blocks", "layout-grid", "Callouts, columns and other blocks", lambda: (hooks.blockItems(insert) if hooks.blockItems else []).concat([{"sep": True}, {"header": "::name blocks"}]).concat(K.BLOCKS.map(lambda b: {"label": b, "onclick": lambda: insert(("\n" + b) + "\n")}))), hooks.extra(insert, wrap) if hooks.extra else None)
        return {"tools": tools, "wrap": wrap, "insert": insert, "linePrefix": linePrefix}
    K.toolbar = _cbevmb_33
_cbevmb_1(window if ((typeof(window)) != "undefined") else globalThis)
