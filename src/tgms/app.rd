# radix: js wrap
# TGMS: publish once, route everywhere. Everything is stored in this browser.
js("'use strict'")
T = window.TGMS
$ = lambda s, r=document: r.querySelector(s)
KEY = "tgms-state"
esc = lambda s: String(s).replace(regex("[&<>\"]", "g"), lambda c: {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c])
@arrow
def _cba43l_1(m):
    t = document.createElement("div")
    t.className = "toast"
    t.textContent = m
    document.body.append(t)
    setTimeout(lambda: t.remove(), 2600)
toast = _cba43l_1
dflt = lambda: {"feed": T.feed({"title": "My news", "description": "News written with TGMS"}), "routes": [T.route({"name": "Copy as short text", "kind": "clipboard", "format": "short"}), T.route({"name": "Humidnotes inbox", "kind": "humidnotes", "format": "keydown"}), T.route({"name": "Download as Markdown", "kind": "download", "format": "markdown"})], "subs": [], "tab": "publish", "draft": {"title": "", "body": "", "tags": "", "link": ""}, "picks": {}}
let S
try:
    S = JSON.parse(localStorage.getItem(KEY) or "null")
except Exception as e:
    S = None
S = Object.assign(dflt(), S or {})
@arrow
def _cba43l_2():
    try:
        localStorage.setItem(KEY, JSON.stringify(S))
    except Exception as e:
        toast("Could not save: the browser is full")
save = _cba43l_2
# ---------- delivering a planned message ----------
async def deliver(p):
    r = p.route
    m = p.message
    text = p.text
    if r.kind == "clipboard":
        await navigator.clipboard.writeText(text)
        return "copied"
    if r.kind == "download":
        const ext = {"html": "html", "markdown": "md", "keydown": "kd", "plain": "txt", "short": "txt"}[r.format]
        const a = document.createElement("a")
        a.href = URL.createObjectURL(new Blob([text], {"type": "text/plain"}))
        a.download = (((m.title or "message").replace(regex("[^\\w\\- ]+", "g"), "").trim().replace(regex("\\s+", "g"), "-") or "message") + ".") + ext
        document.body.append(a)
        a.click()
        @arrow
        def _cba43l_3():
            URL.revokeObjectURL(a.href)
            a.remove()
        setTimeout(_cba43l_3, 400)
        return "downloaded"
    if r.kind == "mailto":
        location.href = (("mailto:?subject=" + encodeURIComponent(m.title or "News")) + "&body=") + encodeURIComponent(text)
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
        const now = Date.now()
        const uid = lambda: now.toString(36) + Math.random().toString(36).slice(2, 7)
        if (not d) or (not Array.isArray(d.notes)):
            d = {"v": 2, "notebooks": [], "notes": [], "ui": {"view": "all", "tag": "", "q": "", "sel": "", "mode": "split", "sort": "updated"}}
        let nb = d.notebooks.find(lambda b: b.name == "TGMS")
        if not nb:
            nb = {"id": uid(), "name": "TGMS", "color": "#ff9b3d"}
            d.notebooks.push(nb)
        d.notes.unshift({"id": uid(), "title": m.title or "Message", "body": text, "nb": nb.id, "tags": ["tgms"].concat(m.tags), "pinned": False, "created": now, "updated": now, "trashed": 0})
        localStorage.setItem("hn-data", JSON.stringify(d))
        return "saved in Humidnotes (notebook TGMS)"
    if r.kind == "webhook":
        if not regex("^https?:\\/\\/", "i").test(r.url):
            raise new Error("this route has no web address")
        const body = JSON.stringify({"content": text, "text": text, "title": m.title, "link": m.link, "tags": m.tags})
        try:
            const res = await fetch(r.url, {"method": "POST", "headers": {"content-type": "application/json"}, "body": body})
            return (("sent (" + res.status) + ")") if res.ok else ("the server answered " + res.status)
        except Exception as e:
            await fetch(r.url, {"method": "POST", "mode": "no-cors", "headers": {"content-type": "text/plain"}, "body": body})
            return "sent (the server does not allow answers, so I cannot confirm)"
    raise new Error("unknown kind")
async def deliverAll(plans):
    res = []
    for p in plans:
        try:
            res.push((p.route.name + ": ") + (await deliver(p)))
        except Exception as e:
            res.push((p.route.name + ": FAILED, ") + e.message)
    return res
# ---------- the tabs ----------
tabs = {"publish": publish, "gamut": gamut, "subs": subs, "feed": feed, "about": about}
def show():
    document.querySelectorAll("#tabs button").forEach(lambda b: b.classList.toggle("on", b.dataset.t == S.tab))
    m = $("#main")
    m.innerHTML = ""
    tabs[S.tab](m)
    save()
@arrow
def _cba43l_4(e):
    b = e.target.closest("[data-t]")
    if b:
        S.tab = b.dataset.t
        show()
$("#tabs").addEventListener("click", _cba43l_4)
@arrow
def _cba43l_5(html):
    d = document.createElement("div")
    d.innerHTML = html
    return d
el = _cba43l_5
def publish(m):
    dr = S.draft
    c = el("<div class=\"card\"><h3>Write a message</h3><label class=\"f\">Title</label><input type=\"text\" id=\"t\" maxlength=\"120\"><label class=\"f\">Message (Keydown works here)</label><textarea id=\"b\" placeholder=\"# Headline\n\nWhat happened, in your own words...\"></textarea><div class=\"grid2\"><div><label class=\"f\">Tags, separated by commas</label><input type=\"text\" id=\"g\" placeholder=\"news, release\"></div><div><label class=\"f\">Link (optional)</label><input type=\"text\" id=\"l\" placeholder=\"https://\"></div></div></div><div class=\"card\"><h3>Where should it go?</h3><div id=\"rs\"></div><p class=\"mute\">Each route changes the message to fit: its format, its template and its filters. Edit the routes in <b>My gamut</b>.</p></div><div class=\"row\"><button class=\"b go\" id=\"send\">Send to the chosen routes</button><button class=\"b\" id=\"prev\">Preview what each route gets</button></div><div id=\"res\"></div>")
    m.append(c)
    $("#t", c).value = dr.title
    $("#b", c).value = dr.body
    $("#g", c).value = dr.tags
    $("#l", c).value = dr.link
    @arrow
    def _cba43l_6():
        dr.title = $("#t", c).value
        dr.body = $("#b", c).value
        dr.tags = $("#g", c).value
        dr.link = $("#l", c).value
        save()
        return T.message({"title": dr.title, "body": dr.body, "tags": dr.tags.split(","), "link": dr.link, "author": S.feed.author})
    read = _cba43l_6
    ["#t", "#b", "#g", "#l"].forEach(lambda s: $(s, c).addEventListener("input", read))
    rs = $("#rs", c)
    rs.innerHTML = S.routes.map(lambda r: ((((((((("<label class=\"route\"><input type=\"checkbox\" data-r=\"" + r.id) + "\"") + (" checked" if ((S.picks[r.id] != False) and r.enabled) else "")) + "><span class=\"grow\"><b>") + esc(r.name)) + "</b> <span class=\"chip\">") + esc(T.KINDS[r.kind])) + "</span> <span class=\"chip\">") + esc(T.FORMATS[r.format])) + "</span></span></label>").join("") if S.routes.length else "<p class=\"mute\">No routes yet. Add some in My gamut!</p>"
    @arrow
    def _cba43l_7(e):
        i = e.target.closest("[data-r]")
        if i:
            S.picks[i.dataset.r] = i.checked
            save()
    rs.addEventListener("change", _cba43l_7)
    @arrow
    def _cba43l_9():
        @arrow
        def _cba43l_10(r):
            i = rs.querySelector(("[data-r=\"" + r.id) + "\"]")
            return i and i.checked
        return S.routes.filter(_cba43l_10)
    chosen = _cba43l_9
    @arrow
    def _cba43l_11():
        msg = read()
        plans = T.plan(msg, chosen())
        $("#res", c).innerHTML = ("<div class=\"card\"><h3>What each route receives</h3>" + (plans.map(lambda p: ((((("<div class=\"msg\"><b>" + esc(p.route.name)) + "</b> <span class=\"mute\">(") + esc(T.KINDS[p.route.kind])) + ")</span><pre class=\"pv\">") + esc(p.text)) + "</pre></div>").join("") if plans.length else "<p class=\"mute\">No route matches this message (check the filters).</p>")) + "</div>"
    $("#prev", c).onclick = _cba43l_11
    @arrow
    async def _cba43l_12():
        msg = read()
        if (not msg.title) and (not msg.body.trim()):
            return toast("Write something first")
        plans = T.plan(msg, chosen())
        if not plans.length:
            return toast("No route matches this message")
        S.feed.messages.unshift(msg)
        res = await deliverAll(plans)
        save()
        $("#res", c).innerHTML = ("<div class=\"card\"><h3>Sent</h3>" + res.map(lambda x: ("<div>" + esc(x)) + "</div>").join("")) + "<p class=\"mute\">The message was also added to My feed.</p></div>"
    $("#send", c).onclick = _cba43l_12
def routeForm(r, onSave):
    d = document.createElement("div")
    d.className = "card"
    d.innerHTML = ((("<div class=\"grid2\"><div><label class=\"f\">Name</label><input type=\"text\" data-k=\"name\"></div><div><label class=\"f\">Goes to</label><select data-k=\"kind\">" + Object.keys(T.KINDS).map(lambda k: ((("<option value=\"" + k) + "\">") + esc(T.KINDS[k])) + "</option>").join("")) + "</select></div><div><label class=\"f\">Format</label><select data-k=\"format\">") + Object.keys(T.FORMATS).map(lambda k: ((("<option value=\"" + k) + "\">") + esc(T.FORMATS[k])) + "</option>").join("")) + "</select></div><div><label class=\"f\">Web address (for web routes)</label><input type=\"text\" data-k=\"url\" placeholder=\"https://...\"></div><div><label class=\"f\">Only messages tagged (commas)</label><input type=\"text\" data-k=\"include\"></div><div><label class=\"f\">Never messages tagged (commas)</label><input type=\"text\" data-k=\"exclude\"></div><div><label class=\"f\">Only if it mentions (commas)</label><input type=\"text\" data-k=\"words\"></div><div><label class=\"f\">Template</label><input type=\"text\" data-k=\"template\" placeholder=\"{title} - {body} {link}\"></div></div><div class=\"row\"><button class=\"b go\" data-a=\"ok\">Save route</button><button class=\"b\" data-a=\"no\">Cancel</button></div>"
    @arrow
    def _cba43l_13(k, v):
        d.querySelector(("[data-k=" + k) + "]").value = v
    set = _cba43l_13
    set("name", r.name)
    set("kind", r.kind)
    set("format", r.format)
    set("url", r.url)
    set("include", r.include.join(", "))
    set("exclude", r.exclude.join(", "))
    set("words", r.words.join(", "))
    set("template", r.template)
    @arrow
    def _cba43l_14(e):
        a = e.target.closest("[data-a]")
        if not a:
            return
        if a.dataset.a == "no":
            return onSave(None)
        g = lambda k: d.querySelector(("[data-k=" + k) + "]").value
        list = lambda s: s.split(",").map(lambda x: x.trim()).filter(Boolean)
        onSave(T.route({"id": r.id, "name": g("name"), "kind": g("kind"), "format": g("format"), "url": g("url").trim(), "include": list(g("include")), "exclude": list(g("exclude")), "words": list(g("words")), "template": g("template"), "enabled": r.enabled}))
    d.addEventListener("click", _cba43l_14)
    return d
def routeList(routes, onChange, m):
    @arrow
    def _cba43l_15():
        m.innerHTML = ""
        @arrow
        def _cba43l_16(r, i):
            row = el(((((((((((("<div class=\"route\"><input type=\"checkbox\"" + (" checked" if r.enabled else "")) + " aria-label=\"Enabled\"><span class=\"grow\"><b>") + esc(r.name)) + "</b> <span class=\"chip\">") + esc(T.KINDS[r.kind])) + "</span> <span class=\"chip\">") + esc(T.FORMATS[r.format])) + "</span>") + (((" <span class=\"mute\">only: " + esc(r.include.join(", "))) + "</span>") if r.include.length else "")) + (((" <span class=\"mute\">never: " + esc(r.exclude.join(", "))) + "</span>") if r.exclude.length else "")) + ((("<div class=\"mute\">" + esc(r.url)) + "</div>") if r.url else "")) + "</span><button class=\"b\" data-a=\"edit\">Edit</button><button class=\"b warn\" data-a=\"del\">Delete</button></div>").firstChild
            @arrow
            def _cba43l_17(e):
                r.enabled = e.target.checked
                onChange()
            row.querySelector("input").onchange = _cba43l_17
            @arrow
            def _cba43l_18():
                @arrow
                def _cba43l_19(nr):
                    if nr:
                        routes[i] = nr
                    onChange()
                    draw()
                f = routeForm(r, _cba43l_19)
                row.replaceWith(f)
            row.querySelector("[data-a=edit]").onclick = _cba43l_18
            @arrow
            def _cba43l_20():
                routes.splice(i, 1)
                onChange()
                draw()
            row.querySelector("[data-a=del]").onclick = _cba43l_20
            m.append(row)
        routes.forEach(_cba43l_16)
        add = el("<div class=\"row\"><button class=\"b go\">Add a route</button></div>")
        @arrow
        def _cba43l_21():
            nr = T.route({"name": "New route"})
            @arrow
            def _cba43l_22(x):
                if x:
                    routes.push(x)
                    onChange()
                draw()
            f = routeForm(nr, _cba43l_22)
            add.replaceWith(f)
        add.querySelector("button").onclick = _cba43l_21
        m.append(add)
    draw = _cba43l_15
    draw()
def gamut(m):
    m.append(el("<div class=\"card\"><h3>My gamut</h3><p class=\"mute\">These are the places your own messages can go. Change them any time: the same message can become a short text for chat, a note for yourself and an HTML page for your site.</p><div id=\"rl\"></div></div>"))
    routeList(S.routes, save, $("#rl", m))
async def fetchSub(s):
    r = await fetch(s.url)
    if not r.ok:
        raise new Error("the server answered " + r.status)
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
    @arrow
    def _cba43l_23():
        sl = $("#sl", m)
        sl.innerHTML = "" if S.subs.length else "<p class=\"mute\">You are not following anything yet.</p>"
        @arrow
        def _cba43l_24(s, i):
            card = el(((((((((("<div class=\"card\"><div class=\"row\"><h3 style=\"margin:0;flex:1\">" + esc(s.title or s.url)) + "</h3><button class=\"b\" data-a=\"pull\">Check now</button><button class=\"b\" data-a=\"routes\">Where it goes</button><button class=\"b warn\" data-a=\"unf\">Unfollow</button></div><div class=\"mute\">") + esc(s.url or "imported file")) + " &middot; ") + s.messages.length) + " messages") + ((" &middot; checked " + new Date(s.last).toLocaleString()) if s.last else "")) + "</div><div data-box></div><div>") + s.messages.slice(0, 5).map(lambda x: (((((("<div class=\"msg\"><h4>" + esc(x.title or T.short(x, 60))) + "</h4><div class=\"meta\">") + new Date(x.time).toLocaleString()) + ((" &middot; " + esc(x.tags.join(", "))) if x.tags.length else "")) + "</div>") + esc(T.stripKeydown(x.body).slice(0, 220))) + "</div>").join("")) + "</div></div>").firstChild
            box = card.querySelector("[data-box]")
            @arrow
            async def _cba43l_25(e):
                a = e.target.closest("[data-a]")
                if not a:
                    return
                if a.dataset.a == "unf":
                    S.subs.splice(i, 1)
                    save()
                    draw()
                elif a.dataset.a == "pull":
                    try:
                        const fresh = await pullAndRoute(s)
                        toast((fresh + " new message") + ("" if (fresh == 1) else "s"))
                    except Exception as er:
                        toast("Could not check: " + er.message)
                    save()
                    draw()
                elif a.dataset.a == "routes":
                    box.innerHTML = (("<p class=\"mute\">New messages from this feed go to these routes (your own gamut for this feed)." + (((((" The publisher suggests " + s.suggested.length) + " route") + ("" if (s.suggested.length == 1) else "s")) + ".") if ((s.suggested and s.suggested.length) and (not s.routes.length)) else "")) + "</p><div data-rl></div>") + ("<button class=\"b\" data-a=\"use\">Use the publisher's suggestions</button>" if (s.suggested and s.suggested.length) else "")
                    routeList(s.routes, save, box.querySelector("[data-rl]"))
                    const u = box.querySelector("[data-a=use]")
                    if u:
                        @arrow
                        def _cba43l_26():
                            s.routes = s.suggested.map(lambda r: T.route(Object.assign({}, r, {"id": undefined, "kind": "clipboard" if (r.kind == "webhook") else r.kind})))
                            save()
                            draw()
                            toast("Copied the suggestions. Web routes became clipboard routes until you add your own address")
                        u.onclick = _cba43l_26
            card.addEventListener("click", _cba43l_25)
            sl.append(card)
        S.subs.forEach(_cba43l_24)
    draw = _cba43l_23
    async def pullAndRoute(s):
        fresh = await fetchSub(s)
        n = 0
        for msg in fresh:
            const plans = T.plan(msg, s.routes)
            if plans.length:
                await deliverAll(plans)
                n += 1
        return fresh.length
    @arrow
    async def _cba43l_27():
        u = $("#u", c).value.trim()
        if not regex("^https?:\\/\\/", "i").test(u):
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
    $("#add", c).onclick = _cba43l_27
    @arrow
    def _cba43l_28():
        i = document.createElement("input")
        i.type = "file"
        i.accept = ".json,.xml,.rss,.atom,.tgms"
        @arrow
        def _cba43l_29():
            f = i.files[0]
            if not f:
                return
            r = new FileReader()
            @arrow
            def _cba43l_30():
                try:
                    const fd = T.parseFeed(String(r.result))
                    S.subs.push({"id": T.uid(), "url": "", "title": fd.title or f.name, "messages": fd.messages, "routes": [], "suggested": fd.routes, "last": Date.now()})
                    save()
                    draw()
                    toast(("Imported " + fd.messages.length) + " messages")
                except Exception as e:
                    toast(e.message)
            r.onload = _cba43l_30
            r.readAsText(f)
        i.onchange = _cba43l_29
        i.click()
    $("#imp", c).onclick = _cba43l_28
    draw()
def feed(m):
    f = S.feed
    c = el(("<div class=\"card\"><h3>My feed</h3><div class=\"grid2\"><div><label class=\"f\">Feed name</label><input type=\"text\" id=\"n\"></div><div><label class=\"f\">Your name</label><input type=\"text\" id=\"a\"></div><div><label class=\"f\">Home page address</label><input type=\"text\" id=\"h\" placeholder=\"https://\"></div><div><label class=\"f\">About</label><input type=\"text\" id=\"d\"></div></div><p class=\"mute\">Your messages are saved in this browser. To publish, download a file and put it anywhere that serves files (your site, a repository, cloud storage). Readers follow its web address.</p><div class=\"row\"><button class=\"b go\" data-x=\"tgms\">Download tgms.json</button><button class=\"b\" data-x=\"rss\">Download feed.xml (RSS)</button><button class=\"b\" data-x=\"json\">Download feed.json (JSON Feed)</button><button class=\"b warn\" data-x=\"clear\">Clear all</button></div></div><div class=\"card\"><h3>" + f.messages.length) + " messages</h3><div id=\"ml\"></div></div>")
    m.append(c)
    @arrow
    def _cba43l_31(id, k):
        $(id, c).value = f[k] or ""
        @arrow
        def _cba43l_32(e):
            f[k] = e.target.value
            save()
        $(id, c).oninput = _cba43l_32
    bind = _cba43l_31
    bind("#n", "title")
    bind("#a", "author")
    bind("#h", "link")
    bind("#d", "description")
    $("#ml", c).innerHTML = f.messages.map(lambda x, i: (((((((("<div class=\"msg\"><div class=\"row\"><h4 style=\"flex:1;margin:0\">" + esc(x.title or T.short(x, 60))) + "</h4><button class=\"b warn\" data-del=\"") + i) + "\">Delete</button></div><div class=\"meta\">") + new Date(x.time).toLocaleString()) + ((" &middot; " + esc(x.tags.join(", "))) if x.tags.length else "")) + "</div>") + esc(T.stripKeydown(x.body).slice(0, 200))) + "</div>").join("") if f.messages.length else "<p class=\"mute\">Nothing yet. Write a message in Publish!</p>"
    @arrow
    def _cba43l_33(name, text, type):
        a = document.createElement("a")
        a.href = URL.createObjectURL(new Blob([text], {"type": type}))
        a.download = name
        document.body.append(a)
        a.click()
        @arrow
        def _cba43l_34():
            URL.revokeObjectURL(a.href)
            a.remove()
        setTimeout(_cba43l_34, 400)
    dl = _cba43l_33
    @arrow
    def _cba43l_35(e):
        x = e.target.closest("[data-x]")
        d = e.target.closest("[data-del]")
        if d:
            f.messages.splice(+d.dataset.del, 1)
            show()
            return
        if not x:
            return
        f.routes = S.routes
        f.updated = new Date().toISOString()
        if x.dataset.x == "tgms":
            dl("tgms.json", T.toJSON(f), "application/json")
        elif x.dataset.x == "rss":
            dl("feed.xml", T.toRSS(f), "application/rss+xml")
        elif x.dataset.x == "json":
            dl("feed.json", T.toJSONFeed(f), "application/json")
        elif (x.dataset.x == "clear") and confirm("Delete every message in your feed?"):
            f.messages = []
            show()
    c.addEventListener("click", _cba43l_35)
def about(m):
    m.append(el("<div class=\"card about\"><h3>What is TGMS?</h3><p><b>Transformable Gamut Messaging Syndication.</b> A way to share news where the message is written once and the <i>destination</i> can change, like a gamut of colors a screen can show.</p><ul><li><b>Messages</b> are written in Keydown and kept in a plain JSON feed (<code>tgms.json</code>). The same feed can also be given out as RSS or JSON Feed, so any reader still works.</li><li><b>Routes</b> say where a message goes: a web address (a chat webhook), a Humidnotes note, a file, the clipboard or an email draft. Each route has its own <b>format</b> (Keydown, Markdown, HTML, plain text or a 280-character short version), <b>filters</b> (tags, words) and <b>template</b>.</li><li>Routes are <b>transformable</b> on both sides. A publisher can suggest a gamut inside the feed, and every subscriber changes it into their own: what arrives as a long article for one reader lands as a short note for another.</li><li>There is no account and no middleman. Feeds are files, and routes run in your browser.</li></ul><p class=\"mute\">The format is described in <code>tgms/SPEC.md</code>.</p></div>"))
@arrow
def _cba43l_36(e):
    document.querySelectorAll(".pop").forEach(lambda p: p.remove())
    p = document.createElement("div")
    p.className = "pop"
    r = e.currentTarget.getBoundingClientRect()
    p.style.cssText = ("top:" + (r.bottom + 6)) + "px;right:12px"
    @arrow
    def _cba43l_37(x):
        b = document.createElement("button")
        b.textContent = x.n
        @arrow
        def _cba43l_38():
            window.AppTheme.set(x.id)
            p.remove()
        b.onclick = _cba43l_38
        p.append(b)
    window.AppTheme.list.forEach(_cba43l_37)
    document.body.append(p)
    setTimeout(lambda: document.addEventListener("click", lambda: p.remove(), {"once": True}), 0)
$("#themebtn").addEventListener("click", _cba43l_36)
show()
