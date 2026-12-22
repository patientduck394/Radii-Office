# radix: js
# Flowbin collaboration screens (Unlicense / CC0): who is here, the team and its agents, activity, mentions and comments.
def _cbkw15_1(root):
    js("'use strict'")
    FB = root.Flowbin
    UI = FB.ui
    h = UI.h
    ico = UI.ico
    C = lambda: FB.cloud
    initial = lambda n: String(n or "?").trim()[0].toUpperCase()
    COLORS = ["#6fd42f", "#ffffff", "#9aa0a6", "#e0b340", "#8be84e", "#c4c4c4"]
    @arrow
    def _cbkw15_2(s):
        x = 0
        for c in String(s):
            js(r"""x = (x * 31 + c.charCodeAt(0)) >>> 0;""")
        return COLORS[x % COLORS.length]
    colorOf = _cbkw15_2
    @arrow
    def _cbkw15_3(name, o):
        o = o or {}
        return h("span", {"class": ("av" + (" agent" if o.agent else "")) + (" sm" if o.sm else ""), "title": name + (" (agent)" if o.agent else ""), "style": "" if o.agent else ("--avc:" + colorOf(name))}, ico("bot") if o.agent else initial(name))
    UI.avatar = _cbkw15_3
    nameOfKey = lambda key, a: a.title or ("a page" if (key[0] == "p") else ("a row" if (key[0] == "r") else ("a file" if (key[0] == "f") else ("a comment" if (key[0] == "c") else "an item"))))
    def openKey(key):
        parts = key.split(":")
        if (parts[0] == "p") and FB.get(parts[1]):
            UI.go("#/p/" + parts[1])
        elif (parts[0] == "r") and FB.get(parts[1]):
            UI.go("#/p/" + parts[1])
        elif parts[0] == "c":
            const c = (FB.ws().comments or {})[parts[1]]
            if c and FB.get(c.page):
                UI.go("#/p/" + c.page)
        elif parts[0] == "f":
            UI.go("#/files")
        elif parts[0] == "w":
            UI.go("#/workflows")
    # ---------- who is on this page ----------
    def _cbkw15_4(pageId):
        box = h("span", {"class": "faces", "aria-label": "People and agents on this page"})
        @arrow
        def _cbkw15_5():
            box.textContent = ""
            if C().mode != "cloud":
                return
            here = C().others(pageId)
            seen = new Set()
            for p in here:
                if seen.has(p.id):
                    continue
                seen.add(p.id)
                const editing = here.some(lambda x: (x.id == p.id) and x.editing)
                box.append(h("span", {"class": "face" + (" typing" if editing else "")}, UI.avatar(p.name), h("i", {"class": "pen", "title": p.name + " is typing"}) if editing else None))
                box.lastChild.title = p.name + (" is editing" if editing else " is here")
            bots = C().presence.filter(lambda p: (p.agent and p.agent.busy) and (String(p.id) != String(C().user.id)))
            for p in bots:
                box.append(h("span", {"class": "face typing", "title": "Flowbin AI is working for " + p.name}, UI.avatar("AI", {"agent": True}), h("i", {"class": "pen"})))
            for a in C().members.agents or []:
                if a.last_seen and ((Date.now() - a.last_seen) < 90000):
                    box.append(h("span", {"class": "face typing", "title": a.name + " (agent) was active just now"}, UI.avatar(a.name, {"agent": True}), h("i", {"class": "pen"})))
        draw = _cbkw15_5
        draw()
        @arrow
        def _cbkw15_6(k):
            if not box.isConnected:
                if box._s:
                    off()
                return
            box._s = True
            if (k == "presence") or (k == "members"):
                draw()
        off = FB.subscribe(_cbkw15_6)
        return box
    UI.faces = _cbkw15_4
    # ---------- workspace switcher ----------
    def _cbkw15_7():
        c = C()
        if c.mode != "cloud":
            return None
        sp = c.spaces.find(lambda x: x.id == c.wid) or {}
        @arrow
        def _cbkw15_8(e):
            @arrow
            def _cbkw15_10(s):
                @arrow
                def _cbkw15_11():
                    if s.id != c.wid:
                        c.switchTo(s.id)
                return {"label": s.name, "icon": "home" if s.personal else "users", "sub": s.role, "checked": s.id == c.wid, "onclick": _cbkw15_11}
            @arrow
            async def _cbkw15_12():
                n = await UI.ask("New shared workspace", "Name", "Team workspace", "Create")
                if (not n) or (not n.trim()):
                    return
                try:
                    const r = await c.api("/api/workspaces", "POST", {"name": n.trim()})
                    c.switchTo(r.id)
                except Exception as err:
                    UI.toast(err.message, {"bad": True})
            UI.menu(e.currentTarget, c.spaces.map(_cbkw15_10).concat([{"sep": True}, {"label": "Team and agents", "icon": "users", "onclick": lambda: UI.go("#/team")}, {"label": "New shared workspace", "icon": "plus", "onclick": _cbkw15_12}]))
        return h("button", {"class": "wsbtn", "title": "Switch workspace", "onclick": _cbkw15_8}, h("span", {"class": "wsname", "text": c.name or "Workspace"}), h("small", {"class": "wsrole", "text": "Personal" if c.personal else ((c.members.people.length + " people") + (((" + " + c.members.agents.length) + " agents") if c.members.agents.length else ""))}), UI.chev(False))
    UI.wsSwitcher = _cbkw15_7
    # ---------- activity ----------
    def sentence(a):
        who = a.actor_name
        verb = {"created": "created", "edited": "edited", "deleted": "deleted", "trashed": "moved to the Trash"}[a.verb] or a.verb
        what = {"p": "page", "r": "row", "f": "file", "w": "workflow", "c": "comment"}[a.kind] or "item"
        return [h("b", {"text": who}), (((" " + verb) + " ") + what) + " ", h("span", {"class": "at", "text": nameOfKey(a.key, a)})]
    def _cbkw15_13():
        el = h("div", {"class": "screen act"})
        tab = "all"
        @arrow
        def _cbkw15_14():
            el.textContent = ""
            c = C()
            js(r"""el.append(h('div', { class: 'scrhead' }, h('div', {}, h('h1', { text: 'Activity' }), h('p', { class: 'muted', text: c.mode === 'cloud' ? 'What people and agents changed in ' + c.name + ', as it happens.' : 'Sign in to a Flowbin account to see what your team and agents change.' }))),
                h('div', { class: 'vtabs' }, [['all', 'All activity'], ['mentions', 'Mentions and assignments']].map(([k, t]) => h('button', { class: 'vtab' + (tab === k ? ' on' : ''), onclick: () => { tab = k; draw(); } }, t))));""")
            if c.mode != "cloud":
                el.append(h("div", {"class": "empty"}, h("img", {"class": "bunmark", "src": "brand/assets/bun-orange.svg", "width": 84, "height": 69, "alt": "Bun"}), h("p", {"text": "Activity appears here in a shared workspace."})))
                return
            list = h("div", {"class": "ftable acts"})
            el.append(list)
            if tab == "all":
                if not c.activity.length:
                    list.append(h("p", {"class": "muted pad", "text": "Nothing has changed yet."}))
                for a in c.activity:
                    list.append(h("button", {"class": "actrow", "onclick": lambda: openKey(a.key)}, UI.avatar(a.actor_name, {"agent": a.actor_kind == "agent"}), h("span", {"class": "sent"}, sentence(a)), h("span", {"class": "tagc c-green", "text": "agent"}) if (a.actor_kind == "agent") else None, h("small", {"class": "muted", "text": UI.ago(a.at)})))
            else:
                list.append(h("p", {"class": "muted pad", "text": "Loading..."}))
                @arrow
                def _cbkw15_15(r):
                    list.textContent = ""
                    if not r.items.length:
                        list.append(h("p", {"class": "muted pad", "text": "No one has mentioned you or assigned you anything."}))
                    for i in r.items:
                        @arrow
                        def _cbkw15_16():
                            if i.space_id != c.wid:
                                c.switchTo(i.space_id)
                            else:
                                openKey(i.ref or "")
                        list.append(h("button", {"class": "actrow" + ("" if i.read else " unread"), "onclick": _cbkw15_16}, UI.avatar(i.from_name), h("span", {"class": "sent"}, h("b", {"text": i.from_name}), " assigned you a task: " if (i.kind == "assigned") else (" on review: " if (i.kind == "review") else " mentioned you: "), h("span", {"class": "at", "text": i.title or i.text})), h("small", {"class": "muted", "text": (i.space_name + " · ") + UI.ago(i.at)})))
                    @arrow
                    def _cbkw15_17():
                        pass
                    c.api("/api/inbox/read", "POST", {}).catch(_cbkw15_17)
                @arrow
                def _cbkw15_18(e):
                    list.textContent = e.message
                c.api("/api/inbox").then(_cbkw15_15).catch(_cbkw15_18)
        draw = _cbkw15_14
        draw()
        c0(el, draw)
        C().markSeen()
        return el
    UI.activityView = _cbkw15_13
    def c0(el, draw):
        @arrow
        def _cbkw15_19(k):
            if not el.isConnected:
                if el._s:
                    off()
                return
            el._s = True
            if k == "activity":
                C().markSeen()
                draw()
        off = FB.subscribe(_cbkw15_19)
    # ---------- the team: people, invites, agents ----------
    def connectHelp(token, name):
        origin = location.origin
        cmd = ((("claude mcp add --transport http flowbin " + origin) + "/mcp --header \"Authorization: Bearer ") + token) + "\""
        cfg = JSON.stringify({"mcpServers": {"flowbin": {"type": "http", "url": origin + "/mcp", "headers": {"Authorization": "Bearer " + token}}}}, None, 2)
        curl = ((("curl -s " + origin) + "/api/agent/tool \\\n  -H \"Authorization: Bearer ") + token) + "\" -H \"content-type: application/json\" \\\n  -d '{\"name\":\"get_overview\",\"input\":{}}'"
        code = lambda t: h("pre", {"class": "code", "text": t})
        return h("div", {"class": "form"}, h("p", {"class": "mtext", "text": "Copy this token now. For safety it is shown only once."}), h("div", {"class": "recbox", "text": token}), h("h4", {"text": "Claude Code (MCP)"}), code(cmd), h("h4", {"text": "Any MCP client"}), code(cfg), h("h4", {"text": "Plain HTTP"}), code(curl), h("p", {"class": "muted sm", "text": name + " appears in the team list, in presence and in the activity feed, and can be @mentioned in comments. Start it with the get_inbox tool to see what people asked."}))
    def _cbkw15_20():
        el = h("div", {"class": "screen team"})
        @arrow
        async def _cbkw15_21():
            c = C()
            el.textContent = ""
            if c.mode != "cloud":
                el.append(h("div", {"class": "scrhead"}, h("div", {}, h("h1", {"text": "Team"}), h("p", {"class": "muted", "text": "Shared workspaces need a Flowbin account."}))), h("a", {"class": "btn pri", "href": "https://flowbin.radii-office.com/app"}, "Sign in at flowbin.radii-office.com"))
                return
            sp = c.spaces.find(lambda x: x.id == c.wid) or {}
            owner = c.role == "owner"
            @arrow
            async def _cbkw15_22():
                n = await UI.ask("Rename workspace", "Name", c.name)
                if n and n.trim():
                    await c.api("/api/w/" + c.wid, "PATCH", {"name": n.trim()})
                    c.name = n.trim()
                    c.switchTo(c.wid)
            el.append(h("div", {"class": "scrhead"}, h("div", {}, h("h1", {"text": c.name}), h("p", {"class": "muted", "text": (("Your personal workspace" if c.personal else "Shared workspace") + " · you are ") + ("the owner" if owner else ("an editor" if (c.role == "editor") else ("a commenter" if (c.role == "commenter") else "a viewer")))})), h("button", {"class": "btn", "onclick": _cbkw15_22}, ico("pencil"), "Rename") if (owner and (not c.personal)) else None))
            # people
            people = h("section", {"class": "card"}, h("h3", {"text": "People"}))
            for p in c.members.people:
                js(r"""people.append(h('div', { class: 'prow' }, UI.avatar(p.display), h('span', { class: 'pn' }, h('b', { text: p.display }), h('small', { text: '@' + p.username })),
                owner && p.role !== 'owner' ? h('label', { class: 'checkrow sm', title: 'Staff can read everything sent to Inbooks in Docslist' }, Object.assign(h('input', { type: 'checkbox', 'aria-label': p.display + ' is staff', onchange: async (e) => { await c.api('/api/w/' + c.wid + '/members/' + p.id, 'PATCH', { staff: e.target.checked }); } }), { checked: !!p.staff }), h('span', { text: 'Staff' })) : (p.staff || p.role === 'owner' ? h('span', { class: 'tagc c-blue', text: 'staff' }) : null),
                owner && p.role !== 'owner' ? h('select', { class: 'sel sm', 'aria-label': 'Role of ' + p.display, onchange: async (e) => { await c.api('/api/w/' + c.wid + '/members/' + p.id, 'PATCH', { role: e.target.value }); draw(); } }, [['editor', 'Can edit'], ['commenter', 'Can comment'], ['viewer', 'Can view']].map(([k, t]) => h('option', { value: k, selected: p.role === k, text: t }))) : h('span', { class: 'tagc ' + (p.role === 'owner' ? 'c-green' : 'c-gray'), text: p.role }),
                (owner && p.role !== 'owner') || (String(p.id) === String(c.user.id) && p.role !== 'owner') ? h('button', { class: 'ibtn', title: String(p.id) === String(c.user.id) ? 'Leave' : 'Remove', 'aria-label': 'Remove ' + p.display, onclick: async () => { if (!(await UI.confirm(String(p.id) === String(c.user.id) ? 'Leave this workspace?' : 'Remove ' + p.display + '?', 'They will lose access to this workspace.', 'Remove', true))) return; await c.api('/api/w/' + c.wid + '/members/' + p.id, 'DELETE'); if (String(p.id) === String(c.user.id)) location.href = location.pathname; else draw(); } }, ico('x')) : null));""")
            if owner:
                const un = h("input", {"class": "inp sm", "placeholder": "Add by username", "aria-label": "Add by username"})
                @arrow
                async def _cbkw15_25():
                    try:
                        await c.api(("/api/w/" + c.wid) + "/members", "POST", {"username": un.value, "role": "editor"})
                        un.value = ""
                        draw()
                    except Exception as e:
                        UI.toast(e.message, {"bad": True})
                people.append(h("div", {"class": "row gap wrap addp"}, un, h("button", {"class": "btn sm", "onclick": _cbkw15_25}, ico("plus"), "Add"), h("span", {"class": "grow"}), h("button", {"class": "btn sm pri", "onclick": lambda: inviteDialog(draw)}, ico("link"), "Invite link")))
                try:
                    const inv = (await c.api(("/api/w/" + c.wid) + "/invites")).invites
                    for i in inv:
                        @arrow
                        def _cbkw15_26():
                            copy((location.origin + "/app?join=") + i.code)
                        @arrow
                        async def _cbkw15_27():
                            await c.api((("/api/w/" + c.wid) + "/invites/") + i.code, "DELETE")
                            draw()
                        people.append(h("div", {"class": "prow inv"}, ico("link"), h("span", {"class": "pn"}, h("b", {"text": ("Invite link (" + i.role) + ")"}), h("small", {"text": "expires " + new Date(i.expires).toLocaleDateString()})), h("button", {"class": "btn sm", "onclick": _cbkw15_26}, "Copy link"), h("button", {"class": "ibtn", "title": "Revoke", "aria-label": "Revoke invite", "onclick": _cbkw15_27}, ico("x"))))
                except Exception as e:
                    # none
                    pass
            el.append(people)
            # agents
            agents = h("section", {"class": "card"}, h("h3", {"text": "Agents"}), h("p", {"class": "muted sm", "text": "Agents are collaborators that are not people: Claude Code, scripts and any MCP client. They get their own name, read and write the same pages and databases, show up in presence and the activity feed, and can be @mentioned or assigned tasks. The built-in Flowbin AI works for whoever is using it."}))
            if not c.members.agents.length:
                agents.append(h("p", {"class": "muted sm", "text": "No outside agents yet."}))
            for a in c.members.agents:
                @arrow
                async def _cbkw15_28():
                    if await UI.confirm(("Remove " + a.name) + "?", "Its token stops working immediately.", "Remove", True):
                        await c.api((("/api/w/" + c.wid) + "/agents/") + a.id, "DELETE")
                        draw()
                agents.append(h("div", {"class": "prow"}, UI.avatar(a.name, {"agent": True}), h("span", {"class": "pn"}, h("b", {"text": a.name}), h("small", {"text": (("@" + a.slug) + " · ") + (("active " + UI.ago(a.last_seen)) if a.last_seen else "never connected")})), h("span", {"class": "tagc c-gray", "text": "read only" if (a.role == "viewer") else "can edit"}), h("button", {"class": "ibtn", "title": "Remove agent", "aria-label": "Remove " + a.name, "onclick": _cbkw15_28}, ico("x")) if owner else None))
            if owner:
                agents.append(h("div", {"class": "row gap"}, h("button", {"class": "btn pri", "onclick": lambda: agentDialog(draw)}, ico("bot"), "Add an agent")))
            el.append(agents)
            if UI.teamsCard:
                el.append(UI.teamsCard(draw))
            if owner and (not c.personal):
                @arrow
                async def _cbkw15_29():
                    if not (await UI.confirm(("Delete \"" + c.name) + "\"?", "Every page, database, file and comment in it is deleted for everyone. This cannot be undone.", "Delete workspace", True)):
                        return
                    await c.api("/api/w/" + c.wid, "DELETE")
                    try:
                        localStorage.removeItem("flowbin_last_u" + c.user.id)
                        localStorage.removeItem("flowbin_ws_" + c.wid)
                    except Exception as e:
                        # fine
                        pass
                    location.href = location.pathname
                el.append(h("section", {"class": "card"}, h("h3", {"text": "Danger zone"}), h("button", {"class": "btn danger", "onclick": _cbkw15_29}, ico("trash"), "Delete this workspace")))
        draw = _cbkw15_21
        @arrow
        def _cbkw15_30(e):
            el.append(h("p", {"class": "bad", "text": e.message}))
        draw().catch(_cbkw15_30)
        @arrow
        def _cbkw15_31(k):
            if not el.isConnected:
                if el._s:
                    off()
                return
            el._s = True
            if k == "members":
                clearTimeout(el._t)
                @arrow
                def _cbkw15_32():
                    if el.isConnected:
                        @arrow
                        def _cbkw15_33():
                            pass
                        draw().catch(_cbkw15_33)
                el._t = setTimeout(_cbkw15_32, 120)
        off = FB.subscribe(_cbkw15_31)
        return el
    UI.teamView = _cbkw15_20
    @arrow
    def _cbkw15_34(t):
        try:
            navigator.clipboard.writeText(t)
            UI.toast("Copied.")
        except Exception as e:
            UI.toast("Could not copy.", {"bad": True})
    copy = _cbkw15_34
    def inviteDialog(done):
        js(r"""const role = h('select', { class: 'sel', 'aria-label': 'Role' }, [['editor', 'Can edit'], ['commenter', 'Can comment'], ['viewer', 'Can view']].map(([k, t]) => h('option', { value: k, text: t })));""")
        declare role
        @arrow
        def _cbkw15_39(close):
            @arrow
            async def _cbkw15_40():
                try:
                    const r = await C().api(("/api/w/" + C().wid) + "/invites", "POST", {"role": role.value})
                    close()
                    const link = (location.origin + "/app?join=") + r.code
                    @arrow
                    def _cbkw15_42(c2):
                        @arrow
                        def _cbkw15_43():
                            c2()
                            done()
                        return [h("button", {"class": "btn", "onclick": lambda: copy(link)}, "Copy link"), h("button", {"class": "btn pri", "text": "Done", "onclick": _cbkw15_43})]
                    UI.modal("Invite link", h("div", {"class": "form"}, h("div", {"class": "recbox sm", "text": link})), {"footer": _cbkw15_42})
                except Exception as e:
                    UI.toast(e.message, {"bad": True})
            return [h("button", {"class": "btn", "text": "Cancel", "onclick": close}), h("button", {"class": "btn pri", "text": "Create link", "onclick": _cbkw15_40})]
        UI.modal("Invite people", h("div", {"class": "form"}, h("p", {"class": "mtext", "text": "Anyone with the link who signs in or creates an account joins this workspace. The link works for 7 days."}), role), {"footer": _cbkw15_39})
    def agentDialog(done):
        name = h("input", {"class": "inp", "placeholder": "Agent name, for example Atlas", "aria-label": "Agent name", "maxlength": 30})
        js(r"""const role = h('select', { class: 'sel', 'aria-label': 'Access' }, [['editor', 'Can read and edit'], ['viewer', 'Read only']].map(([k, t]) => h('option', { value: k, text: t })));""")
        declare role
        @arrow
        def _cbkw15_48(close):
            @arrow
            async def _cbkw15_49():
                try:
                    const r = await C().api(("/api/w/" + C().wid) + "/agents", "POST", {"name": name.value, "role": role.value})
                    close()
                    @arrow
                    def _cbkw15_51(c2):
                        @arrow
                        def _cbkw15_52():
                            c2()
                            done()
                        return [h("button", {"class": "btn", "onclick": lambda: copy(r.token)}, "Copy token"), h("button", {"class": "btn pri", "text": "Done", "onclick": _cbkw15_52})]
                    UI.modal(r.name + " is ready", connectHelp(r.token, r.name), {"wide": True, "footer": _cbkw15_51})
                except Exception as e:
                    UI.toast(e.message, {"bad": True})
            return [h("button", {"class": "btn", "text": "Cancel", "onclick": close}), h("button", {"class": "btn pri", "text": "Create agent", "onclick": _cbkw15_49})]
        UI.modal("Add an agent", h("div", {"class": "form"}, h("p", {"class": "mtext", "text": "Give the agent a name people will recognize. You get a token for it to connect with."}), name, role), {"footer": _cbkw15_48})
    # ---------- comments on a page ----------
    def _cbkw15_53(pageId):
        box = h("section", {"class": "comments"})
        @arrow
        def _cbkw15_54():
            cs = FB.commentsOf(pageId)
            c = C()
            names = []
            if c.mode == "cloud":
                for p in c.members.people:
                    names.push([p.username, p.display, False])
                for a in c.members.agents:
                    names.push([a.slug, a.name, True])
                for t in FB.settings().teams or []:
                    names.push([t.slug or t.name.toLowerCase().replace(regex("[^a-z0-9._-]+", "g"), "-"), t.name + " (team)", False])
            box.textContent = ""
            keep = box._draft or ""
            box.append(h("h4", {}, "Comments" + (((" (" + cs.length) + ")") if cs.length else "")))
            for cm in cs:
                @arrow
                def _cbkw15_55():
                    FB.setComment(cm.id, {"resolved": not cm.resolved})
                box.append(h("div", {"class": "cm" + (" done" if cm.resolved else "")}, UI.avatar(cm.by.n, {"agent": cm.by.k == "agent", "sm": True}), h("div", {"class": "cmb"}, h("div", {"class": "cmh"}, h("b", {"text": cm.by.n}), h("span", {"class": "tagc c-green", "text": "agent"}) if (cm.by.k == "agent") else None, h("small", {"class": "muted", "text": UI.ago(cm.at)})), h("div", {"class": "cmt"}, mentionize(cm.text)), UI.reactBar(cm) if UI.reactBar else None, h("div", {"class": "cma"}, h("button", {"class": "tlink", "onclick": _cbkw15_55}, "Reopen" if cm.resolved else "Resolve"), h("button", {"class": "tlink", "onclick": lambda: FB.deleteComment(cm.id)}, "Delete") if (((not c.user) or (cm.by.n == (c.user and c.user.display))) or (c.role == "owner")) else None))))
            if c.canComment and (not c.canComment()):
                return
            ta = h("textarea", {"class": "inp cmin", "rows": 2, "placeholder": "Write a comment. Type @ to mention a person or an agent." if names.length else "Write a comment", "aria-label": "New comment"})
            ta.value = keep
            pop = h("div", {"class": "menu mention", "style": "display:none"})
            sel = 0
            opts = []
            @arrow
            def _cbkw15_56():
                const t = ta.value.trim()
                if not t:
                    return
                try:
                    FB.addComment({"page": pageId, "text": t, "by": {"k": "user", "n": (c.user and c.user.display) or "You"}})
                    ta.value = ""
                    box._draft = ""
                except Exception as e:
                    UI.toast(e.message, {"bad": True})
            send = _cbkw15_56
            @arrow
            def _cbkw15_57():
                pos = ta.selectionStart
                m = regex("(^|\\s)@([\\w.-]*)$", "").exec(ta.value.slice(0, pos))
                box._draft = ta.value
                if (not m) or (not names.length):
                    pop.style.display = "none"
                    return
                q = m[2].toLowerCase()
                opts = names.filter(lambda n: n[0].includes(q) or n[1].toLowerCase().includes(q)).slice(0, 6)
                if not opts.length:
                    pop.style.display = "none"
                    return
                sel = Math.min(sel, opts.length - 1)
                pop.style.display = ""
                pop.textContent = ""
                @arrow
                def _cbkw15_59(o, i):
                    @arrow
                    def _cbkw15_60(e):
                        e.preventDefault()
                        pick(i)
                    return pop.append(h("button", {"class": "mitem" + (" on" if (i == sel) else ""), "onmousedown": _cbkw15_60}, UI.avatar(o[1], {"agent": o[2], "sm": True}), h("span", {"text": o[1]}), h("small", {"text": "@" + o[0]})))
                opts.forEach(_cbkw15_59)
            upd = _cbkw15_57
            @arrow
            def _cbkw15_61(i):
                o = opts[i]
                pos = ta.selectionStart
                before = ta.value.slice(0, pos).replace(regex("@[\\w.-]*$", ""), ("@" + o[0]) + " ")
                ta.value = before + ta.value.slice(pos)
                ta.setSelectionRange(before.length, before.length)
                pop.style.display = "none"
                ta.focus()
                box._draft = ta.value
            pick = _cbkw15_61
            ta.addEventListener("input", upd)
            @arrow
            def _cbkw15_62(e):
                if pop.style.display != "none":
                    if e.key == "ArrowDown":
                        e.preventDefault()
                        sel = (sel + 1) % opts.length
                        upd()
                        return
                    if e.key == "ArrowUp":
                        e.preventDefault()
                        sel = ((sel + opts.length) - 1) % opts.length
                        upd()
                        return
                    if (e.key == "Enter") or (e.key == "Tab"):
                        e.preventDefault()
                        pick(sel)
                        return
                    if e.key == "Escape":
                        pop.style.display = "none"
                        return
                if (e.key == "Enter") and (e.ctrlKey or e.metaKey):
                    e.preventDefault()
                    send()
            ta.addEventListener("keydown", _cbkw15_62)
            box.append(h("div", {"class": "cmnew"}, ta, pop, h("div", {"class": "row gap end"}, h("small", {"class": "muted", "text": "Ctrl+Enter to send"}), h("button", {"class": "btn sm pri", "onclick": send}, "Comment"))))
        draw = _cbkw15_54
        @arrow
        def _cbkw15_63(t):
            f = document.createDocumentFragment()
            String(t).split(regex("(@[\\w.-]+)", "")).forEach(lambda s: f.append(h("span", {"class": "mention-chip", "text": s}) if regex("^@[\\w.-]+$", "").test(s) else document.createTextNode(s)))
            return f
        mentionize = _cbkw15_63
        draw()
        @arrow
        def _cbkw15_64(k, info):
            if not box.isConnected:
                if box._s:
                    off()
                return
            box._s = True
            if ((k == "comment") and ((info == pageId) or (not info))) and (not box.contains(document.activeElement)):
                draw()
            elif (k == "comment") and (info == pageId):
                const n = FB.commentsOf(pageId).length
                if n != box._n:
                    # someone else commented while I type: keep my draft
                    const a = box.querySelector(".cmin")
                    box._draft = a.value if a else ""
                    draw()
            box._n = FB.commentsOf(pageId).length
        off = FB.subscribe(_cbkw15_64)
        box._n = FB.commentsOf(pageId).length
        return box
    UI.commentsPanel = _cbkw15_53
_cbkw15_1(window if ((typeof(window)) != "undefined") else globalThis)
