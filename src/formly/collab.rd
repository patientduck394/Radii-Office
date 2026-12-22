# radix: js wrap
# Radii Collab adapter for Formly! The form's title and description are one unit, every field is
# its own unit (label, type, options AND the answer, so everyone sees answers appear live), and
# the field order is merged so two people adding fields at once both keep theirs!
# Redraws wait while you're typing, so what you type is never replaced under you. Comments ride
# on fields, and teammates show as dots on the field they're on!
js("'use strict'")
app = window.Formly
RC = window.RadiiCollab
if (not app) or (not RC):
    return
BACKUP_KEY = "formly_collab_backup"
clone = lambda x: x if ((x == undefined) or (x is null)) else JSON.parse(JSON.stringify(x))
picked = None
peersNow = []
deferTimer = None
listEl = lambda: app.$("form-fields-list")
# Puts ids from `list` that `out` is missing back in, right after their old neighbor!
def insertMissing(out, list, exists):
    out = out.slice()
    added = False
    @arrow
    def _cbio7r_1(id, i):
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
    (list or []).forEach(_cbio7r_1)
    return [out, added]
def labelOf(id):
    f = app.fields().find(lambda x: x.id == id)
    if not f:
        return ""
    return String("" if ((f.label == undefined) or (f.label is null)) else f.label).replace(regex("#[A-Z]+#|~[A-Z-]+~|=[A-Z]+=", "g"), "").slice(0, 30)
def typingInside():
    a = document.activeElement
    return not (not (((a and a.closest) and a.closest("#form-fields-list")) and (((a.tagName == "INPUT") or (a.tagName == "TEXTAREA")) or a.isContentEditable)))
style = document.documentElement.style
js(r"""Object.entries({ '--rc-a': '#c4b5fd', '--rc-b': '#8b5cf6', '--rc-rim': '#ddd6fe', '--rc-glow': 'rgba(139, 92, 246, 0.45)' })
        .forEach(([k, v]) => style.setProperty(k, v));""")
def paint():
    cards = Array.from(listEl().children)
    fs = app.fields()
    @arrow
    def _cbio7r_2(card, i):
        f = fs[i]
        layer = card.querySelector(":scope > .rc-tabdots")
        if not layer:
            layer = document.createElement("div")
            layer.className = "rc-tabdots"
            layer.style.cssText = "position:absolute;top:-7px;right:14px;display:flex;gap:4px"
            card.appendChild(layer)
        n = (f.comments or []).length
        badge = card.querySelector(":scope > .rc-count")
        RC.keyed(layer, peersNow.filter(lambda p: p.cur and (p.cur.f == f.id)).map(lambda p: {"key": p.id, "tag": "i", "cls": "", "title": p.name, "html": "", "style": ("background:" + p.color) + ";width:13px;height:13px;border-radius:50%;display:inline-block;border:2px solid #fff;box-shadow:0 1px 4px rgba(0,0,0,.3)"}))
        if (n > 0) and badge:
            badge.textContent = "💬 " + n
        elif n > 0:
            const b = document.createElement("button")
            b.type = "button"
            b.className = "rc-count"
            b.style.cssText = "position:absolute;top:-9px;left:14px;border:0;border-radius:999px;padding:1px 8px;font:700 11px \"JetBrains Mono\",monospace;color:#fff;background:linear-gradient(180deg,#c4b5fd,#8b5cf6);cursor:pointer"
            b.textContent = "💬 " + n
            b.addEventListener("click", lambda: RC.open("comments"))
            card.appendChild(b)
        elif badge:
            badge.remove()
    cards.slice(0, fs.length).forEach(_cbio7r_2)
def redraw():
    if typingInside():
        # redraw once you stop typing (the state is already updated)!
        clearTimeout(deferTimer)
        deferTimer = setTimeout(lambda: redraw() if typingInside() else app.render(), 900)
    else:
        app.render()
def fieldIdAt(card):
    i = Array.from(listEl().children).indexOf(card)
    f = app.fields()[i] if (i >= 0) else None
    return f.id if f else None
def pick(e):
    c = e.target.closest(".form-field-card")
    if c:
        picked = fieldIdAt(c)
        RC.cursorMoved()
def follow(cur):
    if (not cur) or (not cur.f):
        return
    i = app.fields().findIndex(lambda f: f.id == cur.f)
    c = listEl().children[i] if (i >= 0) else None
    if c:
        c.scrollIntoView({"block": "center", "behavior": "smooth"})
commit = lambda: app.render()
comment = lambda me, text: {"by": me.id, "name": me.name, "text": text, "at": Date.now()}
@arrow
def _cbio7r_3():
    f = app.form()
    snap = {"meta": {"title": f.title, "description": f.description}, "order": f.fields.map(lambda x: x.id)}
    @arrow
    def _cbio7r_4(x):
        snap["f:" + x.id] = clone(x)
    f.fields.forEach(_cbio7r_4)
    return snap
@arrow
def _cbio7r_5(changed, full, lost):
    exists = lambda id: (RC.unit("f:" + id) != undefined) and (RC.unit("f:" + id) is not null)
    lost = lost or {}
    ids = (RC.unit("order") or []).filter(exists)
    let a
    let b
    ids, a = insertMissing(ids, lost.order, exists)
    if full:
        b = False
    else:
        ids, b = insertMissing(ids, app.fields().map(lambda x: x.id), exists)
    mine = {}
    @arrow
    def _cbio7r_6(x):
        mine[x.id] = x
    app.fields().forEach(_cbio7r_6)
    @arrow
    def _cbio7r_7(id):
        cur = mine[id]
        # only fields that changed over there are replaced, the rest stay as you have them
        if (cur and (not full)) and (not (changed and Object.prototype.hasOwnProperty.call(changed, "f:" + id))):
            return cur
        return clone(RC.unit("f:" + id))
    fields = ids.map(_cbio7r_7)
    meta = clone(RC.unit("meta"))
    next = Object.assign({}, app.form(), {"fields": fields})
    if meta:
        next.title = meta.title
        next.description = meta.description
    app.state.form = next
    app.save()
    redraw()
    return ["order"] if (a or b) else []
@arrow
def _cbio7r_8(mode):
    if mode == "guest":
        app.state.form = {"title": "Shared form", "description": "", "fields": []}
        app.state.mode = "builder"
        app.state.locked = False
        app.render()
    paint()
@arrow
def _cbio7r_9():
    try:
        localStorage.setItem(BACKUP_KEY, JSON.stringify(app.form()))
        return True
    except Exception as e:
        return False
@arrow
def _cbio7r_10():
    try:
        return not (not localStorage.getItem(BACKUP_KEY))
    except Exception as e:
        return False
@arrow
def _cbio7r_11():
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
@arrow
def _cbio7r_12(cur):
    n = labelOf(cur.f) if (cur and cur.f) else ""
    return (("On \"" + n) + "\"") if n else "Looking around"
@arrow
def _cbio7r_13(peers):
    peersNow = Array.from(peers)
    paint()
@arrow
def _cbio7r_14():
    out = []
    @arrow
    def _cbio7r_16(f):
        @arrow
        def _cbio7r_17(c):
            out.push({"id": (f.id + "|") + c.id, "where": "Field · " + labelOf(f.id), "items": c.items})
        return (f.comments or []).forEach(_cbio7r_17)
    app.fields().forEach(_cbio7r_16)
    return out
@arrow
def _cbio7r_18(text, me):
    if not app.fields().some(lambda f: f.id == picked):
        RC.toast("Click a field first, then write your comment!")
        return False
    @arrow
    def _cbio7r_19(f):
        f.comments = (f.comments or []).concat([{"id": "c" + RC.uid(8), "items": [comment(me, text)]}])
        return f
    app.updateField(picked, _cbio7r_19)
    commit()
    return True
@arrow
def _cbio7r_20(id, text, me):
    fid, cid = id.split("|")
    @arrow
    def _cbio7r_21(f):
        f.comments = (f.comments or []).map(lambda c: Object.assign({}, c, {"items": (c.items or []).concat([comment(me, text)])}) if (c.id == cid) else c)
        return f
    app.updateField(fid, _cbio7r_21)
    commit()
@arrow
def _cbio7r_22(id):
    fid, cid = id.split("|")
    @arrow
    def _cbio7r_23(f):
        cs = (f.comments or []).filter(lambda c: c.id != cid)
        if cs.length:
            f.comments = cs
        else:
            del f.comments
        return f
    app.updateField(fid, _cbio7r_23)
    commit()
@arrow
def _cbio7r_24(id):
    picked = id.split("|")[0]
    follow({"f": picked})
adapter = {"snapshot": _cbio7r_3, "apply": _cbio7r_5, "mergeable": lambda k: k == "order", "begin": _cbio7r_8, "backup": _cbio7r_9, "hasBackup": _cbio7r_10, "restore": _cbio7r_11, "cursor": lambda: {"f": picked, "m": app.mode()}, "where": _cbio7r_12, "drawCursors": _cbio7r_13, "follow": follow, "comments": {"hint": "Comment on the field you are on", "list": _cbio7r_14, "add": _cbio7r_18, "reply": _cbio7r_20, "resolve": _cbio7r_22, "jump": _cbio7r_24}}
listEl().addEventListener("focusin", pick)
listEl().addEventListener("click", pick)
RC.init({"app": "formly", "appName": "Formly", "docName": "form", "adapter": adapter})
@arrow
def _cbio7r_25():
    RC.changed()
    RC.cursorMoved()
app.changeHooks.push(_cbio7r_25)
app.renderHooks.push(paint)
tr = document.querySelector("#os-title .os-tr")
if tr:
    tr.insertBefore(RC.shareButton(), tr.firstChild)
pads = document.querySelector(".aero-sidebar .pad-selection-stack")
if pads:
    pads.appendChild(RC.shareButton({"cls": "rc-pad pad-toggle-btn", "label": "Share & Chat"}))
