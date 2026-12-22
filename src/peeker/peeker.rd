# radix: js wrap
# Peeker! A PDF editor that runs fully in the browser!
# pdf.js draws the pages, pdf-lib writes the edited PDF, and IndexedDB keeps your documents!
# Marks (text, highlights, ink, boxes, whiteout, pictures, signatures) live in each page's
# own unrotated frame (points, top-left origin), so rotating a page carries its marks along!
js("'use strict'")
# Each library has a backup CDN, so one blocked or slow CDN never stops Peeker!
# pdf.js 5.7 draws every gradient type (older versions painted some in hot pink!). Browsers without
# its newest JavaScript features (older Safari) get its "legacy" build, which brings polyfills!
PDFJS_FLAVOR = "build/" if ((typeof(Map.prototype.getOrInsertComputed)) == "function") else "legacy/build/"
PDFJS_CDNS = ["https://cdn.jsdelivr.net/npm/pdfjs-dist@5.7.284/" + PDFJS_FLAVOR, "https://unpkg.com/pdfjs-dist@5.7.284/" + PDFJS_FLAVOR]
# html-to-image turns Keydown-formatted text into a picture when you save (the browser itself draws it,
# so every chip, gradient and highlight looks exactly as on screen)!
H2I_URLS = ["https://cdn.jsdelivr.net/npm/html-to-image@1.11.11/dist/html-to-image.js", "https://unpkg.com/html-to-image@1.11.11/dist/html-to-image.js", "https://cdnjs.cloudflare.com/ajax/libs/html-to-image/1.11.11/html-to-image.min.js"]
PDFLIB_URLS = ["https://cdn.jsdelivr.net/npm/pdf-lib@1.17.1/dist/pdf-lib.min.js", "https://unpkg.com/pdf-lib@1.17.1/dist/pdf-lib.min.js", "https://cdnjs.cloudflare.com/ajax/libs/pdf-lib/1.17.1/pdf-lib.min.js"]
$ = lambda id: document.getElementById(id)
# Bitbook's Annotate inks (bitbook/annotate-ink.js), when they loaded
AI = window.AnnotateInk if (window.AnnotateInk and window.AnnotateInk.strokeSvg) else None
esc = lambda s: String(s).replace(regex("[&<>\"']", "g"), lambda c: {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;", "'": "&#39;"}[c])
uid = lambda: Date.now().toString(36) + Math.random().toString(36).slice(2, 8)
# ---------- Libraries (loaded on demand from the CDN) ----------
class EngineError(Error):
    pass
pdfjs = None
pdfjsP = None
def loadPdfjs():
    if pdfjs:
        return Promise.resolve(pdfjs)
    if not pdfjsP:
        @arrow
        async def _cb1e7n_1():
            last = None
            for base in PDFJS_CDNS:
                try:
                    js(r"""const m = await import(base + 'pdf.min.mjs');""")
                    declare m
                    m.GlobalWorkerOptions.workerSrc = base + "pdf.worker.min.mjs"
                    pdfjs = m
                    return m
                except Exception as e:
                    last = e
                    console.warn("pdf.js CDN failed:", base, e)
            pdfjsP = None
            raise new EngineError(("Peeker could not download its PDF reader (pdf.js)! Check your internet connection or ad blocker! (" + (last and last.message)) + ")")
        pdfjsP = _cb1e7n_1()
    return pdfjsP
pdfLibP = None
def loadScript(src):
    @arrow
    def _cb1e7n_2(res, rej):
        s = document.createElement("script")
        s.src = src
        s.onload = lambda: res()
        @arrow
        def _cb1e7n_3():
            s.remove()
            rej(new Error(src))
        s.onerror = _cb1e7n_3
        document.head.appendChild(s)
    return new Promise(_cb1e7n_2)
def loadPdfLib():
    if window.PDFLib:
        return Promise.resolve(window.PDFLib)
    if not pdfLibP:
        @arrow
        async def _cb1e7n_4():
            for src in PDFLIB_URLS:
                try:
                    await loadScript(src)
                    if window.PDFLib:
                        return window.PDFLib
                except Exception as e:
                    console.warn("pdf-lib CDN failed:", src)
            pdfLibP = None
            raise new EngineError("Peeker could not download its PDF writer (pdf-lib)! Check your internet connection or ad blocker!")
        pdfLibP = _cb1e7n_4()
    return pdfLibP
# Turns any failure into a sentence a person can act on!
def why(e):
    if e instanceof EngineError:
        return e.message
    n = e and e.name
    m = String(((e and e.message) or e) or "unknown problem")
    if n == "PasswordException":
        return "it is locked with a password!"
    if (n == "InvalidPDFException") or regex("Invalid PDF", "i").test(m):
        return "the file is damaged or not really a PDF!"
    if regex("not a pdf", "").test(m):
        return "that file is not a PDF!"
    if regex("quota", "i").test(m):
        return "the browser storage is full! Delete some documents in Peeker!"
    return m.replace(regex("[.!]*$", ""), "!")
# ---------- Storage: meta (the list), docs (pages + marks), blobs (the PDF bytes, written once) ----------
dbp = None
mem = {"meta": new Map(), "docs": new Map(), "blobs": new Map()}
# used when IndexedDB is unavailable
def openDb():
    if not dbp:
        @arrow
        def _cb1e7n_5(res, rej):
            try:
                const r = indexedDB.open("peeker", 1)
                r.onupgradeneeded = lambda: ["meta", "docs", "blobs"].forEach(lambda n: r.result.createObjectStore(n))
                r.onsuccess = lambda: res(r.result)
                r.onerror = lambda: rej(r.error)
            except Exception as e:
                rej(e)
        dbp = new Promise(_cb1e7n_5)
    return dbp
def done(t):
    @arrow
    def _cb1e7n_6(res, rej):
        t.oncomplete = lambda: res()
        t.onerror = lambda: rej(t.error)
        t.onabort = lambda: rej(t.error)
    return new Promise(_cb1e7n_6)
def req(r):
    @arrow
    def _cb1e7n_7(res, rej):
        r.onsuccess = lambda: res(r.result)
        r.onerror = lambda: rej(r.error)
    return new Promise(_cb1e7n_7)
async def _cb1e7n_8():
    try:
        const d = await openDb()
        return await req(d.transaction("meta").objectStore("meta").getAll())
    except Exception as e:
        return [*mem.meta.values()]
async def _cb1e7n_9(store, key):
    try:
        const d = await openDb()
        return await req(d.transaction(store).objectStore(store).get(key))
    except Exception as e:
        return mem[store].get(key)
async def _cb1e7n_10(doc):
    meta = {"id": doc.id, "name": doc.name, "pages": doc.pages.length, "updated": doc.updated}
    try:
        const d = await openDb()
        const t = d.transaction(["meta", "docs"], "readwrite")
        t.objectStore("docs").put(doc, doc.id)
        t.objectStore("meta").put(meta, doc.id)
        await done(t)
    except Exception as e:
        mem.docs.set(doc.id, doc)
        mem.meta.set(doc.id, meta)
async def _cb1e7n_11(key, bytes):
    try:
        const d = await openDb()
        const t = d.transaction("blobs", "readwrite")
        t.objectStore("blobs").put(bytes, key)
        await done(t)
    except Exception as e:
        mem.blobs.set(key, bytes)
async def _cb1e7n_12(doc):
    try:
        const d = await openDb()
        const t = d.transaction(["meta", "docs", "blobs"], "readwrite")
        t.objectStore("meta").delete(doc.id)
        t.objectStore("docs").delete(doc.id)
        (doc.sids or []).forEach(lambda sid: t.objectStore("blobs").delete((doc.id + ":") + sid))
        await done(t)
    except Exception as e:
        mem.meta.delete(doc.id)
        mem.docs.delete(doc.id)
db = {"list": _cb1e7n_8, "get": _cb1e7n_9, "putDoc": _cb1e7n_10, "putBlob": _cb1e7n_11, "remove": _cb1e7n_12}
# ---------- State ----------
cur = None
# { id, name, sids, pages: [{sid, index, w, h, rot, annots}], forms: {sid: {field: value}}, updated }
bytes = {}
# sid -> Uint8Array for the open document
pdfDocs = new Map()
# sid -> pdf.js document promise
zoom = 1
fitMode = True
tool = "select"
selId = None
# selected mark id
curPage = 0
picked = new Set()
# thumbnails picked with Ctrl/Shift
undoStack = []
redoStack = []
COLORS = ["#111111", "#ff7a00", "#e5371c", "#1d6fe0", "#14a44d", "#ffd400", "#c2185b", "#ffffff"]
style = {"text": {"color": "#111111", "size": 16, "font": "sans", "bold": False, "italic": False, "underline": False, "strike": False}, "hl": {"color": "#ffd400", "size": 0}, "ink": {"color": "#ff7a00", "size": 3, "kind": "plain", "ic": "blue"}, "box": {"color": "#e5371c", "size": 2}}
# Text fonts: what the page shows, and the PDF's own standard font for plain, bold, italic and bold italic
FONTS = {"sans": {"css": "Helvetica, Arial, sans-serif", "pdf": ["Helvetica", "HelveticaBold", "HelveticaOblique", "HelveticaBoldOblique"]}, "serif": {"css": "'Times New Roman', Times, serif", "pdf": ["TimesRoman", "TimesRomanBold", "TimesRomanItalic", "TimesRomanBoldItalic"]}, "mono": {"css": "'Courier New', Courier, monospace", "pdf": ["Courier", "CourierBold", "CourierOblique", "CourierBoldOblique"]}}
FMT = ["bold", "italic", "underline", "strike"]
# A text mark's look (z = zoom)
def textCss(a, z):
    deco = ["underline" if a.underline else "", "line-through" if a.strike else ""].filter(Boolean).join(" ")
    return ("font-size:" + String(a.size * z) + "px;color:" + String(esc(a.color)) + ";font-family:" + String((FONTS[a.font] or FONTS.sans).css) + ";font-weight:" + String(700 if a.bold else 400) + ";font-style:" + String("italic" if a.italic else "normal") + ";text-decoration:" + String(deco or "none") + ";")
# Keydown in text marks: chips, highlights, the Gel Series, Unique Styles and the rest, drawn by keydown.js!
kdHtml = lambda t: window.kdRender(t) if ((typeof(window.kdRender)) == "function") else esc(t)
hasKeydown = lambda t: ((typeof(window.kdRender)) == "function") and (window.kdRender(t) != (window.kdEscapeHtml(t) if ((typeof(window.kdEscapeHtml)) == "function") else esc(t)))
# ---------- Toast ----------
toastTimer = None
def toast(msg, ms):
    t = $("toast")
    t.textContent = msg
    t.classList.add("show")
    clearTimeout(toastTimer)
    toastTimer = setTimeout(lambda: t.classList.remove("show"), ms or 2600)
# ---------- Opening PDFs ----------
async def getPdf(sid):
    if not pdfDocs.has(sid):
        @arrow
        def _cb1e7n_13(lib):
            task = lib.getDocument({"data": bytes[sid].slice()})
            @arrow
            def _cb1e7n_14(give, reason):
                pw = prompt("Wrong password! Try again!" if (reason == 2) else "This PDF is locked! Enter its password!")
                if pw is null:
                    task.destroy()
                else:
                    give(pw)
            task.onPassword = _cb1e7n_14
            return task.promise
        const p = loadPdfjs().then(_cb1e7n_13)
        p.catch(lambda: pdfDocs.delete(sid))
        pdfDocs.set(sid, p)
    return pdfDocs.get(sid)
# Reads a PDF file into a new source, returning its page list!
async def addSource(file, docId):
    data = new Uint8Array(await file.arrayBuffer())
    if (String.fromCharCode(*data.slice(0, 5)) != "%PDF-") and (not regex("\\.pdf$", "i").test(file.name)):
        raise new Error("not a pdf")
    sid = "s" + uid()
    bytes[sid] = data
    doc = await getPdf(sid)
    pages = []
    cfor let i = 1; i <= doc.numPages; i += 1:
        const pg = await doc.getPage(i)
        const vp = pg.getViewport({"scale": 1, "rotation": 0})
        pages.push({"sid": sid, "index": i - 1, "w": vp.width, "h": vp.height, "rot": (((pg.rotate or 0) % 360) + 360) % 360, "annots": []})
    await db.putBlob((docId + ":") + sid, data)
    return {"sid": sid, "pages": pages}
async def openFiles(files):
    list = [*files].filter(lambda f: f and (regex("pdf", "i").test(f.type) or regex("\\.pdf$", "i").test(f.name)))
    if not list.length:
        toast("That is not a PDF!")
        return
    for f in list:
        const id = "d" + uid()
        const prevBytes = bytes
        bytes = {}
        try:
            toast(("Opening " + f.name) + "!")
            js(r"""const { sid, pages } = await addSource(f, id);""")
            declare sid, pages
            const doc = {"id": id, "name": f.name.replace(regex("\\.pdf$", "i"), ""), "sids": [sid], "pages": pages, "forms": {}, "updated": Date.now()}
            await db.putDoc(doc)
            await showDoc(doc, bytes)
            toast(((((("Opened " + f.name) + " (") + pages.length) + " page") + ("" if (pages.length == 1) else "s")) + ")!")
        except Exception as e:
            console.error(e)
            bytes = prevBytes
            toast(e.message if (e instanceof EngineError) else ((("Could not open " + f.name) + ": ") + why(e)), 9000)
    renderDocList()
async def newBlank():
    doc = {"id": "d" + uid(), "name": "Untitled", "sids": [], "pages": [{"sid": "blank", "index": 0, "w": 612, "h": 792, "rot": 0, "annots": []}], "forms": {}, "updated": Date.now()}
    await db.putDoc(doc)
    await showDoc(doc, {})
    renderDocList()
    toast("A fresh blank PDF!")
async def mergeFile(file):
    if not cur:
        openFiles([file])
        return
    try:
        js(r"""const { sid, pages } = await addSource(file, cur.id);""")
        declare sid, pages
        pushUndo()
        cur.sids.push(sid)
        cur.pages.push(*pages)
        rebuild()
        save()
        scrollToPage(cur.pages.length - pages.length)
        toast(((((("Added " + pages.length) + " page") + ("" if (pages.length == 1) else "s")) + " from ") + file.name) + "!")
    except Exception as e:
        console.error(e)
        toast((("Could not add " + file.name) + ": ") + why(e), 9000)
async def openDoc(id):
    if cur and (cur.id == id):
        return
    doc = await db.get("docs", id)
    if not doc:
        toast("That document is gone!")
        renderDocList()
        return
    b = {}
    for sid in doc.sids:
        b[sid] = await db.get("blobs", (id + ":") + sid)
    if doc.sids.some(lambda s: not b[s]):
        toast("Some pages of this document are missing!")
    await showDoc(doc, b)
    renderDocList()
async def showDoc(doc, b):
    for p in pdfDocs.values():
        @arrow
        def _cb1e7n_15():
            pass
        p.then(lambda d: d.destroy()).catch(_cb1e7n_15)
    pdfDocs.clear()
    textCache.clear()
    cur = doc
    bytes = b
    undoStack = []
    redoStack = []
    selId = None
    curPage = 0
    picked = new Set()
    fitMode = True
    try:
        localStorage.setItem("peeker_last", doc.id)
    except Exception as e:
        pass
    closePanel()
    rebuild()
async def deleteDoc(id):
    meta = (await db.list()).find(lambda m: m.id == id)
    if (not meta) or (not confirm(("Delete \"" + meta.name) + "\" from Peeker? (Your original file on disk stays!)")):
        return
    doc = await db.get("docs", id)
    await db.remove(doc or {"id": id, "sids": []})
    if cur and (cur.id == id):
        cur = None
        bytes = {}
        rebuild()
    renderDocList()
    toast("Deleted!")
saveTimer = None
def save():
    if not cur:
        return
    cur.updated = Date.now()
    clearTimeout(saveTimer)
    doc = cur
    @arrow
    def _cb1e7n_16():
        db.putDoc(doc).then(renderDocList)
    saveTimer = setTimeout(_cb1e7n_16, 400)
    updateInfo()
# ---------- Sidebar ----------
DOC_ICON = "<svg viewBox=\"0 0 24 24\"><path fill=\"none\" stroke=\"currentColor\" stroke-linecap=\"round\" stroke-linejoin=\"round\" stroke-width=\"2\" d=\"M14 3H7a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2V8zM14 3v5h5M9 13h6M9 17h4\"/></svg>"
async def renderDocList():
    list = (await db.list()).sort(lambda a, b: b.updated - a.updated)
    box = $("doc-list")
    if not list.length:
        box.innerHTML = "<div class=\"doc-empty\">No documents yet! Open a PDF!</div>"
        return
    box.innerHTML = list.map(lambda m: (("<div class=\"doc-item" + String(" active" if (cur and (cur.id == m.id)) else "") + "\" data-id=\"" + String(esc(m.id)) + "\">") + f"<button class=\"doc-pick\" title=\"{esc(m.name)}\">{DOC_ICON}<span class=\"doc-name\">{esc(m.name)}</span><span class=\"doc-count\">{m.pages}</span></button>") + "<button class=\"doc-del\" title=\"Delete from Peeker\">✖</button></div>").join("")
def updateInfo():
    name = $("doc-name")
    name.disabled = not cur
    if document.activeElement != name:
        name.value = cur.name if cur else ""
    n = cur.pages.length if cur else 0
    marks = cur.pages.reduce(lambda s, p: s + p.annots.length, 0) if cur else 0
    $("doc-info").textContent = (((((((n + " page") + ("" if (n == 1) else "s")) + " · ") + marks) + " mark") + ("" if (marks == 1) else "s")) + "!") if cur else "Nothing open yet!"
    $("page-info").textContent = ((("Page " + ((curPage + 1) if n else 0)) + " of ") + n) + (((" · " + picked.size) + " picked") if (picked.size > 1) else "")
    @arrow
    def _cb1e7n_17(b):
        $(b).disabled = not cur
    ["save-btn", "extract-btn", "forms-btn", "find-btn", "merge-btn"].forEach(_cb1e7n_17)
    $("undo-btn").disabled = not undoStack.length
    $("redo-btn").disabled = not redoStack.length
    $("del-mark-btn").disabled = not selId
    document.body.classList.toggle("no-doc", not cur)
# ---------- Undo ----------
def snap():
    return JSON.stringify({"pages": cur.pages, "forms": cur.forms})
def pushUndo():
    if not cur:
        return
    undoStack.push(snap())
    if undoStack.length > 80:
        undoStack.shift()
    redoStack = []
def restore(s):
    o = JSON.parse(s)
    cur.pages = o.pages
    cur.forms = o.forms or {}
    selId = None
    curPage = Math.min(curPage, cur.pages.length - 1)
    rebuild()
    save()
def undo():
    if (not cur) or (not undoStack.length):
        return
    redoStack.push(snap())
    restore(undoStack.pop())
    toast("Undone!")
def redo():
    if (not cur) or (not redoStack.length):
        return
    undoStack.push(snap())
    restore(redoStack.pop())
    toast("Redone!")
# ---------- Layout + rendering ----------
viewer = $("viewer")
pagesEl = $("pages")
thumbsEl = $("thumbs")
io = None
buildToken = 0
def dims(pg):
    return [pg.h, pg.w] if (pg.rot % 180) else [pg.w, pg.h]
def fitZoom():
    if (not cur) or (not cur.pages.length):
        return 1
    widest = Math.max(*cur.pages.map(lambda p: dims(p)[0]))
    return Math.max(0.25, Math.min(3, (viewer.clientWidth - 56) / widest))
def rebuild():
    buildToken += 1
    $("empty").hidden = not (not cur)
    if not cur:
        pagesEl.innerHTML = ""
        thumbsEl.innerHTML = ""
        updateInfo()
        return
    if not cur.pages.length:
        cur.pages.push({"sid": "blank", "index": 0, "w": 612, "h": 792, "rot": 0, "annots": []})
    curPage = Math.max(0, Math.min(curPage, cur.pages.length - 1))
    if fitMode:
        zoom = fitZoom()
    $("zoom-fit").textContent = Math.round(zoom * 100) + "%"
    if io:
        io.disconnect()
    @arrow
    def _cb1e7n_19(ents):
        @arrow
        def _cb1e7n_20(e):
            if e.isIntersecting:
                renderPage(+e.target.dataset.i)
        return ents.forEach(_cb1e7n_20)
    io = new IntersectionObserver(_cb1e7n_19, {"root": viewer, "rootMargin": "800px 0px"})
    pagesEl.innerHTML = ""
    @arrow
    def _cb1e7n_21(pg, i):
        el = document.createElement("div")
        el.className = "pk-page" + (" current" if (i == curPage) else "")
        el.dataset.i = i
        el.innerHTML = ("<div class=\"pk-sheet\"><canvas></canvas><svg class=\"pk-ink\"></svg><div class=\"pk-ex\"></div><div class=\"pk-annots\"></div></div><div class=\"pk-pnum\">" + (i + 1)) + "</div>"
        pagesEl.appendChild(el)
        sizePage(i)
        renderLayer(i)
        io.observe(el)
    cur.pages.forEach(_cb1e7n_21)
    buildThumbs()
    updateInfo()
    showExisting()
def sizePage(i):
    pg = cur.pages[i]
    el = pagesEl.children[i]
    dw, dh = dims(pg)
    el.style.width = (dw * zoom) + "px"
    el.style.height = (dh * zoom) + "px"
    sh = el.firstChild
    sh.style.width = (pg.w * zoom) + "px"
    sh.style.height = (pg.h * zoom) + "px"
    sh.style.left = (((dw - pg.w) * zoom) / 2) + "px"
    sh.style.top = (((dh - pg.h) * zoom) / 2) + "px"
    sh.style.transform = (("rotate(" + pg.rot) + "deg)") if pg.rot else ""
    sh.querySelector("svg").setAttribute("viewBox", (("0 0 " + pg.w) + " ") + pg.h)
async def drawInto(canvas, pg, scale):
    W = Math.max(1, Math.round(pg.w * scale))
    H = Math.max(1, Math.round(pg.h * scale))
    if (pg.sid == "blank") or (not bytes[pg.sid]):
        canvas.width = W
        canvas.height = H
        const c = canvas.getContext("2d")
        c.fillStyle = "#fff"
        c.fillRect(0, 0, W, H)
        return
    doc = await getPdf(pg.sid)
    page = await doc.getPage(pg.index + 1)
    vp = page.getViewport({"scale": scale, "rotation": 0})
    off = document.createElement("canvas")
    off.width = Math.round(vp.width)
    off.height = Math.round(vp.height)
    await page.render({"canvasContext": off.getContext("2d"), "viewport": vp}).promise
    canvas.width = off.width
    canvas.height = off.height
    canvas.getContext("2d").drawImage(off, 0, 0)
async def renderPage(i):
    if (not cur) or (not cur.pages[i]):
        return
    pg = cur.pages[i]
    canvas = pagesEl.children[i] and pagesEl.children[i].querySelector("canvas")
    if not canvas:
        return
    key = (((zoom + "|") + pg.sid) + "|") + pg.index
    if canvas.dataset.key == key:
        return
    canvas.dataset.key = key
    tok = buildToken
    try:
        const tmp = document.createElement("canvas")
        await drawInto(tmp, pg, zoom * Math.min(window.devicePixelRatio or 1, 2))
        if (tok != buildToken) or (canvas.dataset.key != key):
            return
        canvas.width = tmp.width
        canvas.height = tmp.height
        canvas.getContext("2d").drawImage(tmp, 0, 0)
    except Exception as e:
        if tok == buildToken:
            canvas.dataset.key = ""
            console.error(e)
# Draws the marks of one page!
def renderLayer(i):
    pg = cur.pages[i]
    sheet = pagesEl.children[i].firstChild
    svg = sheet.querySelector("svg")
    box = sheet.querySelector(".pk-annots")
    ink = ""
    html = ""
    z = zoom
    for a in pg.annots:
        const sel = " sel" if (a.id == selId) else ""
        if a.t == "ink":
            if a.kind and AI:
                ink += ("<g>" + AI.strokeSvg({"t": a.kind, "c": a.ic, "w": a.size, "d": AI.pathOf(a.pts)})) + "</g>"
            else:
                ink += f"<path d=\"{inkPath(a.pts)}\" fill=\"none\" stroke=\"{esc(a.color)}\" stroke-width=\"{a.size}\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>"
            const b = inkBounds(a)
            html += f"<div class=\"pk-a ink inkhit{sel}\" data-id=\"{a.id}\" style=\"left:{b.x * z}px;top:{b.y * z}px;width:{b.w * z}px;height:{b.h * z}px\"></div>"
        elif a.t == "text":
            html += ("<div class=\"pk-a text" + String(sel) + "\" data-id=\"" + String(a.id) + "\" style=\"left:" + String(a.x * z) + "px;top:" + String(a.y * z) + "px;" + String(textCss(a, z)) + String(f"transform:rotate({-a.rot}deg)" if a.rot else "") + "\">" + String(kdHtml(a.text)) + "</div>")
        else:
            const inner = f"<img src=\"{a.data}\" alt=\"\">" if (a.t == "img") else ""
            const look = f"background:{esc(a.color)}" if ((a.t == "white") and a.color) else (f"background:{esc(a.color)}" if (a.t == "hl") else (f"border:{a.size * z}px solid {esc(a.color)}" if (a.t == "box") else ""))
            const rot = f"transform:rotate({-a.rot}deg);transform-origin:0 0;" if ((a.t == "img") and a.rot) else ""
            html += ("<div class=\"pk-a " + String(a.t) + String(sel) + "\" data-id=\"" + String(a.id) + "\" style=\"left:" + String(a.x * z) + "px;top:" + String(a.y * z) + "px;width:" + String(a.w * z) + "px;height:" + String(a.h * z) + "px;" + String(rot) + String(look) + "\">" + String(inner) + String("<i class=\"pk-handle\"></i>" if sel else "") + "</div>")
    svg.innerHTML = (AI.DEFS if (AI and regex("<g>", "").test(ink)) else "") + ink
    box.innerHTML = html
def inkPath(pts):
    if not pts.length:
        return ""
    d = (("M" + pts[0][0].toFixed(1)) + " ") + pts[0][1].toFixed(1)
    if pts.length == 1:
        d += "l0.01 0"
    cfor let k = 1; k < pts.length; k += 1:
        d += (("L" + pts[k][0].toFixed(1)) + " ") + pts[k][1].toFixed(1)
    return d
def inkBounds(a):
    x0 = Infinity
    y0 = Infinity
    x1 = -Infinity
    y1 = -Infinity
    for x, y in a.pts:
        x0 = Math.min(x0, x)
        y0 = Math.min(y0, y)
        x1 = Math.max(x1, x)
        y1 = Math.max(y1, y)
    const pad = ((a.size * 3) + 10) if a.kind else ((a.size / 2) + 3)
    # (Annotate inks glow and shine past their line)
    return {"x": x0 - pad, "y": y0 - pad, "w": (x1 - x0) + (pad * 2), "h": (y1 - y0) + (pad * 2)}
# ---------- Thumbnails ----------
def buildThumbs():
    tok = buildToken
    @arrow
    def _cb1e7n_22(pg, i):
        dw, dh = dims(pg)
        s = 110 / Math.max(dw, dh * 0.78)
        return ("<div class=\"pk-thumb" + String(" current" if (i == curPage) else "") + String(" picked" if picked.has(i) else "") + "\" data-i=\"" + String(i) + "\" draggable=\"true\" title=\"Page " + String(i + 1) + " (drag to reorder, Ctrl+click to pick several)\">") + ("<div class=\"pk-thumb-box\" style=\"height:" + String(Math.round(dh * s)) + "px\"><canvas style=\"width:" + String(Math.round(pg.w * s)) + "px;height:" + String(Math.round(pg.h * s)) + "px;transform:translate(-50%,-50%)" + String(f" rotate({pg.rot}deg)" if pg.rot else "") + "\"></canvas></div><span>" + String(i + 1) + "</span></div>")
    thumbsEl.innerHTML = cur.pages.map(_cb1e7n_22).join("")
    @arrow
    async def _cb1e7n_23():
        cfor let i = 0; i < cur.pages.length; i += 1:
            if tok != buildToken:
                return
            const c = thumbsEl.children[i] and thumbsEl.children[i].querySelector("canvas")
            if not c:
                return
            const pg = cur.pages[i]
            const [dw, dh] = dims(pg)
            try:
                await drawInto(c, pg, (110 / Math.max(dw, dh * 0.78)) * 1.5)
            except Exception as e:
                pass
    _cb1e7n_23()
def setCurrent(i, scroll):
    if not cur:
        return
    curPage = Math.max(0, Math.min(i, cur.pages.length - 1))
    [*pagesEl.children].forEach(lambda el, k: el.classList.toggle("current", k == curPage))
    @arrow
    def _cb1e7n_24(el, k):
        el.classList.toggle("current", k == curPage)
        el.classList.toggle("picked", picked.has(k))
    [*thumbsEl.children].forEach(_cb1e7n_24)
    if scroll:
        scrollToPage(curPage)
    th = thumbsEl.children[curPage]
    if th:
        const r = th.getBoundingClientRect()
        const b = thumbsEl.getBoundingClientRect()
        if (r.top < b.top) or (r.bottom > b.bottom):
            th.scrollIntoView({"block": "nearest"})
    updateInfo()
# While a jump is gliding, the scroll watcher must not re-pick the pages passing by!
scrollLockUntil = 0
def scrollToPage(i):
    el = pagesEl.children[i]
    if not el:
        return
    scrollLockUntil = Date.now() + 900
    viewer.scrollTo({"top": el.offsetTop - 16, "behavior": "smooth"})
    el.classList.remove("pk-flash")
    js(r"""void el.offsetWidth;""")
    el.classList.add("pk-flash")
@arrow
def _cb1e7n_25():
    if (not cur) or (Date.now() < scrollLockUntil):
        return
    mid = viewer.scrollTop + (viewer.clientHeight / 3)
    best = curPage
    cfor let k = 0; k < pagesEl.children.length; k += 1:
        const el = pagesEl.children[k]
        if el.offsetTop <= mid:
            best = k
        else:
            break
    if best != curPage:
        setCurrent(best, False)
viewer.addEventListener("scroll", _cb1e7n_25, {"passive": True})
@arrow
def _cb1e7n_26(e):
    t = e.target.closest(".pk-thumb")
    if not t:
        return
    i = +t.dataset.i
    if e.ctrlKey or e.metaKey:
        picked.delete(i) if picked.has(i) else picked.add(i)
        if not picked.size:
            picked.add(i)
    elif e.shiftKey:
        const a = Math.min(i, curPage)
        const b = Math.max(i, curPage)
        picked = new Set()
        cfor let k = a; k <= b; k += 1:
            picked.add(k)
    else:
        picked = new Set([i])
    setCurrent(i, True)
thumbsEl.addEventListener("click", _cb1e7n_26)
dragFrom = -1
@arrow
def _cb1e7n_27(e):
    t = e.target.closest(".pk-thumb")
    if not t:
        return
    dragFrom = +t.dataset.i
    e.dataTransfer.effectAllowed = "move"
    e.dataTransfer.setData("text/plain", "peeker-page")
thumbsEl.addEventListener("dragstart", _cb1e7n_27)
@arrow
def _cb1e7n_28(e):
    if dragFrom < 0:
        return
    e.preventDefault()
    [*thumbsEl.children].forEach(lambda c: c.classList.remove("drop-before"))
    t = e.target.closest(".pk-thumb")
    if t:
        t.classList.add("drop-before")
thumbsEl.addEventListener("dragover", _cb1e7n_28)
@arrow
def _cb1e7n_29(e):
    if dragFrom < 0:
        return
    e.preventDefault()
    e.stopPropagation()
    t = e.target.closest(".pk-thumb")
    to = (+t.dataset.i) if t else cur.pages.length
    from_ = dragFrom
    dragFrom = -1
    if (to == from_) or (to == (from_ + 1)):
        rebuildThumbsOnly()
        return
    pushUndo()
    const [moved] = cur.pages.splice(from_, 1)
    if to > from_:
        to -= 1
    cur.pages.splice(to, 0, moved)
    curPage = to
    picked = new Set([to])
    rebuild()
    save()
    toast(((("Moved page " + (from_ + 1)) + " to ") + (to + 1)) + "!")
thumbsEl.addEventListener("drop", _cb1e7n_29)
@arrow
def _cb1e7n_30():
    dragFrom = -1
    [*thumbsEl.children].forEach(lambda c: c.classList.remove("drop-before"))
thumbsEl.addEventListener("dragend", _cb1e7n_30)
def rebuildThumbsOnly():
    [*thumbsEl.children].forEach(lambda c: c.classList.remove("drop-before"))
# ---------- Page tools ----------
def pickedPages():
    return [*picked].sort(lambda a, b: a - b) if (picked.size > 1) else [curPage]
@arrow
def _cb1e7n_31(e):
    b = e.target.closest("[data-page]")
    if (not b) or (not cur):
        return
    act = b.dataset.page
    list = pickedPages()
    pushUndo()
    if (act == "rotl") or (act == "rotr"):
        @arrow
        def _cb1e7n_32(i):
            const p = cur.pages[i]
            p.rot = (p.rot + (90 if (act == "rotr") else 270)) % 360
        list.forEach(_cb1e7n_32)
        toast("Rotated!")
    elif act == "del":
        if list.length >= cur.pages.length:
            undoStack.pop()
            toast("A PDF needs at least one page!")
            return
        for i in [*list].reverse():
            cur.pages.splice(i, 1)
        picked = new Set()
        toast(((("Deleted " + list.length) + " page") + ("" if (list.length == 1) else "s")) + "!")
    elif (act == "up") or (act == "down"):
        const i = curPage
        const j = (i - 1) if (act == "up") else (i + 1)
        if (j < 0) or (j >= cur.pages.length):
            undoStack.pop()
            return
        js(r"""[cur.pages[i], cur.pages[j]] = [cur.pages[j], cur.pages[i]];""")
        curPage = j
        picked = new Set([j])
    elif act == "dup":
        const copy = JSON.parse(JSON.stringify(cur.pages[curPage]))
        @arrow
        def _cb1e7n_33(a):
            a.id = uid()
        copy.annots.forEach(_cb1e7n_33)
        cur.pages.splice(curPage + 1, 0, copy)
        curPage += 1
        toast("Duplicated!")
    elif act == "blank":
        const p = cur.pages[curPage]
        cur.pages.splice(curPage + 1, 0, {"sid": "blank", "index": 0, "w": p.w if p else 612, "h": p.h if p else 792, "rot": p.rot if p else 0, "annots": []})
        curPage += 1
        toast("Blank page added!")
    rebuild()
    save()
    setCurrent(curPage, (act != "rotl") and (act != "rotr"))
$("pagebar").addEventListener("click", _cb1e7n_31)
# ---------- Tools + styles ----------
def setTool(t):
    if t == "img":
        $("file-img").click()
        return
    if t == "sign":
        openSign()
        return
    tool = t
    document.body.dataset.tool = t
    document.querySelectorAll("#tools [data-tool]").forEach(lambda b: b.classList.toggle("active", b.dataset.tool == t))
    if t != "select":
        select(None)
    renderStyle()
    showExisting()
def styleKey():
    a = selected()
    if a and style[a.t]:
        # a picked text mark shows its own font settings
        if a.t == "text":
            style.text.font = a.font or "sans"
            @arrow
            def _cb1e7n_34(f):
                style.text[f] = not (not a[f])
            FMT.forEach(_cb1e7n_34)
        return a.t
    return tool if style[tool] else "text"
def renderStyle():
    k = styleKey()
    s = style[k]
    # the Draw tool's ink: a plain pen, or one of Bitbook's Annotate inks (which use the 13 Annotate colors)
    kindSel = $("ink-kind")
    sa = selected()
    kind = ((sa.kind or "plain") if (sa and (sa.t == "ink")) else style.ink.kind) if (k == "ink") else "plain"
    if kindSel:
        kindSel.hidden = (k != "ink") or (not AI)
        if AI and (not kindSel.options.length):
            kindSel.innerHTML = (("<option value=\"plain\">Plain pen</option><optgroup label=\"Annotate inks\">" + AI.INKS.map(lambda n: f"<option value=\"{n[0]}\">{esc(n[1])}</option>").join("")) + "</optgroup>") + AI.PACKS.map(lambda pk: (f"<optgroup label=\"{esc(pk[1])}\">" + pk[2].map(lambda st: f"<option value=\"{st[0]}\">{esc(st[1])}</option>").join("")) + "</optgroup>").join("")
        kindSel.value = kind
    if (kind != "plain") and AI:
        const ic = sa.ic if ((sa and (sa.t == "ink")) and sa.kind) else style.ink.ic
        $("swatches").innerHTML = AI.COLORS.map(lambda c: ("<button class=\"swatch" + String(" on" if (c[0] == ic) else "") + "\" data-acolor=\"" + String(c[0]) + "\" style=\"background:linear-gradient(180deg," + String(c[3]) + "," + String(c[1]) + ")\" title=\"" + String(c[0]) + "\"></button>")).join("")
    else:
        $("swatches").innerHTML = COLORS.map(lambda c: ("<button class=\"swatch" + String(" on" if (c == s.color) else "") + "\" data-color=\"" + String(c) + "\" style=\"background:" + String(c) + "\" title=\"" + String(c) + "\"></button>")).join("")
    inp = $("size-input")
    inp.disabled = k == "hl"
    inp.value = "" if (k == "hl") else s.size
    $("size-label").textContent = "Text size" if (k == "text") else ("Size" if (k == "hl") else "Line")
    # the font controls belong to text only
    t = style.text
    $("font-group").hidden = k != "text"
    $("font-select").value = t.font
    @arrow
    def _cb1e7n_35(b):
        on = not (not t[b.dataset.fmt])
        b.classList.toggle("on", on)
        b.setAttribute("aria-pressed", String(on))
    document.querySelectorAll("#font-group [data-fmt]").forEach(_cb1e7n_35)
# font, bold, italic, underline and strike: for new text, and for the selected text mark
def setTextStyle(key, value):
    style.text[key] = value
    a = selected()
    if a and (a.t == "text"):
        pushUndo()
        a[key] = value
        refreshMark()
        save()
    renderStyle()
$("font-select").addEventListener("change", lambda: setTextStyle("font", $("font-select").value))
@arrow
def _cb1e7n_36(e):
    b = e.target.closest("[data-fmt]")
    if b:
        setTextStyle(b.dataset.fmt, not style.text[b.dataset.fmt])
$("font-group").addEventListener("click", _cb1e7n_36)
@arrow
def _cb1e7n_37(e):
    b = e.target.closest("[data-tool]")
    if b:
        setTool(b.dataset.tool)
$("tools").addEventListener("click", _cb1e7n_37)
@arrow
def _cb1e7n_38(e):
    ac = e.target.closest("[data-acolor]")
    if ac:
        style.ink.ic = ac.dataset.acolor
        const a = selected()
        if (a and (a.t == "ink")) and a.kind:
            pushUndo()
            a.ic = ac.dataset.acolor
            refreshMark()
            save()
        renderStyle()
        return
    b = e.target.closest("[data-color]")
    if not b:
        return
    k = styleKey()
    style[k].color = b.dataset.color
    const a = selected()
    if a and (a.t == k):
        pushUndo()
        a.color = b.dataset.color
        refreshMark()
        save()
    renderStyle()
$("swatches").addEventListener("click", _cb1e7n_38)
@arrow
def _cb1e7n_39():
    v = $("ink-kind").value
    style.ink.kind = v
    # each Annotate ink starts at its own usual width (the Line box can change it)
    if (v != "plain") and AI:
        style.ink.size = Math.round(AI.BASE[v] or 6)
    else:
        style.ink.size = 3
    a = selected()
    if a and (a.t == "ink"):
        pushUndo()
        if v == "plain":
            del a.kind
            del a.ic
        else:
            a.kind = v
            a.ic = a.ic or style.ink.ic
        a.size = style.ink.size
        refreshMark()
        save()
    renderStyle()
$("ink-kind").addEventListener("change", _cb1e7n_39)
@arrow
def _cb1e7n_40():
    k = styleKey()
    v = Math.max(1, Math.min(96, parseFloat($("size-input").value) or style[k].size))
    style[k].size = v
    a = selected()
    if a and (a.t == k):
        pushUndo()
        a.size = v
        refreshMark()
        save()
$("size-input").addEventListener("change", _cb1e7n_40)
def findMark(id):
    if (not cur) or (not id):
        return None
    cfor let i = 0; i < cur.pages.length; i += 1:
        const a = cur.pages[i].annots.find(lambda x: x.id == id)
        if a:
            return {"a": a, "i": i}
    return None
def selected():
    f = findMark(selId)
    return f and f.a
def select(id):
    if id == selId:
        return
    old = findMark(selId)
    selId = id
    if old:
        renderLayer(old.i)
    now = findMark(id)
    if now and ((not old) or (now.i != old.i)):
        renderLayer(now.i)
    renderStyle()
    updateInfo()
def refreshMark():
    f = findMark(selId)
    if f:
        renderLayer(f.i)
def deleteSelected():
    f = findMark(selId)
    if not f:
        return
    pushUndo()
    cur.pages[f.i].annots = cur.pages[f.i].annots.filter(lambda a: a.id != selId)
    selId = None
    renderLayer(f.i)
    save()
    renderStyle()
    toast("Mark deleted!")
# ---------- Pointer work on the pages ----------
# Screen point -> the page's own unrotated frame (points, top-left origin)!
def localPoint(pageEl, e):
    pg = cur.pages[+pageEl.dataset.i]
    r = pageEl.getBoundingClientRect()
    dx = e.clientX - (r.left + (r.width / 2))
    dy = e.clientY - (r.top + (r.height / 2))
    a = (pg.rot * Math.PI) / 180
    c = Math.cos(a)
    s = Math.sin(a)
    lx = (dx * c) + (dy * s)
    ly = ((-dx) * s) + (dy * c)
    return {"x": (lx + ((pg.w * zoom) / 2)) / zoom, "y": (ly + ((pg.h * zoom) / 2)) / zoom}
drag = None
@arrow
def _cb1e7n_41(e):
    if (not cur) or (e.button != 0):
        return
    pageEl = e.target.closest(".pk-page")
    if not pageEl:
        return
    if e.target.closest("[contenteditable]"):
        return
    # clicking away always finishes the text being typed
    typing = pagesEl.querySelector("[contenteditable]")
    if typing:
        typing.blur()
    i = +pageEl.dataset.i
    pg = cur.pages[i]
    if i != curPage:
        picked = new Set([i])
        setCurrent(i, False)
    p = localPoint(pageEl, e)
    markEl = e.target.closest(".pk-a")
    if (tool == "edit") and (not markEl):
        const hit = e.target.closest(".pk-ex-hit")
        if hit:
            e.preventDefault()
            takeExisting(i, hit.dataset.k)
            return
    if ((tool == "select") or (tool == "edit")) or (((tool == "text") and markEl) and markEl.classList.contains("text")):
        if not markEl:
            select(None)
            return
        const id = markEl.dataset.id
        if (tool == "text") or ((tool == "edit") and markEl.classList.contains("text")):
            editText(i, id)
            e.preventDefault()
            return
        select(id)
        const a = selected()
        drag = {"kind": "resize" if e.target.classList.contains("pk-handle") else "move", "i": i, "pageEl": pageEl, "start": p, "orig": JSON.parse(JSON.stringify(a)), "a": a, "moved": False}
        e.preventDefault()
        return
    e.preventDefault()
    if tool == "text":
        pushUndo()
        const t = style.text
        const a = {"id": uid(), "t": "text", "x": p.x, "y": p.y - (t.size * 0.6), "size": t.size, "color": t.color, "font": t.font, "bold": t.bold, "italic": t.italic, "underline": t.underline, "strike": t.strike, "text": "", "rot": pg.rot, "fresh": True}
        pg.annots.push(a)
        renderLayer(i)
        editText(i, a.id)
        return
    if tool == "ink":
        const a = {"id": uid(), "t": "ink", "pts": [[p.x, p.y]], "color": style.ink.color, "size": style.ink.size}
        if (style.ink.kind != "plain") and AI:
            a.kind = style.ink.kind
            a.ic = style.ink.ic
        pushUndo()
        pg.annots.push(a)
        drag = {"kind": "ink", "i": i, "pageEl": pageEl, "a": a}
        renderLayer(i)
        return
    if ((tool == "hl") or (tool == "box")) or (tool == "white"):
        const d = document.createElement("div")
        d.className = "pk-draft"
        pageEl.firstChild.appendChild(d)
        drag = {"kind": "rect", "i": i, "pageEl": pageEl, "start": p, "el": d, "end": p}
pagesEl.addEventListener("pointerdown", _cb1e7n_41)
@arrow
def _cb1e7n_42(e):
    if not drag:
        return
    p = localPoint(drag.pageEl, e)
    if drag.kind == "ink":
        const last = drag.a.pts[drag.a.pts.length - 1]
        if Math.hypot(p.x - last[0], p.y - last[1]) > 0.8:
            drag.a.pts.push([+p.x.toFixed(2), +p.y.toFixed(2)])
            renderLayer(drag.i)
    elif drag.kind == "rect":
        drag.end = p
        const x = Math.min(drag.start.x, p.x)
        const y = Math.min(drag.start.y, p.y)
        Object.assign(drag.el.style, {"left": (x * zoom) + "px", "top": (y * zoom) + "px", "width": (Math.abs(p.x - drag.start.x) * zoom) + "px", "height": (Math.abs(p.y - drag.start.y) * zoom) + "px"})
    elif (drag.kind == "move") or (drag.kind == "resize"):
        const dx = p.x - drag.start.x
        const dy = p.y - drag.start.y
        if (not drag.moved) and ((Math.hypot(dx, dy) * zoom) < 2):
            return
        if not drag.moved:
            pushUndo()
            drag.moved = True
        const a = drag.a
        const o = drag.orig
        if drag.kind == "move":
            if a.t == "ink":
                js(r"""a.pts = o.pts.map(([x, y]) => [x + dx, y + dy]);""")
            else:
                a.x = o.x + dx
                a.y = o.y + dy
        else:
            # resize in the mark's own frame (pictures can be turned with their page)!
            const r = ((a.rot or 0) * Math.PI) / 180
            const c = Math.cos(r)
            const s = Math.sin(r)
            const lx = (dx * c) - (dy * s)
            const ly = (dx * s) + (dy * c)
            if (a.t == "img") and (not e.shiftKey):
                const k = Math.max(0.05, (o.w + lx) / o.w)
                a.w = o.w * k
                a.h = o.h * k
            else:
                a.w = Math.max(4, o.w + lx)
                a.h = Math.max(4, o.h + ly)
        renderLayer(drag.i)
window.addEventListener("pointermove", _cb1e7n_42)
@arrow
def _cb1e7n_43():
    if not drag:
        return
    d = drag
    drag = None
    pg = cur.pages[d.i]
    if d.kind == "ink":
        save()
        updateInfo()
        return
    if d.kind == "rect":
        d.el.remove()
        const x = Math.min(d.start.x, d.end.x)
        const y = Math.min(d.start.y, d.end.y)
        const w = Math.abs(d.end.x - d.start.x)
        const h = Math.abs(d.end.y - d.start.y)
        if (w < 3) or (h < 3):
            return
        pushUndo()
        const a = {"id": uid(), "t": tool, "x": x, "y": y, "w": w, "h": h}
        if tool == "hl":
            a.color = style.hl.color
        if tool == "box":
            a.color = style.box.color
            a.size = style.box.size
        pg.annots.push(a)
        renderLayer(d.i)
        save()
        return
    if d.moved:
        save()
window.addEventListener("pointerup", _cb1e7n_43)
@arrow
def _cb1e7n_44(e):
    m = e.target.closest(".pk-a.text")
    if m and (tool == "select"):
        editText(+e.target.closest(".pk-page").dataset.i, m.dataset.id)
pagesEl.addEventListener("dblclick", _cb1e7n_44)
def editText(i, id):
    el = pagesEl.children[i].querySelector((".pk-a[data-id=\"" + id) + "\"]")
    f = findMark(id)
    if (not el) or (not f):
        return
    a = f.a
    before = a.text
    selId = id
    el.classList.add("sel")
    # while typing, the Keydown shows as written; it turns into chips again when you click away
    el.textContent = a.text
    try:
        el.contentEditable = "plaintext-only"
    except Exception as e:
        el.contentEditable = "true"
    if el.contentEditable != "plaintext-only":
        el.contentEditable = "true"
    el.focus()
    range = document.createRange()
    range.selectNodeContents(el)
    range.collapse(False)
    s = getSelection()
    s.removeAllRanges()
    s.addRange(range)
    @arrow
    def _cb1e7n_45():
        el.removeEventListener("blur", finish)
        text = el.innerText.replace(regex(" ", "g"), " ").replace(regex("\\n$", ""), "")
        page = cur.pages[i]
        if not text.trim():
            if (not a.fresh) or before:
                pushUndo()
            else:
                undoStack.pop()
            page.annots = page.annots.filter(lambda x: x.id != id)
            selId = None
        elif (((a.orig != undefined) and (text == a.orig)) and (a.x == a.ox)) and (a.y == a.oy):
            # nothing changed: the line stays exactly as it was in the PDF
            undoStack.pop()
            page.annots = page.annots.filter(lambda x: (x.id != id) and (x.id != a.cover))
            page.ex = (page.ex or []).filter(lambda k: k != a.exKey)
            selId = None
        elif text != before:
            if not a.fresh:
                pushUndo()
            a.text = text
        del a.fresh
        renderLayer(i)
        save()
        renderStyle()
        updateInfo()
        showExisting()
    finish = _cb1e7n_45
    el.addEventListener("blur", finish)
    @arrow
    def _cb1e7n_46(ev):
        if ev.key == "Escape":
            ev.preventDefault()
            el.blur()
        ev.stopPropagation()
    el.addEventListener("keydown", _cb1e7n_46)
# ---------- Edit what is already in the PDF ----------
# The Edit tool outlines every line of text and every picture that is already on the page. Click one and it becomes a mark you can
# change: a cover in the paper's color goes over the original, and a text mark (same size, font and color) or a picture takes its place.
# A page's text, read piece by piece (older browsers cannot loop over pdf.js's streams, so this reads the stream by hand)
async def textContentOf(page):
    reader = page.streamTextContent().getReader()
    items = []
    styles = {}
    cfor ; ; :
        const r = await reader.read()
        if r.done:
            break
        for it in r.value.items:
            items.push(it)
        Object.assign(styles, r.value.styles)
    return {"items": items, "styles": styles}
exCache = new Map()
def existingOf(pg):
    if (pg.sid == "blank") or (not bytes[pg.sid]):
        return Promise.resolve([])
    key = (pg.sid + "|") + pg.index
    if not exCache.has(key):
        @arrow
        async def _cb1e7n_47():
            lib = await loadPdfjs()
            doc = await getPdf(pg.sid)
            page = await doc.getPage(pg.index + 1)
            vp = page.getViewport({"scale": 1, "rotation": 0})
            out = []
            # lines of text: pieces on the same baseline that sit side by side belong together
            let tc
            try:
                tc = await textContentOf(page)
            except Exception as e:
                console.warn("Peeker: reading the text failed", e)
                tc = {"items": [], "styles": {}}
            runs = []
            @arrow
            def _cb1e7n_48(it):
                if not it.str:
                    return
                tr = lib.Util.transform(vp.transform, it.transform)
                size = Math.hypot(tr[0], tr[1])
                if ((size < 3) or (Math.abs(tr[1]) > (size * 0.15))) or (Math.abs(tr[2]) > (size * 0.6)):
                    return
                # straight text only
                runs.push({"str": it.str, "x": tr[4], "base": tr[5], "size": size, "w": Math.max(0, it.width), "font": it.fontName})
            tc.items.forEach(_cb1e7n_48)
            runs.sort(lambda a, b: (Math.round(a.base) - Math.round(b.base)) or (a.x - b.x))
            lines = []
            ln = None
            @arrow
            def _cb1e7n_49(r):
                if ((ln and (Math.abs(r.base - ln.base) < (ln.size * 0.3))) and ((r.x - ln.end) < (ln.size * 1.5))) and ((r.x - ln.end) > (-ln.size)):
                    const gap = r.x - ln.end
                    ln.text += (" " if (((gap > (ln.size * 0.18)) and (not regex("\\s$", "").test(ln.text))) and (not regex("^\\s", "").test(r.str))) else "") + r.str
                    ln.end = Math.max(ln.end, r.x + r.w)
                else:
                    ln = {"text": r.str, "x": r.x, "base": r.base, "size": r.size, "end": r.x + r.w, "font": r.font}
                    lines.push(ln)
            runs.forEach(_cb1e7n_49)
            @arrow
            def _cb1e7n_50(l, n):
                text = l.text.replace(regex("\\s+$", ""), "")
                if not text.trim():
                    return
                name = ""
                try:
                    const fo = page.commonObjs.get(l.font) if page.commonObjs.has(l.font) else None
                    name = (fo and fo.name) or ""
                except Exception as e:
                    # the font is not loaded yet
                    pass
                fam = (tc.styles[l.font] and tc.styles[l.font].fontFamily) or ""
                font = "mono" if (regex("mono|courier|consol|menlo", "i").test(name) or (fam == "monospace")) else ("serif" if ((regex("times|serif|georgia|garamond|minion|roman|palatino|book", "i").test(name) and (not regex("sans", "i").test(name))) or (fam == "serif")) else "sans")
                out.push({"key": "t" + n, "kind": "text", "text": text, "x": l.x, "base": l.base, "size": l.size, "y": l.base - (l.size * 0.92), "w": Math.max(4, l.end - l.x), "h": l.size * 1.2, "font": font, "bold": regex("bold|black|heavy|semibold|demi", "i").test(name), "italic": regex("italic|oblique", "i").test(name)})
            lines.forEach(_cb1e7n_50)
            # pictures: where the page paints an image, found by following the page's drawing steps
            let ol
            try:
                ol = await page.getOperatorList()
            except Exception as e:
                console.warn("Peeker: getOperatorList failed", (e and e.stack) or e)
                return out
            O = lib.OPS
            isImg = new Set([O.paintImageXObject, O.paintInlineImageXObject, O.paintImageMaskXObject, O.paintJpegXObject].filter(lambda v: v != undefined))
            ctm = [1, 0, 0, 1, 0, 0]
            stack = []
            n = 0
            cfor let k = 0; k < ol.fnArray.length; k += 1:
                const fn = ol.fnArray[k]
                const args = ol.argsArray[k]
                if fn == O.save:
                    stack.push(ctm.slice())
                elif fn == O.restore:
                    if stack.length:
                        ctm = stack.pop()
                elif fn == O.transform:
                    ctm = lib.Util.transform(ctm, args)
                elif fn == O.paintFormXObjectBegin:
                    stack.push(ctm.slice())
                    if args and args[0]:
                        ctm = lib.Util.transform(ctm, args[0])
                elif fn == O.paintFormXObjectEnd:
                    if stack.length:
                        ctm = stack.pop()
                elif isImg.has(fn):
                    const m = lib.Util.transform(vp.transform, ctm)
                    const pts = [[0, 0], [1, 0], [0, 1], [1, 1]].map(lambda p: [((m[0] * p[0]) + (m[2] * p[1])) + m[4], ((m[1] * p[0]) + (m[3] * p[1])) + m[5]])
                    const x0 = Math.min(*pts.map(lambda p: p[0]))
                    const x1 = Math.max(*pts.map(lambda p: p[0]))
                    const y0 = Math.min(*pts.map(lambda p: p[1]))
                    const y1 = Math.max(*pts.map(lambda p: p[1]))
                    const w = x1 - x0
                    const h = y1 - y0
                    if ((w < 6) or (h < 6)) or ((w * h) > ((vp.width * vp.height) * 0.9)):
                        continue
                    js(r"""out.push({ key: 'i' + (n++), kind: 'img', x: x0, y: y0, w, h });""")
            return out
        @arrow
        def _cb1e7n_51(e):
            exCache.delete(key)
            console.warn("Peeker could not read the page for editing:", e)
            return []
        exCache.set(key, _cb1e7n_47().catch(_cb1e7n_51))
    return exCache.get(key)
exToken = 0
async def showExisting():
    js(r"""const tok = ++exToken;""")
    declare tok
    if not cur:
        return
    cfor let i = 0; i < cur.pages.length; i += 1:
        const box = pagesEl.children[i] and pagesEl.children[i].querySelector(".pk-ex")
        if not box:
            continue
        if tool != "edit":
            box.innerHTML = ""
            continue
        const pg = cur.pages[i]
        const items = await existingOf(pg)
        if (tok != exToken) or (tool != "edit"):
            return
        const used = pg.ex or []
        box.innerHTML = items.filter(lambda it: not used.includes(it.key)).map(lambda it: ("<div class=\"pk-ex-hit " + String(it.kind) + "\" data-k=\"" + String(it.key) + "\" title=\"" + String("Click to edit this text" if (it.kind == "text") else "Click to move, resize or delete this picture") + "\" style=\"left:" + String((it.x * zoom) - 1) + "px;top:" + String((it.y * zoom) - 1) + "px;width:" + String((it.w * zoom) + 2) + "px;height:" + String((it.h * zoom) + 2) + "px\"></div>")).join("")
# The paper color around a spot (the edge of its box) and the ink color inside it (the pixel that differs most)
def sampleColors(canvas, px, it):
    c = canvas.getContext("2d")
    x0 = Math.max(0, Math.floor((it.x - 3) * px))
    y0 = Math.max(0, Math.floor((it.y - 3) * px))
    x1 = Math.min(canvas.width, Math.ceil(((it.x + it.w) + 3) * px))
    y1 = Math.min(canvas.height, Math.ceil(((it.y + it.h) + 3) * px))
    w = x1 - x0
    h = y1 - y0
    if (w < 2) or (h < 2):
        return {"bg": "#ffffff", "fg": "#111111"}
    d = c.getImageData(x0, y0, w, h).data
    @arrow
    def _cb1e7n_52(x, y):
        o = ((y * w) + x) * 4
        return [d[o], d[o + 1], d[o + 2]]
    at = _cb1e7n_52
    edge = []
    cfor let x = 0; x < w; x += 1:
        edge.push(at(x, 0), at(x, h - 1))
    cfor let y = 0; y < h; y += 1:
        edge.push(at(0, y), at(w - 1, y))
    med = lambda k: edge.map(lambda p: p[k]).sort(lambda a, b: a - b)[edge.length >> 1]
    bg = [med(0), med(1), med(2)]
    best = None
    bd = -1
    cfor let y = 1; y < (h - 1); y += 1:
        cfor let x = 1; x < (w - 1); x += 1:
            const p = at(x, y)
            const dist = (Math.abs(p[0] - bg[0]) + Math.abs(p[1] - bg[1])) + Math.abs(p[2] - bg[2])
            if dist > bd:
                bd = dist
                best = p
    hx = lambda p: "#" + p.map(lambda v: v.toString(16).padStart(2, "0")).join("")
    return {"bg": hx(bg), "fg": hx(best) if ((bd > 60) and best) else "#111111"}
async def takeExisting(i, key):
    pg = cur.pages[i]
    it = (await existingOf(pg)).find(lambda x: x.key == key)
    if (not it) or (pg.ex or []).includes(key):
        return
    await renderPage(i)
    canvas = pagesEl.children[i].querySelector("canvas")
    px = canvas.width / pg.w
    col = sampleColors(canvas, px, it)
    pushUndo()
    js(r"""(pg.ex = pg.ex || []).push(key);""")
    cover = {"id": uid(), "t": "white", "x": it.x - 1, "y": it.y - 1, "w": it.w + 2, "h": it.h + 2, "color": col.bg}
    pg.annots.push(cover)
    if it.kind == "text":
        const a = {"id": uid(), "t": "text", "x": it.x, "y": it.base - (it.size * 0.94), "size": +it.size.toFixed(1), "color": col.fg, "font": it.font, "bold": it.bold, "italic": it.italic, "underline": False, "strike": False, "text": it.text, "rot": 0, "orig": it.text, "cover": cover.id, "exKey": key}
        a.ox = a.x
        a.oy = a.y
        pg.annots.push(a)
        renderLayer(i)
        editText(i, a.id)
    else:
        const c = document.createElement("canvas")
        c.width = Math.max(1, Math.round(it.w * px))
        c.height = Math.max(1, Math.round(it.h * px))
        c.getContext("2d").drawImage(canvas, it.x * px, it.y * px, it.w * px, it.h * px, 0, 0, c.width, c.height)
        const a = {"id": uid(), "t": "img", "data": c.toDataURL("image/png"), "rot": 0, "x": it.x, "y": it.y, "w": it.w, "h": it.h, "cover": cover.id}
        pg.annots.push(a)
        selId = a.id
        renderLayer(i)
        save()
        updateInfo()
        renderStyle()
        toast("Picture ready! Drag it, pull the dot to resize, or press Delete to remove it!")
    showExisting()
# ---------- Pictures + signatures ----------
def placeImage(dataUrl, natW, natH, label):
    if not cur:
        return
    i = curPage
    pg = cur.pages[i]
    const [dw] = dims(pg)
    w = Math.min(200 if (label == "sign") else 260, dw * 0.6)
    h = (w * natH) / natW
    # centre of the page as the reader sees it, in the page's own frame
    a = {"id": uid(), "t": "img", "data": dataUrl, "rot": pg.rot, "w": w, "h": h}
    r = (pg.rot * Math.PI) / 180
    c = Math.cos(r)
    s = Math.sin(r)
    # the picture's own frame is turned by -rot; put its centre on the page centre
    cx = pg.w / 2
    cy = pg.h / 2
    hx = w / 2
    hy = h / 2
    a.x = cx - ((hx * c) + (hy * s))
    a.y = cy - (((-hx) * s) + (hy * c))
    pushUndo()
    pg.annots.push(a)
    setTool("select")
    select(a.id)
    renderLayer(i)
    save()
    scrollToPage(i)
    toast("Signature placed! Drag it where it belongs!" if (label == "sign") else "Picture placed! Drag it, or pull the dot to resize!")
def toPng(src):
    @arrow
    def _cb1e7n_53(res, rej):
        im = new Image()
        @arrow
        def _cb1e7n_54():
            max = 1600
            k = Math.min(1, max / Math.max(im.naturalWidth, im.naturalHeight))
            c = document.createElement("canvas")
            c.width = Math.round(im.naturalWidth * k)
            c.height = Math.round(im.naturalHeight * k)
            c.getContext("2d").drawImage(im, 0, 0, c.width, c.height)
            jpg = regex("^data:image\\/jpe?g", "i").test(src)
            res({"data": c.toDataURL("image/jpeg" if jpg else "image/png", 0.9), "w": c.width, "h": c.height})
        im.onload = _cb1e7n_54
        im.onerror = rej
        im.src = src
    return new Promise(_cb1e7n_53)
@arrow
async def _cb1e7n_55(e):
    f = e.target.files[0]
    e.target.value = ""
    if (not f) or (not cur):
        return
    @arrow
    def _cb1e7n_56(r):
        fr = new FileReader()
        fr.onload = lambda: r(fr.result)
        fr.readAsDataURL(f)
    url = await new Promise(_cb1e7n_56)
    try:
        const p = await toPng(url)
        placeImage(p.data, p.w, p.h, "img")
    except Exception as err:
        toast("Could not read that picture!")
$("file-img").addEventListener("change", _cb1e7n_55)
pad = $("sign-pad")
padInk = []
def openSign():
    if not cur:
        toast("Open a PDF first!")
        return
    padInk = []
    drawPad()
    $("sign-modal").hidden = False
def drawPad():
    c = pad.getContext("2d")
    c.clearRect(0, 0, pad.width, pad.height)
    c.strokeStyle = "#cfd6e4"
    c.lineWidth = 1.5
    c.beginPath()
    c.moveTo(30, 160)
    c.lineTo(pad.width - 30, 160)
    c.stroke()
    c.strokeStyle = "#13213f"
    c.lineWidth = 3.2
    c.lineCap = "round"
    c.lineJoin = "round"
    for s in padInk:
        c.beginPath()
        js(r"""s.forEach(([x, y], k) => (k ? c.lineTo(x, y) : c.moveTo(x, y)));""")
        c.stroke()
def padPt(e):
    r = pad.getBoundingClientRect()
    return [((e.clientX - r.left) * pad.width) / r.width, ((e.clientY - r.top) * pad.height) / r.height]
@arrow
def _cb1e7n_57(e):
    pad.setPointerCapture(e.pointerId)
    padInk.push([padPt(e)])
    drawPad()
pad.addEventListener("pointerdown", _cb1e7n_57)
@arrow
def _cb1e7n_58(e):
    if e.buttons and padInk.length:
        padInk[padInk.length - 1].push(padPt(e))
        drawPad()
pad.addEventListener("pointermove", _cb1e7n_58)
@arrow
def _cb1e7n_59():
    padInk = []
    drawPad()
$("sign-clear").onclick = _cb1e7n_59
@arrow
def _cb1e7n_60():
    $("sign-modal").hidden = True
$("sign-cancel").onclick = _cb1e7n_60
@arrow
def _cb1e7n_61():
    if not padInk.length:
        toast("Draw a signature first!")
        return
    x0 = Infinity
    y0 = Infinity
    x1 = -Infinity
    y1 = -Infinity
    js(r"""padInk.flat().forEach(([x, y]) => { x0 = Math.min(x0, x); y0 = Math.min(y0, y); x1 = Math.max(x1, x); y1 = Math.max(y1, y); });""")
    m = 6
    w = Math.ceil((x1 - x0) + (m * 2))
    h = Math.ceil((y1 - y0) + (m * 2))
    c = document.createElement("canvas")
    c.width = w * 2
    c.height = h * 2
    g = c.getContext("2d")
    g.scale(2, 2)
    g.translate(m - x0, m - y0)
    g.strokeStyle = "#13213f"
    g.lineWidth = 3.2
    g.lineCap = "round"
    g.lineJoin = "round"
    for s in padInk:
        g.beginPath()
        js(r"""s.forEach(([x, y], k) => (k ? g.lineTo(x, y) : g.moveTo(x, y)));""")
        g.stroke()
    $("sign-modal").hidden = True
    placeImage(c.toDataURL("image/png"), w, h, "sign")
$("sign-ok").onclick = _cb1e7n_61
# ---------- Side panel: Find + Forms ----------
textCache = new Map()
def openPanel(title, html):
    $("panel-title").textContent = title
    $("panel-body").innerHTML = html
    $("panel").hidden = False
    if fitMode:
        @arrow
        def _cb1e7n_62():
            zoom = fitZoom()
            rebuild()
        setTimeout(_cb1e7n_62, 0)
def closePanel():
    was = not $("panel").hidden
    $("panel").hidden = True
    if (was and cur) and fitMode:
        zoom = fitZoom()
        rebuild()
$("panel-close").onclick = closePanel
async def pageText(pg):
    if (pg.sid == "blank") or (not bytes[pg.sid]):
        return ""
    key = (pg.sid + ":") + pg.index
    if not textCache.has(key):
        const doc = await getPdf(pg.sid)
        const tc = await textContentOf(await doc.getPage(pg.index + 1))
        textCache.set(key, tc.items.map(lambda it: it.str + ("\n" if it.hasEOL else "")).join("").replace(regex("\\s+", "g"), " "))
    return textCache.get(key)
def openFind():
    if not cur:
        return
    openPanel("Find text", "<input class=\"aero-input\" id=\"find-q\" placeholder=\"Type a word and press Enter!\" autocomplete=\"off\"><div id=\"find-out\" class=\"pk-note\">Searches the words on every page!</div>")
    q = $("find-q")
    q.focus()
    @arrow
    def _cb1e7n_63(e):
        if e.key == "Enter":
            runFind(q.value)
        e.stopPropagation()
    q.addEventListener("keydown", _cb1e7n_63)
async def runFind(q):
    out = $("find-out")
    q = q.trim()
    if not q:
        return
    out.innerHTML = "Searching…"
    needle = q.toLowerCase()
    hits = []
    total = 0
    cfor let i = 0; i < cur.pages.length; i += 1:
        let text = ""
        try:
            text = await pageText(cur.pages[i])
        except Exception as e:
            pass
        const low = text.toLowerCase()
        let at = low.indexOf(needle)
        let n = 0
        let first = at
        while at >= 0:
            n += 1
            at = low.indexOf(needle, at + needle.length)
        if n:
            total += n
            const a = Math.max(0, first - 40)
            const b = Math.min(text.length, (first + needle.length) + 40)
            const snip = (((esc(text.slice(a, first)) + "<mark>") + esc(text.slice(first, first + needle.length))) + "</mark>") + esc(text.slice(first + needle.length, b))
            hits.push(("<button class=\"pk-hit\" data-i=\"" + String(i) + "\"><b>Page " + String(i + 1) + "</b> · " + String(n) + " match" + String("" if (n == 1) else "es") + "<br>" + String("…" if a else "") + String(snip) + String("…" if (b < text.length) else "") + "</button>"))
    out.innerHTML = (("<div class=\"pk-note\">" + String(total) + " match" + String("" if (total == 1) else "es") + " on " + String(hits.length) + " page" + String("" if (hits.length == 1) else "s") + "!</div>") + hits.join("")) if hits.length else "No matches! (Scanned pages have pictures instead of words.)"
    @arrow
    def _cb1e7n_64(e):
        const b = e.target.closest(".pk-hit")
        if b:
            picked = new Set([+b.dataset.i])
            setCurrent(+b.dataset.i, True)
    out.onclick = _cb1e7n_64
formDocs = new Map()
# sid -> pdf-lib PDFDocument (read only, for listing fields)
async def openForms():
    if not cur:
        return
    openPanel("Fill forms", "<div class=\"pk-note\">Loading the form fields…</div>")
    let lib
    try:
        lib = await loadPdfLib()
    except Exception as e:
        $("panel-body").innerHTML = ("<div class=\"pk-note\">" + esc(why(e))) + "</div>"
        return
    used = [*new Set(cur.pages.map(lambda p: p.sid).filter(lambda s: (s != "blank") and bytes[s]))]
    html = ""
    for sid in used:
        try:
            if not formDocs.has(sid):
                formDocs.set(sid, await lib.PDFDocument.load(bytes[sid], {"ignoreEncryption": True}))
            const fields = formDocs.get(sid).getForm().getFields()
            js(r"""const vals = (cur.forms[sid] = cur.forms[sid] || {});""")
            declare vals
            for f in fields:
                const name = f.getName()
                const kind = f.constructor.name
                const k = (esc(sid) + "\" data-field=\"") + esc(name)
                if f instanceof lib.PDFTextField:
                    const v = vals[name] if (vals[name] != undefined) else (f.getText() or "")
                    html += f"<label class=\"pk-field\"><span>{esc(name)}</span><input class=\"aero-input\" data-sid=\"{k}\" value=\"{esc(v)}\"></label>"
                elif f instanceof lib.PDFCheckBox:
                    const v = vals[name] if (vals[name] != undefined) else f.isChecked()
                    html += ("<label class=\"pk-field pk-check\"><input type=\"checkbox\" data-sid=\"" + String(k) + "\"" + String(" checked" if v else "") + "><span>" + String(esc(name)) + "</span></label>")
                elif ((f instanceof lib.PDFDropdown) or (f instanceof lib.PDFRadioGroup)) or (f instanceof lib.PDFOptionList):
                    const opts = f.getOptions()
                    const curV = vals[name] if (vals[name] != undefined) else ([].concat(f.getSelected() if f.getSelected else [])[0] or "")
                    html += ("<label class=\"pk-field\"><span>" + String(esc(name)) + "</span><select class=\"aero-input\" data-sid=\"" + String(k) + "\"><option value=\"\">(none)</option>" + String(opts.map(lambda o: ("<option" + String(" selected" if (o == curV) else "") + ">" + String(esc(o)) + "</option>")).join("")) + "</select></label>")
                else:
                    js(r"""void kind;""")
        except Exception as e:
            console.error(e)
    $("panel-body").innerHTML = ("<div class=\"pk-note\">Type your answers! They get written into the PDF (and flattened) when you press Save PDF!</div>" + html) if html else "<div class=\"pk-note\">This PDF has no fillable fields! Use the Text tool to type anywhere instead!</div>"
    @arrow
    def _cb1e7n_65(e):
        el = e.target.closest("[data-field]")
        if not el:
            return
        const sid = el.dataset.sid
        const name = el.dataset.field
        cur.forms[sid] = cur.forms[sid] or {}
        cur.forms[sid][name] = el.checked if (el.type == "checkbox") else el.value
        save()
    $("panel-body").oninput = _cb1e7n_65
    $("panel-body").onchange = $("panel-body").oninput
# ---------- Saving a real PDF ----------
def hex(lib, c):
    m = regex("^#?([0-9a-f]{6})$", "i").exec(c or "") or [0, "111111"]
    n = parseInt(m[1], 16)
    return lib.rgb(((n >> 16) & 255) / 255, ((n >> 8) & 255) / 255, (n & 255) / 255)
def loadH2i():
    if window.htmlToImage:
        return Promise.resolve(window.htmlToImage)
    @arrow
    def _cb1e7n_66():
        raise new EngineError("Peeker could not download html-to-image, which saves Keydown text! Check your internet connection!")
    return H2I_URLS.reduce(lambda p, u: p.catch(lambda: loadScript(u)), Promise.reject(new Error("start"))).then(lambda: window.htmlToImage).catch(_cb1e7n_66)
# A Keydown text mark becomes a sharp picture (4x), with a little room around it for glows and shadows
# Firefox outlines a thick stroke's curves coarsely at tight turns (a hand-drawn star's points came out as
# polygons in the saved PDF), but it draws round joins between straight pieces perfectly! So the smooth path
# is split into tiny straight pieces (about a quarter point long) before it is drawn for the PDF
def densePath(d, step):
    out = []
    x = 0
    y = 0
    let m
    re = regex("([MLQl])([^MLQl]*)", "g")
    at = lambda px, py: (px.toFixed(2) + " ") + py.toFixed(2)
    js(r"""while ((m = re.exec(String(d)))) {
        const v = (m[2].match(/-?\d*\.?\d+/g) || []).map(Number);
        if (m[1] === 'M') { x = v[0]; y = v[1]; out.push('M' + at(x, y)); }
        else if (m[1] === 'L') { x = v[0]; y = v[1]; out.push('L' + at(x, y)); }
        else if (m[1] === 'l') { x += v[0]; y += v[1]; out.push('L' + at(x, y)); }
        else if (m[1] === 'Q') {
            const [cx, cy, ex, ey] = v;
            const n = Math.max(1, Math.ceil((Math.hypot(cx - x, cy - y) + Math.hypot(ex - cx, ey - cy)) / step));
            for (let i = 1; i <= n; i++) {
                const t = i / n, u = 1 - t;
                out.push('L' + at(u * u * x + 2 * u * t * cx + t * t * ex, u * u * y + 2 * u * t * cy + t * t * ey));
            }
            x = ex; y = ey;
        }
    }""")
    return out.join("")
# a quarter point per piece, coarser for very long strokes so the path stays a sane size
def inkStep(pts):
    len = 0
    cfor let k = 1; k < pts.length; k += 1:
        len += Math.hypot(pts[k][0] - pts[k - 1][0], pts[k][1] - pts[k - 1][1])
    return Math.max(0.25, len / 9000)
# An Annotate ink stroke as a sharp picture (4 pixels per point), drawn by the same code that shows it on the page
async def rasterInk(a):
    b = inkBounds(a)
    S = Math.max(1, Math.min(4, 6000 / Math.max(b.w, b.h)))
    # The inks' glow + shadow filters cover a huge area (12000 x 40000) so they never clip on the page, but at
    # 4x that is far past what browsers render at full quality: Firefox drops the blur and others can blur
    # coarsely, so the saved stroke looked hard-edged and "low poly"! Here they (and the Outline Pill's mask) cover just this stroke's box
    fit = lambda s: s.replace(regex("x=\"-4000\" y=\"-4000\" width=\"12000\" height=\"40000\"", "g"), ((((((("x=\"" + b.x) + "\" y=\"") + b.y) + "\" width=\"") + b.w) + "\" height=\"") + b.h) + "\"")
    svg = ((((((((((((((("<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"" + Math.ceil(b.w * S)) + "\" height=\"") + Math.ceil(b.h * S)) + "\" viewBox=\"") + b.x) + " ") + b.y) + " ") + b.w) + " ") + b.h) + "\">") + fit(AI.DEFS)) + "<g>") + fit(AI.strokeSvg({"t": a.kind, "c": a.ic, "w": a.size, "d": densePath(AI.pathOf(a.pts), inkStep(a.pts))}))) + "</g></svg>"
    url = URL.createObjectURL(new Blob([svg], {"type": "image/svg+xml"}))
    try:
        const img = new Image()
        img.src = url
        await img.decode()
        const c = document.createElement("canvas")
        c.width = Math.ceil(b.w * S)
        c.height = Math.ceil(b.h * S)
        c.getContext("2d").drawImage(img, 0, 0, c.width, c.height)
        const blob = await new Promise(lambda res: c.toBlob(res, "image/png"))
        return {"png": new Uint8Array(await blob.arrayBuffer()), "x": b.x, "y": b.y, "w": b.w, "h": b.h}
    finally:
        URL.revokeObjectURL(url)
RASTER_PAD = 8
# Safari's engine (WebKit: Safari, and the Mac and Linux desktop apps) gets two things wrong in html-to-image's
# snapshot: an SVG picture inside it (the round glossy ends of the Gel Underline and Gel Strike bars) loses its
# own gradients and turns black, and soft outer shadows (gel highlights, Gel Box, Gel Orbs) become gray slabs
# beside the mark! So in WebKit the throwaway copy gets those SVGs as PNGs and its shadows as drop-shadow filters
WEBKIT = regex("AppleWebKit", "").test(navigator.userAgent) and (not regex("Chrome|Chromium|CriOS|Edg", "").test(navigator.userAgent))
@arrow
def _cb1e7n_67(s):
    out = []
    d = 0
    part = ""
    for ch in s:
        if ch == "(":
            d += 1
        elif ch == ")":
            d -= 1
        if (ch == ",") and (not d):
            out.push(part.trim())
            part = ""
        else:
            part += ch
    if part.trim():
        out.push(part.trim())
    return out
splitTop = _cb1e7n_67
async def svgToPng(url, w, h):
    img = new Image()
    img.src = url
    await img.decode()
    c = document.createElement("canvas")
    c.width = Math.max(1, Math.round(w))
    c.height = Math.max(1, Math.round(h))
    c.getContext("2d").drawImage(img, 0, 0, c.width, c.height)
    return c.toDataURL("image/png")
async def webkitSafe(root):
    for n in [root, *root.querySelectorAll("*")]:
        const cs = getComputedStyle(n)
        if regex("data:image\\/svg\\+xml", "").test(cs.backgroundImage):
            const sizes = splitTop(cs.backgroundSize)
            const fs = parseFloat(cs.fontSize) or 16
            const layers = []
            for i, layer in splitTop(cs.backgroundImage).entries():
                const m = regex("^url\\(\"(data:image\\/svg\\+xml.*)\"\\)$", "").exec(layer)
                if not m:
                    layers.push(layer)
                    continue
                const sz = ((sizes[i] or sizes[0]) or "").split(regex("\\s+", "")).map(parseFloat)
                # 8 pixels per CSS pixel: still sharp after the 4x snapshot
                try:
                    layers.push(("url(\"" + (await svgToPng(m[1], (sz[0] or fs) * 8, ((sz[1] or sz[0]) or fs) * 8))) + "\")")
                except Exception as e:
                    layers.push(layer)
            n.style.backgroundImage = layers.join(", ")
        if cs.boxShadow and (cs.boxShadow != "none"):
            const sh = splitTop(cs.boxShadow)
            const inset = sh.filter(lambda s: regex("\\binset\\b", "").test(s))
            const outer = sh.filter(lambda s: not regex("\\binset\\b", "").test(s))
            if not outer.length:
                continue
            n.style.boxShadow = inset.join(", ") if inset.length else "none"
            @arrow
            def _cb1e7n_68(s):
                col = (s.match(regex("rgba?\\([^)]*\\)|#[0-9a-f]{3,8}\\b", "i")) or ["rgba(0, 0, 0, 0.2)"])[0]
                return ((("drop-shadow(" + col) + " ") + s.replace(col, "").trim().split(regex("\\s+", "")).slice(0, 3).join(" ")) + ")"
            n.style.filter = outer.map(_cb1e7n_68).join(" ")
# Firefox paints every CSS gradient in a snapshot as one flat color (its first one) once the snapshot is drawn
# 3x or bigger, so gel highlights lost their fade! Pictures still scale fine there, so in Firefox each linear or
# radial gradient of the throwaway copy is painted on a canvas (4 pixels per CSS pixel) and put back as a PNG
FIREFOX = regex("Firefox\\/", "").test(navigator.userAgent)
toRgba = lambda c: c.replace(regex("color\\(srgb ([\\d.e-]+) ([\\d.e-]+) ([\\d.e-]+)(?: \\/ ([\\d.e-]+%?))?\\)", "g"), lambda _, r, g, b, al: ((((((("rgba(" + Math.round(r * 255)) + ", ") + Math.round(g * 255)) + ", ") + Math.round(b * 255)) + ", ") + (1 if (al == undefined) else ((parseFloat(al) / 100) if regex("%$", "").test(al) else al))) + ")")
# "red 20%", "red 0% 50%", "red" or a bare hint "40%" -> [{ c, p }] (p: a fraction, null when left out; hints are skipped)
def gradStops(parts, len):
    pos = lambda v: (parseFloat(v) / 100) if regex("%$", "").test(v) else (parseFloat(v) / len)
    stops = []
    for s in parts:
        const m = regex("^(.*?\\))?\\s*([^()]*)$", "").exec(s.trim())
        const col = (m and m[1]) or s.trim().split(regex("\\s+", ""))[0]
        const rest = (m[2] if (m and m[1]) else s.trim().split(regex("\\s+", "")).slice(1).join(" ")).trim().split(regex("\\s+", "")).filter(Boolean)
        if regex("^-?[\\d.]", "").test(col):
            continue
        if not rest.length:
            stops.push({"c": col, "p": None})
        rest.forEach(lambda r: stops.push({"c": col, "p": pos(r)}))
    if not stops.length:
        return stops
    if stops[0].p is null:
        stops[0].p = 0
    if stops[stops.length - 1].p is null:
        stops[stops.length - 1].p = 1
    cfor let i = 1, last = 0; i < stops.length; i += 1:
        if stops[i].p is null:
            continue
        cfor let j = last + 1; j < i; j += 1:
            stops[j].p = stops[last].p + (((stops[i].p - stops[last].p) * (j - last)) / (i - last))
        stops[i].p = Math.max(stops[i].p, stops[last].p)
        last = i
    return stops
def paintGradient(layer, w, h):
    m = regex("^(linear|radial)-gradient\\((.*)\\)$", "").exec(layer.trim())
    if ((not m) or (w < 1)) or (h < 1):
        return None
    S = Math.min(4, 4096 / Math.max(w, h))
    c = document.createElement("canvas")
    c.width = Math.max(1, Math.round(w * S))
    c.height = Math.max(1, Math.round(h * S))
    x = c.getContext("2d")
    x.scale(c.width / w, c.height / h)
    parts = splitTop(toRgba(m[2]))
    let g
    if m[1] == "linear":
        let ang = 180
        const first = parts[0]
        const deg = regex("^(-?[\\d.]+)(deg|turn|rad|grad)$", "").exec(first)
        if deg:
            ang = parseFloat(deg[1]) * {"deg": 1, "turn": 360, "rad": 180 / Math.PI, "grad": 0.9}[deg[2]]
            parts = parts.slice(1)
        elif regex("^to ", "").test(first):
            const d = first.slice(3)
            const tb = (-1) if regex("top", "").test(d) else (1 if regex("bottom", "").test(d) else 0)
            const lr = (-1) if regex("left", "").test(d) else (1 if regex("right", "").test(d) else 0)
            ang = ((Math.atan2(lr * h, (-tb) * w) * 180) / Math.PI) if (tb and lr) else {"0,-1": 0, "1,0": 90, "0,1": 180, "-1,0": 270}[(lr + ",") + tb]
            parts = parts.slice(1)
        const r = (ang * Math.PI) / 180
        const sx = Math.sin(r)
        const sy = -Math.cos(r)
        const L = Math.abs(w * sx) + Math.abs(h * sy)
        g = x.createLinearGradient((w / 2) - ((sx * L) / 2), (h / 2) - ((sy * L) / 2), (w / 2) + ((sx * L) / 2), (h / 2) + ((sy * L) / 2))
        gradStops(parts, L).forEach(lambda s: g.addColorStop(Math.min(1, Math.max(0, s.p)), s.c))
        x.fillStyle = g
        x.fillRect(0, 0, w, h)
    else:
        let cx = w / 2
        let cy = h / 2
        let circle = False
        let size = "farthest-corner"
        let rx = None
        let ry = None
        const first = parts[0]
        if (not regex("^(rgba?|hsla?|#|transparent)", "").test(first)) and regex("^(circle|ellipse|closest|farthest|at |-?[\\d.])", "").test(first):
            parts = parts.slice(1)
            const [shape, at] = first.split(regex("\\s*\\bat\\b\\s*", ""))
            const coord = lambda v, len: 0 if ((v == "left") or (v == "top")) else (len if ((v == "right") or (v == "bottom")) else ((len / 2) if (v == "center") else (((parseFloat(v) / 100) * len) if regex("%$", "").test(v) else parseFloat(v))))
            if at:
                let [px, py] = at.trim().split(regex("\\s+", ""))
                if (px == "top") or (px == "bottom"):
                    px, py = [py or "center", px]
                cx = coord(px, w)
                cy = coord(py or "center", h)
            circle = regex("circle", "").test(shape)
            const kw = regex("(closest|farthest)-(side|corner)", "").exec(shape)
            if kw:
                size = kw[0]
            const lens = (shape or "").split(regex("\\s+", "")).filter(lambda v: regex("^-?[\\d.]", "").test(v))
            if lens.length:
                rx = ((parseFloat(lens[0]) / 100) * w) if regex("%$", "").test(lens[0]) else parseFloat(lens[0])
                ry = (((parseFloat(lens[1]) / 100) * h) if regex("%$", "").test(lens[1]) else parseFloat(lens[1])) if lens[1] else rx
        if rx is null:
            const dx = [cx, w - cx]
            const dy = [cy, h - cy]
            const pick = Math.min if regex("closest", "").test(size) else Math.max
            if regex("side", "").test(size):
                rx = pick(*dx)
                ry = pick(*dy)
                if circle:
                    rx = ry = pick(rx, ry)
            else:
                const ex = pick(*dx)
                const ey = pick(*dy)
                if circle:
                    rx = ry = Math.hypot(ex, ey)
                else:
                    rx = ex * Math.SQRT2
                    ry = ey * Math.SQRT2
        rx = Math.max(rx, 0.01)
        ry = Math.max(ry, 0.01)
        x.translate(cx, cy)
        x.scale(1, ry / rx)
        g = x.createRadialGradient(0, 0, 0, 0, 0, rx)
        gradStops(parts, rx).forEach(lambda s: g.addColorStop(Math.min(1, Math.max(0, s.p)), s.c))
        x.fillStyle = g
        x.fillRect(-cx, ((-cy) * rx) / ry, w, (h * rx) / ry)
    return c.toDataURL("image/png")
def firefoxSafe(root):
    for n in [root, *root.querySelectorAll("*")]:
        const cs = getComputedStyle(n)
        if not regex("(^|[\\s,])(linear|radial)-gradient\\(", "").test(cs.backgroundImage):
            continue
        const rect = n.getClientRects()[0]
        if not rect:
            continue
        # the gradient fills the padding box unless background-size says otherwise
        const bw = (rect.width - parseFloat(cs.borderLeftWidth)) - parseFloat(cs.borderRightWidth)
        const bh = (rect.height - parseFloat(cs.borderTopWidth)) - parseFloat(cs.borderBottomWidth)
        const sizes = splitTop(cs.backgroundSize)
        const layers = splitTop(cs.backgroundImage)
        const outSizes = []
        @arrow
        def _cb1e7n_69(layer, i):
            sz = (sizes[i % sizes.length] or "auto").split(regex("\\s+", ""))
            outSizes.push(sizes[i % sizes.length] or "auto")
            if not regex("^(linear|radial)-gradient\\(", "").test(layer):
                return layer
            # a length, a percentage or a calc() of them, like calc(100% - 4.1px)
            @arrow
            def _cb1e7n_70(v, box):
                if (v == undefined) or (v == "auto"):
                    return box
                t = 0
                @arrow
                def _cb1e7n_71(term):
                    const n = parseFloat(term)
                    if not isNaN(n):
                        t += ((n / 100) * box) if regex("%$", "").test(term) else n
                v.replace(regex("calc\\(|\\)", "g"), "").replace(regex("\\s*([+-])\\s+", "g"), " $1").split(regex("\\s+", "")).forEach(_cb1e7n_71)
                return t
            dim = _cb1e7n_70
            if (sz[0] == "cover") or (sz[0] == "contain"):
                sz[0] = sz[1] = "auto"
            w = dim(sz[0], bw)
            h = dim("auto" if (sz[1] == undefined) else sz[1], bh)
            png = None
            try:
                png = paintGradient(layer, w, h)
            except Exception as e:
                png = None
            if not png:
                return layer
            # an auto size becomes 100% so each line of a wrapped highlight still gets the whole fade
            if (sz[0] == "auto") or (sz[0] == undefined):
                outSizes[i] = "100% 100%"
            return ("url(\"" + png) + "\")"
        n.style.backgroundImage = layers.map(_cb1e7n_69).join(", ")
        n.style.backgroundSize = outSizes.join(", ")
# Chips like the Rim family fade through colors the browser writes as color(srgb r g b / alpha). Snapshots in some browsers cannot read that
# form, so the fill (a whole gradient!) went missing: every such color on the throwaway copy is written as plain rgba() first
def srgbSafe(root):
    for n in [root, *root.querySelectorAll("*")]:
        const cs = getComputedStyle(n)
        if regex("color\\(srgb", "").test(cs.backgroundImage):
            n.style.backgroundImage = toRgba(cs.backgroundImage)
        if regex("color\\(srgb", "").test(cs.boxShadow):
            n.style.boxShadow = toRgba(cs.boxShadow)
        if regex("color\\(srgb", "").test(cs.textShadow):
            n.style.textShadow = toRgba(cs.textShadow)
        if regex("color\\(srgb", "").test(cs.color):
            n.style.color = toRgba(cs.color)
        @arrow
        def _cb1e7n_72(side):
            v = cs[("border" + side) + "Color"]
            if regex("color\\(srgb", "").test(v):
                n.style[("border" + side) + "Color"] = toRgba(v)
        ["Top", "Right", "Bottom", "Left"].forEach(_cb1e7n_72)
async def rasterText(a):
    h2i = await loadH2i()
    host = document.createElement("div")
    host.style.cssText = f"position:fixed;left:0;top:0;z-index:-9999;pointer-events:none;padding:{RASTER_PAD}px;background:transparent;"
    el = document.createElement("div")
    el.className = "pk-a text"
    el.style.cssText = "position:static;" + textCss(a, 1)
    el.innerHTML = kdHtml(a.text)
    host.appendChild(el)
    document.body.appendChild(host)
    try:
        # Unique Styles load their style sheet the first time they are used: wait for it
        const us = document.getElementById("kd-unique-styles")
        cfor let k = 0; (us and (not us.sheet)) and (k < 60); k += 1:
            await new Promise(lambda r: setTimeout(r, 50))
        if document.fonts and document.fonts.ready:
            await document.fonts.ready
        const opts = {"pixelRatio": 4, "skipFonts": True, "width": host.offsetWidth, "height": host.offsetHeight}
        # WebKit loads the pictures inside a snapshot only after the first one is drawn, so it draws twice
        srgbSafe(host)
        if WEBKIT:
            await webkitSafe(host)
            await h2i.toPng(host, opts)
        if FIREFOX:
            firefoxSafe(host)
        const png = await h2i.toPng(host, opts)
        return {"png": png, "w": host.offsetWidth, "h": host.offsetHeight, "plain": el.innerText}
    finally:
        host.remove()
async def buildPdf(indices):
    lib = await loadPdfLib()
    js(r"""const { PDFDocument, StandardFonts, degrees, BlendMode, LineCapStyle } = lib;""")
    declare PDFDocument, StandardFonts, degrees, BlendMode, LineCapStyle
    out = await PDFDocument.create()
    fontCache = {}
    @arrow
    async def _cb1e7n_73(name):
        return js("(fontCache[name] = fontCache[name] || await out.embedFont(StandardFonts[name]))")
    embed = _cb1e7n_73
    font = await embed("Helvetica")
    srcs = new Map()
    images = new Map()
    @arrow
    async def _cb1e7n_74(sid):
        if not srcs.has(sid):
            const d = await PDFDocument.load(bytes[sid], {"ignoreEncryption": True})
            if d.isEncrypted:
                raise new Error("encrypted")
            const vals = cur.forms[sid]
            if vals and Object.keys(vals).length:
                const form = d.getForm()
                for name, v in Object.entries(vals):
                    try:
                        const f = form.getField(name)
                        if f instanceof lib.PDFTextField:
                            f.setText(String(v))
                        elif f instanceof lib.PDFCheckBox:
                            f.check() if v else f.uncheck()
                        elif v and (((f instanceof lib.PDFDropdown) or (f instanceof lib.PDFRadioGroup)) or (f instanceof lib.PDFOptionList)):
                            f.select(String(v))
                    except Exception as e:
                        console.warn("field", name, e)
                try:
                    form.flatten()
                except Exception as e:
                    console.warn(e)
            srcs.set(sid, d)
        return srcs.get(sid)
    src = _cb1e7n_74
    # Helvetica only knows Latin letters, so anything else becomes "?"!
    @arrow
    def _cb1e7n_76(t, f):
        @arrow
        def _cb1e7n_77(ch):
            if ch == "\n":
                return ch
            try:
                (f or font).encodeText(ch)
                return ch
            except Exception as e:
                return "?"
        return [*t].map(_cb1e7n_77).join("")
    safe = _cb1e7n_76
    for i in indices:
        const pg = cur.pages[i]
        let page
        if (pg.sid == "blank") or (not bytes[pg.sid]):
            page = out.addPage([pg.w, pg.h])
        else:
            const [cp] = await out.copyPages(await src(pg.sid), [pg.index])
            page = out.addPage(cp)
        page.setRotation(degrees(pg.rot))
        const cb = {"x": 0, "y": 0, "width": pg.w, "height": pg.h} if (pg.sid == "blank") else page.getCropBox()
        const X = lambda x: cb.x + x
        const Y = lambda y: (cb.y + cb.height) - y
        for a in pg.annots:
            if a.t == "hl":
                page.drawRectangle({"x": X(a.x), "y": Y(a.y + a.h), "width": a.w, "height": a.h, "color": hex(lib, a.color), "opacity": 0.42, "blendMode": BlendMode.Multiply})
            elif a.t == "white":
                page.drawRectangle({"x": X(a.x), "y": Y(a.y + a.h), "width": a.w, "height": a.h, "color": hex(lib, a.color) if a.color else lib.rgb(1, 1, 1)})
            elif a.t == "box":
                page.drawRectangle({"x": X(a.x + (a.size / 2)), "y": Y((a.y + a.h) - (a.size / 2)), "width": Math.max(0, a.w - a.size), "height": Math.max(0, a.h - a.size), "borderColor": hex(lib, a.color), "borderWidth": a.size})
            elif (((a.t == "ink") and a.pts.length) and a.kind) and AI:
                const pic = await rasterInk(a)
                const im = await out.embedPng(pic.png)
                page.drawImage(im, {"x": X(pic.x), "y": Y(pic.y + pic.h), "width": pic.w, "height": pic.h, "blendMode": BlendMode.Multiply if (a.kind == "marker") else BlendMode.Normal})
            elif (a.t == "ink") and a.pts.length:
                page.drawSvgPath(inkPath(a.pts), {"x": cb.x, "y": cb.y + cb.height, "borderColor": hex(lib, a.color), "borderWidth": a.size, "borderLineCap": LineCapStyle.Round})
            elif (a.t == "text") and a.text:
                # the mark's own frame, turned with it (CSS rotate(-rot)): right and down, in page points
                const r = ((-(a.rot or 0)) * Math.PI) / 180
                const c = Math.cos(r)
                const sn = Math.sin(r)
                const at = lambda dx, dy: {"x": X((a.x + (dx * c)) - (dy * sn)), "y": Y((a.y + (dx * sn)) + (dy * c))}
                const f = await embed((FONTS[a.font] or FONTS.sans).pdf[(1 if a.bold else 0) + (2 if a.italic else 0)])
                const lh = a.size * 1.2
                const base = a.size * 0.94
                if hasKeydown(a.text) or (safe(a.text, f) != a.text):
                    # Keydown (or letters the standard fonts lack): a picture of the text as it looks, plus invisible real text for search and copy
                    const pic = await rasterText(a)
                    const im = await out.embedPng(pic.png)
                    const bl = at(-RASTER_PAD, pic.h - RASTER_PAD)
                    page.drawImage(im, {"x": bl.x, "y": bl.y, "width": pic.w, "height": pic.h, "rotate": degrees(a.rot or 0)})
                    const o = at(0, base)
                    page.drawText(safe(pic.plain, f), {"x": o.x, "y": o.y, "size": a.size, "font": f, "lineHeight": lh, "opacity": 0, "rotate": degrees(a.rot or 0)})
                else:
                    const o = at(0, base)
                    page.drawText(a.text, {"x": o.x, "y": o.y, "size": a.size, "font": f, "color": hex(lib, a.color), "lineHeight": lh, "rotate": degrees(a.rot or 0)})
                    # underline and strikethrough are real lines under / through each line of text
                    @arrow
                    def _cb1e7n_78(line, k):
                        w = f.widthOfTextAtSize(line, a.size)
                        if not w:
                            return
                        y0 = base + (k * lh)
                        rule = lambda dy: page.drawLine({"start": at(0, y0 + dy), "end": at(w, y0 + dy), "thickness": Math.max(0.5, a.size * 0.06), "color": hex(lib, a.color)})
                        if a.underline:
                            rule(a.size * 0.12)
                        if a.strike:
                            rule((-a.size) * 0.3)
                    a.text.split("\n").forEach(_cb1e7n_78)
            elif a.t == "img":
                let im = images.get(a.data)
                if not im:
                    im = (await out.embedJpg(a.data)) if regex("^data:image\\/jpe?g", "i").test(a.data) else (await out.embedPng(a.data))
                    images.set(a.data, im)
                const r = ((-(a.rot or 0)) * Math.PI) / 180
                const sx = a.x - (a.h * Math.sin(r))
                const sy = a.y + (a.h * Math.cos(r))
                page.drawImage(im, {"x": X(sx), "y": Y(sy), "width": a.w, "height": a.h, "rotate": degrees(a.rot or 0)})
    out.setTitle(cur.name)
    out.setProducer("Peeker (Radii Office)")
    return out.save()
async def download(indices, suffix):
    if not cur:
        return
    toast("Building your PDF…")
    try:
        const data = await buildPdf(indices)
        const url = URL.createObjectURL(new Blob([data], {"type": "application/pdf"}))
        const a = document.createElement("a")
        a.href = url
        a.download = ((cur.name or "document").replace(regex("[\\\\/:*?\"<>|]+", "g"), "_") + suffix) + ".pdf"
        document.body.appendChild(a)
        a.click()
        a.remove()
        setTimeout(lambda: URL.revokeObjectURL(url), 5000)
        toast(("Saved " + a.download) + "!")
    except Exception as e:
        console.error(e)
        toast("Locked PDFs can be viewed but not saved with edits!" if (String(e and e.message) == "encrypted") else ("Saving failed: " + why(e)), 9000)
# ---------- Zoom ----------
def setZoom(z, fit):
    if not cur:
        return
    anchor = viewer.scrollTop / Math.max(1, pagesEl.scrollHeight)
    fitMode = not (not fit)
    zoom = fitZoom() if fit else Math.max(0.25, Math.min(4, z))
    rebuild()
    viewer.scrollTop = anchor * pagesEl.scrollHeight
$("zoom-in").onclick = lambda: setZoom(zoom * 1.2)
$("zoom-out").onclick = lambda: setZoom(zoom / 1.2)
$("zoom-fit").onclick = lambda: setZoom(0, True)
resizeTimer = None
@arrow
def _cb1e7n_79():
    clearTimeout(resizeTimer)
    @arrow
    def _cb1e7n_80():
        if cur and fitMode:
            setZoom(0, True)
    resizeTimer = setTimeout(_cb1e7n_80, 200)
window.addEventListener("resize", _cb1e7n_79)
# ---------- Buttons, files, keys ----------
$("open-btn").onclick = lambda: $("file-open").click()
$("empty-open").onclick = lambda: $("file-open").click()
$("blank-btn").onclick = newBlank
$("merge-btn").onclick = lambda: $("file-merge").click()
$("save-btn").onclick = lambda: download(cur.pages.map(lambda _, i: i), "-edited")
@arrow
def _cb1e7n_81():
    list = pickedPages()
    download(list, ("-page" + (list[0] + 1)) if (list.length == 1) else "-pages")
    if picked.size < 2:
        toast("Tip: Ctrl+click thumbnails to extract several pages!")
$("extract-btn").onclick = _cb1e7n_81
$("forms-btn").onclick = openForms
$("find-btn").onclick = openFind
$("undo-btn").onclick = undo
$("redo-btn").onclick = redo
$("del-mark-btn").onclick = deleteSelected
@arrow
def _cb1e7n_82(e):
    f = [*e.target.files]
    e.target.value = ""
    openFiles(f)
$("file-open").addEventListener("change", _cb1e7n_82)
@arrow
def _cb1e7n_83(e):
    f = e.target.files[0]
    e.target.value = ""
    if f:
        mergeFile(f)
$("file-merge").addEventListener("change", _cb1e7n_83)
@arrow
def _cb1e7n_84(e):
    item = e.target.closest(".doc-item")
    if not item:
        return
    if e.target.closest(".doc-del"):
        deleteDoc(item.dataset.id)
    else:
        openDoc(item.dataset.id)
$("doc-list").addEventListener("click", _cb1e7n_84)
@arrow
def _cb1e7n_85(e):
    if not cur:
        return
    cur.name = e.target.value.trim().slice(0, 120) or "Untitled"
    save()
$("doc-name").addEventListener("input", _cb1e7n_85)
dragDepth = 0
hasFiles = lambda e: e.dataTransfer and [*e.dataTransfer.types].includes("Files")
@arrow
def _cb1e7n_86(e):
    if hasFiles(e):
        dragDepth += 1
        $("drop-veil").classList.add("on")
window.addEventListener("dragenter", _cb1e7n_86)
@arrow
def _cb1e7n_87(e):
    js(r"""if (hasFiles(e) && --dragDepth <= 0) { dragDepth = 0; $('drop-veil').classList.remove('on'); }""")
window.addEventListener("dragleave", _cb1e7n_87)
@arrow
def _cb1e7n_88(e):
    if hasFiles(e):
        e.preventDefault()
window.addEventListener("dragover", _cb1e7n_88)
@arrow
def _cb1e7n_89(e):
    if not hasFiles(e):
        return
    e.preventDefault()
    dragDepth = 0
    $("drop-veil").classList.remove("on")
    openFiles(e.dataTransfer.files)
window.addEventListener("drop", _cb1e7n_89)
@arrow
def _cb1e7n_90(e):
    typing = e.target.closest and e.target.closest("input, textarea, select, [contenteditable]")
    mod = e.ctrlKey or e.metaKey
    if mod and (e.key.toLowerCase() == "s"):
        e.preventDefault()
        if cur:
            $("save-btn").click()
        return
    if mod and (e.key.toLowerCase() == "f"):
        if cur:
            e.preventDefault()
            openFind()
        return
    if typing:
        return
    if mod and (e.key.toLowerCase() == "z"):
        e.preventDefault()
        redo() if e.shiftKey else undo()
        return
    if mod and (e.key.toLowerCase() == "y"):
        e.preventDefault()
        redo()
        return
    if mod and ((e.key == "=") or (e.key == "+")):
        e.preventDefault()
        setZoom(zoom * 1.2)
        return
    if mod and (e.key == "-"):
        e.preventDefault()
        setZoom(zoom / 1.2)
        return
    if mod and (e.key == "0"):
        e.preventDefault()
        setZoom(0, True)
        return
    # Ctrl+B / Ctrl+I / Ctrl+U on a picked text mark
    picked1 = selected()
    if ((mod and picked1) and (picked1.t == "text")) and regex("^[biu]$", "i").test(e.key):
        e.preventDefault()
        const f = {"b": "bold", "i": "italic", "u": "underline"}[e.key.toLowerCase()]
        setTextStyle(f, not style.text[f])
        return
    if mod:
        return
    if ((e.key == "Delete") or (e.key == "Backspace")) and selId:
        e.preventDefault()
        deleteSelected()
        return
    if e.key == "Escape":
        if not $("sign-modal").hidden:
            $("sign-modal").hidden = True
        elif selId:
            select(None)
        else:
            closePanel()
        return
    keys = {"v": "select", "e": "edit", "t": "text", "h": "hl", "d": "ink", "b": "box", "w": "white"}
    if keys[e.key.toLowerCase()] and cur:
        setTool(keys[e.key.toLowerCase()])
        return
    if (cur and ((e.key == "PageDown") or (e.key == "PageUp"))) and (not e.altKey):
        e.preventDefault()
        setCurrent(curPage + (1 if (e.key == "PageDown") else (-1)), True)
document.addEventListener("keydown", _cb1e7n_90)
# ---------- Boot ----------
@arrow
async def _cb1e7n_91():
    setTool("select")
    await renderDocList()
    last = None
    try:
        last = localStorage.getItem("peeker_last")
    except Exception as e:
        pass
    list = await db.list()
    if last and list.some(lambda m: m.id == last):
        await openDoc(last)
    else:
        rebuild()
    @arrow
    def _cb1e7n_92(e):
        $("empty-msg").textContent = why(e)
    loadPdfjs().catch(_cb1e7n_92)
_cb1e7n_91()
# for tests and the console!
window.Peeker = {"openFiles": openFiles, "newBlank": newBlank, "buildPdf": lambda idx: buildPdf(idx or cur.pages.map(lambda _, i: i)), "state": lambda: {"cur": cur, "zoom": zoom, "tool": tool, "selId": selId, "curPage": curPage}, "setTool": setTool, "undo": undo, "redo": redo}
