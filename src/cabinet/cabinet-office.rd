# radix: js strict wrap
# =====================================================================
# Cabinet's Explorer layout! A coral ribbon (Home, Share, View, Help), a
# drawer list on the left, a File screen with the drawer's export options
# and a status bar, on top of Cabinet's own file grid. Cabinet Classic
# (the glass sidebar) stays one click away in Settings!
# Loaded after cabinet.js and office-shell.js!
# =====================================================================
if not window.OfficeShell or not window.RadiiCabinet:
    return
OS = window.OfficeShell
C = window.RadiiCabinet
PREF_KEY = "cabinet_explorer_prefs"
def fn():
    try:
        return JSON.parse(localStorage.getItem(PREF_KEY) or "{}") or {}
    except Exception as e:
        return {}
prefs = Object.assign({"drawers": True}, fn())
def savePrefs():
    try:
        localStorage.setItem(PREF_KEY, JSON.stringify(prefs))
    except Exception as e:
        pass
def office():
    return document.body.classList.contains("os-office")
def $(id):
    return document.getElementById(id)
def click(id):
    const b = $(id)
    if b:
        b.click()
def txt(id):
    e = $(id)
    return e.textContent.trim() if e else ""
# ---------- Actions (they reuse Cabinet's own buttons and API) ----------
KINDS = [["folder", "Standard Folder", "Lightweight storage for files!", "folder"], ["node", "Node Folder", "Notes, clone, export, power!", "duplicate"], ["connector", "Connector Folder", "Hold files + connect them!", "link"], ["linker", "Linker Folder", "Only links, never holds!", "attach"], ["log", "Log Folder", "Timestamped entries + files!", "clock"], ["branch", "Branch Folder", "Cloneable, recolorable!", "tag"], ["merge", "Merge Folder", "Absorbs Branches + Nodes!", "cards"]]
def newFolder(kind):
    def find_x(x):
        return x[0] == kind
    k = KINDS.find(find_x) or KINDS[0]
    def then_n(n):
        if n and n.trim():
            C.createFolder(n.trim(), kind)
            OS.toast(k[1] + " created!")
    OS.prompt(k[1], "Name:", "", "Create").then(then_n)
def kindsMenu():
    def map_k(k):
        def run_2():
            newFolder(k[0])
        return {"label": k[1], "hint": k[2], "icon": k[3], "run": run_2}
    return KINDS.map(map_k)
def upload():
    click("drawer-upload-btn")
def newDrawer():
    C.newDrawer()
    OS.toast("A fresh drawer, ready for files!")
def openDrawerFile():
    click("drawer-import-btn")
def shareAs(fmt):
    o = document.querySelector("[data-share-format=\"" + fmt + "\"]")
    if o:
        o.click()
    elif fmt == "kc":
        C.exportDrawer()
    else:
        C.exportZip()
def setView(mode):
    click("view-list-btn" if mode == "list" else "view-cards-btn")
    OS.sync()
def tagOptions():
    sel = $("tag-filter")
    def call_fn_o(o):
        return [o.value, o.textContent]
    return [].map.call(sel.options, call_fn_o) if sel else [["", "All Files"]]
def stats():
    def find_x_2(x):
        return x.id == C.activeId()
    d = C.drawers().find(find_x_2)
    return {"name": C.name(), "files": txt("drawer-foot-count"), "size": txt("drawer-total")}
def greet():
    h = Date().getHours()
    return "Good morning" if h < 12 else ("Good afternoon" if h < 18 else "Good evening")
# ---------- File screen ----------
def drawersPage(b):
    b.innerHTML = "<h1>Drawers</h1>"
    list = C.drawers()
    def map_d(d):
        def run_3():
            C.switchDrawer(d.id)
            OS.closeBackstage()
        return {"label": d.name, "hint": d.files.length + " file" + ("" if d.files.length == 1 else "s") + (" · open now!" if d.id == C.activeId() else ""), "icon": "folder", "run": run_3}
    cards = list.map(map_d)
    def run_4():
        newDrawer()
        OS.closeBackstage()
    cards.push({"label": "New drawer", "hint": "Start a fresh one!", "icon": "plus", "run": run_4})
    b.appendChild(OS.bsCards(cards))
    del_ = document.createElement("div")
    del_.className = "os-opts"
    def run_5():
        def then_ok(ok):
            if ok:
                C.deleteDrawer(C.activeId())
                OS.closeBackstage()
                OS.toast("Drawer deleted!")
        OS.confirm("Delete Drawer", "Delete \"" + C.name() + "\" and everything inside it?", "Delete", True).then(then_ok)
    b.appendChild(OS.bsCards([{"label": "Delete this drawer", "hint": "Removes \"" + C.name() + "\" for good!", "icon": "trash", "run": run_5}]))
def render_2(b):
    b.innerHTML = "<h1>" + greet() + "!</h1>"
    def run_6():
        OS.closeBackstage()
        upload()
    def run_7():
        newDrawer()
        OS.closeBackstage()
    def run_8():
        OS.closeBackstage()
        openDrawerFile()
    b.appendChild(OS.bsCards([{"label": "Upload files", "hint": "Add files to this drawer!", "icon": "import", "run": run_6}, {"label": "New drawer", "hint": "Start a fresh one!", "icon": "newDoc", "run": run_7}, {"label": "Open a drawer file", "hint": "A .kc, or a legacy .drawer!", "icon": "folder", "run": run_8}]))
    s = stats()
    b.insertAdjacentHTML("beforeend", "<h2>This drawer</h2><div class=\"bb-bs-doc cb-bs-doc\"><img src=\"favicon-96.png\" alt=\"\"><div><b>" + OS.esc(s.name) + "</b><span>" + OS.esc(s.files) + " · " + OS.esc(s.size) + " · saved in this browser!</span></div></div>")
def render_3(b):
    b.innerHTML = "<h1>Open</h1>"
    def run_9():
        OS.closeBackstage()
        openDrawerFile()
    b.appendChild(OS.bsCards([{"label": "Browse…", "hint": "Open a .kc or .drawer file!", "icon": "folder", "run": run_9}]))
def render_4(b):
    b.innerHTML = "<h1>Share as a file</h1>"
    def run_10():
        shareAs("kc")
    def run_11():
        shareAs("zip")
    b.appendChild(OS.bsCards([{"label": ".kc file", "hint": "A readable YAML bundle, re-importable!", "icon": "save", "run": run_10}, {"label": ".zip file", "hint": "Plain files and folders!", "icon": "download", "run": run_11}]))
def render_5(b):
    s = stats()
    b.innerHTML = "<h1>Info</h1><table class=\"bb-wc\"><tr><td>Drawer</td><td><b>" + OS.esc(s.name) + "</b></td></tr><tr><td>Files</td><td><b>" + OS.esc(s.files) + "</b></td></tr><tr><td>Size</td><td><b>" + OS.esc(s.size) + "</b></td></tr><tr><td>Drawers</td><td><b>" + C.drawers().length + "</b></td></tr></table>"
backstage = [{"id": "home", "label": "Home", "icon": "home", "render": render_2}, {"id": "drawers", "label": "Drawers", "icon": "folder", "render": drawersPage}, {"id": "open", "label": "Open", "icon": "import", "render": render_3}, {"id": "export", "label": "Share as a file", "icon": "export", "render": render_4}, {"id": "info", "label": "Info", "icon": "info", "render": render_5}]
def settingsExtra(b):
    b.insertAdjacentHTML("beforeend", "<h2>Cabinet</h2>")
    o = document.createElement("div")
    o.className = "os-opts"
    def opt_row_fn():
        return prefs.drawers
    def opt_row_fn_v(v):
        prefs.drawers = v
        savePrefs()
        applyView()
    o.appendChild(OS.optRow("Drawer list", "Show the list of drawers on the left!", opt_row_fn, opt_row_fn_v))
    b.appendChild(o)
# ---------- View ----------
def applyView():
    document.body.classList.toggle("cb-no-drawers", not prefs.drawers)
    OS.sync()
# ---------- Ribbon ----------
def run_12():
    newFolder("folder")
def custom_2(c):
    c.className += " cb-tagbox"
    l = document.createElement("label")
    l.innerHTML = "<span>Tag</span>"
    s = document.createElement("select")
    l.appendChild(s)
    def fill():
        cur = $("tag-filter").value if $("tag-filter") else ""
        def map_o(o):
            return "<option value=\"" + OS.esc(o[0]) + "\">" + OS.esc(o[1]) + "</option>"
        s.innerHTML = tagOptions().map(map_o).join("")
        s.value = cur
    fill()
    s.addEventListener("mousedown", fill)
    def on_change():
        t = $("tag-filter")
        if t:
            t.value = s.value
            t.dispatchEvent(Event("change", {"bubbles": True}))
    s.addEventListener("change", on_change)
    c.appendChild(l)
    c._fill = fill
def run_13():
    def then_v(v):
        if v and v.trim():
            C.rename(v.trim())
    OS.prompt("Rename Drawer", "Drawer name:", C.name(), "Rename").then(then_v)
def run_14():
    def then_ok_2(ok):
        if ok:
            C.deleteDrawer(C.activeId())
            OS.toast("Drawer deleted!")
    OS.confirm("Delete Drawer", "Delete \"" + C.name() + "\" and everything inside it?", "Delete", True).then(then_ok_2)
def run_15():
    if window.RadiiCollab:
        window.RadiiCollab.open("people")
def run_16():
    shareAs("kc")
def run_17():
    shareAs("zip")
def run_18():
    setView("cards")
def checked_2():
    return C.viewMode() != "list"
def run_19():
    setView("list")
def checked_3():
    return C.viewMode() == "list"
def get_2():
    return prefs.drawers
def set_2(v):
    prefs.drawers = v
    savePrefs()
    applyView()
def menu_2():
    def run_20():
        OS.setLayout("office")
    def run_21():
        OS.setLayout("classic")
    return [{"label": "Explorer", "checked": True, "icon": "layout", "run": run_20}, {"label": "Cabinet Classic", "icon": "sparkle", "run": run_21}]
def run_22():
    OS.dialog("Cabinet tips", "<p class=\"os-dlg-text\">Drop files anywhere to add them! Drag a file onto a folder to move it, right-click or two-finger drag to reorder, and use Share & Chat to work on a drawer together live!</p>", [{"label": "Got it!", "primary": True, "value": True}])
tabs = [{"id": "home", "label": "Home", "groups": [{"label": "New", "items": [{"big": True, "icon": "newDoc", "label": "New\nDrawer", "run": newDrawer}, {"big": True, "icon": "folder", "label": "New\nFolder", "title": "Standard folder (the arrow picks a kind)!", "run": run_12, "menu": kindsMenu}, {"big": True, "icon": "import", "label": "Upload\nFiles", "run": upload}]}, {"label": "Open", "items": [{"big": True, "icon": "folder", "label": "Open\nDrawer", "title": "Open a shared .kc file", "run": openDrawerFile}]}, {"label": "Find", "items": [{"custom": custom_2, "sync": True}]}, {"label": "Drawer", "items": [{"stack": [{"sm": True, "icon": "pen", "label": "Rename", "run": run_13}, {"sm": True, "icon": "trash", "label": "Delete", "run": run_14}]}]}]}, {"id": "share", "label": "Share", "groups": [{"label": "Live", "items": [{"big": True, "icon": "user", "label": "Share &\nChat", "title": "Work on this drawer together, live!", "run": run_15}]}, {"label": "As a file", "items": [{"big": True, "icon": "save", "label": ".kc\nFile", "title": "A readable YAML bundle", "run": run_16}, {"big": True, "icon": "download", "label": ".zip\nFile", "title": "Plain files and folders", "run": run_17}]}]}, {"id": "view", "label": "View", "groups": [{"label": "Layout", "items": [{"big": True, "icon": "cards", "label": "Cards", "run": run_18, "checked": checked_2}, {"big": True, "icon": "lines", "label": "List", "run": run_19, "checked": checked_3}]}, {"label": "Show", "items": [{"stack": [{"check": True, "label": "Drawer List", "get": get_2, "set": set_2}]}]}, {"label": "Layout", "items": [{"big": True, "icon": "layout", "label": "Layout", "menu": menu_2}]}]}, {"id": "help", "label": "Help", "groups": [{"label": "Tips", "items": [{"big": True, "icon": "help", "label": "Quick\nTips", "run": run_22}]}]}]
# ---------- Boot ----------
def editor_2():
    # (the same reds as Cabinet Classic: its gel gradient runs #FF6B5E to #FF0000, and #FF8A7D to #FF3333 under the mouse)
    return None
def title_2():
    return C.name()
def rename_2(n):
    C.rename(n)
def run_23():
    shareAs("kc")
    OS.flashSaved("Saved!")
def status_2():
    s = stats()
    return [OS.esc(s.files), OS.esc(s.size), "Drawer <b>" + OS.esc(s.name) + "</b>"]
def run_24():
    setView("cards")
def active_2():
    return C.viewMode() != "list"
def run_25():
    setView("list")
def active_3():
    return C.viewMode() == "list"
def search_extra(q):
    out = []
    def each_d(d):
        if d.name.toLowerCase().indexOf(q) != -1:
            def run_26():
                C.switchDrawer(d.id)
            out.push({"label": "Open drawer \"" + d.name + "\"", "icon": "folder", "where": "Drawers", "it": {"run": run_26}})
    C.drawers().forEach(each_d)
    return out.slice(0, 6)
def on_layout():
    applyView()
OS.init({"app": "Cabinet", "officeName": "Explorer", "kind": "onenote", "key": "cabinet", "icon": "favicon-96.png", "officeHint": "A coral ribbon, a drawer list, a File screen and a status bar, like a file explorer!", "classicHint": "The original Cabinet: coral glass sidebar and gel buttons!", "classicToast": "Cabinet Classic: coral glass and gel!", "nova": True, "theme": {"accent": "#FF3333", "accent-d": "#FF0000", "accent-l": "#ffe4e1", "title": "#FF0000", "gel1": "#FF6B5E", "gel2": "#FF0000", "gel-border": "#FF8A7D", "gel-glow": "rgba(255, 0, 0, 0.45)", "glow": "rgba(255, 228, 225, 0.9)", "thumb-bg": "#3b1210"}, "editor": editor_2, "title": title_2, "rename": rename_2, "qat": [{"icon": "save", "title": "Share as a .kc file", "run": run_23}, {"icon": "import", "title": "Upload files", "run": upload}, {"icon": "newDoc", "title": "New drawer", "run": newDrawer}], "tabs": tabs, "backstage": backstage, "settings": settingsExtra, "status": status_2, "views": [{"icon": "cards", "title": "Cards", "run": run_24, "active": active_2}, {"icon": "lines", "title": "List", "run": run_25, "active": active_3}], "searchExtra": search_extra, "onLayout": on_layout})
# Cabinet Classic gets a Layout button (with the layout cards) too!
stack = document.querySelector("#sidebar .pad-selection-stack")
if stack:
    b = document.createElement("button")
    b.type = "button"
    b.className = "pad-toggle-btn cb-classic-layout"
    b.title = "Pick Explorer or Cabinet Classic"
    b.textContent = "🧩 Layout"
    def on_click():
        box = document.createElement("div")
        box.innerHTML = "<p class=\"os-dlg-text\">Pick a layout! Your drawers stay exactly the same!</p>"
        box.appendChild(OS.layoutCards())
        OS.dialog("Layout — Explorer or Cabinet Classic", box, [{"label": "Done", "primary": True, "value": True}], {"cls": "cb-layout-dlg"})
        setTimeout(OS.syncLayoutCards, 0)
    b.addEventListener("click", on_click)
    stack.appendChild(b)
# The status bar follows every change!
grid = $("file-grid")
if grid:
    def fn_2():
        OS.sync()
    MutationObserver(fn_2).observe(grid, {"childList": True})
applyView()
window.CabinetExplorer = {"prefs": prefs, "applyView": applyView}
