# radix: js wrap
# Radii Collab adapter for Taskra! Every task is its own synced unit, so two people can add,
# tick and edit different tasks at once. Comments ride on the tasks, and teammates show as
# colored dots on the task they're on! (The sync engine is radii-collab.js!)
js("'use strict'")
app = window.Taskra
RC = window.RadiiCollab
if (not app) or (not RC):
    return
BACKUP_KEY = "taskra_collab_backup"
clone = lambda x: x if ((x == undefined) or (x is null)) else JSON.parse(JSON.stringify(x))
picked = None
peersNow = []
def updateTask(id, f):
    app.state.tasks = app.tasks().map(lambda t: f(Object.assign({}, t)) if (t.id == id) else t)
def idFromRow(row):
    c = row.querySelector(".task-check")
    m = regex("'([^']+)'", "").exec(c.getAttribute("onchange") or "") if c else None
    return m[1] if m else None
style = document.documentElement.style
js(r"""Object.entries({ '--rc-a': '#a5b4fc', '--rc-b': '#6366f1', '--rc-rim': '#c7d2fe', '--rc-glow': 'rgba(99, 102, 241, 0.45)' })
        .forEach(([k, v]) => style.setProperty(k, v));""")
def paint():
    list = app.$("tasks-list")
    if not list:
        return
    @arrow
    def _cb1jsq_1(row):
        id = idFromRow(row)
        layer = row.querySelector(":scope > .rc-tabdots")
        if not layer:
            layer = document.createElement("div")
            layer.className = "rc-tabdots"
            layer.style.cssText = "display:flex;gap:4px;align-items:center;margin-right:6px"
            row.insertBefore(layer, row.querySelector(".task-actions"))
        t = app.findTask(id)
        n = ((t and t.comments) or []).length
        badge = row.querySelector(".rc-count")
        RC.keyed(layer, peersNow.filter(lambda p: p.cur and (p.cur.t == id)).map(lambda p: {"key": p.id, "tag": "i", "cls": "", "title": p.name, "html": "", "style": ("background:" + p.color) + ";width:12px;height:12px;border-radius:50%;display:inline-block;border:2px solid #fff;box-shadow:0 1px 4px rgba(0,0,0,.3)"}))
        row.classList.toggle("rc-picked", id == picked)
        if (n > 0) and badge:
            badge.textContent = "💬 " + n
        elif n > 0:
            const b = document.createElement("span")
            b.className = "rc-count"
            b.style.cssText = "font-size:11px;font-weight:800;color:#6366f1;margin-left:6px"
            b.textContent = "💬 " + n
            row.querySelector(".task-title").after(b)
        elif badge:
            badge.remove()
    list.querySelectorAll(".task-row").forEach(_cb1jsq_1)
def commit():
    app.changed()
    paint()
label = lambda t: ("“" + String("" if ((t.title == undefined) or (t.title is null)) else t.title).substring(0, 28)) + "”"
@arrow
def _cb1jsq_2(id):
    t = app.findTask(id)
    return (t and t.title) or ""
titleOf = _cb1jsq_2
comment = lambda me, text: {"by": me.id, "name": me.name, "text": text, "at": Date.now()}
@arrow
def _cb1jsq_3():
    out = {}
    @arrow
    def _cb1jsq_4(t):
        out["t:" + t.id] = clone(t)
    app.tasks().forEach(_cb1jsq_4)
    return out
@arrow
def _cb1jsq_5():
    next = Array.from(RC.unitKeys("t:")).map(lambda k: clone(RC.unit(k))).filter(app.validTask)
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
@arrow
def _cb1jsq_6(mode):
    if mode == "guest":
        app.state.tasks = []
        app.render()
    paint()
@arrow
def _cb1jsq_7():
    try:
        localStorage.setItem(BACKUP_KEY, JSON.stringify(app.tasks()))
        return True
    except Exception as e:
        return False
@arrow
def _cb1jsq_8():
    try:
        return not (not localStorage.getItem(BACKUP_KEY))
    except Exception as e:
        return False
@arrow
def _cb1jsq_9():
    list = JSON.parse(localStorage.getItem(BACKUP_KEY) or "null")
    if Array.isArray(list):
        app.state.tasks = app.parseTasks(list)
        app.changed()
        try:
            localStorage.removeItem(BACKUP_KEY)
        except Exception as e:
            # fine
            pass
@arrow
def _cb1jsq_10(cur):
    n = titleOf(cur.t) if (cur and cur.t) else ""
    return (("On \"" + n.substring(0, 28)) + "\"") if n else "Looking around"
@arrow
def _cb1jsq_11(peers):
    peersNow = Array.from(peers)
    paint()
@arrow
def _cb1jsq_12():
    out = []
    @arrow
    def _cb1jsq_14(t):
        @arrow
        def _cb1jsq_15(c):
            out.push({"id": (t.id + "|") + c.id, "where": label(t), "items": c.items})
        return (t.comments or []).forEach(_cb1jsq_15)
    app.tasks().forEach(_cb1jsq_14)
    return out
@arrow
def _cb1jsq_16(text, me):
    if not app.findTask(picked):
        RC.toast("Click a task first, then write your comment!")
        return False
    @arrow
    def _cb1jsq_17(t):
        t.comments = (t.comments or []).concat([{"id": "c" + RC.uid(8), "items": [comment(me, text)]}])
        return t
    updateTask(picked, _cb1jsq_17)
    commit()
    return True
@arrow
def _cb1jsq_18(id, text, me):
    tid, cid = id.split("|")
    @arrow
    def _cb1jsq_19(t):
        t.comments = (t.comments or []).map(lambda c: Object.assign({}, c, {"items": (c.items or []).concat([comment(me, text)])}) if (c.id == cid) else c)
        return t
    updateTask(tid, _cb1jsq_19)
    commit()
@arrow
def _cb1jsq_20(id):
    tid, cid = id.split("|")
    @arrow
    def _cb1jsq_21(t):
        cs = (t.comments or []).filter(lambda c: c.id != cid)
        if cs.length:
            t.comments = cs
        else:
            del t.comments
        return t
    updateTask(tid, _cb1jsq_21)
    commit()
@arrow
def _cb1jsq_22(id):
    picked = id.split("|")[0]
    paint()
    @arrow
    def _cb1jsq_23(r):
        if idFromRow(r) != picked:
            return
        r.scrollIntoView({"block": "center", "behavior": "smooth"})
        r.classList.add("rc-flash")
        setTimeout(lambda: r.classList.remove("rc-flash"), 1300)
    document.querySelectorAll("#tasks-list .task-row").forEach(_cb1jsq_23)
adapter = {"snapshot": _cb1jsq_3, "apply": _cb1jsq_5, "mergeable": lambda: False, "begin": _cb1jsq_6, "backup": _cb1jsq_7, "hasBackup": _cb1jsq_8, "restore": _cb1jsq_9, "cursor": lambda: {"t": picked}, "where": _cb1jsq_10, "drawCursors": _cb1jsq_11, "follow": lambda: None, "comments": {"hint": "Comment on the task you clicked", "list": _cb1jsq_12, "add": _cb1jsq_16, "reply": _cb1jsq_18, "resolve": _cb1jsq_20, "jump": _cb1jsq_22}}
@arrow
def _cb1jsq_24(e):
    row = e.target.closest and e.target.closest(".task-row")
    if not row:
        return
    picked = idFromRow(row)
    paint()
    RC.cursorMoved()
document.addEventListener("click", _cb1jsq_24)
RC.init({"app": "taskra", "appName": "Taskra", "docName": "task list", "adapter": adapter})
# every local change goes through persist(), every redraw through render()
app.persistHooks.push(lambda: RC.changed())
app.renderHooks.push(paint)
tr = document.querySelector("#os-title .os-tr")
if tr:
    tr.insertBefore(RC.shareButton(), tr.firstChild)
pads = document.querySelector(".aero-sidebar .pad-selection-stack")
if pads:
    pads.appendChild(RC.shareButton({"cls": "rc-pad action-btn", "label": "Share & Chat"}))
