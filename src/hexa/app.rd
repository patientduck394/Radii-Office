# radix: js wrap
# Hexa! A month calendar with an agenda, plus Kanban boards whose due cards show up on the
# calendar. Plain JavaScript, no build step!
# Everything lives in one state object as plain data, and becomes JSON only at the edges
# (localStorage, .kh / .ics files and live collaboration)!
js("'use strict'")
STORAGE_KEY = "hexa-calendar-v1"
MONTHS = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"]
# Gel Bubble Remix Pack: thirty rainbow shades, one per id, stable forever!
SHADES = ["red", "coral", "orange", "amber", "gold", "yellow", "cream", "lime", "olive", "green", "emerald", "mint", "teal", "turquoise", "cyan", "sky", "blue", "navy", "indigo", "violet", "purple", "lavender", "fuchsia", "pink", "rose", "brown", "white", "fog", "slate", "black"]
isShade = lambda s: SHADES.includes(s)
state = {"events": [], "boards": [], "activeBoard": None, "view": "calendar", "year": 2026, "month": 0, "selected": None, "editingEvent": None, "editingCard": None, "pendingColor": "", "pendingCardColor": "", "colorTarget": "event", "popupBuilt": False}
# The ribbon and live collaboration hook in here instead of wrapping functions!
renderHooks = []
boardsHooks = []
persistHooks = []
viewHooks = []
$ = lambda id: document.getElementById(id)
isObj = lambda x: ((x is not null) and ((typeof(x)) == "object")) and (not Array.isArray(x))
str = lambda x: "" if ((x == undefined) or (x is null)) else String(x)
def clickSound(frequency=600, duration=0.08):
    try:
        const C = window.AudioContext or window.webkitAudioContext
        js(r"""const ctx = window.hexaAudioCtx || (window.hexaAudioCtx = new C());""")
        declare ctx
        const osc = ctx.createOscillator()
        const gain = ctx.createGain()
        const now = ctx.currentTime
        if ctx.state == "suspended":
            ctx.resume()
        osc.type = "sine"
        osc.frequency.value = frequency
        gain.gain.setValueAtTime(0.04, now)
        gain.gain.exponentialRampToValueAtTime(0.001, now + duration)
        osc.connect(gain)
        gain.connect(ctx.destination)
        osc.start()
        osc.stop(now + duration)
    except Exception as e:
        # no sound, no problem
        pass
# ---------- Dates ----------
pad2 = lambda n: String(n).padStart(2, "0")
dateStr = lambda y, m, d: (((y + "-") + pad2(m + 1)) + "-") + pad2(d)
jsDateStr = lambda d: dateStr(d.getFullYear(), d.getMonth(), d.getDate())
todayStr = lambda: jsDateStr(new Date())
def parseDate(s):
    m = regex("^(\\d{4})-(\\d{2})-(\\d{2})$", "").exec(str(s))
    return {"y": parseInt(m[1], 10), "m": parseInt(m[2], 10) - 1, "d": parseInt(m[3], 10)} if m else None
daysInMonth = lambda y, m: new Date(y, m + 1, 0).getDate()
# Sunday-start month grid: 6 rows x 7 days, dimmed outer days included!
def monthGrid(y, m):
    firstDow = new Date(y, m, 1).getDay()
    prevDays = daysInMonth(y, m - 1)
    cells = []
    cfor let i = firstDow - 1; i >= 0; i -= 1:
        cells.push({"date": jsDateStr(new Date(y, m - 1, prevDays - i)), "inMonth": False})
    cfor let d = 1; d <= daysInMonth(y, m); d += 1:
        cells.push({"date": dateStr(y, m, d), "inMonth": True})
    total = Math.max(42, 7 * Math.ceil(cells.length / 7))
    cfor let n = 1, extra = total - cells.length; n <= extra; n += 1:
        cells.push({"date": jsDateStr(new Date(y, m + 1, n)), "inMonth": False})
    weeks = []
    cfor let i = 0; (i + 7) <= cells.length; i += 7:
        weeks.push(cells.slice(i, i + 7))
    return weeks
makeId = lambda: ("hx_" + Date.now().toString(36)) + Math.floor(Math.random() * 1e6).toString(36)
esc = lambda s: str(s).replace(regex("&", "g"), "&amp;").replace(regex("<", "g"), "&lt;").replace(regex(">", "g"), "&gt;").replace(regex("\"", "g"), "&quot;").replace(regex("'", "g"), "&#39;")
# The same stable shade for an id, so colors never change!
def bubbleClass(id):
    h = 0
    for ch in str(id):
        h = ((h * 31) + ch.charCodeAt(0)) % 4294967296
    return "mkt-bubble-" + SHADES[h % SHADES.length]
eventBubble = lambda ev: ("mkt-bubble-" + ev.color) if isShade(ev.color) else bubbleClass(ev.id)
cardBubble = eventBubble
# ---------- Reading the state ----------
events = lambda: state.events
boards = lambda: state.boards
cmp = lambda a, b: (-1) if (a < b) else (1 if (a > b) else 0)
def eventsOn(date):
    return events().filter(lambda e: e.date == date).sort(lambda a, b: cmp(a.time or "99", b.time or "99"))
def cardsDueOn(date):
    out = []
    @arrow
    def _cbwi8k_4(b):
        @arrow
        def _cbwi8k_6(col):
            @arrow
            def _cbwi8k_7(card):
                if card.due == date:
                    out.push({"board": b, "col": col, "card": card})
            return col.cards.forEach(_cbwi8k_7)
        return b.columns.forEach(_cbwi8k_6)
    boards().forEach(_cbwi8k_4)
    return out
def findCard(boardId, cardId):
    for b in boards():
        if b.id != boardId:
            continue
        for col in b.columns:
            for card in col.cards:
                if card.id == cardId:
                    return {"board": b, "col": col, "card": card}
    return None
overdue = lambda d: cmp(d, todayStr()) < 0
def validCard(c):
    if (not isObj(c)) or ((typeof(c.title)) != "string"):
        return False
    due = "" if (((c.due == undefined) or (c.due is null)) or (c.due == False)) else c.due
    return ((typeof(due)) == "string") and ((due == "") or (not (not parseDate(due))))
def validBoard(b):
    return ((((isObj(b) and ((typeof(b.name)) == "string")) and ((typeof(b.id)) == "string")) and Array.isArray(b.columns)) and (b.columns.length > 0)) and b.columns.every(lambda col: ((isObj(col) and ((typeof(col.name)) == "string")) and Array.isArray(col.cards)) and col.cards.every(lambda k: validCard(k) and ((typeof(k.id)) == "string")))
fixColor = lambda x: x if isShade(x.color) else Object.assign({}, x, {"color": ""})
cleanEvents = lambda list: list.filter(lambda e: (isObj(e) and ((typeof(e.title)) == "string")) and parseDate(e.date)).map(fixColor)
cleanBoards = lambda list: list.filter(validBoard).map(lambda b: Object.assign({}, b, {"columns": b.columns.map(lambda c: Object.assign({}, c, {"cards": c.cards.map(fixColor)}))}))
freshBoard = lambda name: {"id": makeId(), "name": name, "columns": [{"id": makeId(), "name": "To Do", "cards": []}, {"id": makeId(), "name": "Doing", "cards": []}, {"id": makeId(), "name": "Done", "cards": []}]}
def ensureBoards():
    bs = cleanBoards(state.boards or [])
    if bs.length:
        state.boards = bs
    else:
        const b = freshBoard("Tasks")
        state.boards = [b]
        state.activeBoard = b.id
    if not state.boards.some(lambda b: b.id == state.activeBoard):
        state.activeBoard = state.boards[0].id
def activeBoard():
    ensureBoards()
    return state.boards.find(lambda b: b.id == state.activeBoard) or state.boards[0]
# ---------- Saving ----------
saveJson = lambda: {"events": events(), "boards": boards(), "activeBoardId": state.activeBoard}
def persist():
    try:
        localStorage.setItem(STORAGE_KEY, JSON.stringify(saveJson()))
    except Exception as e:
        # storage full or blocked
        pass
    persistHooks.forEach(lambda f: f())
def restore():
    try:
        const raw = localStorage.getItem(STORAGE_KEY)
        if not raw:
            return
        const doc = JSON.parse(raw)
        if Array.isArray(doc.events):
            state.events = cleanEvents(doc.events)
        if Array.isArray(doc.boards):
            state.boards = cleanBoards(doc.boards)
            if (typeof(doc.activeBoardId)) == "string":
                state.activeBoard = doc.activeBoardId
    except Exception as e:
        # a broken save just means a fresh calendar
        pass
# ---------- Drawing the calendar ----------
def dayCell(cell):
    date = cell.date
    evs = eventsOn(date)
    due = cardsDueOn(date)
    shown = evs.slice(0, 3)
    total = evs.length + due.length
    cls = ["day-cell"]
    if not cell.inMonth:
        cls.push("dim")
    if date == todayStr():
        cls.push("today")
    if date == state.selected:
        cls.push("selected")
    js(r"""return '<div class="' + cls.join(' ') + '" onclick="pickDay(\'' + date + '\')">'
            + '<div class="day-number">' + parseInt(date.substring(8, 10), 10) + '</div>'
            + shown.map((ev) => '<div class="event-chip ' + eventBubble(ev) + '">' + esc(ev.time ? ev.time + ' ' : '') + esc(ev.title || 'Untitled') + '</div>').join('')
            + due.slice(0, Math.max(0, 3 - shown.length)).map(({ card }) => '<div class="event-chip ' + cardBubble(card) + '">📌 ' + esc(card.title) + '</div>').join('')
            + (total > 3 ? '<div class="more-chip">+' + (total - 3) + ' more</div>' : '')
            + '</div>';""")
def render():
    js(r"""const { year, month, selected } = state;""")
    declare year, month, selected
    $("month-title-text").innerText = (MONTHS[month] + " ") + year
    $("event-count").innerText = events().length + " Events"
    $("hexa-grid").innerHTML = monthGrid(year, month).map(lambda week: week.map(dayCell).join("")).join("")
    evs = eventsOn(selected)
    due = cardsDueOn(selected)
    $("agenda-date").innerText = "Agenda — " + selected
    js(r"""$('agenda-list').innerHTML = !evs.length && !due.length
            ? '<div style="color:#99f6e4;">No events! Press Add Event to create one!</div>'
            : evs.map((ev) => '<div class="agenda-item"><span>' + esc(ev.time || 'all-day') + ' — ' + esc(ev.title || 'Untitled') + '</span>'
                + '<button onclick="editEvent(\'' + ev.id + '\')" title="Edit!">✏️</button>'
                + '<button onclick="askDeleteEvent(\'' + ev.id + '\')" title="Delete!">🗑️</button></div>').join('')
            + due.map(({ board, col, card }) => '<div class="agenda-item"><span>📌 ' + esc(card.title) + ' <small>(' + esc(board.name) + ' / ' + esc(col.name) + ')</small></span>'
                + '<button onclick="editCard(\'' + board.id + '\', \'' + col.id + '\', \'' + card.id + '\')" title="Edit!">✏️</button></div>').join('');""")
    renderHooks.forEach(lambda f: f())
# ---------- Events ----------
def addEvent(ev):
    rec = Object.assign({"id": makeId(), "title": "", "date": todayStr(), "time": "", "desc": ""}, ev)
    if not parseDate(rec.date):
        return None
    state.events = events().concat([rec])
    persist()
    render()
    return rec
def updateEvent(id, patch):
    cur = events().find(lambda e: e.id == id)
    next = Object.assign({}, cur, patch) if cur else None
    if (not next) or (not parseDate(next.date)):
        return None
    state.events = events().map(lambda e: next if (e.id == id) else e)
    persist()
    render()
    return True
def deleteEvent(id):
    state.events = events().filter(lambda e: e.id != id)
    persist()
    render()
def clearCalendar():
    state.events = []
    persist()
    render()
# ---------- The shared color popup (events and cards) ----------
def paintColorButton():
    card = state.colorTarget == "card"
    btn = $("card-color-btn" if card else "event-color-btn")
    v = state.pendingCardColor if card else state.pendingColor
    if not btn:
        return
    btn.className = "event-chip " + (("mkt-bubble-" + v) if isShade(v) else "mkt-bubble-slate")
    btn.textContent = v if isShade(v) else "auto"
def wireColorPopup():
    popup = $("event-color-popup")
    if (not popup) or state.popupBuilt:
        return
    state.popupBuilt = True
    @arrow
    def _cbwi8k_8(shade):
        sw = document.createElement("button")
        sw.type = "button"
        sw.className = "event-chip mkt-bubble-" + shade
        sw.textContent = shade[0].toUpperCase()
        sw.title = shade
        sw.onclick = lambda: pickEventColor(shade)
        popup.appendChild(sw)
    SHADES.forEach(_cbwi8k_8)
    # BOTH pickers share this one popup: a click on EITHER button keeps it open!
    @arrow
    def _cbwi8k_9(e):
        pop = $("event-color-popup")
        inside = lambda id: $(id) and $(id).contains(e.target)
        if (((pop and (pop.style.display != "none")) and (not pop.contains(e.target))) and (not inside("event-color-btn"))) and (not inside("card-color-btn")):
            pop.style.display = "none"
    document.addEventListener("click", _cbwi8k_9)
def toggleColorPopup(which):
    clickSound(500, 0.05)
    state.colorTarget = "card" if (which == "card") else "event"
    wireColorPopup()
    popup = $("event-color-popup")
    if popup:
        const d = popup.style.display
        popup.style.display = "flex" if ((d == "none") or (d == "")) else "none"
def pickEventColor(shade):
    clickSound(600, 0.06)
    v = shade if isShade(shade) else ""
    if state.colorTarget == "card":
        state.pendingCardColor = v
    else:
        state.pendingColor = v
    paintColorButton()
    $("event-color-popup").style.display = "none"
# ---------- .ics ----------
escapeIcs = lambda s: str(s).split("\\").join("\\\\").split(";").join("\\;").split(",").join("\\,").split("\n").join("\\n")
unescapeIcs = lambda s: str(s).split("\\n").join("\n").split("\\,").join(",").split("\\;").join(";").split("\\\\").join("\\")
icsStamp = lambda d: ((((((d.getUTCFullYear() + pad2(d.getUTCMonth() + 1)) + pad2(d.getUTCDate())) + "T") + pad2(d.getUTCHours())) + pad2(d.getUTCMinutes())) + pad2(d.getUTCSeconds())) + "Z"
def eventToIcs(ev):
    flat = ev.date.split("-").join("")
    lines = ["BEGIN:VEVENT", ("UID:" + ev.id) + "@hexa", "DTSTAMP:" + icsStamp(new Date()), (((("DTSTART:" + flat) + "T") + ev.time.split(":").join("")) + "00") if regex("^\\d{2}:\\d{2}$", "").test(str(ev.time)) else ("DTSTART;VALUE=DATE:" + flat), "SUMMARY:" + escapeIcs(ev.title)]
    if ev.desc:
        lines.push("DESCRIPTION:" + escapeIcs(ev.desc))
    if isShade(ev.color):
        lines.push("X-HEXA-COLOR:" + ev.color)
    lines.push("END:VEVENT")
    return lines
def icsContent(list):
    return ["BEGIN:VCALENDAR", "VERSION:2.0", "PRODID:-//Radii Office//Hexa//EN"].concat(*list.map(eventToIcs), ["END:VCALENDAR"]).join("\r\n")
# Basic VEVENT import: UID/SUMMARY/DESCRIPTION/DTSTART (DATE or floating DATETIME)!
def parseIcs(text):
    unfolded = str(text).replace(regex("\\r\\n[ \\t]", "g"), "").replace(regex("\\n[ \\t]", "g"), "")
    seen = new Set(events().map(lambda e: e.id))
    out = []
    cur = None
    @arrow
    def _cbwi8k_10(line):
        let m
        if line == "BEGIN:VEVENT":
            cur = {"id": "", "title": "", "date": "", "time": "", "desc": ""}
        elif line == "END:VEVENT":
            # a UID we already have is skipped, so re-imports stay idempotent!
            if (cur and parseDate(cur.date)) and (not (cur.id and seen.has(cur.id))):
                if not cur.id:
                    cur.id = makeId()
                seen.add(cur.id)
                out.push(cur)
            cur = None
        elif cur:
            js(r"""if ((m = /^UID:(.*)$/.exec(line))) cur.id = m[1].replace(/@hexa$/, '');
                else if ((m = /^X-HEXA-COLOR:(.*)$/.exec(line))) { if (isShade(m[1])) cur.color = m[1]; }
                else if ((m = /^SUMMARY:(.*)$/.exec(line))) cur.title = unescapeIcs(m[1]);
                else if ((m = /^DESCRIPTION:(.*)$/.exec(line))) cur.desc = unescapeIcs(m[1]);
                else if ((m = /^DTSTART(?:;[^:]*)?:(\d{8})(?:T(\d{4})(\d{2})?)?$/.exec(line))) {
                    cur.date = m[1].substring(0, 4) + '-' + m[1].substring(4, 6) + '-' + m[1].substring(6, 8);
                    if (m[2]) cur.time = m[2].substring(0, 2) + ':' + m[2].substring(2, 4);
                }""")
    unfolded.split(regex("\\r?\\n", "")).map(lambda l: l.trim()).forEach(_cbwi8k_10)
    return out
# ---------- Moving around the calendar ----------
def shiftMonth(dir):
    clickSound(600, 0.06)
    m = state.month + dir
    if m < 0:
        state.month = 11
        state.year -= 1
    elif m > 11:
        state.month = 0
        state.year += 1
    else:
        state.month = m
    render()
def goToday():
    clickSound(650, 0.08)
    const t = new Date()
    state.year = t.getFullYear()
    state.month = t.getMonth()
    state.selected = todayStr()
    render()
def pickDay(date):
    clickSound(550, 0.06)
    state.selected = date
    p = parseDate(date)
    if p:
        state.year = p.y
        state.month = p.m
    render()
# ---------- The event window ----------
def openEventModal(ev):
    ev = ev if (isObj(ev) and (not (ev instanceof Event))) else None
    state.editingEvent = ev.id if ev else None
    state.pendingColor = ev.color if (ev and isShade(ev.color)) else ""
    state.colorTarget = "event"
    $("modal-title-text").innerText = "Edit Event" if ev else "Add Event"
    $("event-title").value = (ev and ev.title) or ""
    $("event-date").value = (ev and ev.date) or state.selected
    $("event-time").value = (ev and ev.time) or ""
    $("event-desc").value = (ev and ev.desc) or ""
    paintColorButton()
    popup = $("event-color-popup")
    if popup:
        popup.style.display = "none"
    $("event-modal").style.display = "flex"
def closeEventModal():
    $("event-modal").style.display = "none"
def saveEvent():
    patch = {"title": $("event-title").value, "date": $("event-date").value, "time": $("event-time").value, "desc": $("event-desc").value, "color": state.pendingColor if isShade(state.pendingColor) else ""}
    if (not patch.title.trim()) or (not parseDate(patch.date)):
        alert("Give the event a title and a valid date!")
        return
    clickSound(700, 0.08)
    if state.editingEvent:
        updateEvent(state.editingEvent, patch)
    else:
        addEvent(patch)
    state.selected = patch.date
    closeEventModal()
    render()
def editEvent(id):
    rec = events().find(lambda e: e.id == id)
    if rec:
        openEventModal(rec)
def askDeleteEvent(id):
    clickSound(400, 0.08)
    deleteEvent(id)
def askClearCalendar():
    clickSound(350, 0.12)
    if confirm("Delete ALL events?"):
        clearCalendar()
# ---------- Boards ----------
def setViewMode(mode):
    clickSound(550, 0.08)
    v = "boards" if (mode == "boards") else "calendar"
    state.view = v
    $("calendar-view").style.display = "flex" if (v == "calendar") else "none"
    $("boards-view").style.display = "flex" if (v == "boards") else "none"
    $("view-calendar-btn").classList.toggle("active", v == "calendar")
    $("view-boards-btn").classList.toggle("active", v == "boards")
    if v == "boards":
        renderBoards()
    else:
        render()
    viewHooks.forEach(lambda f: f())
def redraw():
    if state.view == "boards":
        renderBoards()
    else:
        render()
def updateBoard(boardId, f):
    state.boards = boards().map(lambda b: f(b) if (b.id == boardId) else b)
# f gets each column and returns it changed
def updateCards(boardId, f):
    updateBoard(boardId, lambda b: Object.assign({}, b, {"columns": b.columns.map(f)}))
def addBoard(name):
    clean = str(name).trim()
    if not clean:
        return None
    clickSound(700, 0.08)
    b = freshBoard(clean.substring(0, 60))
    state.boards = boards().concat([b])
    state.activeBoard = b.id
    persist()
    renderBoards()
    return b
def deleteBoard(id):
    if boards().length <= 1:
        return None
    bs = boards().filter(lambda b: b.id != id)
    state.boards = bs
    if state.activeBoard == id:
        state.activeBoard = bs[0].id if bs[0] else None
    persist()
    renderBoards()
    return True
def switchBoard(id):
    clickSound(550, 0.06)
    if boards().some(lambda b: b.id == id):
        state.activeBoard = id
    renderBoards()
def addColumn(boardId, name):
    clean = str(name).trim()
    if (not clean) or (not boards().some(lambda b: b.id == boardId)):
        return None
    clickSound(650, 0.08)
    col = {"id": makeId(), "name": clean.substring(0, 40), "cards": []}
    updateBoard(boardId, lambda b: Object.assign({}, b, {"columns": b.columns.concat([col])}))
    persist()
    renderBoards()
    return col
def deleteColumn(boardId, colId):
    b = boards().find(lambda x: x.id == boardId)
    if ((not b) or (b.columns.length <= 1)) or (not b.columns.some(lambda c: c.id == colId)):
        return None
    @arrow
    def _cbwi8k_11(bd):
        gone = bd.columns.find(lambda c: c.id == colId)
        cols = bd.columns.filter(lambda c: c.id != colId)
        # its cards move to the first column
        cols[0] = Object.assign({}, cols[0], {"cards": cols[0].cards.concat(gone.cards)})
        return Object.assign({}, bd, {"columns": cols})
    updateBoard(boardId, _cbwi8k_11)
    persist()
    renderBoards()
    return True
def addCard(boardId, colId, fields):
    title = str(fields.title).trim()
    due = fields.due or ""
    b = boards().find(lambda x: x.id == boardId)
    if (((not b) or (not b.columns.some(lambda c: c.id == colId))) or (not title)) or (not ((due == "") or parseDate(due))):
        return None
    card = {"id": makeId(), "title": title.substring(0, 120), "due": due, "desc": str(fields.desc).substring(0, 2000), "color": fields.color if isShade(fields.color) else ""}
    updateCards(boardId, lambda c: Object.assign({}, c, {"cards": c.cards.concat([card])}) if (c.id == colId) else c)
    persist()
    redraw()
    return card
def updateCard(boardId, cardId, fields):
    if not findCard(boardId, cardId):
        return None
    has = lambda v: (v != undefined) and (v is not null)
    title = String(fields.title).trim() if has(fields.title) else None
    due = fields.due
    if (title == "") or (not (((not has(due)) or (due == "")) or parseDate(due))):
        return None
    @arrow
    def _cbwi8k_13(col):
        @arrow
        def _cbwi8k_14(k):
            if k.id != cardId:
                return k
            n = Object.assign({}, k)
            if title:
                n.title = title.substring(0, 120)
            if has(due):
                n.due = due
            if has(fields.desc):
                n.desc = String(fields.desc).substring(0, 2000)
            if has(fields.color):
                n.color = fields.color if isShade(fields.color) else ""
            return n
        return Object.assign({}, col, {"cards": col.cards.map(_cbwi8k_14)})
    updateCards(boardId, _cbwi8k_13)
    persist()
    redraw()
    return True
def deleteCard(boardId, cardId):
    if not findCard(boardId, cardId):
        return None
    updateCards(boardId, lambda col: Object.assign({}, col, {"cards": col.cards.filter(lambda k: k.id != cardId)}))
    persist()
    redraw()
    return True
def moveCard(boardId, cardId, toColId):
    found = findCard(boardId, cardId)
    if (not found) or (not found.board.columns.some(lambda c: c.id == toColId)):
        return None
    if found.col.id != toColId:
        @arrow
        def _cbwi8k_15(c):
            if c.id == found.col.id:
                return Object.assign({}, c, {"cards": c.cards.filter(lambda k: k.id != cardId)})
            if c.id == toColId:
                return Object.assign({}, c, {"cards": c.cards.concat([found.card])})
            return c
        updateCards(boardId, _cbwi8k_15)
        persist()
        if state.view == "boards":
            renderBoards()
    return True
def el(tag, cls, text):
    e = document.createElement(tag)
    if cls:
        e.className = cls
    if text:
        e.textContent = text
    return e
def renderBoards():
    ensureBoards()
    board = activeBoard()
    wrap = $("board-columns")
    $("board-select").innerHTML = boards().map(lambda b: ((((("<option value=\"" + b.id) + "\"") + (" selected" if (b.id == board.id) else "")) + ">") + esc(b.name)) + "</option>").join("")
    $("board-count").innerText = board.columns.reduce(lambda n, c: n + c.cards.length, 0) + " Cards"
    wrap.innerHTML = ""
    @arrow
    def _cbwi8k_16(col):
        colDiv = el("div", "board-column")
        head = el("div", "column-head", ((col.name + " (") + col.cards.length) + ")")
        delCol = el("button", None, "✕")
        add = el("button", "kanban-add", "＋ Add card")
        colDiv.ondragover = lambda e: e.preventDefault()
        @arrow
        def _cbwi8k_17(e):
            e.preventDefault()
            try:
                const payload = JSON.parse(e.dataTransfer.getData("text/plain"))
                if payload and payload.cardId:
                    clickSound(600, 0.06)
                    moveCard(board.id, payload.cardId, col.id)
            except Exception as err:
                # not a card
                pass
        colDiv.ondrop = _cbwi8k_17
        delCol.title = "Delete column!"
        @arrow
        def _cbwi8k_18():
            clickSound(400, 0.08)
            deleteColumn(board.id, col.id)
        delCol.onclick = _cbwi8k_18
        head.appendChild(delCol)
        colDiv.appendChild(head)
        @arrow
        def _cbwi8k_19(card):
            late = (not (not card.due)) and overdue(card.due)
            c = el("div", "kanban-card" + (" overdue" if late else ""))
            title = el("div", None, card.title)
            c.draggable = True
            c.ondragstart = lambda e: e.dataTransfer.setData("text/plain", JSON.stringify({"boardId": board.id, "cardId": card.id}))
            title.style.fontWeight = "800"
            c.appendChild(title)
            if card.due:
                c.appendChild(el("div", "kanban-due" + (" late" if late else ""), "📅 " + card.due))
            c.onclick = lambda: openCardModal(board.id, col.id, card)
            colDiv.appendChild(c)
        col.cards.forEach(_cbwi8k_19)
        add.onclick = lambda: openCardModal(board.id, col.id, None)
        colDiv.appendChild(add)
        wrap.appendChild(colDiv)
    board.columns.forEach(_cbwi8k_16)
    boardsHooks.forEach(lambda f: f())
def askAddBoard():
    n = prompt("Board name:")
    if n and n.trim():
        addBoard(n)
def askDeleteBoard():
    b = activeBoard()
    clickSound(400, 0.08)
    if confirm(("Delete board \"" + b.name) + "\" and all its cards?"):
        deleteBoard(b.id)
def askAddColumn():
    n = prompt("Column name:")
    if n and n.trim():
        addColumn(activeBoard().id, n)
def askDeleteColumn(boardId, colId):
    clickSound(400, 0.08)
    deleteColumn(boardId, colId)
# ---------- The card window ----------
def openCardModal(boardId, colId, card):
    card = card if isObj(card) else None
    state.editingCard = {"boardId": boardId, "colId": colId, "cardId": card.id if card else None}
    state.pendingCardColor = card.color if (card and isShade(card.color)) else ""
    state.colorTarget = "card"
    $("card-modal-title-text").innerText = "Edit Card" if card else "Add Card"
    $("card-title").value = (card and card.title) or ""
    $("card-due").value = (card and card.due) or ""
    $("card-desc").value = (card and card.desc) or ""
    paintColorButton()
    popup = $("event-color-popup")
    if popup:
        popup.style.display = "none"
    $("card-modal").style.display = "flex"
def closeCardModal():
    $("card-modal").style.display = "none"
def saveCard():
    title = $("card-title").value
    due = $("card-due").value
    desc = $("card-desc").value
    color = state.pendingCardColor if isShade(state.pendingCardColor) else ""
    editing = state.editingCard
    if (not title.trim()) or ((due != "") and (not parseDate(due))):
        alert("Give the card a title and a valid due date!")
        return
    clickSound(700, 0.08)
    if editing and editing.cardId:
        updateCard(editing.boardId, editing.cardId, {"title": title, "due": due, "desc": desc, "color": color})
    elif editing:
        addCard(editing.boardId, editing.colId, {"title": title, "due": due, "desc": desc, "color": color})
    closeCardModal()
    renderBoards()
def editCard(boardId, colId, cardId):
    found = findCard(boardId, cardId)
    if found:
        openCardModal(boardId, colId, found.card)
def askDeleteCard(boardId, cardId):
    clickSound(400, 0.08)
    deleteCard(boardId, cardId)
# ---------- Files ----------
def download(blob, filename):
    a = document.createElement("a")
    a.href = URL.createObjectURL(blob)
    a.download = filename
    a.click()
def exportICS():
    clickSound(750, 0.12)
    download(new Blob([icsContent(events())], {"type": "text/calendar"}), "hexa-calendar.ics")
# Hexa snapshot format (.KH): EVERYTHING in one file, boards included!
kh = lambda: {"app": "Hexa", "version": "1.0", "exportedAt": new Date().toISOString(), "events": events(), "boards": boards(), "activeBoardId": state.activeBoard}
def applyKh(doc):
    has = lambda v: (v != undefined) and (v is not null)
    if (((not isObj(doc)) or (not (((doc.app == undefined) or (doc.app is null)) or (doc.app == "Hexa")))) or (not ((not has(doc.events)) or Array.isArray(doc.events)))) or (not ((not has(doc.boards)) or Array.isArray(doc.boards))):
        return None
    if has(doc.events):
        state.events = cleanEvents(doc.events)
    if has(doc.boards):
        state.boards = cleanBoards(doc.boards)
        if (typeof(doc.activeBoardId)) == "string":
            state.activeBoard = doc.activeBoardId
        ensureBoards()
    return has(doc.events) or has(doc.boards)
def exportKH():
    clickSound(750, 0.12)
    download(new Blob([JSON.stringify(kh(), None, 2)], {"type": "application/json"}), "hexa-calendar.kh")
# The file "Keep a file on this computer" writes and reads: a .kh calendar, the same as Export
@arrow
def _cbwi8k_20(text):
    if not applyKh(JSON.parse(text)):
        raise new Error("Invalid .kh file")
    persist()
    render()
    if state.view == "boards":
        renderBoards()
window.radiiFileFormat = {"ext": ".kh", "mime": "application/json", "make": lambda: JSON.stringify(kh(), None, 2), "load": _cbwi8k_20}
def readFile(evt, onText):
    clickSound(850, 0.15)
    file = evt.target.files[0]
    if not file:
        return
    reader = new FileReader()
    reader.onload = lambda e: onText(e.target.result)
    reader.readAsText(file)
def importKH(evt):
    @arrow
    def _cbwi8k_21(text):
        try:
            if applyKh(JSON.parse(text)):
                persist()
                render()
                if state.view == "boards":
                    renderBoards()
                alert("Hexa file (.kh) loaded successfully!")
            else:
                alert("Invalid .kh file format.")
        except Exception as e:
            alert("Invalid .kh file format.")
    readFile(evt, _cbwi8k_21)
def importICS(evt):
    @arrow
    def _cbwi8k_22(text):
        try:
            const incoming = parseIcs(text)
            state.events = events().concat(incoming)
            persist()
            render()
            alert(("Imported " + incoming.length) + " events!")
        except Exception as e:
            alert("Invalid .ics file format.")
    readFile(evt, _cbwi8k_22)
# The ribbon (office.js) and live collaboration (collab.js) build on this!
window.Hexa = {"state": state, "renderHooks": renderHooks, "boardsHooks": boardsHooks, "persistHooks": persistHooks, "viewHooks": viewHooks, "STORAGE_KEY": STORAGE_KEY, "MONTHS": MONTHS, "$": $, "events": events, "boards": boards, "activeBoard": activeBoard, "ensureBoards": ensureBoards, "parseDate": parseDate, "saveJson": saveJson, "persist": persist, "render": render, "renderBoards": renderBoards, "addBoard": addBoard, "deleteBoard": deleteBoard, "switchBoard": switchBoard, "addColumn": addColumn, "clearCalendar": clearCalendar, "setViewMode": setViewMode, "shiftMonth": shiftMonth, "goToday": goToday, "openEventModal": openEventModal, "editEvent": editEvent, "openCardModal": openCardModal, "exportICS": exportICS, "exportKH": exportKH}
# ---------- The page's onclick handlers call these by name! ----------
Object.assign(window, {"shiftMonth": shiftMonth, "goToday": goToday, "pickDay": pickDay, "openEventModal": openEventModal, "closeEventModal": closeEventModal, "saveEvent": saveEvent, "editEvent": editEvent, "askDeleteEvent": askDeleteEvent, "askClearCalendar": askClearCalendar, "exportICS": exportICS, "importICS": importICS, "exportKH": exportKH, "importKH": importKH, "setViewMode": setViewMode, "switchBoard": switchBoard, "askAddBoard": askAddBoard, "askDeleteBoard": askDeleteBoard, "askAddColumn": askAddColumn, "askDeleteColumn": askDeleteColumn, "openCardModal": openCardModal, "closeCardModal": closeCardModal, "saveCard": saveCard, "editCard": editCard, "askDeleteCard": askDeleteCard, "toggleColorPopup": toggleColorPopup})
t = new Date()
state.year = t.getFullYear()
state.month = t.getMonth()
state.selected = todayStr()
restore()
ensureBoards()
if $("hexa-grid"):
    render()
