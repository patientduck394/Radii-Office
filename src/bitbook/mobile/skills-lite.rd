# radix: js
# Tags + Skills for Bitbook Mobile Classic!
# The chip builders below are copied from /bitbook/app.js, so a chip made on a phone is exactly the chip the
# desktop Bitbook makes (and keydown-doc.js saves and loads them the same way in .kd files).
# The bigger skills (BeepBox, sprites, Uni-Chip and friends) live in the New style, so their buttons go there.
# ==========================================
# TIME CAPSULE (from /bitbook/app.js)
# ==========================================
var tcSavedRange = None
var tcTimer = None
def tcEncode(text):
    bytes = new TextEncoder().encode(text)
    bin = ""
    cfor let i = 0; i < bytes.length; i += 0x8000:
        bin += String.fromCharCode.apply(None, bytes.subarray(i, i + 0x8000))
    return btoa(bin)
def tcDecode(b64):
    try:
        const bin = atob(b64 or "")
        const bytes = new Uint8Array(bin.length)
        cfor let i = 0; i < bin.length; i += 1:
            bytes[i] = bin.charCodeAt(i)
        return new TextDecoder().decode(bytes)
    except Exception as e:
        return ""
def tcLeftLabel(ms):
    if ms <= 0:
        return "Ready!"
    m = Math.ceil(ms / 60000)
    d = Math.floor(m / 1440)
    h = Math.floor((m % 1440) / 60)
    mm = m % 60
    if d >= 1:
        return ((d + "d ") + h) + "h"
    if h >= 1:
        return ((h + "h ") + mm) + "m"
    return mm + "m"
def tcFormatDate(ms):
    try:
        return new Date(ms).toLocaleString(undefined, {"year": "numeric", "month": "short", "day": "numeric", "hour": "numeric", "minute": "2-digit"})
    except Exception as e:
        return new Date(ms).toString()
# datetime-local wants local "YYYY-MM-DDTHH:MM"!
def tcLocalInputValue(ms):
    d = new Date(ms)
    def _cby1l3_1(n):
        return String(n).padStart(2, "0")
    p = _cby1l3_1
    return (((((((d.getFullYear() + "-") + p(d.getMonth() + 1)) + "-") + p(d.getDate())) + "T") + p(d.getHours())) + ":") + p(d.getMinutes())
# TIME CAPSULE part 2: chip states (sealed -> ready -> opened)!
def tcRefreshChip(chip, now):
    open = parseInt(chip.getAttribute("data-tc-open"), 10) or 0
    ready = now >= open
    count = chip.querySelector(".tc-chip-count")
    if ready and (not chip.classList.contains("tc-ready")):
        chip.classList.add("tc-ready")
    if (not ready) and chip.classList.contains("tc-ready"):
        chip.classList.remove("tc-ready")
    if count:
        const want = "Opened!" if chip.classList.contains("tc-opened") else ("Tap to open!" if ready else tcLeftLabel(open - now))
        if count.textContent != want:
            count.textContent = want
    t = (("Opened on " if ready else "Sealed until ") + tcFormatDate(open)) + "!"
    if chip.title != t:
        chip.title = t
def tcSweep():
    now = Date.now()
    try:
        def _cby1l3_2(chip):
            tcRefreshChip(chip, now)
        document.querySelectorAll("#wysiwyg-canvas .tc-chip").forEach(_cby1l3_2)
    except Exception as e:
        pass
def tcBuildChip(label, msg, openMs):
    chip = document.createElement("span")
    chip.className = "tc-chip"
    chip.setAttribute("contenteditable", "false")
    chip.setAttribute("data-tc-open", String(openMs))
    chip.setAttribute("data-tc-msg", tcEncode(msg))
    lock = document.createElement("span")
    lock.className = "tc-chip-lock"
    name = document.createElement("span")
    name.className = "tc-chip-name"
    name.textContent = label
    count = document.createElement("span")
    count.className = "tc-chip-count"
    chip.appendChild(lock)
    chip.appendChild(name)
    chip.appendChild(count)
    tcRefreshChip(chip, Date.now())
    return chip
def tcToggleChip(chip):
    open = parseInt(chip.getAttribute("data-tc-open"), 10) or 0
    if Date.now() < open:
        # Still sealed: rattle it!
        chip.classList.remove("tc-shake")
        js(r"""void chip.offsetWidth;""")
        chip.classList.add("tc-shake")
        def _cby1l3_3():
            chip.classList.remove("tc-shake")
        setTimeout(_cby1l3_3, 500)
        try:
            if (typeof(playAeroClickSound)) == "function":
                playAeroClickSound(220, 0.08)
        except Exception as e:
            pass
        return
    shown = chip.querySelector(".tc-chip-msg")
    if shown:
        shown.remove()
        chip.classList.remove("tc-opened")
    else:
        const m = document.createElement("span")
        m.className = "tc-chip-msg"
        m.textContent = tcDecode(chip.getAttribute("data-tc-msg"))
        chip.appendChild(m)
        chip.classList.add("tc-opened")
        try:
            if (typeof(playAeroClickSound)) == "function":
                playAeroClickSound(990, 0.1)
        except Exception as e:
            pass
    tcRefreshChip(chip, Date.now())
# ==========================================
# FLASHCARD (from /bitbook/app.js)
# ==========================================
def flBuildChip(front, back):
    chip = document.createElement("span")
    chip.className = "fl-chip"
    chip.setAttribute("contenteditable", "false")
    chip.title = "Flashcard: click to flip!"
    f = document.createElement("span")
    f.className = "fl-face fl-front"
    f.textContent = front
    b = document.createElement("span")
    b.className = "fl-face fl-back"
    b.textContent = back
    chip.appendChild(f)
    chip.appendChild(b)
    return chip
def flFlip(chip):
    chip.classList.toggle("fl-flipped")
    try:
        if (typeof(playAeroClickSound)) == "function":
            playAeroClickSound(820 if chip.classList.contains("fl-flipped") else 620, 0.06)
    except Exception as e:
        pass
# ==========================================
# FOCUS TIMER (from /bitbook/app.js)
# ==========================================
var pmSavedRange = None
var pmTimer = None
var pmMinutes = 25
def pmFormat(ms):
    t = Math.max(0, Math.ceil(ms / 1000))
    m = Math.floor(t / 60)
    s = t % 60
    return (m + ":") + String(s).padStart(2, "0")
def pmRefreshChip(chip, now):
    mins = parseFloat(chip.getAttribute("data-pm-min")) or 25
    end = parseInt(chip.getAttribute("data-pm-end"), 10) or 0
    count = chip.querySelector(".pm-chip-count")
    let txt
    let state
    if not end:
        txt = pmFormat(mins * 60000)
        state = "idle"
    elif now >= end:
        txt = "Done!"
        state = "done"
    else:
        txt = pmFormat(end - now)
        state = "run"
    if count and (count.textContent != txt):
        count.textContent = txt
    ring = chip.querySelector(".pm-chip-ring")
    if ring:
        const left = ((end - now) / (mins * 60000)) if (state == "run") else (0 if (state == "done") else 1)
        ring.style.setProperty("--pm-left", String(Math.max(0, Math.min(1, left))))
    if chip.getAttribute("data-pm-state") != state:
        # Just hit zero while open: chime!
        if (state == "done") and (chip.getAttribute("data-pm-state") == "run"):
            pmChime()
        chip.setAttribute("data-pm-state", state)
    return state
def pmChime():
    try:
        if (typeof(playAeroClickSound)) != "function":
            return
        def _cby1l3_4(f, i):
            def _cby1l3_5():
                playAeroClickSound(f, 0.18)
            setTimeout(_cby1l3_5, i * 180)
        [880, 1175, 1568].forEach(_cby1l3_4)
    except Exception as e:
        pass
def pmSweep():
    now = Date.now()
    running = False
    def _cby1l3_6(chip):
        if pmRefreshChip(chip, now) == "run":
            running = True
    document.querySelectorAll("#wysiwyg-canvas .pm-chip").forEach(_cby1l3_6)
    if running and (not pmTimer):
        pmTimer = setInterval(pmSweep, 500)
    if (not running) and pmTimer:
        clearInterval(pmTimer)
        pmTimer = None
def pmBuildChip(label, mins):
    chip = document.createElement("span")
    chip.className = "pm-chip"
    chip.setAttribute("contenteditable", "false")
    chip.setAttribute("data-pm-min", String(mins))
    chip.title = "Focus timer: click to start, click again to reset!"
    ring = document.createElement("span")
    ring.className = "pm-chip-ring"
    name = document.createElement("span")
    name.className = "pm-chip-name"
    name.textContent = label
    count = document.createElement("span")
    count.className = "pm-chip-count"
    chip.appendChild(ring)
    chip.appendChild(name)
    chip.appendChild(count)
    pmRefreshChip(chip, Date.now())
    return chip
def pmToggle(chip):
    state = chip.getAttribute("data-pm-state")
    if state == "idle":
        const mins = parseFloat(chip.getAttribute("data-pm-min")) or 25
        chip.setAttribute("data-pm-end", String(Date.now() + (mins * 60000)))
        try:
            if (typeof(playAeroClickSound)) == "function":
                playAeroClickSound(880, 0.08)
        except Exception as e:
            pass
    else:
        chip.removeAttribute("data-pm-end")
        try:
            if (typeof(playAeroClickSound)) == "function":
                playAeroClickSound(440, 0.08)
        except Exception as e:
            pass
    pmSweep()
# ==========================================
# DICE ROLLER (from /bitbook/app.js)
# ==========================================
var dcSavedRange = None
var dcCount = 1
var dcSides = 20
def dcRandInt(n):
    try:
        const a = new Uint32Array(1)
        const lim = Math.floor(0x100000000 / n) * n
        do:
            crypto.getRandomValues(a)
        while a[0] >= lim
        return (a[0] % n) + 1
    except Exception as e:
        return 1 + Math.floor(Math.random() * n)
def dcRoll(n, s):
    rolls = []
    cfor let i = 0; i < n; i += 1:
        rolls.push(dcRandInt(s))
    return rolls
def dcRender(chip, rolls):
    def _cby1l3_7(a, b):
        return a + b
    total = rolls.reduce(_cby1l3_7, 0)
    res = chip.querySelector(".dc-chip-result")
    if res:
        res.textContent = String(total)
    chip.title = ((((chip.getAttribute("data-dc") or "") + " rolled ") + rolls.join(" + ")) + ((" = " + total) if (rolls.length > 1) else "")) + " (click to roll again!)"
    sides = parseInt((chip.getAttribute("data-dc") or "1d20").split("d")[1], 10) or 20
    def _cby1l3_8(r):
        return r == sides
    chip.classList.toggle("dc-max", rolls.every(_cby1l3_8))
    def _cby1l3_9(r):
        return r == 1
    chip.classList.toggle("dc-min", rolls.every(_cby1l3_9))
def dcBuildChip(n, s):
    chip = document.createElement("span")
    chip.className = "dc-chip"
    chip.setAttribute("contenteditable", "false")
    chip.setAttribute("data-dc", (n + "d") + s)
    die = document.createElement("span")
    die.className = "dc-chip-die"
    lab = document.createElement("span")
    lab.className = "dc-chip-label"
    lab.textContent = (n + "d") + s
    res = document.createElement("span")
    res.className = "dc-chip-result"
    chip.appendChild(die)
    chip.appendChild(lab)
    chip.appendChild(res)
    dcRender(chip, dcRoll(n, s))
    return chip
def dcRollChip(chip):
    parts = (chip.getAttribute("data-dc") or "1d20").split("d")
    n = Math.max(1, Math.min(10, parseInt(parts[0], 10) or 1))
    s = Math.max(2, Math.min(100, parseInt(parts[1], 10) or 20))
    chip.classList.remove("dc-rolling")
    js(r"""void chip.offsetWidth;""")
    chip.classList.add("dc-rolling")
    def _cby1l3_10():
        chip.classList.remove("dc-rolling")
    setTimeout(_cby1l3_10, 450)
    dcRender(chip, dcRoll(n, s))
    try:
        if (typeof(playAeroClickSound)) == "function":
            playAeroClickSound(520 + (Math.random() * 300), 0.06)
    except Exception as e:
        pass
# ==========================================
# THE PHONE PART: sheets, little forms, and putting chips where the caret was!
# ==========================================
def _cby1l3_11():
    js("'use strict'")
    $ = lambda id: document.getElementById(id)
    cv = lambda: $("wysiwyg-canvas")
    @arrow
    def _cby1l3_12(f, v):
        try:
            if (typeof(playAeroClickSound)) == "function":
                playAeroClickSound(f, v or 0.08)
        except Exception as e:
            pass
    click = _cby1l3_12
    @arrow
    def _cby1l3_13():
        try:
            if (typeof(autoSaveCanvasContent)) == "function":
                autoSaveCanvasContent()
        except Exception as e:
            pass
    save = _cby1l3_13
    # A tap on a header button takes the focus away from the note, so the caret is remembered as it moves!
    lastRange = None
    def _cby1l3_14():
        try:
            const sel = window.getSelection()
            const c = cv()
            if (sel.rangeCount and c) and c.contains(sel.anchorNode):
                lastRange = sel.getRangeAt(0).cloneRange()
        except Exception as e:
            pass
    document.addEventListener("selectionchange", _cby1l3_14)
    def insertChip(chip):
        c = cv()
        if not c:
            return
        range = lastRange if (lastRange and c.contains(lastRange.startContainer)) else None
        if not range:
            range = document.createRange()
            range.selectNodeContents(c)
            range.collapse(False)
        if not range.collapsed:
            range.collapse(False)
        range.insertNode(chip)
        sp = document.createTextNode(" ")
        chip.parentNode.insertBefore(sp, chip.nextSibling)
        try:
            const caret = document.createRange()
            caret.setStart(sp, 1)
            caret.collapse(True)
            const sel = window.getSelection()
            sel.removeAllRanges()
            sel.addRange(caret)
            lastRange = caret.cloneRange()
        except Exception as e:
            pass
        save()
        click(880)
        if chip.classList.contains("pm-chip"):
            pmSweep()
    # ---- sheets ----
    SHEETS = ["sl-tags-sheet", "sl-skills-sheet", "sl-form-sheet"]
    def show(id):
        @arrow
        def _cby1l3_15(s):
            el = $(s)
            if el:
                el.hidden = s != id
        SHEETS.forEach(_cby1l3_15)
        $("sl-shield").hidden = not id
        # keep the phone's keyboard from covering the sheet while picking
        if id and (id != "sl-form-sheet"):
            try:
                document.activeElement and document.activeElement.blur()
            except Exception as e:
                pass
    hide = lambda: show(None)
    # ---- one small form for every chip that asks something ----
    onOk = None
    check = None
    def form(title, okLabel, html, setup):
        $("sl-form-title").textContent = title
        $("sl-form-ok").textContent = okLabel or "Insert"
        $("sl-form-body").innerHTML = html
        onOk = None
        check = None
        setup($("sl-form-body"))
        show("sl-form-sheet")
        if check:
            check()
        first = $("sl-form-body").querySelector("input, textarea")
        if first:
            @arrow
            def _cby1l3_16():
                try:
                    first.focus()
                except Exception as e:
                    pass
            setTimeout(_cby1l3_16, 60)
    esc = lambda s: String(s).replace(regex("[&<>\"]", "g"), lambda ch: {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[ch])
    field = lambda id, label, value, type: (("<label>" + esc(label)) + ((((("<textarea id=\"" + id) + "\">") + esc(value or "")) + "</textarea>") if (type == "area") else (((((("<input id=\"" + id) + "\" type=\"") + (type or "text")) + "\" value=\"") + esc(value or "")) + "\" autocomplete=\"off\">"))) + "</label>"
    def textForm(title, label, value, make):
        def _cby1l3_17(body):
            inp = body.querySelector("#sl-f1")
            @arrow
            def _cby1l3_18():
                $("sl-form-ok").disabled = not inp.value.trim()
            check = _cby1l3_18
            inp.addEventListener("input", check)
            @arrow
            def _cby1l3_19(e):
                if e.key == "Enter":
                    e.preventDefault()
                    $("sl-form-ok").click()
            inp.addEventListener("keydown", _cby1l3_19)
            onOk = lambda: make(inp.value.trim())
        form(title, "Insert", field("sl-f1", label, value), _cby1l3_17)
    # ---- Tags (the same markup as the desktop Tags menu) ----
    ICON = {"important": "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"1em\" height=\"1em\" viewBox=\"0 0 24 24\"><path d=\"M0 0h24v24H0z\" fill=\"none\" /><path fill=\"none\" stroke=\"currentColor\" stroke-linecap=\"round\" stroke-linejoin=\"round\" stroke-width=\"2\" d=\"M7.629 8.662a1.22 1.22 0 0 0 1.136-.826a30.3 30.3 0 0 1 2.286-5.295c.409-.73 1.499-.712 1.898 0a30 30 0 0 1 2.285 5.295c.164.476.634.818 1.137.826a32 32 0 0 1 4.741.473c.861.15 1.184 1.132.572 1.73a35 35 0 0 1-3.789 3.216a1.14 1.14 0 0 0-.42 1.28a30.3 30.3 0 0 1 1.267 5.48c.111.839-.788 1.431-1.567 1.031a31.7 31.7 0 0 1-4.422-2.749a1.3 1.3 0 0 0-1.507 0a32 32 0 0 1-4.422 2.749c-.78.4-1.678-.192-1.566-1.032c.25-1.862.674-3.696 1.266-5.478a1.14 1.14 0 0 0-.42-1.281a34.5 34.5 0 0 1-3.789-3.216c-.61-.598-.287-1.58.573-1.73a33 33 0 0 1 4.74-.473\" /></svg>", "idea": "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"1em\" height=\"1em\" viewBox=\"0 0 24 24\"><path d=\"M9 18h6M10 21h4\" fill=\"none\" stroke=\"currentColor\" stroke-linecap=\"round\" stroke-width=\"2\" /><path d=\"M12 3a6 6 0 0 0-3.5 10.9c.8.6 1.5 1.6 1.5 2.6h4c0-1 .7-2 1.5-2.6A6 6 0 0 0 12 3\" fill=\"none\" stroke=\"currentColor\" stroke-linecap=\"round\" stroke-linejoin=\"round\" stroke-width=\"2\" /></svg>"}
    def span(cls, text):
        s = document.createElement("span")
        s.className = cls
        s.setAttribute("spellcheck", "false")
        if text != undefined:
            s.textContent = text
        return s
    @arrow
    def _cby1l3_21():
        @arrow
        def _cby1l3_22(v):
            s = span("tag-important-chip")
            s.insertAdjacentHTML("afterbegin", ICON.important)
            s.appendChild(document.createTextNode(v))
            return s
        return textForm("Important", "Important:", "", _cby1l3_22)
    @arrow
    def _cby1l3_24():
        @arrow
        def _cby1l3_25(v):
            s = span("tag-idea-chip")
            s.insertAdjacentHTML("afterbegin", ICON.idea)
            s.appendChild(document.createTextNode(v))
            return s
        return textForm("Idea", "Idea:", "", _cby1l3_25)
    @arrow
    def _cby1l3_27():
        @arrow
        def _cby1l3_28(v):
            box = span("tag-check-chip")
            box.setAttribute("contenteditable", "false")
            tick = document.createElement("input")
            tick.type = "checkbox"
            tick.className = "tag-check-box"
            box.appendChild(tick)
            box.appendChild(span("tag-check-label", v))
            box.lastChild.removeAttribute("spellcheck")
            return box
        return textForm("Checkbox", "Checkbox label:", "Task", _cby1l3_28)
    @arrow
    def _cby1l3_31():
        @arrow
        def _cby1l3_32(v):
            opts = v.split(",").map(lambda s: s.trim()).filter(Boolean).slice(0, 20)
            if not opts.length:
                return None
            wrap = span("tag-drop-chip")
            wrap.setAttribute("contenteditable", "false")
            sel = document.createElement("select")
            sel.className = "tag-drop-select"
            @arrow
            def _cby1l3_33(o):
                op = document.createElement("option")
                op.value = o
                op.textContent = o
                sel.appendChild(op)
            opts.forEach(_cby1l3_33)
            wrap.appendChild(sel)
            return wrap
        return textForm("Dropdown chip", "Options (comma-separated):", "To do, Doing, Done", _cby1l3_32)
    @arrow
    def _cby1l3_34():
        hide()
        insertChip(span("tag-date-chip", new Date().toLocaleDateString()))
    @arrow
    def _cby1l3_36():
        @arrow
        def _cby1l3_37(v):
            t = v.replace(regex("^#+", ""), "")
            return span("tag-hash-chip", "#" + t) if t else None
        return textForm("Hashtag", "Hashtag:", "", _cby1l3_37)
    TAGS = {"important": _cby1l3_21, "idea": _cby1l3_24, "checkbox": _cby1l3_27, "user": lambda: textForm("User tag", "Tag user:", "", lambda v: span("tag-user-chip", "@" + v)), "dropdown": _cby1l3_31, "date": _cby1l3_34, "hashtag": _cby1l3_36, "contact": lambda: textForm("Contact", "Contact info (name, phone, email...):", "", lambda v: span("tag-contact-chip", v))}
    # ---- Skills ----
    pills = lambda attr, vals, cur, fmt: ("<div class=\"sl-pills\">" + vals.map(lambda v: ((((((("<button type=\"button\" class=\"sl-pill" + (" active" if (v == cur) else "")) + "\" ") + attr) + "=\"") + v) + "\">") + (fmt(v) if fmt else v)) + "</button>").join("")) + "</div>"
    def pickPills(body, attr, set):
        @arrow
        def _cby1l3_39(b):
            def _cby1l3_40():
                body.querySelectorAll(("[" + attr) + "]").forEach(lambda x: x.classList.toggle("active", x == b))
                set(parseFloat(b.getAttribute(attr)))
            return b.addEventListener("click", _cby1l3_40)
        body.querySelectorAll(("[" + attr) + "]").forEach(_cby1l3_39)
    @arrow
    def _cby1l3_45():
        def _cby1l3_46(body):
            @arrow
            def _cby1l3_47():
                body.querySelector("#sl-dc-prev").textContent = ((("Rolls " + dcCount) + "d") + dcSides) + "! Tap the chip to roll again!"
            prev = _cby1l3_47
            @arrow
            def _cby1l3_48(v):
                dcCount = v
                prev()
            pickPills(body, "data-n", _cby1l3_48)
            @arrow
            def _cby1l3_49(v):
                dcSides = v
                prev()
            pickPills(body, "data-s", _cby1l3_49)
            prev()
            onOk = lambda: dcBuildChip(dcCount, dcSides)
        return form("Dice Roller", "Insert", ((("<label>How many dice" + pills("data-n", [1, 2, 3, 4, 5, 6], dcCount)) + "</label><label>Sides") + pills("data-s", [4, 6, 8, 10, 12, 20, 100], dcSides, lambda v: "d" + v)) + "</label><div class=\"sl-status\" id=\"sl-dc-prev\"></div>", _cby1l3_46)
    @arrow
    def _cby1l3_54():
        def _cby1l3_55(body):
            min = body.querySelector("#sl-pm-min")
            @arrow
            def _cby1l3_56(v):
                min.value = String(v)
                check()
            pickPills(body, "data-m", _cby1l3_56)
            @arrow
            def _cby1l3_57():
                v = parseFloat(min.value)
                $("sl-form-ok").disabled = not (isFinite(v) and (v > 0))
            check = _cby1l3_57
            @arrow
            def _cby1l3_58():
                body.querySelectorAll("[data-m]").forEach(lambda x: x.classList.toggle("active", parseFloat(x.getAttribute("data-m")) == parseFloat(min.value)))
                check()
            min.addEventListener("input", _cby1l3_58)
            onOk = lambda: pmBuildChip(body.querySelector("#sl-pm-label").value.trim() or "Focus", Math.max(1, Math.min(180, parseFloat(min.value) or 25)))
        return form("Focus Timer", "Insert", (((field("sl-pm-label", "Label", "Focus") + "<label>Minutes") + pills("data-m", [5, 10, 15, 25, 45, 60], 25)) + "</label>") + field("sl-pm-min", "Or type minutes (1 to 180)", "25", "number"), _cby1l3_55)
    @arrow
    def _cby1l3_61():
        def _cby1l3_62(body):
            f = body.querySelector("#sl-fl-front")
            b = body.querySelector("#sl-fl-back")
            @arrow
            def _cby1l3_63():
                $("sl-form-ok").disabled = (not f.value.trim()) or (not b.value.trim())
            check = _cby1l3_63
            f.addEventListener("input", check)
            b.addEventListener("input", check)
            onOk = lambda: flBuildChip(f.value.trim(), b.value.trim())
        return form("Flashcard", "Insert", field("sl-fl-front", "Front (question)", "", "area") + field("sl-fl-back", "Back (answer)", "", "area"), _cby1l3_62)
    @arrow
    def _cby1l3_69():
        def _cby1l3_70(body):
            msg = body.querySelector("#sl-tc-msg")
            when = body.querySelector("#sl-tc-when")
            st = body.querySelector("#sl-tc-status")
            when.min = tcLocalInputValue(Date.now() + 60000)
            @arrow
            def _cby1l3_72(b):
                def _cby1l3_73():
                    d = new Date()
                    a = b.getAttribute("data-add")
                    if a == "day":
                        d.setDate(d.getDate() + 1)
                    elif a == "week":
                        d.setDate(d.getDate() + 7)
                    elif a == "month":
                        d.setMonth(d.getMonth() + 1)
                    else:
                        d.setFullYear(d.getFullYear() + 1)
                    when.value = tcLocalInputValue(d.getTime())
                    body.querySelectorAll("[data-add]").forEach(lambda x: x.classList.toggle("active", x == b))
                    check()
                return b.addEventListener("click", _cby1l3_73)
            body.querySelectorAll("[data-add]").forEach(_cby1l3_72)
            @arrow
            def _cby1l3_74():
                t = new Date(when.value).getTime() if when.value else NaN
                ok = False
                bad = False
                let text
                if not msg.value.trim():
                    text = "Write a message for the future!"
                elif isNaN(t):
                    text = "Pick when it opens!"
                    bad = True
                elif t <= Date.now():
                    text = "Pick a time in the future!"
                    bad = True
                else:
                    text = ((("Opens " + tcFormatDate(t)) + " (in ") + tcLeftLabel(t - Date.now())) + ")!"
                    ok = True
                st.textContent = text
                st.classList.toggle("bad", bad)
                $("sl-form-ok").disabled = not ok
            check = _cby1l3_74
            msg.addEventListener("input", check)
            when.addEventListener("input", check)
            when.addEventListener("change", check)
            onOk = lambda: tcBuildChip(body.querySelector("#sl-tc-label").value.trim() or "Time Capsule", msg.value.trim(), new Date(when.value).getTime())
        return form("Time Capsule", "Seal it", ((field("sl-tc-label", "Label", "Time Capsule") + field("sl-tc-msg", "A message for the future", "", "area")) + field("sl-tc-when", "Opens on", tcLocalInputValue(Date.now() + (7 * 86400000)), "datetime-local")) + "<div class=\"sl-pills\"><button type=\"button\" class=\"sl-pill\" data-add=\"day\">+1 day</button><button type=\"button\" class=\"sl-pill active\" data-add=\"week\">+1 week</button><button type=\"button\" class=\"sl-pill\" data-add=\"month\">+1 month</button><button type=\"button\" class=\"sl-pill\" data-add=\"year\">+1 year</button></div><div class=\"sl-status\" id=\"sl-tc-status\"></div>", _cby1l3_70)
    SKILLS = {"dice": _cby1l3_45, "timer": _cby1l3_54, "flashcard": _cby1l3_61, "capsule": _cby1l3_69}
    def toNewStyle():
        try:
            localStorage.setItem("radii-mobile-style-bitbook", "new")
        except Exception as e:
            pass
        location.href = "new/"
    def start():
        if not $("sl-tags-sheet"):
            return
        tagsBtn = $("sl-tags-btn")
        skillsBtn = $("sl-skills-btn")
        [tagsBtn, skillsBtn].forEach(lambda b: b and b.addEventListener("mousedown", lambda e: e.preventDefault()))
        if tagsBtn:
            @arrow
            def _cby1l3_75():
                click(700)
                show("sl-tags-sheet" if $("sl-tags-sheet").hidden else None)
            tagsBtn.addEventListener("click", _cby1l3_75)
        if skillsBtn:
            @arrow
            def _cby1l3_76():
                click(700)
                show("sl-skills-sheet" if $("sl-skills-sheet").hidden else None)
            skillsBtn.addEventListener("click", _cby1l3_76)
        $("sl-shield").addEventListener("click", hide)
        document.querySelectorAll(".sl-sheet .sl-x").forEach(lambda x: x.addEventListener("click", hide))
        $("sl-form-cancel").addEventListener("click", hide)
        @arrow
        def _cby1l3_77(e):
            if (e.key == "Escape") and (not $("sl-shield").hidden):
                hide()
        document.addEventListener("keydown", _cby1l3_77)
        @arrow
        def _cby1l3_79(b):
            @arrow
            def _cby1l3_80():
                f = TAGS[b.getAttribute("data-tag")]
                if f:
                    f()
            return b.addEventListener("click", _cby1l3_80)
        document.querySelectorAll("#sl-tags-sheet [data-tag]").forEach(_cby1l3_79)
        @arrow
        def _cby1l3_82(b):
            def _cby1l3_83():
                f = SKILLS[b.getAttribute("data-skill")]
                if f:
                    f()
                else:
                    toNewStyle()
            return b.addEventListener("click", _cby1l3_83)
        document.querySelectorAll("#sl-skills-sheet [data-skill]").forEach(_cby1l3_82)
        def _cby1l3_84():
            if this.disabled or (not onOk):
                return
            chip = onOk()
            if not chip:
                return
            hide()
            insertChip(chip)
        $("sl-form-ok").addEventListener("click", _cby1l3_84)
        # Tapping a chip in the note: flip, start/reset, roll, open, tick!
        c = cv()
        if not c:
            return
        ACT = [[".fl-chip", flFlip], [".pm-chip", pmToggle], [".dc-chip", dcRollChip], [".tc-chip", tcToggleChip]]
        @arrow
        def _cby1l3_85(t):
            for sel, fn in ACT:
                const el = t.closest(sel) if (t and t.closest) else None
                if el and c.contains(el):
                    return [el, fn]
            return None
        chipAt = _cby1l3_85
        @arrow
        def _cby1l3_86(e):
            if chipAt(e.target):
                e.preventDefault()
        c.addEventListener("mousedown", _cby1l3_86)
        def _cby1l3_87(e):
            hit = chipAt(e.target)
            if hit:
                e.preventDefault()
                hit[1](hit[0])
                save()
                return
            box = e.target.closest(".tag-check-box") if (e.target and e.target.closest) else None
            if box:
                if box.checked:
                    box.setAttribute("checked", "")
                else:
                    box.removeAttribute("checked")
                save()
        c.addEventListener("click", _cby1l3_87)
        # a dropdown chip keeps its pick when the note is saved
        def _cby1l3_88(e):
            s = e.target
            if ((not s) or (not s.classList)) or (not s.classList.contains("tag-drop-select")):
                return
            @arrow
            def _cby1l3_89(o):
                if o.selected:
                    o.setAttribute("selected", "")
                else:
                    o.removeAttribute("selected")
            Array.from(s.options).forEach(_cby1l3_89)
            save()
        c.addEventListener("change", _cby1l3_88)
        # running timers keep counting (their end time is saved on the chip), capsules count down too
        pmSweep()
        tcSweep()
        setInterval(tcSweep, 30000)
        try:
            def _cby1l3_90(recs):
                for r in recs:
                    if (r.type == "childList") and r.addedNodes.length:
                        pmSweep()
                        tcSweep()
                        return
            new MutationObserver(_cby1l3_90).observe(c, {"childList": True, "subtree": True})
        except Exception as e:
            pass
    if document.readyState == "loading":
        document.addEventListener("DOMContentLoaded", start)
    else:
        start()
_cby1l3_11()
