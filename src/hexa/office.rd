# radix: js strict wrap
# Hexa's Outlook layout! A teal ribbon (Home, Boards, Share, Help), a File screen for .ICS / .KH
# import and export, a month navigator and a status bar, on top of Hexa's own calendar and
# boards. Hexa Classic stays one click away! (The ribbon itself is office-shell.js!)
app = window.Hexa
OS = window.OfficeShell
if not app or not OS:
    return
def greet():
    h = Date().getHours()
    return "Good morning" if h < 12 else ("Good afternoon" if h < 18 else "Good evening")
def plural(n, word):
    return n + " " + word + ("s" if n != 1 else "")
def pickFile(id):
    e = app.$(id)
    if e:
        e.click()
def boardCount():
    def reduce_n(n, c):
        return n + c.cards.length
    return app.activeBoard().columns.reduce(reduce_n, 0)
def viewIs(v):
    return app.state.view == v
def sync():
    return OS.sync()
def cards(items):
    return OS.bsCards(items)
def newBoard():
    def then_n(n):
        if n and n.trim():
            app.addBoard(n.trim())
            sync()
    return OS.prompt("New Board", "Board name:", "", "Create").then(then_n)
def newColumn():
    def then_n_2(n):
        if n and n.trim():
            app.addColumn(app.activeBoard().id, n.trim())
            sync()
    return OS.prompt("New Column", "Column name:", "", "Add").then(then_n_2)
def dropBoard():
    const b = app.activeBoard()
    if app.boards().length <= 1:
        OS.toast("Keep at least one board!")
    else:
        def then_ok(ok):
            if ok:
                app.deleteBoard(b.id)
                sync()
        OS.confirm("Delete Board", "Delete \"" + b.name + "\" and its cards?", "Delete", True).then(then_ok)
def clearAll():
    def then_ok_2(ok):
        if ok:
            app.clearCalendar()
            OS.toast("Calendar cleared!")
    return OS.confirm("Clear Calendar", "Delete every event? (Boards stay!)", "Clear", True).then(then_ok_2)
def jumpMenu():
    def map_m(m, i):
        def run_2():
            app.state.month = i
            app.render()
            sync()
        return {"label": m, "checked": app.state.month == i, "run": run_2}
    return app.MONTHS.map(map_m)
def yearMenu():
    y = Date().getFullYear()
    out = []
    cfor let k = y - 3; k < y + 6; k += 1:
        def run_3():
            app.state.year = k
            app.render()
            sync()
        out.push({"label": String(k), "checked": app.state.year == k, "run": run_3})
    return out
def setView(v):
    app.setViewMode(v)
    sync()
def render_2(b):
    b.innerHTML = "<h1>" + greet() + "!</h1>"
    def run_4():
        OS.closeBackstage()
        app.openEventModal()
    def run_5():
        OS.closeBackstage()
        pickFile("file-ics")
    def run_6():
        OS.closeBackstage()
        pickFile("file-kh")
    b.appendChild(cards([{"label": "New event", "hint": "Add something to the calendar!", "icon": "calendar", "run": run_4}, {"label": "Import .ICS", "hint": "Bring in events from another calendar!", "icon": "import", "run": run_5}, {"label": "Open a .KH file", "hint": "A Hexa calendar with boards!", "icon": "folder", "run": run_6}]))
    b.insertAdjacentHTML("beforeend", "<h2>This calendar</h2><div class=\"bb-bs-doc hx-bs-doc\"><img src=\"favicon-96.png\" alt=\"\"><div><b>" + plural(app.events().length, "event") + " · " + plural(app.boards().length, "board") + "</b><span>Saved automatically in this browser!</span></div></div>")
def render_3(b):
    b.innerHTML = "<h1>Import</h1>"
    def run_7():
        OS.closeBackstage()
        pickFile("file-ics")
    def run_8():
        OS.closeBackstage()
        pickFile("file-kh")
    b.appendChild(cards([{"label": ".ICS calendar", "hint": "Events from Google, Apple, Outlook…", "icon": "calendar", "run": run_7}, {"label": ".KH file", "hint": "A full Hexa calendar with boards!", "icon": "folder", "run": run_8}]))
def render_4(b):
    b.innerHTML = "<h1>Export</h1>"
    b.appendChild(cards([{"label": ".ICS calendar", "hint": "Works in every calendar app!", "icon": "calendar", "run": app.exportICS}, {"label": ".KH file", "hint": "Events + boards, re-importable!", "icon": "save", "run": app.exportKH}]))
backstage = [{"id": "home", "label": "Home", "icon": "home", "render": render_2}, {"id": "import", "label": "Import", "icon": "import", "render": render_3}, {"id": "export", "label": "Export", "icon": "export", "render": render_4}, {"id": "clear", "label": "Clear Calendar", "icon": "trash", "action": clearAll}]
def run_9():
    return app.openEventModal()
def run_10():
    const b = app.activeBoard()
    app.openCardModal(b.id, b.columns[0] and b.columns[0].id, None)
def run_11():
    app.goToday()
    sync()
def run_12():
    app.shiftMonth(-1)
    sync()
def run_13():
    app.shiftMonth(1)
    sync()
def run_14():
    return setView("calendar")
def checked_2():
    return viewIs("calendar")
def run_15():
    return setView("boards")
def checked_3():
    return viewIs("boards")
def menu_2():
    def run_16():
        return OS.setLayout("office")
    def run_17():
        return OS.setLayout("classic")
    return [{"label": "Outlook", "checked": True, "icon": "layout", "run": run_16}, {"label": "Hexa Classic", "icon": "sparkle", "run": run_17}]
def menu_3():
    def map_b(b):
        def run_18():
            app.switchBoard(b.id)
            sync()
        return {"label": b.name, "checked": b.id == app.state.activeBoard, "run": run_18}
    return app.boards().map(map_b)
def run_19():
    if window.RadiiCollab:
        window.RadiiCollab.open("people")
def run_20():
    return pickFile("file-ics")
def run_21():
    return pickFile("file-kh")
def run_22():
    return OS.dialog("Hexa tips", "<p class=\"os-dlg-text\">Click a day to see its agenda, or Add Event to plan something! Cards with a due date show on the calendar too. Share &amp; Chat lets everyone edit the same calendar live!</p>", [{"label": "Got it!", "primary": True, "value": True}])
tabs = [{"id": "home", "label": "Home", "groups": [{"label": "New", "items": [{"big": True, "icon": "calendar", "label": "New\nEvent", "run": run_9}, {"big": True, "icon": "pages", "label": "New\nCard", "title": "Add a card to the first column of this board", "run": run_10}]}, {"label": "Go To", "items": [{"big": True, "icon": "clock", "label": "Today", "run": run_11}, {"stack": [{"sm": True, "icon": "chevLeft", "label": "Previous Month", "run": run_12}, {"sm": True, "icon": "chevRight", "label": "Next Month", "run": run_13}, {"sm": True, "icon": "calendar", "label": "Jump to Month", "menu": jumpMenu}]}, {"big": True, "icon": "zoom", "label": "Year", "menu": yearMenu}]}, {"label": "View", "items": [{"big": True, "icon": "calendar", "label": "Calendar", "run": run_14, "checked": checked_2}, {"big": True, "icon": "cards", "label": "Boards", "run": run_15, "checked": checked_3}]}, {"label": "Layout", "items": [{"big": True, "icon": "layout", "label": "Layout", "menu": menu_2}]}]}, {"id": "boards", "label": "Boards", "groups": [{"label": "Board", "items": [{"big": True, "icon": "plus", "label": "New\nBoard", "run": newBoard}, {"big": True, "icon": "trash", "label": "Delete\nBoard", "run": dropBoard}, {"big": True, "icon": "cards", "label": "Switch\nBoard", "menu": menu_3}]}, {"label": "Columns", "items": [{"big": True, "icon": "table", "label": "New\nColumn", "run": newColumn}]}]}, {"id": "share", "label": "Share", "groups": [{"label": "Live", "items": [{"big": True, "icon": "user", "label": "Share &\nChat", "title": "Plan together, live!", "run": run_19}]}, {"label": "Export", "items": [{"big": True, "icon": "save", "label": "Export\n.ICS", "run": app.exportICS}, {"big": True, "icon": "download", "label": "Export\n.KH", "run": app.exportKH}]}, {"label": "Import", "items": [{"big": True, "icon": "import", "label": "Import\n.ICS", "run": run_20}, {"big": True, "icon": "folder", "label": "Import\n.KH", "run": run_21}]}]}, {"id": "help", "label": "Help", "groups": [{"label": "Tips", "items": [{"big": True, "icon": "help", "label": "Quick\nTips", "run": run_22}]}]}]
def editor_2():
    return None
def title_2():
    return "My Calendar"
def run_23():
    app.exportKH()
    OS.flashSaved("Saved!")
def run_24():
    return app.openEventModal()
def run_25():
    app.goToday()
    sync()
def status_2():
    return ["<b>" + boardCount() + "</b> cards", "Board <b>" + OS.esc(app.activeBoard().name) + "</b>"] if viewIs("boards") else ["<b>" + app.events().length + "</b> events", "<b>" + OS.esc(app.MONTHS[app.state.month] + " " + app.state.year) + "</b>"]
def run_26():
    return setView("calendar")
def active_2():
    return viewIs("calendar")
def run_27():
    return setView("boards")
def active_3():
    return viewIs("boards")
def search_extra(q):
    def keep_e(e):
        return (e.title or "").toLowerCase().includes(q)
    def map_e(e):
        def run_28():
            return app.editEvent(e.id)
        return {"label": "Event \"" + e.title + "\" (" + e.date + ")", "icon": "calendar", "where": "Events", "it": {"run": run_28}}
    return app.events().filter(keep_e).slice(0, 6).map(map_e)
OS.init({"app": "Hexa", "officeName": "Outlook", "kind": "word", "key": "hexa", "icon": "favicon-96.png", "officeHint": "A teal ribbon with Home, Boards and Share tabs, a File screen and a status bar, like Outlook!", "classicHint": "The original Hexa: teal glass sidebar and gel buttons!", "classicToast": "Hexa Classic: teal glass and gel!", "nova": True, "theme": {"accent": "#14b8a6", "accent-d": "#0f8f82", "accent-l": "#ccfbf1", "title": "#0f9b8c", "gel1": "#5eead4", "gel2": "#14b8a6", "gel-border": "#99f6e4", "gel-glow": "rgba(20, 184, 166, 0.45)", "glow": "rgba(204, 251, 241, 0.9)", "thumb-bg": "#042f2e"}, "editor": editor_2, "title": title_2, "qat": [{"icon": "save", "title": "Export .KH", "run": run_23}, {"icon": "calendar", "title": "New event", "run": run_24}, {"icon": "clock", "title": "Today", "run": run_25}], "tabs": tabs, "backstage": backstage, "status": status_2, "views": [{"icon": "calendar", "title": "Calendar", "run": run_26, "active": active_2}, {"icon": "cards", "title": "Boards", "run": run_27, "active": active_3}], "searchExtra": search_extra})
# Hexa Classic gets a Layout button too!
stack = document.querySelector(".aero-sidebar .pad-selection-stack")
if stack:
    b = document.createElement("button")
    b.type = "button"
    b.className = "action-btn hx-classic-layout"
    b.textContent = "🧩 Layout"
    def on_click():
        box = document.createElement("div")
        box.innerHTML = "<p class=\"os-dlg-text\">Pick a layout! Your calendar stays exactly the same!</p>"
        box.appendChild(OS.layoutCards())
        OS.dialog("Layout — Outlook or Hexa Classic", box, [{"label": "Done", "primary": True, "value": True}], {"cls": "hx-layout-dlg"})
        setTimeout(OS.syncLayoutCards, 0)
    b.addEventListener("click", on_click)
    stack.appendChild(b)
# Month titles, counts and view buttons follow every redraw!
app.renderHooks.push(sync)
app.boardsHooks.push(sync)
window.HexaOutlook = {}
