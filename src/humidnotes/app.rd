# radix: js strict wrap
# Humidnotes: notebooks, notes and a live Keydown editor. Everything is kept in this browser (localStorage), nothing is sent anywhere.
def $(s, r=document):
    return r.querySelector(s)
KEY = "hn-data"
SHELF = ["#22d3c5", "#ff9b3d", "#7bd957", "#ff6b8b", "#a98bff", "#ffd23d", "#5aa9ff", "#9aa7b4"]
def uid():
    return Date.now().toString(36) + Math.random().toString(36).slice(2, 7)
def esc(s):
    def replace_c(c):
        return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;", "'": "&#39;"}[c]
    return String(s).replace(regex("[&<>\"']", "g"), replace_c)
# ---------- Vadivam icons ----------
NAMES = {"note": "sticky-note", "book": "notebook", "pin": "pin", "trash": "trash", "search": "search", "plus": "plus", "theme": "palette", "down": "download", "up": "upload", "eye": "eye", "edit": "pencil", "visual": "wand", "split": "split", "back": "arrow-left", "more": "ellipsis", "style": "sparkles", "copy": "copy", "print": "printer", "x": "x", "check": "check", "restore": "undo", "menu": "menu", "list": "list", "quote": "quote", "code": "code", "head": "type", "italic": "italic", "vol": "volume-2", "voloff": "volume", "max": "maximize", "min": "minimize", "outline": "list-checks", "bot": "bot", "folder": "folder", "file": "sticky-note", "tag": "tag", "gear": "settings", "hash": "hash", "chev": "arrow-down"}
def ico(n, s=18):
    set = window.PHV_ALL or {}
    inner = set[NAMES[n]] or ""
    return "<svg width=\"" + s + "\" height=\"" + s + "\" viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.6\" stroke-linecap=\"round\" stroke-linejoin=\"round\" aria-hidden=\"true\">" + inner + "</svg>"
def paintIcons(root=document):
    def each_e(e):
        e.innerHTML = ico(e.dataset.i, +e.dataset.s or 18)
    return root.querySelectorAll("[data-i]").forEach(each_e)
# ---------- sounds (made with the Web Audio synthesizer, nothing is downloaded) ----------
actx = None
soundOn = True
try:
    soundOn = localStorage.getItem("hn-sound") != "off"
except Exception as e:
    # on
    pass
def tone(f, d, type, vol, at, slide):
    if not soundOn:
        return
    try:
        actx = actx or new (window.AudioContext or window.webkitAudioContext)()
        if actx.state == "suspended":
            actx.resume()
        t0 = actx.currentTime + (at or 0)
        o = actx.createOscillator()
        g = actx.createGain()
        o.type = type or "sine"
        o.frequency.setValueAtTime(f, t0)
        if slide:
            o.frequency.exponentialRampToValueAtTime(slide, t0 + d)
        g.gain.setValueAtTime(0.0001, t0)
        g.gain.exponentialRampToValueAtTime(vol or 0.05, t0 + 0.012)
        g.gain.exponentialRampToValueAtTime(0.0001, t0 + d)
        o.connect(g)
        g.connect(actx.destination)
        o.start(t0)
        o.stop(t0 + d + 0.03)
    except Exception as e:
        # no audio
        pass
def tap_2():
    return tone(1180, 0.05, "triangle", 0.035)
def pick_2():
    tone(660, 0.07, "sine", 0.05)
    tone(990, 0.09, "sine", 0.04, 0.05)
def fresh_2():
    def each_f(f, i):
        return tone(f, 0.16, "triangle", 0.05, i * 0.06)
    return [523, 659, 784, 1047].forEach(each_f)
def pin_2():
    tone(880, 0.1, "sine", 0.06)
    tone(1320, 0.18, "sine", 0.05, 0.08)
def trash_2():
    return tone(520, 0.22, "sawtooth", 0.035, 0, 140)
def restore_2():
    return tone(300, 0.2, "triangle", 0.05, 0, 760)
def theme_2():
    def each_f_2(f, i):
        return tone(f, 0.14, "sine", 0.05, i * 0.05)
    return [392, 494, 587].forEach(each_f_2)
def done_2():
    tone(784, 0.1, "triangle", 0.05)
    tone(1175, 0.2, "triangle", 0.05, 0.09)
SFX = {"tap": tap_2, "pick": pick_2, "fresh": fresh_2, "pin": pin_2, "trash": trash_2, "restore": restore_2, "theme": theme_2, "done": done_2}
def sfx(n):
    if SFX[n]:
        SFX[n]()
# ---------- Keydown syntax colors for the writing box ----------
HLC = {"R": "#f25555", "O": "#ff9b3d", "GL": "#e3a600", "Y": "#f0d400", "L": "#8ad21a", "G": "#22b573", "TU": "#1fd0b4", "T": "#0e9aa7", "C": "#17c8e8", "B": "#3b82f6", "PR": "#a35cf2", "PK": "#ec5fa5", "SL": "#8497ad"}
TOKEN = regex(r"(\{import [^}\n]*\})|(\\.)|(`[^`\n]+`)|(%[a-z]+\.[A-Za-z0-9]+\()([^)\n]*)(\))|(#[A-Z]{1,2}\.[a-z]+\()([^)\n]*)(\))|(#[A-Z]{1,2}#)([^#\n]*)(#[#_~=\]\-]?)|(\*\*[^*\n]+\*\*)|((?:^|[^*])\*[^*\n]+\*(?!\*))|(&amp;&amp;[^&\n]+&amp;&amp;)", "g")
def inline(t):
    def replace_all(all, imp, esc1, code, chipO, chipT, chipC, penO, penT, penC, tagO, tagT, tagC, bold, ital, spark):
        if imp:
            return "<span class=\"s-mod\">" + imp + "</span>"
        if esc1:
            return "<span class=\"s-x\">" + esc1 + "</span>"
        if code:
            return "<span class=\"s-c\">" + code + "</span>"
        if chipO:
            return "<span class=\"s-chip\">" + chipO + "</span><span class=\"s-in\">" + chipT + "</span><span class=\"s-chip\">" + chipC + "</span>"
        if penO:
            return "<span class=\"s-pen\">" + penO + "</span><span class=\"s-in\">" + penT + "</span><span class=\"s-pen\">" + penC + "</span>"
        if tagO:
            col = HLC[tagO.slice(1, -1)] or "var(--hi)"
            return "<span class=\"s-tag\" style=\"--k:" + col + "\">" + tagO + "</span><span class=\"s-in\">" + tagT + "</span><span class=\"s-tag\" style=\"--k:" + col + "\">" + tagC + "</span>"
        if bold:
            return "<span class=\"s-bold\">" + bold + "</span>"
        if ital:
            i = ital.indexOf("*")
            return ital.slice(0, i) + "<span class=\"s-it\">" + ital.slice(i) + "</span>"
        if spark:
            return "<span class=\"s-spark\">" + spark + "</span>"
        return all
    return t.replace(TOKEN, replace_all)
def hlText(src):
    const e = src.replace(regex(r"&", "g"), "&amp;").replace(regex(r"<", "g"), "&lt;").replace(regex(r">", "g"), "&gt;")
    def map_line(line):
        let m
        if (m := regex(r"^(#{1,6}=?)( .*)$", "").exec(line)):
            return "<span class=\"s-h\">" + m[1] + m[2] + "</span>"
        if (m := regex(r"^(-# )(.*)$", "").exec(line)):
            return "<span class=\"s-sub\">" + m[1] + inline(m[2]) + "</span>"
        if (m := regex(r"^(&gt; ?)(.*)$", "").exec(line)):
            return "<span class=\"s-q\">" + m[1] + "</span>" + inline(m[2])
        if (m := regex(r"^(\s*[*+-] )(.*)$", "").exec(line)):
            return "<span class=\"s-b\">" + m[1] + "</span>" + inline(m[2])
        return inline(line)
    return e.split("\n").map(map_line).join("\n")
def paintHl():
    t = $("#body")
    h = $("#hl")
    if not t or not h:
        return
    h.innerHTML = hlText(t.value) + "\n"
    h.scrollTop = t.scrollTop
# ---------- storage ----------
WELCOME = "# Welcome to Humidnotes!\n\nEvery note here is written in **Keydown**, so a few typed tags turn into formatting. The left side shows how this note is written!\n\n## Try these\n\n* **bold**, *italic* and `code`\n* #C#a cyan highlight## and #Y#a yellow gel underline#_\n* #R.lacquer(a glossy lacquer lens) and #O.papercut(cut paper)\n* chips: %prism.12(Ocean) %jelly.AQ(Aqua) %milk.G(Emerald) %game.amber(Gold) %sea.pink(Blossom)\n\n> The **Style** button above the page inserts highlights and chips for you!\n\n-# Notes save by themselves in this browser. Use Backup on the shelf to keep a copy!\n"
DEF = {"view": "all", "tag": "", "q": "", "sel": "", "mode": "split", "sort": "updated", "left": True, "right": True, "lt": "files", "rt": "outline", "tabs": [], "fold": {}}
def fresh():
    nb = {"id": uid(), "name": "My notes", "color": SHELF[0]}
    now = Date.now()
    return {"v": 2, "notebooks": [nb], "notes": [{"id": uid(), "title": "Welcome to Humidnotes", "body": WELCOME, "nb": nb.id, "tags": ["welcome"], "pinned": True, "created": now, "updated": now, "trashed": 0}], "ui": Object.assign({}, DEF)}
def load():
    try:
        t = localStorage.getItem(KEY)
        if t:
            d = JSON.parse(t)
            if d and Array.isArray(d.notes) and Array.isArray(d.notebooks):
                d.ui = Object.assign({}, DEF, d.ui)
                def each_b(b):
                    if not regex(r"^#[0-9a-f]{6}$", "i").test(b.color):
                        b.color = SHELF[0]
                d.notebooks.forEach(each_b)
                return d
    except Exception as e:
        # start fresh
        pass
    return fresh()
S = load()
saveT = 0
def save():
    clearTimeout(saveT)
    saveT = setTimeout(flush, 250)
def flush():
    try:
        localStorage.setItem(KEY, JSON.stringify(S))
        sv = $("#saved")
        if sv:
            sv.textContent = "Saved"
            sv.classList.remove("pulse")
            void sv.offsetWidth
            sv.classList.add("pulse")
    except Exception as e:
        toast("This browser is full or blocks storage. Make a backup!")
# ---------- helpers ----------
def note(id):
    def find_n(n):
        return n.id == id
    return S.notes.find(find_n)
def nbOf(id):
    def find_b(b):
        return b.id == id
    return S.notebooks.find(find_b)
def titleOf(n):
    def map_l(l):
        return l.replace(regex(r"^[#>*\-\s]+", ""), "").trim()
    return n.title.trim() or (n.body.split("\n").map(map_l).find(Boolean) or "Untitled").slice(0, 60)
def plain(b):
    return b.replace(regex(r"%[a-z]+\.[A-Za-z0-9]+\(([^)]*)\)", "g"), "$1").replace(regex(r"#[A-Z]{1,2}\.[a-z]+\(([^)]*)\)", "g"), "$1").replace(regex(r"#[A-Z]{1,2}#([^#]*)#[#_~=\]\-]?", "g"), "$1").replace(regex(r"^[#>*\-\s]+", "gm"), "").replace(regex(r"[*`_]", "g"), "").replace(regex(r"\s+", "g"), " ").trim()
def ago(t):
    s = (Date.now() - t) / 1000
    if s < 60:
        return "just now"
    if s < 3600:
        return Math.floor(s / 60) + " min ago"
    if s < 86400:
        return Math.floor(s / 3600) + " h ago"
    d = Date(t)
    return d.toLocaleDateString(undefined, {"month": "short", "day": "numeric", "year": undefined if d.getFullYear() == Date().getFullYear() else "numeric"})
def toast(m):
    t = document.createElement("div")
    t.className = "toast"
    t.textContent = m
    document.body.append(t)
    def later_2():
        return t.remove()
    setTimeout(later_2, 2600)
def visible():
    q = S.ui.q.trim().toLowerCase()
    v = S.ui.view
    def keep_n(n):
        return n.trashed if v == "trash" else not n.trashed
    let r = S.notes.filter(keep_n)
    if v == "pinned":
        def keep_n_2(n):
            return n.pinned
        r = r.filter(keep_n_2)
    elif v.startsWith("nb:"):
        def keep_n_3(n):
            return n.nb == v.slice(3)
        r = r.filter(keep_n_3)
    if S.ui.tag:
        def keep_n_4(n):
            return n.tags.includes(S.ui.tag)
        r = r.filter(keep_n_4)
    if q:
        def keep_n_5(n):
            return (n.title + "\n" + n.body + "\n" + n.tags.join(" ")).toLowerCase().includes(q)
        r = r.filter(keep_n_5)
    k = S.ui.sort
    def compare_a(a, b):
        return b.pinned - a.pinned or (titleOf(a).localeCompare(titleOf(b)) if k == "title" else (b.created - a.created if k == "created" else b.updated - a.updated))
    r.sort(compare_a)
    return r
def allTags():
    m = {}
    def keep_n_6(n):
        return not n.trashed
    def each_n(n):
        def each_t(t):
            m[t] = (m[t] or 0) + 1
        return n.tags.forEach(each_t)
    S.notes.filter(keep_n_6).forEach(each_n)
    def compare_a_2(a, b):
        return m[b] - m[a]
    return Object.keys(m).sort(compare_a_2)
def dayLabel(n):
    if n.pinned:
        return "Pinned"
    d = Date(n.updated)
    t = Date()
    t.setHours(0, 0, 0, 0)
    days = Math.floor((t - Date(d.getFullYear(), d.getMonth(), d.getDate())) / 864e5)
    return "Today" if days <= 0 else ("Yesterday" if days == 1 else ("This week" if days < 7 else ("This month" if days < 31 else "Earlier")))
# ---------- popups ----------
layer = $("#layer")
def closeAll():
    layer.innerHTML = ""
def pop(anchor, html, onClick, w):
    closeAll()
    el = document.createElement("div")
    el.className = "pop"
    el.innerHTML = html
    if w:
        el.style.width = w + "px"
    layer.append(el)
    const r = anchor.getBoundingClientRect()
    pw = el.offsetWidth
    ph = el.offsetHeight
    el.style.left = Math.max(8, Math.min(innerWidth - pw - 8, r.left)) + "px"
    el.style.top = (Math.max(8, r.top - ph - 6) if r.bottom + 6 + ph > innerHeight else r.bottom + 6) + "px"
    def on_click(e):
        b = e.target.closest("[data-a]")
        if b:
            onClick(b.dataset.a, b, el)
    el.addEventListener("click", on_click)
    return el
def on_mousedown(e):
    if layer.firstChild and not e.target.closest(".pop, .shade, [data-keep]"):
        closeAll()
document.addEventListener("mousedown", on_mousedown)
def dialog(html):
    closeAll()
    sh = document.createElement("div")
    sh.className = "shade"
    sh.innerHTML = "<div class=\"dlg\" role=\"dialog\" aria-modal=\"true\">" + html + "</div>"
    layer.append(sh)
    def on_mousedown_2(e):
        if e.target == sh:
            closeAll()
    sh.addEventListener("mousedown", on_mousedown_2)
    return sh
def ask(title, value, ok):
    sh = dialog("<h3>" + esc(title) + "</h3><input type=\"text\" id=\"mi\" value=\"" + esc(value or "") + "\" maxlength=\"80\" aria-label=\"" + esc(title) + "\"><div class=\"acts\"><button class=\"btn\" data-x>Cancel</button><button class=\"btn solid\" data-ok>OK</button></div>")
    i = $("#mi", sh)
    i.focus()
    i.select()
    def go():
        v = i.value.trim()
        if v:
            closeAll()
            ok(v)
    def on_click_2(e):
        if e.target.closest("[data-x]"):
            closeAll()
        if e.target.closest("[data-ok]"):
            go()
    sh.addEventListener("click", on_click_2)
    def on_keydown(e):
        if e.key == "Enter":
            go()
        if e.key == "Escape":
            closeAll()
    i.addEventListener("keydown", on_keydown)
def sure(title, text, label, ok):
    sh = dialog("<h3>" + esc(title) + "</h3><p>" + esc(text) + "</p><div class=\"acts\"><button class=\"btn\" data-x>Cancel</button><button class=\"btn solid\" data-ok>" + esc(label) + "</button></div>")
    def on_click_3(e):
        if e.target.closest("[data-x]"):
            closeAll()
        if e.target.closest("[data-ok]"):
            closeAll()
            ok()
    sh.addEventListener("click", on_click_3)
# ---------- drawing ----------
app = $("#app")
def obs():
    return document.documentElement.dataset.layout != "classic"
def pane(p):
    app.dataset.pane = "nav" if p == "list" and obs() else p
def drawShelf():
    if obs():
        drawTree()
    else:
        drawShelfClassic()
def drawShelfClassic():
    def keep_n_7(n):
        return not n.trashed
    live = S.notes.filter(keep_n_7)
    v = S.ui.view
    tags = allTags()
    def ln(id, icon, name, n):
        return "<button class=\"ln" + (" on" if v == id and not S.ui.tag else "") + "\" data-v=\"" + id + "\"><span class=\"ico\">" + ico(icon) + "</span><span>" + name + "</span><span class=\"ct\">" + n + "</span></button>"
    def keep_n_8(n):
        return n.pinned
    def map_b(b):
        def keep_n_9(n):
            return n.nb == b.id
        return "<button class=\"spine" + (" on" if v == "nb:" + b.id and not S.ui.tag else "") + "\" data-v=\"nb:" + b.id + "\" style=\"--c:" + b.color + "\"><i></i><span>" + esc(b.name) + "</span><b>" + live.filter(keep_n_9).length + "</b></button>"
    def map_t(t):
        return "<button class=\"tg" + (" on" if S.ui.tag == t else "") + "\" data-t=\"" + esc(t) + "\">#" + esc(t) + "</button>"
    def keep_n_10(n):
        return n.trashed
    $("#shelf").innerHTML = ln("all", "note", "All notes", live.length) + ln("pinned", "pin", "Pinned", live.filter(keep_n_8).length) + "<div class=\"cap\"><span>Notebooks</span><button class=\"ib\" data-a=\"newnb\" title=\"New notebook\" aria-label=\"New notebook\">" + ico("plus", 15) + "</button></div>" + S.notebooks.map(map_b).join("") + ("<div class=\"cap\"><span>Tags</span></div><div class=\"tags\">" + tags.map(map_t).join("") + "</div>" if tags.length else "") + "<div class=\"cap\"></div>" + ln("trash", "trash", "Trash", S.notes.filter(keep_n_10).length) + "<div class=\"foot-btns\"><button class=\"btn sm\" data-a=\"backup\"><span class=\"ico\">" + ico("down", 15) + "</span>Backup</button><button class=\"btn sm\" data-a=\"import\"><span class=\"ico\">" + ico("up", 15) + "</span>Import</button></div>"
def viewName():
    v = S.ui.view
    if S.ui.tag:
        return "#" + S.ui.tag
    if v == "all":
        return "All notes"
    if v == "pinned":
        return "Pinned"
    if v == "trash":
        return "Trash"
    b = nbOf(v.slice(3))
    return b.name if b else "Notebook"
def drawList():
    rows = visible()
    v = S.ui.view
    html = ""
    last = ""
    def each_n_2(n):
        if S.ui.sort == "updated":
            d = dayLabel(n)
            if d != last:
                html += "<div class=\"day\">" + d + "</div>"
                last = d
        b = nbOf(n.nb)
        html += "<button class=\"row" + (" on" if S.ui.sel == n.id else "") + "\" data-n=\"" + n.id + "\"><div class=\"t\">" + ("<span class=\"ico\">" + ico("pin", 14) + "</span>" if n.pinned else "") + "<span>" + esc(titleOf(n)) + "</span></div><div class=\"p\">" + esc(plain(n.body).slice(0, 200) or "Empty note") + "</div><div class=\"m\">" + ("<span style=\"--c:" + b.color + "\"><i></i>" + esc(b.name) + "</span>" if b else "") + "<span>" + ago(n.updated) + "</span></div></button>"
    rows.forEach(each_n_2)
    $("#list").innerHTML = "<div class=\"nhead\"><button class=\"ib back\" data-a=\"tonav\" aria-label=\"Notebooks\">" + ico("back") + "</button><h2>" + esc(viewName()) + "</h2><select id=\"sort\" aria-label=\"Sort notes\"><option value=\"updated\">Recent</option><option value=\"created\">Created</option><option value=\"title\">Title</option></select>" + ("<button class=\"ib\" data-a=\"nbmenu\" aria-label=\"Notebook options\">" + ico("more") + "</button>" if v.startsWith("nb:") else "") + ("<button class=\"btn sm warn\" data-a=\"empty\">Empty</button>" if v == "trash" else "") + "</div>" + "<div class=\"rows\">" + (html or "<div class=\"void\"><b>" + ("Nothing found" if S.ui.q else ("Trash is empty" if v == "trash" else "No notes yet")) + "</b>" + ("Try other words." if S.ui.q else ("Deleted notes wait here." if v == "trash" else "Press New note to start writing!")) + "</div>") + "</div>"
    $("#sort").value = S.ui.sort
viewT = 0
viewTok = 0
def scheduleView():
    clearTimeout(viewT)
    viewT = setTimeout(drawRead, 260)
async def drawRead():
    n = note(S.ui.sel)
    box = $("#read")
    if not n or not box:
        return
    tok = (++viewTok)
    try:
        out = await window.HNKeydown.render(n.body)
        if tok == viewTok:
            box.replaceChildren(out)
            def each_t_2(t):
                t.tabIndex = 0
            out.querySelectorAll(".kd-tick").forEach(each_t_2)
            try:
                window.HNKeydown.fix(out)
            except Exception as e:
                # colors stay
                pass
    except Exception as e:
        if tok == viewTok:
            box.innerHTML = "<pre style=\"white-space:pre-wrap\">" + esc(n.body) + "</pre>"
# ---------- visual editing: the formatted note is the editing surface (Keydown's own live editor), and what you do is written back as Keydown text ----------
visT = 0
async def drawVis(focus):
    n = note(S.ui.sel)
    box = $("#vis")
    if not n or not box:
        return
    try:
        K = await window.HNKeydown.engine()
        if not box.isConnected or note(S.ui.sel) != n:
            return
        if n.trashed:
            box.replaceChildren(await window.HNKeydown.render(n.body))
            return
        def on_change(t):
            if note(S.ui.sel) != n or t == n.body:
                return
            n.body = t
            touch(n)
            count()
            clearTimeout(visT)
            def later_3():
                drawList()
                if obs():
                    drawRside()
            visT = setTimeout(later_3, 500)
        K.editor(box, {"value": n.body, "delay": 300, "spellcheck": False, "onChange": on_change})
        def each_t_3(t):
            t.tabIndex = 0
        box.querySelectorAll(".kd-tick").forEach(each_t_3)
        try:
            window.HNKeydown.fix(box)
        except Exception as e:
            # colors stay
            pass
        if focus:
            box.focus()
    except Exception as e:
        box.textContent = n.body
# the toolbar in visual mode works on the selection in the formatted note
def visFormat(k):
    box = $("#vis")
    if not box:
        return
    sl = window.getSelection()
    if not (sl.rangeCount and box.contains(sl.anchorNode)):
        box.focus()
    def ex(c, v):
        return document.execCommand(c, False, v)
    if k == "b":
        ex("bold")
    elif k == "i":
        ex("italic")
    elif k == "h1":
        const cur = (document.queryCommandValue("formatBlock") or "").toLowerCase()
        ex("formatBlock", "div" if cur == "h2" else "h2")
    elif k == "ul":
        ex("insertUnorderedList")
    elif k == "quote":
        const cur = (document.queryCommandValue("formatBlock") or "").toLowerCase()
        ex("formatBlock", "div" if cur == "blockquote" else "blockquote")
    elif k == "code":
        sel = String(window.getSelection() or "")
        if sel:
            ex("insertHTML", "<code>" + esc(sel) + "</code>")
    box.dispatchEvent(Event("input", {"bubbles": True}))
def words(t):
    return t.trim().split(regex(r"\s+", "")).length if t.trim() else 0
def drawPage(focus):
    n = note(S.ui.sel)
    ed = $("#ed")
    if not n:
        ed.innerHTML = (tabsHtml() if obs() else "") + "<div class=\"blank\"><div><img src=\"favicon.svg?v=2\" alt=\"\"><b>Pick a note</b>or press Ctrl+N to write a new one!</div></div>"
        return
    tr = n.trashed
    m = S.ui.mode
    def bt(f, label, inner):
        return "<button data-f=\"" + f + "\" title=\"" + label + "\" aria-label=\"" + label + "\">" + inner + "</button>"
    def map_b_2(b):
        return "<option value=\"" + b.id + "\"" + (" selected" if b.id == n.nb else "") + ">" + esc(b.name) + "</option>"
    def map_t_2(t):
        return "<span class=\"chip\">" + esc(t) + ("" if tr else "<button data-rt=\"" + esc(t) + "\" aria-label=\"Remove tag\">" + ico("x", 12) + "</button>") + "</span>"
    ed.innerHTML = (tabsHtml() if obs() else "") + "<div class=\"phead\"><button class=\"ib back\" data-a=\"tolist\" aria-label=\"Notes\">" + ico("back") + "</button><input class=\"title\" id=\"title\" type=\"text\" placeholder=\"Untitled\" maxlength=\"120\" value=\"" + esc(n.title) + "\" aria-label=\"Title\"" + (" disabled" if tr else "") + ">" + "<div class=\"seg\" role=\"group\" aria-label=\"View\"><button data-m=\"edit\" class=\"" + ("on" if m == "edit" else "") + "\" title=\"Write\" aria-label=\"Write\">" + ico("edit", 16) + "</button><button data-m=\"split\" class=\"" + ("on" if m == "split" else "") + "\" title=\"Write and read\" aria-label=\"Write and read\">" + ico("split", 16) + "</button><button data-m=\"view\" class=\"" + ("on" if m == "view" else "") + "\" title=\"Read\" aria-label=\"Read\">" + ico("eye", 16) + "</button><button data-m=\"visual\" class=\"" + ("on" if m == "visual" else "") + "\" title=\"Visual: edit the formatted note directly\" aria-label=\"Visual editing\">" + ico("visual", 16) + "</button></div>" + "<button class=\"ib\" data-a=\"focus\" title=\"Focus mode\" aria-label=\"Focus mode\">" + ico("min" if document.body.classList.contains("focus") else "max") + "</button>" + ("<button class=\"btn sm solid\" data-a=\"restore\"><span class=\"ico\">" + ico("restore", 15) + "</span>Restore</button><button class=\"btn sm warn\" data-a=\"purge\">Delete forever</button>" if tr else "<button class=\"ib" + (" on" if n.pinned else "") + "\" data-a=\"pin\" title=\"Pin\" aria-label=\"Pin\">" + ico("pin") + "</button><button class=\"ib\" data-a=\"more\" aria-label=\"More\">" + ico("more") + "</button>") + "</div>" + "<div class=\"info\"><select id=\"nbsel\" aria-label=\"Notebook\"" + (" disabled" if tr else "") + ">" + S.notebooks.map(map_b_2).join("") + "</select><div class=\"chips\">" + n.tags.map(map_t_2).join("") + ("" if tr else "<input class=\"addtag\" id=\"tagin\" type=\"text\" placeholder=\"+ tag\" maxlength=\"24\" aria-label=\"Add tag\">") + "</div></div>" + ("" if tr else "<div class=\"bar\" role=\"toolbar\" aria-label=\"Formatting\">" + bt("h1", "Heading", ico("head", 16)) + bt("b", "Bold (Ctrl+B)", "<b>B</b>") + bt("i", "Italic (Ctrl+I)", ico("italic", 16)) + bt("code", "Code", ico("code", 16)) + "<span class=\"gap\"></span>" + bt("ul", "Bullet list", ico("list", 16)) + bt("quote", "Quote", ico("quote", 16)) + ("" if m == "visual" else bt("sub", "Subtext", "-#") + "<span class=\"gap\"></span><button data-f=\"style\" data-keep title=\"Highlights and chips\">" + ico("style", 16) + "Style</button><button data-f=\"outline\" data-keep title=\"Jump to a heading\">" + ico("outline", 16) + "Outline</button>") + "</div>") + "<div class=\"panes\" data-mode=\"" + m + "\"><div class=\"src\"><div class=\"wrap\"><pre id=\"hl\" aria-hidden=\"true\"></pre><textarea id=\"body\" spellcheck=\"false\" placeholder=\"Write in Keydown...\" aria-label=\"Note\"" + (" readonly" if tr else "") + ">" + esc(n.body) + "</textarea></div></div><div class=\"read\">" + ("<div id=\"vis\" class=\"kd-out\" role=\"textbox\" aria-multiline=\"true\" aria-label=\"Note, visual editing\"></div>" if m == "visual" else "<div id=\"read\" class=\"dim\">Loading...</div>") + "</div></div>" + "<div class=\"status\"><span id=\"wc\"></span><span class=\"sp\"></span><span id=\"saved\"></span><span>Edited " + ago(n.updated) + "</span></div>"
    count()
    drawRside()
    if m == "visual":
        drawVis(focus)
    else:
        paintHl()
        drawRead()
        if focus and not tr:
            $("#body").focus()
def count():
    n = note(S.ui.sel)
    w = $("#wc")
    if n and w:
        w.textContent = words(n.body) + " words, " + n.body.length + " characters"
def drawAll():
    applyLayout()
    drawShelf()
    drawList()
    drawPage()
    drawRside()
# ---------- the Obsidian layout: a ribbon, a file tree, tabs, a right sidebar and a status bar ----------
oq = ""
tagOpen = {}
def byTitle(a, b):
    return titleOf(a).localeCompare(titleOf(b), undefined, {"sensitivity": "base"})
def applyLayout():
    app.classList.toggle("noleft", not S.ui.left)
    app.classList.toggle("noright", not S.ui.right)
    def each_b_2(b):
        return b.classList.toggle("on", S.ui.left)
    document.querySelectorAll("[data-r=left]").forEach(each_b_2)
    def each_b_3(b):
        return b.classList.toggle("on", S.ui.right)
    document.querySelectorAll("[data-r=right]").forEach(each_b_3)
    if obs() and app.dataset.pane == "list":
        app.dataset.pane = "nav"
def drawRibbon():
    const r = $("#ribbon")
    if not r:
        return
    def b(k, i, t):
        return "<button class=\"rb\" data-r=\"" + k + "\" title=\"" + t + "\" aria-label=\"" + t + "\">" + ico(i, 19) + "</button>"
    r.innerHTML = b("left", "menu", "Toggle the left sidebar") + b("new", "plus", "New note (Ctrl+N)") + b("find", "search", "Search (Ctrl+O)") + b("tags", "tag", "Tags") + "<span class=\"sp\"></span>" + b("lib", "bot", "Ask Lib (Ctrl+Shift+L)") + "<button class=\"rb\" data-r=\"snd\" id=\"rsnd\" aria-label=\"Sounds\"></button>" + b("theme", "gear", "Appearance") + b("right", "outline", "Toggle the right sidebar")
    paintSnd()
def tabsHtml():
    def keep_id(id, i, a):
        return note(id) and a.indexOf(id) == i
    S.ui.tabs = S.ui.tabs.filter(keep_id)
    if S.ui.sel and note(S.ui.sel) and not S.ui.tabs.includes(S.ui.sel):
        S.ui.tabs.push(S.ui.sel)
    def map_id(id):
        n = note(id)
        return "<div class=\"tab" + (" on" if id == S.ui.sel else "") + "\" role=\"tab\" data-n=\"" + id + "\" title=\"" + esc(titleOf(n)) + "\"><span>" + esc(titleOf(n)) + "</span><button class=\"tx\" data-a=\"closetab\" data-id=\"" + id + "\" aria-label=\"Close tab\">" + ico("x", 13) + "</button></div>"
    return "<div class=\"tabs\" role=\"tablist\">" + S.ui.tabs.map(map_id).join("") + "<button class=\"tplus\" data-a=\"onew\" title=\"New note\" aria-label=\"New note\">" + ico("plus", 15) + "</button></div>"
def openNote(id, newTab):
    cur = S.ui.sel
    tabs = S.ui.tabs
    if not tabs.includes(id):
        i = tabs.indexOf(cur)
        if i >= 0 and not newTab:
            tabs[i] = id
        else:
            tabs.push(id)
    S.ui.sel = id
    save()
    drawTree()
    drawPage()
    pane("ed")
def closeTab(id):
    i = S.ui.tabs.indexOf(id)
    if i < 0:
        return
    S.ui.tabs.splice(i, 1)
    if S.ui.sel == id:
        S.ui.sel = S.ui.tabs[Math.min(i, S.ui.tabs.length - 1)] or ""
    save()
    drawTree()
    drawPage()
def drawTree():
    sh = $("#shelf")
    if not sh:
        return
    def keep_n_11(n):
        return not n.trashed
    lt = S.ui.lt
    live = S.notes.filter(keep_n_11)
    def ot(k, i, l):
        return "<button class=\"ot" + (" on" if lt == k else "") + "\" data-lt=\"" + k + "\" title=\"" + l + "\" aria-label=\"" + l + "\">" + ico(i, 17) + "</button>"
    body = ""
    if lt == "files":
        def fn_n(n):
            return "<button class=\"tn" + (" on" if S.ui.sel == n.id else "") + "\" data-n=\"" + n.id + "\" title=\"" + esc(titleOf(n)) + "\"><span class=\"tt\">" + esc(titleOf(n)) + "</span>" + ("<span class=\"pn\">" + ico("pin", 12) + "</span>" if n.pinned else "") + "</button>"
        row = fn_n
        def fn_id(id, name, list, color, menu):
            closed = not not S.ui.fold[id]
            return "<div class=\"fd" + (" closed" if closed else "") + "\"><div class=\"fh" + (" cur" if S.ui.view == "nb:" + id else "") + "\" data-fd=\"" + id + "\"><i class=\"ch\"></i>" + ("<i class=\"dot\" style=\"background:" + color + "\"></i>" if color else "") + "<span class=\"fn\">" + esc(name) + "</span><span class=\"ct\">" + list.length + "</span>" + ("<button class=\"fm\" data-a=\"nbmenu\" data-id=\"" + id + "\" aria-label=\"Folder options\">" + ico("more", 14) + "</button>" if menu else "") + "</div>" + ("" if closed else "<div class=\"fc\">" + (list.slice().sort(byTitle).map(row).join("") if list.length else "<div class=\"emp\">Empty</div>") + "</div>") + "</div>"
        folder = fn_id
        def keep_n_12(n):
            return n.pinned
        def keep_n_13(n):
            return n.trashed
        pinned = live.filter(keep_n_12)
        trash = S.notes.filter(keep_n_13)
        def map_b_3(b):
            def keep_n_14(n):
                return n.nb == b.id
            return folder(b.id, b.name, live.filter(keep_n_14), b.color, True)
        body = "<div class=\"otool\"><button data-a=\"onew\" title=\"New note\" aria-label=\"New note\">" + ico("plus", 16) + "</button><button data-a=\"otpl\" title=\"New note from a template\" aria-label=\"New note from a template\">" + ico("file", 16) + "</button><button data-a=\"newnb\" title=\"New notebook\" aria-label=\"New notebook\">" + ico("folder", 16) + "</button><button data-a=\"foldall\" title=\"Collapse or expand all\" aria-label=\"Collapse or expand all\">" + ico("list", 16) + "</button></div><div class=\"tree\">" + (folder("_pin", "Pinned", pinned) if pinned.length else "") + S.notebooks.map(map_b_3).join("") + (folder("_trash", "Trash", trash) if trash.length else "") + "</div>"
    elif lt == "search":
        body = "<div class=\"sp\"><input id=\"oq\" type=\"search\" placeholder=\"Search notes\" aria-label=\"Search notes\" value=\"" + esc(oq) + "\" autocomplete=\"off\"></div><div class=\"tree\" id=\"oqr\"></div>"
    else:
        tags = allTags()
        def map_t_3(t):
            def keep_n_15(n):
                return n.tags.includes(t)
            list = live.filter(keep_n_15)
            def map_n(n):
                return "<button class=\"tn" + (" on" if S.ui.sel == n.id else "") + "\" data-n=\"" + n.id + "\"><span class=\"tt\">" + esc(titleOf(n)) + "</span></button>"
            return "<div class=\"fd" + ("" if tagOpen[t] else " closed") + "\"><div class=\"fh\" data-tg2=\"" + esc(t) + "\"><i class=\"ch\"></i><span class=\"fn\">#" + esc(t) + "</span><span class=\"ct\">" + list.length + "</span></div>" + ("<div class=\"fc\">" + list.sort(byTitle).map(map_n).join("") + "</div>" if tagOpen[t] else "") + "</div>"
        body = "<div class=\"tree\">" + (tags.map(map_t_3).join("") if tags.length else "<div class=\"emp pad\">No tags yet. Add one in a note.</div>") + "</div>"
    sh.innerHTML = "<div class=\"otabs\">" + ot("files", "folder", "Files") + ot("search", "search", "Search") + ot("tags", "tag", "Tags") + "</div>" + body + "<div class=\"lfoot\"><span class=\"vn\">" + ico("book", 15) + "Humidnotes</span><button data-a=\"backup\" title=\"Backup\" aria-label=\"Backup\">" + ico("down", 15) + "</button><button data-a=\"import\" title=\"Import\" aria-label=\"Import\">" + ico("up", 15) + "</button></div>"
    if lt == "search":
        drawSearch()
def drawSearch():
    box = $("#oqr")
    if not box:
        return
    q = oq.trim().toLowerCase()
    if not q:
        box.innerHTML = "<div class=\"emp pad\">Type to search every note.</div>"
        return
    def keep_n_16(n):
        return not n.trashed and (n.title + "\n" + n.body + "\n" + n.tags.join(" ")).toLowerCase().includes(q)
    hits = S.notes.filter(keep_n_16).sort(byTitle).slice(0, 80)
    def map_n_2(n):
        p = plain(n.body)
        i = p.toLowerCase().indexOf(q)
        sn = p.slice(0, 80) if i < 0 else ("…" if i > 30 else "") + p.slice(Math.max(0, i - 30), i + 60)
        return "<button class=\"tn hit" + (" on" if S.ui.sel == n.id else "") + "\" data-n=\"" + n.id + "\"><span class=\"tt\">" + esc(titleOf(n)) + "</span><span class=\"sn\">" + esc(sn) + "</span></button>"
    box.innerHTML = hits.map(map_n_2).join("") if hits.length else "<div class=\"emp pad\">Nothing found.</div>"
def drawRside():
    rs = $("#rside")
    if not rs or not obs():
        return
    n = note(S.ui.sel)
    rt = S.ui.rt
    def ot(k, i, l):
        return "<button class=\"ot" + (" on" if rt == k else "") + "\" data-rt2=\"" + k + "\" title=\"" + l + "\" aria-label=\"" + l + "\">" + ico(i, 17) + "</button>"
    body = ""
    if not n:
        body = "<div class=\"emp pad\">No note is open.</div>"
    elif rt == "outline":
        heads = []
        pos = 0
        def each_l(l):
            m = regex(r"^(#{1,6})=? (.+)$", "").exec(l)
            if m:
                heads.push({"lvl": m[1].length, "text": m[2].replace(regex(r"#[A-Z]{1,2}#|[*`]", "g"), "").trim(), "pos": pos})
            pos += l.length + 1
        n.body.split("\n").forEach(each_l)
        def map_h(h):
            return "<button class=\"ol\" data-a=\"ogo\" data-pos=\"" + h.pos + "\" data-len=\"" + h.text.length + "\" style=\"padding-left:" + (10 + (h.lvl - 1) * 14) + "px\">" + esc(h.text) + "</button>"
        body = "<div class=\"rh\">Outline</div>" + (heads.map(map_h).join("") if heads.length else "<div class=\"emp pad\">No headings yet. Start a line with # to add one.</div>")
    else:
        def fn_k(k, v):
            return "<div class=\"kv\"><span>" + k + "</span><b>" + v + "</b></div>"
        b = nbOf(n.nb)
        kv = fn_k
        def map_t_4(t):
            return "<span>#" + esc(t) + "</span>"
        body = "<div class=\"rh\">Note info</div>" + kv("Notebook", esc(b.name) if b else "-") + kv("Words", words(n.body)) + kv("Characters", n.body.length) + kv("Lines", n.body.split("\n").length) + kv("Created", Date(n.created).toLocaleDateString(undefined, {"month": "short", "day": "numeric", "year": "numeric"})) + kv("Edited", ago(n.updated)) + kv("Pinned", "Yes" if n.pinned else "No") + "<div class=\"rh\">Tags</div><div class=\"chips2\">" + (n.tags.map(map_t_4).join("") if n.tags.length else "<span class=\"emp\">None</span>") + "</div>"
    rs.innerHTML = "<div class=\"otabs\">" + ot("outline", "outline", "Outline") + ot("info", "file", "Note info") + "</div><div class=\"rbody\">" + body + "</div>"
def obsClick(t, e):
    if not obs():
        return False
    cl = t.closest("[data-a=closetab]")
    if cl:
        closeTab(cl.dataset.id)
        return True
    const r = t.closest("[data-r]")
    if r:
        const k = r.dataset.r
        if k == "left":
            S.ui.left = not S.ui.left
            save()
            applyLayout()
        elif k == "right":
            S.ui.right = not S.ui.right
            save()
            applyLayout()
            drawRside()
        elif k == "new":
            newNote()
        elif k == "find":
            S.ui.left = True
            S.ui.lt = "search"
            save()
            applyLayout()
            pane("nav")
            drawTree()
            const i = $("#oq")
            if i:
                i.focus()
        elif k == "tags":
            S.ui.left = True
            S.ui.lt = "tags"
            save()
            applyLayout()
            pane("nav")
            drawTree()
        elif k == "lib":
            openLib()
        elif k == "snd":
            snd.click()
        elif k == "theme":
            themePop(r)
        return True
    lt = t.closest("[data-lt]")
    if lt:
        S.ui.lt = lt.dataset.lt
        save()
        drawTree()
        const i = $("#oq")
        if i:
            i.focus()
        return True
    rt = t.closest("[data-rt2]")
    if rt:
        S.ui.rt = rt.dataset.rt2
        save()
        drawRside()
        return True
    a = t.closest("[data-a]")
    if a and not a.closest(".pop"):
        act = a.dataset.a
        if act == "onew":
            newNote()
            return True
        if act == "otpl":
            $("#newbtn").dispatchEvent(CustomEvent("click", {"detail": {"anchor": a}}))
            return True
        if act == "foldall":
            def any_b(b):
                return not S.ui.fold[b.id]
            open = S.notebooks.some(any_b)
            def each_b_4(b):
                S.ui.fold[b.id] = open
            S.notebooks.forEach(each_b_4)
            save()
            drawTree()
            return True
        if act == "nbmenu" and a.dataset.id:
            S.ui.view = "nb:" + a.dataset.id
        if act == "ogo":
            ta = $("#body")
            if ta:
                p = +a.dataset.pos
                len = +a.dataset.len
                ta.focus()
                ta.setSelectionRange(p, p + len + 2)
                lh = parseFloat(getComputedStyle(ta).lineHeight) or 24
                ta.scrollTop = Math.max(0, ta.value.slice(0, p).split("\n").length * lh - 80)
                paintHl()
            else:
                toast("Switch to Write or Split to jump there")
            return True
    fd = not a and t.closest("[data-fd]")
    if fd:
        id = fd.dataset.fd
        S.ui.fold[id] = not S.ui.fold[id]
        if not id.startsWith("_"):
            S.ui.view = "nb:" + id
        save()
        drawTree()
        return True
    tg = t.closest("[data-tg2]")
    if tg:
        const k = tg.dataset.tg2
        tagOpen[k] = not tagOpen[k]
        drawTree()
        return True
    c = t.closest("[data-n]")
    if c:
        openNote(c.dataset.n, e.metaKey or e.ctrlKey)
        return True
    return False
def themePop(anchor):
    L = window.HNTheme
    cur = L.accent()
    lay = L.layout()
    def mark(on):
        return "<span class=\"ico\">" + (ico("check", 16) if on else "<span style=\"width:16px;display:inline-block\"></span>") + "</span>"
    def html():
        def map_a(a):
            return "<button data-a=\"acc\" data-c=\"" + a[0] + "\" style=\"--c:" + a[2] + "\" class=\"" + ("on" if L.accent() == a[0] else "") + "\" title=\"" + a[1] + "\" aria-label=\"" + a[1] + "\"></button>"
        def map_x(x):
            return "<button class=\"mi\" data-a=\"th\" data-k=\"" + x.id + "\">" + mark(document.documentElement.dataset.theme == x.id) + x.n + "</button>"
        return "<div class=\"cap\">Layout</div><button class=\"mi\" data-a=\"lay\" data-k=\"obs\">" + mark(L.layout() == "obs") + "Obsidian</button><button class=\"mi\" data-a=\"lay\" data-k=\"classic\">" + mark(L.layout() == "classic") + "Classic</button>" + "<div class=\"cap\">Accent color</div><div class=\"sw acc\">" + L.accents.map(map_a).join("") + "</div>" + "<div class=\"accrow\"><button class=\"mi\" data-a=\"acc\" data-c=\"theme\">" + mark(L.accent() == "theme") + "Theme color</button><label class=\"mi cust\" title=\"Pick any color\">Custom <input type=\"color\" id=\"accin\" value=\"" + (L.accentColor(L.accent()) or "#8b6cef") + "\"></label></div>" + "<div class=\"cap\">Theme</div>" + L.list.map(map_x).join("")
    def pop_fn_x(x, b, root):
        if x == "th":
            L.set(b.dataset.k)
            closeAll()
            scheduleView()
            sfx("theme")
            return
        if x == "lay":
            L.setLayout(b.dataset.k)
            closeAll()
            drawRibbon()
            drawAll()
            scheduleView()
            sfx("theme")
            return
        if x == "acc":
            L.setAccent(b.dataset.c)
            root.innerHTML = html()
            wire(root)
            scheduleView()
            sfx("pick")
    el = pop(anchor, html(), pop_fn_x, 250)
    def wire(root):
        i = $("#accin", root)
        if i:
            def on_input():
                L.setAccent(i.value)
                scheduleView()
            i.addEventListener("input", on_input)
    wire(el)
# ---------- actions ----------
TEMPLATES = {"blank": "", "daily": "# Daily note\n\n## Plan\n\n* \n\n## Notes\n\n\n## Done\n\n* \n", "meeting": "# Meeting\n\n#C#Date## \n#B#People## \n\n## Agenda\n\n* \n\n## Decisions\n\n* \n\n## Actions\n\n* %game.amber(todo) \n", "todo": "# To-do\n\n* %game.green(now) \n* %game.amber(next) \n* %game.cyan(later) \n", "idea": "# Idea\n\n#Y.lacquer(the spark)\n\n## Why it matters\n\n\n## First step\n\n"}
def newNote(tpl):
    now = Date.now()
    v = S.ui.view
    if not S.notebooks.length:
        S.notebooks.push({"id": uid(), "name": "My notes", "color": SHELF[0]})
    n = {"id": uid(), "title": "", "body": TEMPLATES[tpl or "blank"] or "", "nb": v.slice(3) if v.startsWith("nb:") else S.notebooks[0].id, "tags": [S.ui.tag] if S.ui.tag else [], "pinned": False, "created": now, "updated": now, "trashed": 0}
    S.notes.unshift(n)
    S.ui.sel = n.id
    if v == "trash":
        S.ui.view = "all"
    S.ui.q = ""
    $("#q").value = ""
    save()
    drawAll()
    pane("ed")
    sfx("fresh")
    fr = $(".row.on")
    if fr:
        fr.classList.add("fresh")
    ti = $("#title")
    if ti:
        ti.focus()
def touch(n):
    n.updated = Date.now()
    save()
# ticking a checkbox in the preview rewrites that task line ("- [ ]" and "- [x]") in the note, so it is saved and sticks
def flipTask(tick):
    n = note(S.ui.sel)
    read = $("#read")
    if not n or n.trashed or not read:
        return
    idx = Array.from(read.querySelectorAll(".kd-tick")).indexOf(tick)
    if idx < 0:
        return
    lines = n.body.split("\n")
    k = -1
    fence = False
    hit = -1
    for i in range(lines.length):
        if regex(r"^\s*(```|~~~)", "").test(lines[i]):
            fence = not fence
            continue
        if fence or not regex(r"^\s*[*+\-.~=]\s+\[[ xX]\]\s+\S", "").test(lines[i]):
            continue
        if (++k) == idx:
            hit = i
            break
    if hit < 0:
        return
    on = regex(r"\[[xX]\]", "").test(lines[hit])
    lines[hit] = lines[hit].replace(regex(r"\[[ xX]\]", ""), "[ ]" if on else "[x]")
    n.body = lines.join("\n")
    item = tick.parentElement
    if item:
        item.classList.toggle("done", not on)
        tick.setAttribute("aria-checked", String(not on))
    ta = $("#body")
    if ta:
        ta.value = n.body
    touch(n)
    paintHl()
    count()
def on_click_4(e):
    t = e.target.closest and e.target.closest("#read .kd-tick")
    if t:
        e.preventDefault()
        flipTask(t)
document.addEventListener("click", on_click_4)
# the little widgets ([on], [+3], [?doing]): a click in the preview rewrites that widget in the note, so it is saved and sticks
def on_kdx_wid_change(e):
    el = e.target
    read = $("#read")
    if not el or not read or not read.contains(el):
        return
    n = note(S.ui.sel)
    if not n or n.trashed:
        return
    idx = Array.from(read.querySelectorAll(".kdx-wid")).indexOf(el)
    if idx < 0:
        return
    re = regex(r"\[(?:on|off)\](?!\()|\[\+-?\d+\](?!\()|\[\?(?:[^\[\]\n|]{0,24}|[^\[\]\n]{1,160}\|[^\[\]\n]{0,160})\](?!\()", "gi")
    lines = n.body.split("\n")
    k = -1
    fence = False
    done = False
    cfor let i = 0; i < lines.length and not done; i += 1:
        if regex(r"^\s*(```|~~~)", "").test(lines[i]):
            fence = not fence
            continue
        if fence:
            continue
        def replace_m(m):
            if done:
                return m
            if (++k) == idx:
                done = True
                return e.detail.to
            return m
        lines[i] = lines[i].replace(re, replace_m)
    if not done:
        return
    n.body = lines.join("\n")
    ta = $("#body")
    if ta:
        ta.value = n.body
    touch(n)
    paintHl()
    count()
document.addEventListener("kdx-wid-change", on_kdx_wid_change)
# in visual mode the box is part of the editable note: flip it and let the editor write the change back
def flipVisTick(t):
    item = t.parentElement
    on = not item.classList.contains("done")
    item.classList.toggle("done", on)
    t.setAttribute("aria-checked", String(on))
    box = $("#vis")
    if box:
        box.dispatchEvent(Event("input", {"bubbles": True}))
def on_click_5(e):
    t = e.target.closest and e.target.closest("#vis .kd-tick")
    if t:
        e.preventDefault()
        flipVisTick(t)
document.addEventListener("click", on_click_5)
def on_keydown_2(e):
    if (e.key == " " or e.key == "Enter") and e.target.classList and e.target.classList.contains("kd-tick") and e.target.closest("#read"):
        e.preventDefault()
        flipTask(e.target)
    elif (e.key == " " or e.key == "Enter") and e.target.classList and e.target.classList.contains("kd-tick") and e.target.closest("#vis"):
        e.preventDefault()
        flipVisTick(e.target)
document.addEventListener("keydown", on_keydown_2)
def trashNote(n):
    n.trashed = Date.now()
    n.pinned = False
    def keep_id_2(id):
        return id != n.id
    S.ui.tabs = S.ui.tabs.filter(keep_id_2)
    touch(n)
    const r = visible()
    S.ui.sel = r[0].id if r[0] else ""
    drawAll()
    pane("list")
    toast("Moved to Trash")
    sfx("trash")
def download(name, text, type):
    a = document.createElement("a")
    a.href = URL.createObjectURL(Blob([text], {"type": type or "text/plain"}))
    a.download = name
    document.body.append(a)
    a.click()
    def later_4():
        URL.revokeObjectURL(a.href)
        a.remove()
    setTimeout(later_4, 500)
def fname(n):
    return titleOf(n).replace(regex(r"[^\w\- ]+", "g"), "").trim().replace(regex(r"\s+", "g"), "-") or "note"
def importFiles(files):
    def each_f_3(f):
        rd = FileReader()
        def onload_2():
            text = String(rd.result)
            if regex(r"\.json$", "i").test(f.name):
                try:
                    d = JSON.parse(text)
                    if not d or not Array.isArray(d.notes):
                        raise Error("x")
                    def map_b_4(b):
                        return b.id
                    ids = Set(S.notebooks.map(map_b_4))
                    def each_b_5(b):
                        if not ids.has(b.id):
                            S.notebooks.push({"id": String(b.id), "name": String(b.name or "Notebook"), "color": b.color if regex(r"^#[0-9a-f]{6}$", "i").test(b.color) else SHELF[0]})
                    (d.notebooks or []).forEach(each_b_5)
                    def map_n_3(n):
                        return n.id
                    have = Set(S.notes.map(map_n_3))
                    c = 0
                    def each_n_3(n):
                        if not have.has(n.id):
                            S.notes.push({"id": String(n.id), "title": String(n.title or ""), "body": String(n.body or ""), "nb": String(n.nb or S.notebooks[0].id), "tags": (n.tags or []).map(String), "pinned": not not n.pinned, "created": +n.created or Date.now(), "updated": +n.updated or Date.now(), "trashed": +n.trashed or 0})
                            c += 1
                    d.notes.forEach(each_n_3)
                    save()
                    drawAll()
                    toast("Imported " + c + " notes")
                except Exception as e:
                    toast("That backup could not be read")
            else:
                now = Date.now()
                v = S.ui.view
                n = {"id": uid(), "title": f.name.replace(regex(r"\.[^.]+$", ""), ""), "body": text.replace(regex(r"^---\n[\s\S]*?\n---\n", ""), ""), "nb": v.slice(3) if v.startsWith("nb:") else S.notebooks[0].id, "tags": [], "pinned": False, "created": now, "updated": now, "trashed": 0}
                S.notes.unshift(n)
                S.ui.sel = n.id
                save()
                drawAll()
                toast("Imported " + f.name)
        rd.onload = onload_2
        rd.readAsText(f)
    [*files].forEach(each_f_3)
def pickFiles():
    i = document.createElement("input")
    i.type = "file"
    i.multiple = True
    i.accept = ".kd,.kn,.md,.txt,.json,text/plain"
    def onchange_2():
        return importFiles(i.files)
    i.onchange = onchange_2
    i.click()
# ---------- Keydown insert helpers ----------
HL = [["R", "Red", "#f25555"], ["O", "Orange", "#ff9b3d"], ["GL", "Gold", "#e3a600"], ["Y", "Yellow", "#f0d400"], ["L", "Lime", "#8ad21a"], ["G", "Green", "#22b573"], ["TU", "Turquoise", "#1fd0b4"], ["T", "Teal", "#0e9aa7"], ["C", "Cyan", "#17c8e8"], ["B", "Blue", "#3b82f6"], ["PR", "Purple", "#a35cf2"], ["PK", "Pink", "#ec5fa5"], ["SL", "Slate", "#8497ad"]]
C8 = "red orange amber green cyan blue purple pink"
def fn_c(c):
    return "#" + c + "#"
def fn_c_2(c):
    return "%milk." + c + "("
def fn_c_3(c):
    return "%prism." + c + "("
def from_fn(_, i):
    return String(i + 1)
def fn_c_4(c):
    return "%jelly." + c + "("
def fn_c_5(c):
    return "%game." + c + "("
def fn_c_6(c):
    return "%cling." + c + "("
def fn_c_7(c):
    return "%floor." + c + "("
def fn_c_8(c):
    return "%edge." + c + "("
def fn_c_9(c):
    return "%bingo." + c + "("
def fn_c_10(c):
    return "%sea." + c + "("
FAMS = [["Gel Bubble", fn_c, "HL"], ["Milky Gel", fn_c_2, "R CR CO O GL Y V L M G TU C S B IN PR MG PK W SL"], ["Aero Prism", fn_c_3, Array.from({"length": 20}, from_fn).join(" ")], ["Aero Jelly", fn_c_4, "R CR CO O AM Y V LM M EM T AQ S B IN PU MG P SL IC"], ["Gel Game", fn_c_5, C8], ["Gel Cling", fn_c_6, C8], ["Liquid Pool", fn_c_7, C8], ["Glass Lens", fn_c_8, C8], ["Gel Bingo", fn_c_9, C8 + " gold lime turquoise teal quartz foggy slate void"], ["Sea-Glass", fn_c_10, C8 + " gold lime turquoise teal quartz foggy slate rose"]]
# ---------- the pen tray: pen and highlighter tips in the Keydown styles, a color menu, and a live preview ----------
BINGO = {"R": "red", "O": "orange", "GL": "gold", "Y": "amber", "L": "lime", "G": "green", "TU": "turquoise", "T": "teal", "C": "cyan", "B": "blue", "PR": "purple", "PK": "pink", "SL": "slate"}
# [name, nib shape, mark look, opening text from a color code, closing text]
def fn_c_11(c):
    return "#" + c + "#"
def fn_c_12(c):
    return "#" + c + "#"
def fn_c_13(c):
    return "#" + c + "#"
def fn_c_14(c):
    return "#" + c + "#"
def fn_c_15(c):
    return "#" + c + ".lacquer("
def fn_c_16(c):
    return "#" + c + ".papercut("
def fn_c_17(c):
    return "#" + c + ".marker("
def fn_c_18(c):
    return "#" + c + ".glow("
PENS = [["Highlight", "chisel", "wash", fn_c_11, "##"], ["Underline", "fine", "under", fn_c_12, "#_"], ["Strike", "fine", "strike", fn_c_13, "#~"], ["Box", "felt", "box", fn_c_14, "#="], ["Lacquer", "chisel", "lens", fn_c_15, ")"], ["Papercut", "felt", "cut", fn_c_16, ")"], ["Marker", "chisel", "rough", fn_c_17, ")"], ["Glow", "brush", "glow", fn_c_18, ")"]]
def fn_c_19(c):
    return "#" + c + "#"
def fn_c_20(c):
    return "!!#" + c + "#"
def fn_c_21(c):
    return "++" + c + "+"
def fn_c_22(c):
    return "#@" + c + "@"
def fn_c_23(c):
    return "%bingo." + BINGO[c] + "("
def fn_c_24(c):
    return "#.," + c + ".,"
CHIPPENS = [["Bubble chip", "felt", "bubble", fn_c_19, "#"], ["Rim chip", "brush", "rim", fn_c_20, "#"], ["Aero chip", "chisel", "aero", fn_c_21, "++"], ["Aqua chip", "brush", "aqua", fn_c_22, "@"], ["Bingo chip", "felt", "bingo", fn_c_23, ")"], ["Gel Flow", "brush", "flow", fn_c_24, ".,"]]
def mixHex(a, b, t):
    def p(h):
        def map_i(i):
            return parseInt(h.slice(i, i + 2), 16)
        return [1, 3, 5].map(map_i)
    x = p(a)
    y = p(b)
    def map_v(v, i):
        return ("0" + Math.round(v + (y[i] - v) * t).toString(16)).slice(-2)
    return "#" + x.map(map_v).join("")
penUid = 0
# one pen: a barrel, a grip in the chosen color, the nib, and a short mark that looks like what the pen writes
def penSvg(nib, look, col):
    u = "pn" + (++penUid)
    lt = mixHex(col, "#ffffff", 0.45)
    dk = mixHex(col, "#000000", 0.28)
    nibs = {"chisel": "<path d=\"M21 31h14l-2 16-10-3z\" fill=\"" + col + "\"/><path d=\"M23 33h4l-1 9z\" fill=\"#fff\" opacity=\".35\"/>", "fine": "<path d=\"M23 31h10l-5 19z\" fill=\"" + col + "\"/><path d=\"M25 33h2l-1 8z\" fill=\"#fff\" opacity=\".4\"/>", "felt": "<path d=\"M21 31h14v9a7 7 0 0 1-14 0z\" fill=\"" + col + "\"/><path d=\"M24 33h3v6h-3z\" fill=\"#fff\" opacity=\".35\"/>", "brush": "<path d=\"M21 31h14c0 8-3.5 14-7 19-3.5-5-7-11-7-19z\" fill=\"" + col + "\"/><path d=\"M24 33h3c0 5-1 9-2.5 12-.4-4-.5-8-.5-12z\" fill=\"#fff\" opacity=\".35\"/>"}
    W = 18
    H = 54
    def map_x_2(x):
        return "<circle cx=\"" + x + "\" cy=\"7.5\" r=\"1.5\" fill=\"#fff\" opacity=\".6\"/>"
    marks = {"wash": "<rect x=\"2\" y=\"3\" width=\"52\" height=\"9\" rx=\"1.5\" fill=\"" + col + "\" opacity=\".55\"/>", "under": "<rect x=\"2\" y=\"9\" width=\"52\" height=\"3.6\" rx=\"1.8\" fill=\"" + col + "\"/>", "strike": "<rect x=\"2\" y=\"6.4\" width=\"52\" height=\"3.2\" rx=\"1.6\" fill=\"" + col + "\"/>", "box": "<rect x=\"3\" y=\"2.5\" width=\"50\" height=\"10\" rx=\"2\" fill=\"none\" stroke=\"" + col + "\" stroke-width=\"2.4\"/>", "lens": "<rect x=\"2\" y=\"2\" width=\"52\" height=\"11\" rx=\"5.5\" fill=\"url(#" + u + "a)\"/><rect x=\"5\" y=\"3.4\" width=\"46\" height=\"3.6\" rx=\"1.8\" fill=\"#fff\" opacity=\".6\"/>", "cut": "<path d=\"M2 3h52v2.2l-1.6 1.4 1.6 1.4v1.6l-1.6 1.4 1.6 1.4V13H2v-2l1.6-1.4L2 8.2V6.6l1.6-1.4L2 3.8z\" fill=\"" + col + "\"/>", "rough": "<path d=\"M2 5l6-2 8 1.4 9-1.6 10 1.6 9-1.4 8 1.6v8l-9 1-9-1.4-10 1.4-9-1.2-6 1z\" fill=\"" + col + "\" opacity=\".8\"/>", "glow": "<rect x=\"4\" y=\"4\" width=\"48\" height=\"8\" rx=\"4\" fill=\"" + col + "\" filter=\"url(#" + u + "f)\"/><rect x=\"10\" y=\"6.5\" width=\"36\" height=\"3\" rx=\"1.5\" fill=\"#fff\" opacity=\".75\"/>", "bubble": "<rect x=\"2\" y=\"2\" width=\"52\" height=\"11\" rx=\"5.5\" fill=\"" + col + "\"/><rect x=\"6\" y=\"3.4\" width=\"44\" height=\"3.4\" rx=\"1.7\" fill=\"#fff\" opacity=\".55\"/>", "rim": "<rect x=\"2.8\" y=\"2.8\" width=\"50.4\" height=\"9.4\" rx=\"4.7\" fill=\"" + col + "\" opacity=\".22\"/><rect x=\"2.8\" y=\"2.8\" width=\"50.4\" height=\"9.4\" rx=\"4.7\" fill=\"none\" stroke=\"" + col + "\" stroke-width=\"2\"/><rect x=\"5\" y=\"5\" width=\"46\" height=\"5\" rx=\"2.5\" fill=\"none\" stroke=\"#fff\" stroke-width=\".8\" opacity=\".5\"/>", "aero": "<rect x=\"2\" y=\"2\" width=\"52\" height=\"11\" rx=\"3.5\" fill=\"url(#" + u + "a)\" stroke=\"" + dk + "\" stroke-width=\".9\"/><path d=\"M3 3.2h50a2 2 0 0 1 2 2v1.6c-9 2.6-45 2.6-54 0V5.2a2 2 0 0 1 2-2z\" fill=\"#fff\" opacity=\".5\"/>", "aqua": "<rect x=\"2\" y=\"2\" width=\"52\" height=\"11\" rx=\"5.5\" fill=\"url(#" + u + "r)\"/><ellipse cx=\"17\" cy=\"5.2\" rx=\"11\" ry=\"2.1\" fill=\"#fff\" opacity=\".7\"/>", "bingo": "<rect x=\"2\" y=\"2\" width=\"52\" height=\"11\" rx=\"2\" fill=\"" + col + "\"/><circle cx=\"2\" cy=\"7.5\" r=\"2.6\" fill=\"var(--pop)\"/><circle cx=\"54\" cy=\"7.5\" r=\"2.6\" fill=\"var(--pop)\"/>" + [12, 20, 28, 36, 44].map(map_x_2).join(""), "flow": "<path d=\"M3 8c5-7 8 7 13 0s8 7 13 0 8 7 13 0 8 5 11 1\" fill=\"none\" stroke=\"" + col + "\" stroke-width=\"5\" stroke-linecap=\"round\"/><path d=\"M3 7c5-7 8 7 13 0s8 7 13 0 8 7 13 0 8 5 11 1\" fill=\"none\" stroke=\"#fff\" stroke-width=\"1.3\" stroke-linecap=\"round\" opacity=\".45\"/>"}
    return "<svg viewBox=\"0 0 " + 56 + " " + 68 + "\" width=\"56\" height=\"68\" aria-hidden=\"true\"><defs><linearGradient id=\"" + u + "b\" x1=\"0\" x2=\"1\"><stop offset=\"0\" stop-color=\"#d7dbe3\"/><stop offset=\".55\" stop-color=\"#9aa3b2\"/><stop offset=\"1\" stop-color=\"#6a7283\"/></linearGradient><linearGradient id=\"" + u + "a\" x1=\"0\" y1=\"0\" x2=\"0\" y2=\"1\"><stop offset=\"0\" stop-color=\"" + lt + "\"/><stop offset=\"1\" stop-color=\"" + col + "\"/></linearGradient><radialGradient id=\"" + u + "r\" cx=\".3\" cy=\".25\" r=\".9\"><stop offset=\"0\" stop-color=\"" + lt + "\"/><stop offset=\"1\" stop-color=\"" + col + "\"/></radialGradient><filter id=\"" + u + "f\" x=\"-20%\" y=\"-80%\" width=\"140%\" height=\"260%\"><feGaussianBlur stdDeviation=\"2.2\"/></filter></defs>" + "<g transform=\"translate(6 -2) rotate(-24 28 30) scale(.74)\"><rect x=\"21\" y=\"2\" width=\"14\" height=\"30\" rx=\"3\" fill=\"url(#" + u + "b)\"/><rect x=\"21\" y=\"24\" width=\"14\" height=\"7\" fill=\"" + col + "\"/><rect x=\"21\" y=\"24\" width=\"14\" height=\"2\" fill=\"#000\" opacity=\".16\"/>" + (nibs[nib] or nibs.felt) + "</g>" + "<g transform=\"translate(0 50)\">" + (marks[look] or marks.bubble) + "</g></svg>"
def penPref():
    try:
        o = JSON.parse(localStorage.getItem("hn-pen") or "{}")
        return {"tip": o.tip or "Highlight", "col": o.col or "C"}
    except Exception as e:
        return {"tip": "Highlight", "col": "C"}
def wrap(t, a, b, ph):
    s = t.selectionStart
    const e = t.selectionEnd
    sel = t.value.slice(s, e) or ph or "text"
    t.focus()
    t.setRangeText(a + sel + b, s, e, "end")
    t.setSelectionRange(s + a.length, s + a.length + sel.length)
    t.dispatchEvent(Event("input", {"bubbles": True}))
def linePre(t, p):
    s = t.selectionStart
    ls = t.value.lastIndexOf("\n", s - 1) + 1
    t.focus()
    t.setRangeText(p, ls, ls, "end")
    t.setSelectionRange(s + p.length, s + p.length)
    t.dispatchEvent(Event("input", {"bubbles": True}))
def stylePicker(btn):
    t = $("#body")
    if not t:
        return
    fam = 0
    cm = False
    pref = penPref()
    ptok = 0
    ALL = PENS.concat(CHIPPENS)
    def tipOf():
        def find_p(p):
            return p[0] == pref.tip
        return ALL.find(find_p) or ALL[0]
    def hlOf():
        def find_h(h):
            return h[0] == pref.col
        return HL.find(find_h) or HL[8]
    def tile(p):
        return "<button class=\"tip" + (" on" if p[0] == pref.tip else "") + "\" data-a=\"tip\" data-tip=\"" + p[0] + "\" title=\"" + p[0] + "\">" + penSvg(p[1], p[2], hlOf()[2]) + "<span>" + p[0] + "</span></button>"
    def save2():
        try:
            localStorage.setItem("hn-pen", JSON.stringify(pref))
        except Exception as e:
            # not saved
            pass
    async def preview(root):
        box = root.querySelector(".penprev")
        if not box:
            return
        p = tipOf()
        tok = (++ptok)
        src = p[3](pref.col) + "Sample words" + p[4]
        box.textContent = src
        try:
            out = await window.HNKeydown.render(src)
            if tok == ptok and box.isConnected:
                box.replaceChildren(out)
                try:
                    window.HNKeydown.fix(out)
                except Exception as e:
                    # colors stay
                    pass
        except Exception as e:
            # plain text stays
            pass
    def draw(el):
        def map_h_2(h):
            return h[0]
        f = FAMS[fam]
        codes = HL.map(map_h_2) if f[2] == "HL" else f[2].split(" ")
        h = hlOf()
        def map_x_3(x):
            return "<button data-a=\"col\" data-c=\"" + x[0] + "\" style=\"--c:" + x[2] + "\" class=\"" + ("on" if x[0] == pref.col else "") + "\" title=\"" + x[1] + "\" aria-label=\"" + x[1] + "\"></button>"
        def map_x_4(x, i):
            return "<button data-a=\"fam\" data-i=\"" + i + "\" class=\"" + ("on" if i == fam else "") + "\">" + x[0] + "</button>"
        def map_c(c):
            return "<button data-a=\"chip\" data-c=\"" + c + "\">" + c + "</button>"
        el.innerHTML = "<div class=\"cap\">Highlighters</div><div class=\"tray t4\">" + PENS.map(tile).join("") + "</div>" + "<div class=\"cap\">Chip pens</div><div class=\"tray t3\">" + CHIPPENS.map(tile).join("") + "</div>" + "<div class=\"cap\">Color</div><button class=\"cmenu\" data-a=\"cm\" aria-expanded=\"" + cm + "\"><i style=\"--c:" + h[2] + "\"></i><b>" + h[1] + "</b><em>" + h[0] + "</em><span class=\"chev" + (" up" if cm else "") + "\">" + ico("chev", 14) + "</span></button>" + ("<div class=\"cgrid\">" + HL.map(map_x_3).join("") + "</div>" if cm else "") + "<div class=\"penprev\" aria-label=\"Preview\"></div><div class=\"penrow\"><button class=\"btn solid\" data-a=\"apply\">" + ico("check", 16) + "Apply " + tipOf()[0] + "</button></div><hr>" + "<div class=\"cap\">Modules</div><div class=\"codes\"><button data-a=\"mod\" data-m=\"int\" title=\"Turns on tooltips, expandable text, copy chips, flashcards, slides, folds, tabs, polls and more\">{import int} Interactive</button></div><hr>" + "<div class=\"cap\">More chips</div><div class=\"fam\">" + FAMS.map(map_x_4).join("") + "</div><div class=\"codes\">" + codes.map(map_c).join("") + "</div>"
        preview(el)
    def pop_fn_a(a, b, root):
        if a == "tip":
            pref.tip = b.dataset.tip
            save2()
            draw(root)
        elif a == "cm":
            cm = not cm
            draw(root)
        elif a == "col":
            pref.col = b.dataset.c
            cm = False
            save2()
            draw(root)
        elif a == "apply":
            p = tipOf()
            wrap(t, p[3](pref.col), p[4], "text")
            closeAll()
        elif a == "fam":
            fam = +b.dataset.i
            draw(root)
        elif a == "mod":
            line = "{import " + b.dataset.m + "}"
            if t.value.indexOf(line) != 0:
                t.value = line + "\n" + t.value
                t.dispatchEvent(Event("input", {"bubbles": True}))
            closeAll()
        elif a == "chip":
            f = FAMS[fam]
            wrap(t, f[1](b.dataset.c), "#" if f[2] == "HL" else ")", "text")
            closeAll()
    el = pop(btn, "", pop_fn_a, 400)
    def on_dblclick(e):
        b = e.target.closest("[data-a=tip]")
        if b:
            p = tipOf()
            wrap(t, p[3](pref.col), p[4], "text")
            closeAll()
    el.addEventListener("dblclick", on_dblclick)
    draw(el)
def outline(btn):
    t = $("#body")
    if not t:
        return
    heads = []
    pos = 0
    def each_l_2(l):
        m = regex(r"^(#{1,6})=? (.+)$", "").exec(l)
        if m:
            heads.push({"lvl": m[1].length, "text": m[2], "pos": pos})
        pos += l.length + 1
    t.value.split("\n").forEach(each_l_2)
    def map_h_3(h, i):
        return "<button class=\"mi\" data-a=\"go\" data-i=\"" + i + "\" style=\"padding-left:" + (10 + (h.lvl - 1) * 14) + "px\">" + esc(h.text) + "</button>"
    def pop_fn_x_2(x, b):
        h = heads[+b.dataset.i]
        closeAll()
        t.focus()
        t.setSelectionRange(h.pos, h.pos + h.text.length + h.lvl + 1)
        lh = parseFloat(getComputedStyle(t).lineHeight) or 24
        t.scrollTop = Math.max(0, t.value.slice(0, h.pos).split("\n").length * lh - 80)
        paintHl()
    pop(btn, "<div class=\"cap\">Outline</div>" + (heads.map(map_h_3).join("") if heads.length else "<div class=\"void\" style=\"padding:14px 18px\">Add a # heading to see it here!</div>"), pop_fn_x_2, 260)
# ---------- events ----------
def on_click_6(e):
    t = e.target
    if obsClick(t, e):
        return
    v = t.closest("[data-v]")
    if v:
        S.ui.view = v.dataset.v
        S.ui.tag = ""
        save()
        drawShelf()
        drawList()
        pane("list")
        return
    tg = t.closest("[data-t]")
    if tg:
        S.ui.tag = "" if S.ui.tag == tg.dataset.t else tg.dataset.t
        save()
        drawShelf()
        drawList()
        pane("list")
        return
    c = t.closest("[data-n]")
    if c:
        S.ui.sel = c.dataset.n
        save()
        drawList()
        drawPage()
        pane("ed")
        return
    m = t.closest("[data-m]")
    if m:
        S.ui.mode = m.dataset.m
        save()
        drawPage()
        return
    rt = t.closest("[data-rt]")
    if rt:
        const n = note(S.ui.sel)
        def keep_x(x):
            return x != rt.dataset.rt
        n.tags = n.tags.filter(keep_x)
        touch(n)
        drawAll()
        return
    f = t.closest("[data-f]")
    if f:
        if S.ui.mode == "visual":
            visFormat(f.dataset.f)
            return
        ta = $("#body")
        if not ta:
            return
        k = f.dataset.f
        if k == "style":
            stylePicker(f)
            return
        if k == "outline":
            outline(f)
            return
        if k == "b":
            wrap(ta, "**", "**", "bold")
        elif k == "i":
            wrap(ta, "*", "*", "italic")
        elif k == "code":
            wrap(ta, "`", "`", "code")
        elif k == "h1":
            linePre(ta, "## ")
        elif k == "ul":
            linePre(ta, "* ")
        elif k == "quote":
            linePre(ta, "> ")
        elif k == "sub":
            linePre(ta, "-# ")
        return
    a = t.closest("[data-a]")
    if not a or a.closest(".pop"):
        return
    act = a.dataset.a
    const n = note(S.ui.sel)
    if act == "newnb":
        def ask_fn_name(name):
            const b = {"id": uid(), "name": name, "color": SHELF[S.notebooks.length % SHELF.length]}
            S.notebooks.push(b)
            S.ui.view = "nb:" + b.id
            save()
            drawAll()
        ask("New notebook", "", ask_fn_name)
    elif act == "nbmenu":
        b = nbOf(S.ui.view.slice(3))
        if b:
            def map_c_2(c):
                return "<button data-a=\"col\" data-c=\"" + c + "\" style=\"--c:" + c + "\" class=\"" + ("on" if c == b.color else "") + "\" aria-label=\"Color\"></button>"
            def pop_fn_x_3(x, el):
                closeAll()
                if x == "ren":
                    def ask_fn_v2(v2):
                        b.name = v2
                        save()
                        drawAll()
                    ask("Rename notebook", b.name, ask_fn_v2)
                elif x == "col":
                    b.color = el.dataset.c
                    save()
                    drawAll()
                elif x == "delnb":
                    if S.notebooks.length < 2:
                        return toast("Keep at least one notebook")
                    def sure_fn():
                        def find_y(y):
                            return y.id != b.id
                        to = S.notebooks.find(find_y)
                        def each_q(q):
                            if q.nb == b.id:
                                q.nb = to.id
                        S.notes.forEach(each_q)
                        def keep_y(y):
                            return y.id != b.id
                        S.notebooks = S.notebooks.filter(keep_y)
                        S.ui.view = "all"
                        save()
                        drawAll()
                    sure("Delete \"" + b.name + "\"?", "Its notes move to another notebook.", "Delete", sure_fn)
            pop(a, "<button class=\"mi\" data-a=\"ren\"><span class=\"ico\">" + ico("edit", 16) + "</span>Rename</button><div class=\"cap\">Spine color</div><div class=\"sw\">" + SHELF.map(map_c_2).join("") + "</div><hr><button class=\"mi warn\" data-a=\"delnb\"><span class=\"ico\">" + ico("trash", 16) + "</span>Delete notebook</button>", pop_fn_x_3, 230)
    elif act == "backup":
        download("humidnotes-backup.json", JSON.stringify({"app": "humidnotes", "v": 2, "notebooks": S.notebooks, "notes": S.notes}, None, 1), "application/json")
        toast("Backup saved")
        sfx("done")
    elif act == "import":
        pickFiles()
    elif act == "focus":
        document.body.classList.toggle("focus")
        drawPage()
        sfx("pick")
    elif act == "tonav":
        pane("nav")
    elif act == "tolist":
        pane("nav" if obs() else "list")
    elif act == "empty":
        def sure_fn_2():
            def keep_q(q):
                return not q.trashed
            S.notes = S.notes.filter(keep_q)
            S.ui.sel = ""
            save()
            drawAll()
        sure("Empty the Trash?", "These notes will be gone for good.", "Empty", sure_fn_2)
    elif n and act == "pin":
        n.pinned = not n.pinned
        touch(n)
        drawAll()
        sfx("pin")
    elif n and act == "restore":
        n.trashed = 0
        touch(n)
        S.ui.view = "all"
        drawAll()
        toast("Restored")
        sfx("restore")
    elif n and act == "purge":
        def sure_fn_3():
            def keep_q_2(q):
                return q != n
            S.notes = S.notes.filter(keep_q_2)
            S.ui.sel = ""
            save()
            drawAll()
            pane("list")
        sure("Delete forever?", "This note cannot come back.", "Delete", sure_fn_3)
    elif n and act == "more":
        def pop_fn_x_4(x):
            closeAll()
            if x == "dup":
                c2 = Object.assign({}, n, {"id": uid(), "title": (n.title or titleOf(n)) + " copy", "tags": n.tags.slice(), "created": Date.now(), "updated": Date.now(), "pinned": False})
                S.notes.unshift(c2)
                S.ui.sel = c2.id
                save()
                drawAll()
            elif x == "exp":
                download(fname(n) + ".kd", n.body)
            elif x == "cp":
                try:
                    navigator.clipboard.writeText(n.body)
                    toast("Copied")
                except Exception as er:
                    toast("Copy failed")
            elif x == "prt":
                if S.ui.mode == "edit" or S.ui.mode == "visual":
                    S.ui.mode = "split"
                    drawPage()
                def later_5():
                    return print()
                setTimeout(later_5, 450)
            elif x == "del":
                trashNote(n)
        pop(a, "<button class=\"mi\" data-a=\"dup\"><span class=\"ico\">" + ico("copy", 16) + "</span>Duplicate</button><button class=\"mi\" data-a=\"exp\"><span class=\"ico\">" + ico("down", 16) + "</span>Export as Keydown file</button><button class=\"mi\" data-a=\"cp\"><span class=\"ico\">" + ico("copy", 16) + "</span>Copy Keydown text</button><button class=\"mi\" data-a=\"prt\"><span class=\"ico\">" + ico("print", 16) + "</span>Print</button><hr><button class=\"mi warn\" data-a=\"del\"><span class=\"ico\">" + ico("trash", 16) + "</span>Move to Trash</button>", pop_fn_x_4, 250)
document.addEventListener("click", on_click_6)
def on_click_7(e):
    def map_2([k, l]):
        return "<button class=\"mi\" data-a=\"tpl\" data-k=\"" + k + "\"><span class=\"ico\">" + ico("note", 16) + "</span>" + l + "</button>"
    def pop_fn_x_5(x, b):
        closeAll()
        newNote(b.dataset.k)
    return pop(e.detail and e.detail.anchor or e.currentTarget, "<div class=\"cap\">New note</div>" + Object.entries({"blank": "Blank note", "daily": "Daily note", "meeting": "Meeting notes", "todo": "To-do list", "idea": "Idea"}).map(map_2).join(""), pop_fn_x_5, 220)
$("#newbtn").addEventListener("click", on_click_7)
def on_click_8(e):
    return themePop(e.detail and e.detail.anchor or e.currentTarget)
$("#themebtn").addEventListener("click", on_click_8)
def on_click_9():
    return pane("nav")
$("#menu").addEventListener("click", on_click_9)
def on_input_2(e):
    S.ui.q = e.target.value
    save()
    drawList()
    pane("list")
$("#q").addEventListener("input", on_input_2)
def on_input_3(e):
    t = e.target
    n = note(S.ui.sel)
    if t.id == "oq":
        oq = t.value
        drawSearch()
        return
    if n and t.id == "body":
        n.body = t.value
        paintHl()
        touch(n)
        count()
        scheduleView()
        clearTimeout(inp.t)
        def later_6():
            drawList()
            if obs():
                drawRside()
        inp.t = setTimeout(later_6, 500)
    elif n and t.id == "title":
        n.title = t.value
        touch(n)
        clearTimeout(inp.t)
        def later_7():
            drawList()
            if obs():
                drawTree()
                tt = document.querySelector(".tab.on > span")
                if tt:
                    tt.textContent = titleOf(n)
        inp.t = setTimeout(later_7, 400)
document.addEventListener("input", on_input_3)
inp = {}
def on_scroll(e):
    if e.target and e.target.id == "body":
        h = $("#hl")
        if h:
            h.scrollTop = e.target.scrollTop
            h.scrollLeft = e.target.scrollLeft
document.addEventListener("scroll", on_scroll, True)
def on_change_2(e):
    t = e.target
    n = note(S.ui.sel)
    if t.id == "sort":
        S.ui.sort = t.value
        save()
        drawList()
    elif n and t.id == "nbsel":
        n.nb = t.value
        touch(n)
        drawShelf()
        drawList()
document.addEventListener("change", on_change_2)
def on_keydown_3(e):
    mod = e.metaKey or e.ctrlKey
    n = note(S.ui.sel)
    if e.target.id == "tagin" and (e.key == "Enter" or e.key == ",") and n:
        e.preventDefault()
        v = e.target.value.trim().toLowerCase().replace(regex(r"[^\w\- ]", "g"), "").replace(regex(r"\s+", "g"), "-")
        if v and not n.tags.includes(v):
            n.tags.push(v)
            touch(n)
            drawAll()
            ti = $("#tagin")
            if ti:
                ti.focus()
        else:
            e.target.value = ""
        return
    if e.key == "Escape":
        closeAll()
        return
    if not mod:
        return
    k = e.key.toLowerCase()
    if k == "n":
        e.preventDefault()
        newNote()
    elif k == "k" and not obs():
        e.preventDefault()
        $("#q").focus()
    elif (k == "o" or k == "k") and obs():
        e.preventDefault()
        const r = $("[data-r=find]")
        if r:
            r.click()
    elif k == "/":
        e.preventDefault()
        S.ui.mode = "view" if S.ui.mode == "split" else ("edit" if S.ui.mode == "view" else "split")
        save()
        drawPage(True)
    elif (k == "b" or k == "i") and e.target.id == "body":
        e.preventDefault()
        if k == "b":
            wrap(e.target, "**", "**", "bold")
        else:
            wrap(e.target, "*", "*", "italic")
document.addEventListener("keydown", on_keydown_3)
def on_dragover(e):
    if e.dataTransfer and [*e.dataTransfer.types].includes("Files"):
        e.preventDefault()
addEventListener("dragover", on_dragover)
def on_drop(e):
    if e.dataTransfer and e.dataTransfer.files.length:
        e.preventDefault()
        importFiles(e.dataTransfer.files)
addEventListener("drop", on_drop)
addEventListener("beforeunload", flush)
def on_click_10(e):
    b = e.target.closest("button, .row, .ln, .spine")
    if not b:
        return
    if b.closest(".pop"):
        sfx("pick")
    elif not b.matches("[data-a=pin], [data-a=restore], [data-a=focus], #newbtn"):
        sfx("tap")
document.addEventListener("click", on_click_10)
snd = $("#sndbtn")
def paintSnd():
    snd.innerHTML = ico("vol" if soundOn else "voloff")
    snd.classList.toggle("on", soundOn)
    snd.setAttribute("aria-pressed", String(soundOn))
    rs = $("#rsnd")
    if rs:
        rs.innerHTML = ico("vol" if soundOn else "voloff", 19)
        rs.classList.toggle("on", soundOn)
        rs.title = "Sounds are on" if soundOn else "Sounds are off"
    snd.title = "Sounds are on" if soundOn else "Sounds are off"
def on_click_11():
    soundOn = not soundOn
    try:
        localStorage.setItem("hn-sound", "on" if soundOn else "off")
    except Exception as e:
        # ok
        pass
    paintSnd()
    if soundOn:
        sfx("done")
snd.addEventListener("click", on_click_11)
paintSnd()
# Lib, the helper bear: loaded the first time he is asked for (the button, Ctrl Shift L, or the button inside Recall), then he lives in his own panel
libLoading = None
def openLib():
    ui = window.Flowbin and window.Flowbin.ui
    if ui and ui.libQuick:
        ui.libQuick()
        return
    if libLoading:
        return
    toast("Waking Lib up...")
    def fn_ok(ok, no):
        sc = document.createElement("script")
        sc.src = "/lib/lib.js?v=20261219p"
        sc.onload = ok
        sc.onerror = no
        document.head.append(sc)
    libLoading = Promise(fn_ok)
    def then_2():
        u = window.Flowbin and window.Flowbin.ui
        if u and u.libQuick:
            u.libQuick()
    def on_error():
        libLoading = None
        toast("Lib could not load. Check your connection!")
    libLoading.then(then_2).catch(on_error)
$("#libbtn").innerHTML = ico("bot")
$("#libbtn").addEventListener("click", openLib)
window.HNOpenLib = openLib
window.HNToast = toast
# Ctrl J opens Recall (recall.js, search for every Keydown style); Lib is the ribbon button, the button inside Recall, or Ctrl Shift L
def on_keydown_4(e):
    if (e.metaKey or e.ctrlKey) and e.shiftKey and e.key.toLowerCase() == "l":
        e.preventDefault()
        openLib()
document.addEventListener("keydown", on_keydown_4)
paintIcons()
drawRibbon()
$("#menu").innerHTML = ico("menu")
$("#themebtn").innerHTML = ico("theme")
$("#q").value = S.ui.q
if not S.ui.sel or not note(S.ui.sel):
    r = visible()
    S.ui.sel = r[0].id if r[0] else ""
drawAll()
def state_2():
    return S
window.Humidnotes = {"state": state_2, "newNote": newNote}
