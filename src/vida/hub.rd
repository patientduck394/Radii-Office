# Vida Storage Hub (Unlicense): a library of your videos, kept in this browser. Save the video you are working on, come back to it any time, rename it, copy it or delete it.
# Two stores in one database ('vida-hub'): `videos` holds the small things (name, thumbnail, the project as JSON), `media` holds the pictures, sounds and clips of every video, so the list opens fast.
def fn_xtg2():
    use strict
    V = window.Vida
    A = window.VidaApp
    def $(id):
        return document.getElementById(id)
    def esc(s):
        return String("" if s == None else s).replace(regex(r'[&<>"]', "g"), lambda c: {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c])
    def DB():
        def fn_ok(ok, no):
            r = indexedDB.open("vida-hub", 1)
            def onupgradeneeded_2():
                r.result.createObjectStore("videos", {"keyPath": "id"})
                m = r.result.createObjectStore("media", {"keyPath": "key"})
                m.createIndex("vid", "vid")
            r.onupgradeneeded = onupgradeneeded_2
            r.onsuccess = lambda: ok(r.result)
            r.onerror = lambda: no(r.error)
        return Promise(fn_ok)
    def run(db, stores, mode, f):
        def fn_ok_2(ok, no):
            t = db.transaction(stores, mode)
            let out
            def then_v(v):
                out = v
            Promise.resolve(f(t)).then(then_v).catch(no)
            t.oncomplete = lambda: ok(out)
            t.onerror = lambda: no(t.error)
            t.onabort = lambda: no(t.error)
        return Promise(fn_ok_2)
    def req(r):
        def fn_ok_3(ok, no):
            r.onsuccess = lambda: ok(r.result)
            r.onerror = lambda: no(r.error)
        return Promise(fn_ok_3)
    H = {"id": None, "dirty": False}
    try:
        H.id = None if window.parent != window and regex(r"[?&]mango=(render|lite)(&|$)", "").test(location.search) else localStorage.getItem("vida-hub-id") or None
    except Exception as e:
        # private mode
        pass
    def remember():
        try:
            if H.id:
                localStorage.setItem("vida-hub-id", H.id)
            else:
                localStorage.removeItem("vida-hub-id")
        except Exception as e:
            # private mode
            pass
    def uid():
        return "v" + Date.now().toString(36) + Math.random().toString(36).slice(2, 7)
    def fmtSize(b):
        return Math.max(1, Math.round(b / 1024)) + " KB" if b < 1024 * 1024 else ((b / 1048576).toFixed(1 if b < 1e7 else 0) + " MB" if b < 1024 * 1024 * 1024 else (b / 1073741824).toFixed(1) + " GB")
    def fmtDur(s):
        s = Math.round(s or 0)
        return Math.floor(s / 60) + ":" + String(s % 60).padStart(2, "0")
    def ago(t):
        s = Math.max(1, (Date.now() - t) / 1000)
        return "just now" if s < 60 else (Math.round(s / 60) + " min ago" if s < 3600 else (Math.round(s / 3600) + " h ago" if s < 86400 else Math.round(s / 86400) + " d ago"))
    def thumb():
        try:
            cv = $("cv")
            if not cv or not cv.width:
                return ""
            k = 320 / cv.width
            c = document.createElement("canvas")
            c.width = 320
            c.height = Math.max(1, Math.round(cv.height * k))
            g = c.getContext("2d")
            g.fillStyle = V.proj.bg or "#05080d"
            g.fillRect(0, 0, c.width, c.height)
            g.drawImage(cv, 0, 0, c.width, c.height)
            return c.toDataURL("image/jpeg", 0.72)
        except Exception as e:
            return ""
    def usedAssets():
        used = Set(V.proj.clips.map(lambda c: c.asset).filter(Boolean))
        return list(used).map(lambda id: V.assets[id]).filter(Boolean)
    # ---------- the library ----------
    async def list_2():
        db = await DB()
        return (await run(db, "videos", "readonly", lambda t: req(t.objectStore("videos").getAll()))).sort(lambda a, b: b.saved - a.saved)
    H.list = list_2
    async def get_2(id):
        db = await DB()
        return run(db, "videos", "readonly", lambda t: req(t.objectStore("videos").get(id)))
    H.get = get_2
    async def save_2(asNew):
        id = uid() if asNew or not H.id else H.id
        assets = usedAssets()
        db = await DB()
        keys = await run(db, "media", "readonly", lambda t: req(t.objectStore("media").index("vid").getAllKeys(IDBKeyRange.only(id))))
        have = Set(keys.map(lambda k: String(k).slice(id.length + 1)))
        size = assets.reduce(lambda n, a: n + (a.blob.size if a.blob else 0), 0)
        proj = JSON.parse(JSON.stringify(V.proj))
        meta = {"id": id, "name": V.proj.name or "Untitled video", "saved": Date.now(), "w": V.proj.w, "h": V.proj.h, "dur": V.endTime(), "clips": V.proj.clips.length, "thumb": thumb(), "proj": JSON.stringify(proj), "size": size}
        async def run_fn_t(t):
            vs = t.objectStore("videos")
            ms = t.objectStore("media")
            vs.put(meta)
            for a in assets:
                if not have.has(a.id):
                    ms.put({"key": id + ":" + a.id, "vid": id, "asset": a.id, "name": a.name, "type": a.type, "w": a.w, "h": a.h, "dur": a.dur, "blob": a.blob})
            for gone in list(have).filter(lambda x: not assets.some(lambda a: a.id == x)):
                ms.delete(id + ":" + gone)
        await run(db, ["videos", "media"], "readwrite", run_fn_t)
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
    H.save = save_2
    async def open_2(id):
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
    H.open = open_2
    # before another video replaces this one, the one on screen is saved: nothing gets lost by opening something else
    async def keep_current():
        if V.proj.clips.length and (not H.id or H.dirty):
            m = await H.save(False)
            A.toast("Saved \"" + m.name + "\" to your hub first")
    H.keepCurrent = keep_current
    async def remove_2(id):
        db = await DB()
        rows = await run(db, "media", "readonly", lambda t: req(t.objectStore("media").index("vid").getAllKeys(IDBKeyRange.only(id))))
        def run_fn_t_2(t):
            t.objectStore("videos").delete(id)
            rows.forEach(lambda k: t.objectStore("media").delete(k))
        await run(db, ["videos", "media"], "readwrite", run_fn_t_2)
        if H.id == id:
            H.id = None
            remember()
    H.remove = remove_2
    async def rename_2(id, name):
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
    H.rename = rename_2
    async def copy_2(id):
        db = await DB()
        m = await H.get(id)
        rows = await run(db, "media", "readonly", lambda t: req(t.objectStore("media").index("vid").getAll(IDBKeyRange.only(id))))
        nid = uid()
        p = JSON.parse(m.proj)
        p.name = (m.name or "Untitled video") + " copy"
        def run_fn_t_3(t):
            t.objectStore("videos").put({**m, "id": nid, "name": p.name, "proj": JSON.stringify(p), "saved": Date.now()})
            rows.forEach(lambda r: t.objectStore("media").put({**r, "key": nid + ":" + r.asset, "vid": nid}))
        await run(db, ["videos", "media"], "readwrite", run_fn_t_3)
    H.copy = copy_2
    # keep the saved copy fresh while you work on a video that lives in the hub
    baseAuto = V.autosave
    hubT = 0
    @function
    def autosave_2():
        baseAuto.apply(this, arguments)
        if not H.id:
            return
        H.dirty = True
        clearTimeout(hubT)
        def later():
            if H.id and V.proj.clips:
                def then_2():
                    b = $("hub")
                    if b:
                        b.classList.add("hub-saved")
                        setTimeout(lambda: b.classList.remove("hub-saved"), 900)
                def on_error():
                    pass
                H.save(False).then(then_2).catch(on_error)
        hubT = setTimeout(later, 4000)
    V.autosave = autosave_2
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
        back.innerHTML = "<section class=\"hubw\" role=\"dialog\" aria-label=\"Storage Hub\">" + "<aside class=\"hubw-side\"><div class=\"hubw-brand\"><span class=\"hubw-logo\">" + V.icon("hub") + "</span><div><h2>Storage Hub</h2><p>Your videos, kept safe in this browser</p></div></div>" + "<div class=\"hubw-gauge\"><svg viewBox=\"0 0 120 120\"><defs><linearGradient id=\"hubg\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0\" stop-color=\"#67e8f9\"/><stop offset=\"1\" stop-color=\"#06b6d4\"/></linearGradient></defs><circle class=\"g-track\" cx=\"60\" cy=\"60\" r=\"50\"/><circle class=\"g-fill\" id=\"hubfill\" cx=\"60\" cy=\"60\" r=\"50\"/></svg><div class=\"g-mid\"><b id=\"hubpct\">0%</b><span>of your space</span></div></div>" + "<p class=\"hubw-count\" id=\"hubcount\">Looking...</p>" + "<div class=\"hubw-btns\"><button class=\"btn pri\" id=\"hsave\"><span data-i=\"save\"></span>Save this video</button><button class=\"btn\" id=\"hnew\"><span data-i=\"plus\"></span>New video</button></div>" + "<p class=\"hubw-note\">Saved videos stay on this computer, even after you close Vida. Use Save in the top bar for a backup file.</p></aside>" + "<main class=\"hubw-main\"><header class=\"hubw-top\"><input id=\"hubq\" class=\"hubq\" type=\"text\" placeholder=\"Search your videos\" spellcheck=\"false\" aria-label=\"Search your videos\"><div class=\"hubw-sort\" id=\"hubsort\"><button data-s=\"new\" class=\"on\">Newest</button><button data-s=\"old\">Oldest</button><button data-s=\"az\">A to Z</button></div><button class=\"ib\" id=\"hclose\" title=\"Close\">" + V.icon("x") + "</button></header>" + "<div class=\"hubw-head\"><span></span><span>Name</span><span>Length</span><span>Saved</span><span></span></div><div class=\"hubw-list\" id=\"hublist\"></div></main></section>"
        document.body.appendChild(back)
        def each_e(e):
            e.innerHTML = V.icon(e.dataset.i)
        back.querySelectorAll("[data-i]").forEach(each_e)
        list = back.querySelector("#hublist")
        def toastMsg(t):
            return A.toast(t)
        def close():
            document.removeEventListener("keydown", onKey, True)
            back.classList.add("closing")
            setTimeout(lambda: back.remove(), 160)
        def onKey(e):
            if e.key == "Escape":
                e.stopImmediatePropagation()
                close()
                return
            if not regex(r"^(INPUT|TEXTAREA)$", "").test(e.target.tagName):
                e.stopImmediatePropagation()
        document.addEventListener("keydown", onKey, True)
        def on_pointerdown(e):
            if e.target == back:
                close()
        back.addEventListener("pointerdown", on_pointerdown)
        async def usage():
            pct = 0
            try:
                const e = await navigator.storage.estimate()
                pct = e.usage / e.quota * 100 if e.quota else 0
            except Exception as x:
                # no estimate here
                pass
            f = back.querySelector("#hubfill")
            t = back.querySelector("#hubpct")
            if not f:
                return
            f.style.strokeDashoffset = String(314.16 * (1 - Math.max(0.03 if pct > 0 else 0, Math.min(1, pct / 100))))
            t.textContent = ("<1%" if pct > 0 else "0%") if pct < 1 else Math.round(pct) + "%"
        async def draw():
            all = await H.list()
            back.querySelector("#hubcount").textContent = all.length + (" saved video" if all.length == 1 else " saved videos") if all.length else "Nothing saved yet"
            vids = all.filter(lambda m: not q or (m.name or "").toLowerCase().includes(q)).sort(lambda a, b: a.saved - b.saved if sort == "old" else (String(a.name).localeCompare(String(b.name)) if sort == "az" else b.saved - a.saved))
            if not vids.length:
                list.innerHTML = "<div class=\"hubw-empty\"><span>" + V.icon("hub") + "</span><b>" + ("Nothing matches that" if all.length else "No saved videos yet") + "</b><p>" + ("Try a different word." if all.length else "Press \"Save this video\" to keep the one you are working on, then come back to it any time.") + "</p></div>"
                return
            list.innerHTML = vids.map(lambda m: "<div class=\"hubw-row" + (" now" if m.id == H.id else "") + "\" data-id=\"" + m.id + "\"><button class=\"hubw-th\" data-a=\"open\" title=\"Open this video\">" + ("<img alt=\"\" src=\"" + m.thumb + "\">" if m.thumb else "<span>" + esc((m.name or "V").slice(0, 1).toUpperCase()) + "</span>") + "</button><div class=\"hubw-name\"><b data-name>" + esc(m.name) + "</b><span>" + m.w + " × " + m.h + ("<i class=\"hubw-badge\">Open now</i>" if m.id == H.id else "") + "</span></div><span class=\"hubw-len\">" + fmtDur(m.dur) + "</span><span class=\"hubw-ago\">" + ago(m.saved) + "</span><div class=\"hubw-act\">" + ("" if m.id == H.id and not H.dirty else "<button class=\"btn sm\" data-a=\"open\">Open</button>") + "<button class=\"ib\" data-a=\"rename\" title=\"Rename\">" + PENCIL + "</button><button class=\"ib\" data-a=\"copy\" title=\"Make a copy\">" + V.icon("copy") + "</button><button class=\"ib dng" + (" armed" if armed == m.id else "") + "\" data-a=\"del\" title=\"Delete\">" + ("<em>Delete?</em>" if armed == m.id else V.icon("trash")) + "</button></div></div>").join("")
        def rename(row, id):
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
            async def fin(ok):
                if done:
                    return
                done = True
                v = inp.value.trim()
                if ok and v and v != cur:
                    await H.rename(id, v.slice(0, 60))
                draw()
            def on_keydown(e):
                if e.key == "Enter":
                    fin(True)
                elif e.key == "Escape":
                    e.stopPropagation()
                    fin(False)
            inp.addEventListener("keydown", on_keydown)
            inp.addEventListener("blur", lambda: fin(True))
        async def on_click(e):
            b = e.target.closest("button")
            if not b:
                return
            row = b.closest(".hubw-row")
            id = row and row.dataset.id
            a = b.dataset.a or b.id
            try:
                if b.id == "hclose":
                    close()
                elif b.parentElement and b.parentElement.id == "hubsort":
                    sort = b.dataset.s
                    back.querySelectorAll("#hubsort button").forEach(lambda x: x.classList.toggle("on", x == b))
                    draw()
                elif b.id == "hsave":
                    b.disabled = True
                    m = await H.save(False)
                    toastMsg("Saved \"" + m.name + "\"")
                    b.disabled = False
                    await draw()
                    usage()
                elif b.id == "hnew":
                    await H.keepCurrent()
                    H.id = None
                    remember()
                    A.newVideo()
                    close()
                elif a == "open" and id:
                    if id == H.id and not H.dirty:
                        close()
                        return
                    if await H.open(id):
                        close()
                elif a == "copy" and id:
                    await H.copy(id)
                    toastMsg("Made a copy")
                    await draw()
                    usage()
                elif a == "rename" and id:
                    rename(row, id)
                elif a == "del" and id:
                    if armed == id:
                        clearTimeout(armT)
                        armed = None
                        await H.remove(id)
                        await draw()
                        usage()
                    else:
                        armed = id
                        clearTimeout(armT)
                        def later_2():
                            armed = None
                            draw()
                        armT = setTimeout(later_2, 3000)
                        draw()
            except Exception as x:
                toastMsg("That did not work: " + (x and x.message or x))
        back.addEventListener("click", on_click)
        def on_input(e):
            q = e.target.value.trim().toLowerCase()
            draw()
        back.querySelector("#hubq").addEventListener("input", on_input)
        await draw()
        usage()
    H.show = show
    window.VidaHub = H
    btn = $("hub")
    if btn:
        def onclick_2():
            A.pause()
            show()
        btn.onclick = onclick_2
fn_xtg2()
