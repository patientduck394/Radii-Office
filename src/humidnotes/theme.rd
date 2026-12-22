# radix: js wrap
# Humidnotes themes: five colors each (desk, paper, ink, accent, second accent). Every other color is worked out from them here.
js("'use strict'")
js(r"""var T = window.HNTheme = {};""")
declare T
T.list = [{"id": "obsidian", "n": "Obsidian Dark", "c": ["#262626", "#1e1e1e", "#dadada", "#8b6cef", "#a58df5"]}, {"id": "obsidianlight", "n": "Obsidian Light", "c": ["#f2f3f5", "#ffffff", "#2e3338", "#7a5ce0", "#8b6cef"]}, {"id": "cyanturtle", "n": "Cyan Turtle", "c": ["#061110", "#0b1c20", "#dceced", "#22eeea", "#22eeea"]}, {"id": "greenturtle", "n": "Green Turtle", "c": ["#0a1409", "#102310", "#e0ecde", "#1aff00", "#1aff00"]}, {"id": "redturtle", "n": "Red Turtle", "c": ["#120b0b", "#281212", "#ece0e0", "#ff2200", "#ff2200"]}, {"id": "electrify", "n": "Electrify", "c": ["#000000", "#111111", "#f3f1d4", "#ffee00", "#ffee00"]}, {"id": "light", "n": "Light", "c": ["#eef0f3", "#ffffff", "#2a2d34", "#b8480a", "#ff9b3d"]}]
def parts(h):
    def _cbw0b0_1(i):
        return parseInt(h.substr(i, 2), 16)
    return [1, 3, 5].map(_cbw0b0_1)
def light(h):
    def _cbw0b0_2(v):
        v /= 255
        return (v / 12.9) if (v < 0.04) else Math.pow((v + 0.055) / 1.055, 2.4)
    p = parts(h).map(_cbw0b0_2)
    return ((0.2126 * p[0]) + (0.7152 * p[1])) + (0.0722 * p[2])
def blend(a, b, k):
    x = parts(a)
    y = parts(b)
    def _cbw0b0_3(v, i):
        return Math.round((v * (1 - k)) + (y[i] * k))
    return ("rgb(" + x.map(_cbw0b0_3).join(",")) + ")"
# accent colors: they sit on top of any theme. 'theme' means the theme's own color.
T.accents = [["purple", "Purple", "#8b6cef"], ["blue", "Blue", "#4c9aff"], ["cyan", "Cyan", "#22d3ee"], ["teal", "Teal", "#1fc9a6"], ["green", "Green", "#5cc05c"], ["yellow", "Yellow", "#e5c13a"], ["orange", "Orange", "#f0883a"], ["red", "Red", "#ef5b5b"], ["pink", "Pink", "#ec5fa5"]]
def stored(k):
    try:
        return localStorage.getItem(k)
    except Exception as e:
        return None
# saved choices win: someone who already picked a theme keeps its own color until they pick an accent
def _cbw0b0_4():
    a = stored("hn-accent")
    return a or ("theme" if stored("hn-theme") else "purple")
T.accent = _cbw0b0_4
def _cbw0b0_5(a):
    if regex("^#[0-9a-f]{6}$", "i").test(a):
        return a
    cfor var i = 0; i < T.accents.length; i += 1:
        if T.accents[i][0] == a:
            return T.accents[i][2]
    return None
T.accentColor = _cbw0b0_5
def _cbw0b0_6():
    return "classic" if (stored("hn-layout") == "classic") else "obs"
T.layout = _cbw0b0_6
def _cbw0b0_7(l):
    try:
        localStorage.setItem("hn-layout", l)
    except Exception as e:
        # ok
        pass
    document.documentElement.setAttribute("data-layout", l)
T.setLayout = _cbw0b0_7
def _cbw0b0_8(a):
    try:
        localStorage.setItem("hn-accent", a)
    except Exception as e:
        # ok
        pass
    T.apply(T.current())
T.setAccent = _cbw0b0_8
def _cbw0b0_9(id):
    cfor var i = 0; i < T.list.length; i += 1:
        if T.list[i].id == id:
            return T.list[i]
    return T.list[0]
T.get = _cbw0b0_9
def _cbw0b0_10():
    id = ""
    try:
        id = localStorage.getItem("hn-theme")
    except Exception as e:
        # default
        pass
    return T.get(id)
T.current = _cbw0b0_10
def _cbw0b0_11(t):
    desk = t.c[0]
    paper = t.c[1]
    ink = t.c[2]
    hi = t.c[3]
    hi2 = t.c[4]
    night = light(desk) < 0.4
    root = document.documentElement
    ac = T.accentColor(T.accent())
    if ac:
        hi = ac
        hi2 = blend(ac, "#ffffff" if night else "#000000", 0.25)
    v = {"--desk": desk, "--paper": paper, "--sunk": blend(desk, "#000000", 0.3) if night else blend(desk, "#000000", 0.05), "--ink": ink, "--mute": blend(desk, ink, 0.6), "--rule": blend(desk, ink, 0.18 if night else 0.16), "--hi": hi, "--hi2": hi2, "--on-hi": "#0b0b00" if (light(hi) > 0.4) else "#ffffff", "--hi-rgb": parts(hi).join(","), "--wash": "rgba(255,255,255,.07)" if night else "rgba(0,0,0,.055)", "--pick": "rgba(255,255,255,.11)" if night else "rgba(0,0,0,.08)", "--field": blend(desk, "#000000", 0.45) if night else blend(paper, desk, 0.4), "--pop": blend(paper, "#000000", 0.15) if night else paper, "--warn": "#ff7a7a" if night else "#c4262b", "--lift": "0 14px 40px rgba(0,0,0,.6)" if night else "0 12px 32px rgba(20,24,40,.18)"}
    def _cbw0b0_12(k):
        root.style.setProperty(k, v[k])
    Object.keys(v).forEach(_cbw0b0_12)
    root.setAttribute("data-theme", t.id)
    root.style.colorScheme = "dark" if night else "light"
    m = document.querySelector("meta[name=\"theme-color\"]")
    if m:
        m.setAttribute("content", desk)
T.apply = _cbw0b0_11
def _cbw0b0_13(id):
    try:
        localStorage.setItem("hn-theme", id)
    except Exception as e:
        # ok
        pass
    T.apply(T.get(id))
T.set = _cbw0b0_13
T.apply(T.current())
T.setLayout(T.layout())
