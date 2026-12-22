# radix: js
# Flowbin (Unlicense / CC0): the app shell, the sidebar, the screens and the page editor.
def fn_root_4pbr(root):
    use strict
    FB = root.Flowbin
    UI = FB.ui
    h = UI.h
    ico = UI.ico
    let main
    let side
    route = {"v": "home"}
    editing = {}
    expanded = Set()
    try:
        expanded = Set(JSON.parse(localStorage.getItem("flowbin_open") or "[]"))
    except Exception as e:
        # fine
        pass
    def saveOpen():
        try:
            localStorage.setItem("flowbin_open", JSON.stringify([*expanded]))
        except Exception as e:
            # fine
            pass
    # ---------- routing ----------
    def parse():
        m = regex(r"^#\/([a-z]*)\/?([^?]*)", "").exec(location.hash or "")
        if not m or not m[1]:
            return {"v": "home"}
        if m[1] == "p" and FB.get(m[2]):
            return {"v": "page", "id": m[2]}
        if m[1] == "tag" and m[2]:
            return {"v": "tag", "id": m[2]}
        if ["tasks", "workflows", "files", "trash", "settings", "activity", "team", "graph"].includes(m[1]) or UI.extraRoutes and UI.extraRoutes[m[1]]:
            return {"v": m[1]}
        return {"v": "home"}
    def go(hash):
        if location.hash == hash:
            show()
        else:
            location.hash = hash
    UI.go = go
    def show():
        route = parse()
        UI.closeMenu()
        if route.v == "tasks":
            t = FB.ensureTasks()
            route = {"v": "page", "id": t.id}
            if location.hash != "#/p/" + t.id:
                history.replaceState(None, "", "#/p/" + t.id)
        main.textContent = ""
        main.scrollTop = 0
        def workflows_2():
            return UI.workflowsView()
        def activity_2():
            return UI.activityView()
        def team_2():
            return UI.teamView()
        def graph_2():
            return UI.graphView()
        def tag_2():
            return UI.tagView(decodeURIComponent(route.id))
        views = {"home": homeView, "page": pageView, "workflows": workflows_2, "files": filesView, "trash": trashView, "settings": settingsView, "activity": activity_2, "team": team_2, "graph": graph_2, "tag": tag_2}
        if UI.extraRoutes:
            Object.assign(views, UI.extraRoutes)
        main.append(views[route.v]())
        drawSide()
        FB.cloud.setPage(route.id if route.v == "page" else None)
        if route.v != "page" or not editing[route.id]:
            FB.cloud.setEditing(False)
        document.title = (FB.get(route.id).title + " · " if route.v == "page" else ("" if route.v == "home" else (UI.extraTitles and UI.extraTitles[route.v] or route.v[0].toUpperCase() + route.v.slice(1)) + " · ")) + "Flowbin"
        document.body.classList.remove("sideopen")
    # ---------- sidebar ----------
    def navBtn(icon, label, hash, key, extra):
        on = key == "home" and route.v == "home" or route.v == key
        return h("a", {"class": "nav" + (" on" if on else ""), "href": hash, "aria-current": "page" if on else None}, ico(icon), h("span", {"text": label}), extra or None)
    def newMenu(anchor, parent):
        def onclick_2():
            return UI.newDesign(parent, go)
        def onclick_3():
            p = FB.createPage({"parent": parent})
            editing[p.id] = True
            if parent:
                expanded.add(parent)
                saveOpen()
            go("#/p/" + p.id)
        def onclick_4():
            d = FB.createDatabase({"parent": parent, "title": "Untitled database", "properties": [{"name": "Status", "type": "status"}, {"name": "Date", "type": "date"}]})
            if parent:
                expanded.add(parent)
                saveOpen()
            go("#/p/" + d.id)
        def onclick_5():
            return UI.importDialog(parent)
        def onclick_6():
            return UI.templateGallery(parent)
        def map_t(t):
            def onclick_7():
                p = t.make(parent)
                if parent:
                    expanded.add(parent)
                    saveOpen()
                if p.type == "page":
                    editing[p.id] = True
                go("#/p/" + p.id)
            return {"label": t.name, "icon": t.icon, "sub": "", "onclick": onclick_7}
        UI.menu(anchor, [{"label": "New Pally design", "icon": "palette", "onclick": onclick_2}, {"label": "New page", "icon": "file-plus", "onclick": onclick_3}, {"label": "New database", "icon": "table", "onclick": onclick_4}, {"label": "Import files...", "icon": "upload", "onclick": onclick_5}, {"label": "Browse all templates...", "icon": "layout-grid", "onclick": onclick_6}, {"sep": True}, {"header": "Quick templates"}].concat(FB.TEMPLATES.slice(0, 8).map(map_t)))
    def rowMenu(anchor, p):
        def onclick_8():
            return FB.updatePage(p.id, {"favorite": not p.favorite})
        async def onclick_9():
            n = await UI.ask("Rename", "Title", p.title)
            if n != None and n.trim():
                FB.updatePage(p.id, {"title": n.trim()})
        def onclick_10(e):
            return newMenu(anchor, p.id)
        def onclick_11():
            n = FB.duplicate(p.id)
            if n:
                go("#/p/" + n.id)
        def onclick_12():
            return FB.movePage(p.id, None)
        def onclick_13():
            FB.trashPage(p.id)
            def fn():
                return FB.restorePage(p.id)
            UI.toast("Moved to the Trash.", {"action": ["Undo", fn]})
            def any_x(x):
                return x.id == p.id
            if route.v == "page" and (route.id == p.id or FB.pathOf(route.id).some(any_x)):
                go("#/")
        UI.menu(anchor, [{"label": "Remove from favorites" if p.favorite else "Add to favorites", "icon": "star", "onclick": onclick_8}, {"label": "Rename", "icon": "pencil", "onclick": onclick_9}, {"label": "Add a sub-page", "icon": "plus", "onclick": onclick_10}, {"label": "Duplicate", "icon": "copy", "onclick": onclick_11}, {"label": "Move to top level", "icon": "arrow-up", "disabled": not p.parent, "onclick": onclick_12}, {"sep": True}, {"label": "Move to Trash", "icon": "trash", "danger": True, "onclick": onclick_13}])
    drag = None
    def treeRow(p, depth):
        kids = FB.children(p.id)
        open = expanded.has(p.id)
        on = route.v == "page" and route.id == p.id
        def onclick_14(e):
            e.preventDefault()
            e.stopPropagation()
            if open:
                expanded.delete(p.id)
            else:
                expanded.add(p.id)
            saveOpen()
            drawSide()
        def onclick_15(e):
            e.stopPropagation()
            newMenu(e.currentTarget, p.id)
        def onclick_16(e):
            e.stopPropagation()
            rowMenu(e.currentTarget, p)
        row = h("div", {"class": "trow" + (" on" if on else ""), "style": "--d:" + depth, "draggable": "true", "data-id": p.id, "role": "treeitem", "aria-expanded": String(open) if kids.length else None}, h("button", {"class": "tchev" + ("" if kids.length else " none"), "tabindex": -1, "aria-label": "Collapse" if open else "Expand", "onclick": onclick_14}, UI.chev(open)), h("a", {"class": "tlink2", "href": "#/p/" + p.id}, UI.pageIcon(p), h("span", {"class": "tt", "text": p.title or "Untitled"})), h("button", {"class": "ibtn tbtn", "title": "Add inside", "aria-label": "Add inside " + p.title, "onclick": onclick_15}, ico("plus")), h("button", {"class": "ibtn tbtn", "title": "More", "aria-label": "More for " + p.title, "onclick": onclick_16}, ico("ellipsis")))
        def on_contextmenu(e):
            e.preventDefault()
            rowMenu({"x": e.clientX, "y": e.clientY}, p)
        row.addEventListener("contextmenu", on_contextmenu)
        def on_dragstart(e):
            drag = p.id
            e.dataTransfer.effectAllowed = "move"
            e.dataTransfer.setData("text/plain", p.id)
            row.classList.add("dragging")
        row.addEventListener("dragstart", on_dragstart)
        def on_dragend():
            drag = None
            row.classList.remove("dragging")
            def each_x(x):
                return x.classList.remove("dropb", "dropa", "dropi")
            side.querySelectorAll(".dropb,.dropa,.dropi").forEach(each_x)
        row.addEventListener("dragend", on_dragend)
        def on_dragover(e):
            if not drag or drag == p.id:
                return
            e.preventDefault()
            r = row.getBoundingClientRect()
            y = (e.clientY - r.top) / r.height
            row.classList.toggle("dropb", y < 0.25)
            row.classList.toggle("dropa", y > 0.75)
            row.classList.toggle("dropi", y >= 0.25 and y <= 0.75)
        row.addEventListener("dragover", on_dragover)
        def on_dragleave():
            return row.classList.remove("dropb", "dropa", "dropi")
        row.addEventListener("dragleave", on_dragleave)
        def on_drop(e):
            e.preventDefault()
            id = drag
            row.classList.remove("dropb", "dropa", "dropi")
            if not id or id == p.id:
                return
            r = row.getBoundingClientRect()
            y = (e.clientY - r.top) / r.height
            try:
                if y < 0.25 or y > 0.75:
                    def keep_x(x):
                        return x.id != id
                    sibs = FB.children(p.parent).filter(keep_x)
                    def find_index_x(x):
                        return x.id == p.id
                    at = sibs.findIndex(find_index_x) + (1 if y > 0.75 else 0)
                    FB.movePage(id, p.parent, at)
                else:
                    FB.movePage(id, p.id)
                    expanded.add(p.id)
                    saveOpen()
            except Exception as err:
                UI.toast(err.message, {"bad": True})
        row.addEventListener("drop", on_drop)
        def map_k(k):
            return treeRow(k, depth + 1)
        return h("div", {"class": "tnode"}, row, h("div", {"class": "tkids", "role": "group"}, kids.map(map_k)) if open and kids.length else None)
    def drawSide():
        if not side:
            return
        def keep_p(p):
            return p.favorite and not p.trashed
        favs = Object.values(FB.pages()).filter(keep_p)
        top = FB.children(None)
        def keep_p_2(p):
            return p.trashed
        trashed = Object.values(FB.pages()).filter(keep_p_2).length
        keep = side.querySelector(".sidescroll")
        st = keep.scrollTop if keep else 0
        side.textContent = ""
        def onclick_17():
            return document.body.classList.toggle("sidehid")
        def onclick_18():
            return UI.palette()
        def map_p(p):
            return h("a", {"class": "nav fav" + (" on" if route.v == "page" and route.id == p.id else ""), "href": "#/p/" + p.id}, UI.pageIcon(p), h("span", {"text": p.title}))
        def onclick_19(e):
            return newMenu(e.currentTarget, None)
        def map_p_2(p):
            return treeRow(p, 0)
        def map_2([t, n]):
            return h("a", {"class": "tagpill" + (" on" if route.v == "tag" and decodeURIComponent(route.id) == t else ""), "href": "#/tag/" + encodeURIComponent(t)}, "#" + t, h("small", {"text": n}))
        def onclick_20(e):
            return acctMenu(e.currentTarget)
        side.append(h("div", {"class": "brand"}, h("img", {"class": "lg lg-dark", "src": "logo-white.svg", "width": 30, "height": 23, "alt": ""}), h("img", {"class": "lg lg-light", "src": "logo-black.svg", "width": 30, "height": 23, "alt": ""}), h("b", {"text": "Flowbin"}), h("span", {"class": "grow"}), h("button", {"class": "ibtn", "title": "Hide the sidebar", "aria-label": "Hide the sidebar", "onclick": onclick_17}, ico("panel-left"))), UI.wsSwitcher() or document.createComment(""), h("div", {"class": "sidescroll"}, h("div", {"class": "navs"}, h("button", {"class": "nav srch", "onclick": onclick_18}, ico("search"), h("span", {"text": "Search"}), h("kbd", {"text": "Ctrl K"})), navBtn("home", "Overview", "#/", "home"), UI.moreNav(navBtn) if UI.moreNav else None, navBtn("list-checks", "Tasks", "#/tasks", "tasks"), navBtn("workflow", "Workflows", "#/workflows", "workflows"), navBtn("folder", "Files", "#/files", "files"), navBtn("git-branch", "Graph", "#/graph", "graph"), h("a", {"class": "nav lib" + (" on" if route.v == "lib" else ""), "href": "#/lib"}, h("img", {"class": "libnav", "src": "brand/assets/lib-cyan.svg", "width": 20, "height": 14, "alt": ""}), h("span", {"text": "Ask Lib"})), [navBtn("bell", "Activity", "#/activity", "activity", h("small", {"class": "badge", "text": "99+" if FB.cloud.unread > 99 else FB.cloud.unread}) if FB.cloud.unread else None), navBtn("users", "Team", "#/team", "team"), navBtn("list-checks", "Reviews", "#/reviews", "reviews", h("small", {"class": "badge", "text": String(UI.reviewCount())}) if UI.reviewCount and UI.reviewCount() else None)] if FB.cloud.mode == "cloud" else None), [h("div", {"class": "sect"}, h("span", {"text": "Work"})), navBtn("layout-grid", "Spaces", "#/spaces", "spaces"), navBtn("list", "Everything", "#/everything", "everything"), navBtn("user", "My work", "#/mywork", "mywork"), navBtn("chart-bar", "Dashboards", "#/dash", "dash"), navBtn("target", "Goals", "#/goals", "goals"), navBtn("zap", "Sprints", "#/sprints", "sprints"), navBtn("clock", "Time", "#/time", "time"), navBtn("users", "Workload", "#/workload", "workload")] if UI.extraRoutes else None, [h("div", {"class": "sect"}, h("span", {"text": "Favorites"})), favs.map(map_p)] if favs.length else None, h("div", {"class": "sect"}, h("span", {"text": "Pages"}), h("button", {"class": "ibtn", "title": "New page", "aria-label": "New page", "onclick": onclick_19}, ico("plus"))), h("div", {"class": "tree", "role": "tree"}, top.map(map_p_2) if top.length else h("p", {"class": "muted sm pad", "text": "No pages yet. Press + to add one."})), [h("div", {"class": "sect"}, h("span", {"text": "Tags"})), h("div", {"class": "tagcloud"}, FB.allTags().slice(0, 14).map(map_2))] if FB.allTags().length else None), h("div", {"class": "sidefoot"}, navBtn("trash", "Trash", "#/trash", "trash", h("small", {"class": "badge", "text": trashed}) if trashed else None), navBtn("settings", "Settings", "#/settings", "settings"), h("button", {"class": "acct", "onclick": onclick_20}, h("span", {"class": "av", "text": (FB.cloud.user.display or FB.cloud.user.username)[0].toUpperCase()}), h("span", {"class": "an"}, h("b", {"text": FB.cloud.user.display or FB.cloud.user.username}), h("small", {"text": "@" + FB.cloud.user.username})), ico("ellipsis")) if FB.cloud.mode == "cloud" and FB.cloud.user else None, FB.cloud.pill(), UI.timerPill(), UI.trackPill() if UI.trackPill else None))
        ns = side.querySelector(".sidescroll")
        if ns:
            ns.scrollTop = st
    def acctMenu(anchor):
        def onclick_21():
            return go("#/settings")
        def onclick_22():
            return FB.cloud.syncNow(True)
        def onclick_23():
            return FB.cloud.signOut()
        UI.menu(anchor, [{"label": "Account settings", "icon": "settings", "onclick": onclick_21}, {"label": "Sync now", "icon": "upload", "onclick": onclick_22}, {"sep": True}, {"label": "Sign out", "icon": "x", "danger": True, "onclick": onclick_23}], {"right": True})
    def showCode(code):
        box = h("div", {"class": "recbox", "text": code})
        def footer_2(close):
            def onclick_24():
                try:
                    navigator.clipboard.writeText(code)
                    UI.toast("Copied.")
                except Exception as e:
                    # fine
                    pass
            return [h("button", {"class": "btn", "onclick": onclick_24}, "Copy"), h("button", {"class": "btn pri", "text": "Done", "onclick": close})]
        UI.modal("Your new recovery code", h("div", {}, h("p", {"class": "mtext", "text": "Save this code somewhere safe. It replaces the old one and is shown only once."}), box), {"footer": footer_2})
    def accountSection(sec, row):
        C = FB.cloud
        if C.mode != "cloud":
            return sec("Account", "You are using Flowbin without an account, so your workspace lives only in this browser.", h("div", {"class": "row gap wrap"}, h("a", {"class": "btn pri", "href": "https://flowbin.radii-office.com/app"}, "Sign in to sync across devices"), h("span", {"class": "muted sm", "text": "Your current workspace is brought into your account the first time you sign in on that site."})))
        u = C.user
        async def onchange_2(e):
            try:
                await C.account.rename(e.target.value)
                UI.toast("Name saved.")
                drawSide()
            except Exception as err:
                UI.toast(err.message, {"bad": True})
        nm = h("input", {"class": "inp", "value": u.display, "maxlength": 40, "aria-label": "Display name", "onchange": onchange_2})
        sess = h("div", {"class": "muted sm", "text": "Loading devices..."})
        def then_l(l):
            sess.textContent = l.length + (" device is" if l.length == 1 else " devices are") + " signed in to this account."
        def on_error():
            sess.textContent = ""
        C.account.sessions().then(then_l).catch(on_error)
        def onclick_25():
            return C.syncNow(True)
        def onclick_26():
            return passwordDialog()
        async def onclick_27():
            pw = await UI.ask("Confirm your password", "Password", "", "Continue")
            if not pw:
                return
            try:
                showCode(await C.account.recovery(pw))
            except Exception as err:
                UI.toast(err.message, {"bad": True})
        async def onclick_28():
            await C.account.signOutOthers()
            UI.toast("Signed out everywhere else.")
            show()
        def onclick_29():
            return C.signOut()
        async def onclick_30():
            pw = await UI.ask("Delete your account", "Type your password to delete everything", "", "Delete forever")
            if not pw:
                return
            try:
                await C.account.remove(pw)
                location.href = location.pathname
            except Exception as err:
                UI.toast(err.message, {"bad": True})
        return sec("Account", "Signed in as @" + u.username + ". Your workspace syncs to your Flowbin account. Your AI key and AI chats stay on each device.", row("Display name", nm), row("Sync", h("div", {"class": "row gap"}, FB.cloud.pill(), h("button", {"class": "btn sm", "onclick": onclick_25}, "Sync now"))), row("Password", h("button", {"class": "btn sm", "onclick": onclick_26}, "Change password")), row("Recovery code", h("button", {"class": "btn sm", "onclick": onclick_27}, "Make a new recovery code"), "The old code stops working"), row("Devices", h("div", {"class": "row gap wrap"}, sess, h("button", {"class": "btn sm", "onclick": onclick_28}, "Sign out other devices"))), h("div", {"class": "row gap wrap"}, h("button", {"class": "btn", "onclick": onclick_29}, "Sign out"), h("button", {"class": "btn danger", "onclick": onclick_30}, "Delete account")))
    def passwordDialog():
        cur = h("input", {"class": "inp", "type": "password", "placeholder": "Current password", "aria-label": "Current password", "autocomplete": "current-password"})
        n1 = h("input", {"class": "inp", "type": "password", "placeholder": "New password (8 or more characters)", "aria-label": "New password", "autocomplete": "new-password"})
        n2 = h("input", {"class": "inp", "type": "password", "placeholder": "Confirm new password", "aria-label": "Confirm new password", "autocomplete": "new-password"})
        def footer_3(close):
            async def onclick_31():
                if n1.value != n2.value:
                    return UI.toast("The new passwords do not match.", {"bad": True})
                try:
                    await FB.cloud.account.password(cur.value, n1.value)
                    UI.toast("Password changed. Other devices were signed out.")
                    close()
                except Exception as err:
                    UI.toast(err.message, {"bad": True})
            return [h("button", {"class": "btn", "text": "Cancel", "onclick": close}), h("button", {"class": "btn pri", "text": "Change password", "onclick": onclick_31})]
        UI.modal("Change password", h("div", {"class": "form"}, cur, n1, n2), {"footer": footer_3})
    # ---------- home ----------
    def taskRow(db, r):
        def find_p(p):
            return p.name == "Status"
        def find_p_2(p):
            return p.name == "Due"
        def find_p_3(p):
            return p.name == "Priority"
        status = db.props.find(find_p)
        due = db.props.find(find_p_2)
        pri = db.props.find(find_p_3)
        done = r.cells[status.id] == "Done"
        d = r.cells[due.id]
        def onclick_32():
            return FB.updateRow(db.id, r.id, {"Status": "To do" if done else "Done"})
        return h("div", {"class": "task" + (" done" if done else "")}, h("button", {"class": "lcheck" + (" on" if done else ""), "title": "Mark as to do" if done else "Mark done", "aria-label": ("Mark as to do: " if done else "Mark done: ") + FB.rowTitle(db, r), "onclick": onclick_32}, ico("check")), h("span", {"class": "ttitle", "text": FB.rowTitle(db, r)}), h("span", {"class": "tagc c-" + ("red" if r.cells[pri.id] == "High" else ("orange" if r.cells[pri.id] == "Medium" else "gray")), "text": r.cells[pri.id]}) if r.cells[pri.id] else None, h("span", {"class": "dchip" + (" late" if d < FB.today() and not done else ""), "text": UI.fmtDate(d)}) if d else None)
    def homeView():
        el = h("div", {"class": "screen home"})
        db = FB.ensureTasks()
        now = Date()
        hr = now.getHours()
        greet = "Still up" if hr < 5 else ("Good morning" if hr < 12 else ("Good afternoon" if hr < 18 else "Good evening"))
        quick = h("input", {"class": "quick", "placeholder": "Add a task, for example: Call Sam tomorrow", "aria-label": "Quick add a task"})
        def addTask():
            t = quick.value.trim()
            if not t:
                return
            m = regex(r"^(.*?)\s+(today|tomorrow|next week|monday|tuesday|wednesday|thursday|friday|saturday|sunday|\+\d+[dw])$", "i").exec(t)
            FB.addRows(db.id, [{"Name": m[1], "Due": m[2]} if m else {"Name": t}])
            quick.value = ""
            UI.toast("Task added.")
        def on_keydown(e):
            if e.key == "Enter":
                addTask()
        quick.addEventListener("keydown", on_keydown)
        open = FB.query(db.id, {"filters": [{"prop": "Status", "op": "is_not", "value": "Done"}], "sorts": [{"prop": "Due", "dir": "asc"}]})
        def find_p_4(p):
            return p.name == "Due"
        dueId = db.props.find(find_p_4).id
        t0 = FB.today()
        wk = FB.parseDate("+7d")
        def keep_r(r):
            return r.cells[dueId] and r.cells[dueId] <= t0
        def keep_r_2(r):
            return r.cells[dueId] > t0 and r.cells[dueId] <= wk
        def keep_r_3(r):
            return not r.cells[dueId]
        todayT = open.filter(keep_r)
        weekT = open.filter(keep_r_2)
        someday = open.filter(keep_r_3)
        def keep_p_3(p):
            return not p.trashed and p.kind != "tasks"
        def compare_a(a, b):
            return b.updated - a.updated
        recent = Object.values(FB.pages()).filter(keep_p_3).sort(compare_a).slice(0, 6)
        def sec(title, tasks, empty):
            def map_r(r):
                return taskRow(db, r)
            return h("section", {"class": "card"}, h("h3", {"text": title}), tasks.slice(0, 8).map(map_r) if tasks.length else h("p", {"class": "muted sm", "text": empty}))
        def fn_2():
            def keep_p_4(p):
                return p.favorite and not p.trashed
            favs = Object.values(FB.pages()).filter(keep_p_4).slice(0, 8)
            def map_p_3(p):
                return h("a", {"class": "pintile", "href": "#/p/" + p.id}, h("span", {"class": "pc", "style": FB.coverStyle(p.cover) if p.cover else ""}), h("span", {"class": "pt"}, UI.pageIcon(p), h("b", {"text": p.title})))
            return h("div", {"class": "pinned"}, h("h3", {"text": "Pinned"}), h("div", {"class": "pgrid"}, favs.map(map_p_3))) if favs.length else document.createComment("")
        def map_p_4(p):
            return h("a", {"class": "rpage", "href": "#/p/" + p.id}, UI.pageIcon(p), h("span", {"text": p.title}), h("small", {"text": UI.ago(p.updated)}))
        def map_w(w):
            return h("a", {"class": "rpage", "href": "#/workflows"}, ico("workflow"), h("span", {"text": w.name}), h("small", {"text": "off" if w.enabled == False else FB.workflowsApi.triggerText(w.trigger)}))
        def map_t_2(t):
            def onclick_33():
                p = t.make(None)
                if p.type == "page":
                    editing[p.id] = True
                go("#/p/" + p.id)
            return h("button", {"class": "tplb", "onclick": onclick_33}, ico(t.icon), t.name)
        el.append(h("div", {"class": "hero"}, h("h1", {"text": greet}), h("p", {"class": "muted", "text": now.toLocaleDateString(undefined, {"weekday": "long", "month": "long", "day": "numeric"}) + " · " + open.length + " open tasks"})), h("div", {"class": "quickrow"}, quick, h("button", {"class": "btn pri", "onclick": addTask}, ico("plus"), "Add")), fn_2(), h("div", {"class": "cols"}, h("div", {"class": "col"}, sec("Today and overdue", todayT, "Nothing due. Enjoy the calm."), sec("This week", weekT, "Nothing coming up this week."), sec("No date", someday, "") if someday.length else None), h("div", {"class": "col"}, h("section", {"class": "card"}, h("h3", {"text": "Recent pages"}), recent.map(map_p_4) if recent.length else h("p", {"class": "muted sm", "text": "No pages yet."})), h("section", {"class": "card"}, h("h3", {"text": "Workflows"}), FB.workflows().slice(0, 4).map(map_w) if FB.workflows().length else h("p", {"class": "muted sm", "text": "No workflows yet. Ask the AI to build one."})), h("section", {"class": "card tpl"}, h("h3", {"text": "Start from a template"}), h("div", {"class": "tplgrid"}, FB.TEMPLATES.slice(0, 8).map(map_t_2))))))
        def subscribe_fn_k(k):
            if not el.isConnected:
                off()
                return
            if ["db-rows", "page-new", "page-edit", "page-trash", "workflow", "restore"].includes(k):
                clearTimeout(el._t)
                def later():
                    if el.isConnected and route.v == "home":
                        show()
                el._t = setTimeout(later, 80)
        off = FB.subscribe(subscribe_fn_k)
        return el
    # ---------- pages ----------
    SNIPS = [["Heading 1", "h1", "# ", "Big section title"], ["Heading 2", "h2", "## ", "Section title"], ["Heading 3", "h3", "### ", "Small title"], ["Bullet list", "list", "- ", "A simple list"], ["Numbered list", "list-ordered", "1. ", "Steps in order"], ["Checklist", "list-checks", "- [ ] \n", "Tick things off"], ["Quote", "quote", "> ", "A quote"], ["Divider", "minus", "\n::divider{gel|Section}\n", "A styled line with a title"], ["Page break", "file", "\n::pagebreak\n", "The next part starts a new page"], ["Table", "table", "| Column | Column | Column |\n|---|---|---|\n|  |  |  |\n", "Rows and columns"], ["Callout: note", "info", "::note Note\n\n::end\n", "A blue box"], ["Callout: tip", "lightbulb", "::tip Tip\n\n::end\n", "A green box"], ["Callout: warning", "alert-triangle", "::warning Careful\n\n::end\n", "An orange box"], ["Code block", "code", "```\n\n```\n", "Code with a fence"], ["Columns", "columns-3", "::columns 2\nLeft\n|||\nRight\n::end\n", "Side by side"], ["Accordion", "chevron-down", "::accordion\n@item Question\nAnswer\n::end\n", "Click to open"], ["Agenda", "clock", "::agenda\n- 09:00 Topic (10 min)\n::end\n", "Timed list"], ["Table of contents", "list", "::toc 3 Contents\n", "Links to headings"], ["Today's date", "calendar", "::date\n", "Writes today's date"], ["Link to a page", "link", "@@page", "Pick a page to link"], ["Embed a database", "table", "@@db", "Show a database here"]]
    def splitBody(body):
        out = []
        last = 0
        re = regex(r"^[ \t]*::flowbin-db\{([^}|]+)(?:\|([^}]*))?\}[ \t]*$", "gm")
        let m
        while (m := re.exec(body)):
            if m.index > last:
                out.push({"t": body.slice(last, m.index)})
            out.push({"db": m[1].trim(), "view": m[2]})
            last = m.index + m[0].length
        if last < body.length:
            out.push({"t": body.slice(last)})
        return out
    def renderBody(el, p):
        el.textContent = ""
        parts = splitBody(p.body or "")
        if not parts.length or not (p.body or "").trim():
            el.append(h("p", {"class": "muted placeholder", "text": "This page is empty. Click here (or press Ctrl+E) to write, or ask the AI."}))
            return
        for part in parts:
            if part.t != None:
                if not part.t.trim():
                    continue
                seg = h("div", {"class": "kdseg kd-doc"})
                UI.kd(seg, part.t)
                el.append(seg)
            else:
                el.append(UI.dbView(part.db, {"embedded": True, "viewId": part.view}) if FB.get(part.db) and FB.get(part.db).type == "database" else h("p", {"class": "muted", "text": "Database not found: " + part.db}))
        # ticking a checkbox saves the tick in the text
        ticks = [*el.querySelectorAll(".kdseg .kd-tick")]
        if ticks.length:
            idx = []
            def each_l(l, i):
                if regex(r"^\s*[-*+]\s+\[[ xX]\]", "").test(l):
                    idx.push(i)
            (p.body or "").split("\n").forEach(each_l)
            if idx.length == ticks.length:
                def each_tk(tk, n):
                    tk.style.cursor = "pointer"
                    def on_click():
                        li = tk.closest("li")
                        on = tk.getAttribute("aria-checked") != "true"
                        tk.setAttribute("aria-checked", String(on))
                        li and li.classList.toggle("done", on)
                        ls = p.body.split("\n")
                        ls[idx[n]] = ls[idx[n]].replace(regex(r"\[[ xX]\]", ""), "[x]" if on else "[ ]")
                        p.body = ls.join("\n")
                        p.updated = Date.now()
                        FB.changed("quiet")
                    tk.addEventListener("click", on_click)
                ticks.forEach(each_tk)
    def pageView():
        pid = route.id
        real0 = FB.get(pid)
        # the page object can be replaced when someone else changes it, so handlers always reach the CURRENT one
        def get_2(t, k):
            return (FB.get(pid) or t)[k]
        def set_2(t, k, v):
            (FB.get(pid) or t)[k] = v
            return True
        p = Proxy(real0, {"get": get_2, "set": set_2})
        el = h("div", {"class": "screen page" + (" isdb" if p.type == "database" else "")})
        ro = FB.cloud.readOnly()
        trail = FB.pathOf(p.id)
        isEdit = not not editing[p.id] and p.type == "page" and not ro and not p.locked
        title = h("input", {"class": "ptitle", "value": p.title, "placeholder": "Untitled", "aria-label": "Page title", "readonly": p.trashed or None})
        def on_input():
            p.title = title.value or "Untitled"
            p.updated = Date.now()
            FB.changed("quiet")
        title.addEventListener("input", on_input)
        def on_change():
            drawSide()
            document.title = p.title + " · Flowbin"
        title.addEventListener("change", on_change)
        def on_keydown_2(e):
            if e.key == "Enter":
                e.preventDefault()
                if p.type == "page":
                    editing[p.id] = True
                    show()
                    def later_2():
                        t = main.querySelector(".editor")
                        t and t.focus()
                    setTimeout(later_2, 50)
                else:
                    title.blur()
        title.addEventListener("keydown", on_keydown_2)
        def onclick_34(e):
            def onclick_35():
                return FB.updatePage(p.id, {"icon": ""})
            def map_n(n):
                def onclick_36():
                    return FB.updatePage(p.id, {"icon": n})
                return {"label": n, "icon": n, "onclick": onclick_36}
            return UI.menu(e.currentTarget, [{"label": "Remove icon", "icon": "x", "onclick": onclick_35}].concat(UI.PAGE_ICONS.map(map_n)))
        iconBtn = h("button", {"class": "bigicon", "title": "Change the icon", "aria-label": "Change the icon", "onclick": onclick_34}, UI.pageIcon(p, "big"))
        def map_t_3(t, i):
            return [h("span", {"class": "cs", "text": "/"}) if i else None, h("a", {"href": "#/p/" + t.id, "text": t.title})]
        def onclick_37():
            FB.restorePage(p.id)
            show()
        def onclick_38():
            if isEdit:
                del editing[p.id]
            else:
                editing[p.id] = True
            show()
        def review_button_fn():
            return show()
        def onclick_39():
            FB.updatePage(p.id, {"favorite": not p.favorite})
            show()
        def onclick_40(e):
            return pageMenu(e.currentTarget, p)
        bar = h("div", {"class": "pbar"}, h("nav", {"class": "crumbs", "aria-label": "Breadcrumb"}, trail.map(map_t_3)), h("span", {"class": "grow"}), UI.faces(p.id), h("span", {"class": "tagc c-gray", "text": "View only"}) if ro else None, h("button", {"class": "btn sm pri", "onclick": onclick_37}, "Restore") if p.trashed else [h("button", {"class": "btn sm" + (" pri" if isEdit else ""), "onclick": onclick_38}, ico("check" if isEdit else "pencil"), "Done" if isEdit else "Edit") if p.type == "page" and not ro and not p.locked else None, UI.reviewButton(p, review_button_fn) if UI.reviewButton else None, h("button", {"class": "ibtn", "title": "Remove from favorites" if p.favorite else "Add to favorites", "aria-label": "Favorite", "onclick": onclick_39}, ico("star", "filled" if p.favorite else "")), h("button", {"class": "ibtn", "title": "More", "aria-label": "More", "onclick": onclick_40}, ico("ellipsis"))])
        el.append(bar)
        if p.cover:
            el.append(h("div", {"class": "pcover", "style": FB.coverStyle(p.cover)}))
        el.append(h("div", {"class": "phead"}, iconBtn, title))
        if p.type == "page" or p.type == "database":
            el.append(UI.tagBar(p))
        if UI.reviewBar and p.review:
            def review_bar_fn():
                return show()
            el.append(UI.reviewBar(p, review_bar_fn))
        if UI.dailyBar and p.type == "page":
            db = UI.dailyBar(p)
            if db:
                el.append(db)
        if UI.verifyBar:
            def verify_bar_fn():
                return show()
            vb = UI.verifyBar(p, verify_bar_fn)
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
            note = h("textarea", {"class": "dbnote", "rows": 2, "placeholder": "Add a description (Keydown works)...", "aria-label": "Description"})
            note.value = p.body or ""
            def on_input_2():
                p.body = note.value
                p.updated = Date.now()
                FB.changed("quiet")
            note.addEventListener("input", on_input_2)
            el.insertBefore(note, el.querySelector(".dbblock"))
        elif p.type == "design":
            el.append(UI.designPage(p))
        else:
            body = h("div", {"class": "pbody"})
            if isEdit:
                body.append(editor(p))
            else:
                renderBody(body, p)
                def on_dblclick(e):
                    if e.target.closest("a,input,button,.dbblock,select"):
                        return
                    if p.trashed:
                        return
                    editing[p.id] = True
                    show()
                body.addEventListener("dblclick", on_dblclick)
                def on_click_2(e):
                    if e.target.closest(".placeholder"):
                        editing[p.id] = True
                        show()
                body.addEventListener("click", on_click_2)
            if p.view and p.view.outline:
                wrapOl = h("div", {"class": "withol"}, body, UI.outline(p, body))
                el.append(wrapOl)
            else:
                el.append(body)
            kids = FB.children(p.id)
            back = FB.backlinks(p.id)
            if kids.length:
                def map_k_2(k):
                    return h("a", {"class": "pchip", "href": "#/p/" + k.id}, UI.pageIcon(k), k.title)
                el.append(h("section", {"class": "extra"}, h("h4", {"text": "Pages inside"}), h("div", {"class": "chips"}, kids.map(map_k_2))))
            if back.length:
                def map_k_3(k):
                    return h("a", {"class": "pchip", "href": "#/p/" + k.id}, UI.pageIcon(k), k.title)
                el.append(h("section", {"class": "extra"}, h("h4", {"text": "Linked from"}), h("div", {"class": "chips"}, back.map(map_k_3))))
        if (p.type == "page" or p.type == "design") and (FB.cloud.mode == "cloud" or FB.commentsOf(p.id).length):
            el.append(UI.commentsPanel(p.id))
        el.append(h("p", {"class": "muted sm stamp", "text": (FB.pageStats(p).words + " words · " + FB.pageStats(p).minutes + " min read · " if p.type == "page" else "") + "Edited " + UI.ago(p.updated) + (" · made by the AI" if p.by == "ai" else (" · made by an agent" if p.by == "agent" else ""))}))
        def subscribe_fn_k_2(k, info):
            if not el.isConnected:
                off()
                return
            if k == "restore" or k == "page-edit" and info == p.id and not el.contains(document.activeElement) or k == "page-trash" and info == p.id:
                clearTimeout(el._t)
                def later_3():
                    if el.isConnected and route.v == "page" and route.id == p.id:
                        if not FB.get(p.id):
                            go("#/")
                        else:
                            show()
                el._t = setTimeout(later_3, 60)
        off = FB.subscribe(subscribe_fn_k_2)
        return el
    def pageMenu(anchor, p):
        def onclick_41():
            return UI.saveToDisk(p.title.replace(regex(r"[^\w .-]+", "g"), "") + (".csv" if p.type == "database" else ".kd"), FB.toCSV(p) if p.type == "database" else "# " + p.title + "\n\n" + p.body, "text/csv" if p.type == "database" else "text/plain")
        def onclick_42():
            r = FB.writeFile(p.title.replace(regex(r"[^\w .-]+", "g"), "") + (".csv" if p.type == "database" else ".kd"), FB.toCSV(p) if p.type == "database" else "# " + p.title + "\n\n" + p.body)
            UI.toast("Saved " + r.file.name + " in Files.")
        def onclick_43():
            n = FB.duplicate(p.id)
            if n:
                go("#/p/" + n.id)
        def onclick_44():
            try:
                navigator.clipboard.writeText(location.origin + location.pathname + "#/p/" + p.id)
                UI.toast("Link copied.")
            except Exception as e:
                UI.toast("Could not copy.", {"bad": True})
        def onclick_45():
            FB.trashPage(p.id)
            def fn_3():
                return FB.restorePage(p.id)
            UI.toast("Moved to the Trash.", {"action": ["Undo", fn_3]})
            go("#/")
        UI.menu(anchor, [{"label": "Export as .kd", "icon": "download", "onclick": onclick_41}, {"label": "Save a copy in Files", "icon": "file", "onclick": onclick_42}, {"label": "Duplicate", "icon": "copy", "onclick": onclick_43}, {"label": "Copy link", "icon": "link", "onclick": onclick_44}].concat(UI.extraPageMenu(p, show)).concat([{"sep": True}, {"label": "Move to Trash", "icon": "trash", "danger": True, "onclick": onclick_45}]), {"right": True})
    # ---------- the page editor (Keydown source with a toolbar and a slash menu) ----------
    def editor(p):
        ta = h("textarea", {"class": "editor", "aria-label": "Page text (Keydown)", "spellcheck": "true", "placeholder": "Start writing... type / for blocks, [[ to link a page."})
        hlw = FB.kdUI.highlight(ta)
        ta.value = p.body or ""
        def block_items():
            def keep_s(s):
                return not regex(r"^(Heading|Bullet|Numbered|Quote|Checklist)", "").test(s[0])
            def map_s(s):
                def onclick_46():
                    return applySnip(s)
                return {"label": s[0], "icon": s[1], "sub": s[3], "onclick": onclick_46}
            return SNIPS.filter(keep_s).map(map_s)
        def extra_2(ins):
            def onmousedown_2(e):
                return e.preventDefault()
            def onclick_47():
                def find_s(s):
                    return s[2] == "@@page"
                return applySnip(SNIPS.find(find_s))
            def onmousedown_3(e):
                return e.preventDefault()
            def onclick_48():
                def find_s_2(s):
                    return s[2] == "@@db"
                return applySnip(SNIPS.find(find_s_2))
            return [h("i", {"class": "vsep"}), h("button", {"class": "btn sm", "title": "Link to a page  [[Page]]", "onmousedown": onmousedown_2, "onclick": onclick_47}, ico("link"), "Page"), h("button", {"class": "btn sm", "title": "Embed a database view", "onmousedown": onmousedown_3, "onclick": onclick_48}, ico("table"), "Database")]
        kt = FB.kdUI.toolbar(ta, {"blockItems": block_items, "extra": extra_2})
        tools = kt.tools
        wrap = kt.wrap
        insert = kt.insert
        linePrefix = kt.linePrefix
        slash = None
        def closeSlash():
            if slash:
                slash.el.remove()
                slash = None
        def applySnip(s, fromSlash):
            if fromSlash:
                const e = ta.selectionStart
                ta.setRangeText("", fromSlash, e, "end")
            if s[2] == "@@page":
                def keep_x_2(x):
                    return not x.trashed and x.id != p.id
                pages = Object.values(FB.pages()).filter(keep_x_2)
                def map_x(x):
                    def onclick_49():
                        return insert("[[" + x.title + "]]")
                    return {"label": x.title, "icon": "table" if x.type == "database" else "file", "onclick": onclick_49}
                UI.menu(tools, pages.slice(0, 40).map(map_x))
            elif s[2] == "@@db":
                def embed_dialog_fn_txt(txt):
                    return insert(txt)
                UI.embedDialog(embed_dialog_fn_txt)
            else:
                insert(s[2])
        def slashUpdate():
            pos = ta.selectionStart
            ls = ta.value.lastIndexOf("\n", pos - 1) + 1
            line = ta.value.slice(ls, pos)
            m = regex(r"(^|\s)\/([\w ]*)$", "").exec(line)
            if not m:
                closeSlash()
                return
            q = m[2].toLowerCase()
            start = pos - m[2].length - 1
            def keep_s_2(s):
                return s[0].toLowerCase().includes(q)
            items = SNIPS.filter(keep_s_2).slice(0, 8)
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
            def each_s(s, i):
                def onmousedown_4(e):
                    e.preventDefault()
                    closeSlashApply(i)
                return slash.el.append(h("button", {"class": "mitem" + (" on" if i == slash.i else ""), "role": "option", "onmousedown": onmousedown_4}, ico(s[1]), h("span", {"text": s[0]}), h("small", {"text": s[3]})))
            items.forEach(each_s)
            rect = caretRect(ta)
            UI.place(slash.el, {"x": rect.x, "y": rect.y}, {})
        def closeSlashApply(i):
            s = slash.items[i]
            st = slash.start
            closeSlash()
            applySnip(s, st)
        def on_input_3():
            p.body = ta.value
            p.updated = Date.now()
            FB.changed("quiet")
            slashUpdate()
        ta.addEventListener("input", on_input_3)
        def on_keydown_3(e):
            if slash:
                if e.key == "ArrowDown":
                    e.preventDefault()
                    slash.i = (slash.i + 1) % slash.items.length
                    slashUpdate()
                    return
                if e.key == "ArrowUp":
                    e.preventDefault()
                    slash.i = (slash.i + slash.items.length - 1) % slash.items.length
                    slashUpdate()
                    return
                if e.key == "Enter" or e.key == "Tab":
                    e.preventDefault()
                    closeSlashApply(slash.i)
                    return
                if e.key == "Escape":
                    e.preventDefault()
                    closeSlash()
                    return
            if (e.ctrlKey or e.metaKey) and e.key.toLowerCase() == "b":
                e.preventDefault()
                wrap("**", "**")
            if (e.ctrlKey or e.metaKey) and e.key.toLowerCase() == "i":
                e.preventDefault()
                wrap("*", "*")
            if e.key == "Enter" and not e.shiftKey:
                # keep list markers going
                pos = ta.selectionStart
                ls = ta.value.lastIndexOf("\n", pos - 1) + 1
                line = ta.value.slice(ls, pos)
                m = regex(r"^(\s*)([-*]\s\[[ x]\]\s|[-*]\s|\d+\.\s)(.*)$", "").exec(line)
                if m:
                    e.preventDefault()
                    if not m[3].trim():
                        ta.setRangeText("", ls, pos, "end")
                    else:
                        mark = m[2]
                        n = regex(r"^(\d+)\.", "").exec(mark)
                        if n:
                            mark = parseInt(n[1], 10) + 1 + ". "
                        mark = mark.replace("[x]", "[ ]")
                        ta.setRangeText("\n" + m[1] + mark, pos, ta.selectionEnd, "end")
                    ta.dispatchEvent(Event("input"))
            if e.key == "Tab":
                e.preventDefault()
                insert("    ")
        ta.addEventListener("keydown", on_keydown_3)
        def on_blur():
            setTimeout(closeSlash, 150)
            FB.cloud.setEditing(False)
        ta.addEventListener("blur", on_blur)
        def on_focus():
            return FB.cloud.setEditing(True)
        ta.addEventListener("focus", on_focus)
        # someone else (or an agent) changed this page while it is open here: their change is merged into the text and the caret stays put
        def subscribe_fn_k_3(k, info):
            if not ta.isConnected:
                offRemote()
                return
            if k != "remote-page" or info != p.id:
                return
            nv = p.body or ""
            if nv == ta.value:
                return
            s0 = ta.selectionStart
            e0 = ta.selectionEnd
            old = ta.value
            pre = 0
            while pre < old.length and pre < nv.length and old[pre] == nv[pre]:
                pre += 1
            suf = 0
            while suf < old.length - pre and suf < nv.length - pre and old[old.length - 1 - suf] == nv[nv.length - 1 - suf]:
                suf += 1
            def shift(pos):
                return pos if pos <= pre else (pos + (nv.length - old.length) if pos >= old.length - suf else pre)
            ta.value = nv
            ta.setSelectionRange(shift(s0), shift(e0))
            ta.style.height = "auto"
            ta.style.height = Math.max(320, ta.scrollHeight + 4) + "px"
        offRemote = FB.subscribe(subscribe_fn_k_3)
        def autosize():
            ta.style.height = "auto"
            ta.style.height = Math.max(320, ta.scrollHeight + 4) + "px"
        ta.addEventListener("input", autosize)
        def later_4():
            autosize()
            if not p.body:
                ta.focus()
        setTimeout(later_4, 30)
        return h("div", {"class": "editwrap"}, tools, hlw)
    # where the caret is on screen (a hidden mirror copy of the textarea)
    def caretRect(ta):
        r = ta.getBoundingClientRect()
        cs = getComputedStyle(ta)
        d = h("div")
        props = ["fontFamily", "fontSize", "fontWeight", "lineHeight", "letterSpacing", "padding", "borderWidth", "whiteSpace", "wordBreak", "boxSizing", "width"]
        d.style.cssText = "position:absolute;visibility:hidden;white-space:pre-wrap;word-wrap:break-word;top:0;left:-9999px;"
        def each_k(k):
            d.style[k] = cs[k]
        props.forEach(each_k)
        d.style.whiteSpace = "pre-wrap"
        d.textContent = ta.value.slice(0, ta.selectionStart)
        sp = h("span", {"text": "."})
        d.append(sp)
        document.body.append(d)
        x = r.left + sp.offsetLeft - ta.scrollLeft
        y = r.top + sp.offsetTop - ta.scrollTop + (parseFloat(cs.lineHeight) or 22)
        d.remove()
        return {"x": x, "y": y}
    # ---------- files ----------
    def fileEditor(f):
        ta = h("textarea", {"class": "filein", "spellcheck": "false", "aria-label": "File contents"})
        isKd = ["kd", "kn"].includes(FB.extOf(f.name))
        hlw = FB.kdUI.highlight(ta, "kdfile") if isKd else None
        ta.value = f.content
        def block_items_2():
            def keep_s_3(s):
                return not regex(r"^(Heading|Bullet|Numbered|Quote|Checklist)", "").test(s[0]) and not s[2].startsWith("@@")
            def map_s_2(s):
                def onclick_50():
                    ta.focus()
                    ta.setRangeText(s[2], ta.selectionStart, ta.selectionEnd, "end")
                    ta.dispatchEvent(Event("input"))
                return {"label": s[0], "icon": s[1], "sub": s[3], "onclick": onclick_50}
            return SNIPS.filter(keep_s_3).map(map_s_2)
        kt = FB.kdUI.toolbar(ta, {"blockItems": block_items_2}) if isKd else None
        prev = h("div", {"class": "kdseg kd-doc fileprev", "style": "display:none"})
        showP = False
        isDoc = ["kd", "md", "txt"].includes(FB.extOf(f.name))
        def footer_4(close):
            async def onclick_51():
                if await UI.confirm("Delete " + f.name + "?", "This file will be removed from Files.", "Delete", True):
                    FB.deleteFile(f.id)
                    close()
            def onclick_52(e):
                showP = not showP
                (hlw or ta).style.display = "none" if showP else ""
                if kt:
                    kt.tools.style.display = "none" if showP else ""
                prev.style.display = "" if showP else "none"
                if showP:
                    UI.kd(prev, ta.value)
                e.currentTarget.lastChild.textContent = "Edit" if showP else "Preview"
            def onclick_53():
                p = FB.fromCSV(f.name.replace(regex(r"\.[^.]+$", ""), ""), ta.value, None) if FB.extOf(f.name) == "csv" else FB.createPage({"title": f.name.replace(regex(r"^.*\/", ""), "").replace(regex(r"\.[^.]+$", ""), ""), "body": ta.value})
                close()
                go("#/p/" + p.id)
            def onclick_54():
                return UI.saveToDisk(f.name, ta.value, f.mime)
            def onclick_55():
                FB.writeFile(f.name, ta.value)
                UI.toast("Saved.")
                close()
            return [h("button", {"class": "btn danger", "onclick": onclick_51}, ico("trash")), h("span", {"class": "grow"}), h("button", {"class": "btn", "onclick": onclick_52}, ico("eye"), h("span", {"text": "Preview"})) if isDoc else None, h("button", {"class": "btn", "onclick": onclick_53}, ico("file-plus"), "Open as page"), h("button", {"class": "btn", "onclick": onclick_54}, ico("download"), "Save to computer"), h("button", {"class": "btn pri", "onclick": onclick_55}, "Save")]
        UI.modal(f.name, h("div", {"class": "fileed"}, kt.tools if kt else None, hlw or ta, prev), {"wide": True, "footer": footer_4})
    def filesView():
        el = h("div", {"class": "screen files"})
        def draw():
            el.textContent = ""
            files = FB.listFiles()
            async def onchange_3(e):
                for f in e.target.files:
                    try:
                        t = await f.text()
                        if regex(r"\.flowbin$", "i").test(f.name):
                            FB.importWorkspace(t, True)
                            UI.toast("Imported the workspace.")
                        else:
                            FB.writeFile(f.name, t)
                    except Exception as err:
                        UI.toast("Could not read " + f.name, {"bad": True})
            up = h("input", {"type": "file", "multiple": True, "style": "display:none", "onchange": onchange_3})
            def onclick_56():
                return up.click()
            async def onclick_57():
                n = await UI.ask("New file", "File name, like notes.kd", "untitled.kd", "Create")
                if n and n.trim():
                    r = FB.writeFile(n.trim(), "")
                    fileEditor(r.file)
            el.append(h("div", {"class": "scrhead"}, h("div", {}, h("h1", {"text": "Files"}), h("p", {"class": "muted", "text": "Everything you or the AI write to a file lives here: .kd, .md, .csv, .json, .html and more. Download anything to your computer."})), h("div", {"class": "row gap"}, up, h("button", {"class": "btn", "onclick": onclick_56}, ico("upload"), "Upload"), h("button", {"class": "btn pri", "onclick": onclick_57}, ico("plus"), "New file"))))
            if not files.length:
                el.append(h("div", {"class": "empty"}, h("img", {"class": "bunmark", "src": "brand/assets/bun-orange.svg", "width": 84, "height": 69, "alt": "Bun"}), h("p", {"text": "No files yet."}), h("p", {"class": "muted", "text": "Ask the AI: \"Write a project brief as a .kd file\"."})))
            else:
                def map_f(f):
                    def onclick_58():
                        return fileEditor(f)
                    def onclick_59():
                        return UI.saveToDisk(f.name, f.content, f.mime)
                    async def onclick_60():
                        if await UI.confirm("Delete " + f.name + "?", "This file will be removed.", "Delete", True):
                            FB.deleteFile(f.id)
                    return h("div", {"class": "frow"}, h("button", {"class": "fname", "onclick": onclick_58}, ico("table" if f.name.endsWith(".csv") else "file"), h("span", {"text": f.name})), h("span", {"class": "muted sm", "text": "by the AI" if f.by == "ai" else ""}), h("span", {"class": "muted sm", "text": (f.content.length / 1024).toFixed(1) + " KB" if f.content.length > 1024 else f.content.length + " B"}), h("span", {"class": "muted sm", "text": UI.ago(f.updated)}), h("button", {"class": "ibtn", "title": "Save to computer", "aria-label": "Save " + f.name + " to computer", "onclick": onclick_59}, ico("download")), h("button", {"class": "ibtn", "title": "Delete", "aria-label": "Delete " + f.name, "onclick": onclick_60}, ico("trash")))
                el.append(h("div", {"class": "ftable"}, files.map(map_f)))
        draw()
        def subscribe_fn_k_4(k):
            if not el.isConnected:
                if el._s:
                    off()
                return
            el._s = True
            if k == "file" or k == "restore":
                draw()
        off = FB.subscribe(subscribe_fn_k_4)
        return el
    def trashView():
        el = h("div", {"class": "screen"})
        def keep_p_5(p):
            return p.trashed and not (p.parent and FB.get(p.parent) and FB.get(p.parent).trashed)
        t = Object.values(FB.pages()).filter(keep_p_5)
        async def onclick_61():
            if await UI.confirm("Empty the Trash?", "These pages will be gone for good.", "Empty Trash", True):
                FB.emptyTrash()
                show()
        el.append(h("div", {"class": "scrhead"}, h("div", {}, h("h1", {"text": "Trash"}), h("p", {"class": "muted", "text": "Deleted pages wait here until you empty the Trash."})), h("button", {"class": "btn danger", "onclick": onclick_61}, ico("trash"), "Empty Trash") if t.length else None))
        if not t.length:
            el.append(h("div", {"class": "empty"}, h("img", {"class": "bunmark", "src": "brand/assets/bun-orange.svg", "width": 84, "height": 69, "alt": "Bun"}), h("p", {"text": "The Trash is empty."})))
        else:
            def map_p_5(p):
                def onclick_62():
                    FB.restorePage(p.id)
                    show()
                async def onclick_63():
                    if await UI.confirm("Delete \"" + p.title + "\" forever?", "This cannot be undone.", "Delete", True):
                        FB.deleteForever(p.id)
                        show()
                return h("div", {"class": "frow"}, h("a", {"class": "fname", "href": "#/p/" + p.id}, UI.pageIcon(p), h("span", {"text": p.title})), h("span", {"class": "muted sm", "text": UI.ago(p.trashedAt or p.updated)}), h("button", {"class": "btn sm", "onclick": onclick_62}, "Restore"), h("button", {"class": "btn sm danger", "onclick": onclick_63}, ico("trash")))
            el.append(h("div", {"class": "ftable"}, t.map(map_p_5)))
        return el
    # ---------- settings ----------
    mq = root.matchMedia("(prefers-color-scheme: light)") if root.matchMedia else None
    def applyTheme():
        pref = localStorage.getItem("flowbin_theme") or "dark"
        t = ("light" if mq and mq.matches else "dark") if pref == "system" else pref
        document.documentElement.dataset.theme = t
        if UI.kdTheme:
            UI.kdTheme(t == "dark")
        m = document.querySelector("meta[name=\"theme-color\"]")
        if m:
            m.setAttribute("content", "#ffffff" if t == "light" else "#050505")
    if mq and mq.addEventListener:
        def on_change_2():
            if localStorage.getItem("flowbin_theme") == "system":
                applyTheme()
        mq.addEventListener("change", on_change_2)
    def settingsView():
        el = h("div", {"class": "screen settings"})
        def sec(title, desc, *kids):
            return h("section", {"class": "card setc"}, h("h3", {"text": title}), h("p", {"class": "muted sm", "text": desc}) if desc else None, *kids)
        def row(label, ctl, note):
            return h("label", {"class": "srow"}, h("span", {}, h("b", {"text": label}), h("small", {"class": "muted", "text": note}) if note else None), ctl)
        theme = localStorage.getItem("flowbin_theme") or "dark"
        def fn_4():
            try:
                return (localStorage.getItem("flowbin_workspace_v1") or "").length
            except Exception as e:
                return 0
        usage = fn_4()
        def onclick_64():
            return FB.reminders.ask()
        def onchange_4(e):
            localStorage.setItem("flowbin_theme", e.target.value)
            applyTheme()
        def map_3([k, n]):
            return h("option", {"value": k, "selected": theme == k, "text": n})
        def onclick_65():
            return root.RadiiPlugins and RadiiPlugins.openManager("flowbin")
        def onclick_66():
            return UI.saveToDisk("workspace-" + FB.today() + ".flowbin", FB.exportWorkspace(), "application/json")
        def onclick_67():
            return UI.exportZip()
        def onclick_68():
            return UI.importDialog(None)
        def onclick_69():
            async def onchange_5(e):
                try:
                    t = await e.target.files[0].text()
                    merge = await UI.confirm("Import workspace", "Add it to what you have (OK), or cancel to keep things as they are.", "Add to my workspace")
                    if merge:
                        FB.importWorkspace(t, True)
                        UI.toast("Imported.")
                        show()
                except Exception as err:
                    UI.toast(err.message, {"bad": True})
            i = h("input", {"type": "file", "accept": ".flowbin,.json", "onchange": onchange_5})
            i.click()
        async def onclick_70():
            if await UI.confirm("Erase everything?", "All pages, databases, files, workflows and chats in this browser will be deleted. Export a backup first.", "Erase everything", True):
                FB.reset()
                go("#/")
        def map_4([k, d]):
            return [h("dt", {}, h("kbd", {"text": k})), h("dd", {"text": d})]
        el.append(h("div", {"class": "scrhead"}, h("div", {}, h("h1", {"text": "Settings"}))), accountSection(sec, row), sec("Reminders", "Flowbin reminds you about tasks that are due while it is open (after 9:00 each day).", row("Desktop notifications", h("button", {"class": "btn sm", "onclick": onclick_64}, "Turn on notifications"), "Currently: " + Notification.permission if root.Notification else "Not supported here")), sec("Appearance", "", row("Theme", h("select", {"class": "sel", "onchange": onchange_4}, [["dark", "Dark"], ["light", "Light"], ["system", "Match my device"]].map(map_3)))), sec("Plugins", "Plugins add commands and features to Flowbin. They are code that runs in this page, so only install ones you trust.", h("div", {"class": "row gap wrap"}, h("button", {"class": "btn", "onclick": onclick_65}, ico("settings"), "Manage plugins"))), sec("Your data", "Everything is saved in this browser (" + (usage / 1024).toFixed(0) + " KB used). Export a backup now and then.", h("div", {"class": "row gap wrap"}, h("button", {"class": "btn", "onclick": onclick_66}, ico("download"), "Export workspace (.flowbin)"), h("button", {"class": "btn", "onclick": onclick_67}, ico("download"), "Export as ZIP (pages, CSV, files)"), h("button", {"class": "btn", "onclick": onclick_68}, ico("upload"), "Import files"), h("button", {"class": "btn", "onclick": onclick_69}, ico("upload"), "Import"), h("button", {"class": "btn danger", "onclick": onclick_70}, ico("trash"), "Erase everything"))), sec("Keyboard", "", h("dl", {"class": "keys"}, [["Ctrl K", "Search and commands"], ["Ctrl J", "Open or close the AI"], ["Ctrl E", "Edit or finish editing a page"], ["Ctrl Alt N", "New page"], ["Ctrl Shift T", "Quick add a task"], ["/", "Block menu while writing"]].map(map_4))), sec("About", "", h("p", {"class": "muted sm"}, "Flowbin is part of Radii Office and is free software (Unlicense and CC0). Froggy, the Flowbin mascot, is licensed under CC0 (see the brand kit at /flowbin/brand/). Icons are from Vadivam (MIT). Pages are Keydown documents, files are plain text, and databases export as CSV.")))
        return el
    # ---------- search / command palette ----------
    def palette_2(initial):
        inp = h("input", {"class": "palin", "placeholder": "Search pages, rows and files, or type a command...", "aria-label": "Search", "value": initial or ""})
        res = h("div", {"class": "palres", "role": "listbox"})
        items = []
        sel = 0
        def fn_5():
            p = FB.createPage({})
            editing[p.id] = True
            go("#/p/" + p.id)
        def fn_6():
            d = FB.createDatabase({"title": "Untitled database", "properties": [{"name": "Status", "type": "status"}, {"name": "Date", "type": "date"}]})
            go("#/p/" + d.id)
        def fn_7():
            return quickTask()
        def fn_8():
            return go("#/workflows")
        def fn_9():
            return go("#/files")
        def fn_10():
            return go("#/settings")
        def fn_11():
            return go("#/")
        def fn_12():
            return go("#/trash")
        def fn_13():
            return go("#/graph")
        def fn_14():
            return UI.templateGallery(None)
        def fn_15():
            return UI.importDialog(None)
        def fn_16():
            return UI.exportZip()
        def fn_17():
            return UI.focusTimer()
        def fn_18():
            return UI.focusMode()
        def fn_19():
            r = FB.pageRoute()
            if r and FB.get(r).type == "page":
                UI.present(FB.get(r))
            else:
                UI.toast("Open a page first.", {"bad": True})
        def fn_20():
            localStorage.setItem("flowbin_theme", "light" if document.documentElement.dataset.theme == "dark" else "dark")
            applyTheme()
        def fn_21():
            return UI.shortcuts()
        cmds = [["file-plus", "New page", fn_5], ["table", "New database", fn_6], ["list-checks", "Quick add a task", fn_7], ["workflow", "Workflows", fn_8], ["folder", "Files", fn_9], ["settings", "Settings", fn_10], ["home", "Overview", fn_11], ["trash", "Trash", fn_12], ["git-branch", "Graph of pages", fn_13], ["layout-grid", "Browse templates", fn_14], ["upload", "Import files", fn_15], ["download", "Export everything as ZIP", fn_16], ["clock", "Focus timer", fn_17], ["expand", "Focus mode (just the page)", fn_18], ["play", "Present this page as slides", fn_19], ["sun", "Switch theme (dark and light)", fn_20], ["info", "Keyboard shortcuts", fn_21]]
        if root.RadiiPlugins:
            def each_c(c):
                def fn_22():
                    return RadiiPlugins.runCommand("flowbin", c.id)
                return cmds.push(["settings", c.label, fn_22])
            RadiiPlugins.commands("flowbin").forEach(each_c)
        m = UI.modal("Search", h("div", {}, inp, res), {"nofocus": False})
        m.box.classList.add("palette")
        def draw():
            q = inp.value.trim()
            items = []
            if q and regex(r"^#\S+$", "").test(q):
                tg = q.slice(1).toLowerCase()
                def keep_x_3(x):
                    def any_t2(t2):
                        return t2.startsWith(tg)
                    return not x.trashed and (x.tags or []).some(any_t2)
                def each_x_2(x):
                    def run_2():
                        return go("#/p/" + x.id)
                    return items.push({"icon": "table" if x.type == "database" else "file", "text": x.title, "sub": "#" + (x.tags or []).join(" #"), "run": run_2})
                Object.values(FB.pages()).filter(keep_x_3).slice(0, 12).forEach(each_x_2)
            elif q:
                qq = q
                only = ""
                tm = regex(r"\btype:(page|database|file|row)\b", "i").exec(qq)
                if tm:
                    only = tm[1].toLowerCase()
                    qq = qq.replace(tm[0], "").trim()
                def keep_r_4(r):
                    return not only or r.kind == only
                def each_r(r):
                    def run_3():
                        go("#/files") if r.kind == "file" else (go("#/p/" + r.db) if r.kind == "row" else go("#/p/" + r.id))
                    return items.push({"icon": "table" if r.kind == "row" else ("file" if r.kind == "file" else ("table" if r.kind == "database" else "file")), "text": r.title, "sub": "row in " + r.in if r.kind == "row" else r.snippet or r.kind, "run": run_3})
                FB.search(qq or " ", 30).filter(keep_r_4).slice(0, 12).forEach(each_r)
            else:
                def keep_p_6(p):
                    return not p.trashed
                def compare_a_2(a, b):
                    return b.updated - a.updated
                def each_p(p):
                    def run_4():
                        return go("#/p/" + p.id)
                    return items.push({"icon": "table" if p.type == "database" else "file", "text": p.title, "sub": "recent", "run": run_4})
                Object.values(FB.pages()).filter(keep_p_6).sort(compare_a_2).slice(0, 6).forEach(each_p)
            def keep_c(c):
                return not q or c[1].toLowerCase().includes(q.toLowerCase())
            def each_c_2(c):
                return items.push({"icon": c[0], "text": c[1], "sub": "command", "run": c[2]})
            cmds.filter(keep_c).forEach(each_c_2)
            sel = Math.min(sel, items.length - 1)
            res.textContent = ""
            def each_it(it, i):
                def onclick_71():
                    m.close()
                    it.run()
                return res.append(h("button", {"class": "palr" + (" on" if i == sel else ""), "role": "option", "onclick": onclick_71}, ico(it.icon), h("span", {"text": it.text}), h("small", {"text": it.sub})))
            items.forEach(each_it)
        def on_input_4():
            sel = 0
            draw()
        inp.addEventListener("input", on_input_4)
        def on_keydown_4(e):
            if e.key == "ArrowDown":
                e.preventDefault()
                sel = (sel + 1) % items.length
                draw()
            elif e.key == "ArrowUp":
                e.preventDefault()
                sel = (sel + items.length - 1) % items.length
                draw()
            elif e.key == "Enter":
                e.preventDefault()
                it = items[sel]
                if it:
                    m.close()
                    it.run()
        inp.addEventListener("keydown", on_keydown_4)
        draw()
    UI.palette = palette_2
    def quickTask():
        inp = h("input", {"class": "inp", "placeholder": "Call Sam tomorrow", "aria-label": "Task"})
        def footer_5(close):
            def onclick_72():
                return add(close)
            return [h("button", {"class": "btn", "text": "Cancel", "onclick": close}), h("button", {"class": "btn pri", "text": "Add task", "onclick": onclick_72})]
        m = UI.modal("Quick add a task", h("div", {"class": "form"}, inp, h("p", {"class": "muted sm", "text": "End with today, tomorrow, friday or +3d to set a due date."})), {"footer": footer_5})
        def add(close):
            t = inp.value.trim()
            if not t:
                return
            mm = regex(r"^(.*?)\s+(today|tomorrow|next week|monday|tuesday|wednesday|thursday|friday|saturday|sunday|\+\d+[dw])$", "i").exec(t)
            FB.addRows(FB.ensureTasks().id, [{"Name": mm[1], "Due": mm[2]} if mm else {"Name": t}])
            close()
            UI.toast("Task added.")
        def on_keydown_5(e):
            if e.key == "Enter":
                add(m.close)
        inp.addEventListener("keydown", on_keydown_5)
    # ---------- keys, boot ----------
    def on_keydown_6(e):
        mod = e.ctrlKey or e.metaKey
        k = e.key.toLowerCase()
        if mod and k == "k":
            e.preventDefault()
            UI.palette()
        elif mod and e.altKey and k == "n":
            e.preventDefault()
            p = FB.createPage({})
            editing[p.id] = True
            go("#/p/" + p.id)
        elif mod and e.shiftKey and k == "t":
            e.preventDefault()
            quickTask()
        elif mod and k == "e" and route.v == "page" and FB.get(route.id) and FB.get(route.id).type == "page":
            e.preventDefault()
            if editing[route.id]:
                del editing[route.id]
            else:
                editing[route.id] = True
            show()
    document.addEventListener("keydown", on_keydown_6)
    window.addEventListener("hashchange", show)
    def on_click_3(e):
        a = e.target.closest and e.target.closest("a[href^=\"#/\"]")
        if a:
            e.preventDefault()
            go(a.getAttribute("href"))
    document.addEventListener("click", on_click_3)
    async def boot():
        applyTheme()
        await FB.cloud.start()
        FB.load()
        app = h("div", {"id": "app"})
        side = h("nav", {"id": "side", "aria-label": "Sidebar"})
        main = h("main", {"id": "main"})
        def onclick_73():
            return document.body.classList.toggle("sideopen")
        def onclick_74():
            return UI.palette()
        top = h("div", {"class": "mobbar"}, h("button", {"class": "ibtn", "aria-label": "Menu", "onclick": onclick_73}, ico("menu")), h("b", {"text": "Flowbin"}), h("span", {"class": "grow"}), h("button", {"class": "ibtn", "aria-label": "Search", "onclick": onclick_74}, ico("search")))
        def onclick_75():
            return document.body.classList.remove("sidehid")
        def onclick_76():
            return document.body.classList.remove("sideopen")
        app.append(top, side, main, h("button", {"class": "showside ibtn", "title": "Show the sidebar", "aria-label": "Show the sidebar", "onclick": onclick_75}, ico("panel-left")), h("div", {"class": "scrim", "onclick": onclick_76}))
        document.body.append(app)
        def subscribe_fn_k_5(k):
            if ["page-new", "page-edit", "page-move", "page-trash", "page-restore", "page-delete", "restore"].includes(k):
                clearTimeout(boot._t)
                boot._t = setTimeout(drawSide, 40)
            if k == "restore":
                show()
            if k == "activity" or k == "members":
                clearTimeout(boot._t2)
                boot._t2 = setTimeout(drawSide, 60)
            if k == "quota":
                UI.toast("This browser is out of room for Flowbin. Export a backup and delete some files.", {"bad": True, "ms": 8000})
        FB.subscribe(subscribe_fn_k_5)
        FB.workflowsApi.start()
        FB.cloud.ready()
        FB.reminders.start()
        # designs sent from Pally arrive as new pages
        try:
            q = JSON.parse(localStorage.getItem("pally_to_flowbin") or "[]")
            if q.length:
                localStorage.removeItem("pally_to_flowbin")
                let last
                def each_d(d):
                    last = FB.createPage({"title": d.title, "icon": "🎨", "body": d.body})
                q.forEach(each_d)
                if last:
                    location.hash = "#/p/" + last.id
        except Exception as e:
            pass
        # a design sent from Pally on its own address arrives as a message
        if window.opener and regex(r"[?&]from=pally", "").test(location.search):
            def on_message(ev):
                if ev.origin != "https://pally.radii-office.com" or not ev.data or ev.data.t != "pally-design" or not ev.data.item:
                    return
                d = ev.data.item
                pg = FB.createPage({"title": String(d.title or "Pally design").slice(0, 120), "icon": "🎨", "body": String(d.body or "").slice(0, 5000000)})
                location.hash = "#/p/" + pg.id
            window.addEventListener("message", on_message)
            try:
                window.opener.postMessage({"t": "flowbin-ready"}, "https://pally.radii-office.com")
            except Exception as e:
                pass
        show()
        if "serviceWorker" in navigator and location.protocol.startsWith("http"):
            # offline.js handles caching for the suite
            pass
    def page_route():
        return route.id if route.v == "page" else None
    FB.pageRoute = page_route
    root.Flowbin.boot = boot
    FB.show = show
    def set_editing(id, v):
        if v:
            editing[id] = True
        else:
            del editing[id]
    FB.setEditing = set_editing
    if document.readyState == "loading":
        document.addEventListener("DOMContentLoaded", boot)
    else:
        boot()
fn_root_4pbr(window if typeof(window) != "undefined" else globalThis)
