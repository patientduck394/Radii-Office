# radix: js
# =====================================================================
# Radii Collab adapter for Vida! Every CLIP is its own synced unit (plus
# the video settings, the track list and the stacking order), so two
# people moving different clips never collide! Everyone sees the other
# playheads and which clip each person has picked. Media files travel
# on request, straight from whoever has them. A "view link" joins
# without being able to change anything!
# =====================================================================
def _cbrm57_1():
    js("'use strict'")
    V = window.Vida
    APP = window.VidaApp
    if ((not window.RadiiCollab) or (not V)) or (not APP):
        return
    RC = window.RadiiCollab
    $ = lambda id: document.getElementById(id)
    root = document.documentElement.style
    root.setProperty("--rc-a", "#67e8f9")
    root.setProperty("--rc-b", "#22d3ee")
    root.setProperty("--rc-rim", "#a5f3fc")
    root.setProperty("--rc-glow", "rgba(34, 211, 238, 0.45)")
    clone = lambda o: JSON.parse(JSON.stringify(o))
    MAX_SHARE = (50 * 1024) * 1024
    # a media file bigger than this is not sent live
    # ---------- What is synced ----------
    @arrow
    def _cbrm57_2():
        s = new Set()
        @arrow
        def _cbrm57_3(c):
            if c.asset:
                s.add(c.asset)
        V.proj.clips.forEach(_cbrm57_3)
        return s
    usedAssets = _cbrm57_2
    def snapshot():
        P = V.proj
        out = {"meta": {"name": P.name, "w": P.w, "h": P.h, "fps": P.fps, "bg": P.bg}, "tracks": P.tracks, "corder": P.clips.map(lambda c: c.id)}
        @arrow
        def _cbrm57_4(c):
            out["c:" + c.id] = c
        P.clips.forEach(_cbrm57_4)
        @arrow
        def _cbrm57_5(id):
            a = V.assets[id]
            if a:
                out["a:" + id] = {"id": a.id, "name": a.name, "type": a.type, "w": a.w, "h": a.h, "dur": a.dur, "size": a.blob.size if a.blob else 0}
        usedAssets().forEach(_cbrm57_5)
        return out
    def insertMissing(out, list, exists):
        added = False
        @arrow
        def _cbrm57_6(id, i):
            if (out.indexOf(id) != (-1)) or (not exists(id)):
                return
            at = 0
            cfor let k = i - 1; k >= 0; k -= 1:
                const p = out.indexOf(list[k])
                if p != (-1):
                    at = p + 1
                    break
            out.splice(at, 0, id)
            added = True
        (list or []).forEach(_cbrm57_6)
        return added
    lastRemote = None
    # the project as the room last had it (a viewer snaps back to this)
    pointerDown = False
    @arrow
    def _cbrm57_7():
        pointerDown = True
    document.addEventListener("pointerdown", _cbrm57_7, True)
    @arrow
    def _cbrm57_8():
        pointerDown = False
    document.addEventListener("pointerup", _cbrm57_8, True)
    @arrow
    def _cbrm57_9():
        pointerDown = False
    document.addEventListener("pointercancel", _cbrm57_9, True)
    @arrow
    def _cbrm57_10():
        n = document.querySelector("#tracks .clip.sel")
        return n.dataset.id if n else None
    selId = _cbrm57_10
    def apply(changed, full, lost):
        lost = lost or {}
        again = []
        P = V.proj
        meta = RC.unit("meta") or {}
        tracks = RC.unit("tracks") or P.tracks
        exists = lambda id: RC.unit("c:" + id) != None
        order = (RC.unit("corder") or []).filter(exists)
        a = insertMissing(order, lost.corder, exists)
        b = False if full else insertMissing(order, P.clips.map(lambda c: c.id), exists)
        if a or b:
            again.push("corder")
        # the clip you are dragging right now keeps YOUR version until you let go
        busy = selId() if (pointerDown and (not RC.isViewer())) else None
        byId = {}
        @arrow
        def _cbrm57_11(c):
            byId[c.id] = c
        P.clips.forEach(_cbrm57_11)
        @arrow
        def _cbrm57_12(id):
            k = "c:" + id
            if (busy == id) and byId[id]:
                if k in changed:
                    again.push(k)
                return byId[id]
            if byId[id] and ((k in changed) or full):
                return clone(RC.unit(k))
            return byId[id] or clone(RC.unit(k))
        clips = order.map(_cbrm57_12)
        V.proj = Object.assign({}, P, {"name": meta.name if (meta.name != None) else P.name, "w": meta.w or P.w, "h": meta.h or P.h, "fps": meta.fps or P.fps, "bg": meta.bg or P.bg, "tracks": clone(tracks), "clips": clips})
        lastRemote = JSON.stringify(V.proj)
        t = $("title")
        if t and (document.activeElement != t):
            t.value = V.proj.name
        try:
            V.snap()
            V.onChange("collab")
        except Exception as e:
            console.error(e)
        wantAssets()
        drawSoon()
        return again
    # ---------- Media files: asked for, then sent by whoever has them ----------
    asked = {}
    # asset id -> when we last asked
    gotFrom = {}
    # asset id -> true once somebody sent it
    def wantAssets():
        @arrow
        def _cbrm57_13(k):
            id = k.slice(2)
            if V.assets[id] or gotFrom[id]:
                return
            if not usedAssets().has(id):
                return
            if (Date.now() - (asked[id] or 0)) < 12000:
                return
            asked[id] = Date.now()
            RC.sendApp({"k": "need", "id": id})
        RC.unitKeys("a:").forEach(_cbrm57_13)
    @arrow
    def _cbrm57_14():
        if RC.isLive():
            wantAssets()
    setInterval(_cbrm57_14, 6000)
    @arrow
    def _cbrm57_16(blob):
        @arrow
        def _cbrm57_17(ok, no):
            r = new FileReader()
            r.onload = lambda: ok(r.result)
            r.onerror = no
            r.readAsDataURL(blob)
        return new Promise(_cbrm57_17)
    readData = _cbrm57_16
    replied = {}
    def onApp(m, from_):
        if (not m) or ((typeof(m)) != "object"):
            return
        if m.k == "need":
            const a = V.assets[m.id]
            if (not a) or (not a.blob):
                return
            del replied[m.id]
            # everybody who has the file waits a random moment, and only the first one answers
            @arrow
            async def _cbrm57_18():
                if replied[m.id]:
                    return
                replied[m.id] = True
                if a.blob.size > MAX_SHARE:
                    RC.sendApp({"k": "big", "id": m.id, "name": a.name, "size": a.blob.size})
                    return
                try:
                    RC.sendApp({"k": "asset", "id": a.id, "name": a.name, "type": a.type, "w": a.w, "h": a.h, "dur": a.dur, "data": await readData(a.blob)})
                except Exception as e:
                    # could not read it
                    pass
            setTimeout(_cbrm57_18, 80 + (Math.random() * 700))
        elif m.k == "asset":
            replied[m.id] = True
            if (V.assets[m.id] or ((typeof(m.data)) != "string")) or (m.data.indexOf("data:") != 0):
                return
            try:
                const blob = V.fromData(m.data)
                const x = {"id": String(m.id), "name": String(m.name or "media").slice(0, 120), "type": m.type if ((m.type == "video") or (m.type == "audio")) else "image", "blob": blob, "url": URL.createObjectURL(blob), "w": (+m.w) or 0, "h": (+m.h) or 0, "dur": (+m.dur) or 0}
                V.assets[x.id] = x
                gotFrom[x.id] = True
                V.store.saveAsset(x)
                V.onChange("collab")
            except Exception as e:
                console.error(e)
        elif m.k == "big":
            replied[m.id] = True
            if not asked["big" + m.id]:
                asked["big" + m.id] = 1
                RC.toast(((String(m.name or "A media file") + " is too big to send live (") + Math.round(m.size / 1048576)) + " MB)! Ask for the file and import it here!")
    # ---------- Starting, joining, backups ----------
    BACKUP = "vida_collab_backup"
    def backup():
        try:
            localStorage.setItem(BACKUP, JSON.stringify(V.proj))
            return True
        except Exception as e:
            return False
    def hasBackup():
        try:
            return not (not localStorage.getItem(BACKUP))
        except Exception as e:
            return False
    def restore():
        try:
            const p = JSON.parse(localStorage.getItem(BACKUP) or "null")
            if (not p) or (not Array.isArray(p.clips)):
                return
            V.proj = p
            V.hist = []
            V.histI = -1
            V.snap()
            V.onChange("collab")
            $("title").value = p.name
            localStorage.removeItem(BACKUP)
        except Exception as e:
            # nothing to restore
            pass
    def begin(mode):
        if mode == "guest":
            V.proj = V.newProject()
            V.proj.tracks = []
            V.proj.clips = []
            V.hist = []
            V.histI = -1
            try:
                V.snap()
                V.onChange("collab")
            except Exception as e:
                # ignore
                pass
        drawSoon()
    # ---------- View only ----------
    style = document.createElement("style")
    style.textContent = [".rc-viewer #left,.rc-viewer #right{pointer-events:none;opacity:.62}", ".rc-viewer #undo,.rc-viewer #redo,.rc-viewer #settings,.rc-viewer #open,.rc-viewer #hub,.rc-viewer #split,.rc-viewer #dup,.rc-viewer #copy,.rc-viewer #cut,.rc-viewer #paste,.rc-viewer #del,.rc-viewer #addtrack,.rc-viewer #autokey{pointer-events:none;opacity:.4}", ".rc-viewer #title{pointer-events:none}", "#rc-vbadge{white-space:nowrap;flex:none;display:none;align-items:center;gap:6px;padding:4px 10px;border-radius:999px;font-size:12px;font-weight:700;color:#06222a;background:linear-gradient(180deg,#a5f3fc,#22d3ee);margin-left:6px}", ".rc-viewer #rc-vbadge{display:inline-flex}", "#tlinner .rc-vlayer{position:absolute;left:0;top:0;bottom:0;right:0;pointer-events:none;z-index:40}", ".rc-vph{position:absolute;top:0;bottom:0;width:0;transition:left .12s linear}", ".rc-vph::before{content:\"\";position:absolute;left:-1px;top:0;bottom:0;width:2px;background:currentColor;opacity:.85}", ".rc-vph .rc-flag{position:absolute;left:3px;top:2px;white-space:nowrap}", "#tracks .clip.rc-rsel{outline:2px solid var(--rcc,#ff8a1f);outline-offset:1px}"].join("\n")
    document.head.appendChild(style)
    badge = document.createElement("span")
    badge.id = "rc-vbadge"
    badge.textContent = "View only"
    reverting = False
    def setViewer(on):
        t = $("title")
        if t:
            t.readOnly = not (not on)
        if on:
            lastRemote = JSON.stringify(V.proj)
    # the clips are picked, not changed: a viewer can still look at everything and scrub the timeline
    tracksEl = $("tracks")
    @arrow
    def _cbrm57_19(e):
        if not RC.isViewer():
            return
        c = e.target.closest and e.target.closest(".clip")
        if not c:
            return
        e.stopPropagation()
        e.preventDefault()
        APP.select(c.dataset.id)
    tracksEl.addEventListener("pointerdown", _cbrm57_19, True)
    @arrow
    def _cbrm57_20(e):
        if RC.isViewer():
            e.stopPropagation()
            e.preventDefault()
    $("stagewrap").addEventListener("pointerdown", _cbrm57_20, True)
    @arrow
    def _cbrm57_21(e):
        if (not RC.isViewer()) or regex("^(INPUT|TEXTAREA|SELECT)$", "").test(e.target.tagName):
            return
        mod = e.ctrlKey or e.metaKey
        k = e.key.toLowerCase()
        if (((k == "delete") or (k == "backspace")) or (mod and ("zyxvdc".indexOf(k) >= 0))) or (k == "s"):
            e.stopPropagation()
            e.preventDefault()
    document.addEventListener("keydown", _cbrm57_21, True)
    # whatever still slips through is undone at once, so a viewer's copy always matches the room
    origAutosave = V.autosave
    viewToast = 0
    def _cbrm57_22():
        if ((RC.isViewer() and lastRemote) and (not reverting)) and (JSON.stringify(V.proj) != lastRemote):
            reverting = True
            try:
                V.proj = JSON.parse(lastRemote)
                V.onChange("collab")
            except Exception as e:
                # ignore
                pass
            reverting = False
            if (Date.now() - viewToast) > 3000:
                viewToast = Date.now()
                RC.toast("You are only viewing this video, so it cannot be changed!")
            return
        r = origAutosave.apply(this, arguments)
        if not reverting:
            RC.changed()
            RC.cursorMoved()
        return r
    V.autosave = _cbrm57_22
    # ---------- Presence: playheads and picked clips ----------
    @arrow
    def _cbrm57_23(t):
        t = Math.max(0, t or 0)
        m = Math.floor(t / 60)
        s = Math.floor(t % 60)
        return (m + ":") + String(s).padStart(2, "0")
    fmt = _cbrm57_23
    @arrow
    def _cbrm57_24(id):
        c = V.proj.clips.find(lambda x: x.id == id)
        return (String((c.text and c.text.text) or "Text").split("\n")[0].slice(0, 24) if (c.type == "text") else (c.name or c.type)) if c else ""
    clipName = _cbrm57_24
    def cursor():
        return {"sel": selId(), "t": Math.round(APP.T * 20) / 20}
    def where(cur):
        if not cur:
            return ""
        n = clipName(cur.sel) if cur.sel else ""
        return (((("On \"" + n) + "\"") if n else "Watching") + " at ") + fmt(cur.t)
    def follow(cur):
        if not cur:
            return
        if cur.sel and V.clipOf(cur.sel):
            APP.select(cur.sel)
        if (typeof(cur.t)) == "number":
            APP.seek(cur.t)
    layer = None
    peersNow = []
    drawQ = False
    def drawSoon():
        if drawQ:
            return
        drawQ = True
        @arrow
        def _cbrm57_25():
            drawQ = False
            drawCursors(peersNow)
        requestAnimationFrame(_cbrm57_25)
    def drawCursors(peers):
        peersNow = peers
        inner = $("tlinner")
        if not inner:
            return
        if (not layer) or (layer.parentNode != inner):
            layer = document.createElement("div")
            layer.className = "rc-vlayer"
            inner.appendChild(layer)
        pps = parseFloat(inner.style.getPropertyValue("--sec")) or 80
        items = []
        @arrow
        def _cbrm57_26(pr):
            c = pr.cur
            if (not c) or ((typeof(c.t)) != "number"):
                return
            items.push({"key": pr.id, "cls": "rc-vph", "style": (("left:" + (c.t * pps)) + "px;color:") + pr.color, "html": ((("<span class=\"rc-flag\" style=\"background:" + pr.color) + "\">") + RC.esc(pr.name)) + "</span>"})
        peers.forEach(_cbrm57_26)
        RC.keyed(layer, items)
        @arrow
        def _cbrm57_27(n):
            n.classList.remove("rc-rsel")
            n.style.removeProperty("--rcc")
        document.querySelectorAll("#tracks .clip.rc-rsel").forEach(_cbrm57_27)
        @arrow
        def _cbrm57_28(pr):
            c = pr.cur
            if (not c) or (not c.sel):
                return
            n = document.querySelector(("#tracks .clip[data-id=\"" + String(c.sel).replace(regex("[^\\w-]", "g"), "")) + "\"]")
            if n:
                n.classList.add("rc-rsel")
                n.style.setProperty("--rcc", pr.color)
        peers.forEach(_cbrm57_28)
    # the timeline is rebuilt after every change, so the colored outlines are put back
    @arrow
    def _cbrm57_29():
        if peersNow.length:
            drawSoon()
    new MutationObserver(_cbrm57_29).observe(tracksEl, {"childList": True})
    lastCur = ""
    @arrow
    def _cbrm57_30():
        if not RC.isLive():
            return
        s = JSON.stringify(cursor())
        if s != lastCur:
            lastCur = s
            RC.cursorMoved()
    setInterval(_cbrm57_30, 300)
    RC.init({"app": "vida", "appName": "Vida", "docName": "video", "adapter": {"snapshot": snapshot, "apply": apply, "mergeable": lambda k: k == "corder", "begin": begin, "backup": backup, "hasBackup": hasBackup, "restore": restore, "cursor": cursor, "where": where, "follow": follow, "drawCursors": drawCursors, "setViewer": setViewer, "onApp": onApp}})
    # a Share button in the header, right before Break
    top = $("top")
    brk = $("break")
    share = RC.shareButton({"cls": "rc-pad btn", "label": "Share"})
    if top:
        top.insertBefore(share, brk or $("settings"))
        top.insertBefore(badge, share)
_cbrm57_1()
