# radix: js wrap
# =====================================================================
# Waterflow More! Another round of features:
# Wiki links       [[Note title]] (or [[Note title|words]]) links notes together, with a Linked here list on the side
# Templates        meeting notes, weekly review, recipes and more, plus your own saved ones
# Tasks            every [ ] checkbox from every note in one list, tick them right there
# Calendar         a month view of your journal, click a day to open or start its note
# Version history  Waterflow snapshots each note as you write, so you can look back and restore
# Writing goal     a daily word goal with a progress chip, plus a focus timer
# Stats            streaks, words per day, top tags, longest notes
# Find & Replace   inside the open note
# Quick capture    Ctrl+Alt+Q jots a thought into your Inbox
# Typewriter mode  keeps the line you are writing in the middle of the screen
# Insert menu      links, date, time, table of contents, callouts, badges, checklists
# Icons by Vadivam (MIT License, github.com/praveenjuge/vadivam).
# =====================================================================
js("'use strict'")
WF = window.Waterflow
if not WF:
    return
$ = lambda id: document.getElementById(id)
esc = WF.esc
@arrow
def _cbfh39_1(k, v):
    try:
        return localStorage.getItem(k) if (v == undefined) else (localStorage.removeItem(k) if (v is null) else localStorage.setItem(k, v))
    except Exception as e:
        return None
LS = _cbfh39_1
vi = lambda name: ("<svg viewBox=\"0 0 24 24\" class=\"wm-i\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\" aria-hidden=\"true\">" + ((window.WF_ICONS or {})[name] or "")) + "</svg>"
notes = lambda: WF.notes().filter(lambda n: not n.trashed)
escRe = lambda s: String(s).replace(regex("[.*+?^${}()|[\\]\\\\]", "g"), "\\$&")
dayKey = lambda t: WF.ymd(new Date(t))
plural = lambda n, w: (n + " ") + (w if (n == 1) else ("matches" if (w == "match") else (w + "s")))
# ---------- wiki links ----------
titleKey = lambda n: WF.titleOf(n).trim().toLowerCase()
def findByTitle(t):
    k = String(t).trim().toLowerCase()
    return notes().find(lambda n: titleKey(n) == k) or None
# run fn on the pieces of text outside code fences and inline code
def mapOutside(text, fn):
    fence = False
    def _cbfh39_2(l):
        if regex("^\\s*```", "").test(l):
            fence = not fence
            return l
        if fence:
            return l
        def _cbfh39_3(p, i):
            return p if (i % 2) else fn(p)
        return l.split(regex("(`[^`\\n]*`)", "")).map(_cbfh39_3).join("")
    return text.split("\n").map(_cbfh39_2).join("\n")
WIKI = regex("\\[\\[([^\\]\\n|]+)(?:\\|([^\\]\\n]+))?\\]\\]", "g")
def wikiOut(t):
    if t.indexOf("[[") < 0:
        return t
    def _cbfh39_4(p):
        def _cbfh39_5(m, a, b):
            n = findByTitle(a)
            label = (b or a).trim()
            return (((("[" + label) + "](#n=") + n.id) + ")") if n else (((("[" + label) + "](#new=") + encodeURIComponent(a.trim())) + ")")
        return p.replace(WIKI, _cbfh39_5)
    return mapOutside(t, _cbfh39_4)
def wikiIn(t):
    if (t.indexOf("(#n=") < 0) and (t.indexOf("(#new=") < 0):
        return t
    def _cbfh39_6(p):
        def _cbfh39_7(m, label, kind, v):
            let title
            if kind == "n":
                const n = WF.notes().find(lambda x: x.id == v)
                if not n:
                    return m
                title = WF.titleOf(n)
            else:
                try:
                    title = decodeURIComponent(v)
                except Exception as e:
                    return m
            return (("[[" + title) + "]]") if (label.trim() == title) else (((("[[" + title) + "|") + label) + "]]")
        return p.replace(regex("\\[([^\\]\\n]*)\\]\\(#(n|new)=([^)\\s]+)\\)", "g"), _cbfh39_7)
    return mapOutside(t, _cbfh39_6)
# a link to a note that does not exist yet makes the note
def _cbfh39_8():
    m = regex("#new=([^&]+)", "").exec(location.hash)
    if not m:
        return
    title = ""
    try:
        title = decodeURIComponent(m[1])
    except Exception as e:
        return
    WF.readMode()
    n = findByTitle(title) or WF.newNote({"title": title}, True)
    if n and (WF.cur() != n):
        WF.openNote(n)
    WF.toast(("Made a note called " + title) + "!")
window.addEventListener("hashchange", _cbfh39_8)
# in Visual, a plain click edits the words, so Ctrl or Cmd click (or a double click) follows the link
def _cbfh39_9(e):
    a = e.target.closest and e.target.closest("#wf-visual a[href^=\"#n=\"], #wf-visual a[href^=\"#new=\"]")
    if not a:
        return
    e.preventDefault()
    if e.metaKey or e.ctrlKey:
        WF.readMode()
        location.hash = a.getAttribute("href")
document.addEventListener("click", _cbfh39_9, True)
def _cbfh39_10(e):
    a = e.target.closest and e.target.closest("#wf-visual a[href^=\"#n=\"], #wf-visual a[href^=\"#new=\"]")
    if a:
        e.preventDefault()
        WF.readMode()
        location.hash = a.getAttribute("href")
document.addEventListener("dblclick", _cbfh39_10)
# ---------- linked here (backlinks) ----------
def backlinks(n):
    re = new RegExp(("\\[\\[\\s*" + escRe(WF.titleOf(n))) + "\\s*(\\||\\]\\])", "i")
    return notes().filter(lambda m: (m != n) and re.test(m.text or ""))
def outgoing(n):
    out = []
    let m
    WIKI.lastIndex = 0
    t = n.text or ""
    js(r"""while ((m = WIKI.exec(t))) { const x = findByTitle(m[1]); if (x && x !== n && out.indexOf(x) < 0) out.push(x); }""")
    return out
def renderBack():
    n = WF.cur()
    box = $("wm-back")
    if not box:
        return
    if (not n) or n.scratch:
        box.innerHTML = ""
        return
    inn = backlinks(n)
    out = outgoing(n)
    row = lambda x: ((("<button type=\"button\" data-open=\"" + esc(x.id)) + "\">") + esc(WF.titleOf(x))) + "</button>"
    box.innerHTML = (inn.map(row).join("") if inn.length else (("<p>Nothing links here yet. Type [[" + esc(WF.titleOf(n).slice(0, 20))) + "]] in another note!</p>")) + (("<h3>Links to</h3>" + out.map(row).join("")) if out.length else "")
def mountBack():
    side = $("wf-side")
    if (not side) or $("wm-back"):
        return
    side.insertAdjacentHTML("beforeend", "<h3>Linked here</h3><nav class=\"wm-back\" id=\"wm-back\"></nav>")
    def _cbfh39_11(e):
        b = e.target.closest("[data-open]")
        if b:
            WF.readMode()
            WF.open(b.dataset.open)
    $("wm-back").addEventListener("click", _cbfh39_11)
# ---------- version history ----------
SNAP_MS = (5 * 60) * 1000
def snap(n, force):
    if (((not n) or n.scratch) or (not n.text)) or (not n.text.trim()):
        return
    js(r"""const h = n.history || (n.history = []), last = h[h.length - 1];""")
    declare h, last
    if last and (last.text == n.text):
        return
    if ((not force) and last) and ((Date.now() - last.t) < SNAP_MS):
        return
    h.push({"t": Date.now(), "title": n.title or "", "text": n.text})
    while h.length > 20:
        h.shift()
def historyDialog():
    n = WF.cur()
    if not n:
        return
    WF.readMode()
    snap(n, True)
    h = (n.history or []).slice().reverse()
    nowWords = WF.words(n.text)
    def _cbfh39_12(s, i):
        w = WF.words(s.text)
        d = w - nowWords
        return (((((((("<button type=\"button\" data-i=\"" + i) + "\" class=\"") + ("on" if (i == 0) else "")) + "\"><b>") + esc(new Date(s.t).toLocaleString([], {"dateStyle": "medium", "timeStyle": "short"}))) + "</b><span>") + plural(w, "word")) + (" (now)" if (i == 0) else ((((", " + ("+" if (d > 0) else "")) + d) + " vs now") if d else ""))) + "</span></button>"
    html = "<p class=\"wm-note\">Waterflow keeps a snapshot of this note about every five minutes while you write. Keep writing and come back!</p>" if (h.length < 2) else (((("<div class=\"wm-hist\"><div class=\"wm-hlist\">" + h.map(_cbfh39_12).join("")) + "</div><div class=\"wm-hprev\"><div class=\"wm-hbody wf-paper\" id=\"wm-hbody\"></div><button type=\"button\" class=\"wf-gel\" id=\"wm-hrestore\">") + vi("rotate-ccw-clock")) + "Restore this version</button></div></div>")
    def _cbfh39_13(body):
        if h.length < 2:
            return
        sel = 0
        def _cbfh39_14():
            s = h[sel]
            PK = WF.PK()
            kd = PK.toKD(s.text) if (WF.isPK(n) and PK) else s.text
            try:
                $("wm-hbody").innerHTML = window.Keydown.render(wikiOut(kd))
            except Exception as e:
                $("wm-hbody").textContent = s.text
            body.querySelectorAll(".wm-hlist button").forEach(lambda b: b.classList.toggle("on", Number(b.dataset.i) == sel))
            $("wm-hrestore").hidden = sel == 0
        show = _cbfh39_14
        def _cbfh39_15(e):
            b = e.target.closest("button")
            if b:
                sel = Number(b.dataset.i)
                show()
        body.querySelector(".wm-hlist").addEventListener("click", _cbfh39_15)
        def _cbfh39_16():
            s = h[sel]
            snap(n, True)
            n.text = s.text
            n.title = s.title or n.title
            WF.touch(n)
            WF.closeDialog()
            $("wf-title").value = n.title or ""
            WF.loadMode()
            WF.afterTextChange(False)
            WF.renderList()
            WF.toast(("Restored the version from " + new Date(s.t).toLocaleString([], {"dateStyle": "medium", "timeStyle": "short"})) + "!")
        $("wm-hrestore").addEventListener("click", _cbfh39_16)
        show()
    WF.dialog("History of " + WF.titleOf(n), html, _cbfh39_13)
# ---------- writing goal, word log, focus timer ----------
@arrow
def _cbfh39_17():
    try:
        return JSON.parse(LS("waterflow2_wordlog") or "{}") or {}
    except Exception as e:
        return {}
logRead = _cbfh39_17
lastWords = {}
def addWords(n, save):
    w = WF.words(n.text)
    if lastWords[n.id] == None:
        lastWords[n.id] = w
        return
    d = w - lastWords[n.id]
    lastWords[n.id] = w
    if (save and (d > 0)) and (d < 400):
        const lg = logRead()
        const k = dayKey(Date.now())
        lg[k] = (lg[k] or 0) + d
        LS("waterflow2_wordlog", JSON.stringify(lg))
        goalChip()
def goalChip():
    c = $("wm-goal")
    if not c:
        return
    g = Number(WF.settings().goal) or 0
    c.hidden = not g
    if not g:
        return
    t = logRead()[dayKey(Date.now())] or 0
    pct = Math.min(100, Math.round((t / g) * 100))
    c.innerHTML = ((((((vi("target") + "<span>") + t) + " / ") + g) + "</span><i style=\"width:") + pct) + "%\"></i>"
    c.classList.toggle("done", t >= g)
    c.title = "You reached today's goal!" if (t >= g) else (("Today's writing goal: " + (g - t)) + " words to go")
def goalDialog():
    g = Number(WF.settings().goal) or 0
    def _cbfh39_18():
        def _cbfh39_19():
            v = Math.max(0, Math.round(Number($("wm-gin").value) or 0))
            WF.settings().goal = v
            WF.applySettings()
            WF.closeDialog()
            goalChip()
            WF.toast((("Goal set to " + v) + " words a day!") if v else "Goal switched off!")
        $("wm-gok").addEventListener("click", _cbfh39_19)
    WF.dialog("Daily word goal", ("<p class=\"wm-note\">Waterflow counts the words you add to notes today. Set 0 to switch the goal off!</p><label class=\"wm-field\"><span>Words a day</span><input type=\"number\" id=\"wm-gin\" min=\"0\" step=\"50\" value=\"" + (g or 300)) + "\"></label><button type=\"button\" class=\"wf-gel\" id=\"wm-gok\">Save goal</button>", _cbfh39_18)
timer = None
def timerChip():
    c = $("wm-timer")
    if not c:
        return
    if not timer:
        c.hidden = True
        return
    c.hidden = False
    left = Math.max(0, Math.round((timer.end - Date.now()) / 1000))
    c.innerHTML = ((((vi("timer") + "<span>") + Math.floor(left / 60)) + ":") + String(left % 60).padStart(2, "0")) + "</span>"
    if left <= 0:
        const m = timer.min
        timer = None
        timerChip()
        WF.toast(("Time is up! " + m) + " focused minutes done, take a stretch!")
        try:
            document.title = "Time is up! Waterflow"
            @arrow
            def _cbfh39_20():
                document.title = "Waterflow"
            setTimeout(_cbfh39_20, 4000)
        except Exception as e:
            pass
def startTimer(min):
    timer = {"end": Date.now() + (min * 60000), "min": min}
    document.body.classList.add("wf-focus")
    WF.toast(("Focus timer: " + min) + " minutes, focus mode on!")
    timerChip()
    if not startTimer.iv:
        startTimer.iv = setInterval(timerChip, 1000)
def timerMenu(anchor):
    items = [[15, "15 minutes"], [25, "25 minutes (a classic)"], [45, "45 minutes"], [60, "An hour"]].map(lambda x: ["Focus for " + x[1], lambda: startTimer(x[0])])
    if timer:
        @arrow
        def _cbfh39_21():
            timer = None
            timerChip()
            WF.toast("Timer stopped!")
        items.unshift(["Stop the timer", _cbfh39_21, "danger"])
    WF.menu(anchor, items)
# ---------- tasks ----------
TASK = regex("^(\\s*(?:[-*+]|\\([+.~=*]?\\))\\s+)\\[( |x|X)\\](\\s+.*)$", "")
def allTasks():
    out = []
    def _cbfh39_22(n):
        def _cbfh39_23(l, i):
            m = TASK.exec(l)
            if m:
                out.push({"n": n, "i": i, "done": m[2] != " ", "text": WF.plain(m[3]) or m[3].trim()})
        (n.text or "").split("\n").forEach(_cbfh39_23)
    notes().forEach(_cbfh39_22)
    return out
def tasksDialog(filter):
    filter = filter or "open"
    all = allTasks()
    open = all.filter(lambda t: not t.done).length
    shown = all.filter(lambda t: (filter == "all") or ((not t.done) if (filter == "open") else t.done))
    groups = new Map()
    @arrow
    def _cbfh39_24(t):
        if not groups.has(t.n):
            groups.set(t.n, [])
        groups.get(t.n).push(t)
    shown.forEach(_cbfh39_24)
    html = ("<div class=\"wm-seg\" role=\"tablist\">" + [["open", ("To do (" + open) + ")"], ["done", ("Done (" + (all.length - open)) + ")"], ["all", "All"]].map(lambda f: ((((("<button type=\"button\" data-f=\"" + f[0]) + "\" class=\"") + ("on" if (f[0] == filter) else "")) + "\">") + f[1]) + "</button>").join("")) + "</div>"
    html += ("<div class=\"wm-add\"><input type=\"text\" id=\"wm-tin\" placeholder=\"Add a task to your Tasks note\" maxlength=\"140\"><button type=\"button\" class=\"wf-gel\" id=\"wm-tadd\">" + vi("plus")) + "Add</button></div>"
    def _cbfh39_25(g):
        def _cbfh39_26(t):
            return ((((((((("<label class=\"wm-task" + (" done" if t.done else "")) + "\"><input type=\"checkbox\" data-n=\"") + esc(t.n.id)) + "\" data-i=\"") + t.i) + "\"") + (" checked" if t.done else "")) + "><span>") + esc(t.text)) + "</span></label>"
        return (((("<h4><button type=\"button\" class=\"wm-link\" data-note=\"" + esc(g[0].id)) + "\">") + esc(WF.titleOf(g[0]))) + "</button></h4>") + g[1].map(_cbfh39_26).join("")
    html += Array.from(groups.entries()).map(_cbfh39_25).join("") if groups.size else (("<p class=\"wm-note\">" + ("Nothing here! Switch the tab above." if all.length else "No tasks yet! Write a line like <code>- [ ] Call the bakery</code> in any note, and it shows up here.")) + "</p>")
    def _cbfh39_27(body):
        def _cbfh39_28(e):
            c = e.target.closest("input[type=checkbox][data-n]")
            if not c:
                return
            n = WF.notes().find(lambda x: x.id == c.dataset.n)
            if not n:
                return
            if n == WF.cur():
                WF.readMode()
            lines = n.text.split("\n")
            i = Number(c.dataset.i)
            lines[i] = lines[i].replace(regex("\\[( |x|X)\\]", ""), "[x]" if c.checked else "[ ]")
            n.text = lines.join("\n")
            WF.touch(n)
            if n == WF.cur():
                WF.loadMode()
                WF.afterTextChange(False)
            tasksDialog(filter)
        body.addEventListener("change", _cbfh39_28)
        def _cbfh39_29(e):
            f = e.target.closest("[data-f]")
            if f:
                tasksDialog(f.dataset.f)
                return
            l = e.target.closest("[data-note]")
            if l:
                WF.closeDialog()
                WF.readMode()
                WF.open(l.dataset.note)
        body.addEventListener("click", _cbfh39_29)
        def _cbfh39_30():
            v = $("wm-tin").value.trim()
            if not v:
                return
            n = notes().find(lambda x: x.title == "Tasks")
            if not n:
                n = WF.newNote({"title": "Tasks", "tags": ["tasks"], "text": ""}, False)
            if n == WF.cur():
                WF.readMode()
            n.text = ((((n.text or "").replace(regex("\\s+$", ""), "") + ("\n" if n.text else "")) + "- [ ] ") + v) + "\n"
            WF.touch(n)
            if n == WF.cur():
                WF.loadMode()
                WF.afterTextChange(False)
            WF.renderAll()
            tasksDialog("open")
        add = _cbfh39_30
        $("wm-tadd").addEventListener("click", add)
        def _cbfh39_31(e):
            if e.key == "Enter":
                add()
        $("wm-tin").addEventListener("keydown", _cbfh39_31)
    WF.dialog("Tasks from every note", html, _cbfh39_27)
# ---------- calendar ----------
calM = new Date()
calM.setDate(1)
calSel = dayKey(Date.now())
def journalNb():
    jb = WF.nbs().find(lambda b: b.name == "Journal")
    if not jb:
        jb = {"id": WF.uid(), "name": "Journal", "color": WF.COLORS[6]}
        WF.nbs().push(jb)
        WF.saveNbs()
    return jb
def openDay(key):
    n = notes().find(lambda x: x.title == key)
    if not n:
        const d = new Date(key + "T12:00:00")
        const jb = journalNb()
        n = WF.blank({"title": key, "nb": jb.id, "tags": ["journal"], "text": (("/ " if (WF.newLang() == "pk") else "# ") + d.toLocaleDateString([], {"weekday": "long", "month": "long", "day": "numeric"})) + "\n"})
        WF.notes().push(n)
        WF.touch(n)
    WF.setStream({"kind": "all"})
    WF.readMode()
    WF.openNote(n)
def calDialog():
    y = calM.getFullYear()
    m = calM.getMonth()
    start = new Date(y, m, 1).getDay()
    dim = new Date(y, m + 1, 0).getDate()
    counts = {}
    journal = {}
    def _cbfh39_32(n):
        a = dayKey(n.created)
        b = dayKey(n.updated)
        counts[a] = (counts[a] or 0) + 1
        if b != a:
            counts[b] = (counts[b] or 0) + 1
        if regex("^\\d{4}-\\d\\d-\\d\\d$", "").test(n.title):
            journal[n.title] = True
    notes().forEach(_cbfh39_32)
    todayK = dayKey(Date.now())
    cells = ""
    cfor let i = 0; i < start; i += 1:
        cells += "<i></i>"
    cfor let d = 1; d <= dim; d += 1:
        const k = (((y + "-") + String(m + 1).padStart(2, "0")) + "-") + String(d).padStart(2, "0")
        const c = counts[k] or 0
        cells += ((((((((("<button type=\"button\" data-d=\"" + k) + "\" class=\"") + ("today " if (k == todayK) else "")) + ("sel " if (k == calSel) else "")) + ("jr" if journal[k] else "")) + "\"><b>") + d) + "</b><u>") + ("<s></s>".repeat(Math.min(3, c)) if c else "")) + "</u></button>"
    dayNotes = notes().filter(lambda n: (dayKey(n.created) == calSel) or (dayKey(n.updated) == calSel))
    html = (((((((((((((((((("<div class=\"wm-calhead\"><button type=\"button\" class=\"wf-mini\" data-m=\"-1\" title=\"Last month\">" + vi("chevron-left")) + "</button><b>") + esc(calM.toLocaleDateString([], {"month": "long", "year": "numeric"}))) + "</b><button type=\"button\" class=\"wf-mini\" data-m=\"1\" title=\"Next month\">") + vi("chevron-right")) + "</button><button type=\"button\" class=\"wf-ghost wm-todaybtn\" data-m=\"0\">Today</button></div>") + "<div class=\"wm-cal\"><span>S</span><span>M</span><span>T</span><span>W</span><span>T</span><span>F</span><span>S</span>") + cells) + "</div>") + "<h4>") + esc(new Date(calSel + "T12:00:00").toLocaleDateString([], {"weekday": "long", "month": "long", "day": "numeric"}))) + "</h4>") + "<div class=\"wm-daylist\">") + (dayNotes.map(lambda n: ((("<button type=\"button\" class=\"wm-link\" data-note=\"" + esc(n.id)) + "\">") + esc(WF.titleOf(n))) + "</button>").join("") if dayNotes.length else "<p class=\"wm-note\">No notes on this day yet!</p>")) + "</div>") + "<button type=\"button\" class=\"wf-gel\" id=\"wm-openday\">") + vi("calendar-check")) + ("Open this day's journal note" if journal[calSel] else "Start a journal note for this day")) + "</button>"
    def _cbfh39_33(body):
        def _cbfh39_34(e):
            mo = e.target.closest("[data-m]")
            if mo:
                const v = Number(mo.dataset.m)
                if v == 0:
                    calM = new Date()
                    calM.setDate(1)
                    calSel = todayK
                else:
                    calM = new Date(calM.getFullYear(), calM.getMonth() + v, 1)
                calDialog()
                return
            const d = e.target.closest("[data-d]")
            if d:
                calSel = d.dataset.d
                calDialog()
                return
            l = e.target.closest("[data-note]")
            if l:
                WF.closeDialog()
                WF.readMode()
                WF.open(l.dataset.note)
                return
            if e.target.closest("#wm-openday"):
                WF.closeDialog()
                openDay(calSel)
        body.onclick = _cbfh39_34
    WF.dialog("Calendar", html, _cbfh39_33)
# ---------- templates ----------
TEMPLATES = [["Meeting notes", "Agenda, notes, decisions and who does what", "# Meeting notes\n**Date:** {date}\n**With:** \n\n## Agenda\n- First topic\n- Second topic\n\n## Notes\n\n## Decisions\n- \n\n## Action items\n- [ ] Who does what, by when?", ["meeting"]], ["Weekly review", "Look back, look ahead, reset", "# Weekly review\n**Week of {date}**\n\n## What went well\n- \n\n## What was hard\n- \n\n## Next week\n- [ ] Top priority\n- [ ] Second priority\n- [ ] One small joy\n\n## Notes to my future self\n", ["review"]], ["Project plan", "Goal, steps, risks and a progress bar", "# Project plan\n::progress 10% Progress\n\n## The goal\nWhat does done look like?\n\n## Steps\n- [ ] Step one\n- [ ] Step two\n- [ ] Step three\n\n## Risks\n- What could go wrong?\n\n## Links and notes\n", ["project"]], ["Book notes", "Quotes, ideas and a rating", "# Book notes\n**Title:** \n**Author:** \n**Finished:** {date}\n::rating 4/5 My rating\n\n## In one sentence\n\n## Best quotes\n> A line worth keeping\n\n## Ideas I want to use\n- [ ] \n", ["books"]], ["Recipe", "Ingredients, steps and a timer", "# Recipe\n**Serves:** 4    **Time:** 30 minutes\n\n## Ingredients\n- [ ] \n- [ ] \n- [ ] \n\n## Steps\n1. \n2. \n3. \n\n## Tips\n::note Good to know\nWrite what you would change next time.\n::end", ["recipes"]], ["Decision log", "Options, pros and cons, the call", "# Decision\n**Date:** {date}\n\n## The question\n\n## Options\n::proscons Option A\n+ A good thing\n- A not so good thing\n::end\n\n## The call\n\n## Why\n", ["decisions"]], ["Brainstorm", "Wild ideas first, sorting later", "# Brainstorm\n**Topic:** \n\n## Wild ideas (no judging!)\n- \n- \n- \n\n## Favorites\n- [ ] \n\n## Next small step\n", ["ideas"]], ["Study notes", "Key terms, a summary and a quiz", "# Study notes\n**Subject:** \n**Date:** {date}\n\n## Key terms\n- **Term:** what it means\n\n## Summary\n\n## Quiz myself\n::quiz A question to test myself?\n* A wrong answer\n* [x] The right answer\n* Another wrong answer\n::end", ["study"]], ["Trip plan", "Countdown, packing list and ideas", "# Trip plan\n::countdown 2027-01-01 Departure\n\n## Packing\n- [ ] Passport\n- [ ] Charger\n- [ ] Comfortable shoes\n\n## Places to see\n- \n\n## Bookings\n- \n", ["travel"]], ["Daily planner", "Top three, schedule and a gratitude line", "# Daily plan\n**{date}**\n\n## Top three\n- [ ] \n- [ ] \n- [ ] \n\n## Schedule\n- 09:00 \n- 13:00 \n- 17:00 \n\n## One good thing today\n", ["planner"]]]
@arrow
def _cbfh39_35():
    try:
        return JSON.parse(LS("waterflow2_templates") or "[]") or []
    except Exception as e:
        return []
userTpl = _cbfh39_35
saveTpl = lambda a: LS("waterflow2_templates", JSON.stringify(a))
fillDate = lambda t: t.replace(regex("\\{date\\}", "g"), new Date().toLocaleDateString([], {"weekday": "long", "year": "numeric", "month": "long", "day": "numeric"}))
def templatesDialog(insertMode):
    mine = userTpl()
    card = lambda t, i, user: ((((((((("<button type=\"button\" class=\"wm-tcard\" data-i=\"" + i) + "\" data-user=\"") + (1 if user else 0)) + "\"><b>") + esc(t[0])) + "</b><span>") + esc(t[1])) + "</span>") + ((((("<em data-del=\"" + i) + "\" title=\"Delete this template\">") + vi("x")) + "</em>") if user else "")) + "</button>"
    html = (((((("<p class=\"wm-note\">" + ("Pick one to add to the end of this note!" if insertMode else "Pick one to start a new note from it!")) + "</p><div class=\"wm-tgrid\">") + TEMPLATES.map(lambda t, i: card(t, i, False)).join("")) + "</div>") + "<h4>Your templates</h4><div class=\"wm-tgrid\">") + (mine.map(lambda t, i: card([t.name, t.desc or "Your own template"], i, True)).join("") if mine.length else "<p class=\"wm-note\">Open a note and run \"Save this note as a template\" (Ctrl+K) to keep it here!</p>")) + "</div>"
    def _cbfh39_36(body):
        def _cbfh39_37(e):
            del_ = e.target.closest("[data-del]")
            if del_:
                e.stopPropagation()
                const a = userTpl()
                a.splice(Number(del_.dataset.del), 1)
                saveTpl(a)
                templatesDialog(insertMode)
                return
            c = e.target.closest(".wm-tcard")
            if not c:
                return
            i = Number(c.dataset.i)
            user = c.dataset.user == "1"
            tpl = {"name": mine[i].name, "kd": mine[i].kd, "tags": mine[i].tags or []} if user else {"name": TEMPLATES[i][0], "kd": TEMPLATES[i][2], "tags": TEMPLATES[i][3]}
            kd = fillDate(tpl.kd)
            WF.closeDialog()
            if insertMode and WF.cur():
                WF.insertText(kd)
                WF.toast(("Added the " + tpl.name) + " template!")
                return
            PK = WF.PK()
            pk = (WF.newLang() == "pk") and PK
            short = new Date().toLocaleDateString([], {"month": "short", "day": "numeric"})
            n = WF.newNote({"title": ((tpl.name + ", ") + short) if (((tpl.name == "Daily planner") or (tpl.name == "Meeting notes")) or (tpl.name == "Weekly review")) else tpl.name, "text": PK.toPK(kd) if pk else kd, "tags": (tpl.tags or []).slice(), "lang": "pk" if pk else "kd"}, True)
            WF.toast(("New note from the " + tpl.name) + " template!")
            return n
        body.addEventListener("click", _cbfh39_37)
    WF.dialog("Add a template to this note" if insertMode else "Start from a template", html, _cbfh39_36)
def saveAsTemplate():
    n = WF.cur()
    if not n:
        return
    WF.readMode()
    PK = WF.PK()
    kd = PK.toKD(n.text or "") if (WF.isPK(n) and PK) else (n.text or "")
    def _cbfh39_38():
        def _cbfh39_39():
            a = userTpl()
            a.push({"name": $("wm-tname").value.trim() or "My template", "desc": $("wm-tdesc").value.trim(), "kd": kd, "tags": (n.tags or []).slice()})
            saveTpl(a)
            WF.closeDialog()
            WF.toast("Saved! Find it under Templates!")
        $("wm-tsave").addEventListener("click", _cbfh39_39)
    WF.dialog("Save as a template", ((("<label class=\"wm-field\"><span>Template name</span><input type=\"text\" id=\"wm-tname\" maxlength=\"40\" value=\"" + esc(WF.titleOf(n))) + "\"></label><label class=\"wm-field\"><span>Short description</span><input type=\"text\" id=\"wm-tdesc\" maxlength=\"80\" placeholder=\"What is it for?\"></label><button type=\"button\" class=\"wf-gel\" id=\"wm-tsave\">") + vi("layout-template")) + "Save template</button>", _cbfh39_38)
# ---------- stats ----------
def statsDialog():
    ns = notes()
    lg = logRead()
    totalWords = ns.reduce(lambda a, n: a + WF.words(n.text), 0)
    days = new Set()
    @arrow
    def _cbfh39_40(n):
        days.add(dayKey(n.created))
        days.add(dayKey(n.updated))
    ns.forEach(_cbfh39_40)
    @arrow
    def _cbfh39_41(k):
        if lg[k] > 0:
            days.add(k)
    Object.keys(lg).forEach(_cbfh39_41)
    streak = 0
    d = new Date()
    if not days.has(dayKey(d)):
        d.setDate(d.getDate() - 1)
    while days.has(dayKey(d)):
        streak += 1
        d.setDate(d.getDate() - 1)
    bars = []
    cfor let i = 13; i >= 0; i -= 1:
        const dd = new Date()
        dd.setDate(dd.getDate() - i)
        const k = dayKey(dd)
        bars.push([k, lg[k] or 0, dd])
    max = Math.max(50, *bars.map(lambda b: b[1]))
    def _cbfh39_42(b, i):
        h = Math.round((b[1] / max) * 62)
        return ((((((((((((((("<rect x=\"" + ((i * 20) + 3)) + "\" y=\"") + (70 - h)) + "\" width=\"14\" height=\"") + Math.max(2, h)) + "\" rx=\"4\" class=\"") + ("now" if (i == 13) else "")) + "\"><title>") + esc(b[2].toLocaleDateString([], {"month": "short", "day": "numeric"}))) + ": ") + b[1]) + " words</title></rect><text x=\"") + ((i * 20) + 10)) + "\" y=\"85\" text-anchor=\"middle\">") + b[2].getDate()) + "</text>"
    svg = ("<svg class=\"wm-chart\" viewBox=\"0 0 280 90\" role=\"img\" aria-label=\"Words written in the last 14 days\">" + bars.map(_cbfh39_42).join("")) + "</svg>"
    tc = {}
    @arrow
    def _cbfh39_44(n):
        @arrow
        def _cbfh39_45(t):
            tc[t] = (tc[t] or 0) + 1
        return (n.tags or []).forEach(_cbfh39_45)
    ns.forEach(_cbfh39_44)
    tags = Object.keys(tc).sort(lambda a, b: tc[b] - tc[a]).slice(0, 8)
    longest = ns.slice().sort(lambda a, b: WF.words(b.text) - WF.words(a.text)).slice(0, 5)
    tile = lambda n, l: ((("<div class=\"wm-tile\"><b>" + n) + "</b><span>") + l) + "</span></div>"
    html = ((((((((((("<div class=\"wm-tiles\">" + tile(ns.length, "notes")) + tile(totalWords.toLocaleString(), "words")) + tile(streak, "day streak" if (streak == 1) else "day streak")) + tile(allTasks().filter(lambda t: not t.done).length, "open tasks")) + "</div>") + "<h4>Words written, last 14 days</h4>") + svg) + "<h4>Top tags</h4><div class=\"wm-tags\">") + (tags.map(lambda t: ((("<span>#" + esc(t)) + " <b>") + tc[t]) + "</b></span>").join("") if tags.length else "<p class=\"wm-note\">Add tags to your notes and they appear here!</p>")) + "</div>") + "<h4>Longest notes</h4>") + longest.map(lambda n: ((((("<button type=\"button\" class=\"wm-link wm-row\" data-note=\"" + esc(n.id)) + "\"><span>") + esc(WF.titleOf(n))) + "</span><i>") + plural(WF.words(n.text), "word")) + "</i></button>").join("")
    def _cbfh39_46(body):
        def _cbfh39_47(e):
            l = e.target.closest("[data-note]")
            if l:
                WF.closeDialog()
                WF.readMode()
                WF.open(l.dataset.note)
        body.addEventListener("click", _cbfh39_47)
    WF.dialog("Your writing", html, _cbfh39_46)
# ---------- find and replace in this note ----------
lastFind = {"f": "", "r": "", "c": False, "w": False}
def findDialog():
    n = WF.cur()
    if not n:
        WF.toast("Open a note first!")
        return
    def _cbfh39_48():
        $("wm-ff").value = lastFind.f
        $("wm-fr").value = lastFind.r
        $("wm-fc").checked = lastFind.c
        $("wm-fw").checked = lastFind.w
        @arrow
        def _cbfh39_49():
            lastFind = {"f": $("wm-ff").value, "r": $("wm-fr").value, "c": $("wm-fc").checked, "w": $("wm-fw").checked}
            if not lastFind.f:
                return None
            s = escRe(lastFind.f)
            return new RegExp((("\\b" + s) + "\\b") if lastFind.w else s, "g" if lastFind.c else "gi")
        re = _cbfh39_49
        @arrow
        def _cbfh39_50():
            WF.readMode()
            r = re()
            m = (n.text or "").match(r) if r else None
            $("wm-fn").textContent = "Type something to find!" if (not r) else ((plural(m.length, "match") + " in this note!") if m else "No matches!")
        count = _cbfh39_50
        ["wm-ff", "wm-fc", "wm-fw"].forEach(lambda id: $(id).addEventListener("input", count))
        def _cbfh39_51():
            WF.readMode()
            r = re()
            if not r:
                return
            k = (n.text.match(r) or []).length
            if not k:
                WF.toast("No matches!")
                return
            snap(n, True)
            n.text = n.text.replace(r, lambda: lastFind.r)
            WF.touch(n)
            WF.closeDialog()
            WF.loadMode()
            WF.afterTextChange(False)
            WF.renderList()
            WF.toast(("Replaced " + plural(k, "match")) + "! (The old version is in History.)")
        $("wm-fgo").addEventListener("click", _cbfh39_51)
        setTimeout(lambda: $("wm-ff").focus(), 30)
        count()
    WF.dialog("Find and replace in this note", ("<label class=\"wm-field\"><span>Find</span><input type=\"text\" id=\"wm-ff\" spellcheck=\"false\"></label><label class=\"wm-field\"><span>Replace with</span><input type=\"text\" id=\"wm-fr\" spellcheck=\"false\"></label><label class=\"wm-check\"><input type=\"checkbox\" id=\"wm-fc\"> Match upper and lower case</label><label class=\"wm-check\"><input type=\"checkbox\" id=\"wm-fw\"> Whole words only</label><p class=\"wm-note\" id=\"wm-fn\">Type something to find!</p><button type=\"button\" class=\"wf-gel\" id=\"wm-fgo\">" + vi("replace")) + "Replace all</button>", _cbfh39_48)
# ---------- quick capture ----------
def captureDialog():
    def _cbfh39_52():
        def _cbfh39_53():
            t = $("wm-cap").value.trim()
            if not t:
                return
            nb = WF.nbs().find(lambda b: b.name == "Inbox")
            if not nb:
                nb = {"id": WF.uid(), "name": "Inbox", "color": WF.COLORS[2]}
                WF.nbs().push(nb)
                WF.saveNbs()
            first = t.split("\n")[0].replace(regex("^[#\\s\\-*]+", ""), "").slice(0, 60)
            PK = WF.PK()
            pk = (WF.newLang() == "pk") and PK
            WF.newNote({"title": first, "nb": nb.id, "tags": ["inbox"], "text": PK.toPK(t) if pk else t, "lang": "pk" if pk else "kd"}, False)
            WF.closeDialog()
            WF.renderAll()
            WF.toast("Saved to your Inbox!")
        go = _cbfh39_53
        $("wm-capgo").addEventListener("click", go)
        def _cbfh39_54(e):
            if (e.metaKey or e.ctrlKey) and (e.key == "Enter"):
                go()
        $("wm-cap").addEventListener("keydown", _cbfh39_54)
        setTimeout(lambda: $("wm-cap").focus(), 30)
    WF.dialog("Quick capture", ("<p class=\"wm-note\">Jot it down now, sort it later! It lands in your Inbox notebook.</p><textarea id=\"wm-cap\" rows=\"6\" placeholder=\"What is on your mind?\"></textarea><button type=\"button\" class=\"wf-gel\" id=\"wm-capgo\">" + vi("inbox")) + "Save to Inbox</button>", _cbfh39_52)
# ---------- typewriter mode ----------
def applyType():
    document.body.classList.toggle("wm-type", not (not WF.settings().type))
def centerCaret():
    if (not WF.settings().type) or (not WF.cur()):
        return
    if WF.mode() == "source":
        const ta = $("wf-source")
        if document.activeElement != ta:
            return
        const ratio = ta.selectionStart / Math.max(1, ta.value.length)
        ta.scrollTop = Math.max(0, (ratio * ta.scrollHeight) - (ta.clientHeight / 2))
        $("wf-hl").scrollTop = ta.scrollTop
    elif WF.mode() == "visual":
        const v = $("wf-visual")
        const s = window.getSelection()
        if ((not s) or (not s.rangeCount)) or (not v.contains(s.anchorNode)):
            return
        const r = s.getRangeAt(0).cloneRange()
        r.collapse(True)
        let rect = r.getClientRects()[0]
        if not rect:
            const el = s.anchorNode.parentElement if (s.anchorNode.nodeType == 3) else s.anchorNode
            rect = el and el.getBoundingClientRect()
        if not rect:
            return
        const vr = v.getBoundingClientRect()
        const delta = rect.top - (vr.top + (vr.height * 0.45))
        if Math.abs(delta) > 24:
            v.scrollTop += delta
@arrow
def _cbfh39_55(ev):
    $("wf-visual").addEventListener(ev, centerCaret)
    $("wf-source").addEventListener(ev, centerCaret)
["input", "keyup"].forEach(_cbfh39_55)
def toggleType():
    s = WF.settings()
    s.type = not s.type
    WF.applySettings()
    applyType()
    WF.toast("Typewriter mode on: the line you write stays in the middle!" if s.type else "Typewriter mode off!")
# ---------- the Insert menu ----------
BADGE_COLORS = ["blue", "sky", "teal", "green", "lime", "yellow", "orange", "red", "pink", "purple", "indigo", "gray"]
BADGE_STYLES = ["soft", "solid", "outline", "dashed", "pill", "square", "tag", "glow", "gradient", "glass", "dot"]
BADGE_ICONS = ["star", "check", "bolt", "heart", "flag", "info", "fire", "rocket", "sparkle", "bell", "lock", "user", "tag", "clock", "bug", "gift", "crown", "leaf", "flask", "shield"]
def badgeDialog():
    opts = lambda a, sel: a.map(lambda x: (((((("<option value=\"" + x) + "\"") + (" selected" if (x == sel) else "")) + ">") + x[0].toUpperCase()) + x.slice(1)) + "</option>").join("")
    def _cbfh39_56():
        @arrow
        def _cbfh39_57():
            p = [$("wm-bt").value.replace(regex("[{}|\\n]", "g"), " ").trim(), $("wm-bc").value, $("wm-bs").value]
            if $("wm-bi").value:
                p.push($("wm-bi").value)
            if $("wm-bz").value != "md":
                p.push($("wm-bz").value)
            return ("{badge " + p.join(" | ")) + "}"
        src = _cbfh39_57
        def _cbfh39_58():
            b = $("wm-bp")
            b.textContent = src()
            try:
                if window.KeydownNext:
                    window.KeydownNext.apply(b)
            except Exception as e:
                pass
        draw = _cbfh39_58
        @arrow
        def _cbfh39_59(id):
            $(id).addEventListener("input", draw)
            $(id).addEventListener("change", draw)
        ["wm-bt", "wm-bc", "wm-bs", "wm-bi", "wm-bz"].forEach(_cbfh39_59)
        def _cbfh39_60():
            s = src()
            WF.closeDialog()
            WF.insertText(None, lambda: s + " ")
        $("wm-bgo").addEventListener("click", _cbfh39_60)
        draw()
    WF.dialog("Insert a badge", ((((((("<div class=\"wm-badgeprev\" id=\"wm-bp\"></div><label class=\"wm-field\"><span>Words (empty for just the icon)</span><input type=\"text\" id=\"wm-bt\" value=\"New\" maxlength=\"30\"></label><div class=\"wm-two\"><label class=\"wm-field\"><span>Color</span><select id=\"wm-bc\">" + opts(BADGE_COLORS, "blue")) + "</select></label><label class=\"wm-field\"><span>Style</span><select id=\"wm-bs\">") + opts(BADGE_STYLES, "soft")) + "</select></label></div><div class=\"wm-two\"><label class=\"wm-field\"><span>Icon</span><select id=\"wm-bi\"><option value=\"\">None</option>") + opts(BADGE_ICONS, "star")) + "</select></label><label class=\"wm-field\"><span>Size</span><select id=\"wm-bz\"><option value=\"xs\">Tiny</option><option value=\"sm\">Small</option><option value=\"md\" selected>Normal</option><option value=\"lg\">Large</option></select></label></div><button type=\"button\" class=\"wf-gel\" id=\"wm-bgo\">") + vi("badge-check")) + "Insert badge</button>", _cbfh39_56)
def linkPicker():
    cur = WF.cur()
    list = notes().filter(lambda n: n != cur).sort(lambda a, b: b.updated - a.updated)
    def _cbfh39_61(body):
        def _cbfh39_62():
            q = $("wm-lq").value.trim().toLowerCase()
            hits = list.filter(lambda n: (not q) or WF.titleOf(n).toLowerCase().includes(q)).slice(0, 40)
            $("wm-ll").innerHTML = (hits.map(lambda n: ((((("<button type=\"button\" data-id=\"" + esc(n.id)) + "\">") + vi("file-text")) + "<span>") + esc(WF.titleOf(n))) + "</span></button>").join("") + ((((("<button type=\"button\" data-new=\"1\">" + vi("plus")) + "<span>Make a new note called \"") + esc($("wm-lq").value.trim())) + "\"</span></button>") if q else "")) or "<p class=\"wm-note\">No other notes yet!</p>"
        draw = _cbfh39_62
        $("wm-lq").addEventListener("input", draw)
        def _cbfh39_63(e):
            b = e.target.closest("button[data-id], button[data-new]")
            if not b:
                return
            let t
            if b.dataset.new:
                t = $("wm-lq").value.trim()
            else:
                const n = WF.notes().find(lambda x: x.id == b.dataset.id)
                t = n and WF.titleOf(n)
            if not t:
                return
            WF.closeDialog()
            if WF.mode() == "source":
                WF.insertText(None, lambda sel: (("[[" + t) + (("|" + sel) if (sel and (sel != t)) else "")) + "]] ")
                return
            @arrow
            def _cbfh39_64(sel):
                const n = findByTitle(t)
                return ((("[" + (sel or t)) + "](#") + (("n=" + n.id) if n else ("new=" + encodeURIComponent(t)))) + ") "
            WF.insertText(None, _cbfh39_64)
        body.addEventListener("click", _cbfh39_63)
        draw()
        setTimeout(lambda: $("wm-lq").focus(), 30)
    WF.dialog("Link to a note", "<input type=\"text\" id=\"wm-lq\" class=\"wm-search\" placeholder=\"Search your notes\" autocomplete=\"off\"><div class=\"wm-picklist\" id=\"wm-ll\"></div>", _cbfh39_61)
def insertMenu(anchor):
    now = new Date()
    WF.menu(anchor, [["Link to a note…", linkPicker], "-", ["Today's date", lambda: WF.insertText(None, lambda: now.toLocaleDateString([], {"weekday": "long", "year": "numeric", "month": "long", "day": "numeric"}))], ["The time", lambda: WF.insertText(None, lambda: new Date().toLocaleTimeString([], {"hour": "numeric", "minute": "2-digit"}))], "-", ["Checklist", lambda: WF.insertText("- [ ] First thing\n- [ ] Second thing\n- [ ] Third thing")], ["Table of contents", lambda: WF.insertText("::toc 3 Contents")], ["Word count", lambda: WF.insertText("::wordcount")], ["Note box", lambda: WF.insertText("::note Good to know\nThe words go here.\n::end")], ["Warning box", lambda: WF.insertText("::warning Careful\nThe words go here.\n::end")], ["Badge…", badgeDialog], "-", ["Template…", lambda: templatesDialog(True)]])
def mountInsertButton():
    t = $("wf-tools")
    if (not t) or t.querySelector("[data-t=\"wm\"]"):
        return
    b = document.createElement("button")
    b.type = "button"
    b.dataset.t = "wm"
    b.className = "wm-plus"
    b.title = "More to insert: links, date, table of contents, badges and more"
    b.innerHTML = vi("plus") + "More"
    t.appendChild(b)
def _cbfh39_65(e):
    b = e.target.closest("[data-t=\"wm\"]")
    if b:
        e.stopPropagation()
        insertMenu(b)
$("wf-tools").addEventListener("click", _cbfh39_65, True)
new MutationObserver(mountInsertButton).observe($("wf-tools"), {"childList": True})
# ---------- little commands ----------
def randomNote():
    ns = notes()
    if not ns.length:
        return
    WF.readMode()
    WF.openNote(ns[Math.floor(Math.random() * ns.length)])
def oldNote():
    ns = notes().filter(lambda n: not n.scratch).sort(lambda a, b: a.updated - b.updated)
    if not ns.length:
        return
    WF.readMode()
    WF.openNote(ns[0])
    WF.toast("The note you have not touched for longest!")
def copyText(t, msg):
    try:
        navigator.clipboard.writeText(t).then(lambda: WF.toast(msg), lambda: WF.toast("The browser would not let me copy!"))
    except Exception as e:
        WF.toast("The browser would not let me copy!")
def commands():
    cur = WF.cur()
    c = [["New binder", "", lambda: binderDialog()], ["Templates: start a note from one", "", lambda: templatesDialog(False)], ["Tasks from every note", "", lambda: tasksDialog()], ["Calendar", "", calDialog], ["Your writing stats", "", statsDialog], ["Quick capture to the Inbox", "Ctrl+Alt+Q", captureDialog], ["Daily word goal…", "", goalDialog], ["Focus timer: 25 minutes", "", lambda: startTimer(25)], ["Typewriter mode", "", toggleType], ["Open a random note", "", randomNote], ["Open the note you have not touched longest", "", oldNote]]
    if cur:
        @arrow
        def _cbfh39_66():
            WF.readMode()
            copyText(WF.plain(cur.text), "Copied the words of this note!")
        c.push(["History of this note", "", historyDialog], ["Find and replace in this note", "", findDialog], ["Save this note as a template", "", saveAsTemplate], ["Insert a link to another note", "", linkPicker], ["Insert a badge", "", badgeDialog], ["Copy a [[link]] to this note", "", lambda: copyText(("[[" + WF.titleOf(cur)) + "]]", "Copied! Paste it into any note to link here!")], ["Copy this note as plain text", "", _cbfh39_66])
    return c
# ---------- hooks the app calls ----------
backT = 0
def opened(n):
    if (not n) or n.scratch:
        renderBack()
        return
    h = n.history
    last = h and h[h.length - 1]
    if (not last) or ((Date.now() - last.t) > 60000):
        snap(n, True)
    if lastWords[n.id] == None:
        lastWords[n.id] = WF.words(n.text)
    renderBack()
    goalChip()
def changed(n, save):
    if (not n) or n.scratch:
        return
    if save:
        snap(n, False)
        addWords(n, True)
        clearTimeout(backT)
        backT = setTimeout(renderBack, 900)
# ---------- the rail buttons and footer chips ----------
def mountRail():
    rb = document.querySelector(".wf-railbtns")
    if (not rb) or $("wm-rail"):
        return
    row = document.createElement("div")
    row.className = "wf-railbtns wm-rail"
    row.id = "wm-rail"
    row.innerHTML = [["tasks", "list-checks", "Tasks", "Every checkbox from every note"], ["cal", "calendar-days", "Calendar", "Your journal by month"], ["tpl", "layout-template", "Templates", "Start a note from a template"], ["stats", "chart-column", "Writing", "Streaks and words per day"]].map(lambda b: (((((("<button type=\"button\" class=\"wf-ghost\" data-wm=\"" + b[0]) + "\" title=\"") + b[3]) + "\">") + vi(b[1])) + b[2]) + "</button>").join("")
    rb.parentNode.insertBefore(row, rb)
    def _cbfh39_67(e):
        b = e.target.closest("[data-wm]")
        if not b:
            return
        js(r"""({ tasks: () => tasksDialog(), cal: calDialog, tpl: () => templatesDialog(false), stats: statsDialog })[b.dataset.wm]();""")
    row.addEventListener("click", _cbfh39_67)
def mountFoot():
    foot = document.querySelector(".wf-foot")
    if (not foot) or $("wm-goal"):
        return
    when = $("wf-when")
    goal = document.createElement("button")
    goal.type = "button"
    goal.id = "wm-goal"
    goal.className = "wm-chip"
    goal.hidden = True
    tm = document.createElement("button")
    tm.type = "button"
    tm.id = "wm-timer"
    tm.className = "wm-chip"
    tm.hidden = True
    start = document.createElement("button")
    start.type = "button"
    start.className = "wm-chip wm-quiet"
    start.id = "wm-timerbtn"
    start.title = "Focus timer"
    start.innerHTML = vi("timer") + "<span>Focus</span>"
    [start, tm, goal].forEach(lambda x: foot.insertBefore(x, when))
    goal.addEventListener("click", goalDialog)
    tm.addEventListener("click", lambda: timerMenu(tm))
    start.addEventListener("click", lambda: timerMenu(start))
    goalChip()
    timerChip()
def _cbfh39_68(e):
    if ((e.ctrlKey or e.metaKey) and e.altKey) and (e.key.toLowerCase() == "q"):
        e.preventDefault()
        captureDialog()
document.addEventListener("keydown", _cbfh39_68)
# ---------- binders: colored clear folders that hold notebooks ----------
BINDER_COLORS = [["Red", "#e5484d"], ["Orange", "#f76b15"], ["Yellow", "#f5b800"], ["Green", "#2fb560"], ["Teal", "#14b8a6"], ["Blue", "#1b7fe0"], ["Purple", "#7c4dff"], ["Pink", "#ec4899"], ["Gray", "#64748b"], ["Maroon", "#9f1239"], ["Coral", "#ff6b57"], ["Gold", "#d4a017"], ["Lime", "#84cc16"], ["Sky", "#0ea5e9"], ["Indigo", "#4f46e5"], ["Brown", "#92643a"]]
PASTEL_COLORS = [["Pastel rose", "#ffc2cf"], ["Pastel peach", "#ffd3b6"], ["Pastel apricot", "#ffe0a8"], ["Pastel butter", "#fff3a6"], ["Pastel lemon", "#eef7a0"], ["Pastel mint", "#bff0cf"], ["Pastel sage", "#cfe5c1"], ["Pastel seafoam", "#b6efe1"], ["Pastel aqua", "#b4ecf2"], ["Pastel sky", "#bfe0ff"], ["Pastel periwinkle", "#c7cdff"], ["Pastel lavender", "#dcc8ff"], ["Pastel lilac", "#eac4f6"], ["Pastel blush", "#ffc8e8"], ["Pastel cloud", "#dfe6ee"], ["Pastel sand", "#f0e0c8"]]
# light colors get dark words on the tab and a darker edge so the folder still shows up
def binderTone(hex):
    m = regex("^#([0-9a-f]{6})$", "i").exec(hex or "")
    if not m:
        return {"ink": "#fff", "edge": hex or "#e5484d"}
    v = [0, 2, 4].map(lambda i: parseInt(m[1].substr(i, 2), 16))
    lum = (((0.299 * v[0]) + (0.587 * v[1])) + (0.114 * v[2])) / 255
    light = lum > 0.7
    k = 0.72 if light else 1
    return {"ink": "#16324a" if light else "#fff", "edge": "#" + v.map(lambda c: Math.round(c * k).toString(16).padStart(2, "0")).join(""), "light": light}
BINDER_STYLES = [["clear", "Clear plastic"], ["solid", "Solid"], ["frosted", "Frosted"], ["glossy", "Glossy"], ["manila", "Manila"], ["leather", "Leather"], ["ring", "Ring binder"], ["neon", "Neon"]]
PAPER = "#9ad8ee"
@arrow
def _cbfh39_69():
    try:
        return JSON.parse(LS("waterflow2_binders") or "[]") or []
    except Exception as e:
        return []
binders = _cbfh39_69
saveBinders = lambda a: LS("waterflow2_binders", JSON.stringify(a))
binderById = lambda id: binders().find(lambda b: b.id == id) or None
@arrow
def _cbfh39_70(n, id):
    nb = WF.nbs().find(lambda x: x.id == n.nb)
    return (not (not nb)) and (nb.binder == id)
inBinder = _cbfh39_70
def nbsOf(id):
    return WF.nbs().filter(lambda x: x.binder == id)
# the three papers you see inside: the most recently used notebooks (in their own color), then the latest notes
def paperItems(nbList):
    stamp = lambda nb: notes().filter(lambda n: n.nb == nb.id).reduce(lambda a, n: Math.max(a, n.updated or 0), 0)
    sorted = nbList.slice().sort(lambda a, b: stamp(b) - stamp(a))
    items = sorted.slice(0, 3).map(lambda nb: {"label": nb.name, "color": nb.color or PAPER})
    if items.length < 3:
        const ids = new Set(nbList.map(lambda x: x.id))
        @arrow
        def _cbfh39_71(n):
            nb = nbList.find(lambda x: x.id == n.nb)
            items.push({"label": WF.titleOf(n), "color": (n.color or (nb and nb.color)) or PAPER, "note": True})
        notes().filter(lambda n: ids.has(n.nb)).sort(lambda a, b: b.updated - a.updated).slice(0, 3 - items.length).forEach(_cbfh39_71)
    return items
# one clear plastic folder: a tinted back with a label tab, papers peeking out, a see-through front over them
def folderHtml(name, color, items, sub, cls, style):
    rot = ["-0.8deg", "0.7deg", "-0.9deg"]
    left = ["9%", "5%", "2%"]
    top = [35, 23, 11]
    def _cbfh39_72(it, ri):
        i = (items.slice(0, 3).length - 1) - ri
        # the first item is the front-most paper
        return ((((((((((("<b class=\"wm-paper" + (" note" if it.note else "")) + "\" style=\"--pc:") + it.color) + ";left:") + left[i]) + ";top:") + top[i]) + "px;transform:rotate(") + rot[i]) + ")\"><i></i><span>") + esc(it.label)) + "</span></b>"
    papers = items.slice(0, 3).reverse().map(_cbfh39_72).join("")
    tone = binderTone(color)
    return (((((((((((((((((("<span class=\"wm-bind wm-st-" + (style if BINDER_STYLES.some(lambda x: x[0] == style) else "clear")) + " ") + (cls or "")) + (" light" if tone.light else "")) + "\" style=\"--bc:") + color) + ";--bd:") + tone.edge) + ";--bi:") + tone.ink) + "\"><span class=\"wm-bk\"><em class=\"wm-tab\"><span>") + esc(name)) + "</span></em></span>") + "<span class=\"wm-papers\">") + papers) + "</span><span class=\"wm-fr\"></span><span class=\"wm-rings\"><i></i><i></i><i></i></span>") + "<span class=\"wm-foot\"><small>") + esc(sub)) + "</small></span></span>"
def subOf(b):
    list = nbsOf(b.id)
    ids = new Set(list.map(lambda x: x.id))
    count = notes().filter(lambda n: ids.has(n.nb)).length
    return ((plural(list.length, "notebook") + ", ") + plural(count, "note")) if list.length else "Empty: add notebooks"
def railBinders():
    box = $("wm-binders")
    if not box:
        return
    st = WF.stream()
    bs = binders()
    box.innerHTML = bs.map(lambda b: ((((((("<button type=\"button\" class=\"wm-bbtn" + (" on" if ((st.kind == "binder") and (st.id == b.id)) else "")) + "\" data-id=\"") + esc(b.id)) + "\" title=\"Open ") + esc(b.name)) + " (right click to change it)\">") + folderHtml(b.name, b.color, paperItems(nbsOf(b.id)), subOf(b), "", b.style)) + "</button>").join("") if bs.length else "<p class=\"wm-note wm-none\">Binders hold notebooks together. Press + to make one!</p>"
def mountBinders():
    if $("wm-binders"):
        return
    nbsec = $("wf-addnb") and $("wf-addnb").closest(".wf-sect")
    if not nbsec:
        return
    nbsec.insertAdjacentHTML("beforebegin", ("<div class=\"wf-sect\"><span>Binders</span><button type=\"button\" class=\"wf-mini\" id=\"wm-addbinder\" title=\"New binder\">" + vi("plus")) + "</button></div><div class=\"wm-binders\" id=\"wm-binders\"></div>")
    $("wm-addbinder").addEventListener("click", lambda: binderDialog())
    def _cbfh39_73(e):
        b = e.target.closest(".wm-bbtn")
        if not b:
            return
        WF.readMode()
        WF.setStream({"kind": "binder", "id": b.dataset.id})
        document.body.dataset.rail = ""
    $("wm-binders").addEventListener("click", _cbfh39_73)
    def _cbfh39_74(e):
        b = e.target.closest(".wm-bbtn")
        if b:
            e.preventDefault()
            binderDialog(b.dataset.id)
    $("wm-binders").addEventListener("contextmenu", _cbfh39_74)
def binderDialog(id):
    all = binders()
    old = all.find(lambda b: b.id == id) if id else None
    if id and (not old):
        return
    draft = {"name": old.name if old else "New binder", "color": old.color if old else BINDER_COLORS[0][1], "style": old.style if (old and old.style) else "clear", "nbs": nbsOf(id).map(lambda x: x.id) if old else []}
    nbList = WF.nbs()
    html = (((((((((((((((((("<div class=\"wm-bprev\" id=\"wm-bprev\"></div>" + "<label class=\"wm-field\"><span>Label (the name on the tab)</span><input type=\"text\" id=\"wm-bname\" maxlength=\"28\"></label>") + "<div class=\"wm-field\"><span>Style</span><div class=\"wm-bstyles\" id=\"wm-bstyles\">") + BINDER_STYLES.map(lambda x: ((("<button type=\"button\" data-s=\"" + x[0]) + "\">") + x[1]) + "</button>").join("")) + "</div></div>") + "<div class=\"wm-field\"><span>Folder color</span><div class=\"wm-bcols\" id=\"wm-bcols\">") + BINDER_COLORS.map(lambda c: ((((("<button type=\"button\" data-c=\"" + c[1]) + "\" title=\"") + c[0]) + "\" style=\"--bc:") + c[1]) + "\"></button>").join("")) + "</div></div>") + "<div class=\"wm-field\"><span>Pastel colors</span><div class=\"wm-bcols\" id=\"wm-bpastel\">") + PASTEL_COLORS.map(lambda c: ((((("<button type=\"button\" data-c=\"" + c[1]) + "\" title=\"") + c[0]) + "\" style=\"--bc:") + c[1]) + "\"></button>").join("")) + "</div></div>") + "<div class=\"wm-field\"><span>Notebooks inside</span>") + ((("<div class=\"wm-bnbs\" id=\"wm-bnbs\">" + nbList.map(lambda nb: ((((((("<label class=\"wm-check\"><input type=\"checkbox\" value=\"" + esc(nb.id)) + "\"><i style=\"background:") + (nb.color or PAPER)) + "\"></i><span>") + esc(nb.name)) + "</span>") + ((("<small>now in " + esc(binderById(nb.binder).name)) + "</small>") if ((nb.binder and (nb.binder != id)) and binderById(nb.binder)) else "")) + "</label>").join("")) + "</div>") if nbList.length else "<p class=\"wm-note\">You have no notebooks yet. Make one with the + next to Notebooks, then come back!</p>")) + "</div>") + "<div class=\"wm-bbar\"><button type=\"button\" class=\"wf-gel\" id=\"wm-bsave\">") + vi("check")) + ("Save binder" if old else "Make binder")) + "</button>") + ((("<button type=\"button\" class=\"wf-gel wf-red\" id=\"wm-bdel\">" + vi("trash")) + "Delete binder</button>") if old else "")) + "</div>"
    def _cbfh39_75(body):
        $("wm-bname").value = draft.name
        @arrow
        def _cbfh39_76(c):
            c.checked = draft.nbs.includes(c.value)
        body.querySelectorAll("#wm-bnbs input").forEach(_cbfh39_76)
        def _cbfh39_77():
            list = nbList.filter(lambda nb: draft.nbs.includes(nb.id))
            $("wm-bprev").innerHTML = folderHtml(draft.name or "Binder", draft.color, paperItems(list), plural(list.length, "notebook") if list.length else "Empty", "big", draft.style)
            body.querySelectorAll("#wm-bstyles button").forEach(lambda b: b.classList.toggle("on", b.dataset.s == draft.style))
            body.querySelectorAll("#wm-bcols button, #wm-bpastel button").forEach(lambda b: b.classList.toggle("on", b.dataset.c == draft.color))
        draw = _cbfh39_77
        @arrow
        def _cbfh39_78(e):
            b = e.target.closest("button")
            if b:
                draft.style = b.dataset.s
                draw()
        $("wm-bstyles").addEventListener("click", _cbfh39_78)
        @arrow
        def _cbfh39_79():
            draft.name = $("wm-bname").value.trim()
            draw()
        $("wm-bname").addEventListener("input", _cbfh39_79)
        @arrow
        def _cbfh39_81(id):
            @arrow
            def _cbfh39_82(e):
                b = e.target.closest("button")
                if b:
                    draft.color = b.dataset.c
                    draw()
            return $(id).addEventListener("click", _cbfh39_82)
        ["wm-bcols", "wm-bpastel"].forEach(_cbfh39_81)
        nbs = $("wm-bnbs")
        if nbs:
            @arrow
            def _cbfh39_83():
                draft.nbs = Array.from(nbs.querySelectorAll("input:checked")).map(lambda c: c.value)
                draw()
            nbs.addEventListener("change", _cbfh39_83)
        def _cbfh39_84():
            name = ($("wm-bname").value.trim() or "Binder").slice(0, 28)
            list = binders()
            b = list.find(lambda x: x.id == id) if id else None
            if not b:
                b = {"id": WF.uid()}
                list.push(b)
            b.name = name
            b.color = draft.color
            b.style = draft.style
            saveBinders(list)
            @arrow
            def _cbfh39_85(nb):
                if draft.nbs.includes(nb.id):
                    nb.binder = b.id
                elif nb.binder == b.id:
                    del nb.binder
            nbList.forEach(_cbfh39_85)
            WF.saveNbs()
            WF.closeDialog()
            WF.renderAll()
            WF.toast("Binder saved!" if id else "Binder made! Click it to open everything inside!")
        $("wm-bsave").addEventListener("click", _cbfh39_84)
        if $("wm-bdel"):
            def _cbfh39_86():
                if not confirm(("Delete the binder \"" + old.name) + "\"? Its notebooks and notes stay, they just leave the binder."):
                    return
                saveBinders(binders().filter(lambda x: x.id != id))
                @arrow
                def _cbfh39_87(nb):
                    if nb.binder == id:
                        del nb.binder
                nbList.forEach(_cbfh39_87)
                WF.saveNbs()
                st = WF.stream()
                WF.closeDialog()
                if (st.kind == "binder") and (st.id == id):
                    WF.setStream({"kind": "all"})
                else:
                    WF.renderAll()
                WF.toast("Binder deleted!")
            $("wm-bdel").addEventListener("click", _cbfh39_86)
        draw()
        setTimeout(lambda: $("wm-bname").select(), 30)
    WF.dialog("Binder" if old else "New binder", html, _cbfh39_75)
@arrow
def _cbfh39_88(id):
    b = binderById(id)
    return b.name if b else ""
window.WaterflowMore = {"wikiOut": wikiOut, "wikiIn": wikiIn, "snap": snap, "opened": opened, "changed": changed, "commands": commands, "backlinks": backlinks, "inBinder": inBinder, "binderName": _cbfh39_88, "binderDialog": binderDialog, "rail": railBinders, "tasks": allTasks, "templates": templatesDialog, "calendar": calDialog, "stats": statsDialog, "history": historyDialog}
mountBinders()
railBinders()
mountBack()
mountRail()
mountFoot()
mountInsertButton()
applyType()
