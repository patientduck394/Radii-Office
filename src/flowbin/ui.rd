# radix: js
# Flowbin UI helpers (Unlicense / CC0): small building blocks the screens share.
def _cbgfya_1(root):
    js("'use strict'")
    FB = root.Flowbin
    js(r"""const UI = FB.ui = {};""")
    declare UI
    ICONS = root.PHV_ALL or {}
    UI.ICONS = ICONS
    # names the app uses that Vadivam spells differently
    ALIAS = {"back": "arrow-left", "alert-triangle": "triangle-exclamation-point", "arrow-up-down": "arrow-up", "book-open": "book", "calendar-days": "calendar", "eye-off": "eye", "file-plus": "file", "filter": "funnel", "history": "clock", "home": "house", "layout-list": "list", "maximize-2": "expand", "panel-left": "menu", "align-left": "scroll-text", "circle-dot": "circle", "check-square": "circle-check", "columns-3": "kanban", "list-ordered": "list", "h1": "type", "h2": "type", "bold": "type", "music": "image", "chart-bar": "layout-grid", "database": "database"}
    has = lambda n: not (not (ICONS[n] or ICONS[ALIAS[n]]))
    UI.hasIcon = has
    iconSrc = lambda n: (ICONS[n] or ICONS[ALIAS[n]]) or "<circle cx=\"12\" cy=\"12\" r=\"2\"/>"
    # h('div', { class, onclick, style }, ...children): children can be strings, nodes, arrays, null
    js(r"""UI.h = function h(tag, attrs) {
        const el = document.createElement(tag);
        for (const [k, v] of Object.entries(attrs || {})) {
            if (v == null || v === false) continue;
            if (k === 'class') el.className = v; else if (k === 'text') el.textContent = v; else if (k === 'html') el.innerHTML = v;
            else if (k === 'style') el.style.cssText = v; else if (k.startsWith('on')) el.addEventListener(k.slice(2), v);
            else if (v === true) el.setAttribute(k, ''); else el.setAttribute(k, v);
        }
        const add = (c) => { if (Array.isArray(c)) c.forEach(add); else if (c != null && c !== false) el.append(c.nodeType ? c : document.createTextNode(String(c))); };
        Array.prototype.slice.call(arguments, 2).forEach(add);
        return el;
    };""")
    h = UI.h
    # an inline Vadivam icon; unknown names fall back to a dot
    def _cbgfya_2(name, cls):
        s = document.createElementNS("http://www.w3.org/2000/svg", "svg")
        s.setAttribute("viewBox", "0 0 24 24")
        s.setAttribute("class", "ic" + ((" " + cls) if cls else ""))
        s.setAttribute("aria-hidden", "true")
        s.innerHTML = iconSrc(name)
        return s
    UI.ico = _cbgfya_2
    ico = UI.ico
    @arrow
    def _cbgfya_3(open):
        s = document.createElementNS("http://www.w3.org/2000/svg", "svg")
        s.setAttribute("viewBox", "0 0 24 24")
        s.setAttribute("class", "ic chev" + (" open" if open else ""))
        s.innerHTML = "<path d=\"M9 6l6 6-6 6\"/>"
        return s
    UI.chev = _cbgfya_3
    @arrow
    def _cbgfya_4(p, size):
        name = p.icon if (p.icon and has(p.icon)) else ("table" if (p.type == "database") else "file")
        e = h("span", {"class": "pico" + ((" " + size) if size else "")}, p.icon if (p.icon and (not has(p.icon))) else ico(name))
        return e
    UI.pageIcon = _cbgfya_4
    UI.esc = lambda s: String("" if (s == None) else s).replace(regex("[&<>\"]", "g"), lambda c: {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c])
    @arrow
    def _cbgfya_5(t):
        s = Math.max(1, Math.round((Date.now() - t) / 1000))
        if s < 60:
            return "just now"
        if s < 3600:
            return Math.round(s / 60) + " min ago"
        if s < 86400:
            return Math.round(s / 3600) + " h ago"
        if s < 604800:
            return Math.round(s / 86400) + " d ago"
        return new Date(t).toLocaleDateString()
    UI.ago = _cbgfya_5
    @arrow
    def _cbgfya_6(iso):
        if not iso:
            return ""
        d = new Date(iso + "T12:00:00")
        t = FB.today()
        if iso == t:
            return "Today"
        if iso == FB.parseDate("tomorrow"):
            return "Tomorrow"
        if iso == FB.parseDate("yesterday"):
            return "Yesterday"
        return d.toLocaleDateString(undefined, {"month": "short", "day": "numeric", "year": undefined if (d.getFullYear() == new Date().getFullYear()) else "numeric"})
    UI.fmtDate = _cbgfya_6
    # ---------- toasts ----------
    def _cbgfya_7(text, opts):
        opts = opts or {}
        box = document.getElementById("toasts")
        if not box:
            box = h("div", {"id": "toasts", "role": "status", "aria-live": "polite"})
            document.body.append(box)
        @arrow
        def _cbgfya_8():
            opts.action[1]()
            t.remove()
        t = h("div", {"class": "toast" + (" bad" if opts.bad else "")}, h("span", {"text": text}), h("button", {"class": "tlink", "text": opts.action[0], "onclick": _cbgfya_8}) if opts.action else None)
        box.append(t)
        requestAnimationFrame(lambda: t.classList.add("in"))
        @arrow
        def _cbgfya_9():
            t.classList.remove("in")
            setTimeout(lambda: t.remove(), 300)
        setTimeout(_cbgfya_9, opts.ms or 3200)
    UI.toast = _cbgfya_7
    @arrow
    def _cbgfya_10(text):
        UI.toast(text)
        try:
            if (root.Notification and (Notification.permission == "granted")) and document.hidden:
                new Notification("Flowbin", {"body": text})
        except Exception as e:
            # fine
            pass
    FB.notify = _cbgfya_10
    # ---------- popover menus ----------
    openMenu = None
    @arrow
    def _cbgfya_11():
        if openMenu:
            openMenu.remove()
            openMenu = None
    UI.closeMenu = _cbgfya_11
    # items: [{ label, icon, onclick, danger, sep, checked, disabled, sub }]
    def _cbgfya_12(anchor, items, o):
        UI.closeMenu()
        o = o or {}
        @arrow
        def _cbgfya_13(it):
            if it.sep:
                return h("div", {"class": "msep"})
            if it.header:
                return h("div", {"class": "mhead", "text": it.header})
            @arrow
            def _cbgfya_14(e):
                e.stopPropagation()
                UI.closeMenu()
                it.onclick and it.onclick(e)
            return h("button", {"class": ("mitem" + (" danger" if it.danger else "")) + (" on" if it.checked else ""), "role": "menuitem", "disabled": it.disabled, "onclick": _cbgfya_14}, ico(it.icon) if it.icon else h("i", {"class": "msp"}), h("span", {"text": it.label}), ico("check", "mck") if it.checked else None, h("small", {"text": it.sub}) if it.sub else None)
        m = h("div", {"class": "menu", "role": "menu"}, items.map(_cbgfya_13))
        document.body.append(m)
        openMenu = m
        UI.place(m, anchor, o)
        js(r"""setTimeout(() => document.addEventListener('pointerdown', function off(e) { if (!m.contains(e.target)) { UI.closeMenu(); document.removeEventListener('pointerdown', off, true); } else document.addEventListener('pointerdown', off, { capture: true, once: true }); }, true), 0);""")
        return m
    UI.menu = _cbgfya_12
    def _cbgfya_15(el, anchor, o):
        o = o or {}
        el.style.position = "fixed"
        el.style.visibility = "hidden"
        @arrow
        def _cbgfya_16():
            r = anchor.getBoundingClientRect() if anchor.getBoundingClientRect else {"left": anchor.x, "right": anchor.x, "top": anchor.y, "bottom": anchor.y, "width": 0, "height": 0}
            w = el.offsetWidth
            hh = el.offsetHeight
            x = (r.right - w) if o.right else r.left
            y = r.bottom + 6
            if (y + hh) > (innerHeight - 8):
                y = Math.max(8, (r.top - hh) - 6)
            x = Math.max(8, Math.min((innerWidth - w) - 8, x))
            el.style.left = x + "px"
            el.style.top = y + "px"
            el.style.visibility = ""
        requestAnimationFrame(_cbgfya_16)
    UI.place = _cbgfya_15
    # ---------- modals ----------
    def _cbgfya_17(title, body, o):
        o = o or {}
        @arrow
        def _cbgfya_18():
            back.classList.remove("in")
            setTimeout(lambda: back.remove(), 180)
            o.onclose and o.onclose()
            document.removeEventListener("keydown", esc, True)
        close = _cbgfya_18
        @arrow
        def _cbgfya_19(e):
            if e.key == "Escape":
                e.stopPropagation()
                close()
        esc = _cbgfya_19
        box = h("div", {"class": "modal" + (" wide" if o.wide else ""), "role": "dialog", "aria-modal": "true", "aria-label": title}, h("div", {"class": "mhd"}, h("b", {"text": title}), h("button", {"class": "ibtn", "title": "Close", "aria-label": "Close", "onclick": close}, ico("x"))), h("div", {"class": "mbd"}, body), h("div", {"class": "mft"}, o.footer(close)) if o.footer else None)
        @arrow
        def _cbgfya_20(e):
            if e.target == back:
                close()
        back = h("div", {"class": "backdrop", "onpointerdown": _cbgfya_20}, box)
        document.body.append(back)
        requestAnimationFrame(lambda: back.classList.add("in"))
        document.addEventListener("keydown", esc, True)
        f = box.querySelector("input, textarea, select")
        if f and (not o.nofocus):
            setTimeout(lambda: f.focus(), 40)
        return {"close": close, "box": box}
    UI.modal = _cbgfya_17
    @arrow
    def _cbgfya_23(title, text, yes, danger):
        @arrow
        def _cbgfya_24(res):
            done = False
            @arrow
            def _cbgfya_25(v, close):
                if not done:
                    done = True
                    res(v)
                close and close()
            fin = _cbgfya_25
            UI.modal(title, h("p", {"class": "mtext", "text": text}), {"nofocus": True, "onclose": lambda: fin(False), "footer": lambda close: [h("button", {"class": "btn", "text": "Cancel", "onclick": lambda: fin(False, close)}), h("button", {"class": "btn " + ("danger" if danger else "pri"), "text": yes or "OK", "onclick": lambda: fin(True, close)})]})
        return new Promise(_cbgfya_24)
    UI.confirm = _cbgfya_23
    @arrow
    def _cbgfya_29(title, label, value, ok):
        @arrow
        def _cbgfya_30(res):
            done = False
            inp = h("input", {"class": "inp", "value": value or "", "placeholder": label, "aria-label": label})
            @arrow
            def _cbgfya_31(v, close):
                if not done:
                    done = True
                    res(v)
                close and close()
            fin = _cbgfya_31
            m = UI.modal(title, inp, {"onclose": lambda: fin(None), "footer": lambda close: [h("button", {"class": "btn", "text": "Cancel", "onclick": lambda: fin(None, close)}), h("button", {"class": "btn pri", "text": ok or "OK", "onclick": lambda: fin(inp.value, close)})]})
            @arrow
            def _cbgfya_32(e):
                if e.key == "Enter":
                    fin(inp.value, m.close)
            inp.addEventListener("keydown", _cbgfya_32)
        return new Promise(_cbgfya_30)
    UI.ask = _cbgfya_29
    # ---------- Keydown ----------
    # draws Keydown text into an element; [[Page title]] becomes a link; unknown ::flowbin-db lines must be split out by the caller
    @arrow
    def _cbgfya_34(text):
        @arrow
        def _cbgfya_35(all, t):
            p = FB.findPage(t.trim())
            exact = p and (p.title.toLowerCase() == t.trim().toLowerCase())
            return (((("[" + t.trim()) + "](#/p/") + p.id) + ")") if exact else all
        return String(text or "").replace(regex("\\[\\[([^\\]\\n]+)\\]\\]", "g"), _cbgfya_35)
    UI.wikify = _cbgfya_34
    def _cbgfya_36(el, text):
        src = UI.wikify(text)
        try:
            if root.Keydown and Keydown.render:
                el.innerHTML = Keydown.render(src)
                if root.KeydownNext and KeydownNext.apply:
                    try:
                        KeydownNext.apply(el, {"editing": False})
                    except Exception as e:
                        # plain
                        pass
            else:
                raise new Error("no engine")
        except Exception as e:
            el.textContent = src
            el.style.whiteSpace = "pre-wrap"
        for a in el.querySelectorAll("a[href^=\"#/\"]"):
            a.removeAttribute("target")
        return el
    UI.kd = _cbgfya_36
    # Dark Keydown: on a dark theme the style sheet inside Keydown.js is swapped for keydown-dark.css (made once by scripts/build_flowbin_dark.mjs)
    @arrow
    def _cbgfya_37(dark):
        try:
            if root.Keydown and Keydown.injectStyles:
                Keydown.injectStyles()
            const orig = document.getElementById("keydown-js-styles")
            if not orig:
                return
            let link = document.getElementById("fb-kd-dark")
            if dark:
                if not link:
                    link = document.createElement("link")
                    link.id = "fb-kd-dark"
                    link.rel = "stylesheet"
                    link.href = "keydown-dark.css?v=20261219p"
                    @arrow
                    def _cbgfya_38():
                        if not link.disabled:
                            orig.disabled = True
                    link.onload = _cbgfya_38
                    orig.after(link)
                else:
                    link.disabled = False
                    orig.disabled = True
            else:
                if link:
                    link.disabled = True
                orig.disabled = False
        except Exception as e:
            # the light sheet stays
            pass
    UI.kdTheme = _cbgfya_37
    # the small set of icons a page can wear
    UI.PAGE_ICONS = ["file", "notebook", "book-open", "star", "rocket", "target", "calendar-days", "list-checks", "users", "lightbulb", "flag", "heart", "home", "folder", "database", "table", "chart-bar", "bot", "sparkles", "zap", "workflow", "code", "image", "music", "globe", "briefcase", "graduation-cap", "shopping-cart", "coffee", "sun", "moon", "lock"].filter(lambda n: has(n))
    @arrow
    def _cbgfya_39(name, text, mime):
        b = new Blob([text], {"type": mime or "text/plain"})
        a = h("a", {"href": URL.createObjectURL(b), "download": name.replace(regex("^.*\\/", ""), "")})
        document.body.append(a)
        a.click()
        @arrow
        def _cbgfya_40():
            URL.revokeObjectURL(a.href)
            a.remove()
        setTimeout(_cbgfya_40, 500)
    UI.download = _cbgfya_39
    # "Save to this computer": the browser's file picker when it has one, a download otherwise
    @arrow
    async def _cbgfya_41(name, text, mime):
        try:
            if root.showSaveFilePicker:
                const ext = FB.extOf(name)
                const hd = await showSaveFilePicker({"suggestedName": name.replace(regex("^.*\\/", ""), ""), "types": [{"description": ext.toUpperCase() + " file", "accept": {[mime or "text/plain"]: ["." + ext]}}] if ext else undefined})
                const w = await hd.createWritable()
                await w.write(text)
                await w.close()
                UI.toast(("Saved " + hd.name) + "!")
                return
        except Exception as e:
            if e.name == "AbortError":
                return
        UI.download(name, text, mime)
        UI.toast(("Downloaded " + name.replace(regex("^.*\\/", ""), "")) + "!")
    UI.saveToDisk = _cbgfya_41
_cbgfya_1(window if ((typeof(window)) != "undefined") else globalThis)
