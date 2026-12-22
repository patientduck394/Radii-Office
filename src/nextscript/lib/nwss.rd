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
def fn_root_yw4e(root):
    use strict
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
    COLOR = regex(r"^(#[0-9a-f]{3,8}|(?:rgba?|hsla?|oklab|oklch)\([-+0-9eE., %\/deg]+\)|[a-z]{3,22})$", "i")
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
            if c == sep and d == 0:
                out.push(cur)
                cur = ""
            else:
                cur += c
        out.push(cur)
        def map_x(x):
            return x.trim()
        return out.map(map_x).filter(Boolean)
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
            if regex(r"\s", "").test(c) and d == 0:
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
        if v == "clear" or v == "transparent":
            return "transparent"
        fm = regex(r"^(lighten|darken|fade|mix)\((.+)\)$", "").exec(v)
        if fm:
            var a = splitTop(fm[2], ",")
            var base = color(a[0])
            var n = parseFloat(a[1])
            if fm[1] == "mix":
                if a.length < 2:
                    raise new Error("mix(color1, color2, percent) needs two colors")
                return "color-mix(in srgb, " + base + " " + (Math.max(0, Math.min(100, parseFloat(a[2]))) if isFinite(parseFloat(a[2])) else 50) + "%, " + color(a[1]) + ")"
            if not (n >= 0 and n <= 100):
                raise new Error(fm[1] + "(color, amount) takes an amount from 0 to 100")
            if fm[1] == "lighten":
                return "color-mix(in srgb, " + base + ", white " + n + "%)"
            if fm[1] == "darken":
                return "color-mix(in srgb, " + base + ", black " + n + "%)"
            return "color-mix(in srgb, " + base + " " + (100 - n) + "%, transparent)"
        if COLOR.test(v):
            return v
        raise new Error("\"" + v + "\" is not a color. Try a name like orange, a code like #ff9b3d, accent, or lighten(accent, 20)")
    def len(v, table):
        v = String(v).trim().toLowerCase()
        if table and table[v] != undefined:
            return table[v]
        if regex(r"^-?[0-9.]+$", "").test(v):
            return v + "px"
        if regex(r"^-?[0-9.]+(px|%|em|rem|vh|vw)$", "").test(v):
            return v
        raise new Error("\"" + v + "\" is not a size. Use a number like 12, or a word like " + Object.keys(table or SPACE).slice(0, 5).join(", "))
    def lens(v, table):
        def map_x_2(x):
            return len(x, table)
        return tokens(String(v)).slice(0, 4).map(map_x_2).join(" ")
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
        if regex(r"^[0-9.]+(s|ms)$", "").test(v):
            return v
        if regex(r"^[0-9.]+$", "").test(v):
            return v + "s"
        raise new Error("\"" + v + "\" is not a time. Try .3s or 200ms")
    # gradient [direction or 160deg] stop to stop ...   (a stop is a color and an optional percent)
    def gradient(v):
        parts = String(v).trim().split(regex(r"\s+to\s+", "i"))
        first = tokens(parts[0])
        dir = "135deg"
        if first.length > 1 and (DIRS[first[0].toLowerCase()] or regex(r"^-?[0-9.]+deg$", "").test(first[0])):
            dir = DIRS[first[0].toLowerCase()] or first[0]
            parts[0] = first.slice(1).join(" ")
        if parts.length < 2:
            raise new Error("A gradient needs two colors, like \"gradient orange to pink\"")
        def map_p(p):
            t = tokens(p)
            pc = " " + t.pop() if regex(r"^-?[0-9.]+%$", "").test(t[t.length - 1] or "") else ""
            return color(t.join(" ")) + pc
        return "linear-gradient(" + dir + ", " + parts.slice(0, 6).map(map_p).join(", ") + ")"
    def bg(v):
        return "background:" + gradient(v.replace(regex(r"^gradient\s+", "i"), "")) if regex(r"^gradient\s+", "i").test(v) else "background:" + color(v)
    # shadow lists: "0 3 6 rgba(0,0,0,.06), inset 0 1 1 white"
    def shadowList(v):
        def map_one(one):
            t = tokens(one)
            inset = False
            nums = []
            col = None
            def each_x(x):
                if x.toLowerCase() == "inset":
                    inset = True
                elif regex(r"^-?[0-9.]+(px)?$", "").test(x):
                    nums.push(parseFloat(x) + "px")
                else:
                    col = color(x)
            t.forEach(each_x)
            if nums.length < 2 or nums.length > 4:
                raise new Error("A shadow looks like \"0 4 12 black\": across, down, then optional blur and spread")
            return ("inset " if inset else "") + nums.join(" ") + " " + (col or "rgba(0,0,0,.25)")
        return splitTop(String(v), ",").slice(0, 6).map(map_one).join(", ")
    def offset(side):
        def fn_v(v):
            return side + ":" + len(v, {})
        return fn_v
    # each style: a function from the value (true for a bare word) to a CSS declaration (or several, joined by ;)
    def fn_v_2(v):
        return "color:" + color(v)
    def fn_v_3(v):
        return bg(String(v))
    def fn_v_4(v):
        return bg(String(v))
    def fn_v_5(v):
        return "font-size:" + len(v, SIZE)
    def fn_v_6(v):
        return "font-weight:" + (700 if v == True or regex(r"^(yes|on|true)$", "i").test(v) else 400)
    def fn_v_7(v):
        if regex(r"^(bold|normal|[1-9]00)$", "").test(String(v)):
            return "font-weight:" + (700 if v == "bold" else v)
        raise new Error("weight is bold, normal or a number like 600")
    def fn_v_8(v):
        return "font-style:" + ("italic" if v == True or regex(r"^(yes|on|true)$", "i").test(v) else "normal")
    def fn_v_9(v):
        return "text-decoration:" + ("underline" if v == True or regex(r"^(yes|on|true)$", "i").test(v) else "none")
    def fn_2():
        return "text-decoration:line-through"
    def fn_3():
        return "text-align:center"
    def fn_4():
        return "text-align:left"
    def fn_5():
        return "text-align:right"
    def fn_v_10(v):
        v = String(v).toLowerCase()
        if regex(r"^(left|center|right)$", "").test(v):
            return "text-align:" + v
        raise new Error("align is left, center or right")
    def fn_v_11(v):
        v = String(v).toLowerCase()
        if FONTS[v]:
            return "font-family:" + FONTS[v]
        raise new Error("font is one of " + Object.keys(FONTS).join(", "))
    def fn_v_12(v):
        return "letter-spacing:" + len(v, {})
    def fn_v_13(v):
        if not regex(r"^[0-9.]+$", "").test(String(v)):
            raise new Error("line space is a number like 1.6")
        return "line-height:" + v
    def fn_v_14(v):
        return "padding:" + lens(v, SPACE)
    def fn_v_15(v):
        return "margin:" + lens(v, SPACE)
    def fn_v_16(v):
        return "gap:" + len(v, SPACE)
    def fn_v_17(v):
        return "border-radius:" + ("12px" if v == True else lens(v, ROUND))
    def fn_v_18(v):
        if v == True:
            return "border:1px solid var(--line)"
        if regex(r"^(none|off|no)$", "i").test(v):
            return "border:none"
        t = tokens(String(v))
        w = "1px"
        c = "var(--line)"
        st = "solid"
        def each_x_2(x):
            if regex(r"^[0-9.]+(px)?$", "").test(x):
                w = parseFloat(x) + "px"
            elif regex(r"^(solid|dashed|dotted)$", "i").test(x):
                st = x.toLowerCase()
            else:
                c = color(x)
        t.forEach(each_x_2)
        return "border:" + w + " " + st + " " + c
    def fn_v_19(v):
        if v == True:
            v = "soft"
        k = String(v).toLowerCase()
        if SHADOW[k]:
            return "box-shadow:" + SHADOW[k]
        return "box-shadow:" + shadowList(v)
    def fn_v_20(v):
        return "text-shadow:" + shadowList(v).replace(regex(r"inset ", "g"), "")
    def fn_v_21(v):
        return "width:" + dimen(v)
    def fn_v_22(v):
        return "height:" + dimen(v)
    def fn_v_23(v):
        return "max-width:" + dimen(v)
    def fn_v_24(v):
        return "min-width:" + dimen(v)
    def fn_v_25(v):
        return "min-height:" + dimen(v)
    def fn_v_26(v):
        return "max-height:" + dimen(v)
    def fn_v_27(v):
        n = parseFloat(v) / 100 if regex(r"%$", "").test(String(v)) else Number(v)
        if not (n >= 0 and n <= 1):
            raise new Error("opacity is between 0 and 1, like 0.5, or 50%")
        return "opacity:" + n
    def fn_6():
        return "display:none"
    def fn_v_28(v):
        k = String(v).toLowerCase().replace(regex(r"\s+", "g"), " ")
        map = {"inline": "inline", "block": "block", "flex": "flex", "grid": "grid", "none": "none", "inline block": "inline-block", "inline flex": "inline-flex", "inline grid": "inline-grid"}
        if not map[k]:
            raise new Error("display is one of " + Object.keys(map).join(", "))
        return "display:" + map[k]
    def fn_v_29(v):
        v = String(v).toLowerCase()
        if not regex(r"^(top|middle|bottom|baseline)$", "").test(v):
            raise new Error("vertical is top, middle, bottom or baseline")
        return "vertical-align:" + v
    def fn_7():
        return "white-space:nowrap"
    def fn_8():
        return "justify-content:space-between"
    def fn_9():
        return "align-items:center"
    def fn_10():
        return "flex-wrap:wrap"
    def fn_11():
        return "flex-wrap:nowrap"
    def fn_v_30(v):
        v = String(v).toLowerCase()
        if CURSORS.indexOf(v) < 0:
            raise new Error("cursor is one of " + CURSORS.join(", "))
        return "cursor:" + v
    def fn_12():
        return "transition:all .2s ease"
    def fn_v_31(v):
        def map_one_2(one):
            t = tokens(one)
            prop = "all"
            dur = ".2s"
            ease = "ease"
            def each_x_3(x, i):
                k = x.toLowerCase()
                if TPROP[k]:
                    prop = TPROP[k]
                elif EASE[k]:
                    ease = EASE[k]
                elif regex(r"^[0-9.]+(s|ms)?$", "").test(k):
                    dur = time(k)
                else:
                    raise new Error("\"" + x + "\" is not part of a transition. Try: transition: background .3s, move .2s bounce")
            t.forEach(each_x_3)
            return prop + " " + dur + " " + ease
        return "transition:" + splitTop(String(v), ",").slice(0, 5).map(map_one_2).join(", ")
    def fn_v_32(v):
        t = tokens(String(v))
        name = None
        dur = "1s"
        ease = "ease"
        iter = "1"
        dir = ""
        delay = ""
        def each_x_4(x):
            k = x.toLowerCase()
            if regex(r"^[0-9.]+(s|ms)$", "").test(k):
                if dur == "1s" and not name:
                    dur = k
                elif name and dur != "1s":
                    delay = k
                else:
                    dur = k
            elif k == "forever":
                iter = "infinite"
            elif regex(r"^[0-9]+$", "").test(k):
                iter = k
            elif EASE[k]:
                ease = EASE[k]
            elif k == "alternate" or k == "reverse":
                dir = k
            elif regex(r"^[a-z][a-z0-9-]{0,30}$", "").test(k) and not name:
                name = k
            else:
                raise new Error("\"" + x + "\" is not part of an animation. Try: animation: pulse 2s forever")
        t.forEach(each_x_4)
        if not name:
            raise new Error("animation needs the name of a keyframes block, like \"animation: pulse 2s forever\"")
        return "animation:nwk-" + name + " " + dur + " " + ease + (" " + delay if delay else "") + " " + iter + (" " + dir if dir else "")
    def fn_v_33(v):
        n = 1.05 if v == True else Number(v)
        if not (n > 0 and n < 4):
            raise new Error("grow is a number like 1.05")
        return "transform:scale(" + n + ")"
    def fn_v_34(v):
        n = Number(v)
        if not isFinite(n):
            raise new Error("turn is a number of degrees, like 5")
        return "transform:rotate(" + n + "deg)"
    def fn_v_35(v):
        n = 3 if v == True else Number(v)
        if not isFinite(n):
            raise new Error("lift is a number like 4")
        return "transform:translateY(" + -n + "px)"
    def fn_v_36(v):
        n = Number(v)
        if not (n >= 0 and n <= 40):
            raise new Error("blur is a number from 0 to 40")
        return "backdrop-filter:blur(" + n + "px);-webkit-backdrop-filter:blur(" + n + "px)"
    def fn_v_37(v):
        v = String(v).toLowerCase()
        if not regex(r"^(relative|absolute|sticky)$", "").test(v):
            raise new Error("position is relative, absolute or sticky")
        return "position:" + v
    def fn_v_38(v):
        return "inset:" + lens(v, {})
    def fn_v_39(v):
        n = Number(v)
        if not (n >= -10 and n <= 100):
            raise new Error("z is a number from -10 to 100")
        return "z-index:" + n
    def fn_v_40(v):
        v = String(v).toLowerCase()
        if not regex(r"^(hidden|auto|visible|clip)$", "").test(v):
            raise new Error("overflow is hidden, auto, visible or clip")
        return "overflow:" + v
    def fn_v_41(v):
        v = String(v).toLowerCase()
        if not regex(r"^(none|auto)$", "").test(v):
            raise new Error("pointer is none or auto")
        return "pointer-events:" + v
    def fn_v_42(v):
        v = String(v).trim()
        if v == "empty":
            return "content:\"\""
        m = regex(r'^"([^"\\\n]*)"$', "").exec(v) or regex(r"^'([^'\\\n]*)'$", "").exec(v)
        if not m:
            raise new Error("content is text in quotes, like content: \"Hi\", or the word empty")
        return "content:\"" + m[1].replace(regex(r"[<>]", "g"), "") + "\""
    P = {"color": fn_v_2, "background": fn_v_3, "bg": fn_v_4, "size": fn_v_5, "bold": fn_v_6, "weight": fn_v_7, "italic": fn_v_8, "underline": fn_v_9, "strike": fn_2, "center": fn_3, "left": fn_4, "right": fn_5, "align": fn_v_10, "font": fn_v_11, "letter_space": fn_v_12, "line_space": fn_v_13, "space": fn_v_14, "margin": fn_v_15, "gap": fn_v_16, "round": fn_v_17, "border": fn_v_18, "shadow": fn_v_19, "text_shadow": fn_v_20, "width": fn_v_21, "height": fn_v_22, "max_width": fn_v_23, "min_width": fn_v_24, "min_height": fn_v_25, "max_height": fn_v_26, "opacity": fn_v_27, "hide": fn_6, "display": fn_v_28, "vertical": fn_v_29, "nowrap": fn_7, "spread": fn_8, "middle": fn_9, "wrap": fn_10, "no_wrap": fn_11, "cursor": fn_v_30, "smooth": fn_12, "transition": fn_v_31, "animation": fn_v_32, "grow": fn_v_33, "turn": fn_v_34, "lift": fn_v_35, "blur": fn_v_36, "position": fn_v_37, "top": offset("top"), "bottom": offset("bottom"), "inset": fn_v_38, "z": fn_v_39, "overflow": fn_v_40, "pointer": fn_v_41, "content": fn_v_42}
    def each_d(d):
        def fn_v_43(v):
            return "padding-" + d + ":" + len(v, SPACE)
        P["space_" + d] = fn_v_43
        def fn_v_44(v):
            return "margin-" + d + ":" + len(v, SPACE)
        P["margin_" + d] = fn_v_44
    ["top", "bottom", "left", "right"].forEach(each_d)
    # left and right are both a bare word (text-align) and an offset with a value
    def fn_v_45(v):
        return "text-align:left" if v == True else "left:" + len(v, {})
    P.left = fn_v_45
    def fn_v_46(v):
        return "text-align:right" if v == True else "right:" + len(v, {})
    P.right = fn_v_46
    def fn_13():
        return "top:0;left:0;right:0;bottom:0"
    P.fill = fn_13
    NAMES = Object.keys(P)
    MEDIA = {"phone": "(max-width: 640px)", "tablet": "(max-width: 980px)", "wide": "(min-width: 1100px)", "dark": "(prefers-color-scheme: dark)", "light": "(prefers-color-scheme: light)"}
    PSEUDO = {"hover": ":hover", "focus": ":focus", "active": ":active", "disabled": ":disabled"}
    PSEUDOEL = {"before": "::before", "after": "::after"}
    def near(w):
        best = None
        bd = 99
        def each_n(n):
            d = lev(w, n.replace(regex(r"_", "g"), " "))
            if d < bd:
                bd = d
                best = n
        NAMES.forEach(each_n)
        return best.replace(regex(r"_", "g"), " ") if bd <= 2 else None
    def lev(a, b):
        m = []
        cfor var i = 0; i <= a.length; i += 1:
            m[i] = [i]
        cfor var j = 0; j <= b.length; j += 1:
            m[0][j] = j
        cfor i = 1; i <= a.length; i += 1:
            cfor j = 1; j <= b.length; j += 1:
                m[i][j] = Math.min(m[i - 1][j] + 1, m[i][j - 1] + 1, m[i - 1][j - 1] + (0 if a[i - 1] == b[j - 1] else 1))
        return m[a.length][b.length]
    # "card heading" "button.big" ".note" "page" "nav" -> scoped selectors (without the .nw-site front)
    def selector(text, line, problems):
        out = []
        def each_part(part):
            toks = part.trim().split(regex(r"\s+", "")).filter(Boolean)
            css = []
            ok = True
            if not toks.length:
                return
            def each_t(t):
                m = regex(r"^([a-z]*)((?:\.[a-z0-9_-]+)*)$", "i").exec(t)
                if not m:
                    problems.push("Line " + line + ": \"" + t + "\" is not something I can style")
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
                    problems.push("Line " + line + ": I do not know \"" + base + "\". I can style page, header, nav, footer, content and " + COMPS.join(", ") + ", and your own .classes")
                    ok = False
                    return
                if cls:
                    def replace_x(x, n):
                        return ".u-" + n.toLowerCase()
                    s += cls.replace(regex(r"\.([a-z0-9_-]+)", "gi"), replace_x)
                css.push(s)
            toks.forEach(each_t)
            if ok and css.length:
                out.push(css.join(" "))
        String(text).split(",").forEach(each_part)
        return out
    def fn_s(s):
        return ".nw-site.nw-site" if s == ".nw-site" else (s if regex(r"^\.nw-site(\.|$)", "").test(s) else ".nw-site " + s)
    front = fn_s
    def Compiler(text):
        self = this
        self.problems = []
        self.vars = {}
        self.mixins = {}
        self.kf = ""
        def fn_line(line, msg):
            self.problems.push("Line " + line + ": " + msg)
        self.add = fn_line
        def fn_v_47(v, line):
            def replace_m(m, n):
                if self.vars[n] != undefined:
                    return self.vars[n]
                self.add(line, "There is no variable called $" + n + ". Make one with \"$" + n + ": value\" at the top")
                return m
            return String(v).replace(regex(r"\$([A-Za-z_][\w-]*)", "g"), replace_m)
        self.sub = fn_v_47
        # "use name(a, b)" lines become the mixin's own lines, with the parts filled in
        def fn_kids(kids, depth):
            out = []
            depth = depth or 0
            def each_c(c):
                um = c.key and regex(r"^use\s+([\w-]+)\s*(?:\((.*)\))?\s*$", "").exec(c.key if c.flag else c.text or "")
                if not um and c.text and regex(r"^use\s", "").test(c.text):
                    um = regex(r"^use\s+([\w-]+)\s*(?:\((.*)\))?\s*$", "").exec(c.text)
                if not um:
                    out.push(c)
                    return
                mx = self.mixins[um[1]]
                if not mx:
                    self.add(c.line, "There is no mixin called \"" + um[1] + "\". Make one with \"mixin " + um[1] + "(...):\"")
                    return
                if depth > 6:
                    self.add(c.line, "Mixins use each other too deeply")
                    return
                args = splitTop(um[2], ",") if um[2] else []
                body = mx.body
                def each_p(p, i):
                    body = body.replace(new RegExp("\\$" + p.replace(regex(r"[^\w]", "g"), "") + "(?![\\w-])", "g"), args[i] if args[i] != undefined else "")
                mx.params.forEach(each_p)
                var made
                try:
                    made = root.NWML.tree(body)
                except Exception as e:
                    self.add(c.line, "The mixin \"" + um[1] + "\" has a mistake: " + e.message)
                    return
                def each_m(m):
                    shiftLines(m, c.line)
                made.forEach(each_m)
                def each_m_2(m):
                    out.push(m)
                self.expand(made, depth + 1).forEach(each_m_2)
            kids.forEach(each_c)
            return out
        self.expand = fn_kids
        def shiftLines(n, line):
            n.line = line
            def each_k(k):
                shiftLines(k, line)
            n.children.forEach(each_k)
        def fn_kids_2(kids):
            out = []
            def each_c_2(c):
                if c.directive or c.dash:
                    return
                rawKey = c.key or c.text
                if not c.flag and c.valText == None and not c.block:
                    return
                # a nested block, read elsewhere
                key = root.NWML.norm(rawKey)
                v = True if c.flag else (root.NWML.blockText(c, True) if c.block else String("" if c.valText == None else c.valText).trim())
                if key == "when" or PSEUDO[key] or PSEUDOEL[key]:
                    return
                fn = P[key]
                if not fn:
                    var n = near(key.replace(regex(r"_", "g"), " "))
                    self.add(c.line, "I do not know the style \"" + rawKey + "\"" + (". Did you mean \"" + n + "\"?" if n else ". Styles I know: " + NAMES.slice(0, 14).join(", ").replace(regex(r"_", "g"), " ") + ", and more"))
                    return
                if v == "":
                    self.add(c.line, "\"" + rawKey + "\" needs a value, like \"" + rawKey + ": big\"")
                    return
                try:
                    out.push(fn(True if v == True else self.sub(v, c.line)))
                except Exception as e:
                    self.add(c.line, e.message)
            kids.forEach(each_c_2)
            return out
        self.decls = fn_kids_2
        def fn_node(node, sels, depth):
            depth = depth or 0
            if depth > 8:
                self.add(node.line, "Blocks are nested too deeply")
                return ""
            kids = self.expand(node.children)
            css = ""
            d = self.decls(kids)
            pseudoEl = depth > 0 and sels[0] and regex(r"::(before|after)$", "").test(sels[0])
            def any_k(k):
                return k.key == "content"
            if pseudoEl and not kids.some(any_k):
                d.unshift("content:\"\"")
            if d.length:
                css += sels.join(",") + "{" + d.join(";") + "}\n"
            def each_c_3(c):
                if c.dash or c.directive or c.flag or c.valText != None or c.block:
                    return
                var text = c.text.replace(regex(r":$", ""), "").trim()
                key = root.NWML.norm(text)
                if PSEUDO[key]:
                    def map_s(s):
                        return s + PSEUDO[key]
                    css += self.emit(c, sels.map(map_s), depth + 1)
                    return
                if PSEUDOEL[key]:
                    def map_s_2(s):
                        return s + PSEUDOEL[key]
                    css += self.emit(c, sels.map(map_s_2), depth + 1)
                    return
                wm = regex(r"^when\s+([a-z]+)$", "i").exec(text)
                if wm:
                    var q = MEDIA[wm[1].toLowerCase()]
                    if not q:
                        self.add(c.line, "I do not know \"when " + wm[1] + "\". Try phone, tablet, wide, dark or light")
                        return
                    css += "@media " + q + "{\n" + self.emit(c, sels, depth + 1) + "}\n"
                    return
                if text.charAt(0) == "&":
                    # &.big : the same element with one more class
                    var rest = text.slice(1)
                    if not regex(r"^(\.[a-z0-9_-]+)+$", "i").test(rest):
                        self.add(c.line, "\"&\" can be followed by a class, like &.big")
                        return
                    def map_s_3(s):
                        def replace_x_2(x, n):
                            return ".u-" + n.toLowerCase()
                        return s + rest.replace(regex(r"\.([a-z0-9_-]+)", "gi"), replace_x_2)
                    css += self.emit(c, sels.map(map_s_3), depth + 1)
                    return
                inner = selector(text, c.line, self.problems)
                if not inner.length:
                    return
                # a block inside a block means "inside it"
                all = []
                def each_s(s):
                    def each_i(i):
                        all.push(s + " " + i.replace(regex(r"^\.nw-site ", ""), ""))
                    inner.forEach(each_i)
                sels.forEach(each_s)
                css += self.emit(c, all, depth + 1)
            kids.forEach(each_c_3)
            return css
        self.emit = fn_node
        def fn_14():
            var nodes
            try:
                nodes = root.NWML.tree(text)
            except Exception as e:
                return {"css": "", "problems": ["Line " + e.line + ": " + e.message]}
            # first the variables, mixins and keyframes
            def each_n_2(n):
                vm = regex(r"^\$([A-Za-z_][\w-]*)\s*:\s*(.*)$", "").exec(n.text)
                if vm:
                    if not vm[2]:
                        self.add(n.line, "\"$" + vm[1] + "\" needs a value")
                    else:
                        self.vars[vm[1]] = vm[2].replace(regex(r"\s+#(\s.*)?$", ""), "").trim()
                    n.done = True
                    return
                mm = regex(r"^mixin\s+([\w-]+)\s*(?:\(([^)]*)\))?\s*:?$", "").exec(n.text)
                if mm:
                    def map_p_2(p):
                        return p.trim().replace(regex(r"^\$", ""), "")
                    self.mixins[mm[1]] = {"params": mm[2].split(",").map(map_p_2).filter(Boolean) if mm[2] else [], "body": root.NWML.blockText({"rawLines": n.rawLines}, False)}
                    n.done = True
            nodes.forEach(each_n_2)
            css = ""
            def each_n_3(n):
                if n.done:
                    return
                if n.dash or n.directive:
                    self.add(n.line, "a style file is made of blocks like \"button:\" with styles indented under them")
                    return
                km = regex(r"^keyframes\s+([a-z][a-z0-9-]{0,30})\s*:?$", "i").exec(n.text)
                if km:
                    var frames = ""
                    def each_f(f):
                        step = f.text.replace(regex(r":$", ""), "").trim().toLowerCase()
                        if not regex(r"^(from|to|[0-9]{1,3}%)$", "").test(step):
                            self.add(f.line, "inside keyframes write from:, to: or a percent like 50%:")
                            return
                        d = self.decls(self.expand(f.children))
                        if d.length:
                            frames += step + "{" + d.join(";") + "}"
                    n.children.forEach(each_f)
                    if frames:
                        css += "@keyframes nwk-" + km[1].toLowerCase() + "{" + frames + "}\n"
                    return
                wm = regex(r"^when\s+([a-z]+)\s*:$", "i").exec(n.text)
                if wm:
                    var q = MEDIA[wm[1].toLowerCase()]
                    if not q:
                        self.add(n.line, "I do not know \"when " + wm[1] + "\". Try phone, tablet, wide, dark or light")
                        return
                    var inner = ""
                    def each_c_4(c):
                        if c.valText != None or c.flag or c.dash:
                            self.add(c.line, "inside \"when " + wm[1] + "\" write blocks like \"heading:\" with styles under them")
                            return
                        sels = selector(c.text.replace(regex(r":$", ""), ""), c.line, self.problems)
                        if sels.length:
                            inner += self.emit(c, sels.map(front))
                    n.children.forEach(each_c_4)
                    if inner:
                        css += "@media " + q + "{\n" + inner + "}\n"
                    return
                if n.valText != None or n.flag:
                    self.add(n.line, "\"" + n.text + "\" is outside a block. Write something like \"button:\" and put the style under it")
                    return
                sels2 = selector(n.text.replace(regex(r":$", ""), ""), n.line, self.problems)
                if sels2.length:
                    css += self.emit(n, sels2.map(front))
            nodes.forEach(each_n_3)
            return {"css": css, "problems": self.problems}
        self.run = fn_14
    def compile(text):
        return new Compiler(text).run()
    # checked styles for one element: NWSS.inline({color: "red", size: "big"}) -> "color:red;font-size:22px"
    def inline(obj):
        out = []
        problems = []
        def each_k_2(k):
            key = root.NWML.norm(k)
            fn = P[key]
            if not fn:
                problems.push("I do not know the style \"" + k + "\"")
                return
            try:
                out.push(fn(True if obj[k] == True else String(obj[k])))
            except Exception as e:
                problems.push(e.message)
        Object.keys(obj or {}).forEach(each_k_2)
        return {"css": out.join(";"), "problems": problems}
    def map_n(n):
        return n.replace(regex(r"_", "g"), " ")
    root.NWSS = {"compile": compile, "inline": inline, "properties": NAMES.map(map_n)}
fn_root_yw4e(window if typeof(window) != "undefined" else globalThis)
