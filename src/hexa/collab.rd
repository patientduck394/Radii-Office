# radix: js wrap
# Radii Collab adapter for Hexa! The calendar's events and the Boards (columns + cards) all sync
# live: every event and every card is its own unit, and the card order inside each column is
# merged so two people adding cards at once both keep theirs!
# Comments ride on events and cards, and teammates show as colored dots beside the month title!
js("'use strict'")
app = window.Hexa
RC = window.RadiiCollab
if (not app) or (not RC):
    return
BACKUP_KEY = "hexa_collab_backup"
clone = lambda x: None if ((x == undefined) or (x is null)) else JSON.parse(JSON.stringify(x))
has = lambda x: (x != undefined) and (x is not null)
picked = None
# { kind: "e" | "k", id }
peersNow = []
layer = None
# ---------- Snapshot: events, boards, columns, cards ----------
def snapshot():
    out = {"bo": app.boards().map(lambda b: b.id)}
    @arrow
    def _cbwagc_1(e):
        out["e:" + e.id] = e
    app.events().forEach(_cbwagc_1)
    @arrow
    def _cbwagc_2(b):
        out["bm:" + b.id] = {"name": b.name}
        out["bc:" + b.id] = b.columns.map(lambda c: c.id)
        @arrow
        def _cbwagc_3(c):
            out[(("cm:" + b.id) + ":") + c.id] = {"name": c.name}
            out[(("ko:" + b.id) + ":") + c.id] = c.cards.map(lambda k: k.id)
            @arrow
            def _cbwagc_4(k):
                out["k:" + k.id] = Object.assign({"b": b.id, "c": c.id}, k)
            c.cards.forEach(_cbwagc_4)
        b.columns.forEach(_cbwagc_3)
    app.boards().forEach(_cbwagc_2)
    return clone(out)
# Puts ids from `list` that `out` is missing back in, right after their old neighbor!
def insertMissing(out, list, exists):
    out = out.slice()
    added = False
    @arrow
    def _cbwagc_5(id, i):
        if out.includes(id) or (not exists(id)):
            return
        at = 0
        cfor let k = i - 1; k >= 0; k -= 1:
            const p = out.indexOf(list[k])
            if p >= 0:
                at = p + 1
                break
        out.splice(at, 0, id)
        added = True
    (list or []).forEach(_cbwagc_5)
    return [out, added]
unit = lambda k: clone(RC.unit(k))
nameOr = lambda u, fallback: u.name if ((u and has(u.name)) and (u.name != False)) else fallback
style = document.documentElement.style
js(r"""Object.entries({ '--rc-a': '#5eead4', '--rc-b': '#14b8a6', '--rc-rim': '#99f6e4', '--rc-glow': 'rgba(20, 184, 166, 0.45)' })
        .forEach(([k, v]) => style.setProperty(k, v));""")
def where(cur):
    if not cur:
        return "Looking around"
    if cur.v == "boards":
        const b = app.boards().find(lambda x: x.id == cur.b)
        return "On board " + ((("\"" + b.name) + "\"") if b else "")
    return "Viewing " + (((app.MONTHS[cur.m] + " ") + cur.y) if has(cur.m) else "the calendar")
def paint():
    host = document.querySelector(".calendar-toolbar .toolbar-hint") or document.querySelector(".calendar-toolbar")
    if not host:
        return
    if not (layer and layer.isConnected):
        layer = document.createElement("div")
        layer.className = "rc-tabdots"
        layer.style.cssText = "display:flex;gap:5px;align-items:center;margin-left:10px"
        host.after(layer)
    RC.keyed(layer, peersNow.map(lambda p: {"key": p.id, "tag": "i", "cls": "", "html": "", "title": (p.name + " · ") + where(p.cur), "style": ("background:" + p.color) + ";width:13px;height:13px;border-radius:50%;display:inline-block;border:2px solid #fff;box-shadow:0 1px 4px rgba(0,0,0,.3)"}))
    document.querySelectorAll("[data-rc-id]").forEach(lambda e: e.removeAttribute("data-rc-id"))
def redraw():
    app.render()
    if app.state.view == "boards":
        app.renderBoards()
def findThing(kind, id):
    if kind == "e":
        return app.events().find(lambda e: e.id == id) or None
    for b in app.boards():
        for c in b.columns:
            for k in c.cards:
                if k.id == id:
                    return k
    return None
def updateThing(kind, id, f):
    swap = lambda x: f(Object.assign({}, x)) if (x.id == id) else x
    if kind == "e":
        app.state.events = app.events().map(swap)
    else:
        app.state.boards = app.boards().map(lambda b: Object.assign({}, b, {"columns": b.columns.map(lambda c: Object.assign({}, c, {"cards": c.cards.map(swap)}))}))
def commit():
    app.persist()
    redraw()
comment = lambda me, text: {"by": me.id, "name": me.name, "text": text, "at": Date.now()}
@arrow
def _cbwagc_6(_changed, full, lost):
    lost = lost or {}
    local_ = {} if full else snapshot()
    again = []
    @arrow
    def _cbwagc_7(key, exists):
        ids = (RC.unit(key) or []).filter(exists)
        let a
        let b
        ids, a = insertMissing(ids, lost[key], exists)
        if full:
            b = False
        else:
            ids, b = insertMissing(ids, local_[key], exists)
        if a or b:
            again.push(key)
        return ids
    order = _cbwagc_7
    # Cards by column, so strays (a card whose column order isn't here yet) still land!
    cardsBy = {}
    @arrow
    def _cbwagc_8(k):
        u = RC.unit(k)
        if u:
            js(r"""(cardsBy[u.b + ':' + u.c] = cardsBy[u.b + ':' + u.c] || []).push(k.substring(2));""")
    Array.from(RC.unitKeys("k:")).forEach(_cbwagc_8)
    bExists = lambda id: has(RC.unit("bm:" + id))
    @arrow
    def _cbwagc_9(bid):
        cExists = lambda cid: has(RC.unit((("cm:" + bid) + ":") + cid))
        @arrow
        def _cbwagc_10(cid):
            here = cardsBy[(bid + ":") + cid] or []
            ids = order((("ko:" + bid) + ":") + cid, lambda id: here.includes(id))
            ids = ids.concat(here.filter(lambda id: not ids.includes(id)))
            @arrow
            def _cbwagc_11(id):
                k = unit("k:" + id)
                if k:
                    del k.b
                    del k.c
                return k
            return {"id": cid, "name": nameOr(unit((("cm:" + bid) + ":") + cid), "Column"), "cards": ids.map(_cbwagc_11)}
        cols = order("bc:" + bid, cExists).map(_cbwagc_10)
        return {"id": bid, "name": nameOr(unit("bm:" + bid), "Board"), "columns": cols}
    nextBoards = order("bo", bExists).map(_cbwagc_9).filter(lambda b: b.columns.length)
    evs = Array.from(RC.unitKeys("e:")).map(unit).filter(lambda e: (e and ((typeof(e.title)) == "string")) and app.parseDate(e.date))
    app.state.events = evs
    app.state.boards = nextBoards
    app.ensureBoards()
    # save quietly: this change came FROM the session, so no RC.changed() echo
    try:
        localStorage.setItem(app.STORAGE_KEY, JSON.stringify(app.saveJson()))
    except Exception as e:
        # fine
        pass
    redraw()
    paint()
    return again
@arrow
def _cbwagc_12(mode):
    if mode == "guest":
        app.state.events = []
        app.state.boards = []
        app.ensureBoards()
        redraw()
    paint()
@arrow
def _cbwagc_13():
    try:
        localStorage.setItem(BACKUP_KEY, JSON.stringify({"events": app.events(), "boards": app.boards()}))
        return True
    except Exception as e:
        return False
@arrow
def _cbwagc_14():
    try:
        return not (not localStorage.getItem(BACKUP_KEY))
    except Exception as e:
        return False
@arrow
def _cbwagc_15():
    d = JSON.parse(localStorage.getItem(BACKUP_KEY) or "null")
    if not d:
        return
    app.state.events = d.events if Array.isArray(d.events) else []
    app.state.boards = d.boards if Array.isArray(d.boards) else []
    app.ensureBoards()
    app.persist()
    redraw()
    try:
        localStorage.removeItem(BACKUP_KEY)
    except Exception as e:
        # fine
        pass
@arrow
def _cbwagc_16():
    s = app.state
    return {"v": s.view, "d": s.selected, "y": s.year, "m": s.month, "b": s.activeBoard}
@arrow
def _cbwagc_17(peers):
    peersNow = Array.from(peers)
    paint()
@arrow
def _cbwagc_18(cur):
    if not cur:
        return
    if cur.v and (cur.v != app.state.view):
        app.setViewMode(cur.v)
    if has(cur.y) and has(cur.m):
        app.state.year = cur.y
        app.state.month = cur.m
        app.render()
@arrow
def _cbwagc_19():
    out = []
    @arrow
    def _cbwagc_21(x):
        @arrow
        def _cbwagc_22(c):
            out.push({"id": (("e|" + x.id) + "|") + c.id, "where": "Event · " + x.title, "items": c.items})
        return (x.comments or []).forEach(_cbwagc_22)
    app.events().forEach(_cbwagc_21)
    @arrow
    def _cbwagc_30(b):
        @arrow
        def _cbwagc_34(col):
            @arrow
            def _cbwagc_36(k):
                @arrow
                def _cbwagc_37(c):
                    out.push({"id": (("k|" + k.id) + "|") + c.id, "where": "Card · " + k.title, "items": c.items})
                return (k.comments or []).forEach(_cbwagc_37)
            return col.cards.forEach(_cbwagc_36)
        return b.columns.forEach(_cbwagc_34)
    app.boards().forEach(_cbwagc_30)
    return out
@arrow
def _cbwagc_38(text, me):
    if not ((picked and picked.kind) and findThing(picked.kind, picked.id)):
        RC.toast("Open an event or a card first (click it), then comment!")
        return False
    @arrow
    def _cbwagc_39(t):
        t.comments = (t.comments or []).concat([{"id": "c" + RC.uid(8), "items": [comment(me, text)]}])
        return t
    updateThing(picked.kind, picked.id, _cbwagc_39)
    commit()
    return True
@arrow
def _cbwagc_40(id, text, me):
    kind, tid, cid = id.split("|")
    @arrow
    def _cbwagc_41(t):
        t.comments = (t.comments or []).map(lambda c: Object.assign({}, c, {"items": (c.items or []).concat([comment(me, text)])}) if (c.id == cid) else c)
        return t
    updateThing(kind, tid, _cbwagc_41)
    commit()
@arrow
def _cbwagc_42(id):
    kind, tid, cid = id.split("|")
    @arrow
    def _cbwagc_43(t):
        cs = (t.comments or []).filter(lambda c: c.id != cid)
        if cs.length:
            t.comments = cs
        else:
            del t.comments
        return t
    updateThing(kind, tid, _cbwagc_43)
    commit()
@arrow
def _cbwagc_44(id):
    kind, tid = id.split("|")
    t = findThing(kind, tid)
    if not t:
        return
    if (kind == "e") and t.date:
        app.state.selected = t.date
        const p = app.parseDate(t.date)
        if p:
            app.state.year = p.y
            app.state.month = p.m
        if app.state.view != "calendar":
            app.setViewMode("calendar")
        app.render()
    elif (kind == "k") and (app.state.view != "boards"):
        app.setViewMode("boards")
adapter = {"snapshot": snapshot, "apply": _cbwagc_6, "mergeable": lambda k: ((k == "bo") or k.startsWith("bc:")) or k.startsWith("ko:"), "begin": _cbwagc_12, "backup": _cbwagc_13, "hasBackup": _cbwagc_14, "restore": _cbwagc_15, "cursor": _cbwagc_16, "where": where, "drawCursors": _cbwagc_17, "follow": _cbwagc_18, "comments": {"hint": "Comment on the event or card you opened", "list": _cbwagc_19, "add": _cbwagc_38, "reply": _cbwagc_40, "resolve": _cbwagc_42, "jump": _cbwagc_44}}
# Comments go on the event or card you last opened!
@arrow
def _cbwagc_45(e):
    el = e.target.closest and e.target.closest("[onclick]")
    if not el:
        return
    code = el.getAttribute("onclick") or ""
    let m
    js(r"""if ((m = /editEvent\('([^']+)'\)/.exec(code))) {
            picked = { kind: 'e', id: m[1] };
            RC.cursorMoved();
        } else if ((m = /editCard\('[^']*',\s*'[^']*',\s*'([^']+)'\)/.exec(code))) {
            picked = { kind: 'k', id: m[1] };
        }""")
document.addEventListener("click", _cbwagc_45)
@arrow
def _cbwagc_46(e):
    card = e.target.closest and e.target.closest(".kanban-card")
    if not card:
        return
    first = card.querySelector("div")
    t = first.textContent if first else undefined
    @arrow
    def _cbwagc_50(b):
        @arrow
        def _cbwagc_52(c):
            @arrow
            def _cbwagc_53(k):
                if k.title == t:
                    picked = {"kind": "k", "id": k.id}
            return c.cards.forEach(_cbwagc_53)
        return b.columns.forEach(_cbwagc_52)
    app.boards().forEach(_cbwagc_50)
document.addEventListener("click", _cbwagc_46, True)
RC.init({"app": "hexa", "appName": "Hexa", "docName": "calendar", "adapter": adapter})
app.persistHooks.push(lambda: RC.changed())
app.renderHooks.push(lambda: RC.cursorMoved())
app.viewHooks.push(lambda: RC.cursorMoved())
tr = document.querySelector("#os-title .os-tr")
if tr:
    tr.insertBefore(RC.shareButton(), tr.firstChild)
pads = document.querySelector(".aero-sidebar .pad-selection-stack")
if pads:
    pads.appendChild(RC.shareButton({"cls": "rc-pad action-btn", "label": "Share & Chat"}))
