# radix: js strict wrap
# Humidnotes' own Keydown viewer: loads the Keydown engine, turns note text into safe page content, and puts a white layer behind see-through chip fades
# (Dark Keydown), so every chip reads well on every theme.
engine = None
CLEAR = [regex(r"\btransparent\b", "g"), regex(r"rgba?\(\s*\d+[ ,]+\d+[ ,]+\d+\s*[ ,/]\s*0(?:\.0+)?%?\s*\)", "g"), regex(r"#[0-9a-fA-F]{6}00(?![0-9a-fA-F])", "g"), regex(r"#[0-9a-fA-F]{3}0(?![0-9a-fA-F])", "g")]
def split(body):
    out = []
    d = 0
    cur = ""
    cfor var i = 0; i < body.length; i += 1:
        var c = body[i]
        if c == "(":
            d += 1
        if c == ")":
            d -= 1
        if c == "," and d == 0:
            out.push(cur)
            cur = ""
        else:
            cur += c
    out.push(cur)
    return out
def nearWhite(s):
    m = regex(r"^\s*(?:#([0-9a-f]{6})|rgba?\(\s*(\d+)[ ,]+(\d+)[ ,]+(\d+))", "i").exec(s)
    if not m:
        return False
    var r
    var g
    var b
    if m[1]:
        r = parseInt(m[1].substr(0, 2), 16)
        g = parseInt(m[1].substr(2, 2), 16)
        b = parseInt(m[1].substr(4, 2), 16)
    else:
        r = +m[2]
        g = +m[3]
        b = +m[4]
    return r > 239 and g > 239 and b > 239
def whiten(css):
    re = regex(r"(?:repeating-)?(?:linear|radial|conic)-gradient\(", "g")
    out = ""
    last = 0
    var m
    while (m := re.exec(css)):
        var start = re.lastIndex
        var i = start
        var d = 1
        while i < css.length and d:
            if css[i] == "(":
                d += 1
            elif css[i] == ")":
                d -= 1
            i += 1
        var body = css.slice(start, i - 1)
        re.lastIndex = i
        var decl = css.slice(Math.max(css.lastIndexOf(";", m.index), css.lastIndexOf("{", m.index)), m.index)
        if regex(r"mask", "").test(decl):
            continue
        def fn_p(p):
            def any_rx(rx):
                rx.lastIndex = 0
                t = p.trim().split(" ")[0]
                x = rx.exec(t)
                return x and x[0] == t
            return CLEAR.some(any_rx)
        var ps = split(body)
        var isClear = fn_p
        def keep_p(p):
            return regex(r"^\s*(#|rgb)", "i").test(p) and not isClear(p)
        var solid = ps.slice(1).filter(keep_p)
        if solid.length and solid.every(nearWhite):
            continue
        var changed = False
        def map_p(p):
            if regex(r"\d(?:px|em|rem)\b", "").test(p):
                return p
            r = p
            def each_rx(rx):
                def replace_2():
                    changed = True
                    return "#ffffff"
                r = r.replace(rx, replace_2)
            CLEAR.forEach(each_rx)
            return r
        var next = ps.map(map_p)
        if not changed:
            continue
        out += css.slice(last, start) + next.join(",") + ")"
        last = i
    return out + css.slice(last)
seen = WeakSet()
def fixSheet(el):
    if not el or el.localName != "style" or seen.has(el):
        return
    seen.add(el)
    t = el.textContent
    if t and t.length > 2000 and t.indexOf("gradient") > -1:
        var w = whiten(t)
        if w != t:
            el.textContent = w
try:
    def fn_l(l):
        def each_r(r):
            r.addedNodes.forEach(fixSheet)
        l.forEach(each_r)
    MutationObserver(fn_l).observe(document.head, {"childList": True})
    document.head.querySelectorAll("style").forEach(fixSheet)
except Exception as e:
    # none
    pass
def load():
    if window.Keydown:
        return Promise.resolve(window.Keydown)
    if engine:
        return engine
    def fn_ok(ok, no):
        window.__KeydownNoAuto = True
        s = document.createElement("script")
        s.src = window.HN_ENGINE or "/Keydown.js?v=20261222a"
        def onload_2():
            ok(window.Keydown) if window.Keydown else no(Error("no engine"))
        s.onload = onload_2
        def onerror_2():
            engine = None
            no(Error("offline"))
        s.onerror = onerror_2
        document.head.appendChild(s)
    engine = Promise(fn_ok)
    return engine
BAD = {"script": 1, "iframe": 1, "frame": 1, "object": 1, "embed": 1, "link": 1, "meta": 1, "style": 1, "base": 1, "form": 1, "template": 1, "noscript": 1, "audio": 1, "video": 1, "foreignobject": 1, "portal": 1, "applet": 1}
def safeUrl(v):
    t = String(v).replace(regex(r"[\u0000- ]+", "g"), "")
    return not regex(r"^[a-z][a-z0-9+.-]*:", "i").test(t) or regex(r"^(https?:|mailto:|data:image\/(png|jpe?g|gif|webp);base64,)", "i").test(t)
def scrub(root):
    def each_el(el):
        if BAD[el.localName.toLowerCase()] or el.localName == "input" and el.getAttribute("type") != "checkbox":
            el.remove()
            return
        def each_a(a):
            n = a.name.toLowerCase()
            if n.indexOf("on") == 0 or regex(r"^(href|src|xlink:href|action|formaction|poster|data|srcset)$", "").test(n) and not safeUrl(a.value) or n == "style" and regex(r"expression\(|javascript:|url\(", "i").test(a.value):
                el.removeAttribute(a.name)
        Array.prototype.slice.call(el.attributes).forEach(each_a)
        if el.localName == "a":
            el.setAttribute("target", "_blank")
            el.setAttribute("rel", "noopener noreferrer")
    Array.prototype.slice.call(root.querySelectorAll("*")).forEach(each_el)
# text on a pale highlight or chip stays dark, and text on a dark one stays light
def toRgb(s):
    s = s or ""
    m = regex(r"color\(\s*srgb\s+([\d.]+)\s+([\d.]+)\s+([\d.]+)(?:\s*\/\s*([\d.]+%?))?\s*\)", "").exec(s)
    k = 1
    if m:
        k = 255
    else:
        m = regex(r"rgba?\(\s*([\d.]+)[ ,]+([\d.]+)[ ,]+([\d.]+)(?:[ ,/]+([\d.]+%?))?", "").exec(s)
    if not m:
        return None
    a = 1 if m[4] == undefined else (parseFloat(m[4]) / 100 if m[4].slice(-1) == "%" else +m[4])
    return [+m[1] * k, +m[2] * k, +m[3] * k, a]
def lumOf(c):
    def map_v(v):
        v /= 255
        return v / 12.9 if v < 0.04 else Math.pow((v + 0.055) / 1.055, 2.4)
    f = c.slice(0, 3).map(map_v)
    return 0.2126 * f[0] + 0.7152 * f[1] + 0.0722 * f[2]
def ratio(a, b):
    x = lumOf(a)
    y = lumOf(b)
    return (Math.max(x, y) + 0.05) / (Math.min(x, y) + 0.05)
def layerOf(cs):
    bc = toRgb(cs.backgroundColor)
    found = []
    re = regex(r"(?:rgba?|color)\([^)]*\)", "g")
    bi = cs.backgroundImage or ""
    var m
    while (m := re.exec(bi)):
        var c = toRgb(m[0])
        if c and c[3] > 0.3:
            found.push(c)
    if found.length:
        def map_i(i):
            def reduce_t(t, c):
                return t + c[i]
            return found.reduce(reduce_t, 0) / found.length
        var avg = [0, 1, 2].map(map_i)
        if bc and bc[3] > 0.5:
            def reduce_t_2(t, c):
                return t + c[3]
            var a = found.reduce(reduce_t_2, 0) / found.length
            def map_v_2(v, i):
                return v * a + bc[i] * (1 - a)
            avg = avg.map(map_v_2)
        return avg.concat([1])
    return bc if bc and bc[3] > 0.5 else None
LINES = regex(r"an-s-(ul|st|dl|du|dt|zz|sq|ub|ob|dn|dx|hc|ink|tc|ci|rg|sb|ls|br|db|cb|bs|gu)(\s|$)", "")
# chips painted with see-through colors get a white layer behind them, so they look the same on every theme
CHIPS = regex(r"(?:^|\s)(?:[a-z-]*chip[a-z-]*|milk-gel|jelly-bub|prism-cap)(?:\s|$)", "")
def whiteBehind(root):
    def each_el_2(el):
        cn = el.className if typeof(el.className) == "string" else ""
        if not CHIPS.test(cn) or regex(r"an-s-", "").test(cn):
            return
        cs = getComputedStyle(el)
        bc = toRgb(cs.backgroundColor)
        if (cs.backgroundImage or "").indexOf("gradient") < 0 or bc and bc[3] > 0.5:
            return
        el.style.setProperty("background-color", "#ffffff")
    Array.prototype.slice.call(root.querySelectorAll("*")).forEach(each_el_2)
def fix(root):
    whiteBehind(root)
    page = toRgb(getComputedStyle(document.body).backgroundColor) or [0, 0, 0, 1]
    paper = toRgb(getComputedStyle(root.parentNode or document.body).backgroundColor)
    base = paper if paper and paper[3] > 0.5 else page
    def each_el_3(el):
        if el.closest and el.closest(".kdx"):
            return
        own = False
        cfor var i = 0; i < el.childNodes.length; i += 1:
            if el.childNodes[i].nodeType == 3 and el.childNodes[i].data.trim():
                own = True
                break
        if not own:
            return
        el.style.removeProperty("color")
        bg = None
        cfor var n = el; n and n != root.parentNode; n = n.parentElement:
            if LINES.test(n.className or ""):
                continue
            var l = layerOf(getComputedStyle(n))
            if l:
                bg = l
                break
        bg = bg or base
        fg = toRgb(getComputedStyle(el).color)
        if not fg:
            return
        if ratio(fg, bg) >= 4.2:
            return
        dark = [14, 24, 32, 1]
        lite = [246, 249, 250, 1]
        best = dark if ratio(dark, bg) >= ratio(lite, bg) else lite
        el.style.setProperty("color", "rgb(" + best[0] + "," + best[1] + "," + best[2] + ")", "important")
    Array.prototype.slice.call(root.querySelectorAll("*")).forEach(each_el_3)
def engine_2():
    return load()
def render_2(text):
    def then_K(K):
        doc = DOMParser().parseFromString("<!doctype html><body>" + K.render(String(text)), "text/html")
        scrub(doc.body)
        box = document.createElement("div")
        box.className = "kd-out"
        while doc.body.firstChild:
            box.appendChild(doc.body.firstChild)
        # Keydown modules: {import int} at the top of a note turns on the interactive things (Humidnotes needs the import, there are no older notes to keep working)
        if window.KeydownNext:
            try:
                window.KeydownNext.strict = True
                window.KeydownNext.restore(box)
                window.KeydownNext.apply(box, {"editing": False})
            except Exception as e:
                # plain Keydown
                pass
        return box
    return load().then(then_K)
window.HNKeydown = {"fix": fix, "engine": engine_2, "render": render_2}
