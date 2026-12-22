# radix: js wrap
# Taskra! Plain JavaScript, no build step!
# All the tasks live in one state object as plain data, and turn into JSON only at the edges
# (localStorage, .tk files and live collaboration)!
js("'use strict'")
STORAGE_KEY = "tasks-app-v1"
PRIORITIES = ["low", "med", "high"]
PRI_RANK = {"high": 0, "med": 1, "low": 2}
FILTERS = ["all", "active", "done", "overdue"]
state = {"tasks": [], "editing": None, "filter": "all", "search": ""}
# The ribbon and live collaboration hook in here instead of wrapping functions!
renderHooks = []
persistHooks = []
$ = lambda id: document.getElementById(id)
isObj = lambda x: ((x is not null) and ((typeof(x)) == "object")) and (not Array.isArray(x))
str = lambda x: "" if ((x == undefined) or (x is null)) else String(x)
blank = lambda s: not str(s).trim()
# ---------- Sounds ----------
def clickSound(frequency=600, duration=0.08):
    try:
        const C = window.AudioContext or window.webkitAudioContext
        js(r"""const ctx = window.tasksAudioCtx || (window.tasksAudioCtx = new C());""")
        declare ctx
        const osc = ctx.createOscillator()
        const gain = ctx.createGain()
        const now = ctx.currentTime
        if ctx.state == "suspended":
            ctx.resume()
        osc.type = "sine"
        osc.frequency.value = frequency
        gain.gain.setValueAtTime(0.04, now)
        gain.gain.exponentialRampToValueAtTime(0.001, now + duration)
        osc.connect(gain)
        gain.connect(ctx.destination)
        osc.start()
        osc.stop(now + duration)
    except Exception as e:
        # no sound, no problem
        pass
# ---------- Helpers ----------
pad2 = lambda n: String(n).padStart(2, "0")
def todayStr():
    t = new Date()
    return (((t.getFullYear() + "-") + pad2(t.getMonth() + 1)) + "-") + pad2(t.getDate())
validDate = lambda s: (((s == undefined) or (s is null)) or (s == "")) or regex("^\\d{4}-\\d{2}-\\d{2}$", "").test(String(s))
makeId = lambda: ("tk_" + Date.now().toString(36)) + Math.floor(Math.random() * 1e6).toString(36)
def validTask(t):
    return (((((isObj(t) and ((typeof(t.title)) == "string")) and ((typeof(t.id)) == "string")) and PRIORITIES.includes(t.priority)) and ((typeof(t.done)) == "boolean")) and validDate(t.due or "")) and ((typeof(t.notes or "")) == "string")
esc = lambda s: str(s).replace(regex("&", "g"), "&amp;").replace(regex("<", "g"), "&lt;").replace(regex(">", "g"), "&gt;").replace(regex("\"", "g"), "&quot;").replace(regex("'", "g"), "&#39;")
tasks = lambda: state.tasks
findTask = lambda id: tasks().find(lambda t: t.id == id) or None
cmp = lambda a, b: (-1) if (a < b) else (1 if (a > b) else 0)
overdue = lambda t: ((not t.done) and ((t.due or "") != "")) and (cmp(t.due, todayStr()) < 0)
def counts():
    ts = tasks()
    return {"total": ts.length, "done": ts.filter(lambda t: t.done).length, "overdue": ts.filter(overdue).length}
def visibleTasks():
    q = state.search.trim().toLowerCase()
    hit = lambda t: t.title.toLowerCase().includes(q) or (t.notes or "").toLowerCase().includes(q)
    keep = {"active": lambda t: not t.done, "done": lambda t: t.done, "overdue": overdue}[state.filter] or (lambda: True)
    key = lambda t: [1 if t.done else 0, "~~~~" if blank(t.due) else t.due, PRI_RANK[t.priority]]
    @arrow
    def _cbtsp2_1(a, b):
        ka = key(a)
        kb = key(b)
        return (cmp(ka[0], kb[0]) or cmp(ka[1], kb[1])) or cmp(ka[2], kb[2])
    return tasks().filter(lambda t: hit(t) and keep(t)).sort(_cbtsp2_1)
# ---------- Saving ----------
def persist():
    try:
        localStorage.setItem(STORAGE_KEY, JSON.stringify({"tasks": tasks()}))
    except Exception as e:
        # storage full or blocked
        pass
    persistHooks.forEach(lambda f: f())
parseTasks = lambda list: list.filter(validTask)
def restore():
    try:
        const raw = localStorage.getItem(STORAGE_KEY)
        if not raw:
            return
        const doc = JSON.parse(raw)
        if doc and Array.isArray(doc.tasks):
            state.tasks = parseTasks(doc.tasks)
    except Exception as e:
        # a broken save just means a fresh list
        pass
# ---------- Drawing ----------
def taskRow(t):
    return ((((((((((((((((((((((((("<div class=\"task-row pri-" + t.priority) + (" done" if t.done else "")) + "\">") + "<input type=\"checkbox\" class=\"task-check\" ") + ("checked" if t.done else "")) + " onchange=\"toggleTask('") + t.id) + "')\" title=\"Toggle done!\">") + "<div><div class=\"task-title\">") + esc(t.title)) + "</div>") + "<div class=\"task-meta\">") + t.priority) + " priority") + (" · no due date" if blank(t.due) else (" · due " + esc(t.due)))) + (" · <span class=\"late\">OVERDUE!</span>" if overdue(t) else "")) + ((" · " + esc(t.notes.substring(0, 60))) if (not blank(t.notes)) else "")) + "</div></div>") + "<div class=\"task-actions\">") + "<button onclick=\"editTask('") + t.id) + "')\" title=\"Edit!\">✏️</button>") + "<button onclick=\"askDeleteTask('") + t.id) + "')\" title=\"Delete!\">🗑️</button>") + "</div></div>"
def render():
    c = counts()
    list = visibleTasks()
    $("task-count").innerText = ((((c.total + " Tasks · ") + c.done) + " done · ") + c.overdue) + " overdue"
    $("tasks-list").innerHTML = list.map(taskRow).join("") if list.length else "<div class=\"empty-note\">Nothing here! Press Add Task to get going!</div>"
    renderHooks.forEach(lambda f: f())
def changed():
    persist()
    render()
# ---------- Editing ----------
def addTask(fields):
    title = str(fields.title).trim()
    due = fields.due or ""
    if (title == "") or (not validDate(due)):
        return None
    rec = {"id": makeId(), "title": title.substring(0, 200), "due": due, "priority": fields.priority if PRIORITIES.includes(fields.priority) else "med", "notes": str(fields.notes).substring(0, 2000), "done": False, "createdAt": new Date().toISOString()}
    state.tasks = tasks().concat([rec])
    changed()
    return rec
def updateTask(id, fields):
    rec = findTask(id)
    if not rec:
        return None
    has = lambda v: (v != undefined) and (v is not null)
    title = String(fields.title).trim() if has(fields.title) else None
    next = Object.assign({}, rec)
    if title:
        next.title = title.substring(0, 200)
    if has(fields.due):
        next.due = fields.due
    if has(fields.priority):
        next.priority = fields.priority
    if has(fields.notes):
        next.notes = String(fields.notes).substring(0, 2000)
    if ((title == "") or (not validDate(next.due))) or (not PRIORITIES.includes(next.priority)):
        return None
    state.tasks = tasks().map(lambda t: next if (t.id == id) else t)
    changed()
    return True
def toggleTask(id):
    rec = findTask(id)
    if not rec:
        return None
    clickSound(500 if rec.done else 750, 0.08)
    state.tasks = tasks().map(lambda t: Object.assign({}, t, {"done": not t.done}) if (t.id == id) else t)
    changed()
    return True
def deleteTask(id):
    state.tasks = tasks().filter(lambda t: t.id != id)
    changed()
def clearCompleted():
    state.tasks = tasks().filter(lambda t: not t.done)
    changed()
def setFilter(mode):
    clickSound(550, 0.06)
    state.filter = mode if FILTERS.includes(mode) else "all"
    render()
def setSearch(q):
    state.search = str(q)
    render()
# ---------- The task window ----------
def openTaskModal(task):
    task = task if (isObj(task) and (not (task instanceof Event))) else None
    state.editing = task.id if task else None
    $("task-modal-title-text").innerText = "Edit Task" if task else "Add Task"
    $("task-title").value = (task and task.title) or ""
    $("task-due").value = (task and task.due) or ""
    $("task-priority").value = (task and task.priority) or "med"
    $("task-notes").value = (task and task.notes) or ""
    $("task-modal").style.display = "flex"
def closeTaskModal():
    $("task-modal").style.display = "none"
def saveTask():
    patch = {"title": $("task-title").value, "due": $("task-due").value, "priority": $("task-priority").value, "notes": $("task-notes").value}
    if blank(patch.title) or (not validDate(patch.due)):
        alert("Give the task a title and a valid due date!")
        return
    clickSound(700, 0.08)
    if state.editing:
        updateTask(state.editing, patch)
    else:
        addTask(patch)
    closeTaskModal()
    render()
def editTask(id):
    rec = findTask(id)
    if rec:
        openTaskModal(rec)
def askDeleteTask(id):
    clickSound(400, 0.08)
    deleteTask(id)
def askClearCompleted():
    clickSound(350, 0.12)
    if confirm("Delete all completed tasks?"):
        clearCompleted()
# ---------- .tk files ----------
tasksFile = lambda: {"app": "Taskra", "version": "1.0", "exportedAt": new Date().toISOString(), "tasks": tasks()}
def applyTasksFile(doc):
    if (isObj(doc) and [undefined, None, "Taskra", "Tasks"].includes(doc.app)) and Array.isArray(doc.tasks):
        state.tasks = parseTasks(doc.tasks)
        changed()
        return True
    return False
def download(blob, filename):
    a = document.createElement("a")
    a.href = URL.createObjectURL(blob)
    a.download = filename
    a.click()
def exportTasks():
    clickSound(750, 0.12)
    download(new Blob([JSON.stringify(tasksFile(), None, 2)], {"type": "application/json"}), "tasks.tk")
def importTasks(evt):
    clickSound(850, 0.15)
    file = evt.target.files[0]
    if not file:
        return
    reader = new FileReader()
    @arrow
    def _cbtsp2_2(e):
        try:
            if applyTasksFile(JSON.parse(e.target.result)):
                alert("Tasks file (.tk) loaded successfully!")
            else:
                alert("Invalid .tk file format.")
        except Exception as err:
            alert("Invalid .tk file format.")
    reader.onload = _cbtsp2_2
    reader.readAsText(file)
# The file "Keep a file on this computer" writes and reads: a .tk task list, the same as Export
@arrow
def _cbtsp2_3(text):
    if not applyTasksFile(JSON.parse(text)):
        raise new Error("Invalid .tk file")
window.radiiFileFormat = {"ext": ".tk", "mime": "application/json", "make": lambda: JSON.stringify(tasksFile(), None, 2), "load": _cbtsp2_3}
# The ribbon (office.js) and live collaboration (collab.js) build on this!
window.Taskra = {"state": state, "renderHooks": renderHooks, "persistHooks": persistHooks, "STORAGE_KEY": STORAGE_KEY, "$": $, "tasks": tasks, "findTask": findTask, "counts": counts, "validTask": validTask, "parseTasks": parseTasks, "persist": persist, "render": render, "changed": changed, "clearCompleted": clearCompleted, "setFilter": setFilter, "openTaskModal": openTaskModal, "editTask": editTask, "exportTasks": exportTasks}
# ---------- The page's onclick handlers call these by name! ----------
Object.assign(window, {"setFilter": setFilter, "setSearch": setSearch, "openTaskModal": openTaskModal, "closeTaskModal": closeTaskModal, "saveTask": saveTask, "editTask": editTask, "askDeleteTask": askDeleteTask, "askClearCompleted": askClearCompleted, "toggleTask": toggleTask, "exportTasks": exportTasks, "importTasks": importTasks})
restore()
if $("tasks-list"):
    render()
