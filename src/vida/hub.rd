# radix: js
# Vida Storage Hub (Unlicense): a library of your videos, kept in this browser. Save the video you are working on, come back to it any time, rename it, copy it or delete it.
# Two stores in one database ('vida-hub'): `videos` holds the small things (name, thumbnail, the project as JSON), `media` holds the pictures, sounds and clips of every video, so the list opens fast.
def _cbln92_1():
    js("'use strict'")
    V = window.Vida
    A = window.VidaApp
    $ = lambda id: document.getElementById(id)
    esc = lambda s: String("" if (s == None) else s).replace(regex("[&<>\"]", "g"), lambda c: {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c])
    @arrow
    def _cbln92_4():
        @arrow
        def _cbln92_5(ok, no):
            r = indexedDB.open("vida-hub", 1)
            @arrow
            def _cbln92_6():
                r.result.createObjectStore("videos", {"keyPath": "id"})
                m = r.result.createObjectStore("media", {"keyPath": "key"})
                m.createIndex("vid", "vid")
            r.onupgradeneeded = _cbln92_6
            r.onsuccess = lambda: ok(r.result)
            r.onerror = lambda: no(r.error)
        return new Promise(_cbln92_5)
    DB = _cbln92_4
    @arrow
    def _cbln92_9(db, stores, mode, f):
        @arrow
        def _cbln92_10(ok, no):
            t = db.transaction(stores, mode)
            let out
            @arrow
            def _cbln92_11(v):
                out = v
            Promise.resolve(f(t)).then(_cbln92_11).catch(no)
            t.oncomplete = lambda: ok(out)
            t.onerror = lambda: no(t.error)
            t.onabort = lambda: no(t.error)
        return new Promise(_cbln92_10)
    run = _cbln92_9
    @arrow
    def _cbln92_13(r):
        @arrow
        def _cbln92_14(ok, no):
            r.onsuccess = lambda: ok(r.result)
            r.onerror = lambda: no(r.error)
        return new Promise(_cbln92_14)
    req = _cbln92_13
    H = {"id": None, "dirty": False}
    try:
        H.id = None if ((window.parent != window) and regex("[?&]mango=(render|lite)(&|$)", "").test(location.search)) else (localStorage.getItem("vida-hub-id") or None)
    except Exception as e:
        # private mode
        pass
    @arrow
    def _cbln92_15():
        try:
            if H.id:
                localStorage.setItem("vida-hub-id", H.id)
            else:
                localStorage.removeItem("vida-hub-id")
        except Exception as e:
            # private mode
            pass
    remember = _cbln92_15
    uid = lambda: ("v" + Date.now().toString(36)) + Math.random().toString(36).slice(2, 7)
    fmtSize = lambda b: (Math.max(1, Math.round(b / 1024)) + " KB") if (b < (1024 * 1024)) else (((b / 1048576).toFixed(1 if (b < 1e7) else 0) + " MB") if (b < ((1024 * 1024) * 1024)) else ((b / 1073741824).toFixed(1) + " GB"))
    @arrow
    def _cbln92_16(s):
        s = Math.round(s or 0)
        return (Math.floor(s / 60) + ":") + String(s % 60).padStart(2, "0")
    fmtDur = _cbln92_16
    @arrow
    def _cbln92_17(t):
        s = Math.max(1, (Date.now() - t) / 1000)
        return "just now" if (s < 60) else ((Math.round(s / 60) + " min ago") if (s < 3600) else ((Math.round(s / 3600) + " h ago") if (s < 86400) else (Math.round(s / 86400) + " d ago")))
    ago = _cbln92_17
    def thumb():
        try:
            const cv = $("cv")
            if (not cv) or (not cv.width):
                return ""
            const k = 320 / cv.width
            const c = document.createElement("canvas")
            c.width = 320
            c.height = Math.max(1, Math.round(cv.height * k))
            const g = c.getContext("2d")
            g.fillStyle = V.proj.bg or "#05080d"
            g.fillRect(0, 0, c.width, c.height)
            g.drawImage(cv, 0, 0, c.width, c.height)
            return c.toDataURL("image/jpeg", 0.72)
        except Exception as e:
            return ""
    @arrow
    def _cbln92_18():
        used = new Set(V.proj.clips.map(lambda c: c.asset).filter(Boolean))
        return [*used].map(lambda id: V.assets[id]).filter(Boolean)
    usedAssets = _cbln92_18
    # ---------- the library ----------
    @arrow
    async def _cbln92_19():
        db = await DB()
        return (await run(db, "videos", "readonly", lambda t: req(t.objectStore("videos").getAll()))).sort(lambda a, b: b.saved - a.saved)
    H.list = _cbln92_19
    @arrow
    async def _cbln92_20(id):
        db = await DB()
        return run(db, "videos", "readonly", lambda t: req(t.objectStore("videos").get(id)))
    H.get = _cbln92_20
    @arrow
    async def _cbln92_21(asNew):
        id = uid() if (asNew or (not H.id)) else H.id
        assets = usedAssets()
        db = await DB()
        keys = await run(db, "media", "readonly", lambda t: req(t.objectStore("media").index("vid").getAllKeys(IDBKeyRange.only(id))))
        have = new Set(keys.map(lambda k: String(k).slice(id.length + 1)))
        size = assets.reduce(lambda n, a: n + (a.blob.size if a.blob else 0), 0)
        proj = JSON.parse(JSON.stringify(V.proj))
        meta = {"id": id, "name": V.proj.name or "Untitled video", "saved": Date.now(), "w": V.proj.w, "h": V.proj.h, "dur": V.endTime(), "clips": V.proj.clips.length, "thumb": thumb(), "proj": JSON.stringify(proj), "size": size}
        @arrow
        async def _cbln92_22(t):
            vs = t.objectStore("videos")
            ms = t.objectStore("media")
            vs.put(meta)
            for a in assets:
                if not have.has(a.id):
                    ms.put({"key": (id + ":") + a.id, "vid": id, "asset": a.id, "name": a.name, "type": a.type, "w": a.w, "h": a.h, "dur": a.dur, "blob": a.blob})
            for gone in [*have].filter(lambda x: not assets.some(lambda a: a.id == x)):
                ms.delete((id + ":") + gone)
        await run(db, ["videos", "media"], "readwrite", _cbln92_22)
        H.id = id
        H.dirty = False
        remember()
        try:
            if navigator.storage and navigator.storage.persist:
                navigator.storage.persist()
        except Exception as e:
            # not available
            pass
        return meta
    H.save = _cbln92_21
    @arrow
    async def _cbln92_23(id):
        db = await DB()
        meta = await H.get(id)
        if not meta:
            A.toast("That video was not found.")
            return False
        rows = await run(db, "media", "readonly", lambda t: req(t.objectStore("media").index("vid").getAll(IDBKeyRange.only(id))))
        await H.keepCurrent()
        A.loadProject(JSON.parse(meta.proj), rows.map(lambda r: {"id": r.asset, "name": r.name, "type": r.type, "w": r.w, "h": r.h, "dur": r.dur, "blob": r.blob}))
        H.id = id
        H.dirty = False
        if not H.quiet:
            remember()
        return True
    H.open = _cbln92_23
    # before another video replaces this one, the one on screen is saved: nothing gets lost by opening something else
    @arrow
    async def _cbln92_24():
        if V.proj.clips.length and ((not H.id) or H.dirty):
            const m = await H.save(False)
            A.toast(("Saved \"" + m.name) + "\" to your hub first")
    H.keepCurrent = _cbln92_24
    @arrow
    async def _cbln92_25(id):
        db = await DB()
        rows = await run(db, "media", "readonly", lambda t: req(t.objectStore("media").index("vid").getAllKeys(IDBKeyRange.only(id))))
        @arrow
        def _cbln92_26(t):
            t.objectStore("videos").delete(id)
            rows.forEach(lambda k: t.objectStore("media").delete(k))
        await run(db, ["videos", "media"], "readwrite", _cbln92_26)
        if H.id == id:
            H.id = None
            remember()
    H.remove = _cbln92_25
    @arrow
    async def _cbln92_27(id, name):
        m = await H.get(id)
        if not m:
            return
        p = JSON.parse(m.proj)
        p.name = name
        m.name = name
        m.proj = JSON.stringify(p)
        db = await DB()
        await run(db, "videos", "readwrite", lambda t: t.objectStore("videos").put(m))
        if H.id == id:
            V.proj.name = name
            $("title").value = name
    H.rename = _cbln92_27
    @arrow
    async def _cbln92_28(id):
        db = await DB()
        m = await H.get(id)
        rows = await run(db, "media", "readonly", lambda t: req(t.objectStore("media").index("vid").getAll(IDBKeyRange.only(id))))
        nid = uid()
        p = JSON.parse(m.proj)
        p.name = (m.name or "Untitled video") + " copy"
        @arrow
        def _cbln92_29(t):
            t.objectStore("videos").put({**m, "id": nid, "name": p.name, "proj": JSON.stringify(p), "saved": Date.now()})
            rows.forEach(lambda r: t.objectStore("media").put({**r, "key": (nid + ":") + r.asset, "vid": nid}))
        await run(db, ["videos", "media"], "readwrite", _cbln92_29)
    H.copy = _cbln92_28
    # keep the saved copy fresh while you work on a video that lives in the hub
    baseAuto = V.autosave
    hubT = 0
    def _cbln92_30():
        baseAuto.apply(this, arguments)
        if not H.id:
            return
        H.dirty = True
        clearTimeout(hubT)
        @arrow
        def _cbln92_31():
            if H.id and V.proj.clips:
                @arrow
                def _cbln92_32():
                    b = $("hub")
                    if b:
                        b.classList.add("hub-saved")
                        setTimeout(lambda: b.classList.remove("hub-saved"), 900)
                @arrow
                def _cbln92_33():
                    pass
                H.save(False).then(_cbln92_32).catch(_cbln92_33)
        hubT = setTimeout(_cbln92_31, 4000)
    V.autosave = _cbln92_30
    # ---------- the window: a small storage manager (a fullness gauge on the left, your videos as a list on the right) ----------
    PENCIL = "<svg viewBox=\"0 0 24 24\"><path d=\"M4 20h4L19 9l-4-4L4 16z\"/><path d=\"M13.5 6.5l4 4\"/></svg>"
    async def show():
        if $("hubwin"):
            return
        q = ""
        sort = "new"
        armed = None
        armT = 0
        back = document.createElement("div")
        back.id = "hubwin"
        back.className = "hubw-back"
        back.innerHTML = (((((((((("<section class=\"hubw\" role=\"dialog\" aria-label=\"Storage Hub\">" + "<aside class=\"hubw-side\"><div class=\"hubw-brand\"><span class=\"hubw-logo\">") + V.icon("hub")) + "</span><div><h2>Storage Hub</h2><p>Your videos, kept safe in this browser</p></div></div>") + "<div class=\"hubw-gauge\"><svg viewBox=\"0 0 120 120\"><defs><linearGradient id=\"hubg\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0\" stop-color=\"#67e8f9\"/><stop offset=\"1\" stop-color=\"#06b6d4\"/></linearGradient></defs><circle class=\"g-track\" cx=\"60\" cy=\"60\" r=\"50\"/><circle class=\"g-fill\" id=\"hubfill\" cx=\"60\" cy=\"60\" r=\"50\"/></svg><div class=\"g-mid\"><b id=\"hubpct\">0%</b><span>of your space</span></div></div>") + "<p class=\"hubw-count\" id=\"hubcount\">Looking...</p>") + "<div class=\"hubw-btns\"><button class=\"btn pri\" id=\"hsave\"><span data-i=\"save\"></span>Save this video</button><button class=\"btn\" id=\"hnew\"><span data-i=\"plus\"></span>New video</button></div>") + "<p class=\"hubw-note\">Saved videos stay on this computer, even after you close Vida. Use Save in the top bar for a backup file.</p></aside>") + "<main class=\"hubw-main\"><header class=\"hubw-top\"><input id=\"hubq\" class=\"hubq\" type=\"text\" placeholder=\"Search your videos\" spellcheck=\"false\" aria-label=\"Search your videos\"><div class=\"hubw-sort\" id=\"hubsort\"><button data-s=\"new\" class=\"on\">Newest</button><button data-s=\"old\">Oldest</button><button data-s=\"az\">A to Z</button></div><button class=\"ib\" id=\"hclose\" title=\"Close\">") + V.icon("x")) + "</button></header>") + "<div class=\"hubw-head\"><span></span><span>Name</span><span>Length</span><span>Saved</span><span></span></div><div class=\"hubw-list\" id=\"hublist\"></div></main></section>"
        document.body.appendChild(back)
        @arrow
        def _cbln92_34(e):
            e.innerHTML = V.icon(e.dataset.i)
        back.querySelectorAll("[data-i]").forEach(_cbln92_34)
        list = back.querySelector("#hublist")
        toastMsg = lambda t: A.toast(t)
        @arrow
        def _cbln92_35():
            document.removeEventListener("keydown", onKey, True)
            back.classList.add("closing")
            setTimeout(lambda: back.remove(), 160)
        close = _cbln92_35
        @arrow
        def _cbln92_36(e):
            if e.key == "Escape":
                e.stopImmediatePropagation()
                close()
                return
            if not regex("^(INPUT|TEXTAREA)$", "").test(e.target.tagName):
                e.stopImmediatePropagation()
        onKey = _cbln92_36
        document.addEventListener("keydown", onKey, True)
        @arrow
        def _cbln92_37(e):
            if e.target == back:
                close()
        back.addEventListener("pointerdown", _cbln92_37)
        @arrow
        async def _cbln92_38():
            pct = 0
            try:
                const e = await navigator.storage.estimate()
                pct = ((e.usage / e.quota) * 100) if e.quota else 0
            except Exception as x:
                # no estimate here
                pass
            f = back.querySelector("#hubfill")
            t = back.querySelector("#hubpct")
            if not f:
                return
            f.style.strokeDashoffset = String(314.16 * (1 - Math.max(0.03 if (pct > 0) else 0, Math.min(1, pct / 100))))
            t.textContent = ("<1%" if (pct > 0) else "0%") if (pct < 1) else (Math.round(pct) + "%")
        usage = _cbln92_38
        @arrow
        async def _cbln92_39():
            all = await H.list()
            back.querySelector("#hubcount").textContent = (all.length + (" saved video" if (all.length == 1) else " saved videos")) if all.length else "Nothing saved yet"
            vids = all.filter(lambda m: (not q) or (m.name or "").toLowerCase().includes(q)).sort(lambda a, b: (a.saved - b.saved) if (sort == "old") else (String(a.name).localeCompare(String(b.name)) if (sort == "az") else (b.saved - a.saved)))
            if not vids.length:
                list.innerHTML = ((((("<div class=\"hubw-empty\"><span>" + V.icon("hub")) + "</span><b>") + ("Nothing matches that" if all.length else "No saved videos yet")) + "</b><p>") + ("Try a different word." if all.length else "Press \"Save this video\" to keep the one you are working on, then come back to it any time.")) + "</p></div>"
                return
            list.innerHTML = vids.map(lambda m: (((((((((((((((((((((((((("<div class=\"hubw-row" + (" now" if (m.id == H.id) else "")) + "\" data-id=\"") + m.id) + "\"><button class=\"hubw-th\" data-a=\"open\" title=\"Open this video\">") + ((("<img alt=\"\" src=\"" + m.thumb) + "\">") if m.thumb else (("<span>" + esc((m.name or "V").slice(0, 1).toUpperCase())) + "</span>"))) + "</button><div class=\"hubw-name\"><b data-name>") + esc(m.name)) + "</b><span>") + m.w) + " × ") + m.h) + ("<i class=\"hubw-badge\">Open now</i>" if (m.id == H.id) else "")) + "</span></div><span class=\"hubw-len\">") + fmtDur(m.dur)) + "</span><span class=\"hubw-ago\">") + ago(m.saved)) + "</span><div class=\"hubw-act\">") + ("" if ((m.id == H.id) and (not H.dirty)) else "<button class=\"btn sm\" data-a=\"open\">Open</button>")) + "<button class=\"ib\" data-a=\"rename\" title=\"Rename\">") + PENCIL) + "</button><button class=\"ib\" data-a=\"copy\" title=\"Make a copy\">") + V.icon("copy")) + "</button><button class=\"ib dng") + (" armed" if (armed == m.id) else "")) + "\" data-a=\"del\" title=\"Delete\">") + ("<em>Delete?</em>" if (armed == m.id) else V.icon("trash"))) + "</button></div></div>").join("")
        draw = _cbln92_39
        @arrow
        def _cbln92_40(row, id):
            nameEl = row.querySelector("[data-name]")
            cur = nameEl.textContent
            inp = document.createElement("input")
            inp.className = "hubw-rn"
            inp.value = cur
            inp.maxLength = 60
            nameEl.replaceWith(inp)
            inp.focus()
            inp.select()
            done = False
            @arrow
            async def _cbln92_41(ok):
                if done:
                    return
                done = True
                v = inp.value.trim()
                if (ok and v) and (v != cur):
                    await H.rename(id, v.slice(0, 60))
                draw()
            fin = _cbln92_41
            @arrow
            def _cbln92_42(e):
                if e.key == "Enter":
                    fin(True)
                elif e.key == "Escape":
                    e.stopPropagation()
                    fin(False)
            inp.addEventListener("keydown", _cbln92_42)
            inp.addEventListener("blur", lambda: fin(True))
        rename = _cbln92_40
        @arrow
        async def _cbln92_43(e):
            b = e.target.closest("button")
            if not b:
                return
            row = b.closest(".hubw-row")
            id = row and row.dataset.id
            a = b.dataset.a or b.id
            try:
                if b.id == "hclose":
                    close()
                elif b.parentElement and (b.parentElement.id == "hubsort"):
                    sort = b.dataset.s
                    back.querySelectorAll("#hubsort button").forEach(lambda x: x.classList.toggle("on", x == b))
                    draw()
                elif b.id == "hsave":
                    b.disabled = True
                    const m = await H.save(False)
                    toastMsg(("Saved \"" + m.name) + "\"")
                    b.disabled = False
                    await draw()
                    usage()
                elif b.id == "hnew":
                    await H.keepCurrent()
                    H.id = None
                    remember()
                    A.newVideo()
                    close()
                elif (a == "open") and id:
                    if (id == H.id) and (not H.dirty):
                        close()
                        return
                    if await H.open(id):
                        close()
                elif (a == "copy") and id:
                    await H.copy(id)
                    toastMsg("Made a copy")
                    await draw()
                    usage()
                elif (a == "rename") and id:
                    rename(row, id)
                elif (a == "del") and id:
                    if armed == id:
                        clearTimeout(armT)
                        armed = None
                        await H.remove(id)
                        await draw()
                        usage()
                    else:
                        armed = id
                        clearTimeout(armT)
                        @arrow
                        def _cbln92_44():
                            armed = None
                            draw()
                        armT = setTimeout(_cbln92_44, 3000)
                        draw()
            except Exception as x:
                toastMsg("That did not work: " + ((x and x.message) or x))
        back.addEventListener("click", _cbln92_43)
        @arrow
        def _cbln92_45(e):
            q = e.target.value.trim().toLowerCase()
            draw()
        back.querySelector("#hubq").addEventListener("input", _cbln92_45)
        await draw()
        usage()
    H.show = show
    window.VidaHub = H
    btn = $("hub")
    if btn:
        @arrow
        def _cbln92_46():
            A.pause()
            show()
        btn.onclick = _cbln92_46
_cbln92_1()
