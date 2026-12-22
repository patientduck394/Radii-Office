# radix: js
# Imbuer, extras from the GitHub issues (part 2): one "data range" (dr) per sheet (#5, #14, #16).
# s.dr = { h: header row, f: footer row or 0, cols: { columnIndex: { name, type } }, table: true/false }
# - header, footer and last work as numbers in formulas (A@(last)), dr / dr.C / dr.3 / dr.alias / sheet.dr.alias point at the data under the header
# - header arrows: sort (a view first, then make it permanent), filter, alias, type
# - Form view shows one row at a time.
def fn_cm40():
    use strict
    X = (window.ImbuerXL := window.ImbuerXL or {})
    FE = window.FormulaEngine
    def L(i):
        return FE.indexToCol(i)
    # ---------- the range ----------
    def dr_2(s):
        s = s or sh()
        if not s.dr:
            return None
        h = s.dr.h or 1
        c0 = 0
        c1 = -1
        cfor let c = 0; c < s.cols; c += 1:
            if s.data[L(c) + h] != undefined and s.data[L(c) + h] != "":
                c1 = c
            elif c1 >= 0 and c > c1 + 1:
                break
        if c1 < 0:
            c1 = Math.max(0, usedBounds(s).c1)
        last = h
        for k in Object.keys(s.data):
            if s.data[k] == "":
                continue
            p = rcOf(k)
            if p.c >= c0 and p.c <= c1 and p.r > last and (not s.dr.f or p.r < s.dr.f):
                last = p.r
        return {"h": h, "f": s.dr.f or 0, "c0": c0, "c1": c1, "last": last, "first": h + 1}
    X.dr = dr_2
    def colRef(d, c):
        return L(c) + d.first + ":" + L(c) + d.last
    def drTranslate(f, s, sheets):
        if typeof(f) != "string" or f[0] != "=" or not regex(r"header|footer|last|\bdr\b", "i").test(f):
            return f
        def map_part(part, i):
            if i % 2:
                return part
            def find(nm):
                def find_x(x):
                    return x.name.toLowerCase() == nm.toLowerCase()
                return book.sheets.find(find_x)
            def colOf(t, key):
                # dr.3, dr.C or a column alias
                const d = X.dr(t)
                if not d:
                    return None
                if regex(r"^\d+$", "").test(key):
                    const c = d.c0 + +key - 1
                    return c if c <= d.c1 else None
                for k in Object.keys(t.dr.cols or {}):
                    if (t.dr.cols[k].name or "").toLowerCase() == key.toLowerCase():
                        return +k
                if regex(r"^[A-Za-z]{1,3}$", "").test(key):
                    const c = FE.colToIndex(key.toUpperCase())
                    return c if c >= d.c0 and c <= d.c1 else None
                return None
            def replace_m(m, sn, key):
                t = find(sn) if sn else s
                if not t or not t.dr:
                    return m
                const d = X.dr(t)
                pre = t.name + "!" if sn else ""
                if not key:
                    return pre + L(d.c0) + d.first + ":" + L(d.c1) + d.last
                c = colOf(t, key)
                return "#REF!" if c == None else pre + colRef(d, c)
            part = part.replace(regex(r"(?:\b([A-Za-z_][A-Za-z0-9_]*)\.)?\bdr(?:\.([A-Za-z0-9_]+))?(?![\w(])", "g"), replace_m)
            if s.dr:
                d = X.dr(s)
                def replace_m_2(m, w):
                    return String(d.h if w.toLowerCase() == "header" else (d.f or "#REF!" if w.toLowerCase() == "footer" else d.last))
                part = part.replace(regex(r"\b(header|footer|last)\b(?!\s*\()", "gi"), replace_m_2)
            return part
        return f.split(regex(r'("(?:[^"]|"")*")', "")).map(map_part).join("")
    orig = FE.evaluateWorkbook
    @function
    def evaluate_workbook(sheets):
        def map_s(s, si):
            real = book.sheets[si]
            if not real:
                return s
            data = s.data
            ch = False
            for id in Object.keys(s.data):
                v = s.data[id]
                if typeof(v) == "string" and v[0] == "=" and regex(r"header|footer|last|\bdr\b", "i").test(v):
                    t = drTranslate(v, real)
                    if t != v:
                        if not ch:
                            data = Object.assign({}, s.data)
                            ch = True
                        data[id] = t
            return Object.assign({}, s, {"data": data}) if ch else s
        fixed = sheets.map(map_s)
        return orig.call(this, fixed)
    FE.evaluateWorkbook = evaluate_workbook
    # ---------- setting it up ----------
    async def dr_dialog():
        s = sh()
        cur = s.dr or {"h": sel.act.r, "f": 0, "cols": {}, "table": True}
        d = X.dr(s) if s.dr else None
        ncols = d.c1 if d else Math.max(0, usedBounds(s).c1)
        rows = ""
        cfor let c = 0; c <= ncols; c += 1:
            const k = (cur.cols or {})[c] or {}
            def map_t(t):
                return ("<option value=\"" + String(t) + "\"" + String(" selected" if t == (k.type or "") else "") + ">" + String(t or "any") + "</option>")
            rows += ("<tr><td>" + String(L(c)) + "</td><td><input class=\"dlg-input\" data-a=\"" + String(c) + "\" value=\"" + String(escapeHtml(k.name or "")) + "\" placeholder=\"name\"></td><td><select data-t=\"" + String(c) + "\">" + String(["", "text", "number", "date", "yes/no"].map(map_t).join("")) + "</select></td></tr>")
        r = await openDialog({"title": "Data Range", "width": 460, "body": ("<label class=\"dlg-field\"><span>Header row</span><input class=\"dlg-input\" id=\"dr-h\" value=\"" + String(cur.h) + "\"></label><label class=\"dlg-field\"><span>Footer row (optional, 0 for none)</span><input class=\"dlg-input\" id=\"dr-f\" value=\"" + String(cur.f or 0) + "\"></label><label class=\"dlg-field\"><span><input type=\"checkbox\" id=\"dr-t\"" + String(" checked" if cur.table != False else "") + "> Table look for the header</span></label><p class=\"dlg-hint\">Give columns a name so you can write <b>dr.price</b> or <b>sheet.dr.price</b>. In formulas, <b>header</b>, <b>footer</b> and <b>last</b> are row numbers.</p><table class=\"dr-cols\">" + String(rows) + "</table><label class=\"dlg-field\"><span><input type=\"checkbox\" id=\"dr-off\"> Remove the data range from this sheet</span></label>"), "buttons": [{"label": "Save", "value": "ok", "primary": True}, {"label": "Cancel", "value": None}]})
        if r.value != "ok":
            return
        el = r.el
        def change_fn():
            if el.querySelector("#dr-off").checked:
                del s.dr
                return
            cols = {}
            def each_i(i):
                const c = +i.dataset.a
                t = el.querySelector(f"[data-t=\"{c}\"]").value
                if i.value.trim() or t:
                    cols[c] = {"name": i.value.trim().replace(regex(r"\s+", "g"), "_"), "type": t}
            el.querySelectorAll("[data-a]").forEach(each_i)
            s.dr = {"h": Math.max(1, +el.querySelector("#dr-h").value | 0), "f": Math.max(0, +el.querySelector("#dr-f").value | 0), "cols": cols, "table": el.querySelector("#dr-t").checked}
            if s.dr.table:
                dd = X.dr(s)
                cfor let c = dd.c0; c <= dd.c1; c += 1:
                    id = L(c) + s.dr.h
                    s.styles[id] = Object.assign({}, s.styles[id], {"bold": True, "bg": "#e0f2fe"})
        change(change_fn, {"rebuild": True})
        toast("Data range saved!" if s.dr else "Data range removed!")
        X.paint()
    X.drDialog = dr_dialog
    # ---------- header arrows ----------
    layer = None
    def paint_2():
        if layer:
            layer.remove()
        layer = None
        s = sh()
        d = s.dr and X.dr(s)
        host = document.getElementById("grid-inner")
        if not d or not host:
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
            b.style.cssText = f"left:{rc.x + rc.w - 18}px;top:{rc.y + 2}px"
            def on_mousedown(e):
                return e.stopPropagation()
            b.addEventListener("mousedown", on_mousedown)
            def on_click(e):
                e.stopPropagation()
                X.headMenu(c, b)
            b.addEventListener("click", on_click)
            layer.appendChild(b)
        host.appendChild(layer)
    X.paint = paint_2
    def head_menu(c, anchor):
        s = sh()
        d = X.dr(s)
        k = (s.dr.cols or {})[c] or {}
        def run_2():
            return X.sortView(c, 1)
        def run_3():
            return X.sortView(c, -1)
        def run_4():
            return X.filterCol(c)
        def run_5():
            return X.showAll()
        async def run_6():
            v = await promptDialog("Column name", "Name for column " + L(c), k.name or "")
            if v is null:
                return
            def change_fn_2():
                s.dr.cols = s.dr.cols or {}
                s.dr.cols[c] = Object.assign({}, s.dr.cols[c], {"name": v.trim().replace(regex(r"\s+", "g"), "_")})
            change(change_fn_2)
        async def run_7():
            v = await promptDialog("Data type", "text, number, date or yes/no (empty for any)", k.type or "")
            if v is null:
                return
            def change_fn_3():
                s.dr.cols = s.dr.cols or {}
                s.dr.cols[c] = Object.assign({}, s.dr.cols[c], {"type": v.trim().toLowerCase()})
            change(change_fn_3)
        def run_8():
            return X.form()
        items = [{"header": (k.name or L(c)) + (" · " + k.type if k.type else "")}, {"label": "Sort A to Z (view)", "icon": "sortAsc", "run": run_2}, {"label": "Sort Z to A (view)", "icon": "sortDesc", "run": run_3}, {"label": "Filter…", "icon": "funnel", "run": run_4}, {"label": "Show all rows", "icon": "eye", "run": run_5}, {"sep": True}, {"label": "Rename column (alias)…", "icon": "pencil", "run": run_6}, {"label": "Data type…", "icon": "table", "run": run_7}, {"label": "Form view…", "icon": "table", "run": run_8}]
        openMenu(anchor, items, {})
    X.headMenu = head_menu
    def rowsOf(s, d):
        a = []
        cfor let r = d.first; r <= d.last; r += 1:
            a.push(r)
        return a
    def cmpVals(a, b):
        na = +a
        nb = +b
        if a != "" and b != "" and not isNaN(na) and not isNaN(nb):
            return na - nb
        return String(a).localeCompare(String(b), undefined, {"numeric": True})
    # sorting is a view first: the old order is kept so you can go back, or press "Make permanent"
    pending = None
    def sort_view(c, dir):
        s = sh()
        d = X.dr(s)
        rs = rowsOf(s, d)
        if rs.length < 2:
            return
        def map_r(r):
            o = {}
            cfor let cc = d.c0; cc <= d.c1; cc += 1:
                id = L(cc) + r
                o[cc] = {"v": s.data[id], "st": s.styles[id]}
            return o
        snap = rs.map(map_r)
        if not pending or pending.sheet != s.id:
            pending = {"sheet": s.id, "before": snap, "d": d}
        def map_2(_, i):
            return i
        def map_r_2(r):
            v = s.data[L(c) + r]
            return "" if v == undefined else (calc.values[book.active][L(c) + r] if calc and calc.values[book.active] and calc.values[book.active][L(c) + r] != undefined else v)
        idx = rs.map(map_2)
        vals = rs.map(map_r_2)
        def compare_a(a, b):
            return dir * cmpVals(vals[a], vals[b]) or a - b
        idx.sort(compare_a)
        def change_fn_4():
            def each_r(r, i):
                cfor let cc = d.c0; cc <= d.c1; cc += 1:
                    id = L(cc) + r
                    src = snap[idx[i]][cc]
                    if src.v == undefined:
                        del s.data[id]
                    else:
                        s.data[id] = src.v
                    if src.st:
                        s.styles[id] = src.st
                    else:
                        del s.styles[id]
            rs.forEach(each_r)
        change(change_fn_4, {"rebuild": True})
        showBar()
    X.sortView = sort_view
    def showBar():
        bar = document.getElementById("dr-bar")
        if bar:
            bar.remove()
        if not pending:
            return
        bar = document.createElement("div")
        bar.id = "dr-bar"
        bar.innerHTML = "<span>Sorted view</span><button data-a=\"keep\">Make permanent</button><button data-a=\"undo\">Back to the old order</button>"
        def on_click_2(e):
            a = e.target.dataset and e.target.dataset.a
            if not a:
                return
            if a == "undo":
                s = sh()
                p = pending
                def change_fn_5():
                    cfor let i = 0; i < p.before.length; i += 1:
                        cfor let cc = p.d.c0; cc <= p.d.c1; cc += 1:
                            id = L(cc) + (p.d.first + i)
                            src = p.before[i][cc]
                            if src.v == undefined:
                                del s.data[id]
                            else:
                                s.data[id] = src.v
                            if src.st:
                                s.styles[id] = src.st
                            else:
                                del s.styles[id]
                change(change_fn_5, {"rebuild": True})
            pending = None
            bar.remove()
            if a == "keep":
                toast("The new order is permanent!")
        bar.addEventListener("click", on_click_2)
        document.body.appendChild(bar)
    async def filter_col(c):
        s = sh()
        d = X.dr(s)
        v = await promptDialog("Filter", "Show only rows where " + L(c) + " contains…", "")
        if v is null:
            return
        q = v.toLowerCase()
        def change_fn_6():
            for r in rowsOf(s, d):
                t = String("" if s.data[L(c) + r] == undefined else s.data[L(c) + r]).toLowerCase()
                if q and not t.includes(q):
                    s.hiddenRows[r] = 1
                else:
                    del s.hiddenRows[r]
        change(change_fn_6, {"rebuild": True})
        toast("Filtered! Use \"Show all rows\" to bring everything back!" if q else "All rows are showing!")
    X.filterCol = filter_col
    def show_all():
        s = sh()
        d = X.dr(s)
        def change_fn_7():
            for r in rowsOf(s, d):
                del s.hiddenRows[r]
        change(change_fn_7, {"rebuild": True})
    X.showAll = show_all
    # ---------- form view: one row at a time ----------
    async def form_2():
        s = sh()
        d = X.dr(s)
        if not d:
            toast("Set up a data range first!")
            return
        r = Math.min(Math.max(sel.act.r, d.first), d.last)
        def draw(el):
            dd = X.dr(s)
            h = ""
            cfor let c = dd.c0; c <= dd.c1; c += 1:
                k = (s.dr.cols or {})[c] or {}
                id = L(c) + r
                raw = "" if s.data[id] == undefined else s.data[id]
                h += ("<label class=\"dlg-field\"><span>" + String(escapeHtml(String(s.data[L(c) + dd.h] or k.name or L(c)))) + String(" (" + k.type + ")" if k.type else "") + "</span><input class=\"dlg-input\" data-c=\"" + String(c) + "\" value=\"" + String(escapeHtml(String(raw))) + "\"></label>")
            el.querySelector(".fv-body").innerHTML = h
            el.querySelector(".fv-n").textContent = "Row " + (r - dd.first + 1) + " of " + (dd.last - dd.first + 1)
        def save(el):
            def change_fn_8():
                def each_i_2(i):
                    id = L(+i.dataset.c) + r
                    if i.value == "":
                        del s.data[id]
                    else:
                        s.data[id] = i.value
                el.querySelectorAll("[data-c]").forEach(each_i_2)
            return change(change_fn_8)
        def on_open(el):
            draw(el)
            def on_click_3(e):
                n = e.target.dataset and e.target.dataset.n
                if not n:
                    return
                save(el)
                dd = X.dr(s)
                if n == "new":
                    r = dd.last + 1
                else:
                    r = Math.min(Math.max(r + +n, dd.first), dd.last)
                draw(el)
            el.addEventListener("click", on_click_3)
        def validate_2(el):
            save(el)
        await openDialog({"title": "Form view", "width": 440, "body": "<div class=\"fv-nav\"><button class=\"dlg-btn\" data-n=\"-1\">◀</button> <b class=\"fv-n\"></b> <button class=\"dlg-btn\" data-n=\"1\">▶</button> <button class=\"dlg-btn\" data-n=\"new\">+ New row</button></div><div class=\"fv-body\"></div>", "buttons": [{"label": "Done", "value": "ok", "primary": True}], "onOpen": on_open, "validate": validate_2})
        if typeof(recalc) == "function":
            recalc()
            renderAll(True)
    X.form = form_2
    rA = window.renderAll
    if typeof(rA) == "function":
        @function
        def render_all():
            o = rA.apply(this, arguments)
            try:
                X.paint()
            except Exception as e:
                pass
            return o
        window.renderAll = render_all
    def later():
        try:
            X.paint()
        except Exception as e:
            pass
    setTimeout(later, 800)
fn_cm40()
