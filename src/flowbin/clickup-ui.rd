# radix: js
# Flowbin work management screens (Unlicense / CC0): Spaces, Everything, My work, Dashboards, Goals, Sprints, Time and Workload,
# plus the task extras in the row window (timer, subtasks, dependencies) and the time tracker pill in the sidebar. Data lives in clickup.js.
def fn_root_ay6w(root):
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
        def find_x(x):
            return lc(x.name) == lc(v)
        o = p and p.options and p.options.find(find_x)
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
        def find_o(o):
            return not regex(r"^(done|complete|completed|closed)$", "i").test(o.name)
        reopen = (st.options.find(find_o) or st.options[0]).name
        def find_o_2(o):
            return regex(r"^done$", "i").test(o.name)
        FB.updateRow(db.id, r.id, {"Status": reopen if done else (st.options.find(find_o_2) or st.options[st.options.length - 1]).name})
    def listChip(db):
        def onclick_2(e):
            return e.stopPropagation()
        return h("a", {"class": "culist", "href": "#/p/" + db.id, "onclick": onclick_2}, ico("list-checks"), db.title)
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
        js(r"""const { db, r } = t;""")
        declare db, r
        done = CU.isDone(db, r)
        run = CU.timer() and CU.timer().row == r.id
        est = Number(CU.cell(db, "Estimate", r)) or 0
        trk = Number(CU.cell(db, "Tracked", r)) or 0
        subs = (CU.cell(db, "Subtasks", r) or []).length
        def map_id(id):
            def find_x_2(x):
                return x.id == id
            return db.rows.find(find_x_2)
        def keep_x(x):
            return x and not CU.isDone(db, x)
        blockers = (CU.cell(db, "Blocked by", r) or []).map(map_id).filter(keep_x).length
        def onclick_3(e):
            if not e.target.closest("button,a"):
                open(db, r)
        def onclick_4():
            return toggleDone(db, r)
        def onclick_5():
            if run:
                CU.stop()
            else:
                CU.start(db.id, r.id)
            FB.changed("settings")
        return h("div", {"class": "cutask" + (" done" if done else ""), "onclick": onclick_3}, h("button", {"class": "lcheck" + (" on" if done else ""), "role": "checkbox", "aria-checked": String(done), "aria-label": "Mark as done", "onclick": onclick_4}, ico("check")), h("span", {"class": "cut"}, FB.rowTitle(db, r) or "Untitled"), h("span", {"class": "chip c-red", "title": "Waiting for another task"}, ico("lock"), "Blocked") if blockers else None, h("span", {"class": "chip c-gray", "title": "Subtasks"}, ico("list"), String(subs)) if subs else None, None if o.noList else listChip(db), priChip(db, CU.cell(db, "Priority", r)), dueChip(CU.cell(db, "Due", r)), h("span", {"class": "cuhrs", "title": "Tracked / estimate"}, ico("clock"), (trk if trk else 0) + (" / " + est if est else "") + " h") if est or trk else None, av(CU.cell(db, "Assignee", r)), h("button", {"class": "ibtn cutimer" + (" on" if run else ""), "title": "Stop the timer" if run else "Start the timer", "aria-label": "Timer", "onclick": onclick_5}, ico("pause" if run else "play")))
    # ---------- task picker ----------
    def pick_task(title, cb):
        inp = h("input", {"class": "inp", "placeholder": "Find a task...", "aria-label": "Find a task"})
        box = h("div", {"class": "pickbox"})
        let m
        def draw():
            box.textContent = ""
            q = lc(inp.value)
            def keep_t(t):
                return not CU.isDone(t.db, t.r) and (not q or lc(FB.rowTitle(t.db, t.r)).includes(q))
            l = CU.allTasks().filter(keep_t).slice(0, 40)
            if not l.length:
                box.append(h("p", {"class": "muted", "text": "No open tasks match."}))
            def each_t(t):
                def onclick_6():
                    m.close()
                    cb(t)
                return box.append(h("button", {"class": "mitem", "onclick": onclick_6}, ico("list-checks"), h("span", {"text": FB.rowTitle(t.db, t.r)}), h("small", {"text": t.db.title})))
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
                def keep_c(c):
                    return c.folder
                folders = FB.children(s.id).filter(keep_c)
                def reduce_n(n, db):
                    def keep_r(r):
                        return not CU.isDone(db, r)
                    return n + db.rows.filter(keep_r).length
                openN = lists.reduce(reduce_n, 0)
                hex = CU.SPACE_HEX[(s.space or {}).color] or HEX.green
                def map_f(f):
                    def keep_c_2(c):
                        return c.kind == "tasks"
                    def map_l(l):
                        return h("a", {"class": "spl", "href": "#/p/" + l.id}, ico("list-checks"), l.title)
                    return h("div", {"class": "spfold"}, h("small", {"text": f.title}), FB.children(f.id).filter(keep_c_2).map(map_l))
                def keep_c_3(c):
                    return c.kind == "tasks"
                def map_l_2(l):
                    return h("a", {"class": "spl", "href": "#/p/" + l.id}, ico("list-checks"), l.title)
                async def onclick_7():
                    n = await UI.ask("New list", "List name", "New list", "Create")
                    if n and n.trim():
                        l = CU.createList(n.trim(), s.id, [])
                        UI.go("#/p/" + l.id)
                async def onclick_8():
                    n = await UI.ask("New folder", "Folder name", "New folder", "Create")
                    if n and n.trim():
                        f = FB.createPage({"title": n.trim(), "icon": "folder", "parent": s.id, "body": ""})
                        f.folder = True
                        FB.changed("page-edit", f.id)
                return h("article", {"class": "spcard", "style": "--sp:" + hex}, h("a", {"class": "sphead", "href": "#/p/" + s.id}, h("span", {"class": "sptile"}, UI.pageIcon(s) if UI.pageIcon else ico("folder")), h("b", {"text": s.title})), h("p", {"class": "muted sm", "text": folders.length + (" folder" if folders.length == 1 else " folders") + " · " + lists.length + (" list" if lists.length == 1 else " lists") + " · " + openN + " open tasks"}), h("div", {"class": "splists"}, folders.map(map_f), FB.children(s.id).filter(keep_c_3).map(map_l_2)), h("div", {"class": "row gap"}, h("button", {"class": "btn sm", "onclick": onclick_7}, ico("plus"), "List"), h("button", {"class": "btn sm", "onclick": onclick_8}, ico("folder"), "Folder")))
            el.append(h("div", {"class": "spgrid"}, sp.map(map_s)))
            def keep_db(db):
                def any_p(p):
                    return p.space
                return not FB.pathOf(db.id).some(any_p)
            loose = CU.lists().filter(keep_db)
            if loose.length:
                def map_l_3(l):
                    return h("a", {"class": "spl", "href": "#/p/" + l.id}, ico("list-checks"), l.title)
                el.append(h("h3", {"class": "cuh3", "text": "Lists outside a space"}), h("div", {"class": "splists loose"}, loose.map(map_l_3)))
        def newSpace():
            name = h("input", {"class": "inp", "placeholder": "Space name", "value": "", "aria-label": "Space name"})
            color = "green"
            tmpl = "Software team"
            def map_c(c):
                def onclick_9(e):
                    color = c
                    def each_x(x):
                        return x.classList.toggle("on", x == e.currentTarget)
                    sw.querySelectorAll(".sw").forEach(each_x)
                return h("button", {"class": "sw" + (" on" if c == color else ""), "style": "background:" + CU.SPACE_HEX[c], "title": c, "aria-label": c, "onclick": onclick_9})
            sw = h("div", {"class": "swrow"}, CU.SPACE_COLORS.map(map_c))
            def map_k(k):
                def onclick_10(e):
                    tmpl = k
                    def each_x_2(x):
                        return x.classList.toggle("on", x == e.currentTarget)
                    ts.querySelectorAll(".tplb").forEach(each_x_2)
                return h("button", {"class": "tplb" + (" on" if k == tmpl else ""), "onclick": onclick_10}, ico(CU.SPACE_TEMPLATES[k].icon), k)
            ts = h("div", {"class": "tmpl"}, Object.keys(CU.SPACE_TEMPLATES).map(map_k))
            def footer_2(close):
                def onclick_11():
                    r = CU.createSpace(name.value.trim() or tmpl, color, tmpl)
                    close()
                    UI.toast("Made the space " + r.space.title + "!")
                    UI.go("#/spaces")
                return [h("button", {"class": "btn", "onclick": close}, "Cancel"), h("button", {"class": "btn pri", "onclick": onclick_11}, "Create space")]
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
            def map_2([v, t]):
                return h("option", {"value": v, "selected": ev[key] == v, "text": t})
            return h("select", {"class": "sel sm", "aria-label": label, "onchange": onchange_2}, opts.map(map_2))
        def draw():
            all = CU.allTasks()
            def map_t(t):
                return CU.cell(t.db, "Assignee", t.r)
            who = [*Set(all.map(map_t).filter(Boolean))]
            bar.textContent = ""
            def oninput_2(e):
                ev.q = e.target.value
                list()
            def map_w(w):
                return [w, w]
            def map_3([n]):
                return [n, n]
            def map_d(d):
                return [d.id, d.title]
            bar.append(h("input", {"class": "inp sm", "placeholder": "Search tasks...", "value": ev.q, "aria-label": "Search tasks", "oninput": oninput_2}), sel("Assignee", "who", [["all", "Everyone"], ["me", "Me"], ["none", "Unassigned"]].concat(who.map(map_w))), sel("Priority", "pri", [["all", "Any priority"]].concat(CU.PRIORITIES.map(map_3))), sel("Status", "st", [["open", "Open"], ["done", "Done"], ["all", "All"]]), sel("List", "list", [["all", "All lists"]].concat(CU.lists().map(map_d))), sel("Group by", "group", [["list", "Group: list"], ["status", "Group: status"], ["assignee", "Group: assignee"], ["priority", "Group: priority"], ["due", "Group: due date"], ["none", "No grouping"]]))
            list()
        def keyOf(t):
            js(r"""const { db, r } = t;""")
            declare db, r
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
            def keep_t_2(t):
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
            l = CU.allTasks().filter(keep_t_2)
            def rank(t):
                p = CU.cell(t.db, "Priority", t.r)
                def find_index([n]):
                    return n == p
                i = CU.PRIORITIES.findIndex(find_index)
                return 9 if i < 0 else i
            def compare_a(a, b):
                return (CU.cell(a.db, "Due", a.r) or "9999").localeCompare(CU.cell(b.db, "Due", b.r) or "9999") or rank(a) - rank(b)
            l.sort(compare_a)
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
            def each([k, ts]):
                def map_t_2(t):
                    return taskLine(t, {"noList": ev.group == "list"})
                return out.append(h("section", {"class": "card cugroup"}, h("h3", {}, k, h("small", {"text": " " + ts.length})) if k else None, ts.slice(0, 200).map(map_t_2)))
            [*groups.entries()].forEach(each)
        def onclick_12():
            return UI.go("#/everything" if mine else "#/mywork")
        el.append(head("My work" if mine else "Everything", "Tasks assigned to you across every list." if mine else "Every task from every list in one place.", [h("button", {"class": "btn", "onclick": onclick_12}, ico("layout-grid" if mine else "user"), "See everything" if mine else "My work")]), bar, out)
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
            def keep_t_3(t):
                return t.db.id == w.list
            l = l.filter(keep_t_3)
        def keep_t_4(t):
            return matchFilter(t, w.filter)
        return l.filter(keep_t_4) if w.filter else l
    def groupCount(l, by):
        m = Map()
        def each_t_3(t):
            k = t.db.title if by == "List" else CU.cell(t.db, by, t.r)
            if Array.isArray(k):
                k = k[0]
            k = k or "None"
            m.set(k, (m.get(k) or 0) + 1)
        l.forEach(each_t_3)
        def compare_a_2(a, b):
            return b[1] - a[1]
        return [*m.entries()].sort(compare_a_2)
    PAL = ["#6fd42f", "#ff8a1f", "#22d3ee", "#a78bfa", "#f472b6", "#facc15", "#60a5fa", "#f87171", "#8c8c8c"]
    def widgetBody(w):
        l = widgetTasks(w)
        if w.type == "count":
            def reduce_s(s, t):
                return s + (Number(CU.cell(t.db, w.sum, t.r)) or 0)
            n = l.reduce(reduce_s, 0) if w.sum else l.length
            return h("div", {"class": "wnum"}, h("b", {"text": String(Math.round(n * 100) / 100)}), h("small", {"text": w.sum if w.sum else ("task" if l.length == 1 else "tasks")}))
        if w.type == "bar":
            const g = groupCount(l, w.by or "Status")
            def map_x(x):
                return x[1]
            max = Math.max(1, *g.map(map_x))
            def map_4([k, n], i):
                return h("div", {"class": "wbar"}, h("span", {"class": "wl", "text": k}), h("span", {"class": "wt"}, h("i", {"style": "width:" + Math.round(n / max * 100) + "%;background:" + PAL[i % PAL.length]})), h("span", {"class": "wn", "text": String(n)}))
            return h("div", {"class": "wbars"}, g.slice(0, 10).map(map_4)) if g.length else h("p", {"class": "muted sm", "text": "No tasks yet."})
        if w.type == "donut":
            const g = groupCount(l, w.by or "Priority")
            def reduce_s_2(s, x):
                return s + x[1]
            const tot = g.reduce(reduce_s_2, 0) or 1
            acc = 0
            js(r"""const stops = g.map(([, n], i) => { const a = acc / tot * 360; acc += n; return PAL[i % PAL.length] + ' ' + a + 'deg ' + (acc / tot * 360) + 'deg'; }).join(',');""")
            declare stops
            def map_5([k, n], i):
                return h("li", {}, h("i", {"style": "background:" + PAL[i % PAL.length]}), k, h("small", {"text": " " + n}))
            return h("div", {"class": "wdonut"}, h("div", {"class": "ring", "style": "background:conic-gradient(" + (stops if g.length else "#262626 0 360deg") + ")"}, h("span", {"text": String(tot)})), h("ul", {}, g.slice(0, 8).map(map_5)))
        if w.type == "list":
            def compare_a_3(a, b):
                return (CU.cell(a.db, "Due", a.r) or "9").localeCompare(CU.cell(b.db, "Due", b.r) or "9")
            s = l.slice().sort(compare_a_3).slice(0, 8)
            def map_t_3(t):
                return taskLine(t, {"noList": True})
            return h("div", {}, s.map(map_t_3)) if s.length else h("p", {"class": "muted sm", "text": "Nothing here. Nice!"})
        if w.type == "progress":
            all = widgetTasks(Object.assign({}, w, {"filter": ""}))
            def keep_t_5(t):
                return CU.isDone(t.db, t.r)
            done = all.filter(keep_t_5).length
            pct = Math.round(done / all.length * 100) if all.length else 0
            return h("div", {"class": "wprog"}, h("b", {"text": pct + "%"}), h("div", {"class": "gbar"}, h("i", {"style": "width:" + pct + "%"})), h("small", {"text": done + " of " + all.length + " done"}))
        if w.type == "time":
            days = []
            cfor let i = 6; i >= 0; i -= 1:
                const d = Date()
                d.setDate(d.getDate() - i)
                days.push(FB.iso(d))
            def map_d_2(d):
                return [d, 0]
            by = Map(days.map(map_d_2))
            def each_e(e):
                const d = FB.iso(Date(e.start))
                if by.has(d):
                    by.set(d, by.get(d) + e.ms)
            CU.log().forEach(each_e)
            const mx = Math.max(3600000, *by.values())
            def reduce_s_3(s, x):
                return s + x
            const tot = [*by.values()].reduce(reduce_s_3, 0)
            def map_d_3(d):
                return h("div", {"class": "wc", "title": CU.hours(by.get(d)) + " h"}, h("i", {"style": "height:" + Math.round(by.get(d) / mx * 100) + "%"}), h("small", {"text": Date(d + "T12:00:00").toLocaleDateString(undefined, {"weekday": "short"}).slice(0, 2)}))
            return h("div", {}, h("div", {"class": "wcols"}, days.map(map_d_3)), h("p", {"class": "muted sm", "text": CU.hours(tot) + " hours tracked in the last 7 days"}))
        if w.type == "workload":
            const g = Map()
            def keep_t_6(t):
                return not CU.isDone(t.db, t.r)
            def each_t_4(t):
                a = CU.cell(t.db, "Assignee", t.r) or "Unassigned"
                g.set(a, (g.get(a) or 0) + (Number(CU.cell(t.db, "Estimate", t.r)) or 0))
            l.filter(keep_t_6).forEach(each_t_4)
            const mx = Math.max(1, *g.values())
            def map_6([k, n], i):
                return h("div", {"class": "wbar"}, h("span", {"class": "wl", "text": k}), h("span", {"class": "wt"}, h("i", {"style": "width:" + Math.round(n / mx * 100) + "%;background:" + PAL[i % PAL.length]})), h("span", {"class": "wn", "text": n + " h"}))
            return h("div", {"class": "wbars"}, [*g.entries()].map(map_6)) if g.size else h("p", {"class": "muted sm", "text": "Add estimates to see the workload."})
        return h("p", {"class": "muted", "text": "Unknown widget"})
    def widgetDialog(d, w, done):
        isNew = not w
        w = Object.assign({}, w) if w else {"id": FB.uid("w"), "type": "count", "title": "New widget", "filter": "open", "by": "Status"}
        def f(label, node):
            return h("label", {"class": "frow"}, h("span", {"text": label}), node)
        def sel(key, opts):
            def onchange_3(e):
                w[key] = e.target.value
            def map_7([v, t]):
                return h("option", {"value": v, "selected": w[key] == v, "text": t})
            return h("select", {"class": "sel", "onchange": onchange_3}, opts.map(map_7))
        def oninput_3(e):
            w.title = e.target.value
        title = h("input", {"class": "inp", "value": w.title, "aria-label": "Title", "oninput": oninput_3})
        def map_x_2(x):
            return [x.id, x.title]
        def onchange_4(e):
            w.wide = e.target.checked
        def footer_3(close):
            def onclick_13():
                done(w)
                close()
            return [h("button", {"class": "btn", "onclick": close}, "Cancel"), h("button", {"class": "btn pri", "onclick": onclick_13}, "Add widget" if isNew else "Save")]
        UI.modal("Add a widget" if isNew else "Edit the widget", h("div", {"class": "form"}, f("Title", title), f("Type", sel("type", [["count", "Number"], ["bar", "Bar chart"], ["donut", "Donut chart"], ["list", "Task list"], ["progress", "Progress"], ["workload", "Workload (hours per person)"], ["time", "Time tracked"]])), f("Show", sel("filter", [["", "All tasks"], ["open", "Open"], ["overdue", "Overdue"], ["today", "Due today or earlier"], ["week", "Due in 7 days"], ["nodate", "No due date"], ["done", "Done"]])), f("Group by (charts)", sel("by", [["Status", "Status"], ["Priority", "Priority"], ["Assignee", "Assignee"], ["Sprint", "Sprint"], ["List", "List"], ["Tags", "Tag"]])), f("Add up (numbers)", sel("sum", [["", "Count tasks"], ["Estimate", "Estimate hours"], ["Points", "Story points"], ["Tracked", "Tracked hours"]])), f("List", sel("list", [["all", "All lists"]].concat(CU.lists().map(map_x_2)))), f("Wide", h("input", {"type": "checkbox", "checked": not not w.wide, "onchange": onchange_4}))), {"footer": footer_3})
    def dashView():
        el = h("div", {"class": "screen dash"})
        def draw():
            el.textContent = ""
            all = CU.dashboards()
            def find_x_3(x):
                return x.id == dashId
            d = all.find(find_x_3) or all[0]
            dashId = d.id
            def save():
                CU.saveDash(all)
            async def onclick_14():
                n = await UI.ask("New dashboard", "Name", "Team dashboard", "Create")
                if n and n.trim():
                    nd = {"id": FB.uid("d"), "name": n.trim(), "widgets": []}
                    all.push(nd)
                    dashId = nd.id
                    save()
            def onclick_15():
                def widget_dialog_fn_w(w):
                    d.widgets.push(w)
                    save()
                return widgetDialog(d, None, widget_dialog_fn_w)
            el.append(head("Dashboards", "Charts and numbers for your tasks, time and people.", [h("button", {"class": "btn", "onclick": onclick_14}, ico("plus"), "New dashboard"), h("button", {"class": "btn pri", "onclick": onclick_15}, ico("plus"), "Add widget")]))
            def map_x_3(x):
                def onclick_16():
                    dashId = x.id
                    draw()
                return h("button", {"class": "vtab" + (" on" if x.id == d.id else ""), "onclick": onclick_16}, x.name)
            def onclick_17(e):
                async def onclick_18():
                    n = await UI.ask("Rename dashboard", "Name", d.name)
                    if n and n.trim():
                        d.name = n.trim()
                        save()
                def onclick_19():
                    i = all.indexOf(d)
                    all.splice(i, 1)
                    dashId = None
                    save()
                return UI.menu(e.currentTarget, [{"label": "Rename", "icon": "pencil", "onclick": onclick_18}, {"label": "Delete", "icon": "trash", "danger": True, "disabled": all.length < 2, "onclick": onclick_19}])
            el.append(h("div", {"class": "vtabs"}, all.map(map_x_3), h("button", {"class": "ibtn", "title": "Rename or delete this dashboard", "aria-label": "Dashboard options", "onclick": onclick_17}, ico("ellipsis"))))
            if not d.widgets.length:
                el.append(bun("This dashboard is empty.", "Add a widget to start."))
                return
            def map_w_2(w, i):
                def onclick_20(e):
                    def onclick_21():
                        def widget_dialog_fn_nw(nw):
                            d.widgets[i] = nw
                            save()
                        return widgetDialog(d, w, widget_dialog_fn_nw)
                    def onclick_22():
                        d.widgets.splice(i - 1, 0, d.widgets.splice(i, 1)[0])
                        save()
                    def onclick_23():
                        d.widgets.splice(i + 1, 0, d.widgets.splice(i, 1)[0])
                        save()
                    def onclick_24():
                        d.widgets.splice(i, 1)
                        save()
                    return UI.menu(e.currentTarget, [{"label": "Edit", "icon": "pencil", "onclick": onclick_21}, {"label": "Move earlier", "icon": "arrow-left", "disabled": i == 0, "onclick": onclick_22}, {"label": "Move later", "icon": "arrow-right", "disabled": i == d.widgets.length - 1, "onclick": onclick_23}, {"label": "Remove", "icon": "trash", "danger": True, "onclick": onclick_24}])
                return h("section", {"class": "card widget" + (" wide" if w.wide else "") + " w-" + w.type}, h("div", {"class": "wh"}, h("b", {"text": w.title}), h("span", {"class": "grow"}), h("button", {"class": "ibtn", "title": "Widget options", "aria-label": "Widget options", "onclick": onclick_20}, ico("ellipsis"))), widgetBody(w))
            el.append(h("div", {"class": "wgrid"}, d.widgets.map(map_w_2)))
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
        def map_8([v, t]):
            return h("option", {"value": v, "selected": g.kind == v, "text": t})
        kind = h("select", {"class": "sel", "onchange": onchange_5}, [["number", "A number to reach"], ["tasks", "Finish all tasks in a list"]].map(map_8))
        ex = h("div", {"class": "form"}, h("label", {"class": "frow"}, h("span", {"text": "Target"}), inp("target", "number")), h("label", {"class": "frow"}, h("span", {"text": "Now"}), inp("current", "number")), h("label", {"class": "frow"}, h("span", {"text": "Unit"}), inp("unit", "text", "for example $, sales, km")))
        def onchange_6(e):
            g.list = e.target.value
        def map_d_4(d):
            return h("option", {"value": d.id, "selected": g.list == d.id, "text": d.title})
        lst = h("label", {"class": "frow", "style": "" if g.kind == "tasks" else "display:none"}, h("span", {"text": "List"}), h("select", {"class": "sel", "onchange": onchange_6}, CU.lists().map(map_d_4)))
        ex.style.display = "none" if g.kind == "tasks" else ""
        def footer_4(close):
            def onclick_25():
                if not String(g.name).trim():
                    return UI.toast("Give the goal a name.", {"bad": True})
                done(g)
                close()
            return [h("button", {"class": "btn", "onclick": close}, "Cancel"), h("button", {"class": "btn pri", "onclick": onclick_25}, "Create goal" if isNew else "Save")]
        UI.modal("New goal" if isNew else "Edit the goal", h("div", {"class": "form"}, h("label", {"class": "frow"}, h("span", {"text": "Goal"}), inp("name", "text", "Reach 100 customers")), h("label", {"class": "frow"}, h("span", {"text": "Type"}), kind), ex, lst, h("label", {"class": "frow"}, h("span", {"text": "Due date"}), inp("due", "date"))), {"footer": footer_4})
    def goalsView():
        el = h("div", {"class": "screen goals"})
        def draw():
            el.textContent = ""
            all = CU.goals().slice()
            def save():
                return CU.saveGoals(all)
            def onclick_26():
                def goal_dialog_fn_g(g):
                    all.push(g)
                    save()
                return goalDialog(None, goal_dialog_fn_g)
            el.append(head("Goals", "Set targets and watch the progress.", [h("button", {"class": "btn pri", "onclick": onclick_26}, ico("plus"), "New goal")]))
            if not all.length:
                el.append(bun("No goals yet.", "Try: finish the launch list, or reach 100 customers."))
                return
            def map_g(g, i):
                p = CU.goalProgress(g)
                days = Math.ceil((Date(g.due + "T12:00:00") - Date(FB.today() + "T12:00:00")) / 86400000) if g.due else None
                def onclick_27(e):
                    def onclick_28():
                        def goal_dialog_fn_ng(ng):
                            all[i] = ng
                            save()
                        return goalDialog(g, goal_dialog_fn_ng)
                    def onclick_29():
                        all.splice(i, 1)
                        save()
                    return UI.menu(e.currentTarget, [{"label": "Edit", "icon": "pencil", "onclick": onclick_28}, {"label": "Delete", "icon": "trash", "danger": True, "onclick": onclick_29}])
                def onclick_30():
                    g.current = (Number(g.current) or 0) - 1
                    all[i] = g
                    save()
                def onclick_31():
                    g.current = (Number(g.current) or 0) + 1
                    all[i] = g
                    save()
                async def onclick_32():
                    v = await UI.ask("Update the goal", "New value", String(g.current or 0), "Save")
                    if v != None and v != "" and not isNaN(Number(v)):
                        g.current = Number(v)
                        all[i] = g
                        save()
                return h("article", {"class": "card goal" + (" met" if p.pct >= 100 else "")}, h("div", {"class": "wh"}, ico("list-checks" if g.kind == "tasks" else "target"), h("b", {"text": g.name}), h("span", {"class": "grow"}), h("button", {"class": "ibtn", "aria-label": "Goal options", "onclick": onclick_27}, ico("ellipsis"))), h("div", {"class": "gpct"}, h("b", {"text": p.pct + "%"}), h("small", {"text": p.cur + " of " + p.target + " tasks" if g.kind == "tasks" else p.cur + " of " + p.target + (" " + g.unit if g.unit else "")})), h("div", {"class": "gbar"}, h("i", {"style": "width:" + p.pct + "%"})), h("div", {"class": "row gap"}, [h("button", {"class": "btn sm", "onclick": onclick_30}, "-1"), h("button", {"class": "btn sm", "onclick": onclick_31}, "+1"), h("button", {"class": "btn sm", "onclick": onclick_32}, "Set...")] if g.kind == "number" else h("a", {"class": "btn sm", "href": "#/p/" + g.list}, "Open the list"), h("span", {"class": "grow"}), h("small", {"class": "muted", "text": "Reached!" if p.pct >= 100 else (Math.abs(days) + " days late" if days < 0 else days + " days left")}) if days != None else None))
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
            def find_s(s):
                return s.id == spSel
            cur = sprints.find(find_s) or CU.activeSprint()
            if cur:
                spSel = cur.id
            async def onclick_33():
                n = await UI.ask("New sprint", "Name", "Sprint " + (sprints.length + 1), "Create")
                if n and n.trim():
                    last = sprints[sprints.length - 1]
                    sp = CU.addSprint({"name": n.trim(), "start": FB.iso(Date(Date(last.end + "T12:00:00").getTime() + 86400000)) if last else FB.today()})
                    spSel = sp.id
                    FB.changed("settings")
            el.append(head("Sprints", "Plan work in time boxes, track story points and watch the burndown.", [h("button", {"class": "btn pri", "onclick": onclick_33}, ico("plus"), "New sprint")]))
            if not sprints.length:
                el.append(bun("No sprints yet.", "Create one, then give tasks a Sprint and Points."))
                return
            def map_s_2(s):
                def onclick_34():
                    spSel = s.id
                    draw()
                return h("button", {"class": "vtab" + (" on" if s.id == cur.id else ""), "onclick": onclick_34}, s.name)
            el.append(h("div", {"class": "vtabs"}, sprints.slice().reverse().map(map_s_2)))
            tasks = CU.sprintTasks(cur.name)
            def reduce_s_4(s, t):
                return s + CU.points(t)
            pts = tasks.reduce(reduce_s_4, 0)
            def keep_t_7(t):
                return CU.isDone(t.db, t.r)
            def reduce_s_5(s, t):
                return s + CU.points(t)
            donePts = tasks.filter(keep_t_7).reduce(reduce_s_5, 0)
            t0 = FB.today()
            left = Math.max(0, Math.ceil((Date(cur.end + "T12:00:00") - Date(t0 + "T12:00:00")) / 86400000))
            def onclick_35():
                return addToSprint(cur)
            async def onclick_36():
                g = await UI.ask("Sprint goal", "Goal", cur.goal or "")
                if g != None:
                    l = sprints.slice()
                    def find_x_4(x):
                        return x.id == cur.id
                    l.find(find_x_4).goal = g
                    CU.saveSprints(l)
            def onclick_37():
                return finishSprint(cur)
            el.append(h("div", {"class": "sphead2 card"}, h("div", {}, h("h2", {"text": cur.name}), h("p", {"class": "muted", "text": cur.start + " to " + cur.end + (" · " + left + " days left" if t0 <= cur.end else " · finished") + (" · " + cur.goal if cur.goal else "")})), h("div", {"class": "spstats"}, h("div", {}, h("b", {"text": String(tasks.length)}), h("small", {"text": "tasks"})), h("div", {}, h("b", {"text": donePts + " / " + pts}), h("small", {"text": "points done"})), h("div", {}, h("b", {"text": Math.round(donePts / pts * 100) + "%" if pts else "0%"}), h("small", {"text": "complete"}))), h("div", {"class": "row gap"}, h("button", {"class": "btn sm", "onclick": onclick_35}, ico("plus"), "Add tasks"), h("button", {"class": "btn sm", "onclick": onclick_36}, ico("target"), "Goal"), h("button", {"class": "btn sm", "onclick": onclick_37}, ico("check"), "Finish sprint"))))
            el.append(burndown(cur, tasks, pts))
            sts = ["To do", "In progress", "Review", "Done"]
            names = []
            def each_db(db):
                sp = CU.statusProp(db)
                if sp:
                    def each_o(o):
                        def any_n(n):
                            return lc(n) == lc(o.name)
                        if not names.some(any_n):
                            names.push(o.name)
                    sp.options.forEach(each_o)
            CU.lists().forEach(each_db)
            if not names.length:
                names.push(*sts)
            def map_n(n):
                def keep_t_8(t):
                    return lc(CU.cell(t.db, "Status", t.r)) == lc(n)
                col = tasks.filter(keep_t_8)
                def reduce_s_6(s, t):
                    return s + CU.points(t)
                def map_t_4(t):
                    return taskLine(t)
                return h("div", {"class": "bcol"}, h("h4", {}, n, h("small", {"text": " " + col.length + " · " + col.reduce(reduce_s_6, 0) + " pts"})), col.map(map_t_4))
            el.append(h("div", {"class": "spboard"}, names.map(map_n)))
            def keep_s(s):
                return s.id != cur.id and s.end < t0
            prev = sprints.filter(keep_s).slice(-6)
            if prev.length:
                def map_s_3(s):
                    def keep_t_9(t):
                        return CU.isDone(t.db, t.r)
                    def reduce_a(a, t):
                        return a + CU.points(t)
                    return [s.name, CU.sprintTasks(s.name).filter(keep_t_9).reduce(reduce_a, 0)]
                vals = prev.map(map_s_3)
                def map_v(v):
                    return v[1]
                mx = Math.max(1, *vals.map(map_v))
                def map_9([n, v]):
                    return h("div", {"class": "wc", "title": v + " points"}, h("b", {"text": String(v)}), h("i", {"style": "height:" + Math.round(v / mx * 100) + "%"}), h("small", {"text": n.slice(0, 10)}))
                el.append(h("section", {"class": "card"}, h("h3", {"text": "Velocity"}), h("div", {"class": "wcols vel"}, vals.map(map_9))))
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
                def keep_t_10(t):
                    c = CU.cell(t.db, "Closed", t.r)
                    return c and c <= d
                def reduce_a_2(a, t):
                    return a + CU.points(t)
                return tasks.filter(keep_t_10).reduce(reduce_a_2, 0)
            def map_d_5(d, i):
                return [X(i), Y(total - closed(d))] if d <= t0 else None
            actual = days.map(map_d_5).filter(Boolean)
            if actual.length == 1:
                actual = [[X(0), Y(total)], actual[0]]
            def map_d_6(d, i):
                return [X(i), Y(total * (1 - i / n))]
            ideal = days.map(map_d_6)
            ns = "http://www.w3.org/2000/svg"
            svg = document.createElementNS(ns, "svg")
            svg.setAttribute("viewBox", "0 0 " + W + " " + H)
            svg.setAttribute("class", "burn")
            svg.setAttribute("role", "img")
            svg.setAttribute("aria-label", "Burndown chart")
            def line(pts, cls):
                p = document.createElementNS(ns, "polyline")
                def map_x_4(x):
                    return x.join(",")
                p.setAttribute("points", pts.map(map_x_4).join(" "))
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
            def keep_t_11(t):
                return not CU.isDone(t.db, t.r) and not CU.cell(t.db, "Sprint", t.r)
            l = CU.allTasks().filter(keep_t_11)
            picked = Set()
            def map_t_5(t):
                def onchange_7(e):
                    picked.add(t.r.id) if e.target.checked else picked.delete(t.r.id)
                return h("label", {"class": "mitem"}, h("input", {"type": "checkbox", "onchange": onchange_7}), h("span", {"text": FB.rowTitle(t.db, t.r)}), h("small", {"text": t.db.title}))
            body = h("div", {"class": "pickbox"}, l.slice(0, 80).map(map_t_5) if l.length else h("p", {"class": "muted", "text": "Every open task already has a sprint."}))
            def footer_5(close):
                def onclick_38():
                    def keep_t_12(t):
                        return picked.has(t.r.id)
                    def each_t_5(t):
                        return FB.updateRow(t.db.id, t.r.id, {"Sprint": sp.name}, True)
                    l.filter(keep_t_12).forEach(each_t_5)
                    FB.changed("db-rows")
                    close()
                    UI.toast("Added " + picked.size + " tasks.")
                return [h("button", {"class": "btn", "onclick": close}, "Cancel"), h("button", {"class": "btn pri", "onclick": onclick_38}, "Add")]
            UI.modal("Add tasks to " + sp.name, body, {"footer": footer_5})
        def finishSprint(sp):
            def keep_t_13(t):
                return not CU.isDone(t.db, t.r)
            const open = CU.sprintTasks(sp.name).filter(keep_t_13)
            sprints = CU.sprints()
            def find_index_s(s):
                return s.id == sp.id
            next = sprints[sprints.findIndex(find_index_s) + 1]
            def then_ok(ok):
                if not ok:
                    return
                def each_t_6(t):
                    return FB.updateRow(t.db.id, t.r.id, {"Sprint": next.name if next else ""}, True)
                open.forEach(each_t_6)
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
            def keep_e(e):
                return days.includes(FB.iso(Date(e.start)))
            log = CU.log().filter(keep_e)
            t = CU.timer()
            def onclick_39():
                CU.stop()
                FB.changed("settings")
            def onclick_40():
                def pick_task_fn_x(x):
                    CU.start(x.db.id, x.r.id)
                    FB.changed("settings")
                return UI.pickTask("Start the timer on...", pick_task_fn_x)
            def onclick_41():
                def pick_task_fn_x_2(x):
                    return manual(x)
                return UI.pickTask("Add time to...", pick_task_fn_x_2)
            el.append(head("Time", "Track the time you spend on tasks and see it by day.", [h("button", {"class": "btn pri", "onclick": onclick_39}, ico("pause"), "Stop timer") if t else h("button", {"class": "btn pri", "onclick": onclick_40}, ico("play"), "Start timer"), h("button", {"class": "btn", "onclick": onclick_41}, ico("plus"), "Add time"), h("button", {"class": "btn", "onclick": exportCsv}, ico("download"), "Export CSV")]))
            def onclick_42():
                wkOff -= 1
                draw()
            def onclick_43():
                wkOff += 1
                draw()
            def onclick_44():
                wkOff = 0
                draw()
            el.append(h("div", {"class": "row gap wknav"}, h("button", {"class": "btn sm", "onclick": onclick_42}, ico("arrow-left")), h("b", {"text": Date(days[0] + "T12:00:00").toLocaleDateString(undefined, {"month": "short", "day": "numeric"}) + " to " + Date(days[6] + "T12:00:00").toLocaleDateString(undefined, {"month": "short", "day": "numeric"})}), h("button", {"class": "btn sm", "onclick": onclick_43}, ico("arrow-right")), h("button", {"class": "btn sm", "onclick": onclick_44}, "This week") if wkOff else None))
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
                    def map_v_2(v):
                        return h("td", {"text": CU.hours(v) + "" if v else ""})
                    def reduce_a_3(a, b):
                        return a + b
                    return h("tr", {}, h("td", {"class": "tt", "text": r.title}), r.d.map(map_v_2), h("td", {"class": "sum", "text": CU.hours(r.d.reduce(reduce_a_3, 0)) + " h"}))
                trs = [*rows.values()].map(map_r)
                def map_d_7(d):
                    return h("th", {"text": Date(d + "T12:00:00").toLocaleDateString(undefined, {"weekday": "short", "day": "numeric"})})
                def map_v_3(v):
                    return h("td", {"text": CU.hours(v) + "" if v else ""})
                def reduce_a_4(a, b):
                    return a + b
                el.append(h("table", {"class": "ftable timetbl"}, h("thead", {}, h("tr", {}, h("th", {"text": "Task"}), days.map(map_d_7), h("th", {"text": "Total"}))), h("tbody", {}, trs), h("tfoot", {}, h("tr", {}, h("td", {"text": "Total"}), tot.map(map_v_3), h("td", {"class": "sum", "text": CU.hours(tot.reduce(reduce_a_4, 0)) + " h"})))))
                def map_e(e):
                    def onclick_45():
                        return CU.deleteEntry(e.id)
                    return h("div", {"class": "cuentry"}, h("b", {"text": e.title}), h("span", {"class": "muted sm", "text": Date(e.start).toLocaleString(undefined, {"weekday": "short", "hour": "2-digit", "minute": "2-digit"}) + (" · " + e.note if e.note else "")}), h("span", {"class": "grow"}), h("span", {"text": CU.fmt(e.ms)}), h("button", {"class": "ibtn", "aria-label": "Delete entry", "onclick": onclick_45}, ico("trash")))
                el.append(h("section", {"class": "card"}, h("h3", {"text": "Entries"}), log.slice(0, 60).map(map_e)))
        def manual(x):
            hrs = h("input", {"class": "inp", "type": "number", "step": "0.25", "min": "0", "value": "1", "aria-label": "Hours"})
            day = h("input", {"class": "inp", "type": "date", "value": FB.today(), "aria-label": "Day"})
            note = h("input", {"class": "inp", "placeholder": "Note (optional)", "aria-label": "Note"})
            def footer_6(close):
                def onclick_46():
                    if CU.addManual(x.db.id, x.r.id, hrs.value, day.value, note.value):
                        close()
                        FB.changed("settings")
                return [h("button", {"class": "btn", "onclick": close}, "Cancel"), h("button", {"class": "btn pri", "onclick": onclick_46}, "Add time")]
            UI.modal("Add time to " + FB.rowTitle(x.db, x.r), h("div", {"class": "form"}, h("label", {"class": "frow"}, h("span", {"text": "Hours"}), hrs), h("label", {"class": "frow"}, h("span", {"text": "Day"}), day), note), {"footer": footer_6})
        def exportCsv():
            def q(s):
                return "\"" + String("" if s == None else s).replace(regex(r'"', "g"), "\"\"") + "\""
            def map_e_2(e):
                return [q(e.title), Date(e.start).toISOString(), Date(e.end).toISOString(), CU.hours(e.ms), q(e.by), q(e.note)].join(",")
            lines = ["Task,Start,End,Hours,Person,Note"].concat(CU.log().map(map_e_2))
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
                def find_index_w(w):
                    return t >= w.getTime() - 43200000 and t < w.getTime() + 7 * 86400000 - 43200000
                return weeks.findIndex(find_index_w)
            people = Map()
            def add(who, wi, hrs, t):
                if wi < 0:
                    return
                if not people.has(who):
                    def map_10():
                        return {"h": 0, "t": []}
                    people.set(who, weeks.map(map_10))
                c = people.get(who)[wi]
                c.h += hrs
                c.t.push(t)
            def keep_t_14(t):
                return not CU.isDone(t.db, t.r)
            def each_t_7(t):
                est = Number(CU.cell(t.db, "Estimate", t.r)) or 0
                due = CU.cell(t.db, "Due", t.r)
                if not est or not due:
                    return
                who = CU.cell(t.db, "Assignee", t.r) or "Unassigned"
                st = CU.cell(t.db, "Start", t.r)
                if st and st < due:
                    days = []
                    js(r"""for (let d = new Date(st + 'T12:00:00'), e = new Date(due + 'T12:00:00'); d <= e && days.length < 90; d.setDate(d.getDate() + 1)) if (d.getDay() % 6) days.push(FB.iso(d));""")
                    def each_d(d):
                        return add(who, wkIdx(d), est / days.length, t)
                    days.forEach(each_d)
                else:
                    add(who, wkIdx(due), est, t)
            CU.allTasks().filter(keep_t_14).forEach(each_t_7)
            def onchange_8(e):
                return FB.setSetting("capacity", Number(e.target.value) or 40)
            el.append(head("Workload", "Estimated hours per person per week. A task counts on its due date, or is spread between its start and due dates.", [h("label", {"class": "row gap muted sm"}, "Hours per week", h("input", {"class": "inp sm", "type": "number", "min": "1", "value": String(cap), "style": "width:80px", "aria-label": "Hours per week", "onchange": onchange_8}))]))
            def onclick_47():
                wlOff -= 1
                draw()
            def onclick_48():
                wlOff += 1
                draw()
            def onclick_49():
                wlOff = 0
                draw()
            el.append(h("div", {"class": "row gap wknav"}, h("button", {"class": "btn sm", "onclick": onclick_47}, ico("arrow-left")), h("b", {"text": weeks[0].toLocaleDateString(undefined, {"month": "short", "day": "numeric"}) + " to " + Date(weeks[3].getTime() + 6 * 86400000).toLocaleDateString(undefined, {"month": "short", "day": "numeric"})}), h("button", {"class": "btn sm", "onclick": onclick_48}, ico("arrow-right")), h("button", {"class": "btn sm", "onclick": onclick_49}, "This week") if wlOff else None))
            if not people.size:
                el.append(bun("Nothing to plan yet.", "Give open tasks an Assignee, a Due date and an Estimate."))
                return
            def map_w_3(w):
                return h("div", {"class": "wlh", "text": w.toLocaleDateString(undefined, {"month": "short", "day": "numeric"})})
            def map_11([who, cells]):
                def map_c_2(c):
                    pct = Math.min(100, Math.round(c.h / cap * 100))
                    over = c.h > cap
                    def onclick_50(e):
                        if c.t.length:
                            def map_t_6(t):
                                def onclick_51():
                                    return open(t.db, t.r)
                                return {"label": FB.rowTitle(t.db, t.r), "icon": "list-checks", "onclick": onclick_51}
                            UI.menu(e.currentTarget, c.t.slice(0, 12).map(map_t_6))
                    return h("button", {"class": "wlc" + (" over" if over else ""), "title": c.t.length + " tasks", "onclick": onclick_50}, h("i", {"style": "width:" + pct + "%"}), h("span", {"text": Math.round(c.h * 10) / 10 + " h" if c.h else ""}))
                return [h("div", {"class": "wlp"}, av("" if who == "Unassigned" else who), who), cells.map(map_c_2)]
            el.append(h("div", {"class": "wlgrid", "style": "--cols:" + weeks.length}, h("div", {"class": "wlh"}), weeks.map(map_w_3), [*people.entries()].map(map_11)))
        draw()
        live(el, ROWK, draw)
        return el
    # ---------- routes ----------
    def everything_2():
        return everythingView(False)
    def mywork_2():
        return everythingView(True)
    UI.extraRoutes = {"spaces": spacesView, "everything": everything_2, "mywork": mywork_2, "dash": dashView, "goals": goalsView, "sprints": sprintsView, "time": timeView, "workload": workloadView}
    UI.extraTitles = {"spaces": "Spaces", "everything": "Everything", "mywork": "My work", "dash": "Dashboards", "goals": "Goals", "sprints": "Sprints", "time": "Time", "workload": "Workload"}
    # ---------- the time tracker pill in the sidebar ----------
    tick = None
    def track_pill():
        t = CU.timer()
        def onclick_52(e):
            if t:
                def onclick_53():
                    x = CU.stop()
                    FB.changed("settings")
                    if x:
                        UI.toast("Saved " + CU.fmt(x.ms) + " on " + x.title + ".")
                def onclick_54():
                    CU.setTimer(None)
                    FB.changed("settings")
                def onclick_55():
                    return UI.go("#/time")
                UI.menu(e.currentTarget, [{"label": "Stop and save", "icon": "pause", "onclick": onclick_53}, {"label": "Discard", "icon": "trash", "danger": True, "onclick": onclick_54}, {"label": "Open the timesheet", "icon": "clock", "onclick": onclick_55}])
            else:
                def pick_task_fn_x_3(x):
                    CU.start(x.db.id, x.r.id)
                    FB.changed("settings")
                UI.pickTask("Start the timer on...", pick_task_fn_x_3)
        b = h("button", {"class": "syncpill trackpill" + (" on" if t else ""), "title": "Stop the timer" if t else "Time tracker", "onclick": onclick_52}, ico("pause" if t else "play"), h("span", {"class": "tt", "text": CU.fmt(Date.now() - t.start) + " " + CU.titleOf(t.db, t.row) if t else "Track time"}))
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
    def peek_hide(db, p):
        return db.kind == "tasks" and (p.name == "Subtasks" or p.name == "Blocked by")
    UI.peekHide = peek_hide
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
            def onclick_56():
                if run:
                    CU.stop()
                else:
                    CU.start(db.id, row.id)
                FB.changed("settings")
                draw()
            box.append(h("div", {"class": "cutime"}, h("button", {"class": "btn sm" + (" pri" if run else ""), "onclick": onclick_56}, ico("pause" if run else "play"), "Stop timer" if run else "Start timer"), h("span", {"class": "muted sm", "text": trk + " h tracked" + (" of " + est + " h estimated" if est else "")}), h("div", {"class": "gbar sm"}, h("i", {"style": "width:" + Math.min(100, Math.round(trk / est * 100)) + "%"})) if est else None))
            sp = rel("Subtasks")
            def map_id_2(id):
                def find_x_5(x):
                    return x.id == id
                return db.rows.find(find_x_5)
            subs = (sp and row.cells[sp.id] or []).map(map_id_2).filter(Boolean)
            def onkeydown_2(e):
                if e.key == "Enter" and e.target.value.trim():
                    n = FB.addRows(db.id, [{"Name": e.target.value.trim(), "Assignee": CU.cell(db, "Assignee", row) or "", "Due": CU.cell(db, "Due", row) or ""}], True)[0]
                    def map_x_5(x):
                        return x.id
                    baseSet(sp, subs.map(map_x_5).concat(n.id))
                    FB.changed("db-rows", db.id)
                    draw()
            addSub = h("input", {"class": "inp sm", "placeholder": "Add a subtask and press Enter", "aria-label": "Add a subtask", "onkeydown": onkeydown_2})
            def keep_x_2(x):
                return CU.isDone(db, x)
            def map_x_6(x):
                def onclick_57():
                    toggleDone(db, x)
                    draw()
                def onclick_58():
                    def keep_y(y):
                        return y != x
                    def map_y(y):
                        return y.id
                    baseSet(sp, subs.filter(keep_y).map(map_y))
                    draw()
                return h("div", {"class": "cusub" + (" done" if CU.isDone(db, x) else "")}, h("button", {"class": "lcheck" + (" on" if CU.isDone(db, x) else ""), "aria-label": "Done", "onclick": onclick_57}, ico("check")), h("span", {"text": FB.rowTitle(db, x)}), h("button", {"class": "ibtn", "title": "Remove from subtasks", "aria-label": "Remove subtask", "onclick": onclick_58}, ico("x")))
            box.append(h("div", {"class": "cusec"}, h("h4", {}, "Subtasks", h("small", {"text": " " + subs.filter(keep_x_2).length + " / " + subs.length})), subs.map(map_x_6), addSub))
            bp = rel("Blocked by")
            def map_id_3(id):
                def find_x_6(x):
                    return x.id == id
                return db.rows.find(find_x_6)
            bl = (bp and row.cells[bp.id] or []).map(map_id_3).filter(Boolean)
            def keep_x_3(x):
                return x.id != row.id and not bl.includes(x)
            others = db.rows.filter(keep_x_3)
            def onchange_9(e):
                if e.target.value:
                    def map_x_7(x):
                        return x.id
                    baseSet(bp, bl.map(map_x_7).concat(e.target.value))
                    draw()
            def map_x_8(x):
                return h("option", {"value": x.id, "text": FB.rowTitle(db, x)})
            pick = h("select", {"class": "sel sm", "aria-label": "Add a dependency", "onchange": onchange_9}, [h("option", {"value": "", "text": "Waiting on... (pick a task)"})].concat(others.slice(0, 200).map(map_x_8)))
            def any_x(x):
                return not CU.isDone(db, x)
            def map_x_9(x):
                def onclick_59():
                    def keep_y_2(y):
                        return y != x
                    def map_y_2(y):
                        return y.id
                    baseSet(bp, bl.filter(keep_y_2).map(map_y_2))
                    draw()
                return h("div", {"class": "cusub" + (" done" if CU.isDone(db, x) else "")}, ico("check" if CU.isDone(db, x) else "lock"), h("span", {"text": "Waiting on " + FB.rowTitle(db, x)}), h("button", {"class": "ibtn", "aria-label": "Remove dependency", "onclick": onclick_59}, ico("x")))
            box.append(h("div", {"class": "cusec"}, h("h4", {}, "Dependencies", h("span", {"class": "chip c-red", "text": "Blocked"}) if bl.some(any_x) else None), bl.map(map_x_9), pick))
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
fn_root_ay6w(window if typeof(window) != "undefined" else globalThis)
