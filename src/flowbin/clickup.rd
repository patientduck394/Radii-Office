# Flowbin work management (Unlicense / CC0): the data side of the ClickUp-style features.
# Spaces, folders and lists made of task databases; richer task fields (priority flags, start date, estimate, points, sprint, tags, subtasks,
# dependencies, tracked time, closed date); a time tracker; sprints and goals; dashboards. The screens live in clickup-ui.js.
def fn_root_jmhl(root):
    use strict
    FB = root.Flowbin
    CU = (FB.clickup := {})
    PRI = [["Urgent", "red"], ["High", "orange"], ["Normal", "blue"], ["Low", "gray"]]
    STATUSES = [["To do", "gray"], ["In progress", "blue"], ["Review", "purple"], ["Done", "green"]]
    CU.PRIORITIES = PRI
    FIELDS = [["Start", "date"], ["Estimate", "number"], ["Points", "number"], ["Sprint", "select"], ["Tags", "multi"], ["Tracked", "number"], ["Closed", "date"]]
    def lc(s):
        return String(s or "").toLowerCase()
    # ---------- task lists ----------
    CU.lists = lambda: Object.values(FB.pages()).filter(lambda p: p.type == "database" and p.kind == "tasks" and not p.trashed)
    def me_2():
        u = FB.cloud and FB.cloud.user
        return u.display or u.username if u else "You"
    CU.me = me_2
    CU.statusProp = lambda db: FB.propBy(db, "Status")
    def is_done(db, r):
        p = CU.statusProp(db)
        if not p:
            return False
        v = r.cells[p.id]
        return regex(r"^(done|complete|completed|closed)$", "i").test(String(v or ""))
    CU.isDone = is_done
    def cell_2(db, name, r):
        p = FB.propBy(db, name)
        return r.cells[p.id] if p else undefined
    CU.cell = cell_2
    # every task of every list, as { db, r }
    def all_tasks():
        out = []
        CU.lists().forEach(lambda db: db.rows.forEach(lambda r: out.push({"db": db, "r": r})))
        return out
    CU.allTasks = all_tasks
    # gives a task database the ClickUp fields (safe to call again)
    def upgrade_2(db):
        if not db or db.type != "database":
            return db
        changed = False
        def add(o):
            if not FB.propBy(db, o.name):
                try:
                    FB.addProp(db.id, o)
                    changed = True
                except Exception as e:
                    # exists
                    pass
        pri = FB.propBy(db, "Priority")
        if not pri:
            add({"name": "Priority", "type": "select", "options": PRI.map(lambda [name, color]: {"name": name, "color": color})})
        elif pri.type == "select":
            for name, color in PRI:
                if not pri.options.some(lambda o: lc(o.name) == lc(name)):
                    pri.options.push({"name": name, "color": color})
                    changed = True
        if not FB.propBy(db, "Assignee"):
            add({"name": "Assignee", "type": "select", "options": []})
        FIELDS.forEach(lambda [name, type]: add({"name": name, "type": type, "options": [] if type == "select" or type == "multi" else undefined}))
        add({"name": "Subtasks", "type": "relation", "db": db.id})
        add({"name": "Blocked by", "type": "relation", "db": db.id})
        if changed:
            FB.changed("db-edit", db.id)
        return db
    CU.upgrade = upgrade_2
    CU.upgradeAll = lambda: CU.lists().forEach(CU.upgrade)
    # a Closed date is stamped when a task reaches Done and cleared when it is reopened
    baseUpdate = FB.updateRow
    stamping = False
    @function
    def update_row(dbId, rowId, set, quiet):
        r = baseUpdate.apply(this, arguments)
        if not stamping and set and Object.keys(set).some(lambda k: lc(k) == "status"):
            try:
                db = FB.get(dbId)
                cp = FB.propBy(db, "Closed") if db and db.kind == "tasks" else None
                if cp:
                    done = CU.isDone(db, r)
                    has = not not r.cells[cp.id]
                    if done and not has:
                        stamping = True
                        baseUpdate(dbId, rowId, {"Closed": FB.today()}, True)
                    elif not done and has:
                        stamping = True
                        baseUpdate(dbId, rowId, {"Closed": ""}, True)
            except Exception as e:
                # the status change itself already worked
                pass
            finally:
                stamping = False
        return r
    FB.updateRow = update_row
    # ---------- spaces, folders and lists ----------
    def LIST_PROPS():
        return [{"name": "Name", "type": "title"}, {"name": "Status", "type": "status", "options": STATUSES.map(lambda [name, color]: {"name": name, "color": color})}, {"name": "Assignee", "type": "select", "options": []}, {"name": "Priority", "type": "select", "options": PRI.map(lambda [name, color]: {"name": name, "color": color})}, {"name": "Due", "type": "date"}]
    def create_list(name, parent, rows):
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
    CU.createList = create_list
    CU.SPACE_COLORS = ["green", "orange", "cyan", "purple", "pink", "yellow", "blue", "red"]
    CU.SPACE_HEX = {"green": "#6fd42f", "orange": "#ff8a1f", "cyan": "#22d3ee", "purple": "#a78bfa", "pink": "#f472b6", "yellow": "#facc15", "blue": "#60a5fa", "red": "#f87171"}
    def sample(names):
        return names.map(lambda n, i: {"Name": n, "Status": "In progress" if i == 0 else "To do", "Priority": ["High", "Normal", "Low"][i % 3], "Due": "+" + (i * 2 + 1) + "d"})
    CU.SPACE_TEMPLATES = {"Software team": {"icon": "rocket", "folders": [["Sprints", [["Sprint backlog", ["Plan the first sprint", "Set up the repository", "Write the release notes"]], ["Current sprint", []]]], ["Product", [["Roadmap", ["Define the next milestone"]], ["Bugs", []]]]], "lists": []}, "Marketing": {"icon": "target", "folders": [["Campaigns", [["Campaign tasks", ["Write the launch post", "Design the banner", "Schedule the newsletter"]], ["Content calendar", []]]]], "lists": [["Requests", ["Review the brand kit"]]]}, "Personal": {"icon": "home", "folders": [], "lists": [["Inbox", ["Plan the week", "Call the dentist"]], ["Today", []], ["Someday", []]]}, "Blank space": {"icon": "folder", "folders": [], "lists": [["List", ["My first task"]]]}}
    def create_space(name, color, tmpl):
        t = CU.SPACE_TEMPLATES[tmpl] or CU.SPACE_TEMPLATES["Blank space"]
        sp = FB.createPage({"title": name or "New space", "icon": t.icon, "parent": None, "body": ""})
        sp.space = {"color": color or "green"}
        made = []
        def mkList(title, parent, tasks):
            db = CU.createList(title, parent, sample(tasks or []))
            made.push(db)
            return db
        def each([fname, lists]):
            f = FB.createPage({"title": fname, "icon": "folder", "parent": sp.id, "body": ""})
            f.folder = True
            lists.forEach(lambda [ln, tasks]: mkList(ln, f.id, tasks))
        (t.folders or []).forEach(each)
        (t.lists or []).forEach(lambda [ln, tasks]: mkList(ln, sp.id, tasks))
        sp.body = "# " + sp.title + "\n\nThis space holds your folders and lists.\n\n" + made.map(lambda d: "- [[" + d.title + "]]").join("\n") + "\n"
        FB.changed("page-edit", sp.id)
        return {"space": sp, "lists": made}
    CU.createSpace = create_space
    CU.spaces = lambda: Object.values(FB.pages()).filter(lambda p: p.space and not p.trashed).sort(lambda a, b: (a.pos or 0) - (b.pos or 0))
    CU.listsIn = lambda id: FB.descendants(id).map(lambda x: FB.get(x)).filter(lambda p: p and p.type == "database" and p.kind == "tasks" and not p.trashed)
    # ---------- time tracking ----------
    def S():
        return FB.settings()
    def TK():
        return "flowbin_timer_" + (FB.storageKey() if FB.storageKey else "x")
    def timer_2():
        try:
            return JSON.parse(localStorage.getItem(TK()) or "null")
        except Exception as e:
            return None
    CU.timer = timer_2
    def set_timer(t):
        try:
            if t:
                localStorage.setItem(TK(), JSON.stringify(t))
            else:
                localStorage.removeItem(TK())
        except Exception as e:
            # no storage
            pass
    CU.setTimer = set_timer
    CU.log = lambda: (S().timeLog or []).slice().sort(lambda a, b: b.start - a.start)
    def pushLog(e):
        l = (S().timeLog or []).slice()
        l.push(e)
        FB.setSetting("timeLog", l.slice(-3000))
    def addTracked(dbId, rowId, ms):
        try:
            db = FB.get(dbId)
            if not db or not FB.propBy(db, "Tracked"):
                return
            r = db.rows.find(lambda x: x.id == rowId)
            if not r:
                return
            cur = Number(CU.cell(db, "Tracked", r)) or 0
            baseUpdate(dbId, rowId, {"Tracked": Math.round((cur + ms / 3600000) * 100) / 100}, True)
        except Exception as e:
            # the task was deleted
            pass
    def title_of(dbId, rowId):
        db = FB.get(dbId)
        r = db and db.rows and db.rows.find(lambda x: x.id == rowId)
        return FB.rowTitle(db, r) if r else "Deleted task"
    CU.titleOf = title_of
    def stop_2():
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
    CU.stop = stop_2
    def start_2(dbId, rowId):
        CU.stop()
        db = FB.get(dbId)
        if db:
            CU.upgrade(db)
        CU.setTimer({"db": dbId, "row": rowId, "start": Date.now()})
    CU.start = start_2
    def add_manual(dbId, rowId, hours, dayIso, note):
        ms = Math.round(Number(hours) * 3600000)
        if not ms or ms < 0:
            return None
        start = Date((dayIso or FB.today()) + "T09:00:00").getTime()
        e = {"id": FB.uid("t"), "db": dbId, "row": rowId, "title": CU.titleOf(dbId, rowId), "start": start, "end": start + ms, "ms": ms, "by": CU.me(), "note": note or ""}
        pushLog(e)
        addTracked(dbId, rowId, ms)
        FB.changed("db-rows", dbId)
        return e
    CU.addManual = add_manual
    def delete_entry(id):
        l = (S().timeLog or []).filter(lambda e: e.id != id)
        FB.setSetting("timeLog", l)
    CU.deleteEntry = delete_entry
    def fmt_2(ms):
        s = Math.floor(ms / 1000)
        hh = Math.floor(s / 3600)
        mm = Math.floor(s % 3600 / 60)
        ss = s % 60
        return (hh + ":" + String(mm).padStart(2, "0") if hh else mm) + ":" + String(ss).padStart(2, "0")
    CU.fmt = fmt_2
    CU.hours = lambda ms: Math.round(ms / 36000) / 100
    # ---------- sprints ----------
    CU.sprints = lambda: (S().sprints or []).slice().sort(lambda a, b: (a.start or "").localeCompare(b.start or ""))
    CU.saveSprints = lambda l: FB.setSetting("sprints", l)
    def add_sprint(o):
        l = CU.sprints()
        n = l.length + 1
        start = o and o.start or FB.today()
        d = Date(start + "T12:00:00")
        d.setDate(d.getDate() + 13)
        sp = {"id": FB.uid("sp"), "name": o and o.name or "Sprint " + n, "start": start, "end": o and o.end or FB.iso(d), "goal": o and o.goal or ""}
        l.push(sp)
        CU.saveSprints(l)
        def each_db(db):
            p = FB.propBy(db, "Sprint")
            if p and not p.options.some(lambda x: x.name == sp.name):
                p.options.push({"name": sp.name, "color": "blue"})
        CU.lists().forEach(each_db)
        return sp
    CU.addSprint = add_sprint
    def active_sprint():
        t = FB.today()
        l = CU.sprints()
        return l.find(lambda s: s.start <= t and t <= s.end) or l[l.length - 1] or None
    CU.activeSprint = active_sprint
    js(r"""CU.sprintTasks = (name) => CU.allTasks().filter(({ db, r }) => lc(CU.cell(db, 'Sprint', r)) === lc(name));""")
    js(r"""CU.points = ({ db, r }) => Number(CU.cell(db, 'Points', r)) || 0;""")
    # ---------- goals ----------
    CU.goals = lambda: S().goals or []
    CU.saveGoals = lambda l: FB.setSetting("goals", l)
    def goal_progress(g):
        if g.kind == "tasks":
            db = FB.get(g.list)
            if not db or not db.rows:
                return {"cur": 0, "target": 0, "pct": 0}
            total = db.rows.length
            done = db.rows.filter(lambda r: CU.isDone(db, r)).length
            return {"cur": done, "target": total, "pct": Math.round(done / total * 100) if total else 0}
        target = Number(g.target) or 0
        cur = Number(g.current) or 0
        return {"cur": cur, "target": target, "pct": Math.max(0, Math.min(100, Math.round(cur / target * 100))) if target else 0}
    CU.goalProgress = goal_progress
    # ---------- dashboards ----------
    def dashboards_2():
        s = S()
        if not s.dash or not s.dash.length:
            s.dash = [{"id": FB.uid("d"), "name": "Overview", "widgets": [{"id": FB.uid("w"), "type": "count", "title": "Open tasks", "filter": "open"}, {"id": FB.uid("w"), "type": "count", "title": "Overdue", "filter": "overdue"}, {"id": FB.uid("w"), "type": "count", "title": "Due this week", "filter": "week"}, {"id": FB.uid("w"), "type": "count", "title": "Done", "filter": "done"}, {"id": FB.uid("w"), "type": "bar", "title": "Tasks by status", "by": "Status", "wide": True}, {"id": FB.uid("w"), "type": "donut", "title": "By priority", "by": "Priority"}, {"id": FB.uid("w"), "type": "list", "title": "Overdue tasks", "filter": "overdue", "wide": True}, {"id": FB.uid("w"), "type": "bar", "title": "Open tasks per person", "by": "Assignee", "filter": "open"}, {"id": FB.uid("w"), "type": "time", "title": "Time tracked this week", "wide": True}]}]
        return s.dash
    CU.dashboards = dashboards_2
    CU.saveDash = lambda l: FB.setSetting("dash", l)
    # the first run: bring older task lists up to date
    def subscribe_fn_k(k):
        if k == "restore":
            try:
                CU.upgradeAll()
            except Exception as e:
                # later
                pass
    FB.subscribe(subscribe_fn_k)
    def later_2():
        try:
            CU.upgradeAll()
        except Exception as e:
            # later
            pass
    setTimeout(later_2, 0)
fn_root_jmhl(window if typeof(window) != "undefined" else globalThis)
