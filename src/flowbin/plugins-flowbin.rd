# radix: js
# Flowbin plugins: the Flowbin side of Radii Plugins (radii-plugins.js). Plugins get api.flowbin to read and change the workspace,
# plus the shared api.command / api.on / api.storage. Their commands also show in the Ctrl K palette. Uncopyright.
def _cbbifg_1(root):
    js("'use strict'")
    R = root.RadiiPlugins
    FB = root.Flowbin
    UI = FB and FB.ui
    if (not R) or (not FB):
        return
    EX = [{"name": "Daily note", "about": "A command that makes a page for today (or opens it if it exists).", "code": "// ==Plugin==\n// @name Daily note\n// @description A page for today, one command away\n// @version 1.0\n// @license = Unlicense\n// ==/Plugin==\napi.command({ label: \"Open today's note\", run: function () {\n  var title = \"Notes \" + new Date().toISOString().slice(0, 10);\n  var f = api.flowbin.pages().filter(function (p) { return p.title === title; })[0];\n  var p = f || api.flowbin.createPage({ title: title, body: \"# \" + title + \"\\n\\n\" });\n  api.flowbin.open(p.id);\n} });"}, {"name": "Page count", "about": "Tells you how many pages and databases you have.", "code": "// ==Plugin==\n// @name Page count\n// @description How many pages and databases are in the workspace\n// @version 1.0\n// @license = Unlicense\n// ==/Plugin==\napi.command({ label: \"How many pages do I have?\", run: function () {\n  var all = api.flowbin.pages();\n  var dbs = all.filter(function (p) { return p.type === \"database\"; }).length;\n  api.toast(all.length + \" items: \" + (all.length - dbs) + \" pages and \" + dbs + \" databases\");\n} });"}, {"name": "Page created log", "about": "Shows a toast whenever you make a new page (shows how events work).", "code": "// ==Plugin==\n// @name Page created log\n// @description Toast on new pages\n// @version 1.0\n// @license = Unlicense\n// ==/Plugin==\napi.on(\"change\", function (info) {\n  if (info && info.kind === \"page-new\") api.toast(\"New page: \" + (info.title || \"Untitled\"));\n});"}]
    # presets: ready-made plugins written in PluginScript
    js(r"""var PRESETS = [
    { name: 'Productivity pack', tag: 'more tools', about: 'Today\'s note, quick tasks, a weekly review, meeting notes and an inbox you add to from anywhere.', code: String.raw`# ==Plugin==
# @name Productivity pack
# @description Daily note, quick task, weekly review, meeting notes, inbox
# @version 1.0
# @license = Unlicense
# ==/Plugin==

helping Flowbin

def find_page(title):
    for p in pages():
        if p.title == title:
            return p
    return None

@command("Open today's note")
def daily():
    title = "Notes " + today()
    page = find_page(title)
    if page is None:
        page = create_page(title, body="# " + title + "\n\n## Plan\n- \n\n## Notes\n\n")
    open_page(page.id)

@command("Quick task...")
def quick_task():
    name = ask("What do you need to do?")
    if name is not None and name.strip() != "":
        due = ask("Due date (like 2026-12-31, or leave empty)", "")
        add_task(name.strip(), due if due else None)
        toast("Task added!")

@command("New weekly review page")
def weekly():
    page = create_page("Weekly review " + today(), body="# Weekly review " + today() + "\n\n## What went well\n- \n\n## What was hard\n- \n\n## Next week\n- [ ] \n")
    open_page(page.id)

@command("New meeting notes page...")
def meeting():
    title = ask("Meeting title", "Team sync")
    if title is not None:
        page = create_page(title + " " + today(), body="# " + title + "\n" + today() + "\n\n## Who was there\n- \n\n## Agenda\n1. \n\n## Decisions\n- \n\n## Actions\n- [ ] \n")
        open_page(page.id)

@command("Add a line to the Inbox page...")
def inbox():
    line = ask("Add to your Inbox")
    if line is not None and line.strip() != "":
        page = find_page("Inbox")
        if page is None:
            page = create_page("Inbox", body="# Inbox\n\n")
        update_page(page.id, body=page.body + "- " + line.strip() + "\n")
        toast("Added to the Inbox!")
` },
    { name: 'Page tools', tag: 'more tools', about: 'Duplicate the open page, make sub-pages from a list, count words, find pages with no text, and list your tags.', code: String.raw`# ==Plugin==
# @name Page tools
# @description Work with the open page and with many pages at once
# @version 1.0
# @license = Unlicense
# ==/Plugin==

helping Flowbin

@command("Duplicate this page")
def duplicate():
    page = current_page()
    if page is None:
        toast("Open a page first!")
        return
    copy = duplicate_page(page.id)
    toast("Copied!")
    open_page(copy.id)

@command("Make sub-pages from a list...")
def subpages():
    page = current_page()
    if page is None:
        toast("Open a page first!")
        return
    names = ask("One page title per line, separated by commas")
    if names is None:
        return
    made = 0
    for n in names.split(","):
        n = n.strip()
        if n != "":
            create_page(n, parent=page.id)
            made += 1
    toast("Made " + str(made) + " sub-pages!")

@command("Count words on this page")
def count():
    page = current_page()
    if page is None or page.body is None:
        toast("Open a page first!")
        return
    words = len(page.body.split())
    toast(str(words) + " words, about " + str(max(1, round(words / 220))) + " min to read")

@command("Which pages are empty?")
def empty_pages():
    empty = [p.title for p in pages() if p.type == "page" and (p.body is None or p.body.strip() == "")]
    if len(empty) == 0:
        toast("No empty pages!")
    else:
        dialog("Empty pages", "\n".join(empty))

@command("List my tags")
def tags():
    seen = {}
    for p in pages():
        for t in (p.tags or []):
            seen[t] = seen.get(t, 0) + 1
    if len(seen) == 0:
        toast("No tags yet!")
    else:
        dialog("Tags", "\n".join(["#" + k + "  (" + str(v) + ")" for k, v in seen.items()]))
` }
  ];""")
    declare PRESETS
    def _cbbifg_2():
        return PRESETS
    def _cbbifg_3():
        def _cbbifg_4():
            m = regex("^#\\/p\\/([^/?]+)", "").exec(location.hash or "")
            return m[1] if m else None
        hashId = _cbbifg_4
        def _cbbifg_5():
            def _cbbifg_6(x):
                return not x.trashed
            return Object.values(FB.pages()).filter(_cbbifg_6)
        def _cbbifg_7(id):
            return FB.get(id) or None
        def _cbbifg_8():
            id = hashId()
            return (FB.get(id) or None) if id else None
        def _cbbifg_9(title, o):
            o = o or {}
            return FB.createPage({"title": String(title), "body": o.body or "", "parent": o.parent or None, "icon": o.icon or ""})
        def _cbbifg_10(id, o):
            return FB.updatePage(id, o or {})
        def _cbbifg_11(id):
            location.hash = "#/p/" + id
            return None
        def _cbbifg_12(id):
            return FB.duplicate(id)
        def _cbbifg_13(q):
            return FB.search(String(q or " "), 30)
        def _cbbifg_14(name, due):
            db = FB.ensureTasks()
            row = {"Name": String(name)}
            if due:
                row.Due = String(due)
            FB.addRows(db.id, [row])
            return None
        def _cbbifg_15(dbId, rows):
            return FB.addRows(dbId, rows or [])
        return {"pages": _cbbifg_5, "get_page": _cbbifg_7, "current_page": _cbbifg_8, "create_page": _cbbifg_9, "update_page": _cbbifg_10, "open_page": _cbbifg_11, "duplicate_page": _cbbifg_12, "search": _cbbifg_13, "add_task": _cbbifg_14, "add_rows": _cbbifg_15}
    def _cbbifg_16(m):
        if UI and UI.toast:
            UI.toast(m)
    def _cbbifg_17():
        return EX
    def _cbbifg_18():
        return "api.flowbin: pages() (not in the trash), get(id), createPage({title, body, parent}), updatePage(id, patch), open(id), search(text), addRows(databaseId, rows). Events (api.on): \"change\". Commands also appear in Ctrl K."
    def _cbbifg_19():
        def _cbbifg_20():
            def _cbbifg_21(p):
                return not p.trashed
            return Object.values(FB.pages()).filter(_cbbifg_21)
        def _cbbifg_22(id):
            return FB.get(id)
        def _cbbifg_23(o):
            return FB.createPage(o or {})
        def _cbbifg_24(id, patch):
            return FB.updatePage(id, patch or {})
        def _cbbifg_25(id):
            location.hash = "#/p/" + id
        def _cbbifg_26(q, n):
            return FB.search(String(q or " "), n or 20)
        def _cbbifg_27(dbId, rows):
            return FB.addRows(dbId, rows or [])
        return {"flowbin": {"pages": _cbbifg_20, "get": _cbbifg_22, "createPage": _cbbifg_23, "updatePage": _cbbifg_24, "open": _cbbifg_25, "search": _cbbifg_26, "addRows": _cbbifg_27}}
    R.init("flowbin", {"presets": _cbbifg_2, "script": _cbbifg_3, "toast": _cbbifg_16, "examples": _cbbifg_17, "docs": _cbbifg_18, "api": _cbbifg_19})
    def _cbbifg_28(kind, info):
        R.emit("flowbin", "change", Object.assign({"kind": kind}, ({"id": info.id, "title": info.title} if info.id else info) if (info and ((typeof(info)) == "object")) else {}))
    FB.subscribe(_cbbifg_28)
    def _cbbifg_29():
        R.openManager("flowbin")
    root.FlowbinPlugins = {"open": _cbbifg_29}
_cbbifg_1(window)
