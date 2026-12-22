# radix: js wrap
# =====================================================================
# Radii Collab adapter for Cabinet! The shared thing is the ACTIVE
# drawer. Every file and folder is its own synced unit (with its parent),
# each folder keeps two merged order lists (files + folders), and the
# drawer name rides in one more unit! Joining a drawer opens it as a NEW
# drawer, so your own drawers are never touched! Comments attach to the
# folder you're in (or the drawer itself at the top), and teammates show
# as little colored dots next to the drawer title with the folder they're
# in on hover!
# =====================================================================
js("'use strict'")
cab = window.RadiiCabinet and window.RadiiCabinet._collab
if (not window.RadiiCollab) or (not cab):
    return
RC = window.RadiiCollab
root = document.documentElement.style
root.setProperty("--rc-a", "#ff9a8f")
root.setProperty("--rc-b", "#FF6B5E")
root.setProperty("--rc-rim", "#ffc2bb")
root.setProperty("--rc-glow", "rgba(255, 107, 94, 0.45)")
def clone(o):
    return JSON.parse(JSON.stringify(o))
ROOT = "root"
# ---------- Snapshot: the drawer flattened into units ----------
def snapshot():
    d = cab.drawer()
    out = {"meta": {"name": d.name, "comments": d.comments or []}}
    js(r"""(function walk(P, files, folders) {
            out['of:' + P] = files.map(function (f) { return f.id; });
            out['od:' + P] = folders.map(function (f) { return f.id; });
            files.forEach(function (f) { out['n:' + f.id] = Object.assign({ k: 'f', p: P }, f); });
            folders.forEach(function (f) {
                const n = Object.assign({ k: 'd', p: P }, f);
                delete n.files; delete n.folders;
                out['n:' + f.id] = n;
                walk(f.id, f.files || [], f.folders || []);
            });
        })(ROOT, d.files, d.folders);""")
    return out
def insertMissing(out, list, exists):
    added = False
    def _cb935p_1(id, i):
        if (out.indexOf(id) != (-1)) or (not exists(id)):
            return
        at = 0
        cfor let k = i - 1; k >= 0; k -= 1:
            const p = out.indexOf(list[k])
            if p != (-1):
                at = p + 1
                break
        out.splice(at, 0, id)
        added = True
    (list or []).forEach(_cb935p_1)
    return added
# ---------- Apply: rebuild the tree from the units ----------
def apply(changed, full, lost):
    lost = lost or {}
    again = []
    local_ = {} if full else snapshot()
    # Group node units by parent so strays still land somewhere!
    kids = {}
    def _cb935p_2(k):
        u = RC.unit(k)
        if (not u) or (not u.k):
            return
        js(r"""(kids[u.p] = kids[u.p] || []).push({ id: k.slice(2), u: u });""")
    RC.unitKeys("n:").forEach(_cb935p_2)
    def order(key, kind, P):
        def _cb935p_3(x):
            return x.u.k == kind
        def _cb935p_4(x):
            return x.id
        have = (kids[P] or []).filter(_cb935p_3).map(_cb935p_4)
        def _cb935p_5(id):
            return have.indexOf(id) != (-1)
        ids = (RC.unit(key) or []).filter(_cb935p_5)
        def _cb935p_6(id):
            return have.indexOf(id) != (-1)
        exists = _cb935p_6
        a = insertMissing(ids, lost[key], exists)
        b = False if full else insertMissing(ids, local_[key], exists)
        if a or b:
            again.push(key)
        def _cb935p_7(id):
            if ids.indexOf(id) == (-1):
                ids.push(id)
        have.forEach(_cb935p_7)
        return ids
    seen = {}
    def build(P):
        def _cb935p_8(id):
            n = clone(RC.unit("n:" + id))
            del n.k
            del n.p
            return n
        files = order("of:" + P, "f", P).map(_cb935p_8)
        folders = []
        def _cb935p_9(id):
            if seen[id]:
                return
            seen[id] = True
            n = clone(RC.unit("n:" + id))
            del n.k
            del n.p
            n.files = []
            n.folders = []
            sub = build(id)
            n.files = sub.files
            n.folders = sub.folders
            folders.push(n)
        order("od:" + P, "d", P).forEach(_cb935p_9)
        return {"files": files, "folders": folders}
    t = build(ROOT)
    meta = RC.unit("meta") or {}
    cab.set(meta.name or cab.drawer().name, t.files, t.folders, meta.comments or [])
    drawSoon()
    return again
# ---------- Sessions: joining opens a NEW drawer ----------
OWN = "cabinet_collab_own_drawer"
ownId = None
try:
    ownId = localStorage.getItem(OWN)
except Exception as e:
    pass
def backup():
    ownId = cab.id()
    try:
        localStorage.setItem(OWN, ownId)
    except Exception as e:
        pass
    return True
def hasBackup():
    return ((not (not ownId)) and cab.has(ownId)) and (cab.id() != ownId)
def restore():
    if (not ownId) or (not cab.has(ownId)):
        return
    shared = cab.id()
    cab.switchTo(ownId)
    # The shared copy stays as its own drawer, so nothing is lost!
    try:
        localStorage.removeItem(OWN)
    except Exception as e:
        pass
    ownId = None
    if shared != cab.id():
        # kept in the drawer list on purpose
        pass
def begin(mode):
    if mode == "guest":
        if not ownId:
            backup()
        cab.fresh("Shared Drawer")
    drawSoon()
# ---------- Presence: dots by the title, folder on hover ----------
def nameOf(path):
    if (not path) or (not path.length):
        return "the top of the drawer"
    id = path[path.length - 1]
    hit = None
    js(r"""(function walk(list) { list.forEach(function (f) { if (f.id === id) hit = f; if (!hit) walk(f.folders || []); }); })(cab.drawer().folders);""")
    return hit.name if hit else "a folder"
def cursor():
    return {"path": cab.path()}
def where(cur):
    return ("In " + nameOf(cur.path)) if cur else "Browsing"
layer = None
peersNow = []
drawQ = False
def drawSoon():
    if drawQ:
        return
    drawQ = True
    def _cb935p_10():
        drawQ = False
        drawCursors(peersNow)
    requestAnimationFrame(_cb935p_10)
def drawCursors(peers):
    peersNow = peers
    head = document.querySelector(".drawer-menu-head")
    if not head:
        return
    if (not layer) or (layer.parentNode != head):
        layer = document.createElement("div")
        layer.className = "rc-tabdots rc-cab-dots"
        layer.style.cssText = "display:flex;gap:6px;align-items:center;margin-top:8px;min-height:0"
        const h1 = head.querySelector("h1")
        ((h1 and h1.parentNode) or head).appendChild(layer)
    # Keyed: a dot pops once when someone arrives and shrinks away when they leave!
    def _cb935p_11(p):
        return {"key": p.id, "tag": "i", "cls": "", "style": ("background:" + p.color) + ";width:12px;height:12px;border-radius:50%;display:inline-block;border:2px solid #fff;box-shadow:0 1px 4px rgba(0,0,0,.3)", "title": (p.name + " · ") + where(p.cur), "html": ""}
    RC.keyed(layer, peers.map(_cb935p_11))
def follow(cur):
    if cur and cur.path:
        cab.goPath(cur.path)
def _cb935p_12():
    RC.cursorMoved()
new MutationObserver(_cb935p_12).observe(document.getElementById("folder-breadcrumb") or document.body, {"childList": True, "subtree": True})
# ---------- Comments: on the folder you're in, or the drawer ----------
def findFolder(id):
    hit = None
    trail = []
    js(r"""(function walk(list, t) { list.forEach(function (f) { if (hit) return; const tt = t.concat(f.id); if (f.id === id) { hit = f; trail = tt; } else walk(f.folders || [], tt); }); })(cab.drawer().folders, []);""")
    return {"f": hit, "trail": trail} if hit else None
def target(id):
    return cab.drawer() if (id == ROOT) else (findFolder(id) or {}).f
def curTarget():
    p = cab.path()
    return {"id": p[p.length - 1], "t": target(p[p.length - 1])} if p.length else {"id": ROOT, "t": cab.drawer()}
def commit():
    cab.set(cab.drawer().name, cab.drawer().files, cab.drawer().folders, cab.drawer().comments)
def _cb935p_13():
    out = []
    d = cab.drawer()
    def _cb935p_14(c):
        out.push({"id": (ROOT + "|") + c.id, "where": "Drawer · " + d.name, "items": c.items})
    (d.comments or []).forEach(_cb935p_14)
    js(r"""(function walk(list) { list.forEach(function (f) { (f.comments || []).forEach(function (c) { out.push({ id: f.id + '|' + c.id, where: 'Folder · ' + f.name, items: c.items }); }); walk(f.folders || []); }); })(d.folders);""")
    return out
def _cb935p_15(text, me):
    c = curTarget()
    if not c.t:
        RC.toast("Open a folder first, or stay at the top for a drawer comment!")
        return False
    c.t.comments = c.t.comments or []
    c.t.comments.push({"id": "c" + RC.uid(8), "items": [{"by": me.id, "name": me.name, "text": text, "at": Date.now()}]})
    commit()
    return True
def _cb935p_16(id, text, me):
    p = id.split("|")
    t = target(p[0])
    def _cb935p_17(x):
        return x.id == p[1]
    c = t and (t.comments or []).find(_cb935p_17)
    if c:
        c.items.push({"by": me.id, "name": me.name, "text": text, "at": Date.now()})
        commit()
def _cb935p_18(id):
    p = id.split("|")
    t = target(p[0])
    if t:
        def _cb935p_19(x):
            return x.id != p[1]
        t.comments = (t.comments or []).filter(_cb935p_19)
        if not t.comments.length:
            del t.comments
        commit()
def _cb935p_20(id):
    p = id.split("|")[0]
    if p == ROOT:
        cab.goPath([])
    else:
        const hit = findFolder(p)
        if hit:
            cab.goPath(hit.trail)
comments = {"hint": "Comment on the folder you are in (or the drawer)", "list": _cb935p_13, "add": _cb935p_15, "reply": _cb935p_16, "resolve": _cb935p_18, "jump": _cb935p_20}
def _cb935p_21(k):
    return (k.indexOf("of:") == 0) or (k.indexOf("od:") == 0)
RC.init({"app": "cabinet", "appName": "Cabinet", "docName": "drawer", "adapter": {"snapshot": snapshot, "apply": apply, "mergeable": _cb935p_21, "begin": begin, "backup": backup, "hasBackup": hasBackup, "restore": restore, "cursor": cursor, "where": where, "drawCursors": drawCursors, "follow": follow, "comments": comments}})
def _cb935p_22():
    RC.changed()
    drawSoon()
window.onCabinetChange = _cb935p_22
tr = document.querySelector("#os-title .os-tr")
if tr:
    tr.insertBefore(RC.shareButton(), tr.firstChild)
pads = document.querySelector("#sidebar .pad-selection-stack")
if pads:
    pads.appendChild(RC.shareButton({"cls": "rc-pad pad-toggle-btn", "label": "Share & Chat"}))
