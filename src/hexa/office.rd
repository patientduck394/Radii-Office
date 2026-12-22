# radix: js wrap
# Hexa's Outlook layout! A teal ribbon (Home, Boards, Share, Help), a File screen for .ICS / .KH
# import and export, a month navigator and a status bar, on top of Hexa's own calendar and
# boards. Hexa Classic stays one click away! (The ribbon itself is office-shell.js!)
js("'use strict'")
app = window.Hexa
OS = window.OfficeShell
if (not app) or (not OS):
    return
def greet():
    h = new Date().getHours()
    return "Good morning" if (h < 12) else ("Good afternoon" if (h < 18) else "Good evening")
plural = lambda n, word: ((n + " ") + word) + ("s" if (n != 1) else "")
@arrow
def _cbp8t9_1(id):
    e = app.$(id)
    if e:
        e.click()
pickFile = _cbp8t9_1
boardCount = lambda: app.activeBoard().columns.reduce(lambda n, c: n + c.cards.length, 0)
viewIs = lambda v: app.state.view == v
sync = lambda: OS.sync()
cards = lambda items: OS.bsCards(items)
@arrow
def _cbp8t9_3():
    @arrow
    def _cbp8t9_4(n):
        if n and n.trim():
            app.addBoard(n.trim())
            sync()
    return OS.prompt("New Board", "Board name:", "", "Create").then(_cbp8t9_4)
newBoard = _cbp8t9_3
@arrow
def _cbp8t9_6():
    @arrow
    def _cbp8t9_7(n):
        if n and n.trim():
            app.addColumn(app.activeBoard().id, n.trim())
            sync()
    return OS.prompt("New Column", "Column name:", "", "Add").then(_cbp8t9_7)
newColumn = _cbp8t9_6
def dropBoard():
    const b = app.activeBoard()
    if app.boards().length <= 1:
        OS.toast("Keep at least one board!")
    else:
        @arrow
        def _cbp8t9_8(ok):
            if ok:
                app.deleteBoard(b.id)
                sync()
        OS.confirm("Delete Board", ("Delete \"" + b.name) + "\" and its cards?", "Delete", True).then(_cbp8t9_8)
@arrow
def _cbp8t9_10():
    @arrow
    def _cbp8t9_11(ok):
        if ok:
            app.clearCalendar()
            OS.toast("Calendar cleared!")
    return OS.confirm("Clear Calendar", "Delete every event? (Boards stay!)", "Clear", True).then(_cbp8t9_11)
clearAll = _cbp8t9_10
@arrow
def _cbp8t9_15():
    @arrow
    def _cbp8t9_17(m, i):
        @arrow
        def _cbp8t9_18():
            app.state.month = i
            app.render()
            sync()
        return {"label": m, "checked": app.state.month == i, "run": _cbp8t9_18}
    return app.MONTHS.map(_cbp8t9_17)
jumpMenu = _cbp8t9_15
def yearMenu():
    y = new Date().getFullYear()
    out = []
    cfor let k = y - 3; k < (y + 6); k += 1:
        @arrow
        def _cbp8t9_19():
            app.state.year = k
            app.render()
            sync()
        out.push({"label": String(k), "checked": app.state.year == k, "run": _cbp8t9_19})
    return out
@arrow
def _cbp8t9_20(v):
    app.setViewMode(v)
    sync()
setView = _cbp8t9_20
@arrow
def _cbp8t9_21(b):
    b.innerHTML = ("<h1>" + greet()) + "!</h1>"
    @arrow
    def _cbp8t9_22():
        OS.closeBackstage()
        app.openEventModal()
    @arrow
    def _cbp8t9_23():
        OS.closeBackstage()
        pickFile("file-ics")
    @arrow
    def _cbp8t9_24():
        OS.closeBackstage()
        pickFile("file-kh")
    b.appendChild(cards([{"label": "New event", "hint": "Add something to the calendar!", "icon": "calendar", "run": _cbp8t9_22}, {"label": "Import .ICS", "hint": "Bring in events from another calendar!", "icon": "import", "run": _cbp8t9_23}, {"label": "Open a .KH file", "hint": "A Hexa calendar with boards!", "icon": "folder", "run": _cbp8t9_24}]))
    b.insertAdjacentHTML("beforeend", ((("<h2>This calendar</h2><div class=\"bb-bs-doc hx-bs-doc\"><img src=\"favicon-96.png\" alt=\"\"><div><b>" + plural(app.events().length, "event")) + " · ") + plural(app.boards().length, "board")) + "</b><span>Saved automatically in this browser!</span></div></div>")
@arrow
def _cbp8t9_25(b):
    b.innerHTML = "<h1>Import</h1>"
    @arrow
    def _cbp8t9_26():
        OS.closeBackstage()
        pickFile("file-ics")
    @arrow
    def _cbp8t9_27():
        OS.closeBackstage()
        pickFile("file-kh")
    b.appendChild(cards([{"label": ".ICS calendar", "hint": "Events from Google, Apple, Outlook…", "icon": "calendar", "run": _cbp8t9_26}, {"label": ".KH file", "hint": "A full Hexa calendar with boards!", "icon": "folder", "run": _cbp8t9_27}]))
@arrow
def _cbp8t9_28(b):
    b.innerHTML = "<h1>Export</h1>"
    b.appendChild(cards([{"label": ".ICS calendar", "hint": "Works in every calendar app!", "icon": "calendar", "run": app.exportICS}, {"label": ".KH file", "hint": "Events + boards, re-importable!", "icon": "save", "run": app.exportKH}]))
backstage = [{"id": "home", "label": "Home", "icon": "home", "render": _cbp8t9_21}, {"id": "import", "label": "Import", "icon": "import", "render": _cbp8t9_25}, {"id": "export", "label": "Export", "icon": "export", "render": _cbp8t9_28}, {"id": "clear", "label": "Clear Calendar", "icon": "trash", "action": clearAll}]
@arrow
def _cbp8t9_29():
    const b = app.activeBoard()
    app.openCardModal(b.id, b.columns[0] and b.columns[0].id, None)
@arrow
def _cbp8t9_30():
    app.goToday()
    sync()
@arrow
def _cbp8t9_31():
    app.shiftMonth(-1)
    sync()
@arrow
def _cbp8t9_32():
    app.shiftMonth(1)
    sync()
@arrow
def _cbp8t9_36():
    @arrow
    def _cbp8t9_38(b):
        @arrow
        def _cbp8t9_39():
            app.switchBoard(b.id)
            sync()
        return {"label": b.name, "checked": b.id == app.state.activeBoard, "run": _cbp8t9_39}
    return app.boards().map(_cbp8t9_38)
@arrow
def _cbp8t9_40():
    if window.RadiiCollab:
        window.RadiiCollab.open("people")
tabs = [{"id": "home", "label": "Home", "groups": [{"label": "New", "items": [{"big": True, "icon": "calendar", "label": "New\nEvent", "run": lambda: app.openEventModal()}, {"big": True, "icon": "pages", "label": "New\nCard", "title": "Add a card to the first column of this board", "run": _cbp8t9_29}]}, {"label": "Go To", "items": [{"big": True, "icon": "clock", "label": "Today", "run": _cbp8t9_30}, {"stack": [{"sm": True, "icon": "chevLeft", "label": "Previous Month", "run": _cbp8t9_31}, {"sm": True, "icon": "chevRight", "label": "Next Month", "run": _cbp8t9_32}, {"sm": True, "icon": "calendar", "label": "Jump to Month", "menu": jumpMenu}]}, {"big": True, "icon": "zoom", "label": "Year", "menu": yearMenu}]}, {"label": "View", "items": [{"big": True, "icon": "calendar", "label": "Calendar", "run": lambda: setView("calendar"), "checked": lambda: viewIs("calendar")}, {"big": True, "icon": "cards", "label": "Boards", "run": lambda: setView("boards"), "checked": lambda: viewIs("boards")}]}, {"label": "Layout", "items": [{"big": True, "icon": "layout", "label": "Layout", "menu": lambda: [{"label": "Outlook", "checked": True, "icon": "layout", "run": lambda: OS.setLayout("office")}, {"label": "Hexa Classic", "icon": "sparkle", "run": lambda: OS.setLayout("classic")}]}]}]}, {"id": "boards", "label": "Boards", "groups": [{"label": "Board", "items": [{"big": True, "icon": "plus", "label": "New\nBoard", "run": newBoard}, {"big": True, "icon": "trash", "label": "Delete\nBoard", "run": dropBoard}, {"big": True, "icon": "cards", "label": "Switch\nBoard", "menu": _cbp8t9_36}]}, {"label": "Columns", "items": [{"big": True, "icon": "table", "label": "New\nColumn", "run": newColumn}]}]}, {"id": "share", "label": "Share", "groups": [{"label": "Live", "items": [{"big": True, "icon": "user", "label": "Share &\nChat", "title": "Plan together, live!", "run": _cbp8t9_40}]}, {"label": "Export", "items": [{"big": True, "icon": "save", "label": "Export\n.ICS", "run": app.exportICS}, {"big": True, "icon": "download", "label": "Export\n.KH", "run": app.exportKH}]}, {"label": "Import", "items": [{"big": True, "icon": "import", "label": "Import\n.ICS", "run": lambda: pickFile("file-ics")}, {"big": True, "icon": "folder", "label": "Import\n.KH", "run": lambda: pickFile("file-kh")}]}]}, {"id": "help", "label": "Help", "groups": [{"label": "Tips", "items": [{"big": True, "icon": "help", "label": "Quick\nTips", "run": lambda: OS.dialog("Hexa tips", "<p class=\"os-dlg-text\">Click a day to see its agenda, or Add Event to plan something! Cards with a due date show on the calendar too. Share &amp; Chat lets everyone edit the same calendar live!</p>", [{"label": "Got it!", "primary": True, "value": True}])}]}]}]
@arrow
def _cbp8t9_41():
    app.exportKH()
    OS.flashSaved("Saved!")
@arrow
def _cbp8t9_42():
    app.goToday()
    sync()
OS.init({"app": "Hexa", "officeName": "Outlook", "kind": "word", "key": "hexa", "icon": "favicon-96.png", "officeHint": "A teal ribbon with Home, Boards and Share tabs, a File screen and a status bar, like Outlook!", "classicHint": "The original Hexa: teal glass sidebar and gel buttons!", "classicToast": "Hexa Classic: teal glass and gel!", "nova": True, "theme": {"accent": "#14b8a6", "accent-d": "#0f8f82", "accent-l": "#ccfbf1", "title": "#0f9b8c", "gel1": "#5eead4", "gel2": "#14b8a6", "gel-border": "#99f6e4", "gel-glow": "rgba(20, 184, 166, 0.45)", "glow": "rgba(204, 251, 241, 0.9)", "thumb-bg": "#042f2e"}, "editor": lambda: None, "title": lambda: "My Calendar", "qat": [{"icon": "save", "title": "Export .KH", "run": _cbp8t9_41}, {"icon": "calendar", "title": "New event", "run": lambda: app.openEventModal()}, {"icon": "clock", "title": "Today", "run": _cbp8t9_42}], "tabs": tabs, "backstage": backstage, "status": lambda: [("<b>" + boardCount()) + "</b> cards", ("Board <b>" + OS.esc(app.activeBoard().name)) + "</b>"] if viewIs("boards") else [("<b>" + app.events().length) + "</b> events", ("<b>" + OS.esc((app.MONTHS[app.state.month] + " ") + app.state.year)) + "</b>"], "views": [{"icon": "calendar", "title": "Calendar", "run": lambda: setView("calendar"), "active": lambda: viewIs("calendar")}, {"icon": "cards", "title": "Boards", "run": lambda: setView("boards"), "active": lambda: viewIs("boards")}], "searchExtra": lambda q: app.events().filter(lambda e: (e.title or "").toLowerCase().includes(q)).slice(0, 6).map(lambda e: {"label": ((("Event \"" + e.title) + "\" (") + e.date) + ")", "icon": "calendar", "where": "Events", "it": {"run": lambda: app.editEvent(e.id)}})})
# Hexa Classic gets a Layout button too!
stack = document.querySelector(".aero-sidebar .pad-selection-stack")
if stack:
    const b = document.createElement("button")
    b.type = "button"
    b.className = "action-btn hx-classic-layout"
    b.textContent = "🧩 Layout"
    @arrow
    def _cbp8t9_43():
        box = document.createElement("div")
        box.innerHTML = "<p class=\"os-dlg-text\">Pick a layout! Your calendar stays exactly the same!</p>"
        box.appendChild(OS.layoutCards())
        OS.dialog("Layout — Outlook or Hexa Classic", box, [{"label": "Done", "primary": True, "value": True}], {"cls": "hx-layout-dlg"})
        setTimeout(OS.syncLayoutCards, 0)
    b.addEventListener("click", _cbp8t9_43)
    stack.appendChild(b)
# Month titles, counts and view buttons follow every redraw!
app.renderHooks.push(sync)
app.boardsHooks.push(sync)
window.HexaOutlook = {}
