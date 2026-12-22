# radix: js strict wrap
# Onehub core: settings, the saves mirror (kept in IndexedDB), a tiny event bus and small helpers. Everything else builds on window.OH.
host = location.hostname
isHub = regex(r"^onehub\.", "").test(host)
OH = (window.OH := {"isHub": isHub, "RADII": "https://radii-office.com" if isHub else location.origin, "PHOSPHOR": "https://phosphor.radii-office.com", "mirror": {}, "mirrorAt": {}, "listeners": {}})
def on_2(t, f):
    (OH.listeners[t] := OH.listeners[t] or []).push(f)
    def fn_2():
        def keep_x(x):
            return x != f
        OH.listeners[t] = (OH.listeners[t] or []).filter(keep_x)
    return fn_2
OH.on = on_2
def emit_2(t, d):
    def each_f(f):
        try:
            f(d)
        except Exception as e:
            console.error(e)
    (OH.listeners[t] or []).slice().forEach(each_f)
OH.emit = emit_2
def h_2(tag, attrs, *kids):
    const e = document.createElement(tag)
    forin k in attrs or {}:
        v = attrs[k]
        if v == None or v == False:
            continue
        if k == "class":
            e.className = v
        elif k == "text":
            e.textContent = v
        elif k == "html":
            e.innerHTML = v
        elif k.slice(0, 2) == "on":
            e.addEventListener(k.slice(2), v)
        elif k == "style" and typeof(v) == "object":
            Object.assign(e.style, v)
        else:
            e.setAttribute(k, "" if v == True else v)
    for c in kids.flat():
        if c != None and c != False:
            e.append(c if c.nodeType else document.createTextNode(String(c)))
    return e
OH.h = h_2
def esc_2(s):
    def replace_c(c):
        return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c]
    return String("" if s == None else s).replace(regex(r'[&<>"]', "g"), replace_c)
OH.esc = esc_2
def uid_2():
    return Math.random().toString(36).slice(2, 10)
OH.uid = uid_2
def ago_2(t):
    s = Math.max(1, (Date.now() - t) / 1000)
    if s < 60:
        return "just now"
    if s < 3600:
        return Math.round(s / 60) + " min ago"
    if s < 86400:
        return Math.round(s / 3600) + " h ago"
    return Math.round(s / 86400) + " d ago"
OH.ago = ago_2
def kb_2(n):
    return n + " B" if n < 1024 else (Math.round(n / 102.4) / 10 + " KB" if n < 1048576 else Math.round(n / 104857.6) / 10 + " MB")
OH.kb = kb_2
# ---------- settings (kept in this site's localStorage) ----------
KEY = "onehub_state_v1"
def defaults():
    return {"installed": None, "web": [], "notifs": [], "notes": [], "alarms": [], "theme": {"wall": "pool", "accent": "#06b6d4", "labels": True, "dark": False}, "dnd": False, "lastSync": 0, "firstRunDone": False, "notify": {"phosphor": True, "calendar": True, "tasks": True, "clock": True, "sync": True, "system": True}, "phos": {"themeOn": False}}
let st
try:
    st = Object.assign(defaults(), JSON.parse(localStorage.getItem(KEY) or "{}"))
    st.theme = Object.assign(defaults().theme, st.theme)
    st.notify = Object.assign(defaults().notify, st.notify)
except Exception as e:
    st = defaults()
OH.state = st
saveT = 0
def save_2():
    clearTimeout(saveT)
    def later():
        try:
            localStorage.setItem(KEY, JSON.stringify(st))
        except Exception as e:
            # storage full
            pass
    saveT = setTimeout(later, 120)
OH.save = save_2
def save_now():
    clearTimeout(saveT)
    try:
        localStorage.setItem(KEY, JSON.stringify(st))
    except Exception as e:
        # storage full
        pass
OH.saveNow = save_now
# ---------- the saves mirror (IndexedDB): a copy of every save of every Radii app, so Onehub shows them all in one place and can bring them back ----------
def dbp():
    def fn_ok(ok, no):
        r = indexedDB.open("onehub", 1)
        def onupgradeneeded_2():
            r.result.createObjectStore("mirror")
            r.result.createObjectStore("meta")
        r.onupgradeneeded = onupgradeneeded_2
        def onsuccess_2():
            return ok(r.result)
        r.onsuccess = onsuccess_2
        def onerror_2():
            return no(r.error)
        r.onerror = onerror_2
    return Promise(fn_ok)
def tx(store, mode, fn):
    def then_db(db):
        def fn_ok_2(ok, no):
            t = db.transaction(store, mode)
            s = t.objectStore(store)
            q = fn(s)
            def oncomplete_2():
                return ok(q and q.result)
            t.oncomplete = oncomplete_2
            def onerror_3():
                return no(t.error)
            t.onerror = onerror_3
        return Promise(fn_ok_2)
    return dbp().then(then_db)
def all_2(store):
    def then_db_2(db):
        def fn_ok_3(ok, no):
            out = {}
            q = db.transaction(store, "readonly").objectStore(store).openCursor()
            def onsuccess_3():
                c = q.result
                if c:
                    out[c.key] = c.value
                    c.continue()
                else:
                    ok(out)
            q.onsuccess = onsuccess_3
            def onerror_4():
                return no(q.error)
            q.onerror = onerror_4
        return Promise(fn_ok_3)
    return dbp().then(then_db_2)
def put_2(store, k, v):
    def tx_fn_s(s):
        return s.put(v, k)
    return tx(store, "readwrite", tx_fn_s)
def del_2(store, k):
    def tx_fn_s_2(s):
        return s.delete(k)
    return tx(store, "readwrite", tx_fn_s_2)
def clear_2(store):
    def tx_fn_s_3(s):
        return s.clear()
    return tx(store, "readwrite", tx_fn_s_3)
OH.idb = {"all": all_2, "put": put_2, "del": del_2, "clear": clear_2}
async def load_mirror():
    try:
        all = await OH.idb.all("mirror")
        forin k in all:
            OH.mirror[k] = all[k].v
            OH.mirrorAt[k] = all[k].t
    except Exception as e:
        # no IndexedDB: the mirror lives in memory only
        pass
OH.loadMirror = load_mirror
def mirror_set(k, v):
    OH.mirror[k] = v
    OH.mirrorAt[k] = Date.now()
    def on_error():
        pass
    OH.idb.put("mirror", k, {"v": v, "t": OH.mirrorAt[k]}).catch(on_error)
OH.mirrorSet = mirror_set
def mirror_del(k):
    del OH.mirror[k]
    del OH.mirrorAt[k]
    def on_error_2():
        pass
    OH.idb.del("mirror", k).catch(on_error_2)
OH.mirrorDel = mirror_del
# ---------- documents across the apps (read from each app's document library in the mirror) ----------
def docs_2():
    out = []
    forin k in OH.mirror:
        m = regex(r"^radii_docs_(.+)$", "").exec(k)
        if not m:
            continue
        let reg
        try:
            reg = JSON.parse(OH.mirror[k])
        except Exception as e:
            continue
        docs = reg and reg.docs or {}
        forin id in docs:
            d = docs[id] or {}
            size = 0
            if id:
                suf = "@" + id
                forin kk in OH.mirror:
                    if kk.endsWith(suf):
                        size += (OH.mirror[kk] or "").length
            out.push({"app": m[1], "id": id, "name": d.name or ("Document " + id.slice(0, 4) if id else "Main document"), "modified": d.modified or d.created or 0, "created": d.created or 0, "size": size, "regKey": k})
    def compare_a(a, b):
        return b.modified - a.modified
    return out.sort(compare_a)
OH.docs = docs_2
def find_app(id):
    def find_a(a):
        return a.id == id
    def find_a_2(a):
        return a.id == id
    def find_a_3(a):
        return a.id == id
    return (window.OH_CATALOG or []).find(find_a) or (window.OH_NATIVE or []).find(find_a_2) or (OH.state.web or []).find(find_a_3) or None
OH.findApp = find_app
def app_url(a, file):
    u = a.url if regex(r"^https?:", "").test(a.url) else OH.RADII + a.url
    if file != None and file != "" and a.docs:
        u += ("&" if u.includes("?") else "?") + "file=" + encodeURIComponent(file)
    return u
OH.appUrl = app_url
