# radix: js strict wrap
# Formly's Forms layout! A violet ribbon (Home, Share, Help), a File screen for .kfe / .kfv / .kfa
# files and a status bar, on top of Formly's own builder. Formly Classic stays one click away!
# (The ribbon itself is the shared office-shell.js!)
app = window.Formly
OS = window.OfficeShell
if not app or not OS:
    return
def greet():
    h = Date().getHours()
    return "Good morning" if h < 12 else ("Good afternoon" if h < 18 else "Good evening")
FIELD_KINDS = [["text", "Short Answer", "pen"], ["textarea", "Paragraph", "page"], ["select", "Dropdown", "tag"], ["chip", "Chip Choice", "bubble"], ["optrow", "Option Row", "aCenter"], ["rating", "Star Rating", "star"], ["checkbox", "Checkbox", "check"]]
def stats():
    fs = app.fields()
    def keep_f(f):
        return f.value != undefined and f.value is not null and f.value != "" and f.value != False
    return {"n": fs.length, "answered": fs.filter(keep_f).length}
def plural(n, word):
    return n + " " + word + ("s" if n != 1 else "")
def sync():
    return OS.sync()
def addField(type):
    if app.locked():
        app.addField(type)
        return
    if not app.builder():
        app.setMode("builder")
    app.addField(type)
    sync()
    def later():
        last = app.$("form-fields-list") and app.$("form-fields-list").lastElementChild
        if last:
            last.scrollIntoView({"block": "nearest", "behavior": "smooth"})
    setTimeout(later, 30)
# a view-only (.kfv) form greys out everything that would edit it
def lockedOut():
    return app.locked()
def fieldMenu():
    def map_2([t, label, icon]):
        def run_2():
            return addField(t)
        return {"label": label, "icon": icon, "disabled": lockedOut, "run": run_2}
    return FIELD_KINDS.map(map_2)
def setMode(m):
    app.setMode(m)
    sync()
def askReset():
    def then_ok(ok):
        if ok:
            if window.RadiiDocs:
                RadiiDocs.archive()
            app.resetForm()
            OS.toast("A fresh form!")
    return OS.confirm("New Form", "Start a blank form? The one you have now is kept in File > Documents!", "New Form").then(then_ok)
def cards(items):
    return OS.bsCards(items)
def openFile():
    return app.$("btn-upload-file").click()
def render_2(b):
    b.innerHTML = "<h1>" + greet() + "!</h1>"
    def run_3():
        OS.closeBackstage()
        askReset()
    def run_4():
        OS.closeBackstage()
        openFile()
    b.appendChild(cards([{"label": "New form", "hint": "Start with a blank builder!", "icon": "newDoc", "run": run_3}, {"label": "Open a form", "hint": "A .kfe, .kfv or .kfa file!", "icon": "folder", "run": run_4}, {"label": "Download editable", "hint": "A .kfe others can edit!", "icon": "save", "run": app.downloadKfe}]))
    b.insertAdjacentHTML("beforeend", "<h2>This form</h2><div class=\"bb-bs-doc fm-bs-doc\"><img src=\"favicon.svg\" alt=\"\"><div><b>" + OS.esc(app.form().title or "Untitled Form") + "</b><span>" + plural(stats().n, "field") + " · saved automatically in this browser!</span></div></div>")
def render_3(b):
    b.innerHTML = "<h1>Open</h1>"
    def run_5():
        OS.closeBackstage()
        openFile()
    b.appendChild(cards([{"label": "Browse…", "hint": ".kfe (editable), .kfv (viewable) or .kfa (answers)!", "icon": "folder", "run": run_5}]))
def render_4(b):
    b.innerHTML = "<h1>Export</h1>"
    b.appendChild(cards([{"label": "Editable (.kfe)", "hint": "The full form, still editable!", "icon": "save", "run": app.downloadKfe}, {"label": "Viewable (.kfv)", "hint": "Fill-in only, to send to people!", "icon": "download", "run": app.downloadKfv}, {"label": "Answers (.kfa)", "hint": "The answers filled in so far!", "icon": "check", "run": app.exportKfa}]))
def render_5(b):
    s = stats()
    b.innerHTML = "<h1>Info</h1><table class=\"bb-wc\"><tr><td>Fields</td><td><b>" + s.n + "</b></td></tr><tr><td>Answered</td><td><b>" + s.answered + "</b></td></tr><tr><td>Mode</td><td><b>" + OS.esc(app.mode()) + "</b></td></tr></table>"
backstage = [{"id": "home", "label": "Home", "icon": "home", "render": render_2}, {"id": "open", "label": "Open", "icon": "folder", "render": render_3}, {"id": "export", "label": "Export", "icon": "export", "render": render_4}, {"id": "info", "label": "Info", "icon": "info", "render": render_5}]
def run_6():
    return addField("text")
def run_7():
    return addField("text")
def run_8():
    return addField("textarea")
def run_9():
    return addField("select")
def run_10():
    return addField("chip")
def run_11():
    return addField("optrow")
def run_12():
    return addField("rating")
def run_13():
    return addField("checkbox")
def run_14():
    return setMode("builder")
def run_15():
    return setMode("view")
def checked_2():
    return app.mode() == "view"
def menu_2():
    def run_16():
        return OS.setLayout("office")
    def run_17():
        return OS.setLayout("classic")
    return [{"label": "Forms", "checked": True, "icon": "layout", "run": run_16}, {"label": "Formly Classic", "icon": "sparkle", "run": run_17}]
def run_18():
    if window.RadiiCollab:
        window.RadiiCollab.open("people")
def run_19():
    return OS.dialog("Keydown Guide", "<div class=\"fm-kd-guide\">" + kdBuildGuideHTML() + "</div>", [{"label": "Done!", "primary": True, "value": True}])
def run_20():
    return OS.dialog("Formly tips", "<p class=\"os-dlg-text\">Add fields, type their questions, and use Keydown like <code>#G#Your Name#</code> or <code>%3%B%Gel Halo%##</code> for glossy labels (Keydown Guide shows them all)! Preview shows what a visitor sees. Share &amp; Chat lets everyone build the form together, and each form has its own ID in the link (<code>?file=…</code>)!</p>", [{"label": "Got it!", "primary": True, "value": True}])
tabs = [{"id": "home", "label": "Home", "groups": [{"label": "Form", "items": [{"big": True, "icon": "newDoc", "label": "New\nForm", "run": askReset}, {"big": True, "icon": "plus", "label": "Add\nField", "title": "Short answer, paragraph, dropdown, chips, option row, rating, checkbox!", "disabled": lockedOut, "run": run_6, "menu": fieldMenu}]}, {"label": "Fields", "items": [{"rows": [[{"sm": True, "icon": "pen", "label": "Short", "disabled": lockedOut, "run": run_7}, {"sm": True, "icon": "page", "label": "Paragraph", "disabled": lockedOut, "run": run_8}, {"sm": True, "icon": "tag", "label": "Dropdown", "disabled": lockedOut, "run": run_9}], [{"sm": True, "icon": "bubble", "label": "Chips", "disabled": lockedOut, "run": run_10}, {"sm": True, "icon": "aCenter", "label": "Option Row", "disabled": lockedOut, "run": run_11}, {"sm": True, "icon": "star", "label": "Rating", "disabled": lockedOut, "run": run_12}, {"sm": True, "icon": "check", "label": "Checkbox", "disabled": lockedOut, "run": run_13}]]}]}, {"label": "Mode", "items": [{"big": True, "icon": "pen", "label": "Builder", "disabled": lockedOut, "run": run_14, "checked": app.builder}, {"big": True, "icon": "eye", "label": "Preview", "title": "Fill the form out like a visitor!", "run": run_15, "checked": checked_2}]}, {"label": "Layout", "items": [{"big": True, "icon": "layout", "label": "Layout", "menu": menu_2}]}]}, {"id": "share", "label": "Share", "groups": [{"label": "Live", "items": [{"big": True, "icon": "user", "label": "Share &\nChat", "title": "Build the form together, live!", "disabled": lockedOut, "run": run_18}]}, {"label": "Send", "items": [{"big": True, "icon": "save", "label": "Editable\n.kfe", "disabled": lockedOut, "run": app.downloadKfe}, {"big": True, "icon": "download", "label": "Viewable\n.kfv", "run": app.downloadKfv}, {"big": True, "icon": "check", "label": "Answers\n.kfa", "run": app.exportKfa}]}, {"label": "Open", "items": [{"big": True, "icon": "folder", "label": "Open\nFile", "run": openFile}]}]}, {"id": "help", "label": "Help", "groups": [{"label": "Keydown", "items": [{"big": True, "icon": "sparkle", "label": "Keydown\nGuide", "title": "Every Keydown style you can type in a label!", "run": run_19}]}, {"label": "Tips", "items": [{"big": True, "icon": "help", "label": "Quick\nTips", "run": run_20}]}]}]
def editor_2():
    return None
def title_2():
    return app.form().title or "Untitled Form"
def rename_2(n):
    app.state.form = Object.assign({}, app.state.form, {"title": n})
    input = app.$("form-title-input")
    if input:
        input.value = n
    app.save()
def run_21():
    if app.downloadKfe():
        OS.flashSaved("Saved!")
def run_22():
    return addField("text")
def run_23():
    return setMode("view" if app.builder() else "builder")
def status_2():
    s = stats()
    return [plural(s.n, "field"), "<b>" + OS.esc("Builder" if app.builder() else ("Preview" if app.mode() == "view" else "Answers")) + "</b>", s.answered + " answered"]
def run_24():
    return setMode("builder")
def run_25():
    return setMode("view")
def active_2():
    return app.mode() == "view"
OS.init({"app": "Formly", "officeName": "Forms", "kind": "word", "key": "formly", "icon": "favicon.svg", "officeHint": "A violet ribbon with fields, preview, a Keydown Guide, a File screen and a status bar, like Forms!", "classicHint": "The original Formly: violet glass sidebar and gel buttons!", "classicToast": "Formly Classic: violet glass and gel!", "nova": True, "theme": {"accent": "#8b5cf6", "accent-d": "#6d3fe0", "accent-l": "#ede9fe", "title": "#7c4ff0", "gel1": "#c4b5fd", "gel2": "#8b5cf6", "gel-border": "#ddd6fe", "gel-glow": "rgba(139, 92, 246, 0.45)", "glow": "rgba(237, 233, 254, 0.9)", "thumb-bg": "#2e1065"}, "editor": editor_2, "title": title_2, "rename": rename_2, "qat": [{"icon": "save", "title": "Download editable (.kfe)", "run": run_21}, {"icon": "plus", "title": "Add a field", "disabled": lockedOut, "run": run_22}, {"icon": "eye", "title": "Preview / Builder", "run": run_23}], "tabs": tabs, "backstage": backstage, "status": status_2, "views": [{"icon": "pen", "title": "Builder", "run": run_24, "active": app.builder}, {"icon": "eye", "title": "Preview", "run": run_25, "active": active_2}], "onLayout": sync})
# Formly Classic gets a Layout button too!
stack = document.querySelector(".aero-sidebar .pad-selection-stack")
if stack:
    b = document.createElement("button")
    b.type = "button"
    b.className = "pad-toggle-btn fm-classic-layout"
    b.textContent = "🧩 Layout"
    def on_click():
        box = document.createElement("div")
        box.innerHTML = "<p class=\"os-dlg-text\">Pick a layout! Your form stays exactly the same!</p>"
        box.appendChild(OS.layoutCards())
        OS.dialog("Layout — Forms or Formly Classic", box, [{"label": "Done", "primary": True, "value": True}], {"cls": "fm-layout-dlg"})
        setTimeout(OS.syncLayoutCards, 0)
    b.addEventListener("click", on_click)
    stack.appendChild(b)
app.renderHooks.push(sync)
