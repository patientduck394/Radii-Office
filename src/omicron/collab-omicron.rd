# radix: js wrap
# =====================================================================
# Radii Collab adapter for Omicron! Every CARD is its own synced unit,
# plus one unit for the card order (merged, so two people adding cards
# at once both keep theirs) and one for the page look (accent, width,
# title). Cards redraw one at a time, and a card you're typing in gets
# patched in place so your caret never jumps! Teammates show up as
# glowing card outlines with name tags, and comments ride on the cards!
# =====================================================================
js("'use strict'")
if (not window.RadiiCollab) or ((typeof(elementsList)) == "undefined"):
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
    def _cbtdgd_1(x):
        return String(x.id)
    out = {"order": elementsList.map(_cbtdgd_1), "meta": {"accent": accentColor, "width": widthSel.value if widthSel else "720px", "title": title(), "flex": pageFlex, "code": pageCode}}
    def _cbtdgd_2(x):
        out["b:" + x.id] = x
    elementsList.forEach(_cbtdgd_2)
    return out
def insertMissing(out, list, exists):
    added = False
    def _cbtdgd_3(id, i):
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
    (list or []).forEach(_cbtdgd_3)
    return added
# ---------- Caret keeping (text offsets survive an innerHTML swap!) ----------
def caretOffset(el):
    s = window.getSelection()
    if (not s.rangeCount) or (not el.contains(s.anchorNode)):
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
    js(r"""while ((n = w.nextNode())) {
            if (left <= n.nodeValue.length) {
                const r = document.createRange();
                r.setStart(n, left);
                r.collapse(true);
                const s = window.getSelection();
                s.removeAllRanges();
                s.addRange(r);
                return;
            }
            left -= n.nodeValue.length;
        }""")
    const r = document.createRange()
    r.selectNodeContents(el)
    r.collapse(False)
    const s = window.getSelection()
    s.removeAllRanges()
    s.addRange(r)
# Move/insert/remove card DOM to match elementsList, redrawing only what changed!
def reconcile(dirty, all):
    have = {}
    def _cbtdgd_4(b):
        if b.classList.contains("wysiwyg-block"):
            have[b.dataset.id] = b
    [].forEach.call(page.children, _cbtdgd_4)
    active = document.activeElement
    prev = None
    def _cbtdgd_5(item):
        el = have[item.id]
        del have[item.id]
        if el and (all or dirty[item.id]):
            const fresh = buildBlock(item)
            if el.contains(active) and active.isContentEditable:
                # Patch the card you're typing in, keeping your caret!
                const olds = el.querySelectorAll("[contenteditable=\"true\"]")
                const news = fresh.querySelectorAll("[contenteditable=\"true\"]")
                const i = [].indexOf.call(olds, active)
                if ((((olds.length == news.length) and (i != (-1))) and el.firstElementChild) and fresh.firstElementChild) and (el.firstElementChild.className == fresh.firstElementChild.className):
                    if active.innerHTML != news[i].innerHTML:
                        const off = caretOffset(active)
                        active.innerHTML = news[i].innerHTML
                        if off != None:
                            setCaret(active, off)
                    def _cbtdgd_6(o, j):
                        if (o != active) and (o.innerHTML != news[j].innerHTML):
                            o.innerHTML = news[j].innerHTML
                    olds.forEach(_cbtdgd_6)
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
    elementsList.forEach(_cbtdgd_5)
    def _cbtdgd_7(k):
        have[k].remove()
    Object.keys(have).forEach(_cbtdgd_7)
def apply(changed, full, lost):
    global accentColor, pageFlex, pageCode, elementsList
    lost = lost or {}
    again = []
    def _cbtdgd_8(id):
        return RC.unit("b:" + id) != None
    exists = _cbtdgd_8
    order = (RC.unit("order") or []).filter(exists)
    a = insertMissing(order, lost.order, exists)
    def _cbtdgd_9(x):
        return String(x.id)
    b = False if full else insertMissing(order, elementsList.map(_cbtdgd_9), exists)
    if a or b:
        again.push("order")
    byId = {}
    def _cbtdgd_10(x):
        byId[x.id] = x
    elementsList.forEach(_cbtdgd_10)
    dirty = {}
    def _cbtdgd_11(id):
        k = "b:" + id
        cur = byId[id]
        if (cur and (not full)) and (not (k in changed)):
            return cur
        dirty[id] = True
        return clone(RC.unit(k))
    next = order.map(_cbtdgd_11)
    all = not (not full)
    meta = RC.unit("meta")
    if meta and (full or ("meta" in changed)):
        if meta.accent and (meta.accent != accentColor):
            accentColor = meta.accent
            all = True
            const i = document.getElementById("accent-color")
            if i:
                i.value = meta.accent
        if (meta.width and widthSel) and (widthSel.value != meta.width):
            page.style.width = meta.width
            widthSel.value = meta.width
        if meta.flex:
            pageFlex = Object.assign({}, pageFlex, meta.flex)
        if meta.code:
            pageCode = Object.assign({}, pageCode, meta.code)
        applyPageLayout()
        if (meta.title != None) and (meta.title != title()):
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
        return not (not localStorage.getItem(BACKUP))
    except Exception as e:
        return False
def restore():
    global elementsList, accentColor
    d = JSON.parse(localStorage.getItem(BACKUP) or "null")
    if (not d) or (not Array.isArray(d.elementsList)):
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
    e = n and (n if (n.nodeType == 1) else n.parentElement)
    b = e.closest(".wysiwyg-block") if (e and page.contains(e)) else None
    if b:
        return b
    return page.querySelector(".wysiwyg-block.om-cur")
typing = 0
def cursor():
    b = myBlock()
    return {"b": b.dataset.id, "t": 1 if ((Date.now() - typing) < 2500) else 0} if b else {}
def where(cur):
    if (not cur) or (not cur.b):
        return "Looking around"
    def _cbtdgd_12(x):
        return String(x.id) == String(cur.b)
    i = elementsList.findIndex(_cbtdgd_12)
    return "Looking around" if (i == (-1)) else (("Typing in card " if cur.t else "On card ") + (i + 1))
layer = None
peersNow = []
drawQ = False
def drawSoon():
    if drawQ:
        return
    drawQ = True
    def _cbtdgd_13():
        drawQ = False
        drawCursors(peersNow)
    requestAnimationFrame(_cbtdgd_13)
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
    def _cbtdgd_14(p):
        c = p.cur
        if (not c) or (not c.b):
            return
        b = page.querySelector((".wysiwyg-block[data-id=\"" + c.b) + "\"]")
        if not b:
            return
        r = b.getBoundingClientRect()
        items.push({"key": p.id, "cls": "rc-box", "style": ((((((((((("left:" + ((r.left - box.left) - 3)) + "px;top:") + ((r.top - box.top) - 3)) + "px;width:") + (r.width + 6)) + "px;height:") + (r.height + 6)) + "px;border-color:") + p.color) + ";box-shadow:0 0 12px ") + p.color) + "55", "html": (((("<span class=\"rc-flag\" style=\"background:" + p.color) + "\">") + RC.esc(p.name)) + (" ✎" if c.t else "")) + "</span>"})
    peers.forEach(_cbtdgd_14)
    # Keyed: outlines glide between cards; name tags pop only when someone arrives!
    RC.keyed(layer, items)
def follow(cur):
    if (not cur) or (not cur.b):
        return
    b = page.querySelector((".wysiwyg-block[data-id=\"" + cur.b) + "\"]")
    if b:
        b.scrollIntoView({"block": "center", "behavior": "smooth"})
# ---------- Comments ride on the cards ----------
def label(item, i):
    t = String("Picture" if (item.type == "image") else (item.content or "")).replace(regex("<[^>]*>", "g"), " ").replace(regex("\\s+", "g"), " ").trim().split("|")[0]
    return ("Card " + (i + 1)) + ((((" · “" + t.slice(0, 24)) + ("…" if (t.length > 24) else "")) + "”") if t else "")
def find(id):
    def _cbtdgd_15(x):
        return String(x.id) == String(id)
    return elementsList.find(_cbtdgd_15)
def redraw(item):
    d = {}
    d[item.id] = True
    reconcile(d, False)
    saveDoc()
def _cbtdgd_16():
    out = []
    def _cbtdgd_17(item, i):
        def _cbtdgd_18(c):
            out.push({"id": (item.id + "|") + c.id, "where": label(item, i), "items": c.items})
        (item.comments or []).forEach(_cbtdgd_18)
    elementsList.forEach(_cbtdgd_17)
    return out
def _cbtdgd_19(text, me):
    b = myBlock()
    item = b and find(b.dataset.id)
    if not item:
        RC.toast("Click a card first, then write your comment!")
        return False
    item.comments = item.comments or []
    item.comments.push({"id": "c" + RC.uid(8), "items": [{"by": me.id, "name": me.name, "text": text, "at": Date.now()}]})
    redraw(item)
    return True
def _cbtdgd_20(id, text, me):
    p = id.split("|")
    item = find(p[0])
    def _cbtdgd_21(x):
        return x.id == p[1]
    c = item and (item.comments or []).find(_cbtdgd_21)
    if c:
        c.items.push({"by": me.id, "name": me.name, "text": text, "at": Date.now()})
        redraw(item)
def _cbtdgd_22(id):
    p = id.split("|")
    item = find(p[0])
    if item:
        def _cbtdgd_23(x):
            return x.id != p[1]
        item.comments = (item.comments or []).filter(_cbtdgd_23)
        if not item.comments.length:
            del item.comments
        redraw(item)
def _cbtdgd_24(id):
    b = page.querySelector((".wysiwyg-block[data-id=\"" + id.split("|")[0]) + "\"]")
    if b:
        b.scrollIntoView({"block": "center", "behavior": "smooth"})
        b.classList.add("rc-flash")
        def _cbtdgd_25():
            b.classList.remove("rc-flash")
        setTimeout(_cbtdgd_25, 1300)
comments = {"hint": "Comment on the card you are on", "list": _cbtdgd_16, "add": _cbtdgd_19, "reply": _cbtdgd_20, "resolve": _cbtdgd_22, "jump": _cbtdgd_24}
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
        def _cbtdgd_26(e):
            e.preventDefault()
        bd.addEventListener("mousedown", _cbtdgd_26)
        def _cbtdgd_27():
            RC.open("comments")
        bd.addEventListener("click", _cbtdgd_27)
        el.appendChild(bd)
    bd.textContent = "💬 " + n
origBuild = window.buildBlock
def _cbtdgd_28(item):
    el = origBuild(item)
    badge(el, item)
    return el
window.buildBlock = _cbtdgd_28
def _cbtdgd_29(k):
    return k == "order"
RC.init({"app": "omicron", "appName": "Omicron", "docName": "page", "adapter": {"snapshot": snapshot, "apply": apply, "mergeable": _cbtdgd_29, "begin": begin, "backup": backup, "hasBackup": hasBackup, "restore": restore, "cursor": cursor, "where": where, "drawCursors": drawCursors, "follow": follow, "comments": comments}})
# Every change ends in saveDoc(): that's our "something changed" signal!
def _cbtdgd_30():
    RC.changed()
    RC.cursorMoved()
    drawSoon()
window.onOmicronChange = _cbtdgd_30
def _cbtdgd_31():
    typing = Date.now()
page.addEventListener("input", _cbtdgd_31)
def _cbtdgd_32():
    if myBlock():
        RC.cursorMoved()
document.addEventListener("selectionchange", _cbtdgd_32)
def _cbtdgd_33():
    def _cbtdgd_34():
        RC.cursorMoved()
    setTimeout(_cbtdgd_34, 0)
page.addEventListener("mousedown", _cbtdgd_33)
scroller.addEventListener("scroll", drawSoon)
window.addEventListener("resize", drawSoon)
# Share buttons: in the Sway title bar and in the Classic sidebar!
tr = document.querySelector("#os-title .os-tr")
if tr:
    tr.insertBefore(RC.shareButton(), tr.firstChild)
pads = document.querySelector(".aero-sidebar .pad-selection-stack")
if pads:
    pads.appendChild(RC.shareButton({"cls": "rc-pad sidebar-action-btn", "label": "Share & Chat"}))
