# radix: js
# Mainkey's Access-style layout! A purple ribbon (Home, Data, Share, Help), a File screen and a status bar,
# on top of Mainkey's own table and gallery. Mainkey Classic stays one click away!
# (The ribbon itself is the shared office-shell.js!)
def fn_8qm8():
    use strict
    OS = window.OfficeShell
    if not OS or typeof(render) != "function":
        return
    def plural(n, word):
        return n + " " + word + ("s" if n != 1 else "")
    def greet():
        h = Date().getHours()
        return "Good morning" if h < 12 else ("Good afternoon" if h < 18 else "Good evening")
    def sync():
        return OS.sync()
    def view(mode):
        setViewMode(mode)
        sync()
    def cards(items):
        return OS.bsCards(items)
    def openFile():
        return document.getElementById("file-kb").click()
    def sortMenu():
        def map_f(f):
            def run_2():
                sortBy(f.id)
                sync()
            return {"label": f.name + (("  ↑" if sortDir == 1 else "  ↓") if sortField == f.id else ""), "icon": "sorter", "checked": sortField == f.id, "run": run_2}
        return fields.map(map_f)
    def render_2(b):
        b.innerHTML = "<h1>" + greet() + "!</h1>"
        def run_3():
            OS.closeBackstage()
            clearDatabase()
            sync()
        def run_4():
            OS.closeBackstage()
            resetDemo()
            sync()
        def run_5():
            OS.closeBackstage()
            openFile()
        b.appendChild(cards([{"label": "Blank database", "hint": "Start over with no records!", "icon": "newDoc", "run": run_3}, {"label": "Demo database", "hint": "Bring back the sample records!", "icon": "sparkle", "run": run_4}, {"label": "Open a .kb file", "hint": "A Mainkey database (or YAML)!", "icon": "folder", "run": run_5}]))
        b.insertAdjacentHTML("beforeend", "<h2>This database</h2><div class=\"bb-bs-doc mk-bs-doc\"><img src=\"favicon-96.png\" alt=\"\"><div><b>Mainkey database</b><span>" + plural(records.length, "record") + " · " + plural(fields.length, "field") + " · saved automatically in this browser!</span></div></div>")
    def render_3(b):
        b.innerHTML = "<h1>Open</h1>"
        def run_6():
            OS.closeBackstage()
            openFile()
        b.appendChild(cards([{"label": "Browse…", "hint": "A .kb database, or a .yaml / .yml file!", "icon": "folder", "run": run_6}]))
    def render_4(b):
        b.innerHTML = "<h1>Export</h1>"
        def run_7():
            OS.closeBackstage()
            openKitModal()
        b.appendChild(cards([{"label": "Mainkey database (.kb)", "hint": "Everything, ready to open again!", "icon": "save", "run": exportKB}, {"label": "Spreadsheet (.csv)", "hint": "For Imbuer, Excel or anything else!", "icon": "table", "run": exportCSV}, {"label": "Website Kit", "hint": "Put this database on any website!", "icon": "web", "run": run_7}]))
    def render_5(b):
        b.innerHTML = "<h1>Info</h1><table class=\"bb-wc\"><tr><td>Records</td><td><b>" + records.length + "</b></td></tr><tr><td>Fields</td><td><b>" + fields.length + "</b></td></tr><tr><td>View</td><td><b>" + ("Table" if currentView == "table" else "Gallery") + "</b></td></tr></table>"
    backstage = [{"id": "home", "label": "Home", "icon": "home", "render": render_2}, {"id": "open", "label": "Open", "icon": "folder", "render": render_3}, {"id": "export", "label": "Export", "icon": "export", "render": render_4}, {"id": "info", "label": "Info", "icon": "info", "render": render_5}]
    def run_8():
        return openRecordModal()
    def run_9():
        return openFieldModal()
    def run_10():
        return view("table")
    def checked_2():
        return currentView == "table"
    def run_11():
        return view("cards")
    def checked_3():
        return currentView == "cards"
    def menu_2():
        def run_12():
            return OS.setLayout("office")
        def run_13():
            return OS.setLayout("classic")
        return [{"label": "Database", "checked": True, "icon": "layout", "run": run_12}, {"label": "Mainkey Classic", "icon": "sparkle", "run": run_13}]
    def run_14():
        resetDemo()
        sync()
    def run_15():
        clearDatabase()
        sync()
    def run_16():
        return openKitModal()
    def run_17():
        return openHostModal()
    def run_18():
        return OS.dialog("Mainkey tips", "<p class=\"os-dlg-text\">Add fields (text, numbers or status tags), then records! Click a column header to sort by it, search from the box above the table, and switch to Gallery for cards! Save a .kb file to keep a copy, or use the Website Kit to put the database on any site!</p>", [{"label": "Got it!", "primary": True, "value": True}])
    tabs = [{"id": "home", "label": "Home", "groups": [{"label": "Records", "items": [{"big": True, "icon": "plus", "label": "New\nRecord", "title": "Add a record!", "run": run_8}]}, {"label": "Fields", "items": [{"big": True, "icon": "table", "label": "Add\nField", "title": "Text, numbers or status tags!", "run": run_9}]}, {"label": "Views", "items": [{"big": True, "icon": "grid", "label": "Table", "run": run_10, "checked": checked_2}, {"big": True, "icon": "cards", "label": "Gallery", "run": run_11, "checked": checked_3}]}, {"label": "Sort", "items": [{"big": True, "icon": "sorter", "label": "Sort\nBy", "title": "Click again to flip the order!", "menu": sortMenu}]}, {"label": "Layout", "items": [{"big": True, "icon": "layout", "label": "Layout", "menu": menu_2}]}]}, {"id": "data", "label": "Data", "groups": [{"label": "Import", "items": [{"big": True, "icon": "import", "label": "Open\n.kb", "run": openFile}]}, {"label": "Export", "items": [{"big": True, "icon": "save", "label": "Save\n.kb", "run": exportKB}, {"big": True, "icon": "export", "label": "Export\n.csv", "run": exportCSV}]}, {"label": "Start over", "items": [{"big": True, "icon": "reset", "label": "Demo\nData", "title": "Bring back the sample records!", "run": run_14}, {"big": True, "icon": "trash", "label": "Clear\nAll", "title": "Remove every record!", "run": run_15}]}]}, {"id": "share", "label": "Share", "groups": [{"label": "Website", "items": [{"big": True, "icon": "web", "label": "Website\nKit", "title": "Put this database on any website!", "run": run_16}]}, {"label": "Live", "items": [{"big": True, "icon": "user", "label": "Host", "title": "Turn this tab into the database's server!", "run": run_17}]}]}, {"id": "help", "label": "Help", "groups": [{"label": "Tips", "items": [{"big": True, "icon": "help", "label": "Quick\nTips", "run": run_18}]}]}]
    def editor_2():
        return None
    def title_2():
        return "Mainkey database"
    def run_19():
        exportKB()
        OS.flashSaved("Saved!")
    def run_20():
        return openRecordModal()
    def run_21():
        return view("cards" if currentView == "table" else "table")
    def status_2():
        return [plural(records.length, "record"), plural(fields.length, "field"), "<b>" + ("Table" if currentView == "table" else "Gallery") + "</b>"]
    def run_22():
        return view("table")
    def active_2():
        return currentView == "table"
    def run_23():
        return view("cards")
    def active_3():
        return currentView == "cards"
    OS.init({"app": "Mainkey", "officeName": "Database", "kind": "word", "key": "mainkey", "icon": "favicon-96.png", "officeHint": "A purple ribbon with records, fields, views, sorting, a File screen and a status bar, like Access!", "classicHint": "The original Mainkey: a purple glass sidebar and gel buttons!", "classicToast": "Mainkey Classic: purple glass and gel!", "nova": True, "theme": {"accent": "#a305ff", "accent-d": "#7e00cc", "accent-l": "#f3e3ff", "title": "#9b10f0", "gel1": "#df9eff", "gel2": "#a305ff", "gel-border": "#ecccff", "gel-glow": "rgba(163, 5, 255, 0.45)", "glow": "rgba(243, 227, 255, 0.9)", "thumb-bg": "#1a022b"}, "editor": editor_2, "title": title_2, "qat": [{"icon": "save", "title": "Save .kb", "run": run_19}, {"icon": "plus", "title": "New record", "run": run_20}, {"icon": "cards", "title": "Table / Gallery", "run": run_21}], "tabs": tabs, "backstage": backstage, "status": status_2, "views": [{"icon": "grid", "title": "Table", "run": run_22, "active": active_2}, {"icon": "cards", "title": "Gallery", "run": run_23, "active": active_3}], "onLayout": sync})
    # the ribbon and status bar follow every change Mainkey draws
    draw = window.render
    @function
    def render_6():
        r = draw.apply(this, arguments)
        sync()
        return r
    window.render = render_6
    # Mainkey Classic gets a Layout button too!
    stack = document.querySelector(".aero-sidebar .pad-selection-stack")
    if stack:
        b = document.createElement("button")
        b.type = "button"
        b.className = "action-btn mk-classic-layout"
        b.textContent = "🧩 Layout"
        def on_click():
            box = document.createElement("div")
            box.innerHTML = "<p class=\"os-dlg-text\">Pick a layout! Your database stays exactly the same!</p>"
            box.appendChild(OS.layoutCards())
            OS.dialog("Layout — Database or Mainkey Classic", box, [{"label": "Done", "primary": True, "value": True}], {"cls": "mk-layout-dlg"})
            setTimeout(OS.syncLayoutCards, 0)
        b.addEventListener("click", on_click)
        stack.appendChild(b)
fn_8qm8()
