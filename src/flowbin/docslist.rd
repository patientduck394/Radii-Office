# radix: js
# Flowbin Docslist (Unlicense / CC0): a class-style board. A Docslist holds items (info, links, files, shared pages, private worksheets) that open big when clicked.
# Items marked as assignments can be inbooked: sent to the Inbooks list, which only staff (and the sender) can read.
# The lists live in the workspace settings as "dl:<list>" and "dl:<list>:<item>", so they sync like everything else. Private worksheets and Inbooks live on the server.
def _cb3yql_1(root):
    js("'use strict'")
    FB = root.Flowbin
    UI = FB.ui
    h = UI.h
    ico = UI.ico
    C = lambda: FB.cloud
    COLORS = ["#6fd42f", "#3d8bff", "#ff8a1f", "#b06bff", "#22d3ee", "#ff5c7a", "#f5c542"]
    uid = lambda: Math.random().toString(36).slice(2, 9)
    @arrow
    def _cb3yql_2():
        try:
            return not (not C().readOnly())
        except Exception as e:
            return False
    ro = _cb3yql_2
    cloud = lambda: (C().mode == "cloud") and (not (not C().user))
    meUser = lambda: (C() and C().user) or {}
    @arrow
    def _cb3yql_3():
        if not cloud():
            return True
        u = meUser()
        if C().role == "owner":
            return True
        p = ((C().members or {}).people or []).find(lambda x: String(x.id) == String(u.id))
        return not (not (p and p.staff))
    staffNow = _cb3yql_3
    @arrow
    def _cb3yql_4(u):
        try:
            const x = new URL(String(u or "").trim(), location.href)
            return x.href if regex("^https?:$", "").test(x.protocol) else ""
        except Exception as e:
            return ""
    safeUrl = _cb3yql_4
    settings = lambda: FB.settings()
    S = lambda k, v: FB.setSetting(k, v)
    lists = lambda: Object.keys(settings()).filter(lambda k: regex("^dl:[\\w.-]+$", "").test(k) and settings()[k]).map(lambda k: settings()[k]).sort(lambda a, b: (a.created or 0) - (b.created or 0))
    listOf = lambda id: settings()["dl:" + id] or None
    itemsOf = lambda lid: Object.keys(settings()).filter(lambda k: k.startsWith(("dl:" + lid) + ":") and settings()[k]).map(lambda k: settings()[k])
    itemOf = lambda lid, iid: settings()[(("dl:" + lid) + ":") + iid] or None
    @arrow
    def _cb3yql_5():
        out = []
        for l in lists():
            for it in itemsOf(l.id):
                if it.assign:
                    out.push({"l": l, "it": it})
        return out
    allAssignments = _cb3yql_5
    KIND = {"link": ["link", "Link"], "file": ["file", "File"], "page": ["users", "Shared page"], "work": ["lock", "Private worksheet"]}
    typeOf = lambda it: "Assignment" if it.assign else ("Material" if (it.atts or []).length else "Info")
    @arrow
    def _cb3yql_6(d):
        if not d:
            return ""
        return "Due " + UI.fmtDate(d)
    dueText = _cb3yql_6
    isLate = lambda it, mine: not (not (((it.assign and it.due) and (it.due < FB.today())) and (not mine)))
    @arrow
    def _cb3yql_7(hash):
        location.hash = hash
    go = _cb3yql_7
    lan = lambda w: h("img", {"class": "lanmark", "src": "brand/assets/lan-brown.svg", "width": w, "height": Math.round(w * 0.642), "alt": "Lan, the otter"})
    # ---------- the server side: private copies and inbooks ----------
    API = lambda p: (("/api/w/" + C().wid) + "/dl") + p
    lsKey = lambda l, i: (((("flowbin_dlwork_" + (C().wid or "local")) + "_") + l) + "_") + i
    async def _cb3yql_8(l, i, start):
        v = None
        if cloud():
            try:
                const r = await C().api(API((("/work?list=" + encodeURIComponent(l)) + "&item=") + encodeURIComponent(i)), "GET")
                v = r.content
            except Exception as e:
                v = None
        else:
            try:
                v = localStorage.getItem(lsKey(l, i))
            except Exception as e:
                v = None
        return (start or "") if (v == None) else v
    async def _cb3yql_9(l, i, text):
        if cloud():
            await C().api(API("/work"), "PUT", {"list": l, "item": i, "content": text})
        else:
            try:
                localStorage.setItem(lsKey(l, i), text)
            except Exception as e:
                raise new Error("This browser has no room left to keep your work.")
    Work = {"get": _cb3yql_8, "put": _cb3yql_9}
    mineCache = None
    staffCount = 0
    async def loadInbooks():
        if not cloud():
            return {"staff": True, "inbooks": []}
        r = await C().api(API("/inbooks"), "GET")
        mineCache = new Map()
        for b in r.inbooks:
            if String(b.user_id) == String(meUser().id):
                mineCache.set((b.list_id + "/") + b.item_id, b)
        staffCount = r.inbooks.filter(lambda b: b.status == "submitted").length if r.staff else 0
        paintBadge()
        return r
    def paintBadge():
        for e in document.querySelectorAll(".dlbadge"):
            e.textContent = String(staffCount) if staffCount else ""
            e.hidden = not staffCount
    mineFor = lambda l, i: (mineCache.get((l + "/") + i) if mineCache else None) or None
    STATUS = {"submitted": ["Inbooked", "c-blue"], "returned": ["Returned", "c-orange"], "done": ["Done", "c-green"]}
    statusTag = lambda b: h("span", {"class": "tagc " + STATUS[b.status][1], "text": STATUS[b.status][0]}) if b else None
    # what an item sends when it is inbooked: the person's own work and what they attached
    async def compose(l, it, note):
        parts = []
        for a in it.atts or []:
            if a.kind == "work":
                parts.push((("## " + (a.title or "My work")) + "\n\n") + (await Work.get(l.id, (it.id + "-") + a.id, a.template)))
            elif a.kind == "page":
                const p = FB.get(a.ref)
                if p:
                    parts.push((("## " + p.title) + " (shared page)\n\n") + (p.body or ""))
            elif a.kind == "file":
                const f = FB.listFiles().find(lambda x: x.id == a.ref)
                if f:
                    parts.push((("## " + f.name) + " (file)\n\n") + String(f.content or ""))
        text = parts.join("\n\n")
        if note:
            text = (("> " + note.replace(regex("\\n", "g"), "\n> ")) + "\n\n") + text
        return text.trim() or "(Marked as handed in.)"
    async def inbook(pairs, note):
        if not cloud():
            UI.toast("Inbooks need a shared workspace you are signed in to. Staff cannot see work kept only on this device.", {"bad": True, "ms": 7000})
            return False
        items = []
        js(r"""for (const { l, it } of pairs) items.push({ list: l.id, item: it.id, listTitle: l.title, title: it.title, kind: (it.atts || []).some((a) => a.kind === 'work') ? 'work' : 'text', content: await compose(l, it, note) });""")
        # 'work' is only a label here: the text above already holds the person's own copy
        for x in items:
            x.kind = "text" if (x.kind == "work") else x.kind
        try:
            const r = await C().api(API("/inbook"), "POST", {"items": items})
            await loadInbooks()
            UI.toast("Sent to Inbooks!" if (r.done.length == 1) else (r.done.length + " assignments sent to Inbooks!"))
            return True
        except Exception as e:
            UI.toast(e.message or "Could not send that.", {"bad": True})
            return False
    # ---------- your apps' documents, through the read-only documents bridge (docs-bridge.html on radii-office.com) ----------
    @arrow
    def _cb3yql_10():
        frame = None
        ready = None
        seq = 0
        origin = ""
        pend = new Map()
        url = lambda: root.RADII_DOCS_BRIDGE or ((location.origin + "/docs-bridge.html") if regex("^(localhost|127\\.0\\.0\\.1)$", "").test(location.hostname) else ((location.origin + "/docs-bridge") if (regex("(^|\\.)radii-office\\.(com|pages\\.dev)$", "").test(location.hostname) and (not regex("^flowbin\\.", "").test(location.hostname))) else "https://radii-office.com/docs-bridge"))
        # the clean address: the .html one redirects, and the redirect would lose the frame rule
        def open():
            if ready:
                return ready
            @arrow
            def _cb3yql_11(ok, no):
                u = new URL(url(), location.href)
                origin = u.origin
                @arrow
                def _cb3yql_12():
                    ready = None
                    if frame:
                        frame.remove()
                    frame = None
                    no(new Error("Your apps did not answer."))
                t = setTimeout(_cb3yql_12, 9000)
                @arrow
                def _cb3yql_13(e):
                    if e.origin != origin:
                        return
                    m = e.data
                    if (not m) or (m.docs != 1):
                        return
                    if m.event == "ready":
                        clearTimeout(t)
                        ok()
                        return
                    p = pend.get(m.id)
                    if p:
                        pend.delete(m.id)
                        if m.ok:
                            p.ok(m)
                        else:
                            p.no(new Error(m.error or "That did not work."))
                root.addEventListener("message", _cb3yql_13)
                frame = document.createElement("iframe")
                frame.hidden = True
                frame.setAttribute("aria-hidden", "true")
                frame.title = "Radii documents"
                frame.src = u.href
                document.body.append(frame)
            ready = new Promise(_cb3yql_11)
            return ready
        async def ask(op, extra):
            await open()
            @arrow
            def _cb3yql_14(ok, no):
                js(r"""const id = ++seq;""")
                declare id
                pend.set(id, {"ok": ok, "no": no})
                frame.contentWindow.postMessage(Object.assign({"docs": 1, "id": id, "op": op}, extra or {}), origin)
                @arrow
                def _cb3yql_15():
                    if pend.delete(id):
                        no(new Error("Your apps did not answer."))
                setTimeout(_cb3yql_15, 9000)
            return new Promise(_cb3yql_14)
        return {"ask": ask}
    Bridge = _cb3yql_10()
    # ---------- the home screen: every list ----------
    def homeView():
        el = h("div", {"class": "screen dlscreen"})
        @arrow
        def _cb3yql_16():
            el.textContent = ""
            ls = lists()
            can = not ro()
            el.append(h("div", {"class": "scrhead"}, h("div", {"class": "dlheadwrap"}, lan(54), h("div", {}, h("h1", {"text": "Docslist"}), h("p", {"class": "muted", "text": "Boards of documents, links and work. Open an item to enlarge it. Assignments can be inbooked for staff to read."}))), h("div", {"class": "row gap"}, h("button", {"class": "btn pri", "onclick": lambda: editList()}, ico("plus"), " New list") if can else None, h("button", {"class": "btn", "onclick": lambda: go("#/inbooks")}, ico("inbox"), " Inbooks"))))
            up = allAssignments().filter(lambda x: not mineFor(x.l.id, x.it.id)).sort(lambda a, b: String(a.it.due or "9999").localeCompare(String(b.it.due or "9999"))).slice(0, 6)
            if up.length:
                @arrow
                def _cb3yql_18(x):
                    @arrow
                    def _cb3yql_19():
                        go("#/docslist/" + x.l.id)
                        setTimeout(lambda: openItem(x.l, x.it), 60)
                    return h("button", {"class": "dlsrow", "onclick": _cb3yql_19}, h("i", {"class": "dldot", "style": "background:" + x.l.color}), h("span", {"class": "dlst", "text": x.it.title}), h("small", {"class": "muted", "text": x.l.title}), h("span", {"class": "tagc " + ("c-red" if isLate(x.it, None) else "c-gray"), "text": dueText(x.it.due)}) if x.it.due else None)
                el.append(h("section", {"class": "card dlsoon"}, h("h3", {"text": "To hand in"}), up.map(_cb3yql_18)))
            if not ls.length:
                el.append(h("div", {"class": "empty"}, lan(110), h("p", {"text": "No Docslists yet."}), h("p", {"class": "muted", "text": "Make one for a class, a project or a team. Add items, attach links and files, and mark the ones people should hand in." if can else "Nothing has been shared with you yet."}), h("button", {"class": "btn pri", "onclick": lambda: editList()}, "Make the first list") if can else None))
                return
            @arrow
            def _cb3yql_20(l):
                its = itemsOf(l.id)
                asg = its.filter(lambda i: i.assign)
                return h("button", {"class": "dlcard", "style": "--dl:" + l.color, "onclick": lambda: go("#/docslist/" + l.id), "aria-label": "Open " + l.title}, h("div", {"class": "dlband"}, ico("graduation-cap")), h("div", {"class": "dlcb"}, h("b", {"text": l.title}), h("p", {"class": "muted sm", "text": l.desc or "No description"}), h("small", {"class": "muted", "text": ((its.length + " item") + ("" if (its.length == 1) else "s")) + (((" · " + asg.length) + " to hand in") if asg.length else "")})))
            el.append(h("div", {"class": "dlgrid"}, ls.map(_cb3yql_20)))
        draw = _cb3yql_16
        draw()
        @arrow
        def _cb3yql_21():
            pass
        loadInbooks().then(draw).catch(_cb3yql_21)
        @arrow
        def _cb3yql_22(k):
            if not el.isConnected:
                off()
                return
            if (k == "settings") or (k == "restore"):
                draw()
        off = FB.subscribe(_cb3yql_22)
        return el
    def editList(l):
        cur = l or {"id": uid(), "title": "", "desc": "", "color": COLORS[0], "created": Date.now()}
        t = h("input", {"class": "inp", "value": cur.title, "placeholder": "For example: Biology, period 3", "aria-label": "List name"})
        d = h("textarea", {"class": "inp", "rows": 3, "placeholder": "What is this list for?", "aria-label": "Description"})
        d.value = cur.desc or ""
        col = cur.color
        cols = h("div", {"class": "hpick"})
        @arrow
        def _cb3yql_23():
            cols.textContent = ""
            @arrow
            def _cb3yql_25(c):
                @arrow
                def _cb3yql_26():
                    col = c
                    paint()
                return cols.append(h("button", {"class": "hp" + (" on" if (c == col) else ""), "style": "background:" + c, "aria-label": "Color " + c, "onclick": _cb3yql_26}))
            COLORS.forEach(_cb3yql_25)
        paint = _cb3yql_23
        paint()
        @arrow
        def _cb3yql_29(close):
            @arrow
            async def _cb3yql_30():
                if await UI.confirm("Delete this list?", "The list and all its items are removed for everyone. Work that was inbooked stays with the staff.", "Delete", True):
                    for k in Object.keys(settings()):
                        if (k == ("dl:" + l.id)) or k.startsWith(("dl:" + l.id) + ":"):
                            S(k, None)
                    close()
                    go("#/docslist")
            @arrow
            def _cb3yql_31():
                n = t.value.trim()
                if not n:
                    t.focus()
                    return
                S("dl:" + cur.id, Object.assign({}, cur, {"title": n.slice(0, 80), "desc": d.value.trim().slice(0, 300), "color": col, "by": (cur.by or meUser().display) or "Someone"}))
                close()
                if not l:
                    go("#/docslist/" + cur.id)
            return [h("button", {"class": "btn danger", "onclick": _cb3yql_30}, "Delete") if l else None, h("span", {"class": "grow"}), h("button", {"class": "btn", "text": "Cancel", "onclick": close}), h("button", {"class": "btn pri", "text": "Save", "onclick": _cb3yql_31})]
        UI.modal("Edit list" if l else "New Docslist", h("div", {"class": "hform"}, t, d, h("label", {"class": "muted sm", "text": "Color"}), cols), {"footer": _cb3yql_29})
    # ---------- one list ----------
    def listView(lid):
        el = h("div", {"class": "screen dlscreen"})
        q = ""
        @arrow
        def _cb3yql_32():
            l = listOf(lid)
            el.textContent = ""
            if not l:
                el.append(h("div", {"class": "empty"}, h("p", {"text": "That list is gone."}), h("button", {"class": "btn", "onclick": lambda: go("#/docslist")}, "Back to Docslist")))
                return
            can = not ro()
            its = itemsOf(lid)
            asg = its.filter(lambda i: i.assign)
            el.append(h("div", {"class": "dlhero", "style": "--dl:" + l.color}, h("button", {"class": "linkbtn", "onclick": lambda: go("#/docslist")}, "← All lists"), h("h1", {"text": l.title}), h("p", {"text": l.desc}) if l.desc else None, h("div", {"class": "row gap wrap"}, h("button", {"class": "btn pri", "onclick": lambda: editItem(l)}, ico("plus"), " Add item") if can else None, h("button", {"class": "btn", "onclick": lambda: inbookAll(asg.map(lambda it: {"l": l, "it": it}))}, ico("send"), " Inbook all assignments") if asg.length else None, h("button", {"class": "btn", "onclick": lambda: editList(l)}, ico("pencil"), " Edit list") if can else None, h("button", {"class": "btn", "onclick": lambda: go("#/inbooks")}, ico("inbox"), " Inbooks"))))
            @arrow
            def _cb3yql_33(e):
                q = e.target.value
                paintItems()
            search = h("input", {"class": "inp dlsearch", "type": "search", "placeholder": "Search this list", "aria-label": "Search this list", "value": q, "oninput": _cb3yql_33})
            box = h("div", {"class": "dlitems"})
            el.append(search, box)
            def paintItems():
                box.textContent = ""
                s = q.trim().toLowerCase()
                shown = its.filter(lambda i: (not s) or ((((i.title + " ") + (i.text or "")) + " ") + (i.topic or "")).toLowerCase().includes(s)).sort(lambda a, b: (b.created or 0) - (a.created or 0))
                if not shown.length:
                    box.append(h("p", {"class": "muted pad", "text": "Nothing matches that." if its.length else ("This list is empty. Add the first item!" if can else "Nothing here yet.")}))
                    return
                topics = [*new Set(shown.map(lambda i: i.topic or ""))].sort(lambda a, b: (-1) if (a == "") else (1 if (b == "") else a.localeCompare(b)))
                for tp in topics:
                    if tp:
                        box.append(h("h3", {"class": "dltopic", "text": tp}))
                    for it in shown.filter(lambda i: (i.topic or "") == tp):
                        const mine = mineFor(lid, it.id)
                        const a0 = it.atts or []
                        box.append(h("button", {"class": "dlitem", "style": "--dl:" + l.color, "onclick": lambda: openItem(l, it)}, h("span", {"class": "dlic"}, ico("clipboard-check" if it.assign else ("paperclip" if a0.length else "megaphone"))), h("span", {"class": "dlmain"}, h("b", {"text": it.title}), h("small", {"class": "muted", "text": (it.text or "").replace(regex("[#*_`>\\[\\]]", "g"), "").slice(0, 110) or a0.map(lambda a: KIND[a.kind][1] if KIND[a.kind] else "").join(", ")})), h("span", {"class": "dlmeta"}, h("span", {"class": "tagc " + ("c-red" if isLate(it, mine) else "c-gray"), "text": typeOf(it) + ((" · " + dueText(it.due)) if it.due else "")}) if it.assign else h("span", {"class": "tagc", "text": typeOf(it)}), statusTag(mine), h("small", {"class": "muted", "text": a0.length + " attached"}) if a0.length else None)))
            paintItems()
        draw = _cb3yql_32
        draw()
        @arrow
        def _cb3yql_34():
            pass
        loadInbooks().then(draw).catch(_cb3yql_34)
        @arrow
        def _cb3yql_35(k):
            if not el.isConnected:
                off()
                return
            if (((k == "settings") or (k == "restore")) or (k == "file")) or (k == "page-edit"):
                if not el.querySelector(".dlsearch:focus"):
                    draw()
        off = FB.subscribe(_cb3yql_35)
        return el
    async def inbookAll(pairs):
        if not pairs.length:
            UI.toast("There are no assignments to inbook.")
            return
        if not (await UI.confirm("Inbook all assignments?", ((((("This sends " + pairs.length) + " assignment") + ("" if (pairs.length == 1) else "s")) + " with your current work to the Inbooks list, where staff can read ") + ("it" if (pairs.length == 1) else "them")) + ". You can inbook again later if you change something.", "Inbook all")):
            return
        if await inbook(pairs, ""):
            const el = document.querySelector(".dlscreen")
            if el:
                FB.emit("settings")
    # ---------- add or edit an item ----------
    def editItem(l, it):
        cur = JSON.parse(JSON.stringify(it)) if it else {"id": uid(), "list": l.id, "title": "", "text": "", "topic": "", "assign": False, "due": "", "atts": [], "created": Date.now(), "by": meUser().display or "Someone"}
        t = h("input", {"class": "inp", "value": cur.title, "placeholder": "Title", "aria-label": "Title"})
        tx = h("textarea", {"class": "inp", "rows": 5, "placeholder": "Instructions or information (Keydown works here)", "aria-label": "Text"})
        tx.value = cur.text or ""
        topics = [*new Set(itemsOf(l.id).map(lambda i: i.topic).filter(Boolean))]
        tp = h("input", {"class": "inp", "value": cur.topic or "", "list": "dltopics", "placeholder": "Topic (optional)", "aria-label": "Topic"})
        dl = h("datalist", {"id": "dltopics"}, topics.map(lambda x: h("option", {"value": x})))
        as_ = h("input", {"type": "checkbox", "id": "dlasg"})
        as_.checked = not (not cur.assign)
        due = h("input", {"class": "inp", "type": "date", "value": cur.due or "", "aria-label": "Due date"})
        attBox = h("div", {"class": "dlatts"})
        @arrow
        def _cb3yql_36():
            attBox.textContent = ""
            for a in cur.atts:
                @arrow
                def _cb3yql_37():
                    cur.atts = cur.atts.filter(lambda x: x != a)
                    paintAtts()
                attBox.append(h("div", {"class": "dlatt"}, ico(KIND[a.kind][0]), h("span", {"class": "dlatn"}, h("b", {"text": a.title or KIND[a.kind][1]}), h("small", {"class": "muted", "text": (KIND[a.kind][1] + ((" · " + a.url) if (a.kind == "link") else "")) + ((" · from " + a.from) if a.from else "")})), h("button", {"class": "ibtn", "title": "Remove", "aria-label": "Remove " + (a.title or "attachment"), "onclick": _cb3yql_37}, ico("x"))))
            if not cur.atts.length:
                attBox.append(h("p", {"class": "muted sm", "text": "Nothing attached yet."}))
        paintAtts = _cb3yql_36
        paintAtts()
        addBar = h("div", {"class": "row gap wrap"}, h("button", {"class": "btn sm", "onclick": lambda: addAtt("link")}, ico("link"), " Link"), h("button", {"class": "btn sm", "onclick": lambda: addAtt("file")}, ico("file"), " File"), h("button", {"class": "btn sm", "onclick": lambda: addAtt("page")}, ico("users"), " Shared page"), h("button", {"class": "btn sm", "onclick": lambda: addAtt("work")}, ico("lock"), " Private worksheet"), h("button", {"class": "btn sm pri", "onclick": lambda: fromApp()}, ico("upload"), " Insert from an app"))
        # insert a document you have been working on in one of your apps (Writeout, Bitbook, Humidnotes). It can stay ONE live shared copy in this workspace,
        # or become a copy for each person that they can inbook. (A file from this computer, a file in Files and a page are the "more" sources.)
        def fromApp():
            SRC = [["apps", "Your apps"], ["upload", "A file from this computer"], ["file", "A file in Files"], ["page", "A page here"]]
            srcKey = "apps"
            chosen = None
            upText = ""
            upName = ""
            tabs = h("div", {"class": "sp-tabs dltabs", "role": "tablist"})
            pick = h("div", {"class": "dlpick"})
            nm = h("input", {"class": "inp", "placeholder": "Name shown on the item", "aria-label": "Name"})
            mode = lambda v, title, sub, on: h("label", {"class": "checkrow dlmode"}, h("input", {"type": "radio", "name": "dlmode", "value": v, "checked": not (not on)}), h("span", {}, h("b", {"text": title}), h("small", {"class": "muted", "text": " " + sub})))
            modes = h("div", {"class": "dlmodes"}, mode("shared", "Collaborative", "One live copy in this workspace that everyone who can edit works on together.", True), mode("copy", "A copy for each person", "Everyone gets their own private copy that they can inbook."))
            fsel = None
            psel = None
            @arrow
            def _cb3yql_38():
                tabs.textContent = ""
                js(r"""SRC.forEach(([k, t]) => tabs.append(h('button', { class: srcKey === k ? 'on' : '', role: 'tab', 'aria-selected': String(srcKey === k), onclick: () => { srcKey = k; chosen = null; drawTabs(); draw(); } }, t)));""")
            drawTabs = _cb3yql_38
            async def draw():
                pick.textContent = ""
                fsel = psel = None
                if srcKey == "apps":
                    const status = h("p", {"class": "muted sm", "text": "Looking for your documents…"})
                    const q = h("input", {"class": "inp dlsearch", "type": "search", "placeholder": "Search your documents", "aria-label": "Search your documents"})
                    const list = h("div", {"class": "dlappl", "role": "listbox", "aria-label": "Your documents"})
                    pick.append(q, status, list)
                    let docs = []
                    try:
                        docs = (await Bridge.ask("list")).items
                    except Exception as e:
                        status.textContent = ("Could not reach your apps (" + (e.message or "no answer")) + "). Open Flowbin at radii-office.com or flowbin.radii-office.com in the same browser you write in."
                        return
                    if srcKey != "apps":
                        return
                    @arrow
                    def _cb3yql_39():
                        s = q.value.trim().toLowerCase()
                        list.textContent = ""
                        shown = docs.filter(lambda d: (not s) or ((d.title + " ") + d.appName).toLowerCase().includes(s))
                        status.textContent = ((((docs.length + " document") + ("" if (docs.length == 1) else "s")) + " found in Writeout, Bitbook and Humidnotes. Pick one.") if shown.length else "Nothing matches that.") if docs.length else "No documents yet. Write something in Writeout, Bitbook or Humidnotes in this browser and it shows up here."
                        for d in shown:
                            @arrow
                            def _cb3yql_40():
                                chosen = d
                                if (not nm.value.trim()) or nm.dataset.auto:
                                    nm.value = d.title
                                    nm.dataset.auto = "1"
                                paint()
                            list.append(h("button", {"class": "dlappr" + (" on" if (chosen == d) else ""), "role": "option", "aria-selected": String(chosen == d), "onclick": _cb3yql_40}, h("span", {"class": "tagc c-gray", "text": d.appName}), h("span", {"class": "dlappt"}, h("b", {"text": d.title}), h("small", {"class": "muted", "text": ((d.chars or 0) + " characters") + ((" · " + UI.ago(d.modified)) if d.modified else "")}))))
                    const paint = _cb3yql_39
                    q.addEventListener("input", paint)
                    paint()
                elif srcKey == "upload":
                    @arrow
                    async def _cb3yql_41():
                        f = up.files[0]
                        if not f:
                            return
                        if f.size > 400000:
                            UI.toast("That file is too big. Keep it under about 400 KB of text.", {"bad": True})
                            up.value = ""
                            return
                        const t = await f.text()
                        if t.includes("\u0000"):
                            UI.toast("That looks like a picture or program, not a text document.", {"bad": True})
                            up.value = ""
                            return
                        upText = t
                        upName = f.name
                        if not nm.value.trim():
                            nm.value = f.name
                    const up = h("input", {"type": "file", "class": "inp", "aria-label": "Choose a file", "accept": ".kd,.md,.txt,.csv,.tsv,.json,.html,.css,.js,.tk,.kn,.ka,.kh,.ks,.kv,.kc,text/*,application/json", "onchange": _cb3yql_41})
                    pick.append(up)
                elif srcKey == "file":
                    const fs = FB.listFiles()
                    if not fs.length:
                        pick.append(h("p", {"class": "muted sm", "text": "There are no files in this workspace yet."}))
                    else:
                        fsel = h("select", {"class": "sel", "aria-label": "File"}, fs.map(lambda x: h("option", {"value": x.id, "text": x.name})))
                        pick.append(fsel)
                else:
                    const ps = Object.values(FB.pages()).filter(lambda p: (not p.trashed) and (p.type != "database"))
                    if not ps.length:
                        pick.append(h("p", {"class": "muted sm", "text": "There are no pages yet."}))
                    else:
                        psel = h("select", {"class": "sel", "aria-label": "Page"}, ps.map(lambda x: h("option", {"value": x.id, "text": x.title or "Untitled"})))
                        pick.append(psel)
            @arrow
            def _cb3yql_42(n):
                have = new Set(FB.listFiles().map(lambda x: x.name.toLowerCase()))
                if not have.has(n.toLowerCase()):
                    return n
                m = regex("^(.*?)(\\.[^.]*)?$", "").exec(n)
                cfor let i = 2; i < 99; i += 1:
                    const c = (((m[1] + " (") + i) + ")") + (m[2] or "")
                    if not have.has(c.toLowerCase()):
                        return c
                return n
            uniqueName = _cb3yql_42
            drawTabs()
            draw()
            @arrow
            def _cb3yql_44(close):
                @arrow
                async def _cb3yql_45(ev):
                    shared = document.querySelector("input[name=\"dlmode\"]:checked").value == "shared"
                    text = ""
                    name = ""
                    page = None
                    file = None
                    if srcKey == "apps":
                        if not chosen:
                            UI.toast("Pick a document first.", {"bad": True})
                            return
                        ev.target.disabled = True
                        try:
                            const r = await Bridge.ask("read", {"app": chosen.app, "doc": chosen.doc, "tab": chosen.tab})
                            text = r.text
                        except Exception as e:
                            ev.target.disabled = False
                            UI.toast(e.message or "Could not read that document.", {"bad": True})
                            return
                        name = chosen.title.replace(regex("[\\\\/:*?\"<>|]+", "g"), "-") + ".kd"
                        ev.target.disabled = False
                    elif srcKey == "upload":
                        if not upName:
                            UI.toast("Choose a file first.", {"bad": True})
                            return
                        text = upText
                        name = upName
                    elif srcKey == "file":
                        if not fsel:
                            return
                        file = FB.listFiles().find(lambda x: x.id == fsel.value)
                        if not file:
                            return
                        text = String(file.content or "")
                        name = file.name
                    else:
                        if not psel:
                            return
                        page = FB.get(psel.value)
                        if not page:
                            return
                        text = String(page.body or "")
                        name = page.title or "Page"
                    title = nm.value.trim().slice(0, 80) or name
                    from_ = ((chosen.appName + ": ") + chosen.title) if (srcKey == "apps") else name
                    if shared:
                        if page:
                            cur.atts.push({"id": uid(), "kind": "page", "ref": page.id, "title": title, "from": from_})
                        else:
                            let f = file
                            if not f:
                                f = FB.writeFile(uniqueName(name), text, {"by": meUser().display or "you"}).file
                            cur.atts.push({"id": uid(), "kind": "file", "ref": f.id, "title": title, "from": from_})
                    else:
                        if text.length > 40000:
                            UI.toast("That document is too long to hand out as copies (about 40,000 characters). Make it collaborative instead.", {"bad": True, "ms": 6000})
                            return
                        cur.atts.push({"id": uid(), "kind": "work", "title": title, "template": text, "from": from_})
                    paintAtts()
                    close()
                return [h("button", {"class": "btn", "text": "Cancel", "onclick": close}), h("button", {"class": "btn pri", "text": "Insert", "onclick": _cb3yql_45})]
            UI.modal("Insert from an app", h("div", {"class": "hform"}, h("p", {"class": "muted sm", "text": "Pick a document you have been working on, then choose how people use it. Your original stays where it is."}), tabs, pick, nm, modes), {"wide": True, "footer": _cb3yql_44})
        def addAtt(kind):
            f = {"id": uid(), "kind": kind}
            let body
            nm = h("input", {"class": "inp", "placeholder": "Name shown on the item", "aria-label": "Name"})
            if kind == "link":
                const u = h("input", {"class": "inp", "placeholder": "https://", "aria-label": "Address"})
                body = [nm, u]
                @arrow
                def _cb3yql_46():
                    f.url = safeUrl(u.value)
                    return True if f.url else "Type a web address that starts with http:// or https://."
                f._get = _cb3yql_46
            elif kind == "file":
                const fs = FB.listFiles()
                if not fs.length:
                    UI.toast("There are no files in this workspace yet. Make one in Files first.", {"bad": True})
                    return
                const sel = h("select", {"class": "sel", "aria-label": "File"}, fs.map(lambda x: h("option", {"value": x.id, "text": x.name})))
                body = [h("p", {"class": "muted sm", "text": "Everyone in the workspace can open this file from the item."}), nm, sel]
                @arrow
                def _cb3yql_47():
                    f.ref = sel.value
                    if not nm.value.trim():
                        nm.value = (fs.find(lambda x: x.id == f.ref) or {}).name or ""
                    return True
                f._get = _cb3yql_47
            elif kind == "page":
                const ps = Object.values(FB.pages()).filter(lambda p: (not p.trashed) and (p.type != "database"))
                if not ps.length:
                    UI.toast("There are no pages yet.", {"bad": True})
                    return
                const sel = h("select", {"class": "sel", "aria-label": "Page"}, ps.map(lambda x: h("option", {"value": x.id, "text": x.title or "Untitled"})))
                body = [h("p", {"class": "muted sm", "text": "A shared page is one live copy. Everyone with edit rights works on the same page together."}), nm, sel]
                @arrow
                def _cb3yql_48():
                    f.ref = sel.value
                    if not nm.value.trim():
                        nm.value = (ps.find(lambda x: x.id == f.ref) or {}).title or ""
                    return True
                f._get = _cb3yql_48
            else:
                const tpl = h("textarea", {"class": "inp", "rows": 6, "placeholder": "Starting text for everyone (optional)", "aria-label": "Starting text"})
                body = [h("p", {"class": "muted sm", "text": "Each person gets their own private copy of this worksheet. Only they can see it until they inbook it."}), nm, tpl]
                @arrow
                def _cb3yql_49():
                    f.template = tpl.value.slice(0, 20000)
                    if not nm.value.trim():
                        nm.value = "Worksheet"
                    return True
                f._get = _cb3yql_49
            @arrow
            def _cb3yql_51(close):
                @arrow
                def _cb3yql_52():
                    r = f._get()
                    if r != True:
                        UI.toast(r, {"bad": True})
                        return
                    f.title = nm.value.trim().slice(0, 80)
                    del f._get
                    cur.atts.push(f)
                    paintAtts()
                    close()
                return [h("button", {"class": "btn", "text": "Cancel", "onclick": close}), h("button", {"class": "btn pri", "text": "Attach", "onclick": _cb3yql_52})]
            UI.modal("Attach " + KIND[kind][1].toLowerCase(), h("div", {"class": "hform"}, body), {"footer": _cb3yql_51})
        @arrow
        def _cb3yql_55(close):
            @arrow
            async def _cb3yql_56():
                if await UI.confirm("Delete this item?", "It is removed from the list for everyone.", "Delete", True):
                    S((("dl:" + l.id) + ":") + it.id, None)
                    close()
            @arrow
            def _cb3yql_57():
                n = t.value.trim()
                if not n:
                    t.focus()
                    return
                cur.title = n.slice(0, 120)
                cur.text = tx.value.slice(0, 20000)
                cur.topic = tp.value.trim().slice(0, 40)
                cur.assign = as_.checked
                cur.due = due.value or ""
                S((("dl:" + l.id) + ":") + cur.id, cur)
                close()
            return [h("button", {"class": "btn danger", "onclick": _cb3yql_56}, "Delete") if it else None, h("span", {"class": "grow"}), h("button", {"class": "btn", "text": "Cancel", "onclick": close}), h("button", {"class": "btn pri", "text": "Save", "onclick": _cb3yql_57})]
        UI.modal("Edit item" if it else ("Add item to " + l.title), h("div", {"class": "hform dlform"}, t, tx, tp, dl, h("label", {"class": "checkrow"}, as_, h("span", {"text": "This is an assignment (people can inbook it)"})), h("label", {"class": "muted sm", "text": "Due date (optional)"}), due, h("label", {"class": "muted sm", "text": "Attachments"}), attBox, addBar), {"wide": True, "footer": _cb3yql_55})
    # ---------- one item, enlarged ----------
    async def openItem(l, it):
        it = itemOf(l.id, it.id) or it
        body = h("div", {"class": "dlbig"})
        can = not ro()
        head = h("div", {"class": "dlbh"}, h("span", {"class": "tagc", "text": typeOf(it)}), h("span", {"class": "tagc c-gray", "text": it.topic}) if it.topic else None, h("span", {"class": "tagc " + ("c-red" if isLate(it, mineFor(l.id, it.id)) else "c-gray"), "text": dueText(it.due)}) if it.due else None, h("small", {"class": "muted", "text": (("Added by " + (it.by or "someone")) + " ") + UI.ago(it.created or Date.now())}))
        body.append(head)
        if it.text:
            body.append(UI.kd(h("div", {"class": "dltext pbody"}), it.text))
        note = h("textarea", {"class": "inp", "rows": 2, "placeholder": "Add a note for the staff (optional)", "aria-label": "Note for staff"})
        savers = []
        for a in it.atts or []:
            const sec = h("section", {"class": "dlatsec"}, h("div", {"class": "dlath"}, ico(KIND[a.kind][0]), h("b", {"text": a.title or KIND[a.kind][1]}), h("small", {"class": "muted", "text": KIND[a.kind][1]})))
            if a.kind == "link":
                const u = safeUrl(a.url)
                sec.append(h("a", {"class": "btn", "href": u, "target": "_blank", "rel": "noopener noreferrer"}, ico("globe"), " Open " + ((u.slice(0, 50) + "…") if (u.length > 50) else u)) if u else h("p", {"class": "muted", "text": "This link is not a safe web address."}))
            elif a.kind == "file":
                const f = FB.listFiles().find(lambda x: x.id == a.ref)
                if not f:
                    sec.append(h("p", {"class": "muted", "text": "This file was removed."}))
                elif not ro():
                    # collaborative: everyone who can edit works on this one live copy
                    const ta = h("textarea", {"class": "inp dlwork", "rows": 10, "aria-label": f.name})
                    ta.value = String(f.content or "")
                    let t = None
                    const stat = h("small", {"class": "muted", "text": "Shared copy. Changes save for everyone."})
                    @arrow
                    def _cb3yql_58():
                        stat.textContent = "Typing…"
                        clearTimeout(t)
                        @arrow
                        def _cb3yql_59():
                            FB.writeFile(f.name, ta.value)
                            stat.textContent = "Saved for everyone."
                        t = setTimeout(_cb3yql_59, 700)
                    ta.addEventListener("input", _cb3yql_58)
                    @arrow
                    def _cb3yql_60(k):
                        if not ta.isConnected:
                            sub()
                            return
                        if (k == "file") and (document.activeElement != ta):
                            const g = FB.listFiles().find(lambda x: x.id == a.ref)
                            if g and (g.content != ta.value):
                                ta.value = g.content
                    const sub = FB.subscribe(_cb3yql_60)
                    sec.append(h("p", {"class": "muted sm", "text": "Collaborative: everyone who can edit works on this one live file."}), ta, h("div", {"class": "row gap"}, h("button", {"class": "btn sm", "onclick": lambda: UI.download(f.name, ta.value)}, ico("download"), " Download"), stat))
                else:
                    const pre = h("pre", {"class": "dlpre"})
                    pre.textContent = String(f.content or "").slice(0, 6000) + ("\n…" if (String(f.content or "").length > 6000) else "")
                    sec.append(h("div", {"class": "row gap"}, h("button", {"class": "btn sm", "onclick": lambda: UI.download(f.name, f.content or "")}, ico("download"), " Download"), h("button", {"class": "btn sm", "onclick": lambda: go("#/files")}, "Open Files")), pre)
            elif a.kind == "page":
                const p = FB.get(a.ref)
                if (not p) or p.trashed:
                    sec.append(h("p", {"class": "muted", "text": "This page was removed."}))
                else:
                    @arrow
                    def _cb3yql_61():
                        document.querySelector(".backdrop") and document.querySelector(".backdrop").remove()
                        go("#/p/" + p.id)
                    sec.append(h("p", {"class": "muted sm", "text": "Shared page: everyone works on the same live copy."}), h("button", {"class": "btn", "onclick": _cb3yql_61}, ico("users"), " Open " + (p.title or "page")), UI.kd(h("div", {"class": "dlprev pbody"}), String(p.body or "").slice(0, 2500)))
            else:
                const key = (it.id + "-") + a.id
                const ta = h("textarea", {"class": "inp dlwork", "rows": 10, "aria-label": a.title or "My work", "disabled": True})
                const stat = h("small", {"class": "muted", "text": "Loading your copy…"})
                const prev = h("div", {"class": "dlprev pbody", "hidden": True})
                let timer = None
                let dirty = False
                let tab = "edit"
                @arrow
                async def _cb3yql_62():
                    clearTimeout(timer)
                    if not dirty:
                        return
                    dirty = False
                    stat.textContent = "Saving…"
                    try:
                        await Work.put(l.id, key, ta.value)
                        stat.textContent = "Saved. Only you can see this copy."
                    except Exception as e:
                        dirty = True
                        stat.textContent = e.message or "Could not save."
                const save = _cb3yql_62
                @arrow
                def _cb3yql_63():
                    dirty = True
                    stat.textContent = "Typing…"
                    clearTimeout(timer)
                    timer = setTimeout(save, 900)
                ta.addEventListener("input", _cb3yql_63)
                @arrow
                def _cb3yql_64():
                    tab = "view" if (tab == "edit") else "edit"
                    if tab == "view":
                        UI.kd(prev, ta.value)
                    ta.hidden = tab == "view"
                    prev.hidden = tab == "edit"
                    tog.textContent = "Back to writing" if (tab == "view") else "Preview"
                const tog = h("button", {"class": "btn sm", "onclick": _cb3yql_64}, "Preview")
                sec.append(h("p", {"class": "muted sm", "text": ((("Your own copy of " + a.from) + ". ") if a.from else "Private worksheet: this is your own copy. ") + "Only you can see it until you inbook it."}), ta, prev, h("div", {"class": "row gap"}, tog, stat))
                @arrow
                def _cb3yql_65(v):
                    ta.value = v
                    ta.disabled = False
                    stat.textContent = "Your own copy. Changes save by themselves."
                @arrow
                def _cb3yql_66():
                    ta.disabled = False
                    stat.textContent = ""
                Work.get(l.id, key, a.template).then(_cb3yql_65).catch(_cb3yql_66)
                savers.push(save)
            body.append(sec)
        mine = mineFor(l.id, it.id)
        stBox = h("div", {"class": "dlstat"})
        if it.assign:
            if mine:
                stBox.append(h("div", {"class": "row gap wrap"}, statusTag(mine), h("small", {"class": "muted", "text": "Inbooked " + UI.ago(mine.at)})), h("p", {}, h("b", {"text": "Grade: "}), mine.grade) if mine.grade else None, h("blockquote", {"class": "dlfb"}, mine.feedback, h("small", {"class": "muted", "text": " " + (("— " + mine.reviewed_by) if mine.reviewed_by else "")})) if mine.feedback else None)
            stBox.append(note)
            body.append(h("section", {"class": "dlatsec"}, h("div", {"class": "dlath"}, ico("send"), h("b", {"text": "Inbook this assignment"})), h("p", {"class": "muted sm", "text": "Sends your work and what you attached to the Inbooks list. Staff can read it. You can inbook again after changes." if cloud() else "Inbooks need a shared workspace you are signed in to."}), stBox))
        @arrow
        def _cb3yql_67():
            savers.forEach(lambda s: s())
        @arrow
        def _cb3yql_70(close):
            @arrow
            def _cb3yql_71():
                close()
                editItem(l, it)
            @arrow
            async def _cb3yql_72():
                for s in savers:
                    await s()
                if await inbook([{"l": l, "it": it}], note.value.trim()):
                    close()
                    FB.emit("settings")
            return [h("button", {"class": "btn", "onclick": _cb3yql_71}, ico("pencil"), " Edit") if can else None, h("span", {"class": "grow"}), h("button", {"class": "btn", "text": "Close", "onclick": close}), h("button", {"class": "btn pri", "disabled": not cloud(), "onclick": _cb3yql_72}, ico("send"), " Inbook again" if mine else " Inbook") if it.assign else None]
        m = UI.modal(it.title, body, {"wide": True, "onclose": _cb3yql_67, "footer": _cb3yql_70})
        away = lambda: m.close()
        root.addEventListener("hashchange", away, {"once": True})
        # moving to another screen closes the big view
        return m
    # ---------- Inbooks: staff read everything, everyone else sees their own ----------
    def inbooksView():
        el = h("div", {"class": "screen dlscreen"})
        filter = "submitted"
        q = ""
        data = None
        @arrow
        def _cb3yql_73():
            el.textContent = ""
            el.append(h("div", {"class": "scrhead"}, h("div", {}, h("h1", {"text": "Inbooks"}), h("p", {"class": "muted", "text": "Work people sent in. Only staff can read all of it." if (data and data.staff) else "Work you sent in, and what the staff said about it."})), h("button", {"class": "btn", "onclick": lambda: go("#/docslist")}, ico("graduation-cap"), " Docslist")))
            if not cloud():
                el.append(h("div", {"class": "empty"}, lan(90), h("p", {"text": "Inbooks live in a shared workspace."}), h("p", {"class": "muted", "text": "Sign in to a cloud workspace. Work kept only on this device cannot be sent to staff."})))
                return
            if not data:
                el.append(h("p", {"class": "muted pad", "text": "Loading…"}))
                return
            staff = data.staff
            rows = data.inbooks.filter(lambda b: ((filter == "all") or (b.status == filter)) and ((not q) or ((((((b.title + " ") + b.display) + " ") + b.username) + " ") + b.list_title).toLowerCase().includes(q)))
            count = lambda s: data.inbooks.filter(lambda b: b.status == s).length
            js(r"""const tabs = h('div', { class: 'sp-tabs dltabs', role: 'tablist' }, [['submitted', 'To review (' + count('submitted') + ')'], ['returned', 'Returned (' + count('returned') + ')'], ['done', 'Done (' + count('done') + ')'], ['all', 'All (' + data.inbooks.length + ')']].map(([k, t]) => h('button', { class: filter === k ? 'on' : '', role: 'tab', 'aria-selected': String(filter === k), onclick: () => { filter = k; draw(); } }, t)));""")
            declare tabs
            @arrow
            def _cb3yql_74(e):
                q = e.target.value.toLowerCase()
                pos = e.target.selectionStart
                draw()
                n = el.querySelector(".dlsearch")
                n.focus()
                n.setSelectionRange(pos, pos)
            el.append(tabs, h("input", {"class": "inp dlsearch", "type": "search", "placeholder": "Search by person or title", "aria-label": "Search inbooks", "value": q, "oninput": _cb3yql_74}))
            if not rows.length:
                el.append(h("p", {"class": "muted pad", "text": "Nothing here." if staff else "You have not inbooked anything here yet."}))
                return
            el.append(h("div", {"class": "ftable dlibt"}, rows.map(lambda b: h("button", {"class": "dlibrow", "onclick": lambda: openInbook(b, staff, lambda: reload())}, h("span", {"class": "dlibn"}, h("b", {"text": b.title}), h("small", {"class": "muted", "text": ((b.display + " · ") if staff else "") + b.list_title})), statusTag(b), h("span", {"class": "tagc c-gray", "text": b.grade}) if b.grade else None, h("small", {"class": "muted", "text": UI.ago(b.at)})))))
        draw = _cb3yql_73
        @arrow
        async def _cb3yql_75():
            try:
                data = await loadInbooks()
            except Exception as e:
                UI.toast(e.message or "Could not load Inbooks.", {"bad": True})
                data = {"staff": False, "inbooks": []}
            draw()
        reload = _cb3yql_75
        draw()
        if cloud():
            reload()
        return el
    async def openInbook(b, staff, done):
        let full
        try:
            full = (await C().api(API("/inbooks/" + b.id), "GET")).inbook
        except Exception as e:
            UI.toast(e.message or "Could not open that.", {"bad": True})
            return
        fb = h("textarea", {"class": "inp", "rows": 3, "placeholder": "Feedback for " + b.display, "aria-label": "Feedback"})
        fb.value = full.feedback or ""
        gr = h("input", {"class": "inp", "placeholder": "Grade or mark (optional)", "value": full.grade or "", "aria-label": "Grade"})
        body = h("div", {"class": "dlbig"}, h("div", {"class": "dlbh"}, statusTag(full), h("small", {"class": "muted", "text": (((((b.display + " (@") + b.username) + ") · ") + b.list_title) + " · ") + UI.ago(full.at)})), h("blockquote", {"class": "dlfb", "text": full.note}) if full.note else None, UI.kd(h("div", {"class": "dltext pbody"}), full.content or ""), h("section", {"class": "dlatsec"}, h("div", {"class": "dlath"}, ico("message-square"), h("b", {"text": "Review"})), fb, gr) if staff else (h("section", {"class": "dlatsec"}, h("div", {"class": "dlath"}, ico("message-square"), h("b", {"text": "From the staff"})), h("p", {}, h("b", {"text": "Grade: "}), full.grade) if full.grade else None, h("p", {"text": full.feedback}) if full.feedback else None) if (full.feedback or full.grade) else None))
        @arrow
        async def _cb3yql_76(status, close):
            try:
                await C().api(API("/inbooks/" + b.id), "PATCH", {"status": status, "feedback": fb.value, "grade": gr.value})
                UI.toast("Returned with feedback!" if (status == "returned") else "Marked as done!")
                close()
                done()
            except Exception as e:
                UI.toast(e.message, {"bad": True})
        send = _cb3yql_76
        @arrow
        def _cb3yql_78(close):
            @arrow
            async def _cb3yql_79():
                try:
                    await C().api(API("/inbooks/" + b.id), "DELETE")
                    UI.toast("Taken back!")
                    close()
                    done()
                except Exception as e:
                    UI.toast(e.message, {"bad": True})
            return [h("button", {"class": "btn", "onclick": lambda: UI.download(((b.title.replace(regex("[\\\\/:*?\"<>|]+", "g"), "-") + " - ") + b.username) + ".md", full.content or "")}, ico("download"), " Download"), h("button", {"class": "btn danger", "onclick": _cb3yql_79}, "Take back") if ((not staff) and (full.status == "submitted")) else None, h("span", {"class": "grow"}), h("button", {"class": "btn", "text": "Close", "onclick": close}), h("button", {"class": "btn", "onclick": lambda: send("returned", close)}, "Return with feedback") if staff else None, h("button", {"class": "btn pri", "onclick": lambda: send("done", close)}, ico("check"), " Mark done") if staff else None]
        UI.modal(b.title, body, {"wide": True, "footer": _cb3yql_78})
    # ---------- routes and the sidebar ----------
    @arrow
    def _cb3yql_80():
        m = regex("^#\\/docslist\\/([\\w.-]+)", "").exec(location.hash or "")
        return listView(m[1]) if m else homeView()
    view = _cb3yql_80
    UI.extraRoutes = Object.assign(UI.extraRoutes or {}, {"docslist": view, "inbooks": inbooksView})
    UI.extraTitles = Object.assign(UI.extraTitles or {}, {"docslist": "Docslist", "inbooks": "Inbooks"})
    prevNav = UI.moreNav
    def _cb3yql_81(navBtn):
        base = prevNav(navBtn) if prevNav else []
        return (base if Array.isArray(base) else [base]).concat([navBtn("graduation-cap", "Docslist", "#/docslist", "docslist"), navBtn("inbox", "Inbooks", "#/inbooks", "inbooks", h("small", {"class": "dlbadge", "hidden": not staffCount, "text": String(staffCount) if staffCount else ""}))])
    UI.moreNav = _cb3yql_81
    @arrow
    def _cb3yql_82(k):
        if ((k == "members") and cloud()) and (not mineCache):
            @arrow
            def _cb3yql_83():
                pass
            loadInbooks().catch(_cb3yql_83)
    FB.subscribe(_cb3yql_82)
    FB.docslist = {"lists": lists, "itemsOf": itemsOf, "inbook": inbook, "Work": Work}
_cb3yql_1(window if ((typeof(window)) != "undefined") else globalThis)
