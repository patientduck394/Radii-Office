# radix: js
# =====================================================================
# Nova: a layout for every Radii Office app (made in Writeout first)! A slim tool dock on the left, floating tool panels, a format capsule that hovers
# over the page, a jump-to-anything palette and a status pill. It is its own interface (nothing here reuses the Office
# ribbon, menus or tiles) and it shares only the commands, so every tool works the same in every layout.
#
# Look: "flat soft" buttons. A button's border is its main color and its fill is a lighter tint of that color.
# Icons: Vadivam first, then Gravity UI Icons, then Lucide (see nova-icons.js and ATTRIBUTIONS.md).
# =====================================================================
def _cb2k0m_1():
    js("'use strict'")
    OS = window.OfficeShell
    if not OS:
        return
    ICONS = window.NovaIcons or {}
    def _cb2k0m_2(s):
        def _cb2k0m_3(c):
            return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;", "'": "&#39;"}[c]
        return String("" if (s == None) else s).replace(regex("[&<>\"']", "g"), _cb2k0m_3)
    esc = _cb2k0m_2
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
    def _cb2k0m_4(tab):
        doc = cfg and ((cfg.key == "writeout") or (cfg.key == "bitbook"))
        nm = SECT_NAME[tab.id] if (doc and SECT_NAME[tab.id]) else ("Home" if ((tab.id == "home") and (not doc)) else tab.label)
        return {"name": nm, "icon": "home" if ((not doc) and (tab.id == "home")) else (SECT_ICON[tab.id] or "sparkle"), "c": "var(--nv-primary)"}
    meta = _cb2k0m_4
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
            def _cb2k0m_5(n):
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
            d.forEach(_cb2k0m_5)
        except Exception as e:
            # no sound
            pass
    # the apps' older single click beep (playAeroClickSound) is replaced by these sounds, so the one Settings switch controls all of it
    def silenceOldBeep():
        try:
            def _cb2k0m_6():
                pass
            window.playAeroClickSound = _cb2k0m_6
        except Exception as e:
            pass
    silenceOldBeep()
    setTimeout(silenceOldBeep, 0)
    setTimeout(silenceOldBeep, 1500)
    def _cb2k0m_7(v):
        try:
            localStorage.setItem(SFX_KEY, "1" if v else "0")
        except Exception as e:
            pass
        if v:
            sfxPlay("on")
    window.RadiiSfx = {"play": sfxPlay, "enabled": sfxOn, "set": _cb2k0m_7}
    # every tab, dock button, menu and tool gives a soft tick; openers and closers swoosh; switches chirp
    def _cb2k0m_8(e):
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
    document.addEventListener("click", _cb2k0m_8, True)
    def _cb2k0m_9(e):
        if (sfxOn() and e.target.matches) and e.target.matches("input[type=checkbox]"):
            sfxPlay("on" if e.target.checked else "off")
    document.addEventListener("change", _cb2k0m_9, True)
    def _cb2k0m_10(e):
        if ((e.key == "Escape") and sfxOn()) and document.querySelector("#tw-tray:not([hidden]), .nv-pop, .tw-pop"):
            sfxPlay("close")
    document.addEventListener("keydown", _cb2k0m_10, True)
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
    def _cb2k0m_11(k):
        return (((cfg and cfg.key) or "writeout") + "_nova_") + k
    keyOf = _cb2k0m_11
    def _cb2k0m_12(it):
        return it.label() if ((typeof(it.label)) == "function") else (it.label or "")
    itemLabel = _cb2k0m_12
    def _cb2k0m_13(items, out):
        out = out or []
        def _cb2k0m_14(it):
            if not it:
                return
            if it.stack:
                flat(it.stack, out)
            elif it.rows:
                def _cb2k0m_15(r):
                    flat(r, out)
                it.rows.forEach(_cb2k0m_15)
            else:
                out.push(it)
        (items or []).forEach(_cb2k0m_14)
        return out
    flat = _cb2k0m_13
    def allItems():
        out = []
        def _cb2k0m_16(t):
            def _cb2k0m_17(g):
                flat(g.items, out)
            t.groups.forEach(_cb2k0m_17)
        cfg.tabs.forEach(_cb2k0m_16)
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
        def _cb2k0m_18():
            p.remove()
        setTimeout(_cb2k0m_18, 110)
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
        def _cb2k0m_19(mi):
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
                def _cb2k0m_20(sw):
                    const b = el("button", "nv-swb" + ((" " + sw.cls) if sw.cls else ""), sw.html or "")
                    b.type = "button"
                    b.title = sw.title or ""
                    if sw.color:
                        b.style.background = sw.color
                    def _cb2k0m_21(e):
                        closePop()
                        run(sw, e)
                    b.addEventListener("click", _cb2k0m_21)
                    g.appendChild(b)
                mi.swatches.forEach(_cb2k0m_20)
                m.appendChild(g)
                return
            b = el("button", ("nv-pi" + (" on" if mi.checked else "")) + ((" " + mi.cls) if mi.cls else ""))
            b.type = "button"
            b.setAttribute("role", "menuitem")
            b.innerHTML = (((((((("<span class=\"nv-pi-i\">" + (ic("check") if mi.checked else (ic(mi.icon) if mi.icon else ((("<i class=\"nv-dot\" style=\"background:" + esc(mi.dot)) + "\"></i>") if mi.dot else "")))) + "</span>") + "<span class=\"nv-pi-l\"") + (((" style=\"" + esc(mi.style)) + "\"") if mi.style else "")) + ">") + esc(mi.label)) + ((("<small>" + esc(mi.hint)) + "</small>") if mi.hint else "")) + "</span>") + ((("<kbd>" + esc(mi.kbd)) + "</kbd>") if mi.kbd else "")
            if mi.disabled:
                b.disabled = True
            def _cb2k0m_22(e):
                closePop()
                run(mi, e)
            b.addEventListener("click", _cb2k0m_22)
            m.appendChild(b)
        items.forEach(_cb2k0m_19)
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
        def _cb2k0m_23(a):
            return it.menu(a) if ((typeof(it.menu)) == "function") else it.menu
        menuOf = _cb2k0m_23
        if it.menu and (not it.run):
            def _cb2k0m_24(e):
                openPop(b, menuOf(b))
                e.stopPropagation()
            b.addEventListener("click", _cb2k0m_24)
        else:
            def _cb2k0m_25(e):
                run(it, e)
                if ((into and into.autoClose) and (not it.keepOpen)) and (not e.shiftKey):
                    closePanel()
            b.addEventListener("click", _cb2k0m_25)
        if it.menu and it.run:
            const wrap = el("span", "nv-split nv-sp-" + size)
            const arrow = el("button", "nv-t nv-arrow", ic("chevDown"))
            arrow.type = "button"
            arrow.title = (it.title or itemLabel(it)) + " options"
            def _cb2k0m_26(e):
                openPop(arrow, menuOf(arrow))
                e.stopPropagation()
            arrow.addEventListener("click", _cb2k0m_26)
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
        def _cb2k0m_27(o):
            v = o[0] if Array.isArray(o) else o
            t = o[1] if Array.isArray(o) else o
            op = el("option")
            op.value = v
            op.textContent = t
            if it.fontPreview:
                op.style.fontFamily = v
            s.appendChild(op)
        (it.options() if ((typeof(it.options)) == "function") else it.options).forEach(_cb2k0m_27)
        def _cb2k0m_28():
            if cfg.keepSelection and (it.sel != False):
                OS.restoreSelection()
            try:
                it.set(s.value)
            except Exception as e:
                console.error(e)
            queueSync()
        s.addEventListener("change", _cb2k0m_28)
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
        def _cb2k0m_29(v):
            if it.min != None:
                v = Math.max(it.min, v)
            if it.max != None:
                v = Math.min(it.max, v)
            return Math.round(v * 100) / 100
        clamp = _cb2k0m_29
        def _cb2k0m_30(v):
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
        commit = _cb2k0m_30
        def _cb2k0m_31(d):
            cur = parseFloat(inp.value)
            commit((cur if isFinite(cur) else ((Number(it.get()) or 0) if it.get else 0)) + (d * st))
        bump = _cb2k0m_31
        def _cb2k0m_32():
            bump(-1)
        minus.addEventListener("click", _cb2k0m_32)
        def _cb2k0m_33():
            bump(1)
        plus.addEventListener("click", _cb2k0m_33)
        def _cb2k0m_34():
            commit(parseFloat(inp.value.replace(",", ".")))
        inp.addEventListener("change", _cb2k0m_34)
        def _cb2k0m_35(e):
            if e.key == "Enter":
                e.preventDefault()
                commit(parseFloat(inp.value.replace(",", ".")))
                inp.blur()
                OS.restoreSelection()
            elif (e.key == "ArrowUp") or (e.key == "ArrowDown"):
                e.preventDefault()
                bump(1 if (e.key == "ArrowUp") else (-1))
        inp.addEventListener("keydown", _cb2k0m_35)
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
        def _cb2k0m_36():
            try:
                it.set(cb.checked)
            except Exception as e:
                console.error(e)
            queueSync()
        cb.addEventListener("change", _cb2k0m_36)
        lab.appendChild(cb)
        lab.appendChild(el("i", "nv-switch"))
        lab.appendChild(el("span", None, esc(itemLabel(it))))
        (into.list or controls).push({"it": it, "el": cb, "kind": "check"})
        return lab
    def buildGallery(it, into):
        g = el("div", "nv-gallery" + ((" " + it.cls) if it.cls else ""))
        list = el("div", "nv-gal-list")
        g.appendChild(list)
        def _cb2k0m_37():
            list.innerHTML = ""
            def _cb2k0m_38(gi):
                b = el("button", "nv-gi" + ((" " + gi.cls) if gi.cls else ""), (((gi.preview or "") + "<span>") + esc(gi.label)) + "</span>")
                b.type = "button"
                b.title = gi.title or gi.label
                b._gi = gi
                def _cb2k0m_39(e):
                    run(gi, e)
                    if (into and into.autoClose) and (not e.shiftKey):
                        closePanel()
                b.addEventListener("click", _cb2k0m_39)
                list.appendChild(b)
            (it.items() if ((typeof(it.items)) == "function") else it.items).forEach(_cb2k0m_38)
        render = _cb2k0m_37
        render()
        if it.menu:
            const more = el("button", "nv-t nv-ic", ic("more"))
            more.type = "button"
            more.title = "More"
            def _cb2k0m_40(e):
                openPop(more, it.menu(more) if ((typeof(it.menu)) == "function") else it.menu)
                e.stopPropagation()
            more.addEventListener("click", _cb2k0m_40)
            g.appendChild(more)
        (into.list or controls).push({"it": it, "el": g, "kind": "gallery", "render": render, "list": list})
        return g
    def buildItem(it, into):
        if (not it) or it.sep:
            return None
        if it.stack:
            const f = document.createDocumentFragment()
            def _cb2k0m_41(x):
                n = buildItem(x, into)
                if n:
                    f.appendChild(n)
            it.stack.forEach(_cb2k0m_41)
            return f
        if it.rows:
            const f = document.createDocumentFragment()
            def _cb2k0m_42(r):
                def _cb2k0m_43(x):
                    n = buildItem(x, into)
                    if n:
                        f.appendChild(n)
                r.forEach(_cb2k0m_43)
            it.rows.forEach(_cb2k0m_42)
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
        def _cb2k0m_44():
            syncQueued = False
            sync()
        requestAnimationFrame(_cb2k0m_44)
    def syncControls(list):
        def _cb2k0m_45(c):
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
                            def _cb2k0m_46(o):
                                return o.value == String(v)
                            if not [].some.call(c.el.options, _cb2k0m_46):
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
                    def _cb2k0m_47(b):
                        b.classList.toggle("on", not (not ((b._gi and b._gi.active) and b._gi.active())))
                    [].forEach.call(c.list.children, _cb2k0m_47)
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
        list.forEach(_cb2k0m_45)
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
        def _cb2k0m_48(t):
            b = nodes.dockBtns and nodes.dockBtns[t.id]
            if b and t.contextual:
                const vis = (not (not t.visible())) if t.visible else True
                if b.hidden == vis:
                    b.hidden = not vis
                    if (not vis) and (panelTab == t.id):
                        closePanel()
        cfg.tabs.forEach(_cb2k0m_48)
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
        def _cb2k0m_49(p, i):
            return ((("<span class=\"nv-st" + (" first" if (i == 0) else "")) + "\">") + p) + "</span>"
        html = parts.map(_cb2k0m_49).join("")
        if nodes.statusL._h != html:
            nodes.statusL._h = html
            nodes.statusL.innerHTML = html
        def _cb2k0m_50(v, i):
            b = nodes.views and nodes.views[i]
            if b and v.active:
                b.classList.toggle("on", not (not v.active()))
        (cfg.views or []).forEach(_cb2k0m_50)
        if cfg.zoom and nodes.zoomLab:
            nodes.zoomLab.textContent = Math.round(cfg.zoom.get() * 100) + "%"
        pb = nodes.paneBtn
        if (pb and pb._it) and pb._it.checked:
            pb.classList.toggle("on", not (not pb._it.checked()))
        def _cb2k0m_51(v):
            return v.icon == "navPane"
        nb = nodes.navBtn
        nv0 = (cfg.views or []).find(_cb2k0m_51)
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
        def _cb2k0m_52(t):
            return t.id == tabId
        tab = cfg.tabs.find(_cb2k0m_52)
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
        def _cb2k0m_53(g):
            card = el("section", "nv-card")
            card.appendChild(el("h3", None, esc(g.label or "")))
            grid = el("div", "nv-grid")
            def _cb2k0m_54(it):
                n = buildItem(it, into)
                if n:
                    grid.appendChild(n)
            g.items.forEach(_cb2k0m_54)
            card.appendChild(grid)
            body.appendChild(card)
        tab.groups.forEach(_cb2k0m_53)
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
        def _cb2k0m_55(t):
            sec = meta(t)
            def _cb2k0m_56(a, g):
                return a.concat(g.items)
            def _cb2k0m_57(it):
                if it.run and (it.label or it.title):
                    out.push({"label": it.title or itemLabel(it), "icon": it.icon or "sparkle", "where": sec.name, "it": it, "c": sec.c})
                elif (it.menu and (it.label or it.title)) and ((typeof(it.menu)) == "function"):
                    out.push({"label": it.title or itemLabel(it), "icon": it.icon or "sparkle", "where": sec.name, "open": it, "c": sec.c})
                if it.gallery and (not it.noIndex):
                    def _cb2k0m_58(gi):
                        if gi.run:
                            out.push({"label": gi.title or gi.label, "icon": it.icon or "sparkle", "where": sec.name, "it": gi, "c": sec.c})
                    (it.items() if ((typeof(it.items)) == "function") else it.items).forEach(_cb2k0m_58)
            flat(t.groups.reduce(_cb2k0m_56, [])).forEach(_cb2k0m_57)
        cfg.tabs.forEach(_cb2k0m_55)
        def _cb2k0m_59(l):
            if l.id != "nova":
                def _cb2k0m_60():
                    OS.setLayout(l.id)
                out.push({"label": l.label, "icon": "layout", "where": "Layout", "it": {"run": _cb2k0m_60}, "c": "var(--nv-primary)"})
        layoutChoices().forEach(_cb2k0m_59)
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
        def _cb2k0m_61():
            res.innerHTML = ""
            if not hits.length:
                res.appendChild(el("div", "nv-pal-empty", "Nothing matches that. Try another word!"))
                return
            def _cb2k0m_62(h, i):
                b = el("button", "nv-pal-item" + (" kb" if (i == idx) else ""), ((((((("<span class=\"nv-pal-ic\" style=\"--nv-c:" + (h.c or "var(--nv-primary)")) + "\">") + ic(h.icon or "sparkle")) + "</span><span class=\"nv-pal-l\">") + esc(h.label)) + "</span><em>") + esc(h.where or "")) + "</em>")
                b.type = "button"
                b.dataset.i = i
                res.appendChild(b)
            hits.forEach(_cb2k0m_62)
        draw = _cb2k0m_61
        def _cb2k0m_63():
            q = inp.value.trim().toLowerCase()
            list = index
            if q:
                const terms = q.split(regex("\\s+", ""))
                def _cb2k0m_64(c):
                    l = c.label.toLowerCase()
                    def _cb2k0m_65(t):
                        return (l.indexOf(t) != (-1)) or ((c.where or "").toLowerCase().indexOf(t) != (-1))
                    if not terms.every(_cb2k0m_65):
                        return None
                    return {"c": c, "s": 0 if (l.indexOf(q) == 0) else (1 if (l.indexOf(q) != (-1)) else 2)}
                def _cb2k0m_66(a, b):
                    return a.s - b.s
                def _cb2k0m_67(x):
                    return x.c
                list = index.map(_cb2k0m_64).filter(Boolean).sort(_cb2k0m_66).map(_cb2k0m_67)
                try:
                    if cfg.searchExtra:
                        list = (cfg.searchExtra(q) or []).concat(list)
                except Exception as e:
                    pass
            hits = list.slice(0, 40)
            idx = 0
            draw()
        search = _cb2k0m_63
        def _cb2k0m_68(i):
            h = hits[i]
            if not h:
                return
            closePalette()
            if h.open:
                def _cb2k0m_69(t):
                    return meta(t).name == h.where
                const sec = cfg.tabs.find(_cb2k0m_69)
                if sec:
                    openPanel(sec.id)
                return
            if h.it:
                def _cb2k0m_70():
                    run(h.it)
                setTimeout(_cb2k0m_70, 30)
        go = _cb2k0m_68
        inp.addEventListener("input", search)
        def _cb2k0m_71(e):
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
        inp.addEventListener("keydown", _cb2k0m_71)
        def _cb2k0m_72(e):
            e.preventDefault()
        res.addEventListener("mousedown", _cb2k0m_72)
        def _cb2k0m_73(e):
            b = e.target.closest("[data-i]")
            if b:
                go(+b.dataset.i)
        res.addEventListener("click", _cb2k0m_73)
        def _cb2k0m_74(e):
            if e.target == back:
                closePalette()
        back.addEventListener("mousedown", _cb2k0m_74)
        search()
        inp.focus()
    # ---------- the format capsule: the tools you reach for while writing ----------
    def buildCapsule():
        def _cb2k0m_75(t):
            return t.id == "home"
        def _cb2k0m_76(t):
            return t.id == "home"
        def _cb2k0m_77(t):
            return t.id == "home"
        def _cb2k0m_78(t):
            return t.id == "home"
        def _cb2k0m_79(a, g):
            return a.concat(g.items)
        items = flat((cfg.tabs.find(_cb2k0m_78) or {"groups": []}).groups.reduce(_cb2k0m_79, []))
        def _cb2k0m_80(fn):
            return items.find(fn)
        by = _cb2k0m_80
        def _cb2k0m_81(i):
            return i.select and i.fontPreview
        def _cb2k0m_82(i):
            return i.number and regex("Font Size", "").test(i.title or "")
        def _cb2k0m_83(i):
            return (i.glyph == "B") and regex("^Bold", "").test(i.title or "")
        def _cb2k0m_84(i):
            return (i.glyph == "I") and regex("^Italic", "").test(i.title or "")
        def _cb2k0m_85(i):
            return (i.glyph == "U") and regex("^Underline", "").test(i.title or "")
        def _cb2k0m_86(i):
            return regex("^Strikethrough", "").test(i.title or "")
        def _cb2k0m_87(i):
            return i.icon == "fontColor"
        def _cb2k0m_88(i):
            return regex("Highlight", "").test(i.title or "") and (not (not i.run))
        def _cb2k0m_89(i):
            return i.icon == "aLeft"
        def _cb2k0m_90(i):
            return i.icon == "aCenter"
        def _cb2k0m_91(i):
            return i.icon == "aRight"
        def _cb2k0m_92(i):
            return i.icon == "aJustify"
        def _cb2k0m_93(i):
            return i.icon == "bullets"
        def _cb2k0m_94(i):
            return i.icon == "numbers"
        def _cb2k0m_95(i):
            return i.icon == "outdent"
        def _cb2k0m_96(i):
            return i.icon == "indent"
        picks = [by(_cb2k0m_81), by(_cb2k0m_82), None, by(_cb2k0m_83), by(_cb2k0m_84), by(_cb2k0m_85), by(_cb2k0m_86), by(_cb2k0m_87), by(_cb2k0m_88), None, by(_cb2k0m_89), by(_cb2k0m_90), by(_cb2k0m_91), by(_cb2k0m_92), None, by(_cb2k0m_93), by(_cb2k0m_94), by(_cb2k0m_95), by(_cb2k0m_96)]
        cap = nodes.capsule
        cap.innerHTML = ""
        inner = el("div", "nv-capsule-in")
        into = {"list": controls}
        def _cb2k0m_97(it):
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
        picks.forEach(_cb2k0m_97)
        more = el("button", "nv-t nv-ic nv-more", ic("sparkle"))
        more.type = "button"
        more.title = "All the writing tools"
        def _cb2k0m_98():
            openPanel("home")
        more.addEventListener("click", _cb2k0m_98)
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
        def _cb2k0m_99(t):
            sec = meta(t)
            b = dockButton("", sec.icon, sec.name, ((sec.name + ": ") + t.label) + " tools")
            b.dataset.nvc = sec.c
            b.style.setProperty("--nv-c", sec.c)
            if t.contextual:
                b.hidden = not (t.visible() if t.visible else True)
            def _cb2k0m_100():
                openPanel(t.id)
            b.addEventListener("click", _cb2k0m_100)
            nodes.dockBtns[t.id] = b
            main.appendChild(b)
        cfg.tabs.forEach(_cb2k0m_99)
        dock.appendChild(main)
        end = el("div", "nv-dock-end")
        file = dockButton("", "doc", "File", "File: new, open, save, print and export")
        file.style.setProperty("--nv-c", "var(--nv-primary)")
        def _cb2k0m_101():
            OS.openBackstage()
        file.addEventListener("click", _cb2k0m_101)
        lay = dockButton("", "layout", "Layout", "Switch layout")
        lay.style.setProperty("--nv-c", "var(--nv-primary)")
        def _cb2k0m_102(e):
            cur = OS.layout()
            def _cb2k0m_103(l):
                def _cb2k0m_104():
                    OS.setLayout(l.id)
                return {"label": l.name, "icon": "sparkle" if (l.id == "nova") else ("pen" if (l.id == "classic") else "layout"), "checked": cur == l.id, "run": _cb2k0m_104}
            openPop(lay, [{"header": "Layout"}, *layoutChoices().map(_cb2k0m_103)], {"side": "right"})
            e.stopPropagation()
        lay.addEventListener("click", _cb2k0m_102)
        theme = dockButton("", "sun" if document.body.classList.contains("nv-dark") else "moon", "Theme", "Choose a theme")
        theme.style.setProperty("--nv-c", "var(--nv-primary)")
        theme.classList.add("nv-theme-btn")
        def _cb2k0m_105(e):
            def _cb2k0m_106(t):
                def _cb2k0m_107():
                    setTheme(t[0])
                    theme.querySelector("svg").outerHTML = ic("sun" if document.body.classList.contains("nv-dark") else "moon")
                return {"label": t[1], "icon": t[2], "checked": themeNow() == t[0], "run": _cb2k0m_107}
            openPop(theme, [{"header": "Theme"}].concat(THEMES.map(_cb2k0m_106)), {"side": "right"})
            e.stopPropagation()
        theme.addEventListener("click", _cb2k0m_105)
        set = dockButton("", "gear", "More", "Settings")
        set.style.setProperty("--nv-c", "#64748b")
        def _cb2k0m_108():
            OS.openBackstage("settings")
        set.addEventListener("click", _cb2k0m_108)
        def _cb2k0m_109(b):
            end.appendChild(b)
        [file, lay, theme, set].forEach(_cb2k0m_109)
        dock.appendChild(end)
        nodes.dock = dock
        # top bar
        bar = el("header", "nv nv-bar")
        bar.id = "nv-bar"
        dn = el("input", "nv-docname")
        dn.spellcheck = False
        dn.setAttribute("aria-label", "Name")
        nodes.docname = dn
        def _cb2k0m_110():
            if cfg.rename:
                try:
                    cfg.rename(dn.value.trim() or "Untitled")
                except Exception as e:
                    console.error(e)
            queueSync()
        dn.addEventListener("change", _cb2k0m_110)
        def _cb2k0m_111(e):
            if (e.key == "Enter") or (e.key == "Escape"):
                if e.key == "Escape":
                    dn.value = OS.title()
                dn.blur()
                OS.restoreSelection()
        dn.addEventListener("keydown", _cb2k0m_111)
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
        def _cb2k0m_112(iconName, title, fn, label):
            b = el("button", "nv-t nv-barbtn" + (" nv-withlab" if label else ""), ic(iconName) + ((("<span>" + esc(label)) + "</span>") if label else ""))
            b.type = "button"
            b.title = title
            b.addEventListener("click", fn)
            return b
        mkBar = _cb2k0m_112
        def _cb2k0m_113(q):
            def _cb2k0m_114(e):
                run(q, e)
            b = mkBar(q.icon, q.title or q.label, _cb2k0m_114)
            b.dataset.nvc = "var(--nv-primary)"
            controls.push({"it": q, "el": b})
            right.appendChild(b)
        (cfg.qat or []).forEach(_cb2k0m_113)
        def _cb2k0m_115():
            if window.RadiiCollab and window.RadiiCollab.open:
                window.RadiiCollab.open("people")
            else:
                OS.toast("Sharing is not ready yet!")
        share = mkBar("share", "Share and chat live", _cb2k0m_115, "Share")
        share.classList.add("nv-primary")
        right.appendChild(share)
        def _cb2k0m_116(i):
            return regex("Format Pane", "i").test((i.title or itemLabel(i)) or "") and (not (not i.run))
        paneItem = allItems().find(_cb2k0m_116)
        if paneItem:
            def _cb2k0m_117(e):
                run(paneItem, e)
            const pb = mkBar("brush", "Format pane", _cb2k0m_117)
            pb._it = paneItem
            nodes.paneBtn = pb
            right.appendChild(pb)
        def _cb2k0m_118(v):
            return v.icon == "navPane"
        navView = (cfg.views or []).find(_cb2k0m_118)
        if navView:
            def _cb2k0m_119(e):
                run(navView, e)
            const nb = mkBar("panelRight", navView.title or "Navigation", _cb2k0m_119)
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
        def _cb2k0m_120():
            setPinned(not pinned)
        nodes.pinBtn.addEventListener("click", _cb2k0m_120)
        def _cb2k0m_121():
            closePanel(True)
        panel.querySelector(".nv-x").addEventListener("click", _cb2k0m_121)
        # status pill
        st = el("footer", "nv nv-status")
        st.id = "nv-status"
        st.innerHTML = (("<div class=\"nv-pill\"><div class=\"nv-status-l\"></div>" + ("<i class=\"nv-csep\"></i><div class=\"nv-views\"></div>" if (cfg.views or []).length else "<div class=\"nv-views\" hidden></div>")) + ("<i class=\"nv-csep\"></i><div class=\"nv-zoom\"></div>" if cfg.zoom else "<div class=\"nv-zoom\" hidden></div>")) + "</div>"
        nodes.status = st
        nodes.statusL = st.querySelector(".nv-status-l")
        nodes.views = []
        vbox = st.querySelector(".nv-views")
        viewIcons = {"navPane": "panelRight", "focus": "focus", "pages": "pages", "web": "web"}
        def _cb2k0m_122(v):
            b = el("button", "nv-t nv-ic nv-vb", ic(viewIcons[v.icon] or v.icon))
            b.type = "button"
            b.title = v.title
            def _cb2k0m_123(e):
                run(v, e)
            b.addEventListener("click", _cb2k0m_123)
            vbox.appendChild(b)
            nodes.views.push(b)
        (cfg.views or []).forEach(_cb2k0m_122)
        if cfg.zoom:
            const z = cfg.zoom
            const zb = st.querySelector(".nv-zoom")
            def _cb2k0m_124(t, d, title):
                b = el("button", "nv-t nv-ic nv-zb", ic(d))
                b.type = "button"
                b.title = title
                def _cb2k0m_125():
                    cur = Math.round(z.get() * 100)
                    z.set((Math.max(z.min or 50, cur - 10) / 100) if (t == "-") else ((Math.min(z.max or 200, cur + 10) / 100) if (t == "+") else 1))
                    queueSync()
                b.addEventListener("click", _cb2k0m_125)
                return b
            const mk = _cb2k0m_124
            const lab = el("button", "nv-zlab", "100%")
            lab.type = "button"
            lab.title = "Back to 100%"
            def _cb2k0m_126():
                z.set(1)
                queueSync()
            lab.addEventListener("click", _cb2k0m_126)
            nodes.zoomLab = lab
            zb.appendChild(mk("-", "minus", "Zoom out"))
            zb.appendChild(lab)
            zb.appendChild(mk("+", "plus", "Zoom in"))
        def _cb2k0m_127(n):
            document.body.appendChild(n)
        [dock, bar, cap, panel, st].forEach(_cb2k0m_127)
        buildCapsule()
        # clicks on Nova buttons never steal the page's text selection
        def _cb2k0m_128(root):
            def _cb2k0m_129(e):
                if e.target.closest("input, select, textarea, label.nv-check"):
                    return
                if e.target.closest("button"):
                    e.preventDefault()
            root.addEventListener("mousedown", _cb2k0m_129)
        [dock, bar, cap, panel, st].forEach(_cb2k0m_128)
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
        def _cb2k0m_130(t):
            b.classList.toggle("nv-th-" + t, t == id)
        NAMED.forEach(_cb2k0m_130)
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
        def _cb2k0m_131(b):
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
        document.querySelectorAll(".kd-modes [data-m]").forEach(_cb2k0m_131)
    # the layouts this app has: Poolside only where the shell carries it (Writeout and Bitbook)
    def layoutChoices():
        out = [{"id": "office", "name": cfg.officeName or "Office", "label": ("Switch to the " + (cfg.officeName or "Office")) + " layout"}]
        if (cfg.key == "writeout") or (cfg.key == "bitbook"):
            out.push({"id": "pool", "name": "Poolside", "label": "Switch to the Poolside layout"})
        out.push({"id": "nova", "name": "Nova", "label": "Switch to the Nova layout"})
        def _cb2k0m_132(c):
            out.push({"id": c, "name": c.charAt(0).toUpperCase() + c.slice(1), "label": (("Switch to the " + c.charAt(0).toUpperCase()) + c.slice(1)) + " layout"})
        CALM.forEach(_cb2k0m_132)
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
        def _cb2k0m_133(t):
            return t[0] == savedTheme
        if savedTheme and THEMES.some(_cb2k0m_133):
            setTheme(savedTheme, True)
        document.body.classList.add("nv-on")
        build()
        sync()
        def _cb2k0m_134():
            if not document.hidden:
                sync()
        timer = setInterval(_cb2k0m_134, 1200)
    def leave():
        if not on:
            return
        on = False
        clearInterval(timer)
        closePop()
        closePalette()
        paintModes(True)
        def _cb2k0m_135(n):
            n.remove()
        document.querySelectorAll(".nv").forEach(_cb2k0m_135)
        document.body.classList.remove("nv-on", "nv-panel-open", "nv-pinned", "nv-dark", "nv-flow", "nv-hascap", "nv-calm", "nv-th-poolside", "nv-th-twilight", "nv-th-graphite", "nv-th-dawn")
        def _cb2k0m_136(v):
            document.body.style.removeProperty(v)
        ["--nv-primary", "--nv-primary-d", "--nv-primary-l"].forEach(_cb2k0m_136)
        controls = []
        panelControls = []
        panelTab = None
        def _cb2k0m_137(k):
            del nodes[k]
        Object.keys(nodes).forEach(_cb2k0m_137)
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
            def _cb2k0m_138(x):
                n = twItem(x, into)
                if n:
                    d.appendChild(n)
            it.stack.forEach(_cb2k0m_138)
            return d
        if it.rows:
            const d = el("div", "tw-rows")
            def _cb2k0m_139(r):
                row = el("div", "tw-row")
                def _cb2k0m_140(x):
                    n = twItem(x, into)
                    if n:
                        row.appendChild(n)
                r.forEach(_cb2k0m_140)
                d.appendChild(row)
            it.rows.forEach(_cb2k0m_139)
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
        def _cb2k0m_141(e):
            return {"e": e, "parent": e.parentNode, "next": e.nextSibling}
        spots = extras.map(_cb2k0m_141)
        def _cb2k0m_142(e):
            grid.appendChild(e)
        extras.forEach(_cb2k0m_142)
        def _cb2k0m_143():
            def _cb2k0m_144(s):
                s.parent.insertBefore(s.e, s.next if (s.next and (s.next.parentNode == s.parent)) else None)
            spots.slice().reverse().forEach(_cb2k0m_144)
        m._restore = _cb2k0m_143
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
        def _cb2k0m_145(e):
            return not e.parentElement.closest(".nv-split, .nv-number, .nv-sel")
        leaves = Array.prototype.filter.call(items.querySelectorAll(".nv-t, .nv-sel, .nv-number, .nv-split, .nv-check"), _cb2k0m_145)
        if leaves.length <= 10:
            return
        def _cb2k0m_146(e):
            return (((e.title or e.getAttribute("aria-label")) or (e.querySelector("[title]").title if e.querySelector("[title]") else "")) or e.textContent) or ""
        label = _cb2k0m_146
        def _cb2k0m_147(e):
            return e.matches(".nv-sel, .nv-number") or TW_ESSENTIAL.test(label(e))
        keep = leaves.filter(_cb2k0m_147)
        if keep.length > 12:
            keep = keep.slice(0, 12)
        if keep.length < 4:
            keep = leaves.slice(0, 8)
        def _cb2k0m_148(e):
            return keep.indexOf(e) < 0
        extra = leaves.filter(_cb2k0m_148)
        if not extra.length:
            return
        def _cb2k0m_149(e):
            e.classList.add("tw-extra")
        extra.forEach(_cb2k0m_149)
        def _cb2k0m_150(c):
            def _cb2k0m_151(ch):
                return not ch.classList.contains("tw-extra")
            if not Array.prototype.some.call(c.children, _cb2k0m_151):
                c.classList.add("tw-extra")
        Array.prototype.slice.call(items.querySelectorAll(".tw-row, .tw-stack, .tw-rows")).reverse().forEach(_cb2k0m_150)
        more = el("button", "tw-morebtn", ((ic("more") + "<span>More (") + extra.length) + ")</span>")
        more.type = "button"
        more.title = ("Show the other " + extra.length) + " tools"
        def _cb2k0m_152(e):
            e.stopPropagation()
            if twHost and (twHost._anchor == more):
                twCloseHost()
                return
            twOpenHost(more, extra)
        more.addEventListener("click", _cb2k0m_152)
        items.appendChild(more)
    def twOpenTray(id):
        def _cb2k0m_153(t):
            return t.id == id
        tab = cfg.tabs.find(_cb2k0m_153)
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
        def _cb2k0m_154(g):
            sec = el("section", "tw-group")
            sec.appendChild(el("h4", None, esc(g.label or "")))
            items = el("div", "tw-items")
            def _cb2k0m_155(it):
                n = twItem(it, into)
                if n:
                    items.appendChild(n)
            g.items.forEach(_cb2k0m_155)
            twFold(items)
            sec.appendChild(items)
            row.appendChild(sec)
        tab.groups.forEach(_cb2k0m_154)
        def _cb2k0m_156(l):
            l.innerHTML = l.innerHTML.replace(regex("-\\s*<br\\s*\\/?>\\s*", "g"), "-").replace(regex("<br\\s*\\/?>", "g"), " ")
        row.querySelectorAll(".nv-lab").forEach(_cb2k0m_156)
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
        def _cb2k0m_157(p):
            return ("<span>" + p) + "</span>"
        html = parts.map(_cb2k0m_157).join("")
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
        def _cb2k0m_158():
            OS.openBackstage()
        logo.addEventListener("click", _cb2k0m_158)
        pill.appendChild(logo)
        tw.name = el("span", "tw-name")
        tw.name.title = "Drag to move the toolbar: top, bottom, left or right"
        pill.appendChild(tw.name)
        tabs = el("div", "tw-tabs")
        tw.tabs = {}
        def _cb2k0m_159(t):
            b = el("button", "tw-tab", ((("<span class=\"tw-tl\">" + esc(twLabel(t))) + "</span><span class=\"tw-ti\">") + ic(meta(t).icon)) + "</span>")
            b.type = "button"
            b.title = t.label + " tools"
            b.setAttribute("aria-label", t.label + " tools")
            if t.contextual:
                b.hidden = not (t.visible() if t.visible else True)
            def _cb2k0m_160(e):
                twOpenTray(t.id)
                e.stopPropagation()
            b.addEventListener("click", _cb2k0m_160)
            tw.tabs[t.id] = b
            tabs.appendChild(b)
        cfg.tabs.forEach(_cb2k0m_159)
        pill.appendChild(tabs)
        find = el("button", "tw-find", ic("search"))
        find.type = "button"
        find.title = ("Jump to anything (" + ("⌘" if regex("Mac", "").test(navigator.platform) else "Ctrl+")) + "K)"
        find.addEventListener("click", openPalette)
        more = el("button", "tw-more", ic("more"))
        more.type = "button"
        more.title = "Layouts and settings"
        def _cb2k0m_161(e):
            cur = OS.layout()
            def _cb2k0m_162(l):
                def _cb2k0m_163():
                    OS.setLayout(l.id)
                return {"label": l.name, "icon": "sparkle" if (l.id == "nova") else ("pen" if (l.id == "classic") else "layout"), "checked": cur == l.id, "run": _cb2k0m_163}
            def _cb2k0m_164():
                if window.kdApplyDarkDoc:
                    kdApplyDarkDoc("off")
            def _cb2k0m_165():
                if window.kdApplyDarkDoc:
                    kdApplyDarkDoc("on")
            def _cb2k0m_166():
                if window.kdApplyDarkDoc:
                    kdApplyDarkDoc("tint")
            def _cb2k0m_167():
                dkPlacePill("t")
            def _cb2k0m_168():
                dkPlacePill("l")
            def _cb2k0m_169():
                dkPlacePill("r")
            def _cb2k0m_170():
                OS.openBackstage("settings")
            openPop(more, [{"header": "Layout"}].concat(layoutChoices().map(_cb2k0m_162)).concat([{"sep": True}, {"label": "Themes...", "icon": "sparkle", "run": ctOpen}, {"sep": True}, {"header": "Dark document"}, {"label": "Off", "checked": window.kdDarkDoc == "off", "run": _cb2k0m_164}, {"label": "On", "checked": window.kdDarkDoc == "on", "run": _cb2k0m_165}, {"label": "On, tinted to the theme", "checked": window.kdDarkDoc == "tint", "run": _cb2k0m_166}, {"sep": True}, {"header": "Taskbar"}, {"label": "On top", "icon": "layout", "checked": (dk.row == "t") or (dk.row == "b"), "run": _cb2k0m_167}, {"label": "Left, as a sidebar of icons", "icon": "layout", "checked": dk.row == "l", "run": _cb2k0m_168}, {"label": "Right, as a sidebar of icons", "icon": "layout", "checked": dk.row == "r", "run": _cb2k0m_169}, {"sep": True}, {"label": "Reset the arrangement", "icon": "reset", "run": dkReset}, {"sep": True}, {"label": "Settings", "icon": "gear", "run": _cb2k0m_170}]), {"side": "bottom"})
            e.stopPropagation()
        more.addEventListener("click", _cb2k0m_161)
        pill.appendChild(find)
        pill.appendChild(more)
        pill.title = "Drag me to the left or right edge of the screen to make me a sidebar of icons!"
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
        def _cb2k0m_171(e):
            if (not twTab) and (not twHost):
                return
            if e.target.closest("#tw-tray, #tw-pill, .nv-pop"):
                return
            twCloseTray()
        tw.outside = _cb2k0m_171
        def _cb2k0m_172(e):
            if e.key == "Escape":
                if twHost:
                    twCloseHost()
                elif twTab:
                    twCloseTray()
        tw.esc = _cb2k0m_172
        document.addEventListener("mousedown", tw.outside, True)
        document.addEventListener("keydown", tw.esc)
        document.body.classList.add("tw-on")
        dkLoad()
        dkClasses()
        paintModes()
        setTimeout(paintModes, 500)
        setTimeout(paintModes, 1500)
        # the Visual | Source switch gets icons too
        twFoot()
        tw.foot.classList.add("tw-in")
        def _cb2k0m_173():
            if tw.foot:
                tw.foot.classList.remove("tw-in")
        setTimeout(_cb2k0m_173, 900)
        # the chips pop in once, not every time they refresh (e.g. on a mode switch)
        def _cb2k0m_174():
            if not document.hidden:
                sync()
        twTimer = setInterval(_cb2k0m_174, 1200)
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
        dkStop()
        ctClose()
        def _cb2k0m_175(c):
            if regex("^tw-(p|f|m|side|row)-", "").test(c):
                document.body.classList.remove(c)
        Array.prototype.slice.call(document.body.classList).forEach(_cb2k0m_175)
        ctClear()
        def _cb2k0m_176(k):
            if tw[k]:
                tw[k].remove()
                tw[k] = None
        ["pill", "tray", "foot"].forEach(_cb2k0m_176)
        document.body.classList.remove("tw-on", "tw-open")
        paintModes(True)
    # =====================================================================
    # Themes of your own, and arranging the screen (Twilight, Graphite and Dawn)
    # - "My themes": pick 5 colors, a roundness and a font; saved in this browser (<app>_nova_themes), one is active at a time (<app>_nova_palette)
    # - "Arrange the screen": drag the tool pill, the sidebar, the status chips and the Visual | Source switch to the edges you like
    # =====================================================================
    CT_FONTS = {"inter": ["Inter", "\"Inter\", \"Segoe UI Variable Text\", system-ui, -apple-system, \"Helvetica Neue\", sans-serif"], "rounded": ["Rounded", "ui-rounded, \"SF Pro Rounded\", \"Hiragino Maru Gothic ProN\", \"Arial Rounded MT Bold\", Nunito, system-ui, sans-serif"], "serif": ["Serif", "\"Iowan Old Style\", \"Palatino Linotype\", Georgia, \"Times New Roman\", serif"], "mono": ["Mono", "ui-monospace, \"JetBrains Mono\", \"SF Mono\", Menlo, Consolas, monospace"]}
    CT_BASE = {"twilight": {"dark": True, "desk": "#151824", "card": "#1d2132", "ink": "#dfe3f0", "line": "#2c3248", "accent": "#8aa4ff"}, "graphite": {"dark": True, "desk": "#141516", "card": "#1d1e20", "ink": "#e4e5e7", "line": "#2d2e31", "accent": "#d6a35c"}, "dawn": {"dark": False, "desk": "#efebe4", "card": "#fffdf9", "ink": "#2b2a28", "line": "#e3ded4", "accent": "#3f7d8c"}}
    CT_KEYS = ["desk", "card", "ink", "line", "accent"]
    CT_LABELS = {"desk": "Background", "card": "Cards", "ink": "Text", "line": "Lines", "accent": "Accent"}
    CT_VARS = ["--tw-desk", "--tw-card", "--tw-ink", "--tw-dim", "--tw-line", "--tw-hover", "--tw-accent", "--tw-scheme", "--tw-font", "--tw-r"]
    HEX6 = regex("^#[0-9a-f]{6}$", "i")
    def ctClean(t):
        # a safe theme, or null when it is not a theme
        if (not t) or ((typeof(t)) != "object"):
            return None
        o = {"id": String(t.id or "").replace(regex("[^a-z0-9_-]", "gi"), "").slice(0, 24) or ("c" + Date.now().toString(36)), "name": String(t.name or "My theme").replace(regex("[<>]", "g"), "").slice(0, 30) or "My theme", "dark": not (not t.dark), "radius": Math.max(0, Math.min(28, Math.round(Number(t.radius)) or 0)), "font": t.font if CT_FONTS[t.font] else "inter"}
        if t.radius == undefined:
            o.radius = 18
        cfor let i = 0; i < CT_KEYS.length; i += 1:
            const k = CT_KEYS[i]
            if not HEX6.test(String(t[k])):
                return None
            o[k] = String(t[k]).toLowerCase()
        return o
    def ctList():
        try:
            return (JSON.parse(localStorage.getItem(keyOf("themes")) or "[]") or []).map(ctClean).filter(Boolean)
        except Exception as e:
            return []
    def ctStore(list):
        try:
            localStorage.setItem(keyOf("themes"), JSON.stringify(list))
        except Exception as e:
            pass
    def ctPaletteGet():
        try:
            return JSON.parse(localStorage.getItem(keyOf("palette")) or "null")
        except Exception as e:
            return None
    def ctPaletteSet(v):
        try:
            if v:
                localStorage.setItem(keyOf("palette"), JSON.stringify(v))
            else:
                localStorage.removeItem(keyOf("palette"))
        except Exception as e:
            pass
    def ctClear():
        b = document.body
        b.classList.remove("tw-custom")
        def _cb2k0m_177(v):
            b.style.removeProperty(v)
        CT_VARS.forEach(_cb2k0m_177)
    def ctApply(t):
        b = document.body
        def _cb2k0m_178(c):
            b.classList.remove("tw-" + c)
        CALM.forEach(_cb2k0m_178)
        b.classList.add("tw-custom")
        b.classList.toggle("nv-dark", not (not t.dark))
        def _cb2k0m_179(k, v):
            b.style.setProperty(k, v)
        set = _cb2k0m_179
        set("--tw-desk", t.desk)
        set("--tw-card", t.card)
        set("--tw-ink", t.ink)
        set("--tw-line", t.line)
        set("--tw-accent", t.accent)
        set("--tw-dim", ((("color-mix(in srgb, " + t.ink) + " 58%, ") + t.card) + ")")
        set("--tw-hover", ("color-mix(in srgb, " + t.accent) + " 14%, transparent)")
        set("--tw-scheme", "dark" if t.dark else "light")
        set("--tw-font", CT_FONTS[t.font][1])
        set("--tw-r", t.radius + "px")
    # runs whenever one of the three layouts is shown: your theme wins only on the layout it was picked on
    def ctReapply(layoutId):
        p = ctPaletteGet()
        def _cb2k0m_180(x):
            return x.id == p.id
        t = ctList().filter(_cb2k0m_180)[0] if (p and (p.layout == layoutId)) else None
        if t:
            ctApply(t)
            return
        ctClear()
        if p:
            ctPaletteSet(None)
        if CALM.indexOf(layoutId) >= 0:
            def _cb2k0m_181(c):
                document.body.classList.toggle("tw-" + c, c == layoutId)
            CALM.forEach(_cb2k0m_181)
            document.body.classList.toggle("nv-dark", (layoutId == "twilight") or (layoutId == "graphite"))
    # pick a theme: a preset is its own layout, one of yours sits on Twilight (or the calm layout you are in)
    def ctUse(t):
        cur = OS.layout()
        if t.preset:
            ctPaletteSet(None)
            if cur == t.preset:
                ctReapply(cur)
            else:
                OS.setLayout(t.preset)
            return
        lay = cur if (CALM.indexOf(cur) >= 0) else "twilight"
        ctPaletteSet({"id": t.id, "layout": lay})
        if cur == lay:
            ctApply(t)
        else:
            OS.setLayout(lay)
    ctDlg = None
    def ctClose():
        if not ctDlg:
            return
        d = ctDlg
        ctDlg = None
        document.removeEventListener("keydown", d._esc, True)
        d.classList.add("tw-out")
        def _cb2k0m_182():
            d.remove()
        setTimeout(_cb2k0m_182, 220)
    def ctPreview(t):
        # a small picture of a theme
        p = el("div", "ct-prev")
        p.style.background = t.desk
        p.innerHTML = ((((((((((((("<i class=\"ct-pc\" style=\"background:" + t.card) + ";border-color:") + t.line) + ";border-radius:") + Math.round(t.radius * 0.5)) + "px\"><b style=\"background:") + t.ink) + "\"></b><b style=\"background:") + t.ink) + ";width:60%;opacity:.5\"></b><u style=\"background:") + t.accent) + ";border-radius:") + Math.round(t.radius * 0.4)) + "px\"></u></i>"
        return p
    def ctOpen():
        ctClose()
        twCloseTray()
        closePop()
        back = el("div", "tw-dlg-back")
        box = el("div", "tw-dlg")
        back.appendChild(box)
        document.body.appendChild(back)
        ctDlg = back
        def _cb2k0m_183(e):
            if e.key == "Escape":
                e.stopPropagation()
                if box._cancel:
                    box._cancel()
                else:
                    ctClose()
        back._esc = _cb2k0m_183
        document.addEventListener("keydown", back._esc, True)
        def _cb2k0m_184(e):
            if e.target == back:
                if box._cancel:
                    box._cancel()
                else:
                    ctClose()
        back.addEventListener("mousedown", _cb2k0m_184)
        def _cb2k0m_185(title, onClose):
            h = el("div", "ct-head")
            h.appendChild(el("h3", None, esc(title)))
            x = el("button", "ct-x", ic("close"))
            x.type = "button"
            x.title = "Close"
            x.addEventListener("click", onClose)
            h.appendChild(x)
            return h
        head = _cb2k0m_185
        def list():
            box.innerHTML = ""
            box._cancel = None
            back.classList.remove("ct-editing")
            box.appendChild(head("Themes", ctClose))
            box.appendChild(el("p", "ct-sub", "Pick a look, or make your own with your own colors, roundness and font."))
            grid = el("div", "ct-grid")
            box.appendChild(grid)
            p = ctPaletteGet()
            cur = OS.layout()
            def _cb2k0m_186(x):
                return x.id == p.id
            activeId = p.id if ((p and (p.layout == cur)) and ctList().some(_cb2k0m_186)) else (cur if (CALM.indexOf(cur) >= 0) else "")
            i = 0
            def _cb2k0m_187(t, preset):
                b = el("div", "ct-card" + (" on" if (activeId == (t.preset if preset else t.id)) else ""))
                js(r"""b.style.setProperty('--i', i++);""")
                b.tabIndex = 0
                b.setAttribute("role", "button")
                b.appendChild(ctPreview(t))
                n = el("div", "ct-name", esc(t.name))
                b.appendChild(n)
                def _cb2k0m_188():
                    ctUse(t)
                    list()
                pick = _cb2k0m_188
                b.addEventListener("click", pick)
                def _cb2k0m_189(e):
                    if (e.key == "Enter") or (e.key == " "):
                        e.preventDefault()
                        pick()
                b.addEventListener("keydown", _cb2k0m_189)
                if not preset:
                    const ed = el("button", "ct-edit", ic("pen"))
                    ed.type = "button"
                    ed.title = "Edit this theme"
                    def _cb2k0m_190(e):
                        e.stopPropagation()
                        edit(t)
                    ed.addEventListener("click", _cb2k0m_190)
                    b.appendChild(ed)
                grid.appendChild(b)
            card = _cb2k0m_187
            def _cb2k0m_191(c):
                card(Object.assign({"preset": c, "name": c.charAt(0).toUpperCase() + c.slice(1), "radius": 18, "font": "inter"}, CT_BASE[c]), True)
            CALM.forEach(_cb2k0m_191)
            def _cb2k0m_192(t):
                card(t, False)
            ctList().forEach(_cb2k0m_192)
            add = el("button", "ct-card ct-new", "<span>+</span><div class=\"ct-name\">New theme</div>")
            add.type = "button"
            js(r"""add.style.setProperty('--i', i++);""")
            def _cb2k0m_193():
                base = Object.assign({}, CT_BASE[cur if (CALM.indexOf(cur) >= 0) else "twilight"])
                edit(Object.assign({"id": "c" + Date.now().toString(36), "name": "My theme " + (ctList().length + 1), "radius": 18, "font": "inter", "isNew": True}, base))
            add.addEventListener("click", _cb2k0m_193)
            grid.appendChild(add)
            row = el("div", "ct-foot")
            imp = el("button", "ct-btn", "Import a theme")
            imp.type = "button"
            def _cb2k0m_194():
                ta = el("textarea", "ct-ta")
                ta.placeholder = "Paste a theme here"
                ta.rows = 4
                go = el("button", "ct-btn ct-pri", "Add it")
                go.type = "button"
                def _cb2k0m_195():
                    t = None
                    try:
                        t = ctClean(JSON.parse(ta.value))
                    except Exception as e:
                        pass
                    if not t:
                        ta.classList.add("ct-bad")
                        def _cb2k0m_196():
                            ta.classList.remove("ct-bad")
                        setTimeout(_cb2k0m_196, 600)
                        return
                    t.id = "c" + Date.now().toString(36)
                    l = ctList()
                    l.push(t)
                    ctStore(l)
                    list()
                go.addEventListener("click", _cb2k0m_195)
                imp.replaceWith(ta)
                row.appendChild(go)
                ta.focus()
            imp.addEventListener("click", _cb2k0m_194)
            row.appendChild(imp)
            box.appendChild(row)
        def edit(t0):
            draft = Object.assign({}, t0)
            del draft.isNew
            before = ctPaletteGet()
            box.innerHTML = ""
            back.classList.add("ct-editing")
            def _cb2k0m_197():
                ctApply(draft)
                pv = box.querySelector(".ct-prev")
                if pv:
                    pv.replaceWith(ctPreview(draft))
            live = _cb2k0m_197
            def _cb2k0m_198():
                ctPaletteSet(before)
                ctReapply(OS.layout())
                list()
            cancel = _cb2k0m_198
            box._cancel = cancel
            box.appendChild(head("New theme" if t0.isNew else "Edit theme", cancel))
            body = el("div", "ct-edit-body")
            box.appendChild(body)
            left = el("div", "ct-form")
            right = el("div", "ct-side")
            body.appendChild(left)
            body.appendChild(right)
            name = el("input", "ct-in")
            name.value = draft.name
            name.maxLength = 30
            name.setAttribute("aria-label", "Theme name")
            def _cb2k0m_199():
                draft.name = name.value
            name.addEventListener("input", _cb2k0m_199)
            left.appendChild(el("label", "ct-l", "Name"))
            left.appendChild(name)
            seg = el("div", "ct-seg")
            def _cb2k0m_200(o):
                b = el("button", "on" if (draft.dark == o[1]) else "", o[0])
                b.type = "button"
                def _cb2k0m_201():
                    draft.dark = o[1]
                    def _cb2k0m_202(x):
                        x.classList.toggle("on", x == b)
                    seg.querySelectorAll("button").forEach(_cb2k0m_202)
                    live()
                b.addEventListener("click", _cb2k0m_201)
                seg.appendChild(b)
            [["Light", False], ["Dark", True]].forEach(_cb2k0m_200)
            left.appendChild(el("label", "ct-l", "Base"))
            left.appendChild(seg)
            grid = el("div", "ct-colors")
            left.appendChild(grid)
            inputs = {}
            def _cb2k0m_203(k):
                w = el("label", "ct-col")
                w.appendChild(el("span", None, CT_LABELS[k]))
                c = el("input")
                c.type = "color"
                c.value = draft[k]
                hx = el("input", "ct-hex")
                hx.value = draft[k]
                hx.maxLength = 7
                hx.spellcheck = False
                hx.setAttribute("aria-label", CT_LABELS[k] + " as a hex color")
                def _cb2k0m_204():
                    draft[k] = c.value.toLowerCase()
                    hx.value = draft[k]
                    live()
                c.addEventListener("input", _cb2k0m_204)
                def _cb2k0m_205():
                    if HEX6.test(hx.value):
                        draft[k] = hx.value.toLowerCase()
                        c.value = draft[k]
                        live()
                hx.addEventListener("input", _cb2k0m_205)
                inputs[k] = [c, hx]
                w.appendChild(c)
                w.appendChild(hx)
                grid.appendChild(w)
            CT_KEYS.forEach(_cb2k0m_203)
            from_ = el("select", "ct-in")
            from_.setAttribute("aria-label", "Start from")
            def _cb2k0m_206(c):
                return (((("<option value=\"" + c) + "\">") + c.charAt(0).toUpperCase()) + c.slice(1)) + "</option>"
            from_.innerHTML = "<option value=\"\">Start from...</option>" + CALM.map(_cb2k0m_206).join("")
            def _cb2k0m_207():
                b = CT_BASE[from_.value]
                if not b:
                    return
                Object.assign(draft, b)
                def _cb2k0m_208(k):
                    inputs[k][0].value = draft[k]
                    inputs[k][1].value = draft[k]
                CT_KEYS.forEach(_cb2k0m_208)
                def _cb2k0m_209(x, i):
                    x.classList.toggle("on", (i == 1) == draft.dark)
                seg.querySelectorAll("button").forEach(_cb2k0m_209)
                from_.value = ""
                live()
            from_.addEventListener("change", _cb2k0m_207)
            left.appendChild(from_)
            left.appendChild(el("label", "ct-l", "Roundness"))
            rad = el("input", "ct-range")
            rad.type = "range"
            rad.min = 0
            rad.max = 28
            rad.value = draft.radius
            rad.setAttribute("aria-label", "Roundness")
            def _cb2k0m_210():
                draft.radius = Number(rad.value)
                live()
            rad.addEventListener("input", _cb2k0m_210)
            left.appendChild(rad)
            left.appendChild(el("label", "ct-l", "Font"))
            font = el("select", "ct-in")
            font.setAttribute("aria-label", "Font")
            def _cb2k0m_211(k):
                return ((((("<option value=\"" + k) + "\"") + (" selected" if (draft.font == k) else "")) + ">") + CT_FONTS[k][0]) + "</option>"
            font.innerHTML = Object.keys(CT_FONTS).map(_cb2k0m_211).join("")
            def _cb2k0m_212():
                draft.font = font.value
                live()
            font.addEventListener("change", _cb2k0m_212)
            left.appendChild(font)
            right.appendChild(ctPreview(draft))
            right.appendChild(el("p", "ct-hint", "The whole screen changes as you go, so you can see it for real."))
            row = el("div", "ct-foot")
            save = el("button", "ct-btn ct-pri", "Save and use")
            save.type = "button"
            def _cb2k0m_213():
                t = ctClean(draft)
                if not t:
                    return
                l = ctList()
                def _cb2k0m_214(x):
                    return x.id == t.id
                i = l.findIndex(_cb2k0m_214)
                if i >= 0:
                    l[i] = t
                else:
                    l.push(t)
                ctStore(l)
                ctUse(t)
                list()
            save.addEventListener("click", _cb2k0m_213)
            row.appendChild(save)
            if not t0.isNew:
                const copy = el("button", "ct-btn", "Copy")
                copy.type = "button"
                copy.title = "Copy this theme as text to share it"
                def _cb2k0m_215():
                    try:
                        navigator.clipboard.writeText(JSON.stringify(ctClean(draft)))
                        copy.textContent = "Copied!"
                    except Exception as e:
                        copy.textContent = "Could not copy"
                    def _cb2k0m_216():
                        copy.textContent = "Copy"
                    setTimeout(_cb2k0m_216, 1400)
                copy.addEventListener("click", _cb2k0m_215)
                const del_ = el("button", "ct-btn ct-danger", "Delete")
                del_.type = "button"
                def _cb2k0m_217():
                    if not del_.dataset.sure:
                        del_.dataset.sure = "1"
                        del_.textContent = "Sure?"
                        def _cb2k0m_218():
                            del_.dataset.sure = ""
                            del_.textContent = "Delete"
                        setTimeout(_cb2k0m_218, 2200)
                        return
                    def _cb2k0m_219(x):
                        return x.id != t0.id
                    ctStore(ctList().filter(_cb2k0m_219))
                    if before and (before.id == t0.id):
                        ctPaletteSet(None)
                    ctReapply(OS.layout())
                    list()
                del_.addEventListener("click", _cb2k0m_217)
                row.appendChild(copy)
                row.appendChild(del_)
            cn = el("button", "ct-btn", "Cancel")
            cn.type = "button"
            cn.addEventListener("click", cancel)
            row.appendChild(cn)
            box.appendChild(row)
            if CALM.indexOf(OS.layout()) < 0:
                ctUse(draft)
            else:
                live()
            name.focus()
            name.select()
        list()
    # ---------- arranging the screen: just drag ----------
    # Grab the tool pill, the sidebar, the page chips or the Visual | Source switch and drag. There are no guides: the part follows your mouse,
    # and the screen re-flows live as you cross into another place (the other parts glide out of the way); let go and it settles in.
    # pill: a row (t = top, b = bottom) and a side (l, c, r); the status chips and the switch sit on the other row, one of l, c, r each; the sidebar is left or right
    DK_DEF = {"row": "t", "align": "c", "foot": "l", "modes": "r", "side": "l"}
    dk = Object.assign({}, DK_DEF)
    dkDragging = False
    def dkLoad():
        try:
            const s = JSON.parse(localStorage.getItem(keyOf("dock")) or "null")
            dk = {"row": s.row, "align": s.align, "foot": s.foot, "modes": s.modes, "side": s.side} if ((((((s and regex("^[tblr]$", "").test(s.row)) and regex("^[lcr]$", "").test(s.align)) and regex("^[lcr]$", "").test(s.foot)) and regex("^[lcr]$", "").test(s.modes)) and regex("^[lr]$", "").test(s.side)) and (s.foot != s.modes)) else Object.assign({}, DK_DEF)
        except Exception as e:
            dk = Object.assign({}, DK_DEF)
    def dkSave():
        try:
            if JSON.stringify(dk) == JSON.stringify(DK_DEF):
                localStorage.removeItem(keyOf("dock"))
            else:
                localStorage.setItem(keyOf("dock"), JSON.stringify(dk))
        except Exception as e:
            pass
    def dkClasses():
        b = document.body
        opp = "t" if (dk.row == "b") else "b"
        vert = (dk.row == "l") or (dk.row == "r")
        # a bar on the left or right leaves the bottom edge to the chips and the switch
        def _cb2k0m_220(c):
            if regex("^tw-(p|f|m|side|row)-", "").test(c):
                b.classList.remove(c)
        Array.prototype.slice.call(b.classList).forEach(_cb2k0m_220)
        b.classList.add(("tw-p-" + dk.row) if vert else (("tw-p-" + dk.row) + dk.align), "tw-row-" + dk.row, ("tw-f-" + opp) + dk.foot, ("tw-m-" + opp) + dk.modes, "tw-side-" + dk.side)
    def dkItems():
        return {"pill": tw.pill, "foot": tw.foot, "modes": document.querySelector(".kd-modes"), "side": document.getElementById("sidebar"), "page": document.querySelector(".workspace-viewport-wrapper")}
    DK_SPRING = "cubic-bezier(0.2, 1.25, 0.4, 1)"
    def _cb2k0m_221():
        return window.matchMedia and matchMedia("(prefers-reduced-motion: reduce)").matches
    dkReduced = _cb2k0m_221
    def _cb2k0m_222(e):
        t = getComputedStyle(e).transform
        return (" " + t) if (t and (t != "none")) else ""
    dkTransform = _cb2k0m_222
    # glide a part from where it was (a rect) to where it is now
    def dkGlide(e, from_):
        if ((not e) or (not from_)) or dkReduced():
            return
        r = e.getBoundingClientRect()
        dx = from_.left - r.left
        dy = from_.top - r.top
        if (Math.abs(dx) + Math.abs(dy)) < 2:
            return
        t = dkTransform(e)
        e.animate([{"transform": (((("translate(" + dx) + "px,") + dy) + "px)") + t}, {"transform": (t or "none").trim()}], {"duration": 420, "easing": DK_SPRING})
    # change the classes, then glide the parts that moved (all of them, or all except one that is being dragged)
    def dkApply(animate, except_):
        items = dkItems()
        first = {}
        if animate:
            def _cb2k0m_223(k):
                if items[k] and (k != except_):
                    first[k] = items[k].getBoundingClientRect()
            Object.keys(items).forEach(_cb2k0m_223)
        dkClasses()
        if animate:
            def _cb2k0m_224(k):
                dkGlide(items[k], first[k])
            Object.keys(first).forEach(_cb2k0m_224)
    # which place the mouse is in: the pill takes the left or right edge (Writeout only), or the top or bottom row split in thirds; the sidebar the left or right half; the chips and the switch a third of the other row
    def dkPick(k, m):
        vw = innerWidth
        vh = innerHeight
        x = m.clientX
        y = m.clientY
        third = "l" if (x < (vw / 3)) else ("r" if (x > ((vw * 2) / 3)) else "c")
        if k == "pill":
            if cfg and (cfg.key == "writeout"):
                if x < 72:
                    return "l"
                if x > (vw - 72):
                    return "r"
            return ("t" if (y < (vh / 2)) else "b") + third
        if k == "side":
            return "l" if (x < (vw / 2)) else "r"
        return third
    def dkSet(k, id):
        if k == "pill":
            const row = id[0]
            const align = "c" if (id.length == 1) else id[1]
            if (dk.row == row) and (dk.align == align):
                return False
            dk.row = row
            dk.align = align
            return True
        if k == "side":
            if dk.side == id:
                return False
            dk.side = id
            return True
        if k == "foot":
            if dk.foot == id:
                return False
            if dk.modes == id:
                dk.modes = dk.foot
            dk.foot = id
            return True
        if k == "modes":
            if dk.modes == id:
                return False
            if dk.foot == id:
                dk.foot = dk.modes
            dk.modes = id
            return True
        return False
    DK_SKIP = "input, textarea, select, [contenteditable=\"true\"], [contenteditable=\"\"], .nv-pop, .tw-dlg"
    def dkWhich(t):
        if ((not t) or (not t.closest)) or t.closest(DK_SKIP):
            return None
        hit = t.closest("#tw-pill, #tw-foot, .kd-modes, #sidebar")
        if not hit:
            return None
        return "pill" if (hit.id == "tw-pill") else ("foot" if (hit.id == "tw-foot") else ("side" if (hit.id == "sidebar") else "modes"))
    def dkStart(ev):
        if (((not twOn) or (ev.button != 0)) or (ev.pointerType == "touch")) or dkDragging:
            return
        k = dkWhich(ev.target)
        if not k:
            return
        e = dkItems()[k]
        if not e:
            return
        sx = ev.clientX
        sy = ev.clientY
        started = False
        ox = 0
        oy = 0
        last = None
        def _cb2k0m_225(m):
            # the part sits under the mouse: its translate is "where the mouse wants it" minus "where the layout put it"
            e.style.translate = ""
            r = e.getBoundingClientRect()
            e.style.translate = ((((m.clientX - ox) - r.left) + "px ") + ((m.clientY - oy) - r.top)) + "px"
        place = _cb2k0m_225
        def _cb2k0m_226(m):
            if not started:
                if (Math.abs(m.clientX - sx) + Math.abs(m.clientY - sy)) < 7:
                    return
                started = True
                dkDragging = True
                twCloseTray()
                closePop()
                try:
                    getSelection().removeAllRanges()
                except Exception as x:
                    pass
                const r = e.getBoundingClientRect()
                ox = sx - r.left
                oy = sy - r.top
                document.body.classList.add("tw-dragging")
                e.classList.add("tw-lift")
            m.preventDefault()
            place(m)
            # which place is the mouse in? if it changed, the screen re-flows right away (the part itself keeps following the mouse)
            wasVert = (dk.row == "l") or (dk.row == "r")
            if dkSet(k, dkPick(k, m)):
                dkApply(True, k)
                const isVert = (dk.row == "l") or (dk.row == "r")
                if (k == "pill") and (isVert != wasVert):
                    e.style.translate = ""
                    const nr = e.getBoundingClientRect()
                    ox = nr.width / 2
                    oy = Math.min(nr.height / 2, 60) if isVert else (nr.height / 2)
                place(m)
        move = _cb2k0m_226
        def _cb2k0m_227():
            document.removeEventListener("pointermove", move, True)
            document.removeEventListener("pointerup", up, True)
            document.removeEventListener("pointercancel", up, True)
            if not started:
                return
            dropped = e.getBoundingClientRect()
            e.classList.remove("tw-lift")
            e.style.translate = ""
            document.body.classList.remove("tw-dragging")
            dkDragging = False
            dkGlide(e, dropped)
            dkSave()
            try:
                sfxPlay("ok")
            except Exception as x:
                pass
            last = Date.now()
            window.__twDragEnd = last
        up = _cb2k0m_227
        document.addEventListener("pointermove", move, True)
        document.addEventListener("pointerup", up, True)
        document.addEventListener("pointercancel", up, True)
    # a click that ends a drag is not a click (the tab you grabbed must not open)
    def _cb2k0m_228(e):
        if window.__twDragEnd and ((Date.now() - window.__twDragEnd) < 250):
            e.stopPropagation()
            e.preventDefault()
            window.__twDragEnd = 0
    document.addEventListener("click", _cb2k0m_228, True)
    document.addEventListener("pointerdown", dkStart, True)
    # the Taskbar entries of the pill's menu (dragging the pill to an edge does the same): the tabs become icons when the taskbar is a sidebar
    def dkPlacePill(row):
        dk.row = row
        dk.align = "c"
        dkSave()
        dkApply(True, "pill")
        try:
            sfxPlay("ok")
        except Exception as x:
            pass
    def dkReset():
        dk = Object.assign({}, DK_DEF)
        dkSave()
        dkApply(True)
    def dkStop():
        dkDragging = False
        document.body.classList.remove("tw-dragging")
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
    def _cb2k0m_229(e):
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
            ctReapply(e.detail)
        else:
            leave()
            leaveTw(e.detail)
    window.addEventListener("os-layout", _cb2k0m_229)
    def _cb2k0m_230(e):
        if (popEl and (not popEl.contains(e.target))) and (not (popAnchor and popAnchor.contains(e.target))):
            closePop()
        if ((((((on and panelTab) and (not pinned)) and nodes.panel) and (not nodes.panel.contains(e.target))) and (not (nodes.dock and nodes.dock.contains(e.target)))) and (not (popEl and popEl.contains(e.target)))) and (not e.target.closest(".os-dlg-back, .nv-pal-back")):
            closePanel(True)
    document.addEventListener("mousedown", _cb2k0m_230, True)
    def _cb2k0m_231(e):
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
    document.addEventListener("keydown", _cb2k0m_231, True)
    document.addEventListener("selectionchange", queueSync)
    def _cb2k0m_232(e):
        if on and (not e.target.closest(".nv")):
            queueSync()
    document.addEventListener("input", _cb2k0m_232, True)
    # the "Saved" chip follows the shell's own flash
    origFlash = OS.flashSaved
    def _cb2k0m_233(t):
        try:
            origFlash.apply(this, arguments)
        except Exception as e:
            pass
        if on and nodes.saved:
            nodes.saved.querySelector("span").textContent = t or "Saved"
            nodes.saved.classList.remove("blip")
            js(r"""void nodes.saved.offsetWidth;""")
            nodes.saved.classList.add("blip")
    OS.flashSaved = _cb2k0m_233
    origSync = OS.sync
    def _cb2k0m_234():
        try:
            origSync.apply(this, arguments)
        except Exception as e:
            pass
        queueSync()
    OS.sync = _cb2k0m_234
    def _cb2k0m_235():
        closePop()
    window.addEventListener("resize", _cb2k0m_235)
    def _cb2k0m_236():
        return on
    window.WriteoutNova = {"openPalette": openPalette, "enter": enter, "leave": leave, "open": openPanel, "isOn": _cb2k0m_236}
    # if Nova was already the saved layout when this file loaded
    if document.readyState != "loading":
        def _cb2k0m_237():
            if (OS.isNova and OS.isNova()) and (not document.body.classList.contains("os-tw")):
                enter()
        setTimeout(_cb2k0m_237, 0)
    else:
        def _cb2k0m_238():
            def _cb2k0m_239():
                if (OS.isNova and OS.isNova()) and (not document.body.classList.contains("os-tw")):
                    enter()
            setTimeout(_cb2k0m_239, 0)
        document.addEventListener("DOMContentLoaded", _cb2k0m_238)
_cb2k0m_1()
