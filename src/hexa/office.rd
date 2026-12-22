# radix: js wrap
# Hexa's Outlook layout! A teal ribbon (Home, Boards, Share, Help), a File screen for .ICS / .KH
# import and export, a month navigator and a status bar, on top of Hexa's own calendar and
# boards. Hexa Classic stays one click away! (The ribbon itself is office-shell.js!)
use strict
app = window.Hexa
OS = window.OfficeShell
if not app or not OS:
    return
def greet():
    h = new Date().getHours()
    return "Good morning" if h < 12 else ("Good afternoon" if h < 18 else "Good evening")
plural = lambda n, word: n + " " + word + ("s" if n != 1 else "")
def pickFile(id):
    e = app.$(id)
    if e:
        e.click()
boardCount = lambda: app.activeBoard().columns.reduce(lambda n, c: n + c.cards.length, 0)
viewIs = lambda v: app.state.view == v
sync = lambda: OS.sync()
cards = lambda items: OS.bsCards(items)
def newBoard():
    def then_n_2(n):
        if n and n.trim():
            app.addBoard(n.trim())
            sync()
    return OS.prompt("New Board", "Board name:", "", "Create").then(then_n_2)
def newColumn():
    def then_n_4(n):
        if n and n.trim():
            app.addColumn(app.activeBoard().id, n.trim())
            sync()
    return OS.prompt("New Column", "Column name:", "", "Add").then(then_n_4)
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
    def then_ok_3(ok):
        if ok:
            app.clearCalendar()
            OS.toast("Calendar cleared!")
    return OS.confirm("Clear Calendar", "Delete every event? (Boards stay!)", "Clear", True).then(then_ok_3)
def jumpMenu():
    def map_m_2(m, i):
        def fn_2():
            app.state.month = i
            app.render()
            sync()
        return {"label": m, "checked": app.state.month == i, "run": fn_2}
    return app.MONTHS.map(map_m_2)
def yearMenu():
    y = new Date().getFullYear()
    out = []
    cfor let k = y - 3; k < y + 6; k += 1:
        def fn_3():
            app.state.year = k
            app.render()
            sync()
        out.push({"label": String(k), "checked": app.state.year == k, "run": fn_3})
    return out
def setView(v):
    app.setViewMode(v)
    sync()
def fn_b(b):
    b.innerHTML = "<h1>" + greet() + "!</h1>"
    def fn_4():
        OS.closeBackstage()
        app.openEventModal()
    def fn_5():
        OS.closeBackstage()
        pickFile("file-ics")
    def fn_6():
        OS.closeBackstage()
        pickFile("file-kh")
    b.appendChild(cards([{"label": "New event", "hint": "Add something to the calendar!", "icon": "calendar", "run": fn_4}, {"label": "Import .ICS", "hint": "Bring in events from another calendar!", "icon": "import", "run": fn_5}, {"label": "Open a .KH file", "hint": "A Hexa calendar with boards!", "icon": "folder", "run": fn_6}]))
    b.insertAdjacentHTML("beforeend", "<h2>This calendar</h2><div class=\"bb-bs-doc hx-bs-doc\"><img src=\"favicon-96.png\" alt=\"\"><div><b>" + plural(app.events().length, "event") + " · " + plural(app.boards().length, "board") + "</b><span>Saved automatically in this browser!</span></div></div>")
def fn_b_2(b):
    b.innerHTML = "<h1>Import</h1>"
    def fn_7():
        OS.closeBackstage()
        pickFile("file-ics")
    def fn_8():
        OS.closeBackstage()
        pickFile("file-kh")
    b.appendChild(cards([{"label": ".ICS calendar", "hint": "Events from Google, Apple, Outlook…", "icon": "calendar", "run": fn_7}, {"label": ".KH file", "hint": "A full Hexa calendar with boards!", "icon": "folder", "run": fn_8}]))
def fn_b_3(b):
    b.innerHTML = "<h1>Export</h1>"
    b.appendChild(cards([{"label": ".ICS calendar", "hint": "Works in every calendar app!", "icon": "calendar", "run": app.exportICS}, {"label": ".KH file", "hint": "Events + boards, re-importable!", "icon": "save", "run": app.exportKH}]))
backstage = [{"id": "home", "label": "Home", "icon": "home", "render": fn_b}, {"id": "import", "label": "Import", "icon": "import", "render": fn_b_2}, {"id": "export", "label": "Export", "icon": "export", "render": fn_b_3}, {"id": "clear", "label": "Clear Calendar", "icon": "trash", "action": clearAll}]
def fn_9():
    const b = app.activeBoard()
    app.openCardModal(b.id, b.columns[0] and b.columns[0].id, None)
def fn_10():
    app.goToday()
    sync()
def fn_11():
    app.shiftMonth(-1)
    sync()
def fn_12():
    app.shiftMonth(1)
    sync()
def fn_14():
    def map_b_2(b):
        def fn_15():
            app.switchBoard(b.id)
            sync()
        return {"label": b.name, "checked": b.id == app.state.activeBoard, "run": fn_15}
    return app.boards().map(map_b_2)
def fn_16():
    if window.RadiiCollab:
        window.RadiiCollab.open("people")
tabs = [{"id": "home", "label": "Home", "groups": [{"label": "New", "items": [{"big": True, "icon": "calendar", "label": "New\nEvent", "run": lambda: app.openEventModal()}, {"big": True, "icon": "pages", "label": "New\nCard", "title": "Add a card to the first column of this board", "run": fn_9}]}, {"label": "Go To", "items": [{"big": True, "icon": "clock", "label": "Today", "run": fn_10}, {"stack": [{"sm": True, "icon": "chevLeft", "label": "Previous Month", "run": fn_11}, {"sm": True, "icon": "chevRight", "label": "Next Month", "run": fn_12}, {"sm": True, "icon": "calendar", "label": "Jump to Month", "menu": jumpMenu}]}, {"big": True, "icon": "zoom", "label": "Year", "menu": yearMenu}]}, {"label": "View", "items": [{"big": True, "icon": "calendar", "label": "Calendar", "run": lambda: setView("calendar"), "checked": lambda: viewIs("calendar")}, {"big": True, "icon": "cards", "label": "Boards", "run": lambda: setView("boards"), "checked": lambda: viewIs("boards")}]}, {"label": "Layout", "items": [{"big": True, "icon": "layout", "label": "Layout", "menu": lambda: [{"label": "Outlook", "checked": True, "icon": "layout", "run": lambda: OS.setLayout("office")}, {"label": "Hexa Classic", "icon": "sparkle", "run": lambda: OS.setLayout("classic")}]}]}]}, {"id": "boards", "label": "Boards", "groups": [{"label": "Board", "items": [{"big": True, "icon": "plus", "label": "New\nBoard", "run": newBoard}, {"big": True, "icon": "trash", "label": "Delete\nBoard", "run": dropBoard}, {"big": True, "icon": "cards", "label": "Switch\nBoard", "menu": fn_14}]}, {"label": "Columns", "items": [{"big": True, "icon": "table", "label": "New\nColumn", "run": newColumn}]}]}, {"id": "share", "label": "Share", "groups": [{"label": "Live", "items": [{"big": True, "icon": "user", "label": "Share &\nChat", "title": "Plan together, live!", "run": fn_16}]}, {"label": "Export", "items": [{"big": True, "icon": "save", "label": "Export\n.ICS", "run": app.exportICS}, {"big": True, "icon": "download", "label": "Export\n.KH", "run": app.exportKH}]}, {"label": "Import", "items": [{"big": True, "icon": "import", "label": "Import\n.ICS", "run": lambda: pickFile("file-ics")}, {"big": True, "icon": "folder", "label": "Import\n.KH", "run": lambda: pickFile("file-kh")}]}]}, {"id": "help", "label": "Help", "groups": [{"label": "Tips", "items": [{"big": True, "icon": "help", "label": "Quick\nTips", "run": lambda: OS.dialog("Hexa tips", "<p class=\"os-dlg-text\">Click a day to see its agenda, or Add Event to plan something! Cards with a due date show on the calendar too. Share &amp; Chat lets everyone edit the same calendar live!</p>", [{"label": "Got it!", "primary": True, "value": True}])}]}]}]
def fn_17():
    app.exportKH()
    OS.flashSaved("Saved!")
def fn_18():
    app.goToday()
    sync()
OS.init({"app": "Hexa", "officeName": "Outlook", "kind": "word", "key": "hexa", "icon": "favicon-96.png", "officeHint": "A teal ribbon with Home, Boards and Share tabs, a File screen and a status bar, like Outlook!", "classicHint": "The original Hexa: teal glass sidebar and gel buttons!", "classicToast": "Hexa Classic: teal glass and gel!", "nova": True, "theme": {"accent": "#14b8a6", "accent-d": "#0f8f82", "accent-l": "#ccfbf1", "title": "#0f9b8c", "gel1": "#5eead4", "gel2": "#14b8a6", "gel-border": "#99f6e4", "gel-glow": "rgba(20, 184, 166, 0.45)", "glow": "rgba(204, 251, 241, 0.9)", "thumb-bg": "#042f2e"}, "editor": lambda: None, "title": lambda: "My Calendar", "qat": [{"icon": "save", "title": "Export .KH", "run": fn_17}, {"icon": "calendar", "title": "New event", "run": lambda: app.openEventModal()}, {"icon": "clock", "title": "Today", "run": fn_18}], "tabs": tabs, "backstage": backstage, "status": lambda: ["<b>" + boardCount() + "</b> cards", "Board <b>" + OS.esc(app.activeBoard().name) + "</b>"] if viewIs("boards") else ["<b>" + app.events().length + "</b> events", "<b>" + OS.esc(app.MONTHS[app.state.month] + " " + app.state.year) + "</b>"], "views": [{"icon": "calendar", "title": "Calendar", "run": lambda: setView("calendar"), "active": lambda: viewIs("calendar")}, {"icon": "cards", "title": "Boards", "run": lambda: setView("boards"), "active": lambda: viewIs("boards")}], "searchExtra": lambda q: app.events().filter(lambda e: (e.title or "").toLowerCase().includes(q)).slice(0, 6).map(lambda e: {"label": "Event \"" + e.title + "\" (" + e.date + ")", "icon": "calendar", "where": "Events", "it": {"run": lambda: app.editEvent(e.id)}})})
# Hexa Classic gets a Layout button too!
stack = document.querySelector(".aero-sidebar .pad-selection-stack")
if stack:
    const b = document.createElement("button")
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
