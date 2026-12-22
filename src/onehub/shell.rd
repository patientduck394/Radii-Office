# radix: js strict wrap
# Onehub shell: the tablet itself. Status bar, home screen (a Today page and pages of squircle apps), dock, app windows, recents, notification shade.
OH = window.OH
h = OH.h
st = OH.state
SQ = "url(\"data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 100 100'%3E%3Cpath d='M50 0C86 0 100 14 100 50S86 100 50 100 0 86 0 50 14 0 50 0z'/%3E%3C/svg%3E\")"
document.documentElement.style.setProperty("--sq", SQ)
# Vadivam icons (vadivam.js) by name; a raw path string still works
def svg(d, w):
    return "<svg viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"" + (w or 1.7) + "\" stroke-linecap=\"round\" stroke-linejoin=\"round\" aria-hidden=\"true\">" + ((window.OH_V or {})[d] or "<path d=\"" + d + "\"/>") + "</svg>"
def vi_2(n, w):
    return svg(n, w)
OH.vi = vi_2
OH.svg = svg
I = {"bell": "bell", "home": "house", "recents": "layers", "tab": "expand", "sync": "refresh-cw", "moon": "moon", "x": "x", "refresh": "refresh-cw"}
OH.I = I
# ---------- apps ----------
def default_installed():
    def map_a(a):
        return a.id
    return ["files", "store", "settings"].concat(window.OH_CATALOG.map(map_a), ["notes", "calc", "clock", "paint"])
OH.defaultInstalled = default_installed
def installed_ids():
    return st.installed or OH.defaultInstalled()
OH.installedIds = installed_ids
def apps_2():
    web = st.web or []
    ids = OH.installedIds()
    def map_id(id):
        return OH.findApp(id)
    def keep_w(w):
        return not ids.includes(w.id)
    return ids.map(map_id).filter(Boolean).concat(web.filter(keep_w))
OH.apps = apps_2
def install_2(id):
    l = OH.installedIds().slice()
    if not l.includes(id):
        l.push(id)
    st.installed = l
    OH.save()
    OH.emit("state")
OH.install = install_2
def uninstall_2(id):
    a = OH.findApp(id)
    if a and a.core:
        return
    def keep_x(x):
        return x != id
    st.installed = OH.installedIds().filter(keep_x)
    def keep_w_2(w):
        return w.id != id
    st.web = (st.web or []).filter(keep_w_2)
    w = wins.get(id)
    if w:
        closeWin(id)
    OH.save()
    OH.emit("state")
OH.uninstall = uninstall_2
def is_installed(id):
    def any_w(w):
        return w.id == id
    return OH.installedIds().includes(id) or (st.web or []).some(any_w)
OH.isInstalled = is_installed
def icon_el(a, cls):
    box = h("span", {"class": "sq " + (cls or "")})
    # apps without their own icon get the Polka Swimsuit look (Chlorine, Tangerine and friends): dots on a color, a white drawing with a dark glow
    POLKA = (OH.POLKA := {"chlorine": ["#22d3ee", "#f0fdff", "#0a3a4a"], "tangerine": ["#ff7a1a", "#fff1e3", "#4a1a03"], "peach": ["#ff9f5a", "#fff5ec", "#5a2a0d"], "sky": ["#38bdf8", "#f5fbff", "#0c2d48"], "amber": ["#fb8c00", "#fff4e6", "#4a2400"]})
    def polka(name):
        p = POLKA[name] or POLKA.chlorine
        box.classList.add("polka")
        box.style.setProperty("--m", p[0])
        box.style.setProperty("--mx", p[1])
        box.style.setProperty("--mk", p[2])
    if a.kind == "native":
        polka(a.polka)
        box.innerHTML = "<span class=\"vg\">" + svg(a.vi, 1.7) + "</span>"
    elif a.kind == "web":
        polka(a.polka or Object.keys(POLKA)[(a.name or "").length % 5])
        box.classList.add("letter")
        box.innerHTML = "<span class=\"vg\">" + OH.esc((a.name or "?").slice(0, 1).toUpperCase()) + "</span>"
    else:
        if a.plain:
            box.classList.add("plain")
        im = h("img", {"src": a.icon, "alt": "", "draggable": "false"})
        def onerror_2():
            polka("sky")
            box.classList.add("letter")
            box.innerHTML = "<span class=\"vg\">" + OH.esc(a.name.slice(0, 1)) + "</span>"
        im.onerror = onerror_2
        box.appendChild(im)
    return box
OH.iconEl = icon_el
# ---------- the frame of the tablet ----------
root = document.getElementById("tablet")
wall = h("div", {"id": "wall"}, h("canvas", {"id": "bg-canvas"}), h("i", {"class": "b1"}), h("i", {"class": "b2"}), h("i", {"class": "b3"}))
clockEl = h("b", {"id": "tm"})
dateEl = h("span", {"id": "dt"})
syncDot = h("i", {"id": "syncdot", "title": "Sync"})
bellBadge = h("em", {"class": "bdg", "hidden": True})
def onclick_2():
    return toggleShade()
bell = h("button", {"id": "bell", "aria-label": "Notifications", "onclick": onclick_2}, h("span", {"html": svg(I.bell)}), bellBadge)
batt = h("span", {"id": "batt"})
def onclick_3():
    return toggleShade()
status = h("header", {"id": "status"}, h("div", {"class": "l", "onclick": onclick_3}, clockEl, dateEl), h("div", {"class": "r"}, syncDot, batt, bell))
screen = h("main", {"id": "screen"})
homeEl = h("section", {"id": "home"})
winsEl = h("div", {"id": "wins"})
screen.append(homeEl)
dock = h("nav", {"id": "dock", "aria-label": "Dock"})
bar = h("footer", {"id": "bar"})
shade = h("aside", {"id": "shade", "hidden": True})
switcher = h("div", {"id": "switcher", "hidden": True})
banners = h("div", {"id": "banners"})
handle = h("div", {"id": "handle"})
root.append(wall, status, screen, dock, bar, winsEl, handle, shade, switcher, banners)
def tick():
    d = Date()
    clockEl.textContent = d.toLocaleTimeString([], {"hour": "numeric", "minute": "2-digit"})
    dateEl.textContent = d.toLocaleDateString([], {"weekday": "short", "month": "short", "day": "numeric"})
setInterval(tick, 5000)
tick()
if navigator.getBattery:
    def then_b(b):
        def u():
            batt.textContent = Math.round(b.level * 100) + "%" + (" ⚡" if b.charging else "")
        u()
        b.addEventListener("levelchange", u)
        b.addEventListener("chargingchange", u)
    def on_error():
        pass
    navigator.getBattery().then(then_b).catch(on_error)
def on_fn():
    s = OH.sync.status
    syncDot.className = s
    syncDot.title = "Your saves are in sync" if s == "ok" else ("Sync problem: " + OH.sync.error if s == "error" else "Connecting to your Radii apps...")
OH.on("sync-status", on_fn)
def paintBadge():
    n = OH.unreadCount()
    bellBadge.hidden = not n
    bellBadge.textContent = "9+" if n > 9 else n
OH.on("notify", paintBadge)
paintBadge()
# ---------- looks ----------
WALLS = {"pool": "Pool", "sunset": "Sunset", "night": "Night", "mono": "Paper"}
OH.WALLS = WALLS
def apply_look():
    t = st.theme
    root.dataset.wall = t.wall
    root.dataset.dark = "1" if t.dark else ""
    root.classList.toggle("nolabels", t.labels == False)
    document.documentElement.style.setProperty("--ac", t.accent or "#06b6d4")
    rgb = parseInt((t.accent or "#06b6d4").slice(1), 16)
    document.documentElement.style.setProperty("--ac-rgb", [rgb >> 16 & 255, rgb >> 8 & 255, rgb & 255].join(","))
    if t.custom:
        forin k in t.custom:
            document.documentElement.style.setProperty(k, t.custom[k])
        root.dataset.custom = "1"
    else:
        root.dataset.custom = ""
        def each_k(k):
            return document.documentElement.style.removeProperty(k)
        ["--wall1", "--wall2", "--wall3"].forEach(each_k)
OH.applyLook = apply_look
# ---------- home: a Today page, then pages of apps ----------
page = 0
pager = h("div", {"id": "pager"})
dots = h("div", {"id": "dots"})
homeEl.append(pager, dots)
def appButton(a, edit):
    def onclick_4():
        if editing:
            return
        openApp(a.id)
    b = h("button", {"class": "app", "data-id": a.id, "title": a.desc or a.name, "onclick": onclick_4}, OH.iconEl(a), h("span", {"class": "nm", "text": a.name}))
    n = OH.badges[a.id]
    if n:
        b.appendChild(h("em", {"class": "bdg", "text": "99+" if n > 99 else n}))
    if editing and not a.core:
        def onclick_5(e):
            e.stopPropagation()
            OH.uninstall(a.id)
        b.appendChild(h("i", {"class": "rm", "title": "Remove " + a.name, "onclick": onclick_5}, "×"))
    let tm
    def on_pointerdown():
        def later():
            setEditing(True)
        tm = setTimeout(later, 650)
    b.addEventListener("pointerdown", on_pointerdown)
    def each_ev(ev):
        def on_2():
            return clearTimeout(tm)
        return b.addEventListener(ev, on_2)
    ["pointerup", "pointerleave", "pointercancel"].forEach(each_ev)
    if editing:
        b.draggable = True
        def on_dragstart(e):
            e.dataTransfer.setData("text/oh-app", a.id)
        b.addEventListener("dragstart", on_dragstart)
        def on_dragover(e):
            return e.preventDefault()
        b.addEventListener("dragover", on_dragover)
        def on_drop(e):
            e.preventDefault()
            from_ = e.dataTransfer.getData("text/oh-app")
            if not from_ or from_ == a.id:
                return
            def keep_x_2(x):
                return x != from_
            l = OH.installedIds().filter(keep_x_2)
            i = l.indexOf(a.id)
            l.splice(i, 0, from_)
            st.installed = l
            OH.save()
            render()
        b.addEventListener("drop", on_drop)
    return b
editing = False
def setEditing(v):
    editing = v
    root.classList.toggle("editing", v)
    render()
def todayPage():
    ev = OH.todayEvents()
    tasks = OH.dueTasks()
    docs = OH.docs().slice(0, 4)
    P = OH.phos
    def card(title, *kids):
        return h("section", {"class": "wd"}, h("h3", {"text": title}), *kids)
    def row(a, t, s, fn):
        return h("button", {"class": "wrow", "onclick": fn}, OH.iconEl(a, "xs") if a else None, h("span", {}, h("b", {"text": t}), h("small", {"text": s or ""})))
    def fn_2():
        hr = Date().getHours()
        return "Good night" if hr < 5 else ("Good morning" if hr < 12 else ("Good afternoon" if hr < 18 else "Good evening"))
    def map_e(e):
        def row_fn():
            return openApp("hexa")
        return row(OH.findApp("hexa"), e.title, e.time or "All day", row_fn)
    def row_fn_2():
        return openApp("taskra")
    def map_d(d):
        def row_fn_3():
            return openApp(d.app, {"file": d.id})
        return row(OH.findApp(d.app) or None, d.name, (OH.findApp(d.app).name if OH.findApp(d.app) else d.app) + " · " + (OH.ago(d.modified) if d.modified else "new"), row_fn_3)
    def row_fn_4():
        return openApp("phosphor")
    def row_fn_5():
        return openApp("phosphor")
    def map_n(n):
        def row_fn_6():
            return toggleShade(True)
        return row(OH.findApp(n.app) or None, n.title, n.body, row_fn_6)
    el = h("div", {"class": "today"}, h("div", {"class": "hello"}, h("h1", {"text": fn_2()}), h("p", {"text": "Everything from your Radii apps is here." if OH.sync.status == "ok" else ("Could not reach your Radii apps yet." if OH.sync.status == "error" else "Connecting your Radii apps...")})), h("div", {"class": "wgrid"}, card("Today", ev.slice(0, 4).map(map_e) if ev.length else [h("p", {"class": "mut", "text": "No events today."})], row(OH.findApp("taskra"), tasks.length + " task" + ("" if tasks.length == 1 else "s") + " to do", tasks[0].title, row_fn_2) if tasks.length else None), card("Recent documents", docs.map(map_d) if docs.length else [h("p", {"class": "mut", "text": "Documents you make in any Radii app show up here."})]), card("Phosphor", [row(OH.findApp("phosphor"), P.me.display or P.me.username if P.me else "Signed in", P.unread + " unread" + (", " + P.mentions + " mentions" if P.mentions else "") if P.unread else "You are all caught up", row_fn_4)] if P.status == "in" else [row(OH.findApp("phosphor"), "Sign in to Phosphor" if P.status == "out" else "Open Phosphor", "Waiting for the Phosphor update" if P.status == "blocked" else "Chat with your teams", row_fn_5)]), card("Notifications", st.notifs.slice(0, 3).map(map_n) if st.notifs.length else [h("p", {"class": "mut", "text": "Nothing new."})])))
    return el
def render():
    apps = OH.apps()
    W = pager.clientWidth or 900
    H = pager.clientHeight or 600
    cols = Math.max(3, Math.floor((W - 40) / 124))
    rows = Math.max(2, Math.floor((H - 30) / 128))
    per = cols * rows
    pager.textContent = ""
    dots.textContent = ""
    pages = [h("div", {"class": "pg"}, todayPage())]
    cfor let i = 0; i < apps.length; i += per:
        def map_a_2(a):
            return appButton(a)
        g = h("div", {"class": "pg"}, h("div", {"class": "grid", "style": {"gridTemplateColumns": "repeat(" + cols + ", minmax(0, 1fr))"}}, apps.slice(i, i + per).map(map_a_2)))
        pages.push(g)
    def each_p(p):
        return pager.appendChild(p)
    pages.forEach(each_p)
    def each(_, i):
        def onclick_6():
            page = i
            pager.scrollTo({"left": i * pager.clientWidth, "behavior": "smooth"})
        return dots.appendChild(h("button", {"class": "on" if i == page else "", "aria-label": "Page " + (i + 1), "onclick": onclick_6}))
    pages.forEach(each)
    if editing:
        def onclick_7():
            return setEditing(False)
        dots.appendChild(h("button", {"class": "done", "onclick": onclick_7}, "Done"))
    def frame_2():
        pager.scrollLeft = page * pager.clientWidth
    requestAnimationFrame(frame_2)
    renderDock()
def on_scroll():
    p = Math.round(pager.scrollLeft / Math.max(1, pager.clientWidth))
    if p != page:
        page = p
        def each_d(d, i):
            return d.classList.toggle("on", i == p)
        [*dots.querySelectorAll("button:not(.done)")].forEach(each_d)
pager.addEventListener("scroll", on_scroll)
OH.renderHome = render
let rt
def on_resize():
    clearTimeout(rt)
    rt = setTimeout(render, 150)
addEventListener("resize", on_resize)
def each_t(t):
    def on_fn_2():
        clearTimeout(rt)
        def later_2():
            if not editing:
                render()
        rt = setTimeout(later_2, 200)
    return OH.on(t, on_fn_2)
["state", "badges", "saves", "phosphor", "sync-status"].forEach(each_t)
# ---------- dock and bottom bar ----------
def renderDock():
    dock.textContent = ""
    def map_id_2(id):
        return OH.findApp(id)
    def keep_a(a):
        return a and OH.isInstalled(a.id)
    fav = (st.dock or ["files", "writeout", "phosphor", "hexa", "store"]).map(map_id_2).filter(keep_a)
    def keep_id(id):
        def any_f(f):
            return f.id == id
        return not fav.some(any_f)
    def map_id_3(id):
        return OH.findApp(id)
    recent = [*wins.keys()].filter(keep_id).slice(-2).map(map_id_3).filter(Boolean)
    def each_a(a):
        def onclick_8():
            return openApp(a.id)
        b = h("button", {"class": "dk" + (" run" if wins.has(a.id) else "") + (" cur" if current == a.id else ""), "title": a.name, "onclick": onclick_8}, OH.iconEl(a))
        n = OH.badges[a.id]
        if n:
            b.appendChild(h("em", {"class": "bdg", "text": n}))
        dock.appendChild(b)
    fav.concat(recent).forEach(each_a)
def barBtn(cls, ic, label, fn):
    return h("button", {"class": cls, "aria-label": label, "title": label, "onclick": fn, "html": svg(ic)})
titleEl = h("span", {"id": "wtitle"})
def bar_btn_fn():
    return toggleSwitcher()
def onclick_9():
    return goHome()
def bar_btn_fn_2():
    w = wins.get(current)
    if w and w.url:
        window.open(w.url, "_blank", "noopener")
bar.append(barBtn("b-rec", I.recents, "All open apps", bar_btn_fn), h("button", {"id": "homebtn", "aria-label": "Home", "title": "Home", "onclick": onclick_9}, h("i")), titleEl, barBtn("b-tab", I.tab, "Open this app in its own tab", bar_btn_fn_2))
# ---------- windows ----------
wins = Map()
current = None
OH.wins = wins
def openApp(id, opt):
    a = OH.findApp(id)
    if not a:
        return
    opt = opt or {}
    if a.kind == "radii" or a.kind == "web":
        url = OH.appUrl(a, opt.file)
        if a.mode == "tab":
            window.open(url, "_blank", "noopener")
            return
        let w = wins.get(id)
        if w and opt.file != None and w.file != opt.file:
            w.iframe.src = url
            w.file = opt.file
            w.url = url
        if not w:
            iframe = h("iframe", {"src": url, "title": a.name, "allow": "clipboard-read; clipboard-write; fullscreen; autoplay; microphone; camera"})
            const el = h("div", {"class": "win"}, h("div", {"class": "wload"}, OH.iconEl(a, "lg"), h("p", {"text": "Opening " + a.name + "..."})), iframe)
            def on_load():
                return el.classList.add("ready")
            iframe.addEventListener("load", on_load)
            winsEl.appendChild(el)
            w = {"id": id, "app": a, "el": el, "iframe": iframe, "url": url, "file": opt.file}
            wins.set(id, w)
            if wins.size > 8:
                def find_k(k):
                    return k != id and k != current
                old = [*wins.keys()].find(find_k)
                if old:
                    closeWin(old)
        show(id)
    else:
        let w = wins.get(id)
        if not w:
            body = h("div", {"class": "nview"})
            const el = h("div", {"class": "win native ready"}, body)
            winsEl.appendChild(el)
            w = {"id": id, "app": a, "el": el, "body": body, "url": ""}
            wins.set(id, w)
            def fn_3():
                body.textContent = "This app is not ready yet."
            (OH.native[id] or (fn_3))(body, {"app": a, "open": openApp, "opt": opt})
        elif OH.native[id] and OH.native[id].refresh:
            OH.native[id].refresh(w.body, opt)
        show(id)
OH.open = openApp
def show(id):
    def each_w(w):
        w.el.classList.toggle("on", w.id == id)
    wins.forEach(each_w)
    current = id
    root.classList.add("inapp")
    homeEl.classList.add("hide")
    titleEl.textContent = wins.get(id).app.name
    bar.classList.add("app")
    closeShade()
    closeSwitcher()
    renderDock()
    hOpen = False
    renderHandle()
    if window.VidaBg:
        VidaBg.pulse()
    w = wins.get(id)
    if w.iframe:
        try:
            w.iframe.focus()
        except Exception as e:
            # ok
            pass
def goHome():
    current = None
    def each_w_2(w):
        return w.el.classList.remove("on")
    wins.forEach(each_w_2)
    root.classList.remove("inapp")
    homeEl.classList.remove("hide")
    titleEl.textContent = ""
    bar.classList.remove("app")
    closeShade()
    closeSwitcher()
    renderDock()
def closeWin(id):
    w = wins.get(id)
    if not w:
        return
    w.el.remove()
    wins.delete(id)
    if current == id:
        goHome()
    else:
        renderDock()
    renderSwitcher()
OH.goHome = goHome
OH.closeWin = closeWin
# ---------- the swipe bar: a thin strip at the bottom of an open app. It only shows when you point at it; swipe it UP to go Home. Next to it three dots open Apps, Alerts and In a tab ----------
hOpen = False
def renderHandle():
    handle.textContent = ""
    handle.classList.toggle("open", hOpen)
    def mk(cls, ic, label, fn):
        def onclick_10(e):
            e.stopPropagation()
            fn()
        return h("button", {"class": cls, "title": label, "aria-label": label, "onclick": onclick_10}, h("span", {"html": svg(ic, 2.2)}), h("b", {"text": label}))
    def onclick_11(e):
        e.stopPropagation()
        hOpen = not hOpen
        renderHandle()
    def mk_fn():
        hOpen = False
        renderHandle()
        toggleSwitcher()
    def mk_fn_2():
        hOpen = False
        renderHandle()
        toggleShade()
    def mk_fn_3():
        w = wins.get(current)
        if w and w.url:
            window.open(w.url, "_blank", "noopener")
    handle.append(h("div", {"class": "sbar", "title": "Swipe up to go Home", "role": "button", "aria-label": "Swipe up to go Home"}, h("i")), h("button", {"class": "hgrip", "title": "Close" if hOpen else "More", "aria-label": "More", "onclick": onclick_11}, h("i")), h("div", {"class": "hmore"}, mk("hb", I.recents, "Apps", mk_fn), mk("hb", I.bell, "Alerts", mk_fn_2), mk("hb", I.tab, "In a tab", mk_fn_3)))
block:
    drag = None
    def on_pointerdown_2(e):
        if e.button != 0 or e.target.closest(".hgrip, .hmore"):
            return
        drag = {"y": e.clientY, "id": e.pointerId, "done": False}
        try:
            handle.setPointerCapture(e.pointerId)
        except Exception as err:
            # ok
            pass
        handle.classList.add("pull")
    handle.addEventListener("pointerdown", on_pointerdown_2)
    def on_pointermove(e):
        if not drag or drag.done:
            return
        dy = e.clientY - drag.y
        handle.style.setProperty("--pull", Math.max(-60, Math.min(0, dy)) + "px")
        if dy < -42:
            drag.done = True
            handle.classList.remove("pull")
            handle.style.removeProperty("--pull")
            hOpen = False
            goHome()
            renderHandle()
    handle.addEventListener("pointermove", on_pointermove)
    def fn_4():
        if not drag:
            return
        drag = None
        handle.classList.remove("pull")
        handle.style.removeProperty("--pull")
    end = fn_4
    handle.addEventListener("pointerup", end)
    handle.addEventListener("pointercancel", end)
renderHandle()
def on_pointerdown_3(e):
    if hOpen and not handle.contains(e.target):
        hOpen = False
        renderHandle()
document.addEventListener("pointerdown", on_pointerdown_3, True)
# ---------- recents ----------
def renderSwitcher():
    switcher.textContent = ""
    list = [*wins.values()]
    def onclick_12():
        [*wins.keys()].forEach(closeWin)
        closeSwitcher()
    switcher.append(h("div", {"class": "sw-top"}, h("b", {"text": "Open apps"}), h("button", {"onclick": onclick_12}, "Close all") if list.length else None))
    if not list.length:
        switcher.appendChild(h("p", {"class": "mut", "text": "No apps are open."}))
    row = h("div", {"class": "sw-row"})
    def each_w_3(w):
        def onclick_13():
            return openApp(w.id)
        def onclick_14(e):
            e.stopPropagation()
            closeWin(w.id)
        return row.appendChild(h("div", {"class": "sw-card" + (" cur" if w.id == current else ""), "onclick": onclick_13}, OH.iconEl(w.app, "lg"), h("b", {"text": w.app.name}), h("button", {"class": "sw-x", "aria-label": "Close " + w.app.name, "onclick": onclick_14}, "×")))
    list.forEach(each_w_3)
    switcher.appendChild(row)
    def onclick_15(e):
        if e.target == switcher:
            closeSwitcher()
    switcher.onclick = onclick_15
def toggleSwitcher():
    if switcher.hidden:
        renderSwitcher()
        switcher.hidden = False
        closeShade()
    else:
        closeSwitcher()
def closeSwitcher():
    switcher.hidden = True
# ---------- notification shade ----------
def renderShade():
    shade.textContent = ""
    def tile(cls, ic, label, on, fn):
        return h("button", {"class": "qt" + (" on" if on else ""), "onclick": fn}, h("span", {"html": svg(ic)}), h("small", {"text": label}))
    def onclick_16():
        return OH.clearNotifs()
    async def tile_fn():
        await OH.sync.importAll()
        renderShade()
    def tile_fn_2():
        st.dnd = not st.dnd
        OH.save()
        renderShade()
    def tile_fn_3():
        st.theme.dark = not st.theme.dark
        OH.save()
        OH.applyLook()
        renderShade()
    def tile_fn_4():
        if "Notification" in window:
            Notification.requestPermission().then(renderShade)
    shade.append(h("div", {"class": "sh-top"}, h("h2", {"text": "Notifications"}), h("div", {}, h("button", {"class": "sh-clear", "onclick": onclick_16}, "Clear all") if st.notifs.length else None, h("button", {"class": "sh-close", "aria-label": "Close", "onclick": closeShade, "html": svg(I.x)}))), h("div", {"class": "qts"}, tile("", I.sync, "Sync now", False, tile_fn), tile("", I.moon, "Do not disturb", st.dnd, tile_fn_2), tile("", I.moon, "Dark", st.theme.dark, tile_fn_3), tile("", I.bell, "Alerts", "Notification" in window and Notification.permission == "granted", tile_fn_4)))
    list = h("div", {"class": "nl"})
    if not st.notifs.length:
        list.appendChild(h("p", {"class": "mut big", "text": "You are all caught up!"}))
    def each_n(n):
        a = OH.findApp(n.app)
        def onclick_17():
            n.read = True
            OH.save()
            openApp(n.open or n.app)
        def onclick_18(e):
            e.stopPropagation()
            def keep_x_3(x):
                return x != n
            st.notifs = st.notifs.filter(keep_x_3)
            OH.save()
            OH.emit("notify", None)
            renderShade()
        list.appendChild(h("div", {"class": "nitem" + ("" if n.read else " new"), "onclick": onclick_17}, OH.iconEl(a, "xs") if a else h("span", {"class": "sq xs letter", "style": {"background": "linear-gradient(145deg,#94a3b8,#475569)"}, "text": "i"}), h("div", {"class": "tx"}, h("b", {"text": n.title}), h("small", {"text": n.body})), h("time", {"text": OH.ago(n.t)}), h("button", {"class": "nx", "aria-label": "Dismiss", "onclick": onclick_18, "html": svg(I.x)})))
    st.notifs.slice(0, 40).forEach(each_n)
    shade.appendChild(list)
def toggleShade(force):
    if shade.hidden or force:
        renderShade()
        shade.hidden = False
        closeSwitcher()
        OH.markRead()
    else:
        closeShade()
def closeShade():
    shade.hidden = True
def on_fn_3():
    if not shade.hidden:
        renderShade()
OH.on("notify", on_fn_3)
def on_pointerdown_4(e):
    if not shade.hidden and not shade.contains(e.target) and not status.contains(e.target):
        closeShade()
document.addEventListener("pointerdown", on_pointerdown_4, True)
# swipe down from the top opens the shade
sy = None
def on_pointerdown_5(e):
    sy = e.clientY
status.addEventListener("pointerdown", on_pointerdown_5)
def on_pointerup(e):
    if sy != None and e.clientY - sy > 40:
        toggleShade(True)
    sy = None
addEventListener("pointerup", on_pointerup)
# ---------- banners ----------
def on_fn_4(n):
    if not n or st.dnd:
        return
    a = OH.findApp(n.app)
    def onclick_19():
        b.remove()
        openApp(n.open or n.app)
    b = h("div", {"class": "banner", "onclick": onclick_19}, OH.iconEl(a, "xs") if a else h("span", {"class": "sq xs letter", "style": {"background": "linear-gradient(145deg,#22d3ee,#0891b2)"}, "text": "O"}), h("div", {}, h("b", {"text": n.title}), h("small", {"text": n.body})))
    banners.appendChild(b)
    def later_3():
        return b.classList.add("in")
    setTimeout(later_3, 20)
    def later_4():
        b.classList.remove("in")
        def later_5():
            return b.remove()
        setTimeout(later_5, 400)
    setTimeout(later_4, 5200)
OH.on("notify", on_fn_4)
def on_keydown(e):
    if e.key == "Escape":
        if not shade.hidden:
            closeShade()
        elif not switcher.hidden:
            closeSwitcher()
        elif editing:
            setEditing(False)
        elif current and not regex(r"INPUT|TEXTAREA", "").test(e.target.tagName or ""):
            goHome()
addEventListener("keydown", on_keydown)
def on_pointerdown_6(e):
    if editing and e.target == homeEl:
        setEditing(False)
homeEl.addEventListener("pointerdown", on_pointerdown_6)
def start_2():
    OH.applyLook()
    render()
OH.start = start_2
