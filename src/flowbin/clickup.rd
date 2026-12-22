# radix: js
# Flowbin work management (Unlicense / CC0): the data side of the ClickUp-style features.
# Spaces, folders and lists made of task databases; richer task fields (priority flags, start date, estimate, points, sprint, tags, subtasks,
# dependencies, tracked time, closed date); a time tracker; sprints and goals; dashboards. The screens live in clickup-ui.js.
def _cbzyb9_1(root):
    js("'use strict'")
    FB = root.Flowbin
    js(r"""const CU = FB.clickup = {};""")
    declare CU
    PRI = [["Urgent", "red"], ["High", "orange"], ["Normal", "blue"], ["Low", "gray"]]
    STATUSES = [["To do", "gray"], ["In progress", "blue"], ["Review", "purple"], ["Done", "green"]]
    CU.PRIORITIES = PRI
    FIELDS = [["Start", "date"], ["Estimate", "number"], ["Points", "number"], ["Sprint", "select"], ["Tags", "multi"], ["Tracked", "number"], ["Closed", "date"]]
    lc = lambda s: String(s or "").toLowerCase()
    # ---------- task lists ----------
    CU.lists = lambda: Object.values(FB.pages()).filter(lambda p: ((p.type == "database") and (p.kind == "tasks")) and (not p.trashed))
    @arrow
    def _cbzyb9_2():
        u = FB.cloud and FB.cloud.user
        return (u.display or u.username) if u else "You"
    CU.me = _cbzyb9_2
    CU.statusProp = lambda db: FB.propBy(db, "Status")
    @arrow
    def _cbzyb9_3(db, r):
        p = CU.statusProp(db)
        if not p:
            return False
        v = r.cells[p.id]
        return regex("^(done|complete|completed|closed)$", "i").test(String(v or ""))
    CU.isDone = _cbzyb9_3
    @arrow
    def _cbzyb9_4(db, name, r):
        p = FB.propBy(db, name)
        return r.cells[p.id] if p else undefined
    CU.cell = _cbzyb9_4
    # every task of every list, as { db, r }
    @arrow
    def _cbzyb9_5():
        out = []
        CU.lists().forEach(lambda db: db.rows.forEach(lambda r: out.push({"db": db, "r": r})))
        return out
    CU.allTasks = _cbzyb9_5
    # gives a task database the ClickUp fields (safe to call again)
    @arrow
    def _cbzyb9_6(db):
        if (not db) or (db.type != "database"):
            return db
        changed = False
        @arrow
        def _cbzyb9_7(o):
            if not FB.propBy(db, o.name):
                try:
                    FB.addProp(db.id, o)
                    changed = True
                except Exception as e:
                    # exists
                    pass
        add = _cbzyb9_7
        pri = FB.propBy(db, "Priority")
        if not pri:
            js(r"""add({ name: 'Priority', type: 'select', options: PRI.map(([name, color]) => ({ name, color })) });""")
        elif pri.type == "select":
            for name, color in PRI:
                if not pri.options.some(lambda o: lc(o.name) == lc(name)):
                    pri.options.push({"name": name, "color": color})
                    changed = True
        if not FB.propBy(db, "Assignee"):
            add({"name": "Assignee", "type": "select", "options": []})
        js(r"""FIELDS.forEach(([name, type]) => add({ name, type, options: type === 'select' || type === 'multi' ? [] : undefined }));""")
        add({"name": "Subtasks", "type": "relation", "db": db.id})
        add({"name": "Blocked by", "type": "relation", "db": db.id})
        if changed:
            FB.changed("db-edit", db.id)
        return db
    CU.upgrade = _cbzyb9_6
    CU.upgradeAll = lambda: CU.lists().forEach(CU.upgrade)
    # a Closed date is stamped when a task reaches Done and cleared when it is reopened
    baseUpdate = FB.updateRow
    stamping = False
    def _cbzyb9_8(dbId, rowId, set, quiet):
        r = baseUpdate.apply(this, arguments)
        if ((not stamping) and set) and Object.keys(set).some(lambda k: lc(k) == "status"):
            try:
                const db = FB.get(dbId)
                const cp = FB.propBy(db, "Closed") if (db and (db.kind == "tasks")) else None
                if cp:
                    const done = CU.isDone(db, r)
                    const has = not (not r.cells[cp.id])
                    if done and (not has):
                        stamping = True
                        baseUpdate(dbId, rowId, {"Closed": FB.today()}, True)
                    elif (not done) and has:
                        stamping = True
                        baseUpdate(dbId, rowId, {"Closed": ""}, True)
            except Exception as e:
                # the status change itself already worked
                pass
            finally:
                stamping = False
        return r
    FB.updateRow = _cbzyb9_8
    # ---------- spaces, folders and lists ----------
    js(r"""const LIST_PROPS = () => [{ name: 'Name', type: 'title' }, { name: 'Status', type: 'status', options: STATUSES.map(([name, color]) => ({ name, color })) }, { name: 'Assignee', type: 'select', options: [] }, { name: 'Priority', type: 'select', options: PRI.map(([name, color]) => ({ name, color })) }, { name: 'Due', type: 'date' }];""")
    declare LIST_PROPS
    @arrow
    def _cbzyb9_9(name, parent, rows):
        db = FB.createDatabase({"title": name, "icon": "list-checks", "kind": "tasks", "parent": parent or None, "properties": LIST_PROPS()})
        CU.upgrade(db)
        st = FB.propBy(db, "Status")
        bd = db.views.find(lambda v: v.type == "board")
        if bd and st:
            bd.group = st.id
        if rows and rows.length:
            FB.addRows(db.id, rows, True)
        due = FB.propBy(db, "Due")
        if due:
            db.views[0].sorts = [{"prop": "Due", "dir": "asc"}]
        FB.changed("db-edit", db.id)
        return db
    CU.createList = _cbzyb9_9
    CU.SPACE_COLORS = ["green", "orange", "cyan", "purple", "pink", "yellow", "blue", "red"]
    CU.SPACE_HEX = {"green": "#6fd42f", "orange": "#ff8a1f", "cyan": "#22d3ee", "purple": "#a78bfa", "pink": "#f472b6", "yellow": "#facc15", "blue": "#60a5fa", "red": "#f87171"}
    sample = lambda names: names.map(lambda n, i: {"Name": n, "Status": "In progress" if (i == 0) else "To do", "Priority": ["High", "Normal", "Low"][i % 3], "Due": ("+" + ((i * 2) + 1)) + "d"})
    CU.SPACE_TEMPLATES = {"Software team": {"icon": "rocket", "folders": [["Sprints", [["Sprint backlog", ["Plan the first sprint", "Set up the repository", "Write the release notes"]], ["Current sprint", []]]], ["Product", [["Roadmap", ["Define the next milestone"]], ["Bugs", []]]]], "lists": []}, "Marketing": {"icon": "target", "folders": [["Campaigns", [["Campaign tasks", ["Write the launch post", "Design the banner", "Schedule the newsletter"]], ["Content calendar", []]]]], "lists": [["Requests", ["Review the brand kit"]]]}, "Personal": {"icon": "home", "folders": [], "lists": [["Inbox", ["Plan the week", "Call the dentist"]], ["Today", []], ["Someday", []]]}, "Blank space": {"icon": "folder", "folders": [], "lists": [["List", ["My first task"]]]}}
    @arrow
    def _cbzyb9_10(name, color, tmpl):
        t = CU.SPACE_TEMPLATES[tmpl] or CU.SPACE_TEMPLATES["Blank space"]
        sp = FB.createPage({"title": name or "New space", "icon": t.icon, "parent": None, "body": ""})
        sp.space = {"color": color or "green"}
        made = []
        @arrow
        def _cbzyb9_11(title, parent, tasks):
            db = CU.createList(title, parent, sample(tasks or []))
            made.push(db)
            return db
        mkList = _cbzyb9_11
        js(r"""(t.folders || []).forEach(([fname, lists]) => { const f = FB.createPage({ title: fname, icon: 'folder', parent: sp.id, body: '' }); f.folder = true; lists.forEach(([ln, tasks]) => mkList(ln, f.id, tasks)); });""")
        js(r"""(t.lists || []).forEach(([ln, tasks]) => mkList(ln, sp.id, tasks));""")
        sp.body = ((("# " + sp.title) + "\n\nThis space holds your folders and lists.\n\n") + made.map(lambda d: ("- [[" + d.title) + "]]").join("\n")) + "\n"
        FB.changed("page-edit", sp.id)
        return {"space": sp, "lists": made}
    CU.createSpace = _cbzyb9_10
    CU.spaces = lambda: Object.values(FB.pages()).filter(lambda p: p.space and (not p.trashed)).sort(lambda a, b: (a.pos or 0) - (b.pos or 0))
    CU.listsIn = lambda id: FB.descendants(id).map(lambda x: FB.get(x)).filter(lambda p: ((p and (p.type == "database")) and (p.kind == "tasks")) and (not p.trashed))
    # ---------- time tracking ----------
    S = lambda: FB.settings()
    TK = lambda: "flowbin_timer_" + (FB.storageKey() if FB.storageKey else "x")
    @arrow
    def _cbzyb9_12():
        try:
            return JSON.parse(localStorage.getItem(TK()) or "null")
        except Exception as e:
            return None
    CU.timer = _cbzyb9_12
    @arrow
    def _cbzyb9_13(t):
        try:
            if t:
                localStorage.setItem(TK(), JSON.stringify(t))
            else:
                localStorage.removeItem(TK())
        except Exception as e:
            # no storage
            pass
    CU.setTimer = _cbzyb9_13
    CU.log = lambda: (S().timeLog or []).slice().sort(lambda a, b: b.start - a.start)
    @arrow
    def _cbzyb9_14(e):
        l = (S().timeLog or []).slice()
        l.push(e)
        FB.setSetting("timeLog", l.slice(-3000))
    pushLog = _cbzyb9_14
    @arrow
    def _cbzyb9_15(dbId, rowId, ms):
        try:
            const db = FB.get(dbId)
            if (not db) or (not FB.propBy(db, "Tracked")):
                return
            const r = db.rows.find(lambda x: x.id == rowId)
            if not r:
                return
            const cur = Number(CU.cell(db, "Tracked", r)) or 0
            baseUpdate(dbId, rowId, {"Tracked": Math.round((cur + (ms / 3600000)) * 100) / 100}, True)
        except Exception as e:
            # the task was deleted
            pass
    addTracked = _cbzyb9_15
    @arrow
    def _cbzyb9_16(dbId, rowId):
        db = FB.get(dbId)
        r = (db and db.rows) and db.rows.find(lambda x: x.id == rowId)
        return FB.rowTitle(db, r) if r else "Deleted task"
    CU.titleOf = _cbzyb9_16
    @arrow
    def _cbzyb9_17():
        t = CU.timer()
        if not t:
            return None
        end = Date.now()
        ms = end - t.start
        CU.setTimer(None)
        if ms < 1000:
            return None
        e = {"id": FB.uid("t"), "db": t.db, "row": t.row, "title": CU.titleOf(t.db, t.row), "start": t.start, "end": end, "ms": ms, "by": CU.me()}
        pushLog(e)
        addTracked(t.db, t.row, ms)
        FB.changed("db-rows", t.db)
        return e
    CU.stop = _cbzyb9_17
    @arrow
    def _cbzyb9_18(dbId, rowId):
        CU.stop()
        db = FB.get(dbId)
        if db:
            CU.upgrade(db)
        CU.setTimer({"db": dbId, "row": rowId, "start": Date.now()})
    CU.start = _cbzyb9_18
    @arrow
    def _cbzyb9_19(dbId, rowId, hours, dayIso, note):
        ms = Math.round(Number(hours) * 3600000)
        if (not ms) or (ms < 0):
            return None
        start = new Date((dayIso or FB.today()) + "T09:00:00").getTime()
        e = {"id": FB.uid("t"), "db": dbId, "row": rowId, "title": CU.titleOf(dbId, rowId), "start": start, "end": start + ms, "ms": ms, "by": CU.me(), "note": note or ""}
        pushLog(e)
        addTracked(dbId, rowId, ms)
        FB.changed("db-rows", dbId)
        return e
    CU.addManual = _cbzyb9_19
    @arrow
    def _cbzyb9_20(id):
        l = (S().timeLog or []).filter(lambda e: e.id != id)
        FB.setSetting("timeLog", l)
    CU.deleteEntry = _cbzyb9_20
    @arrow
    def _cbzyb9_21(ms):
        s = Math.floor(ms / 1000)
        hh = Math.floor(s / 3600)
        mm = Math.floor((s % 3600) / 60)
        ss = s % 60
        return ((((hh + ":") + String(mm).padStart(2, "0")) if hh else mm) + ":") + String(ss).padStart(2, "0")
    CU.fmt = _cbzyb9_21
    CU.hours = lambda ms: Math.round(ms / 36000) / 100
    # ---------- sprints ----------
    CU.sprints = lambda: (S().sprints or []).slice().sort(lambda a, b: (a.start or "").localeCompare(b.start or ""))
    CU.saveSprints = lambda l: FB.setSetting("sprints", l)
    @arrow
    def _cbzyb9_22(o):
        l = CU.sprints()
        n = l.length + 1
        start = (o and o.start) or FB.today()
        d = new Date(start + "T12:00:00")
        d.setDate(d.getDate() + 13)
        sp = {"id": FB.uid("sp"), "name": (o and o.name) or ("Sprint " + n), "start": start, "end": (o and o.end) or FB.iso(d), "goal": (o and o.goal) or ""}
        l.push(sp)
        CU.saveSprints(l)
        @arrow
        def _cbzyb9_23(db):
            p = FB.propBy(db, "Sprint")
            if p and (not p.options.some(lambda x: x.name == sp.name)):
                p.options.push({"name": sp.name, "color": "blue"})
        CU.lists().forEach(_cbzyb9_23)
        return sp
    CU.addSprint = _cbzyb9_22
    @arrow
    def _cbzyb9_24():
        t = FB.today()
        l = CU.sprints()
        return (l.find(lambda s: (s.start <= t) and (t <= s.end)) or l[l.length - 1]) or None
    CU.activeSprint = _cbzyb9_24
    js(r"""CU.sprintTasks = (name) => CU.allTasks().filter(({ db, r }) => lc(CU.cell(db, 'Sprint', r)) === lc(name));""")
    js(r"""CU.points = ({ db, r }) => Number(CU.cell(db, 'Points', r)) || 0;""")
    # ---------- goals ----------
    CU.goals = lambda: S().goals or []
    CU.saveGoals = lambda l: FB.setSetting("goals", l)
    @arrow
    def _cbzyb9_25(g):
        if g.kind == "tasks":
            const db = FB.get(g.list)
            if (not db) or (not db.rows):
                return {"cur": 0, "target": 0, "pct": 0}
            const total = db.rows.length
            const done = db.rows.filter(lambda r: CU.isDone(db, r)).length
            return {"cur": done, "target": total, "pct": Math.round((done / total) * 100) if total else 0}
        target = Number(g.target) or 0
        cur = Number(g.current) or 0
        return {"cur": cur, "target": target, "pct": Math.max(0, Math.min(100, Math.round((cur / target) * 100))) if target else 0}
    CU.goalProgress = _cbzyb9_25
    # ---------- dashboards ----------
    @arrow
    def _cbzyb9_26():
        s = S()
        if (not s.dash) or (not s.dash.length):
            s.dash = [{"id": FB.uid("d"), "name": "Overview", "widgets": [{"id": FB.uid("w"), "type": "count", "title": "Open tasks", "filter": "open"}, {"id": FB.uid("w"), "type": "count", "title": "Overdue", "filter": "overdue"}, {"id": FB.uid("w"), "type": "count", "title": "Due this week", "filter": "week"}, {"id": FB.uid("w"), "type": "count", "title": "Done", "filter": "done"}, {"id": FB.uid("w"), "type": "bar", "title": "Tasks by status", "by": "Status", "wide": True}, {"id": FB.uid("w"), "type": "donut", "title": "By priority", "by": "Priority"}, {"id": FB.uid("w"), "type": "list", "title": "Overdue tasks", "filter": "overdue", "wide": True}, {"id": FB.uid("w"), "type": "bar", "title": "Open tasks per person", "by": "Assignee", "filter": "open"}, {"id": FB.uid("w"), "type": "time", "title": "Time tracked this week", "wide": True}]}]
        return s.dash
    CU.dashboards = _cbzyb9_26
    CU.saveDash = lambda l: FB.setSetting("dash", l)
    # the first run: bring older task lists up to date
    @arrow
    def _cbzyb9_27(k):
        if k == "restore":
            try:
                CU.upgradeAll()
            except Exception as e:
                # later
                pass
    FB.subscribe(_cbzyb9_27)
    @arrow
    def _cbzyb9_28():
        try:
            CU.upgradeAll()
        except Exception as e:
            # later
            pass
    setTimeout(_cbzyb9_28, 0)
_cbzyb9_1(window if ((typeof(window)) != "undefined") else globalThis)
