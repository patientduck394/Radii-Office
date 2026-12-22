# radix: js
# Flowbin entities (Unlicense / CC0): a workspace is a set of small items (a page, a database row, a file, a workflow, a comment...) so that
# people and agents can change DIFFERENT items at the same time without ever colliding, and the same item can be merged field by field.
# This file is shared by the app and by the Flowbin Cloud server (which lets outside agents use the same tools).
def _cboz79_1(root):
    js("'use strict'")
    FB = root.Flowbin
    js(r"""const E = FB.entities = {};""")
    declare E
    # stable text for comparing and hashing (keys sorted)
    @arrow
    def _cboz79_5(v):
        @arrow
        def _cboz79_7(k, x):
            @arrow
            def _cboz79_8(o, key):
                o[key] = x[key]
                return o
            return Object.keys(x).sort().reduce(_cboz79_8, {}) if ((x and ((typeof(x)) == "object")) and (not Array.isArray(x))) else x
        return JSON.stringify(v, _cboz79_7)
    stable = _cboz79_5
    E.stable = stable
    @arrow
    def _cboz79_9(s):
        a = 0xdeadbeef
        b = 0x41c6ce57
        cfor let i = 0; i < s.length; i += 1:
            const c = s.charCodeAt(i)
            a = Math.imul(a ^ c, 2654435761)
            b = Math.imul(b ^ c, 1597334677)
        js(r"""a = Math.imul(a ^ (a >>> 16), 2246822507) ^ Math.imul(b ^ (b >>> 13), 3266489909);""")
        js(r"""b = Math.imul(b ^ (b >>> 16), 2246822507) ^ Math.imul(a ^ (a >>> 13), 3266489909);""")
        js(r"""return (4294967296 * (2097151 & b) + (a >>> 0)).toString(36);""")
    E.hash = _cboz79_9
    # ws -> Map(key -> { kind, json })  (json is a stable string)
    def _cboz79_10(ws):
        out = new Map()
        for p in Object.values(ws.pages or {}):
            js(r"""const { rows, ...rest } = p;""")
            declare rows, rest
            out.set("p:" + p.id, {"kind": "p", "json": stable(rest)})
            if p.type == "database":
                (rows or []).forEach(lambda r, i: out.set((("r:" + p.id) + ":") + r.id, {"kind": "r", "json": stable(Object.assign({}, r, {"db": p.id, "pos": i}))}))
        for f in Object.values(ws.files or {}):
            out.set("f:" + f.id, {"kind": "f", "json": stable(f)})
        for w in Object.values(ws.workflows or {}):
            js(r"""const { runs, nextRun, lastRun, ...rest } = w;""")
            declare runs, nextRun, lastRun, rest
            out.set("w:" + w.id, {"kind": "w", "json": stable(rest)})
        for c in Object.values(ws.comments or {}):
            out.set("c:" + c.id, {"kind": "c", "json": stable(c)})
        out.set("s:settings", {"kind": "s", "json": stable(ws.settings or {})})
        return out
    E.explode = _cboz79_10
    # entities -> ws (the other direction); entities: iterable of { key, kind, data }
    def _cboz79_11(ents, keep):
        ws = {"v": 1, "pages": {}, "files": {}, "workflows": {}, "comments": {}, "chats": (keep and keep.chats) or [], "settings": {}, "created": Date.now()}
        rows = []
        for e in ents:
            if e.data == None:
                continue
            const d = JSON.parse(e.data) if ((typeof(e.data)) == "string") else e.data
            if e.kind == "p":
                ws.pages[d.id] = d
                if d.type == "database":
                    d.rows = d.rows or []
            elif e.kind == "r":
                rows.push(d)
            elif e.kind == "f":
                ws.files[d.id] = d
            elif e.kind == "w":
                d.runs = ((keep and keep.runs) and keep.runs[d.id]) or []
                ws.workflows[d.id] = d
            elif e.kind == "c":
                ws.comments[d.id] = d
            elif e.kind == "s":
                ws.settings = d
        rows.sort(lambda a, b: (a.pos or 0) - (b.pos or 0))
        for r in rows:
            const db = ws.pages[r.db]
            if db:
                js(r"""const { db: _d, pos: _p, ...row } = r;""")
                declare _d, _p, row
                db.rows.push(row)
        return ws
    E.implode = _cboz79_11
    # puts ONE entity into a live workspace (null data = remove it)
    def _cboz79_12(ws, key, kind, data):
        d = None if (data == None) else (JSON.parse(data) if ((typeof(data)) == "string") else data)
        id = key.split(":")[1]
        if kind == "p":
            if not d:
                del ws.pages[id]
                return
            const old = ws.pages[id]
            if d.type == "database":
                d.rows = old.rows if (old and old.rows) else []
            ws.pages[id] = d
        elif kind == "r":
            js(r"""const [, dbId, rowId] = key.split(':');""")
            declare dbId, rowId
            const db = ws.pages[dbId]
            if not db:
                return
            db.rows = db.rows or []
            const i = db.rows.findIndex(lambda r: r.id == rowId)
            if not d:
                if i >= 0:
                    db.rows.splice(i, 1)
                return
            js(r"""const { db: _d, pos, ...row } = d;""")
            declare _d, pos, row
            if i >= 0:
                db.rows[i] = row
            else:
                db.rows.splice(Math.min(db.rows.length if (pos == None) else pos, db.rows.length), 0, row)
        elif kind == "f":
            if d:
                ws.files[id] = d
            else:
                del ws.files[id]
        elif kind == "w":
            if not d:
                del ws.workflows[id]
                return
            d.runs = (ws.workflows[id] and ws.workflows[id].runs) or []
            ws.workflows[id] = d
        elif kind == "c":
            ws.comments = ws.comments or {}
            if d:
                ws.comments[id] = d
            else:
                del ws.comments[id]
        elif kind == "s":
            ws.settings = d or {}
    E.applyOne = _cboz79_12
    # ---------- merging ----------
    # line based three-way merge: edits to different lines both survive; the same line edited both ways keeps BOTH versions
    def lcs(a, b):
        # indices of matching lines, as pairs
        n = a.length
        m = b.length
        if (n * m) > 2.5e6:
            return None
        dp = Array.from({"length": n + 1}, lambda: new Uint16Array(m + 1))
        cfor let i = n - 1; i >= 0; i -= 1:
            cfor let j = m - 1; j >= 0; j -= 1:
                dp[i][j] = (dp[i + 1][j + 1] + 1) if (a[i] == b[j]) else Math.max(dp[i + 1][j], dp[i][j + 1])
        pairs = []
        let i = 0
        let j = 0
        while (i < n) and (j < m):
            if a[i] == b[j]:
                pairs.push([i, j])
                i += 1
                j += 1
            elif dp[i + 1][j] >= dp[i][j + 1]:
                i += 1
            else:
                j += 1
        return pairs
    E.lcs = lcs
    def _cboz79_13(base, mine, theirs):
        if mine == theirs:
            return mine
        if base == mine:
            return theirs
        if base == theirs:
            return mine
        B = String(base or "").split("\n")
        M = mine.split("\n")
        T = theirs.split("\n")
        pm = lcs(B, M)
        pt = lcs(B, T)
        if (not pm) or (not pt):
            return (theirs + "\n\n") + mine
        js(r"""const mapM = new Map(pm.map(([i, j]) => [i, j])), mapT = new Map(pt.map(([i, j]) => [i, j]));""")
        declare mapM, mapT
        # anchors: base lines that survived unchanged on both sides
        anchors = []
        cfor let i = 0; i < B.length; i += 1:
            if mapM.has(i) and mapT.has(i):
                anchors.push([i, mapM.get(i), mapT.get(i)])
        out = []
        bi = 0
        mi = 0
        ti = 0
        @arrow
        def _cboz79_14(b0, b1, m0, m1, t0, t1):
            # one stretch between anchors
            bs = B.slice(b0, b1).join("\n")
            ms = M.slice(m0, m1).join("\n")
            ts = T.slice(t0, t1).join("\n")
            if ms == ts:
                out.push(*M.slice(m0, m1))
            elif bs == ms:
                out.push(*T.slice(t0, t1))
            elif bs == ts:
                out.push(*M.slice(m0, m1))
            else:
                out.push(*T.slice(t0, t1))
                out.push(*M.slice(m0, m1))
        chunk = _cboz79_14
        for ab, am, at in anchors:
            chunk(bi, ab, mi, am, ti, at)
            out.push(B[ab])
            bi = ab + 1
            mi = am + 1
            ti = at + 1
        chunk(bi, B.length, mi, M.length, ti, T.length)
        return out.join("\n")
    E.merge3 = _cboz79_13
    same = lambda a, b: stable(a) == stable(b)
    # merges two versions of one item, given what both started from (base may be null). Returns the merged item (or null when it should be gone).
    def _cboz79_15(kind, base, mine, theirs):
        if (mine == None) and (theirs == None):
            return None
        if theirs == None:
            return mine
        # they deleted it but I changed it: it stays
        if mine == None:
            return theirs
        # I deleted it but they changed it: keep their version
        out = {}
        keys = new Set([*Object.keys(mine), *Object.keys(theirs)])
        b = base or {}
        for k in keys:
            const m = mine[k]
            const t = theirs[k]
            const o = b[k]
            if same(m, t):
                out[k] = m
                continue
            if base and same(m, o):
                out[k] = t
                continue
            # only they changed it
            if base and same(t, o):
                out[k] = m
                continue
            # only I changed it
            if (((typeof(m)) == "string") and ((typeof(t)) == "string")) and (((k == "body") or (k == "content")) or (k == "text")):
                out[k] = E.merge3(o if ((typeof(o)) == "string") else "", m, t)
                continue
            if ((k == "cells") and m) and t:
                out.cells = {}
                for c in new Set([*Object.keys(m), *Object.keys(t)]):
                    const mc = m[c]
                    const tc = t[c]
                    const oc = (o or {})[c]
                    out.cells[c] = mc if same(mc, tc) else (tc if (base and same(mc, oc)) else (mc if (base and same(tc, oc)) else mc))
                continue
            if k == "updated":
                out[k] = Math.max(m or 0, t or 0)
                continue
            out[k] = t if (m == undefined) else m
            # both changed the same thing: the person pushing wins
        return out
    E.mergeItem = _cboz79_15
_cboz79_1(window if ((typeof(window)) != "undefined") else globalThis)
