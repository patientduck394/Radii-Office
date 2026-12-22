# radix: js
# Doxy site view (Unlicense / CC0): the document is the site preview.
# The page you are editing sits inside the real site layout (header with search, sidebar of pages, on-page table of contents).
# One page is shown at a time (a ::pagebreak ends a page) and Page Source shows the Keydown text of just that page.
def _cbey90_1(root):
    js("'use strict'")
    D = root.DoxySite
    ed = document.getElementById("wysiwyg-canvas")
    if (not D) or (not ed):
        return
    LS = "doxy_site_view"
    body = document.body
    slugify = lambda s: String(s or "").toLowerCase().normalize("NFKD").replace(regex("[^a-z0-9]+", "g"), "-").replace(regex("^-+|-+$", "g"), "").slice(0, 60) or "page"
    esc = lambda s: String("" if (s == None) else s).replace(regex("[&<>\"]", "g"), lambda c: {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c])
    @arrow
    def _cbey90_2(t):
        try:
            root.OfficeShell.toast(t)
        except Exception as e:
            # no shell
            pass
    toast = _cbey90_2
    HEAD = "h1,h2,h3,.header-1,.header-2,.header-3"
    on = False
    cur = 0
    groups = []
    srcOn = False
    oldPages = None
    dark = None
    ui = None
    timer = 0
    srcTimer = 0
    building = False
    # ---------- pages, found in the document ----------
    def scan():
        gs = [{"els": [], "brk": None}]
        @arrow
        def _cbey90_3(k):
            if k.classList and k.classList.contains("kd-pagebreak"):
                gs[gs.length - 1].brk = k
                gs.push({"els": [], "brk": None})
            else:
                gs[gs.length - 1].els.push(k)
        Array.from(ed.children).forEach(_cbey90_3)
        used = new Set()
        cfg = D.config()
        @arrow
        def _cbey90_4(g, i):
            h = g.els.find(lambda e: e.matches and e.matches(HEAD)) or None
            g.head = h
            t = h.textContent.replace(regex("\\s+", "g"), " ").trim() if h else ""
            g.title = t or ("Page " + (i + 1))
            slug = "index" if (i == 0) else slugify(g.title)
            while used.has(slug):
                slug += "-" + (i + 1)
            used.add(slug)
            g.slug = slug
            g.section = cfg.nav[slug] or ""
            g.hidden = not (not cfg.hidden[slug])
            g.empty = not g.els.some(lambda e: (e.textContent or "").trim() or (e.querySelector and e.querySelector("img,svg,canvas,table")))
        gs.forEach(_cbey90_4)
        return gs
    def mark():
        @arrow
        def _cbey90_5(g, i):
            g.els.forEach(lambda e: e.classList.toggle("dx-hide", i != cur))
            if g.brk:
                g.brk.classList.add("dx-hide")
        groups.forEach(_cbey90_5)
    def unmark():
        ed.querySelectorAll(".dx-hide").forEach(lambda e: e.classList.remove("dx-hide"))
    # ---------- the chrome around the page ----------
    def build():
        if ui:
            return ui
        @arrow
        def _cbey90_6(tag, id, cls, html):
            e = document.createElement(tag)
            if id:
                e.id = id
            if cls:
                e.className = cls
            if html != None:
                e.innerHTML = html
            return e
        mk = _cbey90_6
        ui = {"top": mk("header", "dx-top", "", "<a class=\"dx-brand\" id=\"dx-brand\" href=\"#\"></a><div class=\"dx-grow\"></div><div class=\"dx-search\"><input id=\"dx-q\" type=\"search\" placeholder=\"Search the site\" aria-label=\"Search the site\" autocomplete=\"off\"><div id=\"dx-res\" class=\"dx-res\"></div></div><button class=\"dx-btn\" id=\"dx-srcbtn\" type=\"button\" title=\"The Keydown text of just this page\">Page source</button><button class=\"dx-btn\" id=\"dx-theme\" type=\"button\" title=\"Preview the dark theme\">Dark</button><button class=\"dx-btn\" id=\"dx-set\" type=\"button\" title=\"Name, logo and colors\">Settings</button>"), "nav": mk("nav", "dx-nav", "", ""), "toc": mk("aside", "dx-toc", "", ""), "src": mk("section", "dx-src", "", "<div class=\"dx-srchead\"><b id=\"dx-srct\"></b><small>Keydown text of this page only</small></div><textarea id=\"dx-srcta\" spellcheck=\"false\" aria-label=\"Page source\"></textarea>")}
        [ui.top, ui.nav, ui.toc, ui.src].forEach(lambda e: body.appendChild(e))
        ui.top.querySelector("#dx-srcbtn").addEventListener("click", lambda: toggleSource())
        @arrow
        def _cbey90_7():
            dark = not isDark()
            paint()
        ui.top.querySelector("#dx-theme").addEventListener("click", _cbey90_7)
        ui.top.querySelector("#dx-set").addEventListener("click", lambda: D.openSettings())
        @arrow
        def _cbey90_8(e):
            e.preventDefault()
            go(0)
        ui.top.querySelector("#dx-brand").addEventListener("click", _cbey90_8)
        q = ui.top.querySelector("#dx-q")
        res = ui.top.querySelector("#dx-res")
        @arrow
        def _cbey90_9():
            words = q.value.trim().toLowerCase().split(regex("\\s+", "")).filter(Boolean)
            if not words.length:
                res.classList.remove("on")
                return
            hits = []
            @arrow
            def _cbey90_10(g, i):
                text = g.els.map(lambda e: e.textContent).join(" ").replace(regex("\\s+", "g"), " ")
                low = ((g.title + " ") + text).toLowerCase()
                if words.every(lambda w: low.includes(w)):
                    const at = Math.max(0, (low.indexOf(words[0]) - g.title.length) - 1)
                    hits.push([i, text.slice(at, at + 90)])
            groups.forEach(_cbey90_10)
            res.innerHTML = hits.slice(0, 8).map(lambda h: ((((("<a href=\"#\" data-i=\"" + h[0]) + "\"><b>") + esc(groups[h[0]].title)) + "</b><small>") + esc(h[1])) + "</small></a>").join("") if hits.length else "<p>Nothing found</p>"
            res.classList.add("on")
        q.addEventListener("input", _cbey90_9)
        @arrow
        def _cbey90_11(e):
            a = e.target.closest("a[data-i]")
            if not a:
                return
            e.preventDefault()
            res.classList.remove("on")
            q.value = ""
            go(+a.dataset.i)
        res.addEventListener("click", _cbey90_11)
        @arrow
        def _cbey90_12(e):
            if not e.target.closest(".dx-search"):
                res.classList.remove("on")
        document.addEventListener("pointerdown", _cbey90_12)
        @arrow
        def _cbey90_13(e):
            a = e.target.closest("[data-i]")
            del_ = e.target.closest("[data-del]")
            add = e.target.closest("[data-add]")
            mv = e.target.closest("[data-mv]")
            if add:
                newPage()
                return
            if del_:
                e.preventDefault()
                e.stopPropagation()
                removePage(+del_.dataset.del)
                return
            if mv:
                e.preventDefault()
                e.stopPropagation()
                movePage(+mv.dataset.i, +mv.dataset.mv)
                return
            if a:
                e.preventDefault()
                go(+a.dataset.i)
        ui.nav.addEventListener("click", _cbey90_13)
        @arrow
        def _cbey90_14(e):
            a = e.target.closest("a[data-k]")
            if not a:
                return
            e.preventDefault()
            g = groups[cur]
            h = (g and g.tocs) and g.tocs[+a.dataset.k]
            if h:
                h.scrollIntoView({"block": "start", "behavior": "smooth"})
        ui.toc.addEventListener("click", _cbey90_14)
        ta = ui.src.querySelector("#dx-srcta")
        @arrow
        def _cbey90_15():
            clearTimeout(srcTimer)
            srcTimer = setTimeout(applySource, 550)
        ta.addEventListener("input", _cbey90_15)
        @arrow
        def _cbey90_16():
            clearTimeout(srcTimer)
            applySource()
        ta.addEventListener("blur", _cbey90_16)
        @arrow
        def _cbey90_17(e):
            if (e.key == "Tab") and (not e.shiftKey):
                e.preventDefault()
                const s = ta.selectionStart
                ta.setRangeText("    ", s, ta.selectionEnd, "end")
                ta.dispatchEvent(new Event("input"))
        ta.addEventListener("keydown", _cbey90_17)
        return ui
    isDark = lambda: ((D.config().theme == "dark") or ((D.config().theme == "auto") and matchMedia("(prefers-color-scheme: dark)").matches)) if (dark == None) else dark
    darkCss = None
    async def loadDark():
        if darkCss is not null:
            return
        darkCss = ""
        try:
            const t = await (await fetch("doxy-dark.css")).text()
            const css = t.replace(regex("\\/\\*[\\s\\S]*?\\*\\/", "g"), "").replace(regex("([^{}]+)\\{", "g"), lambda all, sel: sel.split(",").map(lambda s: "body.dx-dark " + s.trim()).join(", ") + "{")
            const st = document.createElement("style")
            st.id = "dx-darkcss"
            st.textContent = css
            document.head.appendChild(st)
        except Exception as e:
            # the page just stays light
            pass
    def paint():
        if not on:
            return
        c = D.config()
        d = isDark()
        loadDark()
        body.classList.toggle("dx-dark", d)
        body.style.setProperty("--dx-ac", c.accent or "#0f766e")
        ui.top.querySelector("#dx-theme").textContent = "Light" if d else "Dark"
        ui.top.querySelector("#dx-brand").innerHTML = ((((((("<img src=\"" + esc(c.logo)) + "\" alt=\"\">") if c.logo else "") + "<span>") + esc(c.name)) + "</span><small>") + esc(c.tagline or "")) + "</small>"
        ui.top.querySelector("#dx-srcbtn").classList.toggle("on", srcOn)
    def drawNav():
        secs = new Map()
        @arrow
        def _cbey90_18(g, i):
            k = g.section or ""
            if not secs.has(k):
                secs.set(k, [])
            secs.get(k).push(i)
        groups.forEach(_cbey90_18)
        h = ""
        @arrow
        def _cbey90_19(list, k):
            @arrow
            def _cbey90_20(i):
                g = groups[i]
                return ((((((((((((("<div class=\"dx-it" + (" on" if (i == cur) else "")) + (" dim" if g.hidden else "")) + "\"><a href=\"#\" data-i=\"") + i) + "\">") + esc(g.title)) + ("<em>hidden</em>" if g.hidden else "")) + "</a><span class=\"dx-acts\"><button type=\"button\" data-i=\"") + i) + "\" data-mv=\"-1\" title=\"Move up\" aria-label=\"Move up\">&uarr;</button><button type=\"button\" data-i=\"") + i) + "\" data-mv=\"1\" title=\"Move down\" aria-label=\"Move down\">&darr;</button><button type=\"button\" data-del=\"") + i) + "\" title=\"Delete this page\" aria-label=\"Delete this page\">&times;</button></span></div>"
            h += ((("<h4>" + esc(k)) + "</h4>") if k else "") + list.map(_cbey90_20).join("")
        secs.forEach(_cbey90_19)
        ui.nav.innerHTML = ("<div class=\"dx-navlist\">" + h) + "</div><button type=\"button\" class=\"dx-add\" data-add=\"1\">+ New page</button>"
    def drawToc():
        g = groups[cur]
        if not g:
            ui.toc.innerHTML = ""
            return
        g.tocs = g.els.filter(lambda e: (e.matches and e.matches("h2,h3,.header-2,.header-3")) and (e != g.head))
        ui.toc.innerHTML = ("<h4>On this page</h4>" + g.tocs.map(lambda h, k: ((((("<a href=\"#\" data-k=\"" + k) + "\" class=\"l") + (3 if regex("3", "").test(h.tagName + h.className) else 2)) + "\">") + esc(h.textContent.trim())) + "</a>").join("")) if g.tocs.length else ""
    def refresh():
        if (not on) or building:
            return
        groups = scan()
        if cur >= groups.length:
            cur = groups.length - 1
        if cur < 0:
            cur = 0
        mark()
        drawNav()
        drawToc()
        paint()
        if srcOn:
            ui.src.querySelector("#dx-srct").textContent = groups[cur].title if groups[cur] else ""
    @arrow
    def _cbey90_21():
        clearTimeout(timer)
        timer = setTimeout(refresh, 250)
    later = _cbey90_21
    def go(i, keepSrc):
        if (i < 0) or (i >= groups.length):
            return
        if srcOn:
            applySourceNow()
        cur = i
        mark()
        drawNav()
        drawToc()
        if srcOn:
            fillSource()
        sb = ed.closest(".canvas-scrollbox")
        if sb:
            sb.scrollTop = 0
        if not srcOn:
            const g = groups[cur]
            const t = g.els[g.els.length - 1] or g.els[0]
            if t and g.empty:
                try:
                    const r = document.createRange()
                    r.selectNodeContents(t)
                    r.collapse(True)
                    const s = getSelection()
                    s.removeAllRanges()
                    s.addRange(r)
                    ed.focus({"preventScroll": True})
                except Exception as e:
                    # focus is optional
                    pass
    # ---------- adding, deleting and moving pages ----------
    @arrow
    def _cbey90_22():
        ed.dispatchEvent(new Event("input", {"bubbles": True}))
        try:
            if root.DoxyView:
                DoxyView.paginate()
        except Exception as e:
            # none
            pass
    touch = _cbey90_22
    async def htmlNodes(text):
        html = await kdDoc.toEditorHtml(text)
        d = document.createElement("div")
        d.innerHTML = html if (html and html.trim()) else "<div><br></div>"
        out = Array.from(d.children)
        if ed.getAttribute("contenteditable") == "false":
            @arrow
            def _cbey90_23(c):
                if not c.hasAttribute("contenteditable"):
                    c.setAttribute("contenteditable", "true")
            out.forEach(_cbey90_23)
        return out
    async def newPage():
        if srcOn:
            applySourceNow()
        nodes = await htmlNodes("::pagebreak\n# New page\n\nWrite this page here!")
        building = True
        nodes.forEach(lambda n: ed.appendChild(n))
        building = False
        touch()
        groups = scan()
        cur = groups.length - 1
        mark()
        drawNav()
        drawToc()
        if srcOn:
            fillSource()
        h = groups[cur].head
        if h:
            try:
                const r = document.createRange()
                r.selectNodeContents(h)
                const s = getSelection()
                s.removeAllRanges()
                s.addRange(r)
                ed.focus({"preventScroll": True})
            except Exception as e:
                # ok
                pass
        toast("New page added!")
    def removePage(i):
        g = groups[i]
        if not g:
            return
        @arrow
        def _cbey90_24():
            building = True
            g.els.forEach(lambda e: e.remove())
            if g.brk:
                g.brk.remove()
            elif groups[i - 1] and groups[i - 1].brk:
                groups[i - 1].brk.remove()
            building = False
            if not ed.children.length:
                ed.innerHTML = "<div><br></div>"
            touch()
            cur = Math.max(0, Math.min((cur - 1) if (cur >= i) else cur, groups.length - 2))
            refresh()
            if srcOn:
                fillSource()
            toast("Page deleted!")
        doIt = _cbey90_24
        if (groups.length == 1) and g.empty:
            return
        try:
            @arrow
            def _cbey90_25():
                p = document.createElement("p")
                p.textContent = ("\"" + g.title) + "\" and everything on it will be removed from the site."
                return p
            @arrow
            def _cbey90_26():
                doIt()
                return True
            OfficeShell.dialog("Delete this page?", _cbey90_25(), [{"label": "Cancel", "value": False}, {"label": "Delete page", "primary": True, "value": _cbey90_26}])
        except Exception as e:
            if confirm(("Delete \"" + g.title) + "\"?"):
                doIt()
    def movePage(i, d):
        j = i + d
        if (j < 0) or (j >= groups.length):
            return
        if srcOn:
            applySourceNow()
        a = Math.min(i, j)
        b = Math.max(i, j)
        A = groups[a]
        B = groups[b]
        building = True
        # rebuild the order: everything of B, a break, everything of A (the break after the last page does not exist)
        frag = []
        lastIsB = b == (groups.length - 1)
        @arrow
        def _cbey90_27():
            n = (A.brk or B.brk) or groups.map(lambda g: g.brk).find(Boolean)
            return n.cloneNode(True) if n else None
        mkBrk = _cbey90_27
        first = A.els[0] or A.brk
        anchor = first.previousSibling if first else None
        parent = ed
        [*A.els, *([A.brk] if A.brk else []), *B.els, *([B.brk] if B.brk else [])].forEach(lambda n: n.remove())
        brkAB = A.brk or mkBrk()
        brkBA = B.brk or (None if lastIsB else mkBrk())
        seq = [*B.els, *([brkAB] if brkAB else []), *A.els, *([brkBA] if brkBA else [])]
        ref = anchor.nextSibling if anchor else parent.firstChild
        seq.forEach(lambda n: parent.insertBefore(n, ref))
        building = False
        touch()
        cur = j
        refresh()
    # ---------- the source of one page ----------
    BRK = regex("\\n?^[ \\t]*::pagebreak[ \\t]*$\\n?", "m")
    def sourceParts():
        text = String(KdModes.sourceText() if KdModes.sourceText else (kdDoc.sourceOf(ed) or ""))
        hm = regex("^(?:\\{\\{[^}\\n]*\\}\\}[ \\t]*\\n)+", "").exec(text)
        header = hm[0] if hm else ""
        rest = text.slice(header.length)
        return {"header": header, "segs": rest.split(BRK)}
    def fillSource():
        p = sourceParts()
        ta = ui.src.querySelector("#dx-srcta")
        ta.value = (p.segs[cur] if (p.segs.length == groups.length) else "") or ""
        ta.dataset.base = ta.value
        ui.src.querySelector("#dx-srct").textContent = groups[cur].title if groups[cur] else ""
    def applySourceNow():
        clearTimeout(srcTimer)
        applySource()
    async def applySource():
        if not srcOn:
            return
        ta = ui.src.querySelector("#dx-srcta")
        if ta.value == ta.dataset.base:
            return
        p = sourceParts()
        if p.segs.length != groups.length:
            toast("The pages changed, close and open Page Source again!")
            return
        p.segs[cur] = ta.value.replace(regex("^\\s*::pagebreak\\s*$", "gm"), "")
        ta.dataset.base = ta.value
        html = await kdDoc.toEditorHtml(p.header + p.segs.join("\n::pagebreak\n"))
        building = True
        ed.innerHTML = html if (html and html.trim()) else "<div><br></div>"
        if ed.getAttribute("contenteditable") == "false":
            @arrow
            def _cbey90_28(c):
                if (not c.hasAttribute("contenteditable")) and (not c.hidden):
                    c.setAttribute("contenteditable", "true")
            Array.from(ed.children).forEach(_cbey90_28)
        try:
            if (typeof(kdHydrateInteractions)) == "function":
                kdHydrateInteractions()
        except Exception as e:
            # ok
            pass
        try:
            if root.BitLang and BitLang.hydrate:
                BitLang.hydrate(ed)
        except Exception as e:
            # ok
            pass
        building = False
        touch()
        groups = scan()
        mark()
        drawNav()
        drawToc()
        ui.src.querySelector("#dx-srct").textContent = groups[cur].title if groups[cur] else ""
    def toggleSource(force):
        if not on:
            D.toggleView(True)
        want = (not srcOn) if (force == None) else (not (not force))
        if want == srcOn:
            return
        if want:
            srcOn = True
            fillSource()
            body.classList.add("dx-src-on")
            setTimeout(lambda: ui.src.querySelector("#dx-srcta").focus(), 30)
        else:
            applySourceNow()
            srcOn = False
            body.classList.remove("dx-src-on")
            refresh()
        paint()
    # ---------- turning it on and off ----------
    def enable():
        if on:
            return
        if body.classList.contains("os-phone") or (innerWidth < 900):
            toast("The site view needs a wider window!")
            return
        build()
        on = True
        body.classList.add("dx-live")
        if root.DoxyView and DoxyView.isPages():
            oldPages = True
            DoxyView.setPages(False)
        else:
            oldPages = False
        refresh()
        try:
            localStorage.setItem(LS, "1")
        except Exception as e:
            # ok
            pass
    def disable():
        if not on:
            return
        if srcOn:
            toggleSource(False)
        on = False
        body.classList.remove("dx-live", "dx-dark", "dx-src-on")
        unmark()
        if oldPages and root.DoxyView:
            DoxyView.setPages(True)
        try:
            localStorage.setItem(LS, "0")
        except Exception as e:
            # ok
            pass
    D.viewOn = lambda: on
    @arrow
    def _cbey90_29(force):
        want = (not on) if (force == None) else (not (not force))
        enable() if want else disable()
    D.toggleView = _cbey90_29
    D.togglePageSource = lambda: toggleSource()
    @arrow
    def _cbey90_30():
        paint()
        refresh()
    D.refreshView = _cbey90_30
    save0 = D.saveConfig
    @arrow
    def _cbey90_31(c):
        save0(c)
        setTimeout(lambda: D.refreshView(), 0)
    D.saveConfig = _cbey90_31
    # keep it in step with the document
    @arrow
    def _cbey90_32():
        if on and (not building):
            later()
    new MutationObserver(_cbey90_32).observe(ed, {"childList": True})
    @arrow
    def _cbey90_33():
        if on and (not building):
            later()
    ed.addEventListener("input", _cbey90_33)
    @arrow
    def _cbey90_34():
        if ((not on) or srcOn) or building:
            return
        s = getSelection()
        if ((not s) or (not s.anchorNode)) or (not ed.contains(s.anchorNode)):
            return
        n = s.anchorNode
        while n and (n.parentNode != ed):
            n = n.parentNode
        if not n:
            return
        i = groups.findIndex(lambda g: g.els.includes(n))
        if (i >= 0) and (i != cur):
            cur = i
            mark()
            drawNav()
            drawToc()
    document.addEventListener("selectionchange", _cbey90_34)
    # Select All only takes the page you see, so a delete can not wipe the pages that are out of sight
    @arrow
    def _cbey90_35(e):
        if ((not on) or (not (e.ctrlKey or e.metaKey))) or (e.key.toLowerCase() != "a"):
            return
        g = groups[cur]
        if (not g) or (not g.els.length):
            return
        e.preventDefault()
        r = document.createRange()
        r.setStartBefore(g.els[0])
        r.setEndAfter(g.els[g.els.length - 1])
        s = getSelection()
        s.removeAllRanges()
        s.addRange(r)
    ed.addEventListener("keydown", _cbey90_35, True)
    # a brand new Doxy document starts as a small, real documentation site (like docs.radii-office.com): home, getting started, guides, reference, FAQ
    STARTER = ["# Welcome", "", "This is your documentation site. Every **page** of this document is a page of the site: a page break starts the next page. The sidebar, search, dark mode and the table of contents are made for you!", "", "::tip New here?", "Click any page in the sidebar to edit it. Use **Page source** to see the Keydown text of just that page, and **Export Site** in the Site tab to get a ZIP you can host anywhere.", "::end", "", "## What you get", "", "- A sidebar that groups your pages into sections", "- Search that finds words on every page", "- Light and dark themes (dark is the default)", "- Keydown styles: chips, callouts, tables, code and more", "", "::pagebreak", "", "# Getting started", "", "Follow these steps to publish your first documentation site.", "", "## Write your pages", "", "1. Add a page with **+ New page** in the sidebar", "2. Start it with a heading, that heading becomes the page title", "3. Write in Keydown, try a table or a callout", "", "## Publish it", "", "1. Open the **Site** tab and choose **Export Site (ZIP)**", "2. Unzip the file and upload the folder to GitHub Pages, Netlify or Cloudflare Pages", "3. Share the link", "", "::pagebreak", "", "# Guides", "", "Short guides for common tasks.", "", "## Group pages into sections", "", "Open **Navigation** in the Site tab and give pages the same section name to group them in the sidebar.", "", "## Style your site", "", "Use **Site Settings** to set the name, tagline, logo and accent color.", "", "| Setting | What it does |", "| --- | --- |{flat}", "| Site name | Shown in the top bar |", "| Accent color | Links, the active page and highlights |", "| Theme | Dark, light or follow the visitor |", "", "::pagebreak", "", "# Reference", "", "Look-up information goes here: options, commands, keyboard shortcuts.", "", "## Keyboard shortcuts", "", "| Shortcut | Action |", "| --- | --- |{flat}", "| `/` | Focus the search box |", "| `Ctrl K` | Focus the search box |", "", "```", "npm install my-project", "```", "", "::pagebreak", "", "# FAQ", "", "## Can I host the site anywhere?", "", "Yes. The export is plain HTML, CSS and JavaScript, so any static host works.", "", "## Does it work offline?", "", "Open the exported index.html, the whole site works from the files.", ""].join("\n")
    async def maybeStarter():
        try:
            if localStorage.getItem("doxy_starter_done"):
                return
        except Exception as e:
            return
        t = (ed.textContent or "").trim()
        if (t.length > 0) or ed.querySelector("img,table,.kd-pagebreak"):
            try:
                localStorage.setItem("doxy_starter_done", "1")
            except Exception as e:
                # ok
                pass
            return
        nodes = await htmlNodes(STARTER)
        building = True
        ed.innerHTML = ""
        nodes.forEach(lambda n: ed.appendChild(n))
        building = False
        touch()
        try:
            localStorage.setItem("doxy_starter_done", "1")
        except Exception as e:
            # ok
            pass
    # after opening a document that has no page break the whole text is one page
    @arrow
    async def _cbey90_36():
        await maybeStarter()
        want = True
        try:
            want = localStorage.getItem(LS) != "0"
        except Exception as e:
            # on
            pass
        if want:
            enable()
    setTimeout(_cbey90_36, 900)
    @arrow
    def _cbey90_37():
        if on and (innerWidth < 900):
            disable()
    addEventListener("resize", _cbey90_37)
_cbey90_1(window if ((typeof(window)) != "undefined") else globalThis)
