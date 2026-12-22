# radix: js
# Imbuer, extras from the GitHub issues (part 2): one "data range" (dr) per sheet (#5, #14, #16).
# s.dr = { h: header row, f: footer row or 0, cols: { columnIndex: { name, type } }, table: true/false }
# - header, footer and last work as numbers in formulas (A@(last)), dr / dr.C / dr.3 / dr.alias / sheet.dr.alias point at the data under the header
# - header arrows: sort (a view first, then make it permanent), filter, alias, type
# - Form view shows one row at a time.
def _cbcm40_1():
    js("'use strict'")
    js(r"""const X = (window.ImbuerXL = window.ImbuerXL || {});""")
    declare X
    FE = window.FormulaEngine
    L = lambda i: FE.indexToCol(i)
    # ---------- the range ----------
    @arrow
    def _cbcm40_2(s):
        s = s or sh()
        if not s.dr:
            return None
        h = s.dr.h or 1
        c0 = 0
        c1 = -1
        cfor let c = 0; c < s.cols; c += 1:
            if (s.data[L(c) + h] != undefined) and (s.data[L(c) + h] != ""):
                c1 = c
            elif (c1 >= 0) and (c > (c1 + 1)):
                break
        if c1 < 0:
            c1 = Math.max(0, usedBounds(s).c1)
        last = h
        for k in Object.keys(s.data):
            if s.data[k] == "":
                continue
            const p = rcOf(k)
            if (((p.c >= c0) and (p.c <= c1)) and (p.r > last)) and ((not s.dr.f) or (p.r < s.dr.f)):
                last = p.r
        return {"h": h, "f": s.dr.f or 0, "c0": c0, "c1": c1, "last": last, "first": h + 1}
    X.dr = _cbcm40_2
    colRef = lambda d, c: (((L(c) + d.first) + ":") + L(c)) + d.last
    def drTranslate(f, s, sheets):
        if (((typeof(f)) != "string") or (f[0] != "=")) or (not regex("header|footer|last|\\bdr\\b", "i").test(f)):
            return f
        @arrow
        def _cbcm40_3(part, i):
            if i % 2:
                return part
            find = lambda nm: book.sheets.find(lambda x: x.name.toLowerCase() == nm.toLowerCase())
            @arrow
            def _cbcm40_4(t, key):
                # dr.3, dr.C or a column alias
                const d = X.dr(t)
                if not d:
                    return None
                if regex("^\\d+$", "").test(key):
                    const c = (d.c0 + (+key)) - 1
                    return c if (c <= d.c1) else None
                for k in Object.keys(t.dr.cols or {}):
                    if (t.dr.cols[k].name or "").toLowerCase() == key.toLowerCase():
                        return +k
                if regex("^[A-Za-z]{1,3}$", "").test(key):
                    const c = FE.colToIndex(key.toUpperCase())
                    return c if ((c >= d.c0) and (c <= d.c1)) else None
                return None
            colOf = _cbcm40_4
            @arrow
            def _cbcm40_5(m, sn, key):
                t = find(sn) if sn else s
                if (not t) or (not t.dr):
                    return m
                const d = X.dr(t)
                pre = (t.name + "!") if sn else ""
                if not key:
                    return ((((pre + L(d.c0)) + d.first) + ":") + L(d.c1)) + d.last
                c = colOf(t, key)
                return "#REF!" if (c == None) else (pre + colRef(d, c))
            part = part.replace(regex("(?:\\b([A-Za-z_][A-Za-z0-9_]*)\\.)?\\bdr(?:\\.([A-Za-z0-9_]+))?(?![\\w(])", "g"), _cbcm40_5)
            if s.dr:
                const d = X.dr(s)
                part = part.replace(regex("\\b(header|footer|last)\\b(?!\\s*\\()", "gi"), lambda m, w: String(d.h if (w.toLowerCase() == "header") else ((d.f or "#REF!") if (w.toLowerCase() == "footer") else d.last)))
            return part
        return f.split(regex("(\"(?:[^\"]|\"\")*\")", "")).map(_cbcm40_3).join("")
    orig = FE.evaluateWorkbook
    def _cbcm40_6(sheets):
        @arrow
        def _cbcm40_7(s, si):
            real = book.sheets[si]
            if not real:
                return s
            data = s.data
            ch = False
            for id in Object.keys(s.data):
                const v = s.data[id]
                if (((typeof(v)) == "string") and (v[0] == "=")) and regex("header|footer|last|\\bdr\\b", "i").test(v):
                    const t = drTranslate(v, real)
                    if t != v:
                        if not ch:
                            data = Object.assign({}, s.data)
                            ch = True
                        data[id] = t
            return Object.assign({}, s, {"data": data}) if ch else s
        fixed = sheets.map(_cbcm40_7)
        return orig.call(this, fixed)
    FE.evaluateWorkbook = _cbcm40_6
    # ---------- setting it up ----------
    @arrow
    async def _cbcm40_8():
        s = sh()
        cur = s.dr or {"h": sel.act.r, "f": 0, "cols": {}, "table": True}
        d = X.dr(s) if s.dr else None
        ncols = d.c1 if d else Math.max(0, usedBounds(s).c1)
        rows = ""
        cfor let c = 0; c <= ncols; c += 1:
            const k = (cur.cols or {})[c] or {}
            rows += ("<tr><td>" + String(L(c)) + "</td><td><input class=\"dlg-input\" data-a=\"" + String(c) + "\" value=\"" + String(escapeHtml(k.name or "")) + "\" placeholder=\"name\"></td><td><select data-t=\"" + String(c) + "\">" + String(["", "text", "number", "date", "yes/no"].map(lambda t: ("<option value=\"" + String(t) + "\"" + String(" selected" if (t == (k.type or "")) else "") + ">" + String(t or "any") + "</option>")).join("")) + "</select></td></tr>")
        r = await openDialog({"title": "Data Range", "width": 460, "body": ("<label class=\"dlg-field\"><span>Header row</span><input class=\"dlg-input\" id=\"dr-h\" value=\"" + String(cur.h) + "\"></label><label class=\"dlg-field\"><span>Footer row (optional, 0 for none)</span><input class=\"dlg-input\" id=\"dr-f\" value=\"" + String(cur.f or 0) + "\"></label><label class=\"dlg-field\"><span><input type=\"checkbox\" id=\"dr-t\"" + String(" checked" if (cur.table != False) else "") + "> Table look for the header</span></label><p class=\"dlg-hint\">Give columns a name so you can write <b>dr.price</b> or <b>sheet.dr.price</b>. In formulas, <b>header</b>, <b>footer</b> and <b>last</b> are row numbers.</p><table class=\"dr-cols\">" + String(rows) + "</table><label class=\"dlg-field\"><span><input type=\"checkbox\" id=\"dr-off\"> Remove the data range from this sheet</span></label>"), "buttons": [{"label": "Save", "value": "ok", "primary": True}, {"label": "Cancel", "value": None}]})
        if r.value != "ok":
            return
        el = r.el
        @arrow
        def _cbcm40_9():
            if el.querySelector("#dr-off").checked:
                del s.dr
                return
            cols = {}
            @arrow
            def _cbcm40_10(i):
                const c = +i.dataset.a
                t = el.querySelector(f"[data-t=\"{c}\"]").value
                if i.value.trim() or t:
                    cols[c] = {"name": i.value.trim().replace(regex("\\s+", "g"), "_"), "type": t}
            el.querySelectorAll("[data-a]").forEach(_cbcm40_10)
            s.dr = {"h": Math.max(1, (+el.querySelector("#dr-h").value) | 0), "f": Math.max(0, (+el.querySelector("#dr-f").value) | 0), "cols": cols, "table": el.querySelector("#dr-t").checked}
            if s.dr.table:
                const dd = X.dr(s)
                cfor let c = dd.c0; c <= dd.c1; c += 1:
                    const id = L(c) + s.dr.h
                    s.styles[id] = Object.assign({}, s.styles[id], {"bold": True, "bg": "#e0f2fe"})
        change(_cbcm40_9, {"rebuild": True})
        toast("Data range saved!" if s.dr else "Data range removed!")
        X.paint()
    X.drDialog = _cbcm40_8
    # ---------- header arrows ----------
    layer = None
    @arrow
    def _cbcm40_11():
        if layer:
            layer.remove()
        layer = None
        s = sh()
        d = s.dr and X.dr(s)
        host = document.getElementById("grid-inner")
        if (not d) or (not host):
            return
        layer = document.createElement("div")
        layer.id = "dr-layer"
        layer.style.cssText = "position:absolute;left:0;top:0;pointer-events:none;z-index:6"
        cfor let c = d.c0; c <= d.c1; c += 1:
            let rc
            try:
                rc = cellRect(d.h, c)
            except Exception as e:
                continue
            const b = document.createElement("button")
            b.className = "dr-arrow"
            b.textContent = "▾"
            b.title = "Column menu"
            b.style.cssText = f"left:{(rc.x + rc.w) - 18}px;top:{rc.y + 2}px"
            b.addEventListener("mousedown", lambda e: e.stopPropagation())
            @arrow
            def _cbcm40_12(e):
                e.stopPropagation()
                X.headMenu(c, b)
            b.addEventListener("click", _cbcm40_12)
            layer.appendChild(b)
        host.appendChild(layer)
    X.paint = _cbcm40_11
    @arrow
    def _cbcm40_13(c, anchor):
        s = sh()
        d = X.dr(s)
        k = (s.dr.cols or {})[c] or {}
        @arrow
        async def _cbcm40_14():
            v = await promptDialog("Column name", "Name for column " + L(c), k.name or "")
            if v is null:
                return
            @arrow
            def _cbcm40_15():
                s.dr.cols = s.dr.cols or {}
                s.dr.cols[c] = Object.assign({}, s.dr.cols[c], {"name": v.trim().replace(regex("\\s+", "g"), "_")})
            change(_cbcm40_15)
        @arrow
        async def _cbcm40_16():
            v = await promptDialog("Data type", "text, number, date or yes/no (empty for any)", k.type or "")
            if v is null:
                return
            @arrow
            def _cbcm40_17():
                s.dr.cols = s.dr.cols or {}
                s.dr.cols[c] = Object.assign({}, s.dr.cols[c], {"type": v.trim().toLowerCase()})
            change(_cbcm40_17)
        items = [{"header": (k.name or L(c)) + ((" · " + k.type) if k.type else "")}, {"label": "Sort A to Z (view)", "icon": "sortAsc", "run": lambda: X.sortView(c, 1)}, {"label": "Sort Z to A (view)", "icon": "sortDesc", "run": lambda: X.sortView(c, -1)}, {"label": "Filter…", "icon": "funnel", "run": lambda: X.filterCol(c)}, {"label": "Show all rows", "icon": "eye", "run": lambda: X.showAll()}, {"sep": True}, {"label": "Rename column (alias)…", "icon": "pencil", "run": _cbcm40_14}, {"label": "Data type…", "icon": "table", "run": _cbcm40_16}, {"label": "Form view…", "icon": "table", "run": lambda: X.form()}]
        openMenu(anchor, items, {})
    X.headMenu = _cbcm40_13
    @arrow
    def _cbcm40_18(s, d):
        a = []
        cfor let r = d.first; r <= d.last; r += 1:
            a.push(r)
        return a
    rowsOf = _cbcm40_18
    @arrow
    def _cbcm40_19(a, b):
        na = +a
        nb = +b
        if (((a != "") and (b != "")) and (not isNaN(na))) and (not isNaN(nb)):
            return na - nb
        return String(a).localeCompare(String(b), undefined, {"numeric": True})
    cmpVals = _cbcm40_19
    # sorting is a view first: the old order is kept so you can go back, or press "Make permanent"
    pending = None
    @arrow
    def _cbcm40_20(c, dir):
        s = sh()
        d = X.dr(s)
        rs = rowsOf(s, d)
        if rs.length < 2:
            return
        @arrow
        def _cbcm40_21(r):
            o = {}
            cfor let cc = d.c0; cc <= d.c1; cc += 1:
                const id = L(cc) + r
                o[cc] = {"v": s.data[id], "st": s.styles[id]}
            return o
        snap = rs.map(_cbcm40_21)
        if (not pending) or (pending.sheet != s.id):
            pending = {"sheet": s.id, "before": snap, "d": d}
        @arrow
        def _cbcm40_22(r):
            v = s.data[L(c) + r]
            return "" if (v == undefined) else (calc.values[book.active][L(c) + r] if ((calc and calc.values[book.active]) and (calc.values[book.active][L(c) + r] != undefined)) else v)
        idx = rs.map(lambda _, i: i)
        vals = rs.map(_cbcm40_22)
        idx.sort(lambda a, b: (dir * cmpVals(vals[a], vals[b])) or (a - b))
        @arrow
        def _cbcm40_23():
            @arrow
            def _cbcm40_24(r, i):
                cfor let cc = d.c0; cc <= d.c1; cc += 1:
                    const id = L(cc) + r
                    const src = snap[idx[i]][cc]
                    if src.v == undefined:
                        del s.data[id]
                    else:
                        s.data[id] = src.v
                    if src.st:
                        s.styles[id] = src.st
                    else:
                        del s.styles[id]
            rs.forEach(_cbcm40_24)
        change(_cbcm40_23, {"rebuild": True})
        showBar()
    X.sortView = _cbcm40_20
    def showBar():
        bar = document.getElementById("dr-bar")
        if bar:
            bar.remove()
        if not pending:
            return
        bar = document.createElement("div")
        bar.id = "dr-bar"
        bar.innerHTML = "<span>Sorted view</span><button data-a=\"keep\">Make permanent</button><button data-a=\"undo\">Back to the old order</button>"
        @arrow
        def _cbcm40_25(e):
            a = e.target.dataset and e.target.dataset.a
            if not a:
                return
            if a == "undo":
                const s = sh()
                const p = pending
                @arrow
                def _cbcm40_26():
                    cfor let i = 0; i < p.before.length; i += 1:
                        cfor let cc = p.d.c0; cc <= p.d.c1; cc += 1:
                            const id = L(cc) + (p.d.first + i)
                            const src = p.before[i][cc]
                            if src.v == undefined:
                                del s.data[id]
                            else:
                                s.data[id] = src.v
                            if src.st:
                                s.styles[id] = src.st
                            else:
                                del s.styles[id]
                change(_cbcm40_26, {"rebuild": True})
            pending = None
            bar.remove()
            if a == "keep":
                toast("The new order is permanent!")
        bar.addEventListener("click", _cbcm40_25)
        document.body.appendChild(bar)
    @arrow
    async def _cbcm40_27(c):
        s = sh()
        d = X.dr(s)
        v = await promptDialog("Filter", ("Show only rows where " + L(c)) + " contains…", "")
        if v is null:
            return
        q = v.toLowerCase()
        @arrow
        def _cbcm40_28():
            for r in rowsOf(s, d):
                const t = String("" if (s.data[L(c) + r] == undefined) else s.data[L(c) + r]).toLowerCase()
                if q and (not t.includes(q)):
                    s.hiddenRows[r] = 1
                else:
                    del s.hiddenRows[r]
        change(_cbcm40_28, {"rebuild": True})
        toast("Filtered! Use \"Show all rows\" to bring everything back!" if q else "All rows are showing!")
    X.filterCol = _cbcm40_27
    @arrow
    def _cbcm40_29():
        s = sh()
        d = X.dr(s)
        @arrow
        def _cbcm40_30():
            for r in rowsOf(s, d):
                del s.hiddenRows[r]
        change(_cbcm40_30, {"rebuild": True})
    X.showAll = _cbcm40_29
    # ---------- form view: one row at a time ----------
    @arrow
    async def _cbcm40_31():
        s = sh()
        d = X.dr(s)
        if not d:
            toast("Set up a data range first!")
            return
        r = Math.min(Math.max(sel.act.r, d.first), d.last)
        @arrow
        def _cbcm40_32(el):
            dd = X.dr(s)
            h = ""
            cfor let c = dd.c0; c <= dd.c1; c += 1:
                const k = (s.dr.cols or {})[c] or {}
                const id = L(c) + r
                const raw = "" if (s.data[id] == undefined) else s.data[id]
                h += ("<label class=\"dlg-field\"><span>" + String(escapeHtml(String((s.data[L(c) + dd.h] or k.name) or L(c)))) + String(((" (" + k.type) + ")") if k.type else "") + "</span><input class=\"dlg-input\" data-c=\"" + String(c) + "\" value=\"" + String(escapeHtml(String(raw))) + "\"></label>")
            el.querySelector(".fv-body").innerHTML = h
            el.querySelector(".fv-n").textContent = (("Row " + ((r - dd.first) + 1)) + " of ") + ((dd.last - dd.first) + 1)
        draw = _cbcm40_32
        @arrow
        def _cbcm40_35(el):
            @arrow
            def _cbcm40_36():
                @arrow
                def _cbcm40_37(i):
                    id = L(+i.dataset.c) + r
                    if i.value == "":
                        del s.data[id]
                    else:
                        s.data[id] = i.value
                el.querySelectorAll("[data-c]").forEach(_cbcm40_37)
            return change(_cbcm40_36)
        save = _cbcm40_35
        @arrow
        def _cbcm40_38(el):
            draw(el)
            @arrow
            def _cbcm40_39(e):
                n = e.target.dataset and e.target.dataset.n
                if not n:
                    return
                save(el)
                dd = X.dr(s)
                if n == "new":
                    r = dd.last + 1
                else:
                    r = Math.min(Math.max(r + (+n), dd.first), dd.last)
                draw(el)
            el.addEventListener("click", _cbcm40_39)
        @arrow
        def _cbcm40_40(el):
            save(el)
        await openDialog({"title": "Form view", "width": 440, "body": "<div class=\"fv-nav\"><button class=\"dlg-btn\" data-n=\"-1\">◀</button> <b class=\"fv-n\"></b> <button class=\"dlg-btn\" data-n=\"1\">▶</button> <button class=\"dlg-btn\" data-n=\"new\">+ New row</button></div><div class=\"fv-body\"></div>", "buttons": [{"label": "Done", "value": "ok", "primary": True}], "onOpen": _cbcm40_38, "validate": _cbcm40_40})
        if (typeof(recalc)) == "function":
            recalc()
            renderAll(True)
    X.form = _cbcm40_31
    rA = window.renderAll
    if (typeof(rA)) == "function":
        def _cbcm40_41():
            o = rA.apply(this, arguments)
            try:
                X.paint()
            except Exception as e:
                pass
            return o
        window.renderAll = _cbcm40_41
    @arrow
    def _cbcm40_42():
        try:
            X.paint()
        except Exception as e:
            pass
    setTimeout(_cbcm40_42, 800)
_cbcm40_1()
