# radix: js strict wrap
# =====================================================================
# Radii Collab adapter for Omicron! Every CARD is its own synced unit,
# plus one unit for the card order (merged, so two people adding cards
# at once both keep theirs) and one for the page look (accent, width,
# title). Cards redraw one at a time, and a card you're typing in gets
# patched in place so your caret never jumps! Teammates show up as
# glowing card outlines with name tags, and comments ride on the cards!
# =====================================================================
if not window.RadiiCollab or typeof(elementsList) == "undefined":
    return
RC = window.RadiiCollab
root = document.documentElement.style
root.setProperty("--rc-a", "#5ff0db")
root.setProperty("--rc-b", "#00a88f")
root.setProperty("--rc-rim", "#7effeb")
root.setProperty("--rc-glow", "rgba(0, 214, 182, 0.45)")
page = document.getElementById("wysiwyg-page")
scroller = document.getElementById("spreadsheet-container")
widthSel = document.getElementById("canvas-width-select")
TITLE_KEY = "omicron_title"
def clone(o):
    return JSON.parse(JSON.stringify(o))
def title():
    try:
        return localStorage.getItem(TITLE_KEY) or ""
    except Exception as e:
        return ""
def snapshot():
    def map_x(x):
        return String(x.id)
    out = {"order": elementsList.map(map_x), "meta": {"accent": accentColor, "width": widthSel.value if widthSel else "720px", "title": title(), "flex": pageFlex, "code": pageCode}}
    def each_x(x):
        out["b:" + x.id] = x
    elementsList.forEach(each_x)
    return out
def insertMissing(out, list, exists):
    added = False
    def each_id(id, i):
        if out.indexOf(id) != -1 or not exists(id):
            return
        at = 0
        cfor let k = i - 1; k >= 0; k -= 1:
            p = out.indexOf(list[k])
            if p != -1:
                at = p + 1
                break
        out.splice(at, 0, id)
        added = True
    (list or []).forEach(each_id)
    return added
# ---------- Caret keeping (text offsets survive an innerHTML swap!) ----------
def caretOffset(el):
    s = window.getSelection()
    if not s.rangeCount or not el.contains(s.anchorNode):
        return None
    r = s.getRangeAt(0)
    pre = document.createRange()
    pre.selectNodeContents(el)
    pre.setEnd(r.startContainer, r.startOffset)
    return pre.toString().length
def setCaret(el, off):
    w = document.createTreeWalker(el, NodeFilter.SHOW_TEXT)
    let n
    left = off
    while (n := w.nextNode()):
        if left <= n.nodeValue.length:
            const r = document.createRange()
            r.setStart(n, left)
            r.collapse(True)
            const s = window.getSelection()
            s.removeAllRanges()
            s.addRange(r)
            return
        left -= n.nodeValue.length
    const r = document.createRange()
    r.selectNodeContents(el)
    r.collapse(False)
    const s = window.getSelection()
    s.removeAllRanges()
    s.addRange(r)
# Move/insert/remove card DOM to match elementsList, redrawing only what changed!
def reconcile(dirty, all):
    have = {}
    def call_fn_b(b):
        if b.classList.contains("wysiwyg-block"):
            have[b.dataset.id] = b
    [].forEach.call(page.children, call_fn_b)
    active = document.activeElement
    prev = None
    def each_item(item):
        el = have[item.id]
        del have[item.id]
        if el and (all or dirty[item.id]):
            fresh = buildBlock(item)
            if el.contains(active) and active.isContentEditable:
                # Patch the card you're typing in, keeping your caret!
                olds = el.querySelectorAll("[contenteditable=\"true\"]")
                news = fresh.querySelectorAll("[contenteditable=\"true\"]")
                i = [].indexOf.call(olds, active)
                if olds.length == news.length and i != -1 and el.firstElementChild and fresh.firstElementChild and el.firstElementChild.className == fresh.firstElementChild.className:
                    if active.innerHTML != news[i].innerHTML:
                        off = caretOffset(active)
                        active.innerHTML = news[i].innerHTML
                        if off != None:
                            setCaret(active, off)
                    def each_o(o, j):
                        if o != active and o.innerHTML != news[j].innerHTML:
                            o.innerHTML = news[j].innerHTML
                    olds.forEach(each_o)
                    el.firstElementChild.setAttribute("style", fresh.firstElementChild.getAttribute("style") or "")
                    badge(el, item)
                    fresh.remove()
                else:
                    if el.classList.contains("om-cur"):
                        fresh.classList.add("om-cur")
                    el.replaceWith(fresh)
                    el = fresh
            else:
                if el.classList.contains("om-cur"):
                    fresh.classList.add("om-cur")
                el.replaceWith(fresh)
                el = fresh
        if not el:
            el = buildBlock(item)
        want = prev.nextSibling if prev else page.firstChild
        if el != want:
            page.insertBefore(el, want)
        prev = el
    elementsList.forEach(each_item)
    def each_k(k):
        have[k].remove()
    Object.keys(have).forEach(each_k)
def apply(changed, full, lost):
    global accentColor, pageFlex, pageCode, elementsList
    lost = lost or {}
    again = []
    def exists(id):
        return RC.unit("b:" + id) != None
    order = (RC.unit("order") or []).filter(exists)
    a = insertMissing(order, lost.order, exists)
    def map_x_2(x):
        return String(x.id)
    b = False if full else insertMissing(order, elementsList.map(map_x_2), exists)
    if a or b:
        again.push("order")
    byId = {}
    def each_x_2(x):
        byId[x.id] = x
    elementsList.forEach(each_x_2)
    dirty = {}
    def map_id(id):
        k = "b:" + id
        cur = byId[id]
        if cur and not full and not k in changed:
            return cur
        dirty[id] = True
        return clone(RC.unit(k))
    next = order.map(map_id)
    all = not not full
    meta = RC.unit("meta")
    if meta and (full or "meta" in changed):
        if meta.accent and meta.accent != accentColor:
            accentColor = meta.accent
            all = True
            i = document.getElementById("accent-color")
            if i:
                i.value = meta.accent
        if meta.width and widthSel and widthSel.value != meta.width:
            page.style.width = meta.width
            widthSel.value = meta.width
        if meta.flex:
            pageFlex = Object.assign({}, pageFlex, meta.flex)
        if meta.code:
            pageCode = Object.assign({}, pageCode, meta.code)
        applyPageLayout()
        if meta.title != None and meta.title != title():
            try:
                localStorage.setItem(TITLE_KEY, meta.title)
            except Exception as e:
                pass
    elementsList = next
    reconcile(dirty, all)
    saveDoc()
    if window.OfficeShell:
        window.OfficeShell.sync()
    drawSoon()
    return again
# ---------- Sessions + backups ----------
BACKUP = "omicron_collab_backup"
def backup():
    try:
        localStorage.setItem(BACKUP, JSON.stringify({"elementsList": elementsList, "accentColor": accentColor, "width": widthSel.value if widthSel else "", "title": title(), "flex": pageFlex, "code": pageCode}))
        return True
    except Exception as e:
        return False
def hasBackup():
    try:
        return not not localStorage.getItem(BACKUP)
    except Exception as e:
        return False
def restore():
    global elementsList, accentColor
    d = JSON.parse(localStorage.getItem(BACKUP) or "null")
    if not d or not Array.isArray(d.elementsList):
        return
    elementsList = d.elementsList
    accentColor = d.accentColor or accentColor
    if d.title:
        try:
            localStorage.setItem(TITLE_KEY, d.title)
        except Exception as e:
            pass
    if d.width:
        updateCanvasWidth(d.width)
    renderDocument()
    try:
        localStorage.removeItem(BACKUP)
    except Exception as e:
        pass
def begin(mode):
    global elementsList
    if mode == "guest":
        elementsList = []
        renderDocument()
    drawSoon()
# ---------- Presence: glowing card outlines with name tags ----------
def myBlock():
    s = window.getSelection()
    n = s.anchorNode if s.rangeCount else None
    e = n and (n if n.nodeType == 1 else n.parentElement)
    b = e.closest(".wysiwyg-block") if e and page.contains(e) else None
    if b:
        return b
    return page.querySelector(".wysiwyg-block.om-cur")
typing = 0
def cursor():
    b = myBlock()
    return {"b": b.dataset.id, "t": 1 if Date.now() - typing < 2500 else 0} if b else {}
def where(cur):
    if not cur or not cur.b:
        return "Looking around"
    def find_index_x(x):
        return String(x.id) == String(cur.b)
    i = elementsList.findIndex(find_index_x)
    return "Looking around" if i == -1 else ("Typing in card " if cur.t else "On card ") + (i + 1)
layer = None
peersNow = []
drawQ = False
def drawSoon():
    if drawQ:
        return
    drawQ = True
    def frame():
        drawQ = False
        drawCursors(peersNow)
    requestAnimationFrame(frame)
def drawCursors(peers):
    peersNow = peers
    if not layer:
        layer = document.createElement("div")
        layer.className = "rc-cursors om-rc-layer"
        layer.style.cssText = "position:fixed;overflow:hidden;pointer-events:none;z-index:50"
        document.body.appendChild(layer)
    box = scroller.getBoundingClientRect()
    layer.style.left = box.left + "px"
    layer.style.top = box.top + "px"
    layer.style.width = box.width + "px"
    layer.style.height = box.height + "px"
    items = []
    def each_p(p):
        c = p.cur
        if not c or not c.b:
            return
        b = page.querySelector(".wysiwyg-block[data-id=\"" + c.b + "\"]")
        if not b:
            return
        r = b.getBoundingClientRect()
        items.push({"key": p.id, "cls": "rc-box", "style": "left:" + (r.left - box.left - 3) + "px;top:" + (r.top - box.top - 3) + "px;width:" + (r.width + 6) + "px;height:" + (r.height + 6) + "px;border-color:" + p.color + ";box-shadow:0 0 12px " + p.color + "55", "html": "<span class=\"rc-flag\" style=\"background:" + p.color + "\">" + RC.esc(p.name) + (" ✎" if c.t else "") + "</span>"})
    peers.forEach(each_p)
    # Keyed: outlines glide between cards; name tags pop only when someone arrives!
    RC.keyed(layer, items)
def follow(cur):
    if not cur or not cur.b:
        return
    b = page.querySelector(".wysiwyg-block[data-id=\"" + cur.b + "\"]")
    if b:
        b.scrollIntoView({"block": "center", "behavior": "smooth"})
# ---------- Comments ride on the cards ----------
def label(item, i):
    t = String("Picture" if item.type == "image" else item.content or "").replace(regex(r"<[^>]*>", "g"), " ").replace(regex(r"\s+", "g"), " ").trim().split("|")[0]
    return "Card " + (i + 1) + (" · “" + t.slice(0, 24) + ("…" if t.length > 24 else "") + "”" if t else "")
def find(id):
    def find_x(x):
        return String(x.id) == String(id)
    return elementsList.find(find_x)
def redraw(item):
    d = {}
    d[item.id] = True
    reconcile(d, False)
    saveDoc()
def list_2():
    out = []
    def each_item_2(item, i):
        def each_c(c):
            out.push({"id": item.id + "|" + c.id, "where": label(item, i), "items": c.items})
        (item.comments or []).forEach(each_c)
    elementsList.forEach(each_item_2)
    return out
def add_2(text, me):
    b = myBlock()
    item = b and find(b.dataset.id)
    if not item:
        RC.toast("Click a card first, then write your comment!")
        return False
    item.comments = item.comments or []
    item.comments.push({"id": "c" + RC.uid(8), "items": [{"by": me.id, "name": me.name, "text": text, "at": Date.now()}]})
    redraw(item)
    return True
def reply_2(id, text, me):
    p = id.split("|")
    item = find(p[0])
    def find_x_2(x):
        return x.id == p[1]
    c = item and (item.comments or []).find(find_x_2)
    if c:
        c.items.push({"by": me.id, "name": me.name, "text": text, "at": Date.now()})
        redraw(item)
def resolve_2(id):
    p = id.split("|")
    item = find(p[0])
    if item:
        def keep_x(x):
            return x.id != p[1]
        item.comments = (item.comments or []).filter(keep_x)
        if not item.comments.length:
            del item.comments
        redraw(item)
def jump_2(id):
    b = page.querySelector(".wysiwyg-block[data-id=\"" + id.split("|")[0] + "\"]")
    if b:
        b.scrollIntoView({"block": "center", "behavior": "smooth"})
        b.classList.add("rc-flash")
        def later():
            b.classList.remove("rc-flash")
        setTimeout(later, 1300)
comments = {"hint": "Comment on the card you are on", "list": list_2, "add": add_2, "reply": reply_2, "resolve": resolve_2, "jump": jump_2}
# A little 💬 badge on cards with comments (it never reaches the export)!
def badge(el, item):
    bd = el.querySelector(":scope > .om-com-badge")
    n = (item.comments or []).length
    if not n:
        if bd:
            bd.remove()
        return
    if not bd:
        bd = document.createElement("button")
        bd.type = "button"
        bd.className = "om-com-badge"
        bd.contentEditable = "false"
        def on_mousedown(e):
            e.preventDefault()
        bd.addEventListener("mousedown", on_mousedown)
        def on_click():
            RC.open("comments")
        bd.addEventListener("click", on_click)
        el.appendChild(bd)
    bd.textContent = "💬 " + n
origBuild = window.buildBlock
def build_block(item):
    el = origBuild(item)
    badge(el, item)
    return el
window.buildBlock = build_block
def mergeable_2(k):
    return k == "order"
RC.init({"app": "omicron", "appName": "Omicron", "docName": "page", "adapter": {"snapshot": snapshot, "apply": apply, "mergeable": mergeable_2, "begin": begin, "backup": backup, "hasBackup": hasBackup, "restore": restore, "cursor": cursor, "where": where, "drawCursors": drawCursors, "follow": follow, "comments": comments}})
# Every change ends in saveDoc(): that's our "something changed" signal!
def on_omicron_change():
    RC.changed()
    RC.cursorMoved()
    drawSoon()
window.onOmicronChange = on_omicron_change
def on_input():
    typing = Date.now()
page.addEventListener("input", on_input)
def on_selectionchange():
    if myBlock():
        RC.cursorMoved()
document.addEventListener("selectionchange", on_selectionchange)
def on_mousedown_2():
    def later_2():
        RC.cursorMoved()
    setTimeout(later_2, 0)
page.addEventListener("mousedown", on_mousedown_2)
scroller.addEventListener("scroll", drawSoon)
window.addEventListener("resize", drawSoon)
# Share buttons: in the Sway title bar and in the Classic sidebar!
tr = document.querySelector("#os-title .os-tr")
if tr:
    tr.insertBefore(RC.shareButton(), tr.firstChild)
pads = document.querySelector(".aero-sidebar .pad-selection-stack")
if pads:
    pads.appendChild(RC.shareButton({"cls": "rc-pad sidebar-action-btn", "label": "Share & Chat"}))
