# radix: js
# =====================================================================
# Nova: a layout for every Radii Office app (made in Writeout first)! A slim tool dock on the left, floating tool panels, a format capsule that hovers
# over the page, a jump-to-anything palette and a status pill. It is its own interface (nothing here reuses the Office
# ribbon, menus or tiles) and it shares only the commands, so every tool works the same in every layout.
#
# Look: "flat soft" buttons. A button's border is its main color and its fill is a lighter tint of that color.
# Icons: Vadivam first, then Gravity UI Icons, then Lucide (see nova-icons.js and ATTRIBUTIONS.md).
# =====================================================================
def _cbghrh_1():
    js("'use strict'")
    OS = window.OfficeShell
    if not OS:
        return
    ICONS = window.NovaIcons or {}
    def _cbghrh_2(s):
        def _cbghrh_3(c):
            return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;", "'": "&#39;"}[c]
        return String("" if (s == None) else s).replace(regex("[&<>\"']", "g"), _cbghrh_3)
    esc = _cbghrh_2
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
            return OS.ico(name, "nv-ic" + ((" " + cls) if cls else ""))
        # a name Nova has no icon for: the shell's own icon
        if d[0] == "g":
            return ((("<svg class=\"nv-ic nv-g" + ((" " + cls) if cls else "")) + "\" viewBox=\"0 0 16 16\" fill=\"currentColor\" aria-hidden=\"true\">") + d[1]) + "</svg>"
        return ((("<svg class=\"nv-ic" + ((" " + cls) if cls else "")) + "\" viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.8\" stroke-linecap=\"round\" stroke-linejoin=\"round\" aria-hidden=\"true\">") + d[1]) + "</svg>"
    # ---------- the sections of the dock: one color each ----------
    # Writeout and Bitbook name their sections by what you do; every other app uses its own tab names
    SECT_ICON = {"home": "pen", "insert": "plus", "layout": "layout", "references": "book", "review": "review", "view": "eye", "help": "help", "share": "share", "skills": "sparkle", "keydown": "sparkle", "design": "palette", "transitions": "wand", "animations": "wand", "show": "play", "graph": "lines", "latex": "sigma", "calc": "grid", "boards": "grid", "data": "table", "code": "code", "tools": "gear"}
    SECT_NAME = {"home": "Write", "layout": "Page", "references": "Cite"}
    def _cbghrh_4(tab):
        doc = cfg and ((cfg.key == "writeout") or (cfg.key == "bitbook"))
        nm = SECT_NAME[tab.id] if (doc and SECT_NAME[tab.id]) else ("Home" if ((tab.id == "home") and (not doc)) else tab.label)
        return {"name": nm, "icon": "home" if ((not doc) and (tab.id == "home")) else (SECT_ICON[tab.id] or "sparkle"), "c": "var(--nv-primary)"}
    meta = _cbghrh_4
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
        if (not d) or (not sfxOn()):
            return
        try:
            js(r"""sfxCtx = sfxCtx || new (window.AudioContext || window.webkitAudioContext)();""")
            if sfxCtx.state == "suspended":
                sfxCtx.resume()
            const t0 = sfxCtx.currentTime + 0.01
            def _cbghrh_5(n):
                o = sfxCtx.createOscillator()
                g = sfxCtx.createGain()
                o.type = n[3]
                o.frequency.setValueAtTime(n[0], t0 + n[1])
                if n[5]:
                    o.frequency.exponentialRampToValueAtTime(n[5], (t0 + n[1]) + n[2])
                g.gain.setValueAtTime(0.0001, t0 + n[1])
                g.gain.exponentialRampToValueAtTime(n[4] * 0.5, (t0 + n[1]) + 0.008)
                g.gain.exponentialRampToValueAtTime(0.0001, ((t0 + n[1]) + n[2]) + 0.05)
                o.connect(g)
                g.connect(sfxCtx.destination)
                o.start(t0 + n[1])
                o.stop(((t0 + n[1]) + n[2]) + 0.08)
            d.forEach(_cbghrh_5)
        except Exception as e:
            # no sound
            pass
    # the apps' older single click beep (playAeroClickSound) is replaced by these sounds, so the one Settings switch controls all of it
    def silenceOldBeep():
        try:
            def _cbghrh_6():
                pass
            window.playAeroClickSound = _cbghrh_6
        except Exception as e:
            pass
    silenceOldBeep()
    setTimeout(silenceOldBeep, 0)
    setTimeout(silenceOldBeep, 1500)
    def _cbghrh_7(v):
        try:
            localStorage.setItem(SFX_KEY, "1" if v else "0")
        except Exception as e:
            pass
        if v:
            sfxPlay("on")
    window.RadiiSfx = {"play": sfxPlay, "enabled": sfxOn, "set": _cbghrh_7}
    # every tab, dock button, menu and tool gives a soft tick; openers and closers swoosh; switches chirp
    def _cbghrh_8(e):
        if not sfxOn():
            return
        t = e.target.closest and e.target.closest("button, [role=button], .os-tab, select")
        if ((not t) or t.disabled) or t.closest("#radii-calm-menu"):
            return
        now = Date.now()
        if (now - sfxLast) < 60:
            return
        sfxLast = now
        if t.matches(".tw-tab, .nv-d, .os-tab"):
            sfxPlay("close" if t.classList.contains("on") else "open")
        elif t.matches(".tw-morebtn, .nv-arrow, .tw-find, .tw-more"):
            sfxPlay("open")
        else:
            sfxPlay("tick")
    document.addEventListener("click", _cbghrh_8, True)
    def _cbghrh_9(e):
        if (sfxOn() and e.target.matches) and e.target.matches("input[type=checkbox]"):
            sfxPlay("on" if e.target.checked else "off")
    document.addEventListener("change", _cbghrh_9, True)
    def _cbghrh_10(e):
        if ((e.key == "Escape") and sfxOn()) and document.querySelector("#tw-tray:not([hidden]), .nv-pop, .tw-pop"):
            sfxPlay("close")
    document.addEventListener("keydown", _cbghrh_10, True)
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
    def _cbghrh_11(k):
        return (((cfg and cfg.key) or "writeout") + "_nova_") + k
    keyOf = _cbghrh_11
    def _cbghrh_12(it):
        return it.label() if ((typeof(it.label)) == "function") else (it.label or "")
    itemLabel = _cbghrh_12
    def _cbghrh_13(items, out):
        out = out or []
        def _cbghrh_14(it):
            if not it:
                return
            if it.stack:
                flat(it.stack, out)
            elif it.rows:
                def _cbghrh_15(r):
                    flat(r, out)
                it.rows.forEach(_cbghrh_15)
            else:
                out.push(it)
        (items or []).forEach(_cbghrh_14)
        return out
    flat = _cbghrh_13
    def allItems():
        out = []
        def _cbghrh_16(t):
            def _cbghrh_17(g):
                flat(g.items, out)
            t.groups.forEach(_cbghrh_17)
        cfg.tabs.forEach(_cbghrh_16)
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
        def _cbghrh_18():
            p.remove()
        setTimeout(_cbghrh_18, 110)
    def openPop(anchor, items, opts):
        opts = opts or {}
        if popEl and (popAnchor == anchor):
            closePop()
            return
        closePop()
        if not items:
            return
        m = el("div", "nv nv-pop" + ((" " + opts.cls) if opts.cls else ""))
        m.setAttribute("role", "menu")
        m.style.setProperty("--nv-c", ((anchor.closest("[data-nvc]").dataset.nvc if (anchor and anchor.closest("[data-nvc]")) else "") or opts.color) or "var(--nv-primary)")
        def _cbghrh_19(mi):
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
                const g = el("div", "nv-sw" + ((" " + mi.cls) if mi.cls else ""))
                if mi.cols:
                    g.style.gridTemplateColumns = ("repeat(" + mi.cols) + ", 1fr)"
                def _cbghrh_20(sw):
                    const b = el("button", "nv-swb" + ((" " + sw.cls) if sw.cls else ""), sw.html or "")
                    b.type = "button"
                    b.title = sw.title or ""
                    if sw.color:
                        b.style.background = sw.color
                    def _cbghrh_21(e):
                        closePop()
                        run(sw, e)
                    b.addEventListener("click", _cbghrh_21)
                    g.appendChild(b)
                mi.swatches.forEach(_cbghrh_20)
                m.appendChild(g)
                return
            b = el("button", ("nv-pi" + (" on" if mi.checked else "")) + ((" " + mi.cls) if mi.cls else ""))
            b.type = "button"
            b.setAttribute("role", "menuitem")
            b.innerHTML = (((((((("<span class=\"nv-pi-i\">" + (ic("check") if mi.checked else (ic(mi.icon) if mi.icon else ((("<i class=\"nv-dot\" style=\"background:" + esc(mi.dot)) + "\"></i>") if mi.dot else "")))) + "</span>") + "<span class=\"nv-pi-l\"") + (((" style=\"" + esc(mi.style)) + "\"") if mi.style else "")) + ">") + esc(mi.label)) + ((("<small>" + esc(mi.hint)) + "</small>") if mi.hint else "")) + "</span>") + ((("<kbd>" + esc(mi.kbd)) + "</kbd>") if mi.kbd else "")
            if mi.disabled:
                b.disabled = True
            def _cbghrh_22(e):
                closePop()
                run(mi, e)
            b.addEventListener("click", _cbghrh_22)
            m.appendChild(b)
        items.forEach(_cbghrh_19)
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
        if (x + mw) > (window.innerWidth - 8):
            x = Math.max(8, (window.innerWidth - mw) - 8)
        if (y + mh) > (window.innerHeight - 8):
            y = Math.max(8, ((window.innerHeight - mh) - 8) if (opts.side == "right") else ((r.top - mh) - 6))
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
        b = el("button", ("nv-t nv-" + size) + ((" " + it.cls) if it.cls else ""))
        b.type = "button"
        b.title = (it.title or itemLabel(it)) + (((" (" + it.kbd) + ")") if it.kbd else "")
        gi = ("underlineWavy" if (it.glyphCls == "uw") else GLYPH_ICON[it.glyph]) if it.glyph else None
        glyph = ic(gi) if gi else ((((("<b class=\"nv-glyph " + (it.glyphCls or "")) + "\">") + it.glyph) + "</b>") if it.glyph else ic(it.icon))
        lab = (("<span class=\"nv-lab\">" + esc(itemLabel(it)).replace(regex("\\n", "g"), "<br>")) + "</span>") if (it.big or it.sm) else ""
        car = (("<i class=\"nv-car\">" + ic("chevDown")) + "</i>") if ((it.menu and (not it.run)) and (it.big or it.sm)) else ""
        b.innerHTML = ((glyph + lab) + car) + ("<i class=\"nv-cbar\"></i>" if it.bar else "")
        def _cbghrh_23(a):
            return it.menu(a) if ((typeof(it.menu)) == "function") else it.menu
        menuOf = _cbghrh_23
        if it.menu and (not it.run):
            def _cbghrh_24(e):
                openPop(b, menuOf(b))
                e.stopPropagation()
            b.addEventListener("click", _cbghrh_24)
        else:
            def _cbghrh_25(e):
                run(it, e)
                if ((into and into.autoClose) and (not it.keepOpen)) and (not e.shiftKey):
                    closePanel()
            b.addEventListener("click", _cbghrh_25)
        if it.menu and it.run:
            const wrap = el("span", "nv-split nv-sp-" + size)
            const arrow = el("button", "nv-t nv-arrow", ic("chevDown"))
            arrow.type = "button"
            arrow.title = (it.title or itemLabel(it)) + " options"
            def _cbghrh_26(e):
                openPop(arrow, menuOf(arrow))
                e.stopPropagation()
            arrow.addEventListener("click", _cbghrh_26)
            wrap.appendChild(b)
            wrap.appendChild(arrow)
            (into.list or controls).push({"it": it, "el": b, "wrap": wrap})
            return wrap
        (into.list or controls).push({"it": it, "el": b})
        return b
    def buildSelect(it, into):
        wrap = el("label", "nv-field nv-select" + ((" " + it.cls) if it.cls else ""))
        wrap.title = it.title or itemLabel(it)
        s = el("select", "nv-sel")
        if it.width:
            s.style.width = Math.max(64, it.width) + "px"
        def _cbghrh_27(o):
            v = o[0] if Array.isArray(o) else o
            t = o[1] if Array.isArray(o) else o
            op = el("option")
            op.value = v
            op.textContent = t
            if it.fontPreview:
                op.style.fontFamily = v
            s.appendChild(op)
        (it.options() if ((typeof(it.options)) == "function") else it.options).forEach(_cbghrh_27)
        def _cbghrh_28():
            if cfg.keepSelection and (it.sel != False):
                OS.restoreSelection()
            try:
                it.set(s.value)
            except Exception as e:
                console.error(e)
            queueSync()
        s.addEventListener("change", _cbghrh_28)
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
        def _cbghrh_29(v):
            if it.min != None:
                v = Math.max(it.min, v)
            if it.max != None:
                v = Math.min(it.max, v)
            return Math.round(v * 100) / 100
        clamp = _cbghrh_29
        def _cbghrh_30(v):
            if not isFinite(v):
                queueSync()
                return
            v = clamp(v)
            inp.value = String(v)
            if cfg.keepSelection and (it.sel != False):
                OS.restoreSelection()
            try:
                it.set(v)
            except Exception as e:
                console.error(e)
            queueSync()
        commit = _cbghrh_30
        def _cbghrh_31(d):
            cur = parseFloat(inp.value)
            commit((cur if isFinite(cur) else ((Number(it.get()) or 0) if it.get else 0)) + (d * st))
        bump = _cbghrh_31
        def _cbghrh_32():
            bump(-1)
        minus.addEventListener("click", _cbghrh_32)
        def _cbghrh_33():
            bump(1)
        plus.addEventListener("click", _cbghrh_33)
        def _cbghrh_34():
            commit(parseFloat(inp.value.replace(",", ".")))
        inp.addEventListener("change", _cbghrh_34)
        def _cbghrh_35(e):
            if e.key == "Enter":
                e.preventDefault()
                commit(parseFloat(inp.value.replace(",", ".")))
                inp.blur()
                OS.restoreSelection()
            elif (e.key == "ArrowUp") or (e.key == "ArrowDown"):
                e.preventDefault()
                bump(1 if (e.key == "ArrowUp") else (-1))
        inp.addEventListener("keydown", _cbghrh_35)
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
        def _cbghrh_36():
            try:
                it.set(cb.checked)
            except Exception as e:
                console.error(e)
            queueSync()
        cb.addEventListener("change", _cbghrh_36)
        lab.appendChild(cb)
        lab.appendChild(el("i", "nv-switch"))
        lab.appendChild(el("span", None, esc(itemLabel(it))))
        (into.list or controls).push({"it": it, "el": cb, "kind": "check"})
        return lab
    def buildGallery(it, into):
        g = el("div", "nv-gallery" + ((" " + it.cls) if it.cls else ""))
        list = el("div", "nv-gal-list")
        g.appendChild(list)
        def _cbghrh_37():
            list.innerHTML = ""
            def _cbghrh_38(gi):
                b = el("button", "nv-gi" + ((" " + gi.cls) if gi.cls else ""), (((gi.preview or "") + "<span>") + esc(gi.label)) + "</span>")
                b.type = "button"
                b.title = gi.title or gi.label
                b._gi = gi
                def _cbghrh_39(e):
                    run(gi, e)
                    if (into and into.autoClose) and (not e.shiftKey):
                        closePanel()
                b.addEventListener("click", _cbghrh_39)
                list.appendChild(b)
            (it.items() if ((typeof(it.items)) == "function") else it.items).forEach(_cbghrh_38)
        render = _cbghrh_37
        render()
        if it.menu:
            const more = el("button", "nv-t nv-ic", ic("more"))
            more.type = "button"
            more.title = "More"
            def _cbghrh_40(e):
                openPop(more, it.menu(more) if ((typeof(it.menu)) == "function") else it.menu)
                e.stopPropagation()
            more.addEventListener("click", _cbghrh_40)
            g.appendChild(more)
        (into.list or controls).push({"it": it, "el": g, "kind": "gallery", "render": render, "list": list})
        return g
    def buildItem(it, into):
        if (not it) or it.sep:
            return None
        if it.stack:
            const f = document.createDocumentFragment()
            def _cbghrh_41(x):
                n = buildItem(x, into)
                if n:
                    f.appendChild(n)
            it.stack.forEach(_cbghrh_41)
            return f
        if it.rows:
            const f = document.createDocumentFragment()
            def _cbghrh_42(r):
                def _cbghrh_43(x):
                    n = buildItem(x, into)
                    if n:
                        f.appendChild(n)
                r.forEach(_cbghrh_43)
            it.rows.forEach(_cbghrh_42)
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
        if syncQueued or ((not on) and (not twOn)):
            return
        syncQueued = True
        def _cbghrh_44():
            syncQueued = False
            sync()
        requestAnimationFrame(_cbghrh_44)
    def syncControls(list):
        def _cbghrh_45(c):
            it = c.it
            try:
                if it.disabled:
                    const d = not (not it.disabled())
                    if c.el.disabled != d:
                        c.el.disabled = d
                if c.kind == "select":
                    if (document.activeElement != c.el) and it.get:
                        const v = it.get()
                        if (v != None) and (c.el.value != String(v)):
                            def _cbghrh_46(o):
                                return o.value == String(v)
                            if not [].some.call(c.el.options, _cbghrh_46):
                                const op = el("option")
                                op.value = v
                                op.textContent = v
                                c.el.appendChild(op)
                            c.el.value = v
                elif c.kind == "number":
                    if (document.activeElement != c.el) and it.get:
                        const v = it.get()
                        const t = "" if (v == None) else String(Math.round(Number(v) * 100) / 100)
                        if c.el.value != t:
                            c.el.value = t
                elif c.kind == "check":
                    if it.get:
                        c.el.checked = not (not it.get())
                elif c.kind == "gallery":
                    if it.refresh and it.refresh():
                        c.render()
                    def _cbghrh_47(b):
                        b.classList.toggle("on", not (not ((b._gi and b._gi.active) and b._gi.active())))
                    [].forEach.call(c.list.children, _cbghrh_47)
                elif c.kind == "custom":
                    it.sync(c.el)
                else:
                    if it.checked:
                        c.el.classList.toggle("on", not (not it.checked()))
                    if it.bar:
                        const col = it.bar()
                        const bar = c.el.querySelector(".nv-cbar")
                        if bar:
                            bar.style.background = col or "transparent"
                    if ((typeof(it.label)) == "function") and (it.big or it.sm):
                        const sp = c.el.querySelector(".nv-lab")
                        const want = esc(itemLabel(it)).replace(regex("\\n", "g"), "<br>")
                        if sp and (sp.innerHTML != want):
                            sp.innerHTML = want
            except Exception as e:
                pass
        list.forEach(_cbghrh_45)
    def sync():
        if twOn and cfg:
            syncControls(twControls)
            twFoot()
            return
        if (not on) or (not cfg):
            return
        syncControls(controls)
        syncControls(panelControls)
        # contextual tabs (like table tools) show up in the dock only while they apply
        def _cbghrh_48(t):
            b = nodes.dockBtns and nodes.dockBtns[t.id]
            if b and t.contextual:
                const vis = (not (not t.visible())) if t.visible else True
                if b.hidden == vis:
                    b.hidden = not vis
                    if (not vis) and (panelTab == t.id):
                        closePanel()
        cfg.tabs.forEach(_cbghrh_48)
        # title, saved chip, status pill, views and zoom
        dn = nodes.docname
        if dn and (document.activeElement != dn):
            const t = OS.title() or "Untitled"
            if dn.value != t:
                dn.value = t
            dn.size = Math.max(6, Math.min(34, t.length + 1))
        parts = []
        try:
            parts = (cfg.status() or []) if cfg.status else []
        except Exception as e:
            pass
        def _cbghrh_49(p, i):
            return ((("<span class=\"nv-st" + (" first" if (i == 0) else "")) + "\">") + p) + "</span>"
        html = parts.map(_cbghrh_49).join("")
        if nodes.statusL._h != html:
            nodes.statusL._h = html
            nodes.statusL.innerHTML = html
        def _cbghrh_50(v, i):
            b = nodes.views and nodes.views[i]
            if b and v.active:
                b.classList.toggle("on", not (not v.active()))
        (cfg.views or []).forEach(_cbghrh_50)
        if cfg.zoom and nodes.zoomLab:
            nodes.zoomLab.textContent = Math.round(cfg.zoom.get() * 100) + "%"
        pb = nodes.paneBtn
        if (pb and pb._it) and pb._it.checked:
            pb.classList.toggle("on", not (not pb._it.checked()))
        def _cbghrh_51(v):
            return v.icon == "navPane"
        nb = nodes.navBtn
        nv0 = (cfg.views or []).find(_cbghrh_51)
        if (nb and nv0) and nv0.active:
            nb.classList.toggle("on", not (not nv0.active()))
    # ---------- the tool panel (opens from the dock) ----------
    def closePanel(force):
        if not nodes.panel:
            return
        if pinned and (not force):
            return
        closePop()
        panelControls = []
        nodes.panel.hidden = True
        document.body.classList.remove("nv-panel-open")
        if panelTab and nodes.dockBtns[panelTab]:
            nodes.dockBtns[panelTab].classList.remove("on")
        panelTab = None
    def openPanel(tabId):
        def _cbghrh_52(t):
            return t.id == tabId
        tab = cfg.tabs.find(_cbghrh_52)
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
        p.querySelector(".nv-panel-title").innerHTML = ((((ic(sec.icon) + "<span>") + esc(sec.name)) + "</span><small>") + esc(tab.label)) + "</small>"
        into = {"list": panelControls, "autoClose": True}
        def _cbghrh_53(g):
            card = el("section", "nv-card")
            card.appendChild(el("h3", None, esc(g.label or "")))
            grid = el("div", "nv-grid")
            def _cbghrh_54(it):
                n = buildItem(it, into)
                if n:
                    grid.appendChild(n)
            g.items.forEach(_cbghrh_54)
            card.appendChild(grid)
            body.appendChild(card)
        tab.groups.forEach(_cbghrh_53)
        body.scrollTop = 0
        p.classList.remove("nv-in")
        js(r"""void p.offsetWidth;""")
        p.classList.add("nv-in")
        queueSync()
    def setPinned(v):
        pinned = not (not v)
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
        def _cbghrh_55(t):
            sec = meta(t)
            def _cbghrh_56(a, g):
                return a.concat(g.items)
            def _cbghrh_57(it):
                if it.run and (it.label or it.title):
                    out.push({"label": it.title or itemLabel(it), "icon": it.icon or "sparkle", "where": sec.name, "it": it, "c": sec.c})
                elif (it.menu and (it.label or it.title)) and ((typeof(it.menu)) == "function"):
                    out.push({"label": it.title or itemLabel(it), "icon": it.icon or "sparkle", "where": sec.name, "open": it, "c": sec.c})
                if it.gallery and (not it.noIndex):
                    def _cbghrh_58(gi):
                        if gi.run:
                            out.push({"label": gi.title or gi.label, "icon": it.icon or "sparkle", "where": sec.name, "it": gi, "c": sec.c})
                    (it.items() if ((typeof(it.items)) == "function") else it.items).forEach(_cbghrh_58)
            flat(t.groups.reduce(_cbghrh_56, [])).forEach(_cbghrh_57)
        cfg.tabs.forEach(_cbghrh_55)
        def _cbghrh_59(l):
            if l.id != "nova":
                def _cbghrh_60():
                    OS.setLayout(l.id)
                out.push({"label": l.label, "icon": "layout", "where": "Layout", "it": {"run": _cbghrh_60}, "c": "var(--nv-primary)"})
        layoutChoices().forEach(_cbghrh_59)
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
        box.innerHTML = ("<div class=\"nv-pal-in\">" + ic("search")) + "<input type=\"text\" placeholder=\"Jump to anything: a tool, a page, a setting...\" spellcheck=\"false\" autocomplete=\"off\" aria-label=\"Search\"><kbd>esc</kbd></div><div class=\"nv-pal-res\" role=\"listbox\"></div>"
        back.appendChild(box)
        document.body.appendChild(back)
        palEl = back
        inp = box.querySelector("input")
        res = box.querySelector(".nv-pal-res")
        hits = []
        idx = 0
        def _cbghrh_61():
            res.innerHTML = ""
            if not hits.length:
                res.appendChild(el("div", "nv-pal-empty", "Nothing matches that. Try another word!"))
                return
            def _cbghrh_62(h, i):
                b = el("button", "nv-pal-item" + (" kb" if (i == idx) else ""), ((((((("<span class=\"nv-pal-ic\" style=\"--nv-c:" + (h.c or "var(--nv-primary)")) + "\">") + ic(h.icon or "sparkle")) + "</span><span class=\"nv-pal-l\">") + esc(h.label)) + "</span><em>") + esc(h.where or "")) + "</em>")
                b.type = "button"
                b.dataset.i = i
                res.appendChild(b)
            hits.forEach(_cbghrh_62)
        draw = _cbghrh_61
        def _cbghrh_63():
            q = inp.value.trim().toLowerCase()
            list = index
            if q:
                const terms = q.split(regex("\\s+", ""))
                def _cbghrh_64(c):
                    l = c.label.toLowerCase()
                    def _cbghrh_65(t):
                        return (l.indexOf(t) != (-1)) or ((c.where or "").toLowerCase().indexOf(t) != (-1))
                    if not terms.every(_cbghrh_65):
                        return None
                    return {"c": c, "s": 0 if (l.indexOf(q) == 0) else (1 if (l.indexOf(q) != (-1)) else 2)}
                def _cbghrh_66(a, b):
                    return a.s - b.s
                def _cbghrh_67(x):
                    return x.c
                list = index.map(_cbghrh_64).filter(Boolean).sort(_cbghrh_66).map(_cbghrh_67)
                try:
                    if cfg.searchExtra:
                        list = (cfg.searchExtra(q) or []).concat(list)
                except Exception as e:
                    pass
            hits = list.slice(0, 40)
            idx = 0
            draw()
        search = _cbghrh_63
        def _cbghrh_68(i):
            h = hits[i]
            if not h:
                return
            closePalette()
            if h.open:
                def _cbghrh_69(t):
                    return meta(t).name == h.where
                const sec = cfg.tabs.find(_cbghrh_69)
                if sec:
                    openPanel(sec.id)
                return
            if h.it:
                def _cbghrh_70():
                    run(h.it)
                setTimeout(_cbghrh_70, 30)
        go = _cbghrh_68
        inp.addEventListener("input", search)
        def _cbghrh_71(e):
            if e.key == "Escape":
                e.preventDefault()
                closePalette()
            elif (e.key == "ArrowDown") or (e.key == "ArrowUp"):
                e.preventDefault()
                if not hits.length:
                    return
                idx = ((idx + (1 if (e.key == "ArrowDown") else (-1))) + hits.length) % hits.length
                draw()
                const k = res.querySelector(".kb")
                if k:
                    k.scrollIntoView({"block": "nearest"})
            elif e.key == "Enter":
                e.preventDefault()
                go(idx)
        inp.addEventListener("keydown", _cbghrh_71)
        def _cbghrh_72(e):
            e.preventDefault()
        res.addEventListener("mousedown", _cbghrh_72)
        def _cbghrh_73(e):
            b = e.target.closest("[data-i]")
            if b:
                go(+b.dataset.i)
        res.addEventListener("click", _cbghrh_73)
        def _cbghrh_74(e):
            if e.target == back:
                closePalette()
        back.addEventListener("mousedown", _cbghrh_74)
        search()
        inp.focus()
    # ---------- the format capsule: the tools you reach for while writing ----------
    def buildCapsule():
        def _cbghrh_75(t):
            return t.id == "home"
        def _cbghrh_76(t):
            return t.id == "home"
        def _cbghrh_77(t):
            return t.id == "home"
        def _cbghrh_78(t):
            return t.id == "home"
        def _cbghrh_79(a, g):
            return a.concat(g.items)
        items = flat((cfg.tabs.find(_cbghrh_78) or {"groups": []}).groups.reduce(_cbghrh_79, []))
        def _cbghrh_80(fn):
            return items.find(fn)
        by = _cbghrh_80
        def _cbghrh_81(i):
            return i.select and i.fontPreview
        def _cbghrh_82(i):
            return i.number and regex("Font Size", "").test(i.title or "")
        def _cbghrh_83(i):
            return (i.glyph == "B") and regex("^Bold", "").test(i.title or "")
        def _cbghrh_84(i):
            return (i.glyph == "I") and regex("^Italic", "").test(i.title or "")
        def _cbghrh_85(i):
            return (i.glyph == "U") and regex("^Underline", "").test(i.title or "")
        def _cbghrh_86(i):
            return regex("^Strikethrough", "").test(i.title or "")
        def _cbghrh_87(i):
            return i.icon == "fontColor"
        def _cbghrh_88(i):
            return regex("Highlight", "").test(i.title or "") and (not (not i.run))
        def _cbghrh_89(i):
            return i.icon == "aLeft"
        def _cbghrh_90(i):
            return i.icon == "aCenter"
        def _cbghrh_91(i):
            return i.icon == "aRight"
        def _cbghrh_92(i):
            return i.icon == "aJustify"
        def _cbghrh_93(i):
            return i.icon == "bullets"
        def _cbghrh_94(i):
            return i.icon == "numbers"
        def _cbghrh_95(i):
            return i.icon == "outdent"
        def _cbghrh_96(i):
            return i.icon == "indent"
        picks = [by(_cbghrh_81), by(_cbghrh_82), None, by(_cbghrh_83), by(_cbghrh_84), by(_cbghrh_85), by(_cbghrh_86), by(_cbghrh_87), by(_cbghrh_88), None, by(_cbghrh_89), by(_cbghrh_90), by(_cbghrh_91), by(_cbghrh_92), None, by(_cbghrh_93), by(_cbghrh_94), by(_cbghrh_95), by(_cbghrh_96)]
        cap = nodes.capsule
        cap.innerHTML = ""
        inner = el("div", "nv-capsule-in")
        into = {"list": controls}
        def _cbghrh_97(it):
            if it is null:
                if inner.lastChild and (inner.lastChild.className != "nv-csep"):
                    inner.appendChild(el("i", "nv-csep"))
                return
            if not it:
                return
            copy = Object.assign({}, it, {"big": False, "sm": False})
            n = buildItem(copy, into)
            if n:
                inner.appendChild(n)
        picks.forEach(_cbghrh_97)
        more = el("button", "nv-t nv-ic nv-more", ic("sparkle"))
        more.type = "button"
        more.title = "All the writing tools"
        def _cbghrh_98():
            openPanel("home")
        more.addEventListener("click", _cbghrh_98)
        found = picks.filter(Boolean).length
        document.body.classList.toggle("nv-hascap", found > 0)
        if not found:
            cap.innerHTML = ""
            return
        if inner.lastChild and (inner.lastChild.className != "nv-csep"):
            inner.appendChild(el("i", "nv-csep"))
        inner.appendChild(more)
        cap.appendChild(inner)
    # ---------- building and removing Nova ----------
    def dockButton(cls, iconName, label, title):
        b = el("button", ("nv-d " + cls) + (" nv-long" if ((String(label).length > 8) and (String(label).indexOf(" ") < 0)) else ""), ((ic(iconName) + "<span>") + esc(label)) + "</span>")
        b.type = "button"
        b.title = title or label
        return b
    def build():
        nodes.dockBtns = {}
        # dock
        dock = el("nav", "nv nv-dock")
        dock.id = "nv-dock"
        dock.setAttribute("aria-label", "Tools")
        logo = el("button", "nv-logo", ("<img src=\"" + esc(cfg.icon)) + "\" alt=\"\">")
        logo.type = "button"
        logo.title = ("Jump to anything (" + ("⌘" if regex("Mac", "").test(navigator.platform) else "Ctrl+")) + "K)"
        logo.addEventListener("click", openPalette)
        dock.appendChild(logo)
        main = el("div", "nv-dock-main")
        def _cbghrh_99(t):
            sec = meta(t)
            b = dockButton("", sec.icon, sec.name, ((sec.name + ": ") + t.label) + " tools")
            b.dataset.nvc = sec.c
            b.style.setProperty("--nv-c", sec.c)
            if t.contextual:
                b.hidden = not (t.visible() if t.visible else True)
            def _cbghrh_100():
                openPanel(t.id)
            b.addEventListener("click", _cbghrh_100)
            nodes.dockBtns[t.id] = b
            main.appendChild(b)
        cfg.tabs.forEach(_cbghrh_99)
        dock.appendChild(main)
        end = el("div", "nv-dock-end")
        file = dockButton("", "doc", "File", "File: new, open, save, print and export")
        file.style.setProperty("--nv-c", "var(--nv-primary)")
        def _cbghrh_101():
            OS.openBackstage()
        file.addEventListener("click", _cbghrh_101)
        lay = dockButton("", "layout", "Layout", "Switch layout")
        lay.style.setProperty("--nv-c", "var(--nv-primary)")
        def _cbghrh_102(e):
            cur = OS.layout()
            def _cbghrh_103(l):
                def _cbghrh_104():
                    OS.setLayout(l.id)
                return {"label": l.name, "icon": "sparkle" if (l.id == "nova") else ("pen" if (l.id == "classic") else "layout"), "checked": cur == l.id, "run": _cbghrh_104}
            openPop(lay, [{"header": "Layout"}, *layoutChoices().map(_cbghrh_103)], {"side": "right"})
            e.stopPropagation()
        lay.addEventListener("click", _cbghrh_102)
        theme = dockButton("", "sun" if document.body.classList.contains("nv-dark") else "moon", "Theme", "Choose a theme")
        theme.style.setProperty("--nv-c", "var(--nv-primary)")
        theme.classList.add("nv-theme-btn")
        def _cbghrh_105(e):
            def _cbghrh_106(t):
                def _cbghrh_107():
                    setTheme(t[0])
                    theme.querySelector("svg").outerHTML = ic("sun" if document.body.classList.contains("nv-dark") else "moon")
                return {"label": t[1], "icon": t[2], "checked": themeNow() == t[0], "run": _cbghrh_107}
            openPop(theme, [{"header": "Theme"}].concat(THEMES.map(_cbghrh_106)), {"side": "right"})
            e.stopPropagation()
        theme.addEventListener("click", _cbghrh_105)
        set = dockButton("", "gear", "More", "Settings")
        set.style.setProperty("--nv-c", "#64748b")
        def _cbghrh_108():
            OS.openBackstage("settings")
        set.addEventListener("click", _cbghrh_108)
        def _cbghrh_109(b):
            end.appendChild(b)
        [file, lay, theme, set].forEach(_cbghrh_109)
        dock.appendChild(end)
        nodes.dock = dock
        # top bar
        bar = el("header", "nv nv-bar")
        bar.id = "nv-bar"
        dn = el("input", "nv-docname")
        dn.spellcheck = False
        dn.setAttribute("aria-label", "Name")
        nodes.docname = dn
        def _cbghrh_110():
            if cfg.rename:
                try:
                    cfg.rename(dn.value.trim() or "Untitled")
                except Exception as e:
                    console.error(e)
            queueSync()
        dn.addEventListener("change", _cbghrh_110)
        def _cbghrh_111(e):
            if (e.key == "Enter") or (e.key == "Escape"):
                if e.key == "Escape":
                    dn.value = OS.title()
                dn.blur()
                OS.restoreSelection()
        dn.addEventListener("keydown", _cbghrh_111)
        if not cfg.rename:
            dn.readOnly = True
        saved = el("span", "nv-saved", ic("cloud") + "<span>Saved</span>")
        nodes.saved = saved
        left = el("div", "nv-bar-l")
        left.appendChild(dn)
        left.appendChild(saved)
        search = el("button", "nv-search", ((ic("search") + "<span>Jump to anything</span><kbd>") + ("⌘K" if regex("Mac", "").test(navigator.platform) else "Ctrl K")) + "</kbd>")
        search.type = "button"
        search.addEventListener("click", openPalette)
        right = el("div", "nv-bar-r")
        def _cbghrh_112(iconName, title, fn, label):
            b = el("button", "nv-t nv-barbtn" + (" nv-withlab" if label else ""), ic(iconName) + ((("<span>" + esc(label)) + "</span>") if label else ""))
            b.type = "button"
            b.title = title
            b.addEventListener("click", fn)
            return b
        mkBar = _cbghrh_112
        def _cbghrh_113(q):
            def _cbghrh_114(e):
                run(q, e)
            b = mkBar(q.icon, q.title or q.label, _cbghrh_114)
            b.dataset.nvc = "var(--nv-primary)"
            controls.push({"it": q, "el": b})
            right.appendChild(b)
        (cfg.qat or []).forEach(_cbghrh_113)
        def _cbghrh_115():
            if window.RadiiCollab and window.RadiiCollab.open:
                window.RadiiCollab.open("people")
            else:
                OS.toast("Sharing is not ready yet!")
        share = mkBar("share", "Share and chat live", _cbghrh_115, "Share")
        share.classList.add("nv-primary")
        right.appendChild(share)
        def _cbghrh_116(i):
            return regex("Format Pane", "i").test((i.title or itemLabel(i)) or "") and (not (not i.run))
        paneItem = allItems().find(_cbghrh_116)
        if paneItem:
            def _cbghrh_117(e):
                run(paneItem, e)
            const pb = mkBar("brush", "Format pane", _cbghrh_117)
            pb._it = paneItem
            nodes.paneBtn = pb
            right.appendChild(pb)
        def _cbghrh_118(v):
            return v.icon == "navPane"
        navView = (cfg.views or []).find(_cbghrh_118)
        if navView:
            def _cbghrh_119(e):
                run(navView, e)
            const nb = mkBar("panelRight", navView.title or "Navigation", _cbghrh_119)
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
        panel.innerHTML = ((("<header class=\"nv-panel-h\"><div class=\"nv-panel-title\"></div><button type=\"button\" class=\"nv-t nv-ic nv-pin\" title=\"Keep this panel open\">" + ic("pin")) + "</button><button type=\"button\" class=\"nv-t nv-ic nv-x\" title=\"Close\">") + ic("close")) + "</button></header><div class=\"nv-panel-body\"></div>"
        nodes.panel = panel
        nodes.pinBtn = panel.querySelector(".nv-pin")
        def _cbghrh_120():
            setPinned(not pinned)
        nodes.pinBtn.addEventListener("click", _cbghrh_120)
        def _cbghrh_121():
            closePanel(True)
        panel.querySelector(".nv-x").addEventListener("click", _cbghrh_121)
        # status pill
        st = el("footer", "nv nv-status")
        st.id = "nv-status"
        st.innerHTML = (("<div class=\"nv-pill\"><div class=\"nv-status-l\"></div>" + ("<i class=\"nv-csep\"></i><div class=\"nv-views\"></div>" if (cfg.views or []).length else "<div class=\"nv-views\" hidden></div>")) + ("<i class=\"nv-csep\"></i><div class=\"nv-zoom\"></div>" if cfg.zoom else "<div class=\"nv-zoom\" hidden></div>")) + "</div>"
        nodes.status = st
        nodes.statusL = st.querySelector(".nv-status-l")
        nodes.views = []
        vbox = st.querySelector(".nv-views")
        viewIcons = {"navPane": "panelRight", "focus": "focus", "pages": "pages", "web": "web"}
        def _cbghrh_122(v):
            b = el("button", "nv-t nv-ic nv-vb", ic(viewIcons[v.icon] or v.icon))
            b.type = "button"
            b.title = v.title
            def _cbghrh_123(e):
                run(v, e)
            b.addEventListener("click", _cbghrh_123)
            vbox.appendChild(b)
            nodes.views.push(b)
        (cfg.views or []).forEach(_cbghrh_122)
        if cfg.zoom:
            const z = cfg.zoom
            const zb = st.querySelector(".nv-zoom")
            def _cbghrh_124(t, d, title):
                b = el("button", "nv-t nv-ic nv-zb", ic(d))
                b.type = "button"
                b.title = title
                def _cbghrh_125():
                    cur = Math.round(z.get() * 100)
                    z.set((Math.max(z.min or 50, cur - 10) / 100) if (t == "-") else ((Math.min(z.max or 200, cur + 10) / 100) if (t == "+") else 1))
                    queueSync()
                b.addEventListener("click", _cbghrh_125)
                return b
            const mk = _cbghrh_124
            const lab = el("button", "nv-zlab", "100%")
            lab.type = "button"
            lab.title = "Back to 100%"
            def _cbghrh_126():
                z.set(1)
                queueSync()
            lab.addEventListener("click", _cbghrh_126)
            nodes.zoomLab = lab
            zb.appendChild(mk("-", "minus", "Zoom out"))
            zb.appendChild(lab)
            zb.appendChild(mk("+", "plus", "Zoom in"))
        def _cbghrh_127(n):
            document.body.appendChild(n)
        [dock, bar, cap, panel, st].forEach(_cbghrh_127)
        buildCapsule()
        # clicks on Nova buttons never steal the page's text selection
        def _cbghrh_128(root):
            def _cbghrh_129(e):
                if e.target.closest("input, select, textarea, label.nv-check"):
                    return
                if e.target.closest("button"):
                    e.preventDefault()
            root.addEventListener("mousedown", _cbghrh_129)
        [dock, bar, cap, panel, st].forEach(_cbghrh_128)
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
        def _cbghrh_130(t):
            b.classList.toggle("nv-th-" + t, t == id)
        NAMED.forEach(_cbghrh_130)
        b.classList.toggle("nv-calm", CALM.indexOf(id) >= 0)
        b.classList.toggle("nv-dark", (((id == "dark") or (id == "poolside")) or (id == "twilight")) or (id == "graphite"))
        if quiet:
            return
        try:
            localStorage.setItem(keyOf("theme"), id)
            localStorage.setItem(keyOf("dark"), "1" if b.classList.contains("nv-dark") else "0")
        except Exception as e:
            pass
    def setDark(v):
        document.body.classList.toggle("nv-dark", not (not v))
        try:
            localStorage.setItem(keyOf("dark"), "1" if v else "0")
        except Exception as e:
            pass
    # View / Visual / Source: icons instead of emoji, while Nova is on
    MODE_ICON = {"view": ["eye", "View"], "visual": ["pen", "Visual"], "source": ["code", "Source"]}
    def paintModes(restore):
        def _cbghrh_131(b):
            if restore:
                if b.dataset.orig:
                    b.innerHTML = b.dataset.orig
                    del b.dataset.orig
                return
            m = MODE_ICON[b.dataset.m]
            if (not m) or b.dataset.orig:
                return
            b.dataset.orig = b.innerHTML
            b.innerHTML = ((ic(m[0], "nv-mic") + "<span>") + m[1]) + "</span>"
        document.querySelectorAll(".kd-modes [data-m]").forEach(_cbghrh_131)
    # the layouts this app has: Poolside only where the shell carries it (Writeout and Bitbook)
    def layoutChoices():
        out = [{"id": "office", "name": cfg.officeName or "Office", "label": ("Switch to the " + (cfg.officeName or "Office")) + " layout"}]
        if (cfg.key == "writeout") or (cfg.key == "bitbook"):
            out.push({"id": "pool", "name": "Poolside", "label": "Switch to the Poolside layout"})
        out.push({"id": "nova", "name": "Nova", "label": "Switch to the Nova layout"})
        def _cbghrh_132(c):
            out.push({"id": c, "name": c.charAt(0).toUpperCase() + c.slice(1), "label": (("Switch to the " + c.charAt(0).toUpperCase()) + c.slice(1)) + " layout"})
        CALM.forEach(_cbghrh_132)
        out.push({"id": "classic", "name": cfg.app + " Classic", "label": ("Switch to " + cfg.app) + " Classic"})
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
        document.body.style.setProperty("--nv-primary-d", th["accent-d"] or (("color-mix(in srgb, " + (th.accent or "#0284c7")) + " 78%, #000)"))
        document.body.style.setProperty("--nv-primary-l", th["accent-l"] or (("color-mix(in srgb, " + (th.accent or "#0284c7")) + " 14%, #fff)"))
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
        document.body.classList.toggle("nv-dark", (dark == "1") or (((dark is null) and window.matchMedia) and matchMedia("(prefers-color-scheme: dark)").matches))
        savedTheme = None
        try:
            savedTheme = localStorage.getItem(keyOf("theme"))
        except Exception as e:
            pass
        def _cbghrh_133(t):
            return t[0] == savedTheme
        if savedTheme and THEMES.some(_cbghrh_133):
            setTheme(savedTheme, True)
        document.body.classList.add("nv-on")
        build()
        sync()
        def _cbghrh_134():
            if not document.hidden:
                sync()
        timer = setInterval(_cbghrh_134, 1200)
    def leave():
        if not on:
            return
        on = False
        clearInterval(timer)
        closePop()
        closePalette()
        paintModes(True)
        def _cbghrh_135(n):
            n.remove()
        document.querySelectorAll(".nv").forEach(_cbghrh_135)
        document.body.classList.remove("nv-on", "nv-panel-open", "nv-pinned", "nv-dark", "nv-flow", "nv-hascap", "nv-calm", "nv-th-poolside", "nv-th-twilight", "nv-th-graphite", "nv-th-dawn")
        def _cbghrh_136(v):
            document.body.style.removeProperty(v)
        ["--nv-primary", "--nv-primary-d", "--nv-primary-l"].forEach(_cbghrh_136)
        controls = []
        panelControls = []
        panelTab = None
        def _cbghrh_137(k):
            del nodes[k]
        Object.keys(nodes).forEach(_cbghrh_137)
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
        doc = cfg and ((cfg.key == "writeout") or (cfg.key == "bitbook"))
        return TW_NAMES[t.id] if (doc and TW_NAMES[t.id]) else ("Home" if ((t.id == "home") and (not doc)) else t.label)
    def twCloseTray():
        twCloseHost()
        if not tw.tray:
            return
        closePop()
        twControls = []
        tw.tray.hidden = True
        document.body.classList.remove("tw-open")
        if (tw.tabs and twTab) and tw.tabs[twTab]:
            tw.tabs[twTab].classList.remove("on")
        twTab = None
    # a tool, keeping the shape the app gave it: a "stack" is a column of tools, "rows" are lines of tools (Nova flattens them, which put small buttons next to big ones out of line)
    def twItem(it, into):
        if (not it) or it.sep:
            return None
        if it.stack:
            const d = el("div", "tw-stack")
            def _cbghrh_138(x):
                n = twItem(x, into)
                if n:
                    d.appendChild(n)
            it.stack.forEach(_cbghrh_138)
            return d
        if it.rows:
            const d = el("div", "tw-rows")
            def _cbghrh_139(r):
                row = el("div", "tw-row")
                def _cbghrh_140(x):
                    n = twItem(x, into)
                    if n:
                        row.appendChild(n)
                r.forEach(_cbghrh_140)
                d.appendChild(row)
            it.rows.forEach(_cbghrh_139)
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
        def _cbghrh_141(e):
            return {"e": e, "parent": e.parentNode, "next": e.nextSibling}
        spots = extras.map(_cbghrh_141)
        def _cbghrh_142(e):
            grid.appendChild(e)
        extras.forEach(_cbghrh_142)
        def _cbghrh_143():
            def _cbghrh_144(s):
                s.parent.insertBefore(s.e, s.next if (s.next and (s.next.parentNode == s.parent)) else None)
            spots.slice().reverse().forEach(_cbghrh_144)
        m._restore = _cbghrh_143
        m._anchor = anchor
        document.body.appendChild(m)
        r = anchor.getBoundingClientRect()
        w = m.offsetWidth
        h = m.offsetHeight
        m.style.left = Math.max(8, Math.min(r.left, (innerWidth - w) - 8)) + "px"
        m.style.top = Math.max(8, Math.min(r.bottom + 6, (innerHeight - h) - 8)) + "px"
        anchor.classList.add("nv-open")
        twHost = m
        queueSync()
    # a group with a lot of tools (like Font) shows the essentials and folds the rest behind a "More" button
    TW_ESSENTIAL = regex("bold|italic|underline|strike|colou?r|highlight|link|bullet|numbered|align|paste|\\bcut\\b|copy|undo|redo|find|replace|image|table|clear|format", "i")
    def twFold(items):
        if items.querySelector(".nv-gi, .nv-gallery, .nv-custom"):
            return
        # style galleries and custom pickers are not folded
        def _cbghrh_145(e):
            return not e.parentElement.closest(".nv-split, .nv-number, .nv-sel")
        leaves = Array.prototype.filter.call(items.querySelectorAll(".nv-t, .nv-sel, .nv-number, .nv-split, .nv-check"), _cbghrh_145)
        if leaves.length <= 10:
            return
        def _cbghrh_146(e):
            return (((e.title or e.getAttribute("aria-label")) or (e.querySelector("[title]").title if e.querySelector("[title]") else "")) or e.textContent) or ""
        label = _cbghrh_146
        def _cbghrh_147(e):
            return e.matches(".nv-sel, .nv-number") or TW_ESSENTIAL.test(label(e))
        keep = leaves.filter(_cbghrh_147)
        if keep.length > 12:
            keep = keep.slice(0, 12)
        if keep.length < 4:
            keep = leaves.slice(0, 8)
        def _cbghrh_148(e):
            return keep.indexOf(e) < 0
        extra = leaves.filter(_cbghrh_148)
        if not extra.length:
            return
        def _cbghrh_149(e):
            e.classList.add("tw-extra")
        extra.forEach(_cbghrh_149)
        def _cbghrh_150(c):
            def _cbghrh_151(ch):
                return not ch.classList.contains("tw-extra")
            if not Array.prototype.some.call(c.children, _cbghrh_151):
                c.classList.add("tw-extra")
        Array.prototype.slice.call(items.querySelectorAll(".tw-row, .tw-stack, .tw-rows")).reverse().forEach(_cbghrh_150)
        more = el("button", "tw-morebtn", ((ic("more") + "<span>More (") + extra.length) + ")</span>")
        more.type = "button"
        more.title = ("Show the other " + extra.length) + " tools"
        def _cbghrh_152(e):
            e.stopPropagation()
            if twHost and (twHost._anchor == more):
                twCloseHost()
                return
            twOpenHost(more, extra)
        more.addEventListener("click", _cbghrh_152)
        items.appendChild(more)
    def twOpenTray(id):
        def _cbghrh_153(t):
            return t.id == id
        tab = cfg.tabs.find(_cbghrh_153)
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
        def _cbghrh_154(g):
            sec = el("section", "tw-group")
            sec.appendChild(el("h4", None, esc(g.label or "")))
            items = el("div", "tw-items")
            def _cbghrh_155(it):
                n = twItem(it, into)
                if n:
                    items.appendChild(n)
            g.items.forEach(_cbghrh_155)
            twFold(items)
            sec.appendChild(items)
            row.appendChild(sec)
        tab.groups.forEach(_cbghrh_154)
        def _cbghrh_156(l):
            l.innerHTML = l.innerHTML.replace(regex("<br\\s*\\/?>", "g"), " ")
        row.querySelectorAll(".nv-lab").forEach(_cbghrh_156)
        # one line per tool
        tw.tray.hidden = False
        document.body.classList.add("tw-open")
        tw.tray.classList.remove("tw-in")
        js(r"""void tw.tray.offsetWidth;""")
        tw.tray.classList.add("tw-in")
        queueSync()
    def twFoot():
        parts = []
        try:
            parts = (cfg.status() or []) if cfg.status else []
        except Exception as e:
            pass
        def _cbghrh_157(p):
            return ("<span>" + p) + "</span>"
        html = parts.map(_cbghrh_157).join("")
        if tw.foot and (tw.foot._h != html):
            tw.foot._h = html
            tw.foot.innerHTML = html
        t = OS.title() or "Untitled"
        if tw.name and (tw.name.textContent != t):
            tw.name.textContent = t
    # the body classes of the layout: every app except Writeout keeps its own grid (Nova's "flow" mode), so the app's own panes are skinned and offset the same way
    def twClasses(id):
        b = document.body
        if cfg.key != "writeout":
            b.classList.add("os-nova", "nv-flow")
        b.classList.toggle("nv-dark", (id == "twilight") or (id == "graphite"))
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
        logo = el("button", "tw-logo", ("<img src=\"" + esc(cfg.icon)) + "\" alt=\"\">")
        logo.type = "button"
        logo.title = "File: new, open, save, print and export"
        def _cbghrh_158():
            OS.openBackstage()
        logo.addEventListener("click", _cbghrh_158)
        pill.appendChild(logo)
        tw.name = el("span", "tw-name")
        pill.appendChild(tw.name)
        tabs = el("div", "tw-tabs")
        tw.tabs = {}
        def _cbghrh_159(t):
            b = el("button", "tw-tab", esc(twLabel(t)))
            b.type = "button"
            b.title = t.label + " tools"
            if t.contextual:
                b.hidden = not (t.visible() if t.visible else True)
            def _cbghrh_160(e):
                twOpenTray(t.id)
                e.stopPropagation()
            b.addEventListener("click", _cbghrh_160)
            tw.tabs[t.id] = b
            tabs.appendChild(b)
        cfg.tabs.forEach(_cbghrh_159)
        pill.appendChild(tabs)
        find = el("button", "tw-find", ic("search"))
        find.type = "button"
        find.title = ("Jump to anything (" + ("⌘" if regex("Mac", "").test(navigator.platform) else "Ctrl+")) + "K)"
        find.addEventListener("click", openPalette)
        more = el("button", "tw-more", ic("more"))
        more.type = "button"
        more.title = "Layouts and settings"
        def _cbghrh_161(e):
            cur = OS.layout()
            def _cbghrh_162(l):
                def _cbghrh_163():
                    OS.setLayout(l.id)
                return {"label": l.name, "icon": "sparkle" if (l.id == "nova") else ("pen" if (l.id == "classic") else "layout"), "checked": cur == l.id, "run": _cbghrh_163}
            def _cbghrh_164():
                OS.openBackstage("settings")
            openPop(more, [{"header": "Layout"}].concat(layoutChoices().map(_cbghrh_162)).concat([{"sep": True}, {"label": "Settings", "icon": "gear", "run": _cbghrh_164}]), {"side": "bottom"})
            e.stopPropagation()
        more.addEventListener("click", _cbghrh_161)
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
        def _cbghrh_165(e):
            if (not twTab) and (not twHost):
                return
            if e.target.closest("#tw-tray, #tw-pill, .nv-pop"):
                return
            twCloseTray()
        tw.outside = _cbghrh_165
        def _cbghrh_166(e):
            if e.key == "Escape":
                if twHost:
                    twCloseHost()
                elif twTab:
                    twCloseTray()
        tw.esc = _cbghrh_166
        document.addEventListener("mousedown", tw.outside, True)
        document.addEventListener("keydown", tw.esc)
        document.body.classList.add("tw-on")
        paintModes()
        setTimeout(paintModes, 500)
        setTimeout(paintModes, 1500)
        # the Visual | Source switch gets icons too
        twFoot()
        tw.foot.classList.add("tw-in")
        def _cbghrh_167():
            if tw.foot:
                tw.foot.classList.remove("tw-in")
        setTimeout(_cbghrh_167, 900)
        # the chips pop in once, not every time they refresh (e.g. on a mode switch)
        def _cbghrh_168():
            if not document.hidden:
                sync()
        twTimer = setInterval(_cbghrh_168, 1200)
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
        def _cbghrh_169(k):
            if tw[k]:
                tw[k].remove()
                tw[k] = None
        ["pill", "tray", "foot"].forEach(_cbghrh_169)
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
        setTheme(t if ((t == "dark") or (t == "poolside")) else "light", True)
    def _cbghrh_170(e):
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
    window.addEventListener("os-layout", _cbghrh_170)
    def _cbghrh_171(e):
        if (popEl and (not popEl.contains(e.target))) and (not (popAnchor and popAnchor.contains(e.target))):
            closePop()
        if ((((((on and panelTab) and (not pinned)) and nodes.panel) and (not nodes.panel.contains(e.target))) and (not (nodes.dock and nodes.dock.contains(e.target)))) and (not (popEl and popEl.contains(e.target)))) and (not e.target.closest(".os-dlg-back, .nv-pal-back")):
            closePanel(True)
    document.addEventListener("mousedown", _cbghrh_171, True)
    def _cbghrh_172(e):
        if not on:
            return
        if e.key == "Escape":
            if palEl:
                return
            if popEl:
                closePop()
                e.stopPropagation()
                return
            if panelTab and (not document.querySelector(".os-dlg-back")):
                closePanel(True)
                OS.restoreSelection()
    document.addEventListener("keydown", _cbghrh_172, True)
    document.addEventListener("selectionchange", queueSync)
    def _cbghrh_173(e):
        if on and (not e.target.closest(".nv")):
            queueSync()
    document.addEventListener("input", _cbghrh_173, True)
    # the "Saved" chip follows the shell's own flash
    origFlash = OS.flashSaved
    def _cbghrh_174(t):
        try:
            origFlash.apply(this, arguments)
        except Exception as e:
            pass
        if on and nodes.saved:
            nodes.saved.querySelector("span").textContent = t or "Saved"
            nodes.saved.classList.remove("blip")
            js(r"""void nodes.saved.offsetWidth;""")
            nodes.saved.classList.add("blip")
    OS.flashSaved = _cbghrh_174
    origSync = OS.sync
    def _cbghrh_175():
        try:
            origSync.apply(this, arguments)
        except Exception as e:
            pass
        queueSync()
    OS.sync = _cbghrh_175
    def _cbghrh_176():
        closePop()
    window.addEventListener("resize", _cbghrh_176)
    def _cbghrh_177():
        return on
    window.WriteoutNova = {"openPalette": openPalette, "enter": enter, "leave": leave, "open": openPanel, "isOn": _cbghrh_177}
    # if Nova was already the saved layout when this file loaded
    if document.readyState != "loading":
        def _cbghrh_178():
            if (OS.isNova and OS.isNova()) and (not document.body.classList.contains("os-tw")):
                enter()
        setTimeout(_cbghrh_178, 0)
    else:
        def _cbghrh_179():
            def _cbghrh_180():
                if (OS.isNova and OS.isNova()) and (not document.body.classList.contains("os-tw")):
                    enter()
            setTimeout(_cbghrh_180, 0)
        document.addEventListener("DOMContentLoaded", _cbghrh_179)
_cbghrh_1()
