# radix: strict wrap
# Radii Collab adapter for Hexa! The calendar's events and the Boards (columns + cards) all sync
# live: every event and every card is its own unit, and the card order inside each column is
# merged so two people adding cards at once both keep theirs!
# Comments ride on events and cards, and teammates show as colored dots beside the month title!
app = window.Hexa
RC = window.RadiiCollab
if not app or not RC:
    return
BACKUP_KEY = "hexa_collab_backup"
def clone(x):
    return None if x == undefined or x is null else JSON.parse(JSON.stringify(x))
def has(x):
    return x != undefined and x is not null
picked = None
# { kind: "e" | "k", id }
peersNow = []
layer = None
# ---------- Snapshot: events, boards, columns, cards ----------
def snapshot():
    out = {"bo": app.boards().map(lambda b: b.id)}
    def each_e(e):
        out["e:" + e.id] = e
    app.events().forEach(each_e)
    def each_b(b):
        out["bm:" + b.id] = {"name": b.name}
        out["bc:" + b.id] = b.columns.map(lambda c: c.id)
        def each_c(c):
            out["cm:" + b.id + ":" + c.id] = {"name": c.name}
            out["ko:" + b.id + ":" + c.id] = c.cards.map(lambda k: k.id)
            def each_k(k):
                out["k:" + k.id] = Object.assign({"b": b.id, "c": c.id}, k)
            c.cards.forEach(each_k)
        b.columns.forEach(each_c)
    app.boards().forEach(each_b)
    return clone(out)
# Puts ids from `list` that `out` is missing back in, right after their old neighbor!
def insertMissing(out, list, exists):
    out = out.slice()
    added = False
    def each_id(id, i):
        if out.includes(id) or not exists(id):
            return
        at = 0
        cfor let k = i - 1; k >= 0; k -= 1:
            p = out.indexOf(list[k])
            if p >= 0:
                at = p + 1
                break
        out.splice(at, 0, id)
        added = True
    (list or []).forEach(each_id)
    return [out, added]
def unit(k):
    return clone(RC.unit(k))
def nameOr(u, fallback):
    return u.name if u and has(u.name) and u.name != False else fallback
style = document.documentElement.style
Object.entries({"--rc-a": "#5eead4", "--rc-b": "#14b8a6", "--rc-rim": "#99f6e4", "--rc-glow": "rgba(20, 184, 166, 0.45)"}).forEach(lambda [k, v]: style.setProperty(k, v))
def where(cur):
    if not cur:
        return "Looking around"
    if cur.v == "boards":
        b = app.boards().find(lambda x: x.id == cur.b)
        return "On board " + ("\"" + b.name + "\"" if b else "")
    return "Viewing " + (app.MONTHS[cur.m] + " " + cur.y if has(cur.m) else "the calendar")
def paint():
    host = document.querySelector(".calendar-toolbar .toolbar-hint") or document.querySelector(".calendar-toolbar")
    if not host:
        return
    if not (layer and layer.isConnected):
        layer = document.createElement("div")
        layer.className = "rc-tabdots"
        layer.style.cssText = "display:flex;gap:5px;align-items:center;margin-left:10px"
        host.after(layer)
    RC.keyed(layer, peersNow.map(lambda p: {"key": p.id, "tag": "i", "cls": "", "html": "", "title": p.name + " · " + where(p.cur), "style": "background:" + p.color + ";width:13px;height:13px;border-radius:50%;display:inline-block;border:2px solid #fff;box-shadow:0 1px 4px rgba(0,0,0,.3)"}))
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
    def swap(x):
        return f(Object.assign({}, x)) if x.id == id else x
    if kind == "e":
        app.state.events = app.events().map(swap)
    else:
        app.state.boards = app.boards().map(lambda b: Object.assign({}, b, {"columns": b.columns.map(lambda c: Object.assign({}, c, {"cards": c.cards.map(swap)}))}))
def commit():
    app.persist()
    redraw()
def comment(me, text):
    return {"by": me.id, "name": me.name, "text": text, "at": Date.now()}
def apply_2(_changed, full, lost):
    lost = lost or {}
    local_ = {} if full else snapshot()
    again = []
    def order(key, exists):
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
    # Cards by column, so strays (a card whose column order isn't here yet) still land!
    cardsBy = {}
    def each_k_2(k):
        u = RC.unit(k)
        if u:
            (cardsBy[u.b + ":" + u.c] := cardsBy[u.b + ":" + u.c] or []).push(k.substring(2))
    Array.from(RC.unitKeys("k:")).forEach(each_k_2)
    def bExists(id):
        return has(RC.unit("bm:" + id))
    def map_bid(bid):
        def cExists(cid):
            return has(RC.unit("cm:" + bid + ":" + cid))
        def map_cid(cid):
            here = cardsBy[bid + ":" + cid] or []
            ids = order("ko:" + bid + ":" + cid, lambda id: here.includes(id))
            ids = ids.concat(here.filter(lambda id: not ids.includes(id)))
            def map_id(id):
                k = unit("k:" + id)
                if k:
                    del k.b
                    del k.c
                return k
            return {"id": cid, "name": nameOr(unit("cm:" + bid + ":" + cid), "Column"), "cards": ids.map(map_id)}
        cols = order("bc:" + bid, cExists).map(map_cid)
        return {"id": bid, "name": nameOr(unit("bm:" + bid), "Board"), "columns": cols}
    nextBoards = order("bo", bExists).map(map_bid).filter(lambda b: b.columns.length)
    evs = Array.from(RC.unitKeys("e:")).map(unit).filter(lambda e: e and typeof(e.title) == "string" and app.parseDate(e.date))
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
def begin_2(mode):
    if mode == "guest":
        app.state.events = []
        app.state.boards = []
        app.ensureBoards()
        redraw()
    paint()
def backup_2():
    try:
        localStorage.setItem(BACKUP_KEY, JSON.stringify({"events": app.events(), "boards": app.boards()}))
        return True
    except Exception as e:
        return False
def has_backup():
    try:
        return not not localStorage.getItem(BACKUP_KEY)
    except Exception as e:
        return False
def restore_2():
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
def cursor_2():
    s = app.state
    return {"v": s.view, "d": s.selected, "y": s.year, "m": s.month, "b": s.activeBoard}
def draw_cursors(peers):
    peersNow = Array.from(peers)
    paint()
def follow_2(cur):
    if not cur:
        return
    if cur.v and cur.v != app.state.view:
        app.setViewMode(cur.v)
    if has(cur.y) and has(cur.m):
        app.state.year = cur.y
        app.state.month = cur.m
        app.render()
def list_2():
    out = []
    def each_x(x):
        def each_c_3(c):
            out.push({"id": "e|" + x.id + "|" + c.id, "where": "Event · " + x.title, "items": c.items})
        return (x.comments or []).forEach(each_c_3)
    app.events().forEach(each_x)
    def each_b_2(b):
        def each_col_2(col):
            def each_k_6(k):
                def each_c_11(c):
                    out.push({"id": "k|" + k.id + "|" + c.id, "where": "Card · " + k.title, "items": c.items})
                return (k.comments or []).forEach(each_c_11)
            return col.cards.forEach(each_k_6)
        return b.columns.forEach(each_col_2)
    app.boards().forEach(each_b_2)
    return out
def add_2(text, me):
    if not (picked and picked.kind and findThing(picked.kind, picked.id)):
        RC.toast("Open an event or a card first (click it), then comment!")
        return False
    def update_thing_fn_t(t):
        t.comments = (t.comments or []).concat([{"id": "c" + RC.uid(8), "items": [comment(me, text)]}])
        return t
    updateThing(picked.kind, picked.id, update_thing_fn_t)
    commit()
    return True
def reply_2(id, text, me):
    kind, tid, cid = id.split("|")
    def update_thing_fn_t_2(t):
        t.comments = (t.comments or []).map(lambda c: Object.assign({}, c, {"items": (c.items or []).concat([comment(me, text)])}) if c.id == cid else c)
        return t
    updateThing(kind, tid, update_thing_fn_t_2)
    commit()
def resolve_2(id):
    kind, tid, cid = id.split("|")
    def update_thing_fn_t_3(t):
        cs = (t.comments or []).filter(lambda c: c.id != cid)
        if cs.length:
            t.comments = cs
        else:
            del t.comments
        return t
    updateThing(kind, tid, update_thing_fn_t_3)
    commit()
def jump_2(id):
    kind, tid = id.split("|")
    t = findThing(kind, tid)
    if not t:
        return
    if kind == "e" and t.date:
        app.state.selected = t.date
        p = app.parseDate(t.date)
        if p:
            app.state.year = p.y
            app.state.month = p.m
        if app.state.view != "calendar":
            app.setViewMode("calendar")
        app.render()
    elif kind == "k" and app.state.view != "boards":
        app.setViewMode("boards")
adapter = {"snapshot": snapshot, "apply": apply_2, "mergeable": lambda k: k == "bo" or k.startsWith("bc:") or k.startsWith("ko:"), "begin": begin_2, "backup": backup_2, "hasBackup": has_backup, "restore": restore_2, "cursor": cursor_2, "where": where, "drawCursors": draw_cursors, "follow": follow_2, "comments": {"hint": "Comment on the event or card you opened", "list": list_2, "add": add_2, "reply": reply_2, "resolve": resolve_2, "jump": jump_2}}
# Comments go on the event or card you last opened!
def on_click(e):
    el = e.target.closest and e.target.closest("[onclick]")
    if not el:
        return
    code = el.getAttribute("onclick") or ""
    let m
    if (m := regex(r"editEvent\('([^']+)'\)", "").exec(code)):
        picked = {"kind": "e", "id": m[1]}
        RC.cursorMoved()
    elif (m := regex(r"editCard\('[^']*',\s*'[^']*',\s*'([^']+)'\)", "").exec(code)):
        picked = {"kind": "k", "id": m[1]}
document.addEventListener("click", on_click)
def on_click_2(e):
    card = e.target.closest and e.target.closest(".kanban-card")
    if not card:
        return
    first = card.querySelector("div")
    t = first.textContent if first else undefined
    def each_b_3(b):
        def each_c_13(c):
            def each_k_10(k):
                if k.title == t:
                    picked = {"kind": "k", "id": k.id}
            return c.cards.forEach(each_k_10)
        return b.columns.forEach(each_c_13)
    app.boards().forEach(each_b_3)
document.addEventListener("click", on_click_2, True)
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
