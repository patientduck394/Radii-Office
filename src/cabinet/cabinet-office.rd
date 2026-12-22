# radix: js wrap
# =====================================================================
# Cabinet's Explorer layout! A coral ribbon (Home, Share, View, Help), a
# drawer list on the left, a File screen with the drawer's export options
# and a status bar, on top of Cabinet's own file grid. Cabinet Classic
# (the glass sidebar) stays one click away in Settings!
# Loaded after cabinet.js and office-shell.js!
# =====================================================================
js("'use strict'")
if (not window.OfficeShell) or (not window.RadiiCabinet):
    return
OS = window.OfficeShell
C = window.RadiiCabinet
PREF_KEY = "cabinet_explorer_prefs"
def _cbue04_1():
    try:
        return JSON.parse(localStorage.getItem(PREF_KEY) or "{}") or {}
    except Exception as e:
        return {}
prefs = Object.assign({"drawers": True}, _cbue04_1())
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
    def _cbue04_2(x):
        return x[0] == kind
    k = KINDS.find(_cbue04_2) or KINDS[0]
    def _cbue04_3(n):
        if n and n.trim():
            C.createFolder(n.trim(), kind)
            OS.toast(k[1] + " created!")
    OS.prompt(k[1], "Name:", "", "Create").then(_cbue04_3)
def kindsMenu():
    def _cbue04_4(k):
        def _cbue04_5():
            newFolder(k[0])
        return {"label": k[1], "hint": k[2], "icon": k[3], "run": _cbue04_5}
    return KINDS.map(_cbue04_4)
def upload():
    click("drawer-upload-btn")
def newDrawer():
    C.newDrawer()
    OS.toast("A fresh drawer, ready for files!")
def openDrawerFile():
    click("drawer-import-btn")
def shareAs(fmt):
    o = document.querySelector(("[data-share-format=\"" + fmt) + "\"]")
    if o:
        o.click()
    elif fmt == "kc":
        C.exportDrawer()
    else:
        C.exportZip()
def setView(mode):
    click("view-list-btn" if (mode == "list") else "view-cards-btn")
    OS.sync()
def tagOptions():
    sel = $("tag-filter")
    def _cbue04_6(o):
        return [o.value, o.textContent]
    return [].map.call(sel.options, _cbue04_6) if sel else [["", "All Files"]]
def stats():
    def _cbue04_7(x):
        return x.id == C.activeId()
    d = C.drawers().find(_cbue04_7)
    return {"name": C.name(), "files": txt("drawer-foot-count"), "size": txt("drawer-total")}
def greet():
    h = new Date().getHours()
    return "Good morning" if (h < 12) else ("Good afternoon" if (h < 18) else "Good evening")
# ---------- File screen ----------
def drawersPage(b):
    b.innerHTML = "<h1>Drawers</h1>"
    list = C.drawers()
    def _cbue04_8(d):
        def _cbue04_9():
            C.switchDrawer(d.id)
            OS.closeBackstage()
        return {"label": d.name, "hint": ((d.files.length + " file") + ("" if (d.files.length == 1) else "s")) + (" · open now!" if (d.id == C.activeId()) else ""), "icon": "folder", "run": _cbue04_9}
    cards = list.map(_cbue04_8)
    def _cbue04_10():
        newDrawer()
        OS.closeBackstage()
    cards.push({"label": "New drawer", "hint": "Start a fresh one!", "icon": "plus", "run": _cbue04_10})
    b.appendChild(OS.bsCards(cards))
    del_ = document.createElement("div")
    del_.className = "os-opts"
    def _cbue04_11():
        def _cbue04_12(ok):
            if ok:
                C.deleteDrawer(C.activeId())
                OS.closeBackstage()
                OS.toast("Drawer deleted!")
        OS.confirm("Delete Drawer", ("Delete \"" + C.name()) + "\" and everything inside it?", "Delete", True).then(_cbue04_12)
    b.appendChild(OS.bsCards([{"label": "Delete this drawer", "hint": ("Removes \"" + C.name()) + "\" for good!", "icon": "trash", "run": _cbue04_11}]))
def _cbue04_13(b):
    b.innerHTML = ("<h1>" + greet()) + "!</h1>"
    def _cbue04_14():
        OS.closeBackstage()
        upload()
    def _cbue04_15():
        newDrawer()
        OS.closeBackstage()
    def _cbue04_16():
        OS.closeBackstage()
        openDrawerFile()
    b.appendChild(OS.bsCards([{"label": "Upload files", "hint": "Add files to this drawer!", "icon": "import", "run": _cbue04_14}, {"label": "New drawer", "hint": "Start a fresh one!", "icon": "newDoc", "run": _cbue04_15}, {"label": "Open a drawer file", "hint": "A .kc, or a legacy .drawer!", "icon": "folder", "run": _cbue04_16}]))
    s = stats()
    b.insertAdjacentHTML("beforeend", ((((("<h2>This drawer</h2><div class=\"bb-bs-doc cb-bs-doc\"><img src=\"favicon-96.png\" alt=\"\"><div><b>" + OS.esc(s.name)) + "</b><span>") + OS.esc(s.files)) + " · ") + OS.esc(s.size)) + " · saved in this browser!</span></div></div>")
def _cbue04_17(b):
    b.innerHTML = "<h1>Open</h1>"
    def _cbue04_18():
        OS.closeBackstage()
        openDrawerFile()
    b.appendChild(OS.bsCards([{"label": "Browse…", "hint": "Open a .kc or .drawer file!", "icon": "folder", "run": _cbue04_18}]))
def _cbue04_19(b):
    b.innerHTML = "<h1>Share as a file</h1>"
    def _cbue04_20():
        shareAs("kc")
    def _cbue04_21():
        shareAs("zip")
    b.appendChild(OS.bsCards([{"label": ".kc file", "hint": "A readable YAML bundle, re-importable!", "icon": "save", "run": _cbue04_20}, {"label": ".zip file", "hint": "Plain files and folders!", "icon": "download", "run": _cbue04_21}]))
def _cbue04_22(b):
    s = stats()
    b.innerHTML = ((((((("<h1>Info</h1><table class=\"bb-wc\"><tr><td>Drawer</td><td><b>" + OS.esc(s.name)) + "</b></td></tr><tr><td>Files</td><td><b>") + OS.esc(s.files)) + "</b></td></tr><tr><td>Size</td><td><b>") + OS.esc(s.size)) + "</b></td></tr><tr><td>Drawers</td><td><b>") + C.drawers().length) + "</b></td></tr></table>"
backstage = [{"id": "home", "label": "Home", "icon": "home", "render": _cbue04_13}, {"id": "drawers", "label": "Drawers", "icon": "folder", "render": drawersPage}, {"id": "open", "label": "Open", "icon": "import", "render": _cbue04_17}, {"id": "export", "label": "Share as a file", "icon": "export", "render": _cbue04_19}, {"id": "info", "label": "Info", "icon": "info", "render": _cbue04_22}]
def settingsExtra(b):
    b.insertAdjacentHTML("beforeend", "<h2>Cabinet</h2>")
    o = document.createElement("div")
    o.className = "os-opts"
    def _cbue04_23():
        return prefs.drawers
    def _cbue04_24(v):
        prefs.drawers = v
        savePrefs()
        applyView()
    o.appendChild(OS.optRow("Drawer list", "Show the list of drawers on the left!", _cbue04_23, _cbue04_24))
    b.appendChild(o)
# ---------- View ----------
def applyView():
    document.body.classList.toggle("cb-no-drawers", not prefs.drawers)
    OS.sync()
# ---------- Ribbon ----------
def _cbue04_25():
    newFolder("folder")
def _cbue04_26(c):
    c.className += " cb-tagbox"
    l = document.createElement("label")
    l.innerHTML = "<span>Tag</span>"
    s = document.createElement("select")
    l.appendChild(s)
    def _cbue04_27():
        cur = $("tag-filter").value if $("tag-filter") else ""
        def _cbue04_28(o):
            return ((("<option value=\"" + OS.esc(o[0])) + "\">") + OS.esc(o[1])) + "</option>"
        s.innerHTML = tagOptions().map(_cbue04_28).join("")
        s.value = cur
    fill = _cbue04_27
    fill()
    s.addEventListener("mousedown", fill)
    def _cbue04_29():
        t = $("tag-filter")
        if t:
            t.value = s.value
            t.dispatchEvent(new Event("change", {"bubbles": True}))
    s.addEventListener("change", _cbue04_29)
    c.appendChild(l)
    c._fill = fill
def _cbue04_30():
    def _cbue04_31(v):
        if v and v.trim():
            C.rename(v.trim())
    OS.prompt("Rename Drawer", "Drawer name:", C.name(), "Rename").then(_cbue04_31)
def _cbue04_32():
    def _cbue04_33(ok):
        if ok:
            C.deleteDrawer(C.activeId())
            OS.toast("Drawer deleted!")
    OS.confirm("Delete Drawer", ("Delete \"" + C.name()) + "\" and everything inside it?", "Delete", True).then(_cbue04_33)
def _cbue04_34():
    if window.RadiiCollab:
        window.RadiiCollab.open("people")
def _cbue04_35():
    shareAs("kc")
def _cbue04_36():
    shareAs("zip")
def _cbue04_37():
    setView("cards")
def _cbue04_38():
    return C.viewMode() != "list"
def _cbue04_39():
    setView("list")
def _cbue04_40():
    return C.viewMode() == "list"
def _cbue04_41():
    return prefs.drawers
def _cbue04_42(v):
    prefs.drawers = v
    savePrefs()
    applyView()
def _cbue04_43():
    def _cbue04_44():
        OS.setLayout("office")
    def _cbue04_45():
        OS.setLayout("classic")
    return [{"label": "Explorer", "checked": True, "icon": "layout", "run": _cbue04_44}, {"label": "Cabinet Classic", "icon": "sparkle", "run": _cbue04_45}]
def _cbue04_46():
    OS.dialog("Cabinet tips", "<p class=\"os-dlg-text\">Drop files anywhere to add them! Drag a file onto a folder to move it, right-click or two-finger drag to reorder, and use Share & Chat to work on a drawer together live!</p>", [{"label": "Got it!", "primary": True, "value": True}])
tabs = [{"id": "home", "label": "Home", "groups": [{"label": "New", "items": [{"big": True, "icon": "newDoc", "label": "New\nDrawer", "run": newDrawer}, {"big": True, "icon": "folder", "label": "New\nFolder", "title": "Standard folder (the arrow picks a kind)!", "run": _cbue04_25, "menu": kindsMenu}, {"big": True, "icon": "import", "label": "Upload\nFiles", "run": upload}]}, {"label": "Open", "items": [{"big": True, "icon": "folder", "label": "Open\nDrawer", "title": "Open a shared .kc file", "run": openDrawerFile}]}, {"label": "Find", "items": [{"custom": _cbue04_26, "sync": True}]}, {"label": "Drawer", "items": [{"stack": [{"sm": True, "icon": "pen", "label": "Rename", "run": _cbue04_30}, {"sm": True, "icon": "trash", "label": "Delete", "run": _cbue04_32}]}]}]}, {"id": "share", "label": "Share", "groups": [{"label": "Live", "items": [{"big": True, "icon": "user", "label": "Share &\nChat", "title": "Work on this drawer together, live!", "run": _cbue04_34}]}, {"label": "As a file", "items": [{"big": True, "icon": "save", "label": ".kc\nFile", "title": "A readable YAML bundle", "run": _cbue04_35}, {"big": True, "icon": "download", "label": ".zip\nFile", "title": "Plain files and folders", "run": _cbue04_36}]}]}, {"id": "view", "label": "View", "groups": [{"label": "Layout", "items": [{"big": True, "icon": "cards", "label": "Cards", "run": _cbue04_37, "checked": _cbue04_38}, {"big": True, "icon": "lines", "label": "List", "run": _cbue04_39, "checked": _cbue04_40}]}, {"label": "Show", "items": [{"stack": [{"check": True, "label": "Drawer List", "get": _cbue04_41, "set": _cbue04_42}]}]}, {"label": "Layout", "items": [{"big": True, "icon": "layout", "label": "Layout", "menu": _cbue04_43}]}]}, {"id": "help", "label": "Help", "groups": [{"label": "Tips", "items": [{"big": True, "icon": "help", "label": "Quick\nTips", "run": _cbue04_46}]}]}]
# ---------- Boot ----------
def _cbue04_47():
    # (the same reds as Cabinet Classic: its gel gradient runs #FF6B5E to #FF0000, and #FF8A7D to #FF3333 under the mouse)
    return None
def _cbue04_48():
    return C.name()
def _cbue04_49(n):
    C.rename(n)
def _cbue04_50():
    shareAs("kc")
    OS.flashSaved("Saved!")
def _cbue04_51():
    s = stats()
    return [OS.esc(s.files), OS.esc(s.size), ("Drawer <b>" + OS.esc(s.name)) + "</b>"]
def _cbue04_52():
    setView("cards")
def _cbue04_53():
    return C.viewMode() != "list"
def _cbue04_54():
    setView("list")
def _cbue04_55():
    return C.viewMode() == "list"
def _cbue04_56(q):
    out = []
    def _cbue04_57(d):
        if d.name.toLowerCase().indexOf(q) != (-1):
            def _cbue04_58():
                C.switchDrawer(d.id)
            out.push({"label": ("Open drawer \"" + d.name) + "\"", "icon": "folder", "where": "Drawers", "it": {"run": _cbue04_58}})
    C.drawers().forEach(_cbue04_57)
    return out.slice(0, 6)
def _cbue04_59():
    applyView()
OS.init({"app": "Cabinet", "officeName": "Explorer", "kind": "onenote", "key": "cabinet", "icon": "favicon-96.png", "officeHint": "A coral ribbon, a drawer list, a File screen and a status bar, like a file explorer!", "classicHint": "The original Cabinet: coral glass sidebar and gel buttons!", "classicToast": "Cabinet Classic: coral glass and gel!", "nova": True, "theme": {"accent": "#FF3333", "accent-d": "#FF0000", "accent-l": "#ffe4e1", "title": "#FF0000", "gel1": "#FF6B5E", "gel2": "#FF0000", "gel-border": "#FF8A7D", "gel-glow": "rgba(255, 0, 0, 0.45)", "glow": "rgba(255, 228, 225, 0.9)", "thumb-bg": "#3b1210"}, "editor": _cbue04_47, "title": _cbue04_48, "rename": _cbue04_49, "qat": [{"icon": "save", "title": "Share as a .kc file", "run": _cbue04_50}, {"icon": "import", "title": "Upload files", "run": upload}, {"icon": "newDoc", "title": "New drawer", "run": newDrawer}], "tabs": tabs, "backstage": backstage, "settings": settingsExtra, "status": _cbue04_51, "views": [{"icon": "cards", "title": "Cards", "run": _cbue04_52, "active": _cbue04_53}, {"icon": "lines", "title": "List", "run": _cbue04_54, "active": _cbue04_55}], "searchExtra": _cbue04_56, "onLayout": _cbue04_59})
# Cabinet Classic gets a Layout button (with the layout cards) too!
stack = document.querySelector("#sidebar .pad-selection-stack")
if stack:
    const b = document.createElement("button")
    b.type = "button"
    b.className = "pad-toggle-btn cb-classic-layout"
    b.title = "Pick Explorer or Cabinet Classic"
    b.textContent = "🧩 Layout"
    def _cbue04_60():
        box = document.createElement("div")
        box.innerHTML = "<p class=\"os-dlg-text\">Pick a layout! Your drawers stay exactly the same!</p>"
        box.appendChild(OS.layoutCards())
        OS.dialog("Layout — Explorer or Cabinet Classic", box, [{"label": "Done", "primary": True, "value": True}], {"cls": "cb-layout-dlg"})
        setTimeout(OS.syncLayoutCards, 0)
    b.addEventListener("click", _cbue04_60)
    stack.appendChild(b)
# The status bar follows every change!
grid = $("file-grid")
if grid:
    def _cbue04_61():
        OS.sync()
    new MutationObserver(_cbue04_61).observe(grid, {"childList": True})
applyView()
window.CabinetExplorer = {"prefs": prefs, "applyView": applyView}
