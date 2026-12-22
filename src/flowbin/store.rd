# radix: js
# Flowbin store (Unlicense / CC0): the whole workspace (pages, databases, files, workflows, chats) lives in one object saved in this browser.
# Everything the person does AND everything the AI does goes through these same functions, so they can never disagree.
def fn_root_8fnb(root):
    use strict
    KEY = "flowbin_workspace_v1"
    FB = (root.Flowbin := root.Flowbin or {})
    def uid(p):
        return p + Math.random().toString(36).slice(2, 8) + Date.now().toString(36).slice(-3)
    def now():
        return Date.now()
    def clone(o):
        return JSON.parse(JSON.stringify(o))
    ws = None
    saveT = 0
    snap = None
    subs = Set()
    def emit(kind, info):
        def each_f(f):
            try:
                f(kind, info)
            except Exception as e:
                console.error(e)
        subs.forEach(each_f)
    PROP_TYPES = ["title", "text", "number", "select", "multi", "status", "date", "checkbox", "url", "email", "formula", "relation", "rollup"]
    STATUS_DEFAULT = [{"name": "To do", "color": "gray"}, {"name": "Doing", "color": "blue"}, {"name": "Done", "color": "green"}]
    COLORS = ["gray", "blue", "green", "orange", "red", "purple", "pink", "yellow"]
    def blank():
        return {"v": 1, "pages": {}, "files": {}, "workflows": {}, "comments": {}, "chats": [], "settings": {}, "created": now()}
    def load():
        try:
            ws = JSON.parse(localStorage.getItem(KEY) or "null")
        except Exception as e:
            ws = None
        if not ws or not ws.pages:
            ws = blank()
            if FB.seed:
                FB.seed()
            flush()
        ws.files = ws.files or {}
        ws.workflows = ws.workflows or {}
        ws.comments = ws.comments or {}
        ws.chats = ws.chats or []
        ws.settings = ws.settings or {}
        return ws
    def flush():
        clearTimeout(saveT)
        if FB.suppressSave or not ws:
            return
        # a page closed before the workspace loaded must not write an empty one over the saved copy
        try:
            localStorage.setItem(KEY, JSON.stringify(ws))
            try:
                navigator.storage and navigator.storage.persist and navigator.storage.persist()
            except Exception as e:
                # fine
                pass
        except Exception as e:
            emit("quota", e)
    def save():
        clearTimeout(saveT)
        saveT = setTimeout(flush, 250)
    def changed(kind, info):
        save()
        if FB.cloud and FB.cloud.dirty:
            FB.cloud.dirty()
        emit(kind or "change", info)
    if root.addEventListener:
        def on_pagehide():
            try:
                flush()
            except Exception as e:
                # fine
                pass
        root.addEventListener("pagehide", on_pagehide)
        def on_beforeunload():
            try:
                flush()
            except Exception as e:
                # fine
                pass
        root.addEventListener("beforeunload", on_beforeunload)
    # ---------- dates ----------
    def pad(n):
        return String(n).padStart(2, "0")
    def iso(d):
        return d.getFullYear() + "-" + pad(d.getMonth() + 1) + "-" + pad(d.getDate())
    def today():
        return iso(Date())
    # "today", "tomorrow", "+3d", "next week", "2026-12-25", "Dec 25" -> yyyy-mm-dd (or '' when it is not a date)
    def parseDate(v):
        if v == None or v == "":
            return ""
        if isinstance(v, Date):
            return iso(v)
        s = String(v).trim().toLowerCase()
        if regex(r"^\d{4}-\d{2}-\d{2}", "").test(s):
            return s.slice(0, 10)
        d = Date()
        d.setHours(12, 0, 0, 0)
        if s == "today" or s == "now":
            return iso(d)
        if s == "tomorrow":
            d.setDate(d.getDate() + 1)
            return iso(d)
        if s == "yesterday":
            d.setDate(d.getDate() - 1)
            return iso(d)
        m = regex(r"^([+-]\d+)\s*(d|w|m)?", "").exec(s)
        if m:
            n = parseInt(m[1], 10)
            if m[2] == "w":
                d.setDate(d.getDate() + n * 7)
            elif m[2] == "m":
                d.setMonth(d.getMonth() + n)
            else:
                d.setDate(d.getDate() + n)
            return iso(d)
        if s == "next week":
            d.setDate(d.getDate() + 7)
            return iso(d)
        if s == "next month":
            d.setMonth(d.getMonth() + 1)
            return iso(d)
        days = ["sunday", "monday", "tuesday", "wednesday", "thursday", "friday", "saturday"]
        m = regex(r"^(next\s+)?(sun|mon|tues?|wed(?:nes)?|thu(?:rs)?|fri|sat(?:ur)?)\w*$", "").exec(s)
        if m:
            def find_index_x(x):
                return x.startsWith(m[2].slice(0, 3))
            const t = days.findIndex(find_index_x)
            add = (t - d.getDay() + 7) % 7
            if not add:
                add = 7
            d.setDate(d.getDate() + add)
            return iso(d)
        const t = Date.parse(String(v))
        if not isNaN(t):
            return iso(Date(t))
        return ""
    # ---------- pages ----------
    def pages():
        return ws.pages
    def get(id):
        return ws.pages[id] or None
    def live(p):
        return p and not p.trashed
    def children(parent):
        def keep_p(p):
            return (p.parent or None) == (parent or None) and not p.trashed
        def compare_a(a, b):
            return (a.pos or 0) - (b.pos or 0) or a.created - b.created
        return Object.values(ws.pages).filter(keep_p).sort(compare_a)
    def nextPos(parent):
        c = children(parent)
        return (c[c.length - 1].pos or 0) + 1 if c.length else 0
    def createPage(o):
        o = o or {}
        parent = o.parent if o.parent and get(o.parent) else None
        p = {"id": uid("p"), "type": "design" if o.type == "design" else "page", "title": String(o.title or "Untitled"), "icon": o.icon or "", "parent": parent, "pos": nextPos(parent), "body": String(o.body or ""), "created": now(), "updated": now(), "favorite": False, "trashed": False, "by": o.by or (FB.actor.kind if FB.actor else "you")}
        if p.type == "design" and o.design:
            p.design = {"id": String(o.design.id), "edit": o.design.edit or None, "view": o.design.view or None}
        ws.pages[p.id] = p
        changed("page-new", p.id)
        return p
    def updatePage(id, patch):
        p = get(id)
        if not p:
            raise Error("No page with id " + id)
        for k in ["title", "icon", "body", "favorite", "cover", "locked", "tags", "view", "review", "verify"]:
            if patch[k] != undefined:
                p[k] = patch[k]
        p.updated = now()
        changed("page-edit", id)
        return p
    def isAncestor(a, b):
        c = get(b)
        n = 0
        while c and (n++) < 50:
            if c.id == a:
                return True
            c = get(c.parent)
        return False
    def movePage(id, parent, index):
        p = get(id)
        if not p:
            raise Error("No page with id " + id)
        parent = parent if parent and get(parent) else None
        if parent and (parent == id or isAncestor(id, parent)):
            raise Error("A page cannot go inside itself.")
        p.parent = parent
        def keep_x(x):
            return x.id != id
        sib = children(parent).filter(keep_x)
        at = sib.length if index == None else Math.max(0, Math.min(sib.length, index))
        sib.splice(at, 0, p)
        def each_x(x, i):
            x.pos = i
        sib.forEach(each_x)
        p.updated = now()
        changed("page-move", id)
        return p
    def descendants(id, out):
        out = out or []
        for c in Object.values(ws.pages):
            if c.parent == id:
                out.push(c.id)
                descendants(c.id, out)
        return out
    def trashPage(id):
        p = get(id)
        if not p:
            return
        for x in [id].concat(descendants(id)):
            ws.pages[x].trashed = True
            ws.pages[x].trashedAt = now()
        changed("page-trash", id)
    def restorePage(id):
        p = get(id)
        if not p:
            return
        if p.parent and (not get(p.parent) or get(p.parent).trashed):
            p.parent = None
        for x in [id].concat(descendants(id)):
            ws.pages[x].trashed = False
            del ws.pages[x].trashedAt
        changed("page-restore", id)
    def deleteForever(id):
        for x in [id].concat(descendants(id)):
            del ws.pages[x]
        changed("page-delete", id)
    def emptyTrash():
        for p in Object.values(ws.pages):
            if p.trashed:
                del ws.pages[p.id]
        changed("page-delete")
    def duplicate(id):
        p = get(id)
        if not p:
            return None
        map = {}
        def copy(src, parent):
            const n = clone(src)
            n.id = uid("p")
            n.parent = parent
            n.title = src.title + " (copy)" if parent == src.parent else src.title
            n.created = n.updated = now()
            n.favorite = False
            map[src.id] = n.id
            if n.rows:
                def each_r(r):
                    r.id = uid("r")
                n.rows.forEach(each_r)
            ws.pages[n.id] = n
            if parent == src.parent:
                n.pos = nextPos(parent)
            for c in children(src.id):
                copy(c, n.id)
            return n
        n = copy(p, p.parent)
        changed("page-new", n.id)
        return n
    def pathOf(id):
        out = []
        c = get(id)
        n = 0
        while c and (n++) < 50:
            out.unshift(c)
            c = get(c.parent)
        return out
    # ---------- databases ----------
    def defProps():
        return [{"id": "title", "name": "Name", "type": "title"}]
    def normProp(o):
        type = o.type if PROP_TYPES.includes(o.type) else "text"
        p = {"id": o.id or uid("c"), "name": String(o.name or "Property"), "type": type}
        if type == "select" or type == "multi" or type == "status":
            def map_x(x, i):
                return {"name": x, "color": COLORS[(i + 1) % COLORS.length]} if typeof(x) == "string" else {"name": String(x.name), "color": x.color or COLORS[(i + 1) % COLORS.length]}
            opts = (o.options or []).map(map_x)
            if type == "status" and not opts.length:
                opts = clone(STATUS_DEFAULT)
            p.options = opts
        if type == "formula":
            p.expr = String(o.expr or "")
        if type == "relation":
            p.db = String(o.db or "")
        if type == "rollup":
            p.rel = String(o.rel or "")
            p.target = String(o.target or "")
            p.fn = o.fn if ["count", "sum", "avg", "min", "max", "list", "percent"].includes(o.fn) else "count"
        return p
    def createDatabase(o):
        o = o or {}
        parent = o.parent if o.parent and get(o.parent) else None
        props = defProps()
        for x in o.properties or []:
            if x.type == "title":
                props[0].name = x.name or "Name"
                continue
            props.push(normProp(x))
        db = {"id": uid("p"), "type": "database", "title": String(o.title or "Untitled database"), "icon": o.icon or "", "parent": parent, "pos": nextPos(parent), "props": props, "rows": [], "views": [{"id": uid("v"), "name": "Table", "type": "table", "sorts": [], "filters": []}], "created": now(), "updated": now(), "favorite": False, "trashed": False, "body": String(o.body or ""), "kind": o.kind or "", "by": o.by or "you"}
        def find_p(p):
            return p.type == "status"
        def find_p_2(p):
            return p.type == "select"
        sel = props.find(find_p) or props.find(find_p_2)
        if sel:
            db.views.push({"id": uid("v"), "name": "Board", "type": "board", "group": sel.id, "sorts": [], "filters": []})
        def any_p(p):
            return p.type == "date"
        if props.some(any_p):
            def find_p_3(p):
                return p.type == "date"
            db.views.push({"id": uid("v"), "name": "Calendar", "type": "calendar", "date": props.find(find_p_3).id, "sorts": [], "filters": []})
        ws.pages[db.id] = db
        if o.rows:
            addRows(db.id, o.rows, True)
        changed("page-new", db.id)
        return db
    def dbOf(id):
        d = get(id)
        if not d or d.type != "database":
            raise Error("That is not a database: " + id)
        return d
    def findDb(ref):
        # an id or a (partial) title
        if not ref:
            return None
        d = get(ref)
        if d and d.type == "database":
            return d
        q = String(ref).toLowerCase()
        def keep_p_2(p):
            return p.type == "database" and not p.trashed
        all = Object.values(ws.pages).filter(keep_p_2)
        def find_p_4(p):
            return p.title.toLowerCase() == q
        def find_p_5(p):
            return p.title.toLowerCase().includes(q)
        return all.find(find_p_4) or all.find(find_p_5) or None
    def findPage(ref):
        if not ref:
            return None
        d = get(ref)
        if d:
            return d
        q = String(ref).toLowerCase().trim()
        def keep_p_3(p):
            return not p.trashed
        all = Object.values(ws.pages).filter(keep_p_3)
        def find_p_6(p):
            return p.title.toLowerCase() == q
        def find_p_7(p):
            return p.title.toLowerCase().includes(q)
        return all.find(find_p_6) or all.find(find_p_7) or None
    def propBy(db, ref):
        if ref == None:
            return None
        q = String(ref).toLowerCase()
        def find_p_8(p):
            return p.id == ref
        def find_p_9(p):
            return p.name.toLowerCase() == q
        return db.props.find(find_p_8) or db.props.find(find_p_9) or None
    def addProp(dbId, o):
        db = dbOf(dbId)
        p = normProp(o)
        def any_x(x):
            return x.name.toLowerCase() == p.name.toLowerCase()
        if db.props.some(any_x):
            raise Error("This database already has a property named " + p.name)
        db.props.push(p)
        db.updated = now()
        def any_v(v):
            return v.type == "calendar"
        if p.type == "date" and not db.views.some(any_v):
            db.views.push({"id": uid("v"), "name": "Calendar", "type": "calendar", "date": p.id, "sorts": [], "filters": []})
        def any_v_2(v):
            return v.type == "board"
        if (p.type == "status" or p.type == "select") and not db.views.some(any_v_2):
            db.views.push({"id": uid("v"), "name": "Board", "type": "board", "group": p.id, "sorts": [], "filters": []})
        changed("db-edit", dbId)
        return p
    def removeProp(dbId, propId):
        db = dbOf(dbId)
        p = propBy(db, propId)
        if not p or p.type == "title":
            return
        def keep_x_2(x):
            return x.id != p.id
        db.props = db.props.filter(keep_x_2)
        def each_r_2(r):
            del r.cells[p.id]
        db.rows.forEach(each_r_2)
        db.updated = now()
        changed("db-edit", dbId)
    # makes a value fit its property (a select gets a new option when it is new, a date understands "tomorrow", a checkbox understands "yes")
    def coerce(db, prop, v):
        if v == undefined:
            return undefined
        switch prop.type:
            case "formula", "rollup":
                return undefined
            case "relation":
                block:
                    t = get(prop.db)
                    if not t or t.type != "database":
                        return []
                    const arr = v if Array.isArray(v) else String("" if v == None else v).split(regex(r"\s*;\s*|\s*,\s*", "")).filter(Boolean)
                    def map_x_2(x):
                        q = String(x).toLowerCase()
                        def find_y(y):
                            return y.id == x
                        def find_y_2(y):
                            return String(y.cells.title).toLowerCase() == q
                        r = t.rows.find(find_y) or t.rows.find(find_y_2)
                        return r.id if r else None
                    return arr.map(map_x_2).filter(Boolean)
            case "title", "text", "url", "email":
                return "" if v == None else String(v)
            case "number":
                block:
                    if v == "" or v == None:
                        return None
                    n = Number(String(v).replace(regex(r"[, ]", "g"), ""))
                    return None if isNaN(n) else n
            case "checkbox":
                return v == True or regex(r"^(true|yes|y|1|done|checked|x)$", "i").test(String(v))
            case "date":
                return parseDate(v)
            case "select", "status":
                block:
                    if v == None or v == "":
                        return ""
                    s = String(v)
                    def find_x(x):
                        return x.name.toLowerCase() == s.toLowerCase()
                    o = prop.options.find(find_x)
                    if not o:
                        o = {"name": s, "color": COLORS[(prop.options.length + 1) % COLORS.length]}
                        prop.options.push(o)
                    return o.name
            case "multi":
                block:
                    const arr = v if Array.isArray(v) else String("" if v == None else v).split(regex(r"\s*,\s*", "")).filter(Boolean)
                    def map_s(s):
                        s = String(s)
                        def find_x_2(x):
                            return x.name.toLowerCase() == s.toLowerCase()
                        let o = prop.options.find(find_x_2)
                        if not o:
                            o = {"name": s, "color": COLORS[(prop.options.length + 1) % COLORS.length]}
                            prop.options.push(o)
                        return o.name
                    return arr.map(map_s)
        return v
    def addRows(dbId, list, quiet):
        db = dbOf(dbId)
        out = []
        for item in list or []:
            r = {"id": uid("r"), "cells": {}, "body": "", "created": now(), "updated": now()}
            src = item.cells if item and item.cells else item or {}
            for k, v in Object.entries(src):
                if k == "body" or k == "_body":
                    r.body = String(v)
                    continue
                const p = propBy(db, k) or (db.props[0] if k.toLowerCase() == "title" or k.toLowerCase() == "name" else None)
                if p:
                    r.cells[p.id] = coerce(db, p, v)
            for p in db.props:
                if r.cells[p.id] == undefined:
                    r.cells[p.id] = False if p.type == "checkbox" else ([] if p.type == "multi" or p.type == "relation" else (None if p.type == "number" else ""))
            if not r.cells.title:
                r.cells.title = r.cells.title or ""
            for p in db.props:
                if p.type == "status" and not r.cells[p.id] and p.options[0]:
                    r.cells[p.id] = p.options[0].name
            db.rows.push(r)
            out.push(r)
        db.updated = now()
        if not quiet:
            changed("db-rows", dbId)
        return out
    def updateRow(dbId, rowId, set, quiet):
        db = dbOf(dbId)
        def find_x_3(x):
            return x.id == rowId
        r = db.rows.find(find_x_3)
        if not r:
            raise Error("No row " + rowId)
        stP = propBy(db, "Status") if db.kind == "tasks" else None
        wasDone = stP and r.cells[stP.id] == "Done"
        for k, v in Object.entries(set or {}):
            if k == "body" or k == "_body":
                r.body = String(v)
                continue
            p = propBy(db, k)
            if p:
                r.cells[p.id] = coerce(db, p, v)
        r.updated = now()
        db.updated = now()
        if stP and not wasDone and r.cells[stP.id] == "Done":
            recur(db, r)
        if not quiet:
            changed("db-rows", dbId)
        return r
    # a task that repeats makes its next copy when it is finished
    def nextDate(iso, rule):
        d = Date(iso + "T12:00:00")
        if isNaN(d):
            return ""
        def n(x):
            d.setDate(d.getDate() + x)
        if rule == "Daily":
            n(1)
        elif rule == "Weekdays":
            do:
                n(1)
            while d.getDay() == 0 or d.getDay() == 6
        elif rule == "Weekly":
            n(7)
        elif rule == "Monthly":
            d.setMonth(d.getMonth() + 1)
        else:
            return ""
        return iso_(d)
    def recur(db, r):
        rep = propBy(db, "Repeat")
        due = propBy(db, "Due")
        st = propBy(db, "Status")
        if not rep or not r.cells[rep.id] or not due:
            return
        base = r.cells[due.id] or today()
        nx = nextDate(base, r.cells[rep.id])
        if not nx:
            return
        while nx < today():
            nx = nextDate(nx, r.cells[rep.id]) or today()
        copy = {"id": uid("r"), "cells": Object.assign({}, r.cells, {[due.id]: nx, [st.id]: st.options[0].name}), "body": r.body or "", "created": now(), "updated": now()}
        db.rows.push(copy)
    def iso_(d):
        return iso(d)
    def deleteRows(dbId, ids):
        db = dbOf(dbId)
        set = Set(ids)
        n = db.rows.length
        def keep_r(r):
            return not set.has(r.id)
        db.rows = db.rows.filter(keep_r)
        db.updated = now()
        changed("db-rows", dbId)
        return n - db.rows.length
    def rowTitle(db, r):
        return String(r.cells.title or "") or "Untitled"
    # human-readable value of a cell
    def show(db, prop, v):
        if v == None or v == "":
            return ""
        if prop.type == "checkbox":
            return "Yes" if v else "No"
        if Array.isArray(v):
            return v.join(", ")
        return String(v)
    def cv(db, p, r):
        return FB.cellVal(db, p, r) if FB.cellVal else r.cells[p.id]
    def showCell(db, p, r):
        return show(db, p, cv(db, p, r))
    def rowToObject(db, r):
        o = {"id": r.id}
        for p in db.props:
            v = cv(db, p, r)
            if v != "" and v != None and not (Array.isArray(v) and not v.length):
                o[p.name] = v
        if r.body:
            o._hasBody = True
        return o
    # rules: [{prop, op, value}], ops: contains is is_not gt lt gte lte before after on empty not_empty checked unchecked
    def match(db, r, f):
        p = propBy(db, f.prop)
        if not p:
            return True
        v = cv(db, p, r)
        op = f.op or "contains"
        val = f.value
        sv = String(v.join(", ") if Array.isArray(v) else ("" if v == None else v)).toLowerCase()
        q = String("" if val == None else val).toLowerCase()
        empty = v == None or v == "" or Array.isArray(v) and not v.length or v == False
        switch op:
            case "contains":
                return sv.includes(q)
            case "not_contains":
                return not sv.includes(q)
            case "is", "equals", "=":
                if p.type == "date":
                    return v == parseDate(val)
                if p.type == "multi":
                    def map_x_3(x):
                        return x.toLowerCase()
                    return (v or []).map(map_x_3).includes(q)
                return sv == q
            case "is_not", "!=":
                if p.type == "multi":
                    def map_x_4(x):
                        return x.toLowerCase()
                    return not (v or []).map(map_x_4).includes(q)
                if p.type == "date":
                    return v != parseDate(val)
                return sv != q
            case "gt", ">":
                return v > parseDate(val) if p.type == "date" else Number(v) > Number(val)
            case "lt", "<":
                return not not v and v < parseDate(val) if p.type == "date" else Number(v) < Number(val)
            case "gte", ">=":
                return v >= parseDate(val) if p.type == "date" else Number(v) >= Number(val)
            case "lte", "<=":
                return not not v and v <= parseDate(val) if p.type == "date" else Number(v) <= Number(val)
            case "before":
                return not not v and v < parseDate(val)
            case "after":
                return not not v and v > parseDate(val)
            case "on":
                return v == parseDate(val)
            case "empty":
                return empty
            case "not_empty":
                return not empty
            case "checked":
                return v == True
            case "unchecked":
                return not v
        return True
    def query(dbId, o):
        o = o or {}
        db = dbOf(dbId)
        def keep_r_2(r):
            def all_f(f):
                return match(db, r, f)
            return (o.filters or []).every(all_f)
        rows = db.rows.filter(keep_r_2)
        if o.search:
            q = String(o.search).toLowerCase()
            def keep_r_3(r):
                def any_p_2(p):
                    return String(showCell(db, p, r)).toLowerCase().includes(q)
                return db.props.some(any_p_2) or (r.body or "").toLowerCase().includes(q)
            rows = rows.filter(keep_r_3)
        sorts = o.sorts or []
        if sorts.length:
            def compare_a_2(a, b):
                for s in sorts:
                    p = propBy(db, s.prop)
                    if not p:
                        continue
                    let x = cv(db, p, a)
                    let y = cv(db, p, b)
                    if p.type == "select" or p.type == "status":
                        def find_index_q(q):
                            return q.name == x
                        x = p.options.findIndex(find_index_q)
                        def find_index_q_2(q):
                            return q.name == y
                        y = p.options.findIndex(find_index_q_2)
                    e1 = x == None or x == "" or x == -1
                    e2 = y == None or y == "" or y == -1
                    if e1 != e2:
                        return 1 if e1 else -1
                    c = x - y if typeof(x) == "number" and typeof(y) == "number" else String(x.join() if Array.isArray(x) else x).localeCompare(String(y.join() if Array.isArray(y) else y), undefined, {"numeric": True, "sensitivity": "base"})
                    if c:
                        return -c if s.dir == "desc" else c
                return 0
            rows = rows.slice().sort(compare_a_2)
        return rows
    # ready-made views of the task list: what is due today, what is late, what is coming, what is done
    def ensureTaskViews(db):
        def map_v(v):
            return v.name
        have = Set(db.views.map(map_v))
        added = False
        def mk(name, type, filters, sorts, extra):
            if have.has(name):
                return
            db.views.push(Object.assign({"id": uid("v"), "name": name, "type": type, "filters": filters, "sorts": sorts or []}, extra or {}))
            added = True
        if not propBy(db, "Status") or not propBy(db, "Due"):
            return
        mk("Today", "list", [{"prop": "Status", "op": "is_not", "value": "Done"}, {"prop": "Due", "op": "lte", "value": "today"}], [{"prop": "Due", "dir": "asc"}])
        mk("Overdue", "list", [{"prop": "Status", "op": "is_not", "value": "Done"}, {"prop": "Due", "op": "before", "value": "today"}], [{"prop": "Due", "dir": "asc"}])
        mk("This week", "list", [{"prop": "Status", "op": "is_not", "value": "Done"}, {"prop": "Due", "op": "gte", "value": "today"}, {"prop": "Due", "op": "lte", "value": "+7d"}], [{"prop": "Due", "dir": "asc"}])
        mk("Done", "list", [{"prop": "Status", "op": "is", "value": "Done"}], [{"prop": "Due", "dir": "desc"}])
        due = propBy(db, "Due")
        mk("Calendar", "calendar", [], [], {"date": due.id})
        if added:
            db.updated = now()
            save()
    def ensureTasks():
        def find_p_10(p):
            return p.kind == "tasks" and not p.trashed
        db = Object.values(ws.pages).find(find_p_10)
        if db:
            ensureTaskViews(db)
            return db
        db = createDatabase({"title": "Tasks", "icon": "list-checks", "kind": "tasks", "properties": [{"name": "Name", "type": "title"}, {"name": "Status", "type": "status"}, {"name": "Due", "type": "date"}, {"name": "Priority", "type": "select", "options": [{"name": "Low", "color": "gray"}, {"name": "Medium", "color": "orange"}, {"name": "High", "color": "red"}]}, {"name": "Project", "type": "text"}, {"name": "Assignee", "type": "select"}, {"name": "Repeat", "type": "select", "options": [{"name": "Daily", "color": "blue"}, {"name": "Weekdays", "color": "blue"}, {"name": "Weekly", "color": "green"}, {"name": "Monthly", "color": "purple"}]}]})
        db.views[0].sorts = [{"prop": "Due", "dir": "asc"}]
        return db
    # ---------- files (anything the AI or you writes: .kd, .md, .csv, .json, .html, ...) ----------
    MIME = {"kd": "text/plain", "md": "text/markdown", "txt": "text/plain", "csv": "text/csv", "json": "application/json", "html": "text/html", "css": "text/css", "js": "text/javascript", "svg": "image/svg+xml", "xml": "application/xml", "yaml": "text/yaml", "yml": "text/yaml"}
    def extOf(n):
        return js("(/\\.([a-z0-9]+)$/i.exec(n) || [, ''])[1].toLowerCase()")
    def cleanName(n):
        return String(n or "untitled.txt").replace(regex(r'[\\:*?"<>|]', "g"), "-").replace(regex(r"^\/+", ""), "").replace(regex(r"\/{2,}", "g"), "/").slice(0, 160)
    def writeFile(name, content, opts):
        name = cleanName(name)
        opts = opts or {}
        def find_x_4(x):
            return x.name.toLowerCase() == name.toLowerCase()
        f = Object.values(ws.files).find(find_x_4)
        if f:
            f.content = f.content + String(content) if opts.append else String(content)
            f.updated = now()
            changed("file", f.id)
            return {"file": f, "created": False}
        n = {"id": uid("f"), "name": name, "mime": MIME[extOf(name)] or "text/plain", "content": String(content), "created": now(), "updated": now(), "by": opts.by or "you"}
        ws.files[n.id] = n
        changed("file", n.id)
        return {"file": n, "created": True}
    def findFile(ref):
        def find_f(f):
            return f.name.toLowerCase() == String(ref).toLowerCase()
        return ws.files[ref] or Object.values(ws.files).find(find_f) or None
    def listFiles():
        def compare_a_3(a, b):
            return a.name.localeCompare(b.name)
        return Object.values(ws.files).sort(compare_a_3)
    def deleteFile(ref):
        f = findFile(ref)
        if not f:
            return False
        del ws.files[f.id]
        changed("file", f.id)
        return True
    # ---------- workflows ----------
    def saveWorkflow(w):
        if not w.id:
            w.id = uid("w")
        w.created = w.created or now()
        w.runs = w.runs or []
        ws.workflows[w.id] = w
        changed("workflow", w.id)
        return w
    def workflows():
        def compare_a_4(a, b):
            return a.created - b.created
        return Object.values(ws.workflows).sort(compare_a_4)
    def deleteWorkflow(id):
        del ws.workflows[id]
        changed("workflow", id)
    # ---------- comments (shared notes on a page; @name mentions people and agents) ----------
    def addComment(o):
        if not ws.comments:
            ws.comments = {}
        p = get(o.page)
        if not p:
            raise Error("No page with id " + o.page)
        text = String(o.text or "").trim()
        if not text:
            raise Error("The comment is empty")
        def map_x_5(x):
            return x.slice(1).toLowerCase()
        c = {"id": uid("c"), "page": p.id, "text": text.slice(0, 4000), "by": o.by or ({"k": FB.actor.kind, "n": FB.actor.name} if FB.actor else {"k": "user", "n": "you"}), "at": now(), "resolved": False, "mentions": (text.match(regex(r"@[\w.-]+", "g")) or []).map(map_x_5)}
        ws.comments[c.id] = c
        changed("comment", p.id)
        return c
    def commentsOf(pageId):
        def keep_c(c):
            return c.page == pageId
        def compare_a_5(a, b):
            return a.at - b.at
        return Object.values(ws.comments or {}).filter(keep_c).sort(compare_a_5)
    def setComment(id, patch):
        c = ws.comments and ws.comments[id]
        if not c:
            return None
        Object.assign(c, patch)
        changed("comment", c.page)
        return c
    def deleteComment(id):
        c = ws.comments and ws.comments[id]
        if not c:
            return
        del ws.comments[id]
        changed("comment", c.page)
    # ---------- search ----------
    def search(q, limit):
        q = String(q or "").toLowerCase().trim()
        if not q:
            return []
        out = []
        for p in Object.values(ws.pages):
            if p.trashed:
                continue
            t = p.title.toLowerCase()
            score = 0
            snip = ""
            if t == q:
                score += 100
            elif t.startsWith(q):
                score += 60
            elif t.includes(q):
                score += 40
            const b = (p.body or "").toLowerCase()
            i = b.indexOf(q)
            if i >= 0:
                score += 10
                snip = p.body.slice(Math.max(0, i - 40), i + 80).replace(regex(r"\s+", "g"), " ")
            if p.type == "database":
                for r in p.rows:
                    rt = String(r.cells.title or "").toLowerCase()
                    if rt.includes(q) or (r.body or "").toLowerCase().includes(q):
                        out.push({"kind": "row", "db": p.id, "id": r.id, "title": rowTitle(p, r), "in": p.title, "score": 20})
            if score:
                out.push({"kind": p.type, "id": p.id, "title": p.title, "icon": p.icon, "snippet": snip, "score": score})
        for f in Object.values(ws.files):
            if f.name.toLowerCase().includes(q) or f.content.toLowerCase().includes(q):
                out.push({"kind": "file", "id": f.id, "title": f.name, "score": 15})
        def compare_a_6(a, b):
            return b.score - a.score
        return out.sort(compare_a_6).slice(0, limit or 30)
    # pages that point at this one with [[Title]]
    def backlinks(id):
        p = get(id)
        if not p:
            return []
        t = p.title.toLowerCase()
        def keep_x_3(x):
            return not x.trashed and x.id != id and (x.body or "").toLowerCase().includes("[[" + t + "]]")
        return Object.values(ws.pages).filter(keep_x_3)
    # ---------- AI undo: a snapshot before the AI changes anything ----------
    def snapshot():
        snap = JSON.stringify(ws)
        return snap.length
    def hasSnapshot():
        return not not snap
    def restoreSnapshot():
        if not snap:
            return False
        ws = JSON.parse(snap)
        snap = None
        flush()
        emit("restore")
        if FB.cloud and FB.cloud.dirty:
            FB.cloud.dirty()
        return True
    # ---------- import / export ----------
    def csvEscape(s):
        s = String("" if s == None else s)
        return "\"" + s.replace(regex(r'"', "g"), "\"\"") + "\"" if regex(r'[",\n\r]', "").test(s) else s
    def toCSV(db):
        def map_p(p):
            return csvEscape(p.name)
        head = db.props.map(map_p).join(",")
        def map_r(r):
            def map_p_2(p):
                return csvEscape(showCell(db, p, r))
            return db.props.map(map_p_2).join(",")
        lines = db.rows.map(map_r)
        return [head].concat(lines).join("\n") + "\n"
    def parseCSV(text):
        rows = []
        row = []
        cur = ""
        q = False
        cfor let i = 0; i < text.length; i += 1:
            c = text[i]
            if q:
                if c == "\"":
                    if text[i + 1] == "\"":
                        cur += "\""
                        i += 1
                    else:
                        q = False
                else:
                    cur += c
            elif c == "\"":
                q = True
            elif c == ",":
                row.push(cur)
                cur = ""
            elif c == "\n":
                row.push(cur)
                rows.push(row)
                row = []
                cur = ""
            elif c != "\r":
                cur += c
        if cur != "" or row.length:
            row.push(cur)
            rows.push(row)
        def keep_r_4(r):
            def any_x_2(x):
                return x != ""
            return r.some(any_x_2)
        return rows.filter(keep_r_4)
    # guesses property types from the values
    def fromCSV(title, text, parent):
        t = parseCSV(text)
        if not t.length:
            raise Error("That file is empty.")
        head = t[0]
        body = t.slice(1)
        def map_h(h, i):
            def map_r_2(r):
                return r[i]
            def keep_x_4(x):
                return x != "" and x != None
            vals = body.map(map_r_2).filter(keep_x_4)
            type = "text"
            def all_v(v):
                return regex(r"^-?[\d,.]+$", "").test(v)
            def all_v_2(v):
                return regex(r"^\d{4}-\d{2}-\d{2}", "").test(v)
            def all_v_3(v):
                return regex(r"^(true|false|yes|no)$", "i").test(v)
            def all_v_4(v):
                return v.length < 24
            if i == 0:
                type = "title"
            elif vals.length and vals.every(all_v):
                type = "number"
            elif vals.length and vals.every(all_v_2):
                type = "date"
            elif vals.length and vals.every(all_v_3):
                type = "checkbox"
            elif vals.length > 3 and Set(vals).size <= Math.max(3, vals.length / 3) and vals.every(all_v_4):
                type = "select"
            return {"name": h or "Column " + (i + 1), "type": type}
        props = head.map(map_h)
        db = createDatabase({"title": title, "properties": props, "parent": parent})
        def map_r_3(r):
            o = {}
            def each_p(p, i):
                o[p.name] = r[i]
            props.forEach(each_p)
            return o
        addRows(db.id, body.map(map_r_3))
        return db
    def exportWorkspace():
        return JSON.stringify({"flowbin": 1, "exported": Date().toISOString(), "workspace": ws})
    def importWorkspace(text, merge):
        d = JSON.parse(text)
        w = d.workspace or d
        if not w.pages:
            raise Error("That is not a Flowbin file.")
        if merge:
            Object.assign(ws.pages, w.pages)
            Object.assign(ws.files, w.files or {})
            Object.assign(ws.workflows, w.workflows or {})
        else:
            ws = Object.assign(blank(), w)
        flush()
        emit("restore")
        if FB.cloud and FB.cloud.dirty:
            FB.cloud.dirty()
        if FB.cloud and FB.cloud.dirty:
            FB.cloud.dirty()
    # signed-in people keep their workspace under their own key; the cloud sync swaps whole workspaces in here
    def useStorageKey(k):
        KEY = k
    def replaceWorkspace(w, keepChats):
        chats = ws.chats if keepChats and ws else []
        ws = Object.assign(blank(), w)
        ws.chats = chats or []
        ws.files = ws.files or {}
        ws.workflows = ws.workflows or {}
        ws.settings = ws.settings or {}
        clearTimeout(saveT)
        try:
            localStorage.setItem(KEY, JSON.stringify(ws))
        except Exception as e:
            emit("quota", e)
        emit("restore")
    def cloudCopy():
        return Object.assign({}, ws, {"chats": []})
    # AI chats stay on the device
    def reset():
        ws = blank()
        if FB.seed:
            FB.seed()
        flush()
        emit("restore")
        if FB.cloud and FB.cloud.dirty:
            FB.cloud.dirty()
    def subscribe_2(f):
        subs.add(f)
        def fn_2():
            return subs.delete(f)
        return fn_2
    def ws_2():
        return ws
    def attach_2(w):
        ws = w
        ws.comments = ws.comments or {}
        ws.files = ws.files or {}
        ws.workflows = ws.workflows or {}
        ws.settings = ws.settings or {}
        return ws
    def storage_key():
        return KEY
    def settings_2():
        return ws.settings
    def set_setting(k, v):
        ws.settings[k] = v
        changed("settings")
    Object.assign(FB, {"load": load, "flush": flush, "subscribe": subscribe_2, "emit": emit, "changed": changed, "ws": ws_2, "uid": uid, "now": now, "clone": clone, "iso": iso, "today": today, "parseDate": parseDate, "PROP_TYPES": PROP_TYPES, "COLORS": COLORS, "pages": pages, "get": get, "live": live, "children": children, "createPage": createPage, "updatePage": updatePage, "movePage": movePage, "trashPage": trashPage, "restorePage": restorePage, "deleteForever": deleteForever, "emptyTrash": emptyTrash, "duplicate": duplicate, "pathOf": pathOf, "descendants": descendants, "createDatabase": createDatabase, "findDb": findDb, "findPage": findPage, "propBy": propBy, "addProp": addProp, "removeProp": removeProp, "coerce": coerce, "addRows": addRows, "updateRow": updateRow, "deleteRows": deleteRows, "rowTitle": rowTitle, "show": show, "showCell": showCell, "cellVal0": cv, "rowToObject": rowToObject, "query": query, "match": match, "ensureTasks": ensureTasks, "normProp": normProp, "writeFile": writeFile, "findFile": findFile, "listFiles": listFiles, "deleteFile": deleteFile, "extOf": extOf, "cleanName": cleanName, "saveWorkflow": saveWorkflow, "workflows": workflows, "deleteWorkflow": deleteWorkflow, "search": search, "backlinks": backlinks, "snapshot": snapshot, "hasSnapshot": hasSnapshot, "restoreSnapshot": restoreSnapshot, "addComment": addComment, "commentsOf": commentsOf, "setComment": setComment, "deleteComment": deleteComment, "attach": attach_2, "actor": None, "useStorageKey": useStorageKey, "replaceWorkspace": replaceWorkspace, "cloudCopy": cloudCopy, "storageKey": storage_key, "toCSV": toCSV, "parseCSV": parseCSV, "fromCSV": fromCSV, "exportWorkspace": exportWorkspace, "importWorkspace": importWorkspace, "reset": reset, "settings": settings_2, "setSetting": set_setting})
fn_root_8fnb(window if typeof(window) != "undefined" else globalThis)
