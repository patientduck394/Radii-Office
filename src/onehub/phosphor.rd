# radix: js strict wrap
# Onehub + Phosphor: shows your Phosphor account, its themes and its unread messages inside Onehub (Phosphor lets onehub.radii-office.com ask for them with your sign-in cookie).
OH = window.OH
P = (OH.phos := {"status": "unknown", "me": None, "accounts": [], "servers": [], "themes": [], "theme": "", "unread": 0, "mentions": 0, "error": ""})
async def api(path, opt):
    r = await fetch(OH.PHOSPHOR + path, Object.assign({"credentials": "include"}, opt or {}))
    def on_error():
        return {}
    j = await r.json().catch(on_error)
    if not r.ok:
        e = Error(j.error or "Phosphor said " + r.status)
        e.status = r.status
        raise e
    return j
P.api = api
async def poll_2():
    try:
        b = await api("/api/bootstrap")
        P.me = b.me
        def map_s(s):
            return {"id": s.id, "name": s.name}
        P.servers = (b.servers or []).map(map_s)
        P.settings = b.settings or {}
        un = 0
        me = 0
        forin k in b.reads or {}:
            r = b.reads[k]
            un += r.unread or 0
            me += r.mentions or 0
        muted = Set((b.muted or []).map(String))
        void muted
        grew = un > P.unread or me > P.mentions
        prevU = P.unread
        prevM = P.mentions
        P.unread = un
        P.mentions = me
        P.status = "in"
        try:
            l = JSON.parse(P.settings.themes or "[]")
            def keep_t(t):
                return t and Array.isArray(t.c) and t.c.length >= 4
            P.themes = l.filter(keep_t) if Array.isArray(l) else []
        except Exception as e:
            P.themes = []
        P.theme = P.settings.theme or ""
        OH.badges.phosphor = un
        if grew and P.ready:
            OH.notify({"app": "phosphor", "title": "You were mentioned in Phosphor" if me > prevM else "New messages in Phosphor", "body": un + " unread" + (", " + me + " mention" + ("" if me == 1 else "s") if me else ""), "key": "phos:" + un + ":" + me})
        P.ready = True
        OH.emit("phosphor")
        OH.emit("badges")
    except Exception as e:
        P.status = "out" if e.status == 401 else "blocked"
        P.error = e.message
        P.ready = True
        OH.badges.phosphor = 0
        OH.emit("phosphor")
        OH.emit("badges")
P.poll = poll_2
async def load_accounts():
    try:
        a = await api("/api/accounts")
        P.accounts = a.accounts or []
        P.current = a.current
    except Exception as e:
        P.accounts = []
    OH.emit("phosphor")
P.loadAccounts = load_accounts
async def switch_to(id):
    await api("/api/accounts/switch", {"method": "POST", "headers": {"content-type": "application/json"}, "body": JSON.stringify({"id": id})})
    await P.poll()
    await P.loadAccounts()
P.switchTo = switch_to
def start_2():
    P.poll()
    def every():
        if not document.hidden:
            P.poll()
    setInterval(every, 25000)
    # instant: a live connection tells us when something arrives (best effort: needs Phosphor's Onehub update)
    let ws
    let t
    def open():
        try:
            ws = WebSocket("wss://phosphor.radii-office.com/ws")
            def onmessage_2():
                clearTimeout(t)
                t = setTimeout(P.poll, 600)
            ws.onmessage = onmessage_2
            def onclose_2():
                def later():
                    if P.status == "in" and OH.isHub:
                        open()
                setTimeout(later, 8000)
            ws.onclose = onclose_2
        except Exception as e:
            # no sockets
            pass
    def on_fn():
        if P.status == "in" and not ws and OH.isHub:
            open()
    OH.on("phosphor", on_fn)
P.start = start_2
