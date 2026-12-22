# radix: js wrap
js("\"use strict\"")
# ========================================================
# IMBUER NOVA
# A flat, soft layout for Imbuer: a left dock of the ribbon's tabs, a top bar, a floating format capsule,
# a flyout panel with each tab's groups as tiles, and a status pill.
# It keeps Imbuer's own grid, formula bar and sheet tabs, and drives the very same commands:
# every tile carries the ribbon's own data-cmd / data-menu, so Imbuer's click handler runs it.
# Icons: Vadivam first, then Gravity UI, then Lucide (nova-icons.js), then Imbuer's own icons.
# Stored under localStorage key imbuer_layout = 'nova'.
# ========================================================
js("'use strict'")
if ((typeof(runCmd)) != "function") or (not document.getElementById("ribbon")):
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
    def _cbusk2_1(c):
        return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c]
    return String("" if (s == None) else s).replace(regex("[&<>\"]", "g"), _cbusk2_1)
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
    return (v == "nova") or (v is null)
# ---------- icons ----------
def ic(name, cls):
    d = NI[name]
    if d:
        if d[0] == "g":
            return ((("<svg class=\"nvi-ic nvi-g" + ((" " + cls) if cls else "")) + "\" viewBox=\"0 0 16 16\" fill=\"currentColor\" aria-hidden=\"true\">") + d[1]) + "</svg>"
        return ((("<svg class=\"nvi-ic" + ((" " + cls) if cls else "")) + "\" viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.8\" stroke-linecap=\"round\" stroke-linejoin=\"round\" aria-hidden=\"true\">") + d[1]) + "</svg>"
    try:
        if (typeof(ico)) == "function":
            return ico(name, "nvi-ic" + ((" " + cls) if cls else ""))
    except Exception as e:
        pass
    return ""
# B / I / U / ab and friends are icons too
GLYPH = {"B": "bold", "I": "italic", "U": "underline", "ab": "strike", "A": "fontColor", "$": "currency", "%": "percent", "Σ": "sigma"}
# ---------- reading the ribbon ----------
def labelOf(btn):
    s = btn.querySelector(":scope > span")
    return s.innerHTML.replace(regex("\\s*[▾]\\s*$", ""), "") if s else ""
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
        return ("<b class=\"nvi-glyph\">" + esc(t)) + "</b>"
    return ""
def tile(btn, size):
    b = el("button", "nvi-t nvi-" + size)
    b.type = "button"
    def _cbusk2_2(a):
        if btn.hasAttribute(a):
            b.setAttribute(a, btn.getAttribute(a))
    ["data-cmd", "data-menu", "title"].forEach(_cbusk2_2)
    lab = "" if (size == "ic") else labelOf(btn)
    car = ""
    if (btn.hasAttribute("data-menu") and (not btn.hasAttribute("data-cmd"))) and (size != "ic"):
        car = ("<i class=\"nvi-car\">" + ic("chevDown")) + "</i>"
    b.innerHTML = ((iconOf(btn) + ((("<span class=\"nvi-lab\">" + lab) + "</span>") if lab else "")) + car) + ("<i class=\"cbar nvi-cbar\"></i>" if btn.querySelector(".cbar") else "")
    if btn.classList.contains("kd-btn"):
        b.classList.add("nvi-kd")
    const bar = btn.querySelector(".cbar")
    if bar:
        def _cbusk2_3():
            x = b.querySelector(".cbar")
            if x and (bar.style.background != undefined):
                x.style.background = bar.style.background or bar.style.backgroundColor
        cur.push(_cbusk2_3)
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
    def _cbusk2_4():
        try:
            if isEditing():
                commitEdit(0, 0)
        except Exception as e:
            pass
        inp.select()
    inp.addEventListener("focus", _cbusk2_4)
    def _cbusk2_5(e):
        if (e.key == "Enter") and (id == "font-name"):
            e.preventDefault()
            const v = inp.value.trim()
            def _cbusk2_6(f):
                return f[0].toLowerCase() == v.toLowerCase()
            const hit = FONT_LIST.find(_cbusk2_6)
            setFont(hit[1] if hit else ((("'" + v.replace(regex("'", "g"), "")) + "', sans-serif") if v else ""))
            focusGrid()
        elif (e.key == "Enter") and (id == "font-size"):
            e.preventDefault()
            setFontSize(inp.value)
            focusGrid()
        elif e.key == "Escape":
            sync(True)
            focusGrid()
    inp.addEventListener("keydown", _cbusk2_5)
    def _cbusk2_7():
        if document.activeElement != inp:
            inp.value = orig.value
            inp.style.fontFamily = orig.style.fontFamily
    cur.push(_cbusk2_7)
    return wrap
def check(lab):
    cb = lab.querySelector("input[data-pref]")
    key = cb.getAttribute("data-pref")
    l = el("label", "nvi-check")
    box = el("input")
    box.type = "checkbox"
    def _cbusk2_8():
        togglePref(key)
        sync(True)
    box.addEventListener("change", _cbusk2_8)
    l.appendChild(box)
    l.appendChild(el("span", "nvi-sw"))
    t = lab.querySelector("span, em")
    l.appendChild(el("span", "nvi-cl", t.innerHTML if t else lab.textContent.trim()))
    l.title = lab.title or ""
    def _cbusk2_9():
        box.checked = not (not prefs[key])
    cur.push(_cbusk2_9)
    return l
# walk one ribbon container and rebuild it as tiles, keeping its rows and stacks
def convert(src, into):
    convertNodes(src.children, into)
def convertNodes(list, into):
    def _cbusk2_10(n):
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
        if (n.classList.contains("row") or n.classList.contains("stack")) or n.classList.contains("rg-body"):
            const d = el("div", "nvi-" + ("row" if n.classList.contains("row") else ("stack" if n.classList.contains("stack") else ("cols" if n.classList.contains("col") else "body"))))
            convert(n, d)
            into.appendChild(d)
            return
        if ((n.tagName == "BUTTON") or (n.tagName == "LABEL")) or (n.tagName == "INPUT"):
            into.appendChild(n.cloneNode(True))
            return
        const d = el("div", "nvi-body")
        convert(n, d)
        into.appendChild(d)
    Array.prototype.forEach.call(list, _cbusk2_10)
# ---------- the tabs: name, icon ----------
TABS = [{"id": "home", "name": "Home", "icon": "home"}, {"id": "insert", "name": "Insert", "icon": "plus"}, {"id": "formulas", "name": "Formulae", "icon": "calc"}, {"id": "data", "name": "Data", "icon": "sortFilter"}, {"id": "view", "name": "View", "icon": "eye"}, {"id": "help", "name": "Help", "icon": "help"}]
def tabLabel(id):
    t = document.querySelector(("#ribbon-tabs [data-tab=\"" + id) + "\"]")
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
    b = el("button", "nvi-d", ((ic(icon) + "<span>") + esc(label)) + "</span>")
    b.type = "button"
    b.title = title or label
    return b
def build():
    if built:
        return
    built = True
    js(r"""document.body.appendChild(dock = el('nav', 'nvi nvi-dock'));""")
    dock.id = "nvi-dock"
    dock.setAttribute("aria-label", "Imbuer tabs")
    logo = el("button", "nvi-logo", "<img src=\"favicon-96.png\" alt=\"\">")
    logo.type = "button"
    logo.title = "Imbuer home"
    def _cbusk2_11():
        try:
            openBackstage("home")
        except Exception as e:
            pass
    logo.addEventListener("click", _cbusk2_11)
    dock.appendChild(logo)
    main = el("div", "nvi-dock-main")
    dock.appendChild(main)
    def _cbusk2_12(t):
        b = dockBtn(t.icon, tabLabel(t.id), tabLabel(t.id))
        b.dataset.nvt = t.id
        def _cbusk2_13():
            toggleTab(t.id)
        b.addEventListener("click", _cbusk2_13)
        main.appendChild(b)
    TABS.forEach(_cbusk2_12)
    end = el("div", "nvi-dock-end")
    dock.appendChild(end)
    file = dockBtn("file", "File", "File: new, open, save and export")
    file.classList.add("nvi-file")
    def _cbusk2_14():
        closePanel()
        try:
            openBackstage("home")
        except Exception as e:
            pass
    file.addEventListener("click", _cbusk2_14)
    lay = dockBtn("layout", "Layout", "Switch layout")
    lay.setAttribute("data-menu", "layout")
    lay.classList.add("nvi-slate")
    theme = dockBtn("moon", "Theme", "Light or dark")
    def _cbusk2_15():
        togglePref("dark")
        paintTheme()
    theme.addEventListener("click", _cbusk2_15)
    theme.classList.add("nvi-theme")
    more = dockBtn("gear", "More", "Settings")
    more.setAttribute("data-cmd", "settings")
    more.classList.add("nvi-slate")
    def _cbusk2_16(b):
        end.appendChild(b)
    [file, lay, theme, more].forEach(_cbusk2_16)
    # the top bar: Imbuer's own name box, saved chip, search and share buttons move in while Nova is on
    js(r"""document.body.appendChild(bar = el('header', 'nvi nvi-bar'));""")
    bar.id = "nvi-bar"
    bar.innerHTML = "<div class=\"nvi-bar-l\"></div><div class=\"nvi-bar-m\"></div><div class=\"nvi-bar-r\"></div>"
    # the flyout panel
    js(r"""document.body.appendChild(panel = el('aside', 'nvi nvi-panel'));""")
    panel.id = "nvi-panel"
    panel.hidden = True
    panel.innerHTML = "<div class=\"nvi-panel-h\"><b class=\"nvi-panel-t\"></b><span class=\"nvi-grow\"></span><button type=\"button\" class=\"nvi-t nvi-ic nvi-pin\" title=\"Keep this panel open\"></button><button type=\"button\" class=\"nvi-t nvi-ic nvi-x\" title=\"Close (Esc)\"></button></div><div class=\"nvi-panel-b\"></div>"
    panelTitle = panel.querySelector(".nvi-panel-t")
    panelBody = panel.querySelector(".nvi-panel-b")
    pinBtn = panel.querySelector(".nvi-pin")
    pinBtn.innerHTML = ic("pin")
    panel.querySelector(".nvi-x").innerHTML = ic("close")
    def _cbusk2_17():
        setPinned(not pinned)
    pinBtn.addEventListener("click", _cbusk2_17)
    def _cbusk2_18():
        setPinned(False)
        closePanel()
    panel.querySelector(".nvi-x").addEventListener("click", _cbusk2_18)
    # running a command from the panel closes it, unless it is pinned (or Shift is held)
    def _cbusk2_19(e):
        t = e.target.closest("[data-cmd]")
        if (t and (not pinned)) and (not e.shiftKey):
            setTimeout(closePanel, 0)
    panel.addEventListener("click", _cbusk2_19)
    def _cbusk2_20(e):
        if not e.target.closest("input, select, textarea"):
            e.preventDefault()
    panel.addEventListener("mousedown", _cbusk2_20)
    buildCapsule()
    def _cbusk2_21(e):
        if ((not on) or pinned) or (not openTab):
            return
        if e.target.closest("#nvi-panel, #nvi-dock, .menu, .dlg, #backstage"):
            return
        closePanel()
    document.addEventListener("mousedown", _cbusk2_21, True)
    def _cbusk2_22(e):
        if ((on and (e.key == "Escape")) and openTab) and (not document.querySelector(".menu.pop")):
            closePanel()
    document.addEventListener("keydown", _cbusk2_22)
# the floating format capsule
def buildCapsule():
    cur = capSync
    cap = el("div", "nvi nvi-capsule")
    cap.id = "nvi-capsule"
    inn = el("div", "nvi-capsule-in")
    cap.appendChild(inn)
    document.body.appendChild(cap)
    src = document.querySelector("#ribbon [data-panel=\"home\"]")
    def _cbusk2_23(sel):
        return src and src.querySelector(sel)
    find = _cbusk2_23
    def _cbusk2_24(n):
        inn.appendChild(n)
    add = _cbusk2_24
    def _cbusk2_25():
        add(el("i", "nvi-sep"))
    sep = _cbusk2_25
    def _cbusk2_26(cmd):
        b = find(("[data-cmd=\"" + cmd) + "\"]")
        return tile(b, "ic") if b else None
    cmdBtn = _cbusk2_26
    def _cbusk2_27(cmd):
        b = find(("[data-cmd=\"" + cmd) + "\"]")
        if not b:
            return None
        sp = b.closest(".split")
        ar = sp and sp.querySelector(".split-arrow")
        w = el("span", "nvi-split nvi-sp-ic")
        w.appendChild(tile(b, "ic"))
        if ar:
            w.appendChild(arrow(ar))
        return w
    splitBtn = _cbusk2_27
    def _cbusk2_28(n):
        if n:
            add(n)
    put2 = _cbusk2_28
    fc = find("#font-combo")
    sc = find("#size-combo")
    if fc:
        add(combo(fc))
    if sc:
        add(combo(sc))
    put2(cmdBtn("shrinkFont"))
    put2(cmdBtn("growFont"))
    sep()
    def _cbusk2_29(c):
        put2(cmdBtn(c))
    ["bold", "italic", "underline", "strike"].forEach(_cbusk2_29)
    sep()
    put2(splitBtn("borderBottom"))
    put2(splitBtn("fillColor"))
    put2(splitBtn("fontColor"))
    sep()
    def _cbusk2_30(c):
        put2(cmdBtn(c))
    ["alignLeft", "alignCenter", "alignRight", "wrap"].forEach(_cbusk2_30)
    sep()
    def _cbusk2_31(c):
        put2(cmdBtn(c))
    ["fmtCurrency", "fmtPercent", "fmtComma", "decLess", "decMore"].forEach(_cbusk2_31)
    sep()
    put2(cmdBtn("keydownCells"))
    # the wrap button shows an icon only in the capsule
    def _cbusk2_32(b):
        b.classList.remove("nvi-sm")
        b.classList.add("nvi-ic")
        l = b.querySelector(".nvi-lab")
        if l:
            l.remove()
    inn.querySelectorAll(".nvi-sm").forEach(_cbusk2_32)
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
    src = document.querySelector(("#ribbon .rpanel[data-panel=\"" + id) + "\"]")
    if src:
        def _cbusk2_33(g):
            card = el("section", "nvi-card")
            label = g.querySelector(".rg-label")
            card.appendChild(el("h4", "nvi-card-h", esc(label.textContent) if label else ""))
            body = el("div", "nvi-card-b")
            def _cbusk2_34(c):
                if c.classList.contains("rg-label"):
                    return
                if c.classList.contains("rg-body"):
                    const d = el("div", "nvi-" + ("cols" if c.classList.contains("col") else "body"))
                    convert(c, d)
                    body.appendChild(d)
                else:
                    convertNodes([c], body)
            Array.prototype.forEach.call(g.children, _cbusk2_34)
            card.appendChild(body)
            panelBody.appendChild(card)
        Array.prototype.forEach.call(src.querySelectorAll(":scope > .rgroup"), _cbusk2_33)
    cur = capSync
    panelBody.scrollTop = 0
    panelTitle.textContent = tabLabel(id)
    panel.hidden = False
    def _cbusk2_35(b):
        b.classList.toggle("on", b.dataset.nvt == id)
    dock.querySelectorAll(".nvi-d[data-nvt]").forEach(_cbusk2_35)
    document.body.classList.add("nvi-panel-open")
    sync(True)
    if pinned:
        shift()
def closePanel():
    if not panel:
        return
    openTab = None
    panel.hidden = True
    def _cbusk2_36(b):
        b.classList.remove("on")
    dock.querySelectorAll(".nvi-d[data-nvt]").forEach(_cbusk2_36)
    document.body.classList.remove("nvi-panel-open")
    shift()
def setPinned(v):
    pinned = not (not v)
    put(PIN_KEY, "1" if pinned else "0")
    pinBtn.classList.toggle("on", pinned)
    document.body.classList.toggle("nvi-pinned", pinned)
    shift()
# a pinned panel pushes the sheet over instead of covering it
def shift():
    def _cbusk2_37():
        try:
            afterLayoutShift(0)
        except Exception as e:
            window.dispatchEvent(new Event("resize"))
    setTimeout(_cbusk2_37, 260)
# ---------- keeping the controls in step with the sheet ----------
timer = 0
def sync():
    if not on:
        return
    def _cbusk2_38(f):
        try:
            f()
        except Exception as e:
            pass
    capSync.concat(panelSync).forEach(_cbusk2_38)
    ss = document.querySelector("#save-state")
    document.body.classList.toggle("nvi-saving", (not (not ss)) and regex("Saving", "").test(ss.textContent))
def paintTheme():
    t = dock and dock.querySelector(".nvi-theme")
    if t:
        t.innerHTML = ic("sun" if document.body.classList.contains("dark") else "moon") + "<span>Theme</span>"
# ---------- moving Imbuer's own parts into the bar ----------
def moveIn(node, to, before):
    if (not node) or node.dataset.nviMoved:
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
    def _cbusk2_39(c):
        if l.querySelector(("[data-cmd=\"" + c) + "\"]"):
            return
        src = document.querySelector(("#titlebar [data-cmd=\"" + c) + "\"]")
        b = el("button", "nvi-t nvi-ic nvi-qat", ic(c))
        b.type = "button"
        b.setAttribute("data-cmd", c)
        b.title = src.title if src else c
        l.appendChild(b)
    ["undo", "redo", "save"].forEach(_cbusk2_39)
    moveIn(document.querySelector("#titlebar .tb-title"), l)
    moveIn(document.querySelector("#titlebar .cmd-search"), m)
    def _cbusk2_40(n):
        if n.matches("[data-cmd=\"settings\"]") or n.classList.contains("cmd-search"):
            return
        moveIn(n, r)
    document.querySelectorAll("#titlebar .tb-right > *").forEach(_cbusk2_40)
def putBack():
    while moved.length:
        const m = moved.pop()
        try:
            if m[2] and (m[2].parentNode == m[1]):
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
    if tr and (not share):
        def _cbusk2_41():
            if on:
                fillBar()
        share = new MutationObserver(_cbusk2_41)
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
def _cbusk2_42(l):
    if on:
        setNova(False)
        if prefs.layout == l:
            toast("Imbuer Classic layout: glass, gel and orbs!" if (l == "classic") else "Excel layout: clean and familiar!")
            try:
                syncLayoutCards()
            except Exception as e:
                pass
            return
    else:
        put(KEY, "excel")
    origSetLayout(l)
window.setLayout = _cbusk2_42
origSync = window.syncLayoutCards
def _cbusk2_43():
    origSync()
    syncCards()
window.syncLayoutCards = _cbusk2_43
def syncCards():
    def _cbusk2_44(b):
        b.classList.toggle("on", (b.dataset.layout == "nova") if on else ((b.dataset.layout != "nova") and b.classList.contains("on")))
    document.querySelectorAll("[data-layout]").forEach(_cbusk2_44)
def _cbusk2_45():
    if on:
        toast("Already in Nova!")
        return
    setNova(True)
    toast("Nova layout: flat, soft and floating!")
registerCommands({"layoutNova": {"label": "Layout: Nova", "icon": "layout", "run": _cbusk2_45}})
# the View tab's Layout menu and the Settings page both list Nova
origMenu = MENUS.layout
if origMenu:
    def _cbusk2_46(a):
        items = origMenu(a)
        if Array.isArray(items):
            def _cbusk2_47(it):
                if it and on:
                    it.checked = False
            items.forEach(_cbusk2_47)
            def _cbusk2_48():
                if not on:
                    setNova(True)
                    toast("Nova layout: flat, soft and floating!")
            const nv = {"label": "Nova", "icon": "layout", "checked": on, "run": _cbusk2_48}
            let at = -1
            def _cbusk2_49(it, i):
                if it and regex("Classic", "").test(it.label or ""):
                    at = i
            items.forEach(_cbusk2_49)
            if at >= 0:
                items.splice(at + 1, 0, nv)
            else:
                items.push(nv)
        return items
    MENUS.layout = _cbusk2_46
def novaCard():
    b = el("button", "lay-card" + (" on" if on else ""))
    b.setAttribute("data-layout", "nova")
    b.type = "button"
    b.innerHTML = "<div class=\"lay-thumb lay-nova\"><i class=\"nt-dock\"></i><i class=\"nt-bar\"></i><i class=\"nt-cap\"></i><i class=\"nt-grid\"></i></div><b>Nova</b><span>Flat, soft tiles: a dock, a floating format capsule and a flyout of tools!</span>"
    def _cbusk2_50(e):
        e.stopImmediatePropagation()
        if not on:
            setNova(True)
            toast("Nova layout: flat, soft and floating!")
    b.addEventListener("click", _cbusk2_50)
    return b
bs = document.getElementById("bs-body")
if bs:
    def _cbusk2_51():
        cards = bs.querySelector(".lay-cards")
        if cards and (not cards.querySelector("[data-layout=\"nova\"]")):
            cards.appendChild(novaCard())
            syncCards()
    new MutationObserver(_cbusk2_51).observe(bs, {"childList": True})
# phones keep the ribbon; a window that grows wide enough can use Nova again
def _cbusk2_52():
    want = wantsNova()
    if on and (window.innerWidth < 720):
        leave()
    elif ((not on) and want) and (window.innerWidth >= 720):
        enter()
window.addEventListener("resize", _cbusk2_52)
def _cbusk2_53():
    return on
window.ImbuerNova = {"on": _cbusk2_53, "set": setNova, "open": openPanel, "close": closePanel}
if wantsNova():
    # after Imbuer's own start-up (it builds the grid on load)
    def _cbusk2_54():
        enter()
    const go = _cbusk2_54
    if document.readyState == "complete":
        setTimeout(go, 0)
    else:
        def _cbusk2_55():
            setTimeout(go, 0)
        window.addEventListener("load", _cbusk2_55)
