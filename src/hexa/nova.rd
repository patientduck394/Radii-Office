# radix: js
# =====================================================================
# Nova: a layout for every Radii Office app (made in Writeout first)! A slim tool dock on the left, floating tool panels, a format capsule that hovers
# over the page, a jump-to-anything palette and a status pill. It is its own interface (nothing here reuses the Office
# ribbon, menus or tiles) and it shares only the commands, so every tool works the same in every layout.
#
# Look: "flat soft" buttons. A button's border is its main color and its fill is a lighter tint of that color.
# Icons: Vadivam first, then Gravity UI Icons, then Lucide (see nova-icons.js and ATTRIBUTIONS.md).
# =====================================================================
def fn_ghrh():
    use strict
    OS = window.OfficeShell
    if not OS:
        return
    ICONS = window.NovaIcons or {}
    def esc(s):
        def replace_c(c):
            return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;", "'": "&#39;"}[c]
        return String("" if s == None else s).replace(regex("[&<>\"']", "g"), replace_c)
    def el(tag, cls, html):
        e = document.createElement(tag)
        if cls:
            e.className = cls
        if html != None:
            e.innerHTML = html
        return e
    # ---------- icons ----------
    def ic(name, cls):
        d = ICONS[name]
        if not d:
            return OS.ico(name, "nv-ic" + (" " + cls if cls else ""))
        # a name Nova has no icon for: the shell's own icon
        if d[0] == "g":
            return "<svg class=\"nv-ic nv-g" + (" " + cls if cls else "") + "\" viewBox=\"0 0 16 16\" fill=\"currentColor\" aria-hidden=\"true\">" + d[1] + "</svg>"
        return "<svg class=\"nv-ic" + (" " + cls if cls else "") + "\" viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.8\" stroke-linecap=\"round\" stroke-linejoin=\"round\" aria-hidden=\"true\">" + d[1] + "</svg>"
    # ---------- the sections of the dock: one color each ----------
    # Writeout and Bitbook name their sections by what you do; every other app uses its own tab names
    SECT_ICON = {"home": "pen", "insert": "plus", "layout": "layout", "references": "book", "review": "review", "view": "eye", "help": "help", "share": "share", "skills": "sparkle", "keydown": "sparkle", "design": "palette", "transitions": "wand", "animations": "wand", "show": "play", "graph": "lines", "latex": "sigma", "calc": "grid", "boards": "grid", "data": "table", "code": "code", "tools": "gear"}
    SECT_NAME = {"home": "Write", "layout": "Page", "references": "Cite"}
    def meta(tab):
        doc = cfg and (cfg.key == "writeout" or cfg.key == "bitbook")
        nm = SECT_NAME[tab.id] if doc and SECT_NAME[tab.id] else ("Home" if tab.id == "home" and not doc else tab.label)
        return {"name": nm, "icon": "home" if not doc and tab.id == "home" else SECT_ICON[tab.id] or "sparkle", "c": "var(--nv-primary)"}
    # ---------- interface sounds (on by default, like Phosphor): small synthesized blips, no sound files. Settings > "Interface sounds" turns them off ----------
    SFX_KEY = "radii_sounds"
    SFX = {"tick": [[1400, 0, .025, "triangle", .1, 900]], "open": [[420, 0, .09, "sine", .14, 760]], "close": [[700, 0, .08, "sine", .12, 380]], "on": [[600, 0, .06, "sine", .15], [900, .06, .09, "sine", .15]], "off": [[900, 0, .06, "sine", .15], [600, .06, .09, "sine", .15]], "ok": [[660, 0, .09, "sine", .16], [990, .08, .14, "sine", .16]]}
    sfxCtx = None
    sfxLast = 0
    def sfxOn():
        try:
            return localStorage.getItem(SFX_KEY) != "0"
        except Exception as e:
            return True
    def sfxPlay(name):
        d = SFX[name]
        if not d or not sfxOn():
            return
        try:
            sfxCtx = sfxCtx or new (window.AudioContext or window.webkitAudioContext)()
            if sfxCtx.state == "suspended":
                sfxCtx.resume()
            const t0 = sfxCtx.currentTime + 0.01
            def each_n(n):
                o = sfxCtx.createOscillator()
                g = sfxCtx.createGain()
                o.type = n[3]
                o.frequency.setValueAtTime(n[0], t0 + n[1])
                if n[5]:
                    o.frequency.exponentialRampToValueAtTime(n[5], t0 + n[1] + n[2])
                g.gain.setValueAtTime(0.0001, t0 + n[1])
                g.gain.exponentialRampToValueAtTime(n[4] * 0.5, t0 + n[1] + 0.008)
                g.gain.exponentialRampToValueAtTime(0.0001, t0 + n[1] + n[2] + 0.05)
                o.connect(g)
                g.connect(sfxCtx.destination)
                o.start(t0 + n[1])
                o.stop(t0 + n[1] + n[2] + 0.08)
            d.forEach(each_n)
        except Exception as e:
            # no sound
            pass
    # the apps' older single click beep (playAeroClickSound) is replaced by these sounds, so the one Settings switch controls all of it
    def silenceOldBeep():
        try:
            def fn_2():
                pass
            window.playAeroClickSound = fn_2
        except Exception as e:
            pass
    silenceOldBeep()
    setTimeout(silenceOldBeep, 0)
    setTimeout(silenceOldBeep, 1500)
    def fn_v(v):
        try:
            localStorage.setItem(SFX_KEY, "1" if v else "0")
        except Exception as e:
            pass
        if v:
            sfxPlay("on")
    window.RadiiSfx = {"play": sfxPlay, "enabled": sfxOn, "set": fn_v}
    # every tab, dock button, menu and tool gives a soft tick; openers and closers swoosh; switches chirp
    def on_click(e):
        if not sfxOn():
            return
        t = e.target.closest and e.target.closest("button, [role=button], .os-tab, select")
        if not t or t.disabled or t.closest("#radii-calm-menu"):
            return
        now = Date.now()
        if now - sfxLast < 60:
            return
        sfxLast = now
        if t.matches(".tw-tab, .nv-d, .os-tab"):
            sfxPlay("close" if t.classList.contains("on") else "open")
        elif t.matches(".tw-morebtn, .nv-arrow, .tw-find, .tw-more"):
            sfxPlay("open")
        else:
            sfxPlay("tick")
    document.addEventListener("click", on_click, True)
    def on_change(e):
        if sfxOn() and e.target.matches and e.target.matches("input[type=checkbox]"):
            sfxPlay("on" if e.target.checked else "off")
    document.addEventListener("change", on_change, True)
    def on_keydown(e):
        if e.key == "Escape" and sfxOn() and document.querySelector("#tw-tray:not([hidden]), .nv-pop, .tw-pop"):
            sfxPlay("close")
    document.addEventListener("keydown", on_keydown, True)
    on = False
    cfg = None
    controls = []
    # every live control (capsule and the open panel), for syncing
    panelControls = []
    panelTab = None
    pinned = False
    popEl = None
    popAnchor = None
    palEl = None
    syncQueued = False
    timer = 0
    nodes = {}
    # the pieces of Nova on the page
    def keyOf(k):
        return (cfg and cfg.key or "writeout") + "_nova_" + k
    def itemLabel(it):
        return it.label() if typeof(it.label) == "function" else it.label or ""
    def flat(items, out):
        out = out or []
        def each_it(it):
            if not it:
                return
            if it.stack:
                flat(it.stack, out)
            elif it.rows:
                def each_r(r):
                    flat(r, out)
                it.rows.forEach(each_r)
            else:
                out.push(it)
        (items or []).forEach(each_it)
        return out
    def allItems():
        out = []
        def each_t(t):
            def each_g(g):
                flat(g.items, out)
            t.groups.forEach(each_g)
        cfg.tabs.forEach(each_t)
        return out
    def run(it, e):
        OS.run(it, e)
        queueSync()
    # ---------- popovers (menus, color grids) ----------
    def closePop():
        if not popEl:
            return
        p = popEl
        popEl = None
        if popAnchor:
            popAnchor.classList.remove("nv-open")
        popAnchor = None
        p.classList.add("nv-out")
        def later():
            p.remove()
        setTimeout(later, 110)
    def openPop(anchor, items, opts):
        opts = opts or {}
        if popEl and popAnchor == anchor:
            closePop()
            return
        closePop()
        if not items:
            return
        m = el("div", "nv nv-pop" + (" " + opts.cls if opts.cls else ""))
        m.setAttribute("role", "menu")
        m.style.setProperty("--nv-c", (anchor.closest("[data-nvc]").dataset.nvc if anchor and anchor.closest("[data-nvc]") else "") or opts.color or "var(--nv-primary)")
        def each_mi(mi):
            if not mi:
                return
            if mi.sep:
                m.appendChild(el("hr", "nv-pop-sep"))
                return
            if mi.header:
                m.appendChild(el("div", "nv-pop-h", esc(mi.header)))
                return
            if mi.node:
                m.appendChild(mi.node)
                return
            if mi.swatches:
                const g = el("div", "nv-sw" + (" " + mi.cls if mi.cls else ""))
                if mi.cols:
                    g.style.gridTemplateColumns = "repeat(" + mi.cols + ", 1fr)"
                def each_sw(sw):
                    const b = el("button", "nv-swb" + (" " + sw.cls if sw.cls else ""), sw.html or "")
                    b.type = "button"
                    b.title = sw.title or ""
                    if sw.color:
                        b.style.background = sw.color
                    def on_click_2(e):
                        closePop()
                        run(sw, e)
                    b.addEventListener("click", on_click_2)
                    g.appendChild(b)
                mi.swatches.forEach(each_sw)
                m.appendChild(g)
                return
            b = el("button", "nv-pi" + (" on" if mi.checked else "") + (" " + mi.cls if mi.cls else ""))
            b.type = "button"
            b.setAttribute("role", "menuitem")
            b.innerHTML = "<span class=\"nv-pi-i\">" + (ic("check") if mi.checked else (ic(mi.icon) if mi.icon else ("<i class=\"nv-dot\" style=\"background:" + esc(mi.dot) + "\"></i>" if mi.dot else ""))) + "</span>" + "<span class=\"nv-pi-l\"" + (" style=\"" + esc(mi.style) + "\"" if mi.style else "") + ">" + esc(mi.label) + ("<small>" + esc(mi.hint) + "</small>" if mi.hint else "") + "</span>" + ("<kbd>" + esc(mi.kbd) + "</kbd>" if mi.kbd else "")
            if mi.disabled:
                b.disabled = True
            def on_click_3(e):
                closePop()
                run(mi, e)
            b.addEventListener("click", on_click_3)
            m.appendChild(b)
        items.forEach(each_mi)
        document.body.appendChild(m)
        # place it beside or under the thing that opened it, inside the window
        r = anchor.getBoundingClientRect() if anchor else {"left": 100, "bottom": 100, "top": 100, "right": 100}
        mw = m.offsetWidth
        mh = m.offsetHeight
        let x
        let y
        if opts.side == "right":
            x = r.right + 8
            y = r.top
        else:
            x = r.left
            y = r.bottom + 6
        if x + mw > window.innerWidth - 8:
            x = Math.max(8, window.innerWidth - mw - 8)
        if y + mh > window.innerHeight - 8:
            y = Math.max(8, window.innerHeight - mh - 8 if opts.side == "right" else r.top - mh - 6)
        m.style.left = x + "px"
        m.style.top = y + "px"
        popEl = m
        popAnchor = anchor or None
        if anchor:
            anchor.classList.add("nv-open")
        return m
    # ---------- controls: the same commands the ribbon has, drawn the Nova way ----------
    # B / I / U / ab are drawn as icons in Nova
    GLYPH_ICON = {"B": "bold", "I": "italic", "U": "underline", "ab": "strike"}
    ICONS.underlineWavy = ["v", "<path d=\"M5 2v8.616C5 14.448 8.004 18 12 18s7-3.553 7-7.385V2M3 21.5c1.5-1.8 3-1.8 4.5 0s3 1.8 4.5 0 3-1.8 4.5 0 3 1.8 4.5 0\"/>"]
    def buildButton(it, into):
        size = "big" if it.big else ("sm" if it.sm else "ic")
        b = el("button", "nv-t nv-" + size + (" " + it.cls if it.cls else ""))
        b.type = "button"
        b.title = (it.title or itemLabel(it)) + (" (" + it.kbd + ")" if it.kbd else "")
        gi = ("underlineWavy" if it.glyphCls == "uw" else GLYPH_ICON[it.glyph]) if it.glyph else None
        glyph = ic(gi) if gi else ("<b class=\"nv-glyph " + (it.glyphCls or "") + "\">" + it.glyph + "</b>" if it.glyph else ic(it.icon))
        lab = "<span class=\"nv-lab\">" + esc(itemLabel(it)).replace(regex(r"\n", "g"), "<br>") + "</span>" if it.big or it.sm else ""
        car = "<i class=\"nv-car\">" + ic("chevDown") + "</i>" if it.menu and not it.run and (it.big or it.sm) else ""
        b.innerHTML = glyph + lab + car + ("<i class=\"nv-cbar\"></i>" if it.bar else "")
        def menuOf(a):
            return it.menu(a) if typeof(it.menu) == "function" else it.menu
        if it.menu and not it.run:
            def on_click_4(e):
                openPop(b, menuOf(b))
                e.stopPropagation()
            b.addEventListener("click", on_click_4)
        else:
            def on_click_5(e):
                run(it, e)
                if into and into.autoClose and not it.keepOpen and not e.shiftKey:
                    closePanel()
            b.addEventListener("click", on_click_5)
        if it.menu and it.run:
            const wrap = el("span", "nv-split nv-sp-" + size)
            const arrow = el("button", "nv-t nv-arrow", ic("chevDown"))
            arrow.type = "button"
            arrow.title = (it.title or itemLabel(it)) + " options"
            def on_click_6(e):
                openPop(arrow, menuOf(arrow))
                e.stopPropagation()
            arrow.addEventListener("click", on_click_6)
            wrap.appendChild(b)
            wrap.appendChild(arrow)
            (into.list or controls).push({"it": it, "el": b, "wrap": wrap})
            return wrap
        (into.list or controls).push({"it": it, "el": b})
        return b
    def buildSelect(it, into):
        wrap = el("label", "nv-field nv-select" + (" " + it.cls if it.cls else ""))
        wrap.title = it.title or itemLabel(it)
        s = el("select", "nv-sel")
        if it.width:
            s.style.width = Math.max(64, it.width) + "px"
        def each_o(o):
            v = o[0] if Array.isArray(o) else o
            t = o[1] if Array.isArray(o) else o
            op = el("option")
            op.value = v
            op.textContent = t
            if it.fontPreview:
                op.style.fontFamily = v
            s.appendChild(op)
        (it.options() if typeof(it.options) == "function" else it.options).forEach(each_o)
        def on_change_2():
            if cfg.keepSelection and it.sel != False:
                OS.restoreSelection()
            try:
                it.set(s.value)
            except Exception as e:
                console.error(e)
            queueSync()
        s.addEventListener("change", on_change_2)
        wrap.appendChild(s)
        (into.list or controls).push({"it": it, "el": s, "kind": "select"})
        return wrap
    def buildNumber(it, into):
        wrap = el("label", "nv-field nv-number")
        wrap.title = it.title or itemLabel(it)
        minus = el("button", "nv-step", ic("minus"))
        plus = el("button", "nv-step", ic("plus"))
        minus.type = plus.type = "button"
        inp = el("input", "nv-num")
        inp.type = "text"
        inp.inputMode = "decimal"
        inp.autocomplete = "off"
        inp.spellcheck = False
        st = it.step or 1
        def clamp(v):
            if it.min != None:
                v = Math.max(it.min, v)
            if it.max != None:
                v = Math.min(it.max, v)
            return Math.round(v * 100) / 100
        def commit(v):
            if not isFinite(v):
                queueSync()
                return
            v = clamp(v)
            inp.value = String(v)
            if cfg.keepSelection and it.sel != False:
                OS.restoreSelection()
            try:
                it.set(v)
            except Exception as e:
                console.error(e)
            queueSync()
        def bump(d):
            cur = parseFloat(inp.value)
            commit((cur if isFinite(cur) else (Number(it.get()) or 0 if it.get else 0)) + d * st)
        def on_click_7():
            bump(-1)
        minus.addEventListener("click", on_click_7)
        def on_click_8():
            bump(1)
        plus.addEventListener("click", on_click_8)
        def on_change_3():
            commit(parseFloat(inp.value.replace(",", ".")))
        inp.addEventListener("change", on_change_3)
        def on_keydown_2(e):
            if e.key == "Enter":
                e.preventDefault()
                commit(parseFloat(inp.value.replace(",", ".")))
                inp.blur()
                OS.restoreSelection()
            elif e.key == "ArrowUp" or e.key == "ArrowDown":
                e.preventDefault()
                bump(1 if e.key == "ArrowUp" else -1)
        inp.addEventListener("keydown", on_keydown_2)
        if it.width:
            inp.style.width = Math.max(34, Math.min(70, it.width)) + "px"
        if it.label:
            wrap.appendChild(el("span", "nv-flab", esc(itemLabel(it))))
        wrap.appendChild(minus)
        wrap.appendChild(inp)
        wrap.appendChild(plus)
        (into.list or controls).push({"it": it, "el": inp, "kind": "number", "wrap": wrap})
        return wrap
    def buildCheck(it, into):
        lab = el("label", "nv-check")
        lab.title = it.title or itemLabel(it)
        cb = el("input")
        cb.type = "checkbox"
        def on_change_4():
            try:
                it.set(cb.checked)
            except Exception as e:
                console.error(e)
            queueSync()
        cb.addEventListener("change", on_change_4)
        lab.appendChild(cb)
        lab.appendChild(el("i", "nv-switch"))
        lab.appendChild(el("span", None, esc(itemLabel(it))))
        (into.list or controls).push({"it": it, "el": cb, "kind": "check"})
        return lab
    def buildGallery(it, into):
        g = el("div", "nv-gallery" + (" " + it.cls if it.cls else ""))
        list = el("div", "nv-gal-list")
        g.appendChild(list)
        def render():
            list.innerHTML = ""
            def each_gi(gi):
                b = el("button", "nv-gi" + (" " + gi.cls if gi.cls else ""), (gi.preview or "") + "<span>" + esc(gi.label) + "</span>")
                b.type = "button"
                b.title = gi.title or gi.label
                b._gi = gi
                def on_click_9(e):
                    run(gi, e)
                    if into and into.autoClose and not e.shiftKey:
                        closePanel()
                b.addEventListener("click", on_click_9)
                list.appendChild(b)
            (it.items() if typeof(it.items) == "function" else it.items).forEach(each_gi)
        render()
        if it.menu:
            const more = el("button", "nv-t nv-ic", ic("more"))
            more.type = "button"
            more.title = "More"
            def on_click_10(e):
                openPop(more, it.menu(more) if typeof(it.menu) == "function" else it.menu)
                e.stopPropagation()
            more.addEventListener("click", on_click_10)
            g.appendChild(more)
        (into.list or controls).push({"it": it, "el": g, "kind": "gallery", "render": render, "list": list})
        return g
    def buildItem(it, into):
        if not it or it.sep:
            return None
        if it.stack:
            const f = document.createDocumentFragment()
            def each_x(x):
                n = buildItem(x, into)
                if n:
                    f.appendChild(n)
            it.stack.forEach(each_x)
            return f
        if it.rows:
            const f = document.createDocumentFragment()
            def each_r_2(r):
                def each_x_2(x):
                    n = buildItem(x, into)
                    if n:
                        f.appendChild(n)
                r.forEach(each_x_2)
            it.rows.forEach(each_r_2)
            return f
        if it.select:
            return buildSelect(it, into)
        if it.number:
            return buildNumber(it, into)
        if it.check:
            return buildCheck(it, into)
        if it.gallery:
            return buildGallery(it, into)
        if it.custom:
            const c = el("div", "nv-custom")
            try:
                it.custom(c)
            except Exception as e:
                console.error(e)
            if it.sync:
                (into.list or controls).push({"it": it, "el": c, "kind": "custom"})
            return c
        return buildButton(it, into)
    # ---------- keeping every control up to date ----------
    def queueSync():
        if syncQueued or not on and not twOn:
            return
        syncQueued = True
        def frame():
            syncQueued = False
            sync()
        requestAnimationFrame(frame)
    def syncControls(list):
        def each_c(c):
            it = c.it
            try:
                if it.disabled:
                    const d = not not it.disabled()
                    if c.el.disabled != d:
                        c.el.disabled = d
                if c.kind == "select":
                    if document.activeElement != c.el and it.get:
                        const v = it.get()
                        if v != None and c.el.value != String(v):
                            def call_fn_o(o):
                                return o.value == String(v)
                            if not [].some.call(c.el.options, call_fn_o):
                                const op = el("option")
                                op.value = v
                                op.textContent = v
                                c.el.appendChild(op)
                            c.el.value = v
                elif c.kind == "number":
                    if document.activeElement != c.el and it.get:
                        const v = it.get()
                        const t = "" if v == None else String(Math.round(Number(v) * 100) / 100)
                        if c.el.value != t:
                            c.el.value = t
                elif c.kind == "check":
                    if it.get:
                        c.el.checked = not not it.get()
                elif c.kind == "gallery":
                    if it.refresh and it.refresh():
                        c.render()
                    def call_fn_b(b):
                        b.classList.toggle("on", not not (b._gi and b._gi.active and b._gi.active()))
                    [].forEach.call(c.list.children, call_fn_b)
                elif c.kind == "custom":
                    it.sync(c.el)
                else:
                    if it.checked:
                        c.el.classList.toggle("on", not not it.checked())
                    if it.bar:
                        const col = it.bar()
                        const bar = c.el.querySelector(".nv-cbar")
                        if bar:
                            bar.style.background = col or "transparent"
                    if typeof(it.label) == "function" and (it.big or it.sm):
                        const sp = c.el.querySelector(".nv-lab")
                        const want = esc(itemLabel(it)).replace(regex(r"\n", "g"), "<br>")
                        if sp and sp.innerHTML != want:
                            sp.innerHTML = want
            except Exception as e:
                pass
        list.forEach(each_c)
    def sync():
        if twOn and cfg:
            syncControls(twControls)
            twFoot()
            return
        if not on or not cfg:
            return
        syncControls(controls)
        syncControls(panelControls)
        # contextual tabs (like table tools) show up in the dock only while they apply
        def each_t_2(t):
            b = nodes.dockBtns and nodes.dockBtns[t.id]
            if b and t.contextual:
                const vis = not not t.visible() if t.visible else True
                if b.hidden == vis:
                    b.hidden = not vis
                    if not vis and panelTab == t.id:
                        closePanel()
        cfg.tabs.forEach(each_t_2)
        # title, saved chip, status pill, views and zoom
        dn = nodes.docname
        if dn and document.activeElement != dn:
            const t = OS.title() or "Untitled"
            if dn.value != t:
                dn.value = t
            dn.size = Math.max(6, Math.min(34, t.length + 1))
        parts = []
        try:
            parts = cfg.status() or [] if cfg.status else []
        except Exception as e:
            pass
        def map_p(p, i):
            return "<span class=\"nv-st" + (" first" if i == 0 else "") + "\">" + p + "</span>"
        html = parts.map(map_p).join("")
        if nodes.statusL._h != html:
            nodes.statusL._h = html
            nodes.statusL.innerHTML = html
        def each_v(v, i):
            b = nodes.views and nodes.views[i]
            if b and v.active:
                b.classList.toggle("on", not not v.active())
        (cfg.views or []).forEach(each_v)
        if cfg.zoom and nodes.zoomLab:
            nodes.zoomLab.textContent = Math.round(cfg.zoom.get() * 100) + "%"
        pb = nodes.paneBtn
        if pb and pb._it and pb._it.checked:
            pb.classList.toggle("on", not not pb._it.checked())
        def find_v(v):
            return v.icon == "navPane"
        nb = nodes.navBtn
        nv0 = (cfg.views or []).find(find_v)
        if nb and nv0 and nv0.active:
            nb.classList.toggle("on", not not nv0.active())
    # ---------- the tool panel (opens from the dock) ----------
    def closePanel(force):
        if not nodes.panel:
            return
        if pinned and not force:
            return
        closePop()
        panelControls = []
        nodes.panel.hidden = True
        document.body.classList.remove("nv-panel-open")
        if panelTab and nodes.dockBtns[panelTab]:
            nodes.dockBtns[panelTab].classList.remove("on")
        panelTab = None
    def openPanel(tabId):
        def find_t(t):
            return t.id == tabId
        tab = cfg.tabs.find(find_t)
        if not tab:
            return
        if panelTab == tabId:
            closePanel(True)
            return
        closePop()
        if panelTab and nodes.dockBtns[panelTab]:
            nodes.dockBtns[panelTab].classList.remove("on")
        panelTab = tabId
        sec = meta(tab)
        p = nodes.panel
        p.dataset.nvc = sec.c
        p.style.setProperty("--nv-c", sec.c)
        p.hidden = False
        document.body.classList.add("nv-panel-open")
        if nodes.dockBtns[tabId]:
            nodes.dockBtns[tabId].classList.add("on")
        panelControls = []
        body = p.querySelector(".nv-panel-body")
        body.innerHTML = ""
        p.querySelector(".nv-panel-title").innerHTML = ic(sec.icon) + "<span>" + esc(sec.name) + "</span><small>" + esc(tab.label) + "</small>"
        into = {"list": panelControls, "autoClose": True}
        def each_g_2(g):
            card = el("section", "nv-card")
            card.appendChild(el("h3", None, esc(g.label or "")))
            grid = el("div", "nv-grid")
            def each_it_2(it):
                n = buildItem(it, into)
                if n:
                    grid.appendChild(n)
            g.items.forEach(each_it_2)
            card.appendChild(grid)
            body.appendChild(card)
        tab.groups.forEach(each_g_2)
        body.scrollTop = 0
        p.classList.remove("nv-in")
        void p.offsetWidth
        p.classList.add("nv-in")
        queueSync()
    def setPinned(v):
        pinned = not not v
        try:
            localStorage.setItem(keyOf("pin"), "1" if pinned else "0")
        except Exception as e:
            pass
        document.body.classList.toggle("nv-pinned", pinned)
        if nodes.pinBtn:
            nodes.pinBtn.classList.toggle("on", pinned)
    # ---------- the command palette ----------
    def commandIndex():
        out = []
        def each_t_3(t):
            sec = meta(t)
            def reduce_a(a, g):
                return a.concat(g.items)
            def each_it_3(it):
                if it.run and (it.label or it.title):
                    out.push({"label": it.title or itemLabel(it), "icon": it.icon or "sparkle", "where": sec.name, "it": it, "c": sec.c})
                elif it.menu and (it.label or it.title) and typeof(it.menu) == "function":
                    out.push({"label": it.title or itemLabel(it), "icon": it.icon or "sparkle", "where": sec.name, "open": it, "c": sec.c})
                if it.gallery and not it.noIndex:
                    def each_gi_2(gi):
                        if gi.run:
                            out.push({"label": gi.title or gi.label, "icon": it.icon or "sparkle", "where": sec.name, "it": gi, "c": sec.c})
                    (it.items() if typeof(it.items) == "function" else it.items).forEach(each_gi_2)
            flat(t.groups.reduce(reduce_a, [])).forEach(each_it_3)
        cfg.tabs.forEach(each_t_3)
        def each_l(l):
            if l.id != "nova":
                def fn_3():
                    OS.setLayout(l.id)
                out.push({"label": l.label, "icon": "layout", "where": "Layout", "it": {"run": fn_3}, "c": "var(--nv-primary)"})
        layoutChoices().forEach(each_l)
        return out
    def closePalette():
        if not palEl:
            return
        palEl.remove()
        palEl = None
        OS.restoreSelection()
    def openPalette():
        if palEl:
            palEl.querySelector("input").focus()
            return
        closePop()
        if not pinned:
            closePanel(True)
        index = commandIndex()
        back = el("div", "nv nv-pal-back")
        box = el("div", "nv-pal")
        box.innerHTML = "<div class=\"nv-pal-in\">" + ic("search") + "<input type=\"text\" placeholder=\"Jump to anything: a tool, a page, a setting...\" spellcheck=\"false\" autocomplete=\"off\" aria-label=\"Search\"><kbd>esc</kbd></div><div class=\"nv-pal-res\" role=\"listbox\"></div>"
        back.appendChild(box)
        document.body.appendChild(back)
        palEl = back
        inp = box.querySelector("input")
        res = box.querySelector(".nv-pal-res")
        hits = []
        idx = 0
        def draw():
            res.innerHTML = ""
            if not hits.length:
                res.appendChild(el("div", "nv-pal-empty", "Nothing matches that. Try another word!"))
                return
            def each_h(h, i):
                b = el("button", "nv-pal-item" + (" kb" if i == idx else ""), "<span class=\"nv-pal-ic\" style=\"--nv-c:" + (h.c or "var(--nv-primary)") + "\">" + ic(h.icon or "sparkle") + "</span><span class=\"nv-pal-l\">" + esc(h.label) + "</span><em>" + esc(h.where or "") + "</em>")
                b.type = "button"
                b.dataset.i = i
                res.appendChild(b)
            hits.forEach(each_h)
        def search():
            q = inp.value.trim().toLowerCase()
            list = index
            if q:
                const terms = q.split(regex(r"\s+", ""))
                def map_c(c):
                    l = c.label.toLowerCase()
                    def all_t(t):
                        return l.indexOf(t) != -1 or (c.where or "").toLowerCase().indexOf(t) != -1
                    if not terms.every(all_t):
                        return None
                    return {"c": c, "s": 0 if l.indexOf(q) == 0 else (1 if l.indexOf(q) != -1 else 2)}
                def compare_a(a, b):
                    return a.s - b.s
                def map_x(x):
                    return x.c
                list = index.map(map_c).filter(Boolean).sort(compare_a).map(map_x)
                try:
                    if cfg.searchExtra:
                        list = (cfg.searchExtra(q) or []).concat(list)
                except Exception as e:
                    pass
            hits = list.slice(0, 40)
            idx = 0
            draw()
        def go(i):
            h = hits[i]
            if not h:
                return
            closePalette()
            if h.open:
                def find_t_2(t):
                    return meta(t).name == h.where
                const sec = cfg.tabs.find(find_t_2)
                if sec:
                    openPanel(sec.id)
                return
            if h.it:
                def later_2():
                    run(h.it)
                setTimeout(later_2, 30)
        inp.addEventListener("input", search)
        def on_keydown_3(e):
            if e.key == "Escape":
                e.preventDefault()
                closePalette()
            elif e.key == "ArrowDown" or e.key == "ArrowUp":
                e.preventDefault()
                if not hits.length:
                    return
                idx = (idx + (1 if e.key == "ArrowDown" else -1) + hits.length) % hits.length
                draw()
                const k = res.querySelector(".kb")
                if k:
                    k.scrollIntoView({"block": "nearest"})
            elif e.key == "Enter":
                e.preventDefault()
                go(idx)
        inp.addEventListener("keydown", on_keydown_3)
        def on_mousedown(e):
            e.preventDefault()
        res.addEventListener("mousedown", on_mousedown)
        def on_click_11(e):
            b = e.target.closest("[data-i]")
            if b:
                go(+b.dataset.i)
        res.addEventListener("click", on_click_11)
        def on_mousedown_2(e):
            if e.target == back:
                closePalette()
        back.addEventListener("mousedown", on_mousedown_2)
        search()
        inp.focus()
    # ---------- the format capsule: the tools you reach for while writing ----------
    def buildCapsule():
        def find_t_3(t):
            return t.id == "home"
        def reduce_a_2(a, g):
            return a.concat(g.items)
        items = flat((cfg.tabs.find(find_t_3) or {"groups": []}).groups.reduce(reduce_a_2, []))
        def by(fn):
            return items.find(fn)
        def by_fn_i(i):
            return i.select and i.fontPreview
        def by_fn_i_2(i):
            return i.number and regex(r"Font Size", "").test(i.title or "")
        def by_fn_i_3(i):
            return i.glyph == "B" and regex(r"^Bold", "").test(i.title or "")
        def by_fn_i_4(i):
            return i.glyph == "I" and regex(r"^Italic", "").test(i.title or "")
        def by_fn_i_5(i):
            return i.glyph == "U" and regex(r"^Underline", "").test(i.title or "")
        def by_fn_i_6(i):
            return regex(r"^Strikethrough", "").test(i.title or "")
        def by_fn_i_7(i):
            return i.icon == "fontColor"
        def by_fn_i_8(i):
            return regex(r"Highlight", "").test(i.title or "") and not not i.run
        def by_fn_i_9(i):
            return i.icon == "aLeft"
        def by_fn_i_10(i):
            return i.icon == "aCenter"
        def by_fn_i_11(i):
            return i.icon == "aRight"
        def by_fn_i_12(i):
            return i.icon == "aJustify"
        def by_fn_i_13(i):
            return i.icon == "bullets"
        def by_fn_i_14(i):
            return i.icon == "numbers"
        def by_fn_i_15(i):
            return i.icon == "outdent"
        def by_fn_i_16(i):
            return i.icon == "indent"
        picks = [by(by_fn_i), by(by_fn_i_2), None, by(by_fn_i_3), by(by_fn_i_4), by(by_fn_i_5), by(by_fn_i_6), by(by_fn_i_7), by(by_fn_i_8), None, by(by_fn_i_9), by(by_fn_i_10), by(by_fn_i_11), by(by_fn_i_12), None, by(by_fn_i_13), by(by_fn_i_14), by(by_fn_i_15), by(by_fn_i_16)]
        cap = nodes.capsule
        cap.innerHTML = ""
        inner = el("div", "nv-capsule-in")
        into = {"list": controls}
        def each_it_4(it):
            if it is null:
                if inner.lastChild and inner.lastChild.className != "nv-csep":
                    inner.appendChild(el("i", "nv-csep"))
                return
            if not it:
                return
            copy = Object.assign({}, it, {"big": False, "sm": False})
            n = buildItem(copy, into)
            if n:
                inner.appendChild(n)
        picks.forEach(each_it_4)
        more = el("button", "nv-t nv-ic nv-more", ic("sparkle"))
        more.type = "button"
        more.title = "All the writing tools"
        def on_click_12():
            openPanel("home")
        more.addEventListener("click", on_click_12)
        found = picks.filter(Boolean).length
        document.body.classList.toggle("nv-hascap", found > 0)
        if not found:
            cap.innerHTML = ""
            return
        if inner.lastChild and inner.lastChild.className != "nv-csep":
            inner.appendChild(el("i", "nv-csep"))
        inner.appendChild(more)
        cap.appendChild(inner)
    # ---------- building and removing Nova ----------
    def dockButton(cls, iconName, label, title):
        b = el("button", "nv-d " + cls + (" nv-long" if String(label).length > 8 and String(label).indexOf(" ") < 0 else ""), ic(iconName) + "<span>" + esc(label) + "</span>")
        b.type = "button"
        b.title = title or label
        return b
    def build():
        nodes.dockBtns = {}
        # dock
        dock = el("nav", "nv nv-dock")
        dock.id = "nv-dock"
        dock.setAttribute("aria-label", "Tools")
        logo = el("button", "nv-logo", "<img src=\"" + esc(cfg.icon) + "\" alt=\"\">")
        logo.type = "button"
        logo.title = "Jump to anything (" + ("⌘" if regex(r"Mac", "").test(navigator.platform) else "Ctrl+") + "K)"
        logo.addEventListener("click", openPalette)
        dock.appendChild(logo)
        main = el("div", "nv-dock-main")
        def each_t_4(t):
            sec = meta(t)
            b = dockButton("", sec.icon, sec.name, sec.name + ": " + t.label + " tools")
            b.dataset.nvc = sec.c
            b.style.setProperty("--nv-c", sec.c)
            if t.contextual:
                b.hidden = not (t.visible() if t.visible else True)
            def on_click_13():
                openPanel(t.id)
            b.addEventListener("click", on_click_13)
            nodes.dockBtns[t.id] = b
            main.appendChild(b)
        cfg.tabs.forEach(each_t_4)
        dock.appendChild(main)
        end = el("div", "nv-dock-end")
        file = dockButton("", "doc", "File", "File: new, open, save, print and export")
        file.style.setProperty("--nv-c", "var(--nv-primary)")
        def on_click_14():
            OS.openBackstage()
        file.addEventListener("click", on_click_14)
        lay = dockButton("", "layout", "Layout", "Switch layout")
        lay.style.setProperty("--nv-c", "var(--nv-primary)")
        def on_click_15(e):
            cur = OS.layout()
            def map_l(l):
                def fn_4():
                    OS.setLayout(l.id)
                return {"label": l.name, "icon": "sparkle" if l.id == "nova" else ("pen" if l.id == "classic" else "layout"), "checked": cur == l.id, "run": fn_4}
            openPop(lay, [{"header": "Layout"}, *layoutChoices().map(map_l)], {"side": "right"})
            e.stopPropagation()
        lay.addEventListener("click", on_click_15)
        theme = dockButton("", "sun" if document.body.classList.contains("nv-dark") else "moon", "Theme", "Choose a theme")
        theme.style.setProperty("--nv-c", "var(--nv-primary)")
        theme.classList.add("nv-theme-btn")
        def on_click_16(e):
            def map_t(t):
                def fn_5():
                    setTheme(t[0])
                    theme.querySelector("svg").outerHTML = ic("sun" if document.body.classList.contains("nv-dark") else "moon")
                return {"label": t[1], "icon": t[2], "checked": themeNow() == t[0], "run": fn_5}
            openPop(theme, [{"header": "Theme"}].concat(THEMES.map(map_t)), {"side": "right"})
            e.stopPropagation()
        theme.addEventListener("click", on_click_16)
        set = dockButton("", "gear", "More", "Settings")
        set.style.setProperty("--nv-c", "#64748b")
        def on_click_17():
            OS.openBackstage("settings")
        set.addEventListener("click", on_click_17)
        def each_b(b):
            end.appendChild(b)
        [file, lay, theme, set].forEach(each_b)
        dock.appendChild(end)
        nodes.dock = dock
        # top bar
        bar = el("header", "nv nv-bar")
        bar.id = "nv-bar"
        dn = el("input", "nv-docname")
        dn.spellcheck = False
        dn.setAttribute("aria-label", "Name")
        nodes.docname = dn
        def on_change_5():
            if cfg.rename:
                try:
                    cfg.rename(dn.value.trim() or "Untitled")
                except Exception as e:
                    console.error(e)
            queueSync()
        dn.addEventListener("change", on_change_5)
        def on_keydown_4(e):
            if e.key == "Enter" or e.key == "Escape":
                if e.key == "Escape":
                    dn.value = OS.title()
                dn.blur()
                OS.restoreSelection()
        dn.addEventListener("keydown", on_keydown_4)
        if not cfg.rename:
            dn.readOnly = True
        saved = el("span", "nv-saved", ic("cloud") + "<span>Saved</span>")
        nodes.saved = saved
        left = el("div", "nv-bar-l")
        left.appendChild(dn)
        left.appendChild(saved)
        search = el("button", "nv-search", ic("search") + "<span>Jump to anything</span><kbd>" + ("⌘K" if regex(r"Mac", "").test(navigator.platform) else "Ctrl K") + "</kbd>")
        search.type = "button"
        search.addEventListener("click", openPalette)
        right = el("div", "nv-bar-r")
        def mkBar(iconName, title, fn, label):
            b = el("button", "nv-t nv-barbtn" + (" nv-withlab" if label else ""), ic(iconName) + ("<span>" + esc(label) + "</span>" if label else ""))
            b.type = "button"
            b.title = title
            b.addEventListener("click", fn)
            return b
        def each_q(q):
            def mk_bar_fn_e(e):
                run(q, e)
            b = mkBar(q.icon, q.title or q.label, mk_bar_fn_e)
            b.dataset.nvc = "var(--nv-primary)"
            controls.push({"it": q, "el": b})
            right.appendChild(b)
        (cfg.qat or []).forEach(each_q)
        def mk_bar_fn():
            if window.RadiiCollab and window.RadiiCollab.open:
                window.RadiiCollab.open("people")
            else:
                OS.toast("Sharing is not ready yet!")
        share = mkBar("share", "Share and chat live", mk_bar_fn, "Share")
        share.classList.add("nv-primary")
        right.appendChild(share)
        def find_i(i):
            return regex(r"Format Pane", "i").test(i.title or itemLabel(i) or "") and not not i.run
        paneItem = allItems().find(find_i)
        if paneItem:
            def mk_bar_fn_e_2(e):
                run(paneItem, e)
            const pb = mkBar("brush", "Format pane", mk_bar_fn_e_2)
            pb._it = paneItem
            nodes.paneBtn = pb
            right.appendChild(pb)
        def find_v_2(v):
            return v.icon == "navPane"
        navView = (cfg.views or []).find(find_v_2)
        if navView:
            def mk_bar_fn_e_3(e):
                run(navView, e)
            const nb = mkBar("panelRight", navView.title or "Navigation", mk_bar_fn_e_3)
            nodes.navBtn = nb
            right.appendChild(nb)
        bar.appendChild(left)
        bar.appendChild(search)
        bar.appendChild(right)
        nodes.bar = bar
        # capsule
        cap = el("div", "nv nv-capsule")
        cap.id = "nv-capsule"
        nodes.capsule = cap
        # panel
        panel = el("aside", "nv nv-panel")
        panel.id = "nv-panel"
        panel.hidden = True
        panel.innerHTML = "<header class=\"nv-panel-h\"><div class=\"nv-panel-title\"></div><button type=\"button\" class=\"nv-t nv-ic nv-pin\" title=\"Keep this panel open\">" + ic("pin") + "</button><button type=\"button\" class=\"nv-t nv-ic nv-x\" title=\"Close\">" + ic("close") + "</button></header><div class=\"nv-panel-body\"></div>"
        nodes.panel = panel
        nodes.pinBtn = panel.querySelector(".nv-pin")
        def on_click_18():
            setPinned(not pinned)
        nodes.pinBtn.addEventListener("click", on_click_18)
        def on_click_19():
            closePanel(True)
        panel.querySelector(".nv-x").addEventListener("click", on_click_19)
        # status pill
        st = el("footer", "nv nv-status")
        st.id = "nv-status"
        st.innerHTML = "<div class=\"nv-pill\"><div class=\"nv-status-l\"></div>" + ("<i class=\"nv-csep\"></i><div class=\"nv-views\"></div>" if (cfg.views or []).length else "<div class=\"nv-views\" hidden></div>") + ("<i class=\"nv-csep\"></i><div class=\"nv-zoom\"></div>" if cfg.zoom else "<div class=\"nv-zoom\" hidden></div>") + "</div>"
        nodes.status = st
        nodes.statusL = st.querySelector(".nv-status-l")
        nodes.views = []
        vbox = st.querySelector(".nv-views")
        viewIcons = {"navPane": "panelRight", "focus": "focus", "pages": "pages", "web": "web"}
        def each_v_2(v):
            b = el("button", "nv-t nv-ic nv-vb", ic(viewIcons[v.icon] or v.icon))
            b.type = "button"
            b.title = v.title
            def on_click_20(e):
                run(v, e)
            b.addEventListener("click", on_click_20)
            vbox.appendChild(b)
            nodes.views.push(b)
        (cfg.views or []).forEach(each_v_2)
        if cfg.zoom:
            const z = cfg.zoom
            const zb = st.querySelector(".nv-zoom")
            def fn_t(t, d, title):
                b = el("button", "nv-t nv-ic nv-zb", ic(d))
                b.type = "button"
                b.title = title
                def on_click_21():
                    cur = Math.round(z.get() * 100)
                    z.set(Math.max(z.min or 50, cur - 10) / 100 if t == "-" else (Math.min(z.max or 200, cur + 10) / 100 if t == "+" else 1))
                    queueSync()
                b.addEventListener("click", on_click_21)
                return b
            const mk = fn_t
            const lab = el("button", "nv-zlab", "100%")
            lab.type = "button"
            lab.title = "Back to 100%"
            def on_click_22():
                z.set(1)
                queueSync()
            lab.addEventListener("click", on_click_22)
            nodes.zoomLab = lab
            zb.appendChild(mk("-", "minus", "Zoom out"))
            zb.appendChild(lab)
            zb.appendChild(mk("+", "plus", "Zoom in"))
        def each_n_2(n):
            document.body.appendChild(n)
        [dock, bar, cap, panel, st].forEach(each_n_2)
        buildCapsule()
        # clicks on Nova buttons never steal the page's text selection
        def each_root(root):
            def on_mousedown_3(e):
                if e.target.closest("input, select, textarea, label.nv-check"):
                    return
                if e.target.closest("button"):
                    e.preventDefault()
            root.addEventListener("mousedown", on_mousedown_3)
        [dock, bar, cap, panel, st].forEach(each_root)
        setPinned(pinned)
    # Themes: Light and Dark, plus three calm ones (neutral surfaces, quiet outlines, one accent): Twilight, Graphite and Dawn
    THEMES = [["light", "Light", "sun"], ["dark", "Dark", "moon"], ["poolside", "Poolside", "moon"]]
    # the dock's Theme menu (Twilight, Graphite and Dawn are layouts)
    CALM = ["twilight", "graphite", "dawn"]
    NAMED = ["poolside"].concat(CALM)
    # every theme that has its own class
    def themeNow():
        c = document.body.classList
        cfor let i = 0; i < NAMED.length; i += 1:
            if c.contains("nv-th-" + NAMED[i]):
                return NAMED[i]
        return "dark" if c.contains("nv-dark") else "light"
    def setTheme(id, quiet):
        b = document.body
        def each_t_5(t):
            b.classList.toggle("nv-th-" + t, t == id)
        NAMED.forEach(each_t_5)
        b.classList.toggle("nv-calm", CALM.indexOf(id) >= 0)
        b.classList.toggle("nv-dark", id == "dark" or id == "poolside" or id == "twilight" or id == "graphite")
        if quiet:
            return
        try:
            localStorage.setItem(keyOf("theme"), id)
            localStorage.setItem(keyOf("dark"), "1" if b.classList.contains("nv-dark") else "0")
        except Exception as e:
            pass
    def setDark(v):
        document.body.classList.toggle("nv-dark", not not v)
        try:
            localStorage.setItem(keyOf("dark"), "1" if v else "0")
        except Exception as e:
            pass
    # View / Visual / Source: icons instead of emoji, while Nova is on
    MODE_ICON = {"view": ["eye", "View"], "visual": ["pen", "Visual"], "source": ["code", "Source"]}
    def paintModes(restore):
        def each_b_2(b):
            if restore:
                if b.dataset.orig:
                    b.innerHTML = b.dataset.orig
                    del b.dataset.orig
                return
            m = MODE_ICON[b.dataset.m]
            if not m or b.dataset.orig:
                return
            b.dataset.orig = b.innerHTML
            b.innerHTML = ic(m[0], "nv-mic") + "<span>" + m[1] + "</span>"
        document.querySelectorAll(".kd-modes [data-m]").forEach(each_b_2)
    # the layouts this app has: Poolside only where the shell carries it (Writeout and Bitbook)
    def layoutChoices():
        out = [{"id": "office", "name": cfg.officeName or "Office", "label": "Switch to the " + (cfg.officeName or "Office") + " layout"}]
        if cfg.key == "writeout" or cfg.key == "bitbook":
            out.push({"id": "pool", "name": "Poolside", "label": "Switch to the Poolside layout"})
        out.push({"id": "nova", "name": "Nova", "label": "Switch to the Nova layout"})
        def each_c_2(c):
            out.push({"id": c, "name": c.charAt(0).toUpperCase() + c.slice(1), "label": "Switch to the " + c.charAt(0).toUpperCase() + c.slice(1) + " layout"})
        CALM.forEach(each_c_2)
        out.push({"id": "classic", "name": cfg.app + " Classic", "label": "Switch to " + cfg.app + " Classic"})
        return out
    def enter():
        if on:
            return
        cfg = OS.config()
        if not cfg:
            return
        on = True
        th = cfg.theme or {}
        document.body.style.setProperty("--nv-primary", th.accent or "#0284c7")
        document.body.style.setProperty("--nv-primary-d", th["accent-d"] or "color-mix(in srgb, " + (th.accent or "#0284c7") + " 78%, #000)")
        document.body.style.setProperty("--nv-primary-l", th["accent-l"] or "color-mix(in srgb, " + (th.accent or "#0284c7") + " 14%, #fff)")
        # Writeout draws Nova on its own page grid; every other app keeps its grid and Nova floats around it
        document.body.classList.toggle("nv-flow", cfg.key != "writeout")
        try:
            pinned = localStorage.getItem(keyOf("pin")) == "1"
        except Exception as e:
            pinned = False
        controls = []
        panelControls = []
        panelTab = None
        paintModes()
        setTimeout(paintModes, 500)
        setTimeout(paintModes, 1500)
        dark = None
        try:
            dark = localStorage.getItem(keyOf("dark"))
        except Exception as e:
            pass
        document.body.classList.toggle("nv-dark", dark == "1" or dark is null and window.matchMedia and matchMedia("(prefers-color-scheme: dark)").matches)
        savedTheme = None
        try:
            savedTheme = localStorage.getItem(keyOf("theme"))
        except Exception as e:
            pass
        def any_t(t):
            return t[0] == savedTheme
        if savedTheme and THEMES.some(any_t):
            setTheme(savedTheme, True)
        document.body.classList.add("nv-on")
        build()
        sync()
        def every_2():
            if not document.hidden:
                sync()
        timer = setInterval(every_2, 1200)
    def leave():
        if not on:
            return
        on = False
        clearInterval(timer)
        closePop()
        closePalette()
        paintModes(True)
        def each_n_3(n):
            n.remove()
        document.querySelectorAll(".nv").forEach(each_n_3)
        document.body.classList.remove("nv-on", "nv-panel-open", "nv-pinned", "nv-dark", "nv-flow", "nv-hascap", "nv-calm", "nv-th-poolside", "nv-th-twilight", "nv-th-graphite", "nv-th-dawn")
        def each_v_3(v):
            document.body.style.removeProperty(v)
        ["--nv-primary", "--nv-primary-d", "--nv-primary-l"].forEach(each_v_3)
        controls = []
        panelControls = []
        panelTab = None
        def each_k(k):
            del nodes[k]
        Object.keys(nodes).forEach(each_k)
    # =====================================================================
    # Twilight, Graphite and Dawn: a layout of their own. Nothing here is borrowed from the Office ribbon, Poolside, Classic or Nova's dock:
    # the tabs live in one floating pill at the top, a tool tray slides down under it when you pick a tab (and tucks away), and the page
    # fills the whole window. Status sits in two quiet corner chips. Three palettes: Twilight (dark blue), Graphite (dark gray), Dawn (light).
    # =====================================================================
    twOn = False
    twTab = None
    twControls = []
    twTimer = 0
    tw = {}
    TW_NAMES = {"home": "Write", "layout": "Page", "references": "Cite"}
    def twLabel(t):
        doc = cfg and (cfg.key == "writeout" or cfg.key == "bitbook")
        return TW_NAMES[t.id] if doc and TW_NAMES[t.id] else ("Home" if t.id == "home" and not doc else t.label)
    def twCloseTray():
        twCloseHost()
        if not tw.tray:
            return
        closePop()
        twControls = []
        tw.tray.hidden = True
        document.body.classList.remove("tw-open")
        if tw.tabs and twTab and tw.tabs[twTab]:
            tw.tabs[twTab].classList.remove("on")
        twTab = None
    # a tool, keeping the shape the app gave it: a "stack" is a column of tools, "rows" are lines of tools (Nova flattens them, which put small buttons next to big ones out of line)
    def twItem(it, into):
        if not it or it.sep:
            return None
        if it.stack:
            const d = el("div", "tw-stack")
            def each_x_3(x):
                n = twItem(x, into)
                if n:
                    d.appendChild(n)
            it.stack.forEach(each_x_3)
            return d
        if it.rows:
            const d = el("div", "tw-rows")
            def each_r_3(r):
                row = el("div", "tw-row")
                def each_x_4(x):
                    n = twItem(x, into)
                    if n:
                        row.appendChild(n)
                r.forEach(each_x_4)
                d.appendChild(row)
            it.rows.forEach(each_r_3)
            return d
        return buildItem(it, into)
    # the "More" menu: the real tools (not copies) move into a small menu under the button, and move back when it closes. Its own dropdown arrows still work, because this menu is not part of Nova's single-popup bookkeeping
    twHost = None
    def twCloseHost():
        if not twHost:
            return
        h = twHost
        twHost = None
        if h._restore:
            h._restore()
        h._anchor.classList.remove("nv-open")
        h.remove()
    def twOpenHost(anchor, extras):
        twCloseHost()
        closePop()
        m = el("div", "nv nv-pop tw-pop")
        m.setAttribute("role", "menu")
        m.appendChild(el("div", "nv-pop-h", "More tools"))
        grid = el("div", "tw-pop-grid")
        m.appendChild(grid)
        def map_e(e):
            return {"e": e, "parent": e.parentNode, "next": e.nextSibling}
        spots = extras.map(map_e)
        def each_e(e):
            grid.appendChild(e)
        extras.forEach(each_e)
        def fn_6():
            def each_s(s):
                s.parent.insertBefore(s.e, s.next if s.next and s.next.parentNode == s.parent else None)
            spots.slice().reverse().forEach(each_s)
        m._restore = fn_6
        m._anchor = anchor
        document.body.appendChild(m)
        r = anchor.getBoundingClientRect()
        w = m.offsetWidth
        h = m.offsetHeight
        m.style.left = Math.max(8, Math.min(r.left, innerWidth - w - 8)) + "px"
        m.style.top = Math.max(8, Math.min(r.bottom + 6, innerHeight - h - 8)) + "px"
        anchor.classList.add("nv-open")
        twHost = m
        queueSync()
    # a group with a lot of tools (like Font) shows the essentials and folds the rest behind a "More" button
    TW_ESSENTIAL = regex(r"bold|italic|underline|strike|colou?r|highlight|link|bullet|numbered|align|paste|\bcut\b|copy|undo|redo|find|replace|image|table|clear|format", "i")
    def twFold(items):
        if items.querySelector(".nv-gi, .nv-gallery, .nv-custom"):
            return
        # style galleries and custom pickers are not folded
        def call_fn_e(e):
            return not e.parentElement.closest(".nv-split, .nv-number, .nv-sel")
        leaves = Array.prototype.filter.call(items.querySelectorAll(".nv-t, .nv-sel, .nv-number, .nv-split, .nv-check"), call_fn_e)
        if leaves.length <= 10:
            return
        def label(e):
            return e.title or e.getAttribute("aria-label") or (e.querySelector("[title]").title if e.querySelector("[title]") else "") or e.textContent or ""
        def keep_e(e):
            return e.matches(".nv-sel, .nv-number") or TW_ESSENTIAL.test(label(e))
        keep = leaves.filter(keep_e)
        if keep.length > 12:
            keep = keep.slice(0, 12)
        if keep.length < 4:
            keep = leaves.slice(0, 8)
        def keep_e_2(e):
            return keep.indexOf(e) < 0
        extra = leaves.filter(keep_e_2)
        if not extra.length:
            return
        def each_e_2(e):
            e.classList.add("tw-extra")
        extra.forEach(each_e_2)
        def each_c_3(c):
            def call_fn_ch(ch):
                return not ch.classList.contains("tw-extra")
            if not Array.prototype.some.call(c.children, call_fn_ch):
                c.classList.add("tw-extra")
        Array.prototype.slice.call(items.querySelectorAll(".tw-row, .tw-stack, .tw-rows")).reverse().forEach(each_c_3)
        more = el("button", "tw-morebtn", ic("more") + "<span>More (" + extra.length + ")</span>")
        more.type = "button"
        more.title = "Show the other " + extra.length + " tools"
        def on_click_23(e):
            e.stopPropagation()
            if twHost and twHost._anchor == more:
                twCloseHost()
                return
            twOpenHost(more, extra)
        more.addEventListener("click", on_click_23)
        items.appendChild(more)
    def twOpenTray(id):
        def find_t_4(t):
            return t.id == id
        tab = cfg.tabs.find(find_t_4)
        if not tab:
            return
        if twTab == id:
            twCloseTray()
            return
        closePop()
        twCloseHost()
        if twTab and tw.tabs[twTab]:
            tw.tabs[twTab].classList.remove("on")
        twTab = id
        twControls = []
        tw.tabs[id].classList.add("on")
        row = tw.tray.querySelector(".tw-groups")
        row.innerHTML = ""
        into = {"list": twControls, "autoClose": True}
        def each_g_3(g):
            sec = el("section", "tw-group")
            sec.appendChild(el("h4", None, esc(g.label or "")))
            items = el("div", "tw-items")
            def each_it_5(it):
                n = twItem(it, into)
                if n:
                    items.appendChild(n)
            g.items.forEach(each_it_5)
            twFold(items)
            sec.appendChild(items)
            row.appendChild(sec)
        tab.groups.forEach(each_g_3)
        def each_l_2(l):
            l.innerHTML = l.innerHTML.replace(regex(r"<br\s*\/?>", "g"), " ")
        row.querySelectorAll(".nv-lab").forEach(each_l_2)
        # one line per tool
        tw.tray.hidden = False
        document.body.classList.add("tw-open")
        tw.tray.classList.remove("tw-in")
        void tw.tray.offsetWidth
        tw.tray.classList.add("tw-in")
        queueSync()
    def twFoot():
        parts = []
        try:
            parts = cfg.status() or [] if cfg.status else []
        except Exception as e:
            pass
        def map_p_2(p):
            return "<span>" + p + "</span>"
        html = parts.map(map_p_2).join("")
        if tw.foot and tw.foot._h != html:
            tw.foot._h = html
            tw.foot.innerHTML = html
        t = OS.title() or "Untitled"
        if tw.name and tw.name.textContent != t:
            tw.name.textContent = t
    # the body classes of the layout: every app except Writeout keeps its own grid (Nova's "flow" mode), so the app's own panes are skinned and offset the same way
    def twClasses(id):
        b = document.body
        if cfg.key != "writeout":
            b.classList.add("os-nova", "nv-flow")
        b.classList.toggle("nv-dark", id == "twilight" or id == "graphite")
    def enterTw(id):
        if twOn:
            twClasses(id)
            return
        cfg = OS.config()
        if not cfg:
            return
        twOn = True
        twClasses(id)
        pill = el("nav", "tw tw-pill")
        pill.id = "tw-pill"
        pill.setAttribute("aria-label", "Tools")
        logo = el("button", "tw-logo", "<img src=\"" + esc(cfg.icon) + "\" alt=\"\">")
        logo.type = "button"
        logo.title = "File: new, open, save, print and export"
        def on_click_24():
            OS.openBackstage()
        logo.addEventListener("click", on_click_24)
        pill.appendChild(logo)
        tw.name = el("span", "tw-name")
        pill.appendChild(tw.name)
        tabs = el("div", "tw-tabs")
        tw.tabs = {}
        def each_t_6(t):
            b = el("button", "tw-tab", esc(twLabel(t)))
            b.type = "button"
            b.title = t.label + " tools"
            if t.contextual:
                b.hidden = not (t.visible() if t.visible else True)
            def on_click_25(e):
                twOpenTray(t.id)
                e.stopPropagation()
            b.addEventListener("click", on_click_25)
            tw.tabs[t.id] = b
            tabs.appendChild(b)
        cfg.tabs.forEach(each_t_6)
        pill.appendChild(tabs)
        find = el("button", "tw-find", ic("search"))
        find.type = "button"
        find.title = "Jump to anything (" + ("⌘" if regex(r"Mac", "").test(navigator.platform) else "Ctrl+") + "K)"
        find.addEventListener("click", openPalette)
        more = el("button", "tw-more", ic("more"))
        more.type = "button"
        more.title = "Layouts and settings"
        def on_click_26(e):
            cur = OS.layout()
            def map_l_2(l):
                def fn_7():
                    OS.setLayout(l.id)
                return {"label": l.name, "icon": "sparkle" if l.id == "nova" else ("pen" if l.id == "classic" else "layout"), "checked": cur == l.id, "run": fn_7}
            def fn_8():
                OS.openBackstage("settings")
            openPop(more, [{"header": "Layout"}].concat(layoutChoices().map(map_l_2)).concat([{"sep": True}, {"label": "Settings", "icon": "gear", "run": fn_8}]), {"side": "bottom"})
            e.stopPropagation()
        more.addEventListener("click", on_click_26)
        pill.appendChild(find)
        pill.appendChild(more)
        tw.pill = pill
        tw.tray = el("div", "tw tw-tray")
        tw.tray.id = "tw-tray"
        tw.tray.hidden = True
        tw.tray.appendChild(el("div", "tw-groups"))
        tw.foot = el("div", "tw tw-foot")
        tw.foot.id = "tw-foot"
        document.body.appendChild(pill)
        document.body.appendChild(tw.tray)
        document.body.appendChild(tw.foot)
        def fn_e(e):
            if not twTab and not twHost:
                return
            if e.target.closest("#tw-tray, #tw-pill, .nv-pop"):
                return
            twCloseTray()
        tw.outside = fn_e
        def fn_e_2(e):
            if e.key == "Escape":
                if twHost:
                    twCloseHost()
                elif twTab:
                    twCloseTray()
        tw.esc = fn_e_2
        document.addEventListener("mousedown", tw.outside, True)
        document.addEventListener("keydown", tw.esc)
        document.body.classList.add("tw-on")
        paintModes()
        setTimeout(paintModes, 500)
        setTimeout(paintModes, 1500)
        # the Visual | Source switch gets icons too
        twFoot()
        tw.foot.classList.add("tw-in")
        def later_3():
            if tw.foot:
                tw.foot.classList.remove("tw-in")
        setTimeout(later_3, 900)
        # the chips pop in once, not every time they refresh (e.g. on a mode switch)
        def every_3():
            if not document.hidden:
                sync()
        twTimer = setInterval(every_3, 1200)
    def leaveTw(next):
        if not twOn:
            return
        twOn = False
        if next != "nova":
            document.body.classList.remove("os-nova", "nv-flow", "nv-dark")
        twCloseTray()
        clearInterval(twTimer)
        document.removeEventListener("mousedown", tw.outside, True)
        document.removeEventListener("keydown", tw.esc)
        def each_k_2(k):
            if tw[k]:
                tw[k].remove()
                tw[k] = None
        ["pill", "tray", "foot"].forEach(each_k_2)
        document.body.classList.remove("tw-on", "tw-open")
        paintModes(True)
    # the old calm-theme helper below is no longer used by the layouts (they have their own structure now)
    def applyNovaTheme(layoutId):
        if CALM.indexOf(layoutId) >= 0:
            setTheme(layoutId, True)
            return
        t = None
        try:
            t = localStorage.getItem(keyOf("theme"))
        except Exception as e:
            pass
        setTheme(t if t == "dark" or t == "poolside" else "light", True)
    def on_os_layout(e):
        if window.__radiiLayoutSeen:
            sfxPlay("ok")
        window.__radiiLayoutSeen = True
        # (the first one is the page loading)
        if e.detail == "nova":
            leaveTw("nova")
            enter()
            if on:
                applyNovaTheme("nova")
        elif CALM.indexOf(e.detail) >= 0:
            leave()
            enterTw(e.detail)
        else:
            leave()
            leaveTw(e.detail)
    window.addEventListener("os-layout", on_os_layout)
    def on_mousedown_4(e):
        if popEl and not popEl.contains(e.target) and not (popAnchor and popAnchor.contains(e.target)):
            closePop()
        if on and panelTab and not pinned and nodes.panel and not nodes.panel.contains(e.target) and not (nodes.dock and nodes.dock.contains(e.target)) and not (popEl and popEl.contains(e.target)) and not e.target.closest(".os-dlg-back, .nv-pal-back"):
            closePanel(True)
    document.addEventListener("mousedown", on_mousedown_4, True)
    def on_keydown_5(e):
        if not on:
            return
        if e.key == "Escape":
            if palEl:
                return
            if popEl:
                closePop()
                e.stopPropagation()
                return
            if panelTab and not document.querySelector(".os-dlg-back"):
                closePanel(True)
                OS.restoreSelection()
    document.addEventListener("keydown", on_keydown_5, True)
    document.addEventListener("selectionchange", queueSync)
    def on_input(e):
        if on and not e.target.closest(".nv"):
            queueSync()
    document.addEventListener("input", on_input, True)
    # the "Saved" chip follows the shell's own flash
    origFlash = OS.flashSaved
    def fn_t_2(t):
        try:
            origFlash.apply(this, arguments)
        except Exception as e:
            pass
        if on and nodes.saved:
            nodes.saved.querySelector("span").textContent = t or "Saved"
            nodes.saved.classList.remove("blip")
            void nodes.saved.offsetWidth
            nodes.saved.classList.add("blip")
    OS.flashSaved = fn_t_2
    origSync = OS.sync
    def fn_9():
        try:
            origSync.apply(this, arguments)
        except Exception as e:
            pass
        queueSync()
    OS.sync = fn_9
    def on_resize():
        closePop()
    window.addEventListener("resize", on_resize)
    def fn_10():
        return on
    window.WriteoutNova = {"openPalette": openPalette, "enter": enter, "leave": leave, "open": openPanel, "isOn": fn_10}
    # if Nova was already the saved layout when this file loaded
    if document.readyState != "loading":
        def later_4():
            if OS.isNova and OS.isNova() and not document.body.classList.contains("os-tw"):
                enter()
        setTimeout(later_4, 0)
    else:
        def on_domcontentloaded():
            def later_5():
                if OS.isNova and OS.isNova() and not document.body.classList.contains("os-tw"):
                    enter()
            setTimeout(later_5, 0)
        document.addEventListener("DOMContentLoaded", on_domcontentloaded)
fn_ghrh()
