# radix: js
# =====================================================================
# PRINT RASTER for Firefox: chips and divider lines print as sharp, high-resolution pictures!
# Chrome prints these soft, glowy styles sharply when they wear a do-nothing filter. Firefox prints a filtered box as a 72 dpi picture instead (and slices
# blurred shadows into small pieces), so in Firefox each chip and divider line is drawn here, ahead of time, at 4 times its size: its gradients, borders,
# shadows and the little highlights that sit on it (::before and ::after) become ONE picture that goes behind the real text while printing.
# The words stay real text (sharp at any size). Nothing is changed on screen, and nothing is saved in the document.
# KdPrintRaster.prepare(root)  draws (or refreshes) the pictures, returns a promise: it takes a moment, so it runs in the background
# KdPrintRaster.on() / off()   put the pictures in / take them out (wired to beforeprint and afterprint)
# =====================================================================
def fn_root_e7yd(root):
    use strict
    if not regex(r"Firefox\/", "").test(navigator.userAgent):
        def prepare_2():
            return Promise.resolve()
        def on_2():
            pass
        def off_2():
            pass
        root.KdPrintRaster = {"prepare": prepare_2, "on": on_2, "off": off_2, "active": False}
        return
    SCALE = 4
    PAD = 20
    SEL = "[class*=\"-chip\"], .kd-div-line, .aero-liquid-divider"
    cache = WeakMap()
    # element -> { sig, url, w, h }
    placed = []
    working = None
    BOX = ["background-image", "background-color", "background-size", "background-position", "background-repeat", "background-origin", "background-clip", "border-top-width", "border-right-width", "border-bottom-width", "border-left-width", "border-top-style", "border-right-style", "border-bottom-style", "border-left-style", "border-top-color", "border-right-color", "border-bottom-color", "border-left-color", "border-top-left-radius", "border-top-right-radius", "border-bottom-right-radius", "border-bottom-left-radius", "box-shadow", "opacity", "filter", "clip-path", "mask-image", "mask-mode", "mask-repeat", "mask-position", "mask-size", "mask-composite", "mask-clip", "mask-origin", "transform", "transform-origin", "overflow", "box-sizing", "isolation"]
    POS = ["position", "left", "top", "right", "bottom", "width", "height", "margin-top", "margin-right", "margin-bottom", "margin-left", "z-index"]
    def pseudoOf(el, which):
        ps = getComputedStyle(el, which)
        if not ps or ps.content == "none" or ps.content == "normal" or ps.display == "none":
            return None
        return ps
    def sigOf(el):
        cs = getComputedStyle(el)
        p = []
        def each_k(k):
            p.push(cs.getPropertyValue(k))
        BOX.forEach(each_k)
        p.push(cs.width, cs.height)
        def each_w(w):
            ps = pseudoOf(el, w)
            if ps:
                def each_k_2(k):
                    p.push(ps.getPropertyValue(k))
                BOX.concat(POS).forEach(each_k_2)
        ["::before", "::after"].forEach(each_w)
        return p.join("|")
    def copy(ps, dst, props):
        def each_k_3(k):
            dst.style.setProperty(k, ps.getPropertyValue(k))
        props.forEach(each_k_3)
    # the element's own box (no text, no children), plus its two highlight layers, as a little HTML tree the picture is drawn from
    def layerHtml(el):
        cs = getComputedStyle(el)
        w = parseFloat(cs.width)
        h = parseFloat(cs.height)
        if not w >= 0 or not h >= 0:
            return None
        if cs.boxSizing != "border-box":
            w += parseFloat(cs.paddingLeft) + parseFloat(cs.paddingRight) + parseFloat(cs.borderLeftWidth) + parseFloat(cs.borderRightWidth)
            h += parseFloat(cs.paddingTop) + parseFloat(cs.paddingBottom) + parseFloat(cs.borderTopWidth) + parseFloat(cs.borderBottomWidth)
        if not w > 0 or w > 3000 or h > 600:
            return None
        box = document.createElement("div")
        copy(cs, box, BOX)
        box.style.cssText += ";position:absolute;display:block;margin:0;padding:0;left:" + PAD + "px;top:" + PAD + "px;width:" + w + "px;height:" + h + "px;box-sizing:border-box;transform:none"
        # (border widths are part of the box: width and height above already include them)
        def each_which(which):
            ps = pseudoOf(el, which)
            if not ps:
                return
            p = document.createElement("div")
            copy(ps, p, BOX)
            copy(ps, p, POS)
            p.style.display = "block"
            if ps.position == "static":
                p.style.position = "relative"
            # a highlight that sits behind the text (z-index below 0) still sits above the chip's own background, as the chip is its own layer
            box.appendChild(p)
        ["::before", "::after"].forEach(each_which)
        return {"html": box, "w": w, "h": h}
    def drawLayer(el):
        lay = layerHtml(el)
        if not lay:
            return Promise.resolve(None)
        W = lay.w + PAD * 2
        H = lay.h + PAD * 2
        wrap = document.createElement("div")
        wrap.setAttribute("xmlns", "http://www.w3.org/1999/xhtml")
        wrap.style.cssText = "position:relative;width:" + W + "px;height:" + H + "px"
        wrap.appendChild(lay.html)
        svg = "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"" + W * SCALE + "\" height=\"" + H * SCALE + "\" viewBox=\"0 0 " + W + " " + H + "\"><foreignObject x=\"0\" y=\"0\" width=\"" + W + "\" height=\"" + H + "\">" + XMLSerializer().serializeToString(wrap) + "</foreignObject></svg>"
        def fn_resolve(resolve):
            img = Image()
            def onload_2():
                try:
                    c = document.createElement("canvas")
                    c.width = Math.round(W * SCALE)
                    c.height = Math.round(H * SCALE)
                    c.getContext("2d").drawImage(img, 0, 0, c.width, c.height)
                    resolve({"url": c.toDataURL("image/png"), "w": W, "h": H})
                except Exception as e:
                    resolve(None)
            img.onload = onload_2
            def onerror_2():
                resolve(None)
            img.onerror = onerror_2
            img.src = "data:image/svg+xml;charset=utf-8," + encodeURIComponent(svg)
        return Promise(fn_resolve)
    # draws the pictures for everything that needs one and does not have a fresh one yet (one at a time, so the page stays smooth)
    def prepare(scope):
        top = scope if scope and scope.querySelectorAll else document
        def keep_el(el):
            return el.offsetParent is not null or getComputedStyle(el).position == "fixed"
        list = Array.from(top.querySelectorAll(SEL)).filter(keep_el)
        def run():
            chain = Promise.resolve()
            def each_el(el):
                def then_2():
                    let sig
                    try:
                        sig = sigOf(el)
                    except Exception as e:
                        return
                    have = cache.get(el)
                    if have and have.sig == sig:
                        return
                    def then_r(r):
                        if not r:
                            cache.delete(el)
                            return
                        # the picture is made into a ready <img> now (loaded and decoded), because printing starts the moment beforeprint ends
                        img = Image()
                        img.className = "kd-rast-img"
                        img.alt = ""
                        img.setAttribute("aria-hidden", "true")
                        img.src = r.url
                        def done():
                            cache.set(el, {"sig": sig, "img": img, "w": r.w, "h": r.h})
                            def fn_go(go):
                                setTimeout(go, 0)
                            return Promise(fn_go)
                        return (img.decode() if img.decode else Promise.resolve()).then(done, done)
                    return drawLayer(el).then(then_r)
                chain = chain.then(then_2)
            list.forEach(each_el)
            return chain
        working = (working or Promise.resolve()).then(run)
        return working
    style = document.createElement("style")
    style.textContent = ".kd-rast-img { display: none; } @media print { .kd-rasted { background: none !important; box-shadow: none !important; border-color: transparent !important; filter: none !important; " + "-webkit-backdrop-filter: none !important; backdrop-filter: none !important; isolation: isolate !important; clip-path: none !important; -webkit-mask: none !important; mask: none !important; }" + " .kd-rasted::before, .kd-rasted::after { display: none !important; } .kd-rast-img { display: block; } }"
    document.head.appendChild(style)
    def on():
        off()
        def each_el_2(el):
            have = cache.get(el)
            if not have:
                return
            let sig
            try:
                sig = sigOf(el)
            except Exception as e:
                return
            if sig != have.sig:
                return
            # it changed since its picture was drawn: it prints the normal way
            cs = getComputedStyle(el)
            img = have.img
            img.style.cssText = "position:absolute;z-index:-1;pointer-events:none;max-width:none;margin:0;padding:0;border:0;left:" + (-PAD - parseFloat(cs.borderLeftWidth or 0)) + "px;top:" + (-PAD - parseFloat(cs.borderTopWidth or 0)) + "px;width:" + have.w + "px;height:" + have.h + "px"
            rec = {"el": el, "img": img, "pos": el.style.position}
            if cs.position == "static":
                el.style.position = "relative"
            el.insertBefore(img, el.firstChild)
            el.classList.add("kd-rasted")
            placed.push(rec)
        Array.from(document.querySelectorAll(SEL)).forEach(each_el_2)
    def off():
        def each_r(r):
            r.img.remove()
            r.el.classList.remove("kd-rasted")
            r.el.style.position = r.pos
            if not r.el.getAttribute("style"):
                r.el.removeAttribute("style")
        placed.forEach(each_r)
        placed = []
    def count_2():
        return placed.length
    root.KdPrintRaster = {"prepare": prepare, "on": on, "off": off, "active": True, "count": count_2}
    window.addEventListener("afterprint", off)
fn_root_e7yd(window)
