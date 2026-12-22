# radix: js wrap
# Pally Options (Unlicense / CC0): the options bar under the title bar (Auto-select, Show Transform Controls, Snap, align and distribute, workspaces) and the units of the status line.
js("'use strict'")
P = window.Palette
if not P:
    return
def _cbdp2j_1(id):
    return document.getElementById(id)
$ = _cbdp2j_1
def el(t, c, h):
    var e = document.createElement(t)
    if c:
        e.className = c
    if h != None:
        e.innerHTML = h
    return e
def V(n):
    p = window.PHV_ALL and window.PHV_ALL[n]
    return ("<svg viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.6\" stroke-linecap=\"round\" stroke-linejoin=\"round\" aria-hidden=\"true\">" + (p or "")) + "</svg>"
def G(d):
    return ("<svg viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.7\" stroke-linecap=\"round\"><path d=\"" + d) + "\"/></svg>"
top = $("top")
bar = $("bar")
if (not top) or (not bar):
    return
st = {"auto": True, "target": "layer", "tc": True, "snap": True, "ws": "essentials"}
try:
    Object.assign(st, JSON.parse(localStorage.getItem("pally_opts") or "{}"))
except Exception as e:
    pass
def save():
    try:
        localStorage.setItem("pally_opts", JSON.stringify(st))
    except Exception as e:
        pass
opts = el("div", "opts")
opts.id = "opts"
def chk(id, label, on):
    return ((((("<label class=\"oc\"><input type=\"checkbox\" id=\"" + id) + "\"") + (" checked" if on else "")) + "><span class=\"cbx2\"></span>") + label) + "</label>"
AL = [["l", "M5 4v16M9 8h10M9 14h6", "Align left"], ["c", "M12 4v16M6 8h12M8 14h8", "Align horizontal centers"], ["r", "M19 4v16M5 8h10M9 14h6", "Align right"], ["t", "M4 5h16M8 9v10M14 9v6", "Align top"], ["m", "M4 12h16M8 6v12M14 8v8", "Align vertical centers"], ["b", "M4 19h16M8 5v10M14 9v6", "Align bottom"]]
def _cbdp2j_2(a):
    return ((((("<button type=\"button\" data-a=\"" + a[0]) + "\" title=\"") + a[2]) + "\">") + G(a[1])) + "</button>"
opts.innerHTML = (((((((((((("<span class=\"otool\" id=\"otool\">" + V("move")) + "</span><i class=\"osep\"></i>") + chk("oauto", "Auto-Select", st.auto)) + "<label class=\"osel\"><select id=\"otarget\"><option value=\"layer\">Layer</option><option value=\"group\">Group</option></select></label>") + chk("otc", "Show Transform Controls", st.tc)) + chk("osnap", "Snap", st.snap)) + "<button type=\"button\" class=\"snapset\" id=\"osnapset\" title=\"Snap settings: edge lines, symmetric, parallel, grid and more\" aria-label=\"Snap settings\"><svg width=\"16\" height=\"16\" viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2\" stroke-linecap=\"round\"><path d=\"M4 7h10M18 7h2M4 17h2M10 17h10\"/><circle cx=\"16\" cy=\"7\" r=\"2\"/><circle cx=\"8\" cy=\"17\" r=\"2\"/></svg></button><i class=\"osep\"></i><div class=\"oal\">") + AL.map(_cbdp2j_2).join("")) + "</div><i class=\"osep\"></i><div class=\"oal\"><button type=\"button\" data-d=\"x\" title=\"Distribute horizontally\">") + G("M4 5v14M20 5v14M12 8v8")) + "</button><button type=\"button\" data-d=\"y\" title=\"Distribute vertically\">") + G("M5 4h14M5 20h14M8 12h8")) + "</button></div><span class=\"osp\"></span><label class=\"osel ws\"><select id=\"ows\" title=\"Workspace\"><option value=\"essentials\">Essentials</option><option value=\"minimal\">Minimal</option><option value=\"focus\">Focus</option></select></label>"
top.parentNode.insertBefore(opts, bar)
def apply():
    document.body.classList.toggle("noauto", not st.auto)
    document.body.classList.toggle("notc", not st.tc)
    window.PallyNoSnap = not st.snap
    if window.PallyPen and PallyPen.snap:
        PallyPen.snap.objects = st.snap
        PallyPen.snap.grid = st.snap
    document.body.classList.remove("ws-minimal", "ws-focus")
    if st.ws != "essentials":
        document.body.classList.add("ws-" + st.ws)
    $("otarget").value = st.target
    $("ows").value = st.ws
    $("oauto").checked = st.auto
    $("otc").checked = st.tc
    $("osnap").checked = st.snap
def _cbdp2j_3(e):
    st.auto = e.target.checked
    save()
    apply()
opts.querySelector("#oauto").onchange = _cbdp2j_3
def _cbdp2j_4(e):
    st.tc = e.target.checked
    save()
    apply()
opts.querySelector("#otc").onchange = _cbdp2j_4
def _cbdp2j_5(e):
    e.stopPropagation()
    if window.PallyPen and PallyPen.snapSettings:
        PallyPen.snapSettings(e.currentTarget)
opts.querySelector("#osnapset").onclick = _cbdp2j_5
def _cbdp2j_6(e):
    st.snap = e.target.checked
    save()
    apply()
opts.querySelector("#osnap").onchange = _cbdp2j_6
def _cbdp2j_7(e):
    st.target = e.target.value
    save()
opts.querySelector("#otarget").onchange = _cbdp2j_7
def _cbdp2j_8(e):
    st.ws = e.target.value
    save()
    apply()
    def _cbdp2j_9():
        P.fit and P.fit()
    setTimeout(_cbdp2j_9, 380)
opts.querySelector("#ows").onchange = _cbdp2j_8
def _cbdp2j_10(b):
    def _cbdp2j_11():
        if window.PallyInspector:
            PallyInspector.align(b.dataset.a)
    b.onclick = _cbdp2j_11
opts.querySelectorAll("[data-a]").forEach(_cbdp2j_10)
def _cbdp2j_12(b):
    def _cbdp2j_13():
        if window.PallyTools and PallyTools.distribute:
            PallyTools.distribute(b.dataset.d)
    b.onclick = _cbdp2j_13
opts.querySelectorAll("[data-d]").forEach(_cbdp2j_12)
# Auto-Select off: clicking another thing does not pick it (you can still drag what is picked); Target Group: picking one thing picks its whole group
def _cbdp2j_14(e):
    n = e.target.closest and e.target.closest("#els .el")
    if not n:
        return
    if (not st.auto) and (P.sel().indexOf(n.dataset.id) < 0):
        e.stopPropagation()
        e.preventDefault()
        return
    if st.target == "group":
        def _cbdp2j_15():
            def _cbdp2j_16(x):
                return x.id == n.dataset.id
            d = P.doc()
            p = d.pages[d.cur]
            hit = p.els.filter(_cbdp2j_16)[0]
            if hit and hit.g:
                def _cbdp2j_17(x):
                    return x.g == hit.g
                def _cbdp2j_18(x):
                    return x.id
                P.select(p.els.filter(_cbdp2j_17).map(_cbdp2j_18))
        setTimeout(_cbdp2j_15, 0)
document.addEventListener("pointerdown", _cbdp2j_14, True)
# the tool name at the left of the bar
def _cbdp2j_19():
    t = window.PallyTools and document.querySelector("#rail [data-tool].on")
    o = $("otool")
    if o and t:
        var k = t.dataset.tool
        if o.dataset.k != k:
            o.dataset.k = k
            o.innerHTML = t.innerHTML
setInterval(_cbdp2j_19, 250)
# the status line: units
zi = document.querySelector(".zinfo")
units = "px"
try:
    units = localStorage.getItem("pally_units") or "px"
except Exception as e:
    pass
UN = {"px": 1, "in": 96, "cm": 96 / 2.54, "mm": 96 / 25.4, "pt": 96 / 72}
if zi:
    var us = el("select", "ounits")
    us.title = "Units"
    def _cbdp2j_20(k):
        return ((("<option" + (" selected" if (k == units) else "")) + ">") + k) + "</option>"
    us.innerHTML = Object.keys(UN).map(_cbdp2j_20).join("")
    zi.parentNode.insertBefore(us, zi)
    def _cbdp2j_21():
        units = us.value
        try:
            localStorage.setItem("pally_units", units)
        except Exception as e:
            pass
        paint()
    us.onchange = _cbdp2j_21
    def _cbdp2j_22():
        d = P.doc()
        p = d.pages[d.cur]
        if not p:
            return
        def _cbdp2j_23(v):
            return Math.round(v) if (units == "px") else (v / k).toFixed(2 if (units == "in") else 1)
        k = UN[units]
        f = _cbdp2j_23
        zi.textContent = "Whiteboard · endless canvas" if p.wb else (((((((((f(p.w) + " × ") + f(p.h)) + " ") + units) + " · RGB Color · 8 bit · ") + ("Slide " if p.sl else "Page ")) + (d.cur + 1)) + " of ") + d.pages.length)
    var paint = _cbdp2j_22
    setInterval(paint, 400)
    paint()
apply()
