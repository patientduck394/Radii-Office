# radix: js strict wrap
# Pally themes: color themes you can make yourself, five layouts, and panels you can drag anywhere. Unlicense.
root = document.documentElement
STOPS = [0x14, 0x18, 0x1c, 0x1f, 0x22, 0x26, 0x2b, 0x30, 0x36, 0x3c, 0x45, 0x55, 0x7d, 0x8a, 0xa8, 0xc4, 0xd4]
DEFAULT = {"id": "ocean", "name": "Ocean", "mode": "dark", "bg": "#0b1b24", "acc": "#22d3ee", "rk": 1, "font": "inter"}
PRESETS = [DEFAULT, {"id": "graphite", "name": "Graphite", "mode": "dark", "bg": "#18181b", "acc": "#ff8a1f", "rk": 1, "font": "inter"}, {"id": "midnight", "name": "Midnight", "mode": "dark", "bg": "#0f1424", "acc": "#5b8cff", "rk": 1, "font": "inter"}, {"id": "oled", "name": "Black", "mode": "dark", "bg": "#050505", "acc": "#a78bfa", "rk": 1, "font": "inter"}, {"id": "forest", "name": "Forest", "mode": "dark", "bg": "#111a15", "acc": "#34d399", "rk": 1, "font": "inter"}, {"id": "rose", "name": "Rose", "mode": "dark", "bg": "#1d1418", "acc": "#fb5c93", "rk": 1.2, "font": "rounded"}, {"id": "crimson", "name": "Crimson", "mode": "dark", "bg": "#1b1011", "acc": "#ef4444", "rk": .6, "font": "inter"}, {"id": "terminal", "name": "Terminal", "mode": "dark", "bg": "#0a120a", "acc": "#4ade80", "rk": 0, "font": "mono"}, {"id": "paper", "name": "Paper", "mode": "light", "bg": "#f1f1f3", "acc": "#2563eb", "rk": 1, "font": "inter"}, {"id": "sand", "name": "Sand", "mode": "light", "bg": "#f3eee3", "acc": "#e8741a", "rk": 1.2, "font": "inter"}, {"id": "mint", "name": "Mint", "mode": "light", "bg": "#ecf5f0", "acc": "#0f9f6e", "rk": 1, "font": "rounded"}, {"id": "lavender", "name": "Lavender", "mode": "light", "bg": "#efecf9", "acc": "#7c3aed", "rk": 1.3, "font": "rounded"}, {"id": "journal", "name": "Journal", "mode": "light", "bg": "#f7f4ec", "acc": "#b45309", "rk": .4, "font": "serif"}]
LAYOUTS = [{"id": "classic", "name": "Classic", "svg": "<rect x=\"1\" y=\"1\" width=\"6\" height=\"30\" rx=\"2\"/><rect x=\"9\" y=\"1\" width=\"30\" height=\"30\" rx=\"2\" class=\"w\"/><rect x=\"41\" y=\"1\" width=\"12\" height=\"30\" rx=\"2\"/>"}, {"id": "mirror", "name": "Mirror", "svg": "<rect x=\"1\" y=\"1\" width=\"12\" height=\"30\" rx=\"2\"/><rect x=\"15\" y=\"1\" width=\"30\" height=\"30\" rx=\"2\" class=\"w\"/><rect x=\"47\" y=\"1\" width=\"6\" height=\"30\" rx=\"2\"/>"}, {"id": "float", "name": "Floating", "svg": "<rect x=\"1\" y=\"1\" width=\"52\" height=\"30\" rx=\"2\" class=\"w\"/><rect x=\"3\" y=\"4\" width=\"5\" height=\"24\" rx=\"2\"/><rect x=\"40\" y=\"4\" width=\"12\" height=\"24\" rx=\"2\"/>"}, {"id": "top", "name": "Top bar", "svg": "<rect x=\"1\" y=\"1\" width=\"52\" height=\"6\" rx=\"2\"/><rect x=\"1\" y=\"9\" width=\"37\" height=\"22\" rx=\"2\" class=\"w\"/><rect x=\"40\" y=\"9\" width=\"13\" height=\"22\" rx=\"2\"/>"}, {"id": "focus", "name": "Focus", "svg": "<rect x=\"1\" y=\"1\" width=\"6\" height=\"30\" rx=\"2\"/><rect x=\"9\" y=\"1\" width=\"44\" height=\"30\" rx=\"2\" class=\"w\"/><rect x=\"48\" y=\"4\" width=\"3\" height=\"24\" rx=\"1.5\"/>"}]
st = {"theme": DEFAULT, "layout": "classic"}
custom = []
setNames = []
def lsGet(k, d):
    try:
        var v = JSON.parse(localStorage.getItem(k))
        return d if v == None else v
    except Exception as e:
        return d
def lsSet(k, v):
    try:
        localStorage.setItem(k, JSON.stringify(v))
    except Exception as e:
        pass
# ---------- colors ----------
def hex2rgb(h):
    h = (h or "#000").replace("#", "")
    if h.length == 3:
        h = h.replace(regex(r".", "g"), "$&$&")
    n = parseInt(h, 16) or 0
    return [n >> 16 & 255, n >> 8 & 255, n & 255]
def rgb2hsl(r, g, b):
    r /= 255
    g /= 255
    b /= 255
    mx = Math.max(r, g, b)
    mn = Math.min(r, g, b)
    l = (mx + mn) / 2
    h = 0
    s = 0
    d = mx - mn
    if d:
        s = d / (2 - mx - mn) if l > .5 else d / (mx + mn)
        h = (g - b) / d + (6 if g < b else 0) if mx == r else ((b - r) / d + 2 if mx == g else (r - g) / d + 4)
        h *= 60
    return [h, s, l]
def hsl(h, s, l):
    l = Math.max(0, Math.min(1, l))
    s = Math.max(0, Math.min(1, s))
    def fn_n(n):
        k = (n + h / 30) % 12
        c = l - a * Math.max(-1, Math.min(k - 3, 9 - k, 1))
        return Math.round(c * 255)
    a = s * Math.min(l, 1 - l)
    f = fn_n
    def map_v(v):
        return ("0" if v < 16 else "") + v.toString(16)
    return "#" + [f(0), f(8), f(4)].map(map_v).join("")
def lum(rgb):
    return (0.2126 * rgb[0] + 0.7152 * rgb[1] + 0.0722 * rgb[2]) / 255
def fn_v(v, a, b):
    return Math.max(a, Math.min(b, v))
clamp = fn_v
LIGHT_D = [-0.03, 0, 0.012, 0.03, 0.04, -0.012, -0.04, -0.075, -0.11, -0.15, -0.21, -0.34]
LIGHT_ABS = [0.5, 0.45, 0.34, 0.22, 0.13]
def build(t):
    v = {}
    bg = hex2rgb(t.bg)
    H = rgb2hsl(bg[0], bg[1], bg[2])
    h = H[0]
    s = Math.min(H[1], .7)
    Lb = H[2]
    light = t.mode == "light"
    g = []
    def each_x(x, i):
        l = x / 255
        var sat
        var out
        if not light:
            var f = clamp((0.5 - l) / 0.406, 0, 1)
            out = l + (Lb - 0.094) * f
            sat = s * (0.3 + 0.7 * f)
        elif i < 12:
            out = clamp(Lb + LIGHT_D[i], 0, 1)
            sat = s * (0.5 + 0.5 * (1 if i < 5 else .8))
        else:
            out = LIGHT_ABS[i - 12]
            sat = s * .35
        g.push(hsl(h, sat, out))
        v["--g" + i] = g[i]
    STOPS.forEach(each_x)
    ink = t.ink or (hsl(h, s * .5, .09) if light else hsl(h, s * .25, .95))
    acc = t.acc or "#ff8a1f"
    ar = hex2rgb(acc)
    AH = rgb2hsl(ar[0], ar[1], ar[2])
    onDark = lum(ar) > .5
    on = "#14110d" if onDark else "#ffffff"
    v["--bg"] = g[1]
    v["--work"] = g[1]
    v["--panel"] = g[3]
    v["--card"] = g[3]
    v["--side"] = g[0]
    v["--line"] = g[7]
    v["--hover"] = g[6]
    v["--input"] = g[4]
    v["--ink"] = ink
    v["--dim"] = g[13]
    v["--acc"] = acc
    v["--acc2"] = acc
    v["--cy"] = acc
    v["--cy2"] = acc
    v["--pro-acc"] = acc
    v["--on-acc"] = on
    v["--acc-rgb"] = ar.join(" ")
    v["--on-rgb"] = hex2rgb(on).join(" ")
    v["--acc-hi"] = hsl(AH[0], AH[1], clamp(AH[2] + .08, 0, .95))
    v["--acc-pale"] = hsl(AH[0], AH[1], clamp(AH[2] + .3, 0, .93))
    soft = "rgb(" + ar.join(" ") + " / .14)"
    v["--cybg"] = soft
    v["--acc-soft"] = soft
    v["--pro-acc-soft"] = soft
    v["--pro-line"] = g[7]
    v["--pro-ink"] = ink
    v["--pro-dim"] = g[13]
    v["--pro-card"] = g[3]
    v["--pro-card2"] = g[6]
    rk = 1 if t.rk == None else t.rk
    v["--rk"] = String(rk)
    v["--r"] = Math.round(10 * rk) + "px"
    v["--rs"] = Math.round(6 * rk) + "px"
    v["--rc"] = Math.round(10 * rk) + "px"
    v["--rm"] = Math.round(14 * rk) + "px"
    v["--rl"] = Math.round(18 * rk) + "px"
    v["--shadow"] = "0 12px 40px rgba(30,30,50,.22)" if light else "0 12px 40px rgba(0,0,0,.7)"
    v["color-scheme"] = "light" if light else "dark"
    v["--_bg"] = bg
    return v
def applyTheme(t, keep):
    vars = build(t)
    def each_n(n):
        root.style.removeProperty(n)
    setNames.forEach(each_n)
    setNames = []
    if t.id != "graphite" or t.rk != None and t.rk != 1 or t.acc != DEFAULT.acc or t.mode != "dark" or t.bg != DEFAULT.bg or t.ink:
        def each_n_2(n):
            if n == "--_bg":
                return
            root.style.setProperty(n, vars[n])
            setNames.push(n)
        Object.keys(vars).forEach(each_n_2)
    if t.font and t.font != "inter":
        root.setAttribute("data-font", t.font)
    else:
        root.removeAttribute("data-font")
    root.setAttribute("data-theme-mode", t.mode)
    root.style.colorScheme = t.mode
    meta = document.querySelector("meta[name=theme-color]")
    if meta:
        meta.setAttribute("content", vars["--g0"])
    st.theme = t
    if not keep:
        lsSet("pally_theme2", {"theme": t, "layout": st.layout})
def applyLayout(id, keep):
    if not keep and id != st.layout and window.__pallyFreeReset:
        window.__pallyFreeReset()
    st.layout = id
    if id == "classic":
        root.removeAttribute("data-layout")
    else:
        root.setAttribute("data-layout", id)
    if not keep:
        lsSet("pally_theme2", {"theme": st.theme, "layout": id})
    setTimeout(clampFree, 50)
# start with the saved look before anything is drawn
saved = lsGet("pally_theme2", None)
custom = lsGet("pally_themes_custom", [])
if saved and saved.theme:
    st.theme = saved.theme
    st.layout = saved.layout or "classic"
applyTheme(st.theme, True)
applyLayout(st.layout, True)
# ---------- movable panels ----------
PANELS = ["rail", "insp", "bar", "opts", "top"]
free = lsGet("pally_ui_pos", {})
def $(id):
    return document.getElementById(id)
pill = None
def pillSync():
    def any_id(id):
        return free[id]
    any = PANELS.some(any_id)
    if any and not pill:
        pill = document.createElement("button")
        pill.type = "button"
        pill.className = "resetpill"
        pill.textContent = "Put panels back"
        pill.title = "Move every panel back to its place (Ctrl+Shift+0)"
        def onclick_2():
            resetPanels()
        pill.onclick = onclick_2
        document.body.appendChild(pill)
    if pill:
        pill.hidden = not any
def setCols():
    pillSync()
    m = $("main")
    if not m:
        return
    if free.rail:
        m.style.setProperty("--cr", "0px")
    else:
        m.style.removeProperty("--cr")
    if free.insp:
        m.style.setProperty("--ci", "0px")
    else:
        m.style.removeProperty("--ci")
def place(el, id):
    p = free[id]
    if not p:
        return
    el.classList.add("free")
    el.style.left = p.x + "px"
    el.style.top = p.y + "px"
    el.style.width = p.w + "px"
    if p.h:
        el.style.height = p.h + "px"
        el.style.maxHeight = Math.max(160, innerHeight - p.y - 8) + "px"
def dock(id):
    el = $(id)
    del free[id]
    lsSet("pally_ui_pos", free)
    if el:
        el.classList.remove("free")
        def each_k(k):
            el.style[k] = ""
        ["left", "top", "width", "height", "maxHeight"].forEach(each_k)
    setCols()
def clampFree():
    def each_id(id):
        el = $(id)
        p = free[id]
        if not el or not p:
            return
        p.x = clamp(p.x, 6 - p.w + 60, innerWidth - 60)
        p.y = clamp(p.y, 0, innerHeight - 40)
        el.style.left = p.x + "px"
        el.style.top = p.y + "px"
    PANELS.forEach(each_id)
def gripFor(id):
    el = $(id)
    if not el or el.querySelector(":scope > .grip"):
        return
    el.classList.add("arr")
    if getComputedStyle(el).position == "static":
        el.style.position = el.style.position or ""
    g = document.createElement("span")
    g.className = "grip"
    g.title = "Drag to move this panel. Double-click to put it back!"
    el.appendChild(g)
    def on_dblclick():
        dock(id)
    g.addEventListener("dblclick", on_dblclick)
    def on_pointerdown(ev):
        ev.preventDefault()
        ev.stopPropagation()
        r = el.getBoundingClientRect()
        if not free[id]:
            free[id] = {"x": r.left, "y": r.top, "w": Math.min(r.width, 400 if id == "rail" or id == "insp" else innerWidth - 40), "h": Math.min(r.height, innerHeight - 20) if id == "rail" or id == "insp" else 0}
            place(el, id)
            setCols()
        p = free[id]
        sx = ev.clientX
        sy = ev.clientY
        ox = p.x
        oy = p.y
        el.classList.add("dragging")
        g.setPointerCapture(ev.pointerId)
        def fn_e(e):
            p.x = clamp(ox + e.clientX - sx, 60 - p.w, innerWidth - 60)
            p.y = clamp(oy + e.clientY - sy, 0, innerHeight - 40)
            el.style.left = p.x + "px"
            el.style.top = p.y + "px"
            if p.h:
                el.style.maxHeight = Math.max(160, innerHeight - p.y - 8) + "px"
        mv = fn_e
        def fn():
            el.classList.remove("dragging")
            g.removeEventListener("pointermove", mv)
            g.removeEventListener("pointerup", up)
            g.removeEventListener("pointercancel", up)
            lsSet("pally_ui_pos", free)
        up = fn
        g.addEventListener("pointermove", mv)
        g.addEventListener("pointerup", up)
        g.addEventListener("pointercancel", up)
    g.addEventListener("pointerdown", on_pointerdown)
def setupPanels():
    def each_id_2(id):
        el = $(id)
        if not el:
            return
        gripFor(id)
        if free[id]:
            place(el, id)
    PANELS.forEach(each_id_2)
    setCols()
def resetPanels():
    def each_id_3(id):
        if free[id]:
            dock(id)
    PANELS.forEach(each_id_3)
    free = {}
    lsSet("pally_ui_pos", free)
    setCols()
def __pally_free_reset():
    resetPanels()
window.__pallyFreeReset = __pally_free_reset
window.addEventListener("resize", clampFree)
def on_keydown(e):
    if (e.ctrlKey or e.metaKey) and e.shiftKey and (e.key == "0" or e.key == ")" or e.code == "Digit0"):
        e.preventDefault()
        resetPanels()
document.addEventListener("keydown", on_keydown)
# ---------- the window ----------
win = None
editing = None
backup = None
def card(t, mine):
    v = build(t)
    b = document.createElement("button")
    b.type = "button"
    b.className = "thc" + (" on" if st.theme.id == t.id else "")
    b.dataset.id = t.id
    b.innerHTML = "<div class=\"pv\" style=\"background:" + v["--g1"] + "\"><i style=\"background:" + v["--g0"] + "\"></i><div class=\"m\" style=\"background:" + v["--g3"] + ";border-radius:4px\"><u style=\"background:" + v["--ink"] + "\"></u><u style=\"background:" + v["--g9"] + "\"></u></div><i style=\"background:" + v["--g3"] + ";border:1px solid " + v["--g7"] + "\"></i><b style=\"position:absolute;right:7px;bottom:6px;width:12px;height:12px;border-radius:50%;background:" + t.acc + "\"></b></div><span>" + esc(t.name) + "</span>" + ("<em class=\"del\" title=\"Delete this theme\">×</em>" if mine else "")
    return b
def esc(s):
    def replace_c(c):
        return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c]
    return String(s).replace(regex(r'[&<>"]', "g"), replace_c)
def render():
    if not win:
        return
    b = win.querySelector(".thb")
    def map_l(l):
        return "<button type=\"button\" data-l=\"" + l.id + "\"" + (" class=\"on\"" if st.layout == l.id else "") + "><svg viewBox=\"0 0 54 32\" fill=\"var(--g9)\">" + l.svg.replace(regex(r'class="w"', "g"), "fill=\"var(--g5)\"") + "</svg>" + l.name + "</button>"
    lay = LAYOUTS.map(map_l).join("")
    b.innerHTML = "<h6>Layout</h6><div class=\"thlay\">" + lay + "</div><p class=\"note\">Layouts move the tool strip and the inspector. Drag a panel by its small grip to put it anywhere!</p>" + "<h6>Themes</h6><div class=\"thgrid\" id=\"thp\"></div><h6>My themes</h6><div class=\"thgrid\" id=\"thm2\"></div>" + "<div class=\"the\" id=\"the\" hidden></div>" + "<h6>Panels</h6><div class=\"thbtns\"><button class=\"tb\" id=\"tharr\" type=\"button\">" + ("Hide grips" if root.hasAttribute("data-arrange") else "Show grips on every panel") + "</button><button class=\"tb\" id=\"thres\" type=\"button\">Put panels back</button></div>" + "<h6>Share</h6><div class=\"thbtns\"><button class=\"tb\" id=\"thexp\" type=\"button\">Export my themes</button><button class=\"tb\" id=\"thimp\" type=\"button\">Import themes</button></div>"
    gp = b.querySelector("#thp")
    def each_t(t):
        gp.appendChild(card(t, False))
    PRESETS.forEach(each_t)
    gm = b.querySelector("#thm2")
    def each_t_2(t):
        gm.appendChild(card(t, True))
    custom.forEach(each_t_2)
    nb = document.createElement("button")
    nb.type = "button"
    nb.className = "thc thnew"
    nb.id = "thnew"
    nb.textContent = "+ New theme"
    gm.appendChild(nb)
    def each_x_2(x):
        def onclick_3():
            applyLayout(x.dataset.l)
            render()
        x.onclick = onclick_3
    b.querySelectorAll("[data-l]").forEach(each_x_2)
    def onclick_4(ev):
        c = ev.target.closest(".thc")
        if not c or c.id == "thnew":
            return
        def keep_x(x):
            return x.id == id
        id = c.dataset.id
        all = PRESETS.concat(custom)
        t = all.filter(keep_x)[0]
        if not t:
            return
        if ev.target.classList.contains("del"):
            def keep_x_2(x):
                return x.id != id
            custom = custom.filter(keep_x_2)
            lsSet("pally_themes_custom", custom)
            if st.theme.id == id:
                applyTheme(DEFAULT)
            render()
            return
        applyTheme(t)
        render()
        if custom.indexOf(t) >= 0:
            openEditor(t)
    gp.onclick = gm.onclick = onclick_4
    def onclick_5():
        openEditor(None)
    nb.onclick = onclick_5
    def onclick_6():
        if root.hasAttribute("data-arrange"):
            root.removeAttribute("data-arrange")
        else:
            root.setAttribute("data-arrange", "")
        render()
    b.querySelector("#tharr").onclick = onclick_6
    def onclick_7():
        resetPanels()
    b.querySelector("#thres").onclick = onclick_7
    def onclick_8():
        blob = Blob([JSON.stringify({"pallyThemes": custom if custom.length else [st.theme]}, None, 1)], {"type": "application/json"})
        a = document.createElement("a")
        a.href = URL.createObjectURL(blob)
        a.download = "pally-themes.json"
        a.click()
        def later():
            URL.revokeObjectURL(a.href)
        setTimeout(later, 2000)
    b.querySelector("#thexp").onclick = onclick_8
    def onclick_9():
        f = document.createElement("input")
        f.type = "file"
        f.accept = ".json,application/json"
        def onchange_2():
            r = FileReader()
            def onload_2():
                try:
                    var j = JSON.parse(r.result)
                    var list = j.pallyThemes or ([j] if j.bg else [])
                    def each_t_3(t):
                        if t and t.bg and t.acc:
                            t.id = "c" + Math.random().toString(36).slice(2, 8)
                            t.name = String(t.name or "Imported").slice(0, 24)
                            t.mode = "light" if t.mode == "light" else "dark"
                            custom.push(t)
                    list.forEach(each_t_3)
                    lsSet("pally_themes_custom", custom)
                    render()
                except Exception as e:
                    pass
            r.onload = onload_2
            r.readAsText(f.files[0])
        f.onchange = onchange_2
        f.click()
    b.querySelector("#thimp").onclick = onclick_9
    if editing:
        openEditor(editing, True)
def openEditor(t, keepDraft):
    box = win.querySelector("#the")
    isNew = not t or PRESETS.indexOf(t) >= 0 or custom.indexOf(t) < 0
    d = editing if keepDraft else Object.assign({}, t or st.theme, {"id": t.id if t and custom.indexOf(t) >= 0 else "c" + Math.random().toString(36).slice(2, 8), "name": t.name if t and custom.indexOf(t) >= 0 else "My theme"})
    if not keepDraft:
        backup = st.theme
    editing = d
    box.hidden = False
    box.innerHTML = "<label class=\"row\">Name<input type=\"text\" id=\"en\" maxlength=\"24\" value=\"" + esc(d.name) + "\"></label>" + "<label class=\"row\">Mode<span class=\"seg\" id=\"em\"><button type=\"button\" data-m=\"dark\"" + (" class=\"on\"" if d.mode == "dark" else "") + ">Dark</button><button type=\"button\" data-m=\"light\"" + (" class=\"on\"" if d.mode == "light" else "") + ">Light</button></span></label>" + "<label class=\"row\">Background<input class=\"swc\" type=\"color\" id=\"eb\" value=\"" + d.bg + "\"></label><label class=\"row\">Accent<input class=\"swc\" type=\"color\" id=\"ea\" value=\"" + d.acc + "\"></label>" + "<label class=\"row\">Roundness<input type=\"range\" id=\"er\" min=\"0\" max=\"1.8\" step=\".1\" value=\"" + (1 if d.rk == None else d.rk) + "\"></label>" + "<label class=\"row\">Font<select id=\"ef\"><option value=\"inter\">Inter</option><option value=\"system\">System</option><option value=\"rounded\">Rounded</option><option value=\"serif\">Serif</option><option value=\"mono\">Mono</option></select></label>" + "<div class=\"thbtns\"><button class=\"tb pri\" id=\"es\" type=\"button\">Save theme</button><button class=\"tb\" id=\"ec\" type=\"button\">Cancel</button></div>"
    box.querySelector("#ef").value = d.font or "inter"
    def fn_2():
        d.name = box.querySelector("#en").value.trim() or "My theme"
        d.bg = box.querySelector("#eb").value
        d.acc = box.querySelector("#ea").value
        d.rk = parseFloat(box.querySelector("#er").value)
        d.font = box.querySelector("#ef").value
        applyTheme(d, True)
    go = fn_2
    box.addEventListener("input", go)
    box.addEventListener("change", go)
    def onclick_10(ev):
        b = ev.target.closest("button")
        if not b:
            return
        d.mode = b.dataset.m
        dk = b.dataset.m == "dark"
        box.querySelector("#eb").value = d.bg = "#18181b" if dk else "#f1f1f3"
        def each_x_3(x):
            x.classList.toggle("on", x == b)
        box.querySelectorAll("#em button").forEach(each_x_3)
        applyTheme(d, True)
        box.querySelector("#eb").dispatchEvent(Event("input", {"bubbles": True}))
    box.querySelector("#em").onclick = onclick_10
    def onclick_11():
        go()
        def map_x(x):
            return x.id
        i = custom.map(map_x).indexOf(d.id)
        if i >= 0:
            custom[i] = d
        else:
            custom.push(d)
        lsSet("pally_themes_custom", custom)
        editing = None
        applyTheme(d)
        render()
    box.querySelector("#es").onclick = onclick_11
    def onclick_12():
        editing = None
        applyTheme(backup or DEFAULT)
        render()
    box.querySelector("#ec").onclick = onclick_12
    box.scrollIntoView({"block": "nearest", "behavior": "smooth"})
def open():
    if not win:
        win = document.createElement("div")
        win.className = "thm"
        win.innerHTML = "<div class=\"thh\"><b>Themes and layout</b><button type=\"button\" title=\"Close\" aria-label=\"Close\">×</button></div><div class=\"thb\"></div>"
        document.body.appendChild(win)
        win.querySelector(".thh button").onclick = close
        var hd = win.querySelector(".thh")
        def on_pointerdown_2(ev):
            if ev.target.closest("button"):
                return
            r = win.getBoundingClientRect()
            sx = ev.clientX
            sy = ev.clientY
            hd.setPointerCapture(ev.pointerId)
            def fn_e_2(e):
                win.style.left = clamp(r.left + e.clientX - sx, 0, innerWidth - 80) + "px"
                win.style.top = clamp(r.top + e.clientY - sy, 0, innerHeight - 40) + "px"
                win.style.right = "auto"
            mv = fn_e_2
            def fn_3():
                hd.removeEventListener("pointermove", mv)
                hd.removeEventListener("pointerup", up)
            up = fn_3
            hd.addEventListener("pointermove", mv)
            hd.addEventListener("pointerup", up)
        hd.addEventListener("pointerdown", on_pointerdown_2)
    win.hidden = False
    render()
def close():
    if win:
        win.hidden = True
    if editing:
        editing = None
        applyTheme(backup or st.theme)
def on_keydown_2(e):
    if e.key == "Escape" and win and not win.hidden:
        close()
document.addEventListener("keydown", on_keydown_2)
def mount():
    setupPanels()
    top = $("top")
    if top and not $("themebtn"):
        var b = document.createElement("button")
        b.id = "themebtn"
        b.type = "button"
        b.className = "btn"
        b.title = "Themes, layouts and movable panels"
        b.innerHTML = "<svg width=\"16\" height=\"16\" viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><path d=\"M12 3a9 9 0 1 0 0 18c1.2 0 1.8-.8 1.8-1.6 0-1.5-1.3-1.7-1.3-3 0-1 .8-1.6 1.8-1.6H17a4 4 0 0 0 4-4C21 6.5 17 3 12 3z\"/><circle cx=\"7.5\" cy=\"11\" r=\"1.1\"/><circle cx=\"10.5\" cy=\"7\" r=\"1.1\"/><circle cx=\"15\" cy=\"7.5\" r=\"1.1\"/></svg>Themes"
        var rs = $("resize")
        top.insertBefore(b, rs or None)
        def onclick_13():
            close() if win and not win.hidden else open()
        b.onclick = onclick_13
tries = 0
js(r"""(function tick() { mount(); if (++tries < 12) setTimeout(tick, 500); })();""")
document.addEventListener("DOMContentLoaded", mount)
def apply_2(id):
    def keep_x_3(x):
        return x.id == id
    t = PRESETS.concat(custom).filter(keep_x_3)[0]
    if t:
        applyTheme(t)
def arrange_2(on):
    if on:
        root.setAttribute("data-arrange", "")
    else:
        root.removeAttribute("data-arrange")
window.PallyThemes = {"open": open, "close": close, "layouts": LAYOUTS, "presets": PRESETS, "apply": apply_2, "layout": applyLayout, "arrange": arrange_2, "reset": resetPanels}
