# radix: js wrap
# Onehub sync: talks to the bridge page on radii-office.com (a hidden frame) to import every save of every Radii app, keep the copy up to date the moment an app saves,
# and write changes back (so renaming a document in Onehub changes it in the app too). It also makes backups and can bring saves back into a new browser.
js("'use strict'")
OH = window.OH
h = OH.h
js(r"""const S = OH.sync = { status: 'connecting', error: '', frame: null, pending: {}, n: 0, missing: [], busy: false };""")
declare S
BRIDGE = OH.RADII + "/onehub-bridge.html"
ORIGIN = new URL(BRIDGE).origin
@arrow
def _cbwqrr_1(s, err):
    S.status = s
    S.error = err or ""
    OH.emit("sync-status", s)
setStatus = _cbwqrr_1
def call(op, data):
    @arrow
    def _cbwqrr_2(ok, no):
        if (not S.frame) or (not S.frame.contentWindow):
            return no(new Error("The bridge is not ready"))
        js(r"""const id = ++S.n, t = setTimeout(() => { delete S.pending[id]; no(new Error('The Radii bridge did not answer')); }, 9000);""")
        declare id, t
        @arrow
        def _cbwqrr_3(d):
            clearTimeout(t)
            ok(d)
        @arrow
        def _cbwqrr_4(e):
            clearTimeout(t)
            no(e)
        S.pending[id] = {"ok": _cbwqrr_3, "no": _cbwqrr_4}
        S.frame.contentWindow.postMessage(Object.assign({"hub": 1, "id": id, "op": op}, data or {}), ORIGIN)
    return new Promise(_cbwqrr_2)
S.call = call
@arrow
def _cbwqrr_5(e):
    if ((e.origin != ORIGIN) or (not e.data)) or (e.data.hub != 1):
        return
    m = e.data
    if m.event == "storage":
        onStorage(m.key, m.newValue)
        return
    if m.id and S.pending[m.id]:
        const p = S.pending[m.id]
        del S.pending[m.id]
        p.ok(m) if m.ok else p.no(new Error(m.error or "The bridge said no"))
window.addEventListener("message", _cbwqrr_5)
def onStorage(key, value):
    if key and (String(key).indexOf("onehub_") == 0):
        return
    if key == None:
        importAll(True)
        return
    # storage was cleared: look again
    if value == None:
        # a save was removed on the site: keep our copy (it is a backup), and remember it can be restored
        if (OH.mirror[key] != None) and (not S.missing.includes(key)):
            S.missing.push(key)
    else:
        S.missing = S.missing.filter(lambda k: k != key)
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
        const r = await call("dump")
        const keys = r.keys or {}
        let changed = 0
        let added = 0
        forin k in keys:
            if OH.mirror[k] != keys[k]:
                if OH.mirror[k] == None:
                    added += 1
                OH.mirrorSet(k, keys[k])
                changed += 1
        S.missing = Object.keys(OH.mirror).filter(lambda k: not (k in keys))
        S.siteCount = Object.keys(keys).length
        OH.state.lastSync = Date.now()
        OH.save()
        setStatus("ok")
        if changed:
            OH.emit("saves", {"changed": changed, "added": added})
            if (not quiet) or (not OH.state.firstRunDone):
                OH.notify({"app": "sync", "title": "Saves updated" if OH.state.firstRunDone else "Your saves are in Onehub", "body": (((added or changed) + " save") + ("" if ((added or changed) == 1) else "s")) + " imported from your Radii apps", "key": "import:" + Date.now()})
        OH.state.firstRunDone = True
        OH.save()
    except Exception as e:
        setStatus("error", e.message)
    S.busy = False
S.importAll = lambda: importAll(False)
@arrow
async def _cbwqrr_6(k, v):
    await call("set", {"key": k, "value": v})
    OH.mirrorSet(k, v)
S.push = _cbwqrr_6
@arrow
async def _cbwqrr_7(k):
    await call("remove", {"key": k})
    OH.mirrorDel(k)
S.drop = _cbwqrr_7
# bring back saves that are in Onehub but not in the apps (a new browser, or storage that was cleared)
@arrow
async def _cbwqrr_8(keys):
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
S.restore = _cbwqrr_8
S.backupData = lambda: {"format": "onehub-backup", "version": 1, "at": Date.now(), "saves": OH.mirror, "onehub": {"notes": OH.state.notes, "web": OH.state.web, "installed": OH.state.installed, "theme": OH.state.theme, "alarms": OH.state.alarms}}
@arrow
async def _cbwqrr_9(data, pushToApps):
    if (not data) or (data.format != "onehub-backup"):
        raise new Error("That is not a Onehub backup file")
    n = 0
    forin k in data.saves or {}:
        if (typeof(data.saves[k])) != "string":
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
S.importBackup = _cbwqrr_9
@arrow
def _cbwqrr_10():
    f = h("iframe", {"src": BRIDGE, "title": "Onehub bridge", "aria-hidden": "true", "tabindex": "-1", "style": {"position": "absolute", "width": "1px", "height": "1px", "opacity": "0", "pointerEvents": "none", "border": "0", "left": "-9px", "top": "-9px"}})
    S.frame = f
    tries = 0
    @arrow
    def _cbwqrr_12():
        @arrow
        def _cbwqrr_13(e):
            js(r"""if (++tries < 4) setTimeout(hello, 1500); else setStatus('error', e.message);""")
        return call("hello").then(lambda: importAll(True)).catch(_cbwqrr_13)
    hello = _cbwqrr_12
    f.addEventListener("load", lambda: setTimeout(hello, 100))
    document.body.appendChild(f)
    @arrow
    def _cbwqrr_14():
        if (S.status == "ok") and (not document.hidden):
            importAll(True)
    setInterval(_cbwqrr_14, 30000)
    @arrow
    def _cbwqrr_15():
        if (not document.hidden) and (S.status != "connecting"):
            importAll(True)
    document.addEventListener("visibilitychange", _cbwqrr_15)
S.connect = _cbwqrr_10
