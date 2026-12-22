# radix: js
# =====================================================================
# Inkpath drawings (.kv) in Writeout and Bitbook! Insert > "Inkpath
# Drawing (.kv)..." (or the Image picker, or dropping a .kv file on the
# page) draws the file with Inkpath's own engine (/inkpath/render.html,
# in a hidden frame that never saves anything) and puts the finished
# picture in at the caret: gradients, effects, booleans and all!
# window.RadiiKV.toImage(text) -> Promise of { src, width, height }
# =====================================================================
def fn_g1qx():
    use strict
    RENDERER = "/inkpath/render.html"
    frameReady = None
    def renderer():
        if frameReady:
            return frameReady
        def fn_resolve(resolve, reject):
            f = document.createElement("iframe")
            f.setAttribute("aria-hidden", "true")
            f.tabIndex = -1
            f.style.cssText = "position:fixed;left:-20000px;top:0;width:1200px;height:800px;border:0;opacity:0;pointer-events:none"
            def fail():
                frameReady = None
                f.remove()
                reject(Error("Inkpath could not be loaded to draw this file! Check your internet connection and try again!"))
            t = setTimeout(fail, 20000)
            def on_load():
                clearTimeout(t)
                fn = None
                try:
                    fn = f.contentWindow.inkpathKvToSvg
                except Exception as e:
                    pass
                if typeof(fn) == "function":
                    resolve(f)
                else:
                    fail()
            f.addEventListener("load", on_load)
            f.src = RENDERER
            document.body.appendChild(f)
        frameReady = Promise(fn_resolve)
        return frameReady
    def toImage(text):
        def then_f(f):
            r = f.contentWindow.inkpathKvToSvg(text)
            b64 = btoa(unescape(encodeURIComponent(r.svg)))
            return {"src": "data:image/svg+xml;base64," + b64, "width": r.width, "height": r.height}
        return renderer().then(then_f)
    window.RadiiKV = {"toImage": toImage}
    def editor():
        return document.getElementById("wysiwyg-canvas")
    if not editor():
        return
    def isKv(file):
        return not not file and regex(r"\.(kv)$", "i").test(file.name or "")
    def toast(msg):
        try:
            if window.OfficeShell:
                window.OfficeShell.toast(msg)
        except Exception as e:
            pass
    def caret():
        try:
            s = window.getSelection()
            if s.rangeCount and editor().contains(s.anchorNode):
                return s.getRangeAt(0).cloneRange()
        except Exception as e:
            pass
        return None
    def place(r, name, saved):
        ed = editor()
        ed.focus()
        try:
            if saved:
                s = window.getSelection()
                s.removeAllRanges()
                s.addRange(saved)
        except Exception as e:
            pass
        holder = document.createElement("span")
        holder.className = "img-resize"
        img = document.createElement("img")
        img.src = r.src
        img.alt = name or "Inkpath drawing"
        img.className = "inkpath-drawing"
        img.style.width = Math.min(r.width, 640) + "px"
        holder.appendChild(img)
        if typeof(fmtInsertNodeAtCaret) == "function":
            fmtInsertNodeAtCaret(holder)
        else:
            ed.appendChild(holder)
        ed.dispatchEvent(Event("input", {"bubbles": True}))
        if typeof(autoSaveCanvasContent) == "function":
            autoSaveCanvasContent()
    def addFile(file, saved):
        reader = FileReader()
        def onload_2():
            def then_r(r):
                place(r, String(file.name or "").replace(regex(r"\.kv$", "i"), ""), saved)
                toast("Inkpath drawing added!")
            def on_error(e):
                m = e and e.message or "That .kv file could not be drawn!"
                toast(m)
                if not window.OfficeShell:
                    alert(m)
            toImage(String(reader.result or "")).then(then_r).catch(on_error)
        reader.onload = onload_2
        reader.readAsText(file)
    # a picker just for .kv files
    picker = document.createElement("input")
    picker.type = "file"
    picker.accept = ".kv"
    picker.hidden = True
    picker.id = "insert-kv-input"
    pickSaved = None
    def on_change():
        file = picker.files and picker.files[0]
        if file:
            addFile(file, pickSaved)
        picker.value = ""
    picker.addEventListener("change", on_change)
    document.body.appendChild(picker)
    def openPicker():
        pickSaved = caret()
        picker.click()
    window.insertInkpathDrawing = openPicker
    # the Image picker takes .kv files too
    imgInput = document.getElementById("insert-image-input")
    if imgInput:
        imgInput.setAttribute("accept", (imgInput.getAttribute("accept") or "image/*") + ",.kv")
        imgSaved = None
        def on_click():
            imgSaved = caret()
        imgInput.addEventListener("click", on_click, True)
        def on_change_2(e):
            file = imgInput.files and imgInput.files[0]
            if not isKv(file):
                return
            e.stopImmediatePropagation()
            addFile(file, imgSaved or caret())
            imgInput.value = ""
        imgInput.addEventListener("change", on_change_2, True)
    # dropping a .kv file on the page
    def on_drop(e):
        files = e.dataTransfer and e.dataTransfer.files
        kv = files and Array.from(files).filter(isKv)
        if not kv or not kv.length:
            return
        e.preventDefault()
        e.stopImmediatePropagation()
        at = None
        try:
            if document.caretRangeFromPoint:
                at = document.caretRangeFromPoint(e.clientX, e.clientY)
            elif document.caretPositionFromPoint:
                p = document.caretPositionFromPoint(e.clientX, e.clientY)
                if p:
                    at = document.createRange()
                    at.setStart(p.offsetNode, p.offset)
        except Exception as err:
            pass
        def each_f(f):
            return addFile(f, at)
        kv.forEach(each_f)
    editor().addEventListener("drop", on_drop, True)
    # Classic Insert menu: "Inkpath Drawing (.kv)..." right under "Image..."!
    after = document.querySelector("#insert-menu-popup [data-insert=\"image\"]")
    if after:
        b = after.cloneNode(True)
        b.setAttribute("data-insert", "inkpath")
        if b.lastChild and b.lastChild.nodeType == 3:
            b.lastChild.nodeValue = "Inkpath Drawing (.kv)..."
        after.after(b)
    orig = window.runInsertKind
    if typeof(orig) == "function":
        @function
        def run_insert_kind(kind):
            if kind == "inkpath":
                try:
                    if typeof(closeInsertMenu) == "function":
                        closeInsertMenu()
                except Exception as e:
                    pass
                openPicker()
                return
            return orig.apply(this, arguments)
        window.runInsertKind = run_insert_kind
fn_g1qx()
