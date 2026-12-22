# radix: js
# (This is the last part of Keydown.js: scripts/build_keydown_js.mjs puts it after the engine's pieces.)
kdDoc = window.kdDoc
def kdEsc(s):
    def replace_c(c):
        return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c]
    return String("" if s == None else s).replace(regex(r'[&<>"]', "g"), replace_c)
def classKey(c):
    return String(c or "").trim().split(regex(r"\s+", "")).filter(Boolean).sort().join(" ")
# Applets: the document engine draws them as plain chips; the portable renderer knows their working insides
APPLETS = Map()
def each_d_iyg3(d):
    kind = Portable.kdKindFor(d)
    if d.cls and kind and kind != "em" and kind != "duplex" and not APPLETS.has(classKey(d.cls)):
        APPLETS.set(classKey(d.cls), kind)
Portable.KD_ALL.forEach(each_d_iyg3)
# Math is drawn by KaTeX (the same version the site uses), loaded the first time an equation shows up
KATEX = "https://cdn.jsdelivr.net/npm/katex@0.16.11/dist/"
katexLoading = None
def ensureMath(root):
    if window.katex or not root.querySelector(".kd-math"):
        if window.katex and window.kdMathRefresh:
            window.kdMathRefresh(root)
        return
    if katexLoading:
        return
    def fn_resolve(resolve):
        link = document.createElement("link")
        link.rel = "stylesheet"
        link.href = KATEX + "katex.min.css"
        document.head.appendChild(link)
        s = document.createElement("script")
        s.src = KATEX + "katex.min.js"
        def onload_2():
            try:
                window.kdMathRefresh and window.kdMathRefresh()
            except Exception as e:
                pass
            resolve(True)
        s.onload = onload_2
        def onerror_2():
            return resolve(False)
        s.onerror = onerror_2
        document.head.appendChild(s)
    katexLoading = Promise(fn_resolve)
# @@ink drawings: the layer lives at the top of its document (its strokes are measured from the document's corner),
# the document is where it is anchored (.keydown-doc is position: relative), and it covers the whole document
def inkLayers(root):
    layers = Array.from(root.querySelectorAll("svg.an-ink-layer"))
    if not layers.length:
        return
    def each_layer(layer, i):
        # (two drawings in one document become one, like in Bitbook)
        if i > 0 and window.AnnotateInk:
            first = layers[0]
            all = window.AnnotateInk.strokesOf(first).concat(window.AnnotateInk.strokesOf(layer))
            t = document.createElement("template")
            t.innerHTML = window.AnnotateInk.layerHtml(all)
            first.replaceWith(t.content.firstChild)
            layers[0] = root.querySelector("svg.an-ink-layer")
            layer.remove()
            return
        holder = layer.parentNode
        if holder != root:
            root.appendChild(layer)
            if holder and not holder.textContent.replace(regex(r"[\s\u200B]", "g"), "") and not holder.querySelector("img, svg, input, table, [data-kd]"):
                holder.remove()
    layers.forEach(each_layer)
    layer = root.querySelector("svg.an-ink-layer")
    if not layer or not root.isConnected:
        return
    if getComputedStyle(root).position == "static":
        root.style.position = "relative"
    # (measured with the layer folded away, so it never makes its own document look bigger)
    layer.setAttribute("width", 0)
    layer.setAttribute("height", 0)
    layer.setAttribute("width", Math.max(root.scrollWidth, root.clientWidth))
    layer.setAttribute("height", Math.max(root.scrollHeight, root.clientHeight))
# Make everything inside an element work: applets get their insides, timers and capsules keep counting
def upgrade(root):
    if not root or not root.querySelectorAll:
        return root
    injectStyles(root.ownerDocument)
    def each_el(el):
        kind = APPLETS.get(classKey(el.className))
        if not kind or el.hasAttribute("data-kd") or el.hasAttribute("data-text"):
            return
        label = (el.getAttribute("data-label") or el.textContent or "").replace(regex(r"​", "g"), "").trim()
        if kind == "mirror":
            el.setAttribute("data-text", label)
            return
        if kind == "wave":
            if not el.querySelector(".kinetic-wave-char"):
                def map_ch(ch, i):
                    return "<span class=\"kinetic-wave-char\" style=\"animation-delay:" + i * 90 + "ms\">" + kdEsc(ch) + "</span>"
                el.innerHTML = label.split("").map(map_ch).join("")
            return
        el.setAttribute("data-kd", kind)
        el.setAttribute("data-label", label)
        el.innerHTML = Portable.kdAppletInner(el, kdEsc(label))
    root.querySelectorAll("span[class]").forEach(each_el)
    # in an editor an applet is one solid piece (the caret and Enter never land inside its parts), and one that ends
    # its line gets an invisible spot after it, so the caret (and your typing) lands outside it
    if root.isContentEditable or root.closest and root.closest("[contenteditable=\"true\"]"):
        def each_el_2(el):
            el.setAttribute("contenteditable", "false")
            next = el.nextSibling
            if not next or next.nodeType == 1 and next.tagName == "BR":
                el.parentNode.insertBefore(document.createTextNode("​"), next)
        root.querySelectorAll("[data-kd]").forEach(each_el_2)
    inkLayers(root)
    try:
        pmSweep()
        tcSweep()
    except Exception as e:
        pass
    try:
        ensureMath(root)
    except Exception as e:
        pass
    try:
        if window.KeydownNext:
            window.KeydownNext.apply(root, {"editing": root.isContentEditable or root.closest and not not root.closest("[contenteditable=\"true\"]")})
    except Exception as e:
        pass
    return root
# Keydown text -> HTML (a whole document: headings, lists, tables, math, Skills, applets and every tag)
def draw(text):
    injectStyles()
    box = document.createElement("div")
    box.innerHTML = kdDoc.textToHtml(String("" if text == None else text))
    upgrade(box)
    return box.innerHTML
# (a document with an @@ink drawing comes in its own .keydown-doc box, which the drawing is anchored to and fills)
def render(text):
    html = draw(text)
    return "<div class=\"keydown-doc kd-ink-wrap\">" + html + "</div>" if regex(r'class="an-ink-layer"', "").test(html) else html
# HTML (or an element) -> Keydown text, ready to save
def toText(html):
    return kdDoc.htmlToText(html.innerHTML if html and html.nodeType == 1 else String(html or ""))
# The Skills you can put in a document, with friendly starting values
def params_iyg3():
    return {"label": "Open me tomorrow", "open": String(Date.now() + 864e5), "message": "Hello from yesterday!"}
def params_iyg3_2():
    return {"id": "j" + Date.now().toString(36), "label": "Jump here"}
SKILLS = [{"name": "dice", "label": "🎲 Dice", "params": {"dice": "1d6"}}, {"name": "timer", "label": "⏱️ Focus timer", "params": {"label": "Focus", "minutes": "25"}}, {"name": "flashcard", "label": "🃏 Flashcard", "params": {"front": "Question?", "back": "Answer!"}}, {"name": "capsule", "label": "💊 Time capsule", "params": params_iyg3}, {"name": "unichip", "label": "🔷 Uni-Chip", "params": {"text": "Uni-Chip", "color": "blue"}}, {"name": "customchip", "label": "🎨 Custom Chip", "params": {"text": "Custom", "style": "1", "color": "#0ea5e9"}}, {"name": "sprite", "label": "👾 Pixel sprite", "params": {"size": "md", "pixels": ".....444..444.......4444444444......4444444444.....44444444444444....444444444444.....4444444444......44444444.........444444...........4444.............44.........................................................................."}}, {"name": "program", "label": "🕹️ Program", "params": {"title": "Hello"}, "body": "print(\"Hello from BitLang!\")"}, {"name": "beepbox", "label": "🎵 BeepBox song", "params": {"label": "BeepBox Song", "link": ""}}, {"name": "jumper", "label": "🦘 Jumper", "params": params_iyg3_2}]
def skillHtml(name, params, body):
    def find_s(s):
        return s.name == name
    def_ = SKILLS.find(find_s) or {}
    p = Object.assign({}, def_.params() if typeof(def_.params) == "function" else def_.params, params or {})
    return kdDoc.skillHtml(name, p, body if body != undefined else def_.body or "")
# Put HTML where the caret is (or was) in an editor
def insertAt(el, html, range):
    sel = window.getSelection()
    r = range if range and el.contains(range.startContainer) else (sel.getRangeAt(0) if sel.rangeCount and el.contains(sel.anchorNode) else None)
    if not r:
        r = document.createRange()
        r.selectNodeContents(el)
        r.collapse(False)
    r.deleteContents()
    tpl = document.createElement("template")
    tpl.innerHTML = html + " "
    frag = tpl.content
    last = frag.lastChild
    r.insertNode(frag)
    if last:
        after = document.createRange()
        after.setStartAfter(last)
        after.collapse(True)
        sel.removeAllRanges()
        sel.addRange(after)
    upgrade(el)
# A live Keydown editor: type tags, and Enter (or Space after a tag) turns them into formatting
def editor(el, opts):
    opts = opts or {}
    # (one editor per element: asking again hands back the same one)
    if el.__kdEditor:
        if opts.value != undefined:
            el.__kdEditor.setText(opts.value)
        return el.__kdEditor
    injectStyles(el.ownerDocument)
    el.classList.add("keydown-doc")
    if not el.isContentEditable:
        el.setAttribute("contenteditable", "true")
    el.setAttribute("spellcheck", "false" if opts.spellcheck == False else "true")
    if opts.value != undefined:
        el.innerHTML = draw(opts.value)
    elif el.textContent.trim() and not el.children.length:
        el.innerHTML = draw(el.textContent)
    upgrade(el)
    lastRange = None
    timer = None
    def changed():
        clearTimeout(timer)
        def later():
            if typeof(opts.onChange) == "function":
                opts.onChange(toText(el))
        timer = setTimeout(later, opts.delay or 250)
    def format():
        try:
            done = kdDoc.formatLine(el)
            if done:
                upgrade(el)
                changed()
            return done
        except Exception as e:
            return False
    def onKeydown(e):
        # ('line': the formatting already used the Enter, like in a table cell or after a new block: no extra line)
        if e.key == "Enter" and not e.shiftKey and not e.isComposing and format() == "line":
            e.preventDefault()
    # Space right after a closing tag formats it, like in Writeout and Bitbook
    def onKeyup(e):
        if e.key != " " or e.isComposing:
            return
        sel = window.getSelection()
        if not sel.rangeCount or not sel.isCollapsed:
            return
        n = sel.anchorNode
        before = n.nodeValue.slice(0, sel.anchorOffset).replace(regex(r"[\s ]+$", ""), "") if n and n.nodeType == 3 else ""
        if regex(r"[#*~=%!@^_+;`&\]\-$|]$", "").test(before):
            format()
    # the Skills inside: roll, flip, start/stop, open (BeepBox songs, Programs and applets answer clicks on their own)
    ACT = [[".fl-chip", flFlip], [".pm-chip", pmToggle], [".dc-chip", dcRollChip], [".tc-chip", tcToggleChip]]
    def chipAt(t):
        for s, fn in ACT:
            c = t.closest(s) if t and t.closest else None
            if c and el.contains(c):
                return [c, fn]
        return None
    def onMousedown(e):
        if chipAt(e.target):
            e.preventDefault()
    def onClick(e):
        hit = chipAt(e.target)
        if hit:
            e.preventDefault()
            hit[1](hit[0])
            changed()
    # pasting brings plain text (Keydown in it gets formatted with Enter like anything typed)
    def onPaste(e):
        t = e.clipboardData and e.clipboardData.getData("text/plain")
        if t == undefined or t is null:
            return
        e.preventDefault()
        document.execCommand("insertText", False, t)
    def onSel():
        s = window.getSelection()
        if s.rangeCount and el.contains(s.anchorNode):
            lastRange = s.getRangeAt(0).cloneRange()
    el.addEventListener("keydown", onKeydown)
    el.addEventListener("keyup", onKeyup)
    el.addEventListener("mousedown", onMousedown)
    el.addEventListener("click", onClick)
    el.addEventListener("paste", onPaste)
    el.addEventListener("input", changed)
    document.addEventListener("selectionchange", onSel)
    # tables get Radii Table's floating toolbar (rows, columns, header, style) and Tab between cells
    try:
        if window.RadiiTable:
            window.RadiiTable.attach(el)
    except Exception as e:
        pass
    def every_2():
        try:
            tcSweep()
        except Exception as e:
            pass
    sweep = setInterval(every_2, 30000)
    def get_text():
        return toText(el)
    def set_text(t):
        el.innerHTML = draw(t)
        upgrade(el)
    def insert_skill(name, params, body):
        h = skillHtml(name, params, body)
        if h:
            insertAt(el, h, lastRange)
            changed()
        return not not h
    def insert_html(h):
        insertAt(el, h, lastRange)
        changed()
    def unformat_2():
        n = kdDoc.unformat(el)
        changed()
        return n
    def reformat_2():
        r = kdDoc.reformat(el)
        upgrade(el)
        changed()
        return r
    def exit_formatting():
        return kdDoc.exitFormatting(el)
    def annotate_2(onStop):
        # the Insert Table window (rows, columns, header row, style, or a sheet from Imbuer), at the caret
        # Annotate: draw on the text with Bitbook's inks (Done or Esc goes back to typing); onStop runs when drawing ends
        if window.AnnotateInk:
            def on_stop():
                changed()
                if typeof(onStop) == "function":
                    onStop()
            window.AnnotateInk.start(el, {"onStop": on_stop})
    def insert_table():
        if not window.RadiiTable:
            return
        el.focus()
        if lastRange and el.contains(lastRange.startContainer):
            s = window.getSelection()
            s.removeAllRanges()
            s.addRange(lastRange)
        window.RadiiTable.insertIntoEditor(el)
    def destroy_2():
        def each_t(t):
            return el.removeEventListener(t, {"keydown": onKeydown, "keyup": onKeyup, "mousedown": onMousedown, "click": onClick, "paste": onPaste, "input": changed}[t])
        ["keydown", "keyup", "mousedown", "click", "paste", "input"].forEach(each_t)
        document.removeEventListener("selectionchange", onSel)
        clearInterval(sweep)
        clearTimeout(timer)
        del el.__kdEditor
    api = (el.__kdEditor := {"el": el, "getText": get_text, "setText": set_text, "format": format, "insertSkill": insert_skill, "insertHtml": insert_html, "unformat": unformat_2, "reformat": reformat_2, "exitFormatting": exit_formatting, "annotate": annotate_2, "insertTable": insert_table, "destroy": destroy_2})
    return api
# ---------- The Keydown class (Keydown.js 1.x's API keeps working) ----------
class Keydown:
    def constructor(options={}):
        this.selector = options.selector or "[data-keydown]"
        this.soundEnabled = options.sound != False
        if not this.soundEnabled:
            Keydown.sound = False
        # extra tags of your own: [{ open: '~ME~', close: '~ME~', className: 'my-chip' } or tagName: 'mark']
        this.definitions = options.definitions if Array.isArray(options.definitions) else []
        this.applets = Map()
        this.editors = Map()
        this.initApplets()
        if options.auto != False:
            this.init()
    # Register custom applets: ::name[a, b] or ::name{a, b} anywhere in the text
    def registerApplet(name, renderCallback):
        this.applets.set(name, renderCallback)
    # The 1.x applets (the ::name[...] spelling; whole ::name{...} lines are drawn by the engine)
    def initApplets():
        def register_applet_fn_args(args):
            return ("<div class=\"aero-glass-block\">" + String(args.join(" ") or "Glass Header") + "</div>")
        this.registerApplet("glass", register_applet_fn_args)
        def register_applet_fn_args_2(args):
            return ("<span class=\"aqua-bubble-text\">" + String(args.join(" ") or "Liquid Stream") + "</span>")
        this.registerApplet("bubble", register_applet_fn_args_2)
        def register_applet_fn_args_3(args):
            return ("<div class=\"tactile-alert-plate\"><div class=\"alert-icon-orb\">!</div> ⚠️ " + String(args.join(" ") or "CRITICAL WARNING SYSTEM INITIALIZED") + "</div>")
        this.registerApplet("alert", register_applet_fn_args_3)
        def register_applet_fn_args_4(args):
            return ("<div class=\"media-track-wrap\"><span class=\"media-track-text\">NOW PLAYING: " + String(args.join(" ") or "Track_Audio_Stream.wav") + "</span><div class=\"media-control-orb\"></div></div>")
        this.registerApplet("media", register_applet_fn_args_4)
        def register_applet_fn_args_5(args):
            return ("<div class=\"aqua-aero-box\"><div class=\"aqua-box-content\">" + String(args.join(" ") or "Start typing your aqua summary notes here...") + "</div></div>")
        this.registerApplet("aqua", register_applet_fn_args_5)
        def register_applet_fn_args_6(args):
            return ("<div class=\"writedown-code-block\"><div class=\"code-block-header\"><span>CODE SPEC</span></div><pre class=\"code-block-content\">" + String(args.join(" ") or "// Write text lines here...") + "</pre></div>")
        this.registerApplet("code", register_applet_fn_args_6)
        def register_applet_fn_args_7(args):
            return ("<div class=\"aqua-aero-box aqua-emerald-box\"><div class=\"aqua-box-content\">" + String(args.join(" ") or "🌿 Start writing your eco-project logs here...") + "</div></div>")
        this.registerApplet("emerald", register_applet_fn_args_7)
        def register_applet_fn_args_8(args):
            return ("<div class=\"aqua-aero-box aqua-amber-box\"><div class=\"aqua-box-content\">" + String(args.join(" ") or "☀️ Start writing your highlight notes here...") + "</div></div>")
        this.registerApplet("amber", register_applet_fn_args_8)
        def register_applet_fn_args_9(args):
            return ("<div class=\"aqua-aero-box aqua-crimson-box\"><div class=\"aqua-box-content\">" + String(args.join(" ") or "🚨 Start writing urgent system tasks here...") + "</div></div>")
        this.registerApplet("crimson", register_applet_fn_args_9)
        def register_applet_fn_args_10(args):
            return ("<div class=\"aqua-aero-box aqua-amethyst-box\"><div class=\"aqua-box-content\">" + String(args.join(" ") or "🔮 Start writing creative drafts here...") + "</div></div>")
        this.registerApplet("amethyst", register_applet_fn_args_10)
        def register_applet_fn_args_11(args):
            return ("<div class=\"aero-glass-panel panel-sky\"><div class=\"glass-panel-header\"><span>🔹 SKY COMPONENT</span></div><p class=\"glass-panel-content\">" + String(args.join(" ") or "Start writing sky log notes here...") + "</p></div>")
        this.registerApplet("gsky", register_applet_fn_args_11)
        def register_applet_fn_args_12(args):
            return ("<div class=\"aero-glass-panel panel-emerald\"><div class=\"glass-panel-header\"><span>🌿 ECO COMPONENT</span></div><p class=\"glass-panel-content\">" + String(args.join(" ") or "Start writing organic project logs here...") + "</p></div>")
        this.registerApplet("gemerald", register_applet_fn_args_12)
        def register_applet_fn():
            return "<div class=\"aero-liquid-divider\"></div>"
        this.registerApplet("divider", register_applet_fn)
        def register_applet_fn_args_13(args):
            return ("<div class=\"writedown-console-block\"><div class=\"console-block-header\"><span>⚠️ SYSTEM DEBUG CONSOLE</span></div><pre class=\"console-block-content\">" + String(args.join(" ") or "error: Undefined reference tracking index bounds fault.") + "</pre></div>")
        this.registerApplet("console", register_applet_fn_args_13)
        def register_applet_fn_args_14(args):
            return ("<div class=\"aero-glass-panel panel-amber\"><div class=\"glass-panel-header\"><span>☀️ AMBER MATRIX</span></div><p class=\"glass-panel-content\">" + String(args.join(" ") or "Start writing highlights or bullet specs here...") + "</p></div>")
        this.registerApplet("gamber", register_applet_fn_args_14)
        def register_applet_fn_args_15(args):
            return ("<div class=\"aero-glass-panel panel-crimson\"><div class=\"glass-panel-header\"><span>🚨 ALERT MANIFEST</span></div><p class=\"glass-panel-content\">" + String(args.join(" ") or "Start writing urgent warning items here...") + "</p></div>")
        this.registerApplet("gcrimson", register_applet_fn_args_15)
        def register_applet_fn_args_16(args, content):
            # ::foldout[Title, body text here, closed]: the title, the body (commas in it are fine), and "closed" to start shut
            title = "TITLE"
            body = "TEXT"
            closed = False
            idx = (content or "").indexOf(",")
            if idx == -1:
                if (content or "").trim():
                    title = content.trim()
            else:
                title = content.slice(0, idx).trim() or "TITLE"
                body = content.slice(idx + 1).trim() or "TEXT"
                lastComma = body.lastIndexOf(",")
                if lastComma != -1 and ["closed", "collapsed", "close", "shut"].includes(body.slice(lastComma + 1).trim().toLowerCase()):
                    closed = True
                    body = body.slice(0, lastComma).trim() or "TEXT"
            bodyHTML = body if body.startsWith("<") else f"<p>{body}</p>"
            return ("<div class=\"aero-foldout-panel" + String(" panel-collapsed" if closed else "") + "\"><div class=\"foldout-panel-header\"><div class=\"foldout-arrow-orb\">▲</div><div class=\"foldout-panel-title-input\">" + String(title) + "</div></div><div class=\"foldout-panel-content\">" + String(bodyHTML) + "</div></div>")
        this.registerApplet("foldout", register_applet_fn_args_16)
        def register_applet_fn_args_17(args):
            return ("<div class=\"writedown-diff-block\"><div class=\"diff-row-content\">" + String(args.join(" ") or "<p class=\"diff-add\">+ function initializeWorkspace() {</p><p class=\"diff-del\">- function setupOldEngine() {</p>") + "</div></div>")
        this.registerApplet("diff", register_applet_fn_args_17)
        def register_applet_fn_2():
            return "<div class=\"writedown-horizon-block\"><div class=\"horizon-pitch-line\"></div></div>"
        this.registerApplet("horizon", register_applet_fn_2)
        def register_applet_fn_args_18(args):
            return ("<div class=\"writedown-waypoint-block\"><div class=\"waypoint-block-header\"><span>🛰️ FLIGHT WAYPOINT MONITOR</span></div><div class=\"waypoint-block-content\">" + String(args.join(" ") or "NAV: WP_01 // COORD: 34.1803° N, 118.3090° W // ALT: ~2,400 FT") + "</div></div>")
        this.registerApplet("waypoint", register_applet_fn_args_18)
        def register_applet_fn_args_19(args):
            return ("<div class=\"writedown-journal-entry\"><div class=\"journal-entry-content\"><p>" + String(args.join(" ") or "Write today's logs inside the ring binder entry...") + "</p></div></div>")
        this.registerApplet("entry", register_applet_fn_args_19)
        def register_applet_fn_3():
            return "<div class=\"writedown-code-block\"><div class=\"code-block-header\"><span>SKETCHPAD</span></div><pre class=\"code-block-content\">🎨 Interactive sketchpad lives in Writeout — type ::draw there!</pre></div>"
        this.registerApplet("draw", register_applet_fn_3)
    def hasValidPair(text, open, close):
        a = text.indexOf(open)
        return a != -1 and text.indexOf(close, a + open.length) != -1
    # Keydown text -> HTML: everything the engine knows, plus ::name[...] applets and your own definitions
    def parse(text, inPlace):
        if not text:
            return ""
        store = []
        def hold(html):
            store.push(html)
            return "" + (store.length - 1) + ""
        src = String(text)
        # ::name[...] / ::name{...} applets (a whole ::name{...} line the engine knows stays with the engine)
        def replace_m(m, name, br, bc, at, all):
            lineStart = all.lastIndexOf("\n", at - 1) + 1
            lineEnd = all.indexOf("\n", at)
            wholeLine = all.slice(lineStart, all.length if lineEnd == -1 else lineEnd).trim() == m
            if br == undefined and wholeLine and kdDoc.blockFromLine(m):
                return m
            if not this.applets.has(name):
                return m if wholeLine and kdDoc.blockFromLine(m) else (hold(("<span class=\"kd-unknown-applet keydown-modifier-" + String(kdEsc(name)) + "\">" + String(kdEsc(br or bc or "")) + "</span>")) if br != undefined or bc != undefined else m)
            content = (br if br != undefined else bc or "").replace(regex(r"&lt;", "g"), "<").replace(regex(r"&gt;", "g"), ">").replace(regex(r"&amp;", "g"), "&")
            try:
                def map_s(s):
                    return s.trim()
                return hold(this.applets.get(name)(content.split(",").map(map_s) if content else [], content))
            except Exception as e:
                return hold("<span style=\"color: red;\">[Error rendering applet: " + kdEsc(name) + "]</span>")
        src = src.replace(regex(r"::([a-zA-Z0-9_-]+)(?:\[([^\]]+)\]|\{([^}]+)\})?", "g"), replace_m)
        # your own tags (new Keydown({ definitions: [...] }))
        def each_def(def_):
            if not def_ or not def_.open or not def_.close or not this.hasValidPair(src, def_.open, def_.close):
                return
            re = RegExp(def_.open.replace(regex(r"[-\/\\^$*+?.()|[\]{}]", "g"), "\\$&") + "([\\s\\S]+?)" + def_.close.replace(regex(r"[-\/\\^$*+?.()|[\]{}]", "g"), "\\$&"), "g")
            def replace_m_2(m, inner):
                return hold("<span class=\"" + kdEsc(def_.className) + "\">" + kdDoc.inlineHtml(inner) + "</span>" if def_.className else "<" + (def_.tagName or "span") + ">" + kdDoc.inlineHtml(inner) + "</" + (def_.tagName or "span") + ">")
            src = src.replace(re, replace_m_2)
        this.definitions.forEach(each_def)
        # (inPlace: going straight into a .keydown-doc element, which anchors any drawing itself)
        html = draw(src) if inPlace else render(src)
        cfor let k = 0; k < 4 and regex(r"\d+", "").test(html); k += 1:
            def replace_m_3(m, i):
                return store[+i]
            html = html.replace(regex(r"(\d+)", "g"), replace_m_3)
        return html
    def init():
        injectStyles()
        def each_el_3(el):
            return this.bindElement(el)
        document.querySelectorAll(this.selector).forEach(each_el_3)
        this.initFoldoutToggle()
    # Writeout-style foldouts: the arrow orb opens and closes the panel
    def initFoldoutToggle():
        if Keydown._foldoutWired:
            return
        Keydown._foldoutWired = True
        def on_click(e):
            orb = e.target.closest(".foldout-arrow-orb") if e.target and e.target.closest else None
            panel = orb and orb.closest(".aero-foldout-panel")
            if not panel:
                return
            panel.classList.toggle("panel-collapsed")
            this.blip(350 if panel.classList.contains("panel-collapsed") else 650, 0.1)
        document.addEventListener("click", on_click)
    def blip(frequency=450, duration=0.1):
        if this.soundEnabled:
            window.playAeroClickSound(frequency, duration)
    # An editable element becomes a live editor; anything else shows its Keydown drawn
    def bindElement(el):
        if not el or el.__keydown:
            return
        el.__keydown = True
        if el.tagName == "INPUT" or el.tagName == "TEXTAREA":
            return
        # (inputs keep their raw text)
        if el.isContentEditable:
            const raw = el.getAttribute("data-raw") or el.textContent
            this.editors.set(el, editor(el, {"value": raw}))
            return
        const raw = el.getAttribute("data-raw") or (el.innerHTML if el.children and el.children.length else el.textContent)
        el.classList.add("keydown-doc")
        el.innerHTML = this.parse(raw, True)
        upgrade(el)
def map_s_iyg3(s):
    return {"name": s.name, "label": s.label}
def guide_iyg3():
    return Portable.kdBuildGuideHTML() + newSyntaxGuide()
def style_categories_iyg3():
    return kdDoc.styleCategories()
Object.assign(Keydown, {"version": window.__KeydownJS, "sound": True, "css": KEYDOWN_CSS, "injectStyles": injectStyles, "render": render, "toText": toText, "upgrade": upgrade, "editor": editor, "skills": SKILLS.map(map_s_iyg3), "skillHtml": skillHtml, "guide": guide_iyg3, "styleCategories": style_categories_iyg3, "file": {"toText": kdDoc.toFileText, "fromText": kdDoc.fromFileText, "parse": kdDoc.parse}, "doc": kdDoc})
window.Keydown = Keydown
# Like Keydown.js 1.x: every [data-keydown] element is drawn (or made editable) when the page is ready
# (a page that only wants the editors, like KeydownBox.svelte, sets window.__KeydownNoAuto first)
def boot():
    if not window.KeydownEngine and not window.__KeydownNoAuto:
        window.KeydownEngine = Keydown()
# The newer syntax, drawn by the full engine: code blocks and inline code styles, blanks to write in, page numbers and dividers
def newSyntaxGuide():
    def esc(t):
        return String(t).replace(regex(r"&", "g"), "&amp;").replace(regex(r"<", "g"), "&lt;").replace(regex(r">", "g"), "&gt;")
    rows = [["```js{terminal|app.js}\nnpm run build\n```", "Code block styles: terminal, mac, dark, paper, blueprint, neon, ember, gel, diff (add \"lines\" for numbers)"], ["`ls -la`{terminal}", "Inline code styles: terminal, dark, paper, blueprint, neon, ember, gel, key"], ["Water is made of [__8|hydrogen] and oxygen", "A blank to write in: [__8] a line 8 characters wide, [__8|answer] hides the answer until clicked"], ["Fill the [##6] box", "The same blank as an empty box: [##6] or [##6|answer]"], ["::blank{lines|3|Write here}", "Room to write: box, dashed, lines, grid or dots, the rows and a label"], ["::divider{glass|Title|blue}", "Dividers: aqua, poolside, dual, notched, swallow, triple, stepped, crest, ticket, gel, glass, rim and more, in 16 colors"], ["::pagenumbers{roman|1}", "Page numbers from this page on: none, arabic, roman, alpha, greek (and upper- versions)"]]
    def preview(src):
        try:
            if regex(r"^::", "").test(src):
                return kdDoc.blockFromLine and kdDoc.blockFromLine(src) or esc(src)
            if regex(r"^```", "").test(src):
                return kdDoc.textToHtml(src) if kdDoc.textToHtml else esc(src)
            return kdDoc.inlineHtml(src)
        except Exception as e:
            return esc(src)
    def map_r(r):
        return "<div class=\"kd-guide-row\"><code>" + esc(r[0]).replace(regex(r"\n", "g"), "<br>") + "</code><span>" + preview(r[0]) + "<small class=\"kd-guide-hint\"> " + esc(r[1]) + "</small></span></div>"
    return "<div class=\"kd-guide-group\"><div class=\"kd-guide-title\">Code, blanks, dividers and page numbers (" + rows.length + ")</div>" + rows.map(map_r).join("") + "</div>"
if document.readyState == "loading":
    document.addEventListener("DOMContentLoaded", boot)
else:
    setTimeout(boot, 0)
