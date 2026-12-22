# radix: js
# Flowbin workflows (Unlicense / CC0): automations made of a trigger and steps. They run in this browser while Flowbin is open
# (schedules catch up once when you come back). The AI can build, edit and run them with the same tools you use.
def _cblg6c_1(root):
    js("'use strict'")
    FB = root.Flowbin
    STEP_TYPES = ["create_page", "add_row", "update_rows", "create_task", "append_to_page", "write_file", "notify", "http", "condition", "wait"]
    class StopFlow(Error):
        pass
    TRIGGERS = ["manual", "schedule", "row_added", "row_changed", "page_created"]
    DAYS = ["sunday", "monday", "tuesday", "wednesday", "thursday", "friday", "saturday"]
    busy = 0
    def cleanTrigger(t):
        t = Object.assign({}, t or {})
        if not TRIGGERS.includes(t.type):
            t.type = "manual"
        if t.type == "schedule":
            t.every = t.every if ["hour", "day", "weekday", "week", "month"].includes(t.every) else "day"
            t.time = t.time if regex("^\\d{1,2}:\\d{2}$", "").test(t.time or "") else "09:00"
            if t.every == "week":
                t.day = String(t.day).toLowerCase() if DAYS.includes(String(t.day or "").toLowerCase()) else "monday"
            if t.every == "month":
                t.date = Math.max(1, Math.min(28, parseInt(t.date, 10) or 1))
        if (t.type == "row_added") or (t.type == "row_changed"):
            const d = FB.findDb(t.db)
            if not d:
                raise new Error("The trigger needs a database (db) that exists")
            t.db = d.id
        return t
    def cleanSteps(steps):
        if (not Array.isArray(steps)) or (not steps.length):
            raise new Error("A workflow needs at least one step")
        @arrow
        def _cblg6c_2(s, i):
            if (not s) or (not STEP_TYPES.includes(s.type)):
                raise new Error((((("Step " + (i + 1)) + " has an unknown type \"") + (s and s.type)) + "\". Use: ") + STEP_TYPES.join(", "))
            return Object.assign({}, s)
        return steps.map(_cblg6c_2)
    def nextRun(w, from_):
        t = w.trigger
        if t.type != "schedule":
            return None
        f = from_ or Date.now()
        d = new Date(f)
        if t.every == "hour":
            return f + (3600 * 1000)
        h, m = t.time.split(":").map(Number)
        d.setHours(h, m, 0, 0)
        ok = lambda x: (((x.getTime() > f) and ((t.every != "weekday") or ((x.getDay() > 0) and (x.getDay() < 6)))) and ((t.every != "week") or (DAYS[x.getDay()] == t.day))) and ((t.every != "month") or (x.getDate() == t.date))
        cfor let n = 0; (n < 400) and (not ok(d)); n += 1:
            d.setDate(d.getDate() + 1)
            d.setHours(h, m, 0, 0)
        return d.getTime()
    def find(ref):
        all = FB.workflows()
        q = String(ref or "").toLowerCase()
        return ((all.find(lambda w: w.id == ref) or all.find(lambda w: w.name.toLowerCase() == q)) or all.find(lambda w: w.name.toLowerCase().includes(q))) or None
    def fill(v, ctx):
        if (typeof(v)) != "string":
            return v
        @arrow
        def _cblg6c_3(all, k):
            d = new Date()
            if k == "date":
                return FB.today()
            if k == "time":
                return d.toTimeString().slice(0, 5)
            if k == "weekday":
                return d.toLocaleDateString("en-US", {"weekday": "long"})
            if k == "prev":
                return "" if (ctx.prev == None) else String(ctx.prev)
            if k.startsWith("trigger."):
                const x = ctx.trigger and ctx.trigger[k.slice(8)]
                return "" if (x == None) else (x.join(", ") if Array.isArray(x) else String(x))
            return all
        return v.replace(regex("\\{\\{\\s*([^}]+?)\\s*\\}\\}", "g"), _cblg6c_3)
    @arrow
    def _cblg6c_4(o, ctx):
        if Array.isArray(o):
            return o.map(lambda x: fillObj(x, ctx))
        if o and ((typeof(o)) == "object"):
            const r = {}
            for k, v in Object.entries(o):
                r[k] = fillObj(v, ctx)
            return r
        return fill(o, ctx)
    fillObj = _cblg6c_4
    async def runStep(s, ctx, depth):
        T = FB.tools
        x = fillObj(s, ctx)
        @arrow
        async def _cblg6c_5(name, input):
            const r = await T.run(name, input)
            if r.error:
                raise new Error(r.error)
            return r
        call = _cblg6c_5
        switch s.type:
            case "create_page":
                js(r"""{ const r = await call('create_page', { title: x.title || 'Untitled', body: x.body, parent: x.parent, icon: x.icon }); FB.get(r.id).by = 'workflow'; return r.title; }""")
            case "add_row":
                js(r"""{ const r = await call('add_rows', { database: x.db, rows: [x.cells || {}] }); return r.added + ' row'; }""")
            case "update_rows":
                js(r"""{ const r = await call('update_rows', { database: x.db, filters: x.filters, rows: x.rows, set: x.set || {} }); return r.updated + ' rows updated'; }""")
            case "create_task":
                js(r"""{ const r = await call('create_task', { title: x.title, due: x.due, priority: x.priority, project: x.project, notes: x.notes }); return r.task; }""")
            case "append_to_page":
                js(r"""{ const r = await call('append_to_page', { page: x.page, text: x.text, position: x.position }); return r.title; }""")
            case "write_file":
                js(r"""{ const r = await call('write_file', { name: x.name, content: x.content, append: x.append }); return r.file; }""")
            case "notify":
                js(r"""{ FB.notify(String(x.text || 'Workflow finished')); return x.text; }""")
            case "http":
                js(r"""{
                const url = String(x.url || ''); if (!/^https:\/\//i.test(url)) throw new Error('The web request needs an https:// address');
                const ctl = new AbortController(); const to = setTimeout(() => ctl.abort(), 15000); const method = String(x.method || 'GET').toUpperCase(); const headers = {}; String(x.headers || '').split('\n').forEach((l) => { const i = l.indexOf(':'); if (i > 0) headers[l.slice(0, i).trim()] = l.slice(i + 1).trim(); });
                try { const res = await fetch(url, { method, headers, body: method === 'GET' || method === 'HEAD' ? undefined : String(x.body || ''), signal: ctl.signal }); const txt = await res.text(); if (!res.ok) throw new Error('The address answered ' + res.status); return txt.slice(0, 4000); }
                catch (e) { throw new Error(e.name === 'AbortError' ? 'The web request took too long' : 'The web request failed: ' + e.message); } finally { clearTimeout(to); }
            }""")
            case "condition":
                js(r"""{
                const l = String(x.left == null ? '' : x.left), r = String(x.right == null ? '' : x.right); const ln = parseFloat(l), rn = parseFloat(r); let ok;
                switch (x.op) { case 'equals': ok = l.trim().toLowerCase() === r.trim().toLowerCase(); break; case 'not_equals': ok = l.trim().toLowerCase() !== r.trim().toLowerCase(); break; case 'empty': ok = !l.trim(); break; case 'not_empty': ok = !!l.trim(); break; case 'gt': ok = ln > rn; break; case 'lt': ok = ln < rn; break; default: ok = l.toLowerCase().includes(r.toLowerCase()); }
                if (!ok) throw new StopFlow('Condition was not met, so the workflow stopped here'); return 'Condition met';
            }""")
            case "wait":
                js(r"""{ const s = Math.max(0, Math.min(20, parseFloat(x.seconds) || 1)); await new Promise((res) => setTimeout(res, s * 1000)); return 'Waited ' + s + ' s'; }""")
        raise new Error("Unknown step " + s.type)
    async def run(w, o):
        o = o or {}
        depth = o.depth or 0
        log = []
        ok = True
        ctx = {"trigger": o.trigger or None, "prev": ""}
        busy += 1
        try:
            cfor let i = 0; i < w.steps.length; i += 1:
                const s = w.steps[i]
                try:
                    const r = await runStep(s, ctx, depth)
                    ctx.prev = r
                    log.push({"step": i + 1, "type": s.type, "ok": True, "text": String("" if (r == None) else r).slice(0, 300)})
                except Exception as e:
                    if e instanceof StopFlow:
                        log.push({"step": i + 1, "type": s.type, "ok": True, "text": e.message})
                        break
                    ok = False
                    log.push({"step": i + 1, "type": s.type, "ok": False, "text": e.message})
                    break
        finally:
            busy -= 1
        w.runs = w.runs or []
        w.runs.unshift({"at": Date.now(), "ok": ok, "by": o.by or "manual", "log": log})
        w.runs = w.runs.slice(0, 15)
        w.lastRun = Date.now()
        if w.trigger.type == "schedule":
            w.nextRun = nextRun(w, Date.now())
        FB.saveWorkflow(w)
        return {"ok": ok, "log": log}
    # ---------- triggers ----------
    known = {}
    # db id -> { rowId: updated }
    @arrow
    def _cblg6c_6(d):
        m = {}
        @arrow
        def _cblg6c_7(r):
            m[r.id] = r.updated
        d.rows.forEach(_cblg6c_7)
        return m
    dbSnap = _cblg6c_6
    def initKnown():
        for p in Object.values(FB.pages()):
            if p.type == "database":
                known[p.id] = dbSnap(p)
    def onEvent(kind, info):
        if kind == "restore":
            initKnown()
            return
        if busy:
            if (kind == "db-rows") and FB.get(info):
                known[info] = dbSnap(FB.get(info))
            return
        # changes made BY a workflow never start another one (no loops)
        if kind == "db-rows":
            const d = FB.get(info)
            if (not d) or (d.type != "database"):
                return
            const old = known[d.id] or {}
            const added = d.rows.filter(lambda r: not (r.id in old))
            const edited = d.rows.filter(lambda r: (r.id in old) and (old[r.id] != r.updated))
            known[d.id] = dbSnap(d)
            for w in FB.workflows():
                if (w.enabled != False) and (w.trigger.db == d.id):
                    if w.trigger.type == "row_added":
                        added.forEach(lambda r: run(w, {"by": "trigger", "trigger": Object.assign({"title": FB.rowTitle(d, r)}, FB.rowToObject(d, r))}))
                    if w.trigger.type == "row_changed":
                        edited.forEach(lambda r: run(w, {"by": "trigger", "trigger": Object.assign({"title": FB.rowTitle(d, r)}, FB.rowToObject(d, r))}))
        elif kind == "page-new":
            const p = FB.get(info)
            if (not p) or (p.by == "workflow"):
                return
            if p.type == "database":
                known[p.id] = dbSnap(p)
            for w in FB.workflows():
                if (w.enabled != False) and (w.trigger.type == "page_created"):
                    run(w, {"by": "trigger", "trigger": {"title": p.title, "id": p.id, "type": p.type}})
    def tick():
        t = Date.now()
        for w in FB.workflows():
            if (w.enabled == False) or (w.trigger.type != "schedule"):
                continue
            if not w.nextRun:
                w.nextRun = nextRun(w, t)
                FB.saveWorkflow(w)
                continue
            if t >= w.nextRun:
                w.nextRun = nextRun(w, t)
                run(w, {"by": "schedule"})
            # one catch-up run when you were away
    def start():
        initKnown()
        FB.subscribe(onEvent)
        tick()
        setInterval(tick, 30000)
    # short sentence for the list: "Every weekday at 09:00"
    def triggerText(t):
        if t.type == "manual":
            return "Run by hand"
        if t.type == "page_created":
            return "When a page is created"
        if (t.type == "row_added") or (t.type == "row_changed"):
            const d = FB.get(t.db)
            return ("When a row is added to " if (t.type == "row_added") else "When a row changes in ") + (d.title if d else "a database")
        if t.every == "hour":
            return "Every hour"
        if t.every == "day":
            return "Every day at " + t.time
        if t.every == "weekday":
            return "Every weekday at " + t.time
        if t.every == "week":
            return ((("Every " + t.day[0].toUpperCase()) + t.day.slice(1)) + " at ") + t.time
        return (("Monthly on day " + t.date) + " at ") + t.time
    FB.workflowsApi = {"cleanTrigger": cleanTrigger, "cleanSteps": cleanSteps, "find": find, "run": run, "start": start, "nextRun": nextRun, "triggerText": triggerText, "STEP_TYPES": STEP_TYPES, "TRIGGERS": TRIGGERS, "DAYS": DAYS, "fill": fill}
_cblg6c_1(window if ((typeof(window)) != "undefined") else globalThis)
