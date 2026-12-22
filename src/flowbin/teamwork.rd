# radix: js
# Flowbin teamwork (Unlicense / CC0): teams (a name for a group of people you can @mention or give tasks to), review requests with approvals on a page,
# a Reviews screen, and reactions on comments. Teams live in the workspace settings and reviews live on the page, so they sync like everything else.
# Answers to a review are comments, so even people who may only comment can approve or ask for changes.
def _cbbyeg_1(root):
    js("'use strict'")
    FB = root.Flowbin
    if (not FB) or (not FB.ui):
        return
    UI = FB.ui
    h = UI.h
    ico = UI.ico
    C = lambda: FB.cloud
    slugOf = lambda s: String(s or "").toLowerCase().replace(regex("[^a-z0-9._-]+", "g"), "-").replace(regex("^-+|-+$", "g"), "").slice(0, 30)
    cloud = lambda: C() and (C().mode == "cloud")
    @arrow
    def _cbbyeg_2():
        u = (C() and C().user) or {}
        return {"username": String(u.username or "").toLowerCase(), "display": (u.display or u.username) or "You"}
    myUser = _cbbyeg_2
    teams = lambda: FB.settings().teams or []
    @arrow
    def _cbbyeg_3():
        u = myUser().username
        return teams().filter(lambda t: (t.members or []).map(lambda m: String(m).toLowerCase()).includes(u))
    myTeams = _cbbyeg_3
    TEAM_COLORS = ["#38bdf8", "#a78bfa", "#f472b6", "#fb923c", "#facc15", "#4ade80", "#2dd4bf", "#94a3b8"]
    UI.myTeamNames = lambda: myTeams().map(lambda t: t.name.toLowerCase())
    canEdit = lambda: (not (not C())) and (not C().readOnly())
    # ---------- teams ----------
    def _cbbyeg_4(redraw):
        c = C()
        owner = c.role == "owner"
        list = teams()
        const people = c.members.people
        card = h("section", {"class": "card tw-teams"}, h("h3", {"text": "Teams"}), h("p", {"class": "muted sm", "text": "A team is a named group of people. Type @team-name in a comment to tell everyone in it, or put the team name in a task's Assignee column to give it to the whole team."}))
        @arrow
        def _cbbyeg_5(next):
            FB.setSetting("teams", next)
            redraw()
        save = _cbbyeg_5
        if not list.length:
            card.append(h("p", {"class": "muted sm", "text": "No teams yet."}))
        for t in list:
            const row = h("div", {"class": "tw-team"}, h("span", {"class": "tw-dot", "style": "background:" + (t.color or TEAM_COLORS[0])}), h("span", {"class": "pn"}, h("b", {"text": t.name}), h("small", {"text": (((("@" + (t.slug or slugOf(t.name))) + " · ") + (t.members or []).length) + " member") + ("" if ((t.members or []).length == 1) else "s")})))
            const mem = h("div", {"class": "tw-members"})
            for u in t.members or []:
                const p = people.find(lambda x: String(x.username).toLowerCase() == String(u).toLowerCase())
                mem.append(h("span", {"class": "tw-chip"}, UI.avatar(p.display if p else u, {"sm": True}), p.display if p else u, h("button", {"class": "tw-x", "title": "Remove from the team", "aria-label": "Remove " + u, "onclick": lambda: save(teams().map(lambda x: Object.assign({}, x, {"members": (x.members or []).filter(lambda m: m != u)}) if (x.id == t.id) else x))}, ico("x")) if owner else None))
            if owner:
                const free = people.filter(lambda p: not (t.members or []).map(lambda m: String(m).toLowerCase()).includes(String(p.username).toLowerCase()))
                if free.length:
                    @arrow
                    def _cbbyeg_6(e):
                        v = e.target.value
                        if not v:
                            return
                        save(teams().map(lambda x: Object.assign({}, x, {"members": (x.members or []).concat([v])}) if (x.id == t.id) else x))
                    mem.append(h("select", {"class": "sel sm", "aria-label": "Add someone to " + t.name, "onchange": _cbbyeg_6}, [h("option", {"value": "", "text": "Add a person..."})].concat(free.map(lambda p: h("option", {"value": p.username, "text": p.display})))))
                @arrow
                async def _cbbyeg_7():
                    if await UI.confirm(("Delete the team \"" + t.name) + "\"?", "The people stay in the workspace. Only the team goes away.", "Delete team", True):
                        save(teams().filter(lambda x: x.id != t.id))
                mem.append(h("button", {"class": "ibtn", "title": "Delete team", "aria-label": "Delete " + t.name, "onclick": _cbbyeg_7}, ico("trash")))
            card.append(row, mem)
        if owner:
            const nm = h("input", {"class": "inp sm", "placeholder": "New team, for example Design", "aria-label": "New team name", "maxlength": 30})
            @arrow
            def _cbbyeg_8():
                name = nm.value.trim()
                if not name:
                    return
                slug = slugOf(name)
                if not slug:
                    UI.toast("Use letters or numbers in the name.", {"bad": True})
                    return
                if teams().some(lambda t: (t.slug or slugOf(t.name)) == slug) or people.some(lambda p: slugOf(p.username) == slug):
                    UI.toast("That name is already taken by a team or a person.", {"bad": True})
                    return
                save(teams().concat([{"id": FB.uid("t"), "name": name, "slug": slug, "color": TEAM_COLORS[teams().length % TEAM_COLORS.length], "members": []}]))
            const add = _cbbyeg_8
            @arrow
            def _cbbyeg_9(e):
                if e.key == "Enter":
                    add()
            nm.addEventListener("keydown", _cbbyeg_9)
            card.append(h("div", {"class": "row gap wrap addp"}, nm, h("button", {"class": "btn sm", "onclick": add}, ico("plus"), "Create team")))
        elif list.length:
            card.append(h("p", {"class": "muted sm", "text": "Only the owner can change teams."}))
        return card
    UI.teamsCard = _cbbyeg_4
    # ---------- reactions on comments ----------
    REACT = [["heart", "Love it"], ["check", "Agree"], ["star", "Great"], ["lightbulb", "Good idea"], ["rocket", "Ship it"]]
    def _cbbyeg_10(cm):
        me = myUser().display
        can = ((not C()) or C().canComment()) if ((not C()) or C().canComment) else True
        rs = cm.reactions or {}
        bar = h("div", {"class": "tw-reacts"})
        for name, tip in REACT:
            const who = rs[name] or []
            const mine = who.includes(me)
            if (not who.length) and (not can):
                continue
            @arrow
            def _cbbyeg_11():
                next = Object.assign({}, cm.reactions or {})
                l = (next[name] or []).filter(lambda x: x != me)
                if not mine:
                    l.push(me)
                if l.length:
                    next[name] = l
                else:
                    del next[name]
                FB.setComment(cm.id, {"reactions": next})
            bar.append(h("button", {"class": ("tw-react" + (" on" if mine else "")) + ("" if who.length else " empty"), "title": tip + ((" · " + who.join(", ")) if who.length else ""), "aria-label": (tip + ", ") + who.length, "aria-pressed": "true" if mine else "false", "disabled": (not can) or None, "onclick": _cbbyeg_11}, ico(name), h("small", {"text": String(who.length)}) if who.length else None))
        return bar
    UI.reactBar = _cbbyeg_10
    # ---------- reviews ----------
    people = lambda: ((C() and C().members) and C().members.people) or []
    @arrow
    def _cbbyeg_12(p):
        rv = p.review
        if not rv:
            return []
        latest = new Map()
        for c in FB.commentsOf(p.id):
            if c.review and (c.review.id == rv.id):
                latest.set(c.review.u or c.by.n, {"u": c.review.u or "", "n": c.by.n, "st": c.review.st, "at": c.at, "text": c.text})
        return [*latest.values()]
    decisionsOf = _cbbyeg_12
    @arrow
    def _cbbyeg_13(slug, u):
        t = teams().find(lambda x: (x.slug or slugOf(x.name)) == slug)
        return (not (not t)) and (t.members or []).map(lambda m: String(m).toLowerCase()).includes(u)
    teamHas = _cbbyeg_13
    isReviewer = lambda rv, u: (rv.reviewers or []).some(lambda r: teamHas(r.s, u) if (r.t == "team") else (String(r.s).toLowerCase() == u))
    def statusOf(p):
        rv = p.review
        if not rv:
            return None
        ds = decisionsOf(p)
        if ds.some(lambda d: d.st == "changes"):
            return "changes"
        ok = (rv.reviewers or []).length and (rv.reviewers or []).every(lambda r: ds.some(lambda d: (d.st == "approved") and (teamHas(r.s, String(d.u).toLowerCase()) if (r.t == "team") else (String(r.s).toLowerCase() == String(d.u).toLowerCase()))))
        return "approved" if ok else "requested"
    LABEL = {"requested": ["Waiting for review", "c-yellow"], "approved": ["Approved", "c-green"], "changes": ["Changes requested", "c-red"]}
    @arrow
    def _cbbyeg_14():
        if not cloud():
            return []
        u = myUser().username
        return Object.values(FB.pages()).filter(lambda p: (((((not p.trashed) and p.review) and isReviewer(p.review, u)) and (not decisionsOf(p).some(lambda d: String(d.u).toLowerCase() == u))) and (statusOf(p) != "approved")) or False).filter(lambda p: p.review)
    reviewsToDo = _cbbyeg_14
    @arrow
    def _cbbyeg_15():
        try:
            return reviewsToDo().length
        except Exception as e:
            return 0
    UI.reviewCount = _cbbyeg_15
    def requestDialog(p, done):
        me = myUser()
        picked = new Set(((p.review and p.review.reviewers) or []).map(lambda r: (r.t + ":") + r.s))
        note = h("textarea", {"class": "inp", "rows": 3, "placeholder": "What should they look at? (optional)", "aria-label": "Note for the reviewers", "maxlength": 500})
        box = h("div", {"class": "tw-pick"})
        for t in teams():
            const k = "team:" + (t.slug or slugOf(t.name))
            @arrow
            def _cbbyeg_16(e):
                picked.add(k) if e.target.checked else picked.delete(k)
            box.append(h("label", {"class": "tw-opt"}, h("input", {"type": "checkbox", "checked": picked.has(k) or None, "onchange": _cbbyeg_16}), h("span", {"class": "tw-dot", "style": "background:" + (t.color or TEAM_COLORS[0])}), t.name, h("small", {"class": "muted", "text": " team"})))
        for x in people():
            if String(x.username).toLowerCase() == me.username:
                continue
            const k = "user:" + String(x.username).toLowerCase()
            @arrow
            def _cbbyeg_17(e):
                picked.add(k) if e.target.checked else picked.delete(k)
            box.append(h("label", {"class": "tw-opt"}, h("input", {"type": "checkbox", "checked": picked.has(k) or None, "onchange": _cbbyeg_17}), UI.avatar(x.display, {"sm": True}), x.display, h("small", {"class": "muted", "text": " @" + x.username})))
        if not box.children.length:
            box.append(h("p", {"class": "muted sm", "text": "Invite people to this workspace first, then ask them to review."}))
        @arrow
        def _cbbyeg_20(close):
            @arrow
            def _cbbyeg_21():
                @arrow
                def _cbbyeg_22(k):
                    const [t, s] = [k.slice(0, k.indexOf(":")), k.slice(k.indexOf(":") + 1)]
                    nm = ((teams().find(lambda x: (x.slug or slugOf(x.name)) == s) or {}).name or s) if (t == "team") else ((people().find(lambda x: String(x.username).toLowerCase() == s) or {}).display or s)
                    return {"t": t, "s": s, "n": nm}
                reviewers = [*picked].map(_cbbyeg_22)
                if not reviewers.length:
                    UI.toast("Pick at least one reviewer.", {"bad": True})
                    return
                at = Date.now()
                FB.updatePage(p.id, {"review": {"id": FB.uid("rv"), "by": {"n": me.display, "u": me.username}, "reviewers": reviewers, "note": note.value.trim(), "at": at, "event": {"kind": "requested", "at": at, "note": note.value.trim()}}})
                close()
                UI.toast("Review requested.")
                done and done()
            return [h("button", {"class": "btn", "text": "Cancel", "onclick": close}), h("button", {"class": "btn pri", "text": "Ask for review", "onclick": _cbbyeg_21})]
        UI.modal("Ask for a review", h("div", {"class": "form"}, h("p", {"class": "mtext", "text": ("Pick who should look at \"" + p.title) + "\". They get a message in their inbox, and the page shows who has approved."}), box, note), {"footer": _cbbyeg_20})
    def answer(p, st, done):
        note = h("textarea", {"class": "inp", "rows": 3, "placeholder": "Anything to add? (optional)" if (st == "approved") else "What needs to change?", "aria-label": "Your note", "maxlength": 500})
        @arrow
        def _cbbyeg_24(close):
            @arrow
            def _cbbyeg_25():
                me = myUser()
                rv = p.review
                if (st != "approved") and (not note.value.trim()):
                    UI.toast("Say what needs to change.", {"bad": True})
                    return
                text = ("Approved this page" if (st == "approved") else "Asked for changes") + ((": " + note.value.trim()) if note.value.trim() else "")
                try:
                    const cm = FB.addComment({"page": p.id, "text": text, "by": {"k": "user", "n": me.display}})
                    FB.setComment(cm.id, {"review": {"id": rv.id, "st": st, "u": me.username, "to": (rv.by and rv.by.u) or ""}})
                except Exception as e:
                    UI.toast(e.message, {"bad": True})
                    return
                close()
                UI.toast("Approved." if (st == "approved") else "Changes requested.")
                done and done()
            return [h("button", {"class": "btn", "text": "Cancel", "onclick": close}), h("button", {"class": "btn pri", "text": "Approve" if (st == "approved") else "Ask for changes", "onclick": _cbbyeg_25})]
        UI.modal("Approve this page" if (st == "approved") else "Ask for changes", h("div", {"class": "form"}, note), {"footer": _cbbyeg_24})
    def _cbbyeg_26(p, redraw):
        if ((not cloud()) or p.trashed) or (not canEdit()):
            return None
        active = not (not p.review)
        return h("button", {"class": "ibtn", "title": ("Review: " + (LABEL[statusOf(p)] or [""])[0]) if active else "Ask for a review", "aria-label": "Ask for a review", "onclick": lambda: requestDialog(p, redraw)}, ico("list-checks"))
    UI.reviewButton = _cbbyeg_26
    # the bar redraws itself when answers arrive (they are comments, possibly from someone else)
    def _cbbyeg_27(p, redraw):
        @arrow
        def _cbbyeg_28():
            cur = FB.get(p.id)
            wrap.textContent = ""
            if cur and cur.review:
                @arrow
                def _cbbyeg_29():
                    build()
                    redraw and redraw()
                wrap.append(reviewBarOf(cur, _cbbyeg_29))
        wrap = h("div", {"class": "tw-rwrap"})
        build = _cbbyeg_28
        build()
        @arrow
        def _cbbyeg_30(k):
            if not wrap.isConnected:
                if wrap._s:
                    off()
                return
            wrap._s = True
            if (((k == "comment") or (k == "page-edit")) or (k == "settings")) or (k == "remote"):
                clearTimeout(wrap._t)
                @arrow
                def _cbbyeg_31():
                    if wrap.isConnected:
                        build()
                wrap._t = setTimeout(_cbbyeg_31, 120)
        off = FB.subscribe(_cbbyeg_30)
        return wrap
    UI.reviewBar = _cbbyeg_27
    def reviewBarOf(p, redraw):
        rv = p.review
        st = statusOf(p)
        me = myUser()
        ds = decisionsOf(p)
        lab = LABEL[st]
        bar = h("section", {"class": "tw-review st-" + st}, h("div", {"class": "tw-rh"}, ico("list-checks"), h("b", {"text": "Review"}), h("span", {"class": "tagc " + lab[1], "text": lab[0]}), h("span", {"class": "grow"}), h("small", {"class": "muted", "text": (("asked by " + rv.by.n) + " ") + UI.ago(rv.at)}) if rv.by else None))
        if rv.note:
            bar.append(h("p", {"class": "tw-note", "text": rv.note}))
        who = h("div", {"class": "tw-who"})
        for r in rv.reviewers or []:
            const d = ds.find(lambda x: teamHas(r.s, String(x.u).toLowerCase()) if (r.t == "team") else (String(x.u).toLowerCase() == String(r.s).toLowerCase()))
            who.append(h("span", {"class": "tw-chip st-" + (d.st if d else "wait"), "title": ((d.n + ": ") + d.text) if d else "Has not answered yet"}, h("span", {"class": "tw-dot", "style": "background:" + ((teams().find(lambda x: (x.slug or slugOf(x.name)) == r.s) or {}).color or TEAM_COLORS[0])}) if (r.t == "team") else UI.avatar(r.n, {"sm": True}), r.n, ico("check" if (d.st == "approved") else "x") if d else h("small", {"class": "muted", "text": " waiting"})))
        bar.append(who)
        if (((st == "approved") and ((p.updated - (rv.at or 0)) > 0)) and ds.length) and (p.updated > (Math.max.apply(None, ds.map(lambda d: d.at)) + 15000)):
            bar.append(h("p", {"class": "tw-warn", "text": "This page was edited after it was approved."}))
        acts = h("div", {"class": "row gap wrap"})
        reviewer = (isReviewer(rv, me.username) and C().canComment) and C().canComment()
        if reviewer:
            acts.append(h("button", {"class": "btn sm pri", "onclick": lambda: answer(p, "approved", redraw)}, ico("check"), "Approve"), h("button", {"class": "btn sm", "onclick": lambda: answer(p, "changes", redraw)}, ico("x"), "Ask for changes"))
        if canEdit() and ((me.username == String((rv.by and rv.by.u) or "").toLowerCase()) or (C().role == "owner")):
            @arrow
            def _cbbyeg_32():
                FB.updatePage(p.id, {"review": None})
                redraw and redraw()
            acts.append(h("button", {"class": "btn sm", "onclick": lambda: requestDialog(p, redraw)}, "Ask again"), h("button", {"class": "btn sm", "onclick": _cbbyeg_32}, "Close review"))
        if acts.children.length:
            bar.append(acts)
        return bar
    def reviewsView():
        el = h("div", {"class": "screen reviews"})
        @arrow
        def _cbbyeg_33():
            el.textContent = ""
            me = myUser()
            el.append(h("div", {"class": "scrhead"}, h("div", {}, h("h1", {"text": "Reviews"}), h("p", {"class": "muted", "text": "Pages people asked others to look at. Open a page to approve it or ask for changes."}))))
            if not cloud():
                el.append(h("p", {"class": "muted pad", "text": "Reviews are for shared workspaces. Sign in and open a shared workspace to ask teammates to review pages."}))
                return
            all = Object.values(FB.pages()).filter(lambda p: (not p.trashed) and p.review)
            todo = reviewsToDo()
            mine = all.filter(lambda p: p.review.by and (String(p.review.by.u).toLowerCase() == me.username))
            rest = all.filter(lambda p: (not todo.includes(p)) and (not mine.includes(p)))
            @arrow
            def _cbbyeg_34(title, list, empty):
                s = h("section", {"class": "card"}, h("h3", {"text": title + (((" (" + list.length) + ")") if list.length else "")}))
                if not list.length:
                    s.append(h("p", {"class": "muted sm", "text": empty}))
                for p in list.sort(lambda a, b: (b.review.at or 0) - (a.review.at or 0)):
                    const st = statusOf(p)
                    const l = LABEL[st]
                    s.append(h("a", {"class": "prow tw-rrow", "href": "#/p/" + p.id}, UI.pageIcon(p), h("span", {"class": "pn"}, h("b", {"text": p.title}), h("small", {"text": ((("asked by " + ((p.review.by and p.review.by.n) or "?")) + " · ") + UI.ago(p.review.at)) + ((" · " + p.review.note) if p.review.note else "")})), h("span", {"class": "tagc " + l[1], "text": l[0]})))
                return s
            section = _cbbyeg_34
            el.append(section("Waiting for you", todo, "Nothing is waiting for your review."), section("You asked for these", mine, "You have not asked anyone to review a page yet. Use the checklist button at the top of a page."))
            if rest.length:
                el.append(section("Other reviews in this workspace", rest, ""))
        draw = _cbbyeg_33
        draw()
        @arrow
        def _cbbyeg_35(k):
            if not el.isConnected:
                if el._s:
                    off()
                return
            el._s = True
            if ["page-edit", "comment", "settings", "members", "restore", "remote"].includes(k):
                clearTimeout(el._t)
                @arrow
                def _cbbyeg_36():
                    if el.isConnected:
                        draw()
                el._t = setTimeout(_cbbyeg_36, 150)
        off = FB.subscribe(_cbbyeg_35)
        return el
    UI.extraRoutes = UI.extraRoutes or {}
    UI.extraRoutes.reviews = reviewsView
_cbbyeg_1(window if ((typeof(window)) != "undefined") else globalThis)
