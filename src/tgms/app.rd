# radix: js strict wrap
# TGMS: publish once, route everywhere. Everything is stored in this browser.
T = window.TGMS
def $(s, r=document):
    return r.querySelector(s)
KEY = "tgms-state"
def esc(s):
    def replace_c(c):
        return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c]
    return String(s).replace(regex(r'[&<>"]', "g"), replace_c)
def toast(m):
    t = document.createElement("div")
    t.className = "toast"
    t.textContent = m
    document.body.append(t)
    def later():
        return t.remove()
    setTimeout(later, 2600)
def dflt():
    return {"feed": T.feed({"title": "My news", "description": "News written with TGMS"}), "routes": [T.route({"name": "Copy as short text", "kind": "clipboard", "format": "short"}), T.route({"name": "Humidnotes inbox", "kind": "humidnotes", "format": "keydown"}), T.route({"name": "Download as Markdown", "kind": "download", "format": "markdown"})], "subs": [], "tab": "publish", "draft": {"title": "", "body": "", "tags": "", "link": ""}, "picks": {}}
let S
try:
    S = JSON.parse(localStorage.getItem(KEY) or "null")
except Exception as e:
    S = None
S = Object.assign(dflt(), S or {})
def save():
    try:
        localStorage.setItem(KEY, JSON.stringify(S))
    except Exception as e:
        toast("Could not save: the browser is full")
# ---------- delivering a planned message ----------
async def deliver(p):
    r = p.route
    m = p.message
    text = p.text
    if r.kind == "clipboard":
        await navigator.clipboard.writeText(text)
        return "copied"
    if r.kind == "download":
        ext = {"html": "html", "markdown": "md", "keydown": "kd", "plain": "txt", "short": "txt"}[r.format]
        a = document.createElement("a")
        a.href = URL.createObjectURL(Blob([text], {"type": "text/plain"}))
        a.download = ((m.title or "message").replace(regex(r"[^\w\- ]+", "g"), "").trim().replace(regex(r"\s+", "g"), "-") or "message") + "." + ext
        document.body.append(a)
        a.click()
        def later_2():
            URL.revokeObjectURL(a.href)
            a.remove()
        setTimeout(later_2, 400)
        return "downloaded"
    if r.kind == "mailto":
        location.href = "mailto:?subject=" + encodeURIComponent(m.title or "News") + "&body=" + encodeURIComponent(text)
        return "opened email draft"
    if r.kind == "feed":
        S.feed.messages.unshift(m)
        save()
        return "added to my feed"
    if r.kind == "humidnotes":
        let d
        try:
            d = JSON.parse(localStorage.getItem("hn-data") or "null")
        except Exception as e:
            d = None
        def fn():
            return now.toString(36) + Math.random().toString(36).slice(2, 7)
        now = Date.now()
        uid = fn
        if not d or not Array.isArray(d.notes):
            d = {"v": 2, "notebooks": [], "notes": [], "ui": {"view": "all", "tag": "", "q": "", "sel": "", "mode": "split", "sort": "updated"}}
        def find_b(b):
            return b.name == "TGMS"
        nb = d.notebooks.find(find_b)
        if not nb:
            nb = {"id": uid(), "name": "TGMS", "color": "#ff9b3d"}
            d.notebooks.push(nb)
        d.notes.unshift({"id": uid(), "title": m.title or "Message", "body": text, "nb": nb.id, "tags": ["tgms"].concat(m.tags), "pinned": False, "created": now, "updated": now, "trashed": 0})
        localStorage.setItem("hn-data", JSON.stringify(d))
        return "saved in Humidnotes (notebook TGMS)"
    if r.kind == "webhook":
        if not regex(r"^https?:\/\/", "i").test(r.url):
            raise Error("this route has no web address")
        body = JSON.stringify({"content": text, "text": text, "title": m.title, "link": m.link, "tags": m.tags})
        try:
            res = await fetch(r.url, {"method": "POST", "headers": {"content-type": "application/json"}, "body": body})
            return "sent (" + res.status + ")" if res.ok else "the server answered " + res.status
        except Exception as e:
            await fetch(r.url, {"method": "POST", "mode": "no-cors", "headers": {"content-type": "text/plain"}, "body": body})
            return "sent (the server does not allow answers, so I cannot confirm)"
    raise Error("unknown kind")
async def deliverAll(plans):
    res = []
    for p in plans:
        try:
            res.push(p.route.name + ": " + await deliver(p))
        except Exception as e:
            res.push(p.route.name + ": FAILED, " + e.message)
    return res
# ---------- the tabs ----------
tabs = {"publish": publish, "gamut": gamut, "subs": subs, "feed": feed, "about": about}
def show():
    def each_b(b):
        return b.classList.toggle("on", b.dataset.t == S.tab)
    document.querySelectorAll("#tabs button").forEach(each_b)
    m = $("#main")
    m.innerHTML = ""
    tabs[S.tab](m)
    save()
def on_click(e):
    b = e.target.closest("[data-t]")
    if b:
        S.tab = b.dataset.t
        show()
$("#tabs").addEventListener("click", on_click)
def el(html):
    d = document.createElement("div")
    d.innerHTML = html
    return d
def publish(m):
    dr = S.draft
    c = el("<div class=\"card\"><h3>Write a message</h3><label class=\"f\">Title</label><input type=\"text\" id=\"t\" maxlength=\"120\"><label class=\"f\">Message (Keydown works here)</label><textarea id=\"b\" placeholder=\"# Headline\n\nWhat happened, in your own words...\"></textarea><div class=\"grid2\"><div><label class=\"f\">Tags, separated by commas</label><input type=\"text\" id=\"g\" placeholder=\"news, release\"></div><div><label class=\"f\">Link (optional)</label><input type=\"text\" id=\"l\" placeholder=\"https://\"></div></div></div><div class=\"card\"><h3>Where should it go?</h3><div id=\"rs\"></div><p class=\"mute\">Each route changes the message to fit: its format, its template and its filters. Edit the routes in <b>My gamut</b>.</p></div><div class=\"row\"><button class=\"b go\" id=\"send\">Send to the chosen routes</button><button class=\"b\" id=\"prev\">Preview what each route gets</button></div><div id=\"res\"></div>")
    m.append(c)
    $("#t", c).value = dr.title
    $("#b", c).value = dr.body
    $("#g", c).value = dr.tags
    $("#l", c).value = dr.link
    def read():
        dr.title = $("#t", c).value
        dr.body = $("#b", c).value
        dr.tags = $("#g", c).value
        dr.link = $("#l", c).value
        save()
        return T.message({"title": dr.title, "body": dr.body, "tags": dr.tags.split(","), "link": dr.link, "author": S.feed.author})
    def each_s(s):
        return $(s, c).addEventListener("input", read)
    ["#t", "#b", "#g", "#l"].forEach(each_s)
    rs = $("#rs", c)
    def map_r(r):
        return "<label class=\"route\"><input type=\"checkbox\" data-r=\"" + r.id + "\"" + (" checked" if S.picks[r.id] != False and r.enabled else "") + "><span class=\"grow\"><b>" + esc(r.name) + "</b> <span class=\"chip\">" + esc(T.KINDS[r.kind]) + "</span> <span class=\"chip\">" + esc(T.FORMATS[r.format]) + "</span></span></label>"
    rs.innerHTML = S.routes.map(map_r).join("") if S.routes.length else "<p class=\"mute\">No routes yet. Add some in My gamut!</p>"
    def on_change(e):
        i = e.target.closest("[data-r]")
        if i:
            S.picks[i.dataset.r] = i.checked
            save()
    rs.addEventListener("change", on_change)
    def chosen():
        def keep_r(r):
            i = rs.querySelector("[data-r=\"" + r.id + "\"]")
            return i and i.checked
        return S.routes.filter(keep_r)
    def onclick_2():
        msg = read()
        plans = T.plan(msg, chosen())
        def map_p(p):
            return "<div class=\"msg\"><b>" + esc(p.route.name) + "</b> <span class=\"mute\">(" + esc(T.KINDS[p.route.kind]) + ")</span><pre class=\"pv\">" + esc(p.text) + "</pre></div>"
        $("#res", c).innerHTML = "<div class=\"card\"><h3>What each route receives</h3>" + (plans.map(map_p).join("") if plans.length else "<p class=\"mute\">No route matches this message (check the filters).</p>") + "</div>"
    $("#prev", c).onclick = onclick_2
    async def onclick_3():
        msg = read()
        if not msg.title and not msg.body.trim():
            return toast("Write something first")
        plans = T.plan(msg, chosen())
        if not plans.length:
            return toast("No route matches this message")
        S.feed.messages.unshift(msg)
        res = await deliverAll(plans)
        save()
        def map_x(x):
            return "<div>" + esc(x) + "</div>"
        $("#res", c).innerHTML = "<div class=\"card\"><h3>Sent</h3>" + res.map(map_x).join("") + "<p class=\"mute\">The message was also added to My feed.</p></div>"
    $("#send", c).onclick = onclick_3
def routeForm(r, onSave):
    d = document.createElement("div")
    d.className = "card"
    def map_k(k):
        return "<option value=\"" + k + "\">" + esc(T.KINDS[k]) + "</option>"
    def map_k_2(k):
        return "<option value=\"" + k + "\">" + esc(T.FORMATS[k]) + "</option>"
    d.innerHTML = "<div class=\"grid2\"><div><label class=\"f\">Name</label><input type=\"text\" data-k=\"name\"></div><div><label class=\"f\">Goes to</label><select data-k=\"kind\">" + Object.keys(T.KINDS).map(map_k).join("") + "</select></div><div><label class=\"f\">Format</label><select data-k=\"format\">" + Object.keys(T.FORMATS).map(map_k_2).join("") + "</select></div><div><label class=\"f\">Web address (for web routes)</label><input type=\"text\" data-k=\"url\" placeholder=\"https://...\"></div><div><label class=\"f\">Only messages tagged (commas)</label><input type=\"text\" data-k=\"include\"></div><div><label class=\"f\">Never messages tagged (commas)</label><input type=\"text\" data-k=\"exclude\"></div><div><label class=\"f\">Only if it mentions (commas)</label><input type=\"text\" data-k=\"words\"></div><div><label class=\"f\">Template</label><input type=\"text\" data-k=\"template\" placeholder=\"{title} - {body} {link}\"></div></div><div class=\"row\"><button class=\"b go\" data-a=\"ok\">Save route</button><button class=\"b\" data-a=\"no\">Cancel</button></div>"
    def set(k, v):
        d.querySelector("[data-k=" + k + "]").value = v
    set("name", r.name)
    set("kind", r.kind)
    set("format", r.format)
    set("url", r.url)
    set("include", r.include.join(", "))
    set("exclude", r.exclude.join(", "))
    set("words", r.words.join(", "))
    set("template", r.template)
    def on_click_2(e):
        a = e.target.closest("[data-a]")
        if not a:
            return
        if a.dataset.a == "no":
            return onSave(None)
        def g(k):
            return d.querySelector("[data-k=" + k + "]").value
        def list(s):
            def map_x_2(x):
                return x.trim()
            return s.split(",").map(map_x_2).filter(Boolean)
        onSave(T.route({"id": r.id, "name": g("name"), "kind": g("kind"), "format": g("format"), "url": g("url").trim(), "include": list(g("include")), "exclude": list(g("exclude")), "words": list(g("words")), "template": g("template"), "enabled": r.enabled}))
    d.addEventListener("click", on_click_2)
    return d
def routeList(routes, onChange, m):
    def draw():
        m.innerHTML = ""
        def each_r(r, i):
            row = el("<div class=\"route\"><input type=\"checkbox\"" + (" checked" if r.enabled else "") + " aria-label=\"Enabled\"><span class=\"grow\"><b>" + esc(r.name) + "</b> <span class=\"chip\">" + esc(T.KINDS[r.kind]) + "</span> <span class=\"chip\">" + esc(T.FORMATS[r.format]) + "</span>" + (" <span class=\"mute\">only: " + esc(r.include.join(", ")) + "</span>" if r.include.length else "") + (" <span class=\"mute\">never: " + esc(r.exclude.join(", ")) + "</span>" if r.exclude.length else "") + ("<div class=\"mute\">" + esc(r.url) + "</div>" if r.url else "") + "</span><button class=\"b\" data-a=\"edit\">Edit</button><button class=\"b warn\" data-a=\"del\">Delete</button></div>").firstChild
            def onchange_2(e):
                r.enabled = e.target.checked
                onChange()
            row.querySelector("input").onchange = onchange_2
            def onclick_4():
                def route_form_fn_nr(nr):
                    if nr:
                        routes[i] = nr
                    onChange()
                    draw()
                f = routeForm(r, route_form_fn_nr)
                row.replaceWith(f)
            row.querySelector("[data-a=edit]").onclick = onclick_4
            def onclick_5():
                routes.splice(i, 1)
                onChange()
                draw()
            row.querySelector("[data-a=del]").onclick = onclick_5
            m.append(row)
        routes.forEach(each_r)
        add = el("<div class=\"row\"><button class=\"b go\">Add a route</button></div>")
        def onclick_6():
            nr = T.route({"name": "New route"})
            def route_form_fn_x(x):
                if x:
                    routes.push(x)
                    onChange()
                draw()
            f = routeForm(nr, route_form_fn_x)
            add.replaceWith(f)
        add.querySelector("button").onclick = onclick_6
        m.append(add)
    draw()
def gamut(m):
    m.append(el("<div class=\"card\"><h3>My gamut</h3><p class=\"mute\">These are the places your own messages can go. Change them any time: the same message can become a short text for chat, a note for yourself and an HTML page for your site.</p><div id=\"rl\"></div></div>"))
    routeList(S.routes, save, $("#rl", m))
async def fetchSub(s):
    r = await fetch(s.url)
    if not r.ok:
        raise Error("the server answered " + r.status)
    f = T.parseFeed(await r.text())
    s.title = f.title or s.title
    mg = T.merge(s.messages, f.messages)
    s.messages = mg.all.slice(0, 200)
    s.suggested = f.routes
    s.last = Date.now()
    return mg.fresh
def subs(m):
    c = el("<div class=\"card\"><h3>Follow a feed</h3><div class=\"row\"><input type=\"text\" id=\"u\" placeholder=\"Address of a TGMS, JSON Feed, RSS or Atom feed\" style=\"flex:1\"><button class=\"b go\" id=\"add\">Follow</button><button class=\"b\" id=\"imp\">Import a file</button></div><p class=\"mute\">Some sites do not allow other pages to read their feeds. For those, download the feed file and use Import.</p></div><div id=\"sl\"></div>")
    m.append(c)
    def draw():
        sl = $("#sl", m)
        sl.innerHTML = "" if S.subs.length else "<p class=\"mute\">You are not following anything yet.</p>"
        def each_s_2(s, i):
            def map_x_3(x):
                return "<div class=\"msg\"><h4>" + esc(x.title or T.short(x, 60)) + "</h4><div class=\"meta\">" + Date(x.time).toLocaleString() + (" &middot; " + esc(x.tags.join(", ")) if x.tags.length else "") + "</div>" + esc(T.stripKeydown(x.body).slice(0, 220)) + "</div>"
            card = el("<div class=\"card\"><div class=\"row\"><h3 style=\"margin:0;flex:1\">" + esc(s.title or s.url) + "</h3><button class=\"b\" data-a=\"pull\">Check now</button><button class=\"b\" data-a=\"routes\">Where it goes</button><button class=\"b warn\" data-a=\"unf\">Unfollow</button></div><div class=\"mute\">" + esc(s.url or "imported file") + " &middot; " + s.messages.length + " messages" + (" &middot; checked " + Date(s.last).toLocaleString() if s.last else "") + "</div><div data-box></div><div>" + s.messages.slice(0, 5).map(map_x_3).join("") + "</div></div>").firstChild
            box = card.querySelector("[data-box]")
            async def on_click_3(e):
                a = e.target.closest("[data-a]")
                if not a:
                    return
                if a.dataset.a == "unf":
                    S.subs.splice(i, 1)
                    save()
                    draw()
                elif a.dataset.a == "pull":
                    try:
                        fresh = await pullAndRoute(s)
                        toast(fresh + " new message" + ("" if fresh == 1 else "s"))
                    except Exception as er:
                        toast("Could not check: " + er.message)
                    save()
                    draw()
                elif a.dataset.a == "routes":
                    box.innerHTML = "<p class=\"mute\">New messages from this feed go to these routes (your own gamut for this feed)." + (" The publisher suggests " + s.suggested.length + " route" + ("" if s.suggested.length == 1 else "s") + "." if s.suggested and s.suggested.length and not s.routes.length else "") + "</p><div data-rl></div>" + ("<button class=\"b\" data-a=\"use\">Use the publisher's suggestions</button>" if s.suggested and s.suggested.length else "")
                    routeList(s.routes, save, box.querySelector("[data-rl]"))
                    u = box.querySelector("[data-a=use]")
                    if u:
                        def onclick_7():
                            def map_r_2(r):
                                return T.route(Object.assign({}, r, {"id": undefined, "kind": "clipboard" if r.kind == "webhook" else r.kind}))
                            s.routes = s.suggested.map(map_r_2)
                            save()
                            draw()
                            toast("Copied the suggestions. Web routes became clipboard routes until you add your own address")
                        u.onclick = onclick_7
            card.addEventListener("click", on_click_3)
            sl.append(card)
        S.subs.forEach(each_s_2)
    async def pullAndRoute(s):
        fresh = await fetchSub(s)
        n = 0
        for msg in fresh:
            plans = T.plan(msg, s.routes)
            if plans.length:
                await deliverAll(plans)
                n += 1
        return fresh.length
    async def onclick_8():
        u = $("#u", c).value.trim()
        if not regex(r"^https?:\/\/", "i").test(u):
            return toast("Paste a web address that starts with https://")
        s = {"id": T.uid(), "url": u, "title": "", "messages": [], "routes": [], "suggested": []}
        try:
            await fetchSub(s)
            S.subs.push(s)
            save()
            draw()
            toast("Following " + (s.title or u))
        except Exception as e:
            toast("Could not read that feed: " + e.message)
    $("#add", c).onclick = onclick_8
    def onclick_9():
        i = document.createElement("input")
        i.type = "file"
        i.accept = ".json,.xml,.rss,.atom,.tgms"
        def onchange_3():
            f = i.files[0]
            if not f:
                return
            r = FileReader()
            def onload_2():
                try:
                    fd = T.parseFeed(String(r.result))
                    S.subs.push({"id": T.uid(), "url": "", "title": fd.title or f.name, "messages": fd.messages, "routes": [], "suggested": fd.routes, "last": Date.now()})
                    save()
                    draw()
                    toast("Imported " + fd.messages.length + " messages")
                except Exception as e:
                    toast(e.message)
            r.onload = onload_2
            r.readAsText(f)
        i.onchange = onchange_3
        i.click()
    $("#imp", c).onclick = onclick_9
    draw()
def feed(m):
    f = S.feed
    c = el("<div class=\"card\"><h3>My feed</h3><div class=\"grid2\"><div><label class=\"f\">Feed name</label><input type=\"text\" id=\"n\"></div><div><label class=\"f\">Your name</label><input type=\"text\" id=\"a\"></div><div><label class=\"f\">Home page address</label><input type=\"text\" id=\"h\" placeholder=\"https://\"></div><div><label class=\"f\">About</label><input type=\"text\" id=\"d\"></div></div><p class=\"mute\">Your messages are saved in this browser. To publish, download a file and put it anywhere that serves files (your site, a repository, cloud storage). Readers follow its web address.</p><div class=\"row\"><button class=\"b go\" data-x=\"tgms\">Download tgms.json</button><button class=\"b\" data-x=\"rss\">Download feed.xml (RSS)</button><button class=\"b\" data-x=\"json\">Download feed.json (JSON Feed)</button><button class=\"b warn\" data-x=\"clear\">Clear all</button></div></div><div class=\"card\"><h3>" + f.messages.length + " messages</h3><div id=\"ml\"></div></div>")
    m.append(c)
    def bind(id, k):
        $(id, c).value = f[k] or ""
        def oninput_2(e):
            f[k] = e.target.value
            save()
        $(id, c).oninput = oninput_2
    bind("#n", "title")
    bind("#a", "author")
    bind("#h", "link")
    bind("#d", "description")
    def map_x_4(x, i):
        return "<div class=\"msg\"><div class=\"row\"><h4 style=\"flex:1;margin:0\">" + esc(x.title or T.short(x, 60)) + "</h4><button class=\"b warn\" data-del=\"" + i + "\">Delete</button></div><div class=\"meta\">" + Date(x.time).toLocaleString() + (" &middot; " + esc(x.tags.join(", ")) if x.tags.length else "") + "</div>" + esc(T.stripKeydown(x.body).slice(0, 200)) + "</div>"
    $("#ml", c).innerHTML = f.messages.map(map_x_4).join("") if f.messages.length else "<p class=\"mute\">Nothing yet. Write a message in Publish!</p>"
    def dl(name, text, type):
        a = document.createElement("a")
        a.href = URL.createObjectURL(Blob([text], {"type": type}))
        a.download = name
        document.body.append(a)
        a.click()
        def later_3():
            URL.revokeObjectURL(a.href)
            a.remove()
        setTimeout(later_3, 400)
    def on_click_4(e):
        x = e.target.closest("[data-x]")
        d = e.target.closest("[data-del]")
        if d:
            f.messages.splice(+d.dataset.del, 1)
            show()
            return
        if not x:
            return
        f.routes = S.routes
        f.updated = Date().toISOString()
        if x.dataset.x == "tgms":
            dl("tgms.json", T.toJSON(f), "application/json")
        elif x.dataset.x == "rss":
            dl("feed.xml", T.toRSS(f), "application/rss+xml")
        elif x.dataset.x == "json":
            dl("feed.json", T.toJSONFeed(f), "application/json")
        elif x.dataset.x == "clear" and confirm("Delete every message in your feed?"):
            f.messages = []
            show()
    c.addEventListener("click", on_click_4)
def about(m):
    m.append(el("<div class=\"card about\"><h3>What is TGMS?</h3><p><b>Transformable Gamut Messaging Syndication.</b> A way to share news where the message is written once and the <i>destination</i> can change, like a gamut of colors a screen can show.</p><ul><li><b>Messages</b> are written in Keydown and kept in a plain JSON feed (<code>tgms.json</code>). The same feed can also be given out as RSS or JSON Feed, so any reader still works.</li><li><b>Routes</b> say where a message goes: a web address (a chat webhook), a Humidnotes note, a file, the clipboard or an email draft. Each route has its own <b>format</b> (Keydown, Markdown, HTML, plain text or a 280-character short version), <b>filters</b> (tags, words) and <b>template</b>.</li><li>Routes are <b>transformable</b> on both sides. A publisher can suggest a gamut inside the feed, and every subscriber changes it into their own: what arrives as a long article for one reader lands as a short note for another.</li><li>There is no account and no middleman. Feeds are files, and routes run in your browser.</li></ul><p class=\"mute\">The format is described in <code>tgms/SPEC.md</code>.</p></div>"))
def on_click_5(e):
    def each_p(p):
        return p.remove()
    document.querySelectorAll(".pop").forEach(each_p)
    p = document.createElement("div")
    p.className = "pop"
    r = e.currentTarget.getBoundingClientRect()
    p.style.cssText = "top:" + (r.bottom + 6) + "px;right:12px"
    def each_x(x):
        b = document.createElement("button")
        b.textContent = x.n
        def onclick_10():
            window.AppTheme.set(x.id)
            p.remove()
        b.onclick = onclick_10
        p.append(b)
    window.AppTheme.list.forEach(each_x)
    document.body.append(p)
    def later_4():
        def on_click_6():
            return p.remove()
        return document.addEventListener("click", on_click_6, {"once": True})
    setTimeout(later_4, 0)
$("#themebtn").addEventListener("click", on_click_5)
show()
