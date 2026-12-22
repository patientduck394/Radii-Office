# radix: js wrap
# Pally Camera (Unlicense / CC0): move around the workspace freely. Hold Space and drag (or drag with the middle button) to pan anywhere, scroll or use two fingers to pan,
# Ctrl or Command with the wheel zooms toward the pointer. Things can sit outside the page, and the page is clipped only in the picture you download.
js("'use strict'")
def _cbbra8_1(id):
    return document.getElementById(id)
$ = _cbbra8_1
sc = $("scroll")
if not sc:
    return
space = False
pan = None
def typing(t):
    return t and (regex("^(INPUT|TEXTAREA|SELECT)$", "").test(t.tagName) or t.isContentEditable)
def cam():
    m = regex("translate\\(([-\\d.]+)px,\\s*([-\\d.]+)px\\)\\s*scale\\(([-\\d.]+)\\)", "").exec($("page").style.transform or "")
    return {"pad": +m[1], "z": +m[3]} if m else {"pad": 2400, "z": 1}
def _cbbra8_2(e):
    if ((e.code == "Space") and (not typing(e.target))) and (not e.repeat):
        space = True
        document.body.classList.add("spacepan")
        e.preventDefault()
document.addEventListener("keydown", _cbbra8_2)
def _cbbra8_3(e):
    if e.code == "Space":
        space = False
        document.body.classList.remove("spacepan")
document.addEventListener("keyup", _cbbra8_3)
def _cbbra8_4():
    space = False
    document.body.classList.remove("spacepan")
window.addEventListener("blur", _cbbra8_4)
def _cbbra8_5(e):
    if not (space or (e.button == 1)):
        return
    e.preventDefault()
    e.stopPropagation()
    pan = {"x": e.clientX, "y": e.clientY, "l": sc.scrollLeft, "t": sc.scrollTop}
    sc.setPointerCapture(e.pointerId)
    document.body.classList.add("panning")
    def _cbbra8_6(m):
        if pan:
            sc.scrollLeft = pan.l - (m.clientX - pan.x)
            sc.scrollTop = pan.t - (m.clientY - pan.y)
    sc.onpointermove = _cbbra8_6
    def _cbbra8_7():
        pan = None
        sc.onpointermove = None
        sc.onpointerup = None
        document.body.classList.remove("panning")
    sc.onpointerup = _cbbra8_7
sc.addEventListener("pointerdown", _cbbra8_5, True)
# zoom toward the pointer
def _cbbra8_8(e):
    if not (e.ctrlKey or e.metaKey):
        return
    e.preventDefault()
    e.stopImmediatePropagation()
    r = sc.getBoundingClientRect()
    c = cam()
    sx = (e.clientX - r.left) + sc.scrollLeft
    sy = (e.clientY - r.top) + sc.scrollTop
    px = (sx - c.pad) / c.z
    py = (sy - c.pad) / c.z
    z = $("zoom")
    if not z:
        return
    fac = 1.08 if (e.deltaY < 0) else (1 / 1.08)
    if window.Palette and Palette.setZoom:
        Palette.setZoom(c.z * fac)
    else:
        var next = Math.max(1, Math.min(400, Math.round((c.z * 100) * fac)))
        z.value = next
        z.dispatchEvent(new Event("input", {"bubbles": True}))
    c2 = cam()
    sc.scrollLeft = (c2.pad + (px * c2.z)) - (e.clientX - r.left)
    sc.scrollTop = (c2.pad + (py * c2.z)) - (e.clientY - r.top)
sc.addEventListener("wheel", _cbbra8_8, {"capture": True, "passive": False})
