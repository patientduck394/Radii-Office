# radix: js
# =====================================================================
# Radii Collab adapter for Amber! Every slide OBJECT is its own synced
# unit (plus one per slide's settings and one for the slide order), so
# two people moving different shapes never collide! Objects update in
# place (drags and text edits in progress keep going), remote
# selections glow in each person's color, thumbnails show who's where,
# and slide comments ride inside the deck (and its .ka file)!
# =====================================================================
def fn_690d():
    use strict
    if not window.RadiiCollab or typeof(slides) == "undefined":
        return
    RC = window.RadiiCollab
    root = document.documentElement.style
    root.setProperty("--rc-a", "#fbbf24")
    root.setProperty("--rc-b", "#d97706")
    root.setProperty("--rc-rim", "#fde68a")
    root.setProperty("--rc-glow", "rgba(217, 119, 6, 0.35)")
    def clone(o):
        return JSON.parse(JSON.stringify(o))
    def slideById(id):
        def find_s(s):
            return s.id == id
        return slides.find(find_s)
    # ---------- Snapshot ----------
    def snapshot():
        def map_s(s):
            return s.id
        out = {"order": slides.map(map_s)}
        def each_s(s):
            props = {}
            def each_k(k):
                if k != "elements" and k != "id":
                    props[k] = s[k]
            Object.keys(s).forEach(each_k)
            out["sl:" + s.id] = props
            def each_el(el):
                out["el:" + s.id + ":" + el.id] = el
            s.elements.forEach(each_el)
        slides.forEach(each_s)
        return out
    # ---------- Apply (in place, so drags + edits in progress survive!) ----------
    def assignInPlace(target, src, keep):
        def each_k_2(k):
            if not k in src and not (keep and keep[k]):
                del target[k]
        Object.keys(target).forEach(each_k_2)
        Object.assign(target, clone(src))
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
    # Remember the caret while someone types in a text box, then put it back!
    def editCaret():
        if editingElementId is null:
            return None
        span = document.querySelector("#slide-canvas .slide-element[data-el-id=\"" + editingElementId + "\"] .slide-text-content")
        s = window.getSelection()
        if not span or not s.rangeCount or not span.contains(s.anchorNode):
            return None
        r = document.createRange()
        r.selectNodeContents(span)
        r.setEnd(s.anchorNode, s.anchorOffset)
        return {"id": editingElementId, "n": r.toString().length}
    def restoreCaret(c):
        if not c:
            return
        span = document.querySelector("#slide-canvas .slide-element[data-el-id=\"" + c.id + "\"] .slide-text-content")
        if not span:
            return
        span.focus()
        w = document.createTreeWalker(span, NodeFilter.SHOW_TEXT)
        let t
        left = c.n
        while (t := w.nextNode()):
            if left <= t.nodeValue.length:
                try:
                    window.getSelection().collapse(t, left)
                except Exception as e:
                    pass
                return
            left -= t.nodeValue.length
    def apply(changed, full, lost):
        global activeSlideIndex, activeElementId, editingElementId
        lost = lost or {}
        again = []
        activeId = slides[activeSlideIndex].id if slides[activeSlideIndex] else None
        editing = editingElementId
        caret = editCaret()
        if full:
            def each_s_2(s):
                s.elements = []
            slides.forEach(each_s_2)
        if full or "order" in changed or "order" in lost:
            def fn_id(id):
                return RC.unit("sl:" + id) != None
            exists = fn_id
            order = (RC.unit("order") or []).filter(exists)
            a = insertMissing(order, lost.order, exists)
            def map_s_2(s):
                return s.id
            b = False if full else insertMissing(order, slides.map(map_s_2), exists)
            if order.length:
                def map_id(id):
                    return slideById(id) or {"id": id, "title": "", "background": "#000", "elements": []}
                next = order.map(map_id)
                slides.length = 0
                def each_s_3(s):
                    slides.push(s)
                next.forEach(each_s_3)
            if a or b:
                again.push("order")
        def each_k_3(k):
            if k.indexOf("sl:") != 0:
                return
            s = slideById(k.slice(3))
            if s and changed[k]:
                assignInPlace(s, changed[k], {"id": 1, "elements": 1})
        Object.keys(changed).forEach(each_k_3)
        def each_k_4(k):
            if k.indexOf("el:") != 0:
                return
            p = k.split(":")
            s = slideById(p[1])
            if not s:
                return
            id = p.slice(2).join(":")
            # The box you're typing in right now keeps YOUR text (it syncs when you finish)!
            if id == editing:
                again.push(k)
                return
            def find_index_e(e):
                return e.id == id
            i = s.elements.findIndex(find_index_e)
            v = changed[k]
            if v is null:
                if i != -1:
                    s.elements.splice(i, 1)
            elif i != -1:
                assignInPlace(s.elements[i], v)
            else:
                s.elements.push(clone(v))
        Object.keys(changed).forEach(each_k_4)
        def find_index_s(s):
            return s.id == activeId
        ai = slides.findIndex(find_index_s)
        activeSlideIndex = ai if ai >= 0 else Math.min(activeSlideIndex, slides.length - 1)
        def any_e(e):
            return e.id == activeElementId
        if activeElementId and not (slides[activeSlideIndex] and slides[activeSlideIndex].elements.some(any_e)):
            activeElementId = None
        def any_e_2(e):
            return e.id == editingElementId
        if editingElementId and not (slides[activeSlideIndex] and slides[activeSlideIndex].elements.some(any_e_2)):
            editingElementId = None
        # Redrawing removes the text box you're typing in: silence its blur so your
        # edit keeps going in the fresh copy (caret and all)!
        if editingElementId is not null:
            def each_sp(sp):
                sp.onblur = None
            document.querySelectorAll("#slide-canvas .slide-text-content").forEach(each_sp)
        renderThumbnails()
        renderActiveSlide()
        restoreCaret(caret)
        return again
    # ---------- Sessions + backups ----------
    BACKUP = "amber_collab_backup"
    def backup():
        try:
            localStorage.setItem(BACKUP, JSON.stringify({"slides": slides, "active": activeSlideIndex}))
            return True
        except Exception as e:
            return False
    def hasBackup():
        try:
            return not not localStorage.getItem(BACKUP)
        except Exception as e:
            return False
    def restore():
        b = JSON.parse(localStorage.getItem(BACKUP) or "null")
        if not b or not Array.isArray(b.slides) or not b.slides.length:
            return
        clean = b.slides.map(sanitizeKaSlide).filter(Boolean)
        slides.length = 0
        def each_s_4(s):
            slides.push(s)
        clean.forEach(each_s_4)
        window.Amber.goToSlide(Math.max(0, Math.min(clean.length - 1, b.active | 0)))
        try:
            localStorage.removeItem(BACKUP)
        except Exception as e:
            pass
    def begin(mode):
        if mode == "guest":
            slides.length = 0
            slides.push({"id": "rc-loading", "title": "Joining…", "background": "linear-gradient(180deg, #fbbf24 0%, #d97706 100%)", "elements": [], "transition": None, "notes": "", "hidden": False, "comments": []})
            window.Amber.goToSlide(0)
    # ---------- Presence ----------
    def cursor():
        return {"s": slides[activeSlideIndex].id if slides[activeSlideIndex] else None, "e": activeElementId, "t": editingElementId is not null}
    def where(cur):
        if not cur:
            return ""
        def find_index_s_2(s):
            return s.id == cur.s
        i = slides.findIndex(find_index_s_2)
        return "" if i < 0 else "Slide " + (i + 1) + (" · typing" if cur.t else (" · editing an object" if cur.e else ""))
    peersNow = []
    glowLayer = None
    def drawCursors(peers):
        peersNow = peers
        canvasEl = document.getElementById("slide-canvas")
        if canvasEl:
            # One persistent layer: slide redraws wipe the canvas, so re-attach it
            # (its boxes survive, so name tags don't pop again on every redraw)!
            if not glowLayer:
                glowLayer = document.createElement("div")
                glowLayer.className = "rc-cursors"
                glowLayer.style.zIndex = "9999"
            if glowLayer.parentNode != canvasEl:
                canvasEl.appendChild(glowLayer)
            act = slides[activeSlideIndex].id if slides[activeSlideIndex] else None
            items = []
            def each_p(p):
                c = p.cur
                if not c or c.s != act or not c.e:
                    return
                def find_e(e):
                    return e.id == c.e
                el = slides[activeSlideIndex].elements.find(find_e)
                if not el:
                    return
                items.push({"key": p.id, "cls": "rc-box", "style": "left:" + (el.left - 4) + "px;top:" + (el.top - 4) + "px;width:" + ((el.width or 120) + 8) + "px;height:" + ((el.height or 40) + 8) + "px;border-color:" + p.color + ";box-shadow:0 0 12px " + p.color + "66", "html": "<span class=\"rc-flag\" style=\"background:" + p.color + "\">" + RC.esc(p.name) + (" ✎" if c.t else "") + "</span>"})
            peers.forEach(each_p)
            RC.keyed(glowLayer, items)
        def each_card(card, i):
            s = slides[i]
            dots = card.querySelector(".rc-tabdots")
            def keep_p(p):
                return p.cur and s and p.cur.s == s.id
            here = peers.filter(keep_p)
            if not here.length:
                if dots:
                    dots.remove()
                return
            if not dots:
                dots = document.createElement("span")
                dots.className = "rc-tabdots rc-thumbdots"
                card.appendChild(dots)
            def map_p(p):
                return "<i style=\"background:" + p.color + "\" title=\"" + RC.esc(p.name) + "\"></i>"
            dots.innerHTML = here.map(map_p).join("")
        document.querySelectorAll("#thumbnail-strip .thumbnail-card").forEach(each_card)
    def follow(cur):
        if not cur:
            return
        def find_index_s_3(s):
            return s.id == cur.s
        i = slides.findIndex(find_index_s_3)
        if i >= 0:
            window.Amber.goToSlide(i)
    # ---------- Comments: threads on slides ----------
    def slideNow():
        return slides[activeSlideIndex]
    def list_2():
        out = []
        def each_s_5(s, i):
            def each_c(c):
                out.push({"id": s.id + "|" + c.id, "where": "Slide " + (i + 1) + (": " + s.title if s.title else ""), "items": c.items})
            (s.comments or []).forEach(each_c)
        slides.forEach(each_s_5)
        return out
    def add_2(text, me):
        s = slideNow()
        if not s:
            return False
        s.comments = s.comments or []
        s.comments.push({"id": "c" + RC.uid(8), "items": [{"by": me.id, "name": me.name, "text": text, "at": Date.now()}]})
        renderThumbnails()
        return True
    def reply_2(id, text, me):
        p = id.split("|")
        s = slideById(p[0])
        def find_x(x):
            return x.id == p[1]
        c = s and (s.comments or []).find(find_x)
        if c:
            c.items.push({"by": me.id, "name": me.name, "text": text, "at": Date.now()})
            renderThumbnails()
    def resolve_2(id):
        p = id.split("|")
        s = slideById(p[0])
        if s:
            def keep_x(x):
                return x.id != p[1]
            s.comments = (s.comments or []).filter(keep_x)
            renderThumbnails()
    def jump_2(id):
        def find_index_s_4(s):
            return s.id == id.split("|")[0]
        i = slides.findIndex(find_index_s_4)
        if i >= 0:
            window.Amber.goToSlide(i)
    comments = {"hint": "Comment on this slide", "list": list_2, "add": add_2, "reply": reply_2, "resolve": resolve_2, "jump": jump_2}
    # ---------- Wire it up ----------
    def mergeable_2(k):
        return k == "order"
    RC.init({"app": "amber", "appName": "Amber", "docName": "presentation", "adapter": {"snapshot": snapshot, "apply": apply, "mergeable": mergeable_2, "begin": begin, "backup": backup, "hasBackup": hasBackup, "restore": restore, "cursor": cursor, "where": where, "drawCursors": drawCursors, "follow": follow, "comments": comments}})
    # Every change ends in an autosave: that's our "something changed" signal!
    origQueue = window.amberQueueSave
    @function
    def amber_queue_save():
        origQueue.apply(this, arguments)
        RC.changed()
    window.amberQueueSave = amber_queue_save
    origSaveNow = window.amberSaveNow
    @function
    def amber_save_now():
        origSaveNow.apply(this, arguments)
        RC.changed()
    window.amberSaveNow = amber_save_now
    # Redraws wipe the canvas: put the remote selection glows back each time!
    origRender = window.renderActiveSlide
    @function
    def render_active_slide():
        r = origRender.apply(this, arguments)
        RC.cursorMoved()
        drawCursors(peersNow)
        return r
    window.renderActiveSlide = render_active_slide
    origThumbs = window.renderThumbnails
    @function
    def render_thumbnails():
        r = origThumbs.apply(this, arguments)
        drawCursors(peersNow)
        return r
    window.renderThumbnails = render_thumbnails
    # Dragging + typing show up live for everyone!
    def on_mousemove():
        if typeof(draggedElement) != "undefined" and (draggedElement or resizingElement):
            RC.changed()
    document.addEventListener("mousemove", on_mousemove)
    tr = document.querySelector("#os-title .os-tr")
    if tr:
        tr.insertBefore(RC.shareButton(), tr.firstChild)
    pads = document.querySelector("#sidebar .pad-selection-stack")
    if pads:
        pads.appendChild(RC.shareButton({"cls": "rc-pad pad-toggle-btn", "label": "Share & Chat"}))
fn_690d()
