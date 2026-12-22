# radix: js strict wrap
# OpenDB's Office layout! A glossy cyan ribbon (Home, Tools, Help), a File screen and a status bar with the
# entry counts, on top of OpenDB's own pages. OpenDB Classic (the Aero look) stays one click away!
# (The ribbon itself is the shared office-shell.js!)
app = window.OpenDB
OS = window.OfficeShell
if not app or not OS:
    return
def go(h):
    location.hash = h
    OS.closeBackstage and OS.closeBackstage()
def plural(n, w):
    return n + " " + w + ("s" if n != 1 else "")
def counts():
    c = {"article": 0, "media": 0, "paper": 0, "lite": 0, "total": 0}
    def each_e(e):
        if c[e.type] != None:
            c[e.type] += 1
        c.total += 1
    app.entries().forEach(each_e)
    return c
def here():
    return location.hash.replace(regex(r"^#\/?", ""), "").split("?")[0].split("/")
def cards(items):
    return OS.bsCards(items)
TYPES = [["article", "Articles", "page"], ["media", "Media", "image"], ["paper", "Papers", "notes"], ["lite", "Lites", "code"]]
NEW = [["article", "Article", "page"], ["media", "Media", "image"], ["paper", "Paper", "notes"], ["lite", "Lite", "code"]]
def render_2(b):
    c = counts()
    b.innerHTML = "<h1>Welcome to OpenDB!</h1>"
    def run_2():
        return go("#/new/article")
    def run_3():
        return go("#/new/media")
    def run_4():
        return go("#/random")
    b.appendChild(cards([{"label": "Write an article", "hint": "Share what you know!", "icon": "page", "run": run_2}, {"label": "Add media", "hint": "Pictures, sound and video!", "icon": "image", "run": run_3}, {"label": "Random entry", "hint": "Surprise me!", "icon": "dice", "run": run_4}]))
    b.insertAdjacentHTML("beforeend", "<h2>The database</h2><div class=\"bb-bs-doc\"><img src=\"favicon.svg\" alt=\"\"><div><b>" + plural(c.total, "entry").replace("entrys", "entries") + "</b><span>" + c.article + " articles · " + c.media + " media · " + c.paper + " papers · " + c.lite + " lites, all public domain!</span></div></div>")
def render_3(b):
    b.innerHTML = "<h1>About OpenDB</h1>"
    def run_5():
        return go("#/e/opendb")
    def run_6():
        return go("#/templates")
    b.appendChild(cards([{"label": "About OpenDB", "hint": "What it is and how to join in!", "icon": "info", "run": run_5}, {"label": "Templates", "hint": "Notices and boxes for your entries!", "icon": "templates", "run": run_6}]))
def render_4(b):
    b.innerHTML = "<h1>On this device</h1>"
    def run_7():
        return go("#/mine")
    b.appendChild(cards([{"label": "Your drafts", "hint": "Entries saved in this browser!", "icon": "folder", "run": run_7}]))
def render_5(b):
    b.innerHTML = "<h1>Download</h1>"
    def run_8():
        const a = document.createElement("a")
        a.href = "data/index.json"
        a.download = "opendb.json"
        document.body.appendChild(a)
        a.click()
        a.remove()
    b.appendChild(cards([{"label": "Everything (JSON)", "hint": "The whole database, free to reuse!", "icon": "download", "run": run_8}]))
backstage = [{"id": "home", "label": "Home", "icon": "home", "render": render_2}, {"id": "about", "label": "About", "icon": "info", "render": render_3}, {"id": "device", "label": "On this device", "icon": "folder", "render": render_4}, {"id": "download", "label": "Download", "icon": "download", "render": render_5}]
def run_9():
    return go("#/")
def checked_2():
    return here()[0] == ""
def map_2([t, l, i]):
    def run_10():
        return go("#/browse/" + t)
    def checked_3():
        return here()[0] == "browse" and here()[1] == t
    return {"big": True, "icon": i, "label": l, "run": run_10, "checked": checked_3}
def run_11():
    return go("#/random")
def map_3([t, l, i]):
    def run_12():
        return go("#/new/" + t)
    return {"big": True, "icon": i, "label": "New\n" + l, "run": run_12}
def menu_2():
    def run_13():
        return OS.setLayout("office")
    def run_14():
        return OS.setLayout("classic")
    return [{"label": "OpenDB Office", "checked": True, "icon": "layout", "run": run_13}, {"label": "OpenDB Classic", "icon": "sparkle", "run": run_14}]
def run_15():
    return go("#/templates")
def run_16():
    return go("#/mine")
def run_17():
    const a = document.createElement("a")
    a.href = "data/index.json"
    a.download = "opendb.json"
    document.body.appendChild(a)
    a.click()
    a.remove()
def run_18():
    return go("#/e/opendb")
def run_19():
    return OS.dialog("OpenDB tips", "<p class=\"os-dlg-text\">Everything here is public domain, so copy and reuse it freely! Search from the box above, write entries from the New group, and your drafts stay on this device until you propose them!</p>", [{"label": "Got it!", "primary": True, "value": True}])
tabs = [{"id": "home", "label": "Home", "groups": [{"label": "Browse", "items": [{"big": True, "icon": "home", "label": "Home", "run": run_9, "checked": checked_2}].concat(TYPES.map(map_2)).concat([{"big": True, "icon": "dice", "label": "Random", "run": run_11}])}, {"label": "New", "items": NEW.map(map_3)}, {"label": "Layout", "items": [{"big": True, "icon": "layout", "label": "Layout", "menu": menu_2}]}]}, {"id": "tools", "label": "Tools", "groups": [{"label": "Library", "items": [{"big": True, "icon": "templates", "label": "Templates", "run": run_15}, {"big": True, "icon": "folder", "label": "On this\ndevice", "run": run_16}, {"big": True, "icon": "download", "label": "Download\nJSON", "run": run_17}]}]}, {"id": "help", "label": "Help", "groups": [{"label": "Learn", "items": [{"big": True, "icon": "info", "label": "About", "run": run_18}, {"big": True, "icon": "help", "label": "Quick\nTips", "run": run_19}]}]}]
def editor_2():
    return None
def title_2():
    return "OpenDB"
def run_20():
    return go("#/new/article")
def run_21():
    return go("#/random")
def status_2():
    c = counts()
    return ["<b>" + c.total + "</b> entries", "<b>" + c.article + "</b> articles", "<b>" + c.media + "</b> media", "<b>" + c.paper + "</b> papers", "<b>" + c.lite + "</b> lites"]
def search_extra(q):
    def keep_e(e):
        return (e.title or "").toLowerCase().includes(q)
    def map_e(e):
        def run_22():
            location.hash = "#/e/" + e.id
        return {"label": e.title, "icon": "image" if e.type == "media" else ("code" if e.type == "lite" else "page"), "where": "OpenDB", "it": {"run": run_22}}
    return app.entries().filter(keep_e).slice(0, 8).map(map_e)
OS.init({"app": "OpenDB", "officeName": "OpenDB Office", "kind": "word", "key": "opendb", "icon": "favicon.svg", "officeHint": "A glossy cyan ribbon with tabs, a File screen and a status bar, like Word!", "classicHint": "The original OpenDB: frosted glass, gel buttons and a sunny sky!", "classicToast": "OpenDB Classic: frosted glass and gel!", "nova": True, "theme": {"accent": "#12b5ea", "accent-d": "#0a8fbd", "accent-l": "#d6f6ff", "title": "#0b9fd0", "gel1": "#9ce9ff", "gel2": "#15cbfe", "gel-border": "#b5f0ff", "gel-glow": "rgba(21, 203, 254, 0.5)", "glow": "rgba(214, 246, 255, 0.9)", "thumb-bg": "#06384a"}, "editor": editor_2, "title": title_2, "qat": [{"icon": "page", "title": "New article", "run": run_20}, {"icon": "dice", "title": "Random entry", "run": run_21}], "tabs": tabs, "backstage": backstage, "status": status_2, "views": [], "searchExtra": search_extra})
# the pages scroll inside the page area now, so jump to the top on every move!
def on_hashchange():
    v = document.getElementById("view")
    if v:
        v.scrollTop = 0
    OS.sync()
window.addEventListener("hashchange", on_hashchange)
# Classic gets a Layout link in the footer!
foot = document.querySelector(".foot-glass")
if foot:
    a = document.createElement("a")
    a.href = "#"
    a.textContent = "Layout"
    def on_click(ev):
        ev.preventDefault()
        box = document.createElement("div")
        box.innerHTML = "<p class=\"os-dlg-text\">Pick a layout! Every entry stays exactly the same!</p>"
        box.appendChild(OS.layoutCards())
        OS.dialog("Layout: OpenDB Office or Classic", box, [{"label": "Done", "primary": True, "value": True}], {"cls": "odb-layout-dlg"})
        setTimeout(OS.syncLayoutCards, 0)
    a.addEventListener("click", on_click)
    foot.appendChild(document.createTextNode(" · "))
    foot.appendChild(a)
OS.sync()
