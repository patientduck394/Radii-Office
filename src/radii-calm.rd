# radix: js wrap
# =====================================================================
# Twilight, Graphite and Dawn for the apps that have their own Nova (Imbuer, Inkpath, Peeker, Zonerider, Antimony)!
# Their Theme button used to flip between light and dark. Now it opens a small menu: Light, Dark, Twilight, Graphite, Dawn, and your own themes.
# A palette is applied through each app's own color values (desk, card, ink, dim, line and the accent), so nothing else in the app has to change.
# One identical file at the site root, loaded after the app's own Nova script!
# =====================================================================
js("'use strict'")
APPS = {"imbuer": {"p": "--nvi", "dark": ["body", "dark"], "acc": ["--nvi", "--nvi-d"]}, "inkpath": {"p": "--ik", "dark": ["body", "ik-dark"], "acc": []}, "peeker": {"p": "--pn", "dark": ["body", "pn-dark"], "acc": ["--pn-primary", "--pn-primary-d"]}, "zonerider": {"p": "--nv", "dark": ["body", "nv-dark"], "acc": ["--nv-primary", "--nv-primary-d"]}, "antimony": {"p": "--an", "dark": ["html", "data-theme"], "acc": ["--an-primary", "--an-primary-d"]}}
def _cbzt11_1(s):
    return APPS[s]
def _cbzt11_2(s):
    return APPS[s]
app = location.pathname.split("/").filter(Boolean).filter(_cbzt11_2)[0] or ""
if not app:
    return
cfg = APPS[app]
PAL = {"twilight": {"n": "Twilight", "dark": 1, "desk": "#151824", "card": "#1d2132", "ink": "#dfe3f0", "dim": "#99a1b8", "line": "#2c3248", "ac": "#8aa4ff", "acd": "#6f89ea"}, "graphite": {"n": "Graphite", "dark": 1, "desk": "#141516", "card": "#1d1e20", "ink": "#e4e5e7", "dim": "#9a9ca1", "line": "#2d2e31", "ac": "#d6a35c", "acd": "#b98840"}, "dawn": {"n": "Dawn", "dark": 0, "desk": "#efebe4", "card": "#fffdf9", "ink": "#2b2a28", "dim": "#77736b", "line": "#e3ded4", "ac": "#3f7d8c", "acd": "#326a78"}}
KEY = "radii_calm_" + app
VARS = ["desk", "card", "ink", "dim", "line"]
current = ""
bypass = False
def store(v):
    try:
        if v == undefined:
            return localStorage.getItem(KEY) or ""
        localStorage.setItem(KEY, v)
    except Exception as e:
        pass
    return ""
def isDark():
    if cfg.dark[0] == "html":
        return document.documentElement.getAttribute("data-theme") != "light"
    return document.body.classList.contains(cfg.dark[1])
def setDark(d):
    if cfg.dark[0] == "html":
        document.documentElement.setAttribute("data-theme", "dark" if d else "light")
    else:
        document.body.classList.toggle(cfg.dark[1], not (not d))
def clearVars():
    s = document.body.style
    def _cbzt11_3(v):
        s.removeProperty((cfg.p + "-") + v)
    VARS.forEach(_cbzt11_3)
    def _cbzt11_4(v):
        s.removeProperty(v)
    cfg.acc.forEach(_cbzt11_4)
# your own themes: five colors and light or dark, kept in this browser
MINE = "radii_calm_themes_" + app
def mine():
    try:
        return (JSON.parse(localStorage.getItem(MINE) or "[]") or []).map(clean).filter(Boolean)
    except Exception as e:
        return []
def keep(list):
    try:
        localStorage.setItem(MINE, JSON.stringify(list))
    except Exception as e:
        pass
def mix(a, b, k):
    x = parseInt(a.slice(1), 16)
    y = parseInt(b.slice(1), 16)
    o = 0
    def _cbzt11_5(s):
        o |= Math.round((((x >> s) & 255) * (1 - k)) + (((y >> s) & 255) * k)) << s
    [16, 8, 0].forEach(_cbzt11_5)
    return "#" + (16777216 + o).toString(16).slice(1)
def clean(t):
    if (not t) or ((typeof(t)) != "object"):
        return None
    hex = regex("^#[0-9a-f]{6}$", "i")
    def _cbzt11_6(k):
        return hex.test(t[k])
    if not ["desk", "card", "ink", "line", "ac"].every(_cbzt11_6):
        return None
    return {"id": String(t.id or "").replace(regex("[^a-z0-9]", "gi"), "") or Math.random().toString(36).slice(2, 8), "n": String(t.n or "My theme").slice(0, 30), "dark": 1 if t.dark else 0, "desk": t.desk, "card": t.card, "ink": t.ink, "line": t.line, "ac": t.ac}
def palette(id):
    if PAL[id]:
        return PAL[id]
    if id.indexOf("my:") != 0:
        return None
    def _cbzt11_7(x):
        return ("my:" + x.id) == id
    t = mine().filter(_cbzt11_7)[0]
    if not t:
        return None
    return Object.assign({"dim": mix(t.ink, t.card, 0.38), "acd": mix(t.ac, "#000000", 0.18)}, t)
# Imbuer's grid and headers follow the theme too
GRID = ["--grid-bg", "--cell-bg", "--cell-text", "--grid-line", "--hdr-bg", "--hdr-line", "--hdr-text", "--field-bg", "--field-line", "--menu-bg", "--menu-line", "--ui-bg", "--ui-text", "--ui-dim", "--ribbon-bg", "--ribbon-line", "--accent", "--accent-d", "--sel-line", "--sel-fill", "--hdr-on-bg", "--hdr-on-text", "--hdr-full-bg"]
def paintGrid(p):
    if app != "imbuer":
        return
    s = document.body.style
    def _cbzt11_8(v):
        s.removeProperty(v)
    GRID.forEach(_cbzt11_8)
    if not p:
        return
    v = [p.card, p.card, p.ink, p.line, mix(p.card, p.desk, 0.6), p.line, p.dim, p.desk, p.line, p.card, p.line, p.desk, p.ink, p.dim, p.card, p.line, p.ac, p.acd, p.ac, mix(p.card, p.ac, 0.16), mix(p.card, p.ac, 0.22), p.ink, mix(p.card, p.ac, 0.34)]
    def _cbzt11_9(name, i):
        s.setProperty(name, v[i])
    GRID.forEach(_cbzt11_9)
def applyPalette(id):
    pal = palette(id)
    clearVars()
    paintGrid(pal)
    if not pal:
        return
    s = document.body.style
    def _cbzt11_10(v):
        s.setProperty((cfg.p + "-") + v, pal[v])
    VARS.forEach(_cbzt11_10)
    if cfg.acc[0]:
        s.setProperty(cfg.acc[0], pal.ac)
    if cfg.acc[1]:
        s.setProperty(cfg.acc[1], pal.acd)
    setDark(not (not pal.dark))
def choose(id):
    current = id
    store(id)
    if palette(id):
        applyPalette(id)
        return
    # Light or Dark: back to the app's own colors, then its own toggle if the brightness is not what was asked
    clearVars()
    paintGrid(None)
    wantDark = id == "dark"
    if isDark() != wantDark:
        var b = document.querySelector("button[title=\"Light or dark\"], button[title=\"Light or dark Nova\"], #an-theme")
        if b:
            bypass = True
            b.click()
            bypass = False
        else:
            setDark(wantDark)
# ---------- the menu ----------
menu = None
def closeMenu():
    if menu:
        menu.remove()
        menu = None
def openMenu(anchor):
    closeMenu()
    def _cbzt11_11(t):
        return ["my:" + t.id, t.n]
    items = [["light", "Light"], ["dark", "Dark"], ["twilight", "Twilight"], ["graphite", "Graphite"], ["dawn", "Dawn"]].concat(mine().map(_cbzt11_11))
    cur = current or ("dark" if isDark() else "light")
    menu = document.createElement("div")
    menu.id = "radii-calm-menu"
    menu.setAttribute("role", "menu")
    def _cbzt11_12(i):
        return ((("<button type=\"button\" role=\"menuitem\" data-t=\"" + i[0]) + "\"") + (" class=\"on\"" if (i[0] == cur) else "")) + "><i></i><span></span></button>"
    menu.innerHTML = (("<div class=\"rc-h\">Theme</div>" + items.map(_cbzt11_12).join("")) + "<div class=\"rc-h\">My themes</div><button type=\"button\" data-new=\"1\"><i></i><span>New theme...</span></button>") + ("<button type=\"button\" data-edit=\"1\"><i></i><span>Edit this theme...</span></button>" if (cur.indexOf("my:") == 0) else "")
    def _cbzt11_13(i, n):
        menu.querySelectorAll("[data-t] span")[n].textContent = i[1]
    items.forEach(_cbzt11_13)
    document.body.appendChild(menu)
    r = anchor.getBoundingClientRect()
    w = menu.offsetWidth
    h = menu.offsetHeight
    left = r.right + 8
    if (left + w) > (innerWidth - 8):
        left = Math.max(8, (r.left - w) - 8)
    top = Math.min(Math.max(8, r.top), (innerHeight - h) - 8)
    menu.style.left = left + "px"
    menu.style.top = top + "px"
    def _cbzt11_14(e):
        b = e.target.closest("button")
        if not b:
            return
        if b.dataset.new:
            closeMenu()
            editor(None)
            return
        if b.dataset.edit:
            var id = current
            closeMenu()
            def _cbzt11_15(x):
                return ("my:" + x.id) == id
            editor(mine().filter(_cbzt11_15)[0])
            return
        choose(b.dataset.t)
        closeMenu()
    menu.addEventListener("click", _cbzt11_14)
def editor(old):
    before = current
    base = (old or palette(current)) or PAL.twilight
    t = {"id": old.id if old else Math.random().toString(36).slice(2, 8), "n": old.n if old else "My theme", "dark": base.dark, "desk": base.desk, "card": base.card, "ink": base.ink, "line": base.line, "ac": base.ac}
    box = document.createElement("div")
    box.id = "radii-theme-edit"
    def _cbzt11_16(f):
        return ((((("<label>" + f[1]) + "<input type=\"color\" data-k=\"") + f[0]) + "\" value=\"") + t[f[0]]) + "\"></label>"
    box.innerHTML = ((((((("<b>" + ("Edit theme" if old else "New theme")) + "</b><input type=\"text\" maxlength=\"30\" aria-label=\"Theme name\">") + [["desk", "Background"], ["card", "Panels"], ["ink", "Text"], ["line", "Lines"], ["ac", "Accent"]].map(_cbzt11_16).join("")) + "<label>Dark theme<input type=\"checkbox\" data-k=\"dark\"") + (" checked" if t.dark else "")) + "></label><div class=\"rt-row\"><button type=\"button\" data-a=\"save\">Save</button><button type=\"button\" data-a=\"cancel\">Cancel</button>") + ("<button type=\"button\" data-a=\"delete\">Delete</button>" if old else "")) + "</div>"
    box.querySelector("input[type=text]").value = t.n
    document.body.appendChild(box)
    def _cbzt11_17():
        p = Object.assign({"dim": mix(t.ink, t.card, 0.38), "acd": mix(t.ac, "#000000", 0.18)}, t)
        s = document.body.style
        clearVars()
        paintGrid(p)
        def _cbzt11_18(v):
            s.setProperty((cfg.p + "-") + v, p[v])
        VARS.forEach(_cbzt11_18)
        if cfg.acc[0]:
            s.setProperty(cfg.acc[0], p.ac)
        if cfg.acc[1]:
            s.setProperty(cfg.acc[1], p.acd)
        setDark(not (not p.dark))
    preview = _cbzt11_17
    def _cbzt11_19(e):
        k = e.target.dataset.k
        if not k:
            t.n = e.target.value
            return
        t[k] = (1 if e.target.checked else 0) if (k == "dark") else e.target.value
        preview()
    box.addEventListener("input", _cbzt11_19)
    def _cbzt11_20(e):
        a = e.target.dataset and e.target.dataset.a
        if not a:
            return
        def _cbzt11_21(x):
            return x.id != t.id
        list = mine().filter(_cbzt11_21)
        if a == "save":
            list.push(clean(t))
            keep(list)
            choose("my:" + t.id)
        elif a == "delete":
            keep(list)
            choose("twilight")
        else:
            choose(before or ("dark" if isDark() else "light"))
        box.remove()
    box.addEventListener("click", _cbzt11_20)
    preview()
def _cbzt11_22(e):
    if bypass:
        return
    b = e.target.closest and e.target.closest("button[title=\"Light or dark\"], button[title=\"Light or dark Nova\"], #an-theme")
    if b:
        e.preventDefault()
        e.stopImmediatePropagation()
        if menu:
            closeMenu()
        else:
            openMenu(b)
        return
    if menu and (not e.target.closest("#radii-calm-menu")):
        closeMenu()
document.addEventListener("click", _cbzt11_22, True)
def _cbzt11_23(e):
    if e.key == "Escape":
        closeMenu()
document.addEventListener("keydown", _cbzt11_23)
css = document.createElement("style")
css.textContent = ((((((("#radii-calm-menu{position:fixed;z-index:2147483000;min-width:170px;padding:6px;border-radius:14px;background:#1d2132;color:#dfe3f0;border:1px solid #2c3248;box-shadow:0 16px 40px rgba(0,0,0,.35);font:600 13px system-ui,-apple-system,\"Segoe UI\",sans-serif}" + "#radii-calm-menu .rc-h{padding:6px 10px 4px;font-size:10.5px;letter-spacing:.08em;text-transform:uppercase;color:#99a1b8}") + "#radii-calm-menu button{display:flex;align-items:center;gap:10px;width:100%;border:0;background:transparent;color:inherit;font:inherit;padding:8px 10px;border-radius:9px;cursor:pointer;text-align:left}") + "#radii-calm-menu button:hover{background:rgba(138,164,255,.14)}") + "#radii-calm-menu button i{width:8px;height:8px;border-radius:50%;background:transparent;box-shadow:inset 0 0 0 1.5px #99a1b8}") + "#radii-calm-menu button.on i{background:#8aa4ff;box-shadow:none}") + "#radii-theme-edit{position:fixed;right:16px;top:70px;z-index:2147483001;width:230px;display:grid;gap:9px;padding:14px;border-radius:16px;background:#1d2132;color:#dfe3f0;border:1px solid #2c3248;box-shadow:0 18px 44px rgba(0,0,0,.4);font:600 13px system-ui,-apple-system,\"Segoe UI\",sans-serif}") + "#radii-theme-edit label{display:flex;justify-content:space-between;align-items:center}#radii-theme-edit input[type=text]{padding:7px 9px;border-radius:8px;border:1px solid #3a4160;background:#151824;color:inherit;font:inherit}") + "#radii-theme-edit input[type=color]{width:44px;height:26px;border:0;padding:0;background:none;cursor:pointer}#radii-theme-edit .rt-row{display:flex;gap:6px}#radii-theme-edit button{flex:1;padding:8px;border-radius:9px;border:1px solid #3a4160;background:#262b40;color:inherit;font:inherit;cursor:pointer}"
document.head.appendChild(css)
# the saved choice comes back after the app has set up its own colors
# Twilight is the starting look (an app left in its Classic layout keeps its own colors); a choice from the Theme menu always wins
def classicHere():
    try:
        cfor var i = 0; i < localStorage.length; i += 1:
            var k = localStorage.key(i)
            if (regex("layout", "i").test(k) and (k.toLowerCase().indexOf(app) >= 0)) and (localStorage.getItem(k) == "classic"):
                return True
    except Exception as e:
        pass
    return False
def restore():
    s = store()
    if not s:
        if classicHere():
            return
        s = "twilight"
    current = s
    if palette(s):
        applyPalette(s)
def boot():
    restore()
    setTimeout(restore, 900)
    setTimeout(restore, 2500)
if document.readyState == "loading":
    document.addEventListener("DOMContentLoaded", boot)
else:
    boot()
