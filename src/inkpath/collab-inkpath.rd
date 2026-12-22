# radix: js
# =====================================================================
# Radii Collab adapter for Inkpath! Every SHAPE is its own synced unit
# (tagged with a tiny "rid"), plus one unit for the stacking order, so
# two people drawing or moving different shapes never collide! Remote
# mouse pointers glide over the canvas with name tags, and comments ride
# on the shapes themselves (so they save in .kv files too)!
# =====================================================================
def _cbol25_1():
    js("'use strict'")
    if (not window.RadiiCollab) or ((typeof(objects)) == "undefined"):
        return
    RC = window.RadiiCollab
    root = document.documentElement.style
    root.setProperty("--rc-a", "#ff92d8")
    root.setProperty("--rc-b", "#FF60C5")
    root.setProperty("--rc-rim", "#ffb8e4")
    root.setProperty("--rc-glow", "rgba(255, 96, 197, 0.45)")
    svgEl = document.getElementById("viewport")
    # Zoom + pan live on the drawing layer, so map pointers through ITS transform!
    layerEl = document.getElementById("drawing-layer")
    def clone(o):
        return JSON.parse(JSON.stringify(o))
    # Every shape gets a stable id (duplicates made by copy/paste get a fresh one)!
    def ensureIds():
        seen = {}
        def _cbol25_2(o):
            if (not o.rid) or seen[o.rid]:
                o.rid = "k" + RC.uid(8)
            seen[o.rid] = True
        objects.forEach(_cbol25_2)
    def byRid(rid):
        def _cbol25_3(o):
            return o.rid == rid
        return objects.find(_cbol25_3)
    def snapshot():
        ensureIds()
        def _cbol25_4(o):
            return o.rid
        out = {"order": objects.map(_cbol25_4)}
        def _cbol25_5(o):
            out["o:" + o.rid] = o
        objects.forEach(_cbol25_5)
        return out
    def insertMissing(out, list, exists):
        added = False
        def _cbol25_6(id, i):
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
        (list or []).forEach(_cbol25_6)
        return added
    def apply(changed, full, lost):
        global selectedIndices
        lost = lost or {}
        again = []
        def _cbol25_7(i):
            return objects[i] and objects[i].rid
        selRids = selectedIndices.map(_cbol25_7).filter(Boolean)
        # Shapes you're dragging or scaling right now keep YOUR version!
        busy = selRids if ((isMovingShape or isScalingShape) or nodePress) else []
        def _cbol25_8(rid):
            return RC.unit("o:" + rid) != None
        exists = _cbol25_8
        order = (RC.unit("order") or []).filter(exists)
        a = insertMissing(order, lost.order, exists)
        def _cbol25_9(o):
            return o.rid
        b = False if full else insertMissing(order, objects.map(_cbol25_9), exists)
        if a or b:
            again.push("order")
        def _cbol25_10(rid):
            cur = byRid(rid)
            k = "o:" + rid
            if (busy.indexOf(rid) != (-1)) and cur:
                if k in changed:
                    again.push(k)
                return cur
            if cur and ((k in changed) or full):
                const v = RC.unit(k)
                def _cbol25_11(f):
                    if not (f in v):
                        del cur[f]
                Object.keys(cur).forEach(_cbol25_11)
                Object.assign(cur, clone(v))
                return cur
            return cur or clone(RC.unit(k))
        next = order.map(_cbol25_10)
        objects.length = 0
        def _cbol25_12(o):
            objects.push(o)
        next.forEach(_cbol25_12)
        def _cbol25_13(rid):
            def _cbol25_14(o):
                return o.rid == rid
            return objects.findIndex(_cbol25_14)
        def _cbol25_15(i):
            return i >= 0
        selectedIndices = selRids.map(_cbol25_13).filter(_cbol25_15)
        render()
        drawSoon()
        return again
    # ---------- Sessions + backups ----------
    BACKUP = "inkpath_collab_backup"
    def backup():
        try:
            localStorage.setItem(BACKUP, JSON.stringify(objects))
            return True
        except Exception as e:
            return False
    def hasBackup():
        try:
            return not (not localStorage.getItem(BACKUP))
        except Exception as e:
            return False
    def restore():
        global selectedIndices
        list = JSON.parse(localStorage.getItem(BACKUP) or "null")
        if not Array.isArray(list):
            return
        objects.length = 0
        def _cbol25_16(o):
            objects.push(o)
        list.forEach(_cbol25_16)
        selectedIndices = []
        render()
        try:
            localStorage.removeItem(BACKUP)
        except Exception as e:
            pass
    def begin(mode):
        global selectedIndices
        if mode == "guest":
            objects.length = 0
            selectedIndices = []
            render()
        drawSoon()
    # ---------- Presence: live mouse pointers with name tags ----------
    pointer = None
    def toCanvas(e):
        m = layerEl.getScreenCTM()
        if not m:
            return None
        p = svgEl.createSVGPoint()
        p.x = e.clientX
        p.y = e.clientY
        q = p.matrixTransform(m.inverse())
        return {"x": Math.round(q.x), "y": Math.round(q.y)}
    def _cbol25_17(e):
        pointer = toCanvas(e)
        RC.cursorMoved()
    svgEl.addEventListener("mousemove", _cbol25_17)
    def _cbol25_18():
        pointer = None
        RC.cursorMoved()
    svgEl.addEventListener("mouseleave", _cbol25_18)
    def cursor():
        def _cbol25_19(i):
            return objects[i] and objects[i].rid
        return {"p": pointer, "sel": selectedIndices.map(_cbol25_19).filter(Boolean), "tool": currentTool}
    def where(cur):
        if not cur:
            return ""
        n = (cur.sel or []).length
        return (((cur.tool.charAt(0).toUpperCase() + cur.tool.slice(1)) + " tool") if cur.tool else "Drawing") + (((" · " + n) + " selected") if n else "")
    layer = None
    peersNow = []
    drawQ = False
    def drawSoon():
        if drawQ:
            return
        drawQ = True
        def _cbol25_20():
            drawQ = False
            drawCursors(peersNow)
        requestAnimationFrame(_cbol25_20)
    def drawCursors(peers):
        peersNow = peers
        if not layer:
            layer = document.createElement("div")
            layer.className = "rc-cursors"
            layer.style.position = "fixed"
            document.body.appendChild(layer)
        m = layerEl.getScreenCTM()
        box = svgEl.getBoundingClientRect()
        if not m:
            RC.keyed(layer, [])
            return
        items = []
        def _cbol25_21(pr):
            c = pr.cur
            if (not c) or (not c.p):
                return
            pt = svgEl.createSVGPoint()
            pt.x = c.p.x
            pt.y = c.p.y
            s = pt.matrixTransform(m)
            if (((s.x < box.left) or (s.x > box.right)) or (s.y < box.top)) or (s.y > box.bottom):
                return
            items.push({"key": pr.id, "cls": "rc-pointer", "style": (((("left:" + s.x) + "px;top:") + s.y) + "px;color:") + pr.color, "html": ((("<svg width=\"18\" height=\"18\" viewBox=\"0 0 18 18\"><path d=\"M2 1.5l13 6.2-5.6 1.6-2.4 5.6z\" fill=\"currentColor\" stroke=\"#fff\" stroke-width=\"1.4\" stroke-linejoin=\"round\"/></svg><span class=\"rc-flag\" style=\"background:" + pr.color) + "\">") + RC.esc(pr.name)) + "</span>"})
        peers.forEach(_cbol25_21)
        # Keyed: pointers glide; name tags pop only when someone arrives!
        RC.keyed(layer, items)
    def follow(cur):
        global selectedIndices
        if ((not cur) or (not cur.sel)) or (not cur.sel.length):
            return
        def _cbol25_22(rid):
            def _cbol25_23(o):
                return o.rid == rid
            return objects.findIndex(_cbol25_23)
        def _cbol25_24(i):
            return i >= 0
        selectedIndices = cur.sel.map(_cbol25_22).filter(_cbol25_24)
        render()
    # ---------- Comments ride on the shapes ----------
    def label(o):
        if o.type == "text":
            return ("“" + String(o.text or "").slice(0, 24)) + "”"
        return o.name or (o.type.charAt(0).toUpperCase() + o.type.slice(1))
    def _cbol25_25():
        out = []
        def _cbol25_26(o):
            def _cbol25_27(c):
                out.push({"id": (o.rid + "|") + c.id, "where": label(o), "items": c.items})
            (o.comments or []).forEach(_cbol25_27)
        objects.forEach(_cbol25_26)
        return out
    def _cbol25_28(text, me):
        o = objects[selectedIndices[0]]
        if not o:
            RC.toast("Select a shape first, then write your comment!")
            return False
        ensureIds()
        o.comments = o.comments or []
        o.comments.push({"id": "c" + RC.uid(8), "items": [{"by": me.id, "name": me.name, "text": text, "at": Date.now()}]})
        render()
        return True
    def _cbol25_29(id, text, me):
        p = id.split("|")
        o = byRid(p[0])
        def _cbol25_30(x):
            return x.id == p[1]
        c = o and (o.comments or []).find(_cbol25_30)
        if c:
            c.items.push({"by": me.id, "name": me.name, "text": text, "at": Date.now()})
            render()
    def _cbol25_31(id):
        p = id.split("|")
        o = byRid(p[0])
        if o:
            def _cbol25_32(x):
                return x.id != p[1]
            o.comments = (o.comments or []).filter(_cbol25_32)
            if not o.comments.length:
                del o.comments
            render()
    def _cbol25_33(id):
        global selectedIndices
        def _cbol25_34(o):
            return o.rid == id.split("|")[0]
        i = objects.findIndex(_cbol25_34)
        if i >= 0:
            selectedIndices = [i]
            render()
    comments = {"hint": "Comment on the selected shape", "list": _cbol25_25, "add": _cbol25_28, "reply": _cbol25_29, "resolve": _cbol25_31, "jump": _cbol25_33}
    # The drawing autosaves in this browser (under its ?file= ID), so files persist and can be opened by link!
    DOC_KEY = "inkpath_doc_v1"
    saveT = 0
    def autosave():
        clearTimeout(saveT)
        def _cbol25_35():
            try:
                localStorage.setItem(DOC_KEY, JSON.stringify(objects))
            except Exception as e:
                pass
        saveT = setTimeout(_cbol25_35, 600)
    try:
        const saved = JSON.parse(localStorage.getItem(DOC_KEY) or "null")
        if (Array.isArray(saved) and saved.length) and (not objects.length):
            def _cbol25_36(o):
                objects.push(o)
            saved.forEach(_cbol25_36)
            render()
    except Exception as e:
        pass
    def _cbol25_37(k):
        return k == "order"
    RC.init({"app": "inkpath", "appName": "Inkpath", "docName": "drawing", "adapter": {"snapshot": snapshot, "apply": apply, "mergeable": _cbol25_37, "begin": begin, "backup": backup, "hasBackup": hasBackup, "restore": restore, "cursor": cursor, "where": where, "drawCursors": drawCursors, "follow": follow, "comments": comments}})
    # Every change ends in render(): that's our "something changed" signal!
    origRender = window.render
    def _cbol25_38():
        r = origRender.apply(this, arguments)
        RC.changed()
        RC.cursorMoved()
        autosave()
        return r
    window.render = _cbol25_38
    window.addEventListener("resize", drawSoon)
    def _cbol25_39():
        setTimeout(drawSoon, 30)
    svgEl.addEventListener("wheel", _cbol25_39)
    stack = document.querySelector(".aero-sidebar .pad-selection-stack")
    if stack:
        stack.appendChild(RC.shareButton({"cls": "rc-pad action-btn", "label": "Share & Chat"}))
_cbol25_1()
