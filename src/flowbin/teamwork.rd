# radix: js
# Flowbin teamwork (Unlicense / CC0): teams (a name for a group of people you can @mention or give tasks to), review requests with approvals on a page,
# a Reviews screen, and reactions on comments. Teams live in the workspace settings and reviews live on the page, so they sync like everything else.
# Answers to a review are comments, so even people who may only comment can approve or ask for changes.
def fn_root_byeg(root):
    use strict
    FB = root.Flowbin
    if not FB or not FB.ui:
        return
    UI = FB.ui
    h = UI.h
    ico = UI.ico
    def C():
        return FB.cloud
    def slugOf(s):
        return String(s or "").toLowerCase().replace(regex(r"[^a-z0-9._-]+", "g"), "-").replace(regex(r"^-+|-+$", "g"), "").slice(0, 30)
    def cloud():
        return C() and C().mode == "cloud"
    def myUser():
        u = C() and C().user or {}
        return {"username": String(u.username or "").toLowerCase(), "display": u.display or u.username or "You"}
    def teams():
        return FB.settings().teams or []
    def myTeams():
        u = myUser().username
        def keep_t(t):
            def map_m(m):
                return String(m).toLowerCase()
            return (t.members or []).map(map_m).includes(u)
        return teams().filter(keep_t)
    TEAM_COLORS = ["#38bdf8", "#a78bfa", "#f472b6", "#fb923c", "#facc15", "#4ade80", "#2dd4bf", "#94a3b8"]
    def my_team_names():
        def map_t(t):
            return t.name.toLowerCase()
        return myTeams().map(map_t)
    UI.myTeamNames = my_team_names
    def canEdit():
        return not not C() and not C().readOnly()
    # ---------- teams ----------
    def teams_card(redraw):
        c = C()
        owner = c.role == "owner"
        list = teams()
        const people = c.members.people
        card = h("section", {"class": "card tw-teams"}, h("h3", {"text": "Teams"}), h("p", {"class": "muted sm", "text": "A team is a named group of people. Type @team-name in a comment to tell everyone in it, or put the team name in a task's Assignee column to give it to the whole team."}))
        def save(next):
            FB.setSetting("teams", next)
            redraw()
        if not list.length:
            card.append(h("p", {"class": "muted sm", "text": "No teams yet."}))
        for t in list:
            row = h("div", {"class": "tw-team"}, h("span", {"class": "tw-dot", "style": "background:" + (t.color or TEAM_COLORS[0])}), h("span", {"class": "pn"}, h("b", {"text": t.name}), h("small", {"text": "@" + (t.slug or slugOf(t.name)) + " · " + (t.members or []).length + " member" + ("" if (t.members or []).length == 1 else "s")})))
            mem = h("div", {"class": "tw-members"})
            for u in t.members or []:
                def find_x(x):
                    return String(x.username).toLowerCase() == String(u).toLowerCase()
                const p = people.find(find_x)
                def onclick_2():
                    def map_x(x):
                        def keep_m(m):
                            return m != u
                        return Object.assign({}, x, {"members": (x.members or []).filter(keep_m)}) if x.id == t.id else x
                    return save(teams().map(map_x))
                mem.append(h("span", {"class": "tw-chip"}, UI.avatar(p.display if p else u, {"sm": True}), p.display if p else u, h("button", {"class": "tw-x", "title": "Remove from the team", "aria-label": "Remove " + u, "onclick": onclick_2}, ico("x")) if owner else None))
            if owner:
                def keep_p(p):
                    def map_m_2(m):
                        return String(m).toLowerCase()
                    return not (t.members or []).map(map_m_2).includes(String(p.username).toLowerCase())
                free = people.filter(keep_p)
                if free.length:
                    def onchange_2(e):
                        v = e.target.value
                        if not v:
                            return
                        def map_x_2(x):
                            return Object.assign({}, x, {"members": (x.members or []).concat([v])}) if x.id == t.id else x
                        save(teams().map(map_x_2))
                    def map_p(p):
                        return h("option", {"value": p.username, "text": p.display})
                    mem.append(h("select", {"class": "sel sm", "aria-label": "Add someone to " + t.name, "onchange": onchange_2}, [h("option", {"value": "", "text": "Add a person..."})].concat(free.map(map_p))))
                async def onclick_3():
                    if await UI.confirm("Delete the team \"" + t.name + "\"?", "The people stay in the workspace. Only the team goes away.", "Delete team", True):
                        def keep_x(x):
                            return x.id != t.id
                        save(teams().filter(keep_x))
                mem.append(h("button", {"class": "ibtn", "title": "Delete team", "aria-label": "Delete " + t.name, "onclick": onclick_3}, ico("trash")))
            card.append(row, mem)
        if owner:
            nm = h("input", {"class": "inp sm", "placeholder": "New team, for example Design", "aria-label": "New team name", "maxlength": 30})
            def fn():
                name = nm.value.trim()
                if not name:
                    return
                slug = slugOf(name)
                if not slug:
                    UI.toast("Use letters or numbers in the name.", {"bad": True})
                    return
                def any_t(t):
                    return (t.slug or slugOf(t.name)) == slug
                def any_p(p):
                    return slugOf(p.username) == slug
                if teams().some(any_t) or people.some(any_p):
                    UI.toast("That name is already taken by a team or a person.", {"bad": True})
                    return
                save(teams().concat([{"id": FB.uid("t"), "name": name, "slug": slug, "color": TEAM_COLORS[teams().length % TEAM_COLORS.length], "members": []}]))
            add = fn
            def on_keydown(e):
                if e.key == "Enter":
                    add()
            nm.addEventListener("keydown", on_keydown)
            card.append(h("div", {"class": "row gap wrap addp"}, nm, h("button", {"class": "btn sm", "onclick": add}, ico("plus"), "Create team")))
        elif list.length:
            card.append(h("p", {"class": "muted sm", "text": "Only the owner can change teams."}))
        return card
    UI.teamsCard = teams_card
    # ---------- reactions on comments ----------
    REACT = [["heart", "Love it"], ["check", "Agree"], ["star", "Great"], ["lightbulb", "Good idea"], ["rocket", "Ship it"]]
    def react_bar(cm):
        me = myUser().display
        can = not C() or C().canComment() if not C() or C().canComment else True
        rs = cm.reactions or {}
        bar = h("div", {"class": "tw-reacts"})
        for name, tip in REACT:
            who = rs[name] or []
            const mine = who.includes(me)
            if not who.length and not can:
                continue
            def onclick_4():
                next = Object.assign({}, cm.reactions or {})
                def keep_x_2(x):
                    return x != me
                l = (next[name] or []).filter(keep_x_2)
                if not mine:
                    l.push(me)
                if l.length:
                    next[name] = l
                else:
                    del next[name]
                FB.setComment(cm.id, {"reactions": next})
            bar.append(h("button", {"class": "tw-react" + (" on" if mine else "") + ("" if who.length else " empty"), "title": tip + (" · " + who.join(", ") if who.length else ""), "aria-label": tip + ", " + who.length, "aria-pressed": "true" if mine else "false", "disabled": not can or None, "onclick": onclick_4}, ico(name), h("small", {"text": String(who.length)}) if who.length else None))
        return bar
    UI.reactBar = react_bar
    # ---------- reviews ----------
    def people():
        return C() and C().members and C().members.people or []
    def decisionsOf(p):
        rv = p.review
        if not rv:
            return []
        latest = Map()
        for c in FB.commentsOf(p.id):
            if c.review and c.review.id == rv.id:
                latest.set(c.review.u or c.by.n, {"u": c.review.u or "", "n": c.by.n, "st": c.review.st, "at": c.at, "text": c.text})
        return [*latest.values()]
    def teamHas(slug, u):
        def find_x_2(x):
            return (x.slug or slugOf(x.name)) == slug
        t = teams().find(find_x_2)
        def map_m_3(m):
            return String(m).toLowerCase()
        return not not t and (t.members or []).map(map_m_3).includes(u)
    def isReviewer(rv, u):
        def any_r(r):
            return teamHas(r.s, u) if r.t == "team" else String(r.s).toLowerCase() == u
        return (rv.reviewers or []).some(any_r)
    def statusOf(p):
        rv = p.review
        if not rv:
            return None
        ds = decisionsOf(p)
        def any_d(d):
            return d.st == "changes"
        if ds.some(any_d):
            return "changes"
        def all_r(r):
            def any_d_2(d):
                return d.st == "approved" and (teamHas(r.s, String(d.u).toLowerCase()) if r.t == "team" else String(r.s).toLowerCase() == String(d.u).toLowerCase())
            return ds.some(any_d_2)
        ok = (rv.reviewers or []).length and (rv.reviewers or []).every(all_r)
        return "approved" if ok else "requested"
    LABEL = {"requested": ["Waiting for review", "c-yellow"], "approved": ["Approved", "c-green"], "changes": ["Changes requested", "c-red"]}
    def reviewsToDo():
        if not cloud():
            return []
        u = myUser().username
        def keep_p_2(p):
            def any_d_3(d):
                return String(d.u).toLowerCase() == u
            return not p.trashed and p.review and isReviewer(p.review, u) and not decisionsOf(p).some(any_d_3) and statusOf(p) != "approved" or False
        def keep_p_3(p):
            return p.review
        return Object.values(FB.pages()).filter(keep_p_2).filter(keep_p_3)
    def review_count():
        try:
            return reviewsToDo().length
        except Exception as e:
            return 0
    UI.reviewCount = review_count
    def requestDialog(p, done):
        me = myUser()
        def map_r(r):
            return r.t + ":" + r.s
        picked = Set((p.review and p.review.reviewers or []).map(map_r))
        note = h("textarea", {"class": "inp", "rows": 3, "placeholder": "What should they look at? (optional)", "aria-label": "Note for the reviewers", "maxlength": 500})
        box = h("div", {"class": "tw-pick"})
        for t in teams():
            const k = "team:" + (t.slug or slugOf(t.name))
            def onchange_3(e):
                picked.add(k) if e.target.checked else picked.delete(k)
            box.append(h("label", {"class": "tw-opt"}, h("input", {"type": "checkbox", "checked": picked.has(k) or None, "onchange": onchange_3}), h("span", {"class": "tw-dot", "style": "background:" + (t.color or TEAM_COLORS[0])}), t.name, h("small", {"class": "muted", "text": " team"})))
        for x in people():
            if String(x.username).toLowerCase() == me.username:
                continue
            const k = "user:" + String(x.username).toLowerCase()
            def onchange_4(e):
                picked.add(k) if e.target.checked else picked.delete(k)
            box.append(h("label", {"class": "tw-opt"}, h("input", {"type": "checkbox", "checked": picked.has(k) or None, "onchange": onchange_4}), UI.avatar(x.display, {"sm": True}), x.display, h("small", {"class": "muted", "text": " @" + x.username})))
        if not box.children.length:
            box.append(h("p", {"class": "muted sm", "text": "Invite people to this workspace first, then ask them to review."}))
        def footer_2(close):
            def onclick_5():
                def map_k(k):
                    const [t, s] = [k.slice(0, k.indexOf(":")), k.slice(k.indexOf(":") + 1)]
                    def find_x_3(x):
                        return (x.slug or slugOf(x.name)) == s
                    def find_x_4(x):
                        return String(x.username).toLowerCase() == s
                    nm = (teams().find(find_x_3) or {}).name or s if t == "team" else (people().find(find_x_4) or {}).display or s
                    return {"t": t, "s": s, "n": nm}
                reviewers = [*picked].map(map_k)
                if not reviewers.length:
                    UI.toast("Pick at least one reviewer.", {"bad": True})
                    return
                at = Date.now()
                FB.updatePage(p.id, {"review": {"id": FB.uid("rv"), "by": {"n": me.display, "u": me.username}, "reviewers": reviewers, "note": note.value.trim(), "at": at, "event": {"kind": "requested", "at": at, "note": note.value.trim()}}})
                close()
                UI.toast("Review requested.")
                done and done()
            return [h("button", {"class": "btn", "text": "Cancel", "onclick": close}), h("button", {"class": "btn pri", "text": "Ask for review", "onclick": onclick_5})]
        UI.modal("Ask for a review", h("div", {"class": "form"}, h("p", {"class": "mtext", "text": "Pick who should look at \"" + p.title + "\". They get a message in their inbox, and the page shows who has approved."}), box, note), {"footer": footer_2})
    def answer(p, st, done):
        note = h("textarea", {"class": "inp", "rows": 3, "placeholder": "Anything to add? (optional)" if st == "approved" else "What needs to change?", "aria-label": "Your note", "maxlength": 500})
        def footer_3(close):
            def onclick_6():
                me = myUser()
                rv = p.review
                if st != "approved" and not note.value.trim():
                    UI.toast("Say what needs to change.", {"bad": True})
                    return
                text = ("Approved this page" if st == "approved" else "Asked for changes") + (": " + note.value.trim() if note.value.trim() else "")
                try:
                    cm = FB.addComment({"page": p.id, "text": text, "by": {"k": "user", "n": me.display}})
                    FB.setComment(cm.id, {"review": {"id": rv.id, "st": st, "u": me.username, "to": rv.by and rv.by.u or ""}})
                except Exception as e:
                    UI.toast(e.message, {"bad": True})
                    return
                close()
                UI.toast("Approved." if st == "approved" else "Changes requested.")
                done and done()
            return [h("button", {"class": "btn", "text": "Cancel", "onclick": close}), h("button", {"class": "btn pri", "text": "Approve" if st == "approved" else "Ask for changes", "onclick": onclick_6})]
        UI.modal("Approve this page" if st == "approved" else "Ask for changes", h("div", {"class": "form"}, note), {"footer": footer_3})
    def review_button(p, redraw):
        if not cloud() or p.trashed or not canEdit():
            return None
        active = not not p.review
        def onclick_7():
            return requestDialog(p, redraw)
        return h("button", {"class": "ibtn", "title": "Review: " + (LABEL[statusOf(p)] or [""])[0] if active else "Ask for a review", "aria-label": "Ask for a review", "onclick": onclick_7}, ico("list-checks"))
    UI.reviewButton = review_button
    # the bar redraws itself when answers arrive (they are comments, possibly from someone else)
    def review_bar(p, redraw):
        wrap = h("div", {"class": "tw-rwrap"})
        def build():
            cur = FB.get(p.id)
            wrap.textContent = ""
            if cur and cur.review:
                def review_bar_of_fn():
                    build()
                    redraw and redraw()
                wrap.append(reviewBarOf(cur, review_bar_of_fn))
        build()
        def subscribe_fn_k(k):
            if not wrap.isConnected:
                if wrap._s:
                    off()
                return
            wrap._s = True
            if k == "comment" or k == "page-edit" or k == "settings" or k == "remote":
                clearTimeout(wrap._t)
                def later():
                    if wrap.isConnected:
                        build()
                wrap._t = setTimeout(later, 120)
        off = FB.subscribe(subscribe_fn_k)
        return wrap
    UI.reviewBar = review_bar
    def reviewBarOf(p, redraw):
        rv = p.review
        st = statusOf(p)
        me = myUser()
        ds = decisionsOf(p)
        lab = LABEL[st]
        bar = h("section", {"class": "tw-review st-" + st}, h("div", {"class": "tw-rh"}, ico("list-checks"), h("b", {"text": "Review"}), h("span", {"class": "tagc " + lab[1], "text": lab[0]}), h("span", {"class": "grow"}), h("small", {"class": "muted", "text": "asked by " + rv.by.n + " " + UI.ago(rv.at)}) if rv.by else None))
        if rv.note:
            bar.append(h("p", {"class": "tw-note", "text": rv.note}))
        who = h("div", {"class": "tw-who"})
        for r in rv.reviewers or []:
            def find_x_5(x):
                return teamHas(r.s, String(x.u).toLowerCase()) if r.t == "team" else String(x.u).toLowerCase() == String(r.s).toLowerCase()
            const d = ds.find(find_x_5)
            def find_x_6(x):
                return (x.slug or slugOf(x.name)) == r.s
            who.append(h("span", {"class": "tw-chip st-" + (d.st if d else "wait"), "title": d.n + ": " + d.text if d else "Has not answered yet"}, h("span", {"class": "tw-dot", "style": "background:" + ((teams().find(find_x_6) or {}).color or TEAM_COLORS[0])}) if r.t == "team" else UI.avatar(r.n, {"sm": True}), r.n, ico("check" if d.st == "approved" else "x") if d else h("small", {"class": "muted", "text": " waiting"})))
        bar.append(who)
        def map_d(d):
            return d.at
        if st == "approved" and p.updated - (rv.at or 0) > 0 and ds.length and p.updated > Math.max.apply(None, ds.map(map_d)) + 15000:
            bar.append(h("p", {"class": "tw-warn", "text": "This page was edited after it was approved."}))
        acts = h("div", {"class": "row gap wrap"})
        reviewer = isReviewer(rv, me.username) and C().canComment and C().canComment()
        if reviewer:
            def onclick_8():
                return answer(p, "approved", redraw)
            def onclick_9():
                return answer(p, "changes", redraw)
            acts.append(h("button", {"class": "btn sm pri", "onclick": onclick_8}, ico("check"), "Approve"), h("button", {"class": "btn sm", "onclick": onclick_9}, ico("x"), "Ask for changes"))
        if canEdit() and (me.username == String(rv.by and rv.by.u or "").toLowerCase() or C().role == "owner"):
            def onclick_10():
                return requestDialog(p, redraw)
            def onclick_11():
                FB.updatePage(p.id, {"review": None})
                redraw and redraw()
            acts.append(h("button", {"class": "btn sm", "onclick": onclick_10}, "Ask again"), h("button", {"class": "btn sm", "onclick": onclick_11}, "Close review"))
        if acts.children.length:
            bar.append(acts)
        return bar
    def reviewsView():
        el = h("div", {"class": "screen reviews"})
        def draw():
            el.textContent = ""
            me = myUser()
            el.append(h("div", {"class": "scrhead"}, h("div", {}, h("h1", {"text": "Reviews"}), h("p", {"class": "muted", "text": "Pages people asked others to look at. Open a page to approve it or ask for changes."}))))
            if not cloud():
                el.append(h("p", {"class": "muted pad", "text": "Reviews are for shared workspaces. Sign in and open a shared workspace to ask teammates to review pages."}))
                return
            def keep_p_4(p):
                return not p.trashed and p.review
            def keep_p_5(p):
                return p.review.by and String(p.review.by.u).toLowerCase() == me.username
            all = Object.values(FB.pages()).filter(keep_p_4)
            todo = reviewsToDo()
            mine = all.filter(keep_p_5)
            def keep_p_6(p):
                return not todo.includes(p) and not mine.includes(p)
            rest = all.filter(keep_p_6)
            def section(title, list, empty):
                s = h("section", {"class": "card"}, h("h3", {"text": title + (" (" + list.length + ")" if list.length else "")}))
                if not list.length:
                    s.append(h("p", {"class": "muted sm", "text": empty}))
                def compare_a(a, b):
                    return (b.review.at or 0) - (a.review.at or 0)
                for p in list.sort(compare_a):
                    st = statusOf(p)
                    l = LABEL[st]
                    s.append(h("a", {"class": "prow tw-rrow", "href": "#/p/" + p.id}, UI.pageIcon(p), h("span", {"class": "pn"}, h("b", {"text": p.title}), h("small", {"text": "asked by " + (p.review.by and p.review.by.n or "?") + " · " + UI.ago(p.review.at) + (" · " + p.review.note if p.review.note else "")})), h("span", {"class": "tagc " + l[1], "text": l[0]})))
                return s
            el.append(section("Waiting for you", todo, "Nothing is waiting for your review."), section("You asked for these", mine, "You have not asked anyone to review a page yet. Use the checklist button at the top of a page."))
            if rest.length:
                el.append(section("Other reviews in this workspace", rest, ""))
        draw()
        def subscribe_fn_k_2(k):
            if not el.isConnected:
                if el._s:
                    off()
                return
            el._s = True
            if ["page-edit", "comment", "settings", "members", "restore", "remote"].includes(k):
                clearTimeout(el._t)
                def later_2():
                    if el.isConnected:
                        draw()
                el._t = setTimeout(later_2, 150)
        off = FB.subscribe(subscribe_fn_k_2)
        return el
    UI.extraRoutes = UI.extraRoutes or {}
    UI.extraRoutes.reviews = reviewsView
fn_root_byeg(window if typeof(window) != "undefined" else globalThis)
