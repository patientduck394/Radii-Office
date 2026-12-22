# radix: js
# =====================================================================
# Radii Collab adapter for Imbuer! Every CELL is its own synced unit
# (value + style + note + sparkline), plus one unit per sheet's settings
# and one for the sheet order, so two people editing different cells
# never collide! Remote selections show as colored boxes with name flags,
# and comments are Imbuer's own cell notes (so they save with the book)!
# =====================================================================
def fn_zsfn():
    use strict
    if not window.RadiiCollab or typeof(book) == "undefined":
        return
    RC = window.RadiiCollab
    root = document.documentElement.style
    root.setProperty("--rc-a", "#98f838")
    root.setProperty("--rc-b", "#54c702")
    root.setProperty("--rc-rim", "#b2fc7d")
    root.setProperty("--rc-glow", "rgba(104, 199, 2, 0.35)")
    CELL_MAPS = {"d": "data", "s": "styles", "n": "notes", "k": "sparks"}
    SKIP = {"id": 1, "data": 1, "styles": 1, "notes": 1, "sparks": 1, "_sel": 1}
    # ---------- Snapshot ----------
    def meta(s):
        m = {}
        def each_k(k):
            if not SKIP[k]:
                m[k] = s[k]
        Object.keys(s).forEach(each_k)
        return m
    def snapshot():
        def map_s(s):
            return s.id
        out = {"book": {"name": book.name}, "sheets": book.sheets.map(map_s)}
        def each_s(s):
            out["s:" + s.id] = meta(s)
            cells = {}
            def each_short(short):
                map = s[CELL_MAPS[short]] or {}
                def each_id(id):
                    if map[id] == undefined or map[id] is null or map[id] == "":
                        return
                    (cells[id] := cells[id] or {})[short] = map[id]
                Object.keys(map).forEach(each_id)
            Object.keys(CELL_MAPS).forEach(each_short)
            def each_id_2(id):
                out["c:" + s.id + ":" + id] = cells[id]
            Object.keys(cells).forEach(each_id_2)
        book.sheets.forEach(each_s)
        return out
    # ---------- Apply remote changes ----------
    def sheetById(id):
        def find_s(s):
            return s.id == id
        return book.sheets.find(find_s)
    def blankSheet(id):
        s = newSheet("Sheet")
        s.id = id
        return s
    def insertMissing(out, list, exists):
        added = False
        def each_id_3(id, i):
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
        (list or []).forEach(each_id_3)
        return added
    def apply(changed, full, lost):
        lost = lost or {}
        again = []
        activeId = (book.sheets[book.active] or {}).id
        structural = full
        if full:
            # First sync: the room's workbook replaces this one entirely!
            def each_s_2(s):
                def each_k_2(k):
                    s[CELL_MAPS[k]] = {}
                Object.keys(CELL_MAPS).forEach(each_k_2)
            book.sheets.forEach(each_s_2)
        if full or "sheets" in changed or "sheets" in lost:
            def fn_id(id):
                return RC.unit("s:" + id) != None
            exists = fn_id
            order = (RC.unit("sheets") or []).filter(exists)
            a = insertMissing(order, lost.sheets, exists)
            def map_s_2(s):
                return s.id
            b = False if full else insertMissing(order, book.sheets.map(map_s_2), exists)
            if order.length:
                def map_id(id):
                    return sheetById(id) or blankSheet(id)
                book.sheets = order.map(map_id)
                structural = True
            if a or b:
                again.push("sheets")
        def each_k_3(k):
            if k.indexOf("s:") == 0:
                s = sheetById(k.slice(2))
                m = changed[k]
                if not s or not m:
                    return
                def each_f(f):
                    if not SKIP[f] and not f in m:
                        del s[f]
                Object.keys(s).forEach(each_f)
                Object.assign(s, m)
                fixSheet(s)
                structural = True
        Object.keys(changed).forEach(each_k_3)
        def each_k_4(k):
            if k.indexOf("c:") != 0:
                return
            p = k.split(":")
            s = sheetById(p[1])
            if not s:
                return
            cell = p.slice(2).join(":")
            v = changed[k] or {}
            def each_short_2(short):
                map = s[CELL_MAPS[short]] or (s[CELL_MAPS[short]] := {})
                if v[short] == undefined:
                    del map[cell]
                else:
                    map[cell] = v[short]
            Object.keys(CELL_MAPS).forEach(each_short_2)
        Object.keys(changed).forEach(each_k_4)
        if "book" in changed and changed.book and changed.book.name:
            book.name = changed.book.name
            try:
                syncBookName()
            except Exception as e:
                pass
        # Stay on the sheet you were looking at (if it still exists)!
        def find_index_s(s):
            return s.id == activeId
        idx = book.sheets.findIndex(find_index_s)
        book.active = idx if idx >= 0 else 0
        try:
            recalc()
            if structural:
                initGrid()
                renderSheetTabs()
            else:
                renderAll(True)
            drawSel({"animate": False})
            saveNow()
        except Exception as e:
            console.error(e)
        drawSoon()
        return again
    # ---------- Sessions + backups ----------
    BACKUP = "imbuer_collab_backup"
    def refreshAll():
        try:
            resetTransient()
        except Exception as e:
            pass
        recalc()
        initGrid()
        renderSheetTabs()
        try:
            syncBookName()
        except Exception as e:
            pass
        drawSel({"animate": False})
        saveNow()
    def backup():
        try:
            localStorage.setItem(BACKUP, JSON.stringify(book))
            return True
        except Exception as e:
            return False
    def hasBackup():
        try:
            return not not localStorage.getItem(BACKUP)
        except Exception as e:
            return False
    def restore():
        global book
        b = JSON.parse(localStorage.getItem(BACKUP) or "null")
        if not b or not Array.isArray(b.sheets) or not b.sheets.length:
            return
        b.sheets.forEach(fixSheet)
        b.active = Math.max(0, Math.min(b.sheets.length - 1, b.active | 0))
        book = b
        refreshAll()
        try:
            localStorage.removeItem(BACKUP)
        except Exception as e:
            pass
    def begin(mode):
        global book
        if mode == "guest":
            if isEditing():
                commitEdit(0, 0)
            book = newBook()
            book.name = "Joining…"
            refreshAll()
        drawSoon()
    # ---------- Presence: remote selections as colored boxes ----------
    def cursor():
        R = rng()
        return {"s": (book.sheets[book.active] or {}).id, "r0": R.r0, "c0": R.c0, "r1": R.r1, "c1": R.c1}
    def where(cur):
        if not cur:
            return ""
        s = sheetById(cur.s)
        if not s:
            return ""
        a = idOf(cur.r0, cur.c0)
        b = idOf(cur.r1, cur.c1)
        return s.name + "!" + (a if a == b else a + ":" + b)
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
        ov = document.getElementById("ov")
        if not ov:
            return
        layer = document.getElementById("rc-cells")
        if not layer:
            layer = document.createElement("div")
            layer.id = "rc-cells"
            layer.className = "rc-cursors"
            ov.appendChild(layer)
        act = (book.sheets[book.active] or {}).id
        items = []
        def each_p(p):
            c = p.cur
            if not c or c.s != act:
                return
            try:
                a = cellRect(c.r0, c.c0)
                b = cellRect(c.r1, c.c1)
                items.push({"key": p.id, "cls": "rc-box", "style": "left:" + a.x + "px;top:" + a.y + "px;width:" + (b.x + b.w - a.x) + "px;height:" + (b.y + b.h - a.y) + "px;border-color:" + p.color + ";background:" + p.color + "14", "html": "<span class=\"rc-flag\" style=\"background:" + p.color + "\">" + RC.esc(p.name) + "</span>"})
            except Exception as e:
                pass
        peers.forEach(each_p)
        # Keyed: boxes glide between cells; name tags pop only when someone arrives!
        RC.keyed(layer, items)
        # Colored dots on the sheet tabs show who's on which sheet!
        def each_tab(tab, i):
            s = book.sheets[i]
            dots = tab.querySelector(".rc-tabdots")
            def keep_p(p):
                return p.cur and s and p.cur.s == s.id
            here = peers.filter(keep_p)
            if not here.length:
                if dots:
                    dots.remove()
                return
            if not dots:
                dots = document.createElement("span")
                dots.className = "rc-tabdots"
                tab.appendChild(dots)
            def map_p(p):
                return "<i style=\"background:" + p.color + "\" title=\"" + RC.esc(p.name) + "\"></i>"
            dots.innerHTML = here.map(map_p).join("")
        document.querySelectorAll(".stab").forEach(each_tab)
    def follow(cur):
        if not cur:
            return
        def find_index_s_2(s):
            return s.id == cur.s
        i = book.sheets.findIndex(find_index_s_2)
        if i >= 0 and i != book.active:
            switchSheet(i)
        selectCell(cur.r0, cur.c0)
    # ---------- Comments = cell notes ("Name: text" lines) ----------
    def parseNote(text):
        def map_line(line):
            m = line.match(regex(r"^([^:\n]{1,24}): ([\s\S]*)$", ""))
            return {"name": m[1], "by": m[1], "text": m[2]} if m else {"name": "Note", "by": "note", "text": line}
        return String(text or "").split("\n").filter(Boolean).map(map_line)
    def noteChange(sid, cell, fn):
        s = sheetById(sid)
        if not s:
            return
        next = fn(s.notes[cell] or "")
        if next:
            s.notes[cell] = next
        else:
            del s.notes[cell]
        renderAll(False)
        persistSheets()
    def list_2():
        out = []
        def each_s_3(s):
            def each_cell(cell):
                if s.notes[cell]:
                    out.push({"id": s.id + "|" + cell, "where": s.name + "!" + cell, "items": parseNote(s.notes[cell])})
            Object.keys(s.notes or {}).forEach(each_cell)
        book.sheets.forEach(each_s_3)
        return out
    def add_2(text, me):
        s = sh()
        cell = idOf(sel.act.r, sel.act.c)
        def note_change_fn_old(old):
            return (old + "\n" if old else "") + me.name + ": " + text.replace(regex(r"\n", "g"), " ")
        noteChange(s.id, cell, note_change_fn_old)
        return True
    def reply_2(id, text, me):
        p = id.split("|")
        def note_change_fn_old_2(old):
            return (old + "\n" if old else "") + me.name + ": " + text.replace(regex(r"\n", "g"), " ")
        noteChange(p[0], p[1], note_change_fn_old_2)
    def resolve_2(id):
        p = id.split("|")
        def note_change_fn():
            return ""
        noteChange(p[0], p[1], note_change_fn)
    def jump_2(id):
        p = id.split("|")
        def find_index_s_3(s):
            return s.id == p[0]
        i = book.sheets.findIndex(find_index_s_3)
        if i >= 0 and i != book.active:
            switchSheet(i)
        rc = rcOf(p[1])
        selectCell(rc.r, rc.c)
    comments = {"hint": "Comment on the selected cell", "list": list_2, "add": add_2, "reply": reply_2, "resolve": resolve_2, "jump": jump_2}
    # ---------- Wire it up ----------
    def toast_2(m):
        try:
            toast(m)
        except Exception as e:
            pass
    def mergeable_2(k):
        return k == "sheets"
    RC.init({"app": "imbuer", "appName": "Imbuer", "docName": "workbook", "toast": toast_2, "adapter": {"snapshot": snapshot, "apply": apply, "mergeable": mergeable_2, "begin": begin, "backup": backup, "hasBackup": hasBackup, "restore": restore, "cursor": cursor, "where": where, "drawCursors": drawCursors, "follow": follow, "comments": comments}})
    # Every edit ends in persistSheets(): that's our "something changed" signal!
    origPersist = window.persistSheets
    @function
    def persist_sheets():
        origPersist.apply(this, arguments)
        RC.changed()
        RC.cursorMoved()
    window.persistSheets = persist_sheets
    # Selections move without saving, so drawSel tells presence too!
    origDrawSel = window.drawSel
    @function
    def draw_sel():
        r = origDrawSel.apply(this, arguments)
        RC.cursorMoved()
        drawSoon()
        return r
    window.drawSel = draw_sel
    origInit = window.initGrid
    @function
    def init_grid():
        r = origInit.apply(this, arguments)
        drawSoon()
        return r
    window.initGrid = init_grid
    # Share buttons: the Excel title bar + the Imbuer Classic sidebar!
    tr = document.querySelector("#titlebar .tb-right")
    if tr:
        tr.insertBefore(RC.shareButton(), tr.firstChild)
    pads = document.querySelector("#classic-side .pad-stack")
    if pads:
        pads.appendChild(RC.shareButton({"cls": "rc-pad pad-btn", "label": "Share & Chat"}))
fn_zsfn()
