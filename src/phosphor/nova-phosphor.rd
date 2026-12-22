# radix: js
js("\"use strict\"")
# ========================================================
# PHOSPHOR NOVA
# A second layout for Phosphor, drawn from scratch (its own DOM and CSS, no shared components):
# a dock of Spaces on the left, a top bar, a Keydown capsule over the composer, flyout panels and a status pill.
# It drives the chat with the app's own buttons and functions, so every command still works.
# Stored under localStorage phosphor_layout ('nova'); icons come from nova-icons.js (Vadivam, then Gravity UI, then Lucide).
# ========================================================
def _cbnylo_1():
    js("'use strict'")
    KEY = "phosphor_layout"
    ICONS = window.NovaIcons or {}
    def _cbnylo_2(id):
        return document.getElementById(id)
    $ = _cbnylo_2
    def _cbnylo_3(s):
        def _cbnylo_4(c):
            return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c]
        return String("" if (s == None) else s).replace(regex("[&<>\"]", "g"), _cbnylo_4)
    esc = _cbnylo_3
    def el(tag, cls, html):
        n = document.createElement(tag)
        if cls:
            n.className = cls
        if html != None:
            n.innerHTML = html
        return n
    def ic(name, cls):
        d = ICONS[name] or ICONS.sparkle
        if not d:
            return ""
        if d[0] == "g":
            return ((("<svg class=\"phn-ic phn-g" + ((" " + cls) if cls else "")) + "\" viewBox=\"0 0 16 16\" fill=\"currentColor\" aria-hidden=\"true\">") + d[1]) + "</svg>"
        return ((("<svg class=\"phn-ic" + ((" " + cls) if cls else "")) + "\" viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.8\" stroke-linecap=\"round\" stroke-linejoin=\"round\" aria-hidden=\"true\">") + d[1]) + "</svg>"
    def call(fn):
        a = Array.prototype.slice.call(arguments, 1)
        try:
            if (typeof(window[fn])) == "function":
                return window[fn].apply(window, a)
        except Exception as e:
            console.error(e)
    def clickId(id):
        n = $(id)
        if n:
            n.click()
    built = False
    root = None
    flyName = ""
    flyEl = None
    palEl = None
    refs = {}
    # ---------- Keydown snippets: every tag here is one Phosphor already understands ----------
    SNIPS = [{"g": "Text", "items": [["Bold", "**", "**", "bold"], ["Italic", "*", "*", "italic"], ["Code", "`", "`", "code"], ["Spark", "&&", "&&", "sparkle"], ["Underline", "__", "__", "underline"], ["Wavy", "~_", "_~", "underline"], ["Strike", "-_", "_-", "strike"]]}, {"g": "Gel orbs", "items": [["Yellow", "=Y=", "=Y="], ["Red", "=R=", "=R="], ["Green", "=G=", "=G="], ["Cyan", "=C=", "=C="], ["Blue", "=B=", "=B="]]}, {"g": "Effects", "items": [["Green flash", "~G~", "~G~"], ["Liquid underline", "~U~", "~U~"], ["Glossy badge", "~B~", "~B~"], ["Cyber glow", "~S~", "~S~"], ["Liquid glow", "~L~", "~L~"], ["Embossed", "~E~", "~E~"], ["Neon ribbon", "~NE~", "~NE~"], ["Holo chip", "~HOLO~", "~HOLO~"]]}, {"g": "Chips", "items": [["Wax red", "~~R~", "~~"], ["Wax blue", "~~B~", "~~"], ["Tape red", "==R^", "=="], ["Tape blue", "==B^", "=="], ["Aero red", "++R+", "++"], ["Aero green", "++G+", "++"], ["Jelly red", "#/R/", "/"], ["Jelly blue", "#/B/", "/"], ["Tag red", "!#R#", "#"], ["Tag blue", "!#B#", "#"]]}]
    def insertKd(open, close):
        inp = $("send-input")
        if not inp:
            return
        a = inp.value.length if (inp.selectionStart == None) else inp.selectionStart
        b = a if (inp.selectionEnd == None) else inp.selectionEnd
        v = inp.value
        picked = v.slice(a, b)
        inner = picked or "text"
        inp.value = (((v.slice(0, a) + open) + inner) + close) + v.slice(b)
        inp.focus()
        s = a + open.length
        inp.setSelectionRange(s, s + inner.length)
        inp.dispatchEvent(new Event("input", {"bubbles": True}))
    # ---------- the commands (also what the search palette lists) ----------
    def commands():
        out = []
        def _cbnylo_5(s):
            def _cbnylo_6():
                s.go()
            out.push({"label": s.name, "where": "Space " + s.code, "icon": "hash", "run": _cbnylo_6})
        spaceRows().forEach(_cbnylo_5)
        def _cbnylo_7():
            call("openSpaceModal")
        out.push({"label": "New Space", "where": "Spaces", "icon": "plus", "run": _cbnylo_7})
        def _cbnylo_8():
            call("openJoinModal")
        out.push({"label": "Join a Space", "where": "Spaces", "icon": "link", "run": _cbnylo_8})
        def _cbnylo_9():
            clickId("file-input")
        out.push({"label": "Share a file", "where": "Share", "icon": "attach", "run": _cbnylo_9})
        def _cbnylo_10():
            clickId("folder-input")
        out.push({"label": "Share a folder as ZIP", "where": "Share", "icon": "folder", "run": _cbnylo_10})
        def _cbnylo_11():
            clickId("invite-code")
        out.push({"label": "Copy invite link", "where": "Space", "icon": "copy", "run": _cbnylo_11})
        def _cbnylo_12():
            call("toggleTheme")
        out.push({"label": "Light or dark", "where": "Settings", "icon": "moon" if document.body.classList.contains("light-theme") else "sun", "run": _cbnylo_12})
        def _cbnylo_13():
            call("toggleSound")
        out.push({"label": "Sound on or off", "where": "Settings", "icon": "music", "run": _cbnylo_13})
        def _cbnylo_14():
            call("toggleMentionBadges")
        out.push({"label": "Mention badges on or off", "where": "Settings", "icon": "tag", "run": _cbnylo_14})
        def _cbnylo_15():
            call("openFilterModal")
        out.push({"label": "Mention filter", "where": "Settings", "icon": "user", "run": _cbnylo_15})
        def _cbnylo_16():
            call("switchName")
        out.push({"label": "Switch name", "where": "Settings", "icon": "pencil", "run": _cbnylo_16})
        def _cbnylo_17():
            try:
                window.RadiiDocs.openDialog()
            except Exception as e:
                pass
        out.push({"label": "Saved profiles", "where": "Settings", "icon": "doc", "run": _cbnylo_17})
        def _cbnylo_18():
            setLayout("classic")
        out.push({"label": "Classic layout", "where": "Layout", "icon": "layout", "run": _cbnylo_18})
        def _cbnylo_19(g):
            def _cbnylo_20(it):
                def _cbnylo_21():
                    insertKd(it[1], it[2])
                out.push({"label": (((it[0] + "  ") + it[1]) + "text") + it[2], "where": "Keydown " + g.g, "icon": it[3] or "sparkle", "run": _cbnylo_21})
            g.items.forEach(_cbnylo_20)
        SNIPS.forEach(_cbnylo_19)
        return out
    # ---------- the Spaces, read from the app's own list ----------
    def spaceRows():
        rows = []
        def _cbnylo_22(r):
            b = r.querySelector(".space-btn")
            x = r.querySelector(".leave-btn")
            if not b:
                return
            sp = b.querySelector("span")
            sm = b.querySelector("small")
            code = (sm.firstChild.textContent.trim() if sm.firstChild else "") if sm else ""
            def _cbnylo_23(n):
                return n.nodeType == 3
            def _cbnylo_24(n):
                return n.textContent
            name = Array.prototype.filter.call(sp.childNodes, _cbnylo_23).map(_cbnylo_24).join("").replace(regex("^#\\s*", ""), "").trim() if sp else b.textContent.trim()
            bd = b.querySelector(".mention-badge")
            def _cbnylo_25():
                b.click()
            def _cbnylo_26():
                if x:
                    x.click()
            rows.push({"name": name or code, "code": code, "active": b.classList.contains("active"), "banned": b.classList.contains("banned"), "badge": bd.textContent if bd else "", "go": _cbnylo_25, "leave": _cbnylo_26})
        document.querySelectorAll("#space-list .space-row").forEach(_cbnylo_22)
        return rows
    def initials(n):
        w = String(n).trim().split(regex("\\s+", ""))
        return ((w[0] or "?")[0] + (w[1][0] if w[1] else ((w[0] or "")[1] or ""))).toUpperCase()
    def hue(s):
        h = 0
        cfor let i = 0; i < s.length; i += 1:
            h = ((h * 31) + s.charCodeAt(i)) % 360
        return h
    # ---------- build ----------
    def dockBtn(icon, label, title, fn):
        b = el("button", "phn-d", ((ic(icon) + "<span>") + esc(label)) + "</span>")
        b.type = "button"
        b.title = title or label
        def _cbnylo_27(e):
            e.stopPropagation()
            fn(b)
        b.addEventListener("click", _cbnylo_27)
        return b
    def barBtn(icon, title, fn, label):
        b = el("button", "phn-t phn-bb" + (" phn-wl" if label else ""), ic(icon) + ((("<span>" + esc(label)) + "</span>") if label else ""))
        b.type = "button"
        b.title = title
        def _cbnylo_28(e):
            e.stopPropagation()
            fn(b)
        b.addEventListener("click", _cbnylo_28)
        return b
    def build():
        if built:
            return
        app = $("app-view")
        if not app:
            return
        built = True
        root = el("div", "phn")
        # dock
        dock = el("aside", "phn-dock")
        logo = el("button", "phn-logo", "<img src=\"favicon-96.png\" alt=\"\">")
        logo.type = "button"
        logo.title = "Phosphor"
        def _cbnylo_29():
            closeFly()
        logo.addEventListener("click", _cbnylo_29)
        refs.spaces = el("div", "phn-spaces")
        refs.dockEnd = el("div", "phn-dock-end")
        def _cbnylo_30(b):
            toggleFly("keydown", b)
        refs.dockEnd.appendChild(dockBtn("sparkle", "Keydown", "Keydown styles for your message", _cbnylo_30))
        def _cbnylo_31(b):
            toggleFly("share", b)
        refs.dockEnd.appendChild(dockBtn("attach", "Share", "Share a file or a folder", _cbnylo_31))
        def _cbnylo_32():
            call("toggleTheme")
            setTimeout(sync, 60)
        refs.themeBtn = dockBtn("moon", "Theme", "Light or dark", _cbnylo_32)
        refs.dockEnd.appendChild(refs.themeBtn)
        def _cbnylo_33(b):
            toggleFly("more", b)
        more = dockBtn("gear", "More", "Settings and layout", _cbnylo_33)
        more.classList.add("phn-d-gray")
        refs.dockEnd.appendChild(more)
        dock.appendChild(logo)
        dock.appendChild(refs.spaces)
        dock.appendChild(refs.dockEnd)
        # top bar
        bar = el("header", "phn-bar")
        left = el("div", "phn-bar-l")
        refs.title = el("div", "phn-title", "Phosphor")
        refs.meta = el("div", "phn-meta", "Pick a Space to start talking!")
        tb = el("div", "phn-tb")
        tb.appendChild(refs.title)
        tb.appendChild(refs.meta)
        refs.dot = el("span", "phn-dot")
        refs.dot.title = "Connection! Click to retry!"
        def _cbnylo_34():
            call("reconnectNow")
        refs.dot.addEventListener("click", _cbnylo_34)
        left.appendChild(refs.dot)
        left.appendChild(tb)
        refs.invite = el("button", "phn-chip", ic("link") + "<span>Invite</span>")
        refs.invite.type = "button"
        refs.invite.title = "Copy invite link!"
        def _cbnylo_35():
            clickId("invite-code")
        refs.invite.addEventListener("click", _cbnylo_35)
        refs.net = el("button", "phn-chip phn-chip-b", "")
        refs.net.type = "button"
        refs.net.hidden = True
        def _cbnylo_36():
            call("editSpaceNet")
        refs.net.addEventListener("click", _cbnylo_36)
        search = el("button", "phn-search", ic("search") + "<span>Jump to anything</span><kbd>⌘K</kbd>")
        search.type = "button"
        def _cbnylo_37():
            openPalette()
        search.addEventListener("click", _cbnylo_37)
        right = el("div", "phn-bar-r")
        def _cbnylo_38():
            call("openSpaceModal")
        right.appendChild(barBtn("plus", "New Space", _cbnylo_38, "New"))
        def _cbnylo_39():
            call("openJoinModal")
        right.appendChild(barBtn("link", "Join a Space with a code", _cbnylo_39, "Join"))
        refs.me = el("button", "phn-me", "?")
        refs.me.type = "button"
        refs.me.title = "Switch name"
        def _cbnylo_40():
            call("switchName")
        refs.me.addEventListener("click", _cbnylo_40)
        right.appendChild(refs.me)
        bar.appendChild(left)
        bar.appendChild(refs.invite)
        bar.appendChild(refs.net)
        bar.appendChild(search)
        bar.appendChild(right)
        # status pill
        refs.status = el("div", "phn-status", "<span class=\"phn-st-dot\"></span><span class=\"phn-st-t\">Connecting…</span>")
        def _cbnylo_41():
            call("reconnectNow")
        refs.status.addEventListener("click", _cbnylo_41)
        root.appendChild(dock)
        root.appendChild(bar)
        root.appendChild(refs.status)
        app.insertBefore(dock, app.firstChild)
        app.insertBefore(bar, dock.nextSibling)
        app.appendChild(refs.status)
        root = app
        buildCapsule()
        wire()
        sync()
    def buildCapsule():
        cv = $("chat-view")
        anchor = cv and cv.querySelector(".composer-anchor")
        if (not cv) or (not anchor):
            return
        cap = el("div", "phn-cap")
        quick = [["bold", "**", "**", "Bold"], ["italic", "*", "*", "Italic"], ["code", "`", "`", "Code"], ["strike", "-_", "_-", "Strike"], ["sparkle", "&&", "&&", "Spark"]]
        def _cbnylo_42(q):
            b = el("button", "phn-t phn-ci", ic(q[0]))
            b.type = "button"
            b.title = (((q[3] + "  ") + q[1]) + "text") + q[2]
            def _cbnylo_43(e):
                e.preventDefault()
            b.addEventListener("mousedown", _cbnylo_43)
            def _cbnylo_44():
                insertKd(q[1], q[2])
            b.addEventListener("click", _cbnylo_44)
            cap.appendChild(b)
        quick.forEach(_cbnylo_42)
        cap.appendChild(el("i", "phn-sep"))
        def _cbnylo_45(o):
            b = el("button", "phn-t phn-ci phn-orb", ("<i style=\"background:" + o[3]) + "\"></i>")
            b.type = "button"
            b.title = (((o[2] + "  ") + o[0]) + "text") + o[1]
            def _cbnylo_46(e):
                e.preventDefault()
            b.addEventListener("mousedown", _cbnylo_46)
            def _cbnylo_47():
                insertKd(o[0], o[1])
            b.addEventListener("click", _cbnylo_47)
            cap.appendChild(b)
        [["=Y=", "=Y=", "Yellow orb", "#eab308"], ["=R=", "=R=", "Red orb", "#ef4444"], ["=G=", "=G=", "Green orb", "#22c55e"], ["=C=", "=C=", "Cyan orb", "#06b6d4"], ["=B=", "=B=", "Blue orb", "#3b82f6"]].forEach(_cbnylo_45)
        cap.appendChild(el("i", "phn-sep"))
        all = el("button", "phn-t phn-wl phn-ci", ic("chips") + "<span>All styles</span>")
        all.type = "button"
        def _cbnylo_48(e):
            e.stopPropagation()
            toggleFly("keydown", all)
        all.addEventListener("click", _cbnylo_48)
        cap.appendChild(all)
        f1 = el("button", "phn-t phn-ci", ic("attach"))
        f1.type = "button"
        f1.title = "Share a file"
        def _cbnylo_49():
            clickId("file-input")
        f1.addEventListener("click", _cbnylo_49)
        f2 = el("button", "phn-t phn-ci", ic("folder"))
        f2.type = "button"
        f2.title = "Share a folder as ZIP"
        def _cbnylo_50():
            clickId("folder-input")
        f2.addEventListener("click", _cbnylo_50)
        cap.appendChild(el("i", "phn-sep"))
        cap.appendChild(f1)
        cap.appendChild(f2)
        cv.insertBefore(cap, anchor)
        refs.cap = cap
    # ---------- flyouts ----------
    def closeFly():
        if flyEl:
            flyEl.remove()
            flyEl = None
        flyName = ""
        def _cbnylo_51(n):
            n.classList.remove("on")
        document.querySelectorAll(".phn-d.on").forEach(_cbnylo_51)
    def toggleFly(name, anchor):
        if flyName == name:
            closeFly()
            return
        closeFly()
        flyName = name
        f = el("div", "phn-fly")
        if name == "keydown":
            f.innerHTML = ("<div class=\"phn-fh\">" + ic("sparkle")) + "<b>Keydown</b><small>Tap a style to wrap your selection, or add it to the message</small></div>"
            def _cbnylo_52(g):
                const card = el("section", "phn-card", ("<h4>" + esc(g.g)) + "</h4>")
                const grid = el("div", "phn-grid")
                def _cbnylo_53(it):
                    t = el("button", "phn-t phn-tile", ((("<b>" + esc(it[0])) + "</b><code>") + esc((it[1] + "text") + it[2])) + "</code>")
                    t.type = "button"
                    def _cbnylo_54():
                        insertKd(it[1], it[2])
                    t.addEventListener("click", _cbnylo_54)
                    grid.appendChild(t)
                g.items.forEach(_cbnylo_53)
                card.appendChild(grid)
                f.appendChild(card)
            SNIPS.forEach(_cbnylo_52)
        elif name == "share":
            f.innerHTML = ("<div class=\"phn-fh\">" + ic("attach")) + "<b>Share</b><small>Files up to 8 MB</small></div>"
            const card = el("section", "phn-card")
            const grid = el("div", "phn-grid phn-grid1")
            def _cbnylo_55(r):
                t = el("button", "phn-t phn-row", ((((ic(r[0]) + "<span><b>") + r[1]) + "</b><small>") + r[2]) + "</small></span>")
                t.type = "button"
                def _cbnylo_56():
                    closeFly()
                    clickId(r[3])
                t.addEventListener("click", _cbnylo_56)
                grid.appendChild(t)
            [["attach", "Share a file", "Instant up to 2 MB, streaming to 8 MB", "file-input"], ["folder", "Share a folder", "Zipped on the spot, 8 MB max", "folder-input"]].forEach(_cbnylo_55)
            card.appendChild(grid)
            f.appendChild(card)
        elif name == "more":
            f.innerHTML = ("<div class=\"phn-fh\">" + ic("gear")) + "<b>More</b><small>Settings and layout</small></div>"
            const card = el("section", "phn-card")
            const grid = el("div", "phn-grid phn-grid1")
            def _cbnylo_57():
                call("toggleTheme")
            def _cbnylo_58():
                call("toggleSound")
            def _cbnylo_59():
                call("toggleMentionBadges")
            def _cbnylo_60():
                call("openFilterModal")
            def _cbnylo_61():
                call("switchName")
            def _cbnylo_62():
                try:
                    window.RadiiDocs.openDialog()
                except Exception as e:
                    pass
            def _cbnylo_63():
                setLayout("classic")
            def _cbnylo_64(r):
                t = el("button", "phn-t phn-row", ((((ic(r[0]) + "<span><b>") + r[1]) + "</b><small>") + r[2]) + "</small></span>")
                t.type = "button"
                def _cbnylo_65():
                    closeFly()
                    r[3]()
                    setTimeout(sync, 80)
                t.addEventListener("click", _cbnylo_65)
                grid.appendChild(t)
            [["moon", "Light or dark", "Switch the look", _cbnylo_57], ["music", "Sounds", "Mute or unmute the UI sounds", _cbnylo_58], ["tag", "Mention badges", "Red counts on Spaces", _cbnylo_59], ["user", "Mention filter", "Hide people from @ suggestions", _cbnylo_60], ["pencil", "Switch name", "Pick a different display name", _cbnylo_61], ["doc", "Saved profiles", "Open, copy, rename, delete", _cbnylo_62], ["layout", "Classic layout", "Go back to the original Phosphor", _cbnylo_63]].forEach(_cbnylo_64)
            card.appendChild(grid)
            f.appendChild(card)
        def _cbnylo_66(e):
            e.stopPropagation()
        f.addEventListener("click", _cbnylo_66)
        document.body.appendChild(f)
        flyEl = f
        if anchor and anchor.classList.contains("phn-d"):
            anchor.classList.add("on")
        r = anchor.getBoundingClientRect() if anchor else {"left": 80, "bottom": 100, "top": 100, "right": 80}
        w = f.offsetWidth
        h = f.offsetHeight
        x = r.right + 10
        y = r.top
        if anchor and (not anchor.classList.contains("phn-d")):
            x = Math.min((window.innerWidth - w) - 10, Math.max(10, r.left))
            y = (r.top - h) - 8
        if (y + h) > (window.innerHeight - 10):
            y = Math.max(10, (window.innerHeight - h) - 10)
        if y < 10:
            y = 10
        f.style.left = x + "px"
        f.style.top = y + "px"
    # ---------- the search palette (⌘K) ----------
    def closePalette():
        if palEl:
            palEl.remove()
            palEl = None
    def openPalette():
        closePalette()
        closeFly()
        all = commands()
        wrap = el("div", "phn-pal-back")
        box = el("div", "phn-pal", ("<div class=\"phn-pal-in\">" + ic("search")) + "<input type=\"text\" placeholder=\"Jump to a Space, a command, a Keydown style…\" aria-label=\"Jump to anything\"><kbd>esc</kbd></div><div class=\"phn-pal-list\"></div>")
        wrap.appendChild(box)
        document.body.appendChild(wrap)
        palEl = wrap
        inp = box.querySelector("input")
        list = box.querySelector(".phn-pal-list")
        idx = 0
        shown = []
        def paint():
            q = inp.value.trim().toLowerCase()
            def _cbnylo_67(c):
                return (not q) or (((c.label + " ") + c.where).toLowerCase().indexOf(q) != (-1))
            shown = all.filter(_cbnylo_67).slice(0, 40)
            if idx >= shown.length:
                idx = Math.max(0, shown.length - 1)
            list.innerHTML = ""
            if not shown.length:
                list.appendChild(el("div", "phn-pal-none", "Nothing matches yet!"))
            def _cbnylo_68(c, i):
                b = el("button", "phn-pal-item" + (" kb" if (i == idx) else ""), ((((("<span class=\"phn-pal-ic\">" + ic(c.icon)) + "</span><span class=\"phn-pal-l\">") + esc(c.label)) + "</span><em>") + esc(c.where)) + "</em>")
                b.type = "button"
                def _cbnylo_69():
                    run(c)
                b.addEventListener("click", _cbnylo_69)
                def _cbnylo_70():
                    idx = i
                    paintSel()
                b.addEventListener("mousemove", _cbnylo_70)
                list.appendChild(b)
            shown.forEach(_cbnylo_68)
        def paintSel():
            def _cbnylo_71(n, i):
                n.classList.toggle("kb", i == idx)
            Array.prototype.forEach.call(list.children, _cbnylo_71)
            k = list.querySelector(".kb")
            if k and k.scrollIntoView:
                k.scrollIntoView({"block": "nearest"})
        def run(c):
            closePalette()
            try:
                c.run()
            except Exception as e:
                console.error(e)
            setTimeout(sync, 80)
        def _cbnylo_72():
            idx = 0
            paint()
        inp.addEventListener("input", _cbnylo_72)
        def _cbnylo_73(e):
            if e.key == "ArrowDown":
                idx = Math.min(shown.length - 1, idx + 1)
                paintSel()
                e.preventDefault()
            elif e.key == "ArrowUp":
                idx = Math.max(0, idx - 1)
                paintSel()
                e.preventDefault()
            elif e.key == "Enter":
                if shown[idx]:
                    run(shown[idx])
                e.preventDefault()
            elif e.key == "Escape":
                closePalette()
        inp.addEventListener("keydown", _cbnylo_73)
        def _cbnylo_74(e):
            if e.target == wrap:
                closePalette()
        wrap.addEventListener("mousedown", _cbnylo_74)
        paint()
        inp.focus()
    # ---------- keep Nova in step with the app ----------
    queued = False
    def sync():
        if not built:
            return
        queued = False
        light = document.body.classList.contains("light-theme")
        # spaces
        rows = spaceRows()
        def _cbnylo_75(r):
            return (((r.code + r.name) + r.active) + r.badge) + r.banned
        sig = rows.map(_cbnylo_75).join("|")
        if refs.sig != sig:
            refs.sig = sig
            refs.spaces.innerHTML = ""
            def _cbnylo_76(r):
                b = el("button", ("phn-sp" + (" on" if r.active else "")) + (" ban" if r.banned else ""), (((("<b style=\"--h:" + hue(r.code + r.name)) + "\">") + esc(initials(r.name))) + "</b>") + ((("<i class=\"phn-badge\">" + esc(r.badge)) + "</i>") if r.badge else ""))
                b.type = "button"
                b.title = ((r.name + "  ·  ") + r.code) + "\nRight-click to leave"
                def _cbnylo_77():
                    closeFly()
                    r.go()
                    setTimeout(sync, 60)
                b.addEventListener("click", _cbnylo_77)
                def _cbnylo_78(e):
                    e.preventDefault()
                    r.leave()
                    setTimeout(sync, 60)
                b.addEventListener("contextmenu", _cbnylo_78)
                refs.spaces.appendChild(b)
            rows.forEach(_cbnylo_76)
            const add = el("button", "phn-sp phn-sp-add", ic("plus"))
            add.type = "button"
            add.title = "New Space"
            def _cbnylo_79():
                call("openSpaceModal")
            add.addEventListener("click", _cbnylo_79)
            const join = el("button", "phn-sp phn-sp-add", ic("link"))
            join.type = "button"
            join.title = "Join a Space with a code"
            def _cbnylo_80():
                call("openJoinModal")
            join.addEventListener("click", _cbnylo_80)
            refs.spaces.appendChild(add)
            refs.spaces.appendChild(join)
        # title and meta
        cv = $("chat-view")
        live = cv and (cv.style.display != "none")
        nm = $("chat-name")
        mt = $("chat-meta")
        refs.title.textContent = nm.textContent if (live and nm) else "Phosphor"
        refs.meta.textContent = mt.textContent if (live and mt) else "Pick a Space on the left, or make one!"
        refs.meta.title = refs.meta.textContent
        refs.invite.style.display = "" if live else "none"
        inv = $("invite-code")
        if inv and live:
            refs.invite.querySelector("span").textContent = ("Invite " + inv.textContent.replace(regex("^Invite:\\s*", ""), "")) if inv.textContent.replace(regex("^Invite:\\s*", ""), "") else "Invite"
        nc = $("net-chip")
        refs.net.hidden = not ((live and nc) and (not nc.hidden))
        if not refs.net.hidden:
            refs.net.textContent = nc.textContent
        # connection
        dot = $("conn-dot")
        on = dot.classList.contains("on") if dot else False
        refs.dot.classList.toggle("on", on)
        lab = $("conn-label")
        refs.status.classList.toggle("on", on)
        refs.status.querySelector(".phn-st-t").textContent = (lab.textContent if lab else "") + (("  ·  " + nm.textContent) if (live and nm) else "")
        me = $("me-name")
        refs.me.textContent = initials(me.textContent) if me else "?"
        refs.me.title = ("You are " + (me.textContent if me else "?")) + " (tap to switch name)"
        # theme button
        tb = refs.themeBtn
        tb.innerHTML = ic("moon" if light else "sun") + "<span>Theme</span>"
        if refs.cap:
            refs.cap.style.display = "" if live else "none"
    def queue():
        if queued:
            return
        queued = True
        requestAnimationFrame(sync)
    def wire():
        def _cbnylo_81(id, opts):
            n = $(id)
            if n:
                new MutationObserver(queue).observe(n, opts)
        watch = _cbnylo_81
        watch("space-list", {"childList": True, "subtree": True, "attributes": True, "characterData": True})
        watch("chat-name", {"childList": True, "characterData": True, "subtree": True})
        watch("chat-meta", {"childList": True, "characterData": True, "subtree": True})
        watch("invite-code", {"childList": True, "characterData": True, "subtree": True})
        watch("conn-dot", {"attributes": True})
        watch("conn-label", {"childList": True, "characterData": True, "subtree": True})
        watch("me-name", {"childList": True, "characterData": True, "subtree": True})
        watch("chat-view", {"attributes": True, "attributeFilter": ["style"]})
        watch("net-chip", {"attributes": True, "childList": True, "characterData": True, "subtree": True})
        new MutationObserver(queue).observe(document.body, {"attributes": True, "attributeFilter": ["class"]})
        def _cbnylo_82():
            if flyEl:
                closeFly()
        document.addEventListener("click", _cbnylo_82)
        def _cbnylo_83(e):
            if not document.body.classList.contains("ph-nova"):
                return
            if (e.metaKey or e.ctrlKey) and ((e.key == "k") or (e.key == "K")):
                e.preventDefault()
                if palEl:
                    closePalette()
                else:
                    openPalette()
            elif e.key == "Escape":
                closeFly()
                closePalette()
        document.addEventListener("keydown", _cbnylo_83)
        setInterval(sync, 1500)
    # ---------- the layout switch ----------
    def getLayout():
        try:
            return "classic" if (localStorage.getItem(KEY) == "classic") else "nova"
        except Exception as e:
            return "nova"
    def setLayout(l):
        try:
            localStorage.setItem(KEY, l)
        except Exception as e:
            pass
        apply(l)
    def apply(l):
        document.body.classList.toggle("ph-nova", l == "nova")
        if l == "nova":
            build()
            sync()
        else:
            closeFly()
            closePalette()
        sw = document.getElementById("phn-switch")
        if sw:
            sw.querySelector("span").textContent = "Classic layout" if (l == "nova") else "Nova layout"
    # a button in the classic sidebar, so the new layout can be found (and left again)
    def addSwitch():
        stack = document.querySelector(".aero-sidebar .pad-selection-stack")
        if (not stack) or document.getElementById("phn-switch"):
            return
        b = el("button", "action-btn", "<span>Nova layout</span>")
        b.id = "phn-switch"
        b.type = "button"
        b.title = "Switch between the Nova layout and the classic one"
        def _cbnylo_84():
            setLayout("classic" if (getLayout() == "nova") else "nova")
        b.addEventListener("click", _cbnylo_84)
        lab = document.getElementById("conn-label")
        stack.insertBefore(b, lab)
    def boot():
        addSwitch()
        apply(getLayout())
    window.PhosphorNova = {"set": setLayout, "get": getLayout, "openPalette": openPalette}
    if document.readyState == "loading":
        document.addEventListener("DOMContentLoaded", boot)
    else:
        boot()
_cbnylo_1()
