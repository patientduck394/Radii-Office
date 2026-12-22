# radix: js strict wrap
# Radii Trigger! Type rules like  #!trigger-[sync]-Mainkey->Inkpath!#  and glowing pods react.
# Events come from two places: documents changing in this browser (other Radii tabs write to the same storage),
# and a watched folder of .radii files (the files each app keeps up to date from Share > Keep a file on this computer).
# In the desktop app the folder is read through its own file commands, so it works between separate app windows too!
TI = window.__TAURI_INTERNALS__
hasDir = not not window.showDirectoryPicker
def $(id):
    return document.getElementById(id)
COLORS = {"red": "#ef4444", "orange": "#ff8a1b", "amber": "#f5a30b", "yellow": "#eab308", "lime": "#84cc16", "green": "#22c55e", "teal": "#14b8a6", "cyan": "#22d3ee", "blue": "#2f7cf6", "indigo": "#6366f1", "purple": "#a855f7", "pink": "#ec4899", "gray": "#94a3b8"}
APPS = ["Writeout", "Bitbook", "Amber", "Omicron", "Formly", "Cabinet", "Hexa", "Taskra", "Imbuer", "Inkpath", "Zonerider", "Mainkey", "Peeker", "Phosphor", "Antimony", "Waterflow", "Yuzu"]
APP_PATH = {"Writeout": "/writeout/", "Bitbook": "/bitbook/", "Amber": "/amber/", "Omicron": "/omicron/", "Formly": "/formly/", "Cabinet": "/cabinet/", "Hexa": "/hexa/", "Taskra": "/taskra/", "Imbuer": "/imbuer/", "Inkpath": "/inkpath/", "Zonerider": "/zonerider/", "Mainkey": "/mainkey/", "Peeker": "/peeker/", "Phosphor": "/phosphor/", "Antimony": "/antimony/", "Waterflow": "/waterflow/", "Yuzu": "/yuzu/"}
KEYAPP = [[regex(r"^(writedown_|writeout_)", ""), "Writeout"], [regex(r"^bitbook_", ""), "Bitbook"], [regex(r"^amber_", ""), "Amber"], [regex(r"^omicron_", ""), "Omicron"], [regex(r"^formly_", ""), "Formly"], [regex(r"^cabinet_", ""), "Cabinet"], [regex(r"^hexa", ""), "Hexa"], [regex(r"^tasks-app", ""), "Taskra"], [regex(r"^imbuer", ""), "Imbuer"], [regex(r"^inkpath_", ""), "Inkpath"], [regex(r"^zonerider_", ""), "Zonerider"], [regex(r"^mainkey", ""), "Mainkey"], [regex(r"^peeker_", ""), "Peeker"], [regex(r"^phosphor_", ""), "Phosphor"], [regex(r"^antimony_", ""), "Antimony"], [regex(r"^waterflow_", ""), "Waterflow"], [regex(r"^yuzu", ""), "Yuzu"]]
DEFAULT = "#!trigger-[sync]-Writeout->notify,pod:orange!#\n#!trigger-[change]-Mainkey->Inkpath!#\n#!trigger-[save]-Any->log,pod:blue!#\n#!trigger-[every:60s]-Any->pod:cyan!#\n"
def LS(k, v):
    try:
        return localStorage.getItem(k) if v == undefined else localStorage.setItem(k, v)
    except Exception as e:
        return None
rules = []
running = True
folder = None
folderName = ""
needPerm = False
seen = Map()
timers = []
opened = Set()
pollT = None
# ---------- rules ----------
def parse(text):
    out = []
    def each_line(line, i):
        t = line.trim()
        if not t:
            return
        m = t.match(regex(r"^#!trigger-\[([^\]]+)\]-\s*([^>]+?)\s*->\s*(.+?)\s*!#$", ""))
        if not m:
            out.push({"line": i + 1, "bad": "Not a rule: " + t.slice(0, 40), "raw": t})
            return
        ev = m[1].trim().toLowerCase()
        em = ev.match(regex(r"^every:(\d+)(s|m)?$", ""))
        if not em and not regex(r"^(change|save|sync|start)$", "").test(ev):
            out.push({"line": i + 1, "bad": "Unknown event " + ev, "raw": t})
            return
        def map_a(a):
            return a.trim()
        acts = m[3].split(",").map(map_a).filter(Boolean)
        out.push({"line": i + 1, "raw": t, "event": "every" if em else ev, "every": Number(em[1]) * (60 if em[2] == "m" else 1) if em else 0, "src": m[2], "acts": acts, "id": "r" + i})
    String(text).split("\n").forEach(each_line)
    return out
def norm(s):
    return String(s or "").toLowerCase().replace(regex(r"[^a-z0-9]", "g"), "")
def podColor(r):
    def find_x(x):
        return regex(r"^pod:", "i").test(x)
    a = (r.acts or []).find(find_x)
    n = a and a.slice(4).trim().toLowerCase()
    return COLORS[n] or (a.slice(4) if a and regex(r"^#[0-9a-f]{6}$", "i").test(a.slice(4)) else "") or COLORS.cyan
def draw():
    pods = $("tg-pods")
    pods.innerHTML = ""
    def each_r(r):
        d = document.createElement("div")
        d.className = "tg-pod" + (" bad" if r.bad else "")
        d.dataset.id = r.id or ""
        if r.bad:
            d.innerHTML = "<i class=\"tg-orb\" style=\"--pc:#7a2d2d\"></i><b>Line " + r.line + "</b><span></span>"
            d.lastChild.textContent = r.bad
        else:
            d.style.setProperty("--pc", podColor(r))
            d.innerHTML = "<i class=\"tg-orb\" style=\"--pc:" + podColor(r) + "\"></i><b></b><span></span>"
            d.children[1].textContent = "[" + ("every " + r.every + "s" if r.event == "every" else r.event) + "] " + r.src
            d.children[2].textContent = r.acts.join(", ")
        pods.appendChild(d)
    rules.forEach(each_r)
    def keep_r(r):
        return not r.bad
    $("tg-count").textContent = rules.filter(keep_r).length + " rules"
def flash(r):
    d = document.querySelector(".tg-pod[data-id=\"" + r.id + "\"]")
    if not d:
        return
    d.classList.remove("fire")
    void d.offsetWidth
    d.classList.add("fire")
    def later():
        d.classList.remove("fire")
    setTimeout(later, 2600)
def log(msg, err):
    ol = $("tg-log")
    li = document.createElement("li")
    if err:
        li.className = "err"
    t = document.createElement("i")
    t.textContent = Date().toLocaleTimeString([], {"hour": "numeric", "minute": "2-digit", "second": "2-digit"})
    li.appendChild(t)
    li.appendChild(document.createTextNode(msg))
    ol.insertBefore(li, ol.firstChild)
    while ol.children.length > 80:
        ol.lastChild.remove()
# ---------- actions ----------
async def act(r, a, info):
    lower = a.toLowerCase()
    arg = a.slice(a.indexOf(":") + 1).trim() if a.indexOf(":") > -1 else ""
    label = info.app + " " + info.event
    if lower == "log":
        log(label + (" (" + info.file + ")" if info.file else ""))
        return
    if lower == "notify":
        log("Notice: " + label)
        try:
            if "Notification" in window:
                if Notification.permission == "default":
                    await Notification.requestPermission()
                if Notification.permission == "granted":
                    Notification("Radii Trigger", {"body": label})
        except Exception as e:
            pass
        return
    if lower.indexOf("pod:") == 0:
        return
    def find_x_2(x):
        return norm(x) == norm(arg if lower.indexOf("open:") == 0 else a)
    appName = APPS.find(find_x_2)
    if appName:
        log("Opening " + appName + " (from " + label + ")")
        if opened.has(appName) and lower.indexOf("open:") != 0:
            return
        opened.add(appName)
        if TI:
            log("Open " + appName + " from the Products page: desktop apps run in their own windows.")
        else:
            window.open(APP_PATH[appName], "radii_" + appName.toLowerCase())
        return
    if lower.indexOf("webhook:") == 0:
        try:
            await fetch(arg, {"method": "POST", "mode": "no-cors", "headers": {"Content-Type": "text/plain"}, "body": JSON.stringify({"app": info.app, "event": info.event, "time": Date().toISOString()})})
            log("Sent to " + arg)
        except Exception as e:
            log("Could not reach " + arg, True)
        return
    if lower.indexOf("copy:") == 0:
        if not info.text:
            log("Copy needs a file event from a watched folder.", True)
            return
        try:
            await writeIn("copy-" + (arg or "backup").replace(regex(r"[^\w\- ]+", "g"), "") + "-" + info.app + ".radii", info.text)
            log("Copied " + info.app + " to copy-" + arg + "-" + info.app + ".radii")
        except Exception as e:
            log("Copy failed: " + (e and e.message or e), True)
        return
    log("Unknown action \"" + a + "\"", True)
def emit(event, app, extra):
    if not running:
        return
    info = Object.assign({"event": event, "app": app}, extra or {})
    def each_r_2(r):
        if r.bad or r.event == "every" or r.event == "start":
            return
        if not (r.event == "change" or r.event == event):
            return
        if norm(r.src) != "any" and norm(r.src) != norm(app):
            return
        flash(r)
        def each_a(a):
            act(r, a, info)
        r.acts.forEach(each_a)
    rules.forEach(each_r_2)
# ---------- event source 1: documents changing in this browser ----------
quiet = {}
def on_storage(e):
    if not e.key:
        return
    k = e.key.replace(regex(r"@.*$", ""), "")
    def find_p(p):
        return p[0].test(k)
    hit = KEYAPP.find(find_p)
    if not hit or regex(r"collab_backup|_ts$|_path$", "").test(k):
        return
    app = hit[1]
    clearTimeout(quiet[app])
    def later_2():
        emit("save", app, {"key": k})
    quiet[app] = setTimeout(later_2, 500)
window.addEventListener("storage", on_storage)
# ---------- event source 2: a watched folder ----------
def idb():
    def fn_res(res, rej):
        r = indexedDB.open("radii-disk", 1)
        def onupgradeneeded_2():
            return r.result.createObjectStore("h")
        r.onupgradeneeded = onupgradeneeded_2
        def onsuccess_2():
            return res(r.result)
        r.onsuccess = onsuccess_2
        def onerror_2():
            return rej(r.error)
        r.onerror = onerror_2
    return Promise(fn_res)
def idbGet(k):
    def then_d(d):
        def fn_res_2(res):
            q = d.transaction("h").objectStore("h").get(k)
            def onsuccess_3():
                return res(q.result or None)
            q.onsuccess = onsuccess_3
            def onerror_3():
                return res(None)
            q.onerror = onerror_3
        return Promise(fn_res_2)
    def on_error():
        return None
    return idb().then(then_d).catch(on_error)
def idbSet(k, v):
    def then_d_2(d):
        def fn_res_3(res):
            t = d.transaction("h", "readwrite")
            t.objectStore("h").put(v, k)
            def oncomplete_2():
                return res()
            t.oncomplete = oncomplete_2
            def onerror_4():
                return res()
            t.onerror = onerror_4
        return Promise(fn_res_3)
    def on_error_2():
        pass
    return idb().then(then_d_2).catch(on_error_2)
def inv(c, a):
    return TI.invoke(c, a or {})
async def listFolder():
    if TI:
        def keep_f(f):
            return regex(r"\.radii$", "i").test(f.name)
        return (await inv("radii_list", {"path": folder})).filter(keep_f)
    out = []
    js(r"""for await (const [name, h] of folder.entries()) if (h.kind === 'file' && /\.radii$/i.test(name)) out.push({ name: name, mtime: (await h.getFile()).lastModified, h: h });""")
    return out
async def readIn(f):
    if TI:
        return (await inv("radii_read", {"path": folder + "/" + f.name})).text
    return await (await f.h.getFile()).text()
async def writeIn(name, text):
    if not folder:
        raise Error("Choose a folder to watch first")
    if TI:
        await inv("radii_write", {"path": folder + "/" + name, "text": text})
        return
    h = await folder.getFileHandle(name, {"create": True})
    w = await h.createWritable()
    await w.write(text)
    await w.close()
async def scan(first):
    if not folder or needPerm or not running:
        return
    let files
    try:
        files = await listFolder()
    except Exception as e:
        return
    for f in files:
        if regex(r"^copy-", "i").test(f.name):
            continue
        old = seen.get(f.name)
        seen.set(f.name, f.mtime)
        if first or old == undefined or old == f.mtime:
            continue
        text = ""
        let app = f.name.replace(regex(r"\.radii$", "i"), "")
        try:
            text = await readIn(f)
            o = JSON.parse(text)
            if o and o.app:
                app = o.app
        except Exception as e:
            continue
        def find_x_3(x):
            return norm(x) == norm(app)
        app = APPS.find(find_x_3) or app
        emit("sync", app, {"file": f.name, "text": text})
def setFolderLabel():
    $("tg-folder").textContent = ("Reconnect " + folderName if needPerm else "Watching " + folderName) if folder else "Watch a folder…"
async def chooseFolder():
    if folder and needPerm and not TI:
        try:
            if await folder.requestPermission({"mode": "readwrite"}) == "granted":
                needPerm = False
                setFolderLabel()
                await scan(True)
                log("Reconnected to " + folderName)
        except Exception as e:
            pass
        return
    try:
        if TI:
            p = await inv("radii_pick_dir")
            if not p:
                return
            folder = p
            folderName = p.split(regex(r"[\\/]", "")).pop() or p
            LS("trigger_folder_path", p)
        elif hasDir:
            folder = await window.showDirectoryPicker({"mode": "readwrite"})
            folderName = folder.name
            await idbSet("trigger_folder", folder)
        else:
            log("This browser cannot watch a folder. Chrome, Edge and the desktop app can!", True)
            return
        needPerm = False
        seen = Map()
        setFolderLabel()
        await scan(True)
        log("Watching " + folderName + ": every .radii file in it now triggers rules when it changes")
    except Exception as e:
        if not (e and e.name == "AbortError"):
            log(String(e and e.message or e), True)
async def restoreFolder():
    try:
        if TI:
            p = LS("trigger_folder_path")
            if not p:
                return
            folder = p
            folderName = p.split(regex(r"[\\/]", "")).pop() or p
        else:
            h = await idbGet("trigger_folder")
            if not h:
                return
            folder = h
            folderName = h.name
            if await h.queryPermission({"mode": "readwrite"}) != "granted":
                needPerm = True
        setFolderLabel()
        if not needPerm:
            await scan(True)
    except Exception as e:
        pass
# ---------- timers, start ----------
def arm():
    timers.forEach(clearInterval)
    timers = []
    def each_r_3(r):
        if r.bad or r.event != "every" or not r.every:
            return
        def every_2():
            if not running:
                return
            flash(r)
            def each_a_2(a):
                return act(r, a, {"event": "every " + r.every + "s", "app": r.src})
            r.acts.forEach(each_a_2)
        timers.push(setInterval(every_2, Math.max(1, r.every) * 1000))
    rules.forEach(each_r_3)
def fireStart():
    def each_r_4(r):
        if not r.bad and r.event == "start":
            flash(r)
            def each_a_3(a):
                return act(r, a, {"event": "start", "app": r.src})
            r.acts.forEach(each_a_3)
    rules.forEach(each_r_4)
def load():
    rules = parse($("tg-rules").value)
    draw()
    arm()
def setRunning(on):
    running = on
    $("tg-run").textContent = "Pause" if on else "Run"
    $("tg-state").textContent = "Running" if on else "Paused"
    $("tg-state").classList.toggle("off", not on)
    if on:
        scan(True)
def init():
    ta = $("tg-rules")
    ta.value = LS("trigger_rules_v1") or DEFAULT
    def on_input():
        LS("trigger_rules_v1", ta.value)
        load()
    ta.addEventListener("input", on_input)
    def on_click():
        setRunning(not running)
    $("tg-run").addEventListener("click", on_click)
    $("tg-folder").addEventListener("click", chooseFolder)
    load()
    restoreFolder()
    def every_3():
        scan(False)
    pollT = setInterval(every_3, 1200)
    setTimeout(fireStart, 300)
    log("Radii Trigger is ready! Edit a document in another Radii tab, or watch a folder of .radii files!")
    def rules_2():
        return rules
    window.RadiiTrigger = {"parse": parse, "emit": emit, "rules": rules_2}
init()
