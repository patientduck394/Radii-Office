# radix: js
# Imbuer, extras from the GitHub issues (part 5): the sheet browser with groups (#10) and a roomier sidebar (#17).
# s.group = a group name (use "Sales / 2026" for a sub-group), s.closed = the sheet is put away (its tab is hidden, its data stays).
def fn_mq31():
    use strict
    X = (window.ImbuerXL := window.ImbuerXL or {})
    esc = escapeHtml
    def get_2(k):
        try:
            return localStorage.getItem("imbuer-xl-" + k)
        except Exception as e:
            return None
    def set_2(k, v):
        try:
            localStorage.setItem("imbuer-xl-" + k, v)
        except Exception as e:
            pass
    store = {"get": get_2, "set": set_2}
    # ---------- tabs: closed sheets hide ----------
    dst = window.drawSheetTabs
    if typeof(dst) == "function":
        @function
        def draw_sheet_tabs():
            o = dst.apply(this, arguments)
            def each_b(b):
                s = book.sheets[+b.dataset.i]
                b.style.display = "none" if s and s.closed else ""
            document.querySelectorAll("#sheet-tabs .stab").forEach(each_b)
            return o
        window.drawSheetTabs = draw_sheet_tabs
    def openOnes():
        def map_s(s, i):
            return i
        def keep_i(i):
            return not book.sheets[i].closed
        return book.sheets.map(map_s).filter(keep_i)
    def set_closed(i, closed):
        s = book.sheets[i]
        if not s:
            return
        if closed:
            s.closed = True
            if i == book.active:
                o = openOnes()[0]
                if o != undefined:
                    switchSheet(o)
        else:
            del s.closed
        persistSheets()
        drawSheetTabs()
        if not openOnes().length:
            def later():
                return X.browser()
            setTimeout(later, 50)
    X.setClosed = set_closed
    # ---------- the browser ----------
    async def browser_2():
        def draw(el, q):
            q = (q or "").toLowerCase()
            groups = Map()
            def each_s(s, i):
                if q and not s.name.toLowerCase().includes(q) and not (s.group or "").toLowerCase().includes(q):
                    return
                g = s.group or ""
                if not groups.has(g):
                    groups.set(g, [])
                groups.get(g).push(i)
            book.sheets.forEach(each_s)
            h = ""
            def compare_a(a, b):
                return a.localeCompare(b)
            def each_g(g):
                depth = g.split("/").length - 1 if g else 0
                h += ("<div class=\"sb-g\" style=\"padding-left:" + String(depth * 14) + "px\">" + String("📁 " + esc(g) if g else "No group") + "</div>")
                def each_i(i):
                    s = book.sheets[i]
                    used = Object.keys(s.data).length
                    h += ("<div class=\"sb-r" + String(" closed" if s.closed else "") + "\" style=\"margin-left:" + String(depth * 14 + 10) + "px\"><button data-go=\"" + String(i) + "\">" + String(esc(s.name)) + "</button><small>" + String(used) + " cells</small><input class=\"sb-grp\" data-grp=\"" + String(i) + "\" value=\"" + String(esc(s.group or "")) + "\" placeholder=\"group\"><button data-tog=\"" + String(i) + "\">" + String("Open" if s.closed else "Close") + "</button></div>")
                groups.get(g).forEach(each_i)
            [*groups.keys()].sort(compare_a).forEach(each_g)
            el.querySelector(".sb-list").innerHTML = h or "<p class=\"dlg-hint\">No sheets match!</p>"
        def on_open(el, done):
            draw(el, "")
            def on_input(e):
                return draw(el, e.target.value)
            el.querySelector(".sb-q").addEventListener("input", on_input)
            def on_click(e):
                t = e.target
                if t.dataset.tog != None:
                    X.setClosed(+t.dataset.tog, not book.sheets[+t.dataset.tog].closed)
                    draw(el, el.querySelector(".sb-q").value)
                elif t.dataset.go != None:
                    i = +t.dataset.go
                    del book.sheets[i].closed
                    drawSheetTabs()
                    switchSheet(i)
                    done("ok")
            el.addEventListener("click", on_click)
            def on_change(e):
                i = e.target.dataset and e.target.dataset.grp
                if i == None:
                    return
                book.sheets[+i].group = e.target.value.trim().replace(regex(r"\s*\/\s*", "g"), " / ")
                persistSheets()
                draw(el, el.querySelector(".sb-q").value)
                X.side()
            el.addEventListener("change", on_change)
        def then_r(r):
            if r.value == "new":
                s = addSheet()
                if s:
                    X.side()
        await openDialog({"title": "Sheet Browser", "width": 560, "body": "<input class=\"dlg-input sb-q\" placeholder=\"Search sheets and groups…\" style=\"width:100%;margin-bottom:8px\"><div class=\"sb-list\"></div><p class=\"dlg-hint\">Type a group name to file a sheet (use <b>Sales / 2026</b> for a sub-group). Closed sheets are put away: their tabs hide but nothing is lost.</p>", "buttons": [{"label": "New sheet", "value": "new"}, {"label": "Done", "value": "ok", "primary": True}], "onOpen": on_open}).then(then_r)
        X.side()
    X.browser = browser_2
    # ---------- sidebar: collapsible sections, sheets, tools and functions ----------
    SEC = []
    def ensureSections(nav):
        def each_l(l):
            if l.dataset.xl:
                return
            l.dataset.xl = 1
            key = "sec-" + l.textContent.trim()
            st = l.nextElementSibling
            if not st or not st.classList.contains("pad-stack"):
                return
            l.classList.add("xl-fold")
            def apply(on):
                st.style.display = "none" if on else ""
                l.classList.toggle("shut", on)
            apply(store.get(key) == "1")
            def on_click_2():
                on = st.style.display != "none"
                apply(on)
                store.set(key, "1" if on else "0")
            l.addEventListener("click", on_click_2)
        nav.querySelectorAll(".side-label").forEach(each_l)
    def side_2():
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
            def on_click_3(e):
                x = e.target.closest("[data-x]")
                k = e.target.closest(".xl-fold")
                g = e.target.closest("[data-go]")
                if x:
                    f = {"dr": X.drDialog, "form": X.form, "sql": X.queryWindow, "lists": X.listsDialog, "react": X.reactDialog, "browser": X.browser}[x.dataset.x]
                    f and f()
                    return
                if g:
                    i = +g.dataset.go
                    del book.sheets[i].closed
                    drawSheetTabs()
                    switchSheet(i)
                    X.side()
                    return
                if k and k.dataset.k:
                    st = box.querySelector(f"[data-s=\"{k.dataset.k}\"]")
                    on = st.style.display != "none"
                    st.style.display = "none" if on else ""
                    k.classList.toggle("shut", on)
                    store.set("sec-" + k.dataset.k, "1" if on else "0")
            box.addEventListener("click", on_click_3)
            fq = box.querySelector(".xl-fq")
            fl = box.querySelector(".xl-fl")
            def fn_2():
                q = fq.value.toLowerCase()
                def keep_f(f):
                    return not q or f.name.toLowerCase().includes(q)
                def map_f(f):
                    return ("<button class=\"xl-fn\" data-fn=\"" + String(f.name) + "\" title=\"" + String(esc((f.sig or "") + " " + (f.desc or ""))) + "\">" + String(f.name) + "</button>")
                fl.innerHTML = FormulaEngine.functionList().filter(keep_f).slice(0, 40).map(map_f).join("")
            fn = fn_2
            fq.addEventListener("input", fn)
            fn()
            def on_mousedown(e):
                return e.preventDefault()
            fl.addEventListener("mousedown", on_mousedown)
            def on_click_4(e):
                b = e.target.closest("[data-fn]")
                if b:
                    insertFunctionName(b.dataset.fn)
            fl.addEventListener("click", on_click_4)
            def each_k(k):
                if store.get("sec-" + k) == "1":
                    box.querySelector(f"[data-s=\"{k}\"]").style.display = "none"
                    box.querySelector(f"[data-k=\"{k}\"]").classList.add("shut")
            ["data", "sheets", "funcs"].forEach(each_k)
        list = box.querySelector(".xl-sheets")
        h = ""
        last = None
        def map_s_2(s, i):
            return i
        def compare_a_2(a, b):
            return (book.sheets[a].group or "").localeCompare(book.sheets[b].group or "") or a - b
        idx = book.sheets.map(map_s_2).sort(compare_a_2)
        def each_i_2(i):
            s = book.sheets[i]
            if s.closed:
                return
            if (s.group or "") != last:
                last = s.group or ""
                if last:
                    h += f"<div class=\"xl-sg\">{esc(last)}</div>"
            h += ("<button class=\"pad-btn" + String(" xl-on" if i == book.active else "") + "\" data-go=\"" + String(i) + "\">" + String(esc(s.name)) + "</button>")
        idx.forEach(each_i_2)
        list.innerHTML = h
    X.side = side_2
    sw = window.switchSheet
    if typeof(sw) == "function":
        @function
        def switch_sheet():
            o = sw.apply(this, arguments)
            try:
                X.side()
            except Exception as e:
                pass
            return o
        window.switchSheet = switch_sheet
    def later_2():
        try:
            X.side()
            drawSheetTabs()
            if not openOnes().length:
                X.browser()
        except Exception as e:
            pass
    setTimeout(later_2, 700)
fn_mq31()
# a Browse button next to the sheet tabs, so the browser works in every layout
def fn_mq31_2():
    def add():
        tabs = document.getElementById("sheet-tabs")
        if not tabs or document.getElementById("xl-browse"):
            return
        b = document.createElement("button")
        b.id = "xl-browse"
        b.type = "button"
        b.title = "Sheet browser: groups, open and close sheets"
        b.innerHTML = "<svg viewBox=\"0 0 24 24\" width=\"16\" height=\"16\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><path d=\"M3 7a2 2 0 0 1 2-2h4l2 2h8a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z\"/></svg>"
        def on_click_5():
            return window.ImbuerXL.browser()
        b.addEventListener("click", on_click_5)
        tabs.parentNode.insertBefore(b, tabs)
    if document.readyState == "loading":
        document.addEventListener("DOMContentLoaded", add)
    else:
        add()
    setTimeout(add, 900)
fn_mq31_2()
