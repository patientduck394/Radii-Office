# radix: js wrap
# =====================================================================
# Writeout Templates! Snippets of Keydown (the same text Source mode shows) that you can save and paste back in.
# Pre-made   Meeting Notes, Weekly Planner, Project Brief, Pros and Cons, Cornell Notes, a Letter, a Recipe... (edit before you paste!)
# Your own   select some of the page (or nothing, for the whole page) and Save as a Template; or write one by hand in the Templates window
# In Source mode a template is typed in at the cursor; in Visual or View mode it is formatted and put in right at the caret (one line lands inside your words, a longer template splits the line around it).
# Your templates live in this browser (localStorage "writeout_templates_v1"). Loaded after writeout-more.js!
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
def save():
    try:
        if typeof(autoSaveCanvasContent) == "function":
            autoSaveCanvasContent()
    except Exception as e:
        pass
def dialog(title, body, buttons, opts):
    return OS.dialog(title, body, buttons, opts) if OS else Promise.resolve(None)
KEY = "writeout_templates_v1"
def mine():
    try:
        const a = JSON.parse(localStorage.getItem(KEY) or "[]")
        def keep_t(t):
            return t and typeof(t.text) == "string"
        return a.filter(keep_t) if Array.isArray(a) else []
    except Exception as e:
        return []
def keep(a):
    try:
        localStorage.setItem(KEY, JSON.stringify(a))
    except Exception as e:
        pass
def uid():
    return Math.random().toString(36).slice(2, 9)
def fn():
    if document.getElementById("wo-tpl-css"):
        return
    st = document.createElement("style")
    st.id = "wo-tpl-css"
    st.textContent = ".os-dlg.wt-dlg{width:min(880px,94vw);max-width:none}.wt-wrap .kd-hl,.wt-wrap .kd-src{padding:12px 14px;font-size:13px;min-height:280px}.wt-wrap .kd-src{overflow:hidden}.wt-wrap .kd-hl{min-height:100%}"
    document.head.appendChild(st)
fn()
# ---------- the pre-made ones (Keydown text) ----------
PRE = [["Meeting Notes", "Work", "# Meeting Notes\n**Date:** \n**Attendees:** \n**Goal:** \n\n## Agenda\n* First topic\n* Second topic\n\n## Notes\n* \n\n## Decisions\n* \n\n## Action items\n| Owner | Task | Due |\n| --- | --- | --- |\n|  |  |  |\n|  |  |  |"], ["Weekly Planner", "Work", "# Week of \n| Day | Focus | To do |\n| --- | --- | --- |\n| Monday |  |  |\n| Tuesday |  |  |\n| Wednesday |  |  |\n| Thursday |  |  |\n| Friday |  |  |\n| Weekend |  |  |"], ["Project Brief", "Work", "# Project Brief\n## Goal\nOne sentence on what this project is for.\n\n## Why it matters\n* \n\n## Who is involved\n* \n\n## Milestones\n| Milestone | Date | Owner |\n| --- | --- | --- |\n|  |  |  |\n\n## Risks\n* \n\n## Next step\n#G#Start here##"], ["Status Report", "Work", "# Status Report\n**Period:** \n\n## Overall\n#G#On track## #O#At risk## #R#Blocked##\n\n## Done this period\n* \n\n## Next period\n* \n\n## Needs help with\n* "], ["Bug Report", "Work", "# Bug Report\n**Summary:** \n**Seen on:** \n**How bad:** #R#Crash## #O#Wrong result## #Y#Annoying##\n\n## Steps to reproduce\n1. \n2. \n3. \n\n## What should happen\n\n## What happens instead\n\n## Notes\n"], ["Pros and Cons", "Thinking", "# Pros and Cons: \n| Pros | Cons |\n| --- | --- |\n|  |  |\n|  |  |\n|  |  |\n\n**Decision:** "], ["Cornell Notes", "Study", "# Cornell Notes\n**Topic:** \n**Date:** \n\n| Cues and questions | Notes |\n| --- | --- |\n|  |  |\n|  |  |\n|  |  |\n\n## Summary\nIn two sentences, what did you learn?"], ["Lesson Plan", "Study", "# Lesson Plan\n**Subject:** \n**Time:** \n\n## Goals\n* \n\n## Materials\n* \n\n## Steps\n| Minutes | Activity |\n| --- | --- |\n| 5 | Warm-up |\n| 20 | Teach |\n| 15 | Practice |\n| 5 | Wrap-up |\n\n## Check for understanding\n* "], ["Formal Letter", "Writing", "Your Name\nYour address\n\nDate\n\nRecipient Name\nTheir address\n\nDear Recipient,\n\nOpen with why you are writing.\n\nGive the details they need.\n\nClose with what you would like to happen next.\n\nSincerely,\nYour Name"], ["Daily Journal", "Writing", "# Journal: \n**Mood:** \n\n## Three good things\n1. \n2. \n3. \n\n## What I learned\n\n## Tomorrow\n* "], ["Recipe", "Home", "# Recipe: \n**Serves:** \n**Time:** \n\n## Ingredients\n* \n* \n* \n\n## Steps\n1. \n2. \n3. \n\n> Tip: "], ["Resume", "Writing", "# Your Name\nEmail | Phone | City\n\n## Summary\nTwo lines on who you are and what you do best.\n\n## Experience\n**Job title**, Company (Year to Year)\n* What you did, with a number\n* What you improved\n\n## Education\n**Degree**, School (Year)\n\n## Skills\n* "], ["Gel Showcase", "Fun", "# Gel showcase\n#R#underline#_ #B#strike#~ #G#box#= #PR#bracket#[ #O#guillemets#> #PK#double#[[\n{bar blue gel}A paragraph with a gel bar in the margin.\n{mark star gold gel}A paragraph with a gel star badge.\nHover the {tip teal rounddash|A rounded dashed underline!}tooltip underline{/tip}, and see {sc}small caps{/sc}, {dots}emphasis dots{/dots} and {dim}dimmed words{/dim}."]]
# (an empty bullet or number would draw as a lone * or 1.: give it a placeholder to type over)
def each_p(p):
    p[2] = p[2].replace(regex(r"^(\*|\d+\.) $", "gm"), "$1 …")
PRE.forEach(each_p)
# ---------- reading the page as Keydown ----------
def sourceOfRange(range):
    box = document.createElement("div")
    box.appendChild(range.cloneContents())
    KN = window.KeydownNext
    try:
        if KN and KN.restore:
            KN.restore(box)
    except Exception as e:
        pass
    # (every line the selection touched is its own box under the Block Editor: one line of text each)
    t = ""
    try:
        t = kdDoc.htmlToText(box.innerHTML)
    except Exception as e:
        t = box.textContent
    return String(t or "").replace(regex(r"​", "g"), "").replace(regex(r"\n{3,}", "g"), "\n\n").trim()
def selectionSource():
    KB = window.KdBlockEditor
    vr = KB and KB.virtualRange and KB.virtualRange()
    if vr:
        return sourceOfRange(vr)
    s = window.getSelection()
    if s.rangeCount and not s.isCollapsed and ed.contains(s.anchorNode):
        return sourceOfRange(s.getRangeAt(0))
    return ""
def wholePageSource():
    try:
        return String(kdDoc.sourceOf(ed) or "").replace(regex(r"​", "g"), "").trim()
    except Exception as e:
        return ""
# ---------- putting a template in ----------
saved = None
def remember():
    s = window.getSelection()
    if s and s.rangeCount and ed.contains(s.getRangeAt(0).commonAncestorContainer):
        saved = s.getRangeAt(0).cloneRange()
async def insertSource(text, opts):
    text = String(text or "")
    if not text.trim():
        return False
    mode = window.KdModes.get() if window.KdModes and window.KdModes.get else "visual"
    if mode == "source":
        const ta = document.querySelector("textarea.kd-src")
        if not ta:
            return False
        ta.focus()
        const at = ta.selectionEnd
        const before = ta.value.slice(0, at)
        const lead = "\n" if before and not regex(r"\n$", "").test(before) else ""
        ta.setRangeText(lead + text + "\n", at, at, "end")
        ta.dispatchEvent(new Event("input", {"bubbles": True}))
        return True
    html = ""
    try:
        html = await kdDoc.toEditorHtml(text)
    except Exception as e:
        toast("That template did not format!")
        return False
    ed.focus()
    KB = window.KdBlockEditor
    ZW = regex(r"​", "g")
    t = document.createElement("template")
    t.innerHTML = html
    frag = t.content
    sel = window.getSelection()
    if saved and ed.contains(saved.startContainer):
        sel.removeAllRanges()
        sel.addRange(saved)
    r = sel.getRangeAt(0) if sel.rangeCount and ed.contains(sel.anchorNode) else None
    def call_fn_n(n):
        return n.nodeType == 1 or n.nodeType == 3 and n.nodeValue.trim()
    blocksIn = Array.prototype.filter.call(frag.childNodes, call_fn_n)
    last = None
    if r:
        let box = r.startContainer.parentElement if r.startContainer.nodeType == 3 else r.startContainer
        while box and box != ed and not (box.parentNode == ed or box.getAttribute and box.getAttribute("contenteditable") == "true" and regex(r"^(DIV|P|H[1-6]|LI|BLOCKQUOTE|PRE)$", "").test(box.tagName)):
            box = box.parentNode
        if box == ed:
            box = None
        const oneLine = not (opts and opts.block) and blocksIn.length == 1 and blocksIn[0].nodeType == 1 and regex(r"^(DIV|P)$", "").test(blocksIn[0].tagName) and not blocksIn[0].querySelector("table,pre,ul,ol,h1,h2,h3,h4,h5,h6,blockquote,hr")
        const inList = box and box.parentNode and regex(r"^(UL|OL)$", "").test(box.parentNode.tagName)
        if box and oneLine:
            # one line of Keydown goes into the words right where the caret is
            if not r.collapsed:
                r.deleteContents()
            const inner = blocksIn[0].innerHTML
            if not document.execCommand("insertHTML", False, inner):
                const tt = document.createElement("template")
                tt.innerHTML = inner
                r.insertNode(tt.content)
            try:
                if window.KeydownNext:
                    window.KeydownNext.apply(ed, {"editing": True})
            except Exception as e:
                pass
            try:
                ed.dispatchEvent(new Event("input", {"bubbles": True}))
            except Exception as e:
                pass
            save()
            return True
        if box and not inList:
            if not r.collapsed:
                r.deleteContents()
            const head = document.createRange()
            head.selectNodeContents(box)
            head.setEnd(r.startContainer, r.startOffset)
            const tail = document.createRange()
            tail.selectNodeContents(box)
            tail.setStart(r.startContainer, r.startOffset)
            def fn_range(range):
                d = range.cloneContents()
                return not d.textContent.replace(ZW, "").trim() and not d.querySelector("img,table,svg,canvas,video,iframe")
            const plain = fn_range
            const atStart = plain(head)
            const atEnd = plain(tail)
            last = frag.lastChild
            const kids = Array.prototype.slice.call(frag.childNodes)
            if atStart and atEnd:
                box.parentNode.replaceChild(frag, box)
            elif atStart:
                box.parentNode.insertBefore(frag, box)
            elif atEnd:
                box.parentNode.insertBefore(frag, box.nextSibling)
            else:
                # caret at the end: right after them
                # caret in the middle: the line splits around the template
                const rest = box.cloneNode(False)
                rest.removeAttribute("id")
                rest.appendChild(tail.extractContents())
                box.parentNode.insertBefore(rest, box.nextSibling)
                box.parentNode.insertBefore(frag, rest)
            last = kids[kids.length - 1] or None
        elif box and inList:
            const list = box.parentNode
            last = frag.lastChild
            list.parentNode.insertBefore(frag, list.nextSibling)
            # (a block cannot sit inside a list: it follows the list)
        else:
            last = frag.lastChild
            ed.appendChild(frag)
    else:
        last = frag.lastChild
        ed.appendChild(frag)
    try:
        if KB and KB.ensureBlocks:
            KB.ensureBlocks()
    except Exception as e:
        pass
    try:
        if window.KeydownNext:
            window.KeydownNext.apply(ed, {"editing": True})
    except Exception as e:
        pass
    # the caret ends up at the end of what was put in
    try:
        if last and last.isConnected:
            const w = document.createTreeWalker(last, NodeFilter.SHOW_TEXT)
            let tn = None
            let n
            while (n := w.nextNode()):
                tn = n
            const nr = document.createRange()
            if tn:
                nr.setStart(tn, tn.nodeValue.length)
            else:
                nr.selectNodeContents(last)
            nr.collapse(True if tn else False)
            sel.removeAllRanges()
            sel.addRange(nr)
    except Exception as e:
        pass
    try:
        ed.dispatchEvent(new Event("input", {"bubbles": True}))
    except Exception as e:
        pass
    save()
    return True
# ---------- saving ----------
async def saveCurrent(defaultText):
    text = defaultText if defaultText != undefined else selectionSource() or wholePageSource()
    if not text:
        toast("There is nothing to save yet!")
        return
    def map_l(l):
        return l.replace(regex(r"^[#>*\-+\s]+", ""), "").trim()
    first = text.split("\n").map(map_l).filter(Boolean)[0] or "My template"
    name = await OS.prompt("Save as a Template", "Name", first.slice(0, 40), "Save") if OS else None
    if not name or not name.trim():
        return
    def keep_t_2(t):
        return t.name != name.trim()
    a = mine().filter(keep_t_2)
    a.push({"id": uid(), "name": name.trim().slice(0, 60), "text": text})
    keep(a)
    toast("Saved! Find it under Insert, then Templates!")
# ---------- the Templates window ----------
async def manager():
    remember()
    cur = {"kind": "pre", "i": 0}
    working = PRE[0][2]
    wrap = document.createElement("div")
    def listHtml():
        cats = []
        def each_p_2(p):
            if cats.indexOf(p[1]) < 0:
                cats.push(p[1])
        PRE.forEach(each_p_2)
        def row(kind, i, name, sub):
            return "<button type=\"button\" class=\"wt-row" + (" on" if cur.kind == kind and cur.i == i else "") + "\" data-k=\"" + kind + "\" data-i=\"" + i + "\" style=\"display:block;width:100%;text-align:left;padding:5px 9px;margin:1px 0;border:1px solid " + ("currentColor" if cur.kind == kind and cur.i == i else "transparent") + ";border-radius:8px;background:transparent;color:inherit;font:inherit;cursor:pointer\">" + esc(name) + ("<small style=\"opacity:.6\"> " + esc(sub) + "</small>" if sub else "") + "</button>"
        m = mine()
        def map_t(t, i):
            return row("mine", i, t.name, "")
        h = "<div style=\"font-weight:800;margin:2px 0 4px\">My templates</div>" + (m.map(map_t).join("") if m.length else "<div style=\"opacity:.6;font-size:12px;padding:2px 9px\">None yet! Save one, or press New.</div>")
        def each_c(c):
            def map_p(p, i):
                return row("pre", i, p[0], "") if p[1] == c else ""
            h += "<div style=\"font-weight:800;margin:10px 0 4px\">" + esc(c) + "</div>" + PRE.map(map_p).join("")
        cats.forEach(each_c)
        return h
    def draw(keepText):
        m = mine()
        name = PRE[cur.i][0] if cur.kind == "pre" else (m[cur.i].name if m[cur.i] else "")
        wrap.innerHTML = "<div style=\"display:grid;grid-template-columns:minmax(150px,34%) 1fr;gap:14px;min-height:340px\">" + "<div id=\"wt-list\" style=\"overflow:auto;max-height:420px;padding-right:6px\">" + listHtml() + "</div>" + "<div style=\"display:flex;flex-direction:column;gap:8px;min-width:0\"><div style=\"display:flex;gap:6px;align-items:center\"><input id=\"wt-name\" class=\"os-dlg-input\" style=\"flex:1\" maxlength=\"60\" placeholder=\"Template name\" spellcheck=\"true\"" + (" readonly" if cur.kind == "pre" else "") + ">" + "<button type=\"button\" class=\"os-dlg-btn\" data-a=\"new\">New</button><button type=\"button\" class=\"os-dlg-btn\" data-a=\"copy\" title=\"Keep a copy in My templates\">" + ("Save a copy" if cur.kind == "pre" else "Save") + "</button>" + ("<button type=\"button\" class=\"os-dlg-btn danger\" data-a=\"del\">Delete</button>" if cur.kind == "mine" else "") + "</div>" + "<div class=\"wt-wrap\" style=\"position:relative;flex:1;min-height:280px;max-height:380px;overflow:auto;border-radius:10px;border:1px solid var(--kc-line,#0f6a7d);background:var(--kc-bg,#06323d)\"><pre class=\"kd-hl\" id=\"wt-hl\" aria-hidden=\"true\"></pre><textarea id=\"wt-text\" class=\"kd-src\" spellcheck=\"false\" aria-label=\"Template (Keydown)\"></textarea></div>" + "<div style=\"display:flex;gap:10px;align-items:center;flex-wrap:wrap;font-size:12px\"><span style=\"opacity:.7;flex:1;min-width:200px\">This is Keydown, the same text Source mode shows. Change it before you insert, if you like!</span><label style=\"display:flex;align-items:center;gap:6px;font-weight:700\">Code theme <select id=\"wt-theme\" class=\"os-dlg-input\" style=\"width:auto;padding:2px 8px\"></select></label></div></div></div>"
        wrap.querySelector("#wt-name").value = name
        ta = wrap.querySelector("#wt-text")
        hl = wrap.querySelector("#wt-hl")
        KM = window.KdModes
        ta.value = keepText if keepText != undefined else working
        # the colored copy (the same highlighter Source mode uses) sits under the see-through box; the box grows with its text so both line up
        def paint():
            try:
                hl.innerHTML = KM.highlight(ta.value) if KM and KM.highlight else esc(ta.value)
            except Exception as e:
                hl.textContent = ta.value
            ta.style.height = "auto"
            ta.style.height = Math.max(280, ta.scrollHeight) + "px"
        def on_input():
            working = ta.value
            paint()
        ta.addEventListener("input", on_input)
        def on_keydown(e):
            if e.key == "Tab":
                e.preventDefault()
                ta.setRangeText("    ", ta.selectionStart, ta.selectionEnd, "end")
                ta.dispatchEvent(new Event("input"))
        ta.addEventListener("keydown", on_keydown)
        setTimeout(paint, 0)
        paint()
        sel = wrap.querySelector("#wt-theme")
        if KM and KM.themes:
            def map_t_2(t):
                return "<option value=\"" + t[0] + "\"" + (" selected" if KM.codeTheme() == t[0] else "") + ">" + t[1] + "</option>"
            sel.innerHTML = KM.themes.map(map_t_2).join("")
            def on_change():
                KM.setCodeTheme(sel.value)
            sel.addEventListener("change", on_change)
        else:
            sel.parentNode.remove()
    working = PRE[0][2]
    draw()
    def on_click(e):
        r = e.target.closest(".wt-row")
        if r:
            cur = {"kind": r.dataset.k, "i": Number(r.dataset.i)}
            working = PRE[cur.i][2] if cur.kind == "pre" else (mine()[cur.i] or {"text": ""}).text
            draw()
            return
        a = e.target.closest("[data-a]")
        if not a:
            return
        act = a.dataset.a
        nm = (wrap.querySelector("#wt-name").value or "").trim()
        if act == "new":
            cur = {"kind": "mine", "i": -1}
            working = ""
            draw("")
            wrap.querySelector("#wt-name").focus()
        elif act == "copy":
            if not working.trim():
                toast("Write something first!")
                return
            const list = mine()
            const name = nm or (PRE[cur.i][0] + " (mine)" if cur.kind == "pre" else "My template")
            def find_index_t(t):
                return t.name == name
            const at = cur.i if cur.kind == "mine" and list[cur.i] else list.findIndex(find_index_t)
            if at >= 0:
                list[at].name = name
                list[at].text = working
            else:
                list.push({"id": uid(), "name": name, "text": working})
            keep(list)
            cur = {"kind": "mine", "i": at if at >= 0 else list.length - 1}
            draw(working)
            toast("Saved in My templates!")
        elif act == "del":
            const list = mine()
            if list[cur.i]:
                list.splice(cur.i, 1)
                keep(list)
            cur = {"kind": "pre", "i": 0}
            working = PRE[0][2]
            draw()
            toast("Deleted!")
    wrap.addEventListener("click", on_click)
    def fn_2():
        return working
    v = await dialog("Templates", wrap, [{"label": "Close", "value": None}, {"label": "Insert", "primary": True, "value": fn_2}], {"cls": "wt-dlg"})
    if typeof(v) == "string" and v.trim():
        if await insertSource(v):
            toast("Template added!")
def menu():
    remember()
    def fn_3():
        saveCurrent()
    items = [{"label": "Browse and edit templates...", "icon": "templates", "run": manager}, {"label": "Save selection as a template...", "icon": "plus", "run": fn_3}]
    m = mine()
    if m.length:
        def fn_4():
            pass
        items.push({"label": "— My templates —", "icon": "info", "run": fn_4})
    def each_t(t):
        def fn_5():
            def then_ok(ok):
                if ok:
                    toast("Template added!")
            insertSource(t.text).then(then_ok)
        items.push({"label": t.name, "icon": "notes", "run": fn_5})
    m.forEach(each_t)
    def fn_6():
        pass
    items.push({"label": "— Pre-made —", "icon": "info", "run": fn_6})
    def each_p_3(p):
        def fn_7():
            def then_ok_2(ok):
                if ok:
                    toast("Template added!")
            insertSource(p[2]).then(then_ok_2)
        items.push({"label": p[0], "icon": "newDoc", "run": fn_7})
    PRE.forEach(each_p_3)
    return items
# ---------- search: "temp:name" in the command search (⌘K) ----------
SKEY = "writeout_premade_search_v1"
def premadeInSearch():
    try:
        return localStorage.getItem(SKEY) == "1"
    except Exception as e:
        return False
def setPremadeInSearch(v):
    try:
        localStorage.setItem(SKEY, "1" if v else "0")
    except Exception as e:
        pass
# your own templates always show up; the pre-made ones only when Settings says so (default: no)
def searchHits(rest):
    rest = String(rest or "").trim().toLowerCase()
    remember()
    out = []
    def match(n):
        return not rest or n.toLowerCase().indexOf(rest) != -1
    def put(name, text, where):
        def fn_8():
            def then_ok_3(ok):
                if ok:
                    toast("Template added!")
            insertSource(text).then(then_ok_3)
        out.push({"label": name, "icon": "templates", "where": where, "it": {"run": fn_8}})
    def each_t_2(t):
        if match(t.name):
            put(t.name, t.text, "My template")
    mine().forEach(each_t_2)
    if premadeInSearch():
        def each_p_4(p):
            if match(p[0]):
                put(p[0], p[2], "Pre-made template")
        PRE.forEach(each_p_4)
    return out
def fn_9():
    def map_p_2(p):
        return {"name": p[0], "category": p[1], "text": p[2]}
    return PRE.map(map_p_2)
window.WriteoutTemplates = {"searchHits": searchHits, "premadeInSearch": premadeInSearch, "setPremadeInSearch": setPremadeInSearch, "menu": menu, "manager": manager, "saveCurrent": saveCurrent, "insertSource": insertSource, "premade": fn_9, "mine": mine}
