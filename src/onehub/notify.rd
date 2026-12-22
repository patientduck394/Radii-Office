# radix: js strict wrap
# Onehub notifications: one list for everything. Sources: Phosphor (unread messages), Hexa (events today), Taskra (tasks due), Clock (timers and alarms) and Onehub itself (syncing).
OH = window.OH
st = OH.state
def notify_2(n):
    kind = "sync" if n.app == "sync" else ("phosphor" if n.app == "phosphor" else ("calendar" if n.app == "hexa" else ("tasks" if n.app == "taskra" else ("clock" if n.app == "clock" else "system"))))
    if st.notify[kind] == False:
        return None
    def any_x(x):
        return x.key == n.key
    if n.key and st.notifs.some(any_x):
        return None
    item = {"id": OH.uid(), "app": n.app, "title": n.title, "body": n.body or "", "t": Date.now(), "read": False, "key": n.key or "", "open": n.open or n.app}
    st.notifs.unshift(item)
    st.notifs = st.notifs.slice(0, 120)
    OH.save()
    OH.emit("notify", item)
    if not st.dnd and "Notification" in window and Notification.permission == "granted" and document.hidden:
        try:
            Notification(n.title, {"body": n.body or "", "tag": item.id})
        except Exception as e:
            # not allowed
            pass
    return item
OH.notify = notify_2
def unread_count():
    def keep_n(n):
        return not n.read
    return st.notifs.filter(keep_n).length
OH.unreadCount = unread_count
def mark_read():
    def each_n(n):
        n.read = True
    st.notifs.forEach(each_n)
    OH.save()
    OH.emit("notify", None)
OH.markRead = mark_read
def clear_notifs():
    st.notifs = []
    OH.save()
    OH.emit("notify", None)
OH.clearNotifs = clear_notifs
# ---------- badges on icons: how many things wait in each app ----------
OH.badges = {}
def day():
    d = Date()
    return d.getFullYear() + "-" + String(d.getMonth() + 1).padStart(2, "0") + "-" + String(d.getDate()).padStart(2, "0")
def parse(k):
    try:
        return JSON.parse(OH.mirror[k] or "null")
    except Exception as e:
        return None
def today_events():
    s = parse("hexa-calendar-v1")
    d = day()
    def keep_e(e):
        return e.date == d
    def compare_a(a, b):
        return String(a.time or "99").localeCompare(String(b.time or "99"))
    return (s and s.events or []).filter(keep_e).sort(compare_a)
OH.todayEvents = today_events
def due_tasks():
    s = parse("tasks-app-v1")
    d = day()
    def keep_t(t):
        return not t.done and t.due and t.due <= d
    return (s and s.tasks or []).filter(keep_t)
OH.dueTasks = due_tasks
def watch():
    d = day()
    ev = OH.todayEvents()
    tasks = OH.dueTasks()
    now = Date()
    mins = now.getHours() * 60 + now.getMinutes()
    OH.badges.hexa = ev.length
    OH.badges.taskra = tasks.length
    if ev.length:
        def map_e(e):
            return (e.time + " " if e.time else "") + e.title
        OH.notify({"app": "hexa", "title": ev.length + " event" + ("" if ev.length == 1 else "s") + " today", "body": ev.slice(0, 3).map(map_e).join(", "), "key": "hexa:day:" + d})
    def each_e(e):
        m = regex(r"^(\d{1,2}):(\d{2})", "").exec(e.time or "")
        if not m:
            return
        at = +m[1] * 60 + +m[2]
        if at - mins <= 15 and at - mins >= -1:
            OH.notify({"app": "hexa", "title": e.title + " starts soon", "body": "Today at " + e.time, "key": "hexa:soon:" + e.id + ":" + d})
    ev.forEach(each_e)
    if tasks.length:
        def keep_t_2(t):
            return t.due < d
        over = tasks.filter(keep_t_2).length
        def map_t(t):
            return t.title
        OH.notify({"app": "taskra", "title": tasks.length + " task" + ("" if tasks.length == 1 else "s") + " to do", "body": (over + " overdue. " if over else "") + tasks.slice(0, 3).map(map_t).join(", "), "key": "tasks:day:" + d})
    # alarms and timers set in Clock
    def each_a(a):
        if not a.on:
            return
        m = regex(r"^(\d{1,2}):(\d{2})$", "").exec(a.time or "")
        if not m:
            return
        if +m[1] * 60 + +m[2] == mins and (a.days == None or not a.days.length or a.days.includes(now.getDay())):
            OH.notify({"app": "clock", "title": a.label or "Alarm", "body": a.time, "key": "alarm:" + a.id + ":" + d + ":" + a.time})
    st.alarms.forEach(each_a)
    OH.emit("badges")
def watch_start():
    watch()
    setInterval(watch, 30000)
    OH.on("saves", watch)
OH.watchStart = watch_start
