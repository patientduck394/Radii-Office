# radix: js wrap
# Keydown in Nextweb. The real Keydown engine (Keydown.js, loaded only when a page first needs it, because it is big) turns Keydown text into
# formatted pages, and this file makes that safe and adds custom styles:
#
# NWKd.render(text, styles) -> a clean piece of page, or null while the engine is still loading
# NWKd.ready(fn)            -> runs fn when the engine has loaded
# NWKd.sanitize(html)       -> only known tags, attributes and styles survive: no scripts, no handlers, no outside loads
#
# Custom styles are a LIST of { opener, closer, cls }. Text between an opener and a closer gets the class "u-<cls>", which your NWSS styles with
# ".cls:". They are applied before Keydown reads the text (so they win over built-in tags), never inside code, and longer openers go first.
# Keydown's own "@style" tags keep working too, because they are just part of Keydown. Uncopyright.
js("'use strict'")
js(r"""var NWKd = window.NWKd = {};""")
declare NWKd
state = "idle"
waiting = []
def _cb3zzm_1():
    return not (not (window.Keydown and window.Keydown.render))
NWKd.available = _cb3zzm_1
def _cb3zzm_2(cb):
    if NWKd.available():
        cb()
        return True
    waiting.push(cb)
    if state == "idle":
        state = "loading"
        var s = document.createElement("script")
        s.src = "https://radii-office.com/Keydown.js?v=20261222a"
        s.async = True
        def _cb3zzm_3():
            state = "ready" if NWKd.available() else "failed"
            def _cb3zzm_4(f):
                try:
                    f()
                except Exception as e:
                    # none
                    pass
            waiting.splice(0).forEach(_cb3zzm_4)
        s.onload = _cb3zzm_3
        def _cb3zzm_5():
            state = "failed"
        s.onerror = _cb3zzm_5
        document.head.appendChild(s)
    return False
NWKd.ready = _cb3zzm_2
def _cb3zzm_6():
    return state == "failed"
NWKd.failed = _cb3zzm_6
# ----- custom styles -----
CLS = regex("^[A-Za-z0-9_-]{1,30}$", "")
def _cb3zzm_7(s):
    # one { opener, closer, cls }, checked, or null
    if (not s) or ((typeof(s)) != "object"):
        return None
    open = String("" if (s.opener == None) else s.opener)
    close = String(open if ((s.closer == None) or (s.closer == "")) else s.closer)
    cls = String(s["class"] if (s.cls == None) else s.cls)
    if (((((not open) or (open.length > 12)) or (close.length > 12)) or regex("[\\n\\r-]", "").test(open + close)) or (not regex("\\S", "").test(open))) or (not CLS.test(cls)):
        return None
    return {"opener": open, "closer": close, "cls": cls.toLowerCase()}
NWKd.cleanStyle = _cb3zzm_7
def _cb3zzm_8(s):
    return s.replace(regex("[.*+?^${}()|[\\]\\\\\\/-]", "g"), "\\$&")
rx = _cb3zzm_8
def applyCustom(text, styles):
    keep = []
    def _cb3zzm_9(m):
        keep.push(m)
        return ("" + (keep.length - 1)) + ""
    t = text.replace(regex("```[\\s\\S]*?```|`[^`\\n]*`", "g"), _cb3zzm_9)
    def _cb3zzm_10(s, i):
        return {"s": s, "i": i}
    def _cb3zzm_11(a, b):
        return b.s.opener.length - a.s.opener.length
    def _cb3zzm_12(x):
        re = new RegExp((rx(x.s.opener) + "([^\\n]+?)") + rx(x.s.closer), "g")
        def _cb3zzm_13(m, inner):
            return ((("" + x.i) + "") + inner) + ""
        t = t.replace(re, _cb3zzm_13)
    styles.map(_cb3zzm_10).sort(_cb3zzm_11).forEach(_cb3zzm_12)
    def _cb3zzm_14(m, i):
        return keep[+i]
    return t.replace(regex("(\\d+)", "g"), _cb3zzm_14)
def marksToSpans(html, styles):
    def _cb3zzm_15(tag):
        return tag.replace(regex("\\d+|", "g"), "")
    html = html.replace(regex("<[^>]*>", "g"), _cb3zzm_15)
    # never inside a tag
    def _cb3zzm_16(m, i):
        return (("<span class=\"u-" + styles[+i].cls) + "\">") if styles[+i] else ""
    return html.replace(regex("(\\d+)", "g"), _cb3zzm_16).replace(regex("", "g"), "</span>")
# ----- the sanitizer -----
HTML = "a abbr b blockquote br caption cite code col colgroup dd del details div dl dt em figcaption figure h1 h2 h3 h4 h5 h6 hr i img ins kbd li mark ol p pre q s samp small span strike strong sub summary sup table tbody td tfoot th thead time tr u ul var wbr".split(" ")
SVG = "svg g path circle ellipse line polyline polygon rect defs lineargradient radialgradient stop clippath mask text tspan title desc filter fegaussianblur feoffset feflood fecomposite femerge femergenode feblend fecolormatrix".split(" ")
ALLOW = {}
def _cb3zzm_17(t):
    ALLOW[t] = 1
HTML.concat(SVG).forEach(_cb3zzm_17)
DROP = {"script": 1, "style": 1, "iframe": 1, "frame": 1, "object": 1, "embed": 1, "link": 1, "meta": 1, "base": 1, "form": 1, "input": 1, "button": 1, "textarea": 1, "select": 1, "option": 1, "noscript": 1, "template": 1, "audio": 1, "video": 1, "source": 1, "canvas": 1, "applet": 1, "foreignobject": 1, "use": 1, "image": 1, "animate": 1, "set": 1, "animatetransform": 1}
PLAIN = regex("^(class|title|lang|dir|alt|colspan|rowspan|align|open|start|datetime|role|spellcheck|width|height|viewbox|d|fill|stroke|stroke-width|stroke-linecap|stroke-linejoin|stroke-dasharray|opacity|fill-opacity|stroke-opacity|fill-rule|cx|cy|r|rx|ry|x|y|x1|y1|x2|y2|points|transform|offset|stop-color|stop-opacity|gradientunits|gradienttransform|clip-path|mask|filter|stddeviation|dx|dy|in|in2|result|mode|operator|flood-color|flood-opacity|values|type|font-size|font-weight|text-anchor|dominant-baseline|preserveaspectratio|xmlns|id)$", "")
def cleanStyle(v):
    def _cb3zzm_18(d):
        d = d.toLowerCase()
        if not d.trim():
            return False
        if regex("url\\s*\\(|expression|javascript:|behavior|binding|@import|\\\\", "").test(d):
            return False
        if regex("position\\s*:\\s*(fixed|sticky)", "").test(d):
            return False
        z = regex("z-index\\s*:\\s*(-?\\d+)", "").exec(d)
        if z and (Math.abs(+z[1]) > 100):
            return False
        return True
    return String(v).split(";").filter(_cb3zzm_18).join(";")
def walk(node):
    def _cb3zzm_19(c):
        if c.nodeType == 3:
            return
        if c.nodeType != 1:
            node.removeChild(c)
            return
        tag = c.localName.toLowerCase()
        if DROP[tag]:
            node.removeChild(c)
            return
        walk(c)
        if not ALLOW[tag]:
            while c.firstChild:
                node.insertBefore(c.firstChild, c)
            node.removeChild(c)
            return
        def _cb3zzm_20(a):
            n = a.name.toLowerCase()
            v = a.value
            if n == "style":
                var st = cleanStyle(v)
                if st:
                    c.setAttribute("style", st)
                else:
                    c.removeAttribute("style")
                return
            if (n == "href") and (tag == "a"):
                if not regex("^(https?:|mailto:|nextweb:|#)", "i").test(v.trim()):
                    c.removeAttribute("href")
                return
            if (n == "src") and (tag == "img"):
                if not regex("^(https:\\/\\/|data:image\\/(png|jpe?g|gif|webp);base64,)", "i").test(v.trim()):
                    c.removeAttribute("src")
                return
            if (n == "target") or (n == "rel"):
                return
            if regex("^(data|aria)-[\\w-]+$", "").test(n):
                return
            if PLAIN.test(n):
                if regex("url\\s*\\(", "i").test(v) and (not regex("^url\\(#[\\w-]+\\)$", "").test(v.trim())):
                    c.removeAttribute(a.name)
                if regex("javascript:", "i").test(v):
                    c.removeAttribute(a.name)
                return
            c.removeAttribute(a.name)
        Array.prototype.slice.call(c.attributes).forEach(_cb3zzm_20)
        if tag == "a":
            if c.hasAttribute("href") and (not regex("^(#|nextweb:)", "i").test(c.getAttribute("href"))):
                c.setAttribute("target", "_blank")
                c.setAttribute("rel", "noopener noreferrer")
            else:
                c.removeAttribute("target")
                c.removeAttribute("rel")
        if tag == "img":
            c.setAttribute("loading", "lazy")
            c.setAttribute("referrerpolicy", "no-referrer")
    Array.prototype.slice.call(node.childNodes).forEach(_cb3zzm_19)
def _cb3zzm_21(html):
    doc = new DOMParser().parseFromString("<body>" + html, "text/html")
    frag = document.createDocumentFragment()
    walk(doc.body)
    while doc.body.firstChild:
        frag.appendChild(document.importNode(doc.body.firstChild, True)) and doc.body.removeChild(doc.body.firstChild)
    return frag
NWKd.sanitize = _cb3zzm_21
# ----- rendering (with a little cache, because pages are drawn again and again) -----
cache = {}
cacheN = 0
def _cb3zzm_22(text, styles):
    if not NWKd.available():
        return None
    text = String("" if (text == None) else text)
    styles = (styles or []).map(NWKd.cleanStyle).filter(Boolean)
    key = (text + "\u0000") + JSON.stringify(styles)
    hit = cache[key]
    if not hit:
        var html
        try:
            html = window.Keydown.render(applyCustom(text, styles))
        except Exception as e:
            html = None
        if html == None:
            hit = document.createDocumentFragment()
            var pp = document.createElement("p")
            pp.textContent = text
            hit.appendChild(pp)
        else:
            hit = NWKd.sanitize(marksToSpans(String(html), styles))
        js(r"""if (cacheN++ > 300) { cache = {}; cacheN = 0; }""")
        cache[key] = hit
    out = hit.cloneNode(True)
    # {import int} at the start turns on Keydown modules (interactive text and blocks); the clone is given life after it is copied, because copies lose their click handlers
    if window.KeydownNext and regex("\\{import\\s", "").test(text):
        try:
            window.KeydownNext.strict = True
            var box = document.createElement("div")
            box.appendChild(out)
            window.KeydownNext.restore(box)
            window.KeydownNext.apply(box, {"editing": False})
            out = document.createDocumentFragment()
            while box.firstChild:
                out.appendChild(box.firstChild)
        except Exception as e:
            # the page stays as plain Keydown
            pass
    return out
NWKd.render = _cb3zzm_22
