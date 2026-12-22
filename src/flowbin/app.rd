# radix: js
# Flowbin (Unlicense / CC0): the app shell, the sidebar, the screens and the page editor.
def _cb4pbr_1(root):
    js("'use strict'")
    FB = root.Flowbin
    UI = FB.ui
    h = UI.h
    ico = UI.ico
    let main
    let side
    route = {"v": "home"}
    editing = {}
    expanded = new Set()
    try:
        expanded = new Set(JSON.parse(localStorage.getItem("flowbin_open") or "[]"))
    except Exception as e:
        # fine
        pass
    @arrow
    def _cb4pbr_2():
        try:
            localStorage.setItem("flowbin_open", JSON.stringify([*expanded]))
        except Exception as e:
            # fine
            pass
    saveOpen = _cb4pbr_2
    # ---------- routing ----------
    def parse():
        m = regex("^#\\/([a-z]*)\\/?([^?]*)", "").exec(location.hash or "")
        if (not m) or (not m[1]):
            return {"v": "home"}
        if (m[1] == "p") and FB.get(m[2]):
            return {"v": "page", "id": m[2]}
        if (m[1] == "tag") and m[2]:
            return {"v": "tag", "id": m[2]}
        if ["tasks", "workflows", "files", "trash", "settings", "activity", "team", "graph"].includes(m[1]) or (UI.extraRoutes and UI.extraRoutes[m[1]]):
            return {"v": m[1]}
        return {"v": "home"}
    @arrow
    def _cb4pbr_3(hash):
        if location.hash == hash:
            show()
        else:
            location.hash = hash
    go = _cb4pbr_3
    UI.go = go
    def show():
        route = parse()
        UI.closeMenu()
        if route.v == "tasks":
            const t = FB.ensureTasks()
            route = {"v": "page", "id": t.id}
            if location.hash != ("#/p/" + t.id):
                history.replaceState(None, "", "#/p/" + t.id)
        main.textContent = ""
        main.scrollTop = 0
        views = {"home": homeView, "page": pageView, "workflows": lambda: UI.workflowsView(), "files": filesView, "trash": trashView, "settings": settingsView, "activity": lambda: UI.activityView(), "team": lambda: UI.teamView(), "graph": lambda: UI.graphView(), "tag": lambda: UI.tagView(decodeURIComponent(route.id))}
        if UI.extraRoutes:
            Object.assign(views, UI.extraRoutes)
        main.append(views[route.v]())
        drawSide()
        FB.cloud.setPage(route.id if (route.v == "page") else None)
        if (route.v != "page") or (not editing[route.id]):
            FB.cloud.setEditing(False)
        document.title = ((FB.get(route.id).title + " · ") if (route.v == "page") else ("" if (route.v == "home") else (((UI.extraTitles and UI.extraTitles[route.v]) or (route.v[0].toUpperCase() + route.v.slice(1))) + " · "))) + "Flowbin"
        document.body.classList.remove("sideopen")
    # ---------- sidebar ----------
    def navBtn(icon, label, hash, key, extra):
        on = ((key == "home") and (route.v == "home")) or (route.v == key)
        return h("a", {"class": "nav" + (" on" if on else ""), "href": hash, "aria-current": "page" if on else None}, ico(icon), h("span", {"text": label}), extra or None)
    def newMenu(anchor, parent):
        @arrow
        def _cb4pbr_4():
            p = FB.createPage({"parent": parent})
            editing[p.id] = True
            if parent:
                expanded.add(parent)
                saveOpen()
            go("#/p/" + p.id)
        @arrow
        def _cb4pbr_5():
            d = FB.createDatabase({"parent": parent, "title": "Untitled database", "properties": [{"name": "Status", "type": "status"}, {"name": "Date", "type": "date"}]})
            if parent:
                expanded.add(parent)
                saveOpen()
            go("#/p/" + d.id)
        @arrow
        def _cb4pbr_7(t):
            @arrow
            def _cb4pbr_8():
                p = t.make(parent)
                if parent:
                    expanded.add(parent)
                    saveOpen()
                if p.type == "page":
                    editing[p.id] = True
                go("#/p/" + p.id)
            return {"label": t.name, "icon": t.icon, "sub": "", "onclick": _cb4pbr_8}
        UI.menu(anchor, [{"label": "New Pally design", "icon": "palette", "onclick": lambda: UI.newDesign(parent, go)}, {"label": "New page", "icon": "file-plus", "onclick": _cb4pbr_4}, {"label": "New database", "icon": "table", "onclick": _cb4pbr_5}, {"label": "Import files...", "icon": "upload", "onclick": lambda: UI.importDialog(parent)}, {"label": "Browse all templates...", "icon": "layout-grid", "onclick": lambda: UI.templateGallery(parent)}, {"sep": True}, {"header": "Quick templates"}].concat(FB.TEMPLATES.slice(0, 8).map(_cb4pbr_7)))
    def rowMenu(anchor, p):
        @arrow
        async def _cb4pbr_9():
            n = await UI.ask("Rename", "Title", p.title)
            if (n != None) and n.trim():
                FB.updatePage(p.id, {"title": n.trim()})
        @arrow
        def _cb4pbr_10():
            n = FB.duplicate(p.id)
            if n:
                go("#/p/" + n.id)
        @arrow
        def _cb4pbr_11():
            FB.trashPage(p.id)
            UI.toast("Moved to the Trash.", {"action": ["Undo", lambda: FB.restorePage(p.id)]})
            if (route.v == "page") and ((route.id == p.id) or FB.pathOf(route.id).some(lambda x: x.id == p.id)):
                go("#/")
        UI.menu(anchor, [{"label": "Remove from favorites" if p.favorite else "Add to favorites", "icon": "star", "onclick": lambda: FB.updatePage(p.id, {"favorite": not p.favorite})}, {"label": "Rename", "icon": "pencil", "onclick": _cb4pbr_9}, {"label": "Add a sub-page", "icon": "plus", "onclick": lambda e: newMenu(anchor, p.id)}, {"label": "Duplicate", "icon": "copy", "onclick": _cb4pbr_10}, {"label": "Move to top level", "icon": "arrow-up", "disabled": not p.parent, "onclick": lambda: FB.movePage(p.id, None)}, {"sep": True}, {"label": "Move to Trash", "icon": "trash", "danger": True, "onclick": _cb4pbr_11}])
    drag = None
    def treeRow(p, depth):
        kids = FB.children(p.id)
        open = expanded.has(p.id)
        on = (route.v == "page") and (route.id == p.id)
        @arrow
        def _cb4pbr_12(e):
            e.preventDefault()
            e.stopPropagation()
            if open:
                expanded.delete(p.id)
            else:
                expanded.add(p.id)
            saveOpen()
            drawSide()
        @arrow
        def _cb4pbr_13(e):
            e.stopPropagation()
            newMenu(e.currentTarget, p.id)
        @arrow
        def _cb4pbr_14(e):
            e.stopPropagation()
            rowMenu(e.currentTarget, p)
        row = h("div", {"class": "trow" + (" on" if on else ""), "style": "--d:" + depth, "draggable": "true", "data-id": p.id, "role": "treeitem", "aria-expanded": String(open) if kids.length else None}, h("button", {"class": "tchev" + ("" if kids.length else " none"), "tabindex": -1, "aria-label": "Collapse" if open else "Expand", "onclick": _cb4pbr_12}, UI.chev(open)), h("a", {"class": "tlink2", "href": "#/p/" + p.id}, UI.pageIcon(p), h("span", {"class": "tt", "text": p.title or "Untitled"})), h("button", {"class": "ibtn tbtn", "title": "Add inside", "aria-label": "Add inside " + p.title, "onclick": _cb4pbr_13}, ico("plus")), h("button", {"class": "ibtn tbtn", "title": "More", "aria-label": "More for " + p.title, "onclick": _cb4pbr_14}, ico("ellipsis")))
        @arrow
        def _cb4pbr_15(e):
            e.preventDefault()
            rowMenu({"x": e.clientX, "y": e.clientY}, p)
        row.addEventListener("contextmenu", _cb4pbr_15)
        @arrow
        def _cb4pbr_16(e):
            drag = p.id
            e.dataTransfer.effectAllowed = "move"
            e.dataTransfer.setData("text/plain", p.id)
            row.classList.add("dragging")
        row.addEventListener("dragstart", _cb4pbr_16)
        @arrow
        def _cb4pbr_17():
            drag = None
            row.classList.remove("dragging")
            side.querySelectorAll(".dropb,.dropa,.dropi").forEach(lambda x: x.classList.remove("dropb", "dropa", "dropi"))
        row.addEventListener("dragend", _cb4pbr_17)
        @arrow
        def _cb4pbr_18(e):
            if (not drag) or (drag == p.id):
                return
            e.preventDefault()
            r = row.getBoundingClientRect()
            y = (e.clientY - r.top) / r.height
            row.classList.toggle("dropb", y < 0.25)
            row.classList.toggle("dropa", y > 0.75)
            row.classList.toggle("dropi", (y >= 0.25) and (y <= 0.75))
        row.addEventListener("dragover", _cb4pbr_18)
        row.addEventListener("dragleave", lambda: row.classList.remove("dropb", "dropa", "dropi"))
        @arrow
        def _cb4pbr_19(e):
            e.preventDefault()
            id = drag
            row.classList.remove("dropb", "dropa", "dropi")
            if (not id) or (id == p.id):
                return
            r = row.getBoundingClientRect()
            y = (e.clientY - r.top) / r.height
            try:
                if (y < 0.25) or (y > 0.75):
                    const sibs = FB.children(p.parent).filter(lambda x: x.id != id)
                    const at = sibs.findIndex(lambda x: x.id == p.id) + (1 if (y > 0.75) else 0)
                    FB.movePage(id, p.parent, at)
                else:
                    FB.movePage(id, p.id)
                    expanded.add(p.id)
                    saveOpen()
            except Exception as err:
                UI.toast(err.message, {"bad": True})
        row.addEventListener("drop", _cb4pbr_19)
        return h("div", {"class": "tnode"}, row, h("div", {"class": "tkids", "role": "group"}, kids.map(lambda k: treeRow(k, depth + 1))) if (open and kids.length) else None)
    def drawSide():
        if not side:
            return
        favs = Object.values(FB.pages()).filter(lambda p: p.favorite and (not p.trashed))
        top = FB.children(None)
        trashed = Object.values(FB.pages()).filter(lambda p: p.trashed).length
        keep = side.querySelector(".sidescroll")
        st = keep.scrollTop if keep else 0
        side.textContent = ""
        js(r"""side.append(
            h('div', { class: 'brand' }, h('img', { class: 'lg lg-dark', src: 'logo-white.svg', width: 30, height: 23, alt: '' }), h('img', { class: 'lg lg-light', src: 'logo-black.svg', width: 30, height: 23, alt: '' }), h('b', { text: 'Flowbin' }), h('span', { class: 'grow' }), h('button', { class: 'ibtn', title: 'Hide the sidebar', 'aria-label': 'Hide the sidebar', onclick: () => document.body.classList.toggle('sidehid') }, ico('panel-left'))),
            UI.wsSwitcher() || document.createComment(''),
            h('div', { class: 'sidescroll' },
                h('div', { class: 'navs' },
                h('button', { class: 'nav srch', onclick: () => UI.palette() }, ico('search'), h('span', { text: 'Search' }), h('kbd', { text: 'Ctrl K' })),
                navBtn('home', 'Overview', '#/', 'home'),
                UI.moreNav ? UI.moreNav(navBtn) : null,
                navBtn('list-checks', 'Tasks', '#/tasks', 'tasks'), navBtn('workflow', 'Workflows', '#/workflows', 'workflows'), navBtn('folder', 'Files', '#/files', 'files'), navBtn('git-branch', 'Graph', '#/graph', 'graph'), h('a', { class: 'nav lib' + (route.v === 'lib' ? ' on' : ''), href: '#/lib' }, h('img', { class: 'libnav', src: 'brand/assets/lib-cyan.svg', width: 20, height: 14, alt: '' }), h('span', { text: 'Ask Lib' })),
                FB.cloud.mode === 'cloud' ? [navBtn('bell', 'Activity', '#/activity', 'activity', FB.cloud.unread ? h('small', { class: 'badge', text: FB.cloud.unread > 99 ? '99+' : FB.cloud.unread }) : null), navBtn('users', 'Team', '#/team', 'team'), navBtn('list-checks', 'Reviews', '#/reviews', 'reviews', UI.reviewCount && UI.reviewCount() ? h('small', { class: 'badge', text: String(UI.reviewCount()) }) : null)] : null),
                UI.extraRoutes ? [h('div', { class: 'sect' }, h('span', { text: 'Work' })), navBtn('layout-grid', 'Spaces', '#/spaces', 'spaces'), navBtn('list', 'Everything', '#/everything', 'everything'), navBtn('user', 'My work', '#/mywork', 'mywork'), navBtn('chart-bar', 'Dashboards', '#/dash', 'dash'), navBtn('target', 'Goals', '#/goals', 'goals'), navBtn('zap', 'Sprints', '#/sprints', 'sprints'), navBtn('clock', 'Time', '#/time', 'time'), navBtn('users', 'Workload', '#/workload', 'workload')] : null,
                favs.length ? [h('div', { class: 'sect' }, h('span', { text: 'Favorites' })), favs.map((p) => h('a', { class: 'nav fav' + (route.v === 'page' && route.id === p.id ? ' on' : ''), href: '#/p/' + p.id }, UI.pageIcon(p), h('span', { text: p.title })))] : null,
                h('div', { class: 'sect' }, h('span', { text: 'Pages' }), h('button', { class: 'ibtn', title: 'New page', 'aria-label': 'New page', onclick: (e) => newMenu(e.currentTarget, null) }, ico('plus'))),
                h('div', { class: 'tree', role: 'tree' }, top.length ? top.map((p) => treeRow(p, 0)) : h('p', { class: 'muted sm pad', text: 'No pages yet. Press + to add one.' })),
                FB.allTags().length ? [h('div', { class: 'sect' }, h('span', { text: 'Tags' })), h('div', { class: 'tagcloud' }, FB.allTags().slice(0, 14).map(([t, n]) => h('a', { class: 'tagpill' + (route.v === 'tag' && decodeURIComponent(route.id) === t ? ' on' : ''), href: '#/tag/' + encodeURIComponent(t) }, '#' + t, h('small', { text: n }))))] : null),
            h('div', { class: 'sidefoot' }, navBtn('trash', 'Trash', '#/trash', 'trash', trashed ? h('small', { class: 'badge', text: trashed }) : null), navBtn('settings', 'Settings', '#/settings', 'settings'),
                FB.cloud.mode === 'cloud' && FB.cloud.user ? h('button', { class: 'acct', onclick: (e) => acctMenu(e.currentTarget) }, h('span', { class: 'av', text: (FB.cloud.user.display || FB.cloud.user.username)[0].toUpperCase() }), h('span', { class: 'an' }, h('b', { text: FB.cloud.user.display || FB.cloud.user.username }), h('small', { text: '@' + FB.cloud.user.username })), ico('ellipsis')) : null,
                FB.cloud.pill(), UI.timerPill(), UI.trackPill ? UI.trackPill() : null));""")
        ns = side.querySelector(".sidescroll")
        if ns:
            ns.scrollTop = st
    def acctMenu(anchor):
        UI.menu(anchor, [{"label": "Account settings", "icon": "settings", "onclick": lambda: go("#/settings")}, {"label": "Sync now", "icon": "upload", "onclick": lambda: FB.cloud.syncNow(True)}, {"sep": True}, {"label": "Sign out", "icon": "x", "danger": True, "onclick": lambda: FB.cloud.signOut()}], {"right": True})
    def showCode(code):
        box = h("div", {"class": "recbox", "text": code})
        @arrow
        def _cb4pbr_21(close):
            @arrow
            def _cb4pbr_22():
                try:
                    navigator.clipboard.writeText(code)
                    UI.toast("Copied.")
                except Exception as e:
                    pass
            return [h("button", {"class": "btn", "onclick": _cb4pbr_22}, "Copy"), h("button", {"class": "btn pri", "text": "Done", "onclick": close})]
        UI.modal("Your new recovery code", h("div", {}, h("p", {"class": "mtext", "text": "Save this code somewhere safe. It replaces the old one and is shown only once."}), box), {"footer": _cb4pbr_21})
    def accountSection(sec, row):
        C = FB.cloud
        if C.mode != "cloud":
            return sec("Account", "You are using Flowbin without an account, so your workspace lives only in this browser.", h("div", {"class": "row gap wrap"}, h("a", {"class": "btn pri", "href": "https://flowbin.radii-office.com/app"}, "Sign in to sync across devices"), h("span", {"class": "muted sm", "text": "Your current workspace is brought into your account the first time you sign in on that site."})))
        u = C.user
        @arrow
        async def _cb4pbr_23(e):
            try:
                await C.account.rename(e.target.value)
                UI.toast("Name saved.")
                drawSide()
            except Exception as err:
                UI.toast(err.message, {"bad": True})
        nm = h("input", {"class": "inp", "value": u.display, "maxlength": 40, "aria-label": "Display name", "onchange": _cb4pbr_23})
        sess = h("div", {"class": "muted sm", "text": "Loading devices..."})
        @arrow
        def _cb4pbr_24(l):
            sess.textContent = (l.length + (" device is" if (l.length == 1) else " devices are")) + " signed in to this account."
        @arrow
        def _cb4pbr_25():
            sess.textContent = ""
        C.account.sessions().then(_cb4pbr_24).catch(_cb4pbr_25)
        @arrow
        async def _cb4pbr_26():
            pw = await UI.ask("Confirm your password", "Password", "", "Continue")
            if not pw:
                return
            try:
                showCode(await C.account.recovery(pw))
            except Exception as err:
                UI.toast(err.message, {"bad": True})
        @arrow
        async def _cb4pbr_27():
            await C.account.signOutOthers()
            UI.toast("Signed out everywhere else.")
            show()
        @arrow
        async def _cb4pbr_28():
            pw = await UI.ask("Delete your account", "Type your password to delete everything", "", "Delete forever")
            if not pw:
                return
            try:
                await C.account.remove(pw)
                location.href = location.pathname
            except Exception as err:
                UI.toast(err.message, {"bad": True})
        return sec("Account", ("Signed in as @" + u.username) + ". Your workspace syncs to your Flowbin account. Your AI key and AI chats stay on each device.", row("Display name", nm), row("Sync", h("div", {"class": "row gap"}, FB.cloud.pill(), h("button", {"class": "btn sm", "onclick": lambda: C.syncNow(True)}, "Sync now"))), row("Password", h("button", {"class": "btn sm", "onclick": lambda: passwordDialog()}, "Change password")), row("Recovery code", h("button", {"class": "btn sm", "onclick": _cb4pbr_26}, "Make a new recovery code"), "The old code stops working"), row("Devices", h("div", {"class": "row gap wrap"}, sess, h("button", {"class": "btn sm", "onclick": _cb4pbr_27}, "Sign out other devices"))), h("div", {"class": "row gap wrap"}, h("button", {"class": "btn", "onclick": lambda: C.signOut()}, "Sign out"), h("button", {"class": "btn danger", "onclick": _cb4pbr_28}, "Delete account")))
    def passwordDialog():
        cur = h("input", {"class": "inp", "type": "password", "placeholder": "Current password", "aria-label": "Current password", "autocomplete": "current-password"})
        n1 = h("input", {"class": "inp", "type": "password", "placeholder": "New password (8 or more characters)", "aria-label": "New password", "autocomplete": "new-password"})
        n2 = h("input", {"class": "inp", "type": "password", "placeholder": "Confirm new password", "aria-label": "Confirm new password", "autocomplete": "new-password"})
        @arrow
        def _cb4pbr_30(close):
            @arrow
            async def _cb4pbr_31():
                if n1.value != n2.value:
                    return UI.toast("The new passwords do not match.", {"bad": True})
                try:
                    await FB.cloud.account.password(cur.value, n1.value)
                    UI.toast("Password changed. Other devices were signed out.")
                    close()
                except Exception as err:
                    UI.toast(err.message, {"bad": True})
            return [h("button", {"class": "btn", "text": "Cancel", "onclick": close}), h("button", {"class": "btn pri", "text": "Change password", "onclick": _cb4pbr_31})]
        UI.modal("Change password", h("div", {"class": "form"}, cur, n1, n2), {"footer": _cb4pbr_30})
    # ---------- home ----------
    def taskRow(db, r):
        status = db.props.find(lambda p: p.name == "Status")
        due = db.props.find(lambda p: p.name == "Due")
        pri = db.props.find(lambda p: p.name == "Priority")
        done = r.cells[status.id] == "Done"
        d = r.cells[due.id]
        return h("div", {"class": "task" + (" done" if done else "")}, h("button", {"class": "lcheck" + (" on" if done else ""), "title": "Mark as to do" if done else "Mark done", "aria-label": ("Mark as to do: " if done else "Mark done: ") + FB.rowTitle(db, r), "onclick": lambda: FB.updateRow(db.id, r.id, {"Status": "To do" if done else "Done"})}, ico("check")), h("span", {"class": "ttitle", "text": FB.rowTitle(db, r)}), h("span", {"class": "tagc c-" + ("red" if (r.cells[pri.id] == "High") else ("orange" if (r.cells[pri.id] == "Medium") else "gray")), "text": r.cells[pri.id]}) if r.cells[pri.id] else None, h("span", {"class": "dchip" + (" late" if ((d < FB.today()) and (not done)) else ""), "text": UI.fmtDate(d)}) if d else None)
    def homeView():
        el = h("div", {"class": "screen home"})
        db = FB.ensureTasks()
        now = new Date()
        hr = now.getHours()
        greet = "Still up" if (hr < 5) else ("Good morning" if (hr < 12) else ("Good afternoon" if (hr < 18) else "Good evening"))
        quick = h("input", {"class": "quick", "placeholder": "Add a task, for example: Call Sam tomorrow", "aria-label": "Quick add a task"})
        @arrow
        def _cb4pbr_32():
            t = quick.value.trim()
            if not t:
                return
            m = regex("^(.*?)\\s+(today|tomorrow|next week|monday|tuesday|wednesday|thursday|friday|saturday|sunday|\\+\\d+[dw])$", "i").exec(t)
            FB.addRows(db.id, [{"Name": m[1], "Due": m[2]} if m else {"Name": t}])
            quick.value = ""
            UI.toast("Task added.")
        addTask = _cb4pbr_32
        @arrow
        def _cb4pbr_33(e):
            if e.key == "Enter":
                addTask()
        quick.addEventListener("keydown", _cb4pbr_33)
        open = FB.query(db.id, {"filters": [{"prop": "Status", "op": "is_not", "value": "Done"}], "sorts": [{"prop": "Due", "dir": "asc"}]})
        dueId = db.props.find(lambda p: p.name == "Due").id
        t0 = FB.today()
        wk = FB.parseDate("+7d")
        todayT = open.filter(lambda r: r.cells[dueId] and (r.cells[dueId] <= t0))
        weekT = open.filter(lambda r: (r.cells[dueId] > t0) and (r.cells[dueId] <= wk))
        someday = open.filter(lambda r: not r.cells[dueId])
        recent = Object.values(FB.pages()).filter(lambda p: (not p.trashed) and (p.kind != "tasks")).sort(lambda a, b: b.updated - a.updated).slice(0, 6)
        sec = lambda title, tasks, empty: h("section", {"class": "card"}, h("h3", {"text": title}), tasks.slice(0, 8).map(lambda r: taskRow(db, r)) if tasks.length else h("p", {"class": "muted sm", "text": empty}))
        @arrow
        def _cb4pbr_34():
            favs = Object.values(FB.pages()).filter(lambda p: p.favorite and (not p.trashed)).slice(0, 8)
            return h("div", {"class": "pinned"}, h("h3", {"text": "Pinned"}), h("div", {"class": "pgrid"}, favs.map(lambda p: h("a", {"class": "pintile", "href": "#/p/" + p.id}, h("span", {"class": "pc", "style": FB.coverStyle(p.cover) if p.cover else ""}), h("span", {"class": "pt"}, UI.pageIcon(p), h("b", {"text": p.title})))))) if favs.length else document.createComment("")
        @arrow
        def _cb4pbr_36(t):
            @arrow
            def _cb4pbr_37():
                p = t.make(None)
                if p.type == "page":
                    editing[p.id] = True
                go("#/p/" + p.id)
            return h("button", {"class": "tplb", "onclick": _cb4pbr_37}, ico(t.icon), t.name)
        el.append(h("div", {"class": "hero"}, h("h1", {"text": greet}), h("p", {"class": "muted", "text": ((now.toLocaleDateString(undefined, {"weekday": "long", "month": "long", "day": "numeric"}) + " · ") + open.length) + " open tasks"})), h("div", {"class": "quickrow"}, quick, h("button", {"class": "btn pri", "onclick": addTask}, ico("plus"), "Add")), _cb4pbr_34(), h("div", {"class": "cols"}, h("div", {"class": "col"}, sec("Today and overdue", todayT, "Nothing due. Enjoy the calm."), sec("This week", weekT, "Nothing coming up this week."), sec("No date", someday, "") if someday.length else None), h("div", {"class": "col"}, h("section", {"class": "card"}, h("h3", {"text": "Recent pages"}), recent.map(lambda p: h("a", {"class": "rpage", "href": "#/p/" + p.id}, UI.pageIcon(p), h("span", {"text": p.title}), h("small", {"text": UI.ago(p.updated)}))) if recent.length else h("p", {"class": "muted sm", "text": "No pages yet."})), h("section", {"class": "card"}, h("h3", {"text": "Workflows"}), FB.workflows().slice(0, 4).map(lambda w: h("a", {"class": "rpage", "href": "#/workflows"}, ico("workflow"), h("span", {"text": w.name}), h("small", {"text": "off" if (w.enabled == False) else FB.workflowsApi.triggerText(w.trigger)}))) if FB.workflows().length else h("p", {"class": "muted sm", "text": "No workflows yet. Ask the AI to build one."})), h("section", {"class": "card tpl"}, h("h3", {"text": "Start from a template"}), h("div", {"class": "tplgrid"}, FB.TEMPLATES.slice(0, 8).map(_cb4pbr_36))))))
        @arrow
        def _cb4pbr_38(k):
            if not el.isConnected:
                off()
                return
            if ["db-rows", "page-new", "page-edit", "page-trash", "workflow", "restore"].includes(k):
                clearTimeout(el._t)
                @arrow
                def _cb4pbr_39():
                    if el.isConnected and (route.v == "home"):
                        show()
                el._t = setTimeout(_cb4pbr_39, 80)
        off = FB.subscribe(_cb4pbr_38)
        return el
    # ---------- pages ----------
    SNIPS = [["Heading 1", "h1", "# ", "Big section title"], ["Heading 2", "h2", "## ", "Section title"], ["Heading 3", "h3", "### ", "Small title"], ["Bullet list", "list", "- ", "A simple list"], ["Numbered list", "list-ordered", "1. ", "Steps in order"], ["Checklist", "list-checks", "- [ ] \n", "Tick things off"], ["Quote", "quote", "> ", "A quote"], ["Divider", "minus", "\n::divider{gel|Section}\n", "A styled line with a title"], ["Page break", "file", "\n::pagebreak\n", "The next part starts a new page"], ["Table", "table", "| Column | Column | Column |\n|---|---|---|\n|  |  |  |\n", "Rows and columns"], ["Callout: note", "info", "::note Note\n\n::end\n", "A blue box"], ["Callout: tip", "lightbulb", "::tip Tip\n\n::end\n", "A green box"], ["Callout: warning", "alert-triangle", "::warning Careful\n\n::end\n", "An orange box"], ["Code block", "code", "```\n\n```\n", "Code with a fence"], ["Columns", "columns-3", "::columns 2\nLeft\n|||\nRight\n::end\n", "Side by side"], ["Accordion", "chevron-down", "::accordion\n@item Question\nAnswer\n::end\n", "Click to open"], ["Agenda", "clock", "::agenda\n- 09:00 Topic (10 min)\n::end\n", "Timed list"], ["Table of contents", "list", "::toc 3 Contents\n", "Links to headings"], ["Today's date", "calendar", "::date\n", "Writes today's date"], ["Link to a page", "link", "@@page", "Pick a page to link"], ["Embed a database", "table", "@@db", "Show a database here"]]
    def splitBody(body):
        out = []
        last = 0
        re = regex("^[ \\t]*::flowbin-db\\{([^}|]+)(?:\\|([^}]*))?\\}[ \\t]*$", "gm")
        let m
        js(r"""while ((m = re.exec(body))) { if (m.index > last) out.push({ t: body.slice(last, m.index) }); out.push({ db: m[1].trim(), view: m[2] }); last = m.index + m[0].length; }""")
        if last < body.length:
            out.push({"t": body.slice(last)})
        return out
    def renderBody(el, p):
        el.textContent = ""
        parts = splitBody(p.body or "")
        if (not parts.length) or (not (p.body or "").trim()):
            el.append(h("p", {"class": "muted placeholder", "text": "This page is empty. Click here (or press Ctrl+E) to write, or ask the AI."}))
            return
        for part in parts:
            if part.t != None:
                if not part.t.trim():
                    continue
                const seg = h("div", {"class": "kdseg kd-doc"})
                UI.kd(seg, part.t)
                el.append(seg)
            else:
                el.append(UI.dbView(part.db, {"embedded": True, "viewId": part.view}) if (FB.get(part.db) and (FB.get(part.db).type == "database")) else h("p", {"class": "muted", "text": "Database not found: " + part.db}))
        # ticking a checkbox saves the tick in the text
        ticks = [*el.querySelectorAll(".kdseg .kd-tick")]
        if ticks.length:
            const idx = []
            @arrow
            def _cb4pbr_40(l, i):
                if regex("^\\s*[-*+]\\s+\\[[ xX]\\]", "").test(l):
                    idx.push(i)
            (p.body or "").split("\n").forEach(_cb4pbr_40)
            if idx.length == ticks.length:
                @arrow
                def _cb4pbr_41(tk, n):
                    tk.style.cursor = "pointer"
                    @arrow
                    def _cb4pbr_42():
                        li = tk.closest("li")
                        on = tk.getAttribute("aria-checked") != "true"
                        tk.setAttribute("aria-checked", String(on))
                        li and li.classList.toggle("done", on)
                        ls = p.body.split("\n")
                        ls[idx[n]] = ls[idx[n]].replace(regex("\\[[ xX]\\]", ""), "[x]" if on else "[ ]")
                        p.body = ls.join("\n")
                        p.updated = Date.now()
                        FB.changed("quiet")
                    tk.addEventListener("click", _cb4pbr_42)
                ticks.forEach(_cb4pbr_41)
    def pageView():
        pid = route.id
        real0 = FB.get(pid)
        # the page object can be replaced when someone else changes it, so handlers always reach the CURRENT one
        @arrow
        def _cb4pbr_43(t, k, v):
            (FB.get(pid) or t)[k] = v
            return True
        p = new Proxy(real0, {"get": lambda t, k: (FB.get(pid) or t)[k], "set": _cb4pbr_43})
        el = h("div", {"class": "screen page" + (" isdb" if (p.type == "database") else "")})
        ro = FB.cloud.readOnly()
        trail = FB.pathOf(p.id)
        isEdit = (((not (not editing[p.id])) and (p.type == "page")) and (not ro)) and (not p.locked)
        title = h("input", {"class": "ptitle", "value": p.title, "placeholder": "Untitled", "aria-label": "Page title", "readonly": p.trashed or None})
        @arrow
        def _cb4pbr_44():
            p.title = title.value or "Untitled"
            p.updated = Date.now()
            FB.changed("quiet")
        title.addEventListener("input", _cb4pbr_44)
        @arrow
        def _cb4pbr_45():
            drawSide()
            document.title = p.title + " · Flowbin"
        title.addEventListener("change", _cb4pbr_45)
        @arrow
        def _cb4pbr_46(e):
            if e.key == "Enter":
                e.preventDefault()
                if p.type == "page":
                    editing[p.id] = True
                    show()
                    @arrow
                    def _cb4pbr_47():
                        t = main.querySelector(".editor")
                        t and t.focus()
                    setTimeout(_cb4pbr_47, 50)
                else:
                    title.blur()
        title.addEventListener("keydown", _cb4pbr_46)
        iconBtn = h("button", {"class": "bigicon", "title": "Change the icon", "aria-label": "Change the icon", "onclick": lambda e: UI.menu(e.currentTarget, [{"label": "Remove icon", "icon": "x", "onclick": lambda: FB.updatePage(p.id, {"icon": ""})}].concat(UI.PAGE_ICONS.map(lambda n: {"label": n, "icon": n, "onclick": lambda: FB.updatePage(p.id, {"icon": n})})))}, UI.pageIcon(p, "big"))
        @arrow
        def _cb4pbr_48():
            FB.restorePage(p.id)
            show()
        @arrow
        def _cb4pbr_49():
            if isEdit:
                del editing[p.id]
            else:
                editing[p.id] = True
            show()
        @arrow
        def _cb4pbr_50():
            FB.updatePage(p.id, {"favorite": not p.favorite})
            show()
        bar = h("div", {"class": "pbar"}, h("nav", {"class": "crumbs", "aria-label": "Breadcrumb"}, trail.map(lambda t, i: [h("span", {"class": "cs", "text": "/"}) if i else None, h("a", {"href": "#/p/" + t.id, "text": t.title})])), h("span", {"class": "grow"}), UI.faces(p.id), h("span", {"class": "tagc c-gray", "text": "View only"}) if ro else None, h("button", {"class": "btn sm pri", "onclick": _cb4pbr_48}, "Restore") if p.trashed else [h("button", {"class": "btn sm" + (" pri" if isEdit else ""), "onclick": _cb4pbr_49}, ico("check" if isEdit else "pencil"), "Done" if isEdit else "Edit") if (((p.type == "page") and (not ro)) and (not p.locked)) else None, UI.reviewButton(p, lambda: show()) if UI.reviewButton else None, h("button", {"class": "ibtn", "title": "Remove from favorites" if p.favorite else "Add to favorites", "aria-label": "Favorite", "onclick": _cb4pbr_50}, ico("star", "filled" if p.favorite else "")), h("button", {"class": "ibtn", "title": "More", "aria-label": "More", "onclick": lambda e: pageMenu(e.currentTarget, p)}, ico("ellipsis"))])
        el.append(bar)
        if p.cover:
            el.append(h("div", {"class": "pcover", "style": FB.coverStyle(p.cover)}))
        el.append(h("div", {"class": "phead"}, iconBtn, title))
        if (p.type == "page") or (p.type == "database"):
            el.append(UI.tagBar(p))
        if UI.reviewBar and p.review:
            el.append(UI.reviewBar(p, lambda: show()))
        if UI.dailyBar and (p.type == "page"):
            const db = UI.dailyBar(p)
            if db:
                el.append(db)
        if UI.verifyBar:
            const vb = UI.verifyBar(p, lambda: show())
            if vb:
                el.append(vb)
        if p.locked:
            el.append(h("div", {"class": "lockbar"}, ico("lock"), "This page is locked. Unlock it from the ... menu to edit."))
        if p.view and p.view.wide:
            el.classList.add("wide")
        if p.view and p.view.font:
            el.classList.add("font-" + p.view.font)
        if p.type == "database":
            el.append(UI.dbView(p.id, {}))
            const note = h("textarea", {"class": "dbnote", "rows": 2, "placeholder": "Add a description (Keydown works)...", "aria-label": "Description"})
            note.value = p.body or ""
            @arrow
            def _cb4pbr_51():
                p.body = note.value
                p.updated = Date.now()
                FB.changed("quiet")
            note.addEventListener("input", _cb4pbr_51)
            el.insertBefore(note, el.querySelector(".dbblock"))
        elif p.type == "design":
            el.append(UI.designPage(p))
        else:
            const body = h("div", {"class": "pbody"})
            if isEdit:
                body.append(editor(p))
            else:
                renderBody(body, p)
                @arrow
                def _cb4pbr_52(e):
                    if e.target.closest("a,input,button,.dbblock,select"):
                        return
                    if p.trashed:
                        return
                    editing[p.id] = True
                    show()
                body.addEventListener("dblclick", _cb4pbr_52)
                @arrow
                def _cb4pbr_53(e):
                    if e.target.closest(".placeholder"):
                        editing[p.id] = True
                        show()
                body.addEventListener("click", _cb4pbr_53)
            if p.view and p.view.outline:
                const wrapOl = h("div", {"class": "withol"}, body, UI.outline(p, body))
                el.append(wrapOl)
            else:
                el.append(body)
            const kids = FB.children(p.id)
            const back = FB.backlinks(p.id)
            if kids.length:
                el.append(h("section", {"class": "extra"}, h("h4", {"text": "Pages inside"}), h("div", {"class": "chips"}, kids.map(lambda k: h("a", {"class": "pchip", "href": "#/p/" + k.id}, UI.pageIcon(k), k.title)))))
            if back.length:
                el.append(h("section", {"class": "extra"}, h("h4", {"text": "Linked from"}), h("div", {"class": "chips"}, back.map(lambda k: h("a", {"class": "pchip", "href": "#/p/" + k.id}, UI.pageIcon(k), k.title)))))
        if ((p.type == "page") or (p.type == "design")) and ((FB.cloud.mode == "cloud") or FB.commentsOf(p.id).length):
            el.append(UI.commentsPanel(p.id))
        el.append(h("p", {"class": "muted sm stamp", "text": ((((((FB.pageStats(p).words + " words · ") + FB.pageStats(p).minutes) + " min read · ") if (p.type == "page") else "") + "Edited ") + UI.ago(p.updated)) + (" · made by the AI" if (p.by == "ai") else (" · made by an agent" if (p.by == "agent") else ""))}))
        @arrow
        def _cb4pbr_54(k, info):
            if not el.isConnected:
                off()
                return
            if ((k == "restore") or (((k == "page-edit") and (info == p.id)) and (not el.contains(document.activeElement)))) or ((k == "page-trash") and (info == p.id)):
                clearTimeout(el._t)
                @arrow
                def _cb4pbr_55():
                    if (el.isConnected and (route.v == "page")) and (route.id == p.id):
                        if not FB.get(p.id):
                            go("#/")
                        else:
                            show()
                el._t = setTimeout(_cb4pbr_55, 60)
        off = FB.subscribe(_cb4pbr_54)
        return el
    def pageMenu(anchor, p):
        @arrow
        def _cb4pbr_56():
            r = FB.writeFile(p.title.replace(regex("[^\\w .-]+", "g"), "") + (".csv" if (p.type == "database") else ".kd"), FB.toCSV(p) if (p.type == "database") else ((("# " + p.title) + "\n\n") + p.body))
            UI.toast(("Saved " + r.file.name) + " in Files.")
        @arrow
        def _cb4pbr_57():
            n = FB.duplicate(p.id)
            if n:
                go("#/p/" + n.id)
        @arrow
        def _cb4pbr_58():
            try:
                navigator.clipboard.writeText(((location.origin + location.pathname) + "#/p/") + p.id)
                UI.toast("Link copied.")
            except Exception as e:
                UI.toast("Could not copy.", {"bad": True})
        @arrow
        def _cb4pbr_59():
            FB.trashPage(p.id)
            UI.toast("Moved to the Trash.", {"action": ["Undo", lambda: FB.restorePage(p.id)]})
            go("#/")
        UI.menu(anchor, [{"label": "Export as .kd", "icon": "download", "onclick": lambda: UI.saveToDisk(p.title.replace(regex("[^\\w .-]+", "g"), "") + (".csv" if (p.type == "database") else ".kd"), FB.toCSV(p) if (p.type == "database") else ((("# " + p.title) + "\n\n") + p.body), "text/csv" if (p.type == "database") else "text/plain")}, {"label": "Save a copy in Files", "icon": "file", "onclick": _cb4pbr_56}, {"label": "Duplicate", "icon": "copy", "onclick": _cb4pbr_57}, {"label": "Copy link", "icon": "link", "onclick": _cb4pbr_58}].concat(UI.extraPageMenu(p, show)).concat([{"sep": True}, {"label": "Move to Trash", "icon": "trash", "danger": True, "onclick": _cb4pbr_59}]), {"right": True})
    # ---------- the page editor (Keydown source with a toolbar and a slash menu) ----------
    def editor(p):
        ta = h("textarea", {"class": "editor", "aria-label": "Page text (Keydown)", "spellcheck": "true", "placeholder": "Start writing... type / for blocks, [[ to link a page."})
        hlw = FB.kdUI.highlight(ta)
        ta.value = p.body or ""
        kt = FB.kdUI.toolbar(ta, {"blockItems": lambda: SNIPS.filter(lambda s: not regex("^(Heading|Bullet|Numbered|Quote|Checklist)", "").test(s[0])).map(lambda s: {"label": s[0], "icon": s[1], "sub": s[3], "onclick": lambda: applySnip(s)}), "extra": lambda ins: [h("i", {"class": "vsep"}), h("button", {"class": "btn sm", "title": "Link to a page  [[Page]]", "onmousedown": lambda e: e.preventDefault(), "onclick": lambda: applySnip(SNIPS.find(lambda s: s[2] == "@@page"))}, ico("link"), "Page"), h("button", {"class": "btn sm", "title": "Embed a database view", "onmousedown": lambda e: e.preventDefault(), "onclick": lambda: applySnip(SNIPS.find(lambda s: s[2] == "@@db"))}, ico("table"), "Database")]})
        tools = kt.tools
        wrap = kt.wrap
        insert = kt.insert
        linePrefix = kt.linePrefix
        slash = None
        @arrow
        def _cb4pbr_60():
            if slash:
                slash.el.remove()
                slash = None
        closeSlash = _cb4pbr_60
        def applySnip(s, fromSlash):
            if fromSlash:
                const e = ta.selectionStart
                ta.setRangeText("", fromSlash, e, "end")
            if s[2] == "@@page":
                const pages = Object.values(FB.pages()).filter(lambda x: (not x.trashed) and (x.id != p.id))
                UI.menu(tools, pages.slice(0, 40).map(lambda x: {"label": x.title, "icon": "table" if (x.type == "database") else "file", "onclick": lambda: insert(("[[" + x.title) + "]]")}))
            elif s[2] == "@@db":
                UI.embedDialog(lambda txt: insert(txt))
            else:
                insert(s[2])
        @arrow
        def _cb4pbr_61():
            pos = ta.selectionStart
            ls = ta.value.lastIndexOf("\n", pos - 1) + 1
            line = ta.value.slice(ls, pos)
            m = regex("(^|\\s)\\/([\\w ]*)$", "").exec(line)
            if not m:
                closeSlash()
                return
            q = m[2].toLowerCase()
            start = (pos - m[2].length) - 1
            items = SNIPS.filter(lambda s: s[0].toLowerCase().includes(q)).slice(0, 8)
            if not items.length:
                closeSlash()
                return
            if not slash:
                slash = {"el": h("div", {"class": "menu slash", "role": "listbox"}), "i": 0}
                document.body.append(slash.el)
            slash.items = items
            slash.start = start
            slash.i = Math.min(slash.i, items.length - 1)
            slash.el.textContent = ""
            @arrow
            def _cb4pbr_63(s, i):
                @arrow
                def _cb4pbr_64(e):
                    e.preventDefault()
                    closeSlashApply(i)
                return slash.el.append(h("button", {"class": "mitem" + (" on" if (i == slash.i) else ""), "role": "option", "onmousedown": _cb4pbr_64}, ico(s[1]), h("span", {"text": s[0]}), h("small", {"text": s[3]})))
            items.forEach(_cb4pbr_63)
            rect = caretRect(ta)
            UI.place(slash.el, {"x": rect.x, "y": rect.y}, {})
        slashUpdate = _cb4pbr_61
        @arrow
        def _cb4pbr_65(i):
            s = slash.items[i]
            st = slash.start
            closeSlash()
            applySnip(s, st)
        closeSlashApply = _cb4pbr_65
        @arrow
        def _cb4pbr_66():
            p.body = ta.value
            p.updated = Date.now()
            FB.changed("quiet")
            slashUpdate()
        ta.addEventListener("input", _cb4pbr_66)
        @arrow
        def _cb4pbr_67(e):
            if slash:
                if e.key == "ArrowDown":
                    e.preventDefault()
                    slash.i = (slash.i + 1) % slash.items.length
                    slashUpdate()
                    return
                if e.key == "ArrowUp":
                    e.preventDefault()
                    slash.i = ((slash.i + slash.items.length) - 1) % slash.items.length
                    slashUpdate()
                    return
                if (e.key == "Enter") or (e.key == "Tab"):
                    e.preventDefault()
                    closeSlashApply(slash.i)
                    return
                if e.key == "Escape":
                    e.preventDefault()
                    closeSlash()
                    return
            if (e.ctrlKey or e.metaKey) and (e.key.toLowerCase() == "b"):
                e.preventDefault()
                wrap("**", "**")
            if (e.ctrlKey or e.metaKey) and (e.key.toLowerCase() == "i"):
                e.preventDefault()
                wrap("*", "*")
            if (e.key == "Enter") and (not e.shiftKey):
                # keep list markers going
                const pos = ta.selectionStart
                const ls = ta.value.lastIndexOf("\n", pos - 1) + 1
                const line = ta.value.slice(ls, pos)
                const m = regex("^(\\s*)([-*]\\s\\[[ x]\\]\\s|[-*]\\s|\\d+\\.\\s)(.*)$", "").exec(line)
                if m:
                    e.preventDefault()
                    if not m[3].trim():
                        ta.setRangeText("", ls, pos, "end")
                    else:
                        let mark = m[2]
                        const n = regex("^(\\d+)\\.", "").exec(mark)
                        if n:
                            mark = (parseInt(n[1], 10) + 1) + ". "
                        mark = mark.replace("[x]", "[ ]")
                        ta.setRangeText(("\n" + m[1]) + mark, pos, ta.selectionEnd, "end")
                    ta.dispatchEvent(new Event("input"))
            if e.key == "Tab":
                e.preventDefault()
                insert("    ")
        ta.addEventListener("keydown", _cb4pbr_67)
        @arrow
        def _cb4pbr_68():
            setTimeout(closeSlash, 150)
            FB.cloud.setEditing(False)
        ta.addEventListener("blur", _cb4pbr_68)
        ta.addEventListener("focus", lambda: FB.cloud.setEditing(True))
        # someone else (or an agent) changed this page while it is open here: their change is merged into the text and the caret stays put
        @arrow
        def _cb4pbr_69(k, info):
            if not ta.isConnected:
                offRemote()
                return
            if (k != "remote-page") or (info != p.id):
                return
            nv = p.body or ""
            if nv == ta.value:
                return
            s0 = ta.selectionStart
            e0 = ta.selectionEnd
            old = ta.value
            pre = 0
            while ((pre < old.length) and (pre < nv.length)) and (old[pre] == nv[pre]):
                pre += 1
            suf = 0
            while ((suf < (old.length - pre)) and (suf < (nv.length - pre))) and (old[(old.length - 1) - suf] == nv[(nv.length - 1) - suf]):
                suf += 1
            shift = lambda pos: pos if (pos <= pre) else ((pos + (nv.length - old.length)) if (pos >= (old.length - suf)) else pre)
            ta.value = nv
            ta.setSelectionRange(shift(s0), shift(e0))
            ta.style.height = "auto"
            ta.style.height = Math.max(320, ta.scrollHeight + 4) + "px"
        offRemote = FB.subscribe(_cb4pbr_69)
        @arrow
        def _cb4pbr_70():
            ta.style.height = "auto"
            ta.style.height = Math.max(320, ta.scrollHeight + 4) + "px"
        autosize = _cb4pbr_70
        ta.addEventListener("input", autosize)
        @arrow
        def _cb4pbr_71():
            autosize()
            if not p.body:
                ta.focus()
        setTimeout(_cb4pbr_71, 30)
        return h("div", {"class": "editwrap"}, tools, hlw)
    # where the caret is on screen (a hidden mirror copy of the textarea)
    def caretRect(ta):
        r = ta.getBoundingClientRect()
        cs = getComputedStyle(ta)
        d = h("div")
        props = ["fontFamily", "fontSize", "fontWeight", "lineHeight", "letterSpacing", "padding", "borderWidth", "whiteSpace", "wordBreak", "boxSizing", "width"]
        d.style.cssText = "position:absolute;visibility:hidden;white-space:pre-wrap;word-wrap:break-word;top:0;left:-9999px;"
        @arrow
        def _cb4pbr_72(k):
            d.style[k] = cs[k]
        props.forEach(_cb4pbr_72)
        d.style.whiteSpace = "pre-wrap"
        d.textContent = ta.value.slice(0, ta.selectionStart)
        sp = h("span", {"text": "."})
        d.append(sp)
        document.body.append(d)
        x = (r.left + sp.offsetLeft) - ta.scrollLeft
        y = ((r.top + sp.offsetTop) - ta.scrollTop) + (parseFloat(cs.lineHeight) or 22)
        d.remove()
        return {"x": x, "y": y}
    # ---------- files ----------
    def fileEditor(f):
        ta = h("textarea", {"class": "filein", "spellcheck": "false", "aria-label": "File contents"})
        isKd = ["kd", "kn"].includes(FB.extOf(f.name))
        hlw = FB.kdUI.highlight(ta, "kdfile") if isKd else None
        ta.value = f.content
        @arrow
        def _cb4pbr_76():
            @arrow
            def _cb4pbr_78(s):
                @arrow
                def _cb4pbr_79():
                    ta.focus()
                    ta.setRangeText(s[2], ta.selectionStart, ta.selectionEnd, "end")
                    ta.dispatchEvent(new Event("input"))
                return {"label": s[0], "icon": s[1], "sub": s[3], "onclick": _cb4pbr_79}
            return SNIPS.filter(lambda s: (not regex("^(Heading|Bullet|Numbered|Quote|Checklist)", "").test(s[0])) and (not s[2].startsWith("@@"))).map(_cb4pbr_78)
        kt = FB.kdUI.toolbar(ta, {"blockItems": _cb4pbr_76}) if isKd else None
        prev = h("div", {"class": "kdseg kd-doc fileprev", "style": "display:none"})
        showP = False
        isDoc = ["kd", "md", "txt"].includes(FB.extOf(f.name))
        @arrow
        def _cb4pbr_84(close):
            @arrow
            async def _cb4pbr_85():
                if await UI.confirm(("Delete " + f.name) + "?", "This file will be removed from Files.", "Delete", True):
                    FB.deleteFile(f.id)
                    close()
            @arrow
            def _cb4pbr_86(e):
                showP = not showP
                (hlw or ta).style.display = "none" if showP else ""
                if kt:
                    kt.tools.style.display = "none" if showP else ""
                prev.style.display = "" if showP else "none"
                if showP:
                    UI.kd(prev, ta.value)
                e.currentTarget.lastChild.textContent = "Edit" if showP else "Preview"
            @arrow
            def _cb4pbr_87():
                p = FB.fromCSV(f.name.replace(regex("\\.[^.]+$", ""), ""), ta.value, None) if (FB.extOf(f.name) == "csv") else FB.createPage({"title": f.name.replace(regex("^.*\\/", ""), "").replace(regex("\\.[^.]+$", ""), ""), "body": ta.value})
                close()
                go("#/p/" + p.id)
            @arrow
            def _cb4pbr_88():
                FB.writeFile(f.name, ta.value)
                UI.toast("Saved.")
                close()
            return [h("button", {"class": "btn danger", "onclick": _cb4pbr_85}, ico("trash")), h("span", {"class": "grow"}), h("button", {"class": "btn", "onclick": _cb4pbr_86}, ico("eye"), h("span", {"text": "Preview"})) if isDoc else None, h("button", {"class": "btn", "onclick": _cb4pbr_87}, ico("file-plus"), "Open as page"), h("button", {"class": "btn", "onclick": lambda: UI.saveToDisk(f.name, ta.value, f.mime)}, ico("download"), "Save to computer"), h("button", {"class": "btn pri", "onclick": _cb4pbr_88}, "Save")]
        UI.modal(f.name, h("div", {"class": "fileed"}, kt.tools if kt else None, hlw or ta, prev), {"wide": True, "footer": _cb4pbr_84})
    def filesView():
        el = h("div", {"class": "screen files"})
        @arrow
        def _cb4pbr_89():
            el.textContent = ""
            files = FB.listFiles()
            @arrow
            async def _cb4pbr_90(e):
                for f in e.target.files:
                    try:
                        const t = await f.text()
                        if regex("\\.flowbin$", "i").test(f.name):
                            FB.importWorkspace(t, True)
                            UI.toast("Imported the workspace.")
                        else:
                            FB.writeFile(f.name, t)
                    except Exception as err:
                        UI.toast("Could not read " + f.name, {"bad": True})
            up = h("input", {"type": "file", "multiple": True, "style": "display:none", "onchange": _cb4pbr_90})
            @arrow
            async def _cb4pbr_91():
                n = await UI.ask("New file", "File name, like notes.kd", "untitled.kd", "Create")
                if n and n.trim():
                    const r = FB.writeFile(n.trim(), "")
                    fileEditor(r.file)
            el.append(h("div", {"class": "scrhead"}, h("div", {}, h("h1", {"text": "Files"}), h("p", {"class": "muted", "text": "Everything you or the AI write to a file lives here: .kd, .md, .csv, .json, .html and more. Download anything to your computer."})), h("div", {"class": "row gap"}, up, h("button", {"class": "btn", "onclick": lambda: up.click()}, ico("upload"), "Upload"), h("button", {"class": "btn pri", "onclick": _cb4pbr_91}, ico("plus"), "New file"))))
            if not files.length:
                el.append(h("div", {"class": "empty"}, h("img", {"class": "bunmark", "src": "brand/assets/bun-orange.svg", "width": 84, "height": 69, "alt": "Bun"}), h("p", {"text": "No files yet."}), h("p", {"class": "muted", "text": "Ask the AI: \"Write a project brief as a .kd file\"."})))
            else:
                @arrow
                def _cb4pbr_93(f):
                    @arrow
                    async def _cb4pbr_94():
                        if await UI.confirm(("Delete " + f.name) + "?", "This file will be removed.", "Delete", True):
                            FB.deleteFile(f.id)
                    return h("div", {"class": "frow"}, h("button", {"class": "fname", "onclick": lambda: fileEditor(f)}, ico("table" if f.name.endsWith(".csv") else "file"), h("span", {"text": f.name})), h("span", {"class": "muted sm", "text": "by the AI" if (f.by == "ai") else ""}), h("span", {"class": "muted sm", "text": ((f.content.length / 1024).toFixed(1) + " KB") if (f.content.length > 1024) else (f.content.length + " B")}), h("span", {"class": "muted sm", "text": UI.ago(f.updated)}), h("button", {"class": "ibtn", "title": "Save to computer", "aria-label": ("Save " + f.name) + " to computer", "onclick": lambda: UI.saveToDisk(f.name, f.content, f.mime)}, ico("download")), h("button", {"class": "ibtn", "title": "Delete", "aria-label": "Delete " + f.name, "onclick": _cb4pbr_94}, ico("trash")))
                el.append(h("div", {"class": "ftable"}, files.map(_cb4pbr_93)))
        draw = _cb4pbr_89
        draw()
        @arrow
        def _cb4pbr_95(k):
            if not el.isConnected:
                if el._s:
                    off()
                return
            el._s = True
            if (k == "file") or (k == "restore"):
                draw()
        off = FB.subscribe(_cb4pbr_95)
        return el
    def trashView():
        el = h("div", {"class": "screen"})
        t = Object.values(FB.pages()).filter(lambda p: p.trashed and (not ((p.parent and FB.get(p.parent)) and FB.get(p.parent).trashed)))
        @arrow
        async def _cb4pbr_96():
            if await UI.confirm("Empty the Trash?", "These pages will be gone for good.", "Empty Trash", True):
                FB.emptyTrash()
                show()
        el.append(h("div", {"class": "scrhead"}, h("div", {}, h("h1", {"text": "Trash"}), h("p", {"class": "muted", "text": "Deleted pages wait here until you empty the Trash."})), h("button", {"class": "btn danger", "onclick": _cb4pbr_96}, ico("trash"), "Empty Trash") if t.length else None))
        if not t.length:
            el.append(h("div", {"class": "empty"}, h("img", {"class": "bunmark", "src": "brand/assets/bun-orange.svg", "width": 84, "height": 69, "alt": "Bun"}), h("p", {"text": "The Trash is empty."})))
        else:
            @arrow
            def _cb4pbr_99(p):
                @arrow
                def _cb4pbr_100():
                    FB.restorePage(p.id)
                    show()
                @arrow
                async def _cb4pbr_101():
                    if await UI.confirm(("Delete \"" + p.title) + "\" forever?", "This cannot be undone.", "Delete", True):
                        FB.deleteForever(p.id)
                        show()
                return h("div", {"class": "frow"}, h("a", {"class": "fname", "href": "#/p/" + p.id}, UI.pageIcon(p), h("span", {"text": p.title})), h("span", {"class": "muted sm", "text": UI.ago(p.trashedAt or p.updated)}), h("button", {"class": "btn sm", "onclick": _cb4pbr_100}, "Restore"), h("button", {"class": "btn sm danger", "onclick": _cb4pbr_101}, ico("trash")))
            el.append(h("div", {"class": "ftable"}, t.map(_cb4pbr_99)))
        return el
    # ---------- settings ----------
    mq = root.matchMedia("(prefers-color-scheme: light)") if root.matchMedia else None
    def applyTheme():
        pref = localStorage.getItem("flowbin_theme") or "dark"
        t = ("light" if (mq and mq.matches) else "dark") if (pref == "system") else pref
        document.documentElement.dataset.theme = t
        if UI.kdTheme:
            UI.kdTheme(t == "dark")
        m = document.querySelector("meta[name=\"theme-color\"]")
        if m:
            m.setAttribute("content", "#ffffff" if (t == "light") else "#050505")
    if mq and mq.addEventListener:
        @arrow
        def _cb4pbr_102():
            if localStorage.getItem("flowbin_theme") == "system":
                applyTheme()
        mq.addEventListener("change", _cb4pbr_102)
    def settingsView():
        el = h("div", {"class": "screen settings"})
        sec = lambda title, desc, *kids: h("section", {"class": "card setc"}, h("h3", {"text": title}), h("p", {"class": "muted sm", "text": desc}) if desc else None, *kids)
        row = lambda label, ctl, note: h("label", {"class": "srow"}, h("span", {}, h("b", {"text": label}), h("small", {"class": "muted", "text": note}) if note else None), ctl)
        theme = localStorage.getItem("flowbin_theme") or "dark"
        @arrow
        def _cb4pbr_103():
            try:
                return (localStorage.getItem("flowbin_workspace_v1") or "").length
            except Exception as e:
                return 0
        usage = _cb4pbr_103()
        js(r"""el.append(h('div', { class: 'scrhead' }, h('div', {}, h('h1', { text: 'Settings' }))),
            accountSection(sec, row),
            sec('Reminders', 'Flowbin reminds you about tasks that are due while it is open (after 9:00 each day).', row('Desktop notifications', h('button', { class: 'btn sm', onclick: () => FB.reminders.ask() }, 'Turn on notifications'), (root.Notification ? 'Currently: ' + Notification.permission : 'Not supported here'))),
            sec('Appearance', '', row('Theme', h('select', { class: 'sel', onchange: (e) => { localStorage.setItem('flowbin_theme', e.target.value); applyTheme(); } }, [['dark', 'Dark'], ['light', 'Light'], ['system', 'Match my device']].map(([k, n]) => h('option', { value: k, selected: theme === k, text: n }))))),
            sec('Plugins', 'Plugins add commands and features to Flowbin. They are code that runs in this page, so only install ones you trust.', h('div', { class: 'row gap wrap' }, h('button', { class: 'btn', onclick: () => root.RadiiPlugins && RadiiPlugins.openManager('flowbin') }, ico('settings'), 'Manage plugins'))),
            sec('Your data', 'Everything is saved in this browser (' + (usage / 1024).toFixed(0) + ' KB used). Export a backup now and then.',
                h('div', { class: 'row gap wrap' }, h('button', { class: 'btn', onclick: () => UI.saveToDisk('workspace-' + FB.today() + '.flowbin', FB.exportWorkspace(), 'application/json') }, ico('download'), 'Export workspace (.flowbin)'),
                    h('button', { class: 'btn', onclick: () => UI.exportZip() }, ico('download'), 'Export as ZIP (pages, CSV, files)'), h('button', { class: 'btn', onclick: () => UI.importDialog(null) }, ico('upload'), 'Import files'),
                    h('button', { class: 'btn', onclick: () => { const i = h('input', { type: 'file', accept: '.flowbin,.json', onchange: async (e) => { try { const t = await e.target.files[0].text(); const merge = await UI.confirm('Import workspace', 'Add it to what you have (OK), or cancel to keep things as they are.', 'Add to my workspace'); if (merge) { FB.importWorkspace(t, true); UI.toast('Imported.'); show(); } } catch (err) { UI.toast(err.message, { bad: true }); } } }); i.click(); } }, ico('upload'), 'Import'),
                    h('button', { class: 'btn danger', onclick: async () => { if (await UI.confirm('Erase everything?', 'All pages, databases, files, workflows and chats in this browser will be deleted. Export a backup first.', 'Erase everything', true)) { FB.reset(); go('#/'); } } }, ico('trash'), 'Erase everything'))),
            sec('Keyboard', '', h('dl', { class: 'keys' }, [['Ctrl K', 'Search and commands'], ['Ctrl J', 'Open or close the AI'], ['Ctrl E', 'Edit or finish editing a page'], ['Ctrl Alt N', 'New page'], ['Ctrl Shift T', 'Quick add a task'], ['/', 'Block menu while writing']].map(([k, d]) => [h('dt', {}, h('kbd', { text: k })), h('dd', { text: d })]))),
            sec('About', '', h('p', { class: 'muted sm' }, 'Flowbin is part of Radii Office and is free software (Unlicense and CC0). Froggy, the Flowbin mascot, is licensed under CC0 (see the brand kit at /flowbin/brand/). Icons are from Vadivam (MIT). Pages are Keydown documents, files are plain text, and databases export as CSV.')));""")
        return el
    # ---------- search / command palette ----------
    def _cb4pbr_105(initial):
        inp = h("input", {"class": "palin", "placeholder": "Search pages, rows and files, or type a command...", "aria-label": "Search", "value": initial or ""})
        res = h("div", {"class": "palres", "role": "listbox"})
        items = []
        sel = 0
        @arrow
        def _cb4pbr_106():
            p = FB.createPage({})
            editing[p.id] = True
            go("#/p/" + p.id)
        @arrow
        def _cb4pbr_107():
            d = FB.createDatabase({"title": "Untitled database", "properties": [{"name": "Status", "type": "status"}, {"name": "Date", "type": "date"}]})
            go("#/p/" + d.id)
        @arrow
        def _cb4pbr_108():
            r = FB.pageRoute()
            if r and (FB.get(r).type == "page"):
                UI.present(FB.get(r))
            else:
                UI.toast("Open a page first.", {"bad": True})
        @arrow
        def _cb4pbr_109():
            localStorage.setItem("flowbin_theme", "light" if (document.documentElement.dataset.theme == "dark") else "dark")
            applyTheme()
        cmds = [["file-plus", "New page", _cb4pbr_106], ["table", "New database", _cb4pbr_107], ["list-checks", "Quick add a task", lambda: quickTask()], ["workflow", "Workflows", lambda: go("#/workflows")], ["folder", "Files", lambda: go("#/files")], ["settings", "Settings", lambda: go("#/settings")], ["home", "Overview", lambda: go("#/")], ["trash", "Trash", lambda: go("#/trash")], ["git-branch", "Graph of pages", lambda: go("#/graph")], ["layout-grid", "Browse templates", lambda: UI.templateGallery(None)], ["upload", "Import files", lambda: UI.importDialog(None)], ["download", "Export everything as ZIP", lambda: UI.exportZip()], ["clock", "Focus timer", lambda: UI.focusTimer()], ["expand", "Focus mode (just the page)", lambda: UI.focusMode()], ["play", "Present this page as slides", _cb4pbr_108], ["sun", "Switch theme (dark and light)", _cb4pbr_109], ["info", "Keyboard shortcuts", lambda: UI.shortcuts()]]
        if root.RadiiPlugins:
            RadiiPlugins.commands("flowbin").forEach(lambda c: cmds.push(["settings", c.label, lambda: RadiiPlugins.runCommand("flowbin", c.id)]))
        m = UI.modal("Search", h("div", {}, inp, res), {"nofocus": False})
        m.box.classList.add("palette")
        @arrow
        def _cb4pbr_110():
            q = inp.value.trim()
            items = []
            if q and regex("^#\\S+$", "").test(q):
                const tg = q.slice(1).toLowerCase()
                Object.values(FB.pages()).filter(lambda x: (not x.trashed) and (x.tags or []).some(lambda t2: t2.startsWith(tg))).slice(0, 12).forEach(lambda x: items.push({"icon": "table" if (x.type == "database") else "file", "text": x.title, "sub": "#" + (x.tags or []).join(" #"), "run": lambda: go("#/p/" + x.id)}))
            elif q:
                let qq = q
                let only = ""
                const tm = regex("\\btype:(page|database|file|row)\\b", "i").exec(qq)
                if tm:
                    only = tm[1].toLowerCase()
                    qq = qq.replace(tm[0], "").trim()
                @arrow
                def _cb4pbr_112(r):
                    @arrow
                    def _cb4pbr_113():
                        go("#/files") if (r.kind == "file") else (go("#/p/" + r.db) if (r.kind == "row") else go("#/p/" + r.id))
                    return items.push({"icon": "table" if (r.kind == "row") else ("file" if (r.kind == "file") else ("table" if (r.kind == "database") else "file")), "text": r.title, "sub": ("row in " + r.in) if (r.kind == "row") else (r.snippet or r.kind), "run": _cb4pbr_113})
                FB.search(qq or " ", 30).filter(lambda r: (not only) or (r.kind == only)).slice(0, 12).forEach(_cb4pbr_112)
            else:
                Object.values(FB.pages()).filter(lambda p: not p.trashed).sort(lambda a, b: b.updated - a.updated).slice(0, 6).forEach(lambda p: items.push({"icon": "table" if (p.type == "database") else "file", "text": p.title, "sub": "recent", "run": lambda: go("#/p/" + p.id)}))
            cmds.filter(lambda c: (not q) or c[1].toLowerCase().includes(q.toLowerCase())).forEach(lambda c: items.push({"icon": c[0], "text": c[1], "sub": "command", "run": c[2]}))
            sel = Math.min(sel, items.length - 1)
            res.textContent = ""
            @arrow
            def _cb4pbr_115(it, i):
                @arrow
                def _cb4pbr_116():
                    m.close()
                    it.run()
                return res.append(h("button", {"class": "palr" + (" on" if (i == sel) else ""), "role": "option", "onclick": _cb4pbr_116}, ico(it.icon), h("span", {"text": it.text}), h("small", {"text": it.sub})))
            items.forEach(_cb4pbr_115)
        draw = _cb4pbr_110
        @arrow
        def _cb4pbr_117():
            sel = 0
            draw()
        inp.addEventListener("input", _cb4pbr_117)
        @arrow
        def _cb4pbr_118(e):
            if e.key == "ArrowDown":
                e.preventDefault()
                sel = (sel + 1) % items.length
                draw()
            elif e.key == "ArrowUp":
                e.preventDefault()
                sel = ((sel + items.length) - 1) % items.length
                draw()
            elif e.key == "Enter":
                e.preventDefault()
                const it = items[sel]
                if it:
                    m.close()
                    it.run()
        inp.addEventListener("keydown", _cb4pbr_118)
        draw()
    UI.palette = _cb4pbr_105
    def quickTask():
        inp = h("input", {"class": "inp", "placeholder": "Call Sam tomorrow", "aria-label": "Task"})
        m = UI.modal("Quick add a task", h("div", {"class": "form"}, inp, h("p", {"class": "muted sm", "text": "End with today, tomorrow, friday or +3d to set a due date."})), {"footer": lambda close: [h("button", {"class": "btn", "text": "Cancel", "onclick": close}), h("button", {"class": "btn pri", "text": "Add task", "onclick": lambda: add(close)})]})
        @arrow
        def _cb4pbr_119(close):
            t = inp.value.trim()
            if not t:
                return
            mm = regex("^(.*?)\\s+(today|tomorrow|next week|monday|tuesday|wednesday|thursday|friday|saturday|sunday|\\+\\d+[dw])$", "i").exec(t)
            FB.addRows(FB.ensureTasks().id, [{"Name": mm[1], "Due": mm[2]} if mm else {"Name": t}])
            close()
            UI.toast("Task added.")
        add = _cb4pbr_119
        @arrow
        def _cb4pbr_120(e):
            if e.key == "Enter":
                add(m.close)
        inp.addEventListener("keydown", _cb4pbr_120)
    # ---------- keys, boot ----------
    @arrow
    def _cb4pbr_121(e):
        mod = e.ctrlKey or e.metaKey
        k = e.key.toLowerCase()
        if mod and (k == "k"):
            e.preventDefault()
            UI.palette()
        elif (mod and e.altKey) and (k == "n"):
            e.preventDefault()
            const p = FB.createPage({})
            editing[p.id] = True
            go("#/p/" + p.id)
        elif (mod and e.shiftKey) and (k == "t"):
            e.preventDefault()
            quickTask()
        elif (((mod and (k == "e")) and (route.v == "page")) and FB.get(route.id)) and (FB.get(route.id).type == "page"):
            e.preventDefault()
            if editing[route.id]:
                del editing[route.id]
            else:
                editing[route.id] = True
            show()
    document.addEventListener("keydown", _cb4pbr_121)
    window.addEventListener("hashchange", show)
    @arrow
    def _cb4pbr_122(e):
        a = e.target.closest and e.target.closest("a[href^=\"#/\"]")
        if a:
            e.preventDefault()
            go(a.getAttribute("href"))
    document.addEventListener("click", _cb4pbr_122)
    async def boot():
        applyTheme()
        await FB.cloud.start()
        FB.load()
        app = h("div", {"id": "app"})
        side = h("nav", {"id": "side", "aria-label": "Sidebar"})
        main = h("main", {"id": "main"})
        top = h("div", {"class": "mobbar"}, h("button", {"class": "ibtn", "aria-label": "Menu", "onclick": lambda: document.body.classList.toggle("sideopen")}, ico("menu")), h("b", {"text": "Flowbin"}), h("span", {"class": "grow"}), h("button", {"class": "ibtn", "aria-label": "Search", "onclick": lambda: UI.palette()}, ico("search")))
        app.append(top, side, main, h("button", {"class": "showside ibtn", "title": "Show the sidebar", "aria-label": "Show the sidebar", "onclick": lambda: document.body.classList.remove("sidehid")}, ico("panel-left")), h("div", {"class": "scrim", "onclick": lambda: document.body.classList.remove("sideopen")}))
        document.body.append(app)
        @arrow
        def _cb4pbr_123(k):
            if ["page-new", "page-edit", "page-move", "page-trash", "page-restore", "page-delete", "restore"].includes(k):
                clearTimeout(boot._t)
                boot._t = setTimeout(drawSide, 40)
            if k == "restore":
                show()
            if (k == "activity") or (k == "members"):
                clearTimeout(boot._t2)
                boot._t2 = setTimeout(drawSide, 60)
            if k == "quota":
                UI.toast("This browser is out of room for Flowbin. Export a backup and delete some files.", {"bad": True, "ms": 8000})
        FB.subscribe(_cb4pbr_123)
        FB.workflowsApi.start()
        FB.cloud.ready()
        FB.reminders.start()
        # designs sent from Pally arrive as new pages
        try:
            const q = JSON.parse(localStorage.getItem("pally_to_flowbin") or "[]")
            if q.length:
                localStorage.removeItem("pally_to_flowbin")
                let last
                @arrow
                def _cb4pbr_124(d):
                    last = FB.createPage({"title": d.title, "icon": "🎨", "body": d.body})
                q.forEach(_cb4pbr_124)
                if last:
                    location.hash = "#/p/" + last.id
        except Exception as e:
            pass
        # a design sent from Pally on its own address arrives as a message
        if window.opener and regex("[?&]from=pally", "").test(location.search):
            @arrow
            def _cb4pbr_125(ev):
                if (((ev.origin != "https://pally.radii-office.com") or (not ev.data)) or (ev.data.t != "pally-design")) or (not ev.data.item):
                    return
                d = ev.data.item
                pg = FB.createPage({"title": String(d.title or "Pally design").slice(0, 120), "icon": "🎨", "body": String(d.body or "").slice(0, 5000000)})
                location.hash = "#/p/" + pg.id
            window.addEventListener("message", _cb4pbr_125)
            try:
                window.opener.postMessage({"t": "flowbin-ready"}, "https://pally.radii-office.com")
            except Exception as e:
                pass
        show()
        if ("serviceWorker" in navigator) and location.protocol.startsWith("http"):
            # offline.js handles caching for the suite
            pass
    FB.pageRoute = lambda: route.id if (route.v == "page") else None
    root.Flowbin.boot = boot
    FB.show = show
    @arrow
    def _cb4pbr_126(id, v):
        if v:
            editing[id] = True
        else:
            del editing[id]
    FB.setEditing = _cb4pbr_126
    if document.readyState == "loading":
        document.addEventListener("DOMContentLoaded", boot)
    else:
        boot()
_cb4pbr_1(window if ((typeof(window)) != "undefined") else globalThis)
