# radix: js strict wrap
# Yuzu's Outlook-style layout! A blue ribbon (Home, View, Help), a File screen for compose/export/import,
# a folder count status bar, and search — right on top of Yuzu's own inbox! Yuzu Classic stays one click away!
app = window.Yuzu
OS = window.OfficeShell
if not app or not OS:
    return
# the app's own SVG icons join the shell's icon set, so the ribbon, folder menu and views use them too
def each_k(k):
    if not OS.icons["yz-" + k]:
        OS.icons["yz-" + k] = app.PATHS[k]
Object.keys(app.PATHS).forEach(each_k)
def sync():
    return OS.sync()
def cards(items):
    return OS.bsCards(items)
def inFolderOrAll(f):
    def keep_m(m):
        return m.starred and m.folder != "trash"
    return app.emails().filter(keep_m) if f == "starred" else app.inFolder(f)
def folderIs(f):
    return app.state.folder == f and not app.state.query
def action_2():
    return app.openCompose()
def action_3():
    OS.closeBackstage()
    app.openAccounts()
def render_2(b):
    h = Date().getHours()
    greet = "Good morning" if h < 12 else ("Good afternoon" if h < 18 else "Good evening")
    b.innerHTML = "<h1>" + greet + "!</h1>"
    def run_2():
        OS.closeBackstage()
        app.openCompose()
    def run_3():
        OS.closeBackstage()
        app.exportYZ()
    def run_4():
        OS.closeBackstage()
        app.$("yz-import-input").click()
    b.appendChild(cards([{"label": "New message", "hint": "Write someone a message!", "icon": "newDoc", "run": run_2}, {"label": "Export .YZ", "hint": "Back up your whole mailbox!", "icon": "save", "run": run_3}, {"label": "Import .YZ", "hint": "Bring in messages from another Yuzu mailbox!", "icon": "import", "run": run_4}]))
    b.insertAdjacentHTML("beforeend", "<h2>This mailbox</h2><div class=\"bb-bs-doc yz-bs-doc\"><img src=\"favicon-96.png\" alt=\"\"><div><b>" + app.inFolder("inbox").length + " in Inbox · " + app.unreadCount("inbox") + " unread</b><span>Saved automatically in this browser!</span></div></div>")
def render_3(b):
    b.innerHTML = "<h1>Export</h1>"
    def run_5():
        if app.state.activeId:
            app.exportEML(app.state.activeId)
        else:
            OS.toast("Open a message first!")
    b.appendChild(cards([{"label": "Whole mailbox (.YZ)", "hint": "Every folder, every message, re-importable!", "icon": "save", "run": app.exportYZ}, {"label": "This message (.eml)", "hint": "Opens the reading message, as a standard email file!", "icon": "download", "run": run_5}]))
def action_4():
    return app.$("yz-import-input").click()
def action_5():
    def then_ok(ok):
        if ok:
            app.emptyTrash()
    return OS.confirm("Empty Trash", "Delete every message in Trash for good? This cannot be undone!", "Empty Trash", True).then(then_ok)
backstage = [{"id": "new", "label": "New Message", "icon": "newDoc", "action": action_2}, {"id": "account", "label": "Accounts", "icon": "user", "action": action_3}, {"id": "home", "label": "Home", "icon": "home", "render": render_2}, {"id": "export", "label": "Export", "icon": "export", "render": render_3}, {"id": "import", "label": "Import", "icon": "import", "action": action_4}, {"id": "empty", "label": "Empty Trash", "icon": "trash", "action": action_5}]
def run_6():
    return app.openCompose()
def menu_2():
    def run_7():
        return app.openAccounts()
    def run_8():
        return app.sync()
    def run_9():
        return app.disconnect()
    def run_10():
        return app.openYuzu("create") if window.YuzuMail.configured("yuzu") else app.openSetup("yuzu")
    def run_11():
        return app.openYuzu("login") if window.YuzuMail.configured("yuzu") else app.openSetup("yuzu")
    def run_12():
        return app.connect("google")
    def run_13():
        return app.connect("microsoft")
    def run_14():
        return app.openSetup()
    return [{"label": app.state.account.email, "icon": "user", "run": run_7}, {"label": "Sync now", "icon": "reset", "run": run_8}, {"label": "Sign out", "icon": "x", "run": run_9}] if app.state.account else [{"label": "Get a @radii-office.com address", "icon": "mail", "run": run_10}, {"label": "Sign in with a Yuzu address", "icon": "user", "run": run_11}, {"label": "Sign in with Google", "icon": "user", "run": run_12}, {"label": "Sign in with Microsoft", "icon": "user", "run": run_13}, {"label": "Set up sign-in…", "icon": "gear", "run": run_14}]
def run_15():
    return app.sync()
def run_16():
    if app.state.activeId:
        app.reply(app.state.activeId)
    else:
        OS.toast("Open a message first!")
def run_17():
    if app.state.activeId:
        app.forward(app.state.activeId)
    else:
        OS.toast("Open a message first!")
def run_18():
    if app.state.activeId:
        app.toggleStar(app.state.activeId)
def run_19():
    if app.state.activeId:
        app.deleteEmail(app.state.activeId)
    else:
        OS.toast("Open a message first!")
def menu_3():
    def map_f(f):
        def run_20():
            app.setFolder(f)
            sync()
        return {"label": app.FOLDERS[f], "checked": folderIs(f), "icon": "yz-" + f, "run": run_20}
    return Object.keys(app.FOLDERS).map(map_f)
def menu_4():
    def run_21():
        return OS.setLayout("office")
    def run_22():
        return OS.setLayout("classic")
    return [{"label": "Outlook", "checked": True, "icon": "layout", "run": run_21}, {"label": "Yuzu Classic", "icon": "sparkle", "run": run_22}]
def map_f_2(f):
    def run_23():
        app.setFolder(f)
        sync()
    def checked_2():
        return folderIs(f)
    return {"big": True, "icon": "yz-" + f, "label": app.FOLDERS[f], "run": run_23, "checked": checked_2}
def run_24():
    return OS.dialog("Yuzu tips", "<p class=\"os-dlg-text\">Every message supports Keydown, so **bold**, =B=gel orbs=B= and #R(color ink) all work right in the body! Star a message to find it fast later, and Export .YZ any time to back up your whole mailbox! Reply, Forward and Delete work from the reading pane too!</p>", [{"label": "Got it!", "primary": True, "value": True}])
tabs = [{"id": "home", "label": "Home", "groups": [{"label": "New", "items": [{"big": True, "icon": "newDoc", "label": "New\nMessage", "run": run_6}]}, {"label": "Account", "items": [{"big": True, "icon": "user", "label": "Account", "menu": menu_2}, {"big": True, "icon": "reset", "label": "Sync", "run": run_15}]}, {"label": "Respond", "items": [{"big": True, "icon": "reply", "label": "Reply", "run": run_16}, {"stack": [{"sm": True, "icon": "yz-forward", "label": "Forward", "run": run_17}]}]}, {"label": "Manage", "items": [{"big": True, "icon": "star", "label": "Star", "run": run_18}, {"big": True, "icon": "trash", "label": "Delete", "run": run_19}]}, {"label": "Folders", "items": [{"big": True, "icon": "yz-inbox", "label": "Folder", "menu": menu_3}]}, {"label": "Layout", "items": [{"big": True, "icon": "layout", "label": "Layout", "menu": menu_4}]}]}, {"id": "view", "label": "View", "groups": [{"label": "Show", "items": Object.keys(app.FOLDERS).map(map_f_2)}]}, {"id": "help", "label": "Help", "groups": [{"label": "Tips", "items": [{"big": True, "icon": "help", "label": "Quick\nTips", "run": run_24}]}]}]
def editor_2():
    return None
def title_2():
    return app.state.account.email if app.state.account else "Not signed in"
def run_25():
    return app.openCompose()
def run_26():
    app.exportYZ()
    OS.flashSaved("Saved!")
def status_2():
    return ["<b>" + OS.esc(app.state.account.email) + "</b>" + ("" if app.online() else " (sign in again)") if app.state.account else "Not signed in", "<b>" + app.inFolder("inbox").length + "</b> in Inbox", "<b>" + app.unreadCount("inbox") + "</b> unread", "Folder <b>" + OS.esc(app.FOLDERS[app.state.folder]) + "</b>"]
def map_f_3(f):
    def run_27():
        app.setFolder(f)
        sync()
    def active_2():
        return folderIs(f)
    return {"icon": "yz-" + f, "title": app.FOLDERS[f], "run": run_27, "active": active_2}
def search_extra(q):
    def keep_m_2(m):
        return m.folder != "trash"
    def keep_m_3(m):
        return (m.subject or "").toLowerCase().includes(q) or (m.from or "").toLowerCase().includes(q)
    def map_m(m):
        def run_28():
            app.setFolder(m.folder)
            app.openEmail(m.id)
            sync()
        return {"label": "\"" + (m.subject or "(No subject)") + "\" from " + app.nameOf(m.from), "icon": "mail", "where": "Messages", "it": {"run": run_28}}
    return app.emails().filter(keep_m_2).filter(keep_m_3).slice(0, 6).map(map_m)
OS.init({"app": "Yuzu", "officeName": "Outlook", "kind": "mail", "key": "yuzu", "icon": "favicon-96.png", "officeHint": "A blue ribbon with Home, View and Help tabs, a File screen and search, like Outlook!", "classicHint": "The original Yuzu: a blue glass sidebar, gel buttons and a simple inbox!", "classicToast": "Yuzu Classic: blue glass and gel!", "nova": True, "theme": {"accent": "#0065ff", "accent-d": "#0048bf", "accent-l": "#dbe9ff", "title": "#0052cc", "gel1": "#4d94ff", "gel2": "#0065ff", "gel-border": "#a3c7ff", "gel-glow": "rgba(0, 101, 255, 0.45)", "glow": "rgba(219, 233, 255, 0.9)", "thumb-bg": "#001a4d"}, "editor": editor_2, "title": title_2, "qat": [{"icon": "newDoc", "title": "New message", "run": run_25}, {"icon": "save", "title": "Export .YZ", "run": run_26}], "tabs": tabs, "backstage": backstage, "status": status_2, "views": Object.keys(app.FOLDERS).map(map_f_3), "searchExtra": search_extra})
# Yuzu Classic gets a Layout button too, right in its sidebar!
stack = document.querySelector(".yz-sidebar .yz-sidebar-actions")
if stack:
    b = document.createElement("button")
    b.type = "button"
    b.className = "yz-btn yz-layout-btn"
    b.innerHTML = app.ico("layout") + "<span>Layout</span>"
    def on_click():
        box = document.createElement("div")
        box.innerHTML = "<p class=\"os-dlg-text\">Pick a layout! Your mailbox stays exactly the same!</p>"
        box.appendChild(OS.layoutCards())
        OS.dialog("Layout — Outlook or Yuzu Classic", box, [{"label": "Done", "primary": True, "value": True}], {"cls": "yz-layout-dlg"})
        setTimeout(OS.syncLayoutCards, 0)
    b.addEventListener("click", on_click)
    stack.appendChild(b)
# The folder list, the subject line, the star and the counts all follow every redraw!
app.renderHooks.push(sync)
window.YuzuOutlook = {}
