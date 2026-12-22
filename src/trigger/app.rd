# radix: js wrap
# Radii Trigger! Type rules like  #!trigger-[sync]-Mainkey->Inkpath!#  and glowing pods react.
# Events come from two places: documents changing in this browser (other Radii tabs write to the same storage),
# and a watched folder of .radii files (the files each app keeps up to date from Share > Keep a file on this computer).
# In the desktop app the folder is read through its own file commands, so it works between separate app windows too!
js("'use strict'")
TI = window.__TAURI_INTERNALS__
hasDir = not (not window.showDirectoryPicker)
$ = lambda id: document.getElementById(id)
COLORS = {"red": "#ef4444", "orange": "#ff8a1b", "amber": "#f5a30b", "yellow": "#eab308", "lime": "#84cc16", "green": "#22c55e", "teal": "#14b8a6", "cyan": "#22d3ee", "blue": "#2f7cf6", "indigo": "#6366f1", "purple": "#a855f7", "pink": "#ec4899", "gray": "#94a3b8"}
APPS = ["Writeout", "Bitbook", "Amber", "Omicron", "Formly", "Cabinet", "Hexa", "Taskra", "Imbuer", "Inkpath", "Zonerider", "Mainkey", "Peeker", "Phosphor", "Antimony", "Waterflow", "Yuzu"]
APP_PATH = {"Writeout": "/writeout/", "Bitbook": "/bitbook/", "Amber": "/amber/", "Omicron": "/omicron/", "Formly": "/formly/", "Cabinet": "/cabinet/", "Hexa": "/hexa/", "Taskra": "/taskra/", "Imbuer": "/imbuer/", "Inkpath": "/inkpath/", "Zonerider": "/zonerider/", "Mainkey": "/mainkey/", "Peeker": "/peeker/", "Phosphor": "/phosphor/", "Antimony": "/antimony/", "Waterflow": "/waterflow/", "Yuzu": "/yuzu/"}
KEYAPP = [[regex("^(writedown_|writeout_)", ""), "Writeout"], [regex("^bitbook_", ""), "Bitbook"], [regex("^amber_", ""), "Amber"], [regex("^omicron_", ""), "Omicron"], [regex("^formly_", ""), "Formly"], [regex("^cabinet_", ""), "Cabinet"], [regex("^hexa", ""), "Hexa"], [regex("^tasks-app", ""), "Taskra"], [regex("^imbuer", ""), "Imbuer"], [regex("^inkpath_", ""), "Inkpath"], [regex("^zonerider_", ""), "Zonerider"], [regex("^mainkey", ""), "Mainkey"], [regex("^peeker_", ""), "Peeker"], [regex("^phosphor_", ""), "Phosphor"], [regex("^antimony_", ""), "Antimony"], [regex("^waterflow_", ""), "Waterflow"], [regex("^yuzu", ""), "Yuzu"]]
DEFAULT = "#!trigger-[sync]-Writeout->notify,pod:orange!#\n#!trigger-[change]-Mainkey->Inkpath!#\n#!trigger-[save]-Any->log,pod:blue!#\n#!trigger-[every:60s]-Any->pod:cyan!#\n"
@arrow
def _cbunqw_1(k, v):
    try:
        return localStorage.getItem(k) if (v == undefined) else localStorage.setItem(k, v)
    except Exception as e:
        return None
LS = _cbunqw_1
rules = []
running = True
folder = None
folderName = ""
needPerm = False
seen = new Map()
timers = []
opened = new Set()
pollT = None
# ---------- rules ----------
def parse(text):
    out = []
    def _cbunqw_2(line, i):
        t = line.trim()
        if not t:
            return
        m = t.match(regex("^#!trigger-\\[([^\\]]+)\\]-\\s*([^>]+?)\\s*->\\s*(.+?)\\s*!#$", ""))
        if not m:
            out.push({"line": i + 1, "bad": "Not a rule: " + t.slice(0, 40), "raw": t})
            return
        ev = m[1].trim().toLowerCase()
        em = ev.match(regex("^every:(\\d+)(s|m)?$", ""))
        if (not em) and (not regex("^(change|save|sync|start)$", "").test(ev)):
            out.push({"line": i + 1, "bad": "Unknown event " + ev, "raw": t})
            return
        acts = m[3].split(",").map(lambda a: a.trim()).filter(Boolean)
        out.push({"line": i + 1, "raw": t, "event": "every" if em else ev, "every": (Number(em[1]) * (60 if (em[2] == "m") else 1)) if em else 0, "src": m[2], "acts": acts, "id": "r" + i})
    String(text).split("\n").forEach(_cbunqw_2)
    return out
norm = lambda s: String(s or "").toLowerCase().replace(regex("[^a-z0-9]", "g"), "")
@arrow
def _cbunqw_3(r):
    a = (r.acts or []).find(lambda x: regex("^pod:", "i").test(x))
    n = a and a.slice(4).trim().toLowerCase()
    return (COLORS[n] or (a.slice(4) if (a and regex("^#[0-9a-f]{6}$", "i").test(a.slice(4))) else "")) or COLORS.cyan
podColor = _cbunqw_3
def draw():
    pods = $("tg-pods")
    pods.innerHTML = ""
    def _cbunqw_4(r):
        d = document.createElement("div")
        d.className = "tg-pod" + (" bad" if r.bad else "")
        d.dataset.id = r.id or ""
        if r.bad:
            d.innerHTML = ("<i class=\"tg-orb\" style=\"--pc:#7a2d2d\"></i><b>Line " + r.line) + "</b><span></span>"
            d.lastChild.textContent = r.bad
        else:
            d.style.setProperty("--pc", podColor(r))
            d.innerHTML = ("<i class=\"tg-orb\" style=\"--pc:" + podColor(r)) + "\"></i><b></b><span></span>"
            d.children[1].textContent = (("[" + ((("every " + r.every) + "s") if (r.event == "every") else r.event)) + "] ") + r.src
            d.children[2].textContent = r.acts.join(", ")
        pods.appendChild(d)
    rules.forEach(_cbunqw_4)
    $("tg-count").textContent = rules.filter(lambda r: not r.bad).length + " rules"
def flash(r):
    d = document.querySelector((".tg-pod[data-id=\"" + r.id) + "\"]")
    if not d:
        return
    d.classList.remove("fire")
    js(r"""void d.offsetWidth;""")
    d.classList.add("fire")
    def _cbunqw_5():
        d.classList.remove("fire")
    setTimeout(_cbunqw_5, 2600)
def log(msg, err):
    ol = $("tg-log")
    li = document.createElement("li")
    if err:
        li.className = "err"
    t = document.createElement("i")
    t.textContent = new Date().toLocaleTimeString([], {"hour": "numeric", "minute": "2-digit", "second": "2-digit"})
    li.appendChild(t)
    li.appendChild(document.createTextNode(msg))
    ol.insertBefore(li, ol.firstChild)
    while ol.children.length > 80:
        ol.lastChild.remove()
# ---------- actions ----------
async def act(r, a, info):
    lower = a.toLowerCase()
    arg = a.slice(a.indexOf(":") + 1).trim() if (a.indexOf(":") > (-1)) else ""
    label = (info.app + " ") + info.event
    if lower == "log":
        log(label + (((" (" + info.file) + ")") if info.file else ""))
        return
    if lower == "notify":
        log("Notice: " + label)
        try:
            if "Notification" in window:
                if Notification.permission == "default":
                    await Notification.requestPermission()
                if Notification.permission == "granted":
                    new Notification("Radii Trigger", {"body": label})
        except Exception as e:
            pass
        return
    if lower.indexOf("pod:") == 0:
        return
    appName = APPS.find(lambda x: norm(x) == norm(arg if (lower.indexOf("open:") == 0) else a))
    if appName:
        log(((("Opening " + appName) + " (from ") + label) + ")")
        if opened.has(appName) and (lower.indexOf("open:") != 0):
            return
        opened.add(appName)
        if TI:
            log(("Open " + appName) + " from the Products page: desktop apps run in their own windows.")
        else:
            window.open(APP_PATH[appName], "radii_" + appName.toLowerCase())
        return
    if lower.indexOf("webhook:") == 0:
        try:
            await fetch(arg, {"method": "POST", "mode": "no-cors", "headers": {"Content-Type": "text/plain"}, "body": JSON.stringify({"app": info.app, "event": info.event, "time": new Date().toISOString()})})
            log("Sent to " + arg)
        except Exception as e:
            log("Could not reach " + arg, True)
        return
    if lower.indexOf("copy:") == 0:
        if not info.text:
            log("Copy needs a file event from a watched folder.", True)
            return
        try:
            await writeIn(((("copy-" + (arg or "backup").replace(regex("[^\\w\\- ]+", "g"), "")) + "-") + info.app) + ".radii", info.text)
            log(((((("Copied " + info.app) + " to copy-") + arg) + "-") + info.app) + ".radii")
        except Exception as e:
            log("Copy failed: " + ((e and e.message) or e), True)
        return
    log(("Unknown action \"" + a) + "\"", True)
def emit(event, app, extra):
    if not running:
        return
    info = Object.assign({"event": event, "app": app}, extra or {})
    def _cbunqw_6(r):
        if (r.bad or (r.event == "every")) or (r.event == "start"):
            return
        if not ((r.event == "change") or (r.event == event)):
            return
        if (norm(r.src) != "any") and (norm(r.src) != norm(app)):
            return
        flash(r)
        def _cbunqw_7(a):
            act(r, a, info)
        r.acts.forEach(_cbunqw_7)
    rules.forEach(_cbunqw_6)
# ---------- event source 1: documents changing in this browser ----------
quiet = {}
def _cbunqw_8(e):
    if not e.key:
        return
    k = e.key.replace(regex("@.*$", ""), "")
    hit = KEYAPP.find(lambda p: p[0].test(k))
    if (not hit) or regex("collab_backup|_ts$|_path$", "").test(k):
        return
    app = hit[1]
    clearTimeout(quiet[app])
    def _cbunqw_9():
        emit("save", app, {"key": k})
    quiet[app] = setTimeout(_cbunqw_9, 500)
window.addEventListener("storage", _cbunqw_8)
# ---------- event source 2: a watched folder ----------
@arrow
def _cbunqw_11():
    @arrow
    def _cbunqw_12(res, rej):
        r = indexedDB.open("radii-disk", 1)
        r.onupgradeneeded = lambda: r.result.createObjectStore("h")
        r.onsuccess = lambda: res(r.result)
        r.onerror = lambda: rej(r.error)
    return new Promise(_cbunqw_12)
idb = _cbunqw_11
@arrow
def _cbunqw_16(k):
    @arrow
    def _cbunqw_18(d):
        @arrow
        def _cbunqw_19(res):
            q = d.transaction("h").objectStore("h").get(k)
            q.onsuccess = lambda: res(q.result or None)
            q.onerror = lambda: res(None)
        return new Promise(_cbunqw_19)
    return idb().then(_cbunqw_18).catch(lambda: None)
idbGet = _cbunqw_16
@arrow
def _cbunqw_24(k, v):
    @arrow
    def _cbunqw_26(d):
        @arrow
        def _cbunqw_27(res):
            t = d.transaction("h", "readwrite")
            t.objectStore("h").put(v, k)
            t.oncomplete = lambda: res()
            t.onerror = lambda: res()
        return new Promise(_cbunqw_27)
    @arrow
    def _cbunqw_28():
        pass
    return idb().then(_cbunqw_26).catch(_cbunqw_28)
idbSet = _cbunqw_24
inv = lambda c, a: TI.invoke(c, a or {})
async def listFolder():
    if TI:
        return (await inv("radii_list", {"path": folder})).filter(lambda f: regex("\\.radii$", "i").test(f.name))
    out = []
    js(r"""for await (const [name, h] of folder.entries()) if (h.kind === 'file' && /\.radii$/i.test(name)) out.push({ name: name, mtime: (await h.getFile()).lastModified, h: h });""")
    return out
async def readIn(f):
    if TI:
        return (await inv("radii_read", {"path": (folder + "/") + f.name})).text
    return await (await f.h.getFile()).text()
async def writeIn(name, text):
    if not folder:
        raise new Error("Choose a folder to watch first")
    if TI:
        await inv("radii_write", {"path": (folder + "/") + name, "text": text})
        return
    h = await folder.getFileHandle(name, {"create": True})
    w = await h.createWritable()
    await w.write(text)
    await w.close()
async def scan(first):
    if ((not folder) or needPerm) or (not running):
        return
    let files
    try:
        files = await listFolder()
    except Exception as e:
        return
    for f in files:
        if regex("^copy-", "i").test(f.name):
            continue
        const old = seen.get(f.name)
        seen.set(f.name, f.mtime)
        if (first or (old == undefined)) or (old == f.mtime):
            continue
        let text = ""
        let app = f.name.replace(regex("\\.radii$", "i"), "")
        try:
            text = await readIn(f)
            const o = JSON.parse(text)
            if o and o.app:
                app = o.app
        except Exception as e:
            continue
        app = APPS.find(lambda x: norm(x) == norm(app)) or app
        emit("sync", app, {"file": f.name, "text": text})
def setFolderLabel():
    $("tg-folder").textContent = (("Reconnect " + folderName) if needPerm else ("Watching " + folderName)) if folder else "Watch a folder…"
async def chooseFolder():
    if (folder and needPerm) and (not TI):
        try:
            if (await folder.requestPermission({"mode": "readwrite"})) == "granted":
                needPerm = False
                setFolderLabel()
                await scan(True)
                log("Reconnected to " + folderName)
        except Exception as e:
            pass
        return
    try:
        if TI:
            const p = await inv("radii_pick_dir")
            if not p:
                return
            folder = p
            folderName = p.split(regex("[\\\\/]", "")).pop() or p
            LS("trigger_folder_path", p)
        elif hasDir:
            folder = await window.showDirectoryPicker({"mode": "readwrite"})
            folderName = folder.name
            await idbSet("trigger_folder", folder)
        else:
            log("This browser cannot watch a folder. Chrome, Edge and the desktop app can!", True)
            return
        needPerm = False
        seen = new Map()
        setFolderLabel()
        await scan(True)
        log(("Watching " + folderName) + ": every .radii file in it now triggers rules when it changes")
    except Exception as e:
        if not (e and (e.name == "AbortError")):
            log(String((e and e.message) or e), True)
async def restoreFolder():
    try:
        if TI:
            const p = LS("trigger_folder_path")
            if not p:
                return
            folder = p
            folderName = p.split(regex("[\\\\/]", "")).pop() or p
        else:
            const h = await idbGet("trigger_folder")
            if not h:
                return
            folder = h
            folderName = h.name
            if (await h.queryPermission({"mode": "readwrite"})) != "granted":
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
    def _cbunqw_29(r):
        if (r.bad or (r.event != "every")) or (not r.every):
            return
        def _cbunqw_30():
            if not running:
                return
            flash(r)
            r.acts.forEach(lambda a: act(r, a, {"event": ("every " + r.every) + "s", "app": r.src}))
        timers.push(setInterval(_cbunqw_30, Math.max(1, r.every) * 1000))
    rules.forEach(_cbunqw_29)
def fireStart():
    def _cbunqw_31(r):
        if (not r.bad) and (r.event == "start"):
            flash(r)
            r.acts.forEach(lambda a: act(r, a, {"event": "start", "app": r.src}))
    rules.forEach(_cbunqw_31)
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
    def _cbunqw_32():
        LS("trigger_rules_v1", ta.value)
        load()
    ta.addEventListener("input", _cbunqw_32)
    def _cbunqw_33():
        setRunning(not running)
    $("tg-run").addEventListener("click", _cbunqw_33)
    $("tg-folder").addEventListener("click", chooseFolder)
    load()
    restoreFolder()
    def _cbunqw_34():
        scan(False)
    pollT = setInterval(_cbunqw_34, 1200)
    setTimeout(fireStart, 300)
    log("Radii Trigger is ready! Edit a document in another Radii tab, or watch a folder of .radii files!")
    def _cbunqw_35():
        return rules
    window.RadiiTrigger = {"parse": parse, "emit": emit, "rules": _cbunqw_35}
init()
