# radix: js
# Imbuer, extras from the GitHub issues (part 5): the sheet browser with groups (#10) and a roomier sidebar (#17).
# s.group = a group name (use "Sales / 2026" for a sub-group), s.closed = the sheet is put away (its tab is hidden, its data stays).
def _cbmq31_1():
    js("'use strict'")
    js(r"""const X = (window.ImbuerXL = window.ImbuerXL || {}), esc = escapeHtml;""")
    declare X, esc
    @arrow
    def _cbmq31_2(k):
        try:
            return localStorage.getItem("imbuer-xl-" + k)
        except Exception as e:
            return None
    @arrow
    def _cbmq31_3(k, v):
        try:
            localStorage.setItem("imbuer-xl-" + k, v)
        except Exception as e:
            pass
    store = {"get": _cbmq31_2, "set": _cbmq31_3}
    # ---------- tabs: closed sheets hide ----------
    dst = window.drawSheetTabs
    if (typeof(dst)) == "function":
        def _cbmq31_4():
            o = dst.apply(this, arguments)
            @arrow
            def _cbmq31_5(b):
                s = book.sheets[+b.dataset.i]
                b.style.display = "none" if (s and s.closed) else ""
            document.querySelectorAll("#sheet-tabs .stab").forEach(_cbmq31_5)
            return o
        window.drawSheetTabs = _cbmq31_4
    openOnes = lambda: book.sheets.map(lambda s, i: i).filter(lambda i: not book.sheets[i].closed)
    @arrow
    def _cbmq31_6(i, closed):
        s = book.sheets[i]
        if not s:
            return
        if closed:
            s.closed = True
            if i == book.active:
                const o = openOnes()[0]
                if o != undefined:
                    switchSheet(o)
        else:
            del s.closed
        persistSheets()
        drawSheetTabs()
        if not openOnes().length:
            setTimeout(lambda: X.browser(), 50)
    X.setClosed = _cbmq31_6
    # ---------- the browser ----------
    @arrow
    async def _cbmq31_7():
        @arrow
        def _cbmq31_8(el, q):
            q = (q or "").toLowerCase()
            groups = new Map()
            @arrow
            def _cbmq31_9(s, i):
                if (q and (not s.name.toLowerCase().includes(q))) and (not (s.group or "").toLowerCase().includes(q)):
                    return
                g = s.group or ""
                if not groups.has(g):
                    groups.set(g, [])
                groups.get(g).push(i)
            book.sheets.forEach(_cbmq31_9)
            h = ""
            @arrow
            def _cbmq31_10(g):
                depth = (g.split("/").length - 1) if g else 0
                h += ("<div class=\"sb-g\" style=\"padding-left:" + String(depth * 14) + "px\">" + String(("📁 " + esc(g)) if g else "No group") + "</div>")
                @arrow
                def _cbmq31_11(i):
                    s = book.sheets[i]
                    used = Object.keys(s.data).length
                    h += ("<div class=\"sb-r" + String(" closed" if s.closed else "") + "\" style=\"margin-left:" + String((depth * 14) + 10) + "px\"><button data-go=\"" + String(i) + "\">" + String(esc(s.name)) + "</button><small>" + String(used) + " cells</small><input class=\"sb-grp\" data-grp=\"" + String(i) + "\" value=\"" + String(esc(s.group or "")) + "\" placeholder=\"group\"><button data-tog=\"" + String(i) + "\">" + String("Open" if s.closed else "Close") + "</button></div>")
                groups.get(g).forEach(_cbmq31_11)
            [*groups.keys()].sort(lambda a, b: a.localeCompare(b)).forEach(_cbmq31_10)
            el.querySelector(".sb-list").innerHTML = h or "<p class=\"dlg-hint\">No sheets match!</p>"
        draw = _cbmq31_8
        @arrow
        def _cbmq31_12(el, done):
            draw(el, "")
            el.querySelector(".sb-q").addEventListener("input", lambda e: draw(el, e.target.value))
            @arrow
            def _cbmq31_13(e):
                t = e.target
                if t.dataset.tog != None:
                    X.setClosed(+t.dataset.tog, not book.sheets[+t.dataset.tog].closed)
                    draw(el, el.querySelector(".sb-q").value)
                elif t.dataset.go != None:
                    const i = +t.dataset.go
                    del book.sheets[i].closed
                    drawSheetTabs()
                    switchSheet(i)
                    done("ok")
            el.addEventListener("click", _cbmq31_13)
            @arrow
            def _cbmq31_14(e):
                i = e.target.dataset and e.target.dataset.grp
                if i == None:
                    return
                book.sheets[+i].group = e.target.value.trim().replace(regex("\\s*\\/\\s*", "g"), " / ")
                persistSheets()
                draw(el, el.querySelector(".sb-q").value)
                X.side()
            el.addEventListener("change", _cbmq31_14)
        @arrow
        def _cbmq31_15(r):
            if r.value == "new":
                const s = addSheet()
                if s:
                    X.side()
        await openDialog({"title": "Sheet Browser", "width": 560, "body": "<input class=\"dlg-input sb-q\" placeholder=\"Search sheets and groups…\" style=\"width:100%;margin-bottom:8px\"><div class=\"sb-list\"></div><p class=\"dlg-hint\">Type a group name to file a sheet (use <b>Sales / 2026</b> for a sub-group). Closed sheets are put away: their tabs hide but nothing is lost.</p>", "buttons": [{"label": "New sheet", "value": "new"}, {"label": "Done", "value": "ok", "primary": True}], "onOpen": _cbmq31_12}).then(_cbmq31_15)
        X.side()
    X.browser = _cbmq31_7
    # ---------- sidebar: collapsible sections, sheets, tools and functions ----------
    SEC = []
    def ensureSections(nav):
        @arrow
        def _cbmq31_16(l):
            if l.dataset.xl:
                return
            l.dataset.xl = 1
            key = "sec-" + l.textContent.trim()
            st = l.nextElementSibling
            if (not st) or (not st.classList.contains("pad-stack")):
                return
            l.classList.add("xl-fold")
            @arrow
            def _cbmq31_17(on):
                st.style.display = "none" if on else ""
                l.classList.toggle("shut", on)
            apply = _cbmq31_17
            apply(store.get(key) == "1")
            @arrow
            def _cbmq31_18():
                on = st.style.display != "none"
                apply(on)
                store.set(key, "1" if on else "0")
            l.addEventListener("click", _cbmq31_18)
        nav.querySelectorAll(".side-label").forEach(_cbmq31_16)
    @arrow
    def _cbmq31_19():
        nav = document.getElementById("classic-side")
        if not nav:
            return
        ensureSections(nav)
        box = document.getElementById("xl-side")
        foot = nav.querySelector(".side-foot")
        if not box:
            box = document.createElement("div")
            box.id = "xl-side"
            nav.insertBefore(box, foot)
            box.innerHTML = "<div class=\"side-label xl-fold\" data-k=\"data\">Data</div><div class=\"pad-stack\" data-s=\"data\">\n        <button class=\"pad-btn\" data-x=\"dr\">Data Range</button><button class=\"pad-btn\" data-x=\"form\">Form View</button><button class=\"pad-btn\" data-x=\"sql\">Query Window</button><button class=\"pad-btn\" data-x=\"lists\">Dropdown Lists</button><button class=\"pad-btn\" data-x=\"react\">React to Click</button></div>\n        <div class=\"side-label xl-fold\" data-k=\"sheets\">Sheets <span class=\"xl-br\" data-x=\"browser\" title=\"Open the sheet browser\">Browse</span></div><div class=\"pad-stack xl-sheets\" data-s=\"sheets\"></div>\n        <div class=\"side-label xl-fold\" data-k=\"funcs\">Functions</div><div class=\"pad-stack\" data-s=\"funcs\"><input class=\"xl-fq\" placeholder=\"Find a function…\"><div class=\"xl-fl\"></div></div>"
            @arrow
            def _cbmq31_20(e):
                x = e.target.closest("[data-x]")
                k = e.target.closest(".xl-fold")
                g = e.target.closest("[data-go]")
                if x:
                    const f = {"dr": X.drDialog, "form": X.form, "sql": X.queryWindow, "lists": X.listsDialog, "react": X.reactDialog, "browser": X.browser}[x.dataset.x]
                    f and f()
                    return
                if g:
                    const i = +g.dataset.go
                    del book.sheets[i].closed
                    drawSheetTabs()
                    switchSheet(i)
                    X.side()
                    return
                if k and k.dataset.k:
                    const st = box.querySelector(f"[data-s=\"{k.dataset.k}\"]")
                    const on = st.style.display != "none"
                    st.style.display = "none" if on else ""
                    k.classList.toggle("shut", on)
                    store.set("sec-" + k.dataset.k, "1" if on else "0")
            box.addEventListener("click", _cbmq31_20)
            const fq = box.querySelector(".xl-fq")
            const fl = box.querySelector(".xl-fl")
            @arrow
            def _cbmq31_21():
                q = fq.value.toLowerCase()
                fl.innerHTML = FormulaEngine.functionList().filter(lambda f: (not q) or f.name.toLowerCase().includes(q)).slice(0, 40).map(lambda f: ("<button class=\"xl-fn\" data-fn=\"" + String(f.name) + "\" title=\"" + String(esc(((f.sig or "") + " ") + (f.desc or ""))) + "\">" + String(f.name) + "</button>")).join("")
            const fn = _cbmq31_21
            fq.addEventListener("input", fn)
            fn()
            fl.addEventListener("mousedown", lambda e: e.preventDefault())
            @arrow
            def _cbmq31_22(e):
                b = e.target.closest("[data-fn]")
                if b:
                    insertFunctionName(b.dataset.fn)
            fl.addEventListener("click", _cbmq31_22)
            @arrow
            def _cbmq31_23(k):
                if store.get("sec-" + k) == "1":
                    box.querySelector(f"[data-s=\"{k}\"]").style.display = "none"
                    box.querySelector(f"[data-k=\"{k}\"]").classList.add("shut")
            ["data", "sheets", "funcs"].forEach(_cbmq31_23)
        list = box.querySelector(".xl-sheets")
        h = ""
        last = None
        idx = book.sheets.map(lambda s, i: i).sort(lambda a, b: (book.sheets[a].group or "").localeCompare(book.sheets[b].group or "") or (a - b))
        @arrow
        def _cbmq31_24(i):
            s = book.sheets[i]
            if s.closed:
                return
            if (s.group or "") != last:
                last = s.group or ""
                if last:
                    h += f"<div class=\"xl-sg\">{esc(last)}</div>"
            h += ("<button class=\"pad-btn" + String(" xl-on" if (i == book.active) else "") + "\" data-go=\"" + String(i) + "\">" + String(esc(s.name)) + "</button>")
        idx.forEach(_cbmq31_24)
        list.innerHTML = h
    X.side = _cbmq31_19
    sw = window.switchSheet
    if (typeof(sw)) == "function":
        def _cbmq31_25():
            o = sw.apply(this, arguments)
            try:
                X.side()
            except Exception as e:
                pass
            return o
        window.switchSheet = _cbmq31_25
    @arrow
    def _cbmq31_26():
        try:
            X.side()
            drawSheetTabs()
            if not openOnes().length:
                X.browser()
        except Exception as e:
            pass
    setTimeout(_cbmq31_26, 700)
_cbmq31_1()
# a Browse button next to the sheet tabs, so the browser works in every layout
def _cbmq31_27():
    def add():
        tabs = document.getElementById("sheet-tabs")
        if (not tabs) or document.getElementById("xl-browse"):
            return
        b = document.createElement("button")
        b.id = "xl-browse"
        b.type = "button"
        b.title = "Sheet browser: groups, open and close sheets"
        b.innerHTML = "<svg viewBox=\"0 0 24 24\" width=\"16\" height=\"16\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><path d=\"M3 7a2 2 0 0 1 2-2h4l2 2h8a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z\"/></svg>"
        b.addEventListener("click", lambda: window.ImbuerXL.browser())
        tabs.parentNode.insertBefore(b, tabs)
    if document.readyState == "loading":
        document.addEventListener("DOMContentLoaded", add)
    else:
        add()
    setTimeout(add, 900)
_cbmq31_27()
