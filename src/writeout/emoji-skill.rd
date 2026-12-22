# radix: js wrap
# =====================================================================
# Custom Emoji / Symbol (Writeout and Bitbook, identical copy in each)!
# Draw on a square canvas with the Annotator's own inks, Theme Pack styles and colors (bitbook/annotate-ink.js) and put the drawing
# right inside your text like an emoji. It is saved as Keydown text:  @@emoji="d='gel:orange:9:M10 20Q30 40 50 50',size='md'"
# Double-click an emoji in the page to draw on it again!
# Needs the Keydown engine (keydown-doc.js) for the drawing itself.
# =====================================================================
js("'use strict'")
if window.KdEmoji:
    return
# The Annotator's inks, Theme Pack styles and colors (bitbook/annotate-ink.js); a small set of our own if it did not load
AIK = lambda: window.AnnotateInk or None
FALLBACK_COLORS = [["red", "#ef4444", "#dc2626", "#f9b4b4"], ["orange", "#f97316", "#ea580c", "#fdc7a2"], ["gold", "#ea9f08", "#ca8a04", "#f7d99c"], ["yellow", "#ead708", "#caa604", "#f7ef9c"], ["lime", "#84cc16", "#65a30d", "#ceeba2"], ["green", "#10b981", "#059669", "#9fe3cd"], ["turquoise", "#30e5cd", "#26b1a5", "#acf5eb"], ["teal", "#06b6d4", "#0891b2", "#9be2ee"], ["cyan", "#30d3e5", "#26a3b1", "#acedf5"], ["blue", "#3b82f6", "#2563eb", "#b1cdfb"], ["purple", "#a855f7", "#9333ea", "#dcbbfc"], ["pink", "#ec4899", "#db2777", "#f7b6d6"], ["slate", "#b4b4b4", "#6f6f6f", "#e1e1e1"]]
COLORS = lambda: AIK().COLORS if AIK() else FALLBACK_COLORS
INKS = lambda: AIK().INKS if AIK() else [["pen", "Felt Pen"], ["marker", "Highlighter"]]
PACKS = lambda: AIK().PACKS if AIK() else []
BASE = lambda: AIK().BASE if AIK() else {"pen": 2.6, "marker": 18}
SIZES = [["s", "S", 0.6], ["m", "M", 1], ["l", "L", 1.7]]
esc = lambda s: String(s).replace(regex("[&<>\"]", "g"), lambda c: {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c])
def css():
    if document.getElementById("kd-emoji-css"):
        return
    s = document.createElement("style")
    s.id = "kd-emoji-css"
    s.textContent = ((((((((((".kd-emoji{display:inline-block;width:1.5em;height:1.5em;vertical-align:-0.32em;margin:0 0.08em;line-height:1;cursor:pointer}" + ".kd-emoji-sm{width:1.15em;height:1.15em;vertical-align:-0.2em}.kd-emoji-lg{width:3.2em;height:3.2em;vertical-align:-0.8em}") + ".kd-emoji svg{display:block;width:100%;height:100%;pointer-events:none}") + ".kde-back{position:fixed;inset:0;z-index:2147483100;display:grid;place-items:center;padding:14px;background:rgba(8,30,52,.5);backdrop-filter:blur(4px)}") + ".kde-card{width:min(420px,100%);max-height:96vh;overflow:auto;background:linear-gradient(180deg,#f7fbff,#e6f2fc);border:1px solid #b6dcff;border-radius:18px;padding:14px 16px;box-shadow:0 20px 60px rgba(0,0,0,.4);font:600 13px \"Segoe UI\",system-ui,sans-serif;color:#1d3a57}") + ".kde-head{display:flex;justify-content:space-between;align-items:center;margin-bottom:8px}.kde-head b{font-size:16px}.kde-head button{border:0;background:none;font-size:22px;cursor:pointer;color:#5b7690}") + ".kde-surface{position:relative;width:100%;aspect-ratio:1/1;border-radius:12px;border:2px solid #7cc3ff;touch-action:none;cursor:crosshair;overflow:hidden;background-color:#fff;background-image:linear-gradient(45deg,#e8eef4 25%,transparent 25%,transparent 75%,#e8eef4 75%),linear-gradient(45deg,#e8eef4 25%,transparent 25%,transparent 75%,#e8eef4 75%);background-size:16px 16px;background-position:0 0,8px 8px}") + ".kde-surface svg{position:absolute;inset:0;width:100%;height:100%;pointer-events:none}") + ".kde-row{display:flex;flex-wrap:wrap;gap:6px;margin-top:8px;align-items:center}") + ".kde-sw{width:22px;height:22px;border-radius:50%;border:2px solid #fff;box-shadow:0 0 0 1px #8aa9c4;cursor:pointer;padding:0}.kde-sw.on{box-shadow:0 0 0 2px #0a6cff}") + ".kde-btn{border:1px solid #9fcbf0;background:#fff;border-radius:999px;padding:4px 11px;font:700 12px \"Segoe UI\",system-ui,sans-serif;color:#1d3a57;cursor:pointer}.kde-btn.on{background:linear-gradient(180deg,#8fd0ff,#1e8fe0);color:#fff;border-color:#0b66b5}") + ".kde-row select{flex:1;min-width:140px;border:1px solid #9fcbf0;border-radius:8px;padding:4px 6px;font:600 12px \"Segoe UI\",system-ui,sans-serif;color:#1d3a57;background:#fff}.kde-go{background:linear-gradient(180deg,#8fe08a,#2a9d22);color:#fff;border-color:#1f7a19}.kde-row input[type=range]{flex:1;min-width:90px}"
    document.head.appendChild(s)
# The drawing dialog. start = { d, size } to edit one; cb(d, size) when it is saved
def open(start, cb):
    css()
    @arrow
    def _cb51he_1(s):
        n = (String(s.d).match(regex("-?\\d+(?:\\.\\d+)?", "g")) or []).map(Number)
        pts = []
        if regex("l0\\.1 0$", "").test(s.d):
            n.length -= 2
        cfor let i = 0; (i + 1) < n.length; i += 2:
            pts.push([n[i], n[i + 1]])
        return {"t": s.t, "c": s.c, "w": s.w, "d": s.d, "pts": pts}
    strokes = (window.kdEmojiStrokes(start and start.d) if window.kdEmojiStrokes else []).map(_cb51he_1)
    ink = INKS()[0][0]
    col = "blue" if COLORS().some(lambda c: c[0] == "blue") else COLORS()[0][0]
    sz = "m"
    erase = False
    size = (start and start.size) or "md"
    cur = None
    back = document.createElement("div")
    back.className = "kde-back"
    packOpts = PACKS().map(lambda pk: ((("<optgroup label=\"" + esc(pk[1])) + "\">") + pk[2].map(lambda st: ((("<option value=\"" + st[0]) + "\">") + esc(st[1])) + "</option>").join("")) + "</optgroup>").join("")
    back.innerHTML = (((((((("<div class=\"kde-card\"><div class=\"kde-head\"><b>Custom Emoji / Symbol</b><button type=\"button\" aria-label=\"Close\">×</button></div>" + "<div class=\"kde-surface\"></div>") + "<div class=\"kde-row kde-inks\"></div>") + ((("<div class=\"kde-row\"><span>Theme Packs</span><select class=\"kde-pack\"><option value=\"\">Choose a style…</option>" + packOpts) + "</select></div>") if packOpts else "")) + "<div class=\"kde-row kde-cols\"></div><div class=\"kde-row kde-sizes\"><span>Size</span></div>") + "<div class=\"kde-row\"><button type=\"button\" class=\"kde-btn kde-erase\">Eraser</button><button type=\"button\" class=\"kde-btn kde-undo\">Undo</button><button type=\"button\" class=\"kde-btn kde-clear\">Clear</button>") + "<span style=\"margin-left:auto\">In text</span><button type=\"button\" class=\"kde-btn\" data-s=\"sm\">Small</button><button type=\"button\" class=\"kde-btn\" data-s=\"md\">Normal</button><button type=\"button\" class=\"kde-btn\" data-s=\"lg\">Large</button></div>") + "<div class=\"kde-row\" style=\"justify-content:flex-end\"><button type=\"button\" class=\"kde-btn kde-cancel\">Cancel</button><button type=\"button\" class=\"kde-btn kde-go\">") + ("Save" if (start and (start.d != undefined)) else "Put it in the text")) + "</button></div></div>"
    document.body.appendChild(back)
    q = lambda sel: back.querySelector(sel)
    surf = q(".kde-surface")
    widthOf = lambda: Math.round(((BASE()[ink] or 6) * SIZES.find(lambda z: z[0] == sz)[2]) * 10) / 10
    ser = lambda: window.kdEmojiSer(strokes.concat([cur] if (cur and (not cur.erasing)) else [])) if window.kdEmojiSer else ""
    @arrow
    def _cb51he_2():
        surf.innerHTML = window.kdEmojiSvg(ser()) if window.kdEmojiSvg else ""
    draw = _cb51he_2
    inks = q(".kde-inks")
    @arrow
    def _cb51he_3(k):
        b = document.createElement("button")
        b.type = "button"
        b.className = "kde-btn"
        b.textContent = k[1]
        b.title = k[1]
        @arrow
        def _cb51he_4():
            ink = k[0]
            erase = False
            sync()
        b.addEventListener("click", _cb51he_4)
        b.dataset.k = k[0]
        inks.appendChild(b)
    INKS().forEach(_cb51he_3)
    cols = q(".kde-cols")
    @arrow
    def _cb51he_5(c):
        b = document.createElement("button")
        b.type = "button"
        b.className = "kde-sw"
        b.style.background = ((((("linear-gradient(180deg," + c[3]) + ",") + c[1]) + " 60%,") + c[2]) + ")"
        b.title = c[0].charAt(0).toUpperCase() + c[0].slice(1)
        @arrow
        def _cb51he_6():
            col = c[0]
            erase = False
            sync()
        b.addEventListener("click", _cb51he_6)
        b.dataset.c = c[0]
        cols.appendChild(b)
    COLORS().forEach(_cb51he_5)
    @arrow
    def _cb51he_7(z):
        b = document.createElement("button")
        b.type = "button"
        b.className = "kde-btn"
        b.textContent = z[1]
        b.dataset.z = z[0]
        @arrow
        def _cb51he_8():
            sz = z[0]
            sync()
        b.addEventListener("click", _cb51he_8)
        q(".kde-sizes").appendChild(b)
    SIZES.forEach(_cb51he_7)
    packSel = q(".kde-pack")
    if packSel:
        @arrow
        def _cb51he_9():
            if packSel.value:
                ink = packSel.value
                erase = False
                sync()
        packSel.addEventListener("change", _cb51he_9)
    def sync():
        inks.querySelectorAll("button").forEach(lambda b: b.classList.toggle("on", (b.dataset.k == ink) and (not erase)))
        cols.querySelectorAll("button").forEach(lambda b: b.classList.toggle("on", (b.dataset.c == col) and (not erase)))
        q(".kde-sizes").querySelectorAll("button").forEach(lambda b: b.classList.toggle("on", b.dataset.z == sz))
        if packSel and (not inks.querySelector(("[data-k=\"" + ink) + "\"]")):
            packSel.value = ink
        elif packSel:
            packSel.value = ""
        q(".kde-erase").classList.toggle("on", erase)
        back.querySelectorAll("[data-s]").forEach(lambda b: b.classList.toggle("on", b.dataset.s == size))
    @arrow
    def _cb51he_10(e):
        r = surf.getBoundingClientRect()
        return [Math.max(0, Math.min(100, Math.round(((e.clientX - r.left) / r.width) * 1000) / 10)), Math.max(0, Math.min(100, Math.round(((e.clientY - r.top) / r.height) * 1000) / 10))]
    pos = _cb51he_10
    @arrow
    def _cb51he_11(p):
        cfor let i = strokes.length - 1; i >= 0; i -= 1:
            if strokes[i].pts.some(lambda pt: Math.hypot(pt[0] - p[0], pt[1] - p[1]) < (5 + (strokes[i].w / 2))):
                return i
        return -1
    hit = _cb51he_11
    pathOf = lambda pts: AIK().pathOf(pts) if AIK() else ("M" + pts.map(lambda p: (p[0] + " ") + p[1]).join("L"))
    @arrow
    def _cb51he_12(e):
        e.preventDefault()
        try:
            surf.setPointerCapture(e.pointerId)
        except Exception as x:
            pass
        p = pos(e)
        if erase:
            const i = hit(p)
            if i >= 0:
                strokes.splice(i, 1)
                draw()
            cur = {"erasing": True}
            return
        cur = {"t": ink, "c": col, "w": widthOf(), "pts": [p], "d": pathOf([p])}
        draw()
    surf.addEventListener("pointerdown", _cb51he_12)
    @arrow
    def _cb51he_13(e):
        if not cur:
            return
        p = pos(e)
        if cur.erasing:
            const i = hit(p)
            if i >= 0:
                strokes.splice(i, 1)
                draw()
            return
        l = cur.pts[cur.pts.length - 1]
        if Math.hypot(l[0] - p[0], l[1] - p[1]) > 1.2:
            cur.pts.push(p)
            cur.d = pathOf(cur.pts)
            draw()
    surf.addEventListener("pointermove", _cb51he_13)
    @arrow
    def _cb51he_14():
        if (cur and (not cur.erasing)) and cur.pts.length:
            strokes.push(cur)
        cur = None
        draw()
    end = _cb51he_14
    surf.addEventListener("pointerup", end)
    surf.addEventListener("pointercancel", end)
    @arrow
    def _cb51he_15():
        erase = not erase
        sync()
    q(".kde-erase").addEventListener("click", _cb51he_15)
    @arrow
    def _cb51he_16():
        strokes.pop()
        draw()
    q(".kde-undo").addEventListener("click", _cb51he_16)
    @arrow
    def _cb51he_17():
        strokes = []
        draw()
    q(".kde-clear").addEventListener("click", _cb51he_17)
    @arrow
    def _cb51he_19(b):
        @arrow
        def _cb51he_20():
            size = b.dataset.s
            sync()
        return b.addEventListener("click", _cb51he_20)
    back.querySelectorAll("[data-s]").forEach(_cb51he_19)
    @arrow
    def _cb51he_21():
        back.remove()
        document.removeEventListener("keydown", onKey, True)
    close = _cb51he_21
    @arrow
    def _cb51he_22(e):
        if e.key == "Escape":
            e.stopPropagation()
            close()
    onKey = _cb51he_22
    document.addEventListener("keydown", onKey, True)
    q(".kde-head button").addEventListener("click", close)
    q(".kde-cancel").addEventListener("click", close)
    @arrow
    def _cb51he_23():
        d = ser()
        close()
        if d and cb:
            cb(d, size)
    q(".kde-go").addEventListener("click", _cb51he_23)
    draw()
    sync()
def save():
    try:
        if (typeof(autoSaveCanvasContent)) == "function":
            autoSaveCanvasContent()
    except Exception as e:
        pass
# draw a new emoji and put it in the text at the caret
def insert():
    canvas = document.getElementById("wysiwyg-canvas")
    saved = None
    try:
        const s = window.getSelection()
        if (s.rangeCount and canvas) and canvas.contains(s.anchorNode):
            saved = s.getRangeAt(0).cloneRange()
    except Exception as e:
        pass
    @arrow
    def _cb51he_24(d, size):
        node = window.kdEmojiChip(d, size)
        try:
            if canvas:
                canvas.focus()
        except Exception as e:
            pass
        if saved:
            try:
                const s = window.getSelection()
                s.removeAllRanges()
                s.addRange(saved)
            except Exception as e:
                pass
        ok = False
        try:
            ok = ((typeof(fmtInsertNodeAtCaret)) == "function") and fmtInsertNodeAtCaret(node)
        except Exception as e:
            pass
        if (not ok) and canvas:
            const line = document.createElement("div")
            line.appendChild(node)
            canvas.appendChild(line)
        save()
    open({"size": "md"}, _cb51he_24)
# double-click an emoji in the page to draw on it again
@arrow
def _cb51he_25(e):
    el = (e.target and e.target.closest) and e.target.closest(".kd-emoji")
    canvas = document.getElementById("wysiwyg-canvas")
    if ((not el) or (not canvas)) or (not canvas.contains(el)):
        return
    e.preventDefault()
    @arrow
    def _cb51he_26(d, size):
        fresh = window.kdEmojiChip(d, size)
        el.className = fresh.className
        el.setAttribute("data-emoji", d)
        el.setAttribute("data-emoji-size", size)
        el.innerHTML = fresh.innerHTML
        save()
    open({"d": el.getAttribute("data-emoji") or "", "size": el.getAttribute("data-emoji-size") or "md"}, _cb51he_26)
document.addEventListener("dblclick", _cb51he_25)
# Bitbook's Skills menu entry
@arrow
def _cb51he_28(item):
    @arrow
    def _cb51he_29():
        insert()
        try:
            closeSkillsMenu()
        except Exception as e:
            pass
    return item.addEventListener("click", _cb51he_29)
document.querySelectorAll("#skills-menu-popup [data-skill=\"emoji\"]").forEach(_cb51he_28)
# ---------- an emoji is one character of the text: arrow keys step over it, Shift+arrows select it, Backspace and Delete remove it ----------
isEmoji = lambda n: not (not (((n and (n.nodeType == 1)) and n.classList) and n.classList.contains("kd-emoji")))
blank = lambda n: (n.nodeType == 3) and (not n.nodeValue.replace(regex("[​﻿]", "g"), ""))
# the emoji touching the caret on one side (dir -1 is the left, 1 the right), or null when a letter or something else is there
def neighbor(node, off, dir):
    if node.nodeType == 3:
        const v = node.nodeValue
        if (v.slice(0, off) if (dir < 0) else v.slice(off)).replace(regex("[​﻿]", "g"), ""):
            return None
        let sib = node.previousSibling if (dir < 0) else node.nextSibling
        while sib and blank(sib):
            sib = sib.previousSibling if (dir < 0) else sib.nextSibling
        return sib if isEmoji(sib) else None
    kids = node.childNodes
    i = (off - 1) if (dir < 0) else off
    while ((i >= 0) and (i < kids.length)) and blank(kids[i]):
        i += dir
    return kids[i] if isEmoji(kids[i]) else None
@arrow
def _cb51he_30(e):
    if ((((not regex("^(ArrowLeft|ArrowRight|Backspace|Delete)$", "").test(e.key)) or e.metaKey) or e.ctrlKey) or e.altKey) or e.isComposing:
        return
    canvas = document.getElementById("wysiwyg-canvas")
    if (not canvas) or regex("kd-mode-(view|source)", "").test(document.body.className):
        return
    sel = window.getSelection()
    if ((not sel.rangeCount) or (not sel.focusNode)) or (not canvas.contains(sel.focusNode)):
        return
    if (e.key == "Backspace") or (e.key == "Delete"):
        if not sel.isCollapsed:
            return
        const em = neighbor(sel.focusNode, sel.focusOffset, (-1) if (e.key == "Backspace") else 1)
        if not em:
            return
        e.preventDefault()
        const parent = em.parentNode
        const idx = Array.prototype.indexOf.call(parent.childNodes, em)
        em.remove()
        sel.collapse(parent, idx)
        save()
        return
    if (not sel.isCollapsed) and (not e.shiftKey):
        return
    # (with something selected, the arrows just collapse it, as they always do)
    dir = (-1) if (e.key == "ArrowLeft") else 1
    const em = neighbor(sel.focusNode, sel.focusOffset, dir)
    if not em:
        return
    e.preventDefault()
    const parent = em.parentNode
    const idx = Array.prototype.indexOf.call(parent.childNodes, em)
    pos = idx if (dir < 0) else (idx + 1)
    if e.shiftKey:
        sel.extend(parent, pos)
    else:
        sel.collapse(parent, pos)
document.addEventListener("keydown", _cb51he_30, True)
# an emoji that was copied and pasted must stay one piece (the paste drops its "do not edit inside" mark)
def _cb51he_31():
    canvas = document.getElementById("wysiwyg-canvas")
    if not canvas:
        return
    fix = lambda: canvas.querySelectorAll(".kd-emoji:not([contenteditable=\"false\"])").forEach(lambda el: el.setAttribute("contenteditable", "false"))
    new MutationObserver(fix).observe(canvas, {"childList": True, "subtree": True})
    fix()
_cb51he_31()
css()
window.KdEmoji = {"open": open, "insert": insert}
