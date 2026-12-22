# radix: js
# --- Web Audio Synthesizer Engine ---
AudioCtx = window.AudioContext or window.webkitAudioContext
audioCtx = None
def initAudio():
    if not audioCtx:
        audioCtx = new AudioCtx()
def playAeroClickSound(frequency=600, duration=0.08):
    try:
        initAudio()
        const oscillator = audioCtx.createOscillator()
        const gainNode = audioCtx.createGain()
        oscillator.type = "sine"
        oscillator.frequency.value = frequency
        gainNode.gain.setValueAtTime(0.04, audioCtx.currentTime)
        gainNode.gain.exponentialRampToValueAtTime(0.001, audioCtx.currentTime + duration)
        oscillator.connect(gainNode)
        gainNode.connect(audioCtx.destination)
        oscillator.start()
        oscillator.stop(audioCtx.currentTime + duration)
    except Exception as e:
        pass
# --- Page State ---
elementsList = [{"id": 1, "type": "heading", "variant": "h1", "content": "Welcome to Omicron Builder"}, {"id": 2, "type": "paragraph", "variant": "standard", "content": "Try typing ::aqua, ::console, or =Y=Yellow Gel=Y= and hit Spacebar!"}]
accentColor = "#00D6B6"
# Page-level layout (flexbox) + hand-written code for experienced users!
pageFlex = {"dir": "column", "wrap": "nowrap", "justify": "flex-start", "align": "stretch", "gap": 20}
pageCode = {"css": "", "js": "", "head": ""}
BLOCK_STYLE_KEYS = ["width", "height", "minHeight", "maxWidth", "minWidth", "maxHeight", "fontSize", "lineHeight", "textAlign", "alignSelf", "flex", "order", "padding", "margin"]
# One card's size + alignment, as CSS (block alignment = auto margins)!
def blockStyleCss(item):
    st = (item and item.style) or {}
    kebab = lambda k: k.replace(regex("[A-Z]", "g"), lambda m: "-" + m.toLowerCase())
    css = ""
    @arrow
    def _cbjcon_1(k):
        if (st[k] != undefined) and (st[k] != ""):
            css += ((kebab(k) + ":") + String(st[k]).replace(regex("[;{}<>\"]", "g"), "")) + ";"
    BLOCK_STYLE_KEYS.forEach(_cbjcon_1)
    if st.blockAlign == "center":
        css += "margin-left:auto;margin-right:auto;"
    elif st.blockAlign == "right":
        css += "margin-left:auto;margin-right:0;"
    elif st.blockAlign == "left":
        css += "margin-left:0;margin-right:auto;"
    return css
def pageFlexCss():
    f = pageFlex or {}
    return ((((((((("display:flex;flex-direction:" + (f.dir or "column")) + ";flex-wrap:") + (f.wrap or "nowrap")) + ";justify-content:") + (f.justify or "flex-start")) + ";align-items:") + (f.align or "stretch")) + ";gap:") + (parseInt(f.gap, 10) or 0)) + "px;"
def applyPageLayout():
    page = document.getElementById("wysiwyg-page")
    if not page:
        return
    f = pageFlex or {}
    page.style.display = "flex"
    page.style.flexDirection = f.dir or "column"
    page.style.flexWrap = f.wrap or "nowrap"
    page.style.justifyContent = f.justify or "flex-start"
    page.style.alignItems = f.align or "stretch"
    page.style.gap = (parseInt(f.gap, 10) or 0) + "px"
    # Your own CSS applies inside the page only (@scope keeps it off the Omicron UI)!
    st = document.getElementById("om-page-css")
    if not st:
        st = document.createElement("style")
        st.id = "om-page-css"
        document.head.appendChild(st)
    st.textContent = (("@scope (#wysiwyg-page) {\n" + pageCode.css) + "\n}") if pageCode.css else ""
# --- Autosave: your page survives reloads (omicron_doc_v1)! ---
OMICRON_KEY = "omicron_doc_v1"
def saveDoc():
    try:
        localStorage.setItem(OMICRON_KEY, JSON.stringify({"elementsList": elementsList, "accentColor": accentColor, "width": (document.getElementById("canvas-width-select") or {}).value, "pageFlex": pageFlex, "pageCode": pageCode}))
    except Exception as e:
        pass
    if (typeof(window.onOmicronChange)) == "function":
        window.onOmicronChange()
js(r"""(function loadDoc() {
  try {
    const d = JSON.parse(localStorage.getItem(OMICRON_KEY) || 'null');
    if (d && Array.isArray(d.elementsList)) { elementsList = d.elementsList; accentColor = d.accentColor || accentColor; window.__omicronWidth = d.width; if (d.pageFlex) pageFlex = Object.assign(pageFlex, d.pageFlex); if (d.pageCode) pageCode = Object.assign(pageCode, d.pageCode); }
  } catch (e) {}
})();""")
def updateAccent(color):
    accentColor = color
    renderDocument()
# Card titles + text save too (title|text)!
def updateCard(id, part, html):
    item = elementsList.find(lambda el: el.id == id)
    if not item:
        return
    parts = String(item.content).split("|")
    parts[part] = html.replace(regex("\\|", "g"), "&#124;")
    item.content = parts.join("|")
    saveDoc()
def updateCanvasWidth(widthVal):
    document.getElementById("wysiwyg-page").style.width = widthVal
    sel = document.getElementById("canvas-width-select")
    if sel and (sel.value != widthVal):
        sel.value = widthVal
    saveDoc()
def toggleMenu(menuId, event):
    event.stopPropagation()
    @arrow
    def _cbjcon_2(m):
        if m.id != menuId:
            m.classList.remove("active")
    document.querySelectorAll(".variation-menu").forEach(_cbjcon_2)
    menu = document.getElementById(menuId)
    if menu:
        menu.classList.toggle("active")
@arrow
def _cbjcon_3():
    document.querySelectorAll(".variation-menu").forEach(lambda m: m.classList.remove("active"))
document.addEventListener("click", _cbjcon_3)
def spawnElement(type, variant):
    playAeroClickSound(750, 0.1)
    content = "New Content"
    if type == "heading":
        if variant == "h1":
            content = "Main Hero Title"
        if variant == "h2":
            content = "Section Title"
        if variant == "subtitle":
            content = "A compelling subtitle statement"
    elif type == "paragraph":
        if variant == "standard":
            content = "Type your keydown paragraph macros here..."
        if variant == "lead":
            content = "Lead paragraph callout..."
        if variant == "quote":
            content = "\"Inspirational quote or highlighted note.\""
    elif type == "button":
        content = "Interactive Button"
    elif type == "image":
        content = f"https://picsum.photos/700/350?random={Date.now()}"
    elif type == "card":
        content = "Feature Card Title|Detailed description text for this feature block."
    elementsList.push({"id": newBlockId(), "type": type, "variant": variant, "content": content})
    renderDocument()
# Block ids stay unique even when two people add a block in the same millisecond!
def newBlockId():
    return (Date.now() * 1000) + Math.floor(Math.random() * 1000)
def deleteElement(id):
    playAeroClickSound(350, 0.12)
    elementsList = elementsList.filter(lambda el: el.id != id)
    renderDocument()
def updateContent(id, newText):
    item = elementsList.find(lambda el: el.id == id)
    if item:
        item.content = newText
    saveDoc()
# --- Code blocks: live preview in a sandboxed frame ---
def previewDoc(bodyHtml):
    base = location.href.replace(regex("[^/]*$", ""), "")
    return ((((((((("<!DOCTYPE html><html><head><meta charset=\"UTF-8\"><base href=\"" + base) + "\"><link rel=\"stylesheet\" href=\"export-style.css\">") + (pageCode.head or "")) + "<style>body{padding:0;margin:0;display:block;background:transparent}") + (pageCode.css or "")) + "</style></head><body><div class=\"kd-content\">") + bodyHtml) + "</div><script>") + String(pageCode.js or "").replace(regex("<\\/script", "gi"), "<\\/script")) + "</script></body></html>"
def refreshCodePreview(wrapper, html):
    f = wrapper.querySelector(".om-code-prev")
    if f:
        f.srcdoc = previewDoc(html)
codeTimers = {}
def updateCodeBlock(id, ta):
    item = elementsList.find(lambda el: el.id == id)
    if not item:
        return
    item.content = ta.value
    saveDoc()
    clearTimeout(codeTimers[id])
    codeTimers[id] = setTimeout(lambda: refreshCodePreview(ta.closest(".wysiwyg-block"), ta.value), 350)
# --- Render Document Canvas ---
def renderDocument():
    page = document.getElementById("wysiwyg-page")
    page.innerHTML = ""
    elementsList.forEach(lambda item: page.appendChild(buildBlock(item)))
    applyPageLayout()
    if window.BitLang:
        BitLang.hydrate(page)
    saveDoc()
# One block's DOM (live co-editing redraws single blocks with this)!
def buildBlock(item):
    wrapper = document.createElement("div")
    wrapper.className = "wysiwyg-block"
    wrapper.dataset.id = item.id
    bs = blockStyleCss(item)
    if bs:
        wrapper.style.cssText = bs
    innerHTML = ""
    if item.type == "heading":
        const cls = "wysiwyg-h2" if (item.variant == "h2") else ("wysiwyg-subtitle" if (item.variant == "subtitle") else "wysiwyg-h1")
        innerHTML = ("<div class=\"" + String(cls) + "\" contenteditable=\"true\" oninput=\"updateContent(" + String(item.id) + ", this.innerHTML)\" style=\"" + String(("color:" + accentColor) if (item.variant == "h1") else "") + "\">" + String(item.content) + "</div>")
    elif item.type == "paragraph":
        const cls = "wysiwyg-p-lead" if (item.variant == "lead") else ("wysiwyg-p-quote" if (item.variant == "quote") else "wysiwyg-p-standard")
        innerHTML = f"<div class=\"{cls} kd-content\" contenteditable=\"true\" oninput=\"updateContent({item.id}, this.innerHTML)\">{item.content}</div>"
    elif item.type == "button":
        if item.variant == "glass":
            innerHTML = f"<button class=\"btn-glass\" style=\"--om-a:{accentColor}\">{item.content}</button>"
        elif item.variant == "outline":
            innerHTML = f"<button class=\"btn-outline\" style=\"--om-a:{accentColor}\">{item.content}</button>"
        else:
            innerHTML = f"<button class=\"btn-primary\" style=\"--om-a:{accentColor}\">{item.content}</button>"
    elif item.type == "image":
        const cls = "img-avatar" if (item.variant == "avatar") else ("img-card" if (item.variant == "card") else "img-hero")
        innerHTML = f"<img class=\"{cls}\" src=\"{item.content}\">"
    elif item.type == "rich":
        # A Bitbook note (or any rich Keydown HTML), Skills + Tags included!
        innerHTML = f"<div class=\"wysiwyg-rich kd-content\" contenteditable=\"true\" oninput=\"updateContent({item.id}, this.innerHTML)\">{item.content}</div>"
    elif item.type == "html":
        # Raw HTML for experienced users: edit the code, watch the live preview (scripts run in a sandbox)!
        innerHTML = f"<div class=\"om-code-card\"><div class=\"om-code-head\"><b>&lt;/&gt; HTML Block</b><span>Your own HTML (scripts run in the preview and the export)</span></div><textarea class=\"om-code-area\" spellcheck=\"false\" oninput=\"updateCodeBlock({item.id}, this)\"></textarea><iframe class=\"om-code-prev\" sandbox=\"allow-scripts\" title=\"Preview\"></iframe></div>"
    elif item.type == "card":
        const parts = item.content.split("|")
        const cls = "card-glass" if (item.variant == "glass") else "card-border"
        innerHTML = ("\n        <div class=\"" + String(cls) + "\" style=\"--om-a:" + String(accentColor) + "\">\n          <h3 contenteditable=\"true\" style=\"margin-bottom:6px; font-weight:800;\" oninput=\"updateCard(" + String(item.id) + ", 0, this.innerHTML)\">" + String(parts[0]) + "</h3>\n          <p contenteditable=\"true\" style=\"color:#64748b;\" oninput=\"updateCard(" + String(item.id) + ", 1, this.innerHTML)\">" + String(parts[1] or "") + "</p>\n        </div>\n      ")
    wrapper.innerHTML = f"\n      {innerHTML}\n      <div class=\"block-controls\">\n        <button class=\"ctrl-btn\" onclick=\"deleteElement({item.id})\">✕ Remove</button>\n      </div>\n    "
    if item.type == "html":
        const ta = wrapper.querySelector(".om-code-area")
        ta.value = item.content
        refreshCodePreview(wrapper, item.content)
    return wrapper
# --- ROBUST RANGE-BASED KEYDOWN PARSER & FULL TAG REGISTRY ---
@arrow
def _cbjcon_4():
    pageContainer = document.getElementById("wysiwyg-page")
    if not pageContainer:
        return
    def _cbjcon_5(e):
        if (e.key != " ") and (e.key != "Enter"):
            return
        selection = window.getSelection()
        if not selection.rangeCount:
            return
        range = selection.getRangeAt(0)
        container = range.startContainer
        textContent = ""
        if container.nodeType == Node.TEXT_NODE:
            textContent = container.nodeValue.substring(0, range.startOffset)
        else:
            textContent = container.textContent or ""
        # 0. Math: type $x^2$ and press Space (double-click an equation later to edit it)!
        if (((e.key == " ") and (container.nodeType == Node.TEXT_NODE)) and window.RadiiCollab) and window.RadiiCollab.kdRender:
            const mm = regex("(^|[^\\w$])\\$(?=\\S)([^$\\n]*?\\S)\\$$", "").exec(textContent)
            if mm:
                e.preventDefault()
                const tmp = document.createElement("div")
                tmp.innerHTML = window.RadiiCollab.kdRender(("$" + mm[2]) + "$")
                const mathEl = tmp.firstElementChild
                if mathEl:
                    const cut = document.createRange()
                    cut.setStart(container, mm.index + mm[1].length)
                    cut.setEnd(container, range.startOffset)
                    cut.deleteContents()
                    cut.insertNode(mathEl)
                    const after = document.createTextNode(" ")
                    mathEl.after(after)
                    const caret = document.createRange()
                    caret.setStart(after, 1)
                    caret.collapse(True)
                    selection.removeAllRanges()
                    selection.addRange(caret)
                    const mhost = mathEl.parentElement and mathEl.parentElement.closest("[contenteditable=\"true\"]")
                    if mhost:
                        mhost.dispatchEvent(new Event("input", {"bubbles": True}))
                    return
        # 1. Block-Level Double-Colon (::) Macros
        if e.key == " ":
            const trimmed = textContent.trim()
            const blockMacros = ["::pagebreak", "::glass", "::aqua", "::console", "::divider", "::bubble", "::alert", "::media", "::code", "::emerald", "::amber", "::crimson", "::amethyst", "::gsky", "::foldout", "::horizon", "::entry"]
            const divMacro = regex("^::divider\\{([^}]*)\\}$", "").exec(trimmed)
            if blockMacros.includes(trimmed) or divMacro:
                e.preventDefault()
                playAeroClickSound(750, 0.15)
                if container.nodeType == Node.TEXT_NODE:
                    container.nodeValue = container.nodeValue.replace(trimmed, "")
                const newEl = document.createElement("div")
                if trimmed == "::glass":
                    newEl.className = "aero-glass-block"
                    newEl.innerHTML = "Aero Glass Module"
                elif trimmed == "::aqua":
                    newEl.className = "aqua-aero-box"
                    newEl.innerHTML = "<div class=\"aqua-box-content\" contenteditable=\"true\">🌊 Type notes here...</div>"
                elif trimmed == "::console":
                    newEl.className = "writedown-console-block"
                    newEl.innerHTML = "<div class=\"console-block-header\"><span>⚠️ SYSTEM DEBUG CONSOLE</span></div><pre class=\"console-block-content\" contenteditable=\"true\">error: System bounds fault.</pre>"
                elif trimmed == "::pagebreak":
                    newEl.className = "kd-pagebreak"
                    newEl.setAttribute("contenteditable", "false")
                    newEl.title = "Page break: what comes after it starts on a new page!"
                    newEl.innerHTML = "<span>Page break</span>"
                elif divMacro:
                    # ::divider{wavy|Title}: poolside, dual, notched, wavy, dotted, dashed, zigzag, glow, ruler, stitched, bubbles, scallop or aqua
                    const dp = divMacro[1].split("|")
                    let dst = (dp[0] or "").trim().toLowerCase()
                    const dlabel = (dp[1] or "").trim()
                    if ["aqua", "poolside", "dual", "notched", "wavy", "dotted", "dashed", "zigzag", "glow", "ruler", "stitched", "bubbles", "scallop", "neon", "arrows", "fade", "swallow", "triple", "stepped", "crest", "ticket", "gel", "glass", "rim"].indexOf(dst) == (-1):
                        dst = "aqua"
                    const dnamed = ["aqua", "poolside", "dual", "notched", "wavy", "dotted", "dashed", "zigzag", "glow", "ruler", "stitched", "bubbles", "scallop", "neon", "arrows", "fade", "swallow", "triple", "stepped", "crest", "ticket", "gel", "glass", "rim"].indexOf((dp[0] or "").trim().toLowerCase()) != (-1)
                    const dcol = (dp[2] or "").trim().toLowerCase()
                    const dcc = (" kd-div-c-" + dcol) if (dnamed and (["red", "orange", "gold", "yellow", "lime", "green", "turquoise", "teal", "cyan", "blue", "purple", "pink", "slate", "white", "fog", "black"].indexOf(dcol) != (-1))) else ""
                    if ((dst == "aqua") and (not dlabel)) and (not dcc):
                        newEl.className = "aero-liquid-divider"
                    else:
                        newEl.className = (("kd-div kd-div-" + dst) + dcc) + (" kd-div-labeled" if dlabel else "")
                        newEl.setAttribute("contenteditable", "false")
                        const ln = "<i class=\"kd-div-line\"></i>"
                        newEl.innerHTML = ((ln + "<span class=\"kd-div-label\"></span>") + ln) if dlabel else ln
                        if dlabel:
                            newEl.querySelector(".kd-div-label").textContent = dlabel
                elif trimmed == "::divider":
                    newEl.className = "aero-liquid-divider"
                elif trimmed == "::bubble":
                    newEl.className = "aqua-bubble-text"
                    newEl.innerText = "Liquid Stream"
                elif trimmed == "::alert":
                    newEl.className = "tactile-alert-plate"
                    newEl.innerHTML = "<div class=\"alert-icon-orb\">!</div> ⚠️ SYSTEM ALERT"
                elif trimmed == "::code":
                    newEl.className = "writedown-code-block"
                    newEl.innerHTML = "<div class=\"code-block-header\"><span>CODE SPEC</span></div><pre class=\"code-block-content\" contenteditable=\"true\">// Write code lines here...</pre>"
                elif trimmed == "::foldout":
                    newEl.className = "aero-foldout-panel"
                    newEl.innerHTML = "<div class=\"foldout-panel-header\"><div class=\"foldout-arrow-orb\">▲</div><div class=\"foldout-panel-title-input\" contenteditable=\"true\">TITLE</div></div><div class=\"foldout-panel-content\" contenteditable=\"true\"><p>TEXT</p></div>"
                else:
                    newEl.className = "aero-glass-block"
                    newEl.innerHTML = trimmed.toUpperCase()
                range.insertNode(newEl)
                range.collapse(False)
                selection.removeAllRanges()
                selection.addRange(range)
                const host = newEl.parentElement and newEl.parentElement.closest("[contenteditable=\"true\"]")
                if host:
                    host.dispatchEvent(new Event("input", {"bubbles": True}))
                return
        # Inline macros need a caret inside a text node (a caret sitting on an element has no offsets to cut)!
        if container.nodeType != Node.TEXT_NODE:
            return
        # 2. Comprehensive Inline Macro & Tag Registry
        inlineDefinitions = [{"open": "=Y=", "close": "=Y=", "className": "gel-orb gel-y"}, {"open": "=R=", "close": "=R=", "className": "gel-orb gel-r"}, {"open": "=G=", "close": "=G=", "className": "gel-orb gel-g"}, {"open": "=C=", "close": "=C=", "className": "gel-orb gel-c"}, {"open": "=B=", "close": "=B=", "className": "gel-orb gel-b"}, {"open": "=V=", "close": "=V=", "className": "gel-orb gel-v"}, {"open": "=P=", "close": "=P=", "className": "gel-orb gel-p"}, {"open": "=O=", "close": "=O=", "className": "gel-orb gel-o"}, {"open": "=MG=", "close": "=MG=", "className": "gel-orb gel-mg"}, {"open": "=LM=", "close": "=LM=", "className": "gel-orb gel-lm"}, {"open": "=AQ=", "close": "=AQ=", "className": "gel-orb gel-aq"}, {"open": "=SL=", "close": "=SL=", "className": "gel-orb gel-sl"}, {"open": ";RU;", "close": ";RU;", "className": "gel-stone gel-st-ru"}, {"open": ";CN;", "close": ";CN;", "className": "gel-stone gel-st-cn"}, {"open": ";AM;", "close": ";AM;", "className": "gel-stone gel-st-am"}, {"open": ";CT;", "close": ";CT;", "className": "gel-stone gel-st-ct"}, {"open": ";PD;", "close": ";PD;", "className": "gel-stone gel-st-pd"}, {"open": ";EM;", "close": ";EM;", "className": "gel-stone gel-st-em"}, {"open": ";JD;", "close": ";JD;", "className": "gel-stone gel-st-jd"}, {"open": ";TQ;", "close": ";TQ;", "className": "gel-stone gel-st-tq"}, {"open": ";TZ;", "close": ";TZ;", "className": "gel-stone gel-st-tz"}, {"open": ";SP;", "close": ";SP;", "className": "gel-stone gel-st-sp"}, {"open": ";LP;", "close": ";LP;", "className": "gel-stone gel-st-lp"}, {"open": ";AT;", "close": ";AT;", "className": "gel-stone gel-st-at"}, {"open": ";RQ;", "close": ";RQ;", "className": "gel-stone gel-st-rq"}, {"open": ";OX;", "close": ";OX;", "className": "gel-stone gel-st-ox"}, {"open": "=+Y+=", "close": "=+Y+=", "className": "gel-beacon-chip gel-beacon-y"}, {"open": "=+R+=", "close": "=+R+=", "className": "gel-beacon-chip gel-beacon-r"}, {"open": "=+G+=", "close": "=+G+=", "className": "gel-beacon-chip gel-beacon-g"}, {"open": "=+C+=", "close": "=+C+=", "className": "gel-beacon-chip gel-beacon-c"}, {"open": "=+B+=", "close": "=+B+=", "className": "gel-beacon-chip gel-beacon-b"}, {"open": "=+V+=", "close": "=+V+=", "className": "gel-beacon-chip gel-beacon-v"}, {"open": "=+P+=", "close": "=+P+=", "className": "gel-beacon-chip gel-beacon-p"}, {"open": "=+O+=", "close": "=+O+=", "className": "gel-beacon-chip gel-beacon-o"}, {"open": "=+MG+=", "close": "=+MG+=", "className": "gel-beacon-chip gel-beacon-mg"}, {"open": "=+LM+=", "close": "=+LM+=", "className": "gel-beacon-chip gel-beacon-lm"}, {"open": "=+AQ+=", "close": "=+AQ+=", "className": "gel-beacon-chip gel-beacon-aq"}, {"open": "=+SL+=", "close": "=+SL+=", "className": "gel-beacon-chip gel-beacon-sl"}, {"open": "!!R!", "close": "!!", "className": "gel-ticket-chip gel-ticket-red"}, {"open": "!!O!", "close": "!!", "className": "gel-ticket-chip gel-ticket-orange"}, {"open": "!!GL!", "close": "!!", "className": "gel-ticket-chip gel-ticket-gold"}, {"open": "!!Y!", "close": "!!", "className": "gel-ticket-chip gel-ticket-yellow"}, {"open": "!!L!", "close": "!!", "className": "gel-ticket-chip gel-ticket-lime"}, {"open": "!!G!", "close": "!!", "className": "gel-ticket-chip gel-ticket-green"}, {"open": "!!TU!", "close": "!!", "className": "gel-ticket-chip gel-ticket-turquoise"}, {"open": "!!T!", "close": "!!", "className": "gel-ticket-chip gel-ticket-teal"}, {"open": "!!C!", "close": "!!", "className": "gel-ticket-chip gel-ticket-cyan"}, {"open": "!!B!", "close": "!!", "className": "gel-ticket-chip gel-ticket-blue"}, {"open": "!!PR!", "close": "!!", "className": "gel-ticket-chip gel-ticket-purple"}, {"open": "!!PK!", "close": "!!", "className": "gel-ticket-chip gel-ticket-pink"}, {"open": "!!W!", "close": "!!", "className": "gel-ticket-chip gel-ticket-white"}, {"open": "!!FG!", "close": "!!", "className": "gel-ticket-chip gel-ticket-fog"}, {"open": "!!SL!", "close": "!!", "className": "gel-ticket-chip gel-ticket-slate"}, {"open": "!!BK!", "close": "!!", "className": "gel-ticket-chip gel-ticket-black"}, {"open": "??R?", "close": "??", "className": "gel-arrow-chip gel-arrow-red"}, {"open": "??O?", "close": "??", "className": "gel-arrow-chip gel-arrow-orange"}, {"open": "??GL?", "close": "??", "className": "gel-arrow-chip gel-arrow-gold"}, {"open": "??Y?", "close": "??", "className": "gel-arrow-chip gel-arrow-yellow"}, {"open": "??L?", "close": "??", "className": "gel-arrow-chip gel-arrow-lime"}, {"open": "??G?", "close": "??", "className": "gel-arrow-chip gel-arrow-green"}, {"open": "??TU?", "close": "??", "className": "gel-arrow-chip gel-arrow-turquoise"}, {"open": "??T?", "close": "??", "className": "gel-arrow-chip gel-arrow-teal"}, {"open": "??C?", "close": "??", "className": "gel-arrow-chip gel-arrow-cyan"}, {"open": "??B?", "close": "??", "className": "gel-arrow-chip gel-arrow-blue"}, {"open": "??PR?", "close": "??", "className": "gel-arrow-chip gel-arrow-purple"}, {"open": "??PK?", "close": "??", "className": "gel-arrow-chip gel-arrow-pink"}, {"open": "??W?", "close": "??", "className": "gel-arrow-chip gel-arrow-white"}, {"open": "??FG?", "close": "??", "className": "gel-arrow-chip gel-arrow-fog"}, {"open": "??SL?", "close": "??", "className": "gel-arrow-chip gel-arrow-slate"}, {"open": "??BK?", "close": "??", "className": "gel-arrow-chip gel-arrow-black"}, {"open": ",,R,", "close": ",,", "className": "gel-dogear-chip gel-dogear-red"}, {"open": ",,O,", "close": ",,", "className": "gel-dogear-chip gel-dogear-orange"}, {"open": ",,GL,", "close": ",,", "className": "gel-dogear-chip gel-dogear-gold"}, {"open": ",,Y,", "close": ",,", "className": "gel-dogear-chip gel-dogear-yellow"}, {"open": ",,L,", "close": ",,", "className": "gel-dogear-chip gel-dogear-lime"}, {"open": ",,G,", "close": ",,", "className": "gel-dogear-chip gel-dogear-green"}, {"open": ",,TU,", "close": ",,", "className": "gel-dogear-chip gel-dogear-turquoise"}, {"open": ",,T,", "close": ",,", "className": "gel-dogear-chip gel-dogear-teal"}, {"open": ",,C,", "close": ",,", "className": "gel-dogear-chip gel-dogear-cyan"}, {"open": ",,B,", "close": ",,", "className": "gel-dogear-chip gel-dogear-blue"}, {"open": ",,PR,", "close": ",,", "className": "gel-dogear-chip gel-dogear-purple"}, {"open": ",,PK,", "close": ",,", "className": "gel-dogear-chip gel-dogear-pink"}, {"open": ",,W,", "close": ",,", "className": "gel-dogear-chip gel-dogear-white"}, {"open": ",,FG,", "close": ",,", "className": "gel-dogear-chip gel-dogear-fog"}, {"open": ",,SL,", "close": ",,", "className": "gel-dogear-chip gel-dogear-slate"}, {"open": ",,BK,", "close": ",,", "className": "gel-dogear-chip gel-dogear-black"}, {"open": "__R_", "close": "__", "className": "gel-keycap-chip gel-keycap-red"}, {"open": "__O_", "close": "__", "className": "gel-keycap-chip gel-keycap-orange"}, {"open": "__GL_", "close": "__", "className": "gel-keycap-chip gel-keycap-gold"}, {"open": "__Y_", "close": "__", "className": "gel-keycap-chip gel-keycap-yellow"}, {"open": "__L_", "close": "__", "className": "gel-keycap-chip gel-keycap-lime"}, {"open": "__G_", "close": "__", "className": "gel-keycap-chip gel-keycap-green"}, {"open": "__TU_", "close": "__", "className": "gel-keycap-chip gel-keycap-turquoise"}, {"open": "__T_", "close": "__", "className": "gel-keycap-chip gel-keycap-teal"}, {"open": "__C_", "close": "__", "className": "gel-keycap-chip gel-keycap-cyan"}, {"open": "__B_", "close": "__", "className": "gel-keycap-chip gel-keycap-blue"}, {"open": "__PR_", "close": "__", "className": "gel-keycap-chip gel-keycap-purple"}, {"open": "__PK_", "close": "__", "className": "gel-keycap-chip gel-keycap-pink"}, {"open": "__W_", "close": "__", "className": "gel-keycap-chip gel-keycap-white"}, {"open": "__FG_", "close": "__", "className": "gel-keycap-chip gel-keycap-fog"}, {"open": "__SL_", "close": "__", "className": "gel-keycap-chip gel-keycap-slate"}, {"open": "__BK_", "close": "__", "className": "gel-keycap-chip gel-keycap-black"}, {"open": "&&", "close": "&&", "className": "spark-text"}, {"open": "&", "close": "&", "className": "sparklet-text", "hug": True}, {"open": "~G~", "close": "~G~", "className": "gel-green-flash"}, {"open": "~U~", "close": "~U~", "className": "liquid-underline"}, {"open": "~B~", "close": "~B~", "className": "glossy-border-badge"}, {"open": "~S~", "close": "~S~", "className": "cyber-glow-spark"}, {"open": "~L~", "close": "~L~", "className": "liquid-text-glow"}, {"open": "~M~", "close": "~M~", "className": "reflected-text-block", "isMirror": True}, {"open": "~E~", "close": "~E~", "className": "embossed-glass-text"}, {"open": "~W~", "close": "~W~", "className": "kinetic-wave-text", "isWave": True}, {"open": "`", "close": "`", "tagName": "code"}, {"open": "**", "close": "**", "tagName": "strong"}, {"open": "*", "close": "*", "tagName": "em", "isItalic": True}, {"open": "!#A#", "close": "#", "className": "aero-tag-chip tag-chip-a"}, {"open": "!#G#", "close": "#", "className": "aero-tag-chip tag-chip-g"}, {"open": "!#O#", "close": "#", "className": "aero-tag-chip tag-chip-o"}, {"open": "!#R#", "close": "#", "className": "aero-tag-chip tag-chip-r"}, {"open": "!#PR#", "close": "#", "className": "aero-tag-chip tag-chip-pr"}, {"open": "!#PK#", "close": "#", "className": "aero-tag-chip tag-chip-pk"}, {"open": "!#Y#", "close": "#", "className": "aero-tag-chip tag-chip-y"}, {"open": "!#SL#", "close": "#", "className": "aero-tag-chip tag-chip-sl"}, {"open": "#C#", "close": "#", "className": "gel-bubble-chip gel-chip-cyan"}, {"open": "#O#", "close": "#", "className": "gel-bubble-chip gel-chip-orange"}, {"open": "#G#", "close": "#", "className": "gel-bubble-chip gel-chip-green"}, {"open": "#R#", "close": "#", "className": "gel-bubble-chip gel-chip-red"}, {"open": "#PR#", "close": "#", "className": "gel-bubble-chip gel-chip-purple"}, {"open": "#PK#", "close": "#", "className": "gel-bubble-chip gel-chip-pink"}, {"open": "#Y#", "close": "#", "className": "gel-bubble-chip gel-chip-yellow"}, {"open": "#B#", "close": "#", "className": "gel-bubble-chip gel-chip-blue"}, {"open": "#L#", "close": "#", "className": "gel-bubble-chip gel-chip-lime"}, {"open": "#T#", "close": "#", "className": "gel-bubble-chip gel-chip-teal"}, {"open": "#GL#", "close": "#", "className": "gel-bubble-chip gel-chip-gold"}, {"open": "#SL#", "close": "#", "className": "gel-bubble-chip gel-chip-slate"}, {"open": "#W#", "close": "#", "className": "gel-bubble-chip gel-chip-white"}, {"open": "#BK#", "close": "#", "className": "gel-bubble-chip gel-chip-black"}, {"open": "#FG#", "close": "#", "className": "gel-bubble-chip gel-chip-fog"}, {"open": "#TU#", "close": "#", "className": "gel-bubble-chip gel-chip-turquoise"}, {"open": "~WD~", "close": "~WD~", "className": "gel-chip-waterdrop"}, {"open": "~SF~", "close": "~SF~", "className": "gel-chip-solarflare"}, {"open": "~AW~", "close": "~AW~", "className": "gel-chip-aurorawave"}, {"open": "~FN~", "close": "~FN~", "className": "applet-foldout-tab"}, {"open": "~TS~", "close": "~TS~", "className": "applet-aqua-switch", "isToggle": True}, {"open": "~SM~", "close": "~SM~", "className": "applet-glass-stamp"}, {"open": "~TB~", "close": "~TB~", "className": "applet-state-button state-green", "isStateToggle": True}, {"open": "~VD~", "close": "~VD~", "className": "applet-volume-dial", "isVolumeDial": True}, {"open": "~BC~", "close": "~BC~", "className": "applet-battery-cell", "isBatteryCell": True}, {"open": "~CD~", "close": "~CD~", "className": "applet-calendar-desk"}, {"open": "~SR~", "close": "~SR~", "className": "applet-star-rating"}, {"open": "~CC~", "close": "~CC~", "className": "applet-counter-badge"}, {"open": "~LK~", "close": "~LK~", "className": "applet-security-latch", "isSecurityLatch": True}, {"open": "~PR~", "close": "~PR~", "className": "applet-playback-ribbon"}, {"open": "~CR~", "close": "~CR~", "className": "applet-cpu-gauge"}, {"open": "~SI~", "close": "~SI~", "className": "applet-stepper-mesh"}, {"open": "~MP~", "close": "~MP~", "className": "effect-mercury-pearl"}, {"open": "~PG~", "close": "~PG~", "className": "effect-prism-refract"}, {"open": "~CB~", "close": "~CB~", "className": "effect-screen-cavity"}, {"open": "~OA~", "close": "~OA~", "className": "effect-abyssal-plate"}, {"open": "~MM~", "close": "~MM~", "className": "effect-metallic-mesh"}, {"open": "~FE~", "close": "~FE~", "className": "effect-fluid-expand"}, {"open": "~MR~", "close": "~MR~", "className": "effect-metric-cavity"}, {"open": "~PO~", "close": "~PO~", "className": "effect-pearl-orb"}, {"open": "~LF~", "close": "~LF~", "className": "effect-lens-flare"}, {"open": "~DS~", "close": "~DS~", "className": "effect-drop-shadow-window"}, {"open": "~GL~", "close": "~GL~", "className": "effect-glow-tube"}, {"open": "~HB~", "close": "~HB~", "className": "effect-hardware-bevel"}, {"open": "~IS~", "close": "~IS~", "className": "effect-screen-segment"}, {"open": "~GC~", "close": "~GC~", "className": "effect-gel-capsule"}, {"open": "~KO~", "close": "~KO~", "className": "effect-fluid-orbit"}, {"open": "~XG~", "close": "~XG~", "className": "effect-xray-glass"}, {"open": "~ORB~", "close": "~ORB~", "className": "applet-hydro-orb orb-blue"}, {"open": "~WL~", "close": "~WL~", "className": "effect-waveform-line"}, {"open": "~PM~", "close": "~PM~", "className": "effect-plasma-gel"}, {"open": "~SLS~", "close": "~SLS~", "className": "applet-lock-slider"}, {"open": "~VM~", "close": "~VM~", "className": "applet-gadget-clock"}, {"open": "~WB~", "close": "~WB~", "className": "effect-water-bubble"}, {"open": "~GLO~", "close": "~GLO~", "className": "effect-glow-tracer"}, {"open": "~MT~", "close": "~MT~", "className": "applet-metal-trigger"}, {"open": "~IC~", "close": "~IC~", "className": "applet-inset-check"}, {"open": "~ST~", "close": "~ST~", "className": "effect-shimmer-title"}, {"open": "~WD-Y~", "close": "~", "className": "droplet-amber"}, {"open": "~WD-R~", "close": "~", "className": "droplet-crimson"}, {"open": "~WD-PK~", "close": "~", "className": "droplet-fuchsia"}, {"open": "~WD-PR~", "close": "~", "className": "droplet-amethyst"}, {"open": "~WD-O~", "close": "~", "className": "droplet-tangerine"}, {"open": "~WD-SL~", "close": "~", "className": "droplet-slate"}, {"open": "~FUNC~", "close": "~FUNC~", "className": "dev-chip-function"}, {"open": "~VAR~", "close": "~VAR~", "className": "dev-chip-variable"}, {"open": "~HEX~", "close": "~HEX~", "className": "dev-chip-hex"}, {"open": "~STR~", "close": "~STR~", "className": "dev-chip-string"}, {"open": "~RS~", "close": "~RS~", "className": "av-chip-radar-sweep"}, {"open": "~HD~", "close": "~HD~", "className": "av-chip-heading"}, {"open": "~AL~", "close": "~AL~", "className": "av-chip-altimeter"}, {"open": "~SG~", "close": "~SG~", "className": "av-chip-signal"}, {"open": "~PP-C~", "close": "~", "className": "megachip-plasma plasma-cyan"}, {"open": "~PP-O~", "close": "~", "className": "megachip-plasma plasma-orange"}, {"open": "~PP-R~", "close": "~", "className": "megachip-plasma plasma-crimson"}, {"open": "~PP-L~", "close": "~", "className": "megachip-plasma plasma-lime"}, {"open": "~GB-B~", "close": "~", "className": "megachip-glass-bracket bracket-blue"}, {"open": "~GB-PR~", "close": "~", "className": "megachip-glass-bracket bracket-amethyst"}, {"open": "~GB-PK~", "close": "~", "className": "megachip-glass-bracket bracket-fuchsia"}, {"open": "~GB-Y~", "close": "~", "className": "megachip-glass-bracket bracket-amber"}, {"open": "~CN-SL~", "close": "~", "className": "megachip-circuit-node circuit-slate"}, {"open": "~CN-T~", "close": "~", "className": "megachip-circuit-node circuit-teal"}, {"open": "~CN-GL~", "close": "~", "className": "megachip-circuit-node circuit-gold"}, {"open": "~CN-R~", "close": "~", "className": "megachip-circuit-node circuit-ruby"}, {"open": "~DR~", "close": "~DR~", "className": "jr-chip-date-plate"}, {"open": "~MD~", "close": "~MD~", "className": "jr-chip-mood"}, {"open": "~VO~", "close": "~VO~", "className": "jr-chip-voice-tag"}, {"open": "~WX~", "close": "~WX~", "className": "jr-chip-weather"}, {"open": "~WS~", "close": "~WS~", "className": "jr-chip-wax-stamp"}, {"open": "~B-B~", "close": "~", "className": "aero-glass-badge-chip badge-frame-sky"}, {"open": "~B-G~", "close": "~", "className": "aero-glass-badge-chip badge-frame-emerald"}, {"open": "~B-O~", "close": "~", "className": "aero-glass-badge-chip badge-frame-orange"}, {"open": "~B-R~", "close": "~", "className": "aero-glass-badge-chip badge-frame-crimson"}, {"open": "~B-PR~", "close": "~", "className": "aero-glass-badge-chip badge-frame-amethyst"}, {"open": "~B-PK~", "close": "~", "className": "aero-glass-badge-chip badge-frame-rose"}, {"open": "~B-Y~", "close": "~", "className": "aero-glass-badge-chip badge-frame-gold"}, {"open": "~TL~", "close": "~TL~", "className": "effect-tinted-lens"}, {"open": "~NO~", "close": "~NO~", "className": "applet-neon-node node-cyan"}, {"open": "~SL~", "close": "~SL~", "className": "effect-audio-stream-loop"}, {"open": "~BG~", "close": "~BG~", "className": "effect-biogel-capsule"}, {"open": "~LS~", "close": "~LS~", "className": "applet-latch-toggle"}, {"open": "~TIM~", "close": "~TIM~", "className": "applet-gadget-system-clock"}, {"open": "~FT~", "close": "~FT~", "className": "jr-folder-tab"}, {"open": "~PT~", "close": "~PT~", "className": "jr-progress-capsule"}, {"open": "~MC~", "close": "~MC~", "className": "jr-digital-counter"}, {"open": "~RD~", "close": "~RD~", "className": "jr-dot-matrix"}, {"open": "~LL~", "close": "~ST~", "className": "jr-latch-lock"}, {"open": "~WR~", "close": "~WR~", "className": "effect-neon-ribbon"}, {"open": "~DH-B~", "close": "~", "className": "aero-duplex-input-chassis duplex-chassis-sky", "isMultiDuplex": True}, {"open": "~DH-G~", "close": "~", "className": "aero-duplex-input-chassis duplex-chassis-emerald", "isMultiDuplex": True}, {"open": "~DH-O~", "close": "~", "className": "aero-duplex-input-chassis duplex-chassis-orange", "isMultiDuplex": True}, {"open": "~DH-PR~", "close": "~", "className": "aero-duplex-input-chassis duplex-chassis-amethyst", "isMultiDuplex": True}, {"open": "~SH-B~", "close": "~", "className": "gel-chip-swayed swayed-sky"}, {"open": "~SH-G~", "close": "~", "className": "gel-chip-swayed swayed-emerald"}, {"open": "~SH-O~", "close": "~", "className": "gel-chip-swayed swayed-orange"}, {"open": "~SH-PR~", "close": "~", "className": "gel-chip-swayed swayed-amethyst"}, {"open": "~PH-B~", "close": "~", "className": "gel-chip-pill-variant pill-sky"}, {"open": "~PH-G~", "close": "~", "className": "gel-chip-pill-variant pill-emerald"}, {"open": "~PH-O~", "close": "~", "className": "gel-chip-pill-variant pill-orange"}, {"open": "~PH-PR~", "close": "~", "className": "gel-chip-pill-variant pill-amethyst"}, {"open": "~PC-Y~", "close": "~", "className": "gel-chip-pastel pastel-yellow"}, {"open": "~PC-B~", "close": "~", "className": "gel-chip-pastel pastel-blue"}, {"open": "~PC-G~", "close": "~", "className": "gel-chip-pastel pastel-green"}, {"open": "~PC-PK~", "close": "~", "className": "gel-chip-pastel pastel-pink"}, {"open": "~PC-PR~", "close": "~", "className": "gel-chip-pastel pastel-purple"}, {"open": "~PC-O~", "close": "~", "className": "gel-chip-pastel pastel-orange"}, {"open": "~DR-O~", "close": "~", "className": "gel-chip-droplet-ribbon droplet-ribbon-tangerine"}, {"open": "~DR-Y~", "close": "~", "className": "gel-chip-droplet-ribbon droplet-ribbon-citrus"}, {"open": "~DR-G~", "close": "~", "className": "gel-chip-droplet-ribbon droplet-ribbon-emerald"}, {"open": "~DR-B~", "close": "~", "className": "gel-chip-droplet-ribbon droplet-ribbon-sapphire"}, {"open": "~DR-PR~", "close": "~", "className": "gel-chip-droplet-ribbon droplet-ribbon-amethyst"}, {"open": "~DR-PK~", "close": "~", "className": "gel-chip-droplet-ribbon droplet-ribbon-fuchsia"}, {"open": "~DR-R~", "close": "~", "className": "gel-chip-droplet-ribbon droplet-ribbon-crimson"}, {"open": "~DR-SL~", "close": "~", "className": "gel-chip-droplet-ribbon droplet-ribbon-slate"}].concat(window.OMICRON_EXTRA_DEFS or [], window.OMICRON_NEW_DEFS or [])
        for def_ in inlineDefinitions:
            let openIdx = textContent.indexOf(def_.open)
            # a lone & (&sparklet&) must hug its words, not sit inside a word (AT&T) or be part of &&: find the first pair that does
            let hugEnd = -1
            if def_.hug:
                const hm = regex("(^|[^\\w&])&(?=[^\\s&])([^\\s&](?:[^&\\n]*[^\\s&])?)&(?![\\w&])", "").exec(textContent)
                if not hm:
                    continue
                openIdx = hm.index + hm[1].length
                hugEnd = (openIdx + 1) + hm[2].length
            if openIdx == (-1):
                continue
            let closeIdx = hugEnd if (hugEnd != (-1)) else textContent.indexOf(def_.close, openIdx + def_.open.length)
            if closeIdx == (-1):
                continue
            e.preventDefault()
            playAeroClickSound(850, 0.12)
            const targetText = textContent.substring(openIdx + def_.open.length, closeIdx).trim()
            const targetRange = document.createRange()
            targetRange.setStart(container, openIdx)
            targetRange.setEnd(container, closeIdx + def_.close.length)
            targetRange.deleteContents()
            let newNode
            if def_.isMultiDuplex:
                newNode = document.createElement("div")
                newNode.className = def_.className
                newNode.setAttribute("contenteditable", "false")
                const leftInput = document.createElement("div")
                leftInput.className = "input-left"
                leftInput.setAttribute("contenteditable", "true")
                leftInput.innerText = targetText or "Left"
                const rightInput = document.createElement("div")
                rightInput.className = "input-right"
                rightInput.setAttribute("contenteditable", "true")
                rightInput.innerText = "Right"
                newNode.appendChild(leftInput)
                newNode.appendChild(rightInput)
            else:
                newNode = document.createElement(def_.tagName or "span")
                newNode.className = def_.className or ""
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
            # Interactive Applet Behaviors
            if def_.isToggle:
                newNode.innerHTML = f"<span>{targetText}</span><div class=\"switch-pill\"></div>"
                def _cbjcon_6():
                    playAeroClickSound(650, 0.08)
                    newNode.classList.toggle("turned-on")
                newNode.addEventListener("click", _cbjcon_6)
            if def_.isStateToggle:
                newNode.innerText = targetText
                def _cbjcon_7():
                    if newNode.classList.contains("state-green"):
                        playAeroClickSound(400, 0.12)
                        newNode.classList.remove("state-green")
                        newNode.classList.add("state-red")
                    else:
                        playAeroClickSound(650, 0.08)
                        newNode.classList.remove("state-red")
                        newNode.classList.add("state-green")
                newNode.addEventListener("click", _cbjcon_7)
            if def_.isVolumeDial:
                newNode.innerHTML = f"<span>{targetText}: 0%</span><div class=\"dial-knob\"></div>"
                let level = 0
                def _cbjcon_8():
                    level = (level + 25) % 125
                    newNode.querySelector("span").innerText = f"{targetText}: {level}%"
                    newNode.querySelector(".dial-knob").style.transform = f"rotate({(level / 100) * 270}deg)"
                    playAeroClickSound(400 + (level * 2), 0.08)
                newNode.addEventListener("click", _cbjcon_8)
            if def_.isBatteryCell:
                newNode.innerHTML = f"<span>{targetText}</span><div class=\"battery-juice-grid\"><div class=\"juice-block\"></div><div class=\"juice-block\"></div><div class=\"juice-block\"></div></div>"
                let capacity = 3
                def _cbjcon_9():
                    capacity = 3 if (capacity == 0) else (capacity - 1)
                    playAeroClickSound(300 + (capacity * 100), 0.1)
                    blocks = newNode.querySelectorAll(".juice-block")
                    @arrow
                    def _cbjcon_10(block, idx):
                        if idx < capacity:
                            block.classList.remove("drain")
                        else:
                            block.classList.add("drain")
                    blocks.forEach(_cbjcon_10)
                newNode.addEventListener("click", _cbjcon_9)
            if def_.isSecurityLatch:
                newNode.innerHTML = f"<span class=\"latch-icon-frame\">🔒</span> <span>{targetText}: LOCKED</span>"
                let locked = True
                def _cbjcon_11():
                    locked = not locked
                    if not locked:
                        playAeroClickSound(900, 0.15)
                        newNode.classList.add("latch-unlocked")
                        newNode.querySelector(".latch-icon-frame").innerText = "🔓"
                        newNode.querySelector("span:not(.latch-icon-frame)").innerText = f"{targetText}: OPEN"
                    else:
                        playAeroClickSound(350, 0.12)
                        newNode.classList.remove("latch-unlocked")
                        newNode.querySelector(".latch-icon-frame").innerText = "🔒"
                        newNode.querySelector("span:not(.latch-icon-frame)").innerText = f"{targetText}: LOCKED"
                newNode.addEventListener("click", _cbjcon_11)
            targetRange.insertNode(newNode)
            const afterRange = document.createRange()
            afterRange.setStartAfter(newNode)
            afterRange.collapse(True)
            selection.removeAllRanges()
            selection.addRange(afterRange)
            const host2 = newNode.parentElement and newNode.parentElement.closest("[contenteditable=\"true\"]")
            if host2:
                host2.dispatchEvent(new Event("input", {"bubbles": True}))
            break
    pageContainer.addEventListener("keydown", _cbjcon_5)
document.addEventListener("DOMContentLoaded", _cbjcon_4)
def clearPage():
    playAeroClickSound(400, 0.1)
    elementsList = []
    renderDocument()
def exportBodyHTML():
    bodyHTML = ""
    @arrow
    def _cbjcon_12(item):
        inner = ""
        if item.type == "heading":
            const tag = "h2" if (item.variant == "h2") else ("p" if (item.variant == "subtitle") else "h1")
            const cls = "wysiwyg-h2" if (item.variant == "h2") else ("wysiwyg-subtitle" if (item.variant == "subtitle") else "wysiwyg-h1")
            inner = ("<" + String(tag) + " class=\"" + String(cls) + "\"" + String(f" style=\"color:{accentColor}\"" if (item.variant == "h1") else "") + ">" + String(item.content) + "</" + String(tag) + ">")
        elif item.type == "paragraph":
            const cls = "wysiwyg-p-lead" if (item.variant == "lead") else ("wysiwyg-p-quote" if (item.variant == "quote") else "wysiwyg-p-standard")
            inner = f"<div class=\"{cls} kd-content\">{item.content}</div>"
        elif item.type == "button":
            const cls = "btn-glass" if (item.variant == "glass") else ("btn-outline" if (item.variant == "outline") else "btn-primary")
            inner = f"<button class=\"{cls}\" style=\"--om-a:{accentColor}\">{item.content}</button>"
        elif item.type == "image":
            const cls = "img-avatar" if (item.variant == "avatar") else ("img-card" if (item.variant == "card") else "img-hero")
            inner = f"<img class=\"{cls}\" src=\"{item.content}\" alt=\"\">"
        elif item.type == "rich":
            inner = f"<div class=\"wysiwyg-rich kd-content\">{item.content}</div>"
        elif item.type == "html":
            inner = item.content
        elif item.type == "card":
            const parts = String(item.content).split("|")
            const cls = "card-glass" if (item.variant == "glass") else "card-border"
            inner = ("<div class=\"" + String(cls) + "\" style=\"--om-a:" + String(accentColor) + "\">\n    <h3>" + String(parts[0]) + "</h3>\n    <p>" + String(parts[1] or "") + "</p>\n  </div>")
        bs = blockStyleCss(item)
        bodyHTML += ("  <div class=\"omicron-block\"" + String(f" style=\"{bs}\"" if bs else "") + ">" + String(inner) + "</div>\n")
    elementsList.forEach(_cbjcon_12)
    return bodyHTML
# Pages holding BitLang programs carry the tiny runtime so they play when exported!
blSrc = ""
bbSrc = ""
@arrow
def _cbjcon_13(t):
    blSrc = t
@arrow
def _cbjcon_14():
    pass
fetch("bitlang.js?v=20261219p").then(lambda r: r.text()).then(_cbjcon_13).catch(_cbjcon_14)
@arrow
def _cbjcon_15(t):
    bbSrc = t
@arrow
def _cbjcon_16():
    pass
fetch("bb-lite.js?v=20261219p").then(lambda r: r.text()).then(_cbjcon_15).catch(_cbjcon_16)
def blExportScript():
    body = exportBodyHTML()
    hasProg = regex("bl-prog", "").test(body)
    hasSong = regex("bb-chip", "").test(body)
    if (not hasProg) and (not hasSong):
        return ""
    safe = lambda t: t.replace(regex("<\\/script", "gi"), "<\\/script")
    out = "\n<script>\n"
    if hasProg and blSrc:
        out += safe(blSrc) + "\n"
    # songs in exported pages load the player from the live site!
    if bbSrc:
        out += ("window.BB_SYNTH_URL='https://radii-office.com/omicron/abyssbox_synth.min.js';\n" + safe(bbSrc)) + "\n"
    if hasProg and blSrc:
        out += "BitLang.hydrate(document);\n"
    return out + "</script>"
def generateExportHTML(inlineCss):
    width = (document.getElementById("canvas-width-select") or {}).value or "720px"
    styleTag = f"<style>\n{inlineCss}\n</style>" if inlineCss else "<link rel=\"stylesheet\" href=\"Style.css\">"
    return ("<!DOCTYPE html>\n<html lang=\"en\">\n<head>\n  <meta charset=\"UTF-8\">\n  <meta name=\"viewport\" content=\"width=device-width, initial-scale=1.0\">\n  <title>Exported Webpage</title>\n  <link rel=\"stylesheet\" href=\"https://fonts.googleapis.com/css2?family=JetBrains+Mono:wght@400;500;700;800&display=swap\">\n  " + String(styleTag) + String(f"\n  <style>\n{pageCode.css}\n  </style>" if pageCode.css else "") + String(f"\n  {pageCode.head}" if pageCode.head else "") + "\n</head>\n<body>\n<main class=\"page-paper\" style=\"width:" + String(width) + ";" + String(pageFlexCss()) + "\">\n" + String(exportBodyHTML().replace(regex("<button[^>]*class=\"bl-chip-edit\"[^>]*>[^<]*<\\/button>", "g"), "")) + "</main>" + String(blExportScript()) + String(("\n<script>\n" + String(String(pageCode.js).replace(regex("<\\/script", "gi"), "<\\/script")) + "\n</script>") if pageCode.js else "") + "\n</body>\n</html>")
def openExportModal():
    playAeroClickSound(750, 0.12)
    document.getElementById("export-textarea").value = generateExportHTML()
    document.getElementById("export-modal").classList.add("active")
def closeExportModal():
    document.getElementById("export-modal").classList.remove("active")
def copyCodeToClipboard():
    textarea = document.getElementById("export-textarea")
    textarea.select()
    navigator.clipboard.writeText(textarea.value)
    btn = document.getElementById("copy-btn")
    btn.innerText = "✅ COPIED!"
    js(r"""setTimeout(() => btn.innerText = '📋 COPY TO CLIPBOARD', 2000);""")
# Initial Load
if window.__omicronWidth:
    updateCanvasWidth(window.__omicronWidth)
renderDocument()
