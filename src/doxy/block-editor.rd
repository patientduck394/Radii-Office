# radix: js wrap
# =====================================================================
# Block Editor (Writeout + Bitbook)! Every line, heading and list item is
# its OWN text box, exactly like Omicron's cards, but the boxes sit flush
# together so the page still looks like one canvas!
#
# Because each box is a separate editable, browsers never get to guess how
# a multi-line selection should delete: we do it ourselves, the same way in
# every browser. A drag stays inside the box it started in (like Omicron),
# and Select All (Cmd/Ctrl+A) spans every box and deletes exactly what is
# highlighted!
#
# The canvas itself becomes read-only glue, and this file adds back what
# the browser used to do across the whole canvas: Enter splits a box,
# Backspace/Delete join boxes, arrow keys walk between boxes, paste breaks
# into boxes and undo/redo covers all of it!
# Identical copy in Writeout and Bitbook (loaded right after app.js)!
# =====================================================================
js("'use strict'")
ed = document.getElementById("wysiwyg-canvas")
if not ed:
    return
TEXT_BLOCKS = regex("^(DIV|P|H[1-6]|BLOCKQUOTE|PRE|LI)$", "")
SKIP_TAGS = regex("^(SCRIPT|STYLE|TEMPLATE)$", "")
busy = False
# ---------- Structure: make every line its own editable box ----------
def isBlockEl(n):
    return (n.nodeType == 1) and regex("^(DIV|P|H[1-6]|UL|OL|BLOCKQUOTE|PRE|TABLE|HR|FIGURE|SECTION|DETAILS|IMG|ASIDE|ARTICLE|HEADER|FOOTER|NAV)$", "").test(n.tagName)
def makeEditable(el):
    if not el.hasAttribute("contenteditable"):
        el.setAttribute("contenteditable", "true")
def ensureBlocks():
    if busy:
        return
    busy = True
    try:
        if ed.getAttribute("contenteditable") != "false":
            ed.setAttribute("contenteditable", "false")
        # 1. Loose text and inline nodes on the canvas get a box of their own!
        let run = None
        def _cb7smt_1(n):
            if n.nodeType == 8:
                n.remove()
                return
            if (n.nodeType == 1) and SKIP_TAGS.test(n.tagName):
                run = None
                return
            if isBlockEl(n):
                run = None
                return
            if ((n.nodeType == 3) and (not regex("\\S", "").test(n.nodeValue))) and (not run):
                n.remove()
                return
            if not run:
                run = document.createElement("div")
                ed.insertBefore(run, n)
            run.appendChild(n)
            if (n.nodeType == 1) and (n.tagName == "BR"):
                run = None
        [].slice.call(ed.childNodes).forEach(_cb7smt_1)
        # 1b. Quick blocks ("> ", "* ") land INSIDE the line's box: lift them to be the box itself!
        const sel0 = window.getSelection()
        const keepN = sel0.anchorNode if sel0.rangeCount else None
        const keepO = sel0.anchorOffset if sel0.rangeCount else 0
        let lifted = False
        def _cb7smt_2(b):
            if (b.tagName != "DIV") or (b.hasAttribute("contenteditable") and (b.getAttribute("contenteditable") == "false")):
                return
            if b.className or b.getAttribute("style"):
                return
            only = None
            extra = False
            def _cb7smt_3(c):
                if (c.nodeType == 3) and (not (c.nodeValue or "").replace(regex("[\\s​]", "g"), "")):
                    return
                if c.nodeName == "BR":
                    return
                if ((not only) and (c.nodeType == 1)) and regex("^(BLOCKQUOTE|UL|OL|H[1-6]|PRE)$", "").test(c.tagName):
                    only = c
                else:
                    extra = True
            [].forEach.call(b.childNodes, _cb7smt_3)
            if only and (not extra):
                b.replaceWith(only)
                lifted = True
        [].slice.call(ed.children).forEach(_cb7smt_2)
        if ((lifted and keepN) and keepN.isConnected) and ed.contains(keepN):
            const nb = blockOf(keepN)
            if nb and nb.setAttribute:
                nb.setAttribute("contenteditable", "true")
            try:
                placeCaret(keepN, Math.min(keepO, keepN.nodeValue.length if (keepN.nodeType == 3) else keepN.childNodes.length))
            except Exception as e:
                pass
        # 2. Every box is a separate editing host (lists: each item; tables: each cell)!
        def _cb7smt_4(b):
            if b.hasAttribute("contenteditable") and (b.getAttribute("contenteditable") == "false"):
                return
            if SKIP_TAGS.test(b.tagName) or regex("^(HR|IMG)$", "").test(b.tagName):
                return
            if regex("^(UL|OL)$", "").test(b.tagName):
                b.setAttribute("contenteditable", "false")
                def _cb7smt_5(li):
                    if li.tagName == "LI":
                        makeEditable(li)
                [].forEach.call(b.children, _cb7smt_5)
            elif b.tagName == "TABLE":
                b.setAttribute("contenteditable", "false")
                [].forEach.call(b.querySelectorAll("td, th"), makeEditable)
            else:
                makeEditable(b)
        [].forEach.call(ed.children, _cb7smt_4)
        # 3. Never an empty canvas: always one box to type in!
        if not ed.children.length:
            const d = document.createElement("div")
            d.setAttribute("contenteditable", "true")
            d.appendChild(document.createElement("br"))
            ed.appendChild(d)
        markEmpty()
    finally:
        busy = False
def markEmpty():
    only = ed.firstElementChild if (ed.children.length == 1) else None
    empty = ((not (not only)) and (not (only.textContent or "").replace(regex("[\\s​]", "g"), ""))) and (not only.querySelector("img, input, select, svg, canvas, [contenteditable=\"false\"]"))
    ed.toggleAttribute("data-empty", empty)
def _cb7smt_6(list):
    cfor let i = 0; i < list.length; i += 1:
        const t = list[i].target
        if (((t == ed) or (t.parentNode == ed)) or (t.parentNode and (t.parentNode.parentNode == ed))) or ((t.parentNode and t.parentNode.parentNode) and (t.parentNode.parentNode.parentNode == ed)):
            ensureBlocks()
            return
new MutationObserver(_cb7smt_6).observe(ed, {"childList": True, "subtree": True})
ed.addEventListener("input", markEmpty)
# Style: boxes look like one continuous page!
css = document.createElement("style")
css.textContent = "#wysiwyg-canvas [contenteditable=\"true\"]{outline:none}" + "#wysiwyg-canvas[data-empty]>:first-child::before{content:var(--kd-ph,\"Start typing…\");float:left;height:0;color:#94a3b8;pointer-events:none;white-space:nowrap}"
document.head.appendChild(css)
try:
    const ph = ed.getAttribute("placeholder")
    if ph:
        ed.style.setProperty("--kd-ph", JSON.stringify(ph))
except Exception as e:
    pass
# ---------- Helpers ----------
# The box (editing host) a node lives in!
def blockOf(node):
    n = node and (node if (node.nodeType == 1) else node.parentNode)
    while n and (n != ed):
        if n.parentNode == ed:
            return n
        if ((n.tagName == "LI") and n.parentNode) and (n.parentNode.parentNode == ed):
            return n
        if (((n.tagName == "TD") or (n.tagName == "TH")) and n.closest("table")) and (n.closest("table").parentNode == ed):
            return n
        n = n.parentNode
    return None
def isTextBox(b):
    return ((not (not b)) and TEXT_BLOCKS.test(b.tagName)) and (b.getAttribute("contenteditable") == "true")
def allBoxes():
    out = []
    def _cb7smt_7(b):
        if regex("^(UL|OL)$", "").test(b.tagName):
            def _cb7smt_8(li):
                if li.tagName == "LI":
                    out.push(li)
            [].forEach.call(b.children, _cb7smt_8)
        else:
            out.push(b)
    [].forEach.call(ed.children, _cb7smt_7)
    return out
def neighbor(b, dir):
    def _cb7smt_9(x):
        return x.getAttribute("contenteditable") == "true"
    boxes = allBoxes().filter(_cb7smt_9)
    i = boxes.indexOf(b)
    return None if (i == (-1)) else (boxes[i + dir] or None)
def placeCaret(node, offset):
    r = document.createRange()
    try:
        r.setStart(node, offset)
    except Exception as e:
        r.selectNodeContents(node)
        r.collapse(True)
    r.collapse(True)
    s = window.getSelection()
    s.removeAllRanges()
    s.addRange(r)
def caretToStart(b):
    b.focus and b.focus({"preventScroll": True})
    w = document.createTreeWalker(b, NodeFilter.SHOW_TEXT)
    t = w.nextNode()
    if t:
        placeCaret(t, 0)
    else:
        placeCaret(b, 0)
def caretToEnd(b):
    b.focus and b.focus({"preventScroll": True})
    r = document.createRange()
    r.selectNodeContents(b)
    r.collapse(False)
    s = window.getSelection()
    s.removeAllRanges()
    s.addRange(r)
# Typing inside a program's code box (or any form field) is never ours to handle
def isField(t):
    return not (not ((t and t.tagName) and regex("^(TEXTAREA|INPUT|SELECT)$", "").test(t.tagName)))
def isBlank(b):
    return (not (b.textContent or "").replace(regex("[\\s​]", "g"), "")) and (not b.querySelector("img, input, select, svg, canvas, hr, [contenteditable=\"false\"]"))
# Removing the focused box makes the browser drop focus to <body> on the next frame: take it back!
def keepFocusSoon():
    s = window.getSelection()
    if (not s.rangeCount) or (not ed.contains(s.anchorNode)):
        return
    n = s.anchorNode
    o = s.anchorOffset
    def _cb7smt_10():
        a = document.activeElement
        if (n.isConnected and ed.contains(n)) and ((not a) or (a == document.body)):
            const b = blockOf(n)
            if b and b.focus:
                b.focus({"preventScroll": True})
            placeCaret(n, Math.min(o, n.nodeValue.length if (n.nodeType == 3) else n.childNodes.length))
    back = _cb7smt_10
    requestAnimationFrame(back)
    setTimeout(back, 30)
    setTimeout(back, 120)
def fire(target, type):
    try:
        (target or ed).dispatchEvent(new InputEvent("input", {"bubbles": True, "inputType": type or "insertText"}))
    except Exception as e:
        pass
    keepFocusSoon()
def stripEmptyChips(root):
    def _cb7smt_11(s):
        if (not (s.textContent or "").replace(regex("[\\s​]", "g"), "")) and (not s.querySelector("input, select, img, [contenteditable=\"false\"]")):
            s.remove()
    [].slice.call(root.querySelectorAll("span[class]")).forEach(_cb7smt_11)
def ensureFiller(b):
    if (not b.firstChild) or (isBlank(b) and (not b.querySelector("br"))):
        if (not b.firstChild) or (not b.querySelector("br")):
            b.appendChild(document.createElement("br"))
def atBoundary(b, range, end):
    r = document.createRange()
    r.selectNodeContents(b)
    if end:
        r.setStart(range.endContainer, range.endOffset)
    else:
        r.setEnd(range.startContainer, range.startOffset)
    holder = r.cloneContents()
    return (not r.toString().replace(regex("​", "g"), "")) and (not (holder.querySelector and holder.querySelector("img, input, select, svg, [contenteditable=\"false\"]")))
# ---------- Undo / redo (snapshots of the whole page) ----------
hasBitbookUndo = (typeof(window.bbUndo)) == "function"
states = []
redo = []
settleTimer = 0
applyingUndo = False
def textOffset():
    s = window.getSelection()
    if (not s.rangeCount) or (not ed.contains(s.anchorNode)):
        return 0
    r = document.createRange()
    r.selectNodeContents(ed)
    r.setEnd(s.anchorNode, s.anchorOffset)
    return r.toString().length
def caretAtOffset(off):
    w = document.createTreeWalker(ed, NodeFilter.SHOW_TEXT)
    let t
    left = off
    js(r"""while ((t = w.nextNode())) {
            if (left <= t.nodeValue.length) { const b = blockOf(t); if (b) b.focus && b.focus({ preventScroll: true }); placeCaret(t, left); return; }
            left -= t.nodeValue.length;
        }""")
    boxes = allBoxes()
    if boxes.length:
        caretToEnd(boxes[boxes.length - 1])
def snap():
    return {"html": ed.innerHTML, "off": textOffset()}
def settle():
    clearTimeout(settleTimer)
    settleTimer = 0
    if hasBitbookUndo or applyingUndo:
        return
    s = snap()
    if (not states.length) or (states[states.length - 1].html != s.html):
        states.push(s)
        if states.length > 200:
            states.shift()
        redo.length = 0
    else:
        states[states.length - 1].off = s.off
def settleSoon():
    if hasBitbookUndo:
        return
    clearTimeout(settleTimer)
    settleTimer = setTimeout(settle, 450)
if not hasBitbookUndo:
    states.push(snap())
def _cb7smt_12():
    if not applyingUndo:
        settleSoon()
ed.addEventListener("input", _cb7smt_12)
def restore(s):
    applyingUndo = True
    try:
        ed.innerHTML = s.html
        ensureBlocks()
        caretAtOffset(s.off)
        fire(ed, "historyUndo")
    finally:
        applyingUndo = False
def undo():
    if hasBitbookUndo:
        return window.bbUndo()
    if settleTimer:
        settle()
    if states.length < 2:
        return False
    redo.push(states.pop())
    restore(states[states.length - 1])
    return True
def redoIt():
    if hasBitbookUndo:
        return window.bbRedo()
    if not redo.length:
        return False
    s = redo.pop()
    states.push(s)
    restore(s)
    return True
window.kdBlockUndo = undo
window.kdBlockRedo = redoIt
# Structural edits are their own undo steps!
def checkpoint():
    if not hasBitbookUndo:
        settle()
# ---------- Enter: split the box ----------
def exitList(li):
    list = li.parentNode
    div = document.createElement("div")
    div.setAttribute("contenteditable", "true")
    div.appendChild(document.createElement("br"))
    after = []
    cfor let n = li.nextElementSibling; n; n = n.nextElementSibling:
        after.push(n)
    if after.length:
        const tail = list.cloneNode(False)
        def _cb7smt_13(n):
            tail.appendChild(n)
        after.forEach(_cb7smt_13)
        list.after(tail)
    list.after(div)
    li.remove()
    if not list.children.length:
        list.remove()
    return div
def splitBox(b, range):
    if (b.tagName == "LI") and isBlank(b):
        const d = exitList(b)
        caretToStart(d)
        fire(d, "insertParagraph")
        return d
    # Enter on an empty quote or code line leaves it (back to a plain line)!
    if regex("^(BLOCKQUOTE|PRE)$", "").test(b.tagName) and isBlank(b):
        const d = retag(b, "div")
        caretToStart(d)
        fire(d, "insertParagraph")
        return d
    # (-# subtext: Enter on an empty subtext line leaves it, and Enter at the end of one starts a normal line)
    if (b.classList and b.classList.contains("kd-subtext")) and isBlank(b):
        const d = retag(b, "div")
        d.classList.remove("kd-subtext")
        if not d.className:
            d.removeAttribute("class")
        caretToStart(d)
        fire(d, "insertParagraph")
        return d
    tail = document.createRange()
    tail.setStart(range.startContainer, range.startOffset)
    tail.setEnd(b, b.childNodes.length)
    frag = tail.extractContents()
    wasHeading = regex("^H[1-6]$", "").test(b.tagName) or (not (not (b.classList and b.classList.contains("kd-subtext"))))
    def _cb7smt_14():
        return frag.querySelector("img, input, select, svg, [contenteditable=\"false\"]")
    rest = not isBlank({"textContent": frag.textContent or "", "querySelector": _cb7smt_14})
    nb = document.createElement("div") if (wasHeading and (not rest)) else b.cloneNode(False)
    nb.removeAttribute("data-rb")
    nb.removeAttribute("id")
    nb.setAttribute("contenteditable", "true")
    nb.appendChild(frag)
    stripEmptyChips(nb)
    ensureFiller(nb)
    ensureFiller(b)
    b.after(nb)
    caretToStart(nb)
    fire(nb, "insertParagraph")
    return nb
def _cb7smt_15():
    s = window.getSelection()
    if not s.rangeCount:
        return None
    b = blockOf(s.getRangeAt(0).startContainer)
    return splitBox(b, s.getRangeAt(0)) if isTextBox(b) else None
window.kdSplitBlock = _cb7smt_15
# ---------- Join boxes (Backspace at the start / Delete at the end) ----------
def cleanupParent(p):
    while (p and (p != ed)) and (not p.firstChild):
        const up = p.parentNode
        p.remove()
        p = up
# Moves everything from `from` into the end of `into`, caret at the seam!
def joinInto(into, from_):
    parent = from_.parentNode
    if isBlank(into) and (not into.querySelector("img, input, select, svg, [contenteditable=\"false\"]")):
        def _cb7smt_16(x):
            x.remove()
        [].slice.call(into.querySelectorAll("br")).forEach(_cb7smt_16)
    idx = into.childNodes.length
    wasOnlyBr = (from_.childNodes.length == 1) and (from_.firstChild.nodeName == "BR")
    if not wasOnlyBr:
        while from_.firstChild:
            into.appendChild(from_.firstChild)
    from_.remove()
    cleanupParent(parent)
    ensureFiller(into)
    placeCaret(into, Math.min(idx, into.childNodes.length))
    fire(into, "deleteContentBackward")
def joinBackward(b):
    if b.tagName == "LI":
        const prev = b.previousElementSibling
        if prev and (prev.tagName == "LI"):
            joinInto(prev, b)
            return True
        # First item: it becomes a plain line above the list!
        const list = b.parentNode
        const d = document.createElement("div")
        d.setAttribute("contenteditable", "true")
        while b.firstChild:
            d.appendChild(b.firstChild)
        ensureFiller(d)
        list.before(d)
        b.remove()
        if not list.children.length:
            list.remove()
        caretToStart(d)
        fire(d, "deleteContentBackward")
        return True
    p = neighbor(b, -1)
    if not p:
        # First line: headings and quotes turn back into plain lines!
        if b.tagName != "DIV":
            const d = document.createElement("div")
            d.setAttribute("contenteditable", "true")
            while b.firstChild:
                d.appendChild(b.firstChild)
            ensureFiller(d)
            b.replaceWith(d)
            caretToStart(d)
            fire(d, "deleteContentBackward")
        return True
    if isBlank(p) and (p.tagName != "LI"):
        const parent = p.parentNode
        p.remove()
        cleanupParent(parent)
        caretToStart(b)
        fire(b, "deleteContentBackward")
        return True
    # Something sits between (a table, picture or widget)? Leave it alone.
    sib = b.previousElementSibling
    if (sib and (sib != p)) and (not regex("^(UL|OL)$", "").test(sib.tagName)):
        return True
    joinInto(p, b)
    return True
def joinForward(b):
    n = neighbor(b, 1)
    if not n:
        return True
    if ((b.nextElementSibling and (b.nextElementSibling != n)) and (not regex("^(UL|OL)$", "").test(b.nextElementSibling.tagName))) and (b.tagName != "LI"):
        return True
    if isBlank(b) and (b.tagName != "LI"):
        const parent = b.parentNode
        b.remove()
        cleanupParent(parent)
        caretToStart(n)
        fire(n, "deleteContentForward")
        return True
    joinInto(b, n)
    return True
# ---------- A selection across boxes: delete exactly what is highlighted ----------
def crossInfo():
    sel = window.getSelection()
    if ((((not sel) or (not sel.rangeCount)) or sel.isCollapsed) or (not ed.contains(sel.anchorNode))) or (not ed.contains(sel.focusNode)):
        return None
    R = sel.getRangeAt(0)
    sb = blockOf(ed.childNodes[R.startOffset] if ((R.startContainer.nodeType == 1) and (R.startContainer == ed)) else R.startContainer)
    eb = blockOf(ed.childNodes[Math.max(0, R.endOffset - 1)] if ((R.endContainer.nodeType == 1) and (R.endContainer == ed)) else R.endContainer)
    if sb == eb:
        return None
    return {"R": R, "sb": sb, "eb": eb, "sel": sel}
def deleteCross(info):
    checkpoint()
    R = info.R
    sb = info.sb
    eb = info.eb
    sel = info.sel
    sc = R.startContainer
    so = R.startOffset
    R.deleteContents()
    if (eb and (eb != sb)) and eb.isConnected:
        const parent = eb.parentNode
        if sb and sb.isConnected:
            if isBlank(sb):
                def _cb7smt_17(x):
                    x.remove()
                [].slice.call(sb.querySelectorAll("br")).forEach(_cb7smt_17)
            const onlyBr = (eb.childNodes.length == 1) and (eb.firstChild.nodeName == "BR")
            if not onlyBr:
                while eb.firstChild:
                    sb.appendChild(eb.firstChild)
            ensureFiller(sb)
        eb.remove()
        cleanupParent(parent)
    ensureBlocks()
    if sc.isConnected and ed.contains(sc):
        placeCaret(sc, Math.min(so, sc.nodeValue.length if (sc.nodeType == 3) else sc.childNodes.length))
    elif sb and sb.isConnected:
        caretToStart(sb)
    else:
        const bx = allBoxes()
        if bx.length:
            caretToStart(bx[0])
    fire(blockOf(window.getSelection().anchorNode) or ed, "deleteContent")
    settle()
# ---------- Virtual selection: a highlight that spans boxes ----------
# Browsers refuse to select across separate editable boxes, so a selection
# that crosses lines is OUR range: we paint it, and Delete, typing, cut and
# copy all act on exactly that range!
SEL_COLOR = "rgba(168, 85, 247, 0.4)" if (location.pathname.indexOf("bitbook") != (-1)) else "rgba(20, 149, 255, 0.35)"
vs = None
vsLayer = None
vsQueued = False
drag = None
vcss = document.createElement("style")
vcss.textContent = "#wysiwyg-canvas.kd-vs ::selection{background:transparent !important;color:inherit !important}"
document.head.appendChild(vcss)
def editableBoxes():
    def _cb7smt_18(x):
        return x.getAttribute("contenteditable") == "true"
    return allBoxes().filter(_cb7smt_18)
def startOf(b):
    w = document.createTreeWalker(b, NodeFilter.SHOW_TEXT)
    t = w.nextNode()
    return {"n": t, "o": 0} if t else {"n": b, "o": 0}
def endOf(b):
    w = document.createTreeWalker(b, NodeFilter.SHOW_TEXT)
    t = None
    let n
    js(r"""while ((n = w.nextNode())) t = n;""")
    return {"n": t, "o": t.nodeValue.length} if t else {"n": b, "o": b.childNodes.length}
def vsRange():
    if ((not vs) or (not vs.a.n.isConnected)) or (not vs.f.n.isConnected):
        return None
    r = document.createRange()
    try:
        r.setStart(vs.a.n, vs.a.o)
        r.setEnd(vs.f.n, vs.f.o)
        if r.collapsed and ((vs.a.n != vs.f.n) or (vs.a.o != vs.f.o)):
            r.setStart(vs.f.n, vs.f.o)
            r.setEnd(vs.a.n, vs.a.o)
    except Exception as e:
        return None
    return None if r.collapsed else r
def boxAtBoundary(container, offset, isEnd):
    if container == ed:
        return blockOf(ed.childNodes[Math.max(0, offset - 1)] if isEnd else ed.childNodes[offset])
    return blockOf(container)
def vsInfo():
    R = vsRange()
    if not R:
        return None
    return {"R": R, "sb": boxAtBoundary(R.startContainer, R.startOffset, False), "eb": boxAtBoundary(R.endContainer, R.endOffset, True), "sel": window.getSelection()}
def vsText(R):
    out = []
    def _cb7smt_19(b):
        if not R.intersectsNode(b):
            return
        br = document.createRange()
        br.selectNodeContents(b)
        sub = document.createRange()
        if R.compareBoundaryPoints(Range.START_TO_START, br) > 0:
            sub.setStart(R.startContainer, R.startOffset)
        else:
            sub.setStart(br.startContainer, br.startOffset)
        if R.compareBoundaryPoints(Range.END_TO_END, br) < 0:
            sub.setEnd(R.endContainer, R.endOffset)
        else:
            sub.setEnd(br.endContainer, br.endOffset)
        out.push(sub.toString().replace(regex("​", "g"), ""))
    editableBoxes().forEach(_cb7smt_19)
    return out.join("\n")
def setVS(a, f):
    vs = {"a": a, "f": f}
    if not vsRange():
        clearVS()
        return
    ed.classList.add("kd-vs")
    s = window.getSelection()
    try:
        if s.rangeCount and (not s.isCollapsed):
            s.collapse(s.anchorNode, s.anchorOffset)
    except Exception as e:
        pass
    soonPaint()
def clearVS():
    if not vs:
        return
    vs = None
    ed.classList.remove("kd-vs")
    if vsLayer:
        vsLayer.textContent = ""
def soonPaint():
    if not vsQueued:
        vsQueued = True
        requestAnimationFrame(paintVS)
def paintVS():
    vsQueued = False
    if not vsLayer:
        vsLayer = document.createElement("div")
        vsLayer.id = "kd-vs-layer"
        vsLayer.setAttribute("aria-hidden", "true")
        vsLayer.style.cssText = "position:fixed;left:0;top:0;width:0;height:0;pointer-events:none;z-index:41"
        document.body.appendChild(vsLayer)
    vsLayer.textContent = ""
    R = vsRange()
    if not R:
        return
    frag = document.createDocumentFragment()
    def _cb7smt_20(x, y, w, h, tab):
        d = document.createElement("div")
        d.style.cssText = ((((((((("position:fixed;left:" + x) + "px;top:") + y) + "px;width:") + w) + "px;height:") + h) + "px;background:") + SEL_COLOR) + (";border-radius:0 3px 3px 0" if tab else "")
        frag.appendChild(d)
    add = _cb7smt_20
    boxes = editableBoxes()
    def _cb7smt_21(b, i):
        if not R.intersectsNode(b):
            return
        br = document.createRange()
        br.selectNodeContents(b)
        sub = document.createRange()
        if R.compareBoundaryPoints(Range.START_TO_START, br) > 0:
            sub.setStart(R.startContainer, R.startOffset)
        else:
            sub.setStart(br.startContainer, br.startOffset)
        endsHere = R.compareBoundaryPoints(Range.END_TO_END, br) <= 0
        if endsHere:
            sub.setEnd(R.endContainer, R.endOffset)
        else:
            sub.setEnd(br.endContainer, br.endOffset)
        lastRect = None
        def _cb7smt_22(rc):
            if (rc.width > 0) and (rc.height > 0):
                add(rc.left, rc.top, rc.width, rc.height)
                lastRect = rc
        [].forEach.call(sub.getClientRects(), _cb7smt_22)
        # A selected line break shows as a little tab at the end of its line!
        if (not endsHere) and (i < (boxes.length - 1)):
            const bb = b.getBoundingClientRect()
            if lastRect:
                add(lastRect.right, lastRect.top, 9, lastRect.height, True)
            else:
                add(bb.left, bb.top, 9, Math.min(bb.height, 28), True)
    boxes.forEach(_cb7smt_21)
    vsLayer.appendChild(frag)
def _cb7smt_23():
    if vs:
        soonPaint()
document.addEventListener("scroll", _cb7smt_23, True)
def _cb7smt_24():
    if vs:
        soonPaint()
window.addEventListener("resize", _cb7smt_24)
def caretIn(node, offset):
    b = blockOf(node)
    if b and b.focus:
        b.focus({"preventScroll": True})
    placeCaret(node, offset)
def selectAllVS():
    boxes = editableBoxes()
    if not boxes.length:
        return False
    setVS(startOf(boxes[0]), endOf(boxes[boxes.length - 1]))
    return True
# Nearest box to a point, with the caret position inside it (past a margin = line edge)!
def pointInNearestBox(x, y):
    boxes = editableBoxes()
    if not boxes.length:
        return None
    best = boxes[boxes.length - 1]
    bestD = Infinity
    def _cb7smt_25(b):
        const r = b.getBoundingClientRect()
        d = (r.top - y) if (y < r.top) else ((y - r.bottom) if (y > r.bottom) else 0)
        if d < bestD:
            bestD = d
            best = b
    boxes.forEach(_cb7smt_25)
    r = best.getBoundingClientRect()
    cx = Math.max(r.left + 1, Math.min(x, r.right - 1))
    cy = Math.max(r.top + 2, Math.min(y, r.bottom - 2))
    p = caretAtPoint(cx, cy)
    if p and best.contains(p.node):
        return {"box": best, "node": p.node, "offset": p.offset}
    const e = startOf(best) if (y < r.top) else endOf(best)
    return {"box": best, "node": e.n, "offset": e.o}
def stepChar(f, dir):
    b = blockOf(f.n)
    if f.n.nodeType == 3:
        if (dir > 0) and (f.o < f.n.nodeValue.length):
            return {"n": f.n, "o": f.o + 1}
        if (dir < 0) and (f.o > 0):
            return {"n": f.n, "o": f.o - 1}
        const w = document.createTreeWalker(b, NodeFilter.SHOW_TEXT)
        w.currentNode = f.n
        const t = w.nextNode() if (dir > 0) else w.previousNode()
        if t:
            return {"n": t, "o": 0} if (dir > 0) else {"n": t, "o": t.nodeValue.length}
    nb = neighbor(b, dir)
    if not nb:
        return endOf(b) if (dir > 0) else startOf(b)
    return startOf(nb) if (dir > 0) else endOf(nb)
def stepFocus(f, key):
    if (key == "ArrowLeft") or (key == "ArrowRight"):
        return stepChar(f, 1 if (key == "ArrowRight") else (-1))
    up = key == "ArrowUp"
    r = document.createRange()
    try:
        r.setStart(f.n, f.o)
    except Exception as e:
        return f
    r.collapse(True)
    rect = rectOfCaret(r)
    b = blockOf(f.n)
    if rect:
        const p = caretAtPoint(rect.left, (rect.top - 4) if up else (rect.bottom + 4))
        def _cb7smt_26():
            q = document.createRange()
            q.setStart(p.node, p.offset)
            q.collapse(True)
            return q
        def _cb7smt_27():
            q = document.createRange()
            q.setStart(p.node, p.offset)
            q.collapse(True)
            return q
        def _cb7smt_28():
            q = document.createRange()
            q.setStart(p.node, p.offset)
            q.collapse(True)
            return q
        def _cb7smt_29():
            q = document.createRange()
            q.setStart(p.node, p.offset)
            q.collapse(True)
            return q
        if ((p and ed.contains(p.node)) and blockOf(p.node)) and ((blockOf(p.node) != b) or (Math.abs((rectOfCaret(_cb7smt_29()) or rect).top - rect.top) > 2)):
            return {"n": p.node, "o": p.offset}
    t = neighbor(b, (-1) if up else 1)
    if t:
        return endOf(t) if up else startOf(t)
    return startOf(b) if up else endOf(b)
def vsKeydown(e):
    if not vs:
        return False
    R = vsRange()
    if not R:
        clearVS()
        return False
    key = e.key
    if e.metaKey or e.ctrlKey:
        const k = String(key).toLowerCase()
        if (k == "z") or (k == "y"):
            clearVS()
        return False
        # copy, cut and paste have their own handlers
    if ((((key == "Shift") or (key == "Control")) or (key == "Alt")) or (key == "Meta")) or (key == "CapsLock"):
        return False
    if e.shiftKey and regex("^Arrow", "").test(key):
        e.preventDefault()
        setVS(vs.a, stepFocus(vs.f, key))
        return True
    if key == "Escape":
        clearVS()
        return True
    if regex("^(ArrowLeft|ArrowUp|Home)$", "").test(key):
        e.preventDefault()
        clearVS()
        caretIn(R.startContainer, R.startOffset)
        return True
    if regex("^(ArrowRight|ArrowDown|End)$", "").test(key):
        e.preventDefault()
        clearVS()
        caretIn(R.endContainer, R.endOffset)
        return True
    if (key == "Backspace") or (key == "Delete"):
        e.preventDefault()
        const info = vsInfo()
        clearVS()
        deleteCross(info)
        return True
    if key == "Enter":
        e.preventDefault()
        const info = vsInfo()
        clearVS()
        deleteCross(info)
        const b = blockOf(window.getSelection().anchorNode)
        if isTextBox(b):
            splitBox(b, window.getSelection().getRangeAt(0))
        return True
    if key.length == 1:
        const info = vsInfo()
        clearVS()
        deleteCross(info)
        return False
    # the typed letter lands in the collapsed caret
    return False
# Shift+Arrow at the edge of a box starts a selection that crosses into the next box!
def startVSFromKey(e, b, sel):
    if (not sel.rangeCount) or (not regex("^Arrow(Left|Right|Up|Down)$", "").test(e.key)):
        return False
    a = {"n": sel.anchorNode, "o": sel.anchorOffset}
    f = {"n": sel.focusNode, "o": sel.focusOffset}
    fr = document.createRange()
    try:
        fr.setStart(f.n, f.o)
    except Exception as err:
        return False
    fr.collapse(True)
    edge = False
    if e.key == "ArrowLeft":
        edge = atBoundary(b, fr, False)
    elif e.key == "ArrowRight":
        edge = atBoundary(b, fr, True)
    else:
        const up = e.key == "ArrowUp"
        const cur = rectOfCaret(fr)
        const ln = lineRect(b, not up)
        edge = ((not (not cur)) and (not (not ln))) and (Math.abs(cur.top - ln.top) < (lineH(b, ln) * 0.75))
    if not edge:
        return False
    nf = stepFocus(f, e.key)
    if blockOf(nf.n) == b:
        return False
    e.preventDefault()
    setVS(a, nf)
    return True
def copyVS(e):
    R = vsRange()
    if not R:
        return False
    try:
        const h = document.createElement("div")
        h.appendChild(R.cloneContents())
        e.clipboardData.setData("text/plain", vsText(R))
        e.clipboardData.setData("text/html", h.innerHTML.replace(regex(" contenteditable=\"(true|false)\"", "g"), ""))
        e.preventDefault()
        return True
    except Exception as err:
        return False
def _cb7smt_30(e):
    if vs:
        copyVS(e)
ed.addEventListener("copy", _cb7smt_30, True)
def _cb7smt_31(e):
    if not drag:
        return
    if not (e.buttons & 1):
        drag = None
        return
    if not drag.a:
        return
    t = pointInNearestBox(e.clientX, e.clientY)
    if not t:
        return
    if t.box == drag.box:
        if vs:
            clearVS()
        return
    setVS(drag.a, {"n": t.node, "o": t.offset})
document.addEventListener("mousemove", _cb7smt_31)
def _cb7smt_32():
    drag = None
document.addEventListener("mouseup", _cb7smt_32, True)
# ---------- Keys ----------
def rectOfCaret(range):
    rect = None
    rs = range.getClientRects()
    if rs.length:
        rect = rs[0]
    if (not rect) or (((not rect.width) and (not rect.height)) and (not rect.top)):
        const el = range.startContainer if (range.startContainer.nodeType == 1) else range.startContainer.parentElement
        rect = el.getBoundingClientRect() if el else None
    return rect
def lineH(b, rect):
    lh = parseFloat(getComputedStyle(b).lineHeight)
    return lh if (isFinite(lh) and (lh > 0)) else Math.max(16, ((rect and rect.height) or 16) * 1.4)
def lineRect(b, end):
    r = document.createRange()
    r.selectNodeContents(b)
    r.collapse(not end)
    rect = rectOfCaret(r)
    return rect or b.getBoundingClientRect()
def caretAtPoint(x, y):
    if document.caretPositionFromPoint:
        const p = document.caretPositionFromPoint(x, y)
        return {"node": p.offsetNode, "offset": p.offset} if p else None
    if document.caretRangeFromPoint:
        const r = document.caretRangeFromPoint(x, y)
        return {"node": r.startContainer, "offset": r.startOffset} if r else None
    return None
def moveTo(target, x, up):
    rb = target.getBoundingClientRect()
    y = (rb.bottom - 3) if up else (rb.top + 3)
    target.focus and target.focus({"preventScroll": True})
    p = caretAtPoint(x, y)
    if p and target.contains(p.node):
        placeCaret(p.node, p.offset)
    elif up:
        caretToEnd(target)
    else:
        caretToStart(target)
    try:
        target.scrollIntoView({"block": "nearest"})
    except Exception as e:
        pass
def _cb7smt_33(e):
    if e.isComposing or isField(e.target):
        return
    mod = e.metaKey or e.ctrlKey
    key = e.key
    # Select All spans every box (a virtual selection, since browsers never select across separate boxes)!
    if ((mod and (not e.shiftKey)) and (not e.altKey)) and ((key == "a") or (key == "A")):
        if selectAllVS():
            e.preventDefault()
        return
    if vsKeydown(e):
        return
    # Undo / redo for all structural edits!
    if (mod and (not e.altKey)) and ((((key == "z") or (key == "Z")) or (key == "y")) or (key == "Y")):
        if hasBitbookUndo:
            return
        # Bitbook's own handler does it
        e.preventDefault()
        if ((key == "z") or (key == "Z")) and (not e.shiftKey):
            undo()
        else:
            redoIt()
        return
    if mod or e.altKey:
        return
    sel = window.getSelection()
    if not sel.rangeCount:
        return
    info = crossInfo()
    # Anything typed over a selection that spans boxes replaces it!
    if info:
        if (key == "Backspace") or (key == "Delete"):
            e.preventDefault()
            deleteCross(info)
        elif key == "Enter":
            e.preventDefault()
            deleteCross(info)
            const b = blockOf(window.getSelection().anchorNode)
            if isTextBox(b):
                splitBox(b, window.getSelection().getRangeAt(0))
        elif key.length == 1:
            deleteCross(info)
        return
ed.addEventListener("keydown", _cb7smt_33, True)
# Single-box keys run AFTER the app's own handlers (macros on Enter, quick blocks...)!
def _cb7smt_34(e):
    if ((((e.isComposing or e.defaultPrevented) or e.metaKey) or e.ctrlKey) or e.altKey) or isField(e.target):
        return
    key = e.key
    sel = window.getSelection()
    if not sel.rangeCount:
        return
    range = sel.getRangeAt(0)
    b = blockOf(range.startContainer)
    if not b:
        return
    # Within one box the browser handles a selection, except Enter (needs our split)!
    if ((key == "Enter") and (not e.shiftKey)) and (not e.defaultPrevented):
        if not isTextBox(b):
            return
        e.preventDefault()
        checkpoint()
        if not sel.isCollapsed:
            range.deleteContents()
        splitBox(b, window.getSelection().getRangeAt(0))
        settle()
        return
    if e.shiftKey:
        startVSFromKey(e, b, sel)
        return
    if not sel.isCollapsed:
        return
    if not isTextBox(b):
        return
    if (key == "Backspace") and atBoundary(b, range, False):
        e.preventDefault()
        checkpoint()
        joinBackward(b)
        settle()
        return
    if (key == "Delete") and atBoundary(b, range, True):
        e.preventDefault()
        checkpoint()
        joinForward(b)
        settle()
        return
    if (key == "ArrowLeft") and atBoundary(b, range, False):
        const p = neighbor(b, -1)
        if p:
            e.preventDefault()
            caretToEnd(p)
        return
    if (key == "ArrowRight") and atBoundary(b, range, True):
        const n = neighbor(b, 1)
        if n:
            e.preventDefault()
            caretToStart(n)
        return
    if (key == "ArrowUp") or (key == "ArrowDown"):
        const up = key == "ArrowUp"
        const t = neighbor(b, (-1) if up else 1)
        if not t:
            return
        const cur = rectOfCaret(range)
        const edge = lineRect(b, not up)
        if (not cur) or (not edge):
            return
        # Inline chips and pictures make a line's top uneven, so compare against a whole line height (not the glyph height)!
        if Math.abs(cur.top - edge.top) < (lineH(b, edge) * 0.75):
            e.preventDefault()
            moveTo(t, cur.left, up)
ed.addEventListener("keydown", _cb7smt_34)
# The same applies to cut, drop-over-selection and IME input that bypass keydown!
def _cb7smt_35(e):
    if busy or (not e.inputType):
        return
    info = crossInfo()
    if not info:
        return
    if e.inputType.indexOf("delete") == 0:
        e.preventDefault()
        deleteCross(info)
    elif (e.inputType.indexOf("insert") == 0) and (e.inputType != "insertParagraph"):
        deleteCross(info)
ed.addEventListener("beforeinput", _cb7smt_35)
def _cb7smt_36(e):
    if isField(e.target):
        return
    if vs:
        const vinfo = vsInfo()
        if vinfo and copyVS(e):
            clearVS()
            deleteCross(vinfo)
        return
    info = crossInfo()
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
    deleteCross(info)
ed.addEventListener("cut", _cb7smt_36, True)
# ---------- Paste: lines become boxes ----------
def cleanHTML(html):
    d = new DOMParser().parseFromString(String(html or ""), "text/html")
    def _cb7smt_37(n):
        n.remove()
    d.querySelectorAll("script, style, link, meta, iframe, object, embed, title").forEach(_cb7smt_37)
    def _cb7smt_38(n):
        def _cb7smt_39(a):
            if ((regex("^on", "i").test(a.name) or (a.name == "contenteditable")) or (a.name == "data-rb")) or (a.name == "id"):
                n.removeAttribute(a.name)
        [].slice.call(n.attributes).forEach(_cb7smt_39)
    d.querySelectorAll("*").forEach(_cb7smt_38)
    return d.body
# Break pasted content into [{ tag, nodes }] lines!
def toLines(body):
    lines = []
    inline = None
    def _cb7smt_40():
        if inline and inline.nodes.length:
            lines.push(inline)
        inline = None
    flush = _cb7smt_40
    js(r"""(function walk(parent) {
            [].slice.call(parent.childNodes).forEach(function (n) {
                if (n.nodeType === 1 && /^(UL|OL)$/.test(n.tagName)) { flush(); [].forEach.call(n.children, function (li) { lines.push({ tag: 'DIV', nodes: [].slice.call(li.childNodes), bullet: true }); }); return; }
                if (n.nodeType === 1 && /^(H[1-6]|BLOCKQUOTE|PRE)$/.test(n.tagName)) { flush(); lines.push({ tag: n.tagName, nodes: [].slice.call(n.childNodes) }); return; }
                if (n.nodeType === 1 && /^(DIV|P|SECTION|ARTICLE|TR|TABLE|TBODY|FIGURE|DETAILS)$/.test(n.tagName)) {
                    flush();
                    if (n.querySelector('div, p, h1, h2, h3, h4, h5, h6, ul, ol, blockquote, pre, tr')) walk(n);
                    else lines.push({ tag: 'DIV', nodes: [].slice.call(n.childNodes) });
                    return;
                }
                if (n.nodeType === 1 && n.tagName === 'BR') { flush(); lines.push({ tag: 'DIV', nodes: [] }); return; }
                if (!inline) inline = { tag: 'DIV', nodes: [] };
                inline.nodes.push(n);
            });
        })(body);""")
    flush()
    return lines
def _cb7smt_41(e):
    cd = e.clipboardData
    if ((not cd) or (cd.files and cd.files.length)) or isField(e.target):
        return
    if vs:
        const vinfo = vsInfo()
        clearVS()
        if vinfo:
            deleteCross(vinfo)
    sel = window.getSelection()
    if (not sel.rangeCount) or (not ed.contains(sel.anchorNode)):
        return
    lines = None
    html = cd.getData("text/html")
    text = cd.getData("text/plain")
    if html:
        lines = toLines(cleanHTML(html))
    elif text:
        def _cb7smt_42(t):
            return {"tag": "DIV", "nodes": [document.createTextNode(t)] if t else []}
        lines = text.replace(regex("\\r\\n?", "g"), "\n").split("\n").map(_cb7smt_42)
    if (not lines) or (lines.length < 2):
        return
    # one line: the browser pastes it into the box
    e.preventDefault()
    checkpoint()
    info = crossInfo()
    if info:
        deleteCross(info)
    elif not sel.isCollapsed:
        sel.getRangeAt(0).deleteContents()
    range = window.getSelection().getRangeAt(0)
    b = blockOf(range.startContainer)
    if not isTextBox(b):
        return
    tailR = document.createRange()
    tailR.setStart(range.startContainer, range.startOffset)
    tailR.setEnd(b, b.childNodes.length)
    tail = tailR.extractContents()
    def _cb7smt_43(ln, host):
        const el = host or document.createElement(ln.tag)
        if not host:
            el.setAttribute("contenteditable", "true")
        def _cb7smt_44(n):
            el.appendChild(n.cloneNode(True))
        ln.nodes.forEach(_cb7smt_44)
        return el
    mk = _cb7smt_43
    # First pasted line joins the text before the caret!
    def _cb7smt_45(x):
        if isBlank(b):
            x.remove()
    [].slice.call(b.querySelectorAll("br")).forEach(_cb7smt_45)
    def _cb7smt_46(n):
        b.appendChild(n.cloneNode(True))
    lines[0].nodes.forEach(_cb7smt_46)
    last = b
    cfor let i = 1; i < lines.length; i += 1:
        const el = mk(lines[i])
        last.after(el)
        last = el
    # The text that followed the caret joins the end of the last pasted line!
    def _cb7smt_47(x):
        if isBlank(last) and (last != b):
            x.remove()
    [].slice.call(last.querySelectorAll("br")).forEach(_cb7smt_47)
    idx = last.childNodes.length
    last.appendChild(tail)
    ensureFiller(last)
    ensureFiller(b)
    ensureBlocks()
    placeCaret(last, Math.min(idx, last.childNodes.length))
    fire(last, "insertFromPaste")
    settle()
ed.addEventListener("paste", _cb7smt_41, True)
# ---------- Clicks outside every box: land the caret in the nearest one ----------
def _cb7smt_48(e):
    if e.button != 0:
        return
    if e.target != ed:
        # Shift+click across boxes extends our virtual selection; a plain press starts a drag!
        const hb = blockOf(e.target)
        const s0 = window.getSelection()
        if e.shiftKey and hb:
            const a0 = vs.a if vs else ({"n": s0.anchorNode, "o": s0.anchorOffset} if (s0.rangeCount and ed.contains(s0.anchorNode)) else None)
            const t0 = pointInNearestBox(e.clientX, e.clientY)
            if (a0 and t0) and (blockOf(a0.n) != t0.box):
                e.preventDefault()
                setVS(a0, {"n": t0.node, "o": t0.offset})
                return
        clearVS()
        const pp = caretAtPoint(e.clientX, e.clientY) if hb else None
        drag = {"box": hb, "a": {"n": pp.node, "o": pp.offset} if (pp and hb.contains(pp.node)) else None} if hb else None
        return
    clearVS()
    def _cb7smt_49(x):
        return x.getAttribute("contenteditable") == "true"
    boxes = allBoxes().filter(_cb7smt_49)
    if not boxes.length:
        return
    best = boxes[boxes.length - 1]
    bestD = Infinity
    def _cb7smt_50(b):
        const r = b.getBoundingClientRect()
        d = (r.top - e.clientY) if (e.clientY < r.top) else ((e.clientY - r.bottom) if (e.clientY > r.bottom) else 0)
        if d < bestD:
            bestD = d
            best = b
    boxes.forEach(_cb7smt_50)
    e.preventDefault()
    r = best.getBoundingClientRect()
    p = caretAtPoint(Math.max(r.left + 1, Math.min(e.clientX, r.right - 1)), Math.max(r.top + 2, Math.min(e.clientY, r.bottom - 2)))
    best.focus and best.focus({"preventScroll": True})
    if p and best.contains(p.node):
        placeCaret(p.node, p.offset)
    else:
        caretToEnd(best)
ed.addEventListener("mousedown", _cb7smt_48)
# The rest of the app asks canvas.focus() to put the caret back: do it in the last box!
def _cb7smt_51():
    s = window.getSelection()
    if s.rangeCount and ed.contains(s.anchorNode):
        const b = blockOf(s.anchorNode)
        if b and b.focus:
            b.focus({"preventScroll": True})
            return
    def _cb7smt_52(x):
        return x.getAttribute("contenteditable") == "true"
    boxes = allBoxes().filter(_cb7smt_52)
    if boxes.length:
        caretToEnd(boxes[boxes.length - 1])
ed.focus = _cb7smt_51
# ---------- Block formats (Normal, Heading 1-3, Quote, Code, lists) ----------
# The boxes a format applies to: every box in a virtual selection, else the caret's box!
def targetBoxes():
    R = vsRange()
    if R:
        def _cb7smt_53(b):
            return R.intersectsNode(b)
        return editableBoxes().filter(_cb7smt_53)
    s = window.getSelection()
    if not s.rangeCount:
        return []
    b = blockOf(s.anchorNode)
    return [b] if (b and (b.getAttribute("contenteditable") == "true")) else []
def caretOff(b):
    s = window.getSelection()
    if (not s.rangeCount) or (not b.contains(s.anchorNode)):
        return None
    r = document.createRange()
    r.selectNodeContents(b)
    r.setEnd(s.anchorNode, s.anchorOffset)
    return r.toString().length
def restoreOff(n, off):
    if off == None:
        return
    n.focus and n.focus({"preventScroll": True})
    w = document.createTreeWalker(n, NodeFilter.SHOW_TEXT)
    let t
    left = off
    js(r"""while ((t = w.nextNode())) { if (left <= t.nodeValue.length) { placeCaret(t, left); return; } left -= t.nodeValue.length; }""")
    caretToEnd(n)
# Takes a list item out of its list (splitting the list around it)!
def pullOutOfList(li, el):
    list = li.parentNode
    after = []
    cfor let n = li.nextElementSibling; n; n = n.nextElementSibling:
        after.push(n)
    list.after(el)
    if after.length:
        const tail = list.cloneNode(False)
        def _cb7smt_54(n):
            tail.appendChild(n)
        after.forEach(_cb7smt_54)
        el.after(tail)
    li.remove()
    if not list.children.length:
        list.remove()
def retag(b, tag, cls):
    off = caretOff(b)
    n = document.createElement(tag)
    n.setAttribute("contenteditable", "true")
    if cls:
        n.className = cls
    st = b.getAttribute("style")
    if st:
        n.setAttribute("style", st)
    while b.firstChild:
        n.appendChild(b.firstChild)
    ensureFiller(n)
    if b.tagName == "LI":
        pullOutOfList(b, n)
    else:
        b.replaceWith(n)
    restoreOff(n, off)
    return n
def setBlock(tag, cls):
    boxes = targetBoxes()
    if not boxes.length:
        return False
    checkpoint()
    def _cb7smt_55(b):
        retag(b, tag, cls)
    boxes.forEach(_cb7smt_55)
    ensureBlocks()
    fire(blockOf(window.getSelection().anchorNode) or ed, "formatBlock")
    settle()
    return True
def toggleList(ordered):
    boxes = targetBoxes()
    if not boxes.length:
        return False
    checkpoint()
    want = "OL" if ordered else "UL"
    def _cb7smt_56(b):
        if b.tagName == "LI":
            const list = b.parentNode
            if list.tagName == want:
                retag(b, "div")
                return
            # Other list type: the whole list switches!
            const nl = document.createElement(want.toLowerCase())
            nl.setAttribute("contenteditable", "false")
            if not ordered:
                nl.className = "bulleted-list"
            while list.firstChild:
                nl.appendChild(list.firstChild)
            list.replaceWith(nl)
            return
        if not regex("^(DIV|P|H[1-6]|BLOCKQUOTE|PRE)$", "").test(b.tagName):
            return
        off = caretOff(b)
        li = document.createElement("li")
        li.setAttribute("contenteditable", "true")
        while b.firstChild:
            li.appendChild(b.firstChild)
        ensureFiller(li)
        prev = b.previousElementSibling
        next = b.nextElementSibling
        let list
        if prev and (prev.tagName == want):
            list = prev
            list.appendChild(li)
            b.remove()
        else:
            list = document.createElement(want.toLowerCase())
            list.setAttribute("contenteditable", "false")
            if not ordered:
                list.className = "bulleted-list"
            list.appendChild(li)
            b.replaceWith(list)
        if (next and (next.tagName == want)) and (next.parentNode == ed):
            while next.firstChild:
                list.appendChild(next.firstChild)
            next.remove()
        restoreOff(li, off)
    boxes.forEach(_cb7smt_56)
    ensureBlocks()
    fire(blockOf(window.getSelection().anchorNode) or ed, "insertUnorderedList")
    settle()
    return True
def align(a):
    boxes = targetBoxes()
    if not boxes.length:
        return False
    checkpoint()
    def _cb7smt_57(b):
        b.style.textAlign = "" if (a == "left") else a
        if not b.getAttribute("style"):
            b.removeAttribute("style")
    boxes.forEach(_cb7smt_57)
    fire(boxes[0], "formatJustify")
    settle()
    return True
def currentBoxTag():
    s = window.getSelection()
    b = blockOf(s.anchorNode) if s.rangeCount else None
    return (("LI:" + b.parentNode.tagName) if (b.tagName == "LI") else b.tagName) if b else ""
ensureBlocks()
def _cb7smt_58():
    return not (not vsRange())
window.KdBlockEditor = {"keepFocus": keepFocusSoon, "setBlock": setBlock, "align": align, "toggleList": toggleList, "currentBoxTag": currentBoxTag, "selectAll": selectAllVS, "clearSelection": clearVS, "hasVirtualSelection": _cb7smt_58, "virtualRange": vsRange, "ensureBlocks": ensureBlocks, "blockOf": blockOf, "splitBox": splitBox, "undo": undo, "redo": redoIt, "allBoxes": allBoxes}
