# radix: js wrap
# =====================================================================
# Chip guard! One shared rule for EVERY formatting chip in the note (Gel Orbs, Gel Bubbles and all their
# cousins, Aero and Logo chips, Unique Chips, Custom Chips, Custom CSS chips, tag chips, Annotate highlights,
# effect text, style packs...):
# 1. A chip is never empty. An empty inline chip would collapse to a thin line (it has no text to give it a
# height), so it always holds a zero-width placeholder and keeps its full chip shape and size!
# 2. Deleting the last letter of a chip (Backspace, Delete, word delete or deleting a selection inside it) leaves
# the empty chip in place with the caret inside, so typing goes right back into it! Only a Backspace on an
# already empty chip removes it, and Delete on an empty chip hops over it!
# 3. Typing into an emptied chip drops the placeholder, so the saved text stays clean!
# (Bold, italic, underline and the like are handled by each app's own code.)
# window.KdChips = { sel: () => selector, host, seed }
# =====================================================================
js("'use strict'")
MARK = "​"
canvas = document.getElementById("wysiwyg-canvas")
if not canvas:
    return
BASE = [".gel-orb", "span[class*=\"-chip\"]", "span[class*=\"gel-chip-\"]", "span[class*=\"megachip-\"]", "span[class*=\"droplet-\"]", "span[class*=\"effect-\"]", "span[class*=\"mkt-\"]", "span[class*=\"orange-hl-\"]", "span[class*=\"dev-chip-\"]", ".uni-chip", ".cc-chip", ".us-chip", ".bbcss-chip", "mark.an-hl", ".spark-text", ".liquid-underline", ".glossy-border-badge", ".cyber-glow-spark", ".liquid-text-glow", ".aqua-bubble-text", ".reflected-text-block", ".embossed-glass-text", ".kinetic-wave-text"].join(", ")
# plus whatever styles the app itself knows about (and the style packs')
def selector():
    s = BASE
    try:
        if (typeof(FMT_STYLE_SPAN_SEL)) == "string":
            s += ", " + FMT_STYLE_SPAN_SEL
    except Exception as e:
        pass
    try:
        if (typeof(fmtPackSuffix)) == "function":
            s += fmtPackSuffix()
    except Exception as e:
        pass
    return s
def lockedPieces(c):
    return c.querySelector("input, textarea, button, select, [contenteditable=\"false\"]")
# the innermost chip around a node (never an applet or a chip holding locked pieces)
def host(node):
    el = node and (node.parentElement if (node.nodeType == 3) else node)
    if (not el) or (not el.closest):
        return None
    s = None
    try:
        s = el.closest(selector())
    except Exception as e:
        return None
    while s:
        if ((((s != canvas) and canvas.contains(s)) and (s.getAttribute("contenteditable") != "false")) and s.isContentEditable) and (not lockedPieces(s)):
            return s
        s = s.parentElement.closest(selector()) if (s.parentElement and s.parentElement.closest) else None
    return None
text = lambda el: (el.textContent or "").split(MARK).join("")
@arrow
def _cbzwm6_1():
    try:
        if (typeof(autoSaveCanvasContent)) == "function":
            autoSaveCanvasContent()
    except Exception as e:
        pass
save = _cbzwm6_1
def caretIn(el):
    t = el.lastChild
    if (not t) or (t.nodeType != 3):
        t = document.createTextNode(MARK)
        el.appendChild(t)
    r = document.createRange()
    r.setStart(t, t.length)
    r.collapse(True)
    sel = window.getSelection()
    sel.removeAllRanges()
    sel.addRange(r)
# swaps a chip's whole text for the placeholder (a normal edit, so Undo brings the letters back)
def keep(el):
    sel = window.getSelection()
    try:
        const r = document.createRange()
        r.selectNodeContents(el)
        sel.removeAllRanges()
        sel.addRange(r)
        document.execCommand("insertText", False, MARK)
    except Exception as e:
        pass
    if not el.isConnected:
        return False
    # (the browser dropped it)
    if (text(el) != "") or ((el.textContent or "").indexOf(MARK) == (-1)):
        el.textContent = MARK
    el.setAttribute("data-empty-style", "1")
    caretIn(el)
    return True
# a brand new empty chip at the caret (made by any menu) gets its placeholder, so it has its full size
def seed():
    s = window.getSelection()
    if ((not s) or (not s.rangeCount)) or (not s.isCollapsed):
        return
    h = host(s.anchorNode)
    if (not h) or ((h.textContent or "") != ""):
        return
    while h.firstChild:
        h.removeChild(h.firstChild)
    h.appendChild(document.createTextNode(MARK))
    h.setAttribute("data-empty-style", "1")
    caretIn(h)
seedT = 0
def _cbzwm6_2():
    if seedT:
        return
    def _cbzwm6_3():
        seedT = 0
        seed()
    seedT = setTimeout(_cbzwm6_3, 0)
document.addEventListener("selectionchange", _cbzwm6_2)
def _cbzwm6_4(ev):
    try:
        const type = ev.inputType or ""
        if (((type.indexOf("delete") != 0) or ev.isComposing) or (type == "deleteByCut")) or (type == "deleteByDrag"):
            return
        const sel = window.getSelection()
        if not sel.rangeCount:
            return
        const cur = sel.getRangeAt(0)
        if not canvas.contains(cur.commonAncestorContainer):
            return
        const backward = regex("Backward", "").test(type)
        # what would this keypress delete?
        let target = None
        try:
            const tr = ev.getTargetRanges() if ev.getTargetRanges else []
            if tr and (tr.length == 1):
                target = document.createRange()
                target.setStart(tr[0].startContainer, tr[0].startOffset)
                target.setEnd(tr[0].endContainer, tr[0].endOffset)
        except Exception as e:
            target = None
        if not target:
            target = cur.cloneRange()
        # the chip this deletion lives in (or the one chip it exactly covers)
        let h = host(target.commonAncestorContainer)
        if ((not h) and (target.startContainer == target.endContainer)) and ((target.endOffset - target.startOffset) == 1):
            const n = target.startContainer.childNodes and target.startContainer.childNodes[target.startOffset]
            if (n and (n.nodeType == 1)) and (host(n) == n):
                h = n
        if (not h) and sel.isCollapsed:
            const at = host(cur.startContainer)
            if at and (text(at) == ""):
                h = at
        if not h:
            return
        if text(h) == "":
            # already empty. Backspace removes it, Delete hops over it and deletes what is next
            ev.preventDefault()
            const r = document.createRange()
            r.setStartAfter(h)
            r.collapse(True)
            if backward:
                const parent = h.parentNode
                const idx = Array.prototype.indexOf.call(parent.childNodes, h)
                h.remove()
                r.setStart(parent, Math.min(idx, parent.childNodes.length))
                r.collapse(True)
                sel.removeAllRanges()
                sel.addRange(r)
            else:
                sel.removeAllRanges()
                sel.addRange(r)
                try:
                    document.execCommand("forwardDelete")
                except Exception as e:
                    pass
            save()
            return
        # this deletion would wipe the chip's whole text, so empty it but keep it
        const gone = target.toString().split(MARK).join("")
        if (not gone) or (gone != text(h)):
            return
        ev.preventDefault()
        keep(h)
        save()
    except Exception as e:
        pass
canvas.addEventListener("beforeinput", _cbzwm6_4, True)
# real text arrived in an emptied chip, so the placeholder goes and the caret stays put
def _cbzwm6_5():
    try:
        const sel = window.getSelection()
        if not sel.rangeCount:
            return
        const h = host(sel.anchorNode)
        if ((not h) or (not h.hasAttribute("data-empty-style"))) or (text(h) == ""):
            return
        const an = sel.anchorNode
        const ao = sel.anchorOffset
        let off = ao
        const walker = document.createTreeWalker(h, NodeFilter.SHOW_TEXT)
        const nodes = []
        while walker.nextNode():
            nodes.push(walker.currentNode)
        def _cbzwm6_6(t):
            if t.data.indexOf(MARK) == (-1):
                return
            if t == an:
                off = ao - (t.data.slice(0, ao).split(MARK).length - 1)
            t.data = t.data.split(MARK).join("")
        nodes.forEach(_cbzwm6_6)
        h.removeAttribute("data-empty-style")
        if (an and (an.nodeType == 3)) and an.isConnected:
            const r = document.createRange()
            r.setStart(an, Math.max(0, Math.min(off, an.length)))
            r.collapse(True)
            sel.removeAllRanges()
            sel.addRange(r)
    except Exception as e:
        pass
canvas.addEventListener("input", _cbzwm6_5)
window.KdChips = {"sel": selector, "host": host, "seed": seed, "handlesChips": True}
