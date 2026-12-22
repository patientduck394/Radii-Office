# radix: js wrap
# Prodly: describe what you want to do, get software that fits, with the reasons. Uncopyright (public domain).
js("'use strict'")
def _cbspmb_1(id):
    return document.getElementById(id)
D = window.PRODLY_DATA
$ = _cbspmb_1
COLORS = [["red", "#ff3b4e"], ["orange", "#ff8a1f"], ["yellow", "#ffd60a"], ["green", "#30d158"], ["cyan", "#22d3ee"], ["blue", "#3b82f6"], ["purple", "#a855f7"], ["magenta", "#e81ce8"], ["fuchsia", "#ff2e93"]]
PLAT = {"web": "In the browser", "win": "Windows", "mac": "Mac", "linux": "Linux", "ios": "iPhone and iPad", "android": "Android"}
PRICE = {"free": "Free", "oss": "Free and open source", "freemium": "Free to start", "paid": "Paid", "unknown": "Check the maker's site"}
API = decodeURIComponent(location.search.split("api=")[1].split("&")[0]) if (regex("^(localhost|127\\.0\\.0\\.1)$", "").test(location.hostname) and regex("[?&]api=", "").test(location.search)) else "https://prodly.radii-office.com"
byId = {}
def _cbspmb_2(p):
    byId[p.id] = p
D.forEach(_cbspmb_2)
LEVEL = {1: "Easy to pick up", 2: "Takes a little learning", 3: "For experienced people"}
def _cbspmb_3(k, d):
    try:
        var v = localStorage.getItem("prodly_" + k)
        return d if (v == None) else JSON.parse(v)
    except Exception as e:
        return d
def _cbspmb_4(k, v):
    try:
        localStorage.setItem("prodly_" + k, JSON.stringify(v))
    except Exception as e:
        # private mode
        pass
store = {"get": _cbspmb_3, "set": _cbspmb_4}
state = {"plat": [], "free": False, "level": 3, "who": "any", "from": "any", "saved": store.get("saved", [])}
# ---- look: cyan is the main color. Other colors show up in badges, topic names and small details.
TOPICS = window.PRODLY_TOPICS
cats = []
def hue(i):
    return COLORS[((i % 9) + 9) % 9][1]
def catColor(c):
    i = TOPICS.indexOf(c)
    return ["#ff8a1f", "#3b82f6", "#ff2e93", "#30d158", "#a855f7", "#ffd60a", "#ff3b4e"][6 if (i < 0) else (i % 7)]
def topics():
    def _cbspmb_5(t):
        def _cbspmb_6(p):
            return p.cat == t
        return D.some(_cbspmb_6)
    cats = TOPICS.filter(_cbspmb_5)
topics()
def _cbspmb_7():
    d = new Date()
    $("date").textContent = d.toLocaleDateString(undefined, {"weekday": "long", "month": "long", "day": "numeric"})
_cbspmb_7()
BL = document.querySelectorAll(".blobs i")
def _cbspmb_8(c, i):
    if BL[i]:
        BL[i].style.background = c
["#22d3ee", "#0891b2", "#67e8f9", "#0ea5e9", "#22d3ee", "#14b8a6", "#0891b2", "#a855f7", "#22d3ee"].forEach(_cbspmb_8)
# the topic strip under the masthead
def nav():
    n = $("sections")
    n.textContent = ""
    def _cbspmb_9(c):
        b = document.createElement("button")
        b.type = "button"
        b.className = "sec"
        b.style.setProperty("--c", catColor(c))
        b.innerHTML = "<i></i>"
        b.appendChild(document.createTextNode(c))
        def _cbspmb_10():
            run("", c)
        b.onclick = _cbspmb_10
        n.appendChild(b)
    cats.forEach(_cbspmb_9)
nav()
# the button fills from the pointer
def _cbspmb_11(e):
    b = e.target.closest and e.target.closest(".liquid-btn")
    if not b:
        return
    r = b.getBoundingClientRect()
    b.style.setProperty("--x", (e.clientX - r.left) + "px")
    b.style.setProperty("--y", (e.clientY - r.top) + "px")
document.addEventListener("pointermove", _cbspmb_11)
# the changing word in the heading
words = ["get done", "build", "write", "organize", "design", "learn", "record", "protect", "automate", "share"]
wi = 0
def _cbspmb_12():
    f = $("flow")
    if (document.activeElement == $("q")) and $("q").value:
        return
    f.classList.add("out")
    def _cbspmb_13():
        wi = (wi + 1) % words.length
        f.textContent = words[wi]
        f.classList.remove("out")
    setTimeout(_cbspmb_13, 420)
setInterval(_cbspmb_12, 2800)
# ---- filters
def chip(label, on, fn):
    b = document.createElement("button")
    b.type = "button"
    b.className = "chip"
    b.textContent = label
    b.setAttribute("aria-pressed", String(not (not on)))
    def _cbspmb_14():
        fn(b)
    b.onclick = _cbspmb_14
    return b
def group(title):
    g = document.createElement("div")
    g.className = "fgroup"
    s = document.createElement("span")
    s.textContent = title
    g.appendChild(s)
    $("filters").appendChild(g)
    return g
js(r"""(function buildFilters() {
    var f = group('From'), fv = [['any', 'Everyone'], ['radii', 'Radii Office'], ['user', 'Community']], fb = [];
    fv.forEach(function (x) { var c = chip(x[1], x[0] === 'any', function () { state.from = x[0]; fb.forEach(function (q, j) { q.setAttribute('aria-pressed', String(fv[j][0] === x[0])); }); }); fb.push(c); f.appendChild(c); });
    var l = group('Skill'); var lv = [[1, 'Beginner friendly'], [2, 'Happy to learn'], [3, 'Anything goes']], lb = [];
    lv.forEach(function (x) { var c = chip(x[1], x[0] === 3, function () { state.level = x[0]; lb.forEach(function (q, j) { q.setAttribute('aria-pressed', String(lv[j][0] === x[0])); }); }); lb.push(c); l.appendChild(c); });
    var w = group('For'); var wv = [['any', 'Anyone'], ['solo', 'Just me'], ['team', 'A team']], wb = [];
    wv.forEach(function (x) { var c = chip(x[1], x[0] === 'any', function () { state.who = x[0]; wb.forEach(function (q, j) { q.setAttribute('aria-pressed', String(wv[j][0] === x[0])); }); }); wb.push(c); w.appendChild(c); });
  })();""")
# ---- the matching: words in your sentence against names, tags, topics and descriptions
STOP = "a an and the to for of in on at my me i we you want need like with that is it be can do how what some something something to get make use using app apps tool tools software program good best easy simple help looking find need want would please that this are or but so just really very also into from your our their".split(" ")
SYN = {"picture": "photo image", "pictures": "photo image", "photo": "image design", "photos": "image", "draw": "drawing illustration", "paint": "painting", "movie": "video", "movies": "video", "film": "video", "youtube": "video", "stream": "streaming", "podcast": "audio", "song": "music", "songs": "music", "beat": "music", "code": "programming", "coding": "programming", "develop": "programming", "developer": "programming", "website": "web hosting", "site": "website", "blog": "writing", "book": "writing", "novel": "writing", "essay": "writing", "paper": "research writing", "school": "students learning", "study": "learning students", "homework": "students", "todo": "tasks", "list": "tasks", "remind": "reminders", "schedule": "calendar scheduling", "meeting": "meetings calls", "meet": "meetings", "call": "calls video", "talk": "chat", "message": "messaging chat", "texting": "messaging", "email": "email", "mail": "email", "password": "passwords security", "safe": "security privacy", "secure": "security", "private": "privacy", "hide": "privacy", "vpn": "vpn network", "backup": "backup sync", "cloud": "cloud storage", "file": "files", "money": "budget finance", "budget": "budget finance", "bill": "invoices", "invoice": "invoices", "company": "business", "startup": "business", "game": "gamedev games", "games": "gamedev", "3d": "3d modeling", "animate": "animation", "animation": "animation", "ai": "ai", "gpt": "ai llm", "chatbot": "ai chat", "local": "offline open-source", "offline": "offline", "free": "free open-source", "cheap": "free", "open": "open-source", "collaborate": "collaboration teams", "together": "collaboration", "team": "teams", "project": "projects", "kanban": "kanban boards", "spreadsheet": "spreadsheet", "excel": "spreadsheet", "data": "data analytics", "chart": "charts analytics", "database": "database", "sql": "sql database", "notes": "notes", "note": "notes", "diary": "journal", "journal": "journal", "learn": "learning", "language": "language learning", "flashcard": "flashcards", "server": "self-host servers", "host": "hosting", "deploy": "deploy hosting", "terminal": "terminal command-line", "browser": "browser", "ads": "adblock", "smart": "smart-home", "home": "smart-home", "automate": "automation", "automation": "automation workflows", "shortcut": "shortcuts", "edit": "editing", "record": "recording", "screen": "screen-capture", "design": "design", "logo": "logo vector", "icon": "icons vector", "poster": "posters templates", "slide": "slides", "presentation": "slides"}
def stem(w):
    def _cbspmb_15(m, s, off, str):
        return "" if ((str.length - m.length) >= 3) else m
    return w.replace(regex("(ing|ers|er|ed|es|s)$", ""), _cbspmb_15)
def tokens(text):
    def _cbspmb_16(w):
        return (STOP.indexOf(w) < 0) and (w.length > 1)
    return (String(text).toLowerCase().match(regex("[a-z0-9+#-]+", "g")) or []).filter(_cbspmb_16)
def expand(ws):
    main = {}
    extra = {}
    def _cbspmb_17(w):
        main[stem(w)] = 1
        def _cbspmb_18(s):
            if s and (not main[stem(s)]):
                extra[stem(s)] = 1
        (SYN[w] or "").split(" ").forEach(_cbspmb_18)
    ws.forEach(_cbspmb_17)
    def _cbspmb_19(k):
        return not main[k]
    return {"main": Object.keys(main), "extra": Object.keys(extra).filter(_cbspmb_19)}
def score(p, ex, catOnly):
    s = 0
    why = []
    name = p.name.toLowerCase()
    cat = p.cat.toLowerCase()
    desc = p.desc.toLowerCase()
    tags = p.tags.map(stem)
    def one(t, wgt, isMain):
        hit = 0
        if (name == t) or (stem(name) == t):
            hit += 6
        elif name.indexOf(t) >= 0:
            hit += 4
        def _cbspmb_20(g):
            return (g.indexOf(t) == 0) or ((t.indexOf(g) == 0) and (g.length > 3))
        if tags.indexOf(t) >= 0:
            hit += 3
            var orig = p.tags[tags.indexOf(t)]
            if why.indexOf(orig) < 0:
                why.push(orig)
        elif (t.length > 3) and tags.some(_cbspmb_20):
            hit += 1.6
        if cat.indexOf(t) >= 0:
            hit += 2.5
        if desc.indexOf(t) >= 0:
            hit += 1.4
        s += hit * wgt
    def _cbspmb_21(t):
        one(t, 1, True)
    ex.main.forEach(_cbspmb_21)
    def _cbspmb_22(t):
        one(t, .55, False)
    ex.extra.forEach(_cbspmb_22)
    if catOnly and (p.cat == catOnly):
        s += 20
    return {"s": s, "why": why}
def passes(p):
    def _cbspmb_23(k):
        return p.plat.indexOf(k) >= 0
    if state.plat.length and (not state.plat.some(_cbspmb_23)):
        return False
    if (state.free and (p.price != "free")) and (p.price != "oss"):
        return False
    if (state.from != "any") and (p.by != state.from):
        return False
    if p.level > state.level:
        return False
    if (state.who == "solo") and (p.who == "team"):
        return False
    if (state.who == "team") and (p.who == "solo"):
        return False
    return True
def recommend(text, cat):
    ex = expand(tokens(text))
    n = ex.main.length
    out = []
    def _cbspmb_24(p):
        if not passes(p):
            return
        r = score(p, ex, cat)
        if n or cat:
            if r.s <= 0:
                return
        elif not ((((state.plat.length or state.free) or (state.level < 3)) or (state.who != "any")) or (state.from != "any")):
            return
        best = (n * 5.5) if n else 20
        ratio = Math.min(1, r.s / best)
        # words about who it is for nudge the order: a team asks for team tools, "just me" for personal ones
        if regex("\\b(team|teams|colleagues|coworkers|company|staff|together|group)\\b", "i").test(text) and (p.who == "solo"):
            r.s *= .6
        if regex("\\b(personal|myself|just me|alone|solo|my own)\\b", "i").test(text) and (p.who == "team"):
            r.s *= .6
        pct = Math.round(38 + (61 * Math.pow(ratio, .75)))
        out.push({"p": p, "pct": pct if (n or cat) else 70, "why": r.why, "s": r.s})
    D.forEach(_cbspmb_24)
    def _cbspmb_25(a, b):
        return ((b.s - a.s) or ((a.p.price == "paid") - (b.p.price == "paid"))) or a.p.name.localeCompare(b.p.name)
    out.sort(_cbspmb_25)
    return out.slice(0, 12)
def reasons(r):
    def _cbspmb_26(t):
        return (t != "free") and (t != "open-source")
    def _cbspmb_27(t):
        return "Good for " + t.replace(regex("-", "g"), " ")
    w = r.why.filter(_cbspmb_26).slice(0, 4).map(_cbspmb_27)
    bits = []
    if state.plat.length:
        def _cbspmb_28(k):
            return r.p.plat.indexOf(k) >= 0
        def _cbspmb_29(k):
            return PLAT[k]
        bits.push("Works on " + state.plat.filter(_cbspmb_28).map(_cbspmb_29).join(", "))
    if state.free and ((r.p.price == "free") or (r.p.price == "oss")):
        bits.push("Free to use")
    if (state.level < 3) or (r.p.level == 1):
        bits.push(LEVEL[r.p.level])
    if r.p.price == "oss":
        bits.push("Open source")
    def _cbspmb_30(x, i, a):
        return a.indexOf(x) == i
    return w.concat(bits).filter(_cbspmb_30).slice(0, 5)
# ---- drawing
def el(tag, cls, text):
    e = document.createElement(tag)
    if cls:
        e.className = cls
    if text != None:
        e.textContent = text
    return e
ICON = {"save": "<svg viewBox=\"0 0 24 24\"><path d=\"M6 4h12v17l-6-4-6 4z\"/></svg>", "out": "<svg viewBox=\"0 0 24 24\"><path d=\"M14 4h6v6M20 4l-9 9M18 14v5H5V6h5\"/></svg>", "cmp": "<svg viewBox=\"0 0 24 24\"><path d=\"M4 7h10M4 17h10M17 4l3 3-3 3M7 14l-3 3 3 3\"/></svg>"}
# badges come straight from what the catalog knows about a product
def badges(p, first):
    b = []
    t = p.tags
    if first:
        b.push([first, "#ffd60a"])
    b.push(["Community", "#ff8a1f"] if (p.by == "user") else ["Radii Office", "#22d3ee"])
    if p.by != "user":
        b.push(["Free", "#30d158"])
    if (p.level == 1) and (p.by != "user"):
        b.push(["Easy", "#3b82f6"])
    if p.level == 3:
        b.push(["Pro", "#ff8a1f"])
    if (p.who == "team") and (p.by != "user"):
        b.push(["Team", "#ff3b4e"])
    if (t.indexOf("collaboration") >= 0) or (t.indexOf("live") >= 0):
        b.push(["Live together", "#ff2e93"])
    if t.indexOf("keydown") >= 0:
        b.push(["Keydown", "#a855f7"])
    if t.indexOf("ai") >= 0:
        b.push(["AI", "#e81ce8"])
    if t.indexOf("games") >= 0:
        b.push(["Play", "#ffd60a"])
    return b.slice(0, 5)
def badgeRow(p, first):
    r = el("div", "badges")
    def _cbspmb_31(x):
        s = el("span", "badge")
        s.style.setProperty("--b", x[1])
        s.appendChild(el("i"))
        s.appendChild(document.createTextNode(x[0]))
        r.appendChild(s)
    badges(p, first).forEach(_cbspmb_31)
    return r
def actions(p):
    a = el("div", "acts")
    go = el("a", "btn go")
    go.href = p.url
    go.target = "_blank" if (p.by == "user") else "_self"
    go.rel = "noopener noreferrer"
    go.innerHTML = (("Visit" if (p.by == "user") else "Open") + " ") + ICON.out
    a.appendChild(go)
    on0 = state.saved.indexOf(p.id) >= 0
    sv = el("button", "btn" + (" on" if on0 else ""))
    sv.type = "button"
    sv.innerHTML = ((ICON.save + "<span>") + ("Saved" if on0 else "Save")) + "</span>"
    def _cbspmb_32():
        toggleSave(p.id)
        on = state.saved.indexOf(p.id) >= 0
        sv.classList.toggle("on", on)
        sv.querySelector("span").textContent = "Saved" if on else "Save"
    sv.onclick = _cbspmb_32
    a.appendChild(sv)
    if p.by == "user":
        var rp = el("button", "btn rep")
        rp.type = "button"
        rp.textContent = "Report"
        rp.title = "Report this product if it is spam or does not belong here"
        def _cbspmb_33():
            report(p, rp)
        rp.onclick = _cbspmb_33
        a.appendChild(rp)
    return a
def ringEl(pct):
    ring = el("div", "ring")
    ring.innerHTML = ("<svg viewBox=\"0 0 54 54\"><circle class=\"bg\" cx=\"27\" cy=\"27\" r=\"24\" /><circle class=\"fg\" cx=\"27\" cy=\"27\" r=\"24\" style=\"--off:" + (150.8 * (1 - (pct / 100))).toFixed(1)) + "\"/></svg>"
    ring.appendChild(el("b", "", pct + "%"))
    ring.title = pct + "% match"
    return ring
def card(r, i, small):
    p = r.p
    lead = i == 0
    c = el("article", "card" + (" lead" if lead else ""))
    c.style.setProperty("--i", i)
    c.style.setProperty("--c", catColor(p.cat))
    head = el("div", "chead")
    t = el("div", "ct")
    t.appendChild(el("div", "cat", p.cat))
    t.appendChild(el("h2" if lead else "h3", "", p.name))
    head.appendChild(t)
    if r.pct:
        head.appendChild(ringEl(r.pct))
    c.appendChild(head)
    c.appendChild(badgeRow(p, ("Best match" if lead else ("Top pick" if (r.pct >= 85) else "")) if r.pct else ""))
    c.appendChild(el("p", "desc", p.desc))
    why = el("div", "why")
    def _cbspmb_34(x):
        why.appendChild(el("span", "", x))
    reasons(r).forEach(_cbspmb_34)
    if why.children.length:
        c.appendChild(why)
    m = el("div", "meta")
    m.appendChild(el("span", "", "Shared by the community. Check the site before you use it." if (p.by == "user") else "Made by Radii Office · runs in your browser"))
    c.appendChild(m)
    c.appendChild(actions(p))
    return c
# the front page: a lead story, a few more picks and one block for every topic
def front():
    box = $("front")
    box.textContent = ""
    d = new Date()
    seed = ((d.getFullYear() * 372) + (d.getMonth() * 31)) + d.getDate()
    def _cbspmb_35(p):
        return (p.by == "radii") and (p.name != "Prodly")
    def _cbspmb_36(k):
        return OFF[((seed * 7919) + (k * 37)) % OFF.length]
    OFF = D.filter(_cbspmb_35)
    pick = _cbspmb_36
    top = el("div", "top-story")
    lp = pick(0)
    lead = el("article", "card lead story")
    lead.style.setProperty("--c", catColor(lp.cat))
    lead.appendChild(el("div", "cat", "Pick of the day · " + lp.cat))
    lead.appendChild(el("h2", "", lp.name))
    lead.appendChild(badgeRow(lp))
    lead.appendChild(el("p", "desc", lp.desc))
    m = el("div", "meta")
    m.appendChild(el("span", "", "Made by Radii Office · runs in your browser"))
    lead.appendChild(m)
    lead.appendChild(actions(lp))
    top.appendChild(lead)
    side = el("div", "side")
    side.appendChild(el("h4", "", "Also worth a look"))
    seen = {}
    seen[lp.id] = 1
    cfor var k = 1, n = 0; (n < 4) and (k < 40); k += 1:
        var q = pick(k)
        if seen[q.id]:
            continue
        seen[q.id] = 1
        n += 1
        var row = el("a", "srow2")
        row.href = q.url
        row.target = "_blank"
        row.rel = "noopener noreferrer"
        row.style.setProperty("--c", catColor(q.cat))
        row.appendChild(el("span", "k", q.cat))
        row.appendChild(el("b", "", q.name))
        row.appendChild(el("small", "", q.desc))
        row.appendChild(badgeRow(q))
        side.appendChild(row)
    top.appendChild(side)
    box.appendChild(top)
    cols = el("div", "cols")
    def _cbspmb_37(c):
        def _cbspmb_38(p):
            return p.cat == c
        def _cbspmb_39(p):
            return p.by == "radii"
        def _cbspmb_40(p):
            return p.by == "user"
        all = D.filter(_cbspmb_38)
        off = all.filter(_cbspmb_39)
        com = all.filter(_cbspmb_40)
        sec = el("section", "col")
        sec.style.setProperty("--c", catColor(c))
        show = []
        s = (seed % off.length) if off.length else 0
        want = 2 if com.length else 3
        cfor var i = 0; (i < want) and (i < off.length); i += 1:
            show.push(off[(s + i) % off.length])
        if com.length:
            show.push(com[0])
        hd = el("button", "colh")
        hd.type = "button"
        hd.appendChild(el("span", "", c))
        hd.appendChild(el("em", "", ((all.length + " pick") + ("" if (all.length == 1) else "s")) + " →"))
        def _cbspmb_41():
            run("", c)
        hd.onclick = _cbspmb_41
        sec.appendChild(hd)
        def _cbspmb_42(p):
            it = el("a", "item")
            it.href = p.url
            if p.by == "user":
                it.target = "_blank"
                it.rel = "noopener noreferrer"
            it.appendChild(el("b", "", p.name))
            it.appendChild(el("small", "", p.desc))
            it.appendChild(badgeRow(p))
            sec.appendChild(it)
        show.forEach(_cbspmb_42)
        cols.appendChild(sec)
    cats.forEach(_cbspmb_37)
    box.appendChild(cols)
    # the community corner
    def _cbspmb_43(p):
        return p.by == "user"
    cm = el("section", "community")
    ch = el("div", "cmhead")
    fresh = D.filter(_cbspmb_43)
    ct = el("div")
    ct.appendChild(el("h3", "", "Fresh from the community"))
    ct.appendChild(el("p", "", "Software that people like you shared. Made something, or found something great?"))
    ch.appendChild(ct)
    sb = el("button", "liquid-btn small submit")
    sb.type = "button"
    sb.appendChild(el("span", "", "Submit a product"))
    sb.onclick = submitForm
    ch.appendChild(sb)
    cm.appendChild(ch)
    cg = el("div", "cmgrid")
    def _cbspmb_44(p, i):
        cg.appendChild(card({"p": p, "pct": 0, "why": []}, i + 1, True))
    fresh.slice(0, 6).forEach(_cbspmb_44)
    if not fresh.length:
        cg.appendChild(el("div", "empty", "Nothing here yet. Be the first to submit a product!"))
    cm.appendChild(cg)
    box.appendChild(cm)
last = {"text": "", "cat": ""}
def run(text, cat):
    last = {"text": text, "cat": cat or ""}
    res = recommend(text, cat)
    box = $("results")
    grid = $("grid")
    grid.textContent = ""
    box.hidden = False
    $("front").hidden = True
    $("rtitle").textContent = (cat if cat else "Software that fits") if res.length else "Nothing fits that yet"
    $("rsub").textContent = ((((res.length + " pick") + ("" if (res.length == 1) else "s")) + ((((" for “" + text.slice(0, 80)) + ("…" if (text.length > 80) else "")) + "”") if text else "")) + ", best match first.") if res.length else "Try other words, or loosen a filter above."
    if not res.length:
        grid.appendChild(el("div", "empty", "No software matched. Try describing the job in a few simple words, like “edit photos” or “manage tasks for a team”."))
    def _cbspmb_45(r, i):
        grid.appendChild(card(r, i))
    res.forEach(_cbspmb_45)
    box.scrollIntoView({"behavior": "auto" if matchMedia("(prefers-reduced-motion: reduce)").matches else "smooth", "block": "start"})
def _cbspmb_46():
    $("results").hidden = True
    $("front").hidden = False
    last = {"text": "", "cat": ""}
    $("q").value = ""
    window.scrollTo({"top": 0, "behavior": "smooth"})
$("backBtn").onclick = _cbspmb_46
def _cbspmb_47(e):
    e.preventDefault()
    run($("q").value.trim(), "")
$("ask").addEventListener("submit", _cbspmb_47)
def _cbspmb_48(e):
    if (e.key == "Enter") and (not e.shiftKey):
        e.preventDefault()
        $("ask").requestSubmit()
$("q").addEventListener("keydown", _cbspmb_48)
# ---- saved + compare
def toggleSave(id):
    i = state.saved.indexOf(id)
    if i < 0:
        state.saved.push(id)
    else:
        state.saved.splice(i, 1)
    store.set("saved", state.saved)
    counts()
    if not $("drawer").hidden:
        drawSaved()
def savedNow():
    def _cbspmb_49(id):
        return byId[id]
    return state.saved.filter(_cbspmb_49)
def counts():
    $("savedCount").textContent = savedNow().length
def drawSaved():
    l = $("savedList")
    l.textContent = ""
    if not savedNow().length:
        l.appendChild(el("div", "empty", "Nothing saved yet. Press Save on a pick to keep it here!"))
    def _cbspmb_50(id):
        return byId[id]
    def _cbspmb_51(id):
        p = byId[id]
        r = el("div", "srow")
        d = el("div")
        d.appendChild(el("b", "", p.name))
        d.appendChild(el("small", "", (p.cat + " · ") + ("Community" if (p.by == "user") else "Radii Office")))
        r.appendChild(d)
        go = el("a", "btn")
        go.href = p.url
        go.target = "_blank"
        go.rel = "noopener noreferrer"
        go.innerHTML = ICON.out
        go.title = "Visit"
        r.appendChild(go)
        rm = el("button", "btn")
        rm.type = "button"
        rm.textContent = "Remove"
        def _cbspmb_52():
            toggleSave(id)
        rm.onclick = _cbspmb_52
        r.appendChild(rm)
        l.appendChild(r)
    state.saved.filter(_cbspmb_50).forEach(_cbspmb_51)
    $("compareBtn").style.display = "" if (savedNow().length > 1) else "none"
def _cbspmb_53():
    $("drawer").hidden = False
    drawSaved()
$("savedBtn").onclick = _cbspmb_53
def _cbspmb_54():
    $("drawer").hidden = True
    if last.text or last.cat:
        run(last.text, last.cat)
$("drawerX").onclick = _cbspmb_54
def _cbspmb_55():
    def _cbspmb_56(i):
        return byId[i]
    ps = savedNow().slice(-4).map(_cbspmb_56)
    b = $("modalBody")
    b.textContent = ""
    b.appendChild(el("h2", "", "Side by side"))
    t = el("table", "cmp")
    h = el("tr")
    h.appendChild(el("th"))
    def _cbspmb_57(p):
        h.appendChild(el("th", "", p.name))
    ps.forEach(_cbspmb_57)
    th = el("thead")
    th.appendChild(h)
    t.appendChild(th)
    def _cbspmb_58(p):
        return p.desc
    def _cbspmb_59(p):
        return p.cat
    def _cbspmb_60(p):
        return "The community" if (p.by == "user") else "Radii Office"
    def _cbspmb_61(p):
        return "Check the maker's site" if (p.by == "user") else LEVEL[p.level]
    def _cbspmb_62(p):
        return "Check the maker's site" if (p.by == "user") else ("One person or a team" if (p.who == "both") else ("One person" if (p.who == "solo") else "Teams"))
    rows = [["What it is", _cbspmb_58], ["Topic", _cbspmb_59], ["From", _cbspmb_60], ["Skill", _cbspmb_61], ["Best for", _cbspmb_62]]
    tb = el("tbody")
    def _cbspmb_63(r):
        tr = el("tr")
        tr.appendChild(el("th", "", r[0]))
        def _cbspmb_64(p):
            tr.appendChild(el("td", "", r[1](p)))
        ps.forEach(_cbspmb_64)
        tb.appendChild(tr)
    rows.forEach(_cbspmb_63)
    t.appendChild(tb)
    b.appendChild(t)
    if savedNow().length > 4:
        b.appendChild(el("p", "desc", "Comparing your 4 newest saves."))
    $("modal").hidden = False
$("compareBtn").onclick = _cbspmb_55
def _cbspmb_65():
    $("modal").hidden = True
$("modalX").onclick = _cbspmb_65
def _cbspmb_66(e):
    if e.target == $("modal"):
        $("modal").hidden = True
$("modal").addEventListener("click", _cbspmb_66)
def _cbspmb_67(e):
    if e.key == "Escape":
        $("modal").hidden = True
        $("drawer").hidden = True
document.addEventListener("keydown", _cbspmb_67)
# ---- the community: products people submit, kept by the Prodly server
def addCommunity(it):
    var words = {}
    t = []
    def _cbspmb_68(w):
        if ((w.length > 2) and (STOP.indexOf(w) < 0)) and (not words[w]):
            words[w] = 1
            t.push(w)
    ((((it.name + " ") + it.desc) + " ") + it.topic).toLowerCase().replace(regex("[^a-z0-9+#\\- ]", "g"), " ").split(regex("\\s+", "")).forEach(_cbspmb_68)
    p = {"id": "u" + it.id, "uid": it.id, "name": it.name, "cat": it.topic, "desc": it.desc, "tags": t, "plat": [], "price": "unknown", "url": it.url, "level": 1, "who": "both", "by": "user"}
    if byId[p.id]:
        return None
    D.push(p)
    byId[p.id] = p
    return p
def loadCommunity():
    def _cbspmb_69(r):
        return r.json() if r.ok else None
    def _cbspmb_70(d):
        if (not d) or (not d.items):
            return
        d.items.slice().reverse().forEach(addCommunity)
        topics()
        nav()
        counts()
        if not $("results").hidden:
            run(last.text, last.cat)
        else:
            front()
    def _cbspmb_71():
        pass
    fetch(API + "/api/products").then(_cbspmb_69).then(_cbspmb_70).catch(_cbspmb_71)
def toast(t):
    n = el("div", "toast", t)
    document.body.appendChild(n)
    def _cbspmb_72():
        n.classList.add("out")
        def _cbspmb_73():
            n.remove()
        setTimeout(_cbspmb_73, 400)
    setTimeout(_cbspmb_72, 3200)
def report(p, btn):
    if not confirm(("Report " + p.name) + "? Do this for spam or anything that is not real software."):
        return
    def _cbspmb_74(r):
        return r.json()
    def _cbspmb_75(d):
        if d.error:
            toast(d.error)
            return
        btn.disabled = True
        btn.textContent = "Reported"
        toast("Thank you! We will look at it.")
    def _cbspmb_76():
        toast("That did not go through. Try again in a bit!")
    fetch(API + "/api/report", {"method": "POST", "headers": {"content-type": "application/json"}, "body": JSON.stringify({"id": p.uid})}).then(_cbspmb_74).then(_cbspmb_75).catch(_cbspmb_76)
def submitForm():
    b = $("modalBody")
    b.textContent = ""
    b.appendChild(el("h2", "", "Submit a product"))
    b.appendChild(el("p", "desc", "Share software people can use. It shows up under Community right away. Spam and anything that is not software gets reported away!"))
    f = el("form", "subform")
    f.autocomplete = "off"
    def field(label, node):
        l = el("label")
        l.appendChild(el("span", "", label))
        l.appendChild(node)
        f.appendChild(l)
        return node
    name = el("input")
    name.maxLength = 40
    name.required = True
    name.placeholder = "Product name"
    field("Name", name)
    topic = el("select")
    def _cbspmb_77(t):
        o = el("option", "", t)
        o.value = t
        topic.appendChild(o)
    TOPICS.forEach(_cbspmb_77)
    field("Topic", topic)
    desc = el("textarea")
    desc.maxLength = 200
    desc.rows = 3
    desc.required = True
    desc.placeholder = "One sentence about what it does and who it is for"
    field("What it does", desc)
    url = el("input")
    url.type = "url"
    url.required = True
    url.placeholder = "https://"
    field("Link", url)
    hp = el("input")
    hp.name = "website"
    hp.tabIndex = -1
    hp.className = "hp"
    hp.setAttribute("aria-hidden", "true")
    f.appendChild(hp)
    err = el("p", "err")
    f.appendChild(err)
    go = el("button", "liquid-btn small")
    go.type = "submit"
    go.appendChild(el("span", "", "Submit"))
    f.appendChild(go)
    def _cbspmb_78(e):
        e.preventDefault()
        err.textContent = ""
        go.disabled = True
        def _cbspmb_79(r):
            return r.json()
        def _cbspmb_80(d):
            go.disabled = False
            if d.error:
                err.textContent = d.error
                return
            $("modal").hidden = True
            toast("Thank you! Your product is in Prodly.")
            loadCommunity()
        def _cbspmb_81():
            go.disabled = False
            err.textContent = "That did not go through. Check your connection and try again!"
        fetch(API + "/api/submit", {"method": "POST", "headers": {"content-type": "application/json"}, "body": JSON.stringify({"name": name.value, "topic": topic.value, "desc": desc.value, "url": url.value, "website": hp.value})}).then(_cbspmb_79).then(_cbspmb_80).catch(_cbspmb_81)
    f.onsubmit = _cbspmb_78
    b.appendChild(f)
    $("modal").hidden = False
    name.focus()
$("submitBtn").onclick = submitForm
counts()
front()
loadCommunity()
window.Prodly = {"recommend": recommend, "state": state, "run": run, "reload": loadCommunity}
