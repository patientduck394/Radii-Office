# radix: js wrap
# Keydown text for canvas apps (Pally and Vida) (Unlicense).
# Loads the real Keydown engine the first time a text uses it (it is big, so nothing loads until then), turns Keydown into HTML,
# and draws that HTML into a picture so canvases and exports can use it.
# KDText.ready()                       -> a promise; the engine is loaded when it resolves
# KDText.html(text)                    -> Keydown as HTML (after ready)
# KDText.raster(text, opts)            -> a promise of { canvas, w, h }; opts: { w (0 = as wide as the text needs), size, color, font, bold, italic, align, lh, scale }
# KDText.cached(text, opts)            -> the picture if it is already made (and starts making it if not)
js("'use strict'")
js(r"""var KT = window.KDText = { ENGINE: (/^(radii-office\.com|www\.radii-office\.com|radii-office\.pages\.dev|localhost|127\.0\.0\.1)$/.test(location.hostname) ? '' : 'https://radii-office.com') + '/waterflow/keydown-engine.js' }, loading = null, cache = new Map(), pending = new Map(), subs = [];""")
declare KT, loading, cache, pending, subs
def _cb8y9f_1(fn):
    subs.push(fn)
KT.onReady = _cb8y9f_1
def _cb8y9f_2():
    if window.Keydown and window.Keydown.render:
        return Promise.resolve()
    if not loading:
        def _cb8y9f_3(ok, no):
            s = document.createElement("script")
            s.src = KT.ENGINE
            def _cb8y9f_4():
                try:
                    if window.Keydown.injectStyles:
                        window.Keydown.injectStyles()
                except Exception as e:
                    pass
                ok()
            s.onload = _cb8y9f_4
            def _cb8y9f_5():
                loading = None
                no(new Error("Keydown could not be loaded"))
            s.onerror = _cb8y9f_5
            document.head.appendChild(s)
        loading = new Promise(_cb8y9f_3)
    return loading
KT.ready = _cb8y9f_2
def _cb8y9f_6(text):
    try:
        return window.Keydown.render(String("" if (text == None) else text))
    except Exception as e:
        def _cb8y9f_7(c):
            return {"&": "&amp;", "<": "&lt;", ">": "&gt;"}[c]
        return String(text).replace(regex("[&<>]", "g"), _cb8y9f_7)
KT.html = _cb8y9f_6
def styleOf(o):
    col = o.color.c1 if (((typeof(o.color)) == "object") and o.color) else o.color
    return ((((((((((((("margin:0;padding:0;box-sizing:border-box;" + ((("width:" + o.w) + "px;") if o.w else "width:max-content;max-width:1400px;")) + "font:") + ("italic " if o.italic else "")) + ("700 " if o.bold else "400 ")) + o.size) + "px/") + (o.lh or 1.2)) + " ") + (o.font or "sans-serif")) + ";color:") + (col or "#000")) + ";text-align:") + (o.align or "left")) + ";white-space:pre-wrap;overflow-wrap:break-word;"
def css():
    s = document.getElementById("keydown-js-styles")
    return s.textContent if s else ""
def _cb8y9f_8(text, o):
    return JSON.stringify([text, o.w or 0, o.size, (o.color and o.color.c1) if ((typeof(o.color)) == "object") else o.color, o.font, not (not o.bold), not (not o.italic), o.align, o.lh or 1.2])
KT.key = _cb8y9f_8
def _cb8y9f_9(text, o):
    key = KT.key(text, o)
    if cache.has(key):
        return Promise.resolve(cache.get(key))
    if pending.has(key):
        return pending.get(key)
    def _cb8y9f_10():
        html = KT.html(text)
        host = document.createElement("div")
        host.style.cssText = "position:fixed;left:-99999px;top:0;visibility:hidden;" + styleOf(o)
        host.innerHTML = html
        document.body.appendChild(host)
        w = Math.max(10, Math.ceil(host.getBoundingClientRect().width))
        h = Math.max(10, Math.ceil(host.scrollHeight))
        host.remove()
        sc = Math.min(o.scale or 2, 4000 / Math.max(w, h))
        svg = ((((((((((((("<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"" + w) + "\" height=\"") + h) + "\"><foreignObject x=\"0\" y=\"0\" width=\"") + w) + "\" height=\"") + h) + "\"><div xmlns=\"http://www.w3.org/1999/xhtml\" style=\"") + styleOf(Object.assign({}, o, {"w": w})).replace(regex("&", "g"), "&amp;").replace(regex("\"", "g"), "&quot;").replace(regex("<", "g"), "&lt;")) + "\"><style>") + css().replace(regex("<\\/style", "gi"), "<\\/style")) + "</style>") + html.replace(regex("&nbsp;", "g"), "&#160;")) + "</div></foreignObject></svg>"
        def _cb8y9f_11(ok, no):
            img = new Image()
            def _cb8y9f_12():
                c = document.createElement("canvas")
                c.width = Math.ceil(w * sc)
                c.height = Math.ceil(h * sc)
                c.getContext("2d").drawImage(img, 0, 0, c.width, c.height)
                r = {"canvas": c, "w": w, "h": h}
                cache.set(key, r)
                if cache.size > 80:
                    cache.delete(cache.keys().next().value)
                ok(r)
            img.onload = _cb8y9f_12
            def _cb8y9f_13():
                no(new Error("Keydown text could not be drawn"))
            img.onerror = _cb8y9f_13
            img.src = "data:image/svg+xml;charset=utf-8," + encodeURIComponent(svg)
        return new Promise(_cb8y9f_11)
    def _cb8y9f_14():
        pending.delete(key)
    p = KT.ready().then(_cb8y9f_10).finally(_cb8y9f_14)
    pending.set(key, p)
    return p
KT.raster = _cb8y9f_9
def _cb8y9f_15(text, o):
    key = KT.key(text, o)
    r = cache.get(key)
    if r:
        return r
    if not pending.has(key):
        def _cb8y9f_16():
            def _cb8y9f_17(f):
                try:
                    f()
                except Exception as e:
                    pass
            subs.forEach(_cb8y9f_17)
        def _cb8y9f_18(e):
            if window.console:
                console.warn("Keydown text:", e and e.message)
        KT.raster(text, o).then(_cb8y9f_16, _cb8y9f_18)
    return None
KT.cached = _cb8y9f_15
