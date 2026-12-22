# radix: js
# NWSS: the style language of Nextweb, CSS made friendly. No braces, no semicolons, no units to remember: words like "big", "soft" and "round"
# mean the right thing. It also has the power tools of bigger style languages:
#
# $cyan: #30d3e5                       a variable
# mixin gel(fill, edge, ink):          a reusable bundle of styles with parts you fill in
# background: gradient down $fill to clear
# border: 2 $edge
# color: $ink
# shadow: 0 3 6 rgba(0,0,0,.06), inset 0 1 1 rgba(255,255,255,.4)
# chip.bubble:
# use gel(#30d3e5, #26a3b1, #043e44)
# before:                            a pretend element drawn inside
# position: absolute
# ...
# hover:
# lift: 1
# keyframes pulse:                     an animation
# from:
# opacity: 1
# to:
# opacity: .5
#
# NWSS.compile(text) gives { css, problems }. Only known styles and checked values become CSS, so a stylesheet can never load anything
# or run anything (no url(), no @import, no scripts). NWSS.inline({color: "red"}) checks styles for one element. Uncopyright.
def _cbyw4e_1(root):
    js("'use strict'")
    SIZE = {"tiny": "12px", "small": "14px", "normal": "16px", "medium": "18px", "big": "22px", "large": "30px", "huge": "46px", "giant": "68px"}
    SPACE = {"none": "0", "tiny": "4px", "small": "8px", "medium": "16px", "big": "24px", "large": "32px", "huge": "56px", "giant": "88px"}
    ROUND = {"none": "0", "small": "6px", "medium": "12px", "big": "24px", "round": "999px", "full": "999px", "circle": "50%"}
    SHADOW = {"none": "none", "soft": "0 4px 14px rgba(0,0,0,.18)", "medium": "0 8px 24px rgba(0,0,0,.28)", "big": "0 16px 44px rgba(0,0,0,.4)", "glow": "0 0 26px var(--accent)"}
    THEMEC = {"accent": "var(--accent)", "accent2": "var(--accent2)", "text": "var(--text)", "dim": "var(--dim)", "panel": "var(--panel)", "background": "var(--bg)", "line": "var(--line)"}
    FRIEND = {"sky": "#38bdf8", "ocean": "#0ea5e9", "mint": "#34d399", "peach": "#fdba74", "lavender": "#c4b5fd", "coral": "#fb7185", "sand": "#e7d9b8", "sun": "#fbbf24", "night": "#0f172a", "snow": "#f8fafc", "slate": "#475569", "rose": "#f43f5e", "lime": "#a3e635", "plum": "#7e22ce"}
    FONTS = {"nice": "var(--font)", "code": "var(--mono)", "fancy": "Georgia, \"Times New Roman\", serif", "classic": "Georgia, \"Times New Roman\", serif", "plain": "Arial, Helvetica, sans-serif"}
    DIRS = {"down": "180deg", "up": "0deg", "right": "90deg", "left": "270deg", "diagonal": "135deg"}
    COMPS = "title item heading text button link image icon input textarea checkbox select slider row column card grid box group list table divider spacer badge chip keydown code quote progress".split(" ")
    CURSORS = "pointer default text grab move not-allowed help".split(" ")
    EASE = {"smooth": "ease", "ease": "ease", "linear": "linear", "in": "ease-in", "out": "ease-out", "in-out": "ease-in-out", "bounce": "cubic-bezier(.34,1.56,.64,1)"}
    TPROP = {"all": "all", "color": "color", "background": "background-color", "border": "border-color", "shadow": "box-shadow", "size": "font-size", "move": "transform", "transform": "transform", "opacity": "opacity", "space": "padding", "width": "width", "height": "height"}
    COLOR = regex("^(#[0-9a-f]{3,8}|(?:rgba?|hsla?|oklab|oklch)\\([-+0-9eE., %\\/deg]+\\)|[a-z]{3,22})$", "i")
    def splitTop(s, sep):
        # split on a separator that is outside brackets
        out = []
        d = 0
        cur = ""
        cfor var i = 0; i < s.length; i += 1:
            var c = s[i]
            if c == "(":
                d += 1
            elif c == ")":
                d -= 1
            if (c == sep) and (d == 0):
                out.push(cur)
                cur = ""
            else:
                cur += c
        out.push(cur)
        def _cbyw4e_2(x):
            return x.trim()
        return out.map(_cbyw4e_2).filter(Boolean)
    def tokens(s):
        # words, keeping rgba(...) together
        out = []
        d = 0
        cur = ""
        cfor var i = 0; i < s.length; i += 1:
            var c = s[i]
            if c == "(":
                d += 1
            elif c == ")":
                d -= 1
            if regex("\\s", "").test(c) and (d == 0):
                if cur:
                    out.push(cur)
                cur = ""
            else:
                cur += c
        if cur:
            out.push(cur)
        return out
    def color(v):
        v = String(v).trim().toLowerCase()
        if THEMEC[v]:
            return THEMEC[v]
        if FRIEND[v]:
            return FRIEND[v]
        if (v == "clear") or (v == "transparent"):
            return "transparent"
        fm = regex("^(lighten|darken|fade|mix)\\((.+)\\)$", "").exec(v)
        if fm:
            var a = splitTop(fm[2], ",")
            var base = color(a[0])
            var n = parseFloat(a[1])
            if fm[1] == "mix":
                if a.length < 2:
                    raise new Error("mix(color1, color2, percent) needs two colors")
                return ((((("color-mix(in srgb, " + base) + " ") + (Math.max(0, Math.min(100, parseFloat(a[2]))) if isFinite(parseFloat(a[2])) else 50)) + "%, ") + color(a[1])) + ")"
            if not ((n >= 0) and (n <= 100)):
                raise new Error(fm[1] + "(color, amount) takes an amount from 0 to 100")
            if fm[1] == "lighten":
                return ((("color-mix(in srgb, " + base) + ", white ") + n) + "%)"
            if fm[1] == "darken":
                return ((("color-mix(in srgb, " + base) + ", black ") + n) + "%)"
            return ((("color-mix(in srgb, " + base) + " ") + (100 - n)) + "%, transparent)"
        if COLOR.test(v):
            return v
        raise new Error(("\"" + v) + "\" is not a color. Try a name like orange, a code like #ff9b3d, accent, or lighten(accent, 20)")
    def len(v, table):
        v = String(v).trim().toLowerCase()
        if table and (table[v] != undefined):
            return table[v]
        if regex("^-?[0-9.]+$", "").test(v):
            return v + "px"
        if regex("^-?[0-9.]+(px|%|em|rem|vh|vw)$", "").test(v):
            return v
        raise new Error((("\"" + v) + "\" is not a size. Use a number like 12, or a word like ") + Object.keys(table or SPACE).slice(0, 5).join(", "))
    def lens(v, table):
        def _cbyw4e_3(x):
            return len(x, table)
        return tokens(String(v)).slice(0, 4).map(_cbyw4e_3).join(" ")
    def dimen(v):
        v = String(v).trim().toLowerCase()
        if v == "full":
            return "100%"
        if v == "half":
            return "50%"
        if v == "auto":
            return "auto"
        if v == "screen":
            return "100vh"
        return len(v, {})
    def time(v):
        v = String(v)
        if regex("^[0-9.]+(s|ms)$", "").test(v):
            return v
        if regex("^[0-9.]+$", "").test(v):
            return v + "s"
        raise new Error(("\"" + v) + "\" is not a time. Try .3s or 200ms")
    # gradient [direction or 160deg] stop to stop ...   (a stop is a color and an optional percent)
    def gradient(v):
        parts = String(v).trim().split(regex("\\s+to\\s+", "i"))
        first = tokens(parts[0])
        dir = "135deg"
        if (first.length > 1) and (DIRS[first[0].toLowerCase()] or regex("^-?[0-9.]+deg$", "").test(first[0])):
            dir = DIRS[first[0].toLowerCase()] or first[0]
            parts[0] = first.slice(1).join(" ")
        if parts.length < 2:
            raise new Error("A gradient needs two colors, like \"gradient orange to pink\"")
        def _cbyw4e_4(p):
            t = tokens(p)
            pc = (" " + t.pop()) if regex("^-?[0-9.]+%$", "").test(t[t.length - 1] or "") else ""
            return color(t.join(" ")) + pc
        return ((("linear-gradient(" + dir) + ", ") + parts.slice(0, 6).map(_cbyw4e_4).join(", ")) + ")"
    def bg(v):
        return ("background:" + gradient(v.replace(regex("^gradient\\s+", "i"), ""))) if regex("^gradient\\s+", "i").test(v) else ("background:" + color(v))
    # shadow lists: "0 3 6 rgba(0,0,0,.06), inset 0 1 1 white"
    def shadowList(v):
        def _cbyw4e_5(one):
            t = tokens(one)
            inset = False
            nums = []
            col = None
            def _cbyw4e_6(x):
                if x.toLowerCase() == "inset":
                    inset = True
                elif regex("^-?[0-9.]+(px)?$", "").test(x):
                    nums.push(parseFloat(x) + "px")
                else:
                    col = color(x)
            t.forEach(_cbyw4e_6)
            if (nums.length < 2) or (nums.length > 4):
                raise new Error("A shadow looks like \"0 4 12 black\": across, down, then optional blur and spread")
            return ((("inset " if inset else "") + nums.join(" ")) + " ") + (col or "rgba(0,0,0,.25)")
        return splitTop(String(v), ",").slice(0, 6).map(_cbyw4e_5).join(", ")
    def offset(side):
        def _cbyw4e_7(v):
            return (side + ":") + len(v, {})
        return _cbyw4e_7
    # each style: a function from the value (true for a bare word) to a CSS declaration (or several, joined by ;)
    def _cbyw4e_8(v):
        return "color:" + color(v)
    def _cbyw4e_9(v):
        return bg(String(v))
    def _cbyw4e_10(v):
        return bg(String(v))
    def _cbyw4e_11(v):
        return "font-size:" + len(v, SIZE)
    def _cbyw4e_12(v):
        return "font-weight:" + (700 if ((v == True) or regex("^(yes|on|true)$", "i").test(v)) else 400)
    def _cbyw4e_13(v):
        if regex("^(bold|normal|[1-9]00)$", "").test(String(v)):
            return "font-weight:" + (700 if (v == "bold") else v)
        raise new Error("weight is bold, normal or a number like 600")
    def _cbyw4e_14(v):
        return "font-style:" + ("italic" if ((v == True) or regex("^(yes|on|true)$", "i").test(v)) else "normal")
    def _cbyw4e_15(v):
        return "text-decoration:" + ("underline" if ((v == True) or regex("^(yes|on|true)$", "i").test(v)) else "none")
    def _cbyw4e_16():
        return "text-decoration:line-through"
    def _cbyw4e_17():
        return "text-align:center"
    def _cbyw4e_18():
        return "text-align:left"
    def _cbyw4e_19():
        return "text-align:right"
    def _cbyw4e_20(v):
        v = String(v).toLowerCase()
        if regex("^(left|center|right)$", "").test(v):
            return "text-align:" + v
        raise new Error("align is left, center or right")
    def _cbyw4e_21(v):
        v = String(v).toLowerCase()
        if FONTS[v]:
            return "font-family:" + FONTS[v]
        raise new Error("font is one of " + Object.keys(FONTS).join(", "))
    def _cbyw4e_22(v):
        return "letter-spacing:" + len(v, {})
    def _cbyw4e_23(v):
        if not regex("^[0-9.]+$", "").test(String(v)):
            raise new Error("line space is a number like 1.6")
        return "line-height:" + v
    def _cbyw4e_24(v):
        return "padding:" + lens(v, SPACE)
    def _cbyw4e_25(v):
        return "margin:" + lens(v, SPACE)
    def _cbyw4e_26(v):
        return "gap:" + len(v, SPACE)
    def _cbyw4e_27(v):
        return "border-radius:" + ("12px" if (v == True) else lens(v, ROUND))
    def _cbyw4e_28(v):
        if v == True:
            return "border:1px solid var(--line)"
        if regex("^(none|off|no)$", "i").test(v):
            return "border:none"
        t = tokens(String(v))
        w = "1px"
        c = "var(--line)"
        st = "solid"
        def _cbyw4e_29(x):
            if regex("^[0-9.]+(px)?$", "").test(x):
                w = parseFloat(x) + "px"
            elif regex("^(solid|dashed|dotted)$", "i").test(x):
                st = x.toLowerCase()
            else:
                c = color(x)
        t.forEach(_cbyw4e_29)
        return (((("border:" + w) + " ") + st) + " ") + c
    def _cbyw4e_30(v):
        if v == True:
            v = "soft"
        k = String(v).toLowerCase()
        if SHADOW[k]:
            return "box-shadow:" + SHADOW[k]
        return "box-shadow:" + shadowList(v)
    def _cbyw4e_31(v):
        return "text-shadow:" + shadowList(v).replace(regex("inset ", "g"), "")
    def _cbyw4e_32(v):
        return "width:" + dimen(v)
    def _cbyw4e_33(v):
        return "height:" + dimen(v)
    def _cbyw4e_34(v):
        return "max-width:" + dimen(v)
    def _cbyw4e_35(v):
        return "min-width:" + dimen(v)
    def _cbyw4e_36(v):
        return "min-height:" + dimen(v)
    def _cbyw4e_37(v):
        return "max-height:" + dimen(v)
    def _cbyw4e_38(v):
        n = (parseFloat(v) / 100) if regex("%$", "").test(String(v)) else Number(v)
        if not ((n >= 0) and (n <= 1)):
            raise new Error("opacity is between 0 and 1, like 0.5, or 50%")
        return "opacity:" + n
    def _cbyw4e_39():
        return "display:none"
    def _cbyw4e_40(v):
        k = String(v).toLowerCase().replace(regex("\\s+", "g"), " ")
        map = {"inline": "inline", "block": "block", "flex": "flex", "grid": "grid", "none": "none", "inline block": "inline-block", "inline flex": "inline-flex", "inline grid": "inline-grid"}
        if not map[k]:
            raise new Error("display is one of " + Object.keys(map).join(", "))
        return "display:" + map[k]
    def _cbyw4e_41(v):
        v = String(v).toLowerCase()
        if not regex("^(top|middle|bottom|baseline)$", "").test(v):
            raise new Error("vertical is top, middle, bottom or baseline")
        return "vertical-align:" + v
    def _cbyw4e_42():
        return "white-space:nowrap"
    def _cbyw4e_43():
        return "justify-content:space-between"
    def _cbyw4e_44():
        return "align-items:center"
    def _cbyw4e_45():
        return "flex-wrap:wrap"
    def _cbyw4e_46():
        return "flex-wrap:nowrap"
    def _cbyw4e_47(v):
        v = String(v).toLowerCase()
        if CURSORS.indexOf(v) < 0:
            raise new Error("cursor is one of " + CURSORS.join(", "))
        return "cursor:" + v
    def _cbyw4e_48():
        return "transition:all .2s ease"
    def _cbyw4e_49(v):
        def _cbyw4e_50(one):
            t = tokens(one)
            prop = "all"
            dur = ".2s"
            ease = "ease"
            def _cbyw4e_51(x, i):
                k = x.toLowerCase()
                if TPROP[k]:
                    prop = TPROP[k]
                elif EASE[k]:
                    ease = EASE[k]
                elif regex("^[0-9.]+(s|ms)?$", "").test(k):
                    dur = time(k)
                else:
                    raise new Error(("\"" + x) + "\" is not part of a transition. Try: transition: background .3s, move .2s bounce")
            t.forEach(_cbyw4e_51)
            return (((prop + " ") + dur) + " ") + ease
        return "transition:" + splitTop(String(v), ",").slice(0, 5).map(_cbyw4e_50).join(", ")
    def _cbyw4e_52(v):
        t = tokens(String(v))
        name = None
        dur = "1s"
        ease = "ease"
        iter = "1"
        dir = ""
        delay = ""
        def _cbyw4e_53(x):
            k = x.toLowerCase()
            if regex("^[0-9.]+(s|ms)$", "").test(k):
                if (dur == "1s") and (not name):
                    dur = k
                elif name and (dur != "1s"):
                    delay = k
                else:
                    dur = k
            elif k == "forever":
                iter = "infinite"
            elif regex("^[0-9]+$", "").test(k):
                iter = k
            elif EASE[k]:
                ease = EASE[k]
            elif (k == "alternate") or (k == "reverse"):
                dir = k
            elif regex("^[a-z][a-z0-9-]{0,30}$", "").test(k) and (not name):
                name = k
            else:
                raise new Error(("\"" + x) + "\" is not part of an animation. Try: animation: pulse 2s forever")
        t.forEach(_cbyw4e_53)
        if not name:
            raise new Error("animation needs the name of a keyframes block, like \"animation: pulse 2s forever\"")
        return (((((((("animation:nwk-" + name) + " ") + dur) + " ") + ease) + ((" " + delay) if delay else "")) + " ") + iter) + ((" " + dir) if dir else "")
    def _cbyw4e_54(v):
        n = 1.05 if (v == True) else Number(v)
        if not ((n > 0) and (n < 4)):
            raise new Error("grow is a number like 1.05")
        return ("transform:scale(" + n) + ")"
    def _cbyw4e_55(v):
        n = Number(v)
        if not isFinite(n):
            raise new Error("turn is a number of degrees, like 5")
        return ("transform:rotate(" + n) + "deg)"
    def _cbyw4e_56(v):
        n = 3 if (v == True) else Number(v)
        if not isFinite(n):
            raise new Error("lift is a number like 4")
        return ("transform:translateY(" + (-n)) + "px)"
    def _cbyw4e_57(v):
        n = Number(v)
        if not ((n >= 0) and (n <= 40)):
            raise new Error("blur is a number from 0 to 40")
        return ((("backdrop-filter:blur(" + n) + "px);-webkit-backdrop-filter:blur(") + n) + "px)"
    def _cbyw4e_58(v):
        v = String(v).toLowerCase()
        if not regex("^(relative|absolute|sticky)$", "").test(v):
            raise new Error("position is relative, absolute or sticky")
        return "position:" + v
    def _cbyw4e_59(v):
        return "inset:" + lens(v, {})
    def _cbyw4e_60(v):
        n = Number(v)
        if not ((n >= (-10)) and (n <= 100)):
            raise new Error("z is a number from -10 to 100")
        return "z-index:" + n
    def _cbyw4e_61(v):
        v = String(v).toLowerCase()
        if not regex("^(hidden|auto|visible|clip)$", "").test(v):
            raise new Error("overflow is hidden, auto, visible or clip")
        return "overflow:" + v
    def _cbyw4e_62(v):
        v = String(v).toLowerCase()
        if not regex("^(none|auto)$", "").test(v):
            raise new Error("pointer is none or auto")
        return "pointer-events:" + v
    def _cbyw4e_63(v):
        v = String(v).trim()
        if v == "empty":
            return "content:\"\""
        m = regex("^\"([^\"\\\\\\n]*)\"$", "").exec(v) or regex("^'([^'\\\\\\n]*)'$", "").exec(v)
        if not m:
            raise new Error("content is text in quotes, like content: \"Hi\", or the word empty")
        return ("content:\"" + m[1].replace(regex("[<>]", "g"), "")) + "\""
    P = {"color": _cbyw4e_8, "background": _cbyw4e_9, "bg": _cbyw4e_10, "size": _cbyw4e_11, "bold": _cbyw4e_12, "weight": _cbyw4e_13, "italic": _cbyw4e_14, "underline": _cbyw4e_15, "strike": _cbyw4e_16, "center": _cbyw4e_17, "left": _cbyw4e_18, "right": _cbyw4e_19, "align": _cbyw4e_20, "font": _cbyw4e_21, "letter_space": _cbyw4e_22, "line_space": _cbyw4e_23, "space": _cbyw4e_24, "margin": _cbyw4e_25, "gap": _cbyw4e_26, "round": _cbyw4e_27, "border": _cbyw4e_28, "shadow": _cbyw4e_30, "text_shadow": _cbyw4e_31, "width": _cbyw4e_32, "height": _cbyw4e_33, "max_width": _cbyw4e_34, "min_width": _cbyw4e_35, "min_height": _cbyw4e_36, "max_height": _cbyw4e_37, "opacity": _cbyw4e_38, "hide": _cbyw4e_39, "display": _cbyw4e_40, "vertical": _cbyw4e_41, "nowrap": _cbyw4e_42, "spread": _cbyw4e_43, "middle": _cbyw4e_44, "wrap": _cbyw4e_45, "no_wrap": _cbyw4e_46, "cursor": _cbyw4e_47, "smooth": _cbyw4e_48, "transition": _cbyw4e_49, "animation": _cbyw4e_52, "grow": _cbyw4e_54, "turn": _cbyw4e_55, "lift": _cbyw4e_56, "blur": _cbyw4e_57, "position": _cbyw4e_58, "top": offset("top"), "bottom": offset("bottom"), "inset": _cbyw4e_59, "z": _cbyw4e_60, "overflow": _cbyw4e_61, "pointer": _cbyw4e_62, "content": _cbyw4e_63}
    def _cbyw4e_64(d):
        def _cbyw4e_65(v):
            return (("padding-" + d) + ":") + len(v, SPACE)
        P["space_" + d] = _cbyw4e_65
        def _cbyw4e_66(v):
            return (("margin-" + d) + ":") + len(v, SPACE)
        P["margin_" + d] = _cbyw4e_66
    ["top", "bottom", "left", "right"].forEach(_cbyw4e_64)
    # left and right are both a bare word (text-align) and an offset with a value
    def _cbyw4e_67(v):
        return "text-align:left" if (v == True) else ("left:" + len(v, {}))
    P.left = _cbyw4e_67
    def _cbyw4e_68(v):
        return "text-align:right" if (v == True) else ("right:" + len(v, {}))
    P.right = _cbyw4e_68
    def _cbyw4e_69():
        return "top:0;left:0;right:0;bottom:0"
    P.fill = _cbyw4e_69
    NAMES = Object.keys(P)
    MEDIA = {"phone": "(max-width: 640px)", "tablet": "(max-width: 980px)", "wide": "(min-width: 1100px)", "dark": "(prefers-color-scheme: dark)", "light": "(prefers-color-scheme: light)"}
    PSEUDO = {"hover": ":hover", "focus": ":focus", "active": ":active", "disabled": ":disabled"}
    PSEUDOEL = {"before": "::before", "after": "::after"}
    def near(w):
        best = None
        bd = 99
        def _cbyw4e_70(n):
            d = lev(w, n.replace(regex("_", "g"), " "))
            if d < bd:
                bd = d
                best = n
        NAMES.forEach(_cbyw4e_70)
        return best.replace(regex("_", "g"), " ") if (bd <= 2) else None
    def lev(a, b):
        m = []
        cfor var i = 0; i <= a.length; i += 1:
            m[i] = [i]
        cfor var j = 0; j <= b.length; j += 1:
            m[0][j] = j
        cfor i = 1; i <= a.length; i += 1:
            cfor j = 1; j <= b.length; j += 1:
                m[i][j] = Math.min(m[i - 1][j] + 1, m[i][j - 1] + 1, m[i - 1][j - 1] + (0 if (a[i - 1] == b[j - 1]) else 1))
        return m[a.length][b.length]
    # "card heading" "button.big" ".note" "page" "nav" -> scoped selectors (without the .nw-site front)
    def selector(text, line, problems):
        out = []
        def _cbyw4e_71(part):
            toks = part.trim().split(regex("\\s+", "")).filter(Boolean)
            css = []
            ok = True
            if not toks.length:
                return
            def _cbyw4e_72(t):
                m = regex("^([a-z]*)((?:\\.[a-z0-9_-]+)*)$", "i").exec(t)
                if not m:
                    problems.push(((("Line " + line) + ": \"") + t) + "\" is not something I can style")
                    ok = False
                    return
                base = m[1].toLowerCase()
                cls = m[2]
                var s
                if base == "page":
                    s = ".nw-site"
                elif base == "header":
                    s = ".nw-head"
                elif base == "footer":
                    s = ".nw-foot"
                elif base == "content":
                    s = ".nw-page"
                elif base == "nav":
                    s = ".nw-head nav a"
                elif base == "":
                    s = ""
                elif COMPS.indexOf(base) >= 0:
                    s = ".c-" + base
                else:
                    problems.push(((((("Line " + line) + ": I do not know \"") + base) + "\". I can style page, header, nav, footer, content and ") + COMPS.join(", ")) + ", and your own .classes")
                    ok = False
                    return
                if cls:
                    def _cbyw4e_73(x, n):
                        return ".u-" + n.toLowerCase()
                    s += cls.replace(regex("\\.([a-z0-9_-]+)", "gi"), _cbyw4e_73)
                css.push(s)
            toks.forEach(_cbyw4e_72)
            if ok and css.length:
                out.push(css.join(" "))
        String(text).split(",").forEach(_cbyw4e_71)
        return out
    def _cbyw4e_74(s):
        return ".nw-site.nw-site" if (s == ".nw-site") else (s if regex("^\\.nw-site(\\.|$)", "").test(s) else (".nw-site " + s))
    front = _cbyw4e_74
    def Compiler(text):
        self = this
        self.problems = []
        self.vars = {}
        self.mixins = {}
        self.kf = ""
        def _cbyw4e_75(line, msg):
            self.problems.push((("Line " + line) + ": ") + msg)
        self.add = _cbyw4e_75
        def _cbyw4e_76(v, line):
            def _cbyw4e_77(m, n):
                if self.vars[n] != undefined:
                    return self.vars[n]
                self.add(line, ((("There is no variable called $" + n) + ". Make one with \"$") + n) + ": value\" at the top")
                return m
            return String(v).replace(regex("\\$([A-Za-z_][\\w-]*)", "g"), _cbyw4e_77)
        self.sub = _cbyw4e_76
        # "use name(a, b)" lines become the mixin's own lines, with the parts filled in
        def _cbyw4e_78(kids, depth):
            out = []
            depth = depth or 0
            def _cbyw4e_79(c):
                um = c.key and regex("^use\\s+([\\w-]+)\\s*(?:\\((.*)\\))?\\s*$", "").exec(c.key if c.flag else (c.text or ""))
                if ((not um) and c.text) and regex("^use\\s", "").test(c.text):
                    um = regex("^use\\s+([\\w-]+)\\s*(?:\\((.*)\\))?\\s*$", "").exec(c.text)
                if not um:
                    out.push(c)
                    return
                mx = self.mixins[um[1]]
                if not mx:
                    self.add(c.line, ((("There is no mixin called \"" + um[1]) + "\". Make one with \"mixin ") + um[1]) + "(...):\"")
                    return
                if depth > 6:
                    self.add(c.line, "Mixins use each other too deeply")
                    return
                args = splitTop(um[2], ",") if um[2] else []
                body = mx.body
                def _cbyw4e_80(p, i):
                    body = body.replace(new RegExp(("\\$" + p.replace(regex("[^\\w]", "g"), "")) + "(?![\\w-])", "g"), args[i] if (args[i] != undefined) else "")
                mx.params.forEach(_cbyw4e_80)
                var made
                try:
                    made = root.NWML.tree(body)
                except Exception as e:
                    self.add(c.line, (("The mixin \"" + um[1]) + "\" has a mistake: ") + e.message)
                    return
                def _cbyw4e_81(m):
                    shiftLines(m, c.line)
                made.forEach(_cbyw4e_81)
                def _cbyw4e_82(m):
                    out.push(m)
                self.expand(made, depth + 1).forEach(_cbyw4e_82)
            kids.forEach(_cbyw4e_79)
            return out
        self.expand = _cbyw4e_78
        def shiftLines(n, line):
            n.line = line
            def _cbyw4e_83(k):
                shiftLines(k, line)
            n.children.forEach(_cbyw4e_83)
        def _cbyw4e_84(kids):
            out = []
            def _cbyw4e_85(c):
                if c.directive or c.dash:
                    return
                rawKey = c.key or c.text
                if ((not c.flag) and (c.valText == None)) and (not c.block):
                    return
                # a nested block, read elsewhere
                key = root.NWML.norm(rawKey)
                v = True if c.flag else (root.NWML.blockText(c, True) if c.block else String("" if (c.valText == None) else c.valText).trim())
                if ((key == "when") or PSEUDO[key]) or PSEUDOEL[key]:
                    return
                fn = P[key]
                if not fn:
                    var n = near(key.replace(regex("_", "g"), " "))
                    self.add(c.line, (("I do not know the style \"" + rawKey) + "\"") + (((". Did you mean \"" + n) + "\"?") if n else ((". Styles I know: " + NAMES.slice(0, 14).join(", ").replace(regex("_", "g"), " ")) + ", and more")))
                    return
                if v == "":
                    self.add(c.line, ((("\"" + rawKey) + "\" needs a value, like \"") + rawKey) + ": big\"")
                    return
                try:
                    out.push(fn(True if (v == True) else self.sub(v, c.line)))
                except Exception as e:
                    self.add(c.line, e.message)
            kids.forEach(_cbyw4e_85)
            return out
        self.decls = _cbyw4e_84
        def _cbyw4e_86(node, sels, depth):
            depth = depth or 0
            if depth > 8:
                self.add(node.line, "Blocks are nested too deeply")
                return ""
            kids = self.expand(node.children)
            css = ""
            d = self.decls(kids)
            pseudoEl = ((depth > 0) and sels[0]) and regex("::(before|after)$", "").test(sels[0])
            def _cbyw4e_87(k):
                return k.key == "content"
            if pseudoEl and (not kids.some(_cbyw4e_87)):
                d.unshift("content:\"\"")
            if d.length:
                css += ((sels.join(",") + "{") + d.join(";")) + "}\n"
            def _cbyw4e_88(c):
                if (((c.dash or c.directive) or c.flag) or (c.valText != None)) or c.block:
                    return
                var text = c.text.replace(regex(":$", ""), "").trim()
                key = root.NWML.norm(text)
                if PSEUDO[key]:
                    def _cbyw4e_89(s):
                        return s + PSEUDO[key]
                    css += self.emit(c, sels.map(_cbyw4e_89), depth + 1)
                    return
                if PSEUDOEL[key]:
                    def _cbyw4e_90(s):
                        return s + PSEUDOEL[key]
                    css += self.emit(c, sels.map(_cbyw4e_90), depth + 1)
                    return
                wm = regex("^when\\s+([a-z]+)$", "i").exec(text)
                if wm:
                    var q = MEDIA[wm[1].toLowerCase()]
                    if not q:
                        self.add(c.line, ("I do not know \"when " + wm[1]) + "\". Try phone, tablet, wide, dark or light")
                        return
                    css += ((("@media " + q) + "{\n") + self.emit(c, sels, depth + 1)) + "}\n"
                    return
                if text.charAt(0) == "&":
                    # &.big : the same element with one more class
                    var rest = text.slice(1)
                    if not regex("^(\\.[a-z0-9_-]+)+$", "i").test(rest):
                        self.add(c.line, "\"&\" can be followed by a class, like &.big")
                        return
                    def _cbyw4e_91(s):
                        def _cbyw4e_92(x, n):
                            return ".u-" + n.toLowerCase()
                        return s + rest.replace(regex("\\.([a-z0-9_-]+)", "gi"), _cbyw4e_92)
                    css += self.emit(c, sels.map(_cbyw4e_91), depth + 1)
                    return
                inner = selector(text, c.line, self.problems)
                if not inner.length:
                    return
                # a block inside a block means "inside it"
                all = []
                def _cbyw4e_93(s):
                    def _cbyw4e_94(i):
                        all.push((s + " ") + i.replace(regex("^\\.nw-site ", ""), ""))
                    inner.forEach(_cbyw4e_94)
                sels.forEach(_cbyw4e_93)
                css += self.emit(c, all, depth + 1)
            kids.forEach(_cbyw4e_88)
            return css
        self.emit = _cbyw4e_86
        def _cbyw4e_95():
            var nodes
            try:
                nodes = root.NWML.tree(text)
            except Exception as e:
                return {"css": "", "problems": [(("Line " + e.line) + ": ") + e.message]}
            # first the variables, mixins and keyframes
            def _cbyw4e_96(n):
                vm = regex("^\\$([A-Za-z_][\\w-]*)\\s*:\\s*(.*)$", "").exec(n.text)
                if vm:
                    if not vm[2]:
                        self.add(n.line, ("\"$" + vm[1]) + "\" needs a value")
                    else:
                        self.vars[vm[1]] = vm[2].replace(regex("\\s+#(\\s.*)?$", ""), "").trim()
                    n.done = True
                    return
                mm = regex("^mixin\\s+([\\w-]+)\\s*(?:\\(([^)]*)\\))?\\s*:?$", "").exec(n.text)
                if mm:
                    def _cbyw4e_97(p):
                        return p.trim().replace(regex("^\\$", ""), "")
                    self.mixins[mm[1]] = {"params": mm[2].split(",").map(_cbyw4e_97).filter(Boolean) if mm[2] else [], "body": root.NWML.blockText({"rawLines": n.rawLines}, False)}
                    n.done = True
            nodes.forEach(_cbyw4e_96)
            css = ""
            def _cbyw4e_98(n):
                if n.done:
                    return
                if n.dash or n.directive:
                    self.add(n.line, "a style file is made of blocks like \"button:\" with styles indented under them")
                    return
                km = regex("^keyframes\\s+([a-z][a-z0-9-]{0,30})\\s*:?$", "i").exec(n.text)
                if km:
                    var frames = ""
                    def _cbyw4e_99(f):
                        step = f.text.replace(regex(":$", ""), "").trim().toLowerCase()
                        if not regex("^(from|to|[0-9]{1,3}%)$", "").test(step):
                            self.add(f.line, "inside keyframes write from:, to: or a percent like 50%:")
                            return
                        d = self.decls(self.expand(f.children))
                        if d.length:
                            frames += ((step + "{") + d.join(";")) + "}"
                    n.children.forEach(_cbyw4e_99)
                    if frames:
                        css += ((("@keyframes nwk-" + km[1].toLowerCase()) + "{") + frames) + "}\n"
                    return
                wm = regex("^when\\s+([a-z]+)\\s*:$", "i").exec(n.text)
                if wm:
                    var q = MEDIA[wm[1].toLowerCase()]
                    if not q:
                        self.add(n.line, ("I do not know \"when " + wm[1]) + "\". Try phone, tablet, wide, dark or light")
                        return
                    var inner = ""
                    def _cbyw4e_100(c):
                        if ((c.valText != None) or c.flag) or c.dash:
                            self.add(c.line, ("inside \"when " + wm[1]) + "\" write blocks like \"heading:\" with styles under them")
                            return
                        sels = selector(c.text.replace(regex(":$", ""), ""), c.line, self.problems)
                        if sels.length:
                            inner += self.emit(c, sels.map(front))
                    n.children.forEach(_cbyw4e_100)
                    if inner:
                        css += ((("@media " + q) + "{\n") + inner) + "}\n"
                    return
                if (n.valText != None) or n.flag:
                    self.add(n.line, ("\"" + n.text) + "\" is outside a block. Write something like \"button:\" and put the style under it")
                    return
                sels2 = selector(n.text.replace(regex(":$", ""), ""), n.line, self.problems)
                if sels2.length:
                    css += self.emit(n, sels2.map(front))
            nodes.forEach(_cbyw4e_98)
            return {"css": css, "problems": self.problems}
        self.run = _cbyw4e_95
    def compile(text):
        return new Compiler(text).run()
    # checked styles for one element: NWSS.inline({color: "red", size: "big"}) -> "color:red;font-size:22px"
    def inline(obj):
        out = []
        problems = []
        def _cbyw4e_101(k):
            key = root.NWML.norm(k)
            fn = P[key]
            if not fn:
                problems.push(("I do not know the style \"" + k) + "\"")
                return
            try:
                out.push(fn(True if (obj[k] == True) else String(obj[k])))
            except Exception as e:
                problems.push(e.message)
        Object.keys(obj or {}).forEach(_cbyw4e_101)
        return {"css": out.join(";"), "problems": problems}
    def _cbyw4e_102(n):
        return n.replace(regex("_", "g"), " ")
    root.NWSS = {"compile": compile, "inline": inline, "properties": NAMES.map(_cbyw4e_102)}
_cbyw4e_1(window if ((typeof(window)) != "undefined") else globalThis)
