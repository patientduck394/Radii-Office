# radix: js
# Flowbin collaboration screens (Unlicense / CC0): who is here, the team and its agents, activity, mentions and comments.
def fn_root_kw15(root):
    use strict
    FB = root.Flowbin
    UI = FB.ui
    h = UI.h
    ico = UI.ico
    def C():
        return FB.cloud
    def initial(n):
        return String(n or "?").trim()[0].toUpperCase()
    COLORS = ["#6fd42f", "#ffffff", "#9aa0a6", "#e0b340", "#8be84e", "#c4c4c4"]
    def colorOf(s):
        x = 0
        for c in String(s):
            x = x * 31 + c.charCodeAt(0) >>> 0
        return COLORS[x % COLORS.length]
    def avatar_2(name, o):
        o = o or {}
        return h("span", {"class": "av" + (" agent" if o.agent else "") + (" sm" if o.sm else ""), "title": name + (" (agent)" if o.agent else ""), "style": "" if o.agent else "--avc:" + colorOf(name)}, ico("bot") if o.agent else initial(name))
    UI.avatar = avatar_2
    def nameOfKey(key, a):
        return a.title or ("a page" if key[0] == "p" else ("a row" if key[0] == "r" else ("a file" if key[0] == "f" else ("a comment" if key[0] == "c" else "an item"))))
    def openKey(key):
        parts = key.split(":")
        if parts[0] == "p" and FB.get(parts[1]):
            UI.go("#/p/" + parts[1])
        elif parts[0] == "r" and FB.get(parts[1]):
            UI.go("#/p/" + parts[1])
        elif parts[0] == "c":
            c = (FB.ws().comments or {})[parts[1]]
            if c and FB.get(c.page):
                UI.go("#/p/" + c.page)
        elif parts[0] == "f":
            UI.go("#/files")
        elif parts[0] == "w":
            UI.go("#/workflows")
    # ---------- who is on this page ----------
    def faces_2(pageId):
        box = h("span", {"class": "faces", "aria-label": "People and agents on this page"})
        def draw():
            box.textContent = ""
            if C().mode != "cloud":
                return
            here = C().others(pageId)
            seen = Set()
            for p in here:
                if seen.has(p.id):
                    continue
                seen.add(p.id)
                def any_x(x):
                    return x.id == p.id and x.editing
                editing = here.some(any_x)
                box.append(h("span", {"class": "face" + (" typing" if editing else "")}, UI.avatar(p.name), h("i", {"class": "pen", "title": p.name + " is typing"}) if editing else None))
                box.lastChild.title = p.name + (" is editing" if editing else " is here")
            def keep_p(p):
                return p.agent and p.agent.busy and String(p.id) != String(C().user.id)
            bots = C().presence.filter(keep_p)
            for p in bots:
                box.append(h("span", {"class": "face typing", "title": "Flowbin AI is working for " + p.name}, UI.avatar("AI", {"agent": True}), h("i", {"class": "pen"})))
            for a in C().members.agents or []:
                if a.last_seen and Date.now() - a.last_seen < 90000:
                    box.append(h("span", {"class": "face typing", "title": a.name + " (agent) was active just now"}, UI.avatar(a.name, {"agent": True}), h("i", {"class": "pen"})))
        draw()
        def subscribe_fn_k(k):
            if not box.isConnected:
                if box._s:
                    off()
                return
            box._s = True
            if k == "presence" or k == "members":
                draw()
        off = FB.subscribe(subscribe_fn_k)
        return box
    UI.faces = faces_2
    # ---------- workspace switcher ----------
    def ws_switcher():
        c = C()
        if c.mode != "cloud":
            return None
        def find_x(x):
            return x.id == c.wid
        sp = c.spaces.find(find_x) or {}
        def onclick_2(e):
            def map_s(s):
                def onclick_3():
                    if s.id != c.wid:
                        c.switchTo(s.id)
                return {"label": s.name, "icon": "home" if s.personal else "users", "sub": s.role, "checked": s.id == c.wid, "onclick": onclick_3}
            def onclick_4():
                return UI.go("#/team")
            async def onclick_5():
                n = await UI.ask("New shared workspace", "Name", "Team workspace", "Create")
                if not n or not n.trim():
                    return
                try:
                    r = await c.api("/api/workspaces", "POST", {"name": n.trim()})
                    c.switchTo(r.id)
                except Exception as err:
                    UI.toast(err.message, {"bad": True})
            UI.menu(e.currentTarget, c.spaces.map(map_s).concat([{"sep": True}, {"label": "Team and agents", "icon": "users", "onclick": onclick_4}, {"label": "New shared workspace", "icon": "plus", "onclick": onclick_5}]))
        return h("button", {"class": "wsbtn", "title": "Switch workspace", "onclick": onclick_2}, h("span", {"class": "wsname", "text": c.name or "Workspace"}), h("small", {"class": "wsrole", "text": "Personal" if c.personal else c.members.people.length + " people" + (" + " + c.members.agents.length + " agents" if c.members.agents.length else "")}), UI.chev(False))
    UI.wsSwitcher = ws_switcher
    # ---------- activity ----------
    def sentence(a):
        who = a.actor_name
        verb = {"created": "created", "edited": "edited", "deleted": "deleted", "trashed": "moved to the Trash"}[a.verb] or a.verb
        what = {"p": "page", "r": "row", "f": "file", "w": "workflow", "c": "comment"}[a.kind] or "item"
        return [h("b", {"text": who}), " " + verb + " " + what + " ", h("span", {"class": "at", "text": nameOfKey(a.key, a)})]
    def activity_view():
        el = h("div", {"class": "screen act"})
        tab = "all"
        def draw():
            el.textContent = ""
            c = C()
            def map_2([k, t]):
                def onclick_6():
                    tab = k
                    draw()
                return h("button", {"class": "vtab" + (" on" if tab == k else ""), "onclick": onclick_6}, t)
            el.append(h("div", {"class": "scrhead"}, h("div", {}, h("h1", {"text": "Activity"}), h("p", {"class": "muted", "text": "What people and agents changed in " + c.name + ", as it happens." if c.mode == "cloud" else "Sign in to a Flowbin account to see what your team and agents change."}))), h("div", {"class": "vtabs"}, [["all", "All activity"], ["mentions", "Mentions and assignments"]].map(map_2)))
            if c.mode != "cloud":
                el.append(h("div", {"class": "empty"}, h("img", {"class": "bunmark", "src": "brand/assets/bun-orange.svg", "width": 84, "height": 69, "alt": "Bun"}), h("p", {"text": "Activity appears here in a shared workspace."})))
                return
            list = h("div", {"class": "ftable acts"})
            el.append(list)
            if tab == "all":
                if not c.activity.length:
                    list.append(h("p", {"class": "muted pad", "text": "Nothing has changed yet."}))
                for a in c.activity:
                    def onclick_7():
                        return openKey(a.key)
                    list.append(h("button", {"class": "actrow", "onclick": onclick_7}, UI.avatar(a.actor_name, {"agent": a.actor_kind == "agent"}), h("span", {"class": "sent"}, sentence(a)), h("span", {"class": "tagc c-green", "text": "agent"}) if a.actor_kind == "agent" else None, h("small", {"class": "muted", "text": UI.ago(a.at)})))
            else:
                list.append(h("p", {"class": "muted pad", "text": "Loading..."}))
                def then_r(r):
                    list.textContent = ""
                    if not r.items.length:
                        list.append(h("p", {"class": "muted pad", "text": "No one has mentioned you or assigned you anything."}))
                    for i in r.items:
                        def onclick_8():
                            if i.space_id != c.wid:
                                c.switchTo(i.space_id)
                            else:
                                openKey(i.ref or "")
                        list.append(h("button", {"class": "actrow" + ("" if i.read else " unread"), "onclick": onclick_8}, UI.avatar(i.from_name), h("span", {"class": "sent"}, h("b", {"text": i.from_name}), " assigned you a task: " if i.kind == "assigned" else (" on review: " if i.kind == "review" else " mentioned you: "), h("span", {"class": "at", "text": i.title or i.text})), h("small", {"class": "muted", "text": i.space_name + " · " + UI.ago(i.at)})))
                    def on_error():
                        pass
                    c.api("/api/inbox/read", "POST", {}).catch(on_error)
                def on_error_2(e):
                    list.textContent = e.message
                c.api("/api/inbox").then(then_r).catch(on_error_2)
        draw()
        c0(el, draw)
        C().markSeen()
        return el
    UI.activityView = activity_view
    def c0(el, draw):
        def subscribe_fn_k_2(k):
            if not el.isConnected:
                if el._s:
                    off()
                return
            el._s = True
            if k == "activity":
                C().markSeen()
                draw()
        off = FB.subscribe(subscribe_fn_k_2)
    # ---------- the team: people, invites, agents ----------
    def connectHelp(token, name):
        origin = location.origin
        cmd = "claude mcp add --transport http flowbin " + origin + "/mcp --header \"Authorization: Bearer " + token + "\""
        cfg = JSON.stringify({"mcpServers": {"flowbin": {"type": "http", "url": origin + "/mcp", "headers": {"Authorization": "Bearer " + token}}}}, None, 2)
        curl = "curl -s " + origin + "/api/agent/tool \\\n  -H \"Authorization: Bearer " + token + "\" -H \"content-type: application/json\" \\\n  -d '{\"name\":\"get_overview\",\"input\":{}}'"
        def code(t):
            return h("pre", {"class": "code", "text": t})
        return h("div", {"class": "form"}, h("p", {"class": "mtext", "text": "Copy this token now. For safety it is shown only once."}), h("div", {"class": "recbox", "text": token}), h("h4", {"text": "Claude Code (MCP)"}), code(cmd), h("h4", {"text": "Any MCP client"}), code(cfg), h("h4", {"text": "Plain HTTP"}), code(curl), h("p", {"class": "muted sm", "text": name + " appears in the team list, in presence and in the activity feed, and can be @mentioned in comments. Start it with the get_inbox tool to see what people asked."}))
    def team_view():
        el = h("div", {"class": "screen team"})
        async def draw():
            c = C()
            el.textContent = ""
            if c.mode != "cloud":
                el.append(h("div", {"class": "scrhead"}, h("div", {}, h("h1", {"text": "Team"}), h("p", {"class": "muted", "text": "Shared workspaces need a Flowbin account."}))), h("a", {"class": "btn pri", "href": "https://flowbin.radii-office.com/app"}, "Sign in at flowbin.radii-office.com"))
                return
            def find_x_2(x):
                return x.id == c.wid
            sp = c.spaces.find(find_x_2) or {}
            owner = c.role == "owner"
            async def onclick_9():
                n = await UI.ask("Rename workspace", "Name", c.name)
                if n and n.trim():
                    await c.api("/api/w/" + c.wid, "PATCH", {"name": n.trim()})
                    c.name = n.trim()
                    c.switchTo(c.wid)
            el.append(h("div", {"class": "scrhead"}, h("div", {}, h("h1", {"text": c.name}), h("p", {"class": "muted", "text": ("Your personal workspace" if c.personal else "Shared workspace") + " · you are " + ("the owner" if owner else ("an editor" if c.role == "editor" else ("a commenter" if c.role == "commenter" else "a viewer")))})), h("button", {"class": "btn", "onclick": onclick_9}, ico("pencil"), "Rename") if owner and not c.personal else None))
            # people
            people = h("section", {"class": "card"}, h("h3", {"text": "People"}))
            for p in c.members.people:
                async def onchange_2(e):
                    await c.api("/api/w/" + c.wid + "/members/" + p.id, "PATCH", {"staff": e.target.checked})
                async def onchange_3(e):
                    await c.api("/api/w/" + c.wid + "/members/" + p.id, "PATCH", {"role": e.target.value})
                    draw()
                def map_3([k, t]):
                    return h("option", {"value": k, "selected": p.role == k, "text": t})
                async def onclick_10():
                    if not await UI.confirm("Leave this workspace?" if String(p.id) == String(c.user.id) else "Remove " + p.display + "?", "They will lose access to this workspace.", "Remove", True):
                        return
                    await c.api("/api/w/" + c.wid + "/members/" + p.id, "DELETE")
                    if String(p.id) == String(c.user.id):
                        location.href = location.pathname
                    else:
                        draw()
                people.append(h("div", {"class": "prow"}, UI.avatar(p.display), h("span", {"class": "pn"}, h("b", {"text": p.display}), h("small", {"text": "@" + p.username})), h("label", {"class": "checkrow sm", "title": "Staff can read everything sent to Inbooks in Docslist"}, Object.assign(h("input", {"type": "checkbox", "aria-label": p.display + " is staff", "onchange": onchange_2}), {"checked": not not p.staff}), h("span", {"text": "Staff"})) if owner and p.role != "owner" else (h("span", {"class": "tagc c-blue", "text": "staff"}) if p.staff or p.role == "owner" else None), h("select", {"class": "sel sm", "aria-label": "Role of " + p.display, "onchange": onchange_3}, [["editor", "Can edit"], ["commenter", "Can comment"], ["viewer", "Can view"]].map(map_3)) if owner and p.role != "owner" else h("span", {"class": "tagc " + ("c-green" if p.role == "owner" else "c-gray"), "text": p.role}), h("button", {"class": "ibtn", "title": "Leave" if String(p.id) == String(c.user.id) else "Remove", "aria-label": "Remove " + p.display, "onclick": onclick_10}, ico("x")) if owner and p.role != "owner" or String(p.id) == String(c.user.id) and p.role != "owner" else None))
            if owner:
                un = h("input", {"class": "inp sm", "placeholder": "Add by username", "aria-label": "Add by username"})
                async def onclick_11():
                    try:
                        await c.api("/api/w/" + c.wid + "/members", "POST", {"username": un.value, "role": "editor"})
                        un.value = ""
                        draw()
                    except Exception as e:
                        UI.toast(e.message, {"bad": True})
                def onclick_12():
                    return inviteDialog(draw)
                people.append(h("div", {"class": "row gap wrap addp"}, un, h("button", {"class": "btn sm", "onclick": onclick_11}, ico("plus"), "Add"), h("span", {"class": "grow"}), h("button", {"class": "btn sm pri", "onclick": onclick_12}, ico("link"), "Invite link")))
                try:
                    inv = (await c.api("/api/w/" + c.wid + "/invites")).invites
                    for i in inv:
                        def onclick_13():
                            copy(location.origin + "/app?join=" + i.code)
                        async def onclick_14():
                            await c.api("/api/w/" + c.wid + "/invites/" + i.code, "DELETE")
                            draw()
                        people.append(h("div", {"class": "prow inv"}, ico("link"), h("span", {"class": "pn"}, h("b", {"text": "Invite link (" + i.role + ")"}), h("small", {"text": "expires " + Date(i.expires).toLocaleDateString()})), h("button", {"class": "btn sm", "onclick": onclick_13}, "Copy link"), h("button", {"class": "ibtn", "title": "Revoke", "aria-label": "Revoke invite", "onclick": onclick_14}, ico("x"))))
                except Exception as e:
                    # none
                    pass
            el.append(people)
            # agents
            agents = h("section", {"class": "card"}, h("h3", {"text": "Agents"}), h("p", {"class": "muted sm", "text": "Agents are collaborators that are not people: Claude Code, scripts and any MCP client. They get their own name, read and write the same pages and databases, show up in presence and the activity feed, and can be @mentioned or assigned tasks. The built-in Flowbin AI works for whoever is using it."}))
            if not c.members.agents.length:
                agents.append(h("p", {"class": "muted sm", "text": "No outside agents yet."}))
            for a in c.members.agents:
                async def onclick_15():
                    if await UI.confirm("Remove " + a.name + "?", "Its token stops working immediately.", "Remove", True):
                        await c.api("/api/w/" + c.wid + "/agents/" + a.id, "DELETE")
                        draw()
                agents.append(h("div", {"class": "prow"}, UI.avatar(a.name, {"agent": True}), h("span", {"class": "pn"}, h("b", {"text": a.name}), h("small", {"text": "@" + a.slug + " · " + ("active " + UI.ago(a.last_seen) if a.last_seen else "never connected")})), h("span", {"class": "tagc c-gray", "text": "read only" if a.role == "viewer" else "can edit"}), h("button", {"class": "ibtn", "title": "Remove agent", "aria-label": "Remove " + a.name, "onclick": onclick_15}, ico("x")) if owner else None))
            if owner:
                def onclick_16():
                    return agentDialog(draw)
                agents.append(h("div", {"class": "row gap"}, h("button", {"class": "btn pri", "onclick": onclick_16}, ico("bot"), "Add an agent")))
            el.append(agents)
            if UI.teamsCard:
                el.append(UI.teamsCard(draw))
            if owner and not c.personal:
                async def onclick_17():
                    if not await UI.confirm("Delete \"" + c.name + "\"?", "Every page, database, file and comment in it is deleted for everyone. This cannot be undone.", "Delete workspace", True):
                        return
                    await c.api("/api/w/" + c.wid, "DELETE")
                    try:
                        localStorage.removeItem("flowbin_last_u" + c.user.id)
                        localStorage.removeItem("flowbin_ws_" + c.wid)
                    except Exception as e:
                        # fine
                        pass
                    location.href = location.pathname
                el.append(h("section", {"class": "card"}, h("h3", {"text": "Danger zone"}), h("button", {"class": "btn danger", "onclick": onclick_17}, ico("trash"), "Delete this workspace")))
        def on_error_3(e):
            el.append(h("p", {"class": "bad", "text": e.message}))
        draw().catch(on_error_3)
        def subscribe_fn_k_3(k):
            if not el.isConnected:
                if el._s:
                    off()
                return
            el._s = True
            if k == "members":
                clearTimeout(el._t)
                def later():
                    if el.isConnected:
                        def on_error_4():
                            pass
                        draw().catch(on_error_4)
                el._t = setTimeout(later, 120)
        off = FB.subscribe(subscribe_fn_k_3)
        return el
    UI.teamView = team_view
    def copy(t):
        try:
            navigator.clipboard.writeText(t)
            UI.toast("Copied.")
        except Exception as e:
            UI.toast("Could not copy.", {"bad": True})
    def inviteDialog(done):
        def map_4([k, t]):
            return h("option", {"value": k, "text": t})
        role = h("select", {"class": "sel", "aria-label": "Role"}, [["editor", "Can edit"], ["commenter", "Can comment"], ["viewer", "Can view"]].map(map_4))
        def footer_2(close):
            async def onclick_18():
                try:
                    r = await C().api("/api/w/" + C().wid + "/invites", "POST", {"role": role.value})
                    close()
                    link = location.origin + "/app?join=" + r.code
                    def footer_3(c2):
                        def onclick_19():
                            return copy(link)
                        def onclick_20():
                            c2()
                            done()
                        return [h("button", {"class": "btn", "onclick": onclick_19}, "Copy link"), h("button", {"class": "btn pri", "text": "Done", "onclick": onclick_20})]
                    UI.modal("Invite link", h("div", {"class": "form"}, h("div", {"class": "recbox sm", "text": link})), {"footer": footer_3})
                except Exception as e:
                    UI.toast(e.message, {"bad": True})
            return [h("button", {"class": "btn", "text": "Cancel", "onclick": close}), h("button", {"class": "btn pri", "text": "Create link", "onclick": onclick_18})]
        UI.modal("Invite people", h("div", {"class": "form"}, h("p", {"class": "mtext", "text": "Anyone with the link who signs in or creates an account joins this workspace. The link works for 7 days."}), role), {"footer": footer_2})
    def agentDialog(done):
        name = h("input", {"class": "inp", "placeholder": "Agent name, for example Atlas", "aria-label": "Agent name", "maxlength": 30})
        def map_5([k, t]):
            return h("option", {"value": k, "text": t})
        role = h("select", {"class": "sel", "aria-label": "Access"}, [["editor", "Can read and edit"], ["viewer", "Read only"]].map(map_5))
        def footer_4(close):
            async def onclick_21():
                try:
                    r = await C().api("/api/w/" + C().wid + "/agents", "POST", {"name": name.value, "role": role.value})
                    close()
                    def footer_5(c2):
                        def onclick_22():
                            return copy(r.token)
                        def onclick_23():
                            c2()
                            done()
                        return [h("button", {"class": "btn", "onclick": onclick_22}, "Copy token"), h("button", {"class": "btn pri", "text": "Done", "onclick": onclick_23})]
                    UI.modal(r.name + " is ready", connectHelp(r.token, r.name), {"wide": True, "footer": footer_5})
                except Exception as e:
                    UI.toast(e.message, {"bad": True})
            return [h("button", {"class": "btn", "text": "Cancel", "onclick": close}), h("button", {"class": "btn pri", "text": "Create agent", "onclick": onclick_21})]
        UI.modal("Add an agent", h("div", {"class": "form"}, h("p", {"class": "mtext", "text": "Give the agent a name people will recognize. You get a token for it to connect with."}), name, role), {"footer": footer_4})
    # ---------- comments on a page ----------
    def comments_panel(pageId):
        box = h("section", {"class": "comments"})
        def draw():
            cs = FB.commentsOf(pageId)
            c = C()
            names = []
            if c.mode == "cloud":
                for p in c.members.people:
                    names.push([p.username, p.display, False])
                for a in c.members.agents:
                    names.push([a.slug, a.name, True])
                for t in FB.settings().teams or []:
                    names.push([t.slug or t.name.toLowerCase().replace(regex(r"[^a-z0-9._-]+", "g"), "-"), t.name + " (team)", False])
            box.textContent = ""
            keep = box._draft or ""
            box.append(h("h4", {}, "Comments" + (" (" + cs.length + ")" if cs.length else "")))
            for cm in cs:
                def onclick_24():
                    FB.setComment(cm.id, {"resolved": not cm.resolved})
                def onclick_25():
                    return FB.deleteComment(cm.id)
                box.append(h("div", {"class": "cm" + (" done" if cm.resolved else "")}, UI.avatar(cm.by.n, {"agent": cm.by.k == "agent", "sm": True}), h("div", {"class": "cmb"}, h("div", {"class": "cmh"}, h("b", {"text": cm.by.n}), h("span", {"class": "tagc c-green", "text": "agent"}) if cm.by.k == "agent" else None, h("small", {"class": "muted", "text": UI.ago(cm.at)})), h("div", {"class": "cmt"}, mentionize(cm.text)), UI.reactBar(cm) if UI.reactBar else None, h("div", {"class": "cma"}, h("button", {"class": "tlink", "onclick": onclick_24}, "Reopen" if cm.resolved else "Resolve"), h("button", {"class": "tlink", "onclick": onclick_25}, "Delete") if not c.user or cm.by.n == (c.user and c.user.display) or c.role == "owner" else None))))
            if c.canComment and not c.canComment():
                return
            ta = h("textarea", {"class": "inp cmin", "rows": 2, "placeholder": "Write a comment. Type @ to mention a person or an agent." if names.length else "Write a comment", "aria-label": "New comment"})
            ta.value = keep
            pop = h("div", {"class": "menu mention", "style": "display:none"})
            sel = 0
            opts = []
            def send():
                const t = ta.value.trim()
                if not t:
                    return
                try:
                    FB.addComment({"page": pageId, "text": t, "by": {"k": "user", "n": c.user and c.user.display or "You"}})
                    ta.value = ""
                    box._draft = ""
                except Exception as e:
                    UI.toast(e.message, {"bad": True})
            def upd():
                pos = ta.selectionStart
                m = regex(r"(^|\s)@([\w.-]*)$", "").exec(ta.value.slice(0, pos))
                box._draft = ta.value
                if not m or not names.length:
                    pop.style.display = "none"
                    return
                q = m[2].toLowerCase()
                def keep_n(n):
                    return n[0].includes(q) or n[1].toLowerCase().includes(q)
                opts = names.filter(keep_n).slice(0, 6)
                if not opts.length:
                    pop.style.display = "none"
                    return
                sel = Math.min(sel, opts.length - 1)
                pop.style.display = ""
                pop.textContent = ""
                def each_o(o, i):
                    def onmousedown_2(e):
                        e.preventDefault()
                        pick(i)
                    return pop.append(h("button", {"class": "mitem" + (" on" if i == sel else ""), "onmousedown": onmousedown_2}, UI.avatar(o[1], {"agent": o[2], "sm": True}), h("span", {"text": o[1]}), h("small", {"text": "@" + o[0]})))
                opts.forEach(each_o)
            def pick(i):
                o = opts[i]
                pos = ta.selectionStart
                before = ta.value.slice(0, pos).replace(regex(r"@[\w.-]*$", ""), "@" + o[0] + " ")
                ta.value = before + ta.value.slice(pos)
                ta.setSelectionRange(before.length, before.length)
                pop.style.display = "none"
                ta.focus()
                box._draft = ta.value
            ta.addEventListener("input", upd)
            def on_keydown(e):
                if pop.style.display != "none":
                    if e.key == "ArrowDown":
                        e.preventDefault()
                        sel = (sel + 1) % opts.length
                        upd()
                        return
                    if e.key == "ArrowUp":
                        e.preventDefault()
                        sel = (sel + opts.length - 1) % opts.length
                        upd()
                        return
                    if e.key == "Enter" or e.key == "Tab":
                        e.preventDefault()
                        pick(sel)
                        return
                    if e.key == "Escape":
                        pop.style.display = "none"
                        return
                if e.key == "Enter" and (e.ctrlKey or e.metaKey):
                    e.preventDefault()
                    send()
            ta.addEventListener("keydown", on_keydown)
            box.append(h("div", {"class": "cmnew"}, ta, pop, h("div", {"class": "row gap end"}, h("small", {"class": "muted", "text": "Ctrl+Enter to send"}), h("button", {"class": "btn sm pri", "onclick": send}, "Comment"))))
        def mentionize(t):
            f = document.createDocumentFragment()
            def each_s(s):
                return f.append(h("span", {"class": "mention-chip", "text": s}) if regex(r"^@[\w.-]+$", "").test(s) else document.createTextNode(s))
            String(t).split(regex(r"(@[\w.-]+)", "")).forEach(each_s)
            return f
        draw()
        def subscribe_fn_k_4(k, info):
            if not box.isConnected:
                if box._s:
                    off()
                return
            box._s = True
            if k == "comment" and (info == pageId or not info) and not box.contains(document.activeElement):
                draw()
            elif k == "comment" and info == pageId:
                n = FB.commentsOf(pageId).length
                if n != box._n:
                    # someone else commented while I type: keep my draft
                    a = box.querySelector(".cmin")
                    box._draft = a.value if a else ""
                    draw()
            box._n = FB.commentsOf(pageId).length
        off = FB.subscribe(subscribe_fn_k_4)
        box._n = FB.commentsOf(pageId).length
        return box
    UI.commentsPanel = comments_panel
fn_root_kw15(window if typeof(window) != "undefined" else globalThis)
