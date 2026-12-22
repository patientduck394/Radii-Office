# radix: js wrap
# The landing page: the app category tabs and the live Keydown typing demo. Uncopyright.
js("'use strict'")
# ----- the tabs filter the apps -----
tabs = [].slice.call(document.querySelectorAll(".lp-tab"))
apps = [].slice.call(document.querySelectorAll(".lp-app"))
def _cbnbkb_1(t):
    def _cbnbkb_2():
        cat = t.getAttribute("data-cat")
        def _cbnbkb_3(x):
            on = x == t
            x.classList.toggle("on", on)
            x.setAttribute("aria-pressed", String(on))
        tabs.forEach(_cbnbkb_3)
        def _cbnbkb_4(a, i):
            var show = (cat == "all") or (a.getAttribute("data-cat") == cat)
            a.hidden = not show
            if show:
                a.style.animation = "none"
                js(r"""void a.offsetWidth;""")
                a.style.animation = "lpin .4s both"
                a.style.animationDelay = ((i % 8) * 30) + "ms"
        apps.forEach(_cbnbkb_4)
    t.addEventListener("click", _cbnbkb_2)
tabs.forEach(_cbnbkb_1)
# ----- a few Keydown rules, drawn as someone types them -----
inEl = document.getElementById("lp-in")
outEl = document.getElementById("lp-out")
if (not inEl) or (not outEl):
    return
def _cbnbkb_5(s):
    return s.replace(regex("&", "g"), "&amp;").replace(regex("<", "g"), "&lt;").replace(regex(">", "g"), "&gt;")
esc = _cbnbkb_5
# the real Keydown engine draws the right side (loaded when the page is idle, because it is big); until it arrives, a tiny stand-in draws the basics
kd = None
cur = ""
def loadKd():
    if kd is not null:
        return
    kd = False
    sc = document.createElement("script")
    sc.src = "/Keydown.js"
    sc.async = True
    def _cbnbkb_6():
        kd = not (not (window.Keydown and window.Keydown.render))
        if kd:
            show(cur)
    sc.onload = _cbnbkb_6
    document.head.appendChild(sc)
if "requestIdleCallback" in window:
    requestIdleCallback(loadKd, {"timeout": 2500})
else:
    setTimeout(loadKd, 1200)
# the real Keydown output lives in a shadow root with Keydown's own stylesheet, so its styles cannot leak into the page (and the page cannot change them)
sh = None
shBox = None
def shadow():
    if sh:
        return shBox
    try:
        sh = outEl.attachShadow({"mode": "open"})
    except Exception as e:
        sh = False
        return None
    sh.innerHTML = "<link rel=\"stylesheet\" href=\"/opendb/dark/keydown.css\"><link rel=\"stylesheet\" href=\"/opendb/dark/annotate-hl.css\"><style>:host{display:block}.lp-kdo{font:inherit;line-height:1.9;word-break:break-word}.lp-kdo em{color:inherit}</style><div class=\"lp-kdo\"></div>"
    shBox = sh.querySelector(".lp-kdo")
    return shBox
def real(t):
    try:
        return String(window.Keydown.render(t))
    except Exception as e:
        return None
def render(t):
    def _cbnbkb_7(line):
        def _cbnbkb_8(m, a, b):
            return ("<span class=\"chip\">" + (a or b)) + "</span>"
        return line.replace(regex("\\*\\*([^*]+)\\*\\*", "g"), "<b>$1</b>").replace(regex("\\*([^*]+)\\*", "g"), "<i>$1</i>").replace(regex("#Y#([^#]+)#", "g"), "<mark>$1</mark>").replace(regex("\\+\\+C&#39;&#39;([^+]+)\\+\\+|\\+\\+C''([^+]+)\\+\\+", "g"), _cbnbkb_8)
    return esc(t).split("\n").map(_cbnbkb_7).join("<br>")
LINES = ["Plan: **ship the quiz** by *Friday*!", "#Y#Remember:# bring the !!#C#slides# and a **big** smile", "Todo: *review* the ++C+Phosphor++ chat and **celebrate**", "#C#this is a bubble chip#", "#C#this is a highlight##", "#@C@this is an aqua chip@"]
reduce = window.matchMedia and matchMedia("(prefers-reduced-motion: reduce)").matches
def show(t):
    cur = t
    inEl.textContent = t
    box = shadow() if kd else None
    r = real(t) if box else None
    if box and (r != None):
        box.innerHTML = r
        return
    outEl.innerHTML = render(t)
if reduce:
    show(LINES.join("\n"))
    return
li = 0
ci = 0
dir = 1
wait = 0
def tick():
    line = LINES[li]
    if wait > 0:
        wait -= 1
        return
    ci += dir
    show(line.slice(0, Math.max(0, ci)))
    if (dir == 1) and (ci >= line.length):
        dir = -1
        wait = 30
    elif (dir == (-1)) and (ci <= 0):
        dir = 1
        li = (li + 1) % LINES.length
        wait = 6
    if dir == (-1):
        ci -= 1
timer = setInterval(tick, 55)
def _cbnbkb_9():
    if document.hidden:
        clearInterval(timer)
        timer = 0
    elif not timer:
        timer = setInterval(tick, 55)
document.addEventListener("visibilitychange", _cbnbkb_9)
