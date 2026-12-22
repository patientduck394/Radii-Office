# radix: js strict wrap
# Pally Inspector (Unlicense / CC0): the right-hand panel. "Design" shows and edits what you picked (position, size, appearance, fill, stroke);
# with nothing picked it shows the page. "Layers" lists everything on the page. Built on window.Palette.
P = window.Palette
X = window.PallyPro
if not P:
    return
def fn_id(id):
    return document.getElementById(id)
$ = fn_id
def el(t, c, h):
    var e = document.createElement(t)
    if c:
        e.className = c
    if h != None:
        e.innerHTML = h
    return e
def esc(s):
    def replace_c(c):
        return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c]
    return String(s).replace(regex(r'[&<>"]', "g"), replace_c)
main = $("main")
if not main:
    return
box = el("aside", "insp")
box.id = "insp"
main.appendChild(box)
tab = "design"
lastSig = ""
swTab = "swatches"
lyTab = "layers"
def V(n, w):
    p = window.PHV_ALL and window.PHV_ALL[n]
    return "<svg viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"" + (w or 1.6) + "\" stroke-linecap=\"round\" stroke-linejoin=\"round\" aria-hidden=\"true\">" + (p or "") + "</svg>"
def setIcon(btn, name):
    if btn:
        var s = btn.querySelector("svg")
        if s:
            s.outerHTML = V(name)
def pg():
    d = P.doc()
    return d.pages[d.cur]
def sels():
    ids = P.sel()
    def keep_e(e):
        return ids.indexOf(e.id) >= 0
    return pg().els.filter(keep_e)
# the six-digit color inside any color (#rgb, #rrggbb, #rrggbbaa, rgba()), the alpha (0 to 1), and the text for a hex box (with the two alpha digits when it is see-through)
def hex(c):
    p = PallyPicker.parse(c) if typeof(c) == "string" and window.PallyPicker else None
    return PallyPicker.fmt(p.r, p.g, p.b, 1) if p else "#888888"
def al(c):
    p = PallyPicker.parse(c) if typeof(c) == "string" and window.PallyPicker else None
    return Math.round(p.a * 100) / 100 if p else 1
# the gradient button (the same icon as the toolbar's) that opens the gradient popup for whatever is picked
def gbtn(tip):
    return "<button class=\"imini gbtn\" data-gp title=\"" + tip + "\">" + (Palette.ico("gradient", 15) if window.Palette and Palette.ico else "Gradient") + "</button>"
def ftxt(c):
    p = PallyPicker.parse(c) if typeof(c) == "string" and window.PallyPicker else None
    return PallyPicker.fmt(p.r, p.g, p.b, p.a).slice(1).toUpperCase() if p else ""
def sig():
    l = sels()
    return (P.doc().name or "") + swTab + lyTab + "|" + P.sel().join(",") + "|" + JSON.stringify(l) + "|" + pg().els.length + "|" + pg().w + "x" + pg().h + "|" + JSON.stringify(pg().bg) + "|" + P.doc().cur + "|" + JSON.stringify(pg().gp or {}) + JSON.stringify(pg().gn or {})
def apply(props):
    P.setProps(props)
def apply2(props, quiet):
    l = sels()
    def each_e(e):
        def each_k(k):
            e[k] = props[k]
        Object.keys(props).forEach(each_k)
    l.forEach(each_e)
    P.drawPage()
    P.select(P.sel())
    if not quiet:
        P.commit()
def num(label, key, v, dis, step):
    return "<label class=\"ifd\"><i>" + label + "</i><input type=\"number\" data-k=\"" + key + "\" value=\"" + ("" if v == None else Math.round(v * 100) / 100) + "\"" + (" disabled" if dis else "") + (" step=\"" + step + "\"" if step else "") + "></label>"
def section(t, body, plus):
    return "<section class=\"isec\"><h6>" + t + (plus or "") + "</h6>" + body + "</section>"
ALIGN = [["l", "M5 4v16M9 8h10M9 14h6"], ["c", "M12 4v16M6 8h12M8 14h8"], ["r", "M19 4v16M5 8h10M9 14h6"], ["t", "M4 5h16M8 9v10M14 9v6"], ["m", "M4 12h16M8 6v12M14 8v8"], ["b", "M4 19h16M8 5v10M14 9v6"]]
PRESETS_HS = [["Custom", None], ["Vivid", {"hue": 0, "sat": 40, "light": 0}], ["Muted", {"hue": 0, "sat": -45, "light": 0}], ["Warm", {"hue": -12, "sat": 15, "light": 4}], ["Cool", {"hue": 14, "sat": 10, "light": 0}], ["Dusk", {"hue": 160, "sat": -10, "light": -12}], ["Faded", {"hue": 0, "sat": -30, "light": 14}]]
def adjRow(label, key, e, min, max, cls, unit):
    v = 0 if e[key] == None else e[key]
    return "<div class=\"adr\"><span>" + label + "</span><label class=\"adn\"><input type=\"number\" data-adn=\"" + key + "\" value=\"" + Math.round(v) + "\"><i>" + (unit or "") + "</i></label></div><input type=\"range\" class=\"" + (cls or "") + "\" data-adr=\"" + key + "\" min=\"" + min + "\" max=\"" + max + "\" value=\"" + v + "\">"
def adjustPanel(e):
    A = window.PL.ADJ[e.kind] or {"name": "Adjustment"}
    h = "<div class=\"adh\"><span class=\"adi\">" + V("settings") + "</span><b>" + A.name + " Properties</b></div>"
    body = ""
    if e.kind == "clear":
        return h + "<div class=\"adbody\"><p class=\"ihint\" style=\"padding:0\">A Clear layer is a wall. Adjustment layers placed above it do not change the layers below it. Put it right under the layers you want to protect!</p><div class=\"adt\"><label class=\"sw\"><input type=\"checkbox\" data-adv" + ("" if e.hidden else " checked") + "><i></i></label><span>Clear is on</span></div></div>"
    if e.kind == "huesat":
        var cur = 0
        def each_p(p, i):
            if p[1] and p[1].hue == e.hue and p[1].sat == e.sat and p[1].light == e.light:
                cur = i
        PRESETS_HS.forEach(each_p)
        def map_p(p, i):
            return "<option value=\"" + i + "\"" + (" selected" if i == cur else "") + ">" + p[0] + "</option>"
        body += "<div class=\"adr2\"><span>Preset</span><select data-adp>" + PRESETS_HS.map(map_p).join("") + "</select></div><button class=\"adbtn\" data-adsave>Save adjustment preset...</button><div class=\"adr2\"><span>Color range</span><select disabled><option>Master</option></select></div>" + adjRow("Hue", "hue", e, -180, 180, "rbw", "") + adjRow("Saturation", "sat", e, -100, 100, "sat2", "") + adjRow("Lightness", "light", e, -100, 100, "lig2", "") + "<label class=\"oc adc\"><input type=\"checkbox\" data-adc=\"colorize\"" + (" checked" if e.colorize else "") + "><span class=\"cbx2\"></span>Colorize</label><div class=\"rbar\"></div>"
    elif e.kind == "bc":
        body += adjRow("Brightness", "br", e, -100, 100, "lig2", "") + adjRow("Contrast", "co", e, -100, 100, "", "")
    elif e.kind == "bw":
        body += adjRow("Amount", "amt", e, 0, 100, "lig2", "%") + adjRow("Contrast", "co", e, -50, 100, "", "")
    elif e.kind == "invert" or e.kind == "sepia":
        body += adjRow("Amount", "amt", e, 0, 100, "lig2", "%")
    elif e.kind == "blur":
        body += adjRow("Radius", "r", e, 0, 60, "", "px")
    def keep_x(x):
        return x.type != "adjust"
    pgp = pg()
    idx = pgp.els.indexOf(e)
    below = pgp.els.slice(0, idx).filter(keep_x).reverse()
    ap = e.apply or "below"
    def map_a(a):
        return "<button data-v=\"" + a[0] + "\"" + (" class=\"on\"" if ap == a[0] else "") + ">" + a[1] + "</button>"
    body += "<div class=\"adapp\"><span>Applies to</span><div class=\"pro-seg\" data-adapp>" + [["below", "Everything below"], ["layer", "Layer below"], ["pick", "Picked layers"]].map(map_a).join("") + "</div></div>"
    if ap == "pick":
        def map_x(x):
            return "<label class=\"oc\"><input type=\"checkbox\" data-adpk=\"" + x.id + "\"" + (" checked" if (e.pick or []).indexOf(x.id) >= 0 else "") + "><span class=\"cbx2\"></span>" + esc(nameOf(x)) + "</label>"
        body += "<div class=\"adpick\">" + (below.map(map_x).join("") if below.length else "<small class=\"ihint\" style=\"padding:0\">There are no layers below this one.</small>") + "</div>"
    body += "<p class=\"adnote\">It never changes the page background.</p><div class=\"adt\"><label class=\"sw\"><input type=\"checkbox\" data-adv" + ("" if e.hidden else " checked") + "><i></i></label><span>Adjustment visible</span></div>"
    return h + "<div class=\"adbody\">" + body + "</div>"
def design():
    l = sels()
    var e = l[0]
    one = l.length == 1
    h = ""
    if one and e.type == "adjust":
        return adjustPanel(e)
    if not l.length:
        var p = pg()
        var bg = p.bg.c if p.bg and p.bg.t == "solid" else "#ffffff"
        h += section("Page", "<div class=\"irow\">" + num("W", "pw", p.w, True) + num("H", "ph", p.h, True) + "<button class=\"imini\" id=\"irs\" title=\"Change the page size\">Resize</button></div>")
        h += section("Background", "<div class=\"ifill\"><input type=\"color\" id=\"ibg\" data-alpha data-a=\"" + al(bg) + "\" value=\"" + hex(bg) + "\"><input type=\"text\" id=\"ibgt\" value=\"" + ftxt(bg) + "\" maxlength=\"8\"></div>")
        var st = P.doc().colorStyles or []
        def map_c(c):
            return "<i style=\"background:" + c + "\" title=\"" + c + "\"></i>"
        h += section("Color styles", "<div class=\"isw\">" + (st.map(map_c).join("") if st.length else "<small>Save colors from the Styles button below the canvas.</small>") + "</div>")
        h += "<p class=\"ihint\">Pick something on the page to edit it here. Press <kbd>P</kbd> for the Pen!</p>"
        return h
    def map_q(q):
        return q.x
    def map_q_2(q):
        return q.y
    def map_q_3(q):
        return q.x + q.w
    def map_q_4(q):
        return q.y + q.h
    bb = {"x": Math.min.apply(0, l.map(map_q)), "y": Math.min.apply(0, l.map(map_q_2)), "x2": Math.max.apply(0, l.map(map_q_3)), "y2": Math.max.apply(0, l.map(map_q_4))}
    kind = "Text" if e.type == "text" else ("Picture" if e.type == "image" else (e.name or "Chip" if e.type == "chip" else ("Path" if e.shape == "path" else "Shape")))
    h += "<div class=\"ihead\"><b>" + (kind if one else l.length + " things") + "</b><span>" + ("Locked" if one and e.locked else "") + "</span></div>"
    def map_a_2(a):
        return "<button data-al=\"" + a[0] + "\" title=\"Align " + {"l": "left", "c": "center", "r": "right", "t": "top", "m": "middle", "b": "bottom"}[a[0]] + "\"><svg viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.8\" stroke-linecap=\"round\"><path d=\"" + a[1] + "\"/></svg></button>"
    h += section("Position", "<div class=\"ialign\">" + ALIGN.map(map_a_2).join("") + "</div><div class=\"irow\">" + num("X", "x", e.x if one else bb.x, not one) + num("Y", "y", e.y if one else bb.y, not one) + "</div><div class=\"irow\">" + num("°", "rot", e.rot or 0 if one else 0, not one) + "<button class=\"imini\" data-fl=\"x\" title=\"Flip left to right\">Flip H</button><button class=\"imini\" data-fl=\"y\" title=\"Flip top to bottom\">Flip V</button></div>")
    h += section("Size", "<div class=\"irow\">" + num("W", "w", e.w if one else bb.x2 - bb.x, not one) + num("H", "h", e.h if one else bb.y2 - bb.y, not one) + "</div>")
    def map_b(b):
        return "<option" + (" selected" if (e.blend or "normal") == b else "") + ">" + b + "</option>"
    h += section("Appearance", "<div class=\"irow\">" + num("Opacity %", "opacity", Math.round((1 if e.opacity == None else e.opacity) * 100), False) + (num("Radius", "radius", Math.max.apply(None, e.radius) if Array.isArray(e.radius) else e.radius or 0, e.shape == "path") if e.type != "text" else "") + "</div><label class=\"ifd wide\"><i>Blend</i><select data-k=\"blend\">" + ["normal", "multiply", "screen", "overlay", "darken", "lighten", "color-dodge", "color-burn", "hard-light", "soft-light", "difference", "exclusion", "hue", "saturation", "color", "luminosity"].map(map_b).join("") + "</select></label>")
    if one and (e.type == "shape" or e.type == "image") and not e.open and PL.isTrans:
        var on = PL.isTrans(e)
        var dz = "" if on else " disabled"
        var bo = PL.bgOf(e)
        var tn = bo.tintFx.c if bo.tintFx else "#ffffff"
        h += section("Glass", "<div class=\"irow\"><label class=\"ifd\"><i>Bg blur</i><input type=\"number\" data-bg=\"blur\" min=\"0\" max=\"100\" value=\"" + (bo.blurFx.r if bo.blurFx and bo.blurFx.on != False else 0) + "\"" + dz + "></label><label class=\"ifd\"><i>Tint %</i><input type=\"number\" data-bg=\"tinto\" min=\"0\" max=\"100\" step=\"5\" value=\"" + (Math.round(bo.tint.o * 100) if bo.tint else 0) + "\"" + dz + "></label></div><div class=\"ifill\"><input type=\"color\" data-bg=\"tintc\" value=\"" + hex(tn) + "\"" + dz + "><input type=\"text\" data-bg=\"tintt\" value=\"" + (ftxt(tn) if bo.tint else "") + "\" placeholder=\"no tint\" maxlength=\"6\"" + dz + "></div>" + ("<small class=\"ihint\">These are effects too: open Effects to turn them on or off!</small>" if on else "<small class=\"ihint\">Lower Opacity or the fill transparency to use these!</small>"))
    if e.type == "text":
        def map_a_3(a):
            return "<button data-ta=\"" + a + "\"" + (" class=\"on\"" if (e.align or "left") == a else "") + ">" + a[0].toUpperCase() + a.slice(1) + "</button>"
        h += section("Text", "<div class=\"irow\">" + num("Size", "size", e.size, False) + "<button class=\"imini" + (" on" if e.bold else "") + "\" data-tg=\"bold\">Bold</button><button class=\"imini" + (" on" if e.italic else "") + "\" data-tg=\"italic\">Italic</button></div><div class=\"ialign two\">" + ["left", "center", "right"].map(map_a_3).join("") + "</div>")
        var gct = e.color if e.color and typeof(e.color) == "object" else None
        h += section("Color", "<div class=\"ifill\">" + ("<span class=\"gsw\" style=\"background:" + PL.cssGrad(gct, 100, 100) + "\"></span><span class=\"gtx\">Gradient</span>" + gbtn("Change the gradient") + "<button class=\"imini\" data-solid-t>Solid</button>" if gct else "<input type=\"color\" data-c=\"color\" data-alpha data-a=\"" + al(e.color) + "\" value=\"" + hex(e.color) + "\"><input type=\"text\" data-ct=\"color\" value=\"" + ftxt(e.color) + "\" maxlength=\"8\">" + gbtn("Gradient text: fill the letters with a gradient")) + "</div>")
        def keep_f(f):
            return f.k == "outline"
        var so = (e.fxs or []).filter(keep_f)[0]
        h += section("Stroke", "<div class=\"ifill\"><input type=\"color\" data-stk=\"c\" value=\"" + hex(so.c) + "\"><input type=\"number\" data-stk=\"w\" min=\"0\" max=\"80\" step=\"1\" value=\"" + so.w + "\" title=\"Stroke width\"><button class=\"imini\" data-stk-off>Remove</button></div>" if so else "<div class=\"irow\"><button class=\"imini\" data-stk-add title=\"Draw a line around the letters\">Add stroke</button></div>")
    elif e.type == "shape":
        var f = e.fill
        var grad = f and typeof(f) == "object"
        h += section("Fill", "<small class=\"ihint\">Open paths have a line only.</small>" if e.open else "<div class=\"ifill\">" + ("<span class=\"gsw\" style=\"background:" + PL.cssGrad(f, 100, 100) + "\"></span><span class=\"gtx\">Gradient</span>" + gbtn("Change the gradient") + "<button class=\"imini\" data-solid>Solid</button>" if grad else "<input type=\"color\" data-c=\"fill\" data-alpha data-a=\"" + al(f) + "\" value=\"" + hex(f) + "\"><input type=\"text\" data-ct=\"fill\" value=\"" + (ftxt(f) if f else "") + "\" placeholder=\"none\" maxlength=\"8\"><button class=\"imini\" data-nofill title=\"No fill\">None</button>" + gbtn("Gradient fill")) + "</div>")
        h += section("Stroke", "<div class=\"ifill\"><input type=\"color\" data-c=\"stroke\" data-alpha data-a=\"" + al(e.stroke) + "\" value=\"" + hex(e.stroke) + "\"><input type=\"text\" data-ct=\"stroke\" value=\"" + (ftxt(e.stroke) if typeof(e.stroke) == "string" else "") + "\" placeholder=\"none\" maxlength=\"8\">" + num("Weight", "sw", e.sw or 0, False, 1) + "</div>")
    if e.type == "image":
        h += section("Picture", "<div class=\"irow\"><button class=\"imini\" data-rmbg title=\"Make the background see-through: green screen, white backdrop, any plain color\">Remove background</button>" + ("<button class=\"imini\" data-restorebg>Bring back the original</button>" if e.orig else "") + "</div>")
    if one and (e.type == "text" or e.type == "image" or e.type == "shape"):
        var wo = PL.warpOn and PL.warpOn(e)
        h += section("Warp", "<div class=\"irow\"><button class=\"imini" + (" on" if wo else "") + "\" data-warp-edit title=\"Bend it with a net of points you drag on the picture\">" + ("Edit warp" if wo else "Warp...") + "</button>" + ("<button class=\"imini\" data-warp-clear>Remove warp</button>" if wo else "") + "</div>")
    def map_f(f):
        return "<span class=\"ifx" + (" off" if f.on == False else "") + "\">" + (window.PL.FXKINDS[f.k].name if window.PL.FXKINDS[f.k] else f.k) + "</span>"
    fl = (e.fxs or []).map(map_f).join("")
    h += section("Effects", ("<div class=\"ifxl\">" + fl + "</div>" if fl else "") + "<div class=\"irow\"><button class=\"imini\" data-openfx>" + ("Edit effects" if fl else "Add effects") + "</button></div>")
    if one and window.PallyProto:
        h += PallyProto.panel(e)
    return h
DEF = ["#000000", "#ffffff", "#ff8a1f", "#ef4444", "#f59e0b", "#eab308", "#84cc16", "#10b981", "#06b6d4", "#3b82f6", "#6366f1", "#8b5cf6", "#ec4899", "#64748b", "#94a3b8", "#e2e8f0"]
def curColor():
    var e = sels()[0]
    if not e:
        return "#ff8a1f"
    c = e.color if e.type == "text" else e.fill
    return c if typeof(c) == "string" else "#ff8a1f"
def setColor(c):
    l = sels()
    if not l.length:
        X and X.toast and X.toast("Pick something to paint first!")
        return
    def each_e_2(e):
        if e.type == "text":
            e.color = c
        elif e.type == "shape" and not e.open:
            e.fill = c
        elif e.type == "shape" and e.open:
            e.stroke = c
    l.forEach(each_e_2)
    P.drawPage()
    P.select(P.sel())
    P.commit()
def hsl(c):
    r = parseInt(hex(c).slice(1, 3), 16) / 255
    g = parseInt(hex(c).slice(3, 5), 16) / 255
    b = parseInt(hex(c).slice(5, 7), 16) / 255
    mx = Math.max(r, g, b)
    mn = Math.min(r, g, b)
    l = (mx + mn) / 2
    h = 0
    s = 0
    if mx != mn:
        var d = mx - mn
        s = d / (2 - mx - mn) if l > .5 else d / (mx + mn)
        h = (g - b) / d + (6 if g < b else 0) if mx == r else ((b - r) / d + 2 if mx == g else (r - g) / d + 4)
        h *= 60
    return [Math.round(h), Math.round(s * 100), Math.round(l * 100)]
def fromHsl(h, s, l):
    s /= 100
    l /= 100
    def fn_n(n):
        return (n + h / 30) % 12
    def fn_n_2(n):
        return l - a * Math.max(-1, Math.min(k(n) - 3, Math.min(9 - k(n), 1)))
    k = fn_n
    a = s * Math.min(l, 1 - l)
    f = fn_n_2
    def fn_v(v):
        return ("0" + Math.round(v * 255).toString(16)).slice(-2)
    x = fn_v
    return "#" + x(f(0)) + x(f(8)) + x(f(4))
def swatches():
    def map_c_2(c):
        return "<button class=\"swb\" data-sw=\"" + c + "\" title=\"" + c + "\" style=\"--c:" + c + "\"></button>"
    st = P.doc().colorStyles or []
    h = "<div class=\"swg\">" + DEF.concat(st).map(map_c_2).join("") + "<button class=\"swb add\" data-swadd title=\"Save the color of the picked thing\">+</button></div>"
    return h
def colorTab():
    c = curColor()
    t = hsl(c)
    return "<div class=\"clr\"><div class=\"clrrow\"><span>Hue</span><input type=\"range\" class=\"hue\" data-hsl=\"0\" min=\"0\" max=\"360\" value=\"" + t[0] + "\"><b>" + t[0] + "</b></div><div class=\"clrrow\"><span>Saturation</span><input type=\"range\" class=\"sat\" data-hsl=\"1\" min=\"0\" max=\"100\" value=\"" + t[1] + "\" style=\"--h:" + t[0] + "\"><b>" + t[1] + "</b></div><div class=\"clrrow\"><span>Lightness</span><input type=\"range\" class=\"lig\" data-hsl=\"2\" min=\"0\" max=\"100\" value=\"" + t[2] + "\" style=\"--h:" + t[0] + "\"><b>" + t[2] + "</b></div><div class=\"ifill\" style=\"margin-top:10px\"><input type=\"color\" data-pick value=\"" + hex(c) + "\"><input type=\"text\" data-hexin value=\"" + hex(c).toUpperCase().slice(1) + "\" maxlength=\"6\"></div></div>"
def navTab():
    z = +$("zoom").value if $("zoom") else 100
    return "<div class=\"nav\"><canvas id=\"navc\" width=\"250\" height=\"150\"></canvas></div><div class=\"navz\"><button class=\"ib sm\" data-nz=\"out\" title=\"Zoom out\">" + V("minus") + "</button><input type=\"range\" id=\"navzr\" min=\"1\" max=\"400\" value=\"" + z + "\"><b id=\"navzp\">" + z + "%</b><button class=\"ib sm\" data-nz=\"in\" title=\"Zoom in\">" + V("plus") + "</button></div>"
navTimer = 0
def drawNav():
    c = $("navc")
    if not c or not window.PL or not PL.renderPage:
        return
    p = pg()
    k = Math.min(250 / p.w, 150 / p.h)
    w = Math.max(1, Math.round(p.w * k))
    h = Math.max(1, Math.round(p.h * k))
    def render_page_fn_id(id):
        return (P.IMG() or {})[id]
    def then_cv(cv):
        cc = $("navc")
        if not cc:
            return
        cc.width = w
        cc.height = h
        cc.getContext("2d").drawImage(cv, 0, 0)
    def on_error():
        pass
    PL.renderPage(p, k, render_page_fn_id).then(then_cv).catch(on_error)
def libTab():
    cs = X.comps() if X and X.comps else {}
    ks = Object.keys(cs)
    def map_k(k):
        return "<button class=\"lib\" data-lib=\"" + k + "\"><span class=\"th t\">" + V("component") + "</span><b>" + esc(cs[k].name) + "</b><small>" + Math.round(cs[k].w) + " × " + Math.round(cs[k].h) + "</small></button>"
    return "<div class=\"libl\">" + ks.map(map_k).join("") + "</div>" if ks.length else "<p class=\"ihint\" style=\"padding:6px\">Components you make with the Components tool live here. Click one to place a copy!</p>"
def thumb(e):
    if e.type == "adjust":
        return "<span class=\"th adjth\"><i style=\"background:#1e1e21;border-style:dashed\"></i></span>" if e.kind == "clear" else "<span class=\"th adjth\"><i></i></span>"
    if e.type == "text":
        return "<span class=\"th t\">T</span>"
    if e.type == "image":
        var src = e.src or (P.IMG() or {})[e.img]
        return "<span class=\"th\" style=\"background-image:url(" + (src if src else "") + ")\"></span>"
    if e.type == "chip":
        def keep_p(p):
            return p.type == "shape" and p.fill
        var f0 = (e.parts or []).filter(keep_p)[0]
        e = {"fill": f0.fill if f0 else None, "stroke": None, "shape": "rect"}
    f = e.fill
    bg = f if typeof(f) == "string" else (window.PL.cssGrad(f, 100, 100) if f and (f.c1 or f.kind == "pattern") else "transparent")
    return "<span class=\"th\" style=\"background:" + bg + ";" + ("box-shadow:inset 0 0 0 2px " + e.stroke + ";" if e.stroke and typeof(e.stroke) == "string" else "") + ("border-radius:50%" if e.shape == "circle" else "") + "\"></span>"
kindF = "all"
collapsedG = {}
lyAnchor = None
def kindOf(e):
    return "text" if e.type == "text" else ("image" if e.type == "image" else ("adjust" if e.type == "adjust" else ("path" if e.shape == "path" else "shape")))
def nameOf(e):
    return String(e.name).slice(0, 40) if e.name else ("Adjustment" if e.type == "adjust" else ((e.text or "Text").replace(regex(r"\s+", "g"), " ").slice(0, 26) if e.type == "text" else ("Picture" if e.type == "image" else ("Path" if e.shape == "path" else (window.PL.SHAPES[e.shape] or {}).name or "Shape"))))
def row(e, ids, ind):
    dp = 1 if ind == True else +ind or 0
    return "<div class=\"lyr" + (" on" if ids.indexOf(e.id) >= 0 else "") + (" hid" if e.hidden else "") + (" ind" if dp else "") + "\"" + (" style=\"margin-left:" + dp * 16 + "px\"" if dp else "") + " draggable=\"true\" data-id=\"" + e.id + "\"><button class=\"eye\" data-hid title=\"Hide or show\">" + V("eye") + "</button>" + thumb(e) + "<span class=\"nm\">" + esc(nameOf(e)) + "</span><button class=\"lk" + (" on" if e.locked else "") + "\" data-lk title=\"Lock or unlock\">" + V("lock" if e.locked else "lock-open") + "</button></div>"
def layers():
    p = pg()
    ids = P.sel()
    e0 = sels()[0]
    list = p.els.slice().reverse()
    seenG = {}
    gi = 0
    def map_k_2(k):
        return "<option value=\"" + k[0] + "\"" + (" selected" if kindF == k[0] else "") + ">" + k[1] + "</option>"
    h = "<div class=\"lyk\"><label class=\"ifd\"><i>Kind</i><select id=\"lykind\">" + [["all", "All"], ["shape", "Shapes"], ["path", "Paths"], ["text", "Text"], ["image", "Pictures"], ["adjust", "Adjustments"]].map(map_k_2).join("") + "</select></label></div>"
    def map_b_2(b):
        return "<option" + (" selected" if e0 and (e0.blend or "normal") == b else "") + ">" + b + "</option>"
    h += "<div class=\"lybar\"><label class=\"ifd\"><i>Blend</i><select data-k=\"blend\"" + ("" if e0 and e0.type != "adjust" else " disabled") + ">" + ["normal", "multiply", "screen", "overlay", "darken", "lighten", "color-dodge", "color-burn", "hard-light", "soft-light", "difference", "exclusion", "hue", "saturation", "color", "luminosity"].map(map_b_2).join("") + "</select></label><label class=\"ifd\"><i>Opacity</i><input type=\"number\" data-k=\"opacity\" value=\"" + (Math.round((1 if e0.opacity == None else e0.opacity) * 100) if e0 else 100) + "\"" + ("" if e0 else " disabled") + "><i>%</i></label></div>"
    h += "<div class=\"lylock\"><span>Lock</span><button data-lockall class=\"" + ("on" if e0 and e0.locked else "") + "\" title=\"Lock everything about the picked layers\">" + V("lock") + "</button><button data-lockpos class=\"" + ("on" if e0 and e0.lockPos else "") + "\" title=\"Lock the position only\">" + V("move") + "</button></div><div class=\"ilist\" id=\"lylist\">"
    if PL.gRepair:
        PL.gRepair(p)
    folderIdx = 0
    def fn_g(g, depth):
        def keep_x_2(x):
            return PL.gHas(p, x, g)
        def any_x(x):
            return ids.indexOf(x.id) >= 0
        mem = list.filter(keep_x_2)
        col = not not collapsedG[g]
        anyOn = mem.some(any_x)
        nm = p.gn and p.gn[g] or "Group " + (++folderIdx)
        out = ""
        def all_x(x):
            return x.hidden
        out += "<div class=\"lyr fold" + (" on" if anyOn else "") + (" hid" if mem.every(all_x) else "") + "\" draggable=\"true\" style=\"margin-left:" + depth * 16 + "px\" data-g=\"" + g + "\"><button class=\"eye\" data-ghid title=\"Hide or show the group\">" + V("eye") + "</button><button class=\"chev" + (" c" if col else "") + "\" data-gcol title=\"Open or close\"><svg viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.8\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><path d=\"M6 9l6 6 6-6\"/></svg></button><span class=\"th t\">" + V("folder") + "</span><span class=\"nm\" data-gname><b>" + esc(nm) + "</b></span></div>"
        if col:
            return out
        seen = {}
        def each_m(m):
            if m.g == g:
                out += row(m, ids, depth + 1)
                return
            c = PL.gChain(p, m)
            k = c.indexOf(g)
            child = c[k - 1] if k > 0 else None
            if not child or seen[child]:
                return
            seen[child] = 1
            out += folder(child, depth + 1)
        mem.forEach(each_m)
        return out
    folder = fn_g
    rootSeen = {}
    def each_e_3(e):
        if kindF != "all" and kindOf(e) != kindF:
            return
        if e.g and kindF == "all":
            var o = PL.gOuter(p, e)
            if rootSeen[o]:
                return
            rootSeen[o] = 1
            h += folder(o, 0)
            return
        h += row(e, ids, False)
    list.forEach(each_e_3)
    h += "</div>" + ("" if p.els.length else "<p class=\"ihint\">Nothing on this page yet. Draw something with the tools on the left!</p>")
    h += "<div class=\"lyact\"><button data-la=\"group\" title=\"Group the picked layers\">" + V("folder") + "</button><button data-la=\"fx\" title=\"Layer Style (effects)\">" + V("sparkles") + "</button><button data-la=\"adj\" title=\"New adjustment layer\">" + V("contrast") + "</button><button data-la=\"new\" title=\"New rectangle\">" + V("plus") + "</button><button data-la=\"dup\" title=\"Duplicate\">" + V("copy") + "</button><button data-la=\"del\" title=\"Delete\">" + V("trash") + "</button></div>"
    return h
def pagesTab():
    d = P.doc()
    p = pg()
    bg = p.bg.c if p.bg and p.bg.t == "solid" else "#ffffff"
    h = "<div class=\"ihd\"><b>Pages</b><button class=\"iadd\" id=\"ipadd\" title=\"Add a page\">" + V("plus") + "</button></div><div class=\"ilist\">"
    def each_q(q, i):
        h += "<div class=\"lyr pgrow" + (" on" if i == d.cur else "") + "\" data-pg=\"" + i + "\"><span class=\"th t\">" + (i + 1) + "</span><span class=\"nm\">Page " + (i + 1) + "</span></div>"
    d.pages.forEach(each_q)
    return h + "</div>" + section("Page", "<div class=\"irow\">" + num("W", "pw", p.w, True) + num("H", "ph", p.h, True) + "<button class=\"imini\" id=\"irs\" title=\"Change the page size\">Resize</button></div><div class=\"ifill\" style=\"margin-top:8px\"><input type=\"color\" id=\"ibg\" value=\"" + hex(bg) + "\"><input type=\"text\" id=\"ibgt\" value=\"" + hex(bg).toUpperCase().slice(1) + "\" maxlength=\"6\"></div>") + (PallyProto.panel(None) if window.PallyProto else "")
# ---------- the three places ----------
work = $("work")
props = el("div", "props")
props.id = "props"
props.innerHTML = "<div class=\"pph\"><b>Properties</b><span class=\"ppk\"></span><button class=\"ppb\" data-pc title=\"Collapse\">" + V("minus") + "</button></div><div class=\"ppb2\"></div>"
document.body.appendChild(props)
propsBody = props.querySelector(".ppb2")
propsKind = props.querySelector(".ppk")
box.innerHTML = "<section class=\"pn\" id=\"pnsw\"><div class=\"itabs\"><button data-st=\"swatches\">Swatches</button><button data-st=\"color\">Color</button><button data-st=\"navigator\">Navigator</button><button data-st=\"libraries\">Libraries</button><i class=\"tab-ind\"></i></div><div class=\"ibody\"></div></section><section class=\"pn grow\" id=\"pnly\"><div class=\"itabs\"><button data-lt=\"layers\">Layers</button><button data-lt=\"pages\">Pages</button><i class=\"tab-ind\"></i></div><div class=\"ibody\"></div></section>"
swBox = box.querySelector("#pnsw")
lyBox = box.querySelector("#pnly")
def ind(panel):
    t = panel.querySelector(".itabs")
    i = t.querySelector(".tab-ind")
    b = t.querySelector("button.on")
    if b:
        i.style.width = b.offsetWidth + "px"
        i.style.transform = "translateX(" + b.offsetLeft + "px)"
collapsed = False
try:
    collapsed = localStorage.getItem("pally_props_collapsed") == "1"
except Exception as e:
    pass
def renderProps():
    has = sels().length > 0
    props.classList.toggle("show", has)
    props.classList.toggle("collapsed", collapsed)
    if has:
        var l = sels()
        var e = l[0]
        propsKind.textContent = l.length + " things" if l.length > 1 else ("Adjustment" if e.type == "adjust" else ("Text" if e.type == "text" else ("Picture" if e.type == "image" else ("Path" if e.shape == "path" else "Shape"))))
        propsBody.innerHTML = design().replace(regex(r'<div class="ihead">.*?<\/div>', ""), "")
        wire(props)
def renderSw():
    def each_b(b):
        b.classList.toggle("on", b.dataset.st == swTab)
    swBox.querySelectorAll("[data-st]").forEach(each_b)
    swBox.querySelector(".ibody").innerHTML = swatches() if swTab == "swatches" else (colorTab() if swTab == "color" else (navTab() if swTab == "navigator" else libTab()))
    ind(swBox)
    wireSw()
def renderLy():
    def each_b_2(b):
        b.classList.toggle("on", b.dataset.lt == lyTab)
    lyBox.querySelectorAll("[data-lt]").forEach(each_b_2)
    lyBox.querySelector(".ibody").innerHTML = layers() if lyTab == "layers" else pagesTab()
    ind(lyBox)
    wire(lyBox)
    wireLy()
dtab = el("div", "doctab")
if work:
    work.appendChild(dtab)
zi = el("span", "zinfo")
zb = $("zoombar")
if zb:
    zb.appendChild(zi)
def render():
    renderProps()
    renderSw()
    renderLy()
    d = P.doc()
    p = pg()
    dtab.innerHTML = esc(d.name or "Untitled design") + " <i>" + ("Whiteboard" if p.wb else ("Slide " + (d.cur + 1) + " of " + d.pages.length if p.sl else p.w + " × " + p.h)) + "</i>"
    zi.textContent = "Whiteboard · endless canvas" if p.wb else p.w + " × " + p.h + " px · " + ("Slide " if p.sl else "Page ") + (d.cur + 1) + " of " + d.pages.length
    lastSig = sig()
def each_b_3(b):
    def onclick_2():
        swTab = b.dataset.st
        renderSw()
    b.onclick = onclick_2
swBox.querySelectorAll("[data-st]").forEach(each_b_3)
def each_b_4(b):
    def onclick_3():
        lyTab = b.dataset.lt
        renderLy()
    b.onclick = onclick_3
lyBox.querySelectorAll("[data-lt]").forEach(each_b_4)
def onclick_4():
    collapsed = not collapsed
    props.classList.toggle("collapsed", collapsed)
    try:
        localStorage.setItem("pally_props_collapsed", "1" if collapsed else "0")
    except Exception as e:
        pass
props.querySelector("[data-pc]").onclick = onclick_4
# drag the panel by its header: anywhere in the window, on top of the menus too
def fn_2():
    h = props.querySelector(".pph")
    pos = None
    try:
        pos = JSON.parse(localStorage.getItem("pally_props_pos2") or "null")
    except Exception as e:
        pass
    def clamp():
        r = props.getBoundingClientRect()
        x = Math.max(6, Math.min(innerWidth - Math.min(r.width, 300) - 6, r.left))
        y = Math.max(6, Math.min(innerHeight - 50, r.top))
        props.style.left = x + "px"
        props.style.top = y + "px"
    def home():
        w = work.getBoundingClientRect() if work else {"right": innerWidth, "top": 120}
        props.style.left = Math.max(6, w.right - 300 - 64) + "px"
        props.style.top = w.top + 52 + "px"
    if pos:
        props.style.left = pos.x + "px"
        props.style.top = pos.y + "px"
    else:
        home()
    props.style.right = "auto"
    setTimeout(clamp, 0)
    def on_resize():
        if not pos:
            home()
        clamp()
    window.addEventListener("resize", on_resize)
    def onpointerdown_2(ev):
        if ev.target.closest("button"):
            return
        r = props.getBoundingClientRect()
        ox = ev.clientX - r.left
        oy = ev.clientY - r.top
        h.setPointerCapture(ev.pointerId)
        props.classList.add("drag")
        def onpointermove_2(e):
            props.style.left = Math.max(6, Math.min(innerWidth - r.width - 6, e.clientX - ox)) + "px"
            props.style.top = Math.max(6, Math.min(innerHeight - 50, e.clientY - oy)) + "px"
        h.onpointermove = onpointermove_2
        def onpointerup_2():
            h.onpointermove = None
            props.classList.remove("drag")
            pos = {"x": parseInt(props.style.left, 10), "y": parseInt(props.style.top, 10)}
            try:
                localStorage.setItem("pally_props_pos2", JSON.stringify(pos))
            except Exception as e:
                pass
        h.onpointerup = onpointerup_2
    h.onpointerdown = onpointerdown_2
    def ondblclick_2():
        pos = None
        try:
            localStorage.removeItem("pally_props_pos2")
        except Exception as e:
            pass
        home()
    h.ondblclick = ondblclick_2
fn_2()
def wireSw():
    def each_b_5(b):
        def onclick_5():
            setColor(b.dataset.sw)
        b.onclick = onclick_5
    swBox.querySelectorAll("[data-sw]").forEach(each_b_5)
    def each_b_6(b):
        def onclick_6():
            c = X.comps()[b.dataset.lib]
            p = pg()
            X.place(b.dataset.lib, {"x": Math.round(p.w / 2 - c.w / 2), "y": Math.round(p.h / 2 - c.h / 2)})
        b.onclick = onclick_6
    swBox.querySelectorAll("[data-lib]").forEach(each_b_6)
    zr = $("navzr")
    if zr:
        var zz = $("zoom")
        def oninput_2():
            if zz:
                zz.value = zr.value
                zz.dispatchEvent(Event("input", {"bubbles": True}))
            $("navzp").textContent = zr.value + "%"
        zr.oninput = oninput_2
        def each_b_7(b):
            def onclick_7():
                bt = $("zin" if b.dataset.nz == "in" else "zout")
                if bt:
                    bt.click()
                def later():
                    v = zz.value if zz else 100
                    zr.value = v
                    $("navzp").textContent = Math.round(v) + "%"
                setTimeout(later, 60)
            b.onclick = onclick_7
        swBox.querySelectorAll("[data-nz]").forEach(each_b_7)
        drawNav()
    add = swBox.querySelector("[data-swadd]")
    if add:
        def onclick_8():
            c = curColor()
            d = P.doc()
            d.colorStyles = d.colorStyles or []
            if d.colorStyles.indexOf(c) < 0 and DEF.indexOf(c) < 0:
                d.colorStyles.push(c)
            P.commit()
            renderSw()
        add.onclick = onclick_8
    rg = swBox.querySelectorAll("[data-hsl]")
    def each_r(r):
        def oninput_3():
            v = []
            def each_x(x):
                v.push(+x.value)
            rg.forEach(each_x)
            def each_x_2(x):
                x.style.setProperty("--h", v[0])
                x.nextSibling.textContent = x.value
            rg.forEach(each_x_2)
            c = fromHsl(v[0], v[1], v[2])
            var he = swBox.querySelector("[data-hexin]")
            var pk = swBox.querySelector("[data-pick]")
            if he:
                he.value = c.toUpperCase().slice(1)
            if pk:
                pk.value = c
            setColor(c)
        r.oninput = oninput_3
    rg.forEach(each_r)
    pk = swBox.querySelector("[data-pick]")
    if pk:
        def oninput_4():
            setColor(pk.value)
        pk.oninput = oninput_4
    he = swBox.querySelector("[data-hexin]")
    if he:
        def onchange_2():
            v = he.value.replace("#", "")
            if regex(r"^[0-9a-f]{6}$", "i").test(v):
                setColor("#" + v)
                renderSw()
        he.onchange = onchange_2
def adjMenu(anchor):
    if not X or not X.open:
        return
    def map_k_3(k):
        return "<button data-adj=\"" + k + "\"><i></i>" + PL.ADJ[k].name + "</button>"
    def open_fn_pp(pp):
        def each_b_8(b):
            def onclick_9():
                addAdjust(b.dataset.adj)
                X.closePop()
            b.onclick = onclick_9
        pp.querySelectorAll("[data-adj]").forEach(each_b_8)
    X.open(anchor, "<h5>New adjustment layer</h5><div class=\"pro-list\">" + PL.ADJLIST.map(map_k_3).join("") + "<button data-adj=\"clear\"><i style=\"background:#8a8a92\"></i>Clear<small>stops effects above</small></button></div><p class=\"pro-none\">With layers picked, the adjustment changes only those layers. With nothing picked it changes everything below it, never the page background. A Clear layer stops adjustments above it from reaching the layers under it!</p>", open_fn_pp)
def addAdjust(kind):
    def keep_id(id):
        def keep_q(q):
            return q.id == id
        x = p.els.filter(keep_q)[0]
        return x and x.type != "adjust"
    p = pg()
    var e = PL.adjNew(kind, p)
    ids = P.sel().filter(keep_id)
    at = p.els.length
    if ids.length:
        def map_id(id):
            def map_x_2(x):
                return x.id
            return p.els.map(map_x_2).indexOf(id)
        var i = Math.max.apply(0, ids.map(map_id))
        if i >= 0:
            at = i + 1
        if kind != "clear":
            e.apply = "pick"
            e.pick = ids.slice()
    p.els.splice(at, 0, e)
    P.drawPage()
    P.select([e.id])
    P.commit()
    render()
window.PallyAdjustAdd = addAdjust
window.PallyAdjustMenu = adjMenu
def wireLy():
    ks = lyBox.querySelector("#lykind")
    if ks:
        def onchange_3():
            kindF = ks.value
            renderLy()
        ks.onchange = onchange_3
    def each_b_9(b):
        def onclick_10():
            a = b.dataset.la
            if a == "adj":
                adjMenu(b)
            elif a == "fx":
                if window.PallyLayerStyle:
                    PallyLayerStyle()
            elif a == "group":
                var l = sels()
                if l.length < 2:
                    X.toast("Pick two or more layers to group them!")
                    return
                PL.groupEls(pg(), l)
                PL.gNormalize(pg())
                P.drawPage()
                P.commit()
                render()
            elif a == "new":
                P.addShape("rect")
            elif a == "dup":
                document.dispatchEvent(KeyboardEvent("keydown", {"key": "d", "ctrlKey": True, "bubbles": True}))
            elif a == "del":
                document.dispatchEvent(KeyboardEvent("keydown", {"key": "Delete", "bubbles": True}))
        b.onclick = onclick_10
    lyBox.querySelectorAll("[data-la]").forEach(each_b_9)
    def each_b_10(b):
        def onclick_11():
            def all_e(e):
                return e.locked
            l = sels()
            to = not l.every(all_e)
            def each_e_4(e):
                e.locked = to
            l.forEach(each_e_4)
            P.drawPage()
            P.commit()
            render()
        b.onclick = onclick_11
    lyBox.querySelectorAll("[data-lockall]").forEach(each_b_10)
    def each_b_11(b):
        def onclick_12():
            def all_e_2(e):
                return e.lockPos
            l = sels()
            to = not l.every(all_e_2)
            def each_e_5(e):
                e.lockPos = to
            l.forEach(each_e_5)
            P.commit()
            render()
        b.onclick = onclick_12
    lyBox.querySelectorAll("[data-lockpos]").forEach(each_b_11)
    def each_r_2(r):
        def onclick_13(ev):
            g = r.dataset.g
            p = pg()
            if ev.target.closest("[data-gcol]"):
                collapsedG[g] = not collapsedG[g]
                renderLy()
                return
            l = PL.gMembers(p, g)
            if ev.target.closest("[data-ghid]"):
                def all_x_2(x):
                    return x.hidden
                var to = not l.every(all_x_2)
                def each_x_3(x):
                    x.hidden = to
                l.forEach(each_x_3)
                P.drawPage()
                P.commit()
                render()
                return
            def map_x_3(x):
                return x.id
            ids = l.map(map_x_3)
            cur = P.sel()
            def keep_i(i):
                return cur.indexOf(i) < 0
            P.select(cur.concat(ids.filter(keep_i)) if ev.shiftKey or ev.ctrlKey or ev.metaKey else ids)
        r.onclick = onclick_13
    lyBox.querySelectorAll(".fold").forEach(each_r_2)
    wireRename(lyBox)
    list = lyBox.querySelector("#lylist")
    if not list:
        return
    drag = None
    def fn_r(r, ev):
        rc = r.getBoundingClientRect()
        y = (ev.clientY - rc.top) / rc.height
        return "t" if y < 0.25 else ("b" if y > 0.75 else "in")
    zone = fn_r
    def fn_3():
        def each_x_4(x):
            x.classList.remove("over-t", "over-b", "over-in")
        list.querySelectorAll(".lyr").forEach(each_x_4)
    clearOver = fn_3
    def each_r_3(r):
        def ondragstart_2(ev):
            drag = {"g": r.dataset.g} if r.dataset.g else {"id": r.dataset.id}
            r.classList.add("dragging")
            ev.dataTransfer.effectAllowed = "move"
            try:
                ev.dataTransfer.setData("text/plain", r.dataset.g or r.dataset.id)
            except Exception as e:
                pass
        r.ondragstart = ondragstart_2
        def ondragend_2():
            r.classList.remove("dragging")
            clearOver()
            drag = None
        r.ondragend = ondragend_2
        def ondragover_2(ev):
            ev.preventDefault()
            z = zone(r, ev)
            r.classList.toggle("over-t", z == "t")
            r.classList.toggle("over-b", z == "b")
            r.classList.toggle("over-in", z == "in")
        r.ondragover = ondragover_2
        def ondragleave_2():
            r.classList.remove("over-t", "over-b", "over-in")
        r.ondragleave = ondragleave_2
        def ondrop_2(ev):
            ev.preventDefault()
            z = zone(r, ev)
            clearOver()
            if not drag:
                return
            d = drag
            drag = None
            layerDrop(d, {"g": r.dataset.g} if r.dataset.g else {"id": r.dataset.id}, z)
        r.ondrop = ondrop_2
    list.querySelectorAll(".lyr").forEach(each_r_3)
# drag and drop in the layer list: beside a row reorders (and joins that row's group), onto the middle of a group puts it inside, onto the middle of a layer makes a group of the two
def layerDrop(d, t, z):
    def fn_id_2(id):
        def keep_x_3(x):
            return x.id == id
        return p.els.filter(keep_x_3)[0]
    p = pg()
    byId = fn_id_2
    p.gp = p.gp or {}
    p.gn = p.gn or {}
    dragEls = PL.gMembers(p, d.g) if d.g else [byId(d.id)].filter(Boolean)
    if not dragEls.length:
        return
    tEls = PL.gMembers(p, t.g) if t.g else [byId(t.id)].filter(Boolean)
    if not tEls.length:
        return
    def fn_g_2(g, of):
        n = 0
        while g and (n++) < 60:
            if g == of:
                return True
            g = p.gp[g]
        return False
    inside = fn_g_2
    if d.g and (d.g == t.g or t.g and inside(t.g, d.g)):
        if z == "in":
            return
    if not d.g and t.id == d.id:
        return
    if d.g and not t.g and dragEls.indexOf(tEls[0]) >= 0:
        return
    if d.g and t.id and PL.gHas(p, tEls[0], d.g):
        return
    # where the dragged thing belongs afterwards: a group it moves into (or the group of the row it lands beside)
    joinG = None
    makeNew = False
    if z == "in":
        if t.g:
            joinG = t.g
        elif tEls[0].g:
            joinG = tEls[0].g
        else:
            makeNew = True
    else:
        joinG = p.gp[t.g] or None if t.g else tEls[0].g or None
    if joinG and d.g and inside(joinG, d.g):
        return
    # the stack: take the dragged elements out, put them back next to the target (list is top first, so "above" means after in the array)
    def keep_x_4(x):
        return dragEls.indexOf(x) < 0
    p.els = p.els.filter(keep_x_4)
    def map_x_4(x):
        return p.els.indexOf(x)
    def keep_i_2(i):
        return i >= 0
    tIdx = tEls.map(map_x_4).filter(keep_i_2)
    lo = Math.min.apply(None, tIdx)
    hi = Math.max.apply(None, tIdx)
    at = hi + 1 if z == "t" else (lo if z == "b" else hi + 1)
    p.els.splice(at, 0, *dragEls)
    if makeNew:
        var G = PL.uid()
        def each_x_5(x):
            if not x.g:
                x.g = G
        tEls.forEach(each_x_5)
        if d.g:
            p.gp[d.g] = G
        else:
            dragEls[0].g = G
    elif d.g:
        if joinG:
            p.gp[d.g] = joinG
        else:
            del p.gp[d.g]
    else:
        if joinG:
            dragEls[0].g = joinG
        else:
            del dragEls[0].g
    PL.gNormalize(p)
    P.drawPage()
    def map_x_5(x):
        return x.id
    P.select(dragEls.map(map_x_5))
    P.commit()
    renderLy()
# double-click a name to change it
def wireRename(box):
    def each_nm(nm):
        def ondblclick_3(ev):
            ev.stopPropagation()
            ev.preventDefault()
            def keep_x_5(x):
                return x.id == r.dataset.id
            r = nm.closest(".lyr")
            g = r.dataset.g
            p = pg()
            var e = None if g else p.els.filter(keep_x_5)[0]
            if not g and not e:
                return
            cur = p.gn and p.gn[g] or nm.textContent if g else nameOf(e)
            inp = document.createElement("input")
            inp.type = "text"
            inp.className = "lyrename"
            inp.value = cur
            inp.maxLength = 60
            r.draggable = False
            nm.textContent = ""
            nm.appendChild(inp)
            inp.focus()
            inp.select()
            done = False
            def fn_ok(ok):
                if done:
                    return
                done = True
                v = inp.value.trim().slice(0, 60)
                if ok:
                    if g:
                        p.gn = p.gn or {}
                        if v:
                            p.gn[g] = v
                        else:
                            del p.gn[g]
                    elif v and v != nameOf(e):
                        e.name = v
                    elif not v:
                        del e.name
                    P.commit()
                renderLy()
            finish = fn_ok
            def onkeydown_2(k):
                k.stopPropagation()
                if k.key == "Enter":
                    finish(True)
                elif k.key == "Escape":
                    finish(False)
            inp.onkeydown = onkeydown_2
            def onblur_2():
                finish(True)
            inp.onblur = onblur_2
            def onclick_14(k):
                k.stopPropagation()
            inp.onclick = onclick_14
            def ondblclick_4(k):
                k.stopPropagation()
            inp.ondblclick = ondblclick_4
            def onmousedown_2(k):
                k.stopPropagation()
            inp.onmousedown = onmousedown_2
        nm.ondblclick = ondblclick_3
    box.querySelectorAll(".lyr:not(.pgrow) .nm").forEach(each_nm)
def alignSel(a):
    l = sels()
    p = pg()
    if not l.length:
        return
    def map_q_5(q):
        return q.x
    def map_q_6(q):
        return q.y
    def map_q_7(q):
        return q.x + q.w
    def map_q_8(q):
        return q.y + q.h
    bb = {"x": Math.min.apply(0, l.map(map_q_5)), "y": Math.min.apply(0, l.map(map_q_6)), "x2": Math.max.apply(0, l.map(map_q_7)), "y2": Math.max.apply(0, l.map(map_q_8))} if l.length > 1 else {"x": 0, "y": 0, "x2": p.w, "y2": p.h}
    def each_e_6(e):
        if a == "l":
            e.x = bb.x
        if a == "c":
            e.x = Math.round((bb.x + bb.x2) / 2 - e.w / 2)
        if a == "r":
            e.x = bb.x2 - e.w
        if a == "t":
            e.y = bb.y
        if a == "m":
            e.y = Math.round((bb.y + bb.y2) / 2 - e.h / 2)
        if a == "b":
            e.y = bb.y2 - e.h
    l.forEach(each_e_6)
    P.drawPage()
    P.select(P.sel())
    P.commit()
    render()
def wire(box):
    def fn_4():
        return sels()[0]
    ae = fn_4
    def each_r_4(r):
        def oninput_5():
            o = {}
            o[r.dataset.adr] = +r.value
            apply2(o, True)
            n = box.querySelector("[data-adn=\"" + r.dataset.adr + "\"]")
            if n:
                n.value = r.value
        r.oninput = oninput_5
        def onchange_4():
            P.commit()
        r.onchange = onchange_4
    box.querySelectorAll("[data-adr]").forEach(each_r_4)
    def each_n(n):
        def onchange_5():
            o = {}
            o[n.dataset.adn] = +n.value
            apply2(o)
            r = box.querySelector("[data-adr=\"" + n.dataset.adn + "\"]")
            if r:
                r.value = n.value
        n.onchange = onchange_5
    box.querySelectorAll("[data-adn]").forEach(each_n)
    def each_c(c):
        def onchange_6():
            o = {}
            o[c.dataset.adc] = c.checked
            apply2(o)
        c.onchange = onchange_6
    box.querySelectorAll("[data-adc]").forEach(each_c)
    av = box.querySelector("[data-adv]")
    if av:
        def onchange_7():
            apply2({"hidden": not av.checked})
        av.onchange = onchange_7
    aa = box.querySelector("[data-adapp]")
    if aa:
        def onclick_15(ev):
            b = ev.target.closest("button")
            if not b:
                return
            o = {"apply": b.dataset.v}
            if b.dataset.v == "pick" and not (ae().pick or []).length:
                var pp = pg()
                var at = pp.els.indexOf(ae())
                def keep_x_6(x):
                    return x.type != "adjust"
                def map_x_6(x):
                    return x.id
                o.pick = pp.els.slice(0, at).filter(keep_x_6).slice(-1).map(map_x_6)
            apply2(o)
            render()
        aa.onclick = onclick_15
    def each_c_2(c):
        def onchange_8():
            var e = ae()
            pk = (e.pick or []).slice()
            i = pk.indexOf(c.dataset.adpk)
            if c.checked and i < 0:
                pk.push(c.dataset.adpk)
            if not c.checked and i >= 0:
                pk.splice(i, 1)
            apply2({"pick": pk})
        c.onchange = onchange_8
    box.querySelectorAll("[data-adpk]").forEach(each_c_2)
    ap = box.querySelector("[data-adp]")
    if ap:
        def onchange_9():
            p = PRESETS_HS[+ap.value][1]
            if p:
                apply2(p)
                render()
        ap.onchange = onchange_9
    asv = box.querySelector("[data-adsave]")
    if asv:
        def onclick_16():
            var e = ae()
            PRESETS_HS.push(["Preset " + PRESETS_HS.length, {"hue": e.hue, "sat": e.sat, "light": e.light}])
            X and X.toast and X.toast("Preset saved!")
            render()
        asv.onclick = onclick_16
    def each_i(i):
        def onchange_10():
            k = i.dataset.k
            v = i.value if i.tagName == "SELECT" else +i.value
            if i.tagName != "SELECT" and isNaN(v):
                return
            o = {}
            if k == "opacity":
                o.opacity = Math.max(0, Math.min(1, v / 100))
            elif k == "w" or k == "h":
                o[k] = Math.max(1, v)
            elif k == "sw" or k == "radius" or k == "size":
                o[k] = Math.max(0, v)
            elif k == "bgblur":
                o[k] = Math.max(0, Math.min(100, v))
            elif k == "bgtinta":
                o[k] = Math.max(0, Math.min(100, v))
            else:
                o[k] = v
            apply(o)
        i.onchange = onchange_10
    box.querySelectorAll("input[type=number][data-k], select[data-k]").forEach(each_i)
    def each_i_2(i):
        def fn_quiet(quiet):
            var e = sels()[0]
            patch = {}
            v = i.value
            if not e:
                return
            if kind == "blur":
                patch.blur = Math.max(0, Math.min(100, +v or 0))
            elif kind == "tinto":
                patch.tinto = Math.max(0, Math.min(100, +v or 0)) / 100
            elif kind == "tintc":
                patch.tintc = hex(v)
            else:
                var t = v.trim().replace("#", "")
                if not regex(r"^[0-9a-f]{6}$", "i").test(t):
                    return
                patch.tintc = "#" + t.toLowerCase()
            if kind == "blur" and not patch.blur and not PL.bgOf(e).blurFx:
                return
            P.setProps({"fxs": PL.bgSet(e, patch)}, not not quiet)
        kind = i.dataset.bg
        set = fn_quiet
        def oninput_6():
            set(True)
        i.oninput = oninput_6
        def onchange_11():
            set(False)
            if kind == "tintt":
                render()
        i.onchange = onchange_11
    box.querySelectorAll("[data-bg]").forEach(each_i_2)
    def each_c_3(c):
        def oninput_7():
            o = {}
            full = PallyColor.val(c) if window.PallyColor else c.value
            o[c.dataset.c] = full
            apply(o)
            t = box.querySelector("[data-ct=" + c.dataset.c + "]")
            if t:
                t.value = ftxt(full)
        c.oninput = oninput_7
    box.querySelectorAll("[data-c]").forEach(each_c_3)
    def each_t(t):
        def onchange_12():
            v = t.value.trim().replace("#", "")
            o = {}
            if not v:
                o[t.dataset.ct] = None
            elif regex(r"^[0-9a-f]{6}([0-9a-f]{2})?$", "i").test(v):
                o[t.dataset.ct] = "#" + v.toLowerCase()
            else:
                return
            apply(o)
            render()
        t.onchange = onchange_12
    box.querySelectorAll("[data-ct]").forEach(each_t)
    nf = box.querySelector("[data-nofill]")
    if nf:
        def onclick_17():
            apply({"fill": None})
            render()
        nf.onclick = onclick_17
    def each_g(g):
        def onclick_18():
            if window.PallyGradPop:
                PallyGradPop(g)
        g.onclick = onclick_18
    box.querySelectorAll("[data-gp]").forEach(each_g)
    st2 = box.querySelector("[data-solid-t]")
    if st2:
        def onclick_19():
            apply({"color": "#ffffff"})
            render()
        st2.onclick = onclick_19
    so = box.querySelector("[data-solid]")
    if so:
        def onclick_20():
            apply({"fill": "#ff8a1f"})
            render()
        so.onclick = onclick_20
    def each_b_12(b):
        def onclick_21():
            o = {}
            var e = sels()[0]
            o[b.dataset.tg] = not e[b.dataset.tg]
            apply(o)
            render()
        b.onclick = onclick_21
    box.querySelectorAll("[data-tg]").forEach(each_b_12)
    def each_b_13(b):
        def onclick_22():
            apply({"align": b.dataset.ta})
            render()
        b.onclick = onclick_22
    box.querySelectorAll("[data-ta]").forEach(each_b_13)
    def each_b_14(b):
        def onclick_23():
            var e = sels()[0]
            o = {}
            if b.dataset.fl == "x":
                o.flipX = not e.flipX
            else:
                o.flipY = not e.flipY
            apply(o)
        b.onclick = onclick_23
    box.querySelectorAll("[data-fl]").forEach(each_b_14)
    var sh = box.querySelector("[data-sh]")
    if sh:
        def onclick_24():
            var e = sels()[0]
            apply({"shadow": None if e.shadow else {"x": 0, "y": 10, "b": 28, "c": "rgba(0,0,0,.35)"}})
            render()
        sh.onclick = onclick_24
    def each_b_15(b):
        def onclick_25():
            alignSel(b.dataset.al)
        b.onclick = onclick_25
    box.querySelectorAll("[data-al]").forEach(each_b_15)
    # (alignment lives in alignSel, shared with the options bar)
    rmb = box.querySelector("[data-rmbg]")
    if rmb:
        def onclick_26():
            if window.Palette and window.Palette.removeBg:
                window.Palette.removeBg()
        rmb.onclick = onclick_26
    rsb = box.querySelector("[data-restorebg]")
    if rsb:
        def onclick_27():
            if window.Palette and window.Palette.restoreOriginal:
                window.Palette.restoreOriginal()
        rsb.onclick = onclick_27
    def fn_fn(fn):
        l = sels()
        def each_o(o):
            fx = (o.fxs or []).slice()
            at = -1
            def each_f(f, q):
                if f.k == "outline":
                    at = q
            fx.forEach(each_f)
            fn(fx, at)
            o.fxs = fx
        l.forEach(each_o)
        P.drawPage()
        P.commit()
        def map_o(o):
            return o.id
        P.select(l.map(map_o))
    stkSet = fn_fn
    stA = box.querySelector("[data-stk-add]")
    if stA:
        def onclick_28():
            def stk_set_fn_fx(fx, at):
                if at < 0:
                    var n = PL.fxNew("outline")
                    n.c = "#000000"
                    n.w = 6
                    fx.push(n)
            stkSet(stk_set_fn_fx)
        stA.onclick = onclick_28
    stO = box.querySelector("[data-stk-off]")
    if stO:
        def onclick_29():
            def stk_set_fn_fx_2(fx, at):
                if at >= 0:
                    fx.splice(at, 1)
            stkSet(stk_set_fn_fx_2)
        stO.onclick = onclick_29
    def each_inp(inp):
        def onchange_13():
            key = inp.dataset.stk
            v = Math.max(0, Math.min(80, +inp.value or 0)) if key == "w" else inp.value
            def stk_set_fn_fx_3(fx, at):
                if at >= 0:
                    fx[at] = Object.assign({}, fx[at])
                    fx[at][key] = v
            stkSet(stk_set_fn_fx_3)
        inp.onchange = onchange_13
    box.querySelectorAll("[data-stk]").forEach(each_inp)
    wpe = box.querySelector("[data-warp-edit]")
    if wpe:
        def onclick_30():
            if window.PallyWarp:
                PallyWarp.start(sels()[0])
        wpe.onclick = onclick_30
    wpc = box.querySelector("[data-warp-clear]")
    if wpc:
        def onclick_31():
            l = sels()
            def each_o_2(o):
                del o.warp
            l.forEach(each_o_2)
            P.drawPage()
            P.commit()
            def map_o_2(o):
                return o.id
            P.select(l.map(map_o_2))
        wpc.onclick = onclick_31
    ofx = box.querySelector("[data-openfx]")
    if ofx:
        def onclick_32():
            b = document.querySelector("#rail button[title=Effects]")
            if b:
                b.click()
        ofx.onclick = onclick_32
    rs = $("irs")
    if rs:
        def onclick_33():
            $("resize").click()
        rs.onclick = onclick_33
    bg = $("ibg")
    if bg:
        def oninput_8():
            full = PallyColor.val(bg) if window.PallyColor else bg.value
            pg().bg = {"t": "solid", "c": full}
            P.drawPage()
            $("ibgt").value = ftxt(full)
        bg.oninput = oninput_8
    if bg:
        def onchange_14():
            P.commit()
        bg.onchange = onchange_14
    bt = $("ibgt")
    if bt:
        def onchange_15():
            v = bt.value.replace("#", "")
            if regex(r"^[0-9a-f]{6}([0-9a-f]{2})?$", "i").test(v):
                pg().bg = {"t": "solid", "c": "#" + v.toLowerCase()}
                P.drawPage()
                P.commit()
                render()
        bt.onchange = onchange_15
    def each_r_5(r):
        def onclick_34():
            b = $("pages").querySelectorAll(".pg")[+r.dataset.pg]
            if b:
                b.click()
            setTimeout(render, 80)
        r.onclick = onclick_34
    box.querySelectorAll("[data-pg]").forEach(each_r_5)
    pa = $("ipadd")
    if pa:
        def onclick_35():
            b = $("pages").querySelector(".addpg")
            if b:
                b.click()
            setTimeout(render, 120)
        pa.onclick = onclick_35
    def each_r_6(r):
        def onclick_36(ev):
            id = r.dataset.id
            if ev.target.closest("[data-hid],[data-lk],.lyrename"):
                return
            cur = P.sel()
            anc0 = lyAnchor if lyAnchor and lyBox.querySelector(".lyr[data-id=\"" + lyAnchor + "\"]") else cur[cur.length - 1]
            if ev.shiftKey and anc0 and anc0 != id:
                # every layer between the last one you clicked and this one, as the list shows them
                def call_fn_x(x):
                    return x.dataset.id
                var rows = [].map.call(lyBox.querySelectorAll(".lyr:not(.pgrow):not(.fold)"), call_fn_x)
                var a = rows.indexOf(anc0)
                var b = rows.indexOf(id)
                if a >= 0 and b >= 0:
                    var rng = rows.slice(Math.min(a, b), Math.max(a, b) + 1)
                    def keep_x_7(x):
                        return cur.indexOf(x) < 0
                    P.select(cur.concat(rng.filter(keep_x_7)) if ev.ctrlKey or ev.metaKey else rng)
                    return
            if ev.ctrlKey or ev.metaKey or ev.shiftKey:
                lyAnchor = id
                def keep_x_8(x):
                    return x != id
                P.select(cur.filter(keep_x_8) if cur.indexOf(id) >= 0 else cur.concat(id))
                return
            lyAnchor = id
            P.select([id])
        r.onclick = onclick_36
        def onclick_37(ev):
            ev.stopPropagation()
            def keep_x_9(x):
                return x.id == r.dataset.id
            var e = pg().els.filter(keep_x_9)[0]
            e.hidden = not e.hidden
            P.drawPage()
            P.commit()
            render()
        r.querySelector("[data-hid]").onclick = onclick_37
        def onclick_38(ev):
            ev.stopPropagation()
            def keep_x_10(x):
                return x.id == r.dataset.id
            var e = pg().els.filter(keep_x_10)[0]
            e.locked = not e.locked
            P.drawPage()
            P.commit()
            render()
        r.querySelector("[data-lk]").onclick = onclick_38
    box.querySelectorAll(".lyr:not(.pgrow):not(.fold)").forEach(each_r_6)
    def each_i_3(i):
        def onclick_39():
            # page palette: just copies
            navigator.clipboard and navigator.clipboard.writeText(i.title)
        i.onclick = onclick_39
    box.querySelectorAll(".isw i").forEach(each_i_3)
    if window.PallyProto:
        PallyProto.bind(box, render)
draggingUI = False
def on_pointerdown(e):
    if e.target.closest and e.target.closest(".props input[type=range], #insp input[type=range], .cpb"):
        draggingUI = True
document.addEventListener("pointerdown", on_pointerdown, True)
def on_pointerup():
    def later_2():
        draggingUI = False
    setTimeout(later_2, 60)
document.addEventListener("pointerup", on_pointerup, True)
def every_2():
    a = document.activeElement
    if draggingUI or a and (props.contains(a) or box.contains(a)) and regex(r"^(INPUT|SELECT)$", "").test(a.tagName):
        return
    var s
    try:
        s = sig()
    except Exception as e:
        return
    if s != lastSig:
        lastSig = s
        try:
            render()
        except Exception as err:
            if window.console:
                console.error(err)
        if swTab == "navigator":
            clearTimeout(navTimer)
            navTimer = setTimeout(drawNav, 350)
setInterval(every_2, 180)
# ---------- the strip at the right edge of the canvas: Properties, Adjustments, Character, Paragraph ----------
strip = el("div", "rstrip")
if work:
    work.appendChild(strip)
def sbtn(icon, title, fn):
    b = el("button", "", V(icon))
    b.type = "button"
    b.title = title
    def onclick_40(e):
        e.stopPropagation()
        fn(b)
    b.onclick = onclick_40
    strip.appendChild(b)
    return b
closedProps = False
try:
    closedProps = localStorage.getItem("pally_props_closed") == "1"
except Exception as e:
    pass
props.classList.toggle("closed", closedProps)
def sbtn_fn_b(b):
    closedProps = not closedProps
    props.classList.toggle("closed", closedProps)
    b.classList.toggle("on", not closedProps)
    try:
        localStorage.setItem("pally_props_closed", "1" if closedProps else "0")
    except Exception as e:
        pass
pb = sbtn("settings", "Properties", sbtn_fn_b)
pb.classList.toggle("on", not closedProps)
def sbtn_fn_b_2(b):
    adjMenu(b)
sbtn("contrast", "Adjustments", sbtn_fn_b_2)
def texts():
    def keep_e_2(e):
        return e.type == "text"
    return sels().filter(keep_e_2)
def setT(o, quiet):
    def each_e_7(e):
        def each_k_2(k):
            e[k] = o[k]
        Object.keys(o).forEach(each_k_2)
    texts().forEach(each_e_7)
    P.drawPage()
    P.select(P.sel())
    if not quiet:
        P.commit()
def sbtn_fn_b_3(b):
    t = texts()
    if not t.length:
        X.toast("Pick some text first!")
        return
    def map_f_2(f):
        return f[0]
    var e = t[0]
    fonts = (window.PL.FONTS or []).map(map_f_2)
    def map_f_3(f):
        return "<option" + (" selected" if e.font == f else "") + ">" + f + "</option>"
    def open_fn_p(p):
        def onchange_16(ev):
            setT({"font": ev.target.value})
        p.querySelector("#chf").onchange = onchange_16
        def onchange_17(ev):
            setT({"size": Math.max(4, +ev.target.value or 16)})
        p.querySelector("#chs").onchange = onchange_17
        def each_k_3(k):
            def onclick_41(ev):
                on = not texts()[0][k[1]]
                def fn_5():
                    o = {}
                    o[k[1]] = on
                    return o
                setT(fn_5())
                ev.currentTarget.classList.toggle("on", on)
            p.querySelector("#" + k[0]).onclick = onclick_41
        [["chb", "bold"], ["chi", "italic"], ["chu", "upper"]].forEach(each_k_3)
        def oninput_9(ev):
            setT({"color": ev.target.value}, True)
        p.querySelector("#chc").oninput = oninput_9
        def onchange_18():
            P.commit()
        p.querySelector("#chc").onchange = onchange_18
    X.open(b, "<h5>Character</h5><label>Font<select id=\"chf\">" + fonts.map(map_f_3).join("") + "</select></label><label>Size<input type=\"number\" id=\"chs\" value=\"" + Math.round(e.size) + "\"></label><div class=\"pro-row\"><button id=\"chb\" class=\"" + ("on" if e.bold else "") + "\"><b>B</b></button><button id=\"chi\" class=\"" + ("on" if e.italic else "") + "\"><i>I</i></button><button id=\"chu\" class=\"" + ("on" if e.upper else "") + "\">AA</button></div><label>Color<input type=\"color\" id=\"chc\" value=\"" + hex(e.color) + "\"></label>", open_fn_p)
sbtn("type", "Character", sbtn_fn_b_3)
def sbtn_fn_b_4(b):
    t = texts()
    if not t.length:
        X.toast("Pick some text first!")
        return
    var e = t[0]
    def map_a_4(a):
        return "<button data-v=\"" + a + "\"" + (" class=\"on\"" if (e.align or "left") == a else "") + ">" + a[0].toUpperCase() + a.slice(1) + "</button>"
    def open_fn_p_2(p):
        def onclick_42(ev):
            bt = ev.target.closest("button")
            if not bt:
                return
            def each_x_6(x):
                x.classList.toggle("on", x == bt)
            p.querySelectorAll("#pal button").forEach(each_x_6)
            setT({"align": bt.dataset.v})
        p.querySelector("#pal").onclick = onclick_42
        def onchange_19(ev):
            setT({"lh": Math.max(0.6, +ev.target.value or 1.2)})
        p.querySelector("#pal2").onchange = onchange_19
    X.open(b, "<h5>Paragraph</h5><div class=\"pro-seg\" id=\"pal\">" + ["left", "center", "right"].map(map_a_4).join("") + "</div><label>Line height<input type=\"number\" id=\"pal2\" step=\"0.1\" min=\"0.6\" max=\"3\" value=\"" + (e.lh or 1.2) + "\"></label>", open_fn_p_2)
sbtn("scroll-text", "Paragraph", sbtn_fn_b_4)
sh = document.getElementById("sharebtn")
if sh:
    var sp = sh.querySelector("span[data-i]")
    if sp:
        sp.innerHTML = V("users")
render()
window.PallyInspector = {"render": render, "align": alignSel}
