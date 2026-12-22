# radix: js wrap
# Humidnotes' own Keydown viewer: loads the Keydown engine, turns note text into safe page content, and puts a white layer behind see-through chip fades
# (Dark Keydown), so every chip reads well on every theme.
js("'use strict'")
engine = None
CLEAR = [regex("\\btransparent\\b", "g"), regex("rgba?\\(\\s*\\d+[ ,]+\\d+[ ,]+\\d+\\s*[ ,/]\\s*0(?:\\.0+)?%?\\s*\\)", "g"), regex("#[0-9a-fA-F]{6}00(?![0-9a-fA-F])", "g"), regex("#[0-9a-fA-F]{3}0(?![0-9a-fA-F])", "g")]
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
        if (c == ",") and (d == 0):
            out.push(cur)
            cur = ""
        else:
            cur += c
    out.push(cur)
    return out
def nearWhite(s):
    m = regex("^\\s*(?:#([0-9a-f]{6})|rgba?\\(\\s*(\\d+)[ ,]+(\\d+)[ ,]+(\\d+))", "i").exec(s)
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
    return ((r > 239) and (g > 239)) and (b > 239)
def whiten(css):
    re = regex("(?:repeating-)?(?:linear|radial|conic)-gradient\\(", "g")
    out = ""
    last = 0
    var m
    js(r"""while ((m = re.exec(css))) {
      var start = re.lastIndex, i = start, d = 1;
      while (i < css.length && d) { if (css[i] === '(') d++; else if (css[i] === ')') d--; i++; }
      var body = css.slice(start, i - 1); re.lastIndex = i;
      var decl = css.slice(Math.max(css.lastIndexOf(';', m.index), css.lastIndexOf('{', m.index)), m.index);
      if (/mask/.test(decl)) continue;
      var ps = split(body), isClear = function (p) { return CLEAR.some(function (rx) { rx.lastIndex = 0; var t = p.trim().split(' ')[0]; var x = rx.exec(t); return x && x[0] === t; }); };
      var solid = ps.slice(1).filter(function (p) { return /^\s*(#|rgb)/i.test(p) && !isClear(p); });
      if (solid.length && solid.every(nearWhite)) continue;
      var changed = false;
      var next = ps.map(function (p) { if (/\d(?:px|em|rem)\b/.test(p)) return p; var r = p; CLEAR.forEach(function (rx) { r = r.replace(rx, function () { changed = true; return '#ffffff'; }); }); return r; });
      if (!changed) continue;
      out += css.slice(last, start) + next.join(',') + ')'; last = i;
    }""")
    declare start, i, d, body, decl, ps, isClear, solid, changed, next
    return out + css.slice(last)
seen = new WeakSet()
def fixSheet(el):
    if ((not el) or (el.localName != "style")) or seen.has(el):
        return
    seen.add(el)
    t = el.textContent
    if (t and (t.length > 2000)) and (t.indexOf("gradient") > (-1)):
        var w = whiten(t)
        if w != t:
            el.textContent = w
try:
    def _cbto2w_1(l):
        def _cbto2w_2(r):
            r.addedNodes.forEach(fixSheet)
        l.forEach(_cbto2w_2)
    new MutationObserver(_cbto2w_1).observe(document.head, {"childList": True})
    document.head.querySelectorAll("style").forEach(fixSheet)
except Exception as e:
    # none
    pass
def load():
    if window.Keydown:
        return Promise.resolve(window.Keydown)
    if engine:
        return engine
    def _cbto2w_3(ok, no):
        window.__KeydownNoAuto = True
        s = document.createElement("script")
        s.src = window.HN_ENGINE or "/Keydown.js?v=20261222a"
        def _cbto2w_4():
            ok(window.Keydown) if window.Keydown else no(new Error("no engine"))
        s.onload = _cbto2w_4
        def _cbto2w_5():
            engine = None
            no(new Error("offline"))
        s.onerror = _cbto2w_5
        document.head.appendChild(s)
    engine = new Promise(_cbto2w_3)
    return engine
BAD = {"script": 1, "iframe": 1, "frame": 1, "object": 1, "embed": 1, "link": 1, "meta": 1, "style": 1, "base": 1, "form": 1, "template": 1, "noscript": 1, "audio": 1, "video": 1, "foreignobject": 1, "portal": 1, "applet": 1}
def safeUrl(v):
    t = String(v).replace(regex("[\\u0000- ]+", "g"), "")
    return (not regex("^[a-z][a-z0-9+.-]*:", "i").test(t)) or regex("^(https?:|mailto:|data:image\\/(png|jpe?g|gif|webp);base64,)", "i").test(t)
def scrub(root):
    def _cbto2w_6(el):
        if BAD[el.localName.toLowerCase()] or ((el.localName == "input") and (el.getAttribute("type") != "checkbox")):
            el.remove()
            return
        def _cbto2w_7(a):
            n = a.name.toLowerCase()
            if ((n.indexOf("on") == 0) or (regex("^(href|src|xlink:href|action|formaction|poster|data|srcset)$", "").test(n) and (not safeUrl(a.value)))) or ((n == "style") and regex("expression\\(|javascript:|url\\(", "i").test(a.value)):
                el.removeAttribute(a.name)
        Array.prototype.slice.call(el.attributes).forEach(_cbto2w_7)
        if el.localName == "a":
            el.setAttribute("target", "_blank")
            el.setAttribute("rel", "noopener noreferrer")
    Array.prototype.slice.call(root.querySelectorAll("*")).forEach(_cbto2w_6)
# text on a pale highlight or chip stays dark, and text on a dark one stays light
def toRgb(s):
    s = s or ""
    m = regex("color\\(\\s*srgb\\s+([\\d.]+)\\s+([\\d.]+)\\s+([\\d.]+)(?:\\s*\\/\\s*([\\d.]+%?))?\\s*\\)", "").exec(s)
    k = 1
    if m:
        k = 255
    else:
        m = regex("rgba?\\(\\s*([\\d.]+)[ ,]+([\\d.]+)[ ,]+([\\d.]+)(?:[ ,/]+([\\d.]+%?))?", "").exec(s)
    if not m:
        return None
    a = 1 if (m[4] == undefined) else ((parseFloat(m[4]) / 100) if (m[4].slice(-1) == "%") else (+m[4]))
    return [(+m[1]) * k, (+m[2]) * k, (+m[3]) * k, a]
def lumOf(c):
    def _cbto2w_8(v):
        v /= 255
        return (v / 12.9) if (v < 0.04) else Math.pow((v + 0.055) / 1.055, 2.4)
    f = c.slice(0, 3).map(_cbto2w_8)
    return ((0.2126 * f[0]) + (0.7152 * f[1])) + (0.0722 * f[2])
def ratio(a, b):
    x = lumOf(a)
    y = lumOf(b)
    return (Math.max(x, y) + 0.05) / (Math.min(x, y) + 0.05)
def layerOf(cs):
    bc = toRgb(cs.backgroundColor)
    found = []
    re = regex("(?:rgba?|color)\\([^)]*\\)", "g")
    bi = cs.backgroundImage or ""
    var m
    js(r"""while ((m = re.exec(bi))) { var c = toRgb(m[0]); if (c && c[3] > 0.3) found.push(c); }""")
    declare c
    if found.length:
        def _cbto2w_9(i):
            def _cbto2w_10(t, c):
                return t + c[i]
            return found.reduce(_cbto2w_10, 0) / found.length
        var avg = [0, 1, 2].map(_cbto2w_9)
        if bc and (bc[3] > 0.5):
            def _cbto2w_11(t, c):
                return t + c[3]
            var a = found.reduce(_cbto2w_11, 0) / found.length
            def _cbto2w_12(v, i):
                return (v * a) + (bc[i] * (1 - a))
            avg = avg.map(_cbto2w_12)
        return avg.concat([1])
    return bc if (bc and (bc[3] > 0.5)) else None
LINES = regex("an-s-(ul|st|dl|du|dt|zz|sq|ub|ob|dn|dx|hc|ink|tc|ci|rg|sb|ls|br|db|cb|bs|gu)(\\s|$)", "")
# chips painted with see-through colors get a white layer behind them, so they look the same on every theme
CHIPS = regex("(?:^|\\s)(?:[a-z-]*chip[a-z-]*|milk-gel|jelly-bub|prism-cap)(?:\\s|$)", "")
def whiteBehind(root):
    def _cbto2w_13(el):
        cn = el.className if ((typeof(el.className)) == "string") else ""
        if (not CHIPS.test(cn)) or regex("an-s-", "").test(cn):
            return
        cs = getComputedStyle(el)
        bc = toRgb(cs.backgroundColor)
        if ((cs.backgroundImage or "").indexOf("gradient") < 0) or (bc and (bc[3] > 0.5)):
            return
        el.style.setProperty("background-color", "#ffffff")
    Array.prototype.slice.call(root.querySelectorAll("*")).forEach(_cbto2w_13)
def fix(root):
    whiteBehind(root)
    page = toRgb(getComputedStyle(document.body).backgroundColor) or [0, 0, 0, 1]
    paper = toRgb(getComputedStyle(root.parentNode or document.body).backgroundColor)
    base = paper if (paper and (paper[3] > 0.5)) else page
    def _cbto2w_14(el):
        if el.closest and el.closest(".kdx"):
            return
        own = False
        cfor var i = 0; i < el.childNodes.length; i += 1:
            if (el.childNodes[i].nodeType == 3) and el.childNodes[i].data.trim():
                own = True
                break
        if not own:
            return
        el.style.removeProperty("color")
        bg = None
        cfor var n = el; n and (n != root.parentNode); n = n.parentElement:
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
        best = dark if (ratio(dark, bg) >= ratio(lite, bg)) else lite
        el.style.setProperty("color", ((((("rgb(" + best[0]) + ",") + best[1]) + ",") + best[2]) + ")", "important")
    Array.prototype.slice.call(root.querySelectorAll("*")).forEach(_cbto2w_14)
def _cbto2w_15():
    return load()
def _cbto2w_16(text):
    def _cbto2w_17(K):
        doc = new DOMParser().parseFromString("<!doctype html><body>" + K.render(String(text)), "text/html")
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
    return load().then(_cbto2w_17)
window.HNKeydown = {"fix": fix, "engine": _cbto2w_15, "render": _cbto2w_16}
