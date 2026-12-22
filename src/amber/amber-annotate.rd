# radix: js
# =====================================================================
# Annotate in Amber! Draw right on a slide with Bitbook's Annotate inks
# (Gel Ink, Felt Pen, Highlighter, Neon, Crayon and the Theme Packs, in
# 16 colors). Each slide keeps its own drawing (slide.ink, a list of
# strokes in slide pixels), so it saves, undoes, travels with the deck,
# shows in the thumbnails and plays in the slide show.
# Uses bitbook/annotate-ink.js (window.AnnotateInk). window.AmberAnnotate
# =====================================================================
def _cbbga2_1():
    js("'use strict'")
    if (typeof(slides)) == "undefined":
        return
    def _cbbga2_2():
        return window.AnnotateInk or None
    AI = _cbbga2_2
    def _cbbga2_3(m):
        try:
            if window.OfficeShell:
                window.OfficeShell.toast(m)
        except Exception as e:
            pass
    toast = _cbbga2_3
    def _cbbga2_4():
        return document.getElementById("slide-canvas")
    canvas = _cbbga2_4
    V_W = 720
    V_H = 405
    drawing = False
    def inkOf(s):
        return s.ink if (s and Array.isArray(s.ink)) else []
    def layerIn(root):
        return root.querySelector(":scope > svg.an-ink-layer") if root else None
    # the slide's drawing on the editing canvas (and an empty one while drawing, so there is something to draw on)
    def putLayer():
        c = canvas()
        ai = AI()
        if (not c) or (not ai):
            return
        old = layerIn(c)
        if old:
            old.remove()
        list = inkOf(slides[activeSlideIndex])
        if (not list.length) and (not drawing):
            return
        c.insertAdjacentHTML("beforeend", ai.layerHtml(list))
        layer = layerIn(c)
        layer.classList.add("am-ink")
        layer.setAttribute("width", V_W)
        layer.setAttribute("height", V_H)
    # a small copy of a drawing, for thumbnails and the slide show
    def inkSvg(list, cls):
        ai = AI()
        if (not ai) or (not list.length):
            return ""
        def _cbbga2_5(s):
            return ai.strokeSvg(s)
        return (((((((("<svg class=\"" + cls) + "\" viewBox=\"0 0 ") + V_W) + " ") + V_H) + "\" preserveAspectRatio=\"none\" aria-hidden=\"true\">") + ai.DEFS) + list.map(_cbbga2_5).join("")) + "</svg>"
    def keep():
        layer = layerIn(canvas())
        ai = AI()
        if not ai:
            return
        s = slides[activeSlideIndex]
        list = ai.strokesOf(layer) if layer else []
        if list.length:
            s.ink = list
        else:
            del s.ink
        try:
            amberQueueSave()
        except Exception as e:
            pass
        thumbs()
    def thumbs():
        def _cbbga2_6(card, i):
            live = card.querySelector(".thumbnail-live")
            if not live:
                return
            old = live.querySelector(".am-thumb-ink")
            if old:
                old.remove()
            list = inkOf(slides[i])
            if list.length:
                live.insertAdjacentHTML("beforeend", inkSvg(list, "am-thumb-ink"))
        document.querySelectorAll("#thumbnail-strip .thumbnail-card").forEach(_cbbga2_6)
    # Amber redraws the slide and the thumbnails often: the drawing goes back on each time
    def _cbbga2_7(name, after):
        orig = window[name]
        if (typeof(orig)) != "function":
            return
        def _cbbga2_8():
            r = orig.apply(this, arguments)
            try:
                after()
            except Exception as e:
                pass
            return r
        window[name] = _cbbga2_8
    wrap = _cbbga2_7
    wrap("renderActiveSlide", putLayer)
    wrap("renderThumbnails", thumbs)
    # strokes save the moment they are drawn (Annotate tells the page with an input event)
    def _cbbga2_9(e):
        if (not drawing) or (e.target != canvas()):
            return
        keep()
    document.addEventListener("input", _cbbga2_9, True)
    # while drawing, a press on the drawing is only for the pen (not for selecting or moving things on the slide)
    def _cbbga2_10(type):
        def _cbbga2_11(e):
            if not drawing:
                return
            layer = layerIn(canvas())
            if layer and ((e.target == layer) or layer.contains(e.target)):
                e.stopPropagation()
        document.addEventListener(type, _cbbga2_11, True)
    ["mousedown", "click", "dblclick"].forEach(_cbbga2_10)
    def start():
        global editingElementId, activeElementId
        ai = AI()
        if not ai:
            toast("Annotate could not load!")
            return
        if drawing:
            ai.stop()
            return
        try:
            saveState()
        except Exception as e:
            pass
        editingElementId = None
        activeElementId = None
        drawing = True
        document.body.classList.add("am-annotating")
        renderActiveSlide()
        def _cbbga2_12(e):
            # the slide is zoomed to fit the window: a point on screen goes back to the slide's own 720 x 405 pixels
            # (browsers disagree about zoom: some report the zoomed box, WebKit reports the unzoomed one while the pointer stays zoomed)
            c = canvas()
            r = c.getBoundingClientRect()
            z = parseFloat(c.style.zoom) or 1
            w = c.offsetWidth or V_W
            zoomedBox = Math.abs(r.width - (w * z)) < Math.abs(r.width - w)
            x = ((e.clientX - r.left) / z) if zoomedBox else ((e.clientX / z) - r.left)
            y = ((e.clientY - r.top) / z) if zoomedBox else ((e.clientY / z) - r.top)
            return [(x * V_W) / w, (y * V_H) / (c.offsetHeight or V_H)]
        def _cbbga2_13():
            drawing = False
            document.body.classList.remove("am-annotating")
            keep()
            renderActiveSlide()
            try:
                if window.OfficeShell:
                    window.OfficeShell.sync()
            except Exception as e:
                pass
        ai.start(canvas(), {"toLocal": _cbbga2_12, "onStop": _cbbga2_13})
        try:
            if window.OfficeShell:
                window.OfficeShell.sync()
        except Exception as e:
            pass
        toast("Draw on the slide! Switch slides from the thumbnails to draw on another one, and press Done (or Esc) when you finish!")
    def clearSlide():
        s = slides[activeSlideIndex]
        if not inkOf(s).length:
            toast("This slide has no drawing!")
            return
        try:
            saveState()
        except Exception as e:
            pass
        del s.ink
        renderActiveSlide()
        thumbs()
        try:
            amberQueueSave()
        except Exception as e:
            pass
        toast("Removed the drawing from this slide!")
    def clearAll():
        def _cbbga2_14(s):
            return inkOf(s).length
        n = slides.filter(_cbbga2_14).length
        if not n:
            toast("No slide has a drawing!")
            return
        try:
            saveState()
        except Exception as e:
            pass
        def _cbbga2_15(s):
            del s.ink
        slides.forEach(_cbbga2_15)
        renderActiveSlide()
        thumbs()
        try:
            amberQueueSave()
        except Exception as e:
            pass
        toast(((("Removed the drawings from " + n) + " slide") + ("" if (n == 1) else "s")) + "!")
    st = document.createElement("style")
    st.textContent = (((((("#slide-canvas > svg.an-ink-layer.am-ink{z-index:9000}" + ".am-thumb-ink{position:absolute;left:0;top:0;width:100%;height:100%;pointer-events:none;z-index:9000;overflow:visible}") + ".as-slide > .am-show-ink{position:absolute;left:0;top:0;width:") + V_W) + "px;height:") + V_H) + "px;pointer-events:none;z-index:9000;overflow:visible}") + "body.am-annotating #slide-canvas .slide-element{pointer-events:none}"
    document.head.appendChild(st)
    def _cbbga2_16():
        return drawing
    def _cbbga2_17(slide):
        # the slide show adds each slide's drawing on top of it
        return inkSvg(inkOf(slide), "am-show-ink")
    window.AmberAnnotate = {"start": start, "isOn": _cbbga2_16, "clearSlide": clearSlide, "clearAll": clearAll, "showLayer": _cbbga2_17}
_cbbga2_1()
