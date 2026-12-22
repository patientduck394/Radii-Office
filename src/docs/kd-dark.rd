# radix: js strict wrap
# Dark Keydown for the documentation: this is KdLite (the same loader Beta and Mintcode use). It loads the full Keydown engine, rewrites its styles so every
# fade to "transparent" becomes a fade to white (so chips and gels look right on a dark page), draws Keydown text as safe, inert DOM, and fixes text colors that
# would be hard to read on what is behind them.
# Keydown's own output already escapes raw HTML; this strips anything risky from it again, just in case.
loading = None
# ---------- see-through gradient stops turn white ----------
# Keydown's styles fade to "transparent", which reads as black on a dark page. Beta and Mintcode want those fades white, so every style
# sheet Keydown puts on the page is rewritten once: see-through gradient stops become white (the same rule the old local copy of Keydown had).
# Left alone: mask gradients, hard-edged px/em stops (dots, stripes, hatches) and glints that are already white.
CLEAR = [regex(r"\btransparent\b", "g"), regex(r"rgba?\(\s*[\d.]+[ ,]+[\d.]+[ ,]+[\d.]+[ ,/]+0(?:\.0+)?%?\s*\)", "g"), regex(r"#(?:[0-9a-fA-F]{3}0|[0-9a-fA-F]{6}00)(?![0-9a-fA-F])", "g"), regex(r"rgba?\(\s*from\s+(?:var\([^)]*\)|[^\s)]+)\s+r\s+g\s+b\s*\/\s*0(?:\.0+)?%?\s*\)", "g"), regex(r"color\(srgb\s+[\d.]+\s+[\d.]+\s+[\d.]+\s*\/\s*0(?:\.0+)?%?\s*\)", "g")]
UNIT = regex(r"\d(?:px|em|rem|vw|vh|ch|pt)\b", "")
COLOR_AT = regex(r"^\s*(#[0-9a-fA-F]{3,8}|rgba?\([^)]*\)|black)", "")
def parseColor(c):
    m = regex(r"^#([0-9a-fA-F]{3,8})$", "").exec(c)
    if m:
        h = m[1]
        if h.length == 3 or h.length == 4:
            def replace_x(x):
                return x + x
            h = h.replace(regex(r".", "g"), replace_x)
        return [parseInt(h.slice(0, 2), 16), parseInt(h.slice(2, 4), 16), parseInt(h.slice(4, 6), 16)]
    m = regex(r"^rgba?\(\s*([\d.]+)[ ,]+([\d.]+)[ ,]+([\d.]+)", "").exec(c)
    if m:
        return [+m[1], +m[2], +m[3]]
    return [0, 0, 0] if c == "black" else None
def splitTop(body):
    parts = []
    d = 0
    cur = ""
    for ch in body:
        d += (ch == "(") - (ch == ")")
        if ch == "," and d == 0:
            parts.push(cur)
            cur = ""
        else:
            cur += ch
    parts.push(cur)
    return parts
def colorEnd(t):
    m = regex(r"^(#[0-9a-fA-F]{3,8}|[a-zA-Z]+)", "").exec(t)
    if not m:
        return 0
    i = m[0].length
    if t[i] == "(":
        d = 0
        while i < t.length:
            d += (t[i] == "(") - (t[i] == ")")
            i += 1
            if d == 0:
                break
    return i
def isClear(x):
    w = x.trim().split(" ")[0]
    def any_rx(rx):
        rx.lastIndex = 0
        m = rx.exec(w)
        return m and m[0] == w
    return CLEAR.some(any_rx)
def whiten(css):
    GRAD = regex(r"(?:repeating-)?(?:linear|radial|conic)-gradient\(", "g")
    out = ""
    last = 0
    let m
    while (m := GRAD.exec(css)):
        a = m.index
        i = GRAD.lastIndex
        d = 1
        while i < css.length and d:
            d += (css[i] == "(") - (css[i] == ")")
            i += 1
        open = GRAD.lastIndex
        body = css.slice(open, i - 1)
        GRAD.lastIndex = i
        if css.slice(Math.max(css.lastIndexOf(";", a), css.lastIndexOf("{", a)), a).includes("mask"):
            continue
        # chips that were designed for a dark page already (Aero orb/glow chips, every Unique Style) are drawn exactly as they are
        rb = css.lastIndexOf("{", a)
        sel = css.slice(css.lastIndexOf("}", rb) + 1, rb)
        if regex(r"gel-aero|\.us-", "").test(sel):
            continue
        parts = splitTop(body)
        def keep_x(x):
            return COLOR_AT.test(x) and not isClear(x)
        def map_x(x):
            return parseColor(x.trim().slice(0, colorEnd(x.trim())))
        solid = parts.slice(1).filter(keep_x).map(map_x).filter(Boolean)
        def all_c(c):
            return c[0] >= 240 and c[1] >= 240 and c[2] >= 240
        if solid.length and solid.every(all_c):
            continue
        let changed = False
        def map_part(part):
            if UNIT.test(part):
                return part
            r = part
            for rx in CLEAR:
                def replace_2():
                    changed = True
                    return "#ffffff"
                r = r.replace(rx, replace_2)
            return r
        next = parts.map(map_part)
        if not changed:
            continue
        out += css.slice(last, open) + next.join(",") + ")"
        last = i
    return out + css.slice(last)
whitened = WeakSet()
def whitenSheet(el):
    if not el or el.localName != "style" or whitened.has(el):
        return
    whitened.add(el)
    t = el.textContent
    if t and t.indexOf("gradient") >= 0 and t.length > 2000:
        w = whiten(t)
        if w != t:
            el.textContent = w
try:
    def fn_list(list):
        def each_r(r):
            return r.addedNodes.forEach(whitenSheet)
        return list.forEach(each_r)
    MutationObserver(fn_list).observe(document.head, {"childList": True})
    document.head.querySelectorAll("style").forEach(whitenSheet)
except Exception as e:
    pass
def load():
    if window.Keydown:
        return Promise.resolve(window.Keydown)
    if loading:
        return loading
    def fn_ok(ok, no):
        window.__KeydownNoAuto = True
        # we draw things ourselves; do not let it scan the whole page
        s = document.createElement("script")
        s.src = window.KD_ENGINE_URL or "/Keydown.js?v=" + (window.DOCS_KD_V or "1")
        # the site's own copy of the full engine (a page on another address, like an exported Omicron app, sets KD_ENGINE_URL)
        def onload_2():
            return ok(window.Keydown) if window.Keydown else no(Error("Keydown did not start!"))
        s.onload = onload_2
        def onerror_2():
            loading = None
            no(Error("Could not load Keydown. Check your connection and try again!"))
        s.onerror = onerror_2
        document.head.append(s)
    loading = Promise(fn_ok)
    return loading
BAD = Set(["script", "iframe", "frame", "frameset", "object", "embed", "link", "meta", "style", "base", "form", "template", "noscript", "applet", "portal", "foreignobject", "audio", "video", "source", "track"])
URL_ATTRS = Set(["href", "src", "xlink:href", "action", "formaction", "poster", "data", "srcset"])
def okUrl(v):
    t = String(v).replace(regex(r"[\u0000- ]+", "g"), "")
    return not regex(r"^[a-z][a-z0-9+.-]*:", "i").test(t) or regex(r"^(https?:|mailto:|data:image\/(png|jpe?g|gif|webp);base64,)", "i").test(t)
def clean(node):
    for el in [*node.children]:
        tag = el.localName.toLowerCase()
        if BAD.has(tag) or tag == "input" and el.getAttribute("type") != "checkbox":
            el.remove()
            continue
        for a in [*el.attributes]:
            n = a.name.toLowerCase()
            if n.startsWith("on") or n == "srcdoc" or n == "formaction" or n == "contenteditable":
                el.removeAttribute(a.name)
            elif URL_ATTRS.has(n) and not okUrl(a.value):
                el.removeAttribute(a.name)
            elif n == "style" and regex("expression\\s*\\(|javascript:|@import|url\\s*\\(\\s*[\"']?\\s*(?!data:)", "i").test(a.value):
                el.removeAttribute(a.name)
        if tag == "a" and el.hasAttribute("href"):
            el.setAttribute("rel", "noopener noreferrer nofollow")
            if regex(r"^https?:", "i").test(el.getAttribute("href")):
                el.setAttribute("target", "_blank")
        if tag == "input":
            el.setAttribute("disabled", "")
        clean(el)
# ---------- adaptive text colors ----------
# Keydown chips and highlights have bright or dark backgrounds, but plain text inherits the page's text color (light on a dark page,
# dark on a light one). Wherever that makes the text hard to read, this picks dark or light text from what is behind it.
NUM = "([\\d.]+)"
RGB = RegExp("rgba?\\(\\s*" + NUM + "[ ,]+" + NUM + "[ ,]+" + NUM + "(?:[ ,/]+" + NUM + "(%?))?\\s*\\)", "g")
SRGB = RegExp("color\\(srgb\\s+" + NUM + "\\s+" + NUM + "\\s+" + NUM + "(?:\\s*/\\s*" + NUM + "(%?))?\\)", "g")
def colorsIn(str):
    out = []
    for m in str.matchAll(RGB):
        out.push([+m[1], +m[2], +m[3], 1 if m[4] == undefined else (+m[4] / 100 if m[5] else +m[4])])
    for m in str.matchAll(SRGB):
        out.push([+m[1] * 255, +m[2] * 255, +m[3] * 255, 1 if m[4] == undefined else (+m[4] / 100 if m[5] else +m[4])])
    return out
def lum(c):
    def f(v):
        v /= 255
        return v / 12.92 if v <= 0.03928 else Math.pow((v + 0.055) / 1.055, 2.4)
    return 0.2126 * f(c[0]) + 0.7152 * f(c[1]) + 0.0722 * f(c[2])
def over(top, under):
    a = top[3]
    return [top[0] * a + under[0] * (1 - a), top[1] * a + under[1] * (1 - a), top[2] * a + under[2] * (1 - a), 1]
# what an element paints behind its own text: its background color, with the average of its gradients on top
def layerOf(cs):
    bc = colorsIn(cs.backgroundColor)[0]
    # sparkles, dots and stripes are made with radial gradients on top of a main linear one, so the linear one says what the color is
    def gradients(str):
        found = []
        re = regex(r"(?:repeating-)?(linear|radial|conic)-gradient\(", "g")
        let m
        while (m := re.exec(str)):
            d = 1
            i = re.lastIndex
            while i < str.length and d:
                d += (str[i] == "(") - (str[i] == ")")
                i += 1
            found.push([m[1], str.slice(m.index, i)])
            re.lastIndex = i
        return found
    layers = gradients(cs.backgroundImage) if cs.backgroundImage and cs.backgroundImage != "none" else []
    def keep_g(g):
        return g[0] == "linear"
    def any_g(g):
        return g[0] == "linear"
    mainLayers = layers.filter(keep_g) if layers.some(any_g) else layers
    def map_g(g):
        return g[1]
    def keep_c(c):
        return c[3] > 0.02
    gs = colorsIn(mainLayers.map(map_g).join(",")).filter(keep_c)
    layer = bc if bc and bc[3] > 0 else None
    if gs.length:
        # the average of the gradient's colors, each counted by how solid it is
        def reduce_t(t, c):
            return t + c[3]
        w = gs.reduce(reduce_t, 0)
        def map_i(i):
            def reduce_t_2(t, c):
                return t + c[i] * c[3]
            return gs.reduce(reduce_t_2, 0) / w
        avg = [0, 1, 2].map(map_i)
        def any_c(c):
            return c[3] >= 0.95
        avg.push(1 if gs.some(any_c) else Math.min(1, w / gs.length))
        layer = over(avg, over(layer, [255, 255, 255, 1])) if layer else avg
    return layer
def contrast(a, b):
    x = lum(a)
    y = lum(b)
    return (Math.max(x, y) + 0.05) / (Math.min(x, y) + 0.05)
DARK = [15, 23, 42, 1]
LIGHT = [248, 250, 252, 1]
def adapt(root):
    def each_e(e):
        e.style.removeProperty("color")
        e.removeAttribute("data-kd-fix")
    root.querySelectorAll("[data-kd-fix]").forEach(each_e)
    page = colorsIn(getComputedStyle(document.body).backgroundColor)[0] or [255, 255, 255, 1]
    base = [page[0], page[1], page[2], 1] if page[3] else [255, 255, 255, 1]
    def backdrop(el):
        chain = []
        cfor let n = el; n and n != root.parentNode and n != document.body; n = n.parentElement:
            chain.unshift(n)
        c = base
        for n in chain:
            l = layerOf(getComputedStyle(n))
            if l:
                c = over(l, c)
        return c
    for el in root.querySelectorAll("*"):
        if el.closest(".kdx-block, .kdx-chip, .kdx-t-rainbow, .kdx-t-outline, .kdx-t-redact"):
            continue
        # Keydown Next blocks and effects pick their own colors
        hasText = False
        for n in el.childNodes:
            if n.nodeType == 3 and n.data.trim():
                hasText = True
                break
        if not hasText:
            continue
        fg = colorsIn(getComputedStyle(el).color)[0]
        if not fg:
            continue
        # named highlights whose fill cannot be measured: line styles let the page show behind the words, the others are pale
        pen = el.closest("mark.an-hl")
        bg = backdrop(pen.parentElement) if pen and regex(r"\ban-s-(ul|st|zz|br|gu|db)\b", "").test(pen.className) else ([255, 255, 255, 1] if pen and regex(r"\ban-s-(cb|bk|tr|bo|pk|fl|gm|hp)\b", "").test(pen.className) else backdrop(el))
        cs = getComputedStyle(el)
        size = parseFloat(cs.fontSize) or 16
        large = size >= 24 or size >= 18.66 and parseInt(cs.fontWeight, 10) >= 700
        if contrast(fg, bg) >= (3 if large else 4.5):
            continue
        best = DARK if contrast(DARK, bg) >= contrast(LIGHT, bg) else LIGHT
        el.style.setProperty("color", "rgb(" + best[0] + "," + best[1] + "," + best[2] + ")", "important")
        el.setAttribute("data-kd-fix", "")
# fix the colors again when the page changes between light and dark
def rescan():
    def each_e_2(e):
        try:
            adapt(e)
        except Exception as err:
            pass
    return document.querySelectorAll(".kd-out, .kdvisual").forEach(each_e_2)
try:
    def on_change():
        return setTimeout(rescan, 60)
    matchMedia("(prefers-color-scheme: dark)").addEventListener("change", on_change)
except Exception as e:
    pass
def on_kd_recolor():
    return setTimeout(rescan, 60)
window.addEventListener("kd-recolor", on_kd_recolor)
# for the live editor: look again a moment after the text changes
def watch(el):
    t = 0
    def fn():
        clearTimeout(t)
        def later():
            return adapt(el)
        t = setTimeout(later, 250)
    MutationObserver(fn).observe(el, {"childList": True, "subtree": True, "characterData": True})
# Keydown text in, a safe <div class="kd-out"> out. Waits for the engine to load first.
async def render(text):
    K = await load()
    doc = DOMParser().parseFromString("<!doctype html><body>" + K.render(String(text)), "text/html")
    clean(doc.body)
    out = document.createElement("div")
    out.className = "kd-out"
    out.append(*doc.body.childNodes)
    # Keydown Next: text effects like {rainbow}, and blocks like ::progress. It runs before the safety pass, which then strips anything risky it made (frames, sliders)
    try:
        if window.KeydownNext:
            window.KeydownNext.apply(out, {"editing": False})
            clean(out)
    except Exception as e:
        pass
    # colors need a real page to be worked out, so it is set up out of sight for a moment
    stage = document.createElement("div")
    stage.style.cssText = "position:absolute;left:-99999px;top:0;width:720px;visibility:hidden"
    document.body.append(stage)
    stage.append(out)
    try:
        adapt(out)
    except Exception as e:
        pass
    out.remove()
    stage.remove()
    return out
window.KdLite = {"load": load, "render": render, "clean": clean, "adapt": adapt, "watch": watch}
