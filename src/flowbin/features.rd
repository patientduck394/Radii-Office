# Flowbin extras (Unlicense / CC0): page history, tags, outline, link graph, template gallery, import and export (ZIP),
# task reminders, a focus timer, keyboard help and sharing a page to the web.
def fn_root_rpud(root):
    use strict
    FB = root.Flowbin
    UI = FB.ui
    h = UI.h
    ico = UI.ico
    E = FB.entities
    def C():
        return FB.cloud
    # ============ page history (kept on this device) ============
    def fn():
        def key():
            return "flowbin_hist_" + (FB.cloud.wid if FB.cloud and FB.cloud.wid else "local")
        timers = {}
        def load():
            try:
                return JSON.parse(localStorage.getItem(key()) or "{}")
            except Exception as e:
                return {}
        def save(m):
            s = JSON.stringify(m)
            while s.length > 1500000:
                ids = Object.keys(m).sort(lambda a, b: (m[a][m[a].length - 1] or {"at": 0}).at - (m[b][m[b].length - 1] or {"at": 0}).at)
                if not ids.length:
                    break
                del m[ids[0]]
                s = JSON.stringify(m)
            try:
                localStorage.setItem(key(), s)
            except Exception as e:
                # full
                pass
        def snap(id, force):
            p = FB.get(id)
            if not p or p.type != "page":
                return
            m = load()
            arr = m[id] or []
            last = arr[arr.length - 1]
            if last and last.body == p.body and last.title == p.title:
                return
            if not force and not p.body and not last:
                return
            arr.push({"at": Date.now(), "title": p.title, "body": p.body or "", "by": FB.actor.name if FB.actor else (C().user.display if C().user else "You")})
            while arr.length > 30:
                i = arr.findIndex(lambda v, k: k > 0 and k < arr.length - 8)
                arr.splice(1 if i < 0 else i, 1)
            # keep the first, the recent ones, and thin out the middle
            m[id] = arr
            save(m)
        def touch(id):
            clearTimeout(timers[id])
            timers[id] = setTimeout(lambda: snap(id), 20000)
        return {"snap": snap, "touch": touch, "list": lambda id: (load()[id] or []).slice().reverse()}
    H = (FB.hist := fn())
    def subscribe_fn_k(k, id):
        if k == "page-edit" and id:
            H.touch(id)
    FB.subscribe(subscribe_fn_k)
    def on_pagehide():
        try:
            r = FB.pageRoute and FB.pageRoute()
            if r:
                H.snap(r)
        except Exception as e:
            # fine
            pass
    root.addEventListener("pagehide", on_pagehide)
    def lineDiff(a, b):
        A = a.split("\n")
        B = b.split("\n")
        pairs = E.lcs(A, B)
        if not pairs:
            return [{"t": "-", "x": "(too large to compare)"}]
        out = []
        i = 0
        j = 0
        for pi, pj in pairs:
            while i < pi:
                out.push({"t": "-", "x": A[(i++)]})
            while j < pj:
                out.push({"t": "+", "x": B[(j++)]})
            out.push({"t": " ", "x": A[i]})
            i += 1
            j += 1
        while i < A.length:
            out.push({"t": "-", "x": A[(i++)]})
        while j < B.length:
            out.push({"t": "+", "x": B[(j++)]})
        return out
    def history_dialog(pageId, onRestore):
        p = FB.get(pageId)
        H.snap(pageId, True)
        versions = H.list(pageId)
        view = h("div", {"class": "diffbox"})
        cur = None
        list = h("div", {"class": "vlist"})
        def show(v):
            cur = v
            list.querySelectorAll(".vitem").forEach(lambda x: x.classList.toggle("on", x._v == v))
            view.textContent = ""
            d = lineDiff(v.body, FB.get(pageId).body or "")
            changes = d.filter(lambda x: x.t != " ").length
            view.append(h("p", {"class": "muted sm", "text": "Compared with now: red lines were in this version, green lines are in the page today." if changes else "This version is the same as the page today."}), h("pre", {"class": "diff"}, d.slice(0, 400).map(lambda x: h("div", {"class": "dl " + ("add" if x.t == "+" else ("del" if x.t == "-" else "")), "text": ("  " if x.t == " " else x.t + " ") + x.x}))))
        if not versions.length:
            list.append(h("p", {"class": "muted sm pad", "text": "No saved versions yet. Versions are saved a little after you stop typing."}))
        for v in versions:
            it = h("button", {"class": "vitem", "onclick": lambda: show(v)}, h("b", {"text": Date(v.at).toLocaleString(undefined, {"month": "short", "day": "numeric", "hour": "2-digit", "minute": "2-digit"})}), h("small", {"text": (v.by or "") + " · " + v.body.split(regex(r"\s+", "")).filter(Boolean).length + " words"}))
            it._v = v
            list.append(it)
        def footer_2(close):
            def onclick_3():
                if not cur:
                    return UI.toast("Pick a version first.", {"bad": True})
                H.snap(pageId, True)
                FB.updatePage(pageId, {"body": cur.body, "title": cur.title})
                UI.toast("Restored.")
                close()
                onRestore and onRestore()
            return [h("span", {"class": "muted sm grow", "text": "Versions are stored on this device only."}), h("button", {"class": "btn", "text": "Close", "onclick": close}), h("button", {"class": "btn pri", "text": "Restore this version", "onclick": onclick_3})]
        UI.modal("Version history of \"" + p.title + "\"", h("div", {"class": "histwrap"}, list, view), {"wide": True, "footer": footer_2})
        if versions[0]:
            show(versions[0])
    UI.historyDialog = history_dialog
    # ============ tags and the outline ============
    def tag_bar(p):
        box = h("div", {"class": "tagbar"})
        ro = C().readOnly()
        def draw():
            box.textContent = ""
            cur = FB.get(p.id)
            tags = cur and cur.tags or []
            for t in tags:
                def onclick_4(e):
                    e.preventDefault()
                    e.stopPropagation()
                    FB.updatePage(p.id, {"tags": tags.filter(lambda x: x != t)})
                    draw()
                box.append(h("a", {"class": "tagpill", "href": "#/tag/" + encodeURIComponent(t)}, "#" + t, None if ro else h("button", {"class": "tx", "title": "Remove tag", "aria-label": "Remove tag " + t, "onclick": onclick_4}, "×")))
            if not ro:
                async def onclick_5():
                    all = FB.allTags()
                    const t = await UI.ask("Add a tag", "Tag (existing: " + all.slice(0, 6).map(lambda x: x[0]).join(", ") + ")" if all.length else "Tag name", "", "Add")
                    name = (t or "").trim().replace(regex(r"^#", ""), "").toLowerCase().replace(regex(r"[^a-z0-9_-]+", "g"), "-")
                    if not name:
                        return
                    if not tags.includes(name):
                        FB.updatePage(p.id, {"tags": tags.concat(name)})
                    draw()
                box.append(h("button", {"class": "tagadd", "onclick": onclick_5}, ico("plus"), "" if tags.length else "Add tag"))
        draw()
        return box
    UI.tagBar = tag_bar
    def all_tags():
        m = {}
        for p in Object.values(FB.pages()):
            if not p.trashed:
                for t in p.tags or []:
                    m[t] = (m[t] or 0) + 1
        return Object.entries(m).sort(lambda a, b: b[1] - a[1] or a[0].localeCompare(b[0]))
    FB.allTags = all_tags
    def tag_view(tag):
        el = h("div", {"class": "screen"})
        pages = Object.values(FB.pages()).filter(lambda p: not p.trashed and (p.tags or []).includes(tag)).sort(lambda a, b: b.updated - a.updated)
        el.append(h("div", {"class": "scrhead"}, h("div", {}, h("h1", {"text": "#" + tag}), h("p", {"class": "muted", "text": pages.length + (" page" if pages.length == 1 else " pages") + " with this tag"}))))
        if not pages.length:
            el.append(h("div", {"class": "empty"}, h("img", {"class": "bunmark", "src": "brand/assets/bun-orange.svg", "width": 84, "height": 69, "alt": "Bun"}), h("p", {"text": "No pages have this tag."})))
        else:
            el.append(h("div", {"class": "ftable"}, pages.map(lambda p: h("div", {"class": "frow"}, h("a", {"class": "fname", "href": "#/p/" + p.id}, UI.pageIcon(p), h("span", {"text": p.title})), h("span", {"class": "muted sm", "text": p.type}), h("span", {"class": "muted sm", "text": UI.ago(p.updated)}), h("span"), h("span"), h("span")))))
        return el
    UI.tagView = tag_view
    def outline_2(p, bodyEl):
        heads = []
        def each_l(l):
            m = regex(r"^(#{1,6})\s+(.*)$", "").exec(l)
            if m:
                heads.push({"lvl": m[1].length, "text": m[2].replace(regex(r"[*_`=]", "g"), "").trim()})
        (p.body or "").split("\n").forEach(each_l)
        box = h("nav", {"class": "outline", "aria-label": "Outline"}, h("b", {"text": "Outline"}))
        if not heads.length:
            box.append(h("p", {"class": "muted sm", "text": "Add headings with # to build an outline."}))
        def each_hd(hd):
            def onclick_7():
                els = list(bodyEl.querySelectorAll("h1, h2, h3, h4, h5, h6"))
                t = els.find(lambda e: e.textContent.replace(regex(r"[*_`=]", "g"), "").trim().startsWith(hd.text.slice(0, 30)))
                if t:
                    t.scrollIntoView({"behavior": "smooth", "block": "start"})
            return box.append(h("button", {"class": "olitem l" + hd.lvl, "onclick": onclick_7}, hd.text))
        heads.forEach(each_hd)
        return box
    UI.outline = outline_2
    def page_stats(p):
        words = (p.body or "").replace(regex(r"[#*_`=>|\-]", "g"), " ").split(regex(r"\s+", "")).filter(Boolean).length
        return {"words": words, "minutes": Math.max(1, Math.round(words / 220))}
    FB.pageStats = page_stats
    # extra items for a page's "..." menu
    def extra_page_menu(p, redraw):
        v = p.view or {}
        def setView(patch):
            FB.updatePage(p.id, {"view": Object.assign({}, p.view or {}, patch)})
            redraw()
        ro = C().readOnly()
        items = []
        if not ro:
            items.push({"sep": True}, {"label": "Change cover" if p.cover else "Add cover", "icon": "image", "onclick": lambda: UI.coverDialog(p, redraw)}, {"label": "Move to...", "icon": "folder", "onclick": lambda: UI.moveDialog(p)}, {"label": "Save as template", "icon": "layout-grid", "onclick": lambda: FB.saveAsTemplate(p)})
        if p.type == "page":
            items.push({"label": "Hide outline" if v.outline else "Show outline", "icon": "list", "onclick": lambda: setView({"outline": not v.outline})}, {"label": "Normal width" if v.wide else "Full width", "icon": "expand", "onclick": lambda: setView({"wide": not v.wide})}, {"label": "Font: " + ("Serif" if v.font == "serif" else ("Mono" if v.font == "mono" else "Sans")) + " (change)", "icon": "type", "onclick": lambda: setView({"font": "mono" if v.font == "serif" else ("" if v.font == "mono" else "serif")})})
            if not ro:
                def onclick_8():
                    FB.updatePage(p.id, {"locked": not p.locked})
                    redraw()
                items.push({"label": "Unlock page" if p.locked else "Lock page", "icon": "lock", "onclick": onclick_8})
            items.push({"label": "Version history", "icon": "clock", "onclick": lambda: UI.historyDialog(p.id, redraw)})
        if p.type == "page":
            def onclick_9():
                try:
                    navigator.clipboard.writeText("# " + p.title + "\n\n" + (p.body or ""))
                    UI.toast("Copied the page as Markdown.")
                except Exception as e:
                    UI.toast("Could not copy.", {"bad": True})
            items.push({"label": "Present as slides", "icon": "play", "onclick": lambda: UI.present(p)}, {"label": "Copy as Markdown", "icon": "copy", "onclick": onclick_9})
        items.push({"label": "Print or save as PDF", "icon": "download", "onclick": lambda: root.print()})
        if C().mode == "cloud" and not ro and p.type == "page":
            items.push({"label": "Share to the web", "icon": "globe", "onclick": lambda: UI.shareDialog(p)})
        return items
    UI.extraPageMenu = extra_page_menu
    # ============ page covers ============
    GRADS = [["Froggy", "linear-gradient(135deg, #6fd42f 0%, #1f5d00 100%)"], ["Night", "linear-gradient(135deg, #1a1a1a 0%, #050505 100%)"], ["Mist", "linear-gradient(135deg, #f4f4f4 0%, #c4c4c4 100%)"], ["Lime glow", "radial-gradient(circle at 20% 20%, #8be84e, #0a0a0a 70%)"], ["Steel", "linear-gradient(135deg, #8c8c8c 0%, #262626 100%)"], ["Sun", "linear-gradient(135deg, #e0b340 0%, #6fd42f 100%)"]]
    FB.coverStyle = lambda c: "" if not c else ("background-image:url(\"" + String(c.value).replace(regex(r'"', "g"), "%22") + "\");background-size:cover;background-position:center" if c.kind == "image" else "background:" + c.value)
    def cover_dialog(p, redraw):
        url = h("input", {"class": "inp", "placeholder": "Paste a picture address (https://...)", "aria-label": "Picture address"})
        def map_2([n, g]):
            def onclick_11():
                FB.updatePage(p.id, {"cover": {"kind": "gradient", "value": g}})
                m.close()
                redraw()
            return h("button", {"class": "coversw", "title": n, "aria-label": n, "style": "background:" + g, "onclick": onclick_11})
        sw = h("div", {"class": "coverpick"}, GRADS.map(map_2))
        def footer_3(close):
            def onclick_14():
                FB.updatePage(p.id, {"cover": None})
                close()
                redraw()
            def onclick_15():
                u = url.value.trim()
                if not regex(r"^https:\/\/", "i").test(u):
                    return UI.toast("Use an https:// picture address.", {"bad": True})
                FB.updatePage(p.id, {"cover": {"kind": "image", "value": u}})
                close()
                redraw()
            return [h("button", {"class": "btn danger", "text": "Remove cover", "onclick": onclick_14}) if p.cover else None, h("span", {"class": "grow"}), h("button", {"class": "btn", "text": "Cancel", "onclick": close}), h("button", {"class": "btn pri", "text": "Use picture", "onclick": onclick_15})]
        m = UI.modal("Page cover", h("div", {"class": "form"}, sw, url), {"footer": footer_3})
    UI.coverDialog = cover_dialog
    # ============ move a page ============
    def move_dialog(p):
        bad = Set([p.id].concat(FB.descendants(p.id)))
        q = h("input", {"class": "inp", "placeholder": "Search pages", "aria-label": "Search pages"})
        list = h("div", {"class": "vlist movelist"})
        m = UI.modal("Move \"" + p.title + "\"", h("div", {}, q, list))
        def draw():
            list.textContent = ""
            s = q.value.trim().toLowerCase()
            items = [{"id": None, "title": "Top level", "type": "root"}].concat(Object.values(FB.pages()).filter(lambda x: not x.trashed and not bad.has(x.id) and x.type == "page" and (not s or x.title.toLowerCase().includes(s))).slice(0, 80))
            def each_x(x):
                def onclick_17():
                    try:
                        FB.movePage(p.id, x.id)
                        UI.toast("Moved.")
                        m.close()
                    except Exception as e:
                        UI.toast(e.message, {"bad": True})
                return list.append(h("button", {"class": "vitem", "onclick": onclick_17}, h("b", {"text": x.title}), h("small", {"text": FB.pathOf(x.id).map(lambda y: y.title).join(" / ") if x.id else "No parent"})))
            items.forEach(each_x)
        q.addEventListener("input", draw)
        draw()
    UI.moveDialog = move_dialog
    # ============ your own templates ============
    FB.customTemplates = lambda: FB.ws().settings.templates or []
    async def save_as_template(p):
        name = await UI.ask("Save as template", "Template name", p.title, "Save")
        if not name or not name.trim():
            return
        t = {"id": FB.uid("t"), "name": name.trim().slice(0, 60), "type": p.type, "icon": p.icon or "", "created": Date.now()}
        if p.type == "page":
            t.body = p.body or ""
        else:
            t.props = p.props.filter(lambda x: x.type != "relation" and x.type != "rollup").map(lambda x: {"name": x.name, "type": x.type, "options": x.options, "expr": x.expr})
            t.rows = p.rows.slice(0, 20).map(lambda r: Object.fromEntries(p.props.filter(lambda x: not ["formula", "rollup", "relation"].includes(x.type)).map(lambda x: [x.name, r.cells[x.id]])))
            t.views = p.views.map(lambda v: {"name": v.name, "type": v.type})
        FB.ws().settings.templates = FB.customTemplates().concat(t)
        FB.changed("settings")
        UI.toast("Saved. Find it under My templates.")
    FB.saveAsTemplate = save_as_template
    def make_from_custom(t, parent):
        if t.type == "page":
            return FB.createPage({"parent": parent, "title": t.name, "icon": t.icon, "body": t.body})
        props = (t.props or []).filter(lambda x, i: i > 0 or x.type != "title")
        first = (t.props or [])[0]
        d = FB.createDatabase({"parent": parent, "title": t.name, "icon": t.icon, "properties": [{"name": first.name if first else "Name", "type": "title"}].concat(props), "rows": t.rows or []})
        have = Set(d.views.map(lambda v: v.type))
        for v in t.views or []:
            if not have.has(v.type) and ["list", "gallery", "chart"].includes(v.type):
                d.views.push({"id": FB.uid("v"), "name": v.name, "type": v.type, "sorts": [], "filters": []})
        return d
    FB.makeFromCustom = make_from_custom
    # ============ the link graph ============
    def graph_view():
        el = h("div", {"class": "screen graph"})
        cv = h("canvas", {"class": "gcanvas", "role": "img", "aria-label": "Graph of your pages and how they link"})
        el.append(h("div", {"class": "scrhead"}, h("div", {}, h("h1", {"text": "Graph"}), h("p", {"class": "muted", "text": "Your pages and how they connect through links, sub-pages and embedded databases. Drag to move things, scroll to zoom, click a page to open it."}))), h("div", {"class": "gwrap"}, cv))
        pages = Object.values(FB.pages()).filter(lambda p: not p.trashed)
        idx = Map(pages.map(lambda p, i: [p.id, i]))
        byTitle = Map(pages.map(lambda p: [p.title.toLowerCase(), p.id]))
        edges = []
        for p in pages:
            if p.parent and idx.has(p.parent):
                edges.push([idx.get(p.id), idx.get(p.parent), "p"])
            for m in (p.body or "").matchAll(regex(r"\[\[([^\]\n]+)\]\]", "g")):
                const t = byTitle.get(m[1].trim().toLowerCase())
                if t and t != p.id:
                    edges.push([idx.get(p.id), idx.get(t), "l"])
            for m in (p.body or "").matchAll(regex(r"::flowbin-db\{([^}|]+)", "g")):
                if idx.has(m[1].trim()):
                    edges.push([idx.get(p.id), idx.get(m[1].trim()), "e"])
        deg = Array(pages.length).fill(0)
        def each([a, b]):
            deg[a] += 1
            deg[b] += 1
        edges.forEach(each)
        nodes = pages.map(lambda p, i: {"p": p, "x": (Math.random() - .5) * 400, "y": (Math.random() - .5) * 300, "vx": 0, "vy": 0, "r": 6 + Math.min(14, deg[i] * 2)})
        W = 800
        let H = 520
        scale = 1
        ox = 0
        oy = 0
        hover = -1
        drag = -1
        pan = None
        ticks = 0
        raf = 0
        def fit():
            r = cv.parentElement.getBoundingClientRect()
            dpr = root.devicePixelRatio or 1
            W = Math.max(300, r.width)
            H = Math.max(360, Math.min(640, innerHeight - 220))
            cv.width = W * dpr
            cv.height = H * dpr
            cv.style.width = W + "px"
            cv.style.height = H + "px"
            cv.getContext("2d").setTransform(dpr, 0, 0, dpr, 0, 0)
        def css(n):
            return getComputedStyle(document.documentElement).getPropertyValue(n).trim()
        def step():
            k = Math.max(0.02, 1 - ticks / 400)
            cfor let i = 0; i < nodes.length; i += 1:
                const a = nodes[i]
                cfor let j = i + 1; j < nodes.length; j += 1:
                    const b = nodes[j]
                    let dx = a.x - b.x
                    let dy = a.y - b.y
                    d2 = dx * dx + dy * dy + 0.01
                    if d2 > 90000:
                        continue
                    const f = 1800 / d2
                    const d = Math.sqrt(d2)
                    dx /= d
                    dy /= d
                    a.vx += dx * f * k
                    a.vy += dy * f * k
                    b.vx -= dx * f * k
                    b.vy -= dy * f * k
                a.vx -= a.x * 0.004
                a.vy -= a.y * 0.004
            for i, j in edges:
                const a = nodes[i]
                const b = nodes[j]
                const dx = b.x - a.x
                const dy = b.y - a.y
                const d = Math.sqrt(dx * dx + dy * dy) + 0.01
                const f = (d - 90) * 0.02 * k
                a.vx += dx / d * f
                a.vy += dy / d * f
                b.vx -= dx / d * f
                b.vy -= dy / d * f
            def each_n(n, i):
                if i == drag:
                    n.vx = n.vy = 0
                    return
                n.vx *= 0.8
                n.vy *= 0.8
                n.x += n.vx
                n.y += n.vy
            nodes.forEach(each_n)
            ticks += 1
        def draw():
            g = cv.getContext("2d")
            g.clearRect(0, 0, W, H)
            g.save()
            g.translate(W / 2 + ox, H / 2 + oy)
            g.scale(scale, scale)
            accent = css("--accent") or "#6fd42f"
            text = css("--text") or "#fff"
            muted = css("--muted") or "#888"
            line = css("--line") or "#333"
            for i, j, t in edges:
                const a = nodes[i]
                const b = nodes[j]
                g.strokeStyle = accent if hover >= 0 and (i == hover or j == hover) else line
                g.lineWidth = (2 if hover >= 0 and (i == hover or j == hover) else 1) / scale
                g.setLineDash([4 / scale, 4 / scale] if t == "e" else [])
                g.beginPath()
                g.moveTo(a.x, a.y)
                g.lineTo(b.x, b.y)
                g.stroke()
            g.setLineDash([])
            def each_n_2(n, i):
                g.beginPath()
                g.arc(n.x, n.y, n.r, 0, 7)
                g.fillStyle = accent if n.p.type == "database" else ("#e0b340" if n.p.favorite else text)
                g.globalAlpha = 0.35 if hover >= 0 and i != hover and not edges.some(lambda [a, b]: a == hover and b == i or b == hover and a == i) else 1
                g.fill()
                g.globalAlpha = 1
            nodes.forEach(each_n_2)
            g.font = 12 / Math.max(.6, scale) + "px " + getComputedStyle(document.body).fontFamily
            g.textAlign = "center"
            def each_n_3(n, i):
                if scale < 0.5 and i != hover and deg[i] < 3:
                    return
                g.fillStyle = accent if i == hover else muted
                g.fillText(n.p.title.slice(0, 26), n.x, n.y + n.r + 14 / scale)
            nodes.forEach(each_n_3)
            g.restore()
        def loop():
            if not el.isConnected:
                return
            if ticks < 600 or drag >= 0:
                step()
            draw()
            raf = requestAnimationFrame(loop)
        def pos(e):
            r = cv.getBoundingClientRect()
            return [(e.clientX - r.left - W / 2 - ox) / scale, (e.clientY - r.top - H / 2 - oy) / scale]
        def at(e):
            x, y = pos(e)
            cfor let i = nodes.length - 1; i >= 0; i -= 1:
                n = nodes[i]
                if (n.x - x) ** 2 + (n.y - y) ** 2 <= (n.r + 4) ** 2:
                    return i
            return -1
        downAt = None
        def on_pointerdown(e):
            cv.setPointerCapture(e.pointerId)
            downAt = [e.clientX, e.clientY]
            i = at(e)
            if i >= 0:
                drag = i
                ticks = Math.min(ticks, 300)
            else:
                pan = [e.clientX - ox, e.clientY - oy]
        cv.addEventListener("pointerdown", on_pointerdown)
        def on_pointermove(e):
            if drag >= 0:
                const [x, y] = pos(e)
                nodes[drag].x = x
                nodes[drag].y = y
            elif pan:
                ox = e.clientX - pan[0]
                oy = e.clientY - pan[1]
            else:
                hover = at(e)
                cv.style.cursor = "pointer" if hover >= 0 else "grab"
        cv.addEventListener("pointermove", on_pointermove)
        def on_pointerup(e):
            click = downAt and Math.abs(e.clientX - downAt[0]) < 4 and Math.abs(e.clientY - downAt[1]) < 4
            if click and drag >= 0:
                UI.go("#/p/" + nodes[drag].p.id)
            drag = -1
            pan = None
        cv.addEventListener("pointerup", on_pointerup)
        def on_wheel(e):
            e.preventDefault()
            f = 1.12 if e.deltaY < 0 else 0.89
            scale = Math.max(0.2, Math.min(3, scale * f))
        cv.addEventListener("wheel", on_wheel, {"passive": False})
        ro = ResizeObserver(lambda: fit())
        def later():
            if el.isConnected:
                ro.observe(cv.parentElement)
                fit()
                loop()
        setTimeout(later, 0)
        if not pages.length:
            el.append(h("p", {"class": "muted", "text": "No pages yet."}))
        return el
    UI.graphView = graph_view
    # ============ templates ============
    def day(n):
        return FB.parseDate(("+" if n >= 0 else "") + n + "d")
    def T(id, cat, name, icon, desc, make):
        return {"id": id, "cat": cat, "name": name, "icon": icon, "desc": desc, "make": make}
    def t_fn_par(par):
        d = FB.createDatabase({"parent": par, "title": "OKRs", "icon": "flag", "properties": [{"name": "Objective", "type": "title"}, {"name": "Status", "type": "status", "options": [{"name": "Not started", "color": "gray"}, {"name": "On track", "color": "green"}, {"name": "At risk", "color": "orange"}, {"name": "Done", "color": "blue"}]}, {"name": "Key result", "type": "text"}, {"name": "Target", "type": "number"}, {"name": "Current", "type": "number"}, {"name": "Progress", "type": "formula", "expr": "if({Target} == 0, \"\", round({Current} / {Target} * 100) + \"%\")"}, {"name": "Owner", "type": "text"}], "rows": [{"Objective": "Grow active teams", "Key result": "Weekly active teams", "Target": 200, "Current": 120, "Status": "On track"}, {"Objective": "Improve onboarding", "Key result": "Day-7 retention %", "Target": 60, "Current": 41, "Status": "At risk"}]})
        return d
    more = [T("prd", "Product", "Product requirements", "target", "Problem, goals, scope, user stories and launch checklist", lambda par: FB.createPage({"parent": par, "title": "PRD: New feature", "icon": "target", "body": "::banner Product requirements | Draft | blue\n\n## Problem\n\nWho has it, how often, and what does it cost them?\n\n## Goals and success metrics\n\n- Goal: \n- Metric: \n\n## Scope\n\n::columns 2\n**In scope**\n- \n|||\n**Out of scope**\n- \n::end\n\n## User stories\n\n- As a ..., I want ..., so that ...\n\n## Launch checklist\n\n- [ ] Design reviewed\n- [ ] Engineering estimate\n- [ ] Docs and support ready\n- [ ] Announcement written\n"})), T("okr", "Product", "OKRs", "flag", "Objectives with key results and progress", t_fn_par), T("sprint", "Product", "Sprint board", "kanban", "A kanban board with assignees and story points", lambda par: FB.createDatabase({"parent": par, "title": "Sprint board", "icon": "kanban", "properties": [{"name": "Task", "type": "title"}, {"name": "Status", "type": "status", "options": [{"name": "Backlog", "color": "gray"}, {"name": "In progress", "color": "blue"}, {"name": "In review", "color": "orange"}, {"name": "Done", "color": "green"}]}, {"name": "Assignee", "type": "select"}, {"name": "Points", "type": "number"}, {"name": "Due", "type": "date"}], "rows": [{"Task": "Set up project", "Status": "Done", "Points": 2, "Due": day(-2)}, {"Task": "Build the first screen", "Status": "In progress", "Points": 5, "Due": day(3)}, {"Task": "Write tests", "Status": "Backlog", "Points": 3, "Due": day(6)}]})), T("bugs", "Product", "Bug tracker", "alert-triangle", "Severity, status and reproduction notes", lambda par: FB.createDatabase({"parent": par, "title": "Bug tracker", "icon": "alert-triangle", "properties": [{"name": "Bug", "type": "title"}, {"name": "Status", "type": "status", "options": [{"name": "Open", "color": "red"}, {"name": "Investigating", "color": "orange"}, {"name": "Fixed", "color": "green"}, {"name": "Won't fix", "color": "gray"}]}, {"name": "Severity", "type": "select", "options": [{"name": "Critical", "color": "red"}, {"name": "High", "color": "orange"}, {"name": "Medium", "color": "blue"}, {"name": "Low", "color": "gray"}]}, {"name": "Reported", "type": "date"}, {"name": "Assignee", "type": "select"}], "rows": [{"Bug": "Login fails on Safari", "Status": "Investigating", "Severity": "High", "Reported": day(-1)}]})), T("roadmap", "Product", "Roadmap", "rocket", "A timeline of initiatives", lambda par: FB.createDatabase({"parent": par, "title": "Roadmap", "icon": "rocket", "properties": [{"name": "Initiative", "type": "title"}, {"name": "Status", "type": "status"}, {"name": "Start", "type": "date"}, {"name": "End", "type": "date"}, {"name": "Owner", "type": "text"}], "rows": [{"Initiative": "Beta launch", "Status": "Doing", "Start": day(0), "End": day(14)}, {"Initiative": "Public launch", "Status": "To do", "Start": day(15), "End": day(30)}]})), T("content", "Marketing", "Content calendar", "calendar-days", "Posts by channel and publish date", lambda par: FB.createDatabase({"parent": par, "title": "Content calendar", "icon": "calendar-days", "properties": [{"name": "Post", "type": "title"}, {"name": "Status", "type": "status", "options": [{"name": "Idea", "color": "gray"}, {"name": "Drafting", "color": "blue"}, {"name": "Scheduled", "color": "orange"}, {"name": "Published", "color": "green"}]}, {"name": "Channel", "type": "multi", "options": ["Blog", "Newsletter", "Social"]}, {"name": "Publish", "type": "date"}], "rows": [{"Post": "Launch announcement", "Status": "Drafting", "Channel": "Blog,Social", "Publish": day(5)}]})), T("crm2", "Sales", "Deal pipeline", "users", "Deals by stage with value and a weighted forecast", lambda par: FB.createDatabase({"parent": par, "title": "Deal pipeline", "icon": "users", "properties": [{"name": "Deal", "type": "title"}, {"name": "Stage", "type": "status", "options": [{"name": "Lead", "color": "gray"}, {"name": "Qualified", "color": "blue"}, {"name": "Proposal", "color": "orange"}, {"name": "Won", "color": "green"}, {"name": "Lost", "color": "red"}]}, {"name": "Value", "type": "number"}, {"name": "Probability %", "type": "number"}, {"name": "Weighted", "type": "formula", "expr": "{Value} * {Probability %} / 100"}, {"name": "Close date", "type": "date"}], "rows": [{"Deal": "Acme renewal", "Stage": "Proposal", "Value": 12000, "Probability %": 60, "Close date": day(20)}, {"Deal": "Globex pilot", "Stage": "Qualified", "Value": 5000, "Probability %": 30, "Close date": day(40)}]})), T("oneone", "Team", "1:1 notes", "users", "Agenda, feedback, goals and follow-ups", lambda par: FB.createPage({"parent": par, "title": "1:1: " + FB.today(), "icon": "users", "body": "## Check-in\n\nHow are things going?\n\n## Agenda\n\n- \n\n## Feedback\n\n- Going well: \n- To improve: \n\n## Goals\n\n- \n\n## Follow-ups\n\n- [ ] \n"})), T("retro", "Team", "Retrospective", "history", "What went well, what did not, what to try", lambda par: FB.createPage({"parent": par, "title": "Retro: " + FB.today(), "icon": "history", "body": "::columns 3\n::tip Went well\n- \n::end\n|||\n::warning Did not go well\n- \n::end\n|||\n::info Try next\n- \n::end\n::end\n\n## Actions\n\n- [ ] \n"})), T("decisions", "Team", "Decision log", "check", "Decisions, context and owners", lambda par: FB.createDatabase({"parent": par, "title": "Decision log", "icon": "check", "properties": [{"name": "Decision", "type": "title"}, {"name": "Status", "type": "status", "options": [{"name": "Proposed", "color": "gray"}, {"name": "Accepted", "color": "green"}, {"name": "Rejected", "color": "red"}]}, {"name": "Decided", "type": "date"}, {"name": "Owner", "type": "text"}, {"name": "Why", "type": "text"}]})), T("onboard", "Team", "Onboarding plan", "graduation-cap", "A first-30-days checklist for a new hire", lambda par: FB.createPage({"parent": par, "title": "Onboarding plan", "icon": "graduation-cap", "body": "## Week 1\n\n- [ ] Accounts and equipment\n- [ ] Meet the team\n- [ ] Read the handbook\n\n## Weeks 2 and 3\n\n- [ ] First small project\n- [ ] Shadow a customer call\n\n## Week 4\n\n- [ ] Feedback conversation\n- [ ] Set goals for the quarter\n"})), T("study", "Personal", "Study notes", "book-open", "Cornell-style notes with cues and a summary", lambda par: FB.createPage({"parent": par, "title": "Study notes", "icon": "book-open", "body": "## Topic\n\n::columns 2\n**Cues**\n- \n|||\n**Notes**\n- \n::end\n\n## Summary\n\n"})), T("travel", "Personal", "Trip planner", "globe", "Itinerary, packing list and budget", lambda par: FB.createPage({"parent": par, "title": "Trip plan", "icon": "globe", "body": "## Itinerary\n\n::agenda\n- 09:00 Depart (60 min)\n::end\n\n## Packing\n\n- [ ] Passport\n- [ ] Chargers\n\n## Budget\n\n| Item | Cost |\n|---|---|\n| Flights |  |\n| Hotel |  |\n"})), T("finance", "Personal", "Expense tracker", "shopping-cart", "Expenses by category with a running total", lambda par: FB.createDatabase({"parent": par, "title": "Expenses", "icon": "shopping-cart", "properties": [{"name": "Expense", "type": "title"}, {"name": "Amount", "type": "number"}, {"name": "Category", "type": "select", "options": ["Food", "Transport", "Home", "Fun", "Other"]}, {"name": "Date", "type": "date"}], "rows": [{"Expense": "Groceries", "Amount": 54.2, "Category": "Food", "Date": day(0)}]}))]
    FB.TEMPLATES = FB.TEMPLATES.map(lambda t: Object.assign({"cat": "Basics"}, t)).concat(more)
    def template_gallery(parent):
        q = ""
        cat = "All"
        def mine():
            return FB.customTemplates().map(lambda t: {"id": t.id, "cat": "My templates", "name": t.name, "icon": "table" if t.type == "database" else "file", "desc": "Your database template" if t.type == "database" else "Your page template", "make": lambda par: FB.makeFromCustom(t, par), "custom": t})
        def all():
            return FB.TEMPLATES.concat(mine())
        def cats():
            return ["All"].concat(list(Set(all().map(lambda t: t.cat))))
        grid = h("div", {"class": "tgrid"})
        search = h("input", {"class": "inp", "placeholder": "Search templates", "aria-label": "Search templates"})
        m = UI.modal("Start from a template", h("div", {}, search, h("div", {"class": "tcats"}), grid), {"wide": True})
        def draw():
            cc = m.box.querySelector(".tcats")
            cc.textContent = ""
            def each_c(c):
                def onclick_19():
                    cat = c
                    draw()
                return cc.append(h("button", {"class": "vtab" + (" on" if c == cat else ""), "onclick": onclick_19, "text": c}))
            cats().forEach(each_c)
            grid.textContent = ""
            def each_t(t):
                def onclick_22():
                    m.close()
                    p = t.make(parent or None)
                    if p.type == "page":
                        FB.setEditing(p.id, True)
                    UI.go("#/p/" + p.id)
                def onclick_23(e):
                    e.stopPropagation()
                    FB.ws().settings.templates = FB.customTemplates().filter(lambda x: x.id != t.custom.id)
                    FB.changed("settings")
                    draw()
                return grid.append(h("button", {"class": "tcard2", "onclick": onclick_22}, h("span", {"class": "ti"}, ico(t.icon)), h("b", {"text": t.name}), h("small", {"text": t.desc}), h("span", {"class": "tdel", "title": "Delete this template", "onclick": onclick_23}, ico("trash")) if t.custom else None))
            all().filter(lambda t: (cat == "All" or t.cat == cat) and (not q or (t.name + " " + t.desc).toLowerCase().includes(q))).forEach(each_t)
        def on_input():
            q = search.value.trim().toLowerCase()
            draw()
        search.addEventListener("input", on_input)
        draw()
    UI.templateGallery = template_gallery
    # ============ import and export ============
    def fn_2():
        t = Uint32Array(256)
        for n in range(256):
            c = n
            for k in range(8):
                c = 0xedb88320 ^ c >>> 1 if c & 1 else c >>> 1
            t[n] = c >>> 0
        return t
    crcT = fn_2()
    def crc32(b):
        c = 0xffffffff
        for i in range(b.length):
            c = crcT[(c ^ b[i]) & 255] ^ c >>> 8
        return (c ^ 0xffffffff) >>> 0
    def zip_2(files):
        # files: [{ name, text }] -> Blob (a plain ZIP without compression)
        enc = TextEncoder()
        parts = []
        central = []
        offset = 0
        dt = Date()
        time = dt.getHours() << 11 | dt.getMinutes() << 5 | dt.getSeconds() >> 1
        date = dt.getFullYear() - 1980 << 9 | dt.getMonth() + 1 << 5 | dt.getDate()
        for f in files:
            name = enc.encode(f.name)
            data = enc.encode(f.text)
            crc = crc32(data)
            lh = DataView(ArrayBuffer(30))
            lh.setUint32(0, 0x04034b50, True)
            lh.setUint16(4, 20, True)
            lh.setUint16(6, 0x0800, True)
            lh.setUint16(8, 0, True)
            lh.setUint16(10, time, True)
            lh.setUint16(12, date, True)
            lh.setUint32(14, crc, True)
            lh.setUint32(18, data.length, True)
            lh.setUint32(22, data.length, True)
            lh.setUint16(26, name.length, True)
            lh.setUint16(28, 0, True)
            parts.push(lh.buffer, name, data)
            ch = DataView(ArrayBuffer(46))
            ch.setUint32(0, 0x02014b50, True)
            ch.setUint16(4, 20, True)
            ch.setUint16(6, 20, True)
            ch.setUint16(8, 0x0800, True)
            ch.setUint16(10, 0, True)
            ch.setUint16(12, time, True)
            ch.setUint16(14, date, True)
            ch.setUint32(16, crc, True)
            ch.setUint32(20, data.length, True)
            ch.setUint32(24, data.length, True)
            ch.setUint16(28, name.length, True)
            ch.setUint32(42, offset, True)
            central.push(ch.buffer, name)
            offset += 30 + name.length + data.length
        csize = 0
        for c in central:
            csize += c.byteLength
        end = DataView(ArrayBuffer(22))
        end.setUint32(0, 0x06054b50, True)
        end.setUint16(8, files.length, True)
        end.setUint16(10, files.length, True)
        end.setUint32(12, csize, True)
        end.setUint32(16, offset, True)
        return Blob(parts.concat(central, [end.buffer]), {"type": "application/zip"})
    FB.zip = zip_2
    def export_zip():
        def safe(s):
            return String(s or "Untitled").replace(regex(r'[\\/:*?"<>|]+', "g"), "-").trim().slice(0, 80) or "Untitled"
        pages = Object.values(FB.pages()).filter(lambda p: not p.trashed)
        def pathOf(p):
            return FB.pathOf(p.id).map(lambda x: safe(x.title))
        files = []
        files.push({"name": "README.md", "text": "# Flowbin export\n\nExported " + Date().toLocaleString() + ".\n\n- Pages are `.kd` files (Keydown text), in folders that follow your page tree.\n- Databases are `.csv` files.\n- `Files/` holds the files from the Files area.\n- `workspace.flowbin` is the full backup that Flowbin can import again.\n"})
        seen = Set()
        for p in pages:
            parts = pathOf(p)
            name = parts.join("/")
            hasKids = pages.some(lambda x: x.parent == p.id)
            ext = ".csv" if p.type == "database" else ".kd"
            full = name + "/" + safe(p.title) + ext if hasKids else name + ext
            while seen.has(full):
                full = full.replace(regex(r"(\.\w+)$", ""), "-2$1")
            seen.add(full)
            files.push({"name": "Pages/" + full, "text": FB.toCSV(p) if p.type == "database" else "# " + p.title + "\n\n" + (p.body or "") + "\n"})
        for f in FB.listFiles():
            files.push({"name": "Files/" + f.name, "text": f.content})
        files.push({"name": "workspace.flowbin", "text": FB.exportWorkspace()})
        blob = FB.zip(files)
        a = h("a", {"href": URL.createObjectURL(blob), "download": "flowbin-export-" + FB.today() + ".zip"})
        document.body.append(a)
        a.click()
        def later_2():
            URL.revokeObjectURL(a.href)
            a.remove()
        setTimeout(later_2, 800)
        UI.toast("Exported " + pages.length + " pages and " + FB.listFiles().length + " files.")
    UI.exportZip = export_zip
    # turns files from your computer into pages (md, kd, txt, html), databases (csv) or a workspace (flowbin)
    def htmlToText(html):
        d = DOMParser().parseFromString(html, "text/html")
        out = []
        def walk(n):
            for c in n.childNodes:
                if c.nodeType == 3:
                    out.push(c.textContent.replace(regex(r"\s+", "g"), " "))
                    continue
                if c.nodeType != 1:
                    continue
                t = c.tagName.toLowerCase()
                if ["script", "style", "noscript"].includes(t):
                    continue
                if regex(r"^h[1-6]$", "").test(t):
                    out.push("\n\n" + "#".repeat(+t[1]) + " ")
                    walk(c)
                    out.push("\n\n")
                elif t == "li":
                    out.push("\n- ")
                    walk(c)
                elif ["p", "div", "br", "tr"].includes(t):
                    walk(c)
                    out.push("\n")
                elif t == "a":
                    out.push("[")
                    walk(c)
                    out.push("](" + (c.getAttribute("href") or "") + ")")
                elif ["b", "strong"].includes(t):
                    out.push("**")
                    walk(c)
                    out.push("**")
                elif ["i", "em"].includes(t):
                    out.push("*")
                    walk(c)
                    out.push("*")
                else:
                    walk(c)
        walk(d.body)
        return out.join("").replace(regex(r"\n{3,}", "g"), "\n\n").trim()
    async def import_files(fileList, parent):
        pages = 0
        dbs = 0
        last = None
        for f in fileList:
            try:
                name = f.name
                ext = FB.extOf(name)
                base = name.replace(regex(r"\.[^.]+$", ""), "")
                text = await f.text()
                if ext == "flowbin":
                    FB.importWorkspace(text, True)
                    UI.toast("Imported the workspace.")
                    continue
                if ext == "csv":
                    last = FB.fromCSV(base, text, parent or None)
                    dbs += 1
                elif ext == "html" or ext == "htm":
                    last = FB.createPage({"title": base, "body": htmlToText(text), "parent": parent or None})
                    pages += 1
                elif ["md", "kd", "txt", "markdown"].includes(ext):
                    body = text
                    title = base
                    m = regex(r"^#\s+(.+)\n+", "").exec(body)
                    if m and ext != "txt":
                        title = m[1].trim()
                        body = body.slice(m[0].length)
                    last = FB.createPage({"title": title, "body": body, "parent": parent or None})
                    pages += 1
                else:
                    FB.writeFile(name, text)
                    UI.toast(name + " was saved in Files.")
            except Exception as e:
                UI.toast("Could not import " + f.name + ": " + e.message, {"bad": True})
        if pages + dbs:
            UI.toast("Imported " + pages + " pages and " + dbs + " databases.")
        if last:
            UI.go("#/p/" + last.id)
    UI.importFiles = import_files
    def import_dialog(parent):
        inp = h("input", {"type": "file", "multiple": True, "accept": ".md,.markdown,.kd,.txt,.html,.htm,.csv,.flowbin", "style": "display:none"})
        document.body.append(inp)
        def on_change():
            UI.importFiles(list(inp.files), parent)
            inp.remove()
        inp.addEventListener("change", on_change)
        inp.click()
    UI.importDialog = import_dialog
    # drop files anywhere on the page to import them
    def on_dragover(e):
        if e.dataTransfer and list(e.dataTransfer.types or []).includes("Files"):
            e.preventDefault()
    document.addEventListener("dragover", on_dragover)
    def on_drop(e):
        if e.dataTransfer and e.dataTransfer.files and e.dataTransfer.files.length and not (e.target.closest and e.target.closest(".modal")):
            e.preventDefault()
            UI.importFiles(list(e.dataTransfer.files), None)
    document.addEventListener("drop", on_drop)
    # ============ reminders for tasks ============
    def start_2():
        def check():
            try:
                db = FB.ws() and Object.values(FB.pages()).find(lambda p: p.kind == "tasks" and not p.trashed)
                if not db:
                    return
                now = Date()
                if now.getHours() < 9:
                    return
                st = FB.propBy(db, "Status")
                due = FB.propBy(db, "Due")
                if not st or not due:
                    return
                t = FB.today()
                key = "flowbin_remind_" + t
                done = []
                try:
                    done = JSON.parse(localStorage.getItem(key) or "[]")
                except Exception as e:
                    # fresh
                    pass
                due0 = db.rows.filter(lambda r: r.cells[st.id] != "Done" and r.cells[due.id] and r.cells[due.id] <= t and not done.includes(r.id))
                if not due0.length:
                    return
                due0.forEach(lambda r: done.push(r.id))
                localStorage.setItem(key, JSON.stringify(done))
                for k in Object.keys(localStorage):
                    if regex(r"^flowbin_remind_", "").test(k) and k != key:
                        localStorage.removeItem(k)
                late = due0.filter(lambda r: r.cells[due.id] < t).length
                msg = "Due today: " + FB.rowTitle(db, due0[0]) if due0.length == 1 else due0.length + " tasks need attention" + (" (" + late + " overdue)" if late else "") + "."
                UI.toast(msg, {"ms": 7000, "action": ["Open", lambda: UI.go("#/p/" + db.id)]})
                if root.Notification and Notification.permission == "granted":
                    Notification("Flowbin tasks", {"body": msg})
            except Exception as e:
                # fine
                pass
        setTimeout(check, 4000)
        setInterval(check, 60000)
    async def ask_2():
        if not root.Notification:
            return UI.toast("This browser has no notifications.", {"bad": True})
        r = await Notification.requestPermission()
        UI.toast("Notifications are on." if r == "granted" else "Notifications were not allowed.", {"bad": r != "granted"})
    R = (FB.reminders := {"start": start_2, "ask": ask_2})
    # ============ focus timer ============
    def focus_timer(anchor):
        t = FB.timer
        def open():
            disp = h("div", {"class": "timerbig", "aria-live": "off"})
            mode = h("div", {"class": "muted sm center"})
            def upd():
                s = Math.max(0, Math.round((FB.timer.end - Date.now()) / 1000)) if FB.timer and FB.timer.end else (FB.timer.left if FB.timer else 25 * 60)
                disp.textContent = String(Math.floor(s / 60)).padStart(2, "0") + ":" + String(s % 60).padStart(2, "0")
                mode.textContent = ("Break" if FB.timer.kind == "break" else "Focus") + ("" if FB.timer.end else " (paused)") if FB.timer else "Ready to focus"
            def map_3([l, m, k]):
                def onclick_25():
                    start(k, m * 60)
                    upd()
                return h("button", {"class": "btn sm", "onclick": onclick_25}, l)
            def onclick_26():
                if FB.timer and FB.timer.end:
                    FB.timer.left = Math.round((FB.timer.end - Date.now()) / 1000)
                    FB.timer.end = 0
                elif FB.timer:
                    FB.timer.end = Date.now() + FB.timer.left * 1000
                upd()
            def onclick_27():
                FB.timer = None
                upd()
                paintPill()
            body = h("div", {"class": "timerbox"}, mode, disp, h("div", {"class": "row gap center"}, [["Focus 25", 25, "focus"], ["Break 5", 5, "break"], ["Long 15", 15, "break"]].map(map_3), h("button", {"class": "btn sm", "onclick": onclick_26}, "Pause or resume"), h("button", {"class": "btn sm danger", "onclick": onclick_27}, "Stop")))
            m = UI.modal("Focus timer", body, {"footer": lambda close: [h("button", {"class": "btn pri", "text": "Close", "onclick": close})], "onclose": lambda: clearInterval(iv)})
            def every():
                if not body.isConnected:
                    clearInterval(iv)
                    return
                upd()
            iv = setInterval(every, 500)
            upd()
        def start(kind, secs):
            FB.timer = {"kind": kind, "left": secs, "end": Date.now() + secs * 1000}
            paintPill()
        def paintPill():
            for b in document.querySelectorAll(".timerpill"):
                s = Math.max(0, Math.round((FB.timer.end - Date.now()) / 1000)) if FB.timer and FB.timer.end else 0
                b.textContent = ""
                b.append(ico("clock"), h("span", {"text": String(Math.floor(s / 60)).padStart(2, "0") + ":" + String(s % 60).padStart(2, "0") if FB.timer else "Focus"}))
        open()
    UI.focusTimer = focus_timer
    def every_2():
        if FB.timer and FB.timer.end and Date.now() >= FB.timer.end:
            k = FB.timer.kind
            FB.timer = None
            UI.toast("Focus session finished. Take a break." if k == "focus" else "Break is over.", {"ms": 8000})
            if root.Notification and Notification.permission == "granted":
                Notification("Flowbin", {"body": "Focus session finished." if k == "focus" else "Break is over."})
        for b in document.querySelectorAll(".timerpill"):
            s = Math.max(0, Math.round((FB.timer.end - Date.now()) / 1000)) if FB.timer and FB.timer.end else 0
            sp = b.querySelector("span")
            if sp:
                sp.textContent = String(Math.floor(s / 60)).padStart(2, "0") + ":" + String(s % 60).padStart(2, "0") if FB.timer else "Focus"
    setInterval(every_2, 1000)
    UI.timerPill = lambda: h("button", {"class": "syncpill timerpill", "title": "Focus timer", "onclick": lambda e: UI.focusTimer(e.currentTarget)}, ico("clock"), h("span", {"text": "Focus"}))
    # ============ present a page as slides ============
    def present_2(p0):
        p = FB.get(p0.id)
        text = p.body or ""
        let slides
        if regex(r"^\s*---\s*$", "m").test(text):
            slides = text.split(regex(r"^\s*---\s*$", "m"))
        else:
            slides = []
            cur = ""
            def each_l_2(l):
                if regex(r"^##?\s", "").test(l) and cur.trim():
                    slides.push(cur)
                    cur = ""
                cur += l + "\n"
            text.split("\n").forEach(each_l_2)
            if cur.trim():
                slides.push(cur)
        slides = slides.map(lambda s: s.trim()).filter(Boolean)
        slides.unshift("# " + p.title + "\n\n" + (p.tags.map(lambda t: "#" + t).join("  ") if p.tags and p.tags.length else ""))
        i = 0
        stage = h("div", {"class": "slidebox"})
        count = h("div", {"class": "slidecount"})
        bar = h("div", {"class": "slidebar"}, h("i"))
        def draw():
            stage.textContent = ""
            body = h("div", {"class": "slide kdseg"})
            parts = []
            re = regex(r"^[ \t]*::flowbin-db\{([^}|]+)(?:\|([^}]*))?\}[ \t]*$", "gm")
            last = 0
            let m
            src = slides[i]
            while (m := re.exec(src)):
                if m.index > last:
                    parts.push({"t": src.slice(last, m.index)})
                parts.push({"db": m[1].trim(), "view": m[2]})
                last = m.index + m[0].length
            if last < src.length:
                parts.push({"t": src.slice(last)})
            for part in parts:
                if part.t != None:
                    if not part.t.trim():
                        continue
                    seg = h("div")
                    UI.kd(seg, part.t)
                    body.append(seg)
                elif FB.get(part.db):
                    body.append(UI.dbView(part.db, {"embedded": True, "viewId": part.view}))
            stage.append(body)
            count.textContent = i + 1 + " / " + slides.length
            bar.firstChild.style.width = (i + 1) / slides.length * 100 + "%"
        def go(d):
            i = Math.max(0, Math.min(slides.length - 1, i + d))
            draw()
        root2 = h("div", {"class": "pres", "role": "dialog", "aria-label": "Slides"}, bar, stage, h("button", {"class": "ibtn presx", "title": "Exit (Esc)", "aria-label": "Exit slides", "onclick": lambda: close()}, ico("x")), count, h("button", {"class": "pnav prev", "aria-label": "Previous slide", "onclick": lambda: go(-1)}, ico("arrow-left")), h("button", {"class": "pnav next", "aria-label": "Next slide", "onclick": lambda: go(1)}, ico("arrow-right")))
        def key(e):
            if e.key == "Escape":
                e.preventDefault()
                close()
            elif ["ArrowRight", "ArrowDown", "PageDown", " "].includes(e.key):
                e.preventDefault()
                go(1)
            elif ["ArrowLeft", "ArrowUp", "PageUp"].includes(e.key):
                e.preventDefault()
                go(-1)
            elif e.key == "Home":
                i = 0
                draw()
            elif e.key == "End":
                i = slides.length - 1
                draw()
            elif e.key.toLowerCase() == "f":
                if document.fullscreenElement:
                    document.exitFullscreen()
                else:
                    root2.requestFullscreen and root2.requestFullscreen()
        def close():
            document.removeEventListener("keydown", key, True)
            if document.fullscreenElement:
                document.exitFullscreen()
            root2.remove()
        document.addEventListener("keydown", key, True)
        document.body.append(root2)
        draw()
    UI.present = present_2
    # ============ embed one view of a database in a page ============
    def embed_dialog(done):
        dbs = Object.values(FB.pages()).filter(lambda x: x.type == "database" and not x.trashed)
        if not dbs.length:
            return UI.toast("There are no databases yet.", {"bad": True})
        sel = h("select", {"class": "sel", "aria-label": "Database"}, dbs.map(lambda d: h("option", {"value": d.id, "text": d.title})))
        view = h("select", {"class": "sel", "aria-label": "View"})
        def fill():
            d = FB.get(sel.value)
            view.textContent = ""
            view.append(h("option", {"value": "", "text": "The first view"}))
            d.views.forEach(lambda v: view.append(h("option", {"value": v.id, "text": v.name + " (" + v.type + ")"})))
        sel.addEventListener("change", fill)
        fill()
        def footer_4(close):
            def onclick_29():
                close()
                done("\n::flowbin-db{" + sel.value + ("|" + view.value if view.value else "") + "}\n")
            return [h("button", {"class": "btn", "text": "Cancel", "onclick": close}), h("button", {"class": "btn pri", "text": "Embed", "onclick": onclick_29})]
        UI.modal("Embed a database view", h("div", {"class": "form"}, h("p", {"class": "mtext", "text": "Show a live table, board, chart or calendar right inside the page."}), sel, view), {"footer": footer_4})
    UI.embedDialog = embed_dialog
    # ============ focus mode ============
    def focus_mode(on):
        document.body.classList.toggle("focusmode", not document.body.classList.contains("focusmode") if on == None else on)
    UI.focusMode = focus_mode
    def on_keydown(e):
        mod = e.ctrlKey or e.metaKey
        if mod and e.key == "\\":
            e.preventDefault()
            document.body.classList.toggle("sidehid")
        elif mod and e.shiftKey and e.key.toLowerCase() == "f":
            e.preventDefault()
            UI.focusMode()
    document.addEventListener("keydown", on_keydown)
    # ============ keyboard help ============
    def shortcuts_2():
        rows = [["Ctrl K", "Search and commands"], ["Ctrl E", "Edit or finish editing a page"], ["Ctrl Alt N", "New page"], ["Ctrl Shift T", "Quick add a task"], ["Ctrl B / I", "Bold or italic while writing"], ["Ctrl \\", "Show or hide the sidebar"], ["Ctrl Shift F", "Focus mode: just the page"], ["/", "Block menu while writing"], ["[[", "Link to a page (type the title in double brackets)"], ["@", "Mention a person or agent in a comment"], ["Ctrl Enter", "Send a comment"], ["?", "This list"]]
        UI.modal("Keyboard shortcuts", h("dl", {"class": "keys wide"}, rows.map(lambda [k, d]: [h("dt", {}, h("kbd", {"text": k})), h("dd", {"text": d})])))
    UI.shortcuts = shortcuts_2
    def on_keydown_2(e):
        if e.key == "?" and not e.ctrlKey and not e.metaKey and not regex(r"INPUT|TEXTAREA|SELECT", "").test(e.target.tagName or "") and not e.target.isContentEditable and not document.querySelector(".modal"):
            e.preventDefault()
            UI.shortcuts()
    document.addEventListener("keydown", on_keydown_2)
    # ============ share a page to the web (Flowbin Cloud) ============
    async def share_dialog(p):
        c = C()
        let info
        try:
            info = await c.api("/api/w/" + c.wid + "/shares")
        except Exception as e:
            return UI.toast(e.message, {"bad": True})
        cur = info.shares.find(lambda s: s.page == p.id)
        def link(tok):
            return location.origin + "/s/" + tok
        body = h("div", {"class": "form"})
        def draw(s):
            body.textContent = ""
            if s:
                body.append(h("p", {"class": "mtext", "text": "Anyone with this link can read this page (and the databases shown on it), without signing in. They cannot change anything."}), h("div", {"class": "recbox sm", "text": link(s.token)}))
            else:
                body.append(h("p", {"class": "mtext", "text": "Publish a read-only copy of this page, and the databases embedded in it, at a link anyone can open. You can stop sharing at any time."}))
        share = cur
        draw(share)
        def footer_5(close):
            btn = h("button", {"class": "btn pri"})
            def onclick_30():
                try:
                    navigator.clipboard.writeText(link(share.token))
                    UI.toast("Copied.")
                except Exception as e:
                    # fine
                    pass
            copyB = h("button", {"class": "btn", "text": "Copy link", "onclick": onclick_30})
            def paint():
                btn.textContent = "Stop sharing" if share else "Publish page"
                btn.className = "btn " + ("danger" if share else "pri")
                copyB.style.display = "" if share else "none"
            async def onclick_31():
                try:
                    if share:
                        await c.api("/api/w/" + c.wid + "/share", "POST", {"page": p.id, "on": False})
                        share = None
                    else:
                        r = await c.api("/api/w/" + c.wid + "/share", "POST", {"page": p.id, "on": True})
                        share = {"token": r.token, "page": p.id}
                    draw(share)
                    paint()
                except Exception as e:
                    UI.toast(e.message, {"bad": True})
            btn.onclick = onclick_31
            paint()
            return [copyB, btn, h("button", {"class": "btn", "text": "Close", "onclick": close})]
        m = UI.modal("Share to the web", body, {"footer": footer_5})
    UI.shareDialog = share_dialog
fn_root_rpud(window if typeof(window) != "undefined" else globalThis)
