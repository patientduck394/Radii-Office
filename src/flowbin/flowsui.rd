# radix: js
# Flowbin workflow screens (Unlicense / CC0): the list, the editor and the run history.
def fn_root_8r5r(root):
    use strict
    FB = root.Flowbin
    UI = FB.ui
    h = UI.h
    ico = UI.ico
    def WA():
        return FB.workflowsApi
    STEP_INFO = {"create_page": ["file-plus", "Create a page", [["title", "Title", "text"], ["body", "Body (Keydown)", "area"], ["parent", "Inside page (optional)", "text"], ["icon", "Icon (optional)", "text"]]], "add_row": ["plus", "Add a database row", [["db", "Database", "db"], ["cells", "Values, one per line like Status: Doing", "lines"]]], "update_rows": ["pencil", "Update database rows", [["db", "Database", "db"], ["filters", "Rows where, one per line like Status = Doing (= != > < :)", "filters"], ["set", "Set, one per line like Status: Done", "lines"]]], "create_task": ["list-checks", "Create a task", [["title", "Task", "text"], ["due", "Due (today, +3d, friday, 2026-12-25)", "text"], ["priority", "Priority (Low, Medium, High)", "text"], ["project", "Project", "text"]]], "append_to_page": ["pencil", "Add to a page", [["page", "Page (title or id)", "text"], ["text", "Text to add", "area"]]], "write_file": ["file", "Write a file", [["name", "File name (like notes/today.md)", "text"], ["content", "Content", "area"], ["append", "Add to the end if it exists", "bool"]]], "notify": ["bell", "Show a notification", [["text", "Message", "text"]]], "http": ["globe", "Call a web address", [["url", "Address (https://...)", "text"], ["method", "Method (GET or POST)", "text"], ["headers", "Headers, one per line like Authorization: Bearer x", "area"], ["body", "Body (for POST)", "area"]]], "condition": ["filter", "Only continue if", [["left", "Value (for example {{prev}})", "text"], ["op", "Condition (contains, equals, not_equals, empty, not_empty, gt, lt)", "text"], ["right", "Compare with", "text"]]], "wait": ["clock", "Wait", [["seconds", "Seconds (up to 20)", "text"]]]}
    OPMAP = {"=": "is", "!=": "is_not", ">": "gt", "<": "lt", ":": "contains"}
    OPBACK = {"is": "=", "is_not": "!=", "gt": ">", "lt": "<", "contains": ":"}
    def toLines(o):
        def map_2([k, v]):
            return k + ": " + v
        return Object.entries(o or {}).map(map_2).join("\n")
    def fromLines(t):
        o = {}
        def each_l(l):
            i = l.indexOf(":")
            if i > 0:
                o[l.slice(0, i).trim()] = l.slice(i + 1).trim()
        String(t or "").split("\n").forEach(each_l)
        return o
    def filtersToLines(f):
        def map_x(x):
            return x.prop + " " + (OPBACK[x.op] or "=") + " " + ("" if x.value == None else x.value)
        return (f or []).map(map_x).join("\n")
    def linesToFilters(t):
        def map_l(l):
            return regex(r"^(.+?)\s*(!=|=|>|<|:)\s*(.*)$", "").exec(l.trim())
        def map_m(m):
            return {"prop": m[1].trim(), "op": OPMAP[m[2]], "value": m[3].trim()}
        return String(t or "").split("\n").map(map_l).filter(Boolean).map(map_m)
    def stepSummary(s):
        i = STEP_INFO[s.type] or ["zap", s.type]
        main = s.title or s.text or s.name or s.prompt or ((FB.findDb(s.db) or {}).title if s.db else "") or s.page or ""
        return i[1] + (": " + String(main).slice(0, 60) if main else "")
    def editor(w):
        isNew = not w
        w = FB.clone(w) if w else {"name": "New workflow", "description": "", "enabled": True, "trigger": {"type": "manual"}, "steps": [{"type": "create_task", "title": "Something to do", "due": "today"}]}
        def dbs():
            def keep_p(p):
                return p.type == "database" and not p.trashed
            return Object.values(FB.pages()).filter(keep_p)
        name = h("input", {"class": "inp", "value": w.name, "aria-label": "Workflow name"})
        desc = h("input", {"class": "inp", "value": w.description or "", "placeholder": "What does it do? (optional)", "aria-label": "Description"})
        trig = h("div", {"class": "trigbox"})
        steps = h("div", {"class": "steps"})
        def drawTrig():
            t = w.trigger
            trig.textContent = ""
            def onchange_2(e):
                w.trigger = {"type": e.target.value}
                if e.target.value == "schedule":
                    w.trigger = {"type": "schedule", "every": "day", "time": "09:00"}
                if regex(r"row_", "").test(e.target.value):
                    w.trigger.db = (dbs()[0] or {}).id
                drawTrig()
            def map_3([k, n]):
                return h("option", {"value": k, "selected": t.type == k, "text": n})
            type = h("select", {"class": "sel", "aria-label": "Trigger", "onchange": onchange_2}, [["manual", "I run it myself"], ["schedule", "On a schedule"], ["row_added", "When a database row is added"], ["row_changed", "When a database row changes"], ["page_created", "When a page is created"]].map(map_3))
            trig.append(type)
            if t.type == "schedule":
                def onchange_3(e):
                    t.every = e.target.value
                    if t.every == "week" and not t.day:
                        t.day = "monday"
                    if t.every == "month" and not t.date:
                        t.date = 1
                    drawTrig()
                def map_4([k, n]):
                    return h("option", {"value": k, "selected": t.every == k, "text": n})
                every = h("select", {"class": "sel", "aria-label": "How often", "onchange": onchange_3}, [["hour", "Every hour"], ["day", "Every day"], ["weekday", "Every weekday"], ["week", "Every week"], ["month", "Every month"]].map(map_4))
                trig.append(every)
                if t.every == "week":
                    def onchange_4(e):
                        t.day = e.target.value
                    def map_d(d):
                        return h("option", {"value": d, "selected": t.day == d, "text": d[0].toUpperCase() + d.slice(1)})
                    trig.append(h("select", {"class": "sel", "aria-label": "Day", "onchange": onchange_4}, WA().DAYS.slice(1).concat(WA().DAYS[0]).map(map_d)))
                if t.every == "month":
                    def onchange_5(e):
                        t.date = +e.target.value
                    trig.append(h("input", {"class": "inp sm", "type": "number", "min": 1, "max": 28, "value": t.date or 1, "aria-label": "Day of the month", "onchange": onchange_5}))
                if t.every != "hour":
                    def onchange_6(e):
                        t.time = e.target.value
                    trig.append(h("input", {"class": "inp sm", "type": "time", "value": t.time or "09:00", "aria-label": "Time", "onchange": onchange_6}))
                trig.append(h("p", {"class": "muted sm", "text": "Schedules run while Flowbin is open. If you were away, it runs once when you come back."}))
            if regex(r"row_", "").test(t.type):
                def onchange_7(e):
                    t.db = e.target.value
                def map_d_2(d):
                    return h("option", {"value": d.id, "selected": t.db == d.id, "text": d.title})
                trig.append(h("select", {"class": "sel", "aria-label": "Database", "onchange": onchange_7}, dbs().map(map_d_2)))
            if t.type != "manual" and t.type != "schedule":
                trig.append(h("p", {"class": "muted sm", "text": "In steps you can use {{trigger.Name}}, {{trigger.Status}} and so on for the row or page that started it."}))
        def field(s, [key, label, kind]):
            lab = h("label", {"class": "flab"}, h("span", {"text": label}))
            if kind == "text":
                def oninput_2(e):
                    s[key] = e.target.value
                lab.append(h("input", {"class": "inp", "value": s[key] or "", "oninput": oninput_2}))
            elif kind == "area":
                def oninput_3(e):
                    s[key] = e.target.value
                lab.append(h("textarea", {"class": "inp area", "rows": 3, "oninput": oninput_3}, s[key] or ""))
                lab.querySelector("textarea").value = s[key] or ""
            elif kind == "bool":
                def onchange_8(e):
                    s[key] = e.target.checked
                c = h("input", {"type": "checkbox", "onchange": onchange_8})
                c.checked = not not s[key]
                lab.classList.add("inline")
                lab.prepend(c)
            elif kind == "db":
                def onchange_9(e):
                    s[key] = e.target.value
                def map_d_3(d):
                    return h("option", {"value": d.id, "selected": s[key] == d.id or (FB.findDb(s[key]) or {}).id == d.id, "text": d.title})
                lab.append(h("select", {"class": "sel", "onchange": onchange_9}, [h("option", {"value": "", "text": "Choose..."})].concat(dbs().map(map_d_3))))
            elif kind == "lines":
                def oninput_4(e):
                    s[key] = fromLines(e.target.value)
                const t = h("textarea", {"class": "inp area", "rows": 3, "oninput": oninput_4})
                t.value = toLines(s[key])
                lab.append(t)
            elif kind == "filters":
                def oninput_5(e):
                    s[key] = linesToFilters(e.target.value)
                const t = h("textarea", {"class": "inp area", "rows": 2, "oninput": oninput_5})
                t.value = filtersToLines(s[key])
                lab.append(t)
            return lab
        def drawSteps():
            steps.textContent = ""
            def each_s(s, i):
                info = STEP_INFO[s.type] or ["zap", s.type, []]
                def onclick_2():
                    w.steps.splice(i - 1, 0, w.steps.splice(i, 1)[0])
                    drawSteps()
                def onclick_3():
                    w.steps.splice(i + 1, 0, w.steps.splice(i, 1)[0])
                    drawSteps()
                def onclick_4():
                    w.steps.splice(i, 1)
                    drawSteps()
                def map_f(f):
                    return field(s, f)
                steps.append(h("div", {"class": "stepc"}, h("div", {"class": "steph"}, h("span", {"class": "stepn", "text": i + 1}), ico(info[0]), h("b", {"text": info[1]}), h("span", {"class": "grow"}), h("button", {"class": "ibtn", "title": "Move up", "aria-label": "Move up", "disabled": i == 0, "onclick": onclick_2}, ico("arrow-up")), h("button", {"class": "ibtn", "title": "Move down", "aria-label": "Move down", "disabled": i == w.steps.length - 1, "onclick": onclick_3}, ico("arrow-down")), h("button", {"class": "ibtn", "title": "Remove step", "aria-label": "Remove step", "onclick": onclick_4}, ico("trash"))), info[2].map(map_f)))
            w.steps.forEach(each_s)
            def onclick_5(e):
                def map_5([k, v]):
                    def onclick_6():
                        w.steps.push({"type": k})
                        drawSteps()
                    return {"label": v[1], "icon": v[0], "onclick": onclick_6}
                return UI.menu(e.currentTarget, Object.entries(STEP_INFO).map(map_5))
            steps.append(h("button", {"class": "btn", "onclick": onclick_5}, ico("plus"), "Add a step"))
        drawTrig()
        drawSteps()
        body = h("div", {"class": "form"}, name, desc, h("h4", {"text": "When"}), trig, h("h4", {"text": "Then do"}), h("p", {"class": "muted sm", "text": "Use {{date}}, {{time}}, {{weekday}} and {{prev}} (the result of the step before) anywhere in a step."}), steps)
        def footer_2(close):
            def onclick_7():
                try:
                    w.name = name.value.trim() or "Workflow"
                    w.description = desc.value
                    w.trigger = WA().cleanTrigger(w.trigger)
                    w.steps = WA().cleanSteps(w.steps)
                    if w.trigger.type == "schedule":
                        w.nextRun = WA().nextRun(w)
                    FB.saveWorkflow(w)
                    close()
                    UI.toast("Workflow saved.")
                except Exception as e:
                    UI.toast(e.message, {"bad": True})
            return [h("button", {"class": "btn", "text": "Cancel", "onclick": close}), h("button", {"class": "btn pri", "text": "Save workflow", "onclick": onclick_7})]
        UI.modal("New workflow" if isNew else "Edit workflow", body, {"wide": True, "footer": footer_2})
    def logView(w):
        runs = w.runs or []
        def map_r(r):
            def map_l_2(l):
                return h("div", {"class": "logl" + ("" if l.ok else " bad")}, h("span", {"class": "stepn", "text": l.step}), h("span", {"text": (STEP_INFO[l.type] or [0, l.type])[1] + ": " + l.text}))
            return h("div", {"class": "run " + ("ok" if r.ok else "bad")}, h("div", {"class": "runh"}, ico("check" if r.ok else "alert-triangle"), h("b", {"text": Date(r.at).toLocaleString()}), h("small", {"text": r.by})), r.log.map(map_l_2))
        UI.modal("Runs of " + w.name, h("div", {"class": "runs"}, runs.map(map_r)) if runs.length else h("p", {"class": "muted", "text": "This workflow has not run yet."}), {"wide": True})
    EXAMPLES = [["Overdue digest", "Every weekday at 9:00 a note listing what is overdue.", {"type": "schedule", "every": "weekday", "time": "09:00"}, [{"type": "notify", "text": "Check the Overdue view in Tasks: tasks past their due date need a new plan."}]], ["Sprint kickoff page", "Every second Monday a planning page with goal, scope and risks.", {"type": "schedule", "every": "week", "day": "monday", "time": "09:30"}, [{"type": "create_page", "title": "Sprint planning {{date}}", "body": "## Goal\n\n## Scope\n\n- [ ] \n\n## Risks\n\n- \n"}, {"type": "notify", "text": "Sprint planning page created"}]], ["Stand-up reminder", "Every weekday at 10:00 a reminder with the stand-up questions.", {"type": "schedule", "every": "weekday", "time": "10:00"}, [{"type": "create_task", "title": "Stand-up: what I did, what I will do, what blocks me", "due": "today", "priority": "Normal"}]], ["Log finished work", "Whenever a row changes, keep a line in a file (turn it on for your task list).", {"type": "row_changed"}, [{"type": "write_file", "name": "activity.log", "content": "{{date}} {{time}} {{trigger.title}} is now {{trigger.Status}}\n", "append": True}]], ["Daily check-in page", "Every weekday at 9:00 a page for today with your open tasks.", {"type": "schedule", "every": "weekday", "time": "09:00"}, [{"type": "create_page", "title": "Check-in {{date}}", "body": "## Today ({{weekday}})\n\n- [ ] Top priority\n- [ ] Second priority\n\n## Notes\n\n"}, {"type": "notify", "text": "Your check-in page for {{date}} is ready"}]], ["Weekly review", "Every Friday at 16:00 a review page and a task to plan next week.", {"type": "schedule", "every": "week", "day": "friday", "time": "16:00"}, [{"type": "create_page", "title": "Weekly review {{date}}", "body": "## Wins\n\n- \n\n## Misses\n\n- \n\n## Next week\n\n- [ ] "}, {"type": "create_task", "title": "Plan next week", "due": "today", "priority": "Medium"}]], ["Welcome new rows", "When a row is added to a database, add a follow-up task.", {"type": "row_added"}, [{"type": "create_task", "title": "Follow up: {{trigger.title}}", "due": "+2d"}]], ["Log new pages", "Keep a running list of new pages in a file.", {"type": "page_created"}, [{"type": "write_file", "name": "new-pages.md", "content": "- {{date}} {{time}}: {{trigger.title}}\n", "append": True}]], ["Ping a web address", "Call a URL every hour and keep the answer in a file (only continue if it answered).", {"type": "schedule", "every": "hour", "time": "09:00"}, [{"type": "http", "url": "https://example.com", "method": "GET"}, {"type": "condition", "left": "{{prev}}", "op": "not_empty", "right": ""}, {"type": "write_file", "name": "ping.log", "content": "{{date}} {{time}} ok\n", "append": True}]]]
    def gallery():
        def map_e(e):
            def onclick_8():
                try:
                    def keep_p_2(p):
                        return p.type == "database" and not p.trashed
                    dbs = Object.values(FB.pages()).filter(keep_p_2)
                    trig = Object.assign({}, e[2])
                    if regex(r"^row_", "").test(trig.type):
                        trig.db = (dbs[0] or {}).id
                        if not trig.db:
                            return UI.toast("Create a database first, then pick this example.", {"bad": True})
                    w = FB.saveWorkflow({"name": e[0], "description": e[1], "enabled": False, "trigger": WA().cleanTrigger(trig), "steps": WA().cleanSteps(JSON.parse(JSON.stringify(e[3])))})
                    def each_x(x):
                        return x.remove()
                    document.querySelectorAll(".backdrop").forEach(each_x)
                    UI.toast("Added \"" + e[0] + "\". It is off until you turn it on.")
                    editor(w)
                except Exception as err:
                    UI.toast(err.message, {"bad": True})
            return h("button", {"class": "tcard2", "onclick": onclick_8}, h("span", {"class": "ti"}, ico("workflow")), h("b", {"text": e[0]}), h("small", {"text": e[1]}))
        UI.modal("Workflow examples", h("div", {"class": "tgrid"}, EXAMPLES.map(map_e)), {"wide": True})
    def workflows_view():
        el = h("div", {"class": "screen wfs"})
        def draw():
            el.textContent = ""
            list = FB.workflows()
            def onclick_9():
                return gallery()
            def onclick_10():
                return editor()
            el.append(h("div", {"class": "scrhead"}, h("div", {}, h("h1", {"text": "Workflows"}), h("p", {"class": "muted", "text": "Automations that run on a schedule or when something changes."})), h("div", {"class": "row gap"}, h("button", {"class": "btn", "onclick": onclick_9}, ico("layout-grid"), "Browse examples"), h("button", {"class": "btn pri", "onclick": onclick_10}, ico("plus"), "New workflow"))))
            if not list.length:
                el.append(h("div", {"class": "empty"}, h("img", {"class": "bunmark", "src": "brand/assets/bun-orange.svg", "width": 84, "height": 69, "alt": "Bun"}), h("p", {"text": "No workflows yet."}), h("p", {"class": "muted", "text": "Try: every weekday at 9 create a task to check email, or when a row is added to People, make a follow-up task."})))
            def map_w(w):
                on = w.enabled != False
                def onclick_11():
                    w.enabled = not on
                    FB.saveWorkflow(w)
                sw = h("button", {"class": "switch" + (" on" if on else ""), "role": "switch", "aria-checked": String(on), "aria-label": "Enabled", "title": "Turn off" if on else "Turn on", "onclick": onclick_11}, h("i"))
                last = w.runs and w.runs[0]
                def map_s(s):
                    return h("li", {"text": stepSummary(s)})
                def onclick_12():
                    return logView(w)
                async def onclick_13(e):
                    e.currentTarget.disabled = True
                    r = await WA().run(w, {"by": "manual"})
                    def find_l(l):
                        return not l.ok
                    UI.toast("Ran \"" + w.name + "\"!" if r.ok else "A step failed: " + (r.log.find(find_l) or {}).text, {"bad": not r.ok})
                def onclick_14():
                    return editor(w)
                async def onclick_15():
                    if await UI.confirm("Delete \"" + w.name + "\"?", "This workflow will be removed.", "Delete", True):
                        FB.deleteWorkflow(w.id)
                return h("div", {"class": "wfc" + ("" if on else " off")}, h("div", {"class": "wfh"}, ico("workflow"), h("b", {"text": w.name}), h("span", {"class": "grow"}), sw), h("p", {"class": "muted", "text": w.description}) if w.description else None, h("div", {"class": "wft"}, ico("clock" if w.trigger.type == "schedule" else ("hand" if w.trigger.type == "manual" else "zap")), WA().triggerText(w.trigger), h("small", {"text": " · next " + Date(w.nextRun).toLocaleString(undefined, {"weekday": "short", "hour": "2-digit", "minute": "2-digit"})}) if w.trigger.type == "schedule" and on and w.nextRun else None), h("ol", {"class": "wfsteps"}, w.steps.map(map_s)), h("button", {"class": "wflast " + ("ok" if last.ok else "bad"), "onclick": onclick_12}, ico("check" if last.ok else "alert-triangle"), "Last run " + UI.ago(last.at) + ("" if last.ok else " failed")) if last else h("span", {"class": "muted sm", "text": "Never run"}), h("div", {"class": "row gap end"}, h("button", {"class": "btn sm", "onclick": onclick_13}, ico("play"), "Run now"), h("button", {"class": "btn sm", "onclick": onclick_14}, ico("pencil"), "Edit"), h("button", {"class": "btn sm danger", "onclick": onclick_15}, ico("trash"))))
            el.append(h("div", {"class": "wfgrid"}, list.map(map_w)))
        draw()
        def subscribe_fn_k(k):
            if not el.isConnected:
                if el._seen:
                    off()
                return
            el._seen = True
            if k == "workflow" or k == "restore":
                draw()
        off = FB.subscribe(subscribe_fn_k)
        return el
    UI.workflowsView = workflows_view
fn_root_8r5r(window if typeof(window) != "undefined" else globalThis)
