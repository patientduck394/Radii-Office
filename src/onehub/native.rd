# radix: js wrap
# Onehub's own apps: Files (every document of every Radii app), App Store, Settings, and the mini apps Notes, Calculator, Clock and Sketch.
js("'use strict'")
js(r"""const OH = window.OH, h = OH.h, st = OH.state, N = OH.native = {};""")
declare OH, h, st, N
mut = lambda t: h("p", {"class": "mut", "text": t})
@arrow
def _cboma3_2(on, fn):
    @arrow
    def _cboma3_3(e):
        b = e.currentTarget
        v = not b.classList.contains("on")
        b.classList.toggle("on", v)
        b.setAttribute("aria-checked", String(v))
        fn(v)
    return h("button", {"class": "toggle" + (" on" if on else ""), "role": "switch", "aria-checked": String(not (not on)), "onclick": _cboma3_3}, h("i"))
sw = _cboma3_2
row = lambda label, hint, ctl: h("div", {"class": "srow"}, h("div", {}, h("b", {"text": label}), h("small", {"text": hint}) if hint else None), ctl)
head = lambda title, *right: h("div", {"class": "nhead"}, h("h2", {"text": title}), h("div", {"class": "sp"}), *right)
# ---------- Files ----------
@arrow
def _cboma3_4(body):
    q = ""
    only = ""
    wrap = h("div", {"class": "files"})
    list = h("div", {"class": "fgrid"})
    chips = h("div", {"class": "chips"})
    @arrow
    def _cboma3_5(e):
        q = e.target.value.toLowerCase()
        draw()
    search = h("input", {"type": "search", "placeholder": "Search every document", "aria-label": "Search documents", "oninput": _cboma3_5})
    @arrow
    def _cboma3_6():
        all = OH.docs()
        apps = [*new Set(all.map(lambda d: d.app))]
        chips.textContent = ""
        @arrow
        def _cboma3_7():
            only = ""
            draw()
        chips.appendChild(h("button", {"class": "" if only else "on", "onclick": _cboma3_7}, ("All (" + all.length) + ")"))
        @arrow
        def _cboma3_8(a):
            ap = OH.findApp(a)
            @arrow
            def _cboma3_9():
                only = a
                draw()
            chips.appendChild(h("button", {"class": "on" if (only == a) else "", "onclick": _cboma3_9}, (((ap.name if ap else a) + " (") + all.filter(lambda d: d.app == a).length) + ")"))
        apps.forEach(_cboma3_8)
        list.textContent = ""
        docs = all.filter(lambda d: ((not only) or (d.app == only)) and (((not q) or d.name.toLowerCase().includes(q)) or d.app.includes(q)))
        @arrow
        def _cboma3_10(d):
            ap = OH.findApp(d.app)
            @arrow
            async def _cboma3_11(e):
                e.stopPropagation()
                nm = prompt("New name for this document", d.name)
                if (not nm) or (nm == d.name):
                    return
                try:
                    const reg = JSON.parse(OH.mirror[d.regKey])
                    reg.docs[d.id].name = nm.slice(0, 80)
                    reg.docs[d.id].auto = False
                    await OH.sync.push(d.regKey, JSON.stringify(reg))
                    draw()
                except Exception as err:
                    alert("Could not rename: " + err.message)
            list.appendChild(h("div", {"class": "fcard", "onclick": lambda: OH.open(d.app, {"file": d.id}) if ap else None}, OH.iconEl(ap, "md") if ap else h("span", {"class": "sq md letter", "text": d.app.slice(0, 1).toUpperCase()}), h("div", {"class": "tx"}, h("b", {"text": d.name}), h("small", {"text": ((ap.name if ap else d.app) + ((" · " + OH.ago(d.modified)) if d.modified else "")) + ((" · " + OH.kb(d.size)) if d.size else "")})), h("button", {"class": "ghost", "title": "Rename", "onclick": _cboma3_11}, "Rename")))
        docs.forEach(_cboma3_10)
        if not docs.length:
            list.appendChild(h("div", {"class": "empty"}, h("b", {"text": "Nothing matches that" if all.length else "No documents yet"}), mut("Try another word." if all.length else (("Onehub could not reach your Radii apps: " + OH.sync.error) if (OH.sync.status == "error") else "Make something in a Radii app and it shows up here at once. Onehub imports every save by itself."))))
        total = Object.keys(OH.mirror).length
        foot.textContent = (total + " saves from your Radii apps are kept in Onehub") + ((" · last updated " + OH.ago(OH.state.lastSync)) if OH.state.lastSync else "")
    draw = _cboma3_6
    foot = h("p", {"class": "mut foot"})
    wrap.append(head("Files", search), chips, list, foot)
    body.appendChild(wrap)
    @arrow
    def _cboma3_12():
        if wrap.isConnected:
            draw()
        else:
            off()
    off = OH.on("saves", _cboma3_12)
    draw()
    N.files.refresh = draw
N.files = _cboma3_4
# ---------- App Store ----------
@arrow
def _cboma3_13(body):
    tab = "discover"
    q = ""
    wrap = h("div", {"class": "store"})
    content = h("div", {"class": "scont"})
    tabs = [["discover", "Discover"], ["radii", "Radii apps"], ["mini", "Mini apps"], ["web", "Web apps"]]
    bar = h("div", {"class": "chips"})
    @arrow
    def _cboma3_14(e):
        q = e.target.value.toLowerCase()
        draw()
    search = h("input", {"type": "search", "placeholder": "Search apps", "oninput": _cboma3_14})
    @arrow
    def _cboma3_15(a):
        on = OH.isInstalled(a.id)
        core = a.core
        @arrow
        def _cboma3_16():
            OH.uninstall(a.id)
            draw()
        @arrow
        def _cboma3_17():
            OH.install(a.id)
            draw()
            OH.notify({"app": "system", "title": a.name + " installed", "body": "Find it on your home screen", "key": (("inst:" + a.id) + ":") + Date.now()})
        return h("div", {"class": "acard"}, OH.iconEl(a, "md"), h("div", {"class": "tx"}, h("b", {"text": a.name}), h("small", {"text": a.desc or ""})), h("span", {"class": "mut sm", "text": "Built in"}) if core else (h("div", {"class": "ab"}, h("button", {"class": "pill", "onclick": lambda: OH.open(a.id)}, "Open"), h("button", {"class": "ghost", "onclick": _cboma3_16}, "Remove")) if on else h("button", {"class": "pill pri", "onclick": _cboma3_17}, "Get")))
    card = _cboma3_15
    group = lambda title, apps: h("section", {}, h("h3", {"text": title}), h("div", {"class": "agrid"}, apps.map(card))) if apps.length else None
    @arrow
    def _cboma3_18():
        bar.textContent = ""
        js(r"""tabs.forEach(([k, l]) => bar.appendChild(h('button', { class: tab === k ? 'on' : '', onclick: () => { tab = k; draw(); } }, l)));""")
        content.textContent = ""
        match = lambda a: (not q) or ((((a.name + " ") + (a.desc or "")) + " ") + (a.group or "")).toLowerCase().includes(q)
        radii = window.OH_CATALOG.filter(match)
        mini = window.OH_NATIVE.filter(match)
        if q:
            content.append(group("Results", radii.concat(mini, (st.web or []).filter(match))) or mut("No app matches that."))
            return
        if tab == "discover":
            const feat = OH.findApp("phosphor")
            @arrow
            def _cboma3_19():
                OH.install("phosphor")
                OH.open("phosphor")
            content.append(h("div", {"class": "feature"}, OH.iconEl(feat, "lg"), h("div", {}, h("small", {"text": "FEATURED"}), h("h3", {"text": "Phosphor"}), h("p", {"text": "Chat with your teams. Onehub brings in your account, your themes and your unread messages."})), h("button", {"class": "pill pri", "onclick": _cboma3_19}, "Open" if OH.isInstalled("phosphor") else "Get")))
            [*new Set(window.OH_CATALOG.map(lambda a: a.group))].forEach(lambda g: content.appendChild(group(g, window.OH_CATALOG.filter(lambda a: a.group == g))))
            content.appendChild(group("Mini apps", window.OH_NATIVE.filter(lambda a: a.group == "Mini apps")))
        elif tab == "radii":
            content.appendChild(group("Radii Office", window.OH_CATALOG))
        elif tab == "mini":
            content.appendChild(group("Mini apps made for Onehub", window.OH_NATIVE.filter(lambda a: a.group == "Mini apps")))
        else:
            const nm = h("input", {"type": "text", "placeholder": "Name, like Calendar"})
            const url = h("input", {"type": "url", "placeholder": "https://example.com"})
            @arrow
            def _cboma3_20():
                u = url.value.trim()
                if not regex("^https:\\/\\/", "i").test(u):
                    alert("Use a web address that starts with https://")
                    return
                if not nm.value.trim():
                    nm.value = new URL(u).hostname.replace(regex("^www\\.", ""), "")
                a = {"id": "web-" + OH.uid(), "name": nm.value.trim().slice(0, 24), "url": u, "kind": "web", "mode": "frame" if regex("radii-office\\.com", "").test(u) else "tab", "group": "Web apps", "desc": new URL(u).hostname, "hue": [["#7dd3fc", "#0369a1"], ["#fdba74", "#ea580c"], ["#86efac", "#15803d"], ["#c4b5fd", "#6d28d9"]][Math.floor(Math.random() * 4)]}
                st.web.push(a)
                OH.save()
                OH.emit("state")
                draw()
            content.append(h("div", {"class": "addweb"}, h("h3", {"text": "Add a web app"}), mut("Any website can sit on your home screen. Some sites do not allow being shown inside Onehub: those open in a new tab."), h("div", {"class": "frow"}, nm, url, h("button", {"class": "pill pri", "onclick": _cboma3_20}, "Add"))), group("Your web apps", st.web or []))
    draw = _cboma3_18
    wrap.append(head("App Store", search), bar, content)
    body.appendChild(wrap)
    draw()
    @arrow
    def _cboma3_21():
        if wrap.isConnected:
            draw()
    OH.on("state", _cboma3_21)
N.store = _cboma3_13
# ---------- Settings ----------
@arrow
def _cboma3_22(body, ctx):
    tab = (ctx.opt and ctx.opt.tab) or "sync"
    nav = h("nav", {"class": "snav"})
    pane = h("div", {"class": "spane"})
    wrap = h("div", {"class": "settings"}, nav, pane)
    js(r"""{ const oa = pane.append.bind(pane); pane.append = (...a) => oa(...a.filter((e) => e != null && e !== false)); }""")
    # (empty slots are skipped)
    tabs = [["sync", "Sync and saves"], ["phosphor", "Phosphor"], ["look", "Appearance"], ["notify", "Notifications"], ["about", "About Onehub"]]
    def _cboma3_23():
        S = OH.sync
        docs = OH.docs()
        keys = Object.keys(OH.mirror)
        size = keys.reduce(lambda a, k: a + (OH.mirror[k] or "").length, 0)
        msg = "Connected to your Radii apps. Every save is imported by itself, and changes go both ways." if (S.status == "ok") else (("Not connected: " + S.error) if (S.status == "error") else "Connecting...")
        @arrow
        async def _cboma3_24(e):
            e.currentTarget.disabled = True
            await S.importAll()
            show()
        @arrow
        async def _cboma3_25(e):
            e.currentTarget.disabled = True
            n = await S.restore()
            alert(n + " saves are back in your Radii apps.")
            show()
        @arrow
        def _cboma3_26():
            blob = new Blob([JSON.stringify(S.backupData())], {"type": "application/json"})
            a = h("a", {"href": URL.createObjectURL(blob), "download": ("onehub-" + new Date().toISOString().slice(0, 10)) + ".onehub"})
            document.body.appendChild(a)
            a.click()
            @arrow
            def _cboma3_27():
                URL.revokeObjectURL(a.href)
                a.remove()
            setTimeout(_cboma3_27, 800)
        @arrow
        async def _cboma3_28(e):
            f = e.target.files[0]
            if not f:
                return
            try:
                const n = await S.importBackup(JSON.parse(await f.text()), True)
                alert(n + " saves restored.")
                show()
            except Exception as err:
                alert(err.message)
        pane.append(h("h2", {"text": "Sync and saves"}), h("div", {"class": "status-card " + S.status}, h("i"), h("div", {}, h("b", {"text": "In sync" if (S.status == "ok") else ("Problem" if (S.status == "error") else "Connecting")}), h("small", {"text": msg}))), h("div", {"class": "stats"}, h("div", {}, h("b", {"text": keys.length}), h("small", {"text": "saves kept"})), h("div", {}, h("b", {"text": docs.length}), h("small", {"text": "documents"})), h("div", {}, h("b", {"text": OH.kb(size)}), h("small", {"text": "in Onehub"})), h("div", {}, h("b", {"text": OH.ago(st.lastSync) if st.lastSync else "never"}), h("small", {"text": "last update"}))), row("Import now", "Look at every Radii app again (it also happens every 30 seconds and the moment an app saves).", h("button", {"class": "pill pri", "onclick": _cboma3_24}, "Import now")), row(((("Bring " + S.missing.length) + " save") + ("" if (S.missing.length == 1) else "s")) + " back", "Onehub has saves that your Radii apps in this browser do not. Put them back (for example in a new browser).", h("button", {"class": "pill", "onclick": _cboma3_25}, "Bring back")) if S.missing.length else None, row("Download a backup", "One file with every save and your Onehub notes and apps.", h("button", {"class": "pill", "onclick": _cboma3_26}, "Download")), row("Restore from a backup", "Pick a .onehub file. Its saves go into Onehub and back into your Radii apps.", h("label", {"class": "pill"}, "Choose file", h("input", {"type": "file", "accept": ".onehub,application/json", "hidden": True, "onchange": _cboma3_28}))))
    def _cboma3_29():
        P = OH.phos
        pane.append(h("h2", {"text": "Phosphor"}))
        if P.status == "in":
            pane.append(h("div", {"class": "status-card ok"}, h("i"), h("div", {}, h("b", {"text": "Signed in as " + (P.me.display or P.me.username)}), h("small", {"text": (P.unread + " unread messages") if P.unread else "You are all caught up"}))))
            const acc = h("div", {"class": "agrid"})
            @arrow
            def _cboma3_30():
                acc.textContent = ""
                @arrow
                def _cboma3_32(a):
                    @arrow
                    async def _cboma3_33():
                        try:
                            await P.switchTo(a.id)
                            show()
                        except Exception as e:
                            alert(e.message)
                    return acc.appendChild(h("div", {"class": "acard"}, h("span", {"class": "sq md letter", "style": {"background": "linear-gradient(145deg,#fdba74,#ea580c)"}, "text": (a.display or a.username).slice(0, 1).toUpperCase()}), h("div", {"class": "tx"}, h("b", {"text": a.display or a.username}), h("small", {"text": "@" + a.username})), h("button", {"class": "pill", "onclick": _cboma3_33}, "Switch")))
                (P.accounts or []).forEach(_cboma3_32)
                if not (P.accounts or []).length:
                    acc.appendChild(mut("This is the only account signed in on this device. Add more in Phosphor > Settings > Switch account."))
            P.loadAccounts().then(_cboma3_30)
            pane.append(h("h3", {"text": "Accounts"}), acc, h("h3", {"text": "Your Phosphor themes"}))
            const th = h("div", {"class": "agrid"})
            @arrow
            def _cboma3_35(t):
                @arrow
                def _cboma3_36():
                    st.theme.custom = {"--wall1": t.c[0], "--wall2": t.c[1], "--wall3": t.c[3]}
                    st.theme.accent = t.c[3]
                    st.theme.dark = True
                    st.theme.wall = "pool"
                    st.phos.themeOn = t.n
                    OH.saveNow()
                    OH.applyLook()
                    OH.renderHome()
                return th.appendChild(h("div", {"class": "acard"}, h("span", {"class": "swatch"}, t.c.slice(0, 5).map(lambda c: h("i", {"style": {"background": c}}))), h("div", {"class": "tx"}, h("b", {"text": t.n or "Theme"}), h("small", {"text": "CC0 theme"})), h("button", {"class": "pill", "onclick": _cboma3_36}, "Use in Onehub")))
            (P.themes or []).forEach(_cboma3_35)
            if not (P.themes or []).length:
                th.appendChild(mut("No custom themes yet. Make one in Phosphor > Settings > Appearance."))
            pane.append(th, row("Open Phosphor", "Chat in a Onehub window", h("button", {"class": "pill pri", "onclick": lambda: OH.open("phosphor")}, "Open")))
        elif P.status == "out":
            pane.append(h("div", {"class": "status-card"}, h("i"), h("div", {}, h("b", {"text": "Not signed in"}), h("small", {"text": "Sign in to Phosphor and Onehub imports your account, themes and unread messages."}))), h("button", {"class": "pill pri", "onclick": lambda: OH.open("phosphor")}, "Sign in to Phosphor"))
        else:
            pane.append(h("div", {"class": "status-card error"}, h("i"), h("div", {}, h("b", {"text": "Phosphor is not connected yet"}), h("small", {"text": ("Phosphor needs its Onehub update (a one-time deploy) before Onehub can read your account. " if OH.isHub else "Phosphor can only be read from onehub.radii-office.com. ") + ((("(" + P.error) + ")") if P.error else "")}))), h("button", {"class": "pill", "onclick": lambda: P.poll().then(show)}, "Try again"))
    def _cboma3_37():
        pane.append(h("h2", {"text": "Appearance"}), h("h3", {"text": "Wallpaper"}))
        g = h("div", {"class": "walls"})
        @arrow
        def _cboma3_39(k):
            @arrow
            def _cboma3_40():
                st.theme.wall = k
                st.theme.custom = None
                OH.saveNow()
                OH.applyLook()
                show()
            return g.appendChild(h("button", {"class": ("wp w-" + k) + (" on" if ((st.theme.wall == k) and (not st.theme.custom)) else ""), "onclick": _cboma3_40}, h("span", {"text": OH.WALLS[k]})))
        Object.keys(OH.WALLS).forEach(_cboma3_39)
        pane.append(g)
        pane.append(h("h3", {"text": "Accent color"}))
        sws = h("div", {"class": "accs"})
        @arrow
        def _cboma3_42(c):
            @arrow
            def _cboma3_43():
                st.theme.accent = c
                OH.saveNow()
                OH.applyLook()
                show()
            return sws.appendChild(h("button", {"class": "on" if (st.theme.accent == c) else "", "style": {"background": c}, "aria-label": c, "onclick": _cboma3_43}))
        ["#06b6d4", "#f97316", "#2563eb", "#16a34a", "#e11d48", "#7c3aed"].forEach(_cboma3_42)
        @arrow
        def _cboma3_44(e):
            st.theme.accent = e.target.value
            OH.save()
            OH.applyLook()
        sws.appendChild(h("input", {"type": "color", "value": st.theme.accent, "oninput": _cboma3_44}))
        @arrow
        def _cboma3_45(v):
            st.theme.dark = v
            OH.save()
            OH.applyLook()
        @arrow
        def _cboma3_46(v):
            st.theme.labels = v
            OH.save()
            OH.applyLook()
        @arrow
        def _cboma3_47():
            st.installed = None
            OH.saveNow()
            OH.emit("state")
        pane.append(sws, row("Dark mode", "Darker panels and windows", sw(st.theme.dark, _cboma3_45)), row("App names", "Show the name under each icon", sw(st.theme.labels != False, _cboma3_46)), row("Home screen", "Put the apps back in the default order and bring back removed ones", h("button", {"class": "pill", "onclick": _cboma3_47}, "Reset")))
    def _cboma3_48():
        @arrow
        def _cboma3_49(v):
            st.dnd = v
            OH.save()
        pane.append(h("h2", {"text": "Notifications"}), row("Do not disturb", "Collect notifications without banners", sw(st.dnd, _cboma3_49)))
        js(r"""[['phosphor', 'Phosphor', 'Unread messages and mentions'], ['calendar', 'Hexa', 'Events today and starting soon'], ['tasks', 'Taskra', 'Tasks due and overdue'], ['clock', 'Clock', 'Timers and alarms'], ['sync', 'Sync', 'When saves are imported'], ['system', 'Onehub', 'App installs and news']].forEach(([k, t, d]) => pane.append(row(t, d, sw(st.notify[k] !== false, (v) => { st.notify[k] = v; OH.save(); }))));""")
        if "Notification" in window:
            pane.append(row("Alerts outside Onehub", "On: you get a system alert when Onehub is in the background" if (Notification.permission == "granted") else "Let your browser show system alerts", h("span", {"class": "mut sm", "text": "On"}) if (Notification.permission == "granted") else h("button", {"class": "pill", "onclick": lambda: Notification.requestPermission().then(show)}, "Turn on")))
    def _cboma3_50():
        pane.append(h("h2", {"text": "About Onehub"}), h("p", {"class": "lead", "text": "Onehub is a tablet on a website: all your Radii Office apps, your documents, your notifications and Phosphor in one place, so you never have to switch Radii sites again."}), h("p", {"class": "mut", "text": "Your saves stay in your browser. Onehub keeps its own copy of them (and you can back them up to a file), and anything you change here changes in your Radii apps too. Onehub is free software released under the Unlicense."}), h("p", {"class": "mut", "text": "Icons are from Vadivam (MIT). Radii Office icons by Radii Office."}))
    panes = {"sync": _cboma3_23, "phosphor": _cboma3_29, "look": _cboma3_37, "notify": _cboma3_48, "about": _cboma3_50}
    def show():
        nav.textContent = ""
        js(r"""tabs.forEach(([k, l]) => nav.appendChild(h('button', { class: tab === k ? 'on' : '', onclick: () => { tab = k; show(); } }, l)));""")
        pane.textContent = ""
        panes[tab]()
    body.appendChild(wrap)
    show()
    @arrow
    def _cboma3_51(b, opt):
        if opt and opt.tab:
            tab = opt.tab
        show()
    N.settings.refresh = _cboma3_51
    @arrow
    def _cboma3_52():
        if wrap.isConnected and (tab == "sync"):
            show()
    OH.on("sync-status", _cboma3_52)
N.settings = _cboma3_22
# ---------- Notes ----------
@arrow
def _cboma3_53(body):
    cur = st.notes[0].id if st.notes[0] else None
    list = h("div", {"class": "nlist"})
    ed = h("div", {"class": "ned"})
    wrap = h("div", {"class": "notes"}, list, ed)
    @arrow
    def _cboma3_54():
        list.textContent = ""
        @arrow
        def _cboma3_55():
            const n = {"id": OH.uid(), "title": "", "body": "", "t": Date.now()}
            st.notes.unshift(n)
            cur = n.id
            OH.save()
            draw()
        list.appendChild(h("button", {"class": "pill pri new", "onclick": _cboma3_55}, "+ New note"))
        @arrow
        def _cboma3_57(n):
            @arrow
            def _cboma3_58():
                cur = n.id
                draw()
            return list.appendChild(h("button", {"class": "nitem2" + (" on" if (n.id == cur) else ""), "onclick": _cboma3_58}, h("b", {"text": n.title or (n.body.split("\n")[0] or "New note").slice(0, 40)}), h("small", {"text": OH.ago(n.t)})))
        st.notes.forEach(_cboma3_57)
        ed.textContent = ""
        n = st.notes.find(lambda x: x.id == cur)
        if not n:
            ed.appendChild(mut("Make your first note."))
            return
        @arrow
        def _cboma3_59(e):
            n.title = e.target.value
            n.t = Date.now()
            OH.save()
        @arrow
        def _cboma3_60(e):
            n.body = e.target.value
            n.t = Date.now()
            OH.save()
        t = h("input", {"class": "ntitle", "value": n.title, "placeholder": "Title", "oninput": _cboma3_59})
        b = h("textarea", {"class": "nbody", "placeholder": "Write something...", "oninput": _cboma3_60})
        b.value = n.body
        @arrow
        def _cboma3_61():
            if confirm("Delete this note?"):
                st.notes = st.notes.filter(lambda x: x != n)
                cur = st.notes[0].id if st.notes[0] else None
                OH.save()
                draw()
        ed.append(t, b, h("button", {"class": "ghost", "onclick": _cboma3_61}, "Delete note"))
    draw = _cboma3_54
    body.appendChild(wrap)
    draw()
N.notes = _cboma3_53
# ---------- Calculator ----------
@arrow
def _cboma3_62(body):
    expr = ""
    shown = "0"
    out = h("div", {"class": "cout"}, h("small"), h("b", {"text": "0"}))
    pad = h("div", {"class": "cpad"})
    fmt = lambda n: String(Math.round(n * 1e10) / 1e10) if Number.isFinite(n) else "Error"
    @arrow
    def _cboma3_63():
        out.firstChild.textContent = expr.replace(regex("\\*", "g"), "×").replace(regex("\\/", "g"), "÷")
        out.lastChild.textContent = shown
    upd = _cboma3_63
    @arrow
    def _cboma3_64(k):
        if k == "C":
            expr = ""
            shown = "0"
        elif k == "⌫":
            expr = expr.slice(0, -1)
            shown = expr or "0"
        elif k == "=":
            try:
                if not regex("^[0-9+\\-*/().% ]+$", "").test(expr):
                    raise 0
                const v = Function(("\"use strict\";return (" + expr.replace(regex("%", "g"), "/100")) + ")")()
                shown = fmt(v)
                expr = String(v) if Number.isFinite(v) else ""
            except Exception as e:
                shown = "Error"
                expr = ""
        else:
            expr += k
            shown = expr
        upd()
    press = _cboma3_64
    js(r"""[['C', 'fn'], ['(', 'fn'], [')', 'fn'], ['/', 'op', '÷'], ['7'], ['8'], ['9'], ['*', 'op', '×'], ['4'], ['5'], ['6'], ['-', 'op', '−'], ['1'], ['2'], ['3'], ['+', 'op'], ['0'], ['.'], ['⌫', 'fn'], ['=', 'eq']].forEach(([k, c, l]) => pad.appendChild(h('button', { class: 'ck ' + (c || ''), onclick: () => press(k) }, l || k)));""")
    @arrow
    def _cboma3_65(e):
        k = e.key
        if regex("^[0-9+\\-*/().%]$", "").test(k):
            press(k)
        elif (k == "Enter") or (k == "="):
            e.preventDefault()
            press("=")
        elif k == "Backspace":
            press("⌫")
        elif k == "Escape":
            press("C")
    wrap = h("div", {"class": "calc", "tabindex": "0", "onkeydown": _cboma3_65}, out, pad)
    body.appendChild(wrap)
    upd()
    setTimeout(lambda: wrap.focus(), 50)
N.calc = _cboma3_62
# ---------- Clock ----------
@arrow
def _cboma3_66(body):
    tab = "world"
    sw0 = 0
    swRun = False
    swAt = 0
    tm = {"left": 0, "run": False, "end": 0}
    iv = 0
    wrap = h("div", {"class": "clock"})
    pane = h("div", {"class": "cpane"})
    nav = h("div", {"class": "chips"})
    @arrow
    def _cboma3_67(ms):
        s = Math.floor(ms / 1000)
        return (((pad2(Math.floor(s / 3600)) + ":") + pad2(Math.floor(s / 60) % 60)) + ":") + pad2(s % 60)
    pad2 = lambda n: String(n).padStart(2, "0")
    hms = _cboma3_67
    zones = ["Local", "America/New_York", "America/Los_Angeles", "Europe/London", "Europe/Paris", "Asia/Dubai", "Asia/Kolkata", "Asia/Tokyo", "Australia/Sydney"]
    def _cboma3_68():
        g = h("div", {"class": "zones"})
        @arrow
        def _cboma3_69(z):
            t = h("b")
            d = h("small")
            g.appendChild(h("div", {"class": "zone"}, h("div", {}, h("b", {"text": "Here" if (z == "Local") else z.split("/")[1].replace("_", " ")}), d), t))
            @arrow
            def _cboma3_70():
                o = {} if (z == "Local") else {"timeZone": z}
                t.textContent = new Date().toLocaleTimeString([], Object.assign({"hour": "numeric", "minute": "2-digit", "second": "2-digit"}, o))
                d.textContent = new Date().toLocaleDateString([], Object.assign({"weekday": "short"}, o))
            u = _cboma3_70
            u()
            t.dataset.u = "1"
            t.update = u
        zones.forEach(_cboma3_69)
        pane.appendChild(g)
        iv = setInterval(lambda: pane.querySelectorAll("b[data-u]").forEach(lambda t: t.update()), 1000)
    def _cboma3_71():
        @arrow
        def _cboma3_72():
            sw0 = 0
            swRun = False
            swAt = 0
            big.textContent = hms(0)
            b.textContent = "Start"
        big = h("div", {"class": "big", "text": hms(sw0)})
        b = h("button", {"class": "pill pri"}, "Stop" if swRun else "Start")
        r = h("button", {"class": "pill", "onclick": _cboma3_72}, "Reset")
        @arrow
        def _cboma3_73():
            swRun = not swRun
            if swRun:
                swAt = Date.now() - sw0
            b.textContent = "Stop" if swRun else "Start"
        b.onclick = _cboma3_73
        pane.append(big, h("div", {"class": "cbtn"}, b, r))
        @arrow
        def _cboma3_74():
            if swRun:
                sw0 = Date.now() - swAt
                big.textContent = hms(sw0)
        iv = setInterval(_cboma3_74, 100)
    def _cboma3_75():
        mins = h("input", {"type": "number", "min": 1, "max": 600, "value": 5})
        big = h("div", {"class": "big", "text": hms((tm.end - Date.now()) if tm.run else (tm.left or 300000))})
        b = h("button", {"class": "pill pri"}, "Cancel" if tm.run else "Start")
        @arrow
        def _cboma3_76():
            if tm.run:
                tm.run = False
                b.textContent = "Start"
            else:
                tm.left = Math.max(1, (+mins.value) or 5) * 60000
                tm.end = Date.now() + tm.left
                tm.run = True
                b.textContent = "Cancel"
        b.onclick = _cboma3_76
        pane.append(h("label", {"class": "frow"}, "Minutes", mins), big, h("div", {"class": "cbtn"}, b))
        @arrow
        def _cboma3_77():
            if tm.run:
                const l = tm.end - Date.now()
                if l <= 0:
                    tm.run = False
                    big.textContent = hms(0)
                    b.textContent = "Start"
                    OH.notify({"app": "clock", "title": "Timer done", "body": "Your timer finished", "key": "timer:" + Date.now()})
                else:
                    big.textContent = hms(l)
        iv = setInterval(_cboma3_77, 250)
    def _cboma3_78():
        time = h("input", {"type": "time", "value": "07:30"})
        lab = h("input", {"type": "text", "placeholder": "Label (optional)"})
        @arrow
        def _cboma3_79():
            st.alarms.push({"id": OH.uid(), "time": time.value, "label": lab.value.trim(), "on": True})
            OH.save()
            show()
        pane.append(h("div", {"class": "frow"}, time, lab, h("button", {"class": "pill pri", "onclick": _cboma3_79}, "Add alarm")))
        @arrow
        def _cboma3_82(a):
            @arrow
            def _cboma3_83(v):
                a.on = v
                OH.save()
            @arrow
            def _cboma3_84():
                st.alarms = st.alarms.filter(lambda x: x != a)
                OH.save()
                show()
            return pane.appendChild(h("div", {"class": "srow"}, h("div", {}, h("b", {"text": a.time}), h("small", {"text": a.label or "Alarm"})), h("div", {"class": "ab"}, sw(a.on, _cboma3_83), h("button", {"class": "ghost", "onclick": _cboma3_84}, "Delete"))))
        st.alarms.forEach(_cboma3_82)
        if not st.alarms.length:
            pane.appendChild(mut("No alarms yet. Onehub rings (as a notification) at the time you pick, while it is open."))
    views = {"world": _cboma3_68, "stopwatch": _cboma3_71, "timer": _cboma3_75, "alarms": _cboma3_78}
    def show():
        clearInterval(iv)
        nav.textContent = ""
        js(r"""[['world', 'World'], ['stopwatch', 'Stopwatch'], ['timer', 'Timer'], ['alarms', 'Alarms']].forEach(([k, l]) => nav.appendChild(h('button', { class: tab === k ? 'on' : '', onclick: () => { tab = k; show(); } }, l)));""")
        pane.textContent = ""
        views[tab]()
    wrap.append(head("Clock"), nav, pane)
    body.appendChild(wrap)
    show()
N.clock = _cboma3_66
# ---------- Sketch ----------
@arrow
def _cboma3_85(body):
    color = "#0891b2"
    size = 6
    drawing = False
    last = None
    cv = h("canvas", {"class": "sketch"})
    wrap = h("div", {"class": "paint"})
    tools = h("div", {"class": "ptools"})
    @arrow
    def _cboma3_86():
        r = cv.getBoundingClientRect()
        if not r.width:
            return
        keep = cv.toDataURL() if cv.width else None
        cv.width = r.width * devicePixelRatio
        cv.height = r.height * devicePixelRatio
        x = cv.getContext("2d")
        x.fillStyle = "#fff"
        x.fillRect(0, 0, cv.width, cv.height)
        if keep:
            const im = new Image()
            im.onload = lambda: x.drawImage(im, 0, 0)
            im.src = keep
    fit = _cboma3_86
    @arrow
    def _cboma3_88(c):
        @arrow
        def _cboma3_89():
            color = c
        return tools.appendChild(h("button", {"class": "dotc", "style": {"background": c}, "aria-label": c, "onclick": _cboma3_89}))
    ["#0f172a", "#0891b2", "#f97316", "#e11d48", "#16a34a", "#7c3aed", "#ffffff"].forEach(_cboma3_88)
    @arrow
    def _cboma3_90(e):
        size = +e.target.value
    @arrow
    def _cboma3_91():
        x = cv.getContext("2d")
        x.fillStyle = "#fff"
        x.fillRect(0, 0, cv.width, cv.height)
    @arrow
    def _cboma3_92():
        @arrow
        def _cboma3_93(b):
            a = h("a", {"href": URL.createObjectURL(b), "download": "sketch.png"})
            document.body.appendChild(a)
            a.click()
            @arrow
            def _cboma3_94():
                URL.revokeObjectURL(a.href)
                a.remove()
            setTimeout(_cboma3_94, 800)
        cv.toBlob(_cboma3_93)
    tools.append(h("input", {"type": "range", "min": 2, "max": 40, "value": size, "aria-label": "Brush size", "oninput": _cboma3_90}), h("button", {"class": "pill", "onclick": _cboma3_91}, "Clear"), h("button", {"class": "pill", "onclick": _cboma3_92}, "Save PNG"))
    @arrow
    def _cboma3_95(e):
        r = cv.getBoundingClientRect()
        return [(e.clientX - r.left) * devicePixelRatio, (e.clientY - r.top) * devicePixelRatio]
    pt = _cboma3_95
    @arrow
    def _cboma3_96(e):
        drawing = True
        last = pt(e)
        cv.setPointerCapture(e.pointerId)
    cv.addEventListener("pointerdown", _cboma3_96)
    @arrow
    def _cboma3_97(e):
        if not drawing:
            return
        p = pt(e)
        x = cv.getContext("2d")
        x.strokeStyle = color
        x.lineWidth = size * devicePixelRatio
        x.lineCap = x.lineJoin = "round"
        x.beginPath()
        x.moveTo(last[0], last[1])
        x.lineTo(p[0], p[1])
        x.stroke()
        last = p
    cv.addEventListener("pointermove", _cboma3_97)
    @arrow
    def _cboma3_99(t):
        @arrow
        def _cboma3_100():
            drawing = False
        return cv.addEventListener(t, _cboma3_100)
    ["pointerup", "pointercancel"].forEach(_cboma3_99)
    wrap.append(tools, cv)
    body.appendChild(wrap)
    setTimeout(fit, 60)
    new ResizeObserver(fit).observe(cv)
N.paint = _cboma3_85
