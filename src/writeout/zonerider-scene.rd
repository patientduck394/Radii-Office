# radix: js
# =====================================================================
# 3D Scenes from Zonerider in Writeout and Bitbook! Insert > "3D Scene"
# opens Zonerider in a big frame (/zonerider/?embed=1). Build anything,
# press Done, and a picture of the scene goes in at the caret, with the
# whole .zr scene saved inside it (data-zr). Double-click the picture to
# open the scene again and keep editing!
# window.insertZoneriderScene()  ·  window.ZoneriderScene.open(scene) -> Promise of { scene, png } or null
# (shared file: writeout/zonerider-scene.js and bitbook/zonerider-scene.js are the same)
# =====================================================================
def _cbcxlr_1():
    js("'use strict'")
    FRAME = "/zonerider/?embed=1"
    @arrow
    def _cbcxlr_2(msg):
        try:
            if window.OfficeShell:
                window.OfficeShell.toast(msg)
            else:
                alert(msg)
        except Exception as e:
            pass
    toast = _cbcxlr_2
    def injectCss():
        if document.getElementById("zrs-css"):
            return
        st = document.createElement("style")
        st.id = "zrs-css"
        st.textContent = ((((".zrs-back{position:fixed;inset:0;z-index:100000;background:rgba(10,14,20,.55);display:flex;align-items:center;justify-content:center;padding:18px;box-sizing:border-box}" + ".zrs-card{position:relative;width:min(1400px,100%);height:min(900px,100%);border-radius:14px;overflow:hidden;background:#1b1e22;border:1px solid #8fc400;box-shadow:0 24px 70px rgba(0,0,0,.5)}") + ".zrs-frame{display:block;width:100%;height:100%;border:0}") + ".zrs-wait{position:absolute;inset:0;display:flex;align-items:center;justify-content:center;color:#c5ff11;font:600 15px system-ui,sans-serif;pointer-events:none}") + "img.zr-scene{cursor:zoom-in}") + "@media (max-width:640px){.zrs-back{padding:0}.zrs-card{border-radius:0}}"
        document.head.appendChild(st)
    # Zonerider in a frame: resolves with { scene, png } on Done, or null on Cancel
    busy = False
    def open(scene):
        if busy:
            return Promise.resolve(None)
        busy = True
        injectCss()
        @arrow
        def _cbcxlr_3(resolve):
            back = document.createElement("div")
            back.className = "zrs-back"
            back.setAttribute("role", "dialog")
            back.setAttribute("aria-modal", "true")
            back.setAttribute("aria-label", "3D Scene editor (Zonerider)")
            token = Math.random().toString(36).slice(2) + Date.now().toString(36)
            back.innerHTML = ((("<div class=\"zrs-card\"><div class=\"zrs-wait\">Opening Zonerider…</div><iframe class=\"zrs-frame\" title=\"Zonerider 3D editor\" src=\"" + FRAME) + "#t=") + token) + "\"></iframe></div>"
            document.body.appendChild(back)
            frame = back.querySelector("iframe")
            before = document.activeElement
            ready = False
            @arrow
            def _cbcxlr_4(val):
                window.removeEventListener("message", onMsg)
                document.removeEventListener("keydown", onKey, True)
                clearTimeout(timer)
                back.remove()
                busy = False
                try:
                    if before and before.focus:
                        before.focus({"preventScroll": True})
                except Exception as e:
                    pass
                resolve(val)
            finish = _cbcxlr_4
            @arrow
            def _cbcxlr_5(ev):
                if ((ev.origin != location.origin) or (not ev.data)) or (ev.data.t != token):
                    return
                d = ev.data
                if d.zr == "ready":
                    ready = True
                    const w = back.querySelector(".zrs-wait")
                    if w:
                        w.remove()
                    (ev.source or frame.contentWindow).postMessage({"zr": "load", "t": token, "scene": scene or None}, location.origin)
                    try:
                        frame.focus()
                    except Exception as e:
                        pass
                elif d.zr == "done":
                    finish({"scene": d.scene, "png": d.png or ""} if d.scene else None)
                elif d.zr == "cancel":
                    finish(None)
            onMsg = _cbcxlr_5
            # (Escape inside the frame belongs to Zonerider; out here it closes without saving)
            @arrow
            def _cbcxlr_6(ev):
                if (ev.key == "Escape") and (not back.contains(document.activeElement)):
                    ev.preventDefault()
                    finish(None)
            onKey = _cbcxlr_6
            window.addEventListener("message", onMsg)
            document.addEventListener("keydown", onKey, True)
            @arrow
            def _cbcxlr_7():
                if not ready:
                    toast("Zonerider could not be opened! Check your internet connection and try again!")
                    finish(None)
            timer = setTimeout(_cbcxlr_7, 25000)
        return new Promise(_cbcxlr_3)
    window.ZoneriderScene = {"open": open}
    editor = lambda: document.getElementById("wysiwyg-canvas")
    if not editor():
        return
    viewOnly = lambda: document.body.classList.contains("kd-mode-view")
    def caret():
        try:
            const s = window.getSelection()
            if s.rangeCount and editor().contains(s.anchorNode):
                return s.getRangeAt(0).cloneRange()
        except Exception as e:
            pass
        return None
    def saved():
        editor().dispatchEvent(new Event("input", {"bubbles": True}))
        if (typeof(autoSaveCanvasContent)) == "function":
            autoSaveCanvasContent()
    def fill(img, r):
        if r.png:
            img.src = r.png
        img.setAttribute("data-zr", JSON.stringify(r.scene))
        n = (((r.scene.scene and r.scene.scene.object) and r.scene.scene.object.children) or []).length
        img.alt = ((("3D scene (" + n) + " object") + ("" if (n == 1) else "s")) + ")"
    def insert():
        at = caret()
        @arrow
        def _cbcxlr_8(r):
            if not r:
                return
            ed = editor()
            ed.focus()
            try:
                if at:
                    const s = window.getSelection()
                    s.removeAllRanges()
                    s.addRange(at)
            except Exception as e:
                pass
            holder = document.createElement("span")
            holder.className = "img-resize"
            img = document.createElement("img")
            img.className = "zr-scene"
            img.title = "Double-click to edit this 3D scene in Zonerider!"
            img.style.width = "560px"
            fill(img, r)
            holder.appendChild(img)
            if (typeof(fmtInsertNodeAtCaret)) == "function":
                fmtInsertNodeAtCaret(holder)
            else:
                ed.appendChild(holder)
            saved()
            toast("3D scene added! Double-click it to keep editing!")
        open(None).then(_cbcxlr_8)
    window.insertZoneriderScene = insert
    # double-click a scene to open it again
    # (on the document: Writeout can swap its page element, so a listener on it could be left behind)
    @arrow
    def _cbcxlr_9(e):
        img = e.target.closest and e.target.closest("img.zr-scene")
        if (((not img) or (not editor())) or (not editor().contains(img))) or viewOnly():
            return
        e.preventDefault()
        e.stopImmediatePropagation()
        scene = None
        try:
            scene = JSON.parse(img.getAttribute("data-zr") or "null")
        except Exception as err:
            pass
        if not scene:
            toast("This picture lost its scene, so a new one opens!")
        @arrow
        def _cbcxlr_10(r):
            if r:
                fill(img, r)
                saved()
                toast("3D scene updated!")
        open(scene).then(_cbcxlr_10)
    document.addEventListener("dblclick", _cbcxlr_9, True)
    # Classic Insert menu: "3D Scene (Zonerider)..." under the Inkpath item
    after = document.querySelector("#insert-menu-popup [data-insert=\"inkpath\"]") or document.querySelector("#insert-menu-popup [data-insert=\"image\"]")
    if after:
        const b = after.cloneNode(True)
        b.setAttribute("data-insert", "zonerider")
        if b.lastChild and (b.lastChild.nodeType == 3):
            b.lastChild.nodeValue = "3D Scene (Zonerider)..."
        after.after(b)
    orig = window.runInsertKind
    if (typeof(orig)) == "function":
        def _cbcxlr_11(kind):
            if kind == "zonerider":
                try:
                    if (typeof(closeInsertMenu)) == "function":
                        closeInsertMenu()
                except Exception as e:
                    pass
                insert()
                return
            return orig.apply(this, arguments)
        window.runInsertKind = _cbcxlr_11
_cbcxlr_1()
