# radix: js
# Tidepool extensions, part two: Scope, Strings, Math+, Colors, Sets, Queues, Dates, Matrices, Random, Easing, Storage and Types.
# Like the first set, values are plain text: arrays/sets/matrices are JSON text, colors are #rrggbb, dates are 2026-12-16T09:30:00.
def _cb4o7f_1(global_):
    js("'use strict'")
    BL = global_.TidepoolBlocks
    R = global_.TidepoolRuntime
    U = R.util
    num = U.num
    str = U.str
    bool = U.bool
    B = BL.B
    H = BL.H
    js(r"""const { add, J, arr, obj, lit, out, at, same, getV, setV, vp, vs, tp, rn } = H;""")
    declare add, J, arr, obj, lit, out, at, same, getV, setV, vp, vs, tp, rn
    pairs = lambda a: a.map(lambda x: x if Array.isArray(x) else [x, x])
    @arrow
    def _cb4o7f_2(k, a):
        BL.MENUS[k] = lambda: pairs(a)
    menu = _cb4o7f_2
    clampN = lambda v, lo, hi: Math.max(lo, Math.min(hi, v))
    A = lambda v: JSON.stringify(v)
    # ================= Scope: block-scoped variables =================
    js(r"""const sc = (th) => th._scopes || (th._scopes = [new Map()]);""")
    declare sc
    @arrow
    def _cb4o7f_3(th, n):
        s = sc(th)
        cfor let i = s.length - 1; i >= 0; i -= 1:
            if s[i].has(n):
                return s[i]
        return None
    sfind = _cb4o7f_3
    g0 = R.prototype._gen
    def _cb4o7f_4(th, block):
        th._scopes = None
        return g0.call(this, th, block)
    R.prototype._gen = _cb4o7f_4
    # a script starts again with a clean slate
    @generator
    def _cb4o7f_5(th, a, b):
        s = sc(th)
        s.push(new Map())
        try:
            yield from this.chain(b.subs and b.subs.sub, th)
        finally:
            s.pop()
    B("scope_block", "scope", "c", "scope", _cb4o7f_5)
    def _cb4o7f_6(th, a):
        sc(th)[sc(th).length - 1].set(str(a("name")), a("v"))
    B("scope_let", "scope", "stack", "let {name|s|x} be {v|s|0} in this scope", _cb4o7f_6)
    def _cb4o7f_7(th, a):
        n = str(a("name"))
        m = sfind(th, n) or sc(th)[sc(th).length - 1]
        m.set(n, a("v"))
    B("scope_set", "scope", "stack", "set {name|s|x} to {v|s|0}", _cb4o7f_7)
    def _cb4o7f_8(th, a):
        n = str(a("name"))
        m = sfind(th, n) or sc(th)[sc(th).length - 1]
        m.set(n, num(m.get(n)) + num(a("n")))
    B("scope_change", "scope", "stack", "change {name|s|x} by {n|n|1}", _cb4o7f_8)
    def _cb4o7f_9(th, a):
        m = sfind(th, str(a("name")))
        if m:
            m.delete(str(a("name")))
    B("scope_forget", "scope", "stack", "forget {name|s|x}", _cb4o7f_9)
    def _cb4o7f_10(th, a):
        n = str(a("name"))
        m = sfind(th, n)
        return out(m.get(n)) if m else ""
    B("scope_get", "scope", "rep", "get {name|s|x}", _cb4o7f_10)
    def _cb4o7f_11(th, a):
        n = str(a("name"))
        m = sfind(th, n)
        return out(m.get(n)) if m else a("d")
    B("scope_get_or", "scope", "rep", "get {name|s|x} or {d|s|0} if missing", _cb4o7f_11)
    def _cb4o7f_12(th, a):
        return not (not sfind(th, str(a("name"))))
    B("scope_has", "scope", "bool", "{name|s|x} is defined?", _cb4o7f_12)
    def _cb4o7f_13(th):
        return sc(th).length - 1
    B("scope_depth", "scope", "rep", "scope depth", _cb4o7f_13)
    def _cb4o7f_14(th):
        return A([*sc(th)[sc(th).length - 1].keys()])
    B("scope_names", "scope", "rep", "names in this scope", _cb4o7f_14)
    def _cb4o7f_15(th):
        return A([*new Set(sc(th).flatMap(lambda m: [*m.keys()]))])
    B("scope_all", "scope", "rep", "all names you can see", _cb4o7f_15)
    SCOPE = ["scope_block", "--", "scope_let", "scope_set", "scope_change", "scope_forget", "--", "scope_get", "scope_get_or", "scope_has", "--", "scope_depth", "scope_names", "scope_all"]
    # ================= Strings =================
    menu("strcase", [["upper", "UPPERCASE"], ["lower", "lowercase"], ["title", "Title Case"], ["sentence", "Sentence case"], ["snake", "snake_case"], ["kebab", "kebab-case"], ["camel", "camelCase"]])
    menu("padside", ["left", "right"])
    words = lambda s: s.replace(regex("([a-z0-9])([A-Z])", "g"), "$1 $2").split(regex("[^A-Za-z0-9]+", "")).filter(Boolean)
    @arrow
    def _cb4o7f_16(p, f):
        try:
            return new RegExp(str(p), f or "")
        except Exception as e:
            return None
    rx = _cb4o7f_16
    B("str_len", "strings", "rep", "length of {s|s|hello}", lambda th, a: [*str(a("s"))].length)
    def _cb4o7f_17(th, a):
        s = str(a("s"))
        w = words(s).map(lambda x: x.toLowerCase())
        switch a("how"):
            case "upper":
                return s.toUpperCase()
            case "lower":
                return s.toLowerCase()
            case "title":
                return s.toLowerCase().replace(regex("(^|\\s)\\S", "g"), lambda m: m.toUpperCase())
            case "sentence":
                return s.charAt(0).toUpperCase() + s.slice(1).toLowerCase()
            case "snake":
                return w.join("_")
            case "kebab":
                return w.join("-")
            default:
                return w.map(lambda x, i: (x.charAt(0).toUpperCase() + x.slice(1)) if i else x).join("")
    B("str_case", "strings", "rep", "{s|s|hello world} as {how|m|upper|strcase}", _cb4o7f_17)
    B("str_trim", "strings", "rep", "trim spaces from {s|s|  hi  }", lambda th, a: str(a("s")).trim())
    B("str_repeat", "strings", "rep", "repeat {s|s|ab} {n|n|3} times", lambda th, a: str(a("s")).repeat(clampN(Math.floor(num(a("n"))), 0, 1000)))
    B("str_rev", "strings", "rep", "reverse {s|s|hello}", lambda th, a: [*str(a("s"))].reverse().join(""))
    B("str_starts", "strings", "bool", "{s|s|hello} starts with {p|s|he}?", lambda th, a: str(a("s")).startsWith(str(a("p"))))
    B("str_ends", "strings", "bool", "{s|s|hello} ends with {p|s|lo}?", lambda th, a: str(a("s")).endsWith(str(a("p"))))
    B("str_find", "strings", "rep", "position of {p|s|l} in {s|s|hello}", lambda th, a: str(a("s")).indexOf(str(a("p"))) + 1)
    B("str_sub", "strings", "rep", "letters {from|n|2} to {to|n|4} of {s|s|hello}", lambda th, a: [*str(a("s"))].slice(Math.max(0, num(a("from")) - 1), Math.max(0, num(a("to")))).join(""))
    B("str_replace", "strings", "rep", "in {s|s|banana} replace every {a|s|a} with {b|s|o}", lambda th, a: str(a("s")).split(str(a("a"))).join(str(a("b"))))
    def _cb4o7f_18(th, a):
        s = str(a("s"))
        n = clampN(num(a("n")), 0, 1000)
        c = str(a("c")) or " "
        return s.padEnd(n, c) if (a("side") == "right") else s.padStart(n, c)
    B("str_pad", "strings", "rep", "pad {s|s|7} on the {side|m|left|padside} to {n|n|3} letters with {c|s|0}", _cb4o7f_18)
    @arrow
    def _cb4o7f_19(th, a):
        p = str(a("p"))
        return (str(a("s")).split(p).length - 1) if p else 0
    B("str_count", "strings", "rep", "how many times {p|s|a} is in {s|s|banana}", _cb4o7f_19)
    @arrow
    def _cb4o7f_20(th, a):
        t = str(a("s")).toLowerCase().replace(regex("[^a-z0-9]", "g"), "")
        return (not (not t)) and (t == [*t].reverse().join(""))
    B("str_palin", "strings", "bool", "{s|s|Level} is a palindrome?", _cb4o7f_20)
    B("str_code", "strings", "rep", "code of the first letter of {s|s|A}", lambda th, a: str(a("s")).codePointAt(0) or 0)
    @arrow
    def _cb4o7f_21(th, a):
        try:
            return String.fromCodePoint(clampN(Math.floor(num(a("n"))), 0, 0x10ffff))
        except Exception as e:
            return ""
    B("str_from", "strings", "rep", "letter with code {n|n|65}", _cb4o7f_21)
    B("str_words", "strings", "rep", "number of words in {s|s|one two three}", lambda th, a: str(a("s")).split(regex("\\s+", "")).filter(Boolean).length)
    B("str_slug", "strings", "rep", "make {s|s|Hello World!} safe for a link", lambda th, a: str(a("s")).toLowerCase().normalize("NFKD").replace(regex("[^\\w\\s-]", "g"), "").trim().replace(regex("[\\s_-]+", "g"), "-"))
    B("str_fmt", "strings", "rep", "show {n|n|3.14159} with {d|n|2} decimals", lambda th, a: num(a("n")).toFixed(clampN(Math.floor(num(a("d"))), 0, 20)))
    B("str_commas", "strings", "rep", "show {n|n|1234567} with commas", lambda th, a: num(a("n")).toLocaleString("en-US"))
    B("str_blank", "strings", "bool", "{s|s|} is blank?", lambda th, a: not str(a("s")).trim())
    @arrow
    def _cb4o7f_22(th, a):
        r = rx(a("p"))
        return (not (not r)) and r.test(str(a("s")))
    B("str_match", "strings", "bool", "{s|s|abc123} matches pattern {p|s|[0-9]+}?", _cb4o7f_22)
    @arrow
    def _cb4o7f_23(th, a):
        r = rx(a("p"))
        m = r and r.exec(str(a("s")))
        return m[0] if m else ""
    B("str_extract", "strings", "rep", "first part of {s|s|abc123} matching {p|s|[0-9]+}", _cb4o7f_23)
    @arrow
    def _cb4o7f_24(th, a):
        r = rx(a("p"), "g")
        return str(a("s")).replace(r, str(a("b"))) if r else str(a("s"))
    B("str_rxrep", "strings", "rep", "in {s|s|a1b22} replace pattern {p|s|[0-9]+} with {b|s|#}", _cb4o7f_24)
    @arrow
    def _cb4o7f_25(th, a):
        r = rx(a("p"), "g")
        return A((str(a("s")).match(r) or []).map(lit) if r else [])
    B("str_all", "strings", "rep", "all parts of {s|s|a1b22} matching {p|s|[0-9]+}", _cb4o7f_25)
    STR = ["str_len", "str_case", "str_trim", "str_repeat", "str_rev", "str_pad", "--", "str_starts", "str_ends", "str_find", "str_sub", "str_count", "str_words", "--", "str_replace", "str_blank", "str_palin", "--", "str_code", "str_from", "str_slug", "str_fmt", "str_commas", "--", "str_match", "str_extract", "str_all", "str_rxrep"]
    # ================= Math+ =================
    menu("aggop", ["sum", "average", "median", "smallest", "largest", "product", "spread"])
    menu("mconst", [["pi", "π"], ["tau", "τ (2π)"], ["e", "e"], ["phi", "φ (golden ratio)"], ["sqrt2", "√2"]])
    menu("bitop", ["and", "or", "xor", "shift left", "shift right"])
    nums = lambda v: arr(v).map(num)
    B("mx_clamp", "mathx", "rep", "keep {v|n|15} between {lo|n|0} and {hi|n|10}", lambda th, a: clampN(num(a("v")), Math.min(num(a("lo")), num(a("hi"))), Math.max(num(a("lo")), num(a("hi")))))
    B("mx_lerp", "mathx", "rep", "blend {a|n|0} to {b|n|100} at {t|n|0.25}", lambda th, a: num(a("a")) + ((num(a("b")) - num(a("a"))) * num(a("t"))))
    @arrow
    def _cb4o7f_26(th, a):
        d = num(a("b")) - num(a("a"))
        return (num(a("c")) + (((num(a("v")) - num(a("a"))) / d) * (num(a("d")) - num(a("c"))))) if d else num(a("c"))
    B("mx_remap", "mathx", "rep", "map {v|n|5} from {a|n|0} - {b|n|10} to {c|n|0} - {d|n|100}", _cb4o7f_26)
    @arrow
    def _cb4o7f_27(th, a):
        lo = num(a("lo"))
        w = num(a("hi")) - lo
        return (lo + ((((num(a("v")) - lo) % w) + w) % w)) if w else lo
    B("mx_wrap", "mathx", "rep", "wrap {v|n|370} into {lo|n|0} to {hi|n|360}", _cb4o7f_27)
    @arrow
    def _cb4o7f_28(th, a):
        t = clampN(num(a("t")), 0, 1)
        return (t * t) * (3 - (2 * t))
    B("mx_smooth", "mathx", "rep", "smoothstep of {t|n|0.5}", _cb4o7f_28)
    B("mx_sign", "mathx", "rep", "sign of {n|n|-5}", lambda th, a: Math.sign(num(a("n"))))
    @arrow
    def _cb4o7f_29(th, a):
        const k = Math.pow(10, clampN(Math.floor(num(a("d"))), 0, 15))
        return Math.round(num(a("n")) * k) / k
    B("mx_round", "mathx", "rep", "round {n|n|3.14159} to {d|n|2} decimals", _cb4o7f_29)
    B("mx_log", "mathx", "rep", "log base {b|n|2} of {n|n|8}", lambda th, a: rn(Math.log(num(a("n"))) / Math.log(num(a("b")))))
    B("mx_hypot", "mathx", "rep", "distance from x: {x1|n|0} y: {y1|n|0} to x: {x2|n|3} y: {y2|n|4}", lambda th, a: rn(Math.hypot(num(a("x2")) - num(a("x1")), num(a("y2")) - num(a("y1")))))
    B("mx_angle", "mathx", "rep", "direction from x: {x1|n|0} y: {y1|n|0} to x: {x2|n|3} y: {y2|n|4}", lambda th, a: rn(U.wrapDir(90 - ((Math.atan2(num(a("y2")) - num(a("y1")), num(a("x2")) - num(a("x1"))) * 180) / Math.PI))))
    B("mx_const", "mathx", "rep", "{c|m|pi|mconst}", lambda th, a: {"pi": Math.PI, "tau": Math.PI * 2, "e": Math.E, "phi": (1 + Math.sqrt(5)) / 2, "sqrt2": Math.SQRT2}[a("c")] or 0)
    @arrow
    def _cb4o7f_30(th, a):
        x = Math.abs(Math.floor(num(a("a"))))
        y = Math.abs(Math.floor(num(a("b"))))
        while y:
            x, y = [y, x % y]
        return x
    B("mx_gcd", "mathx", "rep", "greatest common divisor of {a|n|12} and {b|n|18}", _cb4o7f_30)
    @arrow
    def _cb4o7f_31(th, a):
        x = Math.abs(Math.floor(num(a("a"))))
        y = Math.abs(Math.floor(num(a("b"))))
        p = x * y
        while y:
            x, y = [y, x % y]
        return (p / x) if x else 0
    B("mx_lcm", "mathx", "rep", "least common multiple of {a|n|4} and {b|n|6}", _cb4o7f_31)
    @arrow
    def _cb4o7f_32(th, a):
        n = Math.floor(num(a("n")))
        if n < 0:
            return 0
        r = 1
        cfor let i = 2; i <= Math.min(n, 170); i += 1:
            r *= i
        return Infinity if (n > 170) else r
    B("mx_fact", "mathx", "rep", "{n|n|5} factorial", _cb4o7f_32)
    @arrow
    def _cb4o7f_33(th, a):
        n = clampN(Math.floor(num(a("n"))), 0, 1400)
        x = 0
        y = 1
        cfor let i = 0; i < n; i += 1:
            x, y = [y, x + y]
        return x
    B("mx_fib", "mathx", "rep", "fibonacci number {n|n|10}", _cb4o7f_33)
    @arrow
    def _cb4o7f_34(th, a):
        n = Math.floor(num(a("n")))
        if n < 2:
            return False
        cfor let i = 2; (i * i) <= n; i += 1:
            if (n % i) == 0:
                return False
        return True
    B("mx_prime", "mathx", "bool", "{n|n|17} is prime?", _cb4o7f_34)
    B("mx_even", "mathx", "bool", "{n|n|4} is even?", lambda th, a: (Math.floor(num(a("n"))) % 2) == 0)
    B("mx_digits", "mathx", "rep", "sum of the digits of {n|n|1234}", lambda th, a: [*String(Math.abs(Math.floor(num(a("n")))))].reduce(lambda s, d: s + Number(d), 0))
    @arrow
    def _cb4o7f_35(th, a):
        n = Math.floor(num(a("n")))
        const k = Math.floor(num(a("k")))
        if (k < 0) or (k > n):
            return 0
        r = 1
        cfor let i = 1; i <= Math.min(k, n - k); i += 1:
            r = (r * ((n - i) + 1)) / i
        return Math.round(r)
    B("mx_choose", "mathx", "rep", "{n|n|5} choose {k|n|2}", _cb4o7f_35)
    def _cb4o7f_36(th, a):
        l = nums(a("arr"))
        if not l.length:
            return 0
        switch a("op"):
            case "sum":
                return l.reduce(lambda s, x: s + x, 0)
            case "average":
                return rn(l.reduce(lambda s, x: s + x, 0) / l.length)
            case "median":
                js(r"""{ const s = l.slice().sort((x, y) => x - y), m = s.length >> 1; return s.length % 2 ? s[m] : (s[m - 1] + s[m]) / 2; }""")
            case "smallest":
                return Math.min(*l)
            case "largest":
                return Math.max(*l)
            case "product":
                return l.reduce(lambda s, x: s * x, 1)
            default:
                return Math.max(*l) - Math.min(*l)
    B("mx_agg", "mathx", "rep", "{op|m|sum|aggop} of the numbers in {arr|s|[1,2,3,4]}", _cb4o7f_36)
    B("mx_base", "mathx", "rep", "write {n|n|255} in base {b|n|2}", lambda th, a: Math.floor(num(a("n"))).toString(clampN(Math.floor(num(a("b"))), 2, 36)))
    @arrow
    def _cb4o7f_37(th, a):
        v = parseInt(str(a("s")), clampN(Math.floor(num(a("b"))), 2, 36))
        return 0 if (v != v) else v
    B("mx_frombase", "mathx", "rep", "read {s|s|ff} in base {b|n|16}", _cb4o7f_37)
    @arrow
    def _cb4o7f_38(th, a):
        x = Math.floor(num(a("a"))) | 0
        y = Math.floor(num(a("b"))) | 0
        switch a("op"):
            case "and":
                return x & y
            case "or":
                return x | y
            case "xor":
                return x ^ y
            case "shift left":
                return x << (y & 31)
            default:
                return x >> (y & 31)
    B("mx_bit", "mathx", "rep", "{a|n|12} {op|m|and|bitop} {b|n|10}", _cb4o7f_38)
    B("mx_pct", "mathx", "rep", "{a|n|25} is what percent of {b|n|200}", lambda th, a: rn((num(a("a")) / num(a("b"))) * 100) if num(a("b")) else 0)
    MATHX = ["mx_const", "--", "mx_clamp", "mx_lerp", "mx_remap", "mx_wrap", "mx_smooth", "mx_sign", "mx_round", "mx_pct", "--", "mx_log", "mx_hypot", "mx_angle", "--", "mx_gcd", "mx_lcm", "mx_fact", "mx_fib", "mx_choose", "mx_prime", "mx_even", "mx_digits", "--", "mx_agg", "--", "mx_base", "mx_frombase", "mx_bit"]
    # ================= Colors =================
    NAMED = {"red": "#e53935", "orange": "#fb8c00", "yellow": "#fdd835", "lime": "#7cb342", "green": "#43a047", "teal": "#00897b", "cyan": "#00acc1", "blue": "#1e88e5", "navy": "#283593", "purple": "#8e24aa", "pink": "#ec407a", "brown": "#6d4c41", "white": "#ffffff", "gray": "#9e9e9e", "black": "#000000"}
    menu("colname", Object.keys(NAMED))
    menu("cpart", ["red", "green", "blue", "hue", "saturation", "lightness", "brightness"])
    menu("cshade", ["lightened", "darkened", "more vivid", "less vivid"])
    @arrow
    def _cb4o7f_39(v):
        t = str(v).trim().toLowerCase()
        if NAMED[t]:
            t = NAMED[t]
        m = regex("^#?([0-9a-f]{6}|[0-9a-f]{3})(?![0-9a-f])", "").exec(t)
        if not m:
            return [0, 0, 0]
        h = m[1]
        if h.length == 3:
            h = h.replace(regex(".", "g"), "$&$&")
        n = parseInt(h, 16)
        return [(n >> 16) & 255, (n >> 8) & 255, n & 255]
    rgbOf = _cb4o7f_39
    hexOf = lambda r, g, b: "#" + [r, g, b].map(lambda x: clampN(Math.round(x), 0, 255).toString(16).padStart(2, "0")).join("")
    @arrow
    def _cb4o7f_40(r, g, b):
        r /= 255
        g /= 255
        b /= 255
        mx = Math.max(r, g, b)
        mn = Math.min(r, g, b)
        l = (mx + mn) / 2
        d = mx - mn
        h = 0
        s = 0
        if d:
            s = (d / ((2 - mx) - mn)) if (l > .5) else (d / (mx + mn))
            h = (((g - b) / d) + (6 if (g < b) else 0)) if (mx == r) else ((((b - r) / d) + 2) if (mx == g) else (((r - g) / d) + 4))
            h *= 60
        return [h, s * 100, l * 100]
    toHsl = _cb4o7f_40
    @arrow
    def _cb4o7f_41(h, s, l):
        h = ((h % 360) + 360) % 360
        s = clampN(s, 0, 100) / 100
        l = clampN(l, 0, 100) / 100
        const k = lambda n: (n + (h / 30)) % 12
        f = lambda n: l - ((s * Math.min(l, 1 - l)) * Math.max(-1, Math.min(k(n) - 3, 9 - k(n), 1)))
        return hexOf(f(0) * 255, f(8) * 255, f(4) * 255)
    fromHsl = _cb4o7f_41
    lumOf = lambda c: (((0.2126 * c[0]) + (0.7152 * c[1])) + (0.0722 * c[2])) / 255
    B("col_rgb", "colors", "rep", "color red {r|n|255} green {g|n|120} blue {b|n|0}", lambda th, a: hexOf(num(a("r")), num(a("g")), num(a("b"))))
    B("col_hsl", "colors", "rep", "color hue {h|n|200} saturation {s|n|80} lightness {l|n|50}", lambda th, a: fromHsl(num(a("h")), num(a("s")), num(a("l"))))
    B("col_named", "colors", "rep", "{n|m|red|colname} color", lambda th, a: NAMED[a("n")] or "#000000")
    @arrow
    def _cb4o7f_42(th, a):
        c = rgbOf(a("c"))
        h = toHsl(c[0], c[1], c[2])
        switch a("p"):
            case "red":
                return c[0]
            case "green":
                return c[1]
            case "blue":
                return c[2]
            case "hue":
                return Math.round(h[0])
            case "saturation":
                return Math.round(h[1])
            case "lightness":
                return Math.round(h[2])
            default:
                return Math.round(Math.max(*c) / 2.55)
    B("col_part", "colors", "rep", "{p|m|red|cpart} of {c|c|#ff7a45}", _cb4o7f_42)
    @arrow
    def _cb4o7f_43(th, a):
        x = rgbOf(a("a"))
        y = rgbOf(a("b"))
        t = clampN(num(a("t")) / 100, 0, 1)
        return hexOf(x[0] + ((y[0] - x[0]) * t), x[1] + ((y[1] - x[1]) * t), x[2] + ((y[2] - x[2]) * t))
    B("col_mix", "colors", "rep", "mix {a|c|#ff0000} with {b|c|#0000ff} {t|n|50} % toward the second", _cb4o7f_43)
    @arrow
    def _cb4o7f_44(th, a):
        c = rgbOf(a("c"))
        h = toHsl(c[0], c[1], c[2])
        n = num(a("n"))
        switch a("how"):
            case "lightened":
                return fromHsl(h[0], h[1], h[2] + n)
            case "darkened":
                return fromHsl(h[0], h[1], h[2] - n)
            case "more vivid":
                return fromHsl(h[0], h[1] + n, h[2])
            default:
                return fromHsl(h[0], h[1] - n, h[2])
    B("col_shade", "colors", "rep", "{c|c|#1e88e5} {how|m|lightened|cshade} by {n|n|20} %", _cb4o7f_44)
    @arrow
    def _cb4o7f_45(th, a):
        c = rgbOf(a("c"))
        return hexOf(255 - c[0], 255 - c[1], 255 - c[2])
    B("col_inv", "colors", "rep", "invert {c|c|#1e88e5}", _cb4o7f_45)
    @arrow
    def _cb4o7f_46(th, a):
        c = rgbOf(a("c"))
        h = toHsl(c[0], c[1], c[2])
        return fromHsl(h[0] + 180, h[1], h[2])
    B("col_comp", "colors", "rep", "opposite of {c|c|#1e88e5} on the color wheel", _cb4o7f_46)
    @arrow
    def _cb4o7f_47(th, a):
        c = rgbOf(a("c"))
        y = lumOf(c) * 255
        return hexOf(y, y, y)
    B("col_gray", "colors", "rep", "gray version of {c|c|#1e88e5}", _cb4o7f_47)
    B("col_text", "colors", "rep", "readable text color for {c|c|#1e88e5}", lambda th, a: "#000000" if (lumOf(rgbOf(a("c"))) > 0.55) else "#ffffff")
    B("col_dark", "colors", "bool", "{c|c|#1e88e5} is dark?", lambda th, a: lumOf(rgbOf(a("c"))) < 0.5)
    @arrow
    def _cb4o7f_48(th, a):
        x = rgbOf(a("a"))
        y = rgbOf(a("b"))
        return Math.round(Math.hypot(x[0] - y[0], x[1] - y[1], x[2] - y[2]) / 4.42)
    B("col_dist", "colors", "rep", "difference between {a|c|#ff0000} and {b|c|#ff8800}", _cb4o7f_48)
    def _cb4o7f_49():
        return fromHsl(Math.random() * 360, 60 + (Math.random() * 30), 45 + (Math.random() * 15))
    B("col_rand", "colors", "rep", "random color", _cb4o7f_49)
    @arrow
    def _cb4o7f_50(th, a):
        x = rgbOf(a("a"))
        y = rgbOf(a("b"))
        n = Math.max(2, Math.floor(num(a("n"))))
        t = clampN((num(a("i")) - 1) / (n - 1), 0, 1)
        return hexOf(x[0] + ((y[0] - x[0]) * t), x[1] + ((y[1] - x[1]) * t), x[2] + ((y[2] - x[2]) * t))
    B("col_ramp", "colors", "rep", "color {i|n|2} of {n|n|5} from {a|c|#ff0000} to {b|c|#0000ff}", _cb4o7f_50)
    def _cb4o7f_51(th, a):
        p = this.pen
        p.save()
        p.fillStyle = hexOf(*rgbOf(a("c")))
        p.fillRect(0, 0, R.W, R.H)
        p.restore()
        this._redraw = True
    B("col_bg", "colors", "stack", "paint the whole stage {c|c|#e0f7ff} (on the pen layer)", _cb4o7f_51)
    COLORS = ["col_named", "col_rgb", "col_hsl", "col_rand", "col_ramp", "--", "col_part", "col_mix", "col_shade", "col_inv", "col_comp", "col_gray", "--", "col_text", "col_dark", "col_dist", "--", "col_bg"]
    # ================= Sets =================
    @arrow
    def _cb4o7f_52(l):
        seen = new Set()
        o = []
        @arrow
        def _cb4o7f_53(x):
            const k = JSON.stringify(x)
            if not seen.has(k):
                seen.add(k)
                o.push(x)
        l.forEach(_cb4o7f_53)
        return o
    uniq = _cb4o7f_52
    sset = lambda v: uniq(arr(v))
    has = lambda l, x: l.some(lambda y: JSON.stringify(y) == JSON.stringify(x))
    B("set_empty", "sets", "rep", "empty set", lambda: "[]")
    B("set_of", "sets", "rep", "set from the array {arr|s|[1,2,2,3]}", lambda th, a: A(sset(a("arr"))))
    B("set_add", "sets", "rep", "{s|s|[1,2]} with {x|s|3} added", lambda th, a: A(uniq(sset(a("s")).concat([lit(a("x"))]))))
    @arrow
    def _cb4o7f_54(th, a):
        x = lit(a("x"))
        return A(sset(a("s")).filter(lambda y: JSON.stringify(y) != JSON.stringify(x)))
    B("set_del", "sets", "rep", "{s|s|[1,2]} without {x|s|2}", _cb4o7f_54)
    B("set_has", "sets", "bool", "{s|s|[1,2]} has {x|s|2}?", lambda th, a: has(sset(a("s")), lit(a("x"))))
    B("set_size", "sets", "rep", "size of set {s|s|[1,2]}", lambda th, a: sset(a("s")).length)
    B("set_union", "sets", "rep", "{a|s|[1,2]} union {b|s|[2,3]}", lambda th, a: A(uniq(sset(a("a")).concat(sset(a("b"))))))
    @arrow
    def _cb4o7f_55(th, a):
        y = sset(a("b"))
        return A(sset(a("a")).filter(lambda x: has(y, x)))
    B("set_inter", "sets", "rep", "{a|s|[1,2]} intersect {b|s|[2,3]}", _cb4o7f_55)
    @arrow
    def _cb4o7f_56(th, a):
        y = sset(a("b"))
        return A(sset(a("a")).filter(lambda x: not has(y, x)))
    B("set_diff", "sets", "rep", "{a|s|[1,2]} minus {b|s|[2,3]}", _cb4o7f_56)
    @arrow
    def _cb4o7f_57(th, a):
        x = sset(a("a"))
        y = sset(a("b"))
        return A(x.filter(lambda v: not has(y, v)).concat(y.filter(lambda v: not has(x, v))))
    B("set_xor", "sets", "rep", "in only one of {a|s|[1,2]} and {b|s|[2,3]}", _cb4o7f_57)
    @arrow
    def _cb4o7f_58(th, a):
        y = sset(a("b"))
        return sset(a("a")).every(lambda x: has(y, x))
    B("set_sub", "sets", "bool", "{a|s|[1]} is inside {b|s|[1,2]}?", _cb4o7f_58)
    @arrow
    def _cb4o7f_59(th, a):
        x = sset(a("a"))
        y = sset(a("b"))
        return (x.length == y.length) and x.every(lambda v: has(y, v))
    B("set_eq", "sets", "bool", "{a|s|[1,2]} has the same items as {b|s|[2,1]}?", _cb4o7f_59)
    def _cb4o7f_60(th, a):
        setV(this, th, a("var"), A(uniq(sset(getV(this, th, a("var"))).concat([lit(a("x"))]))))
    B("set_add_var", "sets", "stack", "add {x|s|3} to the set in {var|v}", _cb4o7f_60)
    def _cb4o7f_61(th, a):
        x = lit(a("x"))
        setV(this, th, a("var"), A(sset(getV(this, th, a("var"))).filter(lambda y: JSON.stringify(y) != JSON.stringify(x))))
    B("set_del_var", "sets", "stack", "remove {x|s|3} from the set in {var|v}", _cb4o7f_61)
    SETS = ["set_empty", "set_of", "--", "set_add", "set_del", "set_has", "set_size", "--", "set_union", "set_inter", "set_diff", "set_xor", "set_sub", "set_eq", "--", "set_add_var", "set_del_var"]
    # ================= Queues and stacks (they live in variables) =================
    qv = lambda rt, th, n: arr(getV(rt, th, n))
    qs = lambda rt, th, n, l: setV(rt, th, n, A(l))
    def _cb4o7f_62(th, a):
        qs(this, th, a("var"), [])
    B("q_new", "queues", "stack", "make {var|v} an empty line", _cb4o7f_62)
    def _cb4o7f_63(th, a):
        l = qv(this, th, a("var"))
        l.push(lit(a("x")))
        qs(this, th, a("var"), l)
    B("q_in", "queues", "stack", "add {x|s|thing} to the back of the line in {var|v}", _cb4o7f_63)
    def _cb4o7f_64(th, a):
        l = qv(this, th, a("var"))
        l.unshift(lit(a("x")))
        qs(this, th, a("var"), l)
    B("q_cut", "queues", "stack", "add {x|s|thing} to the front of the line in {var|v}", _cb4o7f_64)
    def _cb4o7f_65(th, a):
        l = qv(this, th, a("var"))
        if not l.length:
            return ""
        x = l.shift()
        qs(this, th, a("var"), l)
        return out(x)
    B("q_out", "queues", "rep", "take from the front of the line in {var|v}", _cb4o7f_65)
    def _cb4o7f_66(th, a):
        l = qv(this, th, a("var"))
        if not l.length:
            return ""
        x = l.pop()
        qs(this, th, a("var"), l)
        return out(x)
    B("q_back", "queues", "rep", "take from the back of the line in {var|v}", _cb4o7f_66)
    def _cb4o7f_67(th, a):
        l = qv(this, th, a("var"))
        return out(l[0]) if l.length else ""
    B("q_peek", "queues", "rep", "who is at the front of the line in {var|v}", _cb4o7f_67)
    def _cb4o7f_68(th, a):
        l = qv(this, th, a("var"))
        if l.length:
            l.push(l.shift())
        qs(this, th, a("var"), l)
    B("q_rot", "queues", "stack", "send the front of the line in {var|v} to the back", _cb4o7f_68)
    def _cb4o7f_69(th, a):
        return qv(this, th, a("var")).length
    B("q_size", "queues", "rep", "length of the line in {var|v}", _cb4o7f_69)
    def _cb4o7f_70(th, a):
        return qv(this, th, a("var")).length == 0
    B("q_empty", "queues", "bool", "line in {var|v} is empty?", _cb4o7f_70)
    def _cb4o7f_71(th, a):
        l = qv(this, th, a("var"))
        l.push(lit(a("x")))
        qs(this, th, a("var"), l)
    B("stk_push", "queues", "stack", "push {x|s|thing} onto the pile in {var|v}", _cb4o7f_71)
    def _cb4o7f_72(th, a):
        l = qv(this, th, a("var"))
        if not l.length:
            return ""
        x = l.pop()
        qs(this, th, a("var"), l)
        return out(x)
    B("stk_pop", "queues", "rep", "pop the top of the pile in {var|v}", _cb4o7f_72)
    def _cb4o7f_73(th, a):
        l = qv(this, th, a("var"))
        return out(l[l.length - 1]) if l.length else ""
    B("stk_top", "queues", "rep", "top of the pile in {var|v}", _cb4o7f_73)
    QUEUES = ["q_new", "q_in", "q_cut", "q_out", "q_back", "q_peek", "q_rot", "q_size", "q_empty", "--", "stk_push", "stk_pop", "stk_top"]
    # ================= Dates (local time, written 2026-12-16T09:30:00) =================
    menu("dunit", ["seconds", "minutes", "hours", "days", "weeks", "months", "years"])
    menu("dpart", ["year", "month", "day", "hour", "minute", "second", "weekday", "day of the year"])
    p2 = lambda n: String(n).padStart(2, "0")
    dstr = lambda d: (((((((((d.getFullYear() + "-") + p2(d.getMonth() + 1)) + "-") + p2(d.getDate())) + "T") + p2(d.getHours())) + ":") + p2(d.getMinutes())) + ":") + p2(d.getSeconds())
    @arrow
    def _cb4o7f_74(v):
        s = str(v).trim()
        d = new Date((s + "T00:00:00") if regex("^\\d{4}-\\d{2}-\\d{2}$", "").test(s) else s)
        return None if isNaN(d) else d
    dget = _cb4o7f_74
    DAYS = ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]
    MONTHS = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"]
    B("dt_now", "dates", "rep", "right now", lambda: dstr(new Date()))
    B("dt_new", "dates", "rep", "date year {y|n|2026} month {m|n|12} day {d|n|16}", lambda th, a: dstr(new Date(num(a("y")), num(a("m")) - 1, num(a("d")))))
    @arrow
    def _cb4o7f_75(th, a):
        d = dget(a("d"))
        if not d:
            return ""
        switch a("p"):
            case "year":
                return d.getFullYear()
            case "month":
                return d.getMonth() + 1
            case "day":
                return d.getDate()
            case "hour":
                return d.getHours()
            case "minute":
                return d.getMinutes()
            case "second":
                return d.getSeconds()
            case "weekday":
                return DAYS[d.getDay()]
            default:
                return Math.round((d - new Date(d.getFullYear(), 0, 0)) / 864e5)
    B("dt_part", "dates", "rep", "{p|m|year|dpart} of {d|s|2026-12-16T09:30:00}", _cb4o7f_75)
    B("dt_month_name", "dates", "rep", "name of month {m|n|12}", lambda th, a: MONTHS[(((Math.floor(num(a("m"))) - 1) % 12) + 12) % 12])
    @arrow
    def _cb4o7f_76(th, a):
        d = dget(a("d"))
        if not d:
            return ""
        n = Math.floor(num(a("n")))
        switch a("u"):
            case "seconds":
                d.setSeconds(d.getSeconds() + n)
                break
            case "minutes":
                d.setMinutes(d.getMinutes() + n)
                break
            case "hours":
                d.setHours(d.getHours() + n)
                break
            case "days":
                d.setDate(d.getDate() + n)
                break
            case "weeks":
                d.setDate(d.getDate() + (7 * n))
                break
            case "months":
                d.setMonth(d.getMonth() + n)
                break
            default:
                d.setFullYear(d.getFullYear() + n)
        return dstr(d)
    B("dt_add", "dates", "rep", "add {n|n|1} {u|m|days|dunit} to {d|s|2026-12-16T09:30:00}", _cb4o7f_76)
    @arrow
    def _cb4o7f_77(th, a):
        x = dget(a("a"))
        y = dget(a("b"))
        if (not x) or (not y):
            return 0
        ms = y - x
        const k = {"seconds": 1e3, "minutes": 6e4, "hours": 36e5, "days": 864e5, "weeks": 6048e5, "months": 2629800000, "years": 31557600000}[a("u")] or 864e5
        return Math.trunc(ms / k)
    B("dt_between", "dates", "rep", "{u|m|days|dunit} from {a|s|2026-12-16} to {b|s|2026-12-25}", _cb4o7f_77)
    @arrow
    def _cb4o7f_78(th, a):
        d = dget(a("d"))
        if not d:
            return ""
        return str(a("f")).replace(regex("YYYY|MMMM|MMM|MM|DDDD|DDD|DD|HH|mm|ss", "g"), lambda t: {"YYYY": d.getFullYear(), "MMMM": MONTHS[d.getMonth()], "MMM": MONTHS[d.getMonth()].slice(0, 3), "MM": p2(d.getMonth() + 1), "DDDD": DAYS[d.getDay()], "DDD": DAYS[d.getDay()].slice(0, 3), "DD": p2(d.getDate()), "HH": p2(d.getHours()), "mm": p2(d.getMinutes()), "ss": p2(d.getSeconds())}[t])
    B("dt_fmt", "dates", "rep", "write {d|s|2026-12-16T09:30:00} as {f|s|DD/MM/YYYY HH:mm}", _cb4o7f_78)
    @arrow
    def _cb4o7f_79(th, a):
        d = dget(a("d"))
        return Math.floor(d / 1000) if d else 0
    B("dt_ts", "dates", "rep", "seconds since 1970 for {d|s|2026-12-16T09:30:00}", _cb4o7f_79)
    B("dt_from_ts", "dates", "rep", "date for {n|n|1800000000} seconds since 1970", lambda th, a: dstr(new Date(num(a("n")) * 1000)))
    @arrow
    def _cb4o7f_80(th, a):
        y = Math.floor(num(a("y")))
        return (((y % 4) == 0) and ((y % 100) != 0)) or ((y % 400) == 0)
    B("dt_leap", "dates", "bool", "{y|n|2028} is a leap year?", _cb4o7f_80)
    B("dt_dim", "dates", "rep", "days in month {m|n|2} of {y|n|2028}", lambda th, a: new Date(Math.floor(num(a("y"))), Math.floor(num(a("m"))), 0).getDate())
    @arrow
    def _cb4o7f_81(th, a):
        x = dget(a("a"))
        y = dget(a("b"))
        return ((not (not x)) and (not (not y))) and (x < y)
    B("dt_before", "dates", "bool", "{a|s|2026-12-16} is before {b|s|2026-12-25}?", _cb4o7f_81)
    B("dt_valid", "dates", "bool", "{d|s|2026-12-16} is a real date?", lambda th, a: not (not dget(a("d"))))
    DATES = ["dt_now", "dt_new", "dt_part", "dt_month_name", "--", "dt_add", "dt_between", "dt_before", "--", "dt_fmt", "dt_ts", "dt_from_ts", "--", "dt_leap", "dt_dim", "dt_valid"]
    # ================= Matrices (JSON rows, like [[1,2],[3,4]]) =================
    @arrow
    def _cb4o7f_82(v):
        m = arr(v)
        return m.map(lambda r: r.map(num)) if m.every(Array.isArray) else []
    mat = _cb4o7f_82
    dims = lambda m: [m.length, m[0].length if m.length else 0]
    mmul = lambda x, y: x.map(lambda r: y[0].map(lambda _, j: rn(r.reduce(lambda s, v, k: s + (v * y[k][j]), 0)))) if (dims(x)[1] == dims(y)[0]) else []
    def det(m):
        n = m.length
        if (not n) or m.some(lambda r: r.length != n):
            return 0
        a = m.map(lambda r: r.slice())
        d = 1
        cfor let i = 0; i < n; i += 1:
            let p = i
            cfor let r = i + 1; r < n; r += 1:
                if Math.abs(a[r][i]) > Math.abs(a[p][i]):
                    p = r
            if Math.abs(a[p][i]) < 1e-12:
                return 0
            if p != i:
                js(r"""[a[p], a[i]] = [a[i], a[p]];""")
                d = -d
            d *= a[i][i]
            cfor let r = i + 1; r < n; r += 1:
                const f = a[r][i] / a[i][i]
                cfor let c = i; c < n; c += 1:
                    a[r][c] -= f * a[i][c]
        return rn(d)
    def inverse(m):
        n = m.length
        if (not n) or m.some(lambda r: r.length != n):
            return []
        a = m.map(lambda r, i: r.concat(Array.from({"length": n}, lambda _, j: 1 if (i == j) else 0)))
        cfor let i = 0; i < n; i += 1:
            let p = i
            cfor let r = i + 1; r < n; r += 1:
                if Math.abs(a[r][i]) > Math.abs(a[p][i]):
                    p = r
            if Math.abs(a[p][i]) < 1e-12:
                return []
            js(r"""[a[p], a[i]] = [a[i], a[p]];""")
            const d = a[i][i]
            cfor let c = 0; c < (2 * n); c += 1:
                a[i][c] /= d
            cfor let r = 0; r < n; r += 1:
                if r != i:
                    const f = a[r][i]
                    cfor let c = 0; c < (2 * n); c += 1:
                        a[r][c] -= f * a[i][c]
        return a.map(lambda r: r.slice(n).map(rn))
    @arrow
    def _cb4o7f_83(th, a):
        n = clampN(Math.floor(num(a("n"))), 1, 60)
        return A(Array.from({"length": n}, lambda _, i: Array.from({"length": n}, lambda _, j: 1 if (i == j) else 0)))
    B("mt_id", "matrices", "rep", "identity matrix of size {n|n|3}", _cb4o7f_83)
    B("mt_fill", "matrices", "rep", "matrix with {r|n|2} rows and {c|n|3} columns of {v|n|0}", lambda th, a: A(Array.from({"length": clampN(Math.floor(num(a("r"))), 1, 60)}, lambda: Array(clampN(Math.floor(num(a("c"))), 1, 60)).fill(num(a("v"))))))
    B("mt_size", "matrices", "rep", "{k|m|rows|mtdim} of {m|s|[[1,2],[3,4]]}", lambda th, a: dims(mat(a("m")))[0 if (a("k") == "rows") else 1])
    menu("mtdim", ["rows", "columns"])
    @arrow
    def _cb4o7f_84(th, a):
        m = mat(a("m"))
        r = m[Math.floor(num(a("r"))) - 1]
        return r[Math.floor(num(a("c"))) - 1] if (r and (r[Math.floor(num(a("c"))) - 1] != undefined)) else ""
    B("mt_get", "matrices", "rep", "entry at row {r|n|1} column {c|n|2} of {m|s|[[1,2],[3,4]]}", _cb4o7f_84)
    @arrow
    def _cb4o7f_85(th, a):
        m = mat(a("m"))
        r = Math.floor(num(a("r"))) - 1
        c = Math.floor(num(a("c"))) - 1
        if (m[r] and (c >= 0)) and (c < m[r].length):
            m[r][c] = num(a("v"))
        return A(m)
    B("mt_set", "matrices", "rep", "{m|s|[[1,2],[3,4]]} with row {r|n|1} column {c|n|1} set to {v|n|9}", _cb4o7f_85)
    B("mt_row", "matrices", "rep", "row {r|n|1} of {m|s|[[1,2],[3,4]]}", lambda th, a: A(mat(a("m"))[Math.floor(num(a("r"))) - 1] or []))
    B("mt_col", "matrices", "rep", "column {c|n|1} of {m|s|[[1,2],[3,4]]}", lambda th, a: A(mat(a("m")).map(lambda r: r[Math.floor(num(a("c"))) - 1]).filter(lambda x: x != undefined)))
    @arrow
    def _cb4o7f_86(th, a):
        m = mat(a("m"))
        return A(m[0].map(lambda _, j: m.map(lambda r: r[j])) if m.length else [])
    B("mt_t", "matrices", "rep", "transpose of {m|s|[[1,2],[3,4]]}", _cb4o7f_86)
    @arrow
    def _cb4o7f_87(th, a):
        x = mat(a("a"))
        y = mat(a("b"))
        return A(x.map(lambda r, i: r.map(lambda v, j: rn(v + y[i][j]))) if ((x.length == y.length) and x.every(lambda r, i: r.length == y[i].length)) else [])
    B("mt_add", "matrices", "rep", "{a|s|[[1,2],[3,4]]} + {b|s|[[1,1],[1,1]]}", _cb4o7f_87)
    B("mt_mul", "matrices", "rep", "{a|s|[[1,2],[3,4]]} × {b|s|[[1,0],[0,1]]}", lambda th, a: A(mmul(mat(a("a")), mat(a("b")))))
    B("mt_scale", "matrices", "rep", "{m|s|[[1,2],[3,4]]} times {k|n|2}", lambda th, a: A(mat(a("m")).map(lambda r: r.map(lambda v: rn(v * num(a("k")))))))
    B("mt_det", "matrices", "rep", "determinant of {m|s|[[1,2],[3,4]]}", lambda th, a: det(mat(a("m"))))
    B("mt_inv", "matrices", "rep", "inverse of {m|s|[[1,2],[3,4]]}", lambda th, a: A(inverse(mat(a("m")))))
    @arrow
    def _cb4o7f_88(th, a):
        r = (num(a("deg")) * Math.PI) / 180
        return A([[rn(Math.cos(r)), rn(-Math.sin(r))], [rn(Math.sin(r)), rn(Math.cos(r))]])
    B("mt_rot", "matrices", "rep", "rotation matrix for {deg|n|90} degrees", _cb4o7f_88)
    @arrow
    def _cb4o7f_89(th, a):
        m = mat(a("m"))
        p = vp(a("v"))
        if (m.length < 2) or (m[0].length < 2):
            return vs(0, 0)
        return vs((m[0][0] * p[0]) + (m[0][1] * p[1]), (m[1][0] * p[0]) + (m[1][1] * p[1]))
    B("mt_apply", "matrices", "rep", "apply {m|s|[[0,-1],[1,0]]} to the vector {v|s|<1, 0>}", _cb4o7f_89)
    MATRICES = ["mt_id", "mt_fill", "mt_rot", "--", "mt_size", "mt_get", "mt_set", "mt_row", "mt_col", "--", "mt_t", "mt_add", "mt_mul", "mt_scale", "mt_det", "mt_inv", "mt_apply"]
    # ================= Random (can be repeated with a seed) =================
    rnd = lambda rt: rt._rng() if rt._rng else Math.random()
    @arrow
    def _cb4o7f_90(seed):
        js(r"""let a = seed >>> 0;""")
        declare a
        @arrow
        def _cb4o7f_91():
            js(r"""a = (a + 0x6D2B79F5) >>> 0;""")
            t = a
            js(r"""t = Math.imul(t ^ t >>> 15, t | 1);""")
            js(r"""t ^= t + Math.imul(t ^ t >>> 7, t | 61);""")
            js(r"""return ((t ^ t >>> 14) >>> 0) / 4294967296;""")
        return _cb4o7f_91
    mulberry = _cb4o7f_90
    def _cb4o7f_92(th, a):
        this._rng = mulberry(Math.floor(num(a("n"))))
    B("rn_seed", "random", "stack", "set the random seed to {n|n|42}", _cb4o7f_92)
    def _cb4o7f_93():
        this._rng = None
    B("rn_unseed", "random", "stack", "use unpredictable random numbers again", _cb4o7f_93)
    def _cb4o7f_94():
        return rnd(this)
    B("rn_f", "random", "rep", "random fraction", _cb4o7f_94)
    def _cb4o7f_95(th, a):
        x = Math.ceil(Math.min(num(a("a")), num(a("b"))))
        y = Math.floor(Math.max(num(a("a")), num(a("b"))))
        return x + Math.floor(rnd(this) * ((y - x) + 1))
    B("rn_int", "random", "rep", "random whole number from {a|n|1} to {b|n|6}", _cb4o7f_95)
    def _cb4o7f_96(th, a):
        u = 1 - rnd(this)
        v = rnd(this)
        return rn(num(a("m")) + ((num(a("s")) * Math.sqrt((-2) * Math.log(u))) * Math.cos((2 * Math.PI) * v)))
    B("rn_gauss", "random", "rep", "bell-curve random with average {m|n|0} spread {s|n|1}", _cb4o7f_96)
    def _cb4o7f_97(th, a):
        l = arr(a("arr"))
        return out(l[Math.floor(rnd(this) * l.length)]) if l.length else ""
    B("rn_pick", "random", "rep", "random item of {arr|s|[1,2,3]}", _cb4o7f_97)
    def _cb4o7f_98(th, a):
        l = arr(a("arr"))
        cfor let i = l.length - 1; i > 0; i -= 1:
            const j = Math.floor(rnd(this) * (i + 1))
            js(r"""[l[i], l[j]] = [l[j], l[i]];""")
        return A(l)
    B("rn_shuffle", "random", "rep", "shuffled {arr|s|[1,2,3,4]}", _cb4o7f_98)
    def _cb4o7f_99(th, a):
        return (rnd(this) * 100) < num(a("p"))
    B("rn_chance", "random", "bool", "{p|n|25} % chance", _cb4o7f_99)
    def _cb4o7f_100(th, a):
        it = arr(a("items"))
        w = nums(a("w"))
        tot = it.reduce(lambda s, _, i: s + Math.max(0, w[i] or 0), 0)
        if (not it.length) or (not tot):
            return ""
        r = rnd(this) * tot
        cfor let i = 0; i < it.length; i += 1:
            r -= Math.max(0, w[i] or 0)
            if r < 0:
                return out(it[i])
        return out(it[it.length - 1])
    B("rn_weighted", "random", "rep", "pick from {items|s|[\"a\",\"b\"]} with weights {w|s|[1,3]}", _cb4o7f_100)
    def _cb4o7f_101(th, a):
        t = 0
        cfor let i = 0; i < clampN(Math.floor(num(a("n"))), 0, 1000); i += 1:
            t += 1 + Math.floor(rnd(this) * Math.max(1, Math.floor(num(a("s")))))
        return t
    B("rn_dice", "random", "rep", "roll {n|n|2} dice with {s|n|6} sides", _cb4o7f_101)
    def _cb4o7f_102(th, a):
        cs = "abcdefghijklmnopqrstuvwxyz0123456789"
        s = ""
        cfor let i = 0; i < clampN(Math.floor(num(a("n"))), 0, 200); i += 1:
            s += cs[Math.floor(rnd(this) * cs.length)]
        return s
    B("rn_id", "random", "rep", "random id with {n|n|8} letters and digits", _cb4o7f_102)
    RANDOM = ["rn_seed", "rn_unseed", "--", "rn_f", "rn_int", "rn_gauss", "rn_dice", "--", "rn_chance", "rn_pick", "rn_weighted", "rn_shuffle", "rn_id"]
    # ================= Easing: smooth movement and in-between values =================
    @arrow
    def _cb4o7f_103(t):
        c = 1.70158
        return (1 + ((c + 1) * Math.pow(t - 1, 3))) + (c * Math.pow(t - 1, 2))
    @arrow
    def _cb4o7f_104(t):
        n = 7.5625
        d = 2.75
        if t < (1 / d):
            return (n * t) * t
        if t < (2 / d):
            js(r"""return n * (t -= 1.5 / d) * t + .75;""")
        if t < (2.5 / d):
            js(r"""return n * (t -= 2.25 / d) * t + .9375;""")
        js(r"""return n * (t -= 2.625 / d) * t + .984375;""")
    EASE = {"linear": lambda t: t, "ease in": lambda t: t * t, "ease out": lambda t: 1 - ((1 - t) * (1 - t)), "ease in out": lambda t: ((2 * t) * t) if (t < .5) else (1 - (Math.pow(((-2) * t) + 2, 2) / 2)), "cubic in": lambda t: (t * t) * t, "cubic out": lambda t: 1 - Math.pow(1 - t, 3), "sine in out": lambda t: (-(Math.cos(Math.PI * t) - 1)) / 2, "expo out": lambda t: 1 if (t == 1) else (1 - Math.pow(2, (-10) * t)), "back out": _cb4o7f_103, "bounce": _cb4o7f_104, "elastic": lambda t: t if ((t == 0) or (t == 1)) else ((Math.pow(2, (-10) * t) * Math.sin((((t * 10) - .75) * (2 * Math.PI)) / 3)) + 1)}
    menu("ease", Object.keys(EASE))
    ez = lambda n, t: (EASE[n] or EASE.linear)(clampN(t, 0, 1))
    @generator
    def tween(rt, th, secs, fn):
        t0 = performance.now()
        ms = Math.max(0, secs) * 1000
        if ms < 1:
            fn(1)
            return
        cfor ; ; :
            const k = Math.min(1, (performance.now() - t0) / ms)
            fn(k)
            if k >= 1:
                return
            yield from rt.tickYield(th)
            if th.dead:
                return
    B("ez_val", "easing", "rep", "ease {t|n|0.5} (0 to 1) with {f|m|ease in|ease}", lambda th, a: rn(ez(a("f"), num(a("t")))))
    B("ez_between", "easing", "rep", "value from {a|n|0} to {b|n|100} at {t|n|0.5} with {f|m|ease out|ease}", lambda th, a: rn(num(a("a")) + ((num(a("b")) - num(a("a"))) * ez(a("f"), num(a("t"))))))
    @generator
    def _cb4o7f_105(th, a):
        t = th.t
        x0 = t.x
        y0 = t.y
        x = num(a("x"))
        y = num(a("y"))
        f = a("f")
        @arrow
        def _cb4o7f_106(k):
            const e = ez(f, k)
            this.moveTo(t, x0 + ((x - x0) * e), y0 + ((y - y0) * e))
        yield from tween(this, th, num(a("s")), _cb4o7f_106)
    B("ez_glide", "easing", "stack", "glide to x: {x|n|0} y: {y|n|0} in {s|n|1} secs with {f|m|ease in out|ease}", _cb4o7f_105)
    @generator
    def _cb4o7f_107(th, a):
        t = th.t
        s0 = t.size
        n = clampN(num(a("n")), 5, 540)
        f = a("f")
        @arrow
        def _cb4o7f_108(k):
            t.size = s0 + ((n - s0) * ez(f, k))
            this._redraw = True
        yield from tween(this, th, num(a("s")), _cb4o7f_108)
    B("ez_size", "easing", "stack", "grow to {n|n|150} % in {s|n|1} secs with {f|m|back out|ease}", _cb4o7f_107)
    @generator
    def _cb4o7f_109(th, a):
        t = th.t
        d0 = t.dir
        delta = (((num(a("d")) - d0) + 540) % 360) - 180
        f = a("f")
        @arrow
        def _cb4o7f_110(k):
            t.dir = U.wrapDir(d0 + (delta * ez(f, k)))
            this._redraw = True
        yield from tween(this, th, num(a("s")), _cb4o7f_110)
    B("ez_turn", "easing", "stack", "turn to direction {d|n|180} in {s|n|1} secs with {f|m|ease in out|ease}", _cb4o7f_109)
    @generator
    def _cb4o7f_111(th, a):
        t = th.t
        t._fx = t._fx or {}
        const g0 = num(t._fx.ghost)
        g1 = 100 - clampN(num(a("n")), 0, 100)
        f = a("f")
        @arrow
        def _cb4o7f_112(k):
            t._fx.ghost = g0 + ((g1 - g0) * ez(f, k))
            this._redraw = True
        yield from tween(this, th, num(a("s")), _cb4o7f_112)
    B("ez_fade", "easing", "stack", "fade to {n|n|0} % visible in {s|n|1} secs with {f|m|linear|ease}", _cb4o7f_111)
    EASING = ["ez_val", "ez_between", "--", "ez_glide", "ez_size", "ez_turn", "ez_fade"]
    # ================= Storage: keep values between visits (saved in this browser) =================
    sk = lambda rt, k: (("tidepool_data:" + ((rt.proj and rt.proj.name) or "")) + ":") + str(k)
    @arrow
    def _cb4o7f_113(k):
        try:
            return localStorage.getItem(k)
        except Exception as e:
            return None
    @arrow
    def _cb4o7f_114(k, v):
        try:
            localStorage.setItem(k, v)
        except Exception as e:
            pass
    @arrow
    def _cb4o7f_115(k):
        try:
            localStorage.removeItem(k)
        except Exception as e:
            pass
    ls = {"get": _cb4o7f_113, "set": _cb4o7f_114, "del": _cb4o7f_115}
    @arrow
    def _cb4o7f_116(rt):
        p = ("tidepool_data:" + ((rt.proj and rt.proj.name) or "")) + ":"
        o = []
        try:
            cfor let i = 0; i < localStorage.length; i += 1:
                const k = localStorage.key(i)
                if k.startsWith(p):
                    o.push(k.slice(p.length))
        except Exception as e:
            pass
        return o
    mine = _cb4o7f_116
    def _cb4o7f_117(th, a):
        ls.set(sk(this, a("k")), str(out(a("v"))))
    B("sv_save", "storage", "stack", "save {v|s|hello} as {k|s|greeting}", _cb4o7f_117)
    def _cb4o7f_118(th, a):
        v = ls.get(sk(this, a("k")))
        return "" if (v == None) else v
    B("sv_load", "storage", "rep", "saved value of {k|s|greeting}", _cb4o7f_118)
    def _cb4o7f_119(th, a):
        v = ls.get(sk(this, a("k")))
        return a("d") if (v == None) else v
    B("sv_load_or", "storage", "rep", "saved value of {k|s|greeting} or {d|s|none}", _cb4o7f_119)
    def _cb4o7f_120(th, a):
        return ls.get(sk(this, a("k"))) != None
    B("sv_has", "storage", "bool", "{k|s|greeting} is saved?", _cb4o7f_120)
    def _cb4o7f_121(th, a):
        ls.del(sk(this, a("k")))
    B("sv_del", "storage", "stack", "forget the saved {k|s|greeting}", _cb4o7f_121)
    def _cb4o7f_122():
        return A(mine(this))
    B("sv_keys", "storage", "rep", "all saved names", _cb4o7f_122)
    def _cb4o7f_123():
        mine(this).forEach(lambda k: ls.del(sk(this, k)))
    B("sv_clear", "storage", "stack", "forget everything saved by this project", _cb4o7f_123)
    STORAGE = ["sv_save", "sv_load", "sv_load_or", "sv_has", "sv_del", "--", "sv_keys", "sv_clear"]
    # ================= Types: what kind of value is this, and conversions =================
    menu("totype", ["number", "text", "true or false", "array", "object"])
    @arrow
    def _cb4o7f_124(v):
        if (typeof(v)) == "number":
            return "number"
        if (typeof(v)) == "boolean":
            return "true or false"
        s = str(v).trim()
        if not s:
            return "empty"
        if regex("^<[^>]*>$", "").test(s) and regex("^<\\s*-?[\\d.]+\\s*,\\s*-?[\\d.]+\\s*>$", "").test(s):
            return "vector"
        if regex("^\\(.*\\)$", "").test(s) and Array.isArray(J(("[" + s.slice(1, -1)) + "]")):
            return "tuple"
        if regex("^#[0-9a-f]{6}$", "i").test(s):
            return "color"
        if (s[0] == "[") or (s[0] == "{"):
            const x = J(s)
            if Array.isArray(x):
                return "array"
            if x and ((typeof(x)) == "object"):
                return "object"
        if regex("^(true|false)$", "i").test(s):
            return "true or false"
        if U.isNumLike(s):
            return "number"
        return "text"
    kindOf = _cb4o7f_124
    @arrow
    def _cb4o7f_125(root, p):
        cur = root
        for k in str(p).split(".").filter(lambda x: x != ""):
            if (cur == None) or ((typeof(cur)) != "object"):
                return undefined
            cur = cur[Number(k) - 1] if Array.isArray(cur) else cur[k]
        return cur
    path = _cb4o7f_125
    B("ty_of", "types", "rep", "kind of value {v|s|42}", lambda th, a: kindOf(a("v")))
    @arrow
    def _cb4o7f_126(th, a):
        const k = kindOf(a("v"))
        return (k == a("t")) or ((a("t") == "text") and (k == "empty"))
    B("ty_is", "types", "bool", "{v|s|[1,2]} is a(n) {t|m|array|totype}?", _cb4o7f_126)
    @arrow
    def _cb4o7f_127(th, a):
        v = a("v")
        switch a("t"):
            case "number":
                return num(v)
            case "text":
                return str(out(v))
            case "true or false":
                return bool(v)
            case "array":
                js(r"""{ const x = J(str(v)); return Array.isArray(x) ? A(x) : A([lit(v)]); }""")
            default:
                js(r"""{ const x = J(str(v)); return x && typeof x === 'object' && !Array.isArray(x) ? A(x) : '{}'; }""")
    B("ty_conv", "types", "rep", "turn {v|s|42} into {t|m|text|totype}", _cb4o7f_127)
    B("ty_valid", "types", "bool", "{v|s|[1,2]} is valid JSON?", lambda th, a: J(str(a("v"))) != undefined)
    @arrow
    def _cb4o7f_128(th, a):
        x = J(str(a("v")))
        return str(a("v")) if (x == undefined) else JSON.stringify(x, None, 2)
    B("ty_pretty", "types", "rep", "tidy up the JSON {v|s|[1,2]}", _cb4o7f_128)
    @arrow
    def _cb4o7f_129(th, a):
        x = J(str(a("v")))
        return "" if (x == undefined) else out(path(x, a("p")))
    B("ty_path", "types", "rep", "in {v|s|[1,2]} find {p|s|1} (items are numbered from 1)", _cb4o7f_129)
    B("ty_default", "types", "rep", "{v|s|} or {d|s|0} if empty", lambda th, a: a("d") if (str(a("v")).trim() == "") else a("v"))
    B("ty_same", "types", "bool", "{a|s|[1,2]} equals {b|s|[1, 2]} (same contents)?", lambda th, a: same(a("a"), a("b")))
    TYPES = ["ty_of", "ty_is", "ty_conv", "ty_default", "--", "ty_valid", "ty_pretty", "ty_path", "ty_same"]
    # ---- register: bright tile, a darker band, and a middle color for the blocks
    add("scope", "Scope", "Block-scoped variables.", "let", "#9b5de5", "#7f43c9", "frame", "Programming", SCOPE)
    add("strings", "Strings", "Blocks for text and patterns.", "Aa", "#ff5d8f", "#e63d73", "letters", "Text", STR)
    add("mathx", "Math+", "More math blocks and statistics.", "%", "#1fd1c0", "#12a99b", "pi", "Math", MATHX)
    add("colors", "Colors", "Make, mix and measure colors.", "#", "#ff8a3d", "#e86f1f", "palette", "Graphics", COLORS)
    add("sets", "Sets", "Blocks for sets with no repeats.", "{,}", "#a3e635", "#86c71d", "combine", "Data", SETS)
    add("queues", "Queues", "Lines and piles that live in variables.", ">>", "#5b7bff", "#3f5fe0", "list", "Data", QUEUES)
    add("dates", "Dates", "Dates, times and calendars.", "31", "#e8b923", "#c79a0c", "calendar", "Time", DATES)
    add("matrices", "Matrices", "Grids of numbers with matrix math.", "[#]", "#b0bcc9", "#8e9cab", "table", "Math", MATRICES)
    add("random", "Random", "Seeded random numbers.", "?", "#e855f5", "#c83ad8", "dices", "Math", RANDOM)
    add("easing", "Easing", "Smooth glides, growth and fades.", "~", "#46b6f5", "#2a9be0", "trending-up", "Graphics", EASING)
    add("storage", "Storage", "Keep values between visits.", "[=]", "#8394a8", "#64768b", "database", "Programming", STORAGE)
    add("types", "Types", "Find out what a value is and convert it.", "T?", "#d9a066", "#bf8444", "binary", "Programming", TYPES)
    BAND = {"scope": "#5b2a9f", "strings": "#a01f52", "mathx": "#0b7a70", "colors": "#a3430f", "sets": "#4d7c0f", "queues": "#2a3d9f", "dates": "#7a5c00", "matrices": "#56626f", "random": "#86198f", "easing": "#1b6aa0", "storage": "#3f4d5e", "types": "#7a4f24"}
    @arrow
    def _cb4o7f_130(e):
        if BAND[e.id]:
            e.band = BAND[e.id]
    BL.EXTS.forEach(_cb4o7f_130)
    forin k in BL.OPS:
        if not BL.OPS[k].parts:
            BL.OPS[k].parts = BL.parseSpec(BL.OPS[k].spec)
    for e in BL.EXTS:
        for op in BL.PALETTE[e.id]:
            if BL.OPS[op]:
                BL.OPS[op].ext = e.id
_cb4o7f_1(window if ((typeof(window)) != "undefined") else globalThis)
