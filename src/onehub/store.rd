# radix: js wrap
# Onehub core: settings, the saves mirror (kept in IndexedDB), a tiny event bus and small helpers. Everything else builds on window.OH.
js("'use strict'")
host = location.hostname
isHub = regex("^onehub\\.", "").test(host)
js(r"""const OH = window.OH = {
    isHub, RADII: isHub ? 'https://radii-office.com' : location.origin, PHOSPHOR: 'https://phosphor.radii-office.com',
    mirror: {}, mirrorAt: {}, listeners: {}
  };""")
declare OH
@arrow
def _cbva2z_1(t, f):
    js(r"""(OH.listeners[t] = OH.listeners[t] || []).push(f);""")
    @arrow
    def _cbva2z_2():
        OH.listeners[t] = (OH.listeners[t] or []).filter(lambda x: x != f)
    return _cbva2z_2
OH.on = _cbva2z_1
@arrow
def _cbva2z_3(t, d):
    @arrow
    def _cbva2z_4(f):
        try:
            f(d)
        except Exception as e:
            console.error(e)
    (OH.listeners[t] or []).slice().forEach(_cbva2z_4)
OH.emit = _cbva2z_3
@arrow
def _cbva2z_5(tag, attrs, *kids):
    const e = document.createElement(tag)
    forin k in attrs or {}:
        const v = attrs[k]
        if (v == None) or (v == False):
            continue
        if k == "class":
            e.className = v
        elif k == "text":
            e.textContent = v
        elif k == "html":
            e.innerHTML = v
        elif k.slice(0, 2) == "on":
            e.addEventListener(k.slice(2), v)
        elif (k == "style") and ((typeof(v)) == "object"):
            Object.assign(e.style, v)
        else:
            e.setAttribute(k, "" if (v == True) else v)
    for c in kids.flat():
        if (c != None) and (c != False):
            e.append(c if c.nodeType else document.createTextNode(String(c)))
    return e
OH.h = _cbva2z_5
OH.esc = lambda s: String("" if (s == None) else s).replace(regex("[&<>\"]", "g"), lambda c: {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c])
OH.uid = lambda: Math.random().toString(36).slice(2, 10)
@arrow
def _cbva2z_6(t):
    s = Math.max(1, (Date.now() - t) / 1000)
    if s < 60:
        return "just now"
    if s < 3600:
        return Math.round(s / 60) + " min ago"
    if s < 86400:
        return Math.round(s / 3600) + " h ago"
    return Math.round(s / 86400) + " d ago"
OH.ago = _cbva2z_6
OH.kb = lambda n: (n + " B") if (n < 1024) else (((Math.round(n / 102.4) / 10) + " KB") if (n < 1048576) else ((Math.round(n / 104857.6) / 10) + " MB"))
# ---------- settings (kept in this site's localStorage) ----------
KEY = "onehub_state_v1"
defaults = lambda: {"installed": None, "web": [], "notifs": [], "notes": [], "alarms": [], "theme": {"wall": "pool", "accent": "#06b6d4", "labels": True, "dark": False}, "dnd": False, "lastSync": 0, "firstRunDone": False, "notify": {"phosphor": True, "calendar": True, "tasks": True, "clock": True, "sync": True, "system": True}, "phos": {"themeOn": False}}
let st
try:
    st = Object.assign(defaults(), JSON.parse(localStorage.getItem(KEY) or "{}"))
    st.theme = Object.assign(defaults().theme, st.theme)
    st.notify = Object.assign(defaults().notify, st.notify)
except Exception as e:
    st = defaults()
OH.state = st
saveT = 0
@arrow
def _cbva2z_7():
    clearTimeout(saveT)
    @arrow
    def _cbva2z_8():
        try:
            localStorage.setItem(KEY, JSON.stringify(st))
        except Exception as e:
            # storage full
            pass
    saveT = setTimeout(_cbva2z_8, 120)
OH.save = _cbva2z_7
@arrow
def _cbva2z_9():
    clearTimeout(saveT)
    try:
        localStorage.setItem(KEY, JSON.stringify(st))
    except Exception as e:
        # storage full
        pass
OH.saveNow = _cbva2z_9
# ---------- the saves mirror (IndexedDB): a copy of every save of every Radii app, so Onehub shows them all in one place and can bring them back ----------
@arrow
def _cbva2z_12():
    @arrow
    def _cbva2z_13(ok, no):
        r = indexedDB.open("onehub", 1)
        @arrow
        def _cbva2z_14():
            r.result.createObjectStore("mirror")
            r.result.createObjectStore("meta")
        r.onupgradeneeded = _cbva2z_14
        r.onsuccess = lambda: ok(r.result)
        r.onerror = lambda: no(r.error)
    return new Promise(_cbva2z_13)
dbp = _cbva2z_12
@arrow
def _cbva2z_18(store, mode, fn):
    @arrow
    def _cbva2z_20(db):
        @arrow
        def _cbva2z_21(ok, no):
            t = db.transaction(store, mode)
            s = t.objectStore(store)
            q = fn(s)
            t.oncomplete = lambda: ok(q and q.result)
            t.onerror = lambda: no(t.error)
        return new Promise(_cbva2z_21)
    return dbp().then(_cbva2z_20)
tx = _cbva2z_18
@arrow
def _cbva2z_27(store):
    @arrow
    def _cbva2z_30(db):
        @arrow
        def _cbva2z_31(ok, no):
            out = {}
            q = db.transaction(store, "readonly").objectStore(store).openCursor()
            @arrow
            def _cbva2z_32():
                c = q.result
                if c:
                    out[c.key] = c.value
                    c.continue()
                else:
                    ok(out)
            q.onsuccess = _cbva2z_32
            q.onerror = lambda: no(q.error)
        return new Promise(_cbva2z_31)
    return dbp().then(_cbva2z_30)
OH.idb = {"all": _cbva2z_27, "put": lambda store, k, v: tx(store, "readwrite", lambda s: s.put(v, k)), "del": lambda store, k: tx(store, "readwrite", lambda s: s.delete(k)), "clear": lambda store: tx(store, "readwrite", lambda s: s.clear())}
@arrow
async def _cbva2z_33():
    try:
        const all = await OH.idb.all("mirror")
        forin k in all:
            OH.mirror[k] = all[k].v
            OH.mirrorAt[k] = all[k].t
    except Exception as e:
        # no IndexedDB: the mirror lives in memory only
        pass
OH.loadMirror = _cbva2z_33
@arrow
def _cbva2z_34(k, v):
    OH.mirror[k] = v
    OH.mirrorAt[k] = Date.now()
    @arrow
    def _cbva2z_35():
        pass
    OH.idb.put("mirror", k, {"v": v, "t": OH.mirrorAt[k]}).catch(_cbva2z_35)
OH.mirrorSet = _cbva2z_34
@arrow
def _cbva2z_36(k):
    del OH.mirror[k]
    del OH.mirrorAt[k]
    @arrow
    def _cbva2z_37():
        pass
    OH.idb.del("mirror", k).catch(_cbva2z_37)
OH.mirrorDel = _cbva2z_36
# ---------- documents across the apps (read from each app's document library in the mirror) ----------
@arrow
def _cbva2z_38():
    out = []
    forin k in OH.mirror:
        const m = regex("^radii_docs_(.+)$", "").exec(k)
        if not m:
            continue
        let reg
        try:
            reg = JSON.parse(OH.mirror[k])
        except Exception as e:
            continue
        const docs = (reg and reg.docs) or {}
        forin id in docs:
            const d = docs[id] or {}
            let size = 0
            if id:
                const suf = "@" + id
                forin kk in OH.mirror:
                    if kk.endsWith(suf):
                        size += (OH.mirror[kk] or "").length
            out.push({"app": m[1], "id": id, "name": d.name or (("Document " + id.slice(0, 4)) if id else "Main document"), "modified": (d.modified or d.created) or 0, "created": d.created or 0, "size": size, "regKey": k})
    return out.sort(lambda a, b: b.modified - a.modified)
OH.docs = _cbva2z_38
OH.findApp = lambda id: (((window.OH_CATALOG or []).find(lambda a: a.id == id) or (window.OH_NATIVE or []).find(lambda a: a.id == id)) or (OH.state.web or []).find(lambda a: a.id == id)) or None
@arrow
def _cbva2z_39(a, file):
    u = a.url if regex("^https?:", "").test(a.url) else (OH.RADII + a.url)
    if ((file != None) and (file != "")) and a.docs:
        u += (("&" if u.includes("?") else "?") + "file=") + encodeURIComponent(file)
    return u
OH.appUrl = _cbva2z_39
