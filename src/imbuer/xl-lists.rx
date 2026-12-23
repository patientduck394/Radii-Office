# Imbuer, extras from the GitHub issues (part 3): several named dropdown lists (#7) and cells that react to a click (#9).
# book.lists = [{ name, group, src }]  (src is items, one per line, or a range like =Sheet2!A1:A9)
# A cell can use the list "@nails" (one list) or "@*" (every list: pick a list name first, then an item).
# s.cat[cell] remembers which list a value came from, and B8.type / B8.cat gives that list's name in a formula.
# s.react[cell] = { kind: 'url' | 'sheet' | 'code', target, label } puts a button in the cell.
def fn_xgan():
    use strict
    X = (window.ImbuerXL := window.ImbuerXL or {})
    FE = window.FormulaEngine
    esc = escapeHtml
    def lists():
        return (book.lists := book.lists or [])
    def itemsOf(l):
        src = String(l.src or "").trim()
        if src[0] == "=" and window.ImbuerPro:
            return ImbuerPro.listItems({"list": src})
        return src.split(regex(r"\n|,", "")).map(lambda x: x.trim()).filter(Boolean)
    def list_items_of(src):
        if src == "@*":
            o = []
            def each_l(l):
                def each_i_2(i):
                    if not o.includes(i):
                        o.push(i)
                return itemsOf(l).forEach(each_i_2)
            lists().forEach(each_l)
            return o
        l = lists().find(lambda x: "@" + x.name == src)
        return itemsOf(l) if l else []
    X.listItemsOf = list_items_of
    # ---------- the manager ----------
    def toText():
        return lists().map(lambda l: ("[" + String(l.name) + String(" | " + l.group if l.group else "") + "]\n" + String(l.src))).join("\n\n")
    def fromText(t):
        out = []
        cur = None
        def each_ln(ln):
            m = regex(r"^\[([^\]|]+?)\s*(?:\|\s*([^\]]*))?\]\s*$", "").exec(ln.trim())
            if m:
                cur = {"name": m[1].trim().replace(regex(r"\s+", "g"), "_"), "group": (m[2] or "").trim(), "src": ""}
                out.push(cur)
            elif cur and ln.trim() != "":
                cur.src += ("\n" if cur.src else "") + ln.trim()
        t.split("\n").forEach(each_ln)
        return out
    async def lists_dialog():
        r = await openDialog({"title": "Dropdown Lists", "width": 520, "body": ("<p class=\"dlg-hint\">Each list starts with <b>[name | group]</b>, then one item per line, or a range like <b>=Sheet2!A1:A9</b>. The order here is the order in the dropdown.</p><textarea class=\"dlg-input\" id=\"ls-t\" rows=\"14\" spellcheck=\"false\" style=\"width:100%;font-family:ui-monospace,Menlo,monospace\">" + String(esc(toText() or "[nails | Hardware]\n2cm nail\n3cm nail\n\n[screws | Hardware]\nM3 screw\nM4 screw")) + "</textarea><label class=\"dlg-field\"><span><input type=\"checkbox\" id=\"ls-use\"> Use all these lists in the selected cells (names first, then the items)</span></label>"), "buttons": [{"label": "Save", "value": "ok", "primary": True}, {"label": "Cancel", "value": None}]})
        if r.value != "ok":
            return
        el = r.el
        parsed = fromText(el.querySelector("#ls-t").value)
        use = el.querySelector("#ls-use").checked
        def change_fn():
            book.lists = parsed
            if use:
                R = rng()
                s = sh()
                s.validation = (s.validation or []).filter(lambda x: not (x.range.r0 >= R.r0 and x.range.r1 <= R.r1 and x.range.c0 >= R.c0 and x.range.c1 <= R.c1))
                s.validation.push({"range": {"r0": R.r0, "r1": R.r1, "c0": R.c0, "c1": R.c1}, "type": "list", "op": "between", "v1": "", "v2": "", "list": "@*", "blank": True, "dropdown": True, "alert": "stop", "errTitle": "", "errMsg": "", "inTitle": "", "inMsg": ""})
        change(change_fn)
        toast("Lists saved: " + parsed.length + "!")
        if window.ImbuerPro and ImbuerPro.updateDvUi:
            try:
                ImbuerPro.updateDvUi()
            except Exception as e:
                pass
    X.listsDialog = lists_dialog
    # ---------- the picker: names (grouped) first, then the list, with Back and a filter box ----------
    pop = None
    def close_pick():
        if pop:
            pop.remove()
        pop = None
    X.closePick = close_pick
    def pick_list(rule, rc):
        if pop:
            X.closePick()
            return
        inner = document.getElementById("grid-inner")
        single = rule.list != "@*"
        r = sel.act.r
        c = sel.act.c
        view = {"name": rule.list.slice(1)} if single else None
        pop = document.createElement("div")
        pop.id = "xl-pick"
        pop.style.left = rc.x + "px"
        pop.style.top = rc.y + rc.h + 1 + "px"
        def on_mousedown(e):
            if e.target.tagName != "INPUT":
                e.preventDefault()
        pop.addEventListener("mousedown", on_mousedown)
        def put(val, cat):
            X.closePick()
            def change_fn_2():
                setRaw(sh(), r, c, val)
                s = sh()
                s.cat = s.cat or {}
                if cat:
                    s.cat[idOf(r, c)] = cat
                else:
                    del s.cat[idOf(r, c)]
            change(change_fn_2)
            animCell(r, c, "in")
        def draw(q):
            q = (q or "").toLowerCase()
            h = ""
            if not view:
                g = None
                def each_l_2(l, i):
                    if q and not l.name.toLowerCase().includes(q):
                        return
                    if (l.group or "") != g:
                        g = l.group or ""
                        if g:
                            h += f"<div class=\"xl-g\">{esc(g)}</div>"
                    h += f"<button class=\"xl-i\" data-l=\"{i}\">{esc(l.name)} <small>{itemsOf(l).length}</small></button>"
                lists().forEach(each_l_2)
                if not h:
                    h = "<div class=\"xl-e\">No lists yet. Make some in Data > Dropdown Lists!</div>"
            else:
                l = lists().find(lambda x: x.name == view.name)
                its = itemsOf(l) if l else []
                h = "" if single else f"<button class=\"xl-b\" data-back=\"1\">← {esc(view.name)}</button>"
                def each_it(it, i):
                    if not q or it.toLowerCase().includes(q):
                        h += f"<button class=\"xl-i\" data-v=\"{i}\">{esc(it)}</button>"
                its.forEach(each_it)
            pop.querySelector(".xl-list").innerHTML = h
        pop.innerHTML = "<input class=\"xl-f\" placeholder=\"Filter…\"><div class=\"xl-list\"></div>"
        draw("")
        f = pop.querySelector(".xl-f")
        f.addEventListener("input", lambda: draw(f.value))
        def on_click(e):
            b = e.target.closest("button")
            if not b:
                return
            if b.dataset.back:
                view = None
                f.value = ""
                draw("")
                return
            if b.dataset.l != None:
                view = {"name": lists()[+b.dataset.l].name}
                f.value = ""
                draw("")
                return
            if b.dataset.v != None:
                l = lists().find(lambda x: x.name == view.name)
                put(itemsOf(l)[+b.dataset.v], l.name)
        pop.addEventListener("click", on_click)
        inner.appendChild(pop)
        f.focus()
        js(r"""setTimeout(() => document.addEventListener('mousedown', function off(e) { if (!pop || pop.contains(e.target)) return; X.closePick(); document.removeEventListener('mousedown', off); }), 0);""")
    X.pickList = pick_list
    # ---------- B8.type / B8.cat ----------
    prev = FE.evaluateWorkbook
    @function
    def evaluate_workbook(sheets):
        def map_s(s, si):
            real = book.sheets[si]
            data = s.data
            ch = False
            for id in Object.keys(s.data):
                v = s.data[id]
                if typeof(v) == "string" and v[0] == "=" and regex(r"\.(type|cat)\b", "i").test(v):
                    def replace_m(m, sn, ref):
                        sheet = book.sheets.find(lambda x: x.name.toLowerCase() == sn.toLowerCase()) if sn else real
                        if not sheet:
                            return m
                        k = ref.replace(regex(r"\$", "g"), "").toUpperCase()
                        cat = (sheet.cat or {})[k]
                        if not cat:
                            val = String("" if sheet.data[k] == undefined else sheet.data[k])
                            l = lists().find(lambda x: itemsOf(x).includes(val))
                            cat = l.name if l else ""
                        return "\"" + cat + "\""
                    t = v.replace(regex(r"\b(?:([A-Za-z_][A-Za-z0-9_]*)\.)?(\$?[A-Z]{1,3}\$?\d+)\.(?:type|cat)\b", "gi"), replace_m)
                    if t != v:
                        if not ch:
                            data = Object.assign({}, s.data)
                            ch = True
                        data[id] = t
            return Object.assign({}, s, {"data": data}) if ch else s
        fixed = sheets.map(map_s)
        return prev.call(this, fixed)
    FE.evaluateWorkbook = evaluate_workbook
    # ---------- #9: react to a click ----------
    def run_code(code):
        s = sh()
        n = 0
        def each_ln_2(ln):
            if regex(r"^(insert|update|delete|select)\b", "i").test(ln) and X.sql:
                X.sql(ln)
                n += 1
                return
            m = regex(r"^\$?([A-Za-z]{1,3}\$?\d+)\s*=\s*(.+)$", "").exec(ln)
            if not m:
                return
            id = m[1].replace(regex(r"\$", "g"), "").toUpperCase()
            p = rcOf(id)
            val = FE.computeFormula("=" + m[2], s.data)
            change(lambda: setRaw(s, p.r, p.c, String(val) if typeof(val) == "number" or typeof(val) == "string" else ""))
            n += 1
        String(code or "").split(regex(r'\n|;(?![^"]*"[^"]*(?:"[^"]*"[^"]*)*$)', "")).map(lambda x: x.trim()).filter(Boolean).forEach(each_ln_2)
        return n
    X.runCode = run_code
    def rx(s):
        return (s.react := s.react or {})
    async def react_dialog():
        s = sh()
        id = idOf(sel.act.r, sel.act.c)
        cur = rx(s)[id] or {"kind": "url", "target": "", "label": ""}
        r = await openDialog({"title": "React to Click · " + id, "width": 440, "body": ("<label class=\"dlg-field\"><span>What happens</span><select class=\"dlg-input\" id=\"rx-k\">" + String([["url", "Open a web address or file"], ["sheet", "Go to another sheet or cell"], ["code", "Run code (like A1 = A1 + 1)"], ["", "Nothing (remove the button)"]].map(lambda [v, t]: ("<option value=\"" + String(v) + "\"" + String(" selected" if v == cur.kind else "") + ">" + String(t) + "</option>")).join("")) + "</select></label><label class=\"dlg-field\"><span>Address, sheet!cell or code</span><textarea class=\"dlg-input\" id=\"rx-t\" rows=\"3\" spellcheck=\"false\">" + String(esc(cur.target)) + "</textarea></label><label class=\"dlg-field\"><span>Button text</span><input class=\"dlg-input\" id=\"rx-l\" value=\"" + String(esc(cur.label or "")) + "\" placeholder=\"Go\"></label>"), "buttons": [{"label": "Save", "value": "ok", "primary": True}, {"label": "Cancel", "value": None}]})
        if r.value != "ok":
            return
        k = r.el.querySelector("#rx-k").value
        def change_fn_3():
            if not k:
                del rx(s)[id]
            else:
                rx(s)[id] = {"kind": k, "target": r.el.querySelector("#rx-t").value.trim(), "label": r.el.querySelector("#rx-l").value.trim()}
        change(change_fn_3)
        X.paintRx()
    X.reactDialog = react_dialog
    rl = None
    def paint_rx():
        if rl:
            rl.remove()
        rl = None
        s = sh()
        ks = Object.keys(s.react or {})
        host = document.getElementById("grid-inner")
        if not ks.length or not host:
            return
        rl = document.createElement("div")
        rl.style.cssText = "position:absolute;left:0;top:0;pointer-events:none;z-index:6"
        def each_id(id):
            p = rcOf(id)
            a = s.react[id]
            let rc
            try:
                rc = cellRect(p.r, p.c)
            except Exception as e:
                return
            if not rc or not rc.w:
                return
            b = document.createElement("button")
            b.className = "xl-rx"
            b.textContent = a.label or ("▶" if a.kind == "code" else ("↪" if a.kind == "sheet" else "↗"))
            b.title = a.kind + ": " + a.target
            b.style.cssText = f"left:{rc.x + rc.w - 4}px;top:{rc.y + Math.max(1, (rc.h - 20) / 2)}px;transform:translateX(-100%)"
            b.addEventListener("mousedown", lambda e: e.stopPropagation())
            def on_click_2(e):
                e.stopPropagation()
                X.fire(a)
            b.addEventListener("click", on_click_2)
            rl.appendChild(b)
        ks.forEach(each_id)
        host.appendChild(rl)
    X.paintRx = paint_rx
    def fire_2(a):
        if a.kind == "url":
            u = a.target
            if not regex(r"^[a-z][a-z0-9+.-]*:", "i").test(u):
                u = "https://" + u if regex(r"^[\w.-]+\.[a-z]{2,}", "i").test(u) else u
            window.open(u, "_blank", "noopener")
        elif a.kind == "sheet":
            if window.ImbuerPro:
                ImbuerPro.followLink({"url": "#" + a.target.replace(regex(r"^#", ""), "")})
        elif a.kind == "code":
            n = X.runCode(a.target)
            toast("Done!" if n else "Nothing to run!")
    X.fire = fire_2
    rA2 = window.renderAll
    if typeof(rA2) == "function":
        @function
        def render_all():
            o = rA2.apply(this, arguments)
            try:
                X.paintRx()
            except Exception as e:
                pass
            return o
        window.renderAll = render_all
    def later():
        try:
            X.paintRx()
        except Exception as e:
            pass
    setTimeout(later, 900)
fn_xgan()
