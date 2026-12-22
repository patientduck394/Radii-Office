# radix: js
# =====================================================================
# Radii Collab adapter for the Keydown editors (Writeout + Bitbook)!
# Every page is a list of paragraph "blocks" tagged with a tiny
# data-rb id, and each block syncs on its own, so two people typing in
# different paragraphs never collide! Carets survive remote updates,
# remote cursors show with name flags, and comments wrap the text they
# talk about (so they travel inside the document itself)!
# Identical copy in Writeout + Bitbook; set window.RADII_COLLAB_APP first!
# =====================================================================
def fn_w61f():
    use strict
    if not window.RadiiCollab or typeof(canvas) == "undefined" or not canvas:
        return
    RC = window.RadiiCollab
    APP = window.RADII_COLLAB_APP or {"key": "writeout", "name": "Writeout", "doc": "document", "a": "#38bdf8", "b": "#0284c7", "rim": "#7dd3fc", "glow": "rgba(2, 132, 199, 0.35)"}
    ed = canvas
    root = document.documentElement.style
    root.setProperty("--rc-a", APP.a)
    root.setProperty("--rc-b", APP.b)
    root.setProperty("--rc-rim", APP.rim)
    root.setProperty("--rc-glow", APP.glow)
    def save():
        try:
            if typeof(autoSaveCanvasContent) == "function":
                autoSaveCanvasContent()
        except Exception as e:
            pass
    def activeId():
        try:
            return kdActiveTab().id
        except Exception as e:
            return None
    def tabById(id):
        def find_t(t):
            return t.id == id
        return kdTabs.find(find_t)
    def bid():
        return RC.uid(8)
    # ---------- Blocks: every top-level node becomes a tagged element ----------
    # (an Annotate drawing, <svg class="an-ink-layer">, is a block of its own too: SVG tag names are lowercase)
    BLOCKY = regex(r"^(DIV|P|H[1-6]|UL|OL|BLOCKQUOTE|PRE|TABLE|HR|FIGURE|SECTION|DETAILS|IMG|SVG)$", "i")
    # Wraps loose text/inline runs in <div>s and gives every block a unique id!
    # (Text never changes, so whole-page character offsets keep the caret put!)
    def normalize(container):
        run = None
        def each_n(n):
            if n.nodeType == 8:
                n.remove()
                return
            if n.nodeType == 1 and BLOCKY.test(n.tagName):
                run = None
                return
            if not run:
                run = document.createElement("div")
                container.insertBefore(run, n)
            run.appendChild(n)
            if n.nodeType == 1 and n.tagName == "BR":
                run = None
        [].slice.call(container.childNodes).forEach(each_n)
        seen = {}
        def each_n_2(n):
            id = n.getAttribute("data-rb")
            if not id or seen[id]:
                id = bid()
                n.setAttribute("data-rb", id)
            seen[id] = True
        [].slice.call(container.children).forEach(each_n_2)
    def needsNormalize(container):
        seen = {}
        cfor let n = container.firstChild; n; n = n.nextSibling:
            if n.nodeType != 1 or not BLOCKY.test(n.tagName):
                return True
            const id = n.getAttribute("data-rb")
            if not id or seen[id]:
                return True
            seen[id] = True
        return False
    def normalizeLive():
        if not needsNormalize(ed):
            return
        s = window.getSelection()
        # Keep the caret by NODE (not by character offset: an empty new line has the
        # same offset as the end of the line above, which threw the caret back after Enter)!
        keep = None
        if s and s.rangeCount and ed.contains(s.anchorNode):
            keep = {"an": s.anchorNode, "ao": s.anchorOffset, "fn": s.focusNode, "fo": s.focusOffset}
        normalize(ed)
        if keep and ed.contains(keep.an) and ed.contains(keep.fn):
            try:
                s.setBaseAndExtent(keep.an, keep.ao, keep.fn, keep.fo)
            except Exception as e:
                pass
    def parse(html):
        t = document.createElement("template")
        t.innerHTML = html or ""
        return t.content
    def blocksOf(container):
        def map_n(n):
            return [n.getAttribute("data-rb"), n.outerHTML]
        return [].slice.call(container.children).map(map_n)
    # ---------- Caret save/restore (by block id + character offset) ----------
    def blockOf(node):
        while node and node.parentNode != ed:
            node = node.parentNode
        return node if node and node.nodeType == 1 else None
    def offsetIn(block, node, off):
        try:
            const r = document.createRange()
            r.setStart(block, 0)
            r.setEnd(node, off)
            return r.toString().length
        except Exception as e:
            return 0
    def pointAt(block, n):
        w = document.createTreeWalker(block, NodeFilter.SHOW_TEXT)
        let t
        left = n
        while (t := w.nextNode()):
            if left <= t.nodeValue.length:
                return [t, left]
            left -= t.nodeValue.length
        return [block, block.childNodes.length]
    def getCaret():
        s = window.getSelection()
        if not s or not s.rangeCount or not ed.contains(s.anchorNode):
            return None
        a = blockOf(s.anchorNode)
        f = blockOf(s.focusNode)
        if not a or not f:
            return None
        return {"a": a.getAttribute("data-rb"), "ao": offsetIn(a, s.anchorNode, s.anchorOffset), "f": f.getAttribute("data-rb"), "fo": offsetIn(f, s.focusNode, s.focusOffset), "ai": [].indexOf.call(ed.children, a)}
    def findBlock(id, idx):
        return id and ed.querySelector(":scope > [data-rb=\"" + id + "\"]") or (ed.children[Math.min(idx, ed.children.length - 1)] if idx != None else None)
    def setCaret(c):
        if not c:
            return
        a = findBlock(c.a, c.ai)
        f = findBlock(c.f, c.ai)
        if not a or not f:
            return
        try:
            const pa = pointAt(a, c.ao)
            const pf = pointAt(f, c.fo)
            const s = window.getSelection()
            s.setBaseAndExtent(pa[0], pa[1], pf[0], pf[1])
        except Exception as e:
            pass
    # ---------- Snapshot: pages + block order + blocks ----------
    def snapshot():
        def map_t(t):
            return {"id": t.id, "name": t.name}
        out = {"pages": kdTabs.map(map_t)}
        act = activeId()
        def each_t(t):
            let frag
            if t.id == act:
                normalizeLive()
                frag = ed
            else:
                frag = parse(t.html)
                normalize(frag)
                const div = document.createElement("div")
                div.appendChild(frag)
                t.html = div.innerHTML
                frag = div
            bl = blocksOf(frag)
            def map_b(b):
                return b[0]
            out["o:" + t.id] = bl.map(map_b)
            def each_b(b):
                out["b:" + t.id + ":" + b[0]] = b[1]
            bl.forEach(each_b)
        kdTabs.forEach(each_t)
        return out
    # ---------- Apply remote changes ----------
    # Paragraph order MERGES: the room's order, plus paragraphs that only we
    # (or a list that lost the race) have, slotted in after the paragraph they
    # followed there! Nobody's lines vanish!
    def insertMissing(out, list, exists):
        added = False
        def each_id(id, i):
            if out.indexOf(id) != -1 or not exists(id):
                return
            at = 0
            cfor let k = i - 1; k >= 0; k -= 1:
                const p = out.indexOf(list[k])
                if p != -1:
                    at = p + 1
                    break
            out.splice(at, 0, id)
            added = True
        (list or []).forEach(each_id)
        return added
    lostNow = {}
    def mergedOrder(pid, localOrder):
        def exists(id):
            return RC.unit("b:" + pid + ":" + id) != None
        remote = (RC.unit("o:" + pid) or []).filter(exists)
        out = remote.slice()
        a = insertMissing(out, lostNow["o:" + pid], exists)
        b = insertMissing(out, localOrder, exists)
        return {"order": out, "merged": a or b or out.length != (RC.unit("o:" + pid) or []).length}
    def patchActive(pid, full):
        normalizeLive()
        def call_fn_n(n):
            return n.getAttribute("data-rb")
        local_ = [] if full else [].map.call(ed.children, call_fn_n)
        mo = mergedOrder(pid, local_)
        caret = getCaret()
        keep = {}
        prev = None
        def each_id_2(id):
            html = RC.unit("b:" + pid + ":" + id)
            if html == None:
                return
            keep[id] = True
            el = ed.querySelector(":scope > [data-rb=\"" + id + "\"]")
            if not el or el.outerHTML != html:
                const fresh = parse(html).firstElementChild
                if not fresh:
                    return
                fresh.setAttribute("data-rb", id)
                if el:
                    el.replaceWith(fresh)
                else:
                    ed.insertBefore(fresh, prev.nextSibling if prev else ed.firstChild)
                el = fresh
            elif (prev.nextSibling if prev else ed.firstChild) != el:
                ed.insertBefore(el, prev.nextSibling if prev else ed.firstChild)
            prev = el
        mo.order.forEach(each_id_2)
        def each_n_3(n):
            if n.nodeType != 1 or not keep[n.getAttribute("data-rb")]:
                n.remove()
        [].slice.call(ed.childNodes).forEach(each_n_3)
        if caret:
            setCaret(caret)
        try:
            if typeof(kdHydrateInteractions) == "function":
                kdHydrateInteractions(ed)
        except Exception as e:
            pass
        return mo.merged
    def apply(changed, full, lost):
        global kdActiveTabId
        touched = {}
        again = []
        lostNow = lost or {}
        pagesChanged = full or "pages" in changed or "pages" in lostNow
        def each_k(k):
            m = k.match(regex(r"^[ob]:([^:]+)", ""))
            if m:
                touched[m[1]] = True
        Object.keys(changed).concat(Object.keys(lostNow)).forEach(each_k)
        act0 = activeId()
        if pagesChanged:
            const list = RC.unit("pages") or []
            if list.length:
                def map_p(p):
                    return p.id
                const ids = list.map(map_p)
                # Pages only we have (just added, not sent yet) stay too!
                def keep_t(t):
                    return ids.indexOf(t.id) == -1 and t.id != "rc-loading" and RC.unit("o:" + t.id) == None
                const mine = [] if full else kdTabs.filter(keep_t)
                # Pages someone added at the same instant (a list that lost the race) stay too!
                def keep_p(p):
                    return ids.indexOf(p.id) == -1
                const lostPages = (lostNow.pages or []).filter(keep_p)
                def map_p_2(p):
                    t = tabById(p.id) or {"id": p.id, "name": p.name, "html": ""}
                    if ids.indexOf(p.id) != -1:
                        t.name = p.name
                    if full or lostPages.indexOf(p) != -1:
                        touched[p.id] = True
                    return t
                const next = list.concat(lostPages).map(map_p_2).concat(mine)
                if mine.length or lostPages.length:
                    again.push("pages")
                kdTabs.length = 0
                def each_t_2(t):
                    kdTabs.push(t)
                next.forEach(each_t_2)
                if not tabById(kdActiveTabId):
                    kdActiveTabId = kdTabs[0].id
                    ed.innerHTML = ""
                    touched[kdActiveTabId] = True
        act = activeId()
        def each_pid(pid):
            t = tabById(pid)
            if not t:
                return
            if pid == act:
                const fresh = act != act0 or full
                if fresh:
                    ed.innerHTML = ""
                if patchActive(pid, fresh):
                    again.push("o:" + pid)
                t.html = ed.innerHTML
            else:
                const d = document.createElement("div")
                d.innerHTML = t.html or ""
                normalize(d)
                def call_fn_n_2(n):
                    return n.getAttribute("data-rb")
                const mo = mergedOrder(pid, [] if full else [].map.call(d.children, call_fn_n_2))
                def map_id(id):
                    return RC.unit("b:" + pid + ":" + id) or ""
                t.html = mo.order.map(map_id).join("")
                if mo.merged:
                    again.push("o:" + pid)
        Object.keys(touched).forEach(each_pid)
        try:
            kdSaveTabs()
            kdRenderTabs()
            kdRenderOutline()
        except Exception as e:
            pass
        drawSoon()
        return again
    # ---------- Session lifecycle + backups ----------
    BACKUP = APP.key + "_collab_backup"
    def currentTabs():
        act = activeId()
        def map_t_2(t):
            return {"id": t.id, "name": t.name, "html": ed.innerHTML if t.id == act else t.html}
        return kdTabs.map(map_t_2)
    def backup():
        try:
            localStorage.setItem(BACKUP, JSON.stringify({"tabs": currentTabs(), "active": activeId(), "at": Date.now()}))
            return True
        except Exception as e:
            return window.confirm("Your " + APP.doc + " is too big to back up here! Download a copy first? (Cancel to stop joining)") and False if window.confirm else False
    def hasBackup():
        try:
            return not not localStorage.getItem(BACKUP)
        except Exception as e:
            return False
    def restore():
        global kdActiveTabId
        b = JSON.parse(localStorage.getItem(BACKUP) or "null")
        if not b or not Array.isArray(b.tabs) or not b.tabs.length:
            return
        kdTabs.length = 0
        def each_t_3(t):
            kdTabs.push({"id": t.id, "name": t.name, "html": t.html or ""})
        b.tabs.forEach(each_t_3)
        kdActiveTabId = b.active if tabById(b.active) else kdTabs[0].id
        ed.innerHTML = tabById(kdActiveTabId).html or ""
        try:
            kdHydrateInteractions(ed)
        except Exception as e:
            pass
        kdSaveTabs()
        kdRenderTabs()
        kdRenderOutline()
        save()
        try:
            localStorage.removeItem(BACKUP)
        except Exception as e:
            pass
    def begin(mode):
        global kdActiveTabId
        if mode == "guest":
            # A blank slate until the room's pages arrive (yours are backed up!)
            kdTabs.length = 0
            kdTabs.push({"id": "rc-loading", "name": "Joining…", "html": ""})
            kdActiveTabId = "rc-loading"
            ed.innerHTML = ""
            kdSaveTabs()
            kdRenderTabs()
            kdRenderOutline()
        else:
            normalize(ed)
        drawSoon()
    def strip(html):
        return String(html or "").replace(regex(r'\sdata-rb="[^"]*"', "g"), "")
    def end():
        c = getCaret()
        def each_n_4(n):
            n.removeAttribute("data-rb")
        ed.querySelectorAll("[data-rb]").forEach(each_n_4)
        def each_t_4(t):
            if t.id != activeId():
                t.html = strip(t.html)
        kdTabs.forEach(each_t_4)
        if c:
            setCaret(c)
        save()
        kdSaveTabs()
        drawSoon()
    # ---------- Presence: where am I, remote carets ----------
    def cursor():
        c = getCaret()
        return {"p": activeId(), "b": c.f if c else None, "o": c.fo if c else 0, "i": c.ai if c else None}
    def where(cur):
        if not cur:
            return ""
        t = tabById(cur.p)
        return "On \"" + t.name + "\"" if t else ""
    layer = None
    peersNow = []
    drawQ = False
    def drawSoon():
        if drawQ:
            return
        drawQ = True
        def frame():
            drawQ = False
            drawCursors(peersNow)
        requestAnimationFrame(frame)
    def drawCursors(peers):
        peersNow = peers
        if not layer:
            layer = document.createElement("div")
            layer.className = "rc-cursors"
            layer.style.position = "fixed"
            document.body.appendChild(layer)
        act = activeId()
        box = ed.getBoundingClientRect()
        items = []
        def each_p(p):
            c = p.cur
            if not c or c.p != act:
                return
            block = findBlock(c.b, c.i)
            if not block:
                return
            r = None
            try:
                const pt = pointAt(block, c.o or 0)
                const rg = document.createRange()
                rg.setStart(pt[0], pt[1])
                rg.collapse(True)
                r = rg.getClientRects()[0] or None
            except Exception as e:
                pass
            if not r or not r.height:
                const br = block.getBoundingClientRect()
                r = {"left": br.left, "top": br.top, "height": Math.min(22, br.height or 20)}
            if r.top < box.top - 4 or r.top > box.bottom:
                return
            items.push({"key": p.id, "cls": "rc-caret", "style": "left:" + r.left + "px;top:" + r.top + "px;height:" + r.height + "px;background:" + p.color, "html": "<span class=\"rc-flag\" style=\"background:" + p.color + "\">" + RC.esc(p.name) + "</span>"})
        peers.forEach(each_p)
        # Keyed: a name tag pops in once when that person arrives, never on redraws!
        RC.keyed(layer, items)
    def follow(cur):
        if not cur:
            return
        if cur.p and cur.p != activeId() and tabById(cur.p):
            kdActivateTab(cur.p)
        b = findBlock(cur.b, cur.i)
        if b:
            b.scrollIntoView({"block": "center", "behavior": "smooth"})
        drawSoon()
    # ---------- Comments: wrapped text + a thread riding in data-thread ----------
    lastSel = None
    def on_selectionchange():
        s = window.getSelection()
        if s and s.rangeCount and not s.isCollapsed and ed.contains(s.anchorNode):
            lastSel = s.getRangeAt(0).cloneRange()
    document.addEventListener("selectionchange", on_selectionchange)
    def threadOf(el):
        try:
            return JSON.parse(el.getAttribute("data-thread") or "[]")
        except Exception as e:
            return []
    def allAnchors():
        out = []
        act = activeId()
        def each_t_5(t):
            def fn_2():
                d = document.createElement("div")
                d.innerHTML = t.html or ""
                return d
            const root = ed if t.id == act else fn_2()
            def each_a(a):
                out.push({"tab": t, "el": a, "live": t.id == act})
            root.querySelectorAll(".rc-anchor[data-cid]").forEach(each_a)
        kdTabs.forEach(each_t_5)
        return out
    def editThread(id, fn):
        act = activeId()
        def each_t_6(t):
            if t.id == act:
                const a = ed.querySelector(".rc-anchor[data-cid=\"" + id + "\"]")
                if a:
                    fn(a)
            elif (t.html or "").indexOf(id) != -1:
                const d = document.createElement("div")
                d.innerHTML = t.html
                const a = d.querySelector(".rc-anchor[data-cid=\"" + id + "\"]")
                if a:
                    fn(a)
                    t.html = d.innerHTML
        kdTabs.forEach(each_t_6)
        save()
        kdSaveTabs()
    def fn_3():
        def map_x(x):
            txt = (x.el.textContent or "").trim()
            return {"id": x.el.getAttribute("data-cid"), "where": "“" + (txt.slice(0, 40) + "…" if txt.length > 40 else txt) + "” · " + x.tab.name, "items": threadOf(x.el)}
        return allAnchors().map(map_x)
    def fn_text(text, me):
        r = lastSel
        if not r or r.collapsed or not ed.contains(r.startContainer):
            RC.toast("Select some text in the " + APP.doc + " first, then write your comment!")
            return False
        if blockOf(r.startContainer) != blockOf(r.endContainer):
            RC.toast("Select text inside one paragraph to comment on it!")
            return False
        span = document.createElement("span")
        span.className = "rc-anchor"
        span.setAttribute("data-cid", "c" + RC.uid(8))
        span.setAttribute("data-thread", JSON.stringify([{"by": me.id, "name": me.name, "text": text, "at": Date.now()}]))
        try:
            span.appendChild(r.extractContents())
            r.insertNode(span)
        except Exception as e:
            RC.toast("Could not comment on that selection!")
            return False
        lastSel = None
        save()
        RC.changed()
        return True
    def fn_id(id, text, me):
        def edit_thread_fn_a(a):
            th = threadOf(a)
            th.push({"by": me.id, "name": me.name, "text": text, "at": Date.now()})
            a.setAttribute("data-thread", JSON.stringify(th))
        editThread(id, edit_thread_fn_a)
    def fn_id_2(id):
        def edit_thread_fn_a_2(a):
            while a.firstChild:
                a.parentNode.insertBefore(a.firstChild, a)
            a.remove()
        editThread(id, edit_thread_fn_a_2)
    def fn_id_3(id):
        def find_x(x):
            return x.el.getAttribute("data-cid") == id
        hit = allAnchors().find(find_x)
        if not hit:
            return
        if not hit.live:
            kdActivateTab(hit.tab.id)
        a = ed.querySelector(".rc-anchor[data-cid=\"" + id + "\"]")
        if a:
            a.scrollIntoView({"block": "center", "behavior": "smooth"})
            a.classList.add("rc-flash")
            def later():
                a.classList.remove("rc-flash")
            setTimeout(later, 1300)
    comments = {"hint": "Select text, then comment on it", "list": fn_3, "add": fn_text, "reply": fn_id, "resolve": fn_id_2, "jump": fn_id_3}
    # ---------- Wire it up ----------
    def fn_k(k):
        return k == "pages" or k.indexOf("o:") == 0
    RC.init({"app": APP.key, "appName": APP.name, "docName": APP.doc, "adapter": {"snapshot": snapshot, "apply": apply, "mergeable": fn_k, "begin": begin, "end": end, "backup": backup, "hasBackup": hasBackup, "restore": restore, "cursor": cursor, "where": where, "drawCursors": drawCursors, "follow": follow, "comments": comments}})
    def on_input():
        RC.changed()
        RC.cursorMoved()
    ed.addEventListener("input", on_input)
    # Page adds, renames, deletes and switches all pass through kdSaveTabs!
    origSave = window.kdSaveTabs
    def fn_4():
        origSave.apply(this, arguments)
        RC.changed()
    window.kdSaveTabs = fn_4
    def fn_5():
        if RC.isLive() and not RC.isApplying():
            RC.changed()
    new MutationObserver(fn_5).observe(ed, {"childList": True, "subtree": True, "characterData": True})
    def on_click(e):
        if e.target.closest and e.target.closest(".rc-anchor"):
            RC.open("comments")
    ed.addEventListener("click", on_click)
    document.addEventListener("scroll", drawSoon, True)
    window.addEventListener("resize", drawSoon)
    # Share buttons: in the Office title bar and in the Classic sidebar!
    tr = document.querySelector("#os-title .os-tr")
    if tr:
        tr.insertBefore(RC.shareButton(), tr.firstChild)
    pads = document.querySelector("#sidebar .pad-selection-stack")
    if pads:
        pads.appendChild(RC.shareButton({"cls": "rc-pad pad-toggle-btn", "label": "Share & Chat"}))
fn_w61f()
