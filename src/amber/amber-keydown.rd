# radix: js
# =====================================================================
# Keydown in Amber! The same Keydown as Writeout and Bitbook, on slides:
# - type Keydown in any text box (**bold**, *italic*, =B=gel orb=B=, #R(ink),
# #B.neon(glow), $math$, # headings, * bullets and hundreds more) and it
# formats when you press Enter, or when you click away from the box
# - Keydown tab: Re-format and Un-format (one box, this slide, or every
# slide), a Keydown Text Box (write Keydown, see it live, put it on the
# slide), Keydown Styles for the selected text, and the Keydown guide
# Uses writeout/keydown-doc.js (window.kdDoc) and the Keydown style sheets.
# window.AmberKeydown
# =====================================================================
def _cbmghj_1():
    js("'use strict'")
    if (typeof(slides)) == "undefined":
        return
    def _cbmghj_2():
        return window.OfficeShell or None
    OS = _cbmghj_2
    def _cbmghj_3(m):
        try:
            if OS():
                OS().toast(m)
        except Exception as e:
            pass
    toast = _cbmghj_3
    def _cbmghj_4():
        return window.kdDoc or None
    KD = _cbmghj_4
    def _cbmghj_5(s):
        def _cbmghj_6(c):
            return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;", "'": "&#39;"}[c]
        return String("" if (s == None) else s).replace(regex("[&<>\"']", "g"), _cbmghj_6)
    esc = _cbmghj_5
    def _cbmghj_7():
        try:
            renderThumbnails()
            renderActiveSlide()
            if OS():
                OS().sync()
        except Exception as e:
            pass
        try:
            amberQueueSave()
        except Exception as e:
            pass
    redraw = _cbmghj_7
    def _cbmghj_8(el):
        return (el and ((typeof(el.content)) == "string")) and (el.content.trim() != "")
    isText = _cbmghj_8
    def editingSpan():
        if editingElementId is null:
            return None
        return document.querySelector(("#slide-canvas .slide-element[data-el-id=\"" + editingElementId) + "\"] .slide-text-content")
    def slideEl(id):
        def _cbmghj_9(e):
            return e.id == id
        return slides[activeSlideIndex].elements.find(_cbmghj_9) or None
    # A box's HTML formatted or un-formatted off-screen (Keydown reads the page's styles, so the box is on the page while it works)
    shelf = None
    def work(html, fn):
        if not shelf:
            shelf = document.createElement("div")
            shelf.setAttribute("aria-hidden", "true")
            shelf.style.cssText = "position:fixed;left:-30000px;top:0;width:720px;visibility:hidden;pointer-events:none"
            document.body.appendChild(shelf)
        box = document.createElement("span")
        box.className = "slide-text-content"
        box.innerHTML = html
        shelf.appendChild(box)
        try:
            const r = fn(box)
            return {"html": box.innerHTML, "r": r}
        finally:
            box.remove()
    def eachBox(scope, fn):
        list = slides if (scope == "all") else [slides[activeSlideIndex]]
        boxes = 0
        def _cbmghj_10(s):
            def _cbmghj_11(el):
                if (scope == "box") and (el.id != activeElementId):
                    return
                if not isText(el):
                    return
                boxes += 1
                fn(el, s)
            s.elements.forEach(_cbmghj_11)
        list.forEach(_cbmghj_10)
        return boxes
    # ---------- Re-format and Un-format ----------
    def reformat(scope):
        kd = KD()
        if not kd:
            toast("Keydown could not load!")
            return
        if (scope == "box") and (not activeElementId):
            toast("Select a text box first!")
            return
        commitEditing()
        saveState()
        n = 0
        problems = []
        errors = []
        def _cbmghj_12(el, s):
            def _cbmghj_13(box):
                return kd.reformat(box)
            out = work(el.content, _cbmghj_13)
            el.content = out.html
            r = out.r or {}
            n += r.formatted or 0
            def _cbmghj_14(p):
                problems.push({"tag": p.tag, "line": p.line, "slide": slides.indexOf(s) + 1})
            (r.problems or []).forEach(_cbmghj_14)
            def _cbmghj_15(e):
                errors.push(String((e and e.message) or e))
            (r.errors or []).forEach(_cbmghj_15)
        boxes = eachBox(scope, _cbmghj_12)
        redraw()
        if not boxes:
            toast("That object has no text!" if (scope == "box") else ("No slide has any text yet!" if (scope == "all") else "This slide has no text yet!"))
            return
        if errors.length:
            OS().dialog("Re-format hit a problem", ((((("<p class=\"os-dlg-text\">Re-format formatted everything it could, but " + errors.length) + " part") + ("" if (errors.length == 1) else "s")) + " hit an error!</p><pre class=\"os-dlg-text\" style=\"white-space:pre-wrap;max-height:200px;overflow:auto;font-size:11px\">") + esc(errors.slice(0, 5).join("\n"))) + "</pre>", [{"label": "Got it!", "primary": True, "value": True}])
            return
        if problems.length:
            def _cbmghj_16(p):
                return ((((("<li><b>Slide " + p.slide) + ":</b> <code>") + esc(p.tag)) + "</code> in “") + esc(p.line)) + "”</li>"
            OS().dialog("Keydown check", ((((("<p class=\"os-dlg-text\">" + problems.length) + " tag") + (" could" if (problems.length == 1) else "s could")) + " not be formatted! A closing tag may be missing or mistyped:</p><ul class=\"os-dlg-text\" style=\"max-height:260px;overflow:auto;margin:0;padding-left:20px\">") + problems.slice(0, 50).map(_cbmghj_16).join("")) + "</ul>", [{"label": "Got it!", "primary": True, "value": True}])
            return
        toast((("Formatted every slide" if (scope == "all") else ("Formatted the text box" if (scope == "box") else "Formatted this slide")) + ("" if n else " (there was nothing new to format)")) + ", and every Keydown tag checks out!")
    def unformat(scope):
        kd = KD()
        if not kd:
            toast("Keydown could not load!")
            return
        if (scope == "box") and (not activeElementId):
            toast("Select a text box first!")
            return
        commitEditing()
        saveState()
        n = 0
        def _cbmghj_17(el):
            def _cbmghj_18(box):
                return kd.unformat(box)
            out = work(el.content, _cbmghj_18)
            el.content = out.html
            n += out.r or 0
        eachBox(scope, _cbmghj_17)
        redraw()
        toast((((("Un-formatted " + n) + " piece") + ("" if (n == 1) else "s")) + "! Fix any mistakes, then press Re-format!") if n else (("There is no Keydown formatting " + ("in this deck" if (scope == "all") else ("in that box" if (scope == "box") else "on this slide"))) + "!"))
    def commitEditing():
        global editingElementId
        span = editingSpan()
        if not span:
            return
        el = slideEl(editingElementId)
        if el:
            el.content = span.innerHTML
        editingElementId = None
    # ---------- Formatting while you type ----------
    # Enter at the end of a line: that line's Keydown turns into its formatting (like Writeout)
    def _cbmghj_19(e):
        if (((((e.key != "Enter") or e.shiftKey) or e.ctrlKey) or e.metaKey) or e.altKey) or e.isComposing:
            return
        span = editingSpan()
        kd = KD()
        if ((not span) or (not kd)) or (not span.contains(span if (e.target == span) else (window.getSelection().anchorNode or None))):
            return
        done = False
        try:
            done = kd.formatLine(span)
        except Exception as err:
            done = False
        if not done:
            return
        e.preventDefault()
        if done != "line":
            newLineAfter(span)
        span.dispatchEvent(new Event("input", {"bubbles": True}))
    document.addEventListener("keydown", _cbmghj_19, True)
    # A new line after the one just formatted, outside its formatting (so the next words are plain again)
    def newLineAfter(span):
        sel = window.getSelection()
        if not sel.rangeCount:
            return
        n = sel.getRangeAt(0).endContainer
        if n == span:
            n = span.childNodes[Math.max(0, sel.getRangeAt(0).endOffset - 1)] or None
        while (n and n.parentNode) and (n.parentNode != span):
            n = n.parentNode
        # (after a heading, list or other block the next line starts by itself: only the caret needs a place to sit)
        if (n and (n.nodeType == 1)) and regex("^(H[1-6]|DIV|P|UL|OL|BLOCKQUOTE|PRE|TABLE|FIGURE)$", "").test(n.tagName):
            const t = document.createTextNode("​")
            span.insertBefore(t, n.nextSibling)
            const r0 = document.createRange()
            r0.setStart(t, 1)
            r0.collapse(True)
            sel.removeAllRanges()
            sel.addRange(r0)
            return
        br = document.createElement("br")
        if n and (n.parentNode == span):
            span.insertBefore(br, n.nextSibling)
        else:
            span.appendChild(br)
        # (a line break at the very end needs a second one to show the new line)
        if (not br.nextSibling) or (((br.nextSibling.nodeType == 3) and (not br.nextSibling.nodeValue)) and (not br.nextSibling.nextSibling)):
            span.appendChild(document.createElement("br"))
        r = document.createRange()
        r.setStartAfter(br)
        r.collapse(True)
        sel.removeAllRanges()
        sel.addRange(r)
    # Clicking away from a box: anything still written as Keydown in it gets formatted
    # (on the press itself, because Amber redraws the slide on that click before the box ever loses focus)
    def formatAway(span):
        if (((not span) or (span.contentEditable != "true")) or (not KD())) or (not prefs.onBlur):
            return
        if not regex("[#*=~`&$[{!@%^+:;\\\\_,?]", "").test(span.textContent or ""):
            return
        try:
            const r = KD().reformat(span)
            if r and r.formatted:
                span.dispatchEvent(new Event("input", {"bubbles": True}))
        except Exception as err:
            pass
    def _cbmghj_20(e):
        span = editingSpan()
        if (span and (not span.contains(e.target))) and (not (e.target.closest and e.target.closest(".os-menu, .os-dlg, .os-dialog, #os-ribbon"))):
            formatAway(span)
    document.addEventListener("pointerdown", _cbmghj_20, True)
    def _cbmghj_21(e):
        span = e.target if ((e.target and e.target.classList) and e.target.classList.contains("slide-text-content")) else None
        if span and (not ((e.relatedTarget and e.relatedTarget.closest) and e.relatedTarget.closest(".os-menu, #os-ribbon"))):
            formatAway(span)
    document.addEventListener("focusout", _cbmghj_21, True)
    PREF_KEY = "amber_keydown_prefs"
    def _cbmghj_22():
        try:
            return JSON.parse(localStorage.getItem(PREF_KEY) or "{}") or {}
        except Exception as e:
            return {}
    prefs = Object.assign({"onBlur": True}, _cbmghj_22())
    def savePrefs():
        try:
            localStorage.setItem(PREF_KEY, JSON.stringify(prefs))
        except Exception as e:
            pass
    # ---------- A Keydown Text Box: write Keydown, see it live, put it on the slide ----------
    async def textBoxDialog():
        global activeElementId
        kd = KD()
        if (not kd) or (not OS()):
            toast("Keydown could not load!")
            return
        el = slideEl(activeElementId) if activeElementId else None
        editing = el and isText(el)
        start = (kd.htmlToText(el.content) if kd.htmlToText else "") if editing else "# A title\n**Bold**, *italic*, =B=gel orbs=B=, #R(color ink) and $e^{i\\pi}+1=0$!\n* a bullet\n* another one"
        box = document.createElement("div")
        box.className = "akd-dlg"
        box.innerHTML = ((("<p class=\"os-dlg-text\">Write Keydown at the top, and see the slide text below it! " + ("This changes the selected text box." if editing else "It goes on this slide as a new text box.")) + "</p>") + "<div class=\"akd-split\"><textarea class=\"akd-src\" spellcheck=\"false\" aria-label=\"Keydown text\"></textarea><div class=\"akd-prev\" aria-live=\"polite\"></div></div>") + "<p class=\"os-dlg-text akd-hint\">Open the guide from the Keydown tab to see every tag!</p>"
        ta = box.querySelector(".akd-src")
        pv = box.querySelector(".akd-prev")
        ta.value = start
        def _cbmghj_23():
            try:
                pv.innerHTML = kd.textToHtml(ta.value)
            except Exception as e:
                pv.textContent = ta.value
        paint = _cbmghj_23
        ta.addEventListener("input", paint)
        paint()
        def _cbmghj_24():
            ta.focus()
        setTimeout(_cbmghj_24, 30)
        def _cbmghj_25():
            return ta.value
        src = await OS().dialog("Edit as Keydown" if editing else "Keydown Text Box", box, [{"label": "Cancel", "value": None}, {"label": "Update" if editing else "Insert", "primary": True, "value": _cbmghj_25}])
        if (src == None) or (not String(src).trim()):
            return
        saveState()
        html = kd.textToHtml(String(src))
        if editing:
            el.content = html
            redraw()
            toast("Updated the text box!")
            return
        id = (("el-" + Date.now().toString(36)) + "-") + Math.random().toString(36).slice(2, 7)
        lines = String(src).split("\n").length
        slides[activeSlideIndex].elements.push({"id": id, "type": "text", "content": html, "top": 90, "left": 110, "width": 500, "height": Math.min(300, 40 + (lines * 34)), "fontSize": "22px", "color": "#ffffff", "zIndex": slides[activeSlideIndex].elements.length + 1})
        activeElementId = id
        redraw()
        toast("Keydown text box added!")
    # ---------- Keydown Styles: wrap the selected words in a style ----------
    def stylesMenu(anchor):
        kd = KD()
        os = OS()
        if ((not kd) or (not kd.styleCategories)) or (not os):
            def _cbmghj_26():
                pass
            return [{"label": "Keydown could not load!", "icon": "info", "run": _cbmghj_26}]
        saved = None
        try:
            const s = window.getSelection()
            if (s.rangeCount and editingSpan()) and editingSpan().contains(s.anchorNode):
                saved = s.getRangeAt(0).cloneRange()
        except Exception as e:
            pass
        def _cbmghj_27():
            def _cbmghj_28(c):
                def _cbmghj_29():
                    showCat(c)
                return {"label": c.name, "hint": c.styles.length + " styles", "icon": "sparkle", "run": _cbmghj_29}
            return kd.styleCategories().map(_cbmghj_28)
        cats = _cbmghj_27
        def _cbmghj_30(cat):
            items = [{"header": ((cat.name + " (") + cat.styles.length) + ")"}]
            def _cbmghj_31(st):
                tag = "mark" if (st.tag == "mark") else (st.tag or "span")
                b = document.createElement("button")
                b.type = "button"
                b.className = "os-mitem kd-style-pick"
                b.title = (st.open + "text") + st.close
                b.innerHTML = (((((((("<span class=\"os-mlabel\"><" + tag) + (((" class=\"" + esc(st.cls)) + "\"") if st.cls else "")) + ">") + esc(st.label)) + "</") + tag) + "></span><span class=\"os-mkbd\">") + esc((st.open + "…") + st.close)) + "</span>"
                def _cbmghj_32(e):
                    e.preventDefault()
                b.addEventListener("mousedown", _cbmghj_32)
                def _cbmghj_33():
                    os.closeMenu()
                    span = editingSpan()
                    if ((not span) or (not saved)) or (not span.contains(saved.startContainer)):
                        toast("Double-click a text box and select some words first, then pick a style!")
                        return
                    kd.applyStyle(saved, st.tag, st.cls)
                    span.dispatchEvent(new Event("input", {"bubbles": True}))
                b.addEventListener("click", _cbmghj_33)
                items.push({"node": b})
            cat.styles.forEach(_cbmghj_31)
            def _cbmghj_34():
                def _cbmghj_35():
                    os.openMenu(anchor, cats(), {"cls": "kd-style-menu"})
                setTimeout(_cbmghj_35, 0)
            items.push({"sep": True}, {"label": "← All categories", "icon": "chevLeft", "run": _cbmghj_34})
            def _cbmghj_36():
                os.openMenu(anchor, items, {"cls": "kd-style-menu"})
            setTimeout(_cbmghj_36, 0)
        showCat = _cbmghj_30
        return cats()
    # ---------- The guide ----------
    def guide():
        if not OS():
            return
        html = window.kdBuildGuideHTML() if ((typeof(window.kdBuildGuideHTML)) == "function") else ""
        OS().dialog("Keydown guide", ("<p class=\"os-dlg-text\">Keydown works in every Amber text box! Type a tag, then press Enter or click away, and it formats!</p><div class=\"akd-guide keydown-doc\">" + (html or "The guide could not load!")) + "</div>", [{"label": "Got it!", "primary": True, "value": True}])
    # ---------- Look ----------
    st = document.createElement("style")
    # (Amber's text boxes are flexboxes, which would put every formatted piece side by side and drop the spaces and line breaks:
    # a box with formatting inside flows like normal text, still centered top to bottom)
    st.textContent = ((((((".slide-text-content:has(> *){display:block;align-content:center;overflow-wrap:break-word}" + ".slide-text-content > :is(h1,h2,h3,h4,p,ul,ol,blockquote,div,pre){margin-top:0;margin-bottom:.2em}") + ".slide-text-content .kd-math{display:inline-block}") + ".akd-split{display:grid;grid-template-columns:minmax(0,1fr);gap:10px;width:100%}.akd-src,.akd-prev{box-sizing:border-box;width:100%}") + ".akd-src{min-height:150px;resize:vertical;font:13px/1.5 \"JetBrains Mono\",ui-monospace,monospace;padding:10px;border-radius:10px;border:1px solid #fcd34d;background:#fffdf5;color:#1c1917}") + ".akd-prev{min-height:120px;max-height:260px;overflow:auto;padding:12px 14px;border-radius:10px;background:linear-gradient(135deg,#1e293b,#0f172a);color:#fff;font-size:20px;line-height:1.35}") + ".akd-guide{max-height:60vh;overflow:auto;width:min(860px,82vw)}.akd-hint{opacity:.75;font-size:12px}") + ""
    document.head.appendChild(st)
    # Keydown Next (custom @style tags, {{live values}}, ::blocks) on every slide's text boxes (not the one being typed in)
    def next(rootEl):
        if (not window.KeydownNext) or (not rootEl):
            return
        def _cbmghj_37(span):
            if span.contentEditable == "true":
                return
            try:
                window.KeydownNext.apply(span, {"editing": False})
            except Exception as e:
                pass
        rootEl.querySelectorAll(".slide-text-content").forEach(_cbmghj_37)
    def _cbmghj_38():
        orig = window.renderActiveSlide
        if (typeof(orig)) == "function":
            def _cbmghj_39():
                r = orig.apply(this, arguments)
                next(document.getElementById("slide-canvas"))
                return r
            window.renderActiveSlide = _cbmghj_39
    _cbmghj_38()
    def _cbmghj_40(v):
        if v == undefined:
            return prefs.onBlur
        prefs.onBlur = not (not v)
        savePrefs()
    def _cbmghj_41(html):
        def _cbmghj_42(b):
            return KD().reformat(b)
        return work(html, _cbmghj_42).html
    window.AmberKeydown = {"reformat": reformat, "unformat": unformat, "textBox": textBoxDialog, "stylesMenu": stylesMenu, "guide": guide, "onBlur": _cbmghj_40, "format": _cbmghj_41, "next": next}
_cbmghj_1()
