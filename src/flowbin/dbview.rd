# radix: js
# Flowbin database views (Unlicense / CC0): table, board, list and calendar over the same rows, with filters, sorting and a row page.
def fn_root_7hhv(root):
    use strict
    FB = root.Flowbin
    UI = FB.ui
    h = UI.h
    ico = UI.ico
    TYPE_ICON = {"relation": "link", "rollup": "hash", "formula": "zap", "title": "type", "text": "align-left", "number": "hash", "select": "circle-dot", "multi": "tags", "status": "circle-dot", "date": "calendar", "checkbox": "check-square", "url": "link", "email": "mail"}
    OPS = {"text": [["contains", "contains"], ["not_contains", "does not contain"], ["is", "is"], ["empty", "is empty"], ["not_empty", "is not empty"]], "number": [["is", "="], ["gt", ">"], ["lt", "<"], ["gte", ">="], ["lte", "<="], ["empty", "is empty"], ["not_empty", "is not empty"]], "select": [["is", "is"], ["is_not", "is not"], ["empty", "is empty"], ["not_empty", "is not empty"]], "date": [["on", "is"], ["before", "is before"], ["after", "is after"], ["empty", "is empty"], ["not_empty", "is not empty"]], "checkbox": [["checked", "is checked"], ["unchecked", "is not checked"]]}
    def opsFor(t):
        return OPS.select if t == "select" or t == "status" or t == "multi" else OPS[t] or OPS.text
    NOVAL = Set(["empty", "not_empty", "checked", "unchecked"])
    def optColor(prop, name):
        def find_x(x):
            return x.name == name
        o = (prop.options or []).find(find_x)
        return o.color if o else "gray"
    def chip(prop, name, onx):
        def onclick_2(e):
            e.stopPropagation()
            onx()
        return h("span", {"class": "tagc c-" + optColor(prop, name)}, name, h("button", {"class": "tx", "title": "Remove", "aria-label": "Remove " + name, "onclick": onclick_2}, "×") if onx else None)
    # ---------- one editable cell ----------
    def cell(db, prop, row, o):
        o = o or {}
        v = row.cells[prop.id]
        if prop.type == "rollup":
            val = FB.cellVal(db, prop, row)
            return h("span", {"class": "cfx", "text": val.join(", ") if Array.isArray(val) else String("" if val == None else val)})
        if prop.type == "relation":
            rows = FB.linkedRows(db, prop, row)
            t = FB.get(prop.db)
            def onclick_3():
                return pickRelation(b, db, prop, row)
            def map_r(r):
                return h("span", {"class": "tagc c-gray", "text": r.cells.title or "Untitled"})
            const b = h("button", {"class": "cpick", "aria-label": prop.name, "onclick": onclick_3}, rows.map(map_r) if rows.length else h("span", {"class": "cph", "text": ("" if o.compact else "Link rows") if t else "Pick a database in the column settings"}))
            return b
        if prop.type == "formula":
            r = FB.formula.evaluate(db, prop, row)
            return h("span", {"class": "cfx" + (" err" if r.error else ""), "title": r.error or prop.expr, "text": "Error" if r.error else (("Yes" if r.value else "No") if typeof(r.value) == "boolean" else String("" if r.value == None else r.value))})
        def set(val):
            FB.updateRow(db.id, row.id, {[prop.id]: val})
        def commit(inp):
            const val = inp.value
            if prop.type == "number":
                n = None if val == "" else Number(val)
                if n != v:
                    set(n)
            elif val != (v or ""):
                set(val)
        switch prop.type:
            case "title", "text", "url", "email":
                block:
                    const i = h("input", {"class": "cin" + (" ctitle" if prop.type == "title" else ""), "value": v or "", "placeholder": "Untitled" if prop.type == "title" else "", "aria-label": prop.name, "type": "email" if prop.type == "email" else "text"})
                    def on_change():
                        return commit(i)
                    i.addEventListener("change", on_change)
                    def on_keydown(e):
                        if e.key == "Enter":
                            i.blur()
                    i.addEventListener("keydown", on_keydown)
                    return i
            case "number":
                block:
                    const i = h("input", {"class": "cin num", "type": "number", "value": "" if v == None else v, "aria-label": prop.name})
                    def on_change_2():
                        return commit(i)
                    i.addEventListener("change", on_change_2)
                    return i
            case "date":
                block:
                    const i = h("input", {"class": "cin", "type": "date", "value": v or "", "aria-label": prop.name})
                    def on_change_3():
                        return set(i.value)
                    i.addEventListener("change", on_change_3)
                    return i
            case "checkbox":
                block:
                    const i = h("input", {"type": "checkbox", "class": "ccheck", "aria-label": prop.name})
                    i.checked = not not v
                    def on_change_4():
                        return set(i.checked)
                    i.addEventListener("change", on_change_4)
                    return i
            case "select", "status":
                block:
                    def onclick_4():
                        return pickOne(b, db, prop, v, set)
                    const b = h("button", {"class": "cpick", "aria-label": prop.name, "onclick": onclick_4}, chip(prop, v) if v else h("span", {"class": "cph", "text": "" if o.compact else "Empty"}))
                    return b
            case "multi":
                block:
                    def onclick_5():
                        return pickMany(b, db, prop, v or [], set)
                    def map_x(x):
                        return chip(prop, x)
                    const b = h("button", {"class": "cpick", "aria-label": prop.name, "onclick": onclick_5}, (v or []).map(map_x) if (v or []).length else h("span", {"class": "cph", "text": "" if o.compact else "Empty"}))
                    return b
        return h("span", {"text": String("" if v == None else v)})
    def pickRelation(anchor, db, prop, row):
        t = FB.get(prop.db)
        if not t or t.type != "database":
            return UI.toast("This relation does not point to a database any more.", {"bad": True})
        cur = row.cells[prop.id] or []
        def map_r_2(r):
            def onclick_6():
                def keep_x(x):
                    return x != r.id
                return FB.updateRow(db.id, row.id, {[prop.id]: cur.filter(keep_x) if cur.includes(r.id) else cur.concat(r.id)})
            return {"label": r.cells.title or "Untitled", "checked": cur.includes(r.id), "onclick": onclick_6}
        items = t.rows.slice(0, 60).map(map_r_2)
        UI.menu(anchor, items if items.length else [{"label": "The linked database has no rows yet", "disabled": True}])
    def newOption(db, prop, after):
        def then_name(name):
            if not name or not name.trim():
                return
            def any_o(o):
                return o.name.toLowerCase() == name.trim().toLowerCase()
            if not prop.options.some(any_o):
                prop.options.push({"name": name.trim(), "color": FB.COLORS[(prop.options.length + 1) % FB.COLORS.length]})
                FB.changed("db-edit", db.id)
            after(name.trim())
        UI.ask("New option", "Option name", "", "Add").then(then_name)
    def pickOne(anchor, db, prop, cur, set):
        if prop.name == "Assignee" and FB.cloud and FB.cloud.mode == "cloud":
            for p in FB.cloud.members.people:
                def any_o_2(o):
                    return o.name == p.username
                if not prop.options.some(any_o_2):
                    prop.options.push({"name": p.username, "color": "green"})
            for a in FB.cloud.members.agents:
                def any_o_3(o):
                    return o.name == a.slug
                if not prop.options.some(any_o_3):
                    prop.options.push({"name": a.slug, "color": "gray"})
        def map_o(o):
            def onclick_7():
                return set(o.name)
            return {"label": o.name, "checked": o.name == cur, "onclick": onclick_7}
        def onclick_8():
            return newOption(db, prop, set)
        def onclick_9():
            return set("")
        UI.menu(anchor, prop.options.map(map_o).concat([{"sep": True}, {"label": "New option...", "icon": "plus", "onclick": onclick_8}]).concat([{"label": "Clear", "icon": "x", "onclick": onclick_9}] if cur else []))
    def pickMany(anchor, db, prop, cur, set):
        def map_o_2(o):
            def onclick_10():
                def keep_x_2(x):
                    return x != o.name
                return set(cur.filter(keep_x_2) if cur.includes(o.name) else cur.concat(o.name))
            return {"label": o.name, "checked": cur.includes(o.name), "onclick": onclick_10}
        def onclick_11():
            def new_option_fn_n(n):
                return set(cur.concat(n))
            return newOption(db, prop, new_option_fn_n)
        UI.menu(anchor, prop.options.map(map_o_2).concat([{"sep": True}, {"label": "New option...", "icon": "plus", "onclick": onclick_11}]))
    # ---------- a row's own page ----------
    def peek(db, rowId):
        def find_r(r):
            return r.id == rowId
        row = db.rows.find(find_r)
        if not row:
            return
        props = h("div", {"class": "peekprops"})
        title = h("input", {"class": "peektitle", "value": row.cells.title or "", "placeholder": "Untitled", "aria-label": "Title"})
        def on_change_5():
            return FB.updateRow(db.id, row.id, {"title": title.value}, True) and FB.changed("db-rows", db.id)
        title.addEventListener("change", on_change_5)
        for p in db.props:
            if p.type != "title" and not (UI.peekHide and UI.peekHide(db, p)):
                props.append(h("div", {"class": "peekrow"}, h("label", {}, ico(TYPE_ICON[p.type] or "dot"), p.name), h("div", {"class": "peekval"}, cell(db, p, row))))
        ta = h("textarea", {"class": "peekbody", "placeholder": "Write notes for this row (Keydown works here)...", "aria-label": "Notes", "rows": 10})
        ta.value = row.body or ""
        def on_input():
            row.body = ta.value
            row.updated = Date.now()
            FB.changed("quiet")
        ta.addEventListener("input", on_input)
        def footer_2(close):
            async def onclick_12():
                if await UI.confirm("Delete this row?", "It will be removed from " + db.title + ".", "Delete", True):
                    FB.deleteRows(db.id, [row.id])
                    close()
            def onclick_13():
                def keep_p(p):
                    return not ["formula", "rollup", "relation"].includes(p.type)
                def map_p(p):
                    return [p.id, row.cells[p.id]]
                FB.addRows(db.id, [Object.assign({"_body": row.body or ""}, Object.fromEntries(db.props.filter(keep_p).map(map_p)))])
                close()
                UI.toast("Row duplicated.")
            return [h("button", {"class": "btn danger", "onclick": onclick_12}, ico("trash"), "Delete"), h("button", {"class": "btn", "onclick": onclick_13}, ico("copy"), "Duplicate"), h("button", {"class": "btn pri", "text": "Done", "onclick": close})]
        UI.modal(db.title, [title, UI.peekExtras(db, row) if UI.peekExtras else None, props, ta], {"wide": True, "footer": footer_2})
    UI.peekRow = peek
    # ---------- filter + sort editor ----------
    def ruleEditor(db, view, anchor, kind):
        list = (view[kind] := view[kind] or [])
        box = h("div", {"class": "rules"})
        def draw():
            box.textContent = ""
            def each_r(r, i):
                p = FB.propBy(db, r.prop) or db.props[0]
                def onchange_2(e):
                    r.prop = e.target.value
                    if kind == "filters":
                        r.op = opsFor(FB.propBy(db, r.prop).type)[0][0]
                        r.value = ""
                    save()
                    draw()
                def map_x_2(x):
                    return h("option", {"value": x.name, "selected": x.name == p.name, "text": x.name})
                sel = h("select", {"class": "sel", "aria-label": "Property", "onchange": onchange_2}, db.props.map(map_x_2))
                row = h("div", {"class": "rule"}, sel)
                if kind == "filters":
                    def onchange_3(e):
                        r.op = e.target.value
                        save()
                        draw()
                    def map_2([k, t]):
                        return h("option", {"value": k, "selected": k == r.op, "text": t})
                    row.append(h("select", {"class": "sel", "aria-label": "Condition", "onchange": onchange_3}, opsFor(p.type).map(map_2)))
                    if not NOVAL.has(r.op):
                        if p.type == "select" or p.type == "status" or p.type == "multi":
                            def onchange_4(e):
                                r.value = e.target.value
                                save()
                            def map_o_3(o):
                                return h("option", {"value": o.name, "selected": o.name == r.value, "text": o.name})
                            row.append(h("select", {"class": "sel", "aria-label": "Value", "onchange": onchange_4}, [h("option", {"value": "", "text": "..."})].concat(p.options.map(map_o_3))))
                        else:
                            def onchange_5(e):
                                r.value = e.target.value
                                save()
                            row.append(h("input", {"class": "inp sm", "type": "date" if p.type == "date" else "text", "value": "" if r.value == None else r.value, "placeholder": "value", "aria-label": "Value", "onchange": onchange_5}))
                else:
                    def onchange_6(e):
                        r.dir = e.target.value
                        save()
                    def map_3([k, t]):
                        return h("option", {"value": k, "selected": (r.dir or "asc") == k, "text": t})
                    row.append(h("select", {"class": "sel", "aria-label": "Direction", "onchange": onchange_6}, [["asc", "Ascending"], ["desc", "Descending"]].map(map_3)))
                def onclick_14():
                    list.splice(i, 1)
                    save()
                    draw()
                row.append(h("button", {"class": "ibtn", "title": "Remove", "aria-label": "Remove rule", "onclick": onclick_14}, ico("x")))
                box.append(row)
            list.forEach(each_r)
            if not list.length:
                box.append(h("p", {"class": "muted sm", "text": "No filters yet: show only rows that match." if kind == "filters" else "No sorting yet."}))
            def onclick_15():
                list.push({"prop": db.props[0].name, "op": "contains", "value": ""} if kind == "filters" else {"prop": db.props[0].name, "dir": "asc"})
                save()
                draw()
            box.append(h("button", {"class": "btn sm", "onclick": onclick_15}, ico("plus"), "Add filter" if kind == "filters" else "Add sort"))
        def save():
            FB.changed("db-edit", db.id)
        draw()
        m = h("div", {"class": "menu wide"}, box)
        document.body.append(m)
        UI.place(m, anchor)
        def later():
            return js("document.addEventListener('pointerdown', function off(e) { if (!m.contains(e.target) && !(e.target.closest && e.target.closest('.modal, .menu'))) { m.remove(); document.removeEventListener('pointerdown', off, true); } }, true)")
        setTimeout(later, 0)
    # ---------- the four views ----------
    def visibleProps(db, view):
        def keep_p_2(p):
            return p.type != "title" and not (view.hidden or []).includes(p.id)
        return db.props.filter(keep_p_2)
    SUMS = [["", "None"], ["count", "Count all"], ["filled", "Count filled"], ["empty", "Count empty"], ["sum", "Sum"], ["avg", "Average"], ["min", "Min"], ["max", "Max"], ["percent", "Percent filled"], ["done", "Percent checked"]]
    def summaryOf(db, p, rows, kind):
        if not kind:
            return ""
        def map_r_3(r):
            return FB.cellVal(db, p, r)
        vals = rows.map(map_r_3)
        def keep_v(v):
            return v != "" and v != None and not (Array.isArray(v) and not v.length) and v != False
        filled = vals.filter(keep_v)
        def map_v(v):
            return NaN if v == "" or v == None else Number(v)
        def keep_n(n):
            return not isNaN(n)
        nums = vals.map(map_v).filter(keep_n)
        def f(n):
            return String(Math.round(n * 100) / 100) if isFinite(n) else ""
        switch kind:
            case "count":
                return String(rows.length)
            case "filled":
                return String(filled.length)
            case "empty":
                return String(rows.length - filled.length)
            case "sum":
                def reduce_s(s, x):
                    return s + x
                return f(nums.reduce(reduce_s, 0))
            case "avg":
                def reduce_s_2(s, x):
                    return s + x
                return f(nums.reduce(reduce_s_2, 0) / nums.length) if nums.length else ""
            case "min":
                return f(Math.min(*nums)) if nums.length else ""
            case "max":
                return f(Math.max(*nums)) if nums.length else ""
            case "percent":
                return Math.round(filled.length / rows.length * 100) + "%" if rows.length else ""
            case "done":
                return Math.round(vals.filter(Boolean).length / rows.length * 100) + "%" if rows.length else ""
        return ""
    def groupRows(db, view, rows):
        def find_p(p):
            return p.id == view.groupBy
        gp = view.groupBy and db.props.find(find_p)
        if not gp:
            return None
        def keyOf(r):
            v = FB.cellVal(db, gp, r)
            if Array.isArray(v):
                v = v[0]
            if gp.type == "checkbox":
                return "Checked" if v else "Unchecked"
            return "" if v == "" or v == None else String(v)
        map = Map()
        def each_r_2(r):
            k = keyOf(r)
            if not map.has(k):
                map.set(k, [])
            map.get(k).push(r)
        rows.forEach(each_r_2)
        keys = [*map.keys()]
        if gp.options:
            def map_o_4(o):
                return o.name
            order = gp.options.map(map_o_4)
            def compare_x(x, y):
                return (999 if order.indexOf(x) < 0 else order.indexOf(x)) - (999 if order.indexOf(y) < 0 else order.indexOf(y))
            keys.sort(compare_x)
        else:
            def compare_x_2(x, y):
                return 1 if x == "" else (-1 if y == "" else x.localeCompare(y))
            keys.sort(compare_x_2)
        def map_k(k):
            return {"key": k, "prop": gp, "rows": map.get(k)}
        return keys.map(map_k)
    def tableView(db, view, rows, embedded, ctx):
        props = visibleProps(db, view)
        sel = ctx.sel
        view.summaries = view.summaries or {}
        view.widths = view.widths or {}
        def all_r(r):
            return sel.has(r.id)
        allOn = rows.length and rows.every(all_r)
        def W(id):
            return "width:" + view.widths[id] + "px;min-width:" + view.widths[id] + "px;max-width:" + view.widths[id] + "px" if view.widths[id] else None
        def resizer(id, getTh):
            def onpointerdown_2(e):
                e.preventDefault()
                e.stopPropagation()
                th = getTh()
                x0 = e.clientX
                w0 = th.offsetWidth
                tbl = th.closest("table")
                idx = [*th.parentNode.children].indexOf(th)
                e.target.setPointerCapture(e.pointerId)
                w = w0
                def mv(ev):
                    w = Math.max(70, Math.min(700, Math.round(w0 + ev.clientX - x0)))
                    st = "width:" + w + "px;min-width:" + w + "px;max-width:" + w + "px"
                    th.style.cssText = st
                    def each_tr(tr):
                        td = tr.children[idx]
                        if td and not td.colSpan:
                            td.style.cssText = st
                    tbl.querySelectorAll("tbody tr:not(.grp)").forEach(each_tr)
                def up():
                    e.target.removeEventListener("pointermove", mv)
                    e.target.removeEventListener("pointerup", up)
                    view.widths[id] = w
                    FB.changed("db-edit", db.id)
                e.target.addEventListener("pointermove", mv)
                e.target.addEventListener("pointerup", up)
            return h("i", {"class": "colrz", "title": "Drag to resize", "onpointerdown": onpointerdown_2})
        let titleTh
        propThs = {}
        def resizer_fn():
            return titleTh
        titleTh = h("th", {"class": "th0", "style": W("title")}, h("span", {"class": "thn"}, ico("type"), db.props[0].name), resizer("title", resizer_fn))
        def onchange_7(e):
            if e.target.checked:
                def each_r_3(r):
                    return sel.add(r.id)
                rows.forEach(each_r_3)
            else:
                sel.clear()
            ctx.redraw()
        def map_p_2(p):
            def onclick_16(e):
                return propMenu(e.currentTarget, db, view, p)
            def resizer_fn_2():
                return th
            th = h("th", {"style": W(p.id)}, h("button", {"class": "thn", "onclick": onclick_16}, ico(TYPE_ICON[p.type] or "dot"), p.name), resizer(p.id, resizer_fn_2))
            return th
        def onclick_17():
            return addPropDialog(db)
        head = h("tr", {}, h("th", {"class": "thsel"}, h("input", {"type": "checkbox", "class": "ccheck", "aria-label": "Select all rows", "checked": True if allOn else None, "onchange": onchange_7})), titleTh, props.map(map_p_2), h("th", {"class": "thadd"}, h("button", {"class": "ibtn", "title": "Add a property", "aria-label": "Add a property", "onclick": onclick_17}, ico("plus"))))
        def rowEl(r):
            def onchange_8(e):
                if e.target.checked:
                    sel.add(r.id)
                else:
                    sel.delete(r.id)
                ctx.redraw()
            def onclick_18():
                return peek(db, r.id)
            def map_p_3(p):
                return h("td", {"style": W(p.id)}, cell(db, p, r))
            def onclick_19():
                def keep_p_3(p):
                    return not ["formula", "rollup", "relation"].includes(p.type)
                def map_p_4(p):
                    return [p.id, r.cells[p.id]]
                return FB.addRows(db.id, [Object.assign({"_body": r.body or ""}, Object.fromEntries(db.props.filter(keep_p_3).map(map_p_4)))])
            def onclick_20():
                return FB.deleteRows(db.id, [r.id])
            return h("tr", {"data-row": r.id, "class": "sel" if sel.has(r.id) else ""}, h("td", {"class": "tdsel"}, h("input", {"type": "checkbox", "class": "ccheck", "aria-label": "Select row", "checked": True if sel.has(r.id) else None, "onchange": onchange_8})), h("td", {"class": "td0", "style": W("title")}, h("div", {"class": "tdt"}, cell(db, db.props[0], r), h("button", {"class": "open", "title": "Open", "onclick": onclick_18}, ico("maximize-2")))), props.map(map_p_3), h("td", {"class": "tdx"}, h("button", {"class": "ibtn", "title": "Duplicate row", "aria-label": "Duplicate row", "onclick": onclick_19}, ico("copy")), h("button", {"class": "ibtn", "title": "Delete row", "aria-label": "Delete row", "onclick": onclick_20}, ico("trash"))))
        groups = groupRows(db, view, rows)
        body = []
        if groups:
            def each_g(g):
                open = not ctx.collapsed.has(g.key)
                def onclick_21():
                    if open:
                        ctx.collapsed.add(g.key)
                    else:
                        ctx.collapsed.delete(g.key)
                    ctx.redraw()
                body.push(h("tr", {"class": "grp"}, h("td", {"colspan": props.length + 3}, h("button", {"class": "grpb", "onclick": onclick_21}, UI.chev(open), h("span", {"class": "muted", "text": "No " + g.prop.name.toLowerCase()}) if g.key == "" else (chip(g.prop, g.key) if g.prop.options else h("b", {"text": g.key})), h("span", {"class": "cnt", "text": g.rows.length})))))
                if open:
                    def each_r_4(r):
                        return body.push(rowEl(r))
                    g.rows.forEach(each_r_4)
            groups.forEach(each_g)
        else:
            def each_r_5(r):
                return body.push(rowEl(r))
            rows.forEach(each_r_5)
        def any_p(p):
            return view.summaries[p.id]
        hasSum = props.some(any_p)
        def onclick_22(e):
            return sumMenu(e.currentTarget, db, view, db.props[0])
        def find_x_2(x):
            return x[0] == view.summaries.title
        def map_p_5(p):
            def onclick_23(e):
                return sumMenu(e.currentTarget, db, view, p)
            return h("td", {}, h("button", {"class": "sumb", "onclick": onclick_23}, summaryOf(db, p, rows, view.summaries[p.id]) if view.summaries[p.id] else "Calculate"))
        sums = h("tr", {"class": "tsum" + ("" if hasSum else " none")}, h("td", {}), h("td", {"class": "td0"}, h("button", {"class": "sumb", "onclick": onclick_22}, summaryOf(db, db.props[0], rows, view.summaries.title) + " " + (SUMS.find(find_x_2) or [0, ""])[1].toLowerCase() if view.summaries.title else "Calculate")), props.map(map_p_5), h("td", {}))
        def onclick_24():
            return addRow(db, view)
        foot = h("tr", {"class": "tfoot"}, h("td", {"colspan": props.length + 3}, h("button", {"class": "addrow", "onclick": onclick_24}, ico("plus"), "New"), h("span", {"class": "cnt", "text": rows.length + (" row" if rows.length == 1 else " rows")})))
        return h("div", {"class": "tablewrap"}, h("table", {"class": "dbt" + (" fixed" if Object.keys(view.widths).length else "")}, h("thead", {}, head), h("tbody", {}, body, sums, foot)))
    def sumMenu(anchor, db, view, p):
        def map_4([k, n]):
            def onclick_25():
                if k:
                    view.summaries[p.id] = k
                else:
                    del view.summaries[p.id]
                FB.changed("db-edit", db.id)
            return {"label": n, "checked": (view.summaries[p.id] or "") == k, "onclick": onclick_25}
        UI.menu(anchor, SUMS.map(map_4))
    # the bar that appears when rows are ticked
    def bulkBar(db, view, sel, redraw):
        if not sel.size:
            return None
        ids = [*sel]
        def onclick_26(e):
            def keep_p_4(p):
                return p.type != "title" and p.type != "formula"
            cand = db.props.filter(keep_p_4)
            def map_p_6(p):
                async def onclick_27():
                    let val
                    if p.type == "select" or p.type == "status":
                        def fn_res(res):
                            def map_o_5(o):
                                def onclick_28():
                                    val = o.name
                                    res()
                                return {"label": o.name, "onclick": onclick_28}
                            def onclick_29():
                                val = ""
                                res()
                            return UI.menu(e.currentTarget, p.options.map(map_o_5).concat([{"label": "Clear", "onclick": onclick_29}]))
                        await Promise(fn_res)
                    elif p.type == "checkbox":
                        val = await UI.confirm("Set " + p.name, "Tick or untick this box on " + ids.length + " rows?", "Tick them")
                    elif p.type == "multi":
                        val = await UI.ask("Set " + p.name, "Values, separated by commas", "")
                        if val == None:
                            return
                    else:
                        val = await UI.ask("Set " + p.name, "A date like 2026-12-25, tomorrow or +3d" if p.type == "date" else "Value", "")
                        if val == None:
                            return
                    if val == undefined:
                        return
                    def each_id(id):
                        return FB.updateRow(db.id, id, {[p.name]: val}, True)
                    ids.forEach(each_id)
                    FB.changed("db-rows", db.id)
                    UI.toast("Updated " + ids.length + " rows.")
                return {"label": "Set " + p.name + "...", "icon": TYPE_ICON[p.type] or "dot", "onclick": onclick_27}
            UI.menu(e.currentTarget, cand.map(map_p_6))
        setBtn = h("button", {"class": "btn sm", "onclick": onclick_26}, ico("pencil"), "Set a value")
        def onclick_30():
            r = FB.ws()
            def map_id(id):
                def find_x_3(x):
                    return x.id == id
                row = db.rows.find(find_x_3)
                return FB.rowToObject(db, row) if row else None
            out = ids.map(map_id).filter(Boolean)
            UI.saveToDisk(db.title.replace(regex(r"[^\w .-]+", "g"), "") + "-selection.json", JSON.stringify(out, None, 2), "application/json")
        async def onclick_31():
            if await UI.confirm("Delete " + ids.length + " rows?", "They will be removed from " + db.title + ".", "Delete", True):
                FB.deleteRows(db.id, ids)
                sel.clear()
                redraw()
        def onclick_32():
            sel.clear()
            redraw()
        return h("div", {"class": "bulk"}, h("b", {"text": ids.length + " selected"}), setBtn, h("button", {"class": "btn sm", "onclick": onclick_30}, ico("download"), "Export"), h("button", {"class": "btn sm danger", "onclick": onclick_31}, ico("trash"), "Delete"), h("button", {"class": "btn sm", "onclick": onclick_32}, "Clear"))
    def addRow(db, view, preset):
        cells = Object.assign({}, preset or {})
        for f in view.filters or []:
            if f.op == "is" and f.value and not f.prop in cells:
                cells[f.prop] = f.value
        r = FB.addRows(db.id, [cells])[0]
        return r
    def propMenu(anchor, db, view, p):
        async def onclick_33():
            n = await UI.ask("Rename property", "Name", p.name)
            if n and n.trim():
                p.name = n.trim()
                FB.changed("db-edit", db.id)
        def onclick_34():
            view.sorts = [{"prop": p.name, "dir": "asc"}]
            FB.changed("db-edit", db.id)
        def onclick_35():
            view.sorts = [{"prop": p.name, "dir": "desc"}]
            FB.changed("db-edit", db.id)
        def onclick_36():
            return sumMenu(anchor, db, view, p)
        async def onclick_37():
            x = await UI.ask("Formula for " + p.name, "For example {Value} * 2", p.expr or "", "Save")
            if x != None:
                p.expr = x
                FB.changed("db-edit", db.id)
        def onclick_38():
            view.hidden = (view.hidden or []).concat(p.id)
            FB.changed("db-edit", db.id)
        async def onclick_39():
            if await UI.confirm("Delete \"" + p.name + "\"?", "Its values in every row will be lost.", "Delete", True):
                FB.removeProp(db.id, p.id)
        UI.menu(anchor, [{"label": "Rename", "icon": "pencil", "onclick": onclick_33}, {"label": "Sort ascending", "icon": "arrow-up", "onclick": onclick_34}, {"label": "Sort descending", "icon": "arrow-down", "onclick": onclick_35}, {"label": "Calculate", "icon": "hash", "onclick": onclick_36}, {"label": "Edit formula", "icon": "zap", "onclick": onclick_37} if p.type == "formula" else {"sep": True}, {"label": "Hide in this view", "icon": "eye-off", "onclick": onclick_38}, {"sep": True}, {"label": "Delete property", "icon": "trash", "danger": True, "onclick": onclick_39}])
    def addPropDialog(db):
        name = h("input", {"class": "inp", "placeholder": "Property name", "aria-label": "Property name"})
        def keep_t(t):
            return t != "title"
        def map_t(t):
            return h("option", {"value": t, "text": "multi-select" if t == "multi" else t})
        type = h("select", {"class": "sel", "aria-label": "Type"}, FB.PROP_TYPES.filter(keep_t).map(map_t))
        opts = h("input", {"class": "inp", "placeholder": "Options, separated by commas", "aria-label": "Options"})
        expr = h("input", {"class": "inp", "placeholder": "Formula, for example {Value} * 2", "aria-label": "Formula"})
        fd = h("div", {"style": "display:none"}, expr, h("p", {"class": "muted sm", "text": "Use {Column name} for other columns. Functions: if, concat, round, sum, daysUntil, upper, lower, len, today and more."}))
        def keep_p_5(p):
            return p.type == "database" and not p.trashed
        others = Object.values(FB.pages()).filter(keep_p_5)
        def map_o2(o2):
            return h("option", {"value": o2.id, "text": o2.title})
        relDb = h("select", {"class": "sel", "aria-label": "Linked database"}, others.map(map_o2))
        rd = h("div", {"style": "display:none"}, h("p", {"class": "muted sm", "text": "Link each row to rows of another database."}), relDb)
        def keep_p_6(p):
            return p.type == "relation"
        rels = db.props.filter(keep_p_6)
        def map_p_7(p):
            return h("option", {"value": p.id, "text": p.name})
        rRel = h("select", {"class": "sel", "aria-label": "Relation column"}, rels.map(map_p_7))
        rTarget = h("select", {"class": "sel", "aria-label": "Column to read"})
        def fillT():
            def find_p_2(p):
                return p.id == rRel.value
            rel = db.props.find(find_p_2)
            t = rel and FB.get(rel.db)
            rTarget.textContent = ""
            def each_p(p):
                return rTarget.append(h("option", {"value": p.id, "text": p.name}))
            (t and t.props or []).forEach(each_p)
        rRel.addEventListener("change", fillT)
        fillT()
        def map_5([k, n]):
            return h("option", {"value": k, "text": n})
        rFn = h("select", {"class": "sel", "aria-label": "Calculation"}, [["count", "Count"], ["sum", "Sum"], ["avg", "Average"], ["min", "Min"], ["max", "Max"], ["list", "List values"], ["percent", "Percent checked"]].map(map_5))
        ru = h("div", {"style": "display:none"}, [h("p", {"class": "muted sm", "text": "Summarize the linked rows of a relation column."}), rRel, rTarget, rFn] if rels.length else h("p", {"class": "muted sm", "text": "Add a relation column first, then a rollup can summarize its rows."}))
        od = h("div", {"style": "display:none"}, opts)
        def on_change_6():
            od.style.display = "" if ["select", "multi", "status"].includes(type.value) else "none"
            fd.style.display = "" if type.value == "formula" else "none"
            rd.style.display = "" if type.value == "relation" else "none"
            ru.style.display = "" if type.value == "rollup" else "none"
        type.addEventListener("change", on_change_6)
        def footer_3(close):
            def onclick_40():
                try:
                    def map_s(s):
                        return s.trim()
                    FB.addProp(db.id, {"name": name.value or "Property", "type": type.value, "expr": expr.value, "db": relDb.value, "rel": rRel.value, "target": rTarget.value, "fn": rFn.value, "options": opts.value.split(",").map(map_s).filter(Boolean)})
                    close()
                except Exception as e:
                    UI.toast(e.message, {"bad": True})
            return [h("button", {"class": "btn", "text": "Cancel", "onclick": close}), h("button", {"class": "btn pri", "text": "Add", "onclick": onclick_40})]
        UI.modal("New property", h("div", {"class": "form"}, name, type, od, fd, rd, ru), {"footer": footer_3})
    def boardView(db, view, rows):
        def find_p_3(p):
            return p.type == "status" or p.type == "select"
        gp = FB.propBy(db, view.group) or db.props.find(find_p_3)
        if not gp:
            return h("p", {"class": "muted pad", "text": "Boards need a select or status property. Add one to group by."})
        def map_o_6(o):
            return o.name
        cols = gp.options.map(map_o_6).concat([""])
        def keep_p_7(p):
            return p.id != gp.id
        props = visibleProps(db, view).filter(keep_p_7).slice(0, 3)
        def map_name(name):
            def keep_r(r):
                return (r.cells[gp.id] or "") == name
            items = rows.filter(keep_r)
            if not name and not items.length:
                return None
            def map_r_4(r):
                def onclick_41(e):
                    if not e.target.closest("input,button"):
                        peek(db, r.id)
                def map_p_8(p):
                    v = r.cells[p.id]
                    if v == None or v == "" or Array.isArray(v) and not v.length or v == False:
                        return None
                    def map_x_3(x):
                        return chip(p, x)
                    return h("div", {"class": "bprop"}, chip(p, v) if p.type == "select" or p.type == "status" else (v.map(map_x_3) if p.type == "multi" else (h("span", {"class": "dchip" + (" late" if v < FB.today() else ""), "text": UI.fmtDate(v)}) if p.type == "date" else h("span", {"text": FB.show(db, p, v)}))))
                card = h("div", {"class": "bcard", "draggable": "true", "data-row": r.id, "onclick": onclick_41}, h("div", {"class": "bct", "text": FB.rowTitle(db, r)}), props.map(map_p_8))
                def on_dragstart(e):
                    e.dataTransfer.setData("text/flowbin-row", r.id)
                    e.dataTransfer.effectAllowed = "move"
                    card.classList.add("drag")
                card.addEventListener("dragstart", on_dragstart)
                def on_dragend():
                    return card.classList.remove("drag")
                card.addEventListener("dragend", on_dragend)
                return card
            def onclick_42():
                return addRow(db, view, {[gp.name]: name})
            col = h("div", {"class": "bcol", "data-col": name}, h("div", {"class": "bhead"}, chip(gp, name) if name else h("span", {"class": "muted", "text": "No " + gp.name.toLowerCase()}), h("span", {"class": "cnt", "text": items.length})), items.map(map_r_4), h("button", {"class": "addrow", "onclick": onclick_42}, ico("plus"), "New"))
            def on_dragover(e):
                e.preventDefault()
                col.classList.add("over")
            col.addEventListener("dragover", on_dragover)
            def on_dragleave():
                return col.classList.remove("over")
            col.addEventListener("dragleave", on_dragleave)
            def on_drop(e):
                e.preventDefault()
                col.classList.remove("over")
                id = e.dataTransfer.getData("text/flowbin-row")
                if id:
                    FB.updateRow(db.id, id, {[gp.name]: name})
            col.addEventListener("drop", on_drop)
            return col
        return h("div", {"class": "board"}, cols.map(map_name))
    def galleryView(db, view, rows):
        props = visibleProps(db, view).slice(0, 3)
        def cover(r):
            m = regex(r"!\[[^\]]*\]\(([^)\s]+)\)", "").exec(r.body or "")
            if m:
                return m[1]
            for p in db.props:
                if p.type == "url" and regex(r"\.(png|jpe?g|gif|webp|svg)(\?|$)", "i").test(r.cells[p.id] or ""):
                    return r.cells[p.id]
            return ""
        def propLine(r, p):
            v = FB.cellVal(db, p, r)
            if v == None or v == "" or Array.isArray(v) and not v.length or v == False:
                return None
            let inner
            if p.type == "select" or p.type == "status":
                inner = chip(p, v)
            elif p.type == "multi":
                def map_x_4(x):
                    return chip(p, x)
                inner = v.map(map_x_4)
            elif p.type == "date":
                inner = h("span", {"class": "dchip", "text": UI.fmtDate(v)})
            else:
                inner = h("span", {"text": FB.show(db, p, v)})
            return h("div", {"class": "bprop"}, inner)
        def map_r_5(r):
            c = cover(r)
            def onclick_43():
                return peek(db, r.id)
            def map_p_9(p):
                return propLine(r, p)
            return h("div", {"class": "gcard", "onclick": onclick_43}, h("img", {"class": "gcov", "src": c, "alt": "", "loading": "lazy"}) if c else h("div", {"class": "gcov ph"}, ico("image")), h("div", {"class": "gb"}, h("b", {"text": FB.rowTitle(db, r)}), props.map(map_p_9)))
        cards = rows.map(map_r_5)
        def onclick_44():
            return addRow(db, view)
        cards.push(h("button", {"class": "gcard gnew", "onclick": onclick_44}, ico("plus"), "New"))
        return h("div", {"class": "gallery"}, cards)
    # a timeline: bars across days; drag a bar to move it
    def timelineView(db, view, rows, redraw):
        def find_p_4(p):
            return p.type == "date"
        sp = FB.propBy(db, view.date) or db.props.find(find_p_4)
        ep = FB.propBy(db, view.end) if view.end else None
        if not sp:
            return h("p", {"class": "muted pad", "text": "Timelines need a date property. Add one."})
        DAY = 86400000
        PX = 30
        def dayOf(iso):
            y, m, dd = iso.split("-").map(Number)
            return Math.round(Date.UTC(y, m - 1, dd) / DAY)
        def map_r_6(r):
            s = r.cells[sp.id]
            e = ep and r.cells[ep.id] or s
            return {"r": r, "s": dayOf(s), "e": Math.max(dayOf(e), dayOf(s))} if s else None
        def compare_a(a, b):
            return a.s - b.s
        items = rows.map(map_r_6).filter(Boolean).sort(compare_a)
        none = rows.length - items.length
        today = dayOf(FB.today())
        def map_i(i):
            return i.e + 3
        min = Math.min(today - 3, *([items[0].s - 2] if items.length else [today]))
        max = Math.max(today + 24, *items.map(map_i))
        span = max - min + 1
        ticks = []
        for i in range(span):
            dt = Date((min + i) * DAY)
            ticks.push(h("div", {"class": "tl-day" + (" today" if min + i == today else "") + (" we" if dt.getUTCDay() == 0 or dt.getUTCDay() == 6 else ""), "style": "left:" + i * PX + "px;width:" + PX + "px"}, h("small", {"text": dt.toLocaleDateString(undefined, {"month": "short", "timeZone": "UTC"}) if dt.getUTCDate() == 1 or i == 0 else ""}), h("span", {"text": dt.getUTCDate()})))
        def iso(day):
            return Date(day * DAY).toISOString().slice(0, 10)
        def map_it(it, i):
            bar = h("div", {"class": "tl-bar", "style": "left:" + (it.s - min) * PX + "px;width:" + Math.max(PX - 4, (it.e - it.s + 1) * PX - 4) + "px", "title": FB.rowTitle(db, it.r)}, h("span", {"text": FB.rowTitle(db, it.r)}))
            def on_pointerdown(ev):
                x0 = ev.clientX
                moved = 0
                dragged = False
                bar.setPointerCapture(ev.pointerId)
                def mv(e2):
                    moved = Math.round((e2.clientX - x0) / PX)
                    if Math.abs(e2.clientX - x0) > 4:
                        dragged = True
                    bar.style.transform = "translateX(" + moved * PX + "px)"
                def up():
                    bar.removeEventListener("pointermove", mv)
                    bar.removeEventListener("pointerup", up)
                    if not dragged:
                        peek(db, it.r.id)
                        return
                    if moved:
                        set = {[sp.name]: iso(it.s + moved)}
                        if ep and it.r.cells[ep.id]:
                            set[ep.name] = iso(it.e + moved)
                        FB.updateRow(db.id, it.r.id, set)
                    else:
                        redraw()
                bar.addEventListener("pointermove", mv)
                bar.addEventListener("pointerup", up)
            bar.addEventListener("pointerdown", on_pointerdown)
            return h("div", {"class": "tl-row", "style": "width:" + span * PX + "px"}, bar)
        rowsEl = items.map(map_it)
        def keep_p_8(p):
            return p.type == "date"
        dprops = db.props.filter(keep_p_8)
        def pick(label, cur, key, allowNone):
            def onchange_9(e):
                if e.target.value:
                    view[key] = e.target.value
                else:
                    del view[key]
                FB.changed("db-edit", db.id)
            def map_p_10(p):
                return h("option", {"value": p.id, "selected": cur and cur.id == p.id, "text": label + ": " + p.name})
            return h("select", {"class": "sel sm", "aria-label": label, "onchange": onchange_9}, ([h("option", {"value": "", "text": label + ": none"})] if allowNone else []).concat(dprops.map(map_p_10)))
        return h("div", {"class": "timeline"}, h("div", {"class": "tl-tools"}, pick("Start", sp, "date", False), pick("End", ep, "end", True), h("span", {"class": "muted sm", "text": none + " rows have no date"}) if none else None), h("div", {"class": "tl-scroll"}, h("div", {"class": "tl-grid", "style": "width:" + span * PX + "px"}, h("div", {"class": "tl-head"}, ticks), h("div", {"class": "tl-today", "style": "left:" + (today - min) * PX + "px;width:" + PX + "px"}), rowsEl)))
    # ---------- chart view ----------
    def chartView(db, view, rows, redraw):
        view.chart = view.chart or {}
        ch = view.chart
        def keep_p_9(p):
            return ["select", "status", "checkbox", "text", "date", "multi", "relation"].includes(p.type)
        cats = db.props.filter(keep_p_9)
        def keep_p_10(p):
            return p.type == "number" or p.type == "formula" or p.type == "rollup"
        nums = db.props.filter(keep_p_10)
        if not cats.length:
            return h("p", {"class": "muted pad", "text": "Charts need a select, status, date or checkbox column to group by."})
        def find_p_5(p):
            return p.id == ch.by
        def find_p_6(p):
            return p.type == "status" or p.type == "select"
        by = cats.find(find_p_5) or cats.find(find_p_6) or cats[0]
        def find_p_7(p):
            return p.id == ch.measure
        meas = nums.find(find_p_7)
        kind = ch.kind or "bar"
        def keyOf(r):
            v = FB.cellVal(db, by, r)
            if by.type == "date":
                return String(v).slice(0, 7) if v else ""
            if Array.isArray(v):
                return v
            if by.type == "checkbox":
                return "Checked" if v else "Unchecked"
            return "" if v == None else String(v)
        totals = Map()
        def each_r_6(r):
            k = keyOf(r)
            val = Number(FB.cellVal(db, meas, r)) or 0 if meas else 1
            def each_x(x):
                return totals.set(x, (totals.get(x) or 0) + val)
            ((k if k.length else [""]) if Array.isArray(k) else [k]).forEach(each_x)
        rows.forEach(each_r_6)
        data = [*totals.entries()]
        if by.options:
            def map_o_7(o):
                return o.name
            order = by.options.map(map_o_7)
            def compare_a_2(a, b):
                return (999 if order.indexOf(a[0]) < 0 else order.indexOf(a[0])) - (999 if order.indexOf(b[0]) < 0 else order.indexOf(b[0]))
            data.sort(compare_a_2)
        else:
            def compare_a_3(a, b):
                return a[0].localeCompare(b[0]) if by.type == "date" else b[1] - a[1]
            data.sort(compare_a_3)
        def map_6([k, v]):
            return ["None" if k == "" else k, Math.round(v * 100) / 100]
        data = data.slice(0, 24).map(map_6)
        def sel(label, cur, opts, key):
            def onchange_10(e):
                ch[key] = e.target.value
                FB.changed("db-edit", db.id)
            def map_7([v, t]):
                return h("option", {"value": v, "selected": v == cur, "text": t})
            return h("select", {"class": "sel sm", "aria-label": label, "onchange": onchange_10}, opts.map(map_7))
        cv = h("canvas", {"class": "chartc", "role": "img", "aria-label": "Chart of " + db.title + " by " + by.name})
        def map_p_11(p):
            return [p.id, "By " + p.name]
        def map_p_12(p):
            return [p.id, "Sum of " + p.name]
        wrapEl = h("div", {"class": "chart"}, h("div", {"class": "tl-tools"}, sel("Group by", by.id, cats.map(map_p_11), "by"), sel("Measure", meas.id if meas else "", [["", "Count of rows"]].concat(nums.map(map_p_12)), "measure"), sel("Kind", kind, [["bar", "Bars"], ["pie", "Pie"], ["line", "Line"]], "kind")), cv)
        def css(n):
            return getComputedStyle(document.documentElement).getPropertyValue(n).trim()
        PAL = ["#6fd42f", "#e8e8e8", "#9aa0a6", "#e0b340", "#8be84e", "#5b5b5b", "#c4c4c4", "#3f9a0c"]
        def paint():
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
            def map_x_5(x):
                return x[1]
            max = Math.max(1, *data.map(map_x_5))
            def reduce_s_3(s, x):
                return s + x[1]
            total = data.reduce(reduce_s_3, 0) or 1
            if not data.length:
                g.fillStyle = muted
                g.fillText("No data to show", 20, 30)
                return
            if kind == "pie":
                cx = Hd / 2
                cy = Hd / 2
                R = Hd / 2 - 24
                a0 = -Math.PI / 2
                def each_2([k, v], i):
                    a1 = a0 + v / total * Math.PI * 2
                    g.beginPath()
                    g.moveTo(cx, cy)
                    g.arc(cx, cy, R, a0, a1)
                    g.closePath()
                    g.fillStyle = PAL[i % PAL.length]
                    g.fill()
                    g.strokeStyle = css("--panel") or "#000"
                    g.lineWidth = 2
                    g.stroke()
                    a0 = a1
                data.forEach(each_2)
                def each_3([k, v], i):
                    g.fillStyle = PAL[i % PAL.length]
                    g.fillRect(Hd + 10, 24 + i * 20, 12, 12)
                    g.fillStyle = text
                    g.fillText(k + ": " + v + " (" + Math.round(v / total * 100) + "%)", Hd + 30, 34 + i * 20)
                data.forEach(each_3)
                return
            left = 44
            bottom = Hd - 46
            top = 16
            w = Wd - left - 16
            g.strokeStyle = line
            g.fillStyle = muted
            cfor let i = 0; i <= 4; i += 1:
                const y = bottom - (bottom - top) * i / 4
                g.beginPath()
                g.moveTo(left, y)
                g.lineTo(left + w, y)
                g.stroke()
                g.fillText(String(Math.round(max * i / 4 * 100) / 100), 4, y + 4)
            bw = w / data.length
            def map_8([k, v], i):
                return [left + bw * i + bw / 2, bottom - (bottom - top) * v / max]
            pts = data.map(map_8)
            if kind == "line":
                g.strokeStyle = PAL[0]
                g.lineWidth = 3
                g.beginPath()
                def each_4([x, y], i):
                    return g.lineTo(x, y) if i else g.moveTo(x, y)
                pts.forEach(each_4)
                g.stroke()
                def each_5([x, y]):
                    g.fillStyle = PAL[0]
                    g.beginPath()
                    g.arc(x, y, 4, 0, 7)
                    g.fill()
                pts.forEach(each_5)
            else:
                def each_6([k, v], i):
                    bh = (bottom - top) * v / max
                    g.fillStyle = PAL[0]
                    x = left + bw * i + bw * 0.15
                    ww = bw * 0.7
                    g.beginPath()
                    if g.roundRect:
                        g.roundRect(x, bottom - bh, ww, bh, 6)
                    else:
                        g.rect(x, bottom - bh, ww, bh)
                    g.fill()
                    g.fillStyle = text
                    g.textAlign = "center"
                    g.fillText(String(v), x + ww / 2, bottom - bh - 6)
                data.forEach(each_6)
            g.textAlign = "center"
            g.fillStyle = muted
            def each_7([k], i):
                t = k.slice(0, 11) + "…" if k.length > 12 else k
                g.fillText(t, left + bw * i + bw / 2, bottom + 18)
            data.forEach(each_7)
        def later_2():
            if wrapEl.isConnected:
                paint()
        setTimeout(later_2, 0)
        return wrapEl
    # ---------- calendar file (.ics) ----------
    def exportIcs(db, view):
        def find_p_8(p):
            return p.type == "date"
        sp = FB.propBy(db, view.date) or db.props.find(find_p_8)
        if not sp:
            return UI.toast("Add a date column first.", {"bad": True})
        ep = FB.propBy(db, view.end) if view.end else None
        def fmt(iso):
            return iso.replace(regex(r"-", "g"), "")
        def next(iso):
            x = Date(iso + "T12:00:00")
            x.setDate(x.getDate() + 1)
            return FB.iso(x)
        def esc(s):
            return String(s).replace(regex(r"([,;\\])", "g"), "\\$1").replace(regex(r"\n", "g"), "\\n")
        lines = ["BEGIN:VCALENDAR", "VERSION:2.0", "PRODID:-//Flowbin//EN", "CALSCALE:GREGORIAN"]
        n = 0
        for r in db.rows:
            const s = r.cells[sp.id]
            if not s:
                continue
            e = ep and r.cells[ep.id] or s
            lines.push("BEGIN:VEVENT", "UID:" + r.id + "@flowbin", "DTSTAMP:" + Date().toISOString().replace(regex(r"[-:]", "g"), "").slice(0, 15) + "Z", "DTSTART;VALUE=DATE:" + fmt(s), "DTEND;VALUE=DATE:" + fmt(next(s if e < s else e)), "SUMMARY:" + esc(FB.rowTitle(db, r)), "END:VEVENT")
            n += 1
        lines.push("END:VCALENDAR")
        UI.saveToDisk(db.title.replace(regex(r"[^\w .-]+", "g"), "") + ".ics", lines.join("\r\n") + "\r\n", "text/calendar")
        UI.toast("Exported " + n + " events.")
    # ---------- publish: a form anyone can fill in and a read-only JSON address (Flowbin Cloud) ----------
    async def publish_db(db):
        c = FB.cloud
        let cur
        try:
            def find_x_4(x):
                return x.db == db.id
            cur = (await c.api("/api/w/" + c.wid + "/pubdb")).items.find(find_x_4)
        except Exception as e:
            return UI.toast(e.message, {"bad": True})
        def keep_p_11(p):
            return not ["formula", "rollup", "relation"].includes(p.type)
        usable = db.props.filter(keep_p_11)
        def map_p_13(p):
            return p.id
        chosen = Set(cur.fields if cur else usable.map(map_p_13))
        title = h("input", {"class": "inp", "value": cur.title if cur else db.title, "placeholder": "Form title", "aria-label": "Form title"})
        intro = h("input", {"class": "inp", "value": cur.intro if cur else "", "placeholder": "A short introduction (optional)", "aria-label": "Introduction"})
        thanks = h("input", {"class": "inp", "value": cur.thanks or "" if cur else "", "placeholder": "Message shown after sending (optional)", "aria-label": "Thank you message"})
        hook = h("input", {"class": "inp", "value": cur.webhook or "" if cur else "", "placeholder": "https:// address to call for every new row (optional)", "aria-label": "Webhook address"})
        form = h("input", {"type": "checkbox", "id": "pdform"})
        form.checked = not not cur.form if cur else True
        api = h("input", {"type": "checkbox", "id": "pdapi"})
        api.checked = not not cur.api if cur else False
        out = h("div", {"class": "form"})
        def draw(it):
            out.textContent = ""
            if not it:
                return
            base = location.origin
            if it.form:
                out.append(h("p", {"class": "muted sm", "text": "Form link"}), h("div", {"class": "recbox sm", "text": base + "/f/" + it.token}), h("p", {"class": "muted sm", "text": "Embed it in a site"}), h("pre", {"class": "code", "text": "<iframe src=\"" + base + "/f/" + it.token + "\" width=\"100%\" height=\"520\" style=\"border:0\"></iframe>"}))
            if it.form:
                def keep_p_12(p):
                    return it.fields.includes(p.id)
                names = db.props.filter(keep_p_12)
                first = names[0].name if names[0] else "Name"
                clip = "javascript:(function(){var s=getSelection().toString();fetch('" + base + "/api/form/" + it.token + "',{method:'POST',headers:{'content-type':'application/json'},body:JSON.stringify({values:{'" + first.replace(regex(r"'", "g"), "") + "':document.title,URL:location.href,Notes:s}})}).then(function(r){return r.json()}).then(function(d){alert(d.ok?'Saved to Flowbin':(d.error||'Could not save'))})})();"
                def map_p_14(p):
                    return "\"" + p.name + "\": " + ("1" if p.type == "number" else "\"value\"")
                def onclick_45(e):
                    return e.preventDefault()
                out.append(h("p", {"class": "muted sm", "text": "Send rows from anywhere (a webhook, a script or a service)"}), h("pre", {"class": "code", "text": "curl -X POST " + base + "/api/form/" + it.token + " -H \"content-type: application/json\" -d '{\"values\": {" + names.slice(0, 3).map(map_p_14).join(", ") + "}}'"}), h("p", {"class": "muted sm", "text": "Web clipper: drag this to your bookmarks bar, then click it on any page to save the title, address and your selection (columns are matched by name: " + first + ", URL and Notes)"}), h("a", {"class": "btn sm", "href": clip, "onclick": onclick_45, "draggable": "true"}, ico("link"), "Save to " + db.title))
            if it.api:
                out.append(h("p", {"class": "muted sm", "text": "JSON address (read only, any site can fetch it). Add ?Stage=Done, ?q=text, ?sort=Name&order=desc or ?fields=Name,Stage to narrow it"}), h("div", {"class": "recbox sm", "text": base + "/api/db/" + it.token}), h("pre", {"class": "code", "text": "fetch('" + base + "/api/db/" + it.token + "').then(r => r.json()).then(data => console.log(data.rows))"}))
        draw(cur)
        def map_p_15(p):
            cb = h("input", {"type": "checkbox"})
            cb.checked = chosen.has(p.id)
            def on_change_7():
                if cb.checked:
                    chosen.add(p.id)
                else:
                    chosen.delete(p.id)
            cb.addEventListener("change", on_change_7)
            return h("label", {"class": "flab inline"}, cb, h("span", {"text": p.name + " (" + p.type + ")"}))
        def footer_4(close):
            async def onclick_46():
                await c.api("/api/w/" + c.wid + "/pubdb", "POST", {"db": db.id, "form": False, "api": False})
                UI.toast("Stopped publishing.")
                close()
            async def onclick_47():
                try:
                    r = await c.api("/api/w/" + c.wid + "/pubdb", "POST", {"db": db.id, "form": form.checked, "api": api.checked, "fields": [*chosen], "title": title.value, "intro": intro.value, "thanks": thanks.value, "webhook": hook.value})
                    cur = r.item
                    draw(cur)
                    UI.toast("Published.")
                except Exception as e:
                    UI.toast(e.message, {"bad": True})
            return [h("button", {"class": "btn danger", "text": "Stop publishing", "onclick": onclick_46}) if cur else None, h("span", {"class": "grow"}), h("button", {"class": "btn", "text": "Close", "onclick": close}), h("button", {"class": "btn pri", "text": "Save and publish", "onclick": onclick_47})]
        UI.modal("Publish \"" + db.title + "\"", h("div", {"class": "form"}, h("label", {"class": "flab inline"}, form, h("span", {"text": "Public form: anyone with the link can add a row"})), h("label", {"class": "flab inline"}, api, h("span", {"text": "JSON address: anyone can read the rows"})), title, intro, thanks, hook, h("h4", {"text": "Fields on the form"}), h("div", {"class": "fieldpick"}, usable.map(map_p_15)), out), {"wide": True, "footer": footer_4})
    UI.publishDb = publish_db
    def listView(db, view, rows):
        props = visibleProps(db, view).slice(0, 4)
        def find_p_9(p):
            return p.type == "checkbox"
        done = db.props.find(find_p_9)
        def find_p_10(p):
            return p.type == "status"
        st = db.props.find(find_p_10)
        def map_r_7(r):
            def onclick_48():
                return FB.updateRow(db.id, r.id, {[st.name]: st.options[0].name if r.cells[st.id] == st.options[st.options.length - 1].name else st.options[st.options.length - 1].name})
            def onclick_49():
                return peek(db, r.id)
            def keep_p_13(p):
                return p.id != (done and done.id)
            def map_p_16(p):
                v = r.cells[p.id]
                if v == None or v == "" or Array.isArray(v) and not v.length or v == False:
                    return None
                def map_x_6(x):
                    return chip(p, x)
                return chip(p, v) if p.type == "select" or p.type == "status" else (v.map(map_x_6) if p.type == "multi" else (h("span", {"class": "dchip" + (" late" if v < FB.today() and not (st and v and r.cells[st.id] == "Done") else ""), "text": UI.fmtDate(v)}) if p.type == "date" else h("span", {"class": "lp", "text": FB.show(db, p, v)})))
            def onclick_50():
                return FB.deleteRows(db.id, [r.id])
            return h("div", {"class": "lrow", "data-row": r.id}, h("span", {}, cell(db, done, r)) if done else (h("button", {"class": "lcheck" + (" on" if r.cells[st.id] == st.options[st.options.length - 1].name else ""), "title": "Mark done", "aria-label": "Toggle done", "onclick": onclick_48}, ico("check")) if st else None), h("button", {"class": "ltitle", "onclick": onclick_49, "text": FB.rowTitle(db, r)}), h("span", {"class": "lprops"}, props.filter(keep_p_13).map(map_p_16)), h("button", {"class": "ibtn", "title": "Delete row", "aria-label": "Delete row", "onclick": onclick_50}, ico("trash")))
        def onclick_51():
            return addRow(db, view)
        return h("div", {"class": "list"}, rows.map(map_r_7).concat(h("button", {"class": "addrow", "onclick": onclick_51}, ico("plus"), "New")))
    def calendarView(db, view, rows, redraw):
        def find_p_11(p):
            return p.type == "date"
        dp = FB.propBy(db, view.date) or db.props.find(find_p_11)
        if not dp:
            return h("p", {"class": "muted pad", "text": "Calendars need a date property. Add one."})
        cur = Date(view._m) if view._m else Date()
        cur.setDate(1)
        cur.setHours(12)
        y = cur.getFullYear()
        m = cur.getMonth()
        first = Date(y, m, 1, 12)
        start = Date(first)
        start.setDate(1 - first.getDay())
        def nav(d):
            n = Date(y, m + d, 1, 12)
            view._m = n.getTime()
            redraw()
        days = []
        for i in range(42):
            const d = Date(start)
            d.setDate(start.getDate() + i)
            days.push(d)
        def onclick_52():
            return nav(-1)
        def onclick_53():
            return nav(1)
        def onclick_54():
            del view._m
            redraw()
        def map_d(d):
            return h("div", {"class": "calh", "text": d})
        def map_d_2(d):
            iso = FB.iso(d)
            def keep_r_2(r):
                return r.cells[dp.id] == iso
            items = rows.filter(keep_r_2)
            def map_r_8(r):
                def onclick_55():
                    return peek(db, r.id)
                return h("button", {"class": "calc", "onclick": onclick_55, "text": FB.rowTitle(db, r)})
            def onclick_56():
                addRow(db, view, {[dp.name]: iso})
            c = h("div", {"class": "cald" + (" out" if d.getMonth() != m else "") + (" today" if iso == FB.today() else "")}, h("span", {"class": "dn", "text": d.getDate()}), items.slice(0, 4).map(map_r_8), h("small", {"class": "muted", "text": "+" + (items.length - 4) + " more"}) if items.length > 4 else None, h("button", {"class": "caladd", "title": "Add on " + iso, "aria-label": "Add on " + iso, "onclick": onclick_56}, ico("plus")))
            def on_dragover_2(e):
                return e.preventDefault()
            c.addEventListener("dragover", on_dragover_2)
            return c
        return h("div", {"class": "cal"}, h("div", {"class": "calnav"}, h("button", {"class": "ibtn", "title": "Previous month", "aria-label": "Previous month", "onclick": onclick_52}, ico("arrow-left")), h("b", {"text": first.toLocaleDateString(undefined, {"month": "long", "year": "numeric"})}), h("button", {"class": "ibtn", "title": "Next month", "aria-label": "Next month", "onclick": onclick_53}, ico("arrow-right")), h("button", {"class": "btn sm", "text": "Today", "onclick": onclick_54})), h("div", {"class": "calgrid"}, ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"].map(map_d), days.map(map_d_2)))
    # ---------- CSV in ----------
    def importCsvRows(db):
        inp = h("input", {"type": "file", "accept": ".csv,text/csv", "style": "display:none"})
        document.body.append(inp)
        async def on_change_8():
            try:
                t = await inp.files[0].text()
                rows = FB.parseCSV(t)
                if rows.length < 2:
                    raise Error("That file has no rows.")
                head = rows[0]
                def map_r_9(r):
                    o = {}
                    def each_hd(hd, i):
                        if r[i] != None and r[i] != "":
                            o[hd] = r[i]
                    head.forEach(each_hd)
                    return o
                out = rows.slice(1).map(map_r_9)
                added = FB.addRows(db.id, out).length
                UI.toast("Imported " + added + " rows. Columns are matched by name.")
            except Exception as e:
                UI.toast(e.message, {"bad": True})
            inp.remove()
        inp.addEventListener("change", on_change_8)
        inp.click()
    # ---------- the whole database block ----------
    def db_view(dbId, o):
        o = o or {}
        wrap = h("div", {"class": "dbblock" + (" embedded" if o.embedded else "")})
        search = ""
        viewId = o.viewId
        sel = Set()
        collapsed = Set()
        def draw():
            db = FB.get(dbId)
            if not db or db.type != "database":
                wrap.textContent = ""
                wrap.append(h("p", {"class": "muted pad", "text": "This database is gone."}))
                return
            def find_v(v):
                return v.id == viewId
            view = db.views.find(find_v) or db.views[0]
            viewId = view.id
            rows = FB.query(db.id, {"filters": view.filters, "sorts": view.sorts, "search": search})
            def map_v_2(v):
                def onclick_57():
                    viewId = v.id
                    draw()
                def oncontextmenu_2(e):
                    e.preventDefault()
                    viewMenu(e.currentTarget, v)
                return h("button", {"class": "vtab" + (" on" if v.id == view.id else ""), "role": "tab", "aria-selected": "true" if v.id == view.id else "false", "onclick": onclick_57, "oncontextmenu": oncontextmenu_2}, ico({"table": "table", "board": "columns-3", "list": "list", "calendar": "calendar", "gallery": "image", "timeline": "clock", "chart": "layout-grid"}[v.type] or "table"), v.name)
            def onclick_58(e):
                return addView(e.currentTarget)
            tabs = h("div", {"class": "vtabs", "role": "tablist"}, db.views.map(map_v_2), h("button", {"class": "ibtn", "title": "Add a view", "aria-label": "Add a view", "onclick": onclick_58}, ico("plus")))
            def onchange_11(e):
                view.group = e.target.value
                FB.changed("db-edit", db.id)
            def keep_p_14(p):
                return p.type == "select" or p.type == "status"
            def map_p_17(p):
                return h("option", {"value": p.id, "selected": p.id == view.group, "text": "Group: " + p.name})
            def onchange_12(e):
                if e.target.value:
                    view.groupBy = e.target.value
                else:
                    del view.groupBy
                collapsed.clear()
                FB.changed("db-edit", db.id)
            def keep_p_15(p):
                return ["select", "status", "checkbox", "text", "number", "date", "relation"].includes(p.type)
            def map_p_18(p):
                return h("option", {"value": p.id, "selected": p.id == view.groupBy, "text": "Group: " + p.name})
            def oninput_2(e):
                search = e.target.value
                pos = e.target.selectionStart
                draw()
                n = wrap.querySelector(".srch")
                n.focus()
                n.setSelectionRange(pos, pos)
            def onclick_59(e):
                return ruleEditor(db, view, e.currentTarget, "filters")
            def onclick_60(e):
                return ruleEditor(db, view, e.currentTarget, "sorts")
            def onclick_61(e):
                return dbMenu(e.currentTarget, db, view)
            def onclick_62():
                r = addRow(db, view)
                if view.type != "table":
                    peek(db, r.id)
            tools = h("div", {"class": "dbtools"}, tabs, h("span", {"class": "grow"}), h("select", {"class": "sel sm", "aria-label": "Group by", "onchange": onchange_11}, db.props.filter(keep_p_14).map(map_p_17)) if view.type == "board" else None, h("select", {"class": "sel sm", "aria-label": "Group by", "onchange": onchange_12}, [h("option", {"value": "", "text": "Group: none"})].concat(db.props.filter(keep_p_15).map(map_p_18))) if view.type == "table" else None, h("input", {"class": "inp sm srch", "placeholder": "Search...", "value": search, "aria-label": "Search rows", "oninput": oninput_2}), h("button", {"class": "btn sm" + (" on" if (view.filters or []).length else ""), "onclick": onclick_59}, ico("filter"), "Filter" + (" (" + view.filters.length + ")" if (view.filters or []).length else "")), h("button", {"class": "btn sm" + (" on" if (view.sorts or []).length else ""), "onclick": onclick_60}, ico("arrow-up-down"), "Sort"), h("button", {"class": "ibtn", "title": "Database options", "aria-label": "Database options", "onclick": onclick_61}, ico("ellipsis")), h("button", {"class": "btn sm pri", "onclick": onclick_62}, ico("plus"), "New"))
            for id in [*sel]:
                def any_r(r):
                    return r.id == id
                if not db.rows.some(any_r):
                    sel.delete(id)
            content = boardView(db, view, rows) if view.type == "board" else (listView(db, view, rows) if view.type == "list" else (calendarView(db, view, rows, draw) if view.type == "calendar" else (galleryView(db, view, rows) if view.type == "gallery" else (timelineView(db, view, rows, draw) if view.type == "timeline" else (chartView(db, view, rows, draw) if view.type == "chart" else tableView(db, view, rows, o.embedded, {"sel": sel, "redraw": draw, "collapsed": collapsed}))))))
            keep = wrap.querySelector(".dbbody")
            sl = [keep.scrollLeft, keep.scrollTop] if keep else [0, 0]
            wrap.textContent = ""
            if o.embedded:
                wrap.append(h("div", {"class": "dbtitle"}, UI.pageIcon(db), h("a", {"href": "#/p/" + db.id, "text": db.title})))
            wrap.append(tools, view.type == "table" and bulkBar(db, view, sel, draw) or document.createComment(""), h("div", {"class": "dbbody"}, content))
            nb = wrap.querySelector(".dbbody")
            nb.scrollLeft = sl[0]
            nb.scrollTop = sl[1]
        def addView(anchor):
            def map_9([t, n, i]):
                def onclick_63():
                    db = FB.get(dbId)
                    v = {"id": FB.uid("v"), "name": n, "type": t, "sorts": [], "filters": []}
                    if t == "board":
                        def find_p_12(p):
                            return p.type == "status" or p.type == "select"
                        g = db.props.find(find_p_12)
                        if not g:
                            return UI.toast("Add a select or status property first.", {"bad": True})
                        v.group = g.id
                    if t == "calendar" or t == "timeline":
                        def find_p_13(p):
                            return p.type == "date"
                        d = db.props.find(find_p_13)
                        if not d:
                            return UI.toast("Add a date property first.", {"bad": True})
                        v.date = d.id
                    db.views.push(v)
                    viewId = v.id
                    FB.changed("db-edit", db.id)
                return {"label": n, "icon": i, "onclick": onclick_63}
            return UI.menu(anchor, [["table", "Table", "table"], ["board", "Board", "columns-3"], ["list", "List", "list"], ["calendar", "Calendar", "calendar"], ["gallery", "Gallery", "image"], ["timeline", "Timeline", "clock"], ["chart", "Chart", "layout-grid"]].map(map_9))
        def viewMenu(anchor, v):
            async def onclick_64():
                n = await UI.ask("Rename view", "Name", v.name)
                if n and n.trim():
                    v.name = n.trim()
                    FB.changed("db-edit", dbId)
            def onclick_65():
                db = FB.get(dbId)
                def keep_x_3(x):
                    return x.id != v.id
                db.views = db.views.filter(keep_x_3)
                viewId = db.views[0].id
                FB.changed("db-edit", dbId)
            return UI.menu(anchor, [{"label": "Rename view", "icon": "pencil", "onclick": onclick_64}, {"label": "Delete view", "icon": "trash", "danger": True, "disabled": FB.get(dbId).views.length < 2, "onclick": onclick_65}])
        def dbMenu(anchor, db, view):
            def onclick_66():
                return addPropDialog(db)
            def onclick_67():
                return importCsvRows(db)
            def any_p_2(p):
                return p.type == "date"
            def onclick_68():
                return exportIcs(db, view)
            def onclick_69():
                return UI.publishDb(db)
            def onclick_70():
                view.hidden = []
                FB.changed("db-edit", db.id)
            def onclick_71():
                return UI.saveToDisk(db.title.replace(regex(r"[^\w .-]+", "g"), "") + ".csv", FB.toCSV(db), "text/csv")
            def onclick_72():
                FB.writeFile(db.title.replace(regex(r"[^\w .-]+", "g"), "") + ".csv", FB.toCSV(db))
                UI.toast("Saved in Files.")
            return UI.menu(anchor, [{"label": "Add property", "icon": "plus", "onclick": onclick_66}, {"label": "Import rows from CSV", "icon": "upload", "onclick": onclick_67}, {"label": "Export calendar (.ics)", "icon": "calendar", "disabled": not db.props.some(any_p_2), "onclick": onclick_68}, {"label": "Publish a form or JSON address", "icon": "globe", "onclick": onclick_69} if FB.cloud and FB.cloud.mode == "cloud" and not FB.cloud.readOnly() else {"sep": True}, {"label": "Show hidden properties", "icon": "eye", "disabled": not (view.hidden or []).length, "onclick": onclick_70}, {"sep": True}, {"label": "Export as CSV", "icon": "download", "onclick": onclick_71}, {"label": "Save CSV in Files", "icon": "file", "onclick": onclick_72}])
        draw()
        def subscribe_fn_k(k, info):
            if not wrap.isConnected:
                if wrap._seen:
                    off()
                return
            wrap._seen = True
            if k == "quiet":
                return
            if document.activeElement and wrap.contains(document.activeElement) and regex(r"INPUT|TEXTAREA|SELECT", "").test(document.activeElement.tagName) and k == "db-rows" and wrap.contains(document.activeElement) and document.activeElement.type != "checkbox" and document.activeElement.type != "date":
                # keep typing
                pass
            if ["db-rows", "db-edit", "restore", "page-edit", "page-trash"].includes(k) and (info == dbId or k == "restore" or not info):
                a = document.activeElement
                if a and wrap.contains(a) and a.matches("input[type=text],input:not([type]),input[type=number],input[type=email]") and k == "db-rows":
                    return
                draw()
        off = FB.subscribe(subscribe_fn_k)
        return wrap
    UI.dbView = db_view
fn_root_7hhv(window if typeof(window) != "undefined" else globalThis)
