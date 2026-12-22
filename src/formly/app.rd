# radix: js strict wrap
# Formly! Build a form, preview it like a visitor, and trade .kfe (editable), .kfv (viewable)
# and .kfa (answers) files. Plain JavaScript, no build step!
# The whole form lives in one state object as plain data, and becomes JSON only at the edges!
STORAGE_KEY = "formly_doc_v1"
# Formly's violet accent
ACCENT = "#9D84FF"
FIELD_TYPES = ["text", "textarea", "select", "chip", "optrow", "rating", "checkbox"]
TYPE_NAMES = {"optrow": "Option Row"}
def typeName(t):
    return TYPE_NAMES[t] or t[0].toUpperCase() + t.slice(1)
# an Option Row has between 2 and 10 buttons
ROW_MIN = 2
ROW_MAX = 10
def starterForm():
    return {"title": "My Awesome Frutiger Aero Form", "description": "Please fill out the fields below and export your answers when finished!", "fields": [{"id": "f1", "type": "text", "label": "#G#Your Full Name#", "placeholder": "e.g. Duck User", "value": "", "options": ""}, {"id": "f2", "type": "select", "label": "Favorite Design Aesthetic", "placeholder": "", "value": "Frutiger Aero", "options": "Frutiger Aero, Flat Design, Neumorphism, Y2K Retro"}, {"id": "f3", "type": "chip", "label": "Preferred Platforms", "placeholder": "", "value": "Bluesky", "options": "Bluesky, Mastodon, Matrix, Discord"}, {"id": "f4", "type": "rating", "label": "Rate this interface experience", "placeholder": "", "value": "5", "options": "1, 2, 3, 4, 5"}, {"id": "f5", "type": "textarea", "label": "Why do you love glossy interfaces?", "placeholder": "Write your thoughts here...", "value": "", "options": ""}, {"id": "f6", "type": "checkbox", "label": "Subscribe to Aero updates newsletter", "placeholder": "", "value": True, "options": ""}]}
# mode is "builder", "view" or "readonly-answers"
# locked is true for a viewable (.kfv) form: it can be filled in, never edited
state = {"form": starterForm(), "mode": "builder", "locked": False}
# The ribbon and live collaboration hook in here instead of wrapping functions!
renderHooks = []
changeHooks = []
def $(id):
    return document.getElementById(id)
def form():
    return state.form
def fields():
    return state.form.fields
def mode():
    return state.mode
def builder():
    return state.mode == "builder"
def locked():
    return not not state.locked
def notify(msg):
    return window.OfficeShell.toast(msg) if window.OfficeShell and window.OfficeShell.toast else alert(msg)
LOCKED_MSG = "This is a view-only form: you can fill it in, but not edit it!"
def filled(s):
    return s != undefined and s is not null and s != ""
def updateField(id, f):
    def map_x(x):
        return f(Object.assign({}, x)) if x.id == id else x
    state.form = Object.assign({}, state.form, {"fields": fields().map(map_x)})
# --- Web Audio synthesizer ---
def clickSound(frequency=600, duration=0.08):
    try:
        C = window.AudioContext or window.webkitAudioContext
        ctx = window.audioCtx or (window.audioCtx := new C())
        osc = ctx.createOscillator()
        gain = ctx.createGain()
        now = ctx.currentTime
        osc.type = "sine"
        osc.frequency.value = frequency
        gain.gain.setValueAtTime(0.05, now)
        gain.gain.exponentialRampToValueAtTime(0.001, now + duration)
        osc.connect(gain)
        gain.connect(ctx.destination)
        osc.start()
        osc.stop(now + duration)
    except Exception as e:
        # no sound, no problem
        pass
# --- Keydown: the full renderer from keydown.js (chips, highlights, Gel Series, Unique Styles, blocks and all) ---
def keydownHTML(text):
    if not text or not String(text).trim():
        return ""
    return kdRender(String(text))
# Does the text use any Keydown? (it renders to something other than plain text)
def keydown(text):
    return not not text and keydownHTML(text) != kdEscapeHtml(String(text))
# --- Saving: the form survives reloads (and lives under its ?file= ID)! ---
def save():
    try:
        localStorage.setItem(STORAGE_KEY, JSON.stringify({"form": form(), "mode": "builder" if builder() else "view", "locked": locked()}))
    except Exception as e:
        # storage full or blocked
        pass
    def each_f(f):
        return f()
    changeHooks.forEach(each_f)
# --- Little DOM helpers ---
def el(tag, css):
    e = document.createElement(tag)
    if css:
        e.style.cssText = css
    return e
MONO = "font-family: 'JetBrains Mono', monospace;"
def optionsOf(field, fallback):
    def map_s(s):
        return s.trim()
    return (field.options or fallback).split(",").map(map_s)
# --- Chip Select chips: each option gets its own gel color, in order ---
CHIP_COLORS = ["blue", "green", "purple", "orange", "pink", "teal", "gold", "red", "cyan", "lime"]
justPicked = ""
def chipButton(text, i, on, pop, locked, pick):
    chip = el("button")
    chip.type = "button"
    chip.className = "fm-chip gel-bubble-chip gel-chip-" + CHIP_COLORS[i % CHIP_COLORS.length] + (" is-on" if on else "") + (" fm-pop" if pop else "")
    chip.setAttribute("role", "radio")
    chip.setAttribute("aria-checked", String(on))
    chip.disabled = locked
    dot = el("span")
    dot.className = "fm-chip-dot"
    dot.setAttribute("aria-hidden", "true")
    label = el("span")
    label.textContent = text
    chip.appendChild(dot)
    chip.appendChild(label)
    if pick:
        chip.onclick = pick
    return chip
# --- Option Row: a centered row of buttons; click one to answer, click another to change it ---
def optionRow(field, locked):
    row = el("div")
    row.className = "fm-optrow"
    row.setAttribute("role", "radiogroup")
    row.setAttribute("aria-label", String(field.label or "Choices").replace(regex(r"<[^>]*>", "g"), ""))
    def each_o(o, i):
        key = field.id + "\u0000" + o
        const on = o == field.value
        b = el("button")
        b.type = "button"
        b.className = "fm-opt" + (" is-on" if on else "") + (" fm-pop" if key == justPicked else "")
        b.setAttribute("role", "radio")
        b.setAttribute("aria-checked", String(on))
        b.disabled = locked
        b.textContent = o
        def onclick_2():
            clickSound(620 + i * 50, 0.06)
            justPicked = key
            def update_field_fn_f(f):
                return Object.assign(f, {"value": o})
            updateField(field.id, update_field_fn_f)
            render()
        b.onclick = onclick_2
        row.appendChild(b)
    optionsOf(field, "Option 1, Option 2, Option 3").forEach(each_o)
    justPicked = ""
    return row
# the builder's "Buttons: − 4 +" stepper: adds "Option N" buttons or drops the last ones
def buttonCount(field):
    wrap = el("div")
    wrap.className = "fm-count"
    def names():
        return optionsOf(field, "").filter(Boolean)
    n = names().length
    def step(d):
        list = names()
        want = Math.min(ROW_MAX, Math.max(ROW_MIN, list.length + d))
        while list.length < want:
            list.push("Option " + (list.length + 1))
        list.length = want
        clickSound(760 if d > 0 else 520, 0.05)
        def update_field_fn_f_2(f):
            return Object.assign(f, {"options": list.join(", "), "value": f.value if list.includes(f.value) else ""})
        updateField(field.id, update_field_fn_f_2)
        render()
    label = el("span")
    label.textContent = "Buttons"
    minus = el("button")
    count = el("output")
    plus = el("button")
    minus.type = plus.type = "button"
    minus.textContent = "−"
    plus.textContent = "+"
    minus.setAttribute("aria-label", "Fewer buttons")
    plus.setAttribute("aria-label", "More buttons")
    minus.disabled = n <= ROW_MIN
    plus.disabled = n >= ROW_MAX
    def onclick_3():
        return step(-1)
    minus.onclick = onclick_3
    def onclick_4():
        return step(1)
    plus.onclick = onclick_4
    count.textContent = String(n)
    def each_x(x):
        return wrap.appendChild(x)
    [label, minus, count, plus].forEach(each_x)
    return wrap
# --- One field card ---
def builderHeader(field):
    id = field.id
    row = el("div", "display: flex; justify-content: space-between; align-items: center; gap: 10px;")
    box = el("div", "position: relative; flex: 1; display: flex; align-items: center; border: 1px solid #cbd5e1; border-radius: 6px; background: #fff; padding: 0 0 0 10px; min-height: 34px; overflow: hidden;")
    title = el("div", MONO + "font-weight: 700; font-size: 0.95rem; outline: none; flex: 1; color: #1e293b; white-space: pre-wrap; word-break: break-all;")
    badge = el("img", "height: 100%; width: 44px; display: " + ("block" if keydown(field.label) else "none") + "; margin: 0; object-fit: cover; flex-shrink: 0; filter: drop-shadow(rgba(0, 219, 255, 0.5) -2px 0px 6px);")
    typeSelect = el("select", MONO + "font-size: 0.85rem; border: 1px solid #cbd5e1; border-radius: 6px; padding: 6px; background: #fff; outline: none; cursor: pointer; color: #334155;")
    del_ = el("button", "background: #ef4444; color: #fff; border: none; border-radius: 50%; width: 24px; height: 24px; font-weight: bold; cursor: pointer; display: flex; align-items: center; justify-content: center;")
    def labelNow():
        def find_x(x):
            return x.id == id
        f = fields().find(find_x)
        return f.label if f else undefined
    title.contentEditable = True
    title.innerHTML = keydownHTML(field.label)
    badge.src = "keydown.svg"
    badge.alt = "Keydown Active"
    badge.title = "Valid Keydown syntax detected!"
    def oninput_2():
        text = title.textContent
        def update_field_fn_f_3(f):
            return Object.assign(f, {"label": text})
        updateField(id, update_field_fn_f_3)
        badge.style.display = "block" if keydown(text) else "none"
    title.oninput = oninput_2
    def onblur_2():
        title.innerHTML = keydownHTML(labelNow())
    title.onblur = onblur_2
    def onfocus_2():
        title.textContent = labelNow()
    title.onfocus = onfocus_2
    box.appendChild(title)
    box.appendChild(badge)
    def each_t(t):
        opt = el("option")
        opt.value = t
        opt.textContent = typeName(t).toUpperCase()
        if t == field.type:
            opt.selected = True
        typeSelect.appendChild(opt)
    FIELD_TYPES.forEach(each_t)
    def onchange_2(e):
        clickSound(500, 0.05)
        t = e.target.value
        def update_field_fn_f_4(f):
            f.type = t
            if t == "checkbox":
                f.value = False
            return f
        updateField(id, update_field_fn_f_4)
        render()
    typeSelect.onchange = onchange_2
    del_.innerHTML = "&times;"
    del_.title = "Remove Field"
    def onclick_5():
        clickSound(300, 0.08)
        def keep_x(x):
            return x.id != id
        state.form = Object.assign({}, state.form, {"fields": fields().filter(keep_x)})
        render()
    del_.onclick = onclick_5
    row.appendChild(box)
    row.appendChild(typeSelect)
    row.appendChild(del_)
    return row
def optionsInput(field):
    input = el("input", MONO + "font-size: 0.8rem; border: 1px solid #e2e8f0; border-radius: 6px; padding: 6px 10px; background: rgba(0,0,0,0.02); outline: none; color: #64748b;")
    input.type = "text"
    input.value = field.options or ""
    input.placeholder = "Options separated by comma (e.g. Option 1, Option 2)"
    def oninput_3(e):
        v = e.target.value
        def update_field_fn_f_5(f):
            return Object.assign(f, {"options": v})
        updateField(field.id, update_field_fn_f_5)
    input.oninput = oninput_3
    return input
def answerInput(field):
    id = field.id
    const locked = builder()
    def setValue(v):
        def update_field_fn_f_6(f):
            return Object.assign(f, {"value": v})
        return updateField(id, update_field_fn_f_6)
    def text(v):
        return "" if v == undefined or v is null or v == False else String(v)
    boxCss = MONO + "width: 100%; padding: 10px; border: 1px solid #cbd5e1; border-radius: 8px; background: rgba(255,255,255,0.9); outline: none; box-sizing: border-box; color: #334155;"
    def choices(fallback, sound, redraw):
        select = el("select", boxCss + "cursor: pointer;")
        select.disabled = locked
        def each_o_2(o):
            opt = el("option")
            opt.value = o
            opt.textContent = o
            if o == field.value:
                opt.selected = True
            select.appendChild(opt)
        optionsOf(field, fallback).forEach(each_o_2)
        def onchange_3(e):
            clickSound(sound, 0.05)
            setValue(e.target.value)
            if redraw:
                render()
        select.onchange = onchange_3
        return select
    switch field.type:
        case "text":
            block:
                input = el("input", boxCss)
                input.type = "text"
                input.value = text(field.value)
                input.placeholder = field.placeholder or "Enter value..."
                input.disabled = locked
                def oninput_4(e):
                    return setValue(e.target.value)
                input.oninput = oninput_4
                return input
        case "textarea":
            block:
                area = el("textarea", boxCss + "height: 80px; resize: vertical;")
                area.value = text(field.value)
                area.placeholder = field.placeholder or "Enter detailed text..."
                area.disabled = locked
                def oninput_5(e):
                    return setValue(e.target.value)
                area.oninput = oninput_5
                return area
        case "select":
            return choices("Option 1, Option 2", 650, False)
        case "chip":
            block:
                # the choices are glossy Bubble Chips: tap one to pick it!
                const row = el("div")
                row.className = "fm-chip-row"
                row.setAttribute("role", "radiogroup")
                row.setAttribute("aria-label", String(field.label or "Choices").replace(regex(r"<[^>]*>", "g"), ""))
                def each_o_3(o, i):
                    const on = o == field.value
                    def chip_button_fn():
                        clickSound(700 + i * 40, 0.06)
                        justPicked = field.id + "\u0000" + o
                        setValue(o)
                        render()
                    row.appendChild(chipButton(o, i, on, field.id + "\u0000" + o == justPicked, locked, chip_button_fn))
                optionsOf(field, "Chip 1, Chip 2").forEach(each_o_3)
                justPicked = ""
                return row
        case "optrow":
            return optionRow(field, locked)
        case "rating":
            block:
                const row = el("div", "display: flex; gap: 6px; align-items: center;")
                current = parseInt(field.value, 10)
                if isNaN(current):
                    current = 5
                cfor let i = 1; i <= 5; i += 1:
                    star = el("button", "background: transparent; border: none; font-size: 1.5rem; cursor: pointer; color: " + ("#f59e0b" if i <= current else "#cbd5e1") + ";")
                    star.type = "button"
                    star.innerHTML = "★" if i <= current else "☆"
                    star.disabled = locked
                    def onclick_6():
                        clickSound(750 + i * 30, 0.06)
                        setValue(String(i))
                        render()
                    star.onclick = onclick_6
                    row.appendChild(star)
                return row
        case "checkbox":
            block:
                label = el("label", "display: flex; align-items: center; gap: 10px;" + MONO + "font-size: 0.9rem; cursor: pointer; color: #334155;")
                box = el("input")
                span = el("span")
                box.type = "checkbox"
                box.checked = not not field.value
                box.disabled = locked
                def onchange_4(e):
                    clickSound(700, 0.05)
                    setValue(e.target.checked)
                box.onchange = onchange_4
                span.textContent = "Enable / True"
                label.appendChild(box)
                label.appendChild(span)
                return label
        default:
            return el("div")
def fieldCard(field):
    card = el("div", "background: rgba(255, 255, 255, 0.85); border: 1px solid rgba(255, 255, 255, 0.9); border-radius: 12px; padding: 16px; box-shadow: 0 4px 15px rgba(0,0,0,0.04); display: flex; flex-direction: column; gap: 10px; position: relative;")
    wrap = el("div")
    card.className = "form-field-card"
    if builder():
        card.appendChild(builderHeader(field))
        if field.type == "select" or field.type == "chip" or field.type == "optrow":
            card.appendChild(optionsInput(field))
        if field.type == "optrow":
            card.appendChild(buttonCount(field))
    else:
        label = el("div", MONO + "font-weight: 700; font-size: 0.95rem; color: #1e293b;")
        label.innerHTML = keydownHTML(field.label or "Untitled Field")
        card.appendChild(label)
    if mode() == "readonly-answers":
        read = el("div", MONO + "width: 100%; padding: 10px; border: 1px solid #cbd5e1; border-radius: 8px; background: rgba(157, 132, 255, 0.1); color: #1e293b; box-sizing: border-box; font-weight: bold;")
        if field.type == "chip" and filled(field.value):
            # a chip answer shows as the chip that was picked
            opts = optionsOf(field, String(field.value))
            read.appendChild(chipButton(String(field.value), Math.max(0, opts.indexOf(String(field.value))), True, False, True, None))
        elif field.type == "optrow":
            # an Option Row answer shows the whole row, with the picked button lit
            read.style.background = "transparent"
            read.style.border = "none"
            read.appendChild(optionRow(field, True))
        else:
            read.textContent = String(field.value) if filled(field.value) else "(No answer provided)"
        wrap.appendChild(read)
    else:
        wrap.appendChild(answerInput(field))
    card.appendChild(wrap)
    return card
# --- Render engine ---
def render():
    js(r"""const { title, description } = form();""")
    declare title, description
    titleInput = $("form-title-input")
    descInput = $("form-desc-input")
    badge = $("mode-badge")
    if builder():
        const header = $("view-form-header")
        if header:
            header.style.display = "none"
        titleInput.style.display = "block"
        descInput.style.display = "block"
        titleInput.value = title
        descInput.value = description
        $("builder-controls").style.display = "flex"
        $("view-mode-footer").style.display = "none"
        badge.textContent = "BUILDER"
        $("formula-input").value = "Builder mode"
        $("btn-download-kfe").style.display = "flex"
        $("btn-download-kfv-text").textContent = "Download Viewable"
    else:
        answers = mode() == "readonly-answers"
        let header = $("view-form-header")
        if not header:
            header = el("div")
            header.id = "view-form-header"
            titleInput.parentNode.insertBefore(header, titleInput)
        titleInput.style.display = "none"
        descInput.style.display = "none"
        header.innerHTML = "<div style=\"font-family: 'JetBrains Mono', monospace; font-size: 1.4rem; font-weight: 800; color: #1e293b; margin-bottom: 8px;\">" + keydownHTML(title) + "</div>" + "<div style=\"font-family: 'JetBrains Mono', monospace; font-size: 0.9rem; color: #475569; white-space: pre-wrap;\">" + keydownHTML(description) + "</div>"
        header.style.display = "block"
        $("builder-controls").style.display = "none"
        $("view-mode-footer").style.display = "none" if answers else "flex"
        badge.textContent = "VIEWING SUBMITTED ANSWERS (.kfa)" if answers else "VIEWER (.kfv)"
        $("formula-input").value = "Viewing submitted user response file (.kfa)." if answers else "Fill out your responses below and click Download answers at the bottom!"
        $("btn-download-kfe").style.display = "none"
        $("btn-download-kfv-text").textContent = "Download form"
        if locked():
            badge.textContent = "VIEW-ONLY FORM (.kfv)"
            $("formula-input").value = "This form is view-only: fill it in and click Download answers at the bottom!"
    # Formly Classic's Create Form button would open the builder, so a view-only form hides it
    $("btn-create-form").style.display = "none" if locked() else ""
    # and live sharing (which could edit it) is hidden too
    document.body.classList.toggle("fm-locked", locked())
    badge.style.color = ACCENT
    list = $("form-fields-list")
    list.innerHTML = ""
    def each_f_2(f):
        return list.appendChild(fieldCard(f))
    fields().forEach(each_f_2)
    save()
    def each_f_3(f):
        return f()
    renderHooks.forEach(each_f_3)
# --- Building ---
def addField(type):
    if locked():
        notify(LOCKED_MSG)
        return
    clickSound(800, 0.08)
    state.form = Object.assign({}, state.form, {"fields": fields().concat([{"id": "f_" + Math.random().toString(36).substring(2, 9), "type": type, "label": "New " + typeName(type) + " Field", "placeholder": "", "value": False if type == "checkbox" else ("5" if type == "rating" else ""), "options": "Option 1, Option 2, Option 3" if type == "select" or type == "chip" or type == "optrow" else ""}])})
    render()
def setMode(m):
    if locked() and m == "builder":
        notify(LOCKED_MSG)
        return
    state.mode = m
    render()
def resetForm():
    state.form = {"title": "Untitled Form", "description": "Enter instructions here...", "fields": []}
    state.mode = "builder"
    state.locked = False
    render()
# --- Files: .kfe (editable), .kfv (viewable), .kfa (answers) ---
def download(content, filename, contentType):
    url = URL.createObjectURL(Blob([content], {"type": contentType}))
    a = document.createElement("a")
    a.href = url
    a.download = filename
    document.body.appendChild(a)
    a.click()
    document.body.removeChild(a)
    URL.revokeObjectURL(url)
def fileName(suffix):
    return (form().title or "form") + suffix
def pretty(data):
    return JSON.stringify(data, None, 2)
def downloadKfe():
    if locked():
        notify(LOCKED_MSG)
        return False
    clickSound(850, 0.1)
    download(pretty({"format": "kfe", "version": "1.0", "form": form()}), fileName(".kfe"), "application/json")
    return True
def downloadKfv():
    clickSound(850, 0.1)
    download(pretty({"format": "kfv", "version": "1.0", "form": form()}), fileName(".kfv"), "application/json")
def exportKfa():
    clickSound(900, 0.12)
    def map_f(f):
        o = {}
        def each_k(k):
            if k in f:
                o[k] = f[k]
        ["id", "label", "type", "value", "options"].forEach(each_k)
        return o
    answers = fields().map(map_f)
    download(pretty({"format": "kfa", "version": "1.0", "formTitle": form().title, "submittedAt": Date().toISOString(), "answers": answers}), fileName("_answers.kfa"), "application/json")
def loadFileText(text):
    try:
        doc = JSON.parse(text)
        switch doc.format:
            case "kfe":
                state.form = doc.form
                state.mode = "builder"
                state.locked = False
                alert("Editable Form (.kfe) loaded successfully!")
                break
            case "kfv":
                state.form = doc.form
                state.mode = "view"
                state.locked = True
                alert("Viewable Form (.kfv) loaded! It is view-only: fill it in and download your answers!")
                break
            case "kfa":
                state.mode = "readonly-answers"
                state.locked = False
                state.form = {"title": doc.formTitle or "Submitted Form Response", "description": "Submitted at: " + Date(doc.submittedAt).toLocaleString(), "fields": Array.from(doc.answers or [])}
                alert("Loaded Form Answers (.kfa) successfully!")
                break
            default:
                if Array.isArray(doc.fields):
                    state.form = doc
                    state.mode = "builder"
                    state.locked = False
        render()
    except Exception as e:
        alert("Error parsing file: Invalid format.")
# The file "Keep a file on this computer" writes and reads: a .kfe editable form
def make_2():
    return pretty({"format": "kfe", "version": "1.0", "form": form()})
def load_2(text):
    doc = JSON.parse(text)
    f = doc.form or (doc if Array.isArray(doc.fields) else None)
    if not f:
        raise Error("Invalid form")
    state.form = f
    state.mode = "builder"
    state.locked = False
    render()
window.radiiFileFormat = {"ext": ".kfe", "mime": "application/json", "make": make_2, "load": load_2}
# --- Wiring the page ---
def on(id, ev, f):
    e = $(id)
    if e:
        e.addEventListener(ev, f)
def wire():
    def on_fn():
        clickSound(450, 0.08)
        $("sidebar").classList.toggle("collapsed")
    on("sidebar-latch", "click", on_fn)
    def on_fn_2(e):
        state.form = Object.assign({}, state.form, {"title": e.target.value})
    on("form-title-input", "input", on_fn_2)
    def on_fn_3(e):
        state.form = Object.assign({}, state.form, {"description": e.target.value})
    on("form-desc-input", "input", on_fn_3)
    def each_btn(btn):
        def on_click():
            return addField(btn.dataset.type)
        return btn.addEventListener("click", on_click)
    document.querySelectorAll(".add-field-btn").forEach(each_btn)
    def on_fn_4():
        clickSound(750, 0.08)
        setMode("builder")
    on("btn-create-form", "click", on_fn_4)
    def on_fn_5():
        clickSound(350, 0.15)
        if confirm("Are you sure you want to reset the form workspace?"):
            resetForm()
    on("btn-clear-form", "click", on_fn_5)
    on("btn-download-kfe", "click", downloadKfe)
    on("btn-download-kfv", "click", downloadKfv)
    on("btn-export-kfa", "click", exportKfa)
    def on_fn_6():
        clickSound(750, 0.08)
        $("hidden-file-input").click()
    on("btn-upload-file", "click", on_fn_6)
    def on_fn_7(e):
        file = e.target.files[0]
        if file:
            reader = FileReader()
            def onload_2(ev):
                return loadFileText(ev.target.result)
            reader.onload = onload_2
            reader.readAsText(file)
        $("hidden-file-input").value = ""
    on("hidden-file-input", "change", on_fn_7)
    # typing anywhere in the form saves it (without redrawing under your cursor)
    def each_ev(ev):
        def on_e(e):
            if e.target and e.target.closest and e.target.closest("#form-builder-root"):
                save()
        return document.addEventListener(ev, on_e)
    ["input", "change"].forEach(each_ev)
    def on_focusout(e):
        if e.target.closest and e.target.closest("#form-fields-list"):
            save()
    document.addEventListener("focusout", on_focusout)
def restore():
    try:
        d = JSON.parse(localStorage.getItem(STORAGE_KEY) or "null")
        if d and d.form and Array.isArray(d.form.fields):
            state.form = d.form
            # a view-only form stays view-only after a reload
            if d.locked:
                state.locked = True
                state.mode = "view"
    except Exception as e:
        # a broken save just means a fresh form
        pass
# The ribbon (office.js) and live collaboration (collab.js) build on this!
window.Formly = {"state": state, "renderHooks": renderHooks, "changeHooks": changeHooks, "$": $, "form": form, "fields": fields, "mode": mode, "builder": builder, "locked": locked, "updateField": updateField, "save": save, "render": render, "addField": addField, "setMode": setMode, "resetForm": resetForm, "downloadKfe": downloadKfe, "downloadKfv": downloadKfv, "exportKfa": exportKfa}
# old global names, for anything that still calls them
window.renderForm = render
window.saveFormly = save
wire()
restore()
render()
