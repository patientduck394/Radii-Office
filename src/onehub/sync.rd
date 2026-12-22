# radix: js strict wrap
# Onehub sync: talks to the bridge page on radii-office.com (a hidden frame) to import every save of every Radii app, keep the copy up to date the moment an app saves,
# and write changes back (so renaming a document in Onehub changes it in the app too). It also makes backups and can bring saves back into a new browser.
OH = window.OH
h = OH.h
S = (OH.sync := {"status": "connecting", "error": "", "frame": None, "pending": {}, "n": 0, "missing": [], "busy": False})
BRIDGE = OH.RADII + "/onehub-bridge.html"
ORIGIN = URL(BRIDGE).origin
def setStatus(s, err):
    S.status = s
    S.error = err or ""
    OH.emit("sync-status", s)
def call(op, data):
    def fn_ok(ok, no):
        if not S.frame or not S.frame.contentWindow:
            return no(Error("The bridge is not ready"))
        def later():
            del S.pending[id]
            no(Error("The Radii bridge did not answer"))
        id = (++S.n)
        t = setTimeout(later, 9000)
        def ok_2(d):
            clearTimeout(t)
            ok(d)
        def no_2(e):
            clearTimeout(t)
            no(e)
        S.pending[id] = {"ok": ok_2, "no": no_2}
        S.frame.contentWindow.postMessage(Object.assign({"hub": 1, "id": id, "op": op}, data or {}), ORIGIN)
    return Promise(fn_ok)
S.call = call
def on_message(e):
    if e.origin != ORIGIN or not e.data or e.data.hub != 1:
        return
    m = e.data
    if m.event == "storage":
        onStorage(m.key, m.newValue)
        return
    if m.id and S.pending[m.id]:
        p = S.pending[m.id]
        del S.pending[m.id]
        p.ok(m) if m.ok else p.no(Error(m.error or "The bridge said no"))
window.addEventListener("message", on_message)
def onStorage(key, value):
    if key and String(key).indexOf("onehub_") == 0:
        return
    if key == None:
        importAll(True)
        return
    # storage was cleared: look again
    if value == None:
        # a save was removed on the site: keep our copy (it is a backup), and remember it can be restored
        if OH.mirror[key] != None and not S.missing.includes(key):
            S.missing.push(key)
    else:
        def keep_k(k):
            return k != key
        S.missing = S.missing.filter(keep_k)
        if OH.mirror[key] != value:
            OH.mirrorSet(key, value)
    OH.state.lastSync = Date.now()
    OH.emit("saves", {"key": key})
# import everything: the site's saves become (or update) the copy in Onehub
async def importAll(quiet):
    if S.busy:
        return
    S.busy = True
    try:
        r = await call("dump")
        keys = r.keys or {}
        changed = 0
        added = 0
        forin k in keys:
            if OH.mirror[k] != keys[k]:
                if OH.mirror[k] == None:
                    added += 1
                OH.mirrorSet(k, keys[k])
                changed += 1
        def keep_k_2(k):
            return not k in keys
        S.missing = Object.keys(OH.mirror).filter(keep_k_2)
        S.siteCount = Object.keys(keys).length
        OH.state.lastSync = Date.now()
        OH.save()
        setStatus("ok")
        if changed:
            OH.emit("saves", {"changed": changed, "added": added})
            if not quiet or not OH.state.firstRunDone:
                OH.notify({"app": "sync", "title": "Saves updated" if OH.state.firstRunDone else "Your saves are in Onehub", "body": (added or changed) + " save" + ("" if (added or changed) == 1 else "s") + " imported from your Radii apps", "key": "import:" + Date.now()})
        OH.state.firstRunDone = True
        OH.save()
    except Exception as e:
        setStatus("error", e.message)
    S.busy = False
def import_all():
    return importAll(False)
S.importAll = import_all
async def push_2(k, v):
    await call("set", {"key": k, "value": v})
    OH.mirrorSet(k, v)
S.push = push_2
async def drop_2(k):
    await call("remove", {"key": k})
    OH.mirrorDel(k)
S.drop = drop_2
# bring back saves that are in Onehub but not in the apps (a new browser, or storage that was cleared)
async def restore_2(keys):
    n = 0
    for k in keys or S.missing.slice():
        if OH.mirror[k] == None:
            continue
        try:
            await call("set", {"key": k, "value": OH.mirror[k]})
            n += 1
        except Exception as e:
            setStatus("error", e.message)
            break
    S.missing = []
    OH.emit("saves", {})
    return n
S.restore = restore_2
def backup_data():
    return {"format": "onehub-backup", "version": 1, "at": Date.now(), "saves": OH.mirror, "onehub": {"notes": OH.state.notes, "web": OH.state.web, "installed": OH.state.installed, "theme": OH.state.theme, "alarms": OH.state.alarms}}
S.backupData = backup_data
async def import_backup(data, pushToApps):
    if not data or data.format != "onehub-backup":
        raise Error("That is not a Onehub backup file")
    n = 0
    forin k in data.saves or {}:
        if typeof(data.saves[k]) != "string":
            continue
        OH.mirrorSet(k, data.saves[k])
        if pushToApps:
            try:
                await call("set", {"key": k, "value": data.saves[k]})
            except Exception as e:
                # keep going
                pass
        n += 1
    o = data.onehub or {}
    if Array.isArray(o.notes):
        OH.state.notes = o.notes
    if Array.isArray(o.web):
        OH.state.web = o.web
    if Array.isArray(o.alarms):
        OH.state.alarms = o.alarms
    if o.installed:
        OH.state.installed = o.installed
    if o.theme:
        Object.assign(OH.state.theme, o.theme)
    OH.saveNow()
    OH.emit("saves", {})
    OH.emit("state", {})
    return n
S.importBackup = import_backup
def connect_2():
    f = h("iframe", {"src": BRIDGE, "title": "Onehub bridge", "aria-hidden": "true", "tabindex": "-1", "style": {"position": "absolute", "width": "1px", "height": "1px", "opacity": "0", "pointerEvents": "none", "border": "0", "left": "-9px", "top": "-9px"}})
    S.frame = f
    tries = 0
    def hello():
        def then_2():
            return importAll(True)
        def on_error(e):
            if (++tries) < 4:
                setTimeout(hello, 1500)
            else:
                setStatus("error", e.message)
        return call("hello").then(then_2).catch(on_error)
    def on_load():
        return setTimeout(hello, 100)
    f.addEventListener("load", on_load)
    document.body.appendChild(f)
    def every_2():
        if S.status == "ok" and not document.hidden:
            importAll(True)
    setInterval(every_2, 30000)
    def on_visibilitychange():
        if not document.hidden and S.status != "connecting":
            importAll(True)
    document.addEventListener("visibilitychange", on_visibilitychange)
S.connect = connect_2
