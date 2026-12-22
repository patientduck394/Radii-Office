# radix: js
# =====================================================================
# Radii Collab adapter for Imbuer! Every CELL is its own synced unit
# (value + style + note + sparkline), plus one unit per sheet's settings
# and one for the sheet order, so two people editing different cells
# never collide! Remote selections show as colored boxes with name flags,
# and comments are Imbuer's own cell notes (so they save with the book)!
# =====================================================================
def _cbzsfn_1():
    js("'use strict'")
    if (not window.RadiiCollab) or ((typeof(book)) == "undefined"):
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
        def _cbzsfn_2(k):
            if not SKIP[k]:
                m[k] = s[k]
        Object.keys(s).forEach(_cbzsfn_2)
        return m
    def snapshot():
        def _cbzsfn_3(s):
            return s.id
        out = {"book": {"name": book.name}, "sheets": book.sheets.map(_cbzsfn_3)}
        def _cbzsfn_4(s):
            out["s:" + s.id] = meta(s)
            cells = {}
            def _cbzsfn_5(short):
                map = s[CELL_MAPS[short]] or {}
                def _cbzsfn_6(id):
                    if ((map[id] == undefined) or (map[id] is null)) or (map[id] == ""):
                        return
                    js(r"""(cells[id] = cells[id] || {})[short] = map[id];""")
                Object.keys(map).forEach(_cbzsfn_6)
            Object.keys(CELL_MAPS).forEach(_cbzsfn_5)
            def _cbzsfn_7(id):
                out[(("c:" + s.id) + ":") + id] = cells[id]
            Object.keys(cells).forEach(_cbzsfn_7)
        book.sheets.forEach(_cbzsfn_4)
        return out
    # ---------- Apply remote changes ----------
    def sheetById(id):
        def _cbzsfn_8(s):
            return s.id == id
        return book.sheets.find(_cbzsfn_8)
    def blankSheet(id):
        s = newSheet("Sheet")
        s.id = id
        return s
    def insertMissing(out, list, exists):
        added = False
        def _cbzsfn_9(id, i):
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
        (list or []).forEach(_cbzsfn_9)
        return added
    def apply(changed, full, lost):
        lost = lost or {}
        again = []
        activeId = (book.sheets[book.active] or {}).id
        structural = full
        if full:
            # First sync: the room's workbook replaces this one entirely!
            def _cbzsfn_10(s):
                def _cbzsfn_11(k):
                    s[CELL_MAPS[k]] = {}
                Object.keys(CELL_MAPS).forEach(_cbzsfn_11)
            book.sheets.forEach(_cbzsfn_10)
        if (full or ("sheets" in changed)) or ("sheets" in lost):
            def _cbzsfn_12(id):
                return RC.unit("s:" + id) != None
            const exists = _cbzsfn_12
            const order = (RC.unit("sheets") or []).filter(exists)
            const a = insertMissing(order, lost.sheets, exists)
            def _cbzsfn_13(s):
                return s.id
            const b = False if full else insertMissing(order, book.sheets.map(_cbzsfn_13), exists)
            if order.length:
                def _cbzsfn_14(id):
                    return sheetById(id) or blankSheet(id)
                book.sheets = order.map(_cbzsfn_14)
                structural = True
            if a or b:
                again.push("sheets")
        def _cbzsfn_15(k):
            if k.indexOf("s:") == 0:
                const s = sheetById(k.slice(2))
                const m = changed[k]
                if (not s) or (not m):
                    return
                def _cbzsfn_16(f):
                    if (not SKIP[f]) and (not (f in m)):
                        del s[f]
                Object.keys(s).forEach(_cbzsfn_16)
                Object.assign(s, m)
                fixSheet(s)
                structural = True
        Object.keys(changed).forEach(_cbzsfn_15)
        def _cbzsfn_17(k):
            if k.indexOf("c:") != 0:
                return
            p = k.split(":")
            s = sheetById(p[1])
            if not s:
                return
            cell = p.slice(2).join(":")
            v = changed[k] or {}
            def _cbzsfn_18(short):
                js(r"""const map = s[CELL_MAPS[short]] || (s[CELL_MAPS[short]] = {});""")
                declare map
                if v[short] == undefined:
                    del map[cell]
                else:
                    map[cell] = v[short]
            Object.keys(CELL_MAPS).forEach(_cbzsfn_18)
        Object.keys(changed).forEach(_cbzsfn_17)
        if (("book" in changed) and changed.book) and changed.book.name:
            book.name = changed.book.name
            try:
                syncBookName()
            except Exception as e:
                pass
        # Stay on the sheet you were looking at (if it still exists)!
        def _cbzsfn_19(s):
            return s.id == activeId
        idx = book.sheets.findIndex(_cbzsfn_19)
        book.active = idx if (idx >= 0) else 0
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
            return not (not localStorage.getItem(BACKUP))
        except Exception as e:
            return False
    def restore():
        global book
        b = JSON.parse(localStorage.getItem(BACKUP) or "null")
        if ((not b) or (not Array.isArray(b.sheets))) or (not b.sheets.length):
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
        return (s.name + "!") + (a if (a == b) else ((a + ":") + b))
    peersNow = []
    drawQ = False
    def drawSoon():
        if drawQ:
            return
        drawQ = True
        def _cbzsfn_20():
            drawQ = False
            drawCursors(peersNow)
        requestAnimationFrame(_cbzsfn_20)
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
        def _cbzsfn_21(p):
            c = p.cur
            if (not c) or (c.s != act):
                return
            try:
                const a = cellRect(c.r0, c.c0)
                const b = cellRect(c.r1, c.c1)
                items.push({"key": p.id, "cls": "rc-box", "style": ((((((((((("left:" + a.x) + "px;top:") + a.y) + "px;width:") + ((b.x + b.w) - a.x)) + "px;height:") + ((b.y + b.h) - a.y)) + "px;border-color:") + p.color) + ";background:") + p.color) + "14", "html": ((("<span class=\"rc-flag\" style=\"background:" + p.color) + "\">") + RC.esc(p.name)) + "</span>"})
            except Exception as e:
                pass
        peers.forEach(_cbzsfn_21)
        # Keyed: boxes glide between cells; name tags pop only when someone arrives!
        RC.keyed(layer, items)
        # Colored dots on the sheet tabs show who's on which sheet!
        def _cbzsfn_22(tab, i):
            s = book.sheets[i]
            dots = tab.querySelector(".rc-tabdots")
            def _cbzsfn_23(p):
                return (p.cur and s) and (p.cur.s == s.id)
            here = peers.filter(_cbzsfn_23)
            if not here.length:
                if dots:
                    dots.remove()
                return
            if not dots:
                dots = document.createElement("span")
                dots.className = "rc-tabdots"
                tab.appendChild(dots)
            def _cbzsfn_24(p):
                return ((("<i style=\"background:" + p.color) + "\" title=\"") + RC.esc(p.name)) + "\"></i>"
            dots.innerHTML = here.map(_cbzsfn_24).join("")
        document.querySelectorAll(".stab").forEach(_cbzsfn_22)
    def follow(cur):
        if not cur:
            return
        def _cbzsfn_25(s):
            return s.id == cur.s
        i = book.sheets.findIndex(_cbzsfn_25)
        if (i >= 0) and (i != book.active):
            switchSheet(i)
        selectCell(cur.r0, cur.c0)
    # ---------- Comments = cell notes ("Name: text" lines) ----------
    def parseNote(text):
        def _cbzsfn_26(line):
            m = line.match(regex("^([^:\\n]{1,24}): ([\\s\\S]*)$", ""))
            return {"name": m[1], "by": m[1], "text": m[2]} if m else {"name": "Note", "by": "note", "text": line}
        return String(text or "").split("\n").filter(Boolean).map(_cbzsfn_26)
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
    def _cbzsfn_27():
        out = []
        def _cbzsfn_28(s):
            def _cbzsfn_29(cell):
                if s.notes[cell]:
                    out.push({"id": (s.id + "|") + cell, "where": (s.name + "!") + cell, "items": parseNote(s.notes[cell])})
            Object.keys(s.notes or {}).forEach(_cbzsfn_29)
        book.sheets.forEach(_cbzsfn_28)
        return out
    def _cbzsfn_30(text, me):
        s = sh()
        cell = idOf(sel.act.r, sel.act.c)
        def _cbzsfn_31(old):
            return ((((old + "\n") if old else "") + me.name) + ": ") + text.replace(regex("\\n", "g"), " ")
        noteChange(s.id, cell, _cbzsfn_31)
        return True
    def _cbzsfn_32(id, text, me):
        p = id.split("|")
        def _cbzsfn_33(old):
            return ((((old + "\n") if old else "") + me.name) + ": ") + text.replace(regex("\\n", "g"), " ")
        noteChange(p[0], p[1], _cbzsfn_33)
    def _cbzsfn_34(id):
        p = id.split("|")
        def _cbzsfn_35():
            return ""
        noteChange(p[0], p[1], _cbzsfn_35)
    def _cbzsfn_36(id):
        p = id.split("|")
        def _cbzsfn_37(s):
            return s.id == p[0]
        i = book.sheets.findIndex(_cbzsfn_37)
        if (i >= 0) and (i != book.active):
            switchSheet(i)
        rc = rcOf(p[1])
        selectCell(rc.r, rc.c)
    comments = {"hint": "Comment on the selected cell", "list": _cbzsfn_27, "add": _cbzsfn_30, "reply": _cbzsfn_32, "resolve": _cbzsfn_34, "jump": _cbzsfn_36}
    # ---------- Wire it up ----------
    def _cbzsfn_38(m):
        try:
            toast(m)
        except Exception as e:
            pass
    def _cbzsfn_39(k):
        return k == "sheets"
    RC.init({"app": "imbuer", "appName": "Imbuer", "docName": "workbook", "toast": _cbzsfn_38, "adapter": {"snapshot": snapshot, "apply": apply, "mergeable": _cbzsfn_39, "begin": begin, "backup": backup, "hasBackup": hasBackup, "restore": restore, "cursor": cursor, "where": where, "drawCursors": drawCursors, "follow": follow, "comments": comments}})
    # Every edit ends in persistSheets(): that's our "something changed" signal!
    origPersist = window.persistSheets
    def _cbzsfn_40():
        origPersist.apply(this, arguments)
        RC.changed()
        RC.cursorMoved()
    window.persistSheets = _cbzsfn_40
    # Selections move without saving, so drawSel tells presence too!
    origDrawSel = window.drawSel
    def _cbzsfn_41():
        r = origDrawSel.apply(this, arguments)
        RC.cursorMoved()
        drawSoon()
        return r
    window.drawSel = _cbzsfn_41
    origInit = window.initGrid
    def _cbzsfn_42():
        r = origInit.apply(this, arguments)
        drawSoon()
        return r
    window.initGrid = _cbzsfn_42
    # Share buttons: the Excel title bar + the Imbuer Classic sidebar!
    tr = document.querySelector("#titlebar .tb-right")
    if tr:
        tr.insertBefore(RC.shareButton(), tr.firstChild)
    pads = document.querySelector("#classic-side .pad-stack")
    if pads:
        pads.appendChild(RC.shareButton({"cls": "rc-pad pad-btn", "label": "Share & Chat"}))
_cbzsfn_1()
