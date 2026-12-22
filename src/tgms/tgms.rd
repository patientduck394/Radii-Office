# radix: js
# TGMS: Transformable Gamut Messaging Syndication (Unlicense / CC0).
# A message is written once, in Keydown. A feed is a list of messages in plain JSON ("tgms": 1). The gamut is the set of ROUTES: each route says
# where a message goes (a webhook, a Humidnotes note, a file, the clipboard, an email draft), in which format (keydown, markdown, html, plain, short),
# through which filters (tags, words) and with which template. Routes are transformable: the publisher can suggest a gamut in the feed, and every
# subscriber edits, replaces or adds routes on their own side, so the same news can land somewhere different for each reader.
# This file has no page code: it makes ids, converts formats, filters, plans deliveries, and reads and writes feeds (TGMS JSON, JSON Feed, RSS, Atom).
def _cb4nyr_1(root):
    js("'use strict'")
    uid = lambda: Date.now().toString(36) + Math.random().toString(36).slice(2, 7)
    esc = lambda s: String(s).replace(regex("[&<>\"]", "g"), lambda c: {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c])
    KINDS = {"webhook": "Send to a web address", "humidnotes": "Save as a Humidnotes note", "download": "Download as a file", "clipboard": "Copy to the clipboard", "mailto": "Open an email draft", "feed": "Add to my own feed"}
    FORMATS = {"keydown": "Keydown", "markdown": "Markdown", "html": "HTML", "plain": "Plain text", "short": "Short (280 characters)"}
    def message(o):
        o = o or {}
        return {"id": o.id or uid(), "title": String(o.title or "").trim(), "body": String(o.body or ""), "tags": (o.tags or []).map(lambda t: String(t).trim().toLowerCase()).filter(Boolean), "time": o.time or new Date().toISOString(), "author": o.author or "", "link": o.link or ""}
    def route(o):
        o = o or {}
        return {"id": o.id or uid(), "name": o.name or "New route", "kind": o.kind if KINDS[o.kind] else "clipboard", "url": o.url or "", "format": o.format if FORMATS[o.format] else "plain", "template": o.template or "", "include": (o.include or []).filter(Boolean), "exclude": (o.exclude or []).filter(Boolean), "words": (o.words or []).filter(Boolean), "enabled": o.enabled != False}
    # ---------- formats ----------
    CHIP = regex("%[a-z]+\\.[A-Za-z0-9]+\\(([^)]*)\\)", "g")
    PEN = regex("#[A-Z]{1,2}\\.[a-z]+\\(([^)]*)\\)", "g")
    TAG = regex("#[A-Z]{1,2}#([^#\\n]*)#[#_~=\\]\\-]?", "g")
    def stripKeydown(t):
        return String(t).replace(regex("\\{import\\s+[^}]*\\}\\s*", "g"), "").replace(regex("::\\w+[^\\n]*\\n?", "g"), "").replace(CHIP, "$1").replace(PEN, "$1").replace(TAG, "$1").replace(regex("\\{\\/?[a-z]+[^}]*\\}", "gi"), "").replace(regex("^#{1,6}=?\\s+", "gm"), "").replace(regex("^-#\\s+", "gm"), "").replace(regex("^>\\s?", "gm"), "").replace(regex("\\*\\*([^*]+)\\*\\*", "g"), "$1").replace(regex("\\*([^*\\n]+)\\*", "g"), "$1").replace(regex("`([^`]+)`", "g"), "$1").replace(regex("^[*+]\\s+", "gm"), "- ").replace(regex("\\n{3,}", "g"), "\n\n").trim()
    def toMarkdown(t):
        return String(t).replace(regex("\\{import\\s+[^}]*\\}\\s*", "g"), "").replace(CHIP, "**$1**").replace(PEN, "**$1**").replace(TAG, "**$1**").replace(regex("^-#\\s+", "gm"), "_").replace(regex("\\{\\/?[a-z]+[^}]*\\}", "gi"), "").replace(regex("^[*]\\s+", "gm"), "- ").trim()
    def toHtml(t):
        lines = stripKeydown(toMarkdown(t).replace(regex("\\*\\*([^*]+)\\*\\*", "g"), "\u0001$1\u0002")).split("\n")
        out = ""
        list = False
        inl = lambda s: esc(s).replace(regex("\\u0001([^\\u0002]*)\\u0002", "g"), "<strong>$1</strong>")
        @arrow
        def _cb4nyr_2(l):
            if regex("^- ", "").test(l):
                if not list:
                    out += "<ul>"
                    list = True
                out += ("<li>" + inl(l.slice(2))) + "</li>"
            else:
                if list:
                    out += "</ul>"
                    list = False
                if l.trim():
                    out += ("<p>" + inl(l)) + "</p>"
        lines.forEach(_cb4nyr_2)
        return out + ("</ul>" if list else "")
    @arrow
    def _cb4nyr_3(m, max):
        max = max or 280
        link = (" " + m.link) if m.link else ""
        head = (m.title + ": ") if m.title else ""
        body = stripKeydown(m.body).replace(regex("\\s+", "g"), " ")
        room = (max - head.length) - link.length
        if body.length > room:
            body = body.slice(0, Math.max(0, room - 1)).replace(regex("\\s+\\S*$", ""), "") + "…"
        return ((head + body) + link).slice(0, max)
    short = _cb4nyr_3
    def render(m, r):
        let body
        f = r.format
        if f == "keydown":
            body = m.body
        elif f == "markdown":
            body = toMarkdown(m.body)
        elif f == "html":
            body = toHtml(m.body)
        elif f == "short":
            return short(m)
        else:
            body = stripKeydown(m.body)
        date = new Date(m.time).toISOString().slice(0, 10)
        if not r.template:
            return (((("<h2>" + esc(m.title)) + "</h2>") if m.title else "") + body) if (f == "html") else (((((("# " + m.title) + "\n\n") if ((f == "keydown") or (f == "markdown")) else (m.title + "\n\n")) if m.title else "") + body) + (("\n\n" + m.link) if m.link else ""))
        return r.template.replace(regex("\\{(title|body|link|tags|author|date)\\}", "g"), lambda x, k: {"title": m.title, "body": body, "link": m.link, "tags": m.tags.join(", "), "author": m.author, "date": date}[k] or "")
    # ---------- filters and planning ----------
    def matches(m, r):
        if not r.enabled:
            return False
        if r.include.length and (not r.include.some(lambda t: m.tags.indexOf(t.toLowerCase()) >= 0)):
            return False
        if r.exclude.some(lambda t: m.tags.indexOf(t.toLowerCase()) >= 0):
            return False
        if r.words.length:
            const hay = ((m.title + " ") + stripKeydown(m.body)).toLowerCase()
            if not r.words.some(lambda w: hay.indexOf(w.toLowerCase()) >= 0):
                return False
        return True
    # what would be delivered where, with every transformation already applied
    def plan(m, routes):
        return routes.map(route).filter(lambda r: matches(m, r)).map(lambda r: {"route": r, "text": render(m, r), "message": m})
    # ---------- feeds ----------
    def feed(o):
        o = o or {}
        return {"tgms": 1, "title": o.title or "My feed", "description": o.description or "", "link": o.link or "", "author": o.author or "", "updated": new Date().toISOString(), "routes": (o.routes or []).map(route), "messages": (o.messages or []).map(message)}
    toJSON = lambda f: JSON.stringify(f, None, 1)
    def toJSONFeed(f):
        return JSON.stringify({"version": "https://jsonfeed.org/version/1.1", "title": f.title, "description": f.description, "home_page_url": f.link or undefined, "items": f.messages.map(lambda m: {"id": m.id, "title": m.title, "content_html": toHtml(m.body), "content_text": stripKeydown(m.body), "url": m.link or undefined, "date_published": m.time, "tags": m.tags, "authors": [{"name": m.author}] if m.author else undefined})}, None, 1)
    def toRSS(f):
        return ((((((("<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<rss version=\"2.0\"><channel>\n<title>" + esc(f.title)) + "</title>\n<link>") + esc(f.link or "")) + "</link>\n<description>") + esc(f.description or f.title)) + "</description>\n") + f.messages.slice().reverse().map(lambda m: ((((((((((("<item><title>" + esc(m.title or short(m, 60))) + "</title>") + ((("<link>" + esc(m.link)) + "</link>") if m.link else "")) + "<guid isPermaLink=\"false\">") + esc(m.id)) + "</guid><pubDate>") + new Date(m.time).toUTCString()) + "</pubDate>") + m.tags.map(lambda t: ("<category>" + esc(t)) + "</category>").join("")) + "<description><![CDATA[") + toHtml(m.body).replace(regex("\\]\\]>", "g"), "]]&gt;")) + "]]></description></item>").join("\n")) + "\n</channel></rss>\n"
    def parseFeed(text, DOMParserCtor):
        t = String(text).trim()
        if t[0] == "{":
            const j = JSON.parse(t)
            if j.tgms:
                return feed(j)
            if j.version and regex("jsonfeed", "").test(j.version):
                return feed({"title": j.title, "description": j.description, "link": j.home_page_url, "messages": (j.items or []).map(lambda i: {"id": i.id, "title": i.title, "body": i.content_text or String(i.content_html or "").replace(regex("<[^>]+>", "g"), ""), "tags": i.tags, "time": i.date_published, "link": i.url, "author": (i.authors and i.authors[0]) and i.authors[0].name})})
            raise new Error("That JSON is not a TGMS or JSON Feed file")
        P = DOMParserCtor or (DOMParser if ((typeof(DOMParser)) != "undefined") else None)
        if not P:
            raise new Error("No XML reader here")
        @arrow
        def _cb4nyr_4(el, n):
            e = el.getElementsByTagName(n)[0]
            return e.textContent.trim() if e else ""
        x = new P().parseFromString(t, "text/xml")
        txt = _cb4nyr_4
        items = Array.from(x.getElementsByTagName("item")).concat(Array.from(x.getElementsByTagName("entry")))
        if ((not items.length) and (not x.getElementsByTagName("channel").length)) and (not x.getElementsByTagName("feed").length):
            raise new Error("That does not look like a feed")
        @arrow
        def _cb4nyr_5(i):
            l = i.getElementsByTagName("link")[0]
            return {"id": (txt(i, "guid") or txt(i, "id")) or undefined, "title": txt(i, "title"), "body": ((txt(i, "description") or txt(i, "summary")) or txt(i, "content")).replace(regex("<[^>]+>", "g"), " ").replace(regex("\\s+", "g"), " ").trim(), "time": new Date(((txt(i, "pubDate") or txt(i, "updated")) or txt(i, "published")) or Date.now()).toISOString(), "link": (l.getAttribute("href") or l.textContent.trim()) if l else "", "tags": Array.from(i.getElementsByTagName("category")).map(lambda c: c.textContent)}
        return feed({"title": txt(x.documentElement, "title"), "messages": items.map(_cb4nyr_5)})
    # merge fetched messages into what we already have, newest first, no repeats
    def merge(have, incoming):
        seen = new Set(have.map(lambda m: m.id))
        fresh = incoming.filter(lambda m: not seen.has(m.id))
        return {"all": have.concat(fresh).sort(lambda a, b: new Date(b.time) - new Date(a.time)), "fresh": fresh}
    root.TGMS = {"KINDS": KINDS, "FORMATS": FORMATS, "message": message, "route": route, "feed": feed, "plan": plan, "render": render, "matches": matches, "stripKeydown": stripKeydown, "toMarkdown": toMarkdown, "toHtml": toHtml, "short": short, "toJSON": toJSON, "toJSONFeed": toJSONFeed, "toRSS": toRSS, "parseFeed": parseFeed, "merge": merge, "uid": uid}
_cb4nyr_1(window if ((typeof(window)) != "undefined") else globalThis)
