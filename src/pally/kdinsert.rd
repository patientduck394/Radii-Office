# radix: js wrap
# Pally Keydown Insert: ask Lib for a Keydown look ("glossy green button"), pick a style and a color, type the words, and it lands on the page as one Chip
# you can resize. Disassemble turns the chip into a group of normal shapes and text. Unlicense.
js("'use strict'")
P = window.Palette
X = window.PallyPro
PL = window.PL
if (not P) or (not PL):
    return
def _cb1yc3_1(id):
    return document.getElementById(id)
$ = _cb1yc3_1
ON_CLOUD = (location.hostname == "pally.radii-office.com") or ((location.hostname == "localhost") and (location.port == "8787"))
def pg():
    d = P.doc()
    return d.pages[d.cur]
def esc(s):
    def _cb1yc3_2(c):
        return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c]
    return String(s).replace(regex("[&<>\"]", "g"), _cb1yc3_2)
def clamp(v, a, b):
    return Math.max(a, Math.min(b, v))
def toast(m):
    if X and X.toast:
        X.toast(m)
# ---------- the catalog Lib knows ----------
cat = None
loading = None
def loadCatalog():
    if cat:
        return Promise.resolve(cat)
    if loading:
        return loading
    def _cb1yc3_3(ok, no):
        def _cb1yc3_4():
            def _cb1yc3_5(r):
                return r[1] != "Blocks"
            def _cb1yc3_6(r):
                return {"name": r[0], "cat": r[1], "codes": r[2]}
            list = (window.FBKDCAT or []).filter(_cb1yc3_5).map(_cb1yc3_6)
            BC = ["blue", "sky", "teal", "green", "lime", "yellow", "orange", "red", "pink", "purple", "indigo", "gray"]
            BS = ["soft", "solid", "outline", "dashed", "pill", "square", "tag", "glow", "gradient", "glass", "dot"]
            def _cb1yc3_7(s):
                def _cb1yc3_8(c):
                    return ((("{badge text | " + c) + " | ") + s) + "}"
                list.push({"name": s + " badge", "cat": "Badges", "codes": BC.map(_cb1yc3_8)})
            BS.forEach(_cb1yc3_7)
            def _cb1yc3_9(e):
                e.words = norm((e.name + " ") + e.cat)
            list.forEach(_cb1yc3_9)
            cat = list
            ok(cat)
        go = _cb1yc3_4
        if window.FBKDCAT:
            return go()
        s = document.createElement("script")
        s.src = "kdcatalog.js?v=20261219p" if ON_CLOUD else "../flowbin/kdcatalog.js?v=20261219p"
        s.onload = go
        def _cb1yc3_10():
            no(new Error("Lib could not open his book"))
        s.onerror = _cb1yc3_10
        document.head.appendChild(s)
    loading = new Promise(_cb1yc3_3)
    return loading
def norm(s):
    return String(s).toLowerCase().replace(regex("[^a-z0-9 ]+", "g"), " ").replace(regex("\\s+", "g"), " ").trim()
SYN = {"glossy": ["gel", "aero", "glass", "gloss", "jelly", "bubble"], "shiny": ["gel", "aero", "gloss", "glass"], "gloss": ["gel", "aero", "glass"], "glass": ["glass", "aero", "gel"], "button": ["chip", "label", "keycap", "tab"], "buttons": ["chip", "label", "keycap"], "pill": ["bubble", "chip", "orb"], "round": ["orb", "bubble", "drop"], "circle": ["orb", "bubble"], "bubble": ["bubble", "orb", "pop"], "badge": ["badge", "label", "tag"], "label": ["label", "tag", "ticket"], "tag": ["tag", "ticket", "label", "flag"], "sticker": ["label", "tag", "flag"], "highlight": ["highlight", "marker", "annotate", "pens"], "marker": ["highlight", "marker", "pens"], "pen": ["pens", "annotate", "marker"], "underline": ["underline", "marks"], "strike": ["strike"], "neon": ["neon", "glow"], "glow": ["glow", "neon", "orb"], "retro": ["retro", "pixel", "old"], "soft": ["soft", "jelly", "gel"], "bouncy": ["jelly"], "squishy": ["jelly"], "jelly": ["jelly"], "key": ["keycap", "keys"], "keyboard": ["keycap", "keys"], "ticket": ["ticket"], "speech": ["speech", "bubble"], "flag": ["flag"], "fold": ["dogear", "dogears"], "corner": ["corner", "brackets", "dogears"], "windows": ["aero"], "vista": ["aero"], "text": ["text", "effects"], "effect": ["effects", "text"], "fancy": ["unique", "effects"], "plain": ["flat", "soft"], "flat": ["flat", "plain"], "cute": ["bubble", "jelly", "orb"], "cool": ["neon", "glass", "aero"]}
COLORS = {"red": "R", "orange": "O", "gold": "GL", "amber": "GL", "yellow": "Y", "lime": "L", "green": "G", "turquoise": "TU", "teal": "T", "cyan": "C", "aqua": "C", "sky": "SK", "blue": "B", "indigo": "I", "violet": "V", "purple": "PR", "pink": "PK", "magenta": "MG", "white": "W", "silver": "SL", "gray": "SL", "grey": "SL", "black": "BK", "forest": "FG", "dark": "D"}
HEX = {"R": "#ef4444", "RD": "#ef4444", "O": "#f97316", "OR": "#f97316", "GL": "#eab308", "AM": "#f59e0b", "Y": "#facc15", "L": "#84cc16", "LM": "#84cc16", "G": "#22c55e", "TU": "#14b8a6", "T": "#0d9488", "AQ": "#2dd4bf", "C": "#06b6d4", "SK": "#38bdf8", "B": "#3b82f6", "I": "#6366f1", "V": "#8b5cf6", "P": "#a855f7", "PR": "#a855f7", "K": "#ec4899", "PK": "#ec4899", "M": "#d946ef", "MG": "#d946ef", "W": "#ffffff", "SL": "#94a3b8", "S": "#94a3b8", "F": "#166534", "FG": "#166534", "D": "#475569", "BK": "#111827", "red": "#ef4444", "orange": "#f97316", "yellow": "#facc15", "lime": "#84cc16", "green": "#22c55e", "teal": "#14b8a6", "sky": "#38bdf8", "blue": "#3b82f6", "indigo": "#6366f1", "purple": "#a855f7", "pink": "#ec4899", "gray": "#94a3b8"}
def letterOf(code):
    m = regex("^\\{badge text \\| ([a-z]+) \\|", "").exec(code)
    if m:
        return m[1]
    m = regex("[A-Z]{1,2}", "").exec(code.replace(regex("text", "g"), ""))
    return m[0] if m else ""
# Lib's search: words of the request (and what they usually mean) against names and shelves
def search(q):
    t = norm(q).split(" ").filter(Boolean)
    want = None
    if not t.length:
        def _cb1yc3_11(e):
            return ((e.cat == "Aero chips") or (e.cat == "Orbs and bubbles")) or (e.cat == "Gel and glass")
        return {"list": cat.filter(_cb1yc3_11).slice(0, 18), "color": None}
    def _cb1yc3_12(w):
        if COLORS[w]:
            want = COLORS[w]
    t.forEach(_cb1yc3_12)
    def _cb1yc3_13(w):
        return not COLORS[w]
    words = t.filter(_cb1yc3_13)
    ex = []
    def _cb1yc3_14(w):
        ex.push(w)
        def _cb1yc3_15(s):
            ex.push(s)
        (SYN[w] or []).forEach(_cb1yc3_15)
    words.forEach(_cb1yc3_14)
    def _cb1yc3_16(e):
        sc = 0
        hay = (" " + e.words) + " "
        def _cb1yc3_17(w):
            if hay.indexOf(" " + w) >= 0:
                sc += 4
            elif hay.indexOf(w) >= 0:
                sc += 2
        words.forEach(_cb1yc3_17)
        def _cb1yc3_18(w):
            if hay.indexOf(" " + w) >= 0:
                sc += 1.5
            elif (w.length > 3) and (hay.indexOf(w) >= 0):
                sc += 0.6
        ex.forEach(_cb1yc3_18)
        if ((e.cat == "Aero chips") or (e.cat == "Orbs and bubbles")) or (e.cat == "Gel and glass"):
            sc += 0.3 if sc else 0
        def _cb1yc3_19(c):
            return letterOf(c) == want
        if want and e.codes.some(_cb1yc3_19):
            sc += 1 if sc else 0.2
        return {"e": e, "sc": sc}
    def _cb1yc3_20(x):
        return x.sc > 0
    def _cb1yc3_21(a, b):
        return b.sc - a.sc
    res = cat.map(_cb1yc3_16).filter(_cb1yc3_20).sort(_cb1yc3_21)
    def _cb1yc3_22(x):
        return x.e
    return {"list": res.slice(0, 18).map(_cb1yc3_22), "color": want}
def codeFor(e, color):
    c = None
    if color:
        def _cb1yc3_23(x):
            return letterOf(x) == color
        c = e.codes.filter(_cb1yc3_23)[0]
    return (c or e.codes[Math.min(e.codes.length - 1, Math.floor(e.codes.length / 3))]) or e.codes[0]
# ---------- Lib ----------
BEAR = "<svg width=\"60\" height=\"43\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"18.44 65.8 173.04 123.22\" role=\"img\" aria-label=\"Lib, the Flowbin mascot\"><title>Lib, the Flowbin mascot</title><path fill=\"#22d3ee\" d=\"m 52.832031,65.832031 c -6.514385,0.205985 -13.194166,2.677259 -17.531897,7.687795 -4.301169,4.911984 -6.084793,11.511609 -6.471637,17.910977 -0.160762,2.545648 -0.06311,5.108262 0.296503,7.63365 -8.314845,10.811677 -12.194116,25.015197 -10.13797,38.535397 1.314179,8.87814 4.786647,17.45504 10.101651,24.69301 5.693697,7.70912 13.58163,13.63899 22.293912,17.54561 11.255565,5.12837 23.579878,7.41315 35.836221,8.47974 10.362677,0.86831 20.789516,0.88893 31.168806,0.31342 13.34082,-0.82195 26.7933,-2.98058 39.12872,-8.32119 8.81814,-3.8498 16.93916,-9.60815 22.78488,-17.3192 6.63896,-8.69666 10.53622,-19.44219 11.12844,-30.35874 0.55338,-11.97624 -3.33236,-24.07459 -10.62888,-33.571953 0.89693,-6.699828 0.16985,-13.702016 -2.55477,-19.918839 -2.26186,-4.971236 -6.34065,-9.154324 -11.43666,-11.209148 -5.69577,-2.39513 -12.21206,-2.753769 -18.16303,-1.130681 -6.79521,1.943382 -12.50242,6.936514 -15.7972,13.135639 -1.49798,2.736407 -2.61489,5.671722 -3.41748,8.683576 -4.8346,-1.002543 -9.77849,-1.327404 -14.69481,-1.665584 -3.23241,-0.193339 -6.46868,-0.310785 -9.70558,-0.396916 -0.28905,0.123236 -1.10128,-0.05438 -1.63758,0.04614 -7.584883,0.248332 -15.203581,0.59244 -22.683182,1.948128 -0.485992,0.140601 -0.33163,-0.880399 -0.571816,-1.203254 C 78.193695,80.792335 74.535625,74.516091 68.880761,70.503578 64.275907,67.165881 58.496431,65.562689 52.832031,65.832031 Z m 1.658203,9.572266 c 4.006793,-0.04625 8.139385,1.396295 10.839844,4.443359 2.901767,3.103426 4.695311,7.088829 5.859375,11.175782 0.477269,1.630744 0.673529,3.448923 1.117994,5.130418 0.83791,2.430772 3.858294,3.820027 6.231615,2.771925 2.742604,-0.908204 5.631527,-1.195105 8.447266,-1.607422 6.058134,-0.735439 12.140996,-0.985717 18.260782,-1.130927 8.24378,0.264736 16.47721,0.56927 24.58101,2.267646 1.42977,0.367264 2.86203,1.155185 4.37128,0.692131 1.95227,-0.427967 3.49306,-2.152607 3.69513,-4.143303 0.41819,-2.6719 1.10787,-5.256231 2.09694,-7.684151 1.49194,-3.613591 3.62937,-7.141436 6.85859,-9.447694 2.84767,-1.97545 6.39833,-2.635591 9.81221,-2.437339 3.8627,0.124689 7.95904,1.265714 10.58923,4.263491 3.27518,3.736273 4.18043,8.94818 4.25083,13.723223 0.0981,2.446366 -0.31507,4.871279 -0.47889,7.301224 0.0788,2.05913 1.79137,3.4221 2.8474,5.0176 3.79055,5.32359 6.38793,11.68846 7.44368,18.1366 1.1397,6.88559 0.37017,14.01401 -1.90694,20.59316 -1.88746,5.56557 -4.77333,10.82884 -8.76063,15.20682 -6.44013,7.14946 -15.25564,11.70791 -24.34127,14.5456 -10.25521,3.19591 -20.96473,4.47427 -31.63617,4.97658 -8.52318,0.34926 -17.078434,0.26345 -25.573951,-0.38008 -10.865036,-0.87827 -21.823068,-2.74535 -31.952981,-6.95371 -7.689923,-3.21394 -14.823306,-7.98848 -19.91644,-14.64005 -4.778758,-6.28048 -7.740367,-13.87813 -8.81049,-21.67737 -1.496833,-11.4422 2.176217,-23.34477 9.48827,-32.21647 1.200161,-1.39512 1.076004,-3.358765 0.766812,-5.049424 -0.543867,-5.169091 -0.332941,-10.622169 1.888488,-15.405084 1.446959,-3.066067 4.117068,-5.577837 7.396683,-6.549428 2.113459,-0.688511 4.356453,-0.915917 6.534333,-0.923107 z\"/><path fill=\"#22d3ee\" d=\"m 81.015625,112.32031 c -2.658455,0.0116 -4.860805,2.57661 -4.636804,5.19219 0.01984,6.15755 -0.05796,12.31842 0.05387,18.47383 0.264117,2.7553 3.272066,4.81755 5.939384,4.04088 2.339351,-0.53706 3.893215,-2.99933 3.624228,-5.34362 -0.01954,-6.05755 0.05722,-12.11841 -0.054,-18.17383 -0.243734,-2.38361 -2.53731,-4.32424 -4.92668,-4.18945 z m 47.624995,0 c -2.65845,0.0116 -4.8608,2.57661 -4.6368,5.19219 0.0198,6.15755 -0.058,12.31842 0.0539,18.47383 0.26411,2.7553 3.27206,4.81755 5.93938,4.04088 2.33935,-0.53706 3.89321,-2.99933 3.62423,-5.34362 -0.0195,-6.05755 0.0572,-12.11841 -0.054,-18.17383 -0.24373,-2.38361 -2.53731,-4.32424 -4.92668,-4.18945 z\"/></svg>"
# Lib's own cyan mascot (flowbin/brand/assets/lib-cyan.svg, CC0)
# ---------- the window ----------
win = None
st = {"q": "", "list": [], "sel": None, "color": None, "text": "Hello", "size": 100, "replace": None, "busy": 0}
def previewHtml(code, text):
    try:
        return PL.kdRender(code, text or "Aa").html
    except Exception as e:
        return esc(text or "Aa")
def render():
    if not win:
        return
    b = win.querySelector(".kdb")
    hasKd = not (not (window.Keydown and window.Keydown.render))
    msg = "Hmm, my shelves have nothing like that. Try another word, like glossy, bubble, badge, neon or highlight!" if ((not st.list.length) and st.q) else ((((("I found " + st.list.length) + " style") + ("" if (st.list.length == 1) else "s")) + " for you! Pick one!") if st.q else "Hi, I am Lib! Tell me the look you want, like \"glossy green button\", and I will find a Keydown style!")
    def _cb1yc3_24(e, i):
        code = codeFor(e, st.color or (st.color if (st.sel and (st.sel == e)) else None))
        return ((((((((("<button type=\"button\" class=\"kdc" + (" on" if (st.sel == e) else "")) + "\" data-i=\"") + i) + "\"><span class=\"kdp\">") + (previewHtml(code, st.text or "Aa") if hasKd else "")) + "</span><b>") + esc(e.name)) + "</b><small>") + esc(e.cat)) + "</small></button>"
    cards = st.list.map(_cb1yc3_24).join("")
    def _cb1yc3_25(c):
        return [letterOf(c), c]
    def _cb1yc3_26(x):
        return x[0]
    sel = st.sel
    colors = sel.codes.map(_cb1yc3_25).filter(_cb1yc3_26) if sel else []
    cur = (st.color or letterOf(codeFor(sel, None))) if sel else None
    def _cb1yc3_27(c):
        return ((((((("<button type=\"button\" data-c=\"" + esc(c[0])) + "\" class=\"") + ("on" if (c[0] == cur) else "")) + "\" title=\"") + esc(c[0])) + "\" style=\"background:") + (HEX[c[0]] or "#888")) + "\"></button>"
    def _cb1yc3_28(c):
        return ((((((("<button type=\"button\" data-c=\"" + esc(c[0])) + "\" class=\"") + ("on" if (c[0] == cur) else "")) + "\" title=\"") + esc(c[0])) + "\" style=\"background:") + (HEX[c[0]] or "#888")) + "\"></button>"
    def _cb1yc3_29(c):
        return ((((((("<button type=\"button\" data-c=\"" + esc(c[0])) + "\" class=\"") + ("on" if (c[0] == cur) else "")) + "\" title=\"") + esc(c[0])) + "\" style=\"background:") + (HEX[c[0]] or "#888")) + "\"></button>"
    def _cb1yc3_30(c):
        return ((((((("<button type=\"button\" data-c=\"" + esc(c[0])) + "\" class=\"") + ("on" if (c[0] == cur) else "")) + "\" title=\"") + esc(c[0])) + "\" style=\"background:") + (HEX[c[0]] or "#888")) + "\"></button>"
    b.innerHTML = ((((((((("<div class=\"kdlib\">" + BEAR) + "<p>") + esc(msg)) + "</p></div><div class=\"kdsrch\"><input type=\"search\" id=\"kdq\" placeholder=\"Ask Lib: glossy green button, neon tag, highlight...\" value=\"") + esc(st.q)) + "\" autocomplete=\"off\"></div>") + "<div class=\"kdgrid\">") + (cards or "")) + "</div>") + (((((((((((((((("<div class=\"kdpick\"><h6>" + esc(sel.name)) + "</h6><label class=\"kdr\">Words<input type=\"text\" id=\"kdt\" maxlength=\"40\" value=\"") + esc(st.text)) + "\"></label>") + ((("<div class=\"kdr\">Color<span class=\"kdcol\">" + colors.map(_cb1yc3_30).join("")) + "</span></div>") if (colors.length > 1) else "")) + "<label class=\"kdr\">Size<input type=\"range\" id=\"kds\" min=\"30\" max=\"400\" value=\"") + st.size) + "\"><i>") + st.size) + "%</i></label>") + "<div class=\"kdbtns\"><button type=\"button\" class=\"tb pri\" id=\"kdgo\">") + ("Use this style" if st.replace else "Insert as a chip")) + "</button>") + ("" if st.replace else "<button type=\"button\" class=\"tb\" id=\"kdsep\">Insert as pieces</button>")) + "</div><p class=\"kdnote\">A chip is one element you can resize. Disassemble it later to move every piece!</p></div>") if sel else "")
    wire()
def wire():
    q = win.querySelector("#kdq")
    if q:
        def _cb1yc3_31():
            st.q = q.value
            r = search(st.q)
            st.list = r.list
            st.color = r.color
            if st.sel and (st.list.indexOf(st.sel) < 0):
                st.sel = None
            refreshList()
        q.oninput = _cb1yc3_31
        def _cb1yc3_32(e):
            if ((e.key == "Enter") and st.list[0]) and (not st.sel):
                pick(st.list[0])
        q.onkeydown = _cb1yc3_32
    def _cb1yc3_33(b):
        def _cb1yc3_34():
            pick(st.list[+b.dataset.i])
        b.onclick = _cb1yc3_34
    win.querySelectorAll(".kdc").forEach(_cb1yc3_33)
    t = win.querySelector("#kdt")
    if t:
        def _cb1yc3_35():
            st.text = t.value
            refreshPreviews()
        t.oninput = _cb1yc3_35
    def _cb1yc3_36(b):
        def _cb1yc3_37():
            st.color = b.dataset.c
            render()
        b.onclick = _cb1yc3_37
    win.querySelectorAll(".kdcol button").forEach(_cb1yc3_36)
    s = win.querySelector("#kds")
    if s:
        def _cb1yc3_38():
            st.size = +s.value
            s.nextSibling.textContent = st.size + "%"
        s.oninput = _cb1yc3_38
    go = win.querySelector("#kdgo")
    if go:
        def _cb1yc3_39():
            insert(False)
        go.onclick = _cb1yc3_39
    sp = win.querySelector("#kdsep")
    if sp:
        def _cb1yc3_40():
            insert(True)
        sp.onclick = _cb1yc3_40
def refreshList():
    keep = win.querySelector("#kdq").selectionStart
    qv = win.querySelector("#kdq").value
    render()
    q = win.querySelector("#kdq")
    q.focus()
    try:
        q.setSelectionRange(keep, keep)
    except Exception as e:
        pass
def refreshPreviews():
    def _cb1yc3_41(b):
        e = st.list[+b.dataset.i]
        code = codeFor(e, st.color)
        b.querySelector(".kdp").innerHTML = previewHtml(code, st.text or "Aa")
    win.querySelectorAll(".kdc").forEach(_cb1yc3_41)
def pick(e):
    st.sel = e
    letters = e.codes.map(letterOf)
    if (not st.color) or (letters.indexOf(st.color) < 0):
        st.color = letterOf(codeFor(e, st.color))
    render()
    t = win.querySelector("#kdt")
    if t:
        t.focus()
        t.select()
def pageDark():
    b = pg().bg or {}
    c = String(b.c1 if (b.t == "grad") else (b.c or "#ffffff")).replace("#", "")
    if c.length == 3:
        c = c.replace(regex(".", "g"), "$&$&")
    n = parseInt(c, 16) or 0xffffff
    return ((((0.2126 * ((n >> 16) & 255)) + (0.7152 * ((n >> 8) & 255))) + (0.0722 * (n & 255))) / 255) < 0.45
def insert(pieces):
    if (not st.sel) or st.busy:
        return
    e0 = st.sel
    code = codeFor(e0, st.color)
    text = st.text or "Aa"
    st.busy = 1
    toast("Lib is building your chip...")
    def _cb1yc3_42(chip):
        p = pg()
        base = 1000 if p.wb else Math.min(p.w, p.h)
        sc = (((base * 0.075) / chip.H0) * st.size) / 100
        chip.w = Math.max(8, Math.round(chip.W0 * sc))
        chip.h = Math.max(8, Math.round(chip.H0 * sc))
        if chip.kd:
            chip.kd.sc0 = sc
        # the size it was made at: its border and text are drawn at this size (a later resize stretches the middle)
        if st.replace:
            def _cb1yc3_43(x):
                return x.id == st.replace
            var old = p.els.filter(_cb1yc3_43)[0]
            if old:
                var s0 = old.h / (old.H0 or old.h)
                chip.w = Math.round(chip.W0 * s0)
                chip.h = Math.round(chip.H0 * s0)
                if chip.kd:
                    chip.kd.sc0 = s0
                Object.assign(old, {"parts": chip.parts, "W0": chip.W0, "H0": chip.H0, "w": chip.w, "h": chip.h, "kd": chip.kd, "name": chip.name})
                P.drawPage()
                P.commit()
                P.select([old.id])
                P.render and P.render()
                toast("Style changed!")
                st.replace = None
                close()
                return
        P.addEl(chip)
        if pieces:
            disassemble(chip.id)
            toast("Inserted as grouped pieces!")
        else:
            toast("Chip inserted! Resize it, or Disassemble it to tinker!")
    def _cb1yc3_44(err):
        toast(err.message or "That did not work!")
    def _cb1yc3_45():
        st.busy = 0
    PL.kdChip(code, text, {"name": e0.name, "scale": 1, "dark": pageDark()}).then(_cb1yc3_42).catch(_cb1yc3_44).then(_cb1yc3_45)
def open(opts):
    opts = opts or {}
    st.replace = opts.replace or None
    if not win:
        win = document.createElement("div")
        win.className = "kdi"
        win.innerHTML = "<div class=\"kdh\"><b>Keydown Insert</b><button type=\"button\" title=\"Close\" aria-label=\"Close\">×</button></div><div class=\"kdb\"></div>"
        document.body.appendChild(win)
        win.querySelector(".kdh button").onclick = close
        var hd = win.querySelector(".kdh")
        def _cb1yc3_46(ev):
            if ev.target.closest("button"):
                return
            r = win.getBoundingClientRect()
            sx = ev.clientX
            sy = ev.clientY
            hd.setPointerCapture(ev.pointerId)
            def _cb1yc3_47(e):
                win.style.left = clamp((r.left + e.clientX) - sx, 0, innerWidth - 80) + "px"
                win.style.top = clamp((r.top + e.clientY) - sy, 0, innerHeight - 40) + "px"
                win.style.right = "auto"
            mv = _cb1yc3_47
            def _cb1yc3_48():
                hd.removeEventListener("pointermove", mv)
                hd.removeEventListener("pointerup", up)
            up = _cb1yc3_48
            hd.addEventListener("pointermove", mv)
            hd.addEventListener("pointerup", up)
        hd.addEventListener("pointerdown", _cb1yc3_46)
    win.hidden = False
    win.querySelector(".kdb").innerHTML = ("<div class=\"kdlib\">" + BEAR) + "<p>Lib is opening his book...</p></div>"
    def _cb1yc3_49():
        return PL.kdSheet() if PL.kdSheet else 0
    def _cb1yc3_50():
        r = search(st.q)
        st.list = r.list
        st.color = r.color or st.color
        render()
        q = win.querySelector("#kdq")
        if q:
            q.focus()
    def _cb1yc3_51(err):
        win.querySelector(".kdb").innerHTML = ((("<div class=\"kdlib\">" + BEAR) + "<p>") + esc(err.message or "I could not open my book!")) + " Check your connection and try again!</p></div>"
    Promise.all([loadCatalog(), KDText.ready().then(_cb1yc3_49) if window.KDText else Promise.reject(new Error("Keydown is not here"))]).then(_cb1yc3_50).catch(_cb1yc3_51)
def close():
    if win:
        win.hidden = True
    st.replace = None
def _cb1yc3_52(e):
    if (((e.key == "Escape") and win) and (not win.hidden)) and (not document.querySelector(".pro-pop")):
        close()
document.addEventListener("keydown", _cb1yc3_52)
# ---------- chips on the page ----------
def disassemble(id):
    p = pg()
    ids = [id] if id else P.sel()
    done = []
    def _cb1yc3_53(i):
        def _cb1yc3_54(x):
            return x.id
        at = p.els.map(_cb1yc3_54).indexOf(i)
        e = p.els[at]
        if (not e) or (e.type != "chip"):
            return
        parts = PL.chipExpand(e)
        p.els.splice.apply(p.els, [at, 1].concat(parts))
        def _cb1yc3_55(q):
            done.push(q.id)
        parts.forEach(_cb1yc3_55)
    ids.forEach(_cb1yc3_53)
    if not done.length:
        toast("Pick a chip first!")
        return
    P.drawPage()
    P.commit()
    P.select(done)
    P.render and P.render()
    return done
def editText(anchor):
    def _cb1yc3_56(x):
        return (P.sel().indexOf(x.id) >= 0) and (x.type == "chip")
    e = pg().els.filter(_cb1yc3_56)[0]
    if (not e) or (not e.kd):
        return
    def _cb1yc3_57(p):
        def _cb1yc3_58():
            txt = inp.value or "Aa"
            def _cb1yc3_59(n):
                s0 = e.h / e.H0
                if n.kd:
                    n.kd.sc0 = s0
                Object.assign(e, {"parts": n.parts, "W0": n.W0, "H0": n.H0, "w": Math.round(n.W0 * s0), "h": Math.round(n.H0 * s0), "kd": n.kd})
                P.drawPage()
                P.commit()
                P.select([e.id])
                P.render and P.render()
                q = document.querySelector(".pro-pop")
                if q:
                    q.classList.add("out")
            def _cb1yc3_60(er):
                toast(er.message or "That did not work!")
            PL.kdChip(e.kd.code, txt, {"name": e.name, "dark": pageDark()}).then(_cb1yc3_59).catch(_cb1yc3_60)
        inp = p.querySelector("#kdw")
        go = _cb1yc3_58
        p.querySelector("#kdwg").onclick = go
        def _cb1yc3_61(ev):
            if ev.key == "Enter":
                go()
        inp.onkeydown = _cb1yc3_61
        def _cb1yc3_62():
            inp.focus()
            inp.select()
        setTimeout(_cb1yc3_62, 60)
    X.open(anchor, ("<h5>Chip words</h5><label>Words<input type=\"text\" id=\"kdw\" maxlength=\"40\" value=\"" + esc(e.kd.text or "")) + "\"></label><button class=\"pro-go\" id=\"kdwg\">Change the words</button>", _cb1yc3_57)
def restyle():
    def _cb1yc3_63(x):
        return (P.sel().indexOf(x.id) >= 0) and (x.type == "chip")
    e = pg().els.filter(_cb1yc3_63)[0]
    if not e:
        return
    st.text = (e.kd and e.kd.text) or "Hello"
    st.sel = None
    open({"replace": e.id})
if X and X.btn:
    def _cb1yc3_64():
        open()
    X.btn("auto", "Keydown Insert", _cb1yc3_64)
window.PallyChip = {"open": open, "close": close, "disassemble": disassemble, "editText": editText, "restyle": restyle}
