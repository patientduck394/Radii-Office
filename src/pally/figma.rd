# radix: js strict wrap
# Pally Pro: the Figma-style tools. Auto layout, same size, components with instances, color styles, an Inspect panel with copy-able CSS, and Send to Flowbin.
# It sits on top of window.Palette (the data is plain: doc.pages[doc.cur].els). Uncopyright.
P = window.Palette
if not P:
    return
def fn_id(id):
    return document.getElementById(id)
$ = fn_id
def el(t, c, h):
    e = document.createElement(t)
    if c:
        e.className = c
    if h != None:
        e.innerHTML = h
    return e
def uid():
    return "f" + Math.random().toString(36).slice(2, 9)
def doc():
    return P.doc()
def pg():
    d = doc()
    return d.pages[d.cur]
def sels():
    ids = P.sel()
    def keep_e(e):
        return ids.indexOf(e.id) >= 0
    return pg().els.filter(keep_e)
def toast(m):
    t = el("div", "toast", m)
    document.body.appendChild(t)
    def later():
        t.remove()
    setTimeout(later, 2400)
def done():
    P.drawPage()
    def map_e(e):
        return e.id
    P.select(sels().map(map_e))
    P.commit()
def bbox(l):
    x1 = 1e9
    y1 = 1e9
    x2 = -1e9
    y2 = -1e9
    def each_e(e):
        x1 = Math.min(x1, e.x)
        y1 = Math.min(y1, e.y)
        x2 = Math.max(x2, e.x + e.w)
        y2 = Math.max(y2, e.y + e.h)
    l.forEach(each_e)
    return {"x": x1, "y": y1, "w": x2 - x1, "h": y2 - y1}
# ---------- Auto layout: stack the picked things in a row or a column ----------
def autoLayout(dir, gap, align):
    l = sels()
    if l.length < 2:
        toast("Pick two or more things for Auto layout!")
        return
    b = bbox(l)
    pos = b["x" if dir == "row" else "y"]
    def compare_a(a, c):
        return a.x - c.x if dir == "row" else a.y - c.y
    l.sort(compare_a)
    def each_e_2(e):
        if dir == "row":
            e.x = Math.round(pos)
            pos += e.w + gap
            if align == "start":
                e.y = b.y
            elif align == "end":
                e.y = b.y + b.h - e.h
            else:
                e.y = Math.round(b.y + (b.h - e.h) / 2)
        else:
            e.y = Math.round(pos)
            pos += e.h + gap
            if align == "start":
                e.x = b.x
            elif align == "end":
                e.x = b.x + b.w - e.w
            else:
                e.x = Math.round(b.x + (b.w - e.w) / 2)
    l.forEach(each_e_2)
    done()
    toast("Laid out in a " + dir + "!")
def same(what):
    l = sels()
    if l.length < 2:
        toast("Pick two or more things!")
        return
    f = l[0]
    def each_e_3(e):
        if what != "h":
            e.w = f.w
        if what != "w":
            e.h = f.h
    l.forEach(each_e_3)
    done()
def tidy():
    l = sels()
    if l.length < 3:
        toast("Pick three or more things to tidy up!")
        return
    b = bbox(l)
    wide = b.w >= b.h
    def reduce_s(s, e):
        return s + (e.w if wide else e.h)
    autoLayout("row" if wide else "column", Math.round(Math.max(0, ((b.w if wide else b.h) - l.reduce(reduce_s, 0)) / (l.length - 1))), "center")
# ---------- Components: one main copy, many instances that follow it ----------
def comps():
    d = doc()
    d.components = d.components or {}
    return d.components
def copyOf(e):
    return JSON.parse(JSON.stringify(e))
def makeComponent():
    l = sels()
    if not l.length:
        toast("Pick something to turn into a component!")
        return
    b = bbox(l)
    id = uid()
    name = "Component " + (Object.keys(comps()).length + 1)
    g = uid()
    def map_e_2(e):
        c = copyOf(e)
        c.x -= b.x
        c.y -= b.y
        del c.id
        del c.g
        return c
    comps()[id] = {"name": name, "w": b.w, "h": b.h, "els": l.map(map_e_2)}
    def each_e_4(e):
        e.cmp = id
        e.cmpMain = 1
        e.g = g
    l.forEach(each_e_4)
    done()
    toast(name + " is a component now! Add copies from the Components list!")
def place(id, at):
    c = comps()[id]
    if not c:
        return
    g = uid()
    made = []
    def each_s(s):
        e = copyOf(s)
        e.id = "e" + uid()
        e.x += at.x
        e.y += at.y
        e.cmp = id
        e.g = g
        pg().els.push(e)
        made.push(e.id)
    c.els.forEach(each_s)
    P.drawPage()
    P.select(made)
    P.commit()
def updateInstances():
    def keep_e_2(e):
        return e.cmpMain
    l = sels().filter(keep_e_2)
    if not l.length:
        toast("Pick the main component first!")
        return
    def keep_e_3(e):
        return e.cmp == id and e.cmpMain
    id = l[0].cmp
    b = bbox(pg().els.filter(keep_e_3))
    c = comps()[id]
    c.w = b.w
    c.h = b.h
    def keep_e_4(e):
        return e.cmp == id and e.cmpMain
    def map_e_3(e):
        k = copyOf(e)
        k.x -= b.x
        k.y -= b.y
        del k.id
        del k.g
        del k.cmpMain
        return k
    c.els = pg().els.filter(keep_e_4).map(map_e_3)
    # every instance: find its group, move to the origin of its first thing, rebuild
    groups = {}
    def each_e_5(e):
        if e.cmp == id and not e.cmpMain and e.g:
            (groups[e.g] := groups[e.g] or []).push(e)
    pg().els.forEach(each_e_5)
    n = 0
    def each_g(g):
        o = bbox(groups[g])
        def keep_e_5(e):
            return e.g != g
        pg().els = pg().els.filter(keep_e_5)
        def each_s_2(s):
            e = copyOf(s)
            e.id = "e" + uid()
            e.x += o.x
            e.y += o.y
            e.cmp = id
            e.g = g
            pg().els.push(e)
        c.els.forEach(each_s_2)
        n += 1
    Object.keys(groups).forEach(each_g)
    P.drawPage()
    P.commit()
    toast("Updated " + n + " " + ("copy" if n == 1 else "copies") + "!")
# ---------- Color styles ----------
def styles():
    d = doc()
    d.colorStyles = d.colorStyles or []
    return d.colorStyles
def applyStyle(c):
    def each_e_6(e):
        if e.type == "text":
            e.color = c
        elif e.type == "shape":
            e.fill = c
    sels().forEach(each_e_6)
    done()
def addStyleFromSel():
    e = sels()[0]
    c = e and (e.color if e.type == "text" else e.fill)
    if typeof(c) != "string":
        toast("Pick something with one plain color first!")
        return False
    if styles().indexOf(c) < 0:
        styles().push(c)
    return True
# ---------- Inspect (Dev mode): the picked thing as CSS ----------
def cssOf(e):
    o = ["width: " + Math.round(e.w) + "px;", "height: " + Math.round(e.h) + "px;", "left: " + Math.round(e.x) + "px;", "top: " + Math.round(e.y) + "px;"]
    if e.rot:
        o.push("transform: rotate(" + Math.round(e.rot) + "deg);")
    if e.opacity != None and e.opacity != 1:
        o.push("opacity: " + e.opacity + ";")
    if e.radius:
        o.push("border-radius: " + e.radius + "px;")
    f = e.color if e.type == "text" else e.fill
    if typeof(f) == "string":
        o.push(("color: " if e.type == "text" else "background: ") + f + ";")
    elif f and f.c1:
        o.push("background: " + PL.cssGrad(f, e.w, e.h) + ";")
    if e.type == "text":
        o.push("font-family: " + (e.font or "Inter") + ";")
        o.push("font-size: " + Math.round(e.size or 16) + "px;")
        if e.bold:
            o.push("font-weight: 700;")
        if e.align:
            o.push("text-align: " + e.align + ";")
    if e.sw and e.stroke:
        o.push("border: " + e.sw + "px solid " + e.stroke + ";")
    return o.join("\n")
# ---------- Send to Flowbin: a picture of the page goes into a new Flowbin page ----------
def toFlowbin(all):
    def map_2(_, i):
        return i
    d = doc()
    scale = 1
    imgs = []
    idxs = d.pages.map(map_2) if all else [d.cur]
    chain = Promise.resolve()
    def each_i(i):
        def then_2():
            def render_page_fn_k(k):
                return P.IMG()[k]
            return window.PL.renderPage(d.pages[i], scale, render_page_fn_k)
        def then_cv(cv):
            c2 = document.createElement("canvas")
            k = Math.min(1, 1100 / cv.width)
            c2.width = Math.round(cv.width * k)
            c2.height = Math.round(cv.height * k)
            c2.getContext("2d").drawImage(cv, 0, 0, c2.width, c2.height)
            imgs.push(c2.toDataURL("image/webp", 0.86))
        chain = chain.then(then_2).then(then_cv)
    idxs.forEach(each_i)
    def then_3():
        def map_u(u, i):
            return "![" + (d.name or "design") + (" " + (i + 1) if imgs.length > 1 else "") + "](" + u + ")"
        body = "# " + (d.name or "Pally design") + "\n\nMade in Pally.\n\n" + imgs.map(map_u).join("\n\n") + "\n"
        item = {"title": d.name or "Pally design", "body": body, "at": Date.now()}
        if location.hostname == "pally.radii-office.com":
            # another address: hand it over with a message once Flowbin says it is ready
            var w = window.open("https://flowbin.radii-office.com/app.html?from=pally", "_blank")
            if not w:
                toast("Allow pop-ups to open Flowbin!")
                return
            def fn_ev(ev):
                if ev.origin != "https://flowbin.radii-office.com" or not ev.data or ev.data.t != "flowbin-ready":
                    return
                window.removeEventListener("message", h)
                w.postMessage({"t": "pally-design", "item": item}, "https://flowbin.radii-office.com")
                toast("Sent to Flowbin!")
            var h = fn_ev
            window.addEventListener("message", h)
            def later_2():
                window.removeEventListener("message", h)
            setTimeout(later_2, 60000)
            return
        try:
            var q = JSON.parse(localStorage.getItem("pally_to_flowbin") or "[]")
            q.push(item)
            localStorage.setItem("pally_to_flowbin", JSON.stringify(q.slice(-5)))
        except Exception as e:
            toast("The browser would not hold the picture!")
            return
        toast("Sent! Opening Flowbin...")
        def later_3():
            window.open("../flowbin/app.html?from=pally", "_blank")
        setTimeout(later_3, 500)
    chain.then(then_3)
# ---------- the dock ----------
dock = el("div", "pro-dock")
dock.setAttribute("role", "toolbar")
reg = []
ICO = {"auto": "<path d=\"M4 6h16M4 12h10M4 18h16\"/>", "comp": "<path d=\"M12 3l4 4-4 4-4-4zM12 13l4 4-4 4-4-4zM3 12l4-4M21 12l-4-4\"/>", "style": "<circle cx=\"12\" cy=\"12\" r=\"8\"/><path d=\"M12 4v16\"/>", "code": "<path d=\"M8 8l-4 4 4 4M16 8l4 4-4 4M13 6l-2 12\"/>", "flow": "<path d=\"M4 5h16v14H4zM8 9h8M8 13h5\"/>"}
def btn(ic, label, fn):
    b = el("button", "pro-b", "<svg viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.8\" stroke-linecap=\"round\" stroke-linejoin=\"round\">" + ICO[ic] + "</svg><span>" + label + "</span>")
    b.type = "button"
    b.title = label
    b.setAttribute("aria-label", label)
    def on_click(e):
        e.stopPropagation()
        fn(b)
    b.addEventListener("click", on_click)
    dock.appendChild(b)
    reg.push({"label": label, "fn": fn})
    return b
pop = None
def closePop():
    if pop:
        var p = pop
        pop = None
        p.classList.add("out")
        def later_4():
            p.remove()
        setTimeout(later_4, 160)
def open(anchor, html, wire):
    closePop()
    p = el("div", "pro-pop", html)
    document.body.appendChild(p)
    r = anchor.getBoundingClientRect()
    pr = p.getBoundingClientRect()
    if anchor.closest and anchor.closest("#rail"):
        p.style.left = r.right + 12 + "px"
        p.style.transformOrigin = "left center"
        pop = p
        if wire:
            wire(p)
        # the popup is placed after its content is in (and again whenever the content grows), so it always sits fully on the screen
        def fn_2():
            if not p.isConnected:
                return
            h = p.offsetHeight
            p.style.top = Math.max(10, Math.min(innerHeight - h - 10, r.top - 6)) + "px"
        var fit = fn_2
        fit()
        if window.ResizeObserver:
            var ro = ResizeObserver(fit)
            ro.observe(p)
        def later_5():
            js(r"""document.addEventListener('pointerdown', function h(e) { if (pop && !pop.contains(e.target) && !(e.target.closest && e.target.closest('#rail'))) { closePop(); } if (!pop) document.removeEventListener('pointerdown', h, true); }, true);""")
        setTimeout(later_5, 0)
        return
    p.style.left = Math.max(10, Math.min(innerWidth - pr.width - 10, r.left + r.width / 2 - pr.width / 2)) + "px"
    if r.top > innerHeight * 0.55:
        p.style.top = Math.max(10, r.top - pr.height - 12) + "px"
        p.style.transformOrigin = "bottom center"
    else:
        p.style.top = r.bottom + 10 + "px"
    pop = p
    if wire:
        wire(p)
    def later_6():
        js(r"""document.addEventListener('pointerdown', function h(e) { if (pop && !pop.contains(e.target) && !dock.contains(e.target)) { closePop(); } if (!pop) document.removeEventListener('pointerdown', h, true); }, true);""")
    setTimeout(later_6, 0)
def btn_fn_a(a):
    def open_fn_p(p):
        def each_s_3(s):
            def on_click_2(e):
                b = e.target.closest("button")
                if not b:
                    return
                def each_x(x):
                    x.classList.toggle("on", x == b)
                s.querySelectorAll("button").forEach(each_x)
            s.addEventListener("click", on_click_2)
        p.querySelectorAll(".pro-seg").forEach(each_s_3)
        def fn_k(k):
            return p.querySelector("[data-k=" + k + "] .on").dataset.v
        v = fn_k
        def onclick_2():
            autoLayout(v("dir"), +p.querySelector("#pg").value or 0, v("al"))
            closePop()
        p.querySelector("#pgo").onclick = onclick_2
        def onclick_3():
            same("w")
        p.querySelector("#psw").onclick = onclick_3
        def onclick_4():
            same("h")
        p.querySelector("#psh").onclick = onclick_4
        def onclick_5():
            tidy()
            closePop()
        p.querySelector("#ptd").onclick = onclick_5
    open(a, "<h5>Auto layout</h5><div class=\"pro-seg\" data-k=\"dir\"><button class=\"on\" data-v=\"row\">Row</button><button data-v=\"column\">Column</button></div><label>Gap <input type=\"number\" value=\"16\" min=\"0\" id=\"pg\"></label><div class=\"pro-seg\" data-k=\"al\"><button data-v=\"start\">Start</button><button class=\"on\" data-v=\"center\">Center</button><button data-v=\"end\">End</button></div><button class=\"pro-go\" id=\"pgo\">Apply</button><div class=\"pro-row\"><button id=\"psw\">Same width</button><button id=\"psh\">Same height</button><button id=\"ptd\">Tidy up</button></div>", open_fn_p)
btn("auto", "Auto layout", btn_fn_a)
def btn_fn_a_2(a):
    c = comps()
    ks = Object.keys(c)
    def map_k(k):
        return "<button data-c=\"" + k + "\"><i></i>" + c[k].name.replace(regex(r"<", "g"), "&lt;") + "<small>" + Math.round(c[k].w) + " x " + Math.round(c[k].h) + "</small></button>"
    def open_fn_p_2(p):
        def onclick_6():
            makeComponent()
            closePop()
        p.querySelector("#pmk").onclick = onclick_6
        def onclick_7():
            updateInstances()
            closePop()
        p.querySelector("#pup").onclick = onclick_7
        def each_b(b):
            def onclick_8():
                d = doc()
                pgz = pg()
                place(b.dataset.c, {"x": Math.round(pgz.w / 2 - comps()[b.dataset.c].w / 2), "y": Math.round(pgz.h / 2 - comps()[b.dataset.c].h / 2)})
                closePop()
            b.onclick = onclick_8
        p.querySelectorAll("[data-c]").forEach(each_b)
    open(a, "<h5>Components</h5><div class=\"pro-row\"><button id=\"pmk\" class=\"pro-go\">Create from selection</button><button id=\"pup\">Update copies</button></div>" + ("<div class=\"pro-list\">" + ks.map(map_k).join("") + "</div>" if ks.length else "<p class=\"pro-none\">Pick things, then press Create. Every copy you add follows the main one when you press Update copies!</p>"), open_fn_p_2)
btn("comp", "Components", btn_fn_a_2)
def btn_fn_a_3(a):
    def draw(p):
        def map_c(c, i):
            return "<button data-i=\"" + i + "\" title=\"" + c + "\" style=\"--c:" + c + "\"></button>"
        p.innerHTML = "<h5>Color styles</h5><div class=\"pro-sw\">" + styles().map(map_c).join("") + "<button class=\"add\" title=\"Save the picked color\">+</button></div><p class=\"pro-none\">Press a swatch to paint the picked things. Right-click a swatch to remove it!</p>"
        def onclick_9():
            if addStyleFromSel():
                draw(p)
        p.querySelector(".add").onclick = onclick_9
        def each_b_2(b):
            def onclick_10():
                applyStyle(styles()[+b.dataset.i])
            b.onclick = onclick_10
            def oncontextmenu_2(e):
                e.preventDefault()
                styles().splice(+b.dataset.i, 1)
                P.commit()
                draw(p)
            b.oncontextmenu = oncontextmenu_2
        p.querySelectorAll("[data-i]").forEach(each_b_2)
    open(a, "", draw)
btn("style", "Styles", btn_fn_a_3)
def btn_fn_a_4(a):
    e = sels()[0]
    if not e:
        toast("Pick something to inspect!")
        return
    css = cssOf(e)
    def open_fn_p_3(p):
        def onclick_11():
            def then_4():
                toast("Copied the CSS!")
            def then_5():
                toast("The browser did not allow copying!")
            (navigator.clipboard.writeText(css) if navigator.clipboard else Promise.reject()).then(then_4, then_5)
        p.querySelector("#pcp").onclick = onclick_11
    open(a, "<h5>Inspect <small>" + e.type + "</small></h5><pre>" + css.replace(regex(r"<", "g"), "&lt;") + "</pre><button class=\"pro-go\" id=\"pcp\">Copy CSS</button>", open_fn_p_3)
btn("code", "Inspect", btn_fn_a_4)
def btn_fn_a_5(a):
    def open_fn_p_4(p):
        def onclick_12():
            closePop()
            toFlowbin(False)
        p.querySelector("#pf1").onclick = onclick_12
        def onclick_13():
            closePop()
            toFlowbin(True)
        p.querySelector("#pf2").onclick = onclick_13
    open(a, "<h5>Flowbin</h5><p class=\"pro-none\">Put a picture of your design on a new Flowbin page, ready for notes, tasks and sharing!</p><div class=\"pro-row\"><button class=\"pro-go\" id=\"pf1\">This page</button><button id=\"pf2\">All pages</button></div>", open_fn_p_4)
btn("flow", "Flowbin", btn_fn_a_5)
host = $("work")
if host:
    host.appendChild(dock)
def on_keydown(e):
    t = e.target
    if t and (regex(r"^(INPUT|TEXTAREA|SELECT)$", "").test(t.tagName) or t.isContentEditable):
        return
    if (e.ctrlKey or e.metaKey) and e.altKey and e.key.toLowerCase() == "k":
        e.preventDefault()
        makeComponent()
    if (e.ctrlKey or e.metaKey) and e.shiftKey and e.key.toLowerCase() == "a":
        e.preventDefault()
        autoLayout("row", 16, "center")
document.addEventListener("keydown", on_keydown)
window.PallyPro = {"place": place, "comps": comps, "reg": reg, "btn": btn, "open": open, "closePop": closePop, "sels": sels, "done": done, "toast": toast, "el": el, "uid": uid, "bbox": bbox, "autoLayout": autoLayout, "makeComponent": makeComponent, "cssOf": cssOf, "toFlowbin": toFlowbin}
