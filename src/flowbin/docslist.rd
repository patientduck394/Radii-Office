# radix: js
# Flowbin Docslist (Unlicense / CC0): a class-style board. A Docslist holds items (info, links, files, shared pages, private worksheets) that open big when clicked.
# Items marked as assignments can be inbooked: sent to the Inbooks list, which only staff (and the sender) can read.
# The lists live in the workspace settings as "dl:<list>" and "dl:<list>:<item>", so they sync like everything else. Private worksheets and Inbooks live on the server.
def fn_root_3yql(root):
    use strict
    FB = root.Flowbin
    UI = FB.ui
    h = UI.h
    ico = UI.ico
    def C():
        return FB.cloud
    COLORS = ["#6fd42f", "#3d8bff", "#ff8a1f", "#b06bff", "#22d3ee", "#ff5c7a", "#f5c542"]
    def uid():
        return Math.random().toString(36).slice(2, 9)
    def ro():
        try:
            return not not C().readOnly()
        except Exception as e:
            return False
    def cloud():
        return C().mode == "cloud" and not not C().user
    def meUser():
        return C() and C().user or {}
    def staffNow():
        if not cloud():
            return True
        u = meUser()
        if C().role == "owner":
            return True
        def find_x(x):
            return String(x.id) == String(u.id)
        p = ((C().members or {}).people or []).find(find_x)
        return not not (p and p.staff)
    def safeUrl(u):
        try:
            x = URL(String(u or "").trim(), location.href)
            return x.href if regex(r"^https?:$", "").test(x.protocol) else ""
        except Exception as e:
            return ""
    def settings():
        return FB.settings()
    def S(k, v):
        return FB.setSetting(k, v)
    def lists():
        def keep_k(k):
            return regex(r"^dl:[\w.-]+$", "").test(k) and settings()[k]
        def map_k(k):
            return settings()[k]
        def compare_a(a, b):
            return (a.created or 0) - (b.created or 0)
        return Object.keys(settings()).filter(keep_k).map(map_k).sort(compare_a)
    def listOf(id):
        return settings()["dl:" + id] or None
    def itemsOf(lid):
        def keep_k_2(k):
            return k.startsWith("dl:" + lid + ":") and settings()[k]
        def map_k_2(k):
            return settings()[k]
        return Object.keys(settings()).filter(keep_k_2).map(map_k_2)
    def itemOf(lid, iid):
        return settings()["dl:" + lid + ":" + iid] or None
    def allAssignments():
        out = []
        for l in lists():
            for it in itemsOf(l.id):
                if it.assign:
                    out.push({"l": l, "it": it})
        return out
    KIND = {"link": ["link", "Link"], "file": ["file", "File"], "page": ["users", "Shared page"], "work": ["lock", "Private worksheet"]}
    def typeOf(it):
        return "Assignment" if it.assign else ("Material" if (it.atts or []).length else "Info")
    def dueText(d):
        if not d:
            return ""
        return "Due " + UI.fmtDate(d)
    def isLate(it, mine):
        return not not (it.assign and it.due and it.due < FB.today() and not mine)
    def go(hash):
        location.hash = hash
    def lan(w):
        return h("img", {"class": "lanmark", "src": "brand/assets/lan-brown.svg", "width": w, "height": Math.round(w * 0.642), "alt": "Lan, the otter"})
    # ---------- the server side: private copies and inbooks ----------
    def API(p):
        return "/api/w/" + C().wid + "/dl" + p
    def lsKey(l, i):
        return "flowbin_dlwork_" + (C().wid or "local") + "_" + l + "_" + i
    async def get_2(l, i, start):
        v = None
        if cloud():
            try:
                r = await C().api(API("/work?list=" + encodeURIComponent(l) + "&item=" + encodeURIComponent(i)), "GET")
                v = r.content
            except Exception as e:
                v = None
        else:
            try:
                v = localStorage.getItem(lsKey(l, i))
            except Exception as e:
                v = None
        return start or "" if v == None else v
    async def put_2(l, i, text):
        if cloud():
            await C().api(API("/work"), "PUT", {"list": l, "item": i, "content": text})
        else:
            try:
                localStorage.setItem(lsKey(l, i), text)
            except Exception as e:
                raise Error("This browser has no room left to keep your work.")
    Work = {"get": get_2, "put": put_2}
    mineCache = None
    staffCount = 0
    async def loadInbooks():
        if not cloud():
            return {"staff": True, "inbooks": []}
        r = await C().api(API("/inbooks"), "GET")
        mineCache = Map()
        for b in r.inbooks:
            if String(b.user_id) == String(meUser().id):
                mineCache.set(b.list_id + "/" + b.item_id, b)
        def keep_b(b):
            return b.status == "submitted"
        staffCount = r.inbooks.filter(keep_b).length if r.staff else 0
        paintBadge()
        return r
    def paintBadge():
        for e in document.querySelectorAll(".dlbadge"):
            e.textContent = String(staffCount) if staffCount else ""
            e.hidden = not staffCount
    def mineFor(l, i):
        return (mineCache.get(l + "/" + i) if mineCache else None) or None
    STATUS = {"submitted": ["Inbooked", "c-blue"], "returned": ["Returned", "c-orange"], "done": ["Done", "c-green"]}
    def statusTag(b):
        return h("span", {"class": "tagc " + STATUS[b.status][1], "text": STATUS[b.status][0]}) if b else None
    # what an item sends when it is inbooked: the person's own work and what they attached
    async def compose(l, it, note):
        parts = []
        for a in it.atts or []:
            if a.kind == "work":
                parts.push("## " + (a.title or "My work") + "\n\n" + await Work.get(l.id, it.id + "-" + a.id, a.template))
            elif a.kind == "page":
                p = FB.get(a.ref)
                if p:
                    parts.push("## " + p.title + " (shared page)\n\n" + (p.body or ""))
            elif a.kind == "file":
                def find_x_2(x):
                    return x.id == a.ref
                f = FB.listFiles().find(find_x_2)
                if f:
                    parts.push("## " + f.name + " (file)\n\n" + String(f.content or ""))
        text = parts.join("\n\n")
        if note:
            text = "> " + note.replace(regex(r"\n", "g"), "\n> ") + "\n\n" + text
        return text.trim() or "(Marked as handed in.)"
    async def inbook(pairs, note):
        if not cloud():
            UI.toast("Inbooks need a shared workspace you are signed in to. Staff cannot see work kept only on this device.", {"bad": True, "ms": 7000})
            return False
        items = []
        js(r"""for (const { l, it } of pairs) items.push({ list: l.id, item: it.id, listTitle: l.title, title: it.title, kind: (it.atts || []).some((a) => a.kind === 'work') ? 'work' : 'text', content: await compose(l, it, note) });""")
        # 'work' is only a label here: the text above already holds the person's own copy
        for x in items:
            x.kind = "text" if x.kind == "work" else x.kind
        try:
            r = await C().api(API("/inbook"), "POST", {"items": items})
            await loadInbooks()
            UI.toast("Sent to Inbooks!" if r.done.length == 1 else r.done.length + " assignments sent to Inbooks!")
            return True
        except Exception as e:
            UI.toast(e.message or "Could not send that.", {"bad": True})
            return False
    # ---------- your apps' documents, through the read-only documents bridge (docs-bridge.html on radii-office.com) ----------
    def fn():
        frame = None
        ready = None
        seq = 0
        origin = ""
        pend = Map()
        def url():
            return root.RADII_DOCS_BRIDGE or (location.origin + "/docs-bridge.html" if regex(r"^(localhost|127\.0\.0\.1)$", "").test(location.hostname) else (location.origin + "/docs-bridge" if regex(r"(^|\.)radii-office\.(com|pages\.dev)$", "").test(location.hostname) and not regex(r"^flowbin\.", "").test(location.hostname) else "https://radii-office.com/docs-bridge"))
        # the clean address: the .html one redirects, and the redirect would lose the frame rule
        def open():
            if ready:
                return ready
            def fn_ok(ok, no):
                u = URL(url(), location.href)
                origin = u.origin
                def later_2():
                    ready = None
                    if frame:
                        frame.remove()
                    frame = None
                    no(Error("Your apps did not answer."))
                t = setTimeout(later_2, 9000)
                def on_message(e):
                    if e.origin != origin:
                        return
                    m = e.data
                    if not m or m.docs != 1:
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
                            p.no(Error(m.error or "That did not work."))
                root.addEventListener("message", on_message)
                frame = document.createElement("iframe")
                frame.hidden = True
                frame.setAttribute("aria-hidden", "true")
                frame.title = "Radii documents"
                frame.src = u.href
                document.body.append(frame)
            ready = Promise(fn_ok)
            return ready
        async def ask(op, extra):
            await open()
            def fn_ok_2(ok, no):
                id = (++seq)
                pend.set(id, {"ok": ok, "no": no})
                frame.contentWindow.postMessage(Object.assign({"docs": 1, "id": id, "op": op}, extra or {}), origin)
                def later_3():
                    if pend.delete(id):
                        no(Error("Your apps did not answer."))
                setTimeout(later_3, 9000)
            return Promise(fn_ok_2)
        return {"ask": ask}
    Bridge = fn()
    # ---------- the home screen: every list ----------
    def homeView():
        el = h("div", {"class": "screen dlscreen"})
        def draw():
            el.textContent = ""
            ls = lists()
            can = not ro()
            def onclick_2():
                return editList()
            def onclick_3():
                return go("#/inbooks")
            el.append(h("div", {"class": "scrhead"}, h("div", {"class": "dlheadwrap"}, lan(54), h("div", {}, h("h1", {"text": "Docslist"}), h("p", {"class": "muted", "text": "Boards of documents, links and work. Open an item to enlarge it. Assignments can be inbooked for staff to read."}))), h("div", {"class": "row gap"}, h("button", {"class": "btn pri", "onclick": onclick_2}, ico("plus"), " New list") if can else None, h("button", {"class": "btn", "onclick": onclick_3}, ico("inbox"), " Inbooks"))))
            def keep_x(x):
                return not mineFor(x.l.id, x.it.id)
            def compare_a_2(a, b):
                return String(a.it.due or "9999").localeCompare(String(b.it.due or "9999"))
            up = allAssignments().filter(keep_x).sort(compare_a_2).slice(0, 6)
            if up.length:
                def map_x(x):
                    def onclick_4():
                        go("#/docslist/" + x.l.id)
                        def later_4():
                            return openItem(x.l, x.it)
                        setTimeout(later_4, 60)
                    return h("button", {"class": "dlsrow", "onclick": onclick_4}, h("i", {"class": "dldot", "style": "background:" + x.l.color}), h("span", {"class": "dlst", "text": x.it.title}), h("small", {"class": "muted", "text": x.l.title}), h("span", {"class": "tagc " + ("c-red" if isLate(x.it, None) else "c-gray"), "text": dueText(x.it.due)}) if x.it.due else None)
                el.append(h("section", {"class": "card dlsoon"}, h("h3", {"text": "To hand in"}), up.map(map_x)))
            if not ls.length:
                def onclick_5():
                    return editList()
                el.append(h("div", {"class": "empty"}, lan(110), h("p", {"text": "No Docslists yet."}), h("p", {"class": "muted", "text": "Make one for a class, a project or a team. Add items, attach links and files, and mark the ones people should hand in." if can else "Nothing has been shared with you yet."}), h("button", {"class": "btn pri", "onclick": onclick_5}, "Make the first list") if can else None))
                return
            def map_l(l):
                def keep_i(i):
                    return i.assign
                its = itemsOf(l.id)
                asg = its.filter(keep_i)
                def onclick_6():
                    return go("#/docslist/" + l.id)
                return h("button", {"class": "dlcard", "style": "--dl:" + l.color, "onclick": onclick_6, "aria-label": "Open " + l.title}, h("div", {"class": "dlband"}, ico("graduation-cap")), h("div", {"class": "dlcb"}, h("b", {"text": l.title}), h("p", {"class": "muted sm", "text": l.desc or "No description"}), h("small", {"class": "muted", "text": its.length + " item" + ("" if its.length == 1 else "s") + (" · " + asg.length + " to hand in" if asg.length else "")})))
            el.append(h("div", {"class": "dlgrid"}, ls.map(map_l)))
        draw()
        def on_error():
            pass
        loadInbooks().then(draw).catch(on_error)
        def subscribe_fn_k(k):
            if not el.isConnected:
                off()
                return
            if k == "settings" or k == "restore":
                draw()
        off = FB.subscribe(subscribe_fn_k)
        return el
    def editList(l):
        cur = l or {"id": uid(), "title": "", "desc": "", "color": COLORS[0], "created": Date.now()}
        t = h("input", {"class": "inp", "value": cur.title, "placeholder": "For example: Biology, period 3", "aria-label": "List name"})
        d = h("textarea", {"class": "inp", "rows": 3, "placeholder": "What is this list for?", "aria-label": "Description"})
        d.value = cur.desc or ""
        col = cur.color
        cols = h("div", {"class": "hpick"})
        def paint():
            cols.textContent = ""
            def each_c(c):
                def onclick_7():
                    col = c
                    paint()
                return cols.append(h("button", {"class": "hp" + (" on" if c == col else ""), "style": "background:" + c, "aria-label": "Color " + c, "onclick": onclick_7}))
            COLORS.forEach(each_c)
        paint()
        def footer_2(close):
            async def onclick_8():
                if await UI.confirm("Delete this list?", "The list and all its items are removed for everyone. Work that was inbooked stays with the staff.", "Delete", True):
                    for k in Object.keys(settings()):
                        if k == "dl:" + l.id or k.startsWith("dl:" + l.id + ":"):
                            S(k, None)
                    close()
                    go("#/docslist")
            def onclick_9():
                n = t.value.trim()
                if not n:
                    t.focus()
                    return
                S("dl:" + cur.id, Object.assign({}, cur, {"title": n.slice(0, 80), "desc": d.value.trim().slice(0, 300), "color": col, "by": cur.by or meUser().display or "Someone"}))
                close()
                if not l:
                    go("#/docslist/" + cur.id)
            return [h("button", {"class": "btn danger", "onclick": onclick_8}, "Delete") if l else None, h("span", {"class": "grow"}), h("button", {"class": "btn", "text": "Cancel", "onclick": close}), h("button", {"class": "btn pri", "text": "Save", "onclick": onclick_9})]
        UI.modal("Edit list" if l else "New Docslist", h("div", {"class": "hform"}, t, d, h("label", {"class": "muted sm", "text": "Color"}), cols), {"footer": footer_2})
    # ---------- one list ----------
    def listView(lid):
        el = h("div", {"class": "screen dlscreen"})
        q = ""
        def draw():
            l = listOf(lid)
            el.textContent = ""
            if not l:
                def onclick_10():
                    return go("#/docslist")
                el.append(h("div", {"class": "empty"}, h("p", {"text": "That list is gone."}), h("button", {"class": "btn", "onclick": onclick_10}, "Back to Docslist")))
                return
            def keep_i_2(i):
                return i.assign
            can = not ro()
            its = itemsOf(lid)
            asg = its.filter(keep_i_2)
            def onclick_11():
                return go("#/docslist")
            def onclick_12():
                return editItem(l)
            def onclick_13():
                def map_it(it):
                    return {"l": l, "it": it}
                return inbookAll(asg.map(map_it))
            def onclick_14():
                return editList(l)
            def onclick_15():
                return go("#/inbooks")
            el.append(h("div", {"class": "dlhero", "style": "--dl:" + l.color}, h("button", {"class": "linkbtn", "onclick": onclick_11}, "← All lists"), h("h1", {"text": l.title}), h("p", {"text": l.desc}) if l.desc else None, h("div", {"class": "row gap wrap"}, h("button", {"class": "btn pri", "onclick": onclick_12}, ico("plus"), " Add item") if can else None, h("button", {"class": "btn", "onclick": onclick_13}, ico("send"), " Inbook all assignments") if asg.length else None, h("button", {"class": "btn", "onclick": onclick_14}, ico("pencil"), " Edit list") if can else None, h("button", {"class": "btn", "onclick": onclick_15}, ico("inbox"), " Inbooks"))))
            def oninput_2(e):
                q = e.target.value
                paintItems()
            search = h("input", {"class": "inp dlsearch", "type": "search", "placeholder": "Search this list", "aria-label": "Search this list", "value": q, "oninput": oninput_2})
            box = h("div", {"class": "dlitems"})
            el.append(search, box)
            def paintItems():
                box.textContent = ""
                s = q.trim().toLowerCase()
                def keep_i_3(i):
                    return not s or (i.title + " " + (i.text or "") + " " + (i.topic or "")).toLowerCase().includes(s)
                def compare_a_3(a, b):
                    return (b.created or 0) - (a.created or 0)
                shown = its.filter(keep_i_3).sort(compare_a_3)
                if not shown.length:
                    box.append(h("p", {"class": "muted pad", "text": "Nothing matches that." if its.length else ("This list is empty. Add the first item!" if can else "Nothing here yet.")}))
                    return
                def map_i(i):
                    return i.topic or ""
                def compare_a_4(a, b):
                    return -1 if a == "" else (1 if b == "" else a.localeCompare(b))
                topics = [*Set(shown.map(map_i))].sort(compare_a_4)
                for tp in topics:
                    if tp:
                        box.append(h("h3", {"class": "dltopic", "text": tp}))
                    def keep_i_4(i):
                        return (i.topic or "") == tp
                    for it in shown.filter(keep_i_4):
                        mine = mineFor(lid, it.id)
                        a0 = it.atts or []
                        def onclick_16():
                            return openItem(l, it)
                        def map_a(a):
                            return KIND[a.kind][1] if KIND[a.kind] else ""
                        box.append(h("button", {"class": "dlitem", "style": "--dl:" + l.color, "onclick": onclick_16}, h("span", {"class": "dlic"}, ico("clipboard-check" if it.assign else ("paperclip" if a0.length else "megaphone"))), h("span", {"class": "dlmain"}, h("b", {"text": it.title}), h("small", {"class": "muted", "text": (it.text or "").replace(regex(r"[#*_`>\[\]]", "g"), "").slice(0, 110) or a0.map(map_a).join(", ")})), h("span", {"class": "dlmeta"}, h("span", {"class": "tagc " + ("c-red" if isLate(it, mine) else "c-gray"), "text": typeOf(it) + (" · " + dueText(it.due) if it.due else "")}) if it.assign else h("span", {"class": "tagc", "text": typeOf(it)}), statusTag(mine), h("small", {"class": "muted", "text": a0.length + " attached"}) if a0.length else None)))
            paintItems()
        draw()
        def on_error_2():
            pass
        loadInbooks().then(draw).catch(on_error_2)
        def subscribe_fn_k_2(k):
            if not el.isConnected:
                off()
                return
            if k == "settings" or k == "restore" or k == "file" or k == "page-edit":
                if not el.querySelector(".dlsearch:focus"):
                    draw()
        off = FB.subscribe(subscribe_fn_k_2)
        return el
    async def inbookAll(pairs):
        if not pairs.length:
            UI.toast("There are no assignments to inbook.")
            return
        if not await UI.confirm("Inbook all assignments?", "This sends " + pairs.length + " assignment" + ("" if pairs.length == 1 else "s") + " with your current work to the Inbooks list, where staff can read " + ("it" if pairs.length == 1 else "them") + ". You can inbook again later if you change something.", "Inbook all"):
            return
        if await inbook(pairs, ""):
            el = document.querySelector(".dlscreen")
            if el:
                FB.emit("settings")
    # ---------- add or edit an item ----------
    def editItem(l, it):
        cur = JSON.parse(JSON.stringify(it)) if it else {"id": uid(), "list": l.id, "title": "", "text": "", "topic": "", "assign": False, "due": "", "atts": [], "created": Date.now(), "by": meUser().display or "Someone"}
        t = h("input", {"class": "inp", "value": cur.title, "placeholder": "Title", "aria-label": "Title"})
        tx = h("textarea", {"class": "inp", "rows": 5, "placeholder": "Instructions or information (Keydown works here)", "aria-label": "Text"})
        tx.value = cur.text or ""
        def map_i_2(i):
            return i.topic
        topics = [*Set(itemsOf(l.id).map(map_i_2).filter(Boolean))]
        tp = h("input", {"class": "inp", "value": cur.topic or "", "list": "dltopics", "placeholder": "Topic (optional)", "aria-label": "Topic"})
        def map_x_2(x):
            return h("option", {"value": x})
        dl = h("datalist", {"id": "dltopics"}, topics.map(map_x_2))
        as_ = h("input", {"type": "checkbox", "id": "dlasg"})
        as_.checked = not not cur.assign
        due = h("input", {"class": "inp", "type": "date", "value": cur.due or "", "aria-label": "Due date"})
        attBox = h("div", {"class": "dlatts"})
        def paintAtts():
            attBox.textContent = ""
            for a in cur.atts:
                def onclick_17():
                    def keep_x_2(x):
                        return x != a
                    cur.atts = cur.atts.filter(keep_x_2)
                    paintAtts()
                attBox.append(h("div", {"class": "dlatt"}, ico(KIND[a.kind][0]), h("span", {"class": "dlatn"}, h("b", {"text": a.title or KIND[a.kind][1]}), h("small", {"class": "muted", "text": KIND[a.kind][1] + (" · " + a.url if a.kind == "link" else "") + (" · from " + a.from if a.from else "")})), h("button", {"class": "ibtn", "title": "Remove", "aria-label": "Remove " + (a.title or "attachment"), "onclick": onclick_17}, ico("x"))))
            if not cur.atts.length:
                attBox.append(h("p", {"class": "muted sm", "text": "Nothing attached yet."}))
        paintAtts()
        def onclick_18():
            return addAtt("link")
        def onclick_19():
            return addAtt("file")
        def onclick_20():
            return addAtt("page")
        def onclick_21():
            return addAtt("work")
        def onclick_22():
            return fromApp()
        addBar = h("div", {"class": "row gap wrap"}, h("button", {"class": "btn sm", "onclick": onclick_18}, ico("link"), " Link"), h("button", {"class": "btn sm", "onclick": onclick_19}, ico("file"), " File"), h("button", {"class": "btn sm", "onclick": onclick_20}, ico("users"), " Shared page"), h("button", {"class": "btn sm", "onclick": onclick_21}, ico("lock"), " Private worksheet"), h("button", {"class": "btn sm pri", "onclick": onclick_22}, ico("upload"), " Insert from an app"))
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
            def mode(v, title, sub, on):
                return h("label", {"class": "checkrow dlmode"}, h("input", {"type": "radio", "name": "dlmode", "value": v, "checked": not not on}), h("span", {}, h("b", {"text": title}), h("small", {"class": "muted", "text": " " + sub})))
            modes = h("div", {"class": "dlmodes"}, mode("shared", "Collaborative", "One live copy in this workspace that everyone who can edit works on together.", True), mode("copy", "A copy for each person", "Everyone gets their own private copy that they can inbook."))
            fsel = None
            psel = None
            def drawTabs():
                tabs.textContent = ""
                def each_2([k, t]):
                    def onclick_23():
                        srcKey = k
                        chosen = None
                        drawTabs()
                        draw()
                    return tabs.append(h("button", {"class": "on" if srcKey == k else "", "role": "tab", "aria-selected": String(srcKey == k), "onclick": onclick_23}, t))
                SRC.forEach(each_2)
            async def draw():
                pick.textContent = ""
                fsel = psel = None
                if srcKey == "apps":
                    status = h("p", {"class": "muted sm", "text": "Looking for your documents…"})
                    q = h("input", {"class": "inp dlsearch", "type": "search", "placeholder": "Search your documents", "aria-label": "Search your documents"})
                    list = h("div", {"class": "dlappl", "role": "listbox", "aria-label": "Your documents"})
                    pick.append(q, status, list)
                    docs = []
                    try:
                        docs = (await Bridge.ask("list")).items
                    except Exception as e:
                        status.textContent = "Could not reach your apps (" + (e.message or "no answer") + "). Open Flowbin at radii-office.com or flowbin.radii-office.com in the same browser you write in."
                        return
                    if srcKey != "apps":
                        return
                    def fn_2():
                        s = q.value.trim().toLowerCase()
                        list.textContent = ""
                        def keep_d(d):
                            return not s or (d.title + " " + d.appName).toLowerCase().includes(s)
                        shown = docs.filter(keep_d)
                        status.textContent = (docs.length + " document" + ("" if docs.length == 1 else "s") + " found in Writeout, Bitbook and Humidnotes. Pick one." if shown.length else "Nothing matches that.") if docs.length else "No documents yet. Write something in Writeout, Bitbook or Humidnotes in this browser and it shows up here."
                        for d in shown:
                            def onclick_24():
                                chosen = d
                                if not nm.value.trim() or nm.dataset.auto:
                                    nm.value = d.title
                                    nm.dataset.auto = "1"
                                paint()
                            list.append(h("button", {"class": "dlappr" + (" on" if chosen == d else ""), "role": "option", "aria-selected": String(chosen == d), "onclick": onclick_24}, h("span", {"class": "tagc c-gray", "text": d.appName}), h("span", {"class": "dlappt"}, h("b", {"text": d.title}), h("small", {"class": "muted", "text": (d.chars or 0) + " characters" + (" · " + UI.ago(d.modified) if d.modified else "")}))))
                    paint = fn_2
                    q.addEventListener("input", paint)
                    paint()
                elif srcKey == "upload":
                    async def onchange_2():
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
                    up = h("input", {"type": "file", "class": "inp", "aria-label": "Choose a file", "accept": ".kd,.md,.txt,.csv,.tsv,.json,.html,.css,.js,.tk,.kn,.ka,.kh,.ks,.kv,.kc,text/*,application/json", "onchange": onchange_2})
                    pick.append(up)
                elif srcKey == "file":
                    fs = FB.listFiles()
                    if not fs.length:
                        pick.append(h("p", {"class": "muted sm", "text": "There are no files in this workspace yet."}))
                    else:
                        def map_x_3(x):
                            return h("option", {"value": x.id, "text": x.name})
                        fsel = h("select", {"class": "sel", "aria-label": "File"}, fs.map(map_x_3))
                        pick.append(fsel)
                else:
                    def keep_p(p):
                        return not p.trashed and p.type != "database"
                    ps = Object.values(FB.pages()).filter(keep_p)
                    if not ps.length:
                        pick.append(h("p", {"class": "muted sm", "text": "There are no pages yet."}))
                    else:
                        def map_x_4(x):
                            return h("option", {"value": x.id, "text": x.title or "Untitled"})
                        psel = h("select", {"class": "sel", "aria-label": "Page"}, ps.map(map_x_4))
                        pick.append(psel)
            def uniqueName(n):
                def map_x_5(x):
                    return x.name.toLowerCase()
                have = Set(FB.listFiles().map(map_x_5))
                if not have.has(n.toLowerCase()):
                    return n
                m = regex(r"^(.*?)(\.[^.]*)?$", "").exec(n)
                for i in range(2, 99):
                    c = m[1] + " (" + i + ")" + (m[2] or "")
                    if not have.has(c.toLowerCase()):
                        return c
                return n
            drawTabs()
            draw()
            def footer_3(close):
                async def onclick_25(ev):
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
                            r = await Bridge.ask("read", {"app": chosen.app, "doc": chosen.doc, "tab": chosen.tab})
                            text = r.text
                        except Exception as e:
                            ev.target.disabled = False
                            UI.toast(e.message or "Could not read that document.", {"bad": True})
                            return
                        name = chosen.title.replace(regex(r'[\\/:*?"<>|]+', "g"), "-") + ".kd"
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
                        def find_x_3(x):
                            return x.id == fsel.value
                        file = FB.listFiles().find(find_x_3)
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
                    from_ = chosen.appName + ": " + chosen.title if srcKey == "apps" else name
                    if shared:
                        if page:
                            cur.atts.push({"id": uid(), "kind": "page", "ref": page.id, "title": title, "from": from_})
                        else:
                            f = file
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
                return [h("button", {"class": "btn", "text": "Cancel", "onclick": close}), h("button", {"class": "btn pri", "text": "Insert", "onclick": onclick_25})]
            UI.modal("Insert from an app", h("div", {"class": "hform"}, h("p", {"class": "muted sm", "text": "Pick a document you have been working on, then choose how people use it. Your original stays where it is."}), tabs, pick, nm, modes), {"wide": True, "footer": footer_3})
        def addAtt(kind):
            f = {"id": uid(), "kind": kind}
            let body
            nm = h("input", {"class": "inp", "placeholder": "Name shown on the item", "aria-label": "Name"})
            if kind == "link":
                u = h("input", {"class": "inp", "placeholder": "https://", "aria-label": "Address"})
                body = [nm, u]
                def _get_2():
                    f.url = safeUrl(u.value)
                    return True if f.url else "Type a web address that starts with http:// or https://."
                f._get = _get_2
            elif kind == "file":
                fs = FB.listFiles()
                if not fs.length:
                    UI.toast("There are no files in this workspace yet. Make one in Files first.", {"bad": True})
                    return
                def map_x_6(x):
                    return h("option", {"value": x.id, "text": x.name})
                const sel = h("select", {"class": "sel", "aria-label": "File"}, fs.map(map_x_6))
                body = [h("p", {"class": "muted sm", "text": "Everyone in the workspace can open this file from the item."}), nm, sel]
                def _get_3():
                    f.ref = sel.value
                    if not nm.value.trim():
                        def find_x_4(x):
                            return x.id == f.ref
                        nm.value = (fs.find(find_x_4) or {}).name or ""
                    return True
                f._get = _get_3
            elif kind == "page":
                def keep_p_2(p):
                    return not p.trashed and p.type != "database"
                ps = Object.values(FB.pages()).filter(keep_p_2)
                if not ps.length:
                    UI.toast("There are no pages yet.", {"bad": True})
                    return
                def map_x_7(x):
                    return h("option", {"value": x.id, "text": x.title or "Untitled"})
                const sel = h("select", {"class": "sel", "aria-label": "Page"}, ps.map(map_x_7))
                body = [h("p", {"class": "muted sm", "text": "A shared page is one live copy. Everyone with edit rights works on the same page together."}), nm, sel]
                def _get_4():
                    f.ref = sel.value
                    if not nm.value.trim():
                        def find_x_5(x):
                            return x.id == f.ref
                        nm.value = (ps.find(find_x_5) or {}).title or ""
                    return True
                f._get = _get_4
            else:
                tpl = h("textarea", {"class": "inp", "rows": 6, "placeholder": "Starting text for everyone (optional)", "aria-label": "Starting text"})
                body = [h("p", {"class": "muted sm", "text": "Each person gets their own private copy of this worksheet. Only they can see it until they inbook it."}), nm, tpl]
                def _get_5():
                    f.template = tpl.value.slice(0, 20000)
                    if not nm.value.trim():
                        nm.value = "Worksheet"
                    return True
                f._get = _get_5
            def footer_4(close):
                def onclick_26():
                    r = f._get()
                    if r != True:
                        UI.toast(r, {"bad": True})
                        return
                    f.title = nm.value.trim().slice(0, 80)
                    del f._get
                    cur.atts.push(f)
                    paintAtts()
                    close()
                return [h("button", {"class": "btn", "text": "Cancel", "onclick": close}), h("button", {"class": "btn pri", "text": "Attach", "onclick": onclick_26})]
            UI.modal("Attach " + KIND[kind][1].toLowerCase(), h("div", {"class": "hform"}, body), {"footer": footer_4})
        def footer_5(close):
            async def onclick_27():
                if await UI.confirm("Delete this item?", "It is removed from the list for everyone.", "Delete", True):
                    S("dl:" + l.id + ":" + it.id, None)
                    close()
            def onclick_28():
                n = t.value.trim()
                if not n:
                    t.focus()
                    return
                cur.title = n.slice(0, 120)
                cur.text = tx.value.slice(0, 20000)
                cur.topic = tp.value.trim().slice(0, 40)
                cur.assign = as_.checked
                cur.due = due.value or ""
                S("dl:" + l.id + ":" + cur.id, cur)
                close()
            return [h("button", {"class": "btn danger", "onclick": onclick_27}, "Delete") if it else None, h("span", {"class": "grow"}), h("button", {"class": "btn", "text": "Cancel", "onclick": close}), h("button", {"class": "btn pri", "text": "Save", "onclick": onclick_28})]
        UI.modal("Edit item" if it else "Add item to " + l.title, h("div", {"class": "hform dlform"}, t, tx, tp, dl, h("label", {"class": "checkrow"}, as_, h("span", {"text": "This is an assignment (people can inbook it)"})), h("label", {"class": "muted sm", "text": "Due date (optional)"}), due, h("label", {"class": "muted sm", "text": "Attachments"}), attBox, addBar), {"wide": True, "footer": footer_5})
    # ---------- one item, enlarged ----------
    async def openItem(l, it):
        it = itemOf(l.id, it.id) or it
        body = h("div", {"class": "dlbig"})
        can = not ro()
        head = h("div", {"class": "dlbh"}, h("span", {"class": "tagc", "text": typeOf(it)}), h("span", {"class": "tagc c-gray", "text": it.topic}) if it.topic else None, h("span", {"class": "tagc " + ("c-red" if isLate(it, mineFor(l.id, it.id)) else "c-gray"), "text": dueText(it.due)}) if it.due else None, h("small", {"class": "muted", "text": "Added by " + (it.by or "someone") + " " + UI.ago(it.created or Date.now())}))
        body.append(head)
        if it.text:
            body.append(UI.kd(h("div", {"class": "dltext pbody"}), it.text))
        note = h("textarea", {"class": "inp", "rows": 2, "placeholder": "Add a note for the staff (optional)", "aria-label": "Note for staff"})
        savers = []
        for a in it.atts or []:
            sec = h("section", {"class": "dlatsec"}, h("div", {"class": "dlath"}, ico(KIND[a.kind][0]), h("b", {"text": a.title or KIND[a.kind][1]}), h("small", {"class": "muted", "text": KIND[a.kind][1]})))
            if a.kind == "link":
                u = safeUrl(a.url)
                sec.append(h("a", {"class": "btn", "href": u, "target": "_blank", "rel": "noopener noreferrer"}, ico("globe"), " Open " + (u.slice(0, 50) + "…" if u.length > 50 else u)) if u else h("p", {"class": "muted", "text": "This link is not a safe web address."}))
            elif a.kind == "file":
                def find_x_6(x):
                    return x.id == a.ref
                const f = FB.listFiles().find(find_x_6)
                if not f:
                    sec.append(h("p", {"class": "muted", "text": "This file was removed."}))
                elif not ro():
                    # collaborative: everyone who can edit works on this one live copy
                    const ta = h("textarea", {"class": "inp dlwork", "rows": 10, "aria-label": f.name})
                    ta.value = String(f.content or "")
                    let t = None
                    const stat = h("small", {"class": "muted", "text": "Shared copy. Changes save for everyone."})
                    def on_input():
                        stat.textContent = "Typing…"
                        clearTimeout(t)
                        def later_5():
                            FB.writeFile(f.name, ta.value)
                            stat.textContent = "Saved for everyone."
                        t = setTimeout(later_5, 700)
                    ta.addEventListener("input", on_input)
                    def subscribe_fn_k_3(k):
                        if not ta.isConnected:
                            sub()
                            return
                        if k == "file" and document.activeElement != ta:
                            def find_x_7(x):
                                return x.id == a.ref
                            g = FB.listFiles().find(find_x_7)
                            if g and g.content != ta.value:
                                ta.value = g.content
                    const sub = FB.subscribe(subscribe_fn_k_3)
                    def onclick_29():
                        return UI.download(f.name, ta.value)
                    sec.append(h("p", {"class": "muted sm", "text": "Collaborative: everyone who can edit works on this one live file."}), ta, h("div", {"class": "row gap"}, h("button", {"class": "btn sm", "onclick": onclick_29}, ico("download"), " Download"), stat))
                else:
                    pre = h("pre", {"class": "dlpre"})
                    pre.textContent = String(f.content or "").slice(0, 6000) + ("\n…" if String(f.content or "").length > 6000 else "")
                    def onclick_30():
                        return UI.download(f.name, f.content or "")
                    def onclick_31():
                        return go("#/files")
                    sec.append(h("div", {"class": "row gap"}, h("button", {"class": "btn sm", "onclick": onclick_30}, ico("download"), " Download"), h("button", {"class": "btn sm", "onclick": onclick_31}, "Open Files")), pre)
            elif a.kind == "page":
                const p = FB.get(a.ref)
                if not p or p.trashed:
                    sec.append(h("p", {"class": "muted", "text": "This page was removed."}))
                else:
                    def onclick_32():
                        document.querySelector(".backdrop") and document.querySelector(".backdrop").remove()
                        go("#/p/" + p.id)
                    sec.append(h("p", {"class": "muted sm", "text": "Shared page: everyone works on the same live copy."}), h("button", {"class": "btn", "onclick": onclick_32}, ico("users"), " Open " + (p.title or "page")), UI.kd(h("div", {"class": "dlprev pbody"}), String(p.body or "").slice(0, 2500)))
            else:
                const key = it.id + "-" + a.id
                const ta = h("textarea", {"class": "inp dlwork", "rows": 10, "aria-label": a.title or "My work", "disabled": True})
                const stat = h("small", {"class": "muted", "text": "Loading your copy…"})
                const prev = h("div", {"class": "dlprev pbody", "hidden": True})
                let timer = None
                let dirty = False
                let tab = "edit"
                async def fn_3():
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
                const save = fn_3
                def on_input_2():
                    dirty = True
                    stat.textContent = "Typing…"
                    clearTimeout(timer)
                    timer = setTimeout(save, 900)
                ta.addEventListener("input", on_input_2)
                def onclick_33():
                    tab = "view" if tab == "edit" else "edit"
                    if tab == "view":
                        UI.kd(prev, ta.value)
                    ta.hidden = tab == "view"
                    prev.hidden = tab == "edit"
                    tog.textContent = "Back to writing" if tab == "view" else "Preview"
                const tog = h("button", {"class": "btn sm", "onclick": onclick_33}, "Preview")
                sec.append(h("p", {"class": "muted sm", "text": ("Your own copy of " + a.from + ". " if a.from else "Private worksheet: this is your own copy. ") + "Only you can see it until you inbook it."}), ta, prev, h("div", {"class": "row gap"}, tog, stat))
                def then_v(v):
                    ta.value = v
                    ta.disabled = False
                    stat.textContent = "Your own copy. Changes save by themselves."
                def on_error_3():
                    ta.disabled = False
                    stat.textContent = ""
                Work.get(l.id, key, a.template).then(then_v).catch(on_error_3)
                savers.push(save)
            body.append(sec)
        mine = mineFor(l.id, it.id)
        stBox = h("div", {"class": "dlstat"})
        if it.assign:
            if mine:
                stBox.append(h("div", {"class": "row gap wrap"}, statusTag(mine), h("small", {"class": "muted", "text": "Inbooked " + UI.ago(mine.at)})), h("p", {}, h("b", {"text": "Grade: "}), mine.grade) if mine.grade else None, h("blockquote", {"class": "dlfb"}, mine.feedback, h("small", {"class": "muted", "text": " " + ("— " + mine.reviewed_by if mine.reviewed_by else "")})) if mine.feedback else None)
            stBox.append(note)
            body.append(h("section", {"class": "dlatsec"}, h("div", {"class": "dlath"}, ico("send"), h("b", {"text": "Inbook this assignment"})), h("p", {"class": "muted sm", "text": "Sends your work and what you attached to the Inbooks list. Staff can read it. You can inbook again after changes." if cloud() else "Inbooks need a shared workspace you are signed in to."}), stBox))
        def onclose_2():
            def each_s(s):
                return s()
            savers.forEach(each_s)
        def footer_6(close):
            def onclick_34():
                close()
                editItem(l, it)
            async def onclick_35():
                for s in savers:
                    await s()
                if await inbook([{"l": l, "it": it}], note.value.trim()):
                    close()
                    FB.emit("settings")
            return [h("button", {"class": "btn", "onclick": onclick_34}, ico("pencil"), " Edit") if can else None, h("span", {"class": "grow"}), h("button", {"class": "btn", "text": "Close", "onclick": close}), h("button", {"class": "btn pri", "disabled": not cloud(), "onclick": onclick_35}, ico("send"), " Inbook again" if mine else " Inbook") if it.assign else None]
        m = UI.modal(it.title, body, {"wide": True, "onclose": onclose_2, "footer": footer_6})
        def away():
            return m.close()
        root.addEventListener("hashchange", away, {"once": True})
        # moving to another screen closes the big view
        return m
    # ---------- Inbooks: staff read everything, everyone else sees their own ----------
    def inbooksView():
        el = h("div", {"class": "screen dlscreen"})
        filter = "submitted"
        q = ""
        data = None
        def draw():
            el.textContent = ""
            def onclick_36():
                return go("#/docslist")
            el.append(h("div", {"class": "scrhead"}, h("div", {}, h("h1", {"text": "Inbooks"}), h("p", {"class": "muted", "text": "Work people sent in. Only staff can read all of it." if data and data.staff else "Work you sent in, and what the staff said about it."})), h("button", {"class": "btn", "onclick": onclick_36}, ico("graduation-cap"), " Docslist")))
            if not cloud():
                el.append(h("div", {"class": "empty"}, lan(90), h("p", {"text": "Inbooks live in a shared workspace."}), h("p", {"class": "muted", "text": "Sign in to a cloud workspace. Work kept only on this device cannot be sent to staff."})))
                return
            if not data:
                el.append(h("p", {"class": "muted pad", "text": "Loading…"}))
                return
            staff = data.staff
            def keep_b_2(b):
                return (filter == "all" or b.status == filter) and (not q or (b.title + " " + b.display + " " + b.username + " " + b.list_title).toLowerCase().includes(q))
            rows = data.inbooks.filter(keep_b_2)
            def count(s):
                def keep_b_3(b):
                    return b.status == s
                return data.inbooks.filter(keep_b_3).length
            def map_2([k, t]):
                def onclick_37():
                    filter = k
                    draw()
                return h("button", {"class": "on" if filter == k else "", "role": "tab", "aria-selected": String(filter == k), "onclick": onclick_37}, t)
            tabs = h("div", {"class": "sp-tabs dltabs", "role": "tablist"}, [["submitted", "To review (" + count("submitted") + ")"], ["returned", "Returned (" + count("returned") + ")"], ["done", "Done (" + count("done") + ")"], ["all", "All (" + data.inbooks.length + ")"]].map(map_2))
            def oninput_3(e):
                q = e.target.value.toLowerCase()
                pos = e.target.selectionStart
                draw()
                n = el.querySelector(".dlsearch")
                n.focus()
                n.setSelectionRange(pos, pos)
            el.append(tabs, h("input", {"class": "inp dlsearch", "type": "search", "placeholder": "Search by person or title", "aria-label": "Search inbooks", "value": q, "oninput": oninput_3}))
            if not rows.length:
                el.append(h("p", {"class": "muted pad", "text": "Nothing here." if staff else "You have not inbooked anything here yet."}))
                return
            def map_b(b):
                def onclick_38():
                    def open_inbook_fn():
                        return reload()
                    return openInbook(b, staff, open_inbook_fn)
                return h("button", {"class": "dlibrow", "onclick": onclick_38}, h("span", {"class": "dlibn"}, h("b", {"text": b.title}), h("small", {"class": "muted", "text": (b.display + " · " if staff else "") + b.list_title})), statusTag(b), h("span", {"class": "tagc c-gray", "text": b.grade}) if b.grade else None, h("small", {"class": "muted", "text": UI.ago(b.at)}))
            el.append(h("div", {"class": "ftable dlibt"}, rows.map(map_b)))
        async def reload():
            try:
                data = await loadInbooks()
            except Exception as e:
                UI.toast(e.message or "Could not load Inbooks.", {"bad": True})
                data = {"staff": False, "inbooks": []}
            draw()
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
        body = h("div", {"class": "dlbig"}, h("div", {"class": "dlbh"}, statusTag(full), h("small", {"class": "muted", "text": b.display + " (@" + b.username + ") · " + b.list_title + " · " + UI.ago(full.at)})), h("blockquote", {"class": "dlfb", "text": full.note}) if full.note else None, UI.kd(h("div", {"class": "dltext pbody"}), full.content or ""), h("section", {"class": "dlatsec"}, h("div", {"class": "dlath"}, ico("message-square"), h("b", {"text": "Review"})), fb, gr) if staff else (h("section", {"class": "dlatsec"}, h("div", {"class": "dlath"}, ico("message-square"), h("b", {"text": "From the staff"})), h("p", {}, h("b", {"text": "Grade: "}), full.grade) if full.grade else None, h("p", {"text": full.feedback}) if full.feedback else None) if full.feedback or full.grade else None))
        async def send(status, close):
            try:
                await C().api(API("/inbooks/" + b.id), "PATCH", {"status": status, "feedback": fb.value, "grade": gr.value})
                UI.toast("Returned with feedback!" if status == "returned" else "Marked as done!")
                close()
                done()
            except Exception as e:
                UI.toast(e.message, {"bad": True})
        def footer_7(close):
            def onclick_39():
                return UI.download(b.title.replace(regex(r'[\\/:*?"<>|]+', "g"), "-") + " - " + b.username + ".md", full.content or "")
            async def onclick_40():
                try:
                    await C().api(API("/inbooks/" + b.id), "DELETE")
                    UI.toast("Taken back!")
                    close()
                    done()
                except Exception as e:
                    UI.toast(e.message, {"bad": True})
            def onclick_41():
                return send("returned", close)
            def onclick_42():
                return send("done", close)
            return [h("button", {"class": "btn", "onclick": onclick_39}, ico("download"), " Download"), h("button", {"class": "btn danger", "onclick": onclick_40}, "Take back") if not staff and full.status == "submitted" else None, h("span", {"class": "grow"}), h("button", {"class": "btn", "text": "Close", "onclick": close}), h("button", {"class": "btn", "onclick": onclick_41}, "Return with feedback") if staff else None, h("button", {"class": "btn pri", "onclick": onclick_42}, ico("check"), " Mark done") if staff else None]
        UI.modal(b.title, body, {"wide": True, "footer": footer_7})
    # ---------- routes and the sidebar ----------
    def view():
        m = regex(r"^#\/docslist\/([\w.-]+)", "").exec(location.hash or "")
        return listView(m[1]) if m else homeView()
    UI.extraRoutes = Object.assign(UI.extraRoutes or {}, {"docslist": view, "inbooks": inbooksView})
    UI.extraTitles = Object.assign(UI.extraTitles or {}, {"docslist": "Docslist", "inbooks": "Inbooks"})
    prevNav = UI.moreNav
    def more_nav(navBtn):
        base = prevNav(navBtn) if prevNav else []
        return (base if Array.isArray(base) else [base]).concat([navBtn("graduation-cap", "Docslist", "#/docslist", "docslist"), navBtn("inbox", "Inbooks", "#/inbooks", "inbooks", h("small", {"class": "dlbadge", "hidden": not staffCount, "text": String(staffCount) if staffCount else ""}))])
    UI.moreNav = more_nav
    def subscribe_fn_k_4(k):
        if k == "members" and cloud() and not mineCache:
            def on_error_4():
                pass
            loadInbooks().catch(on_error_4)
    FB.subscribe(subscribe_fn_k_4)
    FB.docslist = {"lists": lists, "itemsOf": itemsOf, "inbook": inbook, "Work": Work}
fn_root_3yql(window if typeof(window) != "undefined" else globalThis)
