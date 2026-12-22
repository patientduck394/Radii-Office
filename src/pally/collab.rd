# radix: js wrap
# Pally Live (Unlicense / CC0): share a design by link and work on it together. Changes go out element by element (last write wins), pointers and
# who-is-here arrive live. The "edit" link changes the design, the "view" link only watches. Needs the Pally Cloud Worker (pally.radii-office.com).
js("'use strict'")
P = window.Palette
if not P:
    return
def _cb3bp4_1(id):
    return document.getElementById(id)
$ = _cb3bp4_1
ON_CLOUD = (location.hostname == "pally.radii-office.com") or ((location.hostname == "localhost") and (location.port == "8787"))
CLOUD = window.PALLY_CLOUD or (location.origin if ON_CLOUD else "https://pally.radii-office.com")
WS = CLOUD.replace(regex("^http", ""), "ws")
def el(t, c, h):
    var e = document.createElement(t)
    if c:
        e.className = c
    if h != None:
        e.innerHTML = h
    return e
def toast(m):
    if window.PallyPro and PallyPro.toast:
        PallyPro.toast(m)
def esc(s):
    def _cb3bp4_2(c):
        return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c]
    return String(s).replace(regex("[&<>\"]", "g"), _cb3bp4_2)
ws = None
role = ""
you = ""
link = None
people = []
last = None
applying = False
known = {}
poll = 0
curT = 0
retry = 0
cursors = {}
myName = ""
try:
    myName = localStorage.getItem("pally_name") or ""
except Exception as e:
    pass
# every design has its OWN links: pally_links maps a design's id to { id, edit, view } of its live copy, and one live room belongs to one design only
LINKS = {}
try:
    LINKS = JSON.parse(localStorage.getItem("pally_links") or "{}") or {}
except Exception as e:
    LINKS = {}
def saveLinks():
    try:
        localStorage.setItem("pally_links", JSON.stringify(LINKS))
    except Exception as e:
        # fine
        pass
def remember(designId, l):
    if (not designId) or (not l):
        return
    LINKS[designId] = {"id": l.id, "edit": l.edit or None, "view": l.view or None}
    saveLinks()
def forget(designId):
    if designId and LINKS[designId]:
        del LINKS[designId]
        saveLinks()
liveDesign = ""
# the design (its id in this browser) that the open room belongs to
# Embedded in another Radii app (Flowbin shows a live design inside a page): ?embed=1 hides the chrome that leaves the design, ?name= is who is working
QS = new URLSearchParams(location.search)
EMBED = QS.get("embed") == "1"
if QS.get("name"):
    myName = String(QS.get("name")).trim().slice(0, 24) or myName
if EMBED:
    document.documentElement.classList.add("embed")
# ----- what changed since last time: ops -----
def metaOf(d):
    o = {}
    def _cb3bp4_3(k):
        if (k != "pages") and (k != "cur"):
            o[k] = d[k]
    Object.keys(d).forEach(_cb3bp4_3)
    return o
def ppOf(p):
    o = {}
    def _cb3bp4_4(k):
        if k != "els":
            o[k] = p[k]
    Object.keys(p).forEach(_cb3bp4_4)
    return o
def snapshot(d):
    def _cb3bp4_5(p):
        m = {}
        def _cb3bp4_6(e):
            m[e.id] = JSON.stringify(e)
        p.els.forEach(_cb3bp4_6)
        def _cb3bp4_7(e):
            return e.id
        return {"pp": JSON.stringify(ppOf(p)), "m": m, "ord": p.els.map(_cb3bp4_7).join(",")}
    s = {"meta": JSON.stringify(metaOf(d)), "pages": d.pages.map(_cb3bp4_5)}
    return s
def diff():
    d = P.doc()
    cur = snapshot(d)
    ops = []
    if cur.meta != last.meta:
        ops.push({"k": "meta", "v": metaOf(d)})
    if cur.pages.length != last.pages.length:
        ops.push({"k": "pages", "pages": d.pages})
    else:
        def _cb3bp4_8(p, i):
            q = last.pages[i]
            pg = d.pages[i]
            if p.pp != q.pp:
                ops.push({"k": "pp", "i": i, "v": ppOf(pg)})
            def _cb3bp4_9(e):
                if p.m[e.id] != q.m[e.id]:
                    ops.push({"k": "el", "i": i, "e": e})
            pg.els.forEach(_cb3bp4_9)
            def _cb3bp4_10(id):
                if not (id in p.m):
                    ops.push({"k": "del", "i": i, "id": id})
            Object.keys(q.m).forEach(_cb3bp4_10)
            def _cb3bp4_11(id):
                return id in p.m
            if (p.ord != q.ord) and Object.keys(q.m).every(_cb3bp4_11):
                def _cb3bp4_12(e):
                    return e.id
                ops.push({"k": "ord", "i": i, "ids": pg.els.map(_cb3bp4_12)})
        cur.pages.forEach(_cb3bp4_8)
    imgs = P.IMG()
    def _cb3bp4_13(k):
        if not known[k]:
            known[k] = 1
            ops.push({"k": "img", "id": k, "src": imgs[k]})
    Object.keys(imgs).forEach(_cb3bp4_13)
    last = cur
    return ops
def tick():
    if ((((not ws) or (ws.readyState != 1)) or (not last)) or applying) or (role != "edit"):
        return
    ops = diff()
    if not ops.length:
        return
    cfor var i = 0; i < ops.length; i += 40:
        ws.send(JSON.stringify({"t": "ops", "ops": ops.slice(i, i + 40)}))
def applyOps(ops):
    applying = True
    try:
        var d = P.doc()
        var imgs = P.IMG()
        def _cb3bp4_14(op):
            if op.k == "img":
                imgs[op.id] = op.src
                known[op.id] = 1
                window.PL.loadImg(op.id, op.src)
                return
            if op.k == "meta":
                def _cb3bp4_15(k):
                    if (k != "pages") and (k != "cur"):
                        del d[k]
                Object.keys(d).forEach(_cb3bp4_15)
                Object.assign(d, op.v)
                var t = $("title")
                if t and (document.activeElement != t):
                    t.value = d.name or ""
                return
            if op.k == "pages":
                d.pages = op.pages
                if d.cur >= d.pages.length:
                    d.cur = d.pages.length - 1
                return
            p = d.pages[op.i]
            if not p:
                return
            if op.k == "pp":
                def _cb3bp4_16(k):
                    if k != "els":
                        del p[k]
                Object.keys(p).forEach(_cb3bp4_16)
                Object.assign(p, op.v)
            elif op.k == "el":
                var at = -1
                def _cb3bp4_17(e, j):
                    if e.id == op.e.id:
                        at = j
                p.els.forEach(_cb3bp4_17)
                if at >= 0:
                    p.els[at] = op.e
                else:
                    p.els.push(op.e)
            elif op.k == "del":
                def _cb3bp4_18(e):
                    return e.id != op.id
                p.els = p.els.filter(_cb3bp4_18)
            elif op.k == "ord":
                var by = {}
                def _cb3bp4_19(e):
                    by[e.id] = e
                p.els.forEach(_cb3bp4_19)
                var out = []
                def _cb3bp4_20(id):
                    if by[id]:
                        out.push(by[id])
                        del by[id]
                op.ids.forEach(_cb3bp4_20)
                def _cb3bp4_21(id):
                    out.push(by[id])
                Object.keys(by).forEach(_cb3bp4_21)
                p.els = out
        ops.forEach(_cb3bp4_14)
        def _cb3bp4_22(id):
            def _cb3bp4_23(e):
                return e.id == id
            return (not d.pages[d.cur]) or (not d.pages[d.cur].els.some(_cb3bp4_23))
        var gone = P.sel().filter(_cb3bp4_22)
        if gone.length:
            def _cb3bp4_24(id):
                return gone.indexOf(id) < 0
            P.select(P.sel().filter(_cb3bp4_24))
        P.redrawQuiet()
        last = snapshot(d)
    finally:
        applying = False
# ----- connection -----
def connect(id, key):
    if ws:
        try:
            ws.close()
        except Exception as e:
            pass
    url = (((((WS + "/live/") + id) + "?k=") + encodeURIComponent(key)) + "&name=") + encodeURIComponent(myName or "Guest")
    s = new WebSocket(url)
    ws = s
    opened = False
    def _cb3bp4_25(ev):
        var m
        try:
            m = JSON.parse(ev.data)
        except Exception as e:
            return
        if m.t == "init":
            opened = True
            retry = 0
            liveDesign = P.curId() if P.curId else ""
            if link:
                if (link.edit and (not link.view)) and m.view:
                    link.view = m.view
                remember(liveDesign, link)
            role = m.role
            you = m.you
            people = m.people or []
            known = {}
            def _cb3bp4_26(k):
                known[k] = 1
            Object.keys(m.IMG or {}).forEach(_cb3bp4_26)
            var d = m.doc
            d.cur = 0
            d.name = d.name or "Shared design"
            P.setDoc(d, m.IMG or {})
            last = snapshot(P.doc())
            document.body.classList.add("live")
            document.body.classList.toggle("viewonly", role != "edit")
            drawPeople()
            clearInterval(poll)
            poll = setInterval(tick, 250)
            toast("You are live! Everyone with the link sees your changes!" if (role == "edit") else "You are watching this design live!")
        elif m.t == "ops":
            applyOps(m.ops)
        elif m.t == "people":
            people = m.people
            drawPeople()
            def _cb3bp4_27(t):
                def _cb3bp4_28(p):
                    return p.tab == t
                if not people.some(_cb3bp4_28):
                    cursors[t].n.remove()
                    del cursors[t]
            Object.keys(cursors).forEach(_cb3bp4_27)
        elif m.t == "cur":
            showCursor(m)
        elif m.t == "stopped":
            left()
            toast("The owner turned editing off or removed this design. Your copy stays here!")
    s.onmessage = _cb3bp4_25
    def _cb3bp4_29():
        if ws != s:
            return
        clearInterval(poll)
        if (not opened) and (retry > 2):
            toast("Could not open that design. Is the link right?")
            return
        document.body.classList.remove("live")
        retry += 1
        def _cb3bp4_30():
            if link and (ws == s):
                connect(link.id, link.key)
        setTimeout(_cb3bp4_30, Math.min(8000, 800 * retry))
    s.onclose = _cb3bp4_29
def drawPeople():
    host = $("pplive")
    if not host:
        return
    host.innerHTML = ""
    def _cb3bp4_31(p):
        a = el("span", "pp" + (" me" if (p.tab == you) else ""), esc((p.name or "?").trim()[0] or "?").toUpperCase())
        a.style.setProperty("--c", p.color)
        a.title = (p.name + (" (you, click to change your name)" if (p.tab == you) else "")) + (", watching" if (p.role == "view") else "")
        if p.tab == you:
            def _cb3bp4_32(e):
                e.stopPropagation()
                namePanel(a)
            a.onclick = _cb3bp4_32
        host.appendChild(a)
    people.forEach(_cb3bp4_31)
def showCursor(m):
    page = $("page")
    if not page:
        return
    c = cursors[m.tab]
    if not c:
        var n = el("div", "rcur", "<svg viewBox=\"0 0 16 16\"><path d=\"M2 1l11 5-5 1.6L6 13z\"/></svg><b></b>")
        n.style.setProperty("--c", m.color)
        n.querySelector("b").textContent = m.name
        c = cursors[m.tab] = {"n": n}
    d = P.doc()
    if m.i != d.cur:
        c.n.style.display = "none"
        return
    c.n.style.display = ""
    if not page.contains(c.n):
        page.appendChild(c.n)
    c.n.style.left = m.x + "px"
    c.n.style.top = m.y + "px"
def _cb3bp4_33(e):
    if ((not ws) or (ws.readyState != 1)) or curT:
        return
    page = $("page")
    if not page:
        return
    r = page.getBoundingClientRect()
    d = P.doc()
    pg = d.pages[d.cur]
    if (not pg) or (not r.width):
        return
    def _cb3bp4_34():
        curT = 0
    curT = setTimeout(_cb3bp4_34, 60)
    ws.send(JSON.stringify({"t": "cur", "i": d.cur, "x": Math.round(((e.clientX - r.left) / r.width) * pg.w), "y": Math.round(((e.clientY - r.top) / r.height) * pg.h)}))
document.addEventListener("pointermove", _cb3bp4_33)
# ----- leaving a shared design, and your name -----
def left():
    old = ws
    link = None
    liveDesign = ""
    role = ""
    people = []
    clearInterval(poll)
    ws = None
    if old:
        try:
            old.close()
        except Exception as e:
            pass
    document.body.classList.remove("live", "viewonly")
    def _cb3bp4_35(t):
        cursors[t].n.remove()
        del cursors[t]
    Object.keys(cursors).forEach(_cb3bp4_35)
    drawPeople()
    try:
        if regex("^#\\/[dv]\\/", "").test(location.hash):
            history.replaceState(None, "", location.pathname + location.search)
    except Exception as e:
        pass
# mode "freeze" (the usual way): editing is switched off, and the view link keeps working forever. mode "delete": gone for good, every link stops.
def stopSharing(mode):
    if (not link) or (not link.edit):
        toast("Only the person with the edit link can stop sharing!")
        return Promise.resolve()
    del_ = mode == "delete"
    def _cb3bp4_36(r):
        def _cb3bp4_37(j):
            if not r.ok:
                raise new Error(j.error or "Failed")
            return j
        return r.json().then(_cb3bp4_37)
    def _cb3bp4_38():
        dsn = liveDesign or (P.curId() if P.curId else "")
        vw = link and link.view
        if del_:
            forget(dsn)
        elif vw:
            LINKS[dsn] = {"id": link.id, "edit": None, "view": vw}
            saveLinks()
        left()
        toast("Deleted from the cloud! None of the links work anymore, and your design stays here!" if del_ else "Editing is off. The view link keeps working forever, and your design stays here!")
    def _cb3bp4_39(e):
        toast(e.message or "That did not work!")
    return fetch(CLOUD + "/api/stop", {"method": "POST", "headers": {"content-type": "application/json", "x-requested-with": "pally"}, "body": JSON.stringify({"id": link.id, "key": link.edit, "mode": "delete" if del_ else "freeze"})}).then(_cb3bp4_36).then(_cb3bp4_38).catch(_cb3bp4_39)
def rename(n):
    n = (n or "").trim().slice(0, 24) or "Guest"
    myName = n
    try:
        localStorage.setItem("pally_name", n)
    except Exception as e:
        pass
    if ws and (ws.readyState == 1):
        ws.send(JSON.stringify({"t": "name", "name": n}))
    toast(("Your name is now " + n) + "!")
def namePanel(anchor):
    var X = window.PallyPro
    if not X:
        return
    def _cb3bp4_40(p):
        def _cb3bp4_41():
            rename(i.value)
            q = document.querySelector(".pro-pop")
            if q:
                q.classList.add("out")
        i = p.querySelector("#mynm")
        go = _cb3bp4_41
        p.querySelector("#mynb").onclick = go
        def _cb3bp4_42(e):
            if e.key == "Enter":
                go()
        i.onkeydown = _cb3bp4_42
        def _cb3bp4_43():
            i.focus()
            i.select()
        setTimeout(_cb3bp4_43, 60)
    X.open(anchor, ("<h5>Your name</h5><p class=\"pro-none\" style=\"margin-top:0\">This is what people see next to your pointer when you work together!</p><label>Name<input type=\"text\" id=\"mynm\" maxlength=\"24\" value=\"" + esc(myName or "")) + "\" placeholder=\"Guest\"></label><button class=\"pro-go\" id=\"mynb\">Save name</button>", _cb3bp4_40)
# ----- sharing -----
def askName():
    def _cb3bp4_44(ok):
        if myName:
            return ok()
        n = prompt("What should your collaborators call you?", "")
        myName = (n or "Guest").trim().slice(0, 24) or "Guest"
        try:
            localStorage.setItem("pally_name", myName)
        except Exception as e:
            pass
        ok()
    return new Promise(_cb3bp4_44)
def base():
    return (location.origin + "/app.html") if ON_CLOUD else "https://pally.radii-office.com/app.html"
def share(anchor):
    var X = window.PallyPro
    def show(l):
        edit = (((base() + "#/d/") + l.id) + ".") + l.edit
        view = (((base() + "#/v/") + l.id) + ".") + l.view
        def _cb3bp4_45(p):
            def _cb3bp4_46():
                rename(p.querySelector("#mynm").value)
            p.querySelector("#mynb").onclick = _cb3bp4_46
            def _cb3bp4_47(e):
                if e.key == "Enter":
                    rename(e.target.value)
            p.querySelector("#mynm").onkeydown = _cb3bp4_47
            def _cb3bp4_48():
                var b = p.querySelector("#stpb")
                if b.dataset.sure:
                    stopSharing("freeze")
                    var q = document.querySelector(".pro-pop")
                    if q:
                        q.classList.add("out")
                else:
                    b.dataset.sure = "1"
                    b.textContent = "Really stop editing? Click again"
                    def _cb3bp4_49():
                        if b:
                            del b.dataset.sure
                            b.textContent = "Stop editing"
                    setTimeout(_cb3bp4_49, 4000)
            p.querySelector("#stpb").onclick = _cb3bp4_48
            def _cb3bp4_50():
                var b = p.querySelector("#delb")
                if b.dataset.sure:
                    stopSharing("delete")
                    var q = document.querySelector(".pro-pop")
                    if q:
                        q.classList.add("out")
                else:
                    b.dataset.sure = "1"
                    b.textContent = "Really delete? Every link stops. Click again"
                    def _cb3bp4_51():
                        if b:
                            del b.dataset.sure
                            b.textContent = "Delete from the cloud"
                    setTimeout(_cb3bp4_51, 5000)
            p.querySelector("#delb").onclick = _cb3bp4_50
            def _cb3bp4_52(b):
                def _cb3bp4_53():
                    v = p.querySelector("#" + b.dataset.c).value
                    def _cb3bp4_54():
                        toast("Link copied!")
                    def _cb3bp4_55():
                        p.querySelector("#" + b.dataset.c).select()
                        toast("Press Ctrl C to copy!")
                    (navigator.clipboard.writeText(v) if navigator.clipboard else Promise.reject()).then(_cb3bp4_54, _cb3bp4_55)
                b.onclick = _cb3bp4_53
            p.querySelectorAll("[data-c]").forEach(_cb3bp4_52)
            def _cb3bp4_56(i):
                def _cb3bp4_57():
                    i.select()
                i.onfocus = _cb3bp4_57
            p.querySelectorAll("input[type=text]").forEach(_cb3bp4_56)
        X.open(anchor, ((((("<h5>Share live</h5><p class=\"pro-none\" style=\"margin-top:0\">Anyone with a link can open this design. Keep the edit link for people you trust. The view link never expires!</p><label>Can edit<input type=\"text\" readonly value=\"" + edit) + "\" id=\"ce\"></label><button class=\"pro-go\" data-c=\"ce\">Copy edit link</button><label>Can watch<input type=\"text\" readonly value=\"") + view) + "\" id=\"cv\"></label><div class=\"pro-row\"><button data-c=\"cv\">Copy view link</button></div><label>Your name<input type=\"text\" id=\"mynm\" maxlength=\"24\" value=\"") + esc(myName or "")) + "\" placeholder=\"Guest\"></label><div class=\"pro-row\"><button id=\"mynb\">Change name</button><button class=\"pro-danger\" id=\"stpb\" title=\"Turns editing off. The view link keeps working forever.\">Stop editing</button></div><div class=\"pro-row\"><button class=\"pro-danger\" id=\"delb\" title=\"Removes the design from the cloud. Every link stops working.\">Delete from the cloud</button></div>", _cb3bp4_45)
    mine = P.curId() if P.curId else ""
    if (link and liveDesign) and (liveDesign != mine):
        left()
    # a room of ANOTHER design must never be shown (or fed) for this one
    if link and link.edit:
        show(link)
        return
    if link and (role != "edit"):
        toast("You can watch this design but not share it!")
        return
    kept = LINKS[mine]
    # this design was shared before: its own links come back
    if kept and kept.edit:
        def _cb3bp4_58():
            link = {"id": kept.id, "key": kept.edit, "edit": kept.edit, "view": kept.view}
            if ON_CLOUD:
                history.replaceState(None, "", (("#/d/" + kept.id) + ".") + kept.edit)
                connect(kept.id, kept.edit)
                show(link)
            else:
                location.href = (((base() + "#/d/") + kept.id) + ".") + kept.edit
        askName().then(_cb3bp4_58)
        return
    def _cb3bp4_59():
        d = P.doc()
        toast("Making a live copy...")
        body = JSON.stringify({"doc": d, "IMG": P.IMG()})
        def _cb3bp4_60(r):
            def _cb3bp4_61(j):
                if not r.ok:
                    raise new Error(j.error or "Failed")
                return j
            return r.json().then(_cb3bp4_61)
        def _cb3bp4_62(j):
            link = {"id": j.id, "key": j.edit, "edit": j.edit, "view": j.view}
            remember(mine, link)
            if ON_CLOUD:
                history.replaceState(None, "", (("#/d/" + j.id) + ".") + j.edit)
                connect(j.id, j.edit)
                show(link)
            else:
                location.href = (((base() + "#/d/") + j.id) + ".") + j.edit
        def _cb3bp4_63(e):
            toast(e.message or "That did not work!")
        fetch(CLOUD + "/api/new", {"method": "POST", "headers": {"content-type": "application/json", "x-requested-with": "pally"}, "body": body}).then(_cb3bp4_60).then(_cb3bp4_62).catch(_cb3bp4_63)
    askName().then(_cb3bp4_59)
# ----- sharing several designs at once: one live copy for each, then every link in one list -----
manyStyled = False
def manyStyle():
    if manyStyled:
        return
    manyStyled = True
    s = document.createElement("style")
    s.textContent = ".pmsh{position:fixed;inset:0;z-index:9999;display:grid;place-items:center;background:rgba(5,10,18,.55);-webkit-backdrop-filter:blur(8px);backdrop-filter:blur(8px);animation:pmshin .18s ease}@keyframes pmshin{from{opacity:0}}.pmsh-c{width:min(640px,calc(100vw - 24px));max-height:calc(100vh - 40px);overflow:auto;border-radius:18px;padding:18px 20px;background:rgba(24,26,36,.92);color:#eef2f7;border:1px solid rgba(255,255,255,.14);box-shadow:0 30px 80px rgba(0,0,0,.5);font:14px/1.45 system-ui,sans-serif}.pmsh-c h3{margin:0 0 4px;font-size:18px}.pmsh-c p{margin:0 0 12px;color:#aeb8c6}.pmsh-r{display:grid;grid-template-columns:1fr auto auto;gap:8px;align-items:center;padding:8px 0;border-top:1px solid rgba(255,255,255,.08)}.pmsh-r b{overflow:hidden;text-overflow:ellipsis;white-space:nowrap}.pmsh-r.bad b{color:#ff8a8a}.pmsh-c button{font:inherit;font-weight:600;padding:6px 12px;border-radius:10px;border:1px solid rgba(255,255,255,.16);background:rgba(255,255,255,.07);color:inherit;cursor:pointer}.pmsh-c button:hover{border-color:#ff9b3d}.pmsh-c button.go{background:#ff9b3d;color:#2b1400;border-color:transparent}.pmsh-bar{display:flex;gap:8px;flex-wrap:wrap;margin:12px 0 4px}.pmsh-pg{height:8px;border-radius:99px;background:rgba(255,255,255,.1);overflow:hidden;margin:8px 0}.pmsh-pg i{display:block;height:100%;width:0;background:linear-gradient(90deg,#22d3ee,#ff9b3d);transition:width .2s}"
    document.head.appendChild(s)
# items: [{ id, name, doc, IMG }]. done(results) gets [{ id, name, link: { id, edit, view } | null, error }]
def shareMany(items, done):
    manyStyle()
    veil = el("div", "pmsh")
    card = el("div", "pmsh-c")
    results = []
    i = 0
    veil.appendChild(card)
    document.body.appendChild(veil)
    def _cb3bp4_64():
        veil.remove()
    close = _cb3bp4_64
    def _cb3bp4_65(e):
        if (e.target == veil) and (i >= items.length):
            close()
    veil.addEventListener("pointerdown", _cb3bp4_65)
    card.innerHTML = ((("<h3>Sharing " + items.length) + " design") + ("" if (items.length == 1) else "s")) + "...</h3><p>Making a live copy of each one.</p><div class=\"pmsh-pg\"><i></i></div><div id=\"pmsh-now\">Starting...</div>"
    def url(l, k):
        return (((((base() + "#/") + ("d" if (k == "edit") else "v")) + "/") + l.id) + ".") + l[k]
    def finish():
        if done:
            try:
                done(results)
            except Exception as e:
                pass
        def _cb3bp4_66(r):
            return r.link
        ok = results.filter(_cb3bp4_66)
        card.innerHTML = ((("<h3>" + ok.length) + " of ") + results.length) + " shared!</h3><p>Everyone with a view link can watch (view links never expire). Keep the edit links for people you trust.</p>"
        def _cb3bp4_67(r):
            row = el("div", "pmsh-r" + ("" if r.link else " bad"))
            row.appendChild(el("b", "", esc(r.name)))
            if r.link:
                var v = el("button", "", "Copy view link")
                var e = el("button", "", "Copy edit link")
                def _cb3bp4_68():
                    copy(url(r.link, "view"), "View link copied!")
                v.onclick = _cb3bp4_68
                def _cb3bp4_69():
                    copy(url(r.link, "edit"), "Edit link copied!")
                e.onclick = _cb3bp4_69
                row.appendChild(v)
                row.appendChild(e)
            else:
                var m = el("span", "", esc(r.error or "Could not share"))
                m.style.gridColumn = "2 / 4"
                row.appendChild(m)
            card.appendChild(row)
        results.forEach(_cb3bp4_67)
        bar = el("div", "pmsh-bar")
        allV = el("button", "go", "Copy all view links")
        allE = el("button", "", "Copy all edit links")
        cl = el("button", "", "Close")
        def _cb3bp4_70():
            def _cb3bp4_71(r):
                return (r.name + ": ") + url(r.link, "view")
            copy(ok.map(_cb3bp4_71).join("\n"), ok.length + " view links copied!")
        allV.onclick = _cb3bp4_70
        def _cb3bp4_72():
            def _cb3bp4_73(r):
                return (r.name + ": ") + url(r.link, "edit")
            copy(ok.map(_cb3bp4_73).join("\n"), ok.length + " edit links copied!")
        allE.onclick = _cb3bp4_72
        cl.onclick = close
        bar.appendChild(allV)
        bar.appendChild(allE)
        bar.appendChild(cl)
        card.appendChild(bar)
    def copy(t, msg):
        def _cb3bp4_74():
            toast(msg)
        def _cb3bp4_75():
            prompt("Copy this:", t)
        (navigator.clipboard.writeText(t) if navigator.clipboard else Promise.reject()).then(_cb3bp4_74, _cb3bp4_75)
    def next():
        if i >= items.length:
            finish()
            return
        js(r"""var it = items[i++], pg = card.querySelector('.pmsh-pg i'), now = card.querySelector('#pmsh-now');""")
        declare it, pg, now
        if pg:
            pg.style.width = Math.round(((i - 1) / items.length) * 100) + "%"
        if now:
            now.textContent = ((((("Sharing " + (it.name or "a design")) + " (") + i) + " of ") + items.length) + ")"
        def _cb3bp4_76(r):
            def _cb3bp4_77(j):
                if not r.ok:
                    raise new Error(j.error or "Failed")
                return j
            return r.json().then(_cb3bp4_77)
        def _cb3bp4_78(j):
            remember(it.id, {"id": j.id, "edit": j.edit, "view": j.view})
            results.push({"id": it.id, "name": it.name or "Untitled design", "link": {"id": j.id, "edit": j.edit, "view": j.view}})
            next()
        def _cb3bp4_79(e):
            results.push({"id": it.id, "name": it.name or "Untitled design", "link": None, "error": e.message})
            next()
        fetch(CLOUD + "/api/new", {"method": "POST", "headers": {"content-type": "application/json", "x-requested-with": "pally"}, "body": JSON.stringify({"doc": it.doc, "IMG": it.IMG or {}})}).then(_cb3bp4_76).then(_cb3bp4_78).catch(_cb3bp4_79)
    next()
# ----- boot: open a link -----
def fromHash():
    m = regex("^#\\/([dv])\\/([a-f0-9]{16})\\.([a-f0-9]{32})$", "").exec(location.hash)
    if not m:
        return
    link = {"id": m[2], "key": m[3], "edit": m[3] if (m[1] == "d") else None, "view": m[3] if (m[1] == "v") else None}
    def _cb3bp4_80():
        connect(m[2], m[3])
    askName().then(_cb3bp4_80)
X = window.PallyPro
if X:
    var top = $("top")
    var dl = $("download")
    var b = el("button", "btn pri", "<span data-i=\"share\"><svg viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2\" stroke-linecap=\"round\"><circle cx=\"9\" cy=\"8\" r=\"3\"/><path d=\"M3.500 19c.5-3.200 2.800-5 5.500-5s5 1.800 5.500 5M17 8v6M14 11h6\"/></svg></span>Share")
    b.id = "sharebtn"
    b.type = "button"
    b.title = "Work on this design together, live"
    def _cb3bp4_81(e):
        e.stopPropagation()
        share(b)
    b.addEventListener("click", _cb3bp4_81)
    var pl = el("div", "pplive")
    pl.id = "pplive"
    if top and dl:
        top.insertBefore(pl, dl)
        top.insertBefore(b, dl)
window.addEventListener("hashchange", fromHash)
# another design was opened (from Home, New, a file...): the live room stays with ITS design, and the newly opened design brings its own links back (and its own live room)
def _cb3bp4_82(ev):
    id = ev.detail and ev.detail.id
    if not id:
        return
    if (ws and liveDesign) and (id != liveDesign):
        left()
    kept = LINKS[id]
    if ((kept and (not ws)) and (not link)) and (kept.edit or kept.view):
        var key = kept.edit or kept.view
        link = {"id": kept.id, "key": key, "edit": kept.edit or None, "view": kept.view or None}
        def _cb3bp4_83():
            if link and (link.id == kept.id):
                connect(kept.id, key)
        askName().then(_cb3bp4_83)
window.addEventListener("pally-design", _cb3bp4_82)
setTimeout(fromHash, 60)
def _cb3bp4_84():
    return not (not (link and link.edit))
window.PallyLive = {"share": share, "shareMany": shareMany, "stop": stopSharing, "rename": rename, "namePanel": namePanel, "isShared": _cb3bp4_84}
