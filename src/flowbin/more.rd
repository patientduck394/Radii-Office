# radix: js
# Flowbin extras, round two (Unlicense / CC0): Today (a daily note page), Habits (a weekly check grid with streaks), verified pages (a wiki owner
# says "this is right until ..."), open checkboxes sent to Tasks. Habits stay in this browser; the rest lives in the workspace.
def _cbkyap_1(root):
    js("'use strict'")
    FB = root.Flowbin
    UI = FB.ui
    h = UI.h
    ico = UI.ico
    C = lambda: FB.cloud
    allPages = lambda: Object.values(FB.pages())
    pad = lambda n: String(n).padStart(2, "0")
    iso = lambda d: (((d.getFullYear() + "-") + pad(d.getMonth() + 1)) + "-") + pad(d.getDate())
    @arrow
    def _cbkyap_2(s):
        m = regex("^(\\d{4})-(\\d{2})-(\\d{2})", "").exec(s or "")
        return new Date(+m[1], (+m[2]) - 1, +m[3]) if m else None
    fromIso = _cbkyap_2
    @arrow
    def _cbkyap_3(d, n):
        x = new Date(d.getFullYear(), d.getMonth(), d.getDate() + n)
        return x
    addDays = _cbkyap_3
    WD = ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]
    MON = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
    @arrow
    def _cbkyap_4():
        u = (C() and C().user) or {}
        return {"u": String(u.username or "").toLowerCase(), "n": (u.display or u.username) or "You"}
    me = _cbkyap_4
    @arrow
    def _cbkyap_5(hash):
        location.hash = hash
    go = _cbkyap_5
    @arrow
    def _cbkyap_6():
        try:
            return not (not C().readOnly())
        except Exception as e:
            return False
    ro = _cbkyap_6
    # ================= Today: one page a day under "Daily notes" =================
    dailyOf = lambda day: allPages().find(lambda p: ((not p.trashed) and (p.tags or []).includes("daily")) and String(p.title).startsWith(day))
    def dailyRoot():
        r = allPages().find(lambda p: ((not p.trashed) and (p.title == "Daily notes")) and (not p.parent))
        if not r:
            r = FB.createPage({"title": "Daily notes", "icon": "calendar", "body": "One page for every day, made when you press **Today** in the sidebar. Each page lists what is due, a plan, and room for notes."})
        return r
    async def dueLines(kind):
        try:
            const r = await FB.tools.run("list_tasks", {"due": kind})
            const rows = (r and ((r.rows or r.tasks) or r.items)) or []
            return rows.map(lambda x: ("- " + (((x.Name or x.name) or x.title) or "Task")) + (((" (" + x.Due) + ")") if x.Due else "")).slice(0, 15)
        except Exception as e:
            return []
    async def openDay(d):
        day = iso(d)
        p = dailyOf(day)
        if not p:
            if ro():
                UI.toast("You can only read this workspace.", {"bad": True})
                return
            const title = (day + " ") + WD[d.getDay()]
            const isToday = day == iso(new Date())
            const due = (await dueLines("today")) if isToday else []
            const late = (await dueLines("overdue")) if isToday else []
            const body = (("## Plan\n\n*Write the three things that matter today as checkboxes, like `- [ ] Call Dana`.*\n\n" + ((("## Due today\n\n" + due.join("\n")) + "\n\n") if due.length else "")) + ((("## Late\n\n" + late.join("\n")) + "\n\n") if late.length else "")) + "## Notes\n\n\n## Done today\n\n"
            p = FB.createPage({"parent": dailyRoot().id, "title": title, "icon": "sun", "body": body})
            FB.updatePage(p.id, {"tags": ["daily"]})
        go("#/p/" + p.id)
    UI.openToday = lambda: openDay(new Date())
    def _cbkyap_7(p):
        d = fromIso(p.title) if (p.tags or []).includes("daily") else None
        if not d:
            return None
        t = iso(new Date())
        return h("div", {"class": "dailybar"}, h("button", {"class": "btn sm", "onclick": lambda: openDay(addDays(d, -1))}, ico("arrow-left"), "Yesterday"), h("span", {"class": "dbtitle", "text": ((((WD[d.getDay()] + ", ") + MON[d.getMonth()]) + " ") + d.getDate()) + (" (today)" if (iso(d) == t) else "")}), h("button", {"class": "btn sm", "onclick": lambda: UI.openToday()}, "Today") if (iso(d) != t) else None, h("button", {"class": "btn sm", "onclick": lambda: openDay(addDays(d, 1))}, "Tomorrow", ico("arrow-right")))
    UI.dailyBar = _cbkyap_7
    # ================= Verified pages =================
    DAYS_LEFT = lambda v: Math.ceil(((v.at + (v.days * 864e5)) - Date.now()) / 864e5)
    @arrow
    def _cbkyap_8(p):
        v = p.verify
        if (not v) or (not v.at):
            return None
        left = DAYS_LEFT(v)
        return {"v": v, "left": left, "state": "expired" if (left < 0) else ("soon" if (left <= 14) else "ok")}
    verifyState = _cbkyap_8
    def verifyDialog(p, redraw):
        days = 90
        js(r"""const sel = h('select', { class: 'sel', 'aria-label': 'How long' }, [[30, '30 days'], [90, '3 months'], [180, '6 months'], [365, 'A year'], [3650, 'No expiry (10 years)']].map(([v, t]) => h('option', { value: v, text: t, selected: v === days })));""")
        declare sel
        @arrow
        def _cbkyap_10(close):
            @arrow
            def _cbkyap_11():
                FB.updatePage(p.id, {"verify": {"by": me(), "at": Date.now(), "days": +sel.value}})
                close()
                UI.toast("Page verified.")
                redraw()
            return [h("button", {"class": "btn", "text": "Cancel", "onclick": close}), h("button", {"class": "btn pri", "text": "Verify", "onclick": _cbkyap_11})]
        UI.modal("Verify this page", h("div", {}, h("p", {"class": "mtext", "text": "Say that you checked this page and it is right. After the time you pick, it shows as out of date so someone checks it again."}), sel), {"footer": _cbkyap_10})
    def _cbkyap_12(p, redraw):
        s = verifyState(p)
        if not s:
            return None
        when = new Date(s.v.at)
        nice = (((MON[when.getMonth()] + " ") + when.getDate()) + ", ") + when.getFullYear()
        msg = (((((((("Out of date: verified by " + s.v.by.n) + " on ") + nice) + ", ") + (-s.left)) + " day") + ("" if ((-s.left) == 1) else "s")) + " ago.") if (s.state == "expired") else (((("Verified by " + s.v.by.n) + " on ") + nice) + ("." if (s.v.days >= 3650) else ((((", good for " + Math.max(0, s.left)) + " more day") + ("" if (s.left == 1) else "s")) + ".")))
        return h("div", {"class": "verbar " + s.state}, ico("clock" if (s.state == "expired") else "badge-check"), h("span", {"text": msg}), h("span", {"class": "grow"}), None if ro() else h("button", {"class": "btn sm", "onclick": lambda: verifyDialog(p, redraw)}, "Verify again" if (s.state == "ok") else "Verify now"))
    UI.verifyBar = _cbkyap_12
    def verifiedView():
        el = h("div", {"class": "screen"}, h("h1", {"class": "h1", "text": "Verified pages"}))
        all = allPages().filter(lambda p: (not p.trashed) and verifyState(p)).map(lambda p: Object.assign({"p": p}, verifyState(p)))
        if not all.length:
            el.append(h("p", {"class": "muted", "text": "No page is verified yet. Open a page, press the ... menu and pick Verify this page. Wikis stay trustworthy when someone says \"I checked this\"."}))
            return el
        groups = [["expired", "Out of date", "Check these again"], ["soon", "Expiring soon", "Within 14 days"], ["ok", "Verified", "Good for now"]]
        for k, name, sub in groups:
            const l = all.filter(lambda x: x.state == k).sort(lambda a, b: a.left - b.left)
            if not l.length:
                continue
            @arrow
            def _cbkyap_14(x):
                @arrow
                def _cbkyap_15():
                    FB.updatePage(x.p.id, {"verify": {"by": me(), "at": Date.now(), "days": x.v.days}})
                    FB.show()
                return h("div", {"class": "verrow " + k}, h("a", {"href": "#/p/" + x.p.id}, UI.pageIcon(x.p), h("span", {"text": x.p.title})), h("span", {"class": "muted sm", "text": (x.v.by.n + ", ") + (((-x.left) + " days late") if (x.left < 0) else (x.left + " days left"))}), None if ro() else h("button", {"class": "btn sm", "onclick": _cbkyap_15}, "Verify again"))
            el.append(h("h3", {"class": "verh", "text": ((name + " (") + l.length) + ")"}), h("p", {"class": "muted sm", "text": sub}), h("div", {"class": "verlist"}, l.map(_cbkyap_14)))
        return el
    @arrow
    def _cbkyap_17():
        @arrow
        def _cbkyap_18(p):
            s = (not p.trashed) and verifyState(p)
            return s and (s.state != "ok")
        return allPages().filter(_cbkyap_18).length
    UI.verifyCount = _cbkyap_17
    # ================= Open checkboxes -> Tasks =================
    OPEN = regex("^(\\s*)[-*] \\[ \\] (.+?)\\s*$", "")
    async def sendChecks(p, redraw):
        lines = String(p.body or "").split("\n")
        n = 0
        out = []
        for ln in lines:
            const m = OPEN.exec(ln)
            if ((not m) or regex("\\(in Tasks\\)$", "").test(m[2])) or (not m[2].trim()):
                out.push(ln)
                continue
            const r = await FB.tools.run("create_task", {"title": m[2].replace(regex("\\s+", "g"), " ").slice(0, 200), "notes": ("From the page \"" + p.title) + "\"."})
            if r and r.error:
                out.push(ln)
                continue
            n += 1
            out.push(((m[1] + "- [ ] ") + m[2]) + " (in Tasks)")
        if not n:
            UI.toast("There are no open checkboxes to send.")
            return
        FB.updatePage(p.id, {"body": out.join("\n")})
        UI.toast(((n + " task") + ("" if (n == 1) else "s")) + " added to Tasks.")
        redraw()
    # the ... menu
    oldMenu = UI.extraPageMenu
    def _cbkyap_19(p, redraw):
        items = oldMenu(p, redraw) if oldMenu else []
        mine = []
        if (not ro()) and ((p.type == "page") or (p.type == "database")):
            mine.push({"label": "Verify again" if verifyState(p) else "Verify this page", "icon": "badge-check", "onclick": lambda: verifyDialog(p, redraw)})
        if (not ro()) and verifyState(p):
            @arrow
            def _cbkyap_20():
                FB.updatePage(p.id, {"verify": None})
                redraw()
            mine.push({"label": "Remove verification", "icon": "x", "onclick": _cbkyap_20})
        if (((not ro()) and (p.type == "page")) and (not p.locked)) and OPEN.test(String(p.body or "").split("\n").find(lambda l: OPEN.test(l) and (not regex("\\(in Tasks\\)\\s*$", "").test(l))) or ""):
            mine.push({"label": "Send open checkboxes to Tasks", "icon": "list-checks", "onclick": lambda: sendChecks(p, redraw)})
        return items.concat(mine)
    UI.extraPageMenu = _cbkyap_19
    # ================= Habits (kept in this browser) =================
    KEY = "flowbin_habits_v1"
    @arrow
    def _cbkyap_21():
        try:
            const x = JSON.parse(localStorage.getItem(KEY) or "{}")
            return x if Array.isArray(x.habits) else {"habits": []}
        except Exception as e:
            return {"habits": []}
    load = _cbkyap_21
    @arrow
    def _cbkyap_22(d):
        try:
            localStorage.setItem(KEY, JSON.stringify(d))
        except Exception as e:
            UI.toast("Could not save your habits.", {"bad": True})
    save = _cbkyap_22
    uid = lambda: "h" + Math.random().toString(36).slice(2, 9)
    HICONS = ["flame", "heart", "book", "sun", "check", "star", "bell", "clock", "pencil", "zap"]
    COLORS = ["#6fd42f", "#ff8a1f", "#22d3ee", "#3d8bff", "#e855f5", "#fdd835"]
    weekStart = lambda d: addDays(d, -((d.getDay() + 6) % 7))
    # weeks start on Monday
    def streaks(hb):
        log = hb.log or {}
        t = new Date()
        cur = 0
        d = t if log[iso(t)] else addDays(t, -1)
        while log[iso(d)]:
            cur += 1
            d = addDays(d, -1)
        days = Object.keys(log).filter(lambda k: log[k]).sort()
        best = 0
        run = 0
        prev = None
        for k in days:
            const dd = fromIso(k)
            run = (run + 1) if (prev and (iso(addDays(prev, 1)) == k)) else 1
            if run > best:
                best = run
            prev = dd
        return {"cur": cur, "best": best}
    def habitsView():
        wk = weekStart(new Date())
        el = h("div", {"class": "screen habits"})
        data = lambda: load()
        @arrow
        def _cbkyap_23():
            d = data()
            hs = d.habits.filter(lambda x: not x.archived)
            t = iso(new Date())
            el.innerHTML = ""
            days = Array.from({"length": 7}, lambda _, i: addDays(wk, i))
            doneToday = hs.filter(lambda x: (x.log or {})[t]).length
            best = hs.reduce(lambda m, x: Math.max(m, streaks(x).cur), 0)
            cells = 0
            hit = 0
            for x in hs:
                cfor let i = 0; i < 30; i += 1:
                    const k = iso(addDays(new Date(), -i))
                    if k >= iso(new Date(x.created or Date.now())):
                        cells += 1
                        if (x.log or {})[k]:
                            hit += 1
            el.append(h("div", {"class": "hhead"}, h("h1", {"class": "h1", "text": "Habits"}), h("span", {"class": "grow"}), h("button", {"class": "btn pri sm", "onclick": addHabit}, ico("plus"), "New habit")))
            js(r"""el.append(h('div', { class: 'hsum' }, [[doneToday + ' of ' + hs.length, 'done today'], [best + ' day' + (best === 1 ? '' : 's'), 'longest streak running'], [(cells ? Math.round(hit / cells * 100) : 0) + '%', 'of the last 30 days']].map(([a, b]) => h('div', { class: 'hcard' }, h('b', { text: a }), h('span', { class: 'muted sm', text: b })))));""")
            if not hs.length:
                el.append(h("p", {"class": "muted", "text": "Habits are small things you want to do again and again, like reading or a walk. Add one and tick it each day. They are saved in this browser only."}))
                return
            @arrow
            def _cbkyap_24():
                wk = addDays(wk, -7)
                draw()
            @arrow
            def _cbkyap_25():
                wk = addDays(wk, 7)
                draw()
            @arrow
            def _cbkyap_26():
                wk = weekStart(new Date())
                draw()
            el.append(h("div", {"class": "hnav"}, h("button", {"class": "btn sm", "onclick": _cbkyap_24}, ico("arrow-left")), h("b", {"text": (((((MON[days[0].getMonth()] + " ") + days[0].getDate()) + " to ") + MON[days[6].getMonth()]) + " ") + days[6].getDate()}), h("button", {"class": "btn sm", "onclick": _cbkyap_25}, ico("arrow-right")), h("button", {"class": "btn sm", "onclick": _cbkyap_26}, "This week") if (iso(wk) != iso(weekStart(new Date()))) else None))
            grid = h("div", {"class": "hgrid"})
            grid.append(h("span"), *days.map(lambda x: h("span", {"class": "hday" + (" today" if (iso(x) == t) else ""), "text": (WD[x.getDay()].slice(0, 3) + " ") + x.getDate()})), h("span", {"class": "hday", "text": "Week"}), h("span", {"class": "hday", "text": "Streak"}))
            for hb in hs:
                const log = hb.log or {}
                const n = days.filter(lambda x: log[iso(x)]).length
                const s = streaks(hb)
                @arrow
                def _cbkyap_31(e):
                    @arrow
                    async def _cbkyap_32():
                        v = await UI.ask("Rename habit", "Name", hb.name)
                        if v and v.trim():
                            hb.name = v.trim().slice(0, 60)
                            save(d)
                            draw()
                    @arrow
                    async def _cbkyap_33():
                        v = await UI.ask("Goal per week", "Times a week (1 to 7)", String(hb.target))
                        const k = Math.round(Number(v))
                        if (k >= 1) and (k <= 7):
                            hb.target = k
                            save(d)
                            draw()
                    @arrow
                    def _cbkyap_34():
                        hb.archived = True
                        save(d)
                        draw()
                    @arrow
                    async def _cbkyap_35():
                        if await UI.confirm("Delete this habit?", "Its whole history goes too.", "Delete", True):
                            d.habits = d.habits.filter(lambda x: x.id != hb.id)
                            save(d)
                            draw()
                    return UI.menu(e.currentTarget, [{"label": "Rename", "icon": "pencil", "onclick": _cbkyap_32}, {"label": ("Times a week: " + hb.target) + " (change)", "icon": "repeat", "onclick": _cbkyap_33}, {"label": "Archive", "icon": "folder", "onclick": _cbkyap_34}, {"label": "Delete", "icon": "trash", "danger": True, "onclick": _cbkyap_35}])
                grid.append(h("button", {"class": "hname", "style": "--hc:" + hb.color, "title": "Edit this habit", "onclick": _cbkyap_31}, ico(hb.icon), h("span", {"text": hb.name})))
                for x in days:
                    const k = iso(x)
                    const on = not (not log[k])
                    const fut = k > t
                    @arrow
                    def _cbkyap_36():
                        hb.log = hb.log or {}
                        if on:
                            del hb.log[k]
                        else:
                            hb.log[k] = 1
                        save(d)
                        draw()
                    grid.append(h("button", {"class": ("hbox" + (" on" if on else "")) + (" today" if (k == t) else ""), "style": "--hc:" + hb.color, "disabled": fut, "aria-pressed": String(on), "aria-label": (hb.name + " on ") + k, "onclick": _cbkyap_36}, ico("check") if on else None))
                grid.append(h("span", {"class": "hwk" + (" hit" if (n >= hb.target) else ""), "text": (n + "/") + hb.target}), h("span", {"class": "hstreak", "title": "Best: " + s.best}, ico("flame"), String(s.cur)))
            el.append(grid)
            # the last 8 weeks as little squares
            el.append(h("h3", {"class": "verh", "text": "Last 8 weeks"}))
            heat = h("div", {"class": "hheat"})
            start = addDays(weekStart(new Date()), -49)
            for hb in hs:
                @arrow
                def _cbkyap_37(_, i):
                    const x = addDays(start, i)
                    const k = iso(x)
                    return h("i", {"class": "on" if (hb.log or {})[k] else ("fut" if (k > t) else ""), "style": "--hc:" + hb.color, "title": k})
                heat.append(h("div", {"class": "hrow"}, h("span", {"class": "hlab", "text": hb.name}), h("div", {"class": "hsq"}, Array.from({"length": 56}, _cbkyap_37))))
            el.append(heat)
            arch = d.habits.filter(lambda x: x.archived)
            if arch.length:
                @arrow
                def _cbkyap_39(x):
                    @arrow
                    def _cbkyap_40():
                        x.archived = False
                        save(d)
                        draw()
                    return h("button", {"class": "linkbtn", "text": x.name + " (bring back)", "onclick": _cbkyap_40})
                el.append(h("p", {"class": "muted sm"}, arch.length + " archived: ", arch.map(_cbkyap_39)))
        draw = _cbkyap_23
        def addHabit():
            d = data()
            inp = h("input", {"class": "inp", "placeholder": "For example: Read 20 minutes", "aria-label": "Habit name"})
            ic = HICONS[0]
            col = COLORS[0]
            tg = 5
            icons = h("div", {"class": "hpick"})
            cols = h("div", {"class": "hpick"})
            @arrow
            def _cbkyap_41():
                icons.innerHTML = ""
                cols.innerHTML = ""
                @arrow
                def _cbkyap_43(n):
                    @arrow
                    def _cbkyap_44():
                        ic = n
                        paint()
                    return icons.append(h("button", {"class": "hp" + (" on" if (n == ic) else ""), "aria-label": n, "onclick": _cbkyap_44}, ico(n)))
                HICONS.forEach(_cbkyap_43)
                @arrow
                def _cbkyap_46(c):
                    @arrow
                    def _cbkyap_47():
                        col = c
                        paint()
                    return cols.append(h("button", {"class": "hp sw" + (" on" if (c == col) else ""), "style": "background:" + c, "aria-label": c, "onclick": _cbkyap_47}))
                COLORS.forEach(_cbkyap_46)
            paint = _cbkyap_41
            paint()
            tgs = h("select", {"class": "sel", "aria-label": "Times a week"}, [1, 2, 3, 4, 5, 6, 7].map(lambda v: h("option", {"value": v, "text": ((v + " time") + ("" if (v == 1) else "s")) + " a week", "selected": v == tg})))
            @arrow
            def _cbkyap_48(close):
                n = inp.value.trim()
                if not n:
                    inp.focus()
                    return
                d.habits.push({"id": uid(), "name": n.slice(0, 60), "icon": ic, "color": col, "target": +tgs.value, "created": Date.now(), "log": {}})
                save(d)
                close()
                draw()
            add = _cbkyap_48
            UI.modal("New habit", h("div", {"class": "hform"}, inp, h("label", {"class": "muted sm", "text": "Goal"}), tgs, h("label", {"class": "muted sm", "text": "Icon"}), icons, h("label", {"class": "muted sm", "text": "Color"}), cols), {"footer": lambda close: [h("button", {"class": "btn", "text": "Cancel", "onclick": close}), h("button", {"class": "btn pri", "text": "Add", "onclick": lambda: add(close)})]})
        draw()
        return el
    def _cbkyap_49(navBtn):
        return [h("button", {"class": "nav", "onclick": lambda: UI.openToday()}, ico("sun"), h("span", {"text": "Today"})), navBtn("flame", "Habits", "#/habits", "habits"), navBtn("badge-check", "Verified", "#/verified", "verified", h("small", {"class": "badge", "text": String(UI.verifyCount())}) if UI.verifyCount() else None)]
    UI.moreNav = _cbkyap_49
    UI.extraRoutes = Object.assign(UI.extraRoutes or {}, {"habits": habitsView, "verified": verifiedView})
    UI.extraTitles = Object.assign(UI.extraTitles or {}, {"habits": "Habits", "verified": "Verified pages"})
_cbkyap_1(window if ((typeof(window)) != "undefined") else globalThis)
