# radix: js wrap
# Dark Keydown for the documentation: this is KdLite (the same loader Beta and Mintcode use). It loads the full Keydown engine, rewrites its styles so every
# fade to "transparent" becomes a fade to white (so chips and gels look right on a dark page), draws Keydown text as safe, inert DOM, and fixes text colors that
# would be hard to read on what is behind them.
# Keydown's own output already escapes raw HTML; this strips anything risky from it again, just in case.
js("'use strict'")
loading = None
# ---------- see-through gradient stops turn white ----------
# Keydown's styles fade to "transparent", which reads as black on a dark page. Beta and Mintcode want those fades white, so every style
# sheet Keydown puts on the page is rewritten once: see-through gradient stops become white (the same rule the old local copy of Keydown had).
# Left alone: mask gradients, hard-edged px/em stops (dots, stripes, hatches) and glints that are already white.
CLEAR = [regex("\\btransparent\\b", "g"), regex("rgba?\\(\\s*[\\d.]+[ ,]+[\\d.]+[ ,]+[\\d.]+[ ,/]+0(?:\\.0+)?%?\\s*\\)", "g"), regex("#(?:[0-9a-fA-F]{3}0|[0-9a-fA-F]{6}00)(?![0-9a-fA-F])", "g"), regex("rgba?\\(\\s*from\\s+(?:var\\([^)]*\\)|[^\\s)]+)\\s+r\\s+g\\s+b\\s*\\/\\s*0(?:\\.0+)?%?\\s*\\)", "g"), regex("color\\(srgb\\s+[\\d.]+\\s+[\\d.]+\\s+[\\d.]+\\s*\\/\\s*0(?:\\.0+)?%?\\s*\\)", "g")]
UNIT = regex("\\d(?:px|em|rem|vw|vh|ch|pt)\\b", "")
COLOR_AT = regex("^\\s*(#[0-9a-fA-F]{3,8}|rgba?\\([^)]*\\)|black)", "")
@arrow
def _cb8wqe_1(c):
    m = regex("^#([0-9a-fA-F]{3,8})$", "").exec(c)
    if m:
        let h = m[1]
        if (h.length == 3) or (h.length == 4):
            h = h.replace(regex(".", "g"), lambda x: x + x)
        return [parseInt(h.slice(0, 2), 16), parseInt(h.slice(2, 4), 16), parseInt(h.slice(4, 6), 16)]
    m = regex("^rgba?\\(\\s*([\\d.]+)[ ,]+([\\d.]+)[ ,]+([\\d.]+)", "").exec(c)
    if m:
        return [+m[1], +m[2], +m[3]]
    return [0, 0, 0] if (c == "black") else None
parseColor = _cb8wqe_1
@arrow
def _cb8wqe_2(body):
    parts = []
    d = 0
    cur = ""
    for ch in body:
        d += (ch == "(") - (ch == ")")
        if (ch == ",") and (d == 0):
            parts.push(cur)
            cur = ""
        else:
            cur += ch
    parts.push(cur)
    return parts
splitTop = _cb8wqe_2
@arrow
def _cb8wqe_3(t):
    m = regex("^(#[0-9a-fA-F]{3,8}|[a-zA-Z]+)", "").exec(t)
    if not m:
        return 0
    i = m[0].length
    if t[i] == "(":
        let d = 0
        while i < t.length:
            d += (t[i] == "(") - (t[i] == ")")
            i += 1
            if d == 0:
                break
    return i
colorEnd = _cb8wqe_3
@arrow
def _cb8wqe_4(x):
    w = x.trim().split(" ")[0]
    @arrow
    def _cb8wqe_5(rx):
        rx.lastIndex = 0
        m = rx.exec(w)
        return m and (m[0] == w)
    return CLEAR.some(_cb8wqe_5)
isClear = _cb8wqe_4
def whiten(css):
    GRAD = regex("(?:repeating-)?(?:linear|radial|conic)-gradient\\(", "g")
    out = ""
    last = 0
    let m
    js(r"""while ((m = GRAD.exec(css))) {
      const a = m.index;
      let i = GRAD.lastIndex, d = 1;
      while (i < css.length && d) { d += (css[i] === '(') - (css[i] === ')'); i++; }
      const open = GRAD.lastIndex, body = css.slice(open, i - 1);
      GRAD.lastIndex = i;
      if (css.slice(Math.max(css.lastIndexOf(';', a), css.lastIndexOf('{', a)), a).includes('mask')) continue;
      // chips that were designed for a dark page already (Aero orb/glow chips, every Unique Style) are drawn exactly as they are
      const rb = css.lastIndexOf('{', a), sel = css.slice(css.lastIndexOf('}', rb) + 1, rb);
      if (/gel-aero|\.us-/.test(sel)) continue;
      const parts = splitTop(body);
      const solid = parts.slice(1).filter((x) => COLOR_AT.test(x) && !isClear(x)).map((x) => parseColor(x.trim().slice(0, colorEnd(x.trim())))).filter(Boolean);
      if (solid.length && solid.every((c) => c[0] >= 240 && c[1] >= 240 && c[2] >= 240)) continue;
      let changed = false;
      const next = parts.map((part) => {
        if (UNIT.test(part)) return part;
        let r = part;
        for (const rx of CLEAR) r = r.replace(rx, () => { changed = true; return '#ffffff'; });
        return r;
      });
      if (!changed) continue;
      out += css.slice(last, open) + next.join(',') + ')';
      last = i;
    }""")
    return out + css.slice(last)
whitened = new WeakSet()
def whitenSheet(el):
    if ((not el) or (el.localName != "style")) or whitened.has(el):
        return
    whitened.add(el)
    t = el.textContent
    if (t and (t.indexOf("gradient") >= 0)) and (t.length > 2000):
        const w = whiten(t)
        if w != t:
            el.textContent = w
try:
    new MutationObserver(lambda list: list.forEach(lambda r: r.addedNodes.forEach(whitenSheet))).observe(document.head, {"childList": True})
    document.head.querySelectorAll("style").forEach(whitenSheet)
except Exception as e:
    pass
@arrow
def _cb8wqe_6():
    if window.Keydown:
        return Promise.resolve(window.Keydown)
    if loading:
        return loading
    @arrow
    def _cb8wqe_7(ok, no):
        window.__KeydownNoAuto = True
        # we draw things ourselves; do not let it scan the whole page
        s = document.createElement("script")
        s.src = window.KD_ENGINE_URL or ("/Keydown.js?v=" + (window.DOCS_KD_V or "1"))
        # the site's own copy of the full engine (a page on another address, like an exported Omicron app, sets KD_ENGINE_URL)
        s.onload = lambda: ok(window.Keydown) if window.Keydown else no(new Error("Keydown did not start!"))
        @arrow
        def _cb8wqe_8():
            loading = None
            no(new Error("Could not load Keydown. Check your connection and try again!"))
        s.onerror = _cb8wqe_8
        document.head.append(s)
    loading = new Promise(_cb8wqe_7)
    return loading
load = _cb8wqe_6
BAD = new Set(["script", "iframe", "frame", "frameset", "object", "embed", "link", "meta", "style", "base", "form", "template", "noscript", "applet", "portal", "foreignobject", "audio", "video", "source", "track"])
URL_ATTRS = new Set(["href", "src", "xlink:href", "action", "formaction", "poster", "data", "srcset"])
@arrow
def _cb8wqe_9(v):
    t = String(v).replace(regex("[\\u0000- ]+", "g"), "")
    return (not regex("^[a-z][a-z0-9+.-]*:", "i").test(t)) or regex("^(https?:|mailto:|data:image\\/(png|jpe?g|gif|webp);base64,)", "i").test(t)
okUrl = _cb8wqe_9
def clean(node):
    for el in [*node.children]:
        const tag = el.localName.toLowerCase()
        if BAD.has(tag) or ((tag == "input") and (el.getAttribute("type") != "checkbox")):
            el.remove()
            continue
        for a in [*el.attributes]:
            const n = a.name.toLowerCase()
            if ((n.startsWith("on") or (n == "srcdoc")) or (n == "formaction")) or (n == "contenteditable"):
                el.removeAttribute(a.name)
            elif URL_ATTRS.has(n) and (not okUrl(a.value)):
                el.removeAttribute(a.name)
            elif (n == "style") and regex("expression\\s*\\(|javascript:|@import|url\\s*\\(\\s*[\"']?\\s*(?!data:)", "i").test(a.value):
                el.removeAttribute(a.name)
        if (tag == "a") and el.hasAttribute("href"):
            el.setAttribute("rel", "noopener noreferrer nofollow")
            if regex("^https?:", "i").test(el.getAttribute("href")):
                el.setAttribute("target", "_blank")
        if tag == "input":
            el.setAttribute("disabled", "")
        clean(el)
# ---------- adaptive text colors ----------
# Keydown chips and highlights have bright or dark backgrounds, but plain text inherits the page's text color (light on a dark page,
# dark on a light one). Wherever that makes the text hard to read, this picks dark or light text from what is behind it.
NUM = "([\\d.]+)"
RGB = new RegExp(((((((("rgba?\\(\\s*" + NUM) + "[ ,]+") + NUM) + "[ ,]+") + NUM) + "(?:[ ,/]+") + NUM) + "(%?))?\\s*\\)", "g")
SRGB = new RegExp(((((((("color\\(srgb\\s+" + NUM) + "\\s+") + NUM) + "\\s+") + NUM) + "(?:\\s*/\\s*") + NUM) + "(%?))?\\)", "g")
@arrow
def _cb8wqe_10(str):
    out = []
    for m in str.matchAll(RGB):
        out.push([+m[1], +m[2], +m[3], 1 if (m[4] == undefined) else (((+m[4]) / 100) if m[5] else (+m[4]))])
    for m in str.matchAll(SRGB):
        out.push([(+m[1]) * 255, (+m[2]) * 255, (+m[3]) * 255, 1 if (m[4] == undefined) else (((+m[4]) / 100) if m[5] else (+m[4]))])
    return out
colorsIn = _cb8wqe_10
@arrow
def _cb8wqe_11(c):
    @arrow
    def _cb8wqe_12(v):
        v /= 255
        return (v / 12.92) if (v <= 0.03928) else Math.pow((v + 0.055) / 1.055, 2.4)
    f = _cb8wqe_12
    return ((0.2126 * f(c[0])) + (0.7152 * f(c[1]))) + (0.0722 * f(c[2]))
lum = _cb8wqe_11
@arrow
def _cb8wqe_13(top, under):
    a = top[3]
    return [(top[0] * a) + (under[0] * (1 - a)), (top[1] * a) + (under[1] * (1 - a)), (top[2] * a) + (under[2] * (1 - a)), 1]
over = _cb8wqe_13
# what an element paints behind its own text: its background color, with the average of its gradients on top
@arrow
def _cb8wqe_14(cs):
    bc = colorsIn(cs.backgroundColor)[0]
    # sparkles, dots and stripes are made with radial gradients on top of a main linear one, so the linear one says what the color is
    @arrow
    def _cb8wqe_15(str):
        found = []
        re = regex("(?:repeating-)?(linear|radial|conic)-gradient\\(", "g")
        let m
        js(r"""while ((m = re.exec(str))) {
        let d = 1, i = re.lastIndex;
        while (i < str.length && d) { d += (str[i] === '(') - (str[i] === ')'); i++; }
        found.push([m[1], str.slice(m.index, i)]);
        re.lastIndex = i;
      }""")
        return found
    gradients = _cb8wqe_15
    layers = gradients(cs.backgroundImage) if (cs.backgroundImage and (cs.backgroundImage != "none")) else []
    mainLayers = layers.filter(lambda g: g[0] == "linear") if layers.some(lambda g: g[0] == "linear") else layers
    gs = colorsIn(mainLayers.map(lambda g: g[1]).join(",")).filter(lambda c: c[3] > 0.02)
    layer = bc if (bc and (bc[3] > 0)) else None
    if gs.length:
        # the average of the gradient's colors, each counted by how solid it is
        const w = gs.reduce(lambda t, c: t + c[3], 0)
        const avg = [0, 1, 2].map(lambda i: gs.reduce(lambda t, c: t + (c[i] * c[3]), 0) / w)
        avg.push(1 if gs.some(lambda c: c[3] >= 0.95) else Math.min(1, w / gs.length))
        layer = over(avg, over(layer, [255, 255, 255, 1])) if layer else avg
    return layer
layerOf = _cb8wqe_14
@arrow
def _cb8wqe_16(a, b):
    x = lum(a)
    y = lum(b)
    return (Math.max(x, y) + 0.05) / (Math.min(x, y) + 0.05)
contrast = _cb8wqe_16
DARK = [15, 23, 42, 1]
LIGHT = [248, 250, 252, 1]
def adapt(root):
    @arrow
    def _cb8wqe_17(e):
        e.style.removeProperty("color")
        e.removeAttribute("data-kd-fix")
    root.querySelectorAll("[data-kd-fix]").forEach(_cb8wqe_17)
    page = colorsIn(getComputedStyle(document.body).backgroundColor)[0] or [255, 255, 255, 1]
    base = [page[0], page[1], page[2], 1] if page[3] else [255, 255, 255, 1]
    @arrow
    def _cb8wqe_18(el):
        chain = []
        cfor let n = el; (n and (n != root.parentNode)) and (n != document.body); n = n.parentElement:
            chain.unshift(n)
        c = base
        for n in chain:
            const l = layerOf(getComputedStyle(n))
            if l:
                c = over(l, c)
        return c
    backdrop = _cb8wqe_18
    for el in root.querySelectorAll("*"):
        if el.closest(".kdx-block, .kdx-chip, .kdx-t-rainbow, .kdx-t-outline, .kdx-t-redact"):
            continue
        # Keydown Next blocks and effects pick their own colors
        let hasText = False
        for n in el.childNodes:
            if (n.nodeType == 3) and n.data.trim():
                hasText = True
                break
        if not hasText:
            continue
        const fg = colorsIn(getComputedStyle(el).color)[0]
        if not fg:
            continue
        # named highlights whose fill cannot be measured: line styles let the page show behind the words, the others are pale
        const pen = el.closest("mark.an-hl")
        const bg = backdrop(pen.parentElement) if (pen and regex("\\ban-s-(ul|st|zz|br|gu|db)\\b", "").test(pen.className)) else ([255, 255, 255, 1] if (pen and regex("\\ban-s-(cb|bk|tr|bo|pk|fl|gm|hp)\\b", "").test(pen.className)) else backdrop(el))
        const cs = getComputedStyle(el)
        const size = parseFloat(cs.fontSize) or 16
        const large = (size >= 24) or ((size >= 18.66) and (parseInt(cs.fontWeight, 10) >= 700))
        if contrast(fg, bg) >= (3 if large else 4.5):
            continue
        const best = DARK if (contrast(DARK, bg) >= contrast(LIGHT, bg)) else LIGHT
        el.style.setProperty("color", ((((("rgb(" + best[0]) + ",") + best[1]) + ",") + best[2]) + ")", "important")
        el.setAttribute("data-kd-fix", "")
# fix the colors again when the page changes between light and dark
@arrow
def _cb8wqe_20():
    @arrow
    def _cb8wqe_21(e):
        try:
            adapt(e)
        except Exception as err:
            pass
    return document.querySelectorAll(".kd-out, .kdvisual").forEach(_cb8wqe_21)
rescan = _cb8wqe_20
try:
    matchMedia("(prefers-color-scheme: dark)").addEventListener("change", lambda: setTimeout(rescan, 60))
except Exception as e:
    pass
window.addEventListener("kd-recolor", lambda: setTimeout(rescan, 60))
# for the live editor: look again a moment after the text changes
def watch(el):
    t = 0
    @arrow
    def _cb8wqe_22():
        clearTimeout(t)
        t = setTimeout(lambda: adapt(el), 250)
    new MutationObserver(_cb8wqe_22).observe(el, {"childList": True, "subtree": True, "characterData": True})
# Keydown text in, a safe <div class="kd-out"> out. Waits for the engine to load first.
async def render(text):
    K = await load()
    doc = new DOMParser().parseFromString("<!doctype html><body>" + K.render(String(text)), "text/html")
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
