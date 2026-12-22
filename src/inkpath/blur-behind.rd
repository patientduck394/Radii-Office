# radix: js
# =====================================================================
# BLUR BEHIND for Inkpath: a shape that blurs everything behind it, like frosted glass!
# Set a shape's `blurBehind` (0 to 40 px, the Blur Behind slider in the inspector). Right after the shape is drawn,
# app.js calls inkpathBB.after(), which puts a layer just BEHIND it: a copy of everything drawn before it, blurred, and
# clipped to the shape's own outline. Everything is ordinary SVG (a clipPath, a filter and copies of the earlier shapes),
# so the picture exports as SVG and PNG exactly as you see it, and it works in every SVG viewer.
# The clip is a <use> of the shape's outline, so animation.js can move it together with the shape.
# =====================================================================
def fn_root_4pd2(root):
    use strict
    NS = "http://www.w3.org/2000/svg"
    GEOMETRY = ["x", "y", "width", "height", "rx", "ry", "cx", "cy", "r", "d", "points", "transform", "font-size", "font-family", "font-weight", "text-anchor", "letter-spacing"]
    FLAT = regex(r"^(boolean|clip|mask|line)$", "")
    uses = {}
    # idx -> the <use> elements that draw the shape's outline in the clip and the mask (animation.js animates them with the shape)
    def outlineOf(el):
        tag = el.tagName.toLowerCase()
        o = document.createElementNS(NS, "rect" if tag == "image" else tag)
        def each_a(a):
            if el.hasAttribute(a):
                o.setAttribute(a, el.getAttribute(a))
        GEOMETRY.forEach(each_a)
        if tag == "text":
            o.textContent = el.textContent
        return o
    # a copy of a drawn node that can sit behind the shape: not clickable, not selected
    def copyOf(node):
        c = node.cloneNode(True)
        def clean(e):
            if e.nodeType != 1:
                return
            e.removeAttribute("data-idx")
            if e.classList:
                e.classList.remove("shape-element", "shape-selected")
                if not e.classList.length:
                    e.removeAttribute("class")
        clean(c)
        c.querySelectorAll("*").forEach(clean)
        return c
    def after(obj, idx, start, layer):
        uses[idx] = None
        noChange = start
        amount = Math.max(0, Math.min(60, +obj.blurBehind or 0))
        if not amount or FLAT.test(obj.type):
            return noChange
        nodes = Array.from(layer.childNodes).slice(start)
        def find_n(n):
            return n.classList and n.classList.contains("shape-element")
        el = nodes.find(find_n)
        if not el:
            return noChange
        # everything drawn before this shape (the first child is the canvas border)
        before = Array.from(layer.childNodes).slice(1, start)
        if not before.length:
            return noChange
        defs = document.getElementById("svg-defs")
        outline = outlineOf(el)
        outline.setAttribute("id", "bbs-" + idx)
        defs.appendChild(outline)
        clip = document.createElementNS(NS, "clipPath")
        clip.setAttribute("id", "bbc-" + idx)
        use = document.createElementNS(NS, "use")
        use.setAttribute("href", "#bbs-" + idx)
        clip.appendChild(use)
        defs.appendChild(clip)
        # the sharp originals are hidden inside the glass (a mask that is white everywhere except the shape),
        # so only the blurred copy shows there, not a blurred copy over a sharp one
        W0 = CANVAS_BOUNDS.width if typeof(CANVAS_BOUNDS) != "undefined" else 1200
        H0 = CANVAS_BOUNDS.height if typeof(CANVAS_BOUNDS) != "undefined" else 800
        mask = document.createElementNS(NS, "mask")
        mask.setAttribute("id", "bbm-" + idx)
        mask.setAttribute("maskUnits", "userSpaceOnUse")
        mask.setAttribute("x", -120)
        mask.setAttribute("y", -120)
        mask.setAttribute("width", W0 + 240)
        mask.setAttribute("height", H0 + 240)
        white = document.createElementNS(NS, "rect")
        white.setAttribute("x", -120)
        white.setAttribute("y", -120)
        white.setAttribute("width", W0 + 240)
        white.setAttribute("height", H0 + 240)
        white.setAttribute("fill", "#fff")
        hole = document.createElementNS(NS, "use")
        hole.setAttribute("href", "#bbs-" + idx)
        hole.setAttribute("fill", "#000")
        hole.setAttribute("stroke", "none")
        mask.appendChild(white)
        mask.appendChild(hole)
        defs.appendChild(mask)
        uses[idx] = [use, hole]
        f = document.createElementNS(NS, "filter")
        f.setAttribute("id", "bbf-" + idx)
        f.setAttribute("filterUnits", "userSpaceOnUse")
        f.setAttribute("color-interpolation-filters", "sRGB")
        W = CANVAS_BOUNDS.width if typeof(CANVAS_BOUNDS) != "undefined" else 1200
        H = CANVAS_BOUNDS.height if typeof(CANVAS_BOUNDS) != "undefined" else 800
        f.setAttribute("x", -120)
        f.setAttribute("y", -120)
        f.setAttribute("width", W + 240)
        f.setAttribute("height", H + 240)
        blur = document.createElementNS(NS, "feGaussianBlur")
        blur.setAttribute("stdDeviation", amount)
        f.appendChild(blur)
        defs.appendChild(f)
        g = document.createElementNS(NS, "g")
        g.setAttribute("clip-path", "url(#bbc-" + idx + ")")
        g.setAttribute("pointer-events", "none")
        g.setAttribute("data-blur-behind", idx)
        inner = document.createElementNS(NS, "g")
        inner.setAttribute("filter", "url(#bbf-" + idx + ")")
        def each_n(n):
            return inner.appendChild(copyOf(n))
        before.forEach(each_n)
        g.appendChild(inner)
        # the originals move into one group wearing the mask (they keep working: moving nodes keeps their handlers)
        keep = document.createElementNS(NS, "g")
        keep.setAttribute("mask", "url(#bbm-" + idx + ")")
        keep.setAttribute("data-bb-keep", idx)
        def each_n_2(n):
            return keep.appendChild(n)
        before.forEach(each_n_2)
        layer.insertBefore(keep, layer.childNodes[1] or None)
        layer.insertBefore(g, nodes[0])
        return Array.prototype.indexOf.call(layer.childNodes, g)
    root.inkpathBB = {"after": after, "uses": uses}
fn_root_4pd2(window if typeof(window) != "undefined" else this)
