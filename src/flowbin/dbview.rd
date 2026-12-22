# radix: js
# Flowbin database views (Unlicense / CC0): table, board, list and calendar over the same rows, with filters, sorting and a row page.
def _cb7hhv_1(root):
    js("'use strict'")
    FB = root.Flowbin
    UI = FB.ui
    h = UI.h
    ico = UI.ico
    TYPE_ICON = {"relation": "link", "rollup": "hash", "formula": "zap", "title": "type", "text": "align-left", "number": "hash", "select": "circle-dot", "multi": "tags", "status": "circle-dot", "date": "calendar", "checkbox": "check-square", "url": "link", "email": "mail"}
    OPS = {"text": [["contains", "contains"], ["not_contains", "does not contain"], ["is", "is"], ["empty", "is empty"], ["not_empty", "is not empty"]], "number": [["is", "="], ["gt", ">"], ["lt", "<"], ["gte", ">="], ["lte", "<="], ["empty", "is empty"], ["not_empty", "is not empty"]], "select": [["is", "is"], ["is_not", "is not"], ["empty", "is empty"], ["not_empty", "is not empty"]], "date": [["on", "is"], ["before", "is before"], ["after", "is after"], ["empty", "is empty"], ["not_empty", "is not empty"]], "checkbox": [["checked", "is checked"], ["unchecked", "is not checked"]]}
    opsFor = lambda t: OPS.select if (((t == "select") or (t == "status")) or (t == "multi")) else (OPS[t] or OPS.text)
    NOVAL = new Set(["empty", "not_empty", "checked", "unchecked"])
    @arrow
    def _cb7hhv_2(prop, name):
        o = (prop.options or []).find(lambda x: x.name == name)
        return o.color if o else "gray"
    optColor = _cb7hhv_2
    @arrow
    def _cb7hhv_4(prop, name, onx):
        @arrow
        def _cb7hhv_5(e):
            e.stopPropagation()
            onx()
        return h("span", {"class": "tagc c-" + optColor(prop, name)}, name, h("button", {"class": "tx", "title": "Remove", "aria-label": "Remove " + name, "onclick": _cb7hhv_5}, "×") if onx else None)
    chip = _cb7hhv_4
    # ---------- one editable cell ----------
    def cell(db, prop, row, o):
        o = o or {}
        v = row.cells[prop.id]
        if prop.type == "rollup":
            const val = FB.cellVal(db, prop, row)
            return h("span", {"class": "cfx", "text": val.join(", ") if Array.isArray(val) else String("" if (val == None) else val)})
        if prop.type == "relation":
            const rows = FB.linkedRows(db, prop, row)
            const t = FB.get(prop.db)
            const b = h("button", {"class": "cpick", "aria-label": prop.name, "onclick": lambda: pickRelation(b, db, prop, row)}, rows.map(lambda r: h("span", {"class": "tagc c-gray", "text": r.cells.title or "Untitled"})) if rows.length else h("span", {"class": "cph", "text": ("" if o.compact else "Link rows") if t else "Pick a database in the column settings"}))
            return b
        if prop.type == "formula":
            const r = FB.formula.evaluate(db, prop, row)
            return h("span", {"class": "cfx" + (" err" if r.error else ""), "title": r.error or prop.expr, "text": "Error" if r.error else (("Yes" if r.value else "No") if ((typeof(r.value)) == "boolean") else String("" if (r.value == None) else r.value))})
        @arrow
        def _cb7hhv_6(val):
            FB.updateRow(db.id, row.id, {[prop.id]: val})
        set = _cb7hhv_6
        @arrow
        def _cb7hhv_7(inp):
            const val = inp.value
            if prop.type == "number":
                const n = None if (val == "") else Number(val)
                if n != v:
                    set(n)
            elif val != (v or ""):
                set(val)
        commit = _cb7hhv_7
        switch prop.type:
            case "title", "text", "url", "email":
                js(r"""{
                const i = h('input', { class: 'cin' + (prop.type === 'title' ? ' ctitle' : ''), value: v || '', placeholder: prop.type === 'title' ? 'Untitled' : '', 'aria-label': prop.name, type: prop.type === 'email' ? 'email' : 'text' });
                i.addEventListener('change', () => commit(i)); i.addEventListener('keydown', (e) => { if (e.key === 'Enter') i.blur(); }); return i;
            }""")
            case "number":
                js(r"""{ const i = h('input', { class: 'cin num', type: 'number', value: v == null ? '' : v, 'aria-label': prop.name }); i.addEventListener('change', () => commit(i)); return i; }""")
            case "date":
                js(r"""{ const i = h('input', { class: 'cin', type: 'date', value: v || '', 'aria-label': prop.name }); i.addEventListener('change', () => set(i.value)); return i; }""")
            case "checkbox":
                js(r"""{ const i = h('input', { type: 'checkbox', class: 'ccheck', 'aria-label': prop.name }); i.checked = !!v; i.addEventListener('change', () => set(i.checked)); return i; }""")
            case "select", "status":
                js(r"""{
                const b = h('button', { class: 'cpick', 'aria-label': prop.name, onclick: () => pickOne(b, db, prop, v, set) }, v ? chip(prop, v) : h('span', { class: 'cph', text: o.compact ? '' : 'Empty' }));
                return b;
            }""")
            case "multi":
                js(r"""{
                const b = h('button', { class: 'cpick', 'aria-label': prop.name, onclick: () => pickMany(b, db, prop, v || [], set) }, (v || []).length ? (v || []).map((x) => chip(prop, x)) : h('span', { class: 'cph', text: o.compact ? '' : 'Empty' }));
                return b;
            }""")
        return h("span", {"text": String("" if (v == None) else v)})
    def pickRelation(anchor, db, prop, row):
        t = FB.get(prop.db)
        if (not t) or (t.type != "database"):
            return UI.toast("This relation does not point to a database any more.", {"bad": True})
        cur = row.cells[prop.id] or []
        items = t.rows.slice(0, 60).map(lambda r: {"label": r.cells.title or "Untitled", "checked": cur.includes(r.id), "onclick": lambda: FB.updateRow(db.id, row.id, {[prop.id]: cur.filter(lambda x: x != r.id) if cur.includes(r.id) else cur.concat(r.id)})})
        UI.menu(anchor, items if items.length else [{"label": "The linked database has no rows yet", "disabled": True}])
    def newOption(db, prop, after):
        @arrow
        def _cb7hhv_8(name):
            if (not name) or (not name.trim()):
                return
            if not prop.options.some(lambda o: o.name.toLowerCase() == name.trim().toLowerCase()):
                prop.options.push({"name": name.trim(), "color": FB.COLORS[(prop.options.length + 1) % FB.COLORS.length]})
                FB.changed("db-edit", db.id)
            after(name.trim())
        UI.ask("New option", "Option name", "", "Add").then(_cb7hhv_8)
    def pickOne(anchor, db, prop, cur, set):
        if ((prop.name == "Assignee") and FB.cloud) and (FB.cloud.mode == "cloud"):
            for p in FB.cloud.members.people:
                if not prop.options.some(lambda o: o.name == p.username):
                    prop.options.push({"name": p.username, "color": "green"})
            for a in FB.cloud.members.agents:
                if not prop.options.some(lambda o: o.name == a.slug):
                    prop.options.push({"name": a.slug, "color": "gray"})
        UI.menu(anchor, prop.options.map(lambda o: {"label": o.name, "checked": o.name == cur, "onclick": lambda: set(o.name)}).concat([{"sep": True}, {"label": "New option...", "icon": "plus", "onclick": lambda: newOption(db, prop, set)}]).concat([{"label": "Clear", "icon": "x", "onclick": lambda: set("")}] if cur else []))
    def pickMany(anchor, db, prop, cur, set):
        UI.menu(anchor, prop.options.map(lambda o: {"label": o.name, "checked": cur.includes(o.name), "onclick": lambda: set(cur.filter(lambda x: x != o.name) if cur.includes(o.name) else cur.concat(o.name))}).concat([{"sep": True}, {"label": "New option...", "icon": "plus", "onclick": lambda: newOption(db, prop, lambda n: set(cur.concat(n)))}]))
    # ---------- a row's own page ----------
    def peek(db, rowId):
        row = db.rows.find(lambda r: r.id == rowId)
        if not row:
            return
        props = h("div", {"class": "peekprops"})
        title = h("input", {"class": "peektitle", "value": row.cells.title or "", "placeholder": "Untitled", "aria-label": "Title"})
        title.addEventListener("change", lambda: FB.updateRow(db.id, row.id, {"title": title.value}, True) and FB.changed("db-rows", db.id))
        for p in db.props:
            if (p.type != "title") and (not (UI.peekHide and UI.peekHide(db, p))):
                props.append(h("div", {"class": "peekrow"}, h("label", {}, ico(TYPE_ICON[p.type] or "dot"), p.name), h("div", {"class": "peekval"}, cell(db, p, row))))
        ta = h("textarea", {"class": "peekbody", "placeholder": "Write notes for this row (Keydown works here)...", "aria-label": "Notes", "rows": 10})
        ta.value = row.body or ""
        @arrow
        def _cb7hhv_9():
            row.body = ta.value
            row.updated = Date.now()
            FB.changed("quiet")
        ta.addEventListener("input", _cb7hhv_9)
        @arrow
        def _cb7hhv_12(close):
            @arrow
            async def _cb7hhv_13():
                if await UI.confirm("Delete this row?", ("It will be removed from " + db.title) + ".", "Delete", True):
                    FB.deleteRows(db.id, [row.id])
                    close()
            @arrow
            def _cb7hhv_14():
                FB.addRows(db.id, [Object.assign({"_body": row.body or ""}, Object.fromEntries(db.props.filter(lambda p: not ["formula", "rollup", "relation"].includes(p.type)).map(lambda p: [p.id, row.cells[p.id]])))])
                close()
                UI.toast("Row duplicated.")
            return [h("button", {"class": "btn danger", "onclick": _cb7hhv_13}, ico("trash"), "Delete"), h("button", {"class": "btn", "onclick": _cb7hhv_14}, ico("copy"), "Duplicate"), h("button", {"class": "btn pri", "text": "Done", "onclick": close})]
        UI.modal(db.title, [title, UI.peekExtras(db, row) if UI.peekExtras else None, props, ta], {"wide": True, "footer": _cb7hhv_12})
    UI.peekRow = peek
    # ---------- filter + sort editor ----------
    def ruleEditor(db, view, anchor, kind):
        js(r"""const list = view[kind] = view[kind] || [];""")
        declare list
        box = h("div", {"class": "rules"})
        @arrow
        def _cb7hhv_15():
            box.textContent = ""
            @arrow
            def _cb7hhv_16(r, i):
                p = FB.propBy(db, r.prop) or db.props[0]
                @arrow
                def _cb7hhv_17(e):
                    r.prop = e.target.value
                    if kind == "filters":
                        r.op = opsFor(FB.propBy(db, r.prop).type)[0][0]
                        r.value = ""
                    save()
                    draw()
                sel = h("select", {"class": "sel", "aria-label": "Property", "onchange": _cb7hhv_17}, db.props.map(lambda x: h("option", {"value": x.name, "selected": x.name == p.name, "text": x.name})))
                row = h("div", {"class": "rule"}, sel)
                if kind == "filters":
                    js(r"""row.append(h('select', { class: 'sel', 'aria-label': 'Condition', onchange: (e) => { r.op = e.target.value; save(); draw(); } }, opsFor(p.type).map(([k, t]) => h('option', { value: k, selected: k === r.op, text: t }))));""")
                    if not NOVAL.has(r.op):
                        if ((p.type == "select") or (p.type == "status")) or (p.type == "multi"):
                            @arrow
                            def _cb7hhv_19(e):
                                r.value = e.target.value
                                save()
                            row.append(h("select", {"class": "sel", "aria-label": "Value", "onchange": _cb7hhv_19}, [h("option", {"value": "", "text": "..."})].concat(p.options.map(lambda o: h("option", {"value": o.name, "selected": o.name == r.value, "text": o.name})))))
                        else:
                            @arrow
                            def _cb7hhv_20(e):
                                r.value = e.target.value
                                save()
                            row.append(h("input", {"class": "inp sm", "type": "date" if (p.type == "date") else "text", "value": "" if (r.value == None) else r.value, "placeholder": "value", "aria-label": "Value", "onchange": _cb7hhv_20}))
                else:
                    js(r"""row.append(h('select', { class: 'sel', 'aria-label': 'Direction', onchange: (e) => { r.dir = e.target.value; save(); } }, [['asc', 'Ascending'], ['desc', 'Descending']].map(([k, t]) => h('option', { value: k, selected: (r.dir || 'asc') === k, text: t }))));""")
                @arrow
                def _cb7hhv_22():
                    list.splice(i, 1)
                    save()
                    draw()
                row.append(h("button", {"class": "ibtn", "title": "Remove", "aria-label": "Remove rule", "onclick": _cb7hhv_22}, ico("x")))
                box.append(row)
            list.forEach(_cb7hhv_16)
            if not list.length:
                box.append(h("p", {"class": "muted sm", "text": "No filters yet: show only rows that match." if (kind == "filters") else "No sorting yet."}))
            @arrow
            def _cb7hhv_23():
                list.push({"prop": db.props[0].name, "op": "contains", "value": ""} if (kind == "filters") else {"prop": db.props[0].name, "dir": "asc"})
                save()
                draw()
            box.append(h("button", {"class": "btn sm", "onclick": _cb7hhv_23}, ico("plus"), "Add filter" if (kind == "filters") else "Add sort"))
        draw = _cb7hhv_15
        @arrow
        def _cb7hhv_24():
            FB.changed("db-edit", db.id)
        save = _cb7hhv_24
        draw()
        m = h("div", {"class": "menu wide"}, box)
        document.body.append(m)
        UI.place(m, anchor)
        js(r"""setTimeout(() => document.addEventListener('pointerdown', function off(e) { if (!m.contains(e.target) && !(e.target.closest && e.target.closest('.modal, .menu'))) { m.remove(); document.removeEventListener('pointerdown', off, true); } }, true), 0);""")
    # ---------- the four views ----------
    visibleProps = lambda db, view: db.props.filter(lambda p: (p.type != "title") and (not (view.hidden or []).includes(p.id)))
    SUMS = [["", "None"], ["count", "Count all"], ["filled", "Count filled"], ["empty", "Count empty"], ["sum", "Sum"], ["avg", "Average"], ["min", "Min"], ["max", "Max"], ["percent", "Percent filled"], ["done", "Percent checked"]]
    def summaryOf(db, p, rows, kind):
        if not kind:
            return ""
        vals = rows.map(lambda r: FB.cellVal(db, p, r))
        filled = vals.filter(lambda v: (((v != "") and (v != None)) and (not (Array.isArray(v) and (not v.length)))) and (v != False))
        nums = vals.map(lambda v: NaN if ((v == "") or (v == None)) else Number(v)).filter(lambda n: not isNaN(n))
        f = lambda n: String(Math.round(n * 100) / 100) if isFinite(n) else ""
        switch kind:
            case "count":
                return String(rows.length)
            case "filled":
                return String(filled.length)
            case "empty":
                return String(rows.length - filled.length)
            case "sum":
                return f(nums.reduce(lambda s, x: s + x, 0))
            case "avg":
                return f(nums.reduce(lambda s, x: s + x, 0) / nums.length) if nums.length else ""
            case "min":
                return f(Math.min(*nums)) if nums.length else ""
            case "max":
                return f(Math.max(*nums)) if nums.length else ""
            case "percent":
                return (Math.round((filled.length / rows.length) * 100) + "%") if rows.length else ""
            case "done":
                return (Math.round((vals.filter(Boolean).length / rows.length) * 100) + "%") if rows.length else ""
        return ""
    def groupRows(db, view, rows):
        gp = view.groupBy and db.props.find(lambda p: p.id == view.groupBy)
        if not gp:
            return None
        @arrow
        def _cb7hhv_25(r):
            v = FB.cellVal(db, gp, r)
            if Array.isArray(v):
                v = v[0]
            if gp.type == "checkbox":
                return "Checked" if v else "Unchecked"
            return "" if ((v == "") or (v == None)) else String(v)
        keyOf = _cb7hhv_25
        map = new Map()
        @arrow
        def _cb7hhv_26(r):
            k = keyOf(r)
            if not map.has(k):
                map.set(k, [])
            map.get(k).push(r)
        rows.forEach(_cb7hhv_26)
        keys = [*map.keys()]
        if gp.options:
            const order = gp.options.map(lambda o: o.name)
            keys.sort(lambda x, y: (999 if (order.indexOf(x) < 0) else order.indexOf(x)) - (999 if (order.indexOf(y) < 0) else order.indexOf(y)))
        else:
            keys.sort(lambda x, y: 1 if (x == "") else ((-1) if (y == "") else x.localeCompare(y)))
        return keys.map(lambda k: {"key": k, "prop": gp, "rows": map.get(k)})
    def tableView(db, view, rows, embedded, ctx):
        props = visibleProps(db, view)
        sel = ctx.sel
        view.summaries = view.summaries or {}
        view.widths = view.widths or {}
        allOn = rows.length and rows.every(lambda r: sel.has(r.id))
        W = lambda id: (((((("width:" + view.widths[id]) + "px;min-width:") + view.widths[id]) + "px;max-width:") + view.widths[id]) + "px") if view.widths[id] else None
        @arrow
        def _cb7hhv_31(id, getTh):
            @arrow
            def _cb7hhv_32(e):
                e.preventDefault()
                e.stopPropagation()
                th = getTh()
                x0 = e.clientX
                w0 = th.offsetWidth
                tbl = th.closest("table")
                idx = [*th.parentNode.children].indexOf(th)
                e.target.setPointerCapture(e.pointerId)
                w = w0
                @arrow
                def _cb7hhv_33(ev):
                    w = Math.max(70, Math.min(700, Math.round((w0 + ev.clientX) - x0)))
                    st = ((((("width:" + w) + "px;min-width:") + w) + "px;max-width:") + w) + "px"
                    th.style.cssText = st
                    @arrow
                    def _cb7hhv_34(tr):
                        td = tr.children[idx]
                        if td and (not td.colSpan):
                            td.style.cssText = st
                    tbl.querySelectorAll("tbody tr:not(.grp)").forEach(_cb7hhv_34)
                mv = _cb7hhv_33
                @arrow
                def _cb7hhv_35():
                    e.target.removeEventListener("pointermove", mv)
                    e.target.removeEventListener("pointerup", up)
                    view.widths[id] = w
                    FB.changed("db-edit", db.id)
                up = _cb7hhv_35
                e.target.addEventListener("pointermove", mv)
                e.target.addEventListener("pointerup", up)
            return h("i", {"class": "colrz", "title": "Drag to resize", "onpointerdown": _cb7hhv_32})
        resizer = _cb7hhv_31
        let titleTh
        propThs = {}
        titleTh = h("th", {"class": "th0", "style": W("title")}, h("span", {"class": "thn"}, ico("type"), db.props[0].name), resizer("title", lambda: titleTh))
        @arrow
        def _cb7hhv_36(e):
            if e.target.checked:
                rows.forEach(lambda r: sel.add(r.id))
            else:
                sel.clear()
            ctx.redraw()
        @arrow
        def _cb7hhv_37(p):
            th = h("th", {"style": W(p.id)}, h("button", {"class": "thn", "onclick": lambda e: propMenu(e.currentTarget, db, view, p)}, ico(TYPE_ICON[p.type] or "dot"), p.name), resizer(p.id, lambda: th))
            return th
        head = h("tr", {}, h("th", {"class": "thsel"}, h("input", {"type": "checkbox", "class": "ccheck", "aria-label": "Select all rows", "checked": True if allOn else None, "onchange": _cb7hhv_36})), titleTh, props.map(_cb7hhv_37), h("th", {"class": "thadd"}, h("button", {"class": "ibtn", "title": "Add a property", "aria-label": "Add a property", "onclick": lambda: addPropDialog(db)}, ico("plus"))))
        @arrow
        def _cb7hhv_39(r):
            @arrow
            def _cb7hhv_40(e):
                if e.target.checked:
                    sel.add(r.id)
                else:
                    sel.delete(r.id)
                ctx.redraw()
            return h("tr", {"data-row": r.id, "class": "sel" if sel.has(r.id) else ""}, h("td", {"class": "tdsel"}, h("input", {"type": "checkbox", "class": "ccheck", "aria-label": "Select row", "checked": True if sel.has(r.id) else None, "onchange": _cb7hhv_40})), h("td", {"class": "td0", "style": W("title")}, h("div", {"class": "tdt"}, cell(db, db.props[0], r), h("button", {"class": "open", "title": "Open", "onclick": lambda: peek(db, r.id)}, ico("maximize-2")))), props.map(lambda p: h("td", {"style": W(p.id)}, cell(db, p, r))), h("td", {"class": "tdx"}, h("button", {"class": "ibtn", "title": "Duplicate row", "aria-label": "Duplicate row", "onclick": lambda: FB.addRows(db.id, [Object.assign({"_body": r.body or ""}, Object.fromEntries(db.props.filter(lambda p: not ["formula", "rollup", "relation"].includes(p.type)).map(lambda p: [p.id, r.cells[p.id]])))])}, ico("copy")), h("button", {"class": "ibtn", "title": "Delete row", "aria-label": "Delete row", "onclick": lambda: FB.deleteRows(db.id, [r.id])}, ico("trash"))))
        rowEl = _cb7hhv_39
        groups = groupRows(db, view, rows)
        body = []
        if groups:
            @arrow
            def _cb7hhv_41(g):
                open = not ctx.collapsed.has(g.key)
                @arrow
                def _cb7hhv_42():
                    if open:
                        ctx.collapsed.add(g.key)
                    else:
                        ctx.collapsed.delete(g.key)
                    ctx.redraw()
                body.push(h("tr", {"class": "grp"}, h("td", {"colspan": props.length + 3}, h("button", {"class": "grpb", "onclick": _cb7hhv_42}, UI.chev(open), h("span", {"class": "muted", "text": "No " + g.prop.name.toLowerCase()}) if (g.key == "") else (chip(g.prop, g.key) if g.prop.options else h("b", {"text": g.key})), h("span", {"class": "cnt", "text": g.rows.length})))))
                if open:
                    g.rows.forEach(lambda r: body.push(rowEl(r)))
            groups.forEach(_cb7hhv_41)
        else:
            rows.forEach(lambda r: body.push(rowEl(r)))
        hasSum = props.some(lambda p: view.summaries[p.id])
        sums = h("tr", {"class": "tsum" + ("" if hasSum else " none")}, h("td", {}), h("td", {"class": "td0"}, h("button", {"class": "sumb", "onclick": lambda e: sumMenu(e.currentTarget, db, view, db.props[0])}, ((summaryOf(db, db.props[0], rows, view.summaries.title) + " ") + (SUMS.find(lambda x: x[0] == view.summaries.title) or [0, ""])[1].toLowerCase()) if view.summaries.title else "Calculate")), props.map(lambda p: h("td", {}, h("button", {"class": "sumb", "onclick": lambda e: sumMenu(e.currentTarget, db, view, p)}, summaryOf(db, p, rows, view.summaries[p.id]) if view.summaries[p.id] else "Calculate"))), h("td", {}))
        foot = h("tr", {"class": "tfoot"}, h("td", {"colspan": props.length + 3}, h("button", {"class": "addrow", "onclick": lambda: addRow(db, view)}, ico("plus"), "New"), h("span", {"class": "cnt", "text": rows.length + (" row" if (rows.length == 1) else " rows")})))
        return h("div", {"class": "tablewrap"}, h("table", {"class": "dbt" + (" fixed" if Object.keys(view.widths).length else "")}, h("thead", {}, head), h("tbody", {}, body, sums, foot)))
    def sumMenu(anchor, db, view, p):
        js(r"""UI.menu(anchor, SUMS.map(([k, n]) => ({ label: n, checked: (view.summaries[p.id] || '') === k, onclick: () => { if (k) view.summaries[p.id] = k; else delete view.summaries[p.id]; FB.changed('db-edit', db.id); } })));""")
    # the bar that appears when rows are ticked
    def bulkBar(db, view, sel, redraw):
        if not sel.size:
            return None
        ids = [*sel]
        @arrow
        def _cb7hhv_43(e):
            cand = db.props.filter(lambda p: (p.type != "title") and (p.type != "formula"))
            @arrow
            def _cb7hhv_54(p):
                @arrow
                async def _cb7hhv_55():
                    let val
                    if (p.type == "select") or (p.type == "status"):
                        @arrow
                        def _cb7hhv_60(res):
                            @arrow
                            def _cb7hhv_62(o):
                                @arrow
                                def _cb7hhv_63():
                                    val = o.name
                                    res()
                                return {"label": o.name, "onclick": _cb7hhv_63}
                            @arrow
                            def _cb7hhv_64():
                                val = ""
                                res()
                            return UI.menu(e.currentTarget, p.options.map(_cb7hhv_62).concat([{"label": "Clear", "onclick": _cb7hhv_64}]))
                        await new Promise(_cb7hhv_60)
                    elif p.type == "checkbox":
                        val = await UI.confirm("Set " + p.name, ("Tick or untick this box on " + ids.length) + " rows?", "Tick them")
                    elif p.type == "multi":
                        val = await UI.ask("Set " + p.name, "Values, separated by commas", "")
                        if val == None:
                            return
                    else:
                        val = await UI.ask("Set " + p.name, "A date like 2026-12-25, tomorrow or +3d" if (p.type == "date") else "Value", "")
                        if val == None:
                            return
                    if val == undefined:
                        return
                    ids.forEach(lambda id: FB.updateRow(db.id, id, {[p.name]: val}, True))
                    FB.changed("db-rows", db.id)
                    UI.toast(("Updated " + ids.length) + " rows.")
                return {"label": ("Set " + p.name) + "...", "icon": TYPE_ICON[p.type] or "dot", "onclick": _cb7hhv_55}
            UI.menu(e.currentTarget, cand.map(_cb7hhv_54))
        setBtn = h("button", {"class": "btn sm", "onclick": _cb7hhv_43}, ico("pencil"), "Set a value")
        @arrow
        def _cb7hhv_65():
            r = FB.ws()
            @arrow
            def _cb7hhv_66(id):
                row = db.rows.find(lambda x: x.id == id)
                return FB.rowToObject(db, row) if row else None
            out = ids.map(_cb7hhv_66).filter(Boolean)
            UI.saveToDisk(db.title.replace(regex("[^\\w .-]+", "g"), "") + "-selection.json", JSON.stringify(out, None, 2), "application/json")
        @arrow
        async def _cb7hhv_67():
            if await UI.confirm(("Delete " + ids.length) + " rows?", ("They will be removed from " + db.title) + ".", "Delete", True):
                FB.deleteRows(db.id, ids)
                sel.clear()
                redraw()
        @arrow
        def _cb7hhv_68():
            sel.clear()
            redraw()
        return h("div", {"class": "bulk"}, h("b", {"text": ids.length + " selected"}), setBtn, h("button", {"class": "btn sm", "onclick": _cb7hhv_65}, ico("download"), "Export"), h("button", {"class": "btn sm danger", "onclick": _cb7hhv_67}, ico("trash"), "Delete"), h("button", {"class": "btn sm", "onclick": _cb7hhv_68}, "Clear"))
    def addRow(db, view, preset):
        cells = Object.assign({}, preset or {})
        for f in view.filters or []:
            if ((f.op == "is") and f.value) and (not (f.prop in cells)):
                cells[f.prop] = f.value
        r = FB.addRows(db.id, [cells])[0]
        return r
    def propMenu(anchor, db, view, p):
        @arrow
        async def _cb7hhv_69():
            n = await UI.ask("Rename property", "Name", p.name)
            if n and n.trim():
                p.name = n.trim()
                FB.changed("db-edit", db.id)
        @arrow
        def _cb7hhv_70():
            view.sorts = [{"prop": p.name, "dir": "asc"}]
            FB.changed("db-edit", db.id)
        @arrow
        def _cb7hhv_71():
            view.sorts = [{"prop": p.name, "dir": "desc"}]
            FB.changed("db-edit", db.id)
        @arrow
        async def _cb7hhv_72():
            x = await UI.ask("Formula for " + p.name, "For example {Value} * 2", p.expr or "", "Save")
            if x != None:
                p.expr = x
                FB.changed("db-edit", db.id)
        @arrow
        def _cb7hhv_73():
            view.hidden = (view.hidden or []).concat(p.id)
            FB.changed("db-edit", db.id)
        @arrow
        async def _cb7hhv_74():
            if await UI.confirm(("Delete \"" + p.name) + "\"?", "Its values in every row will be lost.", "Delete", True):
                FB.removeProp(db.id, p.id)
        UI.menu(anchor, [{"label": "Rename", "icon": "pencil", "onclick": _cb7hhv_69}, {"label": "Sort ascending", "icon": "arrow-up", "onclick": _cb7hhv_70}, {"label": "Sort descending", "icon": "arrow-down", "onclick": _cb7hhv_71}, {"label": "Calculate", "icon": "hash", "onclick": lambda: sumMenu(anchor, db, view, p)}, {"label": "Edit formula", "icon": "zap", "onclick": _cb7hhv_72} if (p.type == "formula") else {"sep": True}, {"label": "Hide in this view", "icon": "eye-off", "onclick": _cb7hhv_73}, {"sep": True}, {"label": "Delete property", "icon": "trash", "danger": True, "onclick": _cb7hhv_74}])
    def addPropDialog(db):
        name = h("input", {"class": "inp", "placeholder": "Property name", "aria-label": "Property name"})
        type = h("select", {"class": "sel", "aria-label": "Type"}, FB.PROP_TYPES.filter(lambda t: t != "title").map(lambda t: h("option", {"value": t, "text": "multi-select" if (t == "multi") else t})))
        opts = h("input", {"class": "inp", "placeholder": "Options, separated by commas", "aria-label": "Options"})
        expr = h("input", {"class": "inp", "placeholder": "Formula, for example {Value} * 2", "aria-label": "Formula"})
        fd = h("div", {"style": "display:none"}, expr, h("p", {"class": "muted sm", "text": "Use {Column name} for other columns. Functions: if, concat, round, sum, daysUntil, upper, lower, len, today and more."}))
        others = Object.values(FB.pages()).filter(lambda p: (p.type == "database") and (not p.trashed))
        relDb = h("select", {"class": "sel", "aria-label": "Linked database"}, others.map(lambda o2: h("option", {"value": o2.id, "text": o2.title})))
        rd = h("div", {"style": "display:none"}, h("p", {"class": "muted sm", "text": "Link each row to rows of another database."}), relDb)
        rels = db.props.filter(lambda p: p.type == "relation")
        rRel = h("select", {"class": "sel", "aria-label": "Relation column"}, rels.map(lambda p: h("option", {"value": p.id, "text": p.name})))
        rTarget = h("select", {"class": "sel", "aria-label": "Column to read"})
        @arrow
        def _cb7hhv_75():
            rel = db.props.find(lambda p: p.id == rRel.value)
            t = rel and FB.get(rel.db)
            rTarget.textContent = ""
            ((t and t.props) or []).forEach(lambda p: rTarget.append(h("option", {"value": p.id, "text": p.name})))
        fillT = _cb7hhv_75
        rRel.addEventListener("change", fillT)
        fillT()
        js(r"""const rFn = h('select', { class: 'sel', 'aria-label': 'Calculation' }, [['count', 'Count'], ['sum', 'Sum'], ['avg', 'Average'], ['min', 'Min'], ['max', 'Max'], ['list', 'List values'], ['percent', 'Percent checked']].map(([k, n]) => h('option', { value: k, text: n })));""")
        declare rFn
        ru = h("div", {"style": "display:none"}, [h("p", {"class": "muted sm", "text": "Summarize the linked rows of a relation column."}), rRel, rTarget, rFn] if rels.length else h("p", {"class": "muted sm", "text": "Add a relation column first, then a rollup can summarize its rows."}))
        od = h("div", {"style": "display:none"}, opts)
        @arrow
        def _cb7hhv_76():
            od.style.display = "" if ["select", "multi", "status"].includes(type.value) else "none"
            fd.style.display = "" if (type.value == "formula") else "none"
            rd.style.display = "" if (type.value == "relation") else "none"
            ru.style.display = "" if (type.value == "rollup") else "none"
        type.addEventListener("change", _cb7hhv_76)
        @arrow
        def _cb7hhv_78(close):
            @arrow
            def _cb7hhv_79():
                try:
                    FB.addProp(db.id, {"name": name.value or "Property", "type": type.value, "expr": expr.value, "db": relDb.value, "rel": rRel.value, "target": rTarget.value, "fn": rFn.value, "options": opts.value.split(",").map(lambda s: s.trim()).filter(Boolean)})
                    close()
                except Exception as e:
                    UI.toast(e.message, {"bad": True})
            return [h("button", {"class": "btn", "text": "Cancel", "onclick": close}), h("button", {"class": "btn pri", "text": "Add", "onclick": _cb7hhv_79})]
        UI.modal("New property", h("div", {"class": "form"}, name, type, od, fd, rd, ru), {"footer": _cb7hhv_78})
    def boardView(db, view, rows):
        gp = FB.propBy(db, view.group) or db.props.find(lambda p: (p.type == "status") or (p.type == "select"))
        if not gp:
            return h("p", {"class": "muted pad", "text": "Boards need a select or status property. Add one to group by."})
        cols = gp.options.map(lambda o: o.name).concat([""])
        props = visibleProps(db, view).filter(lambda p: p.id != gp.id).slice(0, 3)
        @arrow
        def _cb7hhv_80(name):
            items = rows.filter(lambda r: (r.cells[gp.id] or "") == name)
            if (not name) and (not items.length):
                return None
            @arrow
            def _cb7hhv_81(r):
                @arrow
                def _cb7hhv_82(e):
                    if not e.target.closest("input,button"):
                        peek(db, r.id)
                @arrow
                def _cb7hhv_83(p):
                    v = r.cells[p.id]
                    if (((v == None) or (v == "")) or (Array.isArray(v) and (not v.length))) or (v == False):
                        return None
                    return h("div", {"class": "bprop"}, chip(p, v) if ((p.type == "select") or (p.type == "status")) else (v.map(lambda x: chip(p, x)) if (p.type == "multi") else (h("span", {"class": "dchip" + (" late" if (v < FB.today()) else ""), "text": UI.fmtDate(v)}) if (p.type == "date") else h("span", {"text": FB.show(db, p, v)}))))
                card = h("div", {"class": "bcard", "draggable": "true", "data-row": r.id, "onclick": _cb7hhv_82}, h("div", {"class": "bct", "text": FB.rowTitle(db, r)}), props.map(_cb7hhv_83))
                @arrow
                def _cb7hhv_84(e):
                    e.dataTransfer.setData("text/flowbin-row", r.id)
                    e.dataTransfer.effectAllowed = "move"
                    card.classList.add("drag")
                card.addEventListener("dragstart", _cb7hhv_84)
                card.addEventListener("dragend", lambda: card.classList.remove("drag"))
                return card
            col = h("div", {"class": "bcol", "data-col": name}, h("div", {"class": "bhead"}, chip(gp, name) if name else h("span", {"class": "muted", "text": "No " + gp.name.toLowerCase()}), h("span", {"class": "cnt", "text": items.length})), items.map(_cb7hhv_81), h("button", {"class": "addrow", "onclick": lambda: addRow(db, view, {[gp.name]: name})}, ico("plus"), "New"))
            @arrow
            def _cb7hhv_85(e):
                e.preventDefault()
                col.classList.add("over")
            col.addEventListener("dragover", _cb7hhv_85)
            col.addEventListener("dragleave", lambda: col.classList.remove("over"))
            @arrow
            def _cb7hhv_86(e):
                e.preventDefault()
                col.classList.remove("over")
                id = e.dataTransfer.getData("text/flowbin-row")
                if id:
                    FB.updateRow(db.id, id, {[gp.name]: name})
            col.addEventListener("drop", _cb7hhv_86)
            return col
        return h("div", {"class": "board"}, cols.map(_cb7hhv_80))
    def galleryView(db, view, rows):
        props = visibleProps(db, view).slice(0, 3)
        @arrow
        def _cb7hhv_87(r):
            m = regex("!\\[[^\\]]*\\]\\(([^)\\s]+)\\)", "").exec(r.body or "")
            if m:
                return m[1]
            for p in db.props:
                if (p.type == "url") and regex("\\.(png|jpe?g|gif|webp|svg)(\\?|$)", "i").test(r.cells[p.id] or ""):
                    return r.cells[p.id]
            return ""
        cover = _cb7hhv_87
        @arrow
        def _cb7hhv_88(r, p):
            v = FB.cellVal(db, p, r)
            if (((v == None) or (v == "")) or (Array.isArray(v) and (not v.length))) or (v == False):
                return None
            let inner
            if (p.type == "select") or (p.type == "status"):
                inner = chip(p, v)
            elif p.type == "multi":
                inner = v.map(lambda x: chip(p, x))
            elif p.type == "date":
                inner = h("span", {"class": "dchip", "text": UI.fmtDate(v)})
            else:
                inner = h("span", {"text": FB.show(db, p, v)})
            return h("div", {"class": "bprop"}, inner)
        propLine = _cb7hhv_88
        @arrow
        def _cb7hhv_89(r):
            c = cover(r)
            return h("div", {"class": "gcard", "onclick": lambda: peek(db, r.id)}, h("img", {"class": "gcov", "src": c, "alt": "", "loading": "lazy"}) if c else h("div", {"class": "gcov ph"}, ico("image")), h("div", {"class": "gb"}, h("b", {"text": FB.rowTitle(db, r)}), props.map(lambda p: propLine(r, p))))
        cards = rows.map(_cb7hhv_89)
        cards.push(h("button", {"class": "gcard gnew", "onclick": lambda: addRow(db, view)}, ico("plus"), "New"))
        return h("div", {"class": "gallery"}, cards)
    # a timeline: bars across days; drag a bar to move it
    def timelineView(db, view, rows, redraw):
        sp = FB.propBy(db, view.date) or db.props.find(lambda p: p.type == "date")
        ep = FB.propBy(db, view.end) if view.end else None
        if not sp:
            return h("p", {"class": "muted pad", "text": "Timelines need a date property. Add one."})
        DAY = 86400000
        PX = 30
        @arrow
        def _cb7hhv_90(iso):
            y, m, dd = iso.split("-").map(Number)
            return Math.round(Date.UTC(y, m - 1, dd) / DAY)
        dayOf = _cb7hhv_90
        @arrow
        def _cb7hhv_91(r):
            s = r.cells[sp.id]
            e = (ep and r.cells[ep.id]) or s
            return {"r": r, "s": dayOf(s), "e": Math.max(dayOf(e), dayOf(s))} if s else None
        items = rows.map(_cb7hhv_91).filter(Boolean).sort(lambda a, b: a.s - b.s)
        none = rows.length - items.length
        today = dayOf(FB.today())
        min = Math.min(today - 3, *([items[0].s - 2] if items.length else [today]))
        max = Math.max(today + 24, *items.map(lambda i: i.e + 3))
        span = (max - min) + 1
        ticks = []
        cfor let i = 0; i < span; i += 1:
            const dt = new Date((min + i) * DAY)
            ticks.push(h("div", {"class": ("tl-day" + (" today" if ((min + i) == today) else "")) + (" we" if ((dt.getUTCDay() == 0) or (dt.getUTCDay() == 6)) else ""), "style": ((("left:" + (i * PX)) + "px;width:") + PX) + "px"}, h("small", {"text": dt.toLocaleDateString(undefined, {"month": "short", "timeZone": "UTC"}) if ((dt.getUTCDate() == 1) or (i == 0)) else ""}), h("span", {"text": dt.getUTCDate()})))
        iso = lambda day: new Date(day * DAY).toISOString().slice(0, 10)
        @arrow
        def _cb7hhv_92(it, i):
            bar = h("div", {"class": "tl-bar", "style": ((("left:" + ((it.s - min) * PX)) + "px;width:") + Math.max(PX - 4, (((it.e - it.s) + 1) * PX) - 4)) + "px", "title": FB.rowTitle(db, it.r)}, h("span", {"text": FB.rowTitle(db, it.r)}))
            @arrow
            def _cb7hhv_93(ev):
                x0 = ev.clientX
                moved = 0
                dragged = False
                bar.setPointerCapture(ev.pointerId)
                @arrow
                def _cb7hhv_94(e2):
                    moved = Math.round((e2.clientX - x0) / PX)
                    if Math.abs(e2.clientX - x0) > 4:
                        dragged = True
                    bar.style.transform = ("translateX(" + (moved * PX)) + "px)"
                mv = _cb7hhv_94
                @arrow
                def _cb7hhv_95():
                    bar.removeEventListener("pointermove", mv)
                    bar.removeEventListener("pointerup", up)
                    if not dragged:
                        peek(db, it.r.id)
                        return
                    if moved:
                        const set = {[sp.name]: iso(it.s + moved)}
                        if ep and it.r.cells[ep.id]:
                            set[ep.name] = iso(it.e + moved)
                        FB.updateRow(db.id, it.r.id, set)
                    else:
                        redraw()
                up = _cb7hhv_95
                bar.addEventListener("pointermove", mv)
                bar.addEventListener("pointerup", up)
            bar.addEventListener("pointerdown", _cb7hhv_93)
            return h("div", {"class": "tl-row", "style": ("width:" + (span * PX)) + "px"}, bar)
        rowsEl = items.map(_cb7hhv_92)
        dprops = db.props.filter(lambda p: p.type == "date")
        @arrow
        def _cb7hhv_97(label, cur, key, allowNone):
            @arrow
            def _cb7hhv_98(e):
                if e.target.value:
                    view[key] = e.target.value
                else:
                    del view[key]
                FB.changed("db-edit", db.id)
            return h("select", {"class": "sel sm", "aria-label": label, "onchange": _cb7hhv_98}, ([h("option", {"value": "", "text": label + ": none"})] if allowNone else []).concat(dprops.map(lambda p: h("option", {"value": p.id, "selected": cur and (cur.id == p.id), "text": (label + ": ") + p.name}))))
        pick = _cb7hhv_97
        return h("div", {"class": "timeline"}, h("div", {"class": "tl-tools"}, pick("Start", sp, "date", False), pick("End", ep, "end", True), h("span", {"class": "muted sm", "text": none + " rows have no date"}) if none else None), h("div", {"class": "tl-scroll"}, h("div", {"class": "tl-grid", "style": ("width:" + (span * PX)) + "px"}, h("div", {"class": "tl-head"}, ticks), h("div", {"class": "tl-today", "style": ((("left:" + ((today - min) * PX)) + "px;width:") + PX) + "px"}), rowsEl)))
    # ---------- chart view ----------
    def chartView(db, view, rows, redraw):
        view.chart = view.chart or {}
        ch = view.chart
        cats = db.props.filter(lambda p: ["select", "status", "checkbox", "text", "date", "multi", "relation"].includes(p.type))
        nums = db.props.filter(lambda p: ((p.type == "number") or (p.type == "formula")) or (p.type == "rollup"))
        if not cats.length:
            return h("p", {"class": "muted pad", "text": "Charts need a select, status, date or checkbox column to group by."})
        by = (cats.find(lambda p: p.id == ch.by) or cats.find(lambda p: (p.type == "status") or (p.type == "select"))) or cats[0]
        meas = nums.find(lambda p: p.id == ch.measure)
        kind = ch.kind or "bar"
        @arrow
        def _cb7hhv_99(r):
            v = FB.cellVal(db, by, r)
            if by.type == "date":
                return String(v).slice(0, 7) if v else ""
            if Array.isArray(v):
                return v
            if by.type == "checkbox":
                return "Checked" if v else "Unchecked"
            return "" if (v == None) else String(v)
        keyOf = _cb7hhv_99
        totals = new Map()
        @arrow
        def _cb7hhv_100(r):
            k = keyOf(r)
            val = (Number(FB.cellVal(db, meas, r)) or 0) if meas else 1
            ((k if k.length else [""]) if Array.isArray(k) else [k]).forEach(lambda x: totals.set(x, (totals.get(x) or 0) + val))
        rows.forEach(_cb7hhv_100)
        data = [*totals.entries()]
        if by.options:
            const order = by.options.map(lambda o: o.name)
            data.sort(lambda a, b: (999 if (order.indexOf(a[0]) < 0) else order.indexOf(a[0])) - (999 if (order.indexOf(b[0]) < 0) else order.indexOf(b[0])))
        else:
            data.sort(lambda a, b: a[0].localeCompare(b[0]) if (by.type == "date") else (b[1] - a[1]))
        js(r"""data = data.slice(0, 24).map(([k, v]) => [k === '' ? 'None' : k, Math.round(v * 100) / 100]);""")
        js(r"""const sel = (label, cur, opts, key) => h('select', { class: 'sel sm', 'aria-label': label, onchange: (e) => { ch[key] = e.target.value; FB.changed('db-edit', db.id); } }, opts.map(([v, t]) => h('option', { value: v, selected: v === cur, text: t })));""")
        declare sel
        cv = h("canvas", {"class": "chartc", "role": "img", "aria-label": (("Chart of " + db.title) + " by ") + by.name})
        wrapEl = h("div", {"class": "chart"}, h("div", {"class": "tl-tools"}, sel("Group by", by.id, cats.map(lambda p: [p.id, "By " + p.name]), "by"), sel("Measure", meas.id if meas else "", [["", "Count of rows"]].concat(nums.map(lambda p: [p.id, "Sum of " + p.name])), "measure"), sel("Kind", kind, [["bar", "Bars"], ["pie", "Pie"], ["line", "Line"]], "kind")), cv)
        css = lambda n: getComputedStyle(document.documentElement).getPropertyValue(n).trim()
        PAL = ["#6fd42f", "#e8e8e8", "#9aa0a6", "#e0b340", "#8be84e", "#5b5b5b", "#c4c4c4", "#3f9a0c"]
        @arrow
        def _cb7hhv_102():
            r = wrapEl.getBoundingClientRect()
            Wd = Math.max(320, r.width or 600)
            Hd = 320
            dpr = root.devicePixelRatio or 1
            cv.width = Wd * dpr
            cv.height = Hd * dpr
            cv.style.width = Wd + "px"
            cv.style.height = Hd + "px"
            g = cv.getContext("2d")
            g.setTransform(dpr, 0, 0, dpr, 0, 0)
            g.clearRect(0, 0, Wd, Hd)
            text = css("--text") or "#fff"
            muted = css("--muted") or "#888"
            line = css("--line") or "#333"
            g.font = "12px " + getComputedStyle(document.body).fontFamily
            max = Math.max(1, *data.map(lambda x: x[1]))
            total = data.reduce(lambda s, x: s + x[1], 0) or 1
            if not data.length:
                g.fillStyle = muted
                g.fillText("No data to show", 20, 30)
                return
            if kind == "pie":
                const cx = Hd / 2
                const cy = Hd / 2
                const R = (Hd / 2) - 24
                let a0 = (-Math.PI) / 2
                js(r"""data.forEach(([k, v], i) => { const a1 = a0 + v / total * Math.PI * 2; g.beginPath(); g.moveTo(cx, cy); g.arc(cx, cy, R, a0, a1); g.closePath(); g.fillStyle = PAL[i % PAL.length]; g.fill(); g.strokeStyle = css('--panel') || '#000'; g.lineWidth = 2; g.stroke(); a0 = a1; });""")
                js(r"""data.forEach(([k, v], i) => { g.fillStyle = PAL[i % PAL.length]; g.fillRect(Hd + 10, 24 + i * 20, 12, 12); g.fillStyle = text; g.fillText(k + ': ' + v + ' (' + Math.round(v / total * 100) + '%)', Hd + 30, 34 + i * 20); });""")
                return
            left = 44
            bottom = Hd - 46
            top = 16
            w = (Wd - left) - 16
            g.strokeStyle = line
            g.fillStyle = muted
            cfor let i = 0; i <= 4; i += 1:
                const y = bottom - (((bottom - top) * i) / 4)
                g.beginPath()
                g.moveTo(left, y)
                g.lineTo(left + w, y)
                g.stroke()
                g.fillText(String(Math.round(((max * i) / 4) * 100) / 100), 4, y + 4)
            bw = w / data.length
            js(r"""const pts = data.map(([k, v], i) => [left + bw * i + bw / 2, bottom - (bottom - top) * v / max]);""")
            declare pts
            if kind == "line":
                g.strokeStyle = PAL[0]
                g.lineWidth = 3
                g.beginPath()
                js(r"""pts.forEach(([x, y], i) => (i ? g.lineTo(x, y) : g.moveTo(x, y)));""")
                g.stroke()
                js(r"""pts.forEach(([x, y]) => { g.fillStyle = PAL[0]; g.beginPath(); g.arc(x, y, 4, 0, 7); g.fill(); });""")
            else:
                js(r"""data.forEach(([k, v], i) => { const bh = (bottom - top) * v / max; g.fillStyle = PAL[0]; const x = left + bw * i + bw * 0.15, ww = bw * 0.7; g.beginPath(); if (g.roundRect) g.roundRect(x, bottom - bh, ww, bh, 6); else g.rect(x, bottom - bh, ww, bh); g.fill(); g.fillStyle = text; g.textAlign = 'center'; g.fillText(String(v), x + ww / 2, bottom - bh - 6); });""")
            g.textAlign = "center"
            g.fillStyle = muted
            js(r"""data.forEach(([k], i) => { const t = k.length > 12 ? k.slice(0, 11) + '…' : k; g.fillText(t, left + bw * i + bw / 2, bottom + 18); });""")
        paint = _cb7hhv_102
        @arrow
        def _cb7hhv_103():
            if wrapEl.isConnected:
                paint()
        setTimeout(_cb7hhv_103, 0)
        return wrapEl
    # ---------- calendar file (.ics) ----------
    def exportIcs(db, view):
        sp = FB.propBy(db, view.date) or db.props.find(lambda p: p.type == "date")
        if not sp:
            return UI.toast("Add a date column first.", {"bad": True})
        ep = FB.propBy(db, view.end) if view.end else None
        fmt = lambda iso: iso.replace(regex("-", "g"), "")
        @arrow
        def _cb7hhv_104(iso):
            x = new Date(iso + "T12:00:00")
            x.setDate(x.getDate() + 1)
            return FB.iso(x)
        next = _cb7hhv_104
        esc = lambda s: String(s).replace(regex("([,;\\\\])", "g"), "\\$1").replace(regex("\\n", "g"), "\\n")
        lines = ["BEGIN:VCALENDAR", "VERSION:2.0", "PRODID:-//Flowbin//EN", "CALSCALE:GREGORIAN"]
        n = 0
        for r in db.rows:
            const s = r.cells[sp.id]
            if not s:
                continue
            const e = (ep and r.cells[ep.id]) or s
            lines.push("BEGIN:VEVENT", ("UID:" + r.id) + "@flowbin", ("DTSTAMP:" + new Date().toISOString().replace(regex("[-:]", "g"), "").slice(0, 15)) + "Z", "DTSTART;VALUE=DATE:" + fmt(s), "DTEND;VALUE=DATE:" + fmt(next(s if (e < s) else e)), "SUMMARY:" + esc(FB.rowTitle(db, r)), "END:VEVENT")
            n += 1
        lines.push("END:VCALENDAR")
        UI.saveToDisk(db.title.replace(regex("[^\\w .-]+", "g"), "") + ".ics", lines.join("\r\n") + "\r\n", "text/calendar")
        UI.toast(("Exported " + n) + " events.")
    # ---------- publish: a form anyone can fill in and a read-only JSON address (Flowbin Cloud) ----------
    async def _cb7hhv_105(db):
        c = FB.cloud
        let cur
        try:
            cur = (await c.api(("/api/w/" + c.wid) + "/pubdb")).items.find(lambda x: x.db == db.id)
        except Exception as e:
            return UI.toast(e.message, {"bad": True})
        usable = db.props.filter(lambda p: not ["formula", "rollup", "relation"].includes(p.type))
        chosen = new Set(cur.fields if cur else usable.map(lambda p: p.id))
        title = h("input", {"class": "inp", "value": cur.title if cur else db.title, "placeholder": "Form title", "aria-label": "Form title"})
        intro = h("input", {"class": "inp", "value": cur.intro if cur else "", "placeholder": "A short introduction (optional)", "aria-label": "Introduction"})
        thanks = h("input", {"class": "inp", "value": (cur.thanks or "") if cur else "", "placeholder": "Message shown after sending (optional)", "aria-label": "Thank you message"})
        hook = h("input", {"class": "inp", "value": (cur.webhook or "") if cur else "", "placeholder": "https:// address to call for every new row (optional)", "aria-label": "Webhook address"})
        form = h("input", {"type": "checkbox", "id": "pdform"})
        form.checked = (not (not cur.form)) if cur else True
        api = h("input", {"type": "checkbox", "id": "pdapi"})
        api.checked = (not (not cur.api)) if cur else False
        out = h("div", {"class": "form"})
        @arrow
        def _cb7hhv_106(it):
            out.textContent = ""
            if not it:
                return
            base = location.origin
            if it.form:
                out.append(h("p", {"class": "muted sm", "text": "Form link"}), h("div", {"class": "recbox sm", "text": (base + "/f/") + it.token}), h("p", {"class": "muted sm", "text": "Embed it in a site"}), h("pre", {"class": "code", "text": ((("<iframe src=\"" + base) + "/f/") + it.token) + "\" width=\"100%\" height=\"520\" style=\"border:0\"></iframe>"}))
            if it.form:
                const names = db.props.filter(lambda p: it.fields.includes(p.id))
                const first = names[0].name if names[0] else "Name"
                const clip = ((((("javascript:(function(){var s=getSelection().toString();fetch('" + base) + "/api/form/") + it.token) + "',{method:'POST',headers:{'content-type':'application/json'},body:JSON.stringify({values:{'") + first.replace(regex("'", "g"), "")) + "':document.title,URL:location.href,Notes:s}})}).then(function(r){return r.json()}).then(function(d){alert(d.ok?'Saved to Flowbin':(d.error||'Could not save'))})})();"
                out.append(h("p", {"class": "muted sm", "text": "Send rows from anywhere (a webhook, a script or a service)"}), h("pre", {"class": "code", "text": ((((("curl -X POST " + base) + "/api/form/") + it.token) + " -H \"content-type: application/json\" -d '{\"values\": {") + names.slice(0, 3).map(lambda p: (("\"" + p.name) + "\": ") + ("1" if (p.type == "number") else "\"value\"")).join(", ")) + "}}'"}), h("p", {"class": "muted sm", "text": ("Web clipper: drag this to your bookmarks bar, then click it on any page to save the title, address and your selection (columns are matched by name: " + first) + ", URL and Notes)"}), h("a", {"class": "btn sm", "href": clip, "onclick": lambda e: e.preventDefault(), "draggable": "true"}, ico("link"), "Save to " + db.title))
            if it.api:
                out.append(h("p", {"class": "muted sm", "text": "JSON address (read only, any site can fetch it). Add ?Stage=Done, ?q=text, ?sort=Name&order=desc or ?fields=Name,Stage to narrow it"}), h("div", {"class": "recbox sm", "text": (base + "/api/db/") + it.token}), h("pre", {"class": "code", "text": ((("fetch('" + base) + "/api/db/") + it.token) + "').then(r => r.json()).then(data => console.log(data.rows))"}))
        draw = _cb7hhv_106
        draw(cur)
        @arrow
        def _cb7hhv_107(p):
            cb = h("input", {"type": "checkbox"})
            cb.checked = chosen.has(p.id)
            @arrow
            def _cb7hhv_108():
                if cb.checked:
                    chosen.add(p.id)
                else:
                    chosen.delete(p.id)
            cb.addEventListener("change", _cb7hhv_108)
            return h("label", {"class": "flab inline"}, cb, h("span", {"text": ((p.name + " (") + p.type) + ")"}))
        @arrow
        def _cb7hhv_111(close):
            @arrow
            async def _cb7hhv_112():
                await c.api(("/api/w/" + c.wid) + "/pubdb", "POST", {"db": db.id, "form": False, "api": False})
                UI.toast("Stopped publishing.")
                close()
            @arrow
            async def _cb7hhv_113():
                try:
                    const r = await c.api(("/api/w/" + c.wid) + "/pubdb", "POST", {"db": db.id, "form": form.checked, "api": api.checked, "fields": [*chosen], "title": title.value, "intro": intro.value, "thanks": thanks.value, "webhook": hook.value})
                    cur = r.item
                    draw(cur)
                    UI.toast("Published.")
                except Exception as e:
                    UI.toast(e.message, {"bad": True})
            return [h("button", {"class": "btn danger", "text": "Stop publishing", "onclick": _cb7hhv_112}) if cur else None, h("span", {"class": "grow"}), h("button", {"class": "btn", "text": "Close", "onclick": close}), h("button", {"class": "btn pri", "text": "Save and publish", "onclick": _cb7hhv_113})]
        UI.modal(("Publish \"" + db.title) + "\"", h("div", {"class": "form"}, h("label", {"class": "flab inline"}, form, h("span", {"text": "Public form: anyone with the link can add a row"})), h("label", {"class": "flab inline"}, api, h("span", {"text": "JSON address: anyone can read the rows"})), title, intro, thanks, hook, h("h4", {"text": "Fields on the form"}), h("div", {"class": "fieldpick"}, usable.map(_cb7hhv_107)), out), {"wide": True, "footer": _cb7hhv_111})
    UI.publishDb = _cb7hhv_105
    def listView(db, view, rows):
        props = visibleProps(db, view).slice(0, 4)
        done = db.props.find(lambda p: p.type == "checkbox")
        st = db.props.find(lambda p: p.type == "status")
        @arrow
        def _cb7hhv_115(r):
            @arrow
            def _cb7hhv_116(p):
                v = r.cells[p.id]
                if (((v == None) or (v == "")) or (Array.isArray(v) and (not v.length))) or (v == False):
                    return None
                return chip(p, v) if ((p.type == "select") or (p.type == "status")) else (v.map(lambda x: chip(p, x)) if (p.type == "multi") else (h("span", {"class": "dchip" + (" late" if ((v < FB.today()) and (not ((st and v) and (r.cells[st.id] == "Done")))) else ""), "text": UI.fmtDate(v)}) if (p.type == "date") else h("span", {"class": "lp", "text": FB.show(db, p, v)})))
            return h("div", {"class": "lrow", "data-row": r.id}, h("span", {}, cell(db, done, r)) if done else (h("button", {"class": "lcheck" + (" on" if (r.cells[st.id] == st.options[st.options.length - 1].name) else ""), "title": "Mark done", "aria-label": "Toggle done", "onclick": lambda: FB.updateRow(db.id, r.id, {[st.name]: st.options[0].name if (r.cells[st.id] == st.options[st.options.length - 1].name) else st.options[st.options.length - 1].name})}, ico("check")) if st else None), h("button", {"class": "ltitle", "onclick": lambda: peek(db, r.id), "text": FB.rowTitle(db, r)}), h("span", {"class": "lprops"}, props.filter(lambda p: p.id != (done and done.id)).map(_cb7hhv_116)), h("button", {"class": "ibtn", "title": "Delete row", "aria-label": "Delete row", "onclick": lambda: FB.deleteRows(db.id, [r.id])}, ico("trash")))
        return h("div", {"class": "list"}, rows.map(_cb7hhv_115).concat(h("button", {"class": "addrow", "onclick": lambda: addRow(db, view)}, ico("plus"), "New")))
    def calendarView(db, view, rows, redraw):
        dp = FB.propBy(db, view.date) or db.props.find(lambda p: p.type == "date")
        if not dp:
            return h("p", {"class": "muted pad", "text": "Calendars need a date property. Add one."})
        cur = new Date(view._m) if view._m else new Date()
        cur.setDate(1)
        cur.setHours(12)
        y = cur.getFullYear()
        m = cur.getMonth()
        first = new Date(y, m, 1, 12)
        start = new Date(first)
        start.setDate(1 - first.getDay())
        @arrow
        def _cb7hhv_117(d):
            n = new Date(y, m + d, 1, 12)
            view._m = n.getTime()
            redraw()
        nav = _cb7hhv_117
        days = []
        cfor let i = 0; i < 42; i += 1:
            const d = new Date(start)
            d.setDate(start.getDate() + i)
            days.push(d)
        @arrow
        def _cb7hhv_118():
            del view._m
            redraw()
        @arrow
        def _cb7hhv_119(d):
            iso = FB.iso(d)
            items = rows.filter(lambda r: r.cells[dp.id] == iso)
            @arrow
            def _cb7hhv_120():
                addRow(db, view, {[dp.name]: iso})
            c = h("div", {"class": ("cald" + (" out" if (d.getMonth() != m) else "")) + (" today" if (iso == FB.today()) else "")}, h("span", {"class": "dn", "text": d.getDate()}), items.slice(0, 4).map(lambda r: h("button", {"class": "calc", "onclick": lambda: peek(db, r.id), "text": FB.rowTitle(db, r)})), h("small", {"class": "muted", "text": ("+" + (items.length - 4)) + " more"}) if (items.length > 4) else None, h("button", {"class": "caladd", "title": "Add on " + iso, "aria-label": "Add on " + iso, "onclick": _cb7hhv_120}, ico("plus")))
            c.addEventListener("dragover", lambda e: e.preventDefault())
            return c
        return h("div", {"class": "cal"}, h("div", {"class": "calnav"}, h("button", {"class": "ibtn", "title": "Previous month", "aria-label": "Previous month", "onclick": lambda: nav(-1)}, ico("arrow-left")), h("b", {"text": first.toLocaleDateString(undefined, {"month": "long", "year": "numeric"})}), h("button", {"class": "ibtn", "title": "Next month", "aria-label": "Next month", "onclick": lambda: nav(1)}, ico("arrow-right")), h("button", {"class": "btn sm", "text": "Today", "onclick": _cb7hhv_118})), h("div", {"class": "calgrid"}, ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"].map(lambda d: h("div", {"class": "calh", "text": d})), days.map(_cb7hhv_119)))
    # ---------- CSV in ----------
    def importCsvRows(db):
        inp = h("input", {"type": "file", "accept": ".csv,text/csv", "style": "display:none"})
        document.body.append(inp)
        @arrow
        async def _cb7hhv_121():
            try:
                const t = await inp.files[0].text()
                const rows = FB.parseCSV(t)
                if rows.length < 2:
                    raise new Error("That file has no rows.")
                const head = rows[0]
                @arrow
                def _cb7hhv_122(r):
                    o = {}
                    @arrow
                    def _cb7hhv_123(hd, i):
                        if (r[i] != None) and (r[i] != ""):
                            o[hd] = r[i]
                    head.forEach(_cb7hhv_123)
                    return o
                const out = rows.slice(1).map(_cb7hhv_122)
                const added = FB.addRows(db.id, out).length
                UI.toast(("Imported " + added) + " rows. Columns are matched by name.")
            except Exception as e:
                UI.toast(e.message, {"bad": True})
            inp.remove()
        inp.addEventListener("change", _cb7hhv_121)
        inp.click()
    # ---------- the whole database block ----------
    def _cb7hhv_124(dbId, o):
        o = o or {}
        wrap = h("div", {"class": "dbblock" + (" embedded" if o.embedded else "")})
        search = ""
        viewId = o.viewId
        sel = new Set()
        collapsed = new Set()
        @arrow
        def _cb7hhv_125():
            db = FB.get(dbId)
            if (not db) or (db.type != "database"):
                wrap.textContent = ""
                wrap.append(h("p", {"class": "muted pad", "text": "This database is gone."}))
                return
            view = db.views.find(lambda v: v.id == viewId) or db.views[0]
            viewId = view.id
            rows = FB.query(db.id, {"filters": view.filters, "sorts": view.sorts, "search": search})
            @arrow
            def _cb7hhv_128(v):
                @arrow
                def _cb7hhv_129():
                    viewId = v.id
                    draw()
                @arrow
                def _cb7hhv_130(e):
                    e.preventDefault()
                    viewMenu(e.currentTarget, v)
                return h("button", {"class": "vtab" + (" on" if (v.id == view.id) else ""), "role": "tab", "aria-selected": "true" if (v.id == view.id) else "false", "onclick": _cb7hhv_129, "oncontextmenu": _cb7hhv_130}, ico({"table": "table", "board": "columns-3", "list": "list", "calendar": "calendar", "gallery": "image", "timeline": "clock", "chart": "layout-grid"}[v.type] or "table"), v.name)
            tabs = h("div", {"class": "vtabs", "role": "tablist"}, db.views.map(_cb7hhv_128), h("button", {"class": "ibtn", "title": "Add a view", "aria-label": "Add a view", "onclick": lambda e: addView(e.currentTarget)}, ico("plus")))
            @arrow
            def _cb7hhv_131(e):
                view.group = e.target.value
                FB.changed("db-edit", db.id)
            @arrow
            def _cb7hhv_132(e):
                if e.target.value:
                    view.groupBy = e.target.value
                else:
                    del view.groupBy
                collapsed.clear()
                FB.changed("db-edit", db.id)
            @arrow
            def _cb7hhv_133(e):
                search = e.target.value
                pos = e.target.selectionStart
                draw()
                n = wrap.querySelector(".srch")
                n.focus()
                n.setSelectionRange(pos, pos)
            @arrow
            def _cb7hhv_134():
                r = addRow(db, view)
                if view.type != "table":
                    peek(db, r.id)
            tools = h("div", {"class": "dbtools"}, tabs, h("span", {"class": "grow"}), h("select", {"class": "sel sm", "aria-label": "Group by", "onchange": _cb7hhv_131}, db.props.filter(lambda p: (p.type == "select") or (p.type == "status")).map(lambda p: h("option", {"value": p.id, "selected": p.id == view.group, "text": "Group: " + p.name}))) if (view.type == "board") else None, h("select", {"class": "sel sm", "aria-label": "Group by", "onchange": _cb7hhv_132}, [h("option", {"value": "", "text": "Group: none"})].concat(db.props.filter(lambda p: ["select", "status", "checkbox", "text", "number", "date", "relation"].includes(p.type)).map(lambda p: h("option", {"value": p.id, "selected": p.id == view.groupBy, "text": "Group: " + p.name})))) if (view.type == "table") else None, h("input", {"class": "inp sm srch", "placeholder": "Search...", "value": search, "aria-label": "Search rows", "oninput": _cb7hhv_133}), h("button", {"class": "btn sm" + (" on" if (view.filters or []).length else ""), "onclick": lambda e: ruleEditor(db, view, e.currentTarget, "filters")}, ico("filter"), "Filter" + (((" (" + view.filters.length) + ")") if (view.filters or []).length else "")), h("button", {"class": "btn sm" + (" on" if (view.sorts or []).length else ""), "onclick": lambda e: ruleEditor(db, view, e.currentTarget, "sorts")}, ico("arrow-up-down"), "Sort"), h("button", {"class": "ibtn", "title": "Database options", "aria-label": "Database options", "onclick": lambda e: dbMenu(e.currentTarget, db, view)}, ico("ellipsis")), h("button", {"class": "btn sm pri", "onclick": _cb7hhv_134}, ico("plus"), "New"))
            for id in [*sel]:
                if not db.rows.some(lambda r: r.id == id):
                    sel.delete(id)
            content = boardView(db, view, rows) if (view.type == "board") else (listView(db, view, rows) if (view.type == "list") else (calendarView(db, view, rows, draw) if (view.type == "calendar") else (galleryView(db, view, rows) if (view.type == "gallery") else (timelineView(db, view, rows, draw) if (view.type == "timeline") else (chartView(db, view, rows, draw) if (view.type == "chart") else tableView(db, view, rows, o.embedded, {"sel": sel, "redraw": draw, "collapsed": collapsed}))))))
            keep = wrap.querySelector(".dbbody")
            sl = [keep.scrollLeft, keep.scrollTop] if keep else [0, 0]
            wrap.textContent = ""
            if o.embedded:
                wrap.append(h("div", {"class": "dbtitle"}, UI.pageIcon(db), h("a", {"href": "#/p/" + db.id, "text": db.title})))
            wrap.append(tools, ((view.type == "table") and bulkBar(db, view, sel, draw)) or document.createComment(""), h("div", {"class": "dbbody"}, content))
            nb = wrap.querySelector(".dbbody")
            nb.scrollLeft = sl[0]
            nb.scrollTop = sl[1]
        draw = _cb7hhv_125
        js(r"""const addView = (anchor) => UI.menu(anchor, [['table', 'Table', 'table'], ['board', 'Board', 'columns-3'], ['list', 'List', 'list'], ['calendar', 'Calendar', 'calendar'], ['gallery', 'Gallery', 'image'], ['timeline', 'Timeline', 'clock'], ['chart', 'Chart', 'layout-grid']].map(([t, n, i]) => ({ label: n, icon: i, onclick: () => { const db = FB.get(dbId); const v = { id: FB.uid('v'), name: n, type: t, sorts: [], filters: [] }; if (t === 'board') { const g = db.props.find((p) => p.type === 'status' || p.type === 'select'); if (!g) return UI.toast('Add a select or status property first.', { bad: true }); v.group = g.id; } if (t === 'calendar' || t === 'timeline') { const d = db.props.find((p) => p.type === 'date'); if (!d) return UI.toast('Add a date property first.', { bad: true }); v.date = d.id; } db.views.push(v); viewId = v.id; FB.changed('db-edit', db.id); } })));""")
        declare addView
        @arrow
        def _cb7hhv_137(anchor, v):
            @arrow
            async def _cb7hhv_138():
                n = await UI.ask("Rename view", "Name", v.name)
                if n and n.trim():
                    v.name = n.trim()
                    FB.changed("db-edit", dbId)
            @arrow
            def _cb7hhv_139():
                db = FB.get(dbId)
                db.views = db.views.filter(lambda x: x.id != v.id)
                viewId = db.views[0].id
                FB.changed("db-edit", dbId)
            return UI.menu(anchor, [{"label": "Rename view", "icon": "pencil", "onclick": _cb7hhv_138}, {"label": "Delete view", "icon": "trash", "danger": True, "disabled": FB.get(dbId).views.length < 2, "onclick": _cb7hhv_139}])
        viewMenu = _cb7hhv_137
        @arrow
        def _cb7hhv_142(anchor, db, view):
            @arrow
            def _cb7hhv_143():
                view.hidden = []
                FB.changed("db-edit", db.id)
            @arrow
            def _cb7hhv_144():
                FB.writeFile(db.title.replace(regex("[^\\w .-]+", "g"), "") + ".csv", FB.toCSV(db))
                UI.toast("Saved in Files.")
            return UI.menu(anchor, [{"label": "Add property", "icon": "plus", "onclick": lambda: addPropDialog(db)}, {"label": "Import rows from CSV", "icon": "upload", "onclick": lambda: importCsvRows(db)}, {"label": "Export calendar (.ics)", "icon": "calendar", "disabled": not db.props.some(lambda p: p.type == "date"), "onclick": lambda: exportIcs(db, view)}, {"label": "Publish a form or JSON address", "icon": "globe", "onclick": lambda: UI.publishDb(db)} if ((FB.cloud and (FB.cloud.mode == "cloud")) and (not FB.cloud.readOnly())) else {"sep": True}, {"label": "Show hidden properties", "icon": "eye", "disabled": not (view.hidden or []).length, "onclick": _cb7hhv_143}, {"sep": True}, {"label": "Export as CSV", "icon": "download", "onclick": lambda: UI.saveToDisk(db.title.replace(regex("[^\\w .-]+", "g"), "") + ".csv", FB.toCSV(db), "text/csv")}, {"label": "Save CSV in Files", "icon": "file", "onclick": _cb7hhv_144}])
        dbMenu = _cb7hhv_142
        draw()
        @arrow
        def _cb7hhv_145(k, info):
            if not wrap.isConnected:
                if wrap._seen:
                    off()
                return
            wrap._seen = True
            if k == "quiet":
                return
            if (((((document.activeElement and wrap.contains(document.activeElement)) and regex("INPUT|TEXTAREA|SELECT", "").test(document.activeElement.tagName)) and (k == "db-rows")) and wrap.contains(document.activeElement)) and (document.activeElement.type != "checkbox")) and (document.activeElement.type != "date"):
                # keep typing
                pass
            if ["db-rows", "db-edit", "restore", "page-edit", "page-trash"].includes(k) and (((info == dbId) or (k == "restore")) or (not info)):
                const a = document.activeElement
                if ((a and wrap.contains(a)) and a.matches("input[type=text],input:not([type]),input[type=number],input[type=email]")) and (k == "db-rows"):
                    return
                draw()
        off = FB.subscribe(_cb7hhv_145)
        return wrap
    UI.dbView = _cb7hhv_124
_cb7hhv_1(window if ((typeof(window)) != "undefined") else globalThis)
