# radix: js
# Flowbin tools (Unlicense / CC0): every action the AI can take, described for Claude's tool calling AND runnable by workflows.
# run(name, input) always returns a plain object; { error } when something is wrong, so the AI can read the problem and try again.
def _cbxptp_1(root):
    js("'use strict'")
    FB = root.Flowbin
    @arrow
    def _cbxptp_2(s, n):
        s = String("" if (s == None) else s)
        return (((s.slice(0, n) + "\n... (cut, ") + (s.length - n)) + " more characters; read again with a smaller part if you need it)") if (s.length > n) else s
    clip = _cbxptp_2
    pageInfo = lambda p: {"id": p.id, "title": p.title, "type": p.type, "icon": p.icon or undefined, "parent": p.parent or undefined, "rows": p.rows.length if (p.type == "database") else undefined, "updated": new Date(p.updated).toISOString()}
    tree = lambda parent, depth: FB.children(parent).map(lambda p: Object.assign(pageInfo(p), {"children": tree(p.id, depth - 1)} if (depth > 1) else {}))
    @arrow
    def _cbxptp_3(v, what):
        if (v == None) or (v == ""):
            raise new Error("Missing " + what)
        return v
    need = _cbxptp_3
    @arrow
    def _cbxptp_4(ref):
        d = FB.findDb(need(ref, "database"))
        if not d:
            raise new Error(("No database found for \"" + ref) + "\". Use list_pages or search to find its id.")
        return d
    dbFor = _cbxptp_4
    @arrow
    def _cbxptp_5(ref):
        p = FB.findPage(need(ref, "page"))
        if not p:
            raise new Error(("No page found for \"" + ref) + "\". Use list_pages or search to find its id.")
        return p
    pageFor = _cbxptp_5
    rowsOut = lambda db, rows, limit: {"database": db.title, "id": db.id, "total": rows.length, "properties": db.props.map(lambda p: p.name), "rows": rows.slice(0, limit or 50).map(lambda r: FB.rowToObject(db, r))}
    PROP = {"type": "object", "properties": {"name": {"type": "string"}, "type": {"type": "string", "enum": FB.PROP_TYPES.filter(lambda t: t != "title")}, "options": {"type": "array", "items": {"type": "string"}, "description": "For select, multi and status properties"}, "expr": {"type": "string", "description": "For formula properties: for example {Value} * 2 or if({Stage} == \"Done\", \"Shipped\", \"Open\")"}, "relation_db": {"type": "string", "description": "For relation properties: the database (title or id) the rows link to"}, "rollup": {"type": "object", "description": "For rollup properties: { relation: name of a relation column, target: column of the linked database, fn: count|sum|avg|min|max|list|percent }"}}, "required": ["name", "type"]}
    FILTER = {"type": "object", "properties": {"prop": {"type": "string", "description": "Property name"}, "op": {"type": "string", "enum": ["contains", "not_contains", "is", "is_not", "gt", "lt", "gte", "lte", "before", "after", "on", "empty", "not_empty", "checked", "unchecked"]}, "value": {"description": "Value to compare (dates can be 2026-12-25, today, tomorrow, +3d)"}}, "required": ["prop", "op"]}
    SORT = {"type": "object", "properties": {"prop": {"type": "string"}, "dir": {"type": "string", "enum": ["asc", "desc"]}}, "required": ["prop"]}
    DEFS = [{"name": "get_overview", "description": "Start here when you do not know the workspace. Returns today's date, the page tree (two levels), every database with its properties, the files, the workflows and the open tasks.", "input_schema": {"type": "object", "properties": {}}}, {"name": "search", "description": "Search page titles and text, database rows and files. Returns the best matches with ids.", "input_schema": {"type": "object", "properties": {"query": {"type": "string"}, "limit": {"type": "integer"}}, "required": ["query"]}}, {"name": "list_pages", "description": "List the pages under a parent (or the top level). Set depth to 2 or 3 to see nested pages.", "input_schema": {"type": "object", "properties": {"parent": {"type": "string", "description": "Page id or title; leave out for the top level"}, "depth": {"type": "integer"}}}}, {"name": "read_page", "description": "Read a page (its Keydown text and child pages) or a database (properties, views and rows). Pass an id or a title.", "input_schema": {"type": "object", "properties": {"page": {"type": "string"}, "max_chars": {"type": "integer", "description": "Default 12000"}}, "required": ["page"]}}, {"name": "create_page", "description": "Create a page. The body is Keydown text (headings with #, **bold**, - lists, - [ ] checklists, ::callout blocks, | tables |, [[Page title]] links to other pages). Returns the new id.", "input_schema": {"type": "object", "properties": {"title": {"type": "string"}, "body": {"type": "string"}, "parent": {"type": "string", "description": "Parent page id or title"}, "icon": {"type": "string", "description": "A Vadivam icon name like file, star, rocket, calendar-days, target"}}, "required": ["title"]}}, {"name": "update_page", "description": "Change a page's title, icon or whole body (the body is REPLACED; to add to the end use append_to_page, to edit one passage use replace_in_page).", "input_schema": {"type": "object", "properties": {"page": {"type": "string"}, "title": {"type": "string"}, "body": {"type": "string"}, "icon": {"type": "string"}, "favorite": {"type": "boolean"}, "tags": {"type": "array", "items": {"type": "string"}, "description": "Lowercase tags for the page"}}, "required": ["page"]}}, {"name": "append_to_page", "description": "Add Keydown text to the end of a page (or to the start with position \"start\").", "input_schema": {"type": "object", "properties": {"page": {"type": "string"}, "text": {"type": "string"}, "position": {"type": "string", "enum": ["end", "start"]}}, "required": ["page", "text"]}}, {"name": "replace_in_page", "description": "Replace an exact passage of text in a page body with new text. Fails (and says so) when the passage is not found exactly once, unless all is true.", "input_schema": {"type": "object", "properties": {"page": {"type": "string"}, "find": {"type": "string"}, "replace": {"type": "string"}, "all": {"type": "boolean"}}, "required": ["page", "find", "replace"]}}, {"name": "move_page", "description": "Move a page (or database) under another page, or to the top level when parent is empty.", "input_schema": {"type": "object", "properties": {"page": {"type": "string"}, "parent": {"type": "string"}}, "required": ["page"]}}, {"name": "delete_page", "description": "Move a page (and its child pages) to the Trash. It can be restored from the Trash.", "input_schema": {"type": "object", "properties": {"page": {"type": "string"}}, "required": ["page"]}}, {"name": "create_database", "description": "Create a database (a table that can also show as a board, list or calendar). The first column \"Name\" always exists. Optionally add rows right away as objects keyed by property name.", "input_schema": {"type": "object", "properties": {"title": {"type": "string"}, "parent": {"type": "string"}, "icon": {"type": "string"}, "properties": {"type": "array", "items": PROP}, "rows": {"type": "array", "items": {"type": "object"}}}, "required": ["title"]}}, {"name": "add_property", "description": "Add a column to a database. A formula column computes a value from the other columns (give expr).", "input_schema": {"type": "object", "properties": {"database": {"type": "string"}, "name": {"type": "string"}, "type": PROP.properties.type, "options": PROP.properties.options, "expr": PROP.properties.expr, "relation_db": PROP.properties.relation_db, "rollup": PROP.properties.rollup}, "required": ["database", "name", "type"]}}, {"name": "add_rows", "description": "Add rows to a database. Each row is an object keyed by property name (\"Name\" is the title). Select values that do not exist yet are created. A row can have \"_body\" (Keydown text for its own page).", "input_schema": {"type": "object", "properties": {"database": {"type": "string"}, "rows": {"type": "array", "items": {"type": "object"}}}, "required": ["database", "rows"]}}, {"name": "query_database", "description": "Read rows of a database with optional filters and sorting.", "input_schema": {"type": "object", "properties": {"database": {"type": "string"}, "filters": {"type": "array", "items": FILTER}, "sorts": {"type": "array", "items": SORT}, "search": {"type": "string"}, "limit": {"type": "integer"}}, "required": ["database"]}}, {"name": "update_rows", "description": "Change rows. Give row ids (from query_database) OR filters to pick the rows; \"set\" is an object keyed by property name.", "input_schema": {"type": "object", "properties": {"database": {"type": "string"}, "rows": {"type": "array", "items": {"type": "string"}}, "filters": {"type": "array", "items": FILTER}, "set": {"type": "object"}}, "required": ["database", "set"]}}, {"name": "delete_rows", "description": "Delete rows from a database by row id.", "input_schema": {"type": "object", "properties": {"database": {"type": "string"}, "rows": {"type": "array", "items": {"type": "string"}}}, "required": ["database", "rows"]}}, {"name": "create_task", "description": "Add a task to the built-in Tasks database (due can be 2026-12-25, today, tomorrow, +3d, friday).", "input_schema": {"type": "object", "properties": {"title": {"type": "string"}, "due": {"type": "string"}, "priority": {"type": "string", "enum": ["Low", "Medium", "High"]}, "project": {"type": "string"}, "notes": {"type": "string"}}, "required": ["title"]}}, {"name": "list_tasks", "description": "List tasks from the Tasks database. status: open (default), done or all; due: overdue, today, week or all.", "input_schema": {"type": "object", "properties": {"status": {"type": "string", "enum": ["open", "done", "all"]}, "due": {"type": "string", "enum": ["overdue", "today", "week", "all"]}}}}, {"name": "complete_task", "description": "Mark a task done by its row id or by (part of) its title.", "input_schema": {"type": "object", "properties": {"task": {"type": "string"}}, "required": ["task"]}}, {"name": "write_file", "description": "Create or overwrite a file in the workspace Files area (the person can download it or save it to their computer). Use the right extension: .kd (Keydown), .md, .txt, .csv, .json, .html, .css, .js, .svg. Folders are written like notes/ideas.md. append:true adds to the end instead.", "input_schema": {"type": "object", "properties": {"name": {"type": "string"}, "content": {"type": "string"}, "append": {"type": "boolean"}}, "required": ["name", "content"]}}, {"name": "read_file", "description": "Read a file from the Files area by name or id.", "input_schema": {"type": "object", "properties": {"name": {"type": "string"}, "max_chars": {"type": "integer"}}, "required": ["name"]}}, {"name": "list_files", "description": "List the files in the Files area.", "input_schema": {"type": "object", "properties": {}}}, {"name": "delete_file", "description": "Delete a file from the Files area.", "input_schema": {"type": "object", "properties": {"name": {"type": "string"}}, "required": ["name"]}}, {"name": "import_file_as_page", "description": "Turn a .kd/.md/.txt file into a page, or a .csv file into a database.", "input_schema": {"type": "object", "properties": {"name": {"type": "string"}, "parent": {"type": "string"}}, "required": ["name"]}}, {"name": "export_page_to_file", "description": "Save a page as a .kd file, or a database as a .csv file, in the Files area.", "input_schema": {"type": "object", "properties": {"page": {"type": "string"}, "name": {"type": "string"}}, "required": ["page"]}}, {"name": "add_comment", "description": "Add a comment to a page for the team. Mention people or agents with @username.", "input_schema": {"type": "object", "properties": {"page": {"type": "string"}, "text": {"type": "string"}}, "required": ["page", "text"]}}, {"name": "list_comments", "description": "List the comments on a page.", "input_schema": {"type": "object", "properties": {"page": {"type": "string"}}, "required": ["page"]}}, {"name": "list_workflows", "description": "List the workflows (automations) with their triggers, steps and last run.", "input_schema": {"type": "object", "properties": {}}}, {"name": "create_workflow", "description": "Create (or, with an id, replace) a workflow. trigger.type: manual | schedule (needs every: hour/day/weekday/week/month and time \"09:00\", and for week a day like \"monday\") | row_added | row_changed (need db) | page_created. Steps run in order and can use {{date}} {{time}} {{weekday}} {{prev}} {{trigger.title}} {{trigger.<Property>}}. Step types: create_page{title,body,parent,icon} add_row{db,cells} update_rows{db,filters,set} create_task{title,due,priority,project} append_to_page{page,text} write_file{name,content,append} notify{text} http{url,method,headers,body} (an https request, the answer becomes {{prev}}) condition{left,op,right} (op: contains, equals, not_equals, empty, not_empty, gt, lt; when false the workflow stops) wait{seconds up to 20}.", "input_schema": {"type": "object", "properties": {"id": {"type": "string"}, "name": {"type": "string"}, "description": {"type": "string"}, "enabled": {"type": "boolean"}, "trigger": {"type": "object"}, "steps": {"type": "array", "items": {"type": "object"}}}, "required": ["name", "trigger", "steps"]}}, {"name": "run_workflow", "description": "Run a workflow now (by id or name).", "input_schema": {"type": "object", "properties": {"workflow": {"type": "string"}}, "required": ["workflow"]}}, {"name": "delete_workflow", "description": "Delete a workflow.", "input_schema": {"type": "object", "properties": {"workflow": {"type": "string"}}, "required": ["workflow"]}}]
    DESTRUCTIVE = new Set(["delete_page", "delete_rows", "delete_file", "delete_workflow"])
    def _cbxptp_6():
        dbs = Object.values(FB.pages()).filter(lambda p: (p.type == "database") and (not p.trashed))
        open = FB.ensureTasks().rows.filter(lambda r: r.cells[FB.ensureTasks().props.find(lambda p: p.name == "Status").id] != "Done")
        return {"today": FB.today(), "weekday": new Date().toLocaleDateString("en-US", {"weekday": "long"}), "pages": tree(None, 2), "databases": dbs.map(lambda d: {"id": d.id, "title": d.title, "rows": d.rows.length, "properties": d.props.map(lambda p: (((p.name + " (") + p.type) + ((": " + p.options.map(lambda o: o.name).join("/")) if p.options else "")) + ")")}), "files": FB.listFiles().map(lambda f: f.name), "workflows": FB.workflows().map(lambda w: {"id": w.id, "name": w.name, "enabled": w.enabled != False, "trigger": w.trigger.type}), "open_tasks": open.length}
    def _cbxptp_7(i):
        return {"results": FB.search(need(i.query, "query"), i.limit or 15)}
    def _cbxptp_8(i):
        p = pageFor(i.parent) if i.parent else None
        return {"parent": p.title if p else "top level", "pages": tree(p.id if p else None, i.depth or 1)}
    def _cbxptp_9(i):
        p = pageFor(i.page)
        max = i.max_chars or 12000
        if p.type == "database":
            return {"id": p.id, "title": p.title, "type": "database", "properties": p.props.map(lambda x: {"name": x.name, "type": x.type, "options": x.options.map(lambda o: o.name) if x.options else undefined}), "views": p.views.map(lambda v: ((v.name + " (") + v.type) + ")"), "body": clip(p.body, 2000), "row_count": p.rows.length, "rows": p.rows.slice(0, 60).map(lambda r: FB.rowToObject(p, r))}
        return {"id": p.id, "title": p.title, "type": "page", "icon": p.icon or undefined, "parent": FB.get(p.parent).title if p.parent else undefined, "body": clip(p.body, max), "children": FB.children(p.id).map(pageInfo), "backlinks": FB.backlinks(p.id).map(lambda b: b.title)}
    def _cbxptp_10(i):
        par = pageFor(i.parent) if i.parent else None
        p = FB.createPage({"title": need(i.title, "title"), "body": i.body, "parent": par and par.id, "icon": i.icon, "by": "ai"})
        return {"id": p.id, "title": p.title, "created": True}
    def _cbxptp_11(i):
        p = pageFor(i.page)
        patch = {}
        for k in ["title", "body", "icon", "favorite", "tags"]:
            if i[k] != undefined:
                patch[k] = i[k]
        if not Object.keys(patch).length:
            raise new Error("Nothing to change: give title, body, icon or favorite")
        FB.updatePage(p.id, patch)
        return {"id": p.id, "title": FB.get(p.id).title, "updated": Object.keys(patch)}
    def _cbxptp_12(i):
        p = pageFor(i.page)
        t = String(need(i.text, "text"))
        FB.updatePage(p.id, {"body": (t + (("\n\n" + p.body) if p.body else "")) if (i.position == "start") else (((p.body.replace(regex("\\s+$", ""), "") + "\n\n") if p.body else "") + t)})
        return {"id": p.id, "title": p.title, "appended": t.length}
    def _cbxptp_13(i):
        p = pageFor(i.page)
        f = String(need(i.find, "find"))
        n = p.body.split(f).length - 1
        if not n:
            raise new Error(("That passage was not found in \"" + p.title) + "\". Read the page again and copy the text exactly.")
        if (n > 1) and (not i.all):
            raise new Error(("That passage appears " + n) + " times; make it longer so it is unique, or set all: true.")
        FB.updatePage(p.id, {"body": p.body.split(f).join(String("" if (i.replace == None) else i.replace))})
        return {"id": p.id, "replaced": n}
    def _cbxptp_14(i):
        p = pageFor(i.page)
        par = pageFor(i.parent) if i.parent else None
        FB.movePage(p.id, par and par.id)
        return {"id": p.id, "moved_to": par.title if par else "top level"}
    def _cbxptp_15(i):
        p = pageFor(i.page)
        FB.trashPage(p.id)
        return {"trashed": p.title, "note": "It is in the Trash and can be restored."}
    def _cbxptp_16(i):
        par = pageFor(i.parent) if i.parent else None
        d = FB.createDatabase({"title": need(i.title, "title"), "parent": par and par.id, "icon": i.icon, "properties": i.properties, "rows": i.rows, "by": "ai"})
        return {"id": d.id, "title": d.title, "properties": d.props.map(lambda p: p.name), "rows": d.rows.length, "views": d.views.map(lambda v: v.name)}
    def _cbxptp_17(i):
        d = dbFor(i.database)
        spec = {"name": i.name, "type": i.type, "options": i.options, "expr": i.expr}
        if i.type == "relation":
            const td = dbFor(i.relation_db)
            spec.db = td.id
        if (i.type == "rollup") and i.rollup:
            const rel = FB.propBy(d, i.rollup.relation)
            if (not rel) or (rel.type != "relation"):
                raise new Error("rollup.relation must name a relation column of this database")
            const td = FB.get(rel.db)
            const tp = td and FB.propBy(td, i.rollup.target)
            spec.rel = rel.id
            spec.target = tp.id if tp else ""
            spec.fn = i.rollup.fn
        p = FB.addProp(d.id, spec)
        return {"added": p.name, "type": p.type}
    def _cbxptp_18(i):
        d = dbFor(i.database)
        rows = FB.addRows(d.id, need(i.rows, "rows"))
        return {"database": d.title, "added": rows.length, "ids": rows.map(lambda r: r.id)}
    def _cbxptp_19(i):
        d = dbFor(i.database)
        return rowsOut(d, FB.query(d.id, {"filters": i.filters, "sorts": i.sorts, "search": i.search}), i.limit or 50)
    def _cbxptp_20(i):
        d = dbFor(i.database)
        let rows
        if i.rows and i.rows.length:
            rows = d.rows.filter(lambda r: i.rows.includes(r.id))
        elif i.filters and i.filters.length:
            rows = FB.query(d.id, {"filters": i.filters})
        else:
            raise new Error("Give row ids or filters to choose the rows")
        rows.forEach(lambda r: FB.updateRow(d.id, r.id, i.set, True))
        FB.changed("db-rows", d.id)
        return {"database": d.title, "updated": rows.length}
    def _cbxptp_21(i):
        d = dbFor(i.database)
        return {"deleted": FB.deleteRows(d.id, i.rows or [])}
    def _cbxptp_22(i):
        d = FB.ensureTasks()
        cells = {"Name": need(i.title, "title")}
        if i.due:
            cells.Due = i.due
        if i.priority:
            cells.Priority = i.priority
        if i.project:
            cells.Project = i.project
        r = FB.addRows(d.id, [Object.assign(cells, {"_body": i.notes} if i.notes else {})])[0]
        return {"task": i.title, "id": r.id, "due": r.cells[d.props.find(lambda p: p.name == "Due").id] or undefined}
    def _cbxptp_23(i):
        d = FB.ensureTasks()
        st = i.status or "open"
        filters = []
        if st == "open":
            filters.push({"prop": "Status", "op": "is_not", "value": "Done"})
        elif st == "done":
            filters.push({"prop": "Status", "op": "is", "value": "Done"})
        t = FB.today()
        wk = FB.parseDate("+7d")
        if i.due == "overdue":
            filters.push({"prop": "Due", "op": "before", "value": t})
        elif i.due == "today":
            filters.push({"prop": "Due", "op": "on", "value": t})
        elif i.due == "week":
            filters.push({"prop": "Due", "op": "gte", "value": t})
            filters.push({"prop": "Due", "op": "lte", "value": wk})
        return rowsOut(d, FB.query(d.id, {"filters": filters, "sorts": [{"prop": "Due", "dir": "asc"}]}), 100)
    def _cbxptp_24(i):
        d = FB.ensureTasks()
        q = String(need(i.task, "task")).toLowerCase()
        r = (d.rows.find(lambda x: x.id == i.task) or d.rows.find(lambda x: String(x.cells.title).toLowerCase() == q)) or d.rows.find(lambda x: String(x.cells.title).toLowerCase().includes(q))
        if not r:
            raise new Error(("No task matches \"" + i.task) + "\"")
        FB.updateRow(d.id, r.id, {"Status": "Done"})
        return {"done": r.cells.title}
    def _cbxptp_25(i):
        r = FB.writeFile(need(i.name, "name"), "" if (i.content == None) else i.content, {"append": i.append, "by": "ai"})
        return {"file": r.file.name, "id": r.file.id, "created": r.created, "size": r.file.content.length}
    def _cbxptp_26(i):
        f = FB.findFile(need(i.name, "name"))
        if not f:
            raise new Error("No file named " + i.name)
        return {"name": f.name, "content": clip(f.content, i.max_chars or 12000)}
    def _cbxptp_27():
        return {"files": FB.listFiles().map(lambda f: {"name": f.name, "size": f.content.length, "updated": new Date(f.updated).toISOString()})}
    def _cbxptp_28(i):
        return {"deleted": FB.deleteFile(need(i.name, "name"))}
    def _cbxptp_29(i):
        f = FB.findFile(need(i.name, "name"))
        if not f:
            raise new Error("No file named " + i.name)
        par = pageFor(i.parent) if i.parent else None
        base = f.name.replace(regex("^.*\\/", ""), "").replace(regex("\\.[^.]+$", ""), "")
        if FB.extOf(f.name) == "csv":
            const d = FB.fromCSV(base, f.content, par and par.id)
            return {"id": d.id, "type": "database", "rows": d.rows.length}
        p = FB.createPage({"title": base, "body": f.content, "parent": par and par.id, "by": "ai"})
        return {"id": p.id, "type": "page"}
    def _cbxptp_30(i):
        p = pageFor(i.page)
        isDb = p.type == "database"
        name = i.name or (p.title.replace(regex("[^\\w .-]+", "g"), "").trim() + (".csv" if isDb else ".kd"))
        r = FB.writeFile(name, FB.toCSV(p) if isDb else ((("# " + p.title) + "\n\n") + p.body), {"by": "ai"})
        return {"file": r.file.name}
    def _cbxptp_31(i):
        p = pageFor(i.page)
        c = FB.addComment({"page": p.id, "text": need(i.text, "text")})
        return {"id": c.id, "page": p.title, "mentions": c.mentions}
    def _cbxptp_32(i):
        p = pageFor(i.page)
        return {"page": p.title, "comments": FB.commentsOf(p.id).map(lambda c: {"id": c.id, "by": c.by.n, "text": c.text, "resolved": c.resolved, "at": new Date(c.at).toISOString()})}
    def _cbxptp_33():
        return {"workflows": FB.workflows().map(lambda w: {"id": w.id, "name": w.name, "description": w.description, "enabled": w.enabled != False, "trigger": w.trigger, "steps": w.steps.map(lambda s: s.type), "last_run": (new Date(w.runs[0].at).toISOString() + (" ok" if w.runs[0].ok else " failed")) if (w.runs and w.runs[0]) else "never"})}
    def _cbxptp_34(i):
        old = i.id and FB.ws().workflows[i.id]
        w = FB.saveWorkflow(Object.assign(old or {}, {"id": old.id if old else undefined, "name": need(i.name, "name"), "description": i.description or "", "enabled": i.enabled != False, "trigger": FB.workflowsApi.cleanTrigger(i.trigger), "steps": FB.workflowsApi.cleanSteps(i.steps), "by": "ai"}))
        return {"id": w.id, "name": w.name, "trigger": w.trigger, "steps": w.steps.length}
    async def _cbxptp_35(i):
        w = FB.workflowsApi.find(i.workflow)
        if not w:
            raise new Error(("No workflow \"" + i.workflow) + "\"")
        r = await FB.workflowsApi.run(w, {"by": "ai-run", "depth": (i._depth or 0) + 1})
        return {"workflow": w.name, "ok": r.ok, "log": r.log}
    def _cbxptp_36(i):
        w = FB.workflowsApi.find(i.workflow)
        if not w:
            raise new Error(("No workflow \"" + i.workflow) + "\"")
        FB.deleteWorkflow(w.id)
        return {"deleted": w.name}
    IMPL = {"get_overview": _cbxptp_6, "search": _cbxptp_7, "list_pages": _cbxptp_8, "read_page": _cbxptp_9, "create_page": _cbxptp_10, "update_page": _cbxptp_11, "append_to_page": _cbxptp_12, "replace_in_page": _cbxptp_13, "move_page": _cbxptp_14, "delete_page": _cbxptp_15, "create_database": _cbxptp_16, "add_property": _cbxptp_17, "add_rows": _cbxptp_18, "query_database": _cbxptp_19, "update_rows": _cbxptp_20, "delete_rows": _cbxptp_21, "create_task": _cbxptp_22, "list_tasks": _cbxptp_23, "complete_task": _cbxptp_24, "write_file": _cbxptp_25, "read_file": _cbxptp_26, "list_files": _cbxptp_27, "delete_file": _cbxptp_28, "import_file_as_page": _cbxptp_29, "export_page_to_file": _cbxptp_30, "add_comment": _cbxptp_31, "list_comments": _cbxptp_32, "list_workflows": _cbxptp_33, "create_workflow": _cbxptp_34, "run_workflow": _cbxptp_35, "delete_workflow": _cbxptp_36}
    # what each call looks like on a card in the chat: [icon, one line, id of a page to open]
    def describe(name, i, out):
        i = i or {}
        out = out or {}
        o = out.id if (out.id and FB.get(out.id)) else None
        m = {"get_overview": ["compass", "Looked around the workspace"], "search": ["search", ("Searched for \"" + (i.query or "")) + "\""], "list_pages": ["layout-list", "Listed pages"], "read_page": ["book-open", "Read " + ((out.title or i.page) or "a page")], "create_page": ["file-plus", ("Created page \"" + (out.title or i.title)) + "\"", o], "update_page": ["pencil", ("Edited \"" + (out.title or i.page)) + "\"", o], "append_to_page": ["pencil", ("Added to \"" + (out.title or i.page)) + "\"", o], "replace_in_page": ["pencil", ("Changed text in \"" + (i.page or "")) + "\"", o], "move_page": ["folder", ("Moved \"" + (i.page or "")) + "\""], "delete_page": ["trash", ("Moved \"" + (out.trashed or i.page)) + "\" to the Trash"], "create_database": ["database", ((("Created database \"" + (out.title or i.title)) + "\" with ") + (out.rows or 0)) + " rows", o], "add_property": ["plus", ("Added column \"" + (i.name or "")) + "\""], "add_rows": ["plus", ((("Added " + (out.added or 0)) + " rows to \"") + (out.database or i.database)) + "\""], "query_database": ["table", ((("Read " + (out.total if (out.total != None) else "")) + " rows from \"") + (out.database or i.database)) + "\""], "update_rows": ["pencil", ("Updated " + (out.updated or 0)) + " rows"], "delete_rows": ["trash", ("Deleted " + (out.deleted or 0)) + " rows"], "create_task": ["list-checks", (("Added task \"" + (i.title or "")) + "\"") + (((" (due " + out.due) + ")") if out.due else "")], "list_tasks": ["list-checks", "Looked at tasks"], "complete_task": ["check", ("Finished task \"" + (out.done or i.task)) + "\""], "write_file": ["file", ("Wrote file " if out.created else "Updated file ") + (out.file or i.name)], "read_file": ["file", "Read file " + (i.name or "")], "list_files": ["folder", "Listed files"], "delete_file": ["trash", "Deleted file " + (i.name or "")], "import_file_as_page": ["file-plus", "Imported " + (i.name or ""), o], "export_page_to_file": ["download", "Exported to " + (out.file or "")], "add_comment": ["message-square", ("Commented on \"" + (out.page or i.page)) + "\""], "list_comments": ["message-square", "Read comments"], "list_workflows": ["workflow", "Looked at workflows"], "create_workflow": ["workflow", ("Saved workflow \"" + (out.name or i.name)) + "\""], "run_workflow": ["play", ("Ran workflow \"" + (out.workflow or i.workflow)) + "\""], "delete_workflow": ["trash", ("Deleted workflow \"" + (out.deleted or i.workflow)) + "\""]}
        return m[name] or ["zap", name]
    async def run(name, input):
        f = IMPL[name]
        if not f:
            return {"error": "Unknown tool " + name}
        try:
            return await f(input or {})
        except Exception as e:
            return {"error": e.message or String(e)}
    FB.tools = {"defs": DEFS, "run": run, "describe": describe, "DESTRUCTIVE": DESTRUCTIVE, "clip": clip}
_cbxptp_1(window if ((typeof(window)) != "undefined") else globalThis)
