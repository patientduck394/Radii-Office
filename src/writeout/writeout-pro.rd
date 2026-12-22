# radix: js wrap
# =====================================================================
# Writeout's document tools! The things a real document needs and a
# notebook doesn't: a Table of Contents (with page numbers), Footnotes,
# Readability + a Word Goal, Version History, and Mail Merge with a
# Mainkey database (.kb), CSV or JSON. Loaded after writeout-office.js!
# =====================================================================
use strict
ed = document.getElementById("wysiwyg-canvas")
if not ed:
    return
OS = window.OfficeShell or None
def toast(m):
    try:
        if OS:
            OS.toast(m)
    except Exception as e:
        pass
def esc(s):
    def replace_c(c):
        return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;", "'": "&#39;"}[c]
    return String("" if s == None else s).replace(regex("[&<>\"']", "g"), replace_c)
def rid():
    return Math.random().toString(36).slice(2, 9)
def lsGet(k, d):
    try:
        const v = localStorage.getItem(k)
        return d if v is null else JSON.parse(v)
    except Exception as e:
        return d
def lsSet(k, v):
    try:
        localStorage.setItem(k, JSON.stringify(v))
        return True
    except Exception as e:
        return False
def save():
    try:
        if typeof(autoSaveCanvasContent) == "function":
            autoSaveCanvasContent()
    except Exception as e:
        pass
def dialog(title, body, buttons, opts):
    return OS.dialog(title, body, buttons, opts) if OS else Promise.resolve(None)
# ---------- Styles ----------
css = document.createElement("style")
css.textContent = [".wo-toc{margin:10px 0 16px;padding:14px 18px;border:1px solid rgba(2,132,199,.35);border-radius:10px;background:linear-gradient(180deg,rgba(240,249,255,.85),rgba(224,242,254,.55));user-select:none}", ".wo-toc-head{display:flex;align-items:center;gap:10px;margin-bottom:6px}", ".wo-toc-title{font-weight:800;font-size:1.15em;color:#075985}", ".wo-toc-btn{font:inherit;font-size:11px;font-weight:700;padding:3px 10px;border-radius:999px;border:1px solid rgba(2,132,199,.5);background:#fff;color:#0369a1;cursor:pointer}", ".wo-toc-list{list-style:none;margin:0;padding:0}", ".wo-toc-list li{margin:2px 0}", ".wo-toc-list a{display:flex;align-items:baseline;gap:6px;color:inherit;text-decoration:none;cursor:pointer}", ".wo-toc-list a:hover .wo-toc-t{text-decoration:underline}", ".wo-toc-l1{font-weight:700}.wo-toc-l2{padding-left:1.4em}.wo-toc-l3{padding-left:2.8em;font-size:.95em}", ".wo-toc-dots{flex:1;border-bottom:1px dotted rgba(15,23,42,.35);transform:translateY(-.25em)}", ".wo-toc-p{font-variant-numeric:tabular-nums;color:#475569}", ".wo-toc-empty{margin:0;color:#64748b;font-style:italic}", ".wo-fn-ref{font-size:.7em;font-weight:800;color:#0369a1;cursor:pointer;padding:0 1px;user-select:none}", ".wo-fn-ref:hover{text-decoration:underline}", ".wo-footnotes{margin-top:28px;padding-top:10px;border-top:1px solid rgba(15,23,42,.25);font-size:.9em;user-select:none}", ".wo-fn-head{font-weight:800;color:#334155;margin-bottom:4px}", ".wo-fn-list{margin:0;padding-left:1.6em}", ".wo-fn-list li{margin:3px 0}", ".wo-fn-text{outline:none;user-select:text;min-width:2em;display:inline-block}", ".wo-fn-text:empty::before{content:\"Type the note…\";color:#94a3b8}", ".wo-fn-back{font:inherit;font-size:.85em;border:0;background:none;color:#0369a1;cursor:pointer;padding:0 4px}", ".wo-fn-flash{animation:woFlash 1s ease}", "@keyframes woFlash{0%{background:rgba(250,204,21,.6)}100%{background:transparent}}", ".wo-merge{display:inline-block;padding:0 6px;margin:0 1px;border-radius:6px;background:linear-gradient(180deg,#ede9fe,#ddd6fe);color:#5b21b6;font-weight:700;border:1px solid #c4b5fd;user-select:none;white-space:nowrap}", ".wo-merge.wo-merge-live{background:linear-gradient(180deg,#dcfce7,#bbf7d0);color:#166534;border-color:#86efac}", "::highlight(wo-long){background-color:rgba(251,191,36,.38)}", ".wo-goal{display:inline-flex;align-items:center;gap:6px}", ".wo-goal-bar{display:inline-block;width:60px;height:7px;border-radius:999px;background:rgba(148,163,184,.35);overflow:hidden;vertical-align:middle}", ".wo-goal-bar i{display:block;height:100%;background:linear-gradient(90deg,#38bdf8,#22c55e);border-radius:999px}", ".wo-rd td{padding:3px 10px 3px 0}.wo-rd td+td{font-weight:700}", ".wo-rd-long{margin:6px 0 0;padding-left:18px;font-size:12px;color:#475569}", ".wo-vh{max-height:46vh;overflow:auto;display:flex;flex-direction:column;gap:6px}", ".wo-vh-row{display:flex;align-items:center;gap:8px;padding:7px 10px;border:1px solid rgba(148,163,184,.4);border-radius:8px}", ".wo-vh-name{flex:1;min-width:0;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;font-weight:700}", ".wo-vh-meta{font-size:11px;color:#64748b;white-space:nowrap}", ".wo-mini{font:inherit;font-size:11px;font-weight:700;padding:3px 9px;border-radius:999px;border:1px solid rgba(2,132,199,.45);background:#fff;color:#0369a1;cursor:pointer}", ".wo-mini.danger{color:#b91c1c;border-color:rgba(220,38,38,.45)}", ".wo-vh-frame{width:100%;height:46vh;border:1px solid rgba(148,163,184,.5);border-radius:8px;background:#fff}", ".wo-mm-fields{display:flex;flex-wrap:wrap;gap:6px;margin:6px 0}", ".wo-mm-nav{display:flex;align-items:center;gap:8px;margin-top:8px}"].join("\n")
document.head.appendChild(css)
# ---------- Where the caret was (ribbon clicks steal focus) ----------
lastRange = None
def on_selectionchange():
    s = window.getSelection()
    if s and s.rangeCount and ed.contains(s.anchorNode):
        lastRange = s.getRangeAt(0).cloneRange()
document.addEventListener("selectionchange", on_selectionchange)
def restoreCaret():
    if not lastRange or not ed.contains(lastRange.startContainer):
        return False
    host = lastRange.startContainer if lastRange.startContainer.nodeType == 1 else lastRange.startContainer.parentNode
    if host and host.closest and host.closest(".wo-toc, .wo-footnotes"):
        return False
    # (not inside the contents box or the notes)
    box = host.closest("[contenteditable=\"true\"]") if host and host.closest else None
    if box:
        try:
            box.focus({"preventScroll": True})
        except Exception as e:
            pass
    s = window.getSelection()
    s.removeAllRanges()
    s.addRange(lastRange)
    return True
def caretLine():
    n = lastRange.startContainer if lastRange and ed.contains(lastRange.startContainer) else None
    if not n:
        return None
    if window.KdBlockEditor and window.KdBlockEditor.blockOf:
        return window.KdBlockEditor.blockOf(n)
    el = n if n.nodeType == 1 else n.parentNode
    while el and el.parentNode != ed:
        el = el.parentNode
    return el
def freshLine():
    d = document.createElement("div")
    d.setAttribute("contenteditable", "true")
    d.innerHTML = "<br>"
    return d
def insertBlock(node):
    line = caretLine()
    notes = ed.querySelector(".wo-footnotes")
    if line and line.parentNode:
        (line.closest("ul, ol") if line.tagName == "LI" else line).after(node)
    elif notes:
        notes.before(node)
    else:
        ed.appendChild(node)
    if not node.nextElementSibling or node.nextElementSibling.classList.contains("wo-footnotes"):
        node.after(freshLine())
def pageOf(el):
    try:
        return window.WriteoutPages.pageOf(el) if window.WriteoutPages and window.WriteoutPages.pageOf else 1
    except Exception as e:
        return 1
# ================= Table of Contents =================
def headings():
    def call_fn_h(h):
        return not h.closest(".wo-toc, .wo-footnotes")
    return [].filter.call(ed.querySelectorAll("h1, h2, h3"), call_fn_h)
def tocList():
    hs = headings()
    if not hs.length:
        return "<p class=\"wo-toc-empty\">No headings yet! Make some lines Heading 1, 2 or 3, and they show up here!</p>"
    def map_h(h):
        if not h.id:
            h.id = "wo-h-" + rid()
        return "<li class=\"wo-toc-l" + h.tagName.charAt(1) + "\"><a data-wo-jump=\"" + esc(h.id) + "\"><span class=\"wo-toc-t\">" + esc(h.textContent.trim() or "(untitled)") + "</span><span class=\"wo-toc-dots\"></span><span class=\"wo-toc-p\">" + pageOf(h) + "</span></a></li>"
    return "<ol class=\"wo-toc-list\">" + hs.map(map_h).join("") + "</ol>"
def updateTOCs(quiet):
    tocs = ed.querySelectorAll(".wo-toc")
    if not tocs.length:
        if not quiet:
            toast("There is no table of contents yet: Insert one from References!")
        return
    list = tocList()
    changed = False
    def each_t(t):
        body = t.querySelector(".wo-toc-body")
        if body and body.innerHTML != list:
            body.innerHTML = list
            changed = True
    tocs.forEach(each_t)
    if changed:
        save()
    if not quiet:
        toast("Table of contents updated!")
def insertTOC():
    box = document.createElement("div")
    box.className = "wo-toc"
    box.setAttribute("contenteditable", "false")
    box.innerHTML = "<div class=\"wo-toc-head\"><span class=\"wo-toc-title\">Contents</span><button type=\"button\" class=\"wo-toc-btn\" data-wo-toc-update>↻ Update</button></div><div class=\"wo-toc-body\"></div>"
    insertBlock(box)
    box.querySelector(".wo-toc-body").innerHTML = tocList()
    save()
    toast("Table of contents added! It updates as you write, and the page numbers follow Pages view!")
# ================= Footnotes =================
def notesBox(make):
    sec = ed.querySelector(".wo-footnotes")
    if not sec and make:
        sec = document.createElement("div")
        sec.className = "wo-footnotes"
        sec.setAttribute("contenteditable", "false")
        sec.innerHTML = "<div class=\"wo-fn-head\">Notes</div><ol class=\"wo-fn-list\"></ol>"
        ed.appendChild(sec)
    return sec
def renumber():
    refs = [].slice.call(ed.querySelectorAll(".wo-fn-ref"))
    sec = notesBox(False)
    if not refs.length:
        if sec:
            sec.remove()
            save()
        return
    list = notesBox(True).querySelector(".wo-fn-list")
    changed = False
    def each_r(r, i):
        n = String(i + 1)
        if r.textContent != n:
            r.textContent = n
            changed = True
        li = list.querySelector("li[data-fn=\"" + r.getAttribute("data-fn") + "\"]")
        if not li:
            li = noteItem(r.getAttribute("data-fn"))
            changed = True
        if list.children[i] != li:
            list.insertBefore(li, list.children[i] or None)
            changed = True
    refs.forEach(each_r)
    def each_li(li):
        if not ed.querySelector(".wo-fn-ref[data-fn=\"" + li.getAttribute("data-fn") + "\"]"):
            li.remove()
            changed = True
    [].slice.call(list.children).forEach(each_li)
    sec2 = notesBox(False)
    if sec2 and sec2 != ed.lastElementChild:
        ed.appendChild(sec2)
        changed = True
    # (the notes always stay at the very end)
    if changed:
        save()
def noteItem(id):
    li = document.createElement("li")
    li.setAttribute("data-fn", id)
    li.innerHTML = "<span class=\"wo-fn-text\" contenteditable=\"true\" spellcheck=\"true\"></span><button type=\"button\" class=\"wo-fn-back\" title=\"Back to the text\">↩</button>"
    return li
def insertFootnote():
    if not restoreCaret():
        toast("Click in your text where the note should go, then Insert Footnote!")
        return
    id = "fn" + rid()
    sup = document.createElement("sup")
    sup.className = "wo-fn-ref"
    sup.setAttribute("contenteditable", "false")
    sup.setAttribute("data-fn", id)
    sup.title = "Footnote"
    sup.textContent = "*"
    if typeof(fmtInsertNodeAtCaret) != "function" or not fmtInsertNodeAtCaret(sup):
        toast("Click in your text first!")
        return
    notesBox(True).querySelector(".wo-fn-list").appendChild(noteItem(id))
    renumber()
    txt = ed.querySelector(".wo-footnotes li[data-fn=\"" + id + "\"] .wo-fn-text")
    if txt:
        txt.focus()
        txt.scrollIntoView({"block": "center", "behavior": "smooth"})
    toast("Footnote added! Type the note at the end of the document!")
# ================= Clicks inside the document =================
def on_click(e):
    t = e.target
    jump = t.closest and t.closest("[data-wo-jump]")
    if jump:
        e.preventDefault()
        const h = document.getElementById(jump.getAttribute("data-wo-jump"))
        if h:
            h.scrollIntoView({"block": "start", "behavior": "smooth"})
            flash(h)
        return
    if t.closest and t.closest("[data-wo-toc-update]"):
        e.preventDefault()
        updateTOCs(False)
        return
    ref = t.closest and t.closest(".wo-fn-ref")
    if ref:
        const txt = ed.querySelector(".wo-footnotes li[data-fn=\"" + ref.getAttribute("data-fn") + "\"] .wo-fn-text")
        if txt:
            txt.scrollIntoView({"block": "center", "behavior": "smooth"})
            txt.focus()
            flash(txt.parentNode)
        return
    back = t.closest and t.closest(".wo-fn-back")
    if back:
        const li = back.closest("li")
        const r = li and ed.querySelector(".wo-fn-ref[data-fn=\"" + li.getAttribute("data-fn") + "\"]")
        if r:
            r.scrollIntoView({"block": "center", "behavior": "smooth"})
            flash(r)
ed.addEventListener("click", on_click)
def flash(el):
    el.classList.remove("wo-fn-flash")
    void el.offsetWidth
    el.classList.add("wo-fn-flash")
# note text is typed in its own little box: keep the main editor's keys out of it, and save as it changes
def on_keydown(e):
    if e.target.classList and e.target.classList.contains("wo-fn-text"):
        e.stopPropagation()
        if e.key == "Enter":
            e.preventDefault()
ed.addEventListener("keydown", on_keydown, True)
def on_input(e):
    if e.target.classList and e.target.classList.contains("wo-fn-text"):
        save()
ed.addEventListener("input", on_input)
# ================= Readability + Word goal =================
def plainText():
    c = ed.cloneNode(True)
    def each_x(x):
        x.remove()
    c.querySelectorAll(".wo-toc, .wo-footnotes, .wo-fn-ref").forEach(each_x)
    def each_x_2(x):
        x.append("\n")
    c.querySelectorAll("div, p, h1, h2, h3, li, blockquote, pre, br").forEach(each_x_2)
    return c.textContent
WORD = regex(r"[\p{L}\p{N}][\p{L}\p{N}'’-]*", "gu")
def syllables(w):
    w = w.toLowerCase().replace(regex(r"[^a-z]", "g"), "")
    if not w:
        return 0
    if w.length <= 3:
        return 1
    w = w.replace(regex(r"(?:[^laeiouy]es|ed|[^laeiouy]e)$", ""), "").replace(regex(r"^y", ""), "")
    m = w.match(regex(r"[aeiouy]{1,2}", "g"))
    return Math.max(1, m.length if m else 1)
def sentencesOf(text):
    def map_s(s):
        return s.trim()
    def keep_s(s):
        return (s.match(WORD) or []).length
    return (text.match(regex(r"[^.!?\n]+[.!?]*", "g")) or []).map(map_s).filter(keep_s)
def analyze():
    text = plainText()
    words = text.match(WORD) or []
    sents = sentencesOf(text)
    def reduce_t(t, w):
        return t + syllables(w)
    syl = words.reduce(reduce_t, 0)
    W = words.length
    S = Math.max(1, sents.length)
    ease = 206.835 - 1.015 * (W / S) - 84.6 * (syl / W) if W else 0
    grade = 0.39 * (W / S) + 11.8 * (syl / W) - 15.59 if W else 0
    def map_s_2(s):
        return {"s": s, "n": (s.match(WORD) or []).length}
    def keep_x(x):
        return x.n > 25
    def compare_a(a, b):
        return b.n - a.n
    long = sents.map(map_s_2).filter(keep_x).sort(compare_a)
    return {"words": W, "sentences": sents.length, "syllables": syl, "ease": ease, "grade": grade, "long": long}
def easeLabel(e):
    return "Very easy" if e >= 90 else ("Easy" if e >= 80 else ("Fairly easy" if e >= 70 else ("Plain English" if e >= 60 else ("Fairly hard" if e >= 50 else ("Hard" if e >= 30 else "Very hard")))))
def mins(w, wpm):
    m = w / wpm
    return Math.max(1, Math.round(m * 60)) + " sec" if m < 1 else Math.round(m) + " min"
def readability():
    a = analyze()
    if not a.words:
        toast("Write a few sentences first!")
        return
    def row(k, v):
        return "<tr><td>" + k + "</td><td>" + v + "</td></tr>"
    def map_x(x):
        return "<li>" + esc(x.s.slice(0, 110)) + ("…" if x.s.length > 110 else "") + " <b>(" + x.n + ")</b></li>"
    html = "<table class=\"wo-rd\">" + row("Reading ease", Math.round(a.ease) + " · " + easeLabel(a.ease)) + row("School grade", Math.max(1, Math.round(a.grade)) + "") + row("Words", a.words.toLocaleString()) + row("Sentences", a.sentences.toLocaleString()) + row("Words per sentence", (a.words / Math.max(1, a.sentences)).toFixed(1)) + row("Reading time", mins(a.words, 230)) + row("Speaking time", mins(a.words, 130)) + "</table>" + ("<p style=\"margin:10px 0 0;font-weight:700\">" + a.long.length + " long sentence" + ("" if a.long.length == 1 else "s") + " (over 25 words):</p><ol class=\"wo-rd-long\">" + a.long.slice(0, 5).map(map_x).join("") + "</ol>" if a.long.length else "<p style=\"margin:10px 0 0\">No sentence is over 25 words. Nice and clear!</p>")
    def fn_2():
        setLong(not prefs.long)
        return True
    dialog("Readability", html, [{"label": "Stop marking long sentences" if prefs.long else "Mark long sentences", "value": fn_2}, {"label": "OK", "value": True, "primary": True}])
# Long sentences are marked with the CSS Highlight API, so nothing is written into the document
prefs = Object.assign({"long": False, "goal": 0}, lsGet("writeout_pro_prefs", {}))
def savePrefs():
    lsSet("writeout_pro_prefs", prefs)
def setLong(on):
    prefs.long = not not on
    savePrefs()
    markLong()
    toast("Long sentences are marked in yellow!" if on else "Long sentence marks are off!")
def markLong():
    if not window.CSS or not CSS.highlights or typeof(Highlight) == "undefined":
        return
    if not prefs.long:
        CSS.highlights.delete("wo-long")
        return
    ranges = []
    def each_line(line):
        if line.closest(".wo-toc, .wo-footnotes"):
            return
        nodes = []
        starts = []
        all = ""
        def fn_n(n):
            x = n.parentNode.closest(".wo-fn-ref, [contenteditable=\"false\"]")
            return NodeFilter.FILTER_REJECT if x and line.contains(x) else NodeFilter.FILTER_ACCEPT
        w = document.createTreeWalker(line, NodeFilter.SHOW_TEXT, {"acceptNode": fn_n})
        let n
        while (n := w.nextNode()):
            nodes.push(n)
            starts.push(all.length)
            all += n.nodeValue
        if not nodes.length:
            return
        re = regex(r"[^.!?]+[.!?]*", "g")
        let m
        while (m := re.exec(all)):
            if (m[0].match(WORD) or []).length <= 25:
                continue
            const s0 = m.index + (m[0].length - m[0].replace(regex(r"^\s+", ""), "").length)
            const s1 = m.index + m[0].replace(regex(r"\s+$", ""), "").length
            def fn_pos(pos):
                cfor let i = nodes.length - 1; i >= 0; i -= 1:
                    if starts[i] <= pos:
                        return [nodes[i], Math.min(nodes[i].nodeValue.length, pos - starts[i])]
                return [nodes[0], 0]
            const at = fn_pos
            const r = document.createRange()
            const a = at(s0)
            const b = at(s1)
            try:
                r.setStart(a[0], a[1])
                r.setEnd(b[0], b[1])
                ranges.push(r)
            except Exception as e:
                pass
    ed.querySelectorAll("[contenteditable=\"true\"]").forEach(each_line)
    CSS.highlights.set("wo-long", new Highlight(*ranges))
def setGoal():
    box = document.createElement("div")
    box.innerHTML = "<label class=\"os-field\"><span>Word goal for this document (0 = no goal)</span><input class=\"os-dlg-input\" id=\"wo-goal-n\" type=\"number\" min=\"0\" step=\"50\"></label>"
    box.querySelector("#wo-goal-n").value = prefs.goal or 1000
    def fn_b(b):
        return Math.max(0, Math.round(Number(b.querySelector("#wo-goal-n").value) or 0))
    def then_v(v):
        if v is null or v == undefined:
            return
        prefs.goal = v
        savePrefs()
        toast("Goal set: " + v.toLocaleString() + " words! Watch the progress bar at the bottom!" if v else "Word goal turned off!")
        try:
            if OS and OS.sync:
                OS.sync()
        except Exception as e:
            pass
    dialog("Word Goal", box, [{"label": "Cancel", "value": None}, {"label": "Set Goal", "primary": True, "value": fn_b}]).then(then_v)
goalWords = 0
goalAt = 0
def goalStatus():
    if not prefs.goal:
        return ""
    if Date.now() - goalAt > 800:
        goalWords = (plainText().match(WORD) or []).length
        goalAt = Date.now()
    pct = Math.min(100, Math.round(goalWords / prefs.goal * 100))
    return "<span class=\"wo-goal\" title=\"Word goal\">🎯 <span class=\"wo-goal-bar\"><i style=\"width:" + pct + "%\"></i></span> " + goalWords.toLocaleString() + " / " + prefs.goal.toLocaleString() + (" ✓" if pct >= 100 else "") + "</span>"
# ================= Version History =================
VKEY = "writeout_versions_v1"
def tabKey():
    try:
        const t = kdActiveTab() if typeof(kdActiveTab) == "function" else None
        return String(t.id) if t else "doc"
    except Exception as e:
        return "doc"
def versions():
    return lsGet(VKEY, [])
def keepVersion(name, quiet):
    html = ed.innerHTML
    if html.length > 1500000:
        toast("This document is too big to keep versions of here (over 1.5 MB)!")
        return False
    list = versions()
    list.unshift({"id": rid(), "tab": tabKey(), "name": String(name or "").trim().slice(0, 80) or "Version", "at": Date.now(), "words": (plainText().match(WORD) or []).length, "html": html})
    def keep_v(v):
        return v.tab == tabKey()
    mine = list.filter(keep_v)
    def keep_v_2(v):
        return v.tab != tabKey() or mine.indexOf(v) < 25
    trimmed = list.filter(keep_v_2)
    ok = lsSet(VKEY, trimmed)
    while not ok and trimmed.length > 1:
        trimmed.pop()
        ok = lsSet(VKEY, trimmed)
    # (browser storage full: drop the oldest)
    if not quiet:
        toast("Version saved! Find it in Version History!" if ok else "Could not save the version (browser storage is full)!")
    return ok
def saveVersion():
    box = document.createElement("div")
    box.innerHTML = "<label class=\"os-field\"><span>Name this version</span><input class=\"os-dlg-input\" id=\"wo-ver-name\" spellcheck=\"false\"></label>"
    box.querySelector("#wo-ver-name").value = "Version of " + new Date().toLocaleString()
    def fn_b_2(b):
        return b.querySelector("#wo-ver-name").value
    def then_n(n):
        if n is not null and n != undefined:
            keepVersion(n)
    dialog("Save Version", box, [{"label": "Cancel", "value": None}, {"label": "Save", "primary": True, "value": fn_b_2}]).then(then_n)
def history():
    box = document.createElement("div")
    def draw():
        def keep_v_3(v):
            return v.tab == tabKey()
        mine = versions().filter(keep_v_3)
        if not mine.length:
            box.innerHTML = "<p class=\"os-dlg-text\">No versions of this page yet! Use Save Version to keep a copy you can come back to!</p>"
            return
        def map_v(v):
            return "<div class=\"wo-vh-row\" data-id=\"" + v.id + "\"><span class=\"wo-vh-name\" title=\"" + esc(v.name) + "\">" + esc(v.name) + "</span><span class=\"wo-vh-meta\">" + new Date(v.at).toLocaleString() + " · " + v.words.toLocaleString() + " words</span><button type=\"button\" class=\"wo-mini\" data-a=\"view\">Preview</button><button type=\"button\" class=\"wo-mini\" data-a=\"restore\">Restore</button><button type=\"button\" class=\"wo-mini danger\" data-a=\"del\">Delete</button></div>"
        box.innerHTML = "<div class=\"wo-vh\">" + mine.map(map_v).join("") + "</div>"
    draw()
    def on_click_2(e):
        b = e.target.closest and e.target.closest("[data-a]")
        if not b:
            return
        id = b.closest("[data-id]").getAttribute("data-id")
        def find_x(x):
            return x.id == id
        v = versions().find(find_x)
        if not v:
            return
        act = b.getAttribute("data-a")
        if act == "view":
            const f = document.createElement("iframe")
            f.className = "wo-vh-frame"
            f.setAttribute("sandbox", "")
            # (a frozen picture of the version: nothing in it can run)
            f.srcdoc = "<!doctype html><meta charset=\"utf-8\"><body style=\"font-family:system-ui,sans-serif;padding:18px;line-height:1.6\">" + v.html + "</body>"
            dialog("Preview: " + v.name, f, [{"label": "Close", "value": None, "primary": True}], {"cls": "wo-vh-dlg"})
        elif act == "restore":
            if b.getAttribute("data-sure") != "1":
                b.setAttribute("data-sure", "1")
                b.textContent = "Sure? Click again"
                return
            keepVersion("Before restoring \"" + v.name + "\"", True)
            # (so the restore itself can be undone)
            ed.innerHTML = v.html
            ed.dispatchEvent(new Event("input", {"bubbles": True}))
            save()
            renumber()
            updateTOCs(True)
            markLong()
            toast("Restored \"" + v.name + "\"! Your previous text was saved as a version too!")
            draw()
        elif act == "del":
            if b.getAttribute("data-sure") != "1":
                b.setAttribute("data-sure", "1")
                b.textContent = "Sure?"
                return
            def keep_x_2(x):
                return x.id != id
            lsSet(VKEY, versions().filter(keep_x_2))
            draw()
    box.addEventListener("click", on_click_2)
    dialog("Version History", box, [{"label": "Close", "value": None, "primary": True}])
# ================= Mail Merge (Mainkey .kb, CSV or JSON) =================
MKEY = "writeout_merge_data"
merge = lsGet(MKEY, None)
# { name, fields: [ids], records: [{...}] }
mergeAt = 0
mergeLive = False
def csvParse(text):
    rows = []
    row = []
    cell = ""
    q = False
    cfor let i = 0; i < text.length; i += 1:
        const c = text[i]
        if q:
            if c == "\"":
                if text[i + 1] == "\"":
                    cell += "\""
                    i += 1
                else:
                    q = False
            else:
                cell += c
        elif c == "\"":
            q = True
        elif c == ",":
            row.push(cell)
            cell = ""
        elif c == "\n" or c == "\r":
            if c == "\r" and text[i + 1] == "\n":
                i += 1
            row.push(cell)
            rows.push(row)
            row = []
            cell = ""
        else:
            cell += c
    if cell or row.length:
        row.push(cell)
        rows.push(row)
    def map_h_2(h):
        return h.trim()
    head = (rows.shift() or []).map(map_h_2)
    def keep_r(r):
        def any_x(x):
            return x.trim()
        return r.some(any_x)
    def map_r(r):
        o = {}
        def each_h(h, i):
            o[h] = r[i] if r[i] != undefined else ""
        head.forEach(each_h)
        return o
    return {"fields": head, "records": rows.filter(keep_r).map(map_r)}
def loadMainkey():
    if window.Mainkey and window.Mainkey.parse:
        return Promise.resolve(window.Mainkey)
    def fn_res(res, rej):
        s = document.createElement("script")
        s.src = "../mainkey/live/mainkey-live.js"
        def fn_3():
            res(window.Mainkey) if window.Mainkey else rej(new Error("no Mainkey"))
        s.onload = fn_3
        def fn_4():
            rej(new Error("Could not load the Mainkey reader"))
        s.onerror = fn_4
        document.head.appendChild(s)
    return new Promise(fn_res)
def readData(file):
    def then_text(text):
        name = file.name or "data"
        if regex(r"\.csv$", "i").test(name):
            return csvParse(text.replace(regex(r"^﻿", ""), ""))
        if regex(r"\.json$", "i").test(name):
            const j = JSON.parse(text)
            const recs = j if Array.isArray(j) else (j.records if j and Array.isArray(j.records) else None)
            if not recs:
                raise new Error("That JSON needs a list of records!")
            def map_f(f):
                return f.id or f
            const fields = j.fields.map(map_f) if j.fields else Object.keys(recs[0] or {})
            return {"fields": fields, "records": recs}
        # .kb (Mainkey): YAML or JSON with fields + records
        def then_M(M):
            return M.parse(text)
        def then_db(db):
            def map_f_2(f):
                return f.id
            def map_f_3(f):
                return f.name
            return {"fields": db.fields.map(map_f_2), "labels": db.fields.map(map_f_3), "records": db.records}
        return loadMainkey().then(then_M).then(then_db)
    def then_d(d):
        def keep_f(f):
            return f and f != "id"
        fields = (d.fields or []).filter(keep_f).map(String)
        if not fields.length or not d.records.length:
            raise new Error("No fields or records found in that file!")
        def map_r_2(r):
            o = {}
            def each_f(f):
                o[f] = "" if r[f] == undefined or r[f] is null else String(r[f])
            fields.forEach(each_f)
            return o
        return {"name": file.name, "fields": fields, "records": d.records.slice(0, 5000).map(map_r_2)}
    return file.text().then(then_text).then(then_d)
def chip(field):
    s = document.createElement("span")
    s.className = "wo-merge"
    s.setAttribute("contenteditable", "false")
    s.setAttribute("data-field", field)
    s.textContent = "«" + field + "»"
    return s
def insertField(field):
    if not restoreCaret():
        toast("Click in your text where the field should go first!")
        return
    if typeof(fmtInsertNodeAtCaret) == "function" and fmtInsertNodeAtCaret(chip(field)):
        paintFields()
        save()
        toast("«" + field + "» added!")
def paintFields():
    rec = merge and merge.records[mergeAt]
    def each_c(c):
        f = c.getAttribute("data-field")
        live = mergeLive and rec and Object.prototype.hasOwnProperty.call(rec, f)
        c.textContent = rec[f] or "—" if live else "«" + f + "»"
        c.classList.toggle("wo-merge-live", not not live)
    ed.querySelectorAll(".wo-merge").forEach(each_c)
def mergedHTML():
    base = ed.cloneNode(True)
    def each_b(b):
        b.remove()
    base.querySelectorAll(".wo-toc-btn").forEach(each_b)
    def each_x_3(x):
        x.removeAttribute("contenteditable")
    base.querySelectorAll("[contenteditable]").forEach(each_x_3)
    def map_rec(rec, i):
        c = base.cloneNode(True)
        def each_m(m):
            m.replaceWith(document.createTextNode(rec[m.getAttribute("data-field")] or ""))
        c.querySelectorAll(".wo-merge").forEach(each_m)
        return "<section class=\"wo-copy\"" + (" style=\"page-break-after:always;break-after:page\"" if i < merge.records.length - 1 else "") + ">" + c.innerHTML + "</section>"
    return merge.records.map(map_rec).join("\n")
def mergedPage():
    return "<!doctype html><html><head><meta charset=\"utf-8\"><title>Mail merge</title><style>body{font-family:system-ui,-apple-system,\"Segoe UI\",sans-serif;line-height:1.6;max-width:760px;margin:24px auto;padding:0 20px}" + css.textContent.replace(regex(r"::highlight[^}]*\}", "g"), "") + "</style></head><body>" + mergedHTML() + "</body></html>"
def mailMerge():
    box = document.createElement("div")
    def draw():
        n = (ed.querySelectorAll(".wo-merge") or []).length
        def map_f_4(f):
            return "<button type=\"button\" class=\"wo-mini\" data-f=\"" + esc(f) + "\">«" + esc(f) + "»</button>"
        box.innerHTML = "<p class=\"os-dlg-text\" style=\"margin-top:0\">Write your letter once, put <b>«fields»</b> where names and details go, then make one copy per record. Data can be a <b>Mainkey database (.kb)</b>, a <b>CSV</b> or <b>JSON</b> file!</p>" + "<label class=\"wo-mini\" style=\"display:inline-block\">📂 Load data<input type=\"file\" accept=\".kb,.csv,.json,.yaml,.yml\" hidden id=\"wo-mm-file\"></label> " + ("<span style=\"font-size:12px\">" + esc(merge.name) + ": <b>" + merge.records.length + "</b> records</span>" if merge else "<span style=\"font-size:12px;color:#64748b\">No data loaded yet!</span>") + ("<p style=\"margin:10px 0 0;font-weight:700\">Insert a field at the caret:</p><div class=\"wo-mm-fields\">" + merge.fields.map(map_f_4).join("") + "</div>" + "<div class=\"wo-mm-nav\"><label style=\"font-size:12px;display:flex;gap:6px;align-items:center\"><input type=\"checkbox\" id=\"wo-mm-live\"" + (" checked" if mergeLive else "") + "> Preview with data</label><button type=\"button\" class=\"wo-mini\" data-nav=\"-1\">◀</button><span style=\"font-size:12px\">Record " + (mergeAt + 1) + " of " + merge.records.length + "</span><button type=\"button\" class=\"wo-mini\" data-nav=\"1\">▶</button></div>" + "<p style=\"font-size:12px;color:#64748b;margin:8px 0 0\">" + n + " field" + ("" if n == 1 else "s") + " in the document.</p>" if merge else "")
        fi = box.querySelector("#wo-mm-file")
        if fi:
            def on_change():
                f = fi.files and fi.files[0]
                if not f:
                    return
                def then_d_2(d):
                    merge = d
                    mergeAt = 0
                    if not lsSet(MKEY, d):
                        toast("Loaded! (It is too big to remember after a reload.)")
                    else:
                        toast("Loaded " + d.records.length + " records!")
                    draw()
                    paintFields()
                def on_error(e):
                    toast(String(e and e.message or e))
                readData(f).then(then_d_2).catch(on_error)
            fi.addEventListener("change", on_change)
        lv = box.querySelector("#wo-mm-live")
        if lv:
            def on_change_2():
                mergeLive = lv.checked
                paintFields()
            lv.addEventListener("change", on_change_2)
    draw()
    def on_click_3(e):
        f = e.target.closest and e.target.closest("[data-f]")
        if f:
            insertField(f.getAttribute("data-f"))
            draw()
            return
        nv = e.target.closest and e.target.closest("[data-nav]")
        if nv and merge:
            mergeAt = (mergeAt + Number(nv.getAttribute("data-nav")) + merge.records.length) % merge.records.length
            mergeLive = True
            paintFields()
            draw()
    box.addEventListener("click", on_click_3)
    def fn_5():
        if not merge:
            toast("Load some data first!")
            return
        blob = new Blob([mergedPage()], {"type": "text/html"})
        a = document.createElement("a")
        a.href = URL.createObjectURL(blob)
        a.download = "mail-merge.html"
        document.body.appendChild(a)
        a.click()
        def later():
            URL.revokeObjectURL(a.href)
            a.remove()
        setTimeout(later, 1000)
        toast(merge.records.length + " copies downloaded as one HTML file (one per page when printed)!")
    def fn_6():
        if not merge:
            toast("Load some data first!")
            return
        w = window.open("", "_blank")
        if not w:
            toast("Allow pop-ups to print!")
            return
        w.document.open()
        w.document.write(mergedPage())
        w.document.close()
        def later_2():
            try:
                w.focus()
                w.print()
            except Exception as er:
                pass
        setTimeout(later_2, 300)
    def then_2():
        mergeLive = False
        paintFields()
    dialog("Mail Merge", box, [{"label": "Download merged copies", "keep": True, "value": fn_5}, {"label": "Print all copies", "keep": True, "value": fn_6}, {"label": "Done", "value": None, "primary": True}]).then(then_2)
def fieldMenu():
    if not merge:
        return [{"label": "Load data in Mail Merge first", "icon": "folder", "run": mailMerge}]
    def map_f_5(f):
        def fn_7():
            insertField(f)
        return {"label": "«" + f + "»", "run": fn_7}
    return merge.fields.map(map_f_5)
# ---------- Keep things fresh while writing ----------
tq = 0
def on_input_2():
    clearTimeout(tq)
    def later_3():
        renumber()
        if ed.querySelector(".wo-toc"):
            updateTOCs(True)
        markLong()
        paintFields()
    tq = setTimeout(later_3, 700)
ed.addEventListener("input", on_input_2)
def later_4():
    renumber()
    updateTOCs(True)
    markLong()
    paintFields()
setTimeout(later_4, 600)
def fn_8():
    updateTOCs(False)
def fn_9():
    return not not prefs.long
window.WriteoutPro = {"insertTOC": insertTOC, "updateTOCs": fn_8, "insertFootnote": insertFootnote, "readability": readability, "setGoal": setGoal, "goalStatus": goalStatus, "longOn": fn_9, "setLong": setLong, "saveVersion": saveVersion, "history": history, "mailMerge": mailMerge, "fieldMenu": fieldMenu, "analyze": analyze}
