# radix: js wrap
# Radii Office logo choice (Unlicense / CC0): the new bubbly logo, or the classic one.
# The choice is remembered for the whole browser: a cookie on .radii-office.com (so every Radii Office site and subdomain sees it) plus localStorage as a backup.
# It swaps the wordmark in the page header, the little R in the docs, and the browser tab icon, and adds a small "Logo" switch at the bottom of the page.
js("'use strict'")
KEY = "radii_logo"
SWAP = [[regex("\\/logo-radii\\.png", ""), "/logo-radii.svg"], [regex("\\/logo-office\\.png", ""), "/logo-office.svg"], [regex("\\/logo-letter\\.png", ""), "/logo-radii-letter.svg"], [regex("\\/favicon\\.png", ""), "/favicon-classic.png"]]
shared = regex("(^|\\.)radii-office\\.com$", "").test(location.hostname)
def cookie():
    m = regex("(?:^|; )radii_logo=([^;]*)", "").exec(document.cookie or "")
    return decodeURIComponent(m[1]) if m else ""
def get():
    c = cookie()
    if c:
        return "classic" if (c == "classic") else "new"
    try:
        return "classic" if (localStorage.getItem(KEY) == "classic") else "new"
    except Exception as e:
        return "new"
def save(v):
    try:
        localStorage.setItem(KEY, v)
    except Exception as e:
        # private mode
        pass
    document.cookie = (((KEY + "=") + v) + "; max-age=31536000; path=/; SameSite=Lax") + ("; domain=.radii-office.com" if shared else "")
css = document.createElement("style")
css.id = "logo-pref-css"
css.textContent = ("html.logo-classic .brand-logo img.logo-radii { height: 46px; } html.logo-classic .brand-logo img.logo-office { height: 36px; margin-top: 4px; } html.logo-classic img.logo-letter { height: 42px; width: 42px; }" + ".logo-pref { display: inline-flex; align-items: center; gap: 8px; font: 600 12px/1 system-ui, sans-serif; color: inherit; opacity: .85; margin: 6px 10px; } .logo-pref button { font: inherit; border: 1px solid currentColor; background: transparent; color: inherit; border-radius: 999px; padding: 4px 10px; cursor: pointer; opacity: .9; } .logo-pref button:hover { opacity: 1; } .logo-pref button[aria-pressed=\"true\"] { background: rgba(120, 120, 120, .25); }") + ".logo-pref.floating { position: fixed; left: 8px; bottom: 8px; z-index: 50; background: rgba(8, 20, 30, .78); color: #e8f1f7; border-radius: 999px; padding: 4px 8px; margin: 0; backdrop-filter: blur(4px); }"
document.head.appendChild(css)
def swapAttr(el, attr, toClassic):
    v = el.getAttribute(attr)
    if not v:
        return
    if toClassic:
        cfor var i = 0; i < SWAP.length; i += 1:
            if SWAP[i][0].test(v) and (not el.getAttribute("data-logo-new")):
                el.setAttribute("data-logo-new", v)
                el.setAttribute(attr, v.replace(SWAP[i][0], SWAP[i][1]))
                break
    elif el.getAttribute("data-logo-new"):
        el.setAttribute(attr, el.getAttribute("data-logo-new"))
        el.removeAttribute("data-logo-new")
def apply():
    classic = get() == "classic"
    document.documentElement.classList.toggle("logo-classic", classic)
    def _cb92al_1(i):
        swapAttr(i, "src", classic)
        if classic:
            if i.hasAttribute("width") and (not i.getAttribute("data-w0")):
                i.setAttribute("data-w0", i.getAttribute("width"))
            i.removeAttribute("width")
        elif i.getAttribute("data-w0"):
            i.setAttribute("width", i.getAttribute("data-w0"))
            i.removeAttribute("data-w0")
    [].forEach.call(document.querySelectorAll("img.logo-radii, img.logo-office, img.logo-letter"), _cb92al_1)
    def _cb92al_2(l):
        swapAttr(l, "href", classic)
    [].forEach.call(document.querySelectorAll("link[rel~=\"icon\"]"), _cb92al_2)
    def _cb92al_3(b):
        b.setAttribute("aria-pressed", String((b.getAttribute("data-v") == "classic") == classic))
    [].forEach.call(document.querySelectorAll(".logo-pref [data-v]"), _cb92al_3)
def ui():
    if document.querySelector(".logo-pref"):
        return
    box = document.createElement("div")
    box.className = "logo-pref"
    box.innerHTML = "<span>Logo</span><button type=\"button\" data-v=\"new\">New</button><button type=\"button\" data-v=\"classic\">Classic</button>"
    def _cb92al_4(e):
        b = e.target.closest("[data-v]")
        if b:
            RadiiLogo.set(b.getAttribute("data-v"))
    box.addEventListener("click", _cb92al_4)
    foot = document.querySelector("footer")
    if foot:
        foot.appendChild(box)
    else:
        box.classList.add("floating")
        document.body.appendChild(box)
js(r"""var RadiiLogo = window.RadiiLogo = { get: get, set: function (v) { save(v === 'classic' ? 'classic' : 'new'); apply(); } };""")
declare RadiiLogo
def _cb92al_5():
    if queued:
        return
    queued = True
    def _cb92al_6():
        queued = False
        ui()
        apply()
    setTimeout(_cb92al_6, 60)
queued = False
mo = new MutationObserver(_cb92al_5)
def start():
    ui()
    apply()
    mo.observe(document.body, {"childList": True, "subtree": True})
if get() == "classic":
    document.documentElement.classList.add("logo-classic")
if document.readyState == "loading":
    document.addEventListener("DOMContentLoaded", start)
else:
    start()
def _cb92al_7(e):
    if e.key == KEY:
        apply()
window.addEventListener("storage", _cb92al_7)
