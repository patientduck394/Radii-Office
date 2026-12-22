# radix: js wrap
use strict
# ========================================================
# IMBUER NOVA
# A flat, soft layout for Imbuer: a left dock of the ribbon's tabs, a top bar, a floating format capsule,
# a flyout panel with each tab's groups as tiles, and a status pill.
# It keeps Imbuer's own grid, formula bar and sheet tabs, and drives the very same commands:
# every tile carries the ribbon's own data-cmd / data-menu, so Imbuer's click handler runs it.
# Icons: Vadivam first, then Gravity UI, then Lucide (nova-icons.js), then Imbuer's own icons.
# Stored under localStorage key imbuer_layout = 'nova'.
# ========================================================
use strict
if typeof(runCmd) != "function" or not document.getElementById("ribbon"):
    return
KEY = "imbuer_layout"
PIN_KEY = "imbuer_nova_pin"
NI = window.NovaIcons or {}
on = False
built = False
pinned = False
openTab = None
moved = []
# [node, parent, nextSibling] pairs, put back when Nova leaves
capSync = []
panelSync = []
# functions that copy ribbon state into the capsule's and the panel's controls
cur = capSync
def el(tag, cls, html):
    n = document.createElement(tag)
    if cls:
        n.className = cls
    if html != None:
        n.innerHTML = html
    return n
def esc(s):
    def replace_c(c):
        return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c]
    return String("" if s == None else s).replace(regex(r'[&<>"]', "g"), replace_c)
def get(k):
    try:
        return localStorage.getItem(k)
    except Exception as e:
        return None
def put(k, v):
    try:
        localStorage.setItem(k, v)
    except Exception as e:
        pass
# Nova is the default: only a person who picked Classic or Excel (that writes the key) keeps the ribbon
def wantsNova():
    v = get(KEY)
    return v == "nova" or v is null
# ---------- icons ----------
def ic(name, cls):
    d = NI[name]
    if d:
        if d[0] == "g":
            return "<svg class=\"nvi-ic nvi-g" + (" " + cls if cls else "") + "\" viewBox=\"0 0 16 16\" fill=\"currentColor\" aria-hidden=\"true\">" + d[1] + "</svg>"
        return "<svg class=\"nvi-ic" + (" " + cls if cls else "") + "\" viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.8\" stroke-linecap=\"round\" stroke-linejoin=\"round\" aria-hidden=\"true\">" + d[1] + "</svg>"
    try:
        if typeof(ico) == "function":
            return ico(name, "nvi-ic" + (" " + cls if cls else ""))
    except Exception as e:
        pass
    return ""
# B / I / U / ab and friends are icons too
GLYPH = {"B": "bold", "I": "italic", "U": "underline", "ab": "strike", "A": "fontColor", "$": "currency", "%": "percent", "Σ": "sigma"}
# ---------- reading the ribbon ----------
def labelOf(btn):
    s = btn.querySelector(":scope > span")
    return s.innerHTML.replace(regex(r"\s*[▾]\s*$", ""), "") if s else ""
def iconOf(btn):
    i = btn.querySelector("svg[data-n]")
    # Imbuer's own icon keeps its name in data-n
    if i:
        return ic(i.getAttribute("data-n"))
    g = btn.querySelector(".glyph")
    if g:
        const t = g.textContent.trim()
        if GLYPH[t]:
            return ic(GLYPH[t])
        return "<b class=\"nvi-glyph\">" + esc(t) + "</b>"
    return ""
def tile(btn, size):
    b = el("button", "nvi-t nvi-" + size)
    b.type = "button"
    def each_a(a):
        if btn.hasAttribute(a):
            b.setAttribute(a, btn.getAttribute(a))
    ["data-cmd", "data-menu", "title"].forEach(each_a)
    lab = "" if size == "ic" else labelOf(btn)
    car = ""
    if btn.hasAttribute("data-menu") and not btn.hasAttribute("data-cmd") and size != "ic":
        car = "<i class=\"nvi-car\">" + ic("chevDown") + "</i>"
    b.innerHTML = iconOf(btn) + ("<span class=\"nvi-lab\">" + lab + "</span>" if lab else "") + car + ("<i class=\"cbar nvi-cbar\"></i>" if btn.querySelector(".cbar") else "")
    if btn.classList.contains("kd-btn"):
        b.classList.add("nvi-kd")
    const bar = btn.querySelector(".cbar")
    if bar:
        def push_fn():
            x = b.querySelector(".cbar")
            if x and bar.style.background != undefined:
                x.style.background = bar.style.background or bar.style.backgroundColor
        cur.push(push_fn)
    return b
def sizeOf(btn):
    return "big" if btn.classList.contains("big") else ("sm" if btn.classList.contains("sm") else "ic")
def arrow(btn):
    b = el("button", "nvi-t nvi-arrow", ic("chevDown"))
    b.type = "button"
    b.setAttribute("data-menu", btn.getAttribute("data-menu"))
    b.title = (btn.title or "More") + " options"
    return b
# a text field (font, size, number format) that stays in step with the ribbon's own
def combo(c):
    orig = c.querySelector("input")
    wrap = el("span", "nvi-combo" + (" nvi-wide" if c.classList.contains("wide") else (" nvi-narrow" if c.classList.contains("narrow") else "")))
    wrap.title = c.title or ""
    inp = el("input", "nvi-in")
    inp.spellcheck = False
    inp.autocomplete = "off"
    if orig.readOnly:
        inp.readOnly = True
    ar = c.querySelector("[data-menu]")
    wrap.appendChild(inp)
    if ar:
        const a = el("button", "nvi-t nvi-arrow", ic("chevDown"))
        a.type = "button"
        a.setAttribute("data-menu", ar.getAttribute("data-menu"))
        wrap.appendChild(a)
    id = orig.id
    def on_focus():
        try:
            if isEditing():
                commitEdit(0, 0)
        except Exception as e:
            pass
        inp.select()
    inp.addEventListener("focus", on_focus)
    def on_keydown(e):
        if e.key == "Enter" and id == "font-name":
            e.preventDefault()
            const v = inp.value.trim()
            def find_f(f):
                return f[0].toLowerCase() == v.toLowerCase()
            const hit = FONT_LIST.find(find_f)
            setFont(hit[1] if hit else ("'" + v.replace(regex(r"'", "g"), "") + "', sans-serif" if v else ""))
            focusGrid()
        elif e.key == "Enter" and id == "font-size":
            e.preventDefault()
            setFontSize(inp.value)
            focusGrid()
        elif e.key == "Escape":
            sync(True)
            focusGrid()
    inp.addEventListener("keydown", on_keydown)
    def push_fn_2():
        if document.activeElement != inp:
            inp.value = orig.value
            inp.style.fontFamily = orig.style.fontFamily
    cur.push(push_fn_2)
    return wrap
def check(lab):
    cb = lab.querySelector("input[data-pref]")
    key = cb.getAttribute("data-pref")
    l = el("label", "nvi-check")
    box = el("input")
    box.type = "checkbox"
    def on_change():
        togglePref(key)
        sync(True)
    box.addEventListener("change", on_change)
    l.appendChild(box)
    l.appendChild(el("span", "nvi-sw"))
    t = lab.querySelector("span, em")
    l.appendChild(el("span", "nvi-cl", t.innerHTML if t else lab.textContent.trim()))
    l.title = lab.title or ""
    def push_fn_3():
        box.checked = not not prefs[key]
    cur.push(push_fn_3)
    return l
# walk one ribbon container and rebuild it as tiles, keeping its rows and stacks
def convert(src, into):
    convertNodes(src.children, into)
def convertNodes(list, into):
    def call_fn_n(n):
        if n.classList.contains("rsep"):
            into.appendChild(el("i", "nvi-sep"))
            return
        if n.matches("button.split-arrow"):
            return
        # taken with its split
        if n.classList.contains("split"):
            const main = n.querySelector("button.rb")
            const ar = n.querySelector(".split-arrow")
            const sz = sizeOf(main)
            const w = el("span", "nvi-split nvi-sp-" + sz)
            w.appendChild(tile(main, sz))
            if ar:
                w.appendChild(arrow(ar))
            into.appendChild(w)
            return
        if n.matches("button.rb"):
            into.appendChild(tile(n, sizeOf(n)))
            return
        if n.classList.contains("combo"):
            into.appendChild(combo(n))
            return
        if n.classList.contains("rcheck"):
            into.appendChild(check(n))
            return
        if n.classList.contains("row") or n.classList.contains("stack") or n.classList.contains("rg-body"):
            const d = el("div", "nvi-" + ("row" if n.classList.contains("row") else ("stack" if n.classList.contains("stack") else ("cols" if n.classList.contains("col") else "body"))))
            convert(n, d)
            into.appendChild(d)
            return
        if n.tagName == "BUTTON" or n.tagName == "LABEL" or n.tagName == "INPUT":
            into.appendChild(n.cloneNode(True))
            return
        const d = el("div", "nvi-body")
        convert(n, d)
        into.appendChild(d)
    Array.prototype.forEach.call(list, call_fn_n)
# ---------- the tabs: name, icon ----------
TABS = [{"id": "home", "name": "Home", "icon": "home"}, {"id": "insert", "name": "Insert", "icon": "plus"}, {"id": "formulas", "name": "Formulae", "icon": "calc"}, {"id": "data", "name": "Data", "icon": "sortFilter"}, {"id": "view", "name": "View", "icon": "eye"}, {"id": "help", "name": "Help", "icon": "help"}]
def tabLabel(id):
    t = document.querySelector("#ribbon-tabs [data-tab=\"" + id + "\"]")
    return t.textContent.trim() if t else id
# ---------- building ----------
let dock
let bar
let cap
let panel
let panelBody
let panelTitle
let pinBtn
def dockBtn(icon, label, title):
    b = el("button", "nvi-d", ic(icon) + "<span>" + esc(label) + "</span>")
    b.type = "button"
    b.title = title or label
    return b
def build():
    if built:
        return
    built = True
    document.body.appendChild((dock := el("nav", "nvi nvi-dock")))
    dock.id = "nvi-dock"
    dock.setAttribute("aria-label", "Imbuer tabs")
    logo = el("button", "nvi-logo", "<img src=\"favicon-96.png\" alt=\"\">")
    logo.type = "button"
    logo.title = "Imbuer home"
    def on_click():
        try:
            openBackstage("home")
        except Exception as e:
            pass
    logo.addEventListener("click", on_click)
    dock.appendChild(logo)
    main = el("div", "nvi-dock-main")
    dock.appendChild(main)
    def each_t(t):
        b = dockBtn(t.icon, tabLabel(t.id), tabLabel(t.id))
        b.dataset.nvt = t.id
        def on_click_2():
            toggleTab(t.id)
        b.addEventListener("click", on_click_2)
        main.appendChild(b)
    TABS.forEach(each_t)
    end = el("div", "nvi-dock-end")
    dock.appendChild(end)
    file = dockBtn("file", "File", "File: new, open, save and export")
    file.classList.add("nvi-file")
    def on_click_3():
        closePanel()
        try:
            openBackstage("home")
        except Exception as e:
            pass
    file.addEventListener("click", on_click_3)
    lay = dockBtn("layout", "Layout", "Switch layout")
    lay.setAttribute("data-menu", "layout")
    lay.classList.add("nvi-slate")
    theme = dockBtn("moon", "Theme", "Light or dark")
    def on_click_4():
        togglePref("dark")
        paintTheme()
    theme.addEventListener("click", on_click_4)
    theme.classList.add("nvi-theme")
    more = dockBtn("gear", "More", "Settings")
    more.setAttribute("data-cmd", "settings")
    more.classList.add("nvi-slate")
    def each_b(b):
        end.appendChild(b)
    [file, lay, theme, more].forEach(each_b)
    # the top bar: Imbuer's own name box, saved chip, search and share buttons move in while Nova is on
    document.body.appendChild((bar := el("header", "nvi nvi-bar")))
    bar.id = "nvi-bar"
    bar.innerHTML = "<div class=\"nvi-bar-l\"></div><div class=\"nvi-bar-m\"></div><div class=\"nvi-bar-r\"></div>"
    # the flyout panel
    document.body.appendChild((panel := el("aside", "nvi nvi-panel")))
    panel.id = "nvi-panel"
    panel.hidden = True
    panel.innerHTML = "<div class=\"nvi-panel-h\"><b class=\"nvi-panel-t\"></b><span class=\"nvi-grow\"></span><button type=\"button\" class=\"nvi-t nvi-ic nvi-pin\" title=\"Keep this panel open\"></button><button type=\"button\" class=\"nvi-t nvi-ic nvi-x\" title=\"Close (Esc)\"></button></div><div class=\"nvi-panel-b\"></div>"
    panelTitle = panel.querySelector(".nvi-panel-t")
    panelBody = panel.querySelector(".nvi-panel-b")
    pinBtn = panel.querySelector(".nvi-pin")
    pinBtn.innerHTML = ic("pin")
    panel.querySelector(".nvi-x").innerHTML = ic("close")
    def on_click_5():
        setPinned(not pinned)
    pinBtn.addEventListener("click", on_click_5)
    def on_click_6():
        setPinned(False)
        closePanel()
    panel.querySelector(".nvi-x").addEventListener("click", on_click_6)
    # running a command from the panel closes it, unless it is pinned (or Shift is held)
    def on_click_7(e):
        t = e.target.closest("[data-cmd]")
        if t and not pinned and not e.shiftKey:
            setTimeout(closePanel, 0)
    panel.addEventListener("click", on_click_7)
    def on_mousedown(e):
        if not e.target.closest("input, select, textarea"):
            e.preventDefault()
    panel.addEventListener("mousedown", on_mousedown)
    buildCapsule()
    def on_mousedown_2(e):
        if not on or pinned or not openTab:
            return
        if e.target.closest("#nvi-panel, #nvi-dock, .menu, .dlg, #backstage"):
            return
        closePanel()
    document.addEventListener("mousedown", on_mousedown_2, True)
    def on_keydown_2(e):
        if on and e.key == "Escape" and openTab and not document.querySelector(".menu.pop"):
            closePanel()
    document.addEventListener("keydown", on_keydown_2)
# the floating format capsule
def buildCapsule():
    cur = capSync
    cap = el("div", "nvi nvi-capsule")
    cap.id = "nvi-capsule"
    inn = el("div", "nvi-capsule-in")
    cap.appendChild(inn)
    document.body.appendChild(cap)
    src = document.querySelector("#ribbon [data-panel=\"home\"]")
    def find(sel):
        return src and src.querySelector(sel)
    def add(n):
        inn.appendChild(n)
    def sep():
        add(el("i", "nvi-sep"))
    def cmdBtn(cmd):
        b = find("[data-cmd=\"" + cmd + "\"]")
        return tile(b, "ic") if b else None
    def splitBtn(cmd):
        b = find("[data-cmd=\"" + cmd + "\"]")
        if not b:
            return None
        sp = b.closest(".split")
        ar = sp and sp.querySelector(".split-arrow")
        w = el("span", "nvi-split nvi-sp-ic")
        w.appendChild(tile(b, "ic"))
        if ar:
            w.appendChild(arrow(ar))
        return w
    def put2(n):
        if n:
            add(n)
    fc = find("#font-combo")
    sc = find("#size-combo")
    if fc:
        add(combo(fc))
    if sc:
        add(combo(sc))
    put2(cmdBtn("shrinkFont"))
    put2(cmdBtn("growFont"))
    sep()
    def each_c(c):
        put2(cmdBtn(c))
    ["bold", "italic", "underline", "strike"].forEach(each_c)
    sep()
    put2(splitBtn("borderBottom"))
    put2(splitBtn("fillColor"))
    put2(splitBtn("fontColor"))
    sep()
    def each_c_2(c):
        put2(cmdBtn(c))
    ["alignLeft", "alignCenter", "alignRight", "wrap"].forEach(each_c_2)
    sep()
    def each_c_3(c):
        put2(cmdBtn(c))
    ["fmtCurrency", "fmtPercent", "fmtComma", "decLess", "decMore"].forEach(each_c_3)
    sep()
    put2(cmdBtn("keydownCells"))
    # the wrap button shows an icon only in the capsule
    def each_b_2(b):
        b.classList.remove("nvi-sm")
        b.classList.add("nvi-ic")
        l = b.querySelector(".nvi-lab")
        if l:
            l.remove()
    inn.querySelectorAll(".nvi-sm").forEach(each_b_2)
# the flyout
def toggleTab(id):
    if openTab == id:
        closePanel()
    else:
        openPanel(id)
def openPanel(id):
    openTab = id
    # rebuild from the ribbon each time (pro.js and features.js add groups later); the ribbon itself is only read
    panelBody.innerHTML = ""
    panelSync.length = 0
    cur = panelSync
    src = document.querySelector("#ribbon .rpanel[data-panel=\"" + id + "\"]")
    if src:
        def call_fn_g(g):
            card = el("section", "nvi-card")
            label = g.querySelector(".rg-label")
            card.appendChild(el("h4", "nvi-card-h", esc(label.textContent) if label else ""))
            body = el("div", "nvi-card-b")
            def call_fn_c(c):
                if c.classList.contains("rg-label"):
                    return
                if c.classList.contains("rg-body"):
                    const d = el("div", "nvi-" + ("cols" if c.classList.contains("col") else "body"))
                    convert(c, d)
                    body.appendChild(d)
                else:
                    convertNodes([c], body)
            Array.prototype.forEach.call(g.children, call_fn_c)
            card.appendChild(body)
            panelBody.appendChild(card)
        Array.prototype.forEach.call(src.querySelectorAll(":scope > .rgroup"), call_fn_g)
    cur = capSync
    panelBody.scrollTop = 0
    panelTitle.textContent = tabLabel(id)
    panel.hidden = False
    def each_b_3(b):
        b.classList.toggle("on", b.dataset.nvt == id)
    dock.querySelectorAll(".nvi-d[data-nvt]").forEach(each_b_3)
    document.body.classList.add("nvi-panel-open")
    sync(True)
    if pinned:
        shift()
def closePanel():
    if not panel:
        return
    openTab = None
    panel.hidden = True
    def each_b_4(b):
        b.classList.remove("on")
    dock.querySelectorAll(".nvi-d[data-nvt]").forEach(each_b_4)
    document.body.classList.remove("nvi-panel-open")
    shift()
def setPinned(v):
    pinned = not not v
    put(PIN_KEY, "1" if pinned else "0")
    pinBtn.classList.toggle("on", pinned)
    document.body.classList.toggle("nvi-pinned", pinned)
    shift()
# a pinned panel pushes the sheet over instead of covering it
def shift():
    def later_2():
        try:
            afterLayoutShift(0)
        except Exception as e:
            window.dispatchEvent(new Event("resize"))
    setTimeout(later_2, 260)
# ---------- keeping the controls in step with the sheet ----------
timer = 0
def sync():
    if not on:
        return
    def each_f(f):
        try:
            f()
        except Exception as e:
            pass
    capSync.concat(panelSync).forEach(each_f)
    ss = document.querySelector("#save-state")
    document.body.classList.toggle("nvi-saving", not not ss and regex(r"Saving", "").test(ss.textContent))
def paintTheme():
    t = dock and dock.querySelector(".nvi-theme")
    if t:
        t.innerHTML = ic("sun" if document.body.classList.contains("dark") else "moon") + "<span>Theme</span>"
# ---------- moving Imbuer's own parts into the bar ----------
def moveIn(node, to, before):
    if not node or node.dataset.nviMoved:
        return
    moved.push([node, node.parentNode, node.nextSibling])
    node.dataset.nviMoved = "1"
    if before:
        to.insertBefore(node, before)
    else:
        to.appendChild(node)
def fillBar():
    l = bar.querySelector(".nvi-bar-l")
    m = bar.querySelector(".nvi-bar-m")
    r = bar.querySelector(".nvi-bar-r")
    def each_c_4(c):
        if l.querySelector("[data-cmd=\"" + c + "\"]"):
            return
        src = document.querySelector("#titlebar [data-cmd=\"" + c + "\"]")
        b = el("button", "nvi-t nvi-ic nvi-qat", ic(c))
        b.type = "button"
        b.setAttribute("data-cmd", c)
        b.title = src.title if src else c
        l.appendChild(b)
    ["undo", "redo", "save"].forEach(each_c_4)
    moveIn(document.querySelector("#titlebar .tb-title"), l)
    moveIn(document.querySelector("#titlebar .cmd-search"), m)
    def each_n(n):
        if n.matches("[data-cmd=\"settings\"]") or n.classList.contains("cmd-search"):
            return
        moveIn(n, r)
    document.querySelectorAll("#titlebar .tb-right > *").forEach(each_n)
def putBack():
    while moved.length:
        const m = moved.pop()
        try:
            if m[2] and m[2].parentNode == m[1]:
                m[1].insertBefore(m[0], m[2])
            else:
                m[1].appendChild(m[0])
        except Exception as e:
            pass
        del m[0].dataset.nviMoved
# ---------- on / off ----------
share = None
def enter():
    if on:
        return
    if window.innerWidth < 720:
        return
    # phones keep the ribbon
    build()
    on = True
    document.body.classList.add("nvi-on")
    document.body.classList.remove("layout-classic")
    fillBar()
    # a Share button (or anything else) that Imbuer adds to the title bar later follows into Nova
    tr = document.querySelector("#titlebar .tb-right")
    if tr and not share:
        def fn():
            if on:
                fillBar()
        share = new MutationObserver(fn)
        share.observe(tr, {"childList": True})
    paintTheme()
    setPinned(get(PIN_KEY) == "1")
    sync()
    clearInterval(timer)
    timer = setInterval(sync, 400)
    try:
        afterLayoutShift(120)
    except Exception as e:
        pass
def leave():
    if not on:
        return
    on = False
    clearInterval(timer)
    closePanel()
    putBack()
    document.body.classList.remove("nvi-on", "nvi-pinned", "nvi-panel-open")
    try:
        applyPrefs()
    except Exception as e:
        pass
    try:
        afterLayoutShift(120)
    except Exception as e:
        pass
def setNova(v):
    if v:
        put(KEY, "nova")
        enter()
    else:
        put(KEY, "excel")
        leave()
    syncCards()
# ---------- the three-way layout switch ----------
origSetLayout = window.setLayout
def fn_l(l):
    if on:
        setNova(False)
        if prefs.layout == l:
            toast("Imbuer Classic layout: glass, gel and orbs!" if l == "classic" else "Excel layout: clean and familiar!")
            try:
                syncLayoutCards()
            except Exception as e:
                pass
            return
    else:
        put(KEY, "excel")
    origSetLayout(l)
window.setLayout = fn_l
origSync = window.syncLayoutCards
def fn_2():
    origSync()
    syncCards()
window.syncLayoutCards = fn_2
def syncCards():
    def each_b_5(b):
        b.classList.toggle("on", b.dataset.layout == "nova" if on else b.dataset.layout != "nova" and b.classList.contains("on"))
    document.querySelectorAll("[data-layout]").forEach(each_b_5)
def fn_3():
    if on:
        toast("Already in Nova!")
        return
    setNova(True)
    toast("Nova layout: flat, soft and floating!")
registerCommands({"layoutNova": {"label": "Layout: Nova", "icon": "layout", "run": fn_3}})
# the View tab's Layout menu and the Settings page both list Nova
origMenu = MENUS.layout
if origMenu:
    def fn_a(a):
        items = origMenu(a)
        if Array.isArray(items):
            def each_it(it):
                if it and on:
                    it.checked = False
            items.forEach(each_it)
            def fn_4():
                if not on:
                    setNova(True)
                    toast("Nova layout: flat, soft and floating!")
            const nv = {"label": "Nova", "icon": "layout", "checked": on, "run": fn_4}
            let at = -1
            def each_it_2(it, i):
                if it and regex(r"Classic", "").test(it.label or ""):
                    at = i
            items.forEach(each_it_2)
            if at >= 0:
                items.splice(at + 1, 0, nv)
            else:
                items.push(nv)
        return items
    MENUS.layout = fn_a
def novaCard():
    b = el("button", "lay-card" + (" on" if on else ""))
    b.setAttribute("data-layout", "nova")
    b.type = "button"
    b.innerHTML = "<div class=\"lay-thumb lay-nova\"><i class=\"nt-dock\"></i><i class=\"nt-bar\"></i><i class=\"nt-cap\"></i><i class=\"nt-grid\"></i></div><b>Nova</b><span>Flat, soft tiles: a dock, a floating format capsule and a flyout of tools!</span>"
    def on_click_8(e):
        e.stopImmediatePropagation()
        if not on:
            setNova(True)
            toast("Nova layout: flat, soft and floating!")
    b.addEventListener("click", on_click_8)
    return b
bs = document.getElementById("bs-body")
if bs:
    def fn_5():
        cards = bs.querySelector(".lay-cards")
        if cards and not cards.querySelector("[data-layout=\"nova\"]"):
            cards.appendChild(novaCard())
            syncCards()
    new MutationObserver(fn_5).observe(bs, {"childList": True})
# phones keep the ribbon; a window that grows wide enough can use Nova again
def on_resize():
    want = wantsNova()
    if on and window.innerWidth < 720:
        leave()
    elif not on and want and window.innerWidth >= 720:
        enter()
window.addEventListener("resize", on_resize)
def fn_6():
    return on
window.ImbuerNova = {"on": fn_6, "set": setNova, "open": openPanel, "close": closePanel}
if wantsNova():
    # after Imbuer's own start-up (it builds the grid on load)
    def fn_7():
        enter()
    const go = fn_7
    if document.readyState == "complete":
        setTimeout(go, 0)
    else:
        def on_load():
            setTimeout(go, 0)
        window.addEventListener("load", on_load)
