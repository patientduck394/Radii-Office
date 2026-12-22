# radix: js wrap
# OpenDB's Office layout! A glossy cyan ribbon (Home, Tools, Help), a File screen and a status bar with the
# entry counts, on top of OpenDB's own pages. OpenDB Classic (the Aero look) stays one click away!
# (The ribbon itself is the shared office-shell.js!)
js("'use strict'")
app = window.OpenDB
OS = window.OfficeShell
if (not app) or (not OS):
    return
@arrow
def _cbbha7_1(h):
    location.hash = h
    OS.closeBackstage and OS.closeBackstage()
go = _cbbha7_1
plural = lambda n, w: ((n + " ") + w) + ("s" if (n != 1) else "")
@arrow
def _cbbha7_2():
    c = {"article": 0, "media": 0, "paper": 0, "lite": 0, "total": 0}
    @arrow
    def _cbbha7_3(e):
        if c[e.type] != None:
            c[e.type] += 1
        c.total += 1
    app.entries().forEach(_cbbha7_3)
    return c
counts = _cbbha7_2
here = lambda: location.hash.replace(regex("^#\\/?", ""), "").split("?")[0].split("/")
cards = lambda items: OS.bsCards(items)
TYPES = [["article", "Articles", "page"], ["media", "Media", "image"], ["paper", "Papers", "notes"], ["lite", "Lites", "code"]]
NEW = [["article", "Article", "page"], ["media", "Media", "image"], ["paper", "Paper", "notes"], ["lite", "Lite", "code"]]
@arrow
def _cbbha7_4(b):
    c = counts()
    b.innerHTML = "<h1>Welcome to OpenDB!</h1>"
    b.appendChild(cards([{"label": "Write an article", "hint": "Share what you know!", "icon": "page", "run": lambda: go("#/new/article")}, {"label": "Add media", "hint": "Pictures, sound and video!", "icon": "image", "run": lambda: go("#/new/media")}, {"label": "Random entry", "hint": "Surprise me!", "icon": "dice", "run": lambda: go("#/random")}]))
    b.insertAdjacentHTML("beforeend", ((((((((("<h2>The database</h2><div class=\"bb-bs-doc\"><img src=\"favicon.svg\" alt=\"\"><div><b>" + plural(c.total, "entry").replace("entrys", "entries")) + "</b><span>") + c.article) + " articles · ") + c.media) + " media · ") + c.paper) + " papers · ") + c.lite) + " lites, all public domain!</span></div></div>")
@arrow
def _cbbha7_5(b):
    b.innerHTML = "<h1>About OpenDB</h1>"
    b.appendChild(cards([{"label": "About OpenDB", "hint": "What it is and how to join in!", "icon": "info", "run": lambda: go("#/e/opendb")}, {"label": "Templates", "hint": "Notices and boxes for your entries!", "icon": "templates", "run": lambda: go("#/templates")}]))
@arrow
def _cbbha7_6(b):
    b.innerHTML = "<h1>On this device</h1>"
    b.appendChild(cards([{"label": "Your drafts", "hint": "Entries saved in this browser!", "icon": "folder", "run": lambda: go("#/mine")}]))
@arrow
def _cbbha7_7(b):
    b.innerHTML = "<h1>Download</h1>"
    @arrow
    def _cbbha7_8():
        const a = document.createElement("a")
        a.href = "data/index.json"
        a.download = "opendb.json"
        document.body.appendChild(a)
        a.click()
        a.remove()
    b.appendChild(cards([{"label": "Everything (JSON)", "hint": "The whole database, free to reuse!", "icon": "download", "run": _cbbha7_8}]))
backstage = [{"id": "home", "label": "Home", "icon": "home", "render": _cbbha7_4}, {"id": "about", "label": "About", "icon": "info", "render": _cbbha7_5}, {"id": "device", "label": "On this device", "icon": "folder", "render": _cbbha7_6}, {"id": "download", "label": "Download", "icon": "download", "render": _cbbha7_7}]
js(r"""const tabs = [
        { id: 'home', label: 'Home', groups: [
            { label: 'Browse', items: [{ big: true, icon: 'home', label: 'Home', run: () => go('#/'), checked: () => here()[0] === '' }]
                .concat(TYPES.map(([t, l, i]) => ({ big: true, icon: i, label: l, run: () => go('#/browse/' + t), checked: () => here()[0] === 'browse' && here()[1] === t })))
                .concat([{ big: true, icon: 'dice', label: 'Random', run: () => go('#/random') }]) },
            { label: 'New', items: NEW.map(([t, l, i]) => ({ big: true, icon: i, label: 'New\n' + l, run: () => go('#/new/' + t) })) },
            { label: 'Layout', items: [{ big: true, icon: 'layout', label: 'Layout', menu: () => [
                { label: 'OpenDB Office', checked: true, icon: 'layout', run: () => OS.setLayout('office') },
                { label: 'OpenDB Classic', icon: 'sparkle', run: () => OS.setLayout('classic') },
            ] }] },
        ] },
        { id: 'tools', label: 'Tools', groups: [
            { label: 'Library', items: [
                { big: true, icon: 'templates', label: 'Templates', run: () => go('#/templates') },
                { big: true, icon: 'folder', label: 'On this\ndevice', run: () => go('#/mine') },
                { big: true, icon: 'download', label: 'Download\nJSON', run: () => { const a = document.createElement('a'); a.href = 'data/index.json'; a.download = 'opendb.json'; document.body.appendChild(a); a.click(); a.remove(); } },
            ] },
        ] },
        { id: 'help', label: 'Help', groups: [
            { label: 'Learn', items: [
                { big: true, icon: 'info', label: 'About', run: () => go('#/e/opendb') },
                { big: true, icon: 'help', label: 'Quick\nTips', run: () => OS.dialog('OpenDB tips',
                    '<p class="os-dlg-text">Everything here is public domain, so copy and reuse it freely! Search from the box above, write entries from the New group, and your drafts stay on this device until you propose them!</p>',
                    [{ label: 'Got it!', primary: true, value: true }]) },
            ] },
        ] },
    ];""")
declare tabs
@arrow
def _cbbha7_9():
    c = counts()
    return [("<b>" + c.total) + "</b> entries", ("<b>" + c.article) + "</b> articles", ("<b>" + c.media) + "</b> media", ("<b>" + c.paper) + "</b> papers", ("<b>" + c.lite) + "</b> lites"]
@arrow
def _cbbha7_13(q):
    @arrow
    def _cbbha7_15(e):
        @arrow
        def _cbbha7_16():
            location.hash = "#/e/" + e.id
        return {"label": e.title, "icon": "image" if (e.type == "media") else ("code" if (e.type == "lite") else "page"), "where": "OpenDB", "it": {"run": _cbbha7_16}}
    return app.entries().filter(lambda e: (e.title or "").toLowerCase().includes(q)).slice(0, 8).map(_cbbha7_15)
OS.init({"app": "OpenDB", "officeName": "OpenDB Office", "kind": "word", "key": "opendb", "icon": "favicon.svg", "officeHint": "A glossy cyan ribbon with tabs, a File screen and a status bar, like Word!", "classicHint": "The original OpenDB: frosted glass, gel buttons and a sunny sky!", "classicToast": "OpenDB Classic: frosted glass and gel!", "nova": True, "theme": {"accent": "#12b5ea", "accent-d": "#0a8fbd", "accent-l": "#d6f6ff", "title": "#0b9fd0", "gel1": "#9ce9ff", "gel2": "#15cbfe", "gel-border": "#b5f0ff", "gel-glow": "rgba(21, 203, 254, 0.5)", "glow": "rgba(214, 246, 255, 0.9)", "thumb-bg": "#06384a"}, "editor": lambda: None, "title": lambda: "OpenDB", "qat": [{"icon": "page", "title": "New article", "run": lambda: go("#/new/article")}, {"icon": "dice", "title": "Random entry", "run": lambda: go("#/random")}], "tabs": tabs, "backstage": backstage, "status": _cbbha7_9, "views": [], "searchExtra": _cbbha7_13})
# the pages scroll inside the page area now, so jump to the top on every move!
@arrow
def _cbbha7_17():
    v = document.getElementById("view")
    if v:
        v.scrollTop = 0
    OS.sync()
window.addEventListener("hashchange", _cbbha7_17)
# Classic gets a Layout link in the footer!
foot = document.querySelector(".foot-glass")
if foot:
    const a = document.createElement("a")
    a.href = "#"
    a.textContent = "Layout"
    @arrow
    def _cbbha7_18(ev):
        ev.preventDefault()
        box = document.createElement("div")
        box.innerHTML = "<p class=\"os-dlg-text\">Pick a layout! Every entry stays exactly the same!</p>"
        box.appendChild(OS.layoutCards())
        OS.dialog("Layout: OpenDB Office or Classic", box, [{"label": "Done", "primary": True, "value": True}], {"cls": "odb-layout-dlg"})
        setTimeout(OS.syncLayoutCards, 0)
    a.addEventListener("click", _cbbha7_18)
    foot.appendChild(document.createTextNode(" · "))
    foot.appendChild(a)
OS.sync()
