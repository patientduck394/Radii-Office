# radix: js
# Flowbin UI helpers (Unlicense / CC0): small building blocks the screens share.
def fn_root_gfya(root):
    use strict
    FB = root.Flowbin
    UI = (FB.ui := {})
    ICONS = root.PHV_ALL or {}
    UI.ICONS = ICONS
    # names the app uses that Vadivam spells differently
    ALIAS = {"back": "arrow-left", "alert-triangle": "triangle-exclamation-point", "arrow-up-down": "arrow-up", "book-open": "book", "calendar-days": "calendar", "eye-off": "eye", "file-plus": "file", "filter": "funnel", "history": "clock", "home": "house", "layout-list": "list", "maximize-2": "expand", "panel-left": "menu", "align-left": "scroll-text", "circle-dot": "circle", "check-square": "circle-check", "columns-3": "kanban", "list-ordered": "list", "h1": "type", "h2": "type", "bold": "type", "music": "image", "chart-bar": "layout-grid", "database": "database"}
    def has(n):
        return not not (ICONS[n] or ICONS[ALIAS[n]])
    UI.hasIcon = has
    def iconSrc(n):
        return ICONS[n] or ICONS[ALIAS[n]] or "<circle cx=\"12\" cy=\"12\" r=\"2\"/>"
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
    def ico_2(name, cls):
        s = document.createElementNS("http://www.w3.org/2000/svg", "svg")
        s.setAttribute("viewBox", "0 0 24 24")
        s.setAttribute("class", "ic" + (" " + cls if cls else ""))
        s.setAttribute("aria-hidden", "true")
        s.innerHTML = iconSrc(name)
        return s
    UI.ico = ico_2
    ico = UI.ico
    def chev_2(open):
        s = document.createElementNS("http://www.w3.org/2000/svg", "svg")
        s.setAttribute("viewBox", "0 0 24 24")
        s.setAttribute("class", "ic chev" + (" open" if open else ""))
        s.innerHTML = "<path d=\"M9 6l6 6-6 6\"/>"
        return s
    UI.chev = chev_2
    def page_icon(p, size):
        name = p.icon if p.icon and has(p.icon) else ("table" if p.type == "database" else "file")
        e = h("span", {"class": "pico" + (" " + size if size else "")}, p.icon if p.icon and not has(p.icon) else ico(name))
        return e
    UI.pageIcon = page_icon
    def esc_2(s):
        def replace_c(c):
            return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c]
        return String("" if s == None else s).replace(regex(r'[&<>"]', "g"), replace_c)
    UI.esc = esc_2
    def ago_2(t):
        s = Math.max(1, Math.round((Date.now() - t) / 1000))
        if s < 60:
            return "just now"
        if s < 3600:
            return Math.round(s / 60) + " min ago"
        if s < 86400:
            return Math.round(s / 3600) + " h ago"
        if s < 604800:
            return Math.round(s / 86400) + " d ago"
        return Date(t).toLocaleDateString()
    UI.ago = ago_2
    def fmt_date(iso):
        if not iso:
            return ""
        d = Date(iso + "T12:00:00")
        t = FB.today()
        if iso == t:
            return "Today"
        if iso == FB.parseDate("tomorrow"):
            return "Tomorrow"
        if iso == FB.parseDate("yesterday"):
            return "Yesterday"
        return d.toLocaleDateString(undefined, {"month": "short", "day": "numeric", "year": undefined if d.getFullYear() == Date().getFullYear() else "numeric"})
    UI.fmtDate = fmt_date
    # ---------- toasts ----------
    def toast_2(text, opts):
        opts = opts or {}
        box = document.getElementById("toasts")
        if not box:
            box = h("div", {"id": "toasts", "role": "status", "aria-live": "polite"})
            document.body.append(box)
        def onclick_2():
            opts.action[1]()
            t.remove()
        t = h("div", {"class": "toast" + (" bad" if opts.bad else "")}, h("span", {"text": text}), h("button", {"class": "tlink", "text": opts.action[0], "onclick": onclick_2}) if opts.action else None)
        box.append(t)
        def frame():
            return t.classList.add("in")
        requestAnimationFrame(frame)
        def later():
            t.classList.remove("in")
            def later_2():
                return t.remove()
            setTimeout(later_2, 300)
        setTimeout(later, opts.ms or 3200)
    UI.toast = toast_2
    def notify_2(text):
        UI.toast(text)
        try:
            if root.Notification and Notification.permission == "granted" and document.hidden:
                Notification("Flowbin", {"body": text})
        except Exception as e:
            # fine
            pass
    FB.notify = notify_2
    # ---------- popover menus ----------
    openMenu = None
    def close_menu():
        if openMenu:
            openMenu.remove()
            openMenu = None
    UI.closeMenu = close_menu
    # items: [{ label, icon, onclick, danger, sep, checked, disabled, sub }]
    def menu_2(anchor, items, o):
        UI.closeMenu()
        o = o or {}
        def map_it(it):
            if it.sep:
                return h("div", {"class": "msep"})
            if it.header:
                return h("div", {"class": "mhead", "text": it.header})
            def onclick_3(e):
                e.stopPropagation()
                UI.closeMenu()
                it.onclick and it.onclick(e)
            return h("button", {"class": "mitem" + (" danger" if it.danger else "") + (" on" if it.checked else ""), "role": "menuitem", "disabled": it.disabled, "onclick": onclick_3}, ico(it.icon) if it.icon else h("i", {"class": "msp"}), h("span", {"text": it.label}), ico("check", "mck") if it.checked else None, h("small", {"text": it.sub}) if it.sub else None)
        m = h("div", {"class": "menu", "role": "menu"}, items.map(map_it))
        document.body.append(m)
        openMenu = m
        UI.place(m, anchor, o)
        def later_3():
            return js("document.addEventListener('pointerdown', function off(e) { if (!m.contains(e.target)) { UI.closeMenu(); document.removeEventListener('pointerdown', off, true); } else document.addEventListener('pointerdown', off, { capture: true, once: true }); }, true)")
        setTimeout(later_3, 0)
        return m
    UI.menu = menu_2
    def place_2(el, anchor, o):
        o = o or {}
        el.style.position = "fixed"
        el.style.visibility = "hidden"
        def frame_2():
            r = anchor.getBoundingClientRect() if anchor.getBoundingClientRect else {"left": anchor.x, "right": anchor.x, "top": anchor.y, "bottom": anchor.y, "width": 0, "height": 0}
            w = el.offsetWidth
            hh = el.offsetHeight
            x = r.right - w if o.right else r.left
            y = r.bottom + 6
            if y + hh > innerHeight - 8:
                y = Math.max(8, r.top - hh - 6)
            x = Math.max(8, Math.min(innerWidth - w - 8, x))
            el.style.left = x + "px"
            el.style.top = y + "px"
            el.style.visibility = ""
        requestAnimationFrame(frame_2)
    UI.place = place_2
    # ---------- modals ----------
    def modal_2(title, body, o):
        o = o or {}
        def close():
            back.classList.remove("in")
            def later_4():
                return back.remove()
            setTimeout(later_4, 180)
            o.onclose and o.onclose()
            document.removeEventListener("keydown", esc, True)
        def esc(e):
            if e.key == "Escape":
                e.stopPropagation()
                close()
        box = h("div", {"class": "modal" + (" wide" if o.wide else ""), "role": "dialog", "aria-modal": "true", "aria-label": title}, h("div", {"class": "mhd"}, h("b", {"text": title}), h("button", {"class": "ibtn", "title": "Close", "aria-label": "Close", "onclick": close}, ico("x"))), h("div", {"class": "mbd"}, body), h("div", {"class": "mft"}, o.footer(close)) if o.footer else None)
        def onpointerdown_2(e):
            if e.target == back:
                close()
        back = h("div", {"class": "backdrop", "onpointerdown": onpointerdown_2}, box)
        document.body.append(back)
        def frame_3():
            return back.classList.add("in")
        requestAnimationFrame(frame_3)
        document.addEventListener("keydown", esc, True)
        f = box.querySelector("input, textarea, select")
        if f and not o.nofocus:
            def later_5():
                return f.focus()
            setTimeout(later_5, 40)
        return {"close": close, "box": box}
    UI.modal = modal_2
    def confirm_2(title, text, yes, danger):
        def fn_res(res):
            done = False
            def fin(v, close):
                if not done:
                    done = True
                    res(v)
                close and close()
            def onclose_2():
                return fin(False)
            def footer_2(close):
                def onclick_4():
                    return fin(False, close)
                def onclick_5():
                    return fin(True, close)
                return [h("button", {"class": "btn", "text": "Cancel", "onclick": onclick_4}), h("button", {"class": "btn " + ("danger" if danger else "pri"), "text": yes or "OK", "onclick": onclick_5})]
            UI.modal(title, h("p", {"class": "mtext", "text": text}), {"nofocus": True, "onclose": onclose_2, "footer": footer_2})
        return Promise(fn_res)
    UI.confirm = confirm_2
    def ask_2(title, label, value, ok):
        def fn_res_2(res):
            done = False
            inp = h("input", {"class": "inp", "value": value or "", "placeholder": label, "aria-label": label})
            def fin(v, close):
                if not done:
                    done = True
                    res(v)
                close and close()
            def onclose_3():
                return fin(None)
            def footer_3(close):
                def onclick_6():
                    return fin(None, close)
                def onclick_7():
                    return fin(inp.value, close)
                return [h("button", {"class": "btn", "text": "Cancel", "onclick": onclick_6}), h("button", {"class": "btn pri", "text": ok or "OK", "onclick": onclick_7})]
            m = UI.modal(title, inp, {"onclose": onclose_3, "footer": footer_3})
            def on_keydown(e):
                if e.key == "Enter":
                    fin(inp.value, m.close)
            inp.addEventListener("keydown", on_keydown)
        return Promise(fn_res_2)
    UI.ask = ask_2
    # ---------- Keydown ----------
    # draws Keydown text into an element; [[Page title]] becomes a link; unknown ::flowbin-db lines must be split out by the caller
    def wikify_2(text):
        def replace_all(all, t):
            p = FB.findPage(t.trim())
            exact = p and p.title.toLowerCase() == t.trim().toLowerCase()
            return "[" + t.trim() + "](#/p/" + p.id + ")" if exact else all
        return String(text or "").replace(regex(r"\[\[([^\]\n]+)\]\]", "g"), replace_all)
    UI.wikify = wikify_2
    def kd_2(el, text):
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
                raise Error("no engine")
        except Exception as e:
            el.textContent = src
            el.style.whiteSpace = "pre-wrap"
        for a in el.querySelectorAll("a[href^=\"#/\"]"):
            a.removeAttribute("target")
        return el
    UI.kd = kd_2
    # Dark Keydown: on a dark theme the style sheet inside Keydown.js is swapped for keydown-dark.css (made once by scripts/build_flowbin_dark.mjs)
    def kd_theme(dark):
        try:
            if root.Keydown and Keydown.injectStyles:
                Keydown.injectStyles()
            orig = document.getElementById("keydown-js-styles")
            if not orig:
                return
            link = document.getElementById("fb-kd-dark")
            if dark:
                if not link:
                    link = document.createElement("link")
                    link.id = "fb-kd-dark"
                    link.rel = "stylesheet"
                    link.href = "keydown-dark.css?v=20261219p"
                    def onload_2():
                        if not link.disabled:
                            orig.disabled = True
                    link.onload = onload_2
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
    UI.kdTheme = kd_theme
    # the small set of icons a page can wear
    def keep_n(n):
        return has(n)
    UI.PAGE_ICONS = ["file", "notebook", "book-open", "star", "rocket", "target", "calendar-days", "list-checks", "users", "lightbulb", "flag", "heart", "home", "folder", "database", "table", "chart-bar", "bot", "sparkles", "zap", "workflow", "code", "image", "music", "globe", "briefcase", "graduation-cap", "shopping-cart", "coffee", "sun", "moon", "lock"].filter(keep_n)
    def download_2(name, text, mime):
        b = Blob([text], {"type": mime or "text/plain"})
        a = h("a", {"href": URL.createObjectURL(b), "download": name.replace(regex(r"^.*\/", ""), "")})
        document.body.append(a)
        a.click()
        def later_6():
            URL.revokeObjectURL(a.href)
            a.remove()
        setTimeout(later_6, 500)
    UI.download = download_2
    # "Save to this computer": the browser's file picker when it has one, a download otherwise
    async def save_to_disk(name, text, mime):
        try:
            if root.showSaveFilePicker:
                ext = FB.extOf(name)
                hd = await showSaveFilePicker({"suggestedName": name.replace(regex(r"^.*\/", ""), ""), "types": [{"description": ext.toUpperCase() + " file", "accept": {[mime or "text/plain"]: ["." + ext]}}] if ext else undefined})
                w = await hd.createWritable()
                await w.write(text)
                await w.close()
                UI.toast("Saved " + hd.name + "!")
                return
        except Exception as e:
            if e.name == "AbortError":
                return
        UI.download(name, text, mime)
        UI.toast("Downloaded " + name.replace(regex(r"^.*\/", ""), "") + "!")
    UI.saveToDisk = save_to_disk
fn_root_gfya(window if typeof(window) != "undefined" else globalThis)
