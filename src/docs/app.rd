# radix: js wrap
# Radii Office documentation app: reads docs/nav.json, loads each page (Keydown text), and draws it with Dark Keydown (kd-dark.js)!
use strict
$ = lambda s, r=document: r.querySelector(s)
esc = lambda s: String(s).replace(regex(r'[&<>"]', "g"), lambda c: {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c])
V = window.DOCS_V or "1"
def fn_k(k):
    try:
        return localStorage.getItem(k)
    except Exception as e:
        return None
def fn_k_2(k, v):
    try:
        localStorage.setItem(k, v)
    except Exception as e:
        pass
store = {"get": fn_k, "set": fn_k_2}
# ---------- theme ----------
def setTheme(t):
    document.documentElement.setAttribute("data-theme", t)
    store.set("docs-theme", t)
    m = $("meta[name=theme-color]")
    if m:
        m.content = "#f1fafc" if t == "light" else "#04282f"
setTheme("light" if store.get("docs-theme") == "light" else "dark")
# dark unless you chose light
$("#theme-btn").addEventListener("click", lambda: setTheme("dark" if document.documentElement.getAttribute("data-theme") == "light" else "light"))
$("#menu-btn").addEventListener("click", lambda: document.body.classList.toggle("menu"))
nav = []
flat = []
cur = None
seq = 0
side = $("#side")
doc = $("#doc")
toc = $("#toc")
pn = $("#pn")
crumb = $("#crumb")
async def getJSON(u):
    r = await fetch(u + "?v=" + V)
    if not r.ok:
        raise new Error(u + " " + r.status)
    return r.json()
async def getText(u):
    r = await fetch(u + "?v=" + V)
    if not r.ok:
        raise new Error(u + " " + r.status)
    return r.text()
# ---------- sidebar ----------
def drawSide():
    side.innerHTML = nav.map(lambda g: "<h4>" + esc(g.group) + "</h4>" + g.pages.map(lambda p: "<a href=\"#/" + p.id + "\" data-id=\"" + p.id + "\">" + esc(p.title) + "</a>").join("")).join("")
def markSide():
    side.querySelectorAll("a").forEach(lambda a: a.classList.toggle("on", cur and a.dataset.id == cur.id))
    on = side.querySelector("a.on")
    if on:
        on.scrollIntoView({"block": "nearest"})
# ---------- one page ----------
slug = lambda t: t.toLowerCase().replace(regex(r"<[^>]+>", "g"), "").replace(regex(r"[^a-z0-9]+", "g"), "-").replace(regex(r"^-|-$", "g"), "") or "section"
def decorate(root):
    used = new Set()
    heads = [*root.querySelectorAll("h1, h2, h3")]
    for h in heads:
        let id = slug(h.textContent)
        let n = 2
        while used.has(id):
            id = slug(h.textContent) + "-" + (n++)
        used.add(id)
        h.id = id
        if h.localName != "h1":
            const a = document.createElement("a")
            a.className = "anchor"
            a.href = "#/" + (cur.id if cur else "") + "/" + id
            a.textContent = "#"
            a.setAttribute("aria-label", "Link to this section")
            h.append(a)
    def each_pre(pre):
        b = document.createElement("button")
        b.className = "copy"
        b.type = "button"
        b.textContent = "Copy"
        def on_click():
            t = (pre.querySelector("code") or pre).textContent
            def then_2():
                b.textContent = "Copied!"
                setTimeout(lambda: (b.textContent := "Copy"), 1400)
            def then_3():
                b.textContent = "Press Ctrl+C"
            (navigator.clipboard.writeText(t) if navigator.clipboard else Promise.reject()).then(then_2, then_3)
        b.addEventListener("click", on_click)
        pre.append(b)
    root.querySelectorAll("pre").forEach(each_pre)
    def each_t(t):
        if not t.parentElement.classList.contains("tbl-wrap"):
            const w = document.createElement("div")
            w.className = "tbl-wrap"
            t.replaceWith(w)
            w.append(t)
    root.querySelectorAll("table").forEach(each_t)
    # Keydown has no numbered lists: lines that start with "1. " become a real ordered list
    for d in [*root.querySelectorAll(":scope > div")]:
        if not regex(r"^\d+\.\s", "").test(d.textContent) or d.querySelector("br") or d.dataset.ol:
            continue
        const run = [d]
        let n = d.nextElementSibling
        while n and n.localName == "div" and regex(r"^\d+\.\s", "").test(n.textContent) and not n.querySelector("br"):
            run.push(n)
            n = n.nextElementSibling
        const ol = document.createElement("ol")
        for r in run:
            const li = document.createElement("li")
            li.append(*r.childNodes)
            li.firstChild and li.firstChild.nodeType == 3 and (li.firstChild.data := li.firstChild.data.replace(regex(r"^\d+\.\s", ""), ""))
            ol.append(li)
        run[0].replaceWith(ol)
        run.slice(1).forEach(lambda r: r.remove())
    # the contrast fixer is for chips and highlights: headings, tables and code take the page's own colors
    def each_e(e):
        if e.hasAttribute("data-kd-fix"):
            e.style.removeProperty("color")
            e.removeAttribute("data-kd-fix")
    root.querySelectorAll("h1,h2,h3,h4,h5,h6,th,td,table a,table code,table strong,table em,pre,pre *").forEach(each_e)
    # links to other pages and to this site open in the same tab
    def each_a(a):
        let h = a.getAttribute("href")
        if h.startsWith(SITE):
            h = h.slice(SITE.length) or "/"
            a.setAttribute("href", h)
        if h[0] == "#" or h[0] == "/" and h[1] != "/":
            a.removeAttribute("target")
            a.setAttribute("rel", "noopener")
    root.querySelectorAll("a[href]").forEach(each_a)
    return heads.filter(lambda h: h.localName != "h1")
# Keydown Next blocks (callouts, accordions, cards, tabs...) have light backgrounds of their own. On the dark page their text would inherit light text, so wherever a light
# background meets light text, the text turns dark. Runs after every page draw and whenever the theme changes.
def rgbOf(str):
    m = regex(r"rgba?\(\s*([\d.]+)[ ,]+([\d.]+)[ ,]+([\d.]+)(?:[ ,/]+([\d.]+))?", "").exec(str)
    if m:
        return [+m[1], +m[2], +m[3], 1 if m[4] == undefined else +m[4]]
    m = regex(r"color\(srgb\s+([\d.]+)\s+([\d.]+)\s+([\d.]+)(?:\s*\/\s*([\d.]+))?", "").exec(str)
    return [+m[1] * 255, +m[2] * 255, +m[3] * 255, 1 if m[4] == undefined else +m[4]] if m else None
def lum(c):
    def f(v):
        v /= 255
        return v / 12.92 if v <= 0.03928 else Math.pow((v + 0.055) / 1.055, 2.4)
    return 0.2126 * f(c[0]) + 0.7152 * f(c[1]) + 0.0722 * f(c[2])
def fixBlocks():
    def each_e_2(e):
        e.style.removeProperty("color")
        e.removeAttribute("data-blk")
    doc.querySelectorAll("[data-blk]").forEach(each_e_2)
    for el in doc.querySelectorAll(".kdx-block, .kdx-block *"):
        const cs = getComputedStyle(el)
        const bg = rgbOf(cs.backgroundColor)
        const fg = rgbOf(cs.color)
        if bg and fg and bg[3] > 0.6 and lum(bg) > 0.6 and lum(fg) > 0.45:
            el.style.setProperty("color", "#1e293b", "important")
            el.setAttribute("data-blk", "")
new MutationObserver(lambda: requestAnimationFrame(fixBlocks)).observe(document.documentElement, {"attributes": True, "attributeFilter": ["data-theme"]})
def drawToc(heads):
    if not heads.length:
        toc.innerHTML = ""
        return
    toc.innerHTML = "<h5>On this page</h5>" + heads.map(lambda h: "<a class=\"" + ("l3" if h.localName == "h3" else "l2") + "\" href=\"#/" + cur.id + "/" + h.id + "\" data-h=\"" + h.id + "\">" + esc(h.textContent.replace(regex(r"#$", ""), "")) + "</a>").join("")
def spy():
    links = [*toc.querySelectorAll("a")]
    if not links.length:
        return
    best = None
    for a in links:
        const h = document.getElementById(a.dataset.h)
        if h and h.getBoundingClientRect().top < 120:
            best = a
    links.forEach(lambda a: a.classList.toggle("on", a == best))
addEventListener("scroll", spy, {"passive": True})
def drawPrevNext():
    i = flat.findIndex(lambda p: p.id == cur.id)
    a = flat[i - 1]
    b = flat[i + 1]
    pn.innerHTML = ("<a href=\"#/" + a.id + "\"><small>Previous</small><b>← " + esc(a.title) + "</b></a>" if a else "<span></span>") + ("<a class=\"next\" href=\"#/" + b.id + "\"><small>Next</small><b>" + esc(b.title) + " →</b></a>" if b else "")
async def show(id, anchor):
    page = flat.find(lambda p: p.id == id) or flat[0]
    my = (++seq)
    cur = page
    document.body.classList.remove("menu")
    markSide()
    group = nav.find(lambda g: g.pages.includes(page))
    crumb.textContent = group.group if group else ""
    document.title = page.title + " | Radii Office Docs"
    if not doc.dataset.id or doc.dataset.id != page.id:
        doc.innerHTML = "<p class=\"loading\">Loading…</p>"
    let out
    try:
        if page.kind == "catalog":
            out = await catalog(page)
        elif page.kind == "sections":
            out = await sectionsPage(page)
        elif page.kind == "guide":
            out = await guidePage(page)
        else:
            const text = await getText("/docs/pages/" + page.id + ".kd")
            out = await KdLite.render(siteLinks(text))
    except Exception as e:
        if my == seq:
            doc.innerHTML = "<p class=\"err\">This page could not be loaded: " + esc(e.message) + ". Check your connection and try again!</p>"
        return
    if my != seq:
        return
    doc.innerHTML = ""
    doc.dataset.id = page.id
    doc.append(out)
    drawToc(decorate(out))
    fixBlocks()
    drawPrevNext()
    if page.kind == "catalog":
        wireCatalog(out)
    if anchor:
        const t = document.getElementById(anchor)
        if t:
            t.scrollIntoView()
        else:
            scrollTo(0, 0)
    else:
        scrollTo(0, 0)
    spy()
# ---------- the Keydown catalog: every section of the full Keydown article, drawn on demand ----------
kdSections = None
async def loadSections():
    if kdSections:
        return kdSections
    raw = await getText("/opendb/data/entries/keydown.kd")
    body = raw.replace(regex(r"^---[\s\S]*?\n---\n", ""), "")
    parts = body.split(regex(r"^## ", "m"))
    kdSections = [{"id": "intro", "title": "Introduction", "text": parts[0]}]
    for p in parts.slice(1):
        const nl = p.indexOf("\n")
        const title = p.slice(0, nl).trim()
        kdSections.push({"id": slug(title), "title": title, "text": p.slice(nl + 1)})
    return kdSections
# a page made of an intro plus chosen sections of the full Keydown article
async def optionalText(u):
    try:
        return await getText(u)
    except Exception as e:
        return ""
async def sectionsPage(page):
    secs = await loadSections()
    intro = await optionalText("/docs/pages/" + page.id + ".kd")
    out = await KdLite.render(siteLinks(intro or "# " + page.title))
    for sid in page.sections:
        const s = secs.find(lambda x: x.id == sid)
        if not s:
            continue
        const o = await KdLite.render("## " + s.title + "\n\n" + s.text)
        out.append(*o.childNodes)
    return out
# a page made of an intro plus a ready-made HTML guide (built from the app's own help by scripts/build_docs.mjs)
async def guidePage(page):
    intro = await optionalText("/docs/pages/" + page.id + ".kd")
    out = await KdLite.render(siteLinks(intro or "# " + page.title))
    html = await getText("/docs/generated/" + page.guide)
    const doc = new DOMParser().parseFromString("<!doctype html><body>" + html, "text/html")
    KdLite.clean(doc.body)
    box = document.createElement("div")
    box.className = "guide"
    box.append(*doc.body.childNodes)
    out.append(box)
    return out
# Keydown only makes links from https:, mailto: and # addresses, so links to this site's own pages ("/writeout") are written with a stand-in address first
# and turned back into same-tab links by decorate()
SITE = "https://radii-office.invalid"
siteLinks = lambda t: t.replace(regex(r"\]\((\/[^)\s]*)\)", "g"), "](" + SITE + "$1)")
async def catalog(page):
    secs = await loadSections()
    intro = await getText("/docs/pages/" + page.id + ".kd")
    out = await KdLite.render(intro)
    box = document.createElement("div")
    box.innerHTML = "<div class=\"cat-top\"><input type=\"search\" id=\"cat-q\" placeholder=\"Filter the " + secs.length + " sections…\" aria-label=\"Filter sections\"></div><div class=\"cat-list\" id=\"cat-list\">" + secs.map(lambda s: "<a href=\"#/" + page.id + "/s-" + s.id + "\" data-s=\"" + s.id + "\">" + esc(s.title) + "</a>").join("") + "</div><div id=\"cat-body\"></div>"
    out.append(box)
    return out
async def wireCatalog(out):
    q = $("#cat-q", out)
    list = $("#cat-list", out)
    body = $("#cat-body", out)
    def on_input():
        v = q.value.toLowerCase()
        list.querySelectorAll("a").forEach(lambda a: (a.style.display := "" if a.textContent.toLowerCase().includes(v) else "none"))
    q.addEventListener("input", on_input)
    async def open(sid):
        list.querySelectorAll("a").forEach(lambda a: a.classList.toggle("on", a.dataset.s == sid))
        s = kdSections.find(lambda x: x.id == sid)
        if not s:
            body.innerHTML = ""
            return
        body.innerHTML = "<p class=\"loading\">Drawing " + esc(s.title) + "…</p>"
        o = await KdLite.render("## " + s.title + "\n\n" + s.text)
        body.innerHTML = ""
        sec = document.createElement("div")
        sec.className = "cat-sec"
        sec.append(o)
        body.append(sec)
        decorate(sec)
        fixBlocks()
    wireCatalog.open = open
    m = regex(r"^#\/[^/]+\/s-(.+)$", "").exec(location.hash)
    if m:
        await open(m[1])
        const t = $("#cat-body")
        if t:
            t.scrollIntoView()
# ---------- routing ----------
def route():
    m = regex(r"^#\/([^/]*)(?:\/(.*))?$", "").exec(location.hash) or []
    id = m[1] or flat[0] and flat[0].id
    a = m[2] or ""
    if cur and cur.id == id and doc.dataset.id == id:
        if a.startsWith("s-") and wireCatalog.open:
            def then_4():
                const t = $("#cat-body")
                if t:
                    t.scrollIntoView()
            wireCatalog.open(a.slice(2)).then(then_4)
            return
        const t = a and document.getElementById(a)
        if t:
            t.scrollIntoView()
        elif not a:
            scrollTo(0, 0)
        return
    show(id, "" if a.startsWith("s-") else a)
addEventListener("hashchange", route)
# ---------- search (Ctrl+K or /) ----------
index = None
sm = $("#sm")
sq = $("#sq")
sr = $("#sr")
async def openSearch():
    sm.classList.add("open")
    sq.value = ""
    sq.focus()
    sr.innerHTML = "<p class=\"sempty\">Type to search every page!</p>"
    if not index:
        try:
            index = await getJSON("/docs/search.json")
        except Exception as e:
            sr.innerHTML = "<p class=\"sempty\">Search could not load. Try again in a moment!</p>"
closeSearch = lambda: sm.classList.remove("open")
def runSearch():
    if not index:
        return
    terms = sq.value.toLowerCase().split(regex(r"\s+", "")).filter(Boolean)
    if not terms.length:
        sr.innerHTML = "<p class=\"sempty\">Type to search every page!</p>"
        return
    hits = []
    for e in index:
        const t = e.t.toLowerCase()
        const h = (e.h or "").toLowerCase()
        const x = e.x.toLowerCase()
        let score = 0
        let ok = True
        for w in terms:
            let s = 0
            if t.includes(w):
                s += 12
            if h.includes(w):
                s += 8
            if x.includes(w):
                s += 2
            if not s:
                ok = False
                break
            score += s
        if ok:
            hits.push({"e": e, "score": score})
    hits.sort(lambda a, b: b.score - a.score)
    def mark(s):
        r = esc(s)
        for w in terms:
            r = r.replace(new RegExp("(" + w.replace(regex(r"[.*+?^${}()|[\]\\]", "g"), "\\$&") + ")", "gi"), "<mark>$1</mark>")
        return r
    js(r"""sr.innerHTML = hits.length ? hits.slice(0, 30).map(({ e }, i) => {
      const at = e.x.toLowerCase().indexOf(terms[0]);
      const snip = at < 0 ? e.x.slice(0, 130) : (at > 50 ? '…' : '') + e.x.slice(Math.max(0, at - 50), at + 100) + '…';
      return '<a href="#/' + e.id + (e.a ? '/' + e.a : '') + '" class="' + (i ? '' : 'on') + '"><small>' + esc(e.g) + '</small><b>' + mark(e.h ? e.t + ' › ' + e.h : e.t) + '</b><span>' + mark(snip) + '</span></a>';
    }).join('') : '<p class="sempty">Nothing found for “' + esc(sq.value) + '”. Try a shorter word!</p>';""")
sq.addEventListener("input", runSearch)
def on_keydown(e):
    items = [*sr.querySelectorAll("a")]
    i = items.findIndex(lambda a: a.classList.contains("on"))
    if e.key == "ArrowDown" or e.key == "ArrowUp":
        e.preventDefault()
        if not items.length:
            return
        items[i] and items[i].classList.remove("on")
        const n = (i + (1 if e.key == "ArrowDown" else -1) + items.length) % items.length
        items[n].classList.add("on")
        items[n].scrollIntoView({"block": "nearest"})
    elif e.key == "Enter":
        const a = items[i] or items[0]
        if a:
            location.hash = a.getAttribute("href")
            closeSearch()
sq.addEventListener("keydown", on_keydown)
def on_click_2(e):
    if e.target.closest("a"):
        closeSearch()
sr.addEventListener("click", on_click_2)
def on_mousedown(e):
    if e.target == sm:
        closeSearch()
sm.addEventListener("mousedown", on_mousedown)
$("#search-btn").addEventListener("click", openSearch)
def on_keydown_2(e):
    if (e.ctrlKey or e.metaKey) and e.key.toLowerCase() == "k":
        e.preventDefault()
        closeSearch() if sm.classList.contains("open") else openSearch()
    elif e.key == "Escape":
        closeSearch()
    elif e.key == "/" and not regex(r"input|textarea", "i").test(document.activeElement.localName):
        e.preventDefault()
        openSearch()
addEventListener("keydown", on_keydown_2)
# ---------- start ----------
async def fn():
    try:
        nav = await getJSON("/docs/nav.json")
    except Exception as e:
        doc.innerHTML = "<p class=\"err\">The documentation list could not be loaded. Check your connection and try again!</p>"
        return
    flat = nav.flatMap(lambda g: g.pages)
    drawSide()
    route()
fn()
