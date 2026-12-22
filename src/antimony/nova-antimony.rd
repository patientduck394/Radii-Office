# radix: js
js("\"use strict\"")
# ========================================================
# ANTIMONY NOVA: the Nova layout for Antimony
# Antimony has no ribbon, so this layer is built for a Spaces app:
# a dock on the left (Spaces, Post, People, and quick switches),
# a top bar (the Space, its status, "Jump to anything", main actions),
# a floating Keydown capsule over the messages, flyout panels with tiles,
# and a status pill at the bottom.
# It drives the app's own functions and reads its own DOM, so every command still works.
# The layout is saved under localStorage "antimony_layout" ("nova" or anything else for the classic look).
# Icons: Vadivam first, then Gravity UI, then Lucide (see nova-icons.js for the notices).
# ========================================================
def _cbb2rg_1():
    js("'use strict'")
    KEY = "antimony_layout"
    ICONS = window.NovaIcons or {}
    on = False
    panelId = ""
    pinned = False
    palEl = None
    popEl = None
    root = None
    mo = None
    def _cbb2rg_2(s):
        def _cbb2rg_3(c):
            return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;", "'": "&#39;"}[c]
        return String("" if (s == None) else s).replace(regex("[&<>\"']", "g"), _cbb2rg_3)
    esc = _cbb2rg_2
    def _cbb2rg_4(id):
        return document.getElementById(id)
    $ = _cbb2rg_4
    def el(tag, cls, html):
        e = document.createElement(tag)
        if cls:
            e.className = cls
        if html != None:
            e.innerHTML = html
        return e
    def saved():
        try:
            return localStorage.getItem(KEY)
        except Exception as e:
            return None
    def save(v):
        try:
            localStorage.setItem(KEY, v)
        except Exception as e:
            pass
    # ---------- icons ----------
    def ic(name, cls):
        d = ICONS[name]
        if not d:
            return ("<svg class=\"an-ic" + ((" " + cls) if cls else "")) + "\" viewBox=\"0 0 24 24\" aria-hidden=\"true\"><circle cx=\"12\" cy=\"12\" r=\"3\" fill=\"currentColor\"/></svg>"
        if d[0] == "g":
            return ((("<svg class=\"an-ic an-g" + ((" " + cls) if cls else "")) + "\" viewBox=\"0 0 16 16\" fill=\"currentColor\" aria-hidden=\"true\">") + d[1]) + "</svg>"
        return ((("<svg class=\"an-ic" + ((" " + cls) if cls else "")) + "\" viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.8\" stroke-linecap=\"round\" stroke-linejoin=\"round\" aria-hidden=\"true\">") + d[1]) + "</svg>"
    # ---------- what the app can do (every item calls the app's own function) ----------
    def call(fn):
        def _cbb2rg_5():
            try:
                const f = window[fn]
                if (typeof(f)) == "function":
                    return f.apply(None, [].slice.call(arguments))
            except Exception as e:
                console.error(e)
        return _cbb2rg_5
    def _cbb2rg_6():
        f = window.openPostModal
        if f:
            f()
    def _cbb2rg_7():
        f = window.openSpaceModal
        if f:
            f()
    def _cbb2rg_8():
        f = window.openJoinModal
        if f:
            f()
    def _cbb2rg_9():
        f = window.openFilterModal
        if f:
            f()
    def _cbb2rg_10():
        f = window.toggleMentionBadges
        if f:
            f()
    def _cbb2rg_11():
        try:
            window.RadiiDocs and window.RadiiDocs.openDialog()
        except Exception as e:
            pass
    def _cbb2rg_12():
        f = window.switchName
        if f:
            f()
    def _cbb2rg_13():
        f = window.toggleTheme
        if f:
            f()
        sync()
    def _cbb2rg_14():
        f = window.toggleSound
        if f:
            f()
        sync()
    def _cbb2rg_15():
        b = $("invite-code")
        if b:
            b.click()
        toast("Invite link copied!")
    def _cbb2rg_16():
        setLayout("classic")
    A = {"post": _cbb2rg_6, "space": _cbb2rg_7, "join": _cbb2rg_8, "filter": _cbb2rg_9, "badges": _cbb2rg_10, "docs": _cbb2rg_11, "name": _cbb2rg_12, "theme": _cbb2rg_13, "sound": _cbb2rg_14, "invite": _cbb2rg_15, "classic": _cbb2rg_16}
    def inSpace():
        c = $("chat-view")
        return (not (not c)) and (c.style.display != "none")
    def isLight():
        return document.documentElement.getAttribute("data-theme") == "light"
    KD = [{"ic": "bold", "t": "Bold", "a": "**", "b": "**"}, {"ic": "italic", "t": "Italic", "a": "*", "b": "*"}, {"ic": "code", "t": "Code", "a": "`", "b": "`"}, {"ic": "orb", "t": "Gel orb", "a": "=Y=", "b": "=Y="}, {"ic": "chips", "t": "Chip", "a": "#G#", "b": "#"}, {"ic": "sparkle", "t": "Glow", "a": "~S~", "b": "~S~"}]
    # wrap the selection in the message box with Keydown marks (or drop a marked word in)
    def wrapInput(a, b):
        inp = $("send-input")
        if not inp:
            return
        inp.focus()
        s = inp.selectionStart or 0
        e = inp.selectionEnd or 0
        v = inp.value
        mid = v.slice(s, e) if (e > s) else "text"
        inp.value = (((v.slice(0, s) + a) + mid) + b) + v.slice(e)
        from_ = s + a.length
        inp.setSelectionRange(from_, from_ + mid.length)
        inp.dispatchEvent(new Event("input", {"bubbles": True}))
    # ---------- a little toast ----------
    def toast(msg):
        t = el("div", "an-toast", esc(msg))
        document.body.appendChild(t)
        def _cbb2rg_17():
            t.classList.add("out")
        setTimeout(_cbb2rg_17, 1500)
        def _cbb2rg_18():
            t.remove()
        setTimeout(_cbb2rg_18, 1900)
    # ---------- the DOM ----------
    def btn(cls, icon, label, title, fn):
        b = el("button", cls, ic(icon) + ((("<span class=\"an-lab\">" + esc(label)) + "</span>") if label else ""))
        b.type = "button"
        if title:
            b.title = title
        def _cbb2rg_19(e):
            e.stopPropagation()
            fn(e, b)
        b.addEventListener("click", _cbb2rg_19)
        return b
    let dock
    let bar
    let capsule
    let status
    let panel
    let nameEl
    let metaEl
    let connEl
    let meEl
    spaceBtns = {}
    def build():
        app = $("app-view")
        if (not app) or app.querySelector(".an"):
            return
        root = el("div", "an-root")
        # ----- dock -----
        dock = el("nav", "an an-dock")
        dock.id = "an-dock"
        dock.setAttribute("aria-label", "Antimony")
        logo = el("div", "an-logo", "<img src=\"favicon.svg\" alt=\"\">")
        logo.title = "Antimony"
        main = el("div", "an-dock-main")
        end = el("div", "an-dock-end")
        def _cbb2rg_20(g):
            def _cbb2rg_21():
                togglePanel(g[0])
            d = btn("an-d", g[1], g[2], g[3], _cbb2rg_21)
            d.dataset.panel = g[0]
            main.appendChild(d)
        [["spaces", "bubble", "Spaces", "Your Spaces"], ["post", "pen", "Post", "Posts and Keydown"], ["people", "user", "People", "Mentions, filter and profiles"]].forEach(_cbb2rg_20)
        soundB = btn("an-d an-soft", "music", "Sound", "Sounds on or off", A.sound)
        soundB.id = "an-sound"
        themeB = btn("an-d an-soft", "moon", "Theme", "Light or dark", A.theme)
        themeB.id = "an-theme"
        layB = btn("an-d an-soft", "layout", "Classic", "Back to the classic layout", A.classic)
        end.appendChild(soundB)
        end.appendChild(themeB)
        end.appendChild(layB)
        dock.appendChild(logo)
        dock.appendChild(main)
        dock.appendChild(end)
        # ----- top bar -----
        bar = el("header", "an an-bar")
        bar.id = "an-bar"
        left = el("div", "an-bar-l")
        nameEl = el("div", "an-spacename", "Pick a Space")
        metaEl = el("span", "an-chip an-meta")
        connEl = el("span", "an-chip an-conn", "<i class=\"an-dot\"></i><span>Connecting</span>")
        left.appendChild(nameEl)
        left.appendChild(metaEl)
        left.appendChild(connEl)
        search = el("button", "an-search", ((ic("search") + "<span>Jump to anything</span><kbd>") + ("⌘" if regex("Mac", "i").test(navigator.platform) else "Ctrl ")) + "K</kbd>")
        search.type = "button"
        search.addEventListener("click", openPalette)
        right = el("div", "an-bar-r")
        newPost = btn("an-bb an-withlab an-primary", "pen", "New Post", "Compose a post with Keydown formatting", A.post)
        newPost.id = "an-newpost"
        inv = btn("an-bb", "link", "", "Copy the invite link", A.invite)
        inv.id = "an-invite"
        meEl = btn("an-bb an-withlab", "user", "…", "Switch name", A.name)
        meEl.id = "an-me"
        right.appendChild(newPost)
        right.appendChild(inv)
        right.appendChild(meEl)
        bar.appendChild(left)
        bar.appendChild(search)
        bar.appendChild(right)
        # ----- capsule: Keydown helpers for the message box -----
        capsule = el("div", "an an-capsule")
        capsule.id = "an-capsule"
        cin = el("div", "an-capsule-in")
        cin.appendChild(el("span", "an-clabel", "Keydown"))
        def _cbb2rg_22(k):
            def _cbb2rg_23():
                wrapInput(k.a, k.b)
            b = btn("an-t an-tile-ic", k.ic, "", (((k.t + ": ") + k.a) + "text") + k.b, _cbb2rg_23)
            cin.appendChild(b)
        KD.forEach(_cbb2rg_22)
        cin.appendChild(el("span", "an-csep"))
        cin.appendChild(btn("an-t an-tile-sm", "pen", "New Post", "Open the full post editor", A.post))
        capsule.appendChild(cin)
        def _cbb2rg_24(e):
            e.preventDefault()
        capsule.addEventListener("mousedown", _cbb2rg_24)
        # ----- status pill -----
        status = el("footer", "an an-status")
        status.id = "an-status"
        # ----- panel -----
        panel = el("aside", "an an-panel")
        panel.id = "an-panel"
        panel.hidden = True
        def _cbb2rg_25(n):
            app.appendChild(n)
        [dock, bar, capsule, status, panel].forEach(_cbb2rg_25)
        document.addEventListener("mousedown", outside, True)
        document.addEventListener("keydown", keys, True)
    # ---------- panels ----------
    def tile(cls, icon, label, hint, fn):
        b = el("button", "an-t " + cls, ((((ic(icon) + "<span class=\"an-tx\"><b>") + esc(label)) + "</b>") + ((("<small>" + esc(hint)) + "</small>") if hint else "")) + "</span>")
        b.type = "button"
        def _cbb2rg_26(e):
            e.stopPropagation()
            fn(e)
        b.addEventListener("click", _cbb2rg_26)
        return b
    def section(title):
        return el("div", "an-sec", esc(title))
    def spaceRows():
        out = []
        def _cbb2rg_27(row):
            b = row.querySelector(".space-btn")
            if not b:
                return
            sp = b.querySelector("span")
            small = sp and sp.querySelector("small")
            code = small.textContent if small else ""
            name = (sp.firstChild and sp.firstChild.textContent.replace(regex("^#\\s*", ""), "")) if sp else b.textContent
            badge = b.querySelector(".mention-badge")
            def _cbb2rg_28():
                b.click()
            def _cbb2rg_29():
                x = row.querySelector(".leave-btn")
                if x:
                    x.click()
            out.push({"name": name or "Space", "code": code, "active": b.classList.contains("active"), "banned": b.classList.contains("banned"), "badge": badge.textContent if badge else "", "open": _cbb2rg_28, "leave": _cbb2rg_29})
        document.querySelectorAll("#space-list .space-row").forEach(_cbb2rg_27)
        return out
    def fillPanel():
        if not panelId:
            return
        titles = {"spaces": ["Spaces", "bubble", "Everything you belong to"], "post": ["Post", "pen", "Write and format"], "people": ["People", "user", "Mentions and profiles"]}
        t = titles[panelId]
        panel.innerHTML = ""
        head = el("div", "an-panel-h", ((((ic(t[1]) + "<h3>") + esc(t[0])) + "</h3><small>") + esc(t[2])) + "</small>")
        def _cbb2rg_30():
            pinned = not pinned
            fillPanel()
        pin = btn("an-t an-tile-ic an-pinb" + (" on" if pinned else ""), "pin", "", "Unpin the panel" if pinned else "Keep the panel open", _cbb2rg_30)
        cl = btn("an-t an-tile-ic", "x", "", "Close", closePanel)
        head.appendChild(pin)
        head.appendChild(cl)
        panel.appendChild(head)
        body = el("div", "an-panel-b")
        panel.appendChild(body)
        if panelId == "spaces":
            const rows = spaceRows()
            const wrap = el("div", "an-card")
            wrap.appendChild(section("Your Spaces"))
            if not rows.length:
                wrap.appendChild(el("p", "an-empty", "No Spaces yet! Create one or join with a code!"))
            def _cbb2rg_31(r):
                line = el("div", "an-srow")
                b = el("button", ("an-t an-space" + (" on" if r.active else "")) + (" ban" if r.banned else ""), (((((ic("hash") + "<span class=\"an-tx\"><b>") + esc(r.name)) + "</b><small>") + esc(r.code)) + "</small></span>") + ((("<em class=\"an-badge\">" + esc(r.badge)) + "</em>") if r.badge else ""))
                b.type = "button"
                def _cbb2rg_32():
                    r.open()
                    if not pinned:
                        closePanel()
                b.addEventListener("click", _cbb2rg_32)
                def _cbb2rg_33():
                    r.leave()
                    setTimeout(fillPanel, 120)
                x = btn("an-t an-tile-ic an-leave", "x", "", "Leave " + r.name, _cbb2rg_33)
                line.appendChild(b)
                line.appendChild(x)
                wrap.appendChild(line)
            rows.forEach(_cbb2rg_31)
            body.appendChild(wrap)
            const acts = el("div", "an-card")
            acts.appendChild(section("Add"))
            const g = el("div", "an-grid")
            def _cbb2rg_34():
                A.space()
                closeIfLoose()
            g.appendChild(tile("an-tile-big", "plus", "Create a Space", "Moderate your own", _cbb2rg_34))
            def _cbb2rg_35():
                A.join()
                closeIfLoose()
            g.appendChild(tile("an-tile-big", "link", "Join with a code", "Look at a Space", _cbb2rg_35))
            acts.appendChild(g)
            body.appendChild(acts)
        elif panelId == "post":
            const c1 = el("div", "an-card")
            c1.appendChild(section("Compose"))
            const g1 = el("div", "an-grid")
            def _cbb2rg_36():
                A.post()
                closeIfLoose()
            g1.appendChild(tile("an-tile-big", "pen", "New Post", "The full post editor", _cbb2rg_36))
            if inSpace():
                def _cbb2rg_37():
                    A.invite()
                g1.appendChild(tile("an-tile-big", "link", "Copy invite", "Share this Space", _cbb2rg_37))
            c1.appendChild(g1)
            body.appendChild(c1)
            const c2 = el("div", "an-card")
            c2.appendChild(section("Keydown in your message"))
            const g2 = el("div", "an-grid an-g3")
            def _cbb2rg_38(k):
                def _cbb2rg_39():
                    wrapInput(k.a, k.b)
                g2.appendChild(tile("an-tile-sm", k.ic, k.t, (k.a + "text") + k.b, _cbb2rg_39))
            KD.forEach(_cbb2rg_38)
            c2.appendChild(g2)
            c2.appendChild(el("p", "an-note", "Pick words in the message box first, then press a style. Posts take every Keydown style!"))
            body.appendChild(c2)
        else:
            const c1 = el("div", "an-card")
            c1.appendChild(section("Mentions"))
            const g1 = el("div", "an-grid")
            const bd = $("mention-toggle")
            def _cbb2rg_40():
                A.badges()
                setTimeout(fillPanel, 80)
            g1.appendChild(tile("an-tile-big", "hash", "Mention badges", (bd.textContent.trim().slice(0, 28) or "Red counts on Spaces") if bd else "Red counts on Spaces", _cbb2rg_40))
            def _cbb2rg_41():
                A.filter()
                closeIfLoose()
            g1.appendChild(tile("an-tile-big", "user", "Mention filter", "Hide names from @ suggestions", _cbb2rg_41))
            c1.appendChild(g1)
            body.appendChild(c1)
            const c2 = el("div", "an-card")
            c2.appendChild(section("You"))
            const g2 = el("div", "an-grid")
            def _cbb2rg_42():
                A.name()
                closeIfLoose()
            g2.appendChild(tile("an-tile-big", "pencil", "Switch name", "Signed in as " + (($("me-name") or {}).textContent or "…"), _cbb2rg_42))
            def _cbb2rg_43():
                A.docs()
                closeIfLoose()
            g2.appendChild(tile("an-tile-big", "folder", "Saved profiles", "Open, copy, rename, delete", _cbb2rg_43))
            c2.appendChild(g2)
            body.appendChild(c2)
    def closeIfLoose():
        if not pinned:
            closePanel()
    def togglePanel(id):
        if panelId == id:
            closePanel()
            return
        panelId = id
        panel.hidden = False
        document.body.classList.add("an-panel-open")
        fillPanel()
        sync()
    def closePanel():
        panelId = ""
        if panel:
            panel.hidden = True
        document.body.classList.remove("an-panel-open")
        sync()
    def outside(e):
        if not on:
            return
        if (panelId and (not pinned)) and (not e.target.closest(".an-panel, .an-dock, .modal-overlay, #post-dock")):
            closePanel()
        if popEl and (not e.target.closest(".an-pop")):
            popEl.remove()
            popEl = None
    # ---------- the palette (Jump to anything) ----------
    def commandIndex():
        out = [{"l": "New Post", "i": "pen", "w": "Post", "run": A.post}, {"l": "Create a Space", "i": "plus", "w": "Spaces", "run": A.space}, {"l": "Join a Space with a code", "i": "link", "w": "Spaces", "run": A.join}, {"l": "Mention filter", "i": "user", "w": "People", "run": A.filter}, {"l": "Toggle mention badges", "i": "hash", "w": "People", "run": A.badges}, {"l": "Saved profiles", "i": "folder", "w": "People", "run": A.docs}, {"l": "Switch name", "i": "pencil", "w": "People", "run": A.name}, {"l": "Light or dark theme", "i": "moon" if isLight() else "sun", "w": "View", "run": A.theme}, {"l": "Sounds on or off", "i": "music", "w": "View", "run": A.sound}, {"l": "Classic layout", "i": "layout", "w": "Layout", "run": A.classic}]
        if inSpace():
            out.push({"l": "Copy invite link", "i": "link", "w": "This Space", "run": A.invite})
        def _cbb2rg_44(k):
            def _cbb2rg_45():
                wrapInput(k.a, k.b)
            out.push({"l": (((k.t + " ") + k.a) + "text") + k.b, "i": k.ic, "w": "Keydown", "run": _cbb2rg_45})
        KD.forEach(_cbb2rg_44)
        def _cbb2rg_46(r):
            out.push({"l": "Open # " + r.name, "i": "hash", "w": "Space " + r.code, "run": r.open})
        spaceRows().forEach(_cbb2rg_46)
        return out
    def openPalette():
        if palEl:
            closePalette()
            return
        palEl = el("div", "an an-pal-wrap")
        box = el("div", "an-pal", ("<div class=\"an-pal-in\">" + ic("search")) + "<input type=\"text\" placeholder=\"Jump to anything: a command, a Space, a Keydown style\" spellcheck=\"false\" autocomplete=\"off\"><kbd>Esc</kbd></div><div class=\"an-pal-list\"></div>")
        palEl.appendChild(box)
        document.body.appendChild(palEl)
        inp = box.querySelector("input")
        list = box.querySelector(".an-pal-list")
        items = []
        idx = 0
        all = commandIndex()
        def paint():
            q = inp.value.trim().toLowerCase()
            terms = q.split(regex("\\s+", "")) if q else []
            def _cbb2rg_47(c):
                h = ((c.l + " ") + c.w).toLowerCase()
                def _cbb2rg_48(t):
                    return h.indexOf(t) != (-1)
                return terms.every(_cbb2rg_48)
            items = all.filter(_cbb2rg_47).slice(0, 40)
            if idx >= items.length:
                idx = Math.max(0, items.length - 1)
            list.innerHTML = ""
            if not items.length:
                list.appendChild(el("div", "an-pal-none", "Nothing matches!"))
            def _cbb2rg_49(c, n):
                b = el("button", "an-pal-item" + (" kb" if (n == idx) else ""), ((((("<span class=\"an-pal-ic\">" + ic(c.i)) + "</span><span class=\"an-pal-l\">") + esc(c.l)) + "</span><em>") + esc(c.w)) + "</em>")
                b.type = "button"
                def _cbb2rg_50():
                    go(c)
                b.addEventListener("click", _cbb2rg_50)
                list.appendChild(b)
            items.forEach(_cbb2rg_49)
            k = list.querySelector(".kb")
            if k and k.scrollIntoView:
                k.scrollIntoView({"block": "nearest"})
        def go(c):
            closePalette()
            def _cbb2rg_51():
                try:
                    c.run()
                except Exception as e:
                    console.error(e)
            setTimeout(_cbb2rg_51, 30)
        def _cbb2rg_52():
            idx = 0
            paint()
        inp.addEventListener("input", _cbb2rg_52)
        def _cbb2rg_53(e):
            if e.key == "ArrowDown":
                idx = Math.min(items.length - 1, idx + 1)
                paint()
                e.preventDefault()
            elif e.key == "ArrowUp":
                idx = Math.max(0, idx - 1)
                paint()
                e.preventDefault()
            elif e.key == "Enter":
                if items[idx]:
                    go(items[idx])
                e.preventDefault()
        inp.addEventListener("keydown", _cbb2rg_53)
        def _cbb2rg_54(e):
            if e.target == palEl:
                closePalette()
        palEl.addEventListener("mousedown", _cbb2rg_54)
        paint()
        inp.focus()
    def closePalette():
        if palEl:
            palEl.remove()
            palEl = None
    def keys(e):
        if not on:
            return
        if (e.metaKey or e.ctrlKey) and (e.key.toLowerCase() == "k"):
            e.preventDefault()
            e.stopPropagation()
            openPalette()
        elif e.key == "Escape":
            if palEl:
                closePalette()
                e.stopPropagation()
            elif panelId and (not pinned):
                closePanel()
    # ---------- keep the bars in step with the app ----------
    def sync():
        if (not on) or (not bar):
            return
        inSp = inSpace()
        cn = $("chat-name")
        cm = $("chat-meta")
        nameEl.textContent = cn.textContent if (inSp and cn) else "Pick a Space"
        meta = cm.textContent.trim() if (inSp and cm) else ""
        metaEl.textContent = meta
        metaEl.hidden = not meta
        dot = $("conn-dot")
        lab = $("conn-label")
        live = dot and (not dot.classList.contains("off"))
        connEl.classList.toggle("ok", not (not live))
        connEl.querySelector("span").textContent = "Live" if live else ((lab.textContent.trim().replace(regex("…$", ""), "") or "Connecting") if lab else "Connecting")
        me = $("me-name")
        meEl.querySelector(".an-lab").textContent = me.textContent if me else "…"
        $("an-newpost").hidden = not inSp
        $("an-invite").hidden = not inSp
        capsule.hidden = not inSp
        document.body.classList.toggle("an-inspace", inSp)
        # status pill
        code = ($("invite-code") or {}).textContent or ""
        status.innerHTML = ((((((("<span class=\"an-sp" + (" ok" if live else "")) + "\"><i class=\"an-dot\"></i>") + esc(lab.textContent.trim() if lab else "")) + "</span>") + ((("<span class=\"an-sp\">" + esc(code)) + "</span>") if inSp else "")) + "<span class=\"an-sp\">") + esc(me.textContent if me else "")) + "</span>"
        # dock toggles
        def _cbb2rg_55(d):
            d.classList.toggle("on", d.dataset.panel == panelId)
        dock.querySelectorAll(".an-d[data-panel]").forEach(_cbb2rg_55)
        th = $("an-theme")
        if th:
            th.querySelector("svg").outerHTML = ic("moon" if isLight() else "sun")
        sd = $("an-sound")
        snd = document.querySelector(".sound-toggle")
        if sd:
            sd.classList.toggle("dim", not (not ((snd and regex("off|muted", "i").test((snd.className + " ") + (snd.title or ""))) and (not regex("Mute", "i").test(snd.title or "")))))
        if ((panelId == "spaces") and (not pinned)) or (panelId == "spaces"):
            # refreshed on mutation below
            pass
    # ---------- on / off ----------
    def enter():
        if on:
            return
        app = $("app-view")
        if not app:
            return
        on = True
        build()
        document.body.classList.add("an-nova")
        sync()
        def _cbb2rg_56():
            clearTimeout(enter._t)
            def _cbb2rg_57():
                sync()
                if panelId == "spaces":
                    fillPanel()
            enter._t = setTimeout(_cbb2rg_57, 60)
        mo = new MutationObserver(_cbb2rg_56)
        def _cbb2rg_58(id):
            n = $(id)
            if n:
                mo.observe(n, {"childList": True, "subtree": True, "characterData": True, "attributes": True})
        ["space-list", "chat-meta", "chat-name", "conn-label", "conn-dot", "me-name", "chat-view", "mention-toggle"].forEach(_cbb2rg_58)
        th = document.documentElement
        mo.observe(th, {"attributes": True, "attributeFilter": ["data-theme"]})
    def leave():
        if not on:
            return
        on = False
        closePalette()
        closePanel()
        if mo:
            mo.disconnect()
        document.removeEventListener("mousedown", outside, True)
        document.removeEventListener("keydown", keys, True)
        def _cbb2rg_59(n):
            n.remove()
        document.querySelectorAll(".an").forEach(_cbb2rg_59)
        document.body.classList.remove("an-nova", "an-inspace", "an-panel-open")
    def setLayout(l):
        save("nova" if (l == "nova") else "classic")
        if l == "nova":
            enter()
        else:
            leave()
        classicSwitch()
    # the way into Nova from the classic look: a button in the sidebar
    def classicSwitch():
        old = document.getElementById("an-to-nova")
        if old:
            old.remove()
        if on:
            return
        host = document.querySelector(".pad-selection-stack")
        if not host:
            return
        b = el("button", "action-btn", ("<svg class=\"btn-icon\" viewBox=\"0 0 24 24\" width=\"1em\" height=\"1em\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\">" + (ICONS.layout[1] if ICONS.layout else "")) + "</svg> Nova layout!")
        b.id = "an-to-nova"
        b.title = "Switch to the Nova layout!"
        b.type = "button"
        def _cbb2rg_60():
            setLayout("nova")
        b.addEventListener("click", _cbb2rg_60)
        lab = $("conn-label")
        host.insertBefore(b, lab or None)
    def init():
        classicSwitch()
        if (saved() is null) or (saved() == "nova"):
            enter()
    def _cbb2rg_61():
        setLayout("nova")
    def _cbb2rg_62():
        setLayout("classic")
    def _cbb2rg_63():
        return on
    window.AntimonyNova = {"enter": _cbb2rg_61, "leave": _cbb2rg_62, "isOn": _cbb2rg_63, "openPalette": openPalette}
    if document.readyState == "loading":
        document.addEventListener("DOMContentLoaded", init)
    else:
        init()
_cbb2rg_1()
