# radix: js strict wrap
# Humidnotes copy of Phosphor's Recall Keydown (Ctrl+J): a search box for every Keydown style and its syntax. Type a bit of syntax (#R#, ++, @neon...) or a name (rim chip, wavy,
# jelly) and the matching styles show up drawn as they will look. Enter (or a click) puts the style into the message box, Copy keeps just the syntax.
RECENT = "humidnotes_recall_recent_v1"
# quick things to drop in (the same list Writeout has under Ctrl+J > Snippets)
def fn_2():
    def D():
        return Date()
    def pad(n):
        return String(n).padStart(2, "0")
    out = []
    def add(cat, name, syn, extra):
        return out.push(Object.assign({"cat": cat, "name": name, "syn": syn}, extra or {}))
    # dates and times are worked out when you insert them
    def dyn(cat, name, fn):
        return add(cat, name, fn(), {"dyn": fn})
    def dyn_fn():
        return D().toLocaleDateString(undefined, {"weekday": "long", "year": "numeric", "month": "long", "day": "numeric"})
    dyn("Dates and time", "Today's date", dyn_fn)
    def dyn_fn_2():
        return D().toLocaleDateString()
    dyn("Dates and time", "Short date", dyn_fn_2)
    def dyn_fn_3():
        return D().getFullYear() + "-" + pad(D().getMonth() + 1) + "-" + pad(D().getDate())
    dyn("Dates and time", "Date as 2026-12-31", dyn_fn_3)
    def dyn_fn_4():
        return D().toLocaleTimeString(undefined, {"hour": "numeric", "minute": "2-digit"})
    dyn("Dates and time", "Time now", dyn_fn_4)
    def dyn_fn_5():
        return D().toLocaleString(undefined, {"dateStyle": "medium", "timeStyle": "short"})
    dyn("Dates and time", "Date and time", dyn_fn_5)
    def dyn_fn_6():
        return D().toLocaleDateString(undefined, {"weekday": "long"})
    dyn("Dates and time", "Weekday", dyn_fn_6)
    def dyn_fn_7():
        return D().toLocaleDateString(undefined, {"month": "long", "year": "numeric"})
    dyn("Dates and time", "Month and year", dyn_fn_7)
    def dyn_fn_8():
        return Date(Date.now() + 864e5).toLocaleDateString(undefined, {"weekday": "long", "month": "short", "day": "numeric"})
    dyn("Dates and time", "Tomorrow", dyn_fn_8)
    def dyn_fn_9():
        return Date(Date.now() + 7 * 864e5).toLocaleDateString(undefined, {"weekday": "long", "month": "short", "day": "numeric"})
    dyn("Dates and time", "Next week", dyn_fn_9)
    # little labels written as chips
    def each([w, c]):
        return add("Labels", w + " label", "#" + c + "#" + w + "#")
    [["TODO", "O"], ["NOTE", "B"], ["IDEA", "Y"], ["WARNING", "R"], ["DONE", "G"], ["IMPORTANT", "PR"], ["FIXME", "R"], ["DRAFT", "SL"], ["NEW", "C"], ["BETA", "PK"], ["FYI", "T"], ["REVIEW", "GL"], ["BLOCKED", "R"], ["IN PROGRESS", "O"], ["LATER", "FG"]].forEach(each)
    # starters
    add("Templates", "Action item", "- [ ] Name: what needs doing (due Friday)", {"ph": "what needs doing"})
    add("Templates", "Meeting line", "**Meeting:** Title · Date · Who is there", {"ph": "Title"})
    add("Templates", "Pros and cons", "**Pros:** this is good · **Cons:** this is not", {"ph": "this is good"})
    add("Templates", "Decision", "**Decision:** what we chose, because why", {"ph": "what we chose"})
    add("Templates", "Question and answer", "**Q:** the question · **A:** the answer", {"ph": "the question"})
    add("Templates", "Quote with author", "> \"A quote goes here\" — Author", {"ph": "A quote goes here"})
    add("Templates", "Link", "[link words](https://example.com)", {"ph": "link words"})
    add("Templates", "Picture", "![what the picture shows](https://example.com/picture.png)", {"ph": "what the picture shows"})
    add("Templates", "Email link", "[Write to me](mailto:name@example.com)", {"ph": "Write to me"})
    add("Templates", "Signature", "— Your name", {"ph": "Your name"})
    add("Templates", "Rating with stars", "★★★★☆ four out of five")
    add("Templates", "Progress bar", "▰▰▰▰▱▱ 66%")
    add("Templates", "Lorem ipsum", "Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.")
    add("Templates", "Placeholder name", "Alex Morgan")
    add("Templates", "Zero width break", "​")
    # symbols
    def sym(cat, list):
        def each_s(s):
            return add(cat, s + " symbol", s)
        return list.split(" ").forEach(each_s)
    sym("Arrows", "→ ← ↑ ↓ ↔ ⇒ ⇐ ⇔ ➜ ↩ ↪ ⟶ ⟵ ↗ ↘")
    sym("Symbols", "✓ ✔ ✗ ✘ ★ ☆ ♥ ♡ • ◦ … — – © ® ™ § ¶ † ‡ № ✦ ✧ ❖ ☀ ☾ ☁ ✿")
    sym("Math", "± × ÷ ≈ ≠ ≤ ≥ ∞ π √ ∑ ∆ µ ° ² ³ ½ ¼ ¾ ‰ ∈ ∩ ∪ ⊂ ∀ ∃ ¬ ∴")
    sym("Money", "€ £ ¥ ¢ ₹ ₩ ₽ ฿ ₿ ¤")
    sym("Emoji", "😀 😂 🙂 😍 😎 🤔 😢 😡 👍 👎 👏 🙌 🎉 ❤️ 💔 ✅ ❌ ⚠️ 💡 🔥 ⭐ 🚀 📌 📎 📝 📅 🔒 🔑 ☕ 🍕 🎵 🌈")
    return out
SNIPPETS = fn_2()
GROUPS = ["All", "Core syntax", "Styles", "Chips", "Aero chips", "Rim chips", "Gel styles", "Mark chips", "Highlights", "Wobble and jelly", "Dark chips", "Effects", "Style packs", "Poolside", "Unique", "Snippets", "Tags"]
# the category tabs look at the style's category name; the others look at where the entry comes from
CATS = {"Chips": regex(r"^(?!.*pack)(?!dark gel).*chip", "i"), "Aero chips": regex(r"aero", "i"), "Rim chips": regex(r"^rim", "i"), "Gel styles": regex(r"^gel|\bgel\b", "i"), "Mark chips": regex(r"mark", "i"), "Highlights": regex(r"highlight|marker|select|underline|strike|^gel box|bracket|accent|halo|spotlight", "i"), "Wobble and jelly": regex(r"wobble|jelly", "i"), "Dark chips": regex(r"^dark|^midnight", "i"), "Effects": regex(r"effect|neon|glow", "i"), "Style packs": regex(r"pack", "i")}
PAGE = 30
index = None
loadingData = None
open = None
def lower(s):
    return String(s).toLowerCase()
def el(tag, props, *kids):
    e = document.createElement(tag)
    for k, v in Object.entries(props or {}):
        if k == "class":
            e.className = v
        elif k == "text":
            e.textContent = v
        elif k.startsWith("on"):
            e.addEventListener(k.slice(2), v)
        elif v != False and v != None:
            e.setAttribute(k, v)
    def each_c(c):
        return c != None and e.append(c)
    kids.flat().forEach(each_c)
    return e
def loadData():
    if window.PHRECALL:
        return Promise.resolve(window.PHRECALL)
    if loadingData:
        return loadingData
    def fn_ok(ok, no):
        s = document.createElement("script")
        s.src = "recall-data.js?v=" + (window.HN_RECALL_V or "1")
        def onload_2():
            return ok(window.PHRECALL) if window.PHRECALL else no(Error("no data"))
        s.onload = onload_2
        def onerror_2():
            loadingData = None
            no(Error("Could not load the style list!"))
        s.onerror = onerror_2
        document.head.append(s)
    loadingData = Promise(fn_ok)
    return loadingData
def build(d):
    if index:
        return index
    out = []
    def add(src, name, cat, syn, extra):
        return out.push(Object.assign({"src": src, "name": name, "cat": cat, "syn": syn, "hay": lower(name + " " + cat + " " + syn)}, extra))
    def each_2([n, c, o, cl]):
        return add("Styles", n, d.cats[c], o + "text" + cl, {"open": o, "close": cl})
    d.st.forEach(each_2)
    def each_3([n, syn, sample, ph]):
        return add("Core syntax", n, "Core syntax", syn, {"sample": sample, "ph": ph})
    d.sy.forEach(each_3)
    def any_x(x):
        return x[1] == "- [ ] text"
    if not d.sy.some(any_x):
        add("Core syntax", "Checkbox (to do)", "Core syntax", "- [ ] text", {"sample": "- [ ] Buy milk"})
        add("Core syntax", "Checkbox (done)", "Core syntax", "- [x] text", {"sample": "- [x] Buy milk"})
    def each_4([n, c, syn]):
        return add("Poolside", n, d.cats[c], syn, {})
    d.ps.forEach(each_4)
    def each_5([n, c, syn]):
        return add("Unique", n, d.cats[c], syn, {})
    d.us.forEach(each_5)
    def each_6([n, c, syn, o, cl, ph, sample]):
        return add("Tags", n, d.cats[c], syn, {"open": o, "close": cl, "ph": ph, "sample": sample})
    d.dc.forEach(each_6)
    def each_c_2(c):
        return out.push({"src": "Snippets", "name": c.name, "cat": c.cat, "syn": c.syn, "hay": lower(c.name + " " + c.cat + " snippet " + c.syn), "sample": c.syn.slice(0, 80) + "…" if c.syn.length > 80 else c.syn, "ph": c.ph or None, "dyn": c.dyn or None})
    SNIPPETS.forEach(each_c_2)
    index = out
    return out
def score(e, q, ql, tokens):
    syn = lower(e.syn)
    name = lower(e.name)
    s = 0
    if e.open and e.open.startsWith(q):
        s = 100 - Math.min(40, Math.abs(e.open.length - q.length) * 3)
    elif e.syn.startsWith(q):
        s = 95
    elif syn.startsWith(ql):
        s = 85
    if name == ql:
        s = Math.max(s, 98)
    elif name.startsWith(ql):
        s = Math.max(s, 80)
    def all_t(t):
        return e.hay.indexOf(t) >= 0
    if not s and tokens.every(all_t):
        s = 40 + (20 if name.indexOf(tokens[0]) == 0 else 0) - (5 if e.src == "Poolside" or e.src == "Unique" else 0)
    return s
def recent():
    try:
        a = JSON.parse(localStorage.getItem(RECENT) or "[]")
        return a if Array.isArray(a) else []
    except Exception as e:
        return []
def remember(syn):
    try:
        def keep_x(x):
            return x != syn
        localStorage.setItem(RECENT, JSON.stringify([syn].concat(recent().filter(keep_x)).slice(0, 12)))
    except Exception as e:
        pass
# what goes around the placeholder word: { pre, inner, post }; inner is null when the entry has no placeholder
def parts(e, chosen):
    if e.dyn:
        return {"pre": e.dyn(), "inner": None, "post": ""}
    if e.src == "Notebook":
        return {"pre": e.full, "inner": None, "post": ""}
    if e.ph and e.src == "Snippets" and e.syn.indexOf(e.ph) >= 0:
        const q = e.syn.indexOf(e.ph)
        return {"pre": e.syn.slice(0, q), "inner": chosen or e.ph, "post": e.syn.slice(q + e.ph.length)}
    if e.src == "Snippets":
        return {"pre": e.syn, "inner": None, "post": ""}
    if e.ph and e.syn.indexOf(e.ph) >= 0:
        const q = e.syn.indexOf(e.ph)
        return {"pre": e.syn.slice(0, q), "inner": chosen or e.ph, "post": e.syn.slice(q + e.ph.length)}
    if e.open != None and e.close != None:
        return {"pre": e.open, "inner": chosen or "Text", "post": e.close}
    i = e.syn.indexOf("Text") if e.syn.indexOf("Text") >= 0 else e.syn.indexOf("text")
    return {"pre": e.syn.slice(0, i), "inner": chosen or e.syn.substr(i, 4), "post": e.syn.slice(i + 4)} if i >= 0 else {"pre": e.syn, "inner": None, "post": ""}
def insert(e, target):
    ta = target if target and target.isConnected else document.getElementById("body")
    if not ta:
        return False
    start = ta.selectionStart
    end = ta.selectionEnd
    p = parts(e, ta.value.slice(start, end))
    text = p.pre + (p.inner or "") + p.post
    ta.focus()
    ta.setSelectionRange(start, end)
    ok = False
    try:
        ok = document.execCommand("insertText", False, text)
    except Exception as x:
        ok = False
    if not ok:
        ta.setRangeText(text, start, end, "end")
        ta.dispatchEvent(Event("input", {"bubbles": True}))
    a = start + p.pre.length
    if p.inner:
        ta.setSelectionRange(a, a + p.inner.length)
    else:
        ta.setSelectionRange(start + text.length, start + text.length)
    return True
def sampleOf(e):
    return e.sample if e.sample != None else (e.open + "Sample" + e.close if e.open != None and e.close != None else e.syn.replace(regex(r"Text|text", ""), "Sample"))
async def preview(box, e):
    try:
        if not window.HNKeydown:
            raise Error("no engine")
        out = await window.HNKeydown.render(sampleOf(e))
        if not box.isConnected:
            return
        box.textContent = ""
        box.append(out)
        try:
            window.HNKeydown.fix(out)
        except Exception as x:
            # colors stay
            pass
    except Exception as x:
        box.textContent = sampleOf(e)
def noteEntries():
    return []
async def openRecall():
    if open:
        open.input.focus()
        open.input.select()
        return
    active = document.activeElement
    target = active if active and active.matches and active.matches("textarea") else document.getElementById("body")
    if not target:
        if window.HNToast:
            window.HNToast("Open a note in Source or Visual mode first!")
        return
    input = el("input", {"type": "text", "placeholder": "Search a style or its syntax: #R#, ++, @neon, wavy, jelly...", "aria-label": "Search Keydown styles", "spellcheck": "false", "autocomplete": "off"})
    list = el("div", {"class": "rcl-list"}, el("div", {"class": "rcl-empty", "text": "Loading styles..."}))
    tabs = el("div", {"class": "rcl-tabs"})
    def onclick_2():
        close()
        try:
            window.HNOpenLib()
        except Exception as x:
            # Lib is not loaded
            pass
    box = el("div", {"class": "rcl-box", "role": "dialog", "aria-label": "Recall Keydown"}, el("div", {"class": "rcl-top"}, input, el("button", {"type": "button", "class": "rcl-lib", "title": "Ask Lib, the helper bear", "aria-label": "Ask Lib", "onclick": onclick_2}, "Lib") if window.HNOpenLib else None, el("span", {"class": "rcl-esc", "text": "Esc"})), tabs, list, el("div", {"class": "rcl-foot", "text": "Enter adds it to your note, ↑ ↓ to move, Esc to close"}))
    bg = el("div", {"class": "rcl modal-bg"}, box)
    document.body.append(bg)
    group = "All"
    shown = PAGE
    sel = 0
    results = []
    def close():
        bg.remove()
        document.removeEventListener("keydown", onKey, True)
        open = None
        if target and target.isConnected:
            target.focus()
    open = {"input": input}
    def pick(e, copyOnly):
        remember(e.syn)
        if copyOnly:
            def then_2():
                return 0 if window.PH and window.PH.toast else 0
            def on_error():
                pass
            navigator.clipboard.writeText(e.dyn() if e.dyn else e.full or e.syn).then(then_2).catch(on_error)
            b = bg.querySelector(".rcl-item.sel .rcl-copy")
            if b:
                b.textContent = "Copied!"
            return
        close()
        insert(e, target)
    def draw():
        all = (index or []).concat(noteEntries())
        q = input.value.trim()
        ql = lower(q)
        tokens = ql.split(regex(r"\s+", "")).filter(Boolean)
        def inGroup(e):
            return group == "All" or (CATS[group].test(e.cat or "") if CATS[group] else e.src == group)
        if not q:
            rec = recent()
            def map_s(s):
                def find_e(e):
                    return e.syn == s
                return all.find(find_e)
            byRec = rec.map(map_s).filter(Boolean).filter(inGroup)
            def keep_e(e):
                return e.src == "Core syntax" and inGroup(e) and not byRec.includes(e)
            core = all.filter(keep_e)
            results = byRec.concat(core) if group == "All" or group == "Core syntax" else all.filter(inGroup).slice(0, 400)
        else:
            def map_e(e):
                return [e, score(e, q, ql, tokens)]
            def keep_x_2(x):
                return x[1] > 0
            def compare_a(a, b):
                return b[1] - a[1]
            def map_x(x):
                return x[0]
            results = all.filter(inGroup).map(map_e).filter(keep_x_2).sort(compare_a).map(map_x)
        if sel >= results.length:
            sel = 0
        list.textContent = ""
        if not results.length:
            list.append(el("div", {"class": "rcl-empty", "text": "Nothing matches that. Try a color or a style name!" if q else "Nothing here yet!"}))
            return
        if not q:
            list.append(el("div", {"class": "rcl-head", "text": "Recent and core syntax" if group == "All" and recent().length else "Core syntax"}))
        def each_e(e, i):
            pv = el("div", {"class": "rcl-prev"})
            def onclick_3():
                return pick(e)
            def onclick_4(ev):
                ev.stopPropagation()
                pick(e)
            def onclick_5(ev):
                ev.stopPropagation()
                sel = i
                def on_error_2():
                    pass
                navigator.clipboard.writeText(e.dyn() if e.dyn else e.full or e.syn).catch(on_error_2)
                remember(e.syn)
                ev.currentTarget.textContent = "Copied!"
            row = el("div", {"class": "rcl-item" + (" sel" if i == sel else ""), "onclick": onclick_3}, pv, el("div", {"class": "rcl-info"}, el("div", {"class": "rcl-name", "text": e.name}), el("div", {"class": "rcl-cat", "text": e.cat}), el("code", {"class": "rcl-syn", "text": e.syn})), el("div", {"class": "rcl-acts"}, el("button", {"class": "btn sm primary rcl-add", "type": "button", "text": "Add", "onclick": onclick_4}), el("button", {"class": "btn sm rcl-copy", "type": "button", "text": "Copy", "onclick": onclick_5})))
            list.append(row)
            preview(pv, e)
        results.slice(0, shown).forEach(each_e)
        if results.length > shown:
            def onclick_6():
                shown += PAGE
                draw()
            list.append(el("div", {"class": "rcl-more"}, el("button", {"class": "btn sm", "type": "button", "text": "Show " + Math.min(PAGE, results.length - shown) + " more (" + (results.length - shown) + " left)", "onclick": onclick_6})))
    def drawTabs():
        tabs.textContent = ""
        def each_g(g):
            def onclick_7():
                group = g
                shown = PAGE
                sel = 0
                drawTabs()
                draw()
                input.focus()
            return tabs.append(el("button", {"class": "rcl-tab" + (" on" if g == group else ""), "type": "button", "text": g, "onclick": onclick_7}))
        GROUPS.forEach(each_g)
    def move(d):
        rows = [*list.querySelectorAll(".rcl-item")]
        if not rows.length:
            return
        sel = Math.max(0, Math.min(rows.length - 1, sel + d))
        def each_r(r, i):
            return r.classList.toggle("sel", i == sel)
        rows.forEach(each_r)
        rows[sel].scrollIntoView({"block": "nearest"})
    def onKey(ev):
        if ev.key == "Escape":
            ev.preventDefault()
            ev.stopPropagation()
            close()
        elif ev.key == "ArrowDown":
            ev.preventDefault()
            move(1)
        elif ev.key == "ArrowUp":
            ev.preventDefault()
            move(-1)
        elif ev.key == "Enter" and ev.target == input:
            ev.preventDefault()
            const e = results[sel]
            if e:
                pick(e)
    document.addEventListener("keydown", onKey, True)
    def on_mousedown(ev):
        if ev.target == bg:
            close()
    bg.addEventListener("mousedown", on_mousedown)
    def on_input():
        shown = PAGE
        sel = 0
        draw()
    input.addEventListener("input", on_input)
    drawTabs()
    input.focus()
    try:
        build(await loadData())
    except Exception as e:
        list.textContent = ""
        list.append(el("div", {"class": "rcl-empty", "text": e.message}))
        return
    if open:
        draw()
def on_keydown(e):
    if (e.ctrlKey or e.metaKey) and not e.shiftKey and (lower(e.key) == "j" or e.code == "KeyJ"):
        # Ctrl+J (and Ctrl+Alt+J) open Recall; Ask Lib is a button inside it
        e.preventDefault()
        openRecall()
document.addEventListener("keydown", on_keydown, True)
window.HNRecall = {"open": openRecall}
