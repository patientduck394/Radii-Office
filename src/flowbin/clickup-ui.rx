# Flowbin work management screens (Unlicense / CC0): Spaces, Everything, My work, Dashboards, Goals, Sprints, Time and Workload,
# plus the task extras in the row window (timer, subtasks, dependencies) and the time tracker pill in the sidebar. Data lives in clickup.js.
def fn_root_03jo(root):
    use strict
    FB = root.Flowbin
    UI = FB.ui
    h = UI.h
    ico = UI.ico
    CU = FB.clickup
    def lc(s):
        return String(s or "").toLowerCase()
    HEX = {"red": "#f87171", "orange": "#ff8a1f", "blue": "#60a5fa", "gray": "#8c8c8c", "green": "#6fd42f", "purple": "#a78bfa", "yellow": "#facc15", "pink": "#f472b6", "cyan": "#22d3ee"}
    def bun(text, sub):
        return h("div", {"class": "empty"}, h("img", {"class": "bunmark", "src": "brand/assets/bun-orange.svg", "width": 84, "height": 69, "alt": "Bun"}), h("p", {"text": text}), h("p", {"class": "muted", "text": sub}) if sub else None)
    def head(title, sub, actions):
        return h("div", {"class": "scrhead"}, h("div", {}, h("h1", {"text": title}), h("p", {"class": "muted", "text": sub}) if sub else None), h("div", {"class": "row gap wrap"}, actions or []))
    def av(name):
        return h("span", {"class": "av cuav", "title": name or "Unassigned", "text": String(name)[0].toUpperCase() if name else "?"})
    def colorOf(db, pname, v):
        p = FB.propBy(db, pname)
        o = p and p.options and p.options.find(lambda x: lc(x.name) == lc(v))
        return o.color if o else "gray"
    def dueChip(d):
        if not d:
            return None
        t = FB.today()
        cls = " late" if d < t else (" today" if d == t else "")
        return h("span", {"class": "cudue" + cls}, ico("calendar-days"), Date(d + "T12:00:00").toLocaleDateString(undefined, {"month": "short", "day": "numeric"}))
    def priChip(db, v):
        return h("span", {"class": "chip cupri c-" + colorOf(db, "Priority", v)}, ico("flag"), v) if v else None
    def open(db, r):
        return UI.peekRow(db, r.id) if UI.peekRow else UI.go("#/p/" + db.id)
    def toggleDone(db, r):
        st = CU.statusProp(db)
        if not st:
            return
        done = CU.isDone(db, r)
        reopen = (st.options.find(lambda o: not regex(r"^(done|complete|completed|closed)$", "i").test(o.name)) or st.options[0]).name
        FB.updateRow(db.id, r.id, {"Status": reopen if done else (st.options.find(lambda o: regex(r"^done$", "i").test(o.name)) or st.options[st.options.length - 1]).name})
    def listChip(db):
        return h("a", {"class": "culist", "href": "#/p/" + db.id, "onclick": lambda e: e.stopPropagation()}, ico("list-checks"), db.title)
    def live(el, kinds, fn):
        def subscribe_fn_k(k):
            if not el.isConnected:
                off()
                return
            if kinds.includes(k):
                clearTimeout(el._t)
                def later_2():
                    if el.isConnected:
                        fn()
                el._t = setTimeout(later_2, 80)
        off = FB.subscribe(subscribe_fn_k)
    ROWK = ["db-rows", "db-edit", "page-new", "page-edit", "page-trash", "restore", "settings", "remote-page"]
    # a line for one task, used by Everything, My work, dashboards and sprints
    def taskLine(t, o):
        o = o or {}
        db = t.db
        r = t.r
        done = CU.isDone(db, r)
        run = CU.timer() and CU.timer().row == r.id
        est = Number(CU.cell(db, "Estimate", r)) or 0
        trk = Number(CU.cell(db, "Tracked", r)) or 0
        subs = (CU.cell(db, "Subtasks", r) or []).length
        blockers = (CU.cell(db, "Blocked by", r) or []).map(lambda id: db.rows.find(lambda x: x.id == id)).filter(lambda x: x and not CU.isDone(db, x)).length
        def onclick_2(e):
            if not e.target.closest("button,a"):
                open(db, r)
        def onclick_3():
            if run:
                CU.stop()
            else:
                CU.start(db.id, r.id)
            FB.changed("settings")
        return h("div", {"class": "cutask" + (" done" if done else ""), "onclick": onclick_2}, h("button", {"class": "lcheck" + (" on" if done else ""), "role": "checkbox", "aria-checked": String(done), "aria-label": "Mark as done", "onclick": lambda: toggleDone(db, r)}, ico("check")), h("span", {"class": "cut"}, FB.rowTitle(db, r) or "Untitled"), h("span", {"class": "chip c-red", "title": "Waiting for another task"}, ico("lock"), "Blocked") if blockers else None, h("span", {"class": "chip c-gray", "title": "Subtasks"}, ico("list"), String(subs)) if subs else None, None if o.noList else listChip(db), priChip(db, CU.cell(db, "Priority", r)), dueChip(CU.cell(db, "Due", r)), h("span", {"class": "cuhrs", "title": "Tracked / estimate"}, ico("clock"), (trk if trk else 0) + (" / " + est if est else "") + " h") if est or trk else None, av(CU.cell(db, "Assignee", r)), h("button", {"class": "ibtn cutimer" + (" on" if run else ""), "title": "Stop the timer" if run else "Start the timer", "aria-label": "Timer", "onclick": onclick_3}, ico("pause" if run else "play")))
    # ---------- task picker ----------
    def pick_task(title, cb):
        inp = h("input", {"class": "inp", "placeholder": "Find a task...", "aria-label": "Find a task"})
        box = h("div", {"class": "pickbox"})
        let m
        def draw():
            box.textContent = ""
            q = lc(inp.value)
            l = CU.allTasks().filter(lambda t: not CU.isDone(t.db, t.r) and (not q or lc(FB.rowTitle(t.db, t.r)).includes(q))).slice(0, 40)
            if not l.length:
                box.append(h("p", {"class": "muted", "text": "No open tasks match."}))
            def each_t(t):
                def onclick_5():
                    m.close()
                    cb(t)
                return box.append(h("button", {"class": "mitem", "onclick": onclick_5}, ico("list-checks"), h("span", {"text": FB.rowTitle(t.db, t.r)}), h("small", {"text": t.db.title})))
            l.forEach(each_t)
        inp.addEventListener("input", draw)
        m = UI.modal(title, h("div", {}, inp, box))
        draw()
    UI.pickTask = pick_task
    # ---------- Spaces ----------
    def spacesView():
        el = h("div", {"class": "screen spaces"})
        def draw():
            el.textContent = ""
            sp = CU.spaces()
            el.append(head("Spaces", "Spaces hold folders and lists of tasks, like teams or areas of your life.", [h("button", {"class": "btn pri", "onclick": newSpace}, ico("plus"), "New space")]))
            if not sp.length:
                el.append(bun("No spaces yet.", "Make one from a template: Software team, Marketing, Personal or blank."))
            def map_s(s):
                lists = CU.listsIn(s.id)
                folders = FB.children(s.id).filter(lambda c: c.folder)
                openN = lists.reduce(lambda n, db: n + db.rows.filter(lambda r: not CU.isDone(db, r)).length, 0)
                hex = CU.SPACE_HEX[(s.space or {}).color] or HEX.green
                async def onclick_6():
                    n = await UI.ask("New list", "List name", "New list", "Create")
                    if n and n.trim():
                        l = CU.createList(n.trim(), s.id, [])
                        UI.go("#/p/" + l.id)
                async def onclick_7():
                    n = await UI.ask("New folder", "Folder name", "New folder", "Create")
                    if n and n.trim():
                        f = FB.createPage({"title": n.trim(), "icon": "folder", "parent": s.id, "body": ""})
                        f.folder = True
                        FB.changed("page-edit", f.id)
                return h("article", {"class": "spcard", "style": "--sp:" + hex}, h("a", {"class": "sphead", "href": "#/p/" + s.id}, h("span", {"class": "sptile"}, UI.pageIcon(s) if UI.pageIcon else ico("folder")), h("b", {"text": s.title})), h("p", {"class": "muted sm", "text": folders.length + (" folder" if folders.length == 1 else " folders") + " · " + lists.length + (" list" if lists.length == 1 else " lists") + " · " + openN + " open tasks"}), h("div", {"class": "splists"}, folders.map(lambda f: h("div", {"class": "spfold"}, h("small", {"text": f.title}), FB.children(f.id).filter(lambda c: c.kind == "tasks").map(lambda l: h("a", {"class": "spl", "href": "#/p/" + l.id}, ico("list-checks"), l.title)))), FB.children(s.id).filter(lambda c: c.kind == "tasks").map(lambda l: h("a", {"class": "spl", "href": "#/p/" + l.id}, ico("list-checks"), l.title))), h("div", {"class": "row gap"}, h("button", {"class": "btn sm", "onclick": onclick_6}, ico("plus"), "List"), h("button", {"class": "btn sm", "onclick": onclick_7}, ico("folder"), "Folder")))
            el.append(h("div", {"class": "spgrid"}, sp.map(map_s)))
            loose = CU.lists().filter(lambda db: not FB.pathOf(db.id).some(lambda p: p.space))
            if loose.length:
                el.append(h("h3", {"class": "cuh3", "text": "Lists outside a space"}), h("div", {"class": "splists loose"}, loose.map(lambda l: h("a", {"class": "spl", "href": "#/p/" + l.id}, ico("list-checks"), l.title))))
        def newSpace():
            name = h("input", {"class": "inp", "placeholder": "Space name", "value": "", "aria-label": "Space name"})
            color = "green"
            tmpl = "Software team"
            def map_c(c):
                def onclick_9(e):
                    color = c
                    sw.querySelectorAll(".sw").forEach(lambda x: x.classList.toggle("on", x == e.currentTarget))
                return h("button", {"class": "sw" + (" on" if c == color else ""), "style": "background:" + CU.SPACE_HEX[c], "title": c, "aria-label": c, "onclick": onclick_9})
            sw = h("div", {"class": "swrow"}, CU.SPACE_COLORS.map(map_c))
            def map_k(k):
                def onclick_11(e):
                    tmpl = k
                    ts.querySelectorAll(".tplb").forEach(lambda x: x.classList.toggle("on", x == e.currentTarget))
                return h("button", {"class": "tplb" + (" on" if k == tmpl else ""), "onclick": onclick_11}, ico(CU.SPACE_TEMPLATES[k].icon), k)
            ts = h("div", {"class": "tmpl"}, Object.keys(CU.SPACE_TEMPLATES).map(map_k))
            def footer_2(close):
                def onclick_13():
                    r = CU.createSpace(name.value.trim() or tmpl, color, tmpl)
                    close()
                    UI.toast("Made the space " + r.space.title + "!")
                    UI.go("#/spaces")
                return [h("button", {"class": "btn", "onclick": close}, "Cancel"), h("button", {"class": "btn pri", "onclick": onclick_13}, "Create space")]
            UI.modal("New space", h("div", {"class": "form"}, name, h("label", {"class": "muted sm", "text": "Color"}), sw, h("label", {"class": "muted sm", "text": "Start from"}), ts), {"footer": footer_2})
        draw()
        live(el, ROWK, draw)
        return el
    # ---------- Everything / My work ----------
    ev = {"q": "", "who": "all", "pri": "all", "st": "open", "list": "all", "group": "list"}
    def everythingView(mine):
        el = h("div", {"class": "screen everything"})
        if mine:
            ev.who = "me"
        bar = h("div", {"class": "cubar"})
        out = h("div", {"class": "cuout"})
        def sel(label, key, opts):
            def onchange_2(e):
                ev[key] = e.target.value
                draw()
            return h("select", {"class": "sel sm", "aria-label": label, "onchange": onchange_2}, opts.map(lambda [v, t]: h("option", {"value": v, "selected": ev[key] == v, "text": t})))
        def draw():
            all = CU.allTasks()
            who = [*Set(all.map(lambda t: CU.cell(t.db, "Assignee", t.r)).filter(Boolean))]
            bar.textContent = ""
            def oninput_2(e):
                ev.q = e.target.value
                list()
            bar.append(h("input", {"class": "inp sm", "placeholder": "Search tasks...", "value": ev.q, "aria-label": "Search tasks", "oninput": oninput_2}), sel("Assignee", "who", [["all", "Everyone"], ["me", "Me"], ["none", "Unassigned"]].concat(who.map(lambda w: [w, w]))), sel("Priority", "pri", [["all", "Any priority"]].concat(CU.PRIORITIES.map(lambda [n]: [n, n]))), sel("Status", "st", [["open", "Open"], ["done", "Done"], ["all", "All"]]), sel("List", "list", [["all", "All lists"]].concat(CU.lists().map(lambda d: [d.id, d.title]))), sel("Group by", "group", [["list", "Group: list"], ["status", "Group: status"], ["assignee", "Group: assignee"], ["priority", "Group: priority"], ["due", "Group: due date"], ["none", "No grouping"]]))
            list()
        def keyOf(t):
            db = t.db
            r = t.r
            switch ev.group:
                case "list":
                    return db.title
                case "status":
                    return CU.cell(db, "Status", r) or "No status"
                case "assignee":
                    return CU.cell(db, "Assignee", r) or "Unassigned"
                case "priority":
                    return CU.cell(db, "Priority", r) or "No priority"
                case "due":
                    block:
                        d = CU.cell(db, "Due", r)
                        if not d:
                            return "No date"
                        t0 = FB.today()
                        return "Overdue" if d < t0 else ("Today" if d == t0 else ("Next 7 days" if d <= FB.parseDate("+7d") else "Later"))
                default:
                    return ""
        def list():
            out.textContent = ""
            me = lc(CU.me())
            def keep_t(t):
                done = CU.isDone(t.db, t.r)
                if ev.st == "open" and done:
                    return False
                if ev.st == "done" and not done:
                    return False
                if ev.list != "all" and t.db.id != ev.list:
                    return False
                a = CU.cell(t.db, "Assignee", t.r) or ""
                if ev.who == "me" and lc(a) != me and lc(a) != "me" and not (UI.myTeamNames() if UI.myTeamNames else []).includes(lc(a)):
                    return False
                if ev.who == "none" and a:
                    return False
                if not ["all", "me", "none"].includes(ev.who) and a != ev.who:
                    return False
                if ev.pri != "all" and CU.cell(t.db, "Priority", t.r) != ev.pri:
                    return False
                if ev.q and not lc(FB.rowTitle(t.db, t.r)).includes(lc(ev.q)):
                    return False
                return True
            l = CU.allTasks().filter(keep_t)
            def rank(t):
                p = CU.cell(t.db, "Priority", t.r)
                i = CU.PRIORITIES.findIndex(lambda [n]: n == p)
                return 9 if i < 0 else i
            l.sort(lambda a, b: (CU.cell(a.db, "Due", a.r) or "9999").localeCompare(CU.cell(b.db, "Due", b.r) or "9999") or rank(a) - rank(b))
            if not l.length:
                out.append(bun("Nothing assigned to you." if mine else "No tasks match.", "Assign tasks to " + CU.me() + " or change the filters."))
                return
            groups = Map()
            def each_t_2(t):
                k = keyOf(t)
                if not groups.has(k):
                    groups.set(k, [])
                groups.get(k).push(t)
            l.forEach(each_t_2)
            out.append(h("p", {"class": "muted sm", "text": l.length + (" task" if l.length == 1 else " tasks")}))
            [*groups.entries()].forEach(lambda [k, ts]: out.append(h("section", {"class": "card cugroup"}, h("h3", {}, k, h("small", {"text": " " + ts.length})) if k else None, ts.slice(0, 200).map(lambda t: taskLine(t, {"noList": ev.group == "list"})))))
        el.append(head("My work" if mine else "Everything", "Tasks assigned to you across every list." if mine else "Every task from every list in one place.", [h("button", {"class": "btn", "onclick": lambda: UI.go("#/everything" if mine else "#/mywork")}, ico("layout-grid" if mine else "user"), "See everything" if mine else "My work")]), bar, out)
        draw()
        live(el, ROWK, list)
        return el
    # ---------- Dashboards ----------
    dashId = None
    def matchFilter(t, f):
        d = CU.cell(t.db, "Due", t.r)
        done = CU.isDone(t.db, t.r)
        t0 = FB.today()
        switch f:
            case "open":
                return not done
            case "done":
                return done
            case "overdue":
                return not done and d and d < t0
            case "week":
                return not done and d and d >= t0 and d <= FB.parseDate("+7d")
            case "today":
                return not done and d and d <= t0
            case "nodate":
                return not done and not d
            default:
                return True
    def widgetTasks(w):
        l = CU.allTasks()
        if w.list and w.list != "all":
            l = l.filter(lambda t: t.db.id == w.list)
        return l.filter(lambda t: matchFilter(t, w.filter)) if w.filter else l
    def groupCount(l, by):
        m = Map()
        def each_t_3(t):
            k = t.db.title if by == "List" else CU.cell(t.db, by, t.r)
            if Array.isArray(k):
                k = k[0]
            k = k or "None"
            m.set(k, (m.get(k) or 0) + 1)
        l.forEach(each_t_3)
        return list(m.entries()).sort(lambda a, b: b[1] - a[1])
    PAL = ["#6fd42f", "#ff8a1f", "#22d3ee", "#a78bfa", "#f472b6", "#facc15", "#60a5fa", "#f87171", "#8c8c8c"]
    def widgetBody(w):
        l = widgetTasks(w)
        if w.type == "count":
            n = l.reduce(lambda s, t: s + (Number(CU.cell(t.db, w.sum, t.r)) or 0), 0) if w.sum else l.length
            return h("div", {"class": "wnum"}, h("b", {"text": String(Math.round(n * 100) / 100)}), h("small", {"text": w.sum if w.sum else ("task" if l.length == 1 else "tasks")}))
        if w.type == "bar":
            const g = groupCount(l, w.by or "Status")
            max = Math.max(1, *g.map(lambda x: x[1]))
            return h("div", {"class": "wbars"}, g.slice(0, 10).map(lambda [k, n], i: h("div", {"class": "wbar"}, h("span", {"class": "wl", "text": k}), h("span", {"class": "wt"}, h("i", {"style": "width:" + Math.round(n / max * 100) + "%;background:" + PAL[i % PAL.length]})), h("span", {"class": "wn", "text": String(n)})))) if g.length else h("p", {"class": "muted sm", "text": "No tasks yet."})
        if w.type == "donut":
            const g = groupCount(l, w.by or "Priority")
            const tot = g.reduce(lambda s, x: s + x[1], 0) or 1
            acc = 0
            js(r"""const stops = g.map(([, n], i) => { const a = acc / tot * 360; acc += n; return PAL[i % PAL.length] + ' ' + a + 'deg ' + (acc / tot * 360) + 'deg'; }).join(',');""")
            declare stops
            return h("div", {"class": "wdonut"}, h("div", {"class": "ring", "style": "background:conic-gradient(" + (stops if g.length else "#262626 0 360deg") + ")"}, h("span", {"text": String(tot)})), h("ul", {}, g.slice(0, 8).map(lambda [k, n], i: h("li", {}, h("i", {"style": "background:" + PAL[i % PAL.length]}), k, h("small", {"text": " " + n})))))
        if w.type == "list":
            s = l.slice().sort(lambda a, b: (CU.cell(a.db, "Due", a.r) or "9").localeCompare(CU.cell(b.db, "Due", b.r) or "9")).slice(0, 8)
            return h("div", {}, s.map(lambda t: taskLine(t, {"noList": True}))) if s.length else h("p", {"class": "muted sm", "text": "Nothing here. Nice!"})
        if w.type == "progress":
            all = widgetTasks(Object.assign({}, w, {"filter": ""}))
            done = all.filter(lambda t: CU.isDone(t.db, t.r)).length
            pct = Math.round(done / all.length * 100) if all.length else 0
            return h("div", {"class": "wprog"}, h("b", {"text": pct + "%"}), h("div", {"class": "gbar"}, h("i", {"style": "width:" + pct + "%"})), h("small", {"text": done + " of " + all.length + " done"}))
        if w.type == "time":
            days = []
            cfor let i = 6; i >= 0; i -= 1:
                const d = Date()
                d.setDate(d.getDate() - i)
                days.push(FB.iso(d))
            by = Map(days.map(lambda d: [d, 0]))
            def each_e(e):
                const d = FB.iso(Date(e.start))
                if by.has(d):
                    by.set(d, by.get(d) + e.ms)
            CU.log().forEach(each_e)
            const mx = Math.max(3600000, *by.values())
            const tot = list(by.values()).reduce(lambda s, x: s + x, 0)
            return h("div", {}, h("div", {"class": "wcols"}, days.map(lambda d: h("div", {"class": "wc", "title": CU.hours(by.get(d)) + " h"}, h("i", {"style": "height:" + Math.round(by.get(d) / mx * 100) + "%"}), h("small", {"text": Date(d + "T12:00:00").toLocaleDateString(undefined, {"weekday": "short"}).slice(0, 2)})))), h("p", {"class": "muted sm", "text": CU.hours(tot) + " hours tracked in the last 7 days"}))
        if w.type == "workload":
            const g = Map()
            def each_t_4(t):
                a = CU.cell(t.db, "Assignee", t.r) or "Unassigned"
                g.set(a, (g.get(a) or 0) + (Number(CU.cell(t.db, "Estimate", t.r)) or 0))
            l.filter(lambda t: not CU.isDone(t.db, t.r)).forEach(each_t_4)
            const mx = Math.max(1, *g.values())
            return h("div", {"class": "wbars"}, list(g.entries()).map(lambda [k, n], i: h("div", {"class": "wbar"}, h("span", {"class": "wl", "text": k}), h("span", {"class": "wt"}, h("i", {"style": "width:" + Math.round(n / mx * 100) + "%;background:" + PAL[i % PAL.length]})), h("span", {"class": "wn", "text": n + " h"})))) if g.size else h("p", {"class": "muted sm", "text": "Add estimates to see the workload."})
        return h("p", {"class": "muted", "text": "Unknown widget"})
    def widgetDialog(d, w, done):
        isNew = not w
        w = Object.assign({}, w) if w else {"id": FB.uid("w"), "type": "count", "title": "New widget", "filter": "open", "by": "Status"}
        def f(label, node):
            return h("label", {"class": "frow"}, h("span", {"text": label}), node)
        def sel(key, opts):
            def onchange_3(e):
                w[key] = e.target.value
            return h("select", {"class": "sel", "onchange": onchange_3}, opts.map(lambda [v, t]: h("option", {"value": v, "selected": w[key] == v, "text": t})))
        def oninput_3(e):
            w.title = e.target.value
        title = h("input", {"class": "inp", "value": w.title, "aria-label": "Title", "oninput": oninput_3})
        def onchange_4(e):
            w.wide = e.target.checked
        def footer_3(close):
            def onclick_15():
                done(w)
                close()
            return [h("button", {"class": "btn", "onclick": close}, "Cancel"), h("button", {"class": "btn pri", "onclick": onclick_15}, "Add widget" if isNew else "Save")]
        UI.modal("Add a widget" if isNew else "Edit the widget", h("div", {"class": "form"}, f("Title", title), f("Type", sel("type", [["count", "Number"], ["bar", "Bar chart"], ["donut", "Donut chart"], ["list", "Task list"], ["progress", "Progress"], ["workload", "Workload (hours per person)"], ["time", "Time tracked"]])), f("Show", sel("filter", [["", "All tasks"], ["open", "Open"], ["overdue", "Overdue"], ["today", "Due today or earlier"], ["week", "Due in 7 days"], ["nodate", "No due date"], ["done", "Done"]])), f("Group by (charts)", sel("by", [["Status", "Status"], ["Priority", "Priority"], ["Assignee", "Assignee"], ["Sprint", "Sprint"], ["List", "List"], ["Tags", "Tag"]])), f("Add up (numbers)", sel("sum", [["", "Count tasks"], ["Estimate", "Estimate hours"], ["Points", "Story points"], ["Tracked", "Tracked hours"]])), f("List", sel("list", [["all", "All lists"]].concat(CU.lists().map(lambda x: [x.id, x.title])))), f("Wide", h("input", {"type": "checkbox", "checked": not not w.wide, "onchange": onchange_4}))), {"footer": footer_3})
    def dashView():
        el = h("div", {"class": "screen dash"})
        def draw():
            el.textContent = ""
            all = CU.dashboards()
            d = all.find(lambda x: x.id == dashId) or all[0]
            dashId = d.id
            def save():
                CU.saveDash(all)
            async def onclick_16():
                n = await UI.ask("New dashboard", "Name", "Team dashboard", "Create")
                if n and n.trim():
                    nd = {"id": FB.uid("d"), "name": n.trim(), "widgets": []}
                    all.push(nd)
                    dashId = nd.id
                    save()
            def onclick_17():
                def widget_dialog_fn_w_2(w):
                    d.widgets.push(w)
                    save()
                return widgetDialog(d, None, widget_dialog_fn_w_2)
            el.append(head("Dashboards", "Charts and numbers for your tasks, time and people.", [h("button", {"class": "btn", "onclick": onclick_16}, ico("plus"), "New dashboard"), h("button", {"class": "btn pri", "onclick": onclick_17}, ico("plus"), "Add widget")]))
            def map_x(x):
                def onclick_19():
                    dashId = x.id
                    draw()
                return h("button", {"class": "vtab" + (" on" if x.id == d.id else ""), "onclick": onclick_19}, x.name)
            def onclick_22(e):
                async def onclick_23():
                    n = await UI.ask("Rename dashboard", "Name", d.name)
                    if n and n.trim():
                        d.name = n.trim()
                        save()
                def onclick_24():
                    i = all.indexOf(d)
                    all.splice(i, 1)
                    dashId = None
                    save()
                return UI.menu(e.currentTarget, [{"label": "Rename", "icon": "pencil", "onclick": onclick_23}, {"label": "Delete", "icon": "trash", "danger": True, "disabled": all.length < 2, "onclick": onclick_24}])
            el.append(h("div", {"class": "vtabs"}, all.map(map_x), h("button", {"class": "ibtn", "title": "Rename or delete this dashboard", "aria-label": "Dashboard options", "onclick": onclick_22}, ico("ellipsis"))))
            if not d.widgets.length:
                el.append(bun("This dashboard is empty.", "Add a widget to start."))
                return
            def map_w(w, i):
                def onclick_38(e):
                    def onclick_39():
                        def widget_dialog_fn_nw_8(nw):
                            d.widgets[i] = nw
                            save()
                        return widgetDialog(d, w, widget_dialog_fn_nw_8)
                    def onclick_40():
                        d.widgets.splice(i - 1, 0, d.widgets.splice(i, 1)[0])
                        save()
                    def onclick_41():
                        d.widgets.splice(i + 1, 0, d.widgets.splice(i, 1)[0])
                        save()
                    def onclick_42():
                        d.widgets.splice(i, 1)
                        save()
                    return UI.menu(e.currentTarget, [{"label": "Edit", "icon": "pencil", "onclick": onclick_39}, {"label": "Move earlier", "icon": "arrow-left", "disabled": i == 0, "onclick": onclick_40}, {"label": "Move later", "icon": "arrow-right", "disabled": i == d.widgets.length - 1, "onclick": onclick_41}, {"label": "Remove", "icon": "trash", "danger": True, "onclick": onclick_42}])
                return h("section", {"class": "card widget" + (" wide" if w.wide else "") + " w-" + w.type}, h("div", {"class": "wh"}, h("b", {"text": w.title}), h("span", {"class": "grow"}), h("button", {"class": "ibtn", "title": "Widget options", "aria-label": "Widget options", "onclick": onclick_38}, ico("ellipsis"))), widgetBody(w))
            el.append(h("div", {"class": "wgrid"}, d.widgets.map(map_w)))
        draw()
        live(el, ROWK, draw)
        return el
    # ---------- Goals ----------
    def goalDialog(g, done):
        isNew = not g
        g = Object.assign({}, g) if g else {"id": FB.uid("g"), "name": "", "kind": "number", "target": 100, "current": 0, "unit": "", "due": "", "color": "green", "list": (CU.lists()[0] or {}).id}
        def inp(key, type, ph):
            def oninput_4(e):
                g[key] = Number(e.target.value) if type == "number" else e.target.value
            return h("input", {"class": "inp", "type": type or "text", "placeholder": ph or "", "value": "" if g[key] == None else g[key], "oninput": oninput_4})
        def onchange_5(e):
            g.kind = e.target.value
            ex.style.display = "none" if g.kind == "tasks" else ""
            lst.style.display = "" if g.kind == "tasks" else "none"
        kind = h("select", {"class": "sel", "onchange": onchange_5}, [["number", "A number to reach"], ["tasks", "Finish all tasks in a list"]].map(lambda [v, t]: h("option", {"value": v, "selected": g.kind == v, "text": t})))
        ex = h("div", {"class": "form"}, h("label", {"class": "frow"}, h("span", {"text": "Target"}), inp("target", "number")), h("label", {"class": "frow"}, h("span", {"text": "Now"}), inp("current", "number")), h("label", {"class": "frow"}, h("span", {"text": "Unit"}), inp("unit", "text", "for example $, sales, km")))
        def onchange_6(e):
            g.list = e.target.value
        lst = h("label", {"class": "frow", "style": "" if g.kind == "tasks" else "display:none"}, h("span", {"text": "List"}), h("select", {"class": "sel", "onchange": onchange_6}, CU.lists().map(lambda d: h("option", {"value": d.id, "selected": g.list == d.id, "text": d.title}))))
        ex.style.display = "none" if g.kind == "tasks" else ""
        def footer_4(close):
            def onclick_44():
                if not String(g.name).trim():
                    return UI.toast("Give the goal a name.", {"bad": True})
                done(g)
                close()
            return [h("button", {"class": "btn", "onclick": close}, "Cancel"), h("button", {"class": "btn pri", "onclick": onclick_44}, "Create goal" if isNew else "Save")]
        UI.modal("New goal" if isNew else "Edit the goal", h("div", {"class": "form"}, h("label", {"class": "frow"}, h("span", {"text": "Goal"}), inp("name", "text", "Reach 100 customers")), h("label", {"class": "frow"}, h("span", {"text": "Type"}), kind), ex, lst, h("label", {"class": "frow"}, h("span", {"text": "Due date"}), inp("due", "date"))), {"footer": footer_4})
    def goalsView():
        el = h("div", {"class": "screen goals"})
        def draw():
            el.textContent = ""
            all = CU.goals().slice()
            def save():
                return CU.saveGoals(all)
            def onclick_45():
                def goal_dialog_fn_g_2(g):
                    all.push(g)
                    save()
                return goalDialog(None, goal_dialog_fn_g_2)
            el.append(head("Goals", "Set targets and watch the progress.", [h("button", {"class": "btn pri", "onclick": onclick_45}, ico("plus"), "New goal")]))
            if not all.length:
                el.append(bun("No goals yet.", "Try: finish the launch list, or reach 100 customers."))
                return
            def map_g(g, i):
                p = CU.goalProgress(g)
                days = Math.ceil((Date(g.due + "T12:00:00") - Date(FB.today() + "T12:00:00")) / 86400000) if g.due else None
                def onclick_48(e):
                    def onclick_49():
                        def goal_dialog_fn_ng_4(ng):
                            all[i] = ng
                            save()
                        return goalDialog(g, goal_dialog_fn_ng_4)
                    def onclick_50():
                        all.splice(i, 1)
                        save()
                    return UI.menu(e.currentTarget, [{"label": "Edit", "icon": "pencil", "onclick": onclick_49}, {"label": "Delete", "icon": "trash", "danger": True, "onclick": onclick_50}])
                def onclick_51():
                    g.current = (Number(g.current) or 0) - 1
                    all[i] = g
                    save()
                def onclick_52():
                    g.current = (Number(g.current) or 0) + 1
                    all[i] = g
                    save()
                async def onclick_53():
                    v = await UI.ask("Update the goal", "New value", String(g.current or 0), "Save")
                    if v != None and v != "" and not isNaN(Number(v)):
                        g.current = Number(v)
                        all[i] = g
                        save()
                return h("article", {"class": "card goal" + (" met" if p.pct >= 100 else "")}, h("div", {"class": "wh"}, ico("list-checks" if g.kind == "tasks" else "target"), h("b", {"text": g.name}), h("span", {"class": "grow"}), h("button", {"class": "ibtn", "aria-label": "Goal options", "onclick": onclick_48}, ico("ellipsis"))), h("div", {"class": "gpct"}, h("b", {"text": p.pct + "%"}), h("small", {"text": p.cur + " of " + p.target + " tasks" if g.kind == "tasks" else p.cur + " of " + p.target + (" " + g.unit if g.unit else "")})), h("div", {"class": "gbar"}, h("i", {"style": "width:" + p.pct + "%"})), h("div", {"class": "row gap"}, [h("button", {"class": "btn sm", "onclick": onclick_51}, "-1"), h("button", {"class": "btn sm", "onclick": onclick_52}, "+1"), h("button", {"class": "btn sm", "onclick": onclick_53}, "Set...")] if g.kind == "number" else h("a", {"class": "btn sm", "href": "#/p/" + g.list}, "Open the list"), h("span", {"class": "grow"}), h("small", {"class": "muted", "text": "Reached!" if p.pct >= 100 else (Math.abs(days) + " days late" if days < 0 else days + " days left")}) if days != None else None))
            el.append(h("div", {"class": "ggrid"}, all.map(map_g)))
        draw()
        live(el, ROWK, draw)
        return el
    # ---------- Sprints ----------
    spSel = None
    def sprintsView():
        el = h("div", {"class": "screen sprints"})
        def draw():
            el.textContent = ""
            sprints = CU.sprints()
            cur = sprints.find(lambda s: s.id == spSel) or CU.activeSprint()
            if cur:
                spSel = cur.id
            async def onclick_54():
                n = await UI.ask("New sprint", "Name", "Sprint " + (sprints.length + 1), "Create")
                if n and n.trim():
                    last = sprints[sprints.length - 1]
                    sp = CU.addSprint({"name": n.trim(), "start": FB.iso(Date(Date(last.end + "T12:00:00").getTime() + 86400000)) if last else FB.today()})
                    spSel = sp.id
                    FB.changed("settings")
            el.append(head("Sprints", "Plan work in time boxes, track story points and watch the burndown.", [h("button", {"class": "btn pri", "onclick": onclick_54}, ico("plus"), "New sprint")]))
            if not sprints.length:
                el.append(bun("No sprints yet.", "Create one, then give tasks a Sprint and Points."))
                return
            def map_s_2(s):
                def onclick_56():
                    spSel = s.id
                    draw()
                return h("button", {"class": "vtab" + (" on" if s.id == cur.id else ""), "onclick": onclick_56}, s.name)
            el.append(h("div", {"class": "vtabs"}, sprints.slice().reverse().map(map_s_2)))
            tasks = CU.sprintTasks(cur.name)
            pts = tasks.reduce(lambda s, t: s + CU.points(t), 0)
            donePts = tasks.filter(lambda t: CU.isDone(t.db, t.r)).reduce(lambda s, t: s + CU.points(t), 0)
            t0 = FB.today()
            left = Math.max(0, Math.ceil((Date(cur.end + "T12:00:00") - Date(t0 + "T12:00:00")) / 86400000))
            async def onclick_57():
                g = await UI.ask("Sprint goal", "Goal", cur.goal or "")
                if g != None:
                    l = sprints.slice()
                    l.find(lambda x: x.id == cur.id).goal = g
                    CU.saveSprints(l)
            el.append(h("div", {"class": "sphead2 card"}, h("div", {}, h("h2", {"text": cur.name}), h("p", {"class": "muted", "text": cur.start + " to " + cur.end + (" · " + left + " days left" if t0 <= cur.end else " · finished") + (" · " + cur.goal if cur.goal else "")})), h("div", {"class": "spstats"}, h("div", {}, h("b", {"text": String(tasks.length)}), h("small", {"text": "tasks"})), h("div", {}, h("b", {"text": donePts + " / " + pts}), h("small", {"text": "points done"})), h("div", {}, h("b", {"text": Math.round(donePts / pts * 100) + "%" if pts else "0%"}), h("small", {"text": "complete"}))), h("div", {"class": "row gap"}, h("button", {"class": "btn sm", "onclick": lambda: addToSprint(cur)}, ico("plus"), "Add tasks"), h("button", {"class": "btn sm", "onclick": onclick_57}, ico("target"), "Goal"), h("button", {"class": "btn sm", "onclick": lambda: finishSprint(cur)}, ico("check"), "Finish sprint"))))
            el.append(burndown(cur, tasks, pts))
            sts = ["To do", "In progress", "Review", "Done"]
            names = []
            def each_db(db):
                sp = CU.statusProp(db)
                if sp:
                    def each_o(o):
                        if not names.some(lambda n: lc(n) == lc(o.name)):
                            names.push(o.name)
                    sp.options.forEach(each_o)
            CU.lists().forEach(each_db)
            if not names.length:
                names.push(*sts)
            def map_n(n):
                col = tasks.filter(lambda t: lc(CU.cell(t.db, "Status", t.r)) == lc(n))
                return h("div", {"class": "bcol"}, h("h4", {}, n, h("small", {"text": " " + col.length + " · " + col.reduce(lambda s, t: s + CU.points(t), 0) + " pts"})), col.map(lambda t: taskLine(t)))
            el.append(h("div", {"class": "spboard"}, names.map(map_n)))
            prev = sprints.filter(lambda s: s.id != cur.id and s.end < t0).slice(-6)
            if prev.length:
                vals = prev.map(lambda s: [s.name, CU.sprintTasks(s.name).filter(lambda t: CU.isDone(t.db, t.r)).reduce(lambda a, t: a + CU.points(t), 0)])
                mx = Math.max(1, *vals.map(lambda v: v[1]))
                el.append(h("section", {"class": "card"}, h("h3", {"text": "Velocity"}), h("div", {"class": "wcols vel"}, vals.map(lambda [n, v]: h("div", {"class": "wc", "title": v + " points"}, h("b", {"text": String(v)}), h("i", {"style": "height:" + Math.round(v / mx * 100) + "%"}), h("small", {"text": n.slice(0, 10)}))))))
        def burndown(sp, tasks, total):
            days = []
            s = Date(sp.start + "T12:00:00")
            e = Date(sp.end + "T12:00:00")
            js(r"""for (let d = new Date(s); d <= e && days.length < 60; d.setDate(d.getDate() + 1)) days.push(FB.iso(d));""")
            W = 640
            H = 200
            P = 30
            n = Math.max(1, days.length - 1)
            mx = Math.max(1, total)
            def X(i):
                return P + (W - P * 2) * i / n
            def Y(v):
                return H - P - (H - P * 2) * v / mx
            t0 = FB.today()
            def closed(d):
                def keep_t_2(t):
                    c = CU.cell(t.db, "Closed", t.r)
                    return c and c <= d
                return tasks.filter(keep_t_2).reduce(lambda a, t: a + CU.points(t), 0)
            actual = days.map(lambda d, i: [X(i), Y(total - closed(d))] if d <= t0 else None).filter(Boolean)
            if actual.length == 1:
                actual = [[X(0), Y(total)], actual[0]]
            ideal = days.map(lambda d, i: [X(i), Y(total * (1 - i / n))])
            ns = "http://www.w3.org/2000/svg"
            svg = document.createElementNS(ns, "svg")
            svg.setAttribute("viewBox", "0 0 " + W + " " + H)
            svg.setAttribute("class", "burn")
            svg.setAttribute("role", "img")
            svg.setAttribute("aria-label", "Burndown chart")
            def line(pts, cls):
                p = document.createElementNS(ns, "polyline")
                p.setAttribute("points", pts.map(lambda x: x.join(",")).join(" "))
                p.setAttribute("class", cls)
                p.setAttribute("fill", "none")
                svg.append(p)
            line(ideal, "ideal")
            if actual.length:
                line(actual, "actual")
            t = document.createElementNS(ns, "text")
            t.setAttribute("x", P)
            t.setAttribute("y", 16)
            t.setAttribute("class", "lbl")
            t.textContent = total + " points at the start"
            svg.append(t)
            return h("section", {"class": "card"}, h("h3", {"text": "Burndown"}), svg if total else h("p", {"class": "muted sm", "text": "Give tasks Points to draw the burndown."}), h("p", {"class": "muted sm"}, h("span", {"class": "lgd ideal"}), "Ideal  ", h("span", {"class": "lgd actual"}), "Actual"))
        def addToSprint(sp):
            l = CU.allTasks().filter(lambda t: not CU.isDone(t.db, t.r) and not CU.cell(t.db, "Sprint", t.r))
            picked = Set()
            def map_t(t):
                def onchange_8(e):
                    picked.add(t.r.id) if e.target.checked else picked.delete(t.r.id)
                return h("label", {"class": "mitem"}, h("input", {"type": "checkbox", "onchange": onchange_8}), h("span", {"text": FB.rowTitle(t.db, t.r)}), h("small", {"text": t.db.title}))
            body = h("div", {"class": "pickbox"}, l.slice(0, 80).map(map_t) if l.length else h("p", {"class": "muted", "text": "Every open task already has a sprint."}))
            def footer_5(close):
                def onclick_59():
                    l.filter(lambda t: picked.has(t.r.id)).forEach(lambda t: FB.updateRow(t.db.id, t.r.id, {"Sprint": sp.name}, True))
                    FB.changed("db-rows")
                    close()
                    UI.toast("Added " + picked.size + " tasks.")
                return [h("button", {"class": "btn", "onclick": close}, "Cancel"), h("button", {"class": "btn pri", "onclick": onclick_59}, "Add")]
            UI.modal("Add tasks to " + sp.name, body, {"footer": footer_5})
        def finishSprint(sp):
            const open = CU.sprintTasks(sp.name).filter(lambda t: not CU.isDone(t.db, t.r))
            sprints = CU.sprints()
            next = sprints[sprints.findIndex(lambda s: s.id == sp.id) + 1]
            def then_ok(ok):
                if not ok:
                    return
                open.forEach(lambda t: FB.updateRow(t.db.id, t.r.id, {"Sprint": next.name if next else ""}, True))
                FB.changed("db-rows")
                UI.toast(sp.name + " is finished!")
            UI.confirm("Finish " + sp.name + "?", open.length + " unfinished tasks will " + ("move to " + next.name if next else "go back to the backlog") + "." if open.length else "Every task is done. Great sprint!", "Finish sprint").then(then_ok)
        draw()
        live(el, ROWK, draw)
        return el
    # ---------- Time ----------
    wkOff = 0
    def monday(off):
        d = Date()
        d.setHours(12, 0, 0, 0)
        d.setDate(d.getDate() - (d.getDay() + 6) % 7 + off * 7)
        return d
    def timeView():
        el = h("div", {"class": "screen timev"})
        def draw():
            el.textContent = ""
            m = monday(wkOff)
            def from_fn(_, i):
                d = Date(m)
                d.setDate(d.getDate() + i)
                return FB.iso(d)
            days = Array.from({"length": 7}, from_fn)
            log = CU.log().filter(lambda e: days.includes(FB.iso(Date(e.start))))
            t = CU.timer()
            def onclick_60():
                CU.stop()
                FB.changed("settings")
            def onclick_61():
                def pick_task_fn_x_2(x):
                    CU.start(x.db.id, x.r.id)
                    FB.changed("settings")
                return UI.pickTask("Start the timer on...", pick_task_fn_x_2)
            el.append(head("Time", "Track the time you spend on tasks and see it by day.", [h("button", {"class": "btn pri", "onclick": onclick_60}, ico("pause"), "Stop timer") if t else h("button", {"class": "btn pri", "onclick": onclick_61}, ico("play"), "Start timer"), h("button", {"class": "btn", "onclick": lambda: UI.pickTask("Add time to...", lambda x: manual(x))}, ico("plus"), "Add time"), h("button", {"class": "btn", "onclick": exportCsv}, ico("download"), "Export CSV")]))
            def onclick_62():
                wkOff -= 1
                draw()
            def onclick_63():
                wkOff += 1
                draw()
            def onclick_64():
                wkOff = 0
                draw()
            el.append(h("div", {"class": "row gap wknav"}, h("button", {"class": "btn sm", "onclick": onclick_62}, ico("arrow-left")), h("b", {"text": Date(days[0] + "T12:00:00").toLocaleDateString(undefined, {"month": "short", "day": "numeric"}) + " to " + Date(days[6] + "T12:00:00").toLocaleDateString(undefined, {"month": "short", "day": "numeric"})}), h("button", {"class": "btn sm", "onclick": onclick_63}, ico("arrow-right")), h("button", {"class": "btn sm", "onclick": onclick_64}, "This week") if wkOff else None))
            rows = Map()
            def each_e_2(e):
                k = e.db + ":" + e.row
                if not rows.has(k):
                    rows.set(k, {"title": e.title, "db": e.db, "row": e.row, "d": Array(7).fill(0)})
                rows.get(k).d[days.indexOf(FB.iso(Date(e.start)))] += e.ms
            log.forEach(each_e_2)
            if not rows.size:
                el.append(bun("No time tracked this week.", "Press play on any task."))
            else:
                tot = Array(7).fill(0)
                def map_r(r):
                    def each_v(v, i):
                        tot[i] += v
                    r.d.forEach(each_v)
                    return h("tr", {}, h("td", {"class": "tt", "text": r.title}), r.d.map(lambda v: h("td", {"text": CU.hours(v) + "" if v else ""})), h("td", {"class": "sum", "text": CU.hours(r.d.reduce(lambda a, b: a + b, 0)) + " h"}))
                trs = list(rows.values()).map(map_r)
                el.append(h("table", {"class": "ftable timetbl"}, h("thead", {}, h("tr", {}, h("th", {"text": "Task"}), days.map(lambda d: h("th", {"text": Date(d + "T12:00:00").toLocaleDateString(undefined, {"weekday": "short", "day": "numeric"})})), h("th", {"text": "Total"}))), h("tbody", {}, trs), h("tfoot", {}, h("tr", {}, h("td", {"text": "Total"}), tot.map(lambda v: h("td", {"text": CU.hours(v) + "" if v else ""})), h("td", {"class": "sum", "text": CU.hours(tot.reduce(lambda a, b: a + b, 0)) + " h"})))))
                el.append(h("section", {"class": "card"}, h("h3", {"text": "Entries"}), log.slice(0, 60).map(lambda e: h("div", {"class": "cuentry"}, h("b", {"text": e.title}), h("span", {"class": "muted sm", "text": Date(e.start).toLocaleString(undefined, {"weekday": "short", "hour": "2-digit", "minute": "2-digit"}) + (" · " + e.note if e.note else "")}), h("span", {"class": "grow"}), h("span", {"text": CU.fmt(e.ms)}), h("button", {"class": "ibtn", "aria-label": "Delete entry", "onclick": lambda: CU.deleteEntry(e.id)}, ico("trash"))))))
        def manual(x):
            hrs = h("input", {"class": "inp", "type": "number", "step": "0.25", "min": "0", "value": "1", "aria-label": "Hours"})
            day = h("input", {"class": "inp", "type": "date", "value": FB.today(), "aria-label": "Day"})
            note = h("input", {"class": "inp", "placeholder": "Note (optional)", "aria-label": "Note"})
            def footer_6(close):
                def onclick_66():
                    if CU.addManual(x.db.id, x.r.id, hrs.value, day.value, note.value):
                        close()
                        FB.changed("settings")
                return [h("button", {"class": "btn", "onclick": close}, "Cancel"), h("button", {"class": "btn pri", "onclick": onclick_66}, "Add time")]
            UI.modal("Add time to " + FB.rowTitle(x.db, x.r), h("div", {"class": "form"}, h("label", {"class": "frow"}, h("span", {"text": "Hours"}), hrs), h("label", {"class": "frow"}, h("span", {"text": "Day"}), day), note), {"footer": footer_6})
        def exportCsv():
            def q(s):
                return "\"" + String("" if s == None else s).replace(regex(r'"', "g"), "\"\"") + "\""
            lines = ["Task,Start,End,Hours,Person,Note"].concat(CU.log().map(lambda e: [q(e.title), Date(e.start).toISOString(), Date(e.end).toISOString(), CU.hours(e.ms), q(e.by), q(e.note)].join(",")))
            UI.saveToDisk("time-entries.csv", lines.join("\n"), "text/csv")
        draw()
        live(el, ["settings", "db-rows", "restore"], draw)
        return el
    # ---------- Workload ----------
    wlOff = 0
    def workloadView():
        el = h("div", {"class": "screen workload"})
        def draw():
            el.textContent = ""
            cap = Number(FB.settings().capacity) or 40
            m = monday(wlOff)
            def from_fn_2(_, i):
                d = Date(m)
                d.setDate(d.getDate() + i * 7)
                return d
            weeks = Array.from({"length": 4}, from_fn_2)
            def wkIdx(iso):
                t = Date(iso + "T12:00:00").getTime()
                return weeks.findIndex(lambda w: t >= w.getTime() - 43200000 and t < w.getTime() + 7 * 86400000 - 43200000)
            people = Map()
            def add(who, wi, hrs, t):
                if wi < 0:
                    return
                if not people.has(who):
                    people.set(who, weeks.map(lambda: {"h": 0, "t": []}))
                c = people.get(who)[wi]
                c.h += hrs
                c.t.push(t)
            def each_t_5(t):
                est = Number(CU.cell(t.db, "Estimate", t.r)) or 0
                due = CU.cell(t.db, "Due", t.r)
                if not est or not due:
                    return
                who = CU.cell(t.db, "Assignee", t.r) or "Unassigned"
                st = CU.cell(t.db, "Start", t.r)
                if st and st < due:
                    days = []
                    js(r"""for (let d = new Date(st + 'T12:00:00'), e = new Date(due + 'T12:00:00'); d <= e && days.length < 90; d.setDate(d.getDate() + 1)) if (d.getDay() % 6) days.push(FB.iso(d));""")
                    days.forEach(lambda d: add(who, wkIdx(d), est / days.length, t))
                else:
                    add(who, wkIdx(due), est, t)
            CU.allTasks().filter(lambda t: not CU.isDone(t.db, t.r)).forEach(each_t_5)
            el.append(head("Workload", "Estimated hours per person per week. A task counts on its due date, or is spread between its start and due dates.", [h("label", {"class": "row gap muted sm"}, "Hours per week", h("input", {"class": "inp sm", "type": "number", "min": "1", "value": String(cap), "style": "width:80px", "aria-label": "Hours per week", "onchange": lambda e: FB.setSetting("capacity", Number(e.target.value) or 40)}))]))
            def onclick_67():
                wlOff -= 1
                draw()
            def onclick_68():
                wlOff += 1
                draw()
            def onclick_69():
                wlOff = 0
                draw()
            el.append(h("div", {"class": "row gap wknav"}, h("button", {"class": "btn sm", "onclick": onclick_67}, ico("arrow-left")), h("b", {"text": weeks[0].toLocaleDateString(undefined, {"month": "short", "day": "numeric"}) + " to " + Date(weeks[3].getTime() + 6 * 86400000).toLocaleDateString(undefined, {"month": "short", "day": "numeric"})}), h("button", {"class": "btn sm", "onclick": onclick_68}, ico("arrow-right")), h("button", {"class": "btn sm", "onclick": onclick_69}, "This week") if wlOff else None))
            if not people.size:
                el.append(bun("Nothing to plan yet.", "Give open tasks an Assignee, a Due date and an Estimate."))
                return
            def map_2([who, cells]):
                def map_c_3(c):
                    pct = Math.min(100, Math.round(c.h / cap * 100))
                    over = c.h > cap
                    def onclick_71(e):
                        if c.t.length:
                            UI.menu(e.currentTarget, c.t.slice(0, 12).map(lambda t: {"label": FB.rowTitle(t.db, t.r), "icon": "list-checks", "onclick": lambda: open(t.db, t.r)}))
                    return h("button", {"class": "wlc" + (" over" if over else ""), "title": c.t.length + " tasks", "onclick": onclick_71}, h("i", {"style": "width:" + pct + "%"}), h("span", {"text": Math.round(c.h * 10) / 10 + " h" if c.h else ""}))
                return [h("div", {"class": "wlp"}, av("" if who == "Unassigned" else who), who), cells.map(map_c_3)]
            el.append(h("div", {"class": "wlgrid", "style": "--cols:" + weeks.length}, h("div", {"class": "wlh"}), weeks.map(lambda w: h("div", {"class": "wlh", "text": w.toLocaleDateString(undefined, {"month": "short", "day": "numeric"})})), list(people.entries()).map(map_2)))
        draw()
        live(el, ROWK, draw)
        return el
    # ---------- routes ----------
    UI.extraRoutes = {"spaces": spacesView, "everything": lambda: everythingView(False), "mywork": lambda: everythingView(True), "dash": dashView, "goals": goalsView, "sprints": sprintsView, "time": timeView, "workload": workloadView}
    UI.extraTitles = {"spaces": "Spaces", "everything": "Everything", "mywork": "My work", "dash": "Dashboards", "goals": "Goals", "sprints": "Sprints", "time": "Time", "workload": "Workload"}
    # ---------- the time tracker pill in the sidebar ----------
    tick = None
    def track_pill():
        t = CU.timer()
        def onclick_72(e):
            if t:
                def onclick_73():
                    x = CU.stop()
                    FB.changed("settings")
                    if x:
                        UI.toast("Saved " + CU.fmt(x.ms) + " on " + x.title + ".")
                def onclick_74():
                    CU.setTimer(None)
                    FB.changed("settings")
                UI.menu(e.currentTarget, [{"label": "Stop and save", "icon": "pause", "onclick": onclick_73}, {"label": "Discard", "icon": "trash", "danger": True, "onclick": onclick_74}, {"label": "Open the timesheet", "icon": "clock", "onclick": lambda: UI.go("#/time")}])
            else:
                def pick_task_fn_x_3(x):
                    CU.start(x.db.id, x.r.id)
                    FB.changed("settings")
                UI.pickTask("Start the timer on...", pick_task_fn_x_3)
        b = h("button", {"class": "syncpill trackpill" + (" on" if t else ""), "title": "Stop the timer" if t else "Time tracker", "onclick": onclick_72}, ico("pause" if t else "play"), h("span", {"class": "tt", "text": CU.fmt(Date.now() - t.start) + " " + CU.titleOf(t.db, t.row) if t else "Track time"}))
        clearInterval(tick)
        if t:
            def every_2():
                x = document.querySelector(".trackpill .tt")
                c = CU.timer()
                if not x or not c:
                    clearInterval(tick)
                    return
                x.textContent = CU.fmt(Date.now() - c.start) + " " + CU.titleOf(c.db, c.row)
            tick = setInterval(every_2, 1000)
        return b
    UI.trackPill = track_pill
    # ---------- extras in the task window: timer, subtasks, dependencies ----------
    UI.peekHide = lambda db, p: db.kind == "tasks" and (p.name == "Subtasks" or p.name == "Blocked by")
    def peek_extras(db, row):
        if db.kind != "tasks":
            return None
        CU.upgrade(db)
        box = h("div", {"class": "cupeek"})
        def rel(name):
            return FB.propBy(db, name)
        def draw():
            box.textContent = ""
            t = CU.timer()
            run = t and t.row == row.id
            est = Number(CU.cell(db, "Estimate", row)) or 0
            trk = Number(CU.cell(db, "Tracked", row)) or 0
            def onclick_75():
                if run:
                    CU.stop()
                else:
                    CU.start(db.id, row.id)
                FB.changed("settings")
                draw()
            box.append(h("div", {"class": "cutime"}, h("button", {"class": "btn sm" + (" pri" if run else ""), "onclick": onclick_75}, ico("pause" if run else "play"), "Stop timer" if run else "Start timer"), h("span", {"class": "muted sm", "text": trk + " h tracked" + (" of " + est + " h estimated" if est else "")}), h("div", {"class": "gbar sm"}, h("i", {"style": "width:" + Math.min(100, Math.round(trk / est * 100)) + "%"})) if est else None))
            sp = rel("Subtasks")
            subs = (sp and row.cells[sp.id] or []).map(lambda id: db.rows.find(lambda x: x.id == id)).filter(Boolean)
            def onkeydown_2(e):
                if e.key == "Enter" and e.target.value.trim():
                    n = FB.addRows(db.id, [{"Name": e.target.value.trim(), "Assignee": CU.cell(db, "Assignee", row) or "", "Due": CU.cell(db, "Due", row) or ""}], True)[0]
                    baseSet(sp, subs.map(lambda x: x.id).concat(n.id))
                    FB.changed("db-rows", db.id)
                    draw()
            addSub = h("input", {"class": "inp sm", "placeholder": "Add a subtask and press Enter", "aria-label": "Add a subtask", "onkeydown": onkeydown_2})
            def map_x_2(x):
                def onclick_78():
                    toggleDone(db, x)
                    draw()
                def onclick_79():
                    baseSet(sp, subs.filter(lambda y: y != x).map(lambda y: y.id))
                    draw()
                return h("div", {"class": "cusub" + (" done" if CU.isDone(db, x) else "")}, h("button", {"class": "lcheck" + (" on" if CU.isDone(db, x) else ""), "aria-label": "Done", "onclick": onclick_78}, ico("check")), h("span", {"text": FB.rowTitle(db, x)}), h("button", {"class": "ibtn", "title": "Remove from subtasks", "aria-label": "Remove subtask", "onclick": onclick_79}, ico("x")))
            box.append(h("div", {"class": "cusec"}, h("h4", {}, "Subtasks", h("small", {"text": " " + subs.filter(lambda x: CU.isDone(db, x)).length + " / " + subs.length})), subs.map(map_x_2), addSub))
            bp = rel("Blocked by")
            bl = (bp and row.cells[bp.id] or []).map(lambda id: db.rows.find(lambda x: x.id == id)).filter(Boolean)
            others = db.rows.filter(lambda x: x.id != row.id and not bl.includes(x))
            def onchange_9(e):
                if e.target.value:
                    baseSet(bp, bl.map(lambda x: x.id).concat(e.target.value))
                    draw()
            pick = h("select", {"class": "sel sm", "aria-label": "Add a dependency", "onchange": onchange_9}, [h("option", {"value": "", "text": "Waiting on... (pick a task)"})].concat(others.slice(0, 200).map(lambda x: h("option", {"value": x.id, "text": FB.rowTitle(db, x)}))))
            def map_x_3(x):
                def onclick_81():
                    baseSet(bp, bl.filter(lambda y: y != x).map(lambda y: y.id))
                    draw()
                return h("div", {"class": "cusub" + (" done" if CU.isDone(db, x) else "")}, ico("check" if CU.isDone(db, x) else "lock"), h("span", {"text": "Waiting on " + FB.rowTitle(db, x)}), h("button", {"class": "ibtn", "aria-label": "Remove dependency", "onclick": onclick_81}, ico("x")))
            box.append(h("div", {"class": "cusec"}, h("h4", {}, "Dependencies", h("span", {"class": "chip c-red", "text": "Blocked"}) if bl.some(lambda x: not CU.isDone(db, x)) else None), bl.map(map_x_3), pick))
        def baseSet(p, ids):
            if not p:
                return
            row.cells[p.id] = ids
            row.updated = Date.now()
            db.updated = Date.now()
            FB.changed("db-rows", db.id)
        draw()
        return box
    UI.peekExtras = peek_extras
fn_root_03jo(window if typeof(window) != "undefined" else globalThis)
