# radix: js wrap
# Onehub + Phosphor: shows your Phosphor account, its themes and its unread messages inside Onehub (Phosphor lets onehub.radii-office.com ask for them with your sign-in cookie).
js("'use strict'")
js(r"""const OH = window.OH, P = OH.phos = { status: 'unknown', me: null, accounts: [], servers: [], themes: [], theme: '', unread: 0, mentions: 0, error: '' };""")
declare OH, P
async def api(path, opt):
    r = await fetch(OH.PHOSPHOR + path, Object.assign({"credentials": "include"}, opt or {}))
    j = await r.json().catch(lambda: {})
    if not r.ok:
        const e = new Error(j.error or ("Phosphor said " + r.status))
        e.status = r.status
        raise e
    return j
P.api = api
@arrow
async def _cbidm3_1():
    try:
        const b = await api("/api/bootstrap")
        P.me = b.me
        P.servers = (b.servers or []).map(lambda s: {"id": s.id, "name": s.name})
        P.settings = b.settings or {}
        let un = 0
        let me = 0
        forin k in b.reads or {}:
            const r = b.reads[k]
            un += r.unread or 0
            me += r.mentions or 0
        const muted = new Set((b.muted or []).map(String))
        js(r"""void muted;""")
        const grew = (un > P.unread) or (me > P.mentions)
        const prevU = P.unread
        const prevM = P.mentions
        P.unread = un
        P.mentions = me
        P.status = "in"
        try:
            const l = JSON.parse(P.settings.themes or "[]")
            P.themes = l.filter(lambda t: (t and Array.isArray(t.c)) and (t.c.length >= 4)) if Array.isArray(l) else []
        except Exception as e:
            P.themes = []
        P.theme = P.settings.theme or ""
        OH.badges.phosphor = un
        if grew and P.ready:
            OH.notify({"app": "phosphor", "title": "You were mentioned in Phosphor" if (me > prevM) else "New messages in Phosphor", "body": (un + " unread") + ((((", " + me) + " mention") + ("" if (me == 1) else "s")) if me else ""), "key": (("phos:" + un) + ":") + me})
        P.ready = True
        OH.emit("phosphor")
        OH.emit("badges")
    except Exception as e:
        P.status = "out" if (e.status == 401) else "blocked"
        P.error = e.message
        P.ready = True
        OH.badges.phosphor = 0
        OH.emit("phosphor")
        OH.emit("badges")
P.poll = _cbidm3_1
@arrow
async def _cbidm3_2():
    try:
        const a = await api("/api/accounts")
        P.accounts = a.accounts or []
        P.current = a.current
    except Exception as e:
        P.accounts = []
    OH.emit("phosphor")
P.loadAccounts = _cbidm3_2
@arrow
async def _cbidm3_3(id):
    await api("/api/accounts/switch", {"method": "POST", "headers": {"content-type": "application/json"}, "body": JSON.stringify({"id": id})})
    await P.poll()
    await P.loadAccounts()
P.switchTo = _cbidm3_3
@arrow
def _cbidm3_4():
    P.poll()
    @arrow
    def _cbidm3_5():
        if not document.hidden:
            P.poll()
    setInterval(_cbidm3_5, 25000)
    # instant: a live connection tells us when something arrives (best effort: needs Phosphor's Onehub update)
    let ws
    let t
    @arrow
    def _cbidm3_6():
        try:
            ws = new WebSocket("wss://phosphor.radii-office.com/ws")
            @arrow
            def _cbidm3_7():
                clearTimeout(t)
                t = setTimeout(P.poll, 600)
            ws.onmessage = _cbidm3_7
            @arrow
            def _cbidm3_8():
                @arrow
                def _cbidm3_9():
                    if (P.status == "in") and OH.isHub:
                        open()
                setTimeout(_cbidm3_9, 8000)
            ws.onclose = _cbidm3_8
        except Exception as e:
            # no sockets
            pass
    open = _cbidm3_6
    @arrow
    def _cbidm3_10():
        if ((P.status == "in") and (not ws)) and OH.isHub:
            open()
    OH.on("phosphor", _cbidm3_10)
P.start = _cbidm3_4
