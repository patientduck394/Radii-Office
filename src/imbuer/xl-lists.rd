# radix: js
# Imbuer, extras from the GitHub issues (part 3): several named dropdown lists (#7) and cells that react to a click (#9).
# book.lists = [{ name, group, src }]  (src is items, one per line, or a range like =Sheet2!A1:A9)
# A cell can use the list "@nails" (one list) or "@*" (every list: pick a list name first, then an item).
# s.cat[cell] remembers which list a value came from, and B8.type / B8.cat gives that list's name in a formula.
# s.react[cell] = { kind: 'url' | 'sheet' | 'code', target, label } puts a button in the cell.
def _cb9q57_1():
    js("'use strict'")
    js(r"""const X = (window.ImbuerXL = window.ImbuerXL || {}), FE = window.FormulaEngine, esc = escapeHtml;""")
    declare X, FE, esc
    js(r"""const lists = () => (book.lists = book.lists || []);""")
    declare lists
    @arrow
    def _cb9q57_2(l):
        src = String(l.src or "").trim()
        if (src[0] == "=") and window.ImbuerPro:
            return ImbuerPro.listItems({"list": src})
        return src.split(regex("\\n|,", "")).map(lambda x: x.trim()).filter(Boolean)
    itemsOf = _cb9q57_2
    @arrow
    def _cb9q57_3(src):
        if src == "@*":
            const o = []
            @arrow
            def _cb9q57_5(l):
                @arrow
                def _cb9q57_6(i):
                    if not o.includes(i):
                        o.push(i)
                return itemsOf(l).forEach(_cb9q57_6)
            lists().forEach(_cb9q57_5)
            return o
        l = lists().find(lambda x: ("@" + x.name) == src)
        return itemsOf(l) if l else []
    X.listItemsOf = _cb9q57_3
    # ---------- the manager ----------
    toText = lambda: lists().map(lambda l: ("[" + String(l.name) + String((" | " + l.group) if l.group else "") + "]\n" + String(l.src))).join("\n\n")
    @arrow
    def _cb9q57_7(t):
        out = []
        cur = None
        @arrow
        def _cb9q57_8(ln):
            m = regex("^\\[([^\\]|]+?)\\s*(?:\\|\\s*([^\\]]*))?\\]\\s*$", "").exec(ln.trim())
            if m:
                cur = {"name": m[1].trim().replace(regex("\\s+", "g"), "_"), "group": (m[2] or "").trim(), "src": ""}
                out.push(cur)
            elif cur and (ln.trim() != ""):
                cur.src += ("\n" if cur.src else "") + ln.trim()
        t.split("\n").forEach(_cb9q57_8)
        return out
    fromText = _cb9q57_7
    @arrow
    async def _cb9q57_9():
        r = await openDialog({"title": "Dropdown Lists", "width": 520, "body": ("<p class=\"dlg-hint\">Each list starts with <b>[name | group]</b>, then one item per line, or a range like <b>=Sheet2!A1:A9</b>. The order here is the order in the dropdown.</p><textarea class=\"dlg-input\" id=\"ls-t\" rows=\"14\" spellcheck=\"false\" style=\"width:100%;font-family:ui-monospace,Menlo,monospace\">" + String(esc(toText() or "[nails | Hardware]\n2cm nail\n3cm nail\n\n[screws | Hardware]\nM3 screw\nM4 screw")) + "</textarea><label class=\"dlg-field\"><span><input type=\"checkbox\" id=\"ls-use\"> Use all these lists in the selected cells (names first, then the items)</span></label>"), "buttons": [{"label": "Save", "value": "ok", "primary": True}, {"label": "Cancel", "value": None}]})
        if r.value != "ok":
            return
        el = r.el
        parsed = fromText(el.querySelector("#ls-t").value)
        use = el.querySelector("#ls-use").checked
        @arrow
        def _cb9q57_10():
            book.lists = parsed
            if use:
                const R = rng()
                const s = sh()
                s.validation = (s.validation or []).filter(lambda x: not ((((x.range.r0 >= R.r0) and (x.range.r1 <= R.r1)) and (x.range.c0 >= R.c0)) and (x.range.c1 <= R.c1)))
                s.validation.push({"range": {"r0": R.r0, "r1": R.r1, "c0": R.c0, "c1": R.c1}, "type": "list", "op": "between", "v1": "", "v2": "", "list": "@*", "blank": True, "dropdown": True, "alert": "stop", "errTitle": "", "errMsg": "", "inTitle": "", "inMsg": ""})
        change(_cb9q57_10)
        toast(("Lists saved: " + parsed.length) + "!")
        if window.ImbuerPro and ImbuerPro.updateDvUi:
            try:
                ImbuerPro.updateDvUi()
            except Exception as e:
                pass
    X.listsDialog = _cb9q57_9
    # ---------- the picker: names (grouped) first, then the list, with Back and a filter box ----------
    pop = None
    @arrow
    def _cb9q57_11():
        if pop:
            pop.remove()
        pop = None
    X.closePick = _cb9q57_11
    @arrow
    def _cb9q57_12(rule, rc):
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
        pop.style.top = ((rc.y + rc.h) + 1) + "px"
        @arrow
        def _cb9q57_13(e):
            if e.target.tagName != "INPUT":
                e.preventDefault()
        pop.addEventListener("mousedown", _cb9q57_13)
        @arrow
        def _cb9q57_14(val, cat):
            X.closePick()
            @arrow
            def _cb9q57_15():
                setRaw(sh(), r, c, val)
                s = sh()
                s.cat = s.cat or {}
                if cat:
                    s.cat[idOf(r, c)] = cat
                else:
                    del s.cat[idOf(r, c)]
            change(_cb9q57_15)
            animCell(r, c, "in")
        put = _cb9q57_14
        @arrow
        def _cb9q57_16(q):
            q = (q or "").toLowerCase()
            h = ""
            if not view:
                let g = None
                @arrow
                def _cb9q57_17(l, i):
                    if q and (not l.name.toLowerCase().includes(q)):
                        return
                    if (l.group or "") != g:
                        g = l.group or ""
                        if g:
                            h += f"<div class=\"xl-g\">{esc(g)}</div>"
                    h += f"<button class=\"xl-i\" data-l=\"{i}\">{esc(l.name)} <small>{itemsOf(l).length}</small></button>"
                lists().forEach(_cb9q57_17)
                if not h:
                    h = "<div class=\"xl-e\">No lists yet. Make some in Data > Dropdown Lists!</div>"
            else:
                const l = lists().find(lambda x: x.name == view.name)
                const its = itemsOf(l) if l else []
                h = "" if single else f"<button class=\"xl-b\" data-back=\"1\">← {esc(view.name)}</button>"
                @arrow
                def _cb9q57_18(it, i):
                    if (not q) or it.toLowerCase().includes(q):
                        h += f"<button class=\"xl-i\" data-v=\"{i}\">{esc(it)}</button>"
                its.forEach(_cb9q57_18)
            pop.querySelector(".xl-list").innerHTML = h
        draw = _cb9q57_16
        pop.innerHTML = "<input class=\"xl-f\" placeholder=\"Filter…\"><div class=\"xl-list\"></div>"
        draw("")
        f = pop.querySelector(".xl-f")
        f.addEventListener("input", lambda: draw(f.value))
        @arrow
        def _cb9q57_19(e):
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
                const l = lists().find(lambda x: x.name == view.name)
                put(itemsOf(l)[+b.dataset.v], l.name)
        pop.addEventListener("click", _cb9q57_19)
        inner.appendChild(pop)
        f.focus()
        js(r"""setTimeout(() => document.addEventListener('mousedown', function off(e) { if (!pop || pop.contains(e.target)) return; X.closePick(); document.removeEventListener('mousedown', off); }), 0);""")
    X.pickList = _cb9q57_12
    # ---------- B8.type / B8.cat ----------
    prev = FE.evaluateWorkbook
    def _cb9q57_20(sheets):
        @arrow
        def _cb9q57_21(s, si):
            real = book.sheets[si]
            data = s.data
            ch = False
            for id in Object.keys(s.data):
                const v = s.data[id]
                if (((typeof(v)) == "string") and (v[0] == "=")) and regex("\\.(type|cat)\\b", "i").test(v):
                    @arrow
                    def _cb9q57_22(m, sn, ref):
                        sheet = book.sheets.find(lambda x: x.name.toLowerCase() == sn.toLowerCase()) if sn else real
                        if not sheet:
                            return m
                        k = ref.replace(regex("\\$", "g"), "").toUpperCase()
                        cat = (sheet.cat or {})[k]
                        if not cat:
                            const val = String("" if (sheet.data[k] == undefined) else sheet.data[k])
                            const l = lists().find(lambda x: itemsOf(x).includes(val))
                            cat = l.name if l else ""
                        return ("\"" + cat) + "\""
                    const t = v.replace(regex("\\b(?:([A-Za-z_][A-Za-z0-9_]*)\\.)?(\\$?[A-Z]{1,3}\\$?\\d+)\\.(?:type|cat)\\b", "gi"), _cb9q57_22)
                    if t != v:
                        if not ch:
                            data = Object.assign({}, s.data)
                            ch = True
                        data[id] = t
            return Object.assign({}, s, {"data": data}) if ch else s
        fixed = sheets.map(_cb9q57_21)
        return prev.call(this, fixed)
    FE.evaluateWorkbook = _cb9q57_20
    # ---------- #9: react to a click ----------
    @arrow
    def _cb9q57_23(code):
        s = sh()
        n = 0
        @arrow
        def _cb9q57_24(ln):
            if regex("^(insert|update|delete|select)\\b", "i").test(ln) and X.sql:
                X.sql(ln)
                n += 1
                return
            m = regex("^\\$?([A-Za-z]{1,3}\\$?\\d+)\\s*=\\s*(.+)$", "").exec(ln)
            if not m:
                return
            id = m[1].replace(regex("\\$", "g"), "").toUpperCase()
            p = rcOf(id)
            val = FE.computeFormula("=" + m[2], s.data)
            change(lambda: setRaw(s, p.r, p.c, String(val) if (((typeof(val)) == "number") or ((typeof(val)) == "string")) else ""))
            n += 1
        String(code or "").split(regex("\\n|;(?![^\"]*\"[^\"]*(?:\"[^\"]*\"[^\"]*)*$)", "")).map(lambda x: x.trim()).filter(Boolean).forEach(_cb9q57_24)
        return n
    X.runCode = _cb9q57_23
    js(r"""const rx = (s) => (s.react = s.react || {});""")
    declare rx
    @arrow
    async def _cb9q57_25():
        s = sh()
        id = idOf(sel.act.r, sel.act.c)
        cur = rx(s)[id] or {"kind": "url", "target": "", "label": ""}
        js(r"""const r = await openDialog({ title: 'React to Click · ' + id, width: 440, body: `<label class="dlg-field"><span>What happens</span><select class="dlg-input" id="rx-k">${[['url', 'Open a web address or file'], ['sheet', 'Go to another sheet or cell'], ['code', 'Run code (like A1 = A1 + 1)'], ['', 'Nothing (remove the button)']].map(([v, t]) => `<option value="${v}"${v === cur.kind ? ' selected' : ''}>${t}</option>`).join('')}</select></label><label class="dlg-field"><span>Address, sheet!cell or code</span><textarea class="dlg-input" id="rx-t" rows="3" spellcheck="false">${esc(cur.target)}</textarea></label><label class="dlg-field"><span>Button text</span><input class="dlg-input" id="rx-l" value="${esc(cur.label || '')}" placeholder="Go"></label>`, buttons: [{ label: 'Save', value: 'ok', primary: true }, { label: 'Cancel', value: null }] });""")
        declare r
        if r.value != "ok":
            return
        k = r.el.querySelector("#rx-k").value
        @arrow
        def _cb9q57_26():
            if not k:
                del rx(s)[id]
            else:
                rx(s)[id] = {"kind": k, "target": r.el.querySelector("#rx-t").value.trim(), "label": r.el.querySelector("#rx-l").value.trim()}
        change(_cb9q57_26)
        X.paintRx()
    X.reactDialog = _cb9q57_25
    rl = None
    @arrow
    def _cb9q57_27():
        if rl:
            rl.remove()
        rl = None
        s = sh()
        ks = Object.keys(s.react or {})
        host = document.getElementById("grid-inner")
        if (not ks.length) or (not host):
            return
        rl = document.createElement("div")
        rl.style.cssText = "position:absolute;left:0;top:0;pointer-events:none;z-index:6"
        @arrow
        def _cb9q57_28(id):
            p = rcOf(id)
            a = s.react[id]
            let rc
            try:
                rc = cellRect(p.r, p.c)
            except Exception as e:
                return
            if (not rc) or (not rc.w):
                return
            b = document.createElement("button")
            b.className = "xl-rx"
            b.textContent = a.label or ("▶" if (a.kind == "code") else ("↪" if (a.kind == "sheet") else "↗"))
            b.title = (a.kind + ": ") + a.target
            b.style.cssText = f"left:{(rc.x + rc.w) - 4}px;top:{rc.y + Math.max(1, (rc.h - 20) / 2)}px;transform:translateX(-100%)"
            b.addEventListener("mousedown", lambda e: e.stopPropagation())
            @arrow
            def _cb9q57_29(e):
                e.stopPropagation()
                X.fire(a)
            b.addEventListener("click", _cb9q57_29)
            rl.appendChild(b)
        ks.forEach(_cb9q57_28)
        host.appendChild(rl)
    X.paintRx = _cb9q57_27
    @arrow
    def _cb9q57_30(a):
        if a.kind == "url":
            let u = a.target
            if not regex("^[a-z][a-z0-9+.-]*:", "i").test(u):
                u = ("https://" + u) if regex("^[\\w.-]+\\.[a-z]{2,}", "i").test(u) else u
            window.open(u, "_blank", "noopener")
        elif a.kind == "sheet":
            if window.ImbuerPro:
                ImbuerPro.followLink({"url": "#" + a.target.replace(regex("^#", ""), "")})
        elif a.kind == "code":
            const n = X.runCode(a.target)
            toast("Done!" if n else "Nothing to run!")
    X.fire = _cb9q57_30
    rA2 = window.renderAll
    if (typeof(rA2)) == "function":
        def _cb9q57_31():
            o = rA2.apply(this, arguments)
            try:
                X.paintRx()
            except Exception as e:
                pass
            return o
        window.renderAll = _cb9q57_31
    @arrow
    def _cb9q57_32():
        try:
            X.paintRx()
        except Exception as e:
            pass
    setTimeout(_cb9q57_32, 900)
_cb9q57_1()
