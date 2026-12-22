# radix: js wrap
# Onehub notifications: one list for everything. Sources: Phosphor (unread messages), Hexa (events today), Taskra (tasks due), Clock (timers and alarms) and Onehub itself (syncing).
js("'use strict'")
OH = window.OH
st = OH.state
@arrow
def _cbazix_1(n):
    kind = "sync" if (n.app == "sync") else ("phosphor" if (n.app == "phosphor") else ("calendar" if (n.app == "hexa") else ("tasks" if (n.app == "taskra") else ("clock" if (n.app == "clock") else "system"))))
    if st.notify[kind] == False:
        return None
    if n.key and st.notifs.some(lambda x: x.key == n.key):
        return None
    item = {"id": OH.uid(), "app": n.app, "title": n.title, "body": n.body or "", "t": Date.now(), "read": False, "key": n.key or "", "open": n.open or n.app}
    st.notifs.unshift(item)
    st.notifs = st.notifs.slice(0, 120)
    OH.save()
    OH.emit("notify", item)
    if (((not st.dnd) and ("Notification" in window)) and (Notification.permission == "granted")) and document.hidden:
        try:
            new Notification(n.title, {"body": n.body or "", "tag": item.id})
        except Exception as e:
            # not allowed
            pass
    return item
OH.notify = _cbazix_1
OH.unreadCount = lambda: st.notifs.filter(lambda n: not n.read).length
@arrow
def _cbazix_2():
    @arrow
    def _cbazix_3(n):
        n.read = True
    st.notifs.forEach(_cbazix_3)
    OH.save()
    OH.emit("notify", None)
OH.markRead = _cbazix_2
@arrow
def _cbazix_4():
    st.notifs = []
    OH.save()
    OH.emit("notify", None)
OH.clearNotifs = _cbazix_4
# ---------- badges on icons: how many things wait in each app ----------
OH.badges = {}
@arrow
def _cbazix_5():
    d = new Date()
    return (((d.getFullYear() + "-") + String(d.getMonth() + 1).padStart(2, "0")) + "-") + String(d.getDate()).padStart(2, "0")
day = _cbazix_5
@arrow
def _cbazix_6(k):
    try:
        return JSON.parse(OH.mirror[k] or "null")
    except Exception as e:
        return None
parse = _cbazix_6
@arrow
def _cbazix_7():
    s = parse("hexa-calendar-v1")
    d = day()
    return ((s and s.events) or []).filter(lambda e: e.date == d).sort(lambda a, b: String(a.time or "99").localeCompare(String(b.time or "99")))
OH.todayEvents = _cbazix_7
@arrow
def _cbazix_8():
    s = parse("tasks-app-v1")
    d = day()
    return ((s and s.tasks) or []).filter(lambda t: ((not t.done) and t.due) and (t.due <= d))
OH.dueTasks = _cbazix_8
def watch():
    d = day()
    ev = OH.todayEvents()
    tasks = OH.dueTasks()
    now = new Date()
    mins = (now.getHours() * 60) + now.getMinutes()
    OH.badges.hexa = ev.length
    OH.badges.taskra = tasks.length
    if ev.length:
        OH.notify({"app": "hexa", "title": ((ev.length + " event") + ("" if (ev.length == 1) else "s")) + " today", "body": ev.slice(0, 3).map(lambda e: ((e.time + " ") if e.time else "") + e.title).join(", "), "key": "hexa:day:" + d})
    @arrow
    def _cbazix_9(e):
        m = regex("^(\\d{1,2}):(\\d{2})", "").exec(e.time or "")
        if not m:
            return
        at = ((+m[1]) * 60) + (+m[2])
        if ((at - mins) <= 15) and ((at - mins) >= (-1)):
            OH.notify({"app": "hexa", "title": e.title + " starts soon", "body": "Today at " + e.time, "key": (("hexa:soon:" + e.id) + ":") + d})
    ev.forEach(_cbazix_9)
    if tasks.length:
        const over = tasks.filter(lambda t: t.due < d).length
        OH.notify({"app": "taskra", "title": ((tasks.length + " task") + ("" if (tasks.length == 1) else "s")) + " to do", "body": ((over + " overdue. ") if over else "") + tasks.slice(0, 3).map(lambda t: t.title).join(", "), "key": "tasks:day:" + d})
    # alarms and timers set in Clock
    @arrow
    def _cbazix_10(a):
        if not a.on:
            return
        m = regex("^(\\d{1,2}):(\\d{2})$", "").exec(a.time or "")
        if not m:
            return
        if ((((+m[1]) * 60) + (+m[2])) == mins) and (((a.days == None) or (not a.days.length)) or a.days.includes(now.getDay())):
            OH.notify({"app": "clock", "title": a.label or "Alarm", "body": a.time, "key": (((("alarm:" + a.id) + ":") + d) + ":") + a.time})
    st.alarms.forEach(_cbazix_10)
    OH.emit("badges")
@arrow
def _cbazix_11():
    watch()
    setInterval(watch, 30000)
    OH.on("saves", watch)
OH.watchStart = _cbazix_11
