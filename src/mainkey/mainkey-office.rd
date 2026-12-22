# radix: js
# Mainkey's Access-style layout! A purple ribbon (Home, Data, Share, Help), a File screen and a status bar,
# on top of Mainkey's own table and gallery. Mainkey Classic stays one click away!
# (The ribbon itself is the shared office-shell.js!)
def _cb8qm8_1():
    js("'use strict'")
    OS = window.OfficeShell
    if (not OS) or ((typeof(render)) != "function"):
        return
    plural = lambda n, word: ((n + " ") + word) + ("s" if (n != 1) else "")
    @arrow
    def _cb8qm8_2():
        h = new Date().getHours()
        return "Good morning" if (h < 12) else ("Good afternoon" if (h < 18) else "Good evening")
    greet = _cb8qm8_2
    sync = lambda: OS.sync()
    @arrow
    def _cb8qm8_3(mode):
        setViewMode(mode)
        sync()
    view = _cb8qm8_3
    cards = lambda items: OS.bsCards(items)
    openFile = lambda: document.getElementById("file-kb").click()
    @arrow
    def _cb8qm8_7():
        @arrow
        def _cb8qm8_9(f):
            @arrow
            def _cb8qm8_10():
                sortBy(f.id)
                sync()
            return {"label": f.name + (("  ↑" if (sortDir == 1) else "  ↓") if (sortField == f.id) else ""), "icon": "sorter", "checked": sortField == f.id, "run": _cb8qm8_10}
        return fields.map(_cb8qm8_9)
    sortMenu = _cb8qm8_7
    @arrow
    def _cb8qm8_11(b):
        b.innerHTML = ("<h1>" + greet()) + "!</h1>"
        @arrow
        def _cb8qm8_12():
            OS.closeBackstage()
            clearDatabase()
            sync()
        @arrow
        def _cb8qm8_13():
            OS.closeBackstage()
            resetDemo()
            sync()
        @arrow
        def _cb8qm8_14():
            OS.closeBackstage()
            openFile()
        b.appendChild(cards([{"label": "Blank database", "hint": "Start over with no records!", "icon": "newDoc", "run": _cb8qm8_12}, {"label": "Demo database", "hint": "Bring back the sample records!", "icon": "sparkle", "run": _cb8qm8_13}, {"label": "Open a .kb file", "hint": "A Mainkey database (or YAML)!", "icon": "folder", "run": _cb8qm8_14}]))
        b.insertAdjacentHTML("beforeend", ((("<h2>This database</h2><div class=\"bb-bs-doc mk-bs-doc\"><img src=\"favicon-96.png\" alt=\"\"><div><b>Mainkey database</b><span>" + plural(records.length, "record")) + " · ") + plural(fields.length, "field")) + " · saved automatically in this browser!</span></div></div>")
    @arrow
    def _cb8qm8_15(b):
        b.innerHTML = "<h1>Open</h1>"
        @arrow
        def _cb8qm8_16():
            OS.closeBackstage()
            openFile()
        b.appendChild(cards([{"label": "Browse…", "hint": "A .kb database, or a .yaml / .yml file!", "icon": "folder", "run": _cb8qm8_16}]))
    @arrow
    def _cb8qm8_17(b):
        b.innerHTML = "<h1>Export</h1>"
        @arrow
        def _cb8qm8_18():
            OS.closeBackstage()
            openKitModal()
        b.appendChild(cards([{"label": "Mainkey database (.kb)", "hint": "Everything, ready to open again!", "icon": "save", "run": exportKB}, {"label": "Spreadsheet (.csv)", "hint": "For Imbuer, Excel or anything else!", "icon": "table", "run": exportCSV}, {"label": "Website Kit", "hint": "Put this database on any website!", "icon": "web", "run": _cb8qm8_18}]))
    @arrow
    def _cb8qm8_19(b):
        b.innerHTML = ((((("<h1>Info</h1><table class=\"bb-wc\"><tr><td>Records</td><td><b>" + records.length) + "</b></td></tr><tr><td>Fields</td><td><b>") + fields.length) + "</b></td></tr><tr><td>View</td><td><b>") + ("Table" if (currentView == "table") else "Gallery")) + "</b></td></tr></table>"
    backstage = [{"id": "home", "label": "Home", "icon": "home", "render": _cb8qm8_11}, {"id": "open", "label": "Open", "icon": "folder", "render": _cb8qm8_15}, {"id": "export", "label": "Export", "icon": "export", "render": _cb8qm8_17}, {"id": "info", "label": "Info", "icon": "info", "render": _cb8qm8_19}]
    @arrow
    def _cb8qm8_20():
        resetDemo()
        sync()
    @arrow
    def _cb8qm8_21():
        clearDatabase()
        sync()
    tabs = [{"id": "home", "label": "Home", "groups": [{"label": "Records", "items": [{"big": True, "icon": "plus", "label": "New\nRecord", "title": "Add a record!", "run": lambda: openRecordModal()}]}, {"label": "Fields", "items": [{"big": True, "icon": "table", "label": "Add\nField", "title": "Text, numbers or status tags!", "run": lambda: openFieldModal()}]}, {"label": "Views", "items": [{"big": True, "icon": "grid", "label": "Table", "run": lambda: view("table"), "checked": lambda: currentView == "table"}, {"big": True, "icon": "cards", "label": "Gallery", "run": lambda: view("cards"), "checked": lambda: currentView == "cards"}]}, {"label": "Sort", "items": [{"big": True, "icon": "sorter", "label": "Sort\nBy", "title": "Click again to flip the order!", "menu": sortMenu}]}, {"label": "Layout", "items": [{"big": True, "icon": "layout", "label": "Layout", "menu": lambda: [{"label": "Database", "checked": True, "icon": "layout", "run": lambda: OS.setLayout("office")}, {"label": "Mainkey Classic", "icon": "sparkle", "run": lambda: OS.setLayout("classic")}]}]}]}, {"id": "data", "label": "Data", "groups": [{"label": "Import", "items": [{"big": True, "icon": "import", "label": "Open\n.kb", "run": openFile}]}, {"label": "Export", "items": [{"big": True, "icon": "save", "label": "Save\n.kb", "run": exportKB}, {"big": True, "icon": "export", "label": "Export\n.csv", "run": exportCSV}]}, {"label": "Start over", "items": [{"big": True, "icon": "reset", "label": "Demo\nData", "title": "Bring back the sample records!", "run": _cb8qm8_20}, {"big": True, "icon": "trash", "label": "Clear\nAll", "title": "Remove every record!", "run": _cb8qm8_21}]}]}, {"id": "share", "label": "Share", "groups": [{"label": "Website", "items": [{"big": True, "icon": "web", "label": "Website\nKit", "title": "Put this database on any website!", "run": lambda: openKitModal()}]}, {"label": "Live", "items": [{"big": True, "icon": "user", "label": "Host", "title": "Turn this tab into the database's server!", "run": lambda: openHostModal()}]}]}, {"id": "help", "label": "Help", "groups": [{"label": "Tips", "items": [{"big": True, "icon": "help", "label": "Quick\nTips", "run": lambda: OS.dialog("Mainkey tips", "<p class=\"os-dlg-text\">Add fields (text, numbers or status tags), then records! Click a column header to sort by it, search from the box above the table, and switch to Gallery for cards! Save a .kb file to keep a copy, or use the Website Kit to put the database on any site!</p>", [{"label": "Got it!", "primary": True, "value": True}])}]}]}]
    @arrow
    def _cb8qm8_22():
        exportKB()
        OS.flashSaved("Saved!")
    OS.init({"app": "Mainkey", "officeName": "Database", "kind": "word", "key": "mainkey", "icon": "favicon-96.png", "officeHint": "A purple ribbon with records, fields, views, sorting, a File screen and a status bar, like Access!", "classicHint": "The original Mainkey: a purple glass sidebar and gel buttons!", "classicToast": "Mainkey Classic: purple glass and gel!", "nova": True, "theme": {"accent": "#a305ff", "accent-d": "#7e00cc", "accent-l": "#f3e3ff", "title": "#9b10f0", "gel1": "#df9eff", "gel2": "#a305ff", "gel-border": "#ecccff", "gel-glow": "rgba(163, 5, 255, 0.45)", "glow": "rgba(243, 227, 255, 0.9)", "thumb-bg": "#1a022b"}, "editor": lambda: None, "title": lambda: "Mainkey database", "qat": [{"icon": "save", "title": "Save .kb", "run": _cb8qm8_22}, {"icon": "plus", "title": "New record", "run": lambda: openRecordModal()}, {"icon": "cards", "title": "Table / Gallery", "run": lambda: view("cards" if (currentView == "table") else "table")}], "tabs": tabs, "backstage": backstage, "status": lambda: [plural(records.length, "record"), plural(fields.length, "field"), ("<b>" + ("Table" if (currentView == "table") else "Gallery")) + "</b>"], "views": [{"icon": "grid", "title": "Table", "run": lambda: view("table"), "active": lambda: currentView == "table"}, {"icon": "cards", "title": "Gallery", "run": lambda: view("cards"), "active": lambda: currentView == "cards"}], "onLayout": sync})
    # the ribbon and status bar follow every change Mainkey draws
    draw = window.render
    def _cb8qm8_23():
        r = draw.apply(this, arguments)
        sync()
        return r
    window.render = _cb8qm8_23
    # Mainkey Classic gets a Layout button too!
    stack = document.querySelector(".aero-sidebar .pad-selection-stack")
    if stack:
        const b = document.createElement("button")
        b.type = "button"
        b.className = "action-btn mk-classic-layout"
        b.textContent = "🧩 Layout"
        @arrow
        def _cb8qm8_24():
            box = document.createElement("div")
            box.innerHTML = "<p class=\"os-dlg-text\">Pick a layout! Your database stays exactly the same!</p>"
            box.appendChild(OS.layoutCards())
            OS.dialog("Layout — Database or Mainkey Classic", box, [{"label": "Done", "primary": True, "value": True}], {"cls": "mk-layout-dlg"})
            setTimeout(OS.syncLayoutCards, 0)
        b.addEventListener("click", _cb8qm8_24)
        stack.appendChild(b)
_cb8qm8_1()
