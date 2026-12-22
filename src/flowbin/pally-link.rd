# radix: js
# Flowbin + Pally (Unlicense / CC0): a "Design" page is a live Pally document inside a Flowbin page. Everyone who opens the page works in the same design
# at the same time (Pally's own live room does the syncing, with cursors and names), and the page remembers the link, so the design is always there.
# People who may edit the workspace get the edit link, everyone else (viewers and commenters) gets the view link.
def fn_root_n6ev(root):
    use strict
    FB = root.Flowbin
    if not FB or not FB.ui:
        return
    UI = FB.ui
    h = UI.h
    ico = UI.ico
    def C():
        return FB.cloud
    PALLY = "http://localhost:8787" if root.location and regex(r"^(localhost|127\.0\.0\.1)$", "").test(root.location.hostname) else "https://pally.radii-office.com"
    UI.PALLY = PALLY
    SIZES = [["Presentation", 1920, 1080, "sl"], ["Whiteboard (endless)", 20000, 20000, "wb"], ["Social post", 1080, 1080], ["Poster", 1080, 1350], ["A4 document", 1240, 1754], ["Blank 1280 x 720", 1280, 720]]
    def rid():
        return Math.random().toString(36).slice(2, 10)
    def docFor(name, w, h, kind):
        pg = {"id": "pg" + rid(), "w": w, "h": h, "bg": {"t": "solid", "c": "#1d1d22"} if kind == "wb" else {"t": "solid", "c": "#ffffff"}, "els": []}
        if kind == "wb":
            pg.wb = True
        if kind == "sl":
            pg.sl = True
        return {"name": name, "cur": 0, "pages": [pg]}
    # a pasted link (https://pally.radii-office.com/app.html#/d/ID.KEY  or  #/v/ID.KEY) -> { id, edit, view }
    def parse_pally_link(t):
        m = regex(r"#\/([dv])\/([a-f0-9]{16})\.([a-f0-9]{32})", "").exec(String(t or ""))
        if not m:
            return None
        return {"id": m[2], "edit": m[3], "view": None} if m[1] == "d" else {"id": m[2], "edit": None, "view": m[3]}
    UI.parsePallyLink = parse_pally_link
    def canEdit():
        return not C() or C().mode != "cloud" or C().role == "owner" or C().role == "editor"
    def urlOf(d, embed, edit):
        return PALLY + "/app.html" + ("?embed=1&name=" + encodeURIComponent(C() and C().user and C().user.display or "Guest") if embed else "") + "#/" + ("d/" + d.id + "." + d.edit if edit and d.edit else "v/" + d.id + "." + (d.view or d.edit))
    def copy(t):
        try:
            navigator.clipboard.writeText(t)
            UI.toast("Copied.")
        except Exception as e:
            UI.toast("Could not copy.", {"bad": True})
    # asks what kind of design, makes it in Pally (or reads a pasted link) and makes the page
    def new_design(parent, go):
        size = 0
        def map_s(s, i):
            return h("option", {"value": i, "text": s[0] + ("" if s[3] == "wb" else "  (" + s[1] + " x " + s[2] + ")")})
        sel = h("select", {"class": "sel", "aria-label": "Design size"}, SIZES.map(map_s))
        name = h("input", {"class": "inp", "placeholder": "Design name", "value": "Untitled design", "aria-label": "Design name", "maxlength": 60})
        link = h("input", {"class": "inp", "placeholder": "Or paste a Pally link to a design that already exists", "aria-label": "Pally link"})
        busy = h("p", {"class": "muted sm", "text": ""})
        def footer_2(close):
            async def onclick_2(e):
                btn = e.currentTarget
                btn.disabled = True
                busy.textContent = "Making it..."
                try:
                    d = UI.parsePallyLink(link.value)
                    if not d and link.value.trim():
                        raise Error("That does not look like a Pally link.")
                    if not d:
                        s = SIZES[+sel.value]
                        r = await fetch(PALLY + "/api/new", {"method": "POST", "headers": {"content-type": "application/json", "x-requested-with": "pally"}, "body": JSON.stringify({"doc": docFor(name.value.trim() or "Untitled design", s[1], s[2], s[3]), "IMG": {}})})
                        def on_error():
                            return {}
                        j = await r.json().catch(on_error)
                        if not r.ok or not j.id:
                            raise Error(j.error or "Pally could not start the design.")
                        d = {"id": j.id, "edit": j.edit, "view": j.view}
                    p = FB.createPage({"parent": parent, "title": name.value.trim() or "Untitled design", "icon": "palette", "type": "design", "design": d})
                    close()
                    go and go("#/p/" + p.id)
                except Exception as x:
                    busy.textContent = x.message or String(x)
                    btn.disabled = False
            return [h("button", {"class": "btn", "text": "Cancel", "onclick": close}), h("button", {"class": "btn pri", "text": "Create", "onclick": onclick_2})]
        UI.modal("New Pally design", h("div", {"class": "form"}, h("p", {"class": "mtext", "text": "A live Pally design inside this page. Everyone in the workspace can open it and work on it together."}), name, sel, link, busy), {"footer": footer_2})
    UI.newDesign = new_design
    # the page itself: a toolbar and the live design
    def design_page(p):
        d = p.design
        wrap = h("section", {"class": "dz"})
        if not d or not d.id:
            wrap.append(h("p", {"class": "muted pad", "text": "This design page has no Pally design yet."}))
            return wrap
        edit = canEdit() and not not d.edit
        frame = h("iframe", {"class": "dzf", "title": p.title + " (live Pally design)", "src": urlOf(d, True, edit), "allow": "clipboard-read; clipboard-write; fullscreen", "sandbox": "allow-scripts allow-same-origin allow-forms allow-popups allow-popups-to-escape-sandbox allow-downloads allow-modals", "referrerpolicy": "no-referrer-when-downgrade"})
        def onclick_3():
            return copy(urlOf(d, False, False))
        def onclick_4():
            return copy(urlOf(d, False, True))
        bar = h("div", {"class": "dzbar"}, ico("palette"), h("b", {"text": "Live Pally design"}), h("span", {"class": "tagc " + ("c-green" if edit else "c-gray"), "text": "You can edit" if edit else "View only"}), h("span", {"class": "grow"}), h("a", {"class": "btn sm", "href": urlOf(d, False, edit), "target": "_blank", "rel": "noopener"}, ico("globe"), "Open in Pally"), h("button", {"class": "btn sm", "onclick": onclick_3}, ico("link"), "Copy view link"), h("button", {"class": "btn sm", "onclick": onclick_4}, ico("link"), "Copy edit link") if edit else None)
        wrap.append(bar, frame, h("p", {"class": "muted sm", "text": "Changes are saved by Pally as you work, and everyone with this page open sees them live."}))
        return wrap
    UI.designPage = design_page
fn_root_n6ev(window if typeof(window) != "undefined" else globalThis)
