# radix: js
# NextScript's runtime: it goes inside every finished website. It runs the translated program, draws the page from it, and draws again after anything happens. Uncopyright.
def nsrun_lu6q(program):
    use strict
    root = document.getElementById("ns")
    S = {}
    routes = {}
    current = "home"
    stack = []
    starts = []
    timers = []
    drawing = False
    counter = 0
    def make_fn_kind(kind, text):
        try:
            console.log(text)
            parent.postMessage({"ns": "log", "text": String(text)}, "*")
        except Exception as e:
            # alone
            pass
    B = window.WYRT.make(S, make_fn_kind)
    STORE = "ns:" + program.title + ":"
    def fn_e(e):
        d = document.createElement("div")
        d.className = "ns-error"
        d.textContent = "Problem: " + (e.message if e and e.message else e)
        root.prepend(d)
        try:
            parent.postMessage({"ns": "error", "text": d.textContent}, "*")
        except Exception as x:
            # alone
            pass
    showError = fn_e
    def fn_name(name, fallback):
        try:
            var v = localStorage.getItem(STORE + name)
            return fallback if v is null else JSON.parse(v)
        except Exception as e:
            return fallback
    load = fn_name
    def fn_2():
        def each_n(n):
            try:
                localStorage.setItem(STORE + n, JSON.stringify(S[n]))
            except Exception as e:
                # storage is off
                pass
        program.saved.forEach(each_n)
    keep = fn_2
    def fn_fn(fn):
        def then_2():
            B.__resetTicks()
            keep()
            draw()
        def on_error(e):
            B.__resetTicks()
            draw()
            showError(e)
        return Promise.resolve().then(fn).then(then_2).catch(on_error)
    act = fn_fn
    def fn_v(v):
        return "" if v == undefined or v is null else (v if typeof(v) == "string" else B.str(v))
    str = fn_v
    def fn_text(text):
        def replace_m(m, path):
            v = S
            def each_p(p):
                v = v if v is null or v == undefined else v[p]
            path.replace(regex(r"\[(\d+)\]", "g"), ".$1").split(".").forEach(each_p)
            return m if v == undefined else str(v)
        return text.replace(regex(r"\{([A-Za-z_]\w*(?:\.\w+|\[\d+\])*)\}", "g"), replace_m)
    fill = fn_text
    def fn_tag(tag, cls, kind):
        n = document.createElement(tag)
        def map_c(c):
            return "u-" + c.toLowerCase()
        n.className = ["c-" + kind].concat(cls.map(map_c)).join(" ")
        return n
    el = fn_tag
    def fn_n(n):
        stack[stack.length - 1].appendChild(n)
        return n
    add = fn_n
    def fn_name_2(name):
        if not routes[name]:
            return
        current = name
        try:
            location.hash = "" if name == "home" else name
        except Exception as e:
            # a sealed preview
            pass
        if not drawing:
            draw()
    go = fn_name_2
    def fn_u(u):
        return regex(r"^(https?:|mailto:|#|\.{0,2}\/|[\w-]+(\.[\w-]+)*(\/|$))", "i").test(u) and not regex(r"^\s*javascript:", "i").test(u)
    safeUrl = fn_u
    def keydown(n, text):
        frag = window.NWKd.render(text, program.keys)
        if frag:
            n.appendChild(frag)
        else:
            n.textContent = text
            def ready_fn():
                draw()
            window.NWKd.ready(ready_fn)
    B.__load = load
    def __route_2(name, fn):
        routes[name] = fn
    B.__route = __route_2
    def __start_2(fn):
        starts.push(fn)
    B.__start = __start_2
    def __every_2(ms, fn):
        timers.push([Math.max(50, ms), fn])
    B.__every = __every_2
    B.go = go
    def __open_2(kind, cls, args, kw):
        tag = {"header": "header", "footer": "footer", "nav": "nav", "list": "ul"}[kind] or "div"
        n = el(tag, cls, kind)
        if kind == "header":
            n.classList.add("nw-head")
        if kind == "footer":
            n.classList.add("nw-foot")
        if args.length:
            var h = document.createElement("div")
            h.className = "c-heading"
            h.textContent = str(args[0])
            n.appendChild(h)
        add(n)
        stack.push(n)
    B.__open = __open_2
    def __close_2():
        if stack.length > 1:
            stack.pop()
    B.__close = __close_2
    def __el_2(kind, cls, args, kw, handler, bind):
        first = str(args[0])
        var n
        id = "ns" + (++counter)
        if kind == "title" or kind == "heading":
            n = el("h1" if kind == "title" else "h2", cls, kind)
            n.textContent = first
        elif kind == "text" or kind == "badge" or kind == "quote" or kind == "item":
            n = el({"text": "p", "badge": "span", "quote": "blockquote", "item": "li"}[kind], cls, "text" if kind == "item" else kind)
            n.textContent = args.map(str).join(" ")
        elif kind == "code":
            n = el("pre", cls, "code")
            n.textContent = first
        elif kind == "button":
            n = el("button", cls, "button")
            n.type = "button"
            n.textContent = first
            if handler:
                def on_click():
                    act(handler)
                n.addEventListener("click", on_click)
        elif kind == "link":
            var to = str(args[0] if args[1] == undefined else args[1])
            n = el("a", cls, "link")
            n.textContent = first
            if safeUrl(to):
                n.href = to
            if to.charAt(0) == "#":
                def on_click_2(e):
                    e.preventDefault()
                    go(to.slice(1) or "home")
                n.addEventListener("click", on_click_2)
            else:
                n.target = "_blank"
                n.rel = "noopener noreferrer"
        elif kind == "image":
            n = el("img", cls, "image")
            if safeUrl(first) or regex(r"^data:image\/", "").test(first):
                n.src = first
            n.alt = str(args[1])
        elif kind == "divider":
            n = el("hr", cls, "divider")
        elif kind == "spacer":
            n = el("div", cls, "spacer")
        elif kind == "progress":
            n = el("progress", cls, "progress")
            n.max = 100 if args[1] == undefined else args[1]
            n.value = args[0] or 0
        elif kind == "keydown":
            n = el("div", cls, "keydown")
            keydown(n, fill(first) if kw.fill else first)
        elif kind == "checkbox":
            n = el("label", cls, "checkbox")
            var box = document.createElement("input")
            box.type = "checkbox"
            box.checked = not not S[bind]
            box.dataset.ns = id
            def on_change():
                S[bind] = box.checked
                def act_fn():
                    pass
                act(act_fn)
            box.addEventListener("change", on_change)
            n.appendChild(box)
            n.appendChild(document.createTextNode(first))
        else:
            n = el("textarea" if kind == "textarea" else ("select" if kind == "select" else "input"), cls, "slider" if kind == "slider" else kind)
            n.dataset.ns = id
            if kind == "select":
                def each_o(o):
                    op = document.createElement("option")
                    op.value = op.textContent = str(o)
                    n.appendChild(op)
                (args[0] or []).forEach(each_o)
            elif kind == "slider":
                n.type = "range"
                n.min = 0 if args[0] == undefined else args[0]
                n.max = 100 if args[1] == undefined else args[1]
            else:
                n.placeholder = first
            n.value = str(S[bind])
            def on():
                S[bind] = Number(n.value) if kind == "slider" else n.value
                keep()
                draw()
            n.addEventListener("change" if kind == "select" else "input", on)
        if kw.id:
            n.id = String(kw.id)
        add(n)
    B.__el = __el_2
    def draw():
        a = document.activeElement
        focus = a and a.dataset and a.dataset.ns
        from_ = None
        to = None
        y = window.scrollY
        try:
            from_ = a.selectionStart
            to = a.selectionEnd
        except Exception as e:
            # not a text box
            pass
        drawing = True
        counter = 0
        root.textContent = ""
        stack = [root]
        try:
            def fn_3():
                pass
            (routes[current] or routes.home or (fn_3))()
        except Exception as e:
            showError(e)
        drawing = False
        B.__resetTicks()
        if focus:
            var n = root.querySelector("[data-ns=\"" + focus + "\"]")
            if n:
                n.focus()
                try:
                    if from_ is not null:
                        n.setSelectionRange(from_, to)
                except Exception as e:
                    # none
                    pass
        window.scrollTo(0, y)
    make = Function("S", "B", "with(S){with(B){ return (async function () {" + program.js + "\n})(); }}")
    def then_3():
        h = ""
        try:
            h = location.hash.slice(1)
        except Exception as e:
            # sealed
            pass
        current = h if routes[h] else ("home" if routes.home else program.pages[0])
        draw()
        starts.forEach(act)
        def each_t(t):
            def every_2():
                act(t[1])
            setInterval(every_2, t[0])
        timers.forEach(each_t)
    make(S, B).then(then_3).catch(showError)
    def on_hashchange():
        h = location.hash.slice(1) or "home"
        if routes[h] and h != current:
            current = h
            draw()
    window.addEventListener("hashchange", on_hashchange)
window.NSRUN = nsrun_lu6q
