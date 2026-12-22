# radix: js wrap
# ========================================================
# CABINET — file drawer: upload, cards, share-as-a-file!
# Persisted via localStorage: cabinet_drawer_v1
# Share format: .kc (JSON bundle, legacy .drawer supported)!
# ========================================================
js("'use strict'")
DRAWER_KEY = "cabinet_drawer_v1"
DRAWER_FORMAT = "kc"
DRAWER_FORMAT_LEGACY = "cabinet-drawer"
drawers = []
activeDrawerId = None
lightboxFileId = None
currentTagFilter = ""
currentFolderPath = []
# array of folder IDs representing the path
# Tracks the in-app file being dragged (dataTransfer can silently drop it)!
cabinetDragFileId = None
# Tracks the in-app folder being dragged!
cabinetDragFolderId = None
# Right/middle-button or two-finger drags reorder instead of move/merge!
cabinetDragButton = 0
cabinetReorderMode = False
# Folder detail accordions open below filenames (persist across renders)!
openDetailIds = {}
# Armed Connector waiting for the user to pick a file to move inside!
cabinetPickInsideId = None
# Armed Connector waiting for the user to pick a file to link!
cabinetPickLinkId = None
# Armed Merge waiting for the user to pick a Branch/Node to absorb!
cabinetPickMergeId = None
# Card vs list view for the file grid (persisted)!
VIEW_MODE_KEY = "cabinet_view_mode_v1"
cabinetViewMode = "cards"
def applyCabinetViewMode():
    try:
        const grid = document.getElementById("file-grid")
        if grid:
            grid.classList.toggle("list-view", cabinetViewMode == "list")
        const listBtn = document.getElementById("view-list-btn")
        const cardsBtn = document.getElementById("view-cards-btn")
        if listBtn:
            listBtn.classList.toggle("active", cabinetViewMode == "list")
        if cardsBtn:
            cardsBtn.classList.toggle("active", cabinetViewMode != "list")
    except Exception as e:
        pass
def setCabinetViewMode(mode):
    cabinetViewMode = "list" if (mode == "list") else "cards"
    try:
        localStorage.setItem(VIEW_MODE_KEY, cabinetViewMode)
    except Exception as e:
        pass
    applyCabinetViewMode()
def loadCabinetViewMode():
    try:
        const raw = localStorage.getItem(VIEW_MODE_KEY)
        cabinetViewMode = "list" if (raw == "list") else "cards"
    except Exception as e:
        cabinetViewMode = "cards"
    applyCabinetViewMode()
DRAWERS_KEY = "cabinet_drawers_v1"
ACTIVE_KEY = "cabinet_active_drawer"
# ---- Persistent storage: localStorage (fast, tiny ~5MB) + IndexedDB (big, async)!
# Large music/movie files blow past localStorage quota, so the full state
# (including dataUrls) is mirrored to IndexedDB. localStorage keeps a fast
# sync snapshot (possibly lite without big dataUrls) for instant first paint!
IDB_DB = "radii-cabinet" + (window.RadiiFile.suffix() if window.RadiiFile else "")
IDB_STORE = "kv"
IDB_KEY = "cabinet_state_v1"
idbSaveTimer = None
lastPersistOverflow = False
localSavedAt = 0
def openCabinetDB():
    try:
        if (typeof(indexedDB)) == "undefined":
            return Promise.reject(new Error("no-indexeddb"))
        if window._cabinetDBPromise:
            return window._cabinetDBPromise
        def _cbkc5d_1(resolve, reject):
            try:
                const req = indexedDB.open(IDB_DB, 1)
                def _cbkc5d_2():
                    try:
                        req.result.createObjectStore(IDB_STORE)
                    except Exception as e:
                        pass
                req.onupgradeneeded = _cbkc5d_2
                def _cbkc5d_3():
                    resolve(req.result)
                req.onsuccess = _cbkc5d_3
                def _cbkc5d_4():
                    reject(req.error or new Error("idb-open-failed"))
                req.onerror = _cbkc5d_4
                def _cbkc5d_5():
                    reject(new Error("idb-blocked"))
                req.onblocked = _cbkc5d_5
            except Exception as e:
                reject(e)
        window._cabinetDBPromise = new Promise(_cbkc5d_1)
        return window._cabinetDBPromise
    except Exception as e:
        return Promise.reject(e)
def idbSetState(state):
    def _cbkc5d_6(db):
        def _cbkc5d_7(resolve, reject):
            try:
                const tx = db.transaction(IDB_STORE, "readwrite")
                const store = tx.objectStore(IDB_STORE)
                const req = store.put(state, IDB_KEY)
                def _cbkc5d_8():
                    resolve(True)
                req.onsuccess = _cbkc5d_8
                def _cbkc5d_9():
                    reject(req.error or new Error("idb-put-failed"))
                req.onerror = _cbkc5d_9
            except Exception as e:
                reject(e)
        return new Promise(_cbkc5d_7)
    return openCabinetDB().then(_cbkc5d_6)
def idbGetState():
    def _cbkc5d_10(db):
        def _cbkc5d_11(resolve, reject):
            try:
                const tx = db.transaction(IDB_STORE, "readonly")
                const store = tx.objectStore(IDB_STORE)
                const req = store.get(IDB_KEY)
                def _cbkc5d_12():
                    resolve(req.result or None)
                req.onsuccess = _cbkc5d_12
                def _cbkc5d_13():
                    reject(req.error or new Error("idb-get-failed"))
                req.onerror = _cbkc5d_13
            except Exception as e:
                reject(e)
        return new Promise(_cbkc5d_11)
    return openCabinetDB().then(_cbkc5d_10)
def stripLargeDataUrls(drawerList, maxLen):
    def _cbkc5d_14(d):
        def stripFolder(folder):
            kind = normFolderKind(folder.kind)
            def _cbkc5d_15(f):
                url = String(f.dataUrl or "")
                return {"id": f.id, "name": f.name, "type": f.type, "size": f.size, "tags": f.tags or [], "dataUrl": "" if (url.length > maxLen) else url}
            return {"id": folder.id, "name": folder.name, "kind": kind, "note": String(folder.note or "").substring(0, 280), "powered": (folder.powered != False) if (kind == "node") else undefined, "links": cleanLinks(folder.links) if kindHoldsLinks(kind) else [], "entries": cleanLogEntries(folder.entries) if (kind == "log") else [], "code": cleanBranchCode(folder.code) if (kind == "branch") else undefined, "color": cleanBranchColor(folder.color) if (kind == "branch") else undefined, "notes": cleanMergeNotes(folder.notes) if (kind == "merge") else [], "tags": folder.tags or [], "files": (folder.files or []).map(_cbkc5d_15), "folders": (folder.folders or []).map(stripFolder)}
        root = stripFolder({"id": d.id, "name": d.name, "tags": [], "files": d.files, "folders": d.folders})
        return {"id": root.id, "name": root.name, "files": root.files, "folders": root.folders}
    return (drawerList or []).map(_cbkc5d_14)
def stateDataBytes(drawerList):
    n = 0
    def walk(folder):
        def _cbkc5d_16(f):
            n += String(f.dataUrl or "").length
        (folder.files or []).forEach(_cbkc5d_16)
        (folder.folders or []).forEach(walk)
    (drawerList or []).forEach(walk)
    return n
def queueIDBSave():
    try:
        if idbSaveTimer:
            clearTimeout(idbSaveTimer)
        def _cbkc5d_17():
            idbSaveTimer = None
            snapshot = {"drawers": drawers, "activeId": activeDrawerId, "savedAt": Date.now()}
            def _cbkc5d_18():
                try:
                    window._cabinetIDBOk = True
                except Exception as e:
                    pass
                updateStorageFoot()
            def _cbkc5d_19():
                try:
                    window._cabinetIDBOk = False
                except Exception as e:
                    pass
                updateStorageFoot()
            idbSetState(snapshot).then(_cbkc5d_18).catch(_cbkc5d_19)
        idbSaveTimer = setTimeout(_cbkc5d_17, 250)
    except Exception as e:
        pass
def updateStorageFoot():
    try:
        const foot = document.getElementById("drawer-foot-count")
        if not foot:
            return
        if lastPersistOverflow:
            foot.title = "Large files exceed localStorage — full library kept in browser database (IndexedDB)!"
        else:
            foot.title = ""
    except Exception as e:
        pass
def loadFromIDBAsync():
    def _cbkc5d_20(record):
        if ((not record) or (not Array.isArray(record.drawers))) or (not record.drawers.length):
            return
        # Strictly newer only! A bigger-but-older snapshot is stale data
        # (e.g. an absorb/delete that shrank localStorage must never resurrect)!
        # IDB snapshots always fire after the local save that queued them,
        # so a fuller IDB is naturally newer and still wins when it should!
        idbNewer = (Number(record.savedAt) or 0) > (localSavedAt or 0)
        if idbNewer:
            try:
                def _cbkc5d_21(d):
                    cd = {"id": String(d.id or uid()), "name": String(d.name or "My Drawer").substring(0, 60) or "My Drawer", "files": cleanFiles(d.files), "folders": cleanFolders(d.folders)}
                    if Array.isArray(d.comments) and d.comments.length:
                        cd.comments = d.comments
                    return cd
                drawers = record.drawers.map(_cbkc5d_21)
                def _cbkc5d_22(d):
                    return d.id == record.activeId
                if record.activeId and drawers.some(_cbkc5d_22):
                    activeDrawerId = record.activeId
                D()
                renderDrawer()
            except Exception as e:
                pass
    def _cbkc5d_23():
        pass
    idbGetState().then(_cbkc5d_20).catch(_cbkc5d_23)
def D():
    for d in drawers:
        if d.id == activeDrawerId:
            return d
    if not drawers.length:
        const fresh = {"id": uid(), "name": "My Drawer", "files": [], "folders": []}
        drawers.push(fresh)
        activeDrawerId = fresh.id
    else:
        activeDrawerId = drawers[0].id
    return drawers[0]
ICON_CLOSED = "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"1em\" height=\"1em\" viewBox=\"0 0 16 16\"><path d=\"M0 0h16v16H0z\" fill=\"none\" /><path fill=\"currentColor\" fill-rule=\"evenodd\" d=\"m6.44 4.06l.439.44H12.5A1.5 1.5 0 0 1 14 6v5a1.5 1.5 0 0 1-1.5 1.5h-9A1.5 1.5 0 0 1 2 11V4.5A1.5 1.5 0 0 1 3.5 3h1.257a1.5 1.5 0 0 1 1.061.44zM.5 4.5a3 3 0 0 1 3-3h1.257a3 3 0 0 1 2.122.879L7.5 3h5a3 3 0 0 1 3 3v5a3 3 0 0 1-3 3h-9a3 3 0 0 1-3-3zm4.25 2a.75.75 0 0 0 0 1.5h6.5a.75.75 0 0 0 0-1.5z\" clip-rule=\"evenodd\" /></svg>"
ICON_OPEN = "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"1em\" height=\"1em\" viewBox=\"0 0 16 16\"><path d=\"M0 0h16v16H0z\" fill=\"none\" /><path fill=\"currentColor\" fill-rule=\"evenodd\" d=\"m6.379 4.5l-.44-.44l-.621-.62A1.5 1.5 0 0 0 4.258 3H3a1.5 1.5 0 0 0-1.5 1.5v5.25l1.376-2.293A3 3 0 0 1 5.45 6h7.05A1.5 1.5 0 0 0 11 4.5zM14 6.026V6a3 3 0 0 0-3-3H7l-.621-.621A3 3 0 0 0 4.257 1.5H3a3 3 0 0 0-3 3V11a3 3 0 0 0 3 3h8.301a3 3 0 0 0 2.573-1.457l1.791-2.985A2.35 2.35 0 0 0 14 6.026M10 12.5h1.301a1.5 1.5 0 0 0 1.287-.728l1.791-2.986l1.286.772l-1.286-.772a.85.85 0 0 0-.728-1.286H5.449a1.5 1.5 0 0 0-1.287.728l-1.791 2.986a.85.85 0 0 0 .728 1.286z\" clip-rule=\"evenodd\" /></svg>"
# Web Audio blip synth (lazy AudioContext, user-gesture safe)!
# Fix: ctx.resume() is async! Playing immediately while suspended = silent sometimes!
def ensureCabinetAudioCtx():
    try:
        const Ctx = window.AudioContext or window.webkitAudioContext
        if not Ctx:
            return None
        let ctx = window._cabinetAudioCtx
        if (not ctx) or (ctx.state == "closed"):
            ctx = new Ctx()
            window._cabinetAudioCtx = ctx
        if ctx.state == "suspended":
            try:
                const p = ctx.resume()
                if p and ((typeof(p.catch)) == "function"):
                    def _cbkc5d_24():
                        pass
                    p.catch(_cbkc5d_24)
            except Exception as e:
                pass
        return ctx
    except Exception as e:
        return None
def playCabinetSound(frequency, duration):
    try:
        const Ctx = window.AudioContext or window.webkitAudioContext
        if not Ctx:
            return
        let ctx = window._cabinetAudioCtx
        if (not ctx) or (ctx.state == "closed"):
            ctx = new Ctx()
            window._cabinetAudioCtx = ctx
        const freq = frequency or 600
        const dur = duration or 0.08
        def _cbkc5d_25():
            try:
                if ctx.state == "suspended":
                    return
                const t = ctx.currentTime
                const oscillator = ctx.createOscillator()
                const gainNode = ctx.createGain()
                oscillator.type = "sine"
                oscillator.frequency.value = freq
                gainNode.gain.setValueAtTime(0.14, t)
                gainNode.gain.exponentialRampToValueAtTime(0.001, t + dur)
                oscillator.connect(gainNode)
                gainNode.connect(ctx.destination)
                def _cbkc5d_26():
                    try:
                        oscillator.disconnect()
                    except Exception as e:
                        pass
                    try:
                        gainNode.disconnect()
                    except Exception as e:
                        pass
                oscillator.onended = _cbkc5d_26
                oscillator.start(t)
                oscillator.stop(t + dur)
            except Exception as e:
                pass
        const playTone = _cbkc5d_25
        if ctx.state == "suspended":
            try:
                const p = ctx.resume()
                if p and ((typeof(p.then)) == "function"):
                    p.then(playTone, playTone)
                else:
                    setTimeout(playTone, 0)
            except Exception as e:
                setTimeout(playTone, 0)
        else:
            playTone()
    except Exception as e:
        pass
def uid():
    return ("f" + Date.now().toString(36)) + Math.floor(Math.random() * 1e9).toString(36)
def escHtml(s):
    def _cbkc5d_27(ch):
        return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;", "'": "&#39;"}[ch]
    return String("" if (s == None) else s).replace(regex("[&<>\"']", "g"), _cbkc5d_27)
# ---- Keydown lite: render a safe subset of Writeout Keydown codes in Node notes!
# Supports **bold**, *italic*, `code`, ~G~/~U~/~B~/~S~/~L~/~E~ gels,
# and gel chips #C# #O# #G# #R# #PR# #PK# #Y# #B# #L# #T# #GL# #SL# #W# #BK# #FG# #TU#!
KD_CHIP_CLASSES = {"C": "kd-chip-cyan", "O": "kd-chip-orange", "G": "kd-chip-green", "R": "kd-chip-red", "PR": "kd-chip-purple", "PK": "kd-chip-pink", "Y": "kd-chip-yellow", "B": "kd-chip-blue", "L": "kd-chip-lime", "T": "kd-chip-teal", "GL": "kd-chip-gold", "SL": "kd-chip-slate", "W": "kd-chip-white", "BK": "kd-chip-black", "FG": "kd-chip-fog", "TU": "kd-chip-turquoise"}
def renderKeydownNote(text):
    safe = escHtml(text)
    def _cbkc5d_28(m, code, inner):
        return ((("<span class=\"kd-chip " + (KD_CHIP_CLASSES[code] or "kd-chip-cyan")) + "\">") + inner) + "</span>"
    return safe.replace(regex("`([^`\\n]+)`", "g"), "<code class=\"kd-code\">$1</code>").replace(regex("\\*\\*([^\\n*]+)\\*\\*", "g"), "<strong>$1</strong>").replace(regex("(^|[\\s(])\\*([^*\\n]+)\\*", "g"), "$1<em>$2</em>").replace(regex("~G~([^~\\n]+)~G~", "g"), "<span class=\"kd-gel\">$1</span>").replace(regex("~U~([^~\\n]+)~U~", "g"), "<span class=\"kd-ul\">$1</span>").replace(regex("~B~([^~\\n]+)~B~", "g"), "<span class=\"kd-badge\">$1</span>").replace(regex("~S~([^~\\n]+)~S~", "g"), "<span class=\"kd-spark\">$1</span>").replace(regex("~L~([^~\\n]+)~L~", "g"), "<span class=\"kd-glow\">$1</span>").replace(regex("~E~([^~\\n]+)~E~", "g"), "<span class=\"kd-emboss\">$1</span>").replace(regex("#(PR|PK|GL|SL|BK|FG|TU|C|O|G|R|Y|B|L|T|W)#([^#\\n]+)#", "g"), _cbkc5d_28)
# Folder kinds: folder, node, connector, linker, log, branch, merge!
def normFolderKind(kind):
    return "node" if (kind == "node") else ("connector" if (kind == "connector") else ("linker" if (kind == "linker") else ("log" if (kind == "log") else ("branch" if (kind == "branch") else ("merge" if (kind == "merge") else "folder")))))
def folderHoldsLinks(folder):
    return kindHoldsLinks(normFolderKind(folder and folder.kind))
def kindHoldsLinks(kind):
    return (kind == "connector") or (kind == "linker")
def cleanLogEntries(entries):
    def _cbkc5d_29(e):
        return e and ((typeof(e.text)) == "string")
    def _cbkc5d_30(e):
        return {"id": String(e.id or uid()), "text": String(e.text).substring(0, 280), "addedAt": Number(e.addedAt) or Date.now()}
    return (entries if Array.isArray(entries) else []).filter(_cbkc5d_29).map(_cbkc5d_30)
def cleanMergeNotes(notes):
    def _cbkc5d_31(n):
        return n and ((typeof(n.note)) == "string")
    def _cbkc5d_32(n):
        return {"id": String(n.id or uid()), "from": String(n.from or "").substring(0, 60), "note": String(n.note).substring(0, 280), "at": Number(n.at) or Date.now()}
    return (notes if Array.isArray(notes) else []).filter(_cbkc5d_31).map(_cbkc5d_32)
# Branch codes: 4 chars from the lineage dictionary (no zero)!
BRANCH_DICT = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz1234567890"
def genBranchCode():
    code = ""
    cfor let i = 0; i < 4; i += 1:
        code += BRANCH_DICT[Math.floor(Math.random() * BRANCH_DICT.length)]
    return code
def uniqueBranchCode():
    seen = {}
    js(r"""(function walk(folder) {
      (folder.folders || []).forEach(function (sub) {
        if (sub.code) seen[sub.code] = true;
        walk(sub);
      });
    })(D());""")
    code = genBranchCode()
    guard = 0
    js(r"""while (seen[code] && guard++ < 50) code = genBranchCode();""")
    return code
def cleanBranchCode(code):
    s = String(code or "")
    return s if regex("^[A-Za-z0-9]{4}$", "").test(s) else genBranchCode()
def cleanBranchColor(color):
    s = String(color or "")
    return s if regex("^#[0-9a-fA-F]{6}$", "").test(s) else ""
# Darken a hex color for gradient bottoms!
def shadeHex(hex, f):
    rgb = hexToRgb(hex)
    if not rgb:
        return ""
    r = Math.max(0, Math.min(255, Math.round(rgb.r * f)))
    g = Math.max(0, Math.min(255, Math.round(rgb.g * f)))
    b = Math.max(0, Math.min(255, Math.round(rgb.b * f)))
    return rgbToHex(r, g, b)
def hexToRgb(hex):
    m = regex("^#([0-9a-fA-F]{6})$", "").exec(String(hex or ""))
    if not m:
        return None
    n = parseInt(m[1], 16)
    return {"r": (n >> 16) & 255, "g": (n >> 8) & 255, "b": n & 255}
def rgbToHex(r, g, b):
    r = Math.max(0, Math.min(255, Math.round(Number(r) or 0)))
    g = Math.max(0, Math.min(255, Math.round(Number(g) or 0)))
    b = Math.max(0, Math.min(255, Math.round(Number(b) or 0)))
    return "#" + ((((1 << 24) + (r << 16)) + (g << 8)) + b).toString(16).slice(1)
# All Branch codes in this drawer (lineage tags glow green)!
def branchCodeSet():
    out = {}
    js(r"""(function walk(folder) {
      (folder.folders || []).forEach(function (sub) {
        if (sub.kind === 'branch' && sub.code) out[sub.code] = true;
        walk(sub);
      });
    })(D());""")
    return out
# Which connectors/linkers link to this file? Used for the linked tag!
def findLinkingFolders(fileId):
    out = []
    def walk(folder):
        def _cbkc5d_33(sub):
            def _cbkc5d_34(l):
                return l.fileId == fileId
            if folderHoldsLinks(sub) and (sub.links or []).some(_cbkc5d_34):
                out.push(sub)
            walk(sub)
        (folder.folders or []).forEach(_cbkc5d_33)
    walk(D())
    return out
# Which connectors link to this folder? Folders show their admirers too!
def findFoldersLinkingFolder(folderId):
    out = []
    def walk(folder):
        def _cbkc5d_35(sub):
            def _cbkc5d_36(l):
                return l.folderId == folderId
            if (sub.kind == "connector") and (sub.links or []).some(_cbkc5d_36):
                out.push(sub)
            walk(sub)
        (folder.folders or []).forEach(_cbkc5d_35)
    walk(D())
    return out
def fmtSize(bytes):
    n = Number(bytes) or 0
    if n < 1024:
        return n + " B"
    if n < (1024 * 1024):
        return (Math.round(n / 102.4) / 10) + " KB"
    if n < ((1024 * 1024) * 1024):
        return (Math.round(n / 104857.6) / 10) + " MB"
    return (Math.round(n / 107374182.4) / 10) + " GB"
def isImageFile(type, name):
    if regex("^image\\/", "").test(type or ""):
        return True
    return regex("\\.(png|jpe?g|gif|webp|svg|bmp|ico|avif)$", "i").test(name or "")
def isAudioFile(type, name):
    if regex("^audio\\/", "").test(type or ""):
        return True
    return regex("\\.(wav|mp3|ogg|oga|m4a|flac)$", "i").test(name or "")
def isVideoFile(type, name):
    if regex("^video\\/", "").test(type or ""):
        return True
    return regex("\\.(mp4|mkv|mov|webm|avi)$", "i").test(name or "")
def radiiFileKind(name):
    m = String(name or "").match(regex("\\.([a-z0-9]{2,4})$", "i"))
    ext = m[1].toLowerCase() if m else ""
    if ext == "kd":
        return "kd"
    if ext == "ks":
        return "ks"
    if ext == "kv":
        return "kv"
    if ext == "ka":
        return "ka"
    if ext == "kb":
        return "kb"
    if ((ext == "kfe") or (ext == "kfv")) or (ext == "kfa"):
        return "kf"
    return ""
def fileExt(name):
    m = String(name or "").match(regex("\\.([a-z0-9]{1,8})$", "i"))
    return m[1].toUpperCase() if m else "FILE"
def totalBytes():
    def countFolder(folder):
        def _cbkc5d_37(a, f):
            return a + (Number(f.size) or 0)
        total = (folder.files or []).reduce(_cbkc5d_37, 0)
        def _cbkc5d_38(f):
            total += countFolder(f)
        (folder.folders or []).forEach(_cbkc5d_38)
        return total
    return countFolder(D())
def cleanFiles(files):
    def _cbkc5d_39(f):
        return f and ((typeof(f.name)) == "string")
    def _cbkc5d_40(f):
        out = {"id": String(f.id or uid()), "name": f.name, "type": String(f.type or ""), "size": Number(f.size) or 0, "dataUrl": String(f.dataUrl or ""), "tags": f.tags if Array.isArray(f.tags) else []}
        if Array.isArray(f.comments) and f.comments.length:
            out.comments = f.comments
        return out
    return (files if Array.isArray(files) else []).filter(_cbkc5d_39).map(_cbkc5d_40)
def cleanLinks(links):
    def _cbkc5d_41(l):
        return l and ((((typeof(l.fileId)) == "string") and l.fileId) or (((typeof(l.folderId)) == "string") and l.folderId))
    def _cbkc5d_42(l):
        out = {"id": String(l.id or uid()), "addedAt": Number(l.addedAt) or Date.now()}
        if ((typeof(l.fileId)) == "string") and l.fileId:
            out.fileId = l.fileId
        if ((typeof(l.folderId)) == "string") and l.folderId:
            out.folderId = l.folderId
        return out
    return (links if Array.isArray(links) else []).filter(_cbkc5d_41).map(_cbkc5d_42)
def cleanFolders(folders):
    def _cbkc5d_43(f):
        return f and ((typeof(f.name)) == "string")
    def _cbkc5d_44(f):
        kind = normFolderKind(f.kind)
        cf = {"id": String(f.id or uid()), "name": f.name, "kind": kind, "note": String(f.note or "").substring(0, 280), "powered": (f.powered != False) if (kind == "node") else undefined, "links": cleanLinks(f.links) if kindHoldsLinks(kind) else [], "entries": cleanLogEntries(f.entries) if (kind == "log") else [], "code": cleanBranchCode(f.code) if (kind == "branch") else undefined, "color": cleanBranchColor(f.color) if (kind == "branch") else undefined, "notes": cleanMergeNotes(f.notes) if (kind == "merge") else [], "tags": f.tags if Array.isArray(f.tags) else [], "files": cleanFiles(f.files), "folders": cleanFolders(f.folders)}
        if Array.isArray(f.comments) and f.comments.length:
            cf.comments = f.comments
        return cf
    return (folders if Array.isArray(folders) else []).filter(_cbkc5d_43).map(_cbkc5d_44)
def saveDrawer():
    payload = {"drawers": drawers, "activeId": activeDrawerId, "savedAt": Date.now()}
    ok = True
    try:
        localStorage.setItem(DRAWERS_KEY, JSON.stringify(payload))
        lastPersistOverflow = False
        localSavedAt = payload.savedAt
    except Exception as e:
        ok = False
        lastPersistOverflow = True
        # Lite fallback: keep names/tags/structure in localStorage without big blobs!
        try:
            let lite = None
            try:
                lite = {"drawers": stripLargeDataUrls(drawers, 100 * 1024), "activeId": activeDrawerId, "savedAt": payload.savedAt, "lite": True}
                localStorage.setItem(DRAWERS_KEY, JSON.stringify(lite))
            except Exception as e2:
                lite = {"drawers": stripLargeDataUrls(drawers, 0), "activeId": activeDrawerId, "savedAt": payload.savedAt, "lite": True}
                try:
                    localStorage.setItem(DRAWERS_KEY, JSON.stringify(lite))
                except Exception as e3:
                    try:
                        localStorage.removeItem(DRAWERS_KEY)
                    except Exception as _:
                        pass
            localSavedAt = payload.savedAt
        except Exception as _:
            pass
    queueIDBSave()
    updateStorageFoot()
    # Live collaboration listens here (collab-cabinet.js)!
    try:
        if (typeof(window.onCabinetChange)) == "function":
            window.onCabinetChange()
    except Exception as e:
        pass
    return ok
def loadDrawer():
    try:
        const raw = localStorage.getItem(DRAWERS_KEY)
        if raw:
            const parsed = JSON.parse(raw)
            if (parsed and Array.isArray(parsed.drawers)) and parsed.drawers.length:
                def _cbkc5d_45(d):
                    cd = {"id": String(d.id or uid()), "name": String(d.name or "My Drawer").substring(0, 60) or "My Drawer", "files": cleanFiles(d.files), "folders": cleanFolders(d.folders)}
                    if Array.isArray(d.comments) and d.comments.length:
                        cd.comments = d.comments
                    return cd
                drawers = parsed.drawers.map(_cbkc5d_45)
                activeDrawerId = parsed.activeId or drawers[0].id
                localSavedAt = Number(parsed.savedAt) or 0
                # If localStorage only holds a lite snapshot, the blobs live in IndexedDB!
                lastPersistOverflow = not (not parsed.lite)
                D()
                updateStorageFoot()
                return True
        # One-time legacy migration (single-drawer era)!
        const legacy = localStorage.getItem(DRAWER_KEY)
        if legacy:
            const parsed = JSON.parse(legacy)
            if parsed and Array.isArray(parsed.files):
                drawers = [{"id": uid(), "name": String(parsed.name or "My Drawer").substring(0, 60) or "My Drawer", "files": cleanFiles(parsed.files), "folders": []}]
                activeDrawerId = drawers[0].id
                try:
                    localStorage.removeItem(DRAWER_KEY)
                except Exception as e:
                    pass
                saveDrawer()
                return True
    except Exception as e:
        pass
    drawers = []
    activeDrawerId = None
    D()
    return False
# ---- Share-as-a-file (.kc readable-YAML bundle, legacy JSON supported!) ----
# Readable first: names, types, sizes and tags sit above each data blob!
def yamlEscape(s):
    s = String("" if (s == None) else s)
    if ((s == "") or (s != s.trim())) or (s.length > 120):
        return ("\"" + s.replace(regex("\\\\", "g"), "\\\\").replace(regex("\"", "g"), "\\\"").replace(regex("\\n", "g"), "\\n").replace(regex("\\t", "g"), "\\t").replace(regex("\\r", "g"), "\\r")) + "\""
    if (((regex("^[A-Za-z0-9][A-Za-z0-9 _.\\/+~|-]*$", "").test(s) and (not regex("^(true|false|null|~|[-+]?[0-9][0-9.,]*)$", "i").test(s))) and (s.indexOf(": ") == (-1))) and (s.indexOf(" #") == (-1))) and (s.indexOf(",") == (-1)):
        return s
    return ("\"" + s.replace(regex("\\\\", "g"), "\\\\").replace(regex("\"", "g"), "\\\"").replace(regex("\\n", "g"), "\\n").replace(regex("\\t", "g"), "\\t").replace(regex("\\r", "g"), "\\r")) + "\""
def yamlUnquote(s):
    s = String("" if (s == None) else s).trim()
    if ((s.length >= 2) and (s[0] == "\"")) and (s[s.length - 1] == "\""):
        def _cbkc5d_46(m, c):
            return "\n" if (c == "n") else ("\t" if (c == "t") else ("\r" if (c == "r") else c))
        return s.slice(1, -1).replace(regex("\\\\(\\\\|\"|n|t|r)", "g"), _cbkc5d_46)
    return s
def yamlFlowTags(tags):
    arr = tags if Array.isArray(tags) else []
    def _cbkc5d_47(t):
        return yamlEscape(t)
    return ("[" + arr.map(_cbkc5d_47).join(", ")) + "]"
def yamlFlowItems(s):
    s = String("" if (s == None) else s).trim()
    if (s == "") or (s == "[]"):
        return []
    if (s[0] != "[") or (s[s.length - 1] != "]"):
        return []
    inner = s.slice(1, -1).trim()
    if not inner:
        return []
    out = []
    cur = ""
    inQ = False
    cfor let i = 0; i < inner.length; i += 1:
        const ch = inner[i]
        if (ch == "\"") and ((i == 0) or (inner[i - 1] != "\\")):
            inQ = not inQ
            cur += ch
        elif (ch == ",") and (not inQ):
            out.push(cur.trim())
            cur = ""
        else:
            cur += ch
    out.push(cur.trim())
    res = []
    cfor let j = 0; j < out.length; j += 1:
        if out[j] == "":
            continue
        res.push(yamlUnquote(out[j]))
    return res
def kcPad(n):
    s = ""
    cfor let i = 0; i < n; i += 1:
        s += " "
    return s
def kcEmitFiles(files, indent, out):
    files = files if Array.isArray(files) else []
    if not files.length:
        out.push(kcPad(indent) + "files: []")
        return
    out.push(kcPad(indent) + "files:")
    def _cbkc5d_48(f):
        pad = kcPad(indent + 2)
        out.push((pad + "- id: ") + yamlEscape(f.id))
        out.push((pad + "  name: ") + yamlEscape(f.name))
        out.push((pad + "  type: ") + yamlEscape(f.type))
        out.push((pad + "  size: ") + (Number(f.size) or 0))
        out.push((pad + "  tags: ") + yamlFlowTags(f.tags))
        data = String(f.dataUrl or "")
        if data:
            out.push(pad + "  data: |-")
            out.push((pad + "    ") + data)
        else:
            out.push(pad + "  data: \"\"")
    files.forEach(_cbkc5d_48)
def kcEmitLinks(links, indent, out):
    links = links if Array.isArray(links) else []
    if not links.length:
        out.push(kcPad(indent) + "links: []")
        return
    out.push(kcPad(indent) + "links:")
    def _cbkc5d_49(l):
        pad = kcPad(indent + 2)
        out.push((pad + "- id: ") + yamlEscape(l.id))
        if l.fileId:
            out.push((pad + "  fileId: ") + yamlEscape(l.fileId))
        if l.folderId:
            out.push((pad + "  folderId: ") + yamlEscape(l.folderId))
        out.push((pad + "  addedAt: ") + (Number(l.addedAt) or 0))
    links.forEach(_cbkc5d_49)
def kcEmitEntries(entries, indent, out):
    entries = entries if Array.isArray(entries) else []
    if not entries.length:
        out.push(kcPad(indent) + "entries: []")
        return
    out.push(kcPad(indent) + "entries:")
    def _cbkc5d_50(en):
        pad = kcPad(indent + 2)
        out.push((pad + "- id: ") + yamlEscape(en.id))
        out.push((pad + "  text: ") + yamlEscape(en.text))
        out.push((pad + "  addedAt: ") + (Number(en.addedAt) or 0))
    entries.forEach(_cbkc5d_50)
def kcEmitMergeNotes(notes, indent, out):
    notes = notes if Array.isArray(notes) else []
    if not notes.length:
        out.push(kcPad(indent) + "notes: []")
        return
    out.push(kcPad(indent) + "notes:")
    def _cbkc5d_51(n):
        pad = kcPad(indent + 2)
        out.push((pad + "- id: ") + yamlEscape(n.id))
        out.push((pad + "  from: ") + yamlEscape(n.from))
        out.push((pad + "  note: ") + yamlEscape(n.note))
        out.push((pad + "  at: ") + (Number(n.at) or 0))
    notes.forEach(_cbkc5d_51)
def kcEmitFolders(folders, indent, out):
    folders = folders if Array.isArray(folders) else []
    if not folders.length:
        out.push(kcPad(indent) + "folders: []")
        return
    out.push(kcPad(indent) + "folders:")
    def _cbkc5d_52(f):
        kind = normFolderKind(f.kind)
        pad = kcPad(indent + 2)
        out.push((pad + "- id: ") + yamlEscape(f.id))
        out.push((pad + "  name: ") + yamlEscape(f.name))
        out.push((pad + "  kind: ") + kind)
        if f.note:
            out.push((pad + "  note: ") + yamlEscape(f.note))
        if kind == "node":
            out.push((pad + "  powered: ") + ("false" if (f.powered == False) else "true"))
        if kind == "branch":
            out.push((pad + "  code: ") + yamlEscape(f.code or ""))
            if f.color:
                out.push((pad + "  color: ") + yamlEscape(f.color))
        out.push((pad + "  tags: ") + yamlFlowTags(f.tags))
        kcEmitFiles(f.files, indent + 4, out)
        kcEmitFolders(f.folders, indent + 4, out)
        if kindHoldsLinks(kind):
            kcEmitLinks(f.links, indent + 4, out)
        if kind == "log":
            kcEmitEntries(f.entries, indent + 4, out)
        if kind == "merge":
            kcEmitMergeNotes(f.notes, indent + 4, out)
    folders.forEach(_cbkc5d_52)
def kcStringifyDrawer(name, files, folders):
    out = ["---", "app: \"Radii Cabinet\"", ("format: \"" + DRAWER_FORMAT) + "\"", "version: 1", "name: " + yamlEscape(name), ("exported_at: \"" + new Date().toISOString()) + "\"", "---", ""]
    kcEmitFiles(files, 0, out)
    kcEmitFolders(folders, 0, out)
    return out.join("\n") + "\n"
def cabinetSerializeDrawer():
    return kcStringifyDrawer(D().name, D().files, D().folders)
# ---- Minimal YAML-subset reader (frontmatter + our schema only!) ----
def kcYamlIndent(line):
    m = String(line).match(regex("^ *", ""))
    return m[0].length if m else 0
# Flow lists (tags) keep their raw form for the quote-aware splitter!
def kcScalar(key, val):
    return val if (key == "tags") else yamlUnquote(val)
def kcParseBlock(lines, pos, baseIndent):
    obj = {}
    while pos < lines.length:
        const raw = lines[pos]
        if (raw.trim() == "") or raw.trim().startsWith("#"):
            pos += 1
            continue
        const ind = kcYamlIndent(raw)
        if ind != baseIndent:
            break
        const m = raw.trim().match(regex("^([A-Za-z0-9_]+):\\s*(.*)$", ""))
        if not m:
            pos += 1
            continue
        const key = m[1]
        const val = m[2].trim()
        pos += 1
        if val == "|-":
            const r = kcParseLiteral(lines, pos, ind)
            obj[key] = r.text
            pos = r.pos
        elif val == "":
            let p2 = pos
            while (p2 < lines.length) and (lines[p2].trim() == ""):
                p2 += 1
            if (p2 < lines.length) and regex("^\\s*-\\s", "").test(lines[p2]):
                const r = kcParseList(lines, p2, kcYamlIndent(lines[p2]))
                obj[key] = r.items
                pos = r.pos
            else:
                obj[key] = []
        else:
            obj[key] = kcScalar(key, val)
    return {"obj": obj, "pos": pos}
def kcParseLiteral(lines, pos, keyIndent):
    buf = []
    strip = None
    while pos < lines.length:
        const l2 = lines[pos]
        if l2.trim() == "":
            buf.push("")
            pos += 1
            continue
        const i2 = kcYamlIndent(l2)
        if i2 <= keyIndent:
            break
        if strip is null:
            strip = i2
        buf.push(l2.slice(strip))
        pos += 1
    while buf.length and (buf[buf.length - 1] == ""):
        buf.pop()
    return {"text": buf.join("\n"), "pos": pos}
def kcParseList(lines, pos, listIndent):
    items = []
    while pos < lines.length:
        const raw = lines[pos]
        if (raw.trim() == "") or raw.trim().startsWith("#"):
            pos += 1
            continue
        const ind = kcYamlIndent(raw)
        if ind != listIndent:
            break
        const t = raw.trim()
        if (t != "-") and (not t.startsWith("- ")):
            break
        const rest = "" if (t == "-") else t.slice(2)
        pos += 1
        const item = {}
        if rest != "":
            const m = rest.match(regex("^([A-Za-z0-9_]+):\\s*(.*)$", ""))
            if m:
                item[m[1]] = kcScalar(m[1], m[2].trim())
        while pos < lines.length:
            const r2 = lines[pos]
            if (r2.trim() == "") or r2.trim().startsWith("#"):
                pos += 1
                continue
            const i2 = kcYamlIndent(r2)
            if i2 <= listIndent:
                break
            const m2 = r2.trim().match(regex("^([A-Za-z0-9_]+):\\s*(.*)$", ""))
            if not m2:
                pos += 1
                continue
            const k2 = m2[1]
            const v2 = m2[2].trim()
            pos += 1
            if v2 == "|-":
                const r = kcParseLiteral(lines, pos, i2)
                item[k2] = r.text
                pos = r.pos
            elif v2 == "":
                let p3 = pos
                while (p3 < lines.length) and (lines[p3].trim() == ""):
                    p3 += 1
                if (p3 < lines.length) and regex("^\\s*-\\s", "").test(lines[p3]):
                    const rr = kcParseList(lines, p3, kcYamlIndent(lines[p3]))
                    item[k2] = rr.items
                    pos = rr.pos
                else:
                    item[k2] = []
            else:
                item[k2] = kcScalar(k2, v2)
        items.push(item)
    return {"items": items, "pos": pos}
def kcAsList(v):
    if Array.isArray(v):
        return v
    if ((typeof(v)) == "string") and (v.trim() == "[]"):
        return []
    return []
def kcConvertTags(v):
    if Array.isArray(v):
        const out = []
        cfor let i = 0; i < v.length; i += 1:
            if ((typeof(v[i])) == "string") and (v[i] != ""):
                out.push(v[i])
        return out
    if (typeof(v)) == "string":
        return yamlFlowItems(v)
    return []
def kcConvertLinks(list):
    out = []
    arr = kcAsList(list)
    cfor let i = 0; i < arr.length; i += 1:
        const l = arr[i]
        if not l:
            continue
        const hasFile = ((typeof(l.fileId)) == "string") and l.fileId
        const hasFolder = ((typeof(l.folderId)) == "string") and l.folderId
        if (not hasFile) and (not hasFolder):
            continue
        const entry = {"id": l.id if (((typeof(l.id)) == "string") and l.id) else uid(), "addedAt": Number(l.addedAt) or Date.now()}
        if hasFile:
            entry.fileId = l.fileId
        if hasFolder:
            entry.folderId = l.folderId
        out.push(entry)
    return out
def kcConvertFiles(list):
    out = []
    arr = kcAsList(list)
    cfor let i = 0; i < arr.length; i += 1:
        const f = arr[i]
        if ((not f) or ((typeof(f.name)) != "string")) or ((typeof(f.data)) != "string"):
            return None
        out.push({"id": f.id if (((typeof(f.id)) == "string") and f.id) else uid(), "name": f.name, "type": f.type if ((typeof(f.type)) == "string") else "", "size": Number(f.size) or 0, "dataUrl": String(f.data).replace(regex("\\s+", "g"), ""), "tags": kcConvertTags(f.tags)})
    return out
def kcConvertEntries(list):
    out = []
    arr = kcAsList(list)
    cfor let i = 0; i < arr.length; i += 1:
        const e = arr[i]
        if (not e) or ((typeof(e.text)) != "string"):
            continue
        out.push({"id": e.id if (((typeof(e.id)) == "string") and e.id) else uid(), "text": e.text.substring(0, 280), "addedAt": Number(e.addedAt) or Date.now()})
    return out
def kcConvertMergeNotes(list):
    out = []
    arr = kcAsList(list)
    cfor let i = 0; i < arr.length; i += 1:
        const n = arr[i]
        if (not n) or ((typeof(n.note)) != "string"):
            continue
        out.push({"id": n.id if (((typeof(n.id)) == "string") and n.id) else uid(), "from": n.from.substring(0, 60) if ((typeof(n.from)) == "string") else "", "note": n.note.substring(0, 280), "at": Number(n.at) or Date.now()})
    return out
def kcConvertFolders(list):
    out = []
    arr = kcAsList(list)
    cfor let i = 0; i < arr.length; i += 1:
        const f = arr[i]
        if (not f) or ((typeof(f.name)) != "string"):
            continue
        const kind = normFolderKind(f.kind)
        def _cbkc5d_53():
            c = kcConvertFiles(f.files)
            return [] if (c is null) else c
        out.push({"id": f.id if (((typeof(f.id)) == "string") and f.id) else uid(), "name": String(f.name).substring(0, 60) or "Folder", "kind": kind, "note": f.note.substring(0, 280) if ((typeof(f.note)) == "string") else "", "powered": (False if ((f.powered == False) or (f.powered == "false")) else True) if (kind == "node") else undefined, "code": cleanBranchCode(f.code) if (kind == "branch") else undefined, "color": cleanBranchColor(f.color) if (kind == "branch") else undefined, "links": kcConvertLinks(f.links) if kindHoldsLinks(kind) else [], "entries": kcConvertEntries(f.entries) if (kind == "log") else [], "notes": kcConvertMergeNotes(f.notes) if (kind == "merge") else [], "tags": kcConvertTags(f.tags), "files": _cbkc5d_53(), "folders": kcConvertFolders(f.folders)})
    return out
def kcParseYamlDrawer(str):
    lines = String(str).replace(regex("^\\uFEFF", ""), "").replace(regex("\\r\\n", "g"), "\n").replace(regex("\\r", "g"), "\n").split("\n")
    pos = 0
    while (pos < lines.length) and (lines[pos].trim() == ""):
        pos += 1
    if (pos >= lines.length) or (lines[pos].trim() != "---"):
        return None
    pos += 1
    front = {}
    while (pos < lines.length) and (lines[pos].trim() != "---"):
        const line = lines[pos]
        if (line.trim() != "") and (not line.trim().startsWith("#")):
            const m = line.match(regex("^([A-Za-z0-9_]+):\\s*(.*)$", ""))
            if m:
                front[m[1]] = yamlUnquote(m[2])
        pos += 1
    if pos >= lines.length:
        return None
    pos += 1
    if (front.format != DRAWER_FORMAT) and (front.format != DRAWER_FORMAT_LEGACY):
        return None
    body = kcParseBlock(lines, pos, 0).obj
    files = kcConvertFiles(body.files)
    if files is null:
        return None
    return {"name": String(front.name or "Shared Drawer").substring(0, 60) or "Shared Drawer", "files": files, "folders": kcConvertFolders(body.folders)}
def cabinetParseDrawer(text):
    str = String("" if (text == None) else text)
    if regex("^\\s*---", "").test(str):
        return kcParseYamlDrawer(str)
    # Legacy JSON (.drawer era + early .kc)!
    parsed = None
    try:
        parsed = JSON.parse(str)
    except Exception as e:
        return None
    if ((not parsed) or ((parsed.format != DRAWER_FORMAT) and (parsed.format != DRAWER_FORMAT_LEGACY))) or (not Array.isArray(parsed.files)):
        return None
    def parseFolders(folders):
        def _cbkc5d_54(f):
            return f and ((typeof(f.name)) == "string")
        def _cbkc5d_55(f):
            kind = normFolderKind(f.kind)
            def _cbkc5d_56(ff):
                return (ff and ((typeof(ff.name)) == "string")) and ((typeof(ff.dataUrl)) == "string")
            def _cbkc5d_57(ff):
                return (ff and ((typeof(ff.name)) == "string")) and ((typeof(ff.dataUrl)) == "string")
            def _cbkc5d_58(ff):
                return {"id": uid(), "name": ff.name, "type": String(ff.type or ""), "size": Number(ff.size) or 0, "dataUrl": ff.dataUrl, "tags": ff.tags if Array.isArray(ff.tags) else []}
            return {"id": uid(), "name": String(f.name or "Folder").substring(0, 60), "kind": kind, "note": String(f.note or "").substring(0, 280), "powered": (f.powered != False) if (kind == "node") else undefined, "links": cleanLinks(f.links) if kindHoldsLinks(kind) else [], "entries": cleanLogEntries(f.entries) if (kind == "log") else [], "code": cleanBranchCode(f.code) if (kind == "branch") else undefined, "color": cleanBranchColor(f.color) if (kind == "branch") else undefined, "notes": cleanMergeNotes(f.notes) if (kind == "merge") else [], "tags": f.tags if Array.isArray(f.tags) else [], "files": (f.files or []).filter(_cbkc5d_57).map(_cbkc5d_58), "folders": parseFolders(f.folders or [])}
        return (folders if Array.isArray(folders) else []).filter(_cbkc5d_54).map(_cbkc5d_55)
    files = []
    for f in parsed.files:
        if ((not f) or ((typeof(f.name)) != "string")) or ((typeof(f.dataUrl)) != "string"):
            return None
        files.push({"id": uid(), "name": f.name, "type": String(f.type or ""), "size": Number(f.size) or 0, "dataUrl": f.dataUrl, "tags": f.tags if Array.isArray(f.tags) else []})
    return {"name": String(parsed.name or "Shared Drawer").substring(0, 60) or "Shared Drawer", "files": files, "folders": parseFolders(parsed.folders or [])}
def downloadBlob(blob, filename):
    try:
        const url = window.URL.createObjectURL(blob) if (window.URL or {}).createObjectURL else None
        const a = document.createElement("a")
        a.href = url or "data:application/octet-stream;base64,"
        a.download = filename
        document.body.appendChild(a)
        a.click()
        def _cbkc5d_59():
            try:
                a.remove()
            except Exception as e:
                pass
            if url and window.URL.revokeObjectURL:
                try:
                    window.URL.revokeObjectURL(url)
                except Exception as e:
                    pass
        setTimeout(_cbkc5d_59, 100)
        return True
    except Exception as e:
        return False
def slugName(name):
    return String(name or "drawer").toLowerCase().replace(regex("[^a-z0-9]+", "g"), "-").replace(regex("^-+|-+$", "g"), "").substring(0, 40) or "drawer"
# ---- Uploads (FileReader dataURLs double as previews + storage!) ----
def readFileAsDataURL(file):
    def _cbkc5d_60(resolve, reject):
        try:
            const reader = new FileReader()
            def _cbkc5d_61():
                resolve(String(reader.result or ""))
            reader.onload = _cbkc5d_61
            def _cbkc5d_62():
                reject(new Error("unreadable"))
            reader.onerror = _cbkc5d_62
            reader.readAsDataURL(file)
        except Exception as e:
            reject(e)
    return new Promise(_cbkc5d_60)
def cabinetAddFiles(fileList):
    files = Array.from(fileList or [])
    if not files.length:
        return Promise.resolve([])
    target = getCurrentFolder() or D()
    # Linkers can only link: refuse uploads with a helpful nudge!
    if target.kind == "linker":
        try:
            alert("Linker folders can only link files! Use “Link file…” to connect one.")
        except Exception as e:
            pass
        return Promise.resolve([])
    def _cbkc5d_63(file):
        def _cbkc5d_64(dataUrl):
            return {"id": uid(), "name": file.name or "untitled", "type": file.type or "", "size": file.size or 0, "dataUrl": dataUrl, "tags": []}
        return readFileAsDataURL(file).then(_cbkc5d_64)
    def _cbkc5d_65(entries):
        target.files = (target.files or []).concat(entries)
        saveDrawer()
        renderDrawer()
        return entries
    return Promise.all(files.map(_cbkc5d_63)).then(_cbkc5d_65)
def findFileRecursive(folder, id):
    for f in folder.files or []:
        if f.id == id:
            return f
    for sub in folder.folders or []:
        const found = findFileRecursive(sub, id)
        if found:
            return found
    return None
def findParentOfFile(folder, id):
    for f in folder.files or []:
        if f.id == id:
            return folder
    for sub in folder.folders or []:
        const found = findParentOfFile(sub, id)
        if found:
            return found
    return None
def findFolderById(folder, id):
    for sub in folder.folders or []:
        if sub.id == id:
            return sub
        const found = findFolderById(sub, id)
        if found:
            return found
    return None
def cabinetRemoveFile(id):
    parent = findParentOfFile(D(), id)
    if not parent:
        return
    def _cbkc5d_66(f):
        return f.id != id
    parent.files = parent.files.filter(_cbkc5d_66)
    saveDrawer()
    renderDrawer()
def cabinetRemoveTag(id, tagName):
    f = findFileRecursive(D(), id)
    if not f:
        return
    def _cbkc5d_67(t):
        return t != tagName
    f.tags = (f.tags or []).filter(_cbkc5d_67)
    saveDrawer()
    renderDrawer()
def cabinetRenameFile(id, name):
    f = findFileRecursive(D(), id)
    if not f:
        return False
    clean = String(name or "").trim().substring(0, 100)
    if not clean:
        return False
    f.name = clean
    saveDrawer()
    renderDrawer()
    return True
def cabinetFindFile(id):
    cur = getCurrentFolder()
    if cur:
        for f in cur.files or []:
            if f.id == id:
                return f
    return findFileRecursive(D(), id)
def cabinetMoveFileToFolder(fileId, folderId):
    if (not fileId) or (not folderId):
        return False
    target = findFolderById(D(), folderId)
    if not target:
        return False
    source = findParentOfFile(D(), fileId)
    if not source:
        return False
    if source.id == target.id:
        return False
    def _cbkc5d_68(f):
        return f.id == fileId
    idx = source.files.findIndex(_cbkc5d_68)
    if idx == (-1):
        return False
    entry = source.files[idx]
    source.files.splice(idx, 1)
    target.files = target.files or []
    target.files.push(entry)
    saveDrawer()
    renderDrawer()
    return True
def cabinetMoveFileToPath(fileId, targetPath):
    if not fileId:
        return False
    path = targetPath if Array.isArray(targetPath) else []
    target = findFolder(path)
    if not target:
        return False
    source = findParentOfFile(D(), fileId)
    if not source:
        return False
    if source == target:
        return False
    # Prevent moving a file into itself (not possible) but also avoid no-ops!
    def _cbkc5d_69(f):
        return f.id == fileId
    idx = (source.files or []).findIndex(_cbkc5d_69)
    if idx == (-1):
        return False
    entry = source.files[idx]
    source.files.splice(idx, 1)
    target.files = target.files or []
    target.files.push(entry)
    saveDrawer()
    renderDrawer()
    return True
def findFolder(path):
    current = D()
    current.folders = current.folders or []
    for folderId in path or []:
        def _cbkc5d_70(f):
            return f.id == folderId
        const folder = (current.folders or []).find(_cbkc5d_70)
        if not folder:
            return None
        folder.folders = folder.folders or []
        folder.files = folder.files or []
        current = folder
    return current
def getCurrentFolder():
    return findFolder(currentFolderPath)
def cabinetNavigateFolder(folderId):
    if folderId is null:
        currentFolderPath = []
    else:
        currentFolderPath.push(folderId)
    renderDrawer()
def cabinetNavigateUp():
    if currentFolderPath.length > 0:
        currentFolderPath.pop()
        renderDrawer()
def cabinetCreateFolder(name, kind):
    folder = getCurrentFolder() or D()
    folder.folders = folder.folders or []
    normKind = normFolderKind(kind)
    defaultName = "New Node" if (normKind == "node") else ("New Connector" if (normKind == "connector") else ("New Linker" if (normKind == "linker") else ("New Log" if (normKind == "log") else ("New Branch" if (normKind == "branch") else ("New Merge" if (normKind == "merge") else "New Folder")))))
    newFolder = {"id": uid(), "name": String(name or defaultName).substring(0, 60) or defaultName, "kind": normKind, "note": "", "powered": True if (normKind == "node") else undefined, "links": [] if kindHoldsLinks(normKind) else [], "entries": [] if (normKind == "log") else [], "code": uniqueBranchCode() if (normKind == "branch") else undefined, "color": undefined, "notes": [] if (normKind == "merge") else [], "tags": [], "files": [], "folders": []}
    folder.folders.push(newFolder)
    saveDrawer()
    renderDrawer()
    return newFolder.id
def cabinetCreateNode(name):
    return cabinetCreateFolder(name or "New Node", "node")
def cabinetCreateConnector(name):
    return cabinetCreateFolder(name or "New Connector", "connector")
# ---- Connector links: references to files living elsewhere (no move, no copy!) ----
def cabinetLinkFileToConnector(fileId, connectorId):
    if (not fileId) or (not connectorId):
        return False
    target = findFolderById(D(), connectorId)
    if (not target) or (not folderHoldsLinks(target)):
        return False
    entry = findFileRecursive(D(), fileId)
    if not entry:
        return False
    # Never link a file to the connector that already contains it!
    source = findParentOfFile(D(), fileId)
    if source and (source.id == target.id):
        return False
    target.links = target.links or []
    def _cbkc5d_71(l):
        return l.fileId == fileId
    if target.links.some(_cbkc5d_71):
        return False
    target.links.push({"id": uid(), "fileId": fileId, "addedAt": Date.now()})
    # Open the Links accordion so the new link is unmistakable!
    openDetailIds[connectorId] = True
    saveDrawer()
    renderDrawer()
    return True
# Link a whole folder (Connectors only: Linkers stay file-only)!
def cabinetLinkFolder(connectorId, folderId):
    if ((not connectorId) or (not folderId)) or (connectorId == folderId):
        return False
    target = findFolderById(D(), connectorId)
    if (not target) or (target.kind != "connector"):
        return False
    entry = findFolderById(D(), folderId)
    if not entry:
        return False
    target.links = target.links or []
    def _cbkc5d_72(l):
        return l.folderId == folderId
    if target.links.some(_cbkc5d_72):
        return False
    target.links.push({"id": uid(), "folderId": folderId, "addedAt": Date.now()})
    openDetailIds[connectorId] = True
    saveDrawer()
    renderDrawer()
    return True
def cabinetUnlinkFile(connectorId, linkId):
    target = findFolderById(D(), connectorId)
    if (not target) or (not folderHoldsLinks(target)):
        return False
    def _cbkc5d_73(l):
        return l.id != linkId
    target.links = (target.links or []).filter(_cbkc5d_73)
    saveDrawer()
    renderDrawer()
    return True
def cabinetBringLinkInside(connectorId, linkId):
    target = findFolderById(D(), connectorId)
    # Linkers can only link: only real Connectors absorb files!
    if (not target) or (target.kind != "connector"):
        return False
    def _cbkc5d_74(l):
        return l.id == linkId
    link = (target.links or []).find(_cbkc5d_74)
    if not link:
        return False
    if cabinetMoveFileToFolder(link.fileId, connectorId):
        def _cbkc5d_75(l):
            return l.id != linkId
        target.links = (target.links or []).filter(_cbkc5d_75)
        saveDrawer()
        renderDrawer()
        return True
    return False
# Reorder: slide a file to another file's slot in the same folder!
def cabinetReorderFile(sourceId, targetId):
    if ((not sourceId) or (not targetId)) or (sourceId == targetId):
        return False
    parent = (findParentOfFile(D(), targetId) or getCurrentFolder()) or D()
    parent.files = parent.files or []
    entry = None
    def _cbkc5d_76(f):
        return f.id == sourceId
    sIdx = parent.files.findIndex(_cbkc5d_76)
    if sIdx != (-1):
        entry = parent.files.splice(sIdx, 1)[0]
    else:
        const elsewhere = findParentOfFile(D(), sourceId)
        if not elsewhere:
            return False
        def _cbkc5d_77(f):
            return f.id == sourceId
        const eIdx = (elsewhere.files or []).findIndex(_cbkc5d_77)
        if eIdx == (-1):
            return False
        entry = elsewhere.files.splice(eIdx, 1)[0]
    def _cbkc5d_78(f):
        return f.id == targetId
    tIdx = parent.files.findIndex(_cbkc5d_78)
    if tIdx == (-1):
        return False
    parent.files.splice(tIdx, 0, entry)
    saveDrawer()
    renderDrawer()
    return True
# Pick mode: arm a Connector, then click any file to move it inside!
touchReorderArmed = False
touchReorderId = None
touchReorderTarget = None
def armPickInside(connectorId):
    target = findFolderById(D(), connectorId)
    # Only real Connectors absorb files: Linkers can only link!
    if (not target) or (target.kind != "connector"):
        return False
    cabinetPickInsideId = connectorId
    cabinetPickLinkId = None
    cabinetPickMergeId = None
    try:
        const grid = document.getElementById("file-grid")
        if grid:
            grid.classList.add("picking-inside")
        const hint = document.getElementById("pick-hint")
        const hintText = document.getElementById("pick-hint-text")
        if hintText:
            hintText.textContent = ("Click a file or folder to move it inside \"" + target.name) + "\" — Esc to cancel!"
        if hint:
            hint.classList.add("open")
    except Exception as e:
        pass
    renderDrawer()
    return True
def armPickLink(connectorId):
    target = findFolderById(D(), connectorId)
    if (not target) or (not folderHoldsLinks(target)):
        return False
    cabinetPickLinkId = connectorId
    cabinetPickInsideId = None
    cabinetPickMergeId = None
    cabinetPickMergeId = None
    try:
        const grid = document.getElementById("file-grid")
        if grid:
            grid.classList.add("picking-inside")
        const hint = document.getElementById("pick-hint")
        const hintText = document.getElementById("pick-hint-text")
        if hintText:
            hintText.textContent = ("Click a file or folder to link it to \"" + target.name) + "\" — Esc to cancel!"
        if hint:
            hint.classList.add("open")
    except Exception as e:
        pass
    renderDrawer()
    return True
def armPickMerge(mergeId):
    target = findFolderById(D(), mergeId)
    if (not target) or (target.kind != "merge"):
        return False
    cabinetPickMergeId = mergeId
    cabinetPickInsideId = None
    cabinetPickLinkId = None
    try:
        const grid = document.getElementById("file-grid")
        if grid:
            grid.classList.add("picking-inside")
        const hint = document.getElementById("pick-hint")
        const hintText = document.getElementById("pick-hint-text")
        if hintText:
            hintText.textContent = ("Click a Branch or Node to merge it into \"" + target.name) + "\" — Esc to cancel!"
        if hint:
            hint.classList.add("open")
    except Exception as e:
        pass
    renderDrawer()
    return True
# Merge a Branch/Node into a Merge: contents + tags flow in, source vanishes!
def cabinetMergeInto(mergeId, sourceId):
    if ((not mergeId) or (not sourceId)) or (mergeId == sourceId):
        return False
    merge = findFolderById(D(), mergeId)
    if (not merge) or (merge.kind != "merge"):
        return False
    source = findFolderById(D(), sourceId)
    if (not source) or ((source.kind != "branch") and (source.kind != "node")):
        return False
    # Never absorb your own container!
    if folderContainsFolder(source, mergeId):
        return False
    host = findParentFolderOf(D(), sourceId) or D()
    def tagTree(folder):
        def _cbkc5d_79(f):
            f.tags = f.tags or []
            if not f.tags.includes(merge.name):
                f.tags.push(merge.name)
        (folder.files or []).forEach(_cbkc5d_79)
        (folder.folders or []).forEach(tagTree)
    tagTree(source)
    if source.code:
        merge.tags = merge.tags or []
        if not merge.tags.includes(source.code):
            merge.tags.push(source.code)
    def _cbkc5d_80(t):
        merge.tags = merge.tags or []
        if not merge.tags.includes(t):
            merge.tags.push(t)
    (source.tags or []).forEach(_cbkc5d_80)
    if (source.kind == "node") and source.note:
        merge.notes = merge.notes or []
        merge.notes.push({"id": uid(), "from": source.name, "note": source.note, "at": Date.now()})
    merge.files = (merge.files or []).concat(source.files or [])
    merge.folders = (merge.folders or []).concat(source.folders or [])
    def _cbkc5d_81(f):
        return f.id != sourceId
    host.folders = (host.folders or []).filter(_cbkc5d_81)
    openDetailIds[mergeId] = True
    # Jump inside the Merge so the absorbed contents are unmistakable!
    mergePath = findPathToFolder(D(), mergeId, [])
    if mergePath:
        currentTagFilter = ""
        try:
            const tagFilterEl = document.getElementById("tag-filter")
            if tagFilterEl:
                tagFilterEl.value = ""
        except Exception as e:
            pass
        currentFolderPath = mergePath
    saveDrawer()
    renderDrawer()
    return True
# All Merge names in this drawer (absorbed files wear them in purple)!
def mergeNameSet():
    out = {}
    js(r"""(function walk(folder) {
      (folder.folders || []).forEach(function (sub) {
        if (sub.kind === 'merge') out[sub.name] = true;
        walk(sub);
      });
    })(D());""")
    return out
# Inside Merge territory, content tags wear Merge purple!
def folderLivesInMerge(folderId):
    found = False
    js(r"""(function walk(folder, underMerge) {
      if (found) return;
      const now = underMerge || folder.kind === 'merge';
      if ((folder.folders || []).some(function (s) { return s.id === folderId; })) {
        if (now) found = true;
        return;
      }
      (folder.folders || []).forEach(function (s) { walk(s, now); });
    })(D(), false);""")
    return found
def fileLivesInMerge(fileId):
    found = False
    js(r"""(function walk(folder, underMerge) {
      if (found) return;
      const now = underMerge || folder.kind === 'merge';
      if ((folder.files || []).some(function (f) { return f.id === fileId; })) {
        if (now) found = true;
        return;
      }
      (folder.folders || []).forEach(function (s) { walk(s, now); });
    })(D(), false);""")
    return found
def disarmPickInside():
    if ((not cabinetPickInsideId) and (not cabinetPickLinkId)) and (not cabinetPickMergeId):
        return
    cabinetPickInsideId = None
    cabinetPickLinkId = None
    cabinetPickMergeId = None
    try:
        const grid = document.getElementById("file-grid")
        if grid:
            grid.classList.remove("picking-inside")
        const hint = document.getElementById("pick-hint")
        if hint:
            hint.classList.remove("open")
        def _cbkc5d_82(el):
            el.classList.remove("pick-armed")
        document.querySelectorAll(".folder-card.pick-armed").forEach(_cbkc5d_82)
    except Exception as e:
        pass
def findPathToFile(folder, fileId, base):
    base = base or []
    for f in folder.files or []:
        if f.id == fileId:
            return base.slice()
    for sub in folder.folders or []:
        const found = findPathToFile(sub, fileId, base.concat(sub.id))
        if found:
            return found
    return None
def findPathToFolder(folder, folderId, base):
    base = base or []
    for sub in folder.folders or []:
        if sub.id == folderId:
            return base.concat(sub.id)
        const found = findPathToFolder(sub, folderId, base.concat(sub.id))
        if found:
            return found
    return None
def cabinetJumpToFile(fileId):
    path = findPathToFile(D(), fileId, [])
    if not path:
        return False
    currentTagFilter = ""
    tagFilter = document.getElementById("tag-filter")
    if tagFilter:
        tagFilter.value = ""
    currentFolderPath = path
    saveDrawer()
    renderDrawer()
    return True
def cabinetAddFilesToFolder(folderId, fileList):
    files = Array.from(fileList or [])
    if not files.length:
        return Promise.resolve([])
    target = findFolderById(D(), folderId)
    if not target:
        return Promise.resolve([])
    def _cbkc5d_83(file):
        def _cbkc5d_84(dataUrl):
            return {"id": uid(), "name": file.name or "untitled", "type": file.type or "", "size": file.size or 0, "dataUrl": dataUrl, "tags": []}
        return readFileAsDataURL(file).then(_cbkc5d_84)
    def _cbkc5d_85(entries):
        # Linkers can't hold files: land uploads in the parent and link them!
        if target.kind == "linker":
            const host = findParentFolderOf(D(), folderId) or D()
            host.files = (host.files or []).concat(entries)
            target.links = target.links or []
            def _cbkc5d_86(en):
                target.links.push({"id": uid(), "fileId": en.id, "addedAt": Date.now()})
            entries.forEach(_cbkc5d_86)
            saveDrawer()
            renderDrawer()
            return entries
        target.files = (target.files or []).concat(entries)
        saveDrawer()
        renderDrawer()
        return entries
    return Promise.all(files.map(_cbkc5d_83)).then(_cbkc5d_85)
def cloneFolderDeep(folder, nameSuffix):
    idMap = {}
    def kindOf(f):
        return normFolderKind(f.kind)
    def cloneFiles(files):
        def _cbkc5d_87(f):
            nid = uid()
            idMap[f.id] = nid
            return {"id": nid, "name": f.name, "type": f.type, "size": f.size, "dataUrl": f.dataUrl, "tags": (f.tags or []).slice()}
        return (files or []).map(_cbkc5d_87)
    def cloneSubs(folders):
        def _cbkc5d_88(sub):
            const k = kindOf(sub)
            return {"id": uid(), "name": sub.name, "kind": k, "note": String(sub.note or "").substring(0, 280), "powered": (sub.powered != False) if (k == "node") else undefined, "links": [], "entries": cloneEntries(sub.entries) if (k == "log") else [], "code": genBranchCode() if (k == "branch") else undefined, "color": cleanBranchColor(sub.color) if (k == "branch") else undefined, "notes": cloneMergeNotes(sub.notes) if (k == "merge") else [], "tags": (sub.tags or []).slice(), "files": cloneFiles(sub.files), "folders": cloneSubs(sub.folders)}
        return (folders or []).map(_cbkc5d_88)
    def cloneEntries(entries):
        def _cbkc5d_89(e):
            return {"id": uid(), "text": String(e.text or "").substring(0, 280), "addedAt": Number(e.addedAt) or Date.now()}
        return (entries or []).map(_cbkc5d_89)
    def cloneMergeNotes(notes):
        def _cbkc5d_90(n):
            return {"id": uid(), "from": String(n.from or "").substring(0, 60), "note": String(n.note or "").substring(0, 280), "at": Number(n.at) or Date.now()}
        return (notes or []).map(_cbkc5d_90)
    clonedFiles = cloneFiles(folder.files)
    clonedSubs = cloneSubs(folder.folders)
    # Remap links: inside-clone references follow the copies, outside ones stay!
    def remapLinks(subs, origSubs):
        def _cbkc5d_91(cs, i):
            os = (origSubs or [])[i]
            if not os:
                return
            if kindHoldsLinks(kindOf(cs)):
                def _cbkc5d_92(l):
                    out = {"id": uid(), "addedAt": l.addedAt or Date.now()}
                    if l.fileId:
                        out.fileId = idMap[l.fileId] or l.fileId
                    if l.folderId:
                        out.folderId = l.folderId
                    return out
                cs.links = (os.links or []).map(_cbkc5d_92)
            remapLinks(cs.folders, os.folders)
        (subs or []).forEach(_cbkc5d_91)
    k = kindOf(folder)
    root = {"id": uid(), "name": String(folder.name + (nameSuffix or " copy")).substring(0, 60), "kind": k, "note": String(folder.note or "").substring(0, 280), "powered": (folder.powered != False) if (k == "node") else undefined, "entries": cloneEntries(folder.entries) if (k == "log") else [], "code": genBranchCode() if (k == "branch") else undefined, "color": cleanBranchColor(folder.color) if (k == "branch") else undefined, "notes": cloneMergeNotes(folder.notes) if (k == "merge") else [], "tags": (folder.tags or []).slice(), "files": clonedFiles, "folders": clonedSubs}
    if kindHoldsLinks(k):
        def _cbkc5d_93(l):
            out = {"id": uid(), "addedAt": l.addedAt or Date.now()}
            if l.fileId:
                out.fileId = idMap[l.fileId] or l.fileId
            if l.folderId:
                out.folderId = l.folderId
            return out
        root.links = (folder.links or []).map(_cbkc5d_93)
    else:
        root.links = []
    remapLinks(root.folders, folder.folders)
    return root
def cabinetDuplicateFolder(folderId):
    parent = getCurrentFolder() or D()
    def _cbkc5d_94(f):
        return f.id == folderId
    target = (parent.folders or []).find(_cbkc5d_94) or findFolderById(D(), folderId)
    if not target:
        return False
    def _cbkc5d_95(f):
        return f.id == folderId
    host = parent if (parent.folders or []).some(_cbkc5d_95) else (findParentFolderOf(D(), folderId) or parent)
    host.folders = host.folders or []
    host.folders.push(cloneFolderDeep(target, " copy"))
    saveDrawer()
    renderDrawer()
    return True
# Branch a Branch: clone it and stamp the source's 4-char code as a tag!
def cabinetBranchClone(folderId):
    target = findFolderById(D(), folderId)
    if (not target) or (target.kind != "branch"):
        return False
    host = findParentFolderOf(D(), folderId) or D()
    clone = cloneFolderDeep(target, " branch")
    clone.tags = clone.tags or []
    if target.code and (not clone.tags.includes(target.code)):
        clone.tags.unshift(target.code)
    host.folders = host.folders or []
    host.folders.push(clone)
    openDetailIds[clone.id] = True
    saveDrawer()
    renderDrawer()
    return clone.id
def cabinetSetBranchColor(folderId, hex):
    target = findFolderById(D(), folderId)
    if (not target) or (target.kind != "branch"):
        return False
    target.color = cleanBranchColor(hex)
    saveDrawer()
    renderDrawer()
    return True
# Read the RGB sliders inside a Branch color panel!
def branchPanelHex(panel):
    try:
        const r = panel.querySelector("[data-branch-r]")
        const g = panel.querySelector("[data-branch-g]")
        const b = panel.querySelector("[data-branch-b]")
        const hex = rgbToHex(r.value if r else 0, g.value if g else 0, b.value if b else 0)
        const swatch = panel.querySelector("[data-branch-swatch]")
        const label = panel.querySelector("[data-branch-hex]")
        if swatch:
            swatch.style.background = hex
        if label:
            label.textContent = hex
        return hex
    except Exception as e:
        return ""
def findParentFolderOf(folder, id):
    for sub in folder.folders or []:
        if sub.id == id:
            return folder
        const found = findParentFolderOf(sub, id)
        if found:
            return found
    return None
def folderContainsFolder(folder, id):
    for sub in folder.folders or []:
        if sub.id == id:
            return True
        if folderContainsFolder(sub, id):
            return True
    return False
def cabinetMoveFolderToFolder(folderId, targetFolderId):
    if ((not folderId) or (not targetFolderId)) or (folderId == targetFolderId):
        return False
    dragged = findFolderById(D(), folderId)
    if not dragged:
        return False
    # Never allow cycles: a folder can't go inside itself or its own child!
    if folderContainsFolder(dragged, targetFolderId):
        return False
    target = findFolderById(D(), targetFolderId)
    if not target:
        return False
    host = findParentFolderOf(D(), folderId) or D()
    if host == target:
        return False
    def _cbkc5d_96(f):
        return f.id != folderId
    host.folders = (host.folders or []).filter(_cbkc5d_96)
    target.folders = target.folders or []
    target.folders.push(dragged)
    saveDrawer()
    renderDrawer()
    return True
def cabinetMoveFolderToPath(folderId, targetPath):
    if not folderId:
        return False
    path = targetPath if Array.isArray(targetPath) else []
    # Never allow cycles: the target path can't pass through the dragged folder!
    if path.includes(folderId):
        return False
    dragged = findFolderById(D(), folderId)
    if not dragged:
        return False
    target = findFolder(path)
    if not target:
        return False
    host = findParentFolderOf(D(), folderId) or D()
    if host == target:
        return False
    def _cbkc5d_97(f):
        return f.id != folderId
    host.folders = (host.folders or []).filter(_cbkc5d_97)
    target.folders = target.folders or []
    target.folders.push(dragged)
    saveDrawer()
    renderDrawer()
    return True
# Drop a file onto another file: group both into a brand-new folder!
def cabinetGroupFilesIntoFolder(sourceId, targetId, name):
    if ((not sourceId) or (not targetId)) or (sourceId == targetId):
        return False
    targetParent = (findParentOfFile(D(), targetId) or getCurrentFolder()) or D()
    def _cbkc5d_98(f):
        return f.id == targetId
    tIdx = (targetParent.files or []).findIndex(_cbkc5d_98)
    if tIdx == (-1):
        return False
    sourceParent = findParentOfFile(D(), sourceId)
    if not sourceParent:
        return False
    def _cbkc5d_99(f):
        return f.id == sourceId
    sIdx = (sourceParent.files or []).findIndex(_cbkc5d_99)
    if sIdx == (-1):
        return False
    label = String(name or "").trim().substring(0, 60) or "New Folder"
    targetEntry = targetParent.files[tIdx]
    sourceEntry = sourceParent.files[sIdx]
    sourceParent.files.splice(sIdx, 1)
    # Re-find target index in case both lived in the same folder!
    def _cbkc5d_100(f):
        return f.id == targetId
    tIdx2 = (targetParent.files or []).findIndex(_cbkc5d_100)
    if tIdx2 == (-1):
        return False
    targetParent.files.splice(tIdx2, 1)
    targetParent.folders = targetParent.folders or []
    group = {"id": uid(), "name": label, "kind": "folder", "note": "", "powered": undefined, "links": [], "tags": [], "files": [targetEntry, sourceEntry], "folders": []}
    targetParent.folders.push(group)
    saveDrawer()
    renderDrawer()
    return group.id
def cabinetSetFolderNote(folderId, note):
    target = findFolderById(D(), folderId)
    if not target:
        return False
    target.note = String(note or "").substring(0, 280)
    saveDrawer()
    renderDrawer()
    return True
def cabinetToggleFolderPower(folderId):
    target = findFolderById(D(), folderId)
    if (not target) or (target.kind != "node"):
        return False
    target.powered = True if (target.powered == False) else False
    saveDrawer()
    renderDrawer()
    return target.powered
def cabinetLogEntry(folderId, text):
    target = findFolderById(D(), folderId)
    if (not target) or (target.kind != "log"):
        return False
    clean = String(text or "").trim().substring(0, 280)
    if not clean:
        return False
    target.entries = target.entries or []
    if target.entries.length >= 200:
        target.entries.shift()
    target.entries.push({"id": uid(), "text": clean, "addedAt": Date.now()})
    saveDrawer()
    renderDrawer()
    return True
def cabinetDeleteLogEntry(folderId, entryId):
    target = findFolderById(D(), folderId)
    if (not target) or (target.kind != "log"):
        return False
    def _cbkc5d_101(e):
        return e.id != entryId
    target.entries = (target.entries or []).filter(_cbkc5d_101)
    saveDrawer()
    renderDrawer()
    return True
def cabinetExportFolder(folderId):
    target = findFolderById(D(), folderId)
    if not target:
        return False
    bundle = kcStringifyDrawer(target.name, target.files, target.folders)
    playCabinetSound(750, 0.12)
    return downloadBlob(new Blob([bundle], {"type": "text/yaml;charset=utf-8"}), slugName(target.name) + ".kc")
def cabinetRemoveFolder(folderId):
    folder = getCurrentFolder() or D()
    def _cbkc5d_102(f):
        return f.id != folderId
    folder.folders = (folder.folders or []).filter(_cbkc5d_102)
    saveDrawer()
    renderDrawer()
def cabinetRenameFolder(folderId, name):
    target = findFolderById(D(), folderId)
    if not target:
        return False
    clean = String(name or "").trim().substring(0, 60)
    if not clean:
        return False
    target.name = clean
    saveDrawer()
    renderDrawer()
    return True
def cabinetAddFolderTag(folderId, tagName):
    target = findFolderById(D(), folderId)
    if not target:
        return
    target.tags = target.tags or []
    if not target.tags.includes(tagName):
        target.tags.push(tagName)
    saveDrawer()
    renderDrawer()
def cabinetRemoveFolderTag(folderId, tagName):
    target = findFolderById(D(), folderId)
    if target:
        def _cbkc5d_103(t):
            return t != tagName
        target.tags = (target.tags or []).filter(_cbkc5d_103)
        saveDrawer()
        renderDrawer()
def cabinetDownloadFile(id):
    f = cabinetFindFile(id)
    if (not f) or (not f.dataUrl):
        return False
    bytes = dataUrlToBytes(f.dataUrl)
    if not bytes:
        return False
    parts = f.dataUrl.split(",")
    mime = (parts[0].match(regex("data:([^;]+)", "")) or [])[1] or "application/octet-stream"
    try:
        return downloadBlob(new Blob([bytes], {"type": mime}), f.name)
    except Exception as e:
        return False
def dataUrlToBytes(dataUrl):
    try:
        const parts = String(dataUrl or "").split(",")
        const base64 = parts[1] or ""
        const bin = atob(base64)
        const bytes = new Uint8Array(bin.length)
        cfor let i = 0; i < bin.length; i += 1:
            bytes[i] = bin.charCodeAt(i)
        return bytes
    except Exception as e:
        return None
# ---- Minimal ZIP builder (STORE, no compression, zero dependencies!) ----
ZIP_CRC_TABLE = None
def zipCrc32(bytes):
    if not ZIP_CRC_TABLE:
        ZIP_CRC_TABLE = new Uint32Array(256)
        cfor let n = 0; n < 256; n += 1:
            let c = n
            cfor let k = 0; k < 8; k += 1:
                js(r"""c = (c & 1) ? (0xEDB88320 ^ (c >>> 1)) : (c >>> 1);""")
            js(r"""ZIP_CRC_TABLE[n] = c >>> 0;""")
    crc = 0xFFFFFFFF
    cfor let i = 0; i < bytes.length; i += 1:
        js(r"""crc = ZIP_CRC_TABLE[(crc ^ bytes[i]) & 0xFF] ^ (crc >>> 8);""")
    js(r"""return (crc ^ 0xFFFFFFFF) >>> 0;""")
def zipDosTime(date):
    d = date or new Date()
    time = (((d.getHours() & 31) << 11) | ((d.getMinutes() & 63) << 5)) | (Math.floor(d.getSeconds() / 2) & 31)
    day = (((d.getFullYear() - 1980) << 9) | (((d.getMonth() + 1) & 15) << 5)) | (d.getDate() & 31)
    return {"time": time, "date": day}
def zipEncodeName(name):
    try:
        if (typeof(TextEncoder)) != "undefined":
            return new TextEncoder().encode(name)
    except Exception as e:
        pass
    bytes = []
    cfor let i = 0; i < name.length; i += 1:
        let code = name.charCodeAt(i)
        if code < 128:
            bytes.push(code)
        elif code < 2048:
            bytes.push(192 | (code >> 6), 128 | (code & 63))
        else:
            bytes.push(224 | (code >> 12), 128 | ((code >> 6) & 63), 128 | (code & 63))
    return new Uint8Array(bytes)
def zipSanitizeSegment(name):
    return String(name or "untitled").replace(regex("[\\\\/:*?\"<>|]", "g"), "_").replace(regex("^\\.+", ""), "_").substring(0, 100) or "untitled"
def collectFolderZipEntries(folder, basePath, seen):
    entries = []
    seen = seen or {}
    # Cycle guard: linked folders can reference back up the tree!
    seenKey = "__folder__" + String((folder and folder.id) or "")
    if seen[seenKey]:
        return entries
    seen[seenKey] = True
    def pushFile(name, bytes):
        if not bytes:
            return
        filePath = basePath + zipSanitizeSegment(name)
        n = 1
        while seen[filePath]:
            const seg = zipSanitizeSegment(name)
            const dot = seg.lastIndexOf(".")
            js(r"""filePath = dot > 0
          ? basePath + seg.substring(0, dot) + ' (' + (n++) + ')' + seg.substring(dot)
          : basePath + seg + ' (' + (n++) + ')';""")
        seen[filePath] = True
        entries.push({"path": filePath, "dir": False, "bytes": bytes})
    folders = folder.folders or []
    files = folder.files or []
    def _cbkc5d_104(sub):
        dirPath = (basePath + zipSanitizeSegment(sub.name)) + "/"
        uniqueDir = dirPath
        n = 1
        while seen[uniqueDir]:
            js(r"""uniqueDir = basePath + zipSanitizeSegment(sub.name) + ' (' + (n++) + ')/';""")
        seen[uniqueDir] = True
        entries.push({"path": uniqueDir, "dir": True, "bytes": None})
        def _cbkc5d_105(e):
            entries.push(e)
        collectFolderZipEntries(sub, uniqueDir, seen).forEach(_cbkc5d_105)
    folders.forEach(_cbkc5d_104)
    def _cbkc5d_106(f):
        pushFile(f.name, dataUrlToBytes(f.dataUrl))
    files.forEach(_cbkc5d_106)
    # Log entries ship as a plain-text log alongside the files!
    if (folder.kind == "log") and (folder.entries or []).length:
        def _cbkc5d_107(en):
            stamp = ""
            try:
                stamp = new Date(en.addedAt).toISOString()
            except Exception as e:
                stamp = ""
            return ((("[" + stamp) + "] ") if stamp else "") + String(en.text or "")
        const text = (folder.entries or []).map(_cbkc5d_107).join("\n") + "\n"
        pushFile("_log.txt", zipEncodeName(text))
    # Connector links ship as handy copies under _links/ (references stay put)!
    if folderHoldsLinks(folder):
        def _cbkc5d_108(l):
            if l.folderId:
                # Linked folders materialize as full subtrees under _links/!
                const linked = findFolderById(D(), l.folderId)
                if not linked:
                    return
                const linkDir = ((basePath + "_links/") + zipSanitizeSegment(linked.name)) + "/"
                let uniqueDir = linkDir
                let n = 1
                while seen[uniqueDir]:
                    js(r"""uniqueDir = basePath + '_links/' + zipSanitizeSegment(linked.name) + ' (' + (n++) + ')/';""")
                seen[uniqueDir] = True
                entries.push({"path": uniqueDir, "dir": True, "bytes": None})
                def _cbkc5d_109(e):
                    entries.push(e)
                collectFolderZipEntries(linked, uniqueDir, seen).forEach(_cbkc5d_109)
                return
            target = findFileRecursive(D(), l.fileId)
            if not target:
                return
            bytes = dataUrlToBytes(target.dataUrl)
            if not bytes:
                return
            const linkDir = basePath + "_links/"
            if not seen[linkDir]:
                seen[linkDir] = True
                entries.push({"path": linkDir, "dir": True, "bytes": None})
            filePath = linkDir + zipSanitizeSegment(target.name)
            let n = 1
            while seen[filePath]:
                const seg = zipSanitizeSegment(target.name)
                const dot = seg.lastIndexOf(".")
                js(r"""filePath = dot > 0
            ? linkDir + seg.substring(0, dot) + ' (' + (n++) + ')' + seg.substring(dot)
            : linkDir + seg + ' (' + (n++) + ')';""")
            seen[filePath] = True
            entries.push({"path": filePath, "dir": False, "bytes": bytes})
        (folder.links or []).forEach(_cbkc5d_108)
    return entries
def zipBuild(entries):
    dos = zipDosTime(new Date())
    def _cbkc5d_110(e):
        return zipEncodeName(e.path)
    encNames = entries.map(_cbkc5d_110)
    totalSize = 0
    centralSize = 0
    def _cbkc5d_111(e, i):
        nameLen = encNames[i].length
        totalSize += (30 + nameLen) + (0 if e.dir else e.bytes.length)
        centralSize += 46 + nameLen
    entries.forEach(_cbkc5d_111)
    totalSize += centralSize + 22
    buf = new ArrayBuffer(totalSize)
    view = new DataView(buf)
    out = new Uint8Array(buf)
    offset = 0
    offsets = []
    def _cbkc5d_112(e, i):
        nameBytes = encNames[i]
        crc = 0 if e.dir else zipCrc32(e.bytes)
        size = 0 if e.dir else e.bytes.length
        offsets.push(offset)
        view.setUint32(offset, 0x04034b50, True)
        offset += 4
        view.setUint16(offset, 20, True)
        offset += 2
        view.setUint16(offset, 0x0800, True)
        offset += 2
        view.setUint16(offset, 0, True)
        offset += 2
        view.setUint16(offset, dos.time, True)
        offset += 2
        view.setUint16(offset, dos.date, True)
        offset += 2
        view.setUint32(offset, crc, True)
        offset += 4
        view.setUint32(offset, size, True)
        offset += 4
        view.setUint32(offset, size, True)
        offset += 4
        view.setUint16(offset, nameBytes.length, True)
        offset += 2
        view.setUint16(offset, 0, True)
        offset += 2
        out.set(nameBytes, offset)
        offset += nameBytes.length
        if not e.dir:
            out.set(e.bytes, offset)
            offset += e.bytes.length
    entries.forEach(_cbkc5d_112)
    centralStart = offset
    def _cbkc5d_113(e, i):
        nameBytes = encNames[i]
        crc = 0 if e.dir else zipCrc32(e.bytes)
        size = 0 if e.dir else e.bytes.length
        view.setUint32(offset, 0x02014b50, True)
        offset += 4
        view.setUint16(offset, 63, True)
        offset += 2
        view.setUint16(offset, 20, True)
        offset += 2
        view.setUint16(offset, 0x0800, True)
        offset += 2
        view.setUint16(offset, 0, True)
        offset += 2
        view.setUint16(offset, dos.time, True)
        offset += 2
        view.setUint16(offset, dos.date, True)
        offset += 2
        view.setUint32(offset, crc, True)
        offset += 4
        view.setUint32(offset, size, True)
        offset += 4
        view.setUint32(offset, size, True)
        offset += 4
        view.setUint16(offset, nameBytes.length, True)
        offset += 2
        view.setUint16(offset, 0, True)
        offset += 2
        view.setUint16(offset, 0, True)
        offset += 2
        view.setUint16(offset, 0, True)
        offset += 2
        view.setUint16(offset, 0, True)
        offset += 2
        view.setUint32(offset, (0x10 << 16) if e.dir else 0, True)
        offset += 4
        view.setUint32(offset, offsets[i], True)
        offset += 4
        out.set(nameBytes, offset)
        offset += nameBytes.length
    entries.forEach(_cbkc5d_113)
    centralLen = offset - centralStart
    view.setUint32(offset, 0x06054b50, True)
    offset += 4
    view.setUint16(offset, 0, True)
    offset += 2
    view.setUint16(offset, 0, True)
    offset += 2
    view.setUint16(offset, entries.length, True)
    offset += 2
    view.setUint16(offset, entries.length, True)
    offset += 2
    view.setUint32(offset, centralLen, True)
    offset += 4
    view.setUint32(offset, centralStart, True)
    offset += 4
    view.setUint16(offset, 0, True)
    offset += 2
    return new Blob([buf], {"type": "application/zip"})
def cabinetDownloadFolder(folderId):
    target = findFolderById(D(), folderId)
    if not target:
        return False
    base = zipSanitizeSegment(target.name) + "/"
    entries = collectFolderZipEntries(target, base, {})
    if not entries.length:
        # Empty folder? Still ship a zip with the directory entry!
        entries.push({"path": base, "dir": True, "bytes": None})
    try:
        const blob = zipBuild(entries)
        playCabinetSound(700, 0.12)
        return downloadBlob(blob, slugName(target.name) + ".zip")
    except Exception as e:
        return False
def cabinetExportDrawer():
    return downloadBlob(new Blob([cabinetSerializeDrawer()], {"type": "text/yaml;charset=utf-8"}), slugName(D().name) + ".kc")
# Whole-drawer .zip export: plain files + folders, links as _links/ copies!
def cabinetExportZip():
    try:
        const entries = collectFolderZipEntries(D(), "", {})
        const blob = zipBuild(entries)
        return downloadBlob(blob, slugName(D().name) + ".zip")
    except Exception as e:
        return False
def cabinetImportDrawer(file):
    if not file:
        return Promise.resolve(False)
    def _cbkc5d_114(resolve):
        reader = new FileReader()
        def _cbkc5d_115():
            parsed = cabinetParseDrawer(reader.result)
            if not parsed:
                resolve(False)
                return
            drawers.push({"id": uid(), "name": parsed.name, "files": parsed.files, "folders": parsed.folders or []})
            activeDrawerId = drawers[drawers.length - 1].id
            saveDrawer()
            renderDrawer()
            resolve(True)
        reader.onload = _cbkc5d_115
        def _cbkc5d_116():
            resolve(False)
        reader.onerror = _cbkc5d_116
        try:
            reader.readAsText(file)
        except Exception as e:
            resolve(False)
    return new Promise(_cbkc5d_114)
# The file "Keep a file on this computer" writes and reads: a .kc drawer (the open one)
def _cbkc5d_117():
    return cabinetSerializeDrawer()
def _cbkc5d_118(text):
    parsed = cabinetParseDrawer(text)
    if not parsed:
        raise new Error("That is not a Cabinet drawer")
    d = D()
    d.name = parsed.name
    d.files = parsed.files
    d.folders = parsed.folders or []
    saveDrawer()
    renderDrawer()
window.radiiFileFormat = {"ext": ".kc", "mime": "text/yaml", "make": _cbkc5d_117, "load": _cbkc5d_118}
def cabinetNewDrawer():
    d = {"id": uid(), "name": "Drawer " + (drawers.length + 1), "files": [], "folders": []}
    drawers.push(d)
    activeDrawerId = d.id
    currentFolderPath = []
    currentTagFilter = ""
    openDetailIds = {}
    disarmPickInside()
    saveDrawer()
    renderDrawer()
    return d.id
def cabinetFreshDrawer():
    drawers = [{"id": uid(), "name": "My Drawer", "files": [], "folders": []}]
    activeDrawerId = drawers[0].id
    currentFolderPath = []
    currentTagFilter = ""
    openDetailIds = {}
    disarmPickInside()
    saveDrawer()
    renderDrawer()
def cabinetSwitchDrawer(id):
    def _cbkc5d_119(d):
        return d.id == id
    if not drawers.some(_cbkc5d_119):
        return False
    activeDrawerId = id
    currentFolderPath = []
    currentTagFilter = ""
    openDetailIds = {}
    disarmPickInside()
    saveDrawer()
    renderDrawer()
    return True
def cabinetDeleteDrawer(id):
    if drawers.length <= 1:
        cabinetFreshDrawer()
        return True
    def _cbkc5d_120(d):
        return d.id != id
    drawers = drawers.filter(_cbkc5d_120)
    if activeDrawerId == id:
        activeDrawerId = drawers[0].id
    saveDrawer()
    renderDrawer()
    return True
def cabinetRename(name):
    D().name = String(name or "").substring(0, 60) or "My Drawer"
    saveDrawer()
    renderDrawer()
# ---- Rendering: files as cards (image previews inline!) ----
ICON_FILE = "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 24 24\"><path d=\"M0 0h24v24H0z\" fill=\"none\" /><path fill=\"none\" stroke=\"currentColor\" stroke-linecap=\"round\" stroke-linejoin=\"round\" stroke-width=\"2\" d=\"M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8zM14 2v6h6\" /></svg>"
ICON_MUSIC = "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"1em\" height=\"1em\" viewBox=\"0 0 24 24\"><path d=\"M0 0h24v24H0z\" fill=\"none\" /><path fill=\"none\" stroke=\"currentColor\" stroke-linecap=\"round\" stroke-linejoin=\"round\" stroke-width=\"2\" d=\"M8.25 17.982C8.25 19.65 6.85 21 5.126 21C3.399 21 2 19.649 2 17.982c0-1.665 1.4-3.016 3.126-3.016s3.124 1.35 3.124 3.016m0 0V5.077c0-.551.438-1.01 1.01-1.06l11.528-1.013a1.16 1.16 0 0 1 .852.275q.172.151.267.356q.094.206.093.43v12.711m0 0c0 1.665-1.4 3.017-3.125 3.017s-3.125-1.352-3.125-3.018s1.4-3.018 3.125-3.018S22 15.11 22 16.777m0 0v.001\" /></svg>"
ICON_VIDEO = "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"1em\" height=\"1em\" viewBox=\"0 0 24 24\"><path d=\"M0 0h24v24H0z\" fill=\"none\" /><path fill=\"none\" stroke=\"currentColor\" stroke-linecap=\"round\" stroke-linejoin=\"round\" stroke-width=\"2\" d=\"M17 3v4.225m0 0V12m0-4.775h4.5M17 12v4.718M17 12h5m-5 0H7m10 4.718V21m0-4.282h4.5M7 7.225H2.5m4.5 0V3m0 4.225V12m0 0H2m5 0v4.718m0 0H2.5m4.5 0V21M2 8a6 6 0 0 1 6-6h8a6 6 0 0 1 6 6v8a6 6 0 0 1-6 6H8a6 6 0 0 1-6-6z\" /></svg>"
ICON_KD = "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"1em\" height=\"1em\" viewBox=\"0 0 24 24\"><path d=\"M0 0h24v24H0z\" fill=\"none\" /><path fill=\"none\" stroke=\"currentColor\" stroke-linecap=\"round\" stroke-linejoin=\"round\" stroke-width=\"2\" d=\"M9.476 2H7.5a3 3 0 0 0-3 3v14a3 3 0 0 0 3 3h9a3 3 0 0 0 3-3v-7M9.476 2C10.856 2 12 3.119 12 4.5V7a2.5 2.5 0 0 0 2.5 2.5H17a2.5 2.5 0 0 1 2.5 2.5M9.476 2C13.576 2 19.5 7.956 19.5 12M8.833 17.5H15.5M8.833 14h4.445\" /></svg>"
ICON_KS = "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"1em\" height=\"1em\" viewBox=\"0 0 24 24\"><path d=\"M0 0h24v24H0z\" fill=\"none\"/><g fill=\"none\" stroke=\"currentColor\" stroke-linecap=\"round\" stroke-linejoin=\"round\" stroke-width=\"2\"><rect width=\"18\" height=\"18\" x=\"3\" y=\"3\" rx=\"2\" ry=\"2\"/><path d=\"M3 9h18M3 15h18M9 9v12m6-12v12\"/></g></svg>"
ICON_KV = "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"1em\" height=\"1em\" viewBox=\"0 0 24 24\"><path d=\"M0 0h24v24H0z\" fill=\"none\"/><path fill=\"currentColor\" d=\"m3.929 20.071l-.964-.268a1 1 0 0 0 1.232 1.232zm6.364-1.414l.12.993zm-4.95-4.95l.993.12zm14.143-4.95A1 1 0 1 0 20.9 7.343l-.707.707zm-2.829-5.656a1 1 0 1 0-1.414 1.414l.707-.707zM6.597 7.83l-.372-.928zm6.99-2.143l.708-.707zm4.946 5.803l.929.372zm-.221-1.078l.707-.708zm-2.144 6.99l-.928-.37zm-.801.621l-.126-.992zm.801-.62l.929.371l2.365-5.912l-.929-.372l-.928-.371l-2.365 5.912zm2.144-6.991l.707-.708l-4.724-4.724l-.707.707l-.707.707l4.724 4.725zm-5.803-4.946l-.371-.929l-5.913 2.365l.372.929l.37.928l5.914-2.365zM3.93 20.07l.268.964l.002-.001l.008-.002l.034-.01l.131-.035a79 79 0 0 1 2.128-.549c1.308-.319 2.848-.66 3.913-.788l-.12-.993l-.12-.993c-1.195.145-2.838.512-4.147.831a90 90 0 0 0-2.179.562l-.137.037l-.036.01l-.01.003h-.002zm6.364-1.414l.12.993c1.644-.2 3.999-.497 5.08-.634l-.127-.992l-.125-.992c-1.081.137-3.43.434-5.068.632zM5.976 8.634l-.992-.126c-.137 1.08-.434 3.435-.634 5.079l.993.12l.993.12c.198-1.637.495-3.987.632-5.068zm-.633 5.073l-.993-.12c-.129 1.065-.47 2.605-.788 3.913a89 89 0 0 1-.584 2.26l-.01.033l-.002.008v.002l1.926.536v-.001l.001-.003l.003-.01l.01-.035a49 49 0 0 0 .172-.64a90 90 0 0 0 .427-1.676c.32-1.31.686-2.951.83-4.146zm-.707 5.657l.707.707L11 14.414l-.707-.707L9.586 13l-5.657 5.657zm5.657-7.07L11 13l.707-.707l.707-.707a2 2 0 0 0-2.828 0zm1.414 0L11 13l.707.707l.707.707a2 2 0 0 0 0-2.828zm0 1.413L11 13l-.707.707l-.707.707a2 2 0 0 0 2.828 0zm-1.414 0L11 13l-.707-.707l-.707-.707a2 2 0 0 0 0 2.829zm9.9-5.657l.707-.707l-4.243-4.242l-.707.707l-.707.707l4.243 4.242zM6.597 7.832l-.372-.929c-.674.27-1.15.884-1.24 1.605l.991.126l.992.125v.001zm6.99-2.144l.708-.707a2 2 0 0 0-2.157-.443l.371.929l.371.928zm4.946 5.803l.929.372a2 2 0 0 0-.443-2.158l-.707.708l-.707.707zm-2.365 5.913l-.928-.372l.127.992l.125.992a2 2 0 0 0 1.605-1.241z\"/></svg>"
ICON_KA = "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"1em\" height=\"1em\" viewBox=\"0 0 24 24\"><path d=\"M0 0h24v24H0z\" fill=\"none\" /><path fill=\"none\" stroke=\"currentColor\" stroke-linecap=\"round\" stroke-linejoin=\"round\" stroke-width=\"2\" d=\"M2 3h20m-2.111 0v11a2.003 2.003 0 0 1-2 2H6.11a2 2 0 0 1-1.847-1.233A2 2 0 0 1 4.111 14V3M7 21l5-5l5 5\" /></svg>"
ICON_KB = "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"1em\" height=\"1em\" viewBox=\"0 0 24 24\"><path d=\"M0 0h24v24H0z\" fill=\"none\" /><g fill=\"none\" stroke=\"currentColor\" stroke-linecap=\"round\" stroke-linejoin=\"round\" stroke-width=\"2\"><path d=\"M21 11.722c0 5.186-18 5.186-18 0m0-6.389V18.85c0 4.2 18 4.2 18 0V5.333M12 2C7.03 2 3 3.433 3 5.2c0 4.622 18 4.622 18 0C21 3.433 16.97 2 12 2\" /><path d=\"M15.037 11.801c.936-.128 1.824-.32 2.615-.572M15 18.573A15.7 15.7 0 0 0 17.615 18\" /></g></svg>"
ICON_KF = "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"1em\" height=\"1em\" viewBox=\"0 0 24 24\"><path d=\"M0 0h24v24H0z\" fill=\"none\" /><path fill=\"none\" stroke=\"currentColor\" stroke-linecap=\"round\" stroke-linejoin=\"round\" stroke-width=\"2\" d=\"M8 4H6.5A2.5 2.5 0 0 0 4 6.5v12A3.5 3.5 0 0 0 7.5 22h9a3.5 3.5 0 0 0 3.5-3.5v-12A2.5 2.5 0 0 0 17.5 4H16m-6-2h4c2.64 0 2.65 4 0 4h-4c-2.65 0-2.64-4 0-4m2.5 9h4m-4 5h4m-9-5h1m-1 5h1\" /></svg>"
def cardHTML(f):
    previewContent = ICON_FILE
    previewClass = "file-preview"
    kind = radiiFileKind(f.name)
    if isImageFile(f.type, f.name) and f.dataUrl:
        previewContent = ("<img src=\"" + f.dataUrl) + "\" alt=\"\">"
    elif isAudioFile(f.type, f.name):
        previewContent = ICON_MUSIC
        previewClass = "file-preview audio-preview"
    elif isVideoFile(f.type, f.name):
        previewContent = ICON_VIDEO
        previewClass = "file-preview video-preview"
    elif kind == "kd":
        previewContent = ICON_KD
        previewClass = "file-preview kd-preview"
    elif kind == "ks":
        previewContent = ICON_KS
        previewClass = "file-preview ks-preview"
    elif kind == "kv":
        previewContent = ICON_KV
        previewClass = "file-preview kv-preview"
    elif kind == "ka":
        previewContent = ICON_KA
        previewClass = "file-preview ka-preview"
    elif kind == "kb":
        previewContent = ICON_KB
        previewClass = "file-preview kb-preview"
    elif kind == "kf":
        previewContent = ICON_KF
        previewClass = "file-preview kf-preview"
    tags = f.tags or []
    branchCodes = branchCodeSet()
    mergeNames = mergeNameSet()
    inMerge = fileLivesInMerge(f.id)
    def _cbkc5d_121(t):
        branchCls = " merge-tag" if (mergeNames[t] or inMerge) else (" branch-tag" if branchCodes[t] else "")
        return ((((("<span class=\"tag-chip" + branchCls) + "\" data-tag=\"") + escHtml(t)) + "\">") + escHtml(t)) + "<span class=\"tag-close\">×</span></span>"
    tagChips = tags.map(_cbkc5d_121).join(" ")
    # Connector-colored linked tag when any connector links to this file!
    linkedBy = findLinkingFolders(f.id)
    def _cbkc5d_122(c):
        linkerCls = " linker-tag" if (c.kind == "linker") else ""
        return ((((((("<span class=\"linked-tag" + linkerCls) + "\" title=\"Linked in ") + ("Linker" if (c.kind == "linker") else "Connector")) + ": ") + escHtml(c.name)) + "\">⇄ ") + escHtml(c.name)) + "</span>"
    linkedChips = linkedBy.map(_cbkc5d_122).join(" ")
    tagDisplay = ((tagChips + " ") if (tags.length > 0) else "") + linkedChips
    return (((((((((((((((((((((((((((("<div class=\"" + previewClass) + "\" data-preview=\"") + escHtml(f.id)) + "\">") + previewContent) + "</div>") + "<div class=\"file-tags\">") + tagDisplay) + "<button type=\"button\" class=\"add-tag-btn\" data-add-tag=\"") + escHtml(f.id)) + "\">+ Tag</button></div>") + "<div class=\"file-meta\"><div class=\"file-name\" data-rename-file=\"") + escHtml(f.id)) + "\" title=\"") + escHtml(f.name)) + " (double-click to rename!)\">") + escHtml(f.name)) + "</div>") + "<div class=\"file-sub\">") + escHtml(fileExt(f.name))) + " · ") + escHtml(fmtSize(f.size))) + "</div></div>") + "<div class=\"file-actions\"><button type=\"button\" data-download=\"") + escHtml(f.id)) + "\">Download</button>") + "<button type=\"button\" class=\"danger\" data-remove=\"") + escHtml(f.id)) + "\">Delete</button></div>"
def renderDrawer():
    grid = document.getElementById("file-grid")
    empty = document.getElementById("drawer-empty")
    title = document.getElementById("drawer-title")
    sub = document.getElementById("drawer-sub")
    total = document.getElementById("drawer-total")
    foot = document.getElementById("drawer-foot-count")
    nameInput = document.getElementById("drawer-name-input")
    tagFilter = document.getElementById("tag-filter")
    breadcrumb = document.getElementById("folder-breadcrumb")
    if not grid:
        return
    currentFolder = getCurrentFolder() or D()
    # Collect all unique tags from current drawer (all folders + folder tags + links!)
    def collectTags(folder):
        tags = new Set()
        def _cbkc5d_123(f):
            def _cbkc5d_124(t):
                tags.add(t)
            (f.tags or []).forEach(_cbkc5d_124)
        (folder.files or []).forEach(_cbkc5d_123)
        def _cbkc5d_125(f):
            def _cbkc5d_126(t):
                tags.add(t)
            (f.tags or []).forEach(_cbkc5d_126)
            def _cbkc5d_127(l):
                if l.fileId:
                    const target = findFileRecursive(D(), l.fileId)
                    if target:
                        def _cbkc5d_128(t):
                            tags.add(t)
                        (target.tags or []).forEach(_cbkc5d_128)
                elif l.folderId:
                    const linked = findFolderById(D(), l.folderId)
                    if linked:
                        def _cbkc5d_129(t):
                            tags.add(t)
                        (linked.tags or []).forEach(_cbkc5d_129)
            (f.links or []).forEach(_cbkc5d_127)
            def _cbkc5d_130(t):
                tags.add(t)
            collectTags(f).forEach(_cbkc5d_130)
        (folder.folders or []).forEach(_cbkc5d_125)
        return tags
    allTags = collectTags(D())
    # Update tag filter dropdown
    if tagFilter:
        const currentValue = tagFilter.value
        tagFilter.innerHTML = "<option value=\"\">All Files</option>"
        def _cbkc5d_131(tag):
            opt = document.createElement("option")
            opt.value = tag
            opt.textContent = tag
            tagFilter.appendChild(opt)
        Array.from(allTags).sort().forEach(_cbkc5d_131)
        tagFilter.value = currentValue if allTags.has(currentValue) else ""
        currentTagFilter = tagFilter.value
    # Build breadcrumb
    if breadcrumb:
        breadcrumb.innerHTML = ""
        const root = document.createElement("span")
        root.className = "breadcrumb-item"
        root.textContent = D().name
        root.setAttribute("data-path", "")
        breadcrumb.appendChild(root)
        def _cbkc5d_132(folderId, index):
            folder = findFolder(currentFolderPath.slice(0, index + 1))
            if folder:
                const sep = document.createElement("span")
                sep.className = "breadcrumb-sep"
                sep.textContent = " / "
                breadcrumb.appendChild(sep)
                const item = document.createElement("span")
                item.className = "breadcrumb-item"
                item.textContent = folder.name
                item.setAttribute("data-path", JSON.stringify(currentFolderPath.slice(0, index + 1)))
                breadcrumb.appendChild(item)
        currentFolderPath.forEach(_cbkc5d_132)
    # Get files and folders in current folder
    filesToShow = currentFolder.files or []
    foldersToShow = currentFolder.folders or []
    # Filter by tag if active
    if currentTagFilter:
        def _cbkc5d_133(f):
            return (f.tags or []).includes(currentTagFilter)
        filesToShow = filesToShow.filter(_cbkc5d_133)
        def _cbkc5d_134(f):
            if (f.tags or []).includes(currentTagFilter):
                return True
            # Check if folder or subfolders contain files (or links!) with this tag
            def folderHasTag(folder):
                def _cbkc5d_135(ff):
                    return (ff.tags or []).includes(currentTagFilter)
                if (folder.files or []).some(_cbkc5d_135):
                    return True
                def _cbkc5d_136(l):
                    if l.fileId:
                        const target = findFileRecursive(D(), l.fileId)
                        return target and (target.tags or []).includes(currentTagFilter)
                    if l.folderId:
                        const linked = findFolderById(D(), l.folderId)
                        return linked and (linked.tags or []).includes(currentTagFilter)
                    return False
                if (folder.links or []).some(_cbkc5d_136):
                    return True
                def _cbkc5d_137(ff):
                    return folderHasTag(ff)
                return (folder.folders or []).some(_cbkc5d_137)
            return folderHasTag(f)
        foldersToShow = foldersToShow.filter(_cbkc5d_134)
    grid.innerHTML = ""
    # Render folders first (draggable targets + outer IDs for tag removal!)
    def _cbkc5d_138(f):
        card = document.createElement("div")
        card.className = ((((((("folder-card" + (" node-card" if (f.kind == "node") else "")) + (" connector-card" if (f.kind == "connector") else "")) + (" linker-card" if (f.kind == "linker") else "")) + (" log-card" if (f.kind == "log") else "")) + (" branch-card" if (f.kind == "branch") else "")) + (" merge-card" if (f.kind == "merge") else "")) + (" node-off" if ((f.kind == "node") and (f.powered == False)) else "")) + (" pick-armed" if (((cabinetPickInsideId and (f.id == cabinetPickInsideId)) or (cabinetPickLinkId and (f.id == cabinetPickLinkId))) or (cabinetPickMergeId and (f.id == cabinetPickMergeId))) else "")
        card.setAttribute("draggable", "true")
        card.setAttribute("data-folder-card", f.id)
        if f.kind == "node":
            card.setAttribute("data-node-card", f.id)
        if f.kind == "connector":
            card.setAttribute("data-connector-card", f.id)
        card.innerHTML = folderCardHTML(f)
        grid.appendChild(card)
    foldersToShow.forEach(_cbkc5d_138)
    # Render files (draggable!)
    def _cbkc5d_139(f):
        card = document.createElement("div")
        card.className = "file-card"
        card.setAttribute("draggable", "true")
        card.setAttribute("data-file-card", f.id)
        card.innerHTML = cardHTML(f)
        grid.appendChild(card)
    filesToShow.forEach(_cbkc5d_139)
    totalItems = countItems(D())
    shownFiles = filesToShow.length
    shownFolders = foldersToShow.length
    if empty:
        empty.hidden = (filesToShow.length + foldersToShow.length) > 0
    if title:
        title.textContent = currentFolder.name or D().name
    if sub:
        if currentFolderPath.length > 0:
            if currentTagFilter:
                sub.textContent = ((((((((shownFolders + " folder") + ("s" if (shownFolders != 1) else "")) + ", ") + shownFiles) + " file") + ("s" if (shownFiles != 1) else "")) + " in \"") + currentFolder.name) + "\""
            else:
                sub.textContent = ((((((((shownFolders + " folder") + ("s" if (shownFolders != 1) else "")) + ", ") + shownFiles) + " file") + ("s" if (shownFiles != 1) else "")) + " in \"") + currentFolder.name) + "\""
        else:
            if currentTagFilter:
                sub.textContent = ((((((shownFiles + " file") + ("" if (shownFiles == 1) else "s")) + " tagged \"") + currentTagFilter) + "\" — ") + totalItems) + " items total"
            else:
                sub.textContent = ((totalItems + " item") + ("" if (totalItems == 1) else "s")) + " in this drawer — drop more here or press Upload Files!"
    if total:
        total.textContent = fmtSize(totalBytes())
    if foot:
        foot.textContent = totalItems + (" item" if (totalItems == 1) else " items")
    if (nameInput and (document.activeElement != nameInput)) and (nameInput.value != D().name):
        nameInput.value = D().name
    renderDrawerList()
def countFiles(folder):
    count = (folder.files or []).length
    def _cbkc5d_140(f):
        count += countFiles(f)
    (folder.folders or []).forEach(_cbkc5d_140)
    return count
# Total items: files AND folders count (a folder full of folders isn't empty)!
def countItems(folder):
    count = (folder.files or []).length + (folder.folders or []).length
    def _cbkc5d_141(f):
        count += countItems(f)
    (folder.folders or []).forEach(_cbkc5d_141)
    return count
ICON_FOLDER = "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"1em\" height=\"1em\" viewBox=\"0 0 16 16\"><path d=\"M0 0h16v16H0z\" fill=\"none\" /><path fill=\"currentColor\" fill-rule=\"evenodd\" d=\"M.5 4.5a3 3 0 0 1 3-3h1.257a3 3 0 0 1 2.122.879L7.5 3h5a3 3 0 0 1 3 3v5a3 3 0 0 1-3 3h-9a3 3 0 0 1-3-3zm4.25 2a.75.75 0 0 0 0 1.5h6.5a.75.75 0 0 0 0-1.5z\" clip-rule=\"evenodd\" /></svg>"
ICON_NODE = "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"1em\" height=\"1em\" viewBox=\"0 0 16 16\"><path d=\"M0 0h16v16H0z\" fill=\"none\" /><path fill=\"currentColor\" fill-rule=\"evenodd\" d=\"M2.327.504A.75.75 0 0 1 3 1.25V2a1.5 1.5 0 0 0 1.5 1.5h2.588A3.25 3.25 0 0 1 10.25 1l.167.004A3.25 3.25 0 0 1 13.5 4.25l-.004.167A3.25 3.25 0 0 1 10.25 7.5l-.167-.004A3.25 3.25 0 0 1 7.088 5H4.5c-.547 0-1.058-.15-1.5-.405V10a1.5 1.5 0 0 0 1.5 1.5h2.588a3.25 3.25 0 1 1 0 1.5H4.5a3 3 0 0 1-3-3V1.25A.75.75 0 0 1 2.25.5zM10.25 10.5a1.75 1.75 0 1 0 0 3.5a1.75 1.75 0 0 0 0-3.5m0-8a1.75 1.75 0 1 0 0 3.5a1.75 1.75 0 0 0 0-3.5\" clip-rule=\"evenodd\" /></svg>"
ICON_CONNECTOR = "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"1em\" height=\"1em\" viewBox=\"0 0 16 16\"><path d=\"M0 0h16v16H0z\" fill=\"none\" /><path fill=\"currentColor\" fill-rule=\"evenodd\" d=\"M13.5 11a1.5 1.5 0 1 0-3 0a1.5 1.5 0 0 0 3 0M12 14a3 3 0 1 0-.79-5.895L10.092 6.15a3 3 0 1 0-4.185 0L4.79 8.105A3.003 3.003 0 0 0 1 11a3 3 0 1 0 5.092-2.15L7.21 6.895a3 3 0 0 0 1.58 0L9.908 8.85A3 3 0 0 0 12 14m-6.5-3a1.5 1.5 0 1 0-3 0a1.5 1.5 0 0 0 3 0M8 2.5a1.5 1.5 0 1 1 0 3a1.5 1.5 0 0 1 0-3\" clip-rule=\"evenodd\" /></svg>"
ICON_LINKER = "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"1em\" height=\"1em\" viewBox=\"0 0 16 16\"><path d=\"M0 0h16v16H0z\" fill=\"none\" /><path fill=\"currentColor\" fill-rule=\"evenodd\" d=\"M14.25 7.25h-2.32a4.001 4.001 0 0 0-7.86 0H1.75a.75.75 0 0 0 0 1.5h2.32a4.001 4.001 0 0 0 7.86 0h2.32a.75.75 0 0 0 0-1.5M5.5 8a2.5 2.5 0 1 0 5 0a2.5 2.5 0 0 0-5 0\" clip-rule=\"evenodd\" /></svg>"
# Official Log icon!
ICON_LOG = "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"1em\" height=\"1em\" viewBox=\"0 0 16 16\"><path d=\"M0 0h16v16H0z\" fill=\"none\" /><path fill=\"currentColor\" fill-rule=\"evenodd\" d=\"M11.5 3h-7A1.5 1.5 0 0 0 3 4.5v7A1.5 1.5 0 0 0 4.5 13h3v-2.5a3 3 0 0 1 3-3H13v-3A1.5 1.5 0 0 0 11.5 3m1.303 6a1.5 1.5 0 0 1-.242.318l-3.243 3.243a1.5 1.5 0 0 1-.318.242V10.5A1.5 1.5 0 0 1 10.5 9zm.818 1.379a3 3 0 0 0 .879-2.122V4.5a3 3 0 0 0-3-3h-7a3 3 0 0 0-3 3v7a3 3 0 0 0 3 3h3.757a3 3 0 0 0 2.122-.879z\" clip-rule=\"evenodd\" /></svg>"
# Official Branch icon!
ICON_BRANCH = "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"1em\" height=\"1em\" viewBox=\"0 0 16 16\"><path d=\"M0 0h16v16H0z\" fill=\"none\" /><path fill=\"currentColor\" fill-rule=\"evenodd\" d=\"M3.504 5.897a2.751 2.751 0 1 1 1.503-.002A1.5 1.5 0 0 0 6.5 7.25h3a1.5 1.5 0 0 0 1.493-1.355a2.751 2.751 0 1 1 1.503.002A3 3 0 0 1 9.5 8.75h-.75v1.354a2.751 2.751 0 1 1-1.5 0V8.75H6.5a3 3 0 0 1-2.996-2.853M3 3.25a1.25 1.25 0 1 1 2.5 0a1.25 1.25 0 0 1-2.5 0m3.75 9.5a1.25 1.25 0 1 1 2.5 0a1.25 1.25 0 0 1-2.5 0m3.75-9.5a1.25 1.25 0 1 1 2.5 0a1.25 1.25 0 0 1-2.5 0\" clip-rule=\"evenodd\" /></svg>"
# Placeholder Merge icon (converging branches)! Swap when the final pick lands!
ICON_MERGE = "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"1em\" height=\"1em\" viewBox=\"0 0 16 16\"><path d=\"M0 0h16v16H0z\" fill=\"none\" /><circle cx=\"4.5\" cy=\"4\" r=\"2\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.6\" /><circle cx=\"4.5\" cy=\"12\" r=\"2\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.6\" /><circle cx=\"11.5\" cy=\"8\" r=\"2\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.6\" /><path fill=\"none\" stroke=\"currentColor\" stroke-linecap=\"round\" stroke-width=\"1.6\" d=\"M6.3 4.8C8.5 5.5 8.5 6.5 9.6 7M6.3 11.2c2.2-.7 2.2-1.7 3.3-2.2\" /></svg>"
def folderCardHTML(f):
    isNode = f.kind == "node"
    isConnector = f.kind == "connector"
    isLinker = f.kind == "linker"
    isLog = f.kind == "log"
    isBranch = f.kind == "branch"
    isMerge = f.kind == "merge"
    tags = f.tags or []
    branchCodes = branchCodeSet()
    mergeNames = mergeNameSet()
    inMerge = folderLivesInMerge(f.id)
    def _cbkc5d_142(t):
        branchCls = " merge-tag" if (mergeNames[t] or inMerge) else (" branch-tag" if branchCodes[t] else "")
        return ((((("<span class=\"tag-chip" + branchCls) + "\" data-tag=\"") + escHtml(t)) + "\">") + escHtml(t)) + "<span class=\"tag-close\">×</span></span>"
    tagChips = tags.map(_cbkc5d_142).join(" ")
    tagDisplay = (tagChips + " ") if (tags.length > 0) else ""
    linkedByFolders = findFoldersLinkingFolder(f.id)
    def _cbkc5d_143(c):
        return ((("<span class=\"linked-tag\" title=\"Linked in Connector: " + escHtml(c.name)) + "\">⇄ ") + escHtml(c.name)) + "</span>"
    linkedFolderChips = linkedByFolders.map(_cbkc5d_143).join(" ")
    folderTagDisplay = tagDisplay + ((linkedFolderChips + " ") if linkedFolderChips else "")
    fileCount = countItems(f)
    icon = ICON_NODE if isNode else (ICON_CONNECTOR if isConnector else (ICON_LINKER if isLinker else (ICON_LOG if isLog else (ICON_BRANCH if isBranch else (ICON_MERGE if isMerge else ICON_FOLDER)))))
    previewClass = ((((("file-preview" + (" node-preview" if isNode else "")) + (" connector-preview" if isConnector else "")) + (" linker-preview" if isLinker else "")) + (" log-preview" if isLog else "")) + (" branch-preview" if isBranch else "")) + (" merge-preview" if isMerge else "")
    badge = "<span class=\"node-badge\">NODE</span>" if isNode else ("<span class=\"connector-badge\">CONNECTOR</span>" if isConnector else ("<span class=\"linker-badge\">LINKER</span>" if isLinker else ("<span class=\"log-badge\">LOG</span>" if isLog else ((("<span class=\"branch-badge\">" + escHtml(f.code or "BRANCH")) + "</span>") if isBranch else ("<span class=\"merge-badge\">MERGE</span>" if isMerge else "")))))
    note = (((("<div class=\"node-note\" title=\"" + escHtml(f.note)) + "\">") + renderKeydownNote(f.note)) + "</div>") if (isNode and f.note) else ""
    powerLabel = ("Power On" if (f.powered == False) else "Power Off") if isNode else ""
    detailOpen = True if openDetailIds[f.id] else False
    detailArrow = "▴" if detailOpen else "▾"
    # Node superpowers live below the filename in a tidy accordion!
    nodeExtra = (((((((((((((((((((((("<div class=\"file-actions detail-toggle-row\"><button type=\"button\" class=\"detail-toggle node-toggle\" data-detail-toggle=\"" + escHtml(f.id)) + "\">Node actions ") + detailArrow) + "</button></div>") + "<div class=\"folder-detail") + (" open" if detailOpen else "")) + "\"><div class=\"node-btn-grid\">") + "<button type=\"button\" data-node-note=\"") + escHtml(f.id)) + "\">Note</button>") + "<button type=\"button\" data-node-duplicate=\"") + escHtml(f.id)) + "\">Clone</button>") + "<button type=\"button\" data-node-export=\"") + escHtml(f.id)) + "\">Export</button>") + "<button type=\"button\" data-node-power=\"") + escHtml(f.id)) + "\">") + powerLabel) + "</button>") + "</div></div>") if isNode else ""
    # Connector + Linker links and actions live below the filename!
    connectorExtra = ""
    if isConnector or isLinker:
        const links = f.links or []
        def _cbkc5d_144(l):
            if l.folderId:
                const linked = findFolderById(D(), l.folderId)
                if not linked:
                    return (((("<div class=\"link-row link-broken\"><div class=\"link-top\"><span class=\"link-name\" title=\"Linked folder is missing!\">Missing folder</span></div>" + "<div class=\"link-btns\"><button type=\"button\" class=\"link-btn\" data-link-unlink=\"") + escHtml(f.id)) + ":") + escHtml(l.id)) + "\">Unlink</button></div></div>"
                return (((((((((((((((((("<div class=\"link-row\"><div class=\"link-top\"><span class=\"link-name\" data-link-open-folder=\"" + escHtml(f.id)) + ":") + escHtml(l.id)) + "\" title=\"") + escHtml(linked.name)) + " (click to open!)\">") + escHtml(linked.name)) + "</span>") + "<span class=\"link-sub\">Folder · ") + countItems(linked)) + " item") + ("s" if (countItems(linked) != 1) else "")) + "</span></div>") + "<div class=\"link-btns\">") + "<button type=\"button\" class=\"link-btn\" data-link-unlink=\"") + escHtml(f.id)) + ":") + escHtml(l.id)) + "\">Unlink</button></div></div>"
            target = findFileRecursive(D(), l.fileId)
            if not target:
                return (((("<div class=\"link-row link-broken\"><div class=\"link-top\"><span class=\"link-name\" title=\"Linked file is missing!\">Missing file</span></div>" + "<div class=\"link-btns\"><button type=\"button\" class=\"link-btn\" data-link-unlink=\"") + escHtml(f.id)) + ":") + escHtml(l.id)) + "\">Unlink</button></div></div>"
            insideBtn = "" if isLinker else (((("<button type=\"button\" class=\"link-btn\" data-link-inside=\"" + escHtml(f.id)) + ":") + escHtml(l.id)) + "\" title=\"Move the real file inside!\">Move</button>")
            return ((((((((((((((((((("<div class=\"link-row\"><div class=\"link-top\"><span class=\"link-name\" data-link-open=\"" + escHtml(f.id)) + ":") + escHtml(l.id)) + "\" title=\"") + escHtml(target.name)) + " (click to open!)\">") + escHtml(target.name)) + "</span>") + "<span class=\"link-sub\">") + escHtml(fileExt(target.name))) + " · ") + escHtml(fmtSize(target.size))) + "</span></div>") + "<div class=\"link-btns\">") + insideBtn) + "<button type=\"button\" class=\"link-btn\" data-link-unlink=\"") + escHtml(f.id)) + ":") + escHtml(l.id)) + "\">Unlink</button></div></div>"
        const linkRows = links.map(_cbkc5d_144).join("")
        const moveBtn = "" if isLinker else (("<button type=\"button\" data-connector-pick=\"" + escHtml(f.id)) + "\" title=\"Pick an existing file to move inside!\">Move</button>")
        connectorExtra = ((((((((((((((((((("<div class=\"file-actions detail-toggle-row\"><button type=\"button\" class=\"detail-toggle " + ("linker-toggle" if isLinker else "connector-toggle")) + "\" data-detail-toggle=\"") + escHtml(f.id)) + "\" title=\"Linked files live here!\">Links (") + links.length) + ") ") + detailArrow) + "</button></div>") + "<div class=\"folder-detail") + (" open" if detailOpen else "")) + "\"><div class=\"connector-link-list\">") + (linkRows or "<div class=\"connector-empty\">No links yet! Use “Link” below to connect one!</div>")) + "</div>") + "<div class=\"connector-detail-btns\"><button type=\"button\" data-connector-add=\"") + escHtml(f.id)) + "\" title=\"Upload files!\">Add…</button>") + moveBtn) + "<button type=\"button\" data-connector-link=\"") + escHtml(f.id)) + "\" title=\"Pick an existing file to link without moving!\">Link</button></div></div>"
    # Log entries live below the filename in a tidy accordion (Keydown renders)!
    logExtra = ""
    if isLog:
        const entries = f.entries or []
        def _cbkc5d_145(en):
            stamp = ""
            try:
                stamp = new Date(en.addedAt).toLocaleString()
            except Exception as e:
                stamp = ""
            return ((((((((((("<div class=\"log-row\"><div class=\"log-top\"><span class=\"log-text\" title=\"" + escHtml(en.text)) + "\">") + renderKeydownNote(en.text)) + "</span>") + "<button type=\"button\" class=\"log-del\" data-log-del=\"") + escHtml(f.id)) + ":") + escHtml(en.id)) + "\" title=\"Delete entry!\">×</button></div>") + "<div class=\"log-stamp\">") + escHtml(stamp)) + "</div></div>"
        const entryRows = entries.map(_cbkc5d_145).join("")
        logExtra = ((((((((((((("<div class=\"file-actions detail-toggle-row\"><button type=\"button\" class=\"detail-toggle log-toggle\" data-detail-toggle=\"" + escHtml(f.id)) + "\" title=\"Timestamped log entries live here!\">Log (") + entries.length) + ") ") + detailArrow) + "</button></div>") + "<div class=\"folder-detail") + (" open" if detailOpen else "")) + "\"><div class=\"log-list\">") + (entryRows or "<div class=\"log-empty\">No entries yet! Log one below!</div>")) + "</div>") + "<div class=\"log-add-row\"><button type=\"button\" data-log-add=\"") + escHtml(f.id)) + "\" title=\"Append a timestamped entry!\">Log entry…</button></div></div>"
    # Branch superpowers: clone with lineage, recolor, export!
    branchExtra = ""
    if isBranch:
        const rgb = hexToRgb(f.color)
        const cr = rgb.r if rgb else 59
        const cg = rgb.g if rgb else 255
        const cb = rgb.b if rgb else 65
        branchExtra = ((((((((((((((((((((((((((((((((((((((((((((((((((((((((((((("<div class=\"file-actions detail-toggle-row\"><button type=\"button\" class=\"detail-toggle branch-toggle\" data-detail-toggle=\"" + escHtml(f.id)) + "\" title=\"Branch superpowers live here!\">Branch ") + escHtml(f.code or "????")) + " ") + detailArrow) + "</button></div>") + "<div class=\"folder-detail") + (" open" if detailOpen else "")) + "\"><div class=\"node-btn-grid\">") + "<button type=\"button\" data-branch-clone=\"") + escHtml(f.id)) + "\" title=\"Clone this Branch (stamps your code as a tag)!\">Clone</button>") + "<button type=\"button\" data-branch-export=\"") + escHtml(f.id)) + "\" title=\"Export this Branch as .kc!\">Export</button>") + "</div><div class=\"branch-color-row\"><button type=\"button\" data-branch-color=\"") + escHtml(f.id)) + "\" title=\"Pick a custom preview color!\">Color…</button></div>") + "<div class=\"branch-color-menu\" data-branch-panel=\"") + escHtml(f.id)) + "\" hidden>") + "<div class=\"branch-color-row\"><span>R</span><input type=\"range\" min=\"0\" max=\"255\" value=\"") + cr) + "\" data-branch-r=\"") + escHtml(f.id)) + "\"><b data-branch-rv=\"") + escHtml(f.id)) + "\">") + cr) + "</b></div>") + "<div class=\"branch-color-row\"><span>G</span><input type=\"range\" min=\"0\" max=\"255\" value=\"") + cg) + "\" data-branch-g=\"") + escHtml(f.id)) + "\"><b data-branch-gv=\"") + escHtml(f.id)) + "\">") + cg) + "</b></div>") + "<div class=\"branch-color-row\"><span>B</span><input type=\"range\" min=\"0\" max=\"255\" value=\"") + cb) + "\" data-branch-b=\"") + escHtml(f.id)) + "\"><b data-branch-bv=\"") + escHtml(f.id)) + "\">") + cb) + "</b></div>") + "<div class=\"branch-color-row\"><span class=\"branch-swatch\" data-branch-swatch=\"") + escHtml(f.id)) + "\"></span><span class=\"branch-hex\" data-branch-hex=\"") + escHtml(f.id)) + "\">") + escHtml(rgbToHex(cr, cg, cb))) + "</span></div>") + "<div class=\"branch-color-row\"><button type=\"button\" data-branch-save=\"") + escHtml(f.id)) + "\">Save</button>") + "<button type=\"button\" data-branch-reset=\"") + escHtml(f.id)) + "\" title=\"Back to default green!\">Reset</button></div>") + "</div></div>"
    # Merge absorption: collected notes + Absorb button!
    mergeExtra = ""
    if isMerge:
        const notes = f.notes or []
        def _cbkc5d_146(n):
            return (((((("<div class=\"merge-note-row\"><div class=\"merge-note-from\">from " + escHtml(n.from or "unknown")) + "</div>") + "<div class=\"merge-note-text\" title=\"") + escHtml(n.note)) + "\">") + renderKeydownNote(n.note)) + "</div></div>"
        const noteRows = notes.map(_cbkc5d_146).join("")
        mergeExtra = ((((((((((((("<div class=\"file-actions detail-toggle-row\"><button type=\"button\" class=\"detail-toggle merge-toggle\" data-detail-toggle=\"" + escHtml(f.id)) + "\" title=\"Absorbed notes live here!\">Merge (") + notes.length) + ") ") + detailArrow) + "</button></div>") + "<div class=\"folder-detail") + (" open" if detailOpen else "")) + "\"><div class=\"merge-note-list\">") + (noteRows or "<div class=\"merge-empty\">Nothing absorbed yet! Absorb a Branch or Node below!</div>")) + "</div>") + "<div class=\"merge-absorb-row\"><button type=\"button\" data-merge-pick=\"") + escHtml(f.id)) + "\" title=\"Pick a Branch or Node to absorb!\">Absorb…</button></div></div>"
    # Branches can recolor their preview via the RGB picker!
    previewStyle = ""
    if isBranch and f.color:
        const bottom = shadeHex(f.color, 0.72)
        if bottom:
            previewStyle = (((" style=\"background: linear-gradient(180deg, " + escHtml(f.color)) + " 0%, ") + escHtml(bottom)) + " 100%);\""
    return ((((((((((((((((((((((((((((((((((((("<div class=\"" + previewClass) + "\" data-folder=\"") + escHtml(f.id)) + "\"") + previewStyle) + ">") + badge) + icon) + "</div>") + "<div class=\"file-tags\">") + folderTagDisplay) + "<button type=\"button\" class=\"add-tag-btn\" data-add-folder-tag=\"") + escHtml(f.id)) + "\">+ Tag</button></div>") + "<div class=\"file-meta\"><div class=\"file-name\" data-rename-folder=\"") + escHtml(f.id)) + "\" title=\"") + escHtml(f.name)) + " (double-click to rename!)\">") + escHtml(f.name)) + "</div>") + note) + "<div class=\"file-sub\">") + fileCount) + " item") + ("s" if (fileCount != 1) else "")) + "</div></div>") + connectorExtra) + nodeExtra) + logExtra) + branchExtra) + mergeExtra) + "<div class=\"file-actions\"><button type=\"button\" data-download-folder=\"") + escHtml(f.id)) + "\">Download</button>") + "<button type=\"button\" class=\"danger\" data-remove-folder=\"") + escHtml(f.id)) + "\">Delete</button></div>"
# ---- Drawer menu: one row per drawer, folder icons show open vs shut! ----
def renderDrawerList():
    list = document.getElementById("drawer-list")
    if not list:
        return
    list.innerHTML = ""
    def _cbkc5d_147(d):
        open = d.id == activeDrawerId
        row = document.createElement("div")
        row.className = "drawer-item" + (" active" if open else "")
        pick = document.createElement("button")
        pick.type = "button"
        pick.className = "drawer-pick"
        pick.setAttribute("data-drawer", d.id)
        pick.title = d.name
        ico = document.createElement("span")
        ico.className = "drawer-ico" + (" open" if open else "")
        ico.innerHTML = ICON_OPEN if open else ICON_CLOSED
        nm = document.createElement("span")
        nm.className = "drawer-name"
        nm.textContent = d.name
        ct = document.createElement("span")
        ct.className = "drawer-count"
        ct.textContent = countItems(d)
        pick.appendChild(ico)
        pick.appendChild(nm)
        pick.appendChild(ct)
        row.appendChild(pick)
        del_ = document.createElement("button")
        del_.type = "button"
        del_.className = "drawer-del"
        del_.setAttribute("data-del-drawer", d.id)
        del_.title = "Delete drawer"
        del_.textContent = "×"
        row.appendChild(del_)
        list.appendChild(row)
    drawers.forEach(_cbkc5d_147)
# ---- Lightbox (image previews, full size!) ----
def openLightbox(id):
    f = cabinetFindFile(id)
    if ((not f) or (not isImageFile(f.type, f.name))) or (not f.dataUrl):
        return False
    lightboxFileId = id
    overlay = document.getElementById("lightbox-overlay")
    img = document.getElementById("lightbox-img")
    title = document.getElementById("lightbox-title")
    if (not overlay) or (not img):
        return False
    img.src = f.dataUrl
    if title:
        title.textContent = f.name
    overlay.classList.add("active")
    return True
def closeLightbox():
    lightboxFileId = None
    overlay = document.getElementById("lightbox-overlay")
    if overlay:
        overlay.classList.remove("active")
# ---- Wiring (once!) ----
def initCabinet():
    loadDrawer()
    loadCabinetViewMode()
    renderDrawer()
    # IndexedDB holds the full library including big music/movie blobs!
    # It loads async and re-renders if it has newer or more complete data!
    try:
        loadFromIDBAsync()
    except Exception as e:
        pass
    if initCabinet._done:
        return
    initCabinet._done = True
    # Unlock audio on first gesture so later blips never start suspended!
    def _cbkc5d_148():
        ensureCabinetAudioCtx()
    unlockAudio = _cbkc5d_148
    def _cbkc5d_149(t):
        try:
            document.addEventListener(t, unlockAudio, {"once": True, "passive": True})
        except Exception as e:
            try:
                document.addEventListener(t, unlockAudio)
            except Exception as err:
                pass
    ["pointerdown", "keydown", "touchstart"].forEach(_cbkc5d_149)
    def _cbkc5d_150(id):
        return document.getElementById(id)
    byId = _cbkc5d_150
    newBtn = byId("drawer-new-btn")
    upBtn = byId("drawer-upload-btn")
    newFolderBtn = byId("folder-new-btn")
    shareBtn = byId("drawer-share-btn")
    impBtn = byId("drawer-import-btn")
    fileInput = byId("file-input")
    drawerFileInput = byId("drawer-file-input")
    nameInput = byId("drawer-name-input")
    grid = byId("file-grid")
    drawerList = byId("drawer-list")
    zone = byId("drop-zone")
    overlay = byId("lightbox-overlay")
    if newBtn:
        def _cbkc5d_151():
            playCabinetSound(550, 0.1)
            cabinetNewDrawer()
        newBtn.addEventListener("click", _cbkc5d_151)
    if upBtn and fileInput:
        def _cbkc5d_152():
            playCabinetSound(750, 0.1)
            fileInput.click()
        upBtn.addEventListener("click", _cbkc5d_152)
    folderMenu = byId("folder-type-menu")
    def closeFolderMenu():
        if folderMenu:
            folderMenu.classList.remove("open")
    if newFolderBtn:
        def _cbkc5d_153(e):
            e.stopPropagation()
            playCabinetSound(550, 0.1)
            closeShareMenu()
            if folderMenu:
                folderMenu.classList.toggle("open")
        newFolderBtn.addEventListener("click", _cbkc5d_153)
    if folderMenu:
        def _cbkc5d_154(e):
            opt = e.target.closest("[data-folder-kind]") if e.target.closest else None
            if not opt:
                return
            e.stopPropagation()
            rawKind = opt.getAttribute("data-folder-kind")
            kind = "node" if (rawKind == "node") else ("connector" if (rawKind == "connector") else ("linker" if (rawKind == "linker") else ("log" if (rawKind == "log") else ("branch" if (rawKind == "branch") else ("merge" if (rawKind == "merge") else "folder")))))
            closeFolderMenu()
            playCabinetSound(550, 0.1)
            label = "Node name:" if (kind == "node") else ("Connector name:" if (kind == "connector") else ("Linker name:" if (kind == "linker") else ("Log name:" if (kind == "log") else ("Branch name:" if (kind == "branch") else ("Merge name:" if (kind == "merge") else "Folder name:")))))
            name = prompt(label)
            if name and name.trim():
                cabinetCreateFolder(name.trim(), kind)
        folderMenu.addEventListener("click", _cbkc5d_154)
    shareMenu = byId("share-type-menu")
    def closeShareMenu():
        if shareMenu:
            shareMenu.classList.remove("open")
    if shareBtn:
        def _cbkc5d_155(e):
            e.stopPropagation()
            playCabinetSound(550, 0.1)
            closeFolderMenu()
            if shareMenu:
                shareMenu.classList.toggle("open")
        shareBtn.addEventListener("click", _cbkc5d_155)
    if shareMenu:
        def _cbkc5d_156(e):
            opt = e.target.closest("[data-share-format]") if e.target.closest else None
            if not opt:
                return
            e.stopPropagation()
            fmt = opt.getAttribute("data-share-format")
            closeShareMenu()
            playCabinetSound(750, 0.12)
            if fmt == "zip":
                cabinetExportZip()
            else:
                cabinetExportDrawer()
        shareMenu.addEventListener("click", _cbkc5d_156)
    def _cbkc5d_157(e):
        if folderMenu and folderMenu.classList.contains("open"):
            const wrap = byId("folder-new-wrap")
            if (not wrap) or (not wrap.contains(e.target)):
                closeFolderMenu()
        if shareMenu and shareMenu.classList.contains("open"):
            const wrap = byId("share-wrap")
            if (not wrap) or (not wrap.contains(e.target)):
                closeShareMenu()
    document.addEventListener("click", _cbkc5d_157)
    def _cbkc5d_158(e):
        if (e.key == "Escape") and folderMenu:
            closeFolderMenu()
        if (e.key == "Escape") and shareMenu:
            closeShareMenu()
        if (e.key == "Escape") and cabinetPickInsideId:
            disarmPickInside()
    document.addEventListener("keydown", _cbkc5d_158)
    if fileInput:
        def _cbkc5d_159():
            def _cbkc5d_160():
                pass
            cabinetAddFiles(fileInput.files).catch(_cbkc5d_160)
            try:
                fileInput.value = ""
            except Exception as e:
                pass
        fileInput.addEventListener("change", _cbkc5d_159)
    if impBtn and drawerFileInput:
        def _cbkc5d_161():
            playCabinetSound(650, 0.1)
            drawerFileInput.click()
        impBtn.addEventListener("click", _cbkc5d_161)
    if drawerFileInput:
        def _cbkc5d_162():
            def _cbkc5d_163():
                pass
            cabinetImportDrawer(drawerFileInput.files[0]).catch(_cbkc5d_163)
            try:
                drawerFileInput.value = ""
            except Exception as e:
                pass
        drawerFileInput.addEventListener("change", _cbkc5d_162)
    if nameInput:
        def _cbkc5d_164():
            cabinetRename(nameInput.value)
        nameInput.addEventListener("input", _cbkc5d_164)
    tagFilter = byId("tag-filter")
    if tagFilter:
        def _cbkc5d_165():
            playCabinetSound(600, 0.08)
            currentTagFilter = tagFilter.value
            renderDrawer()
        tagFilter.addEventListener("change", _cbkc5d_165)
    pickCancel = byId("pick-cancel")
    if pickCancel:
        def _cbkc5d_166():
            playCabinetSound(350, 0.08)
            disarmPickInside()
        pickCancel.addEventListener("click", _cbkc5d_166)
    viewListBtn = byId("view-list-btn")
    if viewListBtn:
        def _cbkc5d_167():
            playCabinetSound(600, 0.08)
            setCabinetViewMode("list")
        viewListBtn.addEventListener("click", _cbkc5d_167)
    viewCardsBtn = byId("view-cards-btn")
    if viewCardsBtn:
        def _cbkc5d_168():
            playCabinetSound(600, 0.08)
            setCabinetViewMode("cards")
        viewCardsBtn.addEventListener("click", _cbkc5d_168)
    if drawerList:
        def _cbkc5d_169(e):
            del_ = e.target.closest("[data-del-drawer]") if e.target.closest else None
            if del_:
                playCabinetSound(350, 0.1)
                cabinetDeleteDrawer(del_.getAttribute("data-del-drawer"))
                return
            pick = e.target.closest("[data-drawer]") if e.target.closest else None
            if pick:
                playCabinetSound(600, 0.08)
                cabinetSwitchDrawer(pick.getAttribute("data-drawer"))
        drawerList.addEventListener("click", _cbkc5d_169)
        def _cbkc5d_170(e):
            if e.target.closest and e.target.closest("button"):
                e.preventDefault()
        drawerList.addEventListener("mousedown", _cbkc5d_170)
    if grid:
        def _cbkc5d_171(e):
            # Pick mode armed: plain clicks move, link, or merge!
            if (cabinetPickInsideId or cabinetPickLinkId) or cabinetPickMergeId:
                const onBtn = e.target.closest("button, a, input, select, .tag-chip, .link-row") if e.target.closest else None
                if not onBtn:
                    const pickCard = e.target.closest("[data-file-card]") if e.target.closest else None
                    if pickCard and (not cabinetPickMergeId):
                        e.preventDefault()
                        e.stopPropagation()
                        const fid = pickCard.getAttribute("data-file-card")
                        if cabinetPickLinkId:
                            const tid = cabinetPickLinkId
                            disarmPickInside()
                            playCabinetSound(650, 0.12)
                            cabinetLinkFileToConnector(fid, tid)
                        else:
                            const tid = cabinetPickInsideId
                            disarmPickInside()
                            playCabinetSound(650, 0.12)
                            cabinetMoveFileToFolder(fid, tid)
                        return
                    const pickFolder = e.target.closest("[data-folder-card]") if e.target.closest else None
                    const armedId = (cabinetPickInsideId or cabinetPickLinkId) or cabinetPickMergeId
                    if pickFolder and (pickFolder.getAttribute("data-folder-card") != armedId):
                        e.preventDefault()
                        e.stopPropagation()
                        const fid = pickFolder.getAttribute("data-folder-card")
                        if cabinetPickLinkId:
                            const tid = cabinetPickLinkId
                            disarmPickInside()
                            playCabinetSound(650, 0.12)
                            cabinetLinkFolder(tid, fid)
                        elif cabinetPickMergeId:
                            const cand = findFolderById(D(), fid)
                            if cand and ((cand.kind == "branch") or (cand.kind == "node")):
                                const tid = cabinetPickMergeId
                                disarmPickInside()
                                playCabinetSound(650, 0.12)
                                cabinetMergeInto(tid, fid)
                            # Other kinds are ignored so the pick stays armed!
                        else:
                            const tid = cabinetPickInsideId
                            disarmPickInside()
                            playCabinetSound(650, 0.12)
                            cabinetMoveFolderToFolder(fid, tid)
                        return
                    if pickFolder and (pickFolder.getAttribute("data-folder-card") == armedId):
                        e.preventDefault()
                        e.stopPropagation()
                        disarmPickInside()
                        return
            dl = e.target.closest("[data-download]") if e.target.closest else None
            if dl:
                playCabinetSound(700, 0.08)
                cabinetDownloadFile(dl.getAttribute("data-download"))
                return
            dlFolder = e.target.closest("[data-download-folder]") if e.target.closest else None
            if dlFolder:
                cabinetDownloadFolder(dlFolder.getAttribute("data-download-folder"))
                return
            rm = e.target.closest("[data-remove]") if e.target.closest else None
            if rm:
                playCabinetSound(350, 0.1)
                cabinetRemoveFile(rm.getAttribute("data-remove"))
                return
            rmFolder = e.target.closest("[data-remove-folder]") if e.target.closest else None
            if rmFolder:
                playCabinetSound(350, 0.1)
                cabinetRemoveFolder(rmFolder.getAttribute("data-remove-folder"))
                return
            # Detail accordions toggle below the filename!
            detailToggle = e.target.closest("[data-detail-toggle]") if e.target.closest else None
            if detailToggle:
                e.stopPropagation()
                playCabinetSound(500, 0.08)
                const id = detailToggle.getAttribute("data-detail-toggle")
                if openDetailIds[id]:
                    del openDetailIds[id]
                else:
                    openDetailIds[id] = True
                renderDrawer()
                return
            # Pick mode: click a file to move it inside the armed Connector!
            connPick = e.target.closest("[data-connector-pick]") if e.target.closest else None
            if connPick:
                e.stopPropagation()
                playCabinetSound(500, 0.1)
                armPickInside(connPick.getAttribute("data-connector-pick"))
                return
            # Log mode: append a timestamped entry to the Log folder!
            logAdd = e.target.closest("[data-log-add]") if e.target.closest else None
            if logAdd:
                e.stopPropagation()
                playCabinetSound(500, 0.1)
                const val = prompt("Log entry (Keydown supported!):")
                if val is not null:
                    cabinetLogEntry(logAdd.getAttribute("data-log-add"), val)
                return
            # Branch powers: clone with lineage, export, recolor!
            branchClone = e.target.closest("[data-branch-clone]") if e.target.closest else None
            if branchClone:
                e.stopPropagation()
                playCabinetSound(650, 0.12)
                cabinetBranchClone(branchClone.getAttribute("data-branch-clone"))
                return
            branchExport = e.target.closest("[data-branch-export]") if e.target.closest else None
            if branchExport:
                e.stopPropagation()
                cabinetExportFolder(branchExport.getAttribute("data-branch-export"))
                return
            branchColorBtn = e.target.closest("[data-branch-color]") if e.target.closest else None
            if branchColorBtn:
                e.stopPropagation()
                playCabinetSound(500, 0.08)
                const panel = branchColorBtn.closest(".folder-detail") if branchColorBtn.closest else None
                const menu = panel.querySelector("[data-branch-panel]") if panel else None
                if menu:
                    if menu.hasAttribute("hidden"):
                        menu.removeAttribute("hidden")
                    else:
                        menu.setAttribute("hidden", "")
                return
            branchSave = e.target.closest("[data-branch-save]") if e.target.closest else None
            if branchSave:
                e.stopPropagation()
                const id = branchSave.getAttribute("data-branch-save")
                const panel = branchSave.closest("[data-branch-panel]") if branchSave.closest else None
                const hex = branchPanelHex(panel) if panel else ""
                playCabinetSound(650, 0.1)
                cabinetSetBranchColor(id, hex)
                return
            branchReset = e.target.closest("[data-branch-reset]") if e.target.closest else None
            if branchReset:
                e.stopPropagation()
                playCabinetSound(500, 0.1)
                cabinetSetBranchColor(branchReset.getAttribute("data-branch-reset"), "")
                return
            logDel = e.target.closest("[data-log-del]") if e.target.closest else None
            if logDel:
                e.stopPropagation()
                playCabinetSound(350, 0.08)
                const parts = (logDel.getAttribute("data-log-del") or "").split(":")
                cabinetDeleteLogEntry(parts[0], parts.slice(1).join(":"))
                return
            # Link mode: click a file to link it to the armed Connector!
            connLink = e.target.closest("[data-connector-link]") if e.target.closest else None
            if connLink:
                e.stopPropagation()
                playCabinetSound(500, 0.1)
                armPickLink(connLink.getAttribute("data-connector-link"))
                return
            # Merge mode: click a Branch/Node to absorb it into the armed Merge!
            mergePick = e.target.closest("[data-merge-pick]") if e.target.closest else None
            if mergePick:
                e.stopPropagation()
                playCabinetSound(500, 0.1)
                armPickMerge(mergePick.getAttribute("data-merge-pick"))
                return
            nodeNote = e.target.closest("[data-node-note]") if e.target.closest else None
            if nodeNote:
                e.stopPropagation()
                playCabinetSound(500, 0.1)
                const target = findFolderById(D(), nodeNote.getAttribute("data-node-note"))
                const cur = target.note if (target and target.note) else ""
                const val = prompt("Node note (Keydown: **bold** *italic* `code` ~G~gel~G~ #C#chip#):", cur)
                if val is not null:
                    cabinetSetFolderNote(nodeNote.getAttribute("data-node-note"), val.trim())
                return
            nodeDup = e.target.closest("[data-node-duplicate]") if e.target.closest else None
            if nodeDup:
                e.stopPropagation()
                playCabinetSound(650, 0.12)
                cabinetDuplicateFolder(nodeDup.getAttribute("data-node-duplicate"))
                return
            nodeExp = e.target.closest("[data-node-export]") if e.target.closest else None
            if nodeExp:
                e.stopPropagation()
                cabinetExportFolder(nodeExp.getAttribute("data-node-export"))
                return
            nodePow = e.target.closest("[data-node-power]") if e.target.closest else None
            if nodePow:
                e.stopPropagation()
                playCabinetSound(600, 0.1)
                cabinetToggleFolderPower(nodePow.getAttribute("data-node-power"))
                return
            tagClose = e.target.closest(".tag-close") if e.target.closest else None
            if tagClose:
                e.stopPropagation()
                playCabinetSound(350, 0.08)
                const chip = tagClose.closest(".tag-chip") if tagClose.closest else tagClose.parentNode
                const tagName = chip.getAttribute("data-tag") if (chip and chip.getAttribute) else None
                if tagName:
                    const folderCard = tagClose.closest("[data-folder-card]") if tagClose.closest else None
                    const fileCard = tagClose.closest("[data-file-card]") if tagClose.closest else None
                    if folderCard:
                        cabinetRemoveFolderTag(folderCard.getAttribute("data-folder-card"), tagName)
                    elif fileCard:
                        cabinetRemoveTag(fileCard.getAttribute("data-file-card"), tagName)
                    else:
                        # Fallback: try inner preview ids
                        const gridItem = (chip.closest(".file-card") or chip.closest(".folder-card")) if chip.closest else None
                        if gridItem:
                            const innerFile = gridItem.querySelector("[data-preview]") if gridItem.querySelector else None
                            const innerFolder = gridItem.querySelector("[data-folder]") if gridItem.querySelector else None
                            if innerFolder:
                                cabinetRemoveFolderTag(innerFolder.getAttribute("data-folder"), tagName)
                            elif innerFile:
                                cabinetRemoveTag(innerFile.getAttribute("data-preview"), tagName)
                return
            addTagBtn = e.target.closest("[data-add-tag]") if e.target.closest else None
            if addTagBtn:
                e.stopPropagation()
                playCabinetSound(500, 0.1)
                const newTag = prompt("Enter a new tag:")
                if newTag and newTag.trim():
                    const trimmed = newTag.trim().substring(0, 30)
                    const id = addTagBtn.getAttribute("data-add-tag")
                    const f = findFileRecursive(D(), id)
                    if f:
                        f.tags = f.tags or []
                        if not f.tags.includes(trimmed):
                            f.tags.push(trimmed)
                        saveDrawer()
                        renderDrawer()
                return
            addFolderTagBtn = e.target.closest("[data-add-folder-tag]") if e.target.closest else None
            if addFolderTagBtn:
                e.stopPropagation()
                playCabinetSound(500, 0.1)
                const newTag = prompt("Enter a new tag for this folder:")
                if newTag and newTag.trim():
                    cabinetAddFolderTag(addFolderTagBtn.getAttribute("data-add-folder-tag"), newTag.trim().substring(0, 30))
                return
            # Connector: add real files inside (uploads go straight into it)!
            connAdd = e.target.closest("[data-connector-add]") if e.target.closest else None
            if connAdd:
                e.stopPropagation()
                playCabinetSound(500, 0.1)
                const targetId = connAdd.getAttribute("data-connector-add")
                const picker = document.createElement("input")
                picker.type = "file"
                picker.multiple = True
                def _cbkc5d_172():
                    def _cbkc5d_173():
                        pass
                    cabinetAddFilesToFolder(targetId, picker.files).catch(_cbkc5d_173)
                picker.onchange = _cbkc5d_172
                try:
                    picker.click()
                except Exception as err:
                    pass
                return
            # Connector links: open location, bring inside, or unlink!
            linkOpen = e.target.closest("[data-link-open]") if e.target.closest else None
            if linkOpen:
                e.stopPropagation()
                const parts = (linkOpen.getAttribute("data-link-open") or "").split(":")
                const fileId = parts.slice(1).join(":")
                const target = findFileRecursive(D(), fileId)
                if not target:
                    return
                if isImageFile(target.type, target.name) and target.dataUrl:
                    playCabinetSound(750, 0.1)
                    openLightbox(fileId)
                    return
                playCabinetSound(600, 0.08)
                cabinetJumpToFile(fileId)
                return
            # Linked folders open right where they live!
            linkOpenFolder = e.target.closest("[data-link-open-folder]") if e.target.closest else None
            if linkOpenFolder:
                e.stopPropagation()
                const parts = (linkOpenFolder.getAttribute("data-link-open-folder") or "").split(":")
                const linkId = parts.slice(1).join(":")
                const card = linkOpenFolder.closest("[data-folder-card]") if linkOpenFolder.closest else None
                const host = findFolderById(D(), card.getAttribute("data-folder-card")) if card else None
                def _cbkc5d_174(x):
                    return x.id == linkId
                const link = (host.links or []).find(_cbkc5d_174) if host else None
                if (not link) or (not link.folderId):
                    return
                const path = findPathToFolder(D(), link.folderId, [])
                if not path:
                    return
                playCabinetSound(600, 0.08)
                currentTagFilter = ""
                const tagFilterEl = document.getElementById("tag-filter")
                if tagFilterEl:
                    tagFilterEl.value = ""
                currentFolderPath = path
                saveDrawer()
                renderDrawer()
                return
            linkInside = e.target.closest("[data-link-inside]") if e.target.closest else None
            if linkInside:
                e.stopPropagation()
                const parts = (linkInside.getAttribute("data-link-inside") or "").split(":")
                const connectorId = parts[0]
                const linkId = parts.slice(1).join(":")
                playCabinetSound(650, 0.12)
                cabinetBringLinkInside(connectorId, linkId)
                return
            linkUnlink = e.target.closest("[data-link-unlink]") if e.target.closest else None
            if linkUnlink:
                e.stopPropagation()
                const parts = (linkUnlink.getAttribute("data-link-unlink") or "").split(":")
                const connectorId = parts[0]
                const linkId = parts.slice(1).join(":")
                playCabinetSound(350, 0.08)
                cabinetUnlinkFile(connectorId, linkId)
                return
            folderPreview = e.target.closest("[data-folder]") if e.target.closest else None
            if folderPreview:
                playCabinetSound(750, 0.1)
                cabinetNavigateFolder(folderPreview.getAttribute("data-folder"))
                return
            pv = e.target.closest("[data-preview]") if e.target.closest else None
            if pv:
                playCabinetSound(750, 0.1)
                openLightbox(pv.getAttribute("data-preview"))
        grid.addEventListener("click", _cbkc5d_171)
        def _cbkc5d_175(e):
            if e.target.closest and e.target.closest("button"):
                e.preventDefault()
            # Remember which mouse button started a potential drag (2/1 = reorder)!
            # A fresh mouse press also clears stale touch-reorder state!
            try:
                touchReorderArmed = False
                if (not e.buttons) or (e.buttons == 1):
                    touchReorderId = None
                    touchReorderTarget = None
                    if (not cabinetDragFileId) and (not cabinetDragFolderId):
                        cabinetReorderMode = False
                const card = (e.target.closest("[data-file-card]") or e.target.closest("[data-folder-card]")) if e.target.closest else None
                cabinetDragButton = e.button if (card and ((typeof(e.button)) == "number")) else 0
                if card and (e.button == 1):
                    e.preventDefault()
            except Exception as err:
                cabinetDragButton = 0
        grid.addEventListener("mousedown", _cbkc5d_175)
        # No context menu on cards: right-drag means reorder, not a menu!
        def _cbkc5d_176(e):
            try:
                if e.target.closest and (e.target.closest("[data-file-card]") or e.target.closest("[data-folder-card]")):
                    e.preventDefault()
            except Exception as err:
                pass
        grid.addEventListener("contextmenu", _cbkc5d_176)
        # RGB sliders live-update the Branch swatch + hex readout!
        def _cbkc5d_177(e):
            try:
                const slider = e.target.closest("[data-branch-r], [data-branch-g], [data-branch-b]") if e.target.closest else None
                if not slider:
                    return
                const panel = slider.closest("[data-branch-panel]") if slider.closest else None
                if not panel:
                    return
                const valEl = panel.querySelector("[data-branch-rv]") if slider.hasAttribute("data-branch-r") else (panel.querySelector("[data-branch-gv]") if slider.hasAttribute("data-branch-g") else panel.querySelector("[data-branch-bv]"))
                if valEl:
                    valEl.textContent = slider.value
                branchPanelHex(panel)
            except Exception as err:
                pass
        grid.addEventListener("input", _cbkc5d_177)
        # Two-finger touch drag on a file card reorders too!
        def _cbkc5d_178(e):
            try:
                if e.touches and (e.touches.length >= 2):
                    const card = e.target.closest("[data-file-card]") if e.target.closest else None
                    if card and (not touchReorderId):
                        touchReorderId = card.getAttribute("data-file-card")
                        touchReorderArmed = True
                        cabinetReorderMode = True
                        e.preventDefault()
            except Exception as err:
                pass
        grid.addEventListener("touchstart", _cbkc5d_178, {"passive": False})
        def _cbkc5d_179(e):
            if not touchReorderId:
                return
            try:
                e.preventDefault()
            except Exception as err:
                pass
            el = None
            try:
                const t = e.touches and e.touches[0]
                if t and ((typeof(document.elementFromPoint)) == "function"):
                    el = document.elementFromPoint(t.clientX, t.clientY)
            except Exception as err:
                pass
            def _cbkc5d_180(x):
                x.classList.remove("drop-reorder")
            document.querySelectorAll(".file-card.drop-reorder").forEach(_cbkc5d_180)
            touchReorderTarget = None
            card = el.closest("[data-file-card]") if (el and el.closest) else None
            if card and (card.getAttribute("data-file-card") != touchReorderId):
                card.classList.add("drop-reorder")
                touchReorderTarget = card.getAttribute("data-file-card")
        grid.addEventListener("touchmove", _cbkc5d_179, {"passive": False})
        def _cbkc5d_181(e):
            if not touchReorderId:
                return
            try:
                if e.touches and (e.touches.length == 0):
                    if touchReorderTarget:
                        playCabinetSound(650, 0.12)
                        cabinetReorderFile(touchReorderId, touchReorderTarget)
                    touchReorderId = None
                    touchReorderTarget = None
                    touchReorderArmed = False
                    cabinetReorderMode = False
                    def _cbkc5d_182(x):
                        x.classList.remove("drop-reorder")
                    document.querySelectorAll(".file-card.drop-reorder").forEach(_cbkc5d_182)
            except Exception as err:
                pass
        grid.addEventListener("touchend", _cbkc5d_181)
        # Double-click a file name to rename it!
        def _cbkc5d_183(e):
            nameEl = e.target.closest("[data-rename-file]") if e.target.closest else None
            if nameEl:
                e.preventDefault()
                e.stopPropagation()
                const id = nameEl.getAttribute("data-rename-file")
                const f = findFileRecursive(D(), id)
                if not f:
                    return
                playCabinetSound(500, 0.1)
                const val = prompt("Rename file:", f.name)
                if val is not null:
                    cabinetRenameFile(id, val)
                return
            # Double-click a folder name to rename it!
            folderNameEl = e.target.closest("[data-rename-folder]") if e.target.closest else None
            if folderNameEl:
                e.preventDefault()
                e.stopPropagation()
                const id = folderNameEl.getAttribute("data-rename-folder")
                const target = findFolderById(D(), id)
                if not target:
                    return
                playCabinetSound(500, 0.1)
                const val = prompt("Rename folder:", target.name)
                if val is not null:
                    cabinetRenameFolder(id, val)
        grid.addEventListener("dblclick", _cbkc5d_183)
        # ---- Drag and drop: files, folders, merge, reorder, links! ----
        def clearFolderHighlights():
            def _cbkc5d_184(el):
                el.classList.remove("drag-over-folder")
                el.classList.remove("drag-over-node")
                el.classList.remove("drag-over-connector")
                el.classList.remove("drag-over-branch")
                el.classList.remove("drag-over-merge")
            document.querySelectorAll(".folder-card.drag-over-folder").forEach(_cbkc5d_184)
        def clearMergeHighlights():
            def _cbkc5d_185(el):
                el.classList.remove("drop-merge")
                el.classList.remove("drop-reorder")
            document.querySelectorAll(".file-card.drop-merge, .file-card.drop-reorder").forEach(_cbkc5d_185)
        # Ground-up hover targeting: coordinates first, event target second!
        # Matches the drop handler exactly, so highlight always equals action!
        def hoverTargetEl(e):
            try:
                if (((typeof(document.elementFromPoint)) == "function") and (e.clientX != undefined)) and (e.clientY != undefined):
                    const el = document.elementFromPoint(e.clientX, e.clientY)
                    if el and el.closest:
                        const t = el.closest("[data-folder-card], [data-file-card]")
                        if t:
                            return t
                if e.target and e.target.closest:
                    const t = e.target.closest("[data-folder-card], [data-file-card]")
                    if t:
                        return t
            except Exception as err:
                pass
            return None
        def dragTypes(e):
            out = {"file": not (not cabinetDragFileId), "folder": not (not cabinetDragFolderId), "os": False, "reorder": cabinetReorderMode}
            try:
                const types = e.dataTransfer.types if e.dataTransfer else []
                cfor let i = 0; i < types.length; i += 1:
                    if types[i] == "text/cabinet-file-id":
                        out.file = True
                    if types[i] == "text/cabinet-folder-id":
                        out.folder = True
                    if types[i] == "Files":
                        out.os = True
                if not types.length:
                    out.file = out.file or (not (not cabinetDragFileId))
                    out.folder = out.folder or (not (not cabinetDragFolderId))
            except Exception as err:
                pass
            return out
        def _cbkc5d_186(e):
            # Never start drags from form controls (sliders, inputs)!
            if e.target.closest and e.target.closest("input, select, textarea"):
                return
            disarmPickInside()
            fileCard = e.target.closest("[data-file-card]") if e.target.closest else None
            if fileCard:
                cabinetDragFileId = fileCard.getAttribute("data-file-card")
                cabinetDragFolderId = None
                cabinetReorderMode = ((cabinetDragButton == 2) or (cabinetDragButton == 1)) or touchReorderArmed
                try:
                    e.dataTransfer.setData("text/cabinet-file-id", cabinetDragFileId)
                    e.dataTransfer.effectAllowed = "move"
                except Exception as err:
                    pass
                return
            # Folders drag too: drop onto folders or breadcrumb paths!
            folderCard = e.target.closest("[data-folder-card]") if e.target.closest else None
            if folderCard:
                cabinetDragFolderId = folderCard.getAttribute("data-folder-card")
                cabinetDragFileId = None
                cabinetReorderMode = False
                try:
                    e.dataTransfer.setData("text/cabinet-folder-id", cabinetDragFolderId)
                    e.dataTransfer.effectAllowed = "move"
                except Exception as err:
                    pass
        grid.addEventListener("dragstart", _cbkc5d_186)
        def _cbkc5d_187(e):
            hovered = hoverTargetEl(e)
            dt = dragTypes(e)
            # File-on-file: reorder highlight in reorder mode, merge highlight otherwise!
            mergeCard = hovered.closest("[data-file-card]") if (hovered and hovered.closest) else None
            if (mergeCard and cabinetDragFileId) and (mergeCard.getAttribute("data-file-card") != cabinetDragFileId):
                e.preventDefault()
                e.stopPropagation()
                try:
                    e.dataTransfer.dropEffect = "move"
                except Exception as err:
                    pass
                mergeCard.classList.add("drop-reorder" if dt.reorder else "drop-merge")
                return
            folderCard = hovered.closest("[data-folder-card]") if (hovered and hovered.closest) else None
            if folderCard:
                const hasFileId = dt.file
                const hasFolderId = dt.folder
                const hasOsFiles = dt.os
                if ((hasFileId or hasFolderId) or hasOsFiles) or ((e.dataTransfer and e.dataTransfer.types) and (e.dataTransfer.types.length == 0)):
                    const fid = folderCard.getAttribute("data-folder-card")
                    let kind = ""
                    try:
                        const t = findFolderById(D(), fid)
                        kind = t and t.kind
                    except Exception as err:
                        pass
                    # Invalid folder drops (self, own child, or folders into linkers)!
                    if hasFolderId and (not hasFileId):
                        const draggedId = cabinetDragFolderId
                        let dragged = None
                        try:
                            dragged = findFolderById(D(), draggedId) if draggedId else None
                        except Exception as err:
                            pass
                        if (((not draggedId) or (fid == draggedId)) or (kind == "linker")) or (dragged and folderContainsFolder(dragged, fid)):
                            return
                    e.preventDefault()
                    # Cursor tells the truth: link for app files on linkers!
                    const linking = (((kind == "linker") and hasFileId) and (not hasOsFiles)) and (not hasFolderId)
                    try:
                        e.dataTransfer.dropEffect = "link" if linking else ("copy" if ((hasOsFiles and (not hasFileId)) and (not hasFolderId)) else "move")
                    except Exception as err:
                        pass
                    # Outline matches the folder type so nothing looks weird!
                    folderCard.classList.add("drag-over-folder")
                    if kind == "node":
                        folderCard.classList.add("drag-over-node")
                    if (kind == "connector") or (kind == "linker"):
                        folderCard.classList.add("drag-over-connector")
                    if kind == "branch":
                        folderCard.classList.add("drag-over-branch")
                    if kind == "merge":
                        folderCard.classList.add("drag-over-merge")
        grid.addEventListener("dragover", _cbkc5d_187)
        def _cbkc5d_188(e):
            folderCard = e.target.closest("[data-folder-card]") if e.target.closest else None
            if folderCard:
                folderCard.classList.remove("drag-over-folder")
                folderCard.classList.remove("drag-over-node")
                folderCard.classList.remove("drag-over-connector")
                folderCard.classList.remove("drag-over-branch")
                folderCard.classList.remove("drag-over-merge")
            mergeCard = e.target.closest("[data-file-card]") if e.target.closest else None
            if mergeCard:
                mergeCard.classList.remove("drop-merge")
                mergeCard.classList.remove("drop-reorder")
        grid.addEventListener("dragleave", _cbkc5d_188)
        def _cbkc5d_189(e):
            # Ground-up targeting: coordinates first (never lies), event target second!
            # The add-inside overlay is absolute, so layout never shifts mid-drag!
            def elAtPoint():
                try:
                    if (((typeof(document.elementFromPoint)) == "function") and (e.clientX != undefined)) and (e.clientY != undefined):
                        const el = document.elementFromPoint(e.clientX, e.clientY)
                        if el:
                            return el
                except Exception as err:
                    pass
                return None
            def dropTargetEl():
                try:
                    const pointed = elAtPoint()
                    if pointed and pointed.closest:
                        const t = pointed.closest("[data-folder-card], [data-file-card]")
                        if t:
                            return t
                    if e.target and e.target.closest:
                        const t = e.target.closest("[data-folder-card], [data-file-card]")
                        if t:
                            return t
                except Exception as err:
                    pass
                return None
            def dropFileId():
                if cabinetDragFileId:
                    return cabinetDragFileId
                try:
                    return e.dataTransfer.getData("text/cabinet-file-id") or None
                except Exception as err:
                    return None
            def dropFolderId():
                if cabinetDragFolderId:
                    return cabinetDragFolderId
                try:
                    return e.dataTransfer.getData("text/cabinet-folder-id") or None
                except Exception as err:
                    return None
            def dropOsFiles():
                return e.dataTransfer.files if ((e.dataTransfer and e.dataTransfer.files) and e.dataTransfer.files.length) else None
            try:
                const hit = dropTargetEl()
                const reorderMode = cabinetReorderMode
                const folderCard = hit.closest("[data-folder-card]") if (hit and hit.closest) else None
                if folderCard:
                    # OS files dropped onto any folder card go straight inside it!
                    # (Linkers land them in the parent and link them instead!)
                    const osFiles = dropOsFiles()
                    const fileId = dropFileId()
                    const dragFolderId = dropFolderId()
                    const folderId = folderCard.getAttribute("data-folder-card")
                    const target = findFolderById(D(), folderId)
                    if ((not fileId) and (not dragFolderId)) and osFiles:
                        e.preventDefault()
                        e.stopPropagation()
                        clearFolderHighlights()
                        playCabinetSound(650, 0.12)
                        def _cbkc5d_190():
                            pass
                        cabinetAddFilesToFolder(folderId, osFiles).catch(_cbkc5d_190)
                        return
                    if fileId:
                        e.preventDefault()
                        e.stopPropagation()
                        clearFolderHighlights()
                        # Linkers can only link: everything else swallows the file!
                        if target and (target.kind == "linker"):
                            if cabinetLinkFileToConnector(fileId, folderId):
                                playCabinetSound(650, 0.12)
                        elif cabinetMoveFileToFolder(fileId, folderId):
                            playCabinetSound(650, 0.12)
                        return
                    # Dragged folders move inside, but never into a link-only Linker!
                    # Branches + Nodes dropped on a Merge get absorbed instead!
                    if dragFolderId:
                        e.preventDefault()
                        e.stopPropagation()
                        clearFolderHighlights()
                        if target and (target.kind == "linker"):
                            return
                        if target and (target.kind == "merge"):
                            const dragged = findFolderById(D(), dragFolderId)
                            if dragged and ((dragged.kind == "branch") or (dragged.kind == "node")):
                                if cabinetMergeInto(folderId, dragFolderId):
                                    playCabinetSound(650, 0.12)
                                return
                        if cabinetMoveFolderToFolder(dragFolderId, folderId):
                            playCabinetSound(650, 0.12)
                        return
                # File dropped onto another file: reorder in reorder mode, else group!
                const mergeHit = hit.closest("[data-file-card]") if (hit and hit.closest) else None
                if mergeHit:
                    const targetFileId = mergeHit.getAttribute("data-file-card")
                    const sourceFileId = dropFileId()
                    if (sourceFileId and targetFileId) and (sourceFileId != targetFileId):
                        e.preventDefault()
                        e.stopPropagation()
                        if reorderMode:
                            if cabinetReorderFile(sourceFileId, targetFileId):
                                playCabinetSound(650, 0.12)
                            return
                        playCabinetSound(550, 0.1)
                        const targetEntry = findFileRecursive(D(), targetFileId)
                        const suggested = (targetEntry.name.replace(regex("\\.[a-z0-9]{1,8}$", "i"), "") + " Folder") if targetEntry else "New Folder"
                        const name = prompt("Folder name for these 2 files:", suggested)
                        if name is not null:
                            if cabinetGroupFilesIntoFolder(sourceFileId, targetFileId, name):
                                playCabinetSound(650, 0.12)
                        return
            finally:
                cabinetDragFileId = None
                cabinetDragFolderId = None
                cabinetReorderMode = False
                touchReorderArmed = False
            clearFolderHighlights()
            clearMergeHighlights()
        grid.addEventListener("drop", _cbkc5d_189)
        def _cbkc5d_191():
            cabinetDragFileId = None
            cabinetDragFolderId = None
            cabinetReorderMode = False
            touchReorderArmed = False
            clearFolderHighlights()
            clearMergeHighlights()
        grid.addEventListener("dragend", _cbkc5d_191)
        # Safety net: only clears tracking vars, highlights die with renders!
        def _cbkc5d_192():
            cabinetDragFileId = None
            cabinetDragFolderId = None
            cabinetReorderMode = False
            touchReorderArmed = False
            try:
                clearFolderHighlights()
            except Exception as err:
                pass
            try:
                clearMergeHighlights()
            except Exception as err:
                pass
        document.addEventListener("drop", _cbkc5d_192)
    if zone:
        def _cbkc5d_193(t):
            def _cbkc5d_194(e):
                e.preventDefault()
                zone.classList.add("drag-over")
            zone.addEventListener(t, _cbkc5d_194)
        ["dragenter", "dragover"].forEach(_cbkc5d_193)
        def _cbkc5d_195(t):
            def _cbkc5d_196(e):
                e.preventDefault()
                zone.classList.remove("drag-over")
            zone.addEventListener(t, _cbkc5d_196)
        ["dragleave", "drop"].forEach(_cbkc5d_195)
        def _cbkc5d_197(e):
            if (e.dataTransfer and e.dataTransfer.files) and e.dataTransfer.files.length:
                def _cbkc5d_198():
                    pass
                cabinetAddFiles(e.dataTransfer.files).catch(_cbkc5d_198)
        zone.addEventListener("drop", _cbkc5d_197)
    closeBtn = byId("lightbox-close-btn")
    if closeBtn:
        def _cbkc5d_199():
            playCabinetSound(450, 0.08)
            closeLightbox()
        closeBtn.addEventListener("click", _cbkc5d_199)
    dlBtn = byId("lightbox-download-btn")
    if dlBtn:
        def _cbkc5d_200():
            playCabinetSound(700, 0.08)
            if lightboxFileId:
                cabinetDownloadFile(lightboxFileId)
        dlBtn.addEventListener("click", _cbkc5d_200)
    if overlay:
        def _cbkc5d_201(e):
            if e.target == overlay:
                closeLightbox()
        overlay.addEventListener("click", _cbkc5d_201)
    def _cbkc5d_202(e):
        if e.key == "Escape":
            closeLightbox()
    document.addEventListener("keydown", _cbkc5d_202)
    toggle = byId("toggle-zone")
    if toggle:
        def _cbkc5d_203():
            sb = byId("sidebar")
            if sb:
                sb.classList.toggle("collapsed")
        toggle.addEventListener("click", _cbkc5d_203)
    breadcrumb = byId("folder-breadcrumb")
    if breadcrumb:
        def _cbkc5d_204(e):
            item = e.target.closest(".breadcrumb-item") if e.target.closest else None
            if item:
                playCabinetSound(600, 0.08)
                const pathStr = item.getAttribute("data-path")
                if pathStr == "":
                    currentFolderPath = []
                else:
                    currentFolderPath = JSON.parse(pathStr)
                renderDrawer()
        breadcrumb.addEventListener("click", _cbkc5d_204)
        # ---- Drag files onto breadcrumb path titles to move them there! ----
        def _cbkc5d_205(e):
            item = e.target.closest(".breadcrumb-item") if e.target.closest else None
            if item:
                let hasFileId = not (not cabinetDragFileId)
                let hasFolderId = not (not cabinetDragFolderId)
                try:
                    const types = e.dataTransfer.types if e.dataTransfer else []
                    cfor let i = 0; i < types.length; i += 1:
                        if types[i] == "text/cabinet-file-id":
                            hasFileId = True
                        if types[i] == "text/cabinet-folder-id":
                            hasFolderId = True
                except Exception as err:
                    pass
                if (hasFileId or hasFolderId) or ((e.dataTransfer and e.dataTransfer.types) and (e.dataTransfer.types.length == 0)):
                    e.preventDefault()
                    e.stopPropagation()
                    e.dataTransfer.dropEffect = "move"
                    item.classList.add("drag-over-path")
        breadcrumb.addEventListener("dragover", _cbkc5d_205)
        def _cbkc5d_206(e):
            item = e.target.closest(".breadcrumb-item") if e.target.closest else None
            if item:
                item.classList.remove("drag-over-path")
        breadcrumb.addEventListener("dragleave", _cbkc5d_206)
        def _cbkc5d_207(e):
            item = e.target.closest(".breadcrumb-item") if e.target.closest else None
            if item:
                let fileId = cabinetDragFileId
                if not fileId:
                    try:
                        fileId = e.dataTransfer.getData("text/cabinet-file-id")
                    except Exception as err:
                        pass
                let folderDragId = cabinetDragFolderId
                if not folderDragId:
                    try:
                        folderDragId = e.dataTransfer.getData("text/cabinet-folder-id")
                    except Exception as err:
                        pass
                const pathStr = item.getAttribute("data-path")
                let targetPath = []
                if pathStr and (pathStr != ""):
                    try:
                        targetPath = JSON.parse(pathStr)
                    except Exception as err:
                        targetPath = []
                if fileId:
                    e.preventDefault()
                    e.stopPropagation()
                    item.classList.remove("drag-over-path")
                    if cabinetMoveFileToPath(fileId, targetPath):
                        playCabinetSound(650, 0.12)
                    return
                # Dragged folders move to the path too (cycles rejected inside)!
                if folderDragId:
                    e.preventDefault()
                    e.stopPropagation()
                    item.classList.remove("drag-over-path")
                    if cabinetMoveFolderToPath(folderDragId, targetPath):
                        playCabinetSound(650, 0.12)
                    return
            def _cbkc5d_208(el):
                el.classList.remove("drag-over-path")
            breadcrumb.querySelectorAll(".drag-over-path").forEach(_cbkc5d_208)
        breadcrumb.addEventListener("drop", _cbkc5d_207)
document.addEventListener("DOMContentLoaded", initCabinet)
def _cbkc5d_209():
    # Hooks for live collaboration (collab-cabinet.js)!
    return D()
def _cbkc5d_210():
    return activeDrawerId
def _cbkc5d_211():
    return currentFolderPath.slice()
def _cbkc5d_212(p):
    currentFolderPath = p.slice()
    if currentFolderPath.length and (not getCurrentFolder()):
        currentFolderPath = []
    renderDrawer()
def _cbkc5d_213(name, files, folders, comments):
    d = D()
    d.name = name
    d.files = files
    d.folders = folders
    if comments and comments.length:
        d.comments = comments
    else:
        del d.comments
    if currentFolderPath.length and (not getCurrentFolder()):
        currentFolderPath = []
    renderDrawer()
    saveDrawer()
def _cbkc5d_214(name):
    d = {"id": uid(), "name": name or "Shared Drawer", "files": [], "folders": []}
    drawers.push(d)
    activeDrawerId = d.id
    currentFolderPath = []
    currentTagFilter = ""
    openDetailIds = {}
    saveDrawer()
    renderDrawer()
    return d.id
def _cbkc5d_215(id):
    def _cbkc5d_216(x):
        return x.id == id
    if not drawers.some(_cbkc5d_216):
        return False
    activeDrawerId = id
    currentFolderPath = []
    currentTagFilter = ""
    openDetailIds = {}
    saveDrawer()
    renderDrawer()
    return True
def _cbkc5d_217(id):
    def _cbkc5d_218(x):
        return x.id == id
    return drawers.some(_cbkc5d_218)
def _cbkc5d_219(id):
    def _cbkc5d_220(x):
        return x.id != id
    drawers = drawers.filter(_cbkc5d_220)
def _cbkc5d_221():
    cur = getCurrentFolder() or D()
    return (cur.files or []).slice()
def _cbkc5d_222():
    return D().name
def _cbkc5d_223():
    def _cbkc5d_224(d):
        return {"id": d.id, "name": d.name, "files": d.files.slice()}
    return drawers.map(_cbkc5d_224)
def _cbkc5d_225():
    return activeDrawerId
def _cbkc5d_226(name):
    return cabinetCreateFolder(name or "New Branch", "branch")
def _cbkc5d_227():
    return cabinetViewMode
def _cbkc5d_228():
    return {"overflow": lastPersistOverflow, "localBytes": stateDataBytes(drawers), "localSavedAt": localSavedAt}
def _cbkc5d_229():
    try:
        if idbSaveTimer:
            clearTimeout(idbSaveTimer)
            idbSaveTimer = None
        return idbSetState({"drawers": drawers, "activeId": activeDrawerId, "savedAt": Date.now()})
    except Exception as e:
        return Promise.reject(e)
window.RadiiCabinet = {"_collab": {"drawer": _cbkc5d_209, "id": _cbkc5d_210, "path": _cbkc5d_211, "goPath": _cbkc5d_212, "set": _cbkc5d_213, "fresh": _cbkc5d_214, "switchTo": _cbkc5d_215, "has": _cbkc5d_217, "remove": _cbkc5d_219}, "init": initCabinet, "render": renderDrawer, "files": _cbkc5d_221, "name": _cbkc5d_222, "addFiles": cabinetAddFiles, "removeFile": cabinetRemoveFile, "renameFile": cabinetRenameFile, "renameFolder": cabinetRenameFolder, "rename": cabinetRename, "fresh": cabinetFreshDrawer, "newDrawer": cabinetNewDrawer, "switchDrawer": cabinetSwitchDrawer, "deleteDrawer": cabinetDeleteDrawer, "drawers": _cbkc5d_223, "activeId": _cbkc5d_225, "serialize": cabinetSerializeDrawer, "parse": cabinetParseDrawer, "exportDrawer": cabinetExportDrawer, "exportZip": cabinetExportZip, "importDrawer": cabinetImportDrawer, "downloadFile": cabinetDownloadFile, "downloadFolder": cabinetDownloadFolder, "lightbox": openLightbox, "sound": playCabinetSound, "fmtSize": fmtSize, "createFolder": cabinetCreateFolder, "createBranch": _cbkc5d_226, "branchClone": cabinetBranchClone, "setBranchColor": cabinetSetBranchColor, "renameFolder": cabinetRenameFolder, "createNode": cabinetCreateNode, "createConnector": cabinetCreateConnector, "linkFileToConnector": cabinetLinkFileToConnector, "linkFolder": cabinetLinkFolder, "mergeInto": cabinetMergeInto, "armPickMerge": armPickMerge, "unlinkFile": cabinetUnlinkFile, "bringLinkInside": cabinetBringLinkInside, "jumpToFile": cabinetJumpToFile, "addFilesToFolder": cabinetAddFilesToFolder, "removeFolder": cabinetRemoveFolder, "duplicateFolder": cabinetDuplicateFolder, "setFolderNote": cabinetSetFolderNote, "toggleFolderPower": cabinetToggleFolderPower, "exportFolder": cabinetExportFolder, "addFolderTag": cabinetAddFolderTag, "removeFolderTag": cabinetRemoveFolderTag, "moveFileToFolder": cabinetMoveFileToFolder, "moveFileToPath": cabinetMoveFileToPath, "reorderFile": cabinetReorderFile, "armPickInside": armPickInside, "armPickLink": armPickLink, "disarmPickInside": disarmPickInside, "viewMode": _cbkc5d_227, "setViewMode": setCabinetViewMode, "moveFolderToFolder": cabinetMoveFolderToFolder, "moveFolderToPath": cabinetMoveFolderToPath, "groupFilesIntoFolder": cabinetGroupFilesIntoFolder, "navigateFolder": cabinetNavigateFolder, "currentFolder": getCurrentFolder, "storageInfo": _cbkc5d_228, "flushStorage": _cbkc5d_229}
