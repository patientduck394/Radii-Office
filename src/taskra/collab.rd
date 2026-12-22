# radix: js strict wrap
# Radii Collab adapter for Taskra! Every task is its own synced unit, so two people can add,
# tick and edit different tasks at once. Comments ride on the tasks, and teammates show as
# colored dots on the task they're on! (The sync engine is radii-collab.js!)
app = window.Taskra
RC = window.RadiiCollab
if not app or not RC:
    return
BACKUP_KEY = "taskra_collab_backup"
def clone(x):
    return x if x == undefined or x is null else JSON.parse(JSON.stringify(x))
picked = None
peersNow = []
def updateTask(id, f):
    def map_t(t):
        return f(Object.assign({}, t)) if t.id == id else t
    app.state.tasks = app.tasks().map(map_t)
def idFromRow(row):
    c = row.querySelector(".task-check")
    m = regex(r"'([^']+)'", "").exec(c.getAttribute("onchange") or "") if c else None
    return m[1] if m else None
style = document.documentElement.style
def each([k, v]):
    return style.setProperty(k, v)
Object.entries({"--rc-a": "#a5b4fc", "--rc-b": "#6366f1", "--rc-rim": "#c7d2fe", "--rc-glow": "rgba(99, 102, 241, 0.45)"}).forEach(each)
def paint():
    list = app.$("tasks-list")
    if not list:
        return
    def each_row(row):
        id = idFromRow(row)
        layer = row.querySelector(":scope > .rc-tabdots")
        if not layer:
            layer = document.createElement("div")
            layer.className = "rc-tabdots"
            layer.style.cssText = "display:flex;gap:4px;align-items:center;margin-right:6px"
            row.insertBefore(layer, row.querySelector(".task-actions"))
        t = app.findTask(id)
        n = (t and t.comments or []).length
        badge = row.querySelector(".rc-count")
        def keep_p(p):
            return p.cur and p.cur.t == id
        def map_p(p):
            return {"key": p.id, "tag": "i", "cls": "", "title": p.name, "html": "", "style": "background:" + p.color + ";width:12px;height:12px;border-radius:50%;display:inline-block;border:2px solid #fff;box-shadow:0 1px 4px rgba(0,0,0,.3)"}
        RC.keyed(layer, peersNow.filter(keep_p).map(map_p))
        row.classList.toggle("rc-picked", id == picked)
        if n > 0 and badge:
            badge.textContent = "💬 " + n
        elif n > 0:
            b = document.createElement("span")
            b.className = "rc-count"
            b.style.cssText = "font-size:11px;font-weight:800;color:#6366f1;margin-left:6px"
            b.textContent = "💬 " + n
            row.querySelector(".task-title").after(b)
        elif badge:
            badge.remove()
    list.querySelectorAll(".task-row").forEach(each_row)
def commit():
    app.changed()
    paint()
def label(t):
    return "“" + String("" if t.title == undefined or t.title is null else t.title).substring(0, 28) + "”"
def titleOf(id):
    t = app.findTask(id)
    return t and t.title or ""
def comment(me, text):
    return {"by": me.id, "name": me.name, "text": text, "at": Date.now()}
def snapshot_2():
    out = {}
    def each_t(t):
        out["t:" + t.id] = clone(t)
    app.tasks().forEach(each_t)
    return out
def apply_2():
    def map_k(k):
        return clone(RC.unit(k))
    next = Array.from(RC.unitKeys("t:")).map(map_k).filter(app.validTask)
    app.state.tasks = next
    # save quietly: this change came FROM the session, so no RC.changed() echo
    try:
        localStorage.setItem(app.STORAGE_KEY, JSON.stringify({"tasks": next}))
    except Exception as e:
        # fine
        pass
    app.render()
    paint()
    return []
def mergeable_2():
    return False
def begin_2(mode):
    if mode == "guest":
        app.state.tasks = []
        app.render()
    paint()
def backup_2():
    try:
        localStorage.setItem(BACKUP_KEY, JSON.stringify(app.tasks()))
        return True
    except Exception as e:
        return False
def has_backup():
    try:
        return not not localStorage.getItem(BACKUP_KEY)
    except Exception as e:
        return False
def restore_2():
    list = JSON.parse(localStorage.getItem(BACKUP_KEY) or "null")
    if Array.isArray(list):
        app.state.tasks = app.parseTasks(list)
        app.changed()
        try:
            localStorage.removeItem(BACKUP_KEY)
        except Exception as e:
            # fine
            pass
def cursor_2():
    return {"t": picked}
def where_2(cur):
    n = titleOf(cur.t) if cur and cur.t else ""
    return "On \"" + n.substring(0, 28) + "\"" if n else "Looking around"
def draw_cursors(peers):
    peersNow = Array.from(peers)
    paint()
def follow_2():
    return None
def list_2():
    out = []
    def each_t_2(t):
        def each_c(c):
            out.push({"id": t.id + "|" + c.id, "where": label(t), "items": c.items})
        return (t.comments or []).forEach(each_c)
    app.tasks().forEach(each_t_2)
    return out
def add_2(text, me):
    if not app.findTask(picked):
        RC.toast("Click a task first, then write your comment!")
        return False
    def update_task_fn_t(t):
        t.comments = (t.comments or []).concat([{"id": "c" + RC.uid(8), "items": [comment(me, text)]}])
        return t
    updateTask(picked, update_task_fn_t)
    commit()
    return True
def reply_2(id, text, me):
    tid, cid = id.split("|")
    def update_task_fn_t_2(t):
        def map_c(c):
            return Object.assign({}, c, {"items": (c.items or []).concat([comment(me, text)])}) if c.id == cid else c
        t.comments = (t.comments or []).map(map_c)
        return t
    updateTask(tid, update_task_fn_t_2)
    commit()
def resolve_2(id):
    tid, cid = id.split("|")
    def update_task_fn_t_3(t):
        def keep_c(c):
            return c.id != cid
        cs = (t.comments or []).filter(keep_c)
        if cs.length:
            t.comments = cs
        else:
            del t.comments
        return t
    updateTask(tid, update_task_fn_t_3)
    commit()
def jump_2(id):
    picked = id.split("|")[0]
    paint()
    def each_r(r):
        if idFromRow(r) != picked:
            return
        r.scrollIntoView({"block": "center", "behavior": "smooth"})
        r.classList.add("rc-flash")
        def later():
            return r.classList.remove("rc-flash")
        setTimeout(later, 1300)
    document.querySelectorAll("#tasks-list .task-row").forEach(each_r)
adapter = {"snapshot": snapshot_2, "apply": apply_2, "mergeable": mergeable_2, "begin": begin_2, "backup": backup_2, "hasBackup": has_backup, "restore": restore_2, "cursor": cursor_2, "where": where_2, "drawCursors": draw_cursors, "follow": follow_2, "comments": {"hint": "Comment on the task you clicked", "list": list_2, "add": add_2, "reply": reply_2, "resolve": resolve_2, "jump": jump_2}}
def on_click(e):
    row = e.target.closest and e.target.closest(".task-row")
    if not row:
        return
    picked = idFromRow(row)
    paint()
    RC.cursorMoved()
document.addEventListener("click", on_click)
RC.init({"app": "taskra", "appName": "Taskra", "docName": "task list", "adapter": adapter})
# every local change goes through persist(), every redraw through render()
def push_fn():
    return RC.changed()
app.persistHooks.push(push_fn)
app.renderHooks.push(paint)
tr = document.querySelector("#os-title .os-tr")
if tr:
    tr.insertBefore(RC.shareButton(), tr.firstChild)
pads = document.querySelector(".aero-sidebar .pad-selection-stack")
if pads:
    pads.appendChild(RC.shareButton({"cls": "rc-pad action-btn", "label": "Share & Chat"}))
