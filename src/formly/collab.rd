# radix: js strict wrap
# Radii Collab adapter for Formly! The form's title and description are one unit, every field is
# its own unit (label, type, options AND the answer, so everyone sees answers appear live), and
# the field order is merged so two people adding fields at once both keep theirs!
# Redraws wait while you're typing, so what you type is never replaced under you. Comments ride
# on fields, and teammates show as dots on the field they're on!
app = window.Formly
RC = window.RadiiCollab
if not app or not RC:
    return
BACKUP_KEY = "formly_collab_backup"
def clone(x):
    return x if x == undefined or x is null else JSON.parse(JSON.stringify(x))
picked = None
peersNow = []
deferTimer = None
def listEl():
    return app.$("form-fields-list")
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
def labelOf(id):
    def find_x(x):
        return x.id == id
    f = app.fields().find(find_x)
    if not f:
        return ""
    return String("" if f.label == undefined or f.label is null else f.label).replace(regex(r"#[A-Z]+#|~[A-Z-]+~|=[A-Z]+=", "g"), "").slice(0, 30)
def typingInside():
    a = document.activeElement
    return not not (a and a.closest and a.closest("#form-fields-list") and (a.tagName == "INPUT" or a.tagName == "TEXTAREA" or a.isContentEditable))
style = document.documentElement.style
def each([k, v]):
    return style.setProperty(k, v)
Object.entries({"--rc-a": "#c4b5fd", "--rc-b": "#8b5cf6", "--rc-rim": "#ddd6fe", "--rc-glow": "rgba(139, 92, 246, 0.45)"}).forEach(each)
def paint():
    cards = Array.from(listEl().children)
    fs = app.fields()
    def each_card(card, i):
        f = fs[i]
        layer = card.querySelector(":scope > .rc-tabdots")
        if not layer:
            layer = document.createElement("div")
            layer.className = "rc-tabdots"
            layer.style.cssText = "position:absolute;top:-7px;right:14px;display:flex;gap:4px"
            card.appendChild(layer)
        n = (f.comments or []).length
        badge = card.querySelector(":scope > .rc-count")
        def keep_p(p):
            return p.cur and p.cur.f == f.id
        def map_p(p):
            return {"key": p.id, "tag": "i", "cls": "", "title": p.name, "html": "", "style": "background:" + p.color + ";width:13px;height:13px;border-radius:50%;display:inline-block;border:2px solid #fff;box-shadow:0 1px 4px rgba(0,0,0,.3)"}
        RC.keyed(layer, peersNow.filter(keep_p).map(map_p))
        if n > 0 and badge:
            badge.textContent = "💬 " + n
        elif n > 0:
            b = document.createElement("button")
            b.type = "button"
            b.className = "rc-count"
            b.style.cssText = "position:absolute;top:-9px;left:14px;border:0;border-radius:999px;padding:1px 8px;font:700 11px \"JetBrains Mono\",monospace;color:#fff;background:linear-gradient(180deg,#c4b5fd,#8b5cf6);cursor:pointer"
            b.textContent = "💬 " + n
            def on_click():
                return RC.open("comments")
            b.addEventListener("click", on_click)
            card.appendChild(b)
        elif badge:
            badge.remove()
    cards.slice(0, fs.length).forEach(each_card)
def redraw():
    if typingInside():
        # redraw once you stop typing (the state is already updated)!
        clearTimeout(deferTimer)
        def later():
            return redraw() if typingInside() else app.render()
        deferTimer = setTimeout(later, 900)
    else:
        app.render()
def fieldIdAt(card):
    i = Array.from(listEl().children).indexOf(card)
    f = app.fields()[i] if i >= 0 else None
    return f.id if f else None
def pick(e):
    c = e.target.closest(".form-field-card")
    if c:
        picked = fieldIdAt(c)
        RC.cursorMoved()
def follow(cur):
    if not cur or not cur.f:
        return
    def find_index_f(f):
        return f.id == cur.f
    i = app.fields().findIndex(find_index_f)
    c = listEl().children[i] if i >= 0 else None
    if c:
        c.scrollIntoView({"block": "center", "behavior": "smooth"})
def commit():
    return app.render()
def comment(me, text):
    return {"by": me.id, "name": me.name, "text": text, "at": Date.now()}
def snapshot_2():
    f = app.form()
    def map_x(x):
        return x.id
    snap = {"meta": {"title": f.title, "description": f.description}, "order": f.fields.map(map_x)}
    def each_x(x):
        snap["f:" + x.id] = clone(x)
    f.fields.forEach(each_x)
    return snap
def apply_2(changed, full, lost):
    def exists(id):
        return RC.unit("f:" + id) != undefined and RC.unit("f:" + id) is not null
    lost = lost or {}
    ids = (RC.unit("order") or []).filter(exists)
    let a
    let b
    ids, a = insertMissing(ids, lost.order, exists)
    if full:
        b = False
    else:
        def map_x_2(x):
            return x.id
        ids, b = insertMissing(ids, app.fields().map(map_x_2), exists)
    mine = {}
    def each_x_2(x):
        mine[x.id] = x
    app.fields().forEach(each_x_2)
    def map_id(id):
        cur = mine[id]
        # only fields that changed over there are replaced, the rest stay as you have them
        if cur and not full and not (changed and Object.prototype.hasOwnProperty.call(changed, "f:" + id)):
            return cur
        return clone(RC.unit("f:" + id))
    fields = ids.map(map_id)
    meta = clone(RC.unit("meta"))
    next = Object.assign({}, app.form(), {"fields": fields})
    if meta:
        next.title = meta.title
        next.description = meta.description
    app.state.form = next
    app.save()
    redraw()
    return ["order"] if a or b else []
def mergeable_2(k):
    return k == "order"
def begin_2(mode):
    if mode == "guest":
        app.state.form = {"title": "Shared form", "description": "", "fields": []}
        app.state.mode = "builder"
        app.state.locked = False
        app.render()
    paint()
def backup_2():
    try:
        localStorage.setItem(BACKUP_KEY, JSON.stringify(app.form()))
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
    if d and Array.isArray(d.fields):
        app.state.form = d
        app.state.mode = "builder"
        app.state.locked = False
        app.render()
        try:
            localStorage.removeItem(BACKUP_KEY)
        except Exception as e:
            # fine
            pass
def cursor_2():
    return {"f": picked, "m": app.mode()}
def where_2(cur):
    n = labelOf(cur.f) if cur and cur.f else ""
    return "On \"" + n + "\"" if n else "Looking around"
def draw_cursors(peers):
    peersNow = Array.from(peers)
    paint()
def list_2():
    out = []
    def each_f(f):
        def each_c(c):
            out.push({"id": f.id + "|" + c.id, "where": "Field · " + labelOf(f.id), "items": c.items})
        return (f.comments or []).forEach(each_c)
    app.fields().forEach(each_f)
    return out
def add_2(text, me):
    def any_f(f):
        return f.id == picked
    if not app.fields().some(any_f):
        RC.toast("Click a field first, then write your comment!")
        return False
    def update_field_fn_f(f):
        f.comments = (f.comments or []).concat([{"id": "c" + RC.uid(8), "items": [comment(me, text)]}])
        return f
    app.updateField(picked, update_field_fn_f)
    commit()
    return True
def reply_2(id, text, me):
    fid, cid = id.split("|")
    def update_field_fn_f_2(f):
        def map_c(c):
            return Object.assign({}, c, {"items": (c.items or []).concat([comment(me, text)])}) if c.id == cid else c
        f.comments = (f.comments or []).map(map_c)
        return f
    app.updateField(fid, update_field_fn_f_2)
    commit()
def resolve_2(id):
    fid, cid = id.split("|")
    def update_field_fn_f_3(f):
        def keep_c(c):
            return c.id != cid
        cs = (f.comments or []).filter(keep_c)
        if cs.length:
            f.comments = cs
        else:
            del f.comments
        return f
    app.updateField(fid, update_field_fn_f_3)
    commit()
def jump_2(id):
    picked = id.split("|")[0]
    follow({"f": picked})
adapter = {"snapshot": snapshot_2, "apply": apply_2, "mergeable": mergeable_2, "begin": begin_2, "backup": backup_2, "hasBackup": has_backup, "restore": restore_2, "cursor": cursor_2, "where": where_2, "drawCursors": draw_cursors, "follow": follow, "comments": {"hint": "Comment on the field you are on", "list": list_2, "add": add_2, "reply": reply_2, "resolve": resolve_2, "jump": jump_2}}
listEl().addEventListener("focusin", pick)
listEl().addEventListener("click", pick)
RC.init({"app": "formly", "appName": "Formly", "docName": "form", "adapter": adapter})
def push_fn():
    RC.changed()
    RC.cursorMoved()
app.changeHooks.push(push_fn)
app.renderHooks.push(paint)
tr = document.querySelector("#os-title .os-tr")
if tr:
    tr.insertBefore(RC.shareButton(), tr.firstChild)
pads = document.querySelector(".aero-sidebar .pad-selection-stack")
if pads:
    pads.appendChild(RC.shareButton({"cls": "rc-pad pad-toggle-btn", "label": "Share & Chat"}))
