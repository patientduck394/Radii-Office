# radix: js wrap
# Humidnotes copy of Phosphor's Recall Keydown (Ctrl+J): a search box for every Keydown style and its syntax. Type a bit of syntax (#R#, ++, @neon...) or a name (rim chip, wavy,
# jelly) and the matching styles show up drawn as they will look. Enter (or a click) puts the style into the message box, Copy keeps just the syntax.
js("'use strict'")
RECENT = "humidnotes_recall_recent_v1"
# quick things to drop in (the same list Writeout has under Ctrl+J > Snippets)
@arrow
def _cbhrew_1():
    D = lambda: new Date()
    pad = lambda n: String(n).padStart(2, "0")
    out = []
    add = lambda cat, name, syn, extra: out.push(Object.assign({"cat": cat, "name": name, "syn": syn}, extra or {}))
    # dates and times are worked out when you insert them
    dyn = lambda cat, name, fn: add(cat, name, fn(), {"dyn": fn})
    dyn("Dates and time", "Today's date", lambda: D().toLocaleDateString(undefined, {"weekday": "long", "year": "numeric", "month": "long", "day": "numeric"}))
    dyn("Dates and time", "Short date", lambda: D().toLocaleDateString())
    dyn("Dates and time", "Date as 2026-12-31", lambda: (((D().getFullYear() + "-") + pad(D().getMonth() + 1)) + "-") + pad(D().getDate()))
    dyn("Dates and time", "Time now", lambda: D().toLocaleTimeString(undefined, {"hour": "numeric", "minute": "2-digit"}))
    dyn("Dates and time", "Date and time", lambda: D().toLocaleString(undefined, {"dateStyle": "medium", "timeStyle": "short"}))
    dyn("Dates and time", "Weekday", lambda: D().toLocaleDateString(undefined, {"weekday": "long"}))
    dyn("Dates and time", "Month and year", lambda: D().toLocaleDateString(undefined, {"month": "long", "year": "numeric"}))
    dyn("Dates and time", "Tomorrow", lambda: new Date(Date.now() + 864e5).toLocaleDateString(undefined, {"weekday": "long", "month": "short", "day": "numeric"}))
    dyn("Dates and time", "Next week", lambda: new Date(Date.now() + (7 * 864e5)).toLocaleDateString(undefined, {"weekday": "long", "month": "short", "day": "numeric"}))
    # little labels written as chips
    js(r"""[['TODO', 'O'], ['NOTE', 'B'], ['IDEA', 'Y'], ['WARNING', 'R'], ['DONE', 'G'], ['IMPORTANT', 'PR'], ['FIXME', 'R'], ['DRAFT', 'SL'], ['NEW', 'C'], ['BETA', 'PK'], ['FYI', 'T'], ['REVIEW', 'GL'], ['BLOCKED', 'R'], ['IN PROGRESS', 'O'], ['LATER', 'FG']].forEach(([w, c]) => add('Labels', w + ' label', '#' + c + '#' + w + '#'));""")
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
    sym = lambda cat, list: list.split(" ").forEach(lambda s: add(cat, s + " symbol", s))
    sym("Arrows", "→ ← ↑ ↓ ↔ ⇒ ⇐ ⇔ ➜ ↩ ↪ ⟶ ⟵ ↗ ↘")
    sym("Symbols", "✓ ✔ ✗ ✘ ★ ☆ ♥ ♡ • ◦ … — – © ® ™ § ¶ † ‡ № ✦ ✧ ❖ ☀ ☾ ☁ ✿")
    sym("Math", "± × ÷ ≈ ≠ ≤ ≥ ∞ π √ ∑ ∆ µ ° ² ³ ½ ¼ ¾ ‰ ∈ ∩ ∪ ⊂ ∀ ∃ ¬ ∴")
    sym("Money", "€ £ ¥ ¢ ₹ ₩ ₽ ฿ ₿ ¤")
    sym("Emoji", "😀 😂 🙂 😍 😎 🤔 😢 😡 👍 👎 👏 🙌 🎉 ❤️ 💔 ✅ ❌ ⚠️ 💡 🔥 ⭐ 🚀 📌 📎 📝 📅 🔒 🔑 ☕ 🍕 🎵 🌈")
    return out
SNIPPETS = _cbhrew_1()
GROUPS = ["All", "Core syntax", "Styles", "Chips", "Aero chips", "Rim chips", "Gel styles", "Mark chips", "Highlights", "Wobble and jelly", "Dark chips", "Effects", "Style packs", "Poolside", "Unique", "Snippets", "Tags"]
# the category tabs look at the style's category name; the others look at where the entry comes from
CATS = {"Chips": regex("^(?!.*pack)(?!dark gel).*chip", "i"), "Aero chips": regex("aero", "i"), "Rim chips": regex("^rim", "i"), "Gel styles": regex("^gel|\\bgel\\b", "i"), "Mark chips": regex("mark", "i"), "Highlights": regex("highlight|marker|select|underline|strike|^gel box|bracket|accent|halo|spotlight", "i"), "Wobble and jelly": regex("wobble|jelly", "i"), "Dark chips": regex("^dark|^midnight", "i"), "Effects": regex("effect|neon|glow", "i"), "Style packs": regex("pack", "i")}
PAGE = 30
index = None
loadingData = None
open = None
lower = lambda s: String(s).toLowerCase()
@arrow
def _cbhrew_2(tag, props, *kids):
    e = document.createElement(tag)
    for k, v in Object.entries(props or {}):
        if k == "class":
            e.className = v
        elif k == "text":
            e.textContent = v
        elif k.startsWith("on"):
            e.addEventListener(k.slice(2), v)
        elif (v != False) and (v != None):
            e.setAttribute(k, v)
    kids.flat().forEach(lambda c: (c != None) and e.append(c))
    return e
el = _cbhrew_2
def loadData():
    if window.PHRECALL:
        return Promise.resolve(window.PHRECALL)
    if loadingData:
        return loadingData
    @arrow
    def _cbhrew_3(ok, no):
        s = document.createElement("script")
        s.src = "recall-data.js?v=" + (window.HN_RECALL_V or "1")
        s.onload = lambda: ok(window.PHRECALL) if window.PHRECALL else no(new Error("no data"))
        @arrow
        def _cbhrew_4():
            loadingData = None
            no(new Error("Could not load the style list!"))
        s.onerror = _cbhrew_4
        document.head.append(s)
    loadingData = new Promise(_cbhrew_3)
    return loadingData
def build(d):
    if index:
        return index
    out = []
    add = lambda src, name, cat, syn, extra: out.push(Object.assign({"src": src, "name": name, "cat": cat, "syn": syn, "hay": lower((((name + " ") + cat) + " ") + syn)}, extra))
    js(r"""d.st.forEach(([n, c, o, cl]) => add('Styles', n, d.cats[c], o + 'text' + cl, { open: o, close: cl }));""")
    js(r"""d.sy.forEach(([n, syn, sample, ph]) => add('Core syntax', n, 'Core syntax', syn, { sample, ph }));""")
    if not d.sy.some(lambda x: x[1] == "- [ ] text"):
        add("Core syntax", "Checkbox (to do)", "Core syntax", "- [ ] text", {"sample": "- [ ] Buy milk"})
        add("Core syntax", "Checkbox (done)", "Core syntax", "- [x] text", {"sample": "- [x] Buy milk"})
    js(r"""d.ps.forEach(([n, c, syn]) => add('Poolside', n, d.cats[c], syn, {}));""")
    js(r"""d.us.forEach(([n, c, syn]) => add('Unique', n, d.cats[c], syn, {}));""")
    js(r"""d.dc.forEach(([n, c, syn, o, cl, ph, sample]) => add('Tags', n, d.cats[c], syn, { open: o, close: cl, ph, sample }));""")
    SNIPPETS.forEach(lambda c: out.push({"src": "Snippets", "name": c.name, "cat": c.cat, "syn": c.syn, "hay": lower((((c.name + " ") + c.cat) + " snippet ") + c.syn), "sample": (c.syn.slice(0, 80) + "…") if (c.syn.length > 80) else c.syn, "ph": c.ph or None, "dyn": c.dyn or None}))
    index = out
    return out
@arrow
def _cbhrew_5(e, q, ql, tokens):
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
    if (not s) and tokens.every(lambda t: e.hay.indexOf(t) >= 0):
        s = (40 + (20 if (name.indexOf(tokens[0]) == 0) else 0)) - (5 if ((e.src == "Poolside") or (e.src == "Unique")) else 0)
    return s
score = _cbhrew_5
@arrow
def _cbhrew_6():
    try:
        const a = JSON.parse(localStorage.getItem(RECENT) or "[]")
        return a if Array.isArray(a) else []
    except Exception as e:
        return []
recent = _cbhrew_6
@arrow
def _cbhrew_7(syn):
    try:
        localStorage.setItem(RECENT, JSON.stringify([syn].concat(recent().filter(lambda x: x != syn)).slice(0, 12)))
    except Exception as e:
        pass
remember = _cbhrew_7
# what goes around the placeholder word: { pre, inner, post }; inner is null when the entry has no placeholder
def parts(e, chosen):
    if e.dyn:
        return {"pre": e.dyn(), "inner": None, "post": ""}
    if e.src == "Notebook":
        return {"pre": e.full, "inner": None, "post": ""}
    if (e.ph and (e.src == "Snippets")) and (e.syn.indexOf(e.ph) >= 0):
        const q = e.syn.indexOf(e.ph)
        return {"pre": e.syn.slice(0, q), "inner": chosen or e.ph, "post": e.syn.slice(q + e.ph.length)}
    if e.src == "Snippets":
        return {"pre": e.syn, "inner": None, "post": ""}
    if e.ph and (e.syn.indexOf(e.ph) >= 0):
        const q = e.syn.indexOf(e.ph)
        return {"pre": e.syn.slice(0, q), "inner": chosen or e.ph, "post": e.syn.slice(q + e.ph.length)}
    if (e.open != None) and (e.close != None):
        return {"pre": e.open, "inner": chosen or "Text", "post": e.close}
    i = e.syn.indexOf("Text") if (e.syn.indexOf("Text") >= 0) else e.syn.indexOf("text")
    return {"pre": e.syn.slice(0, i), "inner": chosen or e.syn.substr(i, 4), "post": e.syn.slice(i + 4)} if (i >= 0) else {"pre": e.syn, "inner": None, "post": ""}
def insert(e, target):
    ta = target if (target and target.isConnected) else document.getElementById("body")
    if not ta:
        return False
    start = ta.selectionStart
    end = ta.selectionEnd
    p = parts(e, ta.value.slice(start, end))
    text = (p.pre + (p.inner or "")) + p.post
    ta.focus()
    ta.setSelectionRange(start, end)
    ok = False
    try:
        ok = document.execCommand("insertText", False, text)
    except Exception as x:
        ok = False
    if not ok:
        ta.setRangeText(text, start, end, "end")
        ta.dispatchEvent(new Event("input", {"bubbles": True}))
    a = start + p.pre.length
    if p.inner:
        ta.setSelectionRange(a, a + p.inner.length)
    else:
        ta.setSelectionRange(start + text.length, start + text.length)
    return True
sampleOf = lambda e: e.sample if (e.sample != None) else (((e.open + "Sample") + e.close) if ((e.open != None) and (e.close != None)) else e.syn.replace(regex("Text|text", ""), "Sample"))
async def preview(box, e):
    try:
        if not window.HNKeydown:
            raise new Error("no engine")
        const out = await window.HNKeydown.render(sampleOf(e))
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
noteEntries = lambda: []
async def openRecall():
    if open:
        open.input.focus()
        open.input.select()
        return
    active = document.activeElement
    target = active if ((active and active.matches) and active.matches("textarea")) else document.getElementById("body")
    if not target:
        if window.HNToast:
            window.HNToast("Open a note in Source or Visual mode first!")
        return
    input = el("input", {"type": "text", "placeholder": "Search a style or its syntax: #R#, ++, @neon, wavy, jelly...", "aria-label": "Search Keydown styles", "spellcheck": "false", "autocomplete": "off"})
    list = el("div", {"class": "rcl-list"}, el("div", {"class": "rcl-empty", "text": "Loading styles..."}))
    tabs = el("div", {"class": "rcl-tabs"})
    @arrow
    def _cbhrew_8():
        close()
        try:
            window.HNOpenLib()
        except Exception as x:
            # Lib is not loaded
            pass
    box = el("div", {"class": "rcl-box", "role": "dialog", "aria-label": "Recall Keydown"}, el("div", {"class": "rcl-top"}, input, el("button", {"type": "button", "class": "rcl-lib", "title": "Ask Lib, the helper bear", "aria-label": "Ask Lib", "onclick": _cbhrew_8}, "Lib") if window.HNOpenLib else None, el("span", {"class": "rcl-esc", "text": "Esc"})), tabs, list, el("div", {"class": "rcl-foot", "text": "Enter adds it to your note, ↑ ↓ to move, Esc to close"}))
    bg = el("div", {"class": "rcl modal-bg"}, box)
    document.body.append(bg)
    group = "All"
    shown = PAGE
    sel = 0
    results = []
    @arrow
    def _cbhrew_9():
        bg.remove()
        document.removeEventListener("keydown", onKey, True)
        open = None
        if target and target.isConnected:
            target.focus()
    close = _cbhrew_9
    open = {"input": input}
    @arrow
    def _cbhrew_10(e, copyOnly):
        remember(e.syn)
        if copyOnly:
            @arrow
            def _cbhrew_11():
                pass
            navigator.clipboard.writeText(e.dyn() if e.dyn else (e.full or e.syn)).then(lambda: 0 if (window.PH and window.PH.toast) else 0).catch(_cbhrew_11)
            const b = bg.querySelector(".rcl-item.sel .rcl-copy")
            if b:
                b.textContent = "Copied!"
            return
        close()
        insert(e, target)
    pick = _cbhrew_10
    def draw():
        all = (index or []).concat(noteEntries())
        q = input.value.trim()
        ql = lower(q)
        tokens = ql.split(regex("\\s+", "")).filter(Boolean)
        inGroup = lambda e: (group == "All") or (CATS[group].test(e.cat or "") if CATS[group] else (e.src == group))
        if not q:
            const rec = recent()
            const byRec = rec.map(lambda s: all.find(lambda e: e.syn == s)).filter(Boolean).filter(inGroup)
            const core = all.filter(lambda e: ((e.src == "Core syntax") and inGroup(e)) and (not byRec.includes(e)))
            results = byRec.concat(core) if ((group == "All") or (group == "Core syntax")) else all.filter(inGroup).slice(0, 400)
        else:
            results = all.filter(inGroup).map(lambda e: [e, score(e, q, ql, tokens)]).filter(lambda x: x[1] > 0).sort(lambda a, b: b[1] - a[1]).map(lambda x: x[0])
        if sel >= results.length:
            sel = 0
        list.textContent = ""
        if not results.length:
            list.append(el("div", {"class": "rcl-empty", "text": "Nothing matches that. Try a color or a style name!" if q else "Nothing here yet!"}))
            return
        if not q:
            list.append(el("div", {"class": "rcl-head", "text": "Recent and core syntax" if ((group == "All") and recent().length) else "Core syntax"}))
        @arrow
        def _cbhrew_12(e, i):
            pv = el("div", {"class": "rcl-prev"})
            @arrow
            def _cbhrew_13(ev):
                ev.stopPropagation()
                pick(e)
            @arrow
            def _cbhrew_14(ev):
                ev.stopPropagation()
                sel = i
                @arrow
                def _cbhrew_15():
                    pass
                navigator.clipboard.writeText(e.dyn() if e.dyn else (e.full or e.syn)).catch(_cbhrew_15)
                remember(e.syn)
                ev.currentTarget.textContent = "Copied!"
            row = el("div", {"class": "rcl-item" + (" sel" if (i == sel) else ""), "onclick": lambda: pick(e)}, pv, el("div", {"class": "rcl-info"}, el("div", {"class": "rcl-name", "text": e.name}), el("div", {"class": "rcl-cat", "text": e.cat}), el("code", {"class": "rcl-syn", "text": e.syn})), el("div", {"class": "rcl-acts"}, el("button", {"class": "btn sm primary rcl-add", "type": "button", "text": "Add", "onclick": _cbhrew_13}), el("button", {"class": "btn sm rcl-copy", "type": "button", "text": "Copy", "onclick": _cbhrew_14})))
            list.append(row)
            preview(pv, e)
        results.slice(0, shown).forEach(_cbhrew_12)
        if results.length > shown:
            @arrow
            def _cbhrew_16():
                shown += PAGE
                draw()
            list.append(el("div", {"class": "rcl-more"}, el("button", {"class": "btn sm", "type": "button", "text": ((("Show " + Math.min(PAGE, results.length - shown)) + " more (") + (results.length - shown)) + " left)", "onclick": _cbhrew_16})))
    def drawTabs():
        tabs.textContent = ""
        @arrow
        def _cbhrew_18(g):
            @arrow
            def _cbhrew_19():
                group = g
                shown = PAGE
                sel = 0
                drawTabs()
                draw()
                input.focus()
            return tabs.append(el("button", {"class": "rcl-tab" + (" on" if (g == group) else ""), "type": "button", "text": g, "onclick": _cbhrew_19}))
        GROUPS.forEach(_cbhrew_18)
    def move(d):
        rows = [*list.querySelectorAll(".rcl-item")]
        if not rows.length:
            return
        sel = Math.max(0, Math.min(rows.length - 1, sel + d))
        rows.forEach(lambda r, i: r.classList.toggle("sel", i == sel))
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
        elif (ev.key == "Enter") and (ev.target == input):
            ev.preventDefault()
            const e = results[sel]
            if e:
                pick(e)
    document.addEventListener("keydown", onKey, True)
    @arrow
    def _cbhrew_20(ev):
        if ev.target == bg:
            close()
    bg.addEventListener("mousedown", _cbhrew_20)
    @arrow
    def _cbhrew_21():
        shown = PAGE
        sel = 0
        draw()
    input.addEventListener("input", _cbhrew_21)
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
@arrow
def _cbhrew_22(e):
    if ((e.ctrlKey or e.metaKey) and (not e.shiftKey)) and ((lower(e.key) == "j") or (e.code == "KeyJ")):
        # Ctrl+J (and Ctrl+Alt+J) open Recall; Ask Lib is a button inside it
        e.preventDefault()
        openRecall()
document.addEventListener("keydown", _cbhrew_22, True)
window.HNRecall = {"open": openRecall}
