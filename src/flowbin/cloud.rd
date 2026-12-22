# radix: js
# Flowbin Cloud client (Unlicense / CC0): sign in, shared workspaces and live collaboration for people AND agents.
# A workspace is synced as small items (see entities.js): everyone's edits to different items just arrive, edits to the SAME item are merged
# field by field (and line by line in text), and every change says whether a person or an agent made it.
# On a site without the Flowbin Cloud server (like radii-office.com/flowbin/app) it quietly stays in local mode: no account, data in this browser.
def fn_root_lrhf(root):
    use strict
    FB = root.Flowbin
    UI = FB.ui
    h = UI.h
    ico = UI.ico
    E = FB.entities
    C = (FB.cloud := {"mode": "local", "user": None, "status": "local", "spaces": [], "wid": "", "role": "owner", "name": "", "personal": True, "members": {"people": [], "agents": []}, "presence": [], "activity": [], "unread": 0, "tab": Math.random().toString(36).slice(2, 10), "live": False})
    own = Map()
    # key -> recent JSON this device pushed (its own echoes must never be merged back into the text: that duplicated lines)
    meta = {"seq": 0, "items": {}}
    metaKey = ""
    wsKey = ""
    base = Map()
    pushT = 0
    pushing = False
    again = False
    pollT = 0
    wsReady = False
    sock = None
    sockT = 0
    pingT = 0
    retry = 0
    seenKey = ""
    def hashOf(json):
        return E.hash("null" if json == None else json)
    def saveMeta():
        try:
            localStorage.setItem(metaKey, JSON.stringify(meta))
        except Exception as e:
            # fine
            pass
    def loadMeta():
        try:
            meta = Object.assign({"seq": 0, "items": {}}, JSON.parse(localStorage.getItem(metaKey) or "{}"))
        except Exception as e:
            meta = {"seq": 0, "items": {}}
        meta.items = meta.items or {}
    def readOnly():
        return C.role == "viewer" or C.role == "commenter"
    def pushBlocked():
        return C.role == "viewer"
    # a commenter still syncs, but only comments (the server checks too)
    async def api(path, method, body):
        res = await fetch(path, {"method": method or "GET", "credentials": "same-origin", "headers": Object.assign({"x-requested-with": "flowbin"}, {"content-type": "application/json"} if body else {}), "body": JSON.stringify(body) if body else undefined})
        text = await res.text()
        data = {}
        try:
            data = JSON.parse(text)
        except Exception as e:
            # not json
            pass
        if not res.ok:
            const e = Error(data.error or "Error " + res.status)
            e.status = res.status
            e.data = data
            raise e
        return data
    C.api = api
    def W(p):
        return "/api/w/" + C.wid + p
    # ---------- status pill ----------
    LABEL = {"synced": ["Synced", "check"], "saving": ["Saving...", "upload"], "offline": ["Offline: will sync later", "alert-triangle"], "conflict": ["Needs attention", "alert-triangle"], "error": ["Sync problem", "alert-triangle"], "toolarge": ["Too large to sync", "alert-triangle"], "local": ["Local only", "folder"], "viewonly": ["View only", "eye"]}
    def setStatus(s):
        C.status = s
        for el in document.querySelectorAll(".syncpill"):
            paintPill(el)
    def paintPill(el):
        l = LABEL["viewonly" if readOnly() and C.status == "synced" else C.status] or LABEL.local
        el.className = "syncpill s-" + C.status
        el.textContent = ""
        el.append(ico(l[1]), h("span", {"text": l[0]}))
        if C.live and C.mode == "cloud":
            el.append(h("i", {"class": "livedot", "title": "Live: changes from other people and agents arrive instantly"}))
        el.title = "This workspace is kept in your Flowbin account and shared live. Click to sync now." if C.mode == "cloud" else "Your workspace is stored in this browser only."
    def pill_2():
        def onclick_2():
            if C.mode == "cloud":
                C.syncNow(True)
            else:
                UI.go("#/settings")
        el = h("button", {"class": "syncpill", "onclick": onclick_2})
        paintPill(el)
        return el
    C.pill = pill_2
    # ---------- starting ----------
    async def probe():
        try:
            r = await fetch("/api/me", {"credentials": "same-origin", "headers": {"accept": "application/json"}})
            if not (r.headers.get("content-type") or "").includes("json"):
                return None
            d = await r.json()
            return d if d and d.cloud else None
        except Exception as e:
            return None
    async def start_2():
        me = await probe()
        if not me:
            C.mode = "local"
            setStatus("local")
            return
        C.mode = "cloud"
        qs = URLSearchParams(location.search)
        joinCode = qs.get("join")
        user = me.user
        if not user:
            user = await gate(False, joinCode)
        C.user = user
        seenKeyFor(user)
        wid = qs.get("w") or ""
        if joinCode:
            try:
                r = await api("/api/join", "POST", {"code": joinCode})
                wid = r.id
                UI.toast("You joined the workspace.")
            except Exception as e:
                UI.toast(e.message, {"bad": True, "ms": 6000})
            history.replaceState(None, "", location.pathname + location.hash)
        try:
            C.spaces = (await api("/api/workspaces")).workspaces
        except Exception as e:
            if e.status == 401:
                C.user = None
                return C.start()
            C.spaces = []
        def fn():
            try:
                return localStorage.getItem("flowbin_last_u" + user.id)
            except Exception as e:
                return ""
        last = fn()
        def find_x(x):
            return x.id == wid
        def find_x_2(x):
            return x.id == last
        pick = C.spaces.find(find_x) or C.spaces.find(find_x_2) or C.spaces[0]
        if not pick:
            UI.toast("Could not find your workspace.", {"bad": True})
            C.mode = "local"
            return
        await openSpace(pick)
    C.start = start_2
    def seenKeyFor(u):
        seenKey = "flowbin_seen_u" + u.id
    async def openSpace(sp):
        C.wid = sp.id
        C.role = sp.role
        C.name = sp.name
        C.personal = not not sp.personal
        wsKey = "flowbin_ws_" + sp.id
        metaKey = "flowbin_sync_" + sp.id
        try:
            localStorage.setItem("flowbin_last_u" + C.user.id, sp.id)
        except Exception as e:
            # fine
            pass
        FB.useStorageKey(wsKey)
        loadMeta()
        base = Map()
        have = not not localStorage.getItem(wsKey)
        res = None
        try:
            res = await api(W("/pull?since=" + (meta.seq if have else 0)))
        except Exception as e:
            if e.status == 401:
                C.user = None
                return C.start()
            if e.status == 403:
                UI.toast("You no longer have access to that workspace.", {"bad": True})
                try:
                    localStorage.removeItem("flowbin_last_u" + C.user.id)
                except Exception as e2:
                    # fine
                    pass
                def find_x_3(x):
                    return x.id != sp.id
                other = C.spaces.find(find_x_3)
                if other:
                    return openSpace(other)
            setStatus("offline")
        wsObj = None
        try:
            wsObj = JSON.parse(localStorage.getItem(wsKey)) if have else None
        except Exception as e:
            wsObj = None
        if res:
            C.role = res.role
            C.name = res.name
            C.members = res.members
            if not wsObj:
                def map_x(x):
                    return {"key": x.key, "kind": x.kind, "data": x.data}
                wsObj = E.implode(res.entities.map(map_x))
                meta = {"seq": 0, "items": {}}
                for x in res.entities:
                    meta.items[x.key] = {"v": x.version, "h": hashOf(None if x.data == None else E.stable(x.data))}
                    if x.data != None:
                        base.set(x.key, E.stable(x.data))
            else:
                js(r"""restoreBases(wsObj), reconcile(wsObj, res.entities, true);""")
            meta.seq = res.seq
            if not res.entities.length and res.seq == 0 and not have:
                # a brand new workspace: it starts with the welcome pages and tasks
                anon = localStorage.getItem("flowbin_workspace_v1") if C.personal else None
                if anon:
                    try:
                        wsObj = JSON.parse(anon)
                    except Exception as e:
                        # seed below
                        pass
        elif wsObj:
            restoreBases(wsObj)
        if wsObj:
            wsObj.comments = wsObj.comments or {}
            try:
                localStorage.setItem(wsKey, JSON.stringify(wsObj))
            except Exception as e:
                # quota
                pass
        saveMeta()
    # the last-known server version of items that did not change on this device is what we can merge against later
    def restoreBases(wsObj):
        local_ = E.explode(wsObj)
        for k, v in local_:
            m = meta.items[k]
            if m and hashOf(v.json) == m.h:
                base.set(k, v.json)
    # called by app.js after the workspace is loaded
    def ready_2():
        wsReady = True
        if C.mode != "cloud":
            return
        document.body.classList.toggle("readonly", readOnly())
        setStatus("synced")
        schedule(400)
        loadActivity()
        connect()
        def every_2():
            if not C.live:
                pull()
        pollT = setInterval(every_2, 45000)
        def on_visibilitychange():
            if not document.hidden:
                if not C.live:
                    connect()
                pull()
        document.addEventListener("visibilitychange", on_visibilitychange)
        def on_online():
            connect()
            schedule(300)
            pull()
        root.addEventListener("online", on_online)
    C.ready = ready_2
    # ---------- reconciling: other people's items arrive, merged with what is changed here ----------
    def reconcile(ws, entities, quiet):
        local_ = E.explode(ws)
        changed = []
        touched = False
        for e in entities:
            key = e.key
            kind = e.kind
            theirs = None if e.data == None else E.stable(e.data)
            m = meta.items[key]
            lj = local_.get(key).json if local_.has(key) else None
            mine = hashOf(lj) != m.h and not (lj == None and m.h == hashOf(None)) if m else lj != None
            # changed here since the last time it matched the server
            if m and m.v == e.version and not mine:
                continue
            if m and e.version < m.v:
                continue
            # older than what is already here
            if theirs != None and own.has(key) and own.get(key).has(theirs):
                continue
            # an echo of something this device pushed itself
            if not mine:
                if lj != theirs:
                    E.applyOne(ws, key, kind, e.data)
                    changed.push({"key": key, "kind": kind, "deleted": e.data == None})
            else:
                baseJ = base.get(key)
                merged = E.mergeItem(kind, JSON.parse(baseJ) if baseJ else None, JSON.parse(lj) if lj else None, e.data)
                mj = None if merged == None else E.stable(merged)
                if mj != lj:
                    E.applyOne(ws, key, kind, merged)
                    changed.push({"key": key, "kind": kind, "deleted": merged == None})
            meta.items[key] = {"v": e.version, "h": hashOf(theirs)}
            if theirs != None:
                base.set(key, theirs)
            else:
                base.delete(key)
            touched = True
        if touched:
            saveMeta()
        if not quiet and changed.length:
            try:
                localStorage.setItem(wsKey, JSON.stringify(ws))
            except Exception as e:
                # quota
                pass
            announce(changed)
        return changed
    def announce(changed):
        dbs = Set()
        for c in changed:
            id = c.key.split(":")[1]
            if c.kind == "p":
                if c.deleted:
                    FB.emit("page-delete", id)
                else:
                    FB.emit("page-edit", id)
                FB.emit("page-new", id)
                FB.emit("remote-page", id)
            elif c.kind == "r":
                dbs.add(id)
            elif c.kind == "s":
                FB.emit("settings")
            elif c.kind == "f":
                FB.emit("file", id)
            elif c.kind == "w":
                FB.emit("workflow", id)
            elif c.kind == "c":
                FB.emit("comment", (FB.ws().comments[id] or {}).page)
        for d in dbs:
            FB.emit("db-rows", d)
    def pendingOps():
        ws = FB.ws()
        local_ = E.explode(ws)
        ops = []
        for key, v in local_:
            const m = meta.items[key]
            if not m:
                ops.push({"key": key, "kind": v.kind, "data": JSON.parse(v.json), "base": 0, "_h": hashOf(v.json), "_j": v.json})
            elif hashOf(v.json) != m.h:
                ops.push({"key": key, "kind": v.kind, "data": JSON.parse(v.json), "base": m.v, "_h": hashOf(v.json), "_j": v.json})
        for key, m in Object.entries(meta.items):
            if m.h != hashOf(None) and not local_.has(key):
                ops.push({"key": key, "kind": key[0], "data": None, "base": m.v, "_h": hashOf(None), "_j": None})
        return ops
    # ---------- pushing and pulling ----------
    def dirty_2():
        if C.mode != "cloud" or not wsReady or pushBlocked():
            return
        if C.status != "conflict":
            setStatus("saving")
        schedule(600 if FB.actor else 1200)
    C.dirty = dirty_2
    def schedule(ms):
        clearTimeout(pushT)
        pushT = setTimeout(push, ms)
    async def push():
        if C.mode != "cloud" or not C.user or pushBlocked():
            return
        if pushing:
            again = True
            return
        pushing = True
        again = False
        FB.flush()
        try:
            for round in range(5):
                def keep_o(o):
                    return C.role != "commenter" or regex(r"^c:", "").test(o.key)
                ops = pendingOps().filter(keep_o)
                if not ops.length:
                    setStatus("synced")
                    break
                by = {"kind": "agent", "name": FB.actor.name} if FB.actor else undefined
                for o in ops:
                    if o._j != None:
                        s = own.get(o.key)
                        if not s:
                            own.set(o.key, (s := Set()))
                        s.add(o._j)
                        if s.size > 12:
                            s.delete(s.values().next().value)
                def map_o(o):
                    return {"key": o.key, "kind": o.kind, "data": o.data, "base": o.base}
                r = await api(W("/push"), "POST", {"ops": ops.map(map_o), "by": by})
                def map_o_2(o):
                    return [o.key, o]
                sent = Map(ops.map(map_o_2))
                for a in r.applied:
                    const o = sent.get(a.key)
                    meta.items[a.key] = {"v": a.version, "h": o._h}
                    if o._j != None:
                        base.set(a.key, o._j)
                    else:
                        base.delete(a.key)
                saveMeta()
                if not r.conflicts.length:
                    setStatus("saving" if again else "synced")
                    break
                reconcile(FB.ws(), r.conflicts, False)
                # merge what others did to the same items, then try again
                setStatus("saving")
        except Exception as e:
            if e.status == 403:
                setStatus("error")
                UI.toast(e.message, {"bad": True, "ms": 7000})
                await pull(True)
            elif e.status == 401:
                setStatus("error")
                UI.toast("Your session ended. Sign in again to keep syncing.", {"bad": True, "ms": 6000})
                relogin()
            elif e.status == 413:
                setStatus("toolarge")
                UI.toast(e.message, {"bad": True, "ms": 9000})
            else:
                setStatus("offline")
                schedule(15000)
        finally:
            pushing = False
            if again:
                schedule(300)
    async def flush_now():
        if C.mode != "cloud":
            return
        clearTimeout(pushT)
        while pushing:
            def fn_r(r):
                return setTimeout(r, 60)
            await Promise(fn_r)
        await push()
    C.flushNow = flush_now
    async def sync_now(verbose):
        if C.mode != "cloud":
            return
        await C.flushNow()
        await pull()
        if verbose and C.status == "synced":
            UI.toast("Everything is up to date.")
    C.syncNow = sync_now
    async def pull(reset):
        if C.mode != "cloud" or not C.user:
            return
        try:
            r = await api(W("/pull?since=" + (0 if reset else meta.seq)))
            if reset:
                meta = {"seq": 0, "items": {}}
                base = Map()
                def map_x_2(x):
                    return {"key": x.key, "kind": x.kind, "data": x.data}
                ws = E.implode(r.entities.map(map_x_2), {"chats": FB.ws().chats})
                for x in r.entities:
                    meta.items[x.key] = {"v": x.version, "h": hashOf(None if x.data == None else E.stable(x.data))}
                    if x.data != None:
                        base.set(x.key, E.stable(x.data))
                FB.replaceWorkspace(ws, True)
            else:
                reconcile(FB.ws(), r.entities, False)
            meta.seq = Math.max(meta.seq, r.seq)
            C.members = r.members
            C.role = r.role
            saveMeta()
            document.body.classList.toggle("readonly", readOnly())
            if not pushing:
                setStatus("synced")
            FB.emit("members")
        except Exception as e:
            if e.status == 401:
                setStatus("error")
                relogin()
            else:
                setStatus("offline")
    async def relogin():
        u = await gate(True)
        C.user = u
        setStatus("saving")
        schedule(200)
        connect()
    # ---------- live connection ----------
    def connect():
        if C.mode != "cloud" or not C.user or sock and sock.readyState <= 1:
            return
        try:
            proto = "wss:" if location.protocol == "https:" else "ws:"
            sock = WebSocket(proto + "//" + location.host + W("/live?tab=" + C.tab))
            def onopen_2():
                retry = 0
                C.live = True
                setStatus(C.status)
                sendPresence()
                clearInterval(pingT)
                def every_3():
                    try:
                        sock.send("{\"t\":\"ping\"}")
                    except Exception as e:
                        # closing
                        pass
                pingT = setInterval(every_3, 25000)
                pull()
            sock.onopen = onopen_2
            def onmessage_2(ev):
                let m
                try:
                    m = JSON.parse(ev.data)
                except Exception as e:
                    return
                onLive(m)
            sock.onmessage = onmessage_2
            def onclose_2():
                C.live = False
                clearInterval(pingT)
                setStatus(C.status)
                if C.user:
                    retry = Math.min(retry + 1, 6)
                    clearTimeout(sockT)
                    sockT = setTimeout(connect, 1000 * Math.pow(2, retry))
            sock.onclose = onclose_2
            def onerror_2():
                try:
                    sock.close()
                except Exception as e:
                    # done
                    pass
            sock.onerror = onerror_2
        except Exception as e:
            # no sockets: polling covers it
            pass
    def onLive(m):
        if m.t == "hello" or m.t == "presence":
            C.presence = m.presence or m.list or []
            FB.emit("presence")
            return
        if m.t == "changes":
            if m.t2 == "members":
                pull()
                return
            if m.activity and m.activity.length:
                for a in m.activity:
                    def keep_x(x):
                        return x.id != a.id
                    C.activity = [a].concat(C.activity.filter(keep_x)).slice(0, 80)
                    if not (m.by and m.by.id and String(m.by.id) == String(C.user.id) and m.by.kind == "user"):
                        C.unread += 1
                FB.emit("activity")
            if m.from == meta.seq:
                reconcile(FB.ws(), m.entities or [], False)
                meta.seq = m.seq
                saveMeta()
            else:
                pull()
    def sendPresence(extra):
        if not sock or sock.readyState != 1:
            return
        try:
            sock.send(JSON.stringify(Object.assign({"t": "presence", "page": C.page or None, "editing": not not C.editing, "agent": {"name": "Flowbin AI", "busy": True} if C.agentBusy else None}, extra or {})))
        except Exception as e:
            # closing
            pass
    def set_page(id):
        if C.page == id:
            return
        C.page = id or None
        sendPresence()
    C.setPage = set_page
    def set_editing(on):
        if C.editing == (not not on):
            return
        C.editing = not not on
        sendPresence()
    C.setEditing = set_editing
    def set_agent_busy(on):
        C.agentBusy = not not on
        sendPresence()
    C.setAgentBusy = set_agent_busy
    def others_2(pageId):
        def keep_p(p):
            return String(p.id) != String(C.user and C.user.id) or p.tab != C.tab
        def keep_p_2(p):
            return String(p.id) != String(C.user and C.user.id) and (not pageId or p.page == pageId)
        return C.presence.filter(keep_p).filter(keep_p_2)
    C.others = others_2
    async def loadActivity():
        try:
            C.activity = (await api(W("/activity?limit=60"))).activity
            seen = parseInt(localStorage.getItem(seenKey + C.wid) or "0", 10)
            def keep_a(a):
                return a.id > seen and not (a.actor_kind == "user" and a.actor_name == C.user.display)
            C.unread = C.activity.filter(keep_a).length
            FB.emit("activity")
        except Exception as e:
            # later
            pass
    def mark_seen():
        top = C.activity[0]
        if top:
            try:
                localStorage.setItem(seenKey + C.wid, String(top.id))
            except Exception as e:
                # fine
                pass
        C.unread = 0
        FB.emit("activity")
    C.markSeen = mark_seen
    C.readOnly = readOnly
    def can_comment():
        return C.role != "viewer"
    C.canComment = can_comment
    # ---------- sign out and account actions ----------
    async def sign_out():
        clearTimeout(pushT)
        try:
            await push()
        except Exception as e:
            # checked below
            pass
        left = pendingOps().length if C.mode == "cloud" and not readOnly() else 0
        if left and not await UI.confirm("Sign out with unsynced changes?", "Some changes on this device could not be saved to your account yet. If you sign out now they are lost.", "Sign out anyway", True):
            return
        try:
            await api("/api/logout", "POST")
        except Exception as e:
            # the cookie ends anyway
            pass
        wipeDevice()
        location.href = location.pathname
    C.signOut = sign_out
    def wipeDevice():
        # a shared computer should not keep someone's workspaces or key
        FB.suppressSave = True
        clearTimeout(pushT)
        # nothing may write the workspace back while the page closes
        try:
            for k in Object.keys(localStorage):
                if regex(r"^flowbin_(ws|sync|seen|last)_", "").test(k) or k == "flowbin_ai_v1" or k == "flowbin_ai_open" or k == "flowbin_open":
                    localStorage.removeItem(k)
        except Exception as e:
            # fine
            pass
    C.wipe = wipeDevice
    def switch_to(id):
        try:
            localStorage.setItem("flowbin_last_u" + C.user.id, id)
        except Exception as e:
            # fine
            pass
        location.href = location.pathname + "?w=" + id + location.hash
    C.switchTo = switch_to
    # ---------- the sign-in screen ----------
    def gate(expired, joinCode):
        def fn_resolve(resolve):
            def each_x(x):
                return x.remove()
            document.querySelectorAll(".gate").forEach(each_x)
            mode = "up" if joinCode else "in"
            invEl = h("p", {"class": "ginv", "style": "display:none"})
            # filled in when the invite has been looked up (the form is never redrawn under the person's hands)
            if joinCode:
                def then_r(r):
                    return r.json()
                def then_d(d):
                    if d.workspace:
                        invEl.textContent = ""
                        invEl.append(h("b", {"text": d.by}), " invited you to join ", h("b", {"text": d.workspace}), " as " + ("a viewer" if d.role == "viewer" else "an editor") + ". Sign in or create an account to accept.")
                        invEl.style.display = ""
                def on_error():
                    pass
                fetch("/api/invite/" + encodeURIComponent(joinCode)).then(then_r).then(then_d).catch(on_error)
            root2 = h("div", {"class": "gate", "role": "dialog", "aria-modal": "true", "aria-label": "Sign in to Flowbin"})
            def finish(user):
                root2.classList.add("out")
                def later_2():
                    return root2.remove()
                setTimeout(later_2, 220)
                document.body.classList.remove("gated")
                resolve(user)
            def draw():
                root2.textContent = ""
                err = h("p", {"class": "gerr", "role": "alert"})
                user = h("input", {"class": "inp", "name": "username", "autocomplete": "username", "placeholder": "Username", "aria-label": "Username", "autocapitalize": "none", "spellcheck": "false", "maxlength": 24})
                pw = h("input", {"class": "inp", "type": "password", "name": "password", "autocomplete": "current-password" if mode == "in" else "new-password", "placeholder": "Password", "aria-label": "Password", "maxlength": 200})
                form = h("form", {"class": "gform", "novalidate": True})
                submitBtn = h("button", {"class": "btn pri gbtn", "type": "submit", "text": "Sign in" if mode == "in" else ("Create account" if mode == "up" else "Reset password")})
                def busy(b):
                    submitBtn.disabled = b
                    submitBtn.textContent = "Please wait..." if b else ("Sign in" if mode == "in" else ("Create account" if mode == "up" else "Reset password"))
                if mode == "in":
                    def onclick_3():
                        mode = "rec"
                        draw()
                    form.append(user, pw, h("button", {"class": "glink", "type": "button", "text": "Forgot your password?", "onclick": onclick_3}))
                if mode == "up":
                    disp = h("input", {"class": "inp", "name": "display", "placeholder": "Display name (optional)", "aria-label": "Display name", "maxlength": 40})
                    pw2 = h("input", {"class": "inp", "type": "password", "autocomplete": "new-password", "placeholder": "Confirm password", "aria-label": "Confirm password", "maxlength": 200})
                    form.append(user, disp, pw, pw2, h("p", {"class": "gnote", "text": "Usernames use letters, numbers, dots, dashes and underscores. Passwords need at least 8 characters."}))
                    form._pw2 = pw2
                    form._disp = disp
                if mode == "rec":
                    code = h("input", {"class": "inp", "placeholder": "Recovery code (XXXX-XXXX-XXXX-XXXX)", "aria-label": "Recovery code", "autocomplete": "off", "spellcheck": "false", "maxlength": 24})
                    pw.placeholder = "New password"
                    def onclick_4():
                        mode = "in"
                        draw()
                    form.append(user, code, pw, h("button", {"class": "glink", "type": "button", "text": "Back to sign in", "onclick": onclick_4}))
                    form._code = code
                form.append(err, submitBtn)
                async def on_submit(e):
                    e.preventDefault()
                    err.textContent = ""
                    u = user.value.trim()
                    p = pw.value
                    if not u or not p:
                        err.textContent = "Enter your username and password."
                        return
                    if mode == "up" and p != form._pw2.value:
                        err.textContent = "The two passwords do not match."
                        return
                    busy(True)
                    try:
                        let r
                        if mode == "in":
                            r = await api("/api/login", "POST", {"username": u, "password": p})
                        elif mode == "up":
                            r = await api("/api/register", "POST", {"username": u, "password": p, "display": form._disp.value})
                        else:
                            r = await api("/api/recover", "POST", {"username": u, "password": p, "code": form._code.value})
                        if r.recovery:
                            showRecovery(r.recovery, r.user, mode == "rec")
                        else:
                            finish(r.user)
                    except Exception as e2:
                        err.textContent = e2.message
                        busy(False)
                form.addEventListener("submit", on_submit)
                def map_2([k, t]):
                    def onclick_5():
                        mode = k
                        draw()
                    return h("button", {"class": "gtab" + (" on" if mode == k or k == "in" and mode == "rec" else ""), "role": "tab", "type": "button", "onclick": onclick_5, "text": t})
                tabs = h("div", {"class": "gtabs", "role": "tablist"}, [["in", "Sign in"], ["up", "Create account"]].map(map_2))
                root2.append(h("div", {"class": "gside"}, h("div", {"class": "gbrand"}, h("img", {"src": "logo-white.svg", "alt": "", "width": 44, "height": 34}), h("b", {"text": "Flowbin"})), h("h1", {"text": "One workspace for documents, data and automation."}), h("p", {"text": "Sign in to open your workspace on any device. Pages, databases, tasks and workflows stay in sync, and the AI agent works inside them."}), h("ul", {}, h("li", {"text": "Your AI key stays on your device"}), h("li", {"text": "Passwords are stored as salted hashes"}), h("li", {"text": "Export a full backup at any time"}))), h("div", {"class": "gmain"}, h("div", {"class": "gcard"}, invEl, h("h2", {"text": "Reset your password" if mode == "rec" else ("Your session ended" if expired else ("Create your account" if mode == "up" else "Welcome back"))}), h("p", {"class": "muted sm", "text": "Enter your username, the recovery code you saved when you created the account, and a new password."}) if mode == "rec" else tabs, form, h("p", {"class": "gfoot"}, "Froggy, the Flowbin mascot, is licensed under CC0. ", h("a", {"href": "brand/", "text": "Brand kit"})))))
                def later_3():
                    return user.focus()
                setTimeout(later_3, 30)
            def showRecovery(code, user, isReset):
                root2.textContent = ""
                saved = False
                box = h("div", {"class": "recbox", "text": code})
                def onchange_2(e):
                    go.disabled = not e.target.checked
                cb = h("input", {"type": "checkbox", "id": "recsaved", "onchange": onchange_2})
                def onclick_6():
                    return finish(user)
                go = h("button", {"class": "btn pri gbtn", "disabled": True, "text": "Continue to Flowbin", "onclick": onclick_6})
                def onclick_7():
                    try:
                        navigator.clipboard.writeText(code)
                        UI.toast("Copied.")
                    except Exception as e:
                        # fine
                        pass
                def onclick_8():
                    return UI.download("flowbin-recovery-code.txt", "Flowbin recovery code for " + user.username + "\n\n" + code + "\n\nKeep this file private. Anyone with this code and your username can reset your password.\n")
                root2.append(h("div", {"class": "gmain solo"}, h("div", {"class": "gcard"}, h("h2", {"text": "Password changed" if isReset else "Account created"}), h("p", {"class": "muted", "text": "This is your recovery code. It is the only way to reset your password if you forget it, because Flowbin has no email address on file. Keep it somewhere safe. It is shown only once."}), box, h("div", {"class": "row gap wrap"}, h("button", {"class": "btn", "type": "button", "onclick": onclick_7}, ico("copy"), "Copy"), h("button", {"class": "btn", "type": "button", "onclick": onclick_8}, ico("download"), "Download")), h("label", {"class": "flab inline gcheck"}, cb, h("span", {"text": "I have saved my recovery code"})), go)))
            document.body.classList.add("gated")
            document.body.append(root2)
            draw()
        return Promise(fn_resolve)
    C.reauth = relogin
    async def rename_2(display):
        r = await api("/api/account", "PATCH", {"display": display})
        C.user = r.user
        return r.user
    async def password_2(current, next):
        return api("/api/password", "POST", {"current": current, "new": next})
    async def recovery_2(password):
        return (await api("/api/recovery", "POST", {"password": password})).recovery
    async def sessions_2():
        return (await api("/api/sessions")).sessions
    async def sign_out_others():
        return api("/api/signout-others", "POST")
    async def remove_2(password):
        await api("/api/account", "DELETE", {"password": password})
        wipeDevice()
    C.account = {"rename": rename_2, "password": password_2, "recovery": recovery_2, "sessions": sessions_2, "signOutOthers": sign_out_others, "remove": remove_2}
fn_root_lrhf(window if typeof(window) != "undefined" else globalThis)
