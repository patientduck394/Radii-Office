# radix: js
# =====================================================================
# Documents! Every office app can keep MANY saved documents, not just one!
# File > Documents lists them all (saved in this browser): open one, start a new one, make a copy, rename or delete.
# Under the hood each document is its own Radii file (the app's ?file=ID link, see radii-file.js), so nothing else in the
# app has to change. Load this right after office-shell.js (identical copy per app)!
# =====================================================================
def fn_khix():
    use strict
    RF = window.RadiiFile
    # OfficeShell apps get a File > Documents page; apps without it (Imbuer, Zonerider, Inkpath) call RadiiDocs.mount(element) or RadiiDocs.openDialog()
    OS = window.OfficeShell
    if not RF or not RF.ids or window.RadiiDocs:
        return
    shell = not not OS
    orig = OS.init if shell else None
    cfgRef = None if shell else {"key": (location.pathname.split("/").filter(Boolean).slice(-2)[0] or "app").replace(regex(r"\.html?$", ""), "") or "app", "title": None}
    if not shell:
        # (Vadivam icons, like the File menus of the other apps)
        svgs = {"file": "<path d=\"M20 12c0-4.2-5.8-10-10-10H8.8c-1.68 0-2.52 0-3.162.327a3 3 0 0 0-1.311 1.311C4 4.28 4 5.12 4 6.8v10.4c0 1.68 0 2.52.327 3.162a3 3 0 0 0 1.311 1.311C6.28 22 7.12 22 8.8 22h6.4c1.68 0 2.52 0 3.162-.327a3 3 0 0 0 1.311-1.311C20 19.72 20 18.88 20 17.2Zm0 0a3 3 0 0 0-3-3c-1.4 0-2.1 0-2.635-.273a2.5 2.5 0 0 1-1.092-1.092C13 7.1 13 6.4 13 5a3 3 0 0 0-3-3\"/>", "newDoc": "<path d=\"M20 12c0-4.2-5.8-10-10-10H8.8c-1.68 0-2.52 0-3.162.327a3 3 0 0 0-1.311 1.311C4 4.28 4 5.12 4 6.8v10.4c0 1.68 0 2.52.327 3.162a3 3 0 0 0 1.311 1.311C6.28 22 7.12 22 8.8 22h6.4c1.68 0 2.52 0 3.162-.327a3 3 0 0 0 1.311-1.311C20 19.72 20 18.88 20 17.2Zm0 0a3 3 0 0 0-3-3c-1.4 0-2.1 0-2.635-.273a2.5 2.5 0 0 1-1.092-1.092C13 7.1 13 6.4 13 5a3 3 0 0 0-3-3M8 15.5h5M10.5 18v-5\"/>", "export": "<path d=\"M3 17.005C3 19.203 4.58 22 7.375 22h9.25C19.422 22 21 19.2 21 17m-9 0V2m6.5 6.094a12.56 12.56 0 0 1-5.276-4.334L12 2l-1.224 1.76A12.56 12.56 0 0 1 5.5 8.094\"/>", "copy": "<path d=\"m12.962 21.81.242-.076a12.98 12.98 0 0 0 8.606-8.777c.19-.46.19-1.043.19-2.207A3.747 3.747 0 0 0 18.255 7h-2.45c-3.08 0-4.619 0-5.795.6A5.5 5.5 0 0 0 7.608 10C7 11.176 7 12.716 7 15.794v2.455A3.75 3.75 0 0 0 10.757 22c1.163 0 1.746 0 2.205-.19a2.5 2.5 0 0 0 1.352-1.353c.19-.459.19-1.043.19-2.207s0-1.747.19-2.207a2.5 2.5 0 0 1 1.353-1.353c.458-.19 1.041-.19 2.205-.19s1.746 0 2.206-.19a2.5 2.5 0 0 0 1.352-1.353M7 17c-2.751 0-4.991-2.239-4.997-5q-.006-2.305.001-4.61C2.015 4.396 4.458 2 7.451 2h4.555a5 5 0 0 1 4.997 5\"/>", "clock": "<path d=\"M12 6.75v6l4 2\"/><path d=\"M2 12a10 10 0 0 1 20 0c0 2.626-1.072 5.214-2.929 7.071A10.1 10.1 0 0 1 12 22a10.1 10.1 0 0 1-7.071-2.929A10.1 10.1 0 0 1 2 12\"/>", "trash": "<path d=\"M4 6h16M8.923 6c0-5.313 6.154-5.313 6.154 0M13.6 10.367a26.8 26.8 0 0 1 0 6.537m-3.2-6.536a26.8 26.8 0 0 0 0 6.536M5.6 8.706s-.252 6.219.445 9.227C6.73 20.89 7.8 22 10.741 22h2.518c2.941 0 4.012-1.11 4.697-4.067.697-3.008.444-9.227.444-9.227\"/>", "pen": "<path d=\"M8.153 20.145a11.14 11.14 0 0 1-5.298-5.298L14.603 3.098a3.747 3.747 0 0 1 5.299 5.3L8.665 19.632c-.505.505-.757.757-1.052.938a3 3 0 0 1-.844.35c-.336.08-.693.08-1.407.08H2.01L2 16.91c0-.774.308-1.516.855-2.063M15 21h7\"/>", "star": "<path d=\"M12 3l2.7 5.6 6.1.8-4.5 4.2 1.1 6-5.4-2.9-5.4 2.9 1.1-6-4.5-4.2 6.1-.8z\"/>", "check": "<path d=\"M5 12l5 5 9-10\"/>"}
        def ico_2(n):
            return "<svg class=\"os-ico\" viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\" width=\"18\" height=\"18\">" + (svgs[n] or svgs.file) + "</svg>"
        def toast_2(m):
            t = document.createElement("div")
            t.textContent = m
            t.style.cssText = "position:fixed;left:50%;bottom:30px;transform:translateX(-50%);background:#1f2937;color:#fff;padding:9px 16px;border-radius:10px;font:600 13px system-ui;z-index:2147483200;box-shadow:0 6px 20px rgba(0,0,0,.3)"
            document.body.appendChild(t)
            def later_2():
                t.remove()
            setTimeout(later_2, 1800)
        def confirm_2(title, text):
            return Promise.resolve(window.confirm(text))
        OS = {"ico": ico_2, "toast": toast_2, "confirm": confirm_2}
    def lsGet(k, d):
        try:
            v = window.localStorage.getItem(k)
            return d if v is null else JSON.parse(v)
        except Exception as e:
            return d
    def lsSet(k, v):
        try:
            window.localStorage.setItem(k, JSON.stringify(v))
        except Exception as e:
            pass
    def esc(s):
        def replace_c(c):
            return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c]
        return String("" if s == None else s).replace(regex(r'[&<>"]', "g"), replace_c)
    def regKey():
        return "radii_docs_" + (cfgRef.key if cfgRef else "app")
    # the library: { docs: { id: { name, auto, created, modified } } }, '' is the app's main document
    def load():
        r = lsGet(regKey(), None)
        return r if r and r.docs else {"docs": {}}
    def save(r):
        lsSet(regKey(), r)
    def appTitle():
        try:
            t = String(cfgRef.title() or "").trim() if cfgRef and typeof(cfgRef.title) == "function" else ""
            return t.slice(0, 60) if t and t != "Not signed in" else ""
        except Exception as e:
            return ""
    # makes sure the library knows the open document and every document that is in storage
    def sync():
        r = load()
        now = Date.now()
        changed = False
        ids = [""].concat(RF.ids())
        def each_id(id):
            if not r.docs[id]:
                if id and not RF.size(id):
                    return
                r.docs[id] = {"name": "", "auto": True, "created": now, "modified": now}
                changed = True
        ids.forEach(each_id)
        cur = r.docs[RF.id] or (r.docs[RF.id] := {"name": "", "auto": True, "created": now, "modified": now})
        t = appTitle()
        if cur.auto and t and cur.name != t:
            cur.name = t
            changed = True
        if RF.touched() > (cur._seen or 0):
            cur._seen = RF.touched()
            cur.modified = RF.touched()
            changed = True
        if changed:
            save(r)
        return r
    def nameOf(r, id):
        d = r.docs[id]
        return d and d.name or ("Document " + id.slice(0, 4) if id else "Main document")
    def kb(n):
        return n + " B" if n < 1024 else (Math.round(n / 102.4) / 10 + " KB" if n < 1048576 else Math.round(n / 104857.6) / 10 + " MB")
    def when(t):
        if not t:
            return "not edited yet"
        d = Date(t)
        days = Math.floor((Date.now() - t) / 86400000)
        time = d.toLocaleTimeString(undefined, {"hour": "numeric", "minute": "2-digit"})
        return "today " + time if days < 1 and d.getDate() == Date().getDate() else ("yesterday " + time if days < 2 else d.toLocaleDateString(undefined, {"month": "short", "day": "numeric", "year": "numeric"}))
    # a name is read-only (so a click on the row switches to it) until it is double-clicked
    def renameOnDblClick(input):
        def on_dblclick():
            input.readOnly = False
            input.focus()
            input.select()
        input.addEventListener("dblclick", on_dblclick)
        def on_blur():
            input.readOnly = True
        input.addEventListener("blur", on_blur)
    renameHook = None
    # an app that keeps its own title (Imbuer's workbook name) hears about a rename of the open document
    def go(id):
        try:
            window.localStorage.setItem("radii_last_doc_" + (cfgRef.key if cfgRef else "app"), id)
        except Exception as e:
            pass
        def later_3():
            location.href = RF.link(id)
        setTimeout(later_3, 220)
    def newDocument(r):
        id = RF.newId()
        n = Object.keys(r.docs).length
        r.docs[id] = {"name": "Untitled document " + (n + 1), "auto": False, "created": Date.now(), "modified": Date.now()}
        save(r)
        OS.toast("New document!")
        go(id)
    # "New" in an app wipes the open document: this first stores the open one in File > Documents (so nothing is lost,
    # and both can be renamed or deleted there)
    def archive():
        try:
            if not RF.size(RF.id):
                return False
            r = sync()
            cur = r.docs[RF.id] or {}
            nid = RF.newId()
            RF.copy(RF.id, nid)
            r.docs[nid] = {"name": nameOf(r, RF.id) + ("" if cur.auto else " (earlier)"), "auto": False, "created": cur.created or Date.now(), "modified": cur.modified or Date.now()}
            save(r)
            OS.toast("The earlier document is kept in File > Documents!")
            return True
        except Exception as e:
            return False
    def copyDocument(r, id):
        nid = RF.newId()
        RF.copy(id, nid)
        r.docs[nid] = {"name": nameOf(r, id) + " (copy)", "auto": False, "created": Date.now(), "modified": Date.now()}
        save(r)
        OS.toast("Made a copy!")
    def render(b):
        r = sync()
        b.innerHTML = "<h1>Documents</h1><p class=\"rd-hint\">Every document you keep is saved in this browser. Open one, start a new one, make a copy, rename it or delete it. Download a copy from File &gt; Save As (or Export) to keep one anywhere else!</p>" + "<div class=\"rd-bar\"><button type=\"button\" class=\"rd-new\">" + OS.ico("newDoc") + "<span>New document</span></button></div><div class=\"rd-list\"></div>"
        list = b.querySelector(".rd-list")
        def keep_id(id):
            return id == RF.id or id == "" or RF.size(id)
        ids = Object.keys(r.docs).filter(keep_id)
        def compare_a(a, c):
            return (-1 if a == RF.id else 0) - (-1 if c == RF.id else 0) or (r.docs[c].modified or 0) - (r.docs[a].modified or 0)
        ids.sort(compare_a)
        def each_id_2(id):
            d = r.docs[id]
            cur = id == RF.id
            row = document.createElement("div")
            row.className = "rd-row" + (" rd-cur" if cur else "")
            row.innerHTML = ("<img class=\"rd-fav\" src=\"favicon-96.png\" alt=\"\">" if b.classList.contains("rd-embed") else "<span class=\"rd-ico\">" + OS.ico("file") + "</span>") + "<div class=\"rd-main\"><input class=\"rd-name\" readonly title=\"Click the pencil (or double-click) to rename\" spellcheck=\"false\" aria-label=\"Document name\" value=\"" + esc(nameOf(r, id)) + "\"><span class=\"rd-meta\">" + ("<b class=\"rd-badge\">Open now</b> " if cur else "") + "Edited " + esc(when(d.modified)) + " · " + esc(kb(RF.size(id))) + "</span></div>" + "<div class=\"rd-act\">" + ("" if cur else "<button type=\"button\" class=\"rd-open\">Open</button>") + "<button type=\"button\" class=\"rd-ren\" title=\"Rename this document\">" + OS.ico("pen") + "</button>" + ("<button type=\"button\" class=\"rd-hist\" title=\"Version history\">" + OS.ico("clock") + "</button>" if cur and not histOff() else "") + "<button type=\"button\" class=\"rd-tab\" title=\"Open in a new tab\">" + OS.ico("export") + "</button>" + "<button type=\"button\" class=\"rd-copy\" title=\"Make a copy\">" + OS.ico("copy") + "</button>" + ("" if cur else "<button type=\"button\" class=\"rd-del\" title=\"Delete this document\">" + OS.ico("trash") + "</button>") + "</div>"
            input = row.querySelector(".rd-name")
            def rename():
                v = input.value.trim().slice(0, 60) or nameOf(r, id)
                rr = load()
                if not rr.docs[id]:
                    rr.docs[id] = {"created": Date.now(), "modified": Date.now()}
                if rr.docs[id].name != v:
                    rr.docs[id].name = v
                    rr.docs[id].auto = False
                    save(rr)
                input.value = v
                try:
                    if id == RF.id and renameHook:
                        renameHook(v)
                except Exception as e:
                    pass
                try:
                    if id == RF.id and OS.sync:
                        OS.sync()
                except Exception as e:
                    pass
            input.addEventListener("change", rename)
            renameOnDblClick(input)
            def on_keydown(e):
                if e.key == "Enter":
                    e.preventDefault()
                    input.blur()
            input.addEventListener("keydown", on_keydown)
            def on(sel, fn):
                x = row.querySelector(sel)
                if x:
                    x.addEventListener("click", fn)
            # clicking anywhere on a row (not its name box or buttons) switches to that document
            if not cur:
                def on_click(e):
                    if not e.target.closest("button, input:not([readonly])"):
                        go(id)
                row.addEventListener("click", on_click)
            def on_fn():
                go(id)
            on(".rd-open", on_fn)
            def on_fn_2():
                input.readOnly = False
                input.focus()
                input.select()
            on(".rd-ren", on_fn_2)
            on(".rd-hist", openHistory)
            def on_fn_3():
                window.open(RF.link(id), "_blank", "noopener")
            on(".rd-tab", on_fn_3)
            def on_fn_4():
                copyDocument(load(), id)
                render(b)
            on(".rd-copy", on_fn_4)
            def on_fn_5():
                def then_ok(ok):
                    if not ok:
                        return
                    RF.remove(id)
                    purgeHistory(id)
                    rr = load()
                    del rr.docs[id]
                    save(rr)
                    OS.toast("Deleted!")
                    render(b)
                OS.confirm("Delete document", "Delete \"" + nameOf(r, id) + "\" for good? This cannot be undone!", "Delete", True).then(then_ok)
            on(".rd-del", on_fn_5)
            list.appendChild(row)
        ids.forEach(each_id_2)
        def on_click_2():
            newDocument(load())
        b.querySelector(".rd-new").addEventListener("click", on_click_2)
    # File > Tabs (Writeout) / File > Notes (Bitbook): change between the tabs of the open document, rename them, add and close them
    def tabsReady():
        try:
            return typeof(kdTabs) != "undefined" and Array.isArray(kdTabs) and typeof(kdActivateTab) == "function"
        except Exception as e:
            return False
    def renderTabs(b):
        word = "note" if cfgRef and cfgRef.key == "bitbook" else "tab"
        Word = word[0].toUpperCase() + word.slice(1)
        b.innerHTML = "<h1>" + Word + "s</h1><p class=\"rd-hint\">Change between the " + word + "s of this document: click one to open it. Double-click a name to rename it.</p>" + "<div class=\"rd-bar\"><button type=\"button\" class=\"rd-new\">" + OS.ico("newDoc") + "<span>New " + word + "</span></button></div><div class=\"rd-list\"></div>"
        list = b.querySelector(".rd-list")
        def words(t):
            return (String(t.html or "").replace(regex(r"<[^>]*>", "g"), " ").match(regex(r"\S+", "g")) or []).length
        def each_tab(tab):
            cur = tab.id == kdActiveTabId
            row = document.createElement("div")
            row.className = "rd-row" + (" rd-cur" if cur else "")
            row.innerHTML = "<span class=\"rd-ico\">" + OS.ico("file") + "</span><div class=\"rd-main\"><input class=\"rd-name\" readonly title=\"Double-click to rename\" spellcheck=\"false\" aria-label=\"" + Word + " name\" value=\"" + esc(tab.name) + "\"><span class=\"rd-meta\">" + ("<b class=\"rd-badge\">Open now</b> · " if cur else "") + words(tab).toLocaleString() + " word" + ("" if words(tab) == 1 else "s") + "</span></div>" + "<div class=\"rd-act\">" + ("" if cur else "<button type=\"button\" class=\"rd-open\">Open</button>") + ("<button type=\"button\" class=\"rd-del\" title=\"Close this " + word + "\">" + OS.ico("trash") + "</button>" if kdTabs.length > 1 else "") + "</div>"
            input = row.querySelector(".rd-name")
            def rename():
                v = input.value.trim().substring(0, 60)
                if v and v != tab.name:
                    tab.name = v
                    kdSaveTabs()
                    kdRenderTabs()
                else:
                    input.value = tab.name
            input.addEventListener("change", rename)
            renameOnDblClick(input)
            def on_keydown_2(e):
                if e.key == "Enter":
                    e.preventDefault()
                    input.blur()
            input.addEventListener("keydown", on_keydown_2)
            def open():
                if tab.id != kdActiveTabId:
                    kdActivateTab(tab.id)
                OS.closeBackstage()
                def later_4():
                    OS.sync()
                setTimeout(later_4, 30)
            ob = row.querySelector(".rd-open")
            if ob:
                ob.addEventListener("click", open)
            if not cur:
                def on_click_3(e):
                    if not e.target.closest("button, input:not([readonly])"):
                        open()
                row.addEventListener("click", on_click_3)
            del_ = row.querySelector(".rd-del")
            if del_:
                def on_click_4():
                    def then_ok_2(ok):
                        global kdTabs, kdActiveTabId
                        if not ok:
                            return
                        def keep_t(t):
                            return t.id != tab.id
                        kdTabs = kdTabs.filter(keep_t)
                        try:
                            del kdExpandedTabs[tab.id]
                        except Exception as e:
                            pass
                        if kdActiveTabId == tab.id:
                            kdActiveTabId = kdTabs[0].id
                            canvas.innerHTML = kdTabs[0].html or ""
                            try:
                                kdHydrateInteractions()
                                kdRenderOutline()
                            except Exception as e:
                                pass
                        kdSaveTabs()
                        kdRenderTabs()
                        renderTabs(b)
                    OS.confirm("Close " + word, "Delete " + word + " \"" + tab.name + "\" for good? This cannot be undone!", "Delete", True).then(then_ok_2)
                del_.addEventListener("click", on_click_4)
            list.appendChild(row)
        kdTabs.forEach(each_tab)
        def on_click_5():
            add = document.getElementById("tabs-add-btn")
            if add:
                add.click()
            def later_5():
                OS.closeBackstage()
                OS.sync()
            setTimeout(later_5, 60)
        b.querySelector(".rd-new").addEventListener("click", on_click_5)
    # File > Home shows ALL the documents (click one to switch to it), not just the open one
    def enhanceHome(b):
        card = b.querySelector(".bb-bs-doc")
        if not card:
            return
        h2 = card.previousElementSibling if card.previousElementSibling and regex(r"^H2$", "i").test(card.previousElementSibling.tagName) else None
        r = sync()
        img = card.querySelector("img")
        curMeta = card.querySelector("span").innerHTML if card.querySelector("span") else ""
        wrap = document.createElement("div")
        wrap.className = "rd-home"
        def keep_id_2(id):
            return id == RF.id or RF.size(id)
        ids = Object.keys(r.docs).filter(keep_id_2)
        def compare_a_2(a, c):
            return (-1 if a == RF.id else 0) - (-1 if c == RF.id else 0) or (r.docs[c].modified or 0) - (r.docs[a].modified or 0)
        ids.sort(compare_a_2)
        def each_id_3(id):
            cur = id == RF.id
            item = document.createElement("div" if cur else "button")
            if not cur:
                item.type = "button"
            item.className = "bb-bs-doc rd-home-doc" + (" rd-home-cur" if cur else "")
            item.innerHTML = ("<img src=\"" + esc(img.getAttribute("src")) + "\" alt=\"\">" if img else "") + "<div><b>" + esc(nameOf(r, id)) + "</b><span>" + ("<em class=\"rd-badge\">Open now</em> · " + curMeta if cur else "Edited " + esc(when(r.docs[id].modified)) + " · " + esc(kb(RF.size(id))) + " · click to switch") + "</span></div>"
            if not cur:
                def on_click_6():
                    go(id)
                item.addEventListener("click", on_click_6)
            wrap.appendChild(item)
        ids.slice(0, 8).forEach(each_id_3)
        bar = document.createElement("div")
        bar.className = "rd-home-bar"
        bar.innerHTML = "<button type=\"button\" class=\"rd-new\">" + OS.ico("newDoc") + "<span>New document</span></button>" + ("<span class=\"rd-hint\">…and " + (ids.length - 8) + " more in Documents</span>" if ids.length > 8 else "")
        def on_click_7():
            newDocument(load())
        bar.querySelector(".rd-new").addEventListener("click", on_click_7)
        if h2:
            h2.textContent = "Your documents" if ids.length > 1 else h2.textContent
        card.replaceWith(wrap)
        wrap.after(bar)
    # ---------- Version history! Snapshots of the open document are kept in this browser (IndexedDB), so any earlier version can be brought back ----------
    HDB = "radii_history"
    def histKey(id):
        return (cfgRef.key if cfgRef else "app") + "|" + ((RF.id if id == undefined else id) or "main")
    # Antimony is a chat client (its keys hold sign-in details), not a document app: no versions for it
    def histOff():
        return not window.indexedDB or (cfgRef.key if cfgRef else "") == "antimony"
    hdbP = None
    def hdb():
        if hdbP:
            return hdbP
        def fn_ok(ok, no):
            try:
                rq = indexedDB.open(HDB, 1)
                def onupgradeneeded_2():
                    s = rq.result.createObjectStore("v", {"keyPath": "id", "autoIncrement": True})
                    s.createIndex("doc", "doc")
                rq.onupgradeneeded = onupgradeneeded_2
                def onsuccess_2():
                    ok(rq.result)
                rq.onsuccess = onsuccess_2
                def onblocked_2():
                    no(rq.error or Error("blocked"))
                rq.onerror = rq.onblocked = onblocked_2
            except Exception as e:
                no(e)
        hdbP = Promise(fn_ok)
        def on_error():
            pass
        hdbP.catch(on_error)
        return hdbP
    def hreq(mode, fn):
        def then_db(db):
            def fn_ok_2(ok, no):
                tx = db.transaction("v", mode)
                st = tx.objectStore("v")
                let out
                r = fn(st)
                if r and "onsuccess" in r:
                    def onsuccess_3():
                        out = r.result
                    r.onsuccess = onsuccess_3
                def oncomplete_2():
                    ok(out)
                tx.oncomplete = oncomplete_2
                def onabort_2():
                    no(tx.error)
                tx.onerror = tx.onabort = onabort_2
            return Promise(fn_ok_2)
        return hdb().then(then_db)
    # newest first
    def hList(doc):
        def hreq_fn_st(st):
            return st.index("doc").getAll(doc)
        def then_a(a):
            def compare_x(x, y):
                return y.t - x.t
            return (a or []).sort(compare_x)
        return hreq("readonly", hreq_fn_st).then(then_a)
    def hSig(data):
        h = 2166136261 >>> 0
        n = 0
        def each_k(k):
            s = k + "\u0001" + data[k]
            n += s.length
            for i in range(s.length):
                h ^= s.charCodeAt(i)
                h = Math.imul(h, 16777619) >>> 0
        Object.keys(data).sort().forEach(each_k)
        return h.toString(36) + "." + n
    # a few readable words from the biggest piece of the document
    def hPreview(data):
        best = ""
        bk = ""
        def each_k_2(k):
            if String(data[k]).length > best.length:
                best = String(data[k])
                bk = k
        Object.keys(data).forEach(each_k_2)
        t = best
        try:
            j = JSON.parse(best)
            parts = []
            js(r"""(function walk(v, d) { if (parts.join(' ').length > 400 || d > 6) return; if (typeof v === 'string') { if (v.length > 1 && v.length < 4000 && (/\s/.test(v) || v.length > 30) && !/^(data:|#[0-9a-f]{3,8}$|https?:)/i.test(v)) parts.push(v); } else if (v && typeof v === 'object') Object.keys(v).slice(0, 40).forEach(function (x) { walk(v[x], d + 1); }); })(j, 0);""")
            t = parts.join(" ")
        except Exception as e:
            pass
        t = t.replace(regex(r"<(style|script)[\s\S]*?<\/\1>", "gi"), " ").replace(regex(r"<[^>]*>", "g"), " ").replace(regex(r"&nbsp;", "g"), " ").replace(regex(r"&amp;", "g"), "&").replace(regex(r"&lt;", "g"), "<").replace(regex(r"&gt;", "g"), ">").replace(regex(r"\s+", "g"), " ").trim()
        return t.slice(0, 150)
    def dayOf(t):
        d = Date(t)
        return d.getFullYear() * 400 + d.getMonth() * 32 + d.getDate()
    # keeps named versions forever; of the rest the newest 25, then one per day for two weeks, never more than 60 or 40 MB
    def hPrune(doc):
        def then_all(all):
            keep = {}
            days = {}
            n = 0
            bytes = 0
            def each_r(r):
                if r.pin:
                    keep[r.id] = 1
                    return
                n += 1
                d = dayOf(r.t)
                if n <= 25 or Date.now() - r.t < 14 * 86400000 and not days[d]:
                    keep[r.id] = 1
                    days[d] = 1
                    bytes += r.size or 0
            all.forEach(each_r)
            un = 0
            def keep_r(r):
                return not keep[r.id]
            drop = all.filter(keep_r)
            def keep_r_2(r):
                return keep[r.id] and not r.pin
            def each_r_2(r):
                un += 1
                if un > 60 or bytes > 40e6:
                    drop.push(r)
                    bytes -= r.size or 0
            all.filter(keep_r_2).forEach(each_r_2)
            if not drop.length:
                return
            def hreq_fn_st_2(st):
                def each_r_3(r):
                    st.delete(r.id)
                drop.forEach(each_r_3)
            return hreq("readwrite", hreq_fn_st_2)
        return hList(doc).then(then_all)
    lastSig = None
    lastSnapAt = 0
    dirtyAt = 0
    seenTouch = 0
    hBusy = False
    def snapNow(label, pin, id):
        f = RF.id if id == undefined else id
        data = RF.snapshot(f)
        if not Object.keys(data).length:
            return Promise.resolve(None)
        sig = hSig(data)
        doc = histKey(f)
        def then_all_2(all):
            top = all[0]
            if top and top.sig == sig:
                if pin and not top.pin:
                    top.pin = 1
                    top.label = label or top.label
                    def hreq_fn_st_3(st):
                        return st.put(top)
                    def then_2():
                        return top
                    return hreq("readwrite", hreq_fn_st_3).then(then_2)
                return top
            rec = {"doc": doc, "t": Date.now(), "label": label or "", "pin": 1 if pin else 0, "sig": sig, "size": sig.split(".")[1] * 1, "prev": hPreview(data), "data": data}
            def hreq_fn_st_4(st):
                return st.add(rec)
            def then_3():
                lastSig = sig
                lastSnapAt = rec.t
                return hPrune(doc)
            def then_4():
                return rec
            return hreq("readwrite", hreq_fn_st_4).then(then_3).then(then_4)
        return hList(doc).then(then_all_2)
    def autoSnap(why):
        if hBusy or not RF.size(RF.id):
            return
        hBusy = True
        def then_5():
            dirtyAt = 0
        def then_6():
            pass
        def then_7():
            hBusy = False
        snapNow(why or "").then(then_5, then_6).then(then_7)
    def startHistory():
        if histOff():
            return
        try:
            seenTouch = RF.touched()
        except Exception as e:
            pass
        # the document as it was when this session started
        def later_6():
            autoSnap("When opened")
        setTimeout(later_6, 5000)
        def every_2():
            t = RF.touched()
            if t > seenTouch:
                seenTouch = t
                if not dirtyAt:
                    dirtyAt = t
            if not dirtyAt:
                return
            now = Date.now()
            # after a pause in typing, or at least every 3 minutes of editing (never faster than every 45 seconds)
            if now - lastSnapAt >= 45000 and (now - t >= 20000 or now - lastSnapAt >= 180000):
                autoSnap("")
        setInterval(every_2, 10000)
        def on_visibilitychange():
            if document.visibilityState == "hidden" and dirtyAt:
                autoSnap("")
        document.addEventListener("visibilitychange", on_visibilitychange)
        def on_pagehide():
            if dirtyAt:
                autoSnap("")
        window.addEventListener("pagehide", on_pagehide)
    def purgeHistory(id):
        def then_a_2(a):
            def hreq_fn_st_5(st):
                def each_r_4(r):
                    st.delete(r.id)
                a.forEach(each_r_4)
            return hreq("readwrite", hreq_fn_st_5)
        def on_error_2():
            pass
        return hList(histKey(id)).then(then_a_2).catch(on_error_2)
    def restoreVersion(rec):
        def on_error_3():
            pass
        def then_8():
            RF.restore(rec.data)
            OS.toast("Restored! Reloading…")
            def later_7():
                location.reload()
            setTimeout(later_7, 350)
        return snapNow("Before restoring").catch(on_error_3).then(then_8)
    def copyVersion(rec):
        r = load()
        nid = RF.newId()
        RF.restore(rec.data, nid)
        r.docs[nid] = {"name": nameOf(sync(), RF.id) + " (from " + Date(rec.t).toLocaleDateString(undefined, {"month": "short", "day": "numeric"}) + ")", "auto": False, "created": Date.now(), "modified": Date.now()}
        save(r)
        OS.toast("A copy of that version is in Documents!")
        go(nid)
    def renderHistory(b):
        b.innerHTML = "<h1>Version history</h1><p class=\"rd-hint\">Radii saves a version of your document in this browser as you work. Restore any earlier one (your current work is kept as a version first, so you can come back!), or open one as a separate copy. Name a version to keep it for good!</p>" + "<div class=\"rd-bar rd-hbar\"><input class=\"rd-hname\" maxlength=\"60\" placeholder=\"Name this version (optional)\" aria-label=\"Version name\"><button type=\"button\" class=\"rd-new rd-hsave\">" + OS.ico("clock") + "<span>Save a version now</span></button></div><div class=\"rd-list rd-hlist\"><p class=\"rd-hint\">Loading…</p></div>"
        list = b.querySelector(".rd-hlist")
        def fill():
            def then_all_3(all):
                list.innerHTML = ""
                if not all.length:
                    list.innerHTML = "<p class=\"rd-hint\">No versions yet! They appear a little after you start editing, or press Save a version now.</p>"
                    return
                lastDay = -1
                def each_rec(rec, i):
                    d = dayOf(rec.t)
                    if d != lastDay:
                        lastDay = d
                        h = document.createElement("h3")
                        h.className = "rd-hday"
                        h.textContent = Date(rec.t).toLocaleDateString(undefined, {"weekday": "long", "month": "short", "day": "numeric"})
                        list.appendChild(h)
                    row = document.createElement("div")
                    row.className = "rd-row rd-vrow"
                    nxt = all[i + 1]
                    delta = rec.size - nxt.size if nxt else 0
                    row.innerHTML = "<span class=\"rd-ico\">" + OS.ico("clock") + "</span><div class=\"rd-main\"><b class=\"rd-vt\">" + esc(Date(rec.t).toLocaleTimeString(undefined, {"hour": "numeric", "minute": "2-digit"})) + (" · " + esc(rec.label) if rec.label else "") + (" <em class=\"rd-badge\">kept</em>" if rec.pin else "") + (" <em class=\"rd-badge\">latest</em>" if i == 0 else "") + "</b>" + "<span class=\"rd-meta\">" + esc(kb(rec.size)) + (" · " + ("+" if delta > 0 else "−") + esc(kb(Math.abs(delta))) if nxt and delta else "") + (" · " + esc(rec.prev) if rec.prev else "") + "</span></div>" + "<div class=\"rd-act\"><button type=\"button\" class=\"rd-vrest\">Restore</button><button type=\"button\" class=\"rd-vcopy\" title=\"Open this version as a separate document\">" + OS.ico("copy") + "</button>" + "<button type=\"button\" class=\"rd-vpin\" title=\"" + ("Let this version be cleaned up later" if rec.pin else "Keep this version for good") + "\">" + OS.ico("star" if rec.pin else "check") + "</button><button type=\"button\" class=\"rd-del\" title=\"Delete this version\">" + OS.ico("trash") + "</button></div>"
                    def on(sel, fn):
                        row.querySelector(sel).addEventListener("click", fn)
                    def on_fn_6():
                        def then_ok_3(ok):
                            if ok:
                                restoreVersion(rec)
                        OS.confirm("Restore this version", "Go back to the version from " + Date(rec.t).toLocaleString() + "? Your current work is saved as a version first!", "Restore", False).then(then_ok_3)
                    on(".rd-vrest", on_fn_6)
                    def on_fn_7():
                        copyVersion(rec)
                    on(".rd-vcopy", on_fn_7)
                    def on_fn_8():
                        rec.pin = 0 if rec.pin else 1
                        def hreq_fn_st_6(st):
                            return st.put(rec)
                        hreq("readwrite", hreq_fn_st_6).then(fill)
                    on(".rd-vpin", on_fn_8)
                    def on_fn_9():
                        def hreq_fn_st_7(st):
                            return st.delete(rec.id)
                        hreq("readwrite", hreq_fn_st_7).then(fill)
                    on(".rd-del", on_fn_9)
                    list.appendChild(row)
                all.forEach(each_rec)
            def then_9():
                list.innerHTML = "<p class=\"rd-hint\">Version history needs browser storage (IndexedDB), which is turned off here, like in a private window.</p>"
            hList(histKey()).then(then_all_3, then_9)
        def on_click_8():
            nm = b.querySelector(".rd-hname")
            def then_10():
                nm.value = ""
                OS.toast("Version saved!")
                fill()
            snapNow(nm.value.trim().slice(0, 60) or "Saved by you", True).then(then_10)
        b.querySelector(".rd-hsave").addEventListener("click", on_click_8)
        fill()
    def openHistory():
        css()
        back = document.createElement("div")
        back.style.cssText = "position:fixed;inset:0;z-index:" + (3400 if shell else 2147483150) + ";display:grid;place-items:center;padding:16px;background:rgba(10,20,40,.45);backdrop-filter:blur(4px)"
        card = document.createElement("div")
        card.style.cssText = "width:min(760px,100%);max-height:90vh;overflow:auto;background:#fff;color:#1f2937;border-radius:16px;padding:20px 24px;box-shadow:0 20px 60px rgba(0,0,0,.35);font-family:system-ui,sans-serif"
        x = document.createElement("button")
        x.textContent = "×"
        x.setAttribute("aria-label", "Close")
        x.style.cssText = "float:right;border:0;background:none;font-size:26px;line-height:1;cursor:pointer;color:#64748b"
        body = document.createElement("div")
        card.appendChild(x)
        card.appendChild(body)
        back.appendChild(card)
        document.body.appendChild(back)
        def close():
            back.remove()
            document.removeEventListener("keydown", onKey, True)
        def onKey(e):
            if e.key == "Escape":
                close()
        x.addEventListener("click", close)
        def on_mousedown(e):
            if e.target == back:
                close()
        back.addEventListener("mousedown", on_mousedown)
        document.addEventListener("keydown", onKey, True)
        renderHistory(body)
    def css():
        if document.getElementById("radii-docs-css"):
            return
        s = document.createElement("style")
        s.id = "radii-docs-css"
        s.textContent = ".rd-hint{margin:-8px 0 16px;color:var(--os-dim);font-size:13px;line-height:1.5;max-width:640px}" + ".rd-bar{margin-bottom:14px}.rd-new{display:inline-flex;align-items:center;gap:8px;font:700 13px var(--os-font,system-ui);padding:9px 16px;border-radius:10px;border:1px solid var(--os-accent-d,#555);color:#fff !important;cursor:pointer;background:linear-gradient(180deg,var(--os-gel1,#6aa5ff),var(--os-gel2,var(--os-accent,#2563eb)));box-shadow:0 2px 8px var(--os-gel-glow,rgba(0,0,0,.2))}" + ".rd-new .os-ico{width:18px;height:18px}.rd-list{display:flex;flex-direction:column;gap:8px;max-width:720px}" + ".rd-row{display:flex;align-items:center;gap:12px;padding:10px 12px;border-radius:12px;border:1px solid var(--os-menu-line,#ddd);background:var(--os-menu,#fff);transition:box-shadow .15s,border-color .15s}" + ".rd-row:hover{border-color:var(--os-accent,#2563eb);box-shadow:0 2px 10px rgba(0,0,0,.08)}.rd-cur{border-color:var(--os-accent,#2563eb);background:var(--os-accent-l,var(--os-hover,#eef))}" + ".rd-ico{display:grid;place-items:center;width:36px;height:36px;border-radius:9px;color:var(--os-accent,#2563eb);background:var(--os-hover,#eef);flex:none}.rd-ico .os-ico{width:20px;height:20px}" + ".rd-main{flex:1;min-width:0;display:flex;flex-direction:column;gap:2px}.rd-name{border:0;background:transparent;font:700 15px var(--os-font,system-ui);color:var(--os-text,#222);padding:2px 4px;margin:0 -4px;border-radius:6px;outline:none;width:100%}" + ".rd-name[readonly]{cursor:pointer}.rd-name:not([readonly]):hover{background:var(--os-hover,#eee)}.rd-name:focus{background:var(--os-field,#fff);box-shadow:0 0 0 2px var(--os-accent,#2563eb)}" + ".rd-meta{font-size:12px;color:var(--os-dim,#666)}.rd-badge{color:var(--os-accent,#2563eb)}" + ".rd-act{display:flex;gap:6px;flex:none}.rd-act button{display:inline-flex;align-items:center;justify-content:center;min-width:32px;height:32px;padding:0 10px;border-radius:8px;border:1px solid var(--os-menu-line,#ddd);background:var(--os-field,#fff);color:var(--os-text,#222);font:600 12.5px var(--os-font,system-ui);cursor:pointer}" + ".rd-act button:hover{border-color:var(--os-accent,#2563eb);color:var(--os-accent,#2563eb)}.rd-act .os-ico{width:16px;height:16px}.rd-del:hover{border-color:#dc2626!important;color:#dc2626!important}" + ".rd-embed>h1,.rd-embed>.rd-hint{display:none}.rd-embed .rd-fav{width:36px;height:36px;flex:none}" + ".rd-home{display:flex;flex-direction:column;gap:8px;max-width:720px}.rd-home-doc{width:100%;text-align:left;font:inherit;color:inherit;cursor:default;margin:0;background:var(--os-menu,#fff)}button.rd-home-doc{cursor:pointer;transition:border-color .15s,box-shadow .15s,transform .15s}" + "button.rd-home-doc:hover{border-color:var(--os-accent,#2563eb);box-shadow:0 2px 10px rgba(0,0,0,.1);transform:translateY(-1px)}.rd-home-cur{border-color:var(--os-accent,#2563eb)!important;background:var(--os-accent-l,var(--os-hover,#eef))}" + ".rd-home-bar{margin-top:12px;display:flex;align-items:center;gap:12px}.rd-badge{font-style:normal;font-weight:700}" + ".rd-hbar{display:flex;gap:10px;flex-wrap:wrap;align-items:center}.rd-hname{flex:1;min-width:180px;max-width:320px;font:500 13px var(--os-font,system-ui);padding:9px 12px;border-radius:10px;border:1px solid var(--os-menu-line,#ddd);background:var(--os-field,#fff);color:var(--os-text,#222)}" + ".rd-hday{margin:14px 0 2px;font:700 12px var(--os-font,system-ui);text-transform:uppercase;letter-spacing:.06em;color:var(--os-dim,#666)}.rd-vt{font:700 14px var(--os-font,system-ui)}.rd-vrow .rd-meta{white-space:nowrap;overflow:hidden;text-overflow:ellipsis;display:block;max-width:100%}" + "@media (max-width:600px){.rd-row{flex-wrap:wrap}.rd-act{width:100%;justify-content:flex-end}}"
        document.head.appendChild(s)
    # for apps without the shell: put the Documents list into any element, or in its own window
    def openDialog():
        css()
        back = document.createElement("div")
        back.style.cssText = "position:fixed;inset:0;z-index:2147483100;display:grid;place-items:center;padding:16px;background:rgba(10,20,40,.45);backdrop-filter:blur(4px)"
        card = document.createElement("div")
        card.style.cssText = "width:min(760px,100%);max-height:90vh;overflow:auto;background:#fff;color:#1f2937;border-radius:16px;padding:20px 24px;box-shadow:0 20px 60px rgba(0,0,0,.35);font-family:system-ui,sans-serif"
        x = document.createElement("button")
        x.textContent = "×"
        x.setAttribute("aria-label", "Close")
        x.style.cssText = "float:right;border:0;background:none;font-size:26px;line-height:1;cursor:pointer;color:#64748b"
        body = document.createElement("div")
        card.appendChild(x)
        card.appendChild(body)
        back.appendChild(card)
        document.body.appendChild(back)
        def close():
            back.remove()
            document.removeEventListener("keydown", onKey, True)
        def onKey(e):
            if e.key == "Escape":
                close()
        x.addEventListener("click", close)
        def on_mousedown_2(e):
            if e.target == back:
                close()
        back.addEventListener("mousedown", on_mousedown_2)
        document.addEventListener("keydown", onKey, True)
        render(body)
    def standalone():
        css()
        sync()
        setInterval(sync, 10000)
        window.addEventListener("pagehide", sync)
        startHistory()
    if not shell:
        def on_rename(fn):
            renameHook = fn
        def custom_name():
            d = load().docs[RF.id]
            return d.name if d and not d.auto and d.name else ""
        def set_name(v):
            r = sync()
            d = r.docs[RF.id]
            d.name = String(v or "").trim().slice(0, 60) or d.name
            d.auto = False
            save(r)
        def mount_2(el):
            css()
            render(el)
        def create_2():
            newDocument(load())
        def set_title(fn):
            cfgRef.title = fn
            sync()
        window.RadiiDocs = {"onRename": on_rename, "customName": custom_name, "setName": set_name, "sync": sync, "render": render, "mount": mount_2, "openDialog": openDialog, "openHistory": openHistory, "archive": archive, "create": create_2, "setTitle": set_title}
        if document.readyState != "loading":
            standalone()
        else:
            document.addEventListener("DOMContentLoaded", standalone)
        return
    @function
    def init_2(cfg):
        cfgRef = cfg
        try:
            css()
            def find_p(p):
                return p.id == "home" and typeof(p.render) == "function"
            home = Array.isArray(cfg.backstage) and cfg.backstage.find(find_p)
            if home and not home._rd:
                hr = home.render
                home._rd = True
                @function
                def render_2(b):
                    out = hr.apply(this, arguments)
                    try:
                        enhanceHome(b)
                    except Exception as e:
                        pass
                    return out
                home.render = render_2
            def find_p_2(p):
                return p.id == "new" and typeof(p.render) == "function"
            newPg = Array.isArray(cfg.backstage) and cfg.backstage.find(find_p_2)
            if newPg and not newPg._rd:
                nr = newPg.render
                newPg._rd = True
                @function
                def render_3(b):
                    out = nr.apply(this, arguments)
                    try:
                        def run_2():
                            newDocument(load())
                        cards = OS.bsCards([{"label": "New document", "hint": "Keeps this one in File > Documents, where you can rename or delete any of them!", "icon": "newDoc", "run": run_2}])
                        h1 = b.querySelector("h1")
                        if h1 and h1.nextSibling:
                            b.insertBefore(cards, h1.nextSibling)
                        else:
                            b.insertBefore(cards, b.firstChild)
                    except Exception as e:
                        pass
                    return out
                newPg.render = render_3
            def any_p(p):
                return p.id == "docs"
            if cfg.key != "writeout" and Array.isArray(cfg.backstage) and not cfg.backstage.some(any_p):
                def find_index_p(p):
                    return p.id == "new"
                const at = cfg.backstage.findIndex(find_index_p)
                cfg.backstage.splice(Math.min(1, cfg.backstage.length) if at < 0 else at + 1, 0, {"id": "docs", "label": "Documents", "icon": "folder", "render": render})
            # Writeout and Bitbook: changing between tabs lives in the File menu (the side pane's Tabs list steps aside)
            def any_p_2(p):
                return p.id == "tabs"
            if cfg.key != "writeout" and Array.isArray(cfg.backstage) and tabsReady() and not cfg.backstage.some(any_p_2):
                def find_index_p_2(p):
                    return p.id == "docs"
                const at = cfg.backstage.findIndex(find_index_p_2)
                cfg.backstage.splice(1 if at < 0 else at + 1, 0, {"id": "tabs", "label": "Notes" if cfg.key == "bitbook" else "Tabs", "icon": "folder", "render": renderTabs})
            # File > Version history, right after Documents (or Open)
            def any_p_3(p):
                return p.id == "history"
            if Array.isArray(cfg.backstage) and not histOff() and not cfg.backstage.some(any_p_3):
                def find_index_p_3(p):
                    return p.id == "docs"
                let at = cfg.backstage.findIndex(find_index_p_3)
                if at < 0:
                    def find_index_p_4(p):
                        return p.id == "open"
                    at = cfg.backstage.findIndex(find_index_p_4)
                if at < 0:
                    def find_index_p_5(p):
                        return p.id == "new"
                    at = cfg.backstage.findIndex(find_index_p_5)
                cfg.backstage.splice(1 if at < 0 else at + 1, 0, {"id": "history", "label": "Version history", "icon": "clock", "render": renderHistory})
            sync()
            setInterval(sync, 10000)
            window.addEventListener("pagehide", sync)
            startHistory()
        except Exception as e:
            pass
        return orig.apply(this, arguments)
    OS.init = init_2
    def on_rename_2(fn):
        renameHook = fn
    def custom_name_2():
        d = load().docs[RF.id]
        return d.name if d and not d.auto and d.name else ""
    def set_name_2(v):
        r = sync()
        d = r.docs[RF.id]
        d.name = String(v or "").trim().slice(0, 60) or d.name
        d.auto = False
        save(r)
    def mount_3(el):
        css()
        render(el)
    def create_3():
        newDocument(load())
    window.RadiiDocs = {"onRename": on_rename_2, "customName": custom_name_2, "setName": set_name_2, "sync": sync, "render": render, "mount": mount_3, "openDialog": openDialog, "openHistory": openHistory, "archive": archive, "create": create_3}
fn_khix()
