# radix: js wrap
# Radii Office logo choice (Unlicense / CC0): the new bubbly logo, or the classic one.
# The choice is remembered for the whole browser: a cookie on .radii-office.com (so every Radii Office site and subdomain sees it) plus localStorage as a backup.
# It swaps the wordmark in the page header, the little R in the docs, and the browser tab icon, and adds a small "Logo" switch at the bottom of the page.
use strict
KEY = "radii_logo"
SWAP = [[regex(r"\/logo-radii\.png", ""), "/logo-radii.svg"], [regex(r"\/logo-office\.png", ""), "/logo-office.svg"], [regex(r"\/logo-letter\.png", ""), "/logo-radii-letter.svg"], [regex(r"\/favicon\.png", ""), "/favicon-classic.png"]]
shared = regex(r"(^|\.)radii-office\.com$", "").test(location.hostname)
def cookie():
    m = regex(r"(?:^|; )radii_logo=([^;]*)", "").exec(document.cookie or "")
    return decodeURIComponent(m[1]) if m else ""
def get():
    c = cookie()
    if c:
        return "classic" if c == "classic" else "new"
    try:
        return "classic" if localStorage.getItem(KEY) == "classic" else "new"
    except Exception as e:
        return "new"
def save(v):
    try:
        localStorage.setItem(KEY, v)
    except Exception as e:
        # private mode
        pass
    document.cookie = KEY + "=" + v + "; max-age=31536000; path=/; SameSite=Lax" + ("; domain=.radii-office.com" if shared else "")
css = document.createElement("style")
css.id = "logo-pref-css"
css.textContent = "html.logo-classic .brand-logo img.logo-radii { height: 46px; } html.logo-classic .brand-logo img.logo-office { height: 36px; margin-top: 4px; } html.logo-classic img.logo-letter { height: 42px; width: 42px; }" + ".logo-pref { display: inline-flex; align-items: center; gap: 8px; font: 600 12px/1 system-ui, sans-serif; color: inherit; opacity: .85; margin: 6px 10px; } .logo-pref button { font: inherit; border: 1px solid currentColor; background: transparent; color: inherit; border-radius: 999px; padding: 4px 10px; cursor: pointer; opacity: .9; } .logo-pref button:hover { opacity: 1; } .logo-pref button[aria-pressed=\"true\"] { background: rgba(120, 120, 120, .25); }" + ".logo-pref.floating { position: fixed; left: 8px; bottom: 8px; z-index: 50; background: rgba(8, 20, 30, .78); color: #e8f1f7; border-radius: 999px; padding: 4px 8px; margin: 0; backdrop-filter: blur(4px); }"
document.head.appendChild(css)
def swapAttr(el, attr, toClassic):
    v = el.getAttribute(attr)
    if not v:
        return
    if toClassic:
        cfor var i = 0; i < SWAP.length; i += 1:
            if SWAP[i][0].test(v) and not el.getAttribute("data-logo-new"):
                el.setAttribute("data-logo-new", v)
                el.setAttribute(attr, v.replace(SWAP[i][0], SWAP[i][1]))
                break
    elif el.getAttribute("data-logo-new"):
        el.setAttribute(attr, el.getAttribute("data-logo-new"))
        el.removeAttribute("data-logo-new")
def apply():
    classic = get() == "classic"
    document.documentElement.classList.toggle("logo-classic", classic)
    def call_fn_i(i):
        swapAttr(i, "src", classic)
        if classic:
            if i.hasAttribute("width") and not i.getAttribute("data-w0"):
                i.setAttribute("data-w0", i.getAttribute("width"))
            i.removeAttribute("width")
        elif i.getAttribute("data-w0"):
            i.setAttribute("width", i.getAttribute("data-w0"))
            i.removeAttribute("data-w0")
    [].forEach.call(document.querySelectorAll("img.logo-radii, img.logo-office, img.logo-letter"), call_fn_i)
    def call_fn_l(l):
        swapAttr(l, "href", classic)
    [].forEach.call(document.querySelectorAll("link[rel~=\"icon\"]"), call_fn_l)
    def call_fn_b(b):
        b.setAttribute("aria-pressed", String((b.getAttribute("data-v") == "classic") == classic))
    [].forEach.call(document.querySelectorAll(".logo-pref [data-v]"), call_fn_b)
def ui():
    if document.querySelector(".logo-pref"):
        return
    box = document.createElement("div")
    box.className = "logo-pref"
    box.innerHTML = "<span>Logo</span><button type=\"button\" data-v=\"new\">New</button><button type=\"button\" data-v=\"classic\">Classic</button>"
    def on_click(e):
        b = e.target.closest("[data-v]")
        if b:
            RadiiLogo.set(b.getAttribute("data-v"))
    box.addEventListener("click", on_click)
    foot = document.querySelector("footer")
    if foot:
        foot.appendChild(box)
    else:
        box.classList.add("floating")
        document.body.appendChild(box)
def fn_v(v):
    save("classic" if v == "classic" else "new")
    apply()
RadiiLogo = (window.RadiiLogo := {"get": get, "set": fn_v})
def fn():
    if queued:
        return
    queued = True
    def later():
        queued = False
        ui()
        apply()
    setTimeout(later, 60)
queued = False
mo = new MutationObserver(fn)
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
def on_storage(e):
    if e.key == KEY:
        apply()
window.addEventListener("storage", on_storage)
