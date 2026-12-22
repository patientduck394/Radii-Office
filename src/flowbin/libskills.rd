# radix: js
# LibSkills: three small, honest engines for Lib (Unlicense / CC0). No neural network and no guessing:
# (1) a Keydown style maker that turns "a glossy red pill" into a real @style definition,
# (2) a code helper that writes from a shelf of patterns it knows well (JavaScript, Python, HTML),
# (3) a chat brain with memory (name, notes), jokes, riddles, dice, choices and a few opinions.
# Everything returns plain data, so Lib's chat window draws it.
def fn_root_3f81(root):
    use strict
    def fn_2():
        try:
            return root.localStorage
        except Exception as e:
            return None
    LS = fn_2()
    def get_2(k, d):
        try:
            v = LS and LS.getItem("lib-" + k)
            return d if v == None else JSON.parse(v)
        except Exception as e:
            return d
    def set_2(k, v):
        try:
            LS and LS.setItem("lib-" + k, JSON.stringify(v))
        except Exception as e:
            # no storage
            pass
    mem = {"get": get_2, "set": set_2}
    def hash(s):
        h = 7
        cfor let i = 0; i < s.length; i += 1:
            h = h * 31 + s.charCodeAt(i) >>> 0
        return h
    def pick(a, seed):
        return a[Math.abs(seed | 0) % a.length]
    def rnd(n):
        return Math.floor(Math.random() * n)
    def words(t):
        return t.toLowerCase().replace(regex(r"[^a-z0-9#' ]+", "g"), " ").split(regex(r"\s+", "")).filter(Boolean)
    # =========================================================== colors
    NAMES = {"red": "#ef4444", "crimson": "#dc143c", "scarlet": "#ff2400", "orange": "#f97316", "amber": "#f59e0b", "gold": "#e6b422", "golden": "#e6b422", "yellow": "#facc15", "lemon": "#f5e642", "lime": "#84cc16", "green": "#22c55e", "emerald": "#10b981", "mint": "#5eead4", "teal": "#14b8a6", "turquoise": "#2dd4bf", "cyan": "#06b6d4", "aqua": "#22d3ee", "sky": "#38bdf8", "blue": "#3b82f6", "navy": "#1e3a8a", "indigo": "#6366f1", "violet": "#8b5cf6", "purple": "#a855f7", "lavender": "#c4b5fd", "magenta": "#d946ef", "pink": "#ec4899", "rose": "#f43f5e", "coral": "#fb7185", "peach": "#fdba74", "brown": "#92400e", "chocolate": "#7b3f00", "gray": "#6b7280", "grey": "#6b7280", "slate": "#64748b", "silver": "#c0c7d1", "black": "#111827", "white": "#f8fafc", "cream": "#fff7e0"}
    def hex2(h):
        h = h.replace("#", "")
        if h.length == 3:
            def replace_c(c):
                return c + c
            h = h.replace(regex(r".", "g"), replace_c)
        def map_i(i):
            return parseInt(h.substr(i, 2), 16)
        return [0, 2, 4].map(map_i)
    def toHex(a):
        def map_v(v):
            return Math.max(0, Math.min(255, Math.round(v))).toString(16).padStart(2, "0")
        return "#" + a.map(map_v).join("")
    def mix(a, b, k):
        x = hex2(a)
        y = hex2(b)
        def map_v_2(v, i):
            return v * (1 - k) + y[i] * k
        return toHex(x.map(map_v_2))
    def light(c, k):
        return mix(c, "#ffffff", k)
    def dark(c, k):
        return mix(c, "#000000", k)
    def lum(c):
        def map_v_3(v):
            v /= 255
            return v / 12.9 if v < 0.04 else Math.pow((v + 0.055) / 1.055, 2.4)
        f = hex2(c).map(map_v_3)
        return 0.2126 * f[0] + 0.7152 * f[1] + 0.0722 * f[2]
    def ink(bg):
        return dark(bg, 0.78) if lum(bg) > 0.42 else "#ffffff"
    def rgba(c, a):
        x = hex2(c)
        return "rgba(" + x[0] + "," + x[1] + "," + x[2] + "," + a + ")"
    # =========================================================== 1. the style maker
    FINISH = [["gel", regex(r"\b(gel|gloss\w*|shiny|shine|bubble|jelly|wet|lacquer\w*)\b", "")], ["neon", regex(r"\b(neon|glow\w*|cyber|electric|laser)\b", "")], ["glass", regex(r"\b(glass\w*|frost\w*|translucent|see.?through|crystal)\b", "")], ["outline", regex(r"\b(outline\w*|hollow|ring|empty|wire\w*)\b", "")], ["raised", regex(r"\b(3d|raised|button|chunky|pressable|keycap)\b", "")], ["sunken", regex(r"\b(sunken|inset|pressed|engraved|carved)\b", "")], ["striped", regex(r"\b(strip\w*|candy|barber|hazard|diagonal)\b", "")], ["dotted", regex(r"\b(dott\w*|polka|speckle\w*|spotted|dots?)\b", "")], ["rainbow", regex(r"\b(rainbow|spectrum|prism\w*|holographic|iridescent)\b", "")], ["gradient", regex(r"\b(gradient|fade|fading|sunset|ombre|two.?tone)\b", "")], ["paper", regex(r"\b(paper|sticker|label|note|sticky|tape|vintage|retro)\b", "")], ["flat", regex(r"\b(flat|solid|simple|plain|minimal\w*|clean|basic|material)\b", "")]]
    SHAPES = [["pill", regex(r"\b(pill|capsule|bubble|round(ed)?|lozenge|oval)\b", ""), "999px"], ["square", regex(r"\b(square|boxy|sharp|rect\w*|block)\b", ""), "3px"], ["soft", regex(r"\b(soft|rounded square|squircle|smooth)\b", ""), "10px"], ["leaf", regex(r"\b(leaf|petal|tag|ticket|flag)\b", ""), "0 16px 0 16px"], ["blob", regex(r"\b(blob|organic|pebble|stone)\b", ""), "60% 40% 55% 45% / 50% 55% 45% 50%"]]
    def parseStyle(t, base):
        low = t.toLowerCase()
        p = Object.assign({"hasColor": False, "c1": "#3b82f6", "c2": None, "finish": "gel", "shape": "pill", "border": None, "bw": None, "shadow": "normal", "size": "m", "bold": True, "caps": False, "italic": False, "mono": False, "name": ""}, base or {})
        found = []
        re = RegExp("\\b(" + Object.keys(NAMES).join("|") + ")\\b|(#[0-9a-f]{6}|#[0-9a-f]{3})\\b", "gi")
        let m
        while (m := re.exec(low)):
            found.push(m[2] if m[2] else NAMES[m[1]])
        if found.length:
            p.hasColor = True
            p.c1 = found[0]
            p.c2 = found[1] or base and base.c2 or None
            if found.length == 1 and base:
                p.c2 = base.c2
        def each_2([n, rx]):
            if rx.test(low):
                p.finish = n
        FINISH.forEach(each_2)
        def each_3([n, rx]):
            if rx.test(low):
                p.shape = n
        SHAPES.forEach(each_3)
        if regex(r"\b(thick|heavy|fat|bold border|wide border)\b", "").test(low):
            p.bw = 3
        elif regex(r"\b(thin|slim|hairline|delicate)\b", "").test(low):
            p.bw = 1
        if regex(r"\bdashed\b", "").test(low):
            p.border = "dashed"
        elif regex(r"\bdotted border\b", "").test(low):
            p.border = "dotted"
        elif regex(r"\bdouble( border)?\b", "").test(low):
            p.border = "double"
        elif regex(r"\b(no border|borderless|without (a )?border)\b", "").test(low):
            p.border = "none"
        if regex(r"\b(no shadow|without (a )?shadow|shadowless)\b", "").test(low):
            p.shadow = "none"
        elif regex(r"\b(big|large|deep|heavy|dramatic) shadow|floating|floaty\b", "").test(low):
            p.shadow = "big"
        elif regex(r"\bsoft shadow\b", "").test(low):
            p.shadow = "soft"
        if regex(r"\b(big|large|huge|bigger|larger)\b", "").test(low):
            p.size = "l"
        elif regex(r"\b(small|tiny|little|smaller|compact)\b", "").test(low):
            p.size = "s"
        if regex(r"\b(uppercase|caps|all caps|capital letters|shouty)\b", "").test(low):
            p.caps = True
        if regex(r"\bitalic\b", "").test(low):
            p.italic = True
        if regex(r"\b(mono|monospace|code font|typewriter)\b", "").test(low):
            p.mono = True
        if regex(r"\b(light weight|thin text|not bold|regular weight)\b", "").test(low):
            p.bold = False
        nm = regex("\\b(?:called|named|name it|call it)\\s+[\"']?([a-z0-9][a-z0-9 -]{0,22}?)[\"']?(?:\\s+(?:with|that|in|and|using|style)\\b|[.,!?]|$)", "i").exec(t)
        if nm:
            p.name = nm[1].trim().toLowerCase().replace(regex(r"[^a-z0-9]+", "g"), "-").replace(regex(r"^-|-$", "g"), "")
        # tweaks on the last style
        if base:
            if regex(r"\b(rounder|more round\w*|pill)\b", "").test(low):
                p.shape = "pill"
            if regex(r"\b(squarer|less round\w*|sharper)\b", "").test(low):
                p.shape = "square"
            if regex(r"\b(bigger|larger)\b", "").test(low):
                p.size = "m" if p.size == "s" else "l"
            if regex(r"\bsmaller\b", "").test(low):
                p.size = "m" if p.size == "l" else "s"
            if regex(r"\bdarker\b", "").test(low):
                p.c1 = dark(p.c1, 0.22)
            if regex(r"\blighter|brighter|paler\b", "").test(low):
                p.c1 = light(p.c1, 0.22)
            if regex(r"\b(more glow|glowier|glowing)\b", "").test(low):
                p.finish = "neon"
            if regex(r"\bglossier|shinier\b", "").test(low):
                p.finish = "gel"
            if regex(r"\bflatter\b", "").test(low):
                p.finish = "flat"
            if regex(r"\b(add|with) (a )?border\b", "").test(low) and not p.border:
                p.bw = 2
            if regex(r"\bremove (the )?border\b", "").test(low):
                p.border = "none"
        return p
    def buildStyle(p):
        def find_s(s):
            return s[0] == p.shape
        c = p.c1
        c2 = p.c2 or light(c, 0.35)
        def D(k):
            return dark(c, k)
        def L(k):
            return light(c, k)
        radius = (SHAPES.find(find_s) or SHAPES[0])[2]
        pad = {"s": "1px 8px", "m": "2px 11px", "l": "4px 16px"}[p.size]
        fs = {"s": ".82em", "m": ".95em", "l": "1.2em"}[p.size]
        d = []
        bw = (p.bw or 2) + "px"
        bs = p.border if p.border and p.border != "none" else "solid"
        let bg
        color = ink(c)
        border = ""
        shadow = ""
        extra = []
        switch p.finish:
            case "flat":
                bg = c
                border = bs + " " + bw + " " + D(0.18)
                shadow = ""
                break
            case "outline":
                bg = "transparent"
                color = D(0.45) if lum(c) > 0.7 else c
                border = bs + " " + bw + " " + c
                break
            case "glass":
                bg = rgba(c, 0.22)
                color = D(0.5)
                border = bs + " 1px " + rgba(c, 0.6)
                shadow = "inset 0 1px 0 rgba(255,255,255,.5), 0 2px 8px " + rgba(c, 0.25)
                extra.push("backdrop-filter: blur(6px)")
                break
            case "neon":
                bg = "#0b0f17"
                color = L(0.55)
                border = bs + " " + bw + " " + c
                shadow = "0 0 8px " + c + ", inset 0 0 8px " + rgba(c, 0.45)
                extra.push("text-shadow: 0 0 6px " + c)
                break
            case "raised":
                bg = c
                border = bs + " 1px " + D(0.15)
                extra.push("border-bottom: 4px " + bs + " " + D(0.3))
                shadow = "0 2px 4px rgba(0,0,0,.25)"
                break
            case "sunken":
                bg = D(0.12)
                color = ink(D(0.12))
                border = bs + " 1px " + D(0.35)
                shadow = "inset 0 2px 5px rgba(0,0,0,.45), 0 1px 0 rgba(255,255,255,.25)"
                break
            case "striped":
                bg = "repeating-linear-gradient(135deg, " + c + " 0 8px, " + L(0.3) + " 8px 16px)"
                color = D(0.7) if lum(c) > 0.55 else "#ffffff"
                border = bs + " " + bw + " " + D(0.2)
                extra.push("text-shadow: 0 1px 2px rgba(0,0,0,.45)")
                break
            case "dotted":
                bg = "radial-gradient(circle, " + L(0.5) + " 1.6px, transparent 2.2px) 0 0 / 9px 9px, " + c
                border = bs + " " + bw + " " + D(0.2)
                break
            case "rainbow":
                bg = "linear-gradient(90deg, #ff5f6d, #ffc371, #f9f871, #7bed9f, #5aa9ff, #b388ff)"
                color = "#1a1a2e"
                border = bs + " " + bw + " rgba(255,255,255,.7)"
                shadow = "0 2px 6px rgba(0,0,0,.2)"
                break
            case "gradient":
                bg = "linear-gradient(90deg, " + c + ", " + c2 + ")"
                color = ink(mix(c, c2, 0.5))
                border = bs + " " + bw + " " + rgba("#ffffff", 0.5)
                shadow = "0 2px 6px rgba(0,0,0,.2)"
                break
            case "paper":
                bg = "#fffbe8"
                color = "#3b3326"
                border = (p.border or "dashed") + " " + bw + " " + c
                shadow = "1px 2px 0 rgba(0,0,0,.18)"
                break
            default:
                bg = "linear-gradient(180deg, " + L(0.42) + " 0%, " + c + " 52%, " + D(0.14) + " 100%)"
                border = bs + " " + bw + " " + D(0.22)
                shadow = "inset 0 1px 1px rgba(255,255,255,.75), 0 2px 5px rgba(0,0,0,.2)"
                extra.push("text-shadow: 0 1px 0 " + ("rgba(255,255,255,.45)" if lum(c) > 0.42 else "rgba(0,0,0,.35)"))
        if p.border == "none":
            border = "none"
        if p.shadow == "none":
            def keep_x(x):
                return regex(r"inset", "").test(x)
            shadow = shadow.split(regex(r",(?![^(]*\))", "")).filter(keep_x).join(",")
        elif p.shadow == "big":
            shadow = (shadow + ", " if shadow else "") + "0 10px 22px rgba(0,0,0,.32)"
        elif p.shadow == "soft":
            shadow = (shadow + ", " if shadow else "") + "0 6px 16px rgba(0,0,0,.14)"
        d.push("background: " + bg, "color: " + color)
        if border:
            d.push("border: " + border)
        d.push("border-radius: " + radius, "padding: " + pad, "font-size: " + fs, "font-weight: " + (800 if p.bold else 500))
        if shadow:
            d.push("box-shadow: " + shadow)
        def each_x(x):
            return d.push(x)
        extra.forEach(each_x)
        if p.caps:
            d.push("text-transform: uppercase", "letter-spacing: .06em")
        if p.italic:
            d.push("font-style: italic")
        if p.mono:
            d.push("font-family: ui-monospace, Menlo, Consolas, monospace")
        d.push("margin: 0 2px", "white-space: nowrap")
        return d
    def slugName(p):
        def find_k(k):
            return NAMES[k] == p.c1
        colorName = Object.keys(NAMES).find(find_k) or "custom" if p.hasColor else ""
        return p.name or (("glossy" if p.finish == "gel" else p.finish) + ("-" + colorName if colorName else "") + "-" + p.shape).replace(regex(r"[^a-z0-9-]", "g"), "")
    STYLE_RE = regex(r"^\s*(\/style\b|(?:please |can you |could you |help me |i want |i need |let's |lets )?(?:create|make|design|build|invent|generate|craft|come up with|give me|new)\b.{0,40}\b(?:keydown\s+)?(?:style|chip|badge|highlight(?:er)?|label|pill|tag style)\b)", "i")
    STYLE_TWEAK = regex(r"\b(bigger|larger|smaller|rounder|squarer|darker|lighter|brighter|more glow|glowier|glossier|flatter|add (a )?border|remove (the )?border|make it|change it|now (in|with|make)|another color|different color)\b", "i")
    lastStyle = None
    def style(text, opts):
        opts = opts or {}
        tweak = lastStyle and STYLE_TWEAK.test(text) and not STYLE_RE.test(text)
        body = text.replace(regex(r"^\s*\/style\s*", "i"), "")
        p = parseStyle(body, lastStyle if tweak else None)
        if not tweak and not regex(r"\S", "").test(body.replace(regex(r"\b(create|make|design|build|a|an|the|me|keydown|style|chip|badge)\b", "gi"), "")) and not opts.force:
            return {"ask": True}
        if opts.recolor or regex(r"\b(another|different) colou?r\b", "i").test(text):
            def find_index_k(k):
                return NAMES[k] == p.c1
            ks = Object.keys(NAMES)
            i = ks.findIndex(find_index_k)
            p.c1 = NAMES[ks[(i + 5 + rnd(5)) % ks.length]]
            p.hasColor = True
        lastStyle = p
        name = slugName(p)
        decls = buildStyle(p)
        def_ = "@style {!" + name + "} {/" + name + "} { " + decls.join("; ") + "; }"
        css = "." + name + " {\n  " + decls.join(";\n  ") + ";\n}"
        return {"name": name, "decls": decls, "def": def_, "css": css, "use": "{!" + name + "}Your words{/" + name + "}", "params": p}
    # =========================================================== 2. the code helper
    # each pattern: id, words that must appear (any group scores), title, lines per language, notes
    CODE = []
    def add(id, kw, title, note, js_, py, html):
        return CODE.push({"id": id, "kw": kw, "title": title, "note": note, "js": js_, "py": py, "html": html})
    add("debounce", ["debounce", "delay input", "wait until stops typing"], "Debounce a function", "It waits until calls stop for `ms` milliseconds, then runs once. Great for search boxes!", "function debounce(fn, ms = 300) {\n  let timer;\n  return (...args) => {\n    clearTimeout(timer);\n    timer = setTimeout(() => fn(...args), ms);\n  };\n}\n\nconst onType = debounce((text) => console.log(\"search:\", text), 400);")
    add("throttle", ["throttle", "rate limit", "at most once"], "Throttle a function", "It runs at most once every `ms` milliseconds, useful for scroll and resize events!", "function throttle(fn, ms = 200) {\n  let last = 0;\n  return (...args) => {\n    const now = Date.now();\n    if (now - last >= ms) { last = now; fn(...args); }\n  };\n}")
    add("fetchjson", ["fetch", "json", "api", "request", "http", "get data"], "Fetch JSON with error handling", "It checks `response.ok`, so a 404 does not slip through as data!", "async function getJson(url) {\n  const res = await fetch(url);\n  if (!res.ok) throw new Error(\"Request failed: \" + res.status);\n  return res.json();\n}\n\ngetJson(\"https://example.com/data.json\")\n  .then((data) => console.log(data))\n  .catch((err) => console.error(err));", "import json\nfrom urllib.request import urlopen\n\ndef get_json(url):\n    with urlopen(url) as res:\n        return json.load(res)\n\nprint(get_json(\"https://example.com/data.json\"))")
    add("sort", ["sort", "order", "arrange", "sorted"], "Sort a list of objects by a key", "It copies the array first, so the original stays untouched!", "const sortBy = (list, key, dir = 1) =>\n  [...list].sort((a, b) => (a[key] > b[key] ? 1 : a[key] < b[key] ? -1 : 0) * dir);\n\nconsole.log(sortBy([{ n: \"b\" }, { n: \"a\" }], \"n\"));", "def sort_by(items, key, reverse=False):\n    return sorted(items, key=lambda x: x[key], reverse=reverse)\n\nprint(sort_by([{\"n\": \"b\"}, {\"n\": \"a\"}], \"n\"))")
    add("dedupe", ["duplicate", "duplicates", "unique", "dedupe", "remove duplicates"], "Remove duplicates from a list", "A `Set` only keeps each value once!", "const unique = (list) => [...new Set(list)];\n\nconsole.log(unique([1, 2, 2, 3, 1])); // [1, 2, 3]", "def unique(items):\n    return list(dict.fromkeys(items))   # keeps the order\n\nprint(unique([1, 2, 2, 3, 1]))")
    add("fizzbuzz", ["fizzbuzz", "fizz buzz"], "FizzBuzz", "The classic warm-up!", "for (let i = 1; i <= 100; i++) {\n  let out = \"\";\n  if (i % 3 === 0) out += \"Fizz\";\n  if (i % 5 === 0) out += \"Buzz\";\n  console.log(out || i);\n}", "for i in range(1, 101):\n    out = \"\"\n    if i % 3 == 0: out += \"Fizz\"\n    if i % 5 == 0: out += \"Buzz\"\n    print(out or i)")
    add("reverse", ["reverse", "backwards"], "Reverse a string", "Split into characters, reverse them, join them back!", "const reverse = (s) => [...s].reverse().join(\"\");\n\nconsole.log(reverse(\"Humidnotes\")); // \"setondimuH\"", "def reverse(s):\n    return s[::-1]\n\nprint(reverse(\"Humidnotes\"))")
    add("palindrome", ["palindrome"], "Check for a palindrome", "It ignores case and anything that is not a letter or number!", "function isPalindrome(text) {\n  const s = text.toLowerCase().replace(/[^a-z0-9]/g, \"\");\n  return s === [...s].reverse().join(\"\");\n}\n\nconsole.log(isPalindrome(\"A man, a plan, a canal: Panama\")); // true", "def is_palindrome(text):\n    s = \"\".join(c.lower() for c in text if c.isalnum())\n    return s == s[::-1]\n\nprint(is_palindrome(\"A man, a plan, a canal: Panama\"))")
    add("factorial", ["factorial"], "Factorial", "A loop avoids deep recursion, so big numbers will not crash!", "function factorial(n) {\n  let result = 1n;                 // BigInt: no overflow\n  for (let i = 2n; i <= BigInt(n); i++) result *= i;\n  return result;\n}\n\nconsole.log(factorial(20).toString());", "def factorial(n):\n    result = 1\n    for i in range(2, n + 1):\n        result *= i\n    return result\n\nprint(factorial(20))")
    add("fibonacci", ["fibonacci", "fib"], "Fibonacci numbers", "It builds the list step by step, which is fast!", "function fibonacci(count) {\n  const out = [0, 1];\n  while (out.length < count) out.push(out.at(-1) + out.at(-2));\n  return out.slice(0, count);\n}\n\nconsole.log(fibonacci(10));", "def fibonacci(count):\n    out = [0, 1]\n    while len(out) < count:\n        out.append(out[-1] + out[-2])\n    return out[:count]\n\nprint(fibonacci(10))")
    add("prime", ["prime", "primes"], "Check for a prime number", "Only numbers up to the square root need checking!", "function isPrime(n) {\n  if (n < 2) return false;\n  for (let i = 2; i * i <= n; i++) if (n % i === 0) return false;\n  return true;\n}\n\nconsole.log([...Array(30).keys()].filter(isPrime));", "def is_prime(n):\n    if n < 2: return False\n    i = 2\n    while i * i <= n:\n        if n % i == 0: return False\n        i += 1\n    return True\n\nprint([n for n in range(30) if is_prime(n)])")
    add("binarysearch", ["binary search", "binarysearch"], "Binary search", "The list must already be sorted. Each step halves the search area!", "function binarySearch(list, target) {\n  let lo = 0, hi = list.length - 1;\n  while (lo <= hi) {\n    const mid = (lo + hi) >> 1;\n    if (list[mid] === target) return mid;\n    if (list[mid] < target) lo = mid + 1; else hi = mid - 1;\n  }\n  return -1;\n}", "def binary_search(items, target):\n    lo, hi = 0, len(items) - 1\n    while lo <= hi:\n        mid = (lo + hi) // 2\n        if items[mid] == target: return mid\n        if items[mid] < target: lo = mid + 1\n        else: hi = mid - 1\n    return -1")
    add("bubble", ["bubble sort", "bubblesort", "sorting algorithm", "quick sort", "quicksort"], "Quicksort", "A short recursive version: pick a pivot, split, repeat!", "function quicksort(list) {\n  if (list.length < 2) return list;\n  const [pivot, ...rest] = list;\n  return [\n    ...quicksort(rest.filter((x) => x < pivot)),\n    pivot,\n    ...quicksort(rest.filter((x) => x >= pivot)),\n  ];\n}", "def quicksort(items):\n    if len(items) < 2: return items\n    pivot, rest = items[0], items[1:]\n    return quicksort([x for x in rest if x < pivot]) + [pivot] + quicksort([x for x in rest if x >= pivot])")
    add("groupby", ["group by", "groupby", "group items", "group array"], "Group items by a key", "It builds an object whose keys are the group names!", "const groupBy = (list, key) =>\n  list.reduce((acc, item) => {\n    (acc[item[key]] ||= []).push(item);\n    return acc;\n  }, {});\n\nconsole.log(groupBy([{ t: \"a\" }, { t: \"b\" }, { t: \"a\" }], \"t\"));", "from collections import defaultdict\n\ndef group_by(items, key):\n    groups = defaultdict(list)\n    for item in items:\n        groups[item[key]].append(item)\n    return dict(groups)")
    add("chunk", ["chunk", "split array", "split list", "batches"], "Split a list into chunks", "Handy for pages and batches!", "const chunk = (list, size) =>\n  Array.from({ length: Math.ceil(list.length / size) }, (_, i) => list.slice(i * size, i * size + size));\n\nconsole.log(chunk([1, 2, 3, 4, 5], 2)); // [[1,2],[3,4],[5]]", "def chunk(items, size):\n    return [items[i:i + size] for i in range(0, len(items), size)]\n\nprint(chunk([1, 2, 3, 4, 5], 2))")
    add("flatten", ["flatten", "nested array", "nested list"], "Flatten a nested list", "`Infinity` flattens every level!", "const flat = (list) => list.flat(Infinity);\n\nconsole.log(flat([1, [2, [3, [4]]]])); // [1, 2, 3, 4]", "def flatten(items):\n    for x in items:\n        if isinstance(x, list): yield from flatten(x)\n        else: yield x\n\nprint(list(flatten([1, [2, [3, [4]]]])))")
    add("clone", ["deep clone", "deep copy", "clone object", "copy object"], "Deep copy an object", "`structuredClone` is built into modern browsers and Node!", "const copy = structuredClone({ a: 1, list: [1, 2, { b: 2 }] });", "import copy\n\noriginal = {\"a\": 1, \"list\": [1, 2, {\"b\": 2}]}\nclone = copy.deepcopy(original)")
    add("sleep", ["sleep", "wait", "pause", "delay"], "Wait for a moment (sleep)", "A promise that resolves after the delay, so you can `await` it!", "const sleep = (ms) => new Promise((resolve) => setTimeout(resolve, ms));\n\nasync function demo() {\n  console.log(\"one\");\n  await sleep(1000);\n  console.log(\"two, a second later\");\n}\ndemo();", "import time\n\nprint(\"one\")\ntime.sleep(1)\nprint(\"two, a second later\")")
    add("emailregex", ["email", "validate email", "regex email"], "Check an email address", "A sensible pattern, not a perfect one: the only real test is sending a message!", "const isEmail = (s) => /^[^\\s@]+@[^\\s@]+\\.[^\\s@]{2,}$/.test(s);\n\nconsole.log(isEmail(\"hello@example.com\")); // true", "import re\n\ndef is_email(s):\n    return re.fullmatch(r\"[^\\s@]+@[^\\s@]+\\.[^\\s@]{2,}\", s) is not None")
    add("capitalize", ["capitalize", "title case", "uppercase first"], "Capitalize words", "Each word gets a capital first letter!", "const titleCase = (s) => s.replace(/\\b\\w/g, (c) => c.toUpperCase());\n\nconsole.log(titleCase(\"keydown is fun\")); // \"Keydown Is Fun\"", "print(\"keydown is fun\".title())")
    add("wordcount", ["count words", "word count", "wordcount"], "Count words", "Split on whitespace and ignore empty pieces!", "const countWords = (s) => s.trim().split(/\\s+/).filter(Boolean).length;\n\nconsole.log(countWords(\"Notes are fun\")); // 3", "def count_words(s):\n    return len(s.split())\n\nprint(count_words(\"Notes are fun\"))")
    add("sum", ["sum", "total", "add up", "average", "mean"], "Sum and average of a list", "`reduce` folds the list into one number!", "const sum = (list) => list.reduce((a, b) => a + b, 0);\nconst average = (list) => sum(list) / list.length;\n\nconsole.log(sum([1, 2, 3]), average([1, 2, 3]));", "numbers = [1, 2, 3]\nprint(sum(numbers), sum(numbers) / len(numbers))")
    add("random", ["random number", "random integer", "dice", "random between"], "Random whole number in a range", "Both ends are included!", "const randomInt = (min, max) => Math.floor(Math.random() * (max - min + 1)) + min;\n\nconsole.log(randomInt(1, 6));", "import random\n\nprint(random.randint(1, 6))")
    add("class", ["class", "object oriented", "constructor"], "A small class", "A class bundles data and the functions that work on it!", "class Counter {\n  #count = 0;                 // private field\n  increment() { this.#count++; return this; }\n  get value() { return this.#count; }\n}\n\nconst c = new Counter().increment().increment();\nconsole.log(c.value); // 2", "class Counter:\n    def __init__(self):\n        self._count = 0\n\n    def increment(self):\n        self._count += 1\n        return self\n\n    @property\n    def value(self):\n        return self._count\n\nprint(Counter().increment().increment().value)")
    add("readfile", ["read file", "read a file", "open file", "write file", "save file"], "Read and write a text file", "This is for Node.js and Python, not the browser!", "import { readFile, writeFile } from \"node:fs/promises\";\n\nconst text = await readFile(\"notes.txt\", \"utf8\");\nawait writeFile(\"copy.txt\", text.toUpperCase());", "with open(\"notes.txt\", encoding=\"utf-8\") as f:\n    text = f.read()\n\nwith open(\"copy.txt\", \"w\", encoding=\"utf-8\") as f:\n    f.write(text.upper())")
    add("localstorage", ["localstorage", "local storage", "save in browser", "remember settings", "save data"], "Save and load in the browser", "It survives a page refresh. Wrap it in try/catch, because storage can be blocked!", "function save(key, value) {\n  try { localStorage.setItem(key, JSON.stringify(value)); } catch (e) { /* blocked or full */ }\n}\nfunction load(key, fallback) {\n  try { return JSON.parse(localStorage.getItem(key)) ?? fallback; } catch (e) { return fallback; }\n}\n\nsave(\"theme\", \"dark\");\nconsole.log(load(\"theme\", \"light\"));")
    add("clipboard", ["clipboard", "copy text", "copy to clipboard"], "Copy text to the clipboard", "It needs a click or key press, and a secure (https) page!", "async function copyText(text) {\n  try { await navigator.clipboard.writeText(text); return true; }\n  catch (e) { return false; }\n}")
    add("delegate", ["event delegation", "delegation", "click on dynamic", "many buttons"], "Event delegation", "One listener on the parent handles every child, even ones added later!", "document.querySelector(\"#list\").addEventListener(\"click\", (e) => {\n  const item = e.target.closest(\"li\");\n  if (item) console.log(\"clicked\", item.textContent);\n});")
    add("dateformat", ["format date", "date format", "format a date", "format time"], "Format a date", "`Intl` formats for any language without a library!", "const nice = new Intl.DateTimeFormat(\"en\", { dateStyle: \"long\", timeStyle: \"short\" }).format(new Date());\nconsole.log(nice); // December 13, 2026 at 2:30 PM", "from datetime import datetime\n\nprint(datetime.now().strftime(\"%B %d, %Y at %I:%M %p\"))")
    add("timer", ["countdown", "timer", "stopwatch"], "A countdown timer", "It stores the end time, so the countdown stays right even if the tab sleeps!", "function countdown(seconds, onTick, onDone) {\n  const end = Date.now() + seconds * 1000;\n  const id = setInterval(() => {\n    const left = Math.max(0, Math.ceil((end - Date.now()) / 1000));\n    onTick(left);\n    if (left === 0) { clearInterval(id); onDone(); }\n  }, 250);\n}\n\ncountdown(5, (s) => console.log(s), () => console.log(\"Done!\"));")
    # HTML / CSS pages (these can run right in the chat)
    add("counterbtn", ["counter", "click counter", "button counter", "count clicks"], "A click counter button", "A button that counts how many times you press it!", None, None, "<button id=\"b\" style=\"font:700 18px system-ui;padding:12px 22px;border-radius:12px;border:0;background:#3b82f6;color:#fff;cursor:pointer\">Clicked 0 times</button>\n<script>\n  let n = 0;\n  const b = document.getElementById(\"b\");\n  b.addEventListener(\"click\", () => { n++; b.textContent = \"Clicked \" + n + \" times\"; });\n</script>")
    add("center", ["center", "centre", "flexbox", "vertically"], "Center something (flexbox)", "Two lines of flexbox center anything, both ways!", None, None, "<style>\n  .box { display: grid; place-items: center; height: 160px; background: #e0f2fe; border-radius: 12px; font: 700 20px system-ui; }\n</style>\n<div class=\"box\">Centered!</div>")
    add("cardgrid", ["grid", "cards", "card layout", "responsive layout", "responsive grid"], "A responsive card grid", "The columns wrap on their own, with no media queries!", None, None, "<style>\n  .grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(140px, 1fr)); gap: 12px; font-family: system-ui; }\n  .card { padding: 18px; border-radius: 12px; background: #f1f5f9; box-shadow: 0 2px 6px rgba(0,0,0,.1); }\n</style>\n<div class=\"grid\">\n  <div class=\"card\">One</div><div class=\"card\">Two</div><div class=\"card\">Three</div><div class=\"card\">Four</div>\n</div>")
    add("darkmode", ["dark mode", "darkmode", "theme toggle", "light and dark", "toggle theme"], "A dark mode toggle", "It flips a class and CSS variables do the rest!", None, None, "<style>\n  :root { --bg: #ffffff; --fg: #111827; }\n  .dark { --bg: #0b1215; --fg: #e5f2f6; }\n  body { background: var(--bg); color: var(--fg); font-family: system-ui; transition: .3s; padding: 20px; }\n</style>\n<button onclick=\"document.body.classList.toggle('dark')\">Toggle dark mode</button>\n<p>Hello there!</p>")
    add("modal", ["modal", "popup", "dialog"], "A popup dialog", "The built-in `<dialog>` element handles focus and the Escape key for you!", None, None, "<button onclick=\"d.showModal()\">Open</button>\n<dialog id=\"d\" style=\"border-radius:14px;border:0;padding:20px;font-family:system-ui\">\n  <p>Hello from a dialog!</p>\n  <button onclick=\"d.close()\">Close</button>\n</dialog>")
    add("tabs", ["tabs", "tab bar", "tabbed"], "Simple tabs", "Buttons show one panel and hide the others!", None, None, "<style>.on{font-weight:800;border-bottom:3px solid #3b82f6}button{border:0;background:none;padding:8px 14px;font:inherit;cursor:pointer}body{font-family:system-ui}</style>\n<div id=\"t\"><button class=\"on\" data-p=\"a\">One</button><button data-p=\"b\">Two</button></div>\n<p id=\"a\">Panel one</p><p id=\"b\" hidden>Panel two</p>\n<script>\n  document.getElementById(\"t\").addEventListener(\"click\", (e) => {\n    const id = e.target.dataset.p; if (!id) return;\n    for (const b of e.currentTarget.children) b.classList.toggle(\"on\", b === e.target);\n    for (const p of [\"a\", \"b\"]) document.getElementById(p).hidden = p !== id;\n  });\n</script>")
    add("todo", ["todo", "to do list", "to-do", "task list"], "A to-do list", "Type a task, press Enter, click a task to cross it out!", None, None, "<style>body{font-family:system-ui}li{cursor:pointer;padding:4px 0}.x{text-decoration:line-through;opacity:.5}</style>\n<input id=\"i\" placeholder=\"New task\" style=\"padding:8px;border-radius:8px;border:1px solid #cbd5e1\">\n<ul id=\"l\"></ul>\n<script>\n  i.addEventListener(\"keydown\", (e) => {\n    if (e.key !== \"Enter\" || !i.value.trim()) return;\n    const li = document.createElement(\"li\"); li.textContent = i.value.trim();\n    li.onclick = () => li.classList.toggle(\"x\"); l.append(li); i.value = \"\";\n  });\n</script>")
    add("formvalid", ["form validation", "validate form", "validate input", "required field"], "Form validation", "The browser checks for you. You only pick the message!", None, None, "<form onsubmit=\"event.preventDefault(); alert('Sent!')\" style=\"font-family:system-ui;display:grid;gap:8px;max-width:260px\">\n  <input type=\"email\" required placeholder=\"Email\">\n  <input type=\"password\" required minlength=\"8\" placeholder=\"Password (8+)\">\n  <button>Sign up</button>\n</form>")
    add("animate", ["animation", "animate", "bounce", "keyframes", "pulse"], "A CSS animation", "`@keyframes` describes the motion, `animation` plays it!", None, None, "<style>\n  .dot { width: 40px; height: 40px; border-radius: 50%; background: #06b6d4; margin: 30px; animation: bounce .8s ease-in-out infinite alternate; }\n  @keyframes bounce { to { transform: translateY(-24px); background: #f97316; } }\n</style>\n<div class=\"dot\"></div>")
    add("loops", ["for loop", "loop", "loops", "while loop", "repeat", "iterate"], "Loops (for, while, over a list)", "Three loops you will use every day!", "// count to 5\nfor (let i = 1; i <= 5; i++) console.log(i);\n\n// over a list\nfor (const fruit of [\"apple\", \"pear\"]) console.log(fruit);\n\n// until something is true\nlet n = 3;\nwhile (n > 0) { console.log(n); n--; }", "# count to 5\nfor i in range(1, 6):\n    print(i)\n\n# over a list\nfor fruit in [\"apple\", \"pear\"]:\n    print(fruit)\n\n# until something is true\nn = 3\nwhile n > 0:\n    print(n)\n    n -= 1")
    add("mapfilter", ["map", "filter", "reduce", "map filter", "transform list", "filter list", "filter array"], "Map, filter and reduce", "Three tools that replace most loops!", "const nums = [1, 2, 3, 4, 5];\nconst doubled = nums.map((n) => n * 2);          // [2, 4, 6, 8, 10]\nconst evens = nums.filter((n) => n % 2 === 0);   // [2, 4]\nconst total = nums.reduce((a, b) => a + b, 0);   // 15", "nums = [1, 2, 3, 4, 5]\ndoubled = [n * 2 for n in nums]\nevens = [n for n in nums if n % 2 == 0]\ntotal = sum(nums)")
    add("trycatch", ["try catch", "error handling", "handle errors", "exception", "exceptions"], "Handle errors (try / catch)", "Catch what can fail, and always clean up in `finally`!", "try {\n  const data = JSON.parse(text);\n  console.log(data);\n} catch (err) {\n  console.error(\"Bad JSON:\", err.message);\n} finally {\n  console.log(\"always runs\");\n}", "import json\n\ntry:\n    data = json.loads(text)\n    print(data)\nexcept json.JSONDecodeError as err:\n    print(\"Bad JSON:\", err)\nfinally:\n    print(\"always runs\")")
    add("hello", ["hello world", "first program", "print hello"], "Hello, world", "Where everybody starts!", "console.log(\"Hello, world!\");", "print(\"Hello, world!\")", "<h1 style=\"font-family:system-ui\">Hello, world!</h1>")
    add("asyncawait", ["async await", "asynchronous", "promise", "promises", "async"], "Async / await with several requests", "`Promise.all` runs them at the same time!", "async function loadAll(urls) {\n  const responses = await Promise.all(urls.map((u) => fetch(u)));\n  return Promise.all(responses.map((r) => r.json()));\n}")
    add("sqlselect", ["sql", "select query", "database query"], "A SQL query with join and group", "Count orders per customer, biggest first!", "-- (SQL)\nSELECT c.name, COUNT(o.id) AS orders, SUM(o.total) AS spent\nFROM customers c\nJOIN orders o ON o.customer_id = c.id\nGROUP BY c.id\nORDER BY spent DESC\nLIMIT 10;")
    def codeMatch(text):
        low = " " + text.toLowerCase().replace(regex(r"[^a-z0-9+#' -]+", "g"), " ").replace(regex(r"\s+", "g"), " ") + " "
        best = None
        bs = 0
        def each_c(c):
            s = 0
            def each_k(k):
                if low.indexOf(" " + k + " ") >= 0 or low.indexOf(" " + k + "s ") >= 0:
                    s += 3 if k.indexOf(" ") > 0 else 2
                elif k.length > 5 and low.indexOf(" " + k.slice(0, -1)) >= 0:
                    s += 1
            c.kw.forEach(each_k)
            if s > bs:
                bs = s
                best = c
        CODE.forEach(each_c)
        return best if bs >= 2 else None
    CODE_RE = regex(r"(?:\b(javascript|python|js|html|css|sql|typescript)\b.{0,60}\b(write|make|create|show|give|how|example|build)\b|\b(write|make|create|show|give|how|build)\b.{0,60}\b(javascript|python|js|html|css|sql|typescript)\b|\b(code|coding|function|script|snippet|program|algorithm|regex|javascript|js|python|html|css|sql|programming|class|method|loop|array|button|webpage|web page|layout|animation|dark mode)\b.{0,60}\b(write|make|create|show|give|how|example|need|want|build)\b|\b(write|make|create|show|give|build|code)\b.{0,50}\b(function|code|script|snippet|program|algorithm|regex|html|css|javascript|python|loop|array|counter|timer|modal|tabs|todo|to-?do|grid|layout|animation|form)\b|\bhow (do|can|to|would) (i|you|we)?\s*\w*\s*(in|with|using)?\s*(javascript|python|js|html|css)\b|^\s*\/code\b|\b(debounce|throttle|fizz ?buzz|palindrome|fibonacci|quick ?sort|binary search|deep (clone|copy)|event delegation)\b)", "i")
    lastCode = None
    def langOf(text, fallback):
        l = text.toLowerCase()
        if regex(r"\b(python|py)\b", "").test(l):
            return "py"
        if regex(r"\b(javascript|js|node|typescript|ts)\b", "").test(l):
            return "js"
        if regex(r"\b(html|css|webpage|web page)\b", "").test(l):
            return "html"
        return fallback or None
    def code(text):
        again = lastCode and regex(r"^\s*(now |and |also |what about |show it |do it |same |write it |try it )?(in |with |using |as )?(python|py|javascript|js|html)( too| please| instead)?\s*[?!.]*$", "i").test(text)
        c = lastCode.c if again else codeMatch(text)
        if not c:
            return None
        lang = langOf(text, None if again else None) or ("js" if c.js else ("py" if c.py else "html"))
        if not c[lang]:
            alt = "js" if c.js else ("py" if c.py else "html")
            lang = alt
        src = c[lang]
        nm = regex(r"\b(?:called|named|name it)\s+([a-zA-Z_]\w*)", "").exec(text)
        fn = regex(r"function\s+([A-Za-z_]\w*)|def\s+([A-Za-z_]\w*)|const\s+([A-Za-z_]\w*)\s*=", "").exec(src)
        if nm and fn:
            old = fn[1] or fn[2] or fn[3]
            src = src.split(RegExp("\\b" + old + "\\b", "g")).join(nm[1])
        other = (regex(r"(?:^|[\s(])(c\+\+|c#|java|rust|golang|php|ruby|swift|kotlin|typescript|perl|lua)(?=$|[\s?!.,)])", "i").exec(text) or [])[1] or ""
        lastCode = {"c": c, "lang": lang}
        def keep_l(l):
            return c[l] and l != lang
        langs = ["js", "py", "html"].filter(keep_l)
        return {"id": c.id, "title": c.title, "note": c.note, "lang": lang, "src": src, "langs": langs, "other": other}
    # =========================================================== 3. chat with memory
    JOKES = ["Why do programmers prefer dark mode? Because light attracts bugs!", "There are 10 kinds of people: those who understand binary and those who do not!", "A SQL query walks into a bar, sees two tables and asks: \"Can I join you?\"", "Why did the developer go broke? He used up all his cache!", "I would tell you a UDP joke, but you might not get it!", "How many programmers does it take to change a light bulb? None, that is a hardware problem!", "Why was the JavaScript developer sad? He did not know how to null his feelings!", "What is a bear's favorite editor? Vim, because it has such a deep growl curve!", "I asked my notes app for a joke. It said: \"Untitled\"!", "Why do Keydown chips never get lonely? They always come in a bubble!", "A programmer's partner says: \"Go to the store and get a loaf of bread. If they have eggs, get a dozen.\" He came home with 12 loaves!", "Why did the array break up with the loop? It felt like they were going in circles!", "Debugging: being the detective in a crime movie where you are also the murderer!", "Why did the function stay calm? It always returned!", "What did the CSS say to the HTML? \"Looking good today!\""]
    RIDDLES = [["What has keys but cannot open locks?", "A keyboard!"], ["What gets bigger the more you take away from it?", "A hole!"], ["What can you catch but not throw?", "A cold!"], ["I speak without a mouth and hear without ears. What am I?", "An echo!"], ["What has a head and a tail but no body?", "A coin!"], ["The more you have of me, the less you see. What am I?", "Darkness!"], ["What goes up but never comes down?", "Your age!"], ["What has many teeth but cannot bite?", "A comb!"]]
    QUOTES = ["Small steps, taken every day, build the tallest towers!", "A first draft only has to exist, you can make it good afterwards!", "Done is a wonderful feature!", "Every expert once wrote a terrible first note!", "Take a breath, drink some water, then write the next sentence!", "You do not need to see the whole staircase, just the next step!", "Curiosity is the best tool in the toolbox!"]
    PICKS = {"color": ["cyan", "sunset orange", "forest green", "a deep ocean blue"], "food": ["honey, naturally!", "berries and a very large salmon!"], "language": ["JavaScript, because it runs everywhere a chip does!", "Python, because it reads like a friendly note!"]}
    lastJoke = -1
    riddle = None
    lastChat = None
    CHAT_RE = {"name": regex(r"\b(?:my name is|call me|i am called|people call me)\s+([a-z][a-z' -]{0,20})", "i"), "whoami": regex(r"^\s*(what(?:'s| is) my name|who am i|do you know my name|do you remember my name)\b", "i"), "remember": regex(r"^\s*(?:please )?(?:remember|keep in mind|don't forget|dont forget)(?: that)?\s+(.{3,160})$", "i"), "recall": regex(r"\b(what do you remember|what did i (?:tell|say to) you|what have i told you|list my notes about me|what do you know about me)\b", "i"), "forget": regex(r"\b(forget (?:everything|all|what i said|my name)|clear (?:your )?memory|delete (?:your )?memory)\b", "i"), "joke": regex(r"\b(joke|jokes|make me laugh|something funny)\b", "i"), "riddle": regex(r"\b(riddle|brain ?teaser|puzzle me)\b", "i"), "giveup": regex(r"^\s*(i give up|answer|what'?s the answer|tell me the answer|what is it|idk|no idea)\b", "i"), "coin": regex(r"\b(flip|toss) (a |the )?coin\b|\bheads or tails\b", "i"), "dice": regex(r"\b(roll|throw) (a |the |some )?(die|dice|d(\d+))\b", "i"), "random": regex(r"\brandom number( between (\d+) and (\d+))?\b", "i"), "choose": regex(r"^\s*(?:pick|choose|decide|help me choose)(?: between| from)?[:\s]+(.+\bor\b.+)$", "i"), "quote": regex(r"\b(motivate me|inspire me|inspiration|cheer me up|encourage me|motivation|(?:an? )?(?:inspirational|motivational) quote|quote of the day)\b", "i"), "feel": regex(r"\b(?:i am|i'm|im|feeling|i feel)\s+(?:so |really |very |a bit |kinda |super )?(bored|sad|tired|stressed|anxious|happy|excited|lonely|angry|sleepy|nervous|proud|overwhelmed)\b", "i"), "fav": regex(r"\b(?:what(?:'s| is) your|your) (?:favou?rite|fav) (color|colour|food|language|animal|style|chip|number|season)\b", "i"), "can": regex(r"\b(what can you do|what do you do|what are you good at|your skills|what are your abilities|can you code|can you program|can you chat|can you make styles|what can i ask)\b", "i"), "how": regex(r"\b(how do you work|how (?:are|were) you (?:made|built|trained)|are you (?:an? )?(?:ai|llm|chatgpt|neural|language model|real)|what (?:model|are you built on)|are you smart|are you alive|do you have feelings|can you learn)\b", "i")}
    AGAIN = {"joke": "tell me a joke", "riddle": "give me a riddle", "coin": "flip a coin", "dice": "roll a die", "quote": "inspire me"}
    def chat(text):
        t = text.trim()
        let m
        if lastChat and AGAIN[lastChat] and regex(r"^\s*(another|again|one more|more|next|haha|lol)\b[\s!?.]*$", "i").test(t):
            t = AGAIN[lastChat]
        if (m := CHAT_RE.name.exec(t)) and not regex(r"\b(is|are)\b.*\?", "").test(t):
            def replace_c_2(c):
                return c.toUpperCase()
            const n = m[1].trim().replace(regex(r"\b(and|but|i|so)\b.*$", "i"), "").trim().replace(regex(r"\b\w", "g"), replace_c_2)
            if n:
                mem.set("name", n)
                return {"md": "Nice to meet you, ++C}" + n + "++! I will remember your name on this device. You can ask me \"what is my name?\" any time!", "actions": [{"kind": "ask", "label": "What can you do?", "icon": "help", "text": "What can you do?"}]}
        if CHAT_RE.whoami.test(t):
            const n = mem.get("name", "")
            return {"md": "You are ++C}" + n + "++, of course! I remembered it!" if n else "I do not know yet! Tell me with \"my name is ...\" and I will remember!", "actions": []}
        if CHAT_RE.forget.test(t):
            mem.set("name", "")
            mem.set("notes", [])
            return {"md": "Done, I forgot everything you told me! Fresh start!", "actions": []}
        if (m := CHAT_RE.remember.exec(t)) and not regex(r"^(that|how|what|why|to)\b", "i").test(m[1]) or (m := CHAT_RE.remember.exec(t)):
            const notes = mem.get("notes", [])
            notes.push(m[1].replace(regex(r"[.!?]+$", ""), ""))
            mem.set("notes", notes.slice(-30))
            return {"md": "Got it, I will remember that #C#" + m[1].replace(regex(r"[#`]", "g"), "").replace(regex(r"[.!?]+$", ""), "") + "#! Ask \"what do you remember?\" whenever you like!", "actions": []}
        if CHAT_RE.recall.test(t):
            const n = mem.get("name", "")
            const notes = mem.get("notes", [])
            if not n and not notes.length:
                return {"md": "I do not know anything about you yet! Tell me your name (\"my name is ...\") or say \"remember that ...\" and I will keep it on this device!", "actions": []}
            def map_x(x):
                return "- " + x
            return {"md": "Here is what I remember" + (" about ++C}" + n + "++" if n else "") + ":\n\n" + (notes.map(map_x).join("\n") if notes.length else "- nothing else yet") + "\n\n-# Only stored on this device. Say \"forget everything\" to clear it!", "actions": [{"kind": "ask", "label": "Forget everything", "icon": "trash", "text": "Forget everything"}]}
        if riddle and CHAT_RE.giveup.test(t):
            const a = riddle[1]
            riddle = None
            return {"md": "The answer is ++Y##" + a.replace(regex(r"!$", ""), "") + "++! Did you get it?", "actions": [{"kind": "ask", "label": "Another riddle", "icon": "sparkle", "text": "Give me a riddle"}]}
        if CHAT_RE.riddle.test(t) or lastChat == "riddle" and regex(r"^\s*(another|again|one more|more|next)\b", "i").test(t):
            riddle = RIDDLES[rnd(RIDDLES.length)]
            lastChat = "riddle"
            return {"md": "Riddle time! #C#" + riddle[0] + "#", "actions": [{"kind": "ask", "label": "I give up", "icon": "help", "text": "I give up"}, {"kind": "ask", "label": "Another riddle", "icon": "sparkle", "text": "Give me a riddle"}]}
        if CHAT_RE.joke.test(t) or lastChat == "joke" and regex(r"^\s*(another|again|one more|more|next|haha|lol)\b", "i").test(t):
            let i
            do:
                i = rnd(JOKES.length)
            while i == lastJoke and JOKES.length > 1
            lastJoke = i
            lastChat = "joke"
            return {"md": JOKES[i], "actions": [{"kind": "ask", "label": "Another joke", "icon": "sparkle", "text": "Another joke"}, {"kind": "ask", "label": "A riddle", "icon": "help", "text": "Give me a riddle"}]}
        if CHAT_RE.coin.test(t):
            lastChat = "coin"
            return {"md": "I flipped it... ++Y##" + ("Heads" if Math.random() < 0.5 else "Tails") + "++!", "actions": [{"kind": "ask", "label": "Flip again", "icon": "sparkle", "text": "Flip a coin"}]}
        if (m := CHAT_RE.dice.exec(t)):
            const n = Math.min(1000, +m[4]) if m[4] else 6
            lastChat = "dice"
            return {"md": "I rolled a d" + n + "... ++Y##" + (1 + rnd(n)) + "++!", "actions": [{"kind": "ask", "label": "Roll again", "icon": "sparkle", "text": "Roll a die"}]}
        if (m := CHAT_RE.random.exec(t)):
            const a = +m[2] if m[2] else 1
            b = +m[3] if m[3] else 100
            lo = Math.min(a, b)
            hi = Math.max(a, b)
            return {"md": "Your random number is ++Y##" + (lo + rnd(hi - lo + 1)) + "++ (from " + lo + " to " + hi + ")!", "actions": []}
        if (m := CHAT_RE.choose.exec(t)):
            def map_x_2(x):
                return x.replace(regex(r"[?!.]+$", ""), "").trim()
            opts = m[1].split(regex(r"\s*(?:,|\bor\b)\s*", "i")).map(map_x_2).filter(Boolean)
            if opts.length > 1:
                return {"md": "I pick ++Y##" + opts[rnd(opts.length)] + "++! Trust the bear!", "actions": [{"kind": "ask", "label": "Pick again", "icon": "sparkle", "text": t}]}
        if CHAT_RE.quote.test(t):
            lastChat = "quote"
            return {"md": "#C#" + QUOTES[rnd(QUOTES.length)] + "#", "actions": [{"kind": "ask", "label": "Another one", "icon": "sparkle", "text": "Inspire me"}]}
        if (m := CHAT_RE.feel.exec(t)):
            f = m[1].toLowerCase()
            who = mem.get("name", "")
            nm = ", " + who if who else ""
            R = {"bored": ["Bored" + nm + "? Let us fix that! I can tell you a joke, give you a riddle, or you can invent a brand new Keydown style with me!", ["Tell me a joke", "Give me a riddle", "Create a neon pink pill style"]], "sad": ["I am sorry you feel sad" + nm + ". I am only a small bear program, but I am here! Maybe a tiny win helps: write one sentence in a note, or hear something kind?", ["Inspire me", "Tell me a joke"]], "tired": ["Tired" + nm + "? Rest is productive too! If you must write, I can draft a document for you so you only have to edit it!", ["Write a to-do list", "Inspire me"]], "stressed": ["Take one slow breath" + nm + ". Then let us shrink the problem: write down the three things on your mind and I will help you order them!", ["Write a checklist", "Inspire me"]], "anxious": ["That sounds hard" + nm + ". One thing at a time: want me to turn what is on your mind into a small checklist?", ["Write a checklist"]], "happy": ["That is wonderful" + nm + "! Let us use the good mood: shall we make something fun, like a new style?", ["Create a rainbow pill style", "Tell me a joke"]], "excited": ["Ooh, I love that energy" + nm + "! What are we making?", ["Create a glossy gold style", "Write a project plan"]], "lonely": ["You are not alone" + nm + ", I am right here! I am a small program, but I enjoy the company. Want to chat, or play a riddle?", ["Give me a riddle", "Tell me a joke"]], "angry": ["That sounds frustrating" + nm + ". Let it out, then try this: write what annoyed you in a note, and delete it afterwards!", ["Inspire me"]], "sleepy": ["Sleepy" + nm + "? A short walk and a glass of water work wonders!", ["Inspire me"]], "nervous": ["Nerves mean it matters" + nm + "! Do you want help preparing? I can write a checklist or a plan!", ["Write a checklist"]], "proud": ["You should be proud" + nm + "! Tell me what you did!", []], "overwhelmed": ["Overwhelmed" + nm + "? Let us make the pile smaller: I can turn it into a checklist or a plan with small steps!", ["Write a checklist", "Write a plan"]]}
            r = R[f]
            def map_x_3(x):
                return {"kind": "ask", "label": x, "icon": "sparkle", "text": x}
            return {"md": r[0], "actions": r[1].map(map_x_3)}
        if (m := CHAT_RE.fav.exec(t)):
            w = m[1].toLowerCase().replace("colour", "color")
            L = {"color": "My favorite color is ++C}cyan++, obviously! It is the color of my fur-trimmed scarf!", "food": "Salmon and honey, in that order! What is yours?", "language": "I like JavaScript, because it runs right in the chat, and Python, because it reads like a friendly note!", "animal": "Bears, naturally! Second place goes to otters!", "style": "The Gel Bubble chip `#C#text#`! It is where I started, and it looks great on every page!", "chip": "Gel Bubble! #C#Bubble# is a classic!", "number": "Seven! It always feels lucky!", "season": "Autumn! Cozy notes, warm drinks and falling leaves!"}
            return {"md": L[w] or "I do not have a favorite there yet!", "actions": []}
        if CHAT_RE.can.test(t):
            return {"md": "Here is what I can do:\n\n- ++C}Write documents++: plans, notes, letters, guides and 40+ more kinds\n- ++C}Make Keydown styles++: describe one (\"a glossy red pill\") and I build a real `@style` for you with a live preview\n- ++C}Write code++: JavaScript, Python, HTML and CSS from a shelf of patterns I know well, some you can run right here\n- ++C}Answer questions++ about Keydown and the Radii Office apps, plus a checked shelf of facts\n- ++C}Summarize++ your page or a pasted text\n- ++C}Chat++: jokes, riddles, dice, quotes, and I remember your name if you tell me\n\n-# I am a small program, not a giant neural network: when I do not know something I say so instead of guessing!", "actions": [{"kind": "ask", "label": "Make me a style", "icon": "sparkle", "text": "Create a glossy red pill style"}, {"kind": "ask", "label": "Write some code", "icon": "file", "text": "Write a debounce function"}, {"kind": "ask", "label": "Tell me a joke", "icon": "sparkle", "text": "Tell me a joke"}]}
        if CHAT_RE.how.test(t):
            return {"md": "Good question, and I will be honest! I am a ++Y##small program++, not a giant AI model. I have three tiny trained helpers (one picks the kind of document you want, one searches my facts, one searches the docs), plus rules and shelves of patterns that people wrote for me. I cannot learn from our chat, I only remember a name and notes if you ask me to, on this device. That is why I never make facts up!", "actions": [{"kind": "ask", "label": "What can you do?", "icon": "help", "text": "What can you do?"}]}
        return None
    # =========================================================== router
    def intent(text):
        t = String(text or "").trim()
        if not t:
            return None
        # the built-in newer styles are answered from the shelf, not designed from scratch
        if regex(r"\b(bingo|liquid pool|dual.?edge|lens chips?|game chips?|sea.?glass|gel cling|milky|milk gel|lacquer|papercut|prism capsule|jelly bubble)\b", "i").test(t) and not regex(r"\b(called|custom|my own|own style)\b", "i").test(t):
            return None
        asking = regex(r"^\s*(how|what|where|why|which|who|does|is|are|do|can i|could i|should i)\b", "i").test(t) and not regex(r"\b(new|custom|my own|own style)\b", "i").test(t)
        docWord = regex(r"\b(document|essay|letter|report|plan|readme|article|blog|guide|notes|summary|proposal|resume|email|newsletter)\b", "i").test(t) and not regex(r"\b(function|script|snippet|program|algorithm|regex|code)\b", "i").test(t)
        kdTalk = docWord or regex(r"\b(keydown|gel|highlighter|syntax|chip styles?)\b", "i").test(t) and not regex(r"\b(css|javascript|python|html|js)\b", "i").test(t)
        if regex(r"^\/style\b", "i").test(t) or STYLE_RE.test(t) and not asking or lastStyle and STYLE_TWEAK.test(t) and t.split(regex(r"\s+", "")).length < 9 and regex(r"\b(it|style|chip|pill|that|this|color|border|glow|shadow)\b", "i").test(t) and not CODE_RE.test(t):
            return "style"
        if regex(r"^\/code\b", "i").test(t) or CODE_RE.test(t) and not kdTalk or not kdTalk and codeMatch(t) and regex(r"\b(write|make|create|show|give|build|how|example|code)\b", "i").test(t) or lastCode and regex(r"^\s*(now |and |also |what about |show it |do it |same |write it |try it )?(in |with |using |as )?(python|py|javascript|js|html)( too| please| instead)?\s*[?!.]*$", "i").test(t):
            if codeMatch(t) or lastCode and regex(r"^\s*(now |and |also |what about |show it |do it |same |write it |try it )?(in |with |using |as )?(python|py|javascript|js|html)", "i").test(t):
                return "code"
            return "code" if regex(r"\b(function|code|script|snippet|program|algorithm|regex|loop|javascript|python|js|html|css|sql|array|class)\b", "i").test(t) else None
        forin k in CHAT_RE:
            if CHAT_RE[k].test(t):
                if k == "name" and regex(r"\?\s*$", "").test(t):
                    continue
                if k == "riddle" and regex(r"\bpuzzle\b", "").test(t) and regex(r"\b(jigsaw|sudoku|crossword)\b", "").test(t):
                    continue
                return "chat"
        if lastChat and regex(r"^\s*(another|again|one more|more|next|haha|lol)\b[\s!?.]*$", "i").test(t):
            return "chat"
        return None
    def codeTitles():
        def map_c(c):
            return c.title
        return CODE.map(map_c)
    def add_pattern(o):
        return CODE.push(o)
    def code_count():
        return CODE.length
    def remember_2():
        return {"name": mem.get("name", ""), "notes": mem.get("notes", [])}
    root.LibSkills = {"shelf": CODE, "addPattern": add_pattern, "codeTitles": codeTitles, "intent": intent, "style": style, "code": code, "chat": chat, "parseStyle": parseStyle, "buildStyle": buildStyle, "codeCount": code_count, "remember": remember_2}
fn_root_3f81(window if typeof(window) != "undefined" else globalThis)
