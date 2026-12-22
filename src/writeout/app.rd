# radix: js
# ==========================================
# PART 1: GLOBAL ELEMENT SELECTORS & STATE
# ==========================================
canvas = document.getElementById("wysiwyg-canvas")
sidebar = document.getElementById("sidebar")
toggleZone = document.getElementById("toggle-zone")
toggleIcon = document.getElementById("toggle-icon")
# Track active document tracking loops
currentActivePadId = "1"
isInitialBootSync = True
# CRITICAL FLAG: Blocks empty save overwrites on refresh
# Temporary volatile memory variable to hold your Table notes while app stays open
temporaryTableScratchContent = "<h1>One-Time Table Pad</h1><p>This is a temporary scratch space. Everything typed here will wipe completely clean when you close or refresh the app...</p>"
def loadActivePadDataStream(padId):
    # Only execute autoSave if we are NOT on the initial application boot cycle
    if not isInitialBootSync:
        autoSaveCanvasContent()
    currentActivePadId = padId
    # Synchronize your left side button highlighting states precisely
    @arrow
    def _cbauyz_1(btn):
        if btn.getAttribute("data-pad") == padId:
            btn.classList.add("active")
        else:
            btn.classList.remove("active")
    document.querySelectorAll(".pad-toggle-btn").forEach(_cbauyz_1)
    # --- FORCE NATIVE INLINE STRUCTURAL BLOCKING ---
    # Forces the browser engine to drop clean <div> rows on enter instead of bloated paragraphs
    document.execCommand("defaultParagraphSeparator", False, "div")
    # Lower the gate flag right after our very first clean boot load completes
    isInitialBootSync = False
def autoSaveCanvasContent():
    # Prevent saves if initial boot streaming is still executing setup hooks
    if (not canvas) or isInitialBootSync:
        return
    # One serialization per save: innerHTML is the expensive part on big docs!
    htmlNow = canvas.innerHTML
    if currentActivePadId == "3":
        temporaryTableScratchContent = htmlNow
    else:
        const saveKeyId = f"writedown_save_slot_{currentActivePadId}"
        localStorage.setItem(saveKeyId, htmlNow)
    # Keep the tab snapshot in lockstep (programmatic edits fire no input event)!
    try:
        if ((typeof(kdActiveTab)) == "function") and ((typeof(kdSaveTabs)) == "function"):
            const t = kdActiveTab()
            if t:
                t.html = htmlNow
            kdSaveTabs()
    except Exception as e:
        pass
# Intercept characters and input modifications to process notes
if canvas:
    canvas.addEventListener("input", autoSaveCanvasContent)
# ==========================================
# PART 2: AUDIO SOUND EFFECTS ENGINE
# ==========================================
def playAeroClickSound(frequency=600, duration=0.08):
    try:
        js(r"""const ctx = window.audioCtx || new (window.AudioContext || window.webkitAudioContext)();""")
        declare ctx
        if not window.audioCtx:
            window.audioCtx = ctx
        const oscillator = ctx.createOscillator()
        const gainNode = ctx.createGain()
        oscillator.type = "sine"
        oscillator.frequency.value = frequency
        gainNode.gain.setValueAtTime(0.04, ctx.currentTime)
        gainNode.gain.exponentialRampToValueAtTime(0.001, ctx.currentTime + duration)
        oscillator.connect(gainNode)
        gainNode.connect(ctx.destination)
        oscillator.start()
        oscillator.stop(ctx.currentTime + duration)
    except Exception as e:
        pass
# ==========================================
# PART 3: UI SIDEBAR & FULL CANVAS PAD SELECTION
# ==========================================
# ==========================================
# PART 3: UI SIDEBAR BUTTON INTERACTIVE LOGIC
# ==========================================
if toggleZone:
    def _cbauyz_2():
        playAeroClickSound(450, 0.12)
        sidebar.classList.toggle("collapsed")
        sidebarCollapsed = sidebar.classList.contains("collapsed")
        if toggleIcon:
            toggleIcon.style.transform = "rotate(180deg)" if sidebarCollapsed else "rotate(0deg)"
        # Opening the sidebar moves keyboard focus straight into it!
        if (not sidebarCollapsed) and ((typeof(sidebar.focus)) == "function"):
            try:
                sidebar.focus()
            except Exception as e:
                pass
    toggleZone.addEventListener("click", _cbauyz_2)
# RESTORED SIDEBAR ACTIONS: Handlers strictly trigger our explicit filesystem saving loops
@arrow
def _cbauyz_3(btn):
    def _cbauyz_4():
        # Play the responsive audio blip on every button hover click state
        playAeroClickSound(550, 0.1)
        # The Download button toggles its own popup via inline onclick — skip it here!
        if btn.id == "download-menu-btn":
            return
        # Use short checks to handle your import actions cleanly based on button text
        actionLabelText = btn.innerText.trim().toLowerCase()
        if actionLabelText.includes("import"):
            document.getElementById("file-loader-gate").click()
    btn.addEventListener("click", _cbauyz_4)
document.querySelectorAll(".pad-toggle-btn, #btn-one-time-table").forEach(_cbauyz_3)
def initializeAmbientDroplets():
    dropletCount = 6
    cfor let i = 0; i < dropletCount; i += 1:
        const drop = document.createElement("div")
        drop.className = "ambient-droplet"
        const size = (Math.random() * 80) + 40
        drop.style.width = size + "px"
        drop.style.height = size + "px"
        drop.style.top = (Math.random() * 80) + "vh"
        drop.style.left = (Math.random() * 90) + "vw"
        drop.style.animationDelay = (Math.random() * (-15)) + "s"
        drop.style.animationDuration = ((Math.random() * 10) + 15) + "s"
        document.body.appendChild(drop)
# Floating spheres on/off (Settings persists writeout_hide_ambient = '1')!
def kdAmbientHidden():
    try:
        return localStorage.getItem("writeout_hide_ambient") == "1"
    except Exception as e:
        return False
try:
    if kdAmbientHidden() and document.body:
        document.body.classList.add("hide-ambient")
except Exception as e:
    pass
if not kdAmbientHidden():
    initializeAmbientDroplets()
# Launch on application boot directly to Slot 1
# ==========================================
# PART 4: KEYDOWN SHORTCUT & MACRO ENGINE (SECTION A)
# ==========================================
if canvas:
    def _cbauyz_5(e):
        pb = e.target.closest(".kd-pagebreak") if (e.target and e.target.closest) else None
        if (not pb) or (not canvas.contains(pb)):
            return
        r = document.createRange()
        r.selectNode(pb)
        s = window.getSelection()
        s.removeAllRanges()
        s.addRange(r)
    canvas.addEventListener("click", _cbauyz_5)
    def _cbauyz_6(e):
        # --- TAB: Tab indents the line and Shift+Tab outdents it (inside code, Tab types a tab)! ---
        if ((((((e.key == "Tab") and (not e.ctrlKey)) and (not e.metaKey)) and (not e.altKey)) and e.target) and (e.target.tagName != "INPUT")) and (e.target.tagName != "TEXTAREA"):
            e.preventDefault()
            const tabAt = window.getSelection().anchorNode
            const tabEl = tabAt and (tabAt.parentElement if (tabAt.nodeType == 3) else tabAt)
            if (((not e.shiftKey) and tabEl) and tabEl.closest) and tabEl.closest("pre"):
                document.execCommand("insertText", False, "\t")
                return
            if (typeof(fmtIndentBlocks)) == "function":
                fmtIndentBlocks((-1) if e.shiftKey else 1)
            return
        # --- PAGE BREAK: Backspace at the start of the line after it, Delete at the end of the line before it, or Delete on the selected break, take it away ---
        if ((((((e.key == "Backspace") or (e.key == "Delete")) and (not e.ctrlKey)) and (not e.metaKey)) and (not e.altKey)) and ((typeof(kdRemovePageBreakAtCaret)) == "function")) and kdRemovePageBreakAtCaret(e.key == "Backspace"):
            e.preventDefault()
            return
        # --- PAGE BREAK: Ctrl/Cmd+Enter starts a new page, like Word! ---
        if ((((((e.ctrlKey or e.metaKey) and (not e.altKey)) and (not e.shiftKey)) and (e.key == "Enter")) and e.target) and (e.target.tagName != "INPUT")) and (e.target.tagName != "TEXTAREA"):
            e.preventDefault()
            if (typeof(runInsertKind)) == "function":
                runInsertKind("pagebreak")
            return
        # --- DENT SHORTCUTS: Ctrl/Cmd+[ outdents, Ctrl/Cmd+] indents! ---
        if (e.ctrlKey or e.metaKey) and ((e.key == "[") or (e.key == "]")):
            e.preventDefault()
            if (typeof(fmtIndentBlocks)) == "function":
                fmtIndentBlocks(1 if (e.key == "]") else (-1))
            return
        # --- STYLE SHORTCUTS: Ctrl/Cmd+B/I/U on selections, Ctrl/Cmd+S exports! ---
        if (((e.ctrlKey or e.metaKey) and e.target) and (e.target.tagName != "INPUT")) and (e.target.tagName != "TEXTAREA"):
            const k = String(e.key or "").toLowerCase()
            if ((k == "b") or (k == "i")) or (k == "u"):
                const sel = window.getSelection()
                if (sel.rangeCount and (not sel.isCollapsed)) and canvas.contains(sel.anchorNode):
                    e.preventDefault()
                    # Hand-rolled toggle first (Windows-safe!), execCommand fallback inside!
                    if (typeof(applyTextFormatting)) == "function":
                        applyTextFormatting("bold" if (k == "b") else ("italic" if (k == "i") else "underline"))
                return
            if k == "s":
                e.preventDefault()
                if (typeof(exportKeydownFile)) == "function":
                    exportKeydownFile()
                return
        selection = window.getSelection()
        if not selection.rangeCount:
            return
        range = selection.getRangeAt(0)
        # --- EMPTY FORMAT EXIT: Enter inside an empty chip/format clears it + line breaks! ---
        if ((e.key == "Enter") and (not e.ctrlKey)) and (not e.metaKey):
            const ae = document.activeElement
            const aNodeX = selection.anchorNode
            const inField = (ae and regex("^(INPUT|TEXTAREA|SELECT)$", "").test(ae.tagName)) or ((aNodeX and (aNodeX.nodeType == 1)) and regex("^(INPUT|TEXTAREA|SELECT|BUTTON)$", "").test(aNodeX.tagName))
            # --- FOOTNOTES: "[^1]: text" + Enter becomes the definition block! ---
            if ((not inField) and (not (((window.kdDoc and kdDoc.inFence) and selection.anchorNode) and kdDoc.inFence(selection.anchorNode, canvas)))) and kdTryFootnoteEnter(e, selection, range):
                return
            # --- ENTER AT THE END OF A LINE: every Keydown tag on the line turns into its formatting, right where it is! ---
            const kdLineDone = kdDoc.formatLine(canvas) if ((not inField) and window.kdDoc) else False
            if kdLineDone:
                e.preventDefault()
                # ('line' means a whole block was made and a fresh line already waits below it)
                if kdLineDone != "line":
                    try:
                        if (typeof(window.kdSplitBlock)) == "function":
                            window.kdSplitBlock()
                        else:
                            document.execCommand("insertParagraph")
                    except Exception as err:
                        pass
                if (typeof(autoSaveCanvasContent)) == "function":
                    autoSaveCanvasContent()
                return
            def _cbauyz_7():
                startEl = None
                if aNodeX:
                    startEl = aNodeX.parentElement if (aNodeX.nodeType == Node.TEXT_NODE) else aNodeX
                INLINE_FMT = {"SPAN": 0, "B": 0, "STRONG": 0, "I": 0, "EM": 0, "U": 0, "S": 0, "STRIKE": 0, "CODE": 0, "FONT": 0, "A": 0}
                BLOCK_FMT = {"BLOCKQUOTE": 0, "H1": 0, "H2": 0, "H3": 0}
                def _cbauyz_8(el):
                    if (((not el) or (el.nodeType != 1)) or (el == canvas)) or (not canvas.contains(el)):
                        return False
                    if el.querySelector("input,textarea,button,select,[contenteditable=\"false\"]"):
                        return False
                    if (el.textContent or "").replace(regex("[\\s\\u200B]", "g"), "") != "":
                        return False
                    tag = el.tagName
                    if tag == "SPAN":
                        return not (not (el.className and String(el.className).trim()))
                    if (tag in INLINE_FMT) or (tag in BLOCK_FMT):
                        return True
                    if ((((tag == "DIV") or (tag == "P")) or (tag == "LI")) and el.className) and String(el.className).trim():
                        return True
                    return False
                isEmptyFmt = _cbauyz_8
                outer = None
                probe = startEl
                while probe and isEmptyFmt(probe):
                    outer = probe
                    probe = probe.parentElement
                if not outer:
                    return False
                e.preventDefault()
                playAeroClickSound(600, 0.08)
                parent = outer.parentNode
                wasBlock = regex("^(DIV|P|LI|H1|H2|H3|BLOCKQUOTE|UL|OL)$", "").test(outer.tagName)
                fresh = document.createElement("div")
                fresh.appendChild(document.createElement("br"))
                if wasBlock:
                    parent.insertBefore(fresh, outer)
                    outer.remove()
                else:
                    outer.remove()
                    let block = parent
                    while (block and (block != canvas)) and (not regex("^(DIV|P|LI|H1|H2|H3|BLOCKQUOTE|UL|OL)$", "").test(block.tagName)):
                        block = block.parentNode
                    if (not block) or (block == canvas):
                        canvas.appendChild(fresh)
                    else:
                        block.parentNode.insertBefore(fresh, block.nextSibling)
                nr = document.createRange()
                nr.setStart(fresh, 0)
                nr.collapse(True)
                selection.removeAllRanges()
                selection.addRange(nr)
                if window.KdBlockEditor:
                    try:
                        fresh.setAttribute("contenteditable", "true")
                        fresh.focus({"preventScroll": True})
                        selection.removeAllRanges()
                        selection.addRange(nr)
                        window.KdBlockEditor.keepFocus()
                    except Exception as err:
                        pass
                if (typeof(autoSaveCanvasContent)) == "function":
                    autoSaveCanvasContent()
                return True
            if (not inField) and _cbauyz_7():
                return
        # --- ESCAPE MECHANIC: Break out cleanly to the right when typing \\ ---
        if (e.key == " ") or (e.key == "Enter"):
            const container = range.startContainer
            const formattingWrapper = container.parentElement.closest("span, code, strong, em") if (container.nodeType == Node.TEXT_NODE) else container.closest("span, code, strong, em")
            if formattingWrapper and (formattingWrapper != canvas):
                const textContent = formattingWrapper.innerText or formattingWrapper.textContent
                if textContent.endsWith("\\\\"):
                    e.preventDefault()
                    playAeroClickSound(550, 0.08)
                    # 1. Strip the trailing \\ from the wrapper
                    formattingWrapper.innerText = textContent.slice(0, -2)
                    # 2. Create a clean text node with a space outside to the right
                    const outerTextNode = document.createTextNode(" ")
                    formattingWrapper.parentNode.insertBefore(outerTextNode, formattingWrapper.nextSibling)
                    # 3. Force focus and move the cursor directly into the new node
                    const newRange = document.createRange()
                    newRange.setStart(outerTextNode, 1)
                    newRange.collapse(True)
                    selection.removeAllRanges()
                    selection.addRange(newRange)
                    autoSaveCanvasContent()
                    return
        textNode = range.startContainer
        if textNode.nodeType != Node.TEXT_NODE:
            return
        rawNodeTextValue = textNode.nodeValue
        currentCaretOffset = range.startOffset
        # Unifying all line tracking under your exact variable name match
        currentLineText = rawNodeTextValue.substring(0, currentCaretOffset)
        # Keydown never formats on Space: tags, headings, bullets, math and blocks format on Enter (or with Re-format)!
        if e.key == " ":
            return
        if e.key == " ":
            # --- Double Colon Visual Component Injections ---
            # --- QUICK BLOCKS: "> " becomes a blockquote, "* " a bulleted list! ---
            if currentLineText == ">":
                e.preventDefault()
                playAeroClickSound(750, 0.12)
                const bq = document.createElement("blockquote")
                bq.className = "blockquote-list"
                const bzw = document.createTextNode("​")
                bq.appendChild(bzw)
                range.insertNode(bq)
                textNode.nodeValue = ""
                const bnr = document.createRange()
                bnr.setStart(bzw, 1)
                bnr.collapse(True)
                selection.removeAllRanges()
                selection.addRange(bnr)
                if (typeof(autoSaveCanvasContent)) == "function":
                    autoSaveCanvasContent()
                return
            if currentLineText == "*":
                e.preventDefault()
                playAeroClickSound(750, 0.12)
                const ul = document.createElement("ul")
                ul.className = "bulleted-list"
                const li = document.createElement("li")
                const lzw = document.createTextNode("​")
                li.appendChild(lzw)
                ul.appendChild(li)
                range.insertNode(ul)
                textNode.nodeValue = ""
                const lnr = document.createRange()
                lnr.setStart(lzw, 1)
                lnr.collapse(True)
                selection.removeAllRanges()
                selection.addRange(lnr)
                if (typeof(autoSaveCanvasContent)) == "function":
                    autoSaveCanvasContent()
                return
            # --- LINE SHORTCUTS: "# " "## " "### " are headings, "#### " to "###### " more headings, "#= " the mega header, "* " a list! ---
            if regex("^(#{1,6}|#=|[*+\\-.~=])$", "").test(currentLineText) and (not ((textNode.parentNode and textNode.parentNode.closest) and textNode.parentNode.closest("h1,h2,h3,h4,h5,h6,li,pre,code,blockquote"))):
                e.preventDefault()
                playAeroClickSound(750, 0.12)
                const lvl = currentLineText.length
                let blockEl
                let holder
                if regex("^[*+\\-.~=]$", "").test(currentLineText):
                    blockEl = document.createElement("ul")
                    blockEl.className = "bulleted-list" + ({"-": " kd-bl-dash", "+": " kd-bl-plus", ".": " kd-bl-ring", "~": " kd-bl-diamond", "=": " kd-bl-arrow"}[currentLineText] or "")
                    holder = document.createElement("li")
                    blockEl.appendChild(holder)
                else:
                    const mega = currentLineText == "#="
                    blockEl = document.createElement("h1" if mega else ("h" + lvl))
                    blockEl.className = "mega-header" if mega else ("header-" + lvl)
                    holder = blockEl
                const hzw = document.createTextNode("​")
                holder.appendChild(hzw)
                range.insertNode(blockEl)
                textNode.nodeValue = ""
                const hnr = document.createRange()
                hnr.setStart(hzw, 1)
                hnr.collapse(True)
                selection.removeAllRanges()
                selection.addRange(hnr)
                if (typeof(autoSaveCanvasContent)) == "function":
                    autoSaveCanvasContent()
                return
            # --- LaTeX: "$x^2$" or "$$...$$" then Space becomes typeset math (latex.js)! ---
            if ((typeof(window.kdMathTryConvert)) == "function") and window.kdMathTryConvert(e, currentLineText, textNode, range, selection):
                return
            # --- FOOTNOTES: "[^1] " becomes a linkable chip, "[^1]: text " a definition! ---
            if kdTryFootnoteSpace(e, currentLineText, textNode, range, selection):
                return
            # --- ::name{your text} : a block with your own text in it (| splits a title from its text)! ---
            if (window.kdDoc and regex("^::[a-z]+\\{[^}]*\\}$", "").test(currentLineText)) and kdDoc.blockFromLine(currentLineText):
                e.preventDefault()
                playAeroClickSound(750, 0.12)
                const blockTpl = document.createElement("template")
                blockTpl.innerHTML = kdDoc.blockFromLine(currentLineText)
                const blockEl = blockTpl.content.firstElementChild
                range.insertNode(blockEl)
                textNode.nodeValue = ""
                const afterBlock = document.createTextNode("​ ")
                blockEl.parentNode.insertBefore(afterBlock, blockEl.nextSibling)
                range.setStart(afterBlock, 1)
                range.collapse(True)
                selection.removeAllRanges()
                selection.addRange(range)
                if (typeof(kdHydrateInteractions)) == "function":
                    try:
                        kdHydrateInteractions()
                    except Exception as err:
                        pass
                if (typeof(autoSaveCanvasContent)) == "function":
                    autoSaveCanvasContent()
                return
            if currentLineText == "::glass":
                e.preventDefault()
                playAeroClickSound(750, 0.15)
                const glassBlock = document.createElement("div")
                glassBlock.className = "aero-glass-block"
                glassBlock.innerHTML = "Glass Header"
                range.insertNode(glassBlock)
                textNode.nodeValue = ""
                const targetNode = document.createTextNode("​ ")
                glassBlock.parentNode.insertBefore(targetNode, glassBlock.nextSibling)
                range.setStart(targetNode, 1)
                range.collapse(True)
                selection.removeAllRanges()
                selection.addRange(range)
                return
            if currentLineText == "::bubble":
                e.preventDefault()
                playAeroClickSound(850, 0.08)
                const bubbleSpan = document.createElement("span")
                bubbleSpan.className = "aqua-bubble-text"
                bubbleSpan.innerText = "Liquid Stream"
                range.insertNode(bubbleSpan)
                textNode.nodeValue = ""
                const targetNode = document.createTextNode(" ")
                bubbleSpan.parentNode.insertBefore(targetNode, bubbleSpan.nextSibling)
                range.setStart(targetNode, 1)
                range.collapse(True)
                selection.removeAllRanges()
                selection.addRange(range)
                return
            if currentLineText == "::alert":
                e.preventDefault()
                playAeroClickSound(300, 0.2)
                const alertPlate = document.createElement("div")
                alertPlate.className = "tactile-alert-plate"
                alertPlate.innerHTML = "<div class=\"alert-icon-orb\">!</div> ⚠️ CRITICAL WARNING SYSTEM INITIALIZED"
                range.insertNode(alertPlate)
                textNode.nodeValue = ""
                const targetNode = document.createTextNode("​ ")
                alertPlate.parentNode.insertBefore(targetNode, alertPlate.nextSibling)
                range.setStart(targetNode, 1)
                range.collapse(True)
                selection.removeAllRanges()
                selection.addRange(range)
                return
            if currentLineText == "::media":
                e.preventDefault()
                playAeroClickSound(900, 0.05)
                const playerDeck = document.createElement("div")
                playerDeck.className = "media-track-wrap"
                playerDeck.contentEditable = "true"
                playerDeck.innerHTML = "<span class=\"media-track-text\">NOW PLAYING: Track_Audio_Stream.wav</span><div class=\"media-control-orb\"></div>"
                range.insertNode(playerDeck)
                textNode.nodeValue = ""
                const targetNode = document.createTextNode("​ ")
                playerDeck.parentNode.insertBefore(targetNode, playerDeck.nextSibling)
                range.setStart(targetNode, 1)
                range.collapse(True)
                selection.removeAllRanges()
                selection.addRange(range)
                return
            # --- Injected 3D Aqua Box Element Shortcut ---
            if currentLineText == "::aqua":
                e.preventDefault()
                playAeroClickSound(850, 0.15)
                # 1. Build the background container (Non-editable structure wrapper)
                const aquaBox = document.createElement("div")
                aquaBox.className = "aqua-aero-box"
                aquaBox.setAttribute("contenteditable", "false")
                # 2. Build the explicit foreground text area layer (EDIT-SAFE NODE)
                const innerContent = document.createElement("div")
                innerContent.className = "aqua-box-content"
                innerContent.setAttribute("contenteditable", "true")
                # UNLOCKS EDITING CODES
                innerContent.innerHTML = "🌊 Start typing your aqua summary notes here..."
                # 3. Spawning the interactive upward-floating bubble clusters
                const bubbleCount = 5
                cfor let i = 0; i < bubbleCount; i += 1:
                    const orb = document.createElement("div")
                    orb.className = "aero-box-orb"
                    const size = (Math.random() * 25) + 15
                    orb.style.width = size + "px"
                    orb.style.height = size + "px"
                    orb.style.left = ((Math.random() * 80) + 10) + "%"
                    orb.style.animationDelay = (Math.random() * 4) + "s"
                    orb.style.animationDuration = ((Math.random() * 3) + 4) + "s"
                    aquaBox.appendChild(orb)
                aquaBox.appendChild(innerContent)
                range.insertNode(aquaBox)
                textNode.nodeValue = ""
                # 4. Force cursor focus cleanly INSIDE the newly generated text box area layer
                const newRange = document.createRange()
                newRange.selectNodeContents(innerContent)
                newRange.collapse(False)
                # Snap caret end position bounds
                selection.removeAllRanges()
                selection.addRange(newRange)
                innerContent.focus()
                return
            if currentLineText == "::code":
                e.preventDefault()
                playAeroClickSound(750, 0.12)
                const codeBlockWrapper = document.createElement("div")
                codeBlockWrapper.className = "writedown-code-block"
                codeBlockWrapper.setAttribute("contenteditable", "false")
                const header = document.createElement("div")
                header.className = "code-block-header"
                header.innerHTML = "<span>CODE SPEC</span>"
                const contentArea = document.createElement("pre")
                contentArea.className = "code-block-content"
                contentArea.setAttribute("contenteditable", "true")
                contentArea.innerText = "// Write text lines here..."
                codeBlockWrapper.appendChild(header)
                codeBlockWrapper.appendChild(contentArea)
                range.insertNode(codeBlockWrapper)
                textNode.nodeValue = ""
                const newRange = document.createRange()
                newRange.selectNodeContents(contentArea)
                newRange.collapse(False)
                selection.removeAllRanges()
                selection.addRange(newRange)
                contentArea.focus()
                return
            # --- Helper Function to Spawn Edit-Safe Colored Bubble Boxes ---
            def createAeroBubbleBox(themeClass, placeholderText, textNode, range, selection):
                playAeroClickSound(850, 0.15)
                const wrapper = document.createElement("div")
                wrapper.className = "aqua-aero-box " + themeClass
                wrapper.setAttribute("contenteditable", "false")
                const innerContent = document.createElement("div")
                innerContent.className = "aqua-box-content"
                innerContent.setAttribute("contenteditable", "true")
                innerContent.innerHTML = placeholderText
                const bubbleCount = 5
                cfor let i = 0; i < bubbleCount; i += 1:
                    const orb = document.createElement("div")
                    orb.className = "aero-box-orb"
                    const size = (Math.random() * 25) + 15
                    orb.style.width = size + "px"
                    orb.style.height = size + "px"
                    orb.style.left = ((Math.random() * 80) + 10) + "%"
                    orb.style.animationDelay = (Math.random() * 4) + "s"
                    orb.style.animationDuration = ((Math.random() * 3) + 4) + "s"
                    wrapper.appendChild(orb)
                wrapper.appendChild(innerContent)
                range.insertNode(wrapper)
                textNode.nodeValue = ""
                const newRange = document.createRange()
                newRange.selectNodeContents(innerContent)
                newRange.collapse(False)
                selection.removeAllRanges()
                selection.addRange(newRange)
                innerContent.focus()
            # --- New Multi-Color Bubble Box Shortcut Intercepts ---
            if currentLineText == "::emerald":
                e.preventDefault()
                createAeroBubbleBox("aqua-emerald-box", "🌿 Start writing your eco-project logs here...", textNode, range, selection)
                return
            if currentLineText == "::amber":
                e.preventDefault()
                createAeroBubbleBox("aqua-amber-box", "☀️ Start writing your highlight notes here...", textNode, range, selection)
                return
            if currentLineText == "::crimson":
                e.preventDefault()
                createAeroBubbleBox("aqua-crimson-box", "🚨 Start writing urgent system tasks here...", textNode, range, selection)
                return
            if currentLineText == "::amethyst":
                e.preventDefault()
                createAeroBubbleBox("aqua-amethyst-box", "🔮 Start writing creative drafts here...", textNode, range, selection)
                return
            # --- Helper Function to Spawn Edit-Safe Embossed Glass Header Panels ---
            # --- Helper Function to Spawn 100% Fully Editable Glass Header Panels ---
            def createAeroGlassPanel(themeClass, headerLabel, placeholderText, textNode, range, selection):
                playAeroClickSound(750, 0.12)
                # 1. Build the main structural chassis
                panelWrapper = document.createElement("div")
                panelWrapper.className = "aero-glass-panel " + themeClass
                panelWrapper.setAttribute("contenteditable", "true")
                # Unlocks typing across the entire container
                # 2. Build the top header banner deck (NOW OPEN FOR TYPING)
                const header = document.createElement("div")
                header.className = "glass-panel-header"
                # Using a span inside ensures your custom font properties apply cleanly
                headerSpan = document.createElement("span")
                headerSpan.innerText = headerLabel
                headerSpan.setAttribute("placeholder", "CLICK TO NAMING...")
                # Set title placeholder bounds
                header.appendChild(headerSpan)
                # 3. Build the inner text area paragraph element
                const contentArea = document.createElement("p")
                contentArea.className = "glass-panel-content"
                contentArea.innerHTML = placeholderText
                # 4. Assemble the layout node tree
                panelWrapper.appendChild(header)
                panelWrapper.appendChild(contentArea)
                range.insertNode(panelWrapper)
                textNode.nodeValue = ""
                # 5. Force selection caret inside the body paragraph layer by default
                const newRange = document.createRange()
                newRange.selectNodeContents(contentArea)
                newRange.collapse(False)
                selection.removeAllRanges()
                selection.addRange(newRange)
                contentArea.focus()
            # --- New 3D Embossed Glass Panel Macro Intercepts ---
            if currentLineText == "::gsky":
                e.preventDefault()
                createAeroGlassPanel("panel-sky", "🔹 SKY COMPONENT", "Start writing sky log notes here...", textNode, range, selection)
                return
            if currentLineText == "::gemerald":
                e.preventDefault()
                createAeroGlassPanel("panel-emerald", "🌿 ECO COMPONENT", "Start writing organic project logs here...", textNode, range, selection)
                return
            if currentLineText == "::gamber":
                e.preventDefault()
                createAeroGlassPanel("panel-amber", "☀️ AMBER MATRIX", "Start writing highlights or bullet specs here...", textNode, range, selection)
                return
            if currentLineText == "::gcrimson":
                e.preventDefault()
                createAeroGlassPanel("panel-crimson", "🚨 ALERT MANIFEST", "Start writing urgent warning items here...", textNode, range, selection)
                return
            if currentLineText == "::foldout":
                e.preventDefault()
                playAeroClickSound(750, 0.12)
                # 1. Build the main parent box (Container Chassis)
                const foldoutBox = document.createElement("div")
                foldoutBox.className = "aero-foldout-panel"
                foldoutBox.setAttribute("contenteditable", "false")
                # Secures parent layout frameworks
                # 2. Build the top header panel banner deck strip
                const header = document.createElement("div")
                header.className = "foldout-panel-header"
                # Tactile caret toggle button arrow orb matching your wireframe example
                const arrowOrb = document.createElement("div")
                arrowOrb.className = "foldout-arrow-orb"
                arrowOrb.innerText = "▲"
                const titleInput = document.createElement("div")
                titleInput.className = "foldout-panel-title-input"
                titleInput.setAttribute("contenteditable", "true")
                # Unlocks editing on the title line text string
                titleInput.innerText = "TITLE"
                header.appendChild(arrowOrb)
                header.appendChild(titleInput)
                # 3. Build the inner multi-line text paragraph element cavity
                const contentArea = document.createElement("div")
                contentArea.className = "foldout-panel-content"
                contentArea.setAttribute("contenteditable", "true")
                # Unlocks multi-line body text typing
                contentArea.innerHTML = "<p>TEXT</p>"
                # 4. Wire up the foldout macro trigger action click hook
                def _cbauyz_9():
                    playAeroClickSound(450, 0.1)
                    foldoutBox.classList.toggle("panel-collapsed")
                arrowOrb.addEventListener("click", _cbauyz_9)
                # 5. Assemble the node tree components
                foldoutBox.appendChild(header)
                foldoutBox.appendChild(contentArea)
                range.insertNode(foldoutBox)
                textNode.nodeValue = ""
                # 6. Force focus directly inside the text area body container cleanly
                const newRange = document.createRange()
                newRange.selectNodeContents(contentArea)
                newRange.collapse(False)
                selection.removeAllRanges()
                selection.addRange(newRange)
                contentArea.focus()
                return
            # --- Translucent Aqua Divider Line Shortcut ---
            if currentLineText == "::divider":
                e.preventDefault()
                playAeroClickSound(400, 0.05)
                const divider = document.createElement("div")
                divider.className = "aero-liquid-divider"
                divider.setAttribute("contenteditable", "false")
                range.insertNode(divider)
                textNode.nodeValue = ""
                const targetNode = document.createTextNode("​ ")
                divider.parentNode.insertBefore(targetNode, divider.nextSibling)
                range.setStart(targetNode, 1)
                range.collapse(True)
                selection.removeAllRanges()
                selection.addRange(range)
                return
            # --- Brushed Hardware Debug Terminal Panel Shortcut ---
            if currentLineText == "::console":
                e.preventDefault()
                playAeroClickSound(300, 0.2)
                const consoleBlock = document.createElement("div")
                consoleBlock.className = "writedown-console-block"
                consoleBlock.setAttribute("contenteditable", "false")
                const header = document.createElement("div")
                header.className = "console-block-header"
                header.innerHTML = "<span>⚠️ SYSTEM DEBUG CONSOLE</span>"
                const contentArea = document.createElement("pre")
                contentArea.className = "console-block-content"
                contentArea.setAttribute("contenteditable", "true")
                contentArea.innerText = "error: Undefined reference tracking index bounds fault."
                consoleBlock.appendChild(header)
                consoleBlock.appendChild(contentArea)
                range.insertNode(consoleBlock)
                textNode.nodeValue = ""
                const targetNode = document.createTextNode("​ ")
                consoleBlock.parentNode.insertBefore(targetNode, consoleBlock.nextSibling)
                range.setStart(targetNode, 1)
                range.collapse(True)
                selection.removeAllRanges()
                selection.addRange(range)
                return
            # --- Translucent Revision Compare Block Shortcut ---
            if currentLineText == "::diff":
                e.preventDefault()
                playAeroClickSound(500, 0.1)
                const diffBlock = document.createElement("div")
                diffBlock.className = "writedown-diff-block"
                diffBlock.setAttribute("contenteditable", "false")
                const contentArea = document.createElement("div")
                contentArea.className = "diff-row-content"
                contentArea.setAttribute("contenteditable", "true")
                contentArea.innerHTML = "<p class=\"diff-add\">+ function initializeWorkspace() {</p><p class=\"diff-del\">- function setupOldEngine() {</p>"
                diffBlock.appendChild(contentArea)
                range.insertNode(diffBlock)
                textNode.nodeValue = ""
                const targetNode = document.createTextNode("​ ")
                diffBlock.parentNode.insertBefore(targetNode, diffBlock.nextSibling)
                range.setStart(targetNode, 1)
                range.collapse(True)
                selection.removeAllRanges()
                selection.addRange(range)
                return
                # --- Cockpit Artificial Horizon Indicator Shortcut ---
            if currentLineText == "::horizon":
                e.preventDefault()
                playAeroClickSound(600, 0.1)
                const horizonBlock = document.createElement("div")
                horizonBlock.className = "writedown-horizon-block"
                horizonBlock.setAttribute("contenteditable", "false")
                const pitchLine = document.createElement("div")
                pitchLine.className = "horizon-pitch-line"
                let angles = [-15, 0, 15, 30, 0]
                let currentStep = 0
                def _cbauyz_10():
                    currentStep = (currentStep + 1) % angles.length
                    playAeroClickSound(550, 0.06)
                    pitchLine.style.transform = f"rotate({angles[currentStep]}deg) translateY({angles[currentStep] * (-0.5)}px)"
                horizonBlock.addEventListener("click", _cbauyz_10)
                horizonBlock.appendChild(pitchLine)
                range.insertNode(horizonBlock)
                textNode.nodeValue = ""
                const targetNode = document.createTextNode("​ ")
                horizonBlock.parentNode.insertBefore(targetNode, horizonBlock.nextSibling)
                range.setStart(targetNode, 1)
                range.collapse(True)
                selection.removeAllRanges()
                selection.addRange(range)
                return
            # --- Glowing Neon-Cyan Waypoint Navigation Plate Shortcut ---
            if currentLineText == "::waypoint":
                e.preventDefault()
                playAeroClickSound(750, 0.12)
                const waypointBlock = document.createElement("div")
                waypointBlock.className = "writedown-waypoint-block"
                waypointBlock.setAttribute("contenteditable", "false")
                const header = document.createElement("div")
                header.className = "waypoint-block-header"
                header.innerHTML = "<span>🛰️ FLIGHT WAYPOINT MONITOR</span>"
                const contentArea = document.createElement("div")
                contentArea.className = "waypoint-block-content"
                contentArea.setAttribute("contenteditable", "true")
                contentArea.innerHTML = "NAV: WP_01 // COORD: 34.1803° N, 118.3090° W // ALT: ~2,400 FT"
                waypointBlock.appendChild(header)
                waypointBlock.appendChild(contentArea)
                range.insertNode(waypointBlock)
                textNode.nodeValue = ""
                const targetNode = document.createTextNode("​ ")
                waypointBlock.parentNode.insertBefore(targetNode, waypointBlock.nextSibling)
                range.setStart(targetNode, 1)
                range.collapse(True)
                selection.removeAllRanges()
                selection.addRange(range)
                return
            # --- Skeuomorphic Ring Binder Journal Sheet Shortcut ---
            if currentLineText == "::entry":
                e.preventDefault()
                playAeroClickSound(450, 0.12)
                const entryWrapper = document.createElement("div")
                entryWrapper.className = "writedown-journal-entry"
                entryWrapper.setAttribute("contenteditable", "false")
                const contentArea = document.createElement("div")
                contentArea.className = "journal-entry-content"
                contentArea.setAttribute("contenteditable", "true")
                # Unlocks internal notebook rows
                contentArea.innerHTML = "<p>Write today's logs inside the ring binder entry...</p>"
                entryWrapper.appendChild(contentArea)
                range.insertNode(entryWrapper)
                textNode.nodeValue = ""
                const targetNode = document.createTextNode("​ ")
                entryWrapper.parentNode.insertBefore(targetNode, entryWrapper.nextSibling)
                range.setStart(targetNode, 1)
                range.collapse(True)
                selection.removeAllRanges()
                selection.addRange(range)
                return
            # --- Skeuomorphic Cockpit Speedo Gauge Block Shortcut ---
            # --- Genuine Real-Time Graphical Equalizer Block Shortcut ---
            # --- Interactive 3D Sketchpad Console Shortcut ---
            # --- Pixel-Perfect Multi-Line Sketchpad Console Shortcut ---
            # --- Pixel-Perfect, Color-Corrected Sketchpad Console ---
            # --- Pixel-Perfect, Color-Corrected Sketchpad Console Trigger ---
            if currentLineText == "::draw":
                e.preventDefault()
                playAeroClickSound(750, 0.12)
                # 1. Build the main parent box wrapper (Layout Chassis)
                const consoleWrapper = document.createElement("div")
                consoleWrapper.className = "aero-draw-console"
                consoleWrapper.setAttribute("contenteditable", "false")
                # Secures parent frame border limits
                # 2. Build the top tool dashboard deck strip
                const dashboard = document.createElement("div")
                dashboard.className = "draw-console-dashboard"
                const leftCluster = document.createElement("div")
                leftCluster.className = "draw-tool-cluster"
                leftCluster.innerHTML = "<label>Color:</label>"
                const colorPicker = document.createElement("input")
                colorPicker.type = "color"
                colorPicker.className = "draw-picker-orb"
                colorPicker.value = "#0369a1"
                # Set signature sky blue theme color out of the box
                leftCluster.appendChild(colorPicker)
                leftCluster.innerHTML += "<label style=\"margin-left:8px;\">Size:</label>\n                                         <input type=\"range\" class=\"draw-slider-fluid brush-size-slider\" min=\"1\" max=\"20\" value=\"4\">"
                const rightCluster = document.createElement("div")
                rightCluster.className = "draw-tool-cluster"
                rightCluster.innerHTML = "<label>Opacity:</label>\n                                          <input type=\"range\" class=\"draw-slider-fluid brush-opacity-slider\" min=\"1\" max=\"100\" value=\"100\">"
                const clearBtn = document.createElement("button")
                clearBtn.className = "draw-clear-orb"
                clearBtn.innerText = "CLEAR"
                rightCluster.appendChild(clearBtn)
                dashboard.appendChild(leftCluster)
                dashboard.appendChild(rightCluster)
                # 3. Build the hardware canvas node element with fixed resolution bounds
                const paintCanvas = document.createElement("canvas")
                paintCanvas.className = "draw-surface-canvas"
                paintCanvas.width = 540
                # Direct coordinate resolution assignments stop stretching artifacts
                paintCanvas.height = 180
                consoleWrapper.appendChild(dashboard)
                consoleWrapper.appendChild(paintCanvas)
                # Clear out the raw typed trigger characters from the line track node right before insertion
                textNode.nodeValue = beforeText
                range.insertNode(consoleWrapper)
                # 4. Initialize Core HTML5 2D Graphics Context Operations
                const ctx = paintCanvas.getContext("2d")
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                let isDrawing = False
                let lastX = 0
                let lastY = 0
                # Hardware calculation matrix to synchronize your exact mouse cursor tip positions
                def getMouseCoordinates(evt):
                    rect = paintCanvas.getBoundingClientRect()
                    return {"x": (evt.clientX - rect.left) * (paintCanvas.width / rect.width), "y": (evt.clientY - rect.top) * (paintCanvas.height / rect.height)}
                # Track draw loop vectors sequentially on mouse events
                def _cbauyz_11(evt):
                    isDrawing = True
                    coords = getMouseCoordinates(evt)
                    lastX = coords.x
                    lastY = coords.y
                paintCanvas.addEventListener("mousedown", _cbauyz_11)
                def _cbauyz_12(evt):
                    if not isDrawing:
                        return
                    coords = getMouseCoordinates(evt)
                    sizeSlider = consoleWrapper.querySelector(".brush-size-slider")
                    opacitySlider = consoleWrapper.querySelector(".brush-opacity-slider")
                    # PULL COLOR SELECTION DYNAMICALLY: Fixes color-locking failure bug
                    baseHexColor = colorPicker.value
                    alphaValue = opacitySlider.value / 100
                    # Convert hex to rgb smoothly inline on every frame movement loop tick
                    r = parseInt(baseHexColor.slice(1, 3), 16)
                    g = parseInt(baseHexColor.slice(3, 5), 16)
                    b = parseInt(baseHexColor.slice(5, 7), 16)
                    ctx.beginPath()
                    ctx.moveTo(lastX, lastY)
                    ctx.lineTo(coords.x, coords.y)
                    ctx.strokeStyle = f"rgba({r}, {g}, {b}, {alphaValue})"
                    ctx.lineWidth = sizeSlider.value
                    ctx.stroke()
                    lastX = coords.x
                    lastY = coords.y
                paintCanvas.addEventListener("mousemove", _cbauyz_12)
                def _cbauyz_13():
                    isDrawing = False
                paintCanvas.addEventListener("mouseup", _cbauyz_13)
                def _cbauyz_14():
                    isDrawing = False
                paintCanvas.addEventListener("mouseleave", _cbauyz_14)
                def _cbauyz_15():
                    playAeroClickSound(350, 0.1)
                    ctx.clearRect(0, 0, paintCanvas.width, paintCanvas.height)
                clearBtn.addEventListener("click", _cbauyz_15)
                # 5. Append trailing character text spacer element node to anchor your blinking cursor below the block element
                const targetNode = document.createTextNode("​ ")
                consoleWrapper.parentNode.insertBefore(targetNode, consoleWrapper.nextSibling)
                const newRange = document.createRange()
                newRange.setStart(targetNode, 1)
                newRange.collapse(True)
                selection.removeAllRanges()
                selection.addRange(newRange)
                return
        # --- SECTION B: Inline Saturated Formatting Definition Matrix ---
        # Only Space or Enter compile a macro (any other key used to fire it mid-typing, e.g. "**" + "b")!
        if (e.key != " ") and (e.key != "Enter"):
            return
        # ``` fences: nothing on a fenced line (or between fences, even many lines apart) is ever formatted!
        if regex("```", "").test(rawNodeTextValue) or ((window.kdDoc and kdDoc.inFence) and kdDoc.inFence(textNode, canvas)):
            return
        js(r"""const definitions = [
            { open: '++R=}', close: '++', className: 'gel-mkdouble-chip gel-aero-red' },
            { open: '++O=}', close: '++', className: 'gel-mkdouble-chip gel-aero-orange' },
            { open: '++GL=}', close: '++', className: 'gel-mkdouble-chip gel-aero-gold' },
            { open: '++Y=}', close: '++', className: 'gel-mkdouble-chip gel-aero-yellow' },
            { open: '++L=}', close: '++', className: 'gel-mkdouble-chip gel-aero-lime' },
            { open: '++G=}', close: '++', className: 'gel-mkdouble-chip gel-aero-green' },
            { open: '++TU=}', close: '++', className: 'gel-mkdouble-chip gel-aero-turquoise' },
            { open: '++T=}', close: '++', className: 'gel-mkdouble-chip gel-aero-teal' },
            { open: '++C=}', close: '++', className: 'gel-mkdouble-chip gel-aero-cyan' },
            { open: '++B=}', close: '++', className: 'gel-mkdouble-chip gel-aero-blue' },
            { open: '++PR=}', close: '++', className: 'gel-mkdouble-chip gel-aero-purple' },
            { open: '++PK=}', close: '++', className: 'gel-mkdouble-chip gel-aero-pink' },
            { open: '++W=}', close: '++', className: 'gel-mkdouble-chip gel-aero-white' },
            { open: '++FG=}', close: '++', className: 'gel-mkdouble-chip gel-aero-fog' },
            { open: '++SL=}', close: '++', className: 'gel-mkdouble-chip gel-aero-slate' },
            { open: '++BK=}', close: '++', className: 'gel-mkdouble-chip gel-aero-black' },
            { open: '++R~}', close: '++', className: 'gel-mkchisel-chip gel-aero-red' },
            { open: '++O~}', close: '++', className: 'gel-mkchisel-chip gel-aero-orange' },
            { open: '++GL~}', close: '++', className: 'gel-mkchisel-chip gel-aero-gold' },
            { open: '++Y~}', close: '++', className: 'gel-mkchisel-chip gel-aero-yellow' },
            { open: '++L~}', close: '++', className: 'gel-mkchisel-chip gel-aero-lime' },
            { open: '++G~}', close: '++', className: 'gel-mkchisel-chip gel-aero-green' },
            { open: '++TU~}', close: '++', className: 'gel-mkchisel-chip gel-aero-turquoise' },
            { open: '++T~}', close: '++', className: 'gel-mkchisel-chip gel-aero-teal' },
            { open: '++C~}', close: '++', className: 'gel-mkchisel-chip gel-aero-cyan' },
            { open: '++B~}', close: '++', className: 'gel-mkchisel-chip gel-aero-blue' },
            { open: '++PR~}', close: '++', className: 'gel-mkchisel-chip gel-aero-purple' },
            { open: '++PK~}', close: '++', className: 'gel-mkchisel-chip gel-aero-pink' },
            { open: '++W~}', close: '++', className: 'gel-mkchisel-chip gel-aero-white' },
            { open: '++FG~}', close: '++', className: 'gel-mkchisel-chip gel-aero-fog' },
            { open: '++SL~}', close: '++', className: 'gel-mkchisel-chip gel-aero-slate' },
            { open: '++BK~}', close: '++', className: 'gel-mkchisel-chip gel-aero-black' },
            { open: '++R^}', close: '++', className: 'gel-mkbrush-chip gel-aero-red' },
            { open: '++O^}', close: '++', className: 'gel-mkbrush-chip gel-aero-orange' },
            { open: '++GL^}', close: '++', className: 'gel-mkbrush-chip gel-aero-gold' },
            { open: '++Y^}', close: '++', className: 'gel-mkbrush-chip gel-aero-yellow' },
            { open: '++L^}', close: '++', className: 'gel-mkbrush-chip gel-aero-lime' },
            { open: '++G^}', close: '++', className: 'gel-mkbrush-chip gel-aero-green' },
            { open: '++TU^}', close: '++', className: 'gel-mkbrush-chip gel-aero-turquoise' },
            { open: '++T^}', close: '++', className: 'gel-mkbrush-chip gel-aero-teal' },
            { open: '++C^}', close: '++', className: 'gel-mkbrush-chip gel-aero-cyan' },
            { open: '++B^}', close: '++', className: 'gel-mkbrush-chip gel-aero-blue' },
            { open: '++PR^}', close: '++', className: 'gel-mkbrush-chip gel-aero-purple' },
            { open: '++PK^}', close: '++', className: 'gel-mkbrush-chip gel-aero-pink' },
            { open: '++W^}', close: '++', className: 'gel-mkbrush-chip gel-aero-white' },
            { open: '++FG^}', close: '++', className: 'gel-mkbrush-chip gel-aero-fog' },
            { open: '++SL^}', close: '++', className: 'gel-mkbrush-chip gel-aero-slate' },
            { open: '++BK^}', close: '++', className: 'gel-mkbrush-chip gel-aero-black' },
            { open: '++R!}', close: '++', className: 'gel-mktorn-chip gel-aero-red' },
            { open: '++O!}', close: '++', className: 'gel-mktorn-chip gel-aero-orange' },
            { open: '++GL!}', close: '++', className: 'gel-mktorn-chip gel-aero-gold' },
            { open: '++Y!}', close: '++', className: 'gel-mktorn-chip gel-aero-yellow' },
            { open: '++L!}', close: '++', className: 'gel-mktorn-chip gel-aero-lime' },
            { open: '++G!}', close: '++', className: 'gel-mktorn-chip gel-aero-green' },
            { open: '++TU!}', close: '++', className: 'gel-mktorn-chip gel-aero-turquoise' },
            { open: '++T!}', close: '++', className: 'gel-mktorn-chip gel-aero-teal' },
            { open: '++C!}', close: '++', className: 'gel-mktorn-chip gel-aero-cyan' },
            { open: '++B!}', close: '++', className: 'gel-mktorn-chip gel-aero-blue' },
            { open: '++PR!}', close: '++', className: 'gel-mktorn-chip gel-aero-purple' },
            { open: '++PK!}', close: '++', className: 'gel-mktorn-chip gel-aero-pink' },
            { open: '++W!}', close: '++', className: 'gel-mktorn-chip gel-aero-white' },
            { open: '++FG!}', close: '++', className: 'gel-mktorn-chip gel-aero-fog' },
            { open: '++SL!}', close: '++', className: 'gel-mktorn-chip gel-aero-slate' },
            { open: '++BK!}', close: '++', className: 'gel-mktorn-chip gel-aero-black' },
            { open: '++R%}', close: '++', className: 'gel-mkpencil-chip gel-aero-red' },
            { open: '++O%}', close: '++', className: 'gel-mkpencil-chip gel-aero-orange' },
            { open: '++GL%}', close: '++', className: 'gel-mkpencil-chip gel-aero-gold' },
            { open: '++Y%}', close: '++', className: 'gel-mkpencil-chip gel-aero-yellow' },
            { open: '++L%}', close: '++', className: 'gel-mkpencil-chip gel-aero-lime' },
            { open: '++G%}', close: '++', className: 'gel-mkpencil-chip gel-aero-green' },
            { open: '++TU%}', close: '++', className: 'gel-mkpencil-chip gel-aero-turquoise' },
            { open: '++T%}', close: '++', className: 'gel-mkpencil-chip gel-aero-teal' },
            { open: '++C%}', close: '++', className: 'gel-mkpencil-chip gel-aero-cyan' },
            { open: '++B%}', close: '++', className: 'gel-mkpencil-chip gel-aero-blue' },
            { open: '++PR%}', close: '++', className: 'gel-mkpencil-chip gel-aero-purple' },
            { open: '++PK%}', close: '++', className: 'gel-mkpencil-chip gel-aero-pink' },
            { open: '++W%}', close: '++', className: 'gel-mkpencil-chip gel-aero-white' },
            { open: '++FG%}', close: '++', className: 'gel-mkpencil-chip gel-aero-fog' },
            { open: '++SL%}', close: '++', className: 'gel-mkpencil-chip gel-aero-slate' },
            { open: '++BK%}', close: '++', className: 'gel-mkpencil-chip gel-aero-black' },
            { open: '++R?}', close: '++', className: 'gel-mkdash-chip gel-aero-red' },
            { open: '++O?}', close: '++', className: 'gel-mkdash-chip gel-aero-orange' },
            { open: '++GL?}', close: '++', className: 'gel-mkdash-chip gel-aero-gold' },
            { open: '++Y?}', close: '++', className: 'gel-mkdash-chip gel-aero-yellow' },
            { open: '++L?}', close: '++', className: 'gel-mkdash-chip gel-aero-lime' },
            { open: '++G?}', close: '++', className: 'gel-mkdash-chip gel-aero-green' },
            { open: '++TU?}', close: '++', className: 'gel-mkdash-chip gel-aero-turquoise' },
            { open: '++T?}', close: '++', className: 'gel-mkdash-chip gel-aero-teal' },
            { open: '++C?}', close: '++', className: 'gel-mkdash-chip gel-aero-cyan' },
            { open: '++B?}', close: '++', className: 'gel-mkdash-chip gel-aero-blue' },
            { open: '++PR?}', close: '++', className: 'gel-mkdash-chip gel-aero-purple' },
            { open: '++PK?}', close: '++', className: 'gel-mkdash-chip gel-aero-pink' },
            { open: '++W?}', close: '++', className: 'gel-mkdash-chip gel-aero-white' },
            { open: '++FG?}', close: '++', className: 'gel-mkdash-chip gel-aero-fog' },
            { open: '++SL?}', close: '++', className: 'gel-mkdash-chip gel-aero-slate' },
            { open: '++BK?}', close: '++', className: 'gel-mkdash-chip gel-aero-black' },
            { open: '++R*}', close: '++', className: 'gel-mkneon-chip gel-aero-red' },
            { open: '++O*}', close: '++', className: 'gel-mkneon-chip gel-aero-orange' },
            { open: '++GL*}', close: '++', className: 'gel-mkneon-chip gel-aero-gold' },
            { open: '++Y*}', close: '++', className: 'gel-mkneon-chip gel-aero-yellow' },
            { open: '++L*}', close: '++', className: 'gel-mkneon-chip gel-aero-lime' },
            { open: '++G*}', close: '++', className: 'gel-mkneon-chip gel-aero-green' },
            { open: '++TU*}', close: '++', className: 'gel-mkneon-chip gel-aero-turquoise' },
            { open: '++T*}', close: '++', className: 'gel-mkneon-chip gel-aero-teal' },
            { open: '++C*}', close: '++', className: 'gel-mkneon-chip gel-aero-cyan' },
            { open: '++B*}', close: '++', className: 'gel-mkneon-chip gel-aero-blue' },
            { open: '++PR*}', close: '++', className: 'gel-mkneon-chip gel-aero-purple' },
            { open: '++PK*}', close: '++', className: 'gel-mkneon-chip gel-aero-pink' },
            { open: '++W*}', close: '++', className: 'gel-mkneon-chip gel-aero-white' },
            { open: '++FG*}', close: '++', className: 'gel-mkneon-chip gel-aero-fog' },
            { open: '++SL*}', close: '++', className: 'gel-mkneon-chip gel-aero-slate' },
            { open: '++BK*}', close: '++', className: 'gel-mkneon-chip gel-aero-black' },
            { open: '++R#}', close: '++', className: 'gel-mkwash-chip gel-aero-red' },
            { open: '++O#}', close: '++', className: 'gel-mkwash-chip gel-aero-orange' },
            { open: '++GL#}', close: '++', className: 'gel-mkwash-chip gel-aero-gold' },
            { open: '++Y#}', close: '++', className: 'gel-mkwash-chip gel-aero-yellow' },
            { open: '++L#}', close: '++', className: 'gel-mkwash-chip gel-aero-lime' },
            { open: '++G#}', close: '++', className: 'gel-mkwash-chip gel-aero-green' },
            { open: '++TU#}', close: '++', className: 'gel-mkwash-chip gel-aero-turquoise' },
            { open: '++T#}', close: '++', className: 'gel-mkwash-chip gel-aero-teal' },
            { open: '++C#}', close: '++', className: 'gel-mkwash-chip gel-aero-cyan' },
            { open: '++B#}', close: '++', className: 'gel-mkwash-chip gel-aero-blue' },
            { open: '++PR#}', close: '++', className: 'gel-mkwash-chip gel-aero-purple' },
            { open: '++PK#}', close: '++', className: 'gel-mkwash-chip gel-aero-pink' },
            { open: '++W#}', close: '++', className: 'gel-mkwash-chip gel-aero-white' },
            { open: '++FG#}', close: '++', className: 'gel-mkwash-chip gel-aero-fog' },
            { open: '++SL#}', close: '++', className: 'gel-mkwash-chip gel-aero-slate' },
            { open: '++BK#}', close: '++', className: 'gel-mkwash-chip gel-aero-black' },
            { open: '++R-}', close: '++', className: 'gel-mkcross-chip gel-aero-red' },
            { open: '++O-}', close: '++', className: 'gel-mkcross-chip gel-aero-orange' },
            { open: '++GL-}', close: '++', className: 'gel-mkcross-chip gel-aero-gold' },
            { open: '++Y-}', close: '++', className: 'gel-mkcross-chip gel-aero-yellow' },
            { open: '++L-}', close: '++', className: 'gel-mkcross-chip gel-aero-lime' },
            { open: '++G-}', close: '++', className: 'gel-mkcross-chip gel-aero-green' },
            { open: '++TU-}', close: '++', className: 'gel-mkcross-chip gel-aero-turquoise' },
            { open: '++T-}', close: '++', className: 'gel-mkcross-chip gel-aero-teal' },
            { open: '++C-}', close: '++', className: 'gel-mkcross-chip gel-aero-cyan' },
            { open: '++B-}', close: '++', className: 'gel-mkcross-chip gel-aero-blue' },
            { open: '++PR-}', close: '++', className: 'gel-mkcross-chip gel-aero-purple' },
            { open: '++PK-}', close: '++', className: 'gel-mkcross-chip gel-aero-pink' },
            { open: '++W-}', close: '++', className: 'gel-mkcross-chip gel-aero-white' },
            { open: '++FG-}', close: '++', className: 'gel-mkcross-chip gel-aero-fog' },
            { open: '++SL-}', close: '++', className: 'gel-mkcross-chip gel-aero-slate' },
            { open: '++BK-}', close: '++', className: 'gel-mkcross-chip gel-aero-black' },
            { open: '++R/}', close: '++', className: 'gel-mkdog-chip gel-aero-red' },
            { open: '++O/}', close: '++', className: 'gel-mkdog-chip gel-aero-orange' },
            { open: '++GL/}', close: '++', className: 'gel-mkdog-chip gel-aero-gold' },
            { open: '++Y/}', close: '++', className: 'gel-mkdog-chip gel-aero-yellow' },
            { open: '++L/}', close: '++', className: 'gel-mkdog-chip gel-aero-lime' },
            { open: '++G/}', close: '++', className: 'gel-mkdog-chip gel-aero-green' },
            { open: '++TU/}', close: '++', className: 'gel-mkdog-chip gel-aero-turquoise' },
            { open: '++T/}', close: '++', className: 'gel-mkdog-chip gel-aero-teal' },
            { open: '++C/}', close: '++', className: 'gel-mkdog-chip gel-aero-cyan' },
            { open: '++B/}', close: '++', className: 'gel-mkdog-chip gel-aero-blue' },
            { open: '++PR/}', close: '++', className: 'gel-mkdog-chip gel-aero-purple' },
            { open: '++PK/}', close: '++', className: 'gel-mkdog-chip gel-aero-pink' },
            { open: '++W/}', close: '++', className: 'gel-mkdog-chip gel-aero-white' },
            { open: '++FG/}', close: '++', className: 'gel-mkdog-chip gel-aero-fog' },
            { open: '++SL/}', close: '++', className: 'gel-mkdog-chip gel-aero-slate' },
            { open: '++BK/}', close: '++', className: 'gel-mkdog-chip gel-aero-black' },
            { open: '++R.}', close: '++', className: 'gel-mkpin-chip gel-aero-red' },
            { open: '++O.}', close: '++', className: 'gel-mkpin-chip gel-aero-orange' },
            { open: '++GL.}', close: '++', className: 'gel-mkpin-chip gel-aero-gold' },
            { open: '++Y.}', close: '++', className: 'gel-mkpin-chip gel-aero-yellow' },
            { open: '++L.}', close: '++', className: 'gel-mkpin-chip gel-aero-lime' },
            { open: '++G.}', close: '++', className: 'gel-mkpin-chip gel-aero-green' },
            { open: '++TU.}', close: '++', className: 'gel-mkpin-chip gel-aero-turquoise' },
            { open: '++T.}', close: '++', className: 'gel-mkpin-chip gel-aero-teal' },
            { open: '++C.}', close: '++', className: 'gel-mkpin-chip gel-aero-cyan' },
            { open: '++B.}', close: '++', className: 'gel-mkpin-chip gel-aero-blue' },
            { open: '++PR.}', close: '++', className: 'gel-mkpin-chip gel-aero-purple' },
            { open: '++PK.}', close: '++', className: 'gel-mkpin-chip gel-aero-pink' },
            { open: '++W.}', close: '++', className: 'gel-mkpin-chip gel-aero-white' },
            { open: '++FG.}', close: '++', className: 'gel-mkpin-chip gel-aero-fog' },
            { open: '++SL.}', close: '++', className: 'gel-mkpin-chip gel-aero-slate' },
            { open: '++BK.}', close: '++', className: 'gel-mkpin-chip gel-aero-black' },
            { open: '++R,}', close: '++', className: 'gel-mkstamp-chip gel-aero-red' },
            { open: '++O,}', close: '++', className: 'gel-mkstamp-chip gel-aero-orange' },
            { open: '++GL,}', close: '++', className: 'gel-mkstamp-chip gel-aero-gold' },
            { open: '++Y,}', close: '++', className: 'gel-mkstamp-chip gel-aero-yellow' },
            { open: '++L,}', close: '++', className: 'gel-mkstamp-chip gel-aero-lime' },
            { open: '++G,}', close: '++', className: 'gel-mkstamp-chip gel-aero-green' },
            { open: '++TU,}', close: '++', className: 'gel-mkstamp-chip gel-aero-turquoise' },
            { open: '++T,}', close: '++', className: 'gel-mkstamp-chip gel-aero-teal' },
            { open: '++C,}', close: '++', className: 'gel-mkstamp-chip gel-aero-cyan' },
            { open: '++B,}', close: '++', className: 'gel-mkstamp-chip gel-aero-blue' },
            { open: '++PR,}', close: '++', className: 'gel-mkstamp-chip gel-aero-purple' },
            { open: '++PK,}', close: '++', className: 'gel-mkstamp-chip gel-aero-pink' },
            { open: '++W,}', close: '++', className: 'gel-mkstamp-chip gel-aero-white' },
            { open: '++FG,}', close: '++', className: 'gel-mkstamp-chip gel-aero-fog' },
            { open: '++SL,}', close: '++', className: 'gel-mkstamp-chip gel-aero-slate' },
            { open: '++BK,}', close: '++', className: 'gel-mkstamp-chip gel-aero-black' },
            { open: '++R;}', close: '++', className: 'gel-mktriple-chip gel-aero-red' },
            { open: '++O;}', close: '++', className: 'gel-mktriple-chip gel-aero-orange' },
            { open: '++GL;}', close: '++', className: 'gel-mktriple-chip gel-aero-gold' },
            { open: '++Y;}', close: '++', className: 'gel-mktriple-chip gel-aero-yellow' },
            { open: '++L;}', close: '++', className: 'gel-mktriple-chip gel-aero-lime' },
            { open: '++G;}', close: '++', className: 'gel-mktriple-chip gel-aero-green' },
            { open: '++TU;}', close: '++', className: 'gel-mktriple-chip gel-aero-turquoise' },
            { open: '++T;}', close: '++', className: 'gel-mktriple-chip gel-aero-teal' },
            { open: '++C;}', close: '++', className: 'gel-mktriple-chip gel-aero-cyan' },
            { open: '++B;}', close: '++', className: 'gel-mktriple-chip gel-aero-blue' },
            { open: '++PR;}', close: '++', className: 'gel-mktriple-chip gel-aero-purple' },
            { open: '++PK;}', close: '++', className: 'gel-mktriple-chip gel-aero-pink' },
            { open: '++W;}', close: '++', className: 'gel-mktriple-chip gel-aero-white' },
            { open: '++FG;}', close: '++', className: 'gel-mktriple-chip gel-aero-fog' },
            { open: '++SL;}', close: '++', className: 'gel-mktriple-chip gel-aero-slate' },
            { open: '++BK;}', close: '++', className: 'gel-mktriple-chip gel-aero-black' },
            { open: '++R&}', close: '++', className: 'gel-mkbracket-chip gel-aero-red' },
            { open: '++O&}', close: '++', className: 'gel-mkbracket-chip gel-aero-orange' },
            { open: '++GL&}', close: '++', className: 'gel-mkbracket-chip gel-aero-gold' },
            { open: '++Y&}', close: '++', className: 'gel-mkbracket-chip gel-aero-yellow' },
            { open: '++L&}', close: '++', className: 'gel-mkbracket-chip gel-aero-lime' },
            { open: '++G&}', close: '++', className: 'gel-mkbracket-chip gel-aero-green' },
            { open: '++TU&}', close: '++', className: 'gel-mkbracket-chip gel-aero-turquoise' },
            { open: '++T&}', close: '++', className: 'gel-mkbracket-chip gel-aero-teal' },
            { open: '++C&}', close: '++', className: 'gel-mkbracket-chip gel-aero-cyan' },
            { open: '++B&}', close: '++', className: 'gel-mkbracket-chip gel-aero-blue' },
            { open: '++PR&}', close: '++', className: 'gel-mkbracket-chip gel-aero-purple' },
            { open: '++PK&}', close: '++', className: 'gel-mkbracket-chip gel-aero-pink' },
            { open: '++W&}', close: '++', className: 'gel-mkbracket-chip gel-aero-white' },
            { open: '++FG&}', close: '++', className: 'gel-mkbracket-chip gel-aero-fog' },
            { open: '++SL&}', close: '++', className: 'gel-mkbracket-chip gel-aero-slate' },
            { open: '++BK&}', close: '++', className: 'gel-mkbracket-chip gel-aero-black' },
            { open: '++R+}', close: '++', className: 'gel-mkblot-chip gel-aero-red' },
            { open: '++O+}', close: '++', className: 'gel-mkblot-chip gel-aero-orange' },
            { open: '++GL+}', close: '++', className: 'gel-mkblot-chip gel-aero-gold' },
            { open: '++Y+}', close: '++', className: 'gel-mkblot-chip gel-aero-yellow' },
            { open: '++L+}', close: '++', className: 'gel-mkblot-chip gel-aero-lime' },
            { open: '++G+}', close: '++', className: 'gel-mkblot-chip gel-aero-green' },
            { open: '++TU+}', close: '++', className: 'gel-mkblot-chip gel-aero-turquoise' },
            { open: '++T+}', close: '++', className: 'gel-mkblot-chip gel-aero-teal' },
            { open: '++C+}', close: '++', className: 'gel-mkblot-chip gel-aero-cyan' },
            { open: '++B+}', close: '++', className: 'gel-mkblot-chip gel-aero-blue' },
            { open: '++PR+}', close: '++', className: 'gel-mkblot-chip gel-aero-purple' },
            { open: '++PK+}', close: '++', className: 'gel-mkblot-chip gel-aero-pink' },
            { open: '++W+}', close: '++', className: 'gel-mkblot-chip gel-aero-white' },
            { open: '++FG+}', close: '++', className: 'gel-mkblot-chip gel-aero-fog' },
            { open: '++SL+}', close: '++', className: 'gel-mkblot-chip gel-aero-slate' },
            { open: '++BK+}', close: '++', className: 'gel-mkblot-chip gel-aero-black' },
            { open: '++R$}', close: '++', className: 'gel-mksweep-chip gel-aero-red' },
            { open: '++O$}', close: '++', className: 'gel-mksweep-chip gel-aero-orange' },
            { open: '++GL$}', close: '++', className: 'gel-mksweep-chip gel-aero-gold' },
            { open: '++Y$}', close: '++', className: 'gel-mksweep-chip gel-aero-yellow' },
            { open: '++L$}', close: '++', className: 'gel-mksweep-chip gel-aero-lime' },
            { open: '++G$}', close: '++', className: 'gel-mksweep-chip gel-aero-green' },
            { open: '++TU$}', close: '++', className: 'gel-mksweep-chip gel-aero-turquoise' },
            { open: '++T$}', close: '++', className: 'gel-mksweep-chip gel-aero-teal' },
            { open: '++C$}', close: '++', className: 'gel-mksweep-chip gel-aero-cyan' },
            { open: '++B$}', close: '++', className: 'gel-mksweep-chip gel-aero-blue' },
            { open: '++PR$}', close: '++', className: 'gel-mksweep-chip gel-aero-purple' },
            { open: '++PK$}', close: '++', className: 'gel-mksweep-chip gel-aero-pink' },
            { open: '++W$}', close: '++', className: 'gel-mksweep-chip gel-aero-white' },
            { open: '++FG$}', close: '++', className: 'gel-mksweep-chip gel-aero-fog' },
            { open: '++SL$}', close: '++', className: 'gel-mksweep-chip gel-aero-slate' },
            { open: '++BK$}', close: '++', className: 'gel-mksweep-chip gel-aero-black' },
            { open: '++R@}', close: '++', className: 'gel-mksweepr-chip gel-aero-red' },
            { open: '++O@}', close: '++', className: 'gel-mksweepr-chip gel-aero-orange' },
            { open: '++GL@}', close: '++', className: 'gel-mksweepr-chip gel-aero-gold' },
            { open: '++Y@}', close: '++', className: 'gel-mksweepr-chip gel-aero-yellow' },
            { open: '++L@}', close: '++', className: 'gel-mksweepr-chip gel-aero-lime' },
            { open: '++G@}', close: '++', className: 'gel-mksweepr-chip gel-aero-green' },
            { open: '++TU@}', close: '++', className: 'gel-mksweepr-chip gel-aero-turquoise' },
            { open: '++T@}', close: '++', className: 'gel-mksweepr-chip gel-aero-teal' },
            { open: '++C@}', close: '++', className: 'gel-mksweepr-chip gel-aero-cyan' },
            { open: '++B@}', close: '++', className: 'gel-mksweepr-chip gel-aero-blue' },
            { open: '++PR@}', close: '++', className: 'gel-mksweepr-chip gel-aero-purple' },
            { open: '++PK@}', close: '++', className: 'gel-mksweepr-chip gel-aero-pink' },
            { open: '++W@}', close: '++', className: 'gel-mksweepr-chip gel-aero-white' },
            { open: '++FG@}', close: '++', className: 'gel-mksweepr-chip gel-aero-fog' },
            { open: '++SL@}', close: '++', className: 'gel-mksweepr-chip gel-aero-slate' },
            { open: '++BK@}', close: '++', className: 'gel-mksweepr-chip gel-aero-black' },
            { open: '++R_}', close: '++', className: 'gel-mkcandy-chip gel-aero-red' },
            { open: '++O_}', close: '++', className: 'gel-mkcandy-chip gel-aero-orange' },
            { open: '++GL_}', close: '++', className: 'gel-mkcandy-chip gel-aero-gold' },
            { open: '++Y_}', close: '++', className: 'gel-mkcandy-chip gel-aero-yellow' },
            { open: '++L_}', close: '++', className: 'gel-mkcandy-chip gel-aero-lime' },
            { open: '++G_}', close: '++', className: 'gel-mkcandy-chip gel-aero-green' },
            { open: '++TU_}', close: '++', className: 'gel-mkcandy-chip gel-aero-turquoise' },
            { open: '++T_}', close: '++', className: 'gel-mkcandy-chip gel-aero-teal' },
            { open: '++C_}', close: '++', className: 'gel-mkcandy-chip gel-aero-cyan' },
            { open: '++B_}', close: '++', className: 'gel-mkcandy-chip gel-aero-blue' },
            { open: '++PR_}', close: '++', className: 'gel-mkcandy-chip gel-aero-purple' },
            { open: '++PK_}', close: '++', className: 'gel-mkcandy-chip gel-aero-pink' },
            { open: '++W_}', close: '++', className: 'gel-mkcandy-chip gel-aero-white' },
            { open: '++FG_}', close: '++', className: 'gel-mkcandy-chip gel-aero-fog' },
            { open: '++SL_}', close: '++', className: 'gel-mkcandy-chip gel-aero-slate' },
            { open: '++BK_}', close: '++', className: 'gel-mkcandy-chip gel-aero-black' },
            { open: '++R1}', close: '++', className: 'gel-mkruled-chip gel-aero-red' },
            { open: '++O1}', close: '++', className: 'gel-mkruled-chip gel-aero-orange' },
            { open: '++GL1}', close: '++', className: 'gel-mkruled-chip gel-aero-gold' },
            { open: '++Y1}', close: '++', className: 'gel-mkruled-chip gel-aero-yellow' },
            { open: '++L1}', close: '++', className: 'gel-mkruled-chip gel-aero-lime' },
            { open: '++G1}', close: '++', className: 'gel-mkruled-chip gel-aero-green' },
            { open: '++TU1}', close: '++', className: 'gel-mkruled-chip gel-aero-turquoise' },
            { open: '++T1}', close: '++', className: 'gel-mkruled-chip gel-aero-teal' },
            { open: '++C1}', close: '++', className: 'gel-mkruled-chip gel-aero-cyan' },
            { open: '++B1}', close: '++', className: 'gel-mkruled-chip gel-aero-blue' },
            { open: '++PR1}', close: '++', className: 'gel-mkruled-chip gel-aero-purple' },
            { open: '++PK1}', close: '++', className: 'gel-mkruled-chip gel-aero-pink' },
            { open: '++W1}', close: '++', className: 'gel-mkruled-chip gel-aero-white' },
            { open: '++FG1}', close: '++', className: 'gel-mkruled-chip gel-aero-fog' },
            { open: '++SL1}', close: '++', className: 'gel-mkruled-chip gel-aero-slate' },
            { open: '++BK1}', close: '++', className: 'gel-mkruled-chip gel-aero-black' },
            { open: '++R2}', close: '++', className: 'gel-mkgrid-chip gel-aero-red' },
            { open: '++O2}', close: '++', className: 'gel-mkgrid-chip gel-aero-orange' },
            { open: '++GL2}', close: '++', className: 'gel-mkgrid-chip gel-aero-gold' },
            { open: '++Y2}', close: '++', className: 'gel-mkgrid-chip gel-aero-yellow' },
            { open: '++L2}', close: '++', className: 'gel-mkgrid-chip gel-aero-lime' },
            { open: '++G2}', close: '++', className: 'gel-mkgrid-chip gel-aero-green' },
            { open: '++TU2}', close: '++', className: 'gel-mkgrid-chip gel-aero-turquoise' },
            { open: '++T2}', close: '++', className: 'gel-mkgrid-chip gel-aero-teal' },
            { open: '++C2}', close: '++', className: 'gel-mkgrid-chip gel-aero-cyan' },
            { open: '++B2}', close: '++', className: 'gel-mkgrid-chip gel-aero-blue' },
            { open: '++PR2}', close: '++', className: 'gel-mkgrid-chip gel-aero-purple' },
            { open: '++PK2}', close: '++', className: 'gel-mkgrid-chip gel-aero-pink' },
            { open: '++W2}', close: '++', className: 'gel-mkgrid-chip gel-aero-white' },
            { open: '++FG2}', close: '++', className: 'gel-mkgrid-chip gel-aero-fog' },
            { open: '++SL2}', close: '++', className: 'gel-mkgrid-chip gel-aero-slate' },
            { open: '++BK2}', close: '++', className: 'gel-mkgrid-chip gel-aero-black' },
            { open: '++R3}', close: '++', className: 'gel-mkdots-chip gel-aero-red' },
            { open: '++O3}', close: '++', className: 'gel-mkdots-chip gel-aero-orange' },
            { open: '++GL3}', close: '++', className: 'gel-mkdots-chip gel-aero-gold' },
            { open: '++Y3}', close: '++', className: 'gel-mkdots-chip gel-aero-yellow' },
            { open: '++L3}', close: '++', className: 'gel-mkdots-chip gel-aero-lime' },
            { open: '++G3}', close: '++', className: 'gel-mkdots-chip gel-aero-green' },
            { open: '++TU3}', close: '++', className: 'gel-mkdots-chip gel-aero-turquoise' },
            { open: '++T3}', close: '++', className: 'gel-mkdots-chip gel-aero-teal' },
            { open: '++C3}', close: '++', className: 'gel-mkdots-chip gel-aero-cyan' },
            { open: '++B3}', close: '++', className: 'gel-mkdots-chip gel-aero-blue' },
            { open: '++PR3}', close: '++', className: 'gel-mkdots-chip gel-aero-purple' },
            { open: '++PK3}', close: '++', className: 'gel-mkdots-chip gel-aero-pink' },
            { open: '++W3}', close: '++', className: 'gel-mkdots-chip gel-aero-white' },
            { open: '++FG3}', close: '++', className: 'gel-mkdots-chip gel-aero-fog' },
            { open: '++SL3}', close: '++', className: 'gel-mkdots-chip gel-aero-slate' },
            { open: '++BK3}', close: '++', className: 'gel-mkdots-chip gel-aero-black' },
            { open: '++R4}', close: '++', className: 'gel-mkzig-chip gel-aero-red' },
            { open: '++O4}', close: '++', className: 'gel-mkzig-chip gel-aero-orange' },
            { open: '++GL4}', close: '++', className: 'gel-mkzig-chip gel-aero-gold' },
            { open: '++Y4}', close: '++', className: 'gel-mkzig-chip gel-aero-yellow' },
            { open: '++L4}', close: '++', className: 'gel-mkzig-chip gel-aero-lime' },
            { open: '++G4}', close: '++', className: 'gel-mkzig-chip gel-aero-green' },
            { open: '++TU4}', close: '++', className: 'gel-mkzig-chip gel-aero-turquoise' },
            { open: '++T4}', close: '++', className: 'gel-mkzig-chip gel-aero-teal' },
            { open: '++C4}', close: '++', className: 'gel-mkzig-chip gel-aero-cyan' },
            { open: '++B4}', close: '++', className: 'gel-mkzig-chip gel-aero-blue' },
            { open: '++PR4}', close: '++', className: 'gel-mkzig-chip gel-aero-purple' },
            { open: '++PK4}', close: '++', className: 'gel-mkzig-chip gel-aero-pink' },
            { open: '++W4}', close: '++', className: 'gel-mkzig-chip gel-aero-white' },
            { open: '++FG4}', close: '++', className: 'gel-mkzig-chip gel-aero-fog' },
            { open: '++SL4}', close: '++', className: 'gel-mkzig-chip gel-aero-slate' },
            { open: '++BK4}', close: '++', className: 'gel-mkzig-chip gel-aero-black' },
            { open: '++R5}', close: '++', className: 'gel-mkwave-chip gel-aero-red' },
            { open: '++O5}', close: '++', className: 'gel-mkwave-chip gel-aero-orange' },
            { open: '++GL5}', close: '++', className: 'gel-mkwave-chip gel-aero-gold' },
            { open: '++Y5}', close: '++', className: 'gel-mkwave-chip gel-aero-yellow' },
            { open: '++L5}', close: '++', className: 'gel-mkwave-chip gel-aero-lime' },
            { open: '++G5}', close: '++', className: 'gel-mkwave-chip gel-aero-green' },
            { open: '++TU5}', close: '++', className: 'gel-mkwave-chip gel-aero-turquoise' },
            { open: '++T5}', close: '++', className: 'gel-mkwave-chip gel-aero-teal' },
            { open: '++C5}', close: '++', className: 'gel-mkwave-chip gel-aero-cyan' },
            { open: '++B5}', close: '++', className: 'gel-mkwave-chip gel-aero-blue' },
            { open: '++PR5}', close: '++', className: 'gel-mkwave-chip gel-aero-purple' },
            { open: '++PK5}', close: '++', className: 'gel-mkwave-chip gel-aero-pink' },
            { open: '++W5}', close: '++', className: 'gel-mkwave-chip gel-aero-white' },
            { open: '++FG5}', close: '++', className: 'gel-mkwave-chip gel-aero-fog' },
            { open: '++SL5}', close: '++', className: 'gel-mkwave-chip gel-aero-slate' },
            { open: '++BK5}', close: '++', className: 'gel-mkwave-chip gel-aero-black' },
            { open: '++R6}', close: '++', className: 'gel-mkwaveup-chip gel-aero-red' },
            { open: '++O6}', close: '++', className: 'gel-mkwaveup-chip gel-aero-orange' },
            { open: '++GL6}', close: '++', className: 'gel-mkwaveup-chip gel-aero-gold' },
            { open: '++Y6}', close: '++', className: 'gel-mkwaveup-chip gel-aero-yellow' },
            { open: '++L6}', close: '++', className: 'gel-mkwaveup-chip gel-aero-lime' },
            { open: '++G6}', close: '++', className: 'gel-mkwaveup-chip gel-aero-green' },
            { open: '++TU6}', close: '++', className: 'gel-mkwaveup-chip gel-aero-turquoise' },
            { open: '++T6}', close: '++', className: 'gel-mkwaveup-chip gel-aero-teal' },
            { open: '++C6}', close: '++', className: 'gel-mkwaveup-chip gel-aero-cyan' },
            { open: '++B6}', close: '++', className: 'gel-mkwaveup-chip gel-aero-blue' },
            { open: '++PR6}', close: '++', className: 'gel-mkwaveup-chip gel-aero-purple' },
            { open: '++PK6}', close: '++', className: 'gel-mkwaveup-chip gel-aero-pink' },
            { open: '++W6}', close: '++', className: 'gel-mkwaveup-chip gel-aero-white' },
            { open: '++FG6}', close: '++', className: 'gel-mkwaveup-chip gel-aero-fog' },
            { open: '++SL6}', close: '++', className: 'gel-mkwaveup-chip gel-aero-slate' },
            { open: '++BK6}', close: '++', className: 'gel-mkwaveup-chip gel-aero-black' },
            { open: '++R7}', close: '++', className: 'gel-mktick-chip gel-aero-red' },
            { open: '++O7}', close: '++', className: 'gel-mktick-chip gel-aero-orange' },
            { open: '++GL7}', close: '++', className: 'gel-mktick-chip gel-aero-gold' },
            { open: '++Y7}', close: '++', className: 'gel-mktick-chip gel-aero-yellow' },
            { open: '++L7}', close: '++', className: 'gel-mktick-chip gel-aero-lime' },
            { open: '++G7}', close: '++', className: 'gel-mktick-chip gel-aero-green' },
            { open: '++TU7}', close: '++', className: 'gel-mktick-chip gel-aero-turquoise' },
            { open: '++T7}', close: '++', className: 'gel-mktick-chip gel-aero-teal' },
            { open: '++C7}', close: '++', className: 'gel-mktick-chip gel-aero-cyan' },
            { open: '++B7}', close: '++', className: 'gel-mktick-chip gel-aero-blue' },
            { open: '++PR7}', close: '++', className: 'gel-mktick-chip gel-aero-purple' },
            { open: '++PK7}', close: '++', className: 'gel-mktick-chip gel-aero-pink' },
            { open: '++W7}', close: '++', className: 'gel-mktick-chip gel-aero-white' },
            { open: '++FG7}', close: '++', className: 'gel-mktick-chip gel-aero-fog' },
            { open: '++SL7}', close: '++', className: 'gel-mktick-chip gel-aero-slate' },
            { open: '++BK7}', close: '++', className: 'gel-mktick-chip gel-aero-black' },
            { open: '++R=:', close: '++', className: 'gel-mkarrow-chip gel-aero-red' },
            { open: '++O=:', close: '++', className: 'gel-mkarrow-chip gel-aero-orange' },
            { open: '++GL=:', close: '++', className: 'gel-mkarrow-chip gel-aero-gold' },
            { open: '++Y=:', close: '++', className: 'gel-mkarrow-chip gel-aero-yellow' },
            { open: '++L=:', close: '++', className: 'gel-mkarrow-chip gel-aero-lime' },
            { open: '++G=:', close: '++', className: 'gel-mkarrow-chip gel-aero-green' },
            { open: '++TU=:', close: '++', className: 'gel-mkarrow-chip gel-aero-turquoise' },
            { open: '++T=:', close: '++', className: 'gel-mkarrow-chip gel-aero-teal' },
            { open: '++C=:', close: '++', className: 'gel-mkarrow-chip gel-aero-cyan' },
            { open: '++B=:', close: '++', className: 'gel-mkarrow-chip gel-aero-blue' },
            { open: '++PR=:', close: '++', className: 'gel-mkarrow-chip gel-aero-purple' },
            { open: '++PK=:', close: '++', className: 'gel-mkarrow-chip gel-aero-pink' },
            { open: '++W=:', close: '++', className: 'gel-mkarrow-chip gel-aero-white' },
            { open: '++FG=:', close: '++', className: 'gel-mkarrow-chip gel-aero-fog' },
            { open: '++SL=:', close: '++', className: 'gel-mkarrow-chip gel-aero-slate' },
            { open: '++BK=:', close: '++', className: 'gel-mkarrow-chip gel-aero-black' },
            { open: '++R~:', close: '++', className: 'gel-mkarrowl-chip gel-aero-red' },
            { open: '++O~:', close: '++', className: 'gel-mkarrowl-chip gel-aero-orange' },
            { open: '++GL~:', close: '++', className: 'gel-mkarrowl-chip gel-aero-gold' },
            { open: '++Y~:', close: '++', className: 'gel-mkarrowl-chip gel-aero-yellow' },
            { open: '++L~:', close: '++', className: 'gel-mkarrowl-chip gel-aero-lime' },
            { open: '++G~:', close: '++', className: 'gel-mkarrowl-chip gel-aero-green' },
            { open: '++TU~:', close: '++', className: 'gel-mkarrowl-chip gel-aero-turquoise' },
            { open: '++T~:', close: '++', className: 'gel-mkarrowl-chip gel-aero-teal' },
            { open: '++C~:', close: '++', className: 'gel-mkarrowl-chip gel-aero-cyan' },
            { open: '++B~:', close: '++', className: 'gel-mkarrowl-chip gel-aero-blue' },
            { open: '++PR~:', close: '++', className: 'gel-mkarrowl-chip gel-aero-purple' },
            { open: '++PK~:', close: '++', className: 'gel-mkarrowl-chip gel-aero-pink' },
            { open: '++W~:', close: '++', className: 'gel-mkarrowl-chip gel-aero-white' },
            { open: '++FG~:', close: '++', className: 'gel-mkarrowl-chip gel-aero-fog' },
            { open: '++SL~:', close: '++', className: 'gel-mkarrowl-chip gel-aero-slate' },
            { open: '++BK~:', close: '++', className: 'gel-mkarrowl-chip gel-aero-black' },
            { open: '++R^:', close: '++', className: 'gel-mkhex-chip gel-aero-red' },
            { open: '++O^:', close: '++', className: 'gel-mkhex-chip gel-aero-orange' },
            { open: '++GL^:', close: '++', className: 'gel-mkhex-chip gel-aero-gold' },
            { open: '++Y^:', close: '++', className: 'gel-mkhex-chip gel-aero-yellow' },
            { open: '++L^:', close: '++', className: 'gel-mkhex-chip gel-aero-lime' },
            { open: '++G^:', close: '++', className: 'gel-mkhex-chip gel-aero-green' },
            { open: '++TU^:', close: '++', className: 'gel-mkhex-chip gel-aero-turquoise' },
            { open: '++T^:', close: '++', className: 'gel-mkhex-chip gel-aero-teal' },
            { open: '++C^:', close: '++', className: 'gel-mkhex-chip gel-aero-cyan' },
            { open: '++B^:', close: '++', className: 'gel-mkhex-chip gel-aero-blue' },
            { open: '++PR^:', close: '++', className: 'gel-mkhex-chip gel-aero-purple' },
            { open: '++PK^:', close: '++', className: 'gel-mkhex-chip gel-aero-pink' },
            { open: '++W^:', close: '++', className: 'gel-mkhex-chip gel-aero-white' },
            { open: '++FG^:', close: '++', className: 'gel-mkhex-chip gel-aero-fog' },
            { open: '++SL^:', close: '++', className: 'gel-mkhex-chip gel-aero-slate' },
            { open: '++BK^:', close: '++', className: 'gel-mkhex-chip gel-aero-black' },
            { open: '++R!:', close: '++', className: 'gel-mktab-chip gel-aero-red' },
            { open: '++O!:', close: '++', className: 'gel-mktab-chip gel-aero-orange' },
            { open: '++GL!:', close: '++', className: 'gel-mktab-chip gel-aero-gold' },
            { open: '++Y!:', close: '++', className: 'gel-mktab-chip gel-aero-yellow' },
            { open: '++L!:', close: '++', className: 'gel-mktab-chip gel-aero-lime' },
            { open: '++G!:', close: '++', className: 'gel-mktab-chip gel-aero-green' },
            { open: '++TU!:', close: '++', className: 'gel-mktab-chip gel-aero-turquoise' },
            { open: '++T!:', close: '++', className: 'gel-mktab-chip gel-aero-teal' },
            { open: '++C!:', close: '++', className: 'gel-mktab-chip gel-aero-cyan' },
            { open: '++B!:', close: '++', className: 'gel-mktab-chip gel-aero-blue' },
            { open: '++PR!:', close: '++', className: 'gel-mktab-chip gel-aero-purple' },
            { open: '++PK!:', close: '++', className: 'gel-mktab-chip gel-aero-pink' },
            { open: '++W!:', close: '++', className: 'gel-mktab-chip gel-aero-white' },
            { open: '++FG!:', close: '++', className: 'gel-mktab-chip gel-aero-fog' },
            { open: '++SL!:', close: '++', className: 'gel-mktab-chip gel-aero-slate' },
            { open: '++BK!:', close: '++', className: 'gel-mktab-chip gel-aero-black' },
            { open: '++R%:', close: '++', className: 'gel-mkfolder-chip gel-aero-red' },
            { open: '++O%:', close: '++', className: 'gel-mkfolder-chip gel-aero-orange' },
            { open: '++GL%:', close: '++', className: 'gel-mkfolder-chip gel-aero-gold' },
            { open: '++Y%:', close: '++', className: 'gel-mkfolder-chip gel-aero-yellow' },
            { open: '++L%:', close: '++', className: 'gel-mkfolder-chip gel-aero-lime' },
            { open: '++G%:', close: '++', className: 'gel-mkfolder-chip gel-aero-green' },
            { open: '++TU%:', close: '++', className: 'gel-mkfolder-chip gel-aero-turquoise' },
            { open: '++T%:', close: '++', className: 'gel-mkfolder-chip gel-aero-teal' },
            { open: '++C%:', close: '++', className: 'gel-mkfolder-chip gel-aero-cyan' },
            { open: '++B%:', close: '++', className: 'gel-mkfolder-chip gel-aero-blue' },
            { open: '++PR%:', close: '++', className: 'gel-mkfolder-chip gel-aero-purple' },
            { open: '++PK%:', close: '++', className: 'gel-mkfolder-chip gel-aero-pink' },
            { open: '++W%:', close: '++', className: 'gel-mkfolder-chip gel-aero-white' },
            { open: '++FG%:', close: '++', className: 'gel-mkfolder-chip gel-aero-fog' },
            { open: '++SL%:', close: '++', className: 'gel-mkfolder-chip gel-aero-slate' },
            { open: '++BK%:', close: '++', className: 'gel-mkfolder-chip gel-aero-black' },
            { open: '++R?:', close: '++', className: 'gel-mknotch-chip gel-aero-red' },
            { open: '++O?:', close: '++', className: 'gel-mknotch-chip gel-aero-orange' },
            { open: '++GL?:', close: '++', className: 'gel-mknotch-chip gel-aero-gold' },
            { open: '++Y?:', close: '++', className: 'gel-mknotch-chip gel-aero-yellow' },
            { open: '++L?:', close: '++', className: 'gel-mknotch-chip gel-aero-lime' },
            { open: '++G?:', close: '++', className: 'gel-mknotch-chip gel-aero-green' },
            { open: '++TU?:', close: '++', className: 'gel-mknotch-chip gel-aero-turquoise' },
            { open: '++T?:', close: '++', className: 'gel-mknotch-chip gel-aero-teal' },
            { open: '++C?:', close: '++', className: 'gel-mknotch-chip gel-aero-cyan' },
            { open: '++B?:', close: '++', className: 'gel-mknotch-chip gel-aero-blue' },
            { open: '++PR?:', close: '++', className: 'gel-mknotch-chip gel-aero-purple' },
            { open: '++PK?:', close: '++', className: 'gel-mknotch-chip gel-aero-pink' },
            { open: '++W?:', close: '++', className: 'gel-mknotch-chip gel-aero-white' },
            { open: '++FG?:', close: '++', className: 'gel-mknotch-chip gel-aero-fog' },
            { open: '++SL?:', close: '++', className: 'gel-mknotch-chip gel-aero-slate' },
            { open: '++BK?:', close: '++', className: 'gel-mknotch-chip gel-aero-black' },
            { open: '++R*:', close: '++', className: 'gel-mkticket-chip gel-aero-red' },
            { open: '++O*:', close: '++', className: 'gel-mkticket-chip gel-aero-orange' },
            { open: '++GL*:', close: '++', className: 'gel-mkticket-chip gel-aero-gold' },
            { open: '++Y*:', close: '++', className: 'gel-mkticket-chip gel-aero-yellow' },
            { open: '++L*:', close: '++', className: 'gel-mkticket-chip gel-aero-lime' },
            { open: '++G*:', close: '++', className: 'gel-mkticket-chip gel-aero-green' },
            { open: '++TU*:', close: '++', className: 'gel-mkticket-chip gel-aero-turquoise' },
            { open: '++T*:', close: '++', className: 'gel-mkticket-chip gel-aero-teal' },
            { open: '++C*:', close: '++', className: 'gel-mkticket-chip gel-aero-cyan' },
            { open: '++B*:', close: '++', className: 'gel-mkticket-chip gel-aero-blue' },
            { open: '++PR*:', close: '++', className: 'gel-mkticket-chip gel-aero-purple' },
            { open: '++PK*:', close: '++', className: 'gel-mkticket-chip gel-aero-pink' },
            { open: '++W*:', close: '++', className: 'gel-mkticket-chip gel-aero-white' },
            { open: '++FG*:', close: '++', className: 'gel-mkticket-chip gel-aero-fog' },
            { open: '++SL*:', close: '++', className: 'gel-mkticket-chip gel-aero-slate' },
            { open: '++BK*:', close: '++', className: 'gel-mkticket-chip gel-aero-black' },
            { open: '++R#:', close: '++', className: 'gel-mkoutline-chip gel-aero-red' },
            { open: '++O#:', close: '++', className: 'gel-mkoutline-chip gel-aero-orange' },
            { open: '++GL#:', close: '++', className: 'gel-mkoutline-chip gel-aero-gold' },
            { open: '++Y#:', close: '++', className: 'gel-mkoutline-chip gel-aero-yellow' },
            { open: '++L#:', close: '++', className: 'gel-mkoutline-chip gel-aero-lime' },
            { open: '++G#:', close: '++', className: 'gel-mkoutline-chip gel-aero-green' },
            { open: '++TU#:', close: '++', className: 'gel-mkoutline-chip gel-aero-turquoise' },
            { open: '++T#:', close: '++', className: 'gel-mkoutline-chip gel-aero-teal' },
            { open: '++C#:', close: '++', className: 'gel-mkoutline-chip gel-aero-cyan' },
            { open: '++B#:', close: '++', className: 'gel-mkoutline-chip gel-aero-blue' },
            { open: '++PR#:', close: '++', className: 'gel-mkoutline-chip gel-aero-purple' },
            { open: '++PK#:', close: '++', className: 'gel-mkoutline-chip gel-aero-pink' },
            { open: '++W#:', close: '++', className: 'gel-mkoutline-chip gel-aero-white' },
            { open: '++FG#:', close: '++', className: 'gel-mkoutline-chip gel-aero-fog' },
            { open: '++SL#:', close: '++', className: 'gel-mkoutline-chip gel-aero-slate' },
            { open: '++BK#:', close: '++', className: 'gel-mkoutline-chip gel-aero-black' },
            { open: '++R-:', close: '++', className: 'gel-mkoffset-chip gel-aero-red' },
            { open: '++O-:', close: '++', className: 'gel-mkoffset-chip gel-aero-orange' },
            { open: '++GL-:', close: '++', className: 'gel-mkoffset-chip gel-aero-gold' },
            { open: '++Y-:', close: '++', className: 'gel-mkoffset-chip gel-aero-yellow' },
            { open: '++L-:', close: '++', className: 'gel-mkoffset-chip gel-aero-lime' },
            { open: '++G-:', close: '++', className: 'gel-mkoffset-chip gel-aero-green' },
            { open: '++TU-:', close: '++', className: 'gel-mkoffset-chip gel-aero-turquoise' },
            { open: '++T-:', close: '++', className: 'gel-mkoffset-chip gel-aero-teal' },
            { open: '++C-:', close: '++', className: 'gel-mkoffset-chip gel-aero-cyan' },
            { open: '++B-:', close: '++', className: 'gel-mkoffset-chip gel-aero-blue' },
            { open: '++PR-:', close: '++', className: 'gel-mkoffset-chip gel-aero-purple' },
            { open: '++PK-:', close: '++', className: 'gel-mkoffset-chip gel-aero-pink' },
            { open: '++W-:', close: '++', className: 'gel-mkoffset-chip gel-aero-white' },
            { open: '++FG-:', close: '++', className: 'gel-mkoffset-chip gel-aero-fog' },
            { open: '++SL-:', close: '++', className: 'gel-mkoffset-chip gel-aero-slate' },
            { open: '++BK-:', close: '++', className: 'gel-mkoffset-chip gel-aero-black' },
            { open: '++R/:', close: '++', className: 'gel-mkmisprint-chip gel-aero-red' },
            { open: '++O/:', close: '++', className: 'gel-mkmisprint-chip gel-aero-orange' },
            { open: '++GL/:', close: '++', className: 'gel-mkmisprint-chip gel-aero-gold' },
            { open: '++Y/:', close: '++', className: 'gel-mkmisprint-chip gel-aero-yellow' },
            { open: '++L/:', close: '++', className: 'gel-mkmisprint-chip gel-aero-lime' },
            { open: '++G/:', close: '++', className: 'gel-mkmisprint-chip gel-aero-green' },
            { open: '++TU/:', close: '++', className: 'gel-mkmisprint-chip gel-aero-turquoise' },
            { open: '++T/:', close: '++', className: 'gel-mkmisprint-chip gel-aero-teal' },
            { open: '++C/:', close: '++', className: 'gel-mkmisprint-chip gel-aero-cyan' },
            { open: '++B/:', close: '++', className: 'gel-mkmisprint-chip gel-aero-blue' },
            { open: '++PR/:', close: '++', className: 'gel-mkmisprint-chip gel-aero-purple' },
            { open: '++PK/:', close: '++', className: 'gel-mkmisprint-chip gel-aero-pink' },
            { open: '++W/:', close: '++', className: 'gel-mkmisprint-chip gel-aero-white' },
            { open: '++FG/:', close: '++', className: 'gel-mkmisprint-chip gel-aero-fog' },
            { open: '++SL/:', close: '++', className: 'gel-mkmisprint-chip gel-aero-slate' },
            { open: '++BK/:', close: '++', className: 'gel-mkmisprint-chip gel-aero-black' },
            { open: '++R.:', close: '++', className: 'gel-mkframe-chip gel-aero-red' },
            { open: '++O.:', close: '++', className: 'gel-mkframe-chip gel-aero-orange' },
            { open: '++GL.:', close: '++', className: 'gel-mkframe-chip gel-aero-gold' },
            { open: '++Y.:', close: '++', className: 'gel-mkframe-chip gel-aero-yellow' },
            { open: '++L.:', close: '++', className: 'gel-mkframe-chip gel-aero-lime' },
            { open: '++G.:', close: '++', className: 'gel-mkframe-chip gel-aero-green' },
            { open: '++TU.:', close: '++', className: 'gel-mkframe-chip gel-aero-turquoise' },
            { open: '++T.:', close: '++', className: 'gel-mkframe-chip gel-aero-teal' },
            { open: '++C.:', close: '++', className: 'gel-mkframe-chip gel-aero-cyan' },
            { open: '++B.:', close: '++', className: 'gel-mkframe-chip gel-aero-blue' },
            { open: '++PR.:', close: '++', className: 'gel-mkframe-chip gel-aero-purple' },
            { open: '++PK.:', close: '++', className: 'gel-mkframe-chip gel-aero-pink' },
            { open: '++W.:', close: '++', className: 'gel-mkframe-chip gel-aero-white' },
            { open: '++FG.:', close: '++', className: 'gel-mkframe-chip gel-aero-fog' },
            { open: '++SL.:', close: '++', className: 'gel-mkframe-chip gel-aero-slate' },
            { open: '++BK.:', close: '++', className: 'gel-mkframe-chip gel-aero-black' },
            { open: '++R,:', close: '++', className: 'gel-mkglowline-chip gel-aero-red' },
            { open: '++O,:', close: '++', className: 'gel-mkglowline-chip gel-aero-orange' },
            { open: '++GL,:', close: '++', className: 'gel-mkglowline-chip gel-aero-gold' },
            { open: '++Y,:', close: '++', className: 'gel-mkglowline-chip gel-aero-yellow' },
            { open: '++L,:', close: '++', className: 'gel-mkglowline-chip gel-aero-lime' },
            { open: '++G,:', close: '++', className: 'gel-mkglowline-chip gel-aero-green' },
            { open: '++TU,:', close: '++', className: 'gel-mkglowline-chip gel-aero-turquoise' },
            { open: '++T,:', close: '++', className: 'gel-mkglowline-chip gel-aero-teal' },
            { open: '++C,:', close: '++', className: 'gel-mkglowline-chip gel-aero-cyan' },
            { open: '++B,:', close: '++', className: 'gel-mkglowline-chip gel-aero-blue' },
            { open: '++PR,:', close: '++', className: 'gel-mkglowline-chip gel-aero-purple' },
            { open: '++PK,:', close: '++', className: 'gel-mkglowline-chip gel-aero-pink' },
            { open: '++W,:', close: '++', className: 'gel-mkglowline-chip gel-aero-white' },
            { open: '++FG,:', close: '++', className: 'gel-mkglowline-chip gel-aero-fog' },
            { open: '++SL,:', close: '++', className: 'gel-mkglowline-chip gel-aero-slate' },
            { open: '++BK,:', close: '++', className: 'gel-mkglowline-chip gel-aero-black' },
            { open: '++R;:', close: '++', className: 'gel-mkblock-chip gel-aero-red' },
            { open: '++O;:', close: '++', className: 'gel-mkblock-chip gel-aero-orange' },
            { open: '++GL;:', close: '++', className: 'gel-mkblock-chip gel-aero-gold' },
            { open: '++Y;:', close: '++', className: 'gel-mkblock-chip gel-aero-yellow' },
            { open: '++L;:', close: '++', className: 'gel-mkblock-chip gel-aero-lime' },
            { open: '++G;:', close: '++', className: 'gel-mkblock-chip gel-aero-green' },
            { open: '++TU;:', close: '++', className: 'gel-mkblock-chip gel-aero-turquoise' },
            { open: '++T;:', close: '++', className: 'gel-mkblock-chip gel-aero-teal' },
            { open: '++C;:', close: '++', className: 'gel-mkblock-chip gel-aero-cyan' },
            { open: '++B;:', close: '++', className: 'gel-mkblock-chip gel-aero-blue' },
            { open: '++PR;:', close: '++', className: 'gel-mkblock-chip gel-aero-purple' },
            { open: '++PK;:', close: '++', className: 'gel-mkblock-chip gel-aero-pink' },
            { open: '++W;:', close: '++', className: 'gel-mkblock-chip gel-aero-white' },
            { open: '++FG;:', close: '++', className: 'gel-mkblock-chip gel-aero-fog' },
            { open: '++SL;:', close: '++', className: 'gel-mkblock-chip gel-aero-slate' },
            { open: '++BK;:', close: '++', className: 'gel-mkblock-chip gel-aero-black' },
            { open: '++R&:', close: '++', className: 'gel-mkhalf-chip gel-aero-red' },
            { open: '++O&:', close: '++', className: 'gel-mkhalf-chip gel-aero-orange' },
            { open: '++GL&:', close: '++', className: 'gel-mkhalf-chip gel-aero-gold' },
            { open: '++Y&:', close: '++', className: 'gel-mkhalf-chip gel-aero-yellow' },
            { open: '++L&:', close: '++', className: 'gel-mkhalf-chip gel-aero-lime' },
            { open: '++G&:', close: '++', className: 'gel-mkhalf-chip gel-aero-green' },
            { open: '++TU&:', close: '++', className: 'gel-mkhalf-chip gel-aero-turquoise' },
            { open: '++T&:', close: '++', className: 'gel-mkhalf-chip gel-aero-teal' },
            { open: '++C&:', close: '++', className: 'gel-mkhalf-chip gel-aero-cyan' },
            { open: '++B&:', close: '++', className: 'gel-mkhalf-chip gel-aero-blue' },
            { open: '++PR&:', close: '++', className: 'gel-mkhalf-chip gel-aero-purple' },
            { open: '++PK&:', close: '++', className: 'gel-mkhalf-chip gel-aero-pink' },
            { open: '++W&:', close: '++', className: 'gel-mkhalf-chip gel-aero-white' },
            { open: '++FG&:', close: '++', className: 'gel-mkhalf-chip gel-aero-fog' },
            { open: '++SL&:', close: '++', className: 'gel-mkhalf-chip gel-aero-slate' },
            { open: '++BK&:', close: '++', className: 'gel-mkhalf-chip gel-aero-black' },
            { open: '++R+:', close: '++', className: 'gel-mkspot-chip gel-aero-red' },
            { open: '++O+:', close: '++', className: 'gel-mkspot-chip gel-aero-orange' },
            { open: '++GL+:', close: '++', className: 'gel-mkspot-chip gel-aero-gold' },
            { open: '++Y+:', close: '++', className: 'gel-mkspot-chip gel-aero-yellow' },
            { open: '++L+:', close: '++', className: 'gel-mkspot-chip gel-aero-lime' },
            { open: '++G+:', close: '++', className: 'gel-mkspot-chip gel-aero-green' },
            { open: '++TU+:', close: '++', className: 'gel-mkspot-chip gel-aero-turquoise' },
            { open: '++T+:', close: '++', className: 'gel-mkspot-chip gel-aero-teal' },
            { open: '++C+:', close: '++', className: 'gel-mkspot-chip gel-aero-cyan' },
            { open: '++B+:', close: '++', className: 'gel-mkspot-chip gel-aero-blue' },
            { open: '++PR+:', close: '++', className: 'gel-mkspot-chip gel-aero-purple' },
            { open: '++PK+:', close: '++', className: 'gel-mkspot-chip gel-aero-pink' },
            { open: '++W+:', close: '++', className: 'gel-mkspot-chip gel-aero-white' },
            { open: '++FG+:', close: '++', className: 'gel-mkspot-chip gel-aero-fog' },
            { open: '++SL+:', close: '++', className: 'gel-mkspot-chip gel-aero-slate' },
            { open: '++BK+:', close: '++', className: 'gel-mkspot-chip gel-aero-black' },
            { open: '++R$:', close: '++', className: 'gel-mkglass-chip gel-aero-red' },
            { open: '++O$:', close: '++', className: 'gel-mkglass-chip gel-aero-orange' },
            { open: '++GL$:', close: '++', className: 'gel-mkglass-chip gel-aero-gold' },
            { open: '++Y$:', close: '++', className: 'gel-mkglass-chip gel-aero-yellow' },
            { open: '++L$:', close: '++', className: 'gel-mkglass-chip gel-aero-lime' },
            { open: '++G$:', close: '++', className: 'gel-mkglass-chip gel-aero-green' },
            { open: '++TU$:', close: '++', className: 'gel-mkglass-chip gel-aero-turquoise' },
            { open: '++T$:', close: '++', className: 'gel-mkglass-chip gel-aero-teal' },
            { open: '++C$:', close: '++', className: 'gel-mkglass-chip gel-aero-cyan' },
            { open: '++B$:', close: '++', className: 'gel-mkglass-chip gel-aero-blue' },
            { open: '++PR$:', close: '++', className: 'gel-mkglass-chip gel-aero-purple' },
            { open: '++PK$:', close: '++', className: 'gel-mkglass-chip gel-aero-pink' },
            { open: '++W$:', close: '++', className: 'gel-mkglass-chip gel-aero-white' },
            { open: '++FG$:', close: '++', className: 'gel-mkglass-chip gel-aero-fog' },
            { open: '++SL$:', close: '++', className: 'gel-mkglass-chip gel-aero-slate' },
            { open: '++BK$:', close: '++', className: 'gel-mkglass-chip gel-aero-black' },
            { open: '++R@:', close: '++', className: 'gel-mkpen-chip gel-aero-red' },
            { open: '++O@:', close: '++', className: 'gel-mkpen-chip gel-aero-orange' },
            { open: '++GL@:', close: '++', className: 'gel-mkpen-chip gel-aero-gold' },
            { open: '++Y@:', close: '++', className: 'gel-mkpen-chip gel-aero-yellow' },
            { open: '++L@:', close: '++', className: 'gel-mkpen-chip gel-aero-lime' },
            { open: '++G@:', close: '++', className: 'gel-mkpen-chip gel-aero-green' },
            { open: '++TU@:', close: '++', className: 'gel-mkpen-chip gel-aero-turquoise' },
            { open: '++T@:', close: '++', className: 'gel-mkpen-chip gel-aero-teal' },
            { open: '++C@:', close: '++', className: 'gel-mkpen-chip gel-aero-cyan' },
            { open: '++B@:', close: '++', className: 'gel-mkpen-chip gel-aero-blue' },
            { open: '++PR@:', close: '++', className: 'gel-mkpen-chip gel-aero-purple' },
            { open: '++PK@:', close: '++', className: 'gel-mkpen-chip gel-aero-pink' },
            { open: '++W@:', close: '++', className: 'gel-mkpen-chip gel-aero-white' },
            { open: '++FG@:', close: '++', className: 'gel-mkpen-chip gel-aero-fog' },
            { open: '++SL@:', close: '++', className: 'gel-mkpen-chip gel-aero-slate' },
            { open: '++BK@:', close: '++', className: 'gel-mkpen-chip gel-aero-black' },
            { open: '++R_:', close: '++', className: 'gel-mkquote-chip gel-aero-red' },
            { open: '++O_:', close: '++', className: 'gel-mkquote-chip gel-aero-orange' },
            { open: '++GL_:', close: '++', className: 'gel-mkquote-chip gel-aero-gold' },
            { open: '++Y_:', close: '++', className: 'gel-mkquote-chip gel-aero-yellow' },
            { open: '++L_:', close: '++', className: 'gel-mkquote-chip gel-aero-lime' },
            { open: '++G_:', close: '++', className: 'gel-mkquote-chip gel-aero-green' },
            { open: '++TU_:', close: '++', className: 'gel-mkquote-chip gel-aero-turquoise' },
            { open: '++T_:', close: '++', className: 'gel-mkquote-chip gel-aero-teal' },
            { open: '++C_:', close: '++', className: 'gel-mkquote-chip gel-aero-cyan' },
            { open: '++B_:', close: '++', className: 'gel-mkquote-chip gel-aero-blue' },
            { open: '++PR_:', close: '++', className: 'gel-mkquote-chip gel-aero-purple' },
            { open: '++PK_:', close: '++', className: 'gel-mkquote-chip gel-aero-pink' },
            { open: '++W_:', close: '++', className: 'gel-mkquote-chip gel-aero-white' },
            { open: '++FG_:', close: '++', className: 'gel-mkquote-chip gel-aero-fog' },
            { open: '++SL_:', close: '++', className: 'gel-mkquote-chip gel-aero-slate' },
            { open: '++BK_:', close: '++', className: 'gel-mkquote-chip gel-aero-black' },
            { open: '++R1:', close: '++', className: 'gel-mkstar-chip gel-aero-red' },
            { open: '++O1:', close: '++', className: 'gel-mkstar-chip gel-aero-orange' },
            { open: '++GL1:', close: '++', className: 'gel-mkstar-chip gel-aero-gold' },
            { open: '++Y1:', close: '++', className: 'gel-mkstar-chip gel-aero-yellow' },
            { open: '++L1:', close: '++', className: 'gel-mkstar-chip gel-aero-lime' },
            { open: '++G1:', close: '++', className: 'gel-mkstar-chip gel-aero-green' },
            { open: '++TU1:', close: '++', className: 'gel-mkstar-chip gel-aero-turquoise' },
            { open: '++T1:', close: '++', className: 'gel-mkstar-chip gel-aero-teal' },
            { open: '++C1:', close: '++', className: 'gel-mkstar-chip gel-aero-cyan' },
            { open: '++B1:', close: '++', className: 'gel-mkstar-chip gel-aero-blue' },
            { open: '++PR1:', close: '++', className: 'gel-mkstar-chip gel-aero-purple' },
            { open: '++PK1:', close: '++', className: 'gel-mkstar-chip gel-aero-pink' },
            { open: '++W1:', close: '++', className: 'gel-mkstar-chip gel-aero-white' },
            { open: '++FG1:', close: '++', className: 'gel-mkstar-chip gel-aero-fog' },
            { open: '++SL1:', close: '++', className: 'gel-mkstar-chip gel-aero-slate' },
            { open: '++BK1:', close: '++', className: 'gel-mkstar-chip gel-aero-black' },
            { open: '++R2:', close: '++', className: 'gel-mkrough-chip gel-aero-red' },
            { open: '++O2:', close: '++', className: 'gel-mkrough-chip gel-aero-orange' },
            { open: '++GL2:', close: '++', className: 'gel-mkrough-chip gel-aero-gold' },
            { open: '++Y2:', close: '++', className: 'gel-mkrough-chip gel-aero-yellow' },
            { open: '++L2:', close: '++', className: 'gel-mkrough-chip gel-aero-lime' },
            { open: '++G2:', close: '++', className: 'gel-mkrough-chip gel-aero-green' },
            { open: '++TU2:', close: '++', className: 'gel-mkrough-chip gel-aero-turquoise' },
            { open: '++T2:', close: '++', className: 'gel-mkrough-chip gel-aero-teal' },
            { open: '++C2:', close: '++', className: 'gel-mkrough-chip gel-aero-cyan' },
            { open: '++B2:', close: '++', className: 'gel-mkrough-chip gel-aero-blue' },
            { open: '++PR2:', close: '++', className: 'gel-mkrough-chip gel-aero-purple' },
            { open: '++PK2:', close: '++', className: 'gel-mkrough-chip gel-aero-pink' },
            { open: '++W2:', close: '++', className: 'gel-mkrough-chip gel-aero-white' },
            { open: '++FG2:', close: '++', className: 'gel-mkrough-chip gel-aero-fog' },
            { open: '++SL2:', close: '++', className: 'gel-mkrough-chip gel-aero-slate' },
            { open: '++BK2:', close: '++', className: 'gel-mkrough-chip gel-aero-black' },
            { open: '++R3:', close: '++', className: 'gel-mkhatch-chip gel-aero-red' },
            { open: '++O3:', close: '++', className: 'gel-mkhatch-chip gel-aero-orange' },
            { open: '++GL3:', close: '++', className: 'gel-mkhatch-chip gel-aero-gold' },
            { open: '++Y3:', close: '++', className: 'gel-mkhatch-chip gel-aero-yellow' },
            { open: '++L3:', close: '++', className: 'gel-mkhatch-chip gel-aero-lime' },
            { open: '++G3:', close: '++', className: 'gel-mkhatch-chip gel-aero-green' },
            { open: '++TU3:', close: '++', className: 'gel-mkhatch-chip gel-aero-turquoise' },
            { open: '++T3:', close: '++', className: 'gel-mkhatch-chip gel-aero-teal' },
            { open: '++C3:', close: '++', className: 'gel-mkhatch-chip gel-aero-cyan' },
            { open: '++B3:', close: '++', className: 'gel-mkhatch-chip gel-aero-blue' },
            { open: '++PR3:', close: '++', className: 'gel-mkhatch-chip gel-aero-purple' },
            { open: '++PK3:', close: '++', className: 'gel-mkhatch-chip gel-aero-pink' },
            { open: '++W3:', close: '++', className: 'gel-mkhatch-chip gel-aero-white' },
            { open: '++FG3:', close: '++', className: 'gel-mkhatch-chip gel-aero-fog' },
            { open: '++SL3:', close: '++', className: 'gel-mkhatch-chip gel-aero-slate' },
            { open: '++BK3:', close: '++', className: 'gel-mkhatch-chip gel-aero-black' },
            { open: '++R4:', close: '++', className: 'gel-mkfade-chip gel-aero-red' },
            { open: '++O4:', close: '++', className: 'gel-mkfade-chip gel-aero-orange' },
            { open: '++GL4:', close: '++', className: 'gel-mkfade-chip gel-aero-gold' },
            { open: '++Y4:', close: '++', className: 'gel-mkfade-chip gel-aero-yellow' },
            { open: '++L4:', close: '++', className: 'gel-mkfade-chip gel-aero-lime' },
            { open: '++G4:', close: '++', className: 'gel-mkfade-chip gel-aero-green' },
            { open: '++TU4:', close: '++', className: 'gel-mkfade-chip gel-aero-turquoise' },
            { open: '++T4:', close: '++', className: 'gel-mkfade-chip gel-aero-teal' },
            { open: '++C4:', close: '++', className: 'gel-mkfade-chip gel-aero-cyan' },
            { open: '++B4:', close: '++', className: 'gel-mkfade-chip gel-aero-blue' },
            { open: '++PR4:', close: '++', className: 'gel-mkfade-chip gel-aero-purple' },
            { open: '++PK4:', close: '++', className: 'gel-mkfade-chip gel-aero-pink' },
            { open: '++W4:', close: '++', className: 'gel-mkfade-chip gel-aero-white' },
            { open: '++FG4:', close: '++', className: 'gel-mkfade-chip gel-aero-fog' },
            { open: '++SL4:', close: '++', className: 'gel-mkfade-chip gel-aero-slate' },
            { open: '++BK4:', close: '++', className: 'gel-mkfade-chip gel-aero-black' },
            { open: '++R5:', close: '++', className: 'gel-mkcapsule-chip gel-aero-red' },
            { open: '++O5:', close: '++', className: 'gel-mkcapsule-chip gel-aero-orange' },
            { open: '++GL5:', close: '++', className: 'gel-mkcapsule-chip gel-aero-gold' },
            { open: '++Y5:', close: '++', className: 'gel-mkcapsule-chip gel-aero-yellow' },
            { open: '++L5:', close: '++', className: 'gel-mkcapsule-chip gel-aero-lime' },
            { open: '++G5:', close: '++', className: 'gel-mkcapsule-chip gel-aero-green' },
            { open: '++TU5:', close: '++', className: 'gel-mkcapsule-chip gel-aero-turquoise' },
            { open: '++T5:', close: '++', className: 'gel-mkcapsule-chip gel-aero-teal' },
            { open: '++C5:', close: '++', className: 'gel-mkcapsule-chip gel-aero-cyan' },
            { open: '++B5:', close: '++', className: 'gel-mkcapsule-chip gel-aero-blue' },
            { open: '++PR5:', close: '++', className: 'gel-mkcapsule-chip gel-aero-purple' },
            { open: '++PK5:', close: '++', className: 'gel-mkcapsule-chip gel-aero-pink' },
            { open: '++W5:', close: '++', className: 'gel-mkcapsule-chip gel-aero-white' },
            { open: '++FG5:', close: '++', className: 'gel-mkcapsule-chip gel-aero-fog' },
            { open: '++SL5:', close: '++', className: 'gel-mkcapsule-chip gel-aero-slate' },
            { open: '++BK5:', close: '++', className: 'gel-mkcapsule-chip gel-aero-black' },
            { open: '++R6:', close: '++', className: 'gel-mkribbon-chip gel-aero-red' },
            { open: '++O6:', close: '++', className: 'gel-mkribbon-chip gel-aero-orange' },
            { open: '++GL6:', close: '++', className: 'gel-mkribbon-chip gel-aero-gold' },
            { open: '++Y6:', close: '++', className: 'gel-mkribbon-chip gel-aero-yellow' },
            { open: '++L6:', close: '++', className: 'gel-mkribbon-chip gel-aero-lime' },
            { open: '++G6:', close: '++', className: 'gel-mkribbon-chip gel-aero-green' },
            { open: '++TU6:', close: '++', className: 'gel-mkribbon-chip gel-aero-turquoise' },
            { open: '++T6:', close: '++', className: 'gel-mkribbon-chip gel-aero-teal' },
            { open: '++C6:', close: '++', className: 'gel-mkribbon-chip gel-aero-cyan' },
            { open: '++B6:', close: '++', className: 'gel-mkribbon-chip gel-aero-blue' },
            { open: '++PR6:', close: '++', className: 'gel-mkribbon-chip gel-aero-purple' },
            { open: '++PK6:', close: '++', className: 'gel-mkribbon-chip gel-aero-pink' },
            { open: '++W6:', close: '++', className: 'gel-mkribbon-chip gel-aero-white' },
            { open: '++FG6:', close: '++', className: 'gel-mkribbon-chip gel-aero-fog' },
            { open: '++SL6:', close: '++', className: 'gel-mkribbon-chip gel-aero-slate' },
            { open: '++BK6:', close: '++', className: 'gel-mkribbon-chip gel-aero-black' },
            { open: '++R7:', close: '++', className: 'gel-mksticker-chip gel-aero-red' },
            { open: '++O7:', close: '++', className: 'gel-mksticker-chip gel-aero-orange' },
            { open: '++GL7:', close: '++', className: 'gel-mksticker-chip gel-aero-gold' },
            { open: '++Y7:', close: '++', className: 'gel-mksticker-chip gel-aero-yellow' },
            { open: '++L7:', close: '++', className: 'gel-mksticker-chip gel-aero-lime' },
            { open: '++G7:', close: '++', className: 'gel-mksticker-chip gel-aero-green' },
            { open: '++TU7:', close: '++', className: 'gel-mksticker-chip gel-aero-turquoise' },
            { open: '++T7:', close: '++', className: 'gel-mksticker-chip gel-aero-teal' },
            { open: '++C7:', close: '++', className: 'gel-mksticker-chip gel-aero-cyan' },
            { open: '++B7:', close: '++', className: 'gel-mksticker-chip gel-aero-blue' },
            { open: '++PR7:', close: '++', className: 'gel-mksticker-chip gel-aero-purple' },
            { open: '++PK7:', close: '++', className: 'gel-mksticker-chip gel-aero-pink' },
            { open: '++W7:', close: '++', className: 'gel-mksticker-chip gel-aero-white' },
            { open: '++FG7:', close: '++', className: 'gel-mksticker-chip gel-aero-fog' },
            { open: '++SL7:', close: '++', className: 'gel-mksticker-chip gel-aero-slate' },
            { open: '++BK7:', close: '++', className: 'gel-mksticker-chip gel-aero-black' },
            { open: '++R:(', close: '++', className: 'gel-eozipper-chip gel-aero-red' },
            { open: '++O:(', close: '++', className: 'gel-eozipper-chip gel-aero-orange' },
            { open: '++GL:(', close: '++', className: 'gel-eozipper-chip gel-aero-gold' },
            { open: '++Y:(', close: '++', className: 'gel-eozipper-chip gel-aero-yellow' },
            { open: '++L:(', close: '++', className: 'gel-eozipper-chip gel-aero-lime' },
            { open: '++G:(', close: '++', className: 'gel-eozipper-chip gel-aero-green' },
            { open: '++TU:(', close: '++', className: 'gel-eozipper-chip gel-aero-turquoise' },
            { open: '++T:(', close: '++', className: 'gel-eozipper-chip gel-aero-teal' },
            { open: '++C:(', close: '++', className: 'gel-eozipper-chip gel-aero-cyan' },
            { open: '++B:(', close: '++', className: 'gel-eozipper-chip gel-aero-blue' },
            { open: '++PR:(', close: '++', className: 'gel-eozipper-chip gel-aero-purple' },
            { open: '++PK:(', close: '++', className: 'gel-eozipper-chip gel-aero-pink' },
            { open: '++W:(', close: '++', className: 'gel-eozipper-chip gel-aero-white' },
            { open: '++FG:(', close: '++', className: 'gel-eozipper-chip gel-aero-fog' },
            { open: '++SL:(', close: '++', className: 'gel-eozipper-chip gel-aero-slate' },
            { open: '++BK:(', close: '++', className: 'gel-eozipper-chip gel-aero-black' },
            { open: '++R.(', close: '++', className: 'gel-eobattery-chip gel-aero-red' },
            { open: '++O.(', close: '++', className: 'gel-eobattery-chip gel-aero-orange' },
            { open: '++GL.(', close: '++', className: 'gel-eobattery-chip gel-aero-gold' },
            { open: '++Y.(', close: '++', className: 'gel-eobattery-chip gel-aero-yellow' },
            { open: '++L.(', close: '++', className: 'gel-eobattery-chip gel-aero-lime' },
            { open: '++G.(', close: '++', className: 'gel-eobattery-chip gel-aero-green' },
            { open: '++TU.(', close: '++', className: 'gel-eobattery-chip gel-aero-turquoise' },
            { open: '++T.(', close: '++', className: 'gel-eobattery-chip gel-aero-teal' },
            { open: '++C.(', close: '++', className: 'gel-eobattery-chip gel-aero-cyan' },
            { open: '++B.(', close: '++', className: 'gel-eobattery-chip gel-aero-blue' },
            { open: '++PR.(', close: '++', className: 'gel-eobattery-chip gel-aero-purple' },
            { open: '++PK.(', close: '++', className: 'gel-eobattery-chip gel-aero-pink' },
            { open: '++W.(', close: '++', className: 'gel-eobattery-chip gel-aero-white' },
            { open: '++FG.(', close: '++', className: 'gel-eobattery-chip gel-aero-fog' },
            { open: '++SL.(', close: '++', className: 'gel-eobattery-chip gel-aero-slate' },
            { open: '++BK.(', close: '++', className: 'gel-eobattery-chip gel-aero-black' },
            { open: '++R=(', close: '++', className: 'gel-wtwave-chip gel-aero-red' },
            { open: '++O=(', close: '++', className: 'gel-wtwave-chip gel-aero-orange' },
            { open: '++GL=(', close: '++', className: 'gel-wtwave-chip gel-aero-gold' },
            { open: '++Y=(', close: '++', className: 'gel-wtwave-chip gel-aero-yellow' },
            { open: '++L=(', close: '++', className: 'gel-wtwave-chip gel-aero-lime' },
            { open: '++G=(', close: '++', className: 'gel-wtwave-chip gel-aero-green' },
            { open: '++TU=(', close: '++', className: 'gel-wtwave-chip gel-aero-turquoise' },
            { open: '++T=(', close: '++', className: 'gel-wtwave-chip gel-aero-teal' },
            { open: '++C=(', close: '++', className: 'gel-wtwave-chip gel-aero-cyan' },
            { open: '++B=(', close: '++', className: 'gel-wtwave-chip gel-aero-blue' },
            { open: '++PR=(', close: '++', className: 'gel-wtwave-chip gel-aero-purple' },
            { open: '++PK=(', close: '++', className: 'gel-wtwave-chip gel-aero-pink' },
            { open: '++W=(', close: '++', className: 'gel-wtwave-chip gel-aero-white' },
            { open: '++FG=(', close: '++', className: 'gel-wtwave-chip gel-aero-fog' },
            { open: '++SL=(', close: '++', className: 'gel-wtwave-chip gel-aero-slate' },
            { open: '++BK=(', close: '++', className: 'gel-wtwave-chip gel-aero-black' },
            { open: '++R~(', close: '++', className: 'gel-wtclown-chip gel-aero-red' },
            { open: '++O~(', close: '++', className: 'gel-wtclown-chip gel-aero-orange' },
            { open: '++GL~(', close: '++', className: 'gel-wtclown-chip gel-aero-gold' },
            { open: '++Y~(', close: '++', className: 'gel-wtclown-chip gel-aero-yellow' },
            { open: '++L~(', close: '++', className: 'gel-wtclown-chip gel-aero-lime' },
            { open: '++G~(', close: '++', className: 'gel-wtclown-chip gel-aero-green' },
            { open: '++TU~(', close: '++', className: 'gel-wtclown-chip gel-aero-turquoise' },
            { open: '++T~(', close: '++', className: 'gel-wtclown-chip gel-aero-teal' },
            { open: '++C~(', close: '++', className: 'gel-wtclown-chip gel-aero-cyan' },
            { open: '++B~(', close: '++', className: 'gel-wtclown-chip gel-aero-blue' },
            { open: '++PR~(', close: '++', className: 'gel-wtclown-chip gel-aero-purple' },
            { open: '++PK~(', close: '++', className: 'gel-wtclown-chip gel-aero-pink' },
            { open: '++W~(', close: '++', className: 'gel-wtclown-chip gel-aero-white' },
            { open: '++FG~(', close: '++', className: 'gel-wtclown-chip gel-aero-fog' },
            { open: '++SL~(', close: '++', className: 'gel-wtclown-chip gel-aero-slate' },
            { open: '++BK~(', close: '++', className: 'gel-wtclown-chip gel-aero-black' },
            { open: '++R^(', close: '++', className: 'gel-wtroad-chip gel-aero-red' },
            { open: '++O^(', close: '++', className: 'gel-wtroad-chip gel-aero-orange' },
            { open: '++GL^(', close: '++', className: 'gel-wtroad-chip gel-aero-gold' },
            { open: '++Y^(', close: '++', className: 'gel-wtroad-chip gel-aero-yellow' },
            { open: '++L^(', close: '++', className: 'gel-wtroad-chip gel-aero-lime' },
            { open: '++G^(', close: '++', className: 'gel-wtroad-chip gel-aero-green' },
            { open: '++TU^(', close: '++', className: 'gel-wtroad-chip gel-aero-turquoise' },
            { open: '++T^(', close: '++', className: 'gel-wtroad-chip gel-aero-teal' },
            { open: '++C^(', close: '++', className: 'gel-wtroad-chip gel-aero-cyan' },
            { open: '++B^(', close: '++', className: 'gel-wtroad-chip gel-aero-blue' },
            { open: '++PR^(', close: '++', className: 'gel-wtroad-chip gel-aero-purple' },
            { open: '++PK^(', close: '++', className: 'gel-wtroad-chip gel-aero-pink' },
            { open: '++W^(', close: '++', className: 'gel-wtroad-chip gel-aero-white' },
            { open: '++FG^(', close: '++', className: 'gel-wtroad-chip gel-aero-fog' },
            { open: '++SL^(', close: '++', className: 'gel-wtroad-chip gel-aero-slate' },
            { open: '++BK^(', close: '++', className: 'gel-wtroad-chip gel-aero-black' },
            { open: '++R!(', close: '++', className: 'gel-wttitle-chip gel-aero-red' },
            { open: '++O!(', close: '++', className: 'gel-wttitle-chip gel-aero-orange' },
            { open: '++GL!(', close: '++', className: 'gel-wttitle-chip gel-aero-gold' },
            { open: '++Y!(', close: '++', className: 'gel-wttitle-chip gel-aero-yellow' },
            { open: '++L!(', close: '++', className: 'gel-wttitle-chip gel-aero-lime' },
            { open: '++G!(', close: '++', className: 'gel-wttitle-chip gel-aero-green' },
            { open: '++TU!(', close: '++', className: 'gel-wttitle-chip gel-aero-turquoise' },
            { open: '++T!(', close: '++', className: 'gel-wttitle-chip gel-aero-teal' },
            { open: '++C!(', close: '++', className: 'gel-wttitle-chip gel-aero-cyan' },
            { open: '++B!(', close: '++', className: 'gel-wttitle-chip gel-aero-blue' },
            { open: '++PR!(', close: '++', className: 'gel-wttitle-chip gel-aero-purple' },
            { open: '++PK!(', close: '++', className: 'gel-wttitle-chip gel-aero-pink' },
            { open: '++W!(', close: '++', className: 'gel-wttitle-chip gel-aero-white' },
            { open: '++FG!(', close: '++', className: 'gel-wttitle-chip gel-aero-fog' },
            { open: '++SL!(', close: '++', className: 'gel-wttitle-chip gel-aero-slate' },
            { open: '++BK!(', close: '++', className: 'gel-wttitle-chip gel-aero-black' },
            { open: '++R%(', close: '++', className: 'gel-wtdrops-chip gel-aero-red' },
            { open: '++O%(', close: '++', className: 'gel-wtdrops-chip gel-aero-orange' },
            { open: '++GL%(', close: '++', className: 'gel-wtdrops-chip gel-aero-gold' },
            { open: '++Y%(', close: '++', className: 'gel-wtdrops-chip gel-aero-yellow' },
            { open: '++L%(', close: '++', className: 'gel-wtdrops-chip gel-aero-lime' },
            { open: '++G%(', close: '++', className: 'gel-wtdrops-chip gel-aero-green' },
            { open: '++TU%(', close: '++', className: 'gel-wtdrops-chip gel-aero-turquoise' },
            { open: '++T%(', close: '++', className: 'gel-wtdrops-chip gel-aero-teal' },
            { open: '++C%(', close: '++', className: 'gel-wtdrops-chip gel-aero-cyan' },
            { open: '++B%(', close: '++', className: 'gel-wtdrops-chip gel-aero-blue' },
            { open: '++PR%(', close: '++', className: 'gel-wtdrops-chip gel-aero-purple' },
            { open: '++PK%(', close: '++', className: 'gel-wtdrops-chip gel-aero-pink' },
            { open: '++W%(', close: '++', className: 'gel-wtdrops-chip gel-aero-white' },
            { open: '++FG%(', close: '++', className: 'gel-wtdrops-chip gel-aero-fog' },
            { open: '++SL%(', close: '++', className: 'gel-wtdrops-chip gel-aero-slate' },
            { open: '++BK%(', close: '++', className: 'gel-wtdrops-chip gel-aero-black' },
            { open: '++R?(', close: '++', className: 'gel-wtshell-chip gel-aero-red' },
            { open: '++O?(', close: '++', className: 'gel-wtshell-chip gel-aero-orange' },
            { open: '++GL?(', close: '++', className: 'gel-wtshell-chip gel-aero-gold' },
            { open: '++Y?(', close: '++', className: 'gel-wtshell-chip gel-aero-yellow' },
            { open: '++L?(', close: '++', className: 'gel-wtshell-chip gel-aero-lime' },
            { open: '++G?(', close: '++', className: 'gel-wtshell-chip gel-aero-green' },
            { open: '++TU?(', close: '++', className: 'gel-wtshell-chip gel-aero-turquoise' },
            { open: '++T?(', close: '++', className: 'gel-wtshell-chip gel-aero-teal' },
            { open: '++C?(', close: '++', className: 'gel-wtshell-chip gel-aero-cyan' },
            { open: '++B?(', close: '++', className: 'gel-wtshell-chip gel-aero-blue' },
            { open: '++PR?(', close: '++', className: 'gel-wtshell-chip gel-aero-purple' },
            { open: '++PK?(', close: '++', className: 'gel-wtshell-chip gel-aero-pink' },
            { open: '++W?(', close: '++', className: 'gel-wtshell-chip gel-aero-white' },
            { open: '++FG?(', close: '++', className: 'gel-wtshell-chip gel-aero-fog' },
            { open: '++SL?(', close: '++', className: 'gel-wtshell-chip gel-aero-slate' },
            { open: '++BK?(', close: '++', className: 'gel-wtshell-chip gel-aero-black' },
            { open: '++R*(', close: '++', className: 'gel-wtcoral-chip gel-aero-red' },
            { open: '++O*(', close: '++', className: 'gel-wtcoral-chip gel-aero-orange' },
            { open: '++GL*(', close: '++', className: 'gel-wtcoral-chip gel-aero-gold' },
            { open: '++Y*(', close: '++', className: 'gel-wtcoral-chip gel-aero-yellow' },
            { open: '++L*(', close: '++', className: 'gel-wtcoral-chip gel-aero-lime' },
            { open: '++G*(', close: '++', className: 'gel-wtcoral-chip gel-aero-green' },
            { open: '++TU*(', close: '++', className: 'gel-wtcoral-chip gel-aero-turquoise' },
            { open: '++T*(', close: '++', className: 'gel-wtcoral-chip gel-aero-teal' },
            { open: '++C*(', close: '++', className: 'gel-wtcoral-chip gel-aero-cyan' },
            { open: '++B*(', close: '++', className: 'gel-wtcoral-chip gel-aero-blue' },
            { open: '++PR*(', close: '++', className: 'gel-wtcoral-chip gel-aero-purple' },
            { open: '++PK*(', close: '++', className: 'gel-wtcoral-chip gel-aero-pink' },
            { open: '++W*(', close: '++', className: 'gel-wtcoral-chip gel-aero-white' },
            { open: '++FG*(', close: '++', className: 'gel-wtcoral-chip gel-aero-fog' },
            { open: '++SL*(', close: '++', className: 'gel-wtcoral-chip gel-aero-slate' },
            { open: '++BK*(', close: '++', className: 'gel-wtcoral-chip gel-aero-black' },
            { open: '++R#(', close: '++', className: 'gel-wtlily-chip gel-aero-red' },
            { open: '++O#(', close: '++', className: 'gel-wtlily-chip gel-aero-orange' },
            { open: '++GL#(', close: '++', className: 'gel-wtlily-chip gel-aero-gold' },
            { open: '++Y#(', close: '++', className: 'gel-wtlily-chip gel-aero-yellow' },
            { open: '++L#(', close: '++', className: 'gel-wtlily-chip gel-aero-lime' },
            { open: '++G#(', close: '++', className: 'gel-wtlily-chip gel-aero-green' },
            { open: '++TU#(', close: '++', className: 'gel-wtlily-chip gel-aero-turquoise' },
            { open: '++T#(', close: '++', className: 'gel-wtlily-chip gel-aero-teal' },
            { open: '++C#(', close: '++', className: 'gel-wtlily-chip gel-aero-cyan' },
            { open: '++B#(', close: '++', className: 'gel-wtlily-chip gel-aero-blue' },
            { open: '++PR#(', close: '++', className: 'gel-wtlily-chip gel-aero-purple' },
            { open: '++PK#(', close: '++', className: 'gel-wtlily-chip gel-aero-pink' },
            { open: '++W#(', close: '++', className: 'gel-wtlily-chip gel-aero-white' },
            { open: '++FG#(', close: '++', className: 'gel-wtlily-chip gel-aero-fog' },
            { open: '++SL#(', close: '++', className: 'gel-wtlily-chip gel-aero-slate' },
            { open: '++BK#(', close: '++', className: 'gel-wtlily-chip gel-aero-black' },
            { open: '++R-(', close: '++', className: 'gel-wtsun-chip gel-aero-red' },
            { open: '++O-(', close: '++', className: 'gel-wtsun-chip gel-aero-orange' },
            { open: '++GL-(', close: '++', className: 'gel-wtsun-chip gel-aero-gold' },
            { open: '++Y-(', close: '++', className: 'gel-wtsun-chip gel-aero-yellow' },
            { open: '++L-(', close: '++', className: 'gel-wtsun-chip gel-aero-lime' },
            { open: '++G-(', close: '++', className: 'gel-wtsun-chip gel-aero-green' },
            { open: '++TU-(', close: '++', className: 'gel-wtsun-chip gel-aero-turquoise' },
            { open: '++T-(', close: '++', className: 'gel-wtsun-chip gel-aero-teal' },
            { open: '++C-(', close: '++', className: 'gel-wtsun-chip gel-aero-cyan' },
            { open: '++B-(', close: '++', className: 'gel-wtsun-chip gel-aero-blue' },
            { open: '++PR-(', close: '++', className: 'gel-wtsun-chip gel-aero-purple' },
            { open: '++PK-(', close: '++', className: 'gel-wtsun-chip gel-aero-pink' },
            { open: '++W-(', close: '++', className: 'gel-wtsun-chip gel-aero-white' },
            { open: '++FG-(', close: '++', className: 'gel-wtsun-chip gel-aero-fog' },
            { open: '++SL-(', close: '++', className: 'gel-wtsun-chip gel-aero-slate' },
            { open: '++BK-(', close: '++', className: 'gel-wtsun-chip gel-aero-black' },
            { open: '++R/(', close: '++', className: 'gel-wtpebble-chip gel-aero-red' },
            { open: '++O/(', close: '++', className: 'gel-wtpebble-chip gel-aero-orange' },
            { open: '++GL/(', close: '++', className: 'gel-wtpebble-chip gel-aero-gold' },
            { open: '++Y/(', close: '++', className: 'gel-wtpebble-chip gel-aero-yellow' },
            { open: '++L/(', close: '++', className: 'gel-wtpebble-chip gel-aero-lime' },
            { open: '++G/(', close: '++', className: 'gel-wtpebble-chip gel-aero-green' },
            { open: '++TU/(', close: '++', className: 'gel-wtpebble-chip gel-aero-turquoise' },
            { open: '++T/(', close: '++', className: 'gel-wtpebble-chip gel-aero-teal' },
            { open: '++C/(', close: '++', className: 'gel-wtpebble-chip gel-aero-cyan' },
            { open: '++B/(', close: '++', className: 'gel-wtpebble-chip gel-aero-blue' },
            { open: '++PR/(', close: '++', className: 'gel-wtpebble-chip gel-aero-purple' },
            { open: '++PK/(', close: '++', className: 'gel-wtpebble-chip gel-aero-pink' },
            { open: '++W/(', close: '++', className: 'gel-wtpebble-chip gel-aero-white' },
            { open: '++FG/(', close: '++', className: 'gel-wtpebble-chip gel-aero-fog' },
            { open: '++SL/(', close: '++', className: 'gel-wtpebble-chip gel-aero-slate' },
            { open: '++BK/(', close: '++', className: 'gel-wtpebble-chip gel-aero-black' },
            { open: '++R5(', close: '++', className: 'gel-wtsparkle-chip gel-aero-red' },
            { open: '++O5(', close: '++', className: 'gel-wtsparkle-chip gel-aero-orange' },
            { open: '++GL5(', close: '++', className: 'gel-wtsparkle-chip gel-aero-gold' },
            { open: '++Y5(', close: '++', className: 'gel-wtsparkle-chip gel-aero-yellow' },
            { open: '++L5(', close: '++', className: 'gel-wtsparkle-chip gel-aero-lime' },
            { open: '++G5(', close: '++', className: 'gel-wtsparkle-chip gel-aero-green' },
            { open: '++TU5(', close: '++', className: 'gel-wtsparkle-chip gel-aero-turquoise' },
            { open: '++T5(', close: '++', className: 'gel-wtsparkle-chip gel-aero-teal' },
            { open: '++C5(', close: '++', className: 'gel-wtsparkle-chip gel-aero-cyan' },
            { open: '++B5(', close: '++', className: 'gel-wtsparkle-chip gel-aero-blue' },
            { open: '++PR5(', close: '++', className: 'gel-wtsparkle-chip gel-aero-purple' },
            { open: '++PK5(', close: '++', className: 'gel-wtsparkle-chip gel-aero-pink' },
            { open: '++W5(', close: '++', className: 'gel-wtsparkle-chip gel-aero-white' },
            { open: '++FG5(', close: '++', className: 'gel-wtsparkle-chip gel-aero-fog' },
            { open: '++SL5(', close: '++', className: 'gel-wtsparkle-chip gel-aero-slate' },
            { open: '++BK5(', close: '++', className: 'gel-wtsparkle-chip gel-aero-black' },
            { open: '++R6(', close: '++', className: 'gel-wtskyline-chip gel-aero-red' },
            { open: '++O6(', close: '++', className: 'gel-wtskyline-chip gel-aero-orange' },
            { open: '++GL6(', close: '++', className: 'gel-wtskyline-chip gel-aero-gold' },
            { open: '++Y6(', close: '++', className: 'gel-wtskyline-chip gel-aero-yellow' },
            { open: '++L6(', close: '++', className: 'gel-wtskyline-chip gel-aero-lime' },
            { open: '++G6(', close: '++', className: 'gel-wtskyline-chip gel-aero-green' },
            { open: '++TU6(', close: '++', className: 'gel-wtskyline-chip gel-aero-turquoise' },
            { open: '++T6(', close: '++', className: 'gel-wtskyline-chip gel-aero-teal' },
            { open: '++C6(', close: '++', className: 'gel-wtskyline-chip gel-aero-cyan' },
            { open: '++B6(', close: '++', className: 'gel-wtskyline-chip gel-aero-blue' },
            { open: '++PR6(', close: '++', className: 'gel-wtskyline-chip gel-aero-purple' },
            { open: '++PK6(', close: '++', className: 'gel-wtskyline-chip gel-aero-pink' },
            { open: '++W6(', close: '++', className: 'gel-wtskyline-chip gel-aero-white' },
            { open: '++FG6(', close: '++', className: 'gel-wtskyline-chip gel-aero-fog' },
            { open: '++SL6(', close: '++', className: 'gel-wtskyline-chip gel-aero-slate' },
            { open: '++BK6(', close: '++', className: 'gel-wtskyline-chip gel-aero-black' },
            { open: '++R7(', close: '++', className: 'gel-wtripple-chip gel-aero-red' },
            { open: '++O7(', close: '++', className: 'gel-wtripple-chip gel-aero-orange' },
            { open: '++GL7(', close: '++', className: 'gel-wtripple-chip gel-aero-gold' },
            { open: '++Y7(', close: '++', className: 'gel-wtripple-chip gel-aero-yellow' },
            { open: '++L7(', close: '++', className: 'gel-wtripple-chip gel-aero-lime' },
            { open: '++G7(', close: '++', className: 'gel-wtripple-chip gel-aero-green' },
            { open: '++TU7(', close: '++', className: 'gel-wtripple-chip gel-aero-turquoise' },
            { open: '++T7(', close: '++', className: 'gel-wtripple-chip gel-aero-teal' },
            { open: '++C7(', close: '++', className: 'gel-wtripple-chip gel-aero-cyan' },
            { open: '++B7(', close: '++', className: 'gel-wtripple-chip gel-aero-blue' },
            { open: '++PR7(', close: '++', className: 'gel-wtripple-chip gel-aero-purple' },
            { open: '++PK7(', close: '++', className: 'gel-wtripple-chip gel-aero-pink' },
            { open: '++W7(', close: '++', className: 'gel-wtripple-chip gel-aero-white' },
            { open: '++FG7(', close: '++', className: 'gel-wtripple-chip gel-aero-fog' },
            { open: '++SL7(', close: '++', className: 'gel-wtripple-chip gel-aero-slate' },
            { open: '++BK7(', close: '++', className: 'gel-wtripple-chip gel-aero-black' },
            { open: '++R8(', close: '++', className: 'gel-wtarch-chip gel-aero-red' },
            { open: '++O8(', close: '++', className: 'gel-wtarch-chip gel-aero-orange' },
            { open: '++GL8(', close: '++', className: 'gel-wtarch-chip gel-aero-gold' },
            { open: '++Y8(', close: '++', className: 'gel-wtarch-chip gel-aero-yellow' },
            { open: '++L8(', close: '++', className: 'gel-wtarch-chip gel-aero-lime' },
            { open: '++G8(', close: '++', className: 'gel-wtarch-chip gel-aero-green' },
            { open: '++TU8(', close: '++', className: 'gel-wtarch-chip gel-aero-turquoise' },
            { open: '++T8(', close: '++', className: 'gel-wtarch-chip gel-aero-teal' },
            { open: '++C8(', close: '++', className: 'gel-wtarch-chip gel-aero-cyan' },
            { open: '++B8(', close: '++', className: 'gel-wtarch-chip gel-aero-blue' },
            { open: '++PR8(', close: '++', className: 'gel-wtarch-chip gel-aero-purple' },
            { open: '++PK8(', close: '++', className: 'gel-wtarch-chip gel-aero-pink' },
            { open: '++W8(', close: '++', className: 'gel-wtarch-chip gel-aero-white' },
            { open: '++FG8(', close: '++', className: 'gel-wtarch-chip gel-aero-fog' },
            { open: '++SL8(', close: '++', className: 'gel-wtarch-chip gel-aero-slate' },
            { open: '++BK8(', close: '++', className: 'gel-wtarch-chip gel-aero-black' },
            { open: '++R9(', close: '++', className: 'gel-wtweed-chip gel-aero-red' },
            { open: '++O9(', close: '++', className: 'gel-wtweed-chip gel-aero-orange' },
            { open: '++GL9(', close: '++', className: 'gel-wtweed-chip gel-aero-gold' },
            { open: '++Y9(', close: '++', className: 'gel-wtweed-chip gel-aero-yellow' },
            { open: '++L9(', close: '++', className: 'gel-wtweed-chip gel-aero-lime' },
            { open: '++G9(', close: '++', className: 'gel-wtweed-chip gel-aero-green' },
            { open: '++TU9(', close: '++', className: 'gel-wtweed-chip gel-aero-turquoise' },
            { open: '++T9(', close: '++', className: 'gel-wtweed-chip gel-aero-teal' },
            { open: '++C9(', close: '++', className: 'gel-wtweed-chip gel-aero-cyan' },
            { open: '++B9(', close: '++', className: 'gel-wtweed-chip gel-aero-blue' },
            { open: '++PR9(', close: '++', className: 'gel-wtweed-chip gel-aero-purple' },
            { open: '++PK9(', close: '++', className: 'gel-wtweed-chip gel-aero-pink' },
            { open: '++W9(', close: '++', className: 'gel-wtweed-chip gel-aero-white' },
            { open: '++FG9(', close: '++', className: 'gel-wtweed-chip gel-aero-fog' },
            { open: '++SL9(', close: '++', className: 'gel-wtweed-chip gel-aero-slate' },
            { open: '++BK9(', close: '++', className: 'gel-wtweed-chip gel-aero-black' },
            { open: '++R0(', close: '++', className: 'gel-wtfish-chip gel-aero-red' },
            { open: '++O0(', close: '++', className: 'gel-wtfish-chip gel-aero-orange' },
            { open: '++GL0(', close: '++', className: 'gel-wtfish-chip gel-aero-gold' },
            { open: '++Y0(', close: '++', className: 'gel-wtfish-chip gel-aero-yellow' },
            { open: '++L0(', close: '++', className: 'gel-wtfish-chip gel-aero-lime' },
            { open: '++G0(', close: '++', className: 'gel-wtfish-chip gel-aero-green' },
            { open: '++TU0(', close: '++', className: 'gel-wtfish-chip gel-aero-turquoise' },
            { open: '++T0(', close: '++', className: 'gel-wtfish-chip gel-aero-teal' },
            { open: '++C0(', close: '++', className: 'gel-wtfish-chip gel-aero-cyan' },
            { open: '++B0(', close: '++', className: 'gel-wtfish-chip gel-aero-blue' },
            { open: '++PR0(', close: '++', className: 'gel-wtfish-chip gel-aero-purple' },
            { open: '++PK0(', close: '++', className: 'gel-wtfish-chip gel-aero-pink' },
            { open: '++W0(', close: '++', className: 'gel-wtfish-chip gel-aero-white' },
            { open: '++FG0(', close: '++', className: 'gel-wtfish-chip gel-aero-fog' },
            { open: '++SL0(', close: '++', className: 'gel-wtfish-chip gel-aero-slate' },
            { open: '++BK0(', close: '++', className: 'gel-wtfish-chip gel-aero-black' },
            { open: '++R+(', close: '++', className: 'gel-wtmenu-chip gel-aero-red' },
            { open: '++O+(', close: '++', className: 'gel-wtmenu-chip gel-aero-orange' },
            { open: '++GL+(', close: '++', className: 'gel-wtmenu-chip gel-aero-gold' },
            { open: '++Y+(', close: '++', className: 'gel-wtmenu-chip gel-aero-yellow' },
            { open: '++L+(', close: '++', className: 'gel-wtmenu-chip gel-aero-lime' },
            { open: '++G+(', close: '++', className: 'gel-wtmenu-chip gel-aero-green' },
            { open: '++TU+(', close: '++', className: 'gel-wtmenu-chip gel-aero-turquoise' },
            { open: '++T+(', close: '++', className: 'gel-wtmenu-chip gel-aero-teal' },
            { open: '++C+(', close: '++', className: 'gel-wtmenu-chip gel-aero-cyan' },
            { open: '++B+(', close: '++', className: 'gel-wtmenu-chip gel-aero-blue' },
            { open: '++PR+(', close: '++', className: 'gel-wtmenu-chip gel-aero-purple' },
            { open: '++PK+(', close: '++', className: 'gel-wtmenu-chip gel-aero-pink' },
            { open: '++W+(', close: '++', className: 'gel-wtmenu-chip gel-aero-white' },
            { open: '++FG+(', close: '++', className: 'gel-wtmenu-chip gel-aero-fog' },
            { open: '++SL+(', close: '++', className: 'gel-wtmenu-chip gel-aero-slate' },
            { open: '++BK+(', close: '++', className: 'gel-wtmenu-chip gel-aero-black' },
            { open: '++R$(', close: '++', className: 'gel-wtfilm-chip gel-aero-red' },
            { open: '++O$(', close: '++', className: 'gel-wtfilm-chip gel-aero-orange' },
            { open: '++GL$(', close: '++', className: 'gel-wtfilm-chip gel-aero-gold' },
            { open: '++Y$(', close: '++', className: 'gel-wtfilm-chip gel-aero-yellow' },
            { open: '++L$(', close: '++', className: 'gel-wtfilm-chip gel-aero-lime' },
            { open: '++G$(', close: '++', className: 'gel-wtfilm-chip gel-aero-green' },
            { open: '++TU$(', close: '++', className: 'gel-wtfilm-chip gel-aero-turquoise' },
            { open: '++T$(', close: '++', className: 'gel-wtfilm-chip gel-aero-teal' },
            { open: '++C$(', close: '++', className: 'gel-wtfilm-chip gel-aero-cyan' },
            { open: '++B$(', close: '++', className: 'gel-wtfilm-chip gel-aero-blue' },
            { open: '++PR$(', close: '++', className: 'gel-wtfilm-chip gel-aero-purple' },
            { open: '++PK$(', close: '++', className: 'gel-wtfilm-chip gel-aero-pink' },
            { open: '++W$(', close: '++', className: 'gel-wtfilm-chip gel-aero-white' },
            { open: '++FG$(', close: '++', className: 'gel-wtfilm-chip gel-aero-fog' },
            { open: '++SL$(', close: '++', className: 'gel-wtfilm-chip gel-aero-slate' },
            { open: '++BK$(', close: '++', className: 'gel-wtfilm-chip gel-aero-black' },
            { open: '++R@(', close: '++', className: 'gel-wtcloud-chip gel-aero-red' },
            { open: '++O@(', close: '++', className: 'gel-wtcloud-chip gel-aero-orange' },
            { open: '++GL@(', close: '++', className: 'gel-wtcloud-chip gel-aero-gold' },
            { open: '++Y@(', close: '++', className: 'gel-wtcloud-chip gel-aero-yellow' },
            { open: '++L@(', close: '++', className: 'gel-wtcloud-chip gel-aero-lime' },
            { open: '++G@(', close: '++', className: 'gel-wtcloud-chip gel-aero-green' },
            { open: '++TU@(', close: '++', className: 'gel-wtcloud-chip gel-aero-turquoise' },
            { open: '++T@(', close: '++', className: 'gel-wtcloud-chip gel-aero-teal' },
            { open: '++C@(', close: '++', className: 'gel-wtcloud-chip gel-aero-cyan' },
            { open: '++B@(', close: '++', className: 'gel-wtcloud-chip gel-aero-blue' },
            { open: '++PR@(', close: '++', className: 'gel-wtcloud-chip gel-aero-purple' },
            { open: '++PK@(', close: '++', className: 'gel-wtcloud-chip gel-aero-pink' },
            { open: '++W@(', close: '++', className: 'gel-wtcloud-chip gel-aero-white' },
            { open: '++FG@(', close: '++', className: 'gel-wtcloud-chip gel-aero-fog' },
            { open: '++SL@(', close: '++', className: 'gel-wtcloud-chip gel-aero-slate' },
            { open: '++BK@(', close: '++', className: 'gel-wtcloud-chip gel-aero-black' },
            { open: '++R_(', close: '++', className: 'gel-wtbeam-chip gel-aero-red' },
            { open: '++O_(', close: '++', className: 'gel-wtbeam-chip gel-aero-orange' },
            { open: '++GL_(', close: '++', className: 'gel-wtbeam-chip gel-aero-gold' },
            { open: '++Y_(', close: '++', className: 'gel-wtbeam-chip gel-aero-yellow' },
            { open: '++L_(', close: '++', className: 'gel-wtbeam-chip gel-aero-lime' },
            { open: '++G_(', close: '++', className: 'gel-wtbeam-chip gel-aero-green' },
            { open: '++TU_(', close: '++', className: 'gel-wtbeam-chip gel-aero-turquoise' },
            { open: '++T_(', close: '++', className: 'gel-wtbeam-chip gel-aero-teal' },
            { open: '++C_(', close: '++', className: 'gel-wtbeam-chip gel-aero-cyan' },
            { open: '++B_(', close: '++', className: 'gel-wtbeam-chip gel-aero-blue' },
            { open: '++PR_(', close: '++', className: 'gel-wtbeam-chip gel-aero-purple' },
            { open: '++PK_(', close: '++', className: 'gel-wtbeam-chip gel-aero-pink' },
            { open: '++W_(', close: '++', className: 'gel-wtbeam-chip gel-aero-white' },
            { open: '++FG_(', close: '++', className: 'gel-wtbeam-chip gel-aero-fog' },
            { open: '++SL_(', close: '++', className: 'gel-wtbeam-chip gel-aero-slate' },
            { open: '++BK_(', close: '++', className: 'gel-wtbeam-chip gel-aero-black' },
            { open: '++R1(', close: '++', className: 'gel-wtterra-chip gel-aero-red' },
            { open: '++O1(', close: '++', className: 'gel-wtterra-chip gel-aero-orange' },
            { open: '++GL1(', close: '++', className: 'gel-wtterra-chip gel-aero-gold' },
            { open: '++Y1(', close: '++', className: 'gel-wtterra-chip gel-aero-yellow' },
            { open: '++L1(', close: '++', className: 'gel-wtterra-chip gel-aero-lime' },
            { open: '++G1(', close: '++', className: 'gel-wtterra-chip gel-aero-green' },
            { open: '++TU1(', close: '++', className: 'gel-wtterra-chip gel-aero-turquoise' },
            { open: '++T1(', close: '++', className: 'gel-wtterra-chip gel-aero-teal' },
            { open: '++C1(', close: '++', className: 'gel-wtterra-chip gel-aero-cyan' },
            { open: '++B1(', close: '++', className: 'gel-wtterra-chip gel-aero-blue' },
            { open: '++PR1(', close: '++', className: 'gel-wtterra-chip gel-aero-purple' },
            { open: '++PK1(', close: '++', className: 'gel-wtterra-chip gel-aero-pink' },
            { open: '++W1(', close: '++', className: 'gel-wtterra-chip gel-aero-white' },
            { open: '++FG1(', close: '++', className: 'gel-wtterra-chip gel-aero-fog' },
            { open: '++SL1(', close: '++', className: 'gel-wtterra-chip gel-aero-slate' },
            { open: '++BK1(', close: '++', className: 'gel-wtterra-chip gel-aero-black' },
            { open: '++R2(', close: '++', className: 'gel-wtbubble-chip gel-aero-red' },
            { open: '++O2(', close: '++', className: 'gel-wtbubble-chip gel-aero-orange' },
            { open: '++GL2(', close: '++', className: 'gel-wtbubble-chip gel-aero-gold' },
            { open: '++Y2(', close: '++', className: 'gel-wtbubble-chip gel-aero-yellow' },
            { open: '++L2(', close: '++', className: 'gel-wtbubble-chip gel-aero-lime' },
            { open: '++G2(', close: '++', className: 'gel-wtbubble-chip gel-aero-green' },
            { open: '++TU2(', close: '++', className: 'gel-wtbubble-chip gel-aero-turquoise' },
            { open: '++T2(', close: '++', className: 'gel-wtbubble-chip gel-aero-teal' },
            { open: '++C2(', close: '++', className: 'gel-wtbubble-chip gel-aero-cyan' },
            { open: '++B2(', close: '++', className: 'gel-wtbubble-chip gel-aero-blue' },
            { open: '++PR2(', close: '++', className: 'gel-wtbubble-chip gel-aero-purple' },
            { open: '++PK2(', close: '++', className: 'gel-wtbubble-chip gel-aero-pink' },
            { open: '++W2(', close: '++', className: 'gel-wtbubble-chip gel-aero-white' },
            { open: '++FG2(', close: '++', className: 'gel-wtbubble-chip gel-aero-fog' },
            { open: '++SL2(', close: '++', className: 'gel-wtbubble-chip gel-aero-slate' },
            { open: '++BK2(', close: '++', className: 'gel-wtbubble-chip gel-aero-black' },
            { open: '++R3(', close: '++', className: 'gel-wtpad-chip gel-aero-red' },
            { open: '++O3(', close: '++', className: 'gel-wtpad-chip gel-aero-orange' },
            { open: '++GL3(', close: '++', className: 'gel-wtpad-chip gel-aero-gold' },
            { open: '++Y3(', close: '++', className: 'gel-wtpad-chip gel-aero-yellow' },
            { open: '++L3(', close: '++', className: 'gel-wtpad-chip gel-aero-lime' },
            { open: '++G3(', close: '++', className: 'gel-wtpad-chip gel-aero-green' },
            { open: '++TU3(', close: '++', className: 'gel-wtpad-chip gel-aero-turquoise' },
            { open: '++T3(', close: '++', className: 'gel-wtpad-chip gel-aero-teal' },
            { open: '++C3(', close: '++', className: 'gel-wtpad-chip gel-aero-cyan' },
            { open: '++B3(', close: '++', className: 'gel-wtpad-chip gel-aero-blue' },
            { open: '++PR3(', close: '++', className: 'gel-wtpad-chip gel-aero-purple' },
            { open: '++PK3(', close: '++', className: 'gel-wtpad-chip gel-aero-pink' },
            { open: '++W3(', close: '++', className: 'gel-wtpad-chip gel-aero-white' },
            { open: '++FG3(', close: '++', className: 'gel-wtpad-chip gel-aero-fog' },
            { open: '++SL3(', close: '++', className: 'gel-wtpad-chip gel-aero-slate' },
            { open: '++BK3(', close: '++', className: 'gel-wtpad-chip gel-aero-black' },
            { open: '++R4(', close: '++', className: 'gel-wtfolder-chip gel-aero-red' },
            { open: '++O4(', close: '++', className: 'gel-wtfolder-chip gel-aero-orange' },
            { open: '++GL4(', close: '++', className: 'gel-wtfolder-chip gel-aero-gold' },
            { open: '++Y4(', close: '++', className: 'gel-wtfolder-chip gel-aero-yellow' },
            { open: '++L4(', close: '++', className: 'gel-wtfolder-chip gel-aero-lime' },
            { open: '++G4(', close: '++', className: 'gel-wtfolder-chip gel-aero-green' },
            { open: '++TU4(', close: '++', className: 'gel-wtfolder-chip gel-aero-turquoise' },
            { open: '++T4(', close: '++', className: 'gel-wtfolder-chip gel-aero-teal' },
            { open: '++C4(', close: '++', className: 'gel-wtfolder-chip gel-aero-cyan' },
            { open: '++B4(', close: '++', className: 'gel-wtfolder-chip gel-aero-blue' },
            { open: '++PR4(', close: '++', className: 'gel-wtfolder-chip gel-aero-purple' },
            { open: '++PK4(', close: '++', className: 'gel-wtfolder-chip gel-aero-pink' },
            { open: '++W4(', close: '++', className: 'gel-wtfolder-chip gel-aero-white' },
            { open: '++FG4(', close: '++', className: 'gel-wtfolder-chip gel-aero-fog' },
            { open: '++SL4(', close: '++', className: 'gel-wtfolder-chip gel-aero-slate' },
            { open: '++BK4(', close: '++', className: 'gel-wtfolder-chip gel-aero-black' },
            { open: '++R+)', close: '++', className: 'gel-mqcloud-chip gel-aero-red' },
            { open: '++O+)', close: '++', className: 'gel-mqcloud-chip gel-aero-orange' },
            { open: '++GL+)', close: '++', className: 'gel-mqcloud-chip gel-aero-gold' },
            { open: '++Y+)', close: '++', className: 'gel-mqcloud-chip gel-aero-yellow' },
            { open: '++L+)', close: '++', className: 'gel-mqcloud-chip gel-aero-lime' },
            { open: '++G+)', close: '++', className: 'gel-mqcloud-chip gel-aero-green' },
            { open: '++TU+)', close: '++', className: 'gel-mqcloud-chip gel-aero-turquoise' },
            { open: '++T+)', close: '++', className: 'gel-mqcloud-chip gel-aero-teal' },
            { open: '++C+)', close: '++', className: 'gel-mqcloud-chip gel-aero-cyan' },
            { open: '++B+)', close: '++', className: 'gel-mqcloud-chip gel-aero-blue' },
            { open: '++PR+)', close: '++', className: 'gel-mqcloud-chip gel-aero-purple' },
            { open: '++PK+)', close: '++', className: 'gel-mqcloud-chip gel-aero-pink' },
            { open: '++W+)', close: '++', className: 'gel-mqcloud-chip gel-aero-white' },
            { open: '++FG+)', close: '++', className: 'gel-mqcloud-chip gel-aero-fog' },
            { open: '++SL+)', close: '++', className: 'gel-mqcloud-chip gel-aero-slate' },
            { open: '++BK+)', close: '++', className: 'gel-mqcloud-chip gel-aero-black' },
            { open: '++R$)', close: '++', className: 'gel-mqscroll-chip gel-aero-red' },
            { open: '++O$)', close: '++', className: 'gel-mqscroll-chip gel-aero-orange' },
            { open: '++GL$)', close: '++', className: 'gel-mqscroll-chip gel-aero-gold' },
            { open: '++Y$)', close: '++', className: 'gel-mqscroll-chip gel-aero-yellow' },
            { open: '++L$)', close: '++', className: 'gel-mqscroll-chip gel-aero-lime' },
            { open: '++G$)', close: '++', className: 'gel-mqscroll-chip gel-aero-green' },
            { open: '++TU$)', close: '++', className: 'gel-mqscroll-chip gel-aero-turquoise' },
            { open: '++T$)', close: '++', className: 'gel-mqscroll-chip gel-aero-teal' },
            { open: '++C$)', close: '++', className: 'gel-mqscroll-chip gel-aero-cyan' },
            { open: '++B$)', close: '++', className: 'gel-mqscroll-chip gel-aero-blue' },
            { open: '++PR$)', close: '++', className: 'gel-mqscroll-chip gel-aero-purple' },
            { open: '++PK$)', close: '++', className: 'gel-mqscroll-chip gel-aero-pink' },
            { open: '++W$)', close: '++', className: 'gel-mqscroll-chip gel-aero-white' },
            { open: '++FG$)', close: '++', className: 'gel-mqscroll-chip gel-aero-fog' },
            { open: '++SL$)', close: '++', className: 'gel-mqscroll-chip gel-aero-slate' },
            { open: '++BK$)', close: '++', className: 'gel-mqscroll-chip gel-aero-black' },
            { open: '++R@)', close: '++', className: 'gel-mqcut-chip gel-aero-red' },
            { open: '++O@)', close: '++', className: 'gel-mqcut-chip gel-aero-orange' },
            { open: '++GL@)', close: '++', className: 'gel-mqcut-chip gel-aero-gold' },
            { open: '++Y@)', close: '++', className: 'gel-mqcut-chip gel-aero-yellow' },
            { open: '++L@)', close: '++', className: 'gel-mqcut-chip gel-aero-lime' },
            { open: '++G@)', close: '++', className: 'gel-mqcut-chip gel-aero-green' },
            { open: '++TU@)', close: '++', className: 'gel-mqcut-chip gel-aero-turquoise' },
            { open: '++T@)', close: '++', className: 'gel-mqcut-chip gel-aero-teal' },
            { open: '++C@)', close: '++', className: 'gel-mqcut-chip gel-aero-cyan' },
            { open: '++B@)', close: '++', className: 'gel-mqcut-chip gel-aero-blue' },
            { open: '++PR@)', close: '++', className: 'gel-mqcut-chip gel-aero-purple' },
            { open: '++PK@)', close: '++', className: 'gel-mqcut-chip gel-aero-pink' },
            { open: '++W@)', close: '++', className: 'gel-mqcut-chip gel-aero-white' },
            { open: '++FG@)', close: '++', className: 'gel-mqcut-chip gel-aero-fog' },
            { open: '++SL@)', close: '++', className: 'gel-mqcut-chip gel-aero-slate' },
            { open: '++BK@)', close: '++', className: 'gel-mqcut-chip gel-aero-black' },
            { open: '++R_)', close: '++', className: 'gel-mqbrick-chip gel-aero-red' },
            { open: '++O_)', close: '++', className: 'gel-mqbrick-chip gel-aero-orange' },
            { open: '++GL_)', close: '++', className: 'gel-mqbrick-chip gel-aero-gold' },
            { open: '++Y_)', close: '++', className: 'gel-mqbrick-chip gel-aero-yellow' },
            { open: '++L_)', close: '++', className: 'gel-mqbrick-chip gel-aero-lime' },
            { open: '++G_)', close: '++', className: 'gel-mqbrick-chip gel-aero-green' },
            { open: '++TU_)', close: '++', className: 'gel-mqbrick-chip gel-aero-turquoise' },
            { open: '++T_)', close: '++', className: 'gel-mqbrick-chip gel-aero-teal' },
            { open: '++C_)', close: '++', className: 'gel-mqbrick-chip gel-aero-cyan' },
            { open: '++B_)', close: '++', className: 'gel-mqbrick-chip gel-aero-blue' },
            { open: '++PR_)', close: '++', className: 'gel-mqbrick-chip gel-aero-purple' },
            { open: '++PK_)', close: '++', className: 'gel-mqbrick-chip gel-aero-pink' },
            { open: '++W_)', close: '++', className: 'gel-mqbrick-chip gel-aero-white' },
            { open: '++FG_)', close: '++', className: 'gel-mqbrick-chip gel-aero-fog' },
            { open: '++SL_)', close: '++', className: 'gel-mqbrick-chip gel-aero-slate' },
            { open: '++BK_)', close: '++', className: 'gel-mqbrick-chip gel-aero-black' },
            { open: '++R1)', close: '++', className: 'gel-mqslant-chip gel-aero-red' },
            { open: '++O1)', close: '++', className: 'gel-mqslant-chip gel-aero-orange' },
            { open: '++GL1)', close: '++', className: 'gel-mqslant-chip gel-aero-gold' },
            { open: '++Y1)', close: '++', className: 'gel-mqslant-chip gel-aero-yellow' },
            { open: '++L1)', close: '++', className: 'gel-mqslant-chip gel-aero-lime' },
            { open: '++G1)', close: '++', className: 'gel-mqslant-chip gel-aero-green' },
            { open: '++TU1)', close: '++', className: 'gel-mqslant-chip gel-aero-turquoise' },
            { open: '++T1)', close: '++', className: 'gel-mqslant-chip gel-aero-teal' },
            { open: '++C1)', close: '++', className: 'gel-mqslant-chip gel-aero-cyan' },
            { open: '++B1)', close: '++', className: 'gel-mqslant-chip gel-aero-blue' },
            { open: '++PR1)', close: '++', className: 'gel-mqslant-chip gel-aero-purple' },
            { open: '++PK1)', close: '++', className: 'gel-mqslant-chip gel-aero-pink' },
            { open: '++W1)', close: '++', className: 'gel-mqslant-chip gel-aero-white' },
            { open: '++FG1)', close: '++', className: 'gel-mqslant-chip gel-aero-fog' },
            { open: '++SL1)', close: '++', className: 'gel-mqslant-chip gel-aero-slate' },
            { open: '++BK1)', close: '++', className: 'gel-mqslant-chip gel-aero-black' },
            { open: '++R2)', close: '++', className: 'gel-mqband-chip gel-aero-red' },
            { open: '++O2)', close: '++', className: 'gel-mqband-chip gel-aero-orange' },
            { open: '++GL2)', close: '++', className: 'gel-mqband-chip gel-aero-gold' },
            { open: '++Y2)', close: '++', className: 'gel-mqband-chip gel-aero-yellow' },
            { open: '++L2)', close: '++', className: 'gel-mqband-chip gel-aero-lime' },
            { open: '++G2)', close: '++', className: 'gel-mqband-chip gel-aero-green' },
            { open: '++TU2)', close: '++', className: 'gel-mqband-chip gel-aero-turquoise' },
            { open: '++T2)', close: '++', className: 'gel-mqband-chip gel-aero-teal' },
            { open: '++C2)', close: '++', className: 'gel-mqband-chip gel-aero-cyan' },
            { open: '++B2)', close: '++', className: 'gel-mqband-chip gel-aero-blue' },
            { open: '++PR2)', close: '++', className: 'gel-mqband-chip gel-aero-purple' },
            { open: '++PK2)', close: '++', className: 'gel-mqband-chip gel-aero-pink' },
            { open: '++W2)', close: '++', className: 'gel-mqband-chip gel-aero-white' },
            { open: '++FG2)', close: '++', className: 'gel-mqband-chip gel-aero-fog' },
            { open: '++SL2)', close: '++', className: 'gel-mqband-chip gel-aero-slate' },
            { open: '++BK2)', close: '++', className: 'gel-mqband-chip gel-aero-black' },
            { open: '++R3)', close: '++', className: 'gel-mqglint-chip gel-aero-red' },
            { open: '++O3)', close: '++', className: 'gel-mqglint-chip gel-aero-orange' },
            { open: '++GL3)', close: '++', className: 'gel-mqglint-chip gel-aero-gold' },
            { open: '++Y3)', close: '++', className: 'gel-mqglint-chip gel-aero-yellow' },
            { open: '++L3)', close: '++', className: 'gel-mqglint-chip gel-aero-lime' },
            { open: '++G3)', close: '++', className: 'gel-mqglint-chip gel-aero-green' },
            { open: '++TU3)', close: '++', className: 'gel-mqglint-chip gel-aero-turquoise' },
            { open: '++T3)', close: '++', className: 'gel-mqglint-chip gel-aero-teal' },
            { open: '++C3)', close: '++', className: 'gel-mqglint-chip gel-aero-cyan' },
            { open: '++B3)', close: '++', className: 'gel-mqglint-chip gel-aero-blue' },
            { open: '++PR3)', close: '++', className: 'gel-mqglint-chip gel-aero-purple' },
            { open: '++PK3)', close: '++', className: 'gel-mqglint-chip gel-aero-pink' },
            { open: '++W3)', close: '++', className: 'gel-mqglint-chip gel-aero-white' },
            { open: '++FG3)', close: '++', className: 'gel-mqglint-chip gel-aero-fog' },
            { open: '++SL3)', close: '++', className: 'gel-mqglint-chip gel-aero-slate' },
            { open: '++BK3)', close: '++', className: 'gel-mqglint-chip gel-aero-black' },
            { open: '++R4)', close: '++', className: 'gel-mqfoam-chip gel-aero-red' },
            { open: '++O4)', close: '++', className: 'gel-mqfoam-chip gel-aero-orange' },
            { open: '++GL4)', close: '++', className: 'gel-mqfoam-chip gel-aero-gold' },
            { open: '++Y4)', close: '++', className: 'gel-mqfoam-chip gel-aero-yellow' },
            { open: '++L4)', close: '++', className: 'gel-mqfoam-chip gel-aero-lime' },
            { open: '++G4)', close: '++', className: 'gel-mqfoam-chip gel-aero-green' },
            { open: '++TU4)', close: '++', className: 'gel-mqfoam-chip gel-aero-turquoise' },
            { open: '++T4)', close: '++', className: 'gel-mqfoam-chip gel-aero-teal' },
            { open: '++C4)', close: '++', className: 'gel-mqfoam-chip gel-aero-cyan' },
            { open: '++B4)', close: '++', className: 'gel-mqfoam-chip gel-aero-blue' },
            { open: '++PR4)', close: '++', className: 'gel-mqfoam-chip gel-aero-purple' },
            { open: '++PK4)', close: '++', className: 'gel-mqfoam-chip gel-aero-pink' },
            { open: '++W4)', close: '++', className: 'gel-mqfoam-chip gel-aero-white' },
            { open: '++FG4)', close: '++', className: 'gel-mqfoam-chip gel-aero-fog' },
            { open: '++SL4)', close: '++', className: 'gel-mqfoam-chip gel-aero-slate' },
            { open: '++BK4)', close: '++', className: 'gel-mqfoam-chip gel-aero-black' },
            { open: '++R5)', close: '++', className: 'gel-mqnote-chip gel-aero-red' },
            { open: '++O5)', close: '++', className: 'gel-mqnote-chip gel-aero-orange' },
            { open: '++GL5)', close: '++', className: 'gel-mqnote-chip gel-aero-gold' },
            { open: '++Y5)', close: '++', className: 'gel-mqnote-chip gel-aero-yellow' },
            { open: '++L5)', close: '++', className: 'gel-mqnote-chip gel-aero-lime' },
            { open: '++G5)', close: '++', className: 'gel-mqnote-chip gel-aero-green' },
            { open: '++TU5)', close: '++', className: 'gel-mqnote-chip gel-aero-turquoise' },
            { open: '++T5)', close: '++', className: 'gel-mqnote-chip gel-aero-teal' },
            { open: '++C5)', close: '++', className: 'gel-mqnote-chip gel-aero-cyan' },
            { open: '++B5)', close: '++', className: 'gel-mqnote-chip gel-aero-blue' },
            { open: '++PR5)', close: '++', className: 'gel-mqnote-chip gel-aero-purple' },
            { open: '++PK5)', close: '++', className: 'gel-mqnote-chip gel-aero-pink' },
            { open: '++W5)', close: '++', className: 'gel-mqnote-chip gel-aero-white' },
            { open: '++FG5)', close: '++', className: 'gel-mqnote-chip gel-aero-fog' },
            { open: '++SL5)', close: '++', className: 'gel-mqnote-chip gel-aero-slate' },
            { open: '++BK5)', close: '++', className: 'gel-mqnote-chip gel-aero-black' },
            { open: '++R6)', close: '++', className: 'gel-mqpunch-chip gel-aero-red' },
            { open: '++O6)', close: '++', className: 'gel-mqpunch-chip gel-aero-orange' },
            { open: '++GL6)', close: '++', className: 'gel-mqpunch-chip gel-aero-gold' },
            { open: '++Y6)', close: '++', className: 'gel-mqpunch-chip gel-aero-yellow' },
            { open: '++L6)', close: '++', className: 'gel-mqpunch-chip gel-aero-lime' },
            { open: '++G6)', close: '++', className: 'gel-mqpunch-chip gel-aero-green' },
            { open: '++TU6)', close: '++', className: 'gel-mqpunch-chip gel-aero-turquoise' },
            { open: '++T6)', close: '++', className: 'gel-mqpunch-chip gel-aero-teal' },
            { open: '++C6)', close: '++', className: 'gel-mqpunch-chip gel-aero-cyan' },
            { open: '++B6)', close: '++', className: 'gel-mqpunch-chip gel-aero-blue' },
            { open: '++PR6)', close: '++', className: 'gel-mqpunch-chip gel-aero-purple' },
            { open: '++PK6)', close: '++', className: 'gel-mqpunch-chip gel-aero-pink' },
            { open: '++W6)', close: '++', className: 'gel-mqpunch-chip gel-aero-white' },
            { open: '++FG6)', close: '++', className: 'gel-mqpunch-chip gel-aero-fog' },
            { open: '++SL6)', close: '++', className: 'gel-mqpunch-chip gel-aero-slate' },
            { open: '++BK6)', close: '++', className: 'gel-mqpunch-chip gel-aero-black' },
            { open: '++R7)', close: '++', className: 'gel-mqcheck-chip gel-aero-red' },
            { open: '++O7)', close: '++', className: 'gel-mqcheck-chip gel-aero-orange' },
            { open: '++GL7)', close: '++', className: 'gel-mqcheck-chip gel-aero-gold' },
            { open: '++Y7)', close: '++', className: 'gel-mqcheck-chip gel-aero-yellow' },
            { open: '++L7)', close: '++', className: 'gel-mqcheck-chip gel-aero-lime' },
            { open: '++G7)', close: '++', className: 'gel-mqcheck-chip gel-aero-green' },
            { open: '++TU7)', close: '++', className: 'gel-mqcheck-chip gel-aero-turquoise' },
            { open: '++T7)', close: '++', className: 'gel-mqcheck-chip gel-aero-teal' },
            { open: '++C7)', close: '++', className: 'gel-mqcheck-chip gel-aero-cyan' },
            { open: '++B7)', close: '++', className: 'gel-mqcheck-chip gel-aero-blue' },
            { open: '++PR7)', close: '++', className: 'gel-mqcheck-chip gel-aero-purple' },
            { open: '++PK7)', close: '++', className: 'gel-mqcheck-chip gel-aero-pink' },
            { open: '++W7)', close: '++', className: 'gel-mqcheck-chip gel-aero-white' },
            { open: '++FG7)', close: '++', className: 'gel-mqcheck-chip gel-aero-fog' },
            { open: '++SL7)', close: '++', className: 'gel-mqcheck-chip gel-aero-slate' },
            { open: '++BK7)', close: '++', className: 'gel-mqcheck-chip gel-aero-black' },
            { open: '++R8)', close: '++', className: 'gel-mqscan-chip gel-aero-red' },
            { open: '++O8)', close: '++', className: 'gel-mqscan-chip gel-aero-orange' },
            { open: '++GL8)', close: '++', className: 'gel-mqscan-chip gel-aero-gold' },
            { open: '++Y8)', close: '++', className: 'gel-mqscan-chip gel-aero-yellow' },
            { open: '++L8)', close: '++', className: 'gel-mqscan-chip gel-aero-lime' },
            { open: '++G8)', close: '++', className: 'gel-mqscan-chip gel-aero-green' },
            { open: '++TU8)', close: '++', className: 'gel-mqscan-chip gel-aero-turquoise' },
            { open: '++T8)', close: '++', className: 'gel-mqscan-chip gel-aero-teal' },
            { open: '++C8)', close: '++', className: 'gel-mqscan-chip gel-aero-cyan' },
            { open: '++B8)', close: '++', className: 'gel-mqscan-chip gel-aero-blue' },
            { open: '++PR8)', close: '++', className: 'gel-mqscan-chip gel-aero-purple' },
            { open: '++PK8)', close: '++', className: 'gel-mqscan-chip gel-aero-pink' },
            { open: '++W8)', close: '++', className: 'gel-mqscan-chip gel-aero-white' },
            { open: '++FG8)', close: '++', className: 'gel-mqscan-chip gel-aero-fog' },
            { open: '++SL8)', close: '++', className: 'gel-mqscan-chip gel-aero-slate' },
            { open: '++BK8)', close: '++', className: 'gel-mqscan-chip gel-aero-black' },
            { open: '++R9)', close: '++', className: 'gel-mqroller-chip gel-aero-red' },
            { open: '++O9)', close: '++', className: 'gel-mqroller-chip gel-aero-orange' },
            { open: '++GL9)', close: '++', className: 'gel-mqroller-chip gel-aero-gold' },
            { open: '++Y9)', close: '++', className: 'gel-mqroller-chip gel-aero-yellow' },
            { open: '++L9)', close: '++', className: 'gel-mqroller-chip gel-aero-lime' },
            { open: '++G9)', close: '++', className: 'gel-mqroller-chip gel-aero-green' },
            { open: '++TU9)', close: '++', className: 'gel-mqroller-chip gel-aero-turquoise' },
            { open: '++T9)', close: '++', className: 'gel-mqroller-chip gel-aero-teal' },
            { open: '++C9)', close: '++', className: 'gel-mqroller-chip gel-aero-cyan' },
            { open: '++B9)', close: '++', className: 'gel-mqroller-chip gel-aero-blue' },
            { open: '++PR9)', close: '++', className: 'gel-mqroller-chip gel-aero-purple' },
            { open: '++PK9)', close: '++', className: 'gel-mqroller-chip gel-aero-pink' },
            { open: '++W9)', close: '++', className: 'gel-mqroller-chip gel-aero-white' },
            { open: '++FG9)', close: '++', className: 'gel-mqroller-chip gel-aero-fog' },
            { open: '++SL9)', close: '++', className: 'gel-mqroller-chip gel-aero-slate' },
            { open: '++BK9)', close: '++', className: 'gel-mqroller-chip gel-aero-black' },
            { open: '++R0)', close: '++', className: 'gel-mqtide-chip gel-aero-red' },
            { open: '++O0)', close: '++', className: 'gel-mqtide-chip gel-aero-orange' },
            { open: '++GL0)', close: '++', className: 'gel-mqtide-chip gel-aero-gold' },
            { open: '++Y0)', close: '++', className: 'gel-mqtide-chip gel-aero-yellow' },
            { open: '++L0)', close: '++', className: 'gel-mqtide-chip gel-aero-lime' },
            { open: '++G0)', close: '++', className: 'gel-mqtide-chip gel-aero-green' },
            { open: '++TU0)', close: '++', className: 'gel-mqtide-chip gel-aero-turquoise' },
            { open: '++T0)', close: '++', className: 'gel-mqtide-chip gel-aero-teal' },
            { open: '++C0)', close: '++', className: 'gel-mqtide-chip gel-aero-cyan' },
            { open: '++B0)', close: '++', className: 'gel-mqtide-chip gel-aero-blue' },
            { open: '++PR0)', close: '++', className: 'gel-mqtide-chip gel-aero-purple' },
            { open: '++PK0)', close: '++', className: 'gel-mqtide-chip gel-aero-pink' },
            { open: '++W0)', close: '++', className: 'gel-mqtide-chip gel-aero-white' },
            { open: '++FG0)', close: '++', className: 'gel-mqtide-chip gel-aero-fog' },
            { open: '++SL0)', close: '++', className: 'gel-mqtide-chip gel-aero-slate' },
            { open: '++BK0)', close: '++', className: 'gel-mqtide-chip gel-aero-black' },
            { open: '++R8}', close: '++', className: 'gel-mqcurl-chip gel-aero-red' },
            { open: '++O8}', close: '++', className: 'gel-mqcurl-chip gel-aero-orange' },
            { open: '++GL8}', close: '++', className: 'gel-mqcurl-chip gel-aero-gold' },
            { open: '++Y8}', close: '++', className: 'gel-mqcurl-chip gel-aero-yellow' },
            { open: '++L8}', close: '++', className: 'gel-mqcurl-chip gel-aero-lime' },
            { open: '++G8}', close: '++', className: 'gel-mqcurl-chip gel-aero-green' },
            { open: '++TU8}', close: '++', className: 'gel-mqcurl-chip gel-aero-turquoise' },
            { open: '++T8}', close: '++', className: 'gel-mqcurl-chip gel-aero-teal' },
            { open: '++C8}', close: '++', className: 'gel-mqcurl-chip gel-aero-cyan' },
            { open: '++B8}', close: '++', className: 'gel-mqcurl-chip gel-aero-blue' },
            { open: '++PR8}', close: '++', className: 'gel-mqcurl-chip gel-aero-purple' },
            { open: '++PK8}', close: '++', className: 'gel-mqcurl-chip gel-aero-pink' },
            { open: '++W8}', close: '++', className: 'gel-mqcurl-chip gel-aero-white' },
            { open: '++FG8}', close: '++', className: 'gel-mqcurl-chip gel-aero-fog' },
            { open: '++SL8}', close: '++', className: 'gel-mqcurl-chip gel-aero-slate' },
            { open: '++BK8}', close: '++', className: 'gel-mqcurl-chip gel-aero-black' },
            { open: '++R9}', close: '++', className: 'gel-mqseal-chip gel-aero-red' },
            { open: '++O9}', close: '++', className: 'gel-mqseal-chip gel-aero-orange' },
            { open: '++GL9}', close: '++', className: 'gel-mqseal-chip gel-aero-gold' },
            { open: '++Y9}', close: '++', className: 'gel-mqseal-chip gel-aero-yellow' },
            { open: '++L9}', close: '++', className: 'gel-mqseal-chip gel-aero-lime' },
            { open: '++G9}', close: '++', className: 'gel-mqseal-chip gel-aero-green' },
            { open: '++TU9}', close: '++', className: 'gel-mqseal-chip gel-aero-turquoise' },
            { open: '++T9}', close: '++', className: 'gel-mqseal-chip gel-aero-teal' },
            { open: '++C9}', close: '++', className: 'gel-mqseal-chip gel-aero-cyan' },
            { open: '++B9}', close: '++', className: 'gel-mqseal-chip gel-aero-blue' },
            { open: '++PR9}', close: '++', className: 'gel-mqseal-chip gel-aero-purple' },
            { open: '++PK9}', close: '++', className: 'gel-mqseal-chip gel-aero-pink' },
            { open: '++W9}', close: '++', className: 'gel-mqseal-chip gel-aero-white' },
            { open: '++FG9}', close: '++', className: 'gel-mqseal-chip gel-aero-fog' },
            { open: '++SL9}', close: '++', className: 'gel-mqseal-chip gel-aero-slate' },
            { open: '++BK9}', close: '++', className: 'gel-mqseal-chip gel-aero-black' },
            { open: '++R0}', close: '++', className: 'gel-mqhalo-chip gel-aero-red' },
            { open: '++O0}', close: '++', className: 'gel-mqhalo-chip gel-aero-orange' },
            { open: '++GL0}', close: '++', className: 'gel-mqhalo-chip gel-aero-gold' },
            { open: '++Y0}', close: '++', className: 'gel-mqhalo-chip gel-aero-yellow' },
            { open: '++L0}', close: '++', className: 'gel-mqhalo-chip gel-aero-lime' },
            { open: '++G0}', close: '++', className: 'gel-mqhalo-chip gel-aero-green' },
            { open: '++TU0}', close: '++', className: 'gel-mqhalo-chip gel-aero-turquoise' },
            { open: '++T0}', close: '++', className: 'gel-mqhalo-chip gel-aero-teal' },
            { open: '++C0}', close: '++', className: 'gel-mqhalo-chip gel-aero-cyan' },
            { open: '++B0}', close: '++', className: 'gel-mqhalo-chip gel-aero-blue' },
            { open: '++PR0}', close: '++', className: 'gel-mqhalo-chip gel-aero-purple' },
            { open: '++PK0}', close: '++', className: 'gel-mqhalo-chip gel-aero-pink' },
            { open: '++W0}', close: '++', className: 'gel-mqhalo-chip gel-aero-white' },
            { open: '++FG0}', close: '++', className: 'gel-mqhalo-chip gel-aero-fog' },
            { open: '++SL0}', close: '++', className: 'gel-mqhalo-chip gel-aero-slate' },
            { open: '++BK0}', close: '++', className: 'gel-mqhalo-chip gel-aero-black' },
            { open: '++R8:', close: '++', className: 'gel-mqpebble-chip gel-aero-red' },
            { open: '++O8:', close: '++', className: 'gel-mqpebble-chip gel-aero-orange' },
            { open: '++GL8:', close: '++', className: 'gel-mqpebble-chip gel-aero-gold' },
            { open: '++Y8:', close: '++', className: 'gel-mqpebble-chip gel-aero-yellow' },
            { open: '++L8:', close: '++', className: 'gel-mqpebble-chip gel-aero-lime' },
            { open: '++G8:', close: '++', className: 'gel-mqpebble-chip gel-aero-green' },
            { open: '++TU8:', close: '++', className: 'gel-mqpebble-chip gel-aero-turquoise' },
            { open: '++T8:', close: '++', className: 'gel-mqpebble-chip gel-aero-teal' },
            { open: '++C8:', close: '++', className: 'gel-mqpebble-chip gel-aero-cyan' },
            { open: '++B8:', close: '++', className: 'gel-mqpebble-chip gel-aero-blue' },
            { open: '++PR8:', close: '++', className: 'gel-mqpebble-chip gel-aero-purple' },
            { open: '++PK8:', close: '++', className: 'gel-mqpebble-chip gel-aero-pink' },
            { open: '++W8:', close: '++', className: 'gel-mqpebble-chip gel-aero-white' },
            { open: '++FG8:', close: '++', className: 'gel-mqpebble-chip gel-aero-fog' },
            { open: '++SL8:', close: '++', className: 'gel-mqpebble-chip gel-aero-slate' },
            { open: '++BK8:', close: '++', className: 'gel-mqpebble-chip gel-aero-black' },
            { open: '++R9:', close: '++', className: 'gel-mqlaser-chip gel-aero-red' },
            { open: '++O9:', close: '++', className: 'gel-mqlaser-chip gel-aero-orange' },
            { open: '++GL9:', close: '++', className: 'gel-mqlaser-chip gel-aero-gold' },
            { open: '++Y9:', close: '++', className: 'gel-mqlaser-chip gel-aero-yellow' },
            { open: '++L9:', close: '++', className: 'gel-mqlaser-chip gel-aero-lime' },
            { open: '++G9:', close: '++', className: 'gel-mqlaser-chip gel-aero-green' },
            { open: '++TU9:', close: '++', className: 'gel-mqlaser-chip gel-aero-turquoise' },
            { open: '++T9:', close: '++', className: 'gel-mqlaser-chip gel-aero-teal' },
            { open: '++C9:', close: '++', className: 'gel-mqlaser-chip gel-aero-cyan' },
            { open: '++B9:', close: '++', className: 'gel-mqlaser-chip gel-aero-blue' },
            { open: '++PR9:', close: '++', className: 'gel-mqlaser-chip gel-aero-purple' },
            { open: '++PK9:', close: '++', className: 'gel-mqlaser-chip gel-aero-pink' },
            { open: '++W9:', close: '++', className: 'gel-mqlaser-chip gel-aero-white' },
            { open: '++FG9:', close: '++', className: 'gel-mqlaser-chip gel-aero-fog' },
            { open: '++SL9:', close: '++', className: 'gel-mqlaser-chip gel-aero-slate' },
            { open: '++BK9:', close: '++', className: 'gel-mqlaser-chip gel-aero-black' },
            { open: '++R0:', close: '++', className: 'gel-mqdusk-chip gel-aero-red' },
            { open: '++O0:', close: '++', className: 'gel-mqdusk-chip gel-aero-orange' },
            { open: '++GL0:', close: '++', className: 'gel-mqdusk-chip gel-aero-gold' },
            { open: '++Y0:', close: '++', className: 'gel-mqdusk-chip gel-aero-yellow' },
            { open: '++L0:', close: '++', className: 'gel-mqdusk-chip gel-aero-lime' },
            { open: '++G0:', close: '++', className: 'gel-mqdusk-chip gel-aero-green' },
            { open: '++TU0:', close: '++', className: 'gel-mqdusk-chip gel-aero-turquoise' },
            { open: '++T0:', close: '++', className: 'gel-mqdusk-chip gel-aero-teal' },
            { open: '++C0:', close: '++', className: 'gel-mqdusk-chip gel-aero-cyan' },
            { open: '++B0:', close: '++', className: 'gel-mqdusk-chip gel-aero-blue' },
            { open: '++PR0:', close: '++', className: 'gel-mqdusk-chip gel-aero-purple' },
            { open: '++PK0:', close: '++', className: 'gel-mqdusk-chip gel-aero-pink' },
            { open: '++W0:', close: '++', className: 'gel-mqdusk-chip gel-aero-white' },
            { open: '++FG0:', close: '++', className: 'gel-mqdusk-chip gel-aero-fog' },
            { open: '++SL0:', close: '++', className: 'gel-mqdusk-chip gel-aero-slate' },
            { open: '++BK0:', close: '++', className: 'gel-mqdusk-chip gel-aero-black' },
            { open: '++R=)', close: '++', className: 'gel-hvbar-chip gel-aero-red' },
            { open: '++O=)', close: '++', className: 'gel-hvbar-chip gel-aero-orange' },
            { open: '++GL=)', close: '++', className: 'gel-hvbar-chip gel-aero-gold' },
            { open: '++Y=)', close: '++', className: 'gel-hvbar-chip gel-aero-yellow' },
            { open: '++L=)', close: '++', className: 'gel-hvbar-chip gel-aero-lime' },
            { open: '++G=)', close: '++', className: 'gel-hvbar-chip gel-aero-green' },
            { open: '++TU=)', close: '++', className: 'gel-hvbar-chip gel-aero-turquoise' },
            { open: '++T=)', close: '++', className: 'gel-hvbar-chip gel-aero-teal' },
            { open: '++C=)', close: '++', className: 'gel-hvbar-chip gel-aero-cyan' },
            { open: '++B=)', close: '++', className: 'gel-hvbar-chip gel-aero-blue' },
            { open: '++PR=)', close: '++', className: 'gel-hvbar-chip gel-aero-purple' },
            { open: '++PK=)', close: '++', className: 'gel-hvbar-chip gel-aero-pink' },
            { open: '++W=)', close: '++', className: 'gel-hvbar-chip gel-aero-white' },
            { open: '++FG=)', close: '++', className: 'gel-hvbar-chip gel-aero-fog' },
            { open: '++SL=)', close: '++', className: 'gel-hvbar-chip gel-aero-slate' },
            { open: '++BK=)', close: '++', className: 'gel-hvbar-chip gel-aero-black' },
            { open: '++R~)', close: '++', className: 'gel-hvdome-chip gel-aero-red' },
            { open: '++O~)', close: '++', className: 'gel-hvdome-chip gel-aero-orange' },
            { open: '++GL~)', close: '++', className: 'gel-hvdome-chip gel-aero-gold' },
            { open: '++Y~)', close: '++', className: 'gel-hvdome-chip gel-aero-yellow' },
            { open: '++L~)', close: '++', className: 'gel-hvdome-chip gel-aero-lime' },
            { open: '++G~)', close: '++', className: 'gel-hvdome-chip gel-aero-green' },
            { open: '++TU~)', close: '++', className: 'gel-hvdome-chip gel-aero-turquoise' },
            { open: '++T~)', close: '++', className: 'gel-hvdome-chip gel-aero-teal' },
            { open: '++C~)', close: '++', className: 'gel-hvdome-chip gel-aero-cyan' },
            { open: '++B~)', close: '++', className: 'gel-hvdome-chip gel-aero-blue' },
            { open: '++PR~)', close: '++', className: 'gel-hvdome-chip gel-aero-purple' },
            { open: '++PK~)', close: '++', className: 'gel-hvdome-chip gel-aero-pink' },
            { open: '++W~)', close: '++', className: 'gel-hvdome-chip gel-aero-white' },
            { open: '++FG~)', close: '++', className: 'gel-hvdome-chip gel-aero-fog' },
            { open: '++SL~)', close: '++', className: 'gel-hvdome-chip gel-aero-slate' },
            { open: '++BK~)', close: '++', className: 'gel-hvdome-chip gel-aero-black' },
            { open: '++R^)', close: '++', className: 'gel-hvring-chip gel-aero-red' },
            { open: '++O^)', close: '++', className: 'gel-hvring-chip gel-aero-orange' },
            { open: '++GL^)', close: '++', className: 'gel-hvring-chip gel-aero-gold' },
            { open: '++Y^)', close: '++', className: 'gel-hvring-chip gel-aero-yellow' },
            { open: '++L^)', close: '++', className: 'gel-hvring-chip gel-aero-lime' },
            { open: '++G^)', close: '++', className: 'gel-hvring-chip gel-aero-green' },
            { open: '++TU^)', close: '++', className: 'gel-hvring-chip gel-aero-turquoise' },
            { open: '++T^)', close: '++', className: 'gel-hvring-chip gel-aero-teal' },
            { open: '++C^)', close: '++', className: 'gel-hvring-chip gel-aero-cyan' },
            { open: '++B^)', close: '++', className: 'gel-hvring-chip gel-aero-blue' },
            { open: '++PR^)', close: '++', className: 'gel-hvring-chip gel-aero-purple' },
            { open: '++PK^)', close: '++', className: 'gel-hvring-chip gel-aero-pink' },
            { open: '++W^)', close: '++', className: 'gel-hvring-chip gel-aero-white' },
            { open: '++FG^)', close: '++', className: 'gel-hvring-chip gel-aero-fog' },
            { open: '++SL^)', close: '++', className: 'gel-hvring-chip gel-aero-slate' },
            { open: '++BK^)', close: '++', className: 'gel-hvring-chip gel-aero-black' },
            { open: '++R!)', close: '++', className: 'gel-hvglint-chip gel-aero-red' },
            { open: '++O!)', close: '++', className: 'gel-hvglint-chip gel-aero-orange' },
            { open: '++GL!)', close: '++', className: 'gel-hvglint-chip gel-aero-gold' },
            { open: '++Y!)', close: '++', className: 'gel-hvglint-chip gel-aero-yellow' },
            { open: '++L!)', close: '++', className: 'gel-hvglint-chip gel-aero-lime' },
            { open: '++G!)', close: '++', className: 'gel-hvglint-chip gel-aero-green' },
            { open: '++TU!)', close: '++', className: 'gel-hvglint-chip gel-aero-turquoise' },
            { open: '++T!)', close: '++', className: 'gel-hvglint-chip gel-aero-teal' },
            { open: '++C!)', close: '++', className: 'gel-hvglint-chip gel-aero-cyan' },
            { open: '++B!)', close: '++', className: 'gel-hvglint-chip gel-aero-blue' },
            { open: '++PR!)', close: '++', className: 'gel-hvglint-chip gel-aero-purple' },
            { open: '++PK!)', close: '++', className: 'gel-hvglint-chip gel-aero-pink' },
            { open: '++W!)', close: '++', className: 'gel-hvglint-chip gel-aero-white' },
            { open: '++FG!)', close: '++', className: 'gel-hvglint-chip gel-aero-fog' },
            { open: '++SL!)', close: '++', className: 'gel-hvglint-chip gel-aero-slate' },
            { open: '++BK!)', close: '++', className: 'gel-hvglint-chip gel-aero-black' },
            { open: '++R%)', close: '++', className: 'gel-hvbevel-chip gel-aero-red' },
            { open: '++O%)', close: '++', className: 'gel-hvbevel-chip gel-aero-orange' },
            { open: '++GL%)', close: '++', className: 'gel-hvbevel-chip gel-aero-gold' },
            { open: '++Y%)', close: '++', className: 'gel-hvbevel-chip gel-aero-yellow' },
            { open: '++L%)', close: '++', className: 'gel-hvbevel-chip gel-aero-lime' },
            { open: '++G%)', close: '++', className: 'gel-hvbevel-chip gel-aero-green' },
            { open: '++TU%)', close: '++', className: 'gel-hvbevel-chip gel-aero-turquoise' },
            { open: '++T%)', close: '++', className: 'gel-hvbevel-chip gel-aero-teal' },
            { open: '++C%)', close: '++', className: 'gel-hvbevel-chip gel-aero-cyan' },
            { open: '++B%)', close: '++', className: 'gel-hvbevel-chip gel-aero-blue' },
            { open: '++PR%)', close: '++', className: 'gel-hvbevel-chip gel-aero-purple' },
            { open: '++PK%)', close: '++', className: 'gel-hvbevel-chip gel-aero-pink' },
            { open: '++W%)', close: '++', className: 'gel-hvbevel-chip gel-aero-white' },
            { open: '++FG%)', close: '++', className: 'gel-hvbevel-chip gel-aero-fog' },
            { open: '++SL%)', close: '++', className: 'gel-hvbevel-chip gel-aero-slate' },
            { open: '++BK%)', close: '++', className: 'gel-hvbevel-chip gel-aero-black' },
            { open: '++R?)', close: '++', className: 'gel-hvunder-chip gel-aero-red' },
            { open: '++O?)', close: '++', className: 'gel-hvunder-chip gel-aero-orange' },
            { open: '++GL?)', close: '++', className: 'gel-hvunder-chip gel-aero-gold' },
            { open: '++Y?)', close: '++', className: 'gel-hvunder-chip gel-aero-yellow' },
            { open: '++L?)', close: '++', className: 'gel-hvunder-chip gel-aero-lime' },
            { open: '++G?)', close: '++', className: 'gel-hvunder-chip gel-aero-green' },
            { open: '++TU?)', close: '++', className: 'gel-hvunder-chip gel-aero-turquoise' },
            { open: '++T?)', close: '++', className: 'gel-hvunder-chip gel-aero-teal' },
            { open: '++C?)', close: '++', className: 'gel-hvunder-chip gel-aero-cyan' },
            { open: '++B?)', close: '++', className: 'gel-hvunder-chip gel-aero-blue' },
            { open: '++PR?)', close: '++', className: 'gel-hvunder-chip gel-aero-purple' },
            { open: '++PK?)', close: '++', className: 'gel-hvunder-chip gel-aero-pink' },
            { open: '++W?)', close: '++', className: 'gel-hvunder-chip gel-aero-white' },
            { open: '++FG?)', close: '++', className: 'gel-hvunder-chip gel-aero-fog' },
            { open: '++SL?)', close: '++', className: 'gel-hvunder-chip gel-aero-slate' },
            { open: '++BK?)', close: '++', className: 'gel-hvunder-chip gel-aero-black' },
            { open: '++R*)', close: '++', className: 'gel-hvhalo-chip gel-aero-red' },
            { open: '++O*)', close: '++', className: 'gel-hvhalo-chip gel-aero-orange' },
            { open: '++GL*)', close: '++', className: 'gel-hvhalo-chip gel-aero-gold' },
            { open: '++Y*)', close: '++', className: 'gel-hvhalo-chip gel-aero-yellow' },
            { open: '++L*)', close: '++', className: 'gel-hvhalo-chip gel-aero-lime' },
            { open: '++G*)', close: '++', className: 'gel-hvhalo-chip gel-aero-green' },
            { open: '++TU*)', close: '++', className: 'gel-hvhalo-chip gel-aero-turquoise' },
            { open: '++T*)', close: '++', className: 'gel-hvhalo-chip gel-aero-teal' },
            { open: '++C*)', close: '++', className: 'gel-hvhalo-chip gel-aero-cyan' },
            { open: '++B*)', close: '++', className: 'gel-hvhalo-chip gel-aero-blue' },
            { open: '++PR*)', close: '++', className: 'gel-hvhalo-chip gel-aero-purple' },
            { open: '++PK*)', close: '++', className: 'gel-hvhalo-chip gel-aero-pink' },
            { open: '++W*)', close: '++', className: 'gel-hvhalo-chip gel-aero-white' },
            { open: '++FG*)', close: '++', className: 'gel-hvhalo-chip gel-aero-fog' },
            { open: '++SL*)', close: '++', className: 'gel-hvhalo-chip gel-aero-slate' },
            { open: '++BK*)', close: '++', className: 'gel-hvhalo-chip gel-aero-black' },
            { open: '++R#)', close: '++', className: 'gel-hvbubble-chip gel-aero-red' },
            { open: '++O#)', close: '++', className: 'gel-hvbubble-chip gel-aero-orange' },
            { open: '++GL#)', close: '++', className: 'gel-hvbubble-chip gel-aero-gold' },
            { open: '++Y#)', close: '++', className: 'gel-hvbubble-chip gel-aero-yellow' },
            { open: '++L#)', close: '++', className: 'gel-hvbubble-chip gel-aero-lime' },
            { open: '++G#)', close: '++', className: 'gel-hvbubble-chip gel-aero-green' },
            { open: '++TU#)', close: '++', className: 'gel-hvbubble-chip gel-aero-turquoise' },
            { open: '++T#)', close: '++', className: 'gel-hvbubble-chip gel-aero-teal' },
            { open: '++C#)', close: '++', className: 'gel-hvbubble-chip gel-aero-cyan' },
            { open: '++B#)', close: '++', className: 'gel-hvbubble-chip gel-aero-blue' },
            { open: '++PR#)', close: '++', className: 'gel-hvbubble-chip gel-aero-purple' },
            { open: '++PK#)', close: '++', className: 'gel-hvbubble-chip gel-aero-pink' },
            { open: '++W#)', close: '++', className: 'gel-hvbubble-chip gel-aero-white' },
            { open: '++FG#)', close: '++', className: 'gel-hvbubble-chip gel-aero-fog' },
            { open: '++SL#)', close: '++', className: 'gel-hvbubble-chip gel-aero-slate' },
            { open: '++BK#)', close: '++', className: 'gel-hvbubble-chip gel-aero-black' },
            { open: '++R-)', close: '++', className: 'gel-hvflag-chip gel-aero-red' },
            { open: '++O-)', close: '++', className: 'gel-hvflag-chip gel-aero-orange' },
            { open: '++GL-)', close: '++', className: 'gel-hvflag-chip gel-aero-gold' },
            { open: '++Y-)', close: '++', className: 'gel-hvflag-chip gel-aero-yellow' },
            { open: '++L-)', close: '++', className: 'gel-hvflag-chip gel-aero-lime' },
            { open: '++G-)', close: '++', className: 'gel-hvflag-chip gel-aero-green' },
            { open: '++TU-)', close: '++', className: 'gel-hvflag-chip gel-aero-turquoise' },
            { open: '++T-)', close: '++', className: 'gel-hvflag-chip gel-aero-teal' },
            { open: '++C-)', close: '++', className: 'gel-hvflag-chip gel-aero-cyan' },
            { open: '++B-)', close: '++', className: 'gel-hvflag-chip gel-aero-blue' },
            { open: '++PR-)', close: '++', className: 'gel-hvflag-chip gel-aero-purple' },
            { open: '++PK-)', close: '++', className: 'gel-hvflag-chip gel-aero-pink' },
            { open: '++W-)', close: '++', className: 'gel-hvflag-chip gel-aero-white' },
            { open: '++FG-)', close: '++', className: 'gel-hvflag-chip gel-aero-fog' },
            { open: '++SL-)', close: '++', className: 'gel-hvflag-chip gel-aero-slate' },
            { open: '++BK-)', close: '++', className: 'gel-hvflag-chip gel-aero-black' },
            { open: '++R/)', close: '++', className: 'gel-hvcard-chip gel-aero-red' },
            { open: '++O/)', close: '++', className: 'gel-hvcard-chip gel-aero-orange' },
            { open: '++GL/)', close: '++', className: 'gel-hvcard-chip gel-aero-gold' },
            { open: '++Y/)', close: '++', className: 'gel-hvcard-chip gel-aero-yellow' },
            { open: '++L/)', close: '++', className: 'gel-hvcard-chip gel-aero-lime' },
            { open: '++G/)', close: '++', className: 'gel-hvcard-chip gel-aero-green' },
            { open: '++TU/)', close: '++', className: 'gel-hvcard-chip gel-aero-turquoise' },
            { open: '++T/)', close: '++', className: 'gel-hvcard-chip gel-aero-teal' },
            { open: '++C/)', close: '++', className: 'gel-hvcard-chip gel-aero-cyan' },
            { open: '++B/)', close: '++', className: 'gel-hvcard-chip gel-aero-blue' },
            { open: '++PR/)', close: '++', className: 'gel-hvcard-chip gel-aero-purple' },
            { open: '++PK/)', close: '++', className: 'gel-hvcard-chip gel-aero-pink' },
            { open: '++W/)', close: '++', className: 'gel-hvcard-chip gel-aero-white' },
            { open: '++FG/)', close: '++', className: 'gel-hvcard-chip gel-aero-fog' },
            { open: '++SL/)', close: '++', className: 'gel-hvcard-chip gel-aero-slate' },
            { open: '++BK/)', close: '++', className: 'gel-hvcard-chip gel-aero-black' },
            { open: '++R:)', close: '++', className: 'gel-hvdots-chip gel-aero-red' },
            { open: '++O:)', close: '++', className: 'gel-hvdots-chip gel-aero-orange' },
            { open: '++GL:)', close: '++', className: 'gel-hvdots-chip gel-aero-gold' },
            { open: '++Y:)', close: '++', className: 'gel-hvdots-chip gel-aero-yellow' },
            { open: '++L:)', close: '++', className: 'gel-hvdots-chip gel-aero-lime' },
            { open: '++G:)', close: '++', className: 'gel-hvdots-chip gel-aero-green' },
            { open: '++TU:)', close: '++', className: 'gel-hvdots-chip gel-aero-turquoise' },
            { open: '++T:)', close: '++', className: 'gel-hvdots-chip gel-aero-teal' },
            { open: '++C:)', close: '++', className: 'gel-hvdots-chip gel-aero-cyan' },
            { open: '++B:)', close: '++', className: 'gel-hvdots-chip gel-aero-blue' },
            { open: '++PR:)', close: '++', className: 'gel-hvdots-chip gel-aero-purple' },
            { open: '++PK:)', close: '++', className: 'gel-hvdots-chip gel-aero-pink' },
            { open: '++W:)', close: '++', className: 'gel-hvdots-chip gel-aero-white' },
            { open: '++FG:)', close: '++', className: 'gel-hvdots-chip gel-aero-fog' },
            { open: '++SL:)', close: '++', className: 'gel-hvdots-chip gel-aero-slate' },
            { open: '++BK:)', close: '++', className: 'gel-hvdots-chip gel-aero-black' },
            { open: '++R.)', close: '++', className: 'gel-hvfade-chip gel-aero-red' },
            { open: '++O.)', close: '++', className: 'gel-hvfade-chip gel-aero-orange' },
            { open: '++GL.)', close: '++', className: 'gel-hvfade-chip gel-aero-gold' },
            { open: '++Y.)', close: '++', className: 'gel-hvfade-chip gel-aero-yellow' },
            { open: '++L.)', close: '++', className: 'gel-hvfade-chip gel-aero-lime' },
            { open: '++G.)', close: '++', className: 'gel-hvfade-chip gel-aero-green' },
            { open: '++TU.)', close: '++', className: 'gel-hvfade-chip gel-aero-turquoise' },
            { open: '++T.)', close: '++', className: 'gel-hvfade-chip gel-aero-teal' },
            { open: '++C.)', close: '++', className: 'gel-hvfade-chip gel-aero-cyan' },
            { open: '++B.)', close: '++', className: 'gel-hvfade-chip gel-aero-blue' },
            { open: '++PR.)', close: '++', className: 'gel-hvfade-chip gel-aero-purple' },
            { open: '++PK.)', close: '++', className: 'gel-hvfade-chip gel-aero-pink' },
            { open: '++W.)', close: '++', className: 'gel-hvfade-chip gel-aero-white' },
            { open: '++FG.)', close: '++', className: 'gel-hvfade-chip gel-aero-fog' },
            { open: '++SL.)', close: '++', className: 'gel-hvfade-chip gel-aero-slate' },
            { open: '++BK.)', close: '++', className: 'gel-hvfade-chip gel-aero-black' },
            { open: '++R,)', close: '++', className: 'gel-hvspark-chip gel-aero-red' },
            { open: '++O,)', close: '++', className: 'gel-hvspark-chip gel-aero-orange' },
            { open: '++GL,)', close: '++', className: 'gel-hvspark-chip gel-aero-gold' },
            { open: '++Y,)', close: '++', className: 'gel-hvspark-chip gel-aero-yellow' },
            { open: '++L,)', close: '++', className: 'gel-hvspark-chip gel-aero-lime' },
            { open: '++G,)', close: '++', className: 'gel-hvspark-chip gel-aero-green' },
            { open: '++TU,)', close: '++', className: 'gel-hvspark-chip gel-aero-turquoise' },
            { open: '++T,)', close: '++', className: 'gel-hvspark-chip gel-aero-teal' },
            { open: '++C,)', close: '++', className: 'gel-hvspark-chip gel-aero-cyan' },
            { open: '++B,)', close: '++', className: 'gel-hvspark-chip gel-aero-blue' },
            { open: '++PR,)', close: '++', className: 'gel-hvspark-chip gel-aero-purple' },
            { open: '++PK,)', close: '++', className: 'gel-hvspark-chip gel-aero-pink' },
            { open: '++W,)', close: '++', className: 'gel-hvspark-chip gel-aero-white' },
            { open: '++FG,)', close: '++', className: 'gel-hvspark-chip gel-aero-fog' },
            { open: '++SL,)', close: '++', className: 'gel-hvspark-chip gel-aero-slate' },
            { open: '++BK,)', close: '++', className: 'gel-hvspark-chip gel-aero-black' },
            { open: '++R;)', close: '++', className: 'gel-hvlens-chip gel-aero-red' },
            { open: '++O;)', close: '++', className: 'gel-hvlens-chip gel-aero-orange' },
            { open: '++GL;)', close: '++', className: 'gel-hvlens-chip gel-aero-gold' },
            { open: '++Y;)', close: '++', className: 'gel-hvlens-chip gel-aero-yellow' },
            { open: '++L;)', close: '++', className: 'gel-hvlens-chip gel-aero-lime' },
            { open: '++G;)', close: '++', className: 'gel-hvlens-chip gel-aero-green' },
            { open: '++TU;)', close: '++', className: 'gel-hvlens-chip gel-aero-turquoise' },
            { open: '++T;)', close: '++', className: 'gel-hvlens-chip gel-aero-teal' },
            { open: '++C;)', close: '++', className: 'gel-hvlens-chip gel-aero-cyan' },
            { open: '++B;)', close: '++', className: 'gel-hvlens-chip gel-aero-blue' },
            { open: '++PR;)', close: '++', className: 'gel-hvlens-chip gel-aero-purple' },
            { open: '++PK;)', close: '++', className: 'gel-hvlens-chip gel-aero-pink' },
            { open: '++W;)', close: '++', className: 'gel-hvlens-chip gel-aero-white' },
            { open: '++FG;)', close: '++', className: 'gel-hvlens-chip gel-aero-fog' },
            { open: '++SL;)', close: '++', className: 'gel-hvlens-chip gel-aero-slate' },
            { open: '++BK;)', close: '++', className: 'gel-hvlens-chip gel-aero-black' },
            { open: '++R&)', close: '++', className: 'gel-hvgem-chip gel-aero-red' },
            { open: '++O&)', close: '++', className: 'gel-hvgem-chip gel-aero-orange' },
            { open: '++GL&)', close: '++', className: 'gel-hvgem-chip gel-aero-gold' },
            { open: '++Y&)', close: '++', className: 'gel-hvgem-chip gel-aero-yellow' },
            { open: '++L&)', close: '++', className: 'gel-hvgem-chip gel-aero-lime' },
            { open: '++G&)', close: '++', className: 'gel-hvgem-chip gel-aero-green' },
            { open: '++TU&)', close: '++', className: 'gel-hvgem-chip gel-aero-turquoise' },
            { open: '++T&)', close: '++', className: 'gel-hvgem-chip gel-aero-teal' },
            { open: '++C&)', close: '++', className: 'gel-hvgem-chip gel-aero-cyan' },
            { open: '++B&)', close: '++', className: 'gel-hvgem-chip gel-aero-blue' },
            { open: '++PR&)', close: '++', className: 'gel-hvgem-chip gel-aero-purple' },
            { open: '++PK&)', close: '++', className: 'gel-hvgem-chip gel-aero-pink' },
            { open: '++W&)', close: '++', className: 'gel-hvgem-chip gel-aero-white' },
            { open: '++FG&)', close: '++', className: 'gel-hvgem-chip gel-aero-fog' },
            { open: '++SL&)', close: '++', className: 'gel-hvgem-chip gel-aero-slate' },
            { open: '++BK&)', close: '++', className: 'gel-hvgem-chip gel-aero-black' },
            { open: '++R&]', close: '++', className: 'gel-hwshine-chip gel-aero-red' },
            { open: '++O&]', close: '++', className: 'gel-hwshine-chip gel-aero-orange' },
            { open: '++GL&]', close: '++', className: 'gel-hwshine-chip gel-aero-gold' },
            { open: '++Y&]', close: '++', className: 'gel-hwshine-chip gel-aero-yellow' },
            { open: '++L&]', close: '++', className: 'gel-hwshine-chip gel-aero-lime' },
            { open: '++G&]', close: '++', className: 'gel-hwshine-chip gel-aero-green' },
            { open: '++TU&]', close: '++', className: 'gel-hwshine-chip gel-aero-turquoise' },
            { open: '++T&]', close: '++', className: 'gel-hwshine-chip gel-aero-teal' },
            { open: '++C&]', close: '++', className: 'gel-hwshine-chip gel-aero-cyan' },
            { open: '++B&]', close: '++', className: 'gel-hwshine-chip gel-aero-blue' },
            { open: '++PR&]', close: '++', className: 'gel-hwshine-chip gel-aero-purple' },
            { open: '++PK&]', close: '++', className: 'gel-hwshine-chip gel-aero-pink' },
            { open: '++W&]', close: '++', className: 'gel-hwshine-chip gel-aero-white' },
            { open: '++FG&]', close: '++', className: 'gel-hwshine-chip gel-aero-fog' },
            { open: '++SL&]', close: '++', className: 'gel-hwshine-chip gel-aero-slate' },
            { open: '++BK&]', close: '++', className: 'gel-hwshine-chip gel-aero-black' },
            { open: '++R"]', close: '++', className: 'gel-hwlow-chip gel-aero-red' },
            { open: '++O"]', close: '++', className: 'gel-hwlow-chip gel-aero-orange' },
            { open: '++GL"]', close: '++', className: 'gel-hwlow-chip gel-aero-gold' },
            { open: '++Y"]', close: '++', className: 'gel-hwlow-chip gel-aero-yellow' },
            { open: '++L"]', close: '++', className: 'gel-hwlow-chip gel-aero-lime' },
            { open: '++G"]', close: '++', className: 'gel-hwlow-chip gel-aero-green' },
            { open: '++TU"]', close: '++', className: 'gel-hwlow-chip gel-aero-turquoise' },
            { open: '++T"]', close: '++', className: 'gel-hwlow-chip gel-aero-teal' },
            { open: '++C"]', close: '++', className: 'gel-hwlow-chip gel-aero-cyan' },
            { open: '++B"]', close: '++', className: 'gel-hwlow-chip gel-aero-blue' },
            { open: '++PR"]', close: '++', className: 'gel-hwlow-chip gel-aero-purple' },
            { open: '++PK"]', close: '++', className: 'gel-hwlow-chip gel-aero-pink' },
            { open: '++W"]', close: '++', className: 'gel-hwlow-chip gel-aero-white' },
            { open: '++FG"]', close: '++', className: 'gel-hwlow-chip gel-aero-fog' },
            { open: '++SL"]', close: '++', className: 'gel-hwlow-chip gel-aero-slate' },
            { open: '++BK"]', close: '++', className: 'gel-hwlow-chip gel-aero-black' },
            { open: '++R\']', close: '++', className: 'gel-hwrim-chip gel-aero-red' },
            { open: '++O\']', close: '++', className: 'gel-hwrim-chip gel-aero-orange' },
            { open: '++GL\']', close: '++', className: 'gel-hwrim-chip gel-aero-gold' },
            { open: '++Y\']', close: '++', className: 'gel-hwrim-chip gel-aero-yellow' },
            { open: '++L\']', close: '++', className: 'gel-hwrim-chip gel-aero-lime' },
            { open: '++G\']', close: '++', className: 'gel-hwrim-chip gel-aero-green' },
            { open: '++TU\']', close: '++', className: 'gel-hwrim-chip gel-aero-turquoise' },
            { open: '++T\']', close: '++', className: 'gel-hwrim-chip gel-aero-teal' },
            { open: '++C\']', close: '++', className: 'gel-hwrim-chip gel-aero-cyan' },
            { open: '++B\']', close: '++', className: 'gel-hwrim-chip gel-aero-blue' },
            { open: '++PR\']', close: '++', className: 'gel-hwrim-chip gel-aero-purple' },
            { open: '++PK\']', close: '++', className: 'gel-hwrim-chip gel-aero-pink' },
            { open: '++W\']', close: '++', className: 'gel-hwrim-chip gel-aero-white' },
            { open: '++FG\']', close: '++', className: 'gel-hwrim-chip gel-aero-fog' },
            { open: '++SL\']', close: '++', className: 'gel-hwrim-chip gel-aero-slate' },
            { open: '++BK\']', close: '++', className: 'gel-hwrim-chip gel-aero-black' },
            { open: '++R{]', close: '++', className: 'gel-hwtab-chip gel-aero-red' },
            { open: '++O{]', close: '++', className: 'gel-hwtab-chip gel-aero-orange' },
            { open: '++GL{]', close: '++', className: 'gel-hwtab-chip gel-aero-gold' },
            { open: '++Y{]', close: '++', className: 'gel-hwtab-chip gel-aero-yellow' },
            { open: '++L{]', close: '++', className: 'gel-hwtab-chip gel-aero-lime' },
            { open: '++G{]', close: '++', className: 'gel-hwtab-chip gel-aero-green' },
            { open: '++TU{]', close: '++', className: 'gel-hwtab-chip gel-aero-turquoise' },
            { open: '++T{]', close: '++', className: 'gel-hwtab-chip gel-aero-teal' },
            { open: '++C{]', close: '++', className: 'gel-hwtab-chip gel-aero-cyan' },
            { open: '++B{]', close: '++', className: 'gel-hwtab-chip gel-aero-blue' },
            { open: '++PR{]', close: '++', className: 'gel-hwtab-chip gel-aero-purple' },
            { open: '++PK{]', close: '++', className: 'gel-hwtab-chip gel-aero-pink' },
            { open: '++W{]', close: '++', className: 'gel-hwtab-chip gel-aero-white' },
            { open: '++FG{]', close: '++', className: 'gel-hwtab-chip gel-aero-fog' },
            { open: '++SL{]', close: '++', className: 'gel-hwtab-chip gel-aero-slate' },
            { open: '++BK{]', close: '++', className: 'gel-hwtab-chip gel-aero-black' },
            { open: '++R1]', close: '++', className: 'gel-hwsplit-chip gel-aero-red' },
            { open: '++O1]', close: '++', className: 'gel-hwsplit-chip gel-aero-orange' },
            { open: '++GL1]', close: '++', className: 'gel-hwsplit-chip gel-aero-gold' },
            { open: '++Y1]', close: '++', className: 'gel-hwsplit-chip gel-aero-yellow' },
            { open: '++L1]', close: '++', className: 'gel-hwsplit-chip gel-aero-lime' },
            { open: '++G1]', close: '++', className: 'gel-hwsplit-chip gel-aero-green' },
            { open: '++TU1]', close: '++', className: 'gel-hwsplit-chip gel-aero-turquoise' },
            { open: '++T1]', close: '++', className: 'gel-hwsplit-chip gel-aero-teal' },
            { open: '++C1]', close: '++', className: 'gel-hwsplit-chip gel-aero-cyan' },
            { open: '++B1]', close: '++', className: 'gel-hwsplit-chip gel-aero-blue' },
            { open: '++PR1]', close: '++', className: 'gel-hwsplit-chip gel-aero-purple' },
            { open: '++PK1]', close: '++', className: 'gel-hwsplit-chip gel-aero-pink' },
            { open: '++W1]', close: '++', className: 'gel-hwsplit-chip gel-aero-white' },
            { open: '++FG1]', close: '++', className: 'gel-hwsplit-chip gel-aero-fog' },
            { open: '++SL1]', close: '++', className: 'gel-hwsplit-chip gel-aero-slate' },
            { open: '++BK1]', close: '++', className: 'gel-hwsplit-chip gel-aero-black' },
            { open: '++R2]', close: '++', className: 'gel-hwbead-chip gel-aero-red' },
            { open: '++O2]', close: '++', className: 'gel-hwbead-chip gel-aero-orange' },
            { open: '++GL2]', close: '++', className: 'gel-hwbead-chip gel-aero-gold' },
            { open: '++Y2]', close: '++', className: 'gel-hwbead-chip gel-aero-yellow' },
            { open: '++L2]', close: '++', className: 'gel-hwbead-chip gel-aero-lime' },
            { open: '++G2]', close: '++', className: 'gel-hwbead-chip gel-aero-green' },
            { open: '++TU2]', close: '++', className: 'gel-hwbead-chip gel-aero-turquoise' },
            { open: '++T2]', close: '++', className: 'gel-hwbead-chip gel-aero-teal' },
            { open: '++C2]', close: '++', className: 'gel-hwbead-chip gel-aero-cyan' },
            { open: '++B2]', close: '++', className: 'gel-hwbead-chip gel-aero-blue' },
            { open: '++PR2]', close: '++', className: 'gel-hwbead-chip gel-aero-purple' },
            { open: '++PK2]', close: '++', className: 'gel-hwbead-chip gel-aero-pink' },
            { open: '++W2]', close: '++', className: 'gel-hwbead-chip gel-aero-white' },
            { open: '++FG2]', close: '++', className: 'gel-hwbead-chip gel-aero-fog' },
            { open: '++SL2]', close: '++', className: 'gel-hwbead-chip gel-aero-slate' },
            { open: '++BK2]', close: '++', className: 'gel-hwbead-chip gel-aero-black' },
            { open: '++R3]', close: '++', className: 'gel-hwsweep-chip gel-aero-red' },
            { open: '++O3]', close: '++', className: 'gel-hwsweep-chip gel-aero-orange' },
            { open: '++GL3]', close: '++', className: 'gel-hwsweep-chip gel-aero-gold' },
            { open: '++Y3]', close: '++', className: 'gel-hwsweep-chip gel-aero-yellow' },
            { open: '++L3]', close: '++', className: 'gel-hwsweep-chip gel-aero-lime' },
            { open: '++G3]', close: '++', className: 'gel-hwsweep-chip gel-aero-green' },
            { open: '++TU3]', close: '++', className: 'gel-hwsweep-chip gel-aero-turquoise' },
            { open: '++T3]', close: '++', className: 'gel-hwsweep-chip gel-aero-teal' },
            { open: '++C3]', close: '++', className: 'gel-hwsweep-chip gel-aero-cyan' },
            { open: '++B3]', close: '++', className: 'gel-hwsweep-chip gel-aero-blue' },
            { open: '++PR3]', close: '++', className: 'gel-hwsweep-chip gel-aero-purple' },
            { open: '++PK3]', close: '++', className: 'gel-hwsweep-chip gel-aero-pink' },
            { open: '++W3]', close: '++', className: 'gel-hwsweep-chip gel-aero-white' },
            { open: '++FG3]', close: '++', className: 'gel-hwsweep-chip gel-aero-fog' },
            { open: '++SL3]', close: '++', className: 'gel-hwsweep-chip gel-aero-slate' },
            { open: '++BK3]', close: '++', className: 'gel-hwsweep-chip gel-aero-black' },
            { open: '++R4]', close: '++', className: 'gel-hwmirror-chip gel-aero-red' },
            { open: '++O4]', close: '++', className: 'gel-hwmirror-chip gel-aero-orange' },
            { open: '++GL4]', close: '++', className: 'gel-hwmirror-chip gel-aero-gold' },
            { open: '++Y4]', close: '++', className: 'gel-hwmirror-chip gel-aero-yellow' },
            { open: '++L4]', close: '++', className: 'gel-hwmirror-chip gel-aero-lime' },
            { open: '++G4]', close: '++', className: 'gel-hwmirror-chip gel-aero-green' },
            { open: '++TU4]', close: '++', className: 'gel-hwmirror-chip gel-aero-turquoise' },
            { open: '++T4]', close: '++', className: 'gel-hwmirror-chip gel-aero-teal' },
            { open: '++C4]', close: '++', className: 'gel-hwmirror-chip gel-aero-cyan' },
            { open: '++B4]', close: '++', className: 'gel-hwmirror-chip gel-aero-blue' },
            { open: '++PR4]', close: '++', className: 'gel-hwmirror-chip gel-aero-purple' },
            { open: '++PK4]', close: '++', className: 'gel-hwmirror-chip gel-aero-pink' },
            { open: '++W4]', close: '++', className: 'gel-hwmirror-chip gel-aero-white' },
            { open: '++FG4]', close: '++', className: 'gel-hwmirror-chip gel-aero-fog' },
            { open: '++SL4]', close: '++', className: 'gel-hwmirror-chip gel-aero-slate' },
            { open: '++BK4]', close: '++', className: 'gel-hwmirror-chip gel-aero-black' },
            { open: '++R5]', close: '++', className: 'gel-hwpearl-chip gel-aero-red' },
            { open: '++O5]', close: '++', className: 'gel-hwpearl-chip gel-aero-orange' },
            { open: '++GL5]', close: '++', className: 'gel-hwpearl-chip gel-aero-gold' },
            { open: '++Y5]', close: '++', className: 'gel-hwpearl-chip gel-aero-yellow' },
            { open: '++L5]', close: '++', className: 'gel-hwpearl-chip gel-aero-lime' },
            { open: '++G5]', close: '++', className: 'gel-hwpearl-chip gel-aero-green' },
            { open: '++TU5]', close: '++', className: 'gel-hwpearl-chip gel-aero-turquoise' },
            { open: '++T5]', close: '++', className: 'gel-hwpearl-chip gel-aero-teal' },
            { open: '++C5]', close: '++', className: 'gel-hwpearl-chip gel-aero-cyan' },
            { open: '++B5]', close: '++', className: 'gel-hwpearl-chip gel-aero-blue' },
            { open: '++PR5]', close: '++', className: 'gel-hwpearl-chip gel-aero-purple' },
            { open: '++PK5]', close: '++', className: 'gel-hwpearl-chip gel-aero-pink' },
            { open: '++W5]', close: '++', className: 'gel-hwpearl-chip gel-aero-white' },
            { open: '++FG5]', close: '++', className: 'gel-hwpearl-chip gel-aero-fog' },
            { open: '++SL5]', close: '++', className: 'gel-hwpearl-chip gel-aero-slate' },
            { open: '++BK5]', close: '++', className: 'gel-hwpearl-chip gel-aero-black' },
            { open: '++R6]', close: '++', className: 'gel-hwpin-chip gel-aero-red' },
            { open: '++O6]', close: '++', className: 'gel-hwpin-chip gel-aero-orange' },
            { open: '++GL6]', close: '++', className: 'gel-hwpin-chip gel-aero-gold' },
            { open: '++Y6]', close: '++', className: 'gel-hwpin-chip gel-aero-yellow' },
            { open: '++L6]', close: '++', className: 'gel-hwpin-chip gel-aero-lime' },
            { open: '++G6]', close: '++', className: 'gel-hwpin-chip gel-aero-green' },
            { open: '++TU6]', close: '++', className: 'gel-hwpin-chip gel-aero-turquoise' },
            { open: '++T6]', close: '++', className: 'gel-hwpin-chip gel-aero-teal' },
            { open: '++C6]', close: '++', className: 'gel-hwpin-chip gel-aero-cyan' },
            { open: '++B6]', close: '++', className: 'gel-hwpin-chip gel-aero-blue' },
            { open: '++PR6]', close: '++', className: 'gel-hwpin-chip gel-aero-purple' },
            { open: '++PK6]', close: '++', className: 'gel-hwpin-chip gel-aero-pink' },
            { open: '++W6]', close: '++', className: 'gel-hwpin-chip gel-aero-white' },
            { open: '++FG6]', close: '++', className: 'gel-hwpin-chip gel-aero-fog' },
            { open: '++SL6]', close: '++', className: 'gel-hwpin-chip gel-aero-slate' },
            { open: '++BK6]', close: '++', className: 'gel-hwpin-chip gel-aero-black' },
            { open: '++R7]', close: '++', className: 'gel-hwcap-chip gel-aero-red' },
            { open: '++O7]', close: '++', className: 'gel-hwcap-chip gel-aero-orange' },
            { open: '++GL7]', close: '++', className: 'gel-hwcap-chip gel-aero-gold' },
            { open: '++Y7]', close: '++', className: 'gel-hwcap-chip gel-aero-yellow' },
            { open: '++L7]', close: '++', className: 'gel-hwcap-chip gel-aero-lime' },
            { open: '++G7]', close: '++', className: 'gel-hwcap-chip gel-aero-green' },
            { open: '++TU7]', close: '++', className: 'gel-hwcap-chip gel-aero-turquoise' },
            { open: '++T7]', close: '++', className: 'gel-hwcap-chip gel-aero-teal' },
            { open: '++C7]', close: '++', className: 'gel-hwcap-chip gel-aero-cyan' },
            { open: '++B7]', close: '++', className: 'gel-hwcap-chip gel-aero-blue' },
            { open: '++PR7]', close: '++', className: 'gel-hwcap-chip gel-aero-purple' },
            { open: '++PK7]', close: '++', className: 'gel-hwcap-chip gel-aero-pink' },
            { open: '++W7]', close: '++', className: 'gel-hwcap-chip gel-aero-white' },
            { open: '++FG7]', close: '++', className: 'gel-hwcap-chip gel-aero-fog' },
            { open: '++SL7]', close: '++', className: 'gel-hwcap-chip gel-aero-slate' },
            { open: '++BK7]', close: '++', className: 'gel-hwcap-chip gel-aero-black' },
            { open: '++R8]', close: '++', className: 'gel-hwtide-chip gel-aero-red' },
            { open: '++O8]', close: '++', className: 'gel-hwtide-chip gel-aero-orange' },
            { open: '++GL8]', close: '++', className: 'gel-hwtide-chip gel-aero-gold' },
            { open: '++Y8]', close: '++', className: 'gel-hwtide-chip gel-aero-yellow' },
            { open: '++L8]', close: '++', className: 'gel-hwtide-chip gel-aero-lime' },
            { open: '++G8]', close: '++', className: 'gel-hwtide-chip gel-aero-green' },
            { open: '++TU8]', close: '++', className: 'gel-hwtide-chip gel-aero-turquoise' },
            { open: '++T8]', close: '++', className: 'gel-hwtide-chip gel-aero-teal' },
            { open: '++C8]', close: '++', className: 'gel-hwtide-chip gel-aero-cyan' },
            { open: '++B8]', close: '++', className: 'gel-hwtide-chip gel-aero-blue' },
            { open: '++PR8]', close: '++', className: 'gel-hwtide-chip gel-aero-purple' },
            { open: '++PK8]', close: '++', className: 'gel-hwtide-chip gel-aero-pink' },
            { open: '++W8]', close: '++', className: 'gel-hwtide-chip gel-aero-white' },
            { open: '++FG8]', close: '++', className: 'gel-hwtide-chip gel-aero-fog' },
            { open: '++SL8]', close: '++', className: 'gel-hwtide-chip gel-aero-slate' },
            { open: '++BK8]', close: '++', className: 'gel-hwtide-chip gel-aero-black' },
            { open: '++R9]', close: '++', className: 'gel-hwfrost-chip gel-aero-red' },
            { open: '++O9]', close: '++', className: 'gel-hwfrost-chip gel-aero-orange' },
            { open: '++GL9]', close: '++', className: 'gel-hwfrost-chip gel-aero-gold' },
            { open: '++Y9]', close: '++', className: 'gel-hwfrost-chip gel-aero-yellow' },
            { open: '++L9]', close: '++', className: 'gel-hwfrost-chip gel-aero-lime' },
            { open: '++G9]', close: '++', className: 'gel-hwfrost-chip gel-aero-green' },
            { open: '++TU9]', close: '++', className: 'gel-hwfrost-chip gel-aero-turquoise' },
            { open: '++T9]', close: '++', className: 'gel-hwfrost-chip gel-aero-teal' },
            { open: '++C9]', close: '++', className: 'gel-hwfrost-chip gel-aero-cyan' },
            { open: '++B9]', close: '++', className: 'gel-hwfrost-chip gel-aero-blue' },
            { open: '++PR9]', close: '++', className: 'gel-hwfrost-chip gel-aero-purple' },
            { open: '++PK9]', close: '++', className: 'gel-hwfrost-chip gel-aero-pink' },
            { open: '++W9]', close: '++', className: 'gel-hwfrost-chip gel-aero-white' },
            { open: '++FG9]', close: '++', className: 'gel-hwfrost-chip gel-aero-fog' },
            { open: '++SL9]', close: '++', className: 'gel-hwfrost-chip gel-aero-slate' },
            { open: '++BK9]', close: '++', className: 'gel-hwfrost-chip gel-aero-black' },
            { open: '++R0]', close: '++', className: 'gel-hwspot-chip gel-aero-red' },
            { open: '++O0]', close: '++', className: 'gel-hwspot-chip gel-aero-orange' },
            { open: '++GL0]', close: '++', className: 'gel-hwspot-chip gel-aero-gold' },
            { open: '++Y0]', close: '++', className: 'gel-hwspot-chip gel-aero-yellow' },
            { open: '++L0]', close: '++', className: 'gel-hwspot-chip gel-aero-lime' },
            { open: '++G0]', close: '++', className: 'gel-hwspot-chip gel-aero-green' },
            { open: '++TU0]', close: '++', className: 'gel-hwspot-chip gel-aero-turquoise' },
            { open: '++T0]', close: '++', className: 'gel-hwspot-chip gel-aero-teal' },
            { open: '++C0]', close: '++', className: 'gel-hwspot-chip gel-aero-cyan' },
            { open: '++B0]', close: '++', className: 'gel-hwspot-chip gel-aero-blue' },
            { open: '++PR0]', close: '++', className: 'gel-hwspot-chip gel-aero-purple' },
            { open: '++PK0]', close: '++', className: 'gel-hwspot-chip gel-aero-pink' },
            { open: '++W0]', close: '++', className: 'gel-hwspot-chip gel-aero-white' },
            { open: '++FG0]', close: '++', className: 'gel-hwspot-chip gel-aero-fog' },
            { open: '++SL0]', close: '++', className: 'gel-hwspot-chip gel-aero-slate' },
            { open: '++BK0]', close: '++', className: 'gel-hwspot-chip gel-aero-black' },
            { open: '++R[]', close: '++', className: 'gel-hwrib-chip gel-aero-red' },
            { open: '++O[]', close: '++', className: 'gel-hwrib-chip gel-aero-orange' },
            { open: '++GL[]', close: '++', className: 'gel-hwrib-chip gel-aero-gold' },
            { open: '++Y[]', close: '++', className: 'gel-hwrib-chip gel-aero-yellow' },
            { open: '++L[]', close: '++', className: 'gel-hwrib-chip gel-aero-lime' },
            { open: '++G[]', close: '++', className: 'gel-hwrib-chip gel-aero-green' },
            { open: '++TU[]', close: '++', className: 'gel-hwrib-chip gel-aero-turquoise' },
            { open: '++T[]', close: '++', className: 'gel-hwrib-chip gel-aero-teal' },
            { open: '++C[]', close: '++', className: 'gel-hwrib-chip gel-aero-cyan' },
            { open: '++B[]', close: '++', className: 'gel-hwrib-chip gel-aero-blue' },
            { open: '++PR[]', close: '++', className: 'gel-hwrib-chip gel-aero-purple' },
            { open: '++PK[]', close: '++', className: 'gel-hwrib-chip gel-aero-pink' },
            { open: '++W[]', close: '++', className: 'gel-hwrib-chip gel-aero-white' },
            { open: '++FG[]', close: '++', className: 'gel-hwrib-chip gel-aero-fog' },
            { open: '++SL[]', close: '++', className: 'gel-hwrib-chip gel-aero-slate' },
            { open: '++BK[]', close: '++', className: 'gel-hwrib-chip gel-aero-black' },
            { open: '++R<]', close: '++', className: 'gel-hzbub-chip gel-aero-red' },
            { open: '++O<]', close: '++', className: 'gel-hzbub-chip gel-aero-orange' },
            { open: '++GL<]', close: '++', className: 'gel-hzbub-chip gel-aero-gold' },
            { open: '++Y<]', close: '++', className: 'gel-hzbub-chip gel-aero-yellow' },
            { open: '++L<]', close: '++', className: 'gel-hzbub-chip gel-aero-lime' },
            { open: '++G<]', close: '++', className: 'gel-hzbub-chip gel-aero-green' },
            { open: '++TU<]', close: '++', className: 'gel-hzbub-chip gel-aero-turquoise' },
            { open: '++T<]', close: '++', className: 'gel-hzbub-chip gel-aero-teal' },
            { open: '++C<]', close: '++', className: 'gel-hzbub-chip gel-aero-cyan' },
            { open: '++B<]', close: '++', className: 'gel-hzbub-chip gel-aero-blue' },
            { open: '++PR<]', close: '++', className: 'gel-hzbub-chip gel-aero-purple' },
            { open: '++PK<]', close: '++', className: 'gel-hzbub-chip gel-aero-pink' },
            { open: '++W<]', close: '++', className: 'gel-hzbub-chip gel-aero-white' },
            { open: '++FG<]', close: '++', className: 'gel-hzbub-chip gel-aero-fog' },
            { open: '++SL<]', close: '++', className: 'gel-hzbub-chip gel-aero-slate' },
            { open: '++BK<]', close: '++', className: 'gel-hzbub-chip gel-aero-black' },
            { open: '++R>]', close: '++', className: 'gel-hzsplit-chip gel-aero-red' },
            { open: '++O>]', close: '++', className: 'gel-hzsplit-chip gel-aero-orange' },
            { open: '++GL>]', close: '++', className: 'gel-hzsplit-chip gel-aero-gold' },
            { open: '++Y>]', close: '++', className: 'gel-hzsplit-chip gel-aero-yellow' },
            { open: '++L>]', close: '++', className: 'gel-hzsplit-chip gel-aero-lime' },
            { open: '++G>]', close: '++', className: 'gel-hzsplit-chip gel-aero-green' },
            { open: '++TU>]', close: '++', className: 'gel-hzsplit-chip gel-aero-turquoise' },
            { open: '++T>]', close: '++', className: 'gel-hzsplit-chip gel-aero-teal' },
            { open: '++C>]', close: '++', className: 'gel-hzsplit-chip gel-aero-cyan' },
            { open: '++B>]', close: '++', className: 'gel-hzsplit-chip gel-aero-blue' },
            { open: '++PR>]', close: '++', className: 'gel-hzsplit-chip gel-aero-purple' },
            { open: '++PK>]', close: '++', className: 'gel-hzsplit-chip gel-aero-pink' },
            { open: '++W>]', close: '++', className: 'gel-hzsplit-chip gel-aero-white' },
            { open: '++FG>]', close: '++', className: 'gel-hzsplit-chip gel-aero-fog' },
            { open: '++SL>]', close: '++', className: 'gel-hzsplit-chip gel-aero-slate' },
            { open: '++BK>]', close: '++', className: 'gel-hzsplit-chip gel-aero-black' },
            { open: '++R|]', close: '++', className: 'gel-hzarrow-chip gel-aero-red' },
            { open: '++O|]', close: '++', className: 'gel-hzarrow-chip gel-aero-orange' },
            { open: '++GL|]', close: '++', className: 'gel-hzarrow-chip gel-aero-gold' },
            { open: '++Y|]', close: '++', className: 'gel-hzarrow-chip gel-aero-yellow' },
            { open: '++L|]', close: '++', className: 'gel-hzarrow-chip gel-aero-lime' },
            { open: '++G|]', close: '++', className: 'gel-hzarrow-chip gel-aero-green' },
            { open: '++TU|]', close: '++', className: 'gel-hzarrow-chip gel-aero-turquoise' },
            { open: '++T|]', close: '++', className: 'gel-hzarrow-chip gel-aero-teal' },
            { open: '++C|]', close: '++', className: 'gel-hzarrow-chip gel-aero-cyan' },
            { open: '++B|]', close: '++', className: 'gel-hzarrow-chip gel-aero-blue' },
            { open: '++PR|]', close: '++', className: 'gel-hzarrow-chip gel-aero-purple' },
            { open: '++PK|]', close: '++', className: 'gel-hzarrow-chip gel-aero-pink' },
            { open: '++W|]', close: '++', className: 'gel-hzarrow-chip gel-aero-white' },
            { open: '++FG|]', close: '++', className: 'gel-hzarrow-chip gel-aero-fog' },
            { open: '++SL|]', close: '++', className: 'gel-hzarrow-chip gel-aero-slate' },
            { open: '++BK|]', close: '++', className: 'gel-hzarrow-chip gel-aero-black' },
            { open: '++R_]', close: '++', className: 'gel-hzcloud-chip gel-aero-red' },
            { open: '++O_]', close: '++', className: 'gel-hzcloud-chip gel-aero-orange' },
            { open: '++GL_]', close: '++', className: 'gel-hzcloud-chip gel-aero-gold' },
            { open: '++Y_]', close: '++', className: 'gel-hzcloud-chip gel-aero-yellow' },
            { open: '++L_]', close: '++', className: 'gel-hzcloud-chip gel-aero-lime' },
            { open: '++G_]', close: '++', className: 'gel-hzcloud-chip gel-aero-green' },
            { open: '++TU_]', close: '++', className: 'gel-hzcloud-chip gel-aero-turquoise' },
            { open: '++T_]', close: '++', className: 'gel-hzcloud-chip gel-aero-teal' },
            { open: '++C_]', close: '++', className: 'gel-hzcloud-chip gel-aero-cyan' },
            { open: '++B_]', close: '++', className: 'gel-hzcloud-chip gel-aero-blue' },
            { open: '++PR_]', close: '++', className: 'gel-hzcloud-chip gel-aero-purple' },
            { open: '++PK_]', close: '++', className: 'gel-hzcloud-chip gel-aero-pink' },
            { open: '++W_]', close: '++', className: 'gel-hzcloud-chip gel-aero-white' },
            { open: '++FG_]', close: '++', className: 'gel-hzcloud-chip gel-aero-fog' },
            { open: '++SL_]', close: '++', className: 'gel-hzcloud-chip gel-aero-slate' },
            { open: '++BK_]', close: '++', className: 'gel-hzcloud-chip gel-aero-black' },
            { open: '++R+]', close: '++', className: 'gel-hzzebra-chip gel-aero-red' },
            { open: '++O+]', close: '++', className: 'gel-hzzebra-chip gel-aero-orange' },
            { open: '++GL+]', close: '++', className: 'gel-hzzebra-chip gel-aero-gold' },
            { open: '++Y+]', close: '++', className: 'gel-hzzebra-chip gel-aero-yellow' },
            { open: '++L+]', close: '++', className: 'gel-hzzebra-chip gel-aero-lime' },
            { open: '++G+]', close: '++', className: 'gel-hzzebra-chip gel-aero-green' },
            { open: '++TU+]', close: '++', className: 'gel-hzzebra-chip gel-aero-turquoise' },
            { open: '++T+]', close: '++', className: 'gel-hzzebra-chip gel-aero-teal' },
            { open: '++C+]', close: '++', className: 'gel-hzzebra-chip gel-aero-cyan' },
            { open: '++B+]', close: '++', className: 'gel-hzzebra-chip gel-aero-blue' },
            { open: '++PR+]', close: '++', className: 'gel-hzzebra-chip gel-aero-purple' },
            { open: '++PK+]', close: '++', className: 'gel-hzzebra-chip gel-aero-pink' },
            { open: '++W+]', close: '++', className: 'gel-hzzebra-chip gel-aero-white' },
            { open: '++FG+]', close: '++', className: 'gel-hzzebra-chip gel-aero-fog' },
            { open: '++SL+]', close: '++', className: 'gel-hzzebra-chip gel-aero-slate' },
            { open: '++BK+]', close: '++', className: 'gel-hzzebra-chip gel-aero-black' },
            { open: '++R$]', close: '++', className: 'gel-hzdrops-chip gel-aero-red' },
            { open: '++O$]', close: '++', className: 'gel-hzdrops-chip gel-aero-orange' },
            { open: '++GL$]', close: '++', className: 'gel-hzdrops-chip gel-aero-gold' },
            { open: '++Y$]', close: '++', className: 'gel-hzdrops-chip gel-aero-yellow' },
            { open: '++L$]', close: '++', className: 'gel-hzdrops-chip gel-aero-lime' },
            { open: '++G$]', close: '++', className: 'gel-hzdrops-chip gel-aero-green' },
            { open: '++TU$]', close: '++', className: 'gel-hzdrops-chip gel-aero-turquoise' },
            { open: '++T$]', close: '++', className: 'gel-hzdrops-chip gel-aero-teal' },
            { open: '++C$]', close: '++', className: 'gel-hzdrops-chip gel-aero-cyan' },
            { open: '++B$]', close: '++', className: 'gel-hzdrops-chip gel-aero-blue' },
            { open: '++PR$]', close: '++', className: 'gel-hzdrops-chip gel-aero-purple' },
            { open: '++PK$]', close: '++', className: 'gel-hzdrops-chip gel-aero-pink' },
            { open: '++W$]', close: '++', className: 'gel-hzdrops-chip gel-aero-white' },
            { open: '++FG$]', close: '++', className: 'gel-hzdrops-chip gel-aero-fog' },
            { open: '++SL$]', close: '++', className: 'gel-hzdrops-chip gel-aero-slate' },
            { open: '++BK$]', close: '++', className: 'gel-hzdrops-chip gel-aero-black' },
            { open: '++R)]', close: '++', className: 'gel-hzoffset-chip gel-aero-red' },
            { open: '++O)]', close: '++', className: 'gel-hzoffset-chip gel-aero-orange' },
            { open: '++GL)]', close: '++', className: 'gel-hzoffset-chip gel-aero-gold' },
            { open: '++Y)]', close: '++', className: 'gel-hzoffset-chip gel-aero-yellow' },
            { open: '++L)]', close: '++', className: 'gel-hzoffset-chip gel-aero-lime' },
            { open: '++G)]', close: '++', className: 'gel-hzoffset-chip gel-aero-green' },
            { open: '++TU)]', close: '++', className: 'gel-hzoffset-chip gel-aero-turquoise' },
            { open: '++T)]', close: '++', className: 'gel-hzoffset-chip gel-aero-teal' },
            { open: '++C)]', close: '++', className: 'gel-hzoffset-chip gel-aero-cyan' },
            { open: '++B)]', close: '++', className: 'gel-hzoffset-chip gel-aero-blue' },
            { open: '++PR)]', close: '++', className: 'gel-hzoffset-chip gel-aero-purple' },
            { open: '++PK)]', close: '++', className: 'gel-hzoffset-chip gel-aero-pink' },
            { open: '++W)]', close: '++', className: 'gel-hzoffset-chip gel-aero-white' },
            { open: '++FG)]', close: '++', className: 'gel-hzoffset-chip gel-aero-fog' },
            { open: '++SL)]', close: '++', className: 'gel-hzoffset-chip gel-aero-slate' },
            { open: '++BK)]', close: '++', className: 'gel-hzoffset-chip gel-aero-black' },
            { open: '++R}]', close: '++', className: 'gel-hzchev-chip gel-aero-red' },
            { open: '++O}]', close: '++', className: 'gel-hzchev-chip gel-aero-orange' },
            { open: '++GL}]', close: '++', className: 'gel-hzchev-chip gel-aero-gold' },
            { open: '++Y}]', close: '++', className: 'gel-hzchev-chip gel-aero-yellow' },
            { open: '++L}]', close: '++', className: 'gel-hzchev-chip gel-aero-lime' },
            { open: '++G}]', close: '++', className: 'gel-hzchev-chip gel-aero-green' },
            { open: '++TU}]', close: '++', className: 'gel-hzchev-chip gel-aero-turquoise' },
            { open: '++T}]', close: '++', className: 'gel-hzchev-chip gel-aero-teal' },
            { open: '++C}]', close: '++', className: 'gel-hzchev-chip gel-aero-cyan' },
            { open: '++B}]', close: '++', className: 'gel-hzchev-chip gel-aero-blue' },
            { open: '++PR}]', close: '++', className: 'gel-hzchev-chip gel-aero-purple' },
            { open: '++PK}]', close: '++', className: 'gel-hzchev-chip gel-aero-pink' },
            { open: '++W}]', close: '++', className: 'gel-hzchev-chip gel-aero-white' },
            { open: '++FG}]', close: '++', className: 'gel-hzchev-chip gel-aero-fog' },
            { open: '++SL}]', close: '++', className: 'gel-hzchev-chip gel-aero-slate' },
            { open: '++BK}]', close: '++', className: 'gel-hzchev-chip gel-aero-black' },
            { open: '++R@]', close: '++', className: 'gel-hzpatch-chip gel-aero-red' },
            { open: '++O@]', close: '++', className: 'gel-hzpatch-chip gel-aero-orange' },
            { open: '++GL@]', close: '++', className: 'gel-hzpatch-chip gel-aero-gold' },
            { open: '++Y@]', close: '++', className: 'gel-hzpatch-chip gel-aero-yellow' },
            { open: '++L@]', close: '++', className: 'gel-hzpatch-chip gel-aero-lime' },
            { open: '++G@]', close: '++', className: 'gel-hzpatch-chip gel-aero-green' },
            { open: '++TU@]', close: '++', className: 'gel-hzpatch-chip gel-aero-turquoise' },
            { open: '++T@]', close: '++', className: 'gel-hzpatch-chip gel-aero-teal' },
            { open: '++C@]', close: '++', className: 'gel-hzpatch-chip gel-aero-cyan' },
            { open: '++B@]', close: '++', className: 'gel-hzpatch-chip gel-aero-blue' },
            { open: '++PR@]', close: '++', className: 'gel-hzpatch-chip gel-aero-purple' },
            { open: '++PK@]', close: '++', className: 'gel-hzpatch-chip gel-aero-pink' },
            { open: '++W@]', close: '++', className: 'gel-hzpatch-chip gel-aero-white' },
            { open: '++FG@]', close: '++', className: 'gel-hzpatch-chip gel-aero-fog' },
            { open: '++SL@]', close: '++', className: 'gel-hzpatch-chip gel-aero-slate' },
            { open: '++BK@]', close: '++', className: 'gel-hzpatch-chip gel-aero-black' },
            { open: '++R(]', close: '++', className: 'gel-hzmesh-chip gel-aero-red' },
            { open: '++O(]', close: '++', className: 'gel-hzmesh-chip gel-aero-orange' },
            { open: '++GL(]', close: '++', className: 'gel-hzmesh-chip gel-aero-gold' },
            { open: '++Y(]', close: '++', className: 'gel-hzmesh-chip gel-aero-yellow' },
            { open: '++L(]', close: '++', className: 'gel-hzmesh-chip gel-aero-lime' },
            { open: '++G(]', close: '++', className: 'gel-hzmesh-chip gel-aero-green' },
            { open: '++TU(]', close: '++', className: 'gel-hzmesh-chip gel-aero-turquoise' },
            { open: '++T(]', close: '++', className: 'gel-hzmesh-chip gel-aero-teal' },
            { open: '++C(]', close: '++', className: 'gel-hzmesh-chip gel-aero-cyan' },
            { open: '++B(]', close: '++', className: 'gel-hzmesh-chip gel-aero-blue' },
            { open: '++PR(]', close: '++', className: 'gel-hzmesh-chip gel-aero-purple' },
            { open: '++PK(]', close: '++', className: 'gel-hzmesh-chip gel-aero-pink' },
            { open: '++W(]', close: '++', className: 'gel-hzmesh-chip gel-aero-white' },
            { open: '++FG(]', close: '++', className: 'gel-hzmesh-chip gel-aero-fog' },
            { open: '++SL(]', close: '++', className: 'gel-hzmesh-chip gel-aero-slate' },
            { open: '++BK(]', close: '++', className: 'gel-hzmesh-chip gel-aero-black' },
            { open: '++R@@', close: '++', className: 'gel-hyneon-chip gel-aero-red' },
            { open: '++O@@', close: '++', className: 'gel-hyneon-chip gel-aero-orange' },
            { open: '++GL@@', close: '++', className: 'gel-hyneon-chip gel-aero-gold' },
            { open: '++Y@@', close: '++', className: 'gel-hyneon-chip gel-aero-yellow' },
            { open: '++L@@', close: '++', className: 'gel-hyneon-chip gel-aero-lime' },
            { open: '++G@@', close: '++', className: 'gel-hyneon-chip gel-aero-green' },
            { open: '++TU@@', close: '++', className: 'gel-hyneon-chip gel-aero-turquoise' },
            { open: '++T@@', close: '++', className: 'gel-hyneon-chip gel-aero-teal' },
            { open: '++C@@', close: '++', className: 'gel-hyneon-chip gel-aero-cyan' },
            { open: '++B@@', close: '++', className: 'gel-hyneon-chip gel-aero-blue' },
            { open: '++PR@@', close: '++', className: 'gel-hyneon-chip gel-aero-purple' },
            { open: '++PK@@', close: '++', className: 'gel-hyneon-chip gel-aero-pink' },
            { open: '++W@@', close: '++', className: 'gel-hyneon-chip gel-aero-white' },
            { open: '++FG@@', close: '++', className: 'gel-hyneon-chip gel-aero-fog' },
            { open: '++SL@@', close: '++', className: 'gel-hyneon-chip gel-aero-slate' },
            { open: '++BK@@', close: '++', className: 'gel-hyneon-chip gel-aero-black' },
            { open: '++R=]', close: '++', className: 'gel-hycolor-chip gel-aero-red' },
            { open: '++O=]', close: '++', className: 'gel-hycolor-chip gel-aero-orange' },
            { open: '++GL=]', close: '++', className: 'gel-hycolor-chip gel-aero-gold' },
            { open: '++Y=]', close: '++', className: 'gel-hycolor-chip gel-aero-yellow' },
            { open: '++L=]', close: '++', className: 'gel-hycolor-chip gel-aero-lime' },
            { open: '++G=]', close: '++', className: 'gel-hycolor-chip gel-aero-green' },
            { open: '++TU=]', close: '++', className: 'gel-hycolor-chip gel-aero-turquoise' },
            { open: '++T=]', close: '++', className: 'gel-hycolor-chip gel-aero-teal' },
            { open: '++C=]', close: '++', className: 'gel-hycolor-chip gel-aero-cyan' },
            { open: '++B=]', close: '++', className: 'gel-hycolor-chip gel-aero-blue' },
            { open: '++PR=]', close: '++', className: 'gel-hycolor-chip gel-aero-purple' },
            { open: '++PK=]', close: '++', className: 'gel-hycolor-chip gel-aero-pink' },
            { open: '++W=]', close: '++', className: 'gel-hycolor-chip gel-aero-white' },
            { open: '++FG=]', close: '++', className: 'gel-hycolor-chip gel-aero-fog' },
            { open: '++SL=]', close: '++', className: 'gel-hycolor-chip gel-aero-slate' },
            { open: '++BK=]', close: '++', className: 'gel-hycolor-chip gel-aero-black' },
            { open: '++R~]', close: '++', className: 'gel-hyarrow-chip gel-aero-red' },
            { open: '++O~]', close: '++', className: 'gel-hyarrow-chip gel-aero-orange' },
            { open: '++GL~]', close: '++', className: 'gel-hyarrow-chip gel-aero-gold' },
            { open: '++Y~]', close: '++', className: 'gel-hyarrow-chip gel-aero-yellow' },
            { open: '++L~]', close: '++', className: 'gel-hyarrow-chip gel-aero-lime' },
            { open: '++G~]', close: '++', className: 'gel-hyarrow-chip gel-aero-green' },
            { open: '++TU~]', close: '++', className: 'gel-hyarrow-chip gel-aero-turquoise' },
            { open: '++T~]', close: '++', className: 'gel-hyarrow-chip gel-aero-teal' },
            { open: '++C~]', close: '++', className: 'gel-hyarrow-chip gel-aero-cyan' },
            { open: '++B~]', close: '++', className: 'gel-hyarrow-chip gel-aero-blue' },
            { open: '++PR~]', close: '++', className: 'gel-hyarrow-chip gel-aero-purple' },
            { open: '++PK~]', close: '++', className: 'gel-hyarrow-chip gel-aero-pink' },
            { open: '++W~]', close: '++', className: 'gel-hyarrow-chip gel-aero-white' },
            { open: '++FG~]', close: '++', className: 'gel-hyarrow-chip gel-aero-fog' },
            { open: '++SL~]', close: '++', className: 'gel-hyarrow-chip gel-aero-slate' },
            { open: '++BK~]', close: '++', className: 'gel-hyarrow-chip gel-aero-black' },
            { open: '++R^]', close: '++', className: 'gel-hytape-chip gel-aero-red' },
            { open: '++O^]', close: '++', className: 'gel-hytape-chip gel-aero-orange' },
            { open: '++GL^]', close: '++', className: 'gel-hytape-chip gel-aero-gold' },
            { open: '++Y^]', close: '++', className: 'gel-hytape-chip gel-aero-yellow' },
            { open: '++L^]', close: '++', className: 'gel-hytape-chip gel-aero-lime' },
            { open: '++G^]', close: '++', className: 'gel-hytape-chip gel-aero-green' },
            { open: '++TU^]', close: '++', className: 'gel-hytape-chip gel-aero-turquoise' },
            { open: '++T^]', close: '++', className: 'gel-hytape-chip gel-aero-teal' },
            { open: '++C^]', close: '++', className: 'gel-hytape-chip gel-aero-cyan' },
            { open: '++B^]', close: '++', className: 'gel-hytape-chip gel-aero-blue' },
            { open: '++PR^]', close: '++', className: 'gel-hytape-chip gel-aero-purple' },
            { open: '++PK^]', close: '++', className: 'gel-hytape-chip gel-aero-pink' },
            { open: '++W^]', close: '++', className: 'gel-hytape-chip gel-aero-white' },
            { open: '++FG^]', close: '++', className: 'gel-hytape-chip gel-aero-fog' },
            { open: '++SL^]', close: '++', className: 'gel-hytape-chip gel-aero-slate' },
            { open: '++BK^]', close: '++', className: 'gel-hytape-chip gel-aero-black' },
            { open: '++R!]', close: '++', className: 'gel-hylasso-chip gel-aero-red' },
            { open: '++O!]', close: '++', className: 'gel-hylasso-chip gel-aero-orange' },
            { open: '++GL!]', close: '++', className: 'gel-hylasso-chip gel-aero-gold' },
            { open: '++Y!]', close: '++', className: 'gel-hylasso-chip gel-aero-yellow' },
            { open: '++L!]', close: '++', className: 'gel-hylasso-chip gel-aero-lime' },
            { open: '++G!]', close: '++', className: 'gel-hylasso-chip gel-aero-green' },
            { open: '++TU!]', close: '++', className: 'gel-hylasso-chip gel-aero-turquoise' },
            { open: '++T!]', close: '++', className: 'gel-hylasso-chip gel-aero-teal' },
            { open: '++C!]', close: '++', className: 'gel-hylasso-chip gel-aero-cyan' },
            { open: '++B!]', close: '++', className: 'gel-hylasso-chip gel-aero-blue' },
            { open: '++PR!]', close: '++', className: 'gel-hylasso-chip gel-aero-purple' },
            { open: '++PK!]', close: '++', className: 'gel-hylasso-chip gel-aero-pink' },
            { open: '++W!]', close: '++', className: 'gel-hylasso-chip gel-aero-white' },
            { open: '++FG!]', close: '++', className: 'gel-hylasso-chip gel-aero-fog' },
            { open: '++SL!]', close: '++', className: 'gel-hylasso-chip gel-aero-slate' },
            { open: '++BK!]', close: '++', className: 'gel-hylasso-chip gel-aero-black' },
            { open: '++R%]', close: '++', className: 'gel-hyglit-chip gel-aero-red' },
            { open: '++O%]', close: '++', className: 'gel-hyglit-chip gel-aero-orange' },
            { open: '++GL%]', close: '++', className: 'gel-hyglit-chip gel-aero-gold' },
            { open: '++Y%]', close: '++', className: 'gel-hyglit-chip gel-aero-yellow' },
            { open: '++L%]', close: '++', className: 'gel-hyglit-chip gel-aero-lime' },
            { open: '++G%]', close: '++', className: 'gel-hyglit-chip gel-aero-green' },
            { open: '++TU%]', close: '++', className: 'gel-hyglit-chip gel-aero-turquoise' },
            { open: '++T%]', close: '++', className: 'gel-hyglit-chip gel-aero-teal' },
            { open: '++C%]', close: '++', className: 'gel-hyglit-chip gel-aero-cyan' },
            { open: '++B%]', close: '++', className: 'gel-hyglit-chip gel-aero-blue' },
            { open: '++PR%]', close: '++', className: 'gel-hyglit-chip gel-aero-purple' },
            { open: '++PK%]', close: '++', className: 'gel-hyglit-chip gel-aero-pink' },
            { open: '++W%]', close: '++', className: 'gel-hyglit-chip gel-aero-white' },
            { open: '++FG%]', close: '++', className: 'gel-hyglit-chip gel-aero-fog' },
            { open: '++SL%]', close: '++', className: 'gel-hyglit-chip gel-aero-slate' },
            { open: '++BK%]', close: '++', className: 'gel-hyglit-chip gel-aero-black' },
            { open: '++R?]', close: '++', className: 'gel-hyglass-chip gel-aero-red' },
            { open: '++O?]', close: '++', className: 'gel-hyglass-chip gel-aero-orange' },
            { open: '++GL?]', close: '++', className: 'gel-hyglass-chip gel-aero-gold' },
            { open: '++Y?]', close: '++', className: 'gel-hyglass-chip gel-aero-yellow' },
            { open: '++L?]', close: '++', className: 'gel-hyglass-chip gel-aero-lime' },
            { open: '++G?]', close: '++', className: 'gel-hyglass-chip gel-aero-green' },
            { open: '++TU?]', close: '++', className: 'gel-hyglass-chip gel-aero-turquoise' },
            { open: '++T?]', close: '++', className: 'gel-hyglass-chip gel-aero-teal' },
            { open: '++C?]', close: '++', className: 'gel-hyglass-chip gel-aero-cyan' },
            { open: '++B?]', close: '++', className: 'gel-hyglass-chip gel-aero-blue' },
            { open: '++PR?]', close: '++', className: 'gel-hyglass-chip gel-aero-purple' },
            { open: '++PK?]', close: '++', className: 'gel-hyglass-chip gel-aero-pink' },
            { open: '++W?]', close: '++', className: 'gel-hyglass-chip gel-aero-white' },
            { open: '++FG?]', close: '++', className: 'gel-hyglass-chip gel-aero-fog' },
            { open: '++SL?]', close: '++', className: 'gel-hyglass-chip gel-aero-slate' },
            { open: '++BK?]', close: '++', className: 'gel-hyglass-chip gel-aero-black' },
            { open: '++R*]', close: '++', className: 'gel-hyfrost-chip gel-aero-red' },
            { open: '++O*]', close: '++', className: 'gel-hyfrost-chip gel-aero-orange' },
            { open: '++GL*]', close: '++', className: 'gel-hyfrost-chip gel-aero-gold' },
            { open: '++Y*]', close: '++', className: 'gel-hyfrost-chip gel-aero-yellow' },
            { open: '++L*]', close: '++', className: 'gel-hyfrost-chip gel-aero-lime' },
            { open: '++G*]', close: '++', className: 'gel-hyfrost-chip gel-aero-green' },
            { open: '++TU*]', close: '++', className: 'gel-hyfrost-chip gel-aero-turquoise' },
            { open: '++T*]', close: '++', className: 'gel-hyfrost-chip gel-aero-teal' },
            { open: '++C*]', close: '++', className: 'gel-hyfrost-chip gel-aero-cyan' },
            { open: '++B*]', close: '++', className: 'gel-hyfrost-chip gel-aero-blue' },
            { open: '++PR*]', close: '++', className: 'gel-hyfrost-chip gel-aero-purple' },
            { open: '++PK*]', close: '++', className: 'gel-hyfrost-chip gel-aero-pink' },
            { open: '++W*]', close: '++', className: 'gel-hyfrost-chip gel-aero-white' },
            { open: '++FG*]', close: '++', className: 'gel-hyfrost-chip gel-aero-fog' },
            { open: '++SL*]', close: '++', className: 'gel-hyfrost-chip gel-aero-slate' },
            { open: '++BK*]', close: '++', className: 'gel-hyfrost-chip gel-aero-black' },
            { open: '++R#]', close: '++', className: 'gel-hyruled-chip gel-aero-red' },
            { open: '++O#]', close: '++', className: 'gel-hyruled-chip gel-aero-orange' },
            { open: '++GL#]', close: '++', className: 'gel-hyruled-chip gel-aero-gold' },
            { open: '++Y#]', close: '++', className: 'gel-hyruled-chip gel-aero-yellow' },
            { open: '++L#]', close: '++', className: 'gel-hyruled-chip gel-aero-lime' },
            { open: '++G#]', close: '++', className: 'gel-hyruled-chip gel-aero-green' },
            { open: '++TU#]', close: '++', className: 'gel-hyruled-chip gel-aero-turquoise' },
            { open: '++T#]', close: '++', className: 'gel-hyruled-chip gel-aero-teal' },
            { open: '++C#]', close: '++', className: 'gel-hyruled-chip gel-aero-cyan' },
            { open: '++B#]', close: '++', className: 'gel-hyruled-chip gel-aero-blue' },
            { open: '++PR#]', close: '++', className: 'gel-hyruled-chip gel-aero-purple' },
            { open: '++PK#]', close: '++', className: 'gel-hyruled-chip gel-aero-pink' },
            { open: '++W#]', close: '++', className: 'gel-hyruled-chip gel-aero-white' },
            { open: '++FG#]', close: '++', className: 'gel-hyruled-chip gel-aero-fog' },
            { open: '++SL#]', close: '++', className: 'gel-hyruled-chip gel-aero-slate' },
            { open: '++BK#]', close: '++', className: 'gel-hyruled-chip gel-aero-black' },
            { open: '++R-]', close: '++', className: 'gel-hysplat-chip gel-aero-red' },
            { open: '++O-]', close: '++', className: 'gel-hysplat-chip gel-aero-orange' },
            { open: '++GL-]', close: '++', className: 'gel-hysplat-chip gel-aero-gold' },
            { open: '++Y-]', close: '++', className: 'gel-hysplat-chip gel-aero-yellow' },
            { open: '++L-]', close: '++', className: 'gel-hysplat-chip gel-aero-lime' },
            { open: '++G-]', close: '++', className: 'gel-hysplat-chip gel-aero-green' },
            { open: '++TU-]', close: '++', className: 'gel-hysplat-chip gel-aero-turquoise' },
            { open: '++T-]', close: '++', className: 'gel-hysplat-chip gel-aero-teal' },
            { open: '++C-]', close: '++', className: 'gel-hysplat-chip gel-aero-cyan' },
            { open: '++B-]', close: '++', className: 'gel-hysplat-chip gel-aero-blue' },
            { open: '++PR-]', close: '++', className: 'gel-hysplat-chip gel-aero-purple' },
            { open: '++PK-]', close: '++', className: 'gel-hysplat-chip gel-aero-pink' },
            { open: '++W-]', close: '++', className: 'gel-hysplat-chip gel-aero-white' },
            { open: '++FG-]', close: '++', className: 'gel-hysplat-chip gel-aero-fog' },
            { open: '++SL-]', close: '++', className: 'gel-hysplat-chip gel-aero-slate' },
            { open: '++BK-]', close: '++', className: 'gel-hysplat-chip gel-aero-black' },
            { open: '++R/]', close: '++', className: 'gel-hystamp-chip gel-aero-red' },
            { open: '++O/]', close: '++', className: 'gel-hystamp-chip gel-aero-orange' },
            { open: '++GL/]', close: '++', className: 'gel-hystamp-chip gel-aero-gold' },
            { open: '++Y/]', close: '++', className: 'gel-hystamp-chip gel-aero-yellow' },
            { open: '++L/]', close: '++', className: 'gel-hystamp-chip gel-aero-lime' },
            { open: '++G/]', close: '++', className: 'gel-hystamp-chip gel-aero-green' },
            { open: '++TU/]', close: '++', className: 'gel-hystamp-chip gel-aero-turquoise' },
            { open: '++T/]', close: '++', className: 'gel-hystamp-chip gel-aero-teal' },
            { open: '++C/]', close: '++', className: 'gel-hystamp-chip gel-aero-cyan' },
            { open: '++B/]', close: '++', className: 'gel-hystamp-chip gel-aero-blue' },
            { open: '++PR/]', close: '++', className: 'gel-hystamp-chip gel-aero-purple' },
            { open: '++PK/]', close: '++', className: 'gel-hystamp-chip gel-aero-pink' },
            { open: '++W/]', close: '++', className: 'gel-hystamp-chip gel-aero-white' },
            { open: '++FG/]', close: '++', className: 'gel-hystamp-chip gel-aero-fog' },
            { open: '++SL/]', close: '++', className: 'gel-hystamp-chip gel-aero-slate' },
            { open: '++BK/]', close: '++', className: 'gel-hystamp-chip gel-aero-black' },
            { open: '++R:]', close: '++', className: 'gel-hyrain-chip gel-aero-red' },
            { open: '++O:]', close: '++', className: 'gel-hyrain-chip gel-aero-orange' },
            { open: '++GL:]', close: '++', className: 'gel-hyrain-chip gel-aero-gold' },
            { open: '++Y:]', close: '++', className: 'gel-hyrain-chip gel-aero-yellow' },
            { open: '++L:]', close: '++', className: 'gel-hyrain-chip gel-aero-lime' },
            { open: '++G:]', close: '++', className: 'gel-hyrain-chip gel-aero-green' },
            { open: '++TU:]', close: '++', className: 'gel-hyrain-chip gel-aero-turquoise' },
            { open: '++T:]', close: '++', className: 'gel-hyrain-chip gel-aero-teal' },
            { open: '++C:]', close: '++', className: 'gel-hyrain-chip gel-aero-cyan' },
            { open: '++B:]', close: '++', className: 'gel-hyrain-chip gel-aero-blue' },
            { open: '++PR:]', close: '++', className: 'gel-hyrain-chip gel-aero-purple' },
            { open: '++PK:]', close: '++', className: 'gel-hyrain-chip gel-aero-pink' },
            { open: '++W:]', close: '++', className: 'gel-hyrain-chip gel-aero-white' },
            { open: '++FG:]', close: '++', className: 'gel-hyrain-chip gel-aero-fog' },
            { open: '++SL:]', close: '++', className: 'gel-hyrain-chip gel-aero-slate' },
            { open: '++BK:]', close: '++', className: 'gel-hyrain-chip gel-aero-black' },
            { open: '++R.]', close: '++', className: 'gel-hycut-chip gel-aero-red' },
            { open: '++O.]', close: '++', className: 'gel-hycut-chip gel-aero-orange' },
            { open: '++GL.]', close: '++', className: 'gel-hycut-chip gel-aero-gold' },
            { open: '++Y.]', close: '++', className: 'gel-hycut-chip gel-aero-yellow' },
            { open: '++L.]', close: '++', className: 'gel-hycut-chip gel-aero-lime' },
            { open: '++G.]', close: '++', className: 'gel-hycut-chip gel-aero-green' },
            { open: '++TU.]', close: '++', className: 'gel-hycut-chip gel-aero-turquoise' },
            { open: '++T.]', close: '++', className: 'gel-hycut-chip gel-aero-teal' },
            { open: '++C.]', close: '++', className: 'gel-hycut-chip gel-aero-cyan' },
            { open: '++B.]', close: '++', className: 'gel-hycut-chip gel-aero-blue' },
            { open: '++PR.]', close: '++', className: 'gel-hycut-chip gel-aero-purple' },
            { open: '++PK.]', close: '++', className: 'gel-hycut-chip gel-aero-pink' },
            { open: '++W.]', close: '++', className: 'gel-hycut-chip gel-aero-white' },
            { open: '++FG.]', close: '++', className: 'gel-hycut-chip gel-aero-fog' },
            { open: '++SL.]', close: '++', className: 'gel-hycut-chip gel-aero-slate' },
            { open: '++BK.]', close: '++', className: 'gel-hycut-chip gel-aero-black' },
            { open: '++R,]', close: '++', className: 'gel-hyemboss-chip gel-aero-red' },
            { open: '++O,]', close: '++', className: 'gel-hyemboss-chip gel-aero-orange' },
            { open: '++GL,]', close: '++', className: 'gel-hyemboss-chip gel-aero-gold' },
            { open: '++Y,]', close: '++', className: 'gel-hyemboss-chip gel-aero-yellow' },
            { open: '++L,]', close: '++', className: 'gel-hyemboss-chip gel-aero-lime' },
            { open: '++G,]', close: '++', className: 'gel-hyemboss-chip gel-aero-green' },
            { open: '++TU,]', close: '++', className: 'gel-hyemboss-chip gel-aero-turquoise' },
            { open: '++T,]', close: '++', className: 'gel-hyemboss-chip gel-aero-teal' },
            { open: '++C,]', close: '++', className: 'gel-hyemboss-chip gel-aero-cyan' },
            { open: '++B,]', close: '++', className: 'gel-hyemboss-chip gel-aero-blue' },
            { open: '++PR,]', close: '++', className: 'gel-hyemboss-chip gel-aero-purple' },
            { open: '++PK,]', close: '++', className: 'gel-hyemboss-chip gel-aero-pink' },
            { open: '++W,]', close: '++', className: 'gel-hyemboss-chip gel-aero-white' },
            { open: '++FG,]', close: '++', className: 'gel-hyemboss-chip gel-aero-fog' },
            { open: '++SL,]', close: '++', className: 'gel-hyemboss-chip gel-aero-slate' },
            { open: '++BK,]', close: '++', className: 'gel-hyemboss-chip gel-aero-black' },
            { open: '++R;]', close: '++', className: 'gel-hyscan-chip gel-aero-red' },
            { open: '++O;]', close: '++', className: 'gel-hyscan-chip gel-aero-orange' },
            { open: '++GL;]', close: '++', className: 'gel-hyscan-chip gel-aero-gold' },
            { open: '++Y;]', close: '++', className: 'gel-hyscan-chip gel-aero-yellow' },
            { open: '++L;]', close: '++', className: 'gel-hyscan-chip gel-aero-lime' },
            { open: '++G;]', close: '++', className: 'gel-hyscan-chip gel-aero-green' },
            { open: '++TU;]', close: '++', className: 'gel-hyscan-chip gel-aero-turquoise' },
            { open: '++T;]', close: '++', className: 'gel-hyscan-chip gel-aero-teal' },
            { open: '++C;]', close: '++', className: 'gel-hyscan-chip gel-aero-cyan' },
            { open: '++B;]', close: '++', className: 'gel-hyscan-chip gel-aero-blue' },
            { open: '++PR;]', close: '++', className: 'gel-hyscan-chip gel-aero-purple' },
            { open: '++PK;]', close: '++', className: 'gel-hyscan-chip gel-aero-pink' },
            { open: '++W;]', close: '++', className: 'gel-hyscan-chip gel-aero-white' },
            { open: '++FG;]', close: '++', className: 'gel-hyscan-chip gel-aero-fog' },
            { open: '++SL;]', close: '++', className: 'gel-hyscan-chip gel-aero-slate' },
            { open: '++BK;]', close: '++', className: 'gel-hyscan-chip gel-aero-black' },
            { open: '++R??', close: '++', className: 'gel-hxscrib-chip gel-aero-red' },
            { open: '++O??', close: '++', className: 'gel-hxscrib-chip gel-aero-orange' },
            { open: '++GL??', close: '++', className: 'gel-hxscrib-chip gel-aero-gold' },
            { open: '++Y??', close: '++', className: 'gel-hxscrib-chip gel-aero-yellow' },
            { open: '++L??', close: '++', className: 'gel-hxscrib-chip gel-aero-lime' },
            { open: '++G??', close: '++', className: 'gel-hxscrib-chip gel-aero-green' },
            { open: '++TU??', close: '++', className: 'gel-hxscrib-chip gel-aero-turquoise' },
            { open: '++T??', close: '++', className: 'gel-hxscrib-chip gel-aero-teal' },
            { open: '++C??', close: '++', className: 'gel-hxscrib-chip gel-aero-cyan' },
            { open: '++B??', close: '++', className: 'gel-hxscrib-chip gel-aero-blue' },
            { open: '++PR??', close: '++', className: 'gel-hxscrib-chip gel-aero-purple' },
            { open: '++PK??', close: '++', className: 'gel-hxscrib-chip gel-aero-pink' },
            { open: '++W??', close: '++', className: 'gel-hxscrib-chip gel-aero-white' },
            { open: '++FG??', close: '++', className: 'gel-hxscrib-chip gel-aero-fog' },
            { open: '++SL??', close: '++', className: 'gel-hxscrib-chip gel-aero-slate' },
            { open: '++BK??', close: '++', className: 'gel-hxscrib-chip gel-aero-black' },
            { open: '++R##', close: '++', className: 'gel-hxdouble-chip gel-aero-red' },
            { open: '++O##', close: '++', className: 'gel-hxdouble-chip gel-aero-orange' },
            { open: '++GL##', close: '++', className: 'gel-hxdouble-chip gel-aero-gold' },
            { open: '++Y##', close: '++', className: 'gel-hxdouble-chip gel-aero-yellow' },
            { open: '++L##', close: '++', className: 'gel-hxdouble-chip gel-aero-lime' },
            { open: '++G##', close: '++', className: 'gel-hxdouble-chip gel-aero-green' },
            { open: '++TU##', close: '++', className: 'gel-hxdouble-chip gel-aero-turquoise' },
            { open: '++T##', close: '++', className: 'gel-hxdouble-chip gel-aero-teal' },
            { open: '++C##', close: '++', className: 'gel-hxdouble-chip gel-aero-cyan' },
            { open: '++B##', close: '++', className: 'gel-hxdouble-chip gel-aero-blue' },
            { open: '++PR##', close: '++', className: 'gel-hxdouble-chip gel-aero-purple' },
            { open: '++PK##', close: '++', className: 'gel-hxdouble-chip gel-aero-pink' },
            { open: '++W##', close: '++', className: 'gel-hxdouble-chip gel-aero-white' },
            { open: '++FG##', close: '++', className: 'gel-hxdouble-chip gel-aero-fog' },
            { open: '++SL##', close: '++', className: 'gel-hxdouble-chip gel-aero-slate' },
            { open: '++BK##', close: '++', className: 'gel-hxdouble-chip gel-aero-black' },
            { open: '++R..', close: '++', className: 'gel-hxbleed-chip gel-aero-red' },
            { open: '++O..', close: '++', className: 'gel-hxbleed-chip gel-aero-orange' },
            { open: '++GL..', close: '++', className: 'gel-hxbleed-chip gel-aero-gold' },
            { open: '++Y..', close: '++', className: 'gel-hxbleed-chip gel-aero-yellow' },
            { open: '++L..', close: '++', className: 'gel-hxbleed-chip gel-aero-lime' },
            { open: '++G..', close: '++', className: 'gel-hxbleed-chip gel-aero-green' },
            { open: '++TU..', close: '++', className: 'gel-hxbleed-chip gel-aero-turquoise' },
            { open: '++T..', close: '++', className: 'gel-hxbleed-chip gel-aero-teal' },
            { open: '++C..', close: '++', className: 'gel-hxbleed-chip gel-aero-cyan' },
            { open: '++B..', close: '++', className: 'gel-hxbleed-chip gel-aero-blue' },
            { open: '++PR..', close: '++', className: 'gel-hxbleed-chip gel-aero-purple' },
            { open: '++PK..', close: '++', className: 'gel-hxbleed-chip gel-aero-pink' },
            { open: '++W..', close: '++', className: 'gel-hxbleed-chip gel-aero-white' },
            { open: '++FG..', close: '++', className: 'gel-hxbleed-chip gel-aero-fog' },
            { open: '++SL..', close: '++', className: 'gel-hxbleed-chip gel-aero-slate' },
            { open: '++BK..', close: '++', className: 'gel-hxbleed-chip gel-aero-black' },
            { open: '++R--', close: '++', className: 'gel-hxdot-chip gel-aero-red' },
            { open: '++O--', close: '++', className: 'gel-hxdot-chip gel-aero-orange' },
            { open: '++GL--', close: '++', className: 'gel-hxdot-chip gel-aero-gold' },
            { open: '++Y--', close: '++', className: 'gel-hxdot-chip gel-aero-yellow' },
            { open: '++L--', close: '++', className: 'gel-hxdot-chip gel-aero-lime' },
            { open: '++G--', close: '++', className: 'gel-hxdot-chip gel-aero-green' },
            { open: '++TU--', close: '++', className: 'gel-hxdot-chip gel-aero-turquoise' },
            { open: '++T--', close: '++', className: 'gel-hxdot-chip gel-aero-teal' },
            { open: '++C--', close: '++', className: 'gel-hxdot-chip gel-aero-cyan' },
            { open: '++B--', close: '++', className: 'gel-hxdot-chip gel-aero-blue' },
            { open: '++PR--', close: '++', className: 'gel-hxdot-chip gel-aero-purple' },
            { open: '++PK--', close: '++', className: 'gel-hxdot-chip gel-aero-pink' },
            { open: '++W--', close: '++', className: 'gel-hxdot-chip gel-aero-white' },
            { open: '++FG--', close: '++', className: 'gel-hxdot-chip gel-aero-fog' },
            { open: '++SL--', close: '++', className: 'gel-hxdot-chip gel-aero-slate' },
            { open: '++BK--', close: '++', className: 'gel-hxdot-chip gel-aero-black' },
            { open: '++R,,', close: '++', className: 'gel-hxcorner-chip gel-aero-red' },
            { open: '++O,,', close: '++', className: 'gel-hxcorner-chip gel-aero-orange' },
            { open: '++GL,,', close: '++', className: 'gel-hxcorner-chip gel-aero-gold' },
            { open: '++Y,,', close: '++', className: 'gel-hxcorner-chip gel-aero-yellow' },
            { open: '++L,,', close: '++', className: 'gel-hxcorner-chip gel-aero-lime' },
            { open: '++G,,', close: '++', className: 'gel-hxcorner-chip gel-aero-green' },
            { open: '++TU,,', close: '++', className: 'gel-hxcorner-chip gel-aero-turquoise' },
            { open: '++T,,', close: '++', className: 'gel-hxcorner-chip gel-aero-teal' },
            { open: '++C,,', close: '++', className: 'gel-hxcorner-chip gel-aero-cyan' },
            { open: '++B,,', close: '++', className: 'gel-hxcorner-chip gel-aero-blue' },
            { open: '++PR,,', close: '++', className: 'gel-hxcorner-chip gel-aero-purple' },
            { open: '++PK,,', close: '++', className: 'gel-hxcorner-chip gel-aero-pink' },
            { open: '++W,,', close: '++', className: 'gel-hxcorner-chip gel-aero-white' },
            { open: '++FG,,', close: '++', className: 'gel-hxcorner-chip gel-aero-fog' },
            { open: '++SL,,', close: '++', className: 'gel-hxcorner-chip gel-aero-slate' },
            { open: '++BK,,', close: '++', className: 'gel-hxcorner-chip gel-aero-black' },
            { open: '++R||', close: '++', className: 'gel-hxwave-chip gel-aero-red' },
            { open: '++O||', close: '++', className: 'gel-hxwave-chip gel-aero-orange' },
            { open: '++GL||', close: '++', className: 'gel-hxwave-chip gel-aero-gold' },
            { open: '++Y||', close: '++', className: 'gel-hxwave-chip gel-aero-yellow' },
            { open: '++L||', close: '++', className: 'gel-hxwave-chip gel-aero-lime' },
            { open: '++G||', close: '++', className: 'gel-hxwave-chip gel-aero-green' },
            { open: '++TU||', close: '++', className: 'gel-hxwave-chip gel-aero-turquoise' },
            { open: '++T||', close: '++', className: 'gel-hxwave-chip gel-aero-teal' },
            { open: '++C||', close: '++', className: 'gel-hxwave-chip gel-aero-cyan' },
            { open: '++B||', close: '++', className: 'gel-hxwave-chip gel-aero-blue' },
            { open: '++PR||', close: '++', className: 'gel-hxwave-chip gel-aero-purple' },
            { open: '++PK||', close: '++', className: 'gel-hxwave-chip gel-aero-pink' },
            { open: '++W||', close: '++', className: 'gel-hxwave-chip gel-aero-white' },
            { open: '++FG||', close: '++', className: 'gel-hxwave-chip gel-aero-fog' },
            { open: '++SL||', close: '++', className: 'gel-hxwave-chip gel-aero-slate' },
            { open: '++BK||', close: '++', className: 'gel-hxwave-chip gel-aero-black' },
            { open: '++R<<', close: '++', className: 'gel-hxribbon-chip gel-aero-red' },
            { open: '++O<<', close: '++', className: 'gel-hxribbon-chip gel-aero-orange' },
            { open: '++GL<<', close: '++', className: 'gel-hxribbon-chip gel-aero-gold' },
            { open: '++Y<<', close: '++', className: 'gel-hxribbon-chip gel-aero-yellow' },
            { open: '++L<<', close: '++', className: 'gel-hxribbon-chip gel-aero-lime' },
            { open: '++G<<', close: '++', className: 'gel-hxribbon-chip gel-aero-green' },
            { open: '++TU<<', close: '++', className: 'gel-hxribbon-chip gel-aero-turquoise' },
            { open: '++T<<', close: '++', className: 'gel-hxribbon-chip gel-aero-teal' },
            { open: '++C<<', close: '++', className: 'gel-hxribbon-chip gel-aero-cyan' },
            { open: '++B<<', close: '++', className: 'gel-hxribbon-chip gel-aero-blue' },
            { open: '++PR<<', close: '++', className: 'gel-hxribbon-chip gel-aero-purple' },
            { open: '++PK<<', close: '++', className: 'gel-hxribbon-chip gel-aero-pink' },
            { open: '++W<<', close: '++', className: 'gel-hxribbon-chip gel-aero-white' },
            { open: '++FG<<', close: '++', className: 'gel-hxribbon-chip gel-aero-fog' },
            { open: '++SL<<', close: '++', className: 'gel-hxribbon-chip gel-aero-slate' },
            { open: '++BK<<', close: '++', className: 'gel-hxribbon-chip gel-aero-black' },
            { open: '++R>>', close: '++', className: 'gel-hxbox-chip gel-aero-red' },
            { open: '++O>>', close: '++', className: 'gel-hxbox-chip gel-aero-orange' },
            { open: '++GL>>', close: '++', className: 'gel-hxbox-chip gel-aero-gold' },
            { open: '++Y>>', close: '++', className: 'gel-hxbox-chip gel-aero-yellow' },
            { open: '++L>>', close: '++', className: 'gel-hxbox-chip gel-aero-lime' },
            { open: '++G>>', close: '++', className: 'gel-hxbox-chip gel-aero-green' },
            { open: '++TU>>', close: '++', className: 'gel-hxbox-chip gel-aero-turquoise' },
            { open: '++T>>', close: '++', className: 'gel-hxbox-chip gel-aero-teal' },
            { open: '++C>>', close: '++', className: 'gel-hxbox-chip gel-aero-cyan' },
            { open: '++B>>', close: '++', className: 'gel-hxbox-chip gel-aero-blue' },
            { open: '++PR>>', close: '++', className: 'gel-hxbox-chip gel-aero-purple' },
            { open: '++PK>>', close: '++', className: 'gel-hxbox-chip gel-aero-pink' },
            { open: '++W>>', close: '++', className: 'gel-hxbox-chip gel-aero-white' },
            { open: '++FG>>', close: '++', className: 'gel-hxbox-chip gel-aero-fog' },
            { open: '++SL>>', close: '++', className: 'gel-hxbox-chip gel-aero-slate' },
            { open: '++BK>>', close: '++', className: 'gel-hxbox-chip gel-aero-black' },
            { open: '++R((', close: '++', className: 'gel-hxdotted-chip gel-aero-red' },
            { open: '++O((', close: '++', className: 'gel-hxdotted-chip gel-aero-orange' },
            { open: '++GL((', close: '++', className: 'gel-hxdotted-chip gel-aero-gold' },
            { open: '++Y((', close: '++', className: 'gel-hxdotted-chip gel-aero-yellow' },
            { open: '++L((', close: '++', className: 'gel-hxdotted-chip gel-aero-lime' },
            { open: '++G((', close: '++', className: 'gel-hxdotted-chip gel-aero-green' },
            { open: '++TU((', close: '++', className: 'gel-hxdotted-chip gel-aero-turquoise' },
            { open: '++T((', close: '++', className: 'gel-hxdotted-chip gel-aero-teal' },
            { open: '++C((', close: '++', className: 'gel-hxdotted-chip gel-aero-cyan' },
            { open: '++B((', close: '++', className: 'gel-hxdotted-chip gel-aero-blue' },
            { open: '++PR((', close: '++', className: 'gel-hxdotted-chip gel-aero-purple' },
            { open: '++PK((', close: '++', className: 'gel-hxdotted-chip gel-aero-pink' },
            { open: '++W((', close: '++', className: 'gel-hxdotted-chip gel-aero-white' },
            { open: '++FG((', close: '++', className: 'gel-hxdotted-chip gel-aero-fog' },
            { open: '++SL((', close: '++', className: 'gel-hxdotted-chip gel-aero-slate' },
            { open: '++BK((', close: '++', className: 'gel-hxdotted-chip gel-aero-black' },
            { open: '++R))', close: '++', className: 'gel-hxsunrise-chip gel-aero-red' },
            { open: '++O))', close: '++', className: 'gel-hxsunrise-chip gel-aero-orange' },
            { open: '++GL))', close: '++', className: 'gel-hxsunrise-chip gel-aero-gold' },
            { open: '++Y))', close: '++', className: 'gel-hxsunrise-chip gel-aero-yellow' },
            { open: '++L))', close: '++', className: 'gel-hxsunrise-chip gel-aero-lime' },
            { open: '++G))', close: '++', className: 'gel-hxsunrise-chip gel-aero-green' },
            { open: '++TU))', close: '++', className: 'gel-hxsunrise-chip gel-aero-turquoise' },
            { open: '++T))', close: '++', className: 'gel-hxsunrise-chip gel-aero-teal' },
            { open: '++C))', close: '++', className: 'gel-hxsunrise-chip gel-aero-cyan' },
            { open: '++B))', close: '++', className: 'gel-hxsunrise-chip gel-aero-blue' },
            { open: '++PR))', close: '++', className: 'gel-hxsunrise-chip gel-aero-purple' },
            { open: '++PK))', close: '++', className: 'gel-hxsunrise-chip gel-aero-pink' },
            { open: '++W))', close: '++', className: 'gel-hxsunrise-chip gel-aero-white' },
            { open: '++FG))', close: '++', className: 'gel-hxsunrise-chip gel-aero-fog' },
            { open: '++SL))', close: '++', className: 'gel-hxsunrise-chip gel-aero-slate' },
            { open: '++BK))', close: '++', className: 'gel-hxsunrise-chip gel-aero-black' },
            { open: '++R""', close: '++', className: 'gel-hxlens-chip gel-aero-red' },
            { open: '++O""', close: '++', className: 'gel-hxlens-chip gel-aero-orange' },
            { open: '++GL""', close: '++', className: 'gel-hxlens-chip gel-aero-gold' },
            { open: '++Y""', close: '++', className: 'gel-hxlens-chip gel-aero-yellow' },
            { open: '++L""', close: '++', className: 'gel-hxlens-chip gel-aero-lime' },
            { open: '++G""', close: '++', className: 'gel-hxlens-chip gel-aero-green' },
            { open: '++TU""', close: '++', className: 'gel-hxlens-chip gel-aero-turquoise' },
            { open: '++T""', close: '++', className: 'gel-hxlens-chip gel-aero-teal' },
            { open: '++C""', close: '++', className: 'gel-hxlens-chip gel-aero-cyan' },
            { open: '++B""', close: '++', className: 'gel-hxlens-chip gel-aero-blue' },
            { open: '++PR""', close: '++', className: 'gel-hxlens-chip gel-aero-purple' },
            { open: '++PK""', close: '++', className: 'gel-hxlens-chip gel-aero-pink' },
            { open: '++W""', close: '++', className: 'gel-hxlens-chip gel-aero-white' },
            { open: '++FG""', close: '++', className: 'gel-hxlens-chip gel-aero-fog' },
            { open: '++SL""', close: '++', className: 'gel-hxlens-chip gel-aero-slate' },
            { open: '++BK""', close: '++', className: 'gel-hxlens-chip gel-aero-black' },
            { open: '++R\'\'', close: '++', className: 'gel-hxcrayon-chip gel-aero-red' },
            { open: '++O\'\'', close: '++', className: 'gel-hxcrayon-chip gel-aero-orange' },
            { open: '++GL\'\'', close: '++', className: 'gel-hxcrayon-chip gel-aero-gold' },
            { open: '++Y\'\'', close: '++', className: 'gel-hxcrayon-chip gel-aero-yellow' },
            { open: '++L\'\'', close: '++', className: 'gel-hxcrayon-chip gel-aero-lime' },
            { open: '++G\'\'', close: '++', className: 'gel-hxcrayon-chip gel-aero-green' },
            { open: '++TU\'\'', close: '++', className: 'gel-hxcrayon-chip gel-aero-turquoise' },
            { open: '++T\'\'', close: '++', className: 'gel-hxcrayon-chip gel-aero-teal' },
            { open: '++C\'\'', close: '++', className: 'gel-hxcrayon-chip gel-aero-cyan' },
            { open: '++B\'\'', close: '++', className: 'gel-hxcrayon-chip gel-aero-blue' },
            { open: '++PR\'\'', close: '++', className: 'gel-hxcrayon-chip gel-aero-purple' },
            { open: '++PK\'\'', close: '++', className: 'gel-hxcrayon-chip gel-aero-pink' },
            { open: '++W\'\'', close: '++', className: 'gel-hxcrayon-chip gel-aero-white' },
            { open: '++FG\'\'', close: '++', className: 'gel-hxcrayon-chip gel-aero-fog' },
            { open: '++SL\'\'', close: '++', className: 'gel-hxcrayon-chip gel-aero-slate' },
            { open: '++BK\'\'', close: '++', className: 'gel-hxcrayon-chip gel-aero-black' },
            { open: '++R]]', close: '++', className: 'gel-hxfelt-chip gel-aero-red' },
            { open: '++O]]', close: '++', className: 'gel-hxfelt-chip gel-aero-orange' },
            { open: '++GL]]', close: '++', className: 'gel-hxfelt-chip gel-aero-gold' },
            { open: '++Y]]', close: '++', className: 'gel-hxfelt-chip gel-aero-yellow' },
            { open: '++L]]', close: '++', className: 'gel-hxfelt-chip gel-aero-lime' },
            { open: '++G]]', close: '++', className: 'gel-hxfelt-chip gel-aero-green' },
            { open: '++TU]]', close: '++', className: 'gel-hxfelt-chip gel-aero-turquoise' },
            { open: '++T]]', close: '++', className: 'gel-hxfelt-chip gel-aero-teal' },
            { open: '++C]]', close: '++', className: 'gel-hxfelt-chip gel-aero-cyan' },
            { open: '++B]]', close: '++', className: 'gel-hxfelt-chip gel-aero-blue' },
            { open: '++PR]]', close: '++', className: 'gel-hxfelt-chip gel-aero-purple' },
            { open: '++PK]]', close: '++', className: 'gel-hxfelt-chip gel-aero-pink' },
            { open: '++W]]', close: '++', className: 'gel-hxfelt-chip gel-aero-white' },
            { open: '++FG]]', close: '++', className: 'gel-hxfelt-chip gel-aero-fog' },
            { open: '++SL]]', close: '++', className: 'gel-hxfelt-chip gel-aero-slate' },
            { open: '++BK]]', close: '++', className: 'gel-hxfelt-chip gel-aero-black' },
            { open: '++R}}', close: '++', className: 'gel-hxgrid-chip gel-aero-red' },
            { open: '++O}}', close: '++', className: 'gel-hxgrid-chip gel-aero-orange' },
            { open: '++GL}}', close: '++', className: 'gel-hxgrid-chip gel-aero-gold' },
            { open: '++Y}}', close: '++', className: 'gel-hxgrid-chip gel-aero-yellow' },
            { open: '++L}}', close: '++', className: 'gel-hxgrid-chip gel-aero-lime' },
            { open: '++G}}', close: '++', className: 'gel-hxgrid-chip gel-aero-green' },
            { open: '++TU}}', close: '++', className: 'gel-hxgrid-chip gel-aero-turquoise' },
            { open: '++T}}', close: '++', className: 'gel-hxgrid-chip gel-aero-teal' },
            { open: '++C}}', close: '++', className: 'gel-hxgrid-chip gel-aero-cyan' },
            { open: '++B}}', close: '++', className: 'gel-hxgrid-chip gel-aero-blue' },
            { open: '++PR}}', close: '++', className: 'gel-hxgrid-chip gel-aero-purple' },
            { open: '++PK}}', close: '++', className: 'gel-hxgrid-chip gel-aero-pink' },
            { open: '++W}}', close: '++', className: 'gel-hxgrid-chip gel-aero-white' },
            { open: '++FG}}', close: '++', className: 'gel-hxgrid-chip gel-aero-fog' },
            { open: '++SL}}', close: '++', className: 'gel-hxgrid-chip gel-aero-slate' },
            { open: '++BK}}', close: '++', className: 'gel-hxgrid-chip gel-aero-black' },
            { open: '++R::', close: '++', className: 'gel-hxroller-chip gel-aero-red' },
            { open: '++O::', close: '++', className: 'gel-hxroller-chip gel-aero-orange' },
            { open: '++GL::', close: '++', className: 'gel-hxroller-chip gel-aero-gold' },
            { open: '++Y::', close: '++', className: 'gel-hxroller-chip gel-aero-yellow' },
            { open: '++L::', close: '++', className: 'gel-hxroller-chip gel-aero-lime' },
            { open: '++G::', close: '++', className: 'gel-hxroller-chip gel-aero-green' },
            { open: '++TU::', close: '++', className: 'gel-hxroller-chip gel-aero-turquoise' },
            { open: '++T::', close: '++', className: 'gel-hxroller-chip gel-aero-teal' },
            { open: '++C::', close: '++', className: 'gel-hxroller-chip gel-aero-cyan' },
            { open: '++B::', close: '++', className: 'gel-hxroller-chip gel-aero-blue' },
            { open: '++PR::', close: '++', className: 'gel-hxroller-chip gel-aero-purple' },
            { open: '++PK::', close: '++', className: 'gel-hxroller-chip gel-aero-pink' },
            { open: '++W::', close: '++', className: 'gel-hxroller-chip gel-aero-white' },
            { open: '++FG::', close: '++', className: 'gel-hxroller-chip gel-aero-fog' },
            { open: '++SL::', close: '++', className: 'gel-hxroller-chip gel-aero-slate' },
            { open: '++BK::', close: '++', className: 'gel-hxroller-chip gel-aero-black' },
            { open: '++R//', close: '++', className: 'gel-hxpixel-chip gel-aero-red' },
            { open: '++O//', close: '++', className: 'gel-hxpixel-chip gel-aero-orange' },
            { open: '++GL//', close: '++', className: 'gel-hxpixel-chip gel-aero-gold' },
            { open: '++Y//', close: '++', className: 'gel-hxpixel-chip gel-aero-yellow' },
            { open: '++L//', close: '++', className: 'gel-hxpixel-chip gel-aero-lime' },
            { open: '++G//', close: '++', className: 'gel-hxpixel-chip gel-aero-green' },
            { open: '++TU//', close: '++', className: 'gel-hxpixel-chip gel-aero-turquoise' },
            { open: '++T//', close: '++', className: 'gel-hxpixel-chip gel-aero-teal' },
            { open: '++C//', close: '++', className: 'gel-hxpixel-chip gel-aero-cyan' },
            { open: '++B//', close: '++', className: 'gel-hxpixel-chip gel-aero-blue' },
            { open: '++PR//', close: '++', className: 'gel-hxpixel-chip gel-aero-purple' },
            { open: '++PK//', close: '++', className: 'gel-hxpixel-chip gel-aero-pink' },
            { open: '++W//', close: '++', className: 'gel-hxpixel-chip gel-aero-white' },
            { open: '++FG//', close: '++', className: 'gel-hxpixel-chip gel-aero-fog' },
            { open: '++SL//', close: '++', className: 'gel-hxpixel-chip gel-aero-slate' },
            { open: '++BK//', close: '++', className: 'gel-hxpixel-chip gel-aero-black' },
            { open: '++R;;', close: '++', className: 'gel-hxsticky-chip gel-aero-red' },
            { open: '++O;;', close: '++', className: 'gel-hxsticky-chip gel-aero-orange' },
            { open: '++GL;;', close: '++', className: 'gel-hxsticky-chip gel-aero-gold' },
            { open: '++Y;;', close: '++', className: 'gel-hxsticky-chip gel-aero-yellow' },
            { open: '++L;;', close: '++', className: 'gel-hxsticky-chip gel-aero-lime' },
            { open: '++G;;', close: '++', className: 'gel-hxsticky-chip gel-aero-green' },
            { open: '++TU;;', close: '++', className: 'gel-hxsticky-chip gel-aero-turquoise' },
            { open: '++T;;', close: '++', className: 'gel-hxsticky-chip gel-aero-teal' },
            { open: '++C;;', close: '++', className: 'gel-hxsticky-chip gel-aero-cyan' },
            { open: '++B;;', close: '++', className: 'gel-hxsticky-chip gel-aero-blue' },
            { open: '++PR;;', close: '++', className: 'gel-hxsticky-chip gel-aero-purple' },
            { open: '++PK;;', close: '++', className: 'gel-hxsticky-chip gel-aero-pink' },
            { open: '++W;;', close: '++', className: 'gel-hxsticky-chip gel-aero-white' },
            { open: '++FG;;', close: '++', className: 'gel-hxsticky-chip gel-aero-fog' },
            { open: '++SL;;', close: '++', className: 'gel-hxsticky-chip gel-aero-slate' },
            { open: '++BK;;', close: '++', className: 'gel-hxsticky-chip gel-aero-black' },
            { open: '++R**', close: '++', className: 'gel-hxspray-chip gel-aero-red' },
            { open: '++O**', close: '++', className: 'gel-hxspray-chip gel-aero-orange' },
            { open: '++GL**', close: '++', className: 'gel-hxspray-chip gel-aero-gold' },
            { open: '++Y**', close: '++', className: 'gel-hxspray-chip gel-aero-yellow' },
            { open: '++L**', close: '++', className: 'gel-hxspray-chip gel-aero-lime' },
            { open: '++G**', close: '++', className: 'gel-hxspray-chip gel-aero-green' },
            { open: '++TU**', close: '++', className: 'gel-hxspray-chip gel-aero-turquoise' },
            { open: '++T**', close: '++', className: 'gel-hxspray-chip gel-aero-teal' },
            { open: '++C**', close: '++', className: 'gel-hxspray-chip gel-aero-cyan' },
            { open: '++B**', close: '++', className: 'gel-hxspray-chip gel-aero-blue' },
            { open: '++PR**', close: '++', className: 'gel-hxspray-chip gel-aero-purple' },
            { open: '++PK**', close: '++', className: 'gel-hxspray-chip gel-aero-pink' },
            { open: '++W**', close: '++', className: 'gel-hxspray-chip gel-aero-white' },
            { open: '++FG**', close: '++', className: 'gel-hxspray-chip gel-aero-fog' },
            { open: '++SL**', close: '++', className: 'gel-hxspray-chip gel-aero-slate' },
            { open: '++BK**', close: '++', className: 'gel-hxspray-chip gel-aero-black' },
            { open: '++R__', close: '++', className: 'gel-hxblot-chip gel-aero-red' },
            { open: '++O__', close: '++', className: 'gel-hxblot-chip gel-aero-orange' },
            { open: '++GL__', close: '++', className: 'gel-hxblot-chip gel-aero-gold' },
            { open: '++Y__', close: '++', className: 'gel-hxblot-chip gel-aero-yellow' },
            { open: '++L__', close: '++', className: 'gel-hxblot-chip gel-aero-lime' },
            { open: '++G__', close: '++', className: 'gel-hxblot-chip gel-aero-green' },
            { open: '++TU__', close: '++', className: 'gel-hxblot-chip gel-aero-turquoise' },
            { open: '++T__', close: '++', className: 'gel-hxblot-chip gel-aero-teal' },
            { open: '++C__', close: '++', className: 'gel-hxblot-chip gel-aero-cyan' },
            { open: '++B__', close: '++', className: 'gel-hxblot-chip gel-aero-blue' },
            { open: '++PR__', close: '++', className: 'gel-hxblot-chip gel-aero-purple' },
            { open: '++PK__', close: '++', className: 'gel-hxblot-chip gel-aero-pink' },
            { open: '++W__', close: '++', className: 'gel-hxblot-chip gel-aero-white' },
            { open: '++FG__', close: '++', className: 'gel-hxblot-chip gel-aero-fog' },
            { open: '++SL__', close: '++', className: 'gel-hxblot-chip gel-aero-slate' },
            { open: '++BK__', close: '++', className: 'gel-hxblot-chip gel-aero-black' },
            { open: '++R&&', close: '++', className: 'gel-hxfoil-chip gel-aero-red' },
            { open: '++O&&', close: '++', className: 'gel-hxfoil-chip gel-aero-orange' },
            { open: '++GL&&', close: '++', className: 'gel-hxfoil-chip gel-aero-gold' },
            { open: '++Y&&', close: '++', className: 'gel-hxfoil-chip gel-aero-yellow' },
            { open: '++L&&', close: '++', className: 'gel-hxfoil-chip gel-aero-lime' },
            { open: '++G&&', close: '++', className: 'gel-hxfoil-chip gel-aero-green' },
            { open: '++TU&&', close: '++', className: 'gel-hxfoil-chip gel-aero-turquoise' },
            { open: '++T&&', close: '++', className: 'gel-hxfoil-chip gel-aero-teal' },
            { open: '++C&&', close: '++', className: 'gel-hxfoil-chip gel-aero-cyan' },
            { open: '++B&&', close: '++', className: 'gel-hxfoil-chip gel-aero-blue' },
            { open: '++PR&&', close: '++', className: 'gel-hxfoil-chip gel-aero-purple' },
            { open: '++PK&&', close: '++', className: 'gel-hxfoil-chip gel-aero-pink' },
            { open: '++W&&', close: '++', className: 'gel-hxfoil-chip gel-aero-white' },
            { open: '++FG&&', close: '++', className: 'gel-hxfoil-chip gel-aero-fog' },
            { open: '++SL&&', close: '++', className: 'gel-hxfoil-chip gel-aero-slate' },
            { open: '++BK&&', close: '++', className: 'gel-hxfoil-chip gel-aero-black' },
            { open: '++R4', close: '++', className: 'gel-hlband-chip gel-aero-red' },
            { open: '++O4', close: '++', className: 'gel-hlband-chip gel-aero-orange' },
            { open: '++GL4', close: '++', className: 'gel-hlband-chip gel-aero-gold' },
            { open: '++Y4', close: '++', className: 'gel-hlband-chip gel-aero-yellow' },
            { open: '++L4', close: '++', className: 'gel-hlband-chip gel-aero-lime' },
            { open: '++G4', close: '++', className: 'gel-hlband-chip gel-aero-green' },
            { open: '++TU4', close: '++', className: 'gel-hlband-chip gel-aero-turquoise' },
            { open: '++T4', close: '++', className: 'gel-hlband-chip gel-aero-teal' },
            { open: '++C4', close: '++', className: 'gel-hlband-chip gel-aero-cyan' },
            { open: '++B4', close: '++', className: 'gel-hlband-chip gel-aero-blue' },
            { open: '++PR4', close: '++', className: 'gel-hlband-chip gel-aero-purple' },
            { open: '++PK4', close: '++', className: 'gel-hlband-chip gel-aero-pink' },
            { open: '++W4', close: '++', className: 'gel-hlband-chip gel-aero-white' },
            { open: '++FG4', close: '++', className: 'gel-hlband-chip gel-aero-fog' },
            { open: '++SL4', close: '++', className: 'gel-hlband-chip gel-aero-slate' },
            { open: '++BK4', close: '++', className: 'gel-hlband-chip gel-aero-black' },
            { open: '++R5', close: '++', className: 'gel-hlrule-chip gel-aero-red' },
            { open: '++O5', close: '++', className: 'gel-hlrule-chip gel-aero-orange' },
            { open: '++GL5', close: '++', className: 'gel-hlrule-chip gel-aero-gold' },
            { open: '++Y5', close: '++', className: 'gel-hlrule-chip gel-aero-yellow' },
            { open: '++L5', close: '++', className: 'gel-hlrule-chip gel-aero-lime' },
            { open: '++G5', close: '++', className: 'gel-hlrule-chip gel-aero-green' },
            { open: '++TU5', close: '++', className: 'gel-hlrule-chip gel-aero-turquoise' },
            { open: '++T5', close: '++', className: 'gel-hlrule-chip gel-aero-teal' },
            { open: '++C5', close: '++', className: 'gel-hlrule-chip gel-aero-cyan' },
            { open: '++B5', close: '++', className: 'gel-hlrule-chip gel-aero-blue' },
            { open: '++PR5', close: '++', className: 'gel-hlrule-chip gel-aero-purple' },
            { open: '++PK5', close: '++', className: 'gel-hlrule-chip gel-aero-pink' },
            { open: '++W5', close: '++', className: 'gel-hlrule-chip gel-aero-white' },
            { open: '++FG5', close: '++', className: 'gel-hlrule-chip gel-aero-fog' },
            { open: '++SL5', close: '++', className: 'gel-hlrule-chip gel-aero-slate' },
            { open: '++BK5', close: '++', className: 'gel-hlrule-chip gel-aero-black' },
            { open: '++R6', close: '++', className: 'gel-hlbrush-chip gel-aero-red' },
            { open: '++O6', close: '++', className: 'gel-hlbrush-chip gel-aero-orange' },
            { open: '++GL6', close: '++', className: 'gel-hlbrush-chip gel-aero-gold' },
            { open: '++Y6', close: '++', className: 'gel-hlbrush-chip gel-aero-yellow' },
            { open: '++L6', close: '++', className: 'gel-hlbrush-chip gel-aero-lime' },
            { open: '++G6', close: '++', className: 'gel-hlbrush-chip gel-aero-green' },
            { open: '++TU6', close: '++', className: 'gel-hlbrush-chip gel-aero-turquoise' },
            { open: '++T6', close: '++', className: 'gel-hlbrush-chip gel-aero-teal' },
            { open: '++C6', close: '++', className: 'gel-hlbrush-chip gel-aero-cyan' },
            { open: '++B6', close: '++', className: 'gel-hlbrush-chip gel-aero-blue' },
            { open: '++PR6', close: '++', className: 'gel-hlbrush-chip gel-aero-purple' },
            { open: '++PK6', close: '++', className: 'gel-hlbrush-chip gel-aero-pink' },
            { open: '++W6', close: '++', className: 'gel-hlbrush-chip gel-aero-white' },
            { open: '++FG6', close: '++', className: 'gel-hlbrush-chip gel-aero-fog' },
            { open: '++SL6', close: '++', className: 'gel-hlbrush-chip gel-aero-slate' },
            { open: '++BK6', close: '++', className: 'gel-hlbrush-chip gel-aero-black' },
            { open: '++R7', close: '++', className: 'gel-hlneon-chip gel-aero-red' },
            { open: '++O7', close: '++', className: 'gel-hlneon-chip gel-aero-orange' },
            { open: '++GL7', close: '++', className: 'gel-hlneon-chip gel-aero-gold' },
            { open: '++Y7', close: '++', className: 'gel-hlneon-chip gel-aero-yellow' },
            { open: '++L7', close: '++', className: 'gel-hlneon-chip gel-aero-lime' },
            { open: '++G7', close: '++', className: 'gel-hlneon-chip gel-aero-green' },
            { open: '++TU7', close: '++', className: 'gel-hlneon-chip gel-aero-turquoise' },
            { open: '++T7', close: '++', className: 'gel-hlneon-chip gel-aero-teal' },
            { open: '++C7', close: '++', className: 'gel-hlneon-chip gel-aero-cyan' },
            { open: '++B7', close: '++', className: 'gel-hlneon-chip gel-aero-blue' },
            { open: '++PR7', close: '++', className: 'gel-hlneon-chip gel-aero-purple' },
            { open: '++PK7', close: '++', className: 'gel-hlneon-chip gel-aero-pink' },
            { open: '++W7', close: '++', className: 'gel-hlneon-chip gel-aero-white' },
            { open: '++FG7', close: '++', className: 'gel-hlneon-chip gel-aero-fog' },
            { open: '++SL7', close: '++', className: 'gel-hlneon-chip gel-aero-slate' },
            { open: '++BK7', close: '++', className: 'gel-hlneon-chip gel-aero-black' },
            { open: '++R8', close: '++', className: 'gel-hlpencil-chip gel-aero-red' },
            { open: '++O8', close: '++', className: 'gel-hlpencil-chip gel-aero-orange' },
            { open: '++GL8', close: '++', className: 'gel-hlpencil-chip gel-aero-gold' },
            { open: '++Y8', close: '++', className: 'gel-hlpencil-chip gel-aero-yellow' },
            { open: '++L8', close: '++', className: 'gel-hlpencil-chip gel-aero-lime' },
            { open: '++G8', close: '++', className: 'gel-hlpencil-chip gel-aero-green' },
            { open: '++TU8', close: '++', className: 'gel-hlpencil-chip gel-aero-turquoise' },
            { open: '++T8', close: '++', className: 'gel-hlpencil-chip gel-aero-teal' },
            { open: '++C8', close: '++', className: 'gel-hlpencil-chip gel-aero-cyan' },
            { open: '++B8', close: '++', className: 'gel-hlpencil-chip gel-aero-blue' },
            { open: '++PR8', close: '++', className: 'gel-hlpencil-chip gel-aero-purple' },
            { open: '++PK8', close: '++', className: 'gel-hlpencil-chip gel-aero-pink' },
            { open: '++W8', close: '++', className: 'gel-hlpencil-chip gel-aero-white' },
            { open: '++FG8', close: '++', className: 'gel-hlpencil-chip gel-aero-fog' },
            { open: '++SL8', close: '++', className: 'gel-hlpencil-chip gel-aero-slate' },
            { open: '++BK8', close: '++', className: 'gel-hlpencil-chip gel-aero-black' },
            { open: '++R9', close: '++', className: 'gel-hltorn-chip gel-aero-red' },
            { open: '++O9', close: '++', className: 'gel-hltorn-chip gel-aero-orange' },
            { open: '++GL9', close: '++', className: 'gel-hltorn-chip gel-aero-gold' },
            { open: '++Y9', close: '++', className: 'gel-hltorn-chip gel-aero-yellow' },
            { open: '++L9', close: '++', className: 'gel-hltorn-chip gel-aero-lime' },
            { open: '++G9', close: '++', className: 'gel-hltorn-chip gel-aero-green' },
            { open: '++TU9', close: '++', className: 'gel-hltorn-chip gel-aero-turquoise' },
            { open: '++T9', close: '++', className: 'gel-hltorn-chip gel-aero-teal' },
            { open: '++C9', close: '++', className: 'gel-hltorn-chip gel-aero-cyan' },
            { open: '++B9', close: '++', className: 'gel-hltorn-chip gel-aero-blue' },
            { open: '++PR9', close: '++', className: 'gel-hltorn-chip gel-aero-purple' },
            { open: '++PK9', close: '++', className: 'gel-hltorn-chip gel-aero-pink' },
            { open: '++W9', close: '++', className: 'gel-hltorn-chip gel-aero-white' },
            { open: '++FG9', close: '++', className: 'gel-hltorn-chip gel-aero-fog' },
            { open: '++SL9', close: '++', className: 'gel-hltorn-chip gel-aero-slate' },
            { open: '++BK9', close: '++', className: 'gel-hltorn-chip gel-aero-black' },
            { open: '++R0', close: '++', className: 'gel-hlspot-chip gel-aero-red' },
            { open: '++O0', close: '++', className: 'gel-hlspot-chip gel-aero-orange' },
            { open: '++GL0', close: '++', className: 'gel-hlspot-chip gel-aero-gold' },
            { open: '++Y0', close: '++', className: 'gel-hlspot-chip gel-aero-yellow' },
            { open: '++L0', close: '++', className: 'gel-hlspot-chip gel-aero-lime' },
            { open: '++G0', close: '++', className: 'gel-hlspot-chip gel-aero-green' },
            { open: '++TU0', close: '++', className: 'gel-hlspot-chip gel-aero-turquoise' },
            { open: '++T0', close: '++', className: 'gel-hlspot-chip gel-aero-teal' },
            { open: '++C0', close: '++', className: 'gel-hlspot-chip gel-aero-cyan' },
            { open: '++B0', close: '++', className: 'gel-hlspot-chip gel-aero-blue' },
            { open: '++PR0', close: '++', className: 'gel-hlspot-chip gel-aero-purple' },
            { open: '++PK0', close: '++', className: 'gel-hlspot-chip gel-aero-pink' },
            { open: '++W0', close: '++', className: 'gel-hlspot-chip gel-aero-white' },
            { open: '++FG0', close: '++', className: 'gel-hlspot-chip gel-aero-fog' },
            { open: '++SL0', close: '++', className: 'gel-hlspot-chip gel-aero-slate' },
            { open: '++BK0', close: '++', className: 'gel-hlspot-chip gel-aero-black' },
            { open: '++R==', close: '++', className: 'gel-hlsel-chip gel-aero-red' },
            { open: '++O==', close: '++', className: 'gel-hlsel-chip gel-aero-orange' },
            { open: '++GL==', close: '++', className: 'gel-hlsel-chip gel-aero-gold' },
            { open: '++Y==', close: '++', className: 'gel-hlsel-chip gel-aero-yellow' },
            { open: '++L==', close: '++', className: 'gel-hlsel-chip gel-aero-lime' },
            { open: '++G==', close: '++', className: 'gel-hlsel-chip gel-aero-green' },
            { open: '++TU==', close: '++', className: 'gel-hlsel-chip gel-aero-turquoise' },
            { open: '++T==', close: '++', className: 'gel-hlsel-chip gel-aero-teal' },
            { open: '++C==', close: '++', className: 'gel-hlsel-chip gel-aero-cyan' },
            { open: '++B==', close: '++', className: 'gel-hlsel-chip gel-aero-blue' },
            { open: '++PR==', close: '++', className: 'gel-hlsel-chip gel-aero-purple' },
            { open: '++PK==', close: '++', className: 'gel-hlsel-chip gel-aero-pink' },
            { open: '++W==', close: '++', className: 'gel-hlsel-chip gel-aero-white' },
            { open: '++FG==', close: '++', className: 'gel-hlsel-chip gel-aero-fog' },
            { open: '++SL==', close: '++', className: 'gel-hlsel-chip gel-aero-slate' },
            { open: '++BK==', close: '++', className: 'gel-hlsel-chip gel-aero-black' },
            { open: '++R~~', close: '++', className: 'gel-hlstrike-chip gel-aero-red' },
            { open: '++O~~', close: '++', className: 'gel-hlstrike-chip gel-aero-orange' },
            { open: '++GL~~', close: '++', className: 'gel-hlstrike-chip gel-aero-gold' },
            { open: '++Y~~', close: '++', className: 'gel-hlstrike-chip gel-aero-yellow' },
            { open: '++L~~', close: '++', className: 'gel-hlstrike-chip gel-aero-lime' },
            { open: '++G~~', close: '++', className: 'gel-hlstrike-chip gel-aero-green' },
            { open: '++TU~~', close: '++', className: 'gel-hlstrike-chip gel-aero-turquoise' },
            { open: '++T~~', close: '++', className: 'gel-hlstrike-chip gel-aero-teal' },
            { open: '++C~~', close: '++', className: 'gel-hlstrike-chip gel-aero-cyan' },
            { open: '++B~~', close: '++', className: 'gel-hlstrike-chip gel-aero-blue' },
            { open: '++PR~~', close: '++', className: 'gel-hlstrike-chip gel-aero-purple' },
            { open: '++PK~~', close: '++', className: 'gel-hlstrike-chip gel-aero-pink' },
            { open: '++W~~', close: '++', className: 'gel-hlstrike-chip gel-aero-white' },
            { open: '++FG~~', close: '++', className: 'gel-hlstrike-chip gel-aero-fog' },
            { open: '++SL~~', close: '++', className: 'gel-hlstrike-chip gel-aero-slate' },
            { open: '++BK~~', close: '++', className: 'gel-hlstrike-chip gel-aero-black' },
            { open: '++R^^', close: '++', className: 'gel-hldots-chip gel-aero-red' },
            { open: '++O^^', close: '++', className: 'gel-hldots-chip gel-aero-orange' },
            { open: '++GL^^', close: '++', className: 'gel-hldots-chip gel-aero-gold' },
            { open: '++Y^^', close: '++', className: 'gel-hldots-chip gel-aero-yellow' },
            { open: '++L^^', close: '++', className: 'gel-hldots-chip gel-aero-lime' },
            { open: '++G^^', close: '++', className: 'gel-hldots-chip gel-aero-green' },
            { open: '++TU^^', close: '++', className: 'gel-hldots-chip gel-aero-turquoise' },
            { open: '++T^^', close: '++', className: 'gel-hldots-chip gel-aero-teal' },
            { open: '++C^^', close: '++', className: 'gel-hldots-chip gel-aero-cyan' },
            { open: '++B^^', close: '++', className: 'gel-hldots-chip gel-aero-blue' },
            { open: '++PR^^', close: '++', className: 'gel-hldots-chip gel-aero-purple' },
            { open: '++PK^^', close: '++', className: 'gel-hldots-chip gel-aero-pink' },
            { open: '++W^^', close: '++', className: 'gel-hldots-chip gel-aero-white' },
            { open: '++FG^^', close: '++', className: 'gel-hldots-chip gel-aero-fog' },
            { open: '++SL^^', close: '++', className: 'gel-hldots-chip gel-aero-slate' },
            { open: '++BK^^', close: '++', className: 'gel-hldots-chip gel-aero-black' },
            { open: '++R!!', close: '++', className: 'gel-hlfade-chip gel-aero-red' },
            { open: '++O!!', close: '++', className: 'gel-hlfade-chip gel-aero-orange' },
            { open: '++GL!!', close: '++', className: 'gel-hlfade-chip gel-aero-gold' },
            { open: '++Y!!', close: '++', className: 'gel-hlfade-chip gel-aero-yellow' },
            { open: '++L!!', close: '++', className: 'gel-hlfade-chip gel-aero-lime' },
            { open: '++G!!', close: '++', className: 'gel-hlfade-chip gel-aero-green' },
            { open: '++TU!!', close: '++', className: 'gel-hlfade-chip gel-aero-turquoise' },
            { open: '++T!!', close: '++', className: 'gel-hlfade-chip gel-aero-teal' },
            { open: '++C!!', close: '++', className: 'gel-hlfade-chip gel-aero-cyan' },
            { open: '++B!!', close: '++', className: 'gel-hlfade-chip gel-aero-blue' },
            { open: '++PR!!', close: '++', className: 'gel-hlfade-chip gel-aero-purple' },
            { open: '++PK!!', close: '++', className: 'gel-hlfade-chip gel-aero-pink' },
            { open: '++W!!', close: '++', className: 'gel-hlfade-chip gel-aero-white' },
            { open: '++FG!!', close: '++', className: 'gel-hlfade-chip gel-aero-fog' },
            { open: '++SL!!', close: '++', className: 'gel-hlfade-chip gel-aero-slate' },
            { open: '++BK!!', close: '++', className: 'gel-hlfade-chip gel-aero-black' },
            { open: '++R%%', close: '++', className: 'gel-hlchalk-chip gel-aero-red' },
            { open: '++O%%', close: '++', className: 'gel-hlchalk-chip gel-aero-orange' },
            { open: '++GL%%', close: '++', className: 'gel-hlchalk-chip gel-aero-gold' },
            { open: '++Y%%', close: '++', className: 'gel-hlchalk-chip gel-aero-yellow' },
            { open: '++L%%', close: '++', className: 'gel-hlchalk-chip gel-aero-lime' },
            { open: '++G%%', close: '++', className: 'gel-hlchalk-chip gel-aero-green' },
            { open: '++TU%%', close: '++', className: 'gel-hlchalk-chip gel-aero-turquoise' },
            { open: '++T%%', close: '++', className: 'gel-hlchalk-chip gel-aero-teal' },
            { open: '++C%%', close: '++', className: 'gel-hlchalk-chip gel-aero-cyan' },
            { open: '++B%%', close: '++', className: 'gel-hlchalk-chip gel-aero-blue' },
            { open: '++PR%%', close: '++', className: 'gel-hlchalk-chip gel-aero-purple' },
            { open: '++PK%%', close: '++', className: 'gel-hlchalk-chip gel-aero-pink' },
            { open: '++W%%', close: '++', className: 'gel-hlchalk-chip gel-aero-white' },
            { open: '++FG%%', close: '++', className: 'gel-hlchalk-chip gel-aero-fog' },
            { open: '++SL%%', close: '++', className: 'gel-hlchalk-chip gel-aero-slate' },
            { open: '++BK%%', close: '++', className: 'gel-hlchalk-chip gel-aero-black' },
            // Gel highlights, the Annotator's first three tools, in its 13 colors: #R#text## highlights,
            // #R#text#_ is the gel underline and #R#text#~ the gel strike (checked before the #R#chip# ones)!
            ...[['R', 'red'], ['O', 'orange'], ['GL', 'gold'], ['Y', 'yellow'], ['L', 'lime'], ['G', 'green'], ['TU', 'turquoise'],
                ['T', 'teal'], ['C', 'cyan'], ['B', 'blue'], ['PR', 'purple'], ['PK', 'pink'], ['SL', 'slate']].flatMap(([k, c]) => [
                { open: '#' + k + '#', close: '##', tagName: 'mark', className: 'an-hl an-hl-' + c },
                { open: '#' + k + '#', close: '#_', tagName: 'mark', className: 'an-hl an-hl-' + c + ' an-s-ul' },
                { open: '#' + k + '#', close: '#~', tagName: 'mark', className: 'an-hl an-hl-' + c + ' an-s-st' },
                { open: '#' + k + '#', close: '#=', tagName: 'mark', className: 'an-hl an-hl-' + c + ' an-s-bx' },
                { open: '#' + k + '#', close: '#]', tagName: 'mark', className: 'an-hl an-hl-' + c + ' an-s-cb' },
                { open: '#' + k + '#', close: '#[', tagName: 'mark', className: 'an-hl an-hl-' + c + ' an-s-br' },
                { open: '#' + k + '#', close: '#>', tagName: 'mark', className: 'an-hl an-hl-' + c + ' an-s-gu' },
                { open: '#' + k + '#', close: '#[[', tagName: 'mark', className: 'an-hl an-hl-' + c + ' an-s-db' },
                { open: '#' + k + '#', close: '#-', tagName: 'mark', className: 'an-hl an-hl-' + c + ' an-s-sl' },
                { open: '#' + k + '(', close: ')', tagName: 'mark', className: 'an-hl an-hl-' + c + ' an-s-ink' },
                // every other Annotate style by name: #R.halo(text), #B.neon(text), #Y.marker(text)...
                ...[["marker"," an-s-mk"],["glow"," an-s-gl"],["lasso"," an-s-ls"],["halo"," an-s-ha"],["spotlight"," an-s-gf"],["accent"," an-s-ga"],["bubble"," an-s-gb"],["dusk"," an-s-dk"],["prism"," an-s-pr"],["complement"," an-s-cm"],["ticket"," an-s-tk"],["neon"," an-s-nn"],["stamp"," an-s-sm"],["washi"," an-s-tp"],["checker"," an-s-ck"],["halftone"," an-s-ht"],["aurora"," an-s-au"],["mild"," an-s-ml"],["wrap"," an-s-gw"],["belt"," an-s-bt"],["bucket"," an-s-bk"],["torpedo"," an-s-tr"],["bottle"," an-s-bo"],["packet"," an-s-pk"],["capsule"," an-s-cs"],["frost"," an-s-fr"],["pixel"," an-s-px"],["flag"," an-s-fl"],["gem"," an-s-gm"],["half"," an-s-hf"],["sweep"," an-s-sw"],["pop"," an-s-po"],["tick"," an-s-tc"],["hatch"," an-s-hc"],["grid"," an-s-gr"],["dashbox"," an-s-dx"],["stitch"," an-s-sh"],["squiggle"," an-s-sq"],["double"," an-s-dl"],["spot"," an-s-sp"],["leaf"," an-s-lf"],["underbar"," an-s-ub"],["overbar"," an-s-ob"],["zigzag"," an-s-zz"],["dotted"," an-s-dt"],["sunken"," an-s-sk"],["glass"," an-s-gs"],["pinstripe"," an-s-pn"],["band"," an-s-bn"],["misprint"," an-s-mp"],["ring"," an-s-rg"],["dashline"," an-s-dn"],["weave"," an-s-wv"],["todo"," an-s-td"],["question"," an-s-qn"],["idea"," an-s-id"],["warning"," an-s-wn"],["source"," an-s-sn"],["done"," an-s-dd"],["important"," an-s-ip"],["note"," an-s-nt"],["grain"," an-s-gn"],["linen"," an-s-ln"],["crosshatch"," an-s-xh"],["fade"," an-s-fd"],["speckle"," an-s-sx"],["corrugated"," an-s-cg"],["terrazzo"," an-s-tz"],["pastel"," an-s-pt"],["electric"," an-s-el"],["hipen"," an-s-hp"],["vintage"," an-s-vt"],["midnight"," an-s-mn"],["circle"," an-s-ci"],["scribble"," an-s-sb"],["doubleunder"," an-s-du"],["bracketspan"," an-s-bs"],["pill"," an-s-pl"],["slant"," an-s-sv"],["chisel"," an-s-ch"],["fatmarker"," an-s-fm"],["drybrush"," an-s-dr"],["crayon"," an-s-cr"],["watercolor"," an-s-wc"],["pencil"," an-s-pc"],["chalk"," an-s-cl"],["felt"," an-s-ft"],["lacquer"," an-s-lq"],["papercut"," an-s-pp"]].map(([name, cls]) => ({ open: '#' + k + '.' + name + '(', close: ')', tagName: 'mark', className: 'an-hl an-hl-' + c + cls })),
            ]),
            { open: '=Y=',  close: '=Y=',  className: 'gel-orb gel-y' },
            { open: '=R=',  close: '=R=',  className: 'gel-orb gel-r' },
            { open: '=G=',  close: '=G=',  className: 'gel-orb gel-g' },
            { open: '=C=',  close: '=C=',  className: 'gel-orb gel-c' },
            { open: '=B=',  close: '=B=',  className: 'gel-orb gel-b' },
            { open: '=V=',  close: '=V=',  className: 'gel-orb gel-v' },
            { open: '=P=',  close: '=P=',  className: 'gel-orb gel-p' },
            { open: '=O=',  close: '=O=',  className: 'gel-orb gel-o' },
            { open: '=MG=', close: '=MG=', className: 'gel-orb gel-mg' },
            { open: '=LM=', close: '=LM=', className: 'gel-orb gel-lm' },
            { open: '=AQ=', close: '=AQ=', className: 'gel-orb gel-aq' },
            { open: '=SL=', close: '=SL=', className: 'gel-orb gel-sl' },
            { open: ';RU;', close: ';RU;', className: 'gel-stone gel-st-ru' },
            { open: ';CN;', close: ';CN;', className: 'gel-stone gel-st-cn' },
            { open: ';AM;', close: ';AM;', className: 'gel-stone gel-st-am' },
            { open: ';CT;', close: ';CT;', className: 'gel-stone gel-st-ct' },
            { open: ';PD;', close: ';PD;', className: 'gel-stone gel-st-pd' },
            { open: ';EM;', close: ';EM;', className: 'gel-stone gel-st-em' },
            { open: ';JD;', close: ';JD;', className: 'gel-stone gel-st-jd' },
            { open: ';TQ;', close: ';TQ;', className: 'gel-stone gel-st-tq' },
            { open: ';TZ;', close: ';TZ;', className: 'gel-stone gel-st-tz' },
            { open: ';SP;', close: ';SP;', className: 'gel-stone gel-st-sp' },
            { open: ';LP;', close: ';LP;', className: 'gel-stone gel-st-lp' },
            { open: ';AT;', close: ';AT;', className: 'gel-stone gel-st-at' },
            { open: ';RQ;', close: ';RQ;', className: 'gel-stone gel-st-rq' },
            { open: ';OX;', close: ';OX;', className: 'gel-stone gel-st-ox' },
            
            { open: '&&',    close: '&&',    className: 'spark-text' },
            { open: '&',     close: '&',     className: 'sparklet-text', hug: true },
            { open: '*sp(',  close: ')',     className: 'kd-spoiler' },
            { open: '~CPR~', close: '~CPR~', className: 'mkt-cp-red' },
            { open: '~CPO~', close: '~CPO~', className: 'mkt-cp-orange' },
            { open: '~CPA~', close: '~CPA~', className: 'mkt-cp-amber' },
            { open: '~CPY~', close: '~CPY~', className: 'mkt-cp-yellow' },
            { open: '~CPL~', close: '~CPL~', className: 'mkt-cp-lime' },
            { open: '~CPG~', close: '~CPG~', className: 'mkt-cp-green' },
            { open: '~CPE~', close: '~CPE~', className: 'mkt-cp-emerald' },
            { open: '~CPT~', close: '~CPT~', className: 'mkt-cp-teal' },
            { open: '~CPC~', close: '~CPC~', className: 'mkt-cp-cyan' },
            { open: '~CPS~', close: '~CPS~', className: 'mkt-cp-sky' },
            { open: '~CPB~', close: '~CPB~', className: 'mkt-cp-blue' },
            { open: '~CPI~', close: '~CPI~', className: 'mkt-cp-indigo' },
            { open: '~CPV~', close: '~CPV~', className: 'mkt-cp-violet' },
            { open: '~CPF~', close: '~CPF~', className: 'mkt-cp-fuchsia' },
            { open: '~CPP~', close: '~CPP~', className: 'mkt-cp-pink' },
            { open: '~CPQ~', close: '~CPQ~', className: 'mkt-cp-slate' },
            
            { open: '~G~', close: '~G~', className: 'gel-green-flash' },
            { open: '~U~', close: '~U~', className: 'liquid-underline' },
            { open: '~B~', close: '~B~', className: 'glossy-border-badge' },
            { open: '~S~', close: '~S~', className: 'cyber-glow-spark' },
            { open: '~L~',  close: '~L~',  className: 'liquid-text-glow' },
            { open: '~M~',  close: '~M~',  className: 'reflected-text-block', isMirror: true },
            { open: '~E~',  close: '~E~',  className: 'embossed-glass-text' },
            { open: '~W~',  close: '~W~',  className: 'kinetic-wave-text', isWave: true },
            
            { open: '`',    close: '`',    tagName: 'code' },
            { open: '**',   close: '**',   tagName: 'strong' },
            { open: '*',    close: '*',    tagName: 'em', isItalic: true },
            
            // Tag Chips: !#R#text# (a Bubble Chip cousin shaped like a luggage tag, in the 16 Bubble Chip colors; !#A# is the old aqua, now cyan)
            { open: '!#R#', close: '#', className: 'aero-tag-chip tag-chip-r' },
            { open: '!#O#', close: '#', className: 'aero-tag-chip tag-chip-o' },
            { open: '!#GL#', close: '#', className: 'aero-tag-chip tag-chip-gl' },
            { open: '!#Y#', close: '#', className: 'aero-tag-chip tag-chip-y' },
            { open: '!#L#', close: '#', className: 'aero-tag-chip tag-chip-l' },
            { open: '!#G#', close: '#', className: 'aero-tag-chip tag-chip-g' },
            { open: '!#TU#', close: '#', className: 'aero-tag-chip tag-chip-tu' },
            { open: '!#T#', close: '#', className: 'aero-tag-chip tag-chip-t' },
            { open: '!#C#', close: '#', className: 'aero-tag-chip tag-chip-c' },
            { open: '!#B#', close: '#', className: 'aero-tag-chip tag-chip-b' },
            { open: '!#PR#', close: '#', className: 'aero-tag-chip tag-chip-pr' },
            { open: '!#PK#', close: '#', className: 'aero-tag-chip tag-chip-pk' },
            { open: '!#W#', close: '#', className: 'aero-tag-chip tag-chip-w' },
            { open: '!#FG#', close: '#', className: 'aero-tag-chip tag-chip-fg' },
            { open: '!#SL#', close: '#', className: 'aero-tag-chip tag-chip-sl' },
            { open: '!#BK#', close: '#', className: 'aero-tag-chip tag-chip-bk' },
            { open: '!#A#', close: '#', className: 'aero-tag-chip tag-chip-a' },

            { open: '#C#', close: '#', className: 'gel-bubble-chip gel-chip-cyan' },
            { open: '#O#', close: '#', className: 'gel-bubble-chip gel-chip-orange' },
            { open: '#G#', close: '#', className: 'gel-bubble-chip gel-chip-green' },
            { open: '#R#', close: '#', className: 'gel-bubble-chip gel-chip-red' },
            { open: '#PR#', close: '#', className: 'gel-bubble-chip gel-chip-purple' },
            { open: '#PK#', close: '#', className: 'gel-bubble-chip gel-chip-pink' },
            { open: '#Y#', close: '#', className: 'gel-bubble-chip gel-chip-yellow' },
            { open: '#B#', close: '#', className: 'gel-bubble-chip gel-chip-blue' },
            { open: '#L#', close: '#', className: 'gel-bubble-chip gel-chip-lime' },
            { open: '#T#', close: '#', className: 'gel-bubble-chip gel-chip-teal' },
            { open: '#GL#', close: '#', className: 'gel-bubble-chip gel-chip-gold' },
            { open: '#SL#', close: '#', className: 'gel-bubble-chip gel-chip-slate' },
            { open: '#W#', close: '#', className: 'gel-bubble-chip gel-chip-white' },
            { open: '#BK#', close: '#', className: 'gel-bubble-chip gel-chip-black' },
            { open: '#FG#', close: '#', className: 'gel-bubble-chip gel-chip-fog' },
            { open: '#TU#', close: '#', className: 'gel-bubble-chip gel-chip-turquoise' },
            // Gel Tabs: #^R^text^ (another Bubble Chip cousin, same 16 colors!)
            { open: '#^R^', close: '^', className: 'gel-tab-chip gel-tab-red' },
            { open: '#^O^', close: '^', className: 'gel-tab-chip gel-tab-orange' },
            { open: '#^GL^', close: '^', className: 'gel-tab-chip gel-tab-gold' },
            { open: '#^Y^', close: '^', className: 'gel-tab-chip gel-tab-yellow' },
            { open: '#^L^', close: '^', className: 'gel-tab-chip gel-tab-lime' },
            { open: '#^G^', close: '^', className: 'gel-tab-chip gel-tab-green' },
            { open: '#^TU^', close: '^', className: 'gel-tab-chip gel-tab-turquoise' },
            { open: '#^T^', close: '^', className: 'gel-tab-chip gel-tab-teal' },
            { open: '#^C^', close: '^', className: 'gel-tab-chip gel-tab-cyan' },
            { open: '#^B^', close: '^', className: 'gel-tab-chip gel-tab-blue' },
            { open: '#^PR^', close: '^', className: 'gel-tab-chip gel-tab-purple' },
            { open: '#^PK^', close: '^', className: 'gel-tab-chip gel-tab-pink' },
            { open: '#^W^', close: '^', className: 'gel-tab-chip gel-tab-white' },
            { open: '#^FG^', close: '^', className: 'gel-tab-chip gel-tab-fog' },
            { open: '#^SL^', close: '^', className: 'gel-tab-chip gel-tab-slate' },
            { open: '#^BK^', close: '^', className: 'gel-tab-chip gel-tab-black' },
            // Gel Drops: #+R+text+ (another Bubble Chip cousin, same 16 colors!)
            { open: '#+R+', close: '+', className: 'gel-drop-chip gel-drop-red' },
            { open: '#+O+', close: '+', className: 'gel-drop-chip gel-drop-orange' },
            { open: '#+GL+', close: '+', className: 'gel-drop-chip gel-drop-gold' },
            { open: '#+Y+', close: '+', className: 'gel-drop-chip gel-drop-yellow' },
            { open: '#+L+', close: '+', className: 'gel-drop-chip gel-drop-lime' },
            { open: '#+G+', close: '+', className: 'gel-drop-chip gel-drop-green' },
            { open: '#+TU+', close: '+', className: 'gel-drop-chip gel-drop-turquoise' },
            { open: '#+T+', close: '+', className: 'gel-drop-chip gel-drop-teal' },
            { open: '#+C+', close: '+', className: 'gel-drop-chip gel-drop-cyan' },
            { open: '#+B+', close: '+', className: 'gel-drop-chip gel-drop-blue' },
            { open: '#+PR+', close: '+', className: 'gel-drop-chip gel-drop-purple' },
            { open: '#+PK+', close: '+', className: 'gel-drop-chip gel-drop-pink' },
            { open: '#+W+', close: '+', className: 'gel-drop-chip gel-drop-white' },
            { open: '#+FG+', close: '+', className: 'gel-drop-chip gel-drop-fog' },
            { open: '#+SL+', close: '+', className: 'gel-drop-chip gel-drop-slate' },
            { open: '#+BK+', close: '+', className: 'gel-drop-chip gel-drop-black' },
            // Gel Splits: #:R:text: (another Bubble Chip cousin, same 16 colors!)
            { open: '#:R:', close: ':', className: 'gel-split-chip gel-split-red' },
            { open: '#:O:', close: ':', className: 'gel-split-chip gel-split-orange' },
            { open: '#:GL:', close: ':', className: 'gel-split-chip gel-split-gold' },
            { open: '#:Y:', close: ':', className: 'gel-split-chip gel-split-yellow' },
            { open: '#:L:', close: ':', className: 'gel-split-chip gel-split-lime' },
            { open: '#:G:', close: ':', className: 'gel-split-chip gel-split-green' },
            { open: '#:TU:', close: ':', className: 'gel-split-chip gel-split-turquoise' },
            { open: '#:T:', close: ':', className: 'gel-split-chip gel-split-teal' },
            { open: '#:C:', close: ':', className: 'gel-split-chip gel-split-cyan' },
            { open: '#:B:', close: ':', className: 'gel-split-chip gel-split-blue' },
            { open: '#:PR:', close: ':', className: 'gel-split-chip gel-split-purple' },
            { open: '#:PK:', close: ':', className: 'gel-split-chip gel-split-pink' },
            { open: '#:W:', close: ':', className: 'gel-split-chip gel-split-white' },
            { open: '#:FG:', close: ':', className: 'gel-split-chip gel-split-fog' },
            { open: '#:SL:', close: ':', className: 'gel-split-chip gel-split-slate' },
            { open: '#:BK:', close: ':', className: 'gel-split-chip gel-split-black' },
            // Gel Lenses: #;R;text; (another Bubble Chip cousin, same 16 colors!)
            { open: '#;R;', close: ';', className: 'gel-lens-chip gel-lens-red' },
            { open: '#;O;', close: ';', className: 'gel-lens-chip gel-lens-orange' },
            { open: '#;GL;', close: ';', className: 'gel-lens-chip gel-lens-gold' },
            { open: '#;Y;', close: ';', className: 'gel-lens-chip gel-lens-yellow' },
            { open: '#;L;', close: ';', className: 'gel-lens-chip gel-lens-lime' },
            { open: '#;G;', close: ';', className: 'gel-lens-chip gel-lens-green' },
            { open: '#;TU;', close: ';', className: 'gel-lens-chip gel-lens-turquoise' },
            { open: '#;T;', close: ';', className: 'gel-lens-chip gel-lens-teal' },
            { open: '#;C;', close: ';', className: 'gel-lens-chip gel-lens-cyan' },
            { open: '#;B;', close: ';', className: 'gel-lens-chip gel-lens-blue' },
            { open: '#;PR;', close: ';', className: 'gel-lens-chip gel-lens-purple' },
            { open: '#;PK;', close: ';', className: 'gel-lens-chip gel-lens-pink' },
            { open: '#;W;', close: ';', className: 'gel-lens-chip gel-lens-white' },
            { open: '#;FG;', close: ';', className: 'gel-lens-chip gel-lens-fog' },
            { open: '#;SL;', close: ';', className: 'gel-lens-chip gel-lens-slate' },
            { open: '#;BK;', close: ';', className: 'gel-lens-chip gel-lens-black' },
            { open: '#/R/', close: '/', className: 'jelly-chip jelly-red' },
            { open: '#/O/', close: '/', className: 'jelly-chip jelly-orange' },
            { open: '#/GL/', close: '/', className: 'jelly-chip jelly-gold' },
            { open: '#/Y/', close: '/', className: 'jelly-chip jelly-yellow' },
            { open: '#/L/', close: '/', className: 'jelly-chip jelly-lime' },
            { open: '#/G/', close: '/', className: 'jelly-chip jelly-green' },
            { open: '#/TU/', close: '/', className: 'jelly-chip jelly-turquoise' },
            { open: '#/T/', close: '/', className: 'jelly-chip jelly-teal' },
            { open: '#/C/', close: '/', className: 'jelly-chip jelly-cyan' },
            { open: '#/B/', close: '/', className: 'jelly-chip jelly-blue' },
            { open: '#/PR/', close: '/', className: 'jelly-chip jelly-purple' },
            { open: '#/PK/', close: '/', className: 'jelly-chip jelly-pink' },
            { open: '#/W/', close: '/', className: 'jelly-chip jelly-white' },
            { open: '#/FG/', close: '/', className: 'jelly-chip jelly-fog' },
            { open: '#/SL/', close: '/', className: 'jelly-chip jelly-slate' },
            { open: '#/BK/', close: '/', className: 'jelly-chip jelly-black' },
            { open: '#/R=', close: '=', className: 'gel-jbean-chip jx-red' },
            { open: '#/O=', close: '=', className: 'gel-jbean-chip jx-orange' },
            { open: '#/GL=', close: '=', className: 'gel-jbean-chip jx-gold' },
            { open: '#/Y=', close: '=', className: 'gel-jbean-chip jx-yellow' },
            { open: '#/L=', close: '=', className: 'gel-jbean-chip jx-lime' },
            { open: '#/G=', close: '=', className: 'gel-jbean-chip jx-green' },
            { open: '#/TU=', close: '=', className: 'gel-jbean-chip jx-turquoise' },
            { open: '#/T=', close: '=', className: 'gel-jbean-chip jx-teal' },
            { open: '#/C=', close: '=', className: 'gel-jbean-chip jx-cyan' },
            { open: '#/B=', close: '=', className: 'gel-jbean-chip jx-blue' },
            { open: '#/PR=', close: '=', className: 'gel-jbean-chip jx-purple' },
            { open: '#/PK=', close: '=', className: 'gel-jbean-chip jx-pink' },
            { open: '#/W=', close: '=', className: 'gel-jbean-chip jx-white' },
            { open: '#/FG=', close: '=', className: 'gel-jbean-chip jx-fog' },
            { open: '#/SL=', close: '=', className: 'gel-jbean-chip jx-slate' },
            { open: '#/BK=', close: '=', className: 'gel-jbean-chip jx-black' },
            { open: '#/R~', close: '~', className: 'gel-gummy-chip jx-red' },
            { open: '#/O~', close: '~', className: 'gel-gummy-chip jx-orange' },
            { open: '#/GL~', close: '~', className: 'gel-gummy-chip jx-gold' },
            { open: '#/Y~', close: '~', className: 'gel-gummy-chip jx-yellow' },
            { open: '#/L~', close: '~', className: 'gel-gummy-chip jx-lime' },
            { open: '#/G~', close: '~', className: 'gel-gummy-chip jx-green' },
            { open: '#/TU~', close: '~', className: 'gel-gummy-chip jx-turquoise' },
            { open: '#/T~', close: '~', className: 'gel-gummy-chip jx-teal' },
            { open: '#/C~', close: '~', className: 'gel-gummy-chip jx-cyan' },
            { open: '#/B~', close: '~', className: 'gel-gummy-chip jx-blue' },
            { open: '#/PR~', close: '~', className: 'gel-gummy-chip jx-purple' },
            { open: '#/PK~', close: '~', className: 'gel-gummy-chip jx-pink' },
            { open: '#/W~', close: '~', className: 'gel-gummy-chip jx-white' },
            { open: '#/FG~', close: '~', className: 'gel-gummy-chip jx-fog' },
            { open: '#/SL~', close: '~', className: 'gel-gummy-chip jx-slate' },
            { open: '#/BK~', close: '~', className: 'gel-gummy-chip jx-black' },
            { open: '#/R+', close: '+', className: 'gel-jlayer-chip jx-red' },
            { open: '#/O+', close: '+', className: 'gel-jlayer-chip jx-orange' },
            { open: '#/GL+', close: '+', className: 'gel-jlayer-chip jx-gold' },
            { open: '#/Y+', close: '+', className: 'gel-jlayer-chip jx-yellow' },
            { open: '#/L+', close: '+', className: 'gel-jlayer-chip jx-lime' },
            { open: '#/G+', close: '+', className: 'gel-jlayer-chip jx-green' },
            { open: '#/TU+', close: '+', className: 'gel-jlayer-chip jx-turquoise' },
            { open: '#/T+', close: '+', className: 'gel-jlayer-chip jx-teal' },
            { open: '#/C+', close: '+', className: 'gel-jlayer-chip jx-cyan' },
            { open: '#/B+', close: '+', className: 'gel-jlayer-chip jx-blue' },
            { open: '#/PR+', close: '+', className: 'gel-jlayer-chip jx-purple' },
            { open: '#/PK+', close: '+', className: 'gel-jlayer-chip jx-pink' },
            { open: '#/W+', close: '+', className: 'gel-jlayer-chip jx-white' },
            { open: '#/FG+', close: '+', className: 'gel-jlayer-chip jx-fog' },
            { open: '#/SL+', close: '+', className: 'gel-jlayer-chip jx-slate' },
            { open: '#/BK+', close: '+', className: 'gel-jlayer-chip jx-black' },
            { open: '#/R^', close: '^', className: 'gel-jcube-chip jx-red' },
            { open: '#/O^', close: '^', className: 'gel-jcube-chip jx-orange' },
            { open: '#/GL^', close: '^', className: 'gel-jcube-chip jx-gold' },
            { open: '#/Y^', close: '^', className: 'gel-jcube-chip jx-yellow' },
            { open: '#/L^', close: '^', className: 'gel-jcube-chip jx-lime' },
            { open: '#/G^', close: '^', className: 'gel-jcube-chip jx-green' },
            { open: '#/TU^', close: '^', className: 'gel-jcube-chip jx-turquoise' },
            { open: '#/T^', close: '^', className: 'gel-jcube-chip jx-teal' },
            { open: '#/C^', close: '^', className: 'gel-jcube-chip jx-cyan' },
            { open: '#/B^', close: '^', className: 'gel-jcube-chip jx-blue' },
            { open: '#/PR^', close: '^', className: 'gel-jcube-chip jx-purple' },
            { open: '#/PK^', close: '^', className: 'gel-jcube-chip jx-pink' },
            { open: '#/W^', close: '^', className: 'gel-jcube-chip jx-white' },
            { open: '#/FG^', close: '^', className: 'gel-jcube-chip jx-fog' },
            { open: '#/SL^', close: '^', className: 'gel-jcube-chip jx-slate' },
            { open: '#/BK^', close: '^', className: 'gel-jcube-chip jx-black' },
            { open: '#/R%', close: '%', className: 'gel-jfruit-chip jx-red' },
            { open: '#/O%', close: '%', className: 'gel-jfruit-chip jx-orange' },
            { open: '#/GL%', close: '%', className: 'gel-jfruit-chip jx-gold' },
            { open: '#/Y%', close: '%', className: 'gel-jfruit-chip jx-yellow' },
            { open: '#/L%', close: '%', className: 'gel-jfruit-chip jx-lime' },
            { open: '#/G%', close: '%', className: 'gel-jfruit-chip jx-green' },
            { open: '#/TU%', close: '%', className: 'gel-jfruit-chip jx-turquoise' },
            { open: '#/T%', close: '%', className: 'gel-jfruit-chip jx-teal' },
            { open: '#/C%', close: '%', className: 'gel-jfruit-chip jx-cyan' },
            { open: '#/B%', close: '%', className: 'gel-jfruit-chip jx-blue' },
            { open: '#/PR%', close: '%', className: 'gel-jfruit-chip jx-purple' },
            { open: '#/PK%', close: '%', className: 'gel-jfruit-chip jx-pink' },
            { open: '#/W%', close: '%', className: 'gel-jfruit-chip jx-white' },
            { open: '#/FG%', close: '%', className: 'gel-jfruit-chip jx-fog' },
            { open: '#/SL%', close: '%', className: 'gel-jfruit-chip jx-slate' },
            { open: '#/BK%', close: '%', className: 'gel-jfruit-chip jx-black' },
            { open: '#/R!', close: '!', className: 'gel-jdrop-chip jx-red' },
            { open: '#/O!', close: '!', className: 'gel-jdrop-chip jx-orange' },
            { open: '#/GL!', close: '!', className: 'gel-jdrop-chip jx-gold' },
            { open: '#/Y!', close: '!', className: 'gel-jdrop-chip jx-yellow' },
            { open: '#/L!', close: '!', className: 'gel-jdrop-chip jx-lime' },
            { open: '#/G!', close: '!', className: 'gel-jdrop-chip jx-green' },
            { open: '#/TU!', close: '!', className: 'gel-jdrop-chip jx-turquoise' },
            { open: '#/T!', close: '!', className: 'gel-jdrop-chip jx-teal' },
            { open: '#/C!', close: '!', className: 'gel-jdrop-chip jx-cyan' },
            { open: '#/B!', close: '!', className: 'gel-jdrop-chip jx-blue' },
            { open: '#/PR!', close: '!', className: 'gel-jdrop-chip jx-purple' },
            { open: '#/PK!', close: '!', className: 'gel-jdrop-chip jx-pink' },
            { open: '#/W!', close: '!', className: 'gel-jdrop-chip jx-white' },
            { open: '#/FG!', close: '!', className: 'gel-jdrop-chip jx-fog' },
            { open: '#/SL!', close: '!', className: 'gel-jdrop-chip jx-slate' },
            { open: '#/BK!', close: '!', className: 'gel-jdrop-chip jx-black' },
            { open: '#/R?', close: '?', className: 'gel-jswirl-chip jx-red' },
            { open: '#/O?', close: '?', className: 'gel-jswirl-chip jx-orange' },
            { open: '#/GL?', close: '?', className: 'gel-jswirl-chip jx-gold' },
            { open: '#/Y?', close: '?', className: 'gel-jswirl-chip jx-yellow' },
            { open: '#/L?', close: '?', className: 'gel-jswirl-chip jx-lime' },
            { open: '#/G?', close: '?', className: 'gel-jswirl-chip jx-green' },
            { open: '#/TU?', close: '?', className: 'gel-jswirl-chip jx-turquoise' },
            { open: '#/T?', close: '?', className: 'gel-jswirl-chip jx-teal' },
            { open: '#/C?', close: '?', className: 'gel-jswirl-chip jx-cyan' },
            { open: '#/B?', close: '?', className: 'gel-jswirl-chip jx-blue' },
            { open: '#/PR?', close: '?', className: 'gel-jswirl-chip jx-purple' },
            { open: '#/PK?', close: '?', className: 'gel-jswirl-chip jx-pink' },
            { open: '#/W?', close: '?', className: 'gel-jswirl-chip jx-white' },
            { open: '#/FG?', close: '?', className: 'gel-jswirl-chip jx-fog' },
            { open: '#/SL?', close: '?', className: 'gel-jswirl-chip jx-slate' },
            { open: '#/BK?', close: '?', className: 'gel-jswirl-chip jx-black' },
            { open: '#/R#', close: '#', className: 'gel-jtart-chip jx-red' },
            { open: '#/O#', close: '#', className: 'gel-jtart-chip jx-orange' },
            { open: '#/GL#', close: '#', className: 'gel-jtart-chip jx-gold' },
            { open: '#/Y#', close: '#', className: 'gel-jtart-chip jx-yellow' },
            { open: '#/L#', close: '#', className: 'gel-jtart-chip jx-lime' },
            { open: '#/G#', close: '#', className: 'gel-jtart-chip jx-green' },
            { open: '#/TU#', close: '#', className: 'gel-jtart-chip jx-turquoise' },
            { open: '#/T#', close: '#', className: 'gel-jtart-chip jx-teal' },
            { open: '#/C#', close: '#', className: 'gel-jtart-chip jx-cyan' },
            { open: '#/B#', close: '#', className: 'gel-jtart-chip jx-blue' },
            { open: '#/PR#', close: '#', className: 'gel-jtart-chip jx-purple' },
            { open: '#/PK#', close: '#', className: 'gel-jtart-chip jx-pink' },
            { open: '#/W#', close: '#', className: 'gel-jtart-chip jx-white' },
            { open: '#/FG#', close: '#', className: 'gel-jtart-chip jx-fog' },
            { open: '#/SL#', close: '#', className: 'gel-jtart-chip jx-slate' },
            { open: '#/BK#', close: '#', className: 'gel-jtart-chip jx-black' },
            { open: '#/R-', close: '-', className: 'gel-jwobble-chip jx-red' },
            { open: '#/O-', close: '-', className: 'gel-jwobble-chip jx-orange' },
            { open: '#/GL-', close: '-', className: 'gel-jwobble-chip jx-gold' },
            { open: '#/Y-', close: '-', className: 'gel-jwobble-chip jx-yellow' },
            { open: '#/L-', close: '-', className: 'gel-jwobble-chip jx-lime' },
            { open: '#/G-', close: '-', className: 'gel-jwobble-chip jx-green' },
            { open: '#/TU-', close: '-', className: 'gel-jwobble-chip jx-turquoise' },
            { open: '#/T-', close: '-', className: 'gel-jwobble-chip jx-teal' },
            { open: '#/C-', close: '-', className: 'gel-jwobble-chip jx-cyan' },
            { open: '#/B-', close: '-', className: 'gel-jwobble-chip jx-blue' },
            { open: '#/PR-', close: '-', className: 'gel-jwobble-chip jx-purple' },
            { open: '#/PK-', close: '-', className: 'gel-jwobble-chip jx-pink' },
            { open: '#/W-', close: '-', className: 'gel-jwobble-chip jx-white' },
            { open: '#/FG-', close: '-', className: 'gel-jwobble-chip jx-fog' },
            { open: '#/SL-', close: '-', className: 'gel-jwobble-chip jx-slate' },
            { open: '#/BK-', close: '-', className: 'gel-jwobble-chip jx-black' },
            { open: '#/R.', close: '.', className: 'gel-jglit-chip jx-red' },
            { open: '#/O.', close: '.', className: 'gel-jglit-chip jx-orange' },
            { open: '#/GL.', close: '.', className: 'gel-jglit-chip jx-gold' },
            { open: '#/Y.', close: '.', className: 'gel-jglit-chip jx-yellow' },
            { open: '#/L.', close: '.', className: 'gel-jglit-chip jx-lime' },
            { open: '#/G.', close: '.', className: 'gel-jglit-chip jx-green' },
            { open: '#/TU.', close: '.', className: 'gel-jglit-chip jx-turquoise' },
            { open: '#/T.', close: '.', className: 'gel-jglit-chip jx-teal' },
            { open: '#/C.', close: '.', className: 'gel-jglit-chip jx-cyan' },
            { open: '#/B.', close: '.', className: 'gel-jglit-chip jx-blue' },
            { open: '#/PR.', close: '.', className: 'gel-jglit-chip jx-purple' },
            { open: '#/PK.', close: '.', className: 'gel-jglit-chip jx-pink' },
            { open: '#/W.', close: '.', className: 'gel-jglit-chip jx-white' },
            { open: '#/FG.', close: '.', className: 'gel-jglit-chip jx-fog' },
            { open: '#/SL.', close: '.', className: 'gel-jglit-chip jx-slate' },
            { open: '#/BK.', close: '.', className: 'gel-jglit-chip jx-black' },
            { open: '#/R*', close: '*', className: 'gel-jstar-chip jx-red' },
            { open: '#/O*', close: '*', className: 'gel-jstar-chip jx-orange' },
            { open: '#/GL*', close: '*', className: 'gel-jstar-chip jx-gold' },
            { open: '#/Y*', close: '*', className: 'gel-jstar-chip jx-yellow' },
            { open: '#/L*', close: '*', className: 'gel-jstar-chip jx-lime' },
            { open: '#/G*', close: '*', className: 'gel-jstar-chip jx-green' },
            { open: '#/TU*', close: '*', className: 'gel-jstar-chip jx-turquoise' },
            { open: '#/T*', close: '*', className: 'gel-jstar-chip jx-teal' },
            { open: '#/C*', close: '*', className: 'gel-jstar-chip jx-cyan' },
            { open: '#/B*', close: '*', className: 'gel-jstar-chip jx-blue' },
            { open: '#/PR*', close: '*', className: 'gel-jstar-chip jx-purple' },
            { open: '#/PK*', close: '*', className: 'gel-jstar-chip jx-pink' },
            { open: '#/W*', close: '*', className: 'gel-jstar-chip jx-white' },
            { open: '#/FG*', close: '*', className: 'gel-jstar-chip jx-fog' },
            { open: '#/SL*', close: '*', className: 'gel-jstar-chip jx-slate' },
            { open: '#/BK*', close: '*', className: 'gel-jstar-chip jx-black' },
            { open: '#/R@', close: '@', className: 'gel-jegg-chip jx-red' },
            { open: '#/O@', close: '@', className: 'gel-jegg-chip jx-orange' },
            { open: '#/GL@', close: '@', className: 'gel-jegg-chip jx-gold' },
            { open: '#/Y@', close: '@', className: 'gel-jegg-chip jx-yellow' },
            { open: '#/L@', close: '@', className: 'gel-jegg-chip jx-lime' },
            { open: '#/G@', close: '@', className: 'gel-jegg-chip jx-green' },
            { open: '#/TU@', close: '@', className: 'gel-jegg-chip jx-turquoise' },
            { open: '#/T@', close: '@', className: 'gel-jegg-chip jx-teal' },
            { open: '#/C@', close: '@', className: 'gel-jegg-chip jx-cyan' },
            { open: '#/B@', close: '@', className: 'gel-jegg-chip jx-blue' },
            { open: '#/PR@', close: '@', className: 'gel-jegg-chip jx-purple' },
            { open: '#/PK@', close: '@', className: 'gel-jegg-chip jx-pink' },
            { open: '#/W@', close: '@', className: 'gel-jegg-chip jx-white' },
            { open: '#/FG@', close: '@', className: 'gel-jegg-chip jx-fog' },
            { open: '#/SL@', close: '@', className: 'gel-jegg-chip jx-slate' },
            { open: '#/BK@', close: '@', className: 'gel-jegg-chip jx-black' },
            { open: '#/R&', close: '&', className: 'gel-jworm-chip jx-red' },
            { open: '#/O&', close: '&', className: 'gel-jworm-chip jx-orange' },
            { open: '#/GL&', close: '&', className: 'gel-jworm-chip jx-gold' },
            { open: '#/Y&', close: '&', className: 'gel-jworm-chip jx-yellow' },
            { open: '#/L&', close: '&', className: 'gel-jworm-chip jx-lime' },
            { open: '#/G&', close: '&', className: 'gel-jworm-chip jx-green' },
            { open: '#/TU&', close: '&', className: 'gel-jworm-chip jx-turquoise' },
            { open: '#/T&', close: '&', className: 'gel-jworm-chip jx-teal' },
            { open: '#/C&', close: '&', className: 'gel-jworm-chip jx-cyan' },
            { open: '#/B&', close: '&', className: 'gel-jworm-chip jx-blue' },
            { open: '#/PR&', close: '&', className: 'gel-jworm-chip jx-purple' },
            { open: '#/PK&', close: '&', className: 'gel-jworm-chip jx-pink' },
            { open: '#/W&', close: '&', className: 'gel-jworm-chip jx-white' },
            { open: '#/FG&', close: '&', className: 'gel-jworm-chip jx-fog' },
            { open: '#/SL&', close: '&', className: 'gel-jworm-chip jx-slate' },
            { open: '#/BK&', close: '&', className: 'gel-jworm-chip jx-black' },
            { open: '#/R$', close: '$', className: 'gel-jcitrus-chip jx-red' },
            { open: '#/O$', close: '$', className: 'gel-jcitrus-chip jx-orange' },
            { open: '#/GL$', close: '$', className: 'gel-jcitrus-chip jx-gold' },
            { open: '#/Y$', close: '$', className: 'gel-jcitrus-chip jx-yellow' },
            { open: '#/L$', close: '$', className: 'gel-jcitrus-chip jx-lime' },
            { open: '#/G$', close: '$', className: 'gel-jcitrus-chip jx-green' },
            { open: '#/TU$', close: '$', className: 'gel-jcitrus-chip jx-turquoise' },
            { open: '#/T$', close: '$', className: 'gel-jcitrus-chip jx-teal' },
            { open: '#/C$', close: '$', className: 'gel-jcitrus-chip jx-cyan' },
            { open: '#/B$', close: '$', className: 'gel-jcitrus-chip jx-blue' },
            { open: '#/PR$', close: '$', className: 'gel-jcitrus-chip jx-purple' },
            { open: '#/PK$', close: '$', className: 'gel-jcitrus-chip jx-pink' },
            { open: '#/W$', close: '$', className: 'gel-jcitrus-chip jx-white' },
            { open: '#/FG$', close: '$', className: 'gel-jcitrus-chip jx-fog' },
            { open: '#/SL$', close: '$', className: 'gel-jcitrus-chip jx-slate' },
            { open: '#/BK$', close: '$', className: 'gel-jcitrus-chip jx-black' },
            { open: '#/R|', close: '|', className: 'gel-jstripe-chip jx-red' },
            { open: '#/O|', close: '|', className: 'gel-jstripe-chip jx-orange' },
            { open: '#/GL|', close: '|', className: 'gel-jstripe-chip jx-gold' },
            { open: '#/Y|', close: '|', className: 'gel-jstripe-chip jx-yellow' },
            { open: '#/L|', close: '|', className: 'gel-jstripe-chip jx-lime' },
            { open: '#/G|', close: '|', className: 'gel-jstripe-chip jx-green' },
            { open: '#/TU|', close: '|', className: 'gel-jstripe-chip jx-turquoise' },
            { open: '#/T|', close: '|', className: 'gel-jstripe-chip jx-teal' },
            { open: '#/C|', close: '|', className: 'gel-jstripe-chip jx-cyan' },
            { open: '#/B|', close: '|', className: 'gel-jstripe-chip jx-blue' },
            { open: '#/PR|', close: '|', className: 'gel-jstripe-chip jx-purple' },
            { open: '#/PK|', close: '|', className: 'gel-jstripe-chip jx-pink' },
            { open: '#/W|', close: '|', className: 'gel-jstripe-chip jx-white' },
            { open: '#/FG|', close: '|', className: 'gel-jstripe-chip jx-fog' },
            { open: '#/SL|', close: '|', className: 'gel-jstripe-chip jx-slate' },
            { open: '#/BK|', close: '|', className: 'gel-jstripe-chip jx-black' },
            { open: '#/R<', close: '<', className: 'gel-jheart-chip jx-red' },
            { open: '#/O<', close: '<', className: 'gel-jheart-chip jx-orange' },
            { open: '#/GL<', close: '<', className: 'gel-jheart-chip jx-gold' },
            { open: '#/Y<', close: '<', className: 'gel-jheart-chip jx-yellow' },
            { open: '#/L<', close: '<', className: 'gel-jheart-chip jx-lime' },
            { open: '#/G<', close: '<', className: 'gel-jheart-chip jx-green' },
            { open: '#/TU<', close: '<', className: 'gel-jheart-chip jx-turquoise' },
            { open: '#/T<', close: '<', className: 'gel-jheart-chip jx-teal' },
            { open: '#/C<', close: '<', className: 'gel-jheart-chip jx-cyan' },
            { open: '#/B<', close: '<', className: 'gel-jheart-chip jx-blue' },
            { open: '#/PR<', close: '<', className: 'gel-jheart-chip jx-purple' },
            { open: '#/PK<', close: '<', className: 'gel-jheart-chip jx-pink' },
            { open: '#/W<', close: '<', className: 'gel-jheart-chip jx-white' },
            { open: '#/FG<', close: '<', className: 'gel-jheart-chip jx-fog' },
            { open: '#/SL<', close: '<', className: 'gel-jheart-chip jx-slate' },
            { open: '#/BK<', close: '<', className: 'gel-jheart-chip jx-black' },
            { open: '#/R>', close: '>', className: 'gel-jpill-chip jx-red' },
            { open: '#/O>', close: '>', className: 'gel-jpill-chip jx-orange' },
            { open: '#/GL>', close: '>', className: 'gel-jpill-chip jx-gold' },
            { open: '#/Y>', close: '>', className: 'gel-jpill-chip jx-yellow' },
            { open: '#/L>', close: '>', className: 'gel-jpill-chip jx-lime' },
            { open: '#/G>', close: '>', className: 'gel-jpill-chip jx-green' },
            { open: '#/TU>', close: '>', className: 'gel-jpill-chip jx-turquoise' },
            { open: '#/T>', close: '>', className: 'gel-jpill-chip jx-teal' },
            { open: '#/C>', close: '>', className: 'gel-jpill-chip jx-cyan' },
            { open: '#/B>', close: '>', className: 'gel-jpill-chip jx-blue' },
            { open: '#/PR>', close: '>', className: 'gel-jpill-chip jx-purple' },
            { open: '#/PK>', close: '>', className: 'gel-jpill-chip jx-pink' },
            { open: '#/W>', close: '>', className: 'gel-jpill-chip jx-white' },
            { open: '#/FG>', close: '>', className: 'gel-jpill-chip jx-fog' },
            { open: '#/SL>', close: '>', className: 'gel-jpill-chip jx-slate' },
            { open: '#/BK>', close: '>', className: 'gel-jpill-chip jx-black' },
            { open: '#/R_', close: '_', className: 'gel-jboba-chip jx-red' },
            { open: '#/O_', close: '_', className: 'gel-jboba-chip jx-orange' },
            { open: '#/GL_', close: '_', className: 'gel-jboba-chip jx-gold' },
            { open: '#/Y_', close: '_', className: 'gel-jboba-chip jx-yellow' },
            { open: '#/L_', close: '_', className: 'gel-jboba-chip jx-lime' },
            { open: '#/G_', close: '_', className: 'gel-jboba-chip jx-green' },
            { open: '#/TU_', close: '_', className: 'gel-jboba-chip jx-turquoise' },
            { open: '#/T_', close: '_', className: 'gel-jboba-chip jx-teal' },
            { open: '#/C_', close: '_', className: 'gel-jboba-chip jx-cyan' },
            { open: '#/B_', close: '_', className: 'gel-jboba-chip jx-blue' },
            { open: '#/PR_', close: '_', className: 'gel-jboba-chip jx-purple' },
            { open: '#/PK_', close: '_', className: 'gel-jboba-chip jx-pink' },
            { open: '#/W_', close: '_', className: 'gel-jboba-chip jx-white' },
            { open: '#/FG_', close: '_', className: 'gel-jboba-chip jx-fog' },
            { open: '#/SL_', close: '_', className: 'gel-jboba-chip jx-slate' },
            { open: '#/BK_', close: '_', className: 'gel-jboba-chip jx-black' },
            { open: '#/R[', close: '[', className: 'gel-jmold-chip jx-red' },
            { open: '#/O[', close: '[', className: 'gel-jmold-chip jx-orange' },
            { open: '#/GL[', close: '[', className: 'gel-jmold-chip jx-gold' },
            { open: '#/Y[', close: '[', className: 'gel-jmold-chip jx-yellow' },
            { open: '#/L[', close: '[', className: 'gel-jmold-chip jx-lime' },
            { open: '#/G[', close: '[', className: 'gel-jmold-chip jx-green' },
            { open: '#/TU[', close: '[', className: 'gel-jmold-chip jx-turquoise' },
            { open: '#/T[', close: '[', className: 'gel-jmold-chip jx-teal' },
            { open: '#/C[', close: '[', className: 'gel-jmold-chip jx-cyan' },
            { open: '#/B[', close: '[', className: 'gel-jmold-chip jx-blue' },
            { open: '#/PR[', close: '[', className: 'gel-jmold-chip jx-purple' },
            { open: '#/PK[', close: '[', className: 'gel-jmold-chip jx-pink' },
            { open: '#/W[', close: '[', className: 'gel-jmold-chip jx-white' },
            { open: '#/FG[', close: '[', className: 'gel-jmold-chip jx-fog' },
            { open: '#/SL[', close: '[', className: 'gel-jmold-chip jx-slate' },
            { open: '#/BK[', close: '[', className: 'gel-jmold-chip jx-black' },
            { open: '#/R]', close: ']', className: 'gel-jsplat-chip jx-red' },
            { open: '#/O]', close: ']', className: 'gel-jsplat-chip jx-orange' },
            { open: '#/GL]', close: ']', className: 'gel-jsplat-chip jx-gold' },
            { open: '#/Y]', close: ']', className: 'gel-jsplat-chip jx-yellow' },
            { open: '#/L]', close: ']', className: 'gel-jsplat-chip jx-lime' },
            { open: '#/G]', close: ']', className: 'gel-jsplat-chip jx-green' },
            { open: '#/TU]', close: ']', className: 'gel-jsplat-chip jx-turquoise' },
            { open: '#/T]', close: ']', className: 'gel-jsplat-chip jx-teal' },
            { open: '#/C]', close: ']', className: 'gel-jsplat-chip jx-cyan' },
            { open: '#/B]', close: ']', className: 'gel-jsplat-chip jx-blue' },
            { open: '#/PR]', close: ']', className: 'gel-jsplat-chip jx-purple' },
            { open: '#/PK]', close: ']', className: 'gel-jsplat-chip jx-pink' },
            { open: '#/W]', close: ']', className: 'gel-jsplat-chip jx-white' },
            { open: '#/FG]', close: ']', className: 'gel-jsplat-chip jx-fog' },
            { open: '#/SL]', close: ']', className: 'gel-jsplat-chip jx-slate' },
            { open: '#/BK]', close: ']', className: 'gel-jsplat-chip jx-black' },
            { open: '#/R{', close: '{', className: 'gel-jfrost-chip jx-red' },
            { open: '#/O{', close: '{', className: 'gel-jfrost-chip jx-orange' },
            { open: '#/GL{', close: '{', className: 'gel-jfrost-chip jx-gold' },
            { open: '#/Y{', close: '{', className: 'gel-jfrost-chip jx-yellow' },
            { open: '#/L{', close: '{', className: 'gel-jfrost-chip jx-lime' },
            { open: '#/G{', close: '{', className: 'gel-jfrost-chip jx-green' },
            { open: '#/TU{', close: '{', className: 'gel-jfrost-chip jx-turquoise' },
            { open: '#/T{', close: '{', className: 'gel-jfrost-chip jx-teal' },
            { open: '#/C{', close: '{', className: 'gel-jfrost-chip jx-cyan' },
            { open: '#/B{', close: '{', className: 'gel-jfrost-chip jx-blue' },
            { open: '#/PR{', close: '{', className: 'gel-jfrost-chip jx-purple' },
            { open: '#/PK{', close: '{', className: 'gel-jfrost-chip jx-pink' },
            { open: '#/W{', close: '{', className: 'gel-jfrost-chip jx-white' },
            { open: '#/FG{', close: '{', className: 'gel-jfrost-chip jx-fog' },
            { open: '#/SL{', close: '{', className: 'gel-jfrost-chip jx-slate' },
            { open: '#/BK{', close: '{', className: 'gel-jfrost-chip jx-black' },
            { open: '#/R}', close: '}', className: 'gel-jice-chip jx-red' },
            { open: '#/O}', close: '}', className: 'gel-jice-chip jx-orange' },
            { open: '#/GL}', close: '}', className: 'gel-jice-chip jx-gold' },
            { open: '#/Y}', close: '}', className: 'gel-jice-chip jx-yellow' },
            { open: '#/L}', close: '}', className: 'gel-jice-chip jx-lime' },
            { open: '#/G}', close: '}', className: 'gel-jice-chip jx-green' },
            { open: '#/TU}', close: '}', className: 'gel-jice-chip jx-turquoise' },
            { open: '#/T}', close: '}', className: 'gel-jice-chip jx-teal' },
            { open: '#/C}', close: '}', className: 'gel-jice-chip jx-cyan' },
            { open: '#/B}', close: '}', className: 'gel-jice-chip jx-blue' },
            { open: '#/PR}', close: '}', className: 'gel-jice-chip jx-purple' },
            { open: '#/PK}', close: '}', className: 'gel-jice-chip jx-pink' },
            { open: '#/W}', close: '}', className: 'gel-jice-chip jx-white' },
            { open: '#/FG}', close: '}', className: 'gel-jice-chip jx-fog' },
            { open: '#/SL}', close: '}', className: 'gel-jice-chip jx-slate' },
            { open: '#/BK}', close: '}', className: 'gel-jice-chip jx-black' },
            { open: '#/R(', close: '(', className: 'gel-jglow-chip jx-red' },
            { open: '#/O(', close: '(', className: 'gel-jglow-chip jx-orange' },
            { open: '#/GL(', close: '(', className: 'gel-jglow-chip jx-gold' },
            { open: '#/Y(', close: '(', className: 'gel-jglow-chip jx-yellow' },
            { open: '#/L(', close: '(', className: 'gel-jglow-chip jx-lime' },
            { open: '#/G(', close: '(', className: 'gel-jglow-chip jx-green' },
            { open: '#/TU(', close: '(', className: 'gel-jglow-chip jx-turquoise' },
            { open: '#/T(', close: '(', className: 'gel-jglow-chip jx-teal' },
            { open: '#/C(', close: '(', className: 'gel-jglow-chip jx-cyan' },
            { open: '#/B(', close: '(', className: 'gel-jglow-chip jx-blue' },
            { open: '#/PR(', close: '(', className: 'gel-jglow-chip jx-purple' },
            { open: '#/PK(', close: '(', className: 'gel-jglow-chip jx-pink' },
            { open: '#/W(', close: '(', className: 'gel-jglow-chip jx-white' },
            { open: '#/FG(', close: '(', className: 'gel-jglow-chip jx-fog' },
            { open: '#/SL(', close: '(', className: 'gel-jglow-chip jx-slate' },
            { open: '#/BK(', close: '(', className: 'gel-jglow-chip jx-black' },
            { open: '#/R)', close: ')', className: 'gel-jmarble-chip jx-red' },
            { open: '#/O)', close: ')', className: 'gel-jmarble-chip jx-orange' },
            { open: '#/GL)', close: ')', className: 'gel-jmarble-chip jx-gold' },
            { open: '#/Y)', close: ')', className: 'gel-jmarble-chip jx-yellow' },
            { open: '#/L)', close: ')', className: 'gel-jmarble-chip jx-lime' },
            { open: '#/G)', close: ')', className: 'gel-jmarble-chip jx-green' },
            { open: '#/TU)', close: ')', className: 'gel-jmarble-chip jx-turquoise' },
            { open: '#/T)', close: ')', className: 'gel-jmarble-chip jx-teal' },
            { open: '#/C)', close: ')', className: 'gel-jmarble-chip jx-cyan' },
            { open: '#/B)', close: ')', className: 'gel-jmarble-chip jx-blue' },
            { open: '#/PR)', close: ')', className: 'gel-jmarble-chip jx-purple' },
            { open: '#/PK)', close: ')', className: 'gel-jmarble-chip jx-pink' },
            { open: '#/W)', close: ')', className: 'gel-jmarble-chip jx-white' },
            { open: '#/FG)', close: ')', className: 'gel-jmarble-chip jx-fog' },
            { open: '#/SL)', close: ')', className: 'gel-jmarble-chip jx-slate' },
            { open: '#/BK)', close: ')', className: 'gel-jmarble-chip jx-black' },
            { open: '#/R"', close: '"', className: 'gel-jdusk-chip jx-red' },
            { open: '#/O"', close: '"', className: 'gel-jdusk-chip jx-orange' },
            { open: '#/GL"', close: '"', className: 'gel-jdusk-chip jx-gold' },
            { open: '#/Y"', close: '"', className: 'gel-jdusk-chip jx-yellow' },
            { open: '#/L"', close: '"', className: 'gel-jdusk-chip jx-lime' },
            { open: '#/G"', close: '"', className: 'gel-jdusk-chip jx-green' },
            { open: '#/TU"', close: '"', className: 'gel-jdusk-chip jx-turquoise' },
            { open: '#/T"', close: '"', className: 'gel-jdusk-chip jx-teal' },
            { open: '#/C"', close: '"', className: 'gel-jdusk-chip jx-cyan' },
            { open: '#/B"', close: '"', className: 'gel-jdusk-chip jx-blue' },
            { open: '#/PR"', close: '"', className: 'gel-jdusk-chip jx-purple' },
            { open: '#/PK"', close: '"', className: 'gel-jdusk-chip jx-pink' },
            { open: '#/W"', close: '"', className: 'gel-jdusk-chip jx-white' },
            { open: '#/FG"', close: '"', className: 'gel-jdusk-chip jx-fog' },
            { open: '#/SL"', close: '"', className: 'gel-jdusk-chip jx-slate' },
            { open: '#/BK"', close: '"', className: 'gel-jdusk-chip jx-black' },
            { open: '#/R1', close: '1', className: 'gel-jdring-chip jx-red' },
            { open: '#/O1', close: '1', className: 'gel-jdring-chip jx-orange' },
            { open: '#/GL1', close: '1', className: 'gel-jdring-chip jx-gold' },
            { open: '#/Y1', close: '1', className: 'gel-jdring-chip jx-yellow' },
            { open: '#/L1', close: '1', className: 'gel-jdring-chip jx-lime' },
            { open: '#/G1', close: '1', className: 'gel-jdring-chip jx-green' },
            { open: '#/TU1', close: '1', className: 'gel-jdring-chip jx-turquoise' },
            { open: '#/T1', close: '1', className: 'gel-jdring-chip jx-teal' },
            { open: '#/C1', close: '1', className: 'gel-jdring-chip jx-cyan' },
            { open: '#/B1', close: '1', className: 'gel-jdring-chip jx-blue' },
            { open: '#/PR1', close: '1', className: 'gel-jdring-chip jx-purple' },
            { open: '#/PK1', close: '1', className: 'gel-jdring-chip jx-pink' },
            { open: '#/W1', close: '1', className: 'gel-jdring-chip jx-white' },
            { open: '#/FG1', close: '1', className: 'gel-jdring-chip jx-fog' },
            { open: '#/SL1', close: '1', className: 'gel-jdring-chip jx-slate' },
            { open: '#/BK1', close: '1', className: 'gel-jdring-chip jx-black' },
            { open: '#/R2', close: '2', className: 'gel-jdash-chip jx-red' },
            { open: '#/O2', close: '2', className: 'gel-jdash-chip jx-orange' },
            { open: '#/GL2', close: '2', className: 'gel-jdash-chip jx-gold' },
            { open: '#/Y2', close: '2', className: 'gel-jdash-chip jx-yellow' },
            { open: '#/L2', close: '2', className: 'gel-jdash-chip jx-lime' },
            { open: '#/G2', close: '2', className: 'gel-jdash-chip jx-green' },
            { open: '#/TU2', close: '2', className: 'gel-jdash-chip jx-turquoise' },
            { open: '#/T2', close: '2', className: 'gel-jdash-chip jx-teal' },
            { open: '#/C2', close: '2', className: 'gel-jdash-chip jx-cyan' },
            { open: '#/B2', close: '2', className: 'gel-jdash-chip jx-blue' },
            { open: '#/PR2', close: '2', className: 'gel-jdash-chip jx-purple' },
            { open: '#/PK2', close: '2', className: 'gel-jdash-chip jx-pink' },
            { open: '#/W2', close: '2', className: 'gel-jdash-chip jx-white' },
            { open: '#/FG2', close: '2', className: 'gel-jdash-chip jx-fog' },
            { open: '#/SL2', close: '2', className: 'gel-jdash-chip jx-slate' },
            { open: '#/BK2', close: '2', className: 'gel-jdash-chip jx-black' },
            { open: '#/R3', close: '3', className: 'gel-jdrip-chip jx-red' },
            { open: '#/O3', close: '3', className: 'gel-jdrip-chip jx-orange' },
            { open: '#/GL3', close: '3', className: 'gel-jdrip-chip jx-gold' },
            { open: '#/Y3', close: '3', className: 'gel-jdrip-chip jx-yellow' },
            { open: '#/L3', close: '3', className: 'gel-jdrip-chip jx-lime' },
            { open: '#/G3', close: '3', className: 'gel-jdrip-chip jx-green' },
            { open: '#/TU3', close: '3', className: 'gel-jdrip-chip jx-turquoise' },
            { open: '#/T3', close: '3', className: 'gel-jdrip-chip jx-teal' },
            { open: '#/C3', close: '3', className: 'gel-jdrip-chip jx-cyan' },
            { open: '#/B3', close: '3', className: 'gel-jdrip-chip jx-blue' },
            { open: '#/PR3', close: '3', className: 'gel-jdrip-chip jx-purple' },
            { open: '#/PK3', close: '3', className: 'gel-jdrip-chip jx-pink' },
            { open: '#/W3', close: '3', className: 'gel-jdrip-chip jx-white' },
            { open: '#/FG3', close: '3', className: 'gel-jdrip-chip jx-fog' },
            { open: '#/SL3', close: '3', className: 'gel-jdrip-chip jx-slate' },
            { open: '#/BK3', close: '3', className: 'gel-jdrip-chip jx-black' },
            { open: '#/R4', close: '4', className: 'gel-jbead-chip jx-red' },
            { open: '#/O4', close: '4', className: 'gel-jbead-chip jx-orange' },
            { open: '#/GL4', close: '4', className: 'gel-jbead-chip jx-gold' },
            { open: '#/Y4', close: '4', className: 'gel-jbead-chip jx-yellow' },
            { open: '#/L4', close: '4', className: 'gel-jbead-chip jx-lime' },
            { open: '#/G4', close: '4', className: 'gel-jbead-chip jx-green' },
            { open: '#/TU4', close: '4', className: 'gel-jbead-chip jx-turquoise' },
            { open: '#/T4', close: '4', className: 'gel-jbead-chip jx-teal' },
            { open: '#/C4', close: '4', className: 'gel-jbead-chip jx-cyan' },
            { open: '#/B4', close: '4', className: 'gel-jbead-chip jx-blue' },
            { open: '#/PR4', close: '4', className: 'gel-jbead-chip jx-purple' },
            { open: '#/PK4', close: '4', className: 'gel-jbead-chip jx-pink' },
            { open: '#/W4', close: '4', className: 'gel-jbead-chip jx-white' },
            { open: '#/FG4', close: '4', className: 'gel-jbead-chip jx-fog' },
            { open: '#/SL4', close: '4', className: 'gel-jbead-chip jx-slate' },
            { open: '#/BK4', close: '4', className: 'gel-jbead-chip jx-black' },
            { open: '#&R&', close: '&', className: 'gel-label-chip gel-label-red' },
            { open: '#&O&', close: '&', className: 'gel-label-chip gel-label-orange' },
            { open: '#&GL&', close: '&', className: 'gel-label-chip gel-label-gold' },
            { open: '#&Y&', close: '&', className: 'gel-label-chip gel-label-yellow' },
            { open: '#&L&', close: '&', className: 'gel-label-chip gel-label-lime' },
            { open: '#&G&', close: '&', className: 'gel-label-chip gel-label-green' },
            { open: '#&TU&', close: '&', className: 'gel-label-chip gel-label-turquoise' },
            { open: '#&T&', close: '&', className: 'gel-label-chip gel-label-teal' },
            { open: '#&C&', close: '&', className: 'gel-label-chip gel-label-cyan' },
            { open: '#&B&', close: '&', className: 'gel-label-chip gel-label-blue' },
            { open: '#&PR&', close: '&', className: 'gel-label-chip gel-label-purple' },
            { open: '#&PK&', close: '&', className: 'gel-label-chip gel-label-pink' },
            { open: '#&W&', close: '&', className: 'gel-label-chip gel-label-white' },
            { open: '#&FG&', close: '&', className: 'gel-label-chip gel-label-fog' },
            { open: '#&SL&', close: '&', className: 'gel-label-chip gel-label-slate' },
            { open: '#&BK&', close: '&', className: 'gel-label-chip gel-label-black' },
            { open: '#@R@', close: '@', className: 'gel-aqua-chip gel-aqua-red' },
            { open: '#@O@', close: '@', className: 'gel-aqua-chip gel-aqua-orange' },
            { open: '#@GL@', close: '@', className: 'gel-aqua-chip gel-aqua-gold' },
            { open: '#@Y@', close: '@', className: 'gel-aqua-chip gel-aqua-yellow' },
            { open: '#@L@', close: '@', className: 'gel-aqua-chip gel-aqua-lime' },
            { open: '#@G@', close: '@', className: 'gel-aqua-chip gel-aqua-green' },
            { open: '#@TU@', close: '@', className: 'gel-aqua-chip gel-aqua-turquoise' },
            { open: '#@T@', close: '@', className: 'gel-aqua-chip gel-aqua-teal' },
            { open: '#@C@', close: '@', className: 'gel-aqua-chip gel-aqua-cyan' },
            { open: '#@B@', close: '@', className: 'gel-aqua-chip gel-aqua-blue' },
            { open: '#@PR@', close: '@', className: 'gel-aqua-chip gel-aqua-purple' },
            { open: '#@PK@', close: '@', className: 'gel-aqua-chip gel-aqua-pink' },
            { open: '#@W@', close: '@', className: 'gel-aqua-chip gel-aqua-white' },
            { open: '#@FG@', close: '@', className: 'gel-aqua-chip gel-aqua-fog' },
            { open: '#@SL@', close: '@', className: 'gel-aqua-chip gel-aqua-slate' },
            { open: '#@BK@', close: '@', className: 'gel-aqua-chip gel-aqua-black' },
            { open: '-#R#', close: '#', className: 'gel-glacier-chip gel-glacier-red' },
            { open: '-#O#', close: '#', className: 'gel-glacier-chip gel-glacier-orange' },
            { open: '-#GL#', close: '#', className: 'gel-glacier-chip gel-glacier-gold' },
            { open: '-#Y#', close: '#', className: 'gel-glacier-chip gel-glacier-yellow' },
            { open: '-#L#', close: '#', className: 'gel-glacier-chip gel-glacier-lime' },
            { open: '-#G#', close: '#', className: 'gel-glacier-chip gel-glacier-green' },
            { open: '-#TU#', close: '#', className: 'gel-glacier-chip gel-glacier-turquoise' },
            { open: '-#T#', close: '#', className: 'gel-glacier-chip gel-glacier-teal' },
            { open: '-#C#', close: '#', className: 'gel-glacier-chip gel-glacier-cyan' },
            { open: '-#B#', close: '#', className: 'gel-glacier-chip gel-glacier-blue' },
            { open: '-#PR#', close: '#', className: 'gel-glacier-chip gel-glacier-purple' },
            { open: '-#PK#', close: '#', className: 'gel-glacier-chip gel-glacier-pink' },
            { open: '-#W#', close: '#', className: 'gel-glacier-chip gel-glacier-white' },
            { open: '-#FG#', close: '#', className: 'gel-glacier-chip gel-glacier-fog' },
            { open: '-#SL#', close: '#', className: 'gel-glacier-chip gel-glacier-slate' },
            { open: '-#BK#', close: '#', className: 'gel-glacier-chip gel-glacier-black' },
            { open: '%floor.R(', close: ')', className: 'gel-floor-chip floor-chip-red' },
            { open: '%floor.O(', close: ')', className: 'gel-floor-chip floor-chip-orange' },
            { open: '%floor.GL(', close: ')', className: 'gel-floor-chip floor-chip-amber' },
            { open: '%floor.Y(', close: ')', className: 'gel-floor-chip floor-chip-amber' },
            { open: '%floor.L(', close: ')', className: 'gel-floor-chip floor-chip-green' },
            { open: '%floor.G(', close: ')', className: 'gel-floor-chip floor-chip-green' },
            { open: '%floor.TU(', close: ')', className: 'gel-floor-chip floor-chip-cyan' },
            { open: '%floor.T(', close: ')', className: 'gel-floor-chip floor-chip-cyan' },
            { open: '%floor.C(', close: ')', className: 'gel-floor-chip floor-chip-cyan' },
            { open: '%floor.B(', close: ')', className: 'gel-floor-chip floor-chip-blue' },
            { open: '%floor.PR(', close: ')', className: 'gel-floor-chip floor-chip-purple' },
            { open: '%floor.PK(', close: ')', className: 'gel-floor-chip floor-chip-pink' },
            { open: '%edge.R(', close: ')', className: 'gel-dual-chip lens-chip-red' },
            { open: '%edge.O(', close: ')', className: 'gel-dual-chip lens-chip-orange' },
            { open: '%edge.GL(', close: ')', className: 'gel-dual-chip lens-chip-amber' },
            { open: '%edge.Y(', close: ')', className: 'gel-dual-chip lens-chip-amber' },
            { open: '%edge.L(', close: ')', className: 'gel-dual-chip lens-chip-green' },
            { open: '%edge.G(', close: ')', className: 'gel-dual-chip lens-chip-green' },
            { open: '%edge.TU(', close: ')', className: 'gel-dual-chip lens-chip-cyan' },
            { open: '%edge.T(', close: ')', className: 'gel-dual-chip lens-chip-cyan' },
            { open: '%edge.C(', close: ')', className: 'gel-dual-chip lens-chip-cyan' },
            { open: '%edge.B(', close: ')', className: 'gel-dual-chip lens-chip-blue' },
            { open: '%edge.PR(', close: ')', className: 'gel-dual-chip lens-chip-purple' },
            { open: '%edge.PK(', close: ')', className: 'gel-dual-chip lens-chip-pink' },
            { open: '%bingo.R(', close: ')', className: 'gel-bingo-chip bingo-chip-red' },
            { open: '%bingo.O(', close: ')', className: 'gel-bingo-chip bingo-chip-orange' },
            { open: '%bingo.GL(', close: ')', className: 'gel-bingo-chip bingo-chip-gold' },
            { open: '%bingo.Y(', close: ')', className: 'gel-bingo-chip bingo-chip-amber' },
            { open: '%bingo.L(', close: ')', className: 'gel-bingo-chip bingo-chip-lime' },
            { open: '%bingo.G(', close: ')', className: 'gel-bingo-chip bingo-chip-green' },
            { open: '%bingo.TU(', close: ')', className: 'gel-bingo-chip bingo-chip-turquoise' },
            { open: '%bingo.T(', close: ')', className: 'gel-bingo-chip bingo-chip-teal' },
            { open: '%bingo.C(', close: ')', className: 'gel-bingo-chip bingo-chip-cyan' },
            { open: '%bingo.B(', close: ')', className: 'gel-bingo-chip bingo-chip-blue' },
            { open: '%bingo.PR(', close: ')', className: 'gel-bingo-chip bingo-chip-purple' },
            { open: '%bingo.PK(', close: ')', className: 'gel-bingo-chip bingo-chip-pink' },
            { open: '%bingo.W(', close: ')', className: 'gel-bingo-chip bingo-chip-quartz' },
            { open: '%bingo.FG(', close: ')', className: 'gel-bingo-chip bingo-chip-foggy' },
            { open: '%bingo.SL(', close: ')', className: 'gel-bingo-chip bingo-chip-slate' },
            { open: '%bingo.BK(', close: ')', className: 'gel-bingo-chip bingo-chip-void' },
            { open: '%game.R(', close: ')', className: 'gel-game-chip game-chip-red' },
            { open: '%game.O(', close: ')', className: 'gel-game-chip game-chip-orange' },
            { open: '%game.GL(', close: ')', className: 'gel-game-chip game-chip-amber' },
            { open: '%game.Y(', close: ')', className: 'gel-game-chip game-chip-amber' },
            { open: '%game.L(', close: ')', className: 'gel-game-chip game-chip-green' },
            { open: '%game.G(', close: ')', className: 'gel-game-chip game-chip-green' },
            { open: '%game.TU(', close: ')', className: 'gel-game-chip game-chip-cyan' },
            { open: '%game.T(', close: ')', className: 'gel-game-chip game-chip-cyan' },
            { open: '%game.C(', close: ')', className: 'gel-game-chip game-chip-cyan' },
            { open: '%game.B(', close: ')', className: 'gel-game-chip game-chip-blue' },
            { open: '%game.PR(', close: ')', className: 'gel-game-chip game-chip-purple' },
            { open: '%game.PK(', close: ')', className: 'gel-game-chip game-chip-pink' },
            { open: '%sea.R(', close: ')', className: 'sea-glass-chip seaglass-chip-red' },
            { open: '%sea.O(', close: ')', className: 'sea-glass-chip seaglass-chip-orange' },
            { open: '%sea.GL(', close: ')', className: 'sea-glass-chip seaglass-chip-gold' },
            { open: '%sea.Y(', close: ')', className: 'sea-glass-chip seaglass-chip-amber' },
            { open: '%sea.L(', close: ')', className: 'sea-glass-chip seaglass-chip-lime' },
            { open: '%sea.G(', close: ')', className: 'sea-glass-chip seaglass-chip-green' },
            { open: '%sea.TU(', close: ')', className: 'sea-glass-chip seaglass-chip-turquoise' },
            { open: '%sea.T(', close: ')', className: 'sea-glass-chip seaglass-chip-teal' },
            { open: '%sea.C(', close: ')', className: 'sea-glass-chip seaglass-chip-cyan' },
            { open: '%sea.B(', close: ')', className: 'sea-glass-chip seaglass-chip-blue' },
            { open: '%sea.PR(', close: ')', className: 'sea-glass-chip seaglass-chip-purple' },
            { open: '%sea.PK(', close: ')', className: 'sea-glass-chip seaglass-chip-pink' },
            { open: '%sea.W(', close: ')', className: 'sea-glass-chip seaglass-chip-quartz' },
            { open: '%sea.FG(', close: ')', className: 'sea-glass-chip seaglass-chip-foggy' },
            { open: '%sea.SL(', close: ')', className: 'sea-glass-chip seaglass-chip-slate' },
            { open: '%cling.R(', close: ')', className: 'gel-cling-chip cling-chip-red' },
            { open: '%cling.O(', close: ')', className: 'gel-cling-chip cling-chip-orange' },
            { open: '%cling.GL(', close: ')', className: 'gel-cling-chip cling-chip-amber' },
            { open: '%cling.Y(', close: ')', className: 'gel-cling-chip cling-chip-amber' },
            { open: '%cling.L(', close: ')', className: 'gel-cling-chip cling-chip-green' },
            { open: '%cling.G(', close: ')', className: 'gel-cling-chip cling-chip-green' },
            { open: '%cling.TU(', close: ')', className: 'gel-cling-chip cling-chip-cyan' },
            { open: '%cling.T(', close: ')', className: 'gel-cling-chip cling-chip-cyan' },
            { open: '%cling.C(', close: ')', className: 'gel-cling-chip cling-chip-cyan' },
            { open: '%cling.B(', close: ')', className: 'gel-cling-chip cling-chip-blue' },
            { open: '%cling.PR(', close: ')', className: 'gel-cling-chip cling-chip-purple' },
            { open: '%cling.PK(', close: ')', className: 'gel-cling-chip cling-chip-pink' },
            { open: '%milk.R(', close: ')', className: 'milk-gel mg-R' },
            { open: '%milk.CR(', close: ')', className: 'milk-gel mg-CR' },
            { open: '%milk.CO(', close: ')', className: 'milk-gel mg-CO' },
            { open: '%milk.O(', close: ')', className: 'milk-gel mg-O' },
            { open: '%milk.GL(', close: ')', className: 'milk-gel mg-GL' },
            { open: '%milk.Y(', close: ')', className: 'milk-gel mg-Y' },
            { open: '%milk.V(', close: ')', className: 'milk-gel mg-V' },
            { open: '%milk.L(', close: ')', className: 'milk-gel mg-L' },
            { open: '%milk.M(', close: ')', className: 'milk-gel mg-M' },
            { open: '%milk.G(', close: ')', className: 'milk-gel mg-G' },
            { open: '%milk.TU(', close: ')', className: 'milk-gel mg-TU' },
            { open: '%milk.C(', close: ')', className: 'milk-gel mg-C' },
            { open: '%milk.S(', close: ')', className: 'milk-gel mg-S' },
            { open: '%milk.B(', close: ')', className: 'milk-gel mg-B' },
            { open: '%milk.IN(', close: ')', className: 'milk-gel mg-IN' },
            { open: '%milk.PR(', close: ')', className: 'milk-gel mg-PR' },
            { open: '%milk.MG(', close: ')', className: 'milk-gel mg-MG' },
            { open: '%milk.PK(', close: ')', className: 'milk-gel mg-PK' },
            { open: '%milk.W(', close: ')', className: 'milk-gel mg-W' },
            { open: '%milk.SL(', close: ')', className: 'milk-gel mg-SL' },
            { open: '%floor.red(', close: ')', className: 'gel-floor-chip floor-chip-red' },
            { open: '%floor.orange(', close: ')', className: 'gel-floor-chip floor-chip-orange' },
            { open: '%floor.amber(', close: ')', className: 'gel-floor-chip floor-chip-amber' },
            { open: '%floor.green(', close: ')', className: 'gel-floor-chip floor-chip-green' },
            { open: '%floor.cyan(', close: ')', className: 'gel-floor-chip floor-chip-cyan' },
            { open: '%floor.blue(', close: ')', className: 'gel-floor-chip floor-chip-blue' },
            { open: '%floor.purple(', close: ')', className: 'gel-floor-chip floor-chip-purple' },
            { open: '%floor.pink(', close: ')', className: 'gel-floor-chip floor-chip-pink' },
            { open: '%edge.red(', close: ')', className: 'gel-dual-chip lens-chip-red' },
            { open: '%edge.orange(', close: ')', className: 'gel-dual-chip lens-chip-orange' },
            { open: '%edge.amber(', close: ')', className: 'gel-dual-chip lens-chip-amber' },
            { open: '%edge.green(', close: ')', className: 'gel-dual-chip lens-chip-green' },
            { open: '%edge.cyan(', close: ')', className: 'gel-dual-chip lens-chip-cyan' },
            { open: '%edge.blue(', close: ')', className: 'gel-dual-chip lens-chip-blue' },
            { open: '%edge.purple(', close: ')', className: 'gel-dual-chip lens-chip-purple' },
            { open: '%edge.pink(', close: ')', className: 'gel-dual-chip lens-chip-pink' },
            { open: '%bingo.red(', close: ')', className: 'gel-bingo-chip bingo-chip-red' },
            { open: '%bingo.orange(', close: ')', className: 'gel-bingo-chip bingo-chip-orange' },
            { open: '%bingo.amber(', close: ')', className: 'gel-bingo-chip bingo-chip-amber' },
            { open: '%bingo.green(', close: ')', className: 'gel-bingo-chip bingo-chip-green' },
            { open: '%bingo.cyan(', close: ')', className: 'gel-bingo-chip bingo-chip-cyan' },
            { open: '%bingo.blue(', close: ')', className: 'gel-bingo-chip bingo-chip-blue' },
            { open: '%bingo.purple(', close: ')', className: 'gel-bingo-chip bingo-chip-purple' },
            { open: '%bingo.pink(', close: ')', className: 'gel-bingo-chip bingo-chip-pink' },
            { open: '%bingo.gold(', close: ')', className: 'gel-bingo-chip bingo-chip-gold' },
            { open: '%bingo.lime(', close: ')', className: 'gel-bingo-chip bingo-chip-lime' },
            { open: '%bingo.turquoise(', close: ')', className: 'gel-bingo-chip bingo-chip-turquoise' },
            { open: '%bingo.teal(', close: ')', className: 'gel-bingo-chip bingo-chip-teal' },
            { open: '%bingo.quartz(', close: ')', className: 'gel-bingo-chip bingo-chip-quartz' },
            { open: '%bingo.foggy(', close: ')', className: 'gel-bingo-chip bingo-chip-foggy' },
            { open: '%bingo.slate(', close: ')', className: 'gel-bingo-chip bingo-chip-slate' },
            { open: '%bingo.void(', close: ')', className: 'gel-bingo-chip bingo-chip-void' },
            { open: '%game.red(', close: ')', className: 'gel-game-chip game-chip-red' },
            { open: '%game.orange(', close: ')', className: 'gel-game-chip game-chip-orange' },
            { open: '%game.amber(', close: ')', className: 'gel-game-chip game-chip-amber' },
            { open: '%game.green(', close: ')', className: 'gel-game-chip game-chip-green' },
            { open: '%game.cyan(', close: ')', className: 'gel-game-chip game-chip-cyan' },
            { open: '%game.blue(', close: ')', className: 'gel-game-chip game-chip-blue' },
            { open: '%game.purple(', close: ')', className: 'gel-game-chip game-chip-purple' },
            { open: '%game.pink(', close: ')', className: 'gel-game-chip game-chip-pink' },
            { open: '%sea.red(', close: ')', className: 'sea-glass-chip seaglass-chip-red' },
            { open: '%sea.orange(', close: ')', className: 'sea-glass-chip seaglass-chip-orange' },
            { open: '%sea.amber(', close: ')', className: 'sea-glass-chip seaglass-chip-amber' },
            { open: '%sea.green(', close: ')', className: 'sea-glass-chip seaglass-chip-green' },
            { open: '%sea.cyan(', close: ')', className: 'sea-glass-chip seaglass-chip-cyan' },
            { open: '%sea.blue(', close: ')', className: 'sea-glass-chip seaglass-chip-blue' },
            { open: '%sea.purple(', close: ')', className: 'sea-glass-chip seaglass-chip-purple' },
            { open: '%sea.pink(', close: ')', className: 'sea-glass-chip seaglass-chip-pink' },
            { open: '%sea.gold(', close: ')', className: 'sea-glass-chip seaglass-chip-gold' },
            { open: '%sea.lime(', close: ')', className: 'sea-glass-chip seaglass-chip-lime' },
            { open: '%sea.turquoise(', close: ')', className: 'sea-glass-chip seaglass-chip-turquoise' },
            { open: '%sea.teal(', close: ')', className: 'sea-glass-chip seaglass-chip-teal' },
            { open: '%sea.quartz(', close: ')', className: 'sea-glass-chip seaglass-chip-quartz' },
            { open: '%sea.foggy(', close: ')', className: 'sea-glass-chip seaglass-chip-foggy' },
            { open: '%sea.slate(', close: ')', className: 'sea-glass-chip seaglass-chip-slate' },
            { open: '%sea.rose(', close: ')', className: 'sea-glass-chip seaglass-chip-rose' },
            { open: '%cling.red(', close: ')', className: 'gel-cling-chip cling-chip-red' },
            { open: '%cling.orange(', close: ')', className: 'gel-cling-chip cling-chip-orange' },
            { open: '%cling.amber(', close: ')', className: 'gel-cling-chip cling-chip-amber' },
            { open: '%cling.green(', close: ')', className: 'gel-cling-chip cling-chip-green' },
            { open: '%cling.cyan(', close: ')', className: 'gel-cling-chip cling-chip-cyan' },
            { open: '%cling.blue(', close: ')', className: 'gel-cling-chip cling-chip-blue' },
            { open: '%cling.purple(', close: ')', className: 'gel-cling-chip cling-chip-purple' },
            { open: '%cling.pink(', close: ')', className: 'gel-cling-chip cling-chip-pink' },
            { open: '%prism.1(', close: ')', className: 'prism-cap pr-1' },
            { open: '%prism.2(', close: ')', className: 'prism-cap pr-2' },
            { open: '%prism.3(', close: ')', className: 'prism-cap pr-3' },
            { open: '%prism.4(', close: ')', className: 'prism-cap pr-4' },
            { open: '%prism.5(', close: ')', className: 'prism-cap pr-5' },
            { open: '%prism.6(', close: ')', className: 'prism-cap pr-6' },
            { open: '%prism.7(', close: ')', className: 'prism-cap pr-7' },
            { open: '%prism.8(', close: ')', className: 'prism-cap pr-8' },
            { open: '%prism.9(', close: ')', className: 'prism-cap pr-9' },
            { open: '%prism.10(', close: ')', className: 'prism-cap pr-10' },
            { open: '%prism.11(', close: ')', className: 'prism-cap pr-11' },
            { open: '%prism.12(', close: ')', className: 'prism-cap pr-12' },
            { open: '%prism.13(', close: ')', className: 'prism-cap pr-13' },
            { open: '%prism.14(', close: ')', className: 'prism-cap pr-14' },
            { open: '%prism.15(', close: ')', className: 'prism-cap pr-15' },
            { open: '%prism.16(', close: ')', className: 'prism-cap pr-16' },
            { open: '%prism.17(', close: ')', className: 'prism-cap pr-17' },
            { open: '%prism.18(', close: ')', className: 'prism-cap pr-18' },
            { open: '%prism.19(', close: ')', className: 'prism-cap pr-19' },
            { open: '%prism.20(', close: ')', className: 'prism-cap pr-20' },
            { open: '%jelly.R(', close: ')', className: 'jelly-bub jb-R' },
            { open: '%jelly.CR(', close: ')', className: 'jelly-bub jb-CR' },
            { open: '%jelly.CO(', close: ')', className: 'jelly-bub jb-CO' },
            { open: '%jelly.O(', close: ')', className: 'jelly-bub jb-O' },
            { open: '%jelly.AM(', close: ')', className: 'jelly-bub jb-AM' },
            { open: '%jelly.Y(', close: ')', className: 'jelly-bub jb-Y' },
            { open: '%jelly.V(', close: ')', className: 'jelly-bub jb-V' },
            { open: '%jelly.LM(', close: ')', className: 'jelly-bub jb-LM' },
            { open: '%jelly.M(', close: ')', className: 'jelly-bub jb-M' },
            { open: '%jelly.EM(', close: ')', className: 'jelly-bub jb-EM' },
            { open: '%jelly.T(', close: ')', className: 'jelly-bub jb-T' },
            { open: '%jelly.AQ(', close: ')', className: 'jelly-bub jb-AQ' },
            { open: '%jelly.S(', close: ')', className: 'jelly-bub jb-S' },
            { open: '%jelly.B(', close: ')', className: 'jelly-bub jb-B' },
            { open: '%jelly.IN(', close: ')', className: 'jelly-bub jb-IN' },
            { open: '%jelly.PU(', close: ')', className: 'jelly-bub jb-PU' },
            { open: '%jelly.MG(', close: ')', className: 'jelly-bub jb-MG' },
            { open: '%jelly.P(', close: ')', className: 'jelly-bub jb-P' },
            { open: '%jelly.SL(', close: ')', className: 'jelly-bub jb-SL' },
            { open: '%jelly.IC(', close: ')', className: 'jelly-bub jb-IC' },
            { open: '#];R];', close: '];', className: 'gel-sweep-chip gel-sweep-red' },
            { open: '#];O];', close: '];', className: 'gel-sweep-chip gel-sweep-orange' },
            { open: '#];GL];', close: '];', className: 'gel-sweep-chip gel-sweep-gold' },
            { open: '#];Y];', close: '];', className: 'gel-sweep-chip gel-sweep-yellow' },
            { open: '#];L];', close: '];', className: 'gel-sweep-chip gel-sweep-lime' },
            { open: '#];G];', close: '];', className: 'gel-sweep-chip gel-sweep-green' },
            { open: '#];TU];', close: '];', className: 'gel-sweep-chip gel-sweep-turquoise' },
            { open: '#];T];', close: '];', className: 'gel-sweep-chip gel-sweep-teal' },
            { open: '#];C];', close: '];', className: 'gel-sweep-chip gel-sweep-cyan' },
            { open: '#];B];', close: '];', className: 'gel-sweep-chip gel-sweep-blue' },
            { open: '#];PR];', close: '];', className: 'gel-sweep-chip gel-sweep-purple' },
            { open: '#];PK];', close: '];', className: 'gel-sweep-chip gel-sweep-pink' },
            { open: '#];W];', close: '];', className: 'gel-sweep-chip gel-sweep-white' },
            { open: '#];FG];', close: '];', className: 'gel-sweep-chip gel-sweep-fog' },
            { open: '#];SL];', close: '];', className: 'gel-sweep-chip gel-sweep-slate' },
            { open: '#];BK];', close: '];', className: 'gel-sweep-chip gel-sweep-black' },
            { open: '#,;R,;', close: ',;', className: 'gel-stripey-chip gel-stripey-red' },
            { open: '#,;O,;', close: ',;', className: 'gel-stripey-chip gel-stripey-orange' },
            { open: '#,;GL,;', close: ',;', className: 'gel-stripey-chip gel-stripey-gold' },
            { open: '#,;Y,;', close: ',;', className: 'gel-stripey-chip gel-stripey-yellow' },
            { open: '#,;L,;', close: ',;', className: 'gel-stripey-chip gel-stripey-lime' },
            { open: '#,;G,;', close: ',;', className: 'gel-stripey-chip gel-stripey-green' },
            { open: '#,;TU,;', close: ',;', className: 'gel-stripey-chip gel-stripey-turquoise' },
            { open: '#,;T,;', close: ',;', className: 'gel-stripey-chip gel-stripey-teal' },
            { open: '#,;C,;', close: ',;', className: 'gel-stripey-chip gel-stripey-cyan' },
            { open: '#,;B,;', close: ',;', className: 'gel-stripey-chip gel-stripey-blue' },
            { open: '#,;PR,;', close: ',;', className: 'gel-stripey-chip gel-stripey-purple' },
            { open: '#,;PK,;', close: ',;', className: 'gel-stripey-chip gel-stripey-pink' },
            { open: '#,;W,;', close: ',;', className: 'gel-stripey-chip gel-stripey-white' },
            { open: '#,;FG,;', close: ',;', className: 'gel-stripey-chip gel-stripey-fog' },
            { open: '#,;SL,;', close: ',;', className: 'gel-stripey-chip gel-stripey-slate' },
            { open: '#,;BK,;', close: ',;', className: 'gel-stripey-chip gel-stripey-black' },
            { open: '#_;R_;', close: '_;', className: 'gel-dotty-chip gel-dotty-red' },
            { open: '#_;O_;', close: '_;', className: 'gel-dotty-chip gel-dotty-orange' },
            { open: '#_;GL_;', close: '_;', className: 'gel-dotty-chip gel-dotty-gold' },
            { open: '#_;Y_;', close: '_;', className: 'gel-dotty-chip gel-dotty-yellow' },
            { open: '#_;L_;', close: '_;', className: 'gel-dotty-chip gel-dotty-lime' },
            { open: '#_;G_;', close: '_;', className: 'gel-dotty-chip gel-dotty-green' },
            { open: '#_;TU_;', close: '_;', className: 'gel-dotty-chip gel-dotty-turquoise' },
            { open: '#_;T_;', close: '_;', className: 'gel-dotty-chip gel-dotty-teal' },
            { open: '#_;C_;', close: '_;', className: 'gel-dotty-chip gel-dotty-cyan' },
            { open: '#_;B_;', close: '_;', className: 'gel-dotty-chip gel-dotty-blue' },
            { open: '#_;PR_;', close: '_;', className: 'gel-dotty-chip gel-dotty-purple' },
            { open: '#_;PK_;', close: '_;', className: 'gel-dotty-chip gel-dotty-pink' },
            { open: '#_;W_;', close: '_;', className: 'gel-dotty-chip gel-dotty-white' },
            { open: '#_;FG_;', close: '_;', className: 'gel-dotty-chip gel-dotty-fog' },
            { open: '#_;SL_;', close: '_;', className: 'gel-dotty-chip gel-dotty-slate' },
            { open: '#_;BK_;', close: '_;', className: 'gel-dotty-chip gel-dotty-black' },
            { open: '#>;R>;', close: '>;', className: 'gel-cushion-chip gel-cushion-red' },
            { open: '#>;O>;', close: '>;', className: 'gel-cushion-chip gel-cushion-orange' },
            { open: '#>;GL>;', close: '>;', className: 'gel-cushion-chip gel-cushion-gold' },
            { open: '#>;Y>;', close: '>;', className: 'gel-cushion-chip gel-cushion-yellow' },
            { open: '#>;L>;', close: '>;', className: 'gel-cushion-chip gel-cushion-lime' },
            { open: '#>;G>;', close: '>;', className: 'gel-cushion-chip gel-cushion-green' },
            { open: '#>;TU>;', close: '>;', className: 'gel-cushion-chip gel-cushion-turquoise' },
            { open: '#>;T>;', close: '>;', className: 'gel-cushion-chip gel-cushion-teal' },
            { open: '#>;C>;', close: '>;', className: 'gel-cushion-chip gel-cushion-cyan' },
            { open: '#>;B>;', close: '>;', className: 'gel-cushion-chip gel-cushion-blue' },
            { open: '#>;PR>;', close: '>;', className: 'gel-cushion-chip gel-cushion-purple' },
            { open: '#>;PK>;', close: '>;', className: 'gel-cushion-chip gel-cushion-pink' },
            { open: '#>;W>;', close: '>;', className: 'gel-cushion-chip gel-cushion-white' },
            { open: '#>;FG>;', close: '>;', className: 'gel-cushion-chip gel-cushion-fog' },
            { open: '#>;SL>;', close: '>;', className: 'gel-cushion-chip gel-cushion-slate' },
            { open: '#>;BK>;', close: '>;', className: 'gel-cushion-chip gel-cushion-black' },
            { open: '#-;R-;', close: '-;', className: 'gel-aurora-chip gel-aurora-red' },
            { open: '#-;O-;', close: '-;', className: 'gel-aurora-chip gel-aurora-orange' },
            { open: '#-;GL-;', close: '-;', className: 'gel-aurora-chip gel-aurora-gold' },
            { open: '#-;Y-;', close: '-;', className: 'gel-aurora-chip gel-aurora-yellow' },
            { open: '#-;L-;', close: '-;', className: 'gel-aurora-chip gel-aurora-lime' },
            { open: '#-;G-;', close: '-;', className: 'gel-aurora-chip gel-aurora-green' },
            { open: '#-;TU-;', close: '-;', className: 'gel-aurora-chip gel-aurora-turquoise' },
            { open: '#-;T-;', close: '-;', className: 'gel-aurora-chip gel-aurora-teal' },
            { open: '#-;C-;', close: '-;', className: 'gel-aurora-chip gel-aurora-cyan' },
            { open: '#-;B-;', close: '-;', className: 'gel-aurora-chip gel-aurora-blue' },
            { open: '#-;PR-;', close: '-;', className: 'gel-aurora-chip gel-aurora-purple' },
            { open: '#-;PK-;', close: '-;', className: 'gel-aurora-chip gel-aurora-pink' },
            { open: '#-;W-;', close: '-;', className: 'gel-aurora-chip gel-aurora-white' },
            { open: '#-;FG-;', close: '-;', className: 'gel-aurora-chip gel-aurora-fog' },
            { open: '#-;SL-;', close: '-;', className: 'gel-aurora-chip gel-aurora-slate' },
            { open: '#-;BK-;', close: '-;', className: 'gel-aurora-chip gel-aurora-black' },
            { open: '#?;R?;', close: '?;', className: 'gel-sorbet-chip gel-sorbet-red' },
            { open: '#?;O?;', close: '?;', className: 'gel-sorbet-chip gel-sorbet-orange' },
            { open: '#?;GL?;', close: '?;', className: 'gel-sorbet-chip gel-sorbet-gold' },
            { open: '#?;Y?;', close: '?;', className: 'gel-sorbet-chip gel-sorbet-yellow' },
            { open: '#?;L?;', close: '?;', className: 'gel-sorbet-chip gel-sorbet-lime' },
            { open: '#?;G?;', close: '?;', className: 'gel-sorbet-chip gel-sorbet-green' },
            { open: '#?;TU?;', close: '?;', className: 'gel-sorbet-chip gel-sorbet-turquoise' },
            { open: '#?;T?;', close: '?;', className: 'gel-sorbet-chip gel-sorbet-teal' },
            { open: '#?;C?;', close: '?;', className: 'gel-sorbet-chip gel-sorbet-cyan' },
            { open: '#?;B?;', close: '?;', className: 'gel-sorbet-chip gel-sorbet-blue' },
            { open: '#?;PR?;', close: '?;', className: 'gel-sorbet-chip gel-sorbet-purple' },
            { open: '#?;PK?;', close: '?;', className: 'gel-sorbet-chip gel-sorbet-pink' },
            { open: '#?;W?;', close: '?;', className: 'gel-sorbet-chip gel-sorbet-white' },
            { open: '#?;FG?;', close: '?;', className: 'gel-sorbet-chip gel-sorbet-fog' },
            { open: '#?;SL?;', close: '?;', className: 'gel-sorbet-chip gel-sorbet-slate' },
            { open: '#?;BK?;', close: '?;', className: 'gel-sorbet-chip gel-sorbet-black' },
            { open: '#.;R.;', close: '.;', className: 'gel-marble-chip gel-marble-red' },
            { open: '#.;O.;', close: '.;', className: 'gel-marble-chip gel-marble-orange' },
            { open: '#.;GL.;', close: '.;', className: 'gel-marble-chip gel-marble-gold' },
            { open: '#.;Y.;', close: '.;', className: 'gel-marble-chip gel-marble-yellow' },
            { open: '#.;L.;', close: '.;', className: 'gel-marble-chip gel-marble-lime' },
            { open: '#.;G.;', close: '.;', className: 'gel-marble-chip gel-marble-green' },
            { open: '#.;TU.;', close: '.;', className: 'gel-marble-chip gel-marble-turquoise' },
            { open: '#.;T.;', close: '.;', className: 'gel-marble-chip gel-marble-teal' },
            { open: '#.;C.;', close: '.;', className: 'gel-marble-chip gel-marble-cyan' },
            { open: '#.;B.;', close: '.;', className: 'gel-marble-chip gel-marble-blue' },
            { open: '#.;PR.;', close: '.;', className: 'gel-marble-chip gel-marble-purple' },
            { open: '#.;PK.;', close: '.;', className: 'gel-marble-chip gel-marble-pink' },
            { open: '#.;W.;', close: '.;', className: 'gel-marble-chip gel-marble-white' },
            { open: '#.;FG.;', close: '.;', className: 'gel-marble-chip gel-marble-fog' },
            { open: '#.;SL.;', close: '.;', className: 'gel-marble-chip gel-marble-slate' },
            { open: '#.;BK.;', close: '.;', className: 'gel-marble-chip gel-marble-black' },
            { open: '#(;R(;', close: '(;', className: 'gel-pop-chip gel-pop-red' },
            { open: '#(;O(;', close: '(;', className: 'gel-pop-chip gel-pop-orange' },
            { open: '#(;GL(;', close: '(;', className: 'gel-pop-chip gel-pop-gold' },
            { open: '#(;Y(;', close: '(;', className: 'gel-pop-chip gel-pop-yellow' },
            { open: '#(;L(;', close: '(;', className: 'gel-pop-chip gel-pop-lime' },
            { open: '#(;G(;', close: '(;', className: 'gel-pop-chip gel-pop-green' },
            { open: '#(;TU(;', close: '(;', className: 'gel-pop-chip gel-pop-turquoise' },
            { open: '#(;T(;', close: '(;', className: 'gel-pop-chip gel-pop-teal' },
            { open: '#(;C(;', close: '(;', className: 'gel-pop-chip gel-pop-cyan' },
            { open: '#(;B(;', close: '(;', className: 'gel-pop-chip gel-pop-blue' },
            { open: '#(;PR(;', close: '(;', className: 'gel-pop-chip gel-pop-purple' },
            { open: '#(;PK(;', close: '(;', className: 'gel-pop-chip gel-pop-pink' },
            { open: '#(;W(;', close: '(;', className: 'gel-pop-chip gel-pop-white' },
            { open: '#(;FG(;', close: '(;', className: 'gel-pop-chip gel-pop-fog' },
            { open: '#(;SL(;', close: '(;', className: 'gel-pop-chip gel-pop-slate' },
            { open: '#(;BK(;', close: '(;', className: 'gel-pop-chip gel-pop-black' },
            { open: '#/;R/;', close: '/;', className: 'gel-keyline-chip gel-keyline-red' },
            { open: '#/;O/;', close: '/;', className: 'gel-keyline-chip gel-keyline-orange' },
            { open: '#/;GL/;', close: '/;', className: 'gel-keyline-chip gel-keyline-gold' },
            { open: '#/;Y/;', close: '/;', className: 'gel-keyline-chip gel-keyline-yellow' },
            { open: '#/;L/;', close: '/;', className: 'gel-keyline-chip gel-keyline-lime' },
            { open: '#/;G/;', close: '/;', className: 'gel-keyline-chip gel-keyline-green' },
            { open: '#/;TU/;', close: '/;', className: 'gel-keyline-chip gel-keyline-turquoise' },
            { open: '#/;T/;', close: '/;', className: 'gel-keyline-chip gel-keyline-teal' },
            { open: '#/;C/;', close: '/;', className: 'gel-keyline-chip gel-keyline-cyan' },
            { open: '#/;B/;', close: '/;', className: 'gel-keyline-chip gel-keyline-blue' },
            { open: '#/;PR/;', close: '/;', className: 'gel-keyline-chip gel-keyline-purple' },
            { open: '#/;PK/;', close: '/;', className: 'gel-keyline-chip gel-keyline-pink' },
            { open: '#/;W/;', close: '/;', className: 'gel-keyline-chip gel-keyline-white' },
            { open: '#/;FG/;', close: '/;', className: 'gel-keyline-chip gel-keyline-fog' },
            { open: '#/;SL/;', close: '/;', className: 'gel-keyline-chip gel-keyline-slate' },
            { open: '#/;BK/;', close: '/;', className: 'gel-keyline-chip gel-keyline-black' },
            { open: '#<;R<;', close: '<;', className: 'gel-leaf-chip gel-leaf-red' },
            { open: '#<;O<;', close: '<;', className: 'gel-leaf-chip gel-leaf-orange' },
            { open: '#<;GL<;', close: '<;', className: 'gel-leaf-chip gel-leaf-gold' },
            { open: '#<;Y<;', close: '<;', className: 'gel-leaf-chip gel-leaf-yellow' },
            { open: '#<;L<;', close: '<;', className: 'gel-leaf-chip gel-leaf-lime' },
            { open: '#<;G<;', close: '<;', className: 'gel-leaf-chip gel-leaf-green' },
            { open: '#<;TU<;', close: '<;', className: 'gel-leaf-chip gel-leaf-turquoise' },
            { open: '#<;T<;', close: '<;', className: 'gel-leaf-chip gel-leaf-teal' },
            { open: '#<;C<;', close: '<;', className: 'gel-leaf-chip gel-leaf-cyan' },
            { open: '#<;B<;', close: '<;', className: 'gel-leaf-chip gel-leaf-blue' },
            { open: '#<;PR<;', close: '<;', className: 'gel-leaf-chip gel-leaf-purple' },
            { open: '#<;PK<;', close: '<;', className: 'gel-leaf-chip gel-leaf-pink' },
            { open: '#<;W<;', close: '<;', className: 'gel-leaf-chip gel-leaf-white' },
            { open: '#<;FG<;', close: '<;', className: 'gel-leaf-chip gel-leaf-fog' },
            { open: '#<;SL<;', close: '<;', className: 'gel-leaf-chip gel-leaf-slate' },
            { open: '#<;BK<;', close: '<;', className: 'gel-leaf-chip gel-leaf-black' },
            { open: '#@;R@;', close: '@;', className: 'gel-sachet-chip gel-sachet-red' },
            { open: '#@;O@;', close: '@;', className: 'gel-sachet-chip gel-sachet-orange' },
            { open: '#@;GL@;', close: '@;', className: 'gel-sachet-chip gel-sachet-gold' },
            { open: '#@;Y@;', close: '@;', className: 'gel-sachet-chip gel-sachet-yellow' },
            { open: '#@;L@;', close: '@;', className: 'gel-sachet-chip gel-sachet-lime' },
            { open: '#@;G@;', close: '@;', className: 'gel-sachet-chip gel-sachet-green' },
            { open: '#@;TU@;', close: '@;', className: 'gel-sachet-chip gel-sachet-turquoise' },
            { open: '#@;T@;', close: '@;', className: 'gel-sachet-chip gel-sachet-teal' },
            { open: '#@;C@;', close: '@;', className: 'gel-sachet-chip gel-sachet-cyan' },
            { open: '#@;B@;', close: '@;', className: 'gel-sachet-chip gel-sachet-blue' },
            { open: '#@;PR@;', close: '@;', className: 'gel-sachet-chip gel-sachet-purple' },
            { open: '#@;PK@;', close: '@;', className: 'gel-sachet-chip gel-sachet-pink' },
            { open: '#@;W@;', close: '@;', className: 'gel-sachet-chip gel-sachet-white' },
            { open: '#@;FG@;', close: '@;', className: 'gel-sachet-chip gel-sachet-fog' },
            { open: '#@;SL@;', close: '@;', className: 'gel-sachet-chip gel-sachet-slate' },
            { open: '#@;BK@;', close: '@;', className: 'gel-sachet-chip gel-sachet-black' },
            { open: '#:,R:,', close: ':,', className: 'gel-satin-chip gel-aero-red' },
            { open: '#:,O:,', close: ':,', className: 'gel-satin-chip gel-aero-orange' },
            { open: '#:,GL:,', close: ':,', className: 'gel-satin-chip gel-aero-gold' },
            { open: '#:,Y:,', close: ':,', className: 'gel-satin-chip gel-aero-yellow' },
            { open: '#:,L:,', close: ':,', className: 'gel-satin-chip gel-aero-lime' },
            { open: '#:,G:,', close: ':,', className: 'gel-satin-chip gel-aero-green' },
            { open: '#:,TU:,', close: ':,', className: 'gel-satin-chip gel-aero-turquoise' },
            { open: '#:,T:,', close: ':,', className: 'gel-satin-chip gel-aero-teal' },
            { open: '#:,C:,', close: ':,', className: 'gel-satin-chip gel-aero-cyan' },
            { open: '#:,B:,', close: ':,', className: 'gel-satin-chip gel-aero-blue' },
            { open: '#:,PR:,', close: ':,', className: 'gel-satin-chip gel-aero-purple' },
            { open: '#:,PK:,', close: ':,', className: 'gel-satin-chip gel-aero-pink' },
            { open: '#:,W:,', close: ':,', className: 'gel-satin-chip gel-aero-white' },
            { open: '#:,FG:,', close: ':,', className: 'gel-satin-chip gel-aero-fog' },
            { open: '#:,SL:,', close: ':,', className: 'gel-satin-chip gel-aero-slate' },
            { open: '#:,BK:,', close: ':,', className: 'gel-satin-chip gel-aero-black' },
            { open: '#;,R;,', close: ';,', className: 'gel-gmist-chip gel-aero-red' },
            { open: '#;,O;,', close: ';,', className: 'gel-gmist-chip gel-aero-orange' },
            { open: '#;,GL;,', close: ';,', className: 'gel-gmist-chip gel-aero-gold' },
            { open: '#;,Y;,', close: ';,', className: 'gel-gmist-chip gel-aero-yellow' },
            { open: '#;,L;,', close: ';,', className: 'gel-gmist-chip gel-aero-lime' },
            { open: '#;,G;,', close: ';,', className: 'gel-gmist-chip gel-aero-green' },
            { open: '#;,TU;,', close: ';,', className: 'gel-gmist-chip gel-aero-turquoise' },
            { open: '#;,T;,', close: ';,', className: 'gel-gmist-chip gel-aero-teal' },
            { open: '#;,C;,', close: ';,', className: 'gel-gmist-chip gel-aero-cyan' },
            { open: '#;,B;,', close: ';,', className: 'gel-gmist-chip gel-aero-blue' },
            { open: '#;,PR;,', close: ';,', className: 'gel-gmist-chip gel-aero-purple' },
            { open: '#;,PK;,', close: ';,', className: 'gel-gmist-chip gel-aero-pink' },
            { open: '#;,W;,', close: ';,', className: 'gel-gmist-chip gel-aero-white' },
            { open: '#;,FG;,', close: ';,', className: 'gel-gmist-chip gel-aero-fog' },
            { open: '#;,SL;,', close: ';,', className: 'gel-gmist-chip gel-aero-slate' },
            { open: '#;,BK;,', close: ';,', className: 'gel-gmist-chip gel-aero-black' },
            { open: '#?,R?,', close: '?,', className: 'gel-glens-chip gel-aero-red' },
            { open: '#?,O?,', close: '?,', className: 'gel-glens-chip gel-aero-orange' },
            { open: '#?,GL?,', close: '?,', className: 'gel-glens-chip gel-aero-gold' },
            { open: '#?,Y?,', close: '?,', className: 'gel-glens-chip gel-aero-yellow' },
            { open: '#?,L?,', close: '?,', className: 'gel-glens-chip gel-aero-lime' },
            { open: '#?,G?,', close: '?,', className: 'gel-glens-chip gel-aero-green' },
            { open: '#?,TU?,', close: '?,', className: 'gel-glens-chip gel-aero-turquoise' },
            { open: '#?,T?,', close: '?,', className: 'gel-glens-chip gel-aero-teal' },
            { open: '#?,C?,', close: '?,', className: 'gel-glens-chip gel-aero-cyan' },
            { open: '#?,B?,', close: '?,', className: 'gel-glens-chip gel-aero-blue' },
            { open: '#?,PR?,', close: '?,', className: 'gel-glens-chip gel-aero-purple' },
            { open: '#?,PK?,', close: '?,', className: 'gel-glens-chip gel-aero-pink' },
            { open: '#?,W?,', close: '?,', className: 'gel-glens-chip gel-aero-white' },
            { open: '#?,FG?,', close: '?,', className: 'gel-glens-chip gel-aero-fog' },
            { open: '#?,SL?,', close: '?,', className: 'gel-glens-chip gel-aero-slate' },
            { open: '#?,BK?,', close: '?,', className: 'gel-glens-chip gel-aero-black' },
            { open: '#|,R|,', close: '|,', className: 'gel-gglass-chip gel-aero-red' },
            { open: '#|,O|,', close: '|,', className: 'gel-gglass-chip gel-aero-orange' },
            { open: '#|,GL|,', close: '|,', className: 'gel-gglass-chip gel-aero-gold' },
            { open: '#|,Y|,', close: '|,', className: 'gel-gglass-chip gel-aero-yellow' },
            { open: '#|,L|,', close: '|,', className: 'gel-gglass-chip gel-aero-lime' },
            { open: '#|,G|,', close: '|,', className: 'gel-gglass-chip gel-aero-green' },
            { open: '#|,TU|,', close: '|,', className: 'gel-gglass-chip gel-aero-turquoise' },
            { open: '#|,T|,', close: '|,', className: 'gel-gglass-chip gel-aero-teal' },
            { open: '#|,C|,', close: '|,', className: 'gel-gglass-chip gel-aero-cyan' },
            { open: '#|,B|,', close: '|,', className: 'gel-gglass-chip gel-aero-blue' },
            { open: '#|,PR|,', close: '|,', className: 'gel-gglass-chip gel-aero-purple' },
            { open: '#|,PK|,', close: '|,', className: 'gel-gglass-chip gel-aero-pink' },
            { open: '#|,W|,', close: '|,', className: 'gel-gglass-chip gel-aero-white' },
            { open: '#|,FG|,', close: '|,', className: 'gel-gglass-chip gel-aero-fog' },
            { open: '#|,SL|,', close: '|,', className: 'gel-gglass-chip gel-aero-slate' },
            { open: '#|,BK|,', close: '|,', className: 'gel-gglass-chip gel-aero-black' },
            { open: '#(,R(,', close: '(,', className: 'gel-gpearl-chip gel-aero-red' },
            { open: '#(,O(,', close: '(,', className: 'gel-gpearl-chip gel-aero-orange' },
            { open: '#(,GL(,', close: '(,', className: 'gel-gpearl-chip gel-aero-gold' },
            { open: '#(,Y(,', close: '(,', className: 'gel-gpearl-chip gel-aero-yellow' },
            { open: '#(,L(,', close: '(,', className: 'gel-gpearl-chip gel-aero-lime' },
            { open: '#(,G(,', close: '(,', className: 'gel-gpearl-chip gel-aero-green' },
            { open: '#(,TU(,', close: '(,', className: 'gel-gpearl-chip gel-aero-turquoise' },
            { open: '#(,T(,', close: '(,', className: 'gel-gpearl-chip gel-aero-teal' },
            { open: '#(,C(,', close: '(,', className: 'gel-gpearl-chip gel-aero-cyan' },
            { open: '#(,B(,', close: '(,', className: 'gel-gpearl-chip gel-aero-blue' },
            { open: '#(,PR(,', close: '(,', className: 'gel-gpearl-chip gel-aero-purple' },
            { open: '#(,PK(,', close: '(,', className: 'gel-gpearl-chip gel-aero-pink' },
            { open: '#(,W(,', close: '(,', className: 'gel-gpearl-chip gel-aero-white' },
            { open: '#(,FG(,', close: '(,', className: 'gel-gpearl-chip gel-aero-fog' },
            { open: '#(,SL(,', close: '(,', className: 'gel-gpearl-chip gel-aero-slate' },
            { open: '#(,BK(,', close: '(,', className: 'gel-gpearl-chip gel-aero-black' },
            { open: '#/,R/,', close: '/,', className: 'gel-gpool-chip gel-aero-red' },
            { open: '#/,O/,', close: '/,', className: 'gel-gpool-chip gel-aero-orange' },
            { open: '#/,GL/,', close: '/,', className: 'gel-gpool-chip gel-aero-gold' },
            { open: '#/,Y/,', close: '/,', className: 'gel-gpool-chip gel-aero-yellow' },
            { open: '#/,L/,', close: '/,', className: 'gel-gpool-chip gel-aero-lime' },
            { open: '#/,G/,', close: '/,', className: 'gel-gpool-chip gel-aero-green' },
            { open: '#/,TU/,', close: '/,', className: 'gel-gpool-chip gel-aero-turquoise' },
            { open: '#/,T/,', close: '/,', className: 'gel-gpool-chip gel-aero-teal' },
            { open: '#/,C/,', close: '/,', className: 'gel-gpool-chip gel-aero-cyan' },
            { open: '#/,B/,', close: '/,', className: 'gel-gpool-chip gel-aero-blue' },
            { open: '#/,PR/,', close: '/,', className: 'gel-gpool-chip gel-aero-purple' },
            { open: '#/,PK/,', close: '/,', className: 'gel-gpool-chip gel-aero-pink' },
            { open: '#/,W/,', close: '/,', className: 'gel-gpool-chip gel-aero-white' },
            { open: '#/,FG/,', close: '/,', className: 'gel-gpool-chip gel-aero-fog' },
            { open: '#/,SL/,', close: '/,', className: 'gel-gpool-chip gel-aero-slate' },
            { open: '#/,BK/,', close: '/,', className: 'gel-gpool-chip gel-aero-black' },
            { open: '#_,R_,', close: '_,', className: 'gel-gwave-chip gel-aero-red' },
            { open: '#_,O_,', close: '_,', className: 'gel-gwave-chip gel-aero-orange' },
            { open: '#_,GL_,', close: '_,', className: 'gel-gwave-chip gel-aero-gold' },
            { open: '#_,Y_,', close: '_,', className: 'gel-gwave-chip gel-aero-yellow' },
            { open: '#_,L_,', close: '_,', className: 'gel-gwave-chip gel-aero-lime' },
            { open: '#_,G_,', close: '_,', className: 'gel-gwave-chip gel-aero-green' },
            { open: '#_,TU_,', close: '_,', className: 'gel-gwave-chip gel-aero-turquoise' },
            { open: '#_,T_,', close: '_,', className: 'gel-gwave-chip gel-aero-teal' },
            { open: '#_,C_,', close: '_,', className: 'gel-gwave-chip gel-aero-cyan' },
            { open: '#_,B_,', close: '_,', className: 'gel-gwave-chip gel-aero-blue' },
            { open: '#_,PR_,', close: '_,', className: 'gel-gwave-chip gel-aero-purple' },
            { open: '#_,PK_,', close: '_,', className: 'gel-gwave-chip gel-aero-pink' },
            { open: '#_,W_,', close: '_,', className: 'gel-gwave-chip gel-aero-white' },
            { open: '#_,FG_,', close: '_,', className: 'gel-gwave-chip gel-aero-fog' },
            { open: '#_,SL_,', close: '_,', className: 'gel-gwave-chip gel-aero-slate' },
            { open: '#_,BK_,', close: '_,', className: 'gel-gwave-chip gel-aero-black' },
            { open: '#<,R<,', close: '<,', className: 'gel-gfrost-chip gel-aero-red' },
            { open: '#<,O<,', close: '<,', className: 'gel-gfrost-chip gel-aero-orange' },
            { open: '#<,GL<,', close: '<,', className: 'gel-gfrost-chip gel-aero-gold' },
            { open: '#<,Y<,', close: '<,', className: 'gel-gfrost-chip gel-aero-yellow' },
            { open: '#<,L<,', close: '<,', className: 'gel-gfrost-chip gel-aero-lime' },
            { open: '#<,G<,', close: '<,', className: 'gel-gfrost-chip gel-aero-green' },
            { open: '#<,TU<,', close: '<,', className: 'gel-gfrost-chip gel-aero-turquoise' },
            { open: '#<,T<,', close: '<,', className: 'gel-gfrost-chip gel-aero-teal' },
            { open: '#<,C<,', close: '<,', className: 'gel-gfrost-chip gel-aero-cyan' },
            { open: '#<,B<,', close: '<,', className: 'gel-gfrost-chip gel-aero-blue' },
            { open: '#<,PR<,', close: '<,', className: 'gel-gfrost-chip gel-aero-purple' },
            { open: '#<,PK<,', close: '<,', className: 'gel-gfrost-chip gel-aero-pink' },
            { open: '#<,W<,', close: '<,', className: 'gel-gfrost-chip gel-aero-white' },
            { open: '#<,FG<,', close: '<,', className: 'gel-gfrost-chip gel-aero-fog' },
            { open: '#<,SL<,', close: '<,', className: 'gel-gfrost-chip gel-aero-slate' },
            { open: '#<,BK<,', close: '<,', className: 'gel-gfrost-chip gel-aero-black' },
            { open: '#>,R>,', close: '>,', className: 'gel-halo-chip gel-aero-red' },
            { open: '#>,O>,', close: '>,', className: 'gel-halo-chip gel-aero-orange' },
            { open: '#>,GL>,', close: '>,', className: 'gel-halo-chip gel-aero-gold' },
            { open: '#>,Y>,', close: '>,', className: 'gel-halo-chip gel-aero-yellow' },
            { open: '#>,L>,', close: '>,', className: 'gel-halo-chip gel-aero-lime' },
            { open: '#>,G>,', close: '>,', className: 'gel-halo-chip gel-aero-green' },
            { open: '#>,TU>,', close: '>,', className: 'gel-halo-chip gel-aero-turquoise' },
            { open: '#>,T>,', close: '>,', className: 'gel-halo-chip gel-aero-teal' },
            { open: '#>,C>,', close: '>,', className: 'gel-halo-chip gel-aero-cyan' },
            { open: '#>,B>,', close: '>,', className: 'gel-halo-chip gel-aero-blue' },
            { open: '#>,PR>,', close: '>,', className: 'gel-halo-chip gel-aero-purple' },
            { open: '#>,PK>,', close: '>,', className: 'gel-halo-chip gel-aero-pink' },
            { open: '#>,W>,', close: '>,', className: 'gel-halo-chip gel-aero-white' },
            { open: '#>,FG>,', close: '>,', className: 'gel-halo-chip gel-aero-fog' },
            { open: '#>,SL>,', close: '>,', className: 'gel-halo-chip gel-aero-slate' },
            { open: '#>,BK>,', close: '>,', className: 'gel-halo-chip gel-aero-black' },
            { open: '#-,R-,', close: '-,', className: 'gel-cell-chip gel-aero-red' },
            { open: '#-,O-,', close: '-,', className: 'gel-cell-chip gel-aero-orange' },
            { open: '#-,GL-,', close: '-,', className: 'gel-cell-chip gel-aero-gold' },
            { open: '#-,Y-,', close: '-,', className: 'gel-cell-chip gel-aero-yellow' },
            { open: '#-,L-,', close: '-,', className: 'gel-cell-chip gel-aero-lime' },
            { open: '#-,G-,', close: '-,', className: 'gel-cell-chip gel-aero-green' },
            { open: '#-,TU-,', close: '-,', className: 'gel-cell-chip gel-aero-turquoise' },
            { open: '#-,T-,', close: '-,', className: 'gel-cell-chip gel-aero-teal' },
            { open: '#-,C-,', close: '-,', className: 'gel-cell-chip gel-aero-cyan' },
            { open: '#-,B-,', close: '-,', className: 'gel-cell-chip gel-aero-blue' },
            { open: '#-,PR-,', close: '-,', className: 'gel-cell-chip gel-aero-purple' },
            { open: '#-,PK-,', close: '-,', className: 'gel-cell-chip gel-aero-pink' },
            { open: '#-,W-,', close: '-,', className: 'gel-cell-chip gel-aero-white' },
            { open: '#-,FG-,', close: '-,', className: 'gel-cell-chip gel-aero-fog' },
            { open: '#-,SL-,', close: '-,', className: 'gel-cell-chip gel-aero-slate' },
            { open: '#-,BK-,', close: '-,', className: 'gel-cell-chip gel-aero-black' },
            { open: '#.,R.,', close: '.,', className: 'gel-flow-chip gel-aero-red' },
            { open: '#.,O.,', close: '.,', className: 'gel-flow-chip gel-aero-orange' },
            { open: '#.,GL.,', close: '.,', className: 'gel-flow-chip gel-aero-gold' },
            { open: '#.,Y.,', close: '.,', className: 'gel-flow-chip gel-aero-yellow' },
            { open: '#.,L.,', close: '.,', className: 'gel-flow-chip gel-aero-lime' },
            { open: '#.,G.,', close: '.,', className: 'gel-flow-chip gel-aero-green' },
            { open: '#.,TU.,', close: '.,', className: 'gel-flow-chip gel-aero-turquoise' },
            { open: '#.,T.,', close: '.,', className: 'gel-flow-chip gel-aero-teal' },
            { open: '#.,C.,', close: '.,', className: 'gel-flow-chip gel-aero-cyan' },
            { open: '#.,B.,', close: '.,', className: 'gel-flow-chip gel-aero-blue' },
            { open: '#.,PR.,', close: '.,', className: 'gel-flow-chip gel-aero-purple' },
            { open: '#.,PK.,', close: '.,', className: 'gel-flow-chip gel-aero-pink' },
            { open: '#.,W.,', close: '.,', className: 'gel-flow-chip gel-aero-white' },
            { open: '#.,FG.,', close: '.,', className: 'gel-flow-chip gel-aero-fog' },
            { open: '#.,SL.,', close: '.,', className: 'gel-flow-chip gel-aero-slate' },
            { open: '#.,BK.,', close: '.,', className: 'gel-flow-chip gel-aero-black' },
            { open: '#=,R=,', close: '=,', className: 'gel-gdew-chip gel-aero-red' },
            { open: '#=,O=,', close: '=,', className: 'gel-gdew-chip gel-aero-orange' },
            { open: '#=,GL=,', close: '=,', className: 'gel-gdew-chip gel-aero-gold' },
            { open: '#=,Y=,', close: '=,', className: 'gel-gdew-chip gel-aero-yellow' },
            { open: '#=,L=,', close: '=,', className: 'gel-gdew-chip gel-aero-lime' },
            { open: '#=,G=,', close: '=,', className: 'gel-gdew-chip gel-aero-green' },
            { open: '#=,TU=,', close: '=,', className: 'gel-gdew-chip gel-aero-turquoise' },
            { open: '#=,T=,', close: '=,', className: 'gel-gdew-chip gel-aero-teal' },
            { open: '#=,C=,', close: '=,', className: 'gel-gdew-chip gel-aero-cyan' },
            { open: '#=,B=,', close: '=,', className: 'gel-gdew-chip gel-aero-blue' },
            { open: '#=,PR=,', close: '=,', className: 'gel-gdew-chip gel-aero-purple' },
            { open: '#=,PK=,', close: '=,', className: 'gel-gdew-chip gel-aero-pink' },
            { open: '#=,W=,', close: '=,', className: 'gel-gdew-chip gel-aero-white' },
            { open: '#=,FG=,', close: '=,', className: 'gel-gdew-chip gel-aero-fog' },
            { open: '#=,SL=,', close: '=,', className: 'gel-gdew-chip gel-aero-slate' },
            { open: '#=,BK=,', close: '=,', className: 'gel-gdew-chip gel-aero-black' },
            { open: '#~,R~,', close: '~,', className: 'gel-gair-chip gel-aero-red' },
            { open: '#~,O~,', close: '~,', className: 'gel-gair-chip gel-aero-orange' },
            { open: '#~,GL~,', close: '~,', className: 'gel-gair-chip gel-aero-gold' },
            { open: '#~,Y~,', close: '~,', className: 'gel-gair-chip gel-aero-yellow' },
            { open: '#~,L~,', close: '~,', className: 'gel-gair-chip gel-aero-lime' },
            { open: '#~,G~,', close: '~,', className: 'gel-gair-chip gel-aero-green' },
            { open: '#~,TU~,', close: '~,', className: 'gel-gair-chip gel-aero-turquoise' },
            { open: '#~,T~,', close: '~,', className: 'gel-gair-chip gel-aero-teal' },
            { open: '#~,C~,', close: '~,', className: 'gel-gair-chip gel-aero-cyan' },
            { open: '#~,B~,', close: '~,', className: 'gel-gair-chip gel-aero-blue' },
            { open: '#~,PR~,', close: '~,', className: 'gel-gair-chip gel-aero-purple' },
            { open: '#~,PK~,', close: '~,', className: 'gel-gair-chip gel-aero-pink' },
            { open: '#~,W~,', close: '~,', className: 'gel-gair-chip gel-aero-white' },
            { open: '#~,FG~,', close: '~,', className: 'gel-gair-chip gel-aero-fog' },
            { open: '#~,SL~,', close: '~,', className: 'gel-gair-chip gel-aero-slate' },
            { open: '#~,BK~,', close: '~,', className: 'gel-gair-chip gel-aero-black' },
            { open: '#%,R%,', close: '%,', className: 'gel-pearl-chip gel-aero-red' },
            { open: '#%,O%,', close: '%,', className: 'gel-pearl-chip gel-aero-orange' },
            { open: '#%,GL%,', close: '%,', className: 'gel-pearl-chip gel-aero-gold' },
            { open: '#%,Y%,', close: '%,', className: 'gel-pearl-chip gel-aero-yellow' },
            { open: '#%,L%,', close: '%,', className: 'gel-pearl-chip gel-aero-lime' },
            { open: '#%,G%,', close: '%,', className: 'gel-pearl-chip gel-aero-green' },
            { open: '#%,TU%,', close: '%,', className: 'gel-pearl-chip gel-aero-turquoise' },
            { open: '#%,T%,', close: '%,', className: 'gel-pearl-chip gel-aero-teal' },
            { open: '#%,C%,', close: '%,', className: 'gel-pearl-chip gel-aero-cyan' },
            { open: '#%,B%,', close: '%,', className: 'gel-pearl-chip gel-aero-blue' },
            { open: '#%,PR%,', close: '%,', className: 'gel-pearl-chip gel-aero-purple' },
            { open: '#%,PK%,', close: '%,', className: 'gel-pearl-chip gel-aero-pink' },
            { open: '#%,W%,', close: '%,', className: 'gel-pearl-chip gel-aero-white' },
            { open: '#%,FG%,', close: '%,', className: 'gel-pearl-chip gel-aero-fog' },
            { open: '#%,SL%,', close: '%,', className: 'gel-pearl-chip gel-aero-slate' },
            { open: '#%,BK%,', close: '%,', className: 'gel-pearl-chip gel-aero-black' },
            { open: '#&,R&,', close: '&,', className: 'gel-peppermint-chip gel-aero-red' },
            { open: '#&,O&,', close: '&,', className: 'gel-peppermint-chip gel-aero-orange' },
            { open: '#&,GL&,', close: '&,', className: 'gel-peppermint-chip gel-aero-gold' },
            { open: '#&,Y&,', close: '&,', className: 'gel-peppermint-chip gel-aero-yellow' },
            { open: '#&,L&,', close: '&,', className: 'gel-peppermint-chip gel-aero-lime' },
            { open: '#&,G&,', close: '&,', className: 'gel-peppermint-chip gel-aero-green' },
            { open: '#&,TU&,', close: '&,', className: 'gel-peppermint-chip gel-aero-turquoise' },
            { open: '#&,T&,', close: '&,', className: 'gel-peppermint-chip gel-aero-teal' },
            { open: '#&,C&,', close: '&,', className: 'gel-peppermint-chip gel-aero-cyan' },
            { open: '#&,B&,', close: '&,', className: 'gel-peppermint-chip gel-aero-blue' },
            { open: '#&,PR&,', close: '&,', className: 'gel-peppermint-chip gel-aero-purple' },
            { open: '#&,PK&,', close: '&,', className: 'gel-peppermint-chip gel-aero-pink' },
            { open: '#&,W&,', close: '&,', className: 'gel-peppermint-chip gel-aero-white' },
            { open: '#&,FG&,', close: '&,', className: 'gel-peppermint-chip gel-aero-fog' },
            { open: '#&,SL&,', close: '&,', className: 'gel-peppermint-chip gel-aero-slate' },
            { open: '#&,BK&,', close: '&,', className: 'gel-peppermint-chip gel-aero-black' },
            { open: '#^,R^,', close: '^,', className: 'gel-neon-chip gel-aero-red' },
            { open: '#^,O^,', close: '^,', className: 'gel-neon-chip gel-aero-orange' },
            { open: '#^,GL^,', close: '^,', className: 'gel-neon-chip gel-aero-gold' },
            { open: '#^,Y^,', close: '^,', className: 'gel-neon-chip gel-aero-yellow' },
            { open: '#^,L^,', close: '^,', className: 'gel-neon-chip gel-aero-lime' },
            { open: '#^,G^,', close: '^,', className: 'gel-neon-chip gel-aero-green' },
            { open: '#^,TU^,', close: '^,', className: 'gel-neon-chip gel-aero-turquoise' },
            { open: '#^,T^,', close: '^,', className: 'gel-neon-chip gel-aero-teal' },
            { open: '#^,C^,', close: '^,', className: 'gel-neon-chip gel-aero-cyan' },
            { open: '#^,B^,', close: '^,', className: 'gel-neon-chip gel-aero-blue' },
            { open: '#^,PR^,', close: '^,', className: 'gel-neon-chip gel-aero-purple' },
            { open: '#^,PK^,', close: '^,', className: 'gel-neon-chip gel-aero-pink' },
            { open: '#^,W^,', close: '^,', className: 'gel-neon-chip gel-aero-white' },
            { open: '#^,FG^,', close: '^,', className: 'gel-neon-chip gel-aero-fog' },
            { open: '#^,SL^,', close: '^,', className: 'gel-neon-chip gel-aero-slate' },
            { open: '#^,BK^,', close: '^,', className: 'gel-neon-chip gel-aero-black' },
            { open: '#+,R+,', close: '+,', className: 'gel-facet-chip gel-aero-red' },
            { open: '#+,O+,', close: '+,', className: 'gel-facet-chip gel-aero-orange' },
            { open: '#+,GL+,', close: '+,', className: 'gel-facet-chip gel-aero-gold' },
            { open: '#+,Y+,', close: '+,', className: 'gel-facet-chip gel-aero-yellow' },
            { open: '#+,L+,', close: '+,', className: 'gel-facet-chip gel-aero-lime' },
            { open: '#+,G+,', close: '+,', className: 'gel-facet-chip gel-aero-green' },
            { open: '#+,TU+,', close: '+,', className: 'gel-facet-chip gel-aero-turquoise' },
            { open: '#+,T+,', close: '+,', className: 'gel-facet-chip gel-aero-teal' },
            { open: '#+,C+,', close: '+,', className: 'gel-facet-chip gel-aero-cyan' },
            { open: '#+,B+,', close: '+,', className: 'gel-facet-chip gel-aero-blue' },
            { open: '#+,PR+,', close: '+,', className: 'gel-facet-chip gel-aero-purple' },
            { open: '#+,PK+,', close: '+,', className: 'gel-facet-chip gel-aero-pink' },
            { open: '#+,W+,', close: '+,', className: 'gel-facet-chip gel-aero-white' },
            { open: '#+,FG+,', close: '+,', className: 'gel-facet-chip gel-aero-fog' },
            { open: '#+,SL+,', close: '+,', className: 'gel-facet-chip gel-aero-slate' },
            { open: '#+,BK+,', close: '+,', className: 'gel-facet-chip gel-aero-black' },
            { open: '#!,R!,', close: '!,', className: 'gel-lumen-chip gel-aero-red' },
            { open: '#!,O!,', close: '!,', className: 'gel-lumen-chip gel-aero-orange' },
            { open: '#!,GL!,', close: '!,', className: 'gel-lumen-chip gel-aero-gold' },
            { open: '#!,Y!,', close: '!,', className: 'gel-lumen-chip gel-aero-yellow' },
            { open: '#!,L!,', close: '!,', className: 'gel-lumen-chip gel-aero-lime' },
            { open: '#!,G!,', close: '!,', className: 'gel-lumen-chip gel-aero-green' },
            { open: '#!,TU!,', close: '!,', className: 'gel-lumen-chip gel-aero-turquoise' },
            { open: '#!,T!,', close: '!,', className: 'gel-lumen-chip gel-aero-teal' },
            { open: '#!,C!,', close: '!,', className: 'gel-lumen-chip gel-aero-cyan' },
            { open: '#!,B!,', close: '!,', className: 'gel-lumen-chip gel-aero-blue' },
            { open: '#!,PR!,', close: '!,', className: 'gel-lumen-chip gel-aero-purple' },
            { open: '#!,PK!,', close: '!,', className: 'gel-lumen-chip gel-aero-pink' },
            { open: '#!,W!,', close: '!,', className: 'gel-lumen-chip gel-aero-white' },
            { open: '#!,FG!,', close: '!,', className: 'gel-lumen-chip gel-aero-fog' },
            { open: '#!,SL!,', close: '!,', className: 'gel-lumen-chip gel-aero-slate' },
            { open: '#!,BK!,', close: '!,', className: 'gel-lumen-chip gel-aero-black' },
            { open: '#*,R*,', close: '*,', className: 'gel-sunray-chip gel-aero-red' },
            { open: '#*,O*,', close: '*,', className: 'gel-sunray-chip gel-aero-orange' },
            { open: '#*,GL*,', close: '*,', className: 'gel-sunray-chip gel-aero-gold' },
            { open: '#*,Y*,', close: '*,', className: 'gel-sunray-chip gel-aero-yellow' },
            { open: '#*,L*,', close: '*,', className: 'gel-sunray-chip gel-aero-lime' },
            { open: '#*,G*,', close: '*,', className: 'gel-sunray-chip gel-aero-green' },
            { open: '#*,TU*,', close: '*,', className: 'gel-sunray-chip gel-aero-turquoise' },
            { open: '#*,T*,', close: '*,', className: 'gel-sunray-chip gel-aero-teal' },
            { open: '#*,C*,', close: '*,', className: 'gel-sunray-chip gel-aero-cyan' },
            { open: '#*,B*,', close: '*,', className: 'gel-sunray-chip gel-aero-blue' },
            { open: '#*,PR*,', close: '*,', className: 'gel-sunray-chip gel-aero-purple' },
            { open: '#*,PK*,', close: '*,', className: 'gel-sunray-chip gel-aero-pink' },
            { open: '#*,W*,', close: '*,', className: 'gel-sunray-chip gel-aero-white' },
            { open: '#*,FG*,', close: '*,', className: 'gel-sunray-chip gel-aero-fog' },
            { open: '#*,SL*,', close: '*,', className: 'gel-sunray-chip gel-aero-slate' },
            { open: '#*,BK*,', close: '*,', className: 'gel-sunray-chip gel-aero-black' },
            { open: '#^;R^;', close: '^;', className: 'gel-gleam-chip gel-aero-red' },
            { open: '#^;O^;', close: '^;', className: 'gel-gleam-chip gel-aero-orange' },
            { open: '#^;GL^;', close: '^;', className: 'gel-gleam-chip gel-aero-gold' },
            { open: '#^;Y^;', close: '^;', className: 'gel-gleam-chip gel-aero-yellow' },
            { open: '#^;L^;', close: '^;', className: 'gel-gleam-chip gel-aero-lime' },
            { open: '#^;G^;', close: '^;', className: 'gel-gleam-chip gel-aero-green' },
            { open: '#^;TU^;', close: '^;', className: 'gel-gleam-chip gel-aero-turquoise' },
            { open: '#^;T^;', close: '^;', className: 'gel-gleam-chip gel-aero-teal' },
            { open: '#^;C^;', close: '^;', className: 'gel-gleam-chip gel-aero-cyan' },
            { open: '#^;B^;', close: '^;', className: 'gel-gleam-chip gel-aero-blue' },
            { open: '#^;PR^;', close: '^;', className: 'gel-gleam-chip gel-aero-purple' },
            { open: '#^;PK^;', close: '^;', className: 'gel-gleam-chip gel-aero-pink' },
            { open: '#^;W^;', close: '^;', className: 'gel-gleam-chip gel-aero-white' },
            { open: '#^;FG^;', close: '^;', className: 'gel-gleam-chip gel-aero-fog' },
            { open: '#^;SL^;', close: '^;', className: 'gel-gleam-chip gel-aero-slate' },
            { open: '#^;BK^;', close: '^;', className: 'gel-gleam-chip gel-aero-black' },
            { open: '#&;R&;', close: '&;', className: 'gel-crescent-chip gel-aero-red' },
            { open: '#&;O&;', close: '&;', className: 'gel-crescent-chip gel-aero-orange' },
            { open: '#&;GL&;', close: '&;', className: 'gel-crescent-chip gel-aero-gold' },
            { open: '#&;Y&;', close: '&;', className: 'gel-crescent-chip gel-aero-yellow' },
            { open: '#&;L&;', close: '&;', className: 'gel-crescent-chip gel-aero-lime' },
            { open: '#&;G&;', close: '&;', className: 'gel-crescent-chip gel-aero-green' },
            { open: '#&;TU&;', close: '&;', className: 'gel-crescent-chip gel-aero-turquoise' },
            { open: '#&;T&;', close: '&;', className: 'gel-crescent-chip gel-aero-teal' },
            { open: '#&;C&;', close: '&;', className: 'gel-crescent-chip gel-aero-cyan' },
            { open: '#&;B&;', close: '&;', className: 'gel-crescent-chip gel-aero-blue' },
            { open: '#&;PR&;', close: '&;', className: 'gel-crescent-chip gel-aero-purple' },
            { open: '#&;PK&;', close: '&;', className: 'gel-crescent-chip gel-aero-pink' },
            { open: '#&;W&;', close: '&;', className: 'gel-crescent-chip gel-aero-white' },
            { open: '#&;FG&;', close: '&;', className: 'gel-crescent-chip gel-aero-fog' },
            { open: '#&;SL&;', close: '&;', className: 'gel-crescent-chip gel-aero-slate' },
            { open: '#&;BK&;', close: '&;', className: 'gel-crescent-chip gel-aero-black' },
            { open: '#%;R%;', close: '%;', className: 'gel-cabochon-chip gel-aero-red' },
            { open: '#%;O%;', close: '%;', className: 'gel-cabochon-chip gel-aero-orange' },
            { open: '#%;GL%;', close: '%;', className: 'gel-cabochon-chip gel-aero-gold' },
            { open: '#%;Y%;', close: '%;', className: 'gel-cabochon-chip gel-aero-yellow' },
            { open: '#%;L%;', close: '%;', className: 'gel-cabochon-chip gel-aero-lime' },
            { open: '#%;G%;', close: '%;', className: 'gel-cabochon-chip gel-aero-green' },
            { open: '#%;TU%;', close: '%;', className: 'gel-cabochon-chip gel-aero-turquoise' },
            { open: '#%;T%;', close: '%;', className: 'gel-cabochon-chip gel-aero-teal' },
            { open: '#%;C%;', close: '%;', className: 'gel-cabochon-chip gel-aero-cyan' },
            { open: '#%;B%;', close: '%;', className: 'gel-cabochon-chip gel-aero-blue' },
            { open: '#%;PR%;', close: '%;', className: 'gel-cabochon-chip gel-aero-purple' },
            { open: '#%;PK%;', close: '%;', className: 'gel-cabochon-chip gel-aero-pink' },
            { open: '#%;W%;', close: '%;', className: 'gel-cabochon-chip gel-aero-white' },
            { open: '#%;FG%;', close: '%;', className: 'gel-cabochon-chip gel-aero-fog' },
            { open: '#%;SL%;', close: '%;', className: 'gel-cabochon-chip gel-aero-slate' },
            { open: '#%;BK%;', close: '%;', className: 'gel-cabochon-chip gel-aero-black' },
            { open: '#+;R+;', close: '+;', className: 'gel-glassbar-chip gel-aero-red' },
            { open: '#+;O+;', close: '+;', className: 'gel-glassbar-chip gel-aero-orange' },
            { open: '#+;GL+;', close: '+;', className: 'gel-glassbar-chip gel-aero-gold' },
            { open: '#+;Y+;', close: '+;', className: 'gel-glassbar-chip gel-aero-yellow' },
            { open: '#+;L+;', close: '+;', className: 'gel-glassbar-chip gel-aero-lime' },
            { open: '#+;G+;', close: '+;', className: 'gel-glassbar-chip gel-aero-green' },
            { open: '#+;TU+;', close: '+;', className: 'gel-glassbar-chip gel-aero-turquoise' },
            { open: '#+;T+;', close: '+;', className: 'gel-glassbar-chip gel-aero-teal' },
            { open: '#+;C+;', close: '+;', className: 'gel-glassbar-chip gel-aero-cyan' },
            { open: '#+;B+;', close: '+;', className: 'gel-glassbar-chip gel-aero-blue' },
            { open: '#+;PR+;', close: '+;', className: 'gel-glassbar-chip gel-aero-purple' },
            { open: '#+;PK+;', close: '+;', className: 'gel-glassbar-chip gel-aero-pink' },
            { open: '#+;W+;', close: '+;', className: 'gel-glassbar-chip gel-aero-white' },
            { open: '#+;FG+;', close: '+;', className: 'gel-glassbar-chip gel-aero-fog' },
            { open: '#+;SL+;', close: '+;', className: 'gel-glassbar-chip gel-aero-slate' },
            { open: '#+;BK+;', close: '+;', className: 'gel-glassbar-chip gel-aero-black' },
            { open: '#!;R!;', close: '!;', className: 'gel-glimmer-chip gel-aero-red' },
            { open: '#!;O!;', close: '!;', className: 'gel-glimmer-chip gel-aero-orange' },
            { open: '#!;GL!;', close: '!;', className: 'gel-glimmer-chip gel-aero-gold' },
            { open: '#!;Y!;', close: '!;', className: 'gel-glimmer-chip gel-aero-yellow' },
            { open: '#!;L!;', close: '!;', className: 'gel-glimmer-chip gel-aero-lime' },
            { open: '#!;G!;', close: '!;', className: 'gel-glimmer-chip gel-aero-green' },
            { open: '#!;TU!;', close: '!;', className: 'gel-glimmer-chip gel-aero-turquoise' },
            { open: '#!;T!;', close: '!;', className: 'gel-glimmer-chip gel-aero-teal' },
            { open: '#!;C!;', close: '!;', className: 'gel-glimmer-chip gel-aero-cyan' },
            { open: '#!;B!;', close: '!;', className: 'gel-glimmer-chip gel-aero-blue' },
            { open: '#!;PR!;', close: '!;', className: 'gel-glimmer-chip gel-aero-purple' },
            { open: '#!;PK!;', close: '!;', className: 'gel-glimmer-chip gel-aero-pink' },
            { open: '#!;W!;', close: '!;', className: 'gel-glimmer-chip gel-aero-white' },
            { open: '#!;FG!;', close: '!;', className: 'gel-glimmer-chip gel-aero-fog' },
            { open: '#!;SL!;', close: '!;', className: 'gel-glimmer-chip gel-aero-slate' },
            { open: '#!;BK!;', close: '!;', className: 'gel-glimmer-chip gel-aero-black' },
            { open: '#:;R:;', close: ':;', className: 'gel-visor-chip gel-aero-red' },
            { open: '#:;O:;', close: ':;', className: 'gel-visor-chip gel-aero-orange' },
            { open: '#:;GL:;', close: ':;', className: 'gel-visor-chip gel-aero-gold' },
            { open: '#:;Y:;', close: ':;', className: 'gel-visor-chip gel-aero-yellow' },
            { open: '#:;L:;', close: ':;', className: 'gel-visor-chip gel-aero-lime' },
            { open: '#:;G:;', close: ':;', className: 'gel-visor-chip gel-aero-green' },
            { open: '#:;TU:;', close: ':;', className: 'gel-visor-chip gel-aero-turquoise' },
            { open: '#:;T:;', close: ':;', className: 'gel-visor-chip gel-aero-teal' },
            { open: '#:;C:;', close: ':;', className: 'gel-visor-chip gel-aero-cyan' },
            { open: '#:;B:;', close: ':;', className: 'gel-visor-chip gel-aero-blue' },
            { open: '#:;PR:;', close: ':;', className: 'gel-visor-chip gel-aero-purple' },
            { open: '#:;PK:;', close: ':;', className: 'gel-visor-chip gel-aero-pink' },
            { open: '#:;W:;', close: ':;', className: 'gel-visor-chip gel-aero-white' },
            { open: '#:;FG:;', close: ':;', className: 'gel-visor-chip gel-aero-fog' },
            { open: '#:;SL:;', close: ':;', className: 'gel-visor-chip gel-aero-slate' },
            { open: '#:;BK:;', close: ':;', className: 'gel-visor-chip gel-aero-black' },
            { open: '#||R||', close: '||', className: 'gel-dewdrop-chip gel-aero-red' },
            { open: '#||O||', close: '||', className: 'gel-dewdrop-chip gel-aero-orange' },
            { open: '#||GL||', close: '||', className: 'gel-dewdrop-chip gel-aero-gold' },
            { open: '#||Y||', close: '||', className: 'gel-dewdrop-chip gel-aero-yellow' },
            { open: '#||L||', close: '||', className: 'gel-dewdrop-chip gel-aero-lime' },
            { open: '#||G||', close: '||', className: 'gel-dewdrop-chip gel-aero-green' },
            { open: '#||TU||', close: '||', className: 'gel-dewdrop-chip gel-aero-turquoise' },
            { open: '#||T||', close: '||', className: 'gel-dewdrop-chip gel-aero-teal' },
            { open: '#||C||', close: '||', className: 'gel-dewdrop-chip gel-aero-cyan' },
            { open: '#||B||', close: '||', className: 'gel-dewdrop-chip gel-aero-blue' },
            { open: '#||PR||', close: '||', className: 'gel-dewdrop-chip gel-aero-purple' },
            { open: '#||PK||', close: '||', className: 'gel-dewdrop-chip gel-aero-pink' },
            { open: '#||W||', close: '||', className: 'gel-dewdrop-chip gel-aero-white' },
            { open: '#||FG||', close: '||', className: 'gel-dewdrop-chip gel-aero-fog' },
            { open: '#||SL||', close: '||', className: 'gel-dewdrop-chip gel-aero-slate' },
            { open: '#||BK||', close: '||', className: 'gel-dewdrop-chip gel-aero-black' },
            { open: '#==R==', close: '==', className: 'gel-chrome-chip gel-aero-red' },
            { open: '#==O==', close: '==', className: 'gel-chrome-chip gel-aero-orange' },
            { open: '#==GL==', close: '==', className: 'gel-chrome-chip gel-aero-gold' },
            { open: '#==Y==', close: '==', className: 'gel-chrome-chip gel-aero-yellow' },
            { open: '#==L==', close: '==', className: 'gel-chrome-chip gel-aero-lime' },
            { open: '#==G==', close: '==', className: 'gel-chrome-chip gel-aero-green' },
            { open: '#==TU==', close: '==', className: 'gel-chrome-chip gel-aero-turquoise' },
            { open: '#==T==', close: '==', className: 'gel-chrome-chip gel-aero-teal' },
            { open: '#==C==', close: '==', className: 'gel-chrome-chip gel-aero-cyan' },
            { open: '#==B==', close: '==', className: 'gel-chrome-chip gel-aero-blue' },
            { open: '#==PR==', close: '==', className: 'gel-chrome-chip gel-aero-purple' },
            { open: '#==PK==', close: '==', className: 'gel-chrome-chip gel-aero-pink' },
            { open: '#==W==', close: '==', className: 'gel-chrome-chip gel-aero-white' },
            { open: '#==FG==', close: '==', className: 'gel-chrome-chip gel-aero-fog' },
            { open: '#==SL==', close: '==', className: 'gel-chrome-chip gel-aero-slate' },
            { open: '#==BK==', close: '==', className: 'gel-chrome-chip gel-aero-black' },
            { open: '#<<R<<', close: '<<', className: 'gel-gem-chip gel-aero-red' },
            { open: '#<<O<<', close: '<<', className: 'gel-gem-chip gel-aero-orange' },
            { open: '#<<GL<<', close: '<<', className: 'gel-gem-chip gel-aero-gold' },
            { open: '#<<Y<<', close: '<<', className: 'gel-gem-chip gel-aero-yellow' },
            { open: '#<<L<<', close: '<<', className: 'gel-gem-chip gel-aero-lime' },
            { open: '#<<G<<', close: '<<', className: 'gel-gem-chip gel-aero-green' },
            { open: '#<<TU<<', close: '<<', className: 'gel-gem-chip gel-aero-turquoise' },
            { open: '#<<T<<', close: '<<', className: 'gel-gem-chip gel-aero-teal' },
            { open: '#<<C<<', close: '<<', className: 'gel-gem-chip gel-aero-cyan' },
            { open: '#<<B<<', close: '<<', className: 'gel-gem-chip gel-aero-blue' },
            { open: '#<<PR<<', close: '<<', className: 'gel-gem-chip gel-aero-purple' },
            { open: '#<<PK<<', close: '<<', className: 'gel-gem-chip gel-aero-pink' },
            { open: '#<<W<<', close: '<<', className: 'gel-gem-chip gel-aero-white' },
            { open: '#<<FG<<', close: '<<', className: 'gel-gem-chip gel-aero-fog' },
            { open: '#<<SL<<', close: '<<', className: 'gel-gem-chip gel-aero-slate' },
            { open: '#<<BK<<', close: '<<', className: 'gel-gem-chip gel-aero-black' },
            { open: '#>>R>>', close: '>>', className: 'gel-ember-chip gel-aero-red' },
            { open: '#>>O>>', close: '>>', className: 'gel-ember-chip gel-aero-orange' },
            { open: '#>>GL>>', close: '>>', className: 'gel-ember-chip gel-aero-gold' },
            { open: '#>>Y>>', close: '>>', className: 'gel-ember-chip gel-aero-yellow' },
            { open: '#>>L>>', close: '>>', className: 'gel-ember-chip gel-aero-lime' },
            { open: '#>>G>>', close: '>>', className: 'gel-ember-chip gel-aero-green' },
            { open: '#>>TU>>', close: '>>', className: 'gel-ember-chip gel-aero-turquoise' },
            { open: '#>>T>>', close: '>>', className: 'gel-ember-chip gel-aero-teal' },
            { open: '#>>C>>', close: '>>', className: 'gel-ember-chip gel-aero-cyan' },
            { open: '#>>B>>', close: '>>', className: 'gel-ember-chip gel-aero-blue' },
            { open: '#>>PR>>', close: '>>', className: 'gel-ember-chip gel-aero-purple' },
            { open: '#>>PK>>', close: '>>', className: 'gel-ember-chip gel-aero-pink' },
            { open: '#>>W>>', close: '>>', className: 'gel-ember-chip gel-aero-white' },
            { open: '#>>FG>>', close: '>>', className: 'gel-ember-chip gel-aero-fog' },
            { open: '#>>SL>>', close: '>>', className: 'gel-ember-chip gel-aero-slate' },
            { open: '#>>BK>>', close: '>>', className: 'gel-ember-chip gel-aero-black' },
            { open: '#~~R~~', close: '~~', className: 'gel-syrup-chip gel-aero-red' },
            { open: '#~~O~~', close: '~~', className: 'gel-syrup-chip gel-aero-orange' },
            { open: '#~~GL~~', close: '~~', className: 'gel-syrup-chip gel-aero-gold' },
            { open: '#~~Y~~', close: '~~', className: 'gel-syrup-chip gel-aero-yellow' },
            { open: '#~~L~~', close: '~~', className: 'gel-syrup-chip gel-aero-lime' },
            { open: '#~~G~~', close: '~~', className: 'gel-syrup-chip gel-aero-green' },
            { open: '#~~TU~~', close: '~~', className: 'gel-syrup-chip gel-aero-turquoise' },
            { open: '#~~T~~', close: '~~', className: 'gel-syrup-chip gel-aero-teal' },
            { open: '#~~C~~', close: '~~', className: 'gel-syrup-chip gel-aero-cyan' },
            { open: '#~~B~~', close: '~~', className: 'gel-syrup-chip gel-aero-blue' },
            { open: '#~~PR~~', close: '~~', className: 'gel-syrup-chip gel-aero-purple' },
            { open: '#~~PK~~', close: '~~', className: 'gel-syrup-chip gel-aero-pink' },
            { open: '#~~W~~', close: '~~', className: 'gel-syrup-chip gel-aero-white' },
            { open: '#~~FG~~', close: '~~', className: 'gel-syrup-chip gel-aero-fog' },
            { open: '#~~SL~~', close: '~~', className: 'gel-syrup-chip gel-aero-slate' },
            { open: '#~~BK~~', close: '~~', className: 'gel-syrup-chip gel-aero-black' },
            { open: '#!!R!!', close: '!!', className: 'gel-enamel-chip gel-aero-red' },
            { open: '#!!O!!', close: '!!', className: 'gel-enamel-chip gel-aero-orange' },
            { open: '#!!GL!!', close: '!!', className: 'gel-enamel-chip gel-aero-gold' },
            { open: '#!!Y!!', close: '!!', className: 'gel-enamel-chip gel-aero-yellow' },
            { open: '#!!L!!', close: '!!', className: 'gel-enamel-chip gel-aero-lime' },
            { open: '#!!G!!', close: '!!', className: 'gel-enamel-chip gel-aero-green' },
            { open: '#!!TU!!', close: '!!', className: 'gel-enamel-chip gel-aero-turquoise' },
            { open: '#!!T!!', close: '!!', className: 'gel-enamel-chip gel-aero-teal' },
            { open: '#!!C!!', close: '!!', className: 'gel-enamel-chip gel-aero-cyan' },
            { open: '#!!B!!', close: '!!', className: 'gel-enamel-chip gel-aero-blue' },
            { open: '#!!PR!!', close: '!!', className: 'gel-enamel-chip gel-aero-purple' },
            { open: '#!!PK!!', close: '!!', className: 'gel-enamel-chip gel-aero-pink' },
            { open: '#!!W!!', close: '!!', className: 'gel-enamel-chip gel-aero-white' },
            { open: '#!!FG!!', close: '!!', className: 'gel-enamel-chip gel-aero-fog' },
            { open: '#!!SL!!', close: '!!', className: 'gel-enamel-chip gel-aero-slate' },
            { open: '#!!BK!!', close: '!!', className: 'gel-enamel-chip gel-aero-black' },
            { open: '#::R::', close: '::', className: 'gel-soda-chip gel-aero-red' },
            { open: '#::O::', close: '::', className: 'gel-soda-chip gel-aero-orange' },
            { open: '#::GL::', close: '::', className: 'gel-soda-chip gel-aero-gold' },
            { open: '#::Y::', close: '::', className: 'gel-soda-chip gel-aero-yellow' },
            { open: '#::L::', close: '::', className: 'gel-soda-chip gel-aero-lime' },
            { open: '#::G::', close: '::', className: 'gel-soda-chip gel-aero-green' },
            { open: '#::TU::', close: '::', className: 'gel-soda-chip gel-aero-turquoise' },
            { open: '#::T::', close: '::', className: 'gel-soda-chip gel-aero-teal' },
            { open: '#::C::', close: '::', className: 'gel-soda-chip gel-aero-cyan' },
            { open: '#::B::', close: '::', className: 'gel-soda-chip gel-aero-blue' },
            { open: '#::PR::', close: '::', className: 'gel-soda-chip gel-aero-purple' },
            { open: '#::PK::', close: '::', className: 'gel-soda-chip gel-aero-pink' },
            { open: '#::W::', close: '::', className: 'gel-soda-chip gel-aero-white' },
            { open: '#::FG::', close: '::', className: 'gel-soda-chip gel-aero-fog' },
            { open: '#::SL::', close: '::', className: 'gel-soda-chip gel-aero-slate' },
            { open: '#::BK::', close: '::', className: 'gel-soda-chip gel-aero-black' },
            { open: '#^^R^^', close: '^^', className: 'gel-ripple-chip gel-aero-red' },
            { open: '#^^O^^', close: '^^', className: 'gel-ripple-chip gel-aero-orange' },
            { open: '#^^GL^^', close: '^^', className: 'gel-ripple-chip gel-aero-gold' },
            { open: '#^^Y^^', close: '^^', className: 'gel-ripple-chip gel-aero-yellow' },
            { open: '#^^L^^', close: '^^', className: 'gel-ripple-chip gel-aero-lime' },
            { open: '#^^G^^', close: '^^', className: 'gel-ripple-chip gel-aero-green' },
            { open: '#^^TU^^', close: '^^', className: 'gel-ripple-chip gel-aero-turquoise' },
            { open: '#^^T^^', close: '^^', className: 'gel-ripple-chip gel-aero-teal' },
            { open: '#^^C^^', close: '^^', className: 'gel-ripple-chip gel-aero-cyan' },
            { open: '#^^B^^', close: '^^', className: 'gel-ripple-chip gel-aero-blue' },
            { open: '#^^PR^^', close: '^^', className: 'gel-ripple-chip gel-aero-purple' },
            { open: '#^^PK^^', close: '^^', className: 'gel-ripple-chip gel-aero-pink' },
            { open: '#^^W^^', close: '^^', className: 'gel-ripple-chip gel-aero-white' },
            { open: '#^^FG^^', close: '^^', className: 'gel-ripple-chip gel-aero-fog' },
            { open: '#^^SL^^', close: '^^', className: 'gel-ripple-chip gel-aero-slate' },
            { open: '#^^BK^^', close: '^^', className: 'gel-ripple-chip gel-aero-black' },
            { open: '#&&R&&', close: '&&', className: 'gel-peel-chip gel-aero-red' },
            { open: '#&&O&&', close: '&&', className: 'gel-peel-chip gel-aero-orange' },
            { open: '#&&GL&&', close: '&&', className: 'gel-peel-chip gel-aero-gold' },
            { open: '#&&Y&&', close: '&&', className: 'gel-peel-chip gel-aero-yellow' },
            { open: '#&&L&&', close: '&&', className: 'gel-peel-chip gel-aero-lime' },
            { open: '#&&G&&', close: '&&', className: 'gel-peel-chip gel-aero-green' },
            { open: '#&&TU&&', close: '&&', className: 'gel-peel-chip gel-aero-turquoise' },
            { open: '#&&T&&', close: '&&', className: 'gel-peel-chip gel-aero-teal' },
            { open: '#&&C&&', close: '&&', className: 'gel-peel-chip gel-aero-cyan' },
            { open: '#&&B&&', close: '&&', className: 'gel-peel-chip gel-aero-blue' },
            { open: '#&&PR&&', close: '&&', className: 'gel-peel-chip gel-aero-purple' },
            { open: '#&&PK&&', close: '&&', className: 'gel-peel-chip gel-aero-pink' },
            { open: '#&&W&&', close: '&&', className: 'gel-peel-chip gel-aero-white' },
            { open: '#&&FG&&', close: '&&', className: 'gel-peel-chip gel-aero-fog' },
            { open: '#&&SL&&', close: '&&', className: 'gel-peel-chip gel-aero-slate' },
            { open: '#&&BK&&', close: '&&', className: 'gel-peel-chip gel-aero-black' },
            { open: '#++R++', close: '++', className: 'gel-opal-chip gel-aero-red' },
            { open: '#++O++', close: '++', className: 'gel-opal-chip gel-aero-orange' },
            { open: '#++GL++', close: '++', className: 'gel-opal-chip gel-aero-gold' },
            { open: '#++Y++', close: '++', className: 'gel-opal-chip gel-aero-yellow' },
            { open: '#++L++', close: '++', className: 'gel-opal-chip gel-aero-lime' },
            { open: '#++G++', close: '++', className: 'gel-opal-chip gel-aero-green' },
            { open: '#++TU++', close: '++', className: 'gel-opal-chip gel-aero-turquoise' },
            { open: '#++T++', close: '++', className: 'gel-opal-chip gel-aero-teal' },
            { open: '#++C++', close: '++', className: 'gel-opal-chip gel-aero-cyan' },
            { open: '#++B++', close: '++', className: 'gel-opal-chip gel-aero-blue' },
            { open: '#++PR++', close: '++', className: 'gel-opal-chip gel-aero-purple' },
            { open: '#++PK++', close: '++', className: 'gel-opal-chip gel-aero-pink' },
            { open: '#++W++', close: '++', className: 'gel-opal-chip gel-aero-white' },
            { open: '#++FG++', close: '++', className: 'gel-opal-chip gel-aero-fog' },
            { open: '#++SL++', close: '++', className: 'gel-opal-chip gel-aero-slate' },
            { open: '#++BK++', close: '++', className: 'gel-opal-chip gel-aero-black' },
            { open: '#((R((', close: '((', className: 'gel-quilt-chip gel-aero-red' },
            { open: '#((O((', close: '((', className: 'gel-quilt-chip gel-aero-orange' },
            { open: '#((GL((', close: '((', className: 'gel-quilt-chip gel-aero-gold' },
            { open: '#((Y((', close: '((', className: 'gel-quilt-chip gel-aero-yellow' },
            { open: '#((L((', close: '((', className: 'gel-quilt-chip gel-aero-lime' },
            { open: '#((G((', close: '((', className: 'gel-quilt-chip gel-aero-green' },
            { open: '#((TU((', close: '((', className: 'gel-quilt-chip gel-aero-turquoise' },
            { open: '#((T((', close: '((', className: 'gel-quilt-chip gel-aero-teal' },
            { open: '#((C((', close: '((', className: 'gel-quilt-chip gel-aero-cyan' },
            { open: '#((B((', close: '((', className: 'gel-quilt-chip gel-aero-blue' },
            { open: '#((PR((', close: '((', className: 'gel-quilt-chip gel-aero-purple' },
            { open: '#((PK((', close: '((', className: 'gel-quilt-chip gel-aero-pink' },
            { open: '#((W((', close: '((', className: 'gel-quilt-chip gel-aero-white' },
            { open: '#((FG((', close: '((', className: 'gel-quilt-chip gel-aero-fog' },
            { open: '#((SL((', close: '((', className: 'gel-quilt-chip gel-aero-slate' },
            { open: '#((BK((', close: '((', className: 'gel-quilt-chip gel-aero-black' },
            { open: '#))R))', close: '))', className: 'gel-polka-chip gel-aero-red' },
            { open: '#))O))', close: '))', className: 'gel-polka-chip gel-aero-orange' },
            { open: '#))GL))', close: '))', className: 'gel-polka-chip gel-aero-gold' },
            { open: '#))Y))', close: '))', className: 'gel-polka-chip gel-aero-yellow' },
            { open: '#))L))', close: '))', className: 'gel-polka-chip gel-aero-lime' },
            { open: '#))G))', close: '))', className: 'gel-polka-chip gel-aero-green' },
            { open: '#))TU))', close: '))', className: 'gel-polka-chip gel-aero-turquoise' },
            { open: '#))T))', close: '))', className: 'gel-polka-chip gel-aero-teal' },
            { open: '#))C))', close: '))', className: 'gel-polka-chip gel-aero-cyan' },
            { open: '#))B))', close: '))', className: 'gel-polka-chip gel-aero-blue' },
            { open: '#))PR))', close: '))', className: 'gel-polka-chip gel-aero-purple' },
            { open: '#))PK))', close: '))', className: 'gel-polka-chip gel-aero-pink' },
            { open: '#))W))', close: '))', className: 'gel-polka-chip gel-aero-white' },
            { open: '#))FG))', close: '))', className: 'gel-polka-chip gel-aero-fog' },
            { open: '#))SL))', close: '))', className: 'gel-polka-chip gel-aero-slate' },
            { open: '#))BK))', close: '))', className: 'gel-polka-chip gel-aero-black' },
            { open: '#%%R%%', close: '%%', className: 'gel-silk-chip gel-aero-red' },
            { open: '#%%O%%', close: '%%', className: 'gel-silk-chip gel-aero-orange' },
            { open: '#%%GL%%', close: '%%', className: 'gel-silk-chip gel-aero-gold' },
            { open: '#%%Y%%', close: '%%', className: 'gel-silk-chip gel-aero-yellow' },
            { open: '#%%L%%', close: '%%', className: 'gel-silk-chip gel-aero-lime' },
            { open: '#%%G%%', close: '%%', className: 'gel-silk-chip gel-aero-green' },
            { open: '#%%TU%%', close: '%%', className: 'gel-silk-chip gel-aero-turquoise' },
            { open: '#%%T%%', close: '%%', className: 'gel-silk-chip gel-aero-teal' },
            { open: '#%%C%%', close: '%%', className: 'gel-silk-chip gel-aero-cyan' },
            { open: '#%%B%%', close: '%%', className: 'gel-silk-chip gel-aero-blue' },
            { open: '#%%PR%%', close: '%%', className: 'gel-silk-chip gel-aero-purple' },
            { open: '#%%PK%%', close: '%%', className: 'gel-silk-chip gel-aero-pink' },
            { open: '#%%W%%', close: '%%', className: 'gel-silk-chip gel-aero-white' },
            { open: '#%%FG%%', close: '%%', className: 'gel-silk-chip gel-aero-fog' },
            { open: '#%%SL%%', close: '%%', className: 'gel-silk-chip gel-aero-slate' },
            { open: '#%%BK%%', close: '%%', className: 'gel-silk-chip gel-aero-black' },
            { open: '#|;R|;', close: '|;', className: 'gel-vignette-chip gel-aero-red' },
            { open: '#|;O|;', close: '|;', className: 'gel-vignette-chip gel-aero-orange' },
            { open: '#|;GL|;', close: '|;', className: 'gel-vignette-chip gel-aero-gold' },
            { open: '#|;Y|;', close: '|;', className: 'gel-vignette-chip gel-aero-yellow' },
            { open: '#|;L|;', close: '|;', className: 'gel-vignette-chip gel-aero-lime' },
            { open: '#|;G|;', close: '|;', className: 'gel-vignette-chip gel-aero-green' },
            { open: '#|;TU|;', close: '|;', className: 'gel-vignette-chip gel-aero-turquoise' },
            { open: '#|;T|;', close: '|;', className: 'gel-vignette-chip gel-aero-teal' },
            { open: '#|;C|;', close: '|;', className: 'gel-vignette-chip gel-aero-cyan' },
            { open: '#|;B|;', close: '|;', className: 'gel-vignette-chip gel-aero-blue' },
            { open: '#|;PR|;', close: '|;', className: 'gel-vignette-chip gel-aero-purple' },
            { open: '#|;PK|;', close: '|;', className: 'gel-vignette-chip gel-aero-pink' },
            { open: '#|;W|;', close: '|;', className: 'gel-vignette-chip gel-aero-white' },
            { open: '#|;FG|;', close: '|;', className: 'gel-vignette-chip gel-aero-fog' },
            { open: '#|;SL|;', close: '|;', className: 'gel-vignette-chip gel-aero-slate' },
            { open: '#|;BK|;', close: '|;', className: 'gel-vignette-chip gel-aero-black' },
            { open: '#=;R=;', close: '=;', className: 'gel-pane-chip gel-aero-red' },
            { open: '#=;O=;', close: '=;', className: 'gel-pane-chip gel-aero-orange' },
            { open: '#=;GL=;', close: '=;', className: 'gel-pane-chip gel-aero-gold' },
            { open: '#=;Y=;', close: '=;', className: 'gel-pane-chip gel-aero-yellow' },
            { open: '#=;L=;', close: '=;', className: 'gel-pane-chip gel-aero-lime' },
            { open: '#=;G=;', close: '=;', className: 'gel-pane-chip gel-aero-green' },
            { open: '#=;TU=;', close: '=;', className: 'gel-pane-chip gel-aero-turquoise' },
            { open: '#=;T=;', close: '=;', className: 'gel-pane-chip gel-aero-teal' },
            { open: '#=;C=;', close: '=;', className: 'gel-pane-chip gel-aero-cyan' },
            { open: '#=;B=;', close: '=;', className: 'gel-pane-chip gel-aero-blue' },
            { open: '#=;PR=;', close: '=;', className: 'gel-pane-chip gel-aero-purple' },
            { open: '#=;PK=;', close: '=;', className: 'gel-pane-chip gel-aero-pink' },
            { open: '#=;W=;', close: '=;', className: 'gel-pane-chip gel-aero-white' },
            { open: '#=;FG=;', close: '=;', className: 'gel-pane-chip gel-aero-fog' },
            { open: '#=;SL=;', close: '=;', className: 'gel-pane-chip gel-aero-slate' },
            { open: '#=;BK=;', close: '=;', className: 'gel-pane-chip gel-aero-black' },
            { open: '#}}R}}', close: '}}', className: 'gel-flare-chip gel-aero-red' },
            { open: '#}}O}}', close: '}}', className: 'gel-flare-chip gel-aero-orange' },
            { open: '#}}GL}}', close: '}}', className: 'gel-flare-chip gel-aero-gold' },
            { open: '#}}Y}}', close: '}}', className: 'gel-flare-chip gel-aero-yellow' },
            { open: '#}}L}}', close: '}}', className: 'gel-flare-chip gel-aero-lime' },
            { open: '#}}G}}', close: '}}', className: 'gel-flare-chip gel-aero-green' },
            { open: '#}}TU}}', close: '}}', className: 'gel-flare-chip gel-aero-turquoise' },
            { open: '#}}T}}', close: '}}', className: 'gel-flare-chip gel-aero-teal' },
            { open: '#}}C}}', close: '}}', className: 'gel-flare-chip gel-aero-cyan' },
            { open: '#}}B}}', close: '}}', className: 'gel-flare-chip gel-aero-blue' },
            { open: '#}}PR}}', close: '}}', className: 'gel-flare-chip gel-aero-purple' },
            { open: '#}}PK}}', close: '}}', className: 'gel-flare-chip gel-aero-pink' },
            { open: '#}}W}}', close: '}}', className: 'gel-flare-chip gel-aero-white' },
            { open: '#}}FG}}', close: '}}', className: 'gel-flare-chip gel-aero-fog' },
            { open: '#}}SL}}', close: '}}', className: 'gel-flare-chip gel-aero-slate' },
            { open: '#}}BK}}', close: '}}', className: 'gel-flare-chip gel-aero-black' },
            { open: '#~;R~;', close: '~;', className: 'gel-cap-chip gel-aero-red' },
            { open: '#~;O~;', close: '~;', className: 'gel-cap-chip gel-aero-orange' },
            { open: '#~;GL~;', close: '~;', className: 'gel-cap-chip gel-aero-gold' },
            { open: '#~;Y~;', close: '~;', className: 'gel-cap-chip gel-aero-yellow' },
            { open: '#~;L~;', close: '~;', className: 'gel-cap-chip gel-aero-lime' },
            { open: '#~;G~;', close: '~;', className: 'gel-cap-chip gel-aero-green' },
            { open: '#~;TU~;', close: '~;', className: 'gel-cap-chip gel-aero-turquoise' },
            { open: '#~;T~;', close: '~;', className: 'gel-cap-chip gel-aero-teal' },
            { open: '#~;C~;', close: '~;', className: 'gel-cap-chip gel-aero-cyan' },
            { open: '#~;B~;', close: '~;', className: 'gel-cap-chip gel-aero-blue' },
            { open: '#~;PR~;', close: '~;', className: 'gel-cap-chip gel-aero-purple' },
            { open: '#~;PK~;', close: '~;', className: 'gel-cap-chip gel-aero-pink' },
            { open: '#~;W~;', close: '~;', className: 'gel-cap-chip gel-aero-white' },
            { open: '#~;FG~;', close: '~;', className: 'gel-cap-chip gel-aero-fog' },
            { open: '#~;SL~;', close: '~;', className: 'gel-cap-chip gel-aero-slate' },
            { open: '#~;BK~;', close: '~;', className: 'gel-cap-chip gel-aero-black' },
            { open: '#,,R,,', close: ',,', className: 'gel-rain-chip gel-aero-red' },
            { open: '#,,O,,', close: ',,', className: 'gel-rain-chip gel-aero-orange' },
            { open: '#,,GL,,', close: ',,', className: 'gel-rain-chip gel-aero-gold' },
            { open: '#,,Y,,', close: ',,', className: 'gel-rain-chip gel-aero-yellow' },
            { open: '#,,L,,', close: ',,', className: 'gel-rain-chip gel-aero-lime' },
            { open: '#,,G,,', close: ',,', className: 'gel-rain-chip gel-aero-green' },
            { open: '#,,TU,,', close: ',,', className: 'gel-rain-chip gel-aero-turquoise' },
            { open: '#,,T,,', close: ',,', className: 'gel-rain-chip gel-aero-teal' },
            { open: '#,,C,,', close: ',,', className: 'gel-rain-chip gel-aero-cyan' },
            { open: '#,,B,,', close: ',,', className: 'gel-rain-chip gel-aero-blue' },
            { open: '#,,PR,,', close: ',,', className: 'gel-rain-chip gel-aero-purple' },
            { open: '#,,PK,,', close: ',,', className: 'gel-rain-chip gel-aero-pink' },
            { open: '#,,W,,', close: ',,', className: 'gel-rain-chip gel-aero-white' },
            { open: '#,,FG,,', close: ',,', className: 'gel-rain-chip gel-aero-fog' },
            { open: '#,,SL,,', close: ',,', className: 'gel-rain-chip gel-aero-slate' },
            { open: '#,,BK,,', close: ',,', className: 'gel-rain-chip gel-aero-black' },
            { open: '#--R--', close: '--', className: 'gel-slide-chip gel-aero-red' },
            { open: '#--O--', close: '--', className: 'gel-slide-chip gel-aero-orange' },
            { open: '#--GL--', close: '--', className: 'gel-slide-chip gel-aero-gold' },
            { open: '#--Y--', close: '--', className: 'gel-slide-chip gel-aero-yellow' },
            { open: '#--L--', close: '--', className: 'gel-slide-chip gel-aero-lime' },
            { open: '#--G--', close: '--', className: 'gel-slide-chip gel-aero-green' },
            { open: '#--TU--', close: '--', className: 'gel-slide-chip gel-aero-turquoise' },
            { open: '#--T--', close: '--', className: 'gel-slide-chip gel-aero-teal' },
            { open: '#--C--', close: '--', className: 'gel-slide-chip gel-aero-cyan' },
            { open: '#--B--', close: '--', className: 'gel-slide-chip gel-aero-blue' },
            { open: '#--PR--', close: '--', className: 'gel-slide-chip gel-aero-purple' },
            { open: '#--PK--', close: '--', className: 'gel-slide-chip gel-aero-pink' },
            { open: '#--W--', close: '--', className: 'gel-slide-chip gel-aero-white' },
            { open: '#--FG--', close: '--', className: 'gel-slide-chip gel-aero-fog' },
            { open: '#--SL--', close: '--', className: 'gel-slide-chip gel-aero-slate' },
            { open: '#--BK--', close: '--', className: 'gel-slide-chip gel-aero-black' },
            { open: '#]]R]]', close: ']]', className: 'gel-bokeh-chip gel-aero-red' },
            { open: '#]]O]]', close: ']]', className: 'gel-bokeh-chip gel-aero-orange' },
            { open: '#]]GL]]', close: ']]', className: 'gel-bokeh-chip gel-aero-gold' },
            { open: '#]]Y]]', close: ']]', className: 'gel-bokeh-chip gel-aero-yellow' },
            { open: '#]]L]]', close: ']]', className: 'gel-bokeh-chip gel-aero-lime' },
            { open: '#]]G]]', close: ']]', className: 'gel-bokeh-chip gel-aero-green' },
            { open: '#]]TU]]', close: ']]', className: 'gel-bokeh-chip gel-aero-turquoise' },
            { open: '#]]T]]', close: ']]', className: 'gel-bokeh-chip gel-aero-teal' },
            { open: '#]]C]]', close: ']]', className: 'gel-bokeh-chip gel-aero-cyan' },
            { open: '#]]B]]', close: ']]', className: 'gel-bokeh-chip gel-aero-blue' },
            { open: '#]]PR]]', close: ']]', className: 'gel-bokeh-chip gel-aero-purple' },
            { open: '#]]PK]]', close: ']]', className: 'gel-bokeh-chip gel-aero-pink' },
            { open: '#]]W]]', close: ']]', className: 'gel-bokeh-chip gel-aero-white' },
            { open: '#]]FG]]', close: ']]', className: 'gel-bokeh-chip gel-aero-fog' },
            { open: '#]]SL]]', close: ']]', className: 'gel-bokeh-chip gel-aero-slate' },
            { open: '#]]BK]]', close: ']]', className: 'gel-bokeh-chip gel-aero-black' },
            { open: '#|R|', close: '|', className: 'gel-glint-chip gel-aero-red' },
            { open: '#|O|', close: '|', className: 'gel-glint-chip gel-aero-orange' },
            { open: '#|GL|', close: '|', className: 'gel-glint-chip gel-aero-gold' },
            { open: '#|Y|', close: '|', className: 'gel-glint-chip gel-aero-yellow' },
            { open: '#|L|', close: '|', className: 'gel-glint-chip gel-aero-lime' },
            { open: '#|G|', close: '|', className: 'gel-glint-chip gel-aero-green' },
            { open: '#|TU|', close: '|', className: 'gel-glint-chip gel-aero-turquoise' },
            { open: '#|T|', close: '|', className: 'gel-glint-chip gel-aero-teal' },
            { open: '#|C|', close: '|', className: 'gel-glint-chip gel-aero-cyan' },
            { open: '#|B|', close: '|', className: 'gel-glint-chip gel-aero-blue' },
            { open: '#|PR|', close: '|', className: 'gel-glint-chip gel-aero-purple' },
            { open: '#|PK|', close: '|', className: 'gel-glint-chip gel-aero-pink' },
            { open: '#|W|', close: '|', className: 'gel-glint-chip gel-aero-white' },
            { open: '#|FG|', close: '|', className: 'gel-glint-chip gel-aero-fog' },
            { open: '#|SL|', close: '|', className: 'gel-glint-chip gel-aero-slate' },
            { open: '#|BK|', close: '|', className: 'gel-glint-chip gel-aero-black' },
            { open: '#=R=', close: '=', className: 'gel-backlit-chip gel-aero-red' },
            { open: '#=O=', close: '=', className: 'gel-backlit-chip gel-aero-orange' },
            { open: '#=GL=', close: '=', className: 'gel-backlit-chip gel-aero-gold' },
            { open: '#=Y=', close: '=', className: 'gel-backlit-chip gel-aero-yellow' },
            { open: '#=L=', close: '=', className: 'gel-backlit-chip gel-aero-lime' },
            { open: '#=G=', close: '=', className: 'gel-backlit-chip gel-aero-green' },
            { open: '#=TU=', close: '=', className: 'gel-backlit-chip gel-aero-turquoise' },
            { open: '#=T=', close: '=', className: 'gel-backlit-chip gel-aero-teal' },
            { open: '#=C=', close: '=', className: 'gel-backlit-chip gel-aero-cyan' },
            { open: '#=B=', close: '=', className: 'gel-backlit-chip gel-aero-blue' },
            { open: '#=PR=', close: '=', className: 'gel-backlit-chip gel-aero-purple' },
            { open: '#=PK=', close: '=', className: 'gel-backlit-chip gel-aero-pink' },
            { open: '#=W=', close: '=', className: 'gel-backlit-chip gel-aero-white' },
            { open: '#=FG=', close: '=', className: 'gel-backlit-chip gel-aero-fog' },
            { open: '#=SL=', close: '=', className: 'gel-backlit-chip gel-aero-slate' },
            { open: '#=BK=', close: '=', className: 'gel-backlit-chip gel-aero-black' },
            { open: '#<R<', close: '<', className: 'gel-ring-chip gel-aero-red' },
            { open: '#<O<', close: '<', className: 'gel-ring-chip gel-aero-orange' },
            { open: '#<GL<', close: '<', className: 'gel-ring-chip gel-aero-gold' },
            { open: '#<Y<', close: '<', className: 'gel-ring-chip gel-aero-yellow' },
            { open: '#<L<', close: '<', className: 'gel-ring-chip gel-aero-lime' },
            { open: '#<G<', close: '<', className: 'gel-ring-chip gel-aero-green' },
            { open: '#<TU<', close: '<', className: 'gel-ring-chip gel-aero-turquoise' },
            { open: '#<T<', close: '<', className: 'gel-ring-chip gel-aero-teal' },
            { open: '#<C<', close: '<', className: 'gel-ring-chip gel-aero-cyan' },
            { open: '#<B<', close: '<', className: 'gel-ring-chip gel-aero-blue' },
            { open: '#<PR<', close: '<', className: 'gel-ring-chip gel-aero-purple' },
            { open: '#<PK<', close: '<', className: 'gel-ring-chip gel-aero-pink' },
            { open: '#<W<', close: '<', className: 'gel-ring-chip gel-aero-white' },
            { open: '#<FG<', close: '<', className: 'gel-ring-chip gel-aero-fog' },
            { open: '#<SL<', close: '<', className: 'gel-ring-chip gel-aero-slate' },
            { open: '#<BK<', close: '<', className: 'gel-ring-chip gel-aero-black' },
            { open: '#_R_', close: '_', className: 'gel-obsidian-chip gel-aero-red' },
            { open: '#_O_', close: '_', className: 'gel-obsidian-chip gel-aero-orange' },
            { open: '#_GL_', close: '_', className: 'gel-obsidian-chip gel-aero-gold' },
            { open: '#_Y_', close: '_', className: 'gel-obsidian-chip gel-aero-yellow' },
            { open: '#_L_', close: '_', className: 'gel-obsidian-chip gel-aero-lime' },
            { open: '#_G_', close: '_', className: 'gel-obsidian-chip gel-aero-green' },
            { open: '#_TU_', close: '_', className: 'gel-obsidian-chip gel-aero-turquoise' },
            { open: '#_T_', close: '_', className: 'gel-obsidian-chip gel-aero-teal' },
            { open: '#_C_', close: '_', className: 'gel-obsidian-chip gel-aero-cyan' },
            { open: '#_B_', close: '_', className: 'gel-obsidian-chip gel-aero-blue' },
            { open: '#_PR_', close: '_', className: 'gel-obsidian-chip gel-aero-purple' },
            { open: '#_PK_', close: '_', className: 'gel-obsidian-chip gel-aero-pink' },
            { open: '#_W_', close: '_', className: 'gel-obsidian-chip gel-aero-white' },
            { open: '#_FG_', close: '_', className: 'gel-obsidian-chip gel-aero-fog' },
            { open: '#_SL_', close: '_', className: 'gel-obsidian-chip gel-aero-slate' },
            { open: '#_BK_', close: '_', className: 'gel-obsidian-chip gel-aero-black' },
            { open: '#$R$', close: '$', className: 'gel-prism-chip gel-aero-red' },
            { open: '#$O$', close: '$', className: 'gel-prism-chip gel-aero-orange' },
            { open: '#$GL$', close: '$', className: 'gel-prism-chip gel-aero-gold' },
            { open: '#$Y$', close: '$', className: 'gel-prism-chip gel-aero-yellow' },
            { open: '#$L$', close: '$', className: 'gel-prism-chip gel-aero-lime' },
            { open: '#$G$', close: '$', className: 'gel-prism-chip gel-aero-green' },
            { open: '#$TU$', close: '$', className: 'gel-prism-chip gel-aero-turquoise' },
            { open: '#$T$', close: '$', className: 'gel-prism-chip gel-aero-teal' },
            { open: '#$C$', close: '$', className: 'gel-prism-chip gel-aero-cyan' },
            { open: '#$B$', close: '$', className: 'gel-prism-chip gel-aero-blue' },
            { open: '#$PR$', close: '$', className: 'gel-prism-chip gel-aero-purple' },
            { open: '#$PK$', close: '$', className: 'gel-prism-chip gel-aero-pink' },
            { open: '#$W$', close: '$', className: 'gel-prism-chip gel-aero-white' },
            { open: '#$FG$', close: '$', className: 'gel-prism-chip gel-aero-fog' },
            { open: '#$SL$', close: '$', className: 'gel-prism-chip gel-aero-slate' },
            { open: '#$BK$', close: '$', className: 'gel-prism-chip gel-aero-black' },
            { open: '#!R!', close: '!', className: 'gel-tide-chip gel-aero-red' },
            { open: '#!O!', close: '!', className: 'gel-tide-chip gel-aero-orange' },
            { open: '#!GL!', close: '!', className: 'gel-tide-chip gel-aero-gold' },
            { open: '#!Y!', close: '!', className: 'gel-tide-chip gel-aero-yellow' },
            { open: '#!L!', close: '!', className: 'gel-tide-chip gel-aero-lime' },
            { open: '#!G!', close: '!', className: 'gel-tide-chip gel-aero-green' },
            { open: '#!TU!', close: '!', className: 'gel-tide-chip gel-aero-turquoise' },
            { open: '#!T!', close: '!', className: 'gel-tide-chip gel-aero-teal' },
            { open: '#!C!', close: '!', className: 'gel-tide-chip gel-aero-cyan' },
            { open: '#!B!', close: '!', className: 'gel-tide-chip gel-aero-blue' },
            { open: '#!PR!', close: '!', className: 'gel-tide-chip gel-aero-purple' },
            { open: '#!PK!', close: '!', className: 'gel-tide-chip gel-aero-pink' },
            { open: '#!W!', close: '!', className: 'gel-tide-chip gel-aero-white' },
            { open: '#!FG!', close: '!', className: 'gel-tide-chip gel-aero-fog' },
            { open: '#!SL!', close: '!', className: 'gel-tide-chip gel-aero-slate' },
            { open: '#!BK!', close: '!', className: 'gel-tide-chip gel-aero-black' },
            { open: '#~R~', close: '~', className: 'gel-well-chip gel-aero-red' },
            { open: '#~O~', close: '~', className: 'gel-well-chip gel-aero-orange' },
            { open: '#~GL~', close: '~', className: 'gel-well-chip gel-aero-gold' },
            { open: '#~Y~', close: '~', className: 'gel-well-chip gel-aero-yellow' },
            { open: '#~L~', close: '~', className: 'gel-well-chip gel-aero-lime' },
            { open: '#~G~', close: '~', className: 'gel-well-chip gel-aero-green' },
            { open: '#~TU~', close: '~', className: 'gel-well-chip gel-aero-turquoise' },
            { open: '#~T~', close: '~', className: 'gel-well-chip gel-aero-teal' },
            { open: '#~C~', close: '~', className: 'gel-well-chip gel-aero-cyan' },
            { open: '#~B~', close: '~', className: 'gel-well-chip gel-aero-blue' },
            { open: '#~PR~', close: '~', className: 'gel-well-chip gel-aero-purple' },
            { open: '#~PK~', close: '~', className: 'gel-well-chip gel-aero-pink' },
            { open: '#~W~', close: '~', className: 'gel-well-chip gel-aero-white' },
            { open: '#~FG~', close: '~', className: 'gel-well-chip gel-aero-fog' },
            { open: '#~SL~', close: '~', className: 'gel-well-chip gel-aero-slate' },
            { open: '#~BK~', close: '~', className: 'gel-well-chip gel-aero-black' },
            { open: '#!R!', close: '!', className: 'gel-satin-chip gel-satin-red' },
            { open: '#!O!', close: '!', className: 'gel-satin-chip gel-satin-orange' },
            { open: '#!GL!', close: '!', className: 'gel-satin-chip gel-satin-gold' },
            { open: '#!Y!', close: '!', className: 'gel-satin-chip gel-satin-yellow' },
            { open: '#!L!', close: '!', className: 'gel-satin-chip gel-satin-lime' },
            { open: '#!G!', close: '!', className: 'gel-satin-chip gel-satin-green' },
            { open: '#!TU!', close: '!', className: 'gel-satin-chip gel-satin-turquoise' },
            { open: '#!T!', close: '!', className: 'gel-satin-chip gel-satin-teal' },
            { open: '#!C!', close: '!', className: 'gel-satin-chip gel-satin-cyan' },
            { open: '#!B!', close: '!', className: 'gel-satin-chip gel-satin-blue' },
            { open: '#!PR!', close: '!', className: 'gel-satin-chip gel-satin-purple' },
            { open: '#!PK!', close: '!', className: 'gel-satin-chip gel-satin-pink' },
            { open: '#!W!', close: '!', className: 'gel-satin-chip gel-satin-white' },
            { open: '#!FG!', close: '!', className: 'gel-satin-chip gel-satin-fog' },
            { open: '#!SL!', close: '!', className: 'gel-satin-chip gel-satin-slate' },
            { open: '#!BK!', close: '!', className: 'gel-satin-chip gel-satin-black' },
            { open: '#?R?', close: '?', className: 'gel-glaze-chip gel-glaze-red' },
            { open: '#?O?', close: '?', className: 'gel-glaze-chip gel-glaze-orange' },
            { open: '#?GL?', close: '?', className: 'gel-glaze-chip gel-glaze-gold' },
            { open: '#?Y?', close: '?', className: 'gel-glaze-chip gel-glaze-yellow' },
            { open: '#?L?', close: '?', className: 'gel-glaze-chip gel-glaze-lime' },
            { open: '#?G?', close: '?', className: 'gel-glaze-chip gel-glaze-green' },
            { open: '#?TU?', close: '?', className: 'gel-glaze-chip gel-glaze-turquoise' },
            { open: '#?T?', close: '?', className: 'gel-glaze-chip gel-glaze-teal' },
            { open: '#?C?', close: '?', className: 'gel-glaze-chip gel-glaze-cyan' },
            { open: '#?B?', close: '?', className: 'gel-glaze-chip gel-glaze-blue' },
            { open: '#?PR?', close: '?', className: 'gel-glaze-chip gel-glaze-purple' },
            { open: '#?PK?', close: '?', className: 'gel-glaze-chip gel-glaze-pink' },
            { open: '#?W?', close: '?', className: 'gel-glaze-chip gel-glaze-white' },
            { open: '#?FG?', close: '?', className: 'gel-glaze-chip gel-glaze-fog' },
            { open: '#?SL?', close: '?', className: 'gel-glaze-chip gel-glaze-slate' },
            { open: '#?BK?', close: '?', className: 'gel-glaze-chip gel-glaze-black' },
            // Gel Series: %N%R%text%## (twenty numbered Bubble Chip cousins, same 16 colors; checked before the pills!)
            { open: '%10%R%', close: '%##', className: 'gel-sx-chip gel-sx-10 gel-sx-red' },
            { open: '%10%O%', close: '%##', className: 'gel-sx-chip gel-sx-10 gel-sx-orange' },
            { open: '%10%GL%', close: '%##', className: 'gel-sx-chip gel-sx-10 gel-sx-gold' },
            { open: '%10%Y%', close: '%##', className: 'gel-sx-chip gel-sx-10 gel-sx-yellow' },
            { open: '%10%L%', close: '%##', className: 'gel-sx-chip gel-sx-10 gel-sx-lime' },
            { open: '%10%G%', close: '%##', className: 'gel-sx-chip gel-sx-10 gel-sx-green' },
            { open: '%10%TU%', close: '%##', className: 'gel-sx-chip gel-sx-10 gel-sx-turquoise' },
            { open: '%10%T%', close: '%##', className: 'gel-sx-chip gel-sx-10 gel-sx-teal' },
            { open: '%10%C%', close: '%##', className: 'gel-sx-chip gel-sx-10 gel-sx-cyan' },
            { open: '%10%B%', close: '%##', className: 'gel-sx-chip gel-sx-10 gel-sx-blue' },
            { open: '%10%PR%', close: '%##', className: 'gel-sx-chip gel-sx-10 gel-sx-purple' },
            { open: '%10%PK%', close: '%##', className: 'gel-sx-chip gel-sx-10 gel-sx-pink' },
            { open: '%10%W%', close: '%##', className: 'gel-sx-chip gel-sx-10 gel-sx-white' },
            { open: '%10%FG%', close: '%##', className: 'gel-sx-chip gel-sx-10 gel-sx-fog' },
            { open: '%10%SL%', close: '%##', className: 'gel-sx-chip gel-sx-10 gel-sx-slate' },
            { open: '%10%BK%', close: '%##', className: 'gel-sx-chip gel-sx-10 gel-sx-black' },
            { open: '%9%R%', close: '%##', className: 'gel-sx-chip gel-sx-9 gel-sx-red' },
            { open: '%9%O%', close: '%##', className: 'gel-sx-chip gel-sx-9 gel-sx-orange' },
            { open: '%9%GL%', close: '%##', className: 'gel-sx-chip gel-sx-9 gel-sx-gold' },
            { open: '%9%Y%', close: '%##', className: 'gel-sx-chip gel-sx-9 gel-sx-yellow' },
            { open: '%9%L%', close: '%##', className: 'gel-sx-chip gel-sx-9 gel-sx-lime' },
            { open: '%9%G%', close: '%##', className: 'gel-sx-chip gel-sx-9 gel-sx-green' },
            { open: '%9%TU%', close: '%##', className: 'gel-sx-chip gel-sx-9 gel-sx-turquoise' },
            { open: '%9%T%', close: '%##', className: 'gel-sx-chip gel-sx-9 gel-sx-teal' },
            { open: '%9%C%', close: '%##', className: 'gel-sx-chip gel-sx-9 gel-sx-cyan' },
            { open: '%9%B%', close: '%##', className: 'gel-sx-chip gel-sx-9 gel-sx-blue' },
            { open: '%9%PR%', close: '%##', className: 'gel-sx-chip gel-sx-9 gel-sx-purple' },
            { open: '%9%PK%', close: '%##', className: 'gel-sx-chip gel-sx-9 gel-sx-pink' },
            { open: '%9%W%', close: '%##', className: 'gel-sx-chip gel-sx-9 gel-sx-white' },
            { open: '%9%FG%', close: '%##', className: 'gel-sx-chip gel-sx-9 gel-sx-fog' },
            { open: '%9%SL%', close: '%##', className: 'gel-sx-chip gel-sx-9 gel-sx-slate' },
            { open: '%9%BK%', close: '%##', className: 'gel-sx-chip gel-sx-9 gel-sx-black' },
            { open: '%8%R%', close: '%##', className: 'gel-sx-chip gel-sx-8 gel-sx-red' },
            { open: '%8%O%', close: '%##', className: 'gel-sx-chip gel-sx-8 gel-sx-orange' },
            { open: '%8%GL%', close: '%##', className: 'gel-sx-chip gel-sx-8 gel-sx-gold' },
            { open: '%8%Y%', close: '%##', className: 'gel-sx-chip gel-sx-8 gel-sx-yellow' },
            { open: '%8%L%', close: '%##', className: 'gel-sx-chip gel-sx-8 gel-sx-lime' },
            { open: '%8%G%', close: '%##', className: 'gel-sx-chip gel-sx-8 gel-sx-green' },
            { open: '%8%TU%', close: '%##', className: 'gel-sx-chip gel-sx-8 gel-sx-turquoise' },
            { open: '%8%T%', close: '%##', className: 'gel-sx-chip gel-sx-8 gel-sx-teal' },
            { open: '%8%C%', close: '%##', className: 'gel-sx-chip gel-sx-8 gel-sx-cyan' },
            { open: '%8%B%', close: '%##', className: 'gel-sx-chip gel-sx-8 gel-sx-blue' },
            { open: '%8%PR%', close: '%##', className: 'gel-sx-chip gel-sx-8 gel-sx-purple' },
            { open: '%8%PK%', close: '%##', className: 'gel-sx-chip gel-sx-8 gel-sx-pink' },
            { open: '%8%W%', close: '%##', className: 'gel-sx-chip gel-sx-8 gel-sx-white' },
            { open: '%8%FG%', close: '%##', className: 'gel-sx-chip gel-sx-8 gel-sx-fog' },
            { open: '%8%SL%', close: '%##', className: 'gel-sx-chip gel-sx-8 gel-sx-slate' },
            { open: '%8%BK%', close: '%##', className: 'gel-sx-chip gel-sx-8 gel-sx-black' },
            { open: '%7%R%', close: '%##', className: 'gel-sx-chip gel-sx-7 gel-sx-red' },
            { open: '%7%O%', close: '%##', className: 'gel-sx-chip gel-sx-7 gel-sx-orange' },
            { open: '%7%GL%', close: '%##', className: 'gel-sx-chip gel-sx-7 gel-sx-gold' },
            { open: '%7%Y%', close: '%##', className: 'gel-sx-chip gel-sx-7 gel-sx-yellow' },
            { open: '%7%L%', close: '%##', className: 'gel-sx-chip gel-sx-7 gel-sx-lime' },
            { open: '%7%G%', close: '%##', className: 'gel-sx-chip gel-sx-7 gel-sx-green' },
            { open: '%7%TU%', close: '%##', className: 'gel-sx-chip gel-sx-7 gel-sx-turquoise' },
            { open: '%7%T%', close: '%##', className: 'gel-sx-chip gel-sx-7 gel-sx-teal' },
            { open: '%7%C%', close: '%##', className: 'gel-sx-chip gel-sx-7 gel-sx-cyan' },
            { open: '%7%B%', close: '%##', className: 'gel-sx-chip gel-sx-7 gel-sx-blue' },
            { open: '%7%PR%', close: '%##', className: 'gel-sx-chip gel-sx-7 gel-sx-purple' },
            { open: '%7%PK%', close: '%##', className: 'gel-sx-chip gel-sx-7 gel-sx-pink' },
            { open: '%7%W%', close: '%##', className: 'gel-sx-chip gel-sx-7 gel-sx-white' },
            { open: '%7%FG%', close: '%##', className: 'gel-sx-chip gel-sx-7 gel-sx-fog' },
            { open: '%7%SL%', close: '%##', className: 'gel-sx-chip gel-sx-7 gel-sx-slate' },
            { open: '%7%BK%', close: '%##', className: 'gel-sx-chip gel-sx-7 gel-sx-black' },
            { open: '%6%R%', close: '%##', className: 'gel-sx-chip gel-sx-6 gel-sx-red' },
            { open: '%6%O%', close: '%##', className: 'gel-sx-chip gel-sx-6 gel-sx-orange' },
            { open: '%6%GL%', close: '%##', className: 'gel-sx-chip gel-sx-6 gel-sx-gold' },
            { open: '%6%Y%', close: '%##', className: 'gel-sx-chip gel-sx-6 gel-sx-yellow' },
            { open: '%6%L%', close: '%##', className: 'gel-sx-chip gel-sx-6 gel-sx-lime' },
            { open: '%6%G%', close: '%##', className: 'gel-sx-chip gel-sx-6 gel-sx-green' },
            { open: '%6%TU%', close: '%##', className: 'gel-sx-chip gel-sx-6 gel-sx-turquoise' },
            { open: '%6%T%', close: '%##', className: 'gel-sx-chip gel-sx-6 gel-sx-teal' },
            { open: '%6%C%', close: '%##', className: 'gel-sx-chip gel-sx-6 gel-sx-cyan' },
            { open: '%6%B%', close: '%##', className: 'gel-sx-chip gel-sx-6 gel-sx-blue' },
            { open: '%6%PR%', close: '%##', className: 'gel-sx-chip gel-sx-6 gel-sx-purple' },
            { open: '%6%PK%', close: '%##', className: 'gel-sx-chip gel-sx-6 gel-sx-pink' },
            { open: '%6%W%', close: '%##', className: 'gel-sx-chip gel-sx-6 gel-sx-white' },
            { open: '%6%FG%', close: '%##', className: 'gel-sx-chip gel-sx-6 gel-sx-fog' },
            { open: '%6%SL%', close: '%##', className: 'gel-sx-chip gel-sx-6 gel-sx-slate' },
            { open: '%6%BK%', close: '%##', className: 'gel-sx-chip gel-sx-6 gel-sx-black' },
            { open: '%5%R%', close: '%##', className: 'gel-sx-chip gel-sx-5 gel-sx-red' },
            { open: '%5%O%', close: '%##', className: 'gel-sx-chip gel-sx-5 gel-sx-orange' },
            { open: '%5%GL%', close: '%##', className: 'gel-sx-chip gel-sx-5 gel-sx-gold' },
            { open: '%5%Y%', close: '%##', className: 'gel-sx-chip gel-sx-5 gel-sx-yellow' },
            { open: '%5%L%', close: '%##', className: 'gel-sx-chip gel-sx-5 gel-sx-lime' },
            { open: '%5%G%', close: '%##', className: 'gel-sx-chip gel-sx-5 gel-sx-green' },
            { open: '%5%TU%', close: '%##', className: 'gel-sx-chip gel-sx-5 gel-sx-turquoise' },
            { open: '%5%T%', close: '%##', className: 'gel-sx-chip gel-sx-5 gel-sx-teal' },
            { open: '%5%C%', close: '%##', className: 'gel-sx-chip gel-sx-5 gel-sx-cyan' },
            { open: '%5%B%', close: '%##', className: 'gel-sx-chip gel-sx-5 gel-sx-blue' },
            { open: '%5%PR%', close: '%##', className: 'gel-sx-chip gel-sx-5 gel-sx-purple' },
            { open: '%5%PK%', close: '%##', className: 'gel-sx-chip gel-sx-5 gel-sx-pink' },
            { open: '%5%W%', close: '%##', className: 'gel-sx-chip gel-sx-5 gel-sx-white' },
            { open: '%5%FG%', close: '%##', className: 'gel-sx-chip gel-sx-5 gel-sx-fog' },
            { open: '%5%SL%', close: '%##', className: 'gel-sx-chip gel-sx-5 gel-sx-slate' },
            { open: '%5%BK%', close: '%##', className: 'gel-sx-chip gel-sx-5 gel-sx-black' },
            { open: '%4%R%', close: '%##', className: 'gel-sx-chip gel-sx-4 gel-sx-red' },
            { open: '%4%O%', close: '%##', className: 'gel-sx-chip gel-sx-4 gel-sx-orange' },
            { open: '%4%GL%', close: '%##', className: 'gel-sx-chip gel-sx-4 gel-sx-gold' },
            { open: '%4%Y%', close: '%##', className: 'gel-sx-chip gel-sx-4 gel-sx-yellow' },
            { open: '%4%L%', close: '%##', className: 'gel-sx-chip gel-sx-4 gel-sx-lime' },
            { open: '%4%G%', close: '%##', className: 'gel-sx-chip gel-sx-4 gel-sx-green' },
            { open: '%4%TU%', close: '%##', className: 'gel-sx-chip gel-sx-4 gel-sx-turquoise' },
            { open: '%4%T%', close: '%##', className: 'gel-sx-chip gel-sx-4 gel-sx-teal' },
            { open: '%4%C%', close: '%##', className: 'gel-sx-chip gel-sx-4 gel-sx-cyan' },
            { open: '%4%B%', close: '%##', className: 'gel-sx-chip gel-sx-4 gel-sx-blue' },
            { open: '%4%PR%', close: '%##', className: 'gel-sx-chip gel-sx-4 gel-sx-purple' },
            { open: '%4%PK%', close: '%##', className: 'gel-sx-chip gel-sx-4 gel-sx-pink' },
            { open: '%4%W%', close: '%##', className: 'gel-sx-chip gel-sx-4 gel-sx-white' },
            { open: '%4%FG%', close: '%##', className: 'gel-sx-chip gel-sx-4 gel-sx-fog' },
            { open: '%4%SL%', close: '%##', className: 'gel-sx-chip gel-sx-4 gel-sx-slate' },
            { open: '%4%BK%', close: '%##', className: 'gel-sx-chip gel-sx-4 gel-sx-black' },
            { open: '%3%R%', close: '%##', className: 'gel-sx-chip gel-sx-3 gel-sx-red' },
            { open: '%3%O%', close: '%##', className: 'gel-sx-chip gel-sx-3 gel-sx-orange' },
            { open: '%3%GL%', close: '%##', className: 'gel-sx-chip gel-sx-3 gel-sx-gold' },
            { open: '%3%Y%', close: '%##', className: 'gel-sx-chip gel-sx-3 gel-sx-yellow' },
            { open: '%3%L%', close: '%##', className: 'gel-sx-chip gel-sx-3 gel-sx-lime' },
            { open: '%3%G%', close: '%##', className: 'gel-sx-chip gel-sx-3 gel-sx-green' },
            { open: '%3%TU%', close: '%##', className: 'gel-sx-chip gel-sx-3 gel-sx-turquoise' },
            { open: '%3%T%', close: '%##', className: 'gel-sx-chip gel-sx-3 gel-sx-teal' },
            { open: '%3%C%', close: '%##', className: 'gel-sx-chip gel-sx-3 gel-sx-cyan' },
            { open: '%3%B%', close: '%##', className: 'gel-sx-chip gel-sx-3 gel-sx-blue' },
            { open: '%3%PR%', close: '%##', className: 'gel-sx-chip gel-sx-3 gel-sx-purple' },
            { open: '%3%PK%', close: '%##', className: 'gel-sx-chip gel-sx-3 gel-sx-pink' },
            { open: '%3%W%', close: '%##', className: 'gel-sx-chip gel-sx-3 gel-sx-white' },
            { open: '%3%FG%', close: '%##', className: 'gel-sx-chip gel-sx-3 gel-sx-fog' },
            { open: '%3%SL%', close: '%##', className: 'gel-sx-chip gel-sx-3 gel-sx-slate' },
            { open: '%3%BK%', close: '%##', className: 'gel-sx-chip gel-sx-3 gel-sx-black' },
            { open: '%2%R%', close: '%##', className: 'gel-sx-chip gel-sx-2 gel-sx-red' },
            { open: '%2%O%', close: '%##', className: 'gel-sx-chip gel-sx-2 gel-sx-orange' },
            { open: '%2%GL%', close: '%##', className: 'gel-sx-chip gel-sx-2 gel-sx-gold' },
            { open: '%2%Y%', close: '%##', className: 'gel-sx-chip gel-sx-2 gel-sx-yellow' },
            { open: '%2%L%', close: '%##', className: 'gel-sx-chip gel-sx-2 gel-sx-lime' },
            { open: '%2%G%', close: '%##', className: 'gel-sx-chip gel-sx-2 gel-sx-green' },
            { open: '%2%TU%', close: '%##', className: 'gel-sx-chip gel-sx-2 gel-sx-turquoise' },
            { open: '%2%T%', close: '%##', className: 'gel-sx-chip gel-sx-2 gel-sx-teal' },
            { open: '%2%C%', close: '%##', className: 'gel-sx-chip gel-sx-2 gel-sx-cyan' },
            { open: '%2%B%', close: '%##', className: 'gel-sx-chip gel-sx-2 gel-sx-blue' },
            { open: '%2%PR%', close: '%##', className: 'gel-sx-chip gel-sx-2 gel-sx-purple' },
            { open: '%2%PK%', close: '%##', className: 'gel-sx-chip gel-sx-2 gel-sx-pink' },
            { open: '%2%W%', close: '%##', className: 'gel-sx-chip gel-sx-2 gel-sx-white' },
            { open: '%2%FG%', close: '%##', className: 'gel-sx-chip gel-sx-2 gel-sx-fog' },
            { open: '%2%SL%', close: '%##', className: 'gel-sx-chip gel-sx-2 gel-sx-slate' },
            { open: '%2%BK%', close: '%##', className: 'gel-sx-chip gel-sx-2 gel-sx-black' },
            { open: '%1%R%', close: '%##', className: 'gel-sx-chip gel-sx-1 gel-sx-red' },
            { open: '%1%O%', close: '%##', className: 'gel-sx-chip gel-sx-1 gel-sx-orange' },
            { open: '%1%GL%', close: '%##', className: 'gel-sx-chip gel-sx-1 gel-sx-gold' },
            { open: '%1%Y%', close: '%##', className: 'gel-sx-chip gel-sx-1 gel-sx-yellow' },
            { open: '%1%L%', close: '%##', className: 'gel-sx-chip gel-sx-1 gel-sx-lime' },
            { open: '%1%G%', close: '%##', className: 'gel-sx-chip gel-sx-1 gel-sx-green' },
            { open: '%1%TU%', close: '%##', className: 'gel-sx-chip gel-sx-1 gel-sx-turquoise' },
            { open: '%1%T%', close: '%##', className: 'gel-sx-chip gel-sx-1 gel-sx-teal' },
            { open: '%1%C%', close: '%##', className: 'gel-sx-chip gel-sx-1 gel-sx-cyan' },
            { open: '%1%B%', close: '%##', className: 'gel-sx-chip gel-sx-1 gel-sx-blue' },
            { open: '%1%PR%', close: '%##', className: 'gel-sx-chip gel-sx-1 gel-sx-purple' },
            { open: '%1%PK%', close: '%##', className: 'gel-sx-chip gel-sx-1 gel-sx-pink' },
            { open: '%1%W%', close: '%##', className: 'gel-sx-chip gel-sx-1 gel-sx-white' },
            { open: '%1%FG%', close: '%##', className: 'gel-sx-chip gel-sx-1 gel-sx-fog' },
            { open: '%1%SL%', close: '%##', className: 'gel-sx-chip gel-sx-1 gel-sx-slate' },
            { open: '%1%BK%', close: '%##', className: 'gel-sx-chip gel-sx-1 gel-sx-black' },
            { open: '%20%R%', close: '%##', className: 'gel-sx-chip gel-sx-20 gel-sx-red' },
            { open: '%20%O%', close: '%##', className: 'gel-sx-chip gel-sx-20 gel-sx-orange' },
            { open: '%20%GL%', close: '%##', className: 'gel-sx-chip gel-sx-20 gel-sx-gold' },
            { open: '%20%Y%', close: '%##', className: 'gel-sx-chip gel-sx-20 gel-sx-yellow' },
            { open: '%20%L%', close: '%##', className: 'gel-sx-chip gel-sx-20 gel-sx-lime' },
            { open: '%20%G%', close: '%##', className: 'gel-sx-chip gel-sx-20 gel-sx-green' },
            { open: '%20%TU%', close: '%##', className: 'gel-sx-chip gel-sx-20 gel-sx-turquoise' },
            { open: '%20%T%', close: '%##', className: 'gel-sx-chip gel-sx-20 gel-sx-teal' },
            { open: '%20%C%', close: '%##', className: 'gel-sx-chip gel-sx-20 gel-sx-cyan' },
            { open: '%20%B%', close: '%##', className: 'gel-sx-chip gel-sx-20 gel-sx-blue' },
            { open: '%20%PR%', close: '%##', className: 'gel-sx-chip gel-sx-20 gel-sx-purple' },
            { open: '%20%PK%', close: '%##', className: 'gel-sx-chip gel-sx-20 gel-sx-pink' },
            { open: '%20%W%', close: '%##', className: 'gel-sx-chip gel-sx-20 gel-sx-white' },
            { open: '%20%FG%', close: '%##', className: 'gel-sx-chip gel-sx-20 gel-sx-fog' },
            { open: '%20%SL%', close: '%##', className: 'gel-sx-chip gel-sx-20 gel-sx-slate' },
            { open: '%20%BK%', close: '%##', className: 'gel-sx-chip gel-sx-20 gel-sx-black' },
            { open: '%19%R%', close: '%##', className: 'gel-sx-chip gel-sx-19 gel-sx-red' },
            { open: '%19%O%', close: '%##', className: 'gel-sx-chip gel-sx-19 gel-sx-orange' },
            { open: '%19%GL%', close: '%##', className: 'gel-sx-chip gel-sx-19 gel-sx-gold' },
            { open: '%19%Y%', close: '%##', className: 'gel-sx-chip gel-sx-19 gel-sx-yellow' },
            { open: '%19%L%', close: '%##', className: 'gel-sx-chip gel-sx-19 gel-sx-lime' },
            { open: '%19%G%', close: '%##', className: 'gel-sx-chip gel-sx-19 gel-sx-green' },
            { open: '%19%TU%', close: '%##', className: 'gel-sx-chip gel-sx-19 gel-sx-turquoise' },
            { open: '%19%T%', close: '%##', className: 'gel-sx-chip gel-sx-19 gel-sx-teal' },
            { open: '%19%C%', close: '%##', className: 'gel-sx-chip gel-sx-19 gel-sx-cyan' },
            { open: '%19%B%', close: '%##', className: 'gel-sx-chip gel-sx-19 gel-sx-blue' },
            { open: '%19%PR%', close: '%##', className: 'gel-sx-chip gel-sx-19 gel-sx-purple' },
            { open: '%19%PK%', close: '%##', className: 'gel-sx-chip gel-sx-19 gel-sx-pink' },
            { open: '%19%W%', close: '%##', className: 'gel-sx-chip gel-sx-19 gel-sx-white' },
            { open: '%19%FG%', close: '%##', className: 'gel-sx-chip gel-sx-19 gel-sx-fog' },
            { open: '%19%SL%', close: '%##', className: 'gel-sx-chip gel-sx-19 gel-sx-slate' },
            { open: '%19%BK%', close: '%##', className: 'gel-sx-chip gel-sx-19 gel-sx-black' },
            { open: '%18%R%', close: '%##', className: 'gel-sx-chip gel-sx-18 gel-sx-red' },
            { open: '%18%O%', close: '%##', className: 'gel-sx-chip gel-sx-18 gel-sx-orange' },
            { open: '%18%GL%', close: '%##', className: 'gel-sx-chip gel-sx-18 gel-sx-gold' },
            { open: '%18%Y%', close: '%##', className: 'gel-sx-chip gel-sx-18 gel-sx-yellow' },
            { open: '%18%L%', close: '%##', className: 'gel-sx-chip gel-sx-18 gel-sx-lime' },
            { open: '%18%G%', close: '%##', className: 'gel-sx-chip gel-sx-18 gel-sx-green' },
            { open: '%18%TU%', close: '%##', className: 'gel-sx-chip gel-sx-18 gel-sx-turquoise' },
            { open: '%18%T%', close: '%##', className: 'gel-sx-chip gel-sx-18 gel-sx-teal' },
            { open: '%18%C%', close: '%##', className: 'gel-sx-chip gel-sx-18 gel-sx-cyan' },
            { open: '%18%B%', close: '%##', className: 'gel-sx-chip gel-sx-18 gel-sx-blue' },
            { open: '%18%PR%', close: '%##', className: 'gel-sx-chip gel-sx-18 gel-sx-purple' },
            { open: '%18%PK%', close: '%##', className: 'gel-sx-chip gel-sx-18 gel-sx-pink' },
            { open: '%18%W%', close: '%##', className: 'gel-sx-chip gel-sx-18 gel-sx-white' },
            { open: '%18%FG%', close: '%##', className: 'gel-sx-chip gel-sx-18 gel-sx-fog' },
            { open: '%18%SL%', close: '%##', className: 'gel-sx-chip gel-sx-18 gel-sx-slate' },
            { open: '%18%BK%', close: '%##', className: 'gel-sx-chip gel-sx-18 gel-sx-black' },
            { open: '%17%R%', close: '%##', className: 'gel-sx-chip gel-sx-17 gel-sx-red' },
            { open: '%17%O%', close: '%##', className: 'gel-sx-chip gel-sx-17 gel-sx-orange' },
            { open: '%17%GL%', close: '%##', className: 'gel-sx-chip gel-sx-17 gel-sx-gold' },
            { open: '%17%Y%', close: '%##', className: 'gel-sx-chip gel-sx-17 gel-sx-yellow' },
            { open: '%17%L%', close: '%##', className: 'gel-sx-chip gel-sx-17 gel-sx-lime' },
            { open: '%17%G%', close: '%##', className: 'gel-sx-chip gel-sx-17 gel-sx-green' },
            { open: '%17%TU%', close: '%##', className: 'gel-sx-chip gel-sx-17 gel-sx-turquoise' },
            { open: '%17%T%', close: '%##', className: 'gel-sx-chip gel-sx-17 gel-sx-teal' },
            { open: '%17%C%', close: '%##', className: 'gel-sx-chip gel-sx-17 gel-sx-cyan' },
            { open: '%17%B%', close: '%##', className: 'gel-sx-chip gel-sx-17 gel-sx-blue' },
            { open: '%17%PR%', close: '%##', className: 'gel-sx-chip gel-sx-17 gel-sx-purple' },
            { open: '%17%PK%', close: '%##', className: 'gel-sx-chip gel-sx-17 gel-sx-pink' },
            { open: '%17%W%', close: '%##', className: 'gel-sx-chip gel-sx-17 gel-sx-white' },
            { open: '%17%FG%', close: '%##', className: 'gel-sx-chip gel-sx-17 gel-sx-fog' },
            { open: '%17%SL%', close: '%##', className: 'gel-sx-chip gel-sx-17 gel-sx-slate' },
            { open: '%17%BK%', close: '%##', className: 'gel-sx-chip gel-sx-17 gel-sx-black' },
            { open: '%16%R%', close: '%##', className: 'gel-sx-chip gel-sx-16 gel-sx-red' },
            { open: '%16%O%', close: '%##', className: 'gel-sx-chip gel-sx-16 gel-sx-orange' },
            { open: '%16%GL%', close: '%##', className: 'gel-sx-chip gel-sx-16 gel-sx-gold' },
            { open: '%16%Y%', close: '%##', className: 'gel-sx-chip gel-sx-16 gel-sx-yellow' },
            { open: '%16%L%', close: '%##', className: 'gel-sx-chip gel-sx-16 gel-sx-lime' },
            { open: '%16%G%', close: '%##', className: 'gel-sx-chip gel-sx-16 gel-sx-green' },
            { open: '%16%TU%', close: '%##', className: 'gel-sx-chip gel-sx-16 gel-sx-turquoise' },
            { open: '%16%T%', close: '%##', className: 'gel-sx-chip gel-sx-16 gel-sx-teal' },
            { open: '%16%C%', close: '%##', className: 'gel-sx-chip gel-sx-16 gel-sx-cyan' },
            { open: '%16%B%', close: '%##', className: 'gel-sx-chip gel-sx-16 gel-sx-blue' },
            { open: '%16%PR%', close: '%##', className: 'gel-sx-chip gel-sx-16 gel-sx-purple' },
            { open: '%16%PK%', close: '%##', className: 'gel-sx-chip gel-sx-16 gel-sx-pink' },
            { open: '%16%W%', close: '%##', className: 'gel-sx-chip gel-sx-16 gel-sx-white' },
            { open: '%16%FG%', close: '%##', className: 'gel-sx-chip gel-sx-16 gel-sx-fog' },
            { open: '%16%SL%', close: '%##', className: 'gel-sx-chip gel-sx-16 gel-sx-slate' },
            { open: '%16%BK%', close: '%##', className: 'gel-sx-chip gel-sx-16 gel-sx-black' },
            { open: '%15%R%', close: '%##', className: 'gel-sx-chip gel-sx-15 gel-sx-red' },
            { open: '%15%O%', close: '%##', className: 'gel-sx-chip gel-sx-15 gel-sx-orange' },
            { open: '%15%GL%', close: '%##', className: 'gel-sx-chip gel-sx-15 gel-sx-gold' },
            { open: '%15%Y%', close: '%##', className: 'gel-sx-chip gel-sx-15 gel-sx-yellow' },
            { open: '%15%L%', close: '%##', className: 'gel-sx-chip gel-sx-15 gel-sx-lime' },
            { open: '%15%G%', close: '%##', className: 'gel-sx-chip gel-sx-15 gel-sx-green' },
            { open: '%15%TU%', close: '%##', className: 'gel-sx-chip gel-sx-15 gel-sx-turquoise' },
            { open: '%15%T%', close: '%##', className: 'gel-sx-chip gel-sx-15 gel-sx-teal' },
            { open: '%15%C%', close: '%##', className: 'gel-sx-chip gel-sx-15 gel-sx-cyan' },
            { open: '%15%B%', close: '%##', className: 'gel-sx-chip gel-sx-15 gel-sx-blue' },
            { open: '%15%PR%', close: '%##', className: 'gel-sx-chip gel-sx-15 gel-sx-purple' },
            { open: '%15%PK%', close: '%##', className: 'gel-sx-chip gel-sx-15 gel-sx-pink' },
            { open: '%15%W%', close: '%##', className: 'gel-sx-chip gel-sx-15 gel-sx-white' },
            { open: '%15%FG%', close: '%##', className: 'gel-sx-chip gel-sx-15 gel-sx-fog' },
            { open: '%15%SL%', close: '%##', className: 'gel-sx-chip gel-sx-15 gel-sx-slate' },
            { open: '%15%BK%', close: '%##', className: 'gel-sx-chip gel-sx-15 gel-sx-black' },
            { open: '%14%R%', close: '%##', className: 'gel-sx-chip gel-sx-14 gel-sx-red' },
            { open: '%14%O%', close: '%##', className: 'gel-sx-chip gel-sx-14 gel-sx-orange' },
            { open: '%14%GL%', close: '%##', className: 'gel-sx-chip gel-sx-14 gel-sx-gold' },
            { open: '%14%Y%', close: '%##', className: 'gel-sx-chip gel-sx-14 gel-sx-yellow' },
            { open: '%14%L%', close: '%##', className: 'gel-sx-chip gel-sx-14 gel-sx-lime' },
            { open: '%14%G%', close: '%##', className: 'gel-sx-chip gel-sx-14 gel-sx-green' },
            { open: '%14%TU%', close: '%##', className: 'gel-sx-chip gel-sx-14 gel-sx-turquoise' },
            { open: '%14%T%', close: '%##', className: 'gel-sx-chip gel-sx-14 gel-sx-teal' },
            { open: '%14%C%', close: '%##', className: 'gel-sx-chip gel-sx-14 gel-sx-cyan' },
            { open: '%14%B%', close: '%##', className: 'gel-sx-chip gel-sx-14 gel-sx-blue' },
            { open: '%14%PR%', close: '%##', className: 'gel-sx-chip gel-sx-14 gel-sx-purple' },
            { open: '%14%PK%', close: '%##', className: 'gel-sx-chip gel-sx-14 gel-sx-pink' },
            { open: '%14%W%', close: '%##', className: 'gel-sx-chip gel-sx-14 gel-sx-white' },
            { open: '%14%FG%', close: '%##', className: 'gel-sx-chip gel-sx-14 gel-sx-fog' },
            { open: '%14%SL%', close: '%##', className: 'gel-sx-chip gel-sx-14 gel-sx-slate' },
            { open: '%14%BK%', close: '%##', className: 'gel-sx-chip gel-sx-14 gel-sx-black' },
            { open: '%13%R%', close: '%##', className: 'gel-sx-chip gel-sx-13 gel-sx-red' },
            { open: '%13%O%', close: '%##', className: 'gel-sx-chip gel-sx-13 gel-sx-orange' },
            { open: '%13%GL%', close: '%##', className: 'gel-sx-chip gel-sx-13 gel-sx-gold' },
            { open: '%13%Y%', close: '%##', className: 'gel-sx-chip gel-sx-13 gel-sx-yellow' },
            { open: '%13%L%', close: '%##', className: 'gel-sx-chip gel-sx-13 gel-sx-lime' },
            { open: '%13%G%', close: '%##', className: 'gel-sx-chip gel-sx-13 gel-sx-green' },
            { open: '%13%TU%', close: '%##', className: 'gel-sx-chip gel-sx-13 gel-sx-turquoise' },
            { open: '%13%T%', close: '%##', className: 'gel-sx-chip gel-sx-13 gel-sx-teal' },
            { open: '%13%C%', close: '%##', className: 'gel-sx-chip gel-sx-13 gel-sx-cyan' },
            { open: '%13%B%', close: '%##', className: 'gel-sx-chip gel-sx-13 gel-sx-blue' },
            { open: '%13%PR%', close: '%##', className: 'gel-sx-chip gel-sx-13 gel-sx-purple' },
            { open: '%13%PK%', close: '%##', className: 'gel-sx-chip gel-sx-13 gel-sx-pink' },
            { open: '%13%W%', close: '%##', className: 'gel-sx-chip gel-sx-13 gel-sx-white' },
            { open: '%13%FG%', close: '%##', className: 'gel-sx-chip gel-sx-13 gel-sx-fog' },
            { open: '%13%SL%', close: '%##', className: 'gel-sx-chip gel-sx-13 gel-sx-slate' },
            { open: '%13%BK%', close: '%##', className: 'gel-sx-chip gel-sx-13 gel-sx-black' },
            { open: '%12%R%', close: '%##', className: 'gel-sx-chip gel-sx-12 gel-sx-red' },
            { open: '%12%O%', close: '%##', className: 'gel-sx-chip gel-sx-12 gel-sx-orange' },
            { open: '%12%GL%', close: '%##', className: 'gel-sx-chip gel-sx-12 gel-sx-gold' },
            { open: '%12%Y%', close: '%##', className: 'gel-sx-chip gel-sx-12 gel-sx-yellow' },
            { open: '%12%L%', close: '%##', className: 'gel-sx-chip gel-sx-12 gel-sx-lime' },
            { open: '%12%G%', close: '%##', className: 'gel-sx-chip gel-sx-12 gel-sx-green' },
            { open: '%12%TU%', close: '%##', className: 'gel-sx-chip gel-sx-12 gel-sx-turquoise' },
            { open: '%12%T%', close: '%##', className: 'gel-sx-chip gel-sx-12 gel-sx-teal' },
            { open: '%12%C%', close: '%##', className: 'gel-sx-chip gel-sx-12 gel-sx-cyan' },
            { open: '%12%B%', close: '%##', className: 'gel-sx-chip gel-sx-12 gel-sx-blue' },
            { open: '%12%PR%', close: '%##', className: 'gel-sx-chip gel-sx-12 gel-sx-purple' },
            { open: '%12%PK%', close: '%##', className: 'gel-sx-chip gel-sx-12 gel-sx-pink' },
            { open: '%12%W%', close: '%##', className: 'gel-sx-chip gel-sx-12 gel-sx-white' },
            { open: '%12%FG%', close: '%##', className: 'gel-sx-chip gel-sx-12 gel-sx-fog' },
            { open: '%12%SL%', close: '%##', className: 'gel-sx-chip gel-sx-12 gel-sx-slate' },
            { open: '%12%BK%', close: '%##', className: 'gel-sx-chip gel-sx-12 gel-sx-black' },
            { open: '%11%R%', close: '%##', className: 'gel-sx-chip gel-sx-11 gel-sx-red' },
            { open: '%11%O%', close: '%##', className: 'gel-sx-chip gel-sx-11 gel-sx-orange' },
            { open: '%11%GL%', close: '%##', className: 'gel-sx-chip gel-sx-11 gel-sx-gold' },
            { open: '%11%Y%', close: '%##', className: 'gel-sx-chip gel-sx-11 gel-sx-yellow' },
            { open: '%11%L%', close: '%##', className: 'gel-sx-chip gel-sx-11 gel-sx-lime' },
            { open: '%11%G%', close: '%##', className: 'gel-sx-chip gel-sx-11 gel-sx-green' },
            { open: '%11%TU%', close: '%##', className: 'gel-sx-chip gel-sx-11 gel-sx-turquoise' },
            { open: '%11%T%', close: '%##', className: 'gel-sx-chip gel-sx-11 gel-sx-teal' },
            { open: '%11%C%', close: '%##', className: 'gel-sx-chip gel-sx-11 gel-sx-cyan' },
            { open: '%11%B%', close: '%##', className: 'gel-sx-chip gel-sx-11 gel-sx-blue' },
            { open: '%11%PR%', close: '%##', className: 'gel-sx-chip gel-sx-11 gel-sx-purple' },
            { open: '%11%PK%', close: '%##', className: 'gel-sx-chip gel-sx-11 gel-sx-pink' },
            { open: '%11%W%', close: '%##', className: 'gel-sx-chip gel-sx-11 gel-sx-white' },
            { open: '%11%FG%', close: '%##', className: 'gel-sx-chip gel-sx-11 gel-sx-fog' },
            { open: '%11%SL%', close: '%##', className: 'gel-sx-chip gel-sx-11 gel-sx-slate' },
            { open: '%11%BK%', close: '%##', className: 'gel-sx-chip gel-sx-11 gel-sx-black' },
            // Aero Chips: ++R+text++ (glossy Aero pills) and Logo Chips: ;;B;text;; (like the app icons), in 16 colors (the 13 Annotate colors plus White, Fog and Black)!
            { open: '++R+', close: '++', className: 'gel-aero-chip gel-aero-red' },
            { open: '++O+', close: '++', className: 'gel-aero-chip gel-aero-orange' },
            { open: '++GL+', close: '++', className: 'gel-aero-chip gel-aero-gold' },
            { open: '++Y+', close: '++', className: 'gel-aero-chip gel-aero-yellow' },
            { open: '++L+', close: '++', className: 'gel-aero-chip gel-aero-lime' },
            { open: '++G+', close: '++', className: 'gel-aero-chip gel-aero-green' },
            { open: '++TU+', close: '++', className: 'gel-aero-chip gel-aero-turquoise' },
            { open: '++T+', close: '++', className: 'gel-aero-chip gel-aero-teal' },
            { open: '++C+', close: '++', className: 'gel-aero-chip gel-aero-cyan' },
            { open: '++B+', close: '++', className: 'gel-aero-chip gel-aero-blue' },
            { open: '++PR+', close: '++', className: 'gel-aero-chip gel-aero-purple' },
            { open: '++PK+', close: '++', className: 'gel-aero-chip gel-aero-pink' },
            { open: '++SL+', close: '++', className: 'gel-aero-chip gel-aero-slate' },
            { open: '++W+', close: '++', className: 'gel-aero-chip gel-aero-white' },
            { open: '++FG+', close: '++', className: 'gel-aero-chip gel-aero-fog' },
            { open: '++BK+', close: '++', className: 'gel-aero-chip gel-aero-black' },
            { open: '++R:', close: '++', className: 'gel-aeroring-chip gel-aero-red' },
            { open: '++O:', close: '++', className: 'gel-aeroring-chip gel-aero-orange' },
            { open: '++GL:', close: '++', className: 'gel-aeroring-chip gel-aero-gold' },
            { open: '++Y:', close: '++', className: 'gel-aeroring-chip gel-aero-yellow' },
            { open: '++L:', close: '++', className: 'gel-aeroring-chip gel-aero-lime' },
            { open: '++G:', close: '++', className: 'gel-aeroring-chip gel-aero-green' },
            { open: '++TU:', close: '++', className: 'gel-aeroring-chip gel-aero-turquoise' },
            { open: '++T:', close: '++', className: 'gel-aeroring-chip gel-aero-teal' },
            { open: '++C:', close: '++', className: 'gel-aeroring-chip gel-aero-cyan' },
            { open: '++B:', close: '++', className: 'gel-aeroring-chip gel-aero-blue' },
            { open: '++PR:', close: '++', className: 'gel-aeroring-chip gel-aero-purple' },
            { open: '++PK:', close: '++', className: 'gel-aeroring-chip gel-aero-pink' },
            { open: '++SL:', close: '++', className: 'gel-aeroring-chip gel-aero-slate' },
            { open: '++W:', close: '++', className: 'gel-aeroring-chip gel-aero-white' },
            { open: '++FG:', close: '++', className: 'gel-aeroring-chip gel-aero-fog' },
            { open: '++BK:', close: '++', className: 'gel-aeroring-chip gel-aero-black' },
            { open: '++R!', close: '++', className: 'gel-aerobubble-chip gel-aero-red' },
            { open: '++O!', close: '++', className: 'gel-aerobubble-chip gel-aero-orange' },
            { open: '++GL!', close: '++', className: 'gel-aerobubble-chip gel-aero-gold' },
            { open: '++Y!', close: '++', className: 'gel-aerobubble-chip gel-aero-yellow' },
            { open: '++L!', close: '++', className: 'gel-aerobubble-chip gel-aero-lime' },
            { open: '++G!', close: '++', className: 'gel-aerobubble-chip gel-aero-green' },
            { open: '++TU!', close: '++', className: 'gel-aerobubble-chip gel-aero-turquoise' },
            { open: '++T!', close: '++', className: 'gel-aerobubble-chip gel-aero-teal' },
            { open: '++C!', close: '++', className: 'gel-aerobubble-chip gel-aero-cyan' },
            { open: '++B!', close: '++', className: 'gel-aerobubble-chip gel-aero-blue' },
            { open: '++PR!', close: '++', className: 'gel-aerobubble-chip gel-aero-purple' },
            { open: '++PK!', close: '++', className: 'gel-aerobubble-chip gel-aero-pink' },
            { open: '++SL!', close: '++', className: 'gel-aerobubble-chip gel-aero-slate' },
            { open: '++W!', close: '++', className: 'gel-aerobubble-chip gel-aero-white' },
            { open: '++FG!', close: '++', className: 'gel-aerobubble-chip gel-aero-fog' },
            { open: '++BK!', close: '++', className: 'gel-aerobubble-chip gel-aero-black' },
            { open: '++R~', close: '++', className: 'gel-aerotoast-chip gel-aero-red' },
            { open: '++R%', close: '++', className: 'gel-aeronotice-chip gel-aero-red' },
            { open: '++R?', close: '++', className: 'gel-aeromark-chip gel-aero-red' },
            { open: '++O~', close: '++', className: 'gel-aerotoast-chip gel-aero-orange' },
            { open: '++O%', close: '++', className: 'gel-aeronotice-chip gel-aero-orange' },
            { open: '++O?', close: '++', className: 'gel-aeromark-chip gel-aero-orange' },
            { open: '++GL~', close: '++', className: 'gel-aerotoast-chip gel-aero-gold' },
            { open: '++GL%', close: '++', className: 'gel-aeronotice-chip gel-aero-gold' },
            { open: '++GL?', close: '++', className: 'gel-aeromark-chip gel-aero-gold' },
            { open: '++Y~', close: '++', className: 'gel-aerotoast-chip gel-aero-yellow' },
            { open: '++Y%', close: '++', className: 'gel-aeronotice-chip gel-aero-yellow' },
            { open: '++Y?', close: '++', className: 'gel-aeromark-chip gel-aero-yellow' },
            { open: '++L~', close: '++', className: 'gel-aerotoast-chip gel-aero-lime' },
            { open: '++L%', close: '++', className: 'gel-aeronotice-chip gel-aero-lime' },
            { open: '++L?', close: '++', className: 'gel-aeromark-chip gel-aero-lime' },
            { open: '++G~', close: '++', className: 'gel-aerotoast-chip gel-aero-green' },
            { open: '++G%', close: '++', className: 'gel-aeronotice-chip gel-aero-green' },
            { open: '++G?', close: '++', className: 'gel-aeromark-chip gel-aero-green' },
            { open: '++TU~', close: '++', className: 'gel-aerotoast-chip gel-aero-turquoise' },
            { open: '++TU%', close: '++', className: 'gel-aeronotice-chip gel-aero-turquoise' },
            { open: '++TU?', close: '++', className: 'gel-aeromark-chip gel-aero-turquoise' },
            { open: '++T~', close: '++', className: 'gel-aerotoast-chip gel-aero-teal' },
            { open: '++T%', close: '++', className: 'gel-aeronotice-chip gel-aero-teal' },
            { open: '++T?', close: '++', className: 'gel-aeromark-chip gel-aero-teal' },
            { open: '++C~', close: '++', className: 'gel-aerotoast-chip gel-aero-cyan' },
            { open: '++C%', close: '++', className: 'gel-aeronotice-chip gel-aero-cyan' },
            { open: '++C?', close: '++', className: 'gel-aeromark-chip gel-aero-cyan' },
            { open: '++B~', close: '++', className: 'gel-aerotoast-chip gel-aero-blue' },
            { open: '++B%', close: '++', className: 'gel-aeronotice-chip gel-aero-blue' },
            { open: '++B?', close: '++', className: 'gel-aeromark-chip gel-aero-blue' },
            { open: '++PR~', close: '++', className: 'gel-aerotoast-chip gel-aero-purple' },
            { open: '++PR%', close: '++', className: 'gel-aeronotice-chip gel-aero-purple' },
            { open: '++PR?', close: '++', className: 'gel-aeromark-chip gel-aero-purple' },
            { open: '++PK~', close: '++', className: 'gel-aerotoast-chip gel-aero-pink' },
            { open: '++PK%', close: '++', className: 'gel-aeronotice-chip gel-aero-pink' },
            { open: '++PK?', close: '++', className: 'gel-aeromark-chip gel-aero-pink' },
            { open: '++SL~', close: '++', className: 'gel-aerotoast-chip gel-aero-slate' },
            { open: '++SL%', close: '++', className: 'gel-aeronotice-chip gel-aero-slate' },
            { open: '++SL?', close: '++', className: 'gel-aeromark-chip gel-aero-slate' },
            { open: '++W~', close: '++', className: 'gel-aerotoast-chip gel-aero-white' },
            { open: '++W%', close: '++', className: 'gel-aeronotice-chip gel-aero-white' },
            { open: '++W?', close: '++', className: 'gel-aeromark-chip gel-aero-white' },
            { open: '++FG~', close: '++', className: 'gel-aerotoast-chip gel-aero-fog' },
            { open: '++FG%', close: '++', className: 'gel-aeronotice-chip gel-aero-fog' },
            { open: '++FG?', close: '++', className: 'gel-aeromark-chip gel-aero-fog' },
            { open: '++BK~', close: '++', className: 'gel-aerotoast-chip gel-aero-black' },
            { open: '++BK%', close: '++', className: 'gel-aeronotice-chip gel-aero-black' },
            { open: '++BK?', close: '++', className: 'gel-aeromark-chip gel-aero-black' },
            { open: '++R$', close: '++', className: 'gel-amcheck-chip gel-aero-red' },
            { open: '++O$', close: '++', className: 'gel-amcheck-chip gel-aero-orange' },
            { open: '++GL$', close: '++', className: 'gel-amcheck-chip gel-aero-gold' },
            { open: '++Y$', close: '++', className: 'gel-amcheck-chip gel-aero-yellow' },
            { open: '++L$', close: '++', className: 'gel-amcheck-chip gel-aero-lime' },
            { open: '++G$', close: '++', className: 'gel-amcheck-chip gel-aero-green' },
            { open: '++TU$', close: '++', className: 'gel-amcheck-chip gel-aero-turquoise' },
            { open: '++T$', close: '++', className: 'gel-amcheck-chip gel-aero-teal' },
            { open: '++C$', close: '++', className: 'gel-amcheck-chip gel-aero-cyan' },
            { open: '++B$', close: '++', className: 'gel-amcheck-chip gel-aero-blue' },
            { open: '++PR$', close: '++', className: 'gel-amcheck-chip gel-aero-purple' },
            { open: '++PK$', close: '++', className: 'gel-amcheck-chip gel-aero-pink' },
            { open: '++W$', close: '++', className: 'gel-amcheck-chip gel-aero-white' },
            { open: '++FG$', close: '++', className: 'gel-amcheck-chip gel-aero-fog' },
            { open: '++SL$', close: '++', className: 'gel-amcheck-chip gel-aero-slate' },
            { open: '++BK$', close: '++', className: 'gel-amcheck-chip gel-aero-black' },
            { open: '++R\'', close: '++', className: 'gel-ampin-chip gel-aero-red' },
            { open: '++O\'', close: '++', className: 'gel-ampin-chip gel-aero-orange' },
            { open: '++GL\'', close: '++', className: 'gel-ampin-chip gel-aero-gold' },
            { open: '++Y\'', close: '++', className: 'gel-ampin-chip gel-aero-yellow' },
            { open: '++L\'', close: '++', className: 'gel-ampin-chip gel-aero-lime' },
            { open: '++G\'', close: '++', className: 'gel-ampin-chip gel-aero-green' },
            { open: '++TU\'', close: '++', className: 'gel-ampin-chip gel-aero-turquoise' },
            { open: '++T\'', close: '++', className: 'gel-ampin-chip gel-aero-teal' },
            { open: '++C\'', close: '++', className: 'gel-ampin-chip gel-aero-cyan' },
            { open: '++B\'', close: '++', className: 'gel-ampin-chip gel-aero-blue' },
            { open: '++PR\'', close: '++', className: 'gel-ampin-chip gel-aero-purple' },
            { open: '++PK\'', close: '++', className: 'gel-ampin-chip gel-aero-pink' },
            { open: '++W\'', close: '++', className: 'gel-ampin-chip gel-aero-white' },
            { open: '++FG\'', close: '++', className: 'gel-ampin-chip gel-aero-fog' },
            { open: '++SL\'', close: '++', className: 'gel-ampin-chip gel-aero-slate' },
            { open: '++BK\'', close: '++', className: 'gel-ampin-chip gel-aero-black' },
            { open: '++R|', close: '++', className: 'gel-amruler-chip gel-aero-red' },
            { open: '++O|', close: '++', className: 'gel-amruler-chip gel-aero-orange' },
            { open: '++GL|', close: '++', className: 'gel-amruler-chip gel-aero-gold' },
            { open: '++Y|', close: '++', className: 'gel-amruler-chip gel-aero-yellow' },
            { open: '++L|', close: '++', className: 'gel-amruler-chip gel-aero-lime' },
            { open: '++G|', close: '++', className: 'gel-amruler-chip gel-aero-green' },
            { open: '++TU|', close: '++', className: 'gel-amruler-chip gel-aero-turquoise' },
            { open: '++T|', close: '++', className: 'gel-amruler-chip gel-aero-teal' },
            { open: '++C|', close: '++', className: 'gel-amruler-chip gel-aero-cyan' },
            { open: '++B|', close: '++', className: 'gel-amruler-chip gel-aero-blue' },
            { open: '++PR|', close: '++', className: 'gel-amruler-chip gel-aero-purple' },
            { open: '++PK|', close: '++', className: 'gel-amruler-chip gel-aero-pink' },
            { open: '++W|', close: '++', className: 'gel-amruler-chip gel-aero-white' },
            { open: '++FG|', close: '++', className: 'gel-amruler-chip gel-aero-fog' },
            { open: '++SL|', close: '++', className: 'gel-amruler-chip gel-aero-slate' },
            { open: '++BK|', close: '++', className: 'gel-amruler-chip gel-aero-black' },
            { open: '++R<', close: '++', className: 'gel-amtag-chip gel-aero-red' },
            { open: '++O<', close: '++', className: 'gel-amtag-chip gel-aero-orange' },
            { open: '++GL<', close: '++', className: 'gel-amtag-chip gel-aero-gold' },
            { open: '++Y<', close: '++', className: 'gel-amtag-chip gel-aero-yellow' },
            { open: '++L<', close: '++', className: 'gel-amtag-chip gel-aero-lime' },
            { open: '++G<', close: '++', className: 'gel-amtag-chip gel-aero-green' },
            { open: '++TU<', close: '++', className: 'gel-amtag-chip gel-aero-turquoise' },
            { open: '++T<', close: '++', className: 'gel-amtag-chip gel-aero-teal' },
            { open: '++C<', close: '++', className: 'gel-amtag-chip gel-aero-cyan' },
            { open: '++B<', close: '++', className: 'gel-amtag-chip gel-aero-blue' },
            { open: '++PR<', close: '++', className: 'gel-amtag-chip gel-aero-purple' },
            { open: '++PK<', close: '++', className: 'gel-amtag-chip gel-aero-pink' },
            { open: '++W<', close: '++', className: 'gel-amtag-chip gel-aero-white' },
            { open: '++FG<', close: '++', className: 'gel-amtag-chip gel-aero-fog' },
            { open: '++SL<', close: '++', className: 'gel-amtag-chip gel-aero-slate' },
            { open: '++BK<', close: '++', className: 'gel-amtag-chip gel-aero-black' },
            { open: '++R>', close: '++', className: 'gel-amarrow-chip gel-aero-red' },
            { open: '++O>', close: '++', className: 'gel-amarrow-chip gel-aero-orange' },
            { open: '++GL>', close: '++', className: 'gel-amarrow-chip gel-aero-gold' },
            { open: '++Y>', close: '++', className: 'gel-amarrow-chip gel-aero-yellow' },
            { open: '++L>', close: '++', className: 'gel-amarrow-chip gel-aero-lime' },
            { open: '++G>', close: '++', className: 'gel-amarrow-chip gel-aero-green' },
            { open: '++TU>', close: '++', className: 'gel-amarrow-chip gel-aero-turquoise' },
            { open: '++T>', close: '++', className: 'gel-amarrow-chip gel-aero-teal' },
            { open: '++C>', close: '++', className: 'gel-amarrow-chip gel-aero-cyan' },
            { open: '++B>', close: '++', className: 'gel-amarrow-chip gel-aero-blue' },
            { open: '++PR>', close: '++', className: 'gel-amarrow-chip gel-aero-purple' },
            { open: '++PK>', close: '++', className: 'gel-amarrow-chip gel-aero-pink' },
            { open: '++W>', close: '++', className: 'gel-amarrow-chip gel-aero-white' },
            { open: '++FG>', close: '++', className: 'gel-amarrow-chip gel-aero-fog' },
            { open: '++SL>', close: '++', className: 'gel-amarrow-chip gel-aero-slate' },
            { open: '++BK>', close: '++', className: 'gel-amarrow-chip gel-aero-black' },
            { open: '++R(', close: '++', className: 'gel-ambook-chip gel-aero-red' },
            { open: '++O(', close: '++', className: 'gel-ambook-chip gel-aero-orange' },
            { open: '++GL(', close: '++', className: 'gel-ambook-chip gel-aero-gold' },
            { open: '++Y(', close: '++', className: 'gel-ambook-chip gel-aero-yellow' },
            { open: '++L(', close: '++', className: 'gel-ambook-chip gel-aero-lime' },
            { open: '++G(', close: '++', className: 'gel-ambook-chip gel-aero-green' },
            { open: '++TU(', close: '++', className: 'gel-ambook-chip gel-aero-turquoise' },
            { open: '++T(', close: '++', className: 'gel-ambook-chip gel-aero-teal' },
            { open: '++C(', close: '++', className: 'gel-ambook-chip gel-aero-cyan' },
            { open: '++B(', close: '++', className: 'gel-ambook-chip gel-aero-blue' },
            { open: '++PR(', close: '++', className: 'gel-ambook-chip gel-aero-purple' },
            { open: '++PK(', close: '++', className: 'gel-ambook-chip gel-aero-pink' },
            { open: '++W(', close: '++', className: 'gel-ambook-chip gel-aero-white' },
            { open: '++FG(', close: '++', className: 'gel-ambook-chip gel-aero-fog' },
            { open: '++SL(', close: '++', className: 'gel-ambook-chip gel-aero-slate' },
            { open: '++BK(', close: '++', className: 'gel-ambook-chip gel-aero-black' },
            { open: '++R)', close: '++', className: 'gel-amdog-chip gel-aero-red' },
            { open: '++O)', close: '++', className: 'gel-amdog-chip gel-aero-orange' },
            { open: '++GL)', close: '++', className: 'gel-amdog-chip gel-aero-gold' },
            { open: '++Y)', close: '++', className: 'gel-amdog-chip gel-aero-yellow' },
            { open: '++L)', close: '++', className: 'gel-amdog-chip gel-aero-lime' },
            { open: '++G)', close: '++', className: 'gel-amdog-chip gel-aero-green' },
            { open: '++TU)', close: '++', className: 'gel-amdog-chip gel-aero-turquoise' },
            { open: '++T)', close: '++', className: 'gel-amdog-chip gel-aero-teal' },
            { open: '++C)', close: '++', className: 'gel-amdog-chip gel-aero-cyan' },
            { open: '++B)', close: '++', className: 'gel-amdog-chip gel-aero-blue' },
            { open: '++PR)', close: '++', className: 'gel-amdog-chip gel-aero-purple' },
            { open: '++PK)', close: '++', className: 'gel-amdog-chip gel-aero-pink' },
            { open: '++W)', close: '++', className: 'gel-amdog-chip gel-aero-white' },
            { open: '++FG)', close: '++', className: 'gel-amdog-chip gel-aero-fog' },
            { open: '++SL)', close: '++', className: 'gel-amdog-chip gel-aero-slate' },
            { open: '++BK)', close: '++', className: 'gel-amdog-chip gel-aero-black' },
            { open: '++R[', close: '++', className: 'gel-ambrack-chip gel-aero-red' },
            { open: '++O[', close: '++', className: 'gel-ambrack-chip gel-aero-orange' },
            { open: '++GL[', close: '++', className: 'gel-ambrack-chip gel-aero-gold' },
            { open: '++Y[', close: '++', className: 'gel-ambrack-chip gel-aero-yellow' },
            { open: '++L[', close: '++', className: 'gel-ambrack-chip gel-aero-lime' },
            { open: '++G[', close: '++', className: 'gel-ambrack-chip gel-aero-green' },
            { open: '++TU[', close: '++', className: 'gel-ambrack-chip gel-aero-turquoise' },
            { open: '++T[', close: '++', className: 'gel-ambrack-chip gel-aero-teal' },
            { open: '++C[', close: '++', className: 'gel-ambrack-chip gel-aero-cyan' },
            { open: '++B[', close: '++', className: 'gel-ambrack-chip gel-aero-blue' },
            { open: '++PR[', close: '++', className: 'gel-ambrack-chip gel-aero-purple' },
            { open: '++PK[', close: '++', className: 'gel-ambrack-chip gel-aero-pink' },
            { open: '++W[', close: '++', className: 'gel-ambrack-chip gel-aero-white' },
            { open: '++FG[', close: '++', className: 'gel-ambrack-chip gel-aero-fog' },
            { open: '++SL[', close: '++', className: 'gel-ambrack-chip gel-aero-slate' },
            { open: '++BK[', close: '++', className: 'gel-ambrack-chip gel-aero-black' },
            { open: '++R]', close: '++', className: 'gel-amcrop-chip gel-aero-red' },
            { open: '++O]', close: '++', className: 'gel-amcrop-chip gel-aero-orange' },
            { open: '++GL]', close: '++', className: 'gel-amcrop-chip gel-aero-gold' },
            { open: '++Y]', close: '++', className: 'gel-amcrop-chip gel-aero-yellow' },
            { open: '++L]', close: '++', className: 'gel-amcrop-chip gel-aero-lime' },
            { open: '++G]', close: '++', className: 'gel-amcrop-chip gel-aero-green' },
            { open: '++TU]', close: '++', className: 'gel-amcrop-chip gel-aero-turquoise' },
            { open: '++T]', close: '++', className: 'gel-amcrop-chip gel-aero-teal' },
            { open: '++C]', close: '++', className: 'gel-amcrop-chip gel-aero-cyan' },
            { open: '++B]', close: '++', className: 'gel-amcrop-chip gel-aero-blue' },
            { open: '++PR]', close: '++', className: 'gel-amcrop-chip gel-aero-purple' },
            { open: '++PK]', close: '++', className: 'gel-amcrop-chip gel-aero-pink' },
            { open: '++W]', close: '++', className: 'gel-amcrop-chip gel-aero-white' },
            { open: '++FG]', close: '++', className: 'gel-amcrop-chip gel-aero-fog' },
            { open: '++SL]', close: '++', className: 'gel-amcrop-chip gel-aero-slate' },
            { open: '++BK]', close: '++', className: 'gel-amcrop-chip gel-aero-black' },
            { open: '++R{', close: '++', className: 'gel-amstamp-chip gel-aero-red' },
            { open: '++O{', close: '++', className: 'gel-amstamp-chip gel-aero-orange' },
            { open: '++GL{', close: '++', className: 'gel-amstamp-chip gel-aero-gold' },
            { open: '++Y{', close: '++', className: 'gel-amstamp-chip gel-aero-yellow' },
            { open: '++L{', close: '++', className: 'gel-amstamp-chip gel-aero-lime' },
            { open: '++G{', close: '++', className: 'gel-amstamp-chip gel-aero-green' },
            { open: '++TU{', close: '++', className: 'gel-amstamp-chip gel-aero-turquoise' },
            { open: '++T{', close: '++', className: 'gel-amstamp-chip gel-aero-teal' },
            { open: '++C{', close: '++', className: 'gel-amstamp-chip gel-aero-cyan' },
            { open: '++B{', close: '++', className: 'gel-amstamp-chip gel-aero-blue' },
            { open: '++PR{', close: '++', className: 'gel-amstamp-chip gel-aero-purple' },
            { open: '++PK{', close: '++', className: 'gel-amstamp-chip gel-aero-pink' },
            { open: '++W{', close: '++', className: 'gel-amstamp-chip gel-aero-white' },
            { open: '++FG{', close: '++', className: 'gel-amstamp-chip gel-aero-fog' },
            { open: '++SL{', close: '++', className: 'gel-amstamp-chip gel-aero-slate' },
            { open: '++BK{', close: '++', className: 'gel-amstamp-chip gel-aero-black' },
            { open: '++R}', close: '++', className: 'gel-amsquig-chip gel-aero-red' },
            { open: '++O}', close: '++', className: 'gel-amsquig-chip gel-aero-orange' },
            { open: '++GL}', close: '++', className: 'gel-amsquig-chip gel-aero-gold' },
            { open: '++Y}', close: '++', className: 'gel-amsquig-chip gel-aero-yellow' },
            { open: '++L}', close: '++', className: 'gel-amsquig-chip gel-aero-lime' },
            { open: '++G}', close: '++', className: 'gel-amsquig-chip gel-aero-green' },
            { open: '++TU}', close: '++', className: 'gel-amsquig-chip gel-aero-turquoise' },
            { open: '++T}', close: '++', className: 'gel-amsquig-chip gel-aero-teal' },
            { open: '++C}', close: '++', className: 'gel-amsquig-chip gel-aero-cyan' },
            { open: '++B}', close: '++', className: 'gel-amsquig-chip gel-aero-blue' },
            { open: '++PR}', close: '++', className: 'gel-amsquig-chip gel-aero-purple' },
            { open: '++PK}', close: '++', className: 'gel-amsquig-chip gel-aero-pink' },
            { open: '++W}', close: '++', className: 'gel-amsquig-chip gel-aero-white' },
            { open: '++FG}', close: '++', className: 'gel-amsquig-chip gel-aero-fog' },
            { open: '++SL}', close: '++', className: 'gel-amsquig-chip gel-aero-slate' },
            { open: '++BK}', close: '++', className: 'gel-amsquig-chip gel-aero-black' },
            { open: '++R"', close: '++', className: 'gel-amquote-chip gel-aero-red' },
            { open: '++O"', close: '++', className: 'gel-amquote-chip gel-aero-orange' },
            { open: '++GL"', close: '++', className: 'gel-amquote-chip gel-aero-gold' },
            { open: '++Y"', close: '++', className: 'gel-amquote-chip gel-aero-yellow' },
            { open: '++L"', close: '++', className: 'gel-amquote-chip gel-aero-lime' },
            { open: '++G"', close: '++', className: 'gel-amquote-chip gel-aero-green' },
            { open: '++TU"', close: '++', className: 'gel-amquote-chip gel-aero-turquoise' },
            { open: '++T"', close: '++', className: 'gel-amquote-chip gel-aero-teal' },
            { open: '++C"', close: '++', className: 'gel-amquote-chip gel-aero-cyan' },
            { open: '++B"', close: '++', className: 'gel-amquote-chip gel-aero-blue' },
            { open: '++PR"', close: '++', className: 'gel-amquote-chip gel-aero-purple' },
            { open: '++PK"', close: '++', className: 'gel-amquote-chip gel-aero-pink' },
            { open: '++W"', close: '++', className: 'gel-amquote-chip gel-aero-white' },
            { open: '++FG"', close: '++', className: 'gel-amquote-chip gel-aero-fog' },
            { open: '++SL"', close: '++', className: 'gel-amquote-chip gel-aero-slate' },
            { open: '++BK"', close: '++', className: 'gel-amquote-chip gel-aero-black' },
            { open: '++R1', close: '++', className: 'gel-amstar-chip gel-aero-red' },
            { open: '++O1', close: '++', className: 'gel-amstar-chip gel-aero-orange' },
            { open: '++GL1', close: '++', className: 'gel-amstar-chip gel-aero-gold' },
            { open: '++Y1', close: '++', className: 'gel-amstar-chip gel-aero-yellow' },
            { open: '++L1', close: '++', className: 'gel-amstar-chip gel-aero-lime' },
            { open: '++G1', close: '++', className: 'gel-amstar-chip gel-aero-green' },
            { open: '++TU1', close: '++', className: 'gel-amstar-chip gel-aero-turquoise' },
            { open: '++T1', close: '++', className: 'gel-amstar-chip gel-aero-teal' },
            { open: '++C1', close: '++', className: 'gel-amstar-chip gel-aero-cyan' },
            { open: '++B1', close: '++', className: 'gel-amstar-chip gel-aero-blue' },
            { open: '++PR1', close: '++', className: 'gel-amstar-chip gel-aero-purple' },
            { open: '++PK1', close: '++', className: 'gel-amstar-chip gel-aero-pink' },
            { open: '++W1', close: '++', className: 'gel-amstar-chip gel-aero-white' },
            { open: '++FG1', close: '++', className: 'gel-amstar-chip gel-aero-fog' },
            { open: '++SL1', close: '++', className: 'gel-amstar-chip gel-aero-slate' },
            { open: '++BK1', close: '++', className: 'gel-amstar-chip gel-aero-black' },
            { open: '++R2', close: '++', className: 'gel-amcircle-chip gel-aero-red' },
            { open: '++O2', close: '++', className: 'gel-amcircle-chip gel-aero-orange' },
            { open: '++GL2', close: '++', className: 'gel-amcircle-chip gel-aero-gold' },
            { open: '++Y2', close: '++', className: 'gel-amcircle-chip gel-aero-yellow' },
            { open: '++L2', close: '++', className: 'gel-amcircle-chip gel-aero-lime' },
            { open: '++G2', close: '++', className: 'gel-amcircle-chip gel-aero-green' },
            { open: '++TU2', close: '++', className: 'gel-amcircle-chip gel-aero-turquoise' },
            { open: '++T2', close: '++', className: 'gel-amcircle-chip gel-aero-teal' },
            { open: '++C2', close: '++', className: 'gel-amcircle-chip gel-aero-cyan' },
            { open: '++B2', close: '++', className: 'gel-amcircle-chip gel-aero-blue' },
            { open: '++PR2', close: '++', className: 'gel-amcircle-chip gel-aero-purple' },
            { open: '++PK2', close: '++', className: 'gel-amcircle-chip gel-aero-pink' },
            { open: '++W2', close: '++', className: 'gel-amcircle-chip gel-aero-white' },
            { open: '++FG2', close: '++', className: 'gel-amcircle-chip gel-aero-fog' },
            { open: '++SL2', close: '++', className: 'gel-amcircle-chip gel-aero-slate' },
            { open: '++BK2', close: '++', className: 'gel-amcircle-chip gel-aero-black' },
            { open: '++R3', close: '++', className: 'gel-ampunch-chip gel-aero-red' },
            { open: '++O3', close: '++', className: 'gel-ampunch-chip gel-aero-orange' },
            { open: '++GL3', close: '++', className: 'gel-ampunch-chip gel-aero-gold' },
            { open: '++Y3', close: '++', className: 'gel-ampunch-chip gel-aero-yellow' },
            { open: '++L3', close: '++', className: 'gel-ampunch-chip gel-aero-lime' },
            { open: '++G3', close: '++', className: 'gel-ampunch-chip gel-aero-green' },
            { open: '++TU3', close: '++', className: 'gel-ampunch-chip gel-aero-turquoise' },
            { open: '++T3', close: '++', className: 'gel-ampunch-chip gel-aero-teal' },
            { open: '++C3', close: '++', className: 'gel-ampunch-chip gel-aero-cyan' },
            { open: '++B3', close: '++', className: 'gel-ampunch-chip gel-aero-blue' },
            { open: '++PR3', close: '++', className: 'gel-ampunch-chip gel-aero-purple' },
            { open: '++PK3', close: '++', className: 'gel-ampunch-chip gel-aero-pink' },
            { open: '++W3', close: '++', className: 'gel-ampunch-chip gel-aero-white' },
            { open: '++FG3', close: '++', className: 'gel-ampunch-chip gel-aero-fog' },
            { open: '++SL3', close: '++', className: 'gel-ampunch-chip gel-aero-slate' },
            { open: '++BK3', close: '++', className: 'gel-ampunch-chip gel-aero-black' },
            { open: '%%R%', close: '%%', className: 'gel-gloss-chip gel-aero-red' },
            { open: '%%O%', close: '%%', className: 'gel-gloss-chip gel-aero-orange' },
            { open: '%%GL%', close: '%%', className: 'gel-gloss-chip gel-aero-gold' },
            { open: '%%Y%', close: '%%', className: 'gel-gloss-chip gel-aero-yellow' },
            { open: '%%L%', close: '%%', className: 'gel-gloss-chip gel-aero-lime' },
            { open: '%%G%', close: '%%', className: 'gel-gloss-chip gel-aero-green' },
            { open: '%%TU%', close: '%%', className: 'gel-gloss-chip gel-aero-turquoise' },
            { open: '%%T%', close: '%%', className: 'gel-gloss-chip gel-aero-teal' },
            { open: '%%C%', close: '%%', className: 'gel-gloss-chip gel-aero-cyan' },
            { open: '%%B%', close: '%%', className: 'gel-gloss-chip gel-aero-blue' },
            { open: '%%PR%', close: '%%', className: 'gel-gloss-chip gel-aero-purple' },
            { open: '%%PK%', close: '%%', className: 'gel-gloss-chip gel-aero-pink' },
            { open: '%%SL%', close: '%%', className: 'gel-gloss-chip gel-aero-slate' },
            { open: '%%W%', close: '%%', className: 'gel-gloss-chip gel-aero-white' },
            { open: '%%FG%', close: '%%', className: 'gel-gloss-chip gel-aero-fog' },
            { open: '%%BK%', close: '%%', className: 'gel-gloss-chip gel-aero-black' },
            { open: '%%R+', close: '%%', className: 'gel-glosstube-chip gel-aero-red' },
            { open: '%%O+', close: '%%', className: 'gel-glosstube-chip gel-aero-orange' },
            { open: '%%GL+', close: '%%', className: 'gel-glosstube-chip gel-aero-gold' },
            { open: '%%Y+', close: '%%', className: 'gel-glosstube-chip gel-aero-yellow' },
            { open: '%%L+', close: '%%', className: 'gel-glosstube-chip gel-aero-lime' },
            { open: '%%G+', close: '%%', className: 'gel-glosstube-chip gel-aero-green' },
            { open: '%%TU+', close: '%%', className: 'gel-glosstube-chip gel-aero-turquoise' },
            { open: '%%T+', close: '%%', className: 'gel-glosstube-chip gel-aero-teal' },
            { open: '%%C+', close: '%%', className: 'gel-glosstube-chip gel-aero-cyan' },
            { open: '%%B+', close: '%%', className: 'gel-glosstube-chip gel-aero-blue' },
            { open: '%%PR+', close: '%%', className: 'gel-glosstube-chip gel-aero-purple' },
            { open: '%%PK+', close: '%%', className: 'gel-glosstube-chip gel-aero-pink' },
            { open: '%%SL+', close: '%%', className: 'gel-glosstube-chip gel-aero-slate' },
            { open: '%%W+', close: '%%', className: 'gel-glosstube-chip gel-aero-white' },
            { open: '%%FG+', close: '%%', className: 'gel-glosstube-chip gel-aero-fog' },
            { open: '%%BK+', close: '%%', className: 'gel-glosstube-chip gel-aero-black' },
            { open: '%%R=', close: '%%', className: 'gel-glossdew-chip gel-aero-red' },
            { open: '%%O=', close: '%%', className: 'gel-glossdew-chip gel-aero-orange' },
            { open: '%%GL=', close: '%%', className: 'gel-glossdew-chip gel-aero-gold' },
            { open: '%%Y=', close: '%%', className: 'gel-glossdew-chip gel-aero-yellow' },
            { open: '%%L=', close: '%%', className: 'gel-glossdew-chip gel-aero-lime' },
            { open: '%%G=', close: '%%', className: 'gel-glossdew-chip gel-aero-green' },
            { open: '%%TU=', close: '%%', className: 'gel-glossdew-chip gel-aero-turquoise' },
            { open: '%%T=', close: '%%', className: 'gel-glossdew-chip gel-aero-teal' },
            { open: '%%C=', close: '%%', className: 'gel-glossdew-chip gel-aero-cyan' },
            { open: '%%B=', close: '%%', className: 'gel-glossdew-chip gel-aero-blue' },
            { open: '%%PR=', close: '%%', className: 'gel-glossdew-chip gel-aero-purple' },
            { open: '%%PK=', close: '%%', className: 'gel-glossdew-chip gel-aero-pink' },
            { open: '%%SL=', close: '%%', className: 'gel-glossdew-chip gel-aero-slate' },
            { open: '%%W=', close: '%%', className: 'gel-glossdew-chip gel-aero-white' },
            { open: '%%FG=', close: '%%', className: 'gel-glossdew-chip gel-aero-fog' },
            { open: '%%BK=', close: '%%', className: 'gel-glossdew-chip gel-aero-black' },
            { open: '++R#', close: '++', className: 'gel-aeropane-chip gel-aero-red' },
            { open: '++O#', close: '++', className: 'gel-aeropane-chip gel-aero-orange' },
            { open: '++GL#', close: '++', className: 'gel-aeropane-chip gel-aero-gold' },
            { open: '++Y#', close: '++', className: 'gel-aeropane-chip gel-aero-yellow' },
            { open: '++L#', close: '++', className: 'gel-aeropane-chip gel-aero-lime' },
            { open: '++G#', close: '++', className: 'gel-aeropane-chip gel-aero-green' },
            { open: '++TU#', close: '++', className: 'gel-aeropane-chip gel-aero-turquoise' },
            { open: '++T#', close: '++', className: 'gel-aeropane-chip gel-aero-teal' },
            { open: '++C#', close: '++', className: 'gel-aeropane-chip gel-aero-cyan' },
            { open: '++B#', close: '++', className: 'gel-aeropane-chip gel-aero-blue' },
            { open: '++PR#', close: '++', className: 'gel-aeropane-chip gel-aero-purple' },
            { open: '++PK#', close: '++', className: 'gel-aeropane-chip gel-aero-pink' },
            { open: '++SL#', close: '++', className: 'gel-aeropane-chip gel-aero-slate' },
            { open: '++W#', close: '++', className: 'gel-aeropane-chip gel-aero-white' },
            { open: '++FG#', close: '++', className: 'gel-aeropane-chip gel-aero-fog' },
            { open: '++BK#', close: '++', className: 'gel-aeropane-chip gel-aero-black' },
            { open: '++R&', close: '++', className: 'gel-aerowindow-chip gel-aero-red' },
            { open: '++O&', close: '++', className: 'gel-aerowindow-chip gel-aero-orange' },
            { open: '++GL&', close: '++', className: 'gel-aerowindow-chip gel-aero-gold' },
            { open: '++Y&', close: '++', className: 'gel-aerowindow-chip gel-aero-yellow' },
            { open: '++L&', close: '++', className: 'gel-aerowindow-chip gel-aero-lime' },
            { open: '++G&', close: '++', className: 'gel-aerowindow-chip gel-aero-green' },
            { open: '++TU&', close: '++', className: 'gel-aerowindow-chip gel-aero-turquoise' },
            { open: '++T&', close: '++', className: 'gel-aerowindow-chip gel-aero-teal' },
            { open: '++C&', close: '++', className: 'gel-aerowindow-chip gel-aero-cyan' },
            { open: '++B&', close: '++', className: 'gel-aerowindow-chip gel-aero-blue' },
            { open: '++PR&', close: '++', className: 'gel-aerowindow-chip gel-aero-purple' },
            { open: '++PK&', close: '++', className: 'gel-aerowindow-chip gel-aero-pink' },
            { open: '++SL&', close: '++', className: 'gel-aerowindow-chip gel-aero-slate' },
            { open: '++W&', close: '++', className: 'gel-aerowindow-chip gel-aero-white' },
            { open: '++FG&', close: '++', className: 'gel-aerowindow-chip gel-aero-fog' },
            { open: '++BK&', close: '++', className: 'gel-aerowindow-chip gel-aero-black' },
            { open: '++R.', close: '++', className: 'gel-aerotab-chip gel-aero-red' },
            { open: '++O.', close: '++', className: 'gel-aerotab-chip gel-aero-orange' },
            { open: '++GL.', close: '++', className: 'gel-aerotab-chip gel-aero-gold' },
            { open: '++Y.', close: '++', className: 'gel-aerotab-chip gel-aero-yellow' },
            { open: '++L.', close: '++', className: 'gel-aerotab-chip gel-aero-lime' },
            { open: '++G.', close: '++', className: 'gel-aerotab-chip gel-aero-green' },
            { open: '++TU.', close: '++', className: 'gel-aerotab-chip gel-aero-turquoise' },
            { open: '++T.', close: '++', className: 'gel-aerotab-chip gel-aero-teal' },
            { open: '++C.', close: '++', className: 'gel-aerotab-chip gel-aero-cyan' },
            { open: '++B.', close: '++', className: 'gel-aerotab-chip gel-aero-blue' },
            { open: '++PR.', close: '++', className: 'gel-aerotab-chip gel-aero-purple' },
            { open: '++PK.', close: '++', className: 'gel-aerotab-chip gel-aero-pink' },
            { open: '++SL.', close: '++', className: 'gel-aerotab-chip gel-aero-slate' },
            { open: '++W.', close: '++', className: 'gel-aerotab-chip gel-aero-white' },
            { open: '++FG.', close: '++', className: 'gel-aerotab-chip gel-aero-fog' },
            { open: '++BK.', close: '++', className: 'gel-aerotab-chip gel-aero-black' },
            { open: '++R,', close: '++', className: 'gel-aerometer-chip gel-aero-red' },
            { open: '++O,', close: '++', className: 'gel-aerometer-chip gel-aero-orange' },
            { open: '++GL,', close: '++', className: 'gel-aerometer-chip gel-aero-gold' },
            { open: '++Y,', close: '++', className: 'gel-aerometer-chip gel-aero-yellow' },
            { open: '++L,', close: '++', className: 'gel-aerometer-chip gel-aero-lime' },
            { open: '++G,', close: '++', className: 'gel-aerometer-chip gel-aero-green' },
            { open: '++TU,', close: '++', className: 'gel-aerometer-chip gel-aero-turquoise' },
            { open: '++T,', close: '++', className: 'gel-aerometer-chip gel-aero-teal' },
            { open: '++C,', close: '++', className: 'gel-aerometer-chip gel-aero-cyan' },
            { open: '++B,', close: '++', className: 'gel-aerometer-chip gel-aero-blue' },
            { open: '++PR,', close: '++', className: 'gel-aerometer-chip gel-aero-purple' },
            { open: '++PK,', close: '++', className: 'gel-aerometer-chip gel-aero-pink' },
            { open: '++SL,', close: '++', className: 'gel-aerometer-chip gel-aero-slate' },
            { open: '++W,', close: '++', className: 'gel-aerometer-chip gel-aero-white' },
            { open: '++FG,', close: '++', className: 'gel-aerometer-chip gel-aero-fog' },
            { open: '++BK,', close: '++', className: 'gel-aerometer-chip gel-aero-black' },
            { open: '++R_', close: '++', className: 'gel-aerobevel-chip gel-aero-red' },
            { open: '++O_', close: '++', className: 'gel-aerobevel-chip gel-aero-orange' },
            { open: '++GL_', close: '++', className: 'gel-aerobevel-chip gel-aero-gold' },
            { open: '++Y_', close: '++', className: 'gel-aerobevel-chip gel-aero-yellow' },
            { open: '++L_', close: '++', className: 'gel-aerobevel-chip gel-aero-lime' },
            { open: '++G_', close: '++', className: 'gel-aerobevel-chip gel-aero-green' },
            { open: '++TU_', close: '++', className: 'gel-aerobevel-chip gel-aero-turquoise' },
            { open: '++T_', close: '++', className: 'gel-aerobevel-chip gel-aero-teal' },
            { open: '++C_', close: '++', className: 'gel-aerobevel-chip gel-aero-cyan' },
            { open: '++B_', close: '++', className: 'gel-aerobevel-chip gel-aero-blue' },
            { open: '++PR_', close: '++', className: 'gel-aerobevel-chip gel-aero-purple' },
            { open: '++PK_', close: '++', className: 'gel-aerobevel-chip gel-aero-pink' },
            { open: '++SL_', close: '++', className: 'gel-aerobevel-chip gel-aero-slate' },
            { open: '++W_', close: '++', className: 'gel-aerobevel-chip gel-aero-white' },
            { open: '++FG_', close: '++', className: 'gel-aerobevel-chip gel-aero-fog' },
            { open: '++BK_', close: '++', className: 'gel-aerobevel-chip gel-aero-black' },
            { open: '++R/', close: '++', className: 'gel-aeroswipe-chip gel-aero-red' },
            { open: '++O/', close: '++', className: 'gel-aeroswipe-chip gel-aero-orange' },
            { open: '++GL/', close: '++', className: 'gel-aeroswipe-chip gel-aero-gold' },
            { open: '++Y/', close: '++', className: 'gel-aeroswipe-chip gel-aero-yellow' },
            { open: '++L/', close: '++', className: 'gel-aeroswipe-chip gel-aero-lime' },
            { open: '++G/', close: '++', className: 'gel-aeroswipe-chip gel-aero-green' },
            { open: '++TU/', close: '++', className: 'gel-aeroswipe-chip gel-aero-turquoise' },
            { open: '++T/', close: '++', className: 'gel-aeroswipe-chip gel-aero-teal' },
            { open: '++C/', close: '++', className: 'gel-aeroswipe-chip gel-aero-cyan' },
            { open: '++B/', close: '++', className: 'gel-aeroswipe-chip gel-aero-blue' },
            { open: '++PR/', close: '++', className: 'gel-aeroswipe-chip gel-aero-purple' },
            { open: '++PK/', close: '++', className: 'gel-aeroswipe-chip gel-aero-pink' },
            { open: '++SL/', close: '++', className: 'gel-aeroswipe-chip gel-aero-slate' },
            { open: '++W/', close: '++', className: 'gel-aeroswipe-chip gel-aero-white' },
            { open: '++FG/', close: '++', className: 'gel-aeroswipe-chip gel-aero-fog' },
            { open: '++BK/', close: '++', className: 'gel-aeroswipe-chip gel-aero-black' },
            { open: '++R-', close: '++', className: 'gel-aerotape-chip gel-aero-red' },
            { open: '++O-', close: '++', className: 'gel-aerotape-chip gel-aero-orange' },
            { open: '++GL-', close: '++', className: 'gel-aerotape-chip gel-aero-gold' },
            { open: '++Y-', close: '++', className: 'gel-aerotape-chip gel-aero-yellow' },
            { open: '++L-', close: '++', className: 'gel-aerotape-chip gel-aero-lime' },
            { open: '++G-', close: '++', className: 'gel-aerotape-chip gel-aero-green' },
            { open: '++TU-', close: '++', className: 'gel-aerotape-chip gel-aero-turquoise' },
            { open: '++T-', close: '++', className: 'gel-aerotape-chip gel-aero-teal' },
            { open: '++C-', close: '++', className: 'gel-aerotape-chip gel-aero-cyan' },
            { open: '++B-', close: '++', className: 'gel-aerotape-chip gel-aero-blue' },
            { open: '++PR-', close: '++', className: 'gel-aerotape-chip gel-aero-purple' },
            { open: '++PK-', close: '++', className: 'gel-aerotape-chip gel-aero-pink' },
            { open: '++SL-', close: '++', className: 'gel-aerotape-chip gel-aero-slate' },
            { open: '++W-', close: '++', className: 'gel-aerotape-chip gel-aero-white' },
            { open: '++FG-', close: '++', className: 'gel-aerotape-chip gel-aero-fog' },
            { open: '++BK-', close: '++', className: 'gel-aerotape-chip gel-aero-black' },
            { open: '++R@', close: '++', className: 'gel-aerotail-chip gel-aero-red' },
            { open: '++O@', close: '++', className: 'gel-aerotail-chip gel-aero-orange' },
            { open: '++GL@', close: '++', className: 'gel-aerotail-chip gel-aero-gold' },
            { open: '++Y@', close: '++', className: 'gel-aerotail-chip gel-aero-yellow' },
            { open: '++L@', close: '++', className: 'gel-aerotail-chip gel-aero-lime' },
            { open: '++G@', close: '++', className: 'gel-aerotail-chip gel-aero-green' },
            { open: '++TU@', close: '++', className: 'gel-aerotail-chip gel-aero-turquoise' },
            { open: '++T@', close: '++', className: 'gel-aerotail-chip gel-aero-teal' },
            { open: '++C@', close: '++', className: 'gel-aerotail-chip gel-aero-cyan' },
            { open: '++B@', close: '++', className: 'gel-aerotail-chip gel-aero-blue' },
            { open: '++PR@', close: '++', className: 'gel-aerotail-chip gel-aero-purple' },
            { open: '++PK@', close: '++', className: 'gel-aerotail-chip gel-aero-pink' },
            { open: '++SL@', close: '++', className: 'gel-aerotail-chip gel-aero-slate' },
            { open: '++W@', close: '++', className: 'gel-aerotail-chip gel-aero-white' },
            { open: '++FG@', close: '++', className: 'gel-aerotail-chip gel-aero-fog' },
            { open: '++BK@', close: '++', className: 'gel-aerotail-chip gel-aero-black' },
            { open: '++R;', close: '++', className: 'gel-aerostack-chip gel-aero-red' },
            { open: '++O;', close: '++', className: 'gel-aerostack-chip gel-aero-orange' },
            { open: '++GL;', close: '++', className: 'gel-aerostack-chip gel-aero-gold' },
            { open: '++Y;', close: '++', className: 'gel-aerostack-chip gel-aero-yellow' },
            { open: '++L;', close: '++', className: 'gel-aerostack-chip gel-aero-lime' },
            { open: '++G;', close: '++', className: 'gel-aerostack-chip gel-aero-green' },
            { open: '++TU;', close: '++', className: 'gel-aerostack-chip gel-aero-turquoise' },
            { open: '++T;', close: '++', className: 'gel-aerostack-chip gel-aero-teal' },
            { open: '++C;', close: '++', className: 'gel-aerostack-chip gel-aero-cyan' },
            { open: '++B;', close: '++', className: 'gel-aerostack-chip gel-aero-blue' },
            { open: '++PR;', close: '++', className: 'gel-aerostack-chip gel-aero-purple' },
            { open: '++PK;', close: '++', className: 'gel-aerostack-chip gel-aero-pink' },
            { open: '++SL;', close: '++', className: 'gel-aerostack-chip gel-aero-slate' },
            { open: '++W;', close: '++', className: 'gel-aerostack-chip gel-aero-white' },
            { open: '++FG;', close: '++', className: 'gel-aerostack-chip gel-aero-fog' },
            { open: '++BK;', close: '++', className: 'gel-aerostack-chip gel-aero-black' },
            { open: '!!#R#', close: '#', className: 'gel-rim-chip gel-rim-red' },
            { open: '!!#O#', close: '#', className: 'gel-rim-chip gel-rim-orange' },
            { open: '!!#GL#', close: '#', className: 'gel-rim-chip gel-rim-gold' },
            { open: '!!#Y#', close: '#', className: 'gel-rim-chip gel-rim-yellow' },
            { open: '!!#L#', close: '#', className: 'gel-rim-chip gel-rim-lime' },
            { open: '!!#G#', close: '#', className: 'gel-rim-chip gel-rim-green' },
            { open: '!!#TU#', close: '#', className: 'gel-rim-chip gel-rim-turquoise' },
            { open: '!!#T#', close: '#', className: 'gel-rim-chip gel-rim-teal' },
            { open: '!!#C#', close: '#', className: 'gel-rim-chip gel-rim-cyan' },
            { open: '!!#B#', close: '#', className: 'gel-rim-chip gel-rim-blue' },
            { open: '!!#PR#', close: '#', className: 'gel-rim-chip gel-rim-purple' },
            { open: '!!#PK#', close: '#', className: 'gel-rim-chip gel-rim-pink' },
            { open: '!!#SL#', close: '#', className: 'gel-rim-chip gel-rim-slate' },
            { open: '!!#W#', close: '#', className: 'gel-rim-chip gel-rim-white' },
            { open: '!!#FG#', close: '#', className: 'gel-rim-chip gel-rim-fog' },
            { open: '!!#BK#', close: '#', className: 'gel-rim-chip gel-rim-black' },
            { open: '!!^R#', close: '#', className: 'gel-rimliquid-chip gel-rim-red' },
            { open: '!!^O#', close: '#', className: 'gel-rimliquid-chip gel-rim-orange' },
            { open: '!!^GL#', close: '#', className: 'gel-rimliquid-chip gel-rim-gold' },
            { open: '!!^Y#', close: '#', className: 'gel-rimliquid-chip gel-rim-yellow' },
            { open: '!!^L#', close: '#', className: 'gel-rimliquid-chip gel-rim-lime' },
            { open: '!!^G#', close: '#', className: 'gel-rimliquid-chip gel-rim-green' },
            { open: '!!^TU#', close: '#', className: 'gel-rimliquid-chip gel-rim-turquoise' },
            { open: '!!^T#', close: '#', className: 'gel-rimliquid-chip gel-rim-teal' },
            { open: '!!^C#', close: '#', className: 'gel-rimliquid-chip gel-rim-cyan' },
            { open: '!!^B#', close: '#', className: 'gel-rimliquid-chip gel-rim-blue' },
            { open: '!!^PR#', close: '#', className: 'gel-rimliquid-chip gel-rim-purple' },
            { open: '!!^PK#', close: '#', className: 'gel-rimliquid-chip gel-rim-pink' },
            { open: '!!^SL#', close: '#', className: 'gel-rimliquid-chip gel-rim-slate' },
            { open: '!!^W#', close: '#', className: 'gel-rimliquid-chip gel-rim-white' },
            { open: '!!^FG#', close: '#', className: 'gel-rimliquid-chip gel-rim-fog' },
            { open: '!!^BK#', close: '#', className: 'gel-rimliquid-chip gel-rim-black' },
            { open: '!!~R#', close: '#', className: 'gel-rimstripe-chip gel-rim-red' },
            { open: '!!~O#', close: '#', className: 'gel-rimstripe-chip gel-rim-orange' },
            { open: '!!~GL#', close: '#', className: 'gel-rimstripe-chip gel-rim-gold' },
            { open: '!!~Y#', close: '#', className: 'gel-rimstripe-chip gel-rim-yellow' },
            { open: '!!~L#', close: '#', className: 'gel-rimstripe-chip gel-rim-lime' },
            { open: '!!~G#', close: '#', className: 'gel-rimstripe-chip gel-rim-green' },
            { open: '!!~TU#', close: '#', className: 'gel-rimstripe-chip gel-rim-turquoise' },
            { open: '!!~T#', close: '#', className: 'gel-rimstripe-chip gel-rim-teal' },
            { open: '!!~C#', close: '#', className: 'gel-rimstripe-chip gel-rim-cyan' },
            { open: '!!~B#', close: '#', className: 'gel-rimstripe-chip gel-rim-blue' },
            { open: '!!~PR#', close: '#', className: 'gel-rimstripe-chip gel-rim-purple' },
            { open: '!!~PK#', close: '#', className: 'gel-rimstripe-chip gel-rim-pink' },
            { open: '!!~SL#', close: '#', className: 'gel-rimstripe-chip gel-rim-slate' },
            { open: '!!~W#', close: '#', className: 'gel-rimstripe-chip gel-rim-white' },
            { open: '!!~FG#', close: '#', className: 'gel-rimstripe-chip gel-rim-fog' },
            { open: '!!~BK#', close: '#', className: 'gel-rimstripe-chip gel-rim-black' },
            { open: '!!=R#', close: '#', className: 'gel-rimaccent-chip gel-rim-red' },
            { open: '!!=O#', close: '#', className: 'gel-rimaccent-chip gel-rim-orange' },
            { open: '!!=GL#', close: '#', className: 'gel-rimaccent-chip gel-rim-gold' },
            { open: '!!=Y#', close: '#', className: 'gel-rimaccent-chip gel-rim-yellow' },
            { open: '!!=L#', close: '#', className: 'gel-rimaccent-chip gel-rim-lime' },
            { open: '!!=G#', close: '#', className: 'gel-rimaccent-chip gel-rim-green' },
            { open: '!!=TU#', close: '#', className: 'gel-rimaccent-chip gel-rim-turquoise' },
            { open: '!!=T#', close: '#', className: 'gel-rimaccent-chip gel-rim-teal' },
            { open: '!!=C#', close: '#', className: 'gel-rimaccent-chip gel-rim-cyan' },
            { open: '!!=B#', close: '#', className: 'gel-rimaccent-chip gel-rim-blue' },
            { open: '!!=PR#', close: '#', className: 'gel-rimaccent-chip gel-rim-purple' },
            { open: '!!=PK#', close: '#', className: 'gel-rimaccent-chip gel-rim-pink' },
            { open: '!!=SL#', close: '#', className: 'gel-rimaccent-chip gel-rim-slate' },
            { open: '!!=W#', close: '#', className: 'gel-rimaccent-chip gel-rim-white' },
            { open: '!!=FG#', close: '#', className: 'gel-rimaccent-chip gel-rim-fog' },
            { open: '!!=BK#', close: '#', className: 'gel-rimaccent-chip gel-rim-black' },
            { open: '!!+R#', close: '#', className: 'gel-rimneon-chip gel-rim-red' },
            { open: '!!+O#', close: '#', className: 'gel-rimneon-chip gel-rim-orange' },
            { open: '!!+GL#', close: '#', className: 'gel-rimneon-chip gel-rim-gold' },
            { open: '!!+Y#', close: '#', className: 'gel-rimneon-chip gel-rim-yellow' },
            { open: '!!+L#', close: '#', className: 'gel-rimneon-chip gel-rim-lime' },
            { open: '!!+G#', close: '#', className: 'gel-rimneon-chip gel-rim-green' },
            { open: '!!+TU#', close: '#', className: 'gel-rimneon-chip gel-rim-turquoise' },
            { open: '!!+T#', close: '#', className: 'gel-rimneon-chip gel-rim-teal' },
            { open: '!!+C#', close: '#', className: 'gel-rimneon-chip gel-rim-cyan' },
            { open: '!!+B#', close: '#', className: 'gel-rimneon-chip gel-rim-blue' },
            { open: '!!+PR#', close: '#', className: 'gel-rimneon-chip gel-rim-purple' },
            { open: '!!+PK#', close: '#', className: 'gel-rimneon-chip gel-rim-pink' },
            { open: '!!+SL#', close: '#', className: 'gel-rimneon-chip gel-rim-slate' },
            { open: '!!+W#', close: '#', className: 'gel-rimneon-chip gel-rim-white' },
            { open: '!!+FG#', close: '#', className: 'gel-rimneon-chip gel-rim-fog' },
            { open: '!!+BK#', close: '#', className: 'gel-rimneon-chip gel-rim-black' },
            { open: '!!%R#', close: '#', className: 'gel-rimfrost-chip gel-rim-red' },
            { open: '!!%O#', close: '#', className: 'gel-rimfrost-chip gel-rim-orange' },
            { open: '!!%GL#', close: '#', className: 'gel-rimfrost-chip gel-rim-gold' },
            { open: '!!%Y#', close: '#', className: 'gel-rimfrost-chip gel-rim-yellow' },
            { open: '!!%L#', close: '#', className: 'gel-rimfrost-chip gel-rim-lime' },
            { open: '!!%G#', close: '#', className: 'gel-rimfrost-chip gel-rim-green' },
            { open: '!!%TU#', close: '#', className: 'gel-rimfrost-chip gel-rim-turquoise' },
            { open: '!!%T#', close: '#', className: 'gel-rimfrost-chip gel-rim-teal' },
            { open: '!!%C#', close: '#', className: 'gel-rimfrost-chip gel-rim-cyan' },
            { open: '!!%B#', close: '#', className: 'gel-rimfrost-chip gel-rim-blue' },
            { open: '!!%PR#', close: '#', className: 'gel-rimfrost-chip gel-rim-purple' },
            { open: '!!%PK#', close: '#', className: 'gel-rimfrost-chip gel-rim-pink' },
            { open: '!!%SL#', close: '#', className: 'gel-rimfrost-chip gel-rim-slate' },
            { open: '!!%W#', close: '#', className: 'gel-rimfrost-chip gel-rim-white' },
            { open: '!!%FG#', close: '#', className: 'gel-rimfrost-chip gel-rim-fog' },
            { open: '!!%BK#', close: '#', className: 'gel-rimfrost-chip gel-rim-black' },
            { open: '!!:R#', close: '#', className: 'gel-rimdouble-chip gel-rim-red' },
            { open: '!!:O#', close: '#', className: 'gel-rimdouble-chip gel-rim-orange' },
            { open: '!!:GL#', close: '#', className: 'gel-rimdouble-chip gel-rim-gold' },
            { open: '!!:Y#', close: '#', className: 'gel-rimdouble-chip gel-rim-yellow' },
            { open: '!!:L#', close: '#', className: 'gel-rimdouble-chip gel-rim-lime' },
            { open: '!!:G#', close: '#', className: 'gel-rimdouble-chip gel-rim-green' },
            { open: '!!:TU#', close: '#', className: 'gel-rimdouble-chip gel-rim-turquoise' },
            { open: '!!:T#', close: '#', className: 'gel-rimdouble-chip gel-rim-teal' },
            { open: '!!:C#', close: '#', className: 'gel-rimdouble-chip gel-rim-cyan' },
            { open: '!!:B#', close: '#', className: 'gel-rimdouble-chip gel-rim-blue' },
            { open: '!!:PR#', close: '#', className: 'gel-rimdouble-chip gel-rim-purple' },
            { open: '!!:PK#', close: '#', className: 'gel-rimdouble-chip gel-rim-pink' },
            { open: '!!:SL#', close: '#', className: 'gel-rimdouble-chip gel-rim-slate' },
            { open: '!!:W#', close: '#', className: 'gel-rimdouble-chip gel-rim-white' },
            { open: '!!:FG#', close: '#', className: 'gel-rimdouble-chip gel-rim-fog' },
            { open: '!!:BK#', close: '#', className: 'gel-rimdouble-chip gel-rim-black' },
            { open: '!!;R#', close: '#', className: 'gel-rimdots-chip gel-rim-red' },
            { open: '!!;O#', close: '#', className: 'gel-rimdots-chip gel-rim-orange' },
            { open: '!!;GL#', close: '#', className: 'gel-rimdots-chip gel-rim-gold' },
            { open: '!!;Y#', close: '#', className: 'gel-rimdots-chip gel-rim-yellow' },
            { open: '!!;L#', close: '#', className: 'gel-rimdots-chip gel-rim-lime' },
            { open: '!!;G#', close: '#', className: 'gel-rimdots-chip gel-rim-green' },
            { open: '!!;TU#', close: '#', className: 'gel-rimdots-chip gel-rim-turquoise' },
            { open: '!!;T#', close: '#', className: 'gel-rimdots-chip gel-rim-teal' },
            { open: '!!;C#', close: '#', className: 'gel-rimdots-chip gel-rim-cyan' },
            { open: '!!;B#', close: '#', className: 'gel-rimdots-chip gel-rim-blue' },
            { open: '!!;PR#', close: '#', className: 'gel-rimdots-chip gel-rim-purple' },
            { open: '!!;PK#', close: '#', className: 'gel-rimdots-chip gel-rim-pink' },
            { open: '!!;SL#', close: '#', className: 'gel-rimdots-chip gel-rim-slate' },
            { open: '!!;W#', close: '#', className: 'gel-rimdots-chip gel-rim-white' },
            { open: '!!;FG#', close: '#', className: 'gel-rimdots-chip gel-rim-fog' },
            { open: '!!;BK#', close: '#', className: 'gel-rimdots-chip gel-rim-black' },
            { open: '!!-R#', close: '#', className: 'gel-rimpearl-chip gel-rim-red' },
            { open: '!!-O#', close: '#', className: 'gel-rimpearl-chip gel-rim-orange' },
            { open: '!!-GL#', close: '#', className: 'gel-rimpearl-chip gel-rim-gold' },
            { open: '!!-Y#', close: '#', className: 'gel-rimpearl-chip gel-rim-yellow' },
            { open: '!!-L#', close: '#', className: 'gel-rimpearl-chip gel-rim-lime' },
            { open: '!!-G#', close: '#', className: 'gel-rimpearl-chip gel-rim-green' },
            { open: '!!-TU#', close: '#', className: 'gel-rimpearl-chip gel-rim-turquoise' },
            { open: '!!-T#', close: '#', className: 'gel-rimpearl-chip gel-rim-teal' },
            { open: '!!-C#', close: '#', className: 'gel-rimpearl-chip gel-rim-cyan' },
            { open: '!!-B#', close: '#', className: 'gel-rimpearl-chip gel-rim-blue' },
            { open: '!!-PR#', close: '#', className: 'gel-rimpearl-chip gel-rim-purple' },
            { open: '!!-PK#', close: '#', className: 'gel-rimpearl-chip gel-rim-pink' },
            { open: '!!-SL#', close: '#', className: 'gel-rimpearl-chip gel-rim-slate' },
            { open: '!!-W#', close: '#', className: 'gel-rimpearl-chip gel-rim-white' },
            { open: '!!-FG#', close: '#', className: 'gel-rimpearl-chip gel-rim-fog' },
            { open: '!!-BK#', close: '#', className: 'gel-rimpearl-chip gel-rim-black' },
            { open: '!!?R#', close: '#', className: 'gel-rimsteel-chip gel-rim-red' },
            { open: '!!?O#', close: '#', className: 'gel-rimsteel-chip gel-rim-orange' },
            { open: '!!?GL#', close: '#', className: 'gel-rimsteel-chip gel-rim-gold' },
            { open: '!!?Y#', close: '#', className: 'gel-rimsteel-chip gel-rim-yellow' },
            { open: '!!?L#', close: '#', className: 'gel-rimsteel-chip gel-rim-lime' },
            { open: '!!?G#', close: '#', className: 'gel-rimsteel-chip gel-rim-green' },
            { open: '!!?TU#', close: '#', className: 'gel-rimsteel-chip gel-rim-turquoise' },
            { open: '!!?T#', close: '#', className: 'gel-rimsteel-chip gel-rim-teal' },
            { open: '!!?C#', close: '#', className: 'gel-rimsteel-chip gel-rim-cyan' },
            { open: '!!?B#', close: '#', className: 'gel-rimsteel-chip gel-rim-blue' },
            { open: '!!?PR#', close: '#', className: 'gel-rimsteel-chip gel-rim-purple' },
            { open: '!!?PK#', close: '#', className: 'gel-rimsteel-chip gel-rim-pink' },
            { open: '!!?SL#', close: '#', className: 'gel-rimsteel-chip gel-rim-slate' },
            { open: '!!?W#', close: '#', className: 'gel-rimsteel-chip gel-rim-white' },
            { open: '!!?FG#', close: '#', className: 'gel-rimsteel-chip gel-rim-fog' },
            { open: '!!?BK#', close: '#', className: 'gel-rimsteel-chip gel-rim-black' },
            { open: '!!/R#', close: '#', className: 'gel-rimaurora-chip gel-rim-red' },
            { open: '!!/O#', close: '#', className: 'gel-rimaurora-chip gel-rim-orange' },
            { open: '!!/GL#', close: '#', className: 'gel-rimaurora-chip gel-rim-gold' },
            { open: '!!/Y#', close: '#', className: 'gel-rimaurora-chip gel-rim-yellow' },
            { open: '!!/L#', close: '#', className: 'gel-rimaurora-chip gel-rim-lime' },
            { open: '!!/G#', close: '#', className: 'gel-rimaurora-chip gel-rim-green' },
            { open: '!!/TU#', close: '#', className: 'gel-rimaurora-chip gel-rim-turquoise' },
            { open: '!!/T#', close: '#', className: 'gel-rimaurora-chip gel-rim-teal' },
            { open: '!!/C#', close: '#', className: 'gel-rimaurora-chip gel-rim-cyan' },
            { open: '!!/B#', close: '#', className: 'gel-rimaurora-chip gel-rim-blue' },
            { open: '!!/PR#', close: '#', className: 'gel-rimaurora-chip gel-rim-purple' },
            { open: '!!/PK#', close: '#', className: 'gel-rimaurora-chip gel-rim-pink' },
            { open: '!!/SL#', close: '#', className: 'gel-rimaurora-chip gel-rim-slate' },
            { open: '!!/W#', close: '#', className: 'gel-rimaurora-chip gel-rim-white' },
            { open: '!!/FG#', close: '#', className: 'gel-rimaurora-chip gel-rim-fog' },
            { open: '!!/BK#', close: '#', className: 'gel-rimaurora-chip gel-rim-black' },
            { open: '!!*R#', close: '#', className: 'gel-rimjelly-chip gel-rim-red' },
            { open: '!!*O#', close: '#', className: 'gel-rimjelly-chip gel-rim-orange' },
            { open: '!!*GL#', close: '#', className: 'gel-rimjelly-chip gel-rim-gold' },
            { open: '!!*Y#', close: '#', className: 'gel-rimjelly-chip gel-rim-yellow' },
            { open: '!!*L#', close: '#', className: 'gel-rimjelly-chip gel-rim-lime' },
            { open: '!!*G#', close: '#', className: 'gel-rimjelly-chip gel-rim-green' },
            { open: '!!*TU#', close: '#', className: 'gel-rimjelly-chip gel-rim-turquoise' },
            { open: '!!*T#', close: '#', className: 'gel-rimjelly-chip gel-rim-teal' },
            { open: '!!*C#', close: '#', className: 'gel-rimjelly-chip gel-rim-cyan' },
            { open: '!!*B#', close: '#', className: 'gel-rimjelly-chip gel-rim-blue' },
            { open: '!!*PR#', close: '#', className: 'gel-rimjelly-chip gel-rim-purple' },
            { open: '!!*PK#', close: '#', className: 'gel-rimjelly-chip gel-rim-pink' },
            { open: '!!*SL#', close: '#', className: 'gel-rimjelly-chip gel-rim-slate' },
            { open: '!!*W#', close: '#', className: 'gel-rimjelly-chip gel-rim-white' },
            { open: '!!*FG#', close: '#', className: 'gel-rimjelly-chip gel-rim-fog' },
            { open: '!!*BK#', close: '#', className: 'gel-rimjelly-chip gel-rim-black' },
            { open: '!!@R#', close: '#', className: 'gel-rimhail-chip gel-rim-red' },
            { open: '!!@O#', close: '#', className: 'gel-rimhail-chip gel-rim-orange' },
            { open: '!!@GL#', close: '#', className: 'gel-rimhail-chip gel-rim-gold' },
            { open: '!!@Y#', close: '#', className: 'gel-rimhail-chip gel-rim-yellow' },
            { open: '!!@L#', close: '#', className: 'gel-rimhail-chip gel-rim-lime' },
            { open: '!!@G#', close: '#', className: 'gel-rimhail-chip gel-rim-green' },
            { open: '!!@TU#', close: '#', className: 'gel-rimhail-chip gel-rim-turquoise' },
            { open: '!!@T#', close: '#', className: 'gel-rimhail-chip gel-rim-teal' },
            { open: '!!@C#', close: '#', className: 'gel-rimhail-chip gel-rim-cyan' },
            { open: '!!@B#', close: '#', className: 'gel-rimhail-chip gel-rim-blue' },
            { open: '!!@PR#', close: '#', className: 'gel-rimhail-chip gel-rim-purple' },
            { open: '!!@PK#', close: '#', className: 'gel-rimhail-chip gel-rim-pink' },
            { open: '!!@SL#', close: '#', className: 'gel-rimhail-chip gel-rim-slate' },
            { open: '!!@W#', close: '#', className: 'gel-rimhail-chip gel-rim-white' },
            { open: '!!@FG#', close: '#', className: 'gel-rimhail-chip gel-rim-fog' },
            { open: '!!@BK#', close: '#', className: 'gel-rimhail-chip gel-rim-black' },
            { open: '!!&R#', close: '#', className: 'gel-rhwash-chip gel-rim-red' },
            { open: '!!&O#', close: '#', className: 'gel-rhwash-chip gel-rim-orange' },
            { open: '!!&GL#', close: '#', className: 'gel-rhwash-chip gel-rim-gold' },
            { open: '!!&Y#', close: '#', className: 'gel-rhwash-chip gel-rim-yellow' },
            { open: '!!&L#', close: '#', className: 'gel-rhwash-chip gel-rim-lime' },
            { open: '!!&G#', close: '#', className: 'gel-rhwash-chip gel-rim-green' },
            { open: '!!&TU#', close: '#', className: 'gel-rhwash-chip gel-rim-turquoise' },
            { open: '!!&T#', close: '#', className: 'gel-rhwash-chip gel-rim-teal' },
            { open: '!!&C#', close: '#', className: 'gel-rhwash-chip gel-rim-cyan' },
            { open: '!!&B#', close: '#', className: 'gel-rhwash-chip gel-rim-blue' },
            { open: '!!&PR#', close: '#', className: 'gel-rhwash-chip gel-rim-purple' },
            { open: '!!&PK#', close: '#', className: 'gel-rhwash-chip gel-rim-pink' },
            { open: '!!&W#', close: '#', className: 'gel-rhwash-chip gel-rim-white' },
            { open: '!!&FG#', close: '#', className: 'gel-rhwash-chip gel-rim-fog' },
            { open: '!!&SL#', close: '#', className: 'gel-rhwash-chip gel-rim-slate' },
            { open: '!!&BK#', close: '#', className: 'gel-rhwash-chip gel-rim-black' },
            { open: '!!<R#', close: '#', className: 'gel-rhneon-chip gel-rim-red' },
            { open: '!!<O#', close: '#', className: 'gel-rhneon-chip gel-rim-orange' },
            { open: '!!<GL#', close: '#', className: 'gel-rhneon-chip gel-rim-gold' },
            { open: '!!<Y#', close: '#', className: 'gel-rhneon-chip gel-rim-yellow' },
            { open: '!!<L#', close: '#', className: 'gel-rhneon-chip gel-rim-lime' },
            { open: '!!<G#', close: '#', className: 'gel-rhneon-chip gel-rim-green' },
            { open: '!!<TU#', close: '#', className: 'gel-rhneon-chip gel-rim-turquoise' },
            { open: '!!<T#', close: '#', className: 'gel-rhneon-chip gel-rim-teal' },
            { open: '!!<C#', close: '#', className: 'gel-rhneon-chip gel-rim-cyan' },
            { open: '!!<B#', close: '#', className: 'gel-rhneon-chip gel-rim-blue' },
            { open: '!!<PR#', close: '#', className: 'gel-rhneon-chip gel-rim-purple' },
            { open: '!!<PK#', close: '#', className: 'gel-rhneon-chip gel-rim-pink' },
            { open: '!!<W#', close: '#', className: 'gel-rhneon-chip gel-rim-white' },
            { open: '!!<FG#', close: '#', className: 'gel-rhneon-chip gel-rim-fog' },
            { open: '!!<SL#', close: '#', className: 'gel-rhneon-chip gel-rim-slate' },
            { open: '!!<BK#', close: '#', className: 'gel-rhneon-chip gel-rim-black' },
            { open: '!!>R#', close: '#', className: 'gel-rhpencil-chip gel-rim-red' },
            { open: '!!>O#', close: '#', className: 'gel-rhpencil-chip gel-rim-orange' },
            { open: '!!>GL#', close: '#', className: 'gel-rhpencil-chip gel-rim-gold' },
            { open: '!!>Y#', close: '#', className: 'gel-rhpencil-chip gel-rim-yellow' },
            { open: '!!>L#', close: '#', className: 'gel-rhpencil-chip gel-rim-lime' },
            { open: '!!>G#', close: '#', className: 'gel-rhpencil-chip gel-rim-green' },
            { open: '!!>TU#', close: '#', className: 'gel-rhpencil-chip gel-rim-turquoise' },
            { open: '!!>T#', close: '#', className: 'gel-rhpencil-chip gel-rim-teal' },
            { open: '!!>C#', close: '#', className: 'gel-rhpencil-chip gel-rim-cyan' },
            { open: '!!>B#', close: '#', className: 'gel-rhpencil-chip gel-rim-blue' },
            { open: '!!>PR#', close: '#', className: 'gel-rhpencil-chip gel-rim-purple' },
            { open: '!!>PK#', close: '#', className: 'gel-rhpencil-chip gel-rim-pink' },
            { open: '!!>W#', close: '#', className: 'gel-rhpencil-chip gel-rim-white' },
            { open: '!!>FG#', close: '#', className: 'gel-rhpencil-chip gel-rim-fog' },
            { open: '!!>SL#', close: '#', className: 'gel-rhpencil-chip gel-rim-slate' },
            { open: '!!>BK#', close: '#', className: 'gel-rhpencil-chip gel-rim-black' },
            { open: '!!(R#', close: '#', className: 'gel-rhbrush-chip gel-rim-red' },
            { open: '!!(O#', close: '#', className: 'gel-rhbrush-chip gel-rim-orange' },
            { open: '!!(GL#', close: '#', className: 'gel-rhbrush-chip gel-rim-gold' },
            { open: '!!(Y#', close: '#', className: 'gel-rhbrush-chip gel-rim-yellow' },
            { open: '!!(L#', close: '#', className: 'gel-rhbrush-chip gel-rim-lime' },
            { open: '!!(G#', close: '#', className: 'gel-rhbrush-chip gel-rim-green' },
            { open: '!!(TU#', close: '#', className: 'gel-rhbrush-chip gel-rim-turquoise' },
            { open: '!!(T#', close: '#', className: 'gel-rhbrush-chip gel-rim-teal' },
            { open: '!!(C#', close: '#', className: 'gel-rhbrush-chip gel-rim-cyan' },
            { open: '!!(B#', close: '#', className: 'gel-rhbrush-chip gel-rim-blue' },
            { open: '!!(PR#', close: '#', className: 'gel-rhbrush-chip gel-rim-purple' },
            { open: '!!(PK#', close: '#', className: 'gel-rhbrush-chip gel-rim-pink' },
            { open: '!!(W#', close: '#', className: 'gel-rhbrush-chip gel-rim-white' },
            { open: '!!(FG#', close: '#', className: 'gel-rhbrush-chip gel-rim-fog' },
            { open: '!!(SL#', close: '#', className: 'gel-rhbrush-chip gel-rim-slate' },
            { open: '!!(BK#', close: '#', className: 'gel-rhbrush-chip gel-rim-black' },
            { open: '!!)R#', close: '#', className: 'gel-rhtape-chip gel-rim-red' },
            { open: '!!)O#', close: '#', className: 'gel-rhtape-chip gel-rim-orange' },
            { open: '!!)GL#', close: '#', className: 'gel-rhtape-chip gel-rim-gold' },
            { open: '!!)Y#', close: '#', className: 'gel-rhtape-chip gel-rim-yellow' },
            { open: '!!)L#', close: '#', className: 'gel-rhtape-chip gel-rim-lime' },
            { open: '!!)G#', close: '#', className: 'gel-rhtape-chip gel-rim-green' },
            { open: '!!)TU#', close: '#', className: 'gel-rhtape-chip gel-rim-turquoise' },
            { open: '!!)T#', close: '#', className: 'gel-rhtape-chip gel-rim-teal' },
            { open: '!!)C#', close: '#', className: 'gel-rhtape-chip gel-rim-cyan' },
            { open: '!!)B#', close: '#', className: 'gel-rhtape-chip gel-rim-blue' },
            { open: '!!)PR#', close: '#', className: 'gel-rhtape-chip gel-rim-purple' },
            { open: '!!)PK#', close: '#', className: 'gel-rhtape-chip gel-rim-pink' },
            { open: '!!)W#', close: '#', className: 'gel-rhtape-chip gel-rim-white' },
            { open: '!!)FG#', close: '#', className: 'gel-rhtape-chip gel-rim-fog' },
            { open: '!!)SL#', close: '#', className: 'gel-rhtape-chip gel-rim-slate' },
            { open: '!!)BK#', close: '#', className: 'gel-rhtape-chip gel-rim-black' },
            { open: '!![R#', close: '#', className: 'gel-rhbars-chip gel-rim-red' },
            { open: '!![O#', close: '#', className: 'gel-rhbars-chip gel-rim-orange' },
            { open: '!![GL#', close: '#', className: 'gel-rhbars-chip gel-rim-gold' },
            { open: '!![Y#', close: '#', className: 'gel-rhbars-chip gel-rim-yellow' },
            { open: '!![L#', close: '#', className: 'gel-rhbars-chip gel-rim-lime' },
            { open: '!![G#', close: '#', className: 'gel-rhbars-chip gel-rim-green' },
            { open: '!![TU#', close: '#', className: 'gel-rhbars-chip gel-rim-turquoise' },
            { open: '!![T#', close: '#', className: 'gel-rhbars-chip gel-rim-teal' },
            { open: '!![C#', close: '#', className: 'gel-rhbars-chip gel-rim-cyan' },
            { open: '!![B#', close: '#', className: 'gel-rhbars-chip gel-rim-blue' },
            { open: '!![PR#', close: '#', className: 'gel-rhbars-chip gel-rim-purple' },
            { open: '!![PK#', close: '#', className: 'gel-rhbars-chip gel-rim-pink' },
            { open: '!![W#', close: '#', className: 'gel-rhbars-chip gel-rim-white' },
            { open: '!![FG#', close: '#', className: 'gel-rhbars-chip gel-rim-fog' },
            { open: '!![SL#', close: '#', className: 'gel-rhbars-chip gel-rim-slate' },
            { open: '!![BK#', close: '#', className: 'gel-rhbars-chip gel-rim-black' },
            { open: '!!]R#', close: '#', className: 'gel-rhdots-chip gel-rim-red' },
            { open: '!!]O#', close: '#', className: 'gel-rhdots-chip gel-rim-orange' },
            { open: '!!]GL#', close: '#', className: 'gel-rhdots-chip gel-rim-gold' },
            { open: '!!]Y#', close: '#', className: 'gel-rhdots-chip gel-rim-yellow' },
            { open: '!!]L#', close: '#', className: 'gel-rhdots-chip gel-rim-lime' },
            { open: '!!]G#', close: '#', className: 'gel-rhdots-chip gel-rim-green' },
            { open: '!!]TU#', close: '#', className: 'gel-rhdots-chip gel-rim-turquoise' },
            { open: '!!]T#', close: '#', className: 'gel-rhdots-chip gel-rim-teal' },
            { open: '!!]C#', close: '#', className: 'gel-rhdots-chip gel-rim-cyan' },
            { open: '!!]B#', close: '#', className: 'gel-rhdots-chip gel-rim-blue' },
            { open: '!!]PR#', close: '#', className: 'gel-rhdots-chip gel-rim-purple' },
            { open: '!!]PK#', close: '#', className: 'gel-rhdots-chip gel-rim-pink' },
            { open: '!!]W#', close: '#', className: 'gel-rhdots-chip gel-rim-white' },
            { open: '!!]FG#', close: '#', className: 'gel-rhdots-chip gel-rim-fog' },
            { open: '!!]SL#', close: '#', className: 'gel-rhdots-chip gel-rim-slate' },
            { open: '!!]BK#', close: '#', className: 'gel-rhdots-chip gel-rim-black' },
            { open: '!!{R#', close: '#', className: 'gel-rhsel-chip gel-rim-red' },
            { open: '!!{O#', close: '#', className: 'gel-rhsel-chip gel-rim-orange' },
            { open: '!!{GL#', close: '#', className: 'gel-rhsel-chip gel-rim-gold' },
            { open: '!!{Y#', close: '#', className: 'gel-rhsel-chip gel-rim-yellow' },
            { open: '!!{L#', close: '#', className: 'gel-rhsel-chip gel-rim-lime' },
            { open: '!!{G#', close: '#', className: 'gel-rhsel-chip gel-rim-green' },
            { open: '!!{TU#', close: '#', className: 'gel-rhsel-chip gel-rim-turquoise' },
            { open: '!!{T#', close: '#', className: 'gel-rhsel-chip gel-rim-teal' },
            { open: '!!{C#', close: '#', className: 'gel-rhsel-chip gel-rim-cyan' },
            { open: '!!{B#', close: '#', className: 'gel-rhsel-chip gel-rim-blue' },
            { open: '!!{PR#', close: '#', className: 'gel-rhsel-chip gel-rim-purple' },
            { open: '!!{PK#', close: '#', className: 'gel-rhsel-chip gel-rim-pink' },
            { open: '!!{W#', close: '#', className: 'gel-rhsel-chip gel-rim-white' },
            { open: '!!{FG#', close: '#', className: 'gel-rhsel-chip gel-rim-fog' },
            { open: '!!{SL#', close: '#', className: 'gel-rhsel-chip gel-rim-slate' },
            { open: '!!{BK#', close: '#', className: 'gel-rhsel-chip gel-rim-black' },
            { open: '!!}R#', close: '#', className: 'gel-rhspot-chip gel-rim-red' },
            { open: '!!}O#', close: '#', className: 'gel-rhspot-chip gel-rim-orange' },
            { open: '!!}GL#', close: '#', className: 'gel-rhspot-chip gel-rim-gold' },
            { open: '!!}Y#', close: '#', className: 'gel-rhspot-chip gel-rim-yellow' },
            { open: '!!}L#', close: '#', className: 'gel-rhspot-chip gel-rim-lime' },
            { open: '!!}G#', close: '#', className: 'gel-rhspot-chip gel-rim-green' },
            { open: '!!}TU#', close: '#', className: 'gel-rhspot-chip gel-rim-turquoise' },
            { open: '!!}T#', close: '#', className: 'gel-rhspot-chip gel-rim-teal' },
            { open: '!!}C#', close: '#', className: 'gel-rhspot-chip gel-rim-cyan' },
            { open: '!!}B#', close: '#', className: 'gel-rhspot-chip gel-rim-blue' },
            { open: '!!}PR#', close: '#', className: 'gel-rhspot-chip gel-rim-purple' },
            { open: '!!}PK#', close: '#', className: 'gel-rhspot-chip gel-rim-pink' },
            { open: '!!}W#', close: '#', className: 'gel-rhspot-chip gel-rim-white' },
            { open: '!!}FG#', close: '#', className: 'gel-rhspot-chip gel-rim-fog' },
            { open: '!!}SL#', close: '#', className: 'gel-rhspot-chip gel-rim-slate' },
            { open: '!!}BK#', close: '#', className: 'gel-rhspot-chip gel-rim-black' },
            { open: '!!|R#', close: '#', className: 'gel-rhchalk-chip gel-rim-red' },
            { open: '!!|O#', close: '#', className: 'gel-rhchalk-chip gel-rim-orange' },
            { open: '!!|GL#', close: '#', className: 'gel-rhchalk-chip gel-rim-gold' },
            { open: '!!|Y#', close: '#', className: 'gel-rhchalk-chip gel-rim-yellow' },
            { open: '!!|L#', close: '#', className: 'gel-rhchalk-chip gel-rim-lime' },
            { open: '!!|G#', close: '#', className: 'gel-rhchalk-chip gel-rim-green' },
            { open: '!!|TU#', close: '#', className: 'gel-rhchalk-chip gel-rim-turquoise' },
            { open: '!!|T#', close: '#', className: 'gel-rhchalk-chip gel-rim-teal' },
            { open: '!!|C#', close: '#', className: 'gel-rhchalk-chip gel-rim-cyan' },
            { open: '!!|B#', close: '#', className: 'gel-rhchalk-chip gel-rim-blue' },
            { open: '!!|PR#', close: '#', className: 'gel-rhchalk-chip gel-rim-purple' },
            { open: '!!|PK#', close: '#', className: 'gel-rhchalk-chip gel-rim-pink' },
            { open: '!!|W#', close: '#', className: 'gel-rhchalk-chip gel-rim-white' },
            { open: '!!|FG#', close: '#', className: 'gel-rhchalk-chip gel-rim-fog' },
            { open: '!!|SL#', close: '#', className: 'gel-rhchalk-chip gel-rim-slate' },
            { open: '!!|BK#', close: '#', className: 'gel-rhchalk-chip gel-rim-black' },
            { open: '!!_R#', close: '#', className: 'gel-rhcrayon-chip gel-rim-red' },
            { open: '!!_O#', close: '#', className: 'gel-rhcrayon-chip gel-rim-orange' },
            { open: '!!_GL#', close: '#', className: 'gel-rhcrayon-chip gel-rim-gold' },
            { open: '!!_Y#', close: '#', className: 'gel-rhcrayon-chip gel-rim-yellow' },
            { open: '!!_L#', close: '#', className: 'gel-rhcrayon-chip gel-rim-lime' },
            { open: '!!_G#', close: '#', className: 'gel-rhcrayon-chip gel-rim-green' },
            { open: '!!_TU#', close: '#', className: 'gel-rhcrayon-chip gel-rim-turquoise' },
            { open: '!!_T#', close: '#', className: 'gel-rhcrayon-chip gel-rim-teal' },
            { open: '!!_C#', close: '#', className: 'gel-rhcrayon-chip gel-rim-cyan' },
            { open: '!!_B#', close: '#', className: 'gel-rhcrayon-chip gel-rim-blue' },
            { open: '!!_PR#', close: '#', className: 'gel-rhcrayon-chip gel-rim-purple' },
            { open: '!!_PK#', close: '#', className: 'gel-rhcrayon-chip gel-rim-pink' },
            { open: '!!_W#', close: '#', className: 'gel-rhcrayon-chip gel-rim-white' },
            { open: '!!_FG#', close: '#', className: 'gel-rhcrayon-chip gel-rim-fog' },
            { open: '!!_SL#', close: '#', className: 'gel-rhcrayon-chip gel-rim-slate' },
            { open: '!!_BK#', close: '#', className: 'gel-rhcrayon-chip gel-rim-black' },
            { open: '!!,R#', close: '#', className: 'gel-rhglit-chip gel-rim-red' },
            { open: '!!,O#', close: '#', className: 'gel-rhglit-chip gel-rim-orange' },
            { open: '!!,GL#', close: '#', className: 'gel-rhglit-chip gel-rim-gold' },
            { open: '!!,Y#', close: '#', className: 'gel-rhglit-chip gel-rim-yellow' },
            { open: '!!,L#', close: '#', className: 'gel-rhglit-chip gel-rim-lime' },
            { open: '!!,G#', close: '#', className: 'gel-rhglit-chip gel-rim-green' },
            { open: '!!,TU#', close: '#', className: 'gel-rhglit-chip gel-rim-turquoise' },
            { open: '!!,T#', close: '#', className: 'gel-rhglit-chip gel-rim-teal' },
            { open: '!!,C#', close: '#', className: 'gel-rhglit-chip gel-rim-cyan' },
            { open: '!!,B#', close: '#', className: 'gel-rhglit-chip gel-rim-blue' },
            { open: '!!,PR#', close: '#', className: 'gel-rhglit-chip gel-rim-purple' },
            { open: '!!,PK#', close: '#', className: 'gel-rhglit-chip gel-rim-pink' },
            { open: '!!,W#', close: '#', className: 'gel-rhglit-chip gel-rim-white' },
            { open: '!!,FG#', close: '#', className: 'gel-rhglit-chip gel-rim-fog' },
            { open: '!!,SL#', close: '#', className: 'gel-rhglit-chip gel-rim-slate' },
            { open: '!!,BK#', close: '#', className: 'gel-rhglit-chip gel-rim-black' },
            { open: '!!.R#', close: '#', className: 'gel-rhwater-chip gel-rim-red' },
            { open: '!!.O#', close: '#', className: 'gel-rhwater-chip gel-rim-orange' },
            { open: '!!.GL#', close: '#', className: 'gel-rhwater-chip gel-rim-gold' },
            { open: '!!.Y#', close: '#', className: 'gel-rhwater-chip gel-rim-yellow' },
            { open: '!!.L#', close: '#', className: 'gel-rhwater-chip gel-rim-lime' },
            { open: '!!.G#', close: '#', className: 'gel-rhwater-chip gel-rim-green' },
            { open: '!!.TU#', close: '#', className: 'gel-rhwater-chip gel-rim-turquoise' },
            { open: '!!.T#', close: '#', className: 'gel-rhwater-chip gel-rim-teal' },
            { open: '!!.C#', close: '#', className: 'gel-rhwater-chip gel-rim-cyan' },
            { open: '!!.B#', close: '#', className: 'gel-rhwater-chip gel-rim-blue' },
            { open: '!!.PR#', close: '#', className: 'gel-rhwater-chip gel-rim-purple' },
            { open: '!!.PK#', close: '#', className: 'gel-rhwater-chip gel-rim-pink' },
            { open: '!!.W#', close: '#', className: 'gel-rhwater-chip gel-rim-white' },
            { open: '!!.FG#', close: '#', className: 'gel-rhwater-chip gel-rim-fog' },
            { open: '!!.SL#', close: '#', className: 'gel-rhwater-chip gel-rim-slate' },
            { open: '!!.BK#', close: '#', className: 'gel-rhwater-chip gel-rim-black' },
            { open: '!!"R#', close: '#', className: 'gel-rhscrib-chip gel-rim-red' },
            { open: '!!"O#', close: '#', className: 'gel-rhscrib-chip gel-rim-orange' },
            { open: '!!"GL#', close: '#', className: 'gel-rhscrib-chip gel-rim-gold' },
            { open: '!!"Y#', close: '#', className: 'gel-rhscrib-chip gel-rim-yellow' },
            { open: '!!"L#', close: '#', className: 'gel-rhscrib-chip gel-rim-lime' },
            { open: '!!"G#', close: '#', className: 'gel-rhscrib-chip gel-rim-green' },
            { open: '!!"TU#', close: '#', className: 'gel-rhscrib-chip gel-rim-turquoise' },
            { open: '!!"T#', close: '#', className: 'gel-rhscrib-chip gel-rim-teal' },
            { open: '!!"C#', close: '#', className: 'gel-rhscrib-chip gel-rim-cyan' },
            { open: '!!"B#', close: '#', className: 'gel-rhscrib-chip gel-rim-blue' },
            { open: '!!"PR#', close: '#', className: 'gel-rhscrib-chip gel-rim-purple' },
            { open: '!!"PK#', close: '#', className: 'gel-rhscrib-chip gel-rim-pink' },
            { open: '!!"W#', close: '#', className: 'gel-rhscrib-chip gel-rim-white' },
            { open: '!!"FG#', close: '#', className: 'gel-rhscrib-chip gel-rim-fog' },
            { open: '!!"SL#', close: '#', className: 'gel-rhscrib-chip gel-rim-slate' },
            { open: '!!"BK#', close: '#', className: 'gel-rhscrib-chip gel-rim-black' },
            { open: '!!\'R#', close: '#', className: 'gel-rhsticky-chip gel-rim-red' },
            { open: '!!\'O#', close: '#', className: 'gel-rhsticky-chip gel-rim-orange' },
            { open: '!!\'GL#', close: '#', className: 'gel-rhsticky-chip gel-rim-gold' },
            { open: '!!\'Y#', close: '#', className: 'gel-rhsticky-chip gel-rim-yellow' },
            { open: '!!\'L#', close: '#', className: 'gel-rhsticky-chip gel-rim-lime' },
            { open: '!!\'G#', close: '#', className: 'gel-rhsticky-chip gel-rim-green' },
            { open: '!!\'TU#', close: '#', className: 'gel-rhsticky-chip gel-rim-turquoise' },
            { open: '!!\'T#', close: '#', className: 'gel-rhsticky-chip gel-rim-teal' },
            { open: '!!\'C#', close: '#', className: 'gel-rhsticky-chip gel-rim-cyan' },
            { open: '!!\'B#', close: '#', className: 'gel-rhsticky-chip gel-rim-blue' },
            { open: '!!\'PR#', close: '#', className: 'gel-rhsticky-chip gel-rim-purple' },
            { open: '!!\'PK#', close: '#', className: 'gel-rhsticky-chip gel-rim-pink' },
            { open: '!!\'W#', close: '#', className: 'gel-rhsticky-chip gel-rim-white' },
            { open: '!!\'FG#', close: '#', className: 'gel-rhsticky-chip gel-rim-fog' },
            { open: '!!\'SL#', close: '#', className: 'gel-rhsticky-chip gel-rim-slate' },
            { open: '!!\'BK#', close: '#', className: 'gel-rhsticky-chip gel-rim-black' },
            { open: '!!1R#', close: '#', className: 'gel-rhglow-chip gel-rim-red' },
            { open: '!!1O#', close: '#', className: 'gel-rhglow-chip gel-rim-orange' },
            { open: '!!1GL#', close: '#', className: 'gel-rhglow-chip gel-rim-gold' },
            { open: '!!1Y#', close: '#', className: 'gel-rhglow-chip gel-rim-yellow' },
            { open: '!!1L#', close: '#', className: 'gel-rhglow-chip gel-rim-lime' },
            { open: '!!1G#', close: '#', className: 'gel-rhglow-chip gel-rim-green' },
            { open: '!!1TU#', close: '#', className: 'gel-rhglow-chip gel-rim-turquoise' },
            { open: '!!1T#', close: '#', className: 'gel-rhglow-chip gel-rim-teal' },
            { open: '!!1C#', close: '#', className: 'gel-rhglow-chip gel-rim-cyan' },
            { open: '!!1B#', close: '#', className: 'gel-rhglow-chip gel-rim-blue' },
            { open: '!!1PR#', close: '#', className: 'gel-rhglow-chip gel-rim-purple' },
            { open: '!!1PK#', close: '#', className: 'gel-rhglow-chip gel-rim-pink' },
            { open: '!!1W#', close: '#', className: 'gel-rhglow-chip gel-rim-white' },
            { open: '!!1FG#', close: '#', className: 'gel-rhglow-chip gel-rim-fog' },
            { open: '!!1SL#', close: '#', className: 'gel-rhglow-chip gel-rim-slate' },
            { open: '!!1BK#', close: '#', className: 'gel-rhglow-chip gel-rim-black' },
            { open: '!!2R#', close: '#', className: 'gel-rhsun-chip gel-rim-red' },
            { open: '!!2O#', close: '#', className: 'gel-rhsun-chip gel-rim-orange' },
            { open: '!!2GL#', close: '#', className: 'gel-rhsun-chip gel-rim-gold' },
            { open: '!!2Y#', close: '#', className: 'gel-rhsun-chip gel-rim-yellow' },
            { open: '!!2L#', close: '#', className: 'gel-rhsun-chip gel-rim-lime' },
            { open: '!!2G#', close: '#', className: 'gel-rhsun-chip gel-rim-green' },
            { open: '!!2TU#', close: '#', className: 'gel-rhsun-chip gel-rim-turquoise' },
            { open: '!!2T#', close: '#', className: 'gel-rhsun-chip gel-rim-teal' },
            { open: '!!2C#', close: '#', className: 'gel-rhsun-chip gel-rim-cyan' },
            { open: '!!2B#', close: '#', className: 'gel-rhsun-chip gel-rim-blue' },
            { open: '!!2PR#', close: '#', className: 'gel-rhsun-chip gel-rim-purple' },
            { open: '!!2PK#', close: '#', className: 'gel-rhsun-chip gel-rim-pink' },
            { open: '!!2W#', close: '#', className: 'gel-rhsun-chip gel-rim-white' },
            { open: '!!2FG#', close: '#', className: 'gel-rhsun-chip gel-rim-fog' },
            { open: '!!2SL#', close: '#', className: 'gel-rhsun-chip gel-rim-slate' },
            { open: '!!2BK#', close: '#', className: 'gel-rhsun-chip gel-rim-black' },
            { open: '!!3R#', close: '#', className: 'gel-rhbleed-chip gel-rim-red' },
            { open: '!!3O#', close: '#', className: 'gel-rhbleed-chip gel-rim-orange' },
            { open: '!!3GL#', close: '#', className: 'gel-rhbleed-chip gel-rim-gold' },
            { open: '!!3Y#', close: '#', className: 'gel-rhbleed-chip gel-rim-yellow' },
            { open: '!!3L#', close: '#', className: 'gel-rhbleed-chip gel-rim-lime' },
            { open: '!!3G#', close: '#', className: 'gel-rhbleed-chip gel-rim-green' },
            { open: '!!3TU#', close: '#', className: 'gel-rhbleed-chip gel-rim-turquoise' },
            { open: '!!3T#', close: '#', className: 'gel-rhbleed-chip gel-rim-teal' },
            { open: '!!3C#', close: '#', className: 'gel-rhbleed-chip gel-rim-cyan' },
            { open: '!!3B#', close: '#', className: 'gel-rhbleed-chip gel-rim-blue' },
            { open: '!!3PR#', close: '#', className: 'gel-rhbleed-chip gel-rim-purple' },
            { open: '!!3PK#', close: '#', className: 'gel-rhbleed-chip gel-rim-pink' },
            { open: '!!3W#', close: '#', className: 'gel-rhbleed-chip gel-rim-white' },
            { open: '!!3FG#', close: '#', className: 'gel-rhbleed-chip gel-rim-fog' },
            { open: '!!3SL#', close: '#', className: 'gel-rhbleed-chip gel-rim-slate' },
            { open: '!!3BK#', close: '#', className: 'gel-rhbleed-chip gel-rim-black' },
            { open: '!!4R#', close: '#', className: 'gel-rhcut-chip gel-rim-red' },
            { open: '!!4O#', close: '#', className: 'gel-rhcut-chip gel-rim-orange' },
            { open: '!!4GL#', close: '#', className: 'gel-rhcut-chip gel-rim-gold' },
            { open: '!!4Y#', close: '#', className: 'gel-rhcut-chip gel-rim-yellow' },
            { open: '!!4L#', close: '#', className: 'gel-rhcut-chip gel-rim-lime' },
            { open: '!!4G#', close: '#', className: 'gel-rhcut-chip gel-rim-green' },
            { open: '!!4TU#', close: '#', className: 'gel-rhcut-chip gel-rim-turquoise' },
            { open: '!!4T#', close: '#', className: 'gel-rhcut-chip gel-rim-teal' },
            { open: '!!4C#', close: '#', className: 'gel-rhcut-chip gel-rim-cyan' },
            { open: '!!4B#', close: '#', className: 'gel-rhcut-chip gel-rim-blue' },
            { open: '!!4PR#', close: '#', className: 'gel-rhcut-chip gel-rim-purple' },
            { open: '!!4PK#', close: '#', className: 'gel-rhcut-chip gel-rim-pink' },
            { open: '!!4W#', close: '#', className: 'gel-rhcut-chip gel-rim-white' },
            { open: '!!4FG#', close: '#', className: 'gel-rhcut-chip gel-rim-fog' },
            { open: '!!4SL#', close: '#', className: 'gel-rhcut-chip gel-rim-slate' },
            { open: '!!4BK#', close: '#', className: 'gel-rhcut-chip gel-rim-black' },
            { open: '!!5R#', close: '#', className: 'gel-rhscan-chip gel-rim-red' },
            { open: '!!5O#', close: '#', className: 'gel-rhscan-chip gel-rim-orange' },
            { open: '!!5GL#', close: '#', className: 'gel-rhscan-chip gel-rim-gold' },
            { open: '!!5Y#', close: '#', className: 'gel-rhscan-chip gel-rim-yellow' },
            { open: '!!5L#', close: '#', className: 'gel-rhscan-chip gel-rim-lime' },
            { open: '!!5G#', close: '#', className: 'gel-rhscan-chip gel-rim-green' },
            { open: '!!5TU#', close: '#', className: 'gel-rhscan-chip gel-rim-turquoise' },
            { open: '!!5T#', close: '#', className: 'gel-rhscan-chip gel-rim-teal' },
            { open: '!!5C#', close: '#', className: 'gel-rhscan-chip gel-rim-cyan' },
            { open: '!!5B#', close: '#', className: 'gel-rhscan-chip gel-rim-blue' },
            { open: '!!5PR#', close: '#', className: 'gel-rhscan-chip gel-rim-purple' },
            { open: '!!5PK#', close: '#', className: 'gel-rhscan-chip gel-rim-pink' },
            { open: '!!5W#', close: '#', className: 'gel-rhscan-chip gel-rim-white' },
            { open: '!!5FG#', close: '#', className: 'gel-rhscan-chip gel-rim-fog' },
            { open: '!!5SL#', close: '#', className: 'gel-rhscan-chip gel-rim-slate' },
            { open: '!!5BK#', close: '#', className: 'gel-rhscan-chip gel-rim-black' },
            { open: '!!6R#', close: '#', className: 'gel-rharrow-chip gel-rim-red' },
            { open: '!!6O#', close: '#', className: 'gel-rharrow-chip gel-rim-orange' },
            { open: '!!6GL#', close: '#', className: 'gel-rharrow-chip gel-rim-gold' },
            { open: '!!6Y#', close: '#', className: 'gel-rharrow-chip gel-rim-yellow' },
            { open: '!!6L#', close: '#', className: 'gel-rharrow-chip gel-rim-lime' },
            { open: '!!6G#', close: '#', className: 'gel-rharrow-chip gel-rim-green' },
            { open: '!!6TU#', close: '#', className: 'gel-rharrow-chip gel-rim-turquoise' },
            { open: '!!6T#', close: '#', className: 'gel-rharrow-chip gel-rim-teal' },
            { open: '!!6C#', close: '#', className: 'gel-rharrow-chip gel-rim-cyan' },
            { open: '!!6B#', close: '#', className: 'gel-rharrow-chip gel-rim-blue' },
            { open: '!!6PR#', close: '#', className: 'gel-rharrow-chip gel-rim-purple' },
            { open: '!!6PK#', close: '#', className: 'gel-rharrow-chip gel-rim-pink' },
            { open: '!!6W#', close: '#', className: 'gel-rharrow-chip gel-rim-white' },
            { open: '!!6FG#', close: '#', className: 'gel-rharrow-chip gel-rim-fog' },
            { open: '!!6SL#', close: '#', className: 'gel-rharrow-chip gel-rim-slate' },
            { open: '!!6BK#', close: '#', className: 'gel-rharrow-chip gel-rim-black' },
            { open: '!!7R#', close: '#', className: 'gel-rhgrid-chip gel-rim-red' },
            { open: '!!7O#', close: '#', className: 'gel-rhgrid-chip gel-rim-orange' },
            { open: '!!7GL#', close: '#', className: 'gel-rhgrid-chip gel-rim-gold' },
            { open: '!!7Y#', close: '#', className: 'gel-rhgrid-chip gel-rim-yellow' },
            { open: '!!7L#', close: '#', className: 'gel-rhgrid-chip gel-rim-lime' },
            { open: '!!7G#', close: '#', className: 'gel-rhgrid-chip gel-rim-green' },
            { open: '!!7TU#', close: '#', className: 'gel-rhgrid-chip gel-rim-turquoise' },
            { open: '!!7T#', close: '#', className: 'gel-rhgrid-chip gel-rim-teal' },
            { open: '!!7C#', close: '#', className: 'gel-rhgrid-chip gel-rim-cyan' },
            { open: '!!7B#', close: '#', className: 'gel-rhgrid-chip gel-rim-blue' },
            { open: '!!7PR#', close: '#', className: 'gel-rhgrid-chip gel-rim-purple' },
            { open: '!!7PK#', close: '#', className: 'gel-rhgrid-chip gel-rim-pink' },
            { open: '!!7W#', close: '#', className: 'gel-rhgrid-chip gel-rim-white' },
            { open: '!!7FG#', close: '#', className: 'gel-rhgrid-chip gel-rim-fog' },
            { open: '!!7SL#', close: '#', className: 'gel-rhgrid-chip gel-rim-slate' },
            { open: '!!7BK#', close: '#', className: 'gel-rhgrid-chip gel-rim-black' },
            { open: '!!8R#', close: '#', className: 'gel-rhhalf-chip gel-rim-red' },
            { open: '!!8O#', close: '#', className: 'gel-rhhalf-chip gel-rim-orange' },
            { open: '!!8GL#', close: '#', className: 'gel-rhhalf-chip gel-rim-gold' },
            { open: '!!8Y#', close: '#', className: 'gel-rhhalf-chip gel-rim-yellow' },
            { open: '!!8L#', close: '#', className: 'gel-rhhalf-chip gel-rim-lime' },
            { open: '!!8G#', close: '#', className: 'gel-rhhalf-chip gel-rim-green' },
            { open: '!!8TU#', close: '#', className: 'gel-rhhalf-chip gel-rim-turquoise' },
            { open: '!!8T#', close: '#', className: 'gel-rhhalf-chip gel-rim-teal' },
            { open: '!!8C#', close: '#', className: 'gel-rhhalf-chip gel-rim-cyan' },
            { open: '!!8B#', close: '#', className: 'gel-rhhalf-chip gel-rim-blue' },
            { open: '!!8PR#', close: '#', className: 'gel-rhhalf-chip gel-rim-purple' },
            { open: '!!8PK#', close: '#', className: 'gel-rhhalf-chip gel-rim-pink' },
            { open: '!!8W#', close: '#', className: 'gel-rhhalf-chip gel-rim-white' },
            { open: '!!8FG#', close: '#', className: 'gel-rhhalf-chip gel-rim-fog' },
            { open: '!!8SL#', close: '#', className: 'gel-rhhalf-chip gel-rim-slate' },
            { open: '!!8BK#', close: '#', className: 'gel-rhhalf-chip gel-rim-black' },
            { open: '!!9R#', close: '#', className: 'gel-rhwavy-chip gel-rim-red' },
            { open: '!!9O#', close: '#', className: 'gel-rhwavy-chip gel-rim-orange' },
            { open: '!!9GL#', close: '#', className: 'gel-rhwavy-chip gel-rim-gold' },
            { open: '!!9Y#', close: '#', className: 'gel-rhwavy-chip gel-rim-yellow' },
            { open: '!!9L#', close: '#', className: 'gel-rhwavy-chip gel-rim-lime' },
            { open: '!!9G#', close: '#', className: 'gel-rhwavy-chip gel-rim-green' },
            { open: '!!9TU#', close: '#', className: 'gel-rhwavy-chip gel-rim-turquoise' },
            { open: '!!9T#', close: '#', className: 'gel-rhwavy-chip gel-rim-teal' },
            { open: '!!9C#', close: '#', className: 'gel-rhwavy-chip gel-rim-cyan' },
            { open: '!!9B#', close: '#', className: 'gel-rhwavy-chip gel-rim-blue' },
            { open: '!!9PR#', close: '#', className: 'gel-rhwavy-chip gel-rim-purple' },
            { open: '!!9PK#', close: '#', className: 'gel-rhwavy-chip gel-rim-pink' },
            { open: '!!9W#', close: '#', className: 'gel-rhwavy-chip gel-rim-white' },
            { open: '!!9FG#', close: '#', className: 'gel-rhwavy-chip gel-rim-fog' },
            { open: '!!9SL#', close: '#', className: 'gel-rhwavy-chip gel-rim-slate' },
            { open: '!!9BK#', close: '#', className: 'gel-rhwavy-chip gel-rim-black' },
            { open: '!!0R#', close: '#', className: 'gel-rhbrack-chip gel-rim-red' },
            { open: '!!0O#', close: '#', className: 'gel-rhbrack-chip gel-rim-orange' },
            { open: '!!0GL#', close: '#', className: 'gel-rhbrack-chip gel-rim-gold' },
            { open: '!!0Y#', close: '#', className: 'gel-rhbrack-chip gel-rim-yellow' },
            { open: '!!0L#', close: '#', className: 'gel-rhbrack-chip gel-rim-lime' },
            { open: '!!0G#', close: '#', className: 'gel-rhbrack-chip gel-rim-green' },
            { open: '!!0TU#', close: '#', className: 'gel-rhbrack-chip gel-rim-turquoise' },
            { open: '!!0T#', close: '#', className: 'gel-rhbrack-chip gel-rim-teal' },
            { open: '!!0C#', close: '#', className: 'gel-rhbrack-chip gel-rim-cyan' },
            { open: '!!0B#', close: '#', className: 'gel-rhbrack-chip gel-rim-blue' },
            { open: '!!0PR#', close: '#', className: 'gel-rhbrack-chip gel-rim-purple' },
            { open: '!!0PK#', close: '#', className: 'gel-rhbrack-chip gel-rim-pink' },
            { open: '!!0W#', close: '#', className: 'gel-rhbrack-chip gel-rim-white' },
            { open: '!!0FG#', close: '#', className: 'gel-rhbrack-chip gel-rim-fog' },
            { open: '!!0SL#', close: '#', className: 'gel-rhbrack-chip gel-rim-slate' },
            { open: '!!0BK#', close: '#', className: 'gel-rhbrack-chip gel-rim-black' },
            { open: '!!<]R#', close: '#', className: 'gel-rhribbon-chip gel-rim-red' },
            { open: '!!<]O#', close: '#', className: 'gel-rhribbon-chip gel-rim-orange' },
            { open: '!!<]GL#', close: '#', className: 'gel-rhribbon-chip gel-rim-gold' },
            { open: '!!<]Y#', close: '#', className: 'gel-rhribbon-chip gel-rim-yellow' },
            { open: '!!<]L#', close: '#', className: 'gel-rhribbon-chip gel-rim-lime' },
            { open: '!!<]G#', close: '#', className: 'gel-rhribbon-chip gel-rim-green' },
            { open: '!!<]TU#', close: '#', className: 'gel-rhribbon-chip gel-rim-turquoise' },
            { open: '!!<]T#', close: '#', className: 'gel-rhribbon-chip gel-rim-teal' },
            { open: '!!<]C#', close: '#', className: 'gel-rhribbon-chip gel-rim-cyan' },
            { open: '!!<]B#', close: '#', className: 'gel-rhribbon-chip gel-rim-blue' },
            { open: '!!<]PR#', close: '#', className: 'gel-rhribbon-chip gel-rim-purple' },
            { open: '!!<]PK#', close: '#', className: 'gel-rhribbon-chip gel-rim-pink' },
            { open: '!!<]W#', close: '#', className: 'gel-rhribbon-chip gel-rim-white' },
            { open: '!!<]FG#', close: '#', className: 'gel-rhribbon-chip gel-rim-fog' },
            { open: '!!<]SL#', close: '#', className: 'gel-rhribbon-chip gel-rim-slate' },
            { open: '!!<]BK#', close: '#', className: 'gel-rhribbon-chip gel-rim-black' },
            { open: '!!>]R#', close: '#', className: 'gel-rhburst-chip gel-rim-red' },
            { open: '!!>]O#', close: '#', className: 'gel-rhburst-chip gel-rim-orange' },
            { open: '!!>]GL#', close: '#', className: 'gel-rhburst-chip gel-rim-gold' },
            { open: '!!>]Y#', close: '#', className: 'gel-rhburst-chip gel-rim-yellow' },
            { open: '!!>]L#', close: '#', className: 'gel-rhburst-chip gel-rim-lime' },
            { open: '!!>]G#', close: '#', className: 'gel-rhburst-chip gel-rim-green' },
            { open: '!!>]TU#', close: '#', className: 'gel-rhburst-chip gel-rim-turquoise' },
            { open: '!!>]T#', close: '#', className: 'gel-rhburst-chip gel-rim-teal' },
            { open: '!!>]C#', close: '#', className: 'gel-rhburst-chip gel-rim-cyan' },
            { open: '!!>]B#', close: '#', className: 'gel-rhburst-chip gel-rim-blue' },
            { open: '!!>]PR#', close: '#', className: 'gel-rhburst-chip gel-rim-purple' },
            { open: '!!>]PK#', close: '#', className: 'gel-rhburst-chip gel-rim-pink' },
            { open: '!!>]W#', close: '#', className: 'gel-rhburst-chip gel-rim-white' },
            { open: '!!>]FG#', close: '#', className: 'gel-rhburst-chip gel-rim-fog' },
            { open: '!!>]SL#', close: '#', className: 'gel-rhburst-chip gel-rim-slate' },
            { open: '!!>]BK#', close: '#', className: 'gel-rhburst-chip gel-rim-black' },
            { open: '!!|]R#', close: '#', className: 'gel-rhfoil-chip gel-rim-red' },
            { open: '!!|]O#', close: '#', className: 'gel-rhfoil-chip gel-rim-orange' },
            { open: '!!|]GL#', close: '#', className: 'gel-rhfoil-chip gel-rim-gold' },
            { open: '!!|]Y#', close: '#', className: 'gel-rhfoil-chip gel-rim-yellow' },
            { open: '!!|]L#', close: '#', className: 'gel-rhfoil-chip gel-rim-lime' },
            { open: '!!|]G#', close: '#', className: 'gel-rhfoil-chip gel-rim-green' },
            { open: '!!|]TU#', close: '#', className: 'gel-rhfoil-chip gel-rim-turquoise' },
            { open: '!!|]T#', close: '#', className: 'gel-rhfoil-chip gel-rim-teal' },
            { open: '!!|]C#', close: '#', className: 'gel-rhfoil-chip gel-rim-cyan' },
            { open: '!!|]B#', close: '#', className: 'gel-rhfoil-chip gel-rim-blue' },
            { open: '!!|]PR#', close: '#', className: 'gel-rhfoil-chip gel-rim-purple' },
            { open: '!!|]PK#', close: '#', className: 'gel-rhfoil-chip gel-rim-pink' },
            { open: '!!|]W#', close: '#', className: 'gel-rhfoil-chip gel-rim-white' },
            { open: '!!|]FG#', close: '#', className: 'gel-rhfoil-chip gel-rim-fog' },
            { open: '!!|]SL#', close: '#', className: 'gel-rhfoil-chip gel-rim-slate' },
            { open: '!!|]BK#', close: '#', className: 'gel-rhfoil-chip gel-rim-black' },
            { open: '!!_]R#', close: '#', className: 'gel-rhstamp-chip gel-rim-red' },
            { open: '!!_]O#', close: '#', className: 'gel-rhstamp-chip gel-rim-orange' },
            { open: '!!_]GL#', close: '#', className: 'gel-rhstamp-chip gel-rim-gold' },
            { open: '!!_]Y#', close: '#', className: 'gel-rhstamp-chip gel-rim-yellow' },
            { open: '!!_]L#', close: '#', className: 'gel-rhstamp-chip gel-rim-lime' },
            { open: '!!_]G#', close: '#', className: 'gel-rhstamp-chip gel-rim-green' },
            { open: '!!_]TU#', close: '#', className: 'gel-rhstamp-chip gel-rim-turquoise' },
            { open: '!!_]T#', close: '#', className: 'gel-rhstamp-chip gel-rim-teal' },
            { open: '!!_]C#', close: '#', className: 'gel-rhstamp-chip gel-rim-cyan' },
            { open: '!!_]B#', close: '#', className: 'gel-rhstamp-chip gel-rim-blue' },
            { open: '!!_]PR#', close: '#', className: 'gel-rhstamp-chip gel-rim-purple' },
            { open: '!!_]PK#', close: '#', className: 'gel-rhstamp-chip gel-rim-pink' },
            { open: '!!_]W#', close: '#', className: 'gel-rhstamp-chip gel-rim-white' },
            { open: '!!_]FG#', close: '#', className: 'gel-rhstamp-chip gel-rim-fog' },
            { open: '!!_]SL#', close: '#', className: 'gel-rhstamp-chip gel-rim-slate' },
            { open: '!!_]BK#', close: '#', className: 'gel-rhstamp-chip gel-rim-black' },
            { open: '!!,]R#', close: '#', className: 'gel-rhlens-chip gel-rim-red' },
            { open: '!!,]O#', close: '#', className: 'gel-rhlens-chip gel-rim-orange' },
            { open: '!!,]GL#', close: '#', className: 'gel-rhlens-chip gel-rim-gold' },
            { open: '!!,]Y#', close: '#', className: 'gel-rhlens-chip gel-rim-yellow' },
            { open: '!!,]L#', close: '#', className: 'gel-rhlens-chip gel-rim-lime' },
            { open: '!!,]G#', close: '#', className: 'gel-rhlens-chip gel-rim-green' },
            { open: '!!,]TU#', close: '#', className: 'gel-rhlens-chip gel-rim-turquoise' },
            { open: '!!,]T#', close: '#', className: 'gel-rhlens-chip gel-rim-teal' },
            { open: '!!,]C#', close: '#', className: 'gel-rhlens-chip gel-rim-cyan' },
            { open: '!!,]B#', close: '#', className: 'gel-rhlens-chip gel-rim-blue' },
            { open: '!!,]PR#', close: '#', className: 'gel-rhlens-chip gel-rim-purple' },
            { open: '!!,]PK#', close: '#', className: 'gel-rhlens-chip gel-rim-pink' },
            { open: '!!,]W#', close: '#', className: 'gel-rhlens-chip gel-rim-white' },
            { open: '!!,]FG#', close: '#', className: 'gel-rhlens-chip gel-rim-fog' },
            { open: '!!,]SL#', close: '#', className: 'gel-rhlens-chip gel-rim-slate' },
            { open: '!!,]BK#', close: '#', className: 'gel-rhlens-chip gel-rim-black' },
            { open: '!!!R#', close: '#', className: 'gel-rimbadge-chip gel-rim-red' },
            { open: '!!!O#', close: '#', className: 'gel-rimbadge-chip gel-rim-orange' },
            { open: '!!!GL#', close: '#', className: 'gel-rimbadge-chip gel-rim-gold' },
            { open: '!!!Y#', close: '#', className: 'gel-rimbadge-chip gel-rim-yellow' },
            { open: '!!!L#', close: '#', className: 'gel-rimbadge-chip gel-rim-lime' },
            { open: '!!!G#', close: '#', className: 'gel-rimbadge-chip gel-rim-green' },
            { open: '!!!TU#', close: '#', className: 'gel-rimbadge-chip gel-rim-turquoise' },
            { open: '!!!T#', close: '#', className: 'gel-rimbadge-chip gel-rim-teal' },
            { open: '!!!C#', close: '#', className: 'gel-rimbadge-chip gel-rim-cyan' },
            { open: '!!!B#', close: '#', className: 'gel-rimbadge-chip gel-rim-blue' },
            { open: '!!!PR#', close: '#', className: 'gel-rimbadge-chip gel-rim-purple' },
            { open: '!!!PK#', close: '#', className: 'gel-rimbadge-chip gel-rim-pink' },
            { open: '!!!SL#', close: '#', className: 'gel-rimbadge-chip gel-rim-slate' },
            { open: '!!!W#', close: '#', className: 'gel-rimbadge-chip gel-rim-white' },
            { open: '!!!FG#', close: '#', className: 'gel-rimbadge-chip gel-rim-fog' },
            { open: '!!!BK#', close: '#', className: 'gel-rimbadge-chip gel-rim-black' },
            { open: '==R^', close: '==', className: 'gel-tape-chip cx-red' },
            { open: '==O^', close: '==', className: 'gel-tape-chip cx-orange' },
            { open: '==GL^', close: '==', className: 'gel-tape-chip cx-gold' },
            { open: '==Y^', close: '==', className: 'gel-tape-chip cx-yellow' },
            { open: '==L^', close: '==', className: 'gel-tape-chip cx-lime' },
            { open: '==G^', close: '==', className: 'gel-tape-chip cx-green' },
            { open: '==TU^', close: '==', className: 'gel-tape-chip cx-turquoise' },
            { open: '==T^', close: '==', className: 'gel-tape-chip cx-teal' },
            { open: '==C^', close: '==', className: 'gel-tape-chip cx-cyan' },
            { open: '==B^', close: '==', className: 'gel-tape-chip cx-blue' },
            { open: '==PR^', close: '==', className: 'gel-tape-chip cx-purple' },
            { open: '==PK^', close: '==', className: 'gel-tape-chip cx-pink' },
            { open: '==SL^', close: '==', className: 'gel-tape-chip cx-slate' },
            { open: '==W^', close: '==', className: 'gel-tape-chip cx-white' },
            { open: '==FG^', close: '==', className: 'gel-tape-chip cx-fog' },
            { open: '==BK^', close: '==', className: 'gel-tape-chip cx-black' },
            { open: '~~R~', close: '~~', className: 'gel-wax-chip cx-red' },
            { open: '~~O~', close: '~~', className: 'gel-wax-chip cx-orange' },
            { open: '~~GL~', close: '~~', className: 'gel-wax-chip cx-gold' },
            { open: '~~Y~', close: '~~', className: 'gel-wax-chip cx-yellow' },
            { open: '~~L~', close: '~~', className: 'gel-wax-chip cx-lime' },
            { open: '~~G~', close: '~~', className: 'gel-wax-chip cx-green' },
            { open: '~~TU~', close: '~~', className: 'gel-wax-chip cx-turquoise' },
            { open: '~~T~', close: '~~', className: 'gel-wax-chip cx-teal' },
            { open: '~~C~', close: '~~', className: 'gel-wax-chip cx-cyan' },
            { open: '~~B~', close: '~~', className: 'gel-wax-chip cx-blue' },
            { open: '~~PR~', close: '~~', className: 'gel-wax-chip cx-purple' },
            { open: '~~PK~', close: '~~', className: 'gel-wax-chip cx-pink' },
            { open: '~~SL~', close: '~~', className: 'gel-wax-chip cx-slate' },
            { open: '~~W~', close: '~~', className: 'gel-wax-chip cx-white' },
            { open: '~~FG~', close: '~~', className: 'gel-wax-chip cx-fog' },
            { open: '~~BK~', close: '~~', className: 'gel-wax-chip cx-black' },
            { open: '~~R=', close: '~~', className: 'gel-pixel-chip cx-red' },
            { open: '~~O=', close: '~~', className: 'gel-pixel-chip cx-orange' },
            { open: '~~GL=', close: '~~', className: 'gel-pixel-chip cx-gold' },
            { open: '~~Y=', close: '~~', className: 'gel-pixel-chip cx-yellow' },
            { open: '~~L=', close: '~~', className: 'gel-pixel-chip cx-lime' },
            { open: '~~G=', close: '~~', className: 'gel-pixel-chip cx-green' },
            { open: '~~TU=', close: '~~', className: 'gel-pixel-chip cx-turquoise' },
            { open: '~~T=', close: '~~', className: 'gel-pixel-chip cx-teal' },
            { open: '~~C=', close: '~~', className: 'gel-pixel-chip cx-cyan' },
            { open: '~~B=', close: '~~', className: 'gel-pixel-chip cx-blue' },
            { open: '~~PR=', close: '~~', className: 'gel-pixel-chip cx-purple' },
            { open: '~~PK=', close: '~~', className: 'gel-pixel-chip cx-pink' },
            { open: '~~SL=', close: '~~', className: 'gel-pixel-chip cx-slate' },
            { open: '~~W=', close: '~~', className: 'gel-pixel-chip cx-white' },
            { open: '~~FG=', close: '~~', className: 'gel-pixel-chip cx-fog' },
            { open: '~~BK=', close: '~~', className: 'gel-pixel-chip cx-black' },
            { open: '~~R.', close: '~~', className: 'gel-candy-chip cx-red' },
            { open: '~~O.', close: '~~', className: 'gel-candy-chip cx-orange' },
            { open: '~~GL.', close: '~~', className: 'gel-candy-chip cx-gold' },
            { open: '~~Y.', close: '~~', className: 'gel-candy-chip cx-yellow' },
            { open: '~~L.', close: '~~', className: 'gel-candy-chip cx-lime' },
            { open: '~~G.', close: '~~', className: 'gel-candy-chip cx-green' },
            { open: '~~TU.', close: '~~', className: 'gel-candy-chip cx-turquoise' },
            { open: '~~T.', close: '~~', className: 'gel-candy-chip cx-teal' },
            { open: '~~C.', close: '~~', className: 'gel-candy-chip cx-cyan' },
            { open: '~~B.', close: '~~', className: 'gel-candy-chip cx-blue' },
            { open: '~~PR.', close: '~~', className: 'gel-candy-chip cx-purple' },
            { open: '~~PK.', close: '~~', className: 'gel-candy-chip cx-pink' },
            { open: '~~SL.', close: '~~', className: 'gel-candy-chip cx-slate' },
            { open: '~~W.', close: '~~', className: 'gel-candy-chip cx-white' },
            { open: '~~FG.', close: '~~', className: 'gel-candy-chip cx-fog' },
            { open: '~~BK.', close: '~~', className: 'gel-candy-chip cx-black' },
            { open: '==R=', close: '==', className: 'gel-tube-chip cx-red' },
            { open: '==O=', close: '==', className: 'gel-tube-chip cx-orange' },
            { open: '==GL=', close: '==', className: 'gel-tube-chip cx-gold' },
            { open: '==Y=', close: '==', className: 'gel-tube-chip cx-yellow' },
            { open: '==L=', close: '==', className: 'gel-tube-chip cx-lime' },
            { open: '==G=', close: '==', className: 'gel-tube-chip cx-green' },
            { open: '==TU=', close: '==', className: 'gel-tube-chip cx-turquoise' },
            { open: '==T=', close: '==', className: 'gel-tube-chip cx-teal' },
            { open: '==C=', close: '==', className: 'gel-tube-chip cx-cyan' },
            { open: '==B=', close: '==', className: 'gel-tube-chip cx-blue' },
            { open: '==PR=', close: '==', className: 'gel-tube-chip cx-purple' },
            { open: '==PK=', close: '==', className: 'gel-tube-chip cx-pink' },
            { open: '==SL=', close: '==', className: 'gel-tube-chip cx-slate' },
            { open: '==W=', close: '==', className: 'gel-tube-chip cx-white' },
            { open: '==FG=', close: '==', className: 'gel-tube-chip cx-fog' },
            { open: '==BK=', close: '==', className: 'gel-tube-chip cx-black' },
            { open: '==R~', close: '==', className: 'gel-marquee-chip cx-red' },
            { open: '==O~', close: '==', className: 'gel-marquee-chip cx-orange' },
            { open: '==GL~', close: '==', className: 'gel-marquee-chip cx-gold' },
            { open: '==Y~', close: '==', className: 'gel-marquee-chip cx-yellow' },
            { open: '==L~', close: '==', className: 'gel-marquee-chip cx-lime' },
            { open: '==G~', close: '==', className: 'gel-marquee-chip cx-green' },
            { open: '==TU~', close: '==', className: 'gel-marquee-chip cx-turquoise' },
            { open: '==T~', close: '==', className: 'gel-marquee-chip cx-teal' },
            { open: '==C~', close: '==', className: 'gel-marquee-chip cx-cyan' },
            { open: '==B~', close: '==', className: 'gel-marquee-chip cx-blue' },
            { open: '==PR~', close: '==', className: 'gel-marquee-chip cx-purple' },
            { open: '==PK~', close: '==', className: 'gel-marquee-chip cx-pink' },
            { open: '==SL~', close: '==', className: 'gel-marquee-chip cx-slate' },
            { open: '==W~', close: '==', className: 'gel-marquee-chip cx-white' },
            { open: '==FG~', close: '==', className: 'gel-marquee-chip cx-fog' },
            { open: '==BK~', close: '==', className: 'gel-marquee-chip cx-black' },
            { open: '==R.', close: '==', className: 'gel-crystal-chip cx-red' },
            { open: '==O.', close: '==', className: 'gel-crystal-chip cx-orange' },
            { open: '==GL.', close: '==', className: 'gel-crystal-chip cx-gold' },
            { open: '==Y.', close: '==', className: 'gel-crystal-chip cx-yellow' },
            { open: '==L.', close: '==', className: 'gel-crystal-chip cx-lime' },
            { open: '==G.', close: '==', className: 'gel-crystal-chip cx-green' },
            { open: '==TU.', close: '==', className: 'gel-crystal-chip cx-turquoise' },
            { open: '==T.', close: '==', className: 'gel-crystal-chip cx-teal' },
            { open: '==C.', close: '==', className: 'gel-crystal-chip cx-cyan' },
            { open: '==B.', close: '==', className: 'gel-crystal-chip cx-blue' },
            { open: '==PR.', close: '==', className: 'gel-crystal-chip cx-purple' },
            { open: '==PK.', close: '==', className: 'gel-crystal-chip cx-pink' },
            { open: '==SL.', close: '==', className: 'gel-crystal-chip cx-slate' },
            { open: '==W.', close: '==', className: 'gel-crystal-chip cx-white' },
            { open: '==FG.', close: '==', className: 'gel-crystal-chip cx-fog' },
            { open: '==BK.', close: '==', className: 'gel-crystal-chip cx-black' },
            { open: '//R/', close: '//', className: 'gel-washi-chip cx-red' },
            { open: '//O/', close: '//', className: 'gel-washi-chip cx-orange' },
            { open: '//GL/', close: '//', className: 'gel-washi-chip cx-gold' },
            { open: '//Y/', close: '//', className: 'gel-washi-chip cx-yellow' },
            { open: '//L/', close: '//', className: 'gel-washi-chip cx-lime' },
            { open: '//G/', close: '//', className: 'gel-washi-chip cx-green' },
            { open: '//TU/', close: '//', className: 'gel-washi-chip cx-turquoise' },
            { open: '//T/', close: '//', className: 'gel-washi-chip cx-teal' },
            { open: '//C/', close: '//', className: 'gel-washi-chip cx-cyan' },
            { open: '//B/', close: '//', className: 'gel-washi-chip cx-blue' },
            { open: '//PR/', close: '//', className: 'gel-washi-chip cx-purple' },
            { open: '//PK/', close: '//', className: 'gel-washi-chip cx-pink' },
            { open: '//SL/', close: '//', className: 'gel-washi-chip cx-slate' },
            { open: '//W/', close: '//', className: 'gel-washi-chip cx-white' },
            { open: '//FG/', close: '//', className: 'gel-washi-chip cx-fog' },
            { open: '//BK/', close: '//', className: 'gel-washi-chip cx-black' },
            { open: '//R~', close: '//', className: 'gel-sticker-chip cx-red' },
            { open: '//O~', close: '//', className: 'gel-sticker-chip cx-orange' },
            { open: '//GL~', close: '//', className: 'gel-sticker-chip cx-gold' },
            { open: '//Y~', close: '//', className: 'gel-sticker-chip cx-yellow' },
            { open: '//L~', close: '//', className: 'gel-sticker-chip cx-lime' },
            { open: '//G~', close: '//', className: 'gel-sticker-chip cx-green' },
            { open: '//TU~', close: '//', className: 'gel-sticker-chip cx-turquoise' },
            { open: '//T~', close: '//', className: 'gel-sticker-chip cx-teal' },
            { open: '//C~', close: '//', className: 'gel-sticker-chip cx-cyan' },
            { open: '//B~', close: '//', className: 'gel-sticker-chip cx-blue' },
            { open: '//PR~', close: '//', className: 'gel-sticker-chip cx-purple' },
            { open: '//PK~', close: '//', className: 'gel-sticker-chip cx-pink' },
            { open: '//SL~', close: '//', className: 'gel-sticker-chip cx-slate' },
            { open: '//W~', close: '//', className: 'gel-sticker-chip cx-white' },
            { open: '//FG~', close: '//', className: 'gel-sticker-chip cx-fog' },
            { open: '//BK~', close: '//', className: 'gel-sticker-chip cx-black' },
            { open: '//R.', close: '//', className: 'gel-foil-chip cx-red' },
            { open: '//O.', close: '//', className: 'gel-foil-chip cx-orange' },
            { open: '//GL.', close: '//', className: 'gel-foil-chip cx-gold' },
            { open: '//Y.', close: '//', className: 'gel-foil-chip cx-yellow' },
            { open: '//L.', close: '//', className: 'gel-foil-chip cx-lime' },
            { open: '//G.', close: '//', className: 'gel-foil-chip cx-green' },
            { open: '//TU.', close: '//', className: 'gel-foil-chip cx-turquoise' },
            { open: '//T.', close: '//', className: 'gel-foil-chip cx-teal' },
            { open: '//C.', close: '//', className: 'gel-foil-chip cx-cyan' },
            { open: '//B.', close: '//', className: 'gel-foil-chip cx-blue' },
            { open: '//PR.', close: '//', className: 'gel-foil-chip cx-purple' },
            { open: '//PK.', close: '//', className: 'gel-foil-chip cx-pink' },
            { open: '//SL.', close: '//', className: 'gel-foil-chip cx-slate' },
            { open: '//W.', close: '//', className: 'gel-foil-chip cx-white' },
            { open: '//FG.', close: '//', className: 'gel-foil-chip cx-fog' },
            { open: '//BK.', close: '//', className: 'gel-foil-chip cx-black' },
            { open: '((R(', close: '))', className: 'gel-blueprint-chip cx-red' },
            { open: '((O(', close: '))', className: 'gel-blueprint-chip cx-orange' },
            { open: '((GL(', close: '))', className: 'gel-blueprint-chip cx-gold' },
            { open: '((Y(', close: '))', className: 'gel-blueprint-chip cx-yellow' },
            { open: '((L(', close: '))', className: 'gel-blueprint-chip cx-lime' },
            { open: '((G(', close: '))', className: 'gel-blueprint-chip cx-green' },
            { open: '((TU(', close: '))', className: 'gel-blueprint-chip cx-turquoise' },
            { open: '((T(', close: '))', className: 'gel-blueprint-chip cx-teal' },
            { open: '((C(', close: '))', className: 'gel-blueprint-chip cx-cyan' },
            { open: '((B(', close: '))', className: 'gel-blueprint-chip cx-blue' },
            { open: '((PR(', close: '))', className: 'gel-blueprint-chip cx-purple' },
            { open: '((PK(', close: '))', className: 'gel-blueprint-chip cx-pink' },
            { open: '((SL(', close: '))', className: 'gel-blueprint-chip cx-slate' },
            { open: '((W(', close: '))', className: 'gel-blueprint-chip cx-white' },
            { open: '((FG(', close: '))', className: 'gel-blueprint-chip cx-fog' },
            { open: '((BK(', close: '))', className: 'gel-blueprint-chip cx-black' },
            { open: '((R=', close: '))', className: 'gel-pebble-chip cx-red' },
            { open: '((O=', close: '))', className: 'gel-pebble-chip cx-orange' },
            { open: '((GL=', close: '))', className: 'gel-pebble-chip cx-gold' },
            { open: '((Y=', close: '))', className: 'gel-pebble-chip cx-yellow' },
            { open: '((L=', close: '))', className: 'gel-pebble-chip cx-lime' },
            { open: '((G=', close: '))', className: 'gel-pebble-chip cx-green' },
            { open: '((TU=', close: '))', className: 'gel-pebble-chip cx-turquoise' },
            { open: '((T=', close: '))', className: 'gel-pebble-chip cx-teal' },
            { open: '((C=', close: '))', className: 'gel-pebble-chip cx-cyan' },
            { open: '((B=', close: '))', className: 'gel-pebble-chip cx-blue' },
            { open: '((PR=', close: '))', className: 'gel-pebble-chip cx-purple' },
            { open: '((PK=', close: '))', className: 'gel-pebble-chip cx-pink' },
            { open: '((SL=', close: '))', className: 'gel-pebble-chip cx-slate' },
            { open: '((W=', close: '))', className: 'gel-pebble-chip cx-white' },
            { open: '((FG=', close: '))', className: 'gel-pebble-chip cx-fog' },
            { open: '((BK=', close: '))', className: 'gel-pebble-chip cx-black' },
            { open: '((R.', close: '))', className: 'gel-stub-chip cx-red' },
            { open: '((O.', close: '))', className: 'gel-stub-chip cx-orange' },
            { open: '((GL.', close: '))', className: 'gel-stub-chip cx-gold' },
            { open: '((Y.', close: '))', className: 'gel-stub-chip cx-yellow' },
            { open: '((L.', close: '))', className: 'gel-stub-chip cx-lime' },
            { open: '((G.', close: '))', className: 'gel-stub-chip cx-green' },
            { open: '((TU.', close: '))', className: 'gel-stub-chip cx-turquoise' },
            { open: '((T.', close: '))', className: 'gel-stub-chip cx-teal' },
            { open: '((C.', close: '))', className: 'gel-stub-chip cx-cyan' },
            { open: '((B.', close: '))', className: 'gel-stub-chip cx-blue' },
            { open: '((PR.', close: '))', className: 'gel-stub-chip cx-purple' },
            { open: '((PK.', close: '))', className: 'gel-stub-chip cx-pink' },
            { open: '((SL.', close: '))', className: 'gel-stub-chip cx-slate' },
            { open: '((W.', close: '))', className: 'gel-stub-chip cx-white' },
            { open: '((FG.', close: '))', className: 'gel-stub-chip cx-fog' },
            { open: '((BK.', close: '))', className: 'gel-stub-chip cx-black' },
            { open: '++R=', close: '++', className: 'gel-aeroglass-chip gel-aero-red' },
            { open: '++O=', close: '++', className: 'gel-aeroglass-chip gel-aero-orange' },
            { open: '++GL=', close: '++', className: 'gel-aeroglass-chip gel-aero-gold' },
            { open: '++Y=', close: '++', className: 'gel-aeroglass-chip gel-aero-yellow' },
            { open: '++L=', close: '++', className: 'gel-aeroglass-chip gel-aero-lime' },
            { open: '++G=', close: '++', className: 'gel-aeroglass-chip gel-aero-green' },
            { open: '++TU=', close: '++', className: 'gel-aeroglass-chip gel-aero-turquoise' },
            { open: '++T=', close: '++', className: 'gel-aeroglass-chip gel-aero-teal' },
            { open: '++C=', close: '++', className: 'gel-aeroglass-chip gel-aero-cyan' },
            { open: '++B=', close: '++', className: 'gel-aeroglass-chip gel-aero-blue' },
            { open: '++PR=', close: '++', className: 'gel-aeroglass-chip gel-aero-purple' },
            { open: '++PK=', close: '++', className: 'gel-aeroglass-chip gel-aero-pink' },
            { open: '++SL=', close: '++', className: 'gel-aeroglass-chip gel-aero-slate' },
            { open: '++W=', close: '++', className: 'gel-aeroglass-chip gel-aero-white' },
            { open: '++FG=', close: '++', className: 'gel-aeroglass-chip gel-aero-fog' },
            { open: '++BK=', close: '++', className: 'gel-aeroglass-chip gel-aero-black' },
            { open: '++R*', close: '++', className: 'gel-aeroorb-chip gel-aero-red' },
            { open: '++O*', close: '++', className: 'gel-aeroorb-chip gel-aero-orange' },
            { open: '++GL*', close: '++', className: 'gel-aeroorb-chip gel-aero-gold' },
            { open: '++Y*', close: '++', className: 'gel-aeroorb-chip gel-aero-yellow' },
            { open: '++L*', close: '++', className: 'gel-aeroorb-chip gel-aero-lime' },
            { open: '++G*', close: '++', className: 'gel-aeroorb-chip gel-aero-green' },
            { open: '++TU*', close: '++', className: 'gel-aeroorb-chip gel-aero-turquoise' },
            { open: '++T*', close: '++', className: 'gel-aeroorb-chip gel-aero-teal' },
            { open: '++C*', close: '++', className: 'gel-aeroorb-chip gel-aero-cyan' },
            { open: '++B*', close: '++', className: 'gel-aeroorb-chip gel-aero-blue' },
            { open: '++PR*', close: '++', className: 'gel-aeroorb-chip gel-aero-purple' },
            { open: '++PK*', close: '++', className: 'gel-aeroorb-chip gel-aero-pink' },
            { open: '++SL*', close: '++', className: 'gel-aeroorb-chip gel-aero-slate' },
            { open: '++W*', close: '++', className: 'gel-aeroorb-chip gel-aero-white' },
            { open: '++FG*', close: '++', className: 'gel-aeroorb-chip gel-aero-fog' },
            { open: '++BK*', close: '++', className: 'gel-aeroorb-chip gel-aero-black' },
            { open: '++R^', close: '++', className: 'gel-aeroglow-chip gel-aero-red' },
            { open: '++O^', close: '++', className: 'gel-aeroglow-chip gel-aero-orange' },
            { open: '++GL^', close: '++', className: 'gel-aeroglow-chip gel-aero-gold' },
            { open: '++Y^', close: '++', className: 'gel-aeroglow-chip gel-aero-yellow' },
            { open: '++L^', close: '++', className: 'gel-aeroglow-chip gel-aero-lime' },
            { open: '++G^', close: '++', className: 'gel-aeroglow-chip gel-aero-green' },
            { open: '++TU^', close: '++', className: 'gel-aeroglow-chip gel-aero-turquoise' },
            { open: '++T^', close: '++', className: 'gel-aeroglow-chip gel-aero-teal' },
            { open: '++C^', close: '++', className: 'gel-aeroglow-chip gel-aero-cyan' },
            { open: '++B^', close: '++', className: 'gel-aeroglow-chip gel-aero-blue' },
            { open: '++PR^', close: '++', className: 'gel-aeroglow-chip gel-aero-purple' },
            { open: '++PK^', close: '++', className: 'gel-aeroglow-chip gel-aero-pink' },
            { open: '++SL^', close: '++', className: 'gel-aeroglow-chip gel-aero-slate' },
            { open: '++W^', close: '++', className: 'gel-aeroglow-chip gel-aero-white' },
            { open: '++FG^', close: '++', className: 'gel-aeroglow-chip gel-aero-fog' },
            { open: '++BK^', close: '++', className: 'gel-aeroglow-chip gel-aero-black' },
            { open: ';;R;', close: ';;', className: 'gel-logo-chip gel-logo-red' },
            { open: ';;O;', close: ';;', className: 'gel-logo-chip gel-logo-orange' },
            { open: ';;GL;', close: ';;', className: 'gel-logo-chip gel-logo-gold' },
            { open: ';;Y;', close: ';;', className: 'gel-logo-chip gel-logo-yellow' },
            { open: ';;L;', close: ';;', className: 'gel-logo-chip gel-logo-lime' },
            { open: ';;G;', close: ';;', className: 'gel-logo-chip gel-logo-green' },
            { open: ';;TU;', close: ';;', className: 'gel-logo-chip gel-logo-turquoise' },
            { open: ';;T;', close: ';;', className: 'gel-logo-chip gel-logo-teal' },
            { open: ';;C;', close: ';;', className: 'gel-logo-chip gel-logo-cyan' },
            { open: ';;B;', close: ';;', className: 'gel-logo-chip gel-logo-blue' },
            { open: ';;PR;', close: ';;', className: 'gel-logo-chip gel-logo-purple' },
            { open: ';;PK;', close: ';;', className: 'gel-logo-chip gel-logo-pink' },
            { open: ';;SL;', close: ';;', className: 'gel-logo-chip gel-logo-slate' },
            { open: ';;W;', close: ';;', className: 'gel-logo-chip gel-logo-white' },
            { open: ';;FG;', close: ';;', className: 'gel-logo-chip gel-logo-fog' },
            { open: ';;BK;', close: ';;', className: 'gel-logo-chip gel-logo-black' },
            { open: ';;R:', close: ';;', className: 'gel-logoglass-chip gel-logo-red' },
            { open: ';;O:', close: ';;', className: 'gel-logoglass-chip gel-logo-orange' },
            { open: ';;GL:', close: ';;', className: 'gel-logoglass-chip gel-logo-gold' },
            { open: ';;Y:', close: ';;', className: 'gel-logoglass-chip gel-logo-yellow' },
            { open: ';;L:', close: ';;', className: 'gel-logoglass-chip gel-logo-lime' },
            { open: ';;G:', close: ';;', className: 'gel-logoglass-chip gel-logo-green' },
            { open: ';;TU:', close: ';;', className: 'gel-logoglass-chip gel-logo-turquoise' },
            { open: ';;T:', close: ';;', className: 'gel-logoglass-chip gel-logo-teal' },
            { open: ';;C:', close: ';;', className: 'gel-logoglass-chip gel-logo-cyan' },
            { open: ';;B:', close: ';;', className: 'gel-logoglass-chip gel-logo-blue' },
            { open: ';;PR:', close: ';;', className: 'gel-logoglass-chip gel-logo-purple' },
            { open: ';;PK:', close: ';;', className: 'gel-logoglass-chip gel-logo-pink' },
            { open: ';;SL:', close: ';;', className: 'gel-logoglass-chip gel-logo-slate' },
            { open: ';;W:', close: ';;', className: 'gel-logoglass-chip gel-logo-white' },
            { open: ';;FG:', close: ';;', className: 'gel-logoglass-chip gel-logo-fog' },
            { open: ';;BK:', close: ';;', className: 'gel-logoglass-chip gel-logo-black' },
            { open: ';;R~', close: ';;', className: 'gel-logoribbon-chip gel-logo-red' },
            { open: ';;O~', close: ';;', className: 'gel-logoribbon-chip gel-logo-orange' },
            { open: ';;GL~', close: ';;', className: 'gel-logoribbon-chip gel-logo-gold' },
            { open: ';;Y~', close: ';;', className: 'gel-logoribbon-chip gel-logo-yellow' },
            { open: ';;L~', close: ';;', className: 'gel-logoribbon-chip gel-logo-lime' },
            { open: ';;G~', close: ';;', className: 'gel-logoribbon-chip gel-logo-green' },
            { open: ';;TU~', close: ';;', className: 'gel-logoribbon-chip gel-logo-turquoise' },
            { open: ';;T~', close: ';;', className: 'gel-logoribbon-chip gel-logo-teal' },
            { open: ';;C~', close: ';;', className: 'gel-logoribbon-chip gel-logo-cyan' },
            { open: ';;B~', close: ';;', className: 'gel-logoribbon-chip gel-logo-blue' },
            { open: ';;PR~', close: ';;', className: 'gel-logoribbon-chip gel-logo-purple' },
            { open: ';;PK~', close: ';;', className: 'gel-logoribbon-chip gel-logo-pink' },
            { open: ';;SL~', close: ';;', className: 'gel-logoribbon-chip gel-logo-slate' },
            { open: ';;W~', close: ';;', className: 'gel-logoribbon-chip gel-logo-white' },
            { open: ';;FG~', close: ';;', className: 'gel-logoribbon-chip gel-logo-fog' },
            { open: ';;BK~', close: ';;', className: 'gel-logoribbon-chip gel-logo-black' },
            // Gel Speech: ^^R^text^^ (a speech-bubble Bubble Chip cousin, same 16 colors!)
            { open: '^^R^', close: '^^', className: 'gel-speech-chip gel-speech-red' },
            { open: '^^O^', close: '^^', className: 'gel-speech-chip gel-speech-orange' },
            { open: '^^GL^', close: '^^', className: 'gel-speech-chip gel-speech-gold' },
            { open: '^^Y^', close: '^^', className: 'gel-speech-chip gel-speech-yellow' },
            { open: '^^L^', close: '^^', className: 'gel-speech-chip gel-speech-lime' },
            { open: '^^G^', close: '^^', className: 'gel-speech-chip gel-speech-green' },
            { open: '^^TU^', close: '^^', className: 'gel-speech-chip gel-speech-turquoise' },
            { open: '^^T^', close: '^^', className: 'gel-speech-chip gel-speech-teal' },
            { open: '^^C^', close: '^^', className: 'gel-speech-chip gel-speech-cyan' },
            { open: '^^B^', close: '^^', className: 'gel-speech-chip gel-speech-blue' },
            { open: '^^PR^', close: '^^', className: 'gel-speech-chip gel-speech-purple' },
            { open: '^^PK^', close: '^^', className: 'gel-speech-chip gel-speech-pink' },
            { open: '^^W^', close: '^^', className: 'gel-speech-chip gel-speech-white' },
            { open: '^^FG^', close: '^^', className: 'gel-speech-chip gel-speech-fog' },
            { open: '^^SL^', close: '^^', className: 'gel-speech-chip gel-speech-slate' },
            { open: '^^BK^', close: '^^', className: 'gel-speech-chip gel-speech-black' },
            // Gel Beacon (the Gel Orb cousin) =+Y+=, and the Bubble Chip cousins !!R! Ticket, ??R? Arrow, ,,R, Dogear, __R_ Keycap (16 colors!)
            { open: '=+Y+=', close: '=+Y+=', className: 'gel-beacon-chip gel-beacon-y' },
            { open: '=+R+=', close: '=+R+=', className: 'gel-beacon-chip gel-beacon-r' },
            { open: '=+G+=', close: '=+G+=', className: 'gel-beacon-chip gel-beacon-g' },
            { open: '=+C+=', close: '=+C+=', className: 'gel-beacon-chip gel-beacon-c' },
            { open: '=+B+=', close: '=+B+=', className: 'gel-beacon-chip gel-beacon-b' },
            { open: '=+V+=', close: '=+V+=', className: 'gel-beacon-chip gel-beacon-v' },
            { open: '=+P+=', close: '=+P+=', className: 'gel-beacon-chip gel-beacon-p' },
            { open: '=+O+=', close: '=+O+=', className: 'gel-beacon-chip gel-beacon-o' },
            { open: '=+MG+=', close: '=+MG+=', className: 'gel-beacon-chip gel-beacon-mg' },
            { open: '=+LM+=', close: '=+LM+=', className: 'gel-beacon-chip gel-beacon-lm' },
            { open: '=+AQ+=', close: '=+AQ+=', className: 'gel-beacon-chip gel-beacon-aq' },
            { open: '=+SL+=', close: '=+SL+=', className: 'gel-beacon-chip gel-beacon-sl' },
            { open: '!!R!', close: '!!', className: 'gel-ticket-chip gel-ticket-red' },
            { open: '!!O!', close: '!!', className: 'gel-ticket-chip gel-ticket-orange' },
            { open: '!!GL!', close: '!!', className: 'gel-ticket-chip gel-ticket-gold' },
            { open: '!!Y!', close: '!!', className: 'gel-ticket-chip gel-ticket-yellow' },
            { open: '!!L!', close: '!!', className: 'gel-ticket-chip gel-ticket-lime' },
            { open: '!!G!', close: '!!', className: 'gel-ticket-chip gel-ticket-green' },
            { open: '!!TU!', close: '!!', className: 'gel-ticket-chip gel-ticket-turquoise' },
            { open: '!!T!', close: '!!', className: 'gel-ticket-chip gel-ticket-teal' },
            { open: '!!C!', close: '!!', className: 'gel-ticket-chip gel-ticket-cyan' },
            { open: '!!B!', close: '!!', className: 'gel-ticket-chip gel-ticket-blue' },
            { open: '!!PR!', close: '!!', className: 'gel-ticket-chip gel-ticket-purple' },
            { open: '!!PK!', close: '!!', className: 'gel-ticket-chip gel-ticket-pink' },
            { open: '!!W!', close: '!!', className: 'gel-ticket-chip gel-ticket-white' },
            { open: '!!FG!', close: '!!', className: 'gel-ticket-chip gel-ticket-fog' },
            { open: '!!SL!', close: '!!', className: 'gel-ticket-chip gel-ticket-slate' },
            { open: '!!BK!', close: '!!', className: 'gel-ticket-chip gel-ticket-black' },
            { open: '??R?', close: '??', className: 'gel-arrow-chip gel-arrow-red' },
            { open: '??O?', close: '??', className: 'gel-arrow-chip gel-arrow-orange' },
            { open: '??GL?', close: '??', className: 'gel-arrow-chip gel-arrow-gold' },
            { open: '??Y?', close: '??', className: 'gel-arrow-chip gel-arrow-yellow' },
            { open: '??L?', close: '??', className: 'gel-arrow-chip gel-arrow-lime' },
            { open: '??G?', close: '??', className: 'gel-arrow-chip gel-arrow-green' },
            { open: '??TU?', close: '??', className: 'gel-arrow-chip gel-arrow-turquoise' },
            { open: '??T?', close: '??', className: 'gel-arrow-chip gel-arrow-teal' },
            { open: '??C?', close: '??', className: 'gel-arrow-chip gel-arrow-cyan' },
            { open: '??B?', close: '??', className: 'gel-arrow-chip gel-arrow-blue' },
            { open: '??PR?', close: '??', className: 'gel-arrow-chip gel-arrow-purple' },
            { open: '??PK?', close: '??', className: 'gel-arrow-chip gel-arrow-pink' },
            { open: '??W?', close: '??', className: 'gel-arrow-chip gel-arrow-white' },
            { open: '??FG?', close: '??', className: 'gel-arrow-chip gel-arrow-fog' },
            { open: '??SL?', close: '??', className: 'gel-arrow-chip gel-arrow-slate' },
            { open: '??BK?', close: '??', className: 'gel-arrow-chip gel-arrow-black' },
            { open: ',,R,', close: ',,', className: 'gel-dogear-chip gel-dogear-red' },
            { open: ',,O,', close: ',,', className: 'gel-dogear-chip gel-dogear-orange' },
            { open: ',,GL,', close: ',,', className: 'gel-dogear-chip gel-dogear-gold' },
            { open: ',,Y,', close: ',,', className: 'gel-dogear-chip gel-dogear-yellow' },
            { open: ',,L,', close: ',,', className: 'gel-dogear-chip gel-dogear-lime' },
            { open: ',,G,', close: ',,', className: 'gel-dogear-chip gel-dogear-green' },
            { open: ',,TU,', close: ',,', className: 'gel-dogear-chip gel-dogear-turquoise' },
            { open: ',,T,', close: ',,', className: 'gel-dogear-chip gel-dogear-teal' },
            { open: ',,C,', close: ',,', className: 'gel-dogear-chip gel-dogear-cyan' },
            { open: ',,B,', close: ',,', className: 'gel-dogear-chip gel-dogear-blue' },
            { open: ',,PR,', close: ',,', className: 'gel-dogear-chip gel-dogear-purple' },
            { open: ',,PK,', close: ',,', className: 'gel-dogear-chip gel-dogear-pink' },
            { open: ',,W,', close: ',,', className: 'gel-dogear-chip gel-dogear-white' },
            { open: ',,FG,', close: ',,', className: 'gel-dogear-chip gel-dogear-fog' },
            { open: ',,SL,', close: ',,', className: 'gel-dogear-chip gel-dogear-slate' },
            { open: ',,BK,', close: ',,', className: 'gel-dogear-chip gel-dogear-black' },
            { open: '__R_', close: '__', className: 'gel-keycap-chip gel-keycap-red' },
            { open: '__O_', close: '__', className: 'gel-keycap-chip gel-keycap-orange' },
            { open: '__GL_', close: '__', className: 'gel-keycap-chip gel-keycap-gold' },
            { open: '__Y_', close: '__', className: 'gel-keycap-chip gel-keycap-yellow' },
            { open: '__L_', close: '__', className: 'gel-keycap-chip gel-keycap-lime' },
            { open: '__G_', close: '__', className: 'gel-keycap-chip gel-keycap-green' },
            { open: '__TU_', close: '__', className: 'gel-keycap-chip gel-keycap-turquoise' },
            { open: '__T_', close: '__', className: 'gel-keycap-chip gel-keycap-teal' },
            { open: '__C_', close: '__', className: 'gel-keycap-chip gel-keycap-cyan' },
            { open: '__B_', close: '__', className: 'gel-keycap-chip gel-keycap-blue' },
            { open: '__PR_', close: '__', className: 'gel-keycap-chip gel-keycap-purple' },
            { open: '__PK_', close: '__', className: 'gel-keycap-chip gel-keycap-pink' },
            { open: '__W_', close: '__', className: 'gel-keycap-chip gel-keycap-white' },
            { open: '__FG_', close: '__', className: 'gel-keycap-chip gel-keycap-fog' },
            { open: '__SL_', close: '__', className: 'gel-keycap-chip gel-keycap-slate' },
            { open: '__BK_', close: '__', className: 'gel-keycap-chip gel-keycap-black' },
            // Gel Flags: #%R%text% (another Bubble Chip cousin, same 16 colors; checked before the pills!)
            { open: '#%R%', close: '%', className: 'gel-flag-chip gel-flag-red' },
            { open: '#%O%', close: '%', className: 'gel-flag-chip gel-flag-orange' },
            { open: '#%GL%', close: '%', className: 'gel-flag-chip gel-flag-gold' },
            { open: '#%Y%', close: '%', className: 'gel-flag-chip gel-flag-yellow' },
            { open: '#%L%', close: '%', className: 'gel-flag-chip gel-flag-lime' },
            { open: '#%G%', close: '%', className: 'gel-flag-chip gel-flag-green' },
            { open: '#%TU%', close: '%', className: 'gel-flag-chip gel-flag-turquoise' },
            { open: '#%T%', close: '%', className: 'gel-flag-chip gel-flag-teal' },
            { open: '#%C%', close: '%', className: 'gel-flag-chip gel-flag-cyan' },
            { open: '#%B%', close: '%', className: 'gel-flag-chip gel-flag-blue' },
            { open: '#%PR%', close: '%', className: 'gel-flag-chip gel-flag-purple' },
            { open: '#%PK%', close: '%', className: 'gel-flag-chip gel-flag-pink' },
            { open: '#%W%', close: '%', className: 'gel-flag-chip gel-flag-white' },
            { open: '#%FG%', close: '%', className: 'gel-flag-chip gel-flag-fog' },
            { open: '#%SL%', close: '%', className: 'gel-flag-chip gel-flag-slate' },
            { open: '#%BK%', close: '%', className: 'gel-flag-chip gel-flag-black' },
            // Gloss Pills: %R%text% (the Bubble Chips' pill-shaped sibling, same 16 colors)!
            { open: '%C%', close: '%', className: 'gel-pill-chip gel-pill-cyan' },
            { open: '%O%', close: '%', className: 'gel-pill-chip gel-pill-orange' },
            { open: '%G%', close: '%', className: 'gel-pill-chip gel-pill-green' },
            { open: '%R%', close: '%', className: 'gel-pill-chip gel-pill-red' },
            { open: '%PR%', close: '%', className: 'gel-pill-chip gel-pill-purple' },
            { open: '%PK%', close: '%', className: 'gel-pill-chip gel-pill-pink' },
            { open: '%Y%', close: '%', className: 'gel-pill-chip gel-pill-yellow' },
            { open: '%B%', close: '%', className: 'gel-pill-chip gel-pill-blue' },
            { open: '%L%', close: '%', className: 'gel-pill-chip gel-pill-lime' },
            { open: '%T%', close: '%', className: 'gel-pill-chip gel-pill-teal' },
            { open: '%GL%', close: '%', className: 'gel-pill-chip gel-pill-gold' },
            { open: '%SL%', close: '%', className: 'gel-pill-chip gel-pill-slate' },
            { open: '%W%', close: '%', className: 'gel-pill-chip gel-pill-white' },
            { open: '%BK%', close: '%', className: 'gel-pill-chip gel-pill-black' },
            { open: '%FG%', close: '%', className: 'gel-pill-chip gel-pill-fog' },
            { open: '%TU%', close: '%', className: 'gel-pill-chip gel-pill-turquoise' },

            { open: '~WD~', close: '~WD~', className: 'gel-chip-waterdrop' },
            { open: '~SF~', close: '~SF~', className: 'gel-chip-solarflare' },
            { open: '~AW~', close: '~AW~', className: 'gel-chip-aurorawave' },

            { open: '~FN~', close: '~FN~', className: 'applet-foldout-tab', isFoldout: true },
            { open: '~TS~', close: '~TS~', className: 'applet-aqua-switch', isToggle: true },
            { open: '~SM~', close: '~SM~', className: 'applet-glass-stamp' },
            
            { open: '~TB~', close: '~TB~', className: 'applet-state-button state-green', isStateToggle: true },
            { open: '~VD~', close: '~VD~', className: 'applet-volume-dial', isVolumeDial: true },
            { open: '~BC~', close: '~BC~', className: 'applet-battery-cell', isBatteryCell: true },
            { open: '~CD~', close: '~CD~', className: 'applet-calendar-desk', isCalendarDesk: true },
            { open: '~SR~', close: '~SR~', className: 'applet-star-rating', isStarRating: true },
            { open: '~CC~', close: '~CC~', className: 'applet-counter-badge', isCounterBadge: true },
            { open: '~LK~', close: '~LK~', className: 'applet-security-latch', isSecurityLatch: true },
            
            { open: '~PR~', close: '~PR~', className: 'applet-playback-ribbon', isPlaybackRibbon: true },
            { open: '~CR~', close: '~CR~', className: 'applet-cpu-gauge', isCpuGauge: true },
            { open: '~SI~', close: '~SI~', className: 'applet-stepper-mesh', isStepperMesh: true },

            { open: '~MP~', close: '~MP~', className: 'effect-mercury-pearl' },
            { open: '~PG~', close: '~PG~', className: 'effect-prism-refract' },
            { open: '~CB~', close: '~CB~', className: 'effect-screen-cavity' },
            { open: '~SR~', close: '~SR~', className: 'effect-sunlight-ray' },
            { open: '~OA~', close: '~OA~', className: 'effect-abyssal-plate' },
            { open: '~MM~', close: '~MM~', className: 'effect-metallic-mesh' },
            { open: '~FE~', close: '~FE~', className: 'effect-fluid-expand' },

            { open: '~MR~', close: '~MR~', className: 'effect-metric-cavity' },
            { open: '~PO~', close: '~PO~', className: 'effect-pearl-orb' },
            { open: '~LF~', close: '~LF~', className: 'effect-lens-flare' },

            { open: '~DS~', close: '~DS~', className: 'effect-drop-shadow-window' },
            { open: '~GL~', close: '~GL~', className: 'effect-glow-tube' },
            { open: '~HB~', close: '~HB~', className: 'effect-hardware-bevel' },
            { open: '~IS~', close: '~IS~', className: 'effect-screen-segment' },
            { open: '~GC~', close: '~GC~', className: 'effect-gel-capsule' },
            { open: '~KO~', close: '~KO~', className: 'effect-fluid-orbit' },

            { open: '~XG~',  close: '~XG~',  className: 'effect-xray-glass' },
            { open: '~ORB~', close: '~ORB~', className: 'applet-hydro-orb orb-blue', isHydroOrb: true },
            { open: '~WL~',  close: '~WL~',  className: 'effect-waveform-line' }, // Did not include in guide
            { open: '~PM~',  close: '~PM~',  className: 'effect-plasma-gel' },
            { open: '~SLS~', close: '~SLS~', className: 'applet-lock-slider', isLockSlider: true },
            { open: '~VM~',  close: '~VM~',  className: 'applet-gadget-clock', isGadclock: true },

            { open: '~WB~',  close: '~WB~',  className: 'effect-water-bubble' },
            { open: '~GLO~', close: '~GLO~', className: 'effect-glow-tracer' },
            { open: '~MT~',  close: '~MT~',  className: 'applet-metal-trigger', isMetalTrigger: true },
            { open: '~IC~',  close: '~IC~',  className: 'applet-inset-check', isInsetCheck: true },
            { open: '~ST~',  close: '~ST~',  className: 'effect-shimmer-title' },

            { open: '~WD-Y~', close: '~', className: 'droplet-amber' },
            { open: '~WD-R~', close: '~', className: 'droplet-crimson' },
            { open: '~WD-PK~', close: '~', className: 'droplet-fuchsia' },
            { open: '~WD-PR~', close: '~', className: 'droplet-amethyst' },
            { open: '~WD-O~', close: '~', className: 'droplet-tangerine' },
            { open: '~WD-SL~', close: '~', className: 'droplet-slate' },

            { open: '~FUNC~',  close: '~FUNC~',  className: 'dev-chip-function' },
            { open: '~VAR~', close: '~VAR~', className: 'dev-chip-variable' },
            { open: '~HEX~', close: '~HEX~', className: 'dev-chip-hex', isHexSwatch: true },
            { open: '~STR~', close: '~STR~', className: 'dev-chip-string' },

            { open: '~RS~', close: '~RS~', className: 'av-chip-radar-sweep' },
            { open: '~HD~', close: '~HD~', className: 'av-chip-heading' },
            { open: '~AL~', close: '~AL~', className: 'av-chip-altimeter' },
            { open: '~SG~', close: '~SG~', className: 'av-chip-signal', isSignalNode: true },

            // STYLE 1: Liquid Plasma Pods (4 Colors)
            { open: '~PP-C~', close: '~', className: 'megachip-plasma plasma-cyan' },
            { open: '~PP-O~', close: '~', className: 'megachip-plasma plasma-orange' },
            { open: '~PP-R~', close: '~', className: 'megachip-plasma plasma-crimson' },
            { open: '~PP-L~', close: '~', className: 'megachip-plasma plasma-lime' },

            // STYLE 2: Glossy Glass Badge Brackets (4 Colors)
            { open: '~GB-B~', close: '~', className: 'megachip-glass-bracket bracket-blue' },
            { open: '~GB-PR~', close: '~', className: 'megachip-glass-bracket bracket-amethyst' },
            { open: '~GB-PK~', close: '~', className: 'megachip-glass-bracket bracket-fuchsia' },
            { open: '~GB-Y~', close: '~', className: 'megachip-glass-bracket bracket-amber' },

            // STYLE 3: Tactile Circuit Node Strips (4 Colors)
            { open: '~CN-SL~', close: '~', className: 'megachip-circuit-node circuit-slate', isCircuitNode: true },
            { open: '~CN-T~', close: '~', className: 'megachip-circuit-node circuit-teal', isCircuitNode: true },
            { open: '~CN-GL~', close: '~', className: 'megachip-circuit-node circuit-gold', isCircuitNode: true },
            { open: '~CN-R~', close: '~', className: 'megachip-circuit-node circuit-ruby', isCircuitNode: true },

            { open: '~DR~', close: '~DR~', className: 'jr-chip-date-plate' },
            { open: '~MD~', close: '~MD~', className: 'jr-chip-mood' },
            { open: '~VO~', close: '~VO~', className: 'jr-chip-voice-tag', isVoiceTag: true },
            { open: '~WX~', close: '~WX~', className: 'jr-chip-weather' },
            { open: '~WS~', close: '~WS~', className: 'jr-chip-wax-stamp', isWaxStamp: true },

            { open: '~B-B~', close: '~', className: 'aero-glass-badge-chip badge-frame-sky' },
            { open: '~B-G~', close: '~', className: 'aero-glass-badge-chip badge-frame-emerald' },
            { open: '~B-O~', close: '~', className: 'aero-glass-badge-chip badge-frame-orange' },
            { open: '~B-R~', close: '~', className: 'aero-glass-badge-chip badge-frame-crimson' },
            { open: '~B-PR~', close: '~', className: 'aero-glass-badge-chip badge-frame-amethyst' },
            { open: '~B-Y~', close: '~', className: 'aero-glass-badge-chip badge-frame-gold' },

            { open: '~TL~',  close: '~TL~',  className: 'effect-tinted-lens' },
            { open: '~NO~',  close: '~NO~',  className: 'applet-neon-node node-cyan', isNeonNode: true },
            { open: '~SL~',  close: '~SL~',  className: 'effect-audio-stream-loop' },
            { open: '~BG~',  close: '~BG~',  className: 'effect-biogel-capsule' },
            { open: '~LS~',  close: '~LS~',  className: 'applet-latch-toggle', isLatchToggle: true },
            { open: '~TIM~',  close: '~TIM~',  className: 'applet-gadget-system-clock', isSystemGadclock: true },

            { open: '~FT~',  close: '~FT~',  className: 'jr-folder-tab' },
            { open: '~PT~',  close: '~PT~',  className: 'jr-progress-capsule', isProgCapsule: true },
            { open: '~MC~',  close: '~MC~',  className: 'jr-digital-counter' },
            { open: '~RD~',  close: '~RD~',  className: 'jr-dot-matrix', isDotMatrix: true },
            { open: '~LL~',  close: '~ST~',  className: 'jr-latch-lock', isLatchLock: true },
            { open: '~WR~',  close: '~WR~',  className: 'effect-neon-ribbon' },

            { open: '~DH-B~', close: '~', className: 'aero-duplex-input-chassis duplex-chassis-sky', isMultiDuplex: true },
            { open: '~DH-G~', close: '~', className: 'aero-duplex-input-chassis duplex-chassis-emerald', isMultiDuplex: true },
            { open: '~DH-O~', close: '~', className: 'aero-duplex-input-chassis duplex-chassis-orange', isMultiDuplex: true },
            { open: '~DH-PR~', close: '~', className: 'aero-duplex-input-chassis duplex-chassis-amethyst', isMultiDuplex: true },
            // Style 2: Swayed Rounded Square Variations
            { open: '~SH-B~', close: '~', className: 'gel-chip-swayed swayed-sky' },
            { open: '~SH-G~', close: '~', className: 'gel-chip-swayed swayed-emerald' },
            { open: '~SH-O~', close: '~', className: 'gel-chip-swayed swayed-orange' },
            { open: '~SH-PR~', close: '~', className: 'gel-chip-swayed swayed-amethyst' },
            // Style 3: Rounded Pill Chip Variations
            { open: '~PH-B~', close: '~', className: 'gel-chip-pill-variant pill-sky' },
            { open: '~PH-G~', close: '~', className: 'gel-chip-pill-variant pill-emerald' },
            { open: '~PH-O~', close: '~', className: 'gel-chip-pill-variant pill-orange' },
            { open: '~PH-PR~', close: '~', className: 'gel-chip-pill-variant pill-amethyst' },

            { open: '~PC-Y~', close: '~', className: 'gel-chip-pastel pastel-yellow' },
            { open: '~PC-B~', close: '~', className: 'gel-chip-pastel pastel-blue' },
            { open: '~PC-G~', close: '~', className: 'gel-chip-pastel pastel-green' },
            { open: '~PC-PK~', close: '~', className: 'gel-chip-pastel pastel-pink' },
            { open: '~PC-PR~', close: '~', className: 'gel-chip-pastel pastel-purple' },
            { open: '~PC-O~', close: '~', className: 'gel-chip-pastel pastel-orange' },

            { open: '~DR-O~', close: '~', className: 'gel-chip-droplet-ribbon droplet-ribbon-tangerine' },
            { open: '~DR-Y~', close: '~', className: 'gel-chip-droplet-ribbon droplet-ribbon-citrus' },
            { open: '~DR-G~', close: '~', className: 'gel-chip-droplet-ribbon droplet-ribbon-emerald' },
            { open: '~DR-B~', close: '~', className: 'gel-chip-droplet-ribbon droplet-ribbon-sapphire' },
            { open: '~DR-PR~', close: '~', className: 'gel-chip-droplet-ribbon droplet-ribbon-amethyst' },
            { open: '~DR-PK~', close: '~', className: 'gel-chip-droplet-ribbon droplet-ribbon-fuchsia' },
            { open: '~DR-R~', close: '~', className: 'gel-chip-droplet-ribbon droplet-ribbon-crimson' },
            { open: '~DR-SL~', close: '~', className: 'gel-chip-droplet-ribbon droplet-ribbon-slate' },

            { open: '~H1~',  close: '~H1~',  className: 'header-1'},
            { open: '~H2~',  close: '~H2~',  className: 'header-2'},
            { open: '~H3~',  close: '~H3~',  className: 'header-3'},
            { open: '~BQ~',  close: '~BQ~',  className: 'blockquote-list'},
            { open: '~BUL~', close: '~BUL~', className: 'bulleted-list'},
            { open: '~MH~',  close: '~MH~',  className: 'mega-header'},
        ];""")
        declare definitions
        # inside an unfinished ::block{...} the tags wait: the whole block (tags and all) is made at its closing }
        if regex("^\\s*::[a-z]+\\{[^}]*$", "").test(currentLineText):
            return
        for def_ in definitions:
            let openIdx = currentLineText.indexOf(def_.open)
            # a lone & (&sparklet&) must hug its words, not sit inside a word (AT&T) or be part of &&: find the first pair that does
            let hugEnd = -1
            if def_.hug:
                const hm = regex("(^|[^\\w&])&(?=[^\\s&])([^\\s&](?:[^&\\n]*[^\\s&])?)&(?![\\w&])", "").exec(currentLineText)
                if not hm:
                    continue
                openIdx = hm.index + hm[1].length
                hugEnd = (openIdx + 1) + hm[2].length
            if openIdx == (-1):
                continue
            let closeIdx = hugEnd if (hugEnd != (-1)) else currentLineText.indexOf(def_.close, openIdx + def_.open.length)
            if closeIdx == (-1):
                continue
            # a gel highlight ends at ITS nearest ## / #_ / #~ / #= / #] / #- (no # inside), never at a later highlight's ending!
            if (def_.tagName == "mark") and (currentLineText.slice(openIdx + def_.open.length, closeIdx).indexOf("#") != (-1)):
                continue
            # Match established across your text nodes. Intercept standard input dump
            e.preventDefault()
            # --- CLEAN, WORKING CHARACTER COMPILER SPLIT MATRIX ---
            let beforeText = currentLineText.substring(0, openIdx)
            let targetText = currentLineText.substring(openIdx + def_.open.length, closeIdx).trim()
            let afterText = currentLineText.substring(closeIdx + def_.close.length)
            # 1. Shrink the primary text node up to your starting token boundary marker
            textNode.nodeValue = beforeText
            # (Setting the text collapses the caret to offset 0, which put the chip BEFORE the text in front of it!)
            range.setStart(textNode, beforeText.length)
            range.collapse(True)
            # 2. Build out the replacement node element using the single correct variable name
            let newNode
            if def_.className:
                newNode = document.createElement(def_.tagName or "span")
                newNode.className = def_.className
                newNode.setAttribute("spellcheck", "false")
                newNode.innerText = targetText
                playAeroClickSound(850, 0.12)
            else:
                newNode = document.createElement(def_.tagName)
                newNode.innerText = targetText
                playAeroClickSound(500, 0.05)
            # 3. CORRECT MATCH: Insert only the singular newly validated element node
            range.insertNode(newNode)
            # 4. Reconstruct your trailing content stream bounds to anchor your blinking caret
            # Enter must really START A NEW LINE (a fake "\n" put the caret back on the old line)!
            # (the words after the caret stay where they were: they used to vanish when you formatted mid-line!)
            const trailingText = (afterText + (" " if (e.key == " ") else "")) + rawNodeTextValue.substring(currentCaretOffset)
            const trailingNode = document.createTextNode(trailingText)
            newNode.parentNode.insertBefore(trailingNode, newNode.nextSibling)
            const newRange = document.createRange()
            newRange.setStart(trailingNode, afterText.length + (1 if (e.key == " ") else 0))
            # Positions caret directly right after the element
            newRange.collapse(True)
            selection.removeAllRanges()
            selection.addRange(newRange)
            if e.key != " ":
                try:
                    if (typeof(window.kdSplitBlock)) == "function":
                        window.kdSplitBlock()
                    else:
                        document.execCommand("insertParagraph")
                except Exception as err:
                    pass
            if def_.isFoldout:
                def _cbauyz_16():
                    playAeroClickSound(500, 0.15)
                newNode.addEventListener("click", _cbauyz_16)
            if def_.isToggle:
                newNode.innerHTML = f"<span>{targetText}</span><div class=\"switch-pill\"></div>"
                def _cbauyz_17():
                    playAeroClickSound(650, 0.08)
                    newNode.classList.toggle("turned-on")
                newNode.addEventListener("click", _cbauyz_17)
            if def_.isStateToggle:
                newNode.innerText = targetText
                def _cbauyz_18():
                    # Determine which color tone direction to play based on active states
                    if newNode.classList.contains("state-green"):
                        playAeroClickSound(400, 0.12)
                        # Deeper glass toggle click tone
                        newNode.classList.remove("state-green")
                        newNode.classList.add("state-red")
                    else:
                        playAeroClickSound(650, 0.08)
                        # Higher responsive click tone
                        newNode.classList.remove("state-red")
                        newNode.classList.add("state-green")
                newNode.addEventListener("click", _cbauyz_18)
            if def_.isVolumeDial:
                newNode.innerHTML = f"<span>{targetText}: 0%</span><div class=\"dial-knob\"></div>"
                let level = 0
                def _cbauyz_19():
                    level = (level + 25) % 125
                    # Loop steps: 0% -> 25% -> 50% -> 75% -> 100%
                    newNode.querySelector("span").innerText = f"{targetText}: {level}%"
                    newNode.querySelector(".dial-knob").style.transform = f"rotate({(level / 100) * 270}deg)"
                    playAeroClickSound(400 + (level * 2), 0.08)
                newNode.addEventListener("click", _cbauyz_19)
            if def_.isBatteryCell:
                newNode.innerHTML = f"<span>{targetText}</span><div class=\"battery-juice-grid\"><div class=\"juice-block\"></div><div class=\"juice-block\"></div><div class=\"juice-block\"></div></div>"
                let capacity = 3
                def _cbauyz_20():
                    capacity = 3 if (capacity == 0) else (capacity - 1)
                    playAeroClickSound(300 + (capacity * 100), 0.1)
                    blocks = newNode.querySelectorAll(".juice-block")
                    @arrow
                    def _cbauyz_21(block, idx):
                        if idx < capacity:
                            block.classList.remove("drain")
                        else:
                            block.classList.add("drain")
                    blocks.forEach(_cbauyz_21)
                newNode.addEventListener("click", _cbauyz_20)
            if def_.isCalendarDesk:
                const now = new Date()
                const months = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"]
                newNode.innerHTML = f"<div class=\"cal-deck-top\">{months[now.getMonth()]}</div><div class=\"cal-deck-body\">{now.getDate()}</div>"
                def _cbauyz_22():
                    playAeroClickSound(700, 0.05)
                newNode.addEventListener("click", _cbauyz_22)
            if def_.isStarRating:
                newNode.innerHTML = f"<span style=\"margin-right:6px;\">{targetText}</span><span class=\"rating-star-node\">★</span><span class=\"rating-star-node\">★</span><span class=\"rating-star-node\">★</span>"
                let rating = 0
                def _cbauyz_23(e):
                    rating = (rating + 1) % 4
                    playAeroClickSound(600 + (rating * 50), 0.06)
                    stars = newNode.querySelectorAll(".rating-star-node")
                    @arrow
                    def _cbauyz_24(star, idx):
                        if idx < rating:
                            star.classList.add("star-glow")
                        else:
                            star.classList.remove("star-glow")
                    stars.forEach(_cbauyz_24)
                newNode.addEventListener("click", _cbauyz_23)
            if def_.isCounterBadge:
                let count = 0
                newNode.innerHTML = f"<span>{targetText}</span><div class=\"badge-count-orb\">{count}</div>"
                def _cbauyz_25():
                    count += 1
                    playAeroClickSound(800, 0.05)
                    newNode.querySelector(".badge-count-orb").innerText = count
                newNode.addEventListener("click", _cbauyz_25)
            if def_.isSecurityLatch:
                newNode.innerHTML = f"<span class=\"latch-icon-frame\">🔒</span> <span>{targetText}: LOCKED</span>"
                let locked = True
                def _cbauyz_26():
                    locked = not locked
                    if not locked:
                        playAeroClickSound(900, 0.15)
                        # Clear chime
                        newNode.classList.add("latch-unlocked")
                        newNode.querySelector(".latch-icon-frame").innerText = "🔓"
                        newNode.querySelector("span:not(.latch-icon-frame)").innerText = f"{targetText}: OPEN"
                    else:
                        playAeroClickSound(350, 0.12)
                        # Lock thud
                        newNode.classList.remove("latch-unlocked")
                        newNode.querySelector(".latch-icon-frame").innerText = "🔒"
                        newNode.querySelector("span:not(.latch-icon-frame)").innerText = f"{targetText}: LOCKED"
                newNode.addEventListener("click", _cbauyz_26)
            if def_.isPlaybackRibbon:
                newNode.innerHTML = f"<span>{targetText}</span><div class=\"playback-track-bar\"><div class=\"playback-fill-fluid\"></div></div>"
                let activeInterval = None
                let percent = 0
                def _cbauyz_27():
                    if activeInterval:
                        clearInterval(activeInterval)
                        activeInterval = None
                        playAeroClickSound(400, 0.05)
                        # Pause tone
                    else:
                        playAeroClickSound(600, 0.05)
                        # Play tone
                        @arrow
                        def _cbauyz_28():
                            percent = 0 if (percent >= 100) else (percent + 2)
                            newNode.querySelector(".playback-fill-fluid").style.width = percent + "%"
                        activeInterval = setInterval(_cbauyz_28, 100)
                newNode.addEventListener("click", _cbauyz_27)
            if def_.isCpuGauge:
                newNode.innerHTML = "<div class=\"gauge-needle-vector\"></div>"
                let angles = [-90, -45, 0, 45, 90]
                let step = 0
                def _cbauyz_29():
                    step = (step + 1) % angles.length
                    playAeroClickSound(500 + (step * 80), 0.06)
                    newNode.querySelector(".gauge-needle-vector").style.transform = f"rotate({angles[step]}deg)"
                newNode.addEventListener("click", _cbauyz_29)
            if def_.isStepperMesh:
                let val = 1
                newNode.innerHTML = f"<span>{targetText}: {val}</span><div class=\"stepper-arrow-box\">▲<br>▼</div>"
                def _cbauyz_30(e):
                    val += 1
                    playAeroClickSound(750, 0.04)
                    newNode.querySelector("span").innerText = f"{targetText}: {val}"
                newNode.addEventListener("click", _cbauyz_30)
            # --- Attach Aero Expansion Block 3 Interaction Logic ---
            if def_.isHydroOrb:
                newNode.innerHTML = ("<div class=\"hydro-sphere\"></div> <span>" + targetText) + ": SAFE</span>"
                let state = 0
                # 0 = Blue, 1 = Yellow, 2 = Red
                def _cbauyz_31():
                    state = (state + 1) % 3
                    newNode.className = "applet-hydro-orb"
                    # Reset classes
                    if state == 0:
                        playAeroClickSound(700, 0.06)
                        newNode.classList.add("orb-blue")
                        newNode.querySelector("span").innerText = targetText + ": SAFE"
                    elif state == 1:
                        playAeroClickSound(550, 0.08)
                        newNode.classList.add("orb-yellow")
                        newNode.querySelector("span").innerText = targetText + ": WARN"
                    else:
                        playAeroClickSound(350, 0.12)
                        newNode.classList.add("orb-red")
                        newNode.querySelector("span").innerText = targetText + ": CRIT"
                newNode.addEventListener("click", _cbauyz_31)
            if def_.isLockSlider:
                newNode.innerHTML = ("<span>" + targetText) + "</span><div class=\"slider-chassis\"><div class=\"slider-handle-metal\"></div></div>"
                let open = False
                def _cbauyz_32():
                    open = not open
                    if open:
                        playAeroClickSound(850, 0.1)
                        newNode.classList.add("unlocked-state")
                    else:
                        playAeroClickSound(400, 0.08)
                        newNode.classList.remove("unlocked-state")
                newNode.addEventListener("click", _cbauyz_32)
            if def_.isGadclock:
                newNode.innerHTML = "<div class=\"clock-hand-vector\"></div>"
                @arrow
                def _cbauyz_33():
                    const now = new Date()
                    secondsAngle = now.getSeconds() * 6
                    # 360 degrees / 60 seconds
                    hand = newNode.querySelector(".clock-hand-vector")
                    if hand:
                        hand.style.transform = f"rotate({secondsAngle}deg)"
                setInterval(_cbauyz_33, 1000)
            # --- Attach Aero Expansion Block 4 Interaction Logic ---
            if def_.isMetalTrigger:
                newNode.innerHTML = f"<span>▶ {targetText}</span>"
                let playing = False
                def _cbauyz_34():
                    playing = not playing
                    playAeroClickSound(650 if playing else 450, 0.08)
                    newNode.className = "applet-metal-trigger"
                    if playing:
                        newNode.classList.add("trigger-playing")
                        newNode.querySelector("span").innerText = f"■ {targetText}"
                    else:
                        newNode.querySelector("span").innerText = f"▶ {targetText}"
                newNode.addEventListener("click", _cbauyz_34)
            if def_.isInsetCheck:
                newNode.innerHTML = ("<div class=\"check-cavity-box\"></div> <span>" + targetText) + "</span>"
                def _cbauyz_35():
                    playAeroClickSound(600, 0.05)
                    newNode.classList.toggle("box-checked")
                newNode.addEventListener("click", _cbauyz_35)
            # --- Attach Code Matrix Swatch Interaction Logic ---
            if def_.isHexSwatch:
                newNode.innerHTML = f"<div class=\"hex-color-orb\" style=\"background-color: {targetText};\"></div> <span>{targetText}</span>"
                def _cbauyz_36():
                    playAeroClickSound(750, 0.05)
                    newNode.classList.toggle("swatch-active")
                newNode.addEventListener("click", _cbauyz_36)
            # --- Attach Cockpit Telemetry Interaction Logic ---
            if def_.isSignalNode:
                newNode.innerHTML = ("<div class=\"signal-ping-orb\"></div> <span>" + targetText) + ": CONNECTED</span>"
                let connected = True
                def _cbauyz_37():
                    connected = not connected
                    if connected:
                        playAeroClickSound(800, 0.05)
                        # High link ping
                        newNode.classList.remove("sig-disconnect")
                        newNode.querySelector("span").innerText = targetText + ": CONNECTED"
                    else:
                        playAeroClickSound(300, 0.12)
                        # Warning thud
                        newNode.classList.add("sig-disconnect")
                        newNode.querySelector("span").innerText = targetText + ": DISCONNECT"
                newNode.addEventListener("click", _cbauyz_37)
            # --- Attach Circuit Node Internal Infrastructure Logic ---
            if def_.isCircuitNode:
                newNode.innerHTML = ("<div class=\"node-dot\"></div> <span>" + targetText) + "</span>"
                def _cbauyz_38():
                    playAeroClickSound(750, 0.05)
                newNode.addEventListener("click", _cbauyz_38)
            # --- Attach Journal Theme Interaction Logic ---
            if def_.isVoiceTag:
                newNode.innerHTML = f"<span>🔊 PLAY DICTATION: {targetText}</span>"
                let playing = False
                def _cbauyz_39():
                    playing = not playing
                    playAeroClickSound(500 if playing else 350, 0.2)
                    # Simulated playback note
                    newNode.querySelector("span").innerText = f"⏳ PLAYING: {targetText}" if playing else f"🔊 PLAY DICTATION: {targetText}"
                newNode.addEventListener("click", _cbauyz_39)
            if def_.isWaxStamp:
                newNode.innerText = targetText
                def _cbauyz_40():
                    playAeroClickSound(250, 0.15)
                newNode.addEventListener("click", _cbauyz_40)
            # --- Attach Aero Expansion Block 11 Interaction Logic ---
            if def_.isNeonNode:
                newNode.innerHTML = ("<div class=\"neon-node-sphere\"></div> <span>" + targetText) + ": INFO</span>"
                let cycleState = 0
                # 0 = Cyan, 1 = Yellow, 2 = Pink
                def _cbauyz_41():
                    cycleState = (cycleState + 1) % 3
                    newNode.className = "applet-neon-node"
                    # Purge styles
                    if cycleState == 0:
                        playAeroClickSound(750, 0.05)
                        newNode.classList.add("node-cyan")
                        newNode.querySelector("span").innerText = targetText + ": INFO"
                    elif cycleState == 1:
                        playAeroClickSound(550, 0.08)
                        newNode.classList.add("node-yellow")
                        newNode.querySelector("span").innerText = targetText + ": WARN"
                    else:
                        playAeroClickSound(350, 0.12)
                        newNode.classList.add("node-pink")
                        newNode.querySelector("span").innerText = targetText + ": ALERT"
                newNode.addEventListener("click", _cbauyz_41)
            if def_.isLatchToggle:
                newNode.innerHTML = ("<span>" + targetText) + "</span><div class=\"latch-track-chassis\"><div class=\"latch-slider-handle\"></div></div>"
                let active = False
                def _cbauyz_42():
                    active = not active
                    playAeroClickSound(800 if active else 400, 0.08)
                    if active:
                        newNode.classList.add("latch-active-state")
                    else:
                        newNode.classList.remove("latch-active-state")
                newNode.addEventListener("click", _cbauyz_42)
            if def_.isSystemGadclock:
                newNode.innerHTML = "<div class=\"gadget-clock-hand\"></div>"
                @arrow
                def _cbauyz_43():
                    const now = new Date()
                    angleValue = now.getSeconds() * 6
                    # 360 deg / 60 seconds
                    pointer = newNode.querySelector(".gadget-clock-hand")
                    if pointer:
                        pointer.style.transform = f"rotate({angleValue}deg)"
                setInterval(_cbauyz_43, 1000)
            # --- Attach Overhauled Master Interaction Logic ---
            if def_.isProgCapsule:
                newNode.innerHTML = f"<span>{targetText}</span><div class=\"capsule-fluid-bar\"><div class=\"capsule-fluid-fill\"></div></div>"
                let fillWidth = 35
                def _cbauyz_44():
                    fillWidth = 15 if (fillWidth >= 95) else (fillWidth + 20)
                    playAeroClickSound(550 + fillWidth, 0.05)
                    newNode.querySelector(".capsule-fluid-fill").style.width = fillWidth + "%"
                newNode.addEventListener("click", _cbauyz_44)
            if def_.isDotMatrix:
                newNode.innerHTML = f"<span style=\"margin-right:6px;\">{targetText}</span><div class=\"matrix-bead\"></div><div class=\"matrix-bead\"></div><div class=\"matrix-bead\"></div>"
                let rating = 0
                def _cbauyz_45():
                    rating = (rating + 1) % 4
                    playAeroClickSound(600, 0.05)
                    beads = newNode.querySelectorAll(".matrix-bead")
                    @arrow
                    def _cbauyz_46(bead, idx):
                        if idx < rating:
                            bead.classList.add("bead-glow")
                        else:
                            bead.classList.remove("bead-glow")
                    beads.forEach(_cbauyz_46)
                newNode.addEventListener("click", _cbauyz_45)
            if def_.isLatchLock:
                newNode.innerHTML = ("<div class=\"latch-bolt\"></div> <span>" + targetText) + "</span>"
                let secure = False
                def _cbauyz_47():
                    secure = not secure
                    playAeroClickSound(850 if secure else 350, 0.1)
                    if secure:
                        newNode.classList.add("latch-secure")
                    else:
                        newNode.classList.remove("latch-secure")
                newNode.addEventListener("click", _cbauyz_47)
            # --- Attach Horizontal Slot Separation Logic ---
            if def_.isDuplexSlot:
                # Cuts the text container into two stacked horizontal rows
                newNode.innerHTML = f"\n                    <div class=\"slot-top\">{targetText}</div>\n                    <div class=\"slot-bottom\">{targetText}</div>\n                "
                def _cbauyz_48():
                    playAeroClickSound(700, 0.05)
                newNode.addEventListener("click", _cbauyz_48)
            if def_.isMultiDuplex:
                # ~DH-B~one|two|three~ : every | starts another box (two boxes at least)!
                def _cbauyz_49(t):
                    return t.trim()
                const parts = targetText.split("|").map(_cbauyz_49)
                if parts.length < 2:
                    parts.push("")
                newNode.textContent = ""
                def _cbauyz_50(t, i):
                    box = document.createElement("span")
                    box.className = "input-left" if (i < (parts.length - 1)) else "input-right"
                    box.textContent = t or "​"
                    newNode.appendChild(box)
                parts.forEach(_cbauyz_50)
                break
            break
    canvas.addEventListener("keydown", _cbauyz_6)
# ==========================================
# PART 8: FORMATTING HELP DIALOG PANEL MODAL
# ==========================================
def _cbauyz_51():
    helpBtn = document.getElementById("help-trigger-btn")
    closeBtn = document.getElementById("dialog-close-btn")
    confirmBtn = document.getElementById("dialog-confirm-btn")
    overlay = document.getElementById("aero-modal-overlay")
    def openHelpDialog():
        playAeroClickSound(750, 0.15)
        # Glass expansion ping
        if overlay:
            overlay.classList.add("active")
    def closeHelpDialog():
        playAeroClickSound(450, 0.08)
        # Liquid escape click
        if overlay:
            overlay.classList.remove("active")
    # Attach click listeners to UI element nodes safely
    if helpBtn:
        helpBtn.addEventListener("click", openHelpDialog)
    if closeBtn:
        closeBtn.addEventListener("click", closeHelpDialog)
    if confirmBtn:
        confirmBtn.addEventListener("click", closeHelpDialog)
    # Close the dialogue card automatically if a user clicks outside the frame limits
    if overlay:
        def _cbauyz_52(e):
            if e.target == overlay:
                closeHelpDialog()
        overlay.addEventListener("click", _cbauyz_52)
document.addEventListener("DOMContentLoaded", _cbauyz_51)
# ==========================================
# PART 9: MANAGEMENT CONTROL CENTER (SETTINGS)
# ==========================================
def _cbauyz_53():
    settingsBtn = document.getElementById("settings-trigger-btn")
    closeBtn = document.getElementById("settings-close-btn")
    confirmBtn = document.getElementById("settings-confirm-btn")
    overlay = document.getElementById("settings-modal-overlay")
    wipeBtn = document.getElementById("btn-wipe-history")
    def openSettingsWindow():
        playAeroClickSound(750, 0.15)
        # Glass expand tone
        if overlay:
            overlay.classList.add("active")
    def closeSettingsWindow():
        playAeroClickSound(450, 0.08)
        # Liquid toggle close tone
        if overlay:
            overlay.classList.remove("active")
    if settingsBtn:
        settingsBtn.addEventListener("click", openSettingsWindow)
    if closeBtn:
        closeBtn.addEventListener("click", closeSettingsWindow)
    if confirmBtn:
        confirmBtn.addEventListener("click", closeSettingsWindow)
    if overlay:
        def _cbauyz_54(e):
            if e.target == overlay:
                closeSettingsWindow()
        overlay.addEventListener("click", _cbauyz_54)
    # --- WIPE HISTORY ENGINE FUNCTION ---
    if wipeBtn:
        def _cbauyz_55():
            # Fire deep thud alarm warnings
            playAeroClickSound(250, 0.25)
            if confirm("Are you sure you want to wipe all history? This will clear all pad contents completely."):
                # 1. Purge persistent local storage registry indices
                localStorage.removeItem("writedown_save_slot_1")
                localStorage.removeItem("writedown_save_slot_2")
                # 2. Clear out volatile table string cache memory parameters
                temporaryTableScratchContent = "<h1>One-Time Table Pad</h1><p>This is a temporary scratch space. Everything typed here will wipe completely clean when you close or refresh the app...</p>"
                # 3. Reset the application interface back to boot configuration states
                isInitialBootSync = True
                # 4. Update display banner states to confirm execution success
                wipeBtn.innerText = "REGISTRY PURGED SUCCESS!"
                @arrow
                def _cbauyz_56():
                    wipeBtn.innerText = "WIPE ALL PAD HISTORY"
                setTimeout(_cbauyz_56, 2000)
                closeSettingsWindow()
        wipeBtn.addEventListener("click", _cbauyz_55)
document.addEventListener("DOMContentLoaded", _cbauyz_53)
# ========================================================
# RE-ENGINEERED ARRAYS: PURE STREAM INTERCEPT FILESYSTEM
# ========================================================
canvasViewport = document.getElementById("wysiwyg-canvas")
sidebarPanel = document.getElementById("sidebar")
toggleZoneContainer = document.getElementById("toggle-zone")
toggleIconGlyph = document.getElementById("toggle-icon")
# Sound feedback system engine helper
def playAeroClickSound(frequency=600, duration=0.08):
    try:
        js(r"""const context = window.audioCtx || new (window.AudioContext || window.webkitAudioContext)();""")
        declare context
        if not window.audioCtx:
            window.audioCtx = context
        const oscillator = context.createOscillator()
        const gainNode = context.createGain()
        oscillator.type = "sine"
        oscillator.frequency.value = frequency
        gainNode.gain.setValueAtTime(0.04, context.currentTime)
        gainNode.gain.exponentialRampToValueAtTime(0.001, context.currentTime + duration)
        oscillator.connect(gainNode)
        gainNode.connect(context.destination)
        oscillator.start()
        oscillator.stop(context.currentTime + duration)
    except Exception as e:
        pass
# ========================================================
# DOWNLOAD CENTER: multi-format export engine (KD/PDF/DOCX/ODT/TXT/EPUB/Web)
# ========================================================
isExporting = False
# Add this global flag variable near the top of your script if not already present
# --- Minimal CRC32 (for hand-rolled stored ZIP archives) ---
var kdCrcTable = None
def kdCrc32(bytes):
    if not kdCrcTable:
        kdCrcTable = new Uint32Array(256)
        cfor let n = 0; n < 256; n += 1:
            let c = n
            cfor let k = 0; k < 8; k += 1:
                js(r"""c = (c & 1) ? (0xEDB88320 ^ (c >>> 1)) : (c >>> 1);""")
            js(r"""kdCrcTable[n] = c >>> 0;""")
    crc = 0xFFFFFFFF
    cfor let i = 0; i < bytes.length; i += 1:
        js(r"""crc = kdCrcTable[(crc ^ bytes[i]) & 0xFF] ^ (crc >>> 8);""")
    js(r"""return (crc ^ 0xFFFFFFFF) >>> 0;""")
def kdUtf8(str):
    if (typeof(TextEncoder)) != "undefined":
        return new TextEncoder().encode(str)
    out = []
    cfor let i = 0; i < str.length; i += 1:
        let c = str.charCodeAt(i)
        if c < 0x80:
            out.push(c)
        elif c < 0x800:
            out.push(0xC0 | (c >> 6), 0x80 | (c & 0x3F))
        elif ((c >= 0xD800) and (c <= 0xDBFF)) and ((i + 1) < str.length):
            js(r"""const hi = c, lo = str.charCodeAt(++i);""")
            declare hi, lo
            const cp = (0x10000 + ((hi - 0xD800) << 10)) + (lo - 0xDC00)
            out.push(0xF0 | (cp >> 18), 0x80 | ((cp >> 12) & 0x3F), 0x80 | ((cp >> 6) & 0x3F), 0x80 | (cp & 0x3F))
        else:
            out.push(0xE0 | (c >> 12), 0x80 | ((c >> 6) & 0x3F), 0x80 | (c & 0x3F))
    return new Uint8Array(out)
# --- Stored (uncompressed) ZIP builder: [{ name, data }] -> Uint8Array ---
def kdBuildZip(files):
    def _cbauyz_57(s):
        return kdUtf8(s)
    enc = _cbauyz_57
    chunks = []
    central = []
    offset = 0
    def _cbauyz_58(arr, v):
        arr.push(v & 0xFF, (v >> 8) & 0xFF)
    pushU16 = _cbauyz_58
    def _cbauyz_59(arr, v):
        arr.push(v & 0xFF, (v >> 8) & 0xFF, (v >> 16) & 0xFF, (v >> 24) & 0xFF)
    pushU32 = _cbauyz_59
    def _cbauyz_60(f):
        nameBytes = enc(f.name)
        dataBytes = enc(f.data) if ((typeof(f.data)) == "string") else f.data
        crc = kdCrc32(dataBytes)
        local_ = [0x50, 0x4B, 0x03, 0x04]
        pushU16(local_, 20)
        pushU16(local_, 0x0800)
        pushU16(local_, 0)
        pushU16(local_, 0)
        pushU16(local_, 0)
        pushU32(local_, crc)
        pushU32(local_, dataBytes.length)
        pushU32(local_, dataBytes.length)
        pushU16(local_, nameBytes.length)
        pushU16(local_, 0)
        localBytes = new Uint8Array([*local_, *nameBytes, *dataBytes])
        chunks.push({"bytes": localBytes, "offset": offset})
        offset += localBytes.length
        cen = [0x50, 0x4B, 0x01, 0x02]
        pushU16(cen, 20)
        pushU16(cen, 20)
        pushU16(cen, 0x0800)
        pushU16(cen, 0)
        pushU16(cen, 0)
        pushU16(cen, 0)
        pushU32(cen, crc)
        pushU32(cen, dataBytes.length)
        pushU32(cen, dataBytes.length)
        pushU16(cen, nameBytes.length)
        pushU16(cen, 0)
        pushU16(cen, 0)
        pushU16(cen, 0)
        pushU16(cen, 0)
        pushU32(cen, 0)
        pushU32(cen, chunks[chunks.length - 1].offset)
        central.push({"bytes": new Uint8Array([*cen, *nameBytes])})
    files.forEach(_cbauyz_60)
    centralSize = 0
    def _cbauyz_61(c):
        centralSize += c.bytes.length
    central.forEach(_cbauyz_61)
    centralOffset = offset
    end = [0x50, 0x4B, 0x05, 0x06]
    pushU16(end, 0)
    pushU16(end, 0)
    pushU16(end, files.length)
    pushU16(end, files.length)
    pushU32(end, centralSize)
    pushU32(end, centralOffset)
    pushU16(end, 0)
    total = (offset + centralSize) + end.length
    out = new Uint8Array(total)
    p = 0
    def _cbauyz_62(c):
        out.set(c.bytes, p)
        p += c.bytes.length
    chunks.forEach(_cbauyz_62)
    def _cbauyz_63(c):
        out.set(c.bytes, p)
        p += c.bytes.length
    central.forEach(_cbauyz_63)
    out.set(end, p)
    return out
def kdEscapeXml(s):
    return String(s).replace(regex("&", "g"), "&amp;").replace(regex("<", "g"), "&lt;").replace(regex(">", "g"), "&gt;").replace(regex("\"", "g"), "&quot;")
# Download helper (records the payload for automated checks)!
def kdDownloadBlob(blob, filename):
    try:
        window.__lastDownload = {"blob": blob, "filename": filename}
    except Exception as e:
        pass
    try:
        const blobUrl = URL.createObjectURL(blob)
        const phantomAnchorLink = document.createElement("a")
        phantomAnchorLink.href = blobUrl
        phantomAnchorLink.download = filename
        phantomAnchorLink.style.display = "none"
        document.body.appendChild(phantomAnchorLink)
        phantomAnchorLink.click()
        @arrow
        def _cbauyz_64():
            document.body.removeChild(phantomAnchorLink)
            URL.revokeObjectURL(blobUrl)
        setTimeout(_cbauyz_64, 100)
        return True
    except Exception as e:
        return False
def kdExportBaseName():
    try:
        const head = canvasViewport.querySelector("h1, h2, h3")
        const raw = head.textContent.trim().toLowerCase().replace(regex("[^a-z0-9]+", "g"), "-").replace(regex("^-+|-+$", "g"), "") if head else ""
        if raw:
            return raw.substring(0, 40)
    except Exception as e:
        pass
    return "writeout"
# Structured blocks: [{ style, runs: [{ text, bold, italic, underline }] }]
def kdCanvasBlocks(html):
    tmp = document.createElement("div")
    tmp.innerHTML = html or ""
    blocks = []
    def _cbauyz_65(node, fmt, runs):
        if node.nodeType == 3:
            if node.nodeValue:
                runs.push({"text": node.nodeValue, "bold": fmt.bold, "italic": fmt.italic, "underline": fmt.underline})
            return
        if node.nodeType != 1:
            return
        tag = node.tagName
        f2 = {"bold": (fmt.bold or (tag == "B")) or (tag == "STRONG"), "italic": (fmt.italic or (tag == "I")) or (tag == "EM"), "underline": fmt.underline or (tag == "U")}
        if tag == "BR":
            runs.push({"text": "\n", "bold": f2.bold, "italic": f2.italic, "underline": f2.underline})
            return
        def _cbauyz_66(c):
            walkRuns(c, f2, runs)
        Array.from(node.childNodes).forEach(_cbauyz_66)
    walkRuns = _cbauyz_65
    def _cbauyz_67(kid):
        if kid.nodeType == 3:
            if kid.nodeValue.trim():
                blocks.push({"style": "p", "runs": [{"text": kid.nodeValue, "bold": False, "italic": False, "underline": False}]})
            return
        if kid.nodeType != 1:
            return
        tag = kid.tagName
        if (tag == "UL") or (tag == "OL"):
            def _cbauyz_68(li):
                const runs = []
                walkRuns(li, {"bold": False, "italic": False, "underline": False}, runs)
                blocks.push({"style": "li", "runs": runs})
            Array.from(kid.children).forEach(_cbauyz_68)
            return
        style = "p"
        if tag == "H1":
            style = "h1"
        elif tag == "H2":
            style = "h2"
        elif tag == "H3":
            style = "h3"
        elif tag == "BLOCKQUOTE":
            style = "quote"
        elif tag == "LI":
            style = "li"
        runs = []
        walkRuns(kid, {"bold": False, "italic": False, "underline": False}, runs)
        blocks.push({"style": style, "runs": runs})
    Array.from(tmp.childNodes).forEach(_cbauyz_67)
    return blocks
# Plain headers: headers keep only a size and a weight. Saved in .kd files as {{plainheaders=true}} and in the page style (body.kd-plain-headers).
var KD_PLAIN_KEY = "writeout_plain_headers"
var kdPlainHeaders = False
try:
    kdPlainHeaders = localStorage.getItem(KD_PLAIN_KEY) == "1"
except Exception as e:
    pass
def kdApplyPlainHeaders(on, remember):
    kdPlainHeaders = not (not on)
    if document.body:
        document.body.classList.toggle("kd-plain-headers", kdPlainHeaders)
    if remember != False:
        try:
            localStorage.setItem(KD_PLAIN_KEY, "1" if kdPlainHeaders else "0")
        except Exception as e:
            pass
if document.body:
    kdApplyPlainHeaders(kdPlainHeaders, False)
else:
    def _cbauyz_69():
        kdApplyPlainHeaders(kdPlainHeaders, False)
    document.addEventListener("DOMContentLoaded", _cbauyz_69)
# Dark Document: the page itself turns dark ('on'), or dark with a slight tint of the current theme ('tint'). While it is on, Writeout also swaps in
# Dark Keydown (writeout/dark/*.css): the same Keydown styles, with their see-through fades turned white so chips look right on a dark page.
var KD_DARKDOC_KEY = "writeout_dark_doc"
var kdDarkDoc = "off"
try:
    kdDarkDoc = localStorage.getItem(KD_DARKDOC_KEY) or "off"
except Exception as e:
    pass
if (kdDarkDoc != "on") and (kdDarkDoc != "tint"):
    kdDarkDoc = "off"
def kdApplyDarkDoc(mode, remember):
    kdDarkDoc = mode if ((mode == "on") or (mode == "tint")) else "off"
    on = kdDarkDoc != "off"
    if document.body:
        document.body.classList.toggle("kd-dark-doc", on)
        document.body.classList.toggle("kd-dark-tint", kdDarkDoc == "tint")
    def _cbauyz_70(l):
        href = l.getAttribute("href") or ""
        if not regex("^(?:dark\\/)?(keydown|poolside-embed|annotate-hl)\\.css(?:\\?|$)", "").test(href):
            return
        if on and (not l.dataset.lightHref):
            l.dataset.lightHref = href
            l.setAttribute("href", "dark/" + href)
        elif (not on) and l.dataset.lightHref:
            l.setAttribute("href", l.dataset.lightHref)
            del l.dataset.lightHref
    document.querySelectorAll("link[rel=\"stylesheet\"]").forEach(_cbauyz_70)
    if remember != False:
        try:
            localStorage.setItem(KD_DARKDOC_KEY, kdDarkDoc)
        except Exception as e:
            pass
if document.body:
    kdApplyDarkDoc(kdDarkDoc, False)
else:
    def _cbauyz_71():
        kdApplyDarkDoc(kdDarkDoc, False)
    document.addEventListener("DOMContentLoaded", _cbauyz_71)
def kdKeydownPayload(html):
    currentTimestampString = new Date().toISOString()
    yamlConfigBlock = "---\n"
    yamlConfigBlock += "app: \"Writeout\"\n"
    yamlConfigBlock += "format: \"keydown-yaml-canvas\"\n"
    yamlConfigBlock += f"exported_at: \"{currentTimestampString}\"\n"
    yamlConfigBlock += f"page_size: \"{kdPageSizeId}\"\n"
    yamlConfigBlock += f"page_orientation: \"{kdPageOrient}\"\n"
    if kdDocPasswordHash:
        yamlConfigBlock += f"doc_password: \"{kdDocPasswordHash}\"\n"
    if kdPlainHeaders:
        yamlConfigBlock += "plain_headers: \"true\"\n"
    yamlConfigBlock += "---\n\n"
    return yamlConfigBlock + html
# The file's settings (app, page size, orientation, password), from the same front matter the old files used!
def kdFileMeta():
    meta = {}
    def _cbauyz_72(ln):
        m = ln.match(regex("^([A-Za-z][\\w.-]*):\\s*(.*)$", ""))
        if (not m) or (m[1] == "format"):
            return
        v = m[2].trim()
        try:
            v = JSON.parse(v)
        except Exception as e:
            pass
        meta[m[1]] = v
    kdKeydownPayload("").split("\n").forEach(_cbauyz_72)
    return meta
# Every tab's contents (the open tab straight from the page)!
def kdTabsForFile():
    def _cbauyz_73(t):
        return {"name": t.name, "html": canvasViewport.innerHTML if ((t.id == kdActiveTabId) and canvasViewport) else (t.html or "")}
    return kdTabs.map(_cbauyz_73)
# A file written as Keydown text: its tabs and settings come back, formatted again!
KD_TEXT_FILE = regex("^\\uFEFF?(?:---\\r?\\n(?:[^\\n]*\\n)*?format:\\s*\"keydown-text\"|\\{\\{(?:size|orientation|plainheaders)=)", "")
def kdLoadKeydownFile(text):
    def _cbauyz_74(doc):
        dm = doc.meta or {}
        kdApplyDocSettings(((((("page_size: \"" + dm.page_size) + "\"\n") if dm.page_size else "") + ((("page_orientation: \"" + dm.page_orientation) + "\"\n") if dm.page_orientation else "")) + ((("doc_password: \"" + dm.doc_password) + "\"\n") if dm.doc_password else "")) + ("plain_headers: \"true\"\n" if dm.plain_headers else ""))
        canvasViewport.innerHTML = kdRestoreTabs(doc.tabs)
        kdHydrateInteractions()
        kdRenderTabs()
        kdRenderOutline()
        if (typeof(autoSaveCanvasContent)) == "function":
            autoSaveCanvasContent()
    return kdDoc.fromFileText(text, "Main").then(_cbauyz_74)
# The file the Share panel's "Keep a file on this computer" writes and reads: this app's own format (a Keydown text file)
def _cbauyz_75():
    return kdDoc.toFileText(kdFileMeta(), kdTabsForFile())
def _cbauyz_76(text):
    return kdLoadKeydownFile(text)
window.radiiFileFormat = {"ext": ".kd", "mime": "text/plain", "make": _cbauyz_75, "load": _cbauyz_76}
def exportKeydownFile():
    if isExporting:
        return
    # Prevent double firing completely!
    isExporting = True
    @arrow
    def _cbauyz_77():
        isExporting = False
    setTimeout(_cbauyz_77, 500)
    playAeroClickSound(750, 0.12)
    try:
        const curTab = kdActiveTab() if ((typeof(kdActiveTab)) == "function") else None
        if curTab:
            curTab.html = canvasViewport.innerHTML
        if (typeof(kdSaveTabs)) == "function":
            kdSaveTabs()
    except Exception as e:
        pass
    # The file is the document as Keydown text: a short front matter, then the text itself (readable anywhere,
    # formatted again when it opens)! Every tab comes along, each after a ::tab{name="..."} line!
    completePayloadContent = kdDoc.toFileText(kdFileMeta(), kdTabsForFile()) if (window.kdDoc and kdDoc.toFileText) else (kdKeydownPayload(canvasViewport.innerHTML) + kdTabsFence())
    dataBlobPayload = new Blob([completePayloadContent], {"type": "text/plain;charset=utf-8"})
    kdDownloadBlob(dataBlobPayload, "canvas_snapshot.kd")
def exportTXTFile():
    playAeroClickSound(750, 0.12)
    autoSaveCanvasContent()
    text = (canvasViewport.innerText or canvasViewport.textContent) or ""
    kdDownloadBlob(new Blob([text], {"type": "text/plain;charset=utf-8"}), kdExportBaseName() + ".txt")
def exportPDFFile():
    closeDownloadMenu()
    printWriteoutPage()
def exportDOCXFile():
    playAeroClickSound(750, 0.12)
    autoSaveCanvasContent()
    bytes = kdBuildDOCX(canvasViewport.innerHTML)
    kdDownloadBlob(new Blob([bytes], {"type": "application/vnd.openxmlformats-officedocument.wordprocessingml.document"}), kdExportBaseName() + ".docx")
def exportODTFile():
    playAeroClickSound(750, 0.12)
    autoSaveCanvasContent()
    bytes = kdBuildODT(canvasViewport.innerHTML)
    kdDownloadBlob(new Blob([bytes], {"type": "application/vnd.oasis.opendocument.text"}), kdExportBaseName() + ".odt")
def exportEPUBFile():
    playAeroClickSound(750, 0.12)
    autoSaveCanvasContent()
    bytes = kdBuildEPUB(kdExportBaseName(), canvasViewport.innerHTML)
    kdDownloadBlob(new Blob([bytes], {"type": "application/epub+zip"}), kdExportBaseName() + ".epub")
def kdImageSVG(html, cssText, w, h):
    safeHtml = String(html).replace(regex("<(br|hr|input|img|link|meta|source|wbr)([^>]*?)>", "gi"), "<$1$2/>")
    return (((((((((((("<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"" + w) + "\" height=\"") + h) + "\">") + "<foreignObject x=\"0\" y=\"0\" width=\"100%\" height=\"100%\">") + "<div xmlns=\"http://www.w3.org/1999/xhtml\" style=\"width:") + w) + "px;background:#ffffff;\">") + "<style>") + (cssText or "")) + "</style>") + safeHtml) + "</div></foreignObject></svg>"
def kdCollectPageCSS():
    css = ""
    try:
        def _cbauyz_78(sheet):
            rules = None
            try:
                rules = sheet.cssRules
            except Exception as e:
                rules = None
            if not rules:
                return
            def _cbauyz_79(rule):
                try:
                    css += rule.cssText + "\n"
                except Exception as e:
                    pass
            Array.from(rules).forEach(_cbauyz_79)
        Array.from(document.styleSheets or []).forEach(_cbauyz_78)
    except Exception as e:
        pass
    return css
def kdB64Decode(b64):
    chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    clean = String(b64).replace(regex("[^A-Za-z0-9+/=]", "g"), "")
    bytes = []
    cfor let i = 0; i < clean.length; i += 4:
        const a = chars.indexOf(clean[i])
        const b = chars.indexOf(clean[i + 1])
        const c = 0 if (clean[i + 2] == "=") else chars.indexOf(clean[i + 2])
        const d = 0 if (clean[i + 3] == "=") else chars.indexOf(clean[i + 3])
        const n = (((a << 18) | (b << 12)) | (c << 6)) | d
        bytes.push((n >> 16) & 0xFF)
        if clean[i + 2] != "=":
            bytes.push((n >> 8) & 0xFF)
        if clean[i + 3] != "=":
            bytes.push(n & 0xFF)
    return new Uint8Array(bytes)
def kdDataURLToBlob(dataUrl):
    parts = String(dataUrl).split(",")
    return new Blob([kdB64Decode(parts[1] or "")], {"type": "image/jpeg"})
# --- True vector SVG export: rect/text/fill tags any vector editor parses!
# (JPEG keeps the foreignObject raster path; SVG gets real geometry!) ---
def kdFlattenColor(css):
    s = String(css or "").trim()
    hexed = s.match(regex("^#([0-9a-f]{3}|[0-9a-f]{6})$", "i"))
    if hexed:
        let h = hexed[1].toLowerCase()
        if h.length == 3:
            h = ((((h[0] + h[0]) + h[1]) + h[1]) + h[2]) + h[2]
        return "#" + h
    m = s.match(regex("^rgba?\\(\\s*(\\d+)\\s*,\\s*(\\d+)\\s*,\\s*(\\d+)\\s*(?:,\\s*([\\d.]+)\\s*)?\\)$", ""))
    if not m:
        return "#ffffff"
    a = 1 if (m[4] == undefined) else parseFloat(m[4])
    def _cbauyz_80(c):
        return Math.round((parseInt(c, 10) * a) + (255 * (1 - a)))
    mix = _cbauyz_80
    return "#" + ((((1 << 24) + (mix(m[1]) << 16)) + (mix(m[2]) << 8)) + mix(m[3])).toString(16).slice(1)
def kdVectorFont(el):
    f = {"family": "sans-serif", "size": 16, "weight": "normal", "style": "normal", "deco": "", "fill": "#000000"}
    try:
        const cs = window.getComputedStyle(el)
        if cs.fontFamily:
            f.family = cs.fontFamily.split(",")[0].replace(regex("['\"]", "g"), "").trim() or f.family
        if cs.fontSize:
            const px = parseFloat(cs.fontSize)
            if (not isNaN(px)) and (px > 0):
                f.size = px
        const wNum = parseInt(cs.fontWeight, 10)
        f.weight = ("bold" if (wNum >= 600) else "normal") if (not isNaN(wNum)) else (cs.fontWeight or "normal")
        if cs.fontStyle and (cs.fontStyle != "normal"):
            f.style = cs.fontStyle
        const td = ((cs.textDecorationLine or cs.textDecoration) or "").toLowerCase()
        if (td.indexOf("underline") != (-1)) and (td.indexOf("line-through") != (-1)):
            f.deco = "underline line-through"
        elif td.indexOf("underline") != (-1):
            f.deco = "underline"
        elif td.indexOf("line-through") != (-1):
            f.deco = "line-through"
        if cs.color:
            f.fill = kdFlattenColor(cs.color)
    except Exception as e:
        pass
    return f
def kdVectorMeasure(measCtx, text, f):
    if measCtx:
        try:
            measCtx.font = (((((f.style + " ") + f.weight) + " ") + f.size) + "px ") + f.family
            return measCtx.measureText(text).width
        except Exception as e:
            pass
    return (text.length * f.size) * 0.6
def kdVectorText(text, f, x, y):
    attrs = ((((("x=\"" + x.toFixed(1)) + "\" y=\"") + y.toFixed(1)) + "\" fill=\"") + f.fill) + "\""
    attrs += (((" font-family=\"" + kdEscapeXml(f.family)) + "\" font-size=\"") + f.size) + "\""
    attrs += (((" font-weight=\"" + f.weight) + "\" font-style=\"") + f.style) + "\""
    if f.deco:
        attrs += (" text-decoration=\"" + f.deco) + "\""
    return ((("<text " + attrs) + ">") + kdEscapeXml(text)) + "</text>"
var kdGradSeq = 0
def kdNextGradId():
    kdGradSeq += 1
    return "kdgrad" + kdGradSeq
# Split on top-level commas (never inside parens)!
def kdSplitTop(s):
    parts = []
    depth = 0
    cur = ""
    cfor let i = 0; i < s.length; i += 1:
        const ch = s[i]
        if ch == "(":
            depth += 1
        elif ch == ")":
            depth = Math.max(0, depth - 1)
        if (ch == ",") and (depth == 0):
            parts.push(cur)
            cur = ""
        else:
            cur += ch
    parts.push(cur)
    return parts
var kdNamedColors = {"aliceblue": "#f0f8ff", "antiquewhite": "#faebd7", "aqua": "#00ffff", "aquamarine": "#7fffd4", "azure": "#f0ffff", "beige": "#f5f5dc", "bisque": "#ffe4c4", "black": "#000000", "blanchedalmond": "#ffebcd", "blue": "#0000ff", "blueviolet": "#8a2be2", "brown": "#a52a2a", "burlywood": "#deb887", "cadetblue": "#5f9ea0", "chartreuse": "#7fff00", "chocolate": "#d2691e", "coral": "#ff7f50", "cornflowerblue": "#6495ed", "cornsilk": "#fff8dc", "crimson": "#dc143c", "cyan": "#00ffff", "darkblue": "#00008b", "darkcyan": "#008b8b", "darkgoldenrod": "#b8860b", "darkgray": "#a9a9a9", "darkgrey": "#a9a9a9", "darkgreen": "#006400", "darkkhaki": "#bdb76b", "darkmagenta": "#8b008b", "darkolivegreen": "#556b2f", "darkorange": "#ff8c00", "darkorchid": "#9932cc", "darkred": "#8b0000", "darksalmon": "#e9967a", "darkseagreen": "#8fbc8f", "darkslateblue": "#483d8b", "darkslategray": "#2f4f4f", "darkslategrey": "#2f4f4f", "darkturquoise": "#00ced1", "darkviolet": "#9400d3", "deeppink": "#ff1493", "deepskyblue": "#00bfff", "dimgray": "#696969", "dimgrey": "#696969", "dodgerblue": "#1e90ff", "firebrick": "#b22222", "floralwhite": "#fffaf0", "forestgreen": "#228b22", "fuchsia": "#ff00ff", "gainsboro": "#dcdcdc", "ghostwhite": "#f8f8ff", "gold": "#ffd700", "goldenrod": "#daa520", "gray": "#808080", "grey": "#808080", "green": "#008000", "greenyellow": "#adff2f", "honeydew": "#f0fff0", "hotpink": "#ff69b4", "indianred": "#cd5c5c", "indigo": "#4b0082", "ivory": "#fffff0", "khaki": "#f0e68c", "lavender": "#e6e6fa", "lavenderblush": "#fff0f5", "lawngreen": "#7cfc00", "lemonchiffon": "#fffacd", "lightblue": "#add8e6", "lightcoral": "#f08080", "lightcyan": "#e0ffff", "lightgoldenrodyellow": "#fafad2", "lightgray": "#d3d3d3", "lightgrey": "#d3d3d3", "lightgreen": "#90ee90", "lightpink": "#ffb6c1", "lightsalmon": "#ffa07a", "lightseagreen": "#20b2aa", "lightskyblue": "#87cefa", "lightslategray": "#778899", "lightslategrey": "#778899", "lightsteelblue": "#b0c4de", "lightyellow": "#ffffe0", "lime": "#00ff00", "limegreen": "#32cd32", "linen": "#faf0e6", "magenta": "#ff00ff", "maroon": "#800000", "mediumaquamarine": "#66cdaa", "mediumblue": "#0000cd", "mediumorchid": "#ba55d3", "mediumpurple": "#9370db", "mediumseagreen": "#3cb371", "mediumslateblue": "#7b68ee", "mediumspringgreen": "#00fa9a", "mediumturquoise": "#48d1cc", "mediumvioletred": "#c71585", "midnightblue": "#191970", "mintcream": "#f5fffa", "mistyrose": "#ffe4e1", "moccasin": "#ffe4b5", "navajowhite": "#ffdead", "navy": "#000080", "oldlace": "#fdf5e6", "olive": "#808000", "olivedrab": "#6b8e23", "orange": "#ffa500", "orangered": "#ff4500", "orchid": "#da70d6", "palegoldenrod": "#eee8aa", "palegreen": "#98fb98", "paleturquoise": "#afeeee", "palevioletred": "#db7093", "papayawhip": "#ffefd5", "peachpuff": "#ffdab9", "peru": "#cd853f", "pink": "#ffc0cb", "plum": "#dda0dd", "powderblue": "#b0e0e6", "purple": "#800080", "rebeccapurple": "#663399", "red": "#ff0000", "rosybrown": "#bc8f8f", "royalblue": "#4169e1", "saddlebrown": "#8b4513", "salmon": "#fa8072", "sandybrown": "#f4a460", "seagreen": "#2e8b57", "seashell": "#fff5ee", "sienna": "#a0522d", "silver": "#c0c0c0", "skyblue": "#87ceeb", "slateblue": "#6a5acd", "slategray": "#708090", "slategrey": "#708090", "snow": "#fffafa", "springgreen": "#00ff7f", "steelblue": "#4682b4", "tan": "#d2b48c", "teal": "#008080", "thistle": "#d8bfd8", "tomato": "#ff6347", "turquoise": "#40e0d0", "violet": "#ee82ee", "wheat": "#f5deb3", "white": "#ffffff", "whitesmoke": "#f5f5f5", "yellow": "#ffff00", "yellowgreen": "#9acd32"}
def kdHslToRgb(h, s, l):
    h = ((parseFloat(h) % 360) + 360) % 360
    s = Math.min(1, Math.max(0, parseFloat(s) / 100))
    l = Math.min(1, Math.max(0, parseFloat(l) / 100))
    c = (1 - Math.abs((2 * l) - 1)) * s
    x = c * (1 - Math.abs(((h / 60) % 2) - 1))
    m = l - (c / 2)
    r = 0
    gg = 0
    b = 0
    if h < 60:
        r = c
        gg = x
        b = 0
    elif h < 120:
        r = x
        gg = c
        b = 0
    elif h < 180:
        r = 0
        gg = c
        b = x
    elif h < 240:
        r = 0
        gg = x
        b = c
    elif h < 300:
        r = x
        gg = 0
        b = c
    else:
        r = c
        gg = 0
        b = x
    return [Math.round((r + m) * 255), Math.round((gg + m) * 255), Math.round((b + m) * 255)]
def kdParseColor(token):
    s = String(token or "").trim().toLowerCase()
    if s == "transparent":
        return {"hex": "transparent", "opacity": 0}
    if kdNamedColors[s]:
        return {"hex": kdNamedColors[s], "opacity": 1}
    m = s.match(regex("^#([0-9a-f]{3}|[0-9a-f]{4}|[0-9a-f]{6}|[0-9a-f]{8})$", ""))
    if m:
        let h = m[1]
        if h.length == 3:
            h = ((((h[0] + h[0]) + h[1]) + h[1]) + h[2]) + h[2]
        elif h.length == 4:
            h = ((((((h[0] + h[0]) + h[1]) + h[1]) + h[2]) + h[2]) + h[3]) + h[3]
        if h.length == 8:
            return {"hex": "#" + h.substring(0, 6), "opacity": Math.round((parseInt(h.substring(6, 8), 16) / 255) * 10000) / 10000}
        return {"hex": "#" + h, "opacity": 1}
    m = s.match(regex("^hsla?\\(\\s*(-?[\\d.]+)(deg|turn|rad|grad)?\\s*[,\\s]+\\s*(\\d+(?:\\.\\d+)?)%\\s*[,\\s]+\\s*(\\d+(?:\\.\\d+)?)%\\s*(?:[,\\/\\s]+\\s*([\\d.]+%|[\\d.]+)\\s*)?\\)$", ""))
    if m:
        let hue = parseFloat(m[1])
        const u = m[2] or "deg"
        if u == "turn":
            hue = hue * 360
        elif u == "rad":
            hue = (hue * 180) / Math.PI
        elif u == "grad":
            hue = hue * 0.9
        const rgb = kdHslToRgb(hue, m[3], m[4])
        let a = 1
        if m[5] != undefined:
            a = (parseFloat(m[5]) / 100) if (m[5].indexOf("%") != (-1)) else parseFloat(m[5])
        return {"hex": "#" + ((((1 << 24) + (rgb[0] << 16)) + (rgb[1] << 8)) + rgb[2]).toString(16).slice(1), "opacity": 1 if isNaN(a) else a}
    m = s.match(regex("^rgba?\\(\\s*(\\d+(?:\\.\\d+)?%|[\\d.]+)\\s*[,\\s]+\\s*(\\d+(?:\\.\\d+)?%|[\\d.]+)\\s*[,\\s]+\\s*(\\d+(?:\\.\\d+)?%|[\\d.]+)\\s*(?:[,\\/\\s]+\\s*([\\d.]+%|[\\d.]+)\\s*)?\\)$", ""))
    if not m:
        return None
    def _cbauyz_81(v):
        v = String(v)
        if v.indexOf("%") != (-1):
            return Math.round((parseFloat(v) * 255) / 100)
        return parseInt(v, 10)
    chan = _cbauyz_81
    let a = 1
    if m[4] != undefined:
        a = (parseFloat(m[4]) / 100) if (String(m[4]).indexOf("%") != (-1)) else parseFloat(m[4])
    return {"hex": "#" + ((((1 << 24) + (chan(m[1]) << 16)) + (chan(m[2]) << 8)) + chan(m[3])).toString(16).slice(1), "opacity": 1 if isNaN(a) else a}
def kdAngleVector(deg):
    rad = (parseFloat(deg) * Math.PI) / 180
    dx = Math.sin(rad)
    dy = -Math.cos(rad)
    def _cbauyz_82(v):
        return Math.round((v + Number.EPSILON) * 10000) / 10000
    r2 = _cbauyz_82
    return {"x1": r2(0.5 - (dx / 2)), "y1": r2(0.5 - (dy / 2)), "x2": r2(0.5 + (dx / 2)), "y2": r2(0.5 + (dy / 2))}
def kdDirectionVector(dir):
    d = String(dir or "").trim().toLowerCase().replace(regex("\\s+", "g"), " ")
    map = {"to top": [0.5, 1, 0.5, 0], "to bottom": [0.5, 0, 0.5, 1], "to left": [1, 0.5, 0, 0.5], "to right": [0, 0.5, 1, 0.5], "to top left": [1, 1, 0, 0], "to top right": [0, 1, 1, 0], "to bottom left": [1, 0, 0, 1], "to bottom right": [0, 0, 1, 1]}
    v = map[d] or map["to bottom"]
    return {"x1": v[0], "y1": v[1], "x2": v[2], "y2": v[3]}
def kdNormalizeStops(stops):
    def _cbauyz_83(s):
        return {"color": s.color, "opacity": s.opacity, "offset": s.offset}
    out = stops.map(_cbauyz_83)
    if not out.length:
        return out
    if (out[0].offset is null) or (out[0].offset == undefined):
        out[0].offset = 0
    if (out[out.length - 1].offset is null) or (out[out.length - 1].offset == undefined):
        out[out.length - 1].offset = 1
    runStart = 0
    cfor let i = 1; i < out.length; i += 1:
        if (out[i].offset is null) or (out[i].offset == undefined):
            continue
        const from_ = out[runStart].offset
        const to = out[i].offset
        const gap = i - runStart
        cfor let j = 1; j < gap; j += 1:
            out[runStart + j].offset = from_ + (((to - from_) * j) / gap)
        runStart = i
    return out
def kdPosToOffset(pos):
    pos = String(pos).trim()
    if pos.indexOf("%") != (-1):
        return parseFloat(pos) / 100
    return parseFloat(pos)
def kdParseStop(raw):
    s = String(raw or "").trim()
    if not s:
        return None
    # Double position: "color 0% 50%" -> hard stop pair!
    m2 = s.match(regex("^(.*\\S)\\s+(-?[\\d.]+%|-?[\\d.]+)\\s+(-?[\\d.]+%|-?[\\d.]+)$", ""))
    if m2 and kdParseColor(m2[1]):
        const c = kdParseColor(m2[1])
        return [{"color": c.hex, "opacity": c.opacity, "offset": kdPosToOffset(m2[2])}, {"color": c.hex, "opacity": c.opacity, "offset": kdPosToOffset(m2[3])}]
    colorPart = s
    offset = None
    m = s.match(regex("^(.*\\S)\\s+(-?[\\d.]+%|-?[\\d.]+)$", ""))
    if m and kdParseColor(m[1]):
        colorPart = m[1]
        offset = kdPosToOffset(m[2])
    const c = kdParseColor(colorPart)
    if not c:
        return None
    return {"color": c.hex, "opacity": c.opacity, "offset": offset}
def kdParseGradient(layer):
    s = String(layer or "").trim()
    m = s.match(regex("^(?:-webkit-|-moz-)?(repeating-)?(linear|radial)-gradient\\s*\\((.*)\\)$", "i"))
    if not m:
        return None
    repeating = not (not m[1])
    kind = m[2].toLowerCase()
    args = kdSplitTop(m[3])
    if not args.length:
        return None
    g = {"kind": kind, "repeating": repeating, "stops": []}
    stopArgs = args
    if kind == "linear":
        const first = (args[0] or "").trim()
        const ang = first.match(regex("^(-?[\\d.]+)(deg|turn|rad|grad)$", "i"))
        const toDir = first.match(regex("^to\\s+[a-z ]+$", "i"))
        if ang or toDir:
            let degVal = "180"
            if ang:
                const n = parseFloat(ang[1])
                const u = ang[2].toLowerCase()
                degVal = (n * 360) if (u == "turn") else (((n * 180) / Math.PI) if (u == "rad") else ((n * 0.9) if (u == "grad") else n))
            const v = kdAngleVector(degVal) if ang else kdDirectionVector(first)
            g.x1 = v.x1
            g.y1 = v.y1
            g.x2 = v.x2
            g.y2 = v.y2
            stopArgs = args.slice(1)
        else:
            g.x1 = 0.5
            g.y1 = 0
            g.x2 = 0.5
            g.y2 = 1
    else:
        g.cx = 0.5
        g.cy = 0.5
        g.r = 0.75
        const first = (args[0] or "").trim()
        const at = first.match(regex("^(?:circle|ellipse)?\\s*at\\s+([^\\s,]+)\\s+([^\\s,]+)", "i"))
        if at:
            def _cbauyz_84(v, fb):
                pm = String(v).match(regex("^(-?[\\d.]+)%$", ""))
                return (parseFloat(pm[1]) / 100) if pm else fb
            const px = _cbauyz_84
            g.cx = px(at[1], 0.5)
            g.cy = px(at[2], 0.5)
            stopArgs = args.slice(1)
        elif regex("^(circle|ellipse|closest-side|closest-corner|farthest-side|farthest-corner|contain|cover)", "i").test(first) and (not kdParseColor(first)):
            stopArgs = args.slice(1)
    def _cbauyz_85(raw):
        st = kdParseStop(raw)
        if not st:
            return
        if Array.isArray(st):
            def _cbauyz_86(one):
                g.stops.push(one)
            st.forEach(_cbauyz_86)
        else:
            g.stops.push(st)
    stopArgs.forEach(_cbauyz_85)
    if not g.stops.length:
        return None
    g.stops = kdNormalizeStops(g.stops)
    g.stops = kdResolveTransparentStops(g.stops)
    return g
# A bare `transparent` keyword carries NO hue! Worse: real browsers hand us the
# COMPUTED value -- `rgba(0, 0, 0, 0)`, transparent BLACK -- so the keyword never
# even reaches us in production! Either form drags the fade through muddy gray,
# so any fully-transparent stop WITHOUT its own hue inherits the nearest
# hue-carrying stop instead! (Explicit hues like rgba(255,0,0,0) keep theirs!)
def kdHueLess(st):
    if (not st) or (st.opacity != 0):
        return False
    return (st.color == "transparent") or (st.color == "#000000")
def kdResolveTransparentStops(stops):
    def _cbauyz_87(st, i):
        if not kdHueLess(st):
            return st
        hue = None
        cfor let d = 1; (d < stops.length) and (not hue); d += 1:
            const left = stops[i - d]
            if (left and left.color) and (not kdHueLess(left)):
                hue = None if (left.color == "transparent") else left.color
            if hue:
                break
            const right = stops[i + d]
            if (right and right.color) and (not kdHueLess(right)):
                hue = None if (right.color == "transparent") else right.color
        return {"color": hue or "#000000", "opacity": 0, "offset": st.offset}
    return stops.map(_cbauyz_87)
def kdGradientDef(g, id):
    parts = []
    if g.kind == "radial":
        parts.push(((((((((("<radialGradient id=\"" + id) + "\" gradientUnits=\"objectBoundingBox\" cx=\"") + g.cx) + "\" cy=\"") + g.cy) + "\" r=\"") + g.r) + "\"") + (" spreadMethod=\"repeat\"" if g.repeating else "")) + ">")
    else:
        parts.push(((((((((((("<linearGradient id=\"" + id) + "\" gradientUnits=\"objectBoundingBox\" x1=\"") + g.x1) + "\" y1=\"") + g.y1) + "\" x2=\"") + g.x2) + "\" y2=\"") + g.y2) + "\"") + (" spreadMethod=\"repeat\"" if g.repeating else "")) + ">")
    def _cbauyz_88(st):
        parts.push(((((("<stop offset=\"" + (+st.offset.toFixed(4))) + "\" stop-color=\"") + st.color) + "\"") + (((" stop-opacity=\"" + (+st.opacity.toFixed(4))) + "\"") if (st.opacity < 1) else "")) + "/>")
    g.stops.forEach(_cbauyz_88)
    parts.push("</radialGradient>" if (g.kind == "radial") else "</linearGradient>")
    return parts.join("")
# Element background as paint layers, back-to-front (base color last)!
def kdBackgroundFills(cs):
    fills = []
    layers = []
    try:
        layers = kdSplitTop(cs.backgroundImage or "")
    except Exception as e:
        layers = []
    cfor let i = layers.length - 1; i >= 0; i -= 1:
        const layer = layers[i].trim()
        if (not layer) or (layer.toLowerCase() == "none"):
            continue
        const g = kdParseGradient(layer)
        if g:
            fills.push({"kind": "gradient", "g": g})
    base = None
    try:
        base = kdParseColor(cs.backgroundColor)
    except Exception as e:
        pass
    if (base and (base.hex != "transparent")) and (not ((base.opacity == 1) and (base.hex == "#ffffff"))):
        fills.push({"kind": "solid", "color": base.hex, "opacity": base.opacity})
    return fills
def kdBorderOf(cs):
    try:
        const w = parseFloat(cs.borderTopWidth)
        const style = (cs.borderTopStyle or "").toLowerCase()
        if ((((not w) or isNaN(w)) or (style == "none")) or (style == "hidden")) or (not style):
            return None
        let c = kdParseColor(cs.borderTopColor) or {"hex": "#000000", "opacity": 1}
        if c.hex == "transparent":
            c = {"hex": "#000000", "opacity": 0}
        let dash = ""
        if style == "dotted":
            dash = "2,3"
        elif style == "dashed":
            dash = "8,5"
        return {"width": w, "color": c.hex, "opacity": c.opacity, "dash": dash}
    except Exception as e:
        return None
def kdCornerRadius(cs):
    try:
        const direct = parseFloat(cs.borderTopLeftRadius)
        if (not isNaN(direct)) and (direct > 0):
            return direct
        const m = String(cs.borderRadius or "").match(regex("(-?[\\d.]+)px", ""))
        if m:
            const v = parseFloat(m[1])
            if (not isNaN(v)) and (v > 0):
                return v
    except Exception as e:
        pass
    return 0
# Paint one element's box: stacked fills, stroke on top, rounded corners!
# (Box-shadows stay out: shadow rects only washed the chips out!)
def kdPaintBox(out, defs, el, box, forceBase):
    fills = []
    border = None
    rx = 0
    try:
        const cs = window.getComputedStyle(el)
        fills = kdBackgroundFills(cs)
        border = kdBorderOf(cs)
        rx = kdCornerRadius(cs)
    except Exception as e:
        pass
    if (not fills.length) and (not border):
        if not forceBase:
            return
        fills = [{"kind": "solid", "color": "#ffffff", "opacity": 1}]
    geom = ((((((("x=\"" + box.x.toFixed(1)) + "\" y=\"") + box.y.toFixed(1)) + "\" width=\"") + Math.max(0, box.w).toFixed(1)) + "\" height=\"") + Math.max(0, box.h).toFixed(1)) + "\""
    rxAttr = ((" rx=\"" + rx.toFixed(1)) + "\"") if rx else ""
    def _cbauyz_89(f, idx):
        top = idx == (fills.length - 1)
        stroke = ""
        if top and border:
            stroke = (((" stroke=\"" + border.color) + "\" stroke-width=\"") + border.width) + "\""
            if border.opacity < 1:
                stroke += (" stroke-opacity=\"" + (+border.opacity.toFixed(4))) + "\""
            if border.dash:
                stroke += (" stroke-dasharray=\"" + border.dash) + "\""
        if f.kind == "gradient":
            const id = kdNextGradId()
            defs.push(kdGradientDef(f.g, id))
            out.push((((((("<rect " + geom) + rxAttr) + " fill=\"url(#") + id) + ")\"") + stroke) + "/>")
        else:
            let fill = (" fill=\"" + f.color) + "\""
            if f.opacity < 1:
                fill += (" fill-opacity=\"" + (+f.opacity.toFixed(4))) + "\""
            out.push((((("<rect " + geom) + rxAttr) + fill) + stroke) + "/>")
    fills.forEach(_cbauyz_89)
def kdBuildVectorSVG():
    W = (canvasViewport.scrollWidth or canvasViewport.offsetWidth) or 900
    H = (canvasViewport.scrollHeight or canvasViewport.offsetHeight) or 600
    measCtx = None
    try:
        const mc = document.createElement("canvas")
        measCtx = mc.getContext("2d")
    except Exception as e:
        measCtx = None
    defs = []
    body = [((("<rect x=\"0\" y=\"0\" width=\"" + W) + "\" height=\"") + H) + "\" fill=\"#ffffff\"/>"]
    crect = None
    try:
        crect = canvasViewport.getBoundingClientRect()
    except Exception as e:
        pass
    def _cbauyz_90(r):
        if not crect:
            return {"x": r.left, "y": r.top, "w": r.width, "h": r.height}
        return {"x": r.left - crect.left, "y": r.top - crect.top, "w": r.width, "h": r.height}
    rel = _cbauyz_90
    def _cbauyz_91(el):
        try:
            if (typeof(el.getBoundingClientRect)) != "function":
                return None
            return rel(el.getBoundingClientRect())
        except Exception as e:
            return None
    boxOf = _cbauyz_91
    def _cbauyz_92(block):
        if (not block) or (block.nodeType != 1):
            return
        bb = boxOf(block)
        if bb:
            kdPaintBox(body, defs, block, bb, True)
        # Inline highlights + nested boxes: paint every descendant with its own fill/border!
        kids = []
        try:
            kids = Array.from(block.querySelectorAll("*"))
        except Exception as e:
            kids = []
        def _cbauyz_93(el):
            b = boxOf(el)
            if ((not b) or (b.w <= 0)) or (b.h <= 0):
                return
            kdPaintBox(body, defs, el, b, False)
        kids.forEach(_cbauyz_93)
        estX = bb.x if bb else 0
        estY = bb.y if bb else 0
        texts = []
        js(r"""(function walk(node) {
            if (node.nodeType === 3) {
                if (node.nodeValue) texts.push(node);
                return;
            }
            if (node.nodeType !== 1) return;
            Array.from(node.childNodes).forEach(walk);
        })(block);""")
        def _cbauyz_94(tn):
            parent = tn.parentElement or block
            f = kdVectorFont(parent)
            boxes = []
            try:
                const rr = document.createRange()
                rr.selectNode(tn)
                boxes = Array.from(rr.getClientRects())
            except Exception as e:
                boxes = []
            if boxes.length:
                def _cbauyz_95(b):
                    lb = rel(b)
                    body.push(kdVectorText(tn.nodeValue, f, lb.x, (lb.y + lb.h) - (f.size * 0.2)))
                boxes.forEach(_cbauyz_95)
            else:
                const wdt = kdVectorMeasure(measCtx, tn.nodeValue, f)
                body.push(kdVectorText(tn.nodeValue, f, estX, estY + (f.size * 0.8)))
                estX += wdt
        texts.forEach(_cbauyz_94)
    Array.from(canvasViewport.children).forEach(_cbauyz_92)
    head = ((("<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"" + W) + "\" height=\"") + H) + "\">"
    defStr = (("<defs>" + defs.join("")) + "</defs>") if defs.length else ""
    return ((head + defStr) + body.join("")) + "</svg>"
def kdRenderImage(svgText, w, h, onDone):
    img = None
    try:
        img = new window.Image()
    except Exception as e:
        onDone(None)
        return
    def _cbauyz_96():
        try:
            const c = document.createElement("canvas")
            c.width = w
            c.height = h
            const ctx = c.getContext("2d")
            if not ctx:
                onDone(None)
                return
            ctx.fillStyle = "#ffffff"
            ctx.fillRect(0, 0, w, h)
            ctx.drawImage(img, 0, 0, w, h)
            onDone(c.toDataURL("image/jpeg", 0.92))
        except Exception as e:
            onDone(None)
    img.onload = _cbauyz_96
    def _cbauyz_97():
        onDone(None)
    img.onerror = _cbauyz_97
    try:
        img.src = "data:image/svg+xml;charset=utf-8," + encodeURIComponent(svgText)
    except Exception as e:
        onDone(None)
def exportJPEGFile():
    playAeroClickSound(750, 0.12)
    autoSaveCanvasContent()
    w = (canvasViewport.scrollWidth or canvasViewport.offsetWidth) or 900
    h = (canvasViewport.scrollHeight or canvasViewport.offsetHeight) or 600
    svg = kdImageSVG(canvasViewport.innerHTML, kdCollectPageCSS(), w, h)
    name = kdExportBaseName() + ".jpg"
    def _cbauyz_98(dataUrl):
        if not dataUrl:
            try:
                alert("JPEG export needs a browser with image rendering!")
            except Exception as e:
                pass
            return
        kdDownloadBlob(kdDataURLToBlob(dataUrl), name)
    kdRenderImage(svg, w, h, _cbauyz_98)
def exportSVGFile():
    playAeroClickSound(750, 0.12)
    autoSaveCanvasContent()
    svg = kdBuildVectorSVG()
    kdDownloadBlob(new Blob([svg], {"type": "image/svg+xml;charset=utf-8"}), kdExportBaseName() + ".svg")
def exportWebFile():
    playAeroClickSound(750, 0.12)
    autoSaveCanvasContent()
    title = kdExportBaseName()
    html = canvasViewport.innerHTML
    def _cbauyz_99(cssText):
        bytes = kdBuildWeb(title, html, cssText)
        kdDownloadBlob(new Blob([bytes], {"type": "application/zip"}), title + "-web.zip")
    finish = _cbauyz_99
    try:
        if (typeof(fetch)) == "function":
            Promise.all([fetch("keydown.css").then(lambda r: r.text() if r.ok else "").catch(lambda: ""), fetch("style.css").then(lambda r: r.text() if r.ok else "").catch(lambda: "")]).then(lambda parts: finish((("/* keydown.css */\n" + parts[0]) + "\n/* style.css */\n") + parts[1])).catch(lambda: finish("/* styles unavailable offline */\n"))
        else:
            finish("/* styles unavailable offline */\n")
    except Exception as e:
        finish("/* styles unavailable offline */\n")
def kdBuildDOCX(html):
    blocks = kdCanvasBlocks(html)
    def _cbauyz_100(s):
        if s == "h1":
            return "Heading1"
        if s == "h2":
            return "Heading2"
        if s == "h3":
            return "Heading3"
        if s == "li":
            return "ListParagraph"
        return "Normal"
    styleFor = _cbauyz_100
    paras = ""
    def _cbauyz_101(b):
        runs = ""
        def _cbauyz_102(r):
            rPr = ""
            if (r.bold or r.italic) or r.underline:
                rPr = ((("<w:rPr>" + ("<w:b/>" if r.bold else "")) + ("<w:i/>" if r.italic else "")) + ("<w:u w:val=\"single\"/>" if r.underline else "")) + "</w:rPr>"
            runs += ((("<w:r>" + rPr) + "<w:t xml:space=\"preserve\">") + kdEscapeXml(r.text)) + "</w:t></w:r>"
        b.runs.forEach(_cbauyz_102)
        if not runs:
            runs = "<w:r><w:t xml:space=\"preserve\"></w:t></w:r>"
        paras += ((("<w:p><w:pPr><w:pStyle w:val=\"" + styleFor(b.style)) + "\"/></w:pPr>") + runs) + "</w:p>"
    blocks.forEach(_cbauyz_101)
    if not paras:
        paras = "<w:p><w:pPr><w:pStyle w:val=\"Normal\"/></w:pPr><w:r><w:t xml:space=\"preserve\"></w:t></w:r></w:p>"
    contentTypes = (((("<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"yes\"?>" + "<Types xmlns=\"http://schemas.openxmlformats.org/package/2006/content-types\">") + "<Default Extension=\"rels\" ContentType=\"application/vnd.openxmlformats-package.relationships+xml\"/>") + "<Default Extension=\"xml\" ContentType=\"application/xml\"/>") + "<Override PartName=\"/word/document.xml\" ContentType=\"application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml\"/>") + "</Types>"
    rels = (("<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"yes\"?>" + "<Relationships xmlns=\"http://schemas.openxmlformats.org/package/2006/relationships\">") + "<Relationship Id=\"rId1\" Type=\"http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument\" Target=\"word/document.xml\"/>") + "</Relationships>"
    doc = (("<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"yes\"?>" + "<w:document xmlns:w=\"http://schemas.openxmlformats.org/wordprocessingml/2006/main\"><w:body>") + paras) + "<w:sectPr><w:pgSz w:w=\"12240\" w:h=\"15840\"/></w:sectPr></w:body></w:document>"
    return kdBuildZip([{"name": "[Content_Types].xml", "data": contentTypes}, {"name": "_rels/.rels", "data": rels}, {"name": "word/document.xml", "data": doc}])
def kdBuildODT(html):
    blocks = kdCanvasBlocks(html)
    def _cbauyz_103(b):
        inner = ""
        def _cbauyz_104(r):
            t = kdEscapeXml(r.text)
            if r.italic:
                t = ("<text:span text:style-name=\"I\">" + t) + "</text:span>"
            if r.bold:
                t = ("<text:span text:style-name=\"B\">" + t) + "</text:span>"
            if r.underline:
                t = ("<text:span text:style-name=\"U\">" + t) + "</text:span>"
            return t
        emitRun = _cbauyz_104
        def _cbauyz_105(r):
            inner += emitRun(r)
        b.runs.forEach(_cbauyz_105)
        if not inner:
            inner = ""
        if b.style == "h1":
            return ("<text:h text:outline-level=\"1\">" + inner) + "</text:h>"
        if b.style == "h2":
            return ("<text:h text:outline-level=\"2\">" + inner) + "</text:h>"
        if b.style == "h3":
            return ("<text:h text:outline-level=\"3\">" + inner) + "</text:h>"
        if b.style == "li":
            return ("<text:list><text:list-item><text:p>" + inner) + "</text:p></text:list-item></text:list>"
        return ("<text:p>" + inner) + "</text:p>"
    paraFor = _cbauyz_103
    body = ""
    def _cbauyz_106(b):
        body += paraFor(b)
    blocks.forEach(_cbauyz_106)
    if not body:
        body = "<text:p/>"
    content = ((((((((((("<?xml version=\"1.0\" encoding=\"UTF-8\"?>" + "<office:document-content xmlns:office=\"urn:oasis:names:tc:opendocument:xmlns:office:1.0\" ") + "xmlns:text=\"urn:oasis:names:tc:opendocument:xmlns:text:1.0\" ") + "xmlns:fo=\"urn:oasis:names:tc:opendocument:xmlns:xsl-fo-compatible:1.0\" ") + "xmlns:style=\"urn:oasis:names:tc:opendocument:xmlns:style:1.0\" office:version=\"1.2\">") + "<office:automatic-styles>") + "<style:style style:name=\"B\" style:family=\"text\"><style:text-properties fo:font-weight=\"bold\"/></style:style>") + "<style:style style:name=\"I\" style:family=\"text\"><style:text-properties fo:font-style=\"italic\"/></style:style>") + "<style:style style:name=\"U\" style:family=\"text\"><style:text-properties style:text-underline-style=\"solid\"/></style:style>") + "</office:automatic-styles>") + "<office:body><office:text>") + body) + "</office:text></office:body></office:document-content>"
    styles = ("<?xml version=\"1.0\" encoding=\"UTF-8\"?>" + "<office:document-styles xmlns:office=\"urn:oasis:names:tc:opendocument:xmlns:office:1.0\" office:version=\"1.2\">") + "<office:styles></office:styles></office:document-styles>"
    manifest = (((("<?xml version=\"1.0\" encoding=\"UTF-8\"?>" + "<manifest:manifest xmlns:manifest=\"urn:oasis:names:tc:opendocument:xmlns:manifest:1.0\">") + "<manifest:file-entry manifest:full-path=\"/\" manifest:media-type=\"application/vnd.oasis.opendocument.text\"/>") + "<manifest:file-entry manifest:full-path=\"content.xml\" manifest:media-type=\"text/xml\"/>") + "<manifest:file-entry manifest:full-path=\"styles.xml\" manifest:media-type=\"text/xml\"/>") + "</manifest:manifest>"
    return kdBuildZip([{"name": "mimetype", "data": "application/vnd.oasis.opendocument.text"}, {"name": "content.xml", "data": content}, {"name": "styles.xml", "data": styles}, {"name": "META-INF/manifest.xml", "data": manifest}])
def kdBuildEPUB(title, html):
    blocks = kdCanvasBlocks(html)
    def _cbauyz_107(s):
        if s == "h1":
            return "h1"
        if s == "h2":
            return "h2"
        if s == "h3":
            return "h3"
        if s == "quote":
            return "blockquote"
        if s == "li":
            return "li"
        return "p"
    tagFor = _cbauyz_107
    body = ""
    openList = False
    def _cbauyz_108(b):
        tag = tagFor(b.style)
        if (tag == "li") and (not openList):
            body += "<ul>"
            openList = True
        if (tag != "li") and openList:
            body += "</ul>"
            openList = False
        inner = ""
        def _cbauyz_109(r):
            t = kdEscapeXml(r.text)
            if r.underline:
                t = ("<u>" + t) + "</u>"
            if r.italic:
                t = ("<em>" + t) + "</em>"
            if r.bold:
                t = ("<strong>" + t) + "</strong>"
            inner += t
        b.runs.forEach(_cbauyz_109)
        body += ((((("<" + tag) + ">") + inner) + "</") + tag) + ">"
    blocks.forEach(_cbauyz_108)
    if openList:
        body += "</ul>"
    if not body:
        body = "<p></p>"
    safeTitle = kdEscapeXml(title or "writeout")
    chapter = (((((("<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" + "<!DOCTYPE html>\n<html xmlns=\"http://www.w3.org/1999/xhtml\"><head><title>") + safeTitle) + "</title>") + "<style>body{font-family:sans-serif;line-height:1.6;}blockquote{border-left:3px solid #888;margin:1em 0;padding:.5em 1em;color:#555;}</style>") + "</head><body>") + body) + "</body></html>"
    container = ("<?xml version=\"1.0\" encoding=\"UTF-8\"?>" + "<container version=\"1.0\" xmlns=\"urn:oasis:names:tc:opendocument:xmlns:container\">") + "<rootfiles><rootfile full-path=\"OEBPS/content.opf\" media-type=\"application/oebps-package+xml\"/></rootfiles></container>"
    opf = ((((((((("<?xml version=\"1.0\" encoding=\"UTF-8\"?>" + "<package version=\"3.0\" unique-identifier=\"wid\" xmlns=\"http://www.idpf.org/2007/opf\">") + "<metadata xmlns:dc=\"http://purl.org/dc/elements/1.1/\">") + "<dc:title>") + safeTitle) + "</dc:title><dc:language>en</dc:language>") + "<dc:identifier id=\"wid\">writeout-export</dc:identifier>") + "<meta property=\"dcterms:modified\">2024-01-01T00:00:00Z</meta></metadata>") + "<manifest><item id=\"chapter\" href=\"chapter.xhtml\" media-type=\"application/xhtml+xml\"/>") + "<item id=\"nav\" href=\"nav.xhtml\" media-type=\"application/xhtml+xml\" properties=\"nav\"/></manifest>") + "<spine><itemref idref=\"chapter\"/></spine></package>"
    nav = (((("<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" + "<!DOCTYPE html>\n<html xmlns=\"http://www.w3.org/1999/xhtml\" xmlns:epub=\"http://www.idpf.org/2007/ops\">") + "<head><title>Contents</title></head><body><nav epub:type=\"toc\"><ol>") + "<li><a href=\"chapter.xhtml\">") + safeTitle) + "</a></li></ol></nav></body></html>"
    return kdBuildZip([{"name": "mimetype", "data": "application/epub+zip"}, {"name": "META-INF/container.xml", "data": container}, {"name": "OEBPS/content.opf", "data": opf}, {"name": "OEBPS/nav.xhtml", "data": nav}, {"name": "OEBPS/chapter.xhtml", "data": chapter}])
def kdBuildWeb(title, html, cssText):
    safeTitle = kdEscapeXml(title or "writeout")
    page = ((((((((("<!DOCTYPE html>\n<html lang=\"en\">\n<head>\n<meta charset=\"UTF-8\" />\n" + "<meta name=\"viewport\" content=\"width=device-width, initial-scale=1.0\" />\n") + "<title>") + safeTitle) + "</title>\n<link rel=\"stylesheet\" href=\"styles.css\" />\n</head>\n") + "<body>\n<main class=\"writeout-export\">\n<h1>") + safeTitle) + "</h1>\n") + "<div id=\"wysiwyg-canvas\">\n") + html) + "\n</div>\n</main>\n</body>\n</html>"
    return kdBuildZip([{"name": "index.html", "data": page}, {"name": "styles.css", "data": cssText or "/* styles unavailable */\n"}])
# --- Download popup menu wiring ---
downloadMenuWired = False
def toggleDownloadMenu(e):
    if e:
        e.stopPropagation()
    menu = document.getElementById("download-menu")
    if not menu:
        return
    isOpen = menu.style.display != "none"
    menu.style.display = "none" if isOpen else "block"
    if (not isOpen) and (not downloadMenuWired):
        downloadMenuWired = True
        def _cbauyz_110(ev):
            m = document.getElementById("download-menu")
            b = document.getElementById("download-menu-btn")
            if (not m) or (m.style.display == "none"):
                return
            if m.contains(ev.target) or (b and b.contains(ev.target)):
                return
            m.style.display = "none"
        document.addEventListener("click", _cbauyz_110)
        def _cbauyz_111(ev):
            if ev.key == "Escape":
                closeDownloadMenu()
        document.addEventListener("keydown", _cbauyz_111)
def closeDownloadMenu():
    menu = document.getElementById("download-menu")
    if menu:
        menu.style.display = "none"
# ==========================================
# INSERT MENU (top format bar!)
# ==========================================
var insertMenuWired = False
def toggleInsertMenu(e):
    if e:
        e.stopPropagation()
    menu = document.getElementById("insert-menu-popup")
    if not menu:
        return
    isOpen = menu.style.display != "none"
    menu.style.display = "none" if isOpen else "block"
    if (not isOpen) and (not insertMenuWired):
        insertMenuWired = True
        def _cbauyz_112(ev):
            m = document.getElementById("insert-menu-popup")
            b = document.getElementById("insert-menu-btn")
            if (not m) or (m.style.display == "none"):
                return
            if m.contains(ev.target) or (b and b.contains(ev.target)):
                return
            m.style.display = "none"
        document.addEventListener("click", _cbauyz_112)
        def _cbauyz_113(ev):
            if ev.key == "Escape":
                closeInsertMenu()
        document.addEventListener("keydown", _cbauyz_113)
def closeInsertMenu():
    menu = document.getElementById("insert-menu-popup")
    if menu:
        menu.style.display = "none"
# Drop one node at the caret (ranged selections collapse to the end first)!
# One divider design everywhere (menu + typed share it)!
# The divider styles (::divider{poolside} and friends): Insert > Divider lists them!
KD_DIVIDER_STYLES = [["aqua", "Aqua (original)"], ["poolside", "Poolside"], ["dual", "Dual"], ["notched", "Notched"], ["wavy", "Wavy"], ["dotted", "Dotted"], ["dashed", "Dashed"], ["zigzag", "Zigzag"], ["glow", "Glow"], ["ruler", "Ruler"], ["stitched", "Stitched"], ["bubbles", "Bubbles"], ["scallop", "Scallop"], ["neon", "Neon"], ["arrows", "Arrows"], ["fade", "Fade"], ["swallow", "Swallowtail"], ["triple", "Triple notch"], ["stepped", "Stepped"], ["crest", "Crest"], ["ticket", "Ticket"], ["gel", "Gel"], ["glass", "Glass"], ["rim", "Rim"]]
def kdBuildDivider(style):
    if ((style and (style != "aqua")) and window.kdDoc) and ((typeof(window.kdDoc.blockFromLine)) == "function"):
        const t = document.createElement("template")
        t.innerHTML = window.kdDoc.blockFromLine(("::divider{" + style) + "}") or ""
        if t.content.firstElementChild:
            return t.content.firstElementChild
    div = document.createElement("div")
    div.className = "aero-liquid-divider"
    div.setAttribute("contenteditable", "false")
    return div
# A page break: a line of its own in the document, and what comes after it starts on a new page!
def kdBuildPageBreak():
    t = document.createElement("template")
    t.innerHTML = (kdDoc.blockFromLine("::pagebreak") or "") if (window.kdDoc and kdDoc.blockFromLine) else ""
    if t.content.firstElementChild:
        return t.content.firstElementChild
    div = document.createElement("div")
    div.className = "kd-pagebreak"
    div.setAttribute("contenteditable", "false")
    div.innerHTML = "<span>Page break</span>"
    return div
# Puts a page break at the caret, always between two lines of the document (a line is split in two if the caret is inside it),
# leaves the caret on the line after it, and returns that line
def kdInsertPageBreak():
    if ((typeof(canvas)) == "undefined") or (not canvas):
        return None
    node = kdBuildPageBreak()
    sel = window.getSelection()
    range = sel.getRangeAt(0) if (sel.rangeCount and canvas.contains(sel.anchorNode)) else None
    @arrow
    def _cbauyz_114(el):
        if (el and (not el.textContent.replace(regex("[\\u200B\\s]", "g"), ""))) and (not el.querySelector("br, img, svg, input, table, video, audio")):
            el.appendChild(document.createElement("br"))
    withBr = _cbauyz_114
    top = None
    tail = None
    if not range:
        canvas.appendChild(node)
    else:
        if not sel.isCollapsed:
            range.collapse(False)
        top = range.startContainer
        while top and (top.parentNode != canvas):
            top = top.parentNode
        if (not top) or (top == canvas):
            range.insertNode(node)
        elif regex("^(DIV|P|H1|H2|H3|H4|H5|H6|UL|OL|BLOCKQUOTE)$", "").test(top.tagName):
            const rest = document.createRange()
            rest.setStart(range.startContainer, range.startOffset)
            rest.setEnd(top, top.childNodes.length)
            tail = top.cloneNode(False)
            # the rest of the line moves to a copy of it, after the break
            tail.removeAttribute("id")
            tail.appendChild(rest.extractContents())
            canvas.insertBefore(node, top.nextSibling)
            canvas.insertBefore(tail, node.nextSibling)
            withBr(top)
        else:
            canvas.insertBefore(node, top.nextSibling)
        # a table, picture, code box...: the break goes right after it
    next = node.nextElementSibling
    if not next:
        next = document.createElement("div")
        next.innerHTML = "<br>"
        canvas.appendChild(next)
    elif next == tail:
        withBr(tail)
    try:
        const caret = document.createRange()
        caret.setStart(next, 0)
        caret.collapse(True)
        sel.removeAllRanges()
        sel.addRange(caret)
    except Exception as e:
        pass
    if (typeof(autoSaveCanvasContent)) == "function":
        autoSaveCanvasContent()
    return next
# Takes away the page break the caret is touching (true when there was one)
def kdRemovePageBreakAtCaret(backward):
    if ((typeof(canvas)) == "undefined") or (not canvas):
        return False
    sel = window.getSelection()
    if (not sel.rangeCount) or (not canvas.contains(sel.anchorNode)):
        return False
    r = sel.getRangeAt(0)
    pb = None
    if not r.collapsed:
        # the break itself is selected (clicked)
        if ((r.startContainer == canvas) and (r.endContainer == canvas)) and ((r.endOffset - r.startOffset) == 1):
            const n = canvas.childNodes[r.startOffset]
            if (n and n.classList) and n.classList.contains("kd-pagebreak"):
                pb = n
    else:
        let block = r.startContainer
        while block and (block.parentNode != canvas):
            block = block.parentNode
        if (not block) or (block == canvas):
            return False
        const empty = lambda range: (not range.cloneContents().textContent.replace(regex("[\\u200B\\s]", "g"), "")) and (not range.cloneContents().querySelector("img, svg, input, video, audio, table, .kd-math"))
        if backward:
            const before = document.createRange()
            before.setStart(block, 0)
            before.setEnd(r.startContainer, r.startOffset)
            const prev = block.previousElementSibling
            if (prev and prev.classList.contains("kd-pagebreak")) and empty(before):
                pb = prev
        else:
            const after = document.createRange()
            after.setStart(r.startContainer, r.startOffset)
            after.setEnd(block, block.childNodes.length)
            const next = block.nextElementSibling
            if (next and next.classList.contains("kd-pagebreak")) and empty(after):
                pb = next
    if not pb:
        return False
    pb.remove()
    if (typeof(autoSaveCanvasContent)) == "function":
        autoSaveCanvasContent()
    return True
def fmtInsertNodeAtCaret(node):
    if (((typeof(canvas)) == "undefined") or (not canvas)) or (not node):
        return False
    sel = window.getSelection()
    if (not sel.rangeCount) or (not canvas.contains(sel.anchorNode)):
        return False
    try:
        const range = sel.getRangeAt(0)
        if not sel.isCollapsed:
            range.collapse(False)
        range.insertNode(node)
        # Splitting leaves empty husks around the insert -- sweep them!
        try:
            const prev = node.previousSibling
            if (prev and (prev.nodeType == 3)) and (prev.nodeValue == ""):
                prev.remove()
            const next = node.nextSibling
            if (next and (next.nodeType == 3)) and (next.nodeValue == ""):
                next.remove()
        except Exception as e:
            pass
        const caret = document.createRange()
        caret.setStartAfter(node)
        caret.collapse(True)
        sel.removeAllRanges()
        sel.addRange(caret)
        if (typeof(autoSaveCanvasContent)) == "function":
            autoSaveCanvasContent()
        return True
    except Exception as e:
        return False
def fmtInsertTextAtCaret(text):
    return fmtInsertNodeAtCaret(document.createTextNode(String(text)))
def runInsertKind(kind):
    closeInsertMenu()
    # a table: the Insert Table dialog (a new one, or one from Imbuer) from radii-table.js!
    if kind == "table":
        if (window.RadiiTable and ((typeof(canvas)) != "undefined")) and canvas:
            window.RadiiTable.insertIntoEditor(canvas)
        return
    if ((typeof(canvas)) == "undefined") or (not canvas):
        return
    playAeroClickSound(700, 0.08)
    # Snapshot the range: focusing the canvas may nudge the caret!
    saved = None
    try:
        const sel = window.getSelection()
        if sel.rangeCount and canvas.contains(sel.anchorNode):
            saved = sel.getRangeAt(0).cloneRange()
    except Exception as e:
        pass
    try:
        canvas.focus()
    except Exception as e:
        pass
    try:
        if saved:
            const sel = window.getSelection()
            sel.removeAllRanges()
            sel.addRange(saved)
    except Exception as e:
        pass
    if kind == "timestamp":
        fmtInsertTextAtCaret(new Date().toLocaleString())
    elif kind == "date":
        fmtInsertTextAtCaret(new Date().toLocaleDateString())
    elif kind == "pagebreak":
        kdInsertPageBreak()
    elif (kind == "divider") or (kind.indexOf("divider:") == 0):
        # Dividers render at the caret -- or the very end with no selection! (divider:wavy picks a style)
        const dividerStyle = kind.split(":")[1] if (kind.indexOf(":") > 0) else ""
        if not fmtInsertNodeAtCaret(kdBuildDivider(dividerStyle)):
            const node = kdBuildDivider(dividerStyle)
            canvas.appendChild(node)
            try:
                const caret = document.createRange()
                caret.setStartAfter(node)
                caret.collapse(True)
                const sel = window.getSelection()
                sel.removeAllRanges()
                sel.addRange(caret)
            except Exception as e:
                pass
            if (typeof(autoSaveCanvasContent)) == "function":
                autoSaveCanvasContent()
    elif kind.indexOf("pagenums:") == 0:
        # pagenums:roman puts a page number marker at the caret: the numbers change from the page it sits on
        const t = document.createElement("template")
        t.innerHTML = (kdDoc.blockFromLine(("::pagenumbers{" + kind.slice(9)) + "|1}") or "") if (window.kdDoc and kdDoc.blockFromLine) else ""
        const node = t.content.firstElementChild
        if node and (not fmtInsertNodeAtCaret(node)):
            canvas.appendChild(node)
        if (typeof(autoSaveCanvasContent)) == "function":
            autoSaveCanvasContent()
    elif kind.indexOf("blank:") == 0:
        # blank:lines gives an empty practice box with ruled lines (box, dashed, lines, grid, dots)
        const t = document.createElement("template")
        t.innerHTML = (kdDoc.blockFromLine(("::blank{" + kind.slice(6)) + "|4}") or "") if (window.kdDoc and kdDoc.blockFromLine) else ""
        const node = t.content.firstElementChild
        if node and (not fmtInsertNodeAtCaret(node)):
            canvas.appendChild(node)
        if (typeof(autoSaveCanvasContent)) == "function":
            autoSaveCanvasContent()
    elif kind == "image":
        const picker = document.getElementById("insert-image-input")
        if picker:
            picker.click()
    elif kind == "file":
        const picker = document.getElementById("insert-file-input")
        if picker:
            picker.click()
    elif kind == "link":
        let url = None
        try:
            url = window.prompt("Link URL:", "https://") if ((typeof(window.prompt)) == "function") else None
        except Exception as e:
            url = None
        if not url:
            return
        if not regex("^https?:\\/\\/", "i").test(url):
            url = "https://" + url
        const a = document.createElement("a")
        a.href = url
        a.textContent = url
        a.target = "_blank"
        fmtInsertNodeAtCaret(a)
def fmtFileSize(bytes):
    n = Number(bytes) or 0
    if n < 1024:
        return n + " B"
    if n < (1024 * 1024):
        return (Math.round(n / 102.4) / 10) + " KB"
    return (Math.round(n / 104857.6) / 10) + " MB"
def fmtFileStem(name):
    s = String(name or "file")
    m = s.match(regex("^(.*)(\\.[a-z0-9]{1,8})$", "i"))
    return {"stem": (m[1] or s) if m else s, "ext": m[2] if m else ""}
def fmtFileExt(name, type):
    m = String(name or "").match(regex("\\.([a-z0-9]{1,8})$", "i"))
    ext = m[1].toUpperCase() if m else ""
    if ext and type:
        return (ext + " · ") + type
    return (ext or type) or "file"
# Uploaded-file pill (bytes ride along in attributes so reloads keep working)!
def fmtInsertFileChip(name, type, size, dataUrl):
    if not dataUrl:
        return False
    chip = document.createElement("span")
    chip.className = "file-chip"
    chip.setAttribute("spellcheck", "false")
    chip.setAttribute("contenteditable", "false")
    chip.setAttribute("data-filename", name or "file")
    chip.setAttribute("data-filetype", type or "")
    chip.setAttribute("data-filesize", String(size or 0))
    chip.setAttribute("data-filedata", dataUrl)
    ico = document.createElement("span")
    ico.innerHTML = "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 24 24\"><path d=\"M0 0h24v24H0z\" fill=\"none\" /><path d=\"M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8zM14 2v6h6\" fill=\"none\" stroke=\"currentColor\" stroke-linecap=\"round\" stroke-linejoin=\"round\" stroke-width=\"2\" /></svg>"
    nm = document.createElement("span")
    nm.className = "file-chip-name"
    nm.textContent = fmtFileStem(name or "file").stem
    chip.appendChild(ico)
    chip.appendChild(nm)
    return fmtInsertNodeAtCaret(chip)
var fmtFileChipData = None
def fmtOpenFileChip(chip, x, y):
    if not chip:
        return False
    fmtFileChipNode = chip
    fmtFileChipData = {"name": chip.getAttribute("data-filename") or "file", "type": chip.getAttribute("data-filetype") or "", "size": parseInt(chip.getAttribute("data-filesize") or "0", 10) or 0, "dataUrl": chip.getAttribute("data-filedata") or ""}
    popup = document.getElementById("file-chip-popup")
    nm = document.getElementById("file-chip-name")
    meta = document.getElementById("file-chip-meta")
    prev = document.getElementById("file-chip-prev")
    if (((not popup) or (not nm)) or (not meta)) or (not prev):
        return False
    nm.textContent = fmtFileStem(fmtFileChipData.name).stem
    meta.textContent = (fmtFileExt(fmtFileChipData.name, fmtFileChipData.type) + " · ") + fmtFileSize(fmtFileChipData.size)
    prev.innerHTML = ""
    if regex("^image\\/", "").test(fmtFileChipData.type) and fmtFileChipData.dataUrl:
        const thumb = document.createElement("img")
        thumb.src = fmtFileChipData.dataUrl
        thumb.alt = fmtFileChipData.name
        prev.appendChild(thumb)
    else:
        prev.innerHTML = "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 24 24\"><path d=\"M0 0h24v24H0z\" fill=\"none\" /><path d=\"M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8zM14 2v6h6\" fill=\"none\" stroke=\"currentColor\" stroke-linecap=\"round\" stroke-linejoin=\"round\" stroke-width=\"2\" /></svg>"
    popup.hidden = False
    try:
        const vw = window.innerWidth or 1024
        const vh = window.innerHeight or 768
        popup.style.left = Math.max(8, Math.min(x if ((typeof(x)) == "number") else 100, vw - 250)) + "px"
        popup.style.top = Math.max(8, Math.min(y if ((typeof(y)) == "number") else 100, vh - 160)) + "px"
    except Exception as e:
        pass
    return True
var fmtFileChipNode = None
def fmtShowFileRename():
    row = document.getElementById("file-chip-rename")
    input = document.getElementById("file-chip-rename-input")
    if ((not row) or (not input)) or (not fmtFileChipData):
        return False
    input.value = fmtFileStem(fmtFileChipData.name).stem
    row.hidden = False
    try:
        input.focus()
        input.select()
    except Exception as e:
        pass
    return True
def fmtApplyFileRename():
    row = document.getElementById("file-chip-rename")
    input = document.getElementById("file-chip-rename-input")
    if ((not row) or (not input)) or (not fmtFileChipData):
        return False
    typed = String(input.value or "").trim()
    if not typed:
        return False
    own = fmtFileStem(typed)
    keep = fmtFileStem(fmtFileChipData.name)
    next = typed if own.ext else (typed + keep.ext)
    fmtFileChipData.name = next
    try:
        if fmtFileChipNode and fmtFileChipNode.setAttribute:
            fmtFileChipNode.setAttribute("data-filename", next)
            const label = fmtFileChipNode.querySelector(".file-chip-name")
            if label:
                label.textContent = fmtFileStem(next).stem
    except Exception as e:
        pass
    title = document.getElementById("file-chip-name")
    if title:
        title.textContent = fmtFileStem(next).stem
    row.hidden = True
    if (typeof(autoSaveCanvasContent)) == "function":
        autoSaveCanvasContent()
    return True
def fmtHideFileChip():
    fmtFileChipData = None
    fmtFileChipNode = None
    row = document.getElementById("file-chip-rename")
    if row:
        row.hidden = True
    popup = document.getElementById("file-chip-popup")
    if popup:
        popup.hidden = True
def fmtFileChipDownload():
    d = fmtFileChipData
    if (not d) or (not d.dataUrl):
        return False
    try:
        const parts = String(d.dataUrl).split(",")
        const mime = (parts[0].match(regex("data:([^;]+)", "")) or [])[1] or "application/octet-stream"
        const bin = atob(parts[1] or "")
        const bytes = new Uint8Array(bin.length)
        cfor let i = 0; i < bin.length; i += 1:
            bytes[i] = bin.charCodeAt(i)
        const blob = new Blob([bytes], {"type": mime})
        if (not window.URL) or ((typeof(window.URL.createObjectURL)) != "function"):
            return False
        const url = window.URL.createObjectURL(blob)
        const a = document.createElement("a")
        a.href = url
        a.download = d.name
        document.body.appendChild(a)
        a.click()
        def _cbauyz_115():
            try:
                a.remove()
            except Exception as e:
                pass
            try:
                window.URL.revokeObjectURL(url)
            except Exception as e:
                pass
        setTimeout(_cbauyz_115, 100)
        return True
    except Exception as e:
        return False
def fmtWireFileChip():
    if fmtWireFileChip._done:
        return
    fmtWireFileChip._done = True
    if ((typeof(canvas)) != "undefined") and canvas:
        def _cbauyz_116(e):
            chip = e.target.closest(".file-chip") if e.target.closest else None
            if (not chip) or (not canvas.contains(chip)):
                return
            playAeroClickSound(700, 0.1)
            fmtOpenFileChip(chip, e.clientX, e.clientY)
        canvas.addEventListener("click", _cbauyz_116)
        def _cbauyz_117(e):
            const popup = document.getElementById("file-chip-popup")
            if (popup and (not popup.hidden)) and (not (e.target.closest and e.target.closest(".file-chip"))):
                fmtHideFileChip()
        canvas.addEventListener("mousedown", _cbauyz_117)
    popup = document.getElementById("file-chip-popup")
    x = document.getElementById("file-chip-x")
    rn = document.getElementById("file-chip-rename-btn")
    ok = document.getElementById("file-chip-rename-ok")
    ri = document.getElementById("file-chip-rename-input")
    if rn:
        def _cbauyz_118():
            playAeroClickSound(600, 0.08)
            fmtShowFileRename()
        rn.addEventListener("click", _cbauyz_118)
    if ok:
        def _cbauyz_119():
            playAeroClickSound(600, 0.08)
            fmtApplyFileRename()
        ok.addEventListener("click", _cbauyz_119)
    if ri:
        def _cbauyz_120(e):
            if e.key == "Enter":
                e.preventDefault()
                fmtApplyFileRename()
        ri.addEventListener("keydown", _cbauyz_120)
    dl = document.getElementById("file-chip-download-btn")
    if x:
        def _cbauyz_121():
            playAeroClickSound(450, 0.08)
            fmtHideFileChip()
        x.addEventListener("click", _cbauyz_121)
    if dl:
        def _cbauyz_122():
            playAeroClickSound(700, 0.08)
            fmtFileChipDownload()
        dl.addEventListener("click", _cbauyz_122)
    def _cbauyz_123(e):
        pop = document.getElementById("file-chip-popup")
        if ((pop and (not pop.hidden)) and (not (e.target.closest and e.target.closest("#file-chip-popup")))) and (not (e.target.closest and e.target.closest(".file-chip"))):
            fmtHideFileChip()
    document.addEventListener("mousedown", _cbauyz_123)
    def _cbauyz_124(e):
        if e.key == "Escape":
            fmtHideFileChip()
    document.addEventListener("keydown", _cbauyz_124)
def fmtInsertImageDataURL(dataUrl, name):
    if not dataUrl:
        return False
    holder = document.createElement("span")
    holder.className = "img-resize"
    img = document.createElement("img")
    img.src = dataUrl
    img.alt = name or "image"
    holder.appendChild(img)
    return fmtInsertNodeAtCaret(holder)
def fmtWireInsertMenu():
    if fmtWireInsertMenu._done:
        return
    fmtWireInsertMenu._done = True
    btn = document.getElementById("insert-menu-btn")
    if btn:
        btn.addEventListener("click", toggleInsertMenu)
    def _cbauyz_125(item):
        def _cbauyz_126():
            runInsertKind(item.getAttribute("data-insert"))
        item.addEventListener("click", _cbauyz_126)
    document.querySelectorAll("#insert-menu-popup .insert-item").forEach(_cbauyz_125)
    filePicker = document.getElementById("insert-file-input")
    if filePicker:
        def _cbauyz_127():
            if (not filePicker.files) or (not filePicker.files[0]):
                return
            file = filePicker.files[0]
            try:
                const reader = new FileReader()
                def _cbauyz_128():
                    fmtInsertFileChip(file.name, file.type, file.size, String(reader.result or ""))
                reader.onload = _cbauyz_128
                reader.readAsDataURL(file)
            except Exception as e:
                pass
            try:
                filePicker.value = ""
            except Exception as err:
                pass
        filePicker.addEventListener("change", _cbauyz_127)
    picker = document.getElementById("insert-image-input")
    if picker:
        def _cbauyz_129():
            if (not picker.files) or (not picker.files[0]):
                return
            file = picker.files[0]
            try:
                const reader = new FileReader()
                def _cbauyz_130():
                    fmtInsertImageDataURL(String(reader.result or ""), file.name)
                reader.onload = _cbauyz_130
                reader.readAsDataURL(file)
            except Exception as e:
                pass
            try:
                picker.value = ""
            except Exception as err:
                pass
        picker.addEventListener("change", _cbauyz_129)
def runDownloadFormat(fmt):
    closeDownloadMenu()
    if fmt == "kd":
        exportKeydownFile()
    elif fmt == "pdf":
        exportPDFFile()
    elif fmt == "docx":
        exportDOCXFile()
    elif fmt == "odt":
        exportODTFile()
    elif fmt == "txt":
        exportTXTFile()
    elif fmt == "epub":
        exportEPUBFile()
    elif fmt == "jpeg":
        exportJPEGFile()
    elif fmt == "svg":
        exportSVGFile()
    elif fmt == "web":
        exportWebFile()
def _cbauyz_131(item):
    def _cbauyz_132(e):
        e.stopPropagation()
        playAeroClickSound(600, 0.08)
        runDownloadFormat(item.getAttribute("data-fmt"))
    item.addEventListener("click", _cbauyz_132)
document.querySelectorAll("#download-menu .download-item").forEach(_cbauyz_131)
# Action: Read .kd files, strip out the YAML configurations, and render HTML variables
def importKeydownFile(inputEvent):
    playAeroClickSound(850, 0.15)
    fileTarget = inputEvent.target.files[0]
    if not fileTarget:
        return
    fileReaderInstance = new FileReader()
    def _cbauyz_133(readEvent):
        fullFileStringContent = readEvent.target.result
        # Files saved as Keydown text (a password asks first, like before)!
        if (window.kdDoc and kdDoc.fromFileText) and KD_TEXT_FILE.test(fullFileStringContent):
            const front = (fullFileStringContent.match(regex("^\\uFEFF?---\\r?\\n([\\s\\S]*?)\\r?\\n---", "")) or [])[1] or ""
            const lockHash = (front.match(regex("doc_password:\\s*\"([^\"]+)\"", "")) or [])[1]
            if lockHash:
                kdPendingLock = {"hash": lockHash, "keydownText": fullFileStringContent}
                kdShowLockDialog()
                return
            kdLoadKeydownFile(fullFileStringContent)
            return
        # OpenDB entries are Keydown text: draw them as a document (title, summary, math, links and all)!
        if window.kdDoc and kdDoc.isKeydownText(fullFileStringContent):
            def _cbauyz_134(html):
                kdApplyDocSettings("")
                kdLoadDocContent(html)
                if (typeof(autoSaveCanvasContent)) == "function":
                    autoSaveCanvasContent()
            kdDoc.toEditorHtml(fullFileStringContent).then(_cbauyz_134)
            return
        if fullFileStringContent.startsWith("---"):
            const closingGateIndexValue = fullFileStringContent.indexOf("---", 3)
            if closingGateIndexValue != (-1):
                const pureContentTextOffset = closingGateIndexValue + 3
                const frontGate = fullFileStringContent.substring(3, closingGateIndexValue)
                const lockMatch = frontGate.match(regex("doc_password:\\s*\"([^\"]+)\"", ""))
                const afterText = fullFileStringContent.substring(pureContentTextOffset).trim()
                if lockMatch and lockMatch[1]:
                    kdPendingLock = {"hash": lockMatch[1], "frontGate": frontGate, "afterText": afterText}
                    kdShowLockDialog()
                    return
                kdApplyDocSettings(frontGate)
                kdLoadDocContent(afterText)
                return
        kdApplyDocSettings("")
        kdParsedRaw = kdParseTabsFence(fullFileStringContent)
        canvasViewport.innerHTML = kdRestoreTabs(kdParsedRaw.tabs) if kdParsedRaw.tabs else kdRestoreTabs([{"name": "Main", "html": kdParsedRaw.html}])
        kdHydrateInteractions()
        kdRenderTabs()
        kdRenderOutline()
    fileReaderInstance.onload = _cbauyz_133
    fileReaderInstance.readAsText(fileTarget)
# Sidebar toggle lives in PART 3 above — single owner, no double-toggle!
# ========================================================
# RE-ENGINEERED SOVEREIGN MARKDOWN INGESTION (.md IMPORT)
# ========================================================
def importMarkdownFile(inputEvent):
    playAeroClickSound(850, 0.15)
    fileTarget = inputEvent.target.files[0]
    if not fileTarget:
        return
    fileReader = new FileReader()
    def _cbauyz_135(readEvent):
        rawMarkdownText = readEvent.target.result
        # Split the markdown raw data string cleanly line-by-line
        mdLines = rawMarkdownText.split("\n")
        parsedHTMLOutput = ""
        cfor let i = 0; i < mdLines.length; i += 1:
            let line = mdLines[i].trim()
            if line == "":
                continue
            # --- Block Element Level Parsing Logic ---
            if line.startsWith("# "):
                parsedHTMLOutput += f"<h1>{parseMarkdownInlineTokens(line.substring(2))}</h1>"
            elif line.startsWith("## "):
                parsedHTMLOutput += f"<h2>{parseMarkdownInlineTokens(line.substring(3))}</h2>"
            elif line.startsWith("### "):
                parsedHTMLOutput += f"<h3>{parseMarkdownInlineTokens(line.substring(4))}</h3>"
            elif line.startsWith("> "):
                parsedHTMLOutput += f"<blockquote>{parseMarkdownInlineTokens(line.substring(2))}</blockquote>"
            elif line.startsWith("- ") or line.startsWith("* "):
                parsedHTMLOutput += f"<ul><li>{parseMarkdownInlineTokens(line.substring(2))}</li></ul>"
            else:
                parsedHTMLOutput += f"<div>{parseMarkdownInlineTokens(line)}</div>"
        # Hydrate your JetBrains Mono canvas cleanly with the converted HTML blocks
        canvasViewport.innerHTML = parsedHTMLOutput
        kdHydrateInteractions()
        try:
            let mdName = "Main"
            def _cbauyz_136(l):
                return l.trim().startsWith("# ")
            const mdTitle = rawMarkdownText.split("\n").find(_cbauyz_136)
            if mdTitle:
                mdName = mdTitle.replace(regex("^#+\\s*", ""), "").trim().substring(0, 60) or "Main"
            kdRestoreTabs([{"name": mdName, "html": parsedHTMLOutput}])
        except Exception as e:
            pass
        kdRenderTabs()
        kdRenderOutline()
    fileReader.onload = _cbauyz_135
    fileReader.readAsText(fileTarget)
# Helper utility to parse inline markdown typography styles dynamically
def parseMarkdownInlineTokens(textStr):
    html = textStr.replace(regex("&", "g"), "&amp;").replace(regex("<", "g"), "&lt;").replace(regex(">", "g"), "&gt;")
    # Convert Markdown bold (**text**) -> standard strong html tags
    html = html.replace(regex("\\*\\*([^*]+)\\*\\*", "g"), "<strong>$1</strong>")
    # Convert Markdown italics (*text*) -> standard emphasis html tags
    html = html.replace(regex("\\*([^*]+)\\*", "g"), "<em>$1</em>")
    # Convert Markdown inline code blocks (`code`) -> code layout elements
    html = html.replace(regex("`([^`]+)`", "g"), "<code>$1</code>")
    return html
# Add these relative token checks inside your local markdown parser utility area
def parseMarkdownInlineTokens(textStr):
    html = textStr.replace(regex("&", "g"), "&amp;").replace(regex("<", "g"), "&lt;").replace(regex(">", "g"), "&gt;")
    # Convert new structural text block pairs into standard browser tags dynamically
    # Line shortcuts first: # ## ### headings, #### to ###### more headings, #= the mega header, * list items!
    html = html.replace(regex("^#= (.+)$", "gm"), "<h1 class=\"mega-header\">$1</h1>")
    html = html.replace(regex("^###### (.+)$", "gm"), "<h6 class=\"header-6\">$1</h6>")
    html = html.replace(regex("^##### (.+)$", "gm"), "<h5 class=\"header-5\">$1</h5>")
    html = html.replace(regex("^#### (.+)$", "gm"), "<h4 class=\"header-4\">$1</h4>")
    html = html.replace(regex("^### (.+)$", "gm"), "<h3>$1</h3>")
    html = html.replace(regex("^## (.+)$", "gm"), "<h2>$1</h2>")
    html = html.replace(regex("^# (.+)$", "gm"), "<h1>$1</h1>")
    html = html.replace(regex("^\\* (.+)$", "gm"), "<ul><li>$1</li></ul>")
    html = html.replace(regex("~H1~([^~]+)~H1~", "g"), "<h1>$1</h1>")
    html = html.replace(regex("~H2~([^~]+)~H2~", "g"), "<h2>$1</h2>")
    html = html.replace(regex("~H3~([^~]+)~H3~", "g"), "<h3>$1</h3>")
    html = html.replace(regex("~BQ~([^~]+)~BQ~", "g"), "<blockquote>$1</blockquote>")
    html = html.replace(regex("~BUL~([^~]+)~BUL~", "g"), "<ul><li>$1</li></ul>")
    return html
# ==========================================
# PART 11: DUAL-TOOLBAR MANAGEMENT ENGINE
# ==========================================
def _cbauyz_137():
    selToolbar = document.getElementById("aero-selection-toolbar")
    blockToolbar = document.getElementById("aero-block-toolbar")
    const canvas = document.getElementById("wysiwyg-canvas")
    if ((not canvas) or (not selToolbar)) or (not blockToolbar):
        return
    pageScroller = canvas.parentElement
    if pageScroller and pageScroller.addEventListener:
        def _cbauyz_138():
            selToolbar.style.display = "none"
            blockToolbar.style.display = "none"
        pageScroller.addEventListener("scroll", _cbauyz_138)
    def updateToolbars():
        selection = window.getSelection()
        if (not selection.rangeCount) or (not canvas.contains(selection.anchorNode)):
            selToolbar.style.display = "none"
            blockToolbar.style.display = "none"
            return
        range = selection.getRangeAt(0)
        rect = range.getBoundingClientRect()
        canvasRect = canvas.getBoundingClientRect()
        wrapperRect = wrapper.getBoundingClientRect()
        # Ensure wrapper is defined in your scope
        anchorNode = selection.anchorNode
        textContent = anchorNode.nodeValue if (anchorNode.nodeType == Node.TEXT_NODE) else (anchorNode.innerText or "")
        isEmptyLine = selection.isCollapsed and (textContent.trim() == "")
        # 1. Text is selected/highlighted -> Show Selection Toolbar above text
        if (not selection.isCollapsed) and (selection.toString().trim().length > 0):
            blockToolbar.style.display = "none"
            const topPos = (rect.top - wrapperRect.top) - 50
            const leftPos = ((rect.left - wrapperRect.left) + (rect.width / 2)) - (selToolbar.offsetWidth / 2)
            selToolbar.style.top = f"{Math.max(10, topPos)}px"
            selToolbar.style.left = f"{Math.max(10, leftPos)}px"
            selToolbar.style.display = "flex"
        elif isEmptyLine:
            selToolbar.style.display = "none"
            document.querySelectorAll(".aero-dropdown").forEach(lambda d: d.classList.remove("active"))
            # Zeroed range rect? Measure the caret's own block instead!
            let caretRect = rect
            if (not caretRect) or ((((caretRect.top == 0) and (caretRect.left == 0)) and (not caretRect.width)) and (not caretRect.height)):
                try:
                    const aNode = selection.anchorNode
                    const aEl = aNode.parentElement if (aNode and (aNode.nodeType == Node.TEXT_NODE)) else aNode
                    const blk = aEl.closest("div, p, li, h1, h2, h3, blockquote, ul") if (aEl and aEl.closest) else None
                    if blk and ((typeof(blk.getBoundingClientRect)) == "function"):
                        caretRect = blk.getBoundingClientRect()
                except Exception as e:
                    pass
            const tbH = (((typeof(blockToolbar.offsetHeight)) == "number") and blockToolbar.offsetHeight) or 40
            const tbW = (((typeof(blockToolbar.offsetWidth)) == "number") and blockToolbar.offsetWidth) or 120
            let topPos
            let leftPos
            if caretRect and ((((caretRect.top != 0) or (caretRect.left != 0)) or (caretRect.width != 0)) or (caretRect.height != 0)):
                # Beside the empty line (never over the lines above, where it blocked clicks)!
                topPos = (caretRect.top - wrapperRect.top) + (((caretRect.height or 24) - tbH) / 2)
                leftPos = (caretRect.left - wrapperRect.left) + 28
            else:
                # Last resort: the canvas head -- never the dead corner!
                topPos = (canvasRect.top - wrapperRect.top) + 10
                leftPos = (canvasRect.left - wrapperRect.left) + 10
            blockToolbar.style.top = f"{Math.max(10, topPos)}px"
            blockToolbar.style.left = f"{Math.max(10, Math.min(leftPos, Math.max(10, (wrapperRect.width - tbW) - 10)))}px"
            blockToolbar.style.display = "flex"
        else:
            # 3. Actively typing inside text -> Hide both completely
            selToolbar.style.display = "none"
            blockToolbar.style.display = "none"
            document.querySelectorAll(".aero-dropdown").forEach(lambda d: d.classList.remove("active"))
    canvas.addEventListener("mouseup", updateToolbars)
    canvas.addEventListener("keyup", updateToolbars)
    # Update these existing canvas listeners to also trigger your style sync:
    @arrow
    def _cbauyz_139():
        updateToolbars()
        syncToolbarWithSelection()
    canvas.addEventListener("mouseup", _cbauyz_139)
    @arrow
    def _cbauyz_140():
        updateToolbars()
        syncToolbarWithSelection()
    canvas.addEventListener("keyup", _cbauyz_140)
    # Close everything when clicking outside
    def _cbauyz_141(e):
        if ((not selToolbar.contains(e.target)) and (not blockToolbar.contains(e.target))) and (not canvas.contains(e.target)):
            selToolbar.style.display = "none"
            blockToolbar.style.display = "none"
            document.querySelectorAll(".aero-dropdown").forEach(lambda d: d.classList.remove("active"))
    document.addEventListener("mousedown", _cbauyz_141)
    # Dropdown toggles for selection toolbar
    @arrow
    def _cbauyz_142(toggle):
        def _cbauyz_143(e):
            e.stopPropagation()
            parentDropdown = this.parentElement
            @arrow
            def _cbauyz_144(d):
                if d != parentDropdown:
                    d.classList.remove("active")
            selToolbar.querySelectorAll(".aero-dropdown").forEach(_cbauyz_144)
            parentDropdown.classList.toggle("active")
        toggle.addEventListener("click", _cbauyz_143)
    selToolbar.querySelectorAll(".dropdown-toggle").forEach(_cbauyz_142)
    # Handle selection dropdown item clicks across all grid trays
    @arrow
    def _cbauyz_145(item):
        def _cbauyz_146():
            playAeroClickSound(750, 0.1)
            className = this.getAttribute("data-class")
            selection = window.getSelection()
            if not selection.rangeCount:
                return
            range = selection.getRangeAt(0)
            selectedText = selection.toString()
            const wrapper = document.createElement("span")
            wrapper.className = className
            wrapper.innerText = selectedText if (selectedText.length > 0) else "Highlight"
            range.deleteContents()
            range.insertNode(wrapper)
            selToolbar.querySelectorAll(".aero-dropdown").forEach(lambda d: d.classList.remove("active"))
            selToolbar.style.display = "none"
            autoSaveCanvasContent()
        item.addEventListener("click", _cbauyz_146)
    selToolbar.querySelectorAll(".color-swatch-item, .chip-swatch-item, .effect-swatch-item").forEach(_cbauyz_145)
    # Handle block toolbar format inserts on new lines (Blank elements ready for instant typing)
    @arrow
    def _cbauyz_147(btn):
        def _cbauyz_148():
            playAeroClickSound(700, 0.08)
            tag = this.getAttribute("data-tag")
            selection = window.getSelection()
            if not selection.rangeCount:
                return
            range = selection.getRangeAt(0)
            let newElement
            if tag == "~H1~":
                newElement = document.createElement("h1")
                newElement.className = "header-1"
            elif tag == "~H2~":
                newElement = document.createElement("h2")
                newElement.className = "header-2"
            elif tag == "~H3~":
                newElement = document.createElement("h3")
                newElement.className = "header-3"
            elif tag == "~BQ~":
                newElement = document.createElement("blockquote")
                newElement.className = "blockquote-list"
            elif tag == "~BUL~":
                newElement = document.createElement("ul")
                newElement.className = "bulleted-list"
                const li = document.createElement("li")
                # Insert a zero-width space node to anchor the bullet precisely without placeholder text
                li.appendChild(document.createTextNode("​"))
                newElement.appendChild(li)
            if newElement:
                range.insertNode(newElement)
                # Snap cursor instantly inside the clean new element
                const targetNode = newElement.querySelector("li") if (tag == "~BUL~") else newElement
                const newRange = document.createRange()
                newRange.selectNodeContents(targetNode)
                newRange.collapse(True)
                selection.removeAllRanges()
                selection.addRange(newRange)
            blockToolbar.style.display = "none"
            autoSaveCanvasContent()
        btn.addEventListener("click", _cbauyz_148)
    blockToolbar.querySelectorAll(".style-bar-btn[data-tag]").forEach(_cbauyz_147)
document.addEventListener("DOMContentLoaded", _cbauyz_137)
# Action: Open the Help Deck dialog box
def openHelpDeck():
    playAeroClickSound(600, 0.1)
    helpDialog = document.getElementById("help-deck-dialog")
    if helpDialog:
        if (typeof(helpDialog.showModal)) == "function":
            helpDialog.showModal()
        else:
            helpDialog.style.display = "block"
# Bind click handler to the Help Deck toolbar button
@arrow
def _cbauyz_149():
    helpBtn = document.getElementById("help-deck-btn")
    if helpBtn:
        helpBtn.addEventListener("click", openHelpDeck)
document.addEventListener("DOMContentLoaded", _cbauyz_149)
# Action: Apply text formatting toggles (Bold, Italic, Underline, Strikethrough)
# Hand-rolled toggle path first (works everywhere, incl. Windows browsers
# where deprecated execCommand silently fails!), execCommand fallback!
def applyTextFormatting(commandName):
    playAeroClickSound(600, 0.08)
    cmd = String(commandName or "").toLowerCase()
    tagMap = {"bold": "b", "italic": "i", "underline": "u", "strikethrough": "s", "strikeThrough": "s", "strike": "s"}
    if (tagMap[cmd] and ((typeof(fmtApplyBasicStyle)) == "function")) and fmtApplyBasicStyle(tagMap[cmd]):
        return
    try:
        if (typeof(document.execCommand)) == "function":
            document.execCommand(commandName, False, None)
    except Exception as e:
        pass
    autoSaveCanvasContent()
# Action: Insert interactive applets (Calculator or Sticky Note) into the canvas
def insertApplet(appletType):
    playAeroClickSound(700, 0.1)
    selection = window.getSelection()
    if not selection.rangeCount:
        return
    range = selection.getRangeAt(0)
    appletContainer = document.createElement("span")
    appletContainer.className = "aero-applet-box"
    appletContainer.style.cssText = "display: inline-block; background: linear-gradient(135deg, #f0f8ff, #d2e6fa); border: 1.5px solid #7baed3; border-radius: 8px; padding: 8px 12px; margin: 4px; box-shadow: 0 4px 10px rgba(0,0,0,0.1); vertical-align: middle;"
    if appletType == "calculator":
        appletContainer.innerHTML = "\n            <div style=\"font-size: 11px; font-weight: bold; color: #1a4a75; margin-bottom: 4px;\">🧮 Quick Calculator</div>\n            <div style=\"display: flex; gap: 4px;\">\n                <input type=\"text\" class=\"calc-input\" placeholder=\"e.g. 5 + 5\" style=\"width: 90px; padding: 2px 4px; border: 1px solid #7baed3; border-radius: 4px; font-size: 12px;\" />\n                <button class=\"style-bar-btn\" style=\"padding: 2px 6px; font-size: 11px;\" onclick=\"try { this.previousElementSibling.value = eval(this.previousElementSibling.value); } catch(e) { this.previousElementSibling.value = 'Error'; }\">=</button>\n            </div>\n        "
    elif appletType == "notes":
        appletContainer.innerHTML = "\n            <div style=\"font-size: 11px; font-weight: bold; color: #1a4a75; margin-bottom: 4px;\">📝 Sticky Note</div>\n            <textarea placeholder=\"Type a quick note...\" style=\"width: 140px; height: 40px; padding: 4px; border: 1px solid #7baed3; border-radius: 4px; font-size: 12px; resize: vertical; font-family: inherit;\"></textarea>\n        "
    range.deleteContents()
    range.insertNode(appletContainer)
    # Move cursor safely after the applet container
    range.setStartAfter(appletContainer)
    range.collapse(True)
    selection.removeAllRanges()
    selection.addRange(range)
    autoSaveCanvasContent()
# Wire up the floating selection toolbar buttons
@arrow
def _cbauyz_150(button):
    @arrow
    def _cbauyz_151(e):
        styleType = button.getAttribute("data-style")
        # Only own data-style buttons here; dropdown toggles & swatches are handled elsewhere.
        if not styleType:
            return
        # Stop the click from bubbling to the delegated selectionToolbar handler below,
        # which would fire the same execCommand a second time and toggle the style back off.
        e.stopPropagation()
        playAeroClickSound(600, 0.08)
        if styleType == "bold":
            if ((typeof(fmtApplyBasicStyle)) == "function") and fmtApplyBasicStyle("b"):
                autoSaveCanvasContent()
                return
            try:
                document.execCommand("bold", False, None)
            except Exception as e:
                pass
        elif styleType == "italic":
            if ((typeof(fmtApplyBasicStyle)) == "function") and fmtApplyBasicStyle("i"):
                autoSaveCanvasContent()
                return
            try:
                document.execCommand("italic", False, None)
            except Exception as e:
                pass
        elif styleType == "underline":
            if ((typeof(fmtApplyBasicStyle)) == "function") and fmtApplyBasicStyle("u"):
                autoSaveCanvasContent()
                return
            try:
                document.execCommand("underline", False, None)
            except Exception as e:
                pass
        elif styleType == "strike":
            if ((typeof(fmtApplyBasicStyle)) == "function") and fmtApplyBasicStyle("s"):
                autoSaveCanvasContent()
                return
            try:
                document.execCommand("strikeThrough", False, None)
            except Exception as e:
                pass
        elif styleType == "code":
            # Apply inline code wrapping
            const selection = window.getSelection()
            if selection.rangeCount:
                const range = selection.getRangeAt(0)
                const codeSpan = document.createElement("code")
                codeSpan.style.cssText = "background: rgba(0,0,0,0.06); padding: 2px 4px; border-radius: 4px; font-family: monospace;"
                codeSpan.appendChild(range.extractContents())
                range.insertNode(codeSpan)
        autoSaveCanvasContent()
    button.addEventListener("click", _cbauyz_151)
document.querySelectorAll("#aero-selection-toolbar .style-bar-btn").forEach(_cbauyz_150)
# Wire up the block toolbar buttons using your app's native handler
@arrow
def _cbauyz_152(button):
    @arrow
    def _cbauyz_153(e):
        e.preventDefault()
        playAeroClickSound(600, 0.08)
        blockTag = button.getAttribute("data-tag")
        appletType = button.getAttribute("data-applet")
        if blockTag:
            insertBlockTag(blockTag)
            # Passes ::glass, ::gsky, ::foldout right to your app
        elif appletType:
            insertApplet(appletType)
        autoSaveCanvasContent()
    button.addEventListener("click", _cbauyz_153)
document.querySelectorAll("#aero-block-toolbar .style-bar-btn").forEach(_cbauyz_152)
# Toggle dropdown menus on click
@arrow
def _cbauyz_154(toggleBtn):
    @arrow
    def _cbauyz_155(e):
        e.stopPropagation()
        playAeroClickSound(500, 0.05)
        # Close all other dropdowns first
        @arrow
        def _cbauyz_156(menu):
            if menu != toggleBtn.nextElementSibling:
                menu.style.display = "none"
        document.querySelectorAll(".aero-dropdown .dropdown-menu").forEach(_cbauyz_156)
        # Toggle current dropdown
        menu = toggleBtn.nextElementSibling
        if menu:
            menu.style.display = "none" if (menu.style.display == "flex") else "flex"
    toggleBtn.addEventListener("click", _cbauyz_155)
document.querySelectorAll(".aero-dropdown .dropdown-toggle").forEach(_cbauyz_154)
# Close dropdowns when clicking outside
@arrow
def _cbauyz_157():
    @arrow
    def _cbauyz_158(menu):
        menu.style.display = "none"
    document.querySelectorAll(".aero-dropdown .dropdown-menu").forEach(_cbauyz_158)
window.addEventListener("click", _cbauyz_157)
@arrow
def _cbauyz_159(e):
    action = e.target.getAttribute("data-edit-action")
    if not action:
        return
    value = e.target.value
    document.execCommand(action, False, value)
document.getElementById("top-format-bar").addEventListener("change", _cbauyz_159)
selectionToolbar = document.getElementById("aero-selection-toolbar")
wrapper = document.querySelector(".workspace-viewport-wrapper")
# Show/Position toolbar on text selection
@arrow
def _cbauyz_160():
    selection = window.getSelection()
    if (not selection.isCollapsed) and canvas.contains(selection.anchorNode):
        const range = selection.getRangeAt(0)
        const rangeRect = range.getBoundingClientRect()
        const wrapperRect = wrapper.getBoundingClientRect()
        # Calculate position relative to the workspace wrapper
        const top = ((rangeRect.top - wrapperRect.top) - selectionToolbar.offsetHeight) - 10
        const left = ((rangeRect.left - wrapperRect.left) + (rangeRect.width / 2)) - (selectionToolbar.offsetWidth / 2)
        selectionToolbar.style.top = f"{Math.max(10, top)}px"
        selectionToolbar.style.left = f"{Math.max(10, left)}px"
        selectionToolbar.style.display = "flex"
    else:
        # Hide toolbar if clicking away
        if not selectionToolbar.contains(document.activeElement):
            selectionToolbar.style.display = "none"
document.addEventListener("mouseup", _cbauyz_160)
# Handle selection toolbar button clicks (Styles & Gel Orbs)
@arrow
def _cbauyz_161(e):
    btn = e.target.closest("button")
    if not btn:
        return
    styleAction = btn.getAttribute("data-style")
    classAction = btn.getAttribute("data-class")
    # data-style buttons (B/I/U/S/code) are already handled by their direct
    # per-button listener above — skip them here to avoid double-toggling.
    if styleAction:
        return
    elif classAction:
        const selection = window.getSelection()
        if not selection.isCollapsed:
            const span = document.createElement("span")
            span.className = classAction
            span.setAttribute("spellcheck", "false")
            span.textContent = selection.toString()
            const range = selection.getRangeAt(0)
            range.deleteContents()
            range.insertNode(span)
selectionToolbar.addEventListener("click", _cbauyz_161)
# Grab your toolbar elements once
fontSelect = document.getElementById("font-family-select")
blockSelect = document.getElementById("block-format-select")
textColorPicker = document.getElementById("text-color-picker")
highlighterPicker = document.getElementById("highlighter-picker")
# Prevent toolbar clicks from stealing focus away from the canvas selection
@arrow
def _cbauyz_162(e):
    e.preventDefault()
selectionToolbar.addEventListener("mousedown", _cbauyz_162)
# 1. Handle Font Family Dropdown
if fontSelect:
    @arrow
    def _cbauyz_163(e):
        canvas.focus()
        document.execCommand("fontName", False, e.target.value)
    fontSelect.addEventListener("change", _cbauyz_163)
# 2. Handle Block Formatting Dropdown
if blockSelect:
    @arrow
    def _cbauyz_164(e):
        canvas.focus()
        bt = String(e.target.value or "div").toLowerCase()
        cls = {"h1": "header-1", "h2": "header-2", "h3": "header-3", "blockquote": "blockquote-list"}[bt]
        if not (window.KdBlockEditor and window.KdBlockEditor.setBlock("div" if (bt == "p") else bt, cls)):
            document.execCommand("formatBlock", False, f"<{e.target.value}>")
    blockSelect.addEventListener("change", _cbauyz_164)
# 3. Handle Text Color Picker
if textColorPicker:
    @arrow
    def _cbauyz_165(e):
        canvas.focus()
        document.execCommand("foreColor", False, e.target.value)
    textColorPicker.addEventListener("input", _cbauyz_165)
# 4. Handle Highlighter / Background Color Picker
if highlighterPicker:
    @arrow
    def _cbauyz_166(e):
        canvas.focus()
        document.execCommand("hiliteColor", False, e.target.value)
    highlighterPicker.addEventListener("input", _cbauyz_166)
def rgbToHex(rgb):
    if (not rgb) or (rgb == "transparent"):
        return None
    match = rgb.match(regex("^rgba?\\((\\d+),\\s*(\\d+),\\s*(\\d+)(?:,\\s*([\\d.]+))?\\)$", ""))
    if not match:
        return None
    if (match[4] != undefined) and (parseFloat(match[4]) == 0):
        return None
    @arrow
    def _cbauyz_167(x):
        hex = parseInt(x).toString(16)
        return ("0" + hex) if (hex.length == 1) else hex
    return "#" + match.slice(1, 4).map(_cbauyz_167).join("")
def syncToolbarWithSelection():
    selection = window.getSelection()
    if not selection.rangeCount:
        return
    node = selection.anchorNode
    if not node:
        return
    # If it's a text node, grab its parent element
    if node.nodeType == Node.TEXT_NODE:
        node = node.parentElement
    # Safety check: ensure node is valid and inside the canvas
    if (not node) or (not canvas.contains(node)):
        return
    computed = window.getComputedStyle(node)
    # 1. Sync Font Family Dropdown Safely
    fontSelectEl = document.getElementById("font-family-select")
    if fontSelectEl and computed.fontFamily:
        const fontFamily = computed.fontFamily.replace(regex("['\"]+", "g"), "").toLowerCase()
        for option in fontSelectEl.options:
            if fontFamily.includes(option.value.toLowerCase()):
                fontSelectEl.value = option.value
                break
    # 2. Sync Block Format Dropdown Safely
    blockSelectEl = document.getElementById("block-format-select")
    if blockSelectEl and node.tagName:
        const tagName = node.tagName.toLowerCase()
        if ["h1", "h2", "h3", "p", "blockquote", "pre"].includes(tagName):
            blockSelectEl.value = tagName
        else:
            blockSelectEl.value = "p"
    # 3. Sync Text Color Picker Safely
    textColorPickerEl = document.getElementById("text-color-picker")
    if textColorPickerEl and computed.color:
        const hexColor = rgbToHex(computed.color)
        if hexColor:
            textColorPickerEl.value = hexColor
    # 4. Sync Highlighter Color Picker Safely
    highlighterPickerEl = document.getElementById("highlighter-picker")
    if highlighterPickerEl and computed.backgroundColor:
        const hexBg = rgbToHex(computed.backgroundColor)
        if hexBg:
            highlighterPickerEl.value = hexBg
# Strip an explicit color so the text inherits its ancestor rule (or theme default)!
def fmtResetColor(prop):
    if ((typeof(canvas)) == "undefined") or (not canvas):
        return 0
    sel = window.getSelection()
    if (not sel.rangeCount) or sel.isCollapsed:
        return 0
    range = sel.getRangeAt(0)
    if not canvas.contains(range.commonAncestorContainer):
        return 0
    container = range.commonAncestorContainer
    root = container.parentElement if (container.nodeType == Node.TEXT_NODE) else container
    scopeEl = root if (root and canvas.contains(root)) else canvas
    isText = prop == "foreColor"
    cssProp = "color" if isText else "background-color"
    cands = []
    if scopeEl.querySelectorAll:
        def _cbauyz_168(el):
            cands.push(el)
        Array.from(scopeEl.querySelectorAll("font, span")).reverse().forEach(_cbauyz_168)
    def _cbauyz_169(el):
        if (el.tagName == "FONT") or (el.tagName == "SPAN"):
            cands.push(el)
    fmtScopeChain(scopeEl).forEach(_cbauyz_169)
    def _cbauyz_170():
        return cands
    def _cbauyz_171(el):
        touched = False
        if ((isText and (el.tagName == "FONT")) and el.hasAttribute) and el.hasAttribute("color"):
            try:
                el.removeAttribute("color")
            except Exception as e:
                pass
            touched = True
        if el.style:
            let v = ""
            try:
                v = el.style.getPropertyValue(cssProp) or ""
            except Exception as e:
                pass
            if v:
                try:
                    el.style.removeProperty(cssProp)
                except Exception as e:
                    pass
                touched = True
        if touched:
            fmtStripBare(el)
            return True
        return False
    return fmtEachTouching(scopeEl, range, _cbauyz_170, _cbauyz_171, True)
# Show each reset button only while the caret sits under an explicit color!
# (Class-ruled chip colors and plain theme text have nothing to reset!)
def fmtUpdateResetButtons():
    if ((typeof(canvas)) == "undefined") or (not canvas):
        return
    textBtn = document.querySelector("#format-text-controls [data-reset-action=\"foreColor\"]")
    hlBtn = document.querySelector("#format-text-controls [data-reset-action=\"hiliteColor\"]")
    if (not textBtn) and (not hlBtn):
        return
    sel = window.getSelection()
    anchorEl = None
    if sel.rangeCount:
        const a = sel.anchorNode
        if a and canvas.contains(a):
            anchorEl = a.parentElement if (a.nodeType == Node.TEXT_NODE) else a
    def _cbauyz_172(prop, isText):
        el = anchorEl
        while (el and (el != canvas)) and canvas.contains(el):
            if isText and (el.tagName == "FONT"):
                try:
                    if el.hasAttribute and el.hasAttribute("color"):
                        return True
                except Exception as e:
                    pass
            try:
                if el.style and el.style.getPropertyValue(prop):
                    return True
            except Exception as e:
                pass
            el = el.parentElement
        return False
    hasExplicit = _cbauyz_172
    if textBtn:
        textBtn.style.display = "" if (anchorEl and hasExplicit("color", True)) else "none"
    if hlBtn:
        hlBtn.style.display = "" if (anchorEl and hasExplicit("background-color", False)) else "none"
# Align one selection's blocks (execCommand first, inline style fallback)!
var FMT_ALIGN_CMDS = {"left": "justifyLeft", "center": "justifyCenter", "right": "justifyRight", "justify": "justifyFull"}
def fmtAlignBlocks(align):
    if ((typeof(canvas)) == "undefined") or (not canvas):
        return
    cmd = FMT_ALIGN_CMDS[align]
    if not cmd:
        return
    if window.KdBlockEditor and window.KdBlockEditor.align(align):
        if (typeof(autoSaveCanvasContent)) == "function":
            autoSaveCanvasContent()
        if (typeof(fmtSyncAlignButtons)) == "function":
            fmtSyncAlignButtons()
        return
    if (typeof(document.execCommand)) == "function":
        try:
            canvas.focus()
            document.execCommand(cmd, False, None)
            if (typeof(autoSaveCanvasContent)) == "function":
                autoSaveCanvasContent()
            fmtSyncAlignButtons()
            return
        except Exception as e:
            pass
    sel = window.getSelection()
    if (not sel.rangeCount) or (not canvas.contains(sel.anchorNode)):
        return
    range = sel.getRangeAt(0)
    blocks = []
    def _cbauyz_173(kid):
        try:
            if range.intersectsNode(kid):
                blocks.push(kid)
        except Exception as e:
            pass
    Array.from(canvas.children).forEach(_cbauyz_173)
    if not blocks.length:
        const node = sel.anchorNode
        const el = node.parentElement if (node.nodeType == Node.TEXT_NODE) else node
        const block = fmtAlignScope(el) if (el and el.closest) else None
        if block and canvas.contains(block):
            blocks.push(block)
    def _cbauyz_174(b):
        b.style.textAlign = align
    blocks.forEach(_cbauyz_174)
    if (typeof(autoSaveCanvasContent)) == "function":
        autoSaveCanvasContent()
    fmtSyncAlignButtons()
# Indent pushes in the first line of the block (text-indent, 2.5rem a step, up to 8 steps), like a Tab in a paragraph:
# the wrapped lines stay at the normal margin, and Keydown at the start of a line keeps working!
# dir is 1 / -1 (or 'in' / 'out' from the mobile toolbar). Outdent at step 0 also strips one old-style leading tab!
def fmtIndentBlocks(dir):
    if ((typeof(canvas)) == "undefined") or (not canvas):
        return
    if (typeof(dir)) == "string":
        dir = 1 if (dir == "in") else (-1)
    sel = window.getSelection()
    if (not sel.rangeCount) or (not canvas.contains(sel.anchorNode)):
        return
    STEP = 2.5
    MAX = 8
    range = sel.getRangeAt(0)
    saved = {"a": sel.anchorNode, "ao": sel.anchorOffset, "f": sel.focusNode, "fo": sel.focusOffset}
    def _cbauyz_175(n):
        if (n.nodeType != 1) or (n.tagName == "BR"):
            return False
        try:
            return String(window.getComputedStyle(n).display or "") != "inline"
        except Exception as e:
            return True
    isBlock = _cbauyz_175
    # Text typed straight into the page (no line box yet) gets wrapped into its own line first
    def _cbauyz_176(node):
        start = node
        while (start.previousSibling and (not isBlock(start.previousSibling))) and (start.previousSibling.nodeName != "BR"):
            start = start.previousSibling
        div = document.createElement("div")
        canvas.insertBefore(div, start)
        n = start
        while n and (not isBlock(n)):
            const next = n.nextSibling
            div.appendChild(n)
            if n.nodeName == "BR":
                break
            n = next
        return div
    wrapRun = _cbauyz_176
    blocks = []
    def _cbauyz_177(b):
        if regex("^(UL|OL)$", "").test(b.tagName):
            # in a list, each picked item indents on its own
            def _cbauyz_178(li):
                try:
                    return range.intersectsNode(li)
                except Exception as e:
                    return False
            const items = Array.from(b.children).filter(_cbauyz_178)
            def _cbauyz_179(li):
                if blocks.indexOf(li) < 0:
                    blocks.push(li)
            (items if items.length else [b]).forEach(_cbauyz_179)
        elif blocks.indexOf(b) < 0:
            blocks.push(b)
    add = _cbauyz_177
    def _cbauyz_180(kid):
        hit = False
        try:
            hit = range.intersectsNode(kid)
        except Exception as e:
            pass
        if (not hit) or (not kid.parentNode):
            return
        if isBlock(kid):
            add(kid)
        elif ((kid.nodeValue.trim() != "") or kid.contains(saved.a)) if (kid.nodeType == 3) else (kid.nodeName != "BR"):
            add(wrapRun(kid))
    Array.from(canvas.childNodes).forEach(_cbauyz_180)
    if not blocks.length:
        const el = saved.a.parentElement if (saved.a and (saved.a.nodeType == 3)) else saved.a
        const b = el.closest("li, div, p, h1, h2, h3, h4, blockquote") if (el and el.closest) else None
        if (b and (b != canvas)) and canvas.contains(b):
            blocks.push(b)
    def _cbauyz_181(b):
        m = regex("^([\\d.]+)r?em$", "").exec((b.style.textIndent or b.style.marginLeft) or "")
        return Math.round(parseFloat(m[1]) / STEP) if m else 0
    level = _cbauyz_181
    def _cbauyz_182(b):
        was = level(b)
        if (dir < 0) and (was == 0):
            # an old-style indent (a typed tab at the start): take one away
            const walker = document.createTreeWalker(b, NodeFilter.SHOW_TEXT)
            let t = walker.nextNode()
            while t and (t.nodeValue == ""):
                t = walker.nextNode()
            if t and (t.nodeValue.charAt(0) == "\t"):
                t.nodeValue = t.nodeValue.substring(1)
                if saved.a == t:
                    saved.ao = Math.max(0, saved.ao - 1)
                if saved.f == t:
                    saved.fo = Math.max(0, saved.fo - 1)
            return
        n = Math.max(0, Math.min(MAX, was + (1 if (dir > 0) else (-1))))
        # rem, so a big heading lines up with the text around it
        # only the first line is pushed in, like a Tab in a paragraph (an old block margin becomes a first-line indent)
        b.style.marginLeft = ""
        b.style.textIndent = ((n * STEP) + "rem") if n else ""
        if not b.getAttribute("style"):
            b.removeAttribute("style")
    blocks.forEach(_cbauyz_182)
    # put the selection back exactly where it was (wrapping a line can move it)
    try:
        if ((saved.a and canvas.contains(saved.a)) and saved.f) and canvas.contains(saved.f):
            sel.setBaseAndExtent(saved.a, saved.ao, saved.f, saved.fo)
    except Exception as e:
        pass
    if (typeof(autoSaveCanvasContent)) == "function":
        autoSaveCanvasContent()
# Nearest block-level box owns the line's alignment! Never guess tag names
# (closest('div,p,...') is blind to <center>, <section>, table cells, pasted
# markup!) -- ask layout: first non-inline ancestor-or-self wins!
def fmtAlignScope(el):
    node = el
    while ((node and ((typeof(canvas)) != "undefined")) and canvas) and canvas.contains(node):
        if node == canvas:
            return canvas
        let disp = ""
        try:
            disp = String((window.getComputedStyle(node) or {}).display or "").toLowerCase()
        except Exception as e:
            pass
        if disp != "inline":
            return node
        node = node.parentElement
    return canvas if (((typeof(canvas)) != "undefined") and canvas) else None
def fmtSyncAlignButtons():
    bar = document.getElementById("format-text-controls")
    if not bar:
        return
    # Null = cursor is NOT in text: leave the last highlight alone (never lie)!
    # NOTE: the blinking cursor lives at the FOCUS end (anchor == focus collapsed)!
    align = None
    try:
        const sel = window.getSelection()
        if sel.rangeCount:
            let node = sel.focusNode or sel.anchorNode
            if ((node and ((typeof(canvas)) != "undefined")) and canvas) and canvas.contains(node):
                align = "left"
                const el = node.parentElement if (node.nodeType == Node.TEXT_NODE) else node
                const scope = (fmtAlignScope(el) or canvas) if (el and el.closest) else canvas
                const computed = window.getComputedStyle(scope)
                const t = (((computed and computed.textAlign) or scope.style.textAlign) or "").toLowerCase()
                if (t == "center") or (t == "-webkit-center"):
                    align = "center"
                elif ((t == "right") or (t == "end")) or (t == "-webkit-right"):
                    align = "right"
                elif t == "justify":
                    align = "justify"
    except Exception as e:
        align = None
    if not align:
        return
    def _cbauyz_183(btn):
        if btn.getAttribute("data-align") == align:
            btn.classList.add("active")
        else:
            btn.classList.remove("active")
    bar.querySelectorAll("[data-align]").forEach(_cbauyz_183)
# ==========================================
# TOP FORMAT BAR & SELECTION SYNC ENGINE
# (Controls live in the Format sidebar now; the bar docks utility buttons!)
# ==========================================
topFormatBar = document.getElementById("format-text-controls") or document.getElementById("top-format-bar")
var FMT_WEIGHT_STEPS = ["300", "400", "500", "600", "700", "800", "900"]
# Wrap the selection (or park a collapsed caret) in a styled span!
def fmtWrapInline(prop, value):
    if ((typeof(canvas)) == "undefined") or (not canvas):
        return False
    sel = window.getSelection()
    if (not sel.rangeCount) or (not canvas.contains(sel.anchorNode)):
        return False
    range = sel.getRangeAt(0)
    try:
        const span = document.createElement("span")
        span.style.setProperty(prop, value)
        if range.collapsed:
            span.appendChild(document.createTextNode(""))
            range.insertNode(span)
            const caret = document.createRange()
            caret.setStart(span.firstChild, 0)
            caret.collapse(True)
            sel.removeAllRanges()
            sel.addRange(caret)
        else:
            span.appendChild(range.extractContents())
            range.insertNode(span)
            const reselected = document.createRange()
            reselected.selectNodeContents(span)
            sel.removeAllRanges()
            sel.addRange(reselected)
        if (typeof(autoSaveCanvasContent)) == "function":
            autoSaveCanvasContent()
        if (typeof(syncTopBarWithSelection)) == "function":
            syncTopBarWithSelection()
        return True
    except Exception as e:
        return False
def fmtApplyWeight(value):
    v = String(value or "").trim().toLowerCase()
    if v == "normal":
        v = "400"
    elif v == "bold":
        v = "700"
    if FMT_WEIGHT_STEPS.indexOf(v) == (-1):
        const n = parseInt(v, 10)
        v = "400" if isNaN(n) else String(Math.min(900, Math.max(100, Math.round(n / 100) * 100)))
    playAeroClickSound(600, 0.08)
    return fmtWrapInline("font-weight", v)
def fmtApplySizePx(value):
    px = Math.round(parseFloat(value))
    if isNaN(px):
        return False
    px = Math.min(200, Math.max(6, px))
    playAeroClickSound(600, 0.08)
    return fmtWrapInline("font-size", px + "px")
# ==========================================
# STYLE PICKER (Add Style + Extension, inside the Style group!)
# ==========================================
var FMT_DEFAULT_STYLES = [{"label": "Orb Yellow", "cls": "gel-orb gel-y"}, {"label": "Orb Red", "cls": "gel-orb gel-r"}, {"label": "Orb Green", "cls": "gel-orb gel-g"}, {"label": "Orb Cyan", "cls": "gel-orb gel-c"}, {"label": "Orb Blue", "cls": "gel-orb gel-b"}, {"label": "Orb Violet", "cls": "gel-orb gel-v"}, {"label": "Orb Pink", "cls": "gel-orb gel-p"}, {"label": "Orb Orange", "cls": "gel-orb gel-o"}, {"label": "Orb Magenta", "cls": "gel-orb gel-mg"}, {"label": "Orb Lime", "cls": "gel-orb gel-lm"}, {"label": "Orb Aqua", "cls": "gel-orb gel-aq"}, {"label": "Orb Slate", "cls": "gel-orb gel-sl"}, {"label": "Spark Text", "cls": "spark-text"}, {"label": "Sparklet", "cls": "sparklet-text"}, {"label": "Green Flash", "cls": "gel-green-flash"}, {"label": "Liquid Underline", "cls": "liquid-underline"}, {"label": "Glossy Border", "cls": "glossy-border-badge"}, {"label": "Cyber Spark", "cls": "cyber-glow-spark"}, {"label": "Liquid Glow", "cls": "liquid-text-glow"}, {"label": "Mirror Block", "cls": "reflected-text-block"}, {"label": "Embossed Glass", "cls": "embossed-glass-text"}, {"label": "Wave Text", "cls": "kinetic-wave-text"}, {"label": "Tag Amber", "cls": "aero-tag-chip tag-chip-a"}, {"label": "Tag Green", "cls": "aero-tag-chip tag-chip-g"}, {"label": "Tag Orange", "cls": "aero-tag-chip tag-chip-o"}, {"label": "Tag Red", "cls": "aero-tag-chip tag-chip-r"}, {"label": "Tag Purple", "cls": "aero-tag-chip tag-chip-pr"}, {"label": "Tag Pink", "cls": "aero-tag-chip tag-chip-pk"}, {"label": "Tag Yellow", "cls": "aero-tag-chip tag-chip-y"}, {"label": "Tag Slate", "cls": "aero-tag-chip tag-chip-sl"}, {"label": "Bubble Cyan", "cls": "gel-bubble-chip gel-chip-cyan"}, {"label": "Bubble Orange", "cls": "gel-bubble-chip gel-chip-orange"}, {"label": "Bubble Green", "cls": "gel-bubble-chip gel-chip-green"}, {"label": "Bubble Red", "cls": "gel-bubble-chip gel-chip-red"}, {"label": "Bubble Purple", "cls": "gel-bubble-chip gel-chip-purple"}, {"label": "Bubble Pink", "cls": "gel-bubble-chip gel-chip-pink"}, {"label": "Bubble Yellow", "cls": "gel-bubble-chip gel-chip-yellow"}, {"label": "Bubble Blue", "cls": "gel-bubble-chip gel-chip-blue"}, {"label": "Bubble Lime", "cls": "gel-bubble-chip gel-chip-lime"}, {"label": "Bubble Teal", "cls": "gel-bubble-chip gel-chip-teal"}, {"label": "Bubble Gold", "cls": "gel-bubble-chip gel-chip-gold"}, {"label": "Bubble Slate", "cls": "gel-bubble-chip gel-chip-slate"}, {"label": "Bubble White", "cls": "gel-bubble-chip gel-chip-white"}, {"label": "Bubble Black", "cls": "gel-bubble-chip gel-chip-black"}, {"label": "Bubble Fog", "cls": "gel-bubble-chip gel-chip-fog"}, {"label": "Bubble Turquoise", "cls": "gel-bubble-chip gel-chip-turquoise"}, {"label": "Mercury Pearl", "cls": "effect-mercury-pearl"}, {"label": "Prism Refract", "cls": "effect-prism-refract"}, {"label": "Screen Cavity", "cls": "effect-screen-cavity"}, {"label": "Sunlight Ray", "cls": "effect-sunlight-ray"}, {"label": "Abyssal Plate", "cls": "effect-abyssal-plate"}, {"label": "Metallic Mesh", "cls": "effect-metallic-mesh"}, {"label": "Fluid Expand", "cls": "effect-fluid-expand"}, {"label": "Metric Cavity", "cls": "effect-metric-cavity"}, {"label": "Pearl Orb", "cls": "effect-pearl-orb"}, {"label": "Lens Flare", "cls": "effect-lens-flare"}, {"label": "Waterdrop Chip", "cls": "gel-chip-waterdrop"}, {"label": "Solarflare Chip", "cls": "gel-chip-solarflare"}, {"label": "Aurorawave Chip", "cls": "gel-chip-aurorawave"}, {"label": "Glass Stamp", "cls": "applet-glass-stamp"}, {"label": "Drop Shadow", "cls": "effect-drop-shadow-window"}, {"label": "Glow Tube", "cls": "effect-glow-tube"}, {"label": "Hardware Bevel", "cls": "effect-hardware-bevel"}, {"label": "Screen Segment", "cls": "effect-screen-segment"}, {"label": "Gel Capsule", "cls": "effect-gel-capsule"}, {"label": "Fluid Orbit", "cls": "effect-fluid-orbit"}, {"label": "X-Ray Glass", "cls": "effect-xray-glass"}, {"label": "Waveform Line", "cls": "effect-waveform-line"}, {"label": "Plasma Gel", "cls": "effect-plasma-gel"}, {"label": "Water Bubble", "cls": "effect-water-bubble"}, {"label": "Glow Tracer", "cls": "effect-glow-tracer"}, {"label": "Shimmer Title", "cls": "effect-shimmer-title"}, {"label": "Tinted Lens", "cls": "effect-tinted-lens"}, {"label": "Audio Loop", "cls": "effect-audio-stream-loop"}, {"label": "Biogel Capsule", "cls": "effect-biogel-capsule"}, {"label": "Neon Ribbon", "cls": "effect-neon-ribbon"}, {"label": "Droplet Amber", "cls": "droplet-amber"}, {"label": "Droplet Crimson", "cls": "droplet-crimson"}, {"label": "Droplet Fuchsia", "cls": "droplet-fuchsia"}, {"label": "Droplet Amethyst", "cls": "droplet-amethyst"}, {"label": "Droplet Tangerine", "cls": "droplet-tangerine"}, {"label": "Droplet Slate", "cls": "droplet-slate"}, {"label": "Plasma Cyan", "cls": "megachip-plasma plasma-cyan"}, {"label": "Plasma Orange", "cls": "megachip-plasma plasma-orange"}, {"label": "Plasma Crimson", "cls": "megachip-plasma plasma-crimson"}, {"label": "Plasma Lime", "cls": "megachip-plasma plasma-lime"}, {"label": "Bracket Blue", "cls": "megachip-glass-bracket bracket-blue"}, {"label": "Bracket Amethyst", "cls": "megachip-glass-bracket bracket-amethyst"}, {"label": "Bracket Fuchsia", "cls": "megachip-glass-bracket bracket-fuchsia"}, {"label": "Bracket Amber", "cls": "megachip-glass-bracket bracket-amber"}, {"label": "Badge Sky", "cls": "aero-glass-badge-chip badge-frame-sky"}, {"label": "Badge Emerald", "cls": "aero-glass-badge-chip badge-frame-emerald"}, {"label": "Badge Orange", "cls": "aero-glass-badge-chip badge-frame-orange"}, {"label": "Badge Crimson", "cls": "aero-glass-badge-chip badge-frame-crimson"}, {"label": "Badge Amethyst", "cls": "aero-glass-badge-chip badge-frame-amethyst"}, {"label": "Badge Gold", "cls": "aero-glass-badge-chip badge-frame-gold"}, {"label": "Swayed Sky", "cls": "gel-chip-swayed swayed-sky"}, {"label": "Swayed Emerald", "cls": "gel-chip-swayed swayed-emerald"}, {"label": "Swayed Orange", "cls": "gel-chip-swayed swayed-orange"}, {"label": "Swayed Amethyst", "cls": "gel-chip-swayed swayed-amethyst"}, {"label": "Pill Sky", "cls": "gel-chip-pill-variant pill-sky"}, {"label": "Pill Emerald", "cls": "gel-chip-pill-variant pill-emerald"}, {"label": "Pill Orange", "cls": "gel-chip-pill-variant pill-orange"}, {"label": "Pill Amethyst", "cls": "gel-chip-pill-variant pill-amethyst"}, {"label": "Pastel Yellow", "cls": "gel-chip-pastel pastel-yellow"}, {"label": "Pastel Blue", "cls": "gel-chip-pastel pastel-blue"}, {"label": "Pastel Green", "cls": "gel-chip-pastel pastel-green"}, {"label": "Pastel Pink", "cls": "gel-chip-pastel pastel-pink"}, {"label": "Pastel Purple", "cls": "gel-chip-pastel pastel-purple"}, {"label": "Pastel Orange", "cls": "gel-chip-pastel pastel-orange"}, {"label": "Ribbon Tangerine", "cls": "gel-chip-droplet-ribbon droplet-ribbon-tangerine"}, {"label": "Ribbon Citrus", "cls": "gel-chip-droplet-ribbon droplet-ribbon-citrus"}, {"label": "Ribbon Emerald", "cls": "gel-chip-droplet-ribbon droplet-ribbon-emerald"}, {"label": "Ribbon Sapphire", "cls": "gel-chip-droplet-ribbon droplet-ribbon-sapphire"}, {"label": "Ribbon Amethyst", "cls": "gel-chip-droplet-ribbon droplet-ribbon-amethyst"}, {"label": "Ribbon Fuchsia", "cls": "gel-chip-droplet-ribbon droplet-ribbon-fuchsia"}, {"label": "Ribbon Crimson", "cls": "gel-chip-droplet-ribbon droplet-ribbon-crimson"}, {"label": "Ribbon Slate", "cls": "gel-chip-droplet-ribbon droplet-ribbon-slate"}, {"label": "Heading 1", "cls": "header-1"}, {"label": "Heading 2", "cls": "header-2"}, {"label": "Heading 3", "cls": "header-3"}, {"label": "Blockquote", "cls": "blockquote-list"}, {"label": "Bullet List", "cls": "bulleted-list"}, {"label": "Mega Header", "cls": "mega-header"}, {"label": "Code Function", "cls": "dev-chip-function"}, {"label": "Code Variable", "cls": "dev-chip-variable"}, {"label": "Code String", "cls": "dev-chip-string"}, {"label": "Radar Sweep", "cls": "av-chip-radar-sweep"}, {"label": "AV Heading", "cls": "av-chip-heading"}, {"label": "Altimeter", "cls": "av-chip-altimeter"}, {"label": "Folder Tab", "cls": "jr-folder-tab"}]
# Every extension style that EXISTS, live from the Keydown style packs!
def fmtExtensionVariants():
    out = []
    try:
        const M = window.KeydownPacks
        if ((not M) or (not M.catalog)) or ((typeof(M.installed)) != "function"):
            return out
        const installed = M.installed()
        def _cbauyz_184(ext):
            if ext.category != "styles":
                return
            isIn = installed.indexOf(ext.id) != (-1)
            variants = []
            if (ext.kind == "style-pack") and Array.isArray(ext.styles):
                variants = ext.styles
            elif (ext.kind == "toolbar-style") and ext.toolbarClass:
                variants = [{"name": ext.name, "className": ext.toolbarClass}]
            def _cbauyz_185(v):
                if v and v.className:
                    out.push({"label": ((v.name or v.className) + " · ") + ext.name, "cls": v.className, "extId": ext.id, "installed": isIn})
            variants.forEach(_cbauyz_185)
        M.catalog.forEach(_cbauyz_184)
    except Exception as e:
        pass
    return out
# One shared apply path (the style packs own it; local fallback if missing)!
# Set when a collapsed insert parks the caret on purpose: rescue must NOT
# yank it back to the old offset (that lands AFTER the fresh style)!
var fmtParkedCaret = False
def fmtApplyPickerClass(cls):
    try:
        if ((typeof(canvas)) == "undefined") or (not canvas):
            return False
        const sel = window.getSelection()
        if (not sel.rangeCount) or (not canvas.contains(sel.anchorNode)):
            return False
        # Collapsed caret? Park a fresh styled span, just like the highlight washes!
        if sel.isCollapsed:
            try:
                const range = sel.getRangeAt(0)
                const span = document.createElement("span")
                span.className = cls
                span.setAttribute("spellcheck", "false")
                span.appendChild(document.createTextNode(""))
                range.insertNode(span)
                const caret = document.createRange()
                caret.setStart(span.firstChild, 0)
                caret.collapse(True)
                sel.removeAllRanges()
                sel.addRange(caret)
                fmtParkedCaret = True
                if (typeof(autoSaveCanvasContent)) == "function":
                    autoSaveCanvasContent()
                if (typeof(syncTopBarWithSelection)) == "function":
                    syncTopBarWithSelection()
                return True
            except Exception as e:
                return False
        const M = window.KeydownPacks
        if M and ((typeof(M.apply)) == "function"):
            M.apply(cls)
            return True
    except Exception as e:
        pass
    try:
        if ((typeof(canvas)) == "undefined") or (not canvas):
            return False
        const sel = window.getSelection()
        if ((not sel.rangeCount) or sel.isCollapsed) or (not canvas.contains(sel.anchorNode)):
            return False
        const range = sel.getRangeAt(0)
        const span = document.createElement("span")
        span.className = cls
        span.setAttribute("spellcheck", "false")
        span.appendChild(range.extractContents())
        range.insertNode(span)
        if (typeof(autoSaveCanvasContent)) == "function":
            autoSaveCanvasContent()
        return True
    except Exception as e:
        return False
# ==========================================
# HIGHLIGHTER (25 fresh washes in the Main group!)
# ==========================================
var FMT_HIGHLIGHT_STYLES = [{"label": "Marker Yellow", "cls": "hl-1"}, {"label": "Marker Pink", "cls": "hl-2"}, {"label": "Marker Green", "cls": "hl-3"}, {"label": "Marker Blue", "cls": "hl-4"}, {"label": "Marker Orange", "cls": "hl-5"}, {"label": "Marker Purple", "cls": "hl-6"}, {"label": "Marker Teal", "cls": "hl-7"}, {"label": "Marker Red", "cls": "hl-8"}, {"label": "Neon Lemon", "cls": "hl-9"}, {"label": "Neon Magenta", "cls": "hl-10"}, {"label": "Neon Mint", "cls": "hl-11"}, {"label": "Neon Cyan", "cls": "hl-12"}, {"label": "Pastel Lemon", "cls": "hl-13"}, {"label": "Pastel Rose", "cls": "hl-14"}, {"label": "Pastel Mint", "cls": "hl-15"}, {"label": "Pastel Sky", "cls": "hl-16"}, {"label": "Pastel Peach", "cls": "hl-17"}, {"label": "Pastel Lilac", "cls": "hl-18"}, {"label": "Sunset", "cls": "hl-19"}, {"label": "Ocean", "cls": "hl-20"}, {"label": "Berry", "cls": "hl-21"}, {"label": "Citrus", "cls": "hl-22"}, {"label": "Midnight", "cls": "hl-23"}, {"label": "Espresso", "cls": "hl-24"}, {"label": "Slate", "cls": "hl-25"}]
def fmtApplyHighlight(cls):
    if ((typeof(canvas)) == "undefined") or (not canvas):
        return False
    sel = window.getSelection()
    if (not sel.rangeCount) or (not canvas.contains(sel.anchorNode)):
        return False
    range = sel.getRangeAt(0)
    try:
        const span = document.createElement("span")
        span.className = cls
        span.setAttribute("spellcheck", "false")
        if range.collapsed:
            span.appendChild(document.createTextNode(""))
            range.insertNode(span)
            const caret = document.createRange()
            caret.setStart(span.firstChild, 0)
            caret.collapse(True)
            sel.removeAllRanges()
            sel.addRange(caret)
        else:
            span.appendChild(range.extractContents())
            range.insertNode(span)
            const reselected = document.createRange()
            reselected.selectNodeContents(span)
            sel.removeAllRanges()
            sel.addRange(reselected)
        if (typeof(autoSaveCanvasContent)) == "function":
            autoSaveCanvasContent()
        if (typeof(syncTopBarWithSelection)) == "function":
            syncTopBarWithSelection()
        return True
    except Exception as e:
        return False
var hlPopupWired = False
def fmtToggleHighlightPopup():
    popup = document.getElementById("hl-popup")
    if not popup:
        return
    popup.hidden = not popup.hidden
def fmtWireHighlighter():
    if fmtWireHighlighter._done:
        return
    fmtWireHighlighter._done = True
    grid = document.getElementById("hl-grid")
    if grid and (not grid.children.length):
        def _cbauyz_186(item):
            btn = document.createElement("button")
            btn.type = "button"
            btn.className = "hl-swatch " + item.cls
            btn.title = item.label
            btn.textContent = "Aa"
            btn.setAttribute("data-hl-class", item.cls)
            grid.appendChild(btn)
        FMT_HIGHLIGHT_STYLES.forEach(_cbauyz_186)
    main = document.getElementById("hl-main-btn")
    if main:
        def _cbauyz_187():
            playAeroClickSound(600, 0.08)
            fmtToggleHighlightPopup()
        main.addEventListener("click", _cbauyz_187)
    chev = document.getElementById("hl-chevron-btn")
    if chev:
        def _cbauyz_188():
            playAeroClickSound(600, 0.08)
            fmtToggleHighlightPopup()
        chev.addEventListener("click", _cbauyz_188)
    if grid:
        def _cbauyz_189(e):
            btn = e.target.closest("[data-hl-class]") if e.target.closest else None
            if not btn:
                return
            playAeroClickSound(600, 0.08)
            fmtApplyHighlight(btn.getAttribute("data-hl-class"))
        grid.addEventListener("click", _cbauyz_189)
    if not hlPopupWired:
        hlPopupWired = True
        def _cbauyz_190(ev):
            pop = document.getElementById("hl-popup")
            m = document.getElementById("hl-main-btn")
            c = document.getElementById("hl-chevron-btn")
            if (not pop) or pop.hidden:
                return
            if pop.contains(ev.target):
                return
            if (m and m.contains(ev.target)) or (c and c.contains(ev.target)):
                return
            pop.hidden = True
        document.addEventListener("click", _cbauyz_190)
        def _cbauyz_191(ev):
            if ev.key == "Escape":
                const pop = document.getElementById("hl-popup")
                if pop:
                    pop.hidden = True
        document.addEventListener("keydown", _cbauyz_191)
# ==========================================
# RAINBOW CHIPS (25 non-Keydown chips in the Highlight section!)
# Same split-button + popup architecture as the washes!
# ==========================================
var FMT_CHIP_STYLES = [{"label": "Orb Red", "cls": "gel-orb gel-r"}, {"label": "Orb Orange", "cls": "gel-orb gel-o"}, {"label": "Orb Yellow", "cls": "gel-orb gel-y"}, {"label": "Orb Lime", "cls": "gel-orb gel-lm"}, {"label": "Orb Green", "cls": "gel-orb gel-g"}, {"label": "Orb Aqua", "cls": "gel-orb gel-aq"}, {"label": "Orb Cyan", "cls": "gel-orb gel-c"}, {"label": "Orb Blue", "cls": "gel-orb gel-b"}, {"label": "Orb Violet", "cls": "gel-orb gel-v"}, {"label": "Orb Magenta", "cls": "gel-orb gel-mg"}, {"label": "Orb Pink", "cls": "gel-orb gel-p"}, {"label": "Orb Slate", "cls": "gel-orb gel-sl"}]
def fmtApplyChip(cls):
    if ((typeof(canvas)) == "undefined") or (not canvas):
        return False
    sel = window.getSelection()
    if (not sel.rangeCount) or (not canvas.contains(sel.anchorNode)):
        return False
    range = sel.getRangeAt(0)
    try:
        const span = document.createElement("span")
        span.className = cls
        span.setAttribute("spellcheck", "false")
        if range.collapsed:
            span.appendChild(document.createTextNode(""))
            range.insertNode(span)
            const caret = document.createRange()
            caret.setStart(span.firstChild, 0)
            caret.collapse(True)
            sel.removeAllRanges()
            sel.addRange(caret)
        else:
            span.appendChild(range.extractContents())
            range.insertNode(span)
            const reselected = document.createRange()
            reselected.selectNodeContents(span)
            sel.removeAllRanges()
            sel.addRange(reselected)
        if (typeof(autoSaveCanvasContent)) == "function":
            autoSaveCanvasContent()
        if (typeof(syncTopBarWithSelection)) == "function":
            syncTopBarWithSelection()
        return True
    except Exception as e:
        return False
var chipPopupWired = False
def fmtToggleChipPopup():
    popup = document.getElementById("cp-popup")
    if not popup:
        return
    popup.hidden = not popup.hidden
def fmtWireChips():
    if fmtWireChips._done:
        return
    fmtWireChips._done = True
    grid = document.getElementById("cp-grid")
    if grid and (not grid.children.length):
        def _cbauyz_192(item):
            btn = document.createElement("button")
            btn.type = "button"
            btn.className = "cp-swatch " + item.cls
            btn.title = item.label
            btn.textContent = "Aa"
            btn.setAttribute("data-chip-class", item.cls)
            grid.appendChild(btn)
        FMT_CHIP_STYLES.forEach(_cbauyz_192)
    main = document.getElementById("cp-main-btn")
    if main:
        def _cbauyz_193(e):
            e.preventDefault()
        main.addEventListener("mousedown", _cbauyz_193)
        def _cbauyz_194():
            playAeroClickSound(600, 0.08)
            fmtToggleChipPopup()
        main.addEventListener("click", _cbauyz_194)
    chev = document.getElementById("cp-chevron-btn")
    if chev:
        def _cbauyz_195(e):
            e.preventDefault()
        chev.addEventListener("mousedown", _cbauyz_195)
        def _cbauyz_196():
            playAeroClickSound(600, 0.08)
            fmtToggleChipPopup()
        chev.addEventListener("click", _cbauyz_196)
    if grid:
        def _cbauyz_197(e):
            if e.target.closest and e.target.closest("[data-chip-class]"):
                e.preventDefault()
        grid.addEventListener("mousedown", _cbauyz_197)
        def _cbauyz_198(e):
            btn = e.target.closest("[data-chip-class]") if e.target.closest else None
            if not btn:
                return
            playAeroClickSound(600, 0.08)
            fmtApplyChip(btn.getAttribute("data-chip-class"))
        grid.addEventListener("click", _cbauyz_198)
    if not chipPopupWired:
        chipPopupWired = True
        def _cbauyz_199(ev):
            pop = document.getElementById("cp-popup")
            m = document.getElementById("cp-main-btn")
            c = document.getElementById("cp-chevron-btn")
            if (not pop) or pop.hidden:
                return
            if pop.contains(ev.target):
                return
            if (m and m.contains(ev.target)) or (c and c.contains(ev.target)):
                return
            pop.hidden = True
        document.addEventListener("click", _cbauyz_199)
        def _cbauyz_200(ev):
            if ev.key == "Escape":
                const pop = document.getElementById("cp-popup")
                if pop:
                    pop.hidden = True
        document.addEventListener("keydown", _cbauyz_200)
# ==========================================
# AQUA CHIPS (25 hand-tuned droplet pills in the Highlight section!)
# Same split-button + popup architecture as the rainbow chips!
# ==========================================
var FMT_AQUA_STYLES = [{"label": "Bubble Red", "cls": "gel-bubble-chip gel-chip-red"}, {"label": "Bubble Orange", "cls": "gel-bubble-chip gel-chip-orange"}, {"label": "Bubble Yellow", "cls": "gel-bubble-chip gel-chip-yellow"}, {"label": "Bubble Gold", "cls": "gel-bubble-chip gel-chip-gold"}, {"label": "Bubble Lime", "cls": "gel-bubble-chip gel-chip-lime"}, {"label": "Bubble Green", "cls": "gel-bubble-chip gel-chip-green"}, {"label": "Bubble Teal", "cls": "gel-bubble-chip gel-chip-teal"}, {"label": "Bubble Turquoise", "cls": "gel-bubble-chip gel-chip-turquoise"}, {"label": "Bubble Cyan", "cls": "gel-bubble-chip gel-chip-cyan"}, {"label": "Bubble Blue", "cls": "gel-bubble-chip gel-chip-blue"}, {"label": "Bubble Purple", "cls": "gel-bubble-chip gel-chip-purple"}, {"label": "Bubble Pink", "cls": "gel-bubble-chip gel-chip-pink"}, {"label": "Bubble White", "cls": "gel-bubble-chip gel-chip-white"}, {"label": "Bubble Fog", "cls": "gel-bubble-chip gel-chip-fog"}, {"label": "Bubble Slate", "cls": "gel-bubble-chip gel-chip-slate"}, {"label": "Bubble Black", "cls": "gel-bubble-chip gel-chip-black"}]
def fmtApplyAqua(cls):
    if ((typeof(canvas)) == "undefined") or (not canvas):
        return False
    sel = window.getSelection()
    if (not sel.rangeCount) or (not canvas.contains(sel.anchorNode)):
        return False
    range = sel.getRangeAt(0)
    try:
        const span = document.createElement("span")
        span.className = cls
        span.setAttribute("spellcheck", "false")
        if range.collapsed:
            span.appendChild(document.createTextNode(""))
            range.insertNode(span)
            const caret = document.createRange()
            caret.setStart(span.firstChild, 0)
            caret.collapse(True)
            sel.removeAllRanges()
            sel.addRange(caret)
        else:
            span.appendChild(range.extractContents())
            range.insertNode(span)
            const reselected = document.createRange()
            reselected.selectNodeContents(span)
            sel.removeAllRanges()
            sel.addRange(reselected)
        if (typeof(autoSaveCanvasContent)) == "function":
            autoSaveCanvasContent()
        if (typeof(syncTopBarWithSelection)) == "function":
            syncTopBarWithSelection()
        return True
    except Exception as e:
        return False
var aquaPopupWired = False
def fmtToggleAquaPopup():
    popup = document.getElementById("aq-popup")
    if not popup:
        return
    popup.hidden = not popup.hidden
def fmtWireAqua():
    if fmtWireAqua._done:
        return
    fmtWireAqua._done = True
    grid = document.getElementById("aq-grid")
    if grid and (not grid.children.length):
        def _cbauyz_201(item):
            btn = document.createElement("button")
            btn.type = "button"
            btn.className = "aq-swatch " + item.cls
            btn.title = item.label
            btn.textContent = "Aa"
            btn.setAttribute("data-aqua-class", item.cls)
            grid.appendChild(btn)
        FMT_AQUA_STYLES.forEach(_cbauyz_201)
    main = document.getElementById("aq-main-btn")
    if main:
        def _cbauyz_202(e):
            e.preventDefault()
        main.addEventListener("mousedown", _cbauyz_202)
        def _cbauyz_203():
            playAeroClickSound(600, 0.08)
            fmtToggleAquaPopup()
        main.addEventListener("click", _cbauyz_203)
    chev = document.getElementById("aq-chevron-btn")
    if chev:
        def _cbauyz_204(e):
            e.preventDefault()
        chev.addEventListener("mousedown", _cbauyz_204)
        def _cbauyz_205():
            playAeroClickSound(600, 0.08)
            fmtToggleAquaPopup()
        chev.addEventListener("click", _cbauyz_205)
    if grid:
        def _cbauyz_206(e):
            if e.target.closest and e.target.closest("[data-aqua-class]"):
                e.preventDefault()
        grid.addEventListener("mousedown", _cbauyz_206)
        def _cbauyz_207(e):
            btn = e.target.closest("[data-aqua-class]") if e.target.closest else None
            if not btn:
                return
            playAeroClickSound(600, 0.08)
            fmtApplyAqua(btn.getAttribute("data-aqua-class"))
        grid.addEventListener("click", _cbauyz_207)
    if not aquaPopupWired:
        aquaPopupWired = True
        def _cbauyz_208(ev):
            pop = document.getElementById("aq-popup")
            m = document.getElementById("aq-main-btn")
            c = document.getElementById("aq-chevron-btn")
            if (not pop) or pop.hidden:
                return
            if pop.contains(ev.target):
                return
            if (m and m.contains(ev.target)) or (c and c.contains(ev.target)):
                return
            pop.hidden = True
        document.addEventListener("click", _cbauyz_208)
        def _cbauyz_209(ev):
            if ev.key == "Escape":
                const pop = document.getElementById("aq-popup")
                if pop:
                    pop.hidden = True
        document.addEventListener("keydown", _cbauyz_209)
var FMT_PICKER_VIEW_KEY = "writeout_picker_view"
var fmtPickerTab = "default"
var fmtPickerView = "list"
try:
    const pv = localStorage.getItem(FMT_PICKER_VIEW_KEY)
    if (pv == "mini") or (pv == "list"):
        fmtPickerView = pv
except Exception as e:
    pass
def fmtRenderStylePicker():
    popup = document.getElementById("style-picker-popup")
    list = document.getElementById("style-picker-list")
    if (not popup) or (not list):
        return
    tabs = document.getElementById("style-picker-tabs")
    if tabs:
        def _cbauyz_210(btn):
            if btn.getAttribute("data-picker-tab") == fmtPickerTab:
                btn.classList.add("active")
            else:
                btn.classList.remove("active")
        tabs.querySelectorAll("[data-picker-tab]").forEach(_cbauyz_210)
    views = popup.querySelectorAll("[data-picker-view]") if popup.querySelectorAll else []
    def _cbauyz_211(btn):
        if btn.getAttribute("data-picker-view") == fmtPickerView:
            btn.classList.add("active")
        else:
            btn.classList.remove("active")
    Array.from(views).forEach(_cbauyz_211)
    isExt = fmtPickerTab == "ext"
    mini = fmtPickerView == "mini"
    items = fmtExtensionVariants() if isExt else FMT_DEFAULT_STYLES
    if mini:
        list.classList.add("mini")
    else:
        list.classList.remove("mini")
    list.innerHTML = ""
    if not items.length:
        const p = document.createElement("p")
        p.className = "style-picker-empty"
        p.textContent = "No extension styles installed yet." if isExt else "No default styles found."
        list.appendChild(p)
        return
    def _cbauyz_212(item):
        if mini:
            const btn = document.createElement("button")
            btn.type = "button"
            btn.className = "style-picker-mini"
            btn.title = item.label
            btn.setAttribute("data-picker-class", item.cls)
            if item.extId:
                btn.setAttribute("data-picker-ext", item.extId)
            const sw = document.createElement("span")
            sw.className = item.cls
            sw.textContent = "Aa"
            btn.appendChild(sw)
            list.appendChild(btn)
        else:
            const btn = document.createElement("button")
            btn.type = "button"
            btn.className = "style-picker-item"
            btn.setAttribute("data-picker-class", item.cls)
            if item.extId:
                btn.setAttribute("data-picker-ext", item.extId)
            const sw = document.createElement("span")
            sw.className = "picker-preview " + item.cls
            sw.textContent = "Ab"
            const nm = document.createElement("span")
            nm.className = "picker-name"
            nm.textContent = item.label + (" (Get)" if (item.extId and (not item.installed)) else "")
            btn.appendChild(sw)
            btn.appendChild(nm)
            list.appendChild(btn)
    items.forEach(_cbauyz_212)
def fmtOpenStylePicker(kind):
    fmtPickerTab = "ext" if (kind == "ext") else "default"
    popup = document.getElementById("style-picker-popup")
    if not popup:
        return
    popup.removeAttribute("hidden")
    fmtRenderStylePicker()
def fmtToggleStylePicker(kind):
    popup = document.getElementById("style-picker-popup")
    if not popup:
        return
    want = "ext" if (kind == "ext") else "default"
    if (not popup.hasAttribute("hidden")) and (fmtPickerTab == want):
        popup.setAttribute("hidden", "")
        return
    fmtOpenStylePicker(want)
def fmtWireStylePicker():
    group = document.getElementById("format-group-style")
    if group and (not group._fmtMouseWired):
        group._fmtMouseWired = True
        def _cbauyz_213(e):
            if e.target.closest and e.target.closest("button"):
                e.preventDefault()
        group.addEventListener("mousedown", _cbauyz_213)
    add = document.getElementById("style-add-btn")
    if add and (not add._fmtPickerWired):
        add._fmtPickerWired = True
        def _cbauyz_214():
            playAeroClickSound(600, 0.08)
            fmtToggleStylePicker("default")
        add.addEventListener("click", _cbauyz_214)
    x = document.getElementById("style-picker-x")
    if x and (not x._fmtPickerWired):
        x._fmtPickerWired = True
        def _cbauyz_215():
            const popup = document.getElementById("style-picker-popup")
            if popup:
                popup.setAttribute("hidden", "")
        x.addEventListener("click", _cbauyz_215)
    list = document.getElementById("style-picker-list")
    if list and (not list._fmtPickerWired):
        list._fmtPickerWired = True
        def _cbauyz_216(e):
            btn = e.target.closest("[data-picker-class]") if e.target.closest else None
            if not btn:
                return
            playAeroClickSound(600, 0.08)
            cls = btn.getAttribute("data-picker-class")
            extId = btn.getAttribute("data-picker-ext")
            try:
                const M = window.KeydownPacks
                if ((extId and M) and ((typeof(M.installed)) == "function")) and ((typeof(M.install)) == "function"):
                    if M.installed().indexOf(extId) == (-1):
                        M.install(extId)
                        fmtRenderStylePicker()
            except Exception as err:
                pass
            if (typeof(fmtRescueSelection)) == "function":
                def _cbauyz_217():
                    fmtApplyPickerClass(cls)
                fmtRescueSelection(_cbauyz_217)
            else:
                fmtApplyPickerClass(cls)
        list.addEventListener("click", _cbauyz_216)
    tabs = document.getElementById("style-picker-tabs")
    if tabs and (not tabs._fmtPickerWired):
        tabs._fmtPickerWired = True
        def _cbauyz_218(e):
            btn = e.target.closest("[data-picker-tab]") if e.target.closest else None
            if not btn:
                return
            playAeroClickSound(600, 0.08)
            fmtPickerTab = "ext" if (btn.getAttribute("data-picker-tab") == "ext") else "default"
            fmtRenderStylePicker()
        tabs.addEventListener("click", _cbauyz_218)
    popup = document.getElementById("style-picker-popup")
    if popup and (not popup._fmtViewWired):
        popup._fmtViewWired = True
        def _cbauyz_219(e):
            btn = e.target.closest("[data-picker-view]") if e.target.closest else None
            if not btn:
                return
            playAeroClickSound(600, 0.08)
            fmtPickerView = "mini" if (btn.getAttribute("data-picker-view") == "mini") else "list"
            try:
                localStorage.setItem(FMT_PICKER_VIEW_KEY, fmtPickerView)
            except Exception as err:
                pass
            fmtRenderStylePicker()
        popup.addEventListener("click", _cbauyz_219)
if topFormatBar:
    # 1. Handle changes from top toolbar dropdowns & pickers using data-edit-action
    @arrow
    def _cbauyz_220(e):
        action = e.target.getAttribute("data-edit-action")
        if not action:
            return
        if (action == "fontWeight") or (action == "fontSizePx"):
            # Snapshot the range: focusing the canvas may nudge the caret!
            let saved = None
            try:
                const sel = window.getSelection()
                if sel.rangeCount and canvas.contains(sel.anchorNode):
                    saved = sel.getRangeAt(0).cloneRange()
            except Exception as e:
                pass
            canvas.focus()
            try:
                if saved:
                    const sel = window.getSelection()
                    sel.removeAllRanges()
                    sel.addRange(saved)
            except Exception as e:
                pass
            if action == "fontWeight":
                fmtApplyWeight(e.target.value)
            else:
                fmtApplySizePx(e.target.value)
            autoSaveCanvasContent()
            return
        canvas.focus()
        value = e.target.value
        document.execCommand(action, False, value)
        autoSaveCanvasContent()
    topFormatBar.addEventListener("change", _cbauyz_220)
    @arrow
    def _cbauyz_221(e):
        # Handles live color picker updates if using 'input' events
        action = e.target.getAttribute("data-edit-action")
        if not action:
            return
        # Weight + size apply on commit (change) only -- never mid-keystroke!
        if (action == "fontWeight") or (action == "fontSizePx"):
            return
        canvas.focus()
        value = e.target.value
        document.execCommand(action, False, value)
        autoSaveCanvasContent()
    topFormatBar.addEventListener("input", _cbauyz_221)
    @arrow
    def _cbauyz_222(e):
        # Reset buttons strip back to the inherited color!
        reset = e.target.closest("[data-reset-action]") if e.target.closest else None
        if not reset:
            return
        playAeroClickSound(600, 0.08)
        fmtResetColor(reset.getAttribute("data-reset-action"))
        autoSaveCanvasContent()
        fmtUpdateResetButtons()
    topFormatBar.addEventListener("click", _cbauyz_222)
    # Mousedown on sidebar buttons must not steal the text selection!
    @arrow
    def _cbauyz_223(e):
        if e.target.closest and e.target.closest("button"):
            e.preventDefault()
    topFormatBar.addEventListener("mousedown", _cbauyz_223)
    @arrow
    def _cbauyz_224(e):
        # Paragraph alignment buttons!
        alignBtn = e.target.closest("[data-align]") if e.target.closest else None
        if not alignBtn:
            return
        playAeroClickSound(600, 0.08)
        fmtAlignBlocks(alignBtn.getAttribute("data-align"))
    topFormatBar.addEventListener("click", _cbauyz_224)
    # ==========================================
    # FORMAT SIDEBAR GROUPS + DOCUMENT PAGE SIZE
    # (Page size rides along inside every .KD snapshot!)
    # ==========================================
    var FMT_GROUP_KEY = "writeout_format_group"
    var KD_PAGE_SIZE_KEY = "writeout_page_size"
    var KD_PAGE_ORIENT_KEY = "writeout_page_orientation"
    var KD_PAGE_SIZES = [{"id": "kd", "name": "KD Document", "hint": "current canvas size"}, {"id": "a4", "name": "A4", "w": 794, "h": 1123}, {"id": "a5", "name": "A5", "w": 559, "h": 794}, {"id": "a3", "name": "A3", "w": 1123, "h": 1587}, {"id": "letter", "name": "Letter", "w": 816, "h": 1056}, {"id": "legal", "name": "Legal", "w": 816, "h": 1344}]
    var kdPageSizeId = "kd"
    var kdPageOrient = "portrait"
    var KD_DOC_PASSWORD_KEY = "writeout_doc_password"
    var kdDocPasswordHash = ""
    try:
        const ph = localStorage.getItem(KD_DOC_PASSWORD_KEY)
        if ph:
            kdDocPasswordHash = ph
    except Exception as e:
        pass
    # Salted sync hash (lock-screen deterrent, not encryption)!
    def kdHashPassword(pw):
        s = "writeout-doc-lock:" + String(pw)
        h1 = 0xdeadbeef
        h2 = 0x41c6ce57
        cfor let i = 0; i < s.length; i += 1:
            const ch = s.charCodeAt(i)
            h1 = Math.imul(h1 ^ ch, 2654435761)
            h2 = Math.imul(h2 ^ ch, 1597334677)
        js(r"""h1 = Math.imul(h1 ^ (h1 >>> 16), 2246822507) ^ Math.imul(h2 ^ (h2 >>> 13), 3266489909);""")
        js(r"""h2 = Math.imul(h2 ^ (h2 >>> 16), 2246822507) ^ Math.imul(h1 ^ (h1 >>> 13), 3266489909);""")
        js(r"""return ('00000000' + (h2 >>> 0).toString(16)).slice(-8) + ('00000000' + (h1 >>> 0).toString(16)).slice(-8);""")
    def kdSetDocPassword(value):
        kdDocPasswordHash = kdHashPassword(value) if value else ""
        try:
            if kdDocPasswordHash:
                localStorage.setItem(KD_DOC_PASSWORD_KEY, kdDocPasswordHash)
            else:
                localStorage.removeItem(KD_DOC_PASSWORD_KEY)
        except Exception as e:
            pass
        kdRenderDocSettings()
    var kdPendingLock = None
    def kdLockDialogEls():
        return {"overlay": document.getElementById("doc-lock-overlay"), "input": document.getElementById("doc-lock-input"), "error": document.getElementById("doc-lock-error")}
    def kdShowLockDialog():
        els = kdLockDialogEls()
        if not els.overlay:
            return
        if els.input:
            els.input.value = ""
        if els.error:
            els.error.setAttribute("hidden", "")
        els.overlay.classList.add("active")
        if els.input and ((typeof(els.input.focus)) == "function"):
            try:
                els.input.focus()
            except Exception as e:
                pass
    def kdHideLockDialog():
        els = kdLockDialogEls()
        if els.overlay:
            els.overlay.classList.remove("active")
        if els.input:
            els.input.value = ""
        kdPendingLock = None
    def kdUnlockAttempt():
        if not kdPendingLock:
            return
        els = kdLockDialogEls()
        attempt = els.input.value if els.input else ""
        if attempt and (kdHashPassword(attempt) == kdPendingLock.hash):
            const pending = kdPendingLock
            kdHideLockDialog()
            if pending.keydownText:
                kdLoadKeydownFile(pending.keydownText)
                return
            kdApplyDocSettings(pending.frontGate)
            kdLoadDocContent(pending.afterText)
        else:
            if els.error:
                els.error.removeAttribute("hidden")
            if els.input:
                els.input.value = ""
                try:
                    els.input.focus()
                except Exception as e:
                    pass
    def kdWireLockDialog():
        if kdWireLockDialog._done:
            return
        kdWireLockDialog._done = True
        overlay = document.getElementById("doc-lock-overlay")
        unlock = document.getElementById("doc-lock-unlock-btn")
        cancel = document.getElementById("doc-lock-cancel-btn")
        close = document.getElementById("doc-lock-close-btn")
        input = document.getElementById("doc-lock-input")
        if unlock:
            def _cbauyz_225():
                playAeroClickSound(700, 0.1)
                kdUnlockAttempt()
            unlock.addEventListener("click", _cbauyz_225)
        if cancel:
            def _cbauyz_226():
                playAeroClickSound(450, 0.08)
                kdHideLockDialog()
            cancel.addEventListener("click", _cbauyz_226)
        if close:
            def _cbauyz_227():
                playAeroClickSound(450, 0.08)
                kdHideLockDialog()
            close.addEventListener("click", _cbauyz_227)
        if overlay:
            def _cbauyz_228(e):
                if e.target == overlay:
                    kdHideLockDialog()
            overlay.addEventListener("click", _cbauyz_228)
        if input:
            def _cbauyz_229(e):
                if e.key == "Enter":
                    e.preventDefault()
                    kdUnlockAttempt()
            input.addEventListener("keydown", _cbauyz_229)
    # Shared .KD content loader (locked imports resume here after unlock)!
    def kdLoadDocContent(afterText):
        kdParsedFile = kdParseTabsFence(String(afterText or "").trim())
        canvasViewport.innerHTML = kdRestoreTabs(kdParsedFile.tabs) if kdParsedFile.tabs else kdRestoreTabs([{"name": "Main", "html": kdParsedFile.html}])
        kdHydrateInteractions()
        kdRenderTabs()
        kdRenderOutline()
    try:
        const sid = localStorage.getItem(KD_PAGE_SIZE_KEY)
        def _cbauyz_230(s):
            return s.id == sid
        if sid and KD_PAGE_SIZES.some(_cbauyz_230):
            kdPageSizeId = sid
        const so = localStorage.getItem(KD_PAGE_ORIENT_KEY)
        if (so == "landscape") or (so == "portrait"):
            kdPageOrient = so
    except Exception as e:
        pass
    def kdPageSizeDef(id):
        cfor let i = 0; i < KD_PAGE_SIZES.length; i += 1:
            if KD_PAGE_SIZES[i].id == id:
                return KD_PAGE_SIZES[i]
        return KD_PAGE_SIZES[0]
    # Effective canvas width (null = KD Document = no override)!
    def kdPageWidth():
        def_ = kdPageSizeDef(kdPageSizeId)
        if not def_.w:
            return None
        return Math.max(def_.w, def_.h) if (kdPageOrient == "landscape") else Math.min(def_.w, def_.h)
    # Effective canvas height: fixed sizes use their page height, KD starts extended!
    def kdPageHeight():
        def_ = kdPageSizeDef(kdPageSizeId)
        if not def_.h:
            return 1123
        return Math.min(def_.w, def_.h) if (kdPageOrient == "landscape") else Math.max(def_.w, def_.h)
    def kdApplyPageSize():
        try:
            if ((typeof(canvasViewport)) != "undefined") and canvasViewport:
                const w = kdPageWidth()
                if w:
                    canvasViewport.style.maxWidth = w + "px"
                else:
                    canvasViewport.style.removeProperty("max-width")
                canvasViewport.style.minHeight = kdPageHeight() + "px"
        except Exception as e:
            pass
        kdRenderDocSettings()
    def kdSetPageSize(id):
        kdPageSizeId = kdPageSizeDef(id).id
        try:
            localStorage.setItem(KD_PAGE_SIZE_KEY, kdPageSizeId)
        except Exception as e:
            pass
        playAeroClickSound(600, 0.08)
        kdApplyPageSize()
    def kdSetOrient(o):
        kdPageOrient = "landscape" if (o == "landscape") else "portrait"
        try:
            localStorage.setItem(KD_PAGE_ORIENT_KEY, kdPageOrient)
        except Exception as e:
            pass
        playAeroClickSound(600, 0.08)
        kdApplyPageSize()
    def kdRenderDocSettings():
        box = document.getElementById("format-page-sizes")
        if box:
            box.innerHTML = ""
            def _cbauyz_231(def_):
                btn = document.createElement("button")
                btn.type = "button"
                btn.className = "format-page-row" + (" active" if (def_.id == kdPageSizeId) else "")
                btn.setAttribute("data-page-size", def_.id)
                btn.textContent = def_.name
                box.appendChild(btn)
            KD_PAGE_SIZES.forEach(_cbauyz_231)
        pwBox = document.getElementById("format-doc-password")
        if pwBox and (document.activeElement != pwBox):
            pwBox.placeholder = "Protected - clear to unlock" if kdDocPasswordHash else "Set a password..."
        orow = document.getElementById("format-orient-row")
        if orow:
            def _cbauyz_232(btn):
                if btn.getAttribute("data-orient") == kdPageOrient:
                    btn.classList.add("active")
                else:
                    btn.classList.remove("active")
            orow.querySelectorAll("[data-orient]").forEach(_cbauyz_232)
    var FMT_GROUPS = ["main", "style", "doc"]
    def fmtStoredGroup():
        try:
            const g = localStorage.getItem(FMT_GROUP_KEY)
            if FMT_GROUPS.indexOf(g) != (-1):
                return g
        except Exception as e:
            pass
        return "main"
    def fmtSetGroup(g, silent):
        if FMT_GROUPS.indexOf(g) == (-1):
            g = "main"
        try:
            localStorage.setItem(FMT_GROUP_KEY, g)
        except Exception as e:
            pass
        if not silent:
            playAeroClickSound(600, 0.08)
        def _cbauyz_233(btn):
            if btn.getAttribute("data-fmt-group") == g:
                btn.classList.add("active")
            else:
                btn.classList.remove("active")
        document.querySelectorAll("[data-fmt-group]").forEach(_cbauyz_233)
        panes = [["format-group-main", "main"], ["format-group-style", "style"], ["format-group-document", "doc"]]
        def _cbauyz_234(pair):
            el = document.getElementById(pair[0])
            if not el:
                return
            if g == pair[1]:
                el.removeAttribute("hidden")
                if pair[1] == "doc":
                    kdRenderDocSettings()
            else:
                el.setAttribute("hidden", "")
        panes.forEach(_cbauyz_234)
    def fmtWireDocSettings():
        seg = document.querySelector(".format-segmented")
        if seg and (not seg._fmtGroupWired):
            seg._fmtGroupWired = True
            def _cbauyz_235(e):
                btn = e.target.closest("[data-fmt-group]") if e.target.closest else None
                if not btn:
                    return
                fmtSetGroup(btn.getAttribute("data-fmt-group"))
            seg.addEventListener("click", _cbauyz_235)
        box = document.getElementById("format-page-sizes")
        if box and (not box._fmtSizeWired):
            box._fmtSizeWired = True
            def _cbauyz_236(e):
                btn = e.target.closest("[data-page-size]") if e.target.closest else None
                if not btn:
                    return
                kdSetPageSize(btn.getAttribute("data-page-size"))
            box.addEventListener("click", _cbauyz_236)
        pwBox = document.getElementById("format-doc-password")
        if pwBox and (not pwBox._fmtPasswordWired):
            pwBox._fmtPasswordWired = True
            def _cbauyz_237():
                kdSetDocPassword(pwBox.value)
            pwBox.addEventListener("input", _cbauyz_237)
        orow = document.getElementById("format-orient-row")
        if orow and (not orow._fmtOrientWired):
            orow._fmtOrientWired = True
            def _cbauyz_238(e):
                btn = e.target.closest("[data-orient]") if e.target.closest else None
                if not btn:
                    return
                kdSetOrient(btn.getAttribute("data-orient"))
            orow.addEventListener("click", _cbauyz_238)
    # Front-matter document settings ride inside every .KD file!
    def kdApplyDocSettings(frontMatter):
        m = String(frontMatter or "")
        size = (m.match(regex("page_size:\\s*\"([^\"]+)\"", "")) or [])[1]
        orient = (m.match(regex("page_orientation:\\s*\"([^\"]+)\"", "")) or [])[1]
        lock = (m.match(regex("doc_password:\\s*\"([^\"]+)\"", "")) or [])[1]
        kdApplyPlainHeaders(regex("plain_headers:\\s*\"?(true|1)", "i").test(m))
        kdDocPasswordHash = lock or ""
        try:
            if kdDocPasswordHash:
                localStorage.setItem(KD_DOC_PASSWORD_KEY, kdDocPasswordHash)
            else:
                localStorage.removeItem(KD_DOC_PASSWORD_KEY)
        except Exception as e:
            pass
        kdPageSizeId = kdPageSizeDef(size).id
        kdPageOrient = orient if ((orient == "landscape") or (orient == "portrait")) else "portrait"
        try:
            localStorage.setItem(KD_PAGE_SIZE_KEY, kdPageSizeId)
            localStorage.setItem(KD_PAGE_ORIENT_KEY, kdPageOrient)
        except Exception as e:
            pass
        kdApplyPageSize()
    @arrow
    def _cbauyz_239(e):
        # Paragraph indent/outdent buttons!
        indBtn = e.target.closest("[data-indent]") if e.target.closest else None
        if not indBtn:
            return
        playAeroClickSound(600, 0.08)
        fmtIndentBlocks((-1) if (indBtn.getAttribute("data-indent") == "out") else 1)
    topFormatBar.addEventListener("click", _cbauyz_239)
# 2. Dynamic Synchronization: Update top bar controls to match selected text
def syncTopBarWithSelection():
    selection = window.getSelection()
    if (not selection.rangeCount) or (not topFormatBar):
        return
    node = selection.anchorNode
    if not node:
        return
    if node.nodeType == Node.TEXT_NODE:
        node = node.parentElement
    if (not node) or (not canvas.contains(node)):
        return
    computed = window.getComputedStyle(node)
    # Sync Font Name Dropdown
    const fontSelect = topFormatBar.querySelector("[data-edit-action=\"fontName\"]")
    if fontSelect and computed.fontFamily:
        const fontFamily = computed.fontFamily.replace(regex("['\"]+", "g"), "").toLowerCase()
        for option in fontSelect.options:
            if fontFamily.includes(option.value.toLowerCase()):
                fontSelect.value = option.value
                break
    # Sync Font Weight Dropdown (snap the caret's computed weight to the nearest step!)
    weightSelect = topFormatBar.querySelector("[data-edit-action=\"fontWeight\"]")
    if weightSelect and computed.fontWeight:
        const w = String(computed.fontWeight).toLowerCase()
        const num = 400 if (w == "normal") else (700 if (w == "bold") else parseInt(w, 10))
        if not isNaN(num):
            const steps = [300, 400, 500, 600, 700, 800, 900]
            let best = steps[0]
            let bestDist = Math.abs(num - steps[0])
            def _cbauyz_240(s):
                dist = Math.abs(num - s)
                if dist < bestDist:
                    bestDist = dist
                    best = s
            steps.forEach(_cbauyz_240)
            def _cbauyz_241(o):
                return o.value == String(best)
            const match = Array.from(weightSelect.options).some(_cbauyz_241)
            if match:
                weightSelect.value = String(best)
    # Sync Text Size Number (raw pixels -- never clobber while the user types!)
    sizeNumber = topFormatBar.querySelector("[data-edit-action=\"fontSizePx\"]")
    if (sizeNumber and computed.fontSize) and (document.activeElement != sizeNumber):
        const px = Math.round(parseFloat(computed.fontSize))
        if not isNaN(px):
            sizeNumber.value = String(px)
    # Sync Text Color Picker
    forePicker = topFormatBar.querySelector("[data-edit-action=\"foreColor\"]")
    if forePicker and computed.color:
        const hexColor = rgbToHex(computed.color)
        if hexColor:
            forePicker.value = hexColor
    # Sync Highlight Color Picker (transparent stays untouched!)
    hilitePicker = topFormatBar.querySelector("[data-edit-action=\"hiliteColor\"]")
    if hilitePicker and computed.backgroundColor:
        const hexBg = rgbToHex(computed.backgroundColor)
        if hexBg:
            hilitePicker.value = hexBg
    fmtUpdateResetButtons()
    fmtSyncAlignButtons()
# Hook synchronization into your existing canvas mouse/key events
@arrow
def _cbauyz_242():
    syncTopBarWithSelection()
canvas.addEventListener("mouseup", _cbauyz_242)
@arrow
def _cbauyz_243():
    syncTopBarWithSelection()
canvas.addEventListener("keyup", _cbauyz_243)
def printWriteoutPage():
    playAeroClickSound(700, 0.12)
    # Auto-save content state before opening print dialog
    autoSaveCanvasContent()
    # Trigger the browser print/export modal window (in Firefox, once the chips and dividers have their high-resolution pictures)
    try:
        if window.KdPrintRaster and KdPrintRaster.active:
            def _cbauyz_244():
                window.print()
            def _cbauyz_245():
                window.print()
            KdPrintRaster.prepare(document.getElementById("wysiwyg-canvas")).then(_cbauyz_244, _cbauyz_245)
            return
    except Exception as e:
        pass
    window.print()
# ==========================================
# ON-START MOBILE REDIRECT ENGINE
# ==========================================
def checkAndRedirectMobile():
    # 1. Set your target mobile page URL here
    # (Relative to this page at /writeout/, so it lands on /writeout/mobile/index.html!)
    mobileTargetUrl = "mobile/index.html"
    # 2. Detect mobile via screen width (e.g., tablets/phones under 768px) and User Agent regex
    isMobileScreen = window.innerWidth <= 768
    isMobileUserAgent = regex("Android|webOS|iPhone|iPad|iPod|BlackBerry|IEMobile|Opera Mini", "i").test(navigator.userAgent)
    # 3. Redirect if on mobile AND not already on a mobile page (prevents infinite loops);
    #    a phone page (this app's own New-style phone copy) never redirects
    if document.documentElement.hasAttribute("data-os-phone") or window.location.pathname.includes("/mobile/"):
        return
    if isMobileScreen or isMobileUserAgent:
        # the mobile style used last: New (this app in phone mode) or Classic (the separate mobile app)
        let style = "new"
        try:
            style = localStorage.getItem("radii-mobile-style-writeout") or "new"
        except Exception as e:
            pass
        window.location.href = mobileTargetUrl if (style == "classic") else "mobile/new/"
# Run automatically the exact moment the DOM loads on start
window.addEventListener("DOMContentLoaded", checkAndRedirectMobile)
# ==========================================
# PART 13: IMPORT HYDRATION (REVIVE IMPORTED CONTROLS)
# innerHTML hydration drops all listeners — this pass re-attaches every
# interactive behavior (state seeded from the surviving markup!), so an
# opened file works exactly like freshly typed formatting!
# ==========================================
var kdWiredSet = new WeakSet()
def kdWireOnce(el, fn):
    if (not el) or kdWiredSet.has(el):
        return False
    try:
        fn(el)
    except Exception as e:
        pass
    kdWiredSet.add(el)
    return True
def kdNum(text, fallback):
    m = String(text or "").match(regex("(-?\\d+(?:\\.\\d+)?)", ""))
    return parseFloat(m[1]) if m else fallback
def kdBaseLabel(text):
    t = String(text or "")
    i = t.lastIndexOf(":")
    return (t.substring(0, i) if (i > 0) else t).trim()
def kdHydrateInteractions(root):
    scope = root or (canvas if ((typeof(canvas)) != "undefined") else None)
    if (not scope) or (not scope.querySelectorAll):
        return 0
    wired = 0
    def _cbauyz_246(sel, fn):
        def _cbauyz_247(el):
            if kdWireOnce(el, fn):
                wired += 1
        scope.querySelectorAll(sel).forEach(_cbauyz_247)
    each = _cbauyz_246
    # --- Foldout panels (::foldout): arrow orb toggles collapse! ---
    def _cbauyz_248(orb):
        panel = orb.closest(".aero-foldout-panel")
        def _cbauyz_249():
            playAeroClickSound(450, 0.1)
            if panel:
                panel.classList.toggle("panel-collapsed")
        orb.addEventListener("click", _cbauyz_249)
    each(".aero-foldout-panel .foldout-arrow-orb", _cbauyz_248)
    # --- Foldout tab applet (~FN~): responsive blip! ---
    def _cbauyz_250(el):
        def _cbauyz_251():
            playAeroClickSound(500, 0.15)
        el.addEventListener("click", _cbauyz_251)
    each(".applet-foldout-tab", _cbauyz_250)
    # --- Aqua switch applet (~TS~): on/off toggle! ---
    def _cbauyz_252(el):
        def _cbauyz_253():
            playAeroClickSound(650, 0.08)
            el.classList.toggle("turned-on")
        el.addEventListener("click", _cbauyz_253)
    each(".applet-aqua-switch", _cbauyz_252)
    # --- State button applet (~TB~): green/red toggle! ---
    def _cbauyz_254(el):
        def _cbauyz_255():
            if el.classList.contains("state-green"):
                playAeroClickSound(400, 0.12)
                el.classList.remove("state-green")
                el.classList.add("state-red")
            else:
                playAeroClickSound(650, 0.08)
                el.classList.remove("state-red")
                el.classList.add("state-green")
        el.addEventListener("click", _cbauyz_255)
    each(".applet-state-button", _cbauyz_254)
    # --- Volume dial applet (~VD~): level seeded from its own label! ---
    def _cbauyz_256(el):
        label = el.querySelector("span")
        knob = el.querySelector(".dial-knob")
        level = kdNum(label.textContent.split(":").pop(), 0) if label else 0
        def _cbauyz_257():
            level = (level + 25) % 125
            if label:
                label.textContent = ((kdBaseLabel(label.textContent) + ": ") + level) + "%"
            if knob:
                knob.style.transform = f"rotate({(level / 100) * 270}deg)"
            playAeroClickSound(400 + (level * 2), 0.08)
        el.addEventListener("click", _cbauyz_257)
    each(".applet-volume-dial", _cbauyz_256)
    # --- Battery cell applet (~BC~): capacity seeded from lit blocks! ---
    def _cbauyz_258(el):
        blocks = el.querySelectorAll(".juice-block")
        capacity = 0
        def _cbauyz_259(b):
            if not b.classList.contains("drain"):
                capacity += 1
        blocks.forEach(_cbauyz_259)
        if not blocks.length:
            capacity = 3
        def _cbauyz_260():
            capacity = 3 if (capacity == 0) else (capacity - 1)
            playAeroClickSound(300 + (capacity * 100), 0.1)
            def _cbauyz_261(block, idx):
                if idx < capacity:
                    block.classList.remove("drain")
                else:
                    block.classList.add("drain")
            blocks.forEach(_cbauyz_261)
        el.addEventListener("click", _cbauyz_260)
    each(".applet-battery-cell", _cbauyz_258)
    # --- Calendar desk applet (~CD~): responsive blip! ---
    def _cbauyz_262(el):
        def _cbauyz_263():
            playAeroClickSound(700, 0.05)
        el.addEventListener("click", _cbauyz_263)
    each(".applet-calendar-desk", _cbauyz_262)
    # --- Star rating applet (~SR~): rating seeded from glowing stars! ---
    def _cbauyz_264(el):
        rating = el.querySelectorAll(".rating-star-node.star-glow").length
        def _cbauyz_265():
            rating = (rating + 1) % 4
            playAeroClickSound(600 + (rating * 50), 0.06)
            def _cbauyz_266(star, idx):
                if idx < rating:
                    star.classList.add("star-glow")
                else:
                    star.classList.remove("star-glow")
            el.querySelectorAll(".rating-star-node").forEach(_cbauyz_266)
        el.addEventListener("click", _cbauyz_265)
    each(".applet-star-rating", _cbauyz_264)
    # --- Counter badge applet (~CC~): count seeded from its own orb! ---
    def _cbauyz_267(el):
        orb = el.querySelector(".badge-count-orb")
        count = kdNum(orb.textContent, 0) if orb else 0
        def _cbauyz_268():
            count += 1
            playAeroClickSound(800, 0.05)
            if orb:
                orb.textContent = count
        el.addEventListener("click", _cbauyz_268)
    each(".applet-counter-badge", _cbauyz_267)
    # --- Security latch applet (~LK~): lock state seeded from its label! ---
    def _cbauyz_269(el):
        icon = el.querySelector(".latch-icon-frame")
        label = el.querySelector("span:not(.latch-icon-frame)")
        baseName = kdBaseLabel(label.textContent) if label else ""
        locked = not (label and regex("OPEN", "").test(label.textContent))
        def _cbauyz_270():
            locked = not locked
            if not locked:
                playAeroClickSound(900, 0.15)
                el.classList.add("latch-unlocked")
                if icon:
                    icon.textContent = "🔓"
                if label:
                    label.textContent = baseName + ": OPEN"
            else:
                playAeroClickSound(350, 0.12)
                el.classList.remove("latch-unlocked")
                if icon:
                    icon.textContent = "🔒"
                if label:
                    label.textContent = baseName + ": LOCKED"
        el.addEventListener("click", _cbauyz_270)
    each(".applet-security-latch", _cbauyz_269)
    # --- Playback ribbon applet (~PR~): play/pause progress! ---
    def _cbauyz_271(el):
        fill = el.querySelector(".playback-fill-fluid")
        activeInterval = None
        percent = kdNum(fill.style.width, 0) if fill else 0
        def _cbauyz_272():
            if activeInterval:
                clearInterval(activeInterval)
                activeInterval = None
                playAeroClickSound(400, 0.05)
            else:
                playAeroClickSound(600, 0.05)
                @arrow
                def _cbauyz_273():
                    percent = 0 if (percent >= 100) else (percent + 2)
                    bar = el.querySelector(".playback-fill-fluid")
                    if bar:
                        bar.style.width = percent + "%"
                activeInterval = setInterval(_cbauyz_273, 100)
        el.addEventListener("click", _cbauyz_272)
    each(".applet-playback-ribbon", _cbauyz_271)
    # --- CPU gauge applet (~CR~): needle step seeded from its angle! ---
    def _cbauyz_274(el):
        angles = [-90, -45, 0, 45, 90]
        needle = el.querySelector(".gauge-needle-vector")
        step = 0
        if needle:
            const found = angles.indexOf(kdNum(needle.style.transform, 0))
            if found != (-1):
                step = found
        def _cbauyz_275():
            step = (step + 1) % angles.length
            playAeroClickSound(500 + (step * 80), 0.06)
            pin = el.querySelector(".gauge-needle-vector")
            if pin:
                pin.style.transform = f"rotate({angles[step]}deg)"
        el.addEventListener("click", _cbauyz_275)
    each(".applet-cpu-gauge", _cbauyz_274)
    # --- Stepper mesh applet (~SI~): value seeded from its label! ---
    def _cbauyz_276(el):
        label = el.querySelector("span")
        val = kdNum(label.textContent, 1) if label else 1
        if not val:
            val = 1
        def _cbauyz_277():
            val += 1
            playAeroClickSound(750, 0.04)
            if label:
                label.textContent = (kdBaseLabel(label.textContent) + ": ") + val
        el.addEventListener("click", _cbauyz_277)
    each(".applet-stepper-mesh", _cbauyz_276)
    # --- Hydro orb applet (~ORB~): alert state seeded from its orb class! ---
    def _cbauyz_278(el):
        label = el.querySelector("span")
        baseName = kdBaseLabel(label.textContent) if label else ""
        state = 0
        if el.classList.contains("orb-yellow"):
            state = 1
        elif el.classList.contains("orb-red"):
            state = 2
        def _cbauyz_279():
            state = (state + 1) % 3
            el.className = "applet-hydro-orb"
            tag = el.querySelector("span")
            if state == 0:
                playAeroClickSound(700, 0.06)
                el.classList.add("orb-blue")
                if tag:
                    tag.textContent = baseName + ": SAFE"
            elif state == 1:
                playAeroClickSound(550, 0.08)
                el.classList.add("orb-yellow")
                if tag:
                    tag.textContent = baseName + ": WARN"
            else:
                playAeroClickSound(350, 0.12)
                el.classList.add("orb-red")
                if tag:
                    tag.textContent = baseName + ": CRIT"
        el.addEventListener("click", _cbauyz_279)
    each(".applet-hydro-orb", _cbauyz_278)
    # --- Lock slider applet (~SLS~): seeded from its unlocked class! ---
    def _cbauyz_280(el):
        open = el.classList.contains("unlocked-state")
        def _cbauyz_281():
            open = not open
            if open:
                playAeroClickSound(850, 0.1)
                el.classList.add("unlocked-state")
            else:
                playAeroClickSound(400, 0.08)
                el.classList.remove("unlocked-state")
        el.addEventListener("click", _cbauyz_281)
    each(".applet-lock-slider", _cbauyz_280)
    # --- Gadget clocks (~VM~ / ~TIM~): restart the second hand! ---
    def _cbauyz_282(el):
        @arrow
        def _cbauyz_283():
            now = new Date()
            hand = el.querySelector(".clock-hand-vector")
            if hand:
                hand.style.transform = f"rotate({now.getSeconds() * 6}deg)"
        setInterval(_cbauyz_283, 1000)
    each(".applet-gadget-clock", _cbauyz_282)
    def _cbauyz_284(el):
        @arrow
        def _cbauyz_285():
            now = new Date()
            pointer = el.querySelector(".gadget-clock-hand")
            if pointer:
                pointer.style.transform = f"rotate({now.getSeconds() * 6}deg)"
        setInterval(_cbauyz_285, 1000)
    each(".applet-gadget-system-clock", _cbauyz_284)
    # --- Metal trigger applet (~MT~): play state seeded from its class! ---
    def _cbauyz_286(el):
        label = el.querySelector("span")
        baseName = label.textContent.replace(regex("^[▶■]\\s*", ""), "") if label else ""
        playing = el.classList.contains("trigger-playing")
        def _cbauyz_287():
            playing = not playing
            playAeroClickSound(650 if playing else 450, 0.08)
            el.className = "applet-metal-trigger"
            tag = el.querySelector("span")
            if playing:
                el.classList.add("trigger-playing")
                if tag:
                    tag.textContent = f"■ {baseName}"
            else:
                if tag:
                    tag.textContent = f"▶ {baseName}"
        el.addEventListener("click", _cbauyz_287)
    each(".applet-metal-trigger", _cbauyz_286)
    # --- Inset check applet (~IC~): stateless check toggle! ---
    def _cbauyz_288(el):
        def _cbauyz_289():
            playAeroClickSound(600, 0.05)
            el.classList.toggle("box-checked")
        el.addEventListener("click", _cbauyz_289)
    each(".applet-inset-check", _cbauyz_288)
    # --- Hex swatch applet (~HEX~): stateless active toggle! ---
    def _cbauyz_290(el):
        def _cbauyz_291():
            playAeroClickSound(750, 0.05)
            el.classList.toggle("swatch-active")
        el.addEventListener("click", _cbauyz_291)
    each(".dev-chip-hex", _cbauyz_290)
    # --- Signal node applet (~SG~): link state seeded from its class! ---
    def _cbauyz_292(el):
        label = el.querySelector("span")
        baseName = kdBaseLabel(label.textContent) if label else ""
        connected = not el.classList.contains("sig-disconnect")
        def _cbauyz_293():
            connected = not connected
            if connected:
                playAeroClickSound(800, 0.05)
                el.classList.remove("sig-disconnect")
                if label:
                    label.textContent = baseName + ": CONNECTED"
            else:
                playAeroClickSound(300, 0.12)
                el.classList.add("sig-disconnect")
                if label:
                    label.textContent = baseName + ": DISCONNECT"
        el.addEventListener("click", _cbauyz_293)
    each(".av-chip-signal", _cbauyz_292)
    # --- Circuit node strips (~CN-*~): responsive blip! ---
    def _cbauyz_294(el):
        def _cbauyz_295():
            playAeroClickSound(750, 0.05)
        el.addEventListener("click", _cbauyz_295)
    each(".megachip-circuit-node", _cbauyz_294)
    # --- Voice tag applet (~VO~): playback flag seeded from its label! ---
    def _cbauyz_296(el):
        label = el.querySelector("span")
        baseName = label.textContent.replace(regex("^[🔊⏳]\\s*(PLAYING|PLAY DICTATION):\\s*", ""), "") if label else ""
        playing = not (not (label and label.textContent.includes("PLAYING")))
        def _cbauyz_297():
            playing = not playing
            playAeroClickSound(500 if playing else 350, 0.2)
            if label:
                label.textContent = f"⏳ PLAYING: {baseName}" if playing else f"🔊 PLAY DICTATION: {baseName}"
        el.addEventListener("click", _cbauyz_297)
    each(".jr-chip-voice-tag", _cbauyz_296)
    # --- Wax stamp applet (~WS~): deep seal thud! ---
    def _cbauyz_298(el):
        def _cbauyz_299():
            playAeroClickSound(250, 0.15)
        el.addEventListener("click", _cbauyz_299)
    each(".jr-chip-wax-stamp", _cbauyz_298)
    # --- Neon node applet (~NO~): alert state seeded from its node class! ---
    def _cbauyz_300(el):
        label = el.querySelector("span")
        baseName = kdBaseLabel(label.textContent) if label else ""
        cycleState = 0
        if el.classList.contains("node-yellow"):
            cycleState = 1
        elif el.classList.contains("node-pink"):
            cycleState = 2
        def _cbauyz_301():
            cycleState = (cycleState + 1) % 3
            el.className = "applet-neon-node"
            tag = el.querySelector("span")
            if cycleState == 0:
                playAeroClickSound(750, 0.05)
                el.classList.add("node-cyan")
                if tag:
                    tag.textContent = baseName + ": INFO"
            elif cycleState == 1:
                playAeroClickSound(550, 0.08)
                el.classList.add("node-yellow")
                if tag:
                    tag.textContent = baseName + ": WARN"
            else:
                playAeroClickSound(350, 0.12)
                el.classList.add("node-pink")
                if tag:
                    tag.textContent = baseName + ": ALERT"
        el.addEventListener("click", _cbauyz_301)
    each(".applet-neon-node", _cbauyz_300)
    # --- Latch toggle applet (~LS~): seeded from its active class! ---
    def _cbauyz_302(el):
        active = el.classList.contains("latch-active-state")
        def _cbauyz_303():
            active = not active
            playAeroClickSound(800 if active else 400, 0.08)
            if active:
                el.classList.add("latch-active-state")
            else:
                el.classList.remove("latch-active-state")
        el.addEventListener("click", _cbauyz_303)
    each(".applet-latch-toggle", _cbauyz_302)
    # --- Progress capsule applet (~PT~): fill seeded from its own bar! ---
    def _cbauyz_304(el):
        fill = el.querySelector(".capsule-fluid-fill")
        fillWidth = kdNum(fill.style.width, 35) if fill else 35
        def _cbauyz_305():
            fillWidth = 15 if (fillWidth >= 95) else (fillWidth + 20)
            playAeroClickSound(550 + fillWidth, 0.05)
            bar = el.querySelector(".capsule-fluid-fill")
            if bar:
                bar.style.width = fillWidth + "%"
        el.addEventListener("click", _cbauyz_305)
    each(".jr-progress-capsule", _cbauyz_304)
    # --- Dot matrix applet (~RD~): rating seeded from glowing beads! ---
    def _cbauyz_306(el):
        rating = el.querySelectorAll(".matrix-bead.bead-glow").length
        def _cbauyz_307():
            rating = (rating + 1) % 4
            playAeroClickSound(600, 0.05)
            def _cbauyz_308(bead, idx):
                if idx < rating:
                    bead.classList.add("bead-glow")
                else:
                    bead.classList.remove("bead-glow")
            el.querySelectorAll(".matrix-bead").forEach(_cbauyz_308)
        el.addEventListener("click", _cbauyz_307)
    each(".jr-dot-matrix", _cbauyz_306)
    # --- Latch lock applet (~LL~): seeded from its secure class! ---
    def _cbauyz_309(el):
        secure = el.classList.contains("latch-secure")
        def _cbauyz_310():
            secure = not secure
            playAeroClickSound(850 if secure else 350, 0.1)
            if secure:
                el.classList.add("latch-secure")
            else:
                el.classList.remove("latch-secure")
        el.addEventListener("click", _cbauyz_310)
    each(".jr-latch-lock", _cbauyz_309)
    # --- Cockpit horizon block (::horizon): pitch step seeded from its line! ---
    def _cbauyz_311(el):
        angles = [-15, 0, 15, 30, 0]
        pitch = el.querySelector(".horizon-pitch-line")
        currentStep = 0
        if pitch:
            const found = angles.indexOf(kdNum(pitch.style.transform, 0))
            if found != (-1):
                currentStep = found
        def _cbauyz_312():
            currentStep = (currentStep + 1) % angles.length
            playAeroClickSound(550, 0.06)
            line = el.querySelector(".horizon-pitch-line")
            if line:
                line.style.transform = f"rotate({angles[currentStep]}deg) translateY({angles[currentStep] * (-0.5)}px)"
        el.addEventListener("click", _cbauyz_312)
    each(".writedown-horizon-block", _cbauyz_311)
    # --- Sketchpad console (::draw): rewire the paint engine (fresh strokes)! ---
    def _cbauyz_313(box):
        paintCanvas = box.querySelector("canvas.draw-surface-canvas")
        if not paintCanvas:
            return
        ctx = None
        try:
            ctx = paintCanvas.getContext("2d")
        except Exception as e:
            pass
        if not ctx:
            return
        ctx.lineCap = "round"
        ctx.lineJoin = "round"
        colorPicker = box.querySelector(".draw-picker-orb")
        sizeSlider = box.querySelector(".brush-size-slider")
        opacitySlider = box.querySelector(".brush-opacity-slider")
        clearBtn = box.querySelector(".draw-clear-orb")
        isDrawing = False
        lastX = 0
        lastY = 0
        def coords(evt):
            rect = paintCanvas.getBoundingClientRect()
            return {"x": (evt.clientX - rect.left) * (paintCanvas.width / rect.width), "y": (evt.clientY - rect.top) * (paintCanvas.height / rect.height)}
        def _cbauyz_314(evt):
            isDrawing = True
            c = coords(evt)
            lastX = c.x
            lastY = c.y
        paintCanvas.addEventListener("mousedown", _cbauyz_314)
        def _cbauyz_315(evt):
            if not isDrawing:
                return
            c = coords(evt)
            baseHex = colorPicker.value if colorPicker else "#0369a1"
            alpha = (opacitySlider.value / 100) if opacitySlider else 1
            r = parseInt(baseHex.slice(1, 3), 16)
            g = parseInt(baseHex.slice(3, 5), 16)
            b = parseInt(baseHex.slice(5, 7), 16)
            ctx.beginPath()
            ctx.moveTo(lastX, lastY)
            ctx.lineTo(c.x, c.y)
            ctx.strokeStyle = f"rgba({r}, {g}, {b}, {alpha})"
            ctx.lineWidth = sizeSlider.value if sizeSlider else 4
            ctx.stroke()
            lastX = c.x
            lastY = c.y
        paintCanvas.addEventListener("mousemove", _cbauyz_315)
        def _cbauyz_316():
            isDrawing = False
        paintCanvas.addEventListener("mouseup", _cbauyz_316)
        def _cbauyz_317():
            isDrawing = False
        paintCanvas.addEventListener("mouseleave", _cbauyz_317)
        if clearBtn:
            def _cbauyz_318():
                playAeroClickSound(350, 0.1)
                ctx.clearRect(0, 0, paintCanvas.width, paintCanvas.height)
            clearBtn.addEventListener("click", _cbauyz_318)
    each(".aero-draw-console", _cbauyz_313)
    return wired
# ==========================================
# PART 14: RIGHT FORMAT SIDEBAR (REMOVE FORMATTING)
# Buttons act on the text selection when one exists inside the canvas,
# otherwise they act on the whole document. The scope hint says which!
# ==========================================
var fmtWired = False
var FMT_HIGHLIGHT_SEL = ".gel-orb, .gel-bubble-chip, .aero-tag-chip, .aero-glass-badge-chip, " + "span[class*=\"gel-chip-\"], span[class*=\"megachip-\"], span[class*=\"droplet-\"]"
var FMT_EFFECT_SEL = ((".spark-text, .sparklet-text, .liquid-underline, .glossy-border-badge, .cyber-glow-spark, " + ".liquid-text-glow, .aqua-bubble-text, .reflected-text-block, .embossed-glass-text, ") + ".kinetic-wave-text, span[class*=\"effect-\"], span[class*=\"mkt-\"], span[class*=\"orange-hl-\"], ") + "span[class*=\"dev-chip-\"], span[class*=\"av-chip-\"], span[class*=\"jr-chip-\"]"
var FMT_INLINE_TAGS = "b, strong, i, em, u, strike, s, font"
# The live range when text is selected, else a range over the whole canvas!
def fmtScopeRange():
    sel = window.getSelection()
    if sel.rangeCount:
        const r = sel.getRangeAt(0)
        if (not sel.isCollapsed) and canvas.contains(r.commonAncestorContainer):
            return {"range": r, "whole": False}
    full = document.createRange()
    full.selectNodeContents(canvas)
    return {"range": full, "whole": True}
def fmtScopeEl(scope):
    container = scope.range.commonAncestorContainer
    root = container.parentElement if (container.nodeType == Node.TEXT_NODE) else container
    return root if (root and canvas.contains(root)) else canvas
def fmtUpdateScopeHint():
    hint = document.getElementById("format-scope-hint")
    if ((not hint) or ((typeof(canvas)) == "undefined")) or (not canvas):
        return
    hint.textContent = "Scope: Document" if fmtScopeRange().whole else "Scope: Selection"
def fmtUnwrap(el):
    # Lift real child nodes (never flatten!) so nested styles survive!
    parent = el.parentNode
    moved = []
    while el.firstChild:
        const kid = el.firstChild
        parent.insertBefore(kid, el)
        moved.push(kid)
    parent.removeChild(el)
    return moved[moved.length - 1] if moved.length else None
# Unwrap only when truly bare (an emptied style="" still counts as an attribute)!
def fmtStripBare(el):
    try:
        if (el.hasAttribute and el.hasAttribute("style")) and (not (el.getAttribute("style") or "").trim()):
            el.removeAttribute("style")
    except Exception as e:
        pass
    if not el.attributes.length:
        fmtUnwrap(el)
# Self + every ancestor up to the canvas — nested styles hide up there!
def fmtScopeChain(scopeEl):
    chain = [scopeEl]
    p = scopeEl.parentElement
    while p and ((((typeof(canvas)) == "undefined") or (not canvas)) or canvas.contains(p)):
        chain.push(p)
        p = p.parentElement
    return chain
# One shared, mutation-proof sweep: snapshot candidates + the original range
# ONCE, then test each candidate against the snapshot (never live nodes)!
def fmtEachTouching(scopeEl, range, collect, fn, strict):
    cac = range.commonAncestorContainer
    cacPar = cac.parentElement if ((cac.nodeType == Node.TEXT_NODE) and cac.parentElement) else None
    root = None
    snap = None
    try:
        const node = cac
        const el = node.parentElement if (node.nodeType == Node.TEXT_NODE) else node
        if el and el.closest:
            const block = el.closest("div, p, li, h1, h2, h3, blockquote")
            if block and canvas.contains(block):
                root = block
        if not root:
            root = canvas
        const preS = range.cloneRange()
        preS.selectNodeContents(root)
        preS.setEnd(range.startContainer, range.startOffset)
        const preE = range.cloneRange()
        preE.selectNodeContents(root)
        preE.setEnd(range.endContainer, range.endOffset)
        snap = {"s": preS.toString().length, "e": preE.toString().length}
    except Exception as e:
        snap = None
    def _cbauyz_319(el):
        if (not el) or (el == cac):
            return True
        if cacPar:
            if el == cacPar:
                return True
            try:
                return cacPar.contains(el) and (el != cacPar)
            except Exception as e:
                return False
        try:
            return not (not (cac.contains and cac.contains(el)))
        except Exception as e:
            return False
    owned = _cbauyz_319
    def _cbauyz_320(el):
        # Strict mode (property stripping) skips ancestor context; unwrap
        # mode keeps it — matching wrappers ARE the style being removed!
        if strict and (not owned(el)):
            return False
        if snap and root:
            try:
                const r = document.createRange()
                r.selectNodeContents(root)
                r.setEnd(el, 0)
                const s = r.toString().length
                const e = s + (el.textContent or "").length
                return (s < snap.e) and (e > snap.s)
            except Exception as err:
                return False
        try:
            return range.intersectsNode(el)
        except Exception as err:
            return False
    touches = _cbauyz_320
    cands = collect()
    count = 0
    def _cbauyz_321(el):
        if (not el) or (el.isConnected == False):
            return
        if touches(el) and fn(el):
            count += 1
    cands.forEach(_cbauyz_321)
    return count
# Unwrap every matching element touched by the scope (self included)!
def fmtStripInScope(selector):
    if ((typeof(canvas)) == "undefined") or (not canvas):
        return 0
    scope = fmtScopeRange()
    scopeEl = fmtScopeEl(scope)
    descs = Array.from(scopeEl.querySelectorAll(selector)).reverse() if scopeEl.querySelectorAll else []
    def _cbauyz_322(el):
        if not el.matches:
            return False
        try:
            return el.matches(selector)
        except Exception as e:
            return False
    chain = fmtScopeChain(scopeEl).filter(_cbauyz_322)
    def _cbauyz_323():
        return descs.concat(chain)
    def _cbauyz_324(el):
        fmtUnwrap(el)
        return True
    return fmtEachTouching(scopeEl, scope.range, _cbauyz_323, _cbauyz_324, False)
# Run an execCommand across the scope, restoring the caret afterwards!
# Manual fallback when execCommand is missing: unwrap the tag itself!
def fmtUnwrapTagsInScope(tagList):
    if ((typeof(canvas)) == "undefined") or (not canvas):
        return 0
    scope = fmtScopeRange()
    scopeEl = fmtScopeEl(scope)
    count = 0
    def _cbauyz_325(s):
        return s.trim().toUpperCase()
    tags = tagList.split(",").map(_cbauyz_325)
    walker = document.createTreeWalker(scopeEl, NodeFilter.SHOW_ELEMENT)
    found = []
    let n
    js(r"""while ((n = walker.nextNode())) {
        if (tags.indexOf(n.tagName) !== -1) found.push(n);
    }""")
    found.reverse()
    def _cbauyz_326(el):
        if (tags.indexOf(el.tagName) != (-1)) and (found.indexOf(el) == (-1)):
            found.push(el)
    fmtScopeChain(scopeEl).forEach(_cbauyz_326)
    def _cbauyz_327():
        return found
    def _cbauyz_328(el):
        fmtUnwrap(el)
        return True
    return fmtEachTouching(scopeEl, scope.range, _cbauyz_327, _cbauyz_328, False)
var FMT_STYLE_TAGS = ["B", "STRONG", "I", "EM", "U", "STRIKE", "S", "A", "CODE"]
var FMT_STYLE_SPAN_SEL = ((FMT_HIGHLIGHT_SEL + ", ") + FMT_EFFECT_SEL) + ", span[class*=\"orange-hl-\"], span[class*=\"green-hl-\"], span[class*=\"blue-hl-\"], span[class*=\"pool-hl-\"], span[class*=\"mkt-cp-\"], span[class*=\"bcp-\"], span[class*=\"pill-hl-\"], span[class*=\"hl-\"], span[class*=\"cp-\"], span[class*=\"aq-\"]"
def _cbauyz_329(v):
    return ((v == "bold") or (v == "bolder")) or (parseInt(v, 10) >= 600)
def _cbauyz_330(v):
    return (v == "italic") or (v == "oblique")
def _cbauyz_331(v):
    return not (not (v or "").trim())
def _cbauyz_332(v):
    return (v or "").indexOf("underline") != (-1)
def _cbauyz_333(v):
    return (v or "").indexOf("line-through") != (-1)
var FMT_INLINE_PROPS = [{"prop": "fontWeight", "cssProp": "font-weight", "css": "bold", "label": "Bold", "test": _cbauyz_329}, {"prop": "fontStyle", "cssProp": "font-style", "css": "italic", "label": "Italic", "test": _cbauyz_330}, {"prop": "fontSize", "cssProp": "font-size", "css": "18px", "label": "Size", "test": _cbauyz_331}, {"prop": "textDecoration", "cssProp": "text-decoration", "css": "underline", "label": "Underline", "test": _cbauyz_332}, {"prop": "textDecoration", "cssProp": "text-decoration", "css": "line-through", "label": "Strikethrough", "test": _cbauyz_333}]
def fmtCheckInline(el, consider):
    if (not el) or (not el.style):
        return
    def _cbauyz_334(rule):
        v = ""
        try:
            v = el.style[rule.prop] or ""
        except Exception as e:
            pass
        if rule.test(v):
            consider((("inline:" + rule.prop) + ":") + rule.css, {"kind": "inline", "prop": rule.prop, "cssProp": rule.cssProp, "css": rule.css, "label": rule.label, "el": el})
    FMT_INLINE_PROPS.forEach(_cbauyz_334)
def fmtTagLabel(tag):
    switch tag:
        case "B", "STRONG":
            return "Bold"
        case "I", "EM":
            return "Italic"
        case "U":
            return "Underline"
        case "STRIKE", "S":
            return "Strikethrough"
        case "FONT":
            return "Font"
        case "A":
            return "Link"
        case "CODE":
            return "Code"
        default:
            return tag
# Extra selector covering every Keydown style pack!
def fmtPackSuffix():
    sels = []
    try:
        const M = window.KeydownPacks
        if ((not M) or (not M.catalog)) or ((typeof(M.installed)) != "function"):
            return ""
        const installed = M.installed()
        def _cbauyz_335(ext):
            if installed.indexOf(ext.id) == (-1):
                return
            variants = []
            if (ext.kind == "style-pack") and Array.isArray(ext.styles):
                variants = ext.styles
            elif (ext.kind == "toolbar-style") and ext.toolbarClass:
                variants = [{"className": ext.toolbarClass}]
            def _cbauyz_336(v):
                if v.className:
                    sels.push("span." + String(v.className).trim().split(regex("\\s+", "")).join("."))
            variants.forEach(_cbauyz_336)
        M.catalog.forEach(_cbauyz_335)
    except Exception as e:
        pass
    return (", " + sels.join(", ")) if sels.length else ""
# Every removable style touching the current selection!
def fmtDetectStyles():
    found = []
    if ((typeof(canvas)) == "undefined") or (not canvas):
        return found
    sel = window.getSelection()
    if (not sel.rangeCount) or sel.isCollapsed:
        return found
    range = sel.getRangeAt(0)
    if not canvas.contains(range.commonAncestorContainer):
        return found
    seen = {}
    def _cbauyz_337(key, style):
        try:
            if not range.intersectsNode(style.el):
                return
        except Exception as e:
            return
        if seen[key]:
            return
        seen[key] = True
        found.push(style)
    consider = _cbauyz_337
    def _cbauyz_338(el):
        if (not el) or (not el.tagName):
            return
        tag = el.tagName
        if FMT_STYLE_TAGS.indexOf(tag) != (-1):
            consider("tag:" + tag, {"kind": "tag", "tag": tag, "label": fmtTagLabel(tag), "el": el})
        elif tag == "SPAN":
            if el.className and ((typeof(el.matches)) == "function"):
                try:
                    if el.matches(FMT_STYLE_SPAN_SEL + fmtPackSuffix()):
                        consider("cls:" + el.className, {"kind": "cls", "cls": el.className, "label": el.className, "el": el})
                except Exception as e:
                    pass
            fmtCheckInline(el, consider)
    checkEl = _cbauyz_338
    container = range.commonAncestorContainer
    root = container.parentElement if (container.nodeType == Node.TEXT_NODE) else container
    scopeEl = root if (root and canvas.contains(root)) else canvas
    checkEl(scopeEl)
    if scopeEl.querySelectorAll:
        scopeEl.querySelectorAll("b, strong, i, em, u, strike, s, a, code, span").forEach(checkEl)
    # Walk UP too: nested styles live on ancestors above the common ancestor!
    ancestor = scopeEl.parentElement
    while ancestor and canvas.contains(ancestor):
        checkEl(ancestor)
        ancestor = ancestor.parentElement
    return found
# Run fn while keeping the user's selection anchored by block offsets!
def fmtRescueSelection(fn):
    sel = window.getSelection()
    saved = None
    if sel.rangeCount:
        const r = sel.getRangeAt(0)
        let node = r.commonAncestorContainer
        const el = node.parentElement if (node.nodeType == Node.TEXT_NODE) else node
        const block = (el.closest("div, p, li, h1, h2, h3, blockquote") or canvas) if (el and el.closest) else canvas
        if canvas.contains(block):
            try:
                const preS = r.cloneRange()
                preS.selectNodeContents(block)
                preS.setEnd(r.startContainer, r.startOffset)
                const preE = r.cloneRange()
                preE.selectNodeContents(block)
                preE.setEnd(r.endContainer, r.endOffset)
                saved = {"block": block, "s": preS.toString().length, "e": preE.toString().length}
            except Exception as err:
                saved = None
    out = fn()
    # Fresh style parked the caret ON purpose: leave it inside, not after!
    if ((typeof(fmtParkedCaret)) != "undefined") and fmtParkedCaret:
        fmtParkedCaret = False
        return out
    if saved and canvas.contains(saved.block):
        try:
            const walker = document.createTreeWalker(saved.block, NodeFilter.SHOW_TEXT)
            const nodes = []
            let n
            js(r"""while ((n = walker.nextNode())) nodes.push(n);""")
            if nodes.length:
                def _cbauyz_339(a, t):
                    return a + t.nodeValue.length
                const total = nodes.reduce(_cbauyz_339, 0)
                def _cbauyz_340(abs):
                    abs = Math.max(0, Math.min(abs, total))
                    acc = 0
                    for t in nodes:
                        if (acc + t.nodeValue.length) >= abs:
                            return {"node": t, "off": abs - acc}
                        acc += t.nodeValue.length
                    last = nodes[nodes.length - 1]
                    return {"node": last, "off": last.nodeValue.length}
                const point = _cbauyz_340
                const a = point(saved.s)
                const b = point(saved.e)
                const nr = document.createRange()
                nr.setStart(a.node, a.off)
                nr.setEnd(b.node, b.off)
                sel.removeAllRanges()
                sel.addRange(nr)
        except Exception as err:
            pass
    return out
def fmtRemoveStyle(style):
    sel = window.getSelection()
    if (not sel.rangeCount) or sel.isCollapsed:
        return 0
    if style.kind == "tag":
        return fmtUnwrapTagsInScope(style.tag)
    if style.kind == "inline":
        const range = sel.getRangeAt(0)
        if not canvas.contains(range.commonAncestorContainer):
            return 0
        const scope = {"range": range}
        const scopeEl = fmtScopeEl(scope)
        const cands = []
        if scopeEl.querySelectorAll:
            def _cbauyz_341(el):
                cands.push(el)
            Array.from(scopeEl.querySelectorAll("span")).reverse().forEach(_cbauyz_341)
        def _cbauyz_342(el):
            if el.tagName == "SPAN":
                cands.push(el)
        fmtScopeChain(scopeEl).forEach(_cbauyz_342)
        def _cbauyz_343():
            return cands
        def _cbauyz_344(el):
            v = ""
            try:
                v = (el.style[style.prop] or "") if el.style else ""
            except Exception as e:
                pass
            if not v:
                return False
            try:
                el.style.removeProperty(style.cssProp)
            except Exception as e:
                pass
            fmtStripBare(el)
            return True
        return fmtEachTouching(scopeEl, range, _cbauyz_343, _cbauyz_344, True)
    return fmtStripInScope(("[class=\"" + style.cls) + "\"]")
def fmtRenderStyleList():
    list = document.getElementById("format-style-list")
    if not list:
        return
    list.innerHTML = ""
    sel = window.getSelection()
    hasSel = (((sel.rangeCount and (not sel.isCollapsed)) and ((typeof(canvas)) != "undefined")) and canvas) and canvas.contains(sel.getRangeAt(0).commonAncestorContainer)
    if not hasSel:
        const p = document.createElement("p")
        p.className = "format-empty"
        p.textContent = "Select text to see its styles."
        list.appendChild(p)
        return
    styles = fmtDetectStyles()
    if not styles.length:
        const p = document.createElement("p")
        p.className = "format-empty"
        p.textContent = "No removable styles here."
        list.appendChild(p)
        return
    def _cbauyz_345(style):
        row = document.createElement("div")
        row.className = "fmt-style-row"
        preview = document.createElement("span")
        preview.className = "fmt-style-preview"
        sample = document.createElement(style.tag.toLowerCase() if (style.kind == "tag") else "span")
        if style.kind == "cls":
            sample.className = style.cls
        if style.kind == "inline":
            try:
                sample.style[style.prop] = style.css
            except Exception as e:
                pass
        sample.textContent = "Ab"
        preview.appendChild(sample)
        name = document.createElement("span")
        name.className = "fmt-style-name"
        name.textContent = style.label
        name.title = style.label
        x = document.createElement("button")
        x.type = "button"
        x.className = "fmt-style-x"
        x.textContent = "✕"
        x.title = "Remove " + style.label
        def _cbauyz_346(e):
            e.preventDefault()
        x.addEventListener("mousedown", _cbauyz_346)
        def _cbauyz_347(e):
            e.stopPropagation()
            playAeroClickSound(350, 0.1)
            def _cbauyz_348():
                return fmtRemoveStyle(style)
            fmtRescueSelection(_cbauyz_348)
            if (typeof(autoSaveCanvasContent)) == "function":
                autoSaveCanvasContent()
            fmtRenderStyleList()
            fmtUpdateScopeHint()
            fmtUpdateResetButtons()
        x.addEventListener("click", _cbauyz_347)
        row.appendChild(preview)
        row.appendChild(name)
        row.appendChild(x)
        list.appendChild(row)
    styles.forEach(_cbauyz_345)
def fmtWireSidebar():
    fmtSetGroup(fmtStoredGroup(), True)
    kdApplyPageSize()
    if fmtWired:
        return
    fmtWired = True
    fmtWireDocSettings()
    fmtWireStylePicker()
    fmtWireHighlighter()
    fmtWireChips()
    fmtWireAqua()
    kdWireFootnotes()
    fmtWireExitAndBasic()
    fmtRenderStyleList()
    toggle = document.getElementById("format-toggle-zone")
    if toggle:
        def _cbauyz_349():
            playAeroClickSound(450, 0.12)
            collapsed = document.body.classList.toggle("format-collapsed")
            panel = document.getElementById("format-sidebar")
            if ((not collapsed) and panel) and ((typeof(panel.focus)) == "function"):
                try:
                    panel.focus()
                except Exception as e:
                    pass
        toggle.addEventListener("click", _cbauyz_349)
# --- EXIT FORMATTING (global!): Cmd/Ctrl+Shift+E hops out of the current
# style from ANY focus -- canvas, sidebar, or popup -- nodes untouched! ---
# Button path shares the same hop via fmtExitFormattingNow()!
# --- Text selected? The escape button strips styles off the selection! ---
def fmtExitRemoveSelectedStyles():
    if ((typeof(canvas)) == "undefined") or (not canvas):
        return False
    selection = window.getSelection()
    if (not selection.rangeCount) or selection.isCollapsed:
        return False
    range = selection.getRangeAt(0)
    if not canvas.contains(range.commonAncestorContainer):
        return False
    # NOTE: span[style] covers class-less weight/size spans too!
    SEL = "span[class],span[style],b,strong,i,em,u,s,strike,code,font,a"
    def _cbauyz_350(n):
        if not n:
            return None
        return n.parentElement if (n.nodeType == Node.TEXT_NODE) else n
    nodeEl = _cbauyz_350
    found = []
    def _cbauyz_351(n):
        el = nodeEl(n)
        while (el and (el != canvas)) and canvas.contains(el):
            if el.matches and el.matches(SEL):
                found.push(el)
            el = el.parentElement
    [selection.anchorNode, selection.focusNode].forEach(_cbauyz_351)
    try:
        const host = range.commonAncestorContainer
        const scope = host if (host and (host.nodeType == 1)) else (host and host.parentElement)
        if scope and scope.querySelectorAll:
            def _cbauyz_352(el):
                inside = False
                try:
                    if (typeof(range.intersectsNode)) == "function":
                        inside = range.intersectsNode(el)
                    elif selection.containsNode:
                        inside = selection.containsNode(el, True)
                except Exception as e:
                    inside = False
                if inside:
                    found.push(el)
            Array.from(scope.querySelectorAll(SEL)).forEach(_cbauyz_352)
    except Exception as e:
        pass
    uniq = []
    def _cbauyz_353(el):
        if uniq.indexOf(el) == (-1):
            uniq.push(el)
    found.forEach(_cbauyz_353)
    def _cbauyz_354(a, b):
        return (-1) if a.contains(b) else (1 if b.contains(a) else 0)
    uniq.sort(_cbauyz_354)
    saved = range.cloneRange()
    n = 0
    def _cbauyz_355(el):
        if ((not el.isConnected) or (not canvas.contains(el))) or (el == canvas):
            return
        # Hands off applets + form fields: unwrap text styles only!
        try:
            if el.querySelector and el.querySelector("input,textarea,select,button,[contenteditable=\"false\"]"):
                return
        except Exception as e:
            pass
        if (typeof(fmtUnwrapInline)) == "function":
            fmtUnwrapInline(el)
            n += 1
    uniq.forEach(_cbauyz_355)
    if not n:
        return False
    try:
        selection.removeAllRanges()
        selection.addRange(saved)
    except Exception as e:
        pass
    playAeroClickSound(450, 0.08)
    if (typeof(autoSaveCanvasContent)) == "function":
        autoSaveCanvasContent()
    if (typeof(syncTopBarWithSelection)) == "function":
        syncTopBarWithSelection()
    return True
def fmtExitFormattingNow():
    if ((typeof(canvas)) == "undefined") or (not canvas):
        return False
    # Only the selection (or the caret's spot) leaves its formatting: the chip is split there, never wiped out!
    if window.kdDoc and kdDoc.exitFormatting:
        let done = False
        try:
            done = kdDoc.exitFormatting(canvas)
        except Exception as err:
            done = False
        if done:
            playAeroClickSound(450, 0.08)
            if (typeof(autoSaveCanvasContent)) == "function":
                autoSaveCanvasContent()
            return True
    selection = window.getSelection()
    if not selection.rangeCount:
        return False
    # Text selected? Strip its styles instead of hopping!
    if not selection.isCollapsed:
        return fmtExitRemoveSelectedStyles()
    n = selection.anchorNode
    if (not n) or (not canvas.contains(n)):
        return False
    if (n.nodeType == 1) and regex("^(INPUT|TEXTAREA|SELECT|BUTTON)$", "").test(n.tagName):
        return False
    if (n.parentElement and n.parentElement.closest) and n.parentElement.closest("input,textarea,select,button"):
        return False
    el = n.parentElement if (n.nodeType == Node.TEXT_NODE) else n
    # NOTE: span[style] covers class-less weight/size spans (font-weight dropdown,
    # font-size input) that span[class] alone can never match!
    styled = el.closest("span[class],span[style],b,strong,i,em,u,s,strike,code,font,a") if ((el and el.closest) and (el != canvas)) else None
    if ((not styled) or (styled == canvas)) or (not canvas.contains(styled)):
        return False
    playAeroClickSound(450, 0.08)
    # At the very start? Hop back out front. Otherwise hop forward!
    atStart = False
    try:
        const probe = document.createRange()
        probe.selectNodeContents(styled)
        probe.setEnd(selection.anchorNode, selection.anchorOffset)
        atStart = probe.toString().length == 0
    except Exception as err:
        atStart = False
    r = document.createRange()
    if atStart:
        r.setStartBefore(styled)
    else:
        r.setStartAfter(styled)
    r.collapse(True)
    selection.removeAllRanges()
    selection.addRange(r)
    return True
def fmtExitFormatting(e):
    if (((not e) or ((e.key != "E") and (e.key != "e"))) or (not e.shiftKey)) or (not (e.metaKey or e.ctrlKey)):
        return False
    if ((typeof(canvas)) == "undefined") or (not canvas):
        return False
    selection = window.getSelection()
    if not selection.rangeCount:
        return False
    def _cbauyz_356(id):
        p = document.getElementById(id)
        return p and (not p.hidden)
    def _cbauyz_357(id):
        p = document.getElementById(id)
        return p and (p.style.display != "none")
    popOpen = (document.querySelector(".modal-blur-gate.active") or ["hl-popup", "style-picker-popup", "file-chip-popup"].some(_cbauyz_356)) or ["download-menu", "insert-menu-popup"].some(_cbauyz_357)
    if popOpen:
        return False
    try:
        return fmtExitFormattingNow()
    except Exception as e:
        return False
# --- BASIC INLINE STYLES (sidebar B/I/U/S!): selection wraps, collapsed caret
# gets a fresh element with the caret parked inside -- zero dependencies!
# Second press toggles OFF: unwraps the run instead of nesting! ---
def fmtBasicTagMatches(el, tag):
    if (not el) or (el.nodeType != 1):
        return False
    t = String(el.tagName or "").toUpperCase()
    if tag == "b":
        return (t == "B") or (t == "STRONG")
    if tag == "i":
        return (t == "I") or (t == "EM")
    if tag == "u":
        return t == "U"
    if tag == "s":
        return ((t == "S") or (t == "STRIKE")) or (t == "DEL")
    return False
def fmtUnwrapInline(el):
    if (not el) or (not el.parentNode):
        return
    parent = el.parentNode
    while el.firstChild:
        parent.insertBefore(el.firstChild, el)
    parent.removeChild(el)
    parent.normalize()
def fmtApplyBasicStyle(tag):
    if ((typeof(canvas)) == "undefined") or (not canvas):
        return False
    allowed = {"b": 1, "i": 1, "u": 1, "s": 1}
    tag = String(tag or "").toLowerCase()
    if not allowed[tag]:
        return False
    sel = window.getSelection()
    if (not sel.rangeCount) or (not canvas.contains(sel.anchorNode)):
        return False
    range = sel.getRangeAt(0)
    try:
        def _cbauyz_358(n):
            if not n:
                return None
            return n.parentElement if (n.nodeType == Node.TEXT_NODE) else n
        const nodeEl = _cbauyz_358
        # --- TOGGLE OFF: collapsed caret sitting in the style exits it for
        # the NEXT letter -- the word keeps its style, future typing is plain!
        # (Only a fresh empty tag gets removed outright!) ---
        if range.collapsed:
            const here = nodeEl(sel.anchorNode)
            const wrap = here.closest("b,strong,i,em,u,s,strike,del") if ((here and here.closest) and (here != canvas)) else None
            let mine = wrap
            while mine and (not fmtBasicTagMatches(mine, tag)):
                mine = mine.parentElement.closest("b,strong,i,em,u,s,strike,del") if (mine.parentElement and mine.parentElement.closest) else None
            if (mine and (mine != canvas)) and canvas.contains(mine):
                # Fresh empty pending tag? Remove it outright!
                if (mine.textContent or "").replace(regex("[\\s\\u200B]", "g"), "") == "":
                    fmtUnwrapInline(mine)
                    if (typeof(autoSaveCanvasContent)) == "function":
                        autoSaveCanvasContent()
                    if (typeof(syncTopBarWithSelection)) == "function":
                        syncTopBarWithSelection()
                    return True
                # Real word: split-and-exit! Style stays, caret parks outside!
                let atStart = False
                let atEnd = False
                try:
                    const p1 = document.createRange()
                    p1.selectNodeContents(mine)
                    p1.setEnd(sel.anchorNode, sel.anchorOffset)
                    atStart = p1.toString().length == 0
                except Exception as e:
                    atStart = False
                try:
                    const p2 = document.createRange()
                    p2.setStart(sel.anchorNode, sel.anchorOffset)
                    p2.setEnd(mine, mine.childNodes.length)
                    atEnd = p2.toString().length == 0
                except Exception as e:
                    atEnd = False
                try:
                    if atStart:
                        const caret = document.createRange()
                        caret.setStartBefore(mine)
                        caret.collapse(True)
                        sel.removeAllRanges()
                        sel.addRange(caret)
                    elif atEnd:
                        const caret = document.createRange()
                        caret.setStartAfter(mine)
                        caret.collapse(True)
                        sel.removeAllRanges()
                        sel.addRange(caret)
                    else:
                        const after = document.createRange()
                        after.setStart(sel.anchorNode, sel.anchorOffset)
                        after.setEnd(mine, mine.childNodes.length)
                        const frag = after.extractContents()
                        const clone = mine.cloneNode(False)
                        clone.appendChild(frag)
                        mine.parentNode.insertBefore(clone, mine.nextSibling)
                        const parent = mine.parentNode
                        const idx = Array.prototype.indexOf.call(parent.childNodes, clone)
                        const caret = document.createRange()
                        caret.setStart(parent, idx)
                        caret.collapse(True)
                        sel.removeAllRanges()
                        sel.addRange(caret)
                except Exception as e:
                    const caret = document.createRange()
                    caret.setStartAfter(mine)
                    caret.collapse(True)
                    sel.removeAllRanges()
                    sel.addRange(caret)
                if (typeof(autoSaveCanvasContent)) == "function":
                    autoSaveCanvasContent()
                if (typeof(syncTopBarWithSelection)) == "function":
                    syncTopBarWithSelection()
                return True
            const el = document.createElement(tag)
            el.appendChild(document.createTextNode(""))
            range.insertNode(el)
            const caret = document.createRange()
            caret.setStart(el.firstChild, 0)
            caret.collapse(True)
            sel.removeAllRanges()
            sel.addRange(caret)
            if (typeof(autoSaveCanvasContent)) == "function":
                autoSaveCanvasContent()
            if (typeof(syncTopBarWithSelection)) == "function":
                syncTopBarWithSelection()
            return True
        # --- TOGGLE OFF: selection anchored inside the style unwraps it! ---
        def _cbauyz_359():
            a = nodeEl(sel.anchorNode)
            return a.closest("b,strong,i,em,u,s,strike,del") if (a and a.closest) else None
        const aWrapRaw = _cbauyz_359()
        def _cbauyz_360():
            f = nodeEl(sel.focusNode)
            return f.closest("b,strong,i,em,u,s,strike,del") if (f and f.closest) else None
        const fWrapRaw = _cbauyz_360()
        def _cbauyz_361(w):
            m = w
            while m and (not fmtBasicTagMatches(m, tag)):
                m = m.parentElement.closest("b,strong,i,em,u,s,strike,del") if (m.parentElement and m.parentElement.closest) else None
            return m if ((m and (m != canvas)) and canvas.contains(m)) else None
        const matchUp = _cbauyz_361
        const aMine = matchUp(aWrapRaw)
        const fMine = matchUp(fWrapRaw)
        if aMine or fMine:
            const saved = range.cloneRange()
            if aMine:
                fmtUnwrapInline(aMine)
            if (fMine and (fMine != aMine)) and fMine.isConnected:
                fmtUnwrapInline(fMine)
            # Styled descendants fully covered by the selection come off too!
            try:
                const host = range.commonAncestorContainer
                const scope = host if (host and (host.nodeType == 1)) else (host and host.parentElement)
                if scope and scope.querySelectorAll:
                    def _cbauyz_362(d):
                        if (not d.isConnected) or (not canvas.contains(d)):
                            return
                        if not fmtBasicTagMatches(d, tag):
                            return
                        inside = False
                        try:
                            if (typeof(range.intersectsNode)) == "function":
                                inside = range.intersectsNode(d)
                            elif sel.containsNode:
                                inside = sel.containsNode(d, True)
                        except Exception as e:
                            inside = False
                        if inside:
                            fmtUnwrapInline(d)
                    Array.from(scope.querySelectorAll("b,strong,i,em,u,s,strike,del")).forEach(_cbauyz_362)
            except Exception as e:
                pass
            try:
                sel.removeAllRanges()
                sel.addRange(saved)
            except Exception as e:
                pass
            if (typeof(autoSaveCanvasContent)) == "function":
                autoSaveCanvasContent()
            if (typeof(syncTopBarWithSelection)) == "function":
                syncTopBarWithSelection()
            return True
        const el = document.createElement(tag)
        el.appendChild(range.extractContents())
        range.insertNode(el)
        const reselected = document.createRange()
        reselected.selectNodeContents(el)
        sel.removeAllRanges()
        sel.addRange(reselected)
        if (typeof(autoSaveCanvasContent)) == "function":
            autoSaveCanvasContent()
        if (typeof(syncTopBarWithSelection)) == "function":
            syncTopBarWithSelection()
        return True
    except Exception as err:
        return False
def fmtWireExitAndBasic():
    if fmtWireExitAndBasic._done:
        return
    fmtWireExitAndBasic._done = True
    ids = [["fmt-exit-btn", None], ["fmt-bold-btn", "b"], ["fmt-italic-btn", "i"], ["fmt-underline-btn", "u"], ["fmt-strike-btn", "s"]]
    def _cbauyz_363(pair):
        btn = document.getElementById(pair[0])
        if not btn:
            return
        def _cbauyz_364(e):
            e.preventDefault()
        btn.addEventListener("mousedown", _cbauyz_364)
        def _cbauyz_365():
            if not pair[1]:
                const pop = document.getElementById("hl-popup")
                if pop:
                    pop.hidden = True
                # Sound + guarded call: a silent no-op here is exactly the
                # "click heard, nothing happens" symptom, so never fail quiet!
                playAeroClickSound(450, 0.08)
                try:
                    fmtExitFormattingNow()
                except Exception as e:
                    try:
                        if (typeof(document.execCommand)) == "function":
                            canvas.focus()
                            document.execCommand("removeFormat", False, None)
                    except Exception as ignore:
                        pass
                if (typeof(autoSaveCanvasContent)) == "function":
                    autoSaveCanvasContent()
            else:
                playAeroClickSound(600, 0.08)
                let done = False
                try:
                    done = fmtApplyBasicStyle(pair[1])
                except Exception as e:
                    done = False
                if not done:
                    # Helper bailed: fall back to execCommand rather than nothing!
                    try:
                        if (typeof(document.execCommand)) == "function":
                            document.execCommand("bold" if (pair[1] == "b") else ("italic" if (pair[1] == "i") else ("underline" if (pair[1] == "u") else "strikeThrough")), False, None)
                    except Exception as e:
                        pass
                if (typeof(autoSaveCanvasContent)) == "function":
                    autoSaveCanvasContent()
        btn.addEventListener("click", _cbauyz_365)
    ids.forEach(_cbauyz_363)
if ((typeof(canvas)) != "undefined") and canvas:
    fmtWireSidebar()
    kdWireLockDialog()
    fmtWireInsertMenu()
    fmtWireFileChip()
    # Throttled: selectionchange storms (scroll/IME/caret drift) coalesce here
    # instead of rebuilding the inspector on every single tick!
    let fmtRefreshArmed = True
    let fmtRefreshQueued = False
    def _cbauyz_366():
        if not fmtRefreshArmed:
            fmtRefreshQueued = True
            return
        fmtRefreshArmed = False
        fmtUpdateScopeHint()
        fmtRenderStyleList()
        fmtSyncAlignButtons()
        def _cbauyz_367():
            fmtRefreshArmed = True
            if fmtRefreshQueued:
                fmtRefreshQueued = False
                fmtRefresh()
        setTimeout(_cbauyz_367, 120)
    const fmtRefresh = _cbauyz_366
    canvas.addEventListener("keyup", fmtRefresh)
    canvas.addEventListener("mouseup", fmtRefresh)
    document.addEventListener("selectionchange", fmtRefresh)
    def _cbauyz_368(e):
        fmtExitFormatting(e)
    document.addEventListener("keydown", _cbauyz_368)
    def _cbauyz_369():
        fmtWireSidebar()
        fmtRefresh()
        fmtUpdateResetButtons()
    document.addEventListener("DOMContentLoaded", _cbauyz_369)
# ==========================================
# LINKABLE FOOTNOTE CHIPS ([^label] refs + definitions!)
# Type "[^1] " for a jump chip, "[^1]: text " for its definition!
# ==========================================
def kdFootnoteSlug(label):
    s = String(label or "").toLowerCase().trim().replace(regex("[^a-z0-9]+", "g"), "-").replace(regex("^-+|-+$", "g"), "")
    return s or "note"
def kdFootnoteEnsureBacklink(slug):
    if ((typeof(canvas)) == "undefined") or (not canvas):
        return
    def_ = document.getElementById("fn-" + slug)
    if (not def_) or (not canvas.contains(def_)):
        return
    refs = canvas.querySelectorAll(("a.kd-footnote-ref[href=\"#fn-" + slug) + "\"]")
    if not refs.length:
        return
    back = def_.querySelector("a.kd-footnote-back")
    if not back:
        back = document.createElement("a")
        back.className = "kd-footnote-back"
        back.textContent = "↩"
        back.setAttribute("spellcheck", "false")
        def_.insertBefore(back, def_.firstChild)
    back.setAttribute("href", "#" + refs[0].id)
def kdInsertFootnoteRef(label, textNode, caretOffset, range, selection):
    if ((typeof(canvas)) == "undefined") or (not canvas):
        return False
    slug = kdFootnoteSlug(label)
    try:
        const tail = String(label or "")
        const r = document.createRange()
        r.setStart(textNode, caretOffset - (tail.length + 3))
        r.setEnd(textNode, caretOffset)
        r.deleteContents()
        const a = document.createElement("a")
        const existing = canvas.querySelectorAll(("a.kd-footnote-ref[href=\"#fn-" + slug) + "\"]").length
        a.id = (("fnref-" + slug) + "-") + (existing + 1)
        a.className = "kd-footnote-ref"
        a.setAttribute("href", "#fn-" + slug)
        a.setAttribute("spellcheck", "false")
        a.textContent = label
        r.insertNode(a)
        const sp = document.createTextNode(" ")
        a.parentNode.insertBefore(sp, a.nextSibling)
        const caret = document.createRange()
        caret.setStart(sp, 1)
        caret.collapse(True)
        selection.removeAllRanges()
        selection.addRange(caret)
        playAeroClickSound(600, 0.08)
        if (typeof(autoSaveCanvasContent)) == "function":
            autoSaveCanvasContent()
        kdFootnoteEnsureBacklink(slug)
        return True
    except Exception as e:
        return False
def kdInsertFootnoteDef(slug, label, bodyText, textNode, range, selection):
    if ((typeof(canvas)) == "undefined") or (not canvas):
        return False
    try:
        const block = textNode.parentElement
        if ((not block) or (not canvas.contains(block))) or textNode.previousSibling:
            return False
        block.textContent = ""
        const def_ = document.createElement("div")
        def_.className = "kd-footnote-def"
        def_.id = "fn-" + slug
        const tag = document.createElement("span")
        tag.className = "kd-footnote-tag"
        tag.textContent = label
        def_.appendChild(tag)
        def_.appendChild(document.createTextNode(" "))
        const span = document.createElement("span")
        span.className = "kd-footnote-text"
        span.textContent = bodyText
        def_.appendChild(span)
        def_.appendChild(document.createTextNode(" "))
        block.appendChild(def_)
        const caret = document.createRange()
        caret.setStart(def_.lastChild, 1)
        caret.collapse(True)
        selection.removeAllRanges()
        selection.addRange(caret)
        playAeroClickSound(600, 0.08)
        if (typeof(autoSaveCanvasContent)) == "function":
            autoSaveCanvasContent()
        kdFootnoteEnsureBacklink(slug)
        return True
    except Exception as e:
        return False
def kdTryFootnoteSpace(e, currentLineText, textNode, range, selection):
    if ((typeof(canvas)) == "undefined") or (not canvas):
        return False
    if not selection.isCollapsed:
        return False
    try:
        const anchorEl = textNode.parentElement if (textNode.nodeType == Node.TEXT_NODE) else textNode
        if (anchorEl and anchorEl.closest) and anchorEl.closest("a.kd-footnote-ref"):
            return False
        # Reference only here: tail "[^label]" anywhere in the line!
        # (Definitions wait for Enter via kdTryFootnoteEnter!)
        const rm = regex("\\[\\^([^\\]\\s][^\\]]*)\\]$", "").exec(currentLineText)
        if rm:
            e.preventDefault()
            return kdInsertFootnoteRef(rm[1], textNode, range.startOffset, range, selection)
    except Exception as err:
        pass
    return False
def kdTryFootnoteEnter(e, selection, range):
    if ((typeof(canvas)) == "undefined") or (not canvas):
        return False
    if not selection.isCollapsed:
        return False
    try:
        const textNode = range.startContainer
        if (not textNode) or (textNode.nodeType != Node.TEXT_NODE):
            return False
        # Whole line "[^label]: text" with caret at the very end!
        if range.startOffset != textNode.nodeValue.length:
            return False
        const dm = regex("^\\[\\^([^\\]\\s][^\\]]*)\\]:\\s(\\S[\\s\\S]*)$", "").exec(textNode.nodeValue)
        if not dm:
            return False
        e.preventDefault()
        return kdInsertFootnoteDef(kdFootnoteSlug(dm[1]), dm[1], dm[2], textNode, range, selection)
    except Exception as err:
        pass
    return False
def kdWireFootnotes():
    if kdWireFootnotes._done:
        return
    kdWireFootnotes._done = True
    if ((typeof(canvas)) == "undefined") or (not canvas):
        return
    # Contenteditable eats link clicks: jump manually instead!
    def _cbauyz_370(e):
        a = e.target.closest("a.kd-footnote-ref,a.kd-footnote-back") if e.target.closest else None
        if (not a) or (not canvas.contains(a)):
            return
        href = a.getAttribute("href")
        if (not href) or (href.charAt(0) != "#"):
            return
        target = document.getElementById(href.slice(1))
        if not target:
            return
        e.preventDefault()
        try:
            if (typeof(target.scrollIntoView)) == "function":
                target.scrollIntoView()
        except Exception as err:
            pass
        try:
            const r = document.createRange()
            r.selectNodeContents(target)
            r.collapse(True)
            const sel = window.getSelection()
            sel.removeAllRanges()
            sel.addRange(r)
        except Exception as err:
            pass
    canvas.addEventListener("click", _cbauyz_370)
# ==========================================
# PART 15: DOCUMENT OUTLINE NAVIGATOR
# Live heading index in the left sidebar: click to jump,
# active row follows your caret!
# ==========================================
def kdOutlineJump(el):
    if ((not el) or ((typeof(canvas)) == "undefined")) or (not canvas):
        return
    try:
        canvas.focus()
        const r = document.createRange()
        r.selectNodeContents(el)
        r.collapse(True)
        const sel = window.getSelection()
        sel.removeAllRanges()
        sel.addRange(r)
        if (typeof(el.scrollIntoView)) == "function":
            try:
                el.scrollIntoView({"block": "start"})
            except Exception as e:
                el.scrollIntoView()
    except Exception as e:
        pass
def kdActiveHeading():
    if ((typeof(canvas)) == "undefined") or (not canvas):
        return None
    sel = window.getSelection()
    if (not sel.rangeCount) or (not canvas.contains(sel.anchorNode)):
        return None
    heads = Array.from(canvas.querySelectorAll("h1, h2, h3"))
    if not heads.length:
        return None
    caret = sel.getRangeAt(0)
    current = None
    def _cbauyz_371(h):
        try:
            const hr = document.createRange()
            hr.selectNodeContents(h)
            hr.collapse(True)
            if caret.compareBoundaryPoints(window.Range.START_TO_START, hr) >= 0:
                current = h
        except Exception as e:
            pass
    heads.forEach(_cbauyz_371)
    return current
def kdRenderOutline():
    list = document.getElementById("doc-outline-list")
    if ((not list) or ((typeof(canvas)) == "undefined")) or (not canvas):
        return
    list.innerHTML = ""
    heads = Array.from(canvas.querySelectorAll("h1, h2, h3"))
    if not heads.length:
        const p = document.createElement("p")
        p.className = "outline-empty"
        p.textContent = "No headings yet."
        list.appendChild(p)
        return
    active = kdActiveHeading()
    def _cbauyz_372(h):
        level = 1 if (h.tagName == "H1") else (2 if (h.tagName == "H2") else 3)
        btn = document.createElement("button")
        btn.type = "button"
        btn.className = ("outline-item outline-item-l" + level) + (" active" if (h == active) else "")
        btn.textContent = h.textContent.trim().substring(0, 60) or ("Heading " + level)
        btn.title = h.textContent.trim()
        def _cbauyz_373():
            playAeroClickSound(600, 0.08)
            kdOutlineJump(h)
            kdRenderOutline()
        btn.addEventListener("click", _cbauyz_373)
        list.appendChild(btn)
    heads.forEach(_cbauyz_372)
if ((typeof(canvas)) != "undefined") and canvas:
    def _cbauyz_374():
        kdRenderOutline()
    const kdOutlineRefresh = _cbauyz_374
    canvas.addEventListener("input", kdOutlineRefresh)
    canvas.addEventListener("keyup", kdOutlineRefresh)
    canvas.addEventListener("mouseup", kdOutlineRefresh)
    document.addEventListener("selectionchange", kdOutlineRefresh)
    def _cbauyz_375():
        kdRenderOutline()
    document.addEventListener("DOMContentLoaded", _cbauyz_375)
    const outlineToggle = document.getElementById("outline-toggle-btn")
    if outlineToggle:
        def _cbauyz_376():
            playAeroClickSound(450, 0.1)
            section = document.querySelector(".outline-section")
            if section:
                section.classList.toggle("collapsed")
        outlineToggle.addEventListener("click", _cbauyz_376)
# ==========================================
# PART 16: DOCUMENT TABS (PAGES IN ONE DOCUMENT)
# Each tab is its own document; outlines nest inside tabs;
# everything persists to localStorage AND inside .kd files!
# ==========================================
var kdTabs = []
var kdActiveTabId = None
var kdExpandedTabs = {}
var KD_TABS_KEY = "writeout_tabs_v1"
var KD_TAB_ACTIVE_KEY = "writeout_tabs_active"
def kdTabId():
    return (("tab-" + Date.now().toString(36)) + "-") + Math.floor(Math.random() * 1e6).toString(36)
def kdActiveTab():
    cfor let i = 0; i < kdTabs.length; i += 1:
        if kdTabs[i].id == kdActiveTabId:
            return kdTabs[i]
    return kdTabs[0] or None
def kdSaveTabs():
    try:
        localStorage.setItem(KD_TABS_KEY, JSON.stringify(kdTabs))
        localStorage.setItem(KD_TAB_ACTIVE_KEY, kdActiveTabId or "")
    except Exception as e:
        pass
var KD_RESTORE_KEY = "writeout_restore_docs"
# Restoring is ON by default (only an explicit '0' wipes on boot)!
def kdRestoreEnabled():
    try:
        return localStorage.getItem(KD_RESTORE_KEY) != "0"
    except Exception as e:
        return True
def kdFreshTabs():
    # Fresh start: wipe all pages + outlines, then seed one empty Main!
    try:
        localStorage.removeItem(KD_TABS_KEY)
        localStorage.removeItem(KD_TAB_ACTIVE_KEY)
        localStorage.removeItem("writedown_save_slot_1")
        localStorage.removeItem("writedown_save_slot_2")
    except Exception as e:
        pass
    kdTabs = [{"id": kdTabId(), "name": "Main", "html": ""}]
    kdActiveTabId = kdTabs[0].id
    kdExpandedTabs = {}
    kdSaveTabs()
# There are no tabs any more: every tab a document has (an older save, a file, another editor) becomes PAGES of one document!
# Each one is separated by a page break, and a tab with a real name keeps it as a heading on its first page.
def kdTabsToPages(tabs):
    if (not tabs) or (tabs.length <= 1):
        return tabs
    brk = "<div class=\"kd-pagebreak\" contenteditable=\"false\"><span>Page break</span></div>"
    def _cbauyz_377(t, i):
        named = ((i > 0) and t.name) and (not regex("^(Main|Untitled|Tab \\d+|Page \\d+)$", "").test(t.name))
        def _cbauyz_378(c):
            return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c]
        esc = String(t.name or "").replace(regex("[&<>\"]", "g"), _cbauyz_378)
        return ((("<h2 class=\"header-2\">" + esc) + "</h2>") if named else "") + (t.html or "")
    html = tabs.map(_cbauyz_377).join(brk)
    return [{"id": tabs[0].id, "name": "Main", "html": html}]
def kdLoadTabs():
    if not kdRestoreEnabled():
        kdFreshTabs()
        return
    # Restore the saved document: pages, outlines, and active tab survive reloads!
    kdTabs = []
    kdActiveTabId = None
    try:
        const raw = localStorage.getItem(KD_TABS_KEY)
        if raw:
            const parsed = JSON.parse(raw)
            if Array.isArray(parsed):
                def _cbauyz_379(t):
                    if t and ((typeof(t.id)) == "string"):
                        kdTabs.push({"id": t.id, "name": String(t.name or "Untitled").substring(0, 60), "html": t.html if ((typeof(t.html)) == "string") else ""})
                parsed.forEach(_cbauyz_379)
    except Exception as e:
        kdTabs = []
    kdTabs = kdTabsToPages(kdTabs)
    if not kdTabs.length:
        let legacy = ""
        try:
            legacy = localStorage.getItem("writedown_save_slot_1") or ""
        except Exception as e:
            pass
        kdTabs = [{"id": kdTabId(), "name": "Main", "html": legacy}]
    try:
        const aid = localStorage.getItem(KD_TAB_ACTIVE_KEY)
        def _cbauyz_380(t):
            return t.id == aid
        if aid and kdTabs.some(_cbauyz_380):
            kdActiveTabId = aid
    except Exception as e:
        pass
    def _cbauyz_381(t):
        return t.id == kdActiveTabId
    if (not kdActiveTabId) or (not kdTabs.some(_cbauyz_381)):
        kdActiveTabId = kdTabs[0].id
    kdSaveTabs()
def kdTabHeadings(tab):
    try:
        const tmp = document.createElement("div")
        tmp.innerHTML = tab.html or ""
        def _cbauyz_382(h):
            return {"level": 1 if (h.tagName == "H1") else (2 if (h.tagName == "H2") else 3), "text": (h.textContent or "").trim().substring(0, 60) or "Heading"}
        return Array.from(tmp.querySelectorAll("h1, h2, h3")).map(_cbauyz_382)
    except Exception as e:
        return []
def kdActivateTab(id, headIdx):
    def _cbauyz_383(t):
        return t.id == id
    tab = kdTabs.find(_cbauyz_383)
    if ((not tab) or ((typeof(canvas)) == "undefined")) or (not canvas):
        return
    cur = kdActiveTab()
    if cur:
        cur.html = canvas.innerHTML
    kdActiveTabId = id
    canvas.innerHTML = tab.html or ""
    kdSaveTabs()
    kdHydrateInteractions()
    kdRenderTabs()
    kdRenderOutline()
    if (typeof(headIdx)) == "number":
        const heads = canvas.querySelectorAll("h1, h2, h3")
        if heads[headIdx]:
            kdOutlineJump(heads[headIdx])
    else:
        try:
            const r = document.createRange()
            r.selectNodeContents(canvas)
            r.collapse(True)
            const sel = window.getSelection()
            sel.removeAllRanges()
            sel.addRange(r)
            canvas.focus()
        except Exception as e:
            pass
    if (typeof(autoSaveCanvasContent)) == "function":
        autoSaveCanvasContent()
def kdRenderTabs():
    list = document.getElementById("doc-tabs-list")
    if not list:
        return
    list.innerHTML = ""
    def _cbauyz_384(tab):
        row = document.createElement("div")
        row.className = "tab-row"
        heads = kdTabHeadings(tab)
        if heads.length:
            const exp = document.createElement("button")
            exp.type = "button"
            exp.className = "outline-toggle"
            exp.title = "Hide outline" if kdExpandedTabs[tab.id] else "Show outline"
            exp.textContent = "▾" if kdExpandedTabs[tab.id] else "▸"
            def _cbauyz_385(e):
                e.stopPropagation()
                playAeroClickSound(500, 0.06)
                if kdExpandedTabs[tab.id]:
                    del kdExpandedTabs[tab.id]
                else:
                    kdExpandedTabs[tab.id] = True
                kdRenderTabs()
            exp.addEventListener("click", _cbauyz_385)
            row.appendChild(exp)
        name = document.createElement("button")
        name.type = "button"
        name.className = "outline-item" + (" active" if (tab.id == kdActiveTabId) else "")
        name.textContent = tab.name
        name.title = tab.name
        def _cbauyz_386():
            if tab.id == kdActiveTabId:
                return
            playAeroClickSound(600, 0.08)
            kdActivateTab(tab.id)
        name.addEventListener("click", _cbauyz_386)
        def _cbauyz_387(e):
            e.stopPropagation()
            if name.querySelector("input"):
                return
            playAeroClickSound(600, 0.08)
            input = document.createElement("input")
            input.type = "text"
            input.className = "tab-rename-input"
            input.value = tab.name
            input.maxLength = 60
            name.textContent = ""
            name.appendChild(input)
            try:
                input.focus()
                input.select()
            except Exception as err:
                pass
            done = False
            def _cbauyz_388(save):
                if done:
                    return
                done = True
                next = input.value.trim().substring(0, 60)
                if save and next:
                    tab.name = next
                    kdSaveTabs()
                kdRenderTabs()
            commit = _cbauyz_388
            def _cbauyz_389(ev):
                ev.stopPropagation()
                if ev.key == "Enter":
                    ev.preventDefault()
                    commit(True)
                elif ev.key == "Escape":
                    commit(False)
            input.addEventListener("keydown", _cbauyz_389)
            def _cbauyz_390():
                commit(True)
            input.addEventListener("blur", _cbauyz_390)
            def _cbauyz_391(ev):
                ev.stopPropagation()
            input.addEventListener("click", _cbauyz_391)
            def _cbauyz_392(ev):
                ev.stopPropagation()
            input.addEventListener("mousedown", _cbauyz_392)
            def _cbauyz_393(ev):
                ev.stopPropagation()
            input.addEventListener("dblclick", _cbauyz_393)
        name.addEventListener("dblclick", _cbauyz_387)
        row.appendChild(name)
        if kdTabs.length > 1:
            const close = document.createElement("button")
            close.type = "button"
            close.className = "outline-toggle"
            close.textContent = "✕"
            close.title = "Close page"
            def _cbauyz_394(e):
                e.stopPropagation()
                ok = True
                if tab.html and tab.html.trim():
                    try:
                        ok = (not window.confirm) or (window.confirm(("Delete page \"" + tab.name) + "\"?") != False)
                    except Exception as err:
                        ok = True
                if not ok:
                    return
                playAeroClickSound(350, 0.1)
                def _cbauyz_395(t):
                    return t.id != tab.id
                kdTabs = kdTabs.filter(_cbauyz_395)
                del kdExpandedTabs[tab.id]
                if kdActiveTabId == tab.id:
                    kdActiveTabId = kdTabs[0].id
                    canvas.innerHTML = kdTabs[0].html or ""
                    kdHydrateInteractions()
                    kdRenderOutline()
                kdSaveTabs()
                kdRenderTabs()
            close.addEventListener("click", _cbauyz_394)
            row.appendChild(close)
        list.appendChild(row)
        if kdExpandedTabs[tab.id]:
            def _cbauyz_396(h, idx):
                hb = document.createElement("button")
                hb.type = "button"
                hb.className = "outline-item tab-head outline-item-l" + h.level
                hb.textContent = h.text
                hb.title = h.text
                def _cbauyz_397():
                    playAeroClickSound(600, 0.08)
                    kdActivateTab(tab.id, idx)
                hb.addEventListener("click", _cbauyz_397)
                list.appendChild(hb)
            heads.forEach(_cbauyz_396)
    kdTabs.forEach(_cbauyz_384)
# --- Tabs fence inside .kd files (appended after the canvas HTML!) ---
def kdTabsFence():
    out = "\n---tabs---\n"
    def _cbauyz_398(t):
        html = canvasViewport.innerHTML if (((t.id == kdActiveTabId) and ((typeof(canvasViewport)) != "undefined")) and canvasViewport) else t.html
        out += ("- name: " + JSON.stringify(t.name)) + "\n"
        out += ("  html: " + JSON.stringify(html or "")) + "\n"
    kdTabs.forEach(_cbauyz_398)
    return out
def kdParseTabsFence(text):
    marker = "\n---tabs---\n"
    idx = text.indexOf(marker)
    if idx == (-1):
        return {"html": text, "tabs": None}
    tabs = []
    cur = None
    def _cbauyz_399(ln):
        m = ln.match(regex("^\\s*-\\s*name:\\s*(.*)\\s*$", ""))
        if m:
            cur = {"name": "", "html": ""}
            tabs.push(cur)
            try:
                cur.name = JSON.parse(m[1])
            except Exception as e:
                cur.name = m[1]
            return
        m = ln.match(regex("^\\s*html:\\s*(.*)\\s*$", ""))
        if m and cur:
            try:
                cur.html = JSON.parse(m[1])
            except Exception as e:
                cur.html = m[1]
    text.substring(idx + marker.length).split("\n").forEach(_cbauyz_399)
    return {"html": text.substring(0, idx), "tabs": tabs if tabs.length else None}
def kdRestoreTabs(tabs):
    def _cbauyz_400(t):
        return {"id": kdTabId(), "name": String(t.name or "Untitled").substring(0, 60), "html": t.html if ((typeof(t.html)) == "string") else ""}
    kdTabs = tabs.map(_cbauyz_400)
    kdTabs = kdTabsToPages(kdTabs)
    if not kdTabs.length:
        kdTabs = [{"id": kdTabId(), "name": "Main", "html": ""}]
    kdActiveTabId = kdTabs[0].id
    kdExpandedTabs = {}
    kdSaveTabs()
    return kdTabs[0].html or ""
if ((typeof(canvas)) != "undefined") and canvas:
    kdLoadTabs()
    try:
        canvas.innerHTML = (kdActiveTab() or {}).html or ""
    except Exception as e:
        pass
    kdRenderTabs()
    kdRenderOutline()
    kdHydrateInteractions()
    isInitialBootSync = False
    # Tag compiles + applet builds mutate the DOM with no input event --
    # watch mutations (debounced) so nothing un-renders on reload!
    # (Clock hands tick every second: pure clock batches never schedule saves!)
    let kdSaveTimer = None
    if (typeof(MutationObserver)) == "function":
        try:
            def _cbauyz_401(recs):
                relevant = False
                for r in recs:
                    const t = r.target
                    const scope = t if (t and (t.nodeType == 1)) else (t and t.parentElement)
                    if (scope and scope.closest) and scope.closest(".applet-gadget-clock, .applet-gadget-system-clock"):
                        continue
                    relevant = True
                    break
                if (not relevant) or kdSaveTimer:
                    return
                def _cbauyz_402():
                    kdSaveTimer = None
                    try:
                        if ((typeof(kdActiveTab)) == "function") and ((typeof(kdSaveTabs)) == "function"):
                            const t = kdActiveTab()
                            if t:
                                t.html = canvas.innerHTML
                            kdSaveTabs()
                    except Exception as e:
                        pass
                kdSaveTimer = setTimeout(_cbauyz_402, 300)
            const kdObs = new MutationObserver(_cbauyz_401)
            kdObs.observe(canvas, {"childList": True, "subtree": True, "characterData": True, "attributes": True})
        except Exception as e:
            pass
    def _cbauyz_403():
        t = kdActiveTab()
        if t:
            t.html = canvas.innerHTML
            kdSaveTabs()
        kdRenderTabs()
        kdRenderOutline()
    canvas.addEventListener("input", _cbauyz_403)
    def _cbauyz_404():
        kdRenderTabs()
        kdRenderOutline()
    document.addEventListener("DOMContentLoaded", _cbauyz_404)
    const tabsAddBtn = document.getElementById("tabs-add-btn")
    if tabsAddBtn:
        def _cbauyz_405():
            playAeroClickSound(700, 0.1)
            n = kdTabs.length + 1
            def _cbauyz_406(t):
                return t.name == ("Tab " + n)
            while kdTabs.some(_cbauyz_406):
                n += 1
            kdTabs.push({"id": kdTabId(), "name": "Tab " + n, "html": ""})
            kdSaveTabs()
            kdActivateTab(kdTabs[kdTabs.length - 1].id)
        tabsAddBtn.addEventListener("click", _cbauyz_405)
    const tabsToggleBtn = document.getElementById("tabs-toggle-btn")
    if tabsToggleBtn:
        def _cbauyz_407():
            playAeroClickSound(450, 0.1)
            section = document.querySelector(".tabs-section")
            if section:
                section.classList.toggle("collapsed")
        tabsToggleBtn.addEventListener("click", _cbauyz_407)
# ==========================================
# ENTER NEVER DRAGS A CHIP ONTO THE NEW LINE!
# Browsers copy an inline style (like a Keydown chip) onto the empty new line, so
# the next letters came out chipped and Enter seemed to "bring the cursor back"!
# ==========================================
if ((typeof(canvas)) != "undefined") and canvas:
    def _cbauyz_408(e):
        if (e.inputType != "insertParagraph") and (e.inputType != "insertLineBreak"):
            return
        sel = window.getSelection()
        if (not sel.rangeCount) or (not sel.isCollapsed):
            return
        n = sel.anchorNode
        el = n and (n if (n.nodeType == 1) else n.parentElement)
        top = None
        while ((((((el and (el != canvas)) and canvas.contains(el)) and (el.tagName == "SPAN")) and el.className) and String(el.className).trim()) and (not (el.textContent or "").replace(regex("[\\s​]", "g"), ""))) and (not el.querySelector("input,select,textarea,[contenteditable=\"false\"]")):
            top = el
            el = el.parentElement
        if not top:
            return
        host = top.parentNode
        idx = Array.prototype.indexOf.call(host.childNodes, top)
        while top.firstChild:
            host.insertBefore(top.firstChild, top)
        top.remove()
        if not host.firstChild:
            host.appendChild(document.createElement("br"))
        r = document.createRange()
        r.setStart(host, Math.min(idx, host.childNodes.length))
        r.collapse(True)
        sel.removeAllRanges()
        sel.addRange(r)
    canvas.addEventListener("input", _cbauyz_408)
# ==========================================
# SELECTION TRUTH: the highlight must show EXACTLY what Delete will remove!
# When a drag ends at the page margin the browser may select a line break without
# painting it, so every selected line break gets its own little highlight tab!
# ==========================================
def _cbauyz_409():
    if ((typeof(canvas)) == "undefined") or (not canvas):
        return
    COLOR = "rgba(168, 85, 247, 0.4)" if (location.pathname.indexOf("bitbook") != (-1)) else "rgba(20, 149, 255, 0.35)"
    layer = None
    queued = False
    LEAF_BLOCKS = "div, p, h1, h2, h3, h4, h5, h6, blockquote, li, pre"
    NESTED = "div, p, h1, h2, h3, h4, h5, h6, blockquote, li, ul, ol, pre"
    def ensure():
        if layer:
            return layer
        layer = document.createElement("div")
        layer.id = "selection-linebreak-layer"
        layer.setAttribute("aria-hidden", "true")
        layer.style.cssText = "position:fixed;left:0;top:0;width:0;height:0;pointer-events:none;z-index:40"
        document.body.appendChild(layer)
        return layer
    def draw():
        queued = False
        L = ensure()
        L.textContent = ""
        sel = window.getSelection()
        if ((((not sel) or (not sel.rangeCount)) or sel.isCollapsed) or (not canvas.contains(sel.anchorNode))) or (not canvas.contains(sel.focusNode)):
            return
        R = sel.getRangeAt(0)
        def _cbauyz_410(b):
            return not b.querySelector(NESTED)
        blocks = [].filter.call(canvas.querySelectorAll(LEAF_BLOCKS), _cbauyz_410)
        frag = document.createDocumentFragment()
        def _cbauyz_411(b, i):
            if (not R.intersectsNode(b)) or (i == (blocks.length - 1)):
                return
            br = document.createRange()
            br.selectNodeContents(b)
            # The selection must run PAST the end of this line to include its line break!
            if R.compareBoundaryPoints(Range.END_TO_END, br) <= 0:
                return
            rect = None
            rs = br.getClientRects()
            if rs.length and (b.textContent or "").length:
                rect = rs[rs.length - 1]
            bb = b.getBoundingClientRect()
            x = rect.right if rect else bb.left
            y = rect.top if rect else bb.top
            h = rect.height if rect else Math.min(bb.height, 28)
            if ((not h) or ((y + h) < 0)) or (y > window.innerHeight):
                return
            tab = document.createElement("div")
            tab.style.cssText = ((((((("position:fixed;left:" + x) + "px;top:") + y) + "px;width:9px;height:") + h) + "px;background:") + COLOR) + ";border-radius:0 3px 3px 0"
            frag.appendChild(tab)
        blocks.forEach(_cbauyz_411)
        L.appendChild(frag)
    def soon():
        if not queued:
            queued = True
            requestAnimationFrame(draw)
    document.addEventListener("selectionchange", soon)
    document.addEventListener("mouseup", soon, True)
    window.addEventListener("resize", soon)
    document.addEventListener("scroll", soon, True)
_cbauyz_409()
# ==========================================
# MULTI-LINE DELETE, THE SAME IN EVERY BROWSER!
# When a selection spans several lines, the app deletes EXACTLY the range you see
# highlighted (some browsers only delete the last line when a drag ends at the margin)!
# ==========================================
def _cbauyz_412():
    if ((typeof(canvas)) == "undefined") or (not canvas):
        return
    ed = canvas
    return
    # Replaced by block-editor.js (every line is its own box now)!
    LEAF = "div, p, h1, h2, h3, h4, h5, h6, blockquote, li, pre"
    NESTED = "div, p, h1, h2, h3, h4, h5, h6, blockquote, li, ul, ol, pre, table"
    busy = False
    lastUndo = None
    def leafOf(node):
        n = node and (node if (node.nodeType == 1) else node.parentNode)
        while n and (n != ed):
            if (n.matches and n.matches(LEAF)) and (not n.querySelector(NESTED)):
                return n
            n = n.parentNode
        return None
    # A boundary that sits directly on the canvas points at a child: use that child's leaf!
    def boundaryLeaf(container, offset, isEnd):
        if container == ed:
            const kids = ed.childNodes
            const k = kids[offset - 1] if isEnd else kids[offset]
            if not k:
                return None
            if k.nodeType == 1:
                const inner = k if ((k.matches and k.matches(LEAF)) and (not k.querySelector(NESTED))) else None
                if inner:
                    return inner
                const leaves = k.querySelectorAll(LEAF)
                def _cbauyz_413(x):
                    return not x.querySelector(NESTED)
                const flt = [].filter.call(leaves, _cbauyz_413)
                return (flt[flt.length - 1] if isEnd else flt[0]) if flt.length else None
            return None
        return leafOf(container)
    def spans():
        sel = window.getSelection()
        if ((((not sel) or (not sel.rangeCount)) or sel.isCollapsed) or (not ed.contains(sel.anchorNode))) or (not ed.contains(sel.focusNode)):
            return None
        R = sel.getRangeAt(0)
        sb = boundaryLeaf(R.startContainer, R.startOffset, False)
        eb = boundaryLeaf(R.endContainer, R.endOffset, True)
        # Both ends inside the same line (or the same loose text): the browser handles it!
        if sb == eb:
            return None
        return {"R": R, "sb": sb, "eb": eb, "sel": sel}
    def textOffset(range):
        pre = document.createRange()
        pre.selectNodeContents(ed)
        pre.setEnd(range.startContainer, range.startOffset)
        return pre.toString().length
    def deleteSpan(info):
        if busy:
            return
        busy = True
        try:
            const R = info.R
            const sb = info.sb
            const eb = info.eb
            const sel = info.sel
            lastUndo = {"html": ed.innerHTML, "off": textOffset(R), "at": Date.now()}
            const sc = R.startContainer
            const so = R.startOffset
            R.deleteContents()
            if (eb and (eb != sb)) and eb.isConnected:
                const parent = eb.parentNode
                if (sb and sb.isConnected) and (sb != eb):
                    # Join the rest of the last line onto the first line!
                    if (not sb.textContent.length) and (not sb.querySelector("img, input, select, [contenteditable=\"false\"]")):
                        def _cbauyz_414(b):
                            b.remove()
                        sb.querySelectorAll("br").forEach(_cbauyz_414)
                    while eb.firstChild:
                        if ((eb.firstChild.nodeName == "BR") and (eb.childNodes.length == 1)) and sb.childNodes.length:
                            eb.firstChild.remove()
                            break
                        sb.appendChild(eb.firstChild)
                    if not sb.firstChild:
                        sb.appendChild(document.createElement("br"))
                else:
                    # The first line is loose text on the canvas: pull the last line's content out beside it!
                    while eb.firstChild:
                        parent.insertBefore(eb.firstChild, eb)
                let p = parent
                eb.remove()
                while (p and (p != ed)) and (not p.firstChild):
                    const up = p.parentNode
                    p.remove()
                    p = up
            const r = document.createRange()
            try:
                if sc.isConnected:
                    r.setStart(sc, Math.min(so, sc.nodeValue.length if (sc.nodeType == 3) else sc.childNodes.length))
                elif sb and sb.isConnected:
                    r.setStart(sb, 0)
                else:
                    r.setStart(ed, 0)
            except Exception as e:
                r.setStart(ed, 0)
            r.collapse(True)
            sel.removeAllRanges()
            sel.addRange(r)
            const mine = lastUndo
            ed.dispatchEvent(new InputEvent("input", {"bubbles": True, "inputType": "deleteContent"}))
            mine.after = ed.innerHTML
            lastUndo = mine
        finally:
            busy = False
    def _cbauyz_415(e):
        if ((e.isComposing or e.ctrlKey) or e.metaKey) or e.altKey:
            return
        del_ = (e.key == "Backspace") or (e.key == "Delete")
        typing = (e.key == "Enter") or (e.key and (e.key.length == 1))
        if (not del_) and (not typing):
            return
        info = spans()
        if not info:
            return
        if del_:
            e.preventDefault()
        deleteSpan(info)
    ed.addEventListener("keydown", _cbauyz_415, True)
    def _cbauyz_416(e):
        if busy or (not e.inputType):
            return
        del_ = e.inputType.indexOf("delete") == 0
        ins = (e.inputType.indexOf("insert") == 0) and (e.inputType != "insertParagraph")
        if (not del_) and (not ins):
            return
        info = spans()
        if not info:
            return
        if del_:
            e.preventDefault()
        deleteSpan(info)
    ed.addEventListener("beforeinput", _cbauyz_416)
    def _cbauyz_417(e):
        info = spans()
        if not info:
            return
        try:
            const holder = document.createElement("div")
            holder.appendChild(info.R.cloneContents())
            e.clipboardData.setData("text/plain", info.sel.toString())
            e.clipboardData.setData("text/html", holder.innerHTML)
            e.preventDefault()
        except Exception as err:
            return
        deleteSpan(info)
    ed.addEventListener("cut", _cbauyz_417, True)
    # Writeout has no snapshot undo: Cmd/Ctrl+Z right after a multi-line delete puts it back!
    if (typeof(bbUndo)) != "function":
        def _cbauyz_418(e):
            if e.isTrusted:
                lastUndo = None
        ed.addEventListener("input", _cbauyz_418)
        def _cbauyz_419(e):
            if ((((not lastUndo) or (not lastUndo.after)) or (not (e.metaKey or e.ctrlKey))) or e.shiftKey) or (String(e.key).toLowerCase() != "z"):
                return
            if ed.innerHTML != lastUndo.after:
                lastUndo = None
                return
            e.preventDefault()
            ed.innerHTML = lastUndo.html
            w = document.createTreeWalker(ed, NodeFilter.SHOW_TEXT)
            let t
            left = lastUndo.off
            r = document.createRange()
            r.setStart(ed, 0)
            js(r"""while ((t = w.nextNode())) { if (left <= t.nodeValue.length) { r.setStart(t, left); break; } left -= t.nodeValue.length; }""")
            r.collapse(True)
            s = window.getSelection()
            s.removeAllRanges()
            s.addRange(r)
            lastUndo = None
            ed.dispatchEvent(new InputEvent("input", {"bubbles": True, "inputType": "historyUndo"}))
        ed.addEventListener("keydown", _cbauyz_419, True)
_cbauyz_412()
