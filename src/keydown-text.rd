# radix: js strict wrap
# Keydown text for canvas apps (Pally and Vida) (Unlicense).
# Loads the real Keydown engine the first time a text uses it (it is big, so nothing loads until then), turns Keydown into HTML,
# and draws that HTML into a picture so canvases and exports can use it.
# KDText.ready()                       -> a promise; the engine is loaded when it resolves
# KDText.html(text)                    -> Keydown as HTML (after ready)
# KDText.raster(text, opts)            -> a promise of { canvas, w, h }; opts: { w (0 = as wide as the text needs), size, color, font, bold, italic, align, lh, scale }
# KDText.cached(text, opts)            -> the picture if it is already made (and starts making it if not)
KT = (window.KDText := {"ENGINE": ("" if regex(r"^(radii-office\.com|www\.radii-office\.com|radii-office\.pages\.dev|localhost|127\.0\.0\.1)$", "").test(location.hostname) else "https://radii-office.com") + "/waterflow/keydown-engine.js"})
loading = None
cache = Map()
pending = Map()
subs = []
def on_ready(fn):
    subs.push(fn)
KT.onReady = on_ready
def ready_2():
    if window.Keydown and window.Keydown.render:
        return Promise.resolve()
    if not loading:
        def fn_ok(ok, no):
            s = document.createElement("script")
            s.src = KT.ENGINE
            def onload_2():
                try:
                    if window.Keydown.injectStyles:
                        window.Keydown.injectStyles()
                except Exception as e:
                    pass
                ok()
            s.onload = onload_2
            def onerror_2():
                loading = None
                no(Error("Keydown could not be loaded"))
            s.onerror = onerror_2
            document.head.appendChild(s)
        loading = Promise(fn_ok)
    return loading
KT.ready = ready_2
def html_2(text):
    try:
        return window.Keydown.render(String("" if text == None else text))
    except Exception as e:
        def replace_c(c):
            return {"&": "&amp;", "<": "&lt;", ">": "&gt;"}[c]
        return String(text).replace(regex(r"[&<>]", "g"), replace_c)
KT.html = html_2
def styleOf(o):
    col = o.color.c1 if typeof(o.color) == "object" and o.color else o.color
    return "margin:0;padding:0;box-sizing:border-box;" + ("width:" + o.w + "px;" if o.w else "width:max-content;max-width:1400px;") + "font:" + ("italic " if o.italic else "") + ("700 " if o.bold else "400 ") + o.size + "px/" + (o.lh or 1.2) + " " + (o.font or "sans-serif") + ";color:" + (col or "#000") + ";text-align:" + (o.align or "left") + ";white-space:pre-wrap;overflow-wrap:break-word;"
def css():
    s = document.getElementById("keydown-js-styles")
    return s.textContent if s else ""
def key_2(text, o):
    return JSON.stringify([text, o.w or 0, o.size, o.color and o.color.c1 if typeof(o.color) == "object" else o.color, o.font, not not o.bold, not not o.italic, o.align, o.lh or 1.2])
KT.key = key_2
def raster_2(text, o):
    key = KT.key(text, o)
    if cache.has(key):
        return Promise.resolve(cache.get(key))
    if pending.has(key):
        return pending.get(key)
    def then_2():
        html = KT.html(text)
        host = document.createElement("div")
        host.style.cssText = "position:fixed;left:-99999px;top:0;visibility:hidden;" + styleOf(o)
        host.innerHTML = html
        document.body.appendChild(host)
        w = Math.max(10, Math.ceil(host.getBoundingClientRect().width))
        h = Math.max(10, Math.ceil(host.scrollHeight))
        host.remove()
        sc = Math.min(o.scale or 2, 4000 / Math.max(w, h))
        svg = "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"" + w + "\" height=\"" + h + "\"><foreignObject x=\"0\" y=\"0\" width=\"" + w + "\" height=\"" + h + "\"><div xmlns=\"http://www.w3.org/1999/xhtml\" style=\"" + styleOf(Object.assign({}, o, {"w": w})).replace(regex(r"&", "g"), "&amp;").replace(regex(r'"', "g"), "&quot;").replace(regex(r"<", "g"), "&lt;") + "\"><style>" + css().replace(regex(r"<\/style", "gi"), "<\\/style") + "</style>" + html.replace(regex(r"&nbsp;", "g"), "&#160;") + "</div></foreignObject></svg>"
        def fn_ok_2(ok, no):
            img = Image()
            def onload_3():
                c = document.createElement("canvas")
                c.width = Math.ceil(w * sc)
                c.height = Math.ceil(h * sc)
                c.getContext("2d").drawImage(img, 0, 0, c.width, c.height)
                r = {"canvas": c, "w": w, "h": h}
                cache.set(key, r)
                if cache.size > 80:
                    cache.delete(cache.keys().next().value)
                ok(r)
            img.onload = onload_3
            def onerror_3():
                no(Error("Keydown text could not be drawn"))
            img.onerror = onerror_3
            img.src = "data:image/svg+xml;charset=utf-8," + encodeURIComponent(svg)
        return Promise(fn_ok_2)
    def finally_2():
        pending.delete(key)
    p = KT.ready().then(then_2).finally(finally_2)
    pending.set(key, p)
    return p
KT.raster = raster_2
def cached_2(text, o):
    key = KT.key(text, o)
    r = cache.get(key)
    if r:
        return r
    if not pending.has(key):
        def then_3():
            def each_f(f):
                try:
                    f()
                except Exception as e:
                    pass
            subs.forEach(each_f)
        def then_e(e):
            if window.console:
                console.warn("Keydown text:", e and e.message)
        KT.raster(text, o).then(then_3, then_e)
    return None
KT.cached = cached_2
