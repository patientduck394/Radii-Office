# radix: js wrap
# Formly's Forms layout! A violet ribbon (Home, Share, Help), a File screen for .kfe / .kfv / .kfa
# files and a status bar, on top of Formly's own builder. Formly Classic stays one click away!
# (The ribbon itself is the shared office-shell.js!)
js("'use strict'")
app = window.Formly
OS = window.OfficeShell
if (not app) or (not OS):
    return
def greet():
    h = new Date().getHours()
    return "Good morning" if (h < 12) else ("Good afternoon" if (h < 18) else "Good evening")
FIELD_KINDS = [["text", "Short Answer", "pen"], ["textarea", "Paragraph", "page"], ["select", "Dropdown", "tag"], ["chip", "Chip Choice", "bubble"], ["optrow", "Option Row", "aCenter"], ["rating", "Star Rating", "star"], ["checkbox", "Checkbox", "check"]]
def stats():
    fs = app.fields()
    return {"n": fs.length, "answered": fs.filter(lambda f: (((f.value != undefined) and (f.value is not null)) and (f.value != "")) and (f.value != False)).length}
plural = lambda n, word: ((n + " ") + word) + ("s" if (n != 1) else "")
sync = lambda: OS.sync()
def addField(type):
    if app.locked():
        app.addField(type)
        return
    if not app.builder():
        app.setMode("builder")
    app.addField(type)
    sync()
    @arrow
    def _cbbmko_1():
        last = app.$("form-fields-list") and app.$("form-fields-list").lastElementChild
        if last:
            last.scrollIntoView({"block": "nearest", "behavior": "smooth"})
    setTimeout(_cbbmko_1, 30)
# a view-only (.kfv) form greys out everything that would edit it
lockedOut = lambda: app.locked()
js(r"""const fieldMenu = () => FIELD_KINDS.map(([t, label, icon]) => ({ label: label, icon: icon, disabled: lockedOut, run: () => addField(t) }));""")
declare fieldMenu
@arrow
def _cbbmko_2(m):
    app.setMode(m)
    sync()
setMode = _cbbmko_2
@arrow
def _cbbmko_4():
    @arrow
    def _cbbmko_5(ok):
        if ok:
            if window.RadiiDocs:
                RadiiDocs.archive()
            app.resetForm()
            OS.toast("A fresh form!")
    return OS.confirm("New Form", "Start a blank form? The one you have now is kept in File > Documents!", "New Form").then(_cbbmko_5)
askReset = _cbbmko_4
cards = lambda items: OS.bsCards(items)
openFile = lambda: app.$("btn-upload-file").click()
@arrow
def _cbbmko_6(b):
    b.innerHTML = ("<h1>" + greet()) + "!</h1>"
    @arrow
    def _cbbmko_7():
        OS.closeBackstage()
        askReset()
    @arrow
    def _cbbmko_8():
        OS.closeBackstage()
        openFile()
    b.appendChild(cards([{"label": "New form", "hint": "Start with a blank builder!", "icon": "newDoc", "run": _cbbmko_7}, {"label": "Open a form", "hint": "A .kfe, .kfv or .kfa file!", "icon": "folder", "run": _cbbmko_8}, {"label": "Download editable", "hint": "A .kfe others can edit!", "icon": "save", "run": app.downloadKfe}]))
    b.insertAdjacentHTML("beforeend", ((("<h2>This form</h2><div class=\"bb-bs-doc fm-bs-doc\"><img src=\"favicon.svg\" alt=\"\"><div><b>" + OS.esc(app.form().title or "Untitled Form")) + "</b><span>") + plural(stats().n, "field")) + " · saved automatically in this browser!</span></div></div>")
@arrow
def _cbbmko_9(b):
    b.innerHTML = "<h1>Open</h1>"
    @arrow
    def _cbbmko_10():
        OS.closeBackstage()
        openFile()
    b.appendChild(cards([{"label": "Browse…", "hint": ".kfe (editable), .kfv (viewable) or .kfa (answers)!", "icon": "folder", "run": _cbbmko_10}]))
@arrow
def _cbbmko_11(b):
    b.innerHTML = "<h1>Export</h1>"
    b.appendChild(cards([{"label": "Editable (.kfe)", "hint": "The full form, still editable!", "icon": "save", "run": app.downloadKfe}, {"label": "Viewable (.kfv)", "hint": "Fill-in only, to send to people!", "icon": "download", "run": app.downloadKfv}, {"label": "Answers (.kfa)", "hint": "The answers filled in so far!", "icon": "check", "run": app.exportKfa}]))
@arrow
def _cbbmko_12(b):
    s = stats()
    b.innerHTML = ((((("<h1>Info</h1><table class=\"bb-wc\"><tr><td>Fields</td><td><b>" + s.n) + "</b></td></tr><tr><td>Answered</td><td><b>") + s.answered) + "</b></td></tr><tr><td>Mode</td><td><b>") + OS.esc(app.mode())) + "</b></td></tr></table>"
backstage = [{"id": "home", "label": "Home", "icon": "home", "render": _cbbmko_6}, {"id": "open", "label": "Open", "icon": "folder", "render": _cbbmko_9}, {"id": "export", "label": "Export", "icon": "export", "render": _cbbmko_11}, {"id": "info", "label": "Info", "icon": "info", "render": _cbbmko_12}]
@arrow
def _cbbmko_13():
    if window.RadiiCollab:
        window.RadiiCollab.open("people")
tabs = [{"id": "home", "label": "Home", "groups": [{"label": "Form", "items": [{"big": True, "icon": "newDoc", "label": "New\nForm", "run": askReset}, {"big": True, "icon": "plus", "label": "Add\nField", "title": "Short answer, paragraph, dropdown, chips, option row, rating, checkbox!", "disabled": lockedOut, "run": lambda: addField("text"), "menu": fieldMenu}]}, {"label": "Fields", "items": [{"rows": [[{"sm": True, "icon": "pen", "label": "Short", "disabled": lockedOut, "run": lambda: addField("text")}, {"sm": True, "icon": "page", "label": "Paragraph", "disabled": lockedOut, "run": lambda: addField("textarea")}, {"sm": True, "icon": "tag", "label": "Dropdown", "disabled": lockedOut, "run": lambda: addField("select")}], [{"sm": True, "icon": "bubble", "label": "Chips", "disabled": lockedOut, "run": lambda: addField("chip")}, {"sm": True, "icon": "aCenter", "label": "Option Row", "disabled": lockedOut, "run": lambda: addField("optrow")}, {"sm": True, "icon": "star", "label": "Rating", "disabled": lockedOut, "run": lambda: addField("rating")}, {"sm": True, "icon": "check", "label": "Checkbox", "disabled": lockedOut, "run": lambda: addField("checkbox")}]]}]}, {"label": "Mode", "items": [{"big": True, "icon": "pen", "label": "Builder", "disabled": lockedOut, "run": lambda: setMode("builder"), "checked": app.builder}, {"big": True, "icon": "eye", "label": "Preview", "title": "Fill the form out like a visitor!", "run": lambda: setMode("view"), "checked": lambda: app.mode() == "view"}]}, {"label": "Layout", "items": [{"big": True, "icon": "layout", "label": "Layout", "menu": lambda: [{"label": "Forms", "checked": True, "icon": "layout", "run": lambda: OS.setLayout("office")}, {"label": "Formly Classic", "icon": "sparkle", "run": lambda: OS.setLayout("classic")}]}]}]}, {"id": "share", "label": "Share", "groups": [{"label": "Live", "items": [{"big": True, "icon": "user", "label": "Share &\nChat", "title": "Build the form together, live!", "disabled": lockedOut, "run": _cbbmko_13}]}, {"label": "Send", "items": [{"big": True, "icon": "save", "label": "Editable\n.kfe", "disabled": lockedOut, "run": app.downloadKfe}, {"big": True, "icon": "download", "label": "Viewable\n.kfv", "run": app.downloadKfv}, {"big": True, "icon": "check", "label": "Answers\n.kfa", "run": app.exportKfa}]}, {"label": "Open", "items": [{"big": True, "icon": "folder", "label": "Open\nFile", "run": openFile}]}]}, {"id": "help", "label": "Help", "groups": [{"label": "Keydown", "items": [{"big": True, "icon": "sparkle", "label": "Keydown\nGuide", "title": "Every Keydown style you can type in a label!", "run": lambda: OS.dialog("Keydown Guide", ("<div class=\"fm-kd-guide\">" + kdBuildGuideHTML()) + "</div>", [{"label": "Done!", "primary": True, "value": True}])}]}, {"label": "Tips", "items": [{"big": True, "icon": "help", "label": "Quick\nTips", "run": lambda: OS.dialog("Formly tips", "<p class=\"os-dlg-text\">Add fields, type their questions, and use Keydown like <code>#G#Your Name#</code> or <code>%3%B%Gel Halo%##</code> for glossy labels (Keydown Guide shows them all)! Preview shows what a visitor sees. Share &amp; Chat lets everyone build the form together, and each form has its own ID in the link (<code>?file=…</code>)!</p>", [{"label": "Got it!", "primary": True, "value": True}])}]}]}]
@arrow
def _cbbmko_14(n):
    app.state.form = Object.assign({}, app.state.form, {"title": n})
    input = app.$("form-title-input")
    if input:
        input.value = n
    app.save()
@arrow
def _cbbmko_15():
    if app.downloadKfe():
        OS.flashSaved("Saved!")
@arrow
def _cbbmko_16():
    s = stats()
    return [plural(s.n, "field"), ("<b>" + OS.esc("Builder" if app.builder() else ("Preview" if (app.mode() == "view") else "Answers"))) + "</b>", s.answered + " answered"]
OS.init({"app": "Formly", "officeName": "Forms", "kind": "word", "key": "formly", "icon": "favicon.svg", "officeHint": "A violet ribbon with fields, preview, a Keydown Guide, a File screen and a status bar, like Forms!", "classicHint": "The original Formly: violet glass sidebar and gel buttons!", "classicToast": "Formly Classic: violet glass and gel!", "nova": True, "theme": {"accent": "#8b5cf6", "accent-d": "#6d3fe0", "accent-l": "#ede9fe", "title": "#7c4ff0", "gel1": "#c4b5fd", "gel2": "#8b5cf6", "gel-border": "#ddd6fe", "gel-glow": "rgba(139, 92, 246, 0.45)", "glow": "rgba(237, 233, 254, 0.9)", "thumb-bg": "#2e1065"}, "editor": lambda: None, "title": lambda: app.form().title or "Untitled Form", "rename": _cbbmko_14, "qat": [{"icon": "save", "title": "Download editable (.kfe)", "run": _cbbmko_15}, {"icon": "plus", "title": "Add a field", "disabled": lockedOut, "run": lambda: addField("text")}, {"icon": "eye", "title": "Preview / Builder", "run": lambda: setMode("view" if app.builder() else "builder")}], "tabs": tabs, "backstage": backstage, "status": _cbbmko_16, "views": [{"icon": "pen", "title": "Builder", "run": lambda: setMode("builder"), "active": app.builder}, {"icon": "eye", "title": "Preview", "run": lambda: setMode("view"), "active": lambda: app.mode() == "view"}], "onLayout": sync})
# Formly Classic gets a Layout button too!
stack = document.querySelector(".aero-sidebar .pad-selection-stack")
if stack:
    const b = document.createElement("button")
    b.type = "button"
    b.className = "pad-toggle-btn fm-classic-layout"
    b.textContent = "🧩 Layout"
    @arrow
    def _cbbmko_17():
        box = document.createElement("div")
        box.innerHTML = "<p class=\"os-dlg-text\">Pick a layout! Your form stays exactly the same!</p>"
        box.appendChild(OS.layoutCards())
        OS.dialog("Layout — Forms or Formly Classic", box, [{"label": "Done", "primary": True, "value": True}], {"cls": "fm-layout-dlg"})
        setTimeout(OS.syncLayoutCards, 0)
    b.addEventListener("click", _cbbmko_17)
    stack.appendChild(b)
app.renderHooks.push(sync)
