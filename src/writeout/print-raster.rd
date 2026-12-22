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
def _cbe7yd_1(root):
    js("'use strict'")
    if not regex("Firefox\\/", "").test(navigator.userAgent):
        def _cbe7yd_2():
            return Promise.resolve()
        def _cbe7yd_3():
            pass
        def _cbe7yd_4():
            pass
        root.KdPrintRaster = {"prepare": _cbe7yd_2, "on": _cbe7yd_3, "off": _cbe7yd_4, "active": False}
        return
    SCALE = 4
    PAD = 20
    SEL = "[class*=\"-chip\"], .kd-div-line, .aero-liquid-divider"
    cache = new WeakMap()
    # element -> { sig, url, w, h }
    placed = []
    working = None
    BOX = ["background-image", "background-color", "background-size", "background-position", "background-repeat", "background-origin", "background-clip", "border-top-width", "border-right-width", "border-bottom-width", "border-left-width", "border-top-style", "border-right-style", "border-bottom-style", "border-left-style", "border-top-color", "border-right-color", "border-bottom-color", "border-left-color", "border-top-left-radius", "border-top-right-radius", "border-bottom-right-radius", "border-bottom-left-radius", "box-shadow", "opacity", "filter", "clip-path", "mask-image", "mask-mode", "mask-repeat", "mask-position", "mask-size", "mask-composite", "mask-clip", "mask-origin", "transform", "transform-origin", "overflow", "box-sizing", "isolation"]
    POS = ["position", "left", "top", "right", "bottom", "width", "height", "margin-top", "margin-right", "margin-bottom", "margin-left", "z-index"]
    def pseudoOf(el, which):
        ps = getComputedStyle(el, which)
        if (((not ps) or (ps.content == "none")) or (ps.content == "normal")) or (ps.display == "none"):
            return None
        return ps
    def sigOf(el):
        cs = getComputedStyle(el)
        p = []
        def _cbe7yd_5(k):
            p.push(cs.getPropertyValue(k))
        BOX.forEach(_cbe7yd_5)
        p.push(cs.width, cs.height)
        def _cbe7yd_6(w):
            ps = pseudoOf(el, w)
            if ps:
                def _cbe7yd_7(k):
                    p.push(ps.getPropertyValue(k))
                BOX.concat(POS).forEach(_cbe7yd_7)
        ["::before", "::after"].forEach(_cbe7yd_6)
        return p.join("|")
    def copy(ps, dst, props):
        def _cbe7yd_8(k):
            dst.style.setProperty(k, ps.getPropertyValue(k))
        props.forEach(_cbe7yd_8)
    # the element's own box (no text, no children), plus its two highlight layers, as a little HTML tree the picture is drawn from
    def layerHtml(el):
        cs = getComputedStyle(el)
        w = parseFloat(cs.width)
        h = parseFloat(cs.height)
        if (not (w >= 0)) or (not (h >= 0)):
            return None
        if cs.boxSizing != "border-box":
            w += ((parseFloat(cs.paddingLeft) + parseFloat(cs.paddingRight)) + parseFloat(cs.borderLeftWidth)) + parseFloat(cs.borderRightWidth)
            h += ((parseFloat(cs.paddingTop) + parseFloat(cs.paddingBottom)) + parseFloat(cs.borderTopWidth)) + parseFloat(cs.borderBottomWidth)
        if ((not (w > 0)) or (w > 3000)) or (h > 600):
            return None
        box = document.createElement("div")
        copy(cs, box, BOX)
        box.style.cssText += (((((((";position:absolute;display:block;margin:0;padding:0;left:" + PAD) + "px;top:") + PAD) + "px;width:") + w) + "px;height:") + h) + "px;box-sizing:border-box;transform:none"
        # (border widths are part of the box: width and height above already include them)
        def _cbe7yd_9(which):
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
        ["::before", "::after"].forEach(_cbe7yd_9)
        return {"html": box, "w": w, "h": h}
    def drawLayer(el):
        lay = layerHtml(el)
        if not lay:
            return Promise.resolve(None)
        W = lay.w + (PAD * 2)
        H = lay.h + (PAD * 2)
        wrap = document.createElement("div")
        wrap.setAttribute("xmlns", "http://www.w3.org/1999/xhtml")
        wrap.style.cssText = ((("position:relative;width:" + W) + "px;height:") + H) + "px"
        wrap.appendChild(lay.html)
        svg = ((((((((((((("<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"" + (W * SCALE)) + "\" height=\"") + (H * SCALE)) + "\" viewBox=\"0 0 ") + W) + " ") + H) + "\"><foreignObject x=\"0\" y=\"0\" width=\"") + W) + "\" height=\"") + H) + "\">") + new XMLSerializer().serializeToString(wrap)) + "</foreignObject></svg>"
        def _cbe7yd_10(resolve):
            img = new Image()
            def _cbe7yd_11():
                try:
                    const c = document.createElement("canvas")
                    c.width = Math.round(W * SCALE)
                    c.height = Math.round(H * SCALE)
                    c.getContext("2d").drawImage(img, 0, 0, c.width, c.height)
                    resolve({"url": c.toDataURL("image/png"), "w": W, "h": H})
                except Exception as e:
                    resolve(None)
            img.onload = _cbe7yd_11
            def _cbe7yd_12():
                resolve(None)
            img.onerror = _cbe7yd_12
            img.src = "data:image/svg+xml;charset=utf-8," + encodeURIComponent(svg)
        return new Promise(_cbe7yd_10)
    # draws the pictures for everything that needs one and does not have a fresh one yet (one at a time, so the page stays smooth)
    def prepare(scope):
        top = scope if (scope and scope.querySelectorAll) else document
        def _cbe7yd_13(el):
            return (el.offsetParent is not null) or (getComputedStyle(el).position == "fixed")
        list = Array.from(top.querySelectorAll(SEL)).filter(_cbe7yd_13)
        def _cbe7yd_14():
            chain = Promise.resolve()
            def _cbe7yd_15(el):
                def _cbe7yd_16():
                    let sig
                    try:
                        sig = sigOf(el)
                    except Exception as e:
                        return
                    have = cache.get(el)
                    if have and (have.sig == sig):
                        return
                    def _cbe7yd_17(r):
                        if not r:
                            cache.delete(el)
                            return
                        # the picture is made into a ready <img> now (loaded and decoded), because printing starts the moment beforeprint ends
                        img = new Image()
                        img.className = "kd-rast-img"
                        img.alt = ""
                        img.setAttribute("aria-hidden", "true")
                        img.src = r.url
                        def _cbe7yd_18():
                            cache.set(el, {"sig": sig, "img": img, "w": r.w, "h": r.h})
                            def _cbe7yd_19(go):
                                setTimeout(go, 0)
                            return new Promise(_cbe7yd_19)
                        done = _cbe7yd_18
                        return (img.decode() if img.decode else Promise.resolve()).then(done, done)
                    return drawLayer(el).then(_cbe7yd_17)
                chain = chain.then(_cbe7yd_16)
            list.forEach(_cbe7yd_15)
            return chain
        run = _cbe7yd_14
        working = (working or Promise.resolve()).then(run)
        return working
    style = document.createElement("style")
    style.textContent = (".kd-rast-img { display: none; } @media print { .kd-rasted { background: none !important; box-shadow: none !important; border-color: transparent !important; filter: none !important; " + "-webkit-backdrop-filter: none !important; backdrop-filter: none !important; isolation: isolate !important; clip-path: none !important; -webkit-mask: none !important; mask: none !important; }") + " .kd-rasted::before, .kd-rasted::after { display: none !important; } .kd-rast-img { display: block; } }"
    document.head.appendChild(style)
    def on():
        off()
        def _cbe7yd_20(el):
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
            img.style.cssText = ((((((("position:absolute;z-index:-1;pointer-events:none;max-width:none;margin:0;padding:0;border:0;left:" + ((-PAD) - parseFloat(cs.borderLeftWidth or 0))) + "px;top:") + ((-PAD) - parseFloat(cs.borderTopWidth or 0))) + "px;width:") + have.w) + "px;height:") + have.h) + "px"
            rec = {"el": el, "img": img, "pos": el.style.position}
            if cs.position == "static":
                el.style.position = "relative"
            el.insertBefore(img, el.firstChild)
            el.classList.add("kd-rasted")
            placed.push(rec)
        Array.from(document.querySelectorAll(SEL)).forEach(_cbe7yd_20)
    def off():
        def _cbe7yd_21(r):
            r.img.remove()
            r.el.classList.remove("kd-rasted")
            r.el.style.position = r.pos
            if not r.el.getAttribute("style"):
                r.el.removeAttribute("style")
        placed.forEach(_cbe7yd_21)
        placed = []
    def _cbe7yd_22():
        return placed.length
    root.KdPrintRaster = {"prepare": prepare, "on": on, "off": off, "active": True, "count": _cbe7yd_22}
    window.addEventListener("afterprint", off)
_cbe7yd_1(window)
