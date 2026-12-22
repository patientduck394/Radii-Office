# radix: js wrap
# =====================================================================
# Writeout Plus! What Word, Pages and LibreOffice Writer have that Writeout didn't:
# Headers & Footers   left / center / right text with page numbers (Page {page} of {pages}), shown on every page and printed
# Comments            a note pinned to selected text, with replies and a Resolve button, in a side pane
# Track Changes       typing shows as insertions, deleting as strike-throughs; accept or reject each change, or all of them
# Read Aloud          your document, spoken sentence by sentence (the sentence is highlighted as it goes)
# Format Painter      copy how some text looks and paint it onto other text
# Line Spacing        single, 1.5, double and more, plus space before and after paragraphs
# Drop Cap            a big first letter for a paragraph
# Watermark & Border  DRAFT / CONFIDENTIAL (or your own words) behind the text, and a page border
# Bookmarks           name a place, then link to it with a Cross-reference (text or page number)
# Citations           keep a list of sources, cite them (APA, MLA or Chicago) and build the bibliography
# Settings, comments and sources live inside the document itself (one hidden .wo-docmeta element), so saving,
# exporting and sharing keep them! Loaded after writeout-pro.js.
# =====================================================================
js("'use strict'")
ed = document.getElementById("wysiwyg-canvas")
if not ed:
    return
OS = window.OfficeShell or None
def _cbsq44_1(m):
    try:
        if OS:
            OS.toast(m)
    except Exception as e:
        pass
toast = _cbsq44_1
def _cbsq44_2(s):
    def _cbsq44_3(c):
        return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;", "'": "&#39;"}[c]
    return String("" if (s == None) else s).replace(regex("[&<>\"']", "g"), _cbsq44_3)
esc = _cbsq44_2
def _cbsq44_4():
    return Math.random().toString(36).slice(2, 9)
rid = _cbsq44_4
def _cbsq44_5():
    try:
        if (typeof(autoSaveCanvasContent)) == "function":
            autoSaveCanvasContent()
    except Exception as e:
        pass
save = _cbsq44_5
def _cbsq44_6(title, body, buttons, opts):
    return OS.dialog(title, body, buttons, opts) if OS else Promise.resolve(None)
dialog = _cbsq44_6
def _cbsq44_7(id):
    return document.getElementById(id)
$ = _cbsq44_7
def _cbsq44_8():
    try:
        return localStorage.getItem("writeout_author") or "You"
    except Exception as e:
        return "You"
AUTHOR = _cbsq44_8()
# ---------- the document's own settings (a hidden element at the end of the page) ----------
def _cbsq44_9():
    return {"hdr": {"l": "", "c": "", "r": ""}, "ftr": {"l": "", "c": "", "r": ""}, "diffFirst": False, "wm": "", "border": "", "borderColor": "#475569", "comments": [], "showComments": False, "sources": [], "citeStyle": "apa"}
DEFAULTS = _cbsq44_9
def metaEl(create):
    m = ed.querySelector(":scope > .wo-docmeta")
    if (not m) and create:
        m = document.createElement("div")
        m.className = "wo-docmeta"
        m.hidden = True
        m.setAttribute("contenteditable", "false")
        ed.appendChild(m)
    return m
def getS():
    m = metaEl(False)
    d = DEFAULTS()
    if not m:
        return d
    try:
        const s = JSON.parse(m.getAttribute("data-json") or "{}")
        return Object.assign(d, s, {"hdr": Object.assign(d.hdr, s.hdr or {}), "ftr": Object.assign(d.ftr, s.ftr or {})})
    except Exception as e:
        return d
def setS(s, quiet):
    metaEl(True).setAttribute("data-json", JSON.stringify(s))
    if not quiet:
        save()
    decorate()
# ---------- selection helpers ----------
def curRange():
    sel = window.getSelection()
    if (not sel) or (not sel.rangeCount):
        return None
    r = sel.getRangeAt(0)
    return r if ed.contains(r.commonAncestorContainer) else None
def restoreRange(r):
    if not r:
        return
    try:
        ed.focus()
        const sel = window.getSelection()
        sel.removeAllRanges()
        sel.addRange(r)
    except Exception as e:
        pass
BLOCK = regex("^(P|DIV|H[1-6]|LI|BLOCKQUOTE|PRE|TD|TH)$", "")
def blockOf(node):
    n = node.parentNode if (node and (node.nodeType == 3)) else node
    while n and (n != ed):
        if ((n.nodeType == 1) and BLOCK.test(n.tagName)) and n.parentNode:
            return n
        n = n.parentNode
    return None
def blocksIn(range):
    if not range:
        return []
    out = []
    first = blockOf(range.startContainer)
    last = blockOf(range.endContainer)
    if not first:
        return []
    if (first == last) or (not last):
        return [first]
    # every block between the first and the last (siblings at the same level, plus the ones inside them)
    def _cbsq44_10(b):
        return not b.closest(".wo-docmeta, .wo-toc, .wo-footnotes, .wo-bib")
    all = Array.from(ed.querySelectorAll("p, div, h1, h2, h3, h4, h5, h6, li, blockquote, pre")).filter(_cbsq44_10)
    on = False
    def _cbsq44_11(b):
        if b == first:
            on = True
        if on and (not b.querySelector("p, div, h1, h2, h3, h4, h5, h6, li, blockquote, pre")):
            out.push(b)
        if b == last:
            on = False
    all.forEach(_cbsq44_11)
    return out if out.length else [first]
# ---------- styles ----------
css = document.createElement("style")
css.textContent = [".wo-docmeta{display:none!important}", ".wo-hf{position:absolute;left:var(--wo-ms,60px);right:var(--wo-ms,60px);display:flex;gap:12px;font-size:11px;color:#475569;pointer-events:none;z-index:1;line-height:1.2}", ".wo-hf-h{top:calc(var(--wo-mt,60px) / 2 - 7px)}.wo-hf-f{bottom:calc(var(--wo-mb,60px) / 2 - 7px)}", ".wo-hf span{flex:1;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}.wo-hf .c{text-align:center}.wo-hf .r{text-align:right}", ".wo-wm{position:absolute;inset:0;display:flex;align-items:center;justify-content:center;pointer-events:none;z-index:0;overflow:hidden}", ".wo-wm b{font-size:min(14vw,120px);font-weight:900;letter-spacing:.06em;color:rgba(100,116,139,.17);transform:rotate(-32deg);white-space:nowrap;user-select:none}", ".wo-pborder{position:absolute;inset:14px;pointer-events:none;z-index:1}", ".wo-cmt{background:rgba(250,204,21,.38);border-bottom:2px solid rgba(202,138,4,.7);cursor:pointer}", ".wo-cmt.wo-cmt-done{background:rgba(148,163,184,.22);border-bottom-color:rgba(100,116,139,.5)}", ".wo-cmt.on{background:rgba(250,204,21,.7)}", "#wo-cmts{position:fixed;right:14px;top:128px;bottom:44px;width:290px;z-index:60;display:none;flex-direction:column;gap:8px;overflow:auto;padding:10px;border-radius:14px;background:linear-gradient(180deg,rgba(255,251,235,.97),rgba(254,243,199,.95));border:1px solid rgba(202,138,4,.5);box-shadow:0 12px 30px rgba(120,53,15,.25);font:13px/1.4 system-ui,sans-serif;color:#422006}", "body.wo-cmts-on #wo-cmts{display:flex}", "#wo-cmts h4{margin:0;display:flex;align-items:center;justify-content:space-between;font-size:14px;color:#78350f}", ".wo-c{background:#fff;border:1px solid rgba(202,138,4,.45);border-radius:10px;padding:8px 10px;box-shadow:0 2px 6px rgba(120,53,15,.12)}", ".wo-c.on{border-color:#d97706;box-shadow:0 0 0 2px rgba(217,119,6,.3)}.wo-c.done{opacity:.6}", ".wo-c-q{font-size:11px;color:#92400e;border-left:3px solid #fbbf24;padding-left:6px;margin-bottom:5px;font-style:italic;max-height:3.2em;overflow:hidden}", ".wo-c-who{font-weight:800;font-size:12px}.wo-c-when{font-size:10px;color:#a16207;margin-left:6px;font-weight:400}", ".wo-c-text{margin:3px 0;white-space:pre-wrap;word-break:break-word}", ".wo-c-rep{margin:5px 0 0 8px;padding-left:8px;border-left:2px solid #fde68a}", ".wo-c-act{display:flex;gap:6px;flex-wrap:wrap;margin-top:6px}", ".wo-c-act button,#wo-cmts h4 button{font:inherit;font-size:11px;font-weight:700;padding:2px 9px;border-radius:999px;border:1px solid rgba(180,83,9,.5);background:#fff;color:#92400e;cursor:pointer}", ".wo-c-act button.danger{color:#b91c1c;border-color:rgba(220,38,38,.45)}", ".wo-c textarea{width:100%;box-sizing:border-box;font:inherit;font-size:12px;border:1px solid #fcd34d;border-radius:8px;padding:5px;margin-top:5px;resize:vertical}", ".wo-c-empty{color:#a16207;text-align:center;margin:20px 6px}", "ins.wo-ins{color:#1d4ed8;text-decoration:underline;text-decoration-color:rgba(29,78,216,.6);background:rgba(59,130,246,.1)}", "del.wo-del{color:#b91c1c;text-decoration:line-through;background:rgba(239,68,68,.09)}", "body.wo-tc-simple del.wo-del{display:none}body.wo-tc-simple ins.wo-ins{color:inherit;text-decoration:none;background:none}", "body.wo-tc-off del.wo-del,body.wo-tc-off ins.wo-ins{all:unset}body.wo-tc-off del.wo-del{display:none}", "#wo-tc-bar{position:fixed;left:50%;bottom:56px;transform:translateX(-50%);z-index:60;display:none;align-items:center;gap:8px;padding:7px 14px;border-radius:999px;background:linear-gradient(180deg,#eff6ff,#dbeafe);border:1px solid rgba(37,99,235,.55);box-shadow:0 8px 22px rgba(30,64,175,.28);font:12px system-ui,sans-serif;color:#1e3a8a}", "body.wo-tc-on #wo-tc-bar{display:flex}#wo-tc-bar b{font-weight:800}", "#wo-tc-bar button,#wo-ra button{font:inherit;font-size:11px;font-weight:700;padding:3px 10px;border-radius:999px;border:1px solid rgba(37,99,235,.5);background:#fff;color:#1d4ed8;cursor:pointer}", "::highlight(wo-read){background-color:rgba(56,189,248,.45)}", "#wo-ra{position:fixed;left:50%;bottom:56px;transform:translateX(-50%);z-index:61;display:none;align-items:center;gap:9px;padding:7px 14px;border-radius:999px;background:linear-gradient(180deg,#f0f9ff,#bae6fd);border:1px solid rgba(2,132,199,.6);box-shadow:0 8px 22px rgba(3,105,161,.3);font:12px system-ui,sans-serif;color:#075985}", "body.wo-ra-on #wo-ra{display:flex}#wo-ra select,#wo-ra input{font:inherit;font-size:11px;border:1px solid rgba(2,132,199,.5);border-radius:8px;background:#fff;color:#075985;max-width:130px}#wo-ra button{border-color:rgba(2,132,199,.55);color:#0369a1}", ".wo-dropcap{float:left;font-size:3.4em;line-height:.82;font-weight:800;padding:.04em .1em 0 0;color:#0369a1}", ".wo-bm{background:rgba(34,197,94,.14);border-bottom:2px dotted rgba(21,128,61,.7)}", "a.wo-xref{color:#0369a1;text-decoration:underline dotted;cursor:pointer}", ".wo-flash-x{animation:woFlashX 1.2s ease}@keyframes woFlashX{0%{background:rgba(250,204,21,.8)}100%{background:transparent}}", ".wo-cite{color:#0f172a;cursor:default}", ".wo-bib{margin:18px 0;padding-top:8px;border-top:2px solid rgba(15,23,42,.18)}", ".wo-bib-head{font-weight:800;font-size:1.15em;margin-bottom:6px}", ".wo-bib ol{list-style:none;margin:0;padding:0}.wo-bib li{margin:5px 0 5px 2em;text-indent:-2em;line-height:1.5}", ".wo-pdlg label{display:block;font-size:12px;font-weight:700;margin:8px 0 3px;color:#334155}", ".wo-pdlg input[type=text],.wo-pdlg select,.wo-pdlg textarea{width:100%;box-sizing:border-box;font:inherit;font-size:13px;padding:6px 8px;border-radius:8px;border:1px solid rgba(2,132,199,.45)}", ".wo-pdlg .row{display:flex;gap:8px}.wo-pdlg .row>*{flex:1}.wo-pdlg .chk{display:flex;gap:6px;align-items:center;font-weight:600;margin-top:8px}", ".wo-pdlg .src{display:flex;align-items:center;gap:8px;padding:6px 9px;border:1px solid rgba(148,163,184,.45);border-radius:8px;margin:4px 0;font-size:12px}.wo-pdlg .src span{flex:1;min-width:0;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}", ".wo-pdlg .mini{font:inherit;font-size:11px;font-weight:700;padding:3px 9px;border-radius:999px;border:1px solid rgba(2,132,199,.45);background:#fff;color:#0369a1;cursor:pointer}", ".wo-pdlg .tok{font-size:11px;color:#64748b;margin-top:6px}", "@media print{#wo-cmts,#wo-tc-bar,#wo-ra{display:none!important}.wo-cmt{background:none;border:0}}"].join("\n")
document.head.appendChild(css)
# ==================================================================
# HEADERS & FOOTERS, WATERMARK, PAGE BORDER (drawn on every page sheet)
# ==================================================================
def docTitle():
    t = $("doc-title") or document.querySelector(".os-title, #title-input, .wo-title")
    v = t and (t.value or t.textContent)
    return ((v and v.trim()) or document.title.replace(regex("\\s*[-–|].*$", ""), "")) or "Document"
def fill(text, page, pages):
    return String(text or "").replace(regex("\\{page\\}", "gi"), page).replace(regex("\\{pages\\}", "gi"), pages).replace(regex("\\{title\\}", "gi"), docTitle()).replace(regex("\\{date\\}", "gi"), new Date().toLocaleDateString())
decorating = False
def decorate():
    if decorating:
        return
    sheets = $("wo-sheets")
    if not sheets:
        return
    decorating = True
    try:
        const S = getS()
        const list = Array.from(sheets.querySelectorAll(".wo-sheet"))
        const n = list.length or 1
        def _cbsq44_12(o):
            return not (not ((o.l or o.c) or o.r))
        const has = _cbsq44_12
        def _cbsq44_13(sh, i):
            def _cbsq44_14(x):
                x.remove()
            sh.querySelectorAll(".wo-hf, .wo-wm, .wo-pborder").forEach(_cbsq44_14)
            skip = S.diffFirst and (i == 0)
            def _cbsq44_15(k):
                o = S[k[0]]
                if (not has(o)) or skip:
                    return
                d = document.createElement("div")
                d.className = "wo-hf " + k[1]
                def _cbsq44_16(s):
                    return ((("<span class=\"" + s) + "\">") + esc(fill(o[s], i + 1, n))) + "</span>"
                d.innerHTML = ["l", "c", "r"].map(_cbsq44_16).join("")
                sh.appendChild(d)
            [["hdr", "wo-hf-h"], ["ftr", "wo-hf-f"]].forEach(_cbsq44_15)
            if S.wm:
                const w = document.createElement("div")
                w.className = "wo-wm"
                w.innerHTML = ("<b>" + esc(S.wm)) + "</b>"
                sh.insertBefore(w, sh.firstChild)
            if S.border:
                const b = document.createElement("div")
                b.className = "wo-pborder"
                const c = S.borderColor or "#475569"
                b.style.border = ("4px double " + c) if (S.border == "double") else (("3px solid " + c) if (S.border == "thick") else ("1.5px solid " + c))
                if S.border == "shadow":
                    b.style.boxShadow = "3px 3px 0 " + c
                sh.appendChild(b)
        list.forEach(_cbsq44_13)
        printStyle(S)
    finally:
        decorating = False
# printing: the browser's own page boxes carry the header, footer and watermark
def cssStr(text):
    parts = String(text or "").split(regex("(\\{page\\}|\\{pages\\})", "i")).filter(Boolean)
    def _cbsq44_17(p):
        if regex("^\\{page\\}$", "i").test(p):
            return "counter(page)"
        if regex("^\\{pages\\}$", "i").test(p):
            return "counter(pages)"
        return ("\"" + fill(p, "", "").replace(regex("\\\\", "g"), "\\\\").replace(regex("\"", "g"), "\\\"").replace(regex("\\n", "g"), " ")) + "\""
    return parts.map(_cbsq44_17).join(" ") or "\"\""
def printStyle(S):
    st = $("wo-print-hf")
    if not st:
        st = document.createElement("style")
        st.id = "wo-print-hf"
        document.head.appendChild(st)
    def _cbsq44_18(name, text):
        return (((("@" + name) + " { content: ") + cssStr(text)) + "; font: 9pt system-ui, sans-serif; color: #475569; }") if text else ""
    box = _cbsq44_18
    r = (((((("@media print { @page { " + box("top-left", S.hdr.l)) + box("top-center", S.hdr.c)) + box("top-right", S.hdr.r)) + box("bottom-left", S.ftr.l)) + box("bottom-center", S.ftr.c)) + box("bottom-right", S.ftr.r)) + " }"
    if S.wm:
        r += (" #wysiwyg-canvas::before { content: " + JSON.stringify(S.wm)) + "; position: fixed; top: 42%; left: 8%; right: 8%; text-align: center; font-size: 110px; font-weight: 900; color: rgba(100,116,139,.16); transform: rotate(-32deg); z-index: 0; pointer-events: none; }"
    st.textContent = r + " }"
async def headerFooterDialog():
    S = getS()
    box = document.createElement("div")
    box.className = "wo-pdlg"
    def _cbsq44_19(id, label, v):
        return ((((("<div><label>" + label) + "</label><input type=\"text\" id=\"") + id) + "\" value=\"") + esc(v)) + "\" spellcheck=\"false\"></div>"
    field = _cbsq44_19
    box.innerHTML = ((((((((((((("<p class=\"os-dlg-text\" style=\"margin:0\">Type text for the top and bottom of every page. Use <b>{page}</b>, <b>{pages}</b>, <b>{title}</b> and <b>{date}</b>!</p>" + "<label>Header</label><div class=\"row\">") + field("hf-hl", "Left", S.hdr.l)) + field("hf-hc", "Center", S.hdr.c)) + field("hf-hr", "Right", S.hdr.r)) + "</div>") + "<label>Footer</label><div class=\"row\">") + field("hf-fl", "Left", S.ftr.l)) + field("hf-fc", "Center", S.ftr.c)) + field("hf-fr", "Right", S.ftr.r)) + "</div>") + "<label class=\"chk\"><input type=\"checkbox\" id=\"hf-first\"") + (" checked" if S.diffFirst else "")) + "> Different first page (no header or footer on page 1)</label>") + "<div class=\"tok\"><button type=\"button\" class=\"mini\" data-fill=\"footer\">Footer: Page {page} of {pages}</button> <button type=\"button\" class=\"mini\" data-fill=\"clear\">Clear all</button></div>"
    def _cbsq44_20(e):
        b = e.target.closest and e.target.closest("[data-fill]")
        if not b:
            return
        if b.dataset.fill == "footer":
            box.querySelector("#hf-fc").value = "Page {page} of {pages}"
        else:
            def _cbsq44_21(i):
                i.value = ""
            box.querySelectorAll("input[type=text]").forEach(_cbsq44_21)
    box.addEventListener("click", _cbsq44_20)
    def _cbsq44_22(b):
        def _cbsq44_23(k):
            return b.querySelector("#hf-h" + k).value
        def _cbsq44_24(k):
            return b.querySelector("#hf-f" + k).value
        return {"h": ["l", "c", "r"].map(_cbsq44_23), "f": ["l", "c", "r"].map(_cbsq44_24), "first": b.querySelector("#hf-first").checked}
    r = await dialog("Header & Footer", box, [{"label": "Cancel", "value": None}, {"label": "OK", "value": _cbsq44_22, "primary": True}])
    if not r:
        return
    s = getS()
    s.hdr = {"l": r.h[0], "c": r.h[1], "r": r.h[2]}
    s.ftr = {"l": r.f[0], "c": r.f[1], "r": r.f[2]}
    s.diffFirst = r.first
    setS(s)
    toast("Header & footer set!" if r.h.concat(r.f).some(Boolean) else "Header & footer cleared!")
def watermarkMenu():
    S = getS()
    def _cbsq44_25(t):
        s = getS()
        s.wm = t
        setS(s)
        toast("Watermark set!" if t else "Watermark removed!")
    set = _cbsq44_25
    def _cbsq44_26():
        set("DRAFT")
    def _cbsq44_27():
        set("CONFIDENTIAL")
    def _cbsq44_28():
        set("SAMPLE")
    def _cbsq44_29():
        set("DO NOT COPY")
    def _cbsq44_30():
        if OS:
            def _cbsq44_31(t):
                if (t is not null) and (t != undefined):
                    set(String(t).trim().slice(0, 30))
            OS.prompt("Watermark", "Text behind every page", S.wm or "").then(_cbsq44_31)
    def _cbsq44_32():
        set("")
    return [{"label": "DRAFT", "icon": "pen", "checked": S.wm == "DRAFT", "run": _cbsq44_26}, {"label": "CONFIDENTIAL", "icon": "lock", "checked": S.wm == "CONFIDENTIAL", "run": _cbsq44_27}, {"label": "SAMPLE", "icon": "tag", "checked": S.wm == "SAMPLE", "run": _cbsq44_28}, {"label": "DO NOT COPY", "icon": "x", "checked": S.wm == "DO NOT COPY", "run": _cbsq44_29}, {"label": "Custom text…", "icon": "font", "run": _cbsq44_30}, {"sep": True}, {"label": "Remove Watermark", "icon": "trash", "run": _cbsq44_32}]
def borderMenu():
    S = getS()
    def _cbsq44_33(b):
        s = getS()
        s.border = b
        setS(s)
        toast("Page border set!" if b else "Page border removed!")
    set = _cbsq44_33
    colors = [["#475569", "Slate"], ["#0369a1", "Sky"], ["#b45309", "Amber"], ["#15803d", "Green"], ["#be123c", "Rose"]]
    def _cbsq44_34():
        set("")
    def _cbsq44_35():
        set("box")
    def _cbsq44_36():
        set("thick")
    def _cbsq44_37():
        set("double")
    def _cbsq44_38():
        set("shadow")
    def _cbsq44_39(c):
        def _cbsq44_40():
            s = getS()
            s.borderColor = c[0]
            if not s.border:
                s.border = "box"
            setS(s)
        return {"label": c[1], "checked": S.borderColor == c[0], "run": _cbsq44_40}
    return [{"label": "None", "checked": not S.border, "run": _cbsq44_34}, {"label": "Box", "checked": S.border == "box", "run": _cbsq44_35}, {"label": "Thick Box", "checked": S.border == "thick", "run": _cbsq44_36}, {"label": "Double Line", "checked": S.border == "double", "run": _cbsq44_37}, {"label": "Shadow Box", "checked": S.border == "shadow", "run": _cbsq44_38}, {"sep": True}, {"header": "Color"}].concat(colors.map(_cbsq44_39))
# ==================================================================
# COMMENTS
# ==================================================================
activeCmt = None
def ago(ts):
    s = Math.max(1, Math.round((Date.now() - ts) / 1000))
    if s < 60:
        return "just now"
    if s < 3600:
        return Math.round(s / 60) + " min ago"
    if s < 86400:
        return Math.round(s / 3600) + " h ago"
    return new Date(ts).toLocaleDateString()
def anchorText(id):
    a = ed.querySelector((".wo-cmt[data-cid=\"" + id) + "\"]")
    return a.textContent if a else ""
def renderComments():
    pane = $("wo-cmts")
    S = getS()
    if not pane:
        pane = document.createElement("div")
        pane.id = "wo-cmts"
        document.body.appendChild(pane)
        def _cbsq44_41(e):
            b = e.target.closest and e.target.closest("[data-a]")
            card = e.target.closest and e.target.closest(".wo-c")
            if card and (not b):
                focusComment(card.dataset.id)
                return
            if (not b) or (not card):
                if b and (b.dataset.a == "close"):
                    showComments(False)
                return
            def _cbsq44_42(x):
                return x.id == card.dataset.id
            s = getS()
            c = s.comments.find(_cbsq44_42)
            if not c:
                return
            if b.dataset.a == "resolve":
                c.resolved = not c.resolved
                const a = ed.querySelector((".wo-cmt[data-cid=\"" + c.id) + "\"]")
                if a:
                    a.classList.toggle("wo-cmt-done", c.resolved)
                setS(s)
            elif b.dataset.a == "delete":
                removeComment(c.id)
            elif b.dataset.a == "reply":
                const t = card.querySelector("textarea")
                const v = t and t.value.trim()
                if v:
                    c.replies = (c.replies or []).concat([{"who": AUTHOR, "ts": Date.now(), "text": v}])
                    setS(s)
                elif t:
                    t.focus()
        pane.addEventListener("click", _cbsq44_41)
    live = S.comments
    def _cbsq44_43(c):
        return not c.resolved
    def _cbsq44_44(c):
        q = anchorText(c.id)
        def _cbsq44_45(r):
            return ((((("<div class=\"wo-c-rep\"><span class=\"wo-c-who\">" + esc(r.who)) + "</span><span class=\"wo-c-when\">") + ago(r.ts)) + "</span><div class=\"wo-c-text\">") + esc(r.text)) + "</div></div>"
        return ((((((((((((((((("<div class=\"wo-c" + (" done" if c.resolved else "")) + (" on" if (activeCmt == c.id) else "")) + "\" data-id=\"") + c.id) + "\">") + ((("<div class=\"wo-c-q\">" + esc(q)) + "</div>") if q else "<div class=\"wo-c-q\">(the text was deleted)</div>")) + "<div><span class=\"wo-c-who\">") + esc(c.who)) + "</span><span class=\"wo-c-when\">") + ago(c.ts)) + (" · resolved" if c.resolved else "")) + "</span></div><div class=\"wo-c-text\">") + esc(c.text)) + "</div>") + (c.replies or []).map(_cbsq44_45).join("")) + "<textarea rows=\"1\" placeholder=\"Reply…\"></textarea><div class=\"wo-c-act\"><button type=\"button\" data-a=\"reply\">Reply</button><button type=\"button\" data-a=\"resolve\">") + ("Reopen" if c.resolved else "Resolve")) + "</button><button type=\"button\" class=\"danger\" data-a=\"delete\">Delete</button></div></div>"
    def _cbsq44_46(c):
        q = anchorText(c.id)
        def _cbsq44_47(r):
            return ((((("<div class=\"wo-c-rep\"><span class=\"wo-c-who\">" + esc(r.who)) + "</span><span class=\"wo-c-when\">") + ago(r.ts)) + "</span><div class=\"wo-c-text\">") + esc(r.text)) + "</div></div>"
        return ((((((((((((((((("<div class=\"wo-c" + (" done" if c.resolved else "")) + (" on" if (activeCmt == c.id) else "")) + "\" data-id=\"") + c.id) + "\">") + ((("<div class=\"wo-c-q\">" + esc(q)) + "</div>") if q else "<div class=\"wo-c-q\">(the text was deleted)</div>")) + "<div><span class=\"wo-c-who\">") + esc(c.who)) + "</span><span class=\"wo-c-when\">") + ago(c.ts)) + (" · resolved" if c.resolved else "")) + "</span></div><div class=\"wo-c-text\">") + esc(c.text)) + "</div>") + (c.replies or []).map(_cbsq44_47).join("")) + "<textarea rows=\"1\" placeholder=\"Reply…\"></textarea><div class=\"wo-c-act\"><button type=\"button\" data-a=\"reply\">Reply</button><button type=\"button\" data-a=\"resolve\">") + ("Reopen" if c.resolved else "Resolve")) + "</button><button type=\"button\" class=\"danger\" data-a=\"delete\">Delete</button></div></div>"
    pane.innerHTML = (("<h4><span>Comments (" + live.filter(_cbsq44_43).length) + ")</span><button type=\"button\" data-a=\"close\">Close</button></h4>") + (live.map(_cbsq44_46).join("") if live.length else "<div class=\"wo-c-empty\">No comments yet! Select some text, then press New Comment!</div>")
    document.body.classList.toggle("wo-cmts-on", not (not S.showComments))
def showComments(on):
    s = getS()
    s.showComments = not (not on)
    setS(s, True)
    renderComments()
def focusComment(id):
    activeCmt = id
    def _cbsq44_48(a):
        a.classList.toggle("on", a.dataset.cid == id)
    ed.querySelectorAll(".wo-cmt").forEach(_cbsq44_48)
    a = ed.querySelector((".wo-cmt[data-cid=\"" + id) + "\"]")
    if a and a.scrollIntoView:
        a.scrollIntoView({"block": "center", "behavior": "smooth"})
    renderComments()
def removeComment(id):
    a = ed.querySelector((".wo-cmt[data-cid=\"" + id) + "\"]")
    if a:
        const p = a.parentNode
        while a.firstChild:
            p.insertBefore(a.firstChild, a)
        a.remove()
        p.normalize()
    s = getS()
    def _cbsq44_49(c):
        return c.id != id
    s.comments = s.comments.filter(_cbsq44_49)
    setS(s)
    renderComments()
async def newComment():
    r = curRange()
    if (not r) or r.collapsed:
        toast("Select some text to comment on first!")
        return
    saved = r.cloneRange()
    box = document.createElement("div")
    box.className = "wo-pdlg"
    box.innerHTML = ("<label>Comment on “" + esc(String(saved).slice(0, 80))) + "”</label><textarea id=\"wo-cm-text\" rows=\"4\" placeholder=\"Write your comment…\"></textarea>"
    def _cbsq44_50(b):
        return b.querySelector("#wo-cm-text").value.trim() or None
    text = await dialog("New Comment", box, [{"label": "Cancel", "value": None}, {"label": "Add Comment", "value": _cbsq44_50, "primary": True}])
    if not text:
        return
    restoreRange(saved)
    range = curRange() or saved
    id = rid()
    # wrap each text piece of the selection so the anchor survives across paragraphs
    def _cbsq44_51():
        const s = document.createElement("span")
        s.className = "wo-cmt"
        s.setAttribute("data-cid", id)
        return s
    wrapRange(range, _cbsq44_51)
    s = getS()
    s.comments.push({"id": id, "who": AUTHOR, "ts": Date.now(), "text": text, "resolved": False, "replies": []})
    s.showComments = True
    setS(s)
    activeCmt = id
    renderComments()
    toast("Comment added!")
# wraps the text inside a range, piece by piece (every text node gets its own wrapper), keeping the structure
def wrapRange(range, make):
    root = range.commonAncestorContainer.parentNode if (range.commonAncestorContainer.nodeType == 3) else range.commonAncestorContainer
    nodes = []
    w = document.createTreeWalker(root, NodeFilter.SHOW_TEXT)
    cfor let n = w.nextNode(); n; n = w.nextNode():
        if range.intersectsNode(n) and (n.nodeValue != ""):
            nodes.push(n)
    if (not nodes.length) and (range.commonAncestorContainer.nodeType == 3):
        nodes.push(range.commonAncestorContainer)
    wrappers = []
    def _cbsq44_52(n):
        a = 0
        b = n.nodeValue.length
        if n == range.startContainer:
            a = range.startOffset
        if n == range.endContainer:
            b = range.endOffset
        if b <= a:
            return
        mid = n
        if b < n.nodeValue.length:
            n.splitText(b)
        if a > 0:
            mid = n.splitText(a)
        el = make()
        mid.parentNode.insertBefore(el, mid)
        el.appendChild(mid)
        wrappers.push(el)
    nodes.forEach(_cbsq44_52)
    return wrappers
def _cbsq44_53(e):
    a = e.target.closest and e.target.closest(".wo-cmt")
    if a:
        const s = getS()
        s.showComments = True
        setS(s, True)
        focusComment(a.dataset.cid)
    x = e.target.closest and e.target.closest("a.wo-xref")
    if x:
        e.preventDefault()
        goBookmark(x.getAttribute("data-xref"))
ed.addEventListener("click", _cbsq44_53)
# ==================================================================
# TRACK CHANGES
# ==================================================================
tracking = False
def setTracking(on):
    tracking = not (not on)
    document.body.classList.toggle("wo-tc-on", tracking)
    toast("Track Changes is on! Your edits are marked!" if tracking else "Track Changes is off!")
    if OS:
        OS.sync()
def _cbsq44_54(node):
    el = node and (node if (node.nodeType == 1) else node.parentElement)
    return el.closest("ins.wo-ins") if el else None
ownIns = _cbsq44_54
def _cbsq44_55(tag):
    const e = document.createElement(tag)
    e.className = "wo-ins" if (tag == "ins") else "wo-del"
    e.setAttribute("data-a", AUTHOR)
    e.setAttribute("data-t", String(Date.now()))
    return e
stamp = _cbsq44_55
# the selected text becomes struck-through "deleted" text (text you typed yourself is just removed)
def markDeleted(range):
    frag = range.cloneContents()
    holder = document.createElement("div")
    holder.appendChild(frag)
    w = document.createTreeWalker(holder, NodeFilter.SHOW_TEXT)
    texts = []
    cfor let n = w.nextNode(); n; n = w.nextNode():
        texts.push(n)
    startIns = ownIns(range.startContainer)
    endIns = ownIns(range.endContainer)
    def _cbsq44_56(n):
        if not n.nodeValue:
            return
        if n.parentNode.closest and n.parentNode.closest("del.wo-del"):
            return
        if (n.parentNode.closest and n.parentNode.closest("ins.wo-ins")) and (startIns or endIns):
            n.remove()
            return
        d = stamp("del")
        n.parentNode.insertBefore(d, n)
        d.appendChild(n)
    texts.forEach(_cbsq44_56)
    html = holder.innerHTML
    stampT = Date.now()
    document.execCommand("insertHTML", False, html)
    # caret goes just before the deleted text
    dels = ed.querySelectorAll("del.wo-del")
    first = None
    def _cbsq44_57(d):
        if (not first) and (Number(d.getAttribute("data-t")) >= (stampT - 2000)):
            first = d
    dels.forEach(_cbsq44_57)
    if first:
        const r = document.createRange()
        r.setStartBefore(first)
        r.collapse(True)
        restoreRange(r)
def typeInsert(text):
    sel = window.getSelection()
    if not text:
        return
    n = sel.anchorNode
    off = sel.anchorOffset
    ins = ownIns(n)
    if (not ins) and n:
        # right after a change I made: type inside it
        let prev = None
        if (n.nodeType == 3) and (off == 0):
            prev = n.previousSibling
        elif (n.nodeType == 1) and (off > 0):
            prev = n.childNodes[off - 1]
        if ((prev and (prev.nodeType == 1)) and prev.matches) and prev.matches("ins.wo-ins"):
            const last = prev.lastChild if (prev.lastChild and (prev.lastChild.nodeType == 3)) else prev.appendChild(document.createTextNode(""))
            const r = document.createRange()
            r.setStart(last, last.nodeValue.length)
            r.collapse(True)
            restoreRange(r)
            ins = prev
    if ins:
        document.execCommand("insertText", False, text)
        return
    const e = stamp("ins")
    e.innerHTML = esc(text).replace(regex("\\n", "g"), "<br>")
    document.execCommand("insertHTML", False, e.outerHTML)
def _cbsq44_58(e):
    if not tracking:
        return
    sel = window.getSelection()
    if (not sel.rangeCount) or (not ed.contains(sel.anchorNode)):
        return
    t = e.inputType or ""
    if regex("^(insertText|insertReplacementText|insertFromPaste|insertFromDrop)$", "").test(t):
        const text = e.data if (e.data != None) else (e.dataTransfer.getData("text/plain") if e.dataTransfer else "")
        e.preventDefault()
        if not sel.isCollapsed:
            markDeleted(sel.getRangeAt(0))
        typeInsert(text)
        return
    if regex("^delete", "").test(t):
        if not sel.isCollapsed:
            e.preventDefault()
            markDeleted(sel.getRangeAt(0))
            return
        const back = not regex("Forward", "").test(t)
        const unit = "word" if regex("Word", "").test(t) else ("lineboundary" if regex("Line|Hard", "").test(t) else "character")
        const n = sel.anchorNode
        const off = sel.anchorOffset
        if (ownIns(n) and (n.nodeType == 3)) and ((off > 0) if back else (off < n.nodeValue.length)):
            return
        # your own typing just goes away
        e.preventDefault()
        sel.modify("extend", "backward" if back else "forward", unit)
        if sel.isCollapsed:
            return
        markDeleted(sel.getRangeAt(0))
ed.addEventListener("beforeinput", _cbsq44_58, True)
def changes():
    return Array.from(ed.querySelectorAll("ins.wo-ins, del.wo-del"))
def unwrap(el):
    p = el.parentNode
    if not p:
        return
    while el.firstChild:
        p.insertBefore(el.firstChild, el)
    el.remove()
    p.normalize()
def resolve(el, accept):
    if el.matches("ins.wo-ins"):
        if accept:
            unwrap(el)
        else:
            el.remove()
    elif accept:
        el.remove()
    else:
        unwrap(el)
def acceptAll(accept):
    list = changes()
    if not list.length:
        toast("No tracked changes!")
        return
    def _cbsq44_59(el):
        resolve(el, accept)
    list.forEach(_cbsq44_59)
    save()
    toast((list.length + (" change " if (list.length == 1) else " changes ")) + ("accepted!" if accept else "rejected!"))
tcAt = -1
def gotoChange(dir):
    list = changes()
    if not list.length:
        toast("No tracked changes!")
        return None
    tcAt = ((tcAt + dir) + list.length) % list.length
    el = list[tcAt]
    el.scrollIntoView({"block": "center", "behavior": "smooth"})
    el.classList.add("wo-flash-x")
    def _cbsq44_60():
        el.classList.remove("wo-flash-x")
    setTimeout(_cbsq44_60, 1300)
    r = document.createRange()
    r.selectNode(el)
    restoreRange(r)
    return el
def actOnCurrent(accept):
    sel = window.getSelection()
    el = None
    if sel.rangeCount:
        const n = sel.getRangeAt(0).commonAncestorContainer
        const base = n.parentElement if (n.nodeType == 3) else n
        el = base.closest("ins.wo-ins, del.wo-del") if (base and base.closest) else None
        if (((not el) and base) and base.matches) and base.matches("ins.wo-ins, del.wo-del"):
            el = base
        if (not el) and (not sel.isCollapsed):
            const r = sel.getRangeAt(0)
            def _cbsq44_61(c):
                return r.intersectsNode(c)
            el = changes().find(_cbsq44_61) or None
    if not el:
        el = gotoChange(1)
        if not el:
            return
        toast("Selected the next change: press Accept or Reject again!")
        return
    resolve(el, accept)
    save()
    gotoChange(0 if (0 == 0) else 0)
def showMarkup(mode):
    document.body.classList.toggle("wo-tc-simple", mode == "simple")
    document.body.classList.toggle("wo-tc-off", mode == "none")
js(r"""(function buildTcBar() {
        const bar = document.createElement('div'); bar.id = 'wo-tc-bar';
        bar.innerHTML = '<b>Tracking changes</b><button type="button" data-a="prev">◀ Previous</button><button type="button" data-a="next">Next ▶</button><button type="button" data-a="accept">✓ Accept</button><button type="button" data-a="reject">✕ Reject</button><button type="button" data-a="all">Accept all</button><button type="button" data-a="off">Turn off</button>';
        bar.addEventListener('mousedown', function (e) { e.preventDefault(); });
        bar.addEventListener('click', function (e) {
            const b = e.target.closest && e.target.closest('[data-a]'); if (!b) return;
            ({ prev: function () { gotoChange(-1); }, next: function () { gotoChange(1); }, accept: function () { actOnCurrent(true); }, reject: function () { actOnCurrent(false); }, all: function () { acceptAll(true); }, off: function () { setTracking(false); } })[b.dataset.a]();
        });
        document.body.appendChild(bar);
    })();""")
# ==================================================================
# READ ALOUD
# ==================================================================
ra = None
def textMap():
    def _cbsq44_62(n):
        return NodeFilter.FILTER_REJECT if (n.parentElement and n.parentElement.closest(".wo-docmeta, del.wo-del, script, style, .wo-bib-skip")) else NodeFilter.FILTER_ACCEPT
    map = []
    w = document.createTreeWalker(ed, NodeFilter.SHOW_TEXT, {"acceptNode": _cbsq44_62})
    text = ""
    cfor let n = w.nextNode(); n; n = w.nextNode():
        const t = n.nodeValue
        if not t:
            continue
        const blockBreak = map.length and (blockOf(n) != map[map.length - 1].block)
        if blockBreak:
            text += "\n"
        map.push({"node": n, "start": text.length, "end": text.length + t.length, "block": blockOf(n)})
        text += t
    return {"text": text, "map": map}
def offsetOf(map, node, off):
    cfor let i = 0; i < map.length; i += 1:
        if map[i].node == node:
            return map[i].start + off
    return -1
def rangeOf(map, a, b):
    r = document.createRange()
    sOk = False
    cfor let i = 0; i < map.length; i += 1:
        const m = map[i]
        if (not sOk) and (a < m.end):
            r.setStart(m.node, Math.max(0, a - m.start))
            sOk = True
        if sOk and (b <= m.end):
            r.setEnd(m.node, Math.max(0, b - m.start))
            return r
    return r if sOk else None
def sentenceSpans(text, from_, to):
    spans = []
    re = regex("[^.!?\\n]+[.!?]*[)\"'”]*|\\n+", "g")
    let m
    re.lastIndex = from_
    js(r"""while ((m = re.exec(text)) && m.index < to) { const t = m[0]; if (t.trim()) spans.push([m.index, Math.min(m.index + t.length, to)]); }""")
    return spans
def readAloud():
    if not ("speechSynthesis" in window):
        toast("This browser cannot read aloud!")
        return
    stopRead(True)
    tm = textMap()
    sel = window.getSelection()
    from_ = 0
    to = tm.text.length
    if sel.rangeCount and ed.contains(sel.anchorNode):
        const r = sel.getRangeAt(0)
        const a = offsetOf(tm.map, r.startContainer, r.startOffset)
        const b = offsetOf(tm.map, r.endContainer, r.endOffset)
        if a >= 0:
            from_ = a
        if ((not r.collapsed) and (b > a)) and (b >= 0):
            to = b
    spans = sentenceSpans(tm.text, from_, to)
    if not spans.length:
        toast("Nothing to read yet!")
        return
    ra = {"tm": tm, "spans": spans, "i": 0, "paused": False, "rate": 1, "voice": "", "gen": 0}
    document.body.classList.add("wo-ra-on")
    drawRaBar()
    speakNext(0)
def speakNext(gen):
    if (not ra) or (gen != ra.gen):
        return
    if ra.i >= ra.spans.length:
        stopRead()
        toast("Finished reading!")
        return
    sp = ra.spans[ra.i]
    text = ra.tm.text.slice(sp[0], sp[1]).replace(regex("\\s+", "g"), " ").trim()
    try:
        const r = rangeOf(ra.tm.map, sp[0], sp[1])
        if ((r and window.CSS) and CSS.highlights) and window.Highlight:
            CSS.highlights.set("wo-read", new Highlight(r))
    except Exception as e:
        pass
    u = new SpeechSynthesisUtterance(text)
    u.rate = ra.rate
    if ra.voice:
        def _cbsq44_63(x):
            return x.name == ra.voice
        const v = speechSynthesis.getVoices().find(_cbsq44_63)
        if v:
            u.voice = v
    def _cbsq44_64():
        if ra and (gen == ra.gen):
            ra.i += 1
            speakNext(gen)
    next = _cbsq44_64
    u.onend = next
    def _cbsq44_65(e):
        if e and (e.error == "interrupted"):
            return
        next()
    u.onerror = _cbsq44_65
    speechSynthesis.speak(u)
def stopRead(quiet):
    if ra:
        ra.gen += 1
    try:
        speechSynthesis.cancel()
    except Exception as e:
        pass
    ra = None
    try:
        if window.CSS and CSS.highlights:
            CSS.highlights.delete("wo-read")
    except Exception as e:
        pass
    document.body.classList.remove("wo-ra-on")
def pauseRead():
    if not ra:
        return
    try:
        if ra.paused:
            speechSynthesis.resume()
        else:
            speechSynthesis.pause()
    except Exception as e:
        pass
    ra.paused = not ra.paused
    drawRaBar()
def drawRaBar():
    bar = $("wo-ra")
    if not bar:
        bar = document.createElement("div")
        bar.id = "wo-ra"
        def _cbsq44_66(e):
            if not e.target.closest("select,input"):
                e.preventDefault()
        bar.addEventListener("mousedown", _cbsq44_66)
        def _cbsq44_67(e):
            b = e.target.closest and e.target.closest("[data-a]")
            if not b:
                return
            if b.dataset.a == "pause":
                pauseRead()
            elif b.dataset.a == "stop":
                stopRead()
            elif (b.dataset.a == "skip") and ra:
                ra.gen += 1
                speechSynthesis.cancel()
                ra.i += 1
                speakNext(ra.gen)
            elif (b.dataset.a == "back") and ra:
                ra.gen += 1
                speechSynthesis.cancel()
                ra.i = Math.max(0, ra.i - 1)
                speakNext(ra.gen)
        bar.addEventListener("click", _cbsq44_67)
        def _cbsq44_68(e):
            if not ra:
                return
            if e.target.id == "wo-ra-rate":
                ra.rate = Number(e.target.value)
            if e.target.id == "wo-ra-voice":
                ra.voice = e.target.value
            ra.gen += 1
            speechSynthesis.cancel()
            speakNext(ra.gen)
        bar.addEventListener("change", _cbsq44_68)
        document.body.appendChild(bar)
    def _cbsq44_69():
        try:
            return speechSynthesis.getVoices()
        except Exception as e:
            return []
    voices = _cbsq44_69()
    def _cbsq44_70(v):
        return ((("<option" + (" selected" if (ra and (ra.voice == v.name)) else "")) + ">") + esc(v.name)) + "</option>"
    def _cbsq44_71(v):
        return ((("<option" + (" selected" if (ra and (ra.voice == v.name)) else "")) + ">") + esc(v.name)) + "</option>"
    bar.innerHTML = ((((("<b>Reading aloud</b><button type=\"button\" data-a=\"back\">⏮</button><button type=\"button\" data-a=\"pause\">" + ("▶ Resume" if (ra and ra.paused) else "⏸ Pause")) + "</button><button type=\"button\" data-a=\"skip\">⏭</button><button type=\"button\" data-a=\"stop\">⏹ Stop</button>") + "<label>Speed <input id=\"wo-ra-rate\" type=\"range\" min=\"0.6\" max=\"2\" step=\"0.1\" value=\"") + (ra.rate if ra else 1)) + "\"></label>") + ((("<select id=\"wo-ra-voice\"><option value=\"\">Default voice</option>" + voices.map(_cbsq44_71).join("")) + "</select>") if voices.length else "")
if "speechSynthesis" in window:
    try:
        def _cbsq44_72():
            if ra:
                drawRaBar()
        speechSynthesis.onvoiceschanged = _cbsq44_72
    except Exception as e:
        pass
# ==================================================================
# FORMAT PAINTER
# ==================================================================
painter = None
def formatPainter():
    r = curRange()
    if not r:
        toast("Click in the text you want to copy the look of!")
        return
    n = r.startContainer.parentElement if (r.startContainer.nodeType == 3) else r.startContainer
    cs = getComputedStyle(n)
    painter = {"w": cs.fontWeight, "i": cs.fontStyle, "td": cs.textDecorationLine or cs.textDecoration, "c": cs.color, "bg": cs.backgroundColor, "ff": cs.fontFamily, "fs": cs.fontSize}
    document.body.style.cursor = "copy"
    toast("Now select the text to paint!")
    def _cbsq44_73():
        document.removeEventListener("mouseup", onUp, True)
        document.body.style.cursor = ""
        rr = curRange()
        if ((not painter) or (not rr)) or rr.collapsed:
            painter = None
            return
        p = painter
        painter = None
        holder = document.createElement("div")
        holder.appendChild(rr.cloneContents())
        bold = (Number(p.w) >= 600) or (p.w == "bold")
        style = ((((((((((("font-weight:" + (700 if bold else 400)) + ";font-style:") + ("italic" if (p.i == "italic") else "normal")) + ";text-decoration:") + ("underline" if regex("underline", "").test(p.td) else ("line-through" if regex("line-through", "").test(p.td) else "none"))) + ";color:") + p.c) + ";font-family:") + p.ff.replace(regex("\"", "g"), "'")) + ";font-size:") + p.fs) + ((";background-color:" + p.bg) if (p.bg and (p.bg != "rgba(0, 0, 0, 0)")) else "")
        document.execCommand("insertHTML", False, ((("<span style=\"" + style) + "\">") + holder.innerHTML) + "</span>")
        save()
        toast("Formatting painted!")
    apply = _cbsq44_73
    def _cbsq44_74():
        setTimeout(apply, 0)
    onUp = _cbsq44_74
    document.addEventListener("mouseup", onUp, True)
    formatPainter.apply = apply
# ==================================================================
# LINE SPACING & DROP CAP
# ==================================================================
def lineSpacingMenu():
    r = curRange()
    blocks = blocksIn(r)
    cur = (parseFloat(blocks[0].style.lineHeight) or 0) if blocks[0] else 0
    def _cbsq44_75(v):
        b = blocksIn(curRange() or r)
        if not b.length:
            toast("Click in a paragraph first!")
            return
        def _cbsq44_76(x):
            if v:
                x.style.lineHeight = String(v)
            else:
                x.style.removeProperty("line-height")
        b.forEach(_cbsq44_76)
        save()
        toast((("Line spacing " + v) + "!") if v else "Line spacing reset!")
        if OS:
            OS.sync()
    set = _cbsq44_75
    def _cbsq44_77(side, px):
        b = blocksIn(curRange() or r)
        if not b.length:
            toast("Click in a paragraph first!")
            return
        def _cbsq44_78(x):
            x.style["marginTop" if (side == "before") else "marginBottom"] = px + "px"
        b.forEach(_cbsq44_78)
        save()
        toast(((("Space " + side) + " paragraph: ") + px) + "px!")
    sp = _cbsq44_77
    def _cbsq44_79(x):
        def _cbsq44_80():
            set(x[1])
        return {"label": x[0], "checked": cur == x[1], "run": _cbsq44_80}
    L = [["1.0", 1], ["1.15", 1.15], ["1.5", 1.5], ["2.0", 2], ["2.5", 2.5], ["3.0", 3]].map(_cbsq44_79)
    def _cbsq44_81():
        set(0)
    def _cbsq44_82():
        sp("before", 12)
    def _cbsq44_83():
        sp("before", 0)
    def _cbsq44_84():
        sp("after", 12)
    def _cbsq44_85():
        sp("after", 0)
    return L.concat([{"sep": True}, {"label": "Default spacing", "run": _cbsq44_81}, {"sep": True}, {"label": "Add space before paragraph", "run": _cbsq44_82}, {"label": "Remove space before", "run": _cbsq44_83}, {"label": "Add space after paragraph", "run": _cbsq44_84}, {"label": "Remove space after", "run": _cbsq44_85}])
def dropCapMenu():
    def _cbsq44_86():
        dropCap(False)
    def _cbsq44_87():
        dropCap(True)
    return [{"label": "None", "run": _cbsq44_86}, {"label": "Dropped letter", "run": _cbsq44_87}]
def dropCap(on):
    b = blockOf((curRange() or {}).startContainer)
    if not b:
        toast("Click in a paragraph first!")
        return
    had = b.querySelector(":scope > .wo-dropcap")
    if not on:
        if had:
            const p = had.parentNode
            p.insertBefore(document.createTextNode(had.textContent), had)
            had.remove()
            p.normalize()
            save()
            toast("Drop cap removed!")
        return
    if had:
        return
    w = document.createTreeWalker(b, NodeFilter.SHOW_TEXT)
    n = w.nextNode()
    while n and (not n.nodeValue.trim()):
        n = w.nextNode()
    if not n:
        toast("That paragraph is empty!")
        return
    t = n.nodeValue
    i = t.search(regex("\\S", ""))
    span = document.createElement("span")
    span.className = "wo-dropcap"
    span.textContent = t[i]
    after = document.createTextNode(t.slice(i + 1))
    n.nodeValue = t.slice(0, i)
    n.parentNode.insertBefore(span, n.nextSibling)
    span.parentNode.insertBefore(after, span.nextSibling)
    save()
    toast("Drop cap added!")
# ==================================================================
# BOOKMARKS & CROSS-REFERENCES
# ==================================================================
def _cbsq44_88(s):
    return String(s).trim().replace(regex("[^A-Za-z0-9_-]+", "g"), "_").replace(regex("^_+|_+$", "g"), "").slice(0, 40)
slug = _cbsq44_88
def bookmarks():
    def _cbsq44_89(b):
        return {"name": b.getAttribute("data-bm"), "text": b.textContent.slice(0, 50), "el": b}
    return Array.from(ed.querySelectorAll(".wo-bm")).map(_cbsq44_89)
async def bookmarkDialog():
    r = curRange()
    saved = r.cloneRange() if r else None
    box = document.createElement("div")
    box.className = "wo-pdlg"
    list = bookmarks()
    def _cbsq44_90(b):
        return ((((((("<div class=\"src\"><span><b>" + esc(b.name)) + "</b> · ") + esc(b.text)) + "</span><button type=\"button\" class=\"mini\" data-go=\"") + esc(b.name)) + "\">Go to</button><button type=\"button\" class=\"mini\" data-del=\"") + esc(b.name)) + "\">Delete</button></div>"
    def _cbsq44_91(b):
        return ((((((("<div class=\"src\"><span><b>" + esc(b.name)) + "</b> · ") + esc(b.text)) + "</span><button type=\"button\" class=\"mini\" data-go=\"") + esc(b.name)) + "\">Go to</button><button type=\"button\" class=\"mini\" data-del=\"") + esc(b.name)) + "\">Delete</button></div>"
    box.innerHTML = "<label>Bookmark name (letters, numbers and _)</label><input type=\"text\" id=\"wo-bm-name\" spellcheck=\"false\" placeholder=\"chapter_one\">" + (("<label>Existing bookmarks</label>" + list.map(_cbsq44_91).join("")) if list.length else "<p class=\"tok\">No bookmarks yet! Select some text (or just click), name it, and press Add!</p>")
    def _cbsq44_92(e):
        g = e.target.closest and e.target.closest("[data-go]")
        d = e.target.closest and e.target.closest("[data-del]")
        if g:
            goBookmark(g.dataset.go)
        if d:
            const b = ed.querySelector((".wo-bm[data-bm=\"" + d.dataset.del) + "\"]")
            if b:
                unwrap(b)
                save()
                d.closest(".src").remove()
    box.addEventListener("click", _cbsq44_92)
    def _cbsq44_93(b):
        return slug(b.querySelector("#wo-bm-name").value) or None
    name = await dialog("Bookmark", box, [{"label": "Close", "value": None}, {"label": "Add", "value": _cbsq44_93, "primary": True}])
    if not name:
        return
    if ed.querySelector((".wo-bm[data-bm=\"" + name) + "\"]"):
        toast("That name is taken!")
        return
    restoreRange(saved)
    rr = curRange()
    if not rr:
        toast("Click in the text first!")
        return
    if rr.collapsed:
        const s = document.createElement("span")
        s.className = "wo-bm"
        s.setAttribute("data-bm", name)
        s.id = "bm-" + name
        s.textContent = "​"
        rr.insertNode(s)
    else:
        def _cbsq44_94():
            const s = document.createElement("span")
            s.className = "wo-bm"
            s.setAttribute("data-bm", name)
            return s
        const ws = wrapRange(rr, _cbsq44_94)
        if ws[0]:
            ws[0].id = "bm-" + name
    save()
    toast(("Bookmark “" + name) + "” added!")
def goBookmark(name):
    el = (ed.querySelector((".wo-bm[data-bm=\"" + name) + "\"]") or ed.querySelector(("[id=\"bm-" + name) + "\"]")) or ed.querySelector(("[data-xref-id=\"" + name) + "\"]")
    if not el:
        toast("That bookmark is gone!")
        return
    el.scrollIntoView({"block": "center", "behavior": "smooth"})
    el.classList.add("wo-flash-x")
    def _cbsq44_95():
        el.classList.remove("wo-flash-x")
    setTimeout(_cbsq44_95, 1300)
async def crossRefDialog():
    r = curRange()
    saved = r.cloneRange() if r else None
    def _cbsq44_96(h):
        return h.textContent.trim() and (not h.closest(".wo-toc"))
    heads = Array.from(ed.querySelectorAll("h1, h2, h3")).filter(_cbsq44_96)
    marks = bookmarks()
    if (not heads.length) and (not marks.length):
        toast("Add a heading or a bookmark first!")
        return
    box = document.createElement("div")
    box.className = "wo-pdlg"
    def _cbsq44_97(b):
        return ((("<option value=\"b:" + esc(b.name)) + "\">Bookmark: ") + esc(b.name)) + "</option>"
    def _cbsq44_98(h, i):
        return ((("<option value=\"h:" + i) + "\">Heading: ") + esc(h.textContent.trim().slice(0, 50))) + "</option>"
    box.innerHTML = ((("<label>Refer to</label><select id=\"wo-xr-t\">" + marks.map(_cbsq44_97).join("")) + heads.map(_cbsq44_98).join("")) + "</select>") + "<label>Insert</label><select id=\"wo-xr-k\"><option value=\"text\">The text</option><option value=\"page\">The page number</option><option value=\"above\">“above” or “below”</option></select>"
    def _cbsq44_99(b):
        return {"t": b.querySelector("#wo-xr-t").value, "k": b.querySelector("#wo-xr-k").value}
    pick = await dialog("Cross-reference", box, [{"label": "Cancel", "value": None}, {"label": "Insert", "value": _cbsq44_99, "primary": True}])
    if not pick:
        return
    restoreRange(saved)
    let target
    let name
    let text
    if pick.t[0] == "b":
        name = pick.t.slice(2)
        target = ed.querySelector((".wo-bm[data-bm=\"" + name) + "\"]")
        text = target.textContent if target else name
    else:
        target = heads[Number(pick.t.slice(2))]
        name = (("h_" + slug(target.textContent).slice(0, 24)) + "_") + rid().slice(0, 3)
        target.setAttribute("data-xref-id", name)
        text = target.textContent.trim()
    if not target:
        toast("That place is gone!")
        return
    if pick.k == "page":
        text = String(window.WriteoutPages.pageOf(target) if window.WriteoutPages else 1)
    elif pick.k == "above":
        const rr = curRange()
        text = "above" if ((rr and rr.startContainer) and (rr.startContainer.compareDocumentPosition(target) & Node.DOCUMENT_POSITION_PRECEDING)) else "below"
    document.execCommand("insertHTML", False, ((((((("<a class=\"wo-xref\" data-xref=\"" + esc(name)) + "\" data-kind=\"") + pick.k) + "\" href=\"#") + esc(name)) + "\">") + esc(text)) + "</a>&nbsp;")
    save()
    toast("Cross-reference inserted! Click it to jump there!")
def updateXrefs():
    n = 0
    def _cbsq44_100(a):
        name = a.getAttribute("data-xref")
        t = ed.querySelector((".wo-bm[data-bm=\"" + name) + "\"]") or ed.querySelector(("[data-xref-id=\"" + name) + "\"]")
        if not t:
            return
        kind = a.getAttribute("data-kind")
        v = String(window.WriteoutPages.pageOf(t) if window.WriteoutPages else 1) if (kind == "page") else (("above" if (a.compareDocumentPosition(t) & Node.DOCUMENT_POSITION_PRECEDING) else "below") if (kind == "above") else t.textContent.trim())
        if v and (a.textContent != v):
            a.textContent = v
            n += 1
    ed.querySelectorAll("a.wo-xref").forEach(_cbsq44_100)
    return n
# ==================================================================
# CITATIONS & BIBLIOGRAPHY
# ==================================================================
STYLES = {"apa": "APA 7", "mla": "MLA 9", "chicago": "Chicago (author-date)"}
def _cbsq44_101(a):
    def _cbsq44_102(x):
        return x.trim()
    return String(a or "").split(regex("\\s*(?:;| and | & )\\s*", "i")).map(_cbsq44_102).filter(Boolean)
names = _cbsq44_101
def _cbsq44_103(n):
    return n.split(",")[0].trim() if (n.indexOf(",") >= 0) else n.trim().split(regex("\\s+", "")).pop()
lastName = _cbsq44_103
def _cbsq44_104(n):
    if n.indexOf(",") >= 0:
        const f = n.split(",").slice(1).join(",").trim()
        def _cbsq44_105(x):
            return x[0] + "."
        return f.split(regex("\\s+", "")).map(_cbsq44_105).join(" ") if f else ""
    p = n.trim().split(regex("\\s+", ""))
    def _cbsq44_106(x):
        return x[0] + "."
    return p.slice(0, -1).map(_cbsq44_106).join(" ")
firstInit = _cbsq44_104
def inText(src, style):
    au = names(src.author)
    ln = au.map(lastName)
    y = src.year or "n.d."
    who = (src.title or "Anonymous").split(regex("\\s+", "")).slice(0, 3).join(" ") if (ln.length == 0) else (ln[0] if (ln.length == 1) else (((ln[0] + (" & " if (style == "apa") else " and ")) + ln[1]) if (ln.length == 2) else (ln[0] + " et al.")))
    if style == "mla":
        return (("(" + who) + ((" " + src.pages) if src.pages else "")) + ")"
    if style == "chicago":
        return (((("(" + who) + " ") + y) + ((", " + src.pages) if src.pages else "")) + ")"
    return (((("(" + who) + ", ") + y) + ((", p. " + src.pages) if src.pages else "")) + ")"
def entry(src, style):
    au = names(src.author)
    t = (("<i>" + esc(src.title)) + "</i>") if src.title else ""
    y = src.year or "n.d."
    cont = esc(src.container) if src.container else ""
    url = esc(src.url) if src.url else ""
    let who
    if style == "mla":
        who = "" if (au.length == 0) else (esc(au[0] if (au[0].indexOf(",") >= 0) else ((lastName(au[0]) + ", ") + au[0].trim().split(regex("\\s+", "")).slice(0, -1).join(" "))) if (au.length == 1) else (((esc(au[0]) + ", and ") + esc(au[1])) if (au.length == 2) else (esc(au[0]) + ", et al")))
    elif au.length == 0:
        who = ""
    else:
        def _cbsq44_107(n):
            return esc(lastName(n) + ((", " + firstInit(n)) if firstInit(n) else ""))
        who = au.map(_cbsq44_107).join(", " if (style == "apa") else ", ")
    def _cbsq44_108(s):
        return (s if regex("[.!?]$", "").test(s.replace(regex("<[^>]+>", "g"), "")) else (s + ".")) if s else ""
    dot = _cbsq44_108
    if style == "mla":
        return [dot(who), dot(t), (((esc(src.container) + ((", " + y) if src.year else "")) + ((", " + url) if url else "")) + ".") if cont else ((y + ".") if src.year else "")].filter(Boolean).join(" ")
    if style == "chicago":
        return [dot(who), dot(y), dot(t), dot(cont), dot(url)].filter(Boolean).join(" ")
    return [dot(who), ("(" + esc(y)) + ").", dot(t), dot(cont), url if url else ""].filter(Boolean).join(" ")
def _cbsq44_109(style):
    return "Works Cited" if (style == "mla") else ("Bibliography" if (style == "chicago") else "References")
biblioTitle = _cbsq44_109
def renderCites():
    S = getS()
    def _cbsq44_110(c):
        def _cbsq44_111(x):
            return x.id == c.getAttribute("data-src")
        s = S.sources.find(_cbsq44_111)
        if s:
            c.textContent = inText(s, S.citeStyle)
    ed.querySelectorAll(".wo-cite").forEach(_cbsq44_110)
    bib = ed.querySelector(".wo-bib")
    if bib:
        def _cbsq44_112(c):
            return c.getAttribute("data-src")
        const used = Array.from(new Set(Array.from(ed.querySelectorAll(".wo-cite")).map(_cbsq44_112)))
        def _cbsq44_113(s):
            return used.indexOf(s.id) >= 0
        def _cbsq44_114(a, b):
            return lastName((names(a.author)[0] or a.title) or "").localeCompare(lastName((names(b.author)[0] or b.title) or ""))
        const list = S.sources.filter(_cbsq44_113).sort(_cbsq44_114)
        def _cbsq44_115(s):
            return ("<li>" + entry(s, S.citeStyle)) + "</li>"
        def _cbsq44_116(s):
            return ("<li>" + entry(s, S.citeStyle)) + "</li>"
        bib.innerHTML = (("<div class=\"wo-bib-head\">" + biblioTitle(S.citeStyle)) + "</div>") + ((("<ol>" + list.map(_cbsq44_116).join("")) + "</ol>") if list.length else "<p style=\"color:#64748b;font-style:italic\">Cite a source in the text and it shows up here!</p>")
async def sourcesDialog():
    S = getS()
    box = document.createElement("div")
    box.className = "wo-pdlg"
    def _cbsq44_117():
        S = getS()
        def _cbsq44_118(k):
            return ((((("<option value=\"" + k) + "\"") + (" selected" if (S.citeStyle == k) else "")) + ">") + STYLES[k]) + "</option>"
        def _cbsq44_119(s):
            return ((((((("<div class=\"src\" data-id=\"" + s.id) + "\"><span><b>") + esc(s.author or "(no author)")) + "</b> · ") + esc(s.year or "n.d.")) + " · ") + esc(s.title)) + "</span><button type=\"button\" class=\"mini\" data-a=\"edit\">Edit</button><button type=\"button\" class=\"mini\" data-a=\"del\">Delete</button></div>"
        def _cbsq44_120(s):
            return ((((((("<div class=\"src\" data-id=\"" + s.id) + "\"><span><b>") + esc(s.author or "(no author)")) + "</b> · ") + esc(s.year or "n.d.")) + " · ") + esc(s.title)) + "</span><button type=\"button\" class=\"mini\" data-a=\"edit\">Edit</button><button type=\"button\" class=\"mini\" data-a=\"del\">Delete</button></div>"
        box.innerHTML = ((((((((("<div class=\"row\"><div><label>Citation style</label><select id=\"wo-cs\">" + Object.keys(STYLES).map(_cbsq44_118).join("")) + "</select></div></div>") + "<label>Your sources (") + S.sources.length) + ")</label>") + (S.sources.map(_cbsq44_120).join("") if S.sources.length else "<p class=\"tok\">No sources yet! Add one below!</p>")) + "<label id=\"wo-src-h\">Add a source</label>") + "<div class=\"row\"><div><label>Author(s) (Last, First; or First Last)</label><input type=\"text\" id=\"wo-s-au\"></div><div><label>Year</label><input type=\"text\" id=\"wo-s-y\" style=\"max-width:90px\"></div></div>") + "<label>Title</label><input type=\"text\" id=\"wo-s-t\"><div class=\"row\"><div><label>Journal, website or publisher</label><input type=\"text\" id=\"wo-s-c\"></div><div><label>Pages (for quotes)</label><input type=\"text\" id=\"wo-s-p\"></div></div><label>Link (optional)</label><input type=\"text\" id=\"wo-s-u\">") + "<div style=\"margin-top:8px\"><button type=\"button\" class=\"mini\" data-a=\"save\">Save source</button></div>"
    draw = _cbsq44_117
    editing = None
    draw()
    def _cbsq44_121(e):
        if e.target.id == "wo-cs":
            const s = getS()
            s.citeStyle = e.target.value
            setS(s)
            renderCites()
    box.addEventListener("change", _cbsq44_121)
    def _cbsq44_122(e):
        b = e.target.closest and e.target.closest("[data-a]")
        if not b:
            return
        id = b.closest(".src") and b.closest(".src").dataset.id
        if b.dataset.a == "del":
            const s = getS()
            def _cbsq44_123(x):
                return x.id != id
            s.sources = s.sources.filter(_cbsq44_123)
            setS(s)
            draw()
            return
        if b.dataset.a == "edit":
            def _cbsq44_124(s):
                return s.id == id
            const x = getS().sources.find(_cbsq44_124)
            if not x:
                return
            editing = id
            box.querySelector("#wo-s-au").value = x.author or ""
            box.querySelector("#wo-s-y").value = x.year or ""
            box.querySelector("#wo-s-t").value = x.title or ""
            box.querySelector("#wo-s-c").value = x.container or ""
            box.querySelector("#wo-s-p").value = x.pages or ""
            box.querySelector("#wo-s-u").value = x.url or ""
            box.querySelector("#wo-src-h").textContent = "Edit this source"
            return
        if b.dataset.a == "save":
            def _cbsq44_125(i):
                return box.querySelector("#" + i).value.trim()
            const v = _cbsq44_125
            if (not v("wo-s-t")) and (not v("wo-s-au")):
                toast("Give the source a title or an author!")
                return
            const s = getS()
            const rec = {"id": editing or rid(), "author": v("wo-s-au"), "year": v("wo-s-y"), "title": v("wo-s-t"), "container": v("wo-s-c"), "pages": v("wo-s-p"), "url": v("wo-s-u")}
            def _cbsq44_126(x):
                return x.id == rec.id
            const i = s.sources.findIndex(_cbsq44_126)
            if i >= 0:
                s.sources[i] = rec
            else:
                s.sources.push(rec)
            setS(s)
            renderCites()
            editing = None
            draw()
            toast("Source saved!")
    box.addEventListener("click", _cbsq44_122)
    await dialog("Sources", box, [{"label": "Done", "value": None, "primary": True}])
def citeMenu():
    S = getS()
    if not S.sources.length:
        return [{"label": "Add a source first…", "icon": "plus", "run": sourcesDialog}]
    def _cbsq44_127(s):
        def _cbsq44_128():
            insertCite(s.id)
        return {"label": (inText(s, S.citeStyle) + "  ") + (s.title or "").slice(0, 36), "run": _cbsq44_128}
    return S.sources.map(_cbsq44_127).concat([{"sep": True}, {"label": "Manage Sources…", "icon": "gear", "run": sourcesDialog}])
def insertCite(id):
    def _cbsq44_129(x):
        return x.id == id
    S = getS()
    s = S.sources.find(_cbsq44_129)
    if not s:
        return
    ed.focus()
    document.execCommand("insertHTML", False, ((("<span class=\"wo-cite\" data-src=\"" + s.id) + "\" contenteditable=\"false\">") + esc(inText(s, S.citeStyle))) + "</span>&nbsp;")
    save()
    renderCites()
def insertBibliography():
    S = getS()
    if not S.sources.length:
        toast("Add some sources first!")
        sourcesDialog()
        return
    had = ed.querySelector(".wo-bib")
    if had:
        renderCites()
        had.scrollIntoView({"block": "center", "behavior": "smooth"})
        toast("Bibliography updated!")
        save()
        return
    ed.focus()
    document.execCommand("insertHTML", False, "<div class=\"wo-bib\" contenteditable=\"false\"></div><p><br></p>")
    renderCites()
    save()
    toast("Bibliography added! It updates when you cite more sources!")
# ---------- keep everything fresh ----------
pend = 0
def refresh():
    clearTimeout(pend)
    def _cbsq44_130():
        try:
            decorate()
            renderComments()
        except Exception as e:
            pass
    pend = setTimeout(_cbsq44_130, 80)
def _cbsq44_131():
    s = $("wo-sheets")
    if (not s) or sheetsWatch.on:
        return
    sheetsWatch.on = True
    def _cbsq44_132():
        if not decorating:
            refresh()
    new MutationObserver(_cbsq44_132).observe(s, {"childList": True})
sheetsWatch = _cbsq44_131
def _cbsq44_133():
    printStyle(getS())
window.addEventListener("beforeprint", _cbsq44_133)
# after a tab switch or a reload the canvas has new content: draw this document's pieces again
def _cbsq44_134():
    if not decorating:
        refresh()
new MutationObserver(_cbsq44_134).observe(ed, {"childList": True})
def _cbsq44_135():
    clearTimeout(refresh.t)
    def _cbsq44_136():
        renderComments()
    refresh.t = setTimeout(_cbsq44_136, 600)
ed.addEventListener("input", _cbsq44_135)
def _cbsq44_137():
    sheetsWatch()
setInterval(_cbsq44_137, 700)
def _cbsq44_138():
    sheetsWatch()
    decorate()
    renderComments()
    renderCites()
setTimeout(_cbsq44_138, 800)
def _cbsq44_139():
    return not (not getS().showComments)
def _cbsq44_140():
    return getS().comments
def _cbsq44_141():
    return tracking
def _cbsq44_142():
    acceptAll(True)
def _cbsq44_143():
    acceptAll(False)
def _cbsq44_144():
    gotoChange(1)
def _cbsq44_145():
    gotoChange(-1)
def _cbsq44_146():
    return not (not ra)
window.WriteoutPlus = {"headerFooter": headerFooterDialog, "watermarkMenu": watermarkMenu, "borderMenu": borderMenu, "newComment": newComment, "showComments": showComments, "commentsOn": _cbsq44_139, "removeComment": removeComment, "comments": _cbsq44_140, "tracking": _cbsq44_141, "setTracking": setTracking, "acceptAll": _cbsq44_142, "rejectAll": _cbsq44_143, "nextChange": _cbsq44_144, "prevChange": _cbsq44_145, "changes": changes, "showMarkup": showMarkup, "readAloud": readAloud, "stopRead": stopRead, "reading": _cbsq44_146, "formatPainter": formatPainter, "lineSpacingMenu": lineSpacingMenu, "dropCapMenu": dropCapMenu, "dropCap": dropCap, "bookmark": bookmarkDialog, "crossRef": crossRefDialog, "updateXrefs": updateXrefs, "goBookmark": goBookmark, "sources": sourcesDialog, "citeMenu": citeMenu, "insertCite": insertCite, "bibliography": insertBibliography, "renderCites": renderCites, "settings": getS, "setSettings": setS, "decorate": decorate, "inText": inText, "entry": entry}
