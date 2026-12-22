# radix: js wrap
# Boardly themes: five colors each (desk, paper, ink, accent, second accent). Every other color is worked out from them here.
js("'use strict'")
js(r"""var T = window.AppTheme = {};""")
declare T
T.list = [{"id": "cyanturtle", "n": "Cyan Turtle", "c": ["#061110", "#0b1c20", "#dceced", "#22eeea", "#22eeea"]}, {"id": "greenturtle", "n": "Green Turtle", "c": ["#0a1409", "#102310", "#e0ecde", "#1aff00", "#1aff00"]}, {"id": "redturtle", "n": "Red Turtle", "c": ["#120b0b", "#281212", "#ece0e0", "#ff2200", "#ff2200"]}, {"id": "electrify", "n": "Electrify", "c": ["#000000", "#111111", "#f3f1d4", "#ffee00", "#ffee00"]}, {"id": "light", "n": "Light", "c": ["#eef0f3", "#ffffff", "#2a2d34", "#b8480a", "#ff9b3d"]}]
def parts(h):
    def _cbx41h_1(i):
        return parseInt(h.substr(i, 2), 16)
    return [1, 3, 5].map(_cbx41h_1)
def light(h):
    def _cbx41h_2(v):
        v /= 255
        return (v / 12.9) if (v < 0.04) else Math.pow((v + 0.055) / 1.055, 2.4)
    p = parts(h).map(_cbx41h_2)
    return ((0.2126 * p[0]) + (0.7152 * p[1])) + (0.0722 * p[2])
def blend(a, b, k):
    x = parts(a)
    y = parts(b)
    def _cbx41h_3(v, i):
        return Math.round((v * (1 - k)) + (y[i] * k))
    return ("rgb(" + x.map(_cbx41h_3).join(",")) + ")"
def _cbx41h_4(id):
    cfor var i = 0; i < T.list.length; i += 1:
        if T.list[i].id == id:
            return T.list[i]
    return T.list[0]
T.get = _cbx41h_4
def _cbx41h_5():
    id = ""
    try:
        id = localStorage.getItem("boardly-theme")
    except Exception as e:
        # default
        pass
    return T.get(id)
T.current = _cbx41h_5
def _cbx41h_6(t):
    desk = t.c[0]
    paper = t.c[1]
    ink = t.c[2]
    hi = t.c[3]
    night = light(desk) < 0.4
    root = document.documentElement
    v = {"--desk": desk, "--paper": paper, "--sunk": blend(desk, "#000000", 0.3) if night else blend(desk, "#000000", 0.05), "--ink": ink, "--mute": blend(desk, ink, 0.6), "--rule": blend(desk, ink, 0.18 if night else 0.16), "--hi": hi, "--hi2": t.c[4], "--on-hi": "#0b0b00" if (light(hi) > 0.4) else "#ffffff", "--hi-rgb": parts(hi).join(","), "--wash": "rgba(255,255,255,.07)" if night else "rgba(0,0,0,.055)", "--pick": "rgba(255,255,255,.11)" if night else "rgba(0,0,0,.08)", "--field": blend(desk, "#000000", 0.45) if night else blend(paper, desk, 0.4), "--pop": blend(paper, "#000000", 0.15) if night else paper, "--warn": "#ff7a7a" if night else "#c4262b", "--lift": "0 14px 40px rgba(0,0,0,.6)" if night else "0 12px 32px rgba(20,24,40,.18)"}
    def _cbx41h_7(k):
        root.style.setProperty(k, v[k])
    Object.keys(v).forEach(_cbx41h_7)
    root.setAttribute("data-theme", t.id)
    root.style.colorScheme = "dark" if night else "light"
    m = document.querySelector("meta[name=\"theme-color\"]")
    if m:
        m.setAttribute("content", desk)
T.apply = _cbx41h_6
def _cbx41h_8(id):
    try:
        localStorage.setItem("boardly-theme", id)
    except Exception as e:
        # ok
        pass
    T.apply(T.get(id))
T.set = _cbx41h_8
T.apply(T.current())
