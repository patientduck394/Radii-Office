# radix: js wrap
# Yuzu's Outlook-style layout! A blue ribbon (Home, View, Help), a File screen for compose/export/import,
# a folder count status bar, and search — right on top of Yuzu's own inbox! Yuzu Classic stays one click away!
js("'use strict'")
app = window.Yuzu
OS = window.OfficeShell
if (not app) or (not OS):
    return
# the app's own SVG icons join the shell's icon set, so the ribbon, folder menu and views use them too
@arrow
def _cbky1a_1(k):
    if not OS.icons["yz-" + k]:
        OS.icons["yz-" + k] = app.PATHS[k]
Object.keys(app.PATHS).forEach(_cbky1a_1)
sync = lambda: OS.sync()
cards = lambda items: OS.bsCards(items)
inFolderOrAll = lambda f: app.emails().filter(lambda m: m.starred and (m.folder != "trash")) if (f == "starred") else app.inFolder(f)
folderIs = lambda f: (app.state.folder == f) and (not app.state.query)
@arrow
def _cbky1a_2():
    OS.closeBackstage()
    app.openAccounts()
@arrow
def _cbky1a_3(b):
    h = new Date().getHours()
    greet = "Good morning" if (h < 12) else ("Good afternoon" if (h < 18) else "Good evening")
    b.innerHTML = ("<h1>" + greet) + "!</h1>"
    @arrow
    def _cbky1a_4():
        OS.closeBackstage()
        app.openCompose()
    @arrow
    def _cbky1a_5():
        OS.closeBackstage()
        app.exportYZ()
    @arrow
    def _cbky1a_6():
        OS.closeBackstage()
        app.$("yz-import-input").click()
    b.appendChild(cards([{"label": "New message", "hint": "Write someone a message!", "icon": "newDoc", "run": _cbky1a_4}, {"label": "Export .YZ", "hint": "Back up your whole mailbox!", "icon": "save", "run": _cbky1a_5}, {"label": "Import .YZ", "hint": "Bring in messages from another Yuzu mailbox!", "icon": "import", "run": _cbky1a_6}]))
    b.insertAdjacentHTML("beforeend", ((("<h2>This mailbox</h2><div class=\"bb-bs-doc yz-bs-doc\"><img src=\"favicon-96.png\" alt=\"\"><div><b>" + app.inFolder("inbox").length) + " in Inbox · ") + app.unreadCount("inbox")) + " unread</b><span>Saved automatically in this browser!</span></div></div>")
@arrow
def _cbky1a_7(b):
    b.innerHTML = "<h1>Export</h1>"
    @arrow
    def _cbky1a_8():
        if app.state.activeId:
            app.exportEML(app.state.activeId)
        else:
            OS.toast("Open a message first!")
    b.appendChild(cards([{"label": "Whole mailbox (.YZ)", "hint": "Every folder, every message, re-importable!", "icon": "save", "run": app.exportYZ}, {"label": "This message (.eml)", "hint": "Opens the reading message, as a standard email file!", "icon": "download", "run": _cbky1a_8}]))
@arrow
def _cbky1a_10():
    @arrow
    def _cbky1a_11(ok):
        if ok:
            app.emptyTrash()
    return OS.confirm("Empty Trash", "Delete every message in Trash for good? This cannot be undone!", "Empty Trash", True).then(_cbky1a_11)
backstage = [{"id": "new", "label": "New Message", "icon": "newDoc", "action": lambda: app.openCompose()}, {"id": "account", "label": "Accounts", "icon": "user", "action": _cbky1a_2}, {"id": "home", "label": "Home", "icon": "home", "render": _cbky1a_3}, {"id": "export", "label": "Export", "icon": "export", "render": _cbky1a_7}, {"id": "import", "label": "Import", "icon": "import", "action": lambda: app.$("yz-import-input").click()}, {"id": "empty", "label": "Empty Trash", "icon": "trash", "action": _cbky1a_10}]
@arrow
def _cbky1a_12():
    if app.state.activeId:
        app.reply(app.state.activeId)
    else:
        OS.toast("Open a message first!")
@arrow
def _cbky1a_13():
    if app.state.activeId:
        app.forward(app.state.activeId)
    else:
        OS.toast("Open a message first!")
@arrow
def _cbky1a_14():
    if app.state.activeId:
        app.toggleStar(app.state.activeId)
@arrow
def _cbky1a_15():
    if app.state.activeId:
        app.deleteEmail(app.state.activeId)
    else:
        OS.toast("Open a message first!")
@arrow
def _cbky1a_19():
    @arrow
    def _cbky1a_21(f):
        @arrow
        def _cbky1a_22():
            app.setFolder(f)
            sync()
        return {"label": app.FOLDERS[f], "checked": folderIs(f), "icon": "yz-" + f, "run": _cbky1a_22}
    return Object.keys(app.FOLDERS).map(_cbky1a_21)
@arrow
def _cbky1a_24(f):
    @arrow
    def _cbky1a_25():
        app.setFolder(f)
        sync()
    return {"big": True, "icon": "yz-" + f, "label": app.FOLDERS[f], "run": _cbky1a_25, "checked": lambda: folderIs(f)}
tabs = [{"id": "home", "label": "Home", "groups": [{"label": "New", "items": [{"big": True, "icon": "newDoc", "label": "New\nMessage", "run": lambda: app.openCompose()}]}, {"label": "Account", "items": [{"big": True, "icon": "user", "label": "Account", "menu": lambda: [{"label": app.state.account.email, "icon": "user", "run": lambda: app.openAccounts()}, {"label": "Sync now", "icon": "reset", "run": lambda: app.sync()}, {"label": "Sign out", "icon": "x", "run": lambda: app.disconnect()}] if app.state.account else [{"label": "Get a @radii-office.com address", "icon": "mail", "run": lambda: app.openYuzu("create") if window.YuzuMail.configured("yuzu") else app.openSetup("yuzu")}, {"label": "Sign in with a Yuzu address", "icon": "user", "run": lambda: app.openYuzu("login") if window.YuzuMail.configured("yuzu") else app.openSetup("yuzu")}, {"label": "Sign in with Google", "icon": "user", "run": lambda: app.connect("google")}, {"label": "Sign in with Microsoft", "icon": "user", "run": lambda: app.connect("microsoft")}, {"label": "Set up sign-in…", "icon": "gear", "run": lambda: app.openSetup()}]}, {"big": True, "icon": "reset", "label": "Sync", "run": lambda: app.sync()}]}, {"label": "Respond", "items": [{"big": True, "icon": "reply", "label": "Reply", "run": _cbky1a_12}, {"stack": [{"sm": True, "icon": "yz-forward", "label": "Forward", "run": _cbky1a_13}]}]}, {"label": "Manage", "items": [{"big": True, "icon": "star", "label": "Star", "run": _cbky1a_14}, {"big": True, "icon": "trash", "label": "Delete", "run": _cbky1a_15}]}, {"label": "Folders", "items": [{"big": True, "icon": "yz-inbox", "label": "Folder", "menu": _cbky1a_19}]}, {"label": "Layout", "items": [{"big": True, "icon": "layout", "label": "Layout", "menu": lambda: [{"label": "Outlook", "checked": True, "icon": "layout", "run": lambda: OS.setLayout("office")}, {"label": "Yuzu Classic", "icon": "sparkle", "run": lambda: OS.setLayout("classic")}]}]}]}, {"id": "view", "label": "View", "groups": [{"label": "Show", "items": Object.keys(app.FOLDERS).map(_cbky1a_24)}]}, {"id": "help", "label": "Help", "groups": [{"label": "Tips", "items": [{"big": True, "icon": "help", "label": "Quick\nTips", "run": lambda: OS.dialog("Yuzu tips", "<p class=\"os-dlg-text\">Every message supports Keydown, so **bold**, =B=gel orbs=B= and #R(color ink) all work right in the body! Star a message to find it fast later, and Export .YZ any time to back up your whole mailbox! Reply, Forward and Delete work from the reading pane too!</p>", [{"label": "Got it!", "primary": True, "value": True}])}]}]}]
@arrow
def _cbky1a_26():
    app.exportYZ()
    OS.flashSaved("Saved!")
@arrow
def _cbky1a_28(f):
    @arrow
    def _cbky1a_29():
        app.setFolder(f)
        sync()
    return {"icon": "yz-" + f, "title": app.FOLDERS[f], "run": _cbky1a_29, "active": lambda: folderIs(f)}
@arrow
def _cbky1a_33(q):
    @arrow
    def _cbky1a_35(m):
        @arrow
        def _cbky1a_36():
            app.setFolder(m.folder)
            app.openEmail(m.id)
            sync()
        return {"label": (("\"" + (m.subject or "(No subject)")) + "\" from ") + app.nameOf(m.from), "icon": "mail", "where": "Messages", "it": {"run": _cbky1a_36}}
    return app.emails().filter(lambda m: m.folder != "trash").filter(lambda m: (m.subject or "").toLowerCase().includes(q) or (m.from or "").toLowerCase().includes(q)).slice(0, 6).map(_cbky1a_35)
OS.init({"app": "Yuzu", "officeName": "Outlook", "kind": "mail", "key": "yuzu", "icon": "favicon-96.png", "officeHint": "A blue ribbon with Home, View and Help tabs, a File screen and search, like Outlook!", "classicHint": "The original Yuzu: a blue glass sidebar, gel buttons and a simple inbox!", "classicToast": "Yuzu Classic: blue glass and gel!", "nova": True, "theme": {"accent": "#0065ff", "accent-d": "#0048bf", "accent-l": "#dbe9ff", "title": "#0052cc", "gel1": "#4d94ff", "gel2": "#0065ff", "gel-border": "#a3c7ff", "gel-glow": "rgba(0, 101, 255, 0.45)", "glow": "rgba(219, 233, 255, 0.9)", "thumb-bg": "#001a4d"}, "editor": lambda: None, "title": lambda: app.state.account.email if app.state.account else "Not signed in", "qat": [{"icon": "newDoc", "title": "New message", "run": lambda: app.openCompose()}, {"icon": "save", "title": "Export .YZ", "run": _cbky1a_26}], "tabs": tabs, "backstage": backstage, "status": lambda: [((("<b>" + OS.esc(app.state.account.email)) + "</b>") + ("" if app.online() else " (sign in again)")) if app.state.account else "Not signed in", ("<b>" + app.inFolder("inbox").length) + "</b> in Inbox", ("<b>" + app.unreadCount("inbox")) + "</b> unread", ("Folder <b>" + OS.esc(app.FOLDERS[app.state.folder])) + "</b>"], "views": Object.keys(app.FOLDERS).map(_cbky1a_28), "searchExtra": _cbky1a_33})
# Yuzu Classic gets a Layout button too, right in its sidebar!
stack = document.querySelector(".yz-sidebar .yz-sidebar-actions")
if stack:
    const b = document.createElement("button")
    b.type = "button"
    b.className = "yz-btn yz-layout-btn"
    b.innerHTML = app.ico("layout") + "<span>Layout</span>"
    @arrow
    def _cbky1a_37():
        box = document.createElement("div")
        box.innerHTML = "<p class=\"os-dlg-text\">Pick a layout! Your mailbox stays exactly the same!</p>"
        box.appendChild(OS.layoutCards())
        OS.dialog("Layout — Outlook or Yuzu Classic", box, [{"label": "Done", "primary": True, "value": True}], {"cls": "yz-layout-dlg"})
        setTimeout(OS.syncLayoutCards, 0)
    b.addEventListener("click", _cbky1a_37)
    stack.appendChild(b)
# The folder list, the subject line, the star and the counts all follow every redraw!
app.renderHooks.push(sync)
window.YuzuOutlook = {}
