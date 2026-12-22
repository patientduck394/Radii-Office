# radix: js
# Flowbin Keydown editor kit (Unlicense / CC0): syntax highlighting under a textarea, a Keydown toolbar and the Chips picker.
# The Chips picker shows every Keydown chip style as a round chip with the letter A, grouped in many categories; clicking a circle shows the SAME style
# in other colors, and clicking a color writes the chip into the text. Styles come from kdcatalog.js (made from Keydown.guide()).
def fn_root_evmb(root):
    use strict
    FB = root.Flowbin
    UI = FB.ui
    h = UI.h
    ico = UI.ico
    K = (FB.kdUI := {})
    # ---------- syntax highlighting: a colored copy sits under a see-through textarea ----------
    def highlight_2(ta, cls):
        wrap = h("div", {"class": "kdhlwrap" + (" " + cls if cls else "")})
        pre = h("pre", {"class": "kdhl", "aria-hidden": "true"})
        busy = False
        def paint():
            if busy:
                return
            busy = True
            def frame():
                busy = False
                try:
                    def replace_c(c):
                        return {"&": "&amp;", "<": "&lt;", ">": "&gt;"}[c]
                    pre.innerHTML = (FB.kdhl.highlight(ta.value) if FB.kdhl else String(ta.value).replace(regex(r"[&<>]", "g"), replace_c)) + "\n"
                except Exception as e:
                    pre.textContent = ta.value + "\n"
                pre.style.height = ta.offsetHeight + "px"
            requestAnimationFrame(frame)
        d = Object.getOwnPropertyDescriptor(HTMLTextAreaElement.prototype, "value")
        def get_2():
            return d.get.call(ta)
        def set_2(v):
            d.set.call(ta, v)
            paint()
        Object.defineProperty(ta, "value", {"get": get_2, "set": set_2, "configurable": True})
        ta.classList.add("kdhlta")
        ta.addEventListener("input", paint)
        ResizeObserver(paint).observe(ta)
        wrap.append(pre, ta)
        paint()
        wrap.repaint = paint
        return wrap
    K.highlight = highlight_2
    # ---------- the catalog of chip styles ----------
    # rainbow order for the color variations of one style
    RAINBOW = {"R": 0, "RD": 0, "O": 1, "OR": 1, "GL": 2, "AM": 2, "Y": 3, "L": 4, "LM": 4, "G": 5, "TU": 6, "T": 7, "AQ": 7.5, "C": 8, "SK": 8.5, "B": 9, "I": 10, "V": 10.5, "P": 11, "PR": 11, "K": 12, "PK": 12, "M": 13, "MG": 13, "W": 20, "SL": 21, "S": 21, "F": 22, "FG": 22, "D": 23, "BK": 24}
    BADGE_RAINBOW = ["red", "orange", "yellow", "lime", "green", "teal", "sky", "blue", "indigo", "purple", "pink", "gray"]
    def colorRank(code):
        m = regex(r"[A-Z]{1,2}", "").exec(code.replace(regex(r"text", ""), ""))
        return RAINBOW[m[0]] if m and RAINBOW[m[0]] != None else None
    def rainbow(codes):
        if codes.length < 6:
            return codes
        def map_c(c):
            return colorRank(c)
        r = codes.map(map_c)
        def keep_x(x):
            return x != None
        if r.filter(keep_x).length < codes.length * 0.6:
            return codes
        def map_c_2(c, i):
            return [c, 99 if r[i] == None else r[i], i]
        def compare_a(a, b):
            return a[1] - b[1] or a[2] - b[2]
        def map_x(x):
            return x[0]
        return codes.map(map_c_2).sort(compare_a).map(map_x)
    BADGE_COLORS = ["blue", "sky", "teal", "green", "lime", "yellow", "orange", "red", "pink", "purple", "indigo", "gray"]
    BADGE_STYLES = ["soft", "solid", "outline", "dashed", "pill", "square", "tag", "glow", "gradient", "glass", "dot"]
    cats = None
    CORE = ["Bubble Chips", "Aero Chips", "Gel Orbs", "Gel Highlights", "Gel Boxes", "Jelly Chips", "Gel Flags", "Gel Tabs", "Gel Drops", "Gel Labels", "Gel Tickets", "Gel Speech", "Gel Keycaps", "Gel Dogears", "Gel Underlines", "Gel Strikes", "Corner Brackets", "Gel Selects", "Color Inks", "Double Marker Chips", "Gel Flow", "Squiggle Mark Chips"]
    CORE_NAMES = {"Bubble Chips": "Bubble chip", "Aero Chips": "Aero chip", "Gel Orbs": "Gel orb", "Gel Highlights": "Gel highlight", "Gel Boxes": "Gel box", "Jelly Chips": "Jelly chip", "Gel Flags": "Gel flag", "Gel Tabs": "Gel tab", "Gel Drops": "Gel drop", "Gel Labels": "Gel label", "Gel Tickets": "Gel ticket", "Gel Speech": "Gel speech", "Gel Keycaps": "Gel keycap", "Gel Dogears": "Gel dog-ear", "Gel Underlines": "Gel underline", "Gel Strikes": "Gel strike", "Corner Brackets": "Corner brackets", "Gel Selects": "Gel select", "Color Inks": "Color ink", "Double Marker Chips": "Double marker", "Gel Flow": "Gel flow", "Squiggle Mark Chips": "Squiggle mark"}
    def catalog():
        if cats:
            return cats
        out = Map()
        def add(cat, st):
            if not out.has(cat):
                out.set(cat, [])
            out.get(cat).push(st)
        def fix(name, codes):
            def map_c_3(c):
                return c.replace(regex(r"^=([A-Z]+)=text$", ""), "=$1=text=$1=")
            def map_c_4(c):
                return c.replace(regex(r"^;([A-Z]+);text$", ""), ";$1;text;$1;")
            return codes.map(map_c_3) if name == "Gel Orbs" else (codes.map(map_c_4) if name == "Gel Stones" else codes)
        def each([name, cat, codes]):
            if cat == "Blocks":
                return
            codes = fix(name, codes)
            codes = rainbow(codes)
            add(cat, {"name": name, "codes": codes})
            if CORE.includes(name):
                add("Core", {"name": CORE_NAMES[name] or name, "codes": codes})
        (root.FBKDCAT or []).forEach(each)
        core = out.get("Core") or []
        def compare_a_2(a, b):
            def find_index_n(n):
                return (CORE_NAMES[n] or n) == a.name
            def find_index_n_2(n):
                return (CORE_NAMES[n] or n) == b.name
            return CORE.findIndex(find_index_n) - CORE.findIndex(find_index_n_2)
        core.sort(compare_a_2)
        def each_s(s):
            def map_c_5(c):
                return "{badge text | " + c + " | " + s + "}"
            return add("Badges", {"name": s + " badge", "codes": BADGE_RAINBOW.map(map_c_5), "names": BADGE_RAINBOW})
        BADGE_STYLES.forEach(each_s)
        order = ["Core", "Annotate pens", "Orbs and bubbles", "Gel and glass", "Gel shapes", "Gel finishes", "Jelly", "Aero chips", "Aero marks", "Tickets, tags and keys", "More chips", "Unique styles", "Text effects", "Applets", "Dev and journal", "Style packs", "Badges"]
        cats = []
        SIZE = 60
        def keep_c(c):
            return out.has(c)
        def each_c(c):
            l = out.get(c)
            if l.length <= SIZE + 10:
                cats.push({"name": c, "styles": l})
            else:
                n = Math.ceil(l.length / SIZE)
                for i in range(n):
                    cats.push({"name": c + " " + (i + 1), "group": c, "styles": l.slice(i * SIZE, (i + 1) * SIZE)})
        order.filter(keep_c).forEach(each_c)
        return cats
    K.catalog = catalog
    K.CORE = CORE
    K.CORE_NAMES = CORE_NAMES
    previewCache = Map()
    def renderChip(code):
        key = code
        if previewCache.has(key):
            return previewCache.get(key)
        el = h("span", {"class": "cpc-kd"})
        try:
            UI.kd(el, code.replace(regex(r"text", ""), "A"))
        except Exception as e:
            el.textContent = "A"
        previewCache.set(key, el.innerHTML)
        return el.innerHTML
    # the chip is drawn as a circle with an A inside
    def circle(code, title, onclick, cls, i):
        b = h("button", {"class": "cpc" + (" " + cls if cls else ""), "data-tip": title, "data-code": code.replace(regex(r"text", ""), "..."), "aria-label": title, "style": "--i:" + (i or 0), "onclick": onclick})
        inner = h("span", {"class": "cpc-in"})
        inner.innerHTML = renderChip(code)
        b.append(inner)
        return b
    # ---------- the Chips picker ----------
    def chip_picker(anchor, ta, focusName):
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
        def oninput_2(e):
            q = e.target.value.trim().toLowerCase()
            style = None
            draw()
        def onclick_2():
            return close()
        panel = h("div", {"class": "cpp in", "role": "dialog", "aria-label": "Chips"}, h("div", {"class": "cpp-top"}, h("img", {"class": "libmark", "src": "brand/assets/lib-cyan.svg", "width": 34, "height": 24, "alt": "Lib"}), h("b", {"text": "Chips"}), h("input", {"class": "inp sm cpp-q", "placeholder": "Search styles...", "aria-label": "Search chip styles", "oninput": oninput_2}), h("button", {"class": "ibtn", "title": "Close", "aria-label": "Close", "onclick": onclick_2}, ico("x"))), h("div", {"class": "cpp-main"}, rail, h("div", {"class": "cpp-right"}, head, body)))
        def close():
            panel.remove()
            document.removeEventListener("pointerdown", off, True)
            document.removeEventListener("keydown", esc, True)
        def off(e):
            if not panel.contains(e.target) and not anchor.contains(e.target):
                close()
        def esc(e):
            if e.key == "Escape":
                e.stopPropagation()
                if style:
                    style = None
                    draw()
                else:
                    close()
        def put(code):
            text = selText or "text"
            out = code.replace(regex(r"text", ""), text)
            ta.focus()
            ta.setRangeText(out, s0, e0, "end")
            if not selText:
                at = s0 + out.indexOf(text)
                ta.setSelectionRange(at, at + text.length)
            ta.dispatchEvent(Event("input"))
            close()
        def drawRail():
            rail.textContent = ""
            def each_c_2(c, i):
                def onclick_3():
                    cur = i
                    style = None
                    q = ""
                    panel.querySelector(".cpp-q").value = ""
                    draw()
                return rail.append(h("button", {"class": "cpp-cat" + (" on" if i == cur and not q else ""), "onclick": onclick_3}, h("span", {"text": c.name}), h("small", {"text": String(c.styles.length)})))
            list.forEach(each_c_2)
        def draw():
            drawRail()
            body.textContent = ""
            head.textContent = ""
            if style:
                # the same style in other colors
                def onclick_4():
                    style = None
                    draw()
                head.append(h("button", {"class": "btn sm", "onclick": onclick_4}, ico("arrow-left"), "Back"), h("span", {"class": "cpp-title", "text": style.name}), h("span", {"class": "muted", "text": style.codes.length + " colors: click one to add it" if style.codes.length > 1 else "Click it to add it"}))
                const g = h("div", {"class": "cpp-grid big"})
                def each_c_3(c, i):
                    def circle_fn():
                        return put(c)
                    return g.append(circle(c, style.names[i] if style.names else style.name + " " + (i + 1), circle_fn, "", i))
                style.codes.forEach(each_c_3)
                body.append(g)
                return
            let items
            if q:
                items = []
                def each_c_4(c):
                    def each_s_2(s):
                        if (s.name + " " + c.name + " " + s.codes[0]).toLowerCase().includes(q):
                            items.push(s)
                    return c.styles.forEach(each_s_2)
                list.forEach(each_c_4)
                head.append(h("span", {"class": "cpp-title", "text": items.length + " styles match"}))
                items = items.slice(0, 120)
                if not items.length:
                    body.append(h("div", {"class": "empty libempty"}, h("img", {"class": "libmark", "src": "brand/assets/lib-cyan.svg", "width": 84, "height": 59, "alt": "Lib"}), h("p", {"text": "Lib could not find that style."}), h("p", {"class": "muted", "text": "Try a shorter word like jelly, glass or aero."})))
                    return
            else:
                c = list[cur]
                items = c.styles
                head.append(h("span", {"class": "cpp-title", "text": c.group or c.name}), h("span", {"class": "muted", "text": c.styles.length + " styles. Hover for the name, click for more colors."}))
            const g = h("div", {"class": "cpp-grid"})
            def each_s_3(s, i):
                def circle_fn_2():
                    if s.codes.length == 1:
                        put(s.codes[0])
                    else:
                        style = s
                        draw()
                return g.append(h("div", {"class": "cpp-cell"}, circle(s.codes[0], s.name, circle_fn_2, "", i)))
            items.forEach(each_s_3)
            body.append(g)
        tip = h("div", {"class": "cpp-tip", "role": "tooltip"}, h("b"), h("code"))
        panel.append(tip)
        def showTip(el):
            r = el.getBoundingClientRect()
            pr = panel.getBoundingClientRect()
            tip.firstChild.textContent = el.dataset.tip
            tip.lastChild.textContent = el.dataset.code
            tip.classList.add("on")
            w = tip.offsetWidth
            x = r.left - pr.left + r.width / 2 - w / 2
            x = Math.max(8, Math.min(pr.width - w - 8, x))
            y = r.top - pr.top - tip.offsetHeight - 10
            if y < 56:
                y = r.bottom - pr.top + 10
                tip.classList.add("below")
            else:
                tip.classList.remove("below")
            tip.style.left = x + "px"
            tip.style.top = y + "px"
        def on_pointerover(e):
            c = e.target.closest(".cpc")
            if c:
                showTip(c)
        panel.addEventListener("pointerover", on_pointerover)
        def on_pointerout(e):
            if e.target.closest(".cpc"):
                tip.classList.remove("on")
        panel.addEventListener("pointerout", on_pointerout)
        def on_focusin(e):
            c = e.target.closest(".cpc")
            if c:
                showTip(c)
        panel.addEventListener("focusin", on_focusin)
        def on_focusout():
            return tip.classList.remove("on")
        panel.addEventListener("focusout", on_focusout)
        document.body.append(panel)
        draw()
        UI.place(panel, anchor, {})
        if focusName:
            def find_index_c(c):
                def any_s(s):
                    return s.name == focusName
                return c.styles.some(any_s)
            ci = list.findIndex(find_index_c)
            if ci >= 0:
                cur = ci
                def find_s(s):
                    return s.name == focusName
                style = list[ci].styles.find(find_s)
                draw()
        def later():
            document.addEventListener("pointerdown", off, True)
            document.addEventListener("keydown", esc, True)
        setTimeout(later, 0)
    K.chipPicker = chip_picker
    # ---------- the Keydown toolbar ----------
    K.HEADINGS = [["Heading 1", "# "], ["Heading 2", "## "], ["Heading 3", "### "], ["Heading 4", "#### "], ["Heading 5", "##### "], ["Heading 6", "###### "], ["Mega header", "#= "], ["Small dim line", "-# "]]
    K.QUOTES = [["Quote", "> "], ["Warning", "!> "], ["Question", "?> "], ["Aside", ">> "], ["Success", "%> "], ["Star", "*> "], ["Plus", "+> "], ["Dash", "-> "], ["Arrow", "=> "], ["Wave", "~> "], ["Money", "$> "], ["Tag", "#> "], ["Caret", "^> "], ["At", "@> "], ["And", "&> "]]
    K.BULLETS = [["Bullet -", "- "], ["Bullet +", "+ "], ["Bullet .", ". "], ["Bullet ~", "~ "], ["Bullet =", "= "], ["Numbered", "1. "], ["Checklist", "- [ ] "], ["One indent step", "|"]]
    K.TEXTSTYLES = [["Underline", "__", "__"], ["Strike through", "-_", "_-"], ["Wavy underline", "~_", "_~"], ["Spoiler", "*sp(", ")"], ["Highlight (yellow gel)", "#Y#", "##"], ["Color ink (red)", "#R(", ")"], ["Subscript", "{sub}", "{/sub}"], ["Superscript", "{sup}", "{/sup}"], ["Mark", "{mark}", "{/mark}"], ["Keyboard key", "{kbd}", "{/kbd}"], ["Monospace", "{mono}", "{/mono}"], ["Spaced letters", "{spaced}", "{/spaced}"], ["Uppercase", "{upper}", "{/upper}"], ["Lowercase", "{lower}", "{/lower}"], ["Drop cap", "{drop}", "{/drop}"], ["Boxed", "{boxed}", "{/boxed}"], ["Math", "$", "$"]]
    def keep_x_2(x):
        return x[1] == "Blocks"
    def reduce_a(a, x):
        return a.concat(x[2])
    K.BLOCKS = (root.FBKDCAT or []).filter(keep_x_2).reduce(reduce_a, [])
    def toolbar_2(ta, hooks):
        hooks = hooks or {}
        def wrap(a, b):
            s = ta.selectionStart
            e = ta.selectionEnd
            sel = ta.value.slice(s, e) or "text"
            ta.setRangeText(a + sel + b, s, e, "select")
            ta.dispatchEvent(Event("input"))
            ta.focus()
        def insert(txt):
            s = ta.selectionStart
            ta.setRangeText(txt, s, ta.selectionEnd, "end")
            ta.dispatchEvent(Event("input"))
            ta.focus()
        def linePrefix(pre):
            s = ta.selectionStart
            ls = ta.value.lastIndexOf("\n", s - 1) + 1
            line = ta.value.slice(ls, ta.value.length if ta.value.indexOf("\n", ls) < 0 else ta.value.indexOf("\n", ls))
            m = regex(r"^(#{1,6}|#=|-#|!>|\?>|>>|%>|\*>|\+>|->|=>|~>|\$>|#>|\^>|@>|&>|>)\s", "").exec(line)
            ta.setRangeText(pre, ls, ls + (m[0].length if m else 0), "end")
            ta.dispatchEvent(Event("input"))
            ta.focus()
        def tb(icon, title, fn, cls):
            def onmousedown_2(e):
                return e.preventDefault()
            return h("button", {"class": "ibtn" + (" " + cls if cls else ""), "title": title, "aria-label": title, "onmousedown": onmousedown_2, "onclick": fn}, h("b", {"class": "tbt", "text": icon.slice(1)}) if icon[0] == "=" else ico(icon))
        def dd(label, icon, title, items):
            def onmousedown_3(e):
                return e.preventDefault()
            def onclick_5(e):
                return UI.menu(e.currentTarget, items() if typeof(items) == "function" else items)
            return h("button", {"class": "btn sm kdd", "title": title, "aria-label": title, "onmousedown": onmousedown_3, "onclick": onclick_5}, ico(icon) if icon else None, h("span", {"text": label}) if label else None, h("i", {"class": "caret"}))
        def onmousedown_4(e):
            return e.preventDefault()
        def onclick_6(e):
            return K.chipPicker(e.currentTarget, ta)
        chipBtn = h("button", {"class": "btn sm chipbtn", "title": "Chips: pick a Keydown chip style", "aria-label": "Chips", "onmousedown": onmousedown_4, "onclick": onclick_6}, h("span", {"class": "chipdot", "text": "A"}), h("span", {"text": "Chips"}))
        def tb_fn():
            return wrap("**", "**")
        def tb_fn_2():
            return wrap("*", "*")
        def tb_fn_3():
            return wrap("#Y#", "##")
        def tb_fn_4():
            return wrap("`", "`")
        def map_t(t):
            def onclick_7():
                return wrap(t[1], t[2])
            return {"label": t[0], "sub": t[1] + "text" + t[2], "onclick": onclick_7}
        def map_t_2(t):
            def onclick_8():
                return linePrefix(t[1])
            return {"label": t[0], "sub": t[1].trim(), "onclick": onclick_8}
        def map_t_3(t):
            def onclick_9():
                return linePrefix(t[1])
            return {"label": t[0], "sub": t[1].trim(), "onclick": onclick_9}
        def map_t_4(t):
            def onclick_10():
                return linePrefix(t[1])
            return {"label": t[0], "sub": t[1].trim(), "onclick": onclick_10}
        def onmousedown_5(e):
            return e.preventDefault()
        def onclick_11(e):
            btn = e.currentTarget
            def chips_2(n):
                return K.chipPicker(btn, ta, n)
            UI.askLib({"insert": insert, "chips": chips_2})
        def dd_fn():
            def map_b(b):
                def onclick_12():
                    return insert("\n" + b + "\n")
                return {"label": b, "onclick": onclick_12}
            return (hooks.blockItems(insert) if hooks.blockItems else []).concat([{"sep": True}, {"header": "::name blocks"}]).concat(K.BLOCKS.map(map_b))
        tools = h("div", {"class": "etools kde-tools"}, tb("=B", "Bold  **text**", tb_fn), tb("italic", "Italic  *text*", tb_fn_2), tb("highlighter", "Highlight  #Y#text##", tb_fn_3), tb("code", "Code  `text`", tb_fn_4), dd("", "type", "More text styles", K.TEXTSTYLES.map(map_t)), h("i", {"class": "vsep"}), dd("Heading", "h1", "Headings and the small dim line", K.HEADINGS.map(map_t_2)), dd("Quote", "quote", "Quote styles", K.QUOTES.map(map_t_3)), dd("Lists", "list", "Bullet marks, numbers, checklist", K.BULLETS.map(map_t_4)), h("i", {"class": "vsep"}), chipBtn, h("button", {"class": "btn sm libbtn", "title": "Ask Lib about Keydown", "aria-label": "Ask Lib", "onmousedown": onmousedown_5, "onclick": onclick_11}, h("img", {"class": "libmini", "src": "brand/assets/lib-cyan.svg", "width": 22, "height": 16, "alt": ""}), h("span", {"text": "Ask Lib"})), h("i", {"class": "vsep"}), dd("Blocks", "layout-grid", "Callouts, columns and other blocks", dd_fn), hooks.extra(insert, wrap) if hooks.extra else None)
        return {"tools": tools, "wrap": wrap, "insert": insert, "linePrefix": linePrefix}
    K.toolbar = toolbar_2
fn_root_evmb(window if typeof(window) != "undefined" else globalThis)
