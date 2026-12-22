# radix: js wrap
# =====================================================================
# Writeout's Annotator! Like a pen tray on your desk: pick a pen and a
# color, then just select text and it is marked the moment you let go.
# Different from Bitbook's Annotate on purpose: its own pens (Marker,
# Underline, Strike, Ink Wash, Sticky Tab, Glow Pen, Lasso and Color Ink),
# notes you can pin to any mark, and a list of every mark in the document.
# =====================================================================
js("'use strict'")
ed = document.getElementById("wysiwyg-canvas")
if not ed:
    return
OS = window.OfficeShell or None
def _cbta04_1(m):
    try:
        if OS:
            OS.toast(m)
    except Exception as e:
        pass
toast = _cbta04_1
def _cbta04_2(s):
    def _cbta04_3(c):
        return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;", "'": "&#39;"}[c]
    return String("" if (s == None) else s).replace(regex("[&<>\"']", "g"), _cbta04_3)
esc = _cbta04_2
def _cbta04_4():
    try:
        if (typeof(autoSaveCanvasContent)) == "function":
            autoSaveCanvasContent()
    except Exception as e:
        pass
save = _cbta04_4
# strip / ul / st are Bitbook's own Annotate styles (.an-hl, .an-hl.an-s-ul, .an-hl.an-s-st, from annotate-hl.css);
# the rest are Writeout's own pens. Every pen uses Bitbook's highlight colors (.an-hl-red ... .an-hl-slate).
PENS = [["strip", "Highlight"], ["ul", "Gel Underline"], ["st", "Gel Strikethrough"], ["marker", "Marker"], ["glow", "Glow Pen"], ["lasso", "Lasso"], ["ink", "Color Ink"]]
COLORS = [["red", "#ef4444", "#dc2626"], ["orange", "#f97316", "#ea580c"], ["gold", "#ea9f08", "#ca8a04"], ["yellow", "#ead708", "#caa604"], ["lime", "#84cc16", "#65a30d"], ["green", "#10b981", "#059669"], ["turquoise", "#30e5cd", "#26b1a5"], ["teal", "#06b6d4", "#0891b2"], ["cyan", "#30d3e5", "#26a3b1"], ["blue", "#3b82f6", "#2563eb"], ["purple", "#a855f7", "#9333ea"], ["pink", "#ec4899", "#db2777"], ["slate", "#b4b4b4", "#6f6f6f"]]
BITBOOK = {"strip": "", "ul": " an-s-ul", "st": " an-s-st", "ink": " an-s-ink", "marker": " an-s-mk", "glow": " an-s-gl", "lasso": " an-s-ls"}
def classFor(pen, color):
    return (("an-hl an-hl-" + color) + BITBOOK[pen]) if (pen in BITBOOK) else ((("wa-hl wa-" + pen) + " an-hl-") + color)
MARKS = "mark.wa-hl, mark.an-hl"
def _cbta04_5():
    try:
        return JSON.parse(localStorage.getItem("writeout_annotator") or "{}") or {}
    except Exception as e:
        return {}
state = Object.assign({"pen": "strip", "color": "yellow"}, _cbta04_5())
def _cbta04_6():
    try:
        localStorage.setItem("writeout_annotator", JSON.stringify({"pen": state.pen, "color": state.color}))
    except Exception as e:
        pass
keep = _cbta04_6
on = False
eraser = False
# ---------- The pens ----------
css = document.createElement("style")
def _cbta04_7(c):
    return (((((((".wa-dot.wa-c-" + c[0]) + ",.wa-item.wa-c-") + c[0]) + "{--hl-c:") + c[1]) + ";--hl-edge:") + c[2]) + "}"
css.textContent = (COLORS.map(_cbta04_7).join("\n") + "\n") + ["mark.wa-hl{color:inherit;background:none;padding:0;-webkit-box-decoration-break:clone;box-decoration-break:clone}", "mark.wa-marker{background:linear-gradient(180deg,color-mix(in srgb,var(--hl-c) 38%,transparent) 0%,color-mix(in srgb,var(--hl-c) 62%,transparent) 100%);border-radius:.25em .45em .3em .5em;padding:0 .12em;margin:0 -.12em}", "mark.wa-glow{text-shadow:0 0 .25em var(--hl-c),0 0 .6em color-mix(in srgb,var(--hl-c) 70%,transparent)}", "mark.wa-lasso{border:2px dashed var(--hl-edge);border-radius:999px;padding:0 .35em;margin:0 -.35em}", "mark.wa-ink{color:var(--hl-edge);font-weight:700}", "mark.wa-hl[data-note],mark.an-hl[data-note]{cursor:help}", "mark.wa-hl[data-note]::after,mark.an-hl[data-note]::after{content:\"✎\";font-size:.6em;vertical-align:super;margin-left:.1em;color:var(--hl-edge);font-weight:800}", ".wa-tray{position:fixed;left:50%;top:calc(var(--wa-top,150px));transform:translateX(-50%);z-index:900;display:flex;flex-wrap:wrap;align-items:center;gap:8px;max-width:calc(100vw - 32px);padding:8px 12px;border-radius:16px;background:linear-gradient(180deg,rgba(255,255,255,.96),rgba(241,245,249,.94));border:1px solid rgba(148,163,184,.55);box-shadow:0 12px 30px rgba(15,23,42,.22);font:12px system-ui,-apple-system,\"Segoe UI\",sans-serif;color:#0f172a}", ".wa-tray[hidden]{display:none}", ".wa-title{font-weight:800;color:#0369a1;margin-right:4px}", ".wa-pens,.wa-colors{display:flex;gap:4px;flex-wrap:wrap}", ".wa-pen{font:inherit;font-size:13px;min-width:34px;height:30px;padding:0 8px;border-radius:9px;border:1px solid rgba(148,163,184,.6);background:#fff;cursor:pointer}", ".wa-pen[aria-pressed=\"true\"]{border-color:#0284c7;box-shadow:0 0 0 2px rgba(2,132,199,.35)}", ".wa-dot{width:22px;height:22px;border-radius:50%;border:2px solid #fff;background:var(--hl-c);box-shadow:0 0 0 1px rgba(15,23,42,.25);cursor:pointer;padding:0}", ".wa-dot[aria-pressed=\"true\"]{box-shadow:0 0 0 2px var(--hl-edge)}", ".wa-sep{width:1px;height:24px;background:rgba(148,163,184,.6)}", ".wa-act{font:inherit;font-weight:700;height:30px;padding:0 10px;border-radius:999px;border:1px solid rgba(148,163,184,.6);background:#fff;cursor:pointer}", ".wa-act[aria-pressed=\"true\"]{background:#fee2e2;border-color:#ef4444;color:#b91c1c}", ".wa-act.wa-done{background:linear-gradient(180deg,#38bdf8,#0369a1);color:#fff;border-color:transparent}", ".wa-list{display:flex;flex-direction:column;gap:6px;max-height:50vh;overflow:auto}", ".wa-item{display:flex;gap:8px;align-items:flex-start;padding:7px 9px;border:1px solid rgba(148,163,184,.4);border-radius:8px;cursor:pointer;text-align:left;background:#fff;font:inherit}", ".wa-item:hover{border-color:#0284c7}", ".wa-swatch{flex:none;width:12px;height:12px;border-radius:3px;margin-top:3px;background:var(--hl-c)}", ".wa-flash{animation:waFlash 1s ease}", "@keyframes waFlash{0%{outline:3px solid #0284c7}100%{outline:3px solid transparent}}"].join("\n")
document.head.appendChild(css)
# ---------- The tray ----------
tray = document.createElement("div")
tray.className = "wa-tray"
tray.hidden = True
tray.setAttribute("role", "toolbar")
tray.setAttribute("aria-label", "Annotator")
def _cbta04_8(p):
    return ((((("<button type=\"button\" class=\"wa-pen\" data-pen=\"" + p[0]) + "\" title=\"") + p[1]) + "\"><mark class=\"") + classFor(p[0], state.color)) + "\">Ab</mark></button>"
def _cbta04_9(c):
    return (((((("<button type=\"button\" class=\"wa-dot wa-c-" + c[0]) + "\" data-color=\"") + c[0]) + "\" title=\"") + c[0][0].toUpperCase()) + c[0].slice(1)) + "\"></button>"
tray.innerHTML = ((("<span class=\"wa-title\">✍ Annotator</span><div class=\"wa-pens\">" + PENS.map(_cbta04_8).join("")) + "</div><span class=\"wa-sep\"></span><div class=\"wa-colors\">") + COLORS.map(_cbta04_9).join("")) + "</div><span class=\"wa-sep\"></span><button type=\"button\" class=\"wa-act\" data-act=\"erase\" title=\"Eraser: select marked text (or click a mark) to remove it\">Eraser</button><button type=\"button\" class=\"wa-act\" data-act=\"note\" title=\"Pin a note to the mark under the caret\">✎ Note</button><button type=\"button\" class=\"wa-act\" data-act=\"list\" title=\"Every mark in this document\">☰ List</button><button type=\"button\" class=\"wa-act wa-done\" data-act=\"done\">Done</button>"
document.body.appendChild(tray)
# keep the selection when the tray is clicked
def _cbta04_10(e):
    if e.target.closest("button"):
        e.preventDefault()
tray.addEventListener("mousedown", _cbta04_10)
def paintTray():
    def _cbta04_11(b):
        b.setAttribute("aria-pressed", String((not eraser) and (b.getAttribute("data-pen") == state.pen)))
        m = b.querySelector("mark")
        m.className = classFor(b.getAttribute("data-pen"), state.color)
    tray.querySelectorAll("[data-pen]").forEach(_cbta04_11)
    def _cbta04_12(b):
        b.setAttribute("aria-pressed", String(b.getAttribute("data-color") == state.color))
    tray.querySelectorAll("[data-color]").forEach(_cbta04_12)
    tray.querySelector("[data-act=\"erase\"]").setAttribute("aria-pressed", String(eraser))
def placeTray():
    page = document.querySelector(".canvas-scrollbox") or ed
    r = page.getBoundingClientRect()
    tray.style.setProperty("--wa-top", Math.max(8, r.top + 8) + "px")
# ---------- Marking ----------
def _cbta04_13(n):
    el = n if (n.nodeType == 1) else n.parentNode
    return (((not el) or (not el.closest)) or (not (not el.closest(".wo-toc, .wo-footnotes, .wo-fn-ref, .wo-merge, [contenteditable=\"false\"]:not(#wysiwyg-canvas)")))) or (not ed.contains(el))
banned = _cbta04_13
def textNodesIn(range):
    out = []
    root = range.commonAncestorContainer if (range.commonAncestorContainer.nodeType == 1) else range.commonAncestorContainer.parentNode
    def _cbta04_14(n):
        return NodeFilter.FILTER_ACCEPT if ((range.intersectsNode(n) and n.nodeValue.trim()) and (not banned(n))) else NodeFilter.FILTER_REJECT
    w = document.createTreeWalker(root, NodeFilter.SHOW_TEXT, {"acceptNode": _cbta04_14})
    let n
    js(r"""while ((n = w.nextNode())) out.push(n);""")
    return out
def markRange(range):
    if range.collapsed:
        return 0
    nodes = textNodesIn(range)
    count = 0
    def _cbta04_15(n):
        node = n
        start = 0
        end = n.nodeValue.length
        if n == range.startContainer:
            start = range.startOffset
        if n == range.endContainer:
            end = range.endOffset
        if end <= start:
            return
        if end < node.nodeValue.length:
            node.splitText(end)
        if start > 0:
            node = node.splitText(start)
        old = node.parentNode.closest and node.parentNode.closest(MARKS)
        if old and (old.textContent == node.nodeValue):
            old.className = classFor(state.pen, state.color)
            count += 1
            return
        # (re-pen a whole mark)
        m = document.createElement("mark")
        m.className = classFor(state.pen, state.color)
        node.parentNode.insertBefore(m, node)
        m.appendChild(node)
        count += 1
    nodes.forEach(_cbta04_15)
    return count
def unwrap(m):
    p = m.parentNode
    while m.firstChild:
        p.insertBefore(m.firstChild, m)
    m.remove()
    p.normalize()
def eraseRange(range):
    n = 0
    def _cbta04_16(m):
        if range.intersectsNode(m):
            unwrap(m)
            n += 1
    [].slice.call(ed.querySelectorAll(MARKS)).forEach(_cbta04_16)
    return n
def applyToSelection():
    s = window.getSelection()
    if (((not s) or (not s.rangeCount)) or s.isCollapsed) or (not ed.contains(s.anchorNode)):
        return False
    r = s.getRangeAt(0)
    n = eraseRange(r) if eraser else markRange(r)
    if n:
        s.removeAllRanges()
        save()
    return n > 0
# with the tray open, letting go of a selection marks it right away (like a real highlighter)
def _cbta04_17(e):
    if (not on) or tray.contains(e.target):
        return
    def _cbta04_18():
        if applyToSelection():
            return
        if eraser:
            const m = e.target.closest and e.target.closest(MARKS)
            if m and ed.contains(m):
                unwrap(m)
                save()
    setTimeout(_cbta04_18, 0)
document.addEventListener("mouseup", _cbta04_17)
# keyboard selections: press M to mark (only while the tray is open and text is selected)
def _cbta04_19(e):
    if not on:
        return
    if e.key == "Escape":
        toggle(False)
        return
    s = window.getSelection()
    if ((((((e.key == "m") or (e.key == "M")) and (not e.metaKey)) and (not e.ctrlKey)) and s) and (not s.isCollapsed)) and ed.contains(s.anchorNode):
        e.preventDefault()
        applyToSelection()
document.addEventListener("keydown", _cbta04_19, True)
# ---------- Notes + the list ----------
def markAtCaret():
    s = window.getSelection()
    n = s.anchorNode if (s and s.rangeCount) else None
    el = n and (n if (n.nodeType == 1) else n.parentNode)
    return el.closest(MARKS) if (el and el.closest) else None
lastMark = None
def _cbta04_20(e):
    m = e.target.closest and e.target.closest(MARKS)
    if m:
        lastMark = m
ed.addEventListener("click", _cbta04_20)
def note():
    m = markAtCaret() or (lastMark if (lastMark and ed.contains(lastMark)) else None)
    if not m:
        toast("Click a mark first, then ✎ Note!")
        return
    box = document.createElement("div")
    box.innerHTML = ("<p class=\"os-dlg-text\" style=\"margin-top:0\">On: <b>" + esc(m.textContent.slice(0, 80))) + "</b></p><label class=\"os-field\"><span>Your note (empty removes it)</span><textarea class=\"os-dlg-input\" id=\"wa-note\" rows=\"3\" style=\"resize:vertical\"></textarea></label>"
    box.querySelector("#wa-note").value = m.getAttribute("data-note") or ""
    if not OS:
        return
    def _cbta04_21(b):
        return b.querySelector("#wa-note").value
    def _cbta04_22(v):
        if (v is null) or (v == undefined):
            return
        t = String(v).trim().slice(0, 1000)
        if t:
            m.setAttribute("data-note", t)
            m.title = t
        else:
            m.removeAttribute("data-note")
            m.removeAttribute("title")
        save()
        toast("Note pinned! Hover the mark to read it!" if t else "Note removed!")
    OS.dialog("Note", box, [{"label": "Cancel", "value": None}, {"label": "Save", "primary": True, "value": _cbta04_21}]).then(_cbta04_22)
def list():
    marks = [].slice.call(ed.querySelectorAll(MARKS))
    if not OS:
        return
    if not marks.length:
        OS.dialog("Marks", "<p class=\"os-dlg-text\">No marks yet! Pick a pen, then select some text!</p>")
        return
    # marks that touch (a selection over several lines) are listed as one
    groups = []
    def _cbta04_23(m):
        g = groups[groups.length - 1]
        if (((g and (g.cls == m.className)) and (g.last.nextSibling is null)) and g.last.parentNode.nextElementSibling) and g.last.parentNode.nextElementSibling.contains(m):
            g.text += " " + m.textContent
            g.last = m
            return
        groups.push({"first": m, "last": m, "cls": m.className, "text": m.textContent, "note": m.getAttribute("data-note") or ""})
    marks.forEach(_cbta04_23)
    box = document.createElement("div")
    def _cbta04_24(g, i):
        cl = (" " + g.cls) + " "
        penId = ((cl.match(regex(" wa-(marker|glow|lasso|ink) ", "")) or [])[1] or "marker") if regex(" wa-hl ", "").test(cl) else ("ul" if regex(" an-s-ul ", "").test(cl) else ("st" if regex(" an-s-st ", "").test(cl) else ("ink" if regex(" an-s-ink ", "").test(cl) else ("marker" if regex(" an-s-mk ", "").test(cl) else ("glow" if regex(" an-s-gl ", "").test(cl) else ("lasso" if regex(" an-s-ls ", "").test(cl) else "strip"))))))
        def _cbta04_25(p):
            return p[0] == penId
        def _cbta04_26(p):
            return p[0] == penId
        pen = (PENS.find(_cbta04_26) or ["", "Highlight"])[1]
        col = (cl.match(regex(" an-hl-([a-z]+) ", "")) or [])[1] or "yellow"
        return ((((((((("<button type=\"button\" class=\"wa-item wa-c-" + col) + "\" data-i=\"") + i) + "\"><span class=\"wa-swatch\"></span><span><b>") + esc(g.text.slice(0, 120))) + ("…" if (g.text.length > 120) else "")) + "</b><br><small>") + esc((pen + " · ") + col)) + ((" · ✎ " + esc(g.note.slice(0, 80))) if g.note else "")) + "</small></span></button>"
    box.innerHTML = ("<div class=\"wa-list\">" + groups.map(_cbta04_24).join("")) + "</div>"
    def _cbta04_27(e):
        it = e.target.closest and e.target.closest("[data-i]")
        if not it:
            return
        m = groups[+it.getAttribute("data-i")].first
        m.scrollIntoView({"block": "center", "behavior": "smooth"})
        m.classList.remove("wa-flash")
        js(r"""void m.offsetWidth;""")
        m.classList.add("wa-flash")
    box.addEventListener("click", _cbta04_27)
    def _cbta04_28():
        def _cbta04_29(g):
            return ("• " + g.text) + ((("  (" + g.note) + ")") if g.note else "")
        return groups.map(_cbta04_29).join("\n")
    summary = _cbta04_28
    def _cbta04_30():
        try:
            navigator.clipboard.writeText(summary())
            toast("Copied every mark as a list!")
        except Exception as e:
            toast("Could not copy!")
    def _cbta04_31(b):
        def _cbta04_32(x):
            return regex("Clear all marks|Sure", "").test(x.textContent)
        btn = [].find.call(document.querySelectorAll(".os-dlg-btn"), _cbta04_32)
        if btn and (btn.textContent != "Sure? Click again"):
            btn.textContent = "Sure? Click again"
            return
        [].slice.call(ed.querySelectorAll(MARKS)).forEach(unwrap)
        save()
        toast("Every mark is gone!")
        b.innerHTML = "<p class=\"os-dlg-text\">No marks left!</p>"
    OS.dialog(("Marks (" + groups.length) + ")", box, [{"label": "Copy as a list", "keep": True, "value": _cbta04_30}, {"label": "Clear all marks", "keep": True, "value": _cbta04_31}, {"label": "Close", "value": None, "primary": True}])
# ---------- Turning it on and off ----------
def toggle(force):
    on = (not on) if (force == undefined) else (not (not force))
    if not on:
        eraser = False
    tray.hidden = not on
    if on:
        placeTray()
        paintTray()
        toast("Pick a pen and a color, then select text to mark it (or press M)! Esc closes the tray!")
    document.body.classList.toggle("wa-on", on)
    try:
        if OS and OS.sync:
            OS.sync()
    except Exception as e:
        pass
def _cbta04_33():
    if on:
        placeTray()
window.addEventListener("resize", _cbta04_33)
def _cbta04_34(e):
    b = e.target.closest and e.target.closest("button")
    if not b:
        return
    if b.hasAttribute("data-pen"):
        state.pen = b.getAttribute("data-pen")
        eraser = False
        keep()
        paintTray()
        applyToSelection()
        return
    if b.hasAttribute("data-color"):
        state.color = b.getAttribute("data-color")
        eraser = False
        keep()
        paintTray()
        applyToSelection()
        return
    act = b.getAttribute("data-act")
    if act == "erase":
        eraser = not eraser
        paintTray()
        if eraser:
            applyToSelection()
    elif act == "note":
        note()
    elif act == "list":
        list()
    elif act == "done":
        toggle(False)
tray.addEventListener("click", _cbta04_34)
# marks made by the first Annotator (its own colors and pens) become the new ones
def migrate():
    n = 0
    def _cbta04_35(m):
        c = (m.className.match(regex("wa-c-([a-z]+)", "")) or [])[1]
        if not c:
            return
        p = (m.className.match(regex("wa-(marker|under|strike|wash|sticky|glow|lasso|ink)\\b", "")) or [])[1] or "strip"
        pen = {"under": "ul", "strike": "st", "wash": "strip", "sticky": "strip"}[p] or p
        m.className = classFor(pen, c)
        n += 1
    [].slice.call(ed.querySelectorAll("mark.wa-hl")).forEach(_cbta04_35)
    if n:
        save()
setTimeout(migrate, 500)
def _cbta04_36():
    if ed.querySelector("mark.wa-hl[class*=\"wa-c-\"]"):
        migrate()
ed.addEventListener("input", _cbta04_36)
def _cbta04_37():
    toggle()
def _cbta04_38():
    return on
def _cbta04_39(p):
    return p[0]
window.WriteoutAnnotator = {"toggle": _cbta04_37, "isOn": _cbta04_38, "list": list, "pens": PENS.map(_cbta04_39)}
