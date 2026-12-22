# radix: js
# =====================================================================
# Inkpath drawings (.kv) in Writeout and Bitbook! Insert > "Inkpath
# Drawing (.kv)..." (or the Image picker, or dropping a .kv file on the
# page) draws the file with Inkpath's own engine (/inkpath/render.html,
# in a hidden frame that never saves anything) and puts the finished
# picture in at the caret: gradients, effects, booleans and all!
# window.RadiiKV.toImage(text) -> Promise of { src, width, height }
# =====================================================================
def _cbg1qx_1():
    js("'use strict'")
    RENDERER = "/inkpath/render.html"
    frameReady = None
    def renderer():
        if frameReady:
            return frameReady
        @arrow
        def _cbg1qx_2(resolve, reject):
            f = document.createElement("iframe")
            f.setAttribute("aria-hidden", "true")
            f.tabIndex = -1
            f.style.cssText = "position:fixed;left:-20000px;top:0;width:1200px;height:800px;border:0;opacity:0;pointer-events:none"
            @arrow
            def _cbg1qx_3():
                frameReady = None
                f.remove()
                reject(new Error("Inkpath could not be loaded to draw this file! Check your internet connection and try again!"))
            fail = _cbg1qx_3
            t = setTimeout(fail, 20000)
            @arrow
            def _cbg1qx_4():
                clearTimeout(t)
                fn = None
                try:
                    fn = f.contentWindow.inkpathKvToSvg
                except Exception as e:
                    pass
                if (typeof(fn)) == "function":
                    resolve(f)
                else:
                    fail()
            f.addEventListener("load", _cbg1qx_4)
            f.src = RENDERER
            document.body.appendChild(f)
        frameReady = new Promise(_cbg1qx_2)
        return frameReady
    def toImage(text):
        @arrow
        def _cbg1qx_5(f):
            r = f.contentWindow.inkpathKvToSvg(text)
            b64 = btoa(unescape(encodeURIComponent(r.svg)))
            return {"src": "data:image/svg+xml;base64," + b64, "width": r.width, "height": r.height}
        return renderer().then(_cbg1qx_5)
    window.RadiiKV = {"toImage": toImage}
    editor = lambda: document.getElementById("wysiwyg-canvas")
    if not editor():
        return
    isKv = lambda file: (not (not file)) and regex("\\.(kv)$", "i").test(file.name or "")
    @arrow
    def _cbg1qx_6(msg):
        try:
            if window.OfficeShell:
                window.OfficeShell.toast(msg)
        except Exception as e:
            pass
    toast = _cbg1qx_6
    def caret():
        try:
            const s = window.getSelection()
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
                const s = window.getSelection()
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
        if (typeof(fmtInsertNodeAtCaret)) == "function":
            fmtInsertNodeAtCaret(holder)
        else:
            ed.appendChild(holder)
        ed.dispatchEvent(new Event("input", {"bubbles": True}))
        if (typeof(autoSaveCanvasContent)) == "function":
            autoSaveCanvasContent()
    def addFile(file, saved):
        reader = new FileReader()
        @arrow
        def _cbg1qx_7():
            @arrow
            def _cbg1qx_8(r):
                place(r, String(file.name or "").replace(regex("\\.kv$", "i"), ""), saved)
                toast("Inkpath drawing added!")
            @arrow
            def _cbg1qx_9(e):
                m = (e and e.message) or "That .kv file could not be drawn!"
                toast(m)
                if not window.OfficeShell:
                    alert(m)
            toImage(String(reader.result or "")).then(_cbg1qx_8).catch(_cbg1qx_9)
        reader.onload = _cbg1qx_7
        reader.readAsText(file)
    # a picker just for .kv files
    picker = document.createElement("input")
    picker.type = "file"
    picker.accept = ".kv"
    picker.hidden = True
    picker.id = "insert-kv-input"
    pickSaved = None
    @arrow
    def _cbg1qx_10():
        file = picker.files and picker.files[0]
        if file:
            addFile(file, pickSaved)
        picker.value = ""
    picker.addEventListener("change", _cbg1qx_10)
    document.body.appendChild(picker)
    def openPicker():
        pickSaved = caret()
        picker.click()
    window.insertInkpathDrawing = openPicker
    # the Image picker takes .kv files too
    imgInput = document.getElementById("insert-image-input")
    if imgInput:
        imgInput.setAttribute("accept", (imgInput.getAttribute("accept") or "image/*") + ",.kv")
        let imgSaved = None
        @arrow
        def _cbg1qx_11():
            imgSaved = caret()
        imgInput.addEventListener("click", _cbg1qx_11, True)
        @arrow
        def _cbg1qx_12(e):
            file = imgInput.files and imgInput.files[0]
            if not isKv(file):
                return
            e.stopImmediatePropagation()
            addFile(file, imgSaved or caret())
            imgInput.value = ""
        imgInput.addEventListener("change", _cbg1qx_12, True)
    # dropping a .kv file on the page
    @arrow
    def _cbg1qx_13(e):
        files = e.dataTransfer and e.dataTransfer.files
        kv = files and Array.from(files).filter(isKv)
        if (not kv) or (not kv.length):
            return
        e.preventDefault()
        e.stopImmediatePropagation()
        at = None
        try:
            if document.caretRangeFromPoint:
                at = document.caretRangeFromPoint(e.clientX, e.clientY)
            elif document.caretPositionFromPoint:
                const p = document.caretPositionFromPoint(e.clientX, e.clientY)
                if p:
                    at = document.createRange()
                    at.setStart(p.offsetNode, p.offset)
        except Exception as err:
            pass
        kv.forEach(lambda f: addFile(f, at))
    editor().addEventListener("drop", _cbg1qx_13, True)
    # Classic Insert menu: "Inkpath Drawing (.kv)..." right under "Image..."!
    after = document.querySelector("#insert-menu-popup [data-insert=\"image\"]")
    if after:
        const b = after.cloneNode(True)
        b.setAttribute("data-insert", "inkpath")
        if b.lastChild and (b.lastChild.nodeType == 3):
            b.lastChild.nodeValue = "Inkpath Drawing (.kv)..."
        after.after(b)
    orig = window.runInsertKind
    if (typeof(orig)) == "function":
        def _cbg1qx_14(kind):
            if kind == "inkpath":
                try:
                    if (typeof(closeInsertMenu)) == "function":
                        closeInsertMenu()
                except Exception as e:
                    pass
                openPicker()
                return
            return orig.apply(this, arguments)
        window.runInsertKind = _cbg1qx_14
_cbg1qx_1()
