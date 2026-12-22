# radix: js
# NextScript's runtime: it goes inside every finished website. It runs the translated program, draws the page from it, and draws again after anything happens. Uncopyright.
def _cblu6q_1(program):
    js("'use strict'")
    root = document.getElementById("ns")
    S = {}
    routes = {}
    current = "home"
    stack = []
    starts = []
    timers = []
    drawing = False
    counter = 0
    def _cblu6q_2(kind, text):
        try:
            console.log(text)
            parent.postMessage({"ns": "log", "text": String(text)}, "*")
        except Exception as e:
            # alone
            pass
    B = window.WYRT.make(S, _cblu6q_2)
    STORE = ("ns:" + program.title) + ":"
    def _cblu6q_3(e):
        d = document.createElement("div")
        d.className = "ns-error"
        d.textContent = "Problem: " + (e.message if (e and e.message) else e)
        root.prepend(d)
        try:
            parent.postMessage({"ns": "error", "text": d.textContent}, "*")
        except Exception as x:
            # alone
            pass
    showError = _cblu6q_3
    def _cblu6q_4(name, fallback):
        try:
            var v = localStorage.getItem(STORE + name)
            return fallback if (v is null) else JSON.parse(v)
        except Exception as e:
            return fallback
    load = _cblu6q_4
    def _cblu6q_5():
        def _cblu6q_6(n):
            try:
                localStorage.setItem(STORE + n, JSON.stringify(S[n]))
            except Exception as e:
                # storage is off
                pass
        program.saved.forEach(_cblu6q_6)
    keep = _cblu6q_5
    def _cblu6q_7(fn):
        def _cblu6q_8():
            B.__resetTicks()
            keep()
            draw()
        def _cblu6q_9(e):
            B.__resetTicks()
            draw()
            showError(e)
        return Promise.resolve().then(fn).then(_cblu6q_8).catch(_cblu6q_9)
    act = _cblu6q_7
    def _cblu6q_10(v):
        return "" if ((v == undefined) or (v is null)) else (v if ((typeof(v)) == "string") else B.str(v))
    str = _cblu6q_10
    def _cblu6q_11(text):
        def _cblu6q_12(m, path):
            v = S
            def _cblu6q_13(p):
                v = v if ((v is null) or (v == undefined)) else v[p]
            path.replace(regex("\\[(\\d+)\\]", "g"), ".$1").split(".").forEach(_cblu6q_13)
            return m if (v == undefined) else str(v)
        return text.replace(regex("\\{([A-Za-z_]\\w*(?:\\.\\w+|\\[\\d+\\])*)\\}", "g"), _cblu6q_12)
    fill = _cblu6q_11
    def _cblu6q_14(tag, cls, kind):
        n = document.createElement(tag)
        def _cblu6q_15(c):
            return "u-" + c.toLowerCase()
        n.className = ["c-" + kind].concat(cls.map(_cblu6q_15)).join(" ")
        return n
    el = _cblu6q_14
    def _cblu6q_16(n):
        stack[stack.length - 1].appendChild(n)
        return n
    add = _cblu6q_16
    def _cblu6q_17(name):
        if not routes[name]:
            return
        current = name
        try:
            location.hash = "" if (name == "home") else name
        except Exception as e:
            # a sealed preview
            pass
        if not drawing:
            draw()
    go = _cblu6q_17
    def _cblu6q_18(u):
        return regex("^(https?:|mailto:|#|\\.{0,2}\\/|[\\w-]+(\\.[\\w-]+)*(\\/|$))", "i").test(u) and (not regex("^\\s*javascript:", "i").test(u))
    safeUrl = _cblu6q_18
    def keydown(n, text):
        frag = window.NWKd.render(text, program.keys)
        if frag:
            n.appendChild(frag)
        else:
            n.textContent = text
            def _cblu6q_19():
                draw()
            window.NWKd.ready(_cblu6q_19)
    B.__load = load
    def _cblu6q_20(name, fn):
        routes[name] = fn
    B.__route = _cblu6q_20
    def _cblu6q_21(fn):
        starts.push(fn)
    B.__start = _cblu6q_21
    def _cblu6q_22(ms, fn):
        timers.push([Math.max(50, ms), fn])
    B.__every = _cblu6q_22
    B.go = go
    def _cblu6q_23(kind, cls, args, kw):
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
    B.__open = _cblu6q_23
    def _cblu6q_24():
        if stack.length > 1:
            stack.pop()
    B.__close = _cblu6q_24
    def _cblu6q_25(kind, cls, args, kw, handler, bind):
        js(r"""var first = str(args[0]), n, id = 'ns' + (++counter);""")
        declare first, n, id
        if (kind == "title") or (kind == "heading"):
            n = el("h1" if (kind == "title") else "h2", cls, kind)
            n.textContent = first
        elif (((kind == "text") or (kind == "badge")) or (kind == "quote")) or (kind == "item"):
            n = el({"text": "p", "badge": "span", "quote": "blockquote", "item": "li"}[kind], cls, "text" if (kind == "item") else kind)
            n.textContent = args.map(str).join(" ")
        elif kind == "code":
            n = el("pre", cls, "code")
            n.textContent = first
        elif kind == "button":
            n = el("button", cls, "button")
            n.type = "button"
            n.textContent = first
            if handler:
                def _cblu6q_26():
                    act(handler)
                n.addEventListener("click", _cblu6q_26)
        elif kind == "link":
            var to = str(args[0] if (args[1] == undefined) else args[1])
            n = el("a", cls, "link")
            n.textContent = first
            if safeUrl(to):
                n.href = to
            if to.charAt(0) == "#":
                def _cblu6q_27(e):
                    e.preventDefault()
                    go(to.slice(1) or "home")
                n.addEventListener("click", _cblu6q_27)
            else:
                n.target = "_blank"
                n.rel = "noopener noreferrer"
        elif kind == "image":
            n = el("img", cls, "image")
            if safeUrl(first) or regex("^data:image\\/", "").test(first):
                n.src = first
            n.alt = str(args[1])
        elif kind == "divider":
            n = el("hr", cls, "divider")
        elif kind == "spacer":
            n = el("div", cls, "spacer")
        elif kind == "progress":
            n = el("progress", cls, "progress")
            n.max = 100 if (args[1] == undefined) else args[1]
            n.value = args[0] or 0
        elif kind == "keydown":
            n = el("div", cls, "keydown")
            keydown(n, fill(first) if kw.fill else first)
        elif kind == "checkbox":
            n = el("label", cls, "checkbox")
            var box = document.createElement("input")
            box.type = "checkbox"
            box.checked = not (not S[bind])
            box.dataset.ns = id
            def _cblu6q_28():
                S[bind] = box.checked
                def _cblu6q_29():
                    pass
                act(_cblu6q_29)
            box.addEventListener("change", _cblu6q_28)
            n.appendChild(box)
            n.appendChild(document.createTextNode(first))
        else:
            n = el("textarea" if (kind == "textarea") else ("select" if (kind == "select") else "input"), cls, "slider" if (kind == "slider") else kind)
            n.dataset.ns = id
            if kind == "select":
                def _cblu6q_30(o):
                    op = document.createElement("option")
                    op.value = op.textContent = str(o)
                    n.appendChild(op)
                (args[0] or []).forEach(_cblu6q_30)
            elif kind == "slider":
                n.type = "range"
                n.min = 0 if (args[0] == undefined) else args[0]
                n.max = 100 if (args[1] == undefined) else args[1]
            else:
                n.placeholder = first
            n.value = str(S[bind])
            def _cblu6q_31():
                S[bind] = Number(n.value) if (kind == "slider") else n.value
                keep()
                draw()
            n.addEventListener("change" if (kind == "select") else "input", _cblu6q_31)
        if kw.id:
            n.id = String(kw.id)
        add(n)
    B.__el = _cblu6q_25
    def draw():
        a = document.activeElement
        focus = (a and a.dataset) and a.dataset.ns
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
            def _cblu6q_32():
                pass
            def _cblu6q_33():
                pass
            ((routes[current] or routes.home) or (_cblu6q_33))()
        except Exception as e:
            showError(e)
        drawing = False
        B.__resetTicks()
        if focus:
            var n = root.querySelector(("[data-ns=\"" + focus) + "\"]")
            if n:
                n.focus()
                try:
                    if from_ is not null:
                        n.setSelectionRange(from_, to)
                except Exception as e:
                    # none
                    pass
        window.scrollTo(0, y)
    make = new Function("S", "B", ("with(S){with(B){ return (async function () {" + program.js) + "\n})(); }}")
    def _cblu6q_34():
        h = ""
        try:
            h = location.hash.slice(1)
        except Exception as e:
            # sealed
            pass
        current = h if routes[h] else ("home" if routes.home else program.pages[0])
        draw()
        starts.forEach(act)
        def _cblu6q_35(t):
            def _cblu6q_36():
                act(t[1])
            setInterval(_cblu6q_36, t[0])
        timers.forEach(_cblu6q_35)
    make(S, B).then(_cblu6q_34).catch(showError)
    def _cblu6q_37():
        h = location.hash.slice(1) or "home"
        if routes[h] and (h != current):
            current = h
            draw()
    window.addEventListener("hashchange", _cblu6q_37)
window.NSRUN = _cblu6q_1
