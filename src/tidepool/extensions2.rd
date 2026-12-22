# radix: js
# Tidepool extensions, part two: Scope, Strings, Math+, Colors, Sets, Queues, Dates, Matrices, Random, Easing, Storage and Types.
# Like the first set, values are plain text: arrays/sets/matrices are JSON text, colors are #rrggbb, dates are 2026-12-16T09:30:00.
def fn_global_4o7f(global_):
    use strict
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
    def pairs(a):
        def map_x(x):
            return x if Array.isArray(x) else [x, x]
        return a.map(map_x)
    def menu(k, a):
        def fn_2():
            return pairs(a)
        BL.MENUS[k] = fn_2
    def clampN(v, lo, hi):
        return Math.max(lo, Math.min(hi, v))
    def A(v):
        return JSON.stringify(v)
    # ================= Scope: block-scoped variables =================
    def sc(th):
        return th._scopes or (th._scopes := [Map()])
    def sfind(th, n):
        s = sc(th)
        cfor let i = s.length - 1; i >= 0; i -= 1:
            if s[i].has(n):
                return s[i]
        return None
    g0 = R.prototype._gen
    @function
    def _gen_2(th, block):
        th._scopes = None
        return g0.call(this, th, block)
    R.prototype._gen = _gen_2
    # a script starts again with a clean slate
    @function
    def b_fn_th(th, a, b):
        s = sc(th)
        s.push(Map())
        try:
            yield from this.chain(b.subs and b.subs.sub, th)
        finally:
            s.pop()
    B("scope_block", "scope", "c", "scope", b_fn_th)
    def b_fn_th_2(th, a):
        sc(th)[sc(th).length - 1].set(str(a("name")), a("v"))
    B("scope_let", "scope", "stack", "let {name|s|x} be {v|s|0} in this scope", b_fn_th_2)
    def b_fn_th_3(th, a):
        n = str(a("name"))
        m = sfind(th, n) or sc(th)[sc(th).length - 1]
        m.set(n, a("v"))
    B("scope_set", "scope", "stack", "set {name|s|x} to {v|s|0}", b_fn_th_3)
    def b_fn_th_4(th, a):
        n = str(a("name"))
        m = sfind(th, n) or sc(th)[sc(th).length - 1]
        m.set(n, num(m.get(n)) + num(a("n")))
    B("scope_change", "scope", "stack", "change {name|s|x} by {n|n|1}", b_fn_th_4)
    def b_fn_th_5(th, a):
        m = sfind(th, str(a("name")))
        if m:
            m.delete(str(a("name")))
    B("scope_forget", "scope", "stack", "forget {name|s|x}", b_fn_th_5)
    def b_fn_th_6(th, a):
        n = str(a("name"))
        m = sfind(th, n)
        return out(m.get(n)) if m else ""
    B("scope_get", "scope", "rep", "get {name|s|x}", b_fn_th_6)
    def b_fn_th_7(th, a):
        n = str(a("name"))
        m = sfind(th, n)
        return out(m.get(n)) if m else a("d")
    B("scope_get_or", "scope", "rep", "get {name|s|x} or {d|s|0} if missing", b_fn_th_7)
    def b_fn_th_8(th, a):
        return not not sfind(th, str(a("name")))
    B("scope_has", "scope", "bool", "{name|s|x} is defined?", b_fn_th_8)
    def b_fn_th_9(th):
        return sc(th).length - 1
    B("scope_depth", "scope", "rep", "scope depth", b_fn_th_9)
    def b_fn_th_10(th):
        return A([*sc(th)[sc(th).length - 1].keys()])
    B("scope_names", "scope", "rep", "names in this scope", b_fn_th_10)
    def b_fn_th_11(th):
        def flat_map_m(m):
            return [*m.keys()]
        return A([*Set(sc(th).flatMap(flat_map_m))])
    B("scope_all", "scope", "rep", "all names you can see", b_fn_th_11)
    SCOPE = ["scope_block", "--", "scope_let", "scope_set", "scope_change", "scope_forget", "--", "scope_get", "scope_get_or", "scope_has", "--", "scope_depth", "scope_names", "scope_all"]
    # ================= Strings =================
    menu("strcase", [["upper", "UPPERCASE"], ["lower", "lowercase"], ["title", "Title Case"], ["sentence", "Sentence case"], ["snake", "snake_case"], ["kebab", "kebab-case"], ["camel", "camelCase"]])
    menu("padside", ["left", "right"])
    def words(s):
        return s.replace(regex(r"([a-z0-9])([A-Z])", "g"), "$1 $2").split(regex(r"[^A-Za-z0-9]+", "")).filter(Boolean)
    def rx(p, f):
        try:
            return RegExp(str(p), f or "")
        except Exception as e:
            return None
    def b_fn_th_12(th, a):
        return [*str(a("s"))].length
    B("str_len", "strings", "rep", "length of {s|s|hello}", b_fn_th_12)
    def b_fn_th_13(th, a):
        def map_x_2(x):
            return x.toLowerCase()
        s = str(a("s"))
        w = words(s).map(map_x_2)
        switch a("how"):
            case "upper":
                return s.toUpperCase()
            case "lower":
                return s.toLowerCase()
            case "title":
                def replace_m(m):
                    return m.toUpperCase()
                return s.toLowerCase().replace(regex(r"(^|\s)\S", "g"), replace_m)
            case "sentence":
                return s.charAt(0).toUpperCase() + s.slice(1).toLowerCase()
            case "snake":
                return w.join("_")
            case "kebab":
                return w.join("-")
            default:
                def map_x_3(x, i):
                    return x.charAt(0).toUpperCase() + x.slice(1) if i else x
                return w.map(map_x_3).join("")
    B("str_case", "strings", "rep", "{s|s|hello world} as {how|m|upper|strcase}", b_fn_th_13)
    def b_fn_th_14(th, a):
        return str(a("s")).trim()
    B("str_trim", "strings", "rep", "trim spaces from {s|s|  hi  }", b_fn_th_14)
    def b_fn_th_15(th, a):
        return str(a("s")).repeat(clampN(Math.floor(num(a("n"))), 0, 1000))
    B("str_repeat", "strings", "rep", "repeat {s|s|ab} {n|n|3} times", b_fn_th_15)
    def b_fn_th_16(th, a):
        return [*str(a("s"))].reverse().join("")
    B("str_rev", "strings", "rep", "reverse {s|s|hello}", b_fn_th_16)
    def b_fn_th_17(th, a):
        return str(a("s")).startsWith(str(a("p")))
    B("str_starts", "strings", "bool", "{s|s|hello} starts with {p|s|he}?", b_fn_th_17)
    def b_fn_th_18(th, a):
        return str(a("s")).endsWith(str(a("p")))
    B("str_ends", "strings", "bool", "{s|s|hello} ends with {p|s|lo}?", b_fn_th_18)
    def b_fn_th_19(th, a):
        return str(a("s")).indexOf(str(a("p"))) + 1
    B("str_find", "strings", "rep", "position of {p|s|l} in {s|s|hello}", b_fn_th_19)
    def b_fn_th_20(th, a):
        return [*str(a("s"))].slice(Math.max(0, num(a("from")) - 1), Math.max(0, num(a("to")))).join("")
    B("str_sub", "strings", "rep", "letters {from|n|2} to {to|n|4} of {s|s|hello}", b_fn_th_20)
    def b_fn_th_21(th, a):
        return str(a("s")).split(str(a("a"))).join(str(a("b")))
    B("str_replace", "strings", "rep", "in {s|s|banana} replace every {a|s|a} with {b|s|o}", b_fn_th_21)
    def b_fn_th_22(th, a):
        s = str(a("s"))
        n = clampN(num(a("n")), 0, 1000)
        c = str(a("c")) or " "
        return s.padEnd(n, c) if a("side") == "right" else s.padStart(n, c)
    B("str_pad", "strings", "rep", "pad {s|s|7} on the {side|m|left|padside} to {n|n|3} letters with {c|s|0}", b_fn_th_22)
    def b_fn_th_23(th, a):
        p = str(a("p"))
        return str(a("s")).split(p).length - 1 if p else 0
    B("str_count", "strings", "rep", "how many times {p|s|a} is in {s|s|banana}", b_fn_th_23)
    def b_fn_th_24(th, a):
        t = str(a("s")).toLowerCase().replace(regex(r"[^a-z0-9]", "g"), "")
        return not not t and t == [*t].reverse().join("")
    B("str_palin", "strings", "bool", "{s|s|Level} is a palindrome?", b_fn_th_24)
    def b_fn_th_25(th, a):
        return str(a("s")).codePointAt(0) or 0
    B("str_code", "strings", "rep", "code of the first letter of {s|s|A}", b_fn_th_25)
    def b_fn_th_26(th, a):
        try:
            return String.fromCodePoint(clampN(Math.floor(num(a("n"))), 0, 0x10ffff))
        except Exception as e:
            return ""
    B("str_from", "strings", "rep", "letter with code {n|n|65}", b_fn_th_26)
    def b_fn_th_27(th, a):
        return str(a("s")).split(regex(r"\s+", "")).filter(Boolean).length
    B("str_words", "strings", "rep", "number of words in {s|s|one two three}", b_fn_th_27)
    def b_fn_th_28(th, a):
        return str(a("s")).toLowerCase().normalize("NFKD").replace(regex(r"[^\w\s-]", "g"), "").trim().replace(regex(r"[\s_-]+", "g"), "-")
    B("str_slug", "strings", "rep", "make {s|s|Hello World!} safe for a link", b_fn_th_28)
    def b_fn_th_29(th, a):
        return num(a("n")).toFixed(clampN(Math.floor(num(a("d"))), 0, 20))
    B("str_fmt", "strings", "rep", "show {n|n|3.14159} with {d|n|2} decimals", b_fn_th_29)
    def b_fn_th_30(th, a):
        return num(a("n")).toLocaleString("en-US")
    B("str_commas", "strings", "rep", "show {n|n|1234567} with commas", b_fn_th_30)
    def b_fn_th_31(th, a):
        return not str(a("s")).trim()
    B("str_blank", "strings", "bool", "{s|s|} is blank?", b_fn_th_31)
    def b_fn_th_32(th, a):
        r = rx(a("p"))
        return not not r and r.test(str(a("s")))
    B("str_match", "strings", "bool", "{s|s|abc123} matches pattern {p|s|[0-9]+}?", b_fn_th_32)
    def b_fn_th_33(th, a):
        r = rx(a("p"))
        m = r and r.exec(str(a("s")))
        return m[0] if m else ""
    B("str_extract", "strings", "rep", "first part of {s|s|abc123} matching {p|s|[0-9]+}", b_fn_th_33)
    def b_fn_th_34(th, a):
        r = rx(a("p"), "g")
        return str(a("s")).replace(r, str(a("b"))) if r else str(a("s"))
    B("str_rxrep", "strings", "rep", "in {s|s|a1b22} replace pattern {p|s|[0-9]+} with {b|s|#}", b_fn_th_34)
    def b_fn_th_35(th, a):
        r = rx(a("p"), "g")
        return A((str(a("s")).match(r) or []).map(lit) if r else [])
    B("str_all", "strings", "rep", "all parts of {s|s|a1b22} matching {p|s|[0-9]+}", b_fn_th_35)
    STR = ["str_len", "str_case", "str_trim", "str_repeat", "str_rev", "str_pad", "--", "str_starts", "str_ends", "str_find", "str_sub", "str_count", "str_words", "--", "str_replace", "str_blank", "str_palin", "--", "str_code", "str_from", "str_slug", "str_fmt", "str_commas", "--", "str_match", "str_extract", "str_all", "str_rxrep"]
    # ================= Math+ =================
    menu("aggop", ["sum", "average", "median", "smallest", "largest", "product", "spread"])
    menu("mconst", [["pi", "π"], ["tau", "τ (2π)"], ["e", "e"], ["phi", "φ (golden ratio)"], ["sqrt2", "√2"]])
    menu("bitop", ["and", "or", "xor", "shift left", "shift right"])
    def nums(v):
        return arr(v).map(num)
    def b_fn_th_36(th, a):
        return clampN(num(a("v")), Math.min(num(a("lo")), num(a("hi"))), Math.max(num(a("lo")), num(a("hi"))))
    B("mx_clamp", "mathx", "rep", "keep {v|n|15} between {lo|n|0} and {hi|n|10}", b_fn_th_36)
    def b_fn_th_37(th, a):
        return num(a("a")) + (num(a("b")) - num(a("a"))) * num(a("t"))
    B("mx_lerp", "mathx", "rep", "blend {a|n|0} to {b|n|100} at {t|n|0.25}", b_fn_th_37)
    def b_fn_th_38(th, a):
        d = num(a("b")) - num(a("a"))
        return num(a("c")) + (num(a("v")) - num(a("a"))) / d * (num(a("d")) - num(a("c"))) if d else num(a("c"))
    B("mx_remap", "mathx", "rep", "map {v|n|5} from {a|n|0} - {b|n|10} to {c|n|0} - {d|n|100}", b_fn_th_38)
    def b_fn_th_39(th, a):
        lo = num(a("lo"))
        w = num(a("hi")) - lo
        return lo + ((num(a("v")) - lo) % w + w) % w if w else lo
    B("mx_wrap", "mathx", "rep", "wrap {v|n|370} into {lo|n|0} to {hi|n|360}", b_fn_th_39)
    def b_fn_th_40(th, a):
        t = clampN(num(a("t")), 0, 1)
        return t * t * (3 - 2 * t)
    B("mx_smooth", "mathx", "rep", "smoothstep of {t|n|0.5}", b_fn_th_40)
    def b_fn_th_41(th, a):
        return Math.sign(num(a("n")))
    B("mx_sign", "mathx", "rep", "sign of {n|n|-5}", b_fn_th_41)
    def b_fn_th_42(th, a):
        const k = Math.pow(10, clampN(Math.floor(num(a("d"))), 0, 15))
        return Math.round(num(a("n")) * k) / k
    B("mx_round", "mathx", "rep", "round {n|n|3.14159} to {d|n|2} decimals", b_fn_th_42)
    def b_fn_th_43(th, a):
        return rn(Math.log(num(a("n"))) / Math.log(num(a("b"))))
    B("mx_log", "mathx", "rep", "log base {b|n|2} of {n|n|8}", b_fn_th_43)
    def b_fn_th_44(th, a):
        return rn(Math.hypot(num(a("x2")) - num(a("x1")), num(a("y2")) - num(a("y1"))))
    B("mx_hypot", "mathx", "rep", "distance from x: {x1|n|0} y: {y1|n|0} to x: {x2|n|3} y: {y2|n|4}", b_fn_th_44)
    def b_fn_th_45(th, a):
        return rn(U.wrapDir(90 - Math.atan2(num(a("y2")) - num(a("y1")), num(a("x2")) - num(a("x1"))) * 180 / Math.PI))
    B("mx_angle", "mathx", "rep", "direction from x: {x1|n|0} y: {y1|n|0} to x: {x2|n|3} y: {y2|n|4}", b_fn_th_45)
    def b_fn_th_46(th, a):
        return {"pi": Math.PI, "tau": Math.PI * 2, "e": Math.E, "phi": (1 + Math.sqrt(5)) / 2, "sqrt2": Math.SQRT2}[a("c")] or 0
    B("mx_const", "mathx", "rep", "{c|m|pi|mconst}", b_fn_th_46)
    def b_fn_th_47(th, a):
        x = Math.abs(Math.floor(num(a("a"))))
        y = Math.abs(Math.floor(num(a("b"))))
        while y:
            x, y = [y, x % y]
        return x
    B("mx_gcd", "mathx", "rep", "greatest common divisor of {a|n|12} and {b|n|18}", b_fn_th_47)
    def b_fn_th_48(th, a):
        x = Math.abs(Math.floor(num(a("a"))))
        y = Math.abs(Math.floor(num(a("b"))))
        p = x * y
        while y:
            x, y = [y, x % y]
        return p / x if x else 0
    B("mx_lcm", "mathx", "rep", "least common multiple of {a|n|4} and {b|n|6}", b_fn_th_48)
    def b_fn_th_49(th, a):
        n = Math.floor(num(a("n")))
        if n < 0:
            return 0
        r = 1
        cfor let i = 2; i <= Math.min(n, 170); i += 1:
            r *= i
        return Infinity if n > 170 else r
    B("mx_fact", "mathx", "rep", "{n|n|5} factorial", b_fn_th_49)
    def b_fn_th_50(th, a):
        n = clampN(Math.floor(num(a("n"))), 0, 1400)
        x = 0
        y = 1
        for i in range(n):
            x, y = [y, x + y]
        return x
    B("mx_fib", "mathx", "rep", "fibonacci number {n|n|10}", b_fn_th_50)
    def b_fn_th_51(th, a):
        n = Math.floor(num(a("n")))
        if n < 2:
            return False
        cfor let i = 2; i * i <= n; i += 1:
            if n % i == 0:
                return False
        return True
    B("mx_prime", "mathx", "bool", "{n|n|17} is prime?", b_fn_th_51)
    def b_fn_th_52(th, a):
        return Math.floor(num(a("n"))) % 2 == 0
    B("mx_even", "mathx", "bool", "{n|n|4} is even?", b_fn_th_52)
    def b_fn_th_53(th, a):
        def reduce_s(s, d):
            return s + Number(d)
        return [*String(Math.abs(Math.floor(num(a("n")))))].reduce(reduce_s, 0)
    B("mx_digits", "mathx", "rep", "sum of the digits of {n|n|1234}", b_fn_th_53)
    def b_fn_th_54(th, a):
        n = Math.floor(num(a("n")))
        const k = Math.floor(num(a("k")))
        if k < 0 or k > n:
            return 0
        r = 1
        cfor let i = 1; i <= Math.min(k, n - k); i += 1:
            r = r * (n - i + 1) / i
        return Math.round(r)
    B("mx_choose", "mathx", "rep", "{n|n|5} choose {k|n|2}", b_fn_th_54)
    def b_fn_th_55(th, a):
        l = nums(a("arr"))
        if not l.length:
            return 0
        switch a("op"):
            case "sum":
                def reduce_s_2(s, x):
                    return s + x
                return l.reduce(reduce_s_2, 0)
            case "average":
                def reduce_s_3(s, x):
                    return s + x
                return rn(l.reduce(reduce_s_3, 0) / l.length)
            case "median":
                block:
                    def compare_x(x, y):
                        return x - y
                    s = l.slice().sort(compare_x)
                    m = s.length >> 1
                    return s[m] if s.length % 2 else (s[m - 1] + s[m]) / 2
            case "smallest":
                return Math.min(*l)
            case "largest":
                return Math.max(*l)
            case "product":
                def reduce_s_4(s, x):
                    return s * x
                return l.reduce(reduce_s_4, 1)
            default:
                return Math.max(*l) - Math.min(*l)
    B("mx_agg", "mathx", "rep", "{op|m|sum|aggop} of the numbers in {arr|s|[1,2,3,4]}", b_fn_th_55)
    def b_fn_th_56(th, a):
        return Math.floor(num(a("n"))).toString(clampN(Math.floor(num(a("b"))), 2, 36))
    B("mx_base", "mathx", "rep", "write {n|n|255} in base {b|n|2}", b_fn_th_56)
    def b_fn_th_57(th, a):
        v = parseInt(str(a("s")), clampN(Math.floor(num(a("b"))), 2, 36))
        return 0 if v != v else v
    B("mx_frombase", "mathx", "rep", "read {s|s|ff} in base {b|n|16}", b_fn_th_57)
    def b_fn_th_58(th, a):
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
    B("mx_bit", "mathx", "rep", "{a|n|12} {op|m|and|bitop} {b|n|10}", b_fn_th_58)
    def b_fn_th_59(th, a):
        return rn(num(a("a")) / num(a("b")) * 100) if num(a("b")) else 0
    B("mx_pct", "mathx", "rep", "{a|n|25} is what percent of {b|n|200}", b_fn_th_59)
    MATHX = ["mx_const", "--", "mx_clamp", "mx_lerp", "mx_remap", "mx_wrap", "mx_smooth", "mx_sign", "mx_round", "mx_pct", "--", "mx_log", "mx_hypot", "mx_angle", "--", "mx_gcd", "mx_lcm", "mx_fact", "mx_fib", "mx_choose", "mx_prime", "mx_even", "mx_digits", "--", "mx_agg", "--", "mx_base", "mx_frombase", "mx_bit"]
    # ================= Colors =================
    NAMED = {"red": "#e53935", "orange": "#fb8c00", "yellow": "#fdd835", "lime": "#7cb342", "green": "#43a047", "teal": "#00897b", "cyan": "#00acc1", "blue": "#1e88e5", "navy": "#283593", "purple": "#8e24aa", "pink": "#ec407a", "brown": "#6d4c41", "white": "#ffffff", "gray": "#9e9e9e", "black": "#000000"}
    menu("colname", Object.keys(NAMED))
    menu("cpart", ["red", "green", "blue", "hue", "saturation", "lightness", "brightness"])
    menu("cshade", ["lightened", "darkened", "more vivid", "less vivid"])
    def rgbOf(v):
        t = str(v).trim().toLowerCase()
        if NAMED[t]:
            t = NAMED[t]
        m = regex(r"^#?([0-9a-f]{6}|[0-9a-f]{3})(?![0-9a-f])", "").exec(t)
        if not m:
            return [0, 0, 0]
        h = m[1]
        if h.length == 3:
            h = h.replace(regex(r".", "g"), "$&$&")
        n = parseInt(h, 16)
        return [n >> 16 & 255, n >> 8 & 255, n & 255]
    def hexOf(r, g, b):
        def map_x_4(x):
            return clampN(Math.round(x), 0, 255).toString(16).padStart(2, "0")
        return "#" + [r, g, b].map(map_x_4).join("")
    def toHsl(r, g, b):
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
            s = d / (2 - mx - mn) if l > .5 else d / (mx + mn)
            h = (g - b) / d + (6 if g < b else 0) if mx == r else ((b - r) / d + 2 if mx == g else (r - g) / d + 4)
            h *= 60
        return [h, s * 100, l * 100]
    def fromHsl(h, s, l):
        h = (h % 360 + 360) % 360
        s = clampN(s, 0, 100) / 100
        l = clampN(l, 0, 100) / 100
        def fn_n(n):
            return (n + h / 30) % 12
        const k = fn_n
        def f(n):
            return l - s * Math.min(l, 1 - l) * Math.max(-1, Math.min(k(n) - 3, 9 - k(n), 1))
        return hexOf(f(0) * 255, f(8) * 255, f(4) * 255)
    def lumOf(c):
        return (0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2]) / 255
    def b_fn_th_60(th, a):
        return hexOf(num(a("r")), num(a("g")), num(a("b")))
    B("col_rgb", "colors", "rep", "color red {r|n|255} green {g|n|120} blue {b|n|0}", b_fn_th_60)
    def b_fn_th_61(th, a):
        return fromHsl(num(a("h")), num(a("s")), num(a("l")))
    B("col_hsl", "colors", "rep", "color hue {h|n|200} saturation {s|n|80} lightness {l|n|50}", b_fn_th_61)
    def b_fn_th_62(th, a):
        return NAMED[a("n")] or "#000000"
    B("col_named", "colors", "rep", "{n|m|red|colname} color", b_fn_th_62)
    def b_fn_th_63(th, a):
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
    B("col_part", "colors", "rep", "{p|m|red|cpart} of {c|c|#ff7a45}", b_fn_th_63)
    def b_fn_th_64(th, a):
        x = rgbOf(a("a"))
        y = rgbOf(a("b"))
        t = clampN(num(a("t")) / 100, 0, 1)
        return hexOf(x[0] + (y[0] - x[0]) * t, x[1] + (y[1] - x[1]) * t, x[2] + (y[2] - x[2]) * t)
    B("col_mix", "colors", "rep", "mix {a|c|#ff0000} with {b|c|#0000ff} {t|n|50} % toward the second", b_fn_th_64)
    def b_fn_th_65(th, a):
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
    B("col_shade", "colors", "rep", "{c|c|#1e88e5} {how|m|lightened|cshade} by {n|n|20} %", b_fn_th_65)
    def b_fn_th_66(th, a):
        c = rgbOf(a("c"))
        return hexOf(255 - c[0], 255 - c[1], 255 - c[2])
    B("col_inv", "colors", "rep", "invert {c|c|#1e88e5}", b_fn_th_66)
    def b_fn_th_67(th, a):
        c = rgbOf(a("c"))
        h = toHsl(c[0], c[1], c[2])
        return fromHsl(h[0] + 180, h[1], h[2])
    B("col_comp", "colors", "rep", "opposite of {c|c|#1e88e5} on the color wheel", b_fn_th_67)
    def b_fn_th_68(th, a):
        c = rgbOf(a("c"))
        y = lumOf(c) * 255
        return hexOf(y, y, y)
    B("col_gray", "colors", "rep", "gray version of {c|c|#1e88e5}", b_fn_th_68)
    def b_fn_th_69(th, a):
        return "#000000" if lumOf(rgbOf(a("c"))) > 0.55 else "#ffffff"
    B("col_text", "colors", "rep", "readable text color for {c|c|#1e88e5}", b_fn_th_69)
    def b_fn_th_70(th, a):
        return lumOf(rgbOf(a("c"))) < 0.5
    B("col_dark", "colors", "bool", "{c|c|#1e88e5} is dark?", b_fn_th_70)
    def b_fn_th_71(th, a):
        x = rgbOf(a("a"))
        y = rgbOf(a("b"))
        return Math.round(Math.hypot(x[0] - y[0], x[1] - y[1], x[2] - y[2]) / 4.42)
    B("col_dist", "colors", "rep", "difference between {a|c|#ff0000} and {b|c|#ff8800}", b_fn_th_71)
    def b_fn():
        return fromHsl(Math.random() * 360, 60 + Math.random() * 30, 45 + Math.random() * 15)
    B("col_rand", "colors", "rep", "random color", b_fn)
    def b_fn_th_72(th, a):
        x = rgbOf(a("a"))
        y = rgbOf(a("b"))
        n = Math.max(2, Math.floor(num(a("n"))))
        t = clampN((num(a("i")) - 1) / (n - 1), 0, 1)
        return hexOf(x[0] + (y[0] - x[0]) * t, x[1] + (y[1] - x[1]) * t, x[2] + (y[2] - x[2]) * t)
    B("col_ramp", "colors", "rep", "color {i|n|2} of {n|n|5} from {a|c|#ff0000} to {b|c|#0000ff}", b_fn_th_72)
    @function
    def b_fn_th_73(th, a):
        p = this.pen
        p.save()
        p.fillStyle = hexOf(*rgbOf(a("c")))
        p.fillRect(0, 0, R.W, R.H)
        p.restore()
        this._redraw = True
    B("col_bg", "colors", "stack", "paint the whole stage {c|c|#e0f7ff} (on the pen layer)", b_fn_th_73)
    COLORS = ["col_named", "col_rgb", "col_hsl", "col_rand", "col_ramp", "--", "col_part", "col_mix", "col_shade", "col_inv", "col_comp", "col_gray", "--", "col_text", "col_dark", "col_dist", "--", "col_bg"]
    # ================= Sets =================
    def uniq(l):
        seen = Set()
        o = []
        def each_x(x):
            const k = JSON.stringify(x)
            if not seen.has(k):
                seen.add(k)
                o.push(x)
        l.forEach(each_x)
        return o
    def sset(v):
        return uniq(arr(v))
    def has(l, x):
        def any_y(y):
            return JSON.stringify(y) == JSON.stringify(x)
        return l.some(any_y)
    def b_fn_2():
        return "[]"
    B("set_empty", "sets", "rep", "empty set", b_fn_2)
    def b_fn_th_74(th, a):
        return A(sset(a("arr")))
    B("set_of", "sets", "rep", "set from the array {arr|s|[1,2,2,3]}", b_fn_th_74)
    def b_fn_th_75(th, a):
        return A(uniq(sset(a("s")).concat([lit(a("x"))])))
    B("set_add", "sets", "rep", "{s|s|[1,2]} with {x|s|3} added", b_fn_th_75)
    def b_fn_th_76(th, a):
        x = lit(a("x"))
        def keep_y(y):
            return JSON.stringify(y) != JSON.stringify(x)
        return A(sset(a("s")).filter(keep_y))
    B("set_del", "sets", "rep", "{s|s|[1,2]} without {x|s|2}", b_fn_th_76)
    def b_fn_th_77(th, a):
        return has(sset(a("s")), lit(a("x")))
    B("set_has", "sets", "bool", "{s|s|[1,2]} has {x|s|2}?", b_fn_th_77)
    def b_fn_th_78(th, a):
        return sset(a("s")).length
    B("set_size", "sets", "rep", "size of set {s|s|[1,2]}", b_fn_th_78)
    def b_fn_th_79(th, a):
        return A(uniq(sset(a("a")).concat(sset(a("b")))))
    B("set_union", "sets", "rep", "{a|s|[1,2]} union {b|s|[2,3]}", b_fn_th_79)
    def b_fn_th_80(th, a):
        y = sset(a("b"))
        def keep_x(x):
            return has(y, x)
        return A(sset(a("a")).filter(keep_x))
    B("set_inter", "sets", "rep", "{a|s|[1,2]} intersect {b|s|[2,3]}", b_fn_th_80)
    def b_fn_th_81(th, a):
        y = sset(a("b"))
        def keep_x_2(x):
            return not has(y, x)
        return A(sset(a("a")).filter(keep_x_2))
    B("set_diff", "sets", "rep", "{a|s|[1,2]} minus {b|s|[2,3]}", b_fn_th_81)
    def b_fn_th_82(th, a):
        x = sset(a("a"))
        y = sset(a("b"))
        def keep_v(v):
            return not has(y, v)
        def keep_v_2(v):
            return not has(x, v)
        return A(x.filter(keep_v).concat(y.filter(keep_v_2)))
    B("set_xor", "sets", "rep", "in only one of {a|s|[1,2]} and {b|s|[2,3]}", b_fn_th_82)
    def b_fn_th_83(th, a):
        y = sset(a("b"))
        def all_x(x):
            return has(y, x)
        return sset(a("a")).every(all_x)
    B("set_sub", "sets", "bool", "{a|s|[1]} is inside {b|s|[1,2]}?", b_fn_th_83)
    def b_fn_th_84(th, a):
        x = sset(a("a"))
        y = sset(a("b"))
        def all_v(v):
            return has(y, v)
        return x.length == y.length and x.every(all_v)
    B("set_eq", "sets", "bool", "{a|s|[1,2]} has the same items as {b|s|[2,1]}?", b_fn_th_84)
    @function
    def b_fn_th_85(th, a):
        setV(this, th, a("var"), A(uniq(sset(getV(this, th, a("var"))).concat([lit(a("x"))]))))
    B("set_add_var", "sets", "stack", "add {x|s|3} to the set in {var|v}", b_fn_th_85)
    @function
    def b_fn_th_86(th, a):
        x = lit(a("x"))
        def keep_y_2(y):
            return JSON.stringify(y) != JSON.stringify(x)
        setV(this, th, a("var"), A(sset(getV(this, th, a("var"))).filter(keep_y_2)))
    B("set_del_var", "sets", "stack", "remove {x|s|3} from the set in {var|v}", b_fn_th_86)
    SETS = ["set_empty", "set_of", "--", "set_add", "set_del", "set_has", "set_size", "--", "set_union", "set_inter", "set_diff", "set_xor", "set_sub", "set_eq", "--", "set_add_var", "set_del_var"]
    # ================= Queues and stacks (they live in variables) =================
    def qv(rt, th, n):
        return arr(getV(rt, th, n))
    def qs(rt, th, n, l):
        return setV(rt, th, n, A(l))
    @function
    def b_fn_th_87(th, a):
        qs(this, th, a("var"), [])
    B("q_new", "queues", "stack", "make {var|v} an empty line", b_fn_th_87)
    @function
    def b_fn_th_88(th, a):
        l = qv(this, th, a("var"))
        l.push(lit(a("x")))
        qs(this, th, a("var"), l)
    B("q_in", "queues", "stack", "add {x|s|thing} to the back of the line in {var|v}", b_fn_th_88)
    @function
    def b_fn_th_89(th, a):
        l = qv(this, th, a("var"))
        l.unshift(lit(a("x")))
        qs(this, th, a("var"), l)
    B("q_cut", "queues", "stack", "add {x|s|thing} to the front of the line in {var|v}", b_fn_th_89)
    @function
    def b_fn_th_90(th, a):
        l = qv(this, th, a("var"))
        if not l.length:
            return ""
        x = l.shift()
        qs(this, th, a("var"), l)
        return out(x)
    B("q_out", "queues", "rep", "take from the front of the line in {var|v}", b_fn_th_90)
    @function
    def b_fn_th_91(th, a):
        l = qv(this, th, a("var"))
        if not l.length:
            return ""
        x = l.pop()
        qs(this, th, a("var"), l)
        return out(x)
    B("q_back", "queues", "rep", "take from the back of the line in {var|v}", b_fn_th_91)
    @function
    def b_fn_th_92(th, a):
        l = qv(this, th, a("var"))
        return out(l[0]) if l.length else ""
    B("q_peek", "queues", "rep", "who is at the front of the line in {var|v}", b_fn_th_92)
    @function
    def b_fn_th_93(th, a):
        l = qv(this, th, a("var"))
        if l.length:
            l.push(l.shift())
        qs(this, th, a("var"), l)
    B("q_rot", "queues", "stack", "send the front of the line in {var|v} to the back", b_fn_th_93)
    @function
    def b_fn_th_94(th, a):
        return qv(this, th, a("var")).length
    B("q_size", "queues", "rep", "length of the line in {var|v}", b_fn_th_94)
    @function
    def b_fn_th_95(th, a):
        return qv(this, th, a("var")).length == 0
    B("q_empty", "queues", "bool", "line in {var|v} is empty?", b_fn_th_95)
    @function
    def b_fn_th_96(th, a):
        l = qv(this, th, a("var"))
        l.push(lit(a("x")))
        qs(this, th, a("var"), l)
    B("stk_push", "queues", "stack", "push {x|s|thing} onto the pile in {var|v}", b_fn_th_96)
    @function
    def b_fn_th_97(th, a):
        l = qv(this, th, a("var"))
        if not l.length:
            return ""
        x = l.pop()
        qs(this, th, a("var"), l)
        return out(x)
    B("stk_pop", "queues", "rep", "pop the top of the pile in {var|v}", b_fn_th_97)
    @function
    def b_fn_th_98(th, a):
        l = qv(this, th, a("var"))
        return out(l[l.length - 1]) if l.length else ""
    B("stk_top", "queues", "rep", "top of the pile in {var|v}", b_fn_th_98)
    QUEUES = ["q_new", "q_in", "q_cut", "q_out", "q_back", "q_peek", "q_rot", "q_size", "q_empty", "--", "stk_push", "stk_pop", "stk_top"]
    # ================= Dates (local time, written 2026-12-16T09:30:00) =================
    menu("dunit", ["seconds", "minutes", "hours", "days", "weeks", "months", "years"])
    menu("dpart", ["year", "month", "day", "hour", "minute", "second", "weekday", "day of the year"])
    def p2(n):
        return String(n).padStart(2, "0")
    def dstr(d):
        return d.getFullYear() + "-" + p2(d.getMonth() + 1) + "-" + p2(d.getDate()) + "T" + p2(d.getHours()) + ":" + p2(d.getMinutes()) + ":" + p2(d.getSeconds())
    def dget(v):
        s = str(v).trim()
        d = Date(s + "T00:00:00" if regex(r"^\d{4}-\d{2}-\d{2}$", "").test(s) else s)
        return None if isNaN(d) else d
    DAYS = ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]
    MONTHS = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"]
    def b_fn_3():
        return dstr(Date())
    B("dt_now", "dates", "rep", "right now", b_fn_3)
    def b_fn_th_99(th, a):
        return dstr(Date(num(a("y")), num(a("m")) - 1, num(a("d"))))
    B("dt_new", "dates", "rep", "date year {y|n|2026} month {m|n|12} day {d|n|16}", b_fn_th_99)
    def b_fn_th_100(th, a):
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
                return Math.round((d - Date(d.getFullYear(), 0, 0)) / 864e5)
    B("dt_part", "dates", "rep", "{p|m|year|dpart} of {d|s|2026-12-16T09:30:00}", b_fn_th_100)
    def b_fn_th_101(th, a):
        return MONTHS[((Math.floor(num(a("m"))) - 1) % 12 + 12) % 12]
    B("dt_month_name", "dates", "rep", "name of month {m|n|12}", b_fn_th_101)
    def b_fn_th_102(th, a):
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
                d.setDate(d.getDate() + 7 * n)
                break
            case "months":
                d.setMonth(d.getMonth() + n)
                break
            default:
                d.setFullYear(d.getFullYear() + n)
        return dstr(d)
    B("dt_add", "dates", "rep", "add {n|n|1} {u|m|days|dunit} to {d|s|2026-12-16T09:30:00}", b_fn_th_102)
    def b_fn_th_103(th, a):
        x = dget(a("a"))
        y = dget(a("b"))
        if not x or not y:
            return 0
        ms = y - x
        const k = {"seconds": 1e3, "minutes": 6e4, "hours": 36e5, "days": 864e5, "weeks": 6048e5, "months": 2629800000, "years": 31557600000}[a("u")] or 864e5
        return Math.trunc(ms / k)
    B("dt_between", "dates", "rep", "{u|m|days|dunit} from {a|s|2026-12-16} to {b|s|2026-12-25}", b_fn_th_103)
    def b_fn_th_104(th, a):
        d = dget(a("d"))
        if not d:
            return ""
        def replace_t(t):
            return {"YYYY": d.getFullYear(), "MMMM": MONTHS[d.getMonth()], "MMM": MONTHS[d.getMonth()].slice(0, 3), "MM": p2(d.getMonth() + 1), "DDDD": DAYS[d.getDay()], "DDD": DAYS[d.getDay()].slice(0, 3), "DD": p2(d.getDate()), "HH": p2(d.getHours()), "mm": p2(d.getMinutes()), "ss": p2(d.getSeconds())}[t]
        return str(a("f")).replace(regex(r"YYYY|MMMM|MMM|MM|DDDD|DDD|DD|HH|mm|ss", "g"), replace_t)
    B("dt_fmt", "dates", "rep", "write {d|s|2026-12-16T09:30:00} as {f|s|DD/MM/YYYY HH:mm}", b_fn_th_104)
    def b_fn_th_105(th, a):
        d = dget(a("d"))
        return Math.floor(d / 1000) if d else 0
    B("dt_ts", "dates", "rep", "seconds since 1970 for {d|s|2026-12-16T09:30:00}", b_fn_th_105)
    def b_fn_th_106(th, a):
        return dstr(Date(num(a("n")) * 1000))
    B("dt_from_ts", "dates", "rep", "date for {n|n|1800000000} seconds since 1970", b_fn_th_106)
    def b_fn_th_107(th, a):
        y = Math.floor(num(a("y")))
        return y % 4 == 0 and y % 100 != 0 or y % 400 == 0
    B("dt_leap", "dates", "bool", "{y|n|2028} is a leap year?", b_fn_th_107)
    def b_fn_th_108(th, a):
        return Date(Math.floor(num(a("y"))), Math.floor(num(a("m"))), 0).getDate()
    B("dt_dim", "dates", "rep", "days in month {m|n|2} of {y|n|2028}", b_fn_th_108)
    def b_fn_th_109(th, a):
        x = dget(a("a"))
        y = dget(a("b"))
        return not not x and not not y and x < y
    B("dt_before", "dates", "bool", "{a|s|2026-12-16} is before {b|s|2026-12-25}?", b_fn_th_109)
    def b_fn_th_110(th, a):
        return not not dget(a("d"))
    B("dt_valid", "dates", "bool", "{d|s|2026-12-16} is a real date?", b_fn_th_110)
    DATES = ["dt_now", "dt_new", "dt_part", "dt_month_name", "--", "dt_add", "dt_between", "dt_before", "--", "dt_fmt", "dt_ts", "dt_from_ts", "--", "dt_leap", "dt_dim", "dt_valid"]
    # ================= Matrices (JSON rows, like [[1,2],[3,4]]) =================
    def mat(v):
        m = arr(v)
        def map_r(r):
            return r.map(num)
        return m.map(map_r) if m.every(Array.isArray) else []
    def dims(m):
        return [m.length, m[0].length if m.length else 0]
    def mmul(x, y):
        def map_r_2(r):
            def map_2(_, j):
                def reduce_s_5(s, v, k):
                    return s + v * y[k][j]
                return rn(r.reduce(reduce_s_5, 0))
            return y[0].map(map_2)
        return x.map(map_r_2) if dims(x)[1] == dims(y)[0] else []
    def det(m):
        n = m.length
        def any_r(r):
            return r.length != n
        if not n or m.some(any_r):
            return 0
        def map_r_3(r):
            return r.slice()
        a = m.map(map_r_3)
        d = 1
        for i in range(n):
            p = i
            for r in range(i + 1, n):
                if Math.abs(a[r][i]) > Math.abs(a[p][i]):
                    p = r
            if Math.abs(a[p][i]) < 1e-12:
                return 0
            if p != i:
                js(r"""[a[p], a[i]] = [a[i], a[p]];""")
                d = -d
            d *= a[i][i]
            for r in range(i + 1, n):
                f = a[r][i] / a[i][i]
                for c in range(i, n):
                    a[r][c] -= f * a[i][c]
        return rn(d)
    def inverse(m):
        n = m.length
        def any_r_2(r):
            return r.length != n
        if not n or m.some(any_r_2):
            return []
        def map_r_4(r, i):
            def from_fn(_, j):
                return 1 if i == j else 0
            return r.concat(Array.from({"length": n}, from_fn))
        a = m.map(map_r_4)
        for i in range(n):
            p = i
            for r in range(i + 1, n):
                if Math.abs(a[r][i]) > Math.abs(a[p][i]):
                    p = r
            if Math.abs(a[p][i]) < 1e-12:
                return []
            js(r"""[a[p], a[i]] = [a[i], a[p]];""")
            d = a[i][i]
            cfor let c = 0; c < 2 * n; c += 1:
                a[i][c] /= d
            for r in range(n):
                if r != i:
                    f = a[r][i]
                    cfor let c = 0; c < 2 * n; c += 1:
                        a[r][c] -= f * a[i][c]
        def map_r_5(r):
            return r.slice(n).map(rn)
        return a.map(map_r_5)
    def b_fn_th_111(th, a):
        n = clampN(Math.floor(num(a("n"))), 1, 60)
        def from_fn_2(_, i):
            def from_fn_3(_, j):
                return 1 if i == j else 0
            return Array.from({"length": n}, from_fn_3)
        return A(Array.from({"length": n}, from_fn_2))
    B("mt_id", "matrices", "rep", "identity matrix of size {n|n|3}", b_fn_th_111)
    def b_fn_th_112(th, a):
        def from_fn_4():
            return Array(clampN(Math.floor(num(a("c"))), 1, 60)).fill(num(a("v")))
        return A(Array.from({"length": clampN(Math.floor(num(a("r"))), 1, 60)}, from_fn_4))
    B("mt_fill", "matrices", "rep", "matrix with {r|n|2} rows and {c|n|3} columns of {v|n|0}", b_fn_th_112)
    def b_fn_th_113(th, a):
        return dims(mat(a("m")))[0 if a("k") == "rows" else 1]
    B("mt_size", "matrices", "rep", "{k|m|rows|mtdim} of {m|s|[[1,2],[3,4]]}", b_fn_th_113)
    menu("mtdim", ["rows", "columns"])
    def b_fn_th_114(th, a):
        m = mat(a("m"))
        r = m[Math.floor(num(a("r"))) - 1]
        return r[Math.floor(num(a("c"))) - 1] if r and r[Math.floor(num(a("c"))) - 1] != undefined else ""
    B("mt_get", "matrices", "rep", "entry at row {r|n|1} column {c|n|2} of {m|s|[[1,2],[3,4]]}", b_fn_th_114)
    def b_fn_th_115(th, a):
        m = mat(a("m"))
        r = Math.floor(num(a("r"))) - 1
        c = Math.floor(num(a("c"))) - 1
        if m[r] and c >= 0 and c < m[r].length:
            m[r][c] = num(a("v"))
        return A(m)
    B("mt_set", "matrices", "rep", "{m|s|[[1,2],[3,4]]} with row {r|n|1} column {c|n|1} set to {v|n|9}", b_fn_th_115)
    def b_fn_th_116(th, a):
        return A(mat(a("m"))[Math.floor(num(a("r"))) - 1] or [])
    B("mt_row", "matrices", "rep", "row {r|n|1} of {m|s|[[1,2],[3,4]]}", b_fn_th_116)
    def b_fn_th_117(th, a):
        def map_r_6(r):
            return r[Math.floor(num(a("c"))) - 1]
        def keep_x_3(x):
            return x != undefined
        return A(mat(a("m")).map(map_r_6).filter(keep_x_3))
    B("mt_col", "matrices", "rep", "column {c|n|1} of {m|s|[[1,2],[3,4]]}", b_fn_th_117)
    def b_fn_th_118(th, a):
        m = mat(a("m"))
        def map_3(_, j):
            def map_r_7(r):
                return r[j]
            return m.map(map_r_7)
        return A(m[0].map(map_3) if m.length else [])
    B("mt_t", "matrices", "rep", "transpose of {m|s|[[1,2],[3,4]]}", b_fn_th_118)
    def b_fn_th_119(th, a):
        x = mat(a("a"))
        y = mat(a("b"))
        def map_r_8(r, i):
            def map_v(v, j):
                return rn(v + y[i][j])
            return r.map(map_v)
        def all_r(r, i):
            return r.length == y[i].length
        return A(x.map(map_r_8) if x.length == y.length and x.every(all_r) else [])
    B("mt_add", "matrices", "rep", "{a|s|[[1,2],[3,4]]} + {b|s|[[1,1],[1,1]]}", b_fn_th_119)
    def b_fn_th_120(th, a):
        return A(mmul(mat(a("a")), mat(a("b"))))
    B("mt_mul", "matrices", "rep", "{a|s|[[1,2],[3,4]]} × {b|s|[[1,0],[0,1]]}", b_fn_th_120)
    def b_fn_th_121(th, a):
        def map_r_9(r):
            def map_v_2(v):
                return rn(v * num(a("k")))
            return r.map(map_v_2)
        return A(mat(a("m")).map(map_r_9))
    B("mt_scale", "matrices", "rep", "{m|s|[[1,2],[3,4]]} times {k|n|2}", b_fn_th_121)
    def b_fn_th_122(th, a):
        return det(mat(a("m")))
    B("mt_det", "matrices", "rep", "determinant of {m|s|[[1,2],[3,4]]}", b_fn_th_122)
    def b_fn_th_123(th, a):
        return A(inverse(mat(a("m"))))
    B("mt_inv", "matrices", "rep", "inverse of {m|s|[[1,2],[3,4]]}", b_fn_th_123)
    def b_fn_th_124(th, a):
        r = num(a("deg")) * Math.PI / 180
        return A([[rn(Math.cos(r)), rn(-Math.sin(r))], [rn(Math.sin(r)), rn(Math.cos(r))]])
    B("mt_rot", "matrices", "rep", "rotation matrix for {deg|n|90} degrees", b_fn_th_124)
    def b_fn_th_125(th, a):
        m = mat(a("m"))
        p = vp(a("v"))
        if m.length < 2 or m[0].length < 2:
            return vs(0, 0)
        return vs(m[0][0] * p[0] + m[0][1] * p[1], m[1][0] * p[0] + m[1][1] * p[1])
    B("mt_apply", "matrices", "rep", "apply {m|s|[[0,-1],[1,0]]} to the vector {v|s|<1, 0>}", b_fn_th_125)
    MATRICES = ["mt_id", "mt_fill", "mt_rot", "--", "mt_size", "mt_get", "mt_set", "mt_row", "mt_col", "--", "mt_t", "mt_add", "mt_mul", "mt_scale", "mt_det", "mt_inv", "mt_apply"]
    # ================= Random (can be repeated with a seed) =================
    def rnd(rt):
        return rt._rng() if rt._rng else Math.random()
    def mulberry(seed):
        a = seed >>> 0
        def fn_3():
            a = a + 0x6D2B79F5 >>> 0
            t = a
            t = Math.imul(t ^ t >>> 15, t | 1)
            t ^= t + Math.imul(t ^ t >>> 7, t | 61)
            return ((t ^ t >>> 14) >>> 0) / 4294967296
        return fn_3
    @function
    def b_fn_th_126(th, a):
        this._rng = mulberry(Math.floor(num(a("n"))))
    B("rn_seed", "random", "stack", "set the random seed to {n|n|42}", b_fn_th_126)
    @function
    def b_fn_4():
        this._rng = None
    B("rn_unseed", "random", "stack", "use unpredictable random numbers again", b_fn_4)
    @function
    def b_fn_5():
        return rnd(this)
    B("rn_f", "random", "rep", "random fraction", b_fn_5)
    @function
    def b_fn_th_127(th, a):
        x = Math.ceil(Math.min(num(a("a")), num(a("b"))))
        y = Math.floor(Math.max(num(a("a")), num(a("b"))))
        return x + Math.floor(rnd(this) * (y - x + 1))
    B("rn_int", "random", "rep", "random whole number from {a|n|1} to {b|n|6}", b_fn_th_127)
    @function
    def b_fn_th_128(th, a):
        u = 1 - rnd(this)
        v = rnd(this)
        return rn(num(a("m")) + num(a("s")) * Math.sqrt(-2 * Math.log(u)) * Math.cos(2 * Math.PI * v))
    B("rn_gauss", "random", "rep", "bell-curve random with average {m|n|0} spread {s|n|1}", b_fn_th_128)
    @function
    def b_fn_th_129(th, a):
        l = arr(a("arr"))
        return out(l[Math.floor(rnd(this) * l.length)]) if l.length else ""
    B("rn_pick", "random", "rep", "random item of {arr|s|[1,2,3]}", b_fn_th_129)
    @function
    def b_fn_th_130(th, a):
        l = arr(a("arr"))
        cfor let i = l.length - 1; i > 0; i -= 1:
            j = Math.floor(rnd(this) * (i + 1))
            js(r"""[l[i], l[j]] = [l[j], l[i]];""")
        return A(l)
    B("rn_shuffle", "random", "rep", "shuffled {arr|s|[1,2,3,4]}", b_fn_th_130)
    @function
    def b_fn_th_131(th, a):
        return rnd(this) * 100 < num(a("p"))
    B("rn_chance", "random", "bool", "{p|n|25} % chance", b_fn_th_131)
    @function
    def b_fn_th_132(th, a):
        it = arr(a("items"))
        w = nums(a("w"))
        def reduce_s_6(s, _, i):
            return s + Math.max(0, w[i] or 0)
        tot = it.reduce(reduce_s_6, 0)
        if not it.length or not tot:
            return ""
        r = rnd(this) * tot
        for i in range(it.length):
            r -= Math.max(0, w[i] or 0)
            if r < 0:
                return out(it[i])
        return out(it[it.length - 1])
    B("rn_weighted", "random", "rep", "pick from {items|s|[\"a\",\"b\"]} with weights {w|s|[1,3]}", b_fn_th_132)
    @function
    def b_fn_th_133(th, a):
        t = 0
        cfor let i = 0; i < clampN(Math.floor(num(a("n"))), 0, 1000); i += 1:
            t += 1 + Math.floor(rnd(this) * Math.max(1, Math.floor(num(a("s")))))
        return t
    B("rn_dice", "random", "rep", "roll {n|n|2} dice with {s|n|6} sides", b_fn_th_133)
    @function
    def b_fn_th_134(th, a):
        cs = "abcdefghijklmnopqrstuvwxyz0123456789"
        s = ""
        cfor let i = 0; i < clampN(Math.floor(num(a("n"))), 0, 200); i += 1:
            s += cs[Math.floor(rnd(this) * cs.length)]
        return s
    B("rn_id", "random", "rep", "random id with {n|n|8} letters and digits", b_fn_th_134)
    RANDOM = ["rn_seed", "rn_unseed", "--", "rn_f", "rn_int", "rn_gauss", "rn_dice", "--", "rn_chance", "rn_pick", "rn_weighted", "rn_shuffle", "rn_id"]
    # ================= Easing: smooth movement and in-between values =================
    def linear_2(t):
        return t
    def ease_in(t):
        return t * t
    def ease_out(t):
        return 1 - (1 - t) * (1 - t)
    def ease_in_out(t):
        return 2 * t * t if t < .5 else 1 - Math.pow(-2 * t + 2, 2) / 2
    def cubic_in(t):
        return t * t * t
    def cubic_out(t):
        return 1 - Math.pow(1 - t, 3)
    def sine_in_out(t):
        return -(Math.cos(Math.PI * t) - 1) / 2
    def expo_out(t):
        return 1 if t == 1 else 1 - Math.pow(2, -10 * t)
    def back_out(t):
        c = 1.70158
        return 1 + (c + 1) * Math.pow(t - 1, 3) + c * Math.pow(t - 1, 2)
    def bounce_2(t):
        n = 7.5625
        d = 2.75
        if t < 1 / d:
            return n * t * t
        if t < 2 / d:
            return n * (t -= 1.5 / d) * t + .75
        if t < 2.5 / d:
            return n * (t -= 2.25 / d) * t + .9375
        return n * (t -= 2.625 / d) * t + .984375
    def elastic_2(t):
        return t if t == 0 or t == 1 else Math.pow(2, -10 * t) * Math.sin((t * 10 - .75) * (2 * Math.PI) / 3) + 1
    EASE = {"linear": linear_2, "ease in": ease_in, "ease out": ease_out, "ease in out": ease_in_out, "cubic in": cubic_in, "cubic out": cubic_out, "sine in out": sine_in_out, "expo out": expo_out, "back out": back_out, "bounce": bounce_2, "elastic": elastic_2}
    menu("ease", Object.keys(EASE))
    def ez(n, t):
        return (EASE[n] or EASE.linear)(clampN(t, 0, 1))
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
    def b_fn_th_135(th, a):
        return rn(ez(a("f"), num(a("t"))))
    B("ez_val", "easing", "rep", "ease {t|n|0.5} (0 to 1) with {f|m|ease in|ease}", b_fn_th_135)
    def b_fn_th_136(th, a):
        return rn(num(a("a")) + (num(a("b")) - num(a("a"))) * ez(a("f"), num(a("t"))))
    B("ez_between", "easing", "rep", "value from {a|n|0} to {b|n|100} at {t|n|0.5} with {f|m|ease out|ease}", b_fn_th_136)
    @function
    def b_fn_th_137(th, a):
        t = th.t
        x0 = t.x
        y0 = t.y
        x = num(a("x"))
        y = num(a("y"))
        f = a("f")
        def tween_fn_k(k):
            const e = ez(f, k)
            this.moveTo(t, x0 + (x - x0) * e, y0 + (y - y0) * e)
        yield from tween(this, th, num(a("s")), tween_fn_k)
    B("ez_glide", "easing", "stack", "glide to x: {x|n|0} y: {y|n|0} in {s|n|1} secs with {f|m|ease in out|ease}", b_fn_th_137)
    @function
    def b_fn_th_138(th, a):
        t = th.t
        s0 = t.size
        n = clampN(num(a("n")), 5, 540)
        f = a("f")
        def tween_fn_k_2(k):
            t.size = s0 + (n - s0) * ez(f, k)
            this._redraw = True
        yield from tween(this, th, num(a("s")), tween_fn_k_2)
    B("ez_size", "easing", "stack", "grow to {n|n|150} % in {s|n|1} secs with {f|m|back out|ease}", b_fn_th_138)
    @function
    def b_fn_th_139(th, a):
        t = th.t
        d0 = t.dir
        delta = (num(a("d")) - d0 + 540) % 360 - 180
        f = a("f")
        def tween_fn_k_3(k):
            t.dir = U.wrapDir(d0 + delta * ez(f, k))
            this._redraw = True
        yield from tween(this, th, num(a("s")), tween_fn_k_3)
    B("ez_turn", "easing", "stack", "turn to direction {d|n|180} in {s|n|1} secs with {f|m|ease in out|ease}", b_fn_th_139)
    @function
    def b_fn_th_140(th, a):
        t = th.t
        t._fx = t._fx or {}
        const g0 = num(t._fx.ghost)
        g1 = 100 - clampN(num(a("n")), 0, 100)
        f = a("f")
        def tween_fn_k_4(k):
            t._fx.ghost = g0 + (g1 - g0) * ez(f, k)
            this._redraw = True
        yield from tween(this, th, num(a("s")), tween_fn_k_4)
    B("ez_fade", "easing", "stack", "fade to {n|n|0} % visible in {s|n|1} secs with {f|m|linear|ease}", b_fn_th_140)
    EASING = ["ez_val", "ez_between", "--", "ez_glide", "ez_size", "ez_turn", "ez_fade"]
    # ================= Storage: keep values between visits (saved in this browser) =================
    def sk(rt, k):
        return "tidepool_data:" + (rt.proj and rt.proj.name or "") + ":" + str(k)
    def get_2(k):
        try:
            return localStorage.getItem(k)
        except Exception as e:
            return None
    def set_2(k, v):
        try:
            localStorage.setItem(k, v)
        except Exception as e:
            pass
    def del_2(k):
        try:
            localStorage.removeItem(k)
        except Exception as e:
            pass
    ls = {"get": get_2, "set": set_2, "del": del_2}
    def mine(rt):
        p = "tidepool_data:" + (rt.proj and rt.proj.name or "") + ":"
        o = []
        try:
            cfor let i = 0; i < localStorage.length; i += 1:
                const k = localStorage.key(i)
                if k.startsWith(p):
                    o.push(k.slice(p.length))
        except Exception as e:
            pass
        return o
    @function
    def b_fn_th_141(th, a):
        ls.set(sk(this, a("k")), str(out(a("v"))))
    B("sv_save", "storage", "stack", "save {v|s|hello} as {k|s|greeting}", b_fn_th_141)
    @function
    def b_fn_th_142(th, a):
        v = ls.get(sk(this, a("k")))
        return "" if v == None else v
    B("sv_load", "storage", "rep", "saved value of {k|s|greeting}", b_fn_th_142)
    @function
    def b_fn_th_143(th, a):
        v = ls.get(sk(this, a("k")))
        return a("d") if v == None else v
    B("sv_load_or", "storage", "rep", "saved value of {k|s|greeting} or {d|s|none}", b_fn_th_143)
    @function
    def b_fn_th_144(th, a):
        return ls.get(sk(this, a("k"))) != None
    B("sv_has", "storage", "bool", "{k|s|greeting} is saved?", b_fn_th_144)
    @function
    def b_fn_th_145(th, a):
        ls.del(sk(this, a("k")))
    B("sv_del", "storage", "stack", "forget the saved {k|s|greeting}", b_fn_th_145)
    @function
    def b_fn_6():
        return A(mine(this))
    B("sv_keys", "storage", "rep", "all saved names", b_fn_6)
    @function
    def b_fn_7():
        def each_k(k):
            return ls.del(sk(this, k))
        mine(this).forEach(each_k)
    B("sv_clear", "storage", "stack", "forget everything saved by this project", b_fn_7)
    STORAGE = ["sv_save", "sv_load", "sv_load_or", "sv_has", "sv_del", "--", "sv_keys", "sv_clear"]
    # ================= Types: what kind of value is this, and conversions =================
    menu("totype", ["number", "text", "true or false", "array", "object"])
    def kindOf(v):
        if typeof(v) == "number":
            return "number"
        if typeof(v) == "boolean":
            return "true or false"
        s = str(v).trim()
        if not s:
            return "empty"
        if regex(r"^<[^>]*>$", "").test(s) and regex(r"^<\s*-?[\d.]+\s*,\s*-?[\d.]+\s*>$", "").test(s):
            return "vector"
        if regex(r"^\(.*\)$", "").test(s) and Array.isArray(J("[" + s.slice(1, -1) + "]")):
            return "tuple"
        if regex(r"^#[0-9a-f]{6}$", "i").test(s):
            return "color"
        if s[0] == "[" or s[0] == "{":
            x = J(s)
            if Array.isArray(x):
                return "array"
            if x and typeof(x) == "object":
                return "object"
        if regex(r"^(true|false)$", "i").test(s):
            return "true or false"
        if U.isNumLike(s):
            return "number"
        return "text"
    def path(root, p):
        cur = root
        def keep_x_4(x):
            return x != ""
        for k in str(p).split(".").filter(keep_x_4):
            if cur == None or typeof(cur) != "object":
                return undefined
            cur = cur[Number(k) - 1] if Array.isArray(cur) else cur[k]
        return cur
    def b_fn_th_146(th, a):
        return kindOf(a("v"))
    B("ty_of", "types", "rep", "kind of value {v|s|42}", b_fn_th_146)
    def b_fn_th_147(th, a):
        const k = kindOf(a("v"))
        return k == a("t") or a("t") == "text" and k == "empty"
    B("ty_is", "types", "bool", "{v|s|[1,2]} is a(n) {t|m|array|totype}?", b_fn_th_147)
    def b_fn_th_148(th, a):
        v = a("v")
        switch a("t"):
            case "number":
                return num(v)
            case "text":
                return str(out(v))
            case "true or false":
                return bool(v)
            case "array":
                block:
                    const x = J(str(v))
                    return A(x) if Array.isArray(x) else A([lit(v)])
            default:
                block:
                    const x = J(str(v))
                    return A(x) if x and typeof(x) == "object" and not Array.isArray(x) else "{}"
    B("ty_conv", "types", "rep", "turn {v|s|42} into {t|m|text|totype}", b_fn_th_148)
    def b_fn_th_149(th, a):
        return J(str(a("v"))) != undefined
    B("ty_valid", "types", "bool", "{v|s|[1,2]} is valid JSON?", b_fn_th_149)
    def b_fn_th_150(th, a):
        x = J(str(a("v")))
        return str(a("v")) if x == undefined else JSON.stringify(x, None, 2)
    B("ty_pretty", "types", "rep", "tidy up the JSON {v|s|[1,2]}", b_fn_th_150)
    def b_fn_th_151(th, a):
        x = J(str(a("v")))
        return "" if x == undefined else out(path(x, a("p")))
    B("ty_path", "types", "rep", "in {v|s|[1,2]} find {p|s|1} (items are numbered from 1)", b_fn_th_151)
    def b_fn_th_152(th, a):
        return a("d") if str(a("v")).trim() == "" else a("v")
    B("ty_default", "types", "rep", "{v|s|} or {d|s|0} if empty", b_fn_th_152)
    def b_fn_th_153(th, a):
        return same(a("a"), a("b"))
    B("ty_same", "types", "bool", "{a|s|[1,2]} equals {b|s|[1, 2]} (same contents)?", b_fn_th_153)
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
    def each_e(e):
        if BAND[e.id]:
            e.band = BAND[e.id]
    BL.EXTS.forEach(each_e)
    forin k in BL.OPS:
        if not BL.OPS[k].parts:
            BL.OPS[k].parts = BL.parseSpec(BL.OPS[k].spec)
    for e in BL.EXTS:
        for op in BL.PALETTE[e.id]:
            if BL.OPS[op]:
                BL.OPS[op].ext = e.id
fn_global_4o7f(window if typeof(window) != "undefined" else globalThis)
