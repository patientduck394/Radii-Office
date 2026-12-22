# radix: js
# ==========================================
# PART 1: GLOBAL ELEMENT SELECTORS & STATE
# ==========================================
canvas = document.getElementById("wysiwyg-canvas")
sidebar = document.getElementById("sidebar")
toggleZone = document.getElementById("toggle-zone")
toggleIcon = document.getElementById("toggle-icon")
# Waterflow keeps its own pads (waterflow_save_slot_N), so it never shares documents with Writeout!
# (It used to save under Writeout's writedown_save_slot_N keys: the first run copies those over once.)
def _cboojt_1():
    try:
        if localStorage.getItem("waterflow_storage_split_v1") == "1":
            return
        def _cboojt_2(n):
            own = "waterflow_save_slot_" + n
            old = localStorage.getItem("writedown_save_slot_" + n)
            if (localStorage.getItem(own) is null) and (old is not null):
                localStorage.setItem(own, old)
        ["1", "2"].forEach(_cboojt_2)
        localStorage.setItem("waterflow_storage_split_v1", "1")
    except Exception as e:
        pass
_cboojt_1()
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
    if canvas:
        if padId == "3":
            canvas.innerHTML = temporaryTableScratchContent
        else:
            const saveKeyId = f"waterflow_save_slot_{padId}"
            const historicalContent = localStorage.getItem(saveKeyId)
            if historicalContent:
                canvas.innerHTML = historicalContent
            else:
                canvas.innerHTML = f"<h1>Pad Slot {padId}</h1><p>Start writing your document entries here...</p>"
    # Synchronize your left side button highlighting states precisely
    @arrow
    def _cboojt_3(btn):
        if btn.getAttribute("data-pad") == padId:
            btn.classList.add("active")
        else:
            btn.classList.remove("active")
    document.querySelectorAll(".pad-toggle-btn").forEach(_cboojt_3)
    # --- FORCE NATIVE INLINE STRUCTURAL BLOCKING ---
    # Forces the browser engine to drop clean <div> rows on enter instead of bloated paragraphs
    document.execCommand("defaultParagraphSeparator", False, "div")
    # Lower the gate flag right after our very first clean boot load completes
    isInitialBootSync = False
def autoSaveCanvasContent():
    # Prevent saves if initial boot streaming is still executing setup hooks
    if (not canvas) or isInitialBootSync:
        return
    if currentActivePadId == "3":
        temporaryTableScratchContent = canvas.innerHTML
    else:
        const saveKeyId = f"waterflow_save_slot_{currentActivePadId}"
        localStorage.setItem(saveKeyId, canvas.innerHTML)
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
if toggleZone:
    def _cboojt_4():
        playAeroClickSound(450, 0.12)
        sidebar.classList.toggle("collapsed")
        if sidebar.classList.contains("collapsed"):
            toggleIcon.style.transform = "rotate(180deg)"
        else:
            toggleIcon.style.transform = "rotate(0deg)"
    toggleZone.addEventListener("click", _cboojt_4)
# Link button click events to handle pad switches
@arrow
def _cboojt_5(btn):
    # Map your silver button data-pad slot tag programmatically if missing
    if btn.id == "btn-one-time-table":
        btn.setAttribute("data-pad", "3")
    def _cboojt_6():
        targetPadSlot = btn.getAttribute("data-pad")
        if targetPadSlot == currentActivePadId:
            return
        playAeroClickSound(550, 0.1)
        loadActivePadDataStream(targetPadSlot)
    btn.addEventListener("click", _cboojt_6)
document.querySelectorAll(".pad-toggle-btn, #btn-one-time-table").forEach(_cboojt_5)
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
initializeAmbientDroplets()
# Launch on application boot directly to Slot 1
loadActivePadDataStream("1")
# ==========================================
# PART 4: KEYDOWN SHORTCUT & MACRO ENGINE
# ==========================================
if canvas:
    def _cboojt_7(e):
        # Only monitor spacebar and regular enter key processing rules
        if (e.key != " ") and (e.key != "Enter"):
            return
        selection = window.getSelection()
        if not selection.rangeCount:
            return
        range = selection.getRangeAt(0)
        textNode = range.startContainer
        if textNode.nodeType != Node.TEXT_NODE:
            return
        currentLineText = textNode.nodeValue.substring(0, range.startOffset)
        # --- SECTION A: Block Elements & Double Colon (::) Injections (On Spacebar) ---
        if e.key == " ":
            if currentLineText == "#":
                e.preventDefault()
                playAeroClickSound(700, 0.1)
                document.execCommand("formatBlock", False, "<h1>")
                textNode.nodeValue = ""
                return
            if currentLineText == "##":
                e.preventDefault()
                playAeroClickSound(650, 0.1)
                document.execCommand("formatBlock", False, "<h2>")
                textNode.nodeValue = ""
                return
            if currentLineText == "###":
                e.preventDefault()
                playAeroClickSound(600, 0.1)
                document.execCommand("formatBlock", False, "<h3>")
                textNode.nodeValue = ""
                return
            if currentLineText == ">":
                e.preventDefault()
                playAeroClickSound(400, 0.15)
                document.execCommand("formatBlock", False, "blockquote")
                textNode.nodeValue = ""
                return
            if (currentLineText == "*") or (currentLineText == "-"):
                e.preventDefault()
                playAeroClickSound(550, 0.05)
                document.execCommand("insertUnorderedList", False, None)
                textNode.nodeValue = ""
                return
            # --- Double Colon Visual Injections ---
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
            # --- Injected Multi-Line Code Block Shortcut ---
            if currentLineText == "::code":
                e.preventDefault()
                playAeroClickSound(750, 0.12)
                # 1. Build the main parent box (Non-editable layout deck)
                const codeBlockWrapper = document.createElement("div")
                codeBlockWrapper.className = "writedown-code-block"
                codeBlockWrapper.setAttribute("contenteditable", "false")
                # 2. Build the top header label component
                const header = document.createElement("div")
                header.className = "code-block-header"
                header.innerHTML = "<span>CODE SPEC</span>"
                # 3. Build the editable code text area cavity
                const contentArea = document.createElement("pre")
                contentArea.className = "code-block-content"
                contentArea.setAttribute("contenteditable", "true")
                # Unlocks internal typing
                contentArea.innerText = "// Paste or write your text lines here..."
                # 4. Build the bottom toolbar element layout
                const footer = document.createElement("div")
                footer.className = "code-block-footer"
                # 5. Build the functional copy button orb
                const copyBtn = document.createElement("button")
                copyBtn.className = "code-copy-btn"
                copyBtn.innerText = "COPY CODE"
                # Wire up the clip copy function directly to the button event hook
                def _cboojt_8():
                    playAeroClickSound(600, 0.08)
                    @arrow
                    def _cboojt_9():
                        copyBtn.innerText = "COPIED!"
                        @arrow
                        def _cboojt_10():
                            copyBtn.innerText = "COPY CODE"
                        setTimeout(_cboojt_10, 1500)
                    navigator.clipboard.writeText(contentArea.innerText).then(_cboojt_9)
                copyBtn.addEventListener("click", _cboojt_8)
                # 6. Lock the components into the structural window tree wrapper
                footer.appendChild(copyBtn)
                codeBlockWrapper.appendChild(header)
                codeBlockWrapper.appendChild(contentArea)
                codeBlockWrapper.appendChild(footer)
                range.insertNode(codeBlockWrapper)
                textNode.nodeValue = ""
                # 7. Force focus right inside the text area container safely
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
                wrapper = document.createElement("div")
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
                def _cboojt_11():
                    playAeroClickSound(450, 0.1)
                    foldoutBox.classList.toggle("panel-collapsed")
                arrowOrb.addEventListener("click", _cboojt_11)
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
                def _cboojt_12():
                    currentStep = (currentStep + 1) % angles.length
                    playAeroClickSound(550, 0.06)
                    pitchLine.style.transform = f"rotate({angles[currentStep]}deg) translateY({angles[currentStep] * (-0.5)}px)"
                horizonBlock.addEventListener("click", _cboojt_12)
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
                def _cboojt_13(evt):
                    isDrawing = True
                    coords = getMouseCoordinates(evt)
                    lastX = coords.x
                    lastY = coords.y
                paintCanvas.addEventListener("mousedown", _cboojt_13)
                def _cboojt_14(evt):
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
                paintCanvas.addEventListener("mousemove", _cboojt_14)
                def _cboojt_15():
                    isDrawing = False
                paintCanvas.addEventListener("mouseup", _cboojt_15)
                def _cboojt_16():
                    isDrawing = False
                paintCanvas.addEventListener("mouseleave", _cboojt_16)
                def _cboojt_17():
                    playAeroClickSound(350, 0.1)
                    ctx.clearRect(0, 0, paintCanvas.width, paintCanvas.height)
                clearBtn.addEventListener("click", _cboojt_17)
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
        definitions = [{"open": "=Y=", "close": "=Y=", "className": "gel-orb gel-y"}, {"open": "=R=", "close": "=R=", "className": "gel-orb gel-r"}, {"open": "=G=", "close": "=G=", "className": "gel-orb gel-g"}, {"open": "=C=", "close": "=C=", "className": "gel-orb gel-c"}, {"open": "=B=", "close": "=B=", "className": "gel-orb gel-b"}, {"open": "=V=", "close": "=V=", "className": "gel-orb gel-v"}, {"open": "=P=", "close": "=P=", "className": "gel-orb gel-p"}, {"open": "=O=", "close": "=O=", "className": "gel-orb gel-o"}, {"open": "=MG=", "close": "=MG=", "className": "gel-orb gel-mg"}, {"open": "=LM=", "close": "=LM=", "className": "gel-orb gel-lm"}, {"open": "=AQ=", "close": "=AQ=", "className": "gel-orb gel-aq"}, {"open": "=SL=", "close": "=SL=", "className": "gel-orb gel-sl"}, {"open": "&&", "close": "&&", "className": "spark-text"}, {"open": "~G~", "close": "~G~", "className": "gel-green-flash"}, {"open": "~U~", "close": "~U~", "className": "liquid-underline"}, {"open": "~B~", "close": "~B~", "className": "glossy-border-badge"}, {"open": "~S~", "close": "~S~", "className": "cyber-glow-spark"}, {"open": "~L~", "close": "~L~", "className": "liquid-text-glow"}, {"open": "~M~", "close": "~M~", "className": "reflected-text-block", "isMirror": True}, {"open": "~E~", "close": "~E~", "className": "embossed-glass-text"}, {"open": "~W~", "close": "~W~", "className": "kinetic-wave-text", "isWave": True}, {"open": "`", "close": "`", "tagName": "code"}, {"open": "**", "close": "**", "tagName": "strong"}, {"open": "*", "close": "*", "tagName": "em", "isItalic": True}, {"open": "!#A#", "close": "#", "className": "aero-tag-chip tag-chip-a"}, {"open": "!#G#", "close": "#", "className": "aero-tag-chip tag-chip-g"}, {"open": "!#O#", "close": "#", "className": "aero-tag-chip tag-chip-o"}, {"open": "!#R#", "close": "#", "className": "aero-tag-chip tag-chip-r"}, {"open": "!#PR#", "close": "#", "className": "aero-tag-chip tag-chip-pr"}, {"open": "!#PK#", "close": "#", "className": "aero-tag-chip tag-chip-pk"}, {"open": "!#Y#", "close": "#", "className": "aero-tag-chip tag-chip-y"}, {"open": "!#SL#", "close": "#", "className": "aero-tag-chip tag-chip-sl"}, {"open": "#C#", "close": "#", "className": "gel-bubble-chip gel-chip-cyan"}, {"open": "#O#", "close": "#", "className": "gel-bubble-chip gel-chip-orange"}, {"open": "#G#", "close": "#", "className": "gel-bubble-chip gel-chip-green"}, {"open": "#R#", "close": "#", "className": "gel-bubble-chip gel-chip-red"}, {"open": "#PR#", "close": "#", "className": "gel-bubble-chip gel-chip-purple"}, {"open": "#PK#", "close": "#", "className": "gel-bubble-chip gel-chip-pink"}, {"open": "#Y#", "close": "#", "className": "gel-bubble-chip gel-chip-yellow"}, {"open": "#B#", "close": "#", "className": "gel-bubble-chip gel-chip-blue"}, {"open": "#L#", "close": "#", "className": "gel-bubble-chip gel-chip-lime"}, {"open": "#T#", "close": "#", "className": "gel-bubble-chip gel-chip-teal"}, {"open": "#GL#", "close": "#", "className": "gel-bubble-chip gel-chip-gold"}, {"open": "#SL#", "close": "#", "className": "gel-bubble-chip gel-chip-slate"}, {"open": "#W#", "close": "#", "className": "gel-bubble-chip gel-chip-white"}, {"open": "#BK#", "close": "#", "className": "gel-bubble-chip gel-chip-black"}, {"open": "#FG#", "close": "#", "className": "gel-bubble-chip gel-chip-fog"}, {"open": "#TU#", "close": "#", "className": "gel-bubble-chip gel-chip-turquoise"}, {"open": "~WD~", "close": "~WD~", "className": "gel-chip-waterdrop"}, {"open": "~SF~", "close": "~SF~", "className": "gel-chip-solarflare"}, {"open": "~AW~", "close": "~AW~", "className": "gel-chip-aurorawave"}, {"open": "~FN~", "close": "~FN~", "className": "applet-foldout-tab", "isFoldout": True}, {"open": "~TS~", "close": "~TS~", "className": "applet-aqua-switch", "isToggle": True}, {"open": "~SM~", "close": "~SM~", "className": "applet-glass-stamp"}, {"open": "~TB~", "close": "~TB~", "className": "applet-state-button state-green", "isStateToggle": True}, {"open": "~VD~", "close": "~VD~", "className": "applet-volume-dial", "isVolumeDial": True}, {"open": "~BC~", "close": "~BC~", "className": "applet-battery-cell", "isBatteryCell": True}, {"open": "~CD~", "close": "~CD~", "className": "applet-calendar-desk", "isCalendarDesk": True}, {"open": "~SR~", "close": "~SR~", "className": "applet-star-rating", "isStarRating": True}, {"open": "~CC~", "close": "~CC~", "className": "applet-counter-badge", "isCounterBadge": True}, {"open": "~LK~", "close": "~LK~", "className": "applet-security-latch", "isSecurityLatch": True}, {"open": "~PR~", "close": "~PR~", "className": "applet-playback-ribbon", "isPlaybackRibbon": True}, {"open": "~CR~", "close": "~CR~", "className": "applet-cpu-gauge", "isCpuGauge": True}, {"open": "~SI~", "close": "~SI~", "className": "applet-stepper-mesh", "isStepperMesh": True}, {"open": "~MP~", "close": "~MP~", "className": "effect-mercury-pearl"}, {"open": "~PG~", "close": "~PG~", "className": "effect-prism-refract"}, {"open": "~CB~", "close": "~CB~", "className": "effect-screen-cavity"}, {"open": "~SR~", "close": "~SR~", "className": "effect-sunlight-ray"}, {"open": "~OA~", "close": "~OA~", "className": "effect-abyssal-plate"}, {"open": "~MM~", "close": "~MM~", "className": "effect-metallic-mesh"}, {"open": "~FE~", "close": "~FE~", "className": "effect-fluid-expand"}, {"open": "~MR~", "close": "~MR~", "className": "effect-metric-cavity"}, {"open": "~PO~", "close": "~PO~", "className": "effect-pearl-orb"}, {"open": "~LF~", "close": "~LF~", "className": "effect-lens-flare"}, {"open": "~DS~", "close": "~DS~", "className": "effect-drop-shadow-window"}, {"open": "~GL~", "close": "~GL~", "className": "effect-glow-tube"}, {"open": "~HB~", "close": "~HB~", "className": "effect-hardware-bevel"}, {"open": "~IS~", "close": "~IS~", "className": "effect-screen-segment"}, {"open": "~GC~", "close": "~GC~", "className": "effect-gel-capsule"}, {"open": "~KO~", "close": "~KO~", "className": "effect-fluid-orbit"}, {"open": "~XG~", "close": "~XG~", "className": "effect-xray-glass"}, {"open": "~ORB~", "close": "~ORB~", "className": "applet-hydro-orb orb-blue", "isHydroOrb": True}, {"open": "~WL~", "close": "~WL~", "className": "effect-waveform-line"}, {"open": "~PM~", "close": "~PM~", "className": "effect-plasma-gel"}, {"open": "~SLS~", "close": "~SLS~", "className": "applet-lock-slider", "isLockSlider": True}, {"open": "~VM~", "close": "~VM~", "className": "applet-gadget-clock", "isGadclock": True}, {"open": "~WB~", "close": "~WB~", "className": "effect-water-bubble"}, {"open": "~GLO~", "close": "~GLO~", "className": "effect-glow-tracer"}, {"open": "~MT~", "close": "~MT~", "className": "applet-metal-trigger", "isMetalTrigger": True}, {"open": "~IC~", "close": "~IC~", "className": "applet-inset-check", "isInsetCheck": True}, {"open": "~ST~", "close": "~ST~", "className": "effect-shimmer-title"}, {"open": "~WD-Y~", "close": "~", "className": "droplet-amber"}, {"open": "~WD-R~", "close": "~", "className": "droplet-crimson"}, {"open": "~WD-PK~", "close": "~", "className": "droplet-fuchsia"}, {"open": "~WD-PR~", "close": "~", "className": "droplet-amethyst"}, {"open": "~WD-O~", "close": "~", "className": "droplet-tangerine"}, {"open": "~WD-SL~", "close": "~", "className": "droplet-slate"}, {"open": "~FUNC~", "close": "~FUNC~", "className": "dev-chip-function"}, {"open": "~VAR~", "close": "~VAR~", "className": "dev-chip-variable"}, {"open": "~HEX~", "close": "~HEX~", "className": "dev-chip-hex", "isHexSwatch": True}, {"open": "~STR~", "close": "~STR~", "className": "dev-chip-string"}, {"open": "~RS~", "close": "~RS~", "className": "av-chip-radar-sweep"}, {"open": "~HD~", "close": "~HD~", "className": "av-chip-heading"}, {"open": "~AL~", "close": "~AL~", "className": "av-chip-altimeter"}, {"open": "~SG~", "close": "~SG~", "className": "av-chip-signal", "isSignalNode": True}, {"open": "~PP-C~", "close": "~", "className": "megachip-plasma plasma-cyan"}, {"open": "~PP-O~", "close": "~", "className": "megachip-plasma plasma-orange"}, {"open": "~PP-R~", "close": "~", "className": "megachip-plasma plasma-crimson"}, {"open": "~PP-L~", "close": "~", "className": "megachip-plasma plasma-lime"}, {"open": "~GB-B~", "close": "~", "className": "megachip-glass-bracket bracket-blue"}, {"open": "~GB-PR~", "close": "~", "className": "megachip-glass-bracket bracket-amethyst"}, {"open": "~GB-PK~", "close": "~", "className": "megachip-glass-bracket bracket-fuchsia"}, {"open": "~GB-Y~", "close": "~", "className": "megachip-glass-bracket bracket-amber"}, {"open": "~CN-SL~", "close": "~", "className": "megachip-circuit-node circuit-slate", "isCircuitNode": True}, {"open": "~CN-T~", "close": "~", "className": "megachip-circuit-node circuit-teal", "isCircuitNode": True}, {"open": "~CN-GL~", "close": "~", "className": "megachip-circuit-node circuit-gold", "isCircuitNode": True}, {"open": "~CN-R~", "close": "~", "className": "megachip-circuit-node circuit-ruby", "isCircuitNode": True}, {"open": "~DR~", "close": "~DR~", "className": "jr-chip-date-plate"}, {"open": "~MD~", "close": "~MD~", "className": "jr-chip-mood"}, {"open": "~VO~", "close": "~VO~", "className": "jr-chip-voice-tag", "isVoiceTag": True}, {"open": "~WX~", "close": "~WX~", "className": "jr-chip-weather"}, {"open": "~WS~", "close": "~WS~", "className": "jr-chip-wax-stamp", "isWaxStamp": True}, {"open": "~B-B~", "close": "~", "className": "aero-glass-badge-chip badge-frame-sky"}, {"open": "~B-G~", "close": "~", "className": "aero-glass-badge-chip badge-frame-emerald"}, {"open": "~B-O~", "close": "~", "className": "aero-glass-badge-chip badge-frame-orange"}, {"open": "~B-R~", "close": "~", "className": "aero-glass-badge-chip badge-frame-crimson"}, {"open": "~B-PR~", "close": "~", "className": "aero-glass-badge-chip badge-frame-amethyst"}, {"open": "~B-PK~", "close": "~", "className": "aero-glass-badge-chip badge-frame-rose"}, {"open": "~B-Y~", "close": "~", "className": "aero-glass-badge-chip badge-frame-gold"}, {"open": "~TL~", "close": "~TL~", "className": "effect-tinted-lens"}, {"open": "~NO~", "close": "~NO~", "className": "applet-neon-node node-cyan", "isNeonNode": True}, {"open": "~SL~", "close": "~SL~", "className": "effect-audio-stream-loop"}, {"open": "~BG~", "close": "~BG~", "className": "effect-biogel-capsule"}, {"open": "~LS~", "close": "~LS~", "className": "applet-latch-toggle", "isLatchToggle": True}, {"open": "~TIM~", "close": "~TIM~", "className": "applet-gadget-system-clock", "isSystemGadclock": True}, {"open": "~FT~", "close": "~FT~", "className": "jr-folder-tab"}, {"open": "~PT~", "close": "~PT~", "className": "jr-progress-capsule", "isProgCapsule": True}, {"open": "~MC~", "close": "~MC~", "className": "jr-digital-counter"}, {"open": "~RD~", "close": "~RD~", "className": "jr-dot-matrix", "isDotMatrix": True}, {"open": "~LL~", "close": "~ST~", "className": "jr-latch-lock", "isLatchLock": True}, {"open": "~WR~", "close": "~WR~", "className": "effect-neon-ribbon"}, {"open": "~DH-B~", "close": "~", "className": "aero-duplex-input-chassis duplex-chassis-sky", "isMultiDuplex": True}, {"open": "~DH-G~", "close": "~", "className": "aero-duplex-input-chassis duplex-chassis-emerald", "isMultiDuplex": True}, {"open": "~DH-O~", "close": "~", "className": "aero-duplex-input-chassis duplex-chassis-orange", "isMultiDuplex": True}, {"open": "~DH-PR~", "close": "~", "className": "aero-duplex-input-chassis duplex-chassis-amethyst", "isMultiDuplex": True}, {"open": "~SH-B~", "close": "~", "className": "gel-chip-swayed swayed-sky"}, {"open": "~SH-G~", "close": "~", "className": "gel-chip-swayed swayed-emerald"}, {"open": "~SH-O~", "close": "~", "className": "gel-chip-swayed swayed-orange"}, {"open": "~SH-PR~", "close": "~", "className": "gel-chip-swayed swayed-amethyst"}, {"open": "~PH-B~", "close": "~", "className": "gel-chip-pill-variant pill-sky"}, {"open": "~PH-G~", "close": "~", "className": "gel-chip-pill-variant pill-emerald"}, {"open": "~PH-O~", "close": "~", "className": "gel-chip-pill-variant pill-orange"}, {"open": "~PH-PR~", "close": "~", "className": "gel-chip-pill-variant pill-amethyst"}, {"open": "~PC-Y~", "close": "~", "className": "gel-chip-pastel pastel-yellow"}, {"open": "~PC-B~", "close": "~", "className": "gel-chip-pastel pastel-blue"}, {"open": "~PC-G~", "close": "~", "className": "gel-chip-pastel pastel-green"}, {"open": "~PC-PK~", "close": "~", "className": "gel-chip-pastel pastel-pink"}, {"open": "~PC-PR~", "close": "~", "className": "gel-chip-pastel pastel-purple"}, {"open": "~PC-O~", "close": "~", "className": "gel-chip-pastel pastel-orange"}, {"open": "~DR-O~", "close": "~", "className": "gel-chip-droplet-ribbon droplet-ribbon-tangerine"}, {"open": "~DR-Y~", "close": "~", "className": "gel-chip-droplet-ribbon droplet-ribbon-citrus"}, {"open": "~DR-G~", "close": "~", "className": "gel-chip-droplet-ribbon droplet-ribbon-emerald"}, {"open": "~DR-B~", "close": "~", "className": "gel-chip-droplet-ribbon droplet-ribbon-sapphire"}, {"open": "~DR-PR~", "close": "~", "className": "gel-chip-droplet-ribbon droplet-ribbon-amethyst"}, {"open": "~DR-PK~", "close": "~", "className": "gel-chip-droplet-ribbon droplet-ribbon-fuchsia"}, {"open": "~DR-R~", "close": "~", "className": "gel-chip-droplet-ribbon droplet-ribbon-crimson"}, {"open": "~DR-SL~", "close": "~", "className": "gel-chip-droplet-ribbon droplet-ribbon-slate"}]
        for def_ in definitions:
            let openIdx = currentLineText.indexOf(def_.open)
            if openIdx == (-1):
                continue
            if def_.isItalic and ((currentLineText.charAt(openIdx + 1) == "*") or (currentLineText.charAt(openIdx - 1) == "*")):
                continue
            let closeIdx = currentLineText.indexOf(def_.close, openIdx + def_.open.length)
            if closeIdx == (-1):
                continue
            if def_.isItalic and ((currentLineText.charAt(closeIdx + 1) == "*") or (currentLineText.charAt(closeIdx - 1) == "*")):
                continue
            # Target pattern matched securely! Clear input event block execution bounds
            e.preventDefault()
            let beforeText = currentLineText.substring(0, openIdx)
            let targetText = currentLineText.substring(openIdx + def_.open.length, closeIdx).trim()
            let afterText = currentLineText.substring(closeIdx + def_.close.length)
            textNode.nodeValue = beforeText
            let newNode
            if def_.className:
                newNode = document.createElement("span")
                newNode.className = def_.className
                if def_.isMirror:
                    newNode.setAttribute("data-text", targetText)
                    newNode.innerText = targetText
                elif def_.isWave:
                    cfor let i = 0; i < targetText.length; i += 1:
                        const charSpan = document.createElement("span")
                        charSpan.className = "kinetic-wave-char"
                        charSpan.innerText = targetText[i]
                        charSpan.style.animationDelay = (i * 0.1) + "s"
                        newNode.appendChild(charSpan)
                else:
                    newNode.innerText = targetText
                playAeroClickSound(850, 0.12)
            else:
                newNode = document.createElement(def_.tagName)
                newNode.innerText = targetText
                playAeroClickSound(500, 0.05)
            range.insertNode(newNode)
            const trailingText = afterText + (" " if (e.key == " ") else "\n")
            const trailingNode = document.createTextNode(trailingText)
            newNode.parentNode.insertBefore(trailingNode, newNode.nextSibling)
            const newRange = document.createRange()
            newRange.setStart(trailingNode, trailingText.length)
            newRange.collapse(True)
            selection.removeAllRanges()
            selection.addRange(newRange)
            # --- Attach Live Desktop Applet Behaviors Dynamically ---
            if def_.isFoldout:
                def _cboojt_18():
                    playAeroClickSound(500, 0.15)
                newNode.addEventListener("click", _cboojt_18)
            if def_.isToggle:
                # Build internal sub-nodes for the physical slider chassis using the correct variable
                newNode.innerHTML = f"<span>{targetText}</span><div class=\"switch-pill\"></div>"
                def _cboojt_19():
                    playAeroClickSound(650, 0.08)
                    newNode.classList.toggle("turned-on")
                newNode.addEventListener("click", _cboojt_19)
            if def_.isStateToggle:
                newNode.innerText = targetText
                def _cboojt_20():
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
                newNode.addEventListener("click", _cboojt_20)
            if def_.isVolumeDial:
                newNode.innerHTML = f"<span>{targetText}: 0%</span><div class=\"dial-knob\"></div>"
                let level = 0
                def _cboojt_21():
                    level = (level + 25) % 125
                    # Loop steps: 0% -> 25% -> 50% -> 75% -> 100%
                    newNode.querySelector("span").innerText = f"{targetText}: {level}%"
                    newNode.querySelector(".dial-knob").style.transform = f"rotate({(level / 100) * 270}deg)"
                    playAeroClickSound(400 + (level * 2), 0.08)
                newNode.addEventListener("click", _cboojt_21)
            if def_.isBatteryCell:
                newNode.innerHTML = f"<span>{targetText}</span><div class=\"battery-juice-grid\"><div class=\"juice-block\"></div><div class=\"juice-block\"></div><div class=\"juice-block\"></div></div>"
                let capacity = 3
                def _cboojt_22():
                    capacity = 3 if (capacity == 0) else (capacity - 1)
                    playAeroClickSound(300 + (capacity * 100), 0.1)
                    blocks = newNode.querySelectorAll(".juice-block")
                    @arrow
                    def _cboojt_23(block, idx):
                        if idx < capacity:
                            block.classList.remove("drain")
                        else:
                            block.classList.add("drain")
                    blocks.forEach(_cboojt_23)
                newNode.addEventListener("click", _cboojt_22)
            if def_.isCalendarDesk:
                const now = new Date()
                const months = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"]
                newNode.innerHTML = f"<div class=\"cal-deck-top\">{months[now.getMonth()]}</div><div class=\"cal-deck-body\">{now.getDate()}</div>"
                def _cboojt_24():
                    playAeroClickSound(700, 0.05)
                newNode.addEventListener("click", _cboojt_24)
            if def_.isStarRating:
                newNode.innerHTML = f"<span style=\"margin-right:6px;\">{targetText}</span><span class=\"rating-star-node\">★</span><span class=\"rating-star-node\">★</span><span class=\"rating-star-node\">★</span>"
                let rating = 0
                def _cboojt_25(e):
                    rating = (rating + 1) % 4
                    playAeroClickSound(600 + (rating * 50), 0.06)
                    stars = newNode.querySelectorAll(".rating-star-node")
                    @arrow
                    def _cboojt_26(star, idx):
                        if idx < rating:
                            star.classList.add("star-glow")
                        else:
                            star.classList.remove("star-glow")
                    stars.forEach(_cboojt_26)
                newNode.addEventListener("click", _cboojt_25)
            if def_.isCounterBadge:
                let count = 0
                newNode.innerHTML = f"<span>{targetText}</span><div class=\"badge-count-orb\">{count}</div>"
                def _cboojt_27():
                    count += 1
                    playAeroClickSound(800, 0.05)
                    newNode.querySelector(".badge-count-orb").innerText = count
                newNode.addEventListener("click", _cboojt_27)
            if def_.isSecurityLatch:
                newNode.innerHTML = f"<span class=\"latch-icon-frame\">🔒</span> <span>{targetText}: LOCKED</span>"
                let locked = True
                def _cboojt_28():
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
                newNode.addEventListener("click", _cboojt_28)
            if def_.isPlaybackRibbon:
                newNode.innerHTML = f"<span>{targetText}</span><div class=\"playback-track-bar\"><div class=\"playback-fill-fluid\"></div></div>"
                let activeInterval = None
                let percent = 0
                def _cboojt_29():
                    if activeInterval:
                        clearInterval(activeInterval)
                        activeInterval = None
                        playAeroClickSound(400, 0.05)
                        # Pause tone
                    else:
                        playAeroClickSound(600, 0.05)
                        # Play tone
                        @arrow
                        def _cboojt_30():
                            percent = 0 if (percent >= 100) else (percent + 2)
                            newNode.querySelector(".playback-fill-fluid").style.width = percent + "%"
                        activeInterval = setInterval(_cboojt_30, 100)
                newNode.addEventListener("click", _cboojt_29)
            if def_.isCpuGauge:
                newNode.innerHTML = "<div class=\"gauge-needle-vector\"></div>"
                let angles = [-90, -45, 0, 45, 90]
                let step = 0
                def _cboojt_31():
                    step = (step + 1) % angles.length
                    playAeroClickSound(500 + (step * 80), 0.06)
                    newNode.querySelector(".gauge-needle-vector").style.transform = f"rotate({angles[step]}deg)"
                newNode.addEventListener("click", _cboojt_31)
            if def_.isStepperMesh:
                let val = 1
                newNode.innerHTML = f"<span>{targetText}: {val}</span><div class=\"stepper-arrow-box\">▲<br>▼</div>"
                def _cboojt_32(e):
                    val += 1
                    playAeroClickSound(750, 0.04)
                    newNode.querySelector("span").innerText = f"{targetText}: {val}"
                newNode.addEventListener("click", _cboojt_32)
            # --- Attach Aero Expansion Block 3 Interaction Logic ---
            if def_.isHydroOrb:
                newNode.innerHTML = ("<div class=\"hydro-sphere\"></div> <span>" + targetText) + ": SAFE</span>"
                let state = 0
                # 0 = Blue, 1 = Yellow, 2 = Red
                def _cboojt_33():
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
                newNode.addEventListener("click", _cboojt_33)
            if def_.isLockSlider:
                newNode.innerHTML = ("<span>" + targetText) + "</span><div class=\"slider-chassis\"><div class=\"slider-handle-metal\"></div></div>"
                let open = False
                def _cboojt_34():
                    open = not open
                    if open:
                        playAeroClickSound(850, 0.1)
                        newNode.classList.add("unlocked-state")
                    else:
                        playAeroClickSound(400, 0.08)
                        newNode.classList.remove("unlocked-state")
                newNode.addEventListener("click", _cboojt_34)
            if def_.isGadclock:
                newNode.innerHTML = "<div class=\"clock-hand-vector\"></div>"
                @arrow
                def _cboojt_35():
                    const now = new Date()
                    secondsAngle = now.getSeconds() * 6
                    # 360 degrees / 60 seconds
                    hand = newNode.querySelector(".clock-hand-vector")
                    if hand:
                        hand.style.transform = f"rotate({secondsAngle}deg)"
                setInterval(_cboojt_35, 1000)
            # --- Attach Aero Expansion Block 4 Interaction Logic ---
            if def_.isMetalTrigger:
                newNode.innerHTML = f"<span>▶ {targetText}</span>"
                let playing = False
                def _cboojt_36():
                    playing = not playing
                    playAeroClickSound(650 if playing else 450, 0.08)
                    newNode.className = "applet-metal-trigger"
                    if playing:
                        newNode.classList.add("trigger-playing")
                        newNode.querySelector("span").innerText = f"■ {targetText}"
                    else:
                        newNode.querySelector("span").innerText = f"▶ {targetText}"
                newNode.addEventListener("click", _cboojt_36)
            if def_.isInsetCheck:
                newNode.innerHTML = ("<div class=\"check-cavity-box\"></div> <span>" + targetText) + "</span>"
                def _cboojt_37():
                    playAeroClickSound(600, 0.05)
                    newNode.classList.toggle("box-checked")
                newNode.addEventListener("click", _cboojt_37)
            # --- Attach Code Matrix Swatch Interaction Logic ---
            if def_.isHexSwatch:
                newNode.innerHTML = f"<div class=\"hex-color-orb\" style=\"background-color: {targetText};\"></div> <span>{targetText}</span>"
                def _cboojt_38():
                    playAeroClickSound(750, 0.05)
                    newNode.classList.toggle("swatch-active")
                newNode.addEventListener("click", _cboojt_38)
            # --- Attach Cockpit Telemetry Interaction Logic ---
            if def_.isSignalNode:
                newNode.innerHTML = ("<div class=\"signal-ping-orb\"></div> <span>" + targetText) + ": CONNECTED</span>"
                let connected = True
                def _cboojt_39():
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
                newNode.addEventListener("click", _cboojt_39)
            # --- Attach Circuit Node Internal Infrastructure Logic ---
            if def_.isCircuitNode:
                newNode.innerHTML = ("<div class=\"node-dot\"></div> <span>" + targetText) + "</span>"
                def _cboojt_40():
                    playAeroClickSound(750, 0.05)
                newNode.addEventListener("click", _cboojt_40)
            # --- Attach Journal Theme Interaction Logic ---
            if def_.isVoiceTag:
                newNode.innerHTML = f"<span>🔊 PLAY DICTATION: {targetText}</span>"
                let playing = False
                def _cboojt_41():
                    playing = not playing
                    playAeroClickSound(500 if playing else 350, 0.2)
                    # Simulated playback note
                    newNode.querySelector("span").innerText = f"⏳ PLAYING: {targetText}" if playing else f"🔊 PLAY DICTATION: {targetText}"
                newNode.addEventListener("click", _cboojt_41)
            if def_.isWaxStamp:
                newNode.innerText = targetText
                def _cboojt_42():
                    playAeroClickSound(250, 0.15)
                newNode.addEventListener("click", _cboojt_42)
            # --- Attach Aero Expansion Block 11 Interaction Logic ---
            if def_.isNeonNode:
                newNode.innerHTML = ("<div class=\"neon-node-sphere\"></div> <span>" + targetText) + ": INFO</span>"
                let cycleState = 0
                # 0 = Cyan, 1 = Yellow, 2 = Pink
                def _cboojt_43():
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
                newNode.addEventListener("click", _cboojt_43)
            if def_.isLatchToggle:
                newNode.innerHTML = ("<span>" + targetText) + "</span><div class=\"latch-track-chassis\"><div class=\"latch-slider-handle\"></div></div>"
                let active = False
                def _cboojt_44():
                    active = not active
                    playAeroClickSound(800 if active else 400, 0.08)
                    if active:
                        newNode.classList.add("latch-active-state")
                    else:
                        newNode.classList.remove("latch-active-state")
                newNode.addEventListener("click", _cboojt_44)
            if def_.isSystemGadclock:
                newNode.innerHTML = "<div class=\"gadget-clock-hand\"></div>"
                @arrow
                def _cboojt_45():
                    const now = new Date()
                    angleValue = now.getSeconds() * 6
                    # 360 deg / 60 seconds
                    pointer = newNode.querySelector(".gadget-clock-hand")
                    if pointer:
                        pointer.style.transform = f"rotate({angleValue}deg)"
                setInterval(_cboojt_45, 1000)
            # --- Attach Overhauled Master Interaction Logic ---
            if def_.isProgCapsule:
                newNode.innerHTML = f"<span>{targetText}</span><div class=\"capsule-fluid-bar\"><div class=\"capsule-fluid-fill\"></div></div>"
                let fillWidth = 35
                def _cboojt_46():
                    fillWidth = 15 if (fillWidth >= 95) else (fillWidth + 20)
                    playAeroClickSound(550 + fillWidth, 0.05)
                    newNode.querySelector(".capsule-fluid-fill").style.width = fillWidth + "%"
                newNode.addEventListener("click", _cboojt_46)
            if def_.isDotMatrix:
                newNode.innerHTML = f"<span style=\"margin-right:6px;\">{targetText}</span><div class=\"matrix-bead\"></div><div class=\"matrix-bead\"></div><div class=\"matrix-bead\"></div>"
                let rating = 0
                def _cboojt_47():
                    rating = (rating + 1) % 4
                    playAeroClickSound(600, 0.05)
                    beads = newNode.querySelectorAll(".matrix-bead")
                    @arrow
                    def _cboojt_48(bead, idx):
                        if idx < rating:
                            bead.classList.add("bead-glow")
                        else:
                            bead.classList.remove("bead-glow")
                    beads.forEach(_cboojt_48)
                newNode.addEventListener("click", _cboojt_47)
            if def_.isLatchLock:
                newNode.innerHTML = ("<div class=\"latch-bolt\"></div> <span>" + targetText) + "</span>"
                let secure = False
                def _cboojt_49():
                    secure = not secure
                    playAeroClickSound(850 if secure else 350, 0.1)
                    if secure:
                        newNode.classList.add("latch-secure")
                    else:
                        newNode.classList.remove("latch-secure")
                newNode.addEventListener("click", _cboojt_49)
            # --- Attach Horizontal Slot Separation Logic ---
            if def_.isDuplexSlot:
                # Cuts the text container into two stacked horizontal rows
                newNode.innerHTML = f"\n                    <div class=\"slot-top\">{targetText}</div>\n                    <div class=\"slot-bottom\">{targetText}</div>\n                "
                def _cboojt_50():
                    playAeroClickSound(700, 0.05)
                newNode.addEventListener("click", _cboojt_50)
            # --- Attach Multi-Input Duplex Generation Logic ---
            if def_.isMultiDuplex:
                # 1. FORCE THE SELECTION CARRIER TO HIGHLIGHT BOTH TAGS AND INTERNAL TEXT
                const selectRange = document.createRange()
                # Lock the boundaries over the text line from the start to the cursor split
                selectRange.setStart(textNode, openIdx)
                selectRange.setEnd(textNode, range.startOffset)
                # Delete the entire raw text string chunk off the editor line instantly
                selectRange.deleteContents()
                # 2. BUILD THE EMPTY SINGLE-LINE CONTAINER FRAMEWAY
                newNode.setAttribute("contenteditable", "false")
                # Freeze parent chassis
                const leftInput = document.createElement("div")
                leftInput.className = "input-left"
                leftInput.setAttribute("contenteditable", "true")
                leftInput.innerText = "Hello"
                # Sets the default text on the left box channel
                const rightInput = document.createElement("div")
                rightInput.className = "input-right"
                rightInput.setAttribute("contenteditable", "true")
                rightInput.innerText = "World"
                # Sets the default text on the right box channel
                newNode.appendChild(leftInput)
                newNode.appendChild(rightInput)
                # Plunge the clean double-input box module right into the deleted text slot
                selectRange.insertNode(newNode)
                # 3. SECURE CARRET FOCUS INSIDE THE EDITABLE BOX UNITS
                const newRange = document.createRange()
                newRange.selectNodeContents(leftInput)
                newRange.collapse(False)
                selection.removeAllRanges()
                selection.addRange(newRange)
                leftInput.focus()
                # Wire up tactile click sound tones to the separate inputs
                def _cboojt_51():
                    playAeroClickSound(700, 0.05)
                leftInput.addEventListener("click", _cboojt_51)
                def _cboojt_52():
                    playAeroClickSound(750, 0.05)
                rightInput.addEventListener("click", _cboojt_52)
                break
            break
    canvas.addEventListener("keydown", _cboojt_7)
# ==========================================
# PART 8: FORMATTING HELP DIALOG PANEL MODAL
# ==========================================
def _cboojt_53():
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
        def _cboojt_54(e):
            if e.target == overlay:
                closeHelpDialog()
        overlay.addEventListener("click", _cboojt_54)
document.addEventListener("DOMContentLoaded", _cboojt_53)
# ==========================================
# PART 9: MANAGEMENT CONTROL CENTER (SETTINGS)
# ==========================================
def _cboojt_55():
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
        def _cboojt_56(e):
            if e.target == overlay:
                closeSettingsWindow()
        overlay.addEventListener("click", _cboojt_56)
    # --- WIPE HISTORY ENGINE FUNCTION ---
    if wipeBtn:
        def _cboojt_57():
            # Fire deep thud alarm warnings
            playAeroClickSound(250, 0.25)
            if confirm("Are you sure you want to wipe all history? This will clear all pad contents completely."):
                # 1. Purge persistent local storage registry indices
                localStorage.removeItem("waterflow_save_slot_1")
                localStorage.removeItem("waterflow_save_slot_2")
                # 2. Clear out volatile table string cache memory parameters
                temporaryTableScratchContent = "<h1>One-Time Table Pad</h1><p>This is a temporary scratch space. Everything typed here will wipe completely clean when you close or refresh the app...</p>"
                # 3. Reset the application interface back to boot configuration states
                isInitialBootSync = True
                loadActivePadDataStream("1")
                # 4. Update display banner states to confirm execution success
                wipeBtn.innerText = "REGISTRY PURGED SUCCESS!"
                @arrow
                def _cboojt_58():
                    wipeBtn.innerText = "WIPE ALL PAD HISTORY"
                setTimeout(_cboojt_58, 2000)
                closeSettingsWindow()
        wipeBtn.addEventListener("click", _cboojt_57)
document.addEventListener("DOMContentLoaded", _cboojt_55)
# ==========================================
# PART 10: .KD FILE SAVE, EXPORT & IMPORT ENGINE
# ==========================================
# Action: Package canvas content and generate a .kd text document blob download
def exportKeydownFile():
    if not canvas:
        return
    playAeroClickSound(750, 0.12)
    canvasInnerContentHTML = canvas.innerHTML
    currentTimestampString = new Date().toISOString()
    # Compile un-bloated, human-scannable YAML header parameters
    yamlConfigBlock = "---\n"
    yamlConfigBlock += "app: \"Waterflow\"\n"
    yamlConfigBlock += "format: \"keydown-yaml-canvas\"\n"
    yamlConfigBlock += f"exported_at: \"{currentTimestampString}\"\n"
    yamlConfigBlock += "---\n\n"
    completePayloadContent = yamlConfigBlock + canvasInnerContentHTML
    dataBlobPayload = new Blob([completePayloadContent], {"type": "text/yaml;charset=utf-8"})
    phantomAnchorLink = document.createElement("a")
    phantomAnchorLink.href = URL.createObjectURL(dataBlobPayload)
    phantomAnchorLink.download = f"pad_slot_{currentActivePadId}_snapshot.kd"
    document.body.appendChild(phantomAnchorLink)
    phantomAnchorLink.click()
    document.body.removeChild(phantomAnchorLink)
# Action: Read .kd files, strip out the YAML configurations, and render HTML variables
def importKeydownFile(inputEvent):
    if not canvas:
        return
    playAeroClickSound(850, 0.15)
    fileTarget = inputEvent.target.files[0]
    if not fileTarget:
        return
    fileReaderInstance = new FileReader()
    def _cboojt_59(readEvent):
        fullFileStringContent = readEvent.target.result
        if fullFileStringContent.startsWith("---"):
            const closingGateIndexValue = fullFileStringContent.indexOf("---", 3)
            if closingGateIndexValue != (-1):
                const pureContentTextOffset = closingGateIndexValue + 3
                # Hydrate the editable layout arena with the stripped code layers directly
                canvas.innerHTML = fullFileStringContent.substring(pureContentTextOffset).trim()
                autoSaveCanvasContent()
                return
        canvas.innerHTML = fullFileStringContent
        autoSaveCanvasContent()
    fileReaderInstance.onload = _cboojt_59
    fileReaderInstance.readAsText(fileTarget)
# Attach Event Listeners on DOM Ready
def _cboojt_60():
    exportBtn = document.getElementById("export-kd-btn")
    importBtn = document.getElementById("import-kd-btn")
    fileInput = document.getElementById("kd-file-input")
    if exportBtn:
        exportBtn.addEventListener("click", exportKeydownFile)
    if importBtn and fileInput:
        def _cboojt_61():
            playAeroClickSound(650, 0.08)
            fileInput.click()
        importBtn.addEventListener("click", _cboojt_61)
        def _cboojt_62(e):
            importKeydownFile(e)
            # Reset input so importing the same file twice triggers the change handler
            fileInput.value = ""
        fileInput.addEventListener("change", _cboojt_62)
document.addEventListener("DOMContentLoaded", _cboojt_60)
