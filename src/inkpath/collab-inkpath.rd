# radix: js
# =====================================================================
# Radii Collab adapter for Inkpath! Every SHAPE is its own synced unit
# (tagged with a tiny "rid"), plus one unit for the stacking order, so
# two people drawing or moving different shapes never collide! Remote
# mouse pointers glide over the canvas with name tags, and comments ride
# on the shapes themselves (so they save in .kv files too)!
# =====================================================================
def fn_ol25():
    use strict
    if not window.RadiiCollab or typeof(objects) == "undefined":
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
        def each_o(o):
            if not o.rid or seen[o.rid]:
                o.rid = "k" + RC.uid(8)
            seen[o.rid] = True
        objects.forEach(each_o)
    def byRid(rid):
        def find_o(o):
            return o.rid == rid
        return objects.find(find_o)
    def snapshot():
        ensureIds()
        def map_o(o):
            return o.rid
        out = {"order": objects.map(map_o)}
        def each_o_2(o):
            out["o:" + o.rid] = o
        objects.forEach(each_o_2)
        return out
    def insertMissing(out, list, exists):
        added = False
        def each_id(id, i):
            if out.indexOf(id) != -1 or not exists(id):
                return
            at = 0
            cfor let k = i - 1; k >= 0; k -= 1:
                p = out.indexOf(list[k])
                if p != -1:
                    at = p + 1
                    break
            out.splice(at, 0, id)
            added = True
        (list or []).forEach(each_id)
        return added
    def apply(changed, full, lost):
        global selectedIndices
        lost = lost or {}
        again = []
        def map_i(i):
            return objects[i] and objects[i].rid
        selRids = selectedIndices.map(map_i).filter(Boolean)
        # Shapes you're dragging or scaling right now keep YOUR version!
        busy = selRids if isMovingShape or isScalingShape or nodePress else []
        def exists(rid):
            return RC.unit("o:" + rid) != None
        order = (RC.unit("order") or []).filter(exists)
        a = insertMissing(order, lost.order, exists)
        def map_o_2(o):
            return o.rid
        b = False if full else insertMissing(order, objects.map(map_o_2), exists)
        if a or b:
            again.push("order")
        def map_rid(rid):
            cur = byRid(rid)
            k = "o:" + rid
            if busy.indexOf(rid) != -1 and cur:
                if k in changed:
                    again.push(k)
                return cur
            if cur and (k in changed or full):
                v = RC.unit(k)
                def each_f(f):
                    if not f in v:
                        del cur[f]
                Object.keys(cur).forEach(each_f)
                Object.assign(cur, clone(v))
                return cur
            return cur or clone(RC.unit(k))
        next = order.map(map_rid)
        objects.length = 0
        def each_o_3(o):
            objects.push(o)
        next.forEach(each_o_3)
        def map_rid_2(rid):
            def find_index_o(o):
                return o.rid == rid
            return objects.findIndex(find_index_o)
        def keep_i(i):
            return i >= 0
        selectedIndices = selRids.map(map_rid_2).filter(keep_i)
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
            return not not localStorage.getItem(BACKUP)
        except Exception as e:
            return False
    def restore():
        global selectedIndices
        list = JSON.parse(localStorage.getItem(BACKUP) or "null")
        if not Array.isArray(list):
            return
        objects.length = 0
        def each_o_4(o):
            objects.push(o)
        list.forEach(each_o_4)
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
    def on_mousemove(e):
        pointer = toCanvas(e)
        RC.cursorMoved()
    svgEl.addEventListener("mousemove", on_mousemove)
    def on_mouseleave():
        pointer = None
        RC.cursorMoved()
    svgEl.addEventListener("mouseleave", on_mouseleave)
    def cursor():
        def map_i_2(i):
            return objects[i] and objects[i].rid
        return {"p": pointer, "sel": selectedIndices.map(map_i_2).filter(Boolean), "tool": currentTool}
    def where(cur):
        if not cur:
            return ""
        n = (cur.sel or []).length
        return (cur.tool.charAt(0).toUpperCase() + cur.tool.slice(1) + " tool" if cur.tool else "Drawing") + (" · " + n + " selected" if n else "")
    layer = None
    peersNow = []
    drawQ = False
    def drawSoon():
        if drawQ:
            return
        drawQ = True
        def frame():
            drawQ = False
            drawCursors(peersNow)
        requestAnimationFrame(frame)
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
        def each_pr(pr):
            c = pr.cur
            if not c or not c.p:
                return
            pt = svgEl.createSVGPoint()
            pt.x = c.p.x
            pt.y = c.p.y
            s = pt.matrixTransform(m)
            if s.x < box.left or s.x > box.right or s.y < box.top or s.y > box.bottom:
                return
            items.push({"key": pr.id, "cls": "rc-pointer", "style": "left:" + s.x + "px;top:" + s.y + "px;color:" + pr.color, "html": "<svg width=\"18\" height=\"18\" viewBox=\"0 0 18 18\"><path d=\"M2 1.5l13 6.2-5.6 1.6-2.4 5.6z\" fill=\"currentColor\" stroke=\"#fff\" stroke-width=\"1.4\" stroke-linejoin=\"round\"/></svg><span class=\"rc-flag\" style=\"background:" + pr.color + "\">" + RC.esc(pr.name) + "</span>"})
        peers.forEach(each_pr)
        # Keyed: pointers glide; name tags pop only when someone arrives!
        RC.keyed(layer, items)
    def follow(cur):
        global selectedIndices
        if not cur or not cur.sel or not cur.sel.length:
            return
        def map_rid_3(rid):
            def find_index_o_2(o):
                return o.rid == rid
            return objects.findIndex(find_index_o_2)
        def keep_i_2(i):
            return i >= 0
        selectedIndices = cur.sel.map(map_rid_3).filter(keep_i_2)
        render()
    # ---------- Comments ride on the shapes ----------
    def label(o):
        if o.type == "text":
            return "“" + String(o.text or "").slice(0, 24) + "”"
        return o.name or o.type.charAt(0).toUpperCase() + o.type.slice(1)
    def list_2():
        out = []
        def each_o_5(o):
            def each_c(c):
                out.push({"id": o.rid + "|" + c.id, "where": label(o), "items": c.items})
            (o.comments or []).forEach(each_c)
        objects.forEach(each_o_5)
        return out
    def add_2(text, me):
        o = objects[selectedIndices[0]]
        if not o:
            RC.toast("Select a shape first, then write your comment!")
            return False
        ensureIds()
        o.comments = o.comments or []
        o.comments.push({"id": "c" + RC.uid(8), "items": [{"by": me.id, "name": me.name, "text": text, "at": Date.now()}]})
        render()
        return True
    def reply_2(id, text, me):
        p = id.split("|")
        o = byRid(p[0])
        def find_x(x):
            return x.id == p[1]
        c = o and (o.comments or []).find(find_x)
        if c:
            c.items.push({"by": me.id, "name": me.name, "text": text, "at": Date.now()})
            render()
    def resolve_2(id):
        p = id.split("|")
        o = byRid(p[0])
        if o:
            def keep_x(x):
                return x.id != p[1]
            o.comments = (o.comments or []).filter(keep_x)
            if not o.comments.length:
                del o.comments
            render()
    def jump_2(id):
        global selectedIndices
        def find_index_o_3(o):
            return o.rid == id.split("|")[0]
        i = objects.findIndex(find_index_o_3)
        if i >= 0:
            selectedIndices = [i]
            render()
    comments = {"hint": "Comment on the selected shape", "list": list_2, "add": add_2, "reply": reply_2, "resolve": resolve_2, "jump": jump_2}
    # The drawing autosaves in this browser (under its ?file= ID), so files persist and can be opened by link!
    DOC_KEY = "inkpath_doc_v1"
    saveT = 0
    def autosave():
        clearTimeout(saveT)
        def later():
            try:
                localStorage.setItem(DOC_KEY, JSON.stringify(objects))
            except Exception as e:
                pass
        saveT = setTimeout(later, 600)
    try:
        saved = JSON.parse(localStorage.getItem(DOC_KEY) or "null")
        if Array.isArray(saved) and saved.length and not objects.length:
            def each_o_6(o):
                objects.push(o)
            saved.forEach(each_o_6)
            render()
    except Exception as e:
        pass
    def mergeable_2(k):
        return k == "order"
    RC.init({"app": "inkpath", "appName": "Inkpath", "docName": "drawing", "adapter": {"snapshot": snapshot, "apply": apply, "mergeable": mergeable_2, "begin": begin, "backup": backup, "hasBackup": hasBackup, "restore": restore, "cursor": cursor, "where": where, "drawCursors": drawCursors, "follow": follow, "comments": comments}})
    # Every change ends in render(): that's our "something changed" signal!
    origRender = window.render
    @function
    def render_2():
        r = origRender.apply(this, arguments)
        RC.changed()
        RC.cursorMoved()
        autosave()
        return r
    window.render = render_2
    window.addEventListener("resize", drawSoon)
    def on_wheel():
        setTimeout(drawSoon, 30)
    svgEl.addEventListener("wheel", on_wheel)
    stack = document.querySelector(".aero-sidebar .pad-selection-stack")
    if stack:
        stack.appendChild(RC.shareButton({"cls": "rc-pad action-btn", "label": "Share & Chat"}))
fn_ol25()
