# radix: js wrap
# =====================================================================
# Image resize handles (Writeout + Bitbook)! Click a picture and it gets
# eight big, easy-to-grab handles: four corners (they keep the picture's
# shape, hold Shift to stretch freely) and four edges (stretch just that
# direction)! Identical copy in both apps (loaded after app.js)!
# =====================================================================
js("'use strict'")
ed = document.getElementById("wysiwyg-canvas")
if not ed:
    return
HANDLES = [["nw", "nwse-resize"], ["n", "ns-resize"], ["ne", "nesw-resize"], ["e", "ew-resize"], ["se", "nwse-resize"], ["s", "ns-resize"], ["sw", "nesw-resize"], ["w", "ew-resize"]]
css = document.createElement("style")
css.textContent = (((("#wysiwyg-canvas .img-resize{resize:none !important;overflow:visible !important}" + "#kd-img-layer .kd-frame{position:fixed;border:2px solid var(--os-accent,#0284c7);box-sizing:border-box;pointer-events:none}") + "#kd-img-layer{position:fixed;left:0;top:0;width:0;height:0;z-index:60;pointer-events:none}") + "#kd-img-layer .kd-h{position:fixed;width:12px;height:12px;margin:-6px 0 0 -6px;background:#fff;border:2px solid var(--os-accent,#0284c7);border-radius:3px;box-shadow:0 1px 4px rgba(0,0,0,.35);pointer-events:auto;touch-action:none}") + "#kd-img-layer .kd-h:hover{background:var(--os-accent,#0284c7)}") + "#kd-img-layer .kd-tip{position:fixed;transform:translate(-50%,0);padding:2px 8px;border-radius:999px;background:rgba(15,23,42,.85);color:#fff;font:700 11px/1.4 \"JetBrains Mono\",monospace;pointer-events:none;white-space:nowrap}"
document.head.appendChild(css)
layer = None
img = None
drag = None
queued = False
def ensureLayer():
    if layer:
        return layer
    layer = document.createElement("div")
    layer.id = "kd-img-layer"
    def _cbi44c_1(h):
        d = document.createElement("div")
        d.className = "kd-h"
        d.dataset.h = h[0]
        d.style.cursor = h[1]
        d.addEventListener("pointerdown", start)
        layer.appendChild(d)
    HANDLES.forEach(_cbi44c_1)
    fr = document.createElement("div")
    fr.className = "kd-frame"
    layer.appendChild(fr)
    tip = document.createElement("div")
    tip.className = "kd-tip"
    tip.hidden = True
    layer.appendChild(tip)
    document.body.appendChild(layer)
    return layer
def holderOf(i):
    return i.closest(".img-resize") or i
def select(i):
    img = i
    if img:
        ensureLayer().style.display = "block"
        place()
    elif layer:
        layer.style.display = "none"
def place():
    queued = False
    if ((not img) or (not img.isConnected)) or (not ed.contains(img)):
        select(None)
        return
    r = img.getBoundingClientRect()
    pos = {"nw": [r.left, r.top], "n": [r.left + (r.width / 2), r.top], "ne": [r.right, r.top], "e": [r.right, r.top + (r.height / 2)], "se": [r.right, r.bottom], "s": [r.left + (r.width / 2), r.bottom], "sw": [r.left, r.bottom], "w": [r.left, r.top + (r.height / 2)]}
    def _cbi44c_2(d):
        p = pos[d.dataset.h]
        d.style.left = p[0] + "px"
        d.style.top = p[1] + "px"
    [].forEach.call(layer.querySelectorAll(".kd-h"), _cbi44c_2)
    fr = layer.querySelector(".kd-frame")
    fr.style.cssText = ((((((("left:" + r.left) + "px;top:") + r.top) + "px;width:") + r.width) + "px;height:") + r.height) + "px"
    tip = layer.querySelector(".kd-tip")
    if drag:
        tip.hidden = False
        tip.textContent = (Math.round(img.offsetWidth) + " × ") + Math.round(img.offsetHeight)
        tip.style.left = (r.left + (r.width / 2)) + "px"
        tip.style.top = (r.bottom + 12) + "px"
    else:
        tip.hidden = True
def soon():
    if (not queued) and img:
        queued = True
        requestAnimationFrame(place)
def start(e):
    if not img:
        return
    e.preventDefault()
    e.stopPropagation()
    hd = holderOf(img)
    r = img.getBoundingClientRect()
    # Screen pixels to CSS pixels (page zoom in the Office layouts)!
    k = (r.width / img.offsetWidth) if img.offsetWidth else 1
    drag = {"h": e.target.dataset.h, "x": e.clientX, "y": e.clientY, "w": img.offsetWidth, "hh": img.offsetHeight, "k": k or 1, "hd": hd}
    e.target.setPointerCapture and e.target.setPointerCapture(e.pointerId)
    document.addEventListener("pointermove", move)
    document.addEventListener("pointerup", end, {"once": True})
    place()
def move(e):
    if not drag:
        return
    dx = (e.clientX - drag.x) / drag.k
    dy = (e.clientY - drag.y) / drag.k
    h = drag.h
    w = drag.w
    hh = drag.hh
    ratio = drag.w / (drag.hh or 1)
    def _cbi44c_3(d, neg):
        return (-d) if neg else d
    grow = _cbi44c_3
    wantsW = regex("e|w", "").test(h)
    wantsH = regex("n|s", "").test(h)
    if wantsW:
        w = drag.w + grow(dx, regex("w", "").test(h))
    if wantsH:
        hh = drag.hh + grow(dy, regex("n", "").test(h))
    corner = wantsW and wantsH
    if corner and (not e.shiftKey):
        # Keep the picture's shape: follow whichever direction moved more!
        const sw = w / drag.w
        const sh = hh / drag.hh
        const s = sw if (Math.abs(sw - 1) > Math.abs(sh - 1)) else sh
        w = drag.w * s
        hh = w / ratio
    elif wantsW and (not wantsH):
        hh = drag.hh
    w = Math.max(24, Math.round(w))
    hh = Math.max(24, Math.round(hh))
    maxW = ed.clientWidth
    if w > maxW:
        if corner and (not e.shiftKey):
            hh = Math.round(maxW / ratio)
        w = maxW
    drag.hd.style.width = w + "px"
    if drag.hd != img:
        drag.hd.style.maxWidth = "100%"
    # Edge handles (and Shift) stretch; plain corners keep the shape!
    if wantsH or (corner and e.shiftKey):
        img.style.width = "100%"
        img.style.height = hh + "px"
    elif not wantsH:
        img.style.height = ""
    if drag.hd == img:
        img.style.width = w + "px"
    place()
def end():
    document.removeEventListener("pointermove", move)
    drag = None
    place()
    ed.dispatchEvent(new InputEvent("input", {"bubbles": True, "inputType": "formatImage"}))
def _cbi44c_4(e):
    t = e.target
    inWidget = False
    cfor let n = t and t.parentElement; n and (n != ed); n = n.parentElement:
        if (n.getAttribute("contenteditable") == "false") and (not n.classList.contains("img-resize")):
            inWidget = True
            break
    if ((t and (t.tagName == "IMG")) and ed.contains(t)) and (not inWidget):
        select(t)
    elif not (e.target.closest and e.target.closest("#kd-img-layer")):
        select(None)
ed.addEventListener("mousedown", _cbi44c_4)
def _cbi44c_5(e):
    if (img and (not ed.contains(e.target))) and (not (e.target.closest and e.target.closest("#kd-img-layer"))):
        select(None)
document.addEventListener("mousedown", _cbi44c_5)
def _cbi44c_6(e):
    if not img:
        return
    if e.key == "Escape":
        select(None)
    elif (((e.key == "Delete") or (e.key == "Backspace")) and (not drag)) and (document.activeElement == document.body):
        const h = holderOf(img)
        select(None)
        h.remove()
        ed.dispatchEvent(new InputEvent("input", {"bubbles": True, "inputType": "deleteContent"}))
document.addEventListener("keydown", _cbi44c_6)
document.addEventListener("scroll", soon, True)
window.addEventListener("resize", soon)
new MutationObserver(soon).observe(ed, {"childList": True, "subtree": True, "attributes": True, "attributeFilter": ["style", "class"]})
ed.addEventListener("load", soon, True)
window.KdImageResize = {"select": select}
