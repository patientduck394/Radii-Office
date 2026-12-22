# radix: js
# Flowbin extras (Unlicense / CC0): page history, tags, outline, link graph, template gallery, import and export (ZIP),
# task reminders, a focus timer, keyboard help and sharing a page to the web.
def _cb5kjd_1(root):
    js("'use strict'")
    FB = root.Flowbin
    UI = FB.ui
    h = UI.h
    ico = UI.ico
    E = FB.entities
    C = lambda: FB.cloud
    # ============ page history (kept on this device) ============
    js(r"""const H = FB.hist = (() => {
        const key = () => 'flowbin_hist_' + (FB.cloud && FB.cloud.wid ? FB.cloud.wid : 'local'); let timers = {};
        const load = () => { try { return JSON.parse(localStorage.getItem(key()) || '{}'); } catch (e) { return {}; } };
        const save = (m) => { let s = JSON.stringify(m); while (s.length > 1500000) { const ids = Object.keys(m).sort((a, b) => (m[a][m[a].length - 1] || { at: 0 }).at - (m[b][m[b].length - 1] || { at: 0 }).at); if (!ids.length) break; delete m[ids[0]]; s = JSON.stringify(m); } try { localStorage.setItem(key(), s); } catch (e) { /* full */ } };
        function snap(id, force) {
            const p = FB.get(id); if (!p || p.type !== 'page') return; const m = load(); const arr = m[id] || []; const last = arr[arr.length - 1];
            if (last && last.body === p.body && last.title === p.title) return; if (!force && !p.body && !last) return;
            arr.push({ at: Date.now(), title: p.title, body: p.body || '', by: FB.actor ? FB.actor.name : (C().user ? C().user.display : 'You') });
            while (arr.length > 30) { const i = arr.findIndex((v, k) => k > 0 && k < arr.length - 8); arr.splice(i < 0 ? 1 : i, 1); }   // keep the first, the recent ones, and thin out the middle
            m[id] = arr; save(m);
        }
        function touch(id) { clearTimeout(timers[id]); timers[id] = setTimeout(() => snap(id), 20000); }
        return { snap, touch, list: (id) => (load()[id] || []).slice().reverse() };
    })();""")
    declare H
    @arrow
    def _cb5kjd_2(k, id):
        if (k == "page-edit") and id:
            H.touch(id)
    FB.subscribe(_cb5kjd_2)
    @arrow
    def _cb5kjd_3():
        try:
            const r = FB.pageRoute and FB.pageRoute()
            if r:
                H.snap(r)
        except Exception as e:
            # fine
            pass
    root.addEventListener("pagehide", _cb5kjd_3)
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
                js(r"""out.push({ t: '-', x: A[i++] });""")
            while j < pj:
                js(r"""out.push({ t: '+', x: B[j++] });""")
            out.push({"t": " ", "x": A[i]})
            i += 1
            j += 1
        while i < A.length:
            js(r"""out.push({ t: '-', x: A[i++] });""")
        while j < B.length:
            js(r"""out.push({ t: '+', x: B[j++] });""")
        return out
    def _cb5kjd_4(pageId, onRestore):
        p = FB.get(pageId)
        H.snap(pageId, True)
        versions = H.list(pageId)
        view = h("div", {"class": "diffbox"})
        cur = None
        list = h("div", {"class": "vlist"})
        @arrow
        def _cb5kjd_5(v):
            cur = v
            list.querySelectorAll(".vitem").forEach(lambda x: x.classList.toggle("on", x._v == v))
            view.textContent = ""
            d = lineDiff(v.body, FB.get(pageId).body or "")
            changes = d.filter(lambda x: x.t != " ").length
            view.append(h("p", {"class": "muted sm", "text": "Compared with now: red lines were in this version, green lines are in the page today." if changes else "This version is the same as the page today."}), h("pre", {"class": "diff"}, d.slice(0, 400).map(lambda x: h("div", {"class": "dl " + ("add" if (x.t == "+") else ("del" if (x.t == "-") else "")), "text": ("  " if (x.t == " ") else (x.t + " ")) + x.x}))))
        show = _cb5kjd_5
        if not versions.length:
            list.append(h("p", {"class": "muted sm pad", "text": "No saved versions yet. Versions are saved a little after you stop typing."}))
        for v in versions:
            const it = h("button", {"class": "vitem", "onclick": lambda: show(v)}, h("b", {"text": new Date(v.at).toLocaleString(undefined, {"month": "short", "day": "numeric", "hour": "2-digit", "minute": "2-digit"})}), h("small", {"text": (((v.by or "") + " · ") + v.body.split(regex("\\s+", "")).filter(Boolean).length) + " words"}))
            it._v = v
            list.append(it)
        @arrow
        def _cb5kjd_7(close):
            @arrow
            def _cb5kjd_8():
                if not cur:
                    return UI.toast("Pick a version first.", {"bad": True})
                H.snap(pageId, True)
                FB.updatePage(pageId, {"body": cur.body, "title": cur.title})
                UI.toast("Restored.")
                close()
                onRestore and onRestore()
            return [h("span", {"class": "muted sm grow", "text": "Versions are stored on this device only."}), h("button", {"class": "btn", "text": "Close", "onclick": close}), h("button", {"class": "btn pri", "text": "Restore this version", "onclick": _cb5kjd_8})]
        UI.modal(("Version history of \"" + p.title) + "\"", h("div", {"class": "histwrap"}, list, view), {"wide": True, "footer": _cb5kjd_7})
        if versions[0]:
            show(versions[0])
    UI.historyDialog = _cb5kjd_4
    # ============ tags and the outline ============
    def _cb5kjd_9(p):
        box = h("div", {"class": "tagbar"})
        ro = C().readOnly()
        @arrow
        def _cb5kjd_10():
            box.textContent = ""
            cur = FB.get(p.id)
            tags = (cur and cur.tags) or []
            for t in tags:
                @arrow
                def _cb5kjd_11(e):
                    e.preventDefault()
                    e.stopPropagation()
                    FB.updatePage(p.id, {"tags": tags.filter(lambda x: x != t)})
                    draw()
                box.append(h("a", {"class": "tagpill", "href": "#/tag/" + encodeURIComponent(t)}, "#" + t, None if ro else h("button", {"class": "tx", "title": "Remove tag", "aria-label": "Remove tag " + t, "onclick": _cb5kjd_11}, "×")))
            if not ro:
                @arrow
                async def _cb5kjd_12():
                    all = FB.allTags()
                    const t = await UI.ask("Add a tag", (("Tag (existing: " + all.slice(0, 6).map(lambda x: x[0]).join(", ")) + ")") if all.length else "Tag name", "", "Add")
                    name = (t or "").trim().replace(regex("^#", ""), "").toLowerCase().replace(regex("[^a-z0-9_-]+", "g"), "-")
                    if not name:
                        return
                    if not tags.includes(name):
                        FB.updatePage(p.id, {"tags": tags.concat(name)})
                    draw()
                box.append(h("button", {"class": "tagadd", "onclick": _cb5kjd_12}, ico("plus"), "" if tags.length else "Add tag"))
        draw = _cb5kjd_10
        draw()
        return box
    UI.tagBar = _cb5kjd_9
    @arrow
    def _cb5kjd_13():
        m = {}
        for p in Object.values(FB.pages()):
            if not p.trashed:
                for t in p.tags or []:
                    m[t] = (m[t] or 0) + 1
        return Object.entries(m).sort(lambda a, b: (b[1] - a[1]) or a[0].localeCompare(b[0]))
    FB.allTags = _cb5kjd_13
    def _cb5kjd_14(tag):
        el = h("div", {"class": "screen"})
        pages = Object.values(FB.pages()).filter(lambda p: (not p.trashed) and (p.tags or []).includes(tag)).sort(lambda a, b: b.updated - a.updated)
        el.append(h("div", {"class": "scrhead"}, h("div", {}, h("h1", {"text": "#" + tag}), h("p", {"class": "muted", "text": (pages.length + (" page" if (pages.length == 1) else " pages")) + " with this tag"}))))
        if not pages.length:
            el.append(h("div", {"class": "empty"}, h("img", {"class": "bunmark", "src": "brand/assets/bun-orange.svg", "width": 84, "height": 69, "alt": "Bun"}), h("p", {"text": "No pages have this tag."})))
        else:
            el.append(h("div", {"class": "ftable"}, pages.map(lambda p: h("div", {"class": "frow"}, h("a", {"class": "fname", "href": "#/p/" + p.id}, UI.pageIcon(p), h("span", {"text": p.title})), h("span", {"class": "muted sm", "text": p.type}), h("span", {"class": "muted sm", "text": UI.ago(p.updated)}), h("span"), h("span"), h("span")))))
        return el
    UI.tagView = _cb5kjd_14
    def _cb5kjd_15(p, bodyEl):
        heads = []
        @arrow
        def _cb5kjd_16(l):
            m = regex("^(#{1,6})\\s+(.*)$", "").exec(l)
            if m:
                heads.push({"lvl": m[1].length, "text": m[2].replace(regex("[*_`=]", "g"), "").trim()})
        (p.body or "").split("\n").forEach(_cb5kjd_16)
        box = h("nav", {"class": "outline", "aria-label": "Outline"}, h("b", {"text": "Outline"}))
        if not heads.length:
            box.append(h("p", {"class": "muted sm", "text": "Add headings with # to build an outline."}))
        @arrow
        def _cb5kjd_18(hd):
            @arrow
            def _cb5kjd_19():
                els = [*bodyEl.querySelectorAll("h1, h2, h3, h4, h5, h6")]
                t = els.find(lambda e: e.textContent.replace(regex("[*_`=]", "g"), "").trim().startsWith(hd.text.slice(0, 30)))
                if t:
                    t.scrollIntoView({"behavior": "smooth", "block": "start"})
            return box.append(h("button", {"class": "olitem l" + hd.lvl, "onclick": _cb5kjd_19}, hd.text))
        heads.forEach(_cb5kjd_18)
        return box
    UI.outline = _cb5kjd_15
    @arrow
    def _cb5kjd_20(p):
        words = (p.body or "").replace(regex("[#*_`=>|\\-]", "g"), " ").split(regex("\\s+", "")).filter(Boolean).length
        return {"words": words, "minutes": Math.max(1, Math.round(words / 220))}
    FB.pageStats = _cb5kjd_20
    # extra items for a page's "..." menu
    def _cb5kjd_21(p, redraw):
        v = p.view or {}
        @arrow
        def _cb5kjd_22(patch):
            FB.updatePage(p.id, {"view": Object.assign({}, p.view or {}, patch)})
            redraw()
        setView = _cb5kjd_22
        ro = C().readOnly()
        items = []
        if not ro:
            items.push({"sep": True}, {"label": "Change cover" if p.cover else "Add cover", "icon": "image", "onclick": lambda: UI.coverDialog(p, redraw)}, {"label": "Move to...", "icon": "folder", "onclick": lambda: UI.moveDialog(p)}, {"label": "Save as template", "icon": "layout-grid", "onclick": lambda: FB.saveAsTemplate(p)})
        if p.type == "page":
            items.push({"label": "Hide outline" if v.outline else "Show outline", "icon": "list", "onclick": lambda: setView({"outline": not v.outline})}, {"label": "Normal width" if v.wide else "Full width", "icon": "expand", "onclick": lambda: setView({"wide": not v.wide})}, {"label": ("Font: " + ("Serif" if (v.font == "serif") else ("Mono" if (v.font == "mono") else "Sans"))) + " (change)", "icon": "type", "onclick": lambda: setView({"font": "mono" if (v.font == "serif") else ("" if (v.font == "mono") else "serif")})})
            if not ro:
                @arrow
                def _cb5kjd_23():
                    FB.updatePage(p.id, {"locked": not p.locked})
                    redraw()
                items.push({"label": "Unlock page" if p.locked else "Lock page", "icon": "lock", "onclick": _cb5kjd_23})
            items.push({"label": "Version history", "icon": "clock", "onclick": lambda: UI.historyDialog(p.id, redraw)})
        if p.type == "page":
            @arrow
            def _cb5kjd_24():
                try:
                    navigator.clipboard.writeText((("# " + p.title) + "\n\n") + (p.body or ""))
                    UI.toast("Copied the page as Markdown.")
                except Exception as e:
                    UI.toast("Could not copy.", {"bad": True})
            items.push({"label": "Present as slides", "icon": "play", "onclick": lambda: UI.present(p)}, {"label": "Copy as Markdown", "icon": "copy", "onclick": _cb5kjd_24})
        items.push({"label": "Print or save as PDF", "icon": "download", "onclick": lambda: root.print()})
        if ((C().mode == "cloud") and (not ro)) and (p.type == "page"):
            items.push({"label": "Share to the web", "icon": "globe", "onclick": lambda: UI.shareDialog(p)})
        return items
    UI.extraPageMenu = _cb5kjd_21
    # ============ page covers ============
    GRADS = [["Froggy", "linear-gradient(135deg, #6fd42f 0%, #1f5d00 100%)"], ["Night", "linear-gradient(135deg, #1a1a1a 0%, #050505 100%)"], ["Mist", "linear-gradient(135deg, #f4f4f4 0%, #c4c4c4 100%)"], ["Lime glow", "radial-gradient(circle at 20% 20%, #8be84e, #0a0a0a 70%)"], ["Steel", "linear-gradient(135deg, #8c8c8c 0%, #262626 100%)"], ["Sun", "linear-gradient(135deg, #e0b340 0%, #6fd42f 100%)"]]
    FB.coverStyle = lambda c: "" if (not c) else ((("background-image:url(\"" + String(c.value).replace(regex("\"", "g"), "%22")) + "\");background-size:cover;background-position:center") if (c.kind == "image") else ("background:" + c.value))
    def _cb5kjd_25(p, redraw):
        url = h("input", {"class": "inp", "placeholder": "Paste a picture address (https://...)", "aria-label": "Picture address"})
        js(r"""const sw = h('div', { class: 'coverpick' }, GRADS.map(([n, g]) => h('button', { class: 'coversw', title: n, 'aria-label': n, style: 'background:' + g, onclick: () => { FB.updatePage(p.id, { cover: { kind: 'gradient', value: g } }); m.close(); redraw(); } })));""")
        declare sw
        @arrow
        def _cb5kjd_28(close):
            @arrow
            def _cb5kjd_29():
                FB.updatePage(p.id, {"cover": None})
                close()
                redraw()
            @arrow
            def _cb5kjd_30():
                u = url.value.trim()
                if not regex("^https:\\/\\/", "i").test(u):
                    return UI.toast("Use an https:// picture address.", {"bad": True})
                FB.updatePage(p.id, {"cover": {"kind": "image", "value": u}})
                close()
                redraw()
            return [h("button", {"class": "btn danger", "text": "Remove cover", "onclick": _cb5kjd_29}) if p.cover else None, h("span", {"class": "grow"}), h("button", {"class": "btn", "text": "Cancel", "onclick": close}), h("button", {"class": "btn pri", "text": "Use picture", "onclick": _cb5kjd_30})]
        m = UI.modal("Page cover", h("div", {"class": "form"}, sw, url), {"footer": _cb5kjd_28})
    UI.coverDialog = _cb5kjd_25
    # ============ move a page ============
    def _cb5kjd_31(p):
        bad = new Set([p.id].concat(FB.descendants(p.id)))
        q = h("input", {"class": "inp", "placeholder": "Search pages", "aria-label": "Search pages"})
        list = h("div", {"class": "vlist movelist"})
        m = UI.modal(("Move \"" + p.title) + "\"", h("div", {}, q, list))
        @arrow
        def _cb5kjd_32():
            list.textContent = ""
            s = q.value.trim().toLowerCase()
            items = [{"id": None, "title": "Top level", "type": "root"}].concat(Object.values(FB.pages()).filter(lambda x: (((not x.trashed) and (not bad.has(x.id))) and (x.type == "page")) and ((not s) or x.title.toLowerCase().includes(s))).slice(0, 80))
            @arrow
            def _cb5kjd_34(x):
                @arrow
                def _cb5kjd_35():
                    try:
                        FB.movePage(p.id, x.id)
                        UI.toast("Moved.")
                        m.close()
                    except Exception as e:
                        UI.toast(e.message, {"bad": True})
                return list.append(h("button", {"class": "vitem", "onclick": _cb5kjd_35}, h("b", {"text": x.title}), h("small", {"text": FB.pathOf(x.id).map(lambda y: y.title).join(" / ") if x.id else "No parent"})))
            items.forEach(_cb5kjd_34)
        draw = _cb5kjd_32
        q.addEventListener("input", draw)
        draw()
    UI.moveDialog = _cb5kjd_31
    # ============ your own templates ============
    FB.customTemplates = lambda: FB.ws().settings.templates or []
    async def _cb5kjd_36(p):
        name = await UI.ask("Save as template", "Template name", p.title, "Save")
        if (not name) or (not name.trim()):
            return
        t = {"id": FB.uid("t"), "name": name.trim().slice(0, 60), "type": p.type, "icon": p.icon or "", "created": Date.now()}
        if p.type == "page":
            t.body = p.body or ""
        else:
            t.props = p.props.filter(lambda x: (x.type != "relation") and (x.type != "rollup")).map(lambda x: {"name": x.name, "type": x.type, "options": x.options, "expr": x.expr})
            t.rows = p.rows.slice(0, 20).map(lambda r: Object.fromEntries(p.props.filter(lambda x: not ["formula", "rollup", "relation"].includes(x.type)).map(lambda x: [x.name, r.cells[x.id]])))
            t.views = p.views.map(lambda v: {"name": v.name, "type": v.type})
        FB.ws().settings.templates = FB.customTemplates().concat(t)
        FB.changed("settings")
        UI.toast("Saved. Find it under My templates.")
    FB.saveAsTemplate = _cb5kjd_36
    @arrow
    def _cb5kjd_37(t, parent):
        if t.type == "page":
            return FB.createPage({"parent": parent, "title": t.name, "icon": t.icon, "body": t.body})
        props = (t.props or []).filter(lambda x, i: (i > 0) or (x.type != "title"))
        first = (t.props or [])[0]
        d = FB.createDatabase({"parent": parent, "title": t.name, "icon": t.icon, "properties": [{"name": first.name if first else "Name", "type": "title"}].concat(props), "rows": t.rows or []})
        have = new Set(d.views.map(lambda v: v.type))
        for v in t.views or []:
            if (not have.has(v.type)) and ["list", "gallery", "chart"].includes(v.type):
                d.views.push({"id": FB.uid("v"), "name": v.name, "type": v.type, "sorts": [], "filters": []})
        return d
    FB.makeFromCustom = _cb5kjd_37
    # ============ the link graph ============
    def _cb5kjd_38():
        el = h("div", {"class": "screen graph"})
        cv = h("canvas", {"class": "gcanvas", "role": "img", "aria-label": "Graph of your pages and how they link"})
        el.append(h("div", {"class": "scrhead"}, h("div", {}, h("h1", {"text": "Graph"}), h("p", {"class": "muted", "text": "Your pages and how they connect through links, sub-pages and embedded databases. Drag to move things, scroll to zoom, click a page to open it."}))), h("div", {"class": "gwrap"}, cv))
        pages = Object.values(FB.pages()).filter(lambda p: not p.trashed)
        idx = new Map(pages.map(lambda p, i: [p.id, i]))
        byTitle = new Map(pages.map(lambda p: [p.title.toLowerCase(), p.id]))
        edges = []
        for p in pages:
            if p.parent and idx.has(p.parent):
                edges.push([idx.get(p.id), idx.get(p.parent), "p"])
            for m in (p.body or "").matchAll(regex("\\[\\[([^\\]\\n]+)\\]\\]", "g")):
                const t = byTitle.get(m[1].trim().toLowerCase())
                if t and (t != p.id):
                    edges.push([idx.get(p.id), idx.get(t), "l"])
            for m in (p.body or "").matchAll(regex("::flowbin-db\\{([^}|]+)", "g")):
                if idx.has(m[1].trim()):
                    edges.push([idx.get(p.id), idx.get(m[1].trim()), "e"])
        deg = new Array(pages.length).fill(0)
        js(r"""edges.forEach(([a, b]) => { deg[a]++; deg[b]++; });""")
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
        @arrow
        def _cb5kjd_39():
            r = cv.parentElement.getBoundingClientRect()
            dpr = root.devicePixelRatio or 1
            W = Math.max(300, r.width)
            H = Math.max(360, Math.min(640, innerHeight - 220))
            cv.width = W * dpr
            cv.height = H * dpr
            cv.style.width = W + "px"
            cv.style.height = H + "px"
            cv.getContext("2d").setTransform(dpr, 0, 0, dpr, 0, 0)
        fit = _cb5kjd_39
        css = lambda n: getComputedStyle(document.documentElement).getPropertyValue(n).trim()
        @arrow
        def _cb5kjd_40():
            k = Math.max(0.02, 1 - (ticks / 400))
            cfor let i = 0; i < nodes.length; i += 1:
                const a = nodes[i]
                cfor let j = i + 1; j < nodes.length; j += 1:
                    const b = nodes[j]
                    let dx = a.x - b.x
                    let dy = a.y - b.y
                    let d2 = ((dx * dx) + (dy * dy)) + 0.01
                    if d2 > 90000:
                        continue
                    const f = 1800 / d2
                    const d = Math.sqrt(d2)
                    dx /= d
                    dy /= d
                    a.vx += (dx * f) * k
                    a.vy += (dy * f) * k
                    b.vx -= (dx * f) * k
                    b.vy -= (dy * f) * k
                a.vx -= a.x * 0.004
                a.vy -= a.y * 0.004
            for i, j in edges:
                const a = nodes[i]
                const b = nodes[j]
                const dx = b.x - a.x
                const dy = b.y - a.y
                const d = Math.sqrt((dx * dx) + (dy * dy)) + 0.01
                const f = ((d - 90) * 0.02) * k
                a.vx += (dx / d) * f
                a.vy += (dy / d) * f
                b.vx -= (dx / d) * f
                b.vy -= (dy / d) * f
            @arrow
            def _cb5kjd_41(n, i):
                if i == drag:
                    n.vx = n.vy = 0
                    return
                n.vx *= 0.8
                n.vy *= 0.8
                n.x += n.vx
                n.y += n.vy
            nodes.forEach(_cb5kjd_41)
            ticks += 1
        step = _cb5kjd_40
        @arrow
        def _cb5kjd_42():
            g = cv.getContext("2d")
            g.clearRect(0, 0, W, H)
            g.save()
            g.translate((W / 2) + ox, (H / 2) + oy)
            g.scale(scale, scale)
            accent = css("--accent") or "#6fd42f"
            text = css("--text") or "#fff"
            muted = css("--muted") or "#888"
            line = css("--line") or "#333"
            for i, j, t in edges:
                const a = nodes[i]
                const b = nodes[j]
                g.strokeStyle = accent if ((hover >= 0) and ((i == hover) or (j == hover))) else line
                g.lineWidth = (2 if ((hover >= 0) and ((i == hover) or (j == hover))) else 1) / scale
                g.setLineDash([4 / scale, 4 / scale] if (t == "e") else [])
                g.beginPath()
                g.moveTo(a.x, a.y)
                g.lineTo(b.x, b.y)
                g.stroke()
            g.setLineDash([])
            @arrow
            def _cb5kjd_43(n, i):
                g.beginPath()
                g.arc(n.x, n.y, n.r, 0, 7)
                g.fillStyle = accent if (n.p.type == "database") else ("#e0b340" if n.p.favorite else text)
                js(r"""g.globalAlpha = hover >= 0 && i !== hover && !edges.some(([a, b]) => (a === hover && b === i) || (b === hover && a === i)) ? 0.35 : 1;""")
                g.fill()
                g.globalAlpha = 1
            nodes.forEach(_cb5kjd_43)
            g.font = ((12 / Math.max(.6, scale)) + "px ") + getComputedStyle(document.body).fontFamily
            g.textAlign = "center"
            @arrow
            def _cb5kjd_44(n, i):
                if ((scale < 0.5) and (i != hover)) and (deg[i] < 3):
                    return
                g.fillStyle = accent if (i == hover) else muted
                g.fillText(n.p.title.slice(0, 26), n.x, (n.y + n.r) + (14 / scale))
            nodes.forEach(_cb5kjd_44)
            g.restore()
        draw = _cb5kjd_42
        @arrow
        def _cb5kjd_45():
            if not el.isConnected:
                return
            if (ticks < 600) or (drag >= 0):
                step()
            draw()
            raf = requestAnimationFrame(loop)
        loop = _cb5kjd_45
        @arrow
        def _cb5kjd_46(e):
            r = cv.getBoundingClientRect()
            return [(((e.clientX - r.left) - (W / 2)) - ox) / scale, (((e.clientY - r.top) - (H / 2)) - oy) / scale]
        pos = _cb5kjd_46
        @arrow
        def _cb5kjd_47(e):
            x, y = pos(e)
            cfor let i = nodes.length - 1; i >= 0; i -= 1:
                const n = nodes[i]
                if (((n.x - x) ** 2) + ((n.y - y) ** 2)) <= ((n.r + 4) ** 2):
                    return i
            return -1
        at = _cb5kjd_47
        downAt = None
        @arrow
        def _cb5kjd_48(e):
            cv.setPointerCapture(e.pointerId)
            downAt = [e.clientX, e.clientY]
            i = at(e)
            if i >= 0:
                drag = i
                ticks = Math.min(ticks, 300)
            else:
                pan = [e.clientX - ox, e.clientY - oy]
        cv.addEventListener("pointerdown", _cb5kjd_48)
        @arrow
        def _cb5kjd_49(e):
            if drag >= 0:
                const [x, y] = pos(e)
                nodes[drag].x = x
                nodes[drag].y = y
            elif pan:
                ox = e.clientX - pan[0]
                oy = e.clientY - pan[1]
            else:
                hover = at(e)
                cv.style.cursor = "pointer" if (hover >= 0) else "grab"
        cv.addEventListener("pointermove", _cb5kjd_49)
        @arrow
        def _cb5kjd_50(e):
            click = (downAt and (Math.abs(e.clientX - downAt[0]) < 4)) and (Math.abs(e.clientY - downAt[1]) < 4)
            if click and (drag >= 0):
                UI.go("#/p/" + nodes[drag].p.id)
            drag = -1
            pan = None
        cv.addEventListener("pointerup", _cb5kjd_50)
        @arrow
        def _cb5kjd_51(e):
            e.preventDefault()
            f = 1.12 if (e.deltaY < 0) else 0.89
            scale = Math.max(0.2, Math.min(3, scale * f))
        cv.addEventListener("wheel", _cb5kjd_51, {"passive": False})
        ro = new ResizeObserver(lambda: fit())
        @arrow
        def _cb5kjd_52():
            if el.isConnected:
                ro.observe(cv.parentElement)
                fit()
                loop()
        setTimeout(_cb5kjd_52, 0)
        if not pages.length:
            el.append(h("p", {"class": "muted", "text": "No pages yet."}))
        return el
    UI.graphView = _cb5kjd_38
    # ============ templates ============
    day = lambda n: FB.parseDate((("+" if (n >= 0) else "") + n) + "d")
    T = lambda id, cat, name, icon, desc, make: {"id": id, "cat": cat, "name": name, "icon": icon, "desc": desc, "make": make}
    @arrow
    def _cb5kjd_53(par):
        d = FB.createDatabase({"parent": par, "title": "OKRs", "icon": "flag", "properties": [{"name": "Objective", "type": "title"}, {"name": "Status", "type": "status", "options": [{"name": "Not started", "color": "gray"}, {"name": "On track", "color": "green"}, {"name": "At risk", "color": "orange"}, {"name": "Done", "color": "blue"}]}, {"name": "Key result", "type": "text"}, {"name": "Target", "type": "number"}, {"name": "Current", "type": "number"}, {"name": "Progress", "type": "formula", "expr": "if({Target} == 0, \"\", round({Current} / {Target} * 100) + \"%\")"}, {"name": "Owner", "type": "text"}], "rows": [{"Objective": "Grow active teams", "Key result": "Weekly active teams", "Target": 200, "Current": 120, "Status": "On track"}, {"Objective": "Improve onboarding", "Key result": "Day-7 retention %", "Target": 60, "Current": 41, "Status": "At risk"}]})
        return d
    more = [T("prd", "Product", "Product requirements", "target", "Problem, goals, scope, user stories and launch checklist", lambda par: FB.createPage({"parent": par, "title": "PRD: New feature", "icon": "target", "body": "::banner Product requirements | Draft | blue\n\n## Problem\n\nWho has it, how often, and what does it cost them?\n\n## Goals and success metrics\n\n- Goal: \n- Metric: \n\n## Scope\n\n::columns 2\n**In scope**\n- \n|||\n**Out of scope**\n- \n::end\n\n## User stories\n\n- As a ..., I want ..., so that ...\n\n## Launch checklist\n\n- [ ] Design reviewed\n- [ ] Engineering estimate\n- [ ] Docs and support ready\n- [ ] Announcement written\n"})), T("okr", "Product", "OKRs", "flag", "Objectives with key results and progress", _cb5kjd_53), T("sprint", "Product", "Sprint board", "kanban", "A kanban board with assignees and story points", lambda par: FB.createDatabase({"parent": par, "title": "Sprint board", "icon": "kanban", "properties": [{"name": "Task", "type": "title"}, {"name": "Status", "type": "status", "options": [{"name": "Backlog", "color": "gray"}, {"name": "In progress", "color": "blue"}, {"name": "In review", "color": "orange"}, {"name": "Done", "color": "green"}]}, {"name": "Assignee", "type": "select"}, {"name": "Points", "type": "number"}, {"name": "Due", "type": "date"}], "rows": [{"Task": "Set up project", "Status": "Done", "Points": 2, "Due": day(-2)}, {"Task": "Build the first screen", "Status": "In progress", "Points": 5, "Due": day(3)}, {"Task": "Write tests", "Status": "Backlog", "Points": 3, "Due": day(6)}]})), T("bugs", "Product", "Bug tracker", "alert-triangle", "Severity, status and reproduction notes", lambda par: FB.createDatabase({"parent": par, "title": "Bug tracker", "icon": "alert-triangle", "properties": [{"name": "Bug", "type": "title"}, {"name": "Status", "type": "status", "options": [{"name": "Open", "color": "red"}, {"name": "Investigating", "color": "orange"}, {"name": "Fixed", "color": "green"}, {"name": "Won't fix", "color": "gray"}]}, {"name": "Severity", "type": "select", "options": [{"name": "Critical", "color": "red"}, {"name": "High", "color": "orange"}, {"name": "Medium", "color": "blue"}, {"name": "Low", "color": "gray"}]}, {"name": "Reported", "type": "date"}, {"name": "Assignee", "type": "select"}], "rows": [{"Bug": "Login fails on Safari", "Status": "Investigating", "Severity": "High", "Reported": day(-1)}]})), T("roadmap", "Product", "Roadmap", "rocket", "A timeline of initiatives", lambda par: FB.createDatabase({"parent": par, "title": "Roadmap", "icon": "rocket", "properties": [{"name": "Initiative", "type": "title"}, {"name": "Status", "type": "status"}, {"name": "Start", "type": "date"}, {"name": "End", "type": "date"}, {"name": "Owner", "type": "text"}], "rows": [{"Initiative": "Beta launch", "Status": "Doing", "Start": day(0), "End": day(14)}, {"Initiative": "Public launch", "Status": "To do", "Start": day(15), "End": day(30)}]})), T("content", "Marketing", "Content calendar", "calendar-days", "Posts by channel and publish date", lambda par: FB.createDatabase({"parent": par, "title": "Content calendar", "icon": "calendar-days", "properties": [{"name": "Post", "type": "title"}, {"name": "Status", "type": "status", "options": [{"name": "Idea", "color": "gray"}, {"name": "Drafting", "color": "blue"}, {"name": "Scheduled", "color": "orange"}, {"name": "Published", "color": "green"}]}, {"name": "Channel", "type": "multi", "options": ["Blog", "Newsletter", "Social"]}, {"name": "Publish", "type": "date"}], "rows": [{"Post": "Launch announcement", "Status": "Drafting", "Channel": "Blog,Social", "Publish": day(5)}]})), T("crm2", "Sales", "Deal pipeline", "users", "Deals by stage with value and a weighted forecast", lambda par: FB.createDatabase({"parent": par, "title": "Deal pipeline", "icon": "users", "properties": [{"name": "Deal", "type": "title"}, {"name": "Stage", "type": "status", "options": [{"name": "Lead", "color": "gray"}, {"name": "Qualified", "color": "blue"}, {"name": "Proposal", "color": "orange"}, {"name": "Won", "color": "green"}, {"name": "Lost", "color": "red"}]}, {"name": "Value", "type": "number"}, {"name": "Probability %", "type": "number"}, {"name": "Weighted", "type": "formula", "expr": "{Value} * {Probability %} / 100"}, {"name": "Close date", "type": "date"}], "rows": [{"Deal": "Acme renewal", "Stage": "Proposal", "Value": 12000, "Probability %": 60, "Close date": day(20)}, {"Deal": "Globex pilot", "Stage": "Qualified", "Value": 5000, "Probability %": 30, "Close date": day(40)}]})), T("oneone", "Team", "1:1 notes", "users", "Agenda, feedback, goals and follow-ups", lambda par: FB.createPage({"parent": par, "title": "1:1: " + FB.today(), "icon": "users", "body": "## Check-in\n\nHow are things going?\n\n## Agenda\n\n- \n\n## Feedback\n\n- Going well: \n- To improve: \n\n## Goals\n\n- \n\n## Follow-ups\n\n- [ ] \n"})), T("retro", "Team", "Retrospective", "history", "What went well, what did not, what to try", lambda par: FB.createPage({"parent": par, "title": "Retro: " + FB.today(), "icon": "history", "body": "::columns 3\n::tip Went well\n- \n::end\n|||\n::warning Did not go well\n- \n::end\n|||\n::info Try next\n- \n::end\n::end\n\n## Actions\n\n- [ ] \n"})), T("decisions", "Team", "Decision log", "check", "Decisions, context and owners", lambda par: FB.createDatabase({"parent": par, "title": "Decision log", "icon": "check", "properties": [{"name": "Decision", "type": "title"}, {"name": "Status", "type": "status", "options": [{"name": "Proposed", "color": "gray"}, {"name": "Accepted", "color": "green"}, {"name": "Rejected", "color": "red"}]}, {"name": "Decided", "type": "date"}, {"name": "Owner", "type": "text"}, {"name": "Why", "type": "text"}]})), T("onboard", "Team", "Onboarding plan", "graduation-cap", "A first-30-days checklist for a new hire", lambda par: FB.createPage({"parent": par, "title": "Onboarding plan", "icon": "graduation-cap", "body": "## Week 1\n\n- [ ] Accounts and equipment\n- [ ] Meet the team\n- [ ] Read the handbook\n\n## Weeks 2 and 3\n\n- [ ] First small project\n- [ ] Shadow a customer call\n\n## Week 4\n\n- [ ] Feedback conversation\n- [ ] Set goals for the quarter\n"})), T("study", "Personal", "Study notes", "book-open", "Cornell-style notes with cues and a summary", lambda par: FB.createPage({"parent": par, "title": "Study notes", "icon": "book-open", "body": "## Topic\n\n::columns 2\n**Cues**\n- \n|||\n**Notes**\n- \n::end\n\n## Summary\n\n"})), T("travel", "Personal", "Trip planner", "globe", "Itinerary, packing list and budget", lambda par: FB.createPage({"parent": par, "title": "Trip plan", "icon": "globe", "body": "## Itinerary\n\n::agenda\n- 09:00 Depart (60 min)\n::end\n\n## Packing\n\n- [ ] Passport\n- [ ] Chargers\n\n## Budget\n\n| Item | Cost |\n|---|---|\n| Flights |  |\n| Hotel |  |\n"})), T("finance", "Personal", "Expense tracker", "shopping-cart", "Expenses by category with a running total", lambda par: FB.createDatabase({"parent": par, "title": "Expenses", "icon": "shopping-cart", "properties": [{"name": "Expense", "type": "title"}, {"name": "Amount", "type": "number"}, {"name": "Category", "type": "select", "options": ["Food", "Transport", "Home", "Fun", "Other"]}, {"name": "Date", "type": "date"}], "rows": [{"Expense": "Groceries", "Amount": 54.2, "Category": "Food", "Date": day(0)}]}))]
    FB.TEMPLATES = FB.TEMPLATES.map(lambda t: Object.assign({"cat": "Basics"}, t)).concat(more)
    def _cb5kjd_54(parent):
        q = ""
        cat = "All"
        mine = lambda: FB.customTemplates().map(lambda t: {"id": t.id, "cat": "My templates", "name": t.name, "icon": "table" if (t.type == "database") else "file", "desc": "Your database template" if (t.type == "database") else "Your page template", "make": lambda par: FB.makeFromCustom(t, par), "custom": t})
        all = lambda: FB.TEMPLATES.concat(mine())
        cats = lambda: ["All"].concat([*new Set(all().map(lambda t: t.cat))])
        grid = h("div", {"class": "tgrid"})
        search = h("input", {"class": "inp", "placeholder": "Search templates", "aria-label": "Search templates"})
        m = UI.modal("Start from a template", h("div", {}, search, h("div", {"class": "tcats"}), grid), {"wide": True})
        @arrow
        def _cb5kjd_55():
            cc = m.box.querySelector(".tcats")
            cc.textContent = ""
            @arrow
            def _cb5kjd_57(c):
                @arrow
                def _cb5kjd_58():
                    cat = c
                    draw()
                return cc.append(h("button", {"class": "vtab" + (" on" if (c == cat) else ""), "onclick": _cb5kjd_58, "text": c}))
            cats().forEach(_cb5kjd_57)
            grid.textContent = ""
            @arrow
            def _cb5kjd_61(t):
                @arrow
                def _cb5kjd_62():
                    m.close()
                    p = t.make(parent or None)
                    if p.type == "page":
                        FB.setEditing(p.id, True)
                    UI.go("#/p/" + p.id)
                @arrow
                def _cb5kjd_63(e):
                    e.stopPropagation()
                    FB.ws().settings.templates = FB.customTemplates().filter(lambda x: x.id != t.custom.id)
                    FB.changed("settings")
                    draw()
                return grid.append(h("button", {"class": "tcard2", "onclick": _cb5kjd_62}, h("span", {"class": "ti"}, ico(t.icon)), h("b", {"text": t.name}), h("small", {"text": t.desc}), h("span", {"class": "tdel", "title": "Delete this template", "onclick": _cb5kjd_63}, ico("trash")) if t.custom else None))
            all().filter(lambda t: ((cat == "All") or (t.cat == cat)) and ((not q) or ((t.name + " ") + t.desc).toLowerCase().includes(q))).forEach(_cb5kjd_61)
        draw = _cb5kjd_55
        @arrow
        def _cb5kjd_64():
            q = search.value.trim().toLowerCase()
            draw()
        search.addEventListener("input", _cb5kjd_64)
        draw()
    UI.templateGallery = _cb5kjd_54
    # ============ import and export ============
    @arrow
    def _cb5kjd_65():
        t = new Uint32Array(256)
        cfor let n = 0; n < 256; n += 1:
            let c = n
            cfor let k = 0; k < 8; k += 1:
                js(r"""c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1;""")
            js(r"""t[n] = c >>> 0;""")
        return t
    crcT = _cb5kjd_65()
    @arrow
    def _cb5kjd_66(b):
        c = 0xffffffff
        cfor let i = 0; i < b.length; i += 1:
            js(r"""c = crcT[(c ^ b[i]) & 255] ^ (c >>> 8);""")
        js(r"""return (c ^ 0xffffffff) >>> 0;""")
    crc32 = _cb5kjd_66
    def _cb5kjd_67(files):
        # files: [{ name, text }] -> Blob (a plain ZIP without compression)
        enc = new TextEncoder()
        parts = []
        central = []
        offset = 0
        dt = new Date()
        time = ((dt.getHours() << 11) | (dt.getMinutes() << 5)) | (dt.getSeconds() >> 1)
        date = (((dt.getFullYear() - 1980) << 9) | ((dt.getMonth() + 1) << 5)) | dt.getDate()
        for f in files:
            const name = enc.encode(f.name)
            const data = enc.encode(f.text)
            const crc = crc32(data)
            const lh = new DataView(new ArrayBuffer(30))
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
            const ch = new DataView(new ArrayBuffer(46))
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
            offset += (30 + name.length) + data.length
        csize = 0
        for c in central:
            csize += c.byteLength
        end = new DataView(new ArrayBuffer(22))
        end.setUint32(0, 0x06054b50, True)
        end.setUint16(8, files.length, True)
        end.setUint16(10, files.length, True)
        end.setUint32(12, csize, True)
        end.setUint32(16, offset, True)
        return new Blob(parts.concat(central, [end.buffer]), {"type": "application/zip"})
    FB.zip = _cb5kjd_67
    def _cb5kjd_68():
        safe = lambda s: String(s or "Untitled").replace(regex("[\\\\/:*?\"<>|]+", "g"), "-").trim().slice(0, 80) or "Untitled"
        pages = Object.values(FB.pages()).filter(lambda p: not p.trashed)
        pathOf = lambda p: FB.pathOf(p.id).map(lambda x: safe(x.title))
        files = []
        files.push({"name": "README.md", "text": ("# Flowbin export\n\nExported " + new Date().toLocaleString()) + ".\n\n- Pages are `.kd` files (Keydown text), in folders that follow your page tree.\n- Databases are `.csv` files.\n- `Files/` holds the files from the Files area.\n- `workspace.flowbin` is the full backup that Flowbin can import again.\n"})
        seen = new Set()
        for p in pages:
            const parts = pathOf(p)
            let name = parts.join("/")
            const hasKids = pages.some(lambda x: x.parent == p.id)
            const ext = ".csv" if (p.type == "database") else ".kd"
            let full = (((name + "/") + safe(p.title)) + ext) if hasKids else (name + ext)
            while seen.has(full):
                full = full.replace(regex("(\\.\\w+)$", ""), "-2$1")
            seen.add(full)
            files.push({"name": "Pages/" + full, "text": FB.toCSV(p) if (p.type == "database") else (((("# " + p.title) + "\n\n") + (p.body or "")) + "\n")})
        for f in FB.listFiles():
            files.push({"name": "Files/" + f.name, "text": f.content})
        files.push({"name": "workspace.flowbin", "text": FB.exportWorkspace()})
        blob = FB.zip(files)
        a = h("a", {"href": URL.createObjectURL(blob), "download": ("flowbin-export-" + FB.today()) + ".zip"})
        document.body.append(a)
        a.click()
        @arrow
        def _cb5kjd_69():
            URL.revokeObjectURL(a.href)
            a.remove()
        setTimeout(_cb5kjd_69, 800)
        UI.toast(((("Exported " + pages.length) + " pages and ") + FB.listFiles().length) + " files.")
    UI.exportZip = _cb5kjd_68
    # turns files from your computer into pages (md, kd, txt, html), databases (csv) or a workspace (flowbin)
    @arrow
    def _cb5kjd_70(html):
        d = new DOMParser().parseFromString(html, "text/html")
        out = []
        @arrow
        def _cb5kjd_71(n):
            for c in n.childNodes:
                if c.nodeType == 3:
                    out.push(c.textContent.replace(regex("\\s+", "g"), " "))
                    continue
                if c.nodeType != 1:
                    continue
                const t = c.tagName.toLowerCase()
                if ["script", "style", "noscript"].includes(t):
                    continue
                if regex("^h[1-6]$", "").test(t):
                    out.push(("\n\n" + "#".repeat(+t[1])) + " ")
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
                    out.push(("](" + (c.getAttribute("href") or "")) + ")")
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
        walk = _cb5kjd_71
        walk(d.body)
        return out.join("").replace(regex("\\n{3,}", "g"), "\n\n").trim()
    htmlToText = _cb5kjd_70
    async def _cb5kjd_72(fileList, parent):
        pages = 0
        dbs = 0
        last = None
        for f in fileList:
            try:
                const name = f.name
                const ext = FB.extOf(name)
                const base = name.replace(regex("\\.[^.]+$", ""), "")
                const text = await f.text()
                if ext == "flowbin":
                    FB.importWorkspace(text, True)
                    UI.toast("Imported the workspace.")
                    continue
                if ext == "csv":
                    last = FB.fromCSV(base, text, parent or None)
                    dbs += 1
                elif (ext == "html") or (ext == "htm"):
                    last = FB.createPage({"title": base, "body": htmlToText(text), "parent": parent or None})
                    pages += 1
                elif ["md", "kd", "txt", "markdown"].includes(ext):
                    let body = text
                    let title = base
                    const m = regex("^#\\s+(.+)\\n+", "").exec(body)
                    if m and (ext != "txt"):
                        title = m[1].trim()
                        body = body.slice(m[0].length)
                    last = FB.createPage({"title": title, "body": body, "parent": parent or None})
                    pages += 1
                else:
                    FB.writeFile(name, text)
                    UI.toast(name + " was saved in Files.")
            except Exception as e:
                UI.toast((("Could not import " + f.name) + ": ") + e.message, {"bad": True})
        if pages + dbs:
            UI.toast(((("Imported " + pages) + " pages and ") + dbs) + " databases.")
        if last:
            UI.go("#/p/" + last.id)
    UI.importFiles = _cb5kjd_72
    def _cb5kjd_73(parent):
        inp = h("input", {"type": "file", "multiple": True, "accept": ".md,.markdown,.kd,.txt,.html,.htm,.csv,.flowbin", "style": "display:none"})
        document.body.append(inp)
        @arrow
        def _cb5kjd_74():
            UI.importFiles([*inp.files], parent)
            inp.remove()
        inp.addEventListener("change", _cb5kjd_74)
        inp.click()
    UI.importDialog = _cb5kjd_73
    # drop files anywhere on the page to import them
    @arrow
    def _cb5kjd_75(e):
        if e.dataTransfer and [*(e.dataTransfer.types or [])].includes("Files"):
            e.preventDefault()
    document.addEventListener("dragover", _cb5kjd_75)
    @arrow
    def _cb5kjd_76(e):
        if ((e.dataTransfer and e.dataTransfer.files) and e.dataTransfer.files.length) and (not (e.target.closest and e.target.closest(".modal"))):
            e.preventDefault()
            UI.importFiles([*e.dataTransfer.files], None)
    document.addEventListener("drop", _cb5kjd_76)
    # ============ reminders for tasks ============
    js(r"""const R = FB.reminders = {
        start() {
            const check = () => {
                try {
                    const db = FB.ws() && Object.values(FB.pages()).find((p) => p.kind === 'tasks' && !p.trashed); if (!db) return; const now = new Date(); if (now.getHours() < 9) return;
                    const st = FB.propBy(db, 'Status'), due = FB.propBy(db, 'Due'); if (!st || !due) return; const t = FB.today(); const key = 'flowbin_remind_' + t; let done = []; try { done = JSON.parse(localStorage.getItem(key) || '[]'); } catch (e) { /* fresh */ }
                    const due0 = db.rows.filter((r) => r.cells[st.id] !== 'Done' && r.cells[due.id] && r.cells[due.id] <= t && !done.includes(r.id)); if (!due0.length) return;
                    due0.forEach((r) => done.push(r.id)); localStorage.setItem(key, JSON.stringify(done)); for (const k of Object.keys(localStorage)) if (/^flowbin_remind_/.test(k) && k !== key) localStorage.removeItem(k);
                    const late = due0.filter((r) => r.cells[due.id] < t).length; const msg = due0.length === 1 ? 'Due today: ' + FB.rowTitle(db, due0[0]) : due0.length + ' tasks need attention' + (late ? ' (' + late + ' overdue)' : '') + '.';
                    UI.toast(msg, { ms: 7000, action: ['Open', () => UI.go('#/p/' + db.id)] }); if (root.Notification && Notification.permission === 'granted') new Notification('Flowbin tasks', { body: msg });
                } catch (e) { /* fine */ }
            };
            setTimeout(check, 4000); setInterval(check, 60000);
        },
        ask: async () => { if (!root.Notification) return UI.toast('This browser has no notifications.', { bad: true }); const r = await Notification.requestPermission(); UI.toast(r === 'granted' ? 'Notifications are on.' : 'Notifications were not allowed.', { bad: r !== 'granted' }); }
    };""")
    declare R
    # ============ focus timer ============
    def _cb5kjd_77(anchor):
        t = FB.timer
        @arrow
        def _cb5kjd_78():
            disp = h("div", {"class": "timerbig", "aria-live": "off"})
            mode = h("div", {"class": "muted sm center"})
            @arrow
            def _cb5kjd_79():
                s = Math.max(0, Math.round((FB.timer.end - Date.now()) / 1000)) if (FB.timer and FB.timer.end) else (FB.timer.left if FB.timer else (25 * 60))
                disp.textContent = (String(Math.floor(s / 60)).padStart(2, "0") + ":") + String(s % 60).padStart(2, "0")
                mode.textContent = (("Break" if (FB.timer.kind == "break") else "Focus") + ("" if FB.timer.end else " (paused)")) if FB.timer else "Ready to focus"
            upd = _cb5kjd_79
            js(r"""const body = h('div', { class: 'timerbox' }, mode, disp, h('div', { class: 'row gap center' }, [['Focus 25', 25, 'focus'], ['Break 5', 5, 'break'], ['Long 15', 15, 'break']].map(([l, m, k]) => h('button', { class: 'btn sm', onclick: () => { start(k, m * 60); upd(); } }, l)), h('button', { class: 'btn sm', onclick: () => { if (FB.timer && FB.timer.end) { FB.timer.left = Math.round((FB.timer.end - Date.now()) / 1000); FB.timer.end = 0; } else if (FB.timer) FB.timer.end = Date.now() + FB.timer.left * 1000; upd(); } }, 'Pause or resume'), h('button', { class: 'btn sm danger', onclick: () => { FB.timer = null; upd(); paintPill(); } }, 'Stop')));""")
            declare body
            m = UI.modal("Focus timer", body, {"footer": lambda close: [h("button", {"class": "btn pri", "text": "Close", "onclick": close})], "onclose": lambda: clearInterval(iv)})
            @arrow
            def _cb5kjd_80():
                if not body.isConnected:
                    clearInterval(iv)
                    return
                upd()
            iv = setInterval(_cb5kjd_80, 500)
            upd()
        open = _cb5kjd_78
        @arrow
        def _cb5kjd_81(kind, secs):
            FB.timer = {"kind": kind, "left": secs, "end": Date.now() + (secs * 1000)}
            paintPill()
        start = _cb5kjd_81
        @arrow
        def _cb5kjd_82():
            for b in document.querySelectorAll(".timerpill"):
                const s = Math.max(0, Math.round((FB.timer.end - Date.now()) / 1000)) if (FB.timer and FB.timer.end) else 0
                b.textContent = ""
                b.append(ico("clock"), h("span", {"text": ((String(Math.floor(s / 60)).padStart(2, "0") + ":") + String(s % 60).padStart(2, "0")) if FB.timer else "Focus"}))
        paintPill = _cb5kjd_82
        open()
    UI.focusTimer = _cb5kjd_77
    @arrow
    def _cb5kjd_83():
        if (FB.timer and FB.timer.end) and (Date.now() >= FB.timer.end):
            const k = FB.timer.kind
            FB.timer = None
            UI.toast("Focus session finished. Take a break." if (k == "focus") else "Break is over.", {"ms": 8000})
            if root.Notification and (Notification.permission == "granted"):
                new Notification("Flowbin", {"body": "Focus session finished." if (k == "focus") else "Break is over."})
        for b in document.querySelectorAll(".timerpill"):
            const s = Math.max(0, Math.round((FB.timer.end - Date.now()) / 1000)) if (FB.timer and FB.timer.end) else 0
            const sp = b.querySelector("span")
            if sp:
                sp.textContent = ((String(Math.floor(s / 60)).padStart(2, "0") + ":") + String(s % 60).padStart(2, "0")) if FB.timer else "Focus"
    setInterval(_cb5kjd_83, 1000)
    UI.timerPill = lambda: h("button", {"class": "syncpill timerpill", "title": "Focus timer", "onclick": lambda e: UI.focusTimer(e.currentTarget)}, ico("clock"), h("span", {"text": "Focus"}))
    # ============ present a page as slides ============
    def _cb5kjd_84(p0):
        p = FB.get(p0.id)
        text = p.body or ""
        let slides
        if regex("^\\s*---\\s*$", "m").test(text):
            slides = text.split(regex("^\\s*---\\s*$", "m"))
        else:
            slides = []
            let cur = ""
            @arrow
            def _cb5kjd_85(l):
                if regex("^##?\\s", "").test(l) and cur.trim():
                    slides.push(cur)
                    cur = ""
                cur += l + "\n"
            text.split("\n").forEach(_cb5kjd_85)
            if cur.trim():
                slides.push(cur)
        slides = slides.map(lambda s: s.trim()).filter(Boolean)
        slides.unshift((("# " + p.title) + "\n\n") + (p.tags.map(lambda t: "#" + t).join("  ") if (p.tags and p.tags.length) else ""))
        i = 0
        stage = h("div", {"class": "slidebox"})
        count = h("div", {"class": "slidecount"})
        bar = h("div", {"class": "slidebar"}, h("i"))
        @arrow
        def _cb5kjd_86():
            stage.textContent = ""
            body = h("div", {"class": "slide kdseg"})
            parts = []
            re = regex("^[ \\t]*::flowbin-db\\{([^}|]+)(?:\\|([^}]*))?\\}[ \\t]*$", "gm")
            last = 0
            let m
            src = slides[i]
            js(r"""while ((m = re.exec(src))) { if (m.index > last) parts.push({ t: src.slice(last, m.index) }); parts.push({ db: m[1].trim(), view: m[2] }); last = m.index + m[0].length; }""")
            if last < src.length:
                parts.push({"t": src.slice(last)})
            for part in parts:
                if part.t != None:
                    if not part.t.trim():
                        continue
                    const seg = h("div")
                    UI.kd(seg, part.t)
                    body.append(seg)
                elif FB.get(part.db):
                    body.append(UI.dbView(part.db, {"embedded": True, "viewId": part.view}))
            stage.append(body)
            count.textContent = ((i + 1) + " / ") + slides.length
            bar.firstChild.style.width = (((i + 1) / slides.length) * 100) + "%"
        draw = _cb5kjd_86
        @arrow
        def _cb5kjd_87(d):
            i = Math.max(0, Math.min(slides.length - 1, i + d))
            draw()
        go = _cb5kjd_87
        root2 = h("div", {"class": "pres", "role": "dialog", "aria-label": "Slides"}, bar, stage, h("button", {"class": "ibtn presx", "title": "Exit (Esc)", "aria-label": "Exit slides", "onclick": lambda: close()}, ico("x")), count, h("button", {"class": "pnav prev", "aria-label": "Previous slide", "onclick": lambda: go(-1)}, ico("arrow-left")), h("button", {"class": "pnav next", "aria-label": "Next slide", "onclick": lambda: go(1)}, ico("arrow-right")))
        @arrow
        def _cb5kjd_88(e):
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
        key = _cb5kjd_88
        @arrow
        def _cb5kjd_89():
            document.removeEventListener("keydown", key, True)
            if document.fullscreenElement:
                document.exitFullscreen()
            root2.remove()
        close = _cb5kjd_89
        document.addEventListener("keydown", key, True)
        document.body.append(root2)
        draw()
    UI.present = _cb5kjd_84
    # ============ embed one view of a database in a page ============
    def _cb5kjd_90(done):
        dbs = Object.values(FB.pages()).filter(lambda x: (x.type == "database") and (not x.trashed))
        if not dbs.length:
            return UI.toast("There are no databases yet.", {"bad": True})
        sel = h("select", {"class": "sel", "aria-label": "Database"}, dbs.map(lambda d: h("option", {"value": d.id, "text": d.title})))
        view = h("select", {"class": "sel", "aria-label": "View"})
        @arrow
        def _cb5kjd_91():
            d = FB.get(sel.value)
            view.textContent = ""
            view.append(h("option", {"value": "", "text": "The first view"}))
            d.views.forEach(lambda v: view.append(h("option", {"value": v.id, "text": ((v.name + " (") + v.type) + ")"})))
        fill = _cb5kjd_91
        sel.addEventListener("change", fill)
        fill()
        @arrow
        def _cb5kjd_93(close):
            @arrow
            def _cb5kjd_94():
                close()
                done((("\n::flowbin-db{" + sel.value) + (("|" + view.value) if view.value else "")) + "}\n")
            return [h("button", {"class": "btn", "text": "Cancel", "onclick": close}), h("button", {"class": "btn pri", "text": "Embed", "onclick": _cb5kjd_94})]
        UI.modal("Embed a database view", h("div", {"class": "form"}, h("p", {"class": "mtext", "text": "Show a live table, board, chart or calendar right inside the page."}), sel, view), {"footer": _cb5kjd_93})
    UI.embedDialog = _cb5kjd_90
    # ============ focus mode ============
    def _cb5kjd_95(on):
        document.body.classList.toggle("focusmode", (not document.body.classList.contains("focusmode")) if (on == None) else on)
    UI.focusMode = _cb5kjd_95
    @arrow
    def _cb5kjd_96(e):
        mod = e.ctrlKey or e.metaKey
        if mod and (e.key == "\\"):
            e.preventDefault()
            document.body.classList.toggle("sidehid")
        elif (mod and e.shiftKey) and (e.key.toLowerCase() == "f"):
            e.preventDefault()
            UI.focusMode()
    document.addEventListener("keydown", _cb5kjd_96)
    # ============ keyboard help ============
    def _cb5kjd_97():
        rows = [["Ctrl K", "Search and commands"], ["Ctrl E", "Edit or finish editing a page"], ["Ctrl Alt N", "New page"], ["Ctrl Shift T", "Quick add a task"], ["Ctrl B / I", "Bold or italic while writing"], ["Ctrl \\", "Show or hide the sidebar"], ["Ctrl Shift F", "Focus mode: just the page"], ["/", "Block menu while writing"], ["[[", "Link to a page (type the title in double brackets)"], ["@", "Mention a person or agent in a comment"], ["Ctrl Enter", "Send a comment"], ["?", "This list"]]
        js(r"""UI.modal('Keyboard shortcuts', h('dl', { class: 'keys wide' }, rows.map(([k, d]) => [h('dt', {}, h('kbd', { text: k })), h('dd', { text: d })])));""")
    UI.shortcuts = _cb5kjd_97
    @arrow
    def _cb5kjd_98(e):
        if (((((e.key == "?") and (not e.ctrlKey)) and (not e.metaKey)) and (not regex("INPUT|TEXTAREA|SELECT", "").test(e.target.tagName or ""))) and (not e.target.isContentEditable)) and (not document.querySelector(".modal")):
            e.preventDefault()
            UI.shortcuts()
    document.addEventListener("keydown", _cb5kjd_98)
    # ============ share a page to the web (Flowbin Cloud) ============
    async def _cb5kjd_99(p):
        c = C()
        let info
        try:
            info = await c.api(("/api/w/" + c.wid) + "/shares")
        except Exception as e:
            return UI.toast(e.message, {"bad": True})
        cur = info.shares.find(lambda s: s.page == p.id)
        link = lambda tok: (location.origin + "/s/") + tok
        body = h("div", {"class": "form"})
        @arrow
        def _cb5kjd_100(s):
            body.textContent = ""
            if s:
                body.append(h("p", {"class": "mtext", "text": "Anyone with this link can read this page (and the databases shown on it), without signing in. They cannot change anything."}), h("div", {"class": "recbox sm", "text": link(s.token)}))
            else:
                body.append(h("p", {"class": "mtext", "text": "Publish a read-only copy of this page, and the databases embedded in it, at a link anyone can open. You can stop sharing at any time."}))
        draw = _cb5kjd_100
        share = cur
        draw(share)
        @arrow
        def _cb5kjd_101(close):
            btn = h("button", {"class": "btn pri"})
            @arrow
            def _cb5kjd_102():
                try:
                    navigator.clipboard.writeText(link(share.token))
                    UI.toast("Copied.")
                except Exception as e:
                    # fine
                    pass
            copyB = h("button", {"class": "btn", "text": "Copy link", "onclick": _cb5kjd_102})
            @arrow
            def _cb5kjd_103():
                btn.textContent = "Stop sharing" if share else "Publish page"
                btn.className = "btn " + ("danger" if share else "pri")
                copyB.style.display = "" if share else "none"
            paint = _cb5kjd_103
            @arrow
            async def _cb5kjd_104():
                try:
                    if share:
                        await c.api(("/api/w/" + c.wid) + "/share", "POST", {"page": p.id, "on": False})
                        share = None
                    else:
                        const r = await c.api(("/api/w/" + c.wid) + "/share", "POST", {"page": p.id, "on": True})
                        share = {"token": r.token, "page": p.id}
                    draw(share)
                    paint()
                except Exception as e:
                    UI.toast(e.message, {"bad": True})
            btn.onclick = _cb5kjd_104
            paint()
            return [copyB, btn, h("button", {"class": "btn", "text": "Close", "onclick": close})]
        m = UI.modal("Share to the web", body, {"footer": _cb5kjd_101})
    UI.shareDialog = _cb5kjd_99
_cb5kjd_1(window if ((typeof(window)) != "undefined") else globalThis)
