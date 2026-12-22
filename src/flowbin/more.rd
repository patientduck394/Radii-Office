# radix: js
# Flowbin extras, round two (Unlicense / CC0): Today (a daily note page), Habits (a weekly check grid with streaks), verified pages (a wiki owner
# says "this is right until ..."), open checkboxes sent to Tasks. Habits stay in this browser; the rest lives in the workspace.
def fn_root_kyap(root):
    use strict
    FB = root.Flowbin
    UI = FB.ui
    h = UI.h
    ico = UI.ico
    def C():
        return FB.cloud
    def allPages():
        return Object.values(FB.pages())
    def pad(n):
        return String(n).padStart(2, "0")
    def iso(d):
        return d.getFullYear() + "-" + pad(d.getMonth() + 1) + "-" + pad(d.getDate())
    def fromIso(s):
        m = regex(r"^(\d{4})-(\d{2})-(\d{2})", "").exec(s or "")
        return Date(+m[1], +m[2] - 1, +m[3]) if m else None
    def addDays(d, n):
        x = Date(d.getFullYear(), d.getMonth(), d.getDate() + n)
        return x
    WD = ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]
    MON = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
    def me():
        u = C() and C().user or {}
        return {"u": String(u.username or "").toLowerCase(), "n": u.display or u.username or "You"}
    def go(hash):
        location.hash = hash
    def ro():
        try:
            return not not C().readOnly()
        except Exception as e:
            return False
    # ================= Today: one page a day under "Daily notes" =================
    def dailyOf(day):
        def find_p(p):
            return not p.trashed and (p.tags or []).includes("daily") and String(p.title).startsWith(day)
        return allPages().find(find_p)
    def dailyRoot():
        def find_p_2(p):
            return not p.trashed and p.title == "Daily notes" and not p.parent
        r = allPages().find(find_p_2)
        if not r:
            r = FB.createPage({"title": "Daily notes", "icon": "calendar", "body": "One page for every day, made when you press **Today** in the sidebar. Each page lists what is due, a plan, and room for notes."})
        return r
    async def dueLines(kind):
        try:
            r = await FB.tools.run("list_tasks", {"due": kind})
            rows = r and (r.rows or r.tasks or r.items) or []
            def map_x(x):
                return "- " + (x.Name or x.name or x.title or "Task") + (" (" + x.Due + ")" if x.Due else "")
            return rows.map(map_x).slice(0, 15)
        except Exception as e:
            return []
    async def openDay(d):
        day = iso(d)
        p = dailyOf(day)
        if not p:
            if ro():
                UI.toast("You can only read this workspace.", {"bad": True})
                return
            title = day + " " + WD[d.getDay()]
            isToday = day == iso(Date())
            due = await dueLines("today") if isToday else []
            late = await dueLines("overdue") if isToday else []
            body = "## Plan\n\n*Write the three things that matter today as checkboxes, like `- [ ] Call Dana`.*\n\n" + ("## Due today\n\n" + due.join("\n") + "\n\n" if due.length else "") + ("## Late\n\n" + late.join("\n") + "\n\n" if late.length else "") + "## Notes\n\n\n## Done today\n\n"
            p = FB.createPage({"parent": dailyRoot().id, "title": title, "icon": "sun", "body": body})
            FB.updatePage(p.id, {"tags": ["daily"]})
        go("#/p/" + p.id)
    def open_today():
        return openDay(Date())
    UI.openToday = open_today
    def daily_bar(p):
        d = fromIso(p.title) if (p.tags or []).includes("daily") else None
        if not d:
            return None
        t = iso(Date())
        def onclick_2():
            return openDay(addDays(d, -1))
        def onclick_3():
            return UI.openToday()
        def onclick_4():
            return openDay(addDays(d, 1))
        return h("div", {"class": "dailybar"}, h("button", {"class": "btn sm", "onclick": onclick_2}, ico("arrow-left"), "Yesterday"), h("span", {"class": "dbtitle", "text": WD[d.getDay()] + ", " + MON[d.getMonth()] + " " + d.getDate() + (" (today)" if iso(d) == t else "")}), h("button", {"class": "btn sm", "onclick": onclick_3}, "Today") if iso(d) != t else None, h("button", {"class": "btn sm", "onclick": onclick_4}, "Tomorrow", ico("arrow-right")))
    UI.dailyBar = daily_bar
    # ================= Verified pages =================
    def DAYS_LEFT(v):
        return Math.ceil((v.at + v.days * 864e5 - Date.now()) / 864e5)
    def verifyState(p):
        v = p.verify
        if not v or not v.at:
            return None
        left = DAYS_LEFT(v)
        return {"v": v, "left": left, "state": "expired" if left < 0 else ("soon" if left <= 14 else "ok")}
    def verifyDialog(p, redraw):
        days = 90
        def map_2([v, t]):
            return h("option", {"value": v, "text": t, "selected": v == days})
        sel = h("select", {"class": "sel", "aria-label": "How long"}, [[30, "30 days"], [90, "3 months"], [180, "6 months"], [365, "A year"], [3650, "No expiry (10 years)"]].map(map_2))
        def footer_2(close):
            def onclick_5():
                FB.updatePage(p.id, {"verify": {"by": me(), "at": Date.now(), "days": +sel.value}})
                close()
                UI.toast("Page verified.")
                redraw()
            return [h("button", {"class": "btn", "text": "Cancel", "onclick": close}), h("button", {"class": "btn pri", "text": "Verify", "onclick": onclick_5})]
        UI.modal("Verify this page", h("div", {}, h("p", {"class": "mtext", "text": "Say that you checked this page and it is right. After the time you pick, it shows as out of date so someone checks it again."}), sel), {"footer": footer_2})
    def verify_bar(p, redraw):
        s = verifyState(p)
        if not s:
            return None
        when = Date(s.v.at)
        nice = MON[when.getMonth()] + " " + when.getDate() + ", " + when.getFullYear()
        msg = "Out of date: verified by " + s.v.by.n + " on " + nice + ", " + -s.left + " day" + ("" if -s.left == 1 else "s") + " ago." if s.state == "expired" else "Verified by " + s.v.by.n + " on " + nice + ("." if s.v.days >= 3650 else ", good for " + Math.max(0, s.left) + " more day" + ("" if s.left == 1 else "s") + ".")
        def onclick_6():
            return verifyDialog(p, redraw)
        return h("div", {"class": "verbar " + s.state}, ico("clock" if s.state == "expired" else "badge-check"), h("span", {"text": msg}), h("span", {"class": "grow"}), None if ro() else h("button", {"class": "btn sm", "onclick": onclick_6}, "Verify again" if s.state == "ok" else "Verify now"))
    UI.verifyBar = verify_bar
    def verifiedView():
        el = h("div", {"class": "screen"}, h("h1", {"class": "h1", "text": "Verified pages"}))
        def keep_p(p):
            return not p.trashed and verifyState(p)
        def map_p(p):
            return Object.assign({"p": p}, verifyState(p))
        all = allPages().filter(keep_p).map(map_p)
        if not all.length:
            el.append(h("p", {"class": "muted", "text": "No page is verified yet. Open a page, press the ... menu and pick Verify this page. Wikis stay trustworthy when someone says \"I checked this\"."}))
            return el
        groups = [["expired", "Out of date", "Check these again"], ["soon", "Expiring soon", "Within 14 days"], ["ok", "Verified", "Good for now"]]
        for k, name, sub in groups:
            def keep_x(x):
                return x.state == k
            def compare_a(a, b):
                return a.left - b.left
            l = all.filter(keep_x).sort(compare_a)
            if not l.length:
                continue
            def map_x_2(x):
                def onclick_7():
                    FB.updatePage(x.p.id, {"verify": {"by": me(), "at": Date.now(), "days": x.v.days}})
                    FB.show()
                return h("div", {"class": "verrow " + k}, h("a", {"href": "#/p/" + x.p.id}, UI.pageIcon(x.p), h("span", {"text": x.p.title})), h("span", {"class": "muted sm", "text": x.v.by.n + ", " + (-x.left + " days late" if x.left < 0 else x.left + " days left")}), None if ro() else h("button", {"class": "btn sm", "onclick": onclick_7}, "Verify again"))
            el.append(h("h3", {"class": "verh", "text": name + " (" + l.length + ")"}), h("p", {"class": "muted sm", "text": sub}), h("div", {"class": "verlist"}, l.map(map_x_2)))
        return el
    def verify_count():
        def keep_p_2(p):
            s = not p.trashed and verifyState(p)
            return s and s.state != "ok"
        return allPages().filter(keep_p_2).length
    UI.verifyCount = verify_count
    # ================= Open checkboxes -> Tasks =================
    OPEN = regex(r"^(\s*)[-*] \[ \] (.+?)\s*$", "")
    async def sendChecks(p, redraw):
        lines = String(p.body or "").split("\n")
        n = 0
        out = []
        for ln in lines:
            m = OPEN.exec(ln)
            if not m or regex(r"\(in Tasks\)$", "").test(m[2]) or not m[2].trim():
                out.push(ln)
                continue
            r = await FB.tools.run("create_task", {"title": m[2].replace(regex(r"\s+", "g"), " ").slice(0, 200), "notes": "From the page \"" + p.title + "\"."})
            if r and r.error:
                out.push(ln)
                continue
            n += 1
            out.push(m[1] + "- [ ] " + m[2] + " (in Tasks)")
        if not n:
            UI.toast("There are no open checkboxes to send.")
            return
        FB.updatePage(p.id, {"body": out.join("\n")})
        UI.toast(n + " task" + ("" if n == 1 else "s") + " added to Tasks.")
        redraw()
    # the ... menu
    oldMenu = UI.extraPageMenu
    def extra_page_menu(p, redraw):
        items = oldMenu(p, redraw) if oldMenu else []
        mine = []
        if not ro() and (p.type == "page" or p.type == "database"):
            def onclick_8():
                return verifyDialog(p, redraw)
            mine.push({"label": "Verify again" if verifyState(p) else "Verify this page", "icon": "badge-check", "onclick": onclick_8})
        if not ro() and verifyState(p):
            def onclick_9():
                FB.updatePage(p.id, {"verify": None})
                redraw()
            mine.push({"label": "Remove verification", "icon": "x", "onclick": onclick_9})
        def find_l(l):
            return OPEN.test(l) and not regex(r"\(in Tasks\)\s*$", "").test(l)
        if not ro() and p.type == "page" and not p.locked and OPEN.test(String(p.body or "").split("\n").find(find_l) or ""):
            def onclick_10():
                return sendChecks(p, redraw)
            mine.push({"label": "Send open checkboxes to Tasks", "icon": "list-checks", "onclick": onclick_10})
        return items.concat(mine)
    UI.extraPageMenu = extra_page_menu
    # ================= Habits (kept in this browser) =================
    KEY = "flowbin_habits_v1"
    def load():
        try:
            x = JSON.parse(localStorage.getItem(KEY) or "{}")
            return x if Array.isArray(x.habits) else {"habits": []}
        except Exception as e:
            return {"habits": []}
    def save(d):
        try:
            localStorage.setItem(KEY, JSON.stringify(d))
        except Exception as e:
            UI.toast("Could not save your habits.", {"bad": True})
    def uid():
        return "h" + Math.random().toString(36).slice(2, 9)
    HICONS = ["flame", "heart", "book", "sun", "check", "star", "bell", "clock", "pencil", "zap"]
    COLORS = ["#6fd42f", "#ff8a1f", "#22d3ee", "#3d8bff", "#e855f5", "#fdd835"]
    def weekStart(d):
        return addDays(d, -((d.getDay() + 6) % 7))
    # weeks start on Monday
    def streaks(hb):
        log = hb.log or {}
        t = Date()
        cur = 0
        d = t if log[iso(t)] else addDays(t, -1)
        while log[iso(d)]:
            cur += 1
            d = addDays(d, -1)
        def keep_k(k):
            return log[k]
        days = Object.keys(log).filter(keep_k).sort()
        best = 0
        run = 0
        prev = None
        for k in days:
            dd = fromIso(k)
            run = run + 1 if prev and iso(addDays(prev, 1)) == k else 1
            if run > best:
                best = run
            prev = dd
        return {"cur": cur, "best": best}
    def habitsView():
        wk = weekStart(Date())
        el = h("div", {"class": "screen habits"})
        def data():
            return load()
        def draw():
            def keep_x_2(x):
                return not x.archived
            d = data()
            hs = d.habits.filter(keep_x_2)
            t = iso(Date())
            el.innerHTML = ""
            def from_fn(_, i):
                return addDays(wk, i)
            days = Array.from({"length": 7}, from_fn)
            def keep_x_3(x):
                return (x.log or {})[t]
            doneToday = hs.filter(keep_x_3).length
            def reduce_m(m, x):
                return Math.max(m, streaks(x).cur)
            best = hs.reduce(reduce_m, 0)
            cells = 0
            hit = 0
            for x in hs:
                for i in range(30):
                    const k = iso(addDays(Date(), -i))
                    if k >= iso(Date(x.created or Date.now())):
                        cells += 1
                        if (x.log or {})[k]:
                            hit += 1
            el.append(h("div", {"class": "hhead"}, h("h1", {"class": "h1", "text": "Habits"}), h("span", {"class": "grow"}), h("button", {"class": "btn pri sm", "onclick": addHabit}, ico("plus"), "New habit")))
            def map_3([a, b]):
                return h("div", {"class": "hcard"}, h("b", {"text": a}), h("span", {"class": "muted sm", "text": b}))
            el.append(h("div", {"class": "hsum"}, [[doneToday + " of " + hs.length, "done today"], [best + " day" + ("" if best == 1 else "s"), "longest streak running"], [(Math.round(hit / cells * 100) if cells else 0) + "%", "of the last 30 days"]].map(map_3)))
            if not hs.length:
                el.append(h("p", {"class": "muted", "text": "Habits are small things you want to do again and again, like reading or a walk. Add one and tick it each day. They are saved in this browser only."}))
                return
            def onclick_11():
                wk = addDays(wk, -7)
                draw()
            def onclick_12():
                wk = addDays(wk, 7)
                draw()
            def onclick_13():
                wk = weekStart(Date())
                draw()
            el.append(h("div", {"class": "hnav"}, h("button", {"class": "btn sm", "onclick": onclick_11}, ico("arrow-left")), h("b", {"text": MON[days[0].getMonth()] + " " + days[0].getDate() + " to " + MON[days[6].getMonth()] + " " + days[6].getDate()}), h("button", {"class": "btn sm", "onclick": onclick_12}, ico("arrow-right")), h("button", {"class": "btn sm", "onclick": onclick_13}, "This week") if iso(wk) != iso(weekStart(Date())) else None))
            grid = h("div", {"class": "hgrid"})
            def map_x_3(x):
                return h("span", {"class": "hday" + (" today" if iso(x) == t else ""), "text": WD[x.getDay()].slice(0, 3) + " " + x.getDate()})
            grid.append(h("span"), *days.map(map_x_3), h("span", {"class": "hday", "text": "Week"}), h("span", {"class": "hday", "text": "Streak"}))
            for hb in hs:
                const log = hb.log or {}
                def keep_x_4(x):
                    return log[iso(x)]
                n = days.filter(keep_x_4).length
                s = streaks(hb)
                def onclick_14(e):
                    async def onclick_15():
                        v = await UI.ask("Rename habit", "Name", hb.name)
                        if v and v.trim():
                            hb.name = v.trim().slice(0, 60)
                            save(d)
                            draw()
                    async def onclick_16():
                        v = await UI.ask("Goal per week", "Times a week (1 to 7)", String(hb.target))
                        const k = Math.round(Number(v))
                        if k >= 1 and k <= 7:
                            hb.target = k
                            save(d)
                            draw()
                    def onclick_17():
                        hb.archived = True
                        save(d)
                        draw()
                    async def onclick_18():
                        if await UI.confirm("Delete this habit?", "Its whole history goes too.", "Delete", True):
                            def keep_x_5(x):
                                return x.id != hb.id
                            d.habits = d.habits.filter(keep_x_5)
                            save(d)
                            draw()
                    return UI.menu(e.currentTarget, [{"label": "Rename", "icon": "pencil", "onclick": onclick_15}, {"label": "Times a week: " + hb.target + " (change)", "icon": "repeat", "onclick": onclick_16}, {"label": "Archive", "icon": "folder", "onclick": onclick_17}, {"label": "Delete", "icon": "trash", "danger": True, "onclick": onclick_18}])
                grid.append(h("button", {"class": "hname", "style": "--hc:" + hb.color, "title": "Edit this habit", "onclick": onclick_14}, ico(hb.icon), h("span", {"text": hb.name})))
                for x in days:
                    const k = iso(x)
                    const on = not not log[k]
                    fut = k > t
                    def onclick_19():
                        hb.log = hb.log or {}
                        if on:
                            del hb.log[k]
                        else:
                            hb.log[k] = 1
                        save(d)
                        draw()
                    grid.append(h("button", {"class": "hbox" + (" on" if on else "") + (" today" if k == t else ""), "style": "--hc:" + hb.color, "disabled": fut, "aria-pressed": String(on), "aria-label": hb.name + " on " + k, "onclick": onclick_19}, ico("check") if on else None))
                grid.append(h("span", {"class": "hwk" + (" hit" if n >= hb.target else ""), "text": n + "/" + hb.target}), h("span", {"class": "hstreak", "title": "Best: " + s.best}, ico("flame"), String(s.cur)))
            el.append(grid)
            # the last 8 weeks as little squares
            el.append(h("h3", {"class": "verh", "text": "Last 8 weeks"}))
            heat = h("div", {"class": "hheat"})
            start = addDays(weekStart(Date()), -49)
            for hb in hs:
                def from_fn_2(_, i):
                    const x = addDays(start, i)
                    const k = iso(x)
                    return h("i", {"class": "on" if (hb.log or {})[k] else ("fut" if k > t else ""), "style": "--hc:" + hb.color, "title": k})
                heat.append(h("div", {"class": "hrow"}, h("span", {"class": "hlab", "text": hb.name}), h("div", {"class": "hsq"}, Array.from({"length": 56}, from_fn_2))))
            el.append(heat)
            def keep_x_6(x):
                return x.archived
            arch = d.habits.filter(keep_x_6)
            if arch.length:
                def map_x_4(x):
                    def onclick_20():
                        x.archived = False
                        save(d)
                        draw()
                    return h("button", {"class": "linkbtn", "text": x.name + " (bring back)", "onclick": onclick_20})
                el.append(h("p", {"class": "muted sm"}, arch.length + " archived: ", arch.map(map_x_4)))
        def addHabit():
            d = data()
            inp = h("input", {"class": "inp", "placeholder": "For example: Read 20 minutes", "aria-label": "Habit name"})
            ic = HICONS[0]
            col = COLORS[0]
            tg = 5
            icons = h("div", {"class": "hpick"})
            cols = h("div", {"class": "hpick"})
            def paint():
                icons.innerHTML = ""
                cols.innerHTML = ""
                def each_n(n):
                    def onclick_21():
                        ic = n
                        paint()
                    return icons.append(h("button", {"class": "hp" + (" on" if n == ic else ""), "aria-label": n, "onclick": onclick_21}, ico(n)))
                HICONS.forEach(each_n)
                def each_c(c):
                    def onclick_22():
                        col = c
                        paint()
                    return cols.append(h("button", {"class": "hp sw" + (" on" if c == col else ""), "style": "background:" + c, "aria-label": c, "onclick": onclick_22}))
                COLORS.forEach(each_c)
            paint()
            def map_v(v):
                return h("option", {"value": v, "text": v + " time" + ("" if v == 1 else "s") + " a week", "selected": v == tg})
            tgs = h("select", {"class": "sel", "aria-label": "Times a week"}, [1, 2, 3, 4, 5, 6, 7].map(map_v))
            def add(close):
                n = inp.value.trim()
                if not n:
                    inp.focus()
                    return
                d.habits.push({"id": uid(), "name": n.slice(0, 60), "icon": ic, "color": col, "target": +tgs.value, "created": Date.now(), "log": {}})
                save(d)
                close()
                draw()
            def footer_3(close):
                def onclick_23():
                    return add(close)
                return [h("button", {"class": "btn", "text": "Cancel", "onclick": close}), h("button", {"class": "btn pri", "text": "Add", "onclick": onclick_23})]
            UI.modal("New habit", h("div", {"class": "hform"}, inp, h("label", {"class": "muted sm", "text": "Goal"}), tgs, h("label", {"class": "muted sm", "text": "Icon"}), icons, h("label", {"class": "muted sm", "text": "Color"}), cols), {"footer": footer_3})
        draw()
        return el
    def more_nav(navBtn):
        def onclick_24():
            return UI.openToday()
        return [h("button", {"class": "nav", "onclick": onclick_24}, ico("sun"), h("span", {"text": "Today"})), navBtn("flame", "Habits", "#/habits", "habits"), navBtn("badge-check", "Verified", "#/verified", "verified", h("small", {"class": "badge", "text": String(UI.verifyCount())}) if UI.verifyCount() else None)]
    UI.moreNav = more_nav
    UI.extraRoutes = Object.assign(UI.extraRoutes or {}, {"habits": habitsView, "verified": verifiedView})
    UI.extraTitles = Object.assign(UI.extraTitles or {}, {"habits": "Habits", "verified": "Verified pages"})
fn_root_kyap(window if typeof(window) != "undefined" else globalThis)
