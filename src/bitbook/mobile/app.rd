# radix: js
# ==========================================
# PART 1: GLOBAL ELEMENT SELECTORS & STATE
# ==========================================
# BITBOOK: one-time migration from shared Writeout keys to Bitbook-only keys!
# (Runs before any storage read so existing notes carry over, then never again!)
def fn_gse7():
    pairs = [["writedown_save_slot_1", "bitbook_save_slot_1"], ["writedown_save_slot_2", "bitbook_save_slot_2"], ["writeout_hide_ambient", "bitbook_hide_ambient"], ["writeout_restore_docs", "bitbook_restore_notes"], ["writeout_tabs_v1", "bitbook_tabs_v1"], ["writeout_tabs_active", "bitbook_tabs_active"], ["writeout_picker_view", "bitbook_picker_view"], ["writeout_format_group", "bitbook_format_group"], ["writeout_page_size", "bitbook_note_size"], ["writeout_page_orientation", "bitbook_note_orientation"], ["writeout_doc_password", "bitbook_note_password"]]
    try:
        if localStorage.getItem("bitbook_storage_migrated_v1") == "1":
            return
        def each_p(p):
            try:
                if localStorage.getItem(p[1]) is not null:
                    return
                var v = localStorage.getItem(p[0])
                if v is not null:
                    localStorage.setItem(p[1], v)
            except Exception as e:
                pass
        pairs.forEach(each_p)
        try:
            localStorage.setItem("bitbook_storage_migrated_v1", "1")
        except Exception as e:
            pass
    except Exception as e:
        pass
fn_gse7()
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
    def each_btn(btn):
        if btn.getAttribute("data-pad") == padId:
            btn.classList.add("active")
        else:
            btn.classList.remove("active")
    document.querySelectorAll(".pad-toggle-btn").forEach(each_btn)
    # --- FORCE NATIVE INLINE STRUCTURAL BLOCKING ---
    # Forces the browser engine to drop clean <div> rows on enter instead of bloated paragraphs
    document.execCommand("defaultParagraphSeparator", False, "div")
    # Lower the gate flag right after our very first clean boot load completes
    isInitialBootSync = False
def autoSaveCanvasContent():
    # Prevent saves if initial boot streaming is still executing setup hooks
    if not canvas or isInitialBootSync:
        return
    if currentActivePadId == "3":
        temporaryTableScratchContent = canvas.innerHTML
    else:
        const saveKeyId = f"bitbook_save_slot_{currentActivePadId}"
        localStorage.setItem(saveKeyId, canvas.innerHTML)
# Intercept characters and input modifications to process notes
if canvas:
    canvas.addEventListener("input", autoSaveCanvasContent)
# Bring the saved note back when the app opens, then let saves through
# (unless restoring is turned off, the same setting as the desktop Bitbook)!
def on_domcontentloaded_gse7():
    try:
        const saved = localStorage.getItem("bitbook_save_slot_1")
        if canvas and saved and localStorage.getItem("bitbook_restore_notes") != "0":
            canvas.innerHTML = saved
    except Exception as e:
        pass
    loadActivePadDataStream("1")
document.addEventListener("DOMContentLoaded", on_domcontentloaded_gse7)
# ==========================================
# PART 2: AUDIO SOUND EFFECTS ENGINE
# ==========================================
def playAeroClickSound(frequency=600, duration=0.08):
    try:
        const ctx = window.audioCtx or new (window.AudioContext or window.webkitAudioContext)()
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
    def on_click():
        playAeroClickSound(450, 0.12)
        sidebar.classList.toggle("collapsed")
        if sidebar.classList.contains("collapsed"):
            toggleIcon.style.transform = "rotate(180deg)"
        else:
            toggleIcon.style.transform = "rotate(0deg)"
    toggleZone.addEventListener("click", on_click)
# RESTORED SIDEBAR ACTIONS: Handlers strictly trigger our explicit filesystem saving loops
def each_btn_gse7(btn):
    def on_click_2():
        # Play the responsive audio blip on every button hover click state
        playAeroClickSound(550, 0.1)
        # Use short checks to handle your export/import actions cleanly based on button text
        actionLabelText = btn.innerText.trim().toLowerCase()
        if actionLabelText.includes("export"):
            exportKeydownFile()
        elif actionLabelText.includes("import"):
            document.getElementById("file-loader-gate").click()
    btn.addEventListener("click", on_click_2)
document.querySelectorAll(".pad-toggle-btn, #btn-one-time-table").forEach(each_btn_gse7)
def initializeAmbientDroplets():
    dropletCount = 6
    cfor let i = 0; i < dropletCount; i += 1:
        const drop = document.createElement("div")
        drop.className = "ambient-droplet"
        const size = Math.random() * 80 + 40
        drop.style.width = size + "px"
        drop.style.height = size + "px"
        drop.style.top = Math.random() * 80 + "vh"
        drop.style.left = Math.random() * 90 + "vw"
        drop.style.animationDelay = Math.random() * -15 + "s"
        drop.style.animationDuration = Math.random() * 10 + 15 + "s"
        document.body.appendChild(drop)
initializeAmbientDroplets()
# Launch on application boot directly to Slot 1
# ==========================================
# PART 4: KEYDOWN SHORTCUT & MACRO ENGINE (SECTION A)
# ==========================================
if canvas:
    def on_keydown(e):
        # --- TAB: Tab indents the line and Shift+Tab outdents it (inside code, Tab types a tab)! ---
        if e.key == "Tab" and not e.ctrlKey and not e.metaKey and not e.altKey and e.target and e.target.tagName != "INPUT" and e.target.tagName != "TEXTAREA":
            e.preventDefault()
            const tabAt = window.getSelection().anchorNode
            const tabEl = tabAt and (tabAt.parentElement if tabAt.nodeType == 3 else tabAt)
            if not e.shiftKey and tabEl and tabEl.closest and tabEl.closest("pre"):
                document.execCommand("insertText", False, "\t")
                return
            if typeof(fmtIndentBlocks) == "function":
                fmtIndentBlocks(-1 if e.shiftKey else 1)
            return
        selection = window.getSelection()
        if not selection.rangeCount:
            return
        range = selection.getRangeAt(0)
        # --- FOOTNOTES: "[^1]: text" + Enter becomes the definition block! ---
        if e.key == "Enter" and not e.ctrlKey and not e.metaKey:
            const ae = document.activeElement
            const aNodeX = selection.anchorNode
            const inField = ae and regex(r"^(INPUT|TEXTAREA|SELECT)$", "").test(ae.tagName) or aNodeX and aNodeX.nodeType == 1 and regex(r"^(INPUT|TEXTAREA|SELECT|BUTTON)$", "").test(aNodeX.tagName)
            if not inField and not (window.kdDoc and kdDoc.inFence and selection.anchorNode and kdDoc.inFence(selection.anchorNode, canvas)) and kdTryFootnoteEnter(e, selection, range):
                return
            # --- ENTER AT THE END OF A LINE: every Keydown tag on the line turns into its formatting, right where it is! ---
            const kdLineDone = kdDoc.formatLine(canvas) if not inField and window.kdDoc else False
            if kdLineDone:
                e.preventDefault()
                # ('line' means a whole block was made and a fresh line already waits below it)
                if kdLineDone != "line":
                    try:
                        if typeof(window.kdSplitBlock) == "function":
                            window.kdSplitBlock()
                        else:
                            document.execCommand("insertParagraph")
                    except Exception as err:
                        pass
                if typeof(autoSaveCanvasContent) == "function":
                    autoSaveCanvasContent()
                return
        # --- ESCAPE MECHANIC: Break out cleanly to the right when typing \\ ---
        if e.key == " " or e.key == "Enter":
            const container = range.startContainer
            const formattingWrapper = container.parentElement.closest("span, code, strong, em") if container.nodeType == Node.TEXT_NODE else container.closest("span, code, strong, em")
            if formattingWrapper and formattingWrapper != canvas:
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
            # --- LINE SHORTCUTS: "# " "## " "### " are headings, "#### " to "###### " more headings, "#= " the mega header, "* " a list! ---
            if regex(r"^(#{1,6}|#=|\*)$", "").test(currentLineText) and not (textNode.parentNode and textNode.parentNode.closest and textNode.parentNode.closest("h1,h2,h3,h4,h5,h6,li,pre,code,blockquote")):
                e.preventDefault()
                playAeroClickSound(750, 0.12)
                const lvl = currentLineText.length
                let blockEl
                let holder
                if currentLineText == "*":
                    blockEl = document.createElement("ul")
                    blockEl.className = "bulleted-list"
                    holder = document.createElement("li")
                    blockEl.appendChild(holder)
                else:
                    const mega = currentLineText == "#="
                    blockEl = document.createElement("h1" if mega else "h" + lvl)
                    blockEl.className = "mega-header" if mega else "header-" + lvl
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
                if typeof(autoSaveCanvasContent) == "function":
                    autoSaveCanvasContent()
                return
            # --- LaTeX: "$x^2$" or "$$...$$" then Space becomes typeset math (latex.js)! ---
            if typeof(window.kdMathTryConvert) == "function" and window.kdMathTryConvert(e, currentLineText, textNode, range, selection):
                return
            # --- FOOTNOTES: "[^1] " becomes a linkable chip, "[^1]: text " a definition! ---
            if kdTryFootnoteSpace(e, currentLineText, textNode, range, selection):
                return
            # --- ::name{your text} : a block with your own text in it (| splits a title from its text)! ---
            if window.kdDoc and regex(r"^::[a-z]+\{[^}]*\}$", "").test(currentLineText) and kdDoc.blockFromLine(currentLineText):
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
                if typeof(kdHydrateInteractions) == "function":
                    try:
                        kdHydrateInteractions()
                    except Exception as err:
                        pass
                if typeof(autoSaveCanvasContent) == "function":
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
                    const size = Math.random() * 25 + 15
                    orb.style.width = size + "px"
                    orb.style.height = size + "px"
                    orb.style.left = Math.random() * 80 + 10 + "%"
                    orb.style.animationDelay = Math.random() * 4 + "s"
                    orb.style.animationDuration = Math.random() * 3 + 4 + "s"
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
                    const size = Math.random() * 25 + 15
                    orb.style.width = size + "px"
                    orb.style.height = size + "px"
                    orb.style.left = Math.random() * 80 + 10 + "%"
                    orb.style.animationDelay = Math.random() * 4 + "s"
                    orb.style.animationDuration = Math.random() * 3 + 4 + "s"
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
                def on_click_3():
                    playAeroClickSound(450, 0.1)
                    foldoutBox.classList.toggle("panel-collapsed")
                arrowOrb.addEventListener("click", on_click_3)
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
                def on_click_4():
                    currentStep = (currentStep + 1) % angles.length
                    playAeroClickSound(550, 0.06)
                    pitchLine.style.transform = f"rotate({angles[currentStep]}deg) translateY({angles[currentStep] * -0.5}px)"
                horizonBlock.addEventListener("click", on_click_4)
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
                textNode.nodeValue = currentLineText.replace("::draw", "")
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
                def on_mousedown(evt):
                    isDrawing = True
                    coords = getMouseCoordinates(evt)
                    lastX = coords.x
                    lastY = coords.y
                paintCanvas.addEventListener("mousedown", on_mousedown)
                def on_mousemove(evt):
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
                paintCanvas.addEventListener("mousemove", on_mousemove)
                def on_mouseup():
                    isDrawing = False
                paintCanvas.addEventListener("mouseup", on_mouseup)
                def on_mouseleave():
                    isDrawing = False
                paintCanvas.addEventListener("mouseleave", on_mouseleave)
                def on_click_5():
                    playAeroClickSound(350, 0.1)
                    ctx.clearRect(0, 0, paintCanvas.width, paintCanvas.height)
                clearBtn.addEventListener("click", on_click_5)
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
        # (tags only ever format on Enter now, never while typing)
        if e.key != "Enter":
            return
        # ``` fences: nothing on a fenced line (or between fences, even many lines apart) is ever formatted!
        if regex(r"```", "").test(rawNodeTextValue) or window.kdDoc and kdDoc.inFence and kdDoc.inFence(textNode, canvas):
            return
        definitions = [*[["R", "red"], ["O", "orange"], ["GL", "gold"], ["Y", "yellow"], ["L", "lime"], ["G", "green"], ["TU", "turquoise"], ["T", "teal"], ["C", "cyan"], ["B", "blue"], ["PR", "purple"], ["PK", "pink"], ["SL", "slate"]].flatMap(lambda [k, c]: [{"open": "#" + k + "#", "close": "##", "tagName": "mark", "className": "an-hl an-hl-" + c}, {"open": "#" + k + "#", "close": "#_", "tagName": "mark", "className": "an-hl an-hl-" + c + " an-s-ul"}, {"open": "#" + k + "#", "close": "#~", "tagName": "mark", "className": "an-hl an-hl-" + c + " an-s-st"}, {"open": "#" + k + "#", "close": "#=", "tagName": "mark", "className": "an-hl an-hl-" + c + " an-s-bx"}, {"open": "#" + k + "#", "close": "#]", "tagName": "mark", "className": "an-hl an-hl-" + c + " an-s-cb"}, {"open": "#" + k + "#", "close": "#[", "tagName": "mark", "className": "an-hl an-hl-" + c + " an-s-br"}, {"open": "#" + k + "#", "close": "#>", "tagName": "mark", "className": "an-hl an-hl-" + c + " an-s-gu"}, {"open": "#" + k + "#", "close": "#[[", "tagName": "mark", "className": "an-hl an-hl-" + c + " an-s-db"}, {"open": "#" + k + "#", "close": "#-", "tagName": "mark", "className": "an-hl an-hl-" + c + " an-s-sl"}, {"open": "#" + k + "(", "close": ")", "tagName": "mark", "className": "an-hl an-hl-" + c + " an-s-ink"}, *[["marker", " an-s-mk"], ["glow", " an-s-gl"], ["lasso", " an-s-ls"], ["halo", " an-s-ha"], ["spotlight", " an-s-gf"], ["accent", " an-s-ga"], ["bubble", " an-s-gb"], ["dusk", " an-s-dk"], ["prism", " an-s-pr"], ["complement", " an-s-cm"], ["ticket", " an-s-tk"], ["neon", " an-s-nn"], ["stamp", " an-s-sm"], ["washi", " an-s-tp"], ["checker", " an-s-ck"], ["halftone", " an-s-ht"], ["aurora", " an-s-au"], ["mild", " an-s-ml"], ["wrap", " an-s-gw"], ["belt", " an-s-bt"], ["bucket", " an-s-bk"], ["torpedo", " an-s-tr"], ["bottle", " an-s-bo"], ["packet", " an-s-pk"], ["capsule", " an-s-cs"], ["frost", " an-s-fr"], ["pixel", " an-s-px"], ["flag", " an-s-fl"], ["gem", " an-s-gm"], ["half", " an-s-hf"], ["sweep", " an-s-sw"], ["pop", " an-s-po"], ["tick", " an-s-tc"], ["hatch", " an-s-hc"], ["grid", " an-s-gr"], ["dashbox", " an-s-dx"], ["stitch", " an-s-sh"], ["squiggle", " an-s-sq"], ["double", " an-s-dl"], ["spot", " an-s-sp"], ["leaf", " an-s-lf"], ["underbar", " an-s-ub"], ["overbar", " an-s-ob"], ["zigzag", " an-s-zz"], ["dotted", " an-s-dt"], ["sunken", " an-s-sk"], ["glass", " an-s-gs"], ["pinstripe", " an-s-pn"], ["band", " an-s-bn"], ["misprint", " an-s-mp"], ["ring", " an-s-rg"], ["dashline", " an-s-dn"], ["weave", " an-s-wv"], ["todo", " an-s-td"], ["question", " an-s-qn"], ["idea", " an-s-id"], ["warning", " an-s-wn"], ["source", " an-s-sn"], ["done", " an-s-dd"], ["important", " an-s-ip"], ["note", " an-s-nt"], ["grain", " an-s-gn"], ["linen", " an-s-ln"], ["crosshatch", " an-s-xh"], ["fade", " an-s-fd"], ["speckle", " an-s-sx"], ["corrugated", " an-s-cg"], ["terrazzo", " an-s-tz"], ["pastel", " an-s-pt"], ["electric", " an-s-el"], ["hipen", " an-s-hp"], ["vintage", " an-s-vt"], ["midnight", " an-s-mn"], ["circle", " an-s-ci"], ["scribble", " an-s-sb"], ["doubleunder", " an-s-du"], ["bracketspan", " an-s-bs"], ["pill", " an-s-pl"], ["slant", " an-s-sv"], ["chisel", " an-s-ch"], ["fatmarker", " an-s-fm"], ["drybrush", " an-s-dr"], ["crayon", " an-s-cr"], ["watercolor", " an-s-wc"], ["pencil", " an-s-pc"], ["chalk", " an-s-cl"], ["felt", " an-s-ft"], ["lacquer", " an-s-lq"], ["papercut", " an-s-pp"]].map(lambda [name, cls]: {"open": "#" + k + "." + name + "(", "close": ")", "tagName": "mark", "className": "an-hl an-hl-" + c + cls})]), {"open": "=Y=", "close": "=Y=", "className": "gel-orb gel-y"}, {"open": "=R=", "close": "=R=", "className": "gel-orb gel-r"}, {"open": "=G=", "close": "=G=", "className": "gel-orb gel-g"}, {"open": "=C=", "close": "=C=", "className": "gel-orb gel-c"}, {"open": "=B=", "close": "=B=", "className": "gel-orb gel-b"}, {"open": "=V=", "close": "=V=", "className": "gel-orb gel-v"}, {"open": "=P=", "close": "=P=", "className": "gel-orb gel-p"}, {"open": "=O=", "close": "=O=", "className": "gel-orb gel-o"}, {"open": "=MG=", "close": "=MG=", "className": "gel-orb gel-mg"}, {"open": "=LM=", "close": "=LM=", "className": "gel-orb gel-lm"}, {"open": "=AQ=", "close": "=AQ=", "className": "gel-orb gel-aq"}, {"open": "=SL=", "close": "=SL=", "className": "gel-orb gel-sl"}, {"open": ";RU;", "close": ";RU;", "className": "gel-stone gel-st-ru"}, {"open": ";CN;", "close": ";CN;", "className": "gel-stone gel-st-cn"}, {"open": ";AM;", "close": ";AM;", "className": "gel-stone gel-st-am"}, {"open": ";CT;", "close": ";CT;", "className": "gel-stone gel-st-ct"}, {"open": ";PD;", "close": ";PD;", "className": "gel-stone gel-st-pd"}, {"open": ";EM;", "close": ";EM;", "className": "gel-stone gel-st-em"}, {"open": ";JD;", "close": ";JD;", "className": "gel-stone gel-st-jd"}, {"open": ";TQ;", "close": ";TQ;", "className": "gel-stone gel-st-tq"}, {"open": ";TZ;", "close": ";TZ;", "className": "gel-stone gel-st-tz"}, {"open": ";SP;", "close": ";SP;", "className": "gel-stone gel-st-sp"}, {"open": ";LP;", "close": ";LP;", "className": "gel-stone gel-st-lp"}, {"open": ";AT;", "close": ";AT;", "className": "gel-stone gel-st-at"}, {"open": ";RQ;", "close": ";RQ;", "className": "gel-stone gel-st-rq"}, {"open": ";OX;", "close": ";OX;", "className": "gel-stone gel-st-ox"}, {"open": "&&", "close": "&&", "className": "spark-text"}, {"open": "~G~", "close": "~G~", "className": "gel-green-flash"}, {"open": "~U~", "close": "~U~", "className": "liquid-underline"}, {"open": "~B~", "close": "~B~", "className": "glossy-border-badge"}, {"open": "~S~", "close": "~S~", "className": "cyber-glow-spark"}, {"open": "~L~", "close": "~L~", "className": "liquid-text-glow"}, {"open": "~M~", "close": "~M~", "className": "reflected-text-block", "isMirror": True}, {"open": "~E~", "close": "~E~", "className": "embossed-glass-text"}, {"open": "~W~", "close": "~W~", "className": "kinetic-wave-text", "isWave": True}, {"open": "`", "close": "`", "tagName": "code"}, {"open": "**", "close": "**", "tagName": "strong"}, {"open": "*", "close": "*", "tagName": "em", "isItalic": True}, {"open": "!#R#", "close": "#", "className": "aero-tag-chip tag-chip-r"}, {"open": "!#O#", "close": "#", "className": "aero-tag-chip tag-chip-o"}, {"open": "!#GL#", "close": "#", "className": "aero-tag-chip tag-chip-gl"}, {"open": "!#Y#", "close": "#", "className": "aero-tag-chip tag-chip-y"}, {"open": "!#L#", "close": "#", "className": "aero-tag-chip tag-chip-l"}, {"open": "!#G#", "close": "#", "className": "aero-tag-chip tag-chip-g"}, {"open": "!#TU#", "close": "#", "className": "aero-tag-chip tag-chip-tu"}, {"open": "!#T#", "close": "#", "className": "aero-tag-chip tag-chip-t"}, {"open": "!#C#", "close": "#", "className": "aero-tag-chip tag-chip-c"}, {"open": "!#B#", "close": "#", "className": "aero-tag-chip tag-chip-b"}, {"open": "!#PR#", "close": "#", "className": "aero-tag-chip tag-chip-pr"}, {"open": "!#PK#", "close": "#", "className": "aero-tag-chip tag-chip-pk"}, {"open": "!#W#", "close": "#", "className": "aero-tag-chip tag-chip-w"}, {"open": "!#FG#", "close": "#", "className": "aero-tag-chip tag-chip-fg"}, {"open": "!#SL#", "close": "#", "className": "aero-tag-chip tag-chip-sl"}, {"open": "!#BK#", "close": "#", "className": "aero-tag-chip tag-chip-bk"}, {"open": "!#A#", "close": "#", "className": "aero-tag-chip tag-chip-a"}, {"open": "#C#", "close": "#", "className": "gel-bubble-chip gel-chip-cyan"}, {"open": "#O#", "close": "#", "className": "gel-bubble-chip gel-chip-orange"}, {"open": "#G#", "close": "#", "className": "gel-bubble-chip gel-chip-green"}, {"open": "#R#", "close": "#", "className": "gel-bubble-chip gel-chip-red"}, {"open": "#PR#", "close": "#", "className": "gel-bubble-chip gel-chip-purple"}, {"open": "#PK#", "close": "#", "className": "gel-bubble-chip gel-chip-pink"}, {"open": "#Y#", "close": "#", "className": "gel-bubble-chip gel-chip-yellow"}, {"open": "#B#", "close": "#", "className": "gel-bubble-chip gel-chip-blue"}, {"open": "#L#", "close": "#", "className": "gel-bubble-chip gel-chip-lime"}, {"open": "#T#", "close": "#", "className": "gel-bubble-chip gel-chip-teal"}, {"open": "#GL#", "close": "#", "className": "gel-bubble-chip gel-chip-gold"}, {"open": "#SL#", "close": "#", "className": "gel-bubble-chip gel-chip-slate"}, {"open": "#W#", "close": "#", "className": "gel-bubble-chip gel-chip-white"}, {"open": "#BK#", "close": "#", "className": "gel-bubble-chip gel-chip-black"}, {"open": "#FG#", "close": "#", "className": "gel-bubble-chip gel-chip-fog"}, {"open": "#TU#", "close": "#", "className": "gel-bubble-chip gel-chip-turquoise"}, {"open": "#^R^", "close": "^", "className": "gel-tab-chip gel-tab-red"}, {"open": "#^O^", "close": "^", "className": "gel-tab-chip gel-tab-orange"}, {"open": "#^GL^", "close": "^", "className": "gel-tab-chip gel-tab-gold"}, {"open": "#^Y^", "close": "^", "className": "gel-tab-chip gel-tab-yellow"}, {"open": "#^L^", "close": "^", "className": "gel-tab-chip gel-tab-lime"}, {"open": "#^G^", "close": "^", "className": "gel-tab-chip gel-tab-green"}, {"open": "#^TU^", "close": "^", "className": "gel-tab-chip gel-tab-turquoise"}, {"open": "#^T^", "close": "^", "className": "gel-tab-chip gel-tab-teal"}, {"open": "#^C^", "close": "^", "className": "gel-tab-chip gel-tab-cyan"}, {"open": "#^B^", "close": "^", "className": "gel-tab-chip gel-tab-blue"}, {"open": "#^PR^", "close": "^", "className": "gel-tab-chip gel-tab-purple"}, {"open": "#^PK^", "close": "^", "className": "gel-tab-chip gel-tab-pink"}, {"open": "#^W^", "close": "^", "className": "gel-tab-chip gel-tab-white"}, {"open": "#^FG^", "close": "^", "className": "gel-tab-chip gel-tab-fog"}, {"open": "#^SL^", "close": "^", "className": "gel-tab-chip gel-tab-slate"}, {"open": "#^BK^", "close": "^", "className": "gel-tab-chip gel-tab-black"}, {"open": "#+R+", "close": "+", "className": "gel-drop-chip gel-drop-red"}, {"open": "#+O+", "close": "+", "className": "gel-drop-chip gel-drop-orange"}, {"open": "#+GL+", "close": "+", "className": "gel-drop-chip gel-drop-gold"}, {"open": "#+Y+", "close": "+", "className": "gel-drop-chip gel-drop-yellow"}, {"open": "#+L+", "close": "+", "className": "gel-drop-chip gel-drop-lime"}, {"open": "#+G+", "close": "+", "className": "gel-drop-chip gel-drop-green"}, {"open": "#+TU+", "close": "+", "className": "gel-drop-chip gel-drop-turquoise"}, {"open": "#+T+", "close": "+", "className": "gel-drop-chip gel-drop-teal"}, {"open": "#+C+", "close": "+", "className": "gel-drop-chip gel-drop-cyan"}, {"open": "#+B+", "close": "+", "className": "gel-drop-chip gel-drop-blue"}, {"open": "#+PR+", "close": "+", "className": "gel-drop-chip gel-drop-purple"}, {"open": "#+PK+", "close": "+", "className": "gel-drop-chip gel-drop-pink"}, {"open": "#+W+", "close": "+", "className": "gel-drop-chip gel-drop-white"}, {"open": "#+FG+", "close": "+", "className": "gel-drop-chip gel-drop-fog"}, {"open": "#+SL+", "close": "+", "className": "gel-drop-chip gel-drop-slate"}, {"open": "#+BK+", "close": "+", "className": "gel-drop-chip gel-drop-black"}, {"open": "#:R:", "close": ":", "className": "gel-split-chip gel-split-red"}, {"open": "#:O:", "close": ":", "className": "gel-split-chip gel-split-orange"}, {"open": "#:GL:", "close": ":", "className": "gel-split-chip gel-split-gold"}, {"open": "#:Y:", "close": ":", "className": "gel-split-chip gel-split-yellow"}, {"open": "#:L:", "close": ":", "className": "gel-split-chip gel-split-lime"}, {"open": "#:G:", "close": ":", "className": "gel-split-chip gel-split-green"}, {"open": "#:TU:", "close": ":", "className": "gel-split-chip gel-split-turquoise"}, {"open": "#:T:", "close": ":", "className": "gel-split-chip gel-split-teal"}, {"open": "#:C:", "close": ":", "className": "gel-split-chip gel-split-cyan"}, {"open": "#:B:", "close": ":", "className": "gel-split-chip gel-split-blue"}, {"open": "#:PR:", "close": ":", "className": "gel-split-chip gel-split-purple"}, {"open": "#:PK:", "close": ":", "className": "gel-split-chip gel-split-pink"}, {"open": "#:W:", "close": ":", "className": "gel-split-chip gel-split-white"}, {"open": "#:FG:", "close": ":", "className": "gel-split-chip gel-split-fog"}, {"open": "#:SL:", "close": ":", "className": "gel-split-chip gel-split-slate"}, {"open": "#:BK:", "close": ":", "className": "gel-split-chip gel-split-black"}, {"open": "#;R;", "close": ";", "className": "gel-lens-chip gel-lens-red"}, {"open": "#;O;", "close": ";", "className": "gel-lens-chip gel-lens-orange"}, {"open": "#;GL;", "close": ";", "className": "gel-lens-chip gel-lens-gold"}, {"open": "#;Y;", "close": ";", "className": "gel-lens-chip gel-lens-yellow"}, {"open": "#;L;", "close": ";", "className": "gel-lens-chip gel-lens-lime"}, {"open": "#;G;", "close": ";", "className": "gel-lens-chip gel-lens-green"}, {"open": "#;TU;", "close": ";", "className": "gel-lens-chip gel-lens-turquoise"}, {"open": "#;T;", "close": ";", "className": "gel-lens-chip gel-lens-teal"}, {"open": "#;C;", "close": ";", "className": "gel-lens-chip gel-lens-cyan"}, {"open": "#;B;", "close": ";", "className": "gel-lens-chip gel-lens-blue"}, {"open": "#;PR;", "close": ";", "className": "gel-lens-chip gel-lens-purple"}, {"open": "#;PK;", "close": ";", "className": "gel-lens-chip gel-lens-pink"}, {"open": "#;W;", "close": ";", "className": "gel-lens-chip gel-lens-white"}, {"open": "#;FG;", "close": ";", "className": "gel-lens-chip gel-lens-fog"}, {"open": "#;SL;", "close": ";", "className": "gel-lens-chip gel-lens-slate"}, {"open": "#;BK;", "close": ";", "className": "gel-lens-chip gel-lens-black"}, {"open": "%10%R%", "close": "%##", "className": "gel-sx-chip gel-sx-10 gel-sx-red"}, {"open": "%10%O%", "close": "%##", "className": "gel-sx-chip gel-sx-10 gel-sx-orange"}, {"open": "%10%GL%", "close": "%##", "className": "gel-sx-chip gel-sx-10 gel-sx-gold"}, {"open": "%10%Y%", "close": "%##", "className": "gel-sx-chip gel-sx-10 gel-sx-yellow"}, {"open": "%10%L%", "close": "%##", "className": "gel-sx-chip gel-sx-10 gel-sx-lime"}, {"open": "%10%G%", "close": "%##", "className": "gel-sx-chip gel-sx-10 gel-sx-green"}, {"open": "%10%TU%", "close": "%##", "className": "gel-sx-chip gel-sx-10 gel-sx-turquoise"}, {"open": "%10%T%", "close": "%##", "className": "gel-sx-chip gel-sx-10 gel-sx-teal"}, {"open": "%10%C%", "close": "%##", "className": "gel-sx-chip gel-sx-10 gel-sx-cyan"}, {"open": "%10%B%", "close": "%##", "className": "gel-sx-chip gel-sx-10 gel-sx-blue"}, {"open": "%10%PR%", "close": "%##", "className": "gel-sx-chip gel-sx-10 gel-sx-purple"}, {"open": "%10%PK%", "close": "%##", "className": "gel-sx-chip gel-sx-10 gel-sx-pink"}, {"open": "%10%W%", "close": "%##", "className": "gel-sx-chip gel-sx-10 gel-sx-white"}, {"open": "%10%FG%", "close": "%##", "className": "gel-sx-chip gel-sx-10 gel-sx-fog"}, {"open": "%10%SL%", "close": "%##", "className": "gel-sx-chip gel-sx-10 gel-sx-slate"}, {"open": "%10%BK%", "close": "%##", "className": "gel-sx-chip gel-sx-10 gel-sx-black"}, {"open": "%9%R%", "close": "%##", "className": "gel-sx-chip gel-sx-9 gel-sx-red"}, {"open": "%9%O%", "close": "%##", "className": "gel-sx-chip gel-sx-9 gel-sx-orange"}, {"open": "%9%GL%", "close": "%##", "className": "gel-sx-chip gel-sx-9 gel-sx-gold"}, {"open": "%9%Y%", "close": "%##", "className": "gel-sx-chip gel-sx-9 gel-sx-yellow"}, {"open": "%9%L%", "close": "%##", "className": "gel-sx-chip gel-sx-9 gel-sx-lime"}, {"open": "%9%G%", "close": "%##", "className": "gel-sx-chip gel-sx-9 gel-sx-green"}, {"open": "%9%TU%", "close": "%##", "className": "gel-sx-chip gel-sx-9 gel-sx-turquoise"}, {"open": "%9%T%", "close": "%##", "className": "gel-sx-chip gel-sx-9 gel-sx-teal"}, {"open": "%9%C%", "close": "%##", "className": "gel-sx-chip gel-sx-9 gel-sx-cyan"}, {"open": "%9%B%", "close": "%##", "className": "gel-sx-chip gel-sx-9 gel-sx-blue"}, {"open": "%9%PR%", "close": "%##", "className": "gel-sx-chip gel-sx-9 gel-sx-purple"}, {"open": "%9%PK%", "close": "%##", "className": "gel-sx-chip gel-sx-9 gel-sx-pink"}, {"open": "%9%W%", "close": "%##", "className": "gel-sx-chip gel-sx-9 gel-sx-white"}, {"open": "%9%FG%", "close": "%##", "className": "gel-sx-chip gel-sx-9 gel-sx-fog"}, {"open": "%9%SL%", "close": "%##", "className": "gel-sx-chip gel-sx-9 gel-sx-slate"}, {"open": "%9%BK%", "close": "%##", "className": "gel-sx-chip gel-sx-9 gel-sx-black"}, {"open": "%8%R%", "close": "%##", "className": "gel-sx-chip gel-sx-8 gel-sx-red"}, {"open": "%8%O%", "close": "%##", "className": "gel-sx-chip gel-sx-8 gel-sx-orange"}, {"open": "%8%GL%", "close": "%##", "className": "gel-sx-chip gel-sx-8 gel-sx-gold"}, {"open": "%8%Y%", "close": "%##", "className": "gel-sx-chip gel-sx-8 gel-sx-yellow"}, {"open": "%8%L%", "close": "%##", "className": "gel-sx-chip gel-sx-8 gel-sx-lime"}, {"open": "%8%G%", "close": "%##", "className": "gel-sx-chip gel-sx-8 gel-sx-green"}, {"open": "%8%TU%", "close": "%##", "className": "gel-sx-chip gel-sx-8 gel-sx-turquoise"}, {"open": "%8%T%", "close": "%##", "className": "gel-sx-chip gel-sx-8 gel-sx-teal"}, {"open": "%8%C%", "close": "%##", "className": "gel-sx-chip gel-sx-8 gel-sx-cyan"}, {"open": "%8%B%", "close": "%##", "className": "gel-sx-chip gel-sx-8 gel-sx-blue"}, {"open": "%8%PR%", "close": "%##", "className": "gel-sx-chip gel-sx-8 gel-sx-purple"}, {"open": "%8%PK%", "close": "%##", "className": "gel-sx-chip gel-sx-8 gel-sx-pink"}, {"open": "%8%W%", "close": "%##", "className": "gel-sx-chip gel-sx-8 gel-sx-white"}, {"open": "%8%FG%", "close": "%##", "className": "gel-sx-chip gel-sx-8 gel-sx-fog"}, {"open": "%8%SL%", "close": "%##", "className": "gel-sx-chip gel-sx-8 gel-sx-slate"}, {"open": "%8%BK%", "close": "%##", "className": "gel-sx-chip gel-sx-8 gel-sx-black"}, {"open": "%7%R%", "close": "%##", "className": "gel-sx-chip gel-sx-7 gel-sx-red"}, {"open": "%7%O%", "close": "%##", "className": "gel-sx-chip gel-sx-7 gel-sx-orange"}, {"open": "%7%GL%", "close": "%##", "className": "gel-sx-chip gel-sx-7 gel-sx-gold"}, {"open": "%7%Y%", "close": "%##", "className": "gel-sx-chip gel-sx-7 gel-sx-yellow"}, {"open": "%7%L%", "close": "%##", "className": "gel-sx-chip gel-sx-7 gel-sx-lime"}, {"open": "%7%G%", "close": "%##", "className": "gel-sx-chip gel-sx-7 gel-sx-green"}, {"open": "%7%TU%", "close": "%##", "className": "gel-sx-chip gel-sx-7 gel-sx-turquoise"}, {"open": "%7%T%", "close": "%##", "className": "gel-sx-chip gel-sx-7 gel-sx-teal"}, {"open": "%7%C%", "close": "%##", "className": "gel-sx-chip gel-sx-7 gel-sx-cyan"}, {"open": "%7%B%", "close": "%##", "className": "gel-sx-chip gel-sx-7 gel-sx-blue"}, {"open": "%7%PR%", "close": "%##", "className": "gel-sx-chip gel-sx-7 gel-sx-purple"}, {"open": "%7%PK%", "close": "%##", "className": "gel-sx-chip gel-sx-7 gel-sx-pink"}, {"open": "%7%W%", "close": "%##", "className": "gel-sx-chip gel-sx-7 gel-sx-white"}, {"open": "%7%FG%", "close": "%##", "className": "gel-sx-chip gel-sx-7 gel-sx-fog"}, {"open": "%7%SL%", "close": "%##", "className": "gel-sx-chip gel-sx-7 gel-sx-slate"}, {"open": "%7%BK%", "close": "%##", "className": "gel-sx-chip gel-sx-7 gel-sx-black"}, {"open": "%6%R%", "close": "%##", "className": "gel-sx-chip gel-sx-6 gel-sx-red"}, {"open": "%6%O%", "close": "%##", "className": "gel-sx-chip gel-sx-6 gel-sx-orange"}, {"open": "%6%GL%", "close": "%##", "className": "gel-sx-chip gel-sx-6 gel-sx-gold"}, {"open": "%6%Y%", "close": "%##", "className": "gel-sx-chip gel-sx-6 gel-sx-yellow"}, {"open": "%6%L%", "close": "%##", "className": "gel-sx-chip gel-sx-6 gel-sx-lime"}, {"open": "%6%G%", "close": "%##", "className": "gel-sx-chip gel-sx-6 gel-sx-green"}, {"open": "%6%TU%", "close": "%##", "className": "gel-sx-chip gel-sx-6 gel-sx-turquoise"}, {"open": "%6%T%", "close": "%##", "className": "gel-sx-chip gel-sx-6 gel-sx-teal"}, {"open": "%6%C%", "close": "%##", "className": "gel-sx-chip gel-sx-6 gel-sx-cyan"}, {"open": "%6%B%", "close": "%##", "className": "gel-sx-chip gel-sx-6 gel-sx-blue"}, {"open": "%6%PR%", "close": "%##", "className": "gel-sx-chip gel-sx-6 gel-sx-purple"}, {"open": "%6%PK%", "close": "%##", "className": "gel-sx-chip gel-sx-6 gel-sx-pink"}, {"open": "%6%W%", "close": "%##", "className": "gel-sx-chip gel-sx-6 gel-sx-white"}, {"open": "%6%FG%", "close": "%##", "className": "gel-sx-chip gel-sx-6 gel-sx-fog"}, {"open": "%6%SL%", "close": "%##", "className": "gel-sx-chip gel-sx-6 gel-sx-slate"}, {"open": "%6%BK%", "close": "%##", "className": "gel-sx-chip gel-sx-6 gel-sx-black"}, {"open": "%5%R%", "close": "%##", "className": "gel-sx-chip gel-sx-5 gel-sx-red"}, {"open": "%5%O%", "close": "%##", "className": "gel-sx-chip gel-sx-5 gel-sx-orange"}, {"open": "%5%GL%", "close": "%##", "className": "gel-sx-chip gel-sx-5 gel-sx-gold"}, {"open": "%5%Y%", "close": "%##", "className": "gel-sx-chip gel-sx-5 gel-sx-yellow"}, {"open": "%5%L%", "close": "%##", "className": "gel-sx-chip gel-sx-5 gel-sx-lime"}, {"open": "%5%G%", "close": "%##", "className": "gel-sx-chip gel-sx-5 gel-sx-green"}, {"open": "%5%TU%", "close": "%##", "className": "gel-sx-chip gel-sx-5 gel-sx-turquoise"}, {"open": "%5%T%", "close": "%##", "className": "gel-sx-chip gel-sx-5 gel-sx-teal"}, {"open": "%5%C%", "close": "%##", "className": "gel-sx-chip gel-sx-5 gel-sx-cyan"}, {"open": "%5%B%", "close": "%##", "className": "gel-sx-chip gel-sx-5 gel-sx-blue"}, {"open": "%5%PR%", "close": "%##", "className": "gel-sx-chip gel-sx-5 gel-sx-purple"}, {"open": "%5%PK%", "close": "%##", "className": "gel-sx-chip gel-sx-5 gel-sx-pink"}, {"open": "%5%W%", "close": "%##", "className": "gel-sx-chip gel-sx-5 gel-sx-white"}, {"open": "%5%FG%", "close": "%##", "className": "gel-sx-chip gel-sx-5 gel-sx-fog"}, {"open": "%5%SL%", "close": "%##", "className": "gel-sx-chip gel-sx-5 gel-sx-slate"}, {"open": "%5%BK%", "close": "%##", "className": "gel-sx-chip gel-sx-5 gel-sx-black"}, {"open": "%4%R%", "close": "%##", "className": "gel-sx-chip gel-sx-4 gel-sx-red"}, {"open": "%4%O%", "close": "%##", "className": "gel-sx-chip gel-sx-4 gel-sx-orange"}, {"open": "%4%GL%", "close": "%##", "className": "gel-sx-chip gel-sx-4 gel-sx-gold"}, {"open": "%4%Y%", "close": "%##", "className": "gel-sx-chip gel-sx-4 gel-sx-yellow"}, {"open": "%4%L%", "close": "%##", "className": "gel-sx-chip gel-sx-4 gel-sx-lime"}, {"open": "%4%G%", "close": "%##", "className": "gel-sx-chip gel-sx-4 gel-sx-green"}, {"open": "%4%TU%", "close": "%##", "className": "gel-sx-chip gel-sx-4 gel-sx-turquoise"}, {"open": "%4%T%", "close": "%##", "className": "gel-sx-chip gel-sx-4 gel-sx-teal"}, {"open": "%4%C%", "close": "%##", "className": "gel-sx-chip gel-sx-4 gel-sx-cyan"}, {"open": "%4%B%", "close": "%##", "className": "gel-sx-chip gel-sx-4 gel-sx-blue"}, {"open": "%4%PR%", "close": "%##", "className": "gel-sx-chip gel-sx-4 gel-sx-purple"}, {"open": "%4%PK%", "close": "%##", "className": "gel-sx-chip gel-sx-4 gel-sx-pink"}, {"open": "%4%W%", "close": "%##", "className": "gel-sx-chip gel-sx-4 gel-sx-white"}, {"open": "%4%FG%", "close": "%##", "className": "gel-sx-chip gel-sx-4 gel-sx-fog"}, {"open": "%4%SL%", "close": "%##", "className": "gel-sx-chip gel-sx-4 gel-sx-slate"}, {"open": "%4%BK%", "close": "%##", "className": "gel-sx-chip gel-sx-4 gel-sx-black"}, {"open": "%3%R%", "close": "%##", "className": "gel-sx-chip gel-sx-3 gel-sx-red"}, {"open": "%3%O%", "close": "%##", "className": "gel-sx-chip gel-sx-3 gel-sx-orange"}, {"open": "%3%GL%", "close": "%##", "className": "gel-sx-chip gel-sx-3 gel-sx-gold"}, {"open": "%3%Y%", "close": "%##", "className": "gel-sx-chip gel-sx-3 gel-sx-yellow"}, {"open": "%3%L%", "close": "%##", "className": "gel-sx-chip gel-sx-3 gel-sx-lime"}, {"open": "%3%G%", "close": "%##", "className": "gel-sx-chip gel-sx-3 gel-sx-green"}, {"open": "%3%TU%", "close": "%##", "className": "gel-sx-chip gel-sx-3 gel-sx-turquoise"}, {"open": "%3%T%", "close": "%##", "className": "gel-sx-chip gel-sx-3 gel-sx-teal"}, {"open": "%3%C%", "close": "%##", "className": "gel-sx-chip gel-sx-3 gel-sx-cyan"}, {"open": "%3%B%", "close": "%##", "className": "gel-sx-chip gel-sx-3 gel-sx-blue"}, {"open": "%3%PR%", "close": "%##", "className": "gel-sx-chip gel-sx-3 gel-sx-purple"}, {"open": "%3%PK%", "close": "%##", "className": "gel-sx-chip gel-sx-3 gel-sx-pink"}, {"open": "%3%W%", "close": "%##", "className": "gel-sx-chip gel-sx-3 gel-sx-white"}, {"open": "%3%FG%", "close": "%##", "className": "gel-sx-chip gel-sx-3 gel-sx-fog"}, {"open": "%3%SL%", "close": "%##", "className": "gel-sx-chip gel-sx-3 gel-sx-slate"}, {"open": "%3%BK%", "close": "%##", "className": "gel-sx-chip gel-sx-3 gel-sx-black"}, {"open": "%2%R%", "close": "%##", "className": "gel-sx-chip gel-sx-2 gel-sx-red"}, {"open": "%2%O%", "close": "%##", "className": "gel-sx-chip gel-sx-2 gel-sx-orange"}, {"open": "%2%GL%", "close": "%##", "className": "gel-sx-chip gel-sx-2 gel-sx-gold"}, {"open": "%2%Y%", "close": "%##", "className": "gel-sx-chip gel-sx-2 gel-sx-yellow"}, {"open": "%2%L%", "close": "%##", "className": "gel-sx-chip gel-sx-2 gel-sx-lime"}, {"open": "%2%G%", "close": "%##", "className": "gel-sx-chip gel-sx-2 gel-sx-green"}, {"open": "%2%TU%", "close": "%##", "className": "gel-sx-chip gel-sx-2 gel-sx-turquoise"}, {"open": "%2%T%", "close": "%##", "className": "gel-sx-chip gel-sx-2 gel-sx-teal"}, {"open": "%2%C%", "close": "%##", "className": "gel-sx-chip gel-sx-2 gel-sx-cyan"}, {"open": "%2%B%", "close": "%##", "className": "gel-sx-chip gel-sx-2 gel-sx-blue"}, {"open": "%2%PR%", "close": "%##", "className": "gel-sx-chip gel-sx-2 gel-sx-purple"}, {"open": "%2%PK%", "close": "%##", "className": "gel-sx-chip gel-sx-2 gel-sx-pink"}, {"open": "%2%W%", "close": "%##", "className": "gel-sx-chip gel-sx-2 gel-sx-white"}, {"open": "%2%FG%", "close": "%##", "className": "gel-sx-chip gel-sx-2 gel-sx-fog"}, {"open": "%2%SL%", "close": "%##", "className": "gel-sx-chip gel-sx-2 gel-sx-slate"}, {"open": "%2%BK%", "close": "%##", "className": "gel-sx-chip gel-sx-2 gel-sx-black"}, {"open": "%1%R%", "close": "%##", "className": "gel-sx-chip gel-sx-1 gel-sx-red"}, {"open": "%1%O%", "close": "%##", "className": "gel-sx-chip gel-sx-1 gel-sx-orange"}, {"open": "%1%GL%", "close": "%##", "className": "gel-sx-chip gel-sx-1 gel-sx-gold"}, {"open": "%1%Y%", "close": "%##", "className": "gel-sx-chip gel-sx-1 gel-sx-yellow"}, {"open": "%1%L%", "close": "%##", "className": "gel-sx-chip gel-sx-1 gel-sx-lime"}, {"open": "%1%G%", "close": "%##", "className": "gel-sx-chip gel-sx-1 gel-sx-green"}, {"open": "%1%TU%", "close": "%##", "className": "gel-sx-chip gel-sx-1 gel-sx-turquoise"}, {"open": "%1%T%", "close": "%##", "className": "gel-sx-chip gel-sx-1 gel-sx-teal"}, {"open": "%1%C%", "close": "%##", "className": "gel-sx-chip gel-sx-1 gel-sx-cyan"}, {"open": "%1%B%", "close": "%##", "className": "gel-sx-chip gel-sx-1 gel-sx-blue"}, {"open": "%1%PR%", "close": "%##", "className": "gel-sx-chip gel-sx-1 gel-sx-purple"}, {"open": "%1%PK%", "close": "%##", "className": "gel-sx-chip gel-sx-1 gel-sx-pink"}, {"open": "%1%W%", "close": "%##", "className": "gel-sx-chip gel-sx-1 gel-sx-white"}, {"open": "%1%FG%", "close": "%##", "className": "gel-sx-chip gel-sx-1 gel-sx-fog"}, {"open": "%1%SL%", "close": "%##", "className": "gel-sx-chip gel-sx-1 gel-sx-slate"}, {"open": "%1%BK%", "close": "%##", "className": "gel-sx-chip gel-sx-1 gel-sx-black"}, {"open": "%20%R%", "close": "%##", "className": "gel-sx-chip gel-sx-20 gel-sx-red"}, {"open": "%20%O%", "close": "%##", "className": "gel-sx-chip gel-sx-20 gel-sx-orange"}, {"open": "%20%GL%", "close": "%##", "className": "gel-sx-chip gel-sx-20 gel-sx-gold"}, {"open": "%20%Y%", "close": "%##", "className": "gel-sx-chip gel-sx-20 gel-sx-yellow"}, {"open": "%20%L%", "close": "%##", "className": "gel-sx-chip gel-sx-20 gel-sx-lime"}, {"open": "%20%G%", "close": "%##", "className": "gel-sx-chip gel-sx-20 gel-sx-green"}, {"open": "%20%TU%", "close": "%##", "className": "gel-sx-chip gel-sx-20 gel-sx-turquoise"}, {"open": "%20%T%", "close": "%##", "className": "gel-sx-chip gel-sx-20 gel-sx-teal"}, {"open": "%20%C%", "close": "%##", "className": "gel-sx-chip gel-sx-20 gel-sx-cyan"}, {"open": "%20%B%", "close": "%##", "className": "gel-sx-chip gel-sx-20 gel-sx-blue"}, {"open": "%20%PR%", "close": "%##", "className": "gel-sx-chip gel-sx-20 gel-sx-purple"}, {"open": "%20%PK%", "close": "%##", "className": "gel-sx-chip gel-sx-20 gel-sx-pink"}, {"open": "%20%W%", "close": "%##", "className": "gel-sx-chip gel-sx-20 gel-sx-white"}, {"open": "%20%FG%", "close": "%##", "className": "gel-sx-chip gel-sx-20 gel-sx-fog"}, {"open": "%20%SL%", "close": "%##", "className": "gel-sx-chip gel-sx-20 gel-sx-slate"}, {"open": "%20%BK%", "close": "%##", "className": "gel-sx-chip gel-sx-20 gel-sx-black"}, {"open": "%19%R%", "close": "%##", "className": "gel-sx-chip gel-sx-19 gel-sx-red"}, {"open": "%19%O%", "close": "%##", "className": "gel-sx-chip gel-sx-19 gel-sx-orange"}, {"open": "%19%GL%", "close": "%##", "className": "gel-sx-chip gel-sx-19 gel-sx-gold"}, {"open": "%19%Y%", "close": "%##", "className": "gel-sx-chip gel-sx-19 gel-sx-yellow"}, {"open": "%19%L%", "close": "%##", "className": "gel-sx-chip gel-sx-19 gel-sx-lime"}, {"open": "%19%G%", "close": "%##", "className": "gel-sx-chip gel-sx-19 gel-sx-green"}, {"open": "%19%TU%", "close": "%##", "className": "gel-sx-chip gel-sx-19 gel-sx-turquoise"}, {"open": "%19%T%", "close": "%##", "className": "gel-sx-chip gel-sx-19 gel-sx-teal"}, {"open": "%19%C%", "close": "%##", "className": "gel-sx-chip gel-sx-19 gel-sx-cyan"}, {"open": "%19%B%", "close": "%##", "className": "gel-sx-chip gel-sx-19 gel-sx-blue"}, {"open": "%19%PR%", "close": "%##", "className": "gel-sx-chip gel-sx-19 gel-sx-purple"}, {"open": "%19%PK%", "close": "%##", "className": "gel-sx-chip gel-sx-19 gel-sx-pink"}, {"open": "%19%W%", "close": "%##", "className": "gel-sx-chip gel-sx-19 gel-sx-white"}, {"open": "%19%FG%", "close": "%##", "className": "gel-sx-chip gel-sx-19 gel-sx-fog"}, {"open": "%19%SL%", "close": "%##", "className": "gel-sx-chip gel-sx-19 gel-sx-slate"}, {"open": "%19%BK%", "close": "%##", "className": "gel-sx-chip gel-sx-19 gel-sx-black"}, {"open": "%18%R%", "close": "%##", "className": "gel-sx-chip gel-sx-18 gel-sx-red"}, {"open": "%18%O%", "close": "%##", "className": "gel-sx-chip gel-sx-18 gel-sx-orange"}, {"open": "%18%GL%", "close": "%##", "className": "gel-sx-chip gel-sx-18 gel-sx-gold"}, {"open": "%18%Y%", "close": "%##", "className": "gel-sx-chip gel-sx-18 gel-sx-yellow"}, {"open": "%18%L%", "close": "%##", "className": "gel-sx-chip gel-sx-18 gel-sx-lime"}, {"open": "%18%G%", "close": "%##", "className": "gel-sx-chip gel-sx-18 gel-sx-green"}, {"open": "%18%TU%", "close": "%##", "className": "gel-sx-chip gel-sx-18 gel-sx-turquoise"}, {"open": "%18%T%", "close": "%##", "className": "gel-sx-chip gel-sx-18 gel-sx-teal"}, {"open": "%18%C%", "close": "%##", "className": "gel-sx-chip gel-sx-18 gel-sx-cyan"}, {"open": "%18%B%", "close": "%##", "className": "gel-sx-chip gel-sx-18 gel-sx-blue"}, {"open": "%18%PR%", "close": "%##", "className": "gel-sx-chip gel-sx-18 gel-sx-purple"}, {"open": "%18%PK%", "close": "%##", "className": "gel-sx-chip gel-sx-18 gel-sx-pink"}, {"open": "%18%W%", "close": "%##", "className": "gel-sx-chip gel-sx-18 gel-sx-white"}, {"open": "%18%FG%", "close": "%##", "className": "gel-sx-chip gel-sx-18 gel-sx-fog"}, {"open": "%18%SL%", "close": "%##", "className": "gel-sx-chip gel-sx-18 gel-sx-slate"}, {"open": "%18%BK%", "close": "%##", "className": "gel-sx-chip gel-sx-18 gel-sx-black"}, {"open": "%17%R%", "close": "%##", "className": "gel-sx-chip gel-sx-17 gel-sx-red"}, {"open": "%17%O%", "close": "%##", "className": "gel-sx-chip gel-sx-17 gel-sx-orange"}, {"open": "%17%GL%", "close": "%##", "className": "gel-sx-chip gel-sx-17 gel-sx-gold"}, {"open": "%17%Y%", "close": "%##", "className": "gel-sx-chip gel-sx-17 gel-sx-yellow"}, {"open": "%17%L%", "close": "%##", "className": "gel-sx-chip gel-sx-17 gel-sx-lime"}, {"open": "%17%G%", "close": "%##", "className": "gel-sx-chip gel-sx-17 gel-sx-green"}, {"open": "%17%TU%", "close": "%##", "className": "gel-sx-chip gel-sx-17 gel-sx-turquoise"}, {"open": "%17%T%", "close": "%##", "className": "gel-sx-chip gel-sx-17 gel-sx-teal"}, {"open": "%17%C%", "close": "%##", "className": "gel-sx-chip gel-sx-17 gel-sx-cyan"}, {"open": "%17%B%", "close": "%##", "className": "gel-sx-chip gel-sx-17 gel-sx-blue"}, {"open": "%17%PR%", "close": "%##", "className": "gel-sx-chip gel-sx-17 gel-sx-purple"}, {"open": "%17%PK%", "close": "%##", "className": "gel-sx-chip gel-sx-17 gel-sx-pink"}, {"open": "%17%W%", "close": "%##", "className": "gel-sx-chip gel-sx-17 gel-sx-white"}, {"open": "%17%FG%", "close": "%##", "className": "gel-sx-chip gel-sx-17 gel-sx-fog"}, {"open": "%17%SL%", "close": "%##", "className": "gel-sx-chip gel-sx-17 gel-sx-slate"}, {"open": "%17%BK%", "close": "%##", "className": "gel-sx-chip gel-sx-17 gel-sx-black"}, {"open": "%16%R%", "close": "%##", "className": "gel-sx-chip gel-sx-16 gel-sx-red"}, {"open": "%16%O%", "close": "%##", "className": "gel-sx-chip gel-sx-16 gel-sx-orange"}, {"open": "%16%GL%", "close": "%##", "className": "gel-sx-chip gel-sx-16 gel-sx-gold"}, {"open": "%16%Y%", "close": "%##", "className": "gel-sx-chip gel-sx-16 gel-sx-yellow"}, {"open": "%16%L%", "close": "%##", "className": "gel-sx-chip gel-sx-16 gel-sx-lime"}, {"open": "%16%G%", "close": "%##", "className": "gel-sx-chip gel-sx-16 gel-sx-green"}, {"open": "%16%TU%", "close": "%##", "className": "gel-sx-chip gel-sx-16 gel-sx-turquoise"}, {"open": "%16%T%", "close": "%##", "className": "gel-sx-chip gel-sx-16 gel-sx-teal"}, {"open": "%16%C%", "close": "%##", "className": "gel-sx-chip gel-sx-16 gel-sx-cyan"}, {"open": "%16%B%", "close": "%##", "className": "gel-sx-chip gel-sx-16 gel-sx-blue"}, {"open": "%16%PR%", "close": "%##", "className": "gel-sx-chip gel-sx-16 gel-sx-purple"}, {"open": "%16%PK%", "close": "%##", "className": "gel-sx-chip gel-sx-16 gel-sx-pink"}, {"open": "%16%W%", "close": "%##", "className": "gel-sx-chip gel-sx-16 gel-sx-white"}, {"open": "%16%FG%", "close": "%##", "className": "gel-sx-chip gel-sx-16 gel-sx-fog"}, {"open": "%16%SL%", "close": "%##", "className": "gel-sx-chip gel-sx-16 gel-sx-slate"}, {"open": "%16%BK%", "close": "%##", "className": "gel-sx-chip gel-sx-16 gel-sx-black"}, {"open": "%15%R%", "close": "%##", "className": "gel-sx-chip gel-sx-15 gel-sx-red"}, {"open": "%15%O%", "close": "%##", "className": "gel-sx-chip gel-sx-15 gel-sx-orange"}, {"open": "%15%GL%", "close": "%##", "className": "gel-sx-chip gel-sx-15 gel-sx-gold"}, {"open": "%15%Y%", "close": "%##", "className": "gel-sx-chip gel-sx-15 gel-sx-yellow"}, {"open": "%15%L%", "close": "%##", "className": "gel-sx-chip gel-sx-15 gel-sx-lime"}, {"open": "%15%G%", "close": "%##", "className": "gel-sx-chip gel-sx-15 gel-sx-green"}, {"open": "%15%TU%", "close": "%##", "className": "gel-sx-chip gel-sx-15 gel-sx-turquoise"}, {"open": "%15%T%", "close": "%##", "className": "gel-sx-chip gel-sx-15 gel-sx-teal"}, {"open": "%15%C%", "close": "%##", "className": "gel-sx-chip gel-sx-15 gel-sx-cyan"}, {"open": "%15%B%", "close": "%##", "className": "gel-sx-chip gel-sx-15 gel-sx-blue"}, {"open": "%15%PR%", "close": "%##", "className": "gel-sx-chip gel-sx-15 gel-sx-purple"}, {"open": "%15%PK%", "close": "%##", "className": "gel-sx-chip gel-sx-15 gel-sx-pink"}, {"open": "%15%W%", "close": "%##", "className": "gel-sx-chip gel-sx-15 gel-sx-white"}, {"open": "%15%FG%", "close": "%##", "className": "gel-sx-chip gel-sx-15 gel-sx-fog"}, {"open": "%15%SL%", "close": "%##", "className": "gel-sx-chip gel-sx-15 gel-sx-slate"}, {"open": "%15%BK%", "close": "%##", "className": "gel-sx-chip gel-sx-15 gel-sx-black"}, {"open": "%14%R%", "close": "%##", "className": "gel-sx-chip gel-sx-14 gel-sx-red"}, {"open": "%14%O%", "close": "%##", "className": "gel-sx-chip gel-sx-14 gel-sx-orange"}, {"open": "%14%GL%", "close": "%##", "className": "gel-sx-chip gel-sx-14 gel-sx-gold"}, {"open": "%14%Y%", "close": "%##", "className": "gel-sx-chip gel-sx-14 gel-sx-yellow"}, {"open": "%14%L%", "close": "%##", "className": "gel-sx-chip gel-sx-14 gel-sx-lime"}, {"open": "%14%G%", "close": "%##", "className": "gel-sx-chip gel-sx-14 gel-sx-green"}, {"open": "%14%TU%", "close": "%##", "className": "gel-sx-chip gel-sx-14 gel-sx-turquoise"}, {"open": "%14%T%", "close": "%##", "className": "gel-sx-chip gel-sx-14 gel-sx-teal"}, {"open": "%14%C%", "close": "%##", "className": "gel-sx-chip gel-sx-14 gel-sx-cyan"}, {"open": "%14%B%", "close": "%##", "className": "gel-sx-chip gel-sx-14 gel-sx-blue"}, {"open": "%14%PR%", "close": "%##", "className": "gel-sx-chip gel-sx-14 gel-sx-purple"}, {"open": "%14%PK%", "close": "%##", "className": "gel-sx-chip gel-sx-14 gel-sx-pink"}, {"open": "%14%W%", "close": "%##", "className": "gel-sx-chip gel-sx-14 gel-sx-white"}, {"open": "%14%FG%", "close": "%##", "className": "gel-sx-chip gel-sx-14 gel-sx-fog"}, {"open": "%14%SL%", "close": "%##", "className": "gel-sx-chip gel-sx-14 gel-sx-slate"}, {"open": "%14%BK%", "close": "%##", "className": "gel-sx-chip gel-sx-14 gel-sx-black"}, {"open": "%13%R%", "close": "%##", "className": "gel-sx-chip gel-sx-13 gel-sx-red"}, {"open": "%13%O%", "close": "%##", "className": "gel-sx-chip gel-sx-13 gel-sx-orange"}, {"open": "%13%GL%", "close": "%##", "className": "gel-sx-chip gel-sx-13 gel-sx-gold"}, {"open": "%13%Y%", "close": "%##", "className": "gel-sx-chip gel-sx-13 gel-sx-yellow"}, {"open": "%13%L%", "close": "%##", "className": "gel-sx-chip gel-sx-13 gel-sx-lime"}, {"open": "%13%G%", "close": "%##", "className": "gel-sx-chip gel-sx-13 gel-sx-green"}, {"open": "%13%TU%", "close": "%##", "className": "gel-sx-chip gel-sx-13 gel-sx-turquoise"}, {"open": "%13%T%", "close": "%##", "className": "gel-sx-chip gel-sx-13 gel-sx-teal"}, {"open": "%13%C%", "close": "%##", "className": "gel-sx-chip gel-sx-13 gel-sx-cyan"}, {"open": "%13%B%", "close": "%##", "className": "gel-sx-chip gel-sx-13 gel-sx-blue"}, {"open": "%13%PR%", "close": "%##", "className": "gel-sx-chip gel-sx-13 gel-sx-purple"}, {"open": "%13%PK%", "close": "%##", "className": "gel-sx-chip gel-sx-13 gel-sx-pink"}, {"open": "%13%W%", "close": "%##", "className": "gel-sx-chip gel-sx-13 gel-sx-white"}, {"open": "%13%FG%", "close": "%##", "className": "gel-sx-chip gel-sx-13 gel-sx-fog"}, {"open": "%13%SL%", "close": "%##", "className": "gel-sx-chip gel-sx-13 gel-sx-slate"}, {"open": "%13%BK%", "close": "%##", "className": "gel-sx-chip gel-sx-13 gel-sx-black"}, {"open": "%12%R%", "close": "%##", "className": "gel-sx-chip gel-sx-12 gel-sx-red"}, {"open": "%12%O%", "close": "%##", "className": "gel-sx-chip gel-sx-12 gel-sx-orange"}, {"open": "%12%GL%", "close": "%##", "className": "gel-sx-chip gel-sx-12 gel-sx-gold"}, {"open": "%12%Y%", "close": "%##", "className": "gel-sx-chip gel-sx-12 gel-sx-yellow"}, {"open": "%12%L%", "close": "%##", "className": "gel-sx-chip gel-sx-12 gel-sx-lime"}, {"open": "%12%G%", "close": "%##", "className": "gel-sx-chip gel-sx-12 gel-sx-green"}, {"open": "%12%TU%", "close": "%##", "className": "gel-sx-chip gel-sx-12 gel-sx-turquoise"}, {"open": "%12%T%", "close": "%##", "className": "gel-sx-chip gel-sx-12 gel-sx-teal"}, {"open": "%12%C%", "close": "%##", "className": "gel-sx-chip gel-sx-12 gel-sx-cyan"}, {"open": "%12%B%", "close": "%##", "className": "gel-sx-chip gel-sx-12 gel-sx-blue"}, {"open": "%12%PR%", "close": "%##", "className": "gel-sx-chip gel-sx-12 gel-sx-purple"}, {"open": "%12%PK%", "close": "%##", "className": "gel-sx-chip gel-sx-12 gel-sx-pink"}, {"open": "%12%W%", "close": "%##", "className": "gel-sx-chip gel-sx-12 gel-sx-white"}, {"open": "%12%FG%", "close": "%##", "className": "gel-sx-chip gel-sx-12 gel-sx-fog"}, {"open": "%12%SL%", "close": "%##", "className": "gel-sx-chip gel-sx-12 gel-sx-slate"}, {"open": "%12%BK%", "close": "%##", "className": "gel-sx-chip gel-sx-12 gel-sx-black"}, {"open": "%11%R%", "close": "%##", "className": "gel-sx-chip gel-sx-11 gel-sx-red"}, {"open": "%11%O%", "close": "%##", "className": "gel-sx-chip gel-sx-11 gel-sx-orange"}, {"open": "%11%GL%", "close": "%##", "className": "gel-sx-chip gel-sx-11 gel-sx-gold"}, {"open": "%11%Y%", "close": "%##", "className": "gel-sx-chip gel-sx-11 gel-sx-yellow"}, {"open": "%11%L%", "close": "%##", "className": "gel-sx-chip gel-sx-11 gel-sx-lime"}, {"open": "%11%G%", "close": "%##", "className": "gel-sx-chip gel-sx-11 gel-sx-green"}, {"open": "%11%TU%", "close": "%##", "className": "gel-sx-chip gel-sx-11 gel-sx-turquoise"}, {"open": "%11%T%", "close": "%##", "className": "gel-sx-chip gel-sx-11 gel-sx-teal"}, {"open": "%11%C%", "close": "%##", "className": "gel-sx-chip gel-sx-11 gel-sx-cyan"}, {"open": "%11%B%", "close": "%##", "className": "gel-sx-chip gel-sx-11 gel-sx-blue"}, {"open": "%11%PR%", "close": "%##", "className": "gel-sx-chip gel-sx-11 gel-sx-purple"}, {"open": "%11%PK%", "close": "%##", "className": "gel-sx-chip gel-sx-11 gel-sx-pink"}, {"open": "%11%W%", "close": "%##", "className": "gel-sx-chip gel-sx-11 gel-sx-white"}, {"open": "%11%FG%", "close": "%##", "className": "gel-sx-chip gel-sx-11 gel-sx-fog"}, {"open": "%11%SL%", "close": "%##", "className": "gel-sx-chip gel-sx-11 gel-sx-slate"}, {"open": "%11%BK%", "close": "%##", "className": "gel-sx-chip gel-sx-11 gel-sx-black"}, {"open": "++R+", "close": "++", "className": "gel-aero-chip gel-aero-red"}, {"open": "++O+", "close": "++", "className": "gel-aero-chip gel-aero-orange"}, {"open": "++GL+", "close": "++", "className": "gel-aero-chip gel-aero-gold"}, {"open": "++Y+", "close": "++", "className": "gel-aero-chip gel-aero-yellow"}, {"open": "++L+", "close": "++", "className": "gel-aero-chip gel-aero-lime"}, {"open": "++G+", "close": "++", "className": "gel-aero-chip gel-aero-green"}, {"open": "++TU+", "close": "++", "className": "gel-aero-chip gel-aero-turquoise"}, {"open": "++T+", "close": "++", "className": "gel-aero-chip gel-aero-teal"}, {"open": "++C+", "close": "++", "className": "gel-aero-chip gel-aero-cyan"}, {"open": "++B+", "close": "++", "className": "gel-aero-chip gel-aero-blue"}, {"open": "++PR+", "close": "++", "className": "gel-aero-chip gel-aero-purple"}, {"open": "++PK+", "close": "++", "className": "gel-aero-chip gel-aero-pink"}, {"open": "++SL+", "close": "++", "className": "gel-aero-chip gel-aero-slate"}, {"open": "++W+", "close": "++", "className": "gel-aero-chip gel-aero-white"}, {"open": "++FG+", "close": "++", "className": "gel-aero-chip gel-aero-fog"}, {"open": "++BK+", "close": "++", "className": "gel-aero-chip gel-aero-black"}, {"open": "++R:", "close": "++", "className": "gel-aeroring-chip gel-aero-red"}, {"open": "++O:", "close": "++", "className": "gel-aeroring-chip gel-aero-orange"}, {"open": "++GL:", "close": "++", "className": "gel-aeroring-chip gel-aero-gold"}, {"open": "++Y:", "close": "++", "className": "gel-aeroring-chip gel-aero-yellow"}, {"open": "++L:", "close": "++", "className": "gel-aeroring-chip gel-aero-lime"}, {"open": "++G:", "close": "++", "className": "gel-aeroring-chip gel-aero-green"}, {"open": "++TU:", "close": "++", "className": "gel-aeroring-chip gel-aero-turquoise"}, {"open": "++T:", "close": "++", "className": "gel-aeroring-chip gel-aero-teal"}, {"open": "++C:", "close": "++", "className": "gel-aeroring-chip gel-aero-cyan"}, {"open": "++B:", "close": "++", "className": "gel-aeroring-chip gel-aero-blue"}, {"open": "++PR:", "close": "++", "className": "gel-aeroring-chip gel-aero-purple"}, {"open": "++PK:", "close": "++", "className": "gel-aeroring-chip gel-aero-pink"}, {"open": "++SL:", "close": "++", "className": "gel-aeroring-chip gel-aero-slate"}, {"open": "++W:", "close": "++", "className": "gel-aeroring-chip gel-aero-white"}, {"open": "++FG:", "close": "++", "className": "gel-aeroring-chip gel-aero-fog"}, {"open": "++BK:", "close": "++", "className": "gel-aeroring-chip gel-aero-black"}, {"open": "++R!", "close": "++", "className": "gel-aerobubble-chip gel-aero-red"}, {"open": "++O!", "close": "++", "className": "gel-aerobubble-chip gel-aero-orange"}, {"open": "++GL!", "close": "++", "className": "gel-aerobubble-chip gel-aero-gold"}, {"open": "++Y!", "close": "++", "className": "gel-aerobubble-chip gel-aero-yellow"}, {"open": "++L!", "close": "++", "className": "gel-aerobubble-chip gel-aero-lime"}, {"open": "++G!", "close": "++", "className": "gel-aerobubble-chip gel-aero-green"}, {"open": "++TU!", "close": "++", "className": "gel-aerobubble-chip gel-aero-turquoise"}, {"open": "++T!", "close": "++", "className": "gel-aerobubble-chip gel-aero-teal"}, {"open": "++C!", "close": "++", "className": "gel-aerobubble-chip gel-aero-cyan"}, {"open": "++B!", "close": "++", "className": "gel-aerobubble-chip gel-aero-blue"}, {"open": "++PR!", "close": "++", "className": "gel-aerobubble-chip gel-aero-purple"}, {"open": "++PK!", "close": "++", "className": "gel-aerobubble-chip gel-aero-pink"}, {"open": "++SL!", "close": "++", "className": "gel-aerobubble-chip gel-aero-slate"}, {"open": "++W!", "close": "++", "className": "gel-aerobubble-chip gel-aero-white"}, {"open": "++FG!", "close": "++", "className": "gel-aerobubble-chip gel-aero-fog"}, {"open": "++BK!", "close": "++", "className": "gel-aerobubble-chip gel-aero-black"}, {"open": "++R=", "close": "++", "className": "gel-aeroglass-chip gel-aero-red"}, {"open": "++O=", "close": "++", "className": "gel-aeroglass-chip gel-aero-orange"}, {"open": "++GL=", "close": "++", "className": "gel-aeroglass-chip gel-aero-gold"}, {"open": "++Y=", "close": "++", "className": "gel-aeroglass-chip gel-aero-yellow"}, {"open": "++L=", "close": "++", "className": "gel-aeroglass-chip gel-aero-lime"}, {"open": "++G=", "close": "++", "className": "gel-aeroglass-chip gel-aero-green"}, {"open": "++TU=", "close": "++", "className": "gel-aeroglass-chip gel-aero-turquoise"}, {"open": "++T=", "close": "++", "className": "gel-aeroglass-chip gel-aero-teal"}, {"open": "++C=", "close": "++", "className": "gel-aeroglass-chip gel-aero-cyan"}, {"open": "++B=", "close": "++", "className": "gel-aeroglass-chip gel-aero-blue"}, {"open": "++PR=", "close": "++", "className": "gel-aeroglass-chip gel-aero-purple"}, {"open": "++PK=", "close": "++", "className": "gel-aeroglass-chip gel-aero-pink"}, {"open": "++SL=", "close": "++", "className": "gel-aeroglass-chip gel-aero-slate"}, {"open": "++W=", "close": "++", "className": "gel-aeroglass-chip gel-aero-white"}, {"open": "++FG=", "close": "++", "className": "gel-aeroglass-chip gel-aero-fog"}, {"open": "++BK=", "close": "++", "className": "gel-aeroglass-chip gel-aero-black"}, {"open": "++R*", "close": "++", "className": "gel-aeroorb-chip gel-aero-red"}, {"open": "++O*", "close": "++", "className": "gel-aeroorb-chip gel-aero-orange"}, {"open": "++GL*", "close": "++", "className": "gel-aeroorb-chip gel-aero-gold"}, {"open": "++Y*", "close": "++", "className": "gel-aeroorb-chip gel-aero-yellow"}, {"open": "++L*", "close": "++", "className": "gel-aeroorb-chip gel-aero-lime"}, {"open": "++G*", "close": "++", "className": "gel-aeroorb-chip gel-aero-green"}, {"open": "++TU*", "close": "++", "className": "gel-aeroorb-chip gel-aero-turquoise"}, {"open": "++T*", "close": "++", "className": "gel-aeroorb-chip gel-aero-teal"}, {"open": "++C*", "close": "++", "className": "gel-aeroorb-chip gel-aero-cyan"}, {"open": "++B*", "close": "++", "className": "gel-aeroorb-chip gel-aero-blue"}, {"open": "++PR*", "close": "++", "className": "gel-aeroorb-chip gel-aero-purple"}, {"open": "++PK*", "close": "++", "className": "gel-aeroorb-chip gel-aero-pink"}, {"open": "++SL*", "close": "++", "className": "gel-aeroorb-chip gel-aero-slate"}, {"open": "++W*", "close": "++", "className": "gel-aeroorb-chip gel-aero-white"}, {"open": "++FG*", "close": "++", "className": "gel-aeroorb-chip gel-aero-fog"}, {"open": "++BK*", "close": "++", "className": "gel-aeroorb-chip gel-aero-black"}, {"open": "++R^", "close": "++", "className": "gel-aeroglow-chip gel-aero-red"}, {"open": "++O^", "close": "++", "className": "gel-aeroglow-chip gel-aero-orange"}, {"open": "++GL^", "close": "++", "className": "gel-aeroglow-chip gel-aero-gold"}, {"open": "++Y^", "close": "++", "className": "gel-aeroglow-chip gel-aero-yellow"}, {"open": "++L^", "close": "++", "className": "gel-aeroglow-chip gel-aero-lime"}, {"open": "++G^", "close": "++", "className": "gel-aeroglow-chip gel-aero-green"}, {"open": "++TU^", "close": "++", "className": "gel-aeroglow-chip gel-aero-turquoise"}, {"open": "++T^", "close": "++", "className": "gel-aeroglow-chip gel-aero-teal"}, {"open": "++C^", "close": "++", "className": "gel-aeroglow-chip gel-aero-cyan"}, {"open": "++B^", "close": "++", "className": "gel-aeroglow-chip gel-aero-blue"}, {"open": "++PR^", "close": "++", "className": "gel-aeroglow-chip gel-aero-purple"}, {"open": "++PK^", "close": "++", "className": "gel-aeroglow-chip gel-aero-pink"}, {"open": "++SL^", "close": "++", "className": "gel-aeroglow-chip gel-aero-slate"}, {"open": "++W^", "close": "++", "className": "gel-aeroglow-chip gel-aero-white"}, {"open": "++FG^", "close": "++", "className": "gel-aeroglow-chip gel-aero-fog"}, {"open": "++BK^", "close": "++", "className": "gel-aeroglow-chip gel-aero-black"}, {"open": ";;R;", "close": ";;", "className": "gel-logo-chip gel-logo-red"}, {"open": ";;O;", "close": ";;", "className": "gel-logo-chip gel-logo-orange"}, {"open": ";;GL;", "close": ";;", "className": "gel-logo-chip gel-logo-gold"}, {"open": ";;Y;", "close": ";;", "className": "gel-logo-chip gel-logo-yellow"}, {"open": ";;L;", "close": ";;", "className": "gel-logo-chip gel-logo-lime"}, {"open": ";;G;", "close": ";;", "className": "gel-logo-chip gel-logo-green"}, {"open": ";;TU;", "close": ";;", "className": "gel-logo-chip gel-logo-turquoise"}, {"open": ";;T;", "close": ";;", "className": "gel-logo-chip gel-logo-teal"}, {"open": ";;C;", "close": ";;", "className": "gel-logo-chip gel-logo-cyan"}, {"open": ";;B;", "close": ";;", "className": "gel-logo-chip gel-logo-blue"}, {"open": ";;PR;", "close": ";;", "className": "gel-logo-chip gel-logo-purple"}, {"open": ";;PK;", "close": ";;", "className": "gel-logo-chip gel-logo-pink"}, {"open": ";;SL;", "close": ";;", "className": "gel-logo-chip gel-logo-slate"}, {"open": ";;W;", "close": ";;", "className": "gel-logo-chip gel-logo-white"}, {"open": ";;FG;", "close": ";;", "className": "gel-logo-chip gel-logo-fog"}, {"open": ";;BK;", "close": ";;", "className": "gel-logo-chip gel-logo-black"}, {"open": ";;R:", "close": ";;", "className": "gel-logoglass-chip gel-logo-red"}, {"open": ";;O:", "close": ";;", "className": "gel-logoglass-chip gel-logo-orange"}, {"open": ";;GL:", "close": ";;", "className": "gel-logoglass-chip gel-logo-gold"}, {"open": ";;Y:", "close": ";;", "className": "gel-logoglass-chip gel-logo-yellow"}, {"open": ";;L:", "close": ";;", "className": "gel-logoglass-chip gel-logo-lime"}, {"open": ";;G:", "close": ";;", "className": "gel-logoglass-chip gel-logo-green"}, {"open": ";;TU:", "close": ";;", "className": "gel-logoglass-chip gel-logo-turquoise"}, {"open": ";;T:", "close": ";;", "className": "gel-logoglass-chip gel-logo-teal"}, {"open": ";;C:", "close": ";;", "className": "gel-logoglass-chip gel-logo-cyan"}, {"open": ";;B:", "close": ";;", "className": "gel-logoglass-chip gel-logo-blue"}, {"open": ";;PR:", "close": ";;", "className": "gel-logoglass-chip gel-logo-purple"}, {"open": ";;PK:", "close": ";;", "className": "gel-logoglass-chip gel-logo-pink"}, {"open": ";;SL:", "close": ";;", "className": "gel-logoglass-chip gel-logo-slate"}, {"open": ";;W:", "close": ";;", "className": "gel-logoglass-chip gel-logo-white"}, {"open": ";;FG:", "close": ";;", "className": "gel-logoglass-chip gel-logo-fog"}, {"open": ";;BK:", "close": ";;", "className": "gel-logoglass-chip gel-logo-black"}, {"open": ";;R~", "close": ";;", "className": "gel-logoribbon-chip gel-logo-red"}, {"open": ";;O~", "close": ";;", "className": "gel-logoribbon-chip gel-logo-orange"}, {"open": ";;GL~", "close": ";;", "className": "gel-logoribbon-chip gel-logo-gold"}, {"open": ";;Y~", "close": ";;", "className": "gel-logoribbon-chip gel-logo-yellow"}, {"open": ";;L~", "close": ";;", "className": "gel-logoribbon-chip gel-logo-lime"}, {"open": ";;G~", "close": ";;", "className": "gel-logoribbon-chip gel-logo-green"}, {"open": ";;TU~", "close": ";;", "className": "gel-logoribbon-chip gel-logo-turquoise"}, {"open": ";;T~", "close": ";;", "className": "gel-logoribbon-chip gel-logo-teal"}, {"open": ";;C~", "close": ";;", "className": "gel-logoribbon-chip gel-logo-cyan"}, {"open": ";;B~", "close": ";;", "className": "gel-logoribbon-chip gel-logo-blue"}, {"open": ";;PR~", "close": ";;", "className": "gel-logoribbon-chip gel-logo-purple"}, {"open": ";;PK~", "close": ";;", "className": "gel-logoribbon-chip gel-logo-pink"}, {"open": ";;SL~", "close": ";;", "className": "gel-logoribbon-chip gel-logo-slate"}, {"open": ";;W~", "close": ";;", "className": "gel-logoribbon-chip gel-logo-white"}, {"open": ";;FG~", "close": ";;", "className": "gel-logoribbon-chip gel-logo-fog"}, {"open": ";;BK~", "close": ";;", "className": "gel-logoribbon-chip gel-logo-black"}, {"open": "^^R^", "close": "^^", "className": "gel-speech-chip gel-speech-red"}, {"open": "^^O^", "close": "^^", "className": "gel-speech-chip gel-speech-orange"}, {"open": "^^GL^", "close": "^^", "className": "gel-speech-chip gel-speech-gold"}, {"open": "^^Y^", "close": "^^", "className": "gel-speech-chip gel-speech-yellow"}, {"open": "^^L^", "close": "^^", "className": "gel-speech-chip gel-speech-lime"}, {"open": "^^G^", "close": "^^", "className": "gel-speech-chip gel-speech-green"}, {"open": "^^TU^", "close": "^^", "className": "gel-speech-chip gel-speech-turquoise"}, {"open": "^^T^", "close": "^^", "className": "gel-speech-chip gel-speech-teal"}, {"open": "^^C^", "close": "^^", "className": "gel-speech-chip gel-speech-cyan"}, {"open": "^^B^", "close": "^^", "className": "gel-speech-chip gel-speech-blue"}, {"open": "^^PR^", "close": "^^", "className": "gel-speech-chip gel-speech-purple"}, {"open": "^^PK^", "close": "^^", "className": "gel-speech-chip gel-speech-pink"}, {"open": "^^W^", "close": "^^", "className": "gel-speech-chip gel-speech-white"}, {"open": "^^FG^", "close": "^^", "className": "gel-speech-chip gel-speech-fog"}, {"open": "^^SL^", "close": "^^", "className": "gel-speech-chip gel-speech-slate"}, {"open": "^^BK^", "close": "^^", "className": "gel-speech-chip gel-speech-black"}, {"open": "=+Y+=", "close": "=+Y+=", "className": "gel-beacon-chip gel-beacon-y"}, {"open": "=+R+=", "close": "=+R+=", "className": "gel-beacon-chip gel-beacon-r"}, {"open": "=+G+=", "close": "=+G+=", "className": "gel-beacon-chip gel-beacon-g"}, {"open": "=+C+=", "close": "=+C+=", "className": "gel-beacon-chip gel-beacon-c"}, {"open": "=+B+=", "close": "=+B+=", "className": "gel-beacon-chip gel-beacon-b"}, {"open": "=+V+=", "close": "=+V+=", "className": "gel-beacon-chip gel-beacon-v"}, {"open": "=+P+=", "close": "=+P+=", "className": "gel-beacon-chip gel-beacon-p"}, {"open": "=+O+=", "close": "=+O+=", "className": "gel-beacon-chip gel-beacon-o"}, {"open": "=+MG+=", "close": "=+MG+=", "className": "gel-beacon-chip gel-beacon-mg"}, {"open": "=+LM+=", "close": "=+LM+=", "className": "gel-beacon-chip gel-beacon-lm"}, {"open": "=+AQ+=", "close": "=+AQ+=", "className": "gel-beacon-chip gel-beacon-aq"}, {"open": "=+SL+=", "close": "=+SL+=", "className": "gel-beacon-chip gel-beacon-sl"}, {"open": "!!R!", "close": "!!", "className": "gel-ticket-chip gel-ticket-red"}, {"open": "!!O!", "close": "!!", "className": "gel-ticket-chip gel-ticket-orange"}, {"open": "!!GL!", "close": "!!", "className": "gel-ticket-chip gel-ticket-gold"}, {"open": "!!Y!", "close": "!!", "className": "gel-ticket-chip gel-ticket-yellow"}, {"open": "!!L!", "close": "!!", "className": "gel-ticket-chip gel-ticket-lime"}, {"open": "!!G!", "close": "!!", "className": "gel-ticket-chip gel-ticket-green"}, {"open": "!!TU!", "close": "!!", "className": "gel-ticket-chip gel-ticket-turquoise"}, {"open": "!!T!", "close": "!!", "className": "gel-ticket-chip gel-ticket-teal"}, {"open": "!!C!", "close": "!!", "className": "gel-ticket-chip gel-ticket-cyan"}, {"open": "!!B!", "close": "!!", "className": "gel-ticket-chip gel-ticket-blue"}, {"open": "!!PR!", "close": "!!", "className": "gel-ticket-chip gel-ticket-purple"}, {"open": "!!PK!", "close": "!!", "className": "gel-ticket-chip gel-ticket-pink"}, {"open": "!!W!", "close": "!!", "className": "gel-ticket-chip gel-ticket-white"}, {"open": "!!FG!", "close": "!!", "className": "gel-ticket-chip gel-ticket-fog"}, {"open": "!!SL!", "close": "!!", "className": "gel-ticket-chip gel-ticket-slate"}, {"open": "!!BK!", "close": "!!", "className": "gel-ticket-chip gel-ticket-black"}, {"open": "??R?", "close": "??", "className": "gel-arrow-chip gel-arrow-red"}, {"open": "??O?", "close": "??", "className": "gel-arrow-chip gel-arrow-orange"}, {"open": "??GL?", "close": "??", "className": "gel-arrow-chip gel-arrow-gold"}, {"open": "??Y?", "close": "??", "className": "gel-arrow-chip gel-arrow-yellow"}, {"open": "??L?", "close": "??", "className": "gel-arrow-chip gel-arrow-lime"}, {"open": "??G?", "close": "??", "className": "gel-arrow-chip gel-arrow-green"}, {"open": "??TU?", "close": "??", "className": "gel-arrow-chip gel-arrow-turquoise"}, {"open": "??T?", "close": "??", "className": "gel-arrow-chip gel-arrow-teal"}, {"open": "??C?", "close": "??", "className": "gel-arrow-chip gel-arrow-cyan"}, {"open": "??B?", "close": "??", "className": "gel-arrow-chip gel-arrow-blue"}, {"open": "??PR?", "close": "??", "className": "gel-arrow-chip gel-arrow-purple"}, {"open": "??PK?", "close": "??", "className": "gel-arrow-chip gel-arrow-pink"}, {"open": "??W?", "close": "??", "className": "gel-arrow-chip gel-arrow-white"}, {"open": "??FG?", "close": "??", "className": "gel-arrow-chip gel-arrow-fog"}, {"open": "??SL?", "close": "??", "className": "gel-arrow-chip gel-arrow-slate"}, {"open": "??BK?", "close": "??", "className": "gel-arrow-chip gel-arrow-black"}, {"open": ",,R,", "close": ",,", "className": "gel-dogear-chip gel-dogear-red"}, {"open": ",,O,", "close": ",,", "className": "gel-dogear-chip gel-dogear-orange"}, {"open": ",,GL,", "close": ",,", "className": "gel-dogear-chip gel-dogear-gold"}, {"open": ",,Y,", "close": ",,", "className": "gel-dogear-chip gel-dogear-yellow"}, {"open": ",,L,", "close": ",,", "className": "gel-dogear-chip gel-dogear-lime"}, {"open": ",,G,", "close": ",,", "className": "gel-dogear-chip gel-dogear-green"}, {"open": ",,TU,", "close": ",,", "className": "gel-dogear-chip gel-dogear-turquoise"}, {"open": ",,T,", "close": ",,", "className": "gel-dogear-chip gel-dogear-teal"}, {"open": ",,C,", "close": ",,", "className": "gel-dogear-chip gel-dogear-cyan"}, {"open": ",,B,", "close": ",,", "className": "gel-dogear-chip gel-dogear-blue"}, {"open": ",,PR,", "close": ",,", "className": "gel-dogear-chip gel-dogear-purple"}, {"open": ",,PK,", "close": ",,", "className": "gel-dogear-chip gel-dogear-pink"}, {"open": ",,W,", "close": ",,", "className": "gel-dogear-chip gel-dogear-white"}, {"open": ",,FG,", "close": ",,", "className": "gel-dogear-chip gel-dogear-fog"}, {"open": ",,SL,", "close": ",,", "className": "gel-dogear-chip gel-dogear-slate"}, {"open": ",,BK,", "close": ",,", "className": "gel-dogear-chip gel-dogear-black"}, {"open": "__R_", "close": "__", "className": "gel-keycap-chip gel-keycap-red"}, {"open": "__O_", "close": "__", "className": "gel-keycap-chip gel-keycap-orange"}, {"open": "__GL_", "close": "__", "className": "gel-keycap-chip gel-keycap-gold"}, {"open": "__Y_", "close": "__", "className": "gel-keycap-chip gel-keycap-yellow"}, {"open": "__L_", "close": "__", "className": "gel-keycap-chip gel-keycap-lime"}, {"open": "__G_", "close": "__", "className": "gel-keycap-chip gel-keycap-green"}, {"open": "__TU_", "close": "__", "className": "gel-keycap-chip gel-keycap-turquoise"}, {"open": "__T_", "close": "__", "className": "gel-keycap-chip gel-keycap-teal"}, {"open": "__C_", "close": "__", "className": "gel-keycap-chip gel-keycap-cyan"}, {"open": "__B_", "close": "__", "className": "gel-keycap-chip gel-keycap-blue"}, {"open": "__PR_", "close": "__", "className": "gel-keycap-chip gel-keycap-purple"}, {"open": "__PK_", "close": "__", "className": "gel-keycap-chip gel-keycap-pink"}, {"open": "__W_", "close": "__", "className": "gel-keycap-chip gel-keycap-white"}, {"open": "__FG_", "close": "__", "className": "gel-keycap-chip gel-keycap-fog"}, {"open": "__SL_", "close": "__", "className": "gel-keycap-chip gel-keycap-slate"}, {"open": "__BK_", "close": "__", "className": "gel-keycap-chip gel-keycap-black"}, {"open": "#%R%", "close": "%", "className": "gel-flag-chip gel-flag-red"}, {"open": "#%O%", "close": "%", "className": "gel-flag-chip gel-flag-orange"}, {"open": "#%GL%", "close": "%", "className": "gel-flag-chip gel-flag-gold"}, {"open": "#%Y%", "close": "%", "className": "gel-flag-chip gel-flag-yellow"}, {"open": "#%L%", "close": "%", "className": "gel-flag-chip gel-flag-lime"}, {"open": "#%G%", "close": "%", "className": "gel-flag-chip gel-flag-green"}, {"open": "#%TU%", "close": "%", "className": "gel-flag-chip gel-flag-turquoise"}, {"open": "#%T%", "close": "%", "className": "gel-flag-chip gel-flag-teal"}, {"open": "#%C%", "close": "%", "className": "gel-flag-chip gel-flag-cyan"}, {"open": "#%B%", "close": "%", "className": "gel-flag-chip gel-flag-blue"}, {"open": "#%PR%", "close": "%", "className": "gel-flag-chip gel-flag-purple"}, {"open": "#%PK%", "close": "%", "className": "gel-flag-chip gel-flag-pink"}, {"open": "#%W%", "close": "%", "className": "gel-flag-chip gel-flag-white"}, {"open": "#%FG%", "close": "%", "className": "gel-flag-chip gel-flag-fog"}, {"open": "#%SL%", "close": "%", "className": "gel-flag-chip gel-flag-slate"}, {"open": "#%BK%", "close": "%", "className": "gel-flag-chip gel-flag-black"}, {"open": "%C%", "close": "%", "className": "gel-pill-chip gel-pill-cyan"}, {"open": "%O%", "close": "%", "className": "gel-pill-chip gel-pill-orange"}, {"open": "%G%", "close": "%", "className": "gel-pill-chip gel-pill-green"}, {"open": "%R%", "close": "%", "className": "gel-pill-chip gel-pill-red"}, {"open": "%PR%", "close": "%", "className": "gel-pill-chip gel-pill-purple"}, {"open": "%PK%", "close": "%", "className": "gel-pill-chip gel-pill-pink"}, {"open": "%Y%", "close": "%", "className": "gel-pill-chip gel-pill-yellow"}, {"open": "%B%", "close": "%", "className": "gel-pill-chip gel-pill-blue"}, {"open": "%L%", "close": "%", "className": "gel-pill-chip gel-pill-lime"}, {"open": "%T%", "close": "%", "className": "gel-pill-chip gel-pill-teal"}, {"open": "%GL%", "close": "%", "className": "gel-pill-chip gel-pill-gold"}, {"open": "%SL%", "close": "%", "className": "gel-pill-chip gel-pill-slate"}, {"open": "%W%", "close": "%", "className": "gel-pill-chip gel-pill-white"}, {"open": "%BK%", "close": "%", "className": "gel-pill-chip gel-pill-black"}, {"open": "%FG%", "close": "%", "className": "gel-pill-chip gel-pill-fog"}, {"open": "%TU%", "close": "%", "className": "gel-pill-chip gel-pill-turquoise"}, {"open": "~WD~", "close": "~WD~", "className": "gel-chip-waterdrop"}, {"open": "~SF~", "close": "~SF~", "className": "gel-chip-solarflare"}, {"open": "~AW~", "close": "~AW~", "className": "gel-chip-aurorawave"}, {"open": "~FN~", "close": "~FN~", "className": "applet-foldout-tab", "isFoldout": True}, {"open": "~TS~", "close": "~TS~", "className": "applet-aqua-switch", "isToggle": True}, {"open": "~SM~", "close": "~SM~", "className": "applet-glass-stamp"}, {"open": "~TB~", "close": "~TB~", "className": "applet-state-button state-green", "isStateToggle": True}, {"open": "~VD~", "close": "~VD~", "className": "applet-volume-dial", "isVolumeDial": True}, {"open": "~BC~", "close": "~BC~", "className": "applet-battery-cell", "isBatteryCell": True}, {"open": "~CD~", "close": "~CD~", "className": "applet-calendar-desk", "isCalendarDesk": True}, {"open": "~SR~", "close": "~SR~", "className": "applet-star-rating", "isStarRating": True}, {"open": "~CC~", "close": "~CC~", "className": "applet-counter-badge", "isCounterBadge": True}, {"open": "~LK~", "close": "~LK~", "className": "applet-security-latch", "isSecurityLatch": True}, {"open": "~PR~", "close": "~PR~", "className": "applet-playback-ribbon", "isPlaybackRibbon": True}, {"open": "~CR~", "close": "~CR~", "className": "applet-cpu-gauge", "isCpuGauge": True}, {"open": "~SI~", "close": "~SI~", "className": "applet-stepper-mesh", "isStepperMesh": True}, {"open": "~MP~", "close": "~MP~", "className": "effect-mercury-pearl"}, {"open": "~PG~", "close": "~PG~", "className": "effect-prism-refract"}, {"open": "~CB~", "close": "~CB~", "className": "effect-screen-cavity"}, {"open": "~SR~", "close": "~SR~", "className": "effect-sunlight-ray"}, {"open": "~OA~", "close": "~OA~", "className": "effect-abyssal-plate"}, {"open": "~MM~", "close": "~MM~", "className": "effect-metallic-mesh"}, {"open": "~FE~", "close": "~FE~", "className": "effect-fluid-expand"}, {"open": "~MR~", "close": "~MR~", "className": "effect-metric-cavity"}, {"open": "~PO~", "close": "~PO~", "className": "effect-pearl-orb"}, {"open": "~LF~", "close": "~LF~", "className": "effect-lens-flare"}, {"open": "~DS~", "close": "~DS~", "className": "effect-drop-shadow-window"}, {"open": "~GL~", "close": "~GL~", "className": "effect-glow-tube"}, {"open": "~HB~", "close": "~HB~", "className": "effect-hardware-bevel"}, {"open": "~IS~", "close": "~IS~", "className": "effect-screen-segment"}, {"open": "~GC~", "close": "~GC~", "className": "effect-gel-capsule"}, {"open": "~KO~", "close": "~KO~", "className": "effect-fluid-orbit"}, {"open": "~XG~", "close": "~XG~", "className": "effect-xray-glass"}, {"open": "~ORB~", "close": "~ORB~", "className": "applet-hydro-orb orb-blue", "isHydroOrb": True}, {"open": "~WL~", "close": "~WL~", "className": "effect-waveform-line"}, {"open": "~PM~", "close": "~PM~", "className": "effect-plasma-gel"}, {"open": "~SLS~", "close": "~SLS~", "className": "applet-lock-slider", "isLockSlider": True}, {"open": "~VM~", "close": "~VM~", "className": "applet-gadget-clock", "isGadclock": True}, {"open": "~WB~", "close": "~WB~", "className": "effect-water-bubble"}, {"open": "~GLO~", "close": "~GLO~", "className": "effect-glow-tracer"}, {"open": "~MT~", "close": "~MT~", "className": "applet-metal-trigger", "isMetalTrigger": True}, {"open": "~IC~", "close": "~IC~", "className": "applet-inset-check", "isInsetCheck": True}, {"open": "~ST~", "close": "~ST~", "className": "effect-shimmer-title"}, {"open": "~WD-Y~", "close": "~", "className": "droplet-amber"}, {"open": "~WD-R~", "close": "~", "className": "droplet-crimson"}, {"open": "~WD-PK~", "close": "~", "className": "droplet-fuchsia"}, {"open": "~WD-PR~", "close": "~", "className": "droplet-amethyst"}, {"open": "~WD-O~", "close": "~", "className": "droplet-tangerine"}, {"open": "~WD-SL~", "close": "~", "className": "droplet-slate"}, {"open": "~FUNC~", "close": "~FUNC~", "className": "dev-chip-function"}, {"open": "~VAR~", "close": "~VAR~", "className": "dev-chip-variable"}, {"open": "~HEX~", "close": "~HEX~", "className": "dev-chip-hex", "isHexSwatch": True}, {"open": "~STR~", "close": "~STR~", "className": "dev-chip-string"}, {"open": "~RS~", "close": "~RS~", "className": "av-chip-radar-sweep"}, {"open": "~HD~", "close": "~HD~", "className": "av-chip-heading"}, {"open": "~AL~", "close": "~AL~", "className": "av-chip-altimeter"}, {"open": "~SG~", "close": "~SG~", "className": "av-chip-signal", "isSignalNode": True}, {"open": "~PP-C~", "close": "~", "className": "megachip-plasma plasma-cyan"}, {"open": "~PP-O~", "close": "~", "className": "megachip-plasma plasma-orange"}, {"open": "~PP-R~", "close": "~", "className": "megachip-plasma plasma-crimson"}, {"open": "~PP-L~", "close": "~", "className": "megachip-plasma plasma-lime"}, {"open": "~GB-B~", "close": "~", "className": "megachip-glass-bracket bracket-blue"}, {"open": "~GB-PR~", "close": "~", "className": "megachip-glass-bracket bracket-amethyst"}, {"open": "~GB-PK~", "close": "~", "className": "megachip-glass-bracket bracket-fuchsia"}, {"open": "~GB-Y~", "close": "~", "className": "megachip-glass-bracket bracket-amber"}, {"open": "~CN-SL~", "close": "~", "className": "megachip-circuit-node circuit-slate", "isCircuitNode": True}, {"open": "~CN-T~", "close": "~", "className": "megachip-circuit-node circuit-teal", "isCircuitNode": True}, {"open": "~CN-GL~", "close": "~", "className": "megachip-circuit-node circuit-gold", "isCircuitNode": True}, {"open": "~CN-R~", "close": "~", "className": "megachip-circuit-node circuit-ruby", "isCircuitNode": True}, {"open": "~DR~", "close": "~DR~", "className": "jr-chip-date-plate"}, {"open": "~MD~", "close": "~MD~", "className": "jr-chip-mood"}, {"open": "~VO~", "close": "~VO~", "className": "jr-chip-voice-tag", "isVoiceTag": True}, {"open": "~WX~", "close": "~WX~", "className": "jr-chip-weather"}, {"open": "~WS~", "close": "~WS~", "className": "jr-chip-wax-stamp", "isWaxStamp": True}, {"open": "~B-B~", "close": "~", "className": "aero-glass-badge-chip badge-frame-sky"}, {"open": "~B-G~", "close": "~", "className": "aero-glass-badge-chip badge-frame-emerald"}, {"open": "~B-O~", "close": "~", "className": "aero-glass-badge-chip badge-frame-orange"}, {"open": "~B-R~", "close": "~", "className": "aero-glass-badge-chip badge-frame-crimson"}, {"open": "~B-PR~", "close": "~", "className": "aero-glass-badge-chip badge-frame-amethyst"}, {"open": "~B-Y~", "close": "~", "className": "aero-glass-badge-chip badge-frame-gold"}, {"open": "~TL~", "close": "~TL~", "className": "effect-tinted-lens"}, {"open": "~NO~", "close": "~NO~", "className": "applet-neon-node node-cyan", "isNeonNode": True}, {"open": "~SL~", "close": "~SL~", "className": "effect-audio-stream-loop"}, {"open": "~BG~", "close": "~BG~", "className": "effect-biogel-capsule"}, {"open": "~LS~", "close": "~LS~", "className": "applet-latch-toggle", "isLatchToggle": True}, {"open": "~TIM~", "close": "~TIM~", "className": "applet-gadget-system-clock", "isSystemGadclock": True}, {"open": "~FT~", "close": "~FT~", "className": "jr-folder-tab"}, {"open": "~PT~", "close": "~PT~", "className": "jr-progress-capsule", "isProgCapsule": True}, {"open": "~MC~", "close": "~MC~", "className": "jr-digital-counter"}, {"open": "~RD~", "close": "~RD~", "className": "jr-dot-matrix", "isDotMatrix": True}, {"open": "~LL~", "close": "~ST~", "className": "jr-latch-lock", "isLatchLock": True}, {"open": "~WR~", "close": "~WR~", "className": "effect-neon-ribbon"}, {"open": "~DH-B~", "close": "~", "className": "aero-duplex-input-chassis duplex-chassis-sky", "isMultiDuplex": True}, {"open": "~DH-G~", "close": "~", "className": "aero-duplex-input-chassis duplex-chassis-emerald", "isMultiDuplex": True}, {"open": "~DH-O~", "close": "~", "className": "aero-duplex-input-chassis duplex-chassis-orange", "isMultiDuplex": True}, {"open": "~DH-PR~", "close": "~", "className": "aero-duplex-input-chassis duplex-chassis-amethyst", "isMultiDuplex": True}, {"open": "~SH-B~", "close": "~", "className": "gel-chip-swayed swayed-sky"}, {"open": "~SH-G~", "close": "~", "className": "gel-chip-swayed swayed-emerald"}, {"open": "~SH-O~", "close": "~", "className": "gel-chip-swayed swayed-orange"}, {"open": "~SH-PR~", "close": "~", "className": "gel-chip-swayed swayed-amethyst"}, {"open": "~PH-B~", "close": "~", "className": "gel-chip-pill-variant pill-sky"}, {"open": "~PH-G~", "close": "~", "className": "gel-chip-pill-variant pill-emerald"}, {"open": "~PH-O~", "close": "~", "className": "gel-chip-pill-variant pill-orange"}, {"open": "~PH-PR~", "close": "~", "className": "gel-chip-pill-variant pill-amethyst"}, {"open": "~PC-Y~", "close": "~", "className": "gel-chip-pastel pastel-yellow"}, {"open": "~PC-B~", "close": "~", "className": "gel-chip-pastel pastel-blue"}, {"open": "~PC-G~", "close": "~", "className": "gel-chip-pastel pastel-green"}, {"open": "~PC-PK~", "close": "~", "className": "gel-chip-pastel pastel-pink"}, {"open": "~PC-PR~", "close": "~", "className": "gel-chip-pastel pastel-purple"}, {"open": "~PC-O~", "close": "~", "className": "gel-chip-pastel pastel-orange"}, {"open": "~DR-O~", "close": "~", "className": "gel-chip-droplet-ribbon droplet-ribbon-tangerine"}, {"open": "~DR-Y~", "close": "~", "className": "gel-chip-droplet-ribbon droplet-ribbon-citrus"}, {"open": "~DR-G~", "close": "~", "className": "gel-chip-droplet-ribbon droplet-ribbon-emerald"}, {"open": "~DR-B~", "close": "~", "className": "gel-chip-droplet-ribbon droplet-ribbon-sapphire"}, {"open": "~DR-PR~", "close": "~", "className": "gel-chip-droplet-ribbon droplet-ribbon-amethyst"}, {"open": "~DR-PK~", "close": "~", "className": "gel-chip-droplet-ribbon droplet-ribbon-fuchsia"}, {"open": "~DR-R~", "close": "~", "className": "gel-chip-droplet-ribbon droplet-ribbon-crimson"}, {"open": "~DR-SL~", "close": "~", "className": "gel-chip-droplet-ribbon droplet-ribbon-slate"}, {"open": "~H1~", "close": "~H1~", "className": "header-1"}, {"open": "~H2~", "close": "~H2~", "className": "header-2"}, {"open": "~H3~", "close": "~H3~", "className": "header-3"}, {"open": "~BQ~", "close": "~BQ~", "className": "blockquote-list"}, {"open": "~BUL~", "close": "~BUL~", "className": "bulleted-list"}, {"open": "~MH~", "close": "~MH~", "className": "mega-header"}]
        # inside an unfinished ::block{...} the tags wait: the whole block (tags and all) is made at its closing }
        if regex(r"^\s*::[a-z]+\{[^}]*$", "").test(currentLineText):
            return
        for def_ in definitions:
            let openIdx = currentLineText.indexOf(def_.open)
            if openIdx == -1:
                continue
            # a #R#chip# waits while you type the second #, the _ or the ~ of a gel highlight (#R#text## #_ #~)!
            if def_.close == "#" and (e.key == "#" or e.key == "_" or e.key == "~"):
                continue
            let closeIdx = currentLineText.indexOf(def_.close, openIdx + def_.open.length)
            if closeIdx == -1:
                continue
            # a gel highlight ends at ITS nearest ## / #_ / #~ / #= / #] / #- (no # inside), never at a later highlight's ending!
            if def_.tagName == "mark" and currentLineText.slice(openIdx + def_.open.length, closeIdx).indexOf("#") != -1:
                continue
            if closeIdx == openIdx + def_.open.length:
                continue
            # nothing inside yet (like the ** of **bold**): keep typing!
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
                newNode.innerText = targetText
                playAeroClickSound(850, 0.12)
            else:
                newNode = document.createElement(def_.tagName)
                newNode.innerText = targetText
                playAeroClickSound(500, 0.05)
            # 3. CORRECT MATCH: Insert only the singular newly validated element node
            range.insertNode(newNode)
            # 4. Reconstruct your trailing content stream bounds to anchor your blinking caret
            # (a non-breaking space: a plain one at the end of the line collapses, and the caret slips back inside the chip!)
            # (the words after the caret stay where they were: they used to vanish when you formatted mid-line!)
            # (the key you pressed still counts: Space adds a space, a letter is typed, Enter starts a new paragraph just below)
            const typedText = " " if e.key == " " else (e.key if e.key and e.key.length == 1 else "")
            const trailingText = afterText + typedText + rawNodeTextValue.substring(currentCaretOffset)
            const trailingNode = document.createTextNode(trailingText)
            newNode.parentNode.insertBefore(trailingNode, newNode.nextSibling)
            const newRange = document.createRange()
            newRange.setStart(trailingNode, afterText.length + typedText.length)
            # Positions caret directly right after the element
            newRange.collapse(True)
            selection.removeAllRanges()
            selection.addRange(newRange)
            if e.key == "Enter":
                try:
                    document.execCommand("insertParagraph")
                except Exception as err:
                    pass
            if def_.isFoldout:
                def on_click_6():
                    playAeroClickSound(500, 0.15)
                newNode.addEventListener("click", on_click_6)
            if def_.isToggle:
                newNode.innerHTML = f"<span>{targetText}</span><div class=\"switch-pill\"></div>"
                def on_click_7():
                    playAeroClickSound(650, 0.08)
                    newNode.classList.toggle("turned-on")
                newNode.addEventListener("click", on_click_7)
            if def_.isStateToggle:
                newNode.innerText = targetText
                def on_click_8():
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
                newNode.addEventListener("click", on_click_8)
            if def_.isVolumeDial:
                newNode.innerHTML = f"<span>{targetText}: 0%</span><div class=\"dial-knob\"></div>"
                let level = 0
                def on_click_9():
                    level = (level + 25) % 125
                    # Loop steps: 0% -> 25% -> 50% -> 75% -> 100%
                    newNode.querySelector("span").innerText = f"{targetText}: {level}%"
                    newNode.querySelector(".dial-knob").style.transform = f"rotate({level / 100 * 270}deg)"
                    playAeroClickSound(400 + level * 2, 0.08)
                newNode.addEventListener("click", on_click_9)
            if def_.isBatteryCell:
                newNode.innerHTML = f"<span>{targetText}</span><div class=\"battery-juice-grid\"><div class=\"juice-block\"></div><div class=\"juice-block\"></div><div class=\"juice-block\"></div></div>"
                let capacity = 3
                def on_click_10():
                    capacity = 3 if capacity == 0 else capacity - 1
                    playAeroClickSound(300 + capacity * 100, 0.1)
                    blocks = newNode.querySelectorAll(".juice-block")
                    def each_block(block, idx):
                        if idx < capacity:
                            block.classList.remove("drain")
                        else:
                            block.classList.add("drain")
                    blocks.forEach(each_block)
                newNode.addEventListener("click", on_click_10)
            if def_.isCalendarDesk:
                const now = new Date()
                const months = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"]
                newNode.innerHTML = f"<div class=\"cal-deck-top\">{months[now.getMonth()]}</div><div class=\"cal-deck-body\">{now.getDate()}</div>"
                def on_click_11():
                    playAeroClickSound(700, 0.05)
                newNode.addEventListener("click", on_click_11)
            if def_.isStarRating:
                newNode.innerHTML = f"<span style=\"margin-right:6px;\">{targetText}</span><span class=\"rating-star-node\">★</span><span class=\"rating-star-node\">★</span><span class=\"rating-star-node\">★</span>"
                let rating = 0
                def on_click_12(e):
                    rating = (rating + 1) % 4
                    playAeroClickSound(600 + rating * 50, 0.06)
                    stars = newNode.querySelectorAll(".rating-star-node")
                    def each_star(star, idx):
                        if idx < rating:
                            star.classList.add("star-glow")
                        else:
                            star.classList.remove("star-glow")
                    stars.forEach(each_star)
                newNode.addEventListener("click", on_click_12)
            if def_.isCounterBadge:
                let count = 0
                newNode.innerHTML = f"<span>{targetText}</span><div class=\"badge-count-orb\">{count}</div>"
                def on_click_13():
                    count += 1
                    playAeroClickSound(800, 0.05)
                    newNode.querySelector(".badge-count-orb").innerText = count
                newNode.addEventListener("click", on_click_13)
            if def_.isSecurityLatch:
                newNode.innerHTML = f"<span class=\"latch-icon-frame\">🔒</span> <span>{targetText}: LOCKED</span>"
                let locked = True
                def on_click_14():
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
                newNode.addEventListener("click", on_click_14)
            if def_.isPlaybackRibbon:
                newNode.innerHTML = f"<span>{targetText}</span><div class=\"playback-track-bar\"><div class=\"playback-fill-fluid\"></div></div>"
                let activeInterval = None
                let percent = 0
                def on_click_15():
                    if activeInterval:
                        clearInterval(activeInterval)
                        activeInterval = None
                        playAeroClickSound(400, 0.05)
                        # Pause tone
                    else:
                        playAeroClickSound(600, 0.05)
                        # Play tone
                        def every_2():
                            percent = 0 if percent >= 100 else percent + 2
                            newNode.querySelector(".playback-fill-fluid").style.width = percent + "%"
                        activeInterval = setInterval(every_2, 100)
                newNode.addEventListener("click", on_click_15)
            if def_.isCpuGauge:
                newNode.innerHTML = "<div class=\"gauge-needle-vector\"></div>"
                let angles = [-90, -45, 0, 45, 90]
                let step = 0
                def on_click_16():
                    step = (step + 1) % angles.length
                    playAeroClickSound(500 + step * 80, 0.06)
                    newNode.querySelector(".gauge-needle-vector").style.transform = f"rotate({angles[step]}deg)"
                newNode.addEventListener("click", on_click_16)
            if def_.isStepperMesh:
                let val = 1
                newNode.innerHTML = f"<span>{targetText}: {val}</span><div class=\"stepper-arrow-box\">▲<br>▼</div>"
                def on_click_17(e):
                    val += 1
                    playAeroClickSound(750, 0.04)
                    newNode.querySelector("span").innerText = f"{targetText}: {val}"
                newNode.addEventListener("click", on_click_17)
            # --- Attach Aero Expansion Block 3 Interaction Logic ---
            if def_.isHydroOrb:
                newNode.innerHTML = "<div class=\"hydro-sphere\"></div> <span>" + targetText + ": SAFE</span>"
                let state = 0
                # 0 = Blue, 1 = Yellow, 2 = Red
                def on_click_18():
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
                newNode.addEventListener("click", on_click_18)
            if def_.isLockSlider:
                newNode.innerHTML = "<span>" + targetText + "</span><div class=\"slider-chassis\"><div class=\"slider-handle-metal\"></div></div>"
                let open = False
                def on_click_19():
                    open = not open
                    if open:
                        playAeroClickSound(850, 0.1)
                        newNode.classList.add("unlocked-state")
                    else:
                        playAeroClickSound(400, 0.08)
                        newNode.classList.remove("unlocked-state")
                newNode.addEventListener("click", on_click_19)
            if def_.isGadclock:
                newNode.innerHTML = "<div class=\"clock-hand-vector\"></div>"
                def every_3():
                    const now = new Date()
                    secondsAngle = now.getSeconds() * 6
                    # 360 degrees / 60 seconds
                    hand = newNode.querySelector(".clock-hand-vector")
                    if hand:
                        hand.style.transform = f"rotate({secondsAngle}deg)"
                setInterval(every_3, 1000)
            # --- Attach Aero Expansion Block 4 Interaction Logic ---
            if def_.isMetalTrigger:
                newNode.innerHTML = f"<span>▶ {targetText}</span>"
                let playing = False
                def on_click_20():
                    playing = not playing
                    playAeroClickSound(650 if playing else 450, 0.08)
                    newNode.className = "applet-metal-trigger"
                    if playing:
                        newNode.classList.add("trigger-playing")
                        newNode.querySelector("span").innerText = f"■ {targetText}"
                    else:
                        newNode.querySelector("span").innerText = f"▶ {targetText}"
                newNode.addEventListener("click", on_click_20)
            if def_.isInsetCheck:
                newNode.innerHTML = "<div class=\"check-cavity-box\"></div> <span>" + targetText + "</span>"
                def on_click_21():
                    playAeroClickSound(600, 0.05)
                    newNode.classList.toggle("box-checked")
                newNode.addEventListener("click", on_click_21)
            # --- Attach Code Matrix Swatch Interaction Logic ---
            if def_.isHexSwatch:
                newNode.innerHTML = f"<div class=\"hex-color-orb\" style=\"background-color: {targetText};\"></div> <span>{targetText}</span>"
                def on_click_22():
                    playAeroClickSound(750, 0.05)
                    newNode.classList.toggle("swatch-active")
                newNode.addEventListener("click", on_click_22)
            # --- Attach Cockpit Telemetry Interaction Logic ---
            if def_.isSignalNode:
                newNode.innerHTML = "<div class=\"signal-ping-orb\"></div> <span>" + targetText + ": CONNECTED</span>"
                let connected = True
                def on_click_23():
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
                newNode.addEventListener("click", on_click_23)
            # --- Attach Circuit Node Internal Infrastructure Logic ---
            if def_.isCircuitNode:
                newNode.innerHTML = "<div class=\"node-dot\"></div> <span>" + targetText + "</span>"
                def on_click_24():
                    playAeroClickSound(750, 0.05)
                newNode.addEventListener("click", on_click_24)
            # --- Attach Journal Theme Interaction Logic ---
            if def_.isVoiceTag:
                newNode.innerHTML = f"<span>🔊 PLAY DICTATION: {targetText}</span>"
                let playing = False
                def on_click_25():
                    playing = not playing
                    playAeroClickSound(500 if playing else 350, 0.2)
                    # Simulated playback note
                    newNode.querySelector("span").innerText = f"⏳ PLAYING: {targetText}" if playing else f"🔊 PLAY DICTATION: {targetText}"
                newNode.addEventListener("click", on_click_25)
            if def_.isWaxStamp:
                newNode.innerText = targetText
                def on_click_26():
                    playAeroClickSound(250, 0.15)
                newNode.addEventListener("click", on_click_26)
            # --- Attach Aero Expansion Block 11 Interaction Logic ---
            if def_.isNeonNode:
                newNode.innerHTML = "<div class=\"neon-node-sphere\"></div> <span>" + targetText + ": INFO</span>"
                let cycleState = 0
                # 0 = Cyan, 1 = Yellow, 2 = Pink
                def on_click_27():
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
                newNode.addEventListener("click", on_click_27)
            if def_.isLatchToggle:
                newNode.innerHTML = "<span>" + targetText + "</span><div class=\"latch-track-chassis\"><div class=\"latch-slider-handle\"></div></div>"
                let active = False
                def on_click_28():
                    active = not active
                    playAeroClickSound(800 if active else 400, 0.08)
                    if active:
                        newNode.classList.add("latch-active-state")
                    else:
                        newNode.classList.remove("latch-active-state")
                newNode.addEventListener("click", on_click_28)
            if def_.isSystemGadclock:
                newNode.innerHTML = "<div class=\"gadget-clock-hand\"></div>"
                def every_4():
                    const now = new Date()
                    angleValue = now.getSeconds() * 6
                    # 360 deg / 60 seconds
                    pointer = newNode.querySelector(".gadget-clock-hand")
                    if pointer:
                        pointer.style.transform = f"rotate({angleValue}deg)"
                setInterval(every_4, 1000)
            # --- Attach Overhauled Master Interaction Logic ---
            if def_.isProgCapsule:
                newNode.innerHTML = f"<span>{targetText}</span><div class=\"capsule-fluid-bar\"><div class=\"capsule-fluid-fill\"></div></div>"
                let fillWidth = 35
                def on_click_29():
                    fillWidth = 15 if fillWidth >= 95 else fillWidth + 20
                    playAeroClickSound(550 + fillWidth, 0.05)
                    newNode.querySelector(".capsule-fluid-fill").style.width = fillWidth + "%"
                newNode.addEventListener("click", on_click_29)
            if def_.isDotMatrix:
                newNode.innerHTML = f"<span style=\"margin-right:6px;\">{targetText}</span><div class=\"matrix-bead\"></div><div class=\"matrix-bead\"></div><div class=\"matrix-bead\"></div>"
                let rating = 0
                def on_click_30():
                    rating = (rating + 1) % 4
                    playAeroClickSound(600, 0.05)
                    beads = newNode.querySelectorAll(".matrix-bead")
                    def each_bead(bead, idx):
                        if idx < rating:
                            bead.classList.add("bead-glow")
                        else:
                            bead.classList.remove("bead-glow")
                    beads.forEach(each_bead)
                newNode.addEventListener("click", on_click_30)
            if def_.isLatchLock:
                newNode.innerHTML = "<div class=\"latch-bolt\"></div> <span>" + targetText + "</span>"
                let secure = False
                def on_click_31():
                    secure = not secure
                    playAeroClickSound(850 if secure else 350, 0.1)
                    if secure:
                        newNode.classList.add("latch-secure")
                    else:
                        newNode.classList.remove("latch-secure")
                newNode.addEventListener("click", on_click_31)
            # --- Attach Horizontal Slot Separation Logic ---
            if def_.isDuplexSlot:
                # Cuts the text container into two stacked horizontal rows
                newNode.innerHTML = f"\n                    <div class=\"slot-top\">{targetText}</div>\n                    <div class=\"slot-bottom\">{targetText}</div>\n                "
                def on_click_32():
                    playAeroClickSound(700, 0.05)
                newNode.addEventListener("click", on_click_32)
            if def_.isMultiDuplex:
                # ~DH-B~one|two|three~ : every | starts another box (two boxes at least)!
                def map_t(t):
                    return t.trim()
                const parts = targetText.split("|").map(map_t)
                if parts.length < 2:
                    parts.push("")
                newNode.textContent = ""
                def each_t(t, i):
                    box = document.createElement("span")
                    box.className = "input-left" if i < parts.length - 1 else "input-right"
                    box.textContent = t or "​"
                    newNode.appendChild(box)
                parts.forEach(each_t)
                break
            break
    canvas.addEventListener("keydown", on_keydown)
# ==========================================
# PART 8: FORMATTING HELP DIALOG PANEL MODAL
# ==========================================
def on_domcontentloaded_gse7_2():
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
        def on_click_33(e):
            if e.target == overlay:
                closeHelpDialog()
        overlay.addEventListener("click", on_click_33)
document.addEventListener("DOMContentLoaded", on_domcontentloaded_gse7_2)
# ==========================================
# PART 9: MANAGEMENT CONTROL CENTER (SETTINGS)
# ==========================================
def on_domcontentloaded_gse7_3():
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
        def on_click_34(e):
            if e.target == overlay:
                closeSettingsWindow()
        overlay.addEventListener("click", on_click_34)
    # --- WIPE HISTORY ENGINE FUNCTION ---
    if wipeBtn:
        def on_click_35():
            # Fire deep thud alarm warnings
            playAeroClickSound(250, 0.25)
            if confirm("Are you sure you want to wipe all history? This will clear all pad contents completely."):
                # 1. Purge persistent local storage registry indices
                localStorage.removeItem("bitbook_save_slot_1")
                localStorage.removeItem("bitbook_save_slot_2")
                # 2. Clear out volatile table string cache memory parameters
                temporaryTableScratchContent = "<h1>One-Time Table Pad</h1><p>This is a temporary scratch space. Everything typed here will wipe completely clean when you close or refresh the app...</p>"
                # 3. Reset the application interface back to boot configuration states
                isInitialBootSync = True
                # 4. Update display banner states to confirm execution success
                wipeBtn.innerText = "REGISTRY PURGED SUCCESS!"
                def later_2():
                    wipeBtn.innerText = "WIPE ALL PAD HISTORY"
                setTimeout(later_2, 2000)
                closeSettingsWindow()
        wipeBtn.addEventListener("click", on_click_35)
document.addEventListener("DOMContentLoaded", on_domcontentloaded_gse7_3)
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
        const context = window.audioCtx or new (window.AudioContext or window.webkitAudioContext)()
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
# Action: Package view content and generate a .kn text note blob download
isExporting = False
# Add this global flag variable near the top of your script if not already present
def exportKeydownFile():
    if isExporting:
        return
    # Prevent double firing completely!
    isExporting = True
    def later_3():
        isExporting = False
    setTimeout(later_3, 500)
    playAeroClickSound(750, 0.12)
    canvasInnerContentHTML = canvasViewport.innerHTML
    currentTimestampString = new Date().toISOString()
    # Compile un-bloated, human-scannable YAML parameters
    yamlConfigBlock = "---\n"
    yamlConfigBlock += "app: \"Writedown WYSIWYG Suite\"\n"
    yamlConfigBlock += "format: \"keydown-yaml-canvas\"\n"
    yamlConfigBlock += f"exported_at: \"{currentTimestampString}\"\n"
    saveInfo = True
    try:
        saveInfo = localStorage.getItem("bitbook_save_note_info") != "0"
    except Exception as e:
        pass
    if saveInfo:
        var noteInfoText = ""
        try:
            var nib = document.getElementById("note-info-text")
            noteInfoText = nib.value if nib else localStorage.getItem("bitbook_note_info") or ""
        except Exception as e:
            pass
        yamlConfigBlock += f"note_info: {JSON.stringify(String(noteInfoText))}\n"
    yamlConfigBlock += "---\n\n"
    # The file is the note as Keydown text (readable anywhere, formatted again when it opens)!
    completePayloadContent = yamlConfigBlock + canvasInnerContentHTML
    if window.kdDoc and kdDoc.toFileText:
        const meta = {}
        def each_ln(ln):
            m = ln.match(regex(r"^([A-Za-z][\w.-]*):\s*(.*)$", ""))
            if not m or m[1] == "format":
                return
            v = m[2].trim()
            try:
                v = JSON.parse(v)
            except Exception as e:
                pass
            meta[m[1]] = v
        yamlConfigBlock.split("\n").forEach(each_ln)
        completePayloadContent = kdDoc.toFileText(meta, [{"name": "Main", "html": canvasInnerContentHTML}])
    dataBlobPayload = new Blob([completePayloadContent], {"type": "text/plain;charset=utf-8"})
    blobUrl = URL.createObjectURL(dataBlobPayload)
    phantomAnchorLink = document.createElement("a")
    phantomAnchorLink.href = blobUrl
    phantomAnchorLink.download = "bitbook_note.kn"
    phantomAnchorLink.style.display = "none"
    document.body.appendChild(phantomAnchorLink)
    phantomAnchorLink.click()
    def later_4():
        document.body.removeChild(phantomAnchorLink)
        URL.revokeObjectURL(blobUrl)
    setTimeout(later_4, 100)
# Action: Read .kn files (.kd legacy too), strip YAML configs, render HTML!
def importKeydownFile(inputEvent):
    playAeroClickSound(850, 0.15)
    fileTarget = inputEvent.target.files[0]
    if not fileTarget:
        return
    fileReaderInstance = new FileReader()
    def fn_readevent(readEvent):
        fullFileStringContent = readEvent.target.result
        # Files saved as Keydown text: a file with several tabs shows each tab under its name!
        if window.kdDoc and kdDoc.fromFileText and regex(r'^\uFEFF?---\r?\n(?:[^\n]*\n)*?format:\s*"keydown-text"', "").test(fullFileStringContent):
            def then_doc(doc):
                def esc(t):
                    def replace_c(c):
                        return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c]
                    return String(t).replace(regex(r'[&<>"]', "g"), replace_c)
                def map_t_2(t):
                    return "<h2 class=\"header-2\">" + esc(t.name) + "</h2>" + t.html
                canvasViewport.innerHTML = doc.tabs.map(map_t_2).join("") if doc.tabs.length > 1 else doc.tabs[0].html
                if typeof(autoSaveCanvasContent) == "function":
                    autoSaveCanvasContent()
            kdDoc.fromFileText(fullFileStringContent, "Main").then(then_doc)
            return
        # OpenDB entries are Keydown text: draw them as a document (title, summary, math, links and all)!
        if window.kdDoc and kdDoc.isKeydownText(fullFileStringContent):
            def then_html(html):
                canvasViewport.innerHTML = html
                if typeof(autoSaveCanvasContent) == "function":
                    autoSaveCanvasContent()
            kdDoc.toEditorHtml(fullFileStringContent).then(then_html)
            return
        if fullFileStringContent.startsWith("---"):
            const closingGateIndexValue = fullFileStringContent.indexOf("---", 3)
            if closingGateIndexValue != -1:
                const pureContentTextOffset = closingGateIndexValue + 3
                const frontGate = fullFileStringContent.substring(3, closingGateIndexValue)
                # Hydrate the editable layout arena with the stripped code layers directly
                canvasViewport.innerHTML = fullFileStringContent.substring(pureContentTextOffset).trim()
                try:
                    var loadInfo = True
                    try:
                        loadInfo = localStorage.getItem("bitbook_load_note_info") != "0"
                    except Exception as e:
                        pass
                    if not loadInfo:
                        return
                    const infoM = frontGate.match(regex(r'^note_info:\s*"(.*)"\s*$', "m"))
                    let noteInfo = ""
                    if infoM:
                        try:
                            noteInfo = JSON.parse("\"" + infoM[1] + "\"")
                        except Exception as e:
                            noteInfo = infoM[1]
                    try:
                        localStorage.setItem("bitbook_note_info", noteInfo)
                    except Exception as e:
                        pass
                    const nib = document.getElementById("note-info-text")
                    if nib:
                        nib.value = noteInfo
                except Exception as e:
                    pass
                return
        canvasViewport.innerHTML = fullFileStringContent
    fileReaderInstance.onload = fn_readevent
    fileReaderInstance.readAsText(fileTarget)
# Collapsible sidebar drawer movement triggers
if toggleZoneContainer:
    def on_click_36():
        playAeroClickSound(450, 0.12)
        sidebarPanel.classList.toggle("collapsed")
        toggleIconGlyph.style.transform = "rotate(180deg)" if sidebarPanel.classList.contains("collapsed") else "rotate(0deg)"
    toggleZoneContainer.addEventListener("click", on_click_36)
# ========================================================
# RE-ENGINEERED SOVEREIGN MARKDOWN INGESTION (.md IMPORT)
# ========================================================
def importMarkdownFile(inputEvent):
    playAeroClickSound(850, 0.15)
    fileTarget = inputEvent.target.files[0]
    if not fileTarget:
        return
    fileReader = new FileReader()
    def fn_readevent_2(readEvent):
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
    fileReader.onload = fn_readevent_2
    fileReader.readAsText(fileTarget)
# Helper utility to parse inline markdown typography styles dynamically
def parseMarkdownInlineTokens(textStr):
    html = textStr.replace(regex(r"&", "g"), "&amp;").replace(regex(r"<", "g"), "&lt;").replace(regex(r">", "g"), "&gt;")
    # Convert Markdown bold (**text**) -> standard strong html tags
    html = html.replace(regex(r"\*\*([^*]+)\*\*", "g"), "<strong>$1</strong>")
    # Convert Markdown italics (*text*) -> standard emphasis html tags
    html = html.replace(regex(r"\*([^*]+)\*", "g"), "<em>$1</em>")
    # Convert Markdown inline code blocks (`code`) -> code layout elements
    html = html.replace(regex(r"`([^`]+)`", "g"), "<code>$1</code>")
    return html
# Add these relative token checks inside your local markdown parser utility area
def parseMarkdownInlineTokens(textStr):
    html = textStr.replace(regex(r"&", "g"), "&amp;").replace(regex(r"<", "g"), "&lt;").replace(regex(r">", "g"), "&gt;")
    # Convert new structural text block pairs into standard browser tags dynamically
    # Line shortcuts first: # ## ### headings, #### to ###### more headings, #= the mega header, * list items!
    html = html.replace(regex(r"^#= (.+)$", "gm"), "<h1 class=\"mega-header\">$1</h1>")
    html = html.replace(regex(r"^###### (.+)$", "gm"), "<h6 class=\"header-6\">$1</h6>")
    html = html.replace(regex(r"^##### (.+)$", "gm"), "<h5 class=\"header-5\">$1</h5>")
    html = html.replace(regex(r"^#### (.+)$", "gm"), "<h4 class=\"header-4\">$1</h4>")
    html = html.replace(regex(r"^### (.+)$", "gm"), "<h3>$1</h3>")
    html = html.replace(regex(r"^## (.+)$", "gm"), "<h2>$1</h2>")
    html = html.replace(regex(r"^# (.+)$", "gm"), "<h1>$1</h1>")
    html = html.replace(regex(r"^\* (.+)$", "gm"), "<ul><li>$1</li></ul>")
    html = html.replace(regex(r"~H1~([^~]+)~H1~", "g"), "<h1>$1</h1>")
    html = html.replace(regex(r"~H2~([^~]+)~H2~", "g"), "<h2>$1</h2>")
    html = html.replace(regex(r"~H3~([^~]+)~H3~", "g"), "<h3>$1</h3>")
    html = html.replace(regex(r"~BQ~([^~]+)~BQ~", "g"), "<blockquote>$1</blockquote>")
    html = html.replace(regex(r"~BUL~([^~]+)~BUL~", "g"), "<ul><li>$1</li></ul>")
    return html
# ==========================================
# PART 11: DUAL-TOOLBAR MANAGEMENT ENGINE
# ==========================================
def on_domcontentloaded_gse7_4():
    selToolbar = document.getElementById("aero-selection-toolbar")
    blockToolbar = document.getElementById("aero-block-toolbar")
    const canvas = document.getElementById("wysiwyg-canvas")
    const wrapper = document.querySelector(".workspace-viewport-wrapper")
    # <-- ADDED THIS LINE
    if not canvas or not selToolbar or not blockToolbar or not wrapper:
        return
    # <-- UPDATED SAFETY CHECK
    def updateToolbars():
        selection = window.getSelection()
        if not selection.rangeCount or not canvas.contains(selection.anchorNode):
            selToolbar.style.display = "none"
            blockToolbar.style.display = "none"
            return
        range = selection.getRangeAt(0)
        rect = range.getBoundingClientRect()
        canvasRect = canvas.getBoundingClientRect()
        wrapperRect = wrapper.getBoundingClientRect()
        # Ensure wrapper is defined in your scope
        anchorNode = selection.anchorNode
        textContent = anchorNode.nodeValue if anchorNode.nodeType == Node.TEXT_NODE else anchorNode.innerText or ""
        isEmptyLine = selection.isCollapsed and textContent.trim() == ""
        # 1. Text is selected/highlighted -> Show Selection Toolbar above text
        if not selection.isCollapsed and selection.toString().trim().length > 0:
            blockToolbar.style.display = "none"
            const topPos = rect.top - wrapperRect.top - 50
            const leftPos = rect.left - wrapperRect.left + rect.width / 2 - selToolbar.offsetWidth / 2
            selToolbar.style.top = f"{Math.max(10, topPos)}px"
            selToolbar.style.left = f"{Math.max(10, leftPos)}px"
            selToolbar.style.display = "flex"
        elif isEmptyLine:
            selToolbar.style.display = "none"
            document.querySelectorAll(".aero-dropdown").forEach(lambda d: d.classList.remove("active"))
            # Calculate precise offset relative to your workspace wrapper container
            let topPos
            let leftPos
            if rect and rect.top != 0:
                topPos = rect.top - wrapperRect.top - 40
                leftPos = rect.left - wrapperRect.left
            else:
                # Fallback if rect is zeroed on an empty line
                topPos = 30
                leftPos = 30
            blockToolbar.style.top = f"{Math.max(10, topPos)}px"
            blockToolbar.style.left = f"{Math.max(10, leftPos)}px"
            blockToolbar.style.display = "flex"
        else:
            # 3. Actively typing inside text -> Hide both completely
            selToolbar.style.display = "none"
            blockToolbar.style.display = "none"
            document.querySelectorAll(".aero-dropdown").forEach(lambda d: d.classList.remove("active"))
    canvas.addEventListener("mouseup", updateToolbars)
    canvas.addEventListener("keyup", updateToolbars)
    # Update these existing canvas listeners to also trigger your style sync:
    def on_mouseup_2():
        updateToolbars()
        syncToolbarWithSelection()
    canvas.addEventListener("mouseup", on_mouseup_2)
    def on_keyup():
        updateToolbars()
        syncToolbarWithSelection()
    canvas.addEventListener("keyup", on_keyup)
    # Close everything when clicking outside
    def on_mousedown_2(e):
        if not selToolbar.contains(e.target) and not blockToolbar.contains(e.target) and not canvas.contains(e.target):
            selToolbar.style.display = "none"
            blockToolbar.style.display = "none"
            document.querySelectorAll(".aero-dropdown").forEach(lambda d: d.classList.remove("active"))
    document.addEventListener("mousedown", on_mousedown_2)
    # Dropdown toggles for selection toolbar
    def each_toggle(toggle):
        def on_click_37(e):
            e.stopPropagation()
            parentDropdown = this.parentElement
            def each_d(d):
                if d != parentDropdown:
                    d.classList.remove("active")
            selToolbar.querySelectorAll(".aero-dropdown").forEach(each_d)
            parentDropdown.classList.toggle("active")
        toggle.addEventListener("click", on_click_37)
    selToolbar.querySelectorAll(".dropdown-toggle").forEach(each_toggle)
    # Handle selection dropdown item clicks across all grid trays
    def each_item(item):
        def on_click_38():
            playAeroClickSound(750, 0.1)
            className = this.getAttribute("data-class")
            selection = window.getSelection()
            if not selection.rangeCount:
                return
            range = selection.getRangeAt(0)
            selectedText = selection.toString()
            const wrapper = document.createElement("span")
            wrapper.className = className
            wrapper.innerText = selectedText if selectedText.length > 0 else "Highlight"
            range.deleteContents()
            range.insertNode(wrapper)
            selToolbar.querySelectorAll(".aero-dropdown").forEach(lambda d: d.classList.remove("active"))
            selToolbar.style.display = "none"
            autoSaveCanvasContent()
        item.addEventListener("click", on_click_38)
    selToolbar.querySelectorAll(".color-swatch-item, .chip-swatch-item, .effect-swatch-item").forEach(each_item)
    # Handle block toolbar format inserts on new lines (Blank elements ready for instant typing)
    def each_btn_2(btn):
        def on_click_39():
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
                const targetNode = newElement.querySelector("li") if tag == "~BUL~" else newElement
                const newRange = document.createRange()
                newRange.selectNodeContents(targetNode)
                newRange.collapse(True)
                selection.removeAllRanges()
                selection.addRange(newRange)
            blockToolbar.style.display = "none"
            autoSaveCanvasContent()
        btn.addEventListener("click", on_click_39)
    blockToolbar.querySelectorAll(".style-bar-btn[data-tag]").forEach(each_btn_2)
document.addEventListener("DOMContentLoaded", on_domcontentloaded_gse7_4)
# Action: Open the Help Deck dialog box
def openHelpDeck():
    playAeroClickSound(600, 0.1)
    helpDialog = document.getElementById("help-deck-dialog")
    if helpDialog:
        if typeof(helpDialog.showModal) == "function":
            helpDialog.showModal()
        else:
            helpDialog.style.display = "block"
# Bind click handler to the Help Deck toolbar button
def on_domcontentloaded_gse7_5():
    helpBtn = document.getElementById("help-deck-btn")
    if helpBtn:
        helpBtn.addEventListener("click", openHelpDeck)
document.addEventListener("DOMContentLoaded", on_domcontentloaded_gse7_5)
# Action: Apply text formatting toggles (Bold, Italic, Underline, Strikethrough)
# Hand-rolled toggle path first (works everywhere!), execCommand fallback!
def applyTextFormatting(commandName):
    playAeroClickSound(600, 0.08)
    cmd = String(commandName or "").toLowerCase()
    tagMap = {"bold": "b", "italic": "i", "underline": "u", "strikethrough": "s", "strikeThrough": "s", "strike": "s"}
    if tagMap[cmd] and typeof(fmtApplyBasicStyle) == "function" and fmtApplyBasicStyle(tagMap[cmd]):
        return
    try:
        if typeof(document.execCommand) == "function":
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
def each_button_gse7(button):
    def on_click_40():
        playAeroClickSound(600, 0.08)
        styleType = button.getAttribute("data-style")
        if styleType == "bold":
            if typeof(fmtApplyBasicStyle) == "function" and fmtApplyBasicStyle("b"):
                autoSaveCanvasContent()
                return
            try:
                document.execCommand("bold", False, None)
            except Exception as e:
                pass
        elif styleType == "italic":
            if typeof(fmtApplyBasicStyle) == "function" and fmtApplyBasicStyle("i"):
                autoSaveCanvasContent()
                return
            try:
                document.execCommand("italic", False, None)
            except Exception as e:
                pass
        elif styleType == "underline":
            if typeof(fmtApplyBasicStyle) == "function" and fmtApplyBasicStyle("u"):
                autoSaveCanvasContent()
                return
            try:
                document.execCommand("underline", False, None)
            except Exception as e:
                pass
        elif styleType == "strike":
            if typeof(fmtApplyBasicStyle) == "function" and fmtApplyBasicStyle("s"):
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
    button.addEventListener("click", on_click_40)
document.querySelectorAll("#aero-selection-toolbar .style-bar-btn").forEach(each_button_gse7)
# Wire up the block toolbar buttons using your app's native handler
def each_button_gse7_2(button):
    def on_click_41(e):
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
    button.addEventListener("click", on_click_41)
document.querySelectorAll("#aero-block-toolbar .style-bar-btn").forEach(each_button_gse7_2)
# Toggle dropdown menus on click
def each_toggleBtn_gse7(toggleBtn):
    def on_click_42(e):
        e.stopPropagation()
        playAeroClickSound(500, 0.05)
        # Close all other dropdowns first
        def each_menu(menu):
            if menu != toggleBtn.nextElementSibling:
                menu.style.display = "none"
        document.querySelectorAll(".aero-dropdown .dropdown-menu").forEach(each_menu)
        # Toggle current dropdown
        menu = toggleBtn.nextElementSibling
        if menu:
            menu.style.display = "none" if menu.style.display == "flex" else "flex"
    toggleBtn.addEventListener("click", on_click_42)
document.querySelectorAll(".aero-dropdown .dropdown-toggle").forEach(each_toggleBtn_gse7)
# Close dropdowns when clicking outside
def on_click_gse7():
    def each_menu_2(menu):
        menu.style.display = "none"
    document.querySelectorAll(".aero-dropdown .dropdown-menu").forEach(each_menu_2)
window.addEventListener("click", on_click_gse7)
topBarLegacy = document.getElementById("top-format-bar")
if topBarLegacy:
    def on_change(e):
        action = e.target.getAttribute("data-edit-action")
        if not action:
            return
        value = e.target.value
        document.execCommand(action, False, value)
    topBarLegacy.addEventListener("change", on_change)
selectionToolbar = document.getElementById("aero-selection-toolbar")
wrapper = document.querySelector(".workspace-viewport-wrapper")
# Show/Position toolbar on text selection
def on_mouseup_gse7():
    selection = window.getSelection()
    if not selection.isCollapsed and canvas.contains(selection.anchorNode):
        const range = selection.getRangeAt(0)
        const rangeRect = range.getBoundingClientRect()
        const wrapperRect = wrapper.getBoundingClientRect()
        # Calculate position relative to the workspace wrapper
        const top = rangeRect.top - wrapperRect.top - selectionToolbar.offsetHeight - 10
        const left = rangeRect.left - wrapperRect.left + rangeRect.width / 2 - selectionToolbar.offsetWidth / 2
        selectionToolbar.style.top = f"{Math.max(10, top)}px"
        selectionToolbar.style.left = f"{Math.max(10, left)}px"
        selectionToolbar.style.display = "flex"
    else:
        # Hide toolbar if clicking away
        if not selectionToolbar.contains(document.activeElement):
            selectionToolbar.style.display = "none"
document.addEventListener("mouseup", on_mouseup_gse7)
# Handle selection toolbar button clicks (Styles & Gel Orbs)
def on_click_gse7_2(e):
    btn = e.target.closest("button")
    if not btn:
        return
    styleAction = btn.getAttribute("data-style")
    classAction = btn.getAttribute("data-class")
    if styleAction:
        if styleAction == "code":
            document.execCommand("insertHTML", False, f"<code>{window.getSelection().toString()}</code>")
        else:
            document.execCommand(styleAction, False, None)
    elif classAction:
        const selection = window.getSelection()
        if not selection.isCollapsed:
            const span = document.createElement("span")
            span.className = classAction
            span.textContent = selection.toString()
            const range = selection.getRangeAt(0)
            range.deleteContents()
            range.insertNode(span)
selectionToolbar.addEventListener("click", on_click_gse7_2)
# Grab your toolbar elements once
fontSelect = document.getElementById("font-family-select")
blockSelect = document.getElementById("block-format-select")
textColorPicker = document.getElementById("text-color-picker")
highlighterPicker = document.getElementById("highlighter-picker")
# Prevent toolbar clicks from stealing focus away from the canvas selection
def on_mousedown_gse7(e):
    e.preventDefault()
selectionToolbar.addEventListener("mousedown", on_mousedown_gse7)
# 1. Handle Font Family Dropdown
if fontSelect:
    def on_change_2(e):
        canvas.focus()
        document.execCommand("fontName", False, e.target.value)
    fontSelect.addEventListener("change", on_change_2)
# 2. Handle Block Formatting Dropdown
if blockSelect:
    def on_change_3(e):
        canvas.focus()
        document.execCommand("formatBlock", False, f"<{e.target.value}>")
    blockSelect.addEventListener("change", on_change_3)
# 3. Handle Text Color Picker
if textColorPicker:
    def on_input(e):
        canvas.focus()
        document.execCommand("foreColor", False, e.target.value)
    textColorPicker.addEventListener("input", on_input)
# 4. Handle Highlighter / Background Color Picker
if highlighterPicker:
    def on_input_2(e):
        canvas.focus()
        document.execCommand("hiliteColor", False, e.target.value)
    highlighterPicker.addEventListener("input", on_input_2)
def rgbToHex(rgb):
    if not rgb or rgb == "transparent":
        return None
    match = rgb.match(regex(r"^rgb\((\d+),\s*(\d+),\s*(\d+)\)$", ""))
    if not match:
        return None
    def map_x(x):
        hex = parseInt(x).toString(16)
        return "0" + hex if hex.length == 1 else hex
    return "#" + match.slice(1, 4).map(map_x).join("")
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
    if not node or not canvas.contains(node):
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
# ==========================================
# TOP FORMAT BAR & SELECTION SYNC ENGINE
# ==========================================
topFormatBar = document.getElementById("top-format-bar")
if topFormatBar:
    # 1. Handle changes from top toolbar dropdowns & pickers using data-edit-action
    def on_change_4(e):
        action = e.target.getAttribute("data-edit-action")
        if not action:
            return
        canvas.focus()
        value = e.target.value
        document.execCommand(action, False, value)
        autoSaveCanvasContent()
    topFormatBar.addEventListener("change", on_change_4)
    def on_input_3(e):
        # Handles live color picker updates if using 'input' events
        action = e.target.getAttribute("data-edit-action")
        if not action:
            return
        canvas.focus()
        value = e.target.value
        document.execCommand(action, False, value)
        autoSaveCanvasContent()
    topFormatBar.addEventListener("input", on_input_3)
# 2. Dynamic Synchronization: Update top bar controls to match selected text
def syncTopBarWithSelection():
    selection = window.getSelection()
    if not selection.rangeCount or not topFormatBar:
        return
    node = selection.anchorNode
    if not node:
        return
    if node.nodeType == Node.TEXT_NODE:
        node = node.parentElement
    if not node or not canvas.contains(node):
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
    # Sync Font Size Dropdown
    sizeSelect = topFormatBar.querySelector("[data-edit-action=\"fontSize\"]")
    if sizeSelect and computed.fontSize:
        # Map computed pixel size roughly to execCommand font sizes (1-7) if needed, 
        # or match value if your options use pt/px
        pass
# Hook synchronization into your existing canvas mouse/key events
def on_mouseup_gse7_2():
    syncTopBarWithSelection()
canvas.addEventListener("mouseup", on_mouseup_gse7_2)
def on_keyup_gse7():
    syncTopBarWithSelection()
canvas.addEventListener("keyup", on_keyup_gse7)
def printWriteoutPage():
    playAeroClickSound(700, 0.12)
    # Auto-save content state before opening print dialog
    autoSaveCanvasContent()
    # Trigger the browser print/export modal window
    window.print()
# ========================================================
# MOBILE TOUCH INJECTIONS FOR ::DRAW CONSOLE
# ========================================================
# Place this directly inside the if (currentLineText === '::draw') block
# exactly where you currently have paintCanvas.addEventListener('mousedown'...)
# Prevent scrolling while drawing on the canvas
# (Guarded: paintCanvas only exists inside the ::draw console builder below,
# so these touch hooks attach only when a sketchpad is actually present!)
if typeof(paintCanvas) != "undefined" and paintCanvas:
    def on_touchstart(evt):
        global isDrawing, lastX, lastY
        evt.preventDefault()
        isDrawing = True
        touch = evt.touches[0]
        coords = getMouseCoordinates({"clientX": touch.clientX, "clientY": touch.clientY})
        lastX = coords.x
        lastY = coords.y
    paintCanvas.addEventListener("touchstart", on_touchstart, {"passive": False})
    def on_touchmove(evt):
        global lastX, lastY
        evt.preventDefault()
        if not isDrawing:
            return
        touch = evt.touches[0]
        coords = getMouseCoordinates({"clientX": touch.clientX, "clientY": touch.clientY})
        sizeSlider = consoleWrapper.querySelector(".brush-size-slider")
        opacitySlider = consoleWrapper.querySelector(".brush-opacity-slider")
        baseHexColor = colorPicker.value
        alphaValue = opacitySlider.value / 100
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
    paintCanvas.addEventListener("touchmove", on_touchmove, {"passive": False})
    def on_touchend():
        global isDrawing
        isDrawing = False
    paintCanvas.addEventListener("touchend", on_touchend)
    def on_touchcancel():
        global isDrawing
        isDrawing = False
    paintCanvas.addEventListener("touchcancel", on_touchcancel)
# end paintCanvas guard -- dead sketchpad hooks stay parked until ::draw builds one!
# ========================================================
# MOBILE SIDEBAR TRIGGER LOGIC
# ========================================================
# Place this at the top of app.js with your other event listeners
mobileMenuBtn = document.getElementById("mobile-menu-btn")
mobileShield = document.getElementById("mobile-sidebar-shield")
if mobileMenuBtn:
    def on_click_43():
        playAeroClickSound(550, 0.1)
        sidebarPanel.classList.remove("collapsed")
        mobileShield.classList.add("active")
    mobileMenuBtn.addEventListener("click", on_click_43)
# Allow tapping the blurred background to close the menu
if mobileShield:
    def on_click_44():
        playAeroClickSound(450, 0.12)
        sidebarPanel.classList.add("collapsed")
        mobileShield.classList.remove("active")
    mobileShield.addEventListener("click", on_click_44)
# ==========================================
# MOBILE MENU TOGGLE LOGIC
# ==========================================
def on_domcontentloaded_gse7_6():
    const mobileMenuBtn = document.getElementById("mobile-menu-btn")
    const mobileShield = document.getElementById("mobile-sidebar-shield")
    sideMenu = document.getElementById("sidebar")
    if mobileMenuBtn and sideMenu and mobileShield:
        # Open sidebar when clicking the hamburger button
        def on_click_45():
            if typeof(playAeroClickSound) == "function":
                playAeroClickSound(550, 0.1)
            sideMenu.classList.remove("collapsed")
            mobileShield.classList.add("active")
        mobileMenuBtn.addEventListener("click", on_click_45)
        # Close sidebar when clicking the background blur shield
        def on_click_46():
            if typeof(playAeroClickSound) == "function":
                playAeroClickSound(450, 0.12)
            sideMenu.classList.add("collapsed")
            mobileShield.classList.remove("active")
        mobileShield.addEventListener("click", on_click_46)
document.addEventListener("DOMContentLoaded", on_domcontentloaded_gse7_6)
# ==========================================
# BULLETPROOF MOBILE MENU TRIGGER & CLOSE
# ==========================================
def openMobileMenu():
    playAeroClickSound(550, 0.1)
    sideMenu = document.getElementById("sidebar")
    const mobileShield = document.getElementById("mobile-sidebar-shield")
    if sideMenu:
        sideMenu.classList.remove("collapsed")
    if mobileShield:
        mobileShield.classList.add("active")
def closeMobileMenu():
    playAeroClickSound(450, 0.12)
    sideMenu = document.getElementById("sidebar")
    const mobileShield = document.getElementById("mobile-sidebar-shield")
    if sideMenu:
        sideMenu.classList.add("collapsed")
    if mobileShield:
        mobileShield.classList.remove("active")
# ==========================================
# PORTED FROM DESKTOP: HIGHLIGHTER (25 Aero washes!)
# EXIT FORMATTING (Cmd/Ctrl+Shift+E!) + B/I/U/S TOGGLE ROW!
# ==========================================
var FMT_HIGHLIGHT_STYLES = [{"label": "Marker Yellow", "cls": "hl-1"}, {"label": "Marker Pink", "cls": "hl-2"}, {"label": "Marker Green", "cls": "hl-3"}, {"label": "Marker Blue", "cls": "hl-4"}, {"label": "Marker Orange", "cls": "hl-5"}, {"label": "Marker Purple", "cls": "hl-6"}, {"label": "Marker Teal", "cls": "hl-7"}, {"label": "Marker Red", "cls": "hl-8"}, {"label": "Neon Lemon", "cls": "hl-9"}, {"label": "Neon Magenta", "cls": "hl-10"}, {"label": "Neon Mint", "cls": "hl-11"}, {"label": "Neon Cyan", "cls": "hl-12"}, {"label": "Pastel Lemon", "cls": "hl-13"}, {"label": "Pastel Rose", "cls": "hl-14"}, {"label": "Pastel Mint", "cls": "hl-15"}, {"label": "Pastel Sky", "cls": "hl-16"}, {"label": "Pastel Peach", "cls": "hl-17"}, {"label": "Pastel Lilac", "cls": "hl-18"}, {"label": "Sunset", "cls": "hl-19"}, {"label": "Ocean", "cls": "hl-20"}, {"label": "Berry", "cls": "hl-21"}, {"label": "Citrus", "cls": "hl-22"}, {"label": "Midnight", "cls": "hl-23"}, {"label": "Espresso", "cls": "hl-24"}, {"label": "Slate", "cls": "hl-25"}]
def fmtApplyHighlight(cls):
    if typeof(canvas) == "undefined" or not canvas:
        return False
    sel = window.getSelection()
    if not sel.rangeCount or not canvas.contains(sel.anchorNode):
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
        if typeof(autoSaveCanvasContent) == "function":
            autoSaveCanvasContent()
        if typeof(syncTopBarWithSelection) == "function":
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
# ==========================================
# RAINBOW CHIPS (25 non-Keydown chips in the Highlight section!)
# Same split-button + popup architecture as the washes!
# ==========================================
var FMT_CHIP_STYLES = [{"label": "Orb Red", "cls": "gel-orb gel-r"}, {"label": "Orb Orange", "cls": "gel-orb gel-o"}, {"label": "Orb Yellow", "cls": "gel-orb gel-y"}, {"label": "Orb Lime", "cls": "gel-orb gel-lm"}, {"label": "Orb Green", "cls": "gel-orb gel-g"}, {"label": "Orb Aqua", "cls": "gel-orb gel-aq"}, {"label": "Orb Cyan", "cls": "gel-orb gel-c"}, {"label": "Orb Blue", "cls": "gel-orb gel-b"}, {"label": "Orb Violet", "cls": "gel-orb gel-v"}, {"label": "Orb Magenta", "cls": "gel-orb gel-mg"}, {"label": "Orb Pink", "cls": "gel-orb gel-p"}, {"label": "Orb Slate", "cls": "gel-orb gel-sl"}]
def fmtApplyChip(cls):
    if typeof(canvas) == "undefined" or not canvas:
        return False
    sel = window.getSelection()
    if not sel.rangeCount or not canvas.contains(sel.anchorNode):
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
        if typeof(autoSaveCanvasContent) == "function":
            autoSaveCanvasContent()
        if typeof(syncTopBarWithSelection) == "function":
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
    if grid and not grid.children.length:
        def each_item_2(item):
            btn = document.createElement("button")
            btn.type = "button"
            btn.className = "cp-swatch " + item.cls
            btn.title = item.label
            btn.textContent = "Aa"
            btn.setAttribute("data-chip-class", item.cls)
            grid.appendChild(btn)
        FMT_CHIP_STYLES.forEach(each_item_2)
    main = document.getElementById("cp-main-btn")
    if main:
        def on_mousedown_3(e):
            e.preventDefault()
        main.addEventListener("mousedown", on_mousedown_3)
        def on_click_47():
            playAeroClickSound(600, 0.08)
            fmtToggleChipPopup()
        main.addEventListener("click", on_click_47)
    chev = document.getElementById("cp-chevron-btn")
    if chev:
        def on_mousedown_4(e):
            e.preventDefault()
        chev.addEventListener("mousedown", on_mousedown_4)
        def on_click_48():
            playAeroClickSound(600, 0.08)
            fmtToggleChipPopup()
        chev.addEventListener("click", on_click_48)
    if grid:
        def on_mousedown_5(e):
            if e.target.closest and e.target.closest("[data-chip-class]"):
                e.preventDefault()
        grid.addEventListener("mousedown", on_mousedown_5)
        def on_click_49(e):
            btn = e.target.closest("[data-chip-class]") if e.target.closest else None
            if not btn:
                return
            playAeroClickSound(600, 0.08)
            fmtApplyChip(btn.getAttribute("data-chip-class"))
        grid.addEventListener("click", on_click_49)
    if not chipPopupWired:
        chipPopupWired = True
        def on_click_50(ev):
            pop = document.getElementById("cp-popup")
            m = document.getElementById("cp-main-btn")
            c = document.getElementById("cp-chevron-btn")
            if not pop or pop.hidden:
                return
            if pop.contains(ev.target):
                return
            if m and m.contains(ev.target) or c and c.contains(ev.target):
                return
            pop.hidden = True
        document.addEventListener("click", on_click_50)
        def on_keydown_2(ev):
            if ev.key == "Escape":
                const pop = document.getElementById("cp-popup")
                if pop:
                    pop.hidden = True
        document.addEventListener("keydown", on_keydown_2)
# ==========================================
# AQUA CHIPS (25 hand-tuned droplet pills in the Highlight section!)
# Same split-button + popup architecture as the rainbow chips!
# ==========================================
var FMT_AQUA_STYLES = [{"label": "Bubble Red", "cls": "gel-bubble-chip gel-chip-red"}, {"label": "Bubble Orange", "cls": "gel-bubble-chip gel-chip-orange"}, {"label": "Bubble Yellow", "cls": "gel-bubble-chip gel-chip-yellow"}, {"label": "Bubble Gold", "cls": "gel-bubble-chip gel-chip-gold"}, {"label": "Bubble Lime", "cls": "gel-bubble-chip gel-chip-lime"}, {"label": "Bubble Green", "cls": "gel-bubble-chip gel-chip-green"}, {"label": "Bubble Teal", "cls": "gel-bubble-chip gel-chip-teal"}, {"label": "Bubble Turquoise", "cls": "gel-bubble-chip gel-chip-turquoise"}, {"label": "Bubble Cyan", "cls": "gel-bubble-chip gel-chip-cyan"}, {"label": "Bubble Blue", "cls": "gel-bubble-chip gel-chip-blue"}, {"label": "Bubble Purple", "cls": "gel-bubble-chip gel-chip-purple"}, {"label": "Bubble Pink", "cls": "gel-bubble-chip gel-chip-pink"}, {"label": "Bubble White", "cls": "gel-bubble-chip gel-chip-white"}, {"label": "Bubble Fog", "cls": "gel-bubble-chip gel-chip-fog"}, {"label": "Bubble Slate", "cls": "gel-bubble-chip gel-chip-slate"}, {"label": "Bubble Black", "cls": "gel-bubble-chip gel-chip-black"}]
def fmtApplyAqua(cls):
    if typeof(canvas) == "undefined" or not canvas:
        return False
    sel = window.getSelection()
    if not sel.rangeCount or not canvas.contains(sel.anchorNode):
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
        if typeof(autoSaveCanvasContent) == "function":
            autoSaveCanvasContent()
        if typeof(syncTopBarWithSelection) == "function":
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
    if grid and not grid.children.length:
        def each_item_3(item):
            btn = document.createElement("button")
            btn.type = "button"
            btn.className = "aq-swatch " + item.cls
            btn.title = item.label
            btn.textContent = "Aa"
            btn.setAttribute("data-aqua-class", item.cls)
            grid.appendChild(btn)
        FMT_AQUA_STYLES.forEach(each_item_3)
    main = document.getElementById("aq-main-btn")
    if main:
        def on_mousedown_6(e):
            e.preventDefault()
        main.addEventListener("mousedown", on_mousedown_6)
        def on_click_51():
            playAeroClickSound(600, 0.08)
            fmtToggleAquaPopup()
        main.addEventListener("click", on_click_51)
    chev = document.getElementById("aq-chevron-btn")
    if chev:
        def on_mousedown_7(e):
            e.preventDefault()
        chev.addEventListener("mousedown", on_mousedown_7)
        def on_click_52():
            playAeroClickSound(600, 0.08)
            fmtToggleAquaPopup()
        chev.addEventListener("click", on_click_52)
    if grid:
        def on_mousedown_8(e):
            if e.target.closest and e.target.closest("[data-aqua-class]"):
                e.preventDefault()
        grid.addEventListener("mousedown", on_mousedown_8)
        def on_click_53(e):
            btn = e.target.closest("[data-aqua-class]") if e.target.closest else None
            if not btn:
                return
            playAeroClickSound(600, 0.08)
            fmtApplyAqua(btn.getAttribute("data-aqua-class"))
        grid.addEventListener("click", on_click_53)
    if not aquaPopupWired:
        aquaPopupWired = True
        def on_click_54(ev):
            pop = document.getElementById("aq-popup")
            m = document.getElementById("aq-main-btn")
            c = document.getElementById("aq-chevron-btn")
            if not pop or pop.hidden:
                return
            if pop.contains(ev.target):
                return
            if m and m.contains(ev.target) or c and c.contains(ev.target):
                return
            pop.hidden = True
        document.addEventListener("click", on_click_54)
        def on_keydown_3(ev):
            if ev.key == "Escape":
                const pop = document.getElementById("aq-popup")
                if pop:
                    pop.hidden = True
        document.addEventListener("keydown", on_keydown_3)
def fmtWireHighlighter():
    if fmtWireHighlighter._done:
        return
    fmtWireHighlighter._done = True
    grid = document.getElementById("hl-grid")
    if grid and not grid.children.length:
        def each_item_4(item):
            btn = document.createElement("button")
            btn.type = "button"
            btn.className = "hl-swatch " + item.cls
            btn.title = item.label
            btn.textContent = "Aa"
            btn.setAttribute("data-hl-class", item.cls)
            grid.appendChild(btn)
        FMT_HIGHLIGHT_STYLES.forEach(each_item_4)
    main = document.getElementById("hl-main-btn")
    if main:
        def on_mousedown_9(e):
            e.preventDefault()
        main.addEventListener("mousedown", on_mousedown_9)
        def on_click_55():
            playAeroClickSound(600, 0.08)
            fmtToggleHighlightPopup()
        main.addEventListener("click", on_click_55)
    chev = document.getElementById("hl-chevron-btn")
    if chev:
        def on_mousedown_10(e):
            e.preventDefault()
        chev.addEventListener("mousedown", on_mousedown_10)
        def on_click_56():
            playAeroClickSound(600, 0.08)
            fmtToggleHighlightPopup()
        chev.addEventListener("click", on_click_56)
    if grid:
        def on_mousedown_11(e):
            if e.target.closest and e.target.closest("[data-hl-class]"):
                e.preventDefault()
        grid.addEventListener("mousedown", on_mousedown_11)
        def on_click_57(e):
            btn = e.target.closest("[data-hl-class]") if e.target.closest else None
            if not btn:
                return
            playAeroClickSound(600, 0.08)
            fmtApplyHighlight(btn.getAttribute("data-hl-class"))
        grid.addEventListener("click", on_click_57)
    if not hlPopupWired:
        hlPopupWired = True
        def on_click_58(ev):
            pop = document.getElementById("hl-popup")
            m = document.getElementById("hl-main-btn")
            c = document.getElementById("hl-chevron-btn")
            if not pop or pop.hidden:
                return
            if pop.contains(ev.target):
                return
            if m and m.contains(ev.target) or c and c.contains(ev.target):
                return
            pop.hidden = True
        document.addEventListener("click", on_click_58)
        def on_keydown_4(ev):
            if ev.key == "Escape":
                const pop = document.getElementById("hl-popup")
                if pop:
                    pop.hidden = True
        document.addEventListener("keydown", on_keydown_4)
# --- EXIT FORMATTING (global!): Cmd/Ctrl+Shift+E hops out of the current
# style from ANY focus -- canvas, ribbon, or popup -- nodes untouched! ---
# --- Text selected? The escape button strips styles off the selection! ---
def fmtExitRemoveSelectedStyles():
    if typeof(canvas) == "undefined" or not canvas:
        return False
    selection = window.getSelection()
    if not selection.rangeCount or selection.isCollapsed:
        return False
    range = selection.getRangeAt(0)
    if not canvas.contains(range.commonAncestorContainer):
        return False
    SEL = "span[class],b,strong,i,em,u,s,strike,code,font,a"
    def nodeEl(n):
        if not n:
            return None
        return n.parentElement if n.nodeType == Node.TEXT_NODE else n
    found = []
    def each_n(n):
        el = nodeEl(n)
        while el and el != canvas and canvas.contains(el):
            if el.matches and el.matches(SEL):
                found.push(el)
            el = el.parentElement
    [selection.anchorNode, selection.focusNode].forEach(each_n)
    try:
        const host = range.commonAncestorContainer
        const scope = host if host and host.nodeType == 1 else host and host.parentElement
        if scope and scope.querySelectorAll:
            def each_el(el):
                inside = False
                try:
                    if typeof(range.intersectsNode) == "function":
                        inside = range.intersectsNode(el)
                    elif selection.containsNode:
                        inside = selection.containsNode(el, True)
                except Exception as e:
                    inside = False
                if inside:
                    found.push(el)
            Array.from(scope.querySelectorAll(SEL)).forEach(each_el)
    except Exception as e:
        pass
    uniq = []
    def each_el_2(el):
        if uniq.indexOf(el) == -1:
            uniq.push(el)
    found.forEach(each_el_2)
    def compare_a(a, b):
        return -1 if a.contains(b) else (1 if b.contains(a) else 0)
    uniq.sort(compare_a)
    saved = range.cloneRange()
    n = 0
    def each_el_3(el):
        if not el.isConnected or not canvas.contains(el) or el == canvas:
            return
        # Hands off applets + form fields: unwrap text styles only!
        try:
            if el.querySelector and el.querySelector("input,textarea,select,button,[contenteditable=\"false\"]"):
                return
        except Exception as e:
            pass
        if typeof(fmtUnwrapInline) == "function":
            fmtUnwrapInline(el)
            n += 1
    uniq.forEach(each_el_3)
    if not n:
        return False
    try:
        selection.removeAllRanges()
        selection.addRange(saved)
    except Exception as e:
        pass
    playAeroClickSound(450, 0.08)
    if typeof(autoSaveCanvasContent) == "function":
        autoSaveCanvasContent()
    if typeof(syncTopBarWithSelection) == "function":
        syncTopBarWithSelection()
    return True
def fmtExitFormattingNow():
    if typeof(canvas) == "undefined" or not canvas:
        return False
    selection = window.getSelection()
    if not selection.rangeCount:
        return False
    # Text selected? Strip its styles instead of hopping!
    if not selection.isCollapsed:
        return fmtExitRemoveSelectedStyles()
    n = selection.anchorNode
    if not n or not canvas.contains(n):
        return False
    if n.nodeType == 1 and regex(r"^(INPUT|TEXTAREA|SELECT|BUTTON)$", "").test(n.tagName):
        return False
    if n.parentElement and n.parentElement.closest and n.parentElement.closest("input,textarea,select,button"):
        return False
    el = n.parentElement if n.nodeType == Node.TEXT_NODE else n
    styled = el.closest("span[class],b,strong,i,em,u,s,strike,code,font,a") if el and el.closest and el != canvas else None
    if not styled or styled == canvas or not canvas.contains(styled):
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
    if not e or e.key != "E" and e.key != "e" or not e.shiftKey or not (e.metaKey or e.ctrlKey):
        return False
    if typeof(canvas) == "undefined" or not canvas:
        return False
    selection = window.getSelection()
    if not selection.rangeCount:
        return False
    def any_id(id):
        p = document.getElementById(id)
        if not p:
            return False
        if typeof(p.open) == "boolean":
            return not not p.open
        return not p.hidden
    def any_id_2(id):
        p = document.getElementById(id)
        return p and p.style.display != "none"
    popOpen = document.querySelector(".modal-blur-gate.active:not(#mobile-sidebar-shield)") or ["hl-popup", "style-picker-popup", "file-chip-popup", "help-deck-dialog"].some(any_id) or ["download-menu", "insert-menu-popup"].some(any_id_2)
    if popOpen:
        return False
    return fmtExitFormattingNow()
# --- BASIC INLINE STYLES (B/I/U/S!): selection wraps, collapsed caret
# gets a fresh element with the caret parked inside -- zero dependencies!
# Second press frees the NEXT letter: the word keeps its style!
# (Only a fresh empty tag gets removed outright!) ---
def fmtBasicTagMatches(el, tag):
    if not el or el.nodeType != 1:
        return False
    t = String(el.tagName or "").toUpperCase()
    if tag == "b":
        return t == "B" or t == "STRONG"
    if tag == "i":
        return t == "I" or t == "EM"
    if tag == "u":
        return t == "U"
    if tag == "s":
        return t == "S" or t == "STRIKE" or t == "DEL"
    return False
def fmtUnwrapInline(el):
    if not el or not el.parentNode:
        return
    parent = el.parentNode
    while el.firstChild:
        parent.insertBefore(el.firstChild, el)
    parent.removeChild(el)
    parent.normalize()
def fmtApplyBasicStyle(tag):
    if typeof(canvas) == "undefined" or not canvas:
        return False
    allowed = {"b": 1, "i": 1, "u": 1, "s": 1}
    tag = String(tag or "").toLowerCase()
    if not allowed[tag]:
        return False
    sel = window.getSelection()
    if not sel.rangeCount or not canvas.contains(sel.anchorNode):
        return False
    range = sel.getRangeAt(0)
    try:
        def fn_n(n):
            if not n:
                return None
            return n.parentElement if n.nodeType == Node.TEXT_NODE else n
        const nodeEl = fn_n
        # --- Collapsed: inside the style? Free the NEXT letter, keep the word! ---
        if range.collapsed:
            const here = nodeEl(sel.anchorNode)
            const wrap = here.closest("b,strong,i,em,u,s,strike,del") if here and here.closest and here != canvas else None
            let mine = wrap
            while mine and not fmtBasicTagMatches(mine, tag):
                mine = mine.parentElement.closest("b,strong,i,em,u,s,strike,del") if mine.parentElement and mine.parentElement.closest else None
            if mine and mine != canvas and canvas.contains(mine):
                # Fresh empty pending tag? Remove it outright!
                if (mine.textContent or "").replace(regex(r"[\s\u200B]", "g"), "") == "":
                    fmtUnwrapInline(mine)
                    if typeof(autoSaveCanvasContent) == "function":
                        autoSaveCanvasContent()
                    if typeof(syncTopBarWithSelection) == "function":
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
                if typeof(autoSaveCanvasContent) == "function":
                    autoSaveCanvasContent()
                if typeof(syncTopBarWithSelection) == "function":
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
            if typeof(autoSaveCanvasContent) == "function":
                autoSaveCanvasContent()
            if typeof(syncTopBarWithSelection) == "function":
                syncTopBarWithSelection()
            return True
        # --- Expanded: anchored inside the style? Unwrap it! ---
        def fn_2():
            a = nodeEl(sel.anchorNode)
            return a.closest("b,strong,i,em,u,s,strike,del") if a and a.closest else None
        const aWrapRaw = fn_2()
        def fn_3():
            f = nodeEl(sel.focusNode)
            return f.closest("b,strong,i,em,u,s,strike,del") if f and f.closest else None
        const fWrapRaw = fn_3()
        def fn_w(w):
            m = w
            while m and not fmtBasicTagMatches(m, tag):
                m = m.parentElement.closest("b,strong,i,em,u,s,strike,del") if m.parentElement and m.parentElement.closest else None
            return m if m and m != canvas and canvas.contains(m) else None
        const matchUp = fn_w
        const aMine = matchUp(aWrapRaw)
        const fMine = matchUp(fWrapRaw)
        if aMine or fMine:
            const saved = range.cloneRange()
            if aMine:
                fmtUnwrapInline(aMine)
            if fMine and fMine != aMine and fMine.isConnected:
                fmtUnwrapInline(fMine)
            try:
                const host = range.commonAncestorContainer
                const scope = host if host and host.nodeType == 1 else host and host.parentElement
                if scope and scope.querySelectorAll:
                    def each_x(x):
                        if not x.isConnected or not canvas.contains(x):
                            return
                        if not fmtBasicTagMatches(x, tag):
                            return
                        inside = False
                        try:
                            if typeof(range.intersectsNode) == "function":
                                inside = range.intersectsNode(x)
                            elif sel.containsNode:
                                inside = sel.containsNode(x, True)
                        except Exception as e:
                            inside = False
                        if inside:
                            fmtUnwrapInline(x)
                    Array.from(scope.querySelectorAll("b,strong,i,em,u,s,strike,del")).forEach(each_x)
            except Exception as e:
                pass
            try:
                sel.removeAllRanges()
                sel.addRange(saved)
            except Exception as e:
                pass
            if typeof(autoSaveCanvasContent) == "function":
                autoSaveCanvasContent()
            if typeof(syncTopBarWithSelection) == "function":
                syncTopBarWithSelection()
            return True
        const el = document.createElement(tag)
        el.appendChild(range.extractContents())
        range.insertNode(el)
        const reselected = document.createRange()
        reselected.selectNodeContents(el)
        sel.removeAllRanges()
        sel.addRange(reselected)
        if typeof(autoSaveCanvasContent) == "function":
            autoSaveCanvasContent()
        if typeof(syncTopBarWithSelection) == "function":
            syncTopBarWithSelection()
        return True
    except Exception as err:
        return False
def fmtWireExitAndBasic():
    if fmtWireExitAndBasic._done:
        return
    fmtWireExitAndBasic._done = True
    ids = [["fmt-exit-btn", None], ["fmt-bold-btn", "b"], ["fmt-italic-btn", "i"], ["fmt-underline-btn", "u"], ["fmt-strike-btn", "s"]]
    def each_pair(pair):
        btn = document.getElementById(pair[0])
        if not btn:
            return
        def on_mousedown_12(e):
            e.preventDefault()
        btn.addEventListener("mousedown", on_mousedown_12)
        def on_click_59():
            if not pair[1]:
                const pop = document.getElementById("hl-popup")
                if pop:
                    pop.hidden = True
                fmtExitFormattingNow()
            else:
                playAeroClickSound(600, 0.08)
                fmtApplyBasicStyle(pair[1])
        btn.addEventListener("click", on_click_59)
    ids.forEach(each_pair)
if typeof(canvas) != "undefined" and canvas:
    fmtWireHighlighter()
    fmtWireChips()
    fmtWireAqua()
    fmtWireExitAndBasic()
    def on_keydown_5(e):
        fmtExitFormatting(e)
    document.addEventListener("keydown", on_keydown_5)
    def on_domcontentloaded():
        fmtWireHighlighter()
        fmtWireChips()
        fmtWireExitAndBasic()
    document.addEventListener("DOMContentLoaded", on_domcontentloaded)
# ==========================================
# PORTED FROM DESKTOP: FORMAT SIDEBAR ENGINE
# (Main/Style/Doc groups + style inspector + page sizes!)
# ==========================================
def fmtResetColor(prop):
    if typeof(canvas) == "undefined" or not canvas:
        return 0
    sel = window.getSelection()
    if not sel.rangeCount or sel.isCollapsed:
        return 0
    range = sel.getRangeAt(0)
    if not canvas.contains(range.commonAncestorContainer):
        return 0
    container = range.commonAncestorContainer
    root = container.parentElement if container.nodeType == Node.TEXT_NODE else container
    scopeEl = root if root and canvas.contains(root) else canvas
    isText = prop == "foreColor"
    cssProp = "color" if isText else "background-color"
    cands = []
    if scopeEl.querySelectorAll:
        def each_el_4(el):
            cands.push(el)
        Array.from(scopeEl.querySelectorAll("font, span")).reverse().forEach(each_el_4)
    def each_el_5(el):
        if el.tagName == "FONT" or el.tagName == "SPAN":
            cands.push(el)
    fmtScopeChain(scopeEl).forEach(each_el_5)
    def fmt_each_touching_fn():
        return cands
    def fmt_each_touching_fn_el(el):
        touched = False
        if isText and el.tagName == "FONT" and el.hasAttribute and el.hasAttribute("color"):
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
    return fmtEachTouching(scopeEl, range, fmt_each_touching_fn, fmt_each_touching_fn_el, True)
# Show each reset button only while the caret sits under an explicit color!
# (Class-ruled chip colors and plain theme text have nothing to reset!)
def fmtUpdateResetButtons():
    if typeof(canvas) == "undefined" or not canvas:
        return
    textBtn = document.querySelector("#format-text-controls [data-reset-action=\"foreColor\"]")
    hlBtn = document.querySelector("#format-text-controls [data-reset-action=\"hiliteColor\"]")
    if not textBtn and not hlBtn:
        return
    sel = window.getSelection()
    anchorEl = None
    if sel.rangeCount:
        const a = sel.anchorNode
        if a and canvas.contains(a):
            anchorEl = a.parentElement if a.nodeType == Node.TEXT_NODE else a
    def hasExplicit(prop, isText):
        el = anchorEl
        while el and el != canvas and canvas.contains(el):
            if isText and el.tagName == "FONT":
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
    if textBtn:
        textBtn.style.display = "" if anchorEl and hasExplicit("color", True) else "none"
    if hlBtn:
        hlBtn.style.display = "" if anchorEl and hasExplicit("background-color", False) else "none"
# Align one selection's blocks (execCommand first, inline style fallback)!
var FMT_ALIGN_CMDS = {"left": "justifyLeft", "center": "justifyCenter", "right": "justifyRight", "justify": "justifyFull"}
def fmtAlignBlocks(align):
    if typeof(canvas) == "undefined" or not canvas:
        return
    cmd = FMT_ALIGN_CMDS[align]
    if not cmd:
        return
    if typeof(document.execCommand) == "function":
        try:
            canvas.focus()
            document.execCommand(cmd, False, None)
            if typeof(autoSaveCanvasContent) == "function":
                autoSaveCanvasContent()
            fmtSyncAlignButtons()
            return
        except Exception as e:
            pass
    sel = window.getSelection()
    if not sel.rangeCount or not canvas.contains(sel.anchorNode):
        return
    range = sel.getRangeAt(0)
    blocks = []
    def each_kid(kid):
        try:
            if range.intersectsNode(kid):
                blocks.push(kid)
        except Exception as e:
            pass
    Array.from(canvas.children).forEach(each_kid)
    if not blocks.length:
        const node = sel.anchorNode
        const el = node.parentElement if node.nodeType == Node.TEXT_NODE else node
        const block = fmtAlignScope(el) if el and el.closest else None
        if block and canvas.contains(block):
            blocks.push(block)
    def each_b(b):
        b.style.textAlign = align
    blocks.forEach(each_b)
    if typeof(autoSaveCanvasContent) == "function":
        autoSaveCanvasContent()
    fmtSyncAlignButtons()
# Indent is a real block indent: a left margin on the whole line (2.5rem a step, up to 8 steps),
# so wrapped lines stay indented and Keydown at the start of a line keeps working!
# dir is 1 / -1 (or 'in' / 'out' from the mobile toolbar). Outdent at step 0 also strips one old-style leading tab!
def fmtIndentBlocks(dir):
    if typeof(canvas) == "undefined" or not canvas:
        return
    if typeof(dir) == "string":
        dir = 1 if dir == "in" else -1
    sel = window.getSelection()
    if not sel.rangeCount or not canvas.contains(sel.anchorNode):
        return
    STEP = 2.5
    MAX = 8
    range = sel.getRangeAt(0)
    saved = {"a": sel.anchorNode, "ao": sel.anchorOffset, "f": sel.focusNode, "fo": sel.focusOffset}
    def isBlock(n):
        if n.nodeType != 1 or n.tagName == "BR":
            return False
        try:
            return String(window.getComputedStyle(n).display or "") != "inline"
        except Exception as e:
            return True
    # Text typed straight into the page (no line box yet) gets wrapped into its own line first
    def wrapRun(node):
        start = node
        while start.previousSibling and not isBlock(start.previousSibling) and start.previousSibling.nodeName != "BR":
            start = start.previousSibling
        div = document.createElement("div")
        canvas.insertBefore(div, start)
        n = start
        while n and not isBlock(n):
            const next = n.nextSibling
            div.appendChild(n)
            if n.nodeName == "BR":
                break
            n = next
        return div
    blocks = []
    def add(b):
        if regex(r"^(UL|OL)$", "").test(b.tagName):
            # in a list, each picked item indents on its own
            def keep_li(li):
                try:
                    return range.intersectsNode(li)
                except Exception as e:
                    return False
            const items = Array.from(b.children).filter(keep_li)
            def each_li(li):
                if blocks.indexOf(li) < 0:
                    blocks.push(li)
            (items if items.length else [b]).forEach(each_li)
        elif blocks.indexOf(b) < 0:
            blocks.push(b)
    def each_kid_2(kid):
        hit = False
        try:
            hit = range.intersectsNode(kid)
        except Exception as e:
            pass
        if not hit or not kid.parentNode:
            return
        if isBlock(kid):
            add(kid)
        elif kid.nodeValue.trim() != "" or kid.contains(saved.a) if kid.nodeType == 3 else kid.nodeName != "BR":
            add(wrapRun(kid))
    Array.from(canvas.childNodes).forEach(each_kid_2)
    if not blocks.length:
        const el = saved.a.parentElement if saved.a and saved.a.nodeType == 3 else saved.a
        const b = el.closest("li, div, p, h1, h2, h3, h4, blockquote") if el and el.closest else None
        if b and b != canvas and canvas.contains(b):
            blocks.push(b)
    def level(b):
        m = regex(r"^([\d.]+)r?em$", "").exec(b.style.marginLeft or "")
        return Math.round(parseFloat(m[1]) / STEP) if m else 0
    def each_b_2(b):
        was = level(b)
        if dir < 0 and was == 0:
            # an old-style indent (a typed tab at the start): take one away
            const walker = document.createTreeWalker(b, NodeFilter.SHOW_TEXT)
            let t = walker.nextNode()
            while t and t.nodeValue == "":
                t = walker.nextNode()
            if t and t.nodeValue.charAt(0) == "\t":
                t.nodeValue = t.nodeValue.substring(1)
                if saved.a == t:
                    saved.ao = Math.max(0, saved.ao - 1)
                if saved.f == t:
                    saved.fo = Math.max(0, saved.fo - 1)
            return
        n = Math.max(0, Math.min(MAX, was + (1 if dir > 0 else -1)))
        # rem, so a big heading lines up with the text around it
        b.style.marginLeft = n * STEP + "rem" if n else ""
        if not b.getAttribute("style"):
            b.removeAttribute("style")
    blocks.forEach(each_b_2)
    # put the selection back exactly where it was (wrapping a line can move it)
    try:
        if saved.a and canvas.contains(saved.a) and saved.f and canvas.contains(saved.f):
            sel.setBaseAndExtent(saved.a, saved.ao, saved.f, saved.fo)
    except Exception as e:
        pass
    if typeof(autoSaveCanvasContent) == "function":
        autoSaveCanvasContent()
# Nearest block-level box owns the line's alignment! Never guess tag names
# (closest('div,p,...') is blind to <center>, <section>, table cells, pasted
# markup!) -- ask layout: first non-inline ancestor-or-self wins!
def fmtAlignScope(el):
    node = el
    while node and typeof(canvas) != "undefined" and canvas and canvas.contains(node):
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
    return canvas if typeof(canvas) != "undefined" and canvas else None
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
            if node and typeof(canvas) != "undefined" and canvas and canvas.contains(node):
                align = "left"
                const el = node.parentElement if node.nodeType == Node.TEXT_NODE else node
                const scope = fmtAlignScope(el) or canvas if el and el.closest else canvas
                const computed = window.getComputedStyle(scope)
                const t = (computed and computed.textAlign or scope.style.textAlign or "").toLowerCase()
                if t == "center" or t == "-webkit-center":
                    align = "center"
                elif t == "right" or t == "end" or t == "-webkit-right":
                    align = "right"
                elif t == "justify":
                    align = "justify"
    except Exception as e:
        align = None
    if not align:
        return
    def each_btn_3(btn):
        if btn.getAttribute("data-align") == align:
            btn.classList.add("active")
        else:
            btn.classList.remove("active")
    bar.querySelectorAll("[data-align]").forEach(each_btn_3)
var FMT_WEIGHT_STEPS = ["300", "400", "500", "600", "700", "800", "900"]
# Wrap the selection (or park a collapsed caret) in a styled span!
def fmtWrapInline(prop, value):
    if typeof(canvas) == "undefined" or not canvas:
        return False
    sel = window.getSelection()
    if not sel.rangeCount or not canvas.contains(sel.anchorNode):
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
        if typeof(autoSaveCanvasContent) == "function":
            autoSaveCanvasContent()
        if typeof(syncTopBarWithSelection) == "function":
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
    if FMT_WEIGHT_STEPS.indexOf(v) == -1:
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
var FMT_DEFAULT_STYLES = [{"label": "Orb Yellow", "cls": "gel-orb gel-y"}, {"label": "Orb Red", "cls": "gel-orb gel-r"}, {"label": "Orb Green", "cls": "gel-orb gel-g"}, {"label": "Orb Cyan", "cls": "gel-orb gel-c"}, {"label": "Orb Blue", "cls": "gel-orb gel-b"}, {"label": "Orb Violet", "cls": "gel-orb gel-v"}, {"label": "Orb Pink", "cls": "gel-orb gel-p"}, {"label": "Orb Orange", "cls": "gel-orb gel-o"}, {"label": "Orb Magenta", "cls": "gel-orb gel-mg"}, {"label": "Orb Lime", "cls": "gel-orb gel-lm"}, {"label": "Orb Aqua", "cls": "gel-orb gel-aq"}, {"label": "Orb Slate", "cls": "gel-orb gel-sl"}, {"label": "Spark Text", "cls": "spark-text"}, {"label": "Green Flash", "cls": "gel-green-flash"}, {"label": "Liquid Underline", "cls": "liquid-underline"}, {"label": "Glossy Border", "cls": "glossy-border-badge"}, {"label": "Cyber Spark", "cls": "cyber-glow-spark"}, {"label": "Liquid Glow", "cls": "liquid-text-glow"}, {"label": "Mirror Block", "cls": "reflected-text-block"}, {"label": "Embossed Glass", "cls": "embossed-glass-text"}, {"label": "Wave Text", "cls": "kinetic-wave-text"}, {"label": "Tag Amber", "cls": "aero-tag-chip tag-chip-a"}, {"label": "Tag Green", "cls": "aero-tag-chip tag-chip-g"}, {"label": "Tag Orange", "cls": "aero-tag-chip tag-chip-o"}, {"label": "Tag Red", "cls": "aero-tag-chip tag-chip-r"}, {"label": "Tag Purple", "cls": "aero-tag-chip tag-chip-pr"}, {"label": "Tag Pink", "cls": "aero-tag-chip tag-chip-pk"}, {"label": "Tag Yellow", "cls": "aero-tag-chip tag-chip-y"}, {"label": "Tag Slate", "cls": "aero-tag-chip tag-chip-sl"}, {"label": "Bubble Cyan", "cls": "gel-bubble-chip gel-chip-cyan"}, {"label": "Bubble Orange", "cls": "gel-bubble-chip gel-chip-orange"}, {"label": "Bubble Green", "cls": "gel-bubble-chip gel-chip-green"}, {"label": "Bubble Red", "cls": "gel-bubble-chip gel-chip-red"}, {"label": "Bubble Purple", "cls": "gel-bubble-chip gel-chip-purple"}, {"label": "Bubble Pink", "cls": "gel-bubble-chip gel-chip-pink"}, {"label": "Bubble Yellow", "cls": "gel-bubble-chip gel-chip-yellow"}, {"label": "Bubble Blue", "cls": "gel-bubble-chip gel-chip-blue"}, {"label": "Bubble Lime", "cls": "gel-bubble-chip gel-chip-lime"}, {"label": "Bubble Teal", "cls": "gel-bubble-chip gel-chip-teal"}, {"label": "Bubble Gold", "cls": "gel-bubble-chip gel-chip-gold"}, {"label": "Bubble Slate", "cls": "gel-bubble-chip gel-chip-slate"}, {"label": "Bubble White", "cls": "gel-bubble-chip gel-chip-white"}, {"label": "Bubble Black", "cls": "gel-bubble-chip gel-chip-black"}, {"label": "Bubble Fog", "cls": "gel-bubble-chip gel-chip-fog"}, {"label": "Bubble Turquoise", "cls": "gel-bubble-chip gel-chip-turquoise"}, {"label": "Mercury Pearl", "cls": "effect-mercury-pearl"}, {"label": "Prism Refract", "cls": "effect-prism-refract"}, {"label": "Screen Cavity", "cls": "effect-screen-cavity"}, {"label": "Sunlight Ray", "cls": "effect-sunlight-ray"}, {"label": "Abyssal Plate", "cls": "effect-abyssal-plate"}, {"label": "Metallic Mesh", "cls": "effect-metallic-mesh"}, {"label": "Fluid Expand", "cls": "effect-fluid-expand"}, {"label": "Metric Cavity", "cls": "effect-metric-cavity"}, {"label": "Pearl Orb", "cls": "effect-pearl-orb"}, {"label": "Lens Flare", "cls": "effect-lens-flare"}, {"label": "Waterdrop Chip", "cls": "gel-chip-waterdrop"}, {"label": "Solarflare Chip", "cls": "gel-chip-solarflare"}, {"label": "Aurorawave Chip", "cls": "gel-chip-aurorawave"}, {"label": "Glass Stamp", "cls": "applet-glass-stamp"}, {"label": "Drop Shadow", "cls": "effect-drop-shadow-window"}, {"label": "Glow Tube", "cls": "effect-glow-tube"}, {"label": "Hardware Bevel", "cls": "effect-hardware-bevel"}, {"label": "Screen Segment", "cls": "effect-screen-segment"}, {"label": "Gel Capsule", "cls": "effect-gel-capsule"}, {"label": "Fluid Orbit", "cls": "effect-fluid-orbit"}, {"label": "X-Ray Glass", "cls": "effect-xray-glass"}, {"label": "Waveform Line", "cls": "effect-waveform-line"}, {"label": "Plasma Gel", "cls": "effect-plasma-gel"}, {"label": "Water Bubble", "cls": "effect-water-bubble"}, {"label": "Glow Tracer", "cls": "effect-glow-tracer"}, {"label": "Shimmer Title", "cls": "effect-shimmer-title"}, {"label": "Tinted Lens", "cls": "effect-tinted-lens"}, {"label": "Audio Loop", "cls": "effect-audio-stream-loop"}, {"label": "Biogel Capsule", "cls": "effect-biogel-capsule"}, {"label": "Neon Ribbon", "cls": "effect-neon-ribbon"}, {"label": "Droplet Amber", "cls": "droplet-amber"}, {"label": "Droplet Crimson", "cls": "droplet-crimson"}, {"label": "Droplet Fuchsia", "cls": "droplet-fuchsia"}, {"label": "Droplet Amethyst", "cls": "droplet-amethyst"}, {"label": "Droplet Tangerine", "cls": "droplet-tangerine"}, {"label": "Droplet Slate", "cls": "droplet-slate"}, {"label": "Plasma Cyan", "cls": "megachip-plasma plasma-cyan"}, {"label": "Plasma Orange", "cls": "megachip-plasma plasma-orange"}, {"label": "Plasma Crimson", "cls": "megachip-plasma plasma-crimson"}, {"label": "Plasma Lime", "cls": "megachip-plasma plasma-lime"}, {"label": "Bracket Blue", "cls": "megachip-glass-bracket bracket-blue"}, {"label": "Bracket Amethyst", "cls": "megachip-glass-bracket bracket-amethyst"}, {"label": "Bracket Fuchsia", "cls": "megachip-glass-bracket bracket-fuchsia"}, {"label": "Bracket Amber", "cls": "megachip-glass-bracket bracket-amber"}, {"label": "Badge Sky", "cls": "aero-glass-badge-chip badge-frame-sky"}, {"label": "Badge Emerald", "cls": "aero-glass-badge-chip badge-frame-emerald"}, {"label": "Badge Orange", "cls": "aero-glass-badge-chip badge-frame-orange"}, {"label": "Badge Crimson", "cls": "aero-glass-badge-chip badge-frame-crimson"}, {"label": "Badge Amethyst", "cls": "aero-glass-badge-chip badge-frame-amethyst"}, {"label": "Badge Gold", "cls": "aero-glass-badge-chip badge-frame-gold"}, {"label": "Swayed Sky", "cls": "gel-chip-swayed swayed-sky"}, {"label": "Swayed Emerald", "cls": "gel-chip-swayed swayed-emerald"}, {"label": "Swayed Orange", "cls": "gel-chip-swayed swayed-orange"}, {"label": "Swayed Amethyst", "cls": "gel-chip-swayed swayed-amethyst"}, {"label": "Pill Sky", "cls": "gel-chip-pill-variant pill-sky"}, {"label": "Pill Emerald", "cls": "gel-chip-pill-variant pill-emerald"}, {"label": "Pill Orange", "cls": "gel-chip-pill-variant pill-orange"}, {"label": "Pill Amethyst", "cls": "gel-chip-pill-variant pill-amethyst"}, {"label": "Pastel Yellow", "cls": "gel-chip-pastel pastel-yellow"}, {"label": "Pastel Blue", "cls": "gel-chip-pastel pastel-blue"}, {"label": "Pastel Green", "cls": "gel-chip-pastel pastel-green"}, {"label": "Pastel Pink", "cls": "gel-chip-pastel pastel-pink"}, {"label": "Pastel Purple", "cls": "gel-chip-pastel pastel-purple"}, {"label": "Pastel Orange", "cls": "gel-chip-pastel pastel-orange"}, {"label": "Ribbon Tangerine", "cls": "gel-chip-droplet-ribbon droplet-ribbon-tangerine"}, {"label": "Ribbon Citrus", "cls": "gel-chip-droplet-ribbon droplet-ribbon-citrus"}, {"label": "Ribbon Emerald", "cls": "gel-chip-droplet-ribbon droplet-ribbon-emerald"}, {"label": "Ribbon Sapphire", "cls": "gel-chip-droplet-ribbon droplet-ribbon-sapphire"}, {"label": "Ribbon Amethyst", "cls": "gel-chip-droplet-ribbon droplet-ribbon-amethyst"}, {"label": "Ribbon Fuchsia", "cls": "gel-chip-droplet-ribbon droplet-ribbon-fuchsia"}, {"label": "Ribbon Crimson", "cls": "gel-chip-droplet-ribbon droplet-ribbon-crimson"}, {"label": "Ribbon Slate", "cls": "gel-chip-droplet-ribbon droplet-ribbon-slate"}, {"label": "Heading 1", "cls": "header-1"}, {"label": "Heading 2", "cls": "header-2"}, {"label": "Heading 3", "cls": "header-3"}, {"label": "Blockquote", "cls": "blockquote-list"}, {"label": "Bullet List", "cls": "bulleted-list"}, {"label": "Mega Header", "cls": "mega-header"}, {"label": "Code Function", "cls": "dev-chip-function"}, {"label": "Code Variable", "cls": "dev-chip-variable"}, {"label": "Code String", "cls": "dev-chip-string"}, {"label": "Radar Sweep", "cls": "av-chip-radar-sweep"}, {"label": "AV Heading", "cls": "av-chip-heading"}, {"label": "Altimeter", "cls": "av-chip-altimeter"}, {"label": "Folder Tab", "cls": "jr-folder-tab"}]
# Every extension style that EXISTS, live from the Keydown style packs!
def fmtExtensionVariants():
    out = []
    try:
        const M = window.KeydownPacks
        if not M or not M.catalog or typeof(M.installed) != "function":
            return out
        const installed = M.installed()
        def each_ext(ext):
            if ext.category != "styles":
                return
            isIn = installed.indexOf(ext.id) != -1
            variants = []
            if ext.kind == "style-pack" and Array.isArray(ext.styles):
                variants = ext.styles
            elif ext.kind == "toolbar-style" and ext.toolbarClass:
                variants = [{"name": ext.name, "className": ext.toolbarClass}]
            def each_v(v):
                if v and v.className:
                    out.push({"label": (v.name or v.className) + " · " + ext.name, "cls": v.className, "extId": ext.id, "installed": isIn})
            variants.forEach(each_v)
        M.catalog.forEach(each_ext)
    except Exception as e:
        pass
    return out
# One shared apply path (the style packs own it; local fallback if missing)!
# Set when a collapsed insert parks the caret on purpose: rescue must NOT
# yank it back to the old offset (that lands AFTER the fresh style)!
var fmtParkedCaret = False
def fmtApplyPickerClass(cls):
    try:
        if typeof(canvas) == "undefined" or not canvas:
            return False
        const sel = window.getSelection()
        if not sel.rangeCount or not canvas.contains(sel.anchorNode):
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
                if typeof(autoSaveCanvasContent) == "function":
                    autoSaveCanvasContent()
                if typeof(syncTopBarWithSelection) == "function":
                    syncTopBarWithSelection()
                return True
            except Exception as e:
                return False
        const M = window.KeydownPacks
        if M and typeof(M.apply) == "function":
            M.apply(cls)
            return True
    except Exception as e:
        pass
    try:
        if typeof(canvas) == "undefined" or not canvas:
            return False
        const sel = window.getSelection()
        if not sel.rangeCount or sel.isCollapsed or not canvas.contains(sel.anchorNode):
            return False
        const range = sel.getRangeAt(0)
        const span = document.createElement("span")
        span.className = cls
        span.setAttribute("spellcheck", "false")
        span.appendChild(range.extractContents())
        range.insertNode(span)
        if typeof(autoSaveCanvasContent) == "function":
            autoSaveCanvasContent()
        return True
    except Exception as e:
        return False
var FMT_PICKER_VIEW_KEY = "bitbook_picker_view"
var fmtPickerTab = "default"
var fmtPickerView = "list"
try:
    const pv = localStorage.getItem(FMT_PICKER_VIEW_KEY)
    if pv == "mini" or pv == "list":
        fmtPickerView = pv
except Exception as e:
    pass
def fmtRenderStylePicker():
    popup = document.getElementById("style-picker-popup")
    list = document.getElementById("style-picker-list")
    if not popup or not list:
        return
    tabs = document.getElementById("style-picker-tabs")
    if tabs:
        def each_btn_4(btn):
            if btn.getAttribute("data-picker-tab") == fmtPickerTab:
                btn.classList.add("active")
            else:
                btn.classList.remove("active")
        tabs.querySelectorAll("[data-picker-tab]").forEach(each_btn_4)
    views = popup.querySelectorAll("[data-picker-view]") if popup.querySelectorAll else []
    def each_btn_5(btn):
        if btn.getAttribute("data-picker-view") == fmtPickerView:
            btn.classList.add("active")
        else:
            btn.classList.remove("active")
    Array.from(views).forEach(each_btn_5)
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
    def each_item_5(item):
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
            nm.textContent = item.label + (" (Get)" if item.extId and not item.installed else "")
            btn.appendChild(sw)
            btn.appendChild(nm)
            list.appendChild(btn)
    items.forEach(each_item_5)
def fmtOpenStylePicker(kind):
    fmtPickerTab = "ext" if kind == "ext" else "default"
    popup = document.getElementById("style-picker-popup")
    if not popup:
        return
    popup.removeAttribute("hidden")
    fmtRenderStylePicker()
def fmtToggleStylePicker(kind):
    popup = document.getElementById("style-picker-popup")
    if not popup:
        return
    want = "ext" if kind == "ext" else "default"
    if not popup.hasAttribute("hidden") and fmtPickerTab == want:
        popup.setAttribute("hidden", "")
        return
    fmtOpenStylePicker(want)
def fmtWireStylePicker():
    group = document.getElementById("format-group-style")
    if group and not group._fmtMouseWired:
        group._fmtMouseWired = True
        def on_mousedown_13(e):
            if e.target.closest and e.target.closest("button"):
                e.preventDefault()
        group.addEventListener("mousedown", on_mousedown_13)
    add = document.getElementById("style-add-btn")
    if add and not add._fmtPickerWired:
        add._fmtPickerWired = True
        def on_click_60():
            playAeroClickSound(600, 0.08)
            fmtToggleStylePicker("default")
        add.addEventListener("click", on_click_60)
    x = document.getElementById("style-picker-x")
    if x and not x._fmtPickerWired:
        x._fmtPickerWired = True
        def on_click_61():
            const popup = document.getElementById("style-picker-popup")
            if popup:
                popup.setAttribute("hidden", "")
        x.addEventListener("click", on_click_61)
    list = document.getElementById("style-picker-list")
    if list and not list._fmtPickerWired:
        list._fmtPickerWired = True
        def on_click_62(e):
            btn = e.target.closest("[data-picker-class]") if e.target.closest else None
            if not btn:
                return
            playAeroClickSound(600, 0.08)
            cls = btn.getAttribute("data-picker-class")
            extId = btn.getAttribute("data-picker-ext")
            try:
                const M = window.KeydownPacks
                if extId and M and typeof(M.installed) == "function" and typeof(M.install) == "function":
                    if M.installed().indexOf(extId) == -1:
                        M.install(extId)
                        fmtRenderStylePicker()
            except Exception as err:
                pass
            if typeof(fmtRescueSelection) == "function":
                def fmt_rescue_selection_fn():
                    fmtApplyPickerClass(cls)
                fmtRescueSelection(fmt_rescue_selection_fn)
            else:
                fmtApplyPickerClass(cls)
        list.addEventListener("click", on_click_62)
    tabs = document.getElementById("style-picker-tabs")
    if tabs and not tabs._fmtPickerWired:
        tabs._fmtPickerWired = True
        def on_click_63(e):
            btn = e.target.closest("[data-picker-tab]") if e.target.closest else None
            if not btn:
                return
            playAeroClickSound(600, 0.08)
            fmtPickerTab = "ext" if btn.getAttribute("data-picker-tab") == "ext" else "default"
            fmtRenderStylePicker()
        tabs.addEventListener("click", on_click_63)
    popup = document.getElementById("style-picker-popup")
    if popup and not popup._fmtViewWired:
        popup._fmtViewWired = True
        def on_click_64(e):
            btn = e.target.closest("[data-picker-view]") if e.target.closest else None
            if not btn:
                return
            playAeroClickSound(600, 0.08)
            fmtPickerView = "mini" if btn.getAttribute("data-picker-view") == "mini" else "list"
            try:
                localStorage.setItem(FMT_PICKER_VIEW_KEY, fmtPickerView)
            except Exception as err:
                pass
            fmtRenderStylePicker()
        popup.addEventListener("click", on_click_64)
# ==========================================
# FORMAT SIDEBAR GROUPS + DOCUMENT PAGE SIZE
# (Note size rides along inside every .KN snapshot!)
# ==========================================
var FMT_GROUP_KEY = "bitbook_format_group"
var KD_PAGE_SIZE_KEY = "bitbook_note_size"
var KD_PAGE_ORIENT_KEY = "bitbook_note_orientation"
var KD_PAGE_SIZES = [{"id": "kd", "name": "KD Note", "hint": "current canvas size"}, {"id": "a4", "name": "A4", "w": 794, "h": 1123}, {"id": "a5", "name": "A5", "w": 559, "h": 794}, {"id": "a3", "name": "A3", "w": 1123, "h": 1587}, {"id": "letter", "name": "Letter", "w": 816, "h": 1056}, {"id": "legal", "name": "Legal", "w": 816, "h": 1344}]
var kdPageSizeId = "kd"
var kdPageOrient = "portrait"
var KD_DOC_PASSWORD_KEY = "bitbook_note_password"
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
    h1 = Math.imul(h1 ^ h1 >>> 16, 2246822507) ^ Math.imul(h2 ^ h2 >>> 13, 3266489909)
    h2 = Math.imul(h2 ^ h2 >>> 16, 2246822507) ^ Math.imul(h1 ^ h1 >>> 13, 3266489909)
    return ("00000000" + (h2 >>> 0).toString(16)).slice(-8) + ("00000000" + (h1 >>> 0).toString(16)).slice(-8)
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
try:
    const sid = localStorage.getItem(KD_PAGE_SIZE_KEY)
    def any_s(s):
        return s.id == sid
    if sid and KD_PAGE_SIZES.some(any_s):
        kdPageSizeId = sid
    const so = localStorage.getItem(KD_PAGE_ORIENT_KEY)
    if so == "landscape" or so == "portrait":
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
    return Math.max(def_.w, def_.h) if kdPageOrient == "landscape" else Math.min(def_.w, def_.h)
# Effective canvas height: fixed sizes use their page height, KD starts extended!
def kdPageHeight():
    def_ = kdPageSizeDef(kdPageSizeId)
    if not def_.h:
        return 1123
    return Math.min(def_.w, def_.h) if kdPageOrient == "landscape" else Math.max(def_.w, def_.h)
def kdApplyPageSize():
    try:
        if typeof(canvasViewport) != "undefined" and canvasViewport:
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
    kdPageOrient = "landscape" if o == "landscape" else "portrait"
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
        def each_def(def_):
            btn = document.createElement("button")
            btn.type = "button"
            btn.className = "format-page-row" + (" active" if def_.id == kdPageSizeId else "")
            btn.setAttribute("data-page-size", def_.id)
            btn.textContent = def_.name
            box.appendChild(btn)
        KD_PAGE_SIZES.forEach(each_def)
    pwBox = document.getElementById("format-doc-password")
    if pwBox and document.activeElement != pwBox:
        pwBox.placeholder = "Protected - clear to unlock" if kdDocPasswordHash else "Set a password..."
    orow = document.getElementById("format-orient-row")
    if orow:
        def each_btn_6(btn):
            if btn.getAttribute("data-orient") == kdPageOrient:
                btn.classList.add("active")
            else:
                btn.classList.remove("active")
        orow.querySelectorAll("[data-orient]").forEach(each_btn_6)
var FMT_GROUPS = ["main", "style", "doc"]
def fmtStoredGroup():
    try:
        const g = localStorage.getItem(FMT_GROUP_KEY)
        if FMT_GROUPS.indexOf(g) != -1:
            return g
    except Exception as e:
        pass
    return "main"
def fmtSetGroup(g, silent):
    if FMT_GROUPS.indexOf(g) == -1:
        g = "main"
    try:
        localStorage.setItem(FMT_GROUP_KEY, g)
    except Exception as e:
        pass
    if not silent:
        playAeroClickSound(600, 0.08)
    def each_btn_7(btn):
        if btn.getAttribute("data-fmt-group") == g:
            btn.classList.add("active")
        else:
            btn.classList.remove("active")
    document.querySelectorAll("[data-fmt-group]").forEach(each_btn_7)
    panes = [["format-group-main", "main"], ["format-group-style", "style"], ["format-group-document", "doc"]]
    def each_pair_2(pair):
        el = document.getElementById(pair[0])
        if not el:
            return
        if g == pair[1]:
            el.removeAttribute("hidden")
            if pair[1] == "doc":
                kdRenderDocSettings()
        else:
            el.setAttribute("hidden", "")
    panes.forEach(each_pair_2)
def fmtWireDocSettings():
    seg = document.querySelector(".format-segmented")
    if seg and not seg._fmtGroupWired:
        seg._fmtGroupWired = True
        def on_click_65(e):
            btn = e.target.closest("[data-fmt-group]") if e.target.closest else None
            if not btn:
                return
            fmtSetGroup(btn.getAttribute("data-fmt-group"))
        seg.addEventListener("click", on_click_65)
    box = document.getElementById("format-page-sizes")
    if box and not box._fmtSizeWired:
        box._fmtSizeWired = True
        def on_click_66(e):
            btn = e.target.closest("[data-page-size]") if e.target.closest else None
            if not btn:
                return
            kdSetPageSize(btn.getAttribute("data-page-size"))
        box.addEventListener("click", on_click_66)
    pwBox = document.getElementById("format-doc-password")
    if pwBox and not pwBox._fmtPasswordWired:
        pwBox._fmtPasswordWired = True
        def on_input_4():
            kdSetDocPassword(pwBox.value)
        pwBox.addEventListener("input", on_input_4)
    orow = document.getElementById("format-orient-row")
    if orow and not orow._fmtOrientWired:
        orow._fmtOrientWired = True
        def on_click_67(e):
            btn = e.target.closest("[data-orient]") if e.target.closest else None
            if not btn:
                return
            kdSetOrient(btn.getAttribute("data-orient"))
        orow.addEventListener("click", on_click_67)
# ==========================================
# PART 14: RIGHT FORMAT SIDEBAR (REMOVE FORMATTING)
# Buttons act on the text selection when one exists inside the canvas,
# otherwise they act on the whole document. The scope hint says which!
# ==========================================
var fmtWired = False
var FMT_HIGHLIGHT_SEL = ".gel-orb, .gel-bubble-chip, .aero-tag-chip, .aero-glass-badge-chip, " + "span[class*=\"gel-chip-\"], span[class*=\"megachip-\"], span[class*=\"droplet-\"]"
var FMT_EFFECT_SEL = ".spark-text, .liquid-underline, .glossy-border-badge, .cyber-glow-spark, " + ".liquid-text-glow, .aqua-bubble-text, .reflected-text-block, .embossed-glass-text, " + ".kinetic-wave-text, span[class*=\"effect-\"], span[class*=\"mkt-\"], span[class*=\"orange-hl-\"], " + "span[class*=\"dev-chip-\"], span[class*=\"av-chip-\"], span[class*=\"jr-chip-\"]"
var FMT_INLINE_TAGS = "b, strong, i, em, u, strike, s, font"
# The live range when text is selected, else a range over the whole canvas!
def fmtScopeRange():
    sel = window.getSelection()
    if sel.rangeCount:
        const r = sel.getRangeAt(0)
        if not sel.isCollapsed and canvas.contains(r.commonAncestorContainer):
            return {"range": r, "whole": False}
    full = document.createRange()
    full.selectNodeContents(canvas)
    return {"range": full, "whole": True}
def fmtScopeEl(scope):
    container = scope.range.commonAncestorContainer
    root = container.parentElement if container.nodeType == Node.TEXT_NODE else container
    return root if root and canvas.contains(root) else canvas
def fmtUpdateScopeHint():
    hint = document.getElementById("format-scope-hint")
    if not hint or typeof(canvas) == "undefined" or not canvas:
        return
    hint.textContent = "Scope: Note" if fmtScopeRange().whole else "Scope: Selection"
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
        if el.hasAttribute and el.hasAttribute("style") and not (el.getAttribute("style") or "").trim():
            el.removeAttribute("style")
    except Exception as e:
        pass
    if not el.attributes.length:
        fmtUnwrap(el)
# Self + every ancestor up to the canvas — nested styles hide up there!
def fmtScopeChain(scopeEl):
    chain = [scopeEl]
    p = scopeEl.parentElement
    while p and (typeof(canvas) == "undefined" or not canvas or canvas.contains(p)):
        chain.push(p)
        p = p.parentElement
    return chain
# One shared, mutation-proof sweep: snapshot candidates + the original range
# ONCE, then test each candidate against the snapshot (never live nodes)!
def fmtEachTouching(scopeEl, range, collect, fn, strict):
    cac = range.commonAncestorContainer
    cacPar = cac.parentElement if cac.nodeType == Node.TEXT_NODE and cac.parentElement else None
    root = None
    snap = None
    try:
        const node = cac
        const el = node.parentElement if node.nodeType == Node.TEXT_NODE else node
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
    def owned(el):
        if not el or el == cac:
            return True
        if cacPar:
            if el == cacPar:
                return True
            try:
                return cacPar.contains(el) and el != cacPar
            except Exception as e:
                return False
        try:
            return not not (cac.contains and cac.contains(el))
        except Exception as e:
            return False
    def touches(el):
        # Strict mode (property stripping) skips ancestor context; unwrap
        # mode keeps it — matching wrappers ARE the style being removed!
        if strict and not owned(el):
            return False
        if snap and root:
            try:
                const r = document.createRange()
                r.selectNodeContents(root)
                r.setEnd(el, 0)
                const s = r.toString().length
                const e = s + (el.textContent or "").length
                return s < snap.e and e > snap.s
            except Exception as err:
                return False
        try:
            return range.intersectsNode(el)
        except Exception as err:
            return False
    cands = collect()
    count = 0
    def each_el_6(el):
        if not el or el.isConnected == False:
            return
        if touches(el) and fn(el):
            count += 1
    cands.forEach(each_el_6)
    return count
# Unwrap every matching element touched by the scope (self included)!
def fmtStripInScope(selector):
    if typeof(canvas) == "undefined" or not canvas:
        return 0
    scope = fmtScopeRange()
    scopeEl = fmtScopeEl(scope)
    descs = Array.from(scopeEl.querySelectorAll(selector)).reverse() if scopeEl.querySelectorAll else []
    def keep_el(el):
        if not el.matches:
            return False
        try:
            return el.matches(selector)
        except Exception as e:
            return False
    chain = fmtScopeChain(scopeEl).filter(keep_el)
    def fmt_each_touching_fn_2():
        return descs.concat(chain)
    def fmt_each_touching_fn_el_2(el):
        fmtUnwrap(el)
        return True
    return fmtEachTouching(scopeEl, scope.range, fmt_each_touching_fn_2, fmt_each_touching_fn_el_2, False)
# Run an execCommand across the scope, restoring the caret afterwards!
# Manual fallback when execCommand is missing: unwrap the tag itself!
def fmtUnwrapTagsInScope(tagList):
    if typeof(canvas) == "undefined" or not canvas:
        return 0
    scope = fmtScopeRange()
    scopeEl = fmtScopeEl(scope)
    count = 0
    def map_s(s):
        return s.trim().toUpperCase()
    tags = tagList.split(",").map(map_s)
    walker = document.createTreeWalker(scopeEl, NodeFilter.SHOW_ELEMENT)
    found = []
    let n
    while (n := walker.nextNode()):
        if tags.indexOf(n.tagName) != -1:
            found.push(n)
    found.reverse()
    def each_el_7(el):
        if tags.indexOf(el.tagName) != -1 and found.indexOf(el) == -1:
            found.push(el)
    fmtScopeChain(scopeEl).forEach(each_el_7)
    def fmt_each_touching_fn_3():
        return found
    def fmt_each_touching_fn_el_3(el):
        fmtUnwrap(el)
        return True
    return fmtEachTouching(scopeEl, scope.range, fmt_each_touching_fn_3, fmt_each_touching_fn_el_3, False)
var FMT_STYLE_TAGS = ["B", "STRONG", "I", "EM", "U", "STRIKE", "S", "A", "CODE"]
var FMT_STYLE_SPAN_SEL = FMT_HIGHLIGHT_SEL + ", " + FMT_EFFECT_SEL + ", span[class*=\"orange-hl-\"], span[class*=\"green-hl-\"], span[class*=\"blue-hl-\"], span[class*=\"pool-hl-\"], span[class*=\"mkt-cp-\"], span[class*=\"bcp-\"], span[class*=\"pill-hl-\"], span[class*=\"hl-\"], span[class*=\"cp-\"], span[class*=\"aq-\"]"
def fn_v_gse7(v):
    return v == "bold" or v == "bolder" or parseInt(v, 10) >= 600
def fn_v_gse7_2(v):
    return v == "italic" or v == "oblique"
def fn_v_gse7_3(v):
    return not not (v or "").trim()
def fn_v_gse7_4(v):
    return (v or "").indexOf("underline") != -1
def fn_v_gse7_5(v):
    return (v or "").indexOf("line-through") != -1
var FMT_INLINE_PROPS = [{"prop": "fontWeight", "cssProp": "font-weight", "css": "bold", "label": "Bold", "test": fn_v_gse7}, {"prop": "fontStyle", "cssProp": "font-style", "css": "italic", "label": "Italic", "test": fn_v_gse7_2}, {"prop": "fontSize", "cssProp": "font-size", "css": "18px", "label": "Size", "test": fn_v_gse7_3}, {"prop": "textDecoration", "cssProp": "text-decoration", "css": "underline", "label": "Underline", "test": fn_v_gse7_4}, {"prop": "textDecoration", "cssProp": "text-decoration", "css": "line-through", "label": "Strikethrough", "test": fn_v_gse7_5}]
def fmtCheckInline(el, consider):
    if not el or not el.style:
        return
    def each_rule(rule):
        v = ""
        try:
            v = el.style[rule.prop] or ""
        except Exception as e:
            pass
        if rule.test(v):
            consider("inline:" + rule.prop + ":" + rule.css, {"kind": "inline", "prop": rule.prop, "cssProp": rule.cssProp, "css": rule.css, "label": rule.label, "el": el})
    FMT_INLINE_PROPS.forEach(each_rule)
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
        if not M or not M.catalog or typeof(M.installed) != "function":
            return ""
        const installed = M.installed()
        def each_ext_2(ext):
            if installed.indexOf(ext.id) == -1:
                return
            variants = []
            if ext.kind == "style-pack" and Array.isArray(ext.styles):
                variants = ext.styles
            elif ext.kind == "toolbar-style" and ext.toolbarClass:
                variants = [{"className": ext.toolbarClass}]
            def each_v_2(v):
                if v.className:
                    sels.push("span." + String(v.className).trim().split(regex(r"\s+", "")).join("."))
            variants.forEach(each_v_2)
        M.catalog.forEach(each_ext_2)
    except Exception as e:
        pass
    return ", " + sels.join(", ") if sels.length else ""
# Every removable style touching the current selection!
def fmtDetectStyles():
    found = []
    if typeof(canvas) == "undefined" or not canvas:
        return found
    sel = window.getSelection()
    if not sel.rangeCount or sel.isCollapsed:
        return found
    range = sel.getRangeAt(0)
    if not canvas.contains(range.commonAncestorContainer):
        return found
    seen = {}
    def consider(key, style):
        try:
            if not range.intersectsNode(style.el):
                return
        except Exception as e:
            return
        if seen[key]:
            return
        seen[key] = True
        found.push(style)
    def checkEl(el):
        if not el or not el.tagName:
            return
        tag = el.tagName
        if FMT_STYLE_TAGS.indexOf(tag) != -1:
            consider("tag:" + tag, {"kind": "tag", "tag": tag, "label": fmtTagLabel(tag), "el": el})
        elif tag == "SPAN":
            if el.className and typeof(el.matches) == "function":
                try:
                    if el.matches(FMT_STYLE_SPAN_SEL + fmtPackSuffix()):
                        consider("cls:" + el.className, {"kind": "cls", "cls": el.className, "label": el.className, "el": el})
                except Exception as e:
                    pass
            fmtCheckInline(el, consider)
    container = range.commonAncestorContainer
    root = container.parentElement if container.nodeType == Node.TEXT_NODE else container
    scopeEl = root if root and canvas.contains(root) else canvas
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
        const el = node.parentElement if node.nodeType == Node.TEXT_NODE else node
        const block = el.closest("div, p, li, h1, h2, h3, blockquote") or canvas if el and el.closest else canvas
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
    if typeof(fmtParkedCaret) != "undefined" and fmtParkedCaret:
        fmtParkedCaret = False
        return out
    if saved and canvas.contains(saved.block):
        try:
            const walker = document.createTreeWalker(saved.block, NodeFilter.SHOW_TEXT)
            const nodes = []
            let n
            while (n := walker.nextNode()):
                nodes.push(n)
            if nodes.length:
                def reduce_a(a, t):
                    return a + t.nodeValue.length
                const total = nodes.reduce(reduce_a, 0)
                def fn_abs(abs):
                    abs = Math.max(0, Math.min(abs, total))
                    acc = 0
                    for t in nodes:
                        if acc + t.nodeValue.length >= abs:
                            return {"node": t, "off": abs - acc}
                        acc += t.nodeValue.length
                    last = nodes[nodes.length - 1]
                    return {"node": last, "off": last.nodeValue.length}
                const point = fn_abs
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
    if not sel.rangeCount or sel.isCollapsed:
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
            def each_el_8(el):
                cands.push(el)
            Array.from(scopeEl.querySelectorAll("span")).reverse().forEach(each_el_8)
        def each_el_9(el):
            if el.tagName == "SPAN":
                cands.push(el)
        fmtScopeChain(scopeEl).forEach(each_el_9)
        def fmt_each_touching_fn_4():
            return cands
        def fmt_each_touching_fn_el_4(el):
            v = ""
            try:
                v = el.style[style.prop] or "" if el.style else ""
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
        return fmtEachTouching(scopeEl, range, fmt_each_touching_fn_4, fmt_each_touching_fn_el_4, True)
    return fmtStripInScope("[class=\"" + style.cls + "\"]")
def fmtRenderStyleList():
    list = document.getElementById("format-style-list")
    if not list:
        return
    list.innerHTML = ""
    sel = window.getSelection()
    hasSel = sel.rangeCount and not sel.isCollapsed and typeof(canvas) != "undefined" and canvas and canvas.contains(sel.getRangeAt(0).commonAncestorContainer)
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
    def each_style(style):
        row = document.createElement("div")
        row.className = "fmt-style-row"
        preview = document.createElement("span")
        preview.className = "fmt-style-preview"
        sample = document.createElement(style.tag.toLowerCase() if style.kind == "tag" else "span")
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
        def on_mousedown_14(e):
            e.preventDefault()
        x.addEventListener("mousedown", on_mousedown_14)
        def on_click_68(e):
            e.stopPropagation()
            playAeroClickSound(350, 0.1)
            def fmt_rescue_selection_fn_2():
                return fmtRemoveStyle(style)
            fmtRescueSelection(fmt_rescue_selection_fn_2)
            if typeof(autoSaveCanvasContent) == "function":
                autoSaveCanvasContent()
            fmtRenderStyleList()
            fmtUpdateScopeHint()
            fmtUpdateResetButtons()
        x.addEventListener("click", on_click_68)
        row.appendChild(preview)
        row.appendChild(name)
        row.appendChild(x)
        list.appendChild(row)
    styles.forEach(each_style)
# ==========================================
# MOBILE FORMAT SIDEBAR ROOT WIRE
# (Groups + sidebar text controls + live inspector refresh!)
# ==========================================
def fmtWireSidebar():
    if typeof(fmtSetGroup) == "function":
        fmtSetGroup(fmtStoredGroup(), True)
    if typeof(kdApplyPageSize) == "function":
        kdApplyPageSize()
    if typeof(fmtWireDocSettings) == "function":
        fmtWireDocSettings()
    if typeof(fmtWireStylePicker) == "function":
        fmtWireStylePicker()
    if typeof(fmtWireChips) == "function":
        fmtWireChips()
    if typeof(fmtWireAqua) == "function":
        fmtWireAqua()
    if typeof(kdWireFootnotes) == "function":
        kdWireFootnotes()
    if typeof(fmtRenderStyleList) == "function":
        fmtRenderStyleList()
    side = document.getElementById("format-sidebar")
    # Sidebar text controls: weight / size / font / color!
    if side and not side._fmtControlsWired:
        side._fmtControlsWired = True
        def on_mousedown_15(e):
            if e.target.closest and e.target.closest("button"):
                e.preventDefault()
        side.addEventListener("mousedown", on_mousedown_15)
        def on_change_5(e):
            action = e.target.getAttribute and e.target.getAttribute("data-edit-action")
            if not action:
                return
            if action == "fontWeight":
                fmtApplyWeight(e.target.value)
                autoSaveCanvasContent()
                return
            if action == "fontSizePx":
                fmtApplySizePx(e.target.value)
                autoSaveCanvasContent()
                return
            if typeof(canvas) != "undefined" and canvas:
                try:
                    canvas.focus()
                except Exception as err:
                    pass
                try:
                    if typeof(document.execCommand) == "function":
                        document.execCommand(action, False, e.target.value)
                except Exception as err:
                    pass
                autoSaveCanvasContent()
        side.addEventListener("change", on_change_5)
        def on_input_5(e):
            action = e.target.getAttribute and e.target.getAttribute("data-edit-action")
            if not action or action == "fontWeight" or action == "fontSizePx":
                return
            if action != "foreColor":
                return
            if typeof(canvas) != "undefined" and canvas:
                try:
                    canvas.focus()
                except Exception as err:
                    pass
                try:
                    if typeof(document.execCommand) == "function":
                        document.execCommand(action, False, e.target.value)
                except Exception as err:
                    pass
                autoSaveCanvasContent()
        side.addEventListener("input", on_input_5)
        def on_click_69(e):
            reset = e.target.closest("[data-reset-action]") if e.target.closest else None
            if reset:
                playAeroClickSound(600, 0.08)
                fmtResetColor(reset.getAttribute("data-reset-action"))
                autoSaveCanvasContent()
                fmtUpdateResetButtons()
                return
            alignBtn = e.target.closest("[data-align]") if e.target.closest else None
            if alignBtn:
                playAeroClickSound(600, 0.08)
                fmtAlignBlocks(alignBtn.getAttribute("data-align"))
                return
            indentBtn = e.target.closest("[data-indent]") if e.target.closest else None
            if indentBtn:
                playAeroClickSound(600, 0.08)
                fmtIndentBlocks("in" if indentBtn.getAttribute("data-indent") == "in" else "out")
        side.addEventListener("click", on_click_69)
    # Collapse latch (stays visible when collapsed)!
    toggle = document.getElementById("format-toggle-zone")
    if toggle and not toggle._fmtLatchWired:
        toggle._fmtLatchWired = True
        def on_click_70():
            playAeroClickSound(450, 0.12)
            collapsed = document.body.classList.toggle("format-collapsed")
            panel = document.getElementById("format-sidebar")
            if not collapsed and panel and typeof(panel.focus) == "function":
                try:
                    panel.focus()
                except Exception as e:
                    pass
        toggle.addEventListener("click", on_click_70)
if typeof(canvas) != "undefined" and canvas:
    fmtWireSidebar()
    # Throttled: selectionchange storms coalesce instead of rebuilding
    # the inspector on every single tick!
    let fmtRefreshArmed = True
    let fmtRefreshQueued = False
    def fn_4():
        if not fmtRefreshArmed:
            fmtRefreshQueued = True
            return
        fmtRefreshArmed = False
        if typeof(fmtUpdateScopeHint) == "function":
            fmtUpdateScopeHint()
        if typeof(fmtRenderStyleList) == "function":
            fmtRenderStyleList()
        if typeof(fmtSyncAlignButtons) == "function":
            fmtSyncAlignButtons()
        def later_5():
            fmtRefreshArmed = True
            if fmtRefreshQueued:
                fmtRefreshQueued = False
                fmtRefresh()
        setTimeout(later_5, 120)
    const fmtRefresh = fn_4
    canvas.addEventListener("keyup", fmtRefresh)
    canvas.addEventListener("mouseup", fmtRefresh)
    document.addEventListener("selectionchange", fmtRefresh)
    def on_domcontentloaded_2():
        fmtWireSidebar()
        fmtRefresh()
        if typeof(fmtUpdateResetButtons) == "function":
            fmtUpdateResetButtons()
    document.addEventListener("DOMContentLoaded", on_domcontentloaded_2)
# ==========================================
# LINKABLE FOOTNOTE CHIPS ([^label] refs + definitions!)
# Type "[^1] " for a jump chip, "[^1]: text " for its definition!
# ==========================================
def kdFootnoteSlug(label):
    s = String(label or "").toLowerCase().trim().replace(regex(r"[^a-z0-9]+", "g"), "-").replace(regex(r"^-+|-+$", "g"), "")
    return s or "note"
def kdFootnoteEnsureBacklink(slug):
    if typeof(canvas) == "undefined" or not canvas:
        return
    def_ = document.getElementById("fn-" + slug)
    if not def_ or not canvas.contains(def_):
        return
    refs = canvas.querySelectorAll("a.kd-footnote-ref[href=\"#fn-" + slug + "\"]")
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
    if typeof(canvas) == "undefined" or not canvas:
        return False
    slug = kdFootnoteSlug(label)
    try:
        const tail = String(label or "")
        const r = document.createRange()
        r.setStart(textNode, caretOffset - (tail.length + 3))
        r.setEnd(textNode, caretOffset)
        r.deleteContents()
        const a = document.createElement("a")
        const existing = canvas.querySelectorAll("a.kd-footnote-ref[href=\"#fn-" + slug + "\"]").length
        a.id = "fnref-" + slug + "-" + (existing + 1)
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
        if typeof(autoSaveCanvasContent) == "function":
            autoSaveCanvasContent()
        kdFootnoteEnsureBacklink(slug)
        return True
    except Exception as e:
        return False
def kdInsertFootnoteDef(slug, label, bodyText, textNode, range, selection):
    if typeof(canvas) == "undefined" or not canvas:
        return False
    try:
        const block = textNode.parentElement
        if not block or not canvas.contains(block) or textNode.previousSibling:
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
        if typeof(autoSaveCanvasContent) == "function":
            autoSaveCanvasContent()
        kdFootnoteEnsureBacklink(slug)
        return True
    except Exception as e:
        return False
def kdTryFootnoteSpace(e, currentLineText, textNode, range, selection):
    if typeof(canvas) == "undefined" or not canvas:
        return False
    if not selection.isCollapsed:
        return False
    try:
        const anchorEl = textNode.parentElement if textNode.nodeType == Node.TEXT_NODE else textNode
        if anchorEl and anchorEl.closest and anchorEl.closest("a.kd-footnote-ref"):
            return False
        # Reference only here: tail "[^label]" anywhere in the line!
        # (Definitions wait for Enter via kdTryFootnoteEnter!)
        const rm = regex(r"\[\^([^\]\s][^\]]*)\]$", "").exec(currentLineText)
        if rm:
            e.preventDefault()
            return kdInsertFootnoteRef(rm[1], textNode, range.startOffset, range, selection)
    except Exception as err:
        pass
    return False
def kdTryFootnoteEnter(e, selection, range):
    if typeof(canvas) == "undefined" or not canvas:
        return False
    if not selection.isCollapsed:
        return False
    try:
        const textNode = range.startContainer
        if not textNode or textNode.nodeType != Node.TEXT_NODE:
            return False
        # Whole line "[^label]: text" with caret at the very end!
        if range.startOffset != textNode.nodeValue.length:
            return False
        const dm = regex(r"^\[\^([^\]\s][^\]]*)\]:\s(\S[\s\S]*)$", "").exec(textNode.nodeValue)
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
    if typeof(canvas) == "undefined" or not canvas:
        return
    # Contenteditable eats link clicks: jump manually instead!
    def on_click_71(e):
        a = e.target.closest("a.kd-footnote-ref,a.kd-footnote-back") if e.target.closest else None
        if not a or not canvas.contains(a):
            return
        href = a.getAttribute("href")
        if not href or href.charAt(0) != "#":
            return
        target = document.getElementById(href.slice(1))
        if not target:
            return
        e.preventDefault()
        try:
            if typeof(target.scrollIntoView) == "function":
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
    canvas.addEventListener("click", on_click_71)
