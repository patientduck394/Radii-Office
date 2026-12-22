# radix: js strict wrap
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
WF = window.Waterflow
if not WF:
    return
def $(id):
    return document.getElementById(id)
esc = WF.esc
def LS(k, v):
    try:
        return localStorage.getItem(k) if v == undefined else (localStorage.removeItem(k) if v is null else localStorage.setItem(k, v))
    except Exception as e:
        return None
def vi(name):
    return "<svg viewBox=\"0 0 24 24\" class=\"wm-i\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\" aria-hidden=\"true\">" + ((window.WF_ICONS or {})[name] or "") + "</svg>"
def notes():
    def keep_n(n):
        return not n.trashed
    return WF.notes().filter(keep_n)
def escRe(s):
    return String(s).replace(regex(r"[.*+?^${}()|[\]\\]", "g"), "\\$&")
def dayKey(t):
    return WF.ymd(Date(t))
def plural(n, w):
    return n + " " + (w if n == 1 else ("matches" if w == "match" else w + "s"))
# ---------- wiki links ----------
def titleKey(n):
    return WF.titleOf(n).trim().toLowerCase()
def findByTitle(t):
    k = String(t).trim().toLowerCase()
    def find_n(n):
        return titleKey(n) == k
    return notes().find(find_n) or None
# run fn on the pieces of text outside code fences and inline code
def mapOutside(text, fn):
    fence = False
    def map_l(l):
        if regex(r"^\s*```", "").test(l):
            fence = not fence
            return l
        if fence:
            return l
        def map_p(p, i):
            return p if i % 2 else fn(p)
        return l.split(regex(r"(`[^`\n]*`)", "")).map(map_p).join("")
    return text.split("\n").map(map_l).join("\n")
WIKI = regex(r"\[\[([^\]\n|]+)(?:\|([^\]\n]+))?\]\]", "g")
def wikiOut(t):
    if t.indexOf("[[") < 0:
        return t
    def map_outside_fn_p(p):
        def replace_m(m, a, b):
            n = findByTitle(a)
            label = (b or a).trim()
            return "[" + label + "](#n=" + n.id + ")" if n else "[" + label + "](#new=" + encodeURIComponent(a.trim()) + ")"
        return p.replace(WIKI, replace_m)
    return mapOutside(t, map_outside_fn_p)
def wikiIn(t):
    if t.indexOf("(#n=") < 0 and t.indexOf("(#new=") < 0:
        return t
    def map_outside_fn_p_2(p):
        def replace_m_2(m, label, kind, v):
            let title
            if kind == "n":
                def find_x(x):
                    return x.id == v
                n = WF.notes().find(find_x)
                if not n:
                    return m
                title = WF.titleOf(n)
            else:
                try:
                    title = decodeURIComponent(v)
                except Exception as e:
                    return m
            return "[[" + title + "]]" if label.trim() == title else "[[" + title + "|" + label + "]]"
        return p.replace(regex(r"\[([^\]\n]*)\]\(#(n|new)=([^)\s]+)\)", "g"), replace_m_2)
    return mapOutside(t, map_outside_fn_p_2)
# a link to a note that does not exist yet makes the note
def on_hashchange():
    m = regex(r"#new=([^&]+)", "").exec(location.hash)
    if not m:
        return
    title = ""
    try:
        title = decodeURIComponent(m[1])
    except Exception as e:
        return
    WF.readMode()
    n = findByTitle(title) or WF.newNote({"title": title}, True)
    if n and WF.cur() != n:
        WF.openNote(n)
    WF.toast("Made a note called " + title + "!")
window.addEventListener("hashchange", on_hashchange)
# in Visual, a plain click edits the words, so Ctrl or Cmd click (or a double click) follows the link
def on_click(e):
    a = e.target.closest and e.target.closest("#wf-visual a[href^=\"#n=\"], #wf-visual a[href^=\"#new=\"]")
    if not a:
        return
    e.preventDefault()
    if e.metaKey or e.ctrlKey:
        WF.readMode()
        location.hash = a.getAttribute("href")
document.addEventListener("click", on_click, True)
def on_dblclick(e):
    a = e.target.closest and e.target.closest("#wf-visual a[href^=\"#n=\"], #wf-visual a[href^=\"#new=\"]")
    if a:
        e.preventDefault()
        WF.readMode()
        location.hash = a.getAttribute("href")
document.addEventListener("dblclick", on_dblclick)
# ---------- linked here (backlinks) ----------
def backlinks(n):
    re = RegExp("\\[\\[\\s*" + escRe(WF.titleOf(n)) + "\\s*(\\||\\]\\])", "i")
    def keep_m(m):
        return m != n and re.test(m.text or "")
    return notes().filter(keep_m)
def outgoing(n):
    out = []
    let m
    WIKI.lastIndex = 0
    t = n.text or ""
    while (m := WIKI.exec(t)):
        x = findByTitle(m[1])
        if x and x != n and out.indexOf(x) < 0:
            out.push(x)
    return out
def renderBack():
    n = WF.cur()
    box = $("wm-back")
    if not box:
        return
    if not n or n.scratch:
        box.innerHTML = ""
        return
    inn = backlinks(n)
    out = outgoing(n)
    def row(x):
        return "<button type=\"button\" data-open=\"" + esc(x.id) + "\">" + esc(WF.titleOf(x)) + "</button>"
    box.innerHTML = (inn.map(row).join("") if inn.length else "<p>Nothing links here yet. Type [[" + esc(WF.titleOf(n).slice(0, 20)) + "]] in another note!</p>") + ("<h3>Links to</h3>" + out.map(row).join("") if out.length else "")
def mountBack():
    side = $("wf-side")
    if not side or $("wm-back"):
        return
    side.insertAdjacentHTML("beforeend", "<h3>Linked here</h3><nav class=\"wm-back\" id=\"wm-back\"></nav>")
    def on_click_2(e):
        b = e.target.closest("[data-open]")
        if b:
            WF.readMode()
            WF.open(b.dataset.open)
    $("wm-back").addEventListener("click", on_click_2)
# ---------- version history ----------
SNAP_MS = 5 * 60 * 1000
def snap(n, force):
    if not n or n.scratch or not n.text or not n.text.trim():
        return
    h = n.history or (n.history := [])
    last = h[h.length - 1]
    if last and last.text == n.text:
        return
    if not force and last and Date.now() - last.t < SNAP_MS:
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
    def map_s(s, i):
        w = WF.words(s.text)
        d = w - nowWords
        return "<button type=\"button\" data-i=\"" + i + "\" class=\"" + ("on" if i == 0 else "") + "\"><b>" + esc(Date(s.t).toLocaleString([], {"dateStyle": "medium", "timeStyle": "short"})) + "</b><span>" + plural(w, "word") + (" (now)" if i == 0 else (", " + ("+" if d > 0 else "") + d + " vs now" if d else "")) + "</span></button>"
    html = "<p class=\"wm-note\">Waterflow keeps a snapshot of this note about every five minutes while you write. Keep writing and come back!</p>" if h.length < 2 else "<div class=\"wm-hist\"><div class=\"wm-hlist\">" + h.map(map_s).join("") + "</div><div class=\"wm-hprev\"><div class=\"wm-hbody wf-paper\" id=\"wm-hbody\"></div><button type=\"button\" class=\"wf-gel\" id=\"wm-hrestore\">" + vi("rotate-ccw-clock") + "Restore this version</button></div></div>"
    def dialog_fn_body(body):
        if h.length < 2:
            return
        sel = 0
        def show():
            s = h[sel]
            PK = WF.PK()
            kd = PK.toKD(s.text) if WF.isPK(n) and PK else s.text
            try:
                $("wm-hbody").innerHTML = window.Keydown.render(wikiOut(kd))
            except Exception as e:
                $("wm-hbody").textContent = s.text
            def each_b(b):
                return b.classList.toggle("on", Number(b.dataset.i) == sel)
            body.querySelectorAll(".wm-hlist button").forEach(each_b)
            $("wm-hrestore").hidden = sel == 0
        def on_click_3(e):
            b = e.target.closest("button")
            if b:
                sel = Number(b.dataset.i)
                show()
        body.querySelector(".wm-hlist").addEventListener("click", on_click_3)
        def on_click_4():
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
            WF.toast("Restored the version from " + Date(s.t).toLocaleString([], {"dateStyle": "medium", "timeStyle": "short"}) + "!")
        $("wm-hrestore").addEventListener("click", on_click_4)
        show()
    WF.dialog("History of " + WF.titleOf(n), html, dialog_fn_body)
# ---------- writing goal, word log, focus timer ----------
def logRead():
    try:
        return JSON.parse(LS("waterflow2_wordlog") or "{}") or {}
    except Exception as e:
        return {}
lastWords = {}
def addWords(n, save):
    w = WF.words(n.text)
    if lastWords[n.id] == None:
        lastWords[n.id] = w
        return
    d = w - lastWords[n.id]
    lastWords[n.id] = w
    if save and d > 0 and d < 400:
        lg = logRead()
        k = dayKey(Date.now())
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
    pct = Math.min(100, Math.round(t / g * 100))
    c.innerHTML = vi("target") + "<span>" + t + " / " + g + "</span><i style=\"width:" + pct + "%\"></i>"
    c.classList.toggle("done", t >= g)
    c.title = "You reached today's goal!" if t >= g else "Today's writing goal: " + (g - t) + " words to go"
def goalDialog():
    g = Number(WF.settings().goal) or 0
    def dialog_fn():
        def on_click_5():
            v = Math.max(0, Math.round(Number($("wm-gin").value) or 0))
            WF.settings().goal = v
            WF.applySettings()
            WF.closeDialog()
            goalChip()
            WF.toast("Goal set to " + v + " words a day!" if v else "Goal switched off!")
        $("wm-gok").addEventListener("click", on_click_5)
    WF.dialog("Daily word goal", "<p class=\"wm-note\">Waterflow counts the words you add to notes today. Set 0 to switch the goal off!</p><label class=\"wm-field\"><span>Words a day</span><input type=\"number\" id=\"wm-gin\" min=\"0\" step=\"50\" value=\"" + (g or 300) + "\"></label><button type=\"button\" class=\"wf-gel\" id=\"wm-gok\">Save goal</button>", dialog_fn)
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
    c.innerHTML = vi("timer") + "<span>" + Math.floor(left / 60) + ":" + String(left % 60).padStart(2, "0") + "</span>"
    if left <= 0:
        m = timer.min
        timer = None
        timerChip()
        WF.toast("Time is up! " + m + " focused minutes done, take a stretch!")
        try:
            document.title = "Time is up! Waterflow"
            def later_2():
                document.title = "Waterflow"
            setTimeout(later_2, 4000)
        except Exception as e:
            pass
def startTimer(min):
    timer = {"end": Date.now() + min * 60000, "min": min}
    document.body.classList.add("wf-focus")
    WF.toast("Focus timer: " + min + " minutes, focus mode on!")
    timerChip()
    if not startTimer.iv:
        startTimer.iv = setInterval(timerChip, 1000)
def timerMenu(anchor):
    def map_x(x):
        def fn_2():
            return startTimer(x[0])
        return ["Focus for " + x[1], fn_2]
    items = [[15, "15 minutes"], [25, "25 minutes (a classic)"], [45, "45 minutes"], [60, "An hour"]].map(map_x)
    if timer:
        def fn_3():
            timer = None
            timerChip()
            WF.toast("Timer stopped!")
        items.unshift(["Stop the timer", fn_3, "danger"])
    WF.menu(anchor, items)
# ---------- tasks ----------
TASK = regex(r"^(\s*(?:[-*+]|\([+.~=*]?\))\s+)\[( |x|X)\](\s+.*)$", "")
def allTasks():
    out = []
    def each_n(n):
        def each_l(l, i):
            m = TASK.exec(l)
            if m:
                out.push({"n": n, "i": i, "done": m[2] != " ", "text": WF.plain(m[3]) or m[3].trim()})
        (n.text or "").split("\n").forEach(each_l)
    notes().forEach(each_n)
    return out
def tasksDialog(filter):
    filter = filter or "open"
    def keep_t(t):
        return not t.done
    all = allTasks()
    open = all.filter(keep_t).length
    def keep_t_2(t):
        return filter == "all" or (not t.done if filter == "open" else t.done)
    shown = all.filter(keep_t_2)
    groups = Map()
    def each_t(t):
        if not groups.has(t.n):
            groups.set(t.n, [])
        groups.get(t.n).push(t)
    shown.forEach(each_t)
    def map_f(f):
        return "<button type=\"button\" data-f=\"" + f[0] + "\" class=\"" + ("on" if f[0] == filter else "") + "\">" + f[1] + "</button>"
    html = "<div class=\"wm-seg\" role=\"tablist\">" + [["open", "To do (" + open + ")"], ["done", "Done (" + (all.length - open) + ")"], ["all", "All"]].map(map_f).join("") + "</div>"
    html += "<div class=\"wm-add\"><input type=\"text\" id=\"wm-tin\" placeholder=\"Add a task to your Tasks note\" maxlength=\"140\"><button type=\"button\" class=\"wf-gel\" id=\"wm-tadd\">" + vi("plus") + "Add</button></div>"
    def map_g(g):
        def map_t(t):
            return "<label class=\"wm-task" + (" done" if t.done else "") + "\"><input type=\"checkbox\" data-n=\"" + esc(t.n.id) + "\" data-i=\"" + t.i + "\"" + (" checked" if t.done else "") + "><span>" + esc(t.text) + "</span></label>"
        return "<h4><button type=\"button\" class=\"wm-link\" data-note=\"" + esc(g[0].id) + "\">" + esc(WF.titleOf(g[0])) + "</button></h4>" + g[1].map(map_t).join("")
    html += Array.from(groups.entries()).map(map_g).join("") if groups.size else "<p class=\"wm-note\">" + ("Nothing here! Switch the tab above." if all.length else "No tasks yet! Write a line like <code>- [ ] Call the bakery</code> in any note, and it shows up here.") + "</p>"
    def dialog_fn_body_2(body):
        def on_change(e):
            c = e.target.closest("input[type=checkbox][data-n]")
            if not c:
                return
            def find_x_2(x):
                return x.id == c.dataset.n
            n = WF.notes().find(find_x_2)
            if not n:
                return
            if n == WF.cur():
                WF.readMode()
            lines = n.text.split("\n")
            i = Number(c.dataset.i)
            lines[i] = lines[i].replace(regex(r"\[( |x|X)\]", ""), "[x]" if c.checked else "[ ]")
            n.text = lines.join("\n")
            WF.touch(n)
            if n == WF.cur():
                WF.loadMode()
                WF.afterTextChange(False)
            tasksDialog(filter)
        body.addEventListener("change", on_change)
        def on_click_6(e):
            f = e.target.closest("[data-f]")
            if f:
                tasksDialog(f.dataset.f)
                return
            l = e.target.closest("[data-note]")
            if l:
                WF.closeDialog()
                WF.readMode()
                WF.open(l.dataset.note)
        body.addEventListener("click", on_click_6)
        def add():
            v = $("wm-tin").value.trim()
            if not v:
                return
            def find_x_3(x):
                return x.title == "Tasks"
            n = notes().find(find_x_3)
            if not n:
                n = WF.newNote({"title": "Tasks", "tags": ["tasks"], "text": ""}, False)
            if n == WF.cur():
                WF.readMode()
            n.text = (n.text or "").replace(regex(r"\s+$", ""), "") + ("\n" if n.text else "") + "- [ ] " + v + "\n"
            WF.touch(n)
            if n == WF.cur():
                WF.loadMode()
                WF.afterTextChange(False)
            WF.renderAll()
            tasksDialog("open")
        $("wm-tadd").addEventListener("click", add)
        def on_keydown(e):
            if e.key == "Enter":
                add()
        $("wm-tin").addEventListener("keydown", on_keydown)
    WF.dialog("Tasks from every note", html, dialog_fn_body_2)
# ---------- calendar ----------
calM = Date()
calM.setDate(1)
calSel = dayKey(Date.now())
def journalNb():
    def find_b(b):
        return b.name == "Journal"
    jb = WF.nbs().find(find_b)
    if not jb:
        jb = {"id": WF.uid(), "name": "Journal", "color": WF.COLORS[6]}
        WF.nbs().push(jb)
        WF.saveNbs()
    return jb
def openDay(key):
    def find_x_4(x):
        return x.title == key
    n = notes().find(find_x_4)
    if not n:
        d = Date(key + "T12:00:00")
        jb = journalNb()
        n = WF.blank({"title": key, "nb": jb.id, "tags": ["journal"], "text": ("/ " if WF.newLang() == "pk" else "# ") + d.toLocaleDateString([], {"weekday": "long", "month": "long", "day": "numeric"}) + "\n"})
        WF.notes().push(n)
        WF.touch(n)
    WF.setStream({"kind": "all"})
    WF.readMode()
    WF.openNote(n)
def calDialog():
    y = calM.getFullYear()
    m = calM.getMonth()
    start = Date(y, m, 1).getDay()
    dim = Date(y, m + 1, 0).getDate()
    counts = {}
    journal = {}
    def each_n_2(n):
        a = dayKey(n.created)
        b = dayKey(n.updated)
        counts[a] = (counts[a] or 0) + 1
        if b != a:
            counts[b] = (counts[b] or 0) + 1
        if regex(r"^\d{4}-\d\d-\d\d$", "").test(n.title):
            journal[n.title] = True
    notes().forEach(each_n_2)
    todayK = dayKey(Date.now())
    cells = ""
    for i in range(start):
        cells += "<i></i>"
    cfor let d = 1; d <= dim; d += 1:
        k = y + "-" + String(m + 1).padStart(2, "0") + "-" + String(d).padStart(2, "0")
        c = counts[k] or 0
        cells += "<button type=\"button\" data-d=\"" + k + "\" class=\"" + ("today " if k == todayK else "") + ("sel " if k == calSel else "") + ("jr" if journal[k] else "") + "\"><b>" + d + "</b><u>" + ("<s></s>".repeat(Math.min(3, c)) if c else "") + "</u></button>"
    def keep_n_2(n):
        return dayKey(n.created) == calSel or dayKey(n.updated) == calSel
    dayNotes = notes().filter(keep_n_2)
    def map_n(n):
        return "<button type=\"button\" class=\"wm-link\" data-note=\"" + esc(n.id) + "\">" + esc(WF.titleOf(n)) + "</button>"
    html = "<div class=\"wm-calhead\"><button type=\"button\" class=\"wf-mini\" data-m=\"-1\" title=\"Last month\">" + vi("chevron-left") + "</button><b>" + esc(calM.toLocaleDateString([], {"month": "long", "year": "numeric"})) + "</b><button type=\"button\" class=\"wf-mini\" data-m=\"1\" title=\"Next month\">" + vi("chevron-right") + "</button><button type=\"button\" class=\"wf-ghost wm-todaybtn\" data-m=\"0\">Today</button></div>" + "<div class=\"wm-cal\"><span>S</span><span>M</span><span>T</span><span>W</span><span>T</span><span>F</span><span>S</span>" + cells + "</div>" + "<h4>" + esc(Date(calSel + "T12:00:00").toLocaleDateString([], {"weekday": "long", "month": "long", "day": "numeric"})) + "</h4>" + "<div class=\"wm-daylist\">" + (dayNotes.map(map_n).join("") if dayNotes.length else "<p class=\"wm-note\">No notes on this day yet!</p>") + "</div>" + "<button type=\"button\" class=\"wf-gel\" id=\"wm-openday\">" + vi("calendar-check") + ("Open this day's journal note" if journal[calSel] else "Start a journal note for this day") + "</button>"
    def dialog_fn_body_3(body):
        def onclick_2(e):
            mo = e.target.closest("[data-m]")
            if mo:
                v = Number(mo.dataset.m)
                if v == 0:
                    calM = Date()
                    calM.setDate(1)
                    calSel = todayK
                else:
                    calM = Date(calM.getFullYear(), calM.getMonth() + v, 1)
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
        body.onclick = onclick_2
    WF.dialog("Calendar", html, dialog_fn_body_3)
# ---------- templates ----------
TEMPLATES = [["Meeting notes", "Agenda, notes, decisions and who does what", "# Meeting notes\n**Date:** {date}\n**With:** \n\n## Agenda\n- First topic\n- Second topic\n\n## Notes\n\n## Decisions\n- \n\n## Action items\n- [ ] Who does what, by when?", ["meeting"]], ["Weekly review", "Look back, look ahead, reset", "# Weekly review\n**Week of {date}**\n\n## What went well\n- \n\n## What was hard\n- \n\n## Next week\n- [ ] Top priority\n- [ ] Second priority\n- [ ] One small joy\n\n## Notes to my future self\n", ["review"]], ["Project plan", "Goal, steps, risks and a progress bar", "# Project plan\n::progress 10% Progress\n\n## The goal\nWhat does done look like?\n\n## Steps\n- [ ] Step one\n- [ ] Step two\n- [ ] Step three\n\n## Risks\n- What could go wrong?\n\n## Links and notes\n", ["project"]], ["Book notes", "Quotes, ideas and a rating", "# Book notes\n**Title:** \n**Author:** \n**Finished:** {date}\n::rating 4/5 My rating\n\n## In one sentence\n\n## Best quotes\n> A line worth keeping\n\n## Ideas I want to use\n- [ ] \n", ["books"]], ["Recipe", "Ingredients, steps and a timer", "# Recipe\n**Serves:** 4    **Time:** 30 minutes\n\n## Ingredients\n- [ ] \n- [ ] \n- [ ] \n\n## Steps\n1. \n2. \n3. \n\n## Tips\n::note Good to know\nWrite what you would change next time.\n::end", ["recipes"]], ["Decision log", "Options, pros and cons, the call", "# Decision\n**Date:** {date}\n\n## The question\n\n## Options\n::proscons Option A\n+ A good thing\n- A not so good thing\n::end\n\n## The call\n\n## Why\n", ["decisions"]], ["Brainstorm", "Wild ideas first, sorting later", "# Brainstorm\n**Topic:** \n\n## Wild ideas (no judging!)\n- \n- \n- \n\n## Favorites\n- [ ] \n\n## Next small step\n", ["ideas"]], ["Study notes", "Key terms, a summary and a quiz", "# Study notes\n**Subject:** \n**Date:** {date}\n\n## Key terms\n- **Term:** what it means\n\n## Summary\n\n## Quiz myself\n::quiz A question to test myself?\n* A wrong answer\n* [x] The right answer\n* Another wrong answer\n::end", ["study"]], ["Trip plan", "Countdown, packing list and ideas", "# Trip plan\n::countdown 2027-01-01 Departure\n\n## Packing\n- [ ] Passport\n- [ ] Charger\n- [ ] Comfortable shoes\n\n## Places to see\n- \n\n## Bookings\n- \n", ["travel"]], ["Daily planner", "Top three, schedule and a gratitude line", "# Daily plan\n**{date}**\n\n## Top three\n- [ ] \n- [ ] \n- [ ] \n\n## Schedule\n- 09:00 \n- 13:00 \n- 17:00 \n\n## One good thing today\n", ["planner"]]]
def userTpl():
    try:
        return JSON.parse(LS("waterflow2_templates") or "[]") or []
    except Exception as e:
        return []
def saveTpl(a):
    return LS("waterflow2_templates", JSON.stringify(a))
def fillDate(t):
    return t.replace(regex(r"\{date\}", "g"), Date().toLocaleDateString([], {"weekday": "long", "year": "numeric", "month": "long", "day": "numeric"}))
def templatesDialog(insertMode):
    mine = userTpl()
    def card(t, i, user):
        return "<button type=\"button\" class=\"wm-tcard\" data-i=\"" + i + "\" data-user=\"" + (1 if user else 0) + "\"><b>" + esc(t[0]) + "</b><span>" + esc(t[1]) + "</span>" + ("<em data-del=\"" + i + "\" title=\"Delete this template\">" + vi("x") + "</em>" if user else "") + "</button>"
    def map_t_2(t, i):
        return card(t, i, False)
    def map_t_3(t, i):
        return card([t.name, t.desc or "Your own template"], i, True)
    html = "<p class=\"wm-note\">" + ("Pick one to add to the end of this note!" if insertMode else "Pick one to start a new note from it!") + "</p><div class=\"wm-tgrid\">" + TEMPLATES.map(map_t_2).join("") + "</div>" + "<h4>Your templates</h4><div class=\"wm-tgrid\">" + (mine.map(map_t_3).join("") if mine.length else "<p class=\"wm-note\">Open a note and run \"Save this note as a template\" (Ctrl+K) to keep it here!</p>") + "</div>"
    def dialog_fn_body_4(body):
        def on_click_7(e):
            del_ = e.target.closest("[data-del]")
            if del_:
                e.stopPropagation()
                a = userTpl()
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
                WF.toast("Added the " + tpl.name + " template!")
                return
            PK = WF.PK()
            pk = WF.newLang() == "pk" and PK
            short = Date().toLocaleDateString([], {"month": "short", "day": "numeric"})
            n = WF.newNote({"title": tpl.name + ", " + short if tpl.name == "Daily planner" or tpl.name == "Meeting notes" or tpl.name == "Weekly review" else tpl.name, "text": PK.toPK(kd) if pk else kd, "tags": (tpl.tags or []).slice(), "lang": "pk" if pk else "kd"}, True)
            WF.toast("New note from the " + tpl.name + " template!")
            return n
        body.addEventListener("click", on_click_7)
    WF.dialog("Add a template to this note" if insertMode else "Start from a template", html, dialog_fn_body_4)
def saveAsTemplate():
    n = WF.cur()
    if not n:
        return
    WF.readMode()
    PK = WF.PK()
    kd = PK.toKD(n.text or "") if WF.isPK(n) and PK else n.text or ""
    def dialog_fn_2():
        def on_click_8():
            a = userTpl()
            a.push({"name": $("wm-tname").value.trim() or "My template", "desc": $("wm-tdesc").value.trim(), "kd": kd, "tags": (n.tags or []).slice()})
            saveTpl(a)
            WF.closeDialog()
            WF.toast("Saved! Find it under Templates!")
        $("wm-tsave").addEventListener("click", on_click_8)
    WF.dialog("Save as a template", "<label class=\"wm-field\"><span>Template name</span><input type=\"text\" id=\"wm-tname\" maxlength=\"40\" value=\"" + esc(WF.titleOf(n)) + "\"></label><label class=\"wm-field\"><span>Short description</span><input type=\"text\" id=\"wm-tdesc\" maxlength=\"80\" placeholder=\"What is it for?\"></label><button type=\"button\" class=\"wf-gel\" id=\"wm-tsave\">" + vi("layout-template") + "Save template</button>", dialog_fn_2)
# ---------- stats ----------
def statsDialog():
    ns = notes()
    lg = logRead()
    def reduce_a(a, n):
        return a + WF.words(n.text)
    totalWords = ns.reduce(reduce_a, 0)
    days = Set()
    def each_n_3(n):
        days.add(dayKey(n.created))
        days.add(dayKey(n.updated))
    ns.forEach(each_n_3)
    def each_k(k):
        if lg[k] > 0:
            days.add(k)
    Object.keys(lg).forEach(each_k)
    streak = 0
    d = Date()
    if not days.has(dayKey(d)):
        d.setDate(d.getDate() - 1)
    while days.has(dayKey(d)):
        streak += 1
        d.setDate(d.getDate() - 1)
    bars = []
    cfor let i = 13; i >= 0; i -= 1:
        dd = Date()
        dd.setDate(dd.getDate() - i)
        const k = dayKey(dd)
        bars.push([k, lg[k] or 0, dd])
    def map_b(b):
        return b[1]
    max = Math.max(50, *bars.map(map_b))
    def map_b_2(b, i):
        h = Math.round(b[1] / max * 62)
        return "<rect x=\"" + (i * 20 + 3) + "\" y=\"" + (70 - h) + "\" width=\"14\" height=\"" + Math.max(2, h) + "\" rx=\"4\" class=\"" + ("now" if i == 13 else "") + "\"><title>" + esc(b[2].toLocaleDateString([], {"month": "short", "day": "numeric"})) + ": " + b[1] + " words</title></rect><text x=\"" + (i * 20 + 10) + "\" y=\"85\" text-anchor=\"middle\">" + b[2].getDate() + "</text>"
    svg = "<svg class=\"wm-chart\" viewBox=\"0 0 280 90\" role=\"img\" aria-label=\"Words written in the last 14 days\">" + bars.map(map_b_2).join("") + "</svg>"
    tc = {}
    def each_n_4(n):
        def each_t_2(t):
            tc[t] = (tc[t] or 0) + 1
        return (n.tags or []).forEach(each_t_2)
    ns.forEach(each_n_4)
    def compare_a(a, b):
        return tc[b] - tc[a]
    tags = Object.keys(tc).sort(compare_a).slice(0, 8)
    def compare_a_2(a, b):
        return WF.words(b.text) - WF.words(a.text)
    longest = ns.slice().sort(compare_a_2).slice(0, 5)
    def tile(n, l):
        return "<div class=\"wm-tile\"><b>" + n + "</b><span>" + l + "</span></div>"
    def keep_t_3(t):
        return not t.done
    def map_t_4(t):
        return "<span>#" + esc(t) + " <b>" + tc[t] + "</b></span>"
    def map_n_2(n):
        return "<button type=\"button\" class=\"wm-link wm-row\" data-note=\"" + esc(n.id) + "\"><span>" + esc(WF.titleOf(n)) + "</span><i>" + plural(WF.words(n.text), "word") + "</i></button>"
    html = "<div class=\"wm-tiles\">" + tile(ns.length, "notes") + tile(totalWords.toLocaleString(), "words") + tile(streak, "day streak" if streak == 1 else "day streak") + tile(allTasks().filter(keep_t_3).length, "open tasks") + "</div>" + "<h4>Words written, last 14 days</h4>" + svg + "<h4>Top tags</h4><div class=\"wm-tags\">" + (tags.map(map_t_4).join("") if tags.length else "<p class=\"wm-note\">Add tags to your notes and they appear here!</p>") + "</div>" + "<h4>Longest notes</h4>" + longest.map(map_n_2).join("")
    def dialog_fn_body_5(body):
        def on_click_9(e):
            l = e.target.closest("[data-note]")
            if l:
                WF.closeDialog()
                WF.readMode()
                WF.open(l.dataset.note)
        body.addEventListener("click", on_click_9)
    WF.dialog("Your writing", html, dialog_fn_body_5)
# ---------- find and replace in this note ----------
lastFind = {"f": "", "r": "", "c": False, "w": False}
def findDialog():
    n = WF.cur()
    if not n:
        WF.toast("Open a note first!")
        return
    def dialog_fn_3():
        $("wm-ff").value = lastFind.f
        $("wm-fr").value = lastFind.r
        $("wm-fc").checked = lastFind.c
        $("wm-fw").checked = lastFind.w
        def re():
            lastFind = {"f": $("wm-ff").value, "r": $("wm-fr").value, "c": $("wm-fc").checked, "w": $("wm-fw").checked}
            if not lastFind.f:
                return None
            s = escRe(lastFind.f)
            return RegExp("\\b" + s + "\\b" if lastFind.w else s, "g" if lastFind.c else "gi")
        def count():
            WF.readMode()
            r = re()
            m = (n.text or "").match(r) if r else None
            $("wm-fn").textContent = "Type something to find!" if not r else (plural(m.length, "match") + " in this note!" if m else "No matches!")
        def each_id(id):
            return $(id).addEventListener("input", count)
        ["wm-ff", "wm-fc", "wm-fw"].forEach(each_id)
        def on_click_10():
            WF.readMode()
            r = re()
            if not r:
                return
            k = (n.text.match(r) or []).length
            if not k:
                WF.toast("No matches!")
                return
            snap(n, True)
            def replace_2():
                return lastFind.r
            n.text = n.text.replace(r, replace_2)
            WF.touch(n)
            WF.closeDialog()
            WF.loadMode()
            WF.afterTextChange(False)
            WF.renderList()
            WF.toast("Replaced " + plural(k, "match") + "! (The old version is in History.)")
        $("wm-fgo").addEventListener("click", on_click_10)
        def later_3():
            return $("wm-ff").focus()
        setTimeout(later_3, 30)
        count()
    WF.dialog("Find and replace in this note", "<label class=\"wm-field\"><span>Find</span><input type=\"text\" id=\"wm-ff\" spellcheck=\"false\"></label><label class=\"wm-field\"><span>Replace with</span><input type=\"text\" id=\"wm-fr\" spellcheck=\"false\"></label><label class=\"wm-check\"><input type=\"checkbox\" id=\"wm-fc\"> Match upper and lower case</label><label class=\"wm-check\"><input type=\"checkbox\" id=\"wm-fw\"> Whole words only</label><p class=\"wm-note\" id=\"wm-fn\">Type something to find!</p><button type=\"button\" class=\"wf-gel\" id=\"wm-fgo\">" + vi("replace") + "Replace all</button>", dialog_fn_3)
# ---------- quick capture ----------
def captureDialog():
    def dialog_fn_4():
        def go():
            t = $("wm-cap").value.trim()
            if not t:
                return
            def find_b_2(b):
                return b.name == "Inbox"
            nb = WF.nbs().find(find_b_2)
            if not nb:
                nb = {"id": WF.uid(), "name": "Inbox", "color": WF.COLORS[2]}
                WF.nbs().push(nb)
                WF.saveNbs()
            first = t.split("\n")[0].replace(regex(r"^[#\s\-*]+", ""), "").slice(0, 60)
            PK = WF.PK()
            pk = WF.newLang() == "pk" and PK
            WF.newNote({"title": first, "nb": nb.id, "tags": ["inbox"], "text": PK.toPK(t) if pk else t, "lang": "pk" if pk else "kd"}, False)
            WF.closeDialog()
            WF.renderAll()
            WF.toast("Saved to your Inbox!")
        $("wm-capgo").addEventListener("click", go)
        def on_keydown_2(e):
            if (e.metaKey or e.ctrlKey) and e.key == "Enter":
                go()
        $("wm-cap").addEventListener("keydown", on_keydown_2)
        def later_4():
            return $("wm-cap").focus()
        setTimeout(later_4, 30)
    WF.dialog("Quick capture", "<p class=\"wm-note\">Jot it down now, sort it later! It lands in your Inbox notebook.</p><textarea id=\"wm-cap\" rows=\"6\" placeholder=\"What is on your mind?\"></textarea><button type=\"button\" class=\"wf-gel\" id=\"wm-capgo\">" + vi("inbox") + "Save to Inbox</button>", dialog_fn_4)
# ---------- typewriter mode ----------
def applyType():
    document.body.classList.toggle("wm-type", not not WF.settings().type)
def centerCaret():
    if not WF.settings().type or not WF.cur():
        return
    if WF.mode() == "source":
        ta = $("wf-source")
        if document.activeElement != ta:
            return
        ratio = ta.selectionStart / Math.max(1, ta.value.length)
        ta.scrollTop = Math.max(0, ratio * ta.scrollHeight - ta.clientHeight / 2)
        $("wf-hl").scrollTop = ta.scrollTop
    elif WF.mode() == "visual":
        v = $("wf-visual")
        s = window.getSelection()
        if not s or not s.rangeCount or not v.contains(s.anchorNode):
            return
        r = s.getRangeAt(0).cloneRange()
        r.collapse(True)
        rect = r.getClientRects()[0]
        if not rect:
            el = s.anchorNode.parentElement if s.anchorNode.nodeType == 3 else s.anchorNode
            rect = el and el.getBoundingClientRect()
        if not rect:
            return
        vr = v.getBoundingClientRect()
        delta = rect.top - (vr.top + vr.height * 0.45)
        if Math.abs(delta) > 24:
            v.scrollTop += delta
def each_ev(ev):
    $("wf-visual").addEventListener(ev, centerCaret)
    $("wf-source").addEventListener(ev, centerCaret)
["input", "keyup"].forEach(each_ev)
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
    def opts(a, sel):
        def map_x_2(x):
            return "<option value=\"" + x + "\"" + (" selected" if x == sel else "") + ">" + x[0].toUpperCase() + x.slice(1) + "</option>"
        return a.map(map_x_2).join("")
    def dialog_fn_5():
        def src():
            p = [$("wm-bt").value.replace(regex(r"[{}|\n]", "g"), " ").trim(), $("wm-bc").value, $("wm-bs").value]
            if $("wm-bi").value:
                p.push($("wm-bi").value)
            if $("wm-bz").value != "md":
                p.push($("wm-bz").value)
            return "{badge " + p.join(" | ") + "}"
        def draw():
            b = $("wm-bp")
            b.textContent = src()
            try:
                if window.KeydownNext:
                    window.KeydownNext.apply(b)
            except Exception as e:
                pass
        def each_id_2(id):
            $(id).addEventListener("input", draw)
            $(id).addEventListener("change", draw)
        ["wm-bt", "wm-bc", "wm-bs", "wm-bi", "wm-bz"].forEach(each_id_2)
        def on_click_11():
            s = src()
            WF.closeDialog()
            def insert_text_fn():
                return s + " "
            WF.insertText(None, insert_text_fn)
        $("wm-bgo").addEventListener("click", on_click_11)
        draw()
    WF.dialog("Insert a badge", "<div class=\"wm-badgeprev\" id=\"wm-bp\"></div><label class=\"wm-field\"><span>Words (empty for just the icon)</span><input type=\"text\" id=\"wm-bt\" value=\"New\" maxlength=\"30\"></label><div class=\"wm-two\"><label class=\"wm-field\"><span>Color</span><select id=\"wm-bc\">" + opts(BADGE_COLORS, "blue") + "</select></label><label class=\"wm-field\"><span>Style</span><select id=\"wm-bs\">" + opts(BADGE_STYLES, "soft") + "</select></label></div><div class=\"wm-two\"><label class=\"wm-field\"><span>Icon</span><select id=\"wm-bi\"><option value=\"\">None</option>" + opts(BADGE_ICONS, "star") + "</select></label><label class=\"wm-field\"><span>Size</span><select id=\"wm-bz\"><option value=\"xs\">Tiny</option><option value=\"sm\">Small</option><option value=\"md\" selected>Normal</option><option value=\"lg\">Large</option></select></label></div><button type=\"button\" class=\"wf-gel\" id=\"wm-bgo\">" + vi("badge-check") + "Insert badge</button>", dialog_fn_5)
def linkPicker():
    cur = WF.cur()
    def keep_n_3(n):
        return n != cur
    def compare_a_3(a, b):
        return b.updated - a.updated
    list = notes().filter(keep_n_3).sort(compare_a_3)
    def dialog_fn_body_6(body):
        def draw():
            q = $("wm-lq").value.trim().toLowerCase()
            def keep_n_4(n):
                return not q or WF.titleOf(n).toLowerCase().includes(q)
            hits = list.filter(keep_n_4).slice(0, 40)
            def map_n_3(n):
                return "<button type=\"button\" data-id=\"" + esc(n.id) + "\">" + vi("file-text") + "<span>" + esc(WF.titleOf(n)) + "</span></button>"
            $("wm-ll").innerHTML = hits.map(map_n_3).join("") + ("<button type=\"button\" data-new=\"1\">" + vi("plus") + "<span>Make a new note called \"" + esc($("wm-lq").value.trim()) + "\"</span></button>" if q else "") or "<p class=\"wm-note\">No other notes yet!</p>"
        $("wm-lq").addEventListener("input", draw)
        def on_click_12(e):
            b = e.target.closest("button[data-id], button[data-new]")
            if not b:
                return
            let t
            if b.dataset.new:
                t = $("wm-lq").value.trim()
            else:
                def find_x_5(x):
                    return x.id == b.dataset.id
                n = WF.notes().find(find_x_5)
                t = n and WF.titleOf(n)
            if not t:
                return
            WF.closeDialog()
            if WF.mode() == "source":
                def insert_text_fn_sel(sel):
                    return "[[" + t + ("|" + sel if sel and sel != t else "") + "]] "
                WF.insertText(None, insert_text_fn_sel)
                return
            def insert_text_fn_sel_2(sel):
                const n = findByTitle(t)
                return "[" + (sel or t) + "](#" + ("n=" + n.id if n else "new=" + encodeURIComponent(t)) + ") "
            WF.insertText(None, insert_text_fn_sel_2)
        body.addEventListener("click", on_click_12)
        draw()
        def later_5():
            return $("wm-lq").focus()
        setTimeout(later_5, 30)
    WF.dialog("Link to a note", "<input type=\"text\" id=\"wm-lq\" class=\"wm-search\" placeholder=\"Search your notes\" autocomplete=\"off\"><div class=\"wm-picklist\" id=\"wm-ll\"></div>", dialog_fn_body_6)
def insertMenu(anchor):
    now = Date()
    def fn_4():
        def insert_text_fn_2():
            return now.toLocaleDateString([], {"weekday": "long", "year": "numeric", "month": "long", "day": "numeric"})
        return WF.insertText(None, insert_text_fn_2)
    def fn_5():
        def insert_text_fn_3():
            return Date().toLocaleTimeString([], {"hour": "numeric", "minute": "2-digit"})
        return WF.insertText(None, insert_text_fn_3)
    def fn_6():
        return WF.insertText("- [ ] First thing\n- [ ] Second thing\n- [ ] Third thing")
    def fn_7():
        return WF.insertText("::toc 3 Contents")
    def fn_8():
        return WF.insertText("::wordcount")
    def fn_9():
        return WF.insertText("::note Good to know\nThe words go here.\n::end")
    def fn_10():
        return WF.insertText("::warning Careful\nThe words go here.\n::end")
    def fn_11():
        return templatesDialog(True)
    WF.menu(anchor, [["Link to a note…", linkPicker], "-", ["Today's date", fn_4], ["The time", fn_5], "-", ["Checklist", fn_6], ["Table of contents", fn_7], ["Word count", fn_8], ["Note box", fn_9], ["Warning box", fn_10], ["Badge…", badgeDialog], "-", ["Template…", fn_11]])
def mountInsertButton():
    t = $("wf-tools")
    if not t or t.querySelector("[data-t=\"wm\"]"):
        return
    b = document.createElement("button")
    b.type = "button"
    b.dataset.t = "wm"
    b.className = "wm-plus"
    b.title = "More to insert: links, date, table of contents, badges and more"
    b.innerHTML = vi("plus") + "More"
    t.appendChild(b)
def on_click_13(e):
    b = e.target.closest("[data-t=\"wm\"]")
    if b:
        e.stopPropagation()
        insertMenu(b)
$("wf-tools").addEventListener("click", on_click_13, True)
MutationObserver(mountInsertButton).observe($("wf-tools"), {"childList": True})
# ---------- little commands ----------
def randomNote():
    ns = notes()
    if not ns.length:
        return
    WF.readMode()
    WF.openNote(ns[Math.floor(Math.random() * ns.length)])
def oldNote():
    def keep_n_5(n):
        return not n.scratch
    def compare_a_4(a, b):
        return a.updated - b.updated
    ns = notes().filter(keep_n_5).sort(compare_a_4)
    if not ns.length:
        return
    WF.readMode()
    WF.openNote(ns[0])
    WF.toast("The note you have not touched for longest!")
def copyText(t, msg):
    try:
        def then_2():
            return WF.toast(msg)
        def then_3():
            return WF.toast("The browser would not let me copy!")
        navigator.clipboard.writeText(t).then(then_2, then_3)
    except Exception as e:
        WF.toast("The browser would not let me copy!")
def commands():
    cur = WF.cur()
    def fn_12():
        return binderDialog()
    def fn_13():
        return templatesDialog(False)
    def fn_14():
        return tasksDialog()
    def fn_15():
        return startTimer(25)
    c = [["New binder", "", fn_12], ["Templates: start a note from one", "", fn_13], ["Tasks from every note", "", fn_14], ["Calendar", "", calDialog], ["Your writing stats", "", statsDialog], ["Quick capture to the Inbox", "Ctrl+Alt+Q", captureDialog], ["Daily word goal…", "", goalDialog], ["Focus timer: 25 minutes", "", fn_15], ["Typewriter mode", "", toggleType], ["Open a random note", "", randomNote], ["Open the note you have not touched longest", "", oldNote]]
    if cur:
        def fn_16():
            return copyText("[[" + WF.titleOf(cur) + "]]", "Copied! Paste it into any note to link here!")
        def fn_17():
            WF.readMode()
            copyText(WF.plain(cur.text), "Copied the words of this note!")
        c.push(["History of this note", "", historyDialog], ["Find and replace in this note", "", findDialog], ["Save this note as a template", "", saveAsTemplate], ["Insert a link to another note", "", linkPicker], ["Insert a badge", "", badgeDialog], ["Copy a [[link]] to this note", "", fn_16], ["Copy this note as plain text", "", fn_17])
    return c
# ---------- hooks the app calls ----------
backT = 0
def opened(n):
    if not n or n.scratch:
        renderBack()
        return
    h = n.history
    last = h and h[h.length - 1]
    if not last or Date.now() - last.t > 60000:
        snap(n, True)
    if lastWords[n.id] == None:
        lastWords[n.id] = WF.words(n.text)
    renderBack()
    goalChip()
def changed(n, save):
    if not n or n.scratch:
        return
    if save:
        snap(n, False)
        addWords(n, True)
        clearTimeout(backT)
        backT = setTimeout(renderBack, 900)
# ---------- the rail buttons and footer chips ----------
def mountRail():
    rb = document.querySelector(".wf-railbtns")
    if not rb or $("wm-rail"):
        return
    row = document.createElement("div")
    row.className = "wf-railbtns wm-rail"
    row.id = "wm-rail"
    def map_b_3(b):
        return "<button type=\"button\" class=\"wf-ghost\" data-wm=\"" + b[0] + "\" title=\"" + b[3] + "\">" + vi(b[1]) + b[2] + "</button>"
    row.innerHTML = [["tasks", "list-checks", "Tasks", "Every checkbox from every note"], ["cal", "calendar-days", "Calendar", "Your journal by month"], ["tpl", "layout-template", "Templates", "Start a note from a template"], ["stats", "chart-column", "Writing", "Streaks and words per day"]].map(map_b_3).join("")
    rb.parentNode.insertBefore(row, rb)
    def on_click_14(e):
        b = e.target.closest("[data-wm]")
        if not b:
            return
        js(r"""({ tasks: () => tasksDialog(), cal: calDialog, tpl: () => templatesDialog(false), stats: statsDialog })[b.dataset.wm]();""")
    row.addEventListener("click", on_click_14)
def mountFoot():
    foot = document.querySelector(".wf-foot")
    if not foot or $("wm-goal"):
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
    def each_x(x):
        return foot.insertBefore(x, when)
    [start, tm, goal].forEach(each_x)
    goal.addEventListener("click", goalDialog)
    def on_click_15():
        return timerMenu(tm)
    tm.addEventListener("click", on_click_15)
    def on_click_16():
        return timerMenu(start)
    start.addEventListener("click", on_click_16)
    goalChip()
    timerChip()
def on_keydown_3(e):
    if (e.ctrlKey or e.metaKey) and e.altKey and e.key.toLowerCase() == "q":
        e.preventDefault()
        captureDialog()
document.addEventListener("keydown", on_keydown_3)
# ---------- binders: colored clear folders that hold notebooks ----------
BINDER_COLORS = [["Red", "#e5484d"], ["Orange", "#f76b15"], ["Yellow", "#f5b800"], ["Green", "#2fb560"], ["Teal", "#14b8a6"], ["Blue", "#1b7fe0"], ["Purple", "#7c4dff"], ["Pink", "#ec4899"], ["Gray", "#64748b"], ["Maroon", "#9f1239"], ["Coral", "#ff6b57"], ["Gold", "#d4a017"], ["Lime", "#84cc16"], ["Sky", "#0ea5e9"], ["Indigo", "#4f46e5"], ["Brown", "#92643a"]]
PASTEL_COLORS = [["Pastel rose", "#ffc2cf"], ["Pastel peach", "#ffd3b6"], ["Pastel apricot", "#ffe0a8"], ["Pastel butter", "#fff3a6"], ["Pastel lemon", "#eef7a0"], ["Pastel mint", "#bff0cf"], ["Pastel sage", "#cfe5c1"], ["Pastel seafoam", "#b6efe1"], ["Pastel aqua", "#b4ecf2"], ["Pastel sky", "#bfe0ff"], ["Pastel periwinkle", "#c7cdff"], ["Pastel lavender", "#dcc8ff"], ["Pastel lilac", "#eac4f6"], ["Pastel blush", "#ffc8e8"], ["Pastel cloud", "#dfe6ee"], ["Pastel sand", "#f0e0c8"]]
# light colors get dark words on the tab and a darker edge so the folder still shows up
def binderTone(hex):
    m = regex(r"^#([0-9a-f]{6})$", "i").exec(hex or "")
    if not m:
        return {"ink": "#fff", "edge": hex or "#e5484d"}
    def map_i(i):
        return parseInt(m[1].substr(i, 2), 16)
    v = [0, 2, 4].map(map_i)
    lum = (0.299 * v[0] + 0.587 * v[1] + 0.114 * v[2]) / 255
    light = lum > 0.7
    k = 0.72 if light else 1
    def map_c(c):
        return Math.round(c * k).toString(16).padStart(2, "0")
    return {"ink": "#16324a" if light else "#fff", "edge": "#" + v.map(map_c).join(""), "light": light}
BINDER_STYLES = [["clear", "Clear plastic"], ["solid", "Solid"], ["frosted", "Frosted"], ["glossy", "Glossy"], ["manila", "Manila"], ["leather", "Leather"], ["ring", "Ring binder"], ["neon", "Neon"]]
PAPER = "#9ad8ee"
def binders():
    try:
        return JSON.parse(LS("waterflow2_binders") or "[]") or []
    except Exception as e:
        return []
def saveBinders(a):
    return LS("waterflow2_binders", JSON.stringify(a))
def binderById(id):
    def find_b_3(b):
        return b.id == id
    return binders().find(find_b_3) or None
def inBinder(n, id):
    def find_x_6(x):
        return x.id == n.nb
    nb = WF.nbs().find(find_x_6)
    return not not nb and nb.binder == id
def nbsOf(id):
    def keep_x(x):
        return x.binder == id
    return WF.nbs().filter(keep_x)
# the three papers you see inside: the most recently used notebooks (in their own color), then the latest notes
def paperItems(nbList):
    def stamp(nb):
        def keep_n_6(n):
            return n.nb == nb.id
        def reduce_a_2(a, n):
            return Math.max(a, n.updated or 0)
        return notes().filter(keep_n_6).reduce(reduce_a_2, 0)
    def compare_a_5(a, b):
        return stamp(b) - stamp(a)
    sorted = nbList.slice().sort(compare_a_5)
    def map_nb(nb):
        return {"label": nb.name, "color": nb.color or PAPER}
    items = sorted.slice(0, 3).map(map_nb)
    if items.length < 3:
        def map_x_3(x):
            return x.id
        ids = Set(nbList.map(map_x_3))
        def keep_n_7(n):
            return ids.has(n.nb)
        def compare_a_6(a, b):
            return b.updated - a.updated
        def each_n_5(n):
            def find_x_7(x):
                return x.id == n.nb
            nb = nbList.find(find_x_7)
            items.push({"label": WF.titleOf(n), "color": n.color or nb and nb.color or PAPER, "note": True})
        notes().filter(keep_n_7).sort(compare_a_6).slice(0, 3 - items.length).forEach(each_n_5)
    return items
# one clear plastic folder: a tinted back with a label tab, papers peeking out, a see-through front over them
def folderHtml(name, color, items, sub, cls, style):
    rot = ["-0.8deg", "0.7deg", "-0.9deg"]
    left = ["9%", "5%", "2%"]
    top = [35, 23, 11]
    def map_it(it, ri):
        i = items.slice(0, 3).length - 1 - ri
        # the first item is the front-most paper
        return "<b class=\"wm-paper" + (" note" if it.note else "") + "\" style=\"--pc:" + it.color + ";left:" + left[i] + ";top:" + top[i] + "px;transform:rotate(" + rot[i] + ")\"><i></i><span>" + esc(it.label) + "</span></b>"
    papers = items.slice(0, 3).reverse().map(map_it).join("")
    tone = binderTone(color)
    def any_x(x):
        return x[0] == style
    return "<span class=\"wm-bind wm-st-" + (style if BINDER_STYLES.some(any_x) else "clear") + " " + (cls or "") + (" light" if tone.light else "") + "\" style=\"--bc:" + color + ";--bd:" + tone.edge + ";--bi:" + tone.ink + "\"><span class=\"wm-bk\"><em class=\"wm-tab\"><span>" + esc(name) + "</span></em></span>" + "<span class=\"wm-papers\">" + papers + "</span><span class=\"wm-fr\"></span><span class=\"wm-rings\"><i></i><i></i><i></i></span>" + "<span class=\"wm-foot\"><small>" + esc(sub) + "</small></span></span>"
def subOf(b):
    def map_x_4(x):
        return x.id
    def keep_n_8(n):
        return ids.has(n.nb)
    list = nbsOf(b.id)
    ids = Set(list.map(map_x_4))
    count = notes().filter(keep_n_8).length
    return plural(list.length, "notebook") + ", " + plural(count, "note") if list.length else "Empty: add notebooks"
def railBinders():
    box = $("wm-binders")
    if not box:
        return
    st = WF.stream()
    bs = binders()
    def map_b_4(b):
        return "<button type=\"button\" class=\"wm-bbtn" + (" on" if st.kind == "binder" and st.id == b.id else "") + "\" data-id=\"" + esc(b.id) + "\" title=\"Open " + esc(b.name) + " (right click to change it)\">" + folderHtml(b.name, b.color, paperItems(nbsOf(b.id)), subOf(b), "", b.style) + "</button>"
    box.innerHTML = bs.map(map_b_4).join("") if bs.length else "<p class=\"wm-note wm-none\">Binders hold notebooks together. Press + to make one!</p>"
def mountBinders():
    if $("wm-binders"):
        return
    nbsec = $("wf-addnb") and $("wf-addnb").closest(".wf-sect")
    if not nbsec:
        return
    nbsec.insertAdjacentHTML("beforebegin", "<div class=\"wf-sect\"><span>Binders</span><button type=\"button\" class=\"wf-mini\" id=\"wm-addbinder\" title=\"New binder\">" + vi("plus") + "</button></div><div class=\"wm-binders\" id=\"wm-binders\"></div>")
    def on_click_17():
        return binderDialog()
    $("wm-addbinder").addEventListener("click", on_click_17)
    def on_click_18(e):
        b = e.target.closest(".wm-bbtn")
        if not b:
            return
        WF.readMode()
        WF.setStream({"kind": "binder", "id": b.dataset.id})
        document.body.dataset.rail = ""
    $("wm-binders").addEventListener("click", on_click_18)
    def on_contextmenu(e):
        b = e.target.closest(".wm-bbtn")
        if b:
            e.preventDefault()
            binderDialog(b.dataset.id)
    $("wm-binders").addEventListener("contextmenu", on_contextmenu)
def binderDialog(id):
    def find_b_4(b):
        return b.id == id
    all = binders()
    old = all.find(find_b_4) if id else None
    if id and not old:
        return
    def map_x_5(x):
        return x.id
    draft = {"name": old.name if old else "New binder", "color": old.color if old else BINDER_COLORS[0][1], "style": old.style if old and old.style else "clear", "nbs": nbsOf(id).map(map_x_5) if old else []}
    nbList = WF.nbs()
    def map_x_6(x):
        return "<button type=\"button\" data-s=\"" + x[0] + "\">" + x[1] + "</button>"
    def map_c_2(c):
        return "<button type=\"button\" data-c=\"" + c[1] + "\" title=\"" + c[0] + "\" style=\"--bc:" + c[1] + "\"></button>"
    def map_c_3(c):
        return "<button type=\"button\" data-c=\"" + c[1] + "\" title=\"" + c[0] + "\" style=\"--bc:" + c[1] + "\"></button>"
    def map_nb_2(nb):
        return "<label class=\"wm-check\"><input type=\"checkbox\" value=\"" + esc(nb.id) + "\"><i style=\"background:" + (nb.color or PAPER) + "\"></i><span>" + esc(nb.name) + "</span>" + ("<small>now in " + esc(binderById(nb.binder).name) + "</small>" if nb.binder and nb.binder != id and binderById(nb.binder) else "") + "</label>"
    html = "<div class=\"wm-bprev\" id=\"wm-bprev\"></div>" + "<label class=\"wm-field\"><span>Label (the name on the tab)</span><input type=\"text\" id=\"wm-bname\" maxlength=\"28\"></label>" + "<div class=\"wm-field\"><span>Style</span><div class=\"wm-bstyles\" id=\"wm-bstyles\">" + BINDER_STYLES.map(map_x_6).join("") + "</div></div>" + "<div class=\"wm-field\"><span>Folder color</span><div class=\"wm-bcols\" id=\"wm-bcols\">" + BINDER_COLORS.map(map_c_2).join("") + "</div></div>" + "<div class=\"wm-field\"><span>Pastel colors</span><div class=\"wm-bcols\" id=\"wm-bpastel\">" + PASTEL_COLORS.map(map_c_3).join("") + "</div></div>" + "<div class=\"wm-field\"><span>Notebooks inside</span>" + ("<div class=\"wm-bnbs\" id=\"wm-bnbs\">" + nbList.map(map_nb_2).join("") + "</div>" if nbList.length else "<p class=\"wm-note\">You have no notebooks yet. Make one with the + next to Notebooks, then come back!</p>") + "</div>" + "<div class=\"wm-bbar\"><button type=\"button\" class=\"wf-gel\" id=\"wm-bsave\">" + vi("check") + ("Save binder" if old else "Make binder") + "</button>" + ("<button type=\"button\" class=\"wf-gel wf-red\" id=\"wm-bdel\">" + vi("trash") + "Delete binder</button>" if old else "") + "</div>"
    def dialog_fn_body_7(body):
        $("wm-bname").value = draft.name
        def each_c(c):
            c.checked = draft.nbs.includes(c.value)
        body.querySelectorAll("#wm-bnbs input").forEach(each_c)
        def draw():
            def keep_nb(nb):
                return draft.nbs.includes(nb.id)
            list = nbList.filter(keep_nb)
            $("wm-bprev").innerHTML = folderHtml(draft.name or "Binder", draft.color, paperItems(list), plural(list.length, "notebook") if list.length else "Empty", "big", draft.style)
            def each_b_2(b):
                return b.classList.toggle("on", b.dataset.s == draft.style)
            body.querySelectorAll("#wm-bstyles button").forEach(each_b_2)
            def each_b_3(b):
                return b.classList.toggle("on", b.dataset.c == draft.color)
            body.querySelectorAll("#wm-bcols button, #wm-bpastel button").forEach(each_b_3)
        def on_click_19(e):
            b = e.target.closest("button")
            if b:
                draft.style = b.dataset.s
                draw()
        $("wm-bstyles").addEventListener("click", on_click_19)
        def on_input():
            draft.name = $("wm-bname").value.trim()
            draw()
        $("wm-bname").addEventListener("input", on_input)
        def each_id_3(id):
            def on_click_20(e):
                b = e.target.closest("button")
                if b:
                    draft.color = b.dataset.c
                    draw()
            return $(id).addEventListener("click", on_click_20)
        ["wm-bcols", "wm-bpastel"].forEach(each_id_3)
        nbs = $("wm-bnbs")
        if nbs:
            def on_change_2():
                def map_c_4(c):
                    return c.value
                draft.nbs = Array.from(nbs.querySelectorAll("input:checked")).map(map_c_4)
                draw()
            nbs.addEventListener("change", on_change_2)
        def on_click_21():
            name = ($("wm-bname").value.trim() or "Binder").slice(0, 28)
            list = binders()
            def find_x_8(x):
                return x.id == id
            b = list.find(find_x_8) if id else None
            if not b:
                b = {"id": WF.uid()}
                list.push(b)
            b.name = name
            b.color = draft.color
            b.style = draft.style
            saveBinders(list)
            def each_nb(nb):
                if draft.nbs.includes(nb.id):
                    nb.binder = b.id
                elif nb.binder == b.id:
                    del nb.binder
            nbList.forEach(each_nb)
            WF.saveNbs()
            WF.closeDialog()
            WF.renderAll()
            WF.toast("Binder saved!" if id else "Binder made! Click it to open everything inside!")
        $("wm-bsave").addEventListener("click", on_click_21)
        if $("wm-bdel"):
            def on_click_22():
                if not confirm("Delete the binder \"" + old.name + "\"? Its notebooks and notes stay, they just leave the binder."):
                    return
                def keep_x_2(x):
                    return x.id != id
                saveBinders(binders().filter(keep_x_2))
                def each_nb_2(nb):
                    if nb.binder == id:
                        del nb.binder
                nbList.forEach(each_nb_2)
                WF.saveNbs()
                st = WF.stream()
                WF.closeDialog()
                if st.kind == "binder" and st.id == id:
                    WF.setStream({"kind": "all"})
                else:
                    WF.renderAll()
                WF.toast("Binder deleted!")
            $("wm-bdel").addEventListener("click", on_click_22)
        draw()
        def later_6():
            return $("wm-bname").select()
        setTimeout(later_6, 30)
    WF.dialog("Binder" if old else "New binder", html, dialog_fn_body_7)
def binder_name(id):
    b = binderById(id)
    return b.name if b else ""
window.WaterflowMore = {"wikiOut": wikiOut, "wikiIn": wikiIn, "snap": snap, "opened": opened, "changed": changed, "commands": commands, "backlinks": backlinks, "inBinder": inBinder, "binderName": binder_name, "binderDialog": binderDialog, "rail": railBinders, "tasks": allTasks, "templates": templatesDialog, "calendar": calDialog, "stats": statsDialog, "history": historyDialog}
mountBinders()
railBinders()
mountBack()
mountRail()
mountFoot()
mountInsertButton()
applyType()
