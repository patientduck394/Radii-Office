# radix: js
# Ask Lib (Unlicense / CC0): Lib, the nerdy bear, answers questions about Keydown.
# Lib "trains" on Keydown when you first open him: he reads the chip catalog (kdcatalog.js, made from Keydown.guide()) and a set of hand-written Keydown topics,
# builds a small search index, and then answers by name ("Gel Bubble Chip"), by syntax (#C#text# or ++R+text++) or by topic ("how do I make a heading").
# Every answer is written in Keydown and drawn with the real Keydown engine, so the examples are live chips. Nothing leaves your browser.
def fn_root_j1oz(root):
    use strict
    FB = root.Flowbin
    UI = FB.ui
    h = UI.h
    ico = UI.ico
    Lib = (FB.lib := {})
    # ---------- what Lib knows by heart ----------
    def T(name, keys, text, sample):
        return {"name": name, "keys": keys, "text": text, "sample": sample}
    TOPICS = [T("Headings", "heading headings title h1 h2 h3 header mega big subtext small dim", "Start a line with `#` marks. One `#` is the biggest heading, six `######` the smallest.\n\n```\n# Heading 1\n## Heading 2\n### Heading 3\n#= Mega header\n-# A small dim line\n```\n\nIn Flowbin headings are always plain: they keep their size and weight but have no color or decoration. `#=` makes a mega header and `-#` a small dim line.", "## Heading 2\n"), T("Bold and italic", "bold italic emphasis strong slant", "Wrap words in `**double stars**` for **bold** and `*single stars*` for *italic*. Press Ctrl B or Ctrl I in the editor to wrap the selection.", "**bold** and *italic*"), T("Underline, strike and wavy", "underline strike strikethrough through wavy squiggle line under", "Three line styles that are Keydown only:\n\n- `__underlined__` gives __underlined__\n- `-_struck through_-` gives -_struck through_-\n- `~_wavy_~` gives ~_wavy_~", "__underlined__ -_struck_- ~_wavy_~"), T("Highlights and pens", "highlight highlighter pen marker annotate ink select box bracket brackets underline strike pens", "The Gel pens mark words in 13 colors. Put the color letter between `#` marks:\n\n- `#Y#highlight##` is a gel highlight\n- `#R#underline#_` underlines, `#R#strike#~` strikes through\n- `#B#box#=` draws a box, `#G#text#]` adds corner brackets, `#P#select#-` selects\n- `#R(ink)` writes in colored ink\n\nColors: R red, O orange, Y yellow, G green, C cyan, B blue, P purple, K pink and more.", "#Y#highlight## #R#box#= #B(ink)"), T("Chips", "chip chips pill label tag colorful gel aero jelly families", "Chips are small colored labels around your words, and Keydown has hundreds of families: Bubble `#C#text#`, Aero `++C+text++`, Gel orb `=Y=text=Y=`, Jelly `#/C/text/` and many more. Each family comes in about 16 colors. The color is a letter like `R` red, `O` orange, `Y` yellow, `G` green, `C` cyan, `B` blue, `P` purple.\n\nPress the **Chips** button in the editor to browse every style, hover a circle for its name and click it to see the same style in other colors.", "#C#bubble# ++O+aero++ #/G/jelly/"), T("Lists and bullets", "list lists bullet bullets numbered checklist todo task indent", "Lists start with a mark:\n\n```\n- a bullet\n+ another style\n. and another\n1. a numbered step\n- [ ] a checklist item\n- [x] a finished one\n|one indent step\n```\n\nThe bullet marks `- + . ~ =` each have their own look.", "- one\n- two\n- [ ] tick me"), T("Quotes and callouts", "quote quotes blockquote callout note tip warning alert box aside", "Start a line with `>` for a quote. Other marks give styled quotes: `!>` warning, `?>` question, `>>` aside, `%>` success, and more (the Quote menu in the editor lists all 15).\n\nFor bigger boxes use blocks:\n\n```\n::note Heads up\nSome text.\n::end\n```\n\n`::tip` and `::warning` work the same way.", "> A quote\n!> A warning"), T("Code", "code fence monospace snippet terminal inline", "Use backticks for `inline code`. For a block, fence it with three backticks and add a language and optionally a style and a title: ` ```js{terminal|app.js} `. Fenced blocks keep every character exactly as you typed it.", "`inline code`"), T("Tables", "table tables rows columns grid csv", "Write rows between pipes and add a separator row under the header:\n\n```\n| Name | Role |\n|---|---|\n| Ann | Lead |\n```\n\nIn a Flowbin database you can also publish rows as a form or JSON.", "| A | B |\n|---|---|\n| 1 | 2 |"), T("Math", "math latex equation formula $ formulae", "Put LaTeX between dollar signs: `$x^2 + y^2 = z^2$` for inline math and `$$ ... $$` for a display equation.", "$x^2 + y^2 = z^2$"), T("Links and page links", "link links url page wiki backlink reference", "Link to a page in your workspace with double brackets: `[[Page title]]`. Link to the web with `[words](https://example.com)`. Flowbin keeps a Backlinks list for every page.", "[[Welcome to Flowbin]]"), T("Blocks", "block blocks columns accordion agenda toc contents date divider page break pagebreak foldout", "Blocks start with `::`. Some one-liners: `::toc 3 Contents`, `::date`, `::pagebreak`, `::divider{gel|Section}`. Some wrap text until `::end`: `::columns 2` (split with `|||`), `::accordion` (with `@item Question`), `::agenda`, `::note`, `::tip`, `::warning`. The Blocks menu in the editor inserts them for you.", "::date"), T("Newest chips and highlights", "new newest newer latest recent bingo game milk milky pool floor lens edge sea glass cling prism jelly lacquer papercut percent family", "The newest chips are written `%family.color(text)`: a percent sign, the family, a dot, a color letter and your words in brackets.\n\n- `%bingo.C(text)` Gel Bingo: %bingo.C(Aa)\n- `%game.G(text)` Gel Game: %game.G(Aa)\n- `%milk.R(text)` Milky Gel: %milk.R(Aa)\n- `%floor.B(text)` Liquid Pool: %floor.B(Aa)\n- `%edge.O(text)` Glass Lens: %edge.O(Aa)\n- `%sea.C(text)` Sea-Glass: %sea.C(Aa)\n- `%cling.P(text)` Gel Cling: %cling.P(Aa)\n- `%prism.1(text)` Prism Capsule: %prism.1(Aa)\n- `%jelly.R(text)` Jelly Bubble: %jelly.R(Aa)\n\nThere are also two new highlights: `#C.lacquer(text)` gives #C.lacquer(Lacquer) and `#Y.papercut(text)` gives #Y.papercut(Papercut).", "%bingo.C(Bingo) %game.G(Game) %milk.R(Milk) %sea.C(Sea) #Y.papercut(Papercut)"), T("Badges", "badge badges status label icon", "A badge is a little pill with an optional icon: `{badge Words | color | style | icon}`. There are 12 colors (blue, sky, teal, green, lime, yellow, orange, red, pink, purple, indigo, gray) and 11 styles (soft, solid, outline, dashed, pill, square, tag, glow, gradient, glass, dot).", "{badge Ready | green | soft}"), T("Spoilers", "spoiler hidden secret reveal", "Hide words until they are clicked with `*sp(secret words)`.", "*sp(the butler did it)"), T("Small text tags", "tag tags sub sup subscript superscript kbd keyboard mono monospace spaced upper lower drop cap boxed mark", "Wrap words in a tag and its closing twin: `{sub}2{/sub}` subscript, `{sup}2{/sup}` superscript, `{kbd}Ctrl{/kbd}` key, `{mono}`, `{mark}`, `{boxed}`, `{spaced}`, `{upper}`, `{lower}` and `{drop}` for a drop cap.", "H{sub}2{/sub}O"), T("Footnotes", "footnote footnotes citation cite abbreviation abbr", "Mark a note with `[^1]` and define it anywhere with `[^1]: the text`. Abbreviations: `*[HTML]: HyperText Markup Language`.", ""), T(".kd files", "kd file files header directive settings plainheaders orientation size page", "A `.kd` file is plain Keydown text. Settings go in `{{key=value}}` lines at the very top, for example `{{size=A4}}`, `{{orientation=landscape}}` and `{{plainheaders=true}}`. Flowbin always draws plain headers.", ""), T("Unique styles", "unique families family numbered styles neon lava", "There are over 4,000 unique styles written as `@family-N@text@`, for example `@neontube-1@glow@`. The Chips picker has a Unique styles page with the families.", "@neontube-1@neon@"), T("Page shortcuts in Flowbin", "shortcut shortcuts keys editor edit slash menu ctrl", "Press Ctrl E to edit a page, `/` for the block menu while writing, Ctrl B and Ctrl I for bold and italic, and Ctrl K for search. The toolbar has menus for text styles, headings, quotes, lists, chips and blocks.", ""), T("Who is Lib", "lib who you bear mascot nerd name yourself", "I am Lib, a bear who reads Keydown for fun. Froggy and Bun are my friends. I know every chip, tag and block by heart, and everything I say is written in Keydown too.", "")]
    # ---------- training: build the index ----------
    STOP = Set("a an the is are was be to of in on for and or what whats how do does did i you me my can could would should make use using show tell about with it its this that please give want need like style styles chip chips syntax code".split(" "))
    def words(s):
        return String(s or "").toLowerCase().replace(regex(r"[^a-z0-9 ]+", "g"), " ").split(regex(r"\s+", "")).filter(Boolean)
    def keyWords(s):
        def keep_w(w):
            return not STOP.has(w)
        return words(s).filter(keep_w)
    def esc(s):
        return String(s).replace(regex(r"[.*+?^${}()|[\]\\]", "g"), "\\$&")
    index = None
    training = None
    CATINFO = {"Core": "the everyday favorites", "Annotate pens": "pens that mark words like a highlighter", "Orbs and bubbles": "round glossy chips", "Gel and glass": "glossy gel chips", "Gel shapes": "gel chips in different shapes", "Gel finishes": "gel chips with special finishes", "Jelly": "wobbly, glossy jelly chips", "Aero chips": "glassy Frutiger Aero chips", "Aero marks": "Aero chips with a little mark on them", "Tickets, tags and keys": "tickets, tags and keycaps", "More chips": "more chip families", "Unique styles": "numbered unique styles", "Text effects": "tags that change how words look", "Applets": "clickable mini apps", "Dev and journal": "developer and journal tags", "Style packs": "big packs of styles", "Badges": "pills with icons"}
    def colorToken(code):
        m = regex(r"[A-Z]{1,2}", "").exec(code.replace(regex(r"text", ""), ""))
        return m[0] if m else ""
    def patternOf(code):
        i = code.indexOf("text")
        if i < 0:
            return None
        pre = code.slice(0, i)
        suf = code.slice(i + 4)
        tok = colorToken(code)
        if not tok:
            return None
        def part(s, first):
            out = ""
            used = first
            rx = RegExp(esc(tok), "g")
            last = 0
            let m
            while (m := rx.exec(s)):
                out += s.slice(last, m.index).split("").map(esc).join("") + ("\\1" if used else "([A-Z]{1,2})")
                used = True
                last = m.index + tok.length
            return {"re": out + s.slice(last).split("").map(esc).join(""), "used": used}
        a = part(pre, False)
        b = part(suf, a.used)
        shape = pre.split(tok).join("C") + "text" + suf.split(tok).join("C")
        return {"re": RegExp("^" + a.re + "(.+?)" + b.re + "$"), "pre": pre, "suf": suf, "shape": shape, "tok": tok, "fixed": pre.split(tok).join("").length + suf.split(tok).join("").length}
    # tags like ~G~text~G~: a name between tildes, your words, and the same name again (the closer is optional for some)
    def tagPattern(n):
        return {"re": RegExp("^~" + esc(n) + "~(.+?)(?:~" + esc(n) + "~)?$"), "pre": "~" + n + "~", "suf": "", "shape": "~" + n + "~text~" + n + "~", "tok": "", "fixed": n.length * 2 + 2 + 99}
    def tagForm(e):
        if e._form:
            return e._form
        n = e.tag
        def bad(c):
            d = document.createElement("div")
            try:
                UI.kd(d, c)
            except Exception as x:
                return True
            return d.innerHTML.includes("~")
        e._form = ["~" + n + "~text~" + n + "~"] if not bad("~" + n + "~hello~" + n + "~") else (["~" + n + "~text"] if not bad("~" + n + "~hello") else ["~" + n + "~text~" + n + "~"])
        return e._form
    async def train_2(onStep):
        if index:
            return index
        if training:
            return training
        async def fn():
            async def say(t, n):
                onStep and onStep(t, n)
                def fn_r(r):
                    return setTimeout(r, 70)
                await Promise(fn_r)
            entries = []
            cats = Map()
            await say("Reading the Keydown topics", TOPICS.length)
            def each_t(t):
                return entries.push({"kind": "topic", "name": t.name, "keys": Set(keyWords(t.name + " " + t.keys)), "topic": t})
            TOPICS.forEach(each_t)
            cat = FB.kdUI.catalog() if typeof(FB.kdUI) != "undefined" and FB.kdUI.catalog else []
            n = 0
            seen = Set()
            for c in cat:
                if c.name == "Badges" or c.name == "Core":
                    continue
                await say("Memorizing " + (c.group or c.name), c.styles.length)
                for s in c.styles:
                    home = c.group or c.name
                    key = s.name + "|" + s.codes[0]
                    if seen.has(key):
                        continue
                    seen.add(key)
                    tm = regex(r"^~([A-Z0-9-]+)~text$", "").exec(s.codes[0])
                    pat = tagPattern(tm[1]) if tm else patternOf(s.codes[0])
                    nice = (FB.kdUI.CORE_NAMES or {})[s.name]
                    const e = {"kind": "style", "name": "The " + s.name + " tag" if tm else nice or s.name, "cat": home, "codes": s.codes, "pat": pat, "tag": tm[1] if tm else "", "core": not not nice, "keys": Set(keyWords(s.name + " " + (nice or "") + " " + home + (" core" if nice else "")))}
                    entries.push(e)
                    n += 1
                    if not cats.has(home):
                        cats.set(home, [])
                    cats.get(home).push(e)
            await say("Learning the badges", 11)
            def each_s(s):
                return entries.push({"kind": "style", "name": s + " badge", "cat": "Badges", "codes": ["{badge text | blue | " + s + "}"], "pat": None, "keys": Set(["badge", "badges", s])})
            ["soft", "solid", "outline", "dashed", "pill", "square", "tag", "glow", "gradient", "glass", "dot"].forEach(each_s)
            # document frequency for weighting
            df = Map()
            def each_e(e):
                def each_k(k):
                    return df.set(k, (df.get(k) or 0) + 1)
                return e.keys.forEach(each_k)
            entries.forEach(each_e)
            index = {"entries": entries, "cats": cats, "df": df, "styles": n, "topics": TOPICS.length}
            await say("All done", 0)
            return index
        training = fn()
        return training
    Lib.train = train_2
    # ---------- finding the answer ----------
    def hash(s):
        x = 0
        for i in range(s.length):
            x = x * 31 + s.charCodeAt(i) >>> 0
        return x
    def pick(arr, seed):
        return arr[seed % arr.length]
    def bySyntax(q):
        m = regex(r"`([^`]+)`", "").exec(q)
        raw = (m[1] if m else q).trim()
        if not regex(r"[^A-Za-z0-9 ]", "").test(raw) or regex(r"\s{2,}", "").test(raw):
            return None
        if not regex("[#+=~^!%?*@_\\-/:.,;&|<>(){}[\\]\"'$]", "").test(raw):
            return None
        best = None
        for e in index.entries:
            if e.kind != "style" or not e.pat:
                continue
            mm = e.pat.re.exec(raw)
            if mm:
                const sc = e.pat.fixed
                if not best or sc > best.sc:
                    best = {"e": e, "sc": sc, "color": "" if e.tag else mm[1], "text": mm[1] if e.tag else mm[2]}
            elif e.tag:
                if raw == e.pat.pre and (not best or e.pat.fixed - 2 > best.sc):
                    best = {"e": e, "sc": e.pat.fixed - 2, "color": "", "text": ""}
            else:
                # just the opening part, for example #C#
                op = e.pat.pre.replace(e.pat.tok, "\u0001")
                if op.length > 1 and raw.length >= 2:
                    def map_c(c):
                        return "([A-Z]{1,2})" if c == "\u0001" else esc(c)
                    r2 = RegExp("^" + op.split("").map(map_c).join("") + "$")
                    m2 = r2.exec(raw)
                    if m2:
                        const sc = e.pat.fixed - 2
                        if not best or sc > best.sc:
                            best = {"e": e, "sc": sc, "color": m2[1], "text": ""}
        if best:
            return best
        # the closest syntax by shape (swap color letters for C and your words for text)
        shapeQ = raw.replace(regex(r"[A-Z]{1,2}", "g"), "C").replace(regex(r"[A-Za-z]{3,}", "g"), "text")
        near = None
        for e in index.entries:
            if e.kind != "style" or not e.pat:
                continue
            s = e.pat.shape.replace(regex(r"[A-Za-z]{3,}", "g"), "text")
            d = sim(shapeQ, s)
            if not near or d > near.d:
                near = {"e": e, "d": d}
        return {"e": near.e, "sc": 0, "near": True} if near and near.d > 0.72 else None
    def sim(a, b):
        if a == b:
            return 1
        n = Math.max(a.length, b.length)
        same = 0
        cfor let i = 0; i < Math.min(a.length, b.length); i += 1:
            if a[i] == b[i]:
                same += 1
        return same / n
    def search(q):
        toks = keyWords(q)
        if not toks.length:
            return []
        N = index.entries.length
        joined = " " + words(q).join(" ") + " "
        def map_e(e):
            sc = 0
            def each_t_2(t):
                if e.keys.has(t):
                    sc += Math.log(1 + N / (index.df.get(t) or 1))
                else:
                    for k in e.keys:
                        if k.length > 3 and t.length > 3 and (k.startsWith(t) or t.startsWith(k)):
                            sc += 0.6 * Math.log(1 + N / (index.df.get(k) or 1))
                            break
            toks.forEach(each_t_2)
            nm = " " + words(e.name).join(" ") + " "
            if joined.includes(nm.replace(regex(r" chips? $", ""), " ")) and words(e.name).length > 1:
                sc += 6
            if joined.includes(nm):
                sc += 3
            return {"e": e, "sc": sc}
        def keep_x(x):
            return x.sc > 0
        def compare_a(a, b):
            return b.sc - a.sc
        res = index.entries.map(map_e).filter(keep_x).sort(compare_a)
        return res
    # the first eight colors of the style, in rainbow order (red, orange, gold, yellow, lime, green, turquoise, teal)
    def chipLine(e, n):
        def map_c_2(c):
            return c.replace(regex(r"text", ""), "Aa")
        return e.codes.slice(0, n or 8).map(map_c_2).join(" ")
    def letters(e):
        def map_c_3(c):
            return colorToken(c)
        return e.codes.map(map_c_3).filter(Boolean)
    def fmtSyntax(e):
        return e.pat.shape if e.pat else e.codes[0]
    # ---------- writing the answer (in Keydown) ----------
    def styleAnswer(hit, q, seed):
        e = hit.e
        intro = pick(["Ooh, good pick!", "Great question!", "Ah, a classic!", "Let me pull that book off my shelf...", "I love this one!", "Fun one!"], seed)
        codes = tagForm(e) if e.tag else e.codes
        syn = codes[0] if e.tag else fmtSyntax(e)
        cl = [] if e.tag else letters(e)
        md = intro + " **" + e.name + "** lives in my *" + e.cat + "* shelf: " + (CATINFO[e.cat] or "a family of styles") + (", and it is one of the **Core** favorites" if e.core else "") + ".\n\n"
        md += "**Syntax:** `" + syn + "`\n"
        if e.tag:
            md += "\n(Put your words where `text` is. This one is a tag, not a color.)\n"
        elif e.pat and e.pat.shape != e.codes[0]:
            md += "\n(Swap `C` for a color letter and `text` for your words.)\n"
        md += "\n**Try it:** " + (codes[0].replace(regex(r"text", ""), "Aa") if e.tag else chipLine(e, 8)) + "\n"
        if cl.length > 1:
            def map_c_4(c):
                return "`" + c + "`"
            md += "\n**Colors (" + cl.length + "):** " + cl.map(map_c_4).join(" ") + " in rainbow order.\n"
        if hit.text:
            raw = codes[0].replace(regex(r"text", ""), hit.text) if e.tag else e.codes[0].split(colorToken(e.codes[0])).join(hit.color or colorToken(e.codes[0])).replace(regex(r"text", ""), hit.text)
            md += "\n**Your version:** `" + raw + "`\n\n**Live:** " + raw + "\n"
        fact = "Core styles are the ones I would use first." if e.cat == "Core" else ("Each unique family has dozens of numbered looks." if e.cat == "Unique styles" else "You can find every style in the **Chips** button, hover a circle to read its name.")
        md += "\n-# " + pick(["Fun fact: ", "Nerd note: ", "Pro tip: "], seed + 1) + fact
        return {"md": md, "actions": [{"label": "Insert", "icon": "plus", "kind": "insert", "text": codes[Math.floor(codes.length / 3)] or codes[0]}, {"label": "Open in Chips", "icon": "sparkles", "kind": "chips", "style": e.name}, {"label": "Copy syntax", "icon": "copy", "kind": "copy", "text": codes[0]}, {"label": "Save to Cheatsheet", "icon": "star", "kind": "save", "text": codes[Math.floor(codes.length / 3)] or codes[0], "name": e.name.replace(regex(r" Chips?$", ""), "")}]}
    def topicAnswer(t, seed):
        intro = pick(["Happy to explain!", "Here is the cheat sheet:", "Let me show you!", "Easy one, take a look:", "Time for some Keydown!"], seed)
        md = intro + " **" + t.name + "**\n\n" + t.text
        if t.sample:
            md += "\n\n**You get:** " + t.sample
        return {"md": md, "actions": [{"label": "Insert example", "icon": "plus", "kind": "insert", "text": t.sample}, {"label": "Copy", "icon": "copy", "kind": "copy", "text": t.sample}] if t.sample else []}
    def overview():
        lines = []
        def each_l(l, c):
            return lines.push("- **" + c + "** (" + l.length + "): " + (CATINFO[c] or ""))
        index.cats.forEach(each_l)
        return {"md": "I have studied **" + index.styles + " chip styles** in " + index.cats.size + " shelves and **" + index.topics + " Keydown topics**. Ask me about any of them!\n\n" + lines.join("\n") + "\n\nTry: *what is a Gel Bubble Chip*, `#C#text#`, *how do I make a table* or *surprise me*.", "actions": []}
    def surprise(seed):
        def keep_e(e):
            return e.kind == "style" and e.cat != "Style packs" and e.cat != "Badges"
        pool = index.entries.filter(keep_e)
        e = pool[(seed + Date.now()) % pool.length]
        r = styleAnswer({"e": e}, "", seed)
        r.md = "Here is a surprise from the shelf!\n\n" + r.md.replace(regex(r"^[^]*?\n\n", ""), "")
        r.md = "Surprise! Meet **" + e.name + "**.\n\n" + r.md.split("\n\n").slice(1).join("\n\n")
        return r
    # small talk: compliments, insults, how are you, who are you, goodbye, sorry
    def social(q, seed):
        t = q.toLowerCase().replace(regex(r"[^a-z0-9' ]+", "g"), " ").replace(regex(r"\s+", "g"), " ").trim()
        if not t or t.split(" ").length > 14:
            return None
        aboutLib = regex(r"\b(you|youre|you're|ur|u|lib|bear|bot)\b", "").test(t) or t.split(" ").length <= 3
        def R(list, acts):
            return {"md": pick(list, seed), "actions": acts or []}
        MORE = [{"kind": "ask", "label": "What do you know?", "icon": "help", "text": "What can you do?"}]
        if aboutLib and regex(r"\b(stupid|dumb|idiot|useless|trash|garbage|suck|sucks|terrible|awful|worst|hate you|shut up|annoying|bad bot|ugly|moron|loser|bad|wrong|rubbish|pathetic|lame|boring)\b", "").test(t) and not regex(r"\b(not|isnt|isn't|never)\s+(stupid|bad|useless)\b", "").test(t):
            return R(["Ouch, that ++O}stung a little++! I am a small bear with a big book, and I do not know everything. Tell me what went wrong and I will ++Y##try again++!", "That is fair, I am #C#still learning#! Tell me what you were looking for and I will dig through my shelves again!", "I hear you! Bad day or bad answer, I am here either way. Ask me again, a bit differently, and I will ++Y##do my best++!", "Okay, okay, I will go back to my ++C}books++! What were you trying to find or write?"], MORE)
        if regex(r"\b(you are|youre|you're|ur|u r|u are)\b.*\b(best|great|awesome|amazing|smart|cool|nice|helpful|good|brilliant|genius|cute|funny|wonderful|fantastic|goat|clever|sweet|kind|perfect|lovely|adorable|the man|a legend|legend)\b|\b(good (bot|bear|boy|job|work|lib)|great (job|work|bear|bot)|nice (job|work|one)|well done|love you|i love lib|i like you|you rock|you rule|you are the best|best (bot|bear|helper)|thank you so much|many thanks|big thanks)\b|^(best|awesome|amazing|brilliant|wow|nice|great|perfect|legend)\b.{0,12}$", "").test(t):
            return R(["Aww, thank you! That made my ++Y##whole day++. Nerding out about ++C}Keydown++ with you is my #O#favorite thing#!", "You are too kind! My ears are turning #PK#pink# under all this fur. Want me to ++Y##write something for you++ or show you a fun style?", "Thank you! I study hard so I can be #G#useful#. Ask me for a ++C}surprise chip++ if you want to celebrate!", "That is so nice of you to say! Back at you, you ask ++Y##great questions++!", "Hehe, thanks! A compliment is worth at least ++O}three honey cakes++ to a bear!"], [{"kind": "ask", "label": "Surprise me", "icon": "sparkle", "text": "Surprise me"}, {"kind": "ask", "label": "Write me a document", "icon": "file", "text": "/write"}])
        if regex(r"^(how are you|how are you doing|how r u|how are u|hows it going|how is it going|whats up|what's up|sup|how do you do|are you ok|you ok|you okay)\b", "").test(t):
            return R(["I am doing #Y.papercut(great), thanks for asking! I just finished reading about ++C}tables++, so I am in a good mood. How about you?", "Wonderful! My shelves are %sea.C(tidy) and my tea is ++O}warm++. What can I help you with today?", "Doing well! A little sleepy, but a good chip question wakes me ++Y##right up++!"], MORE)
        if regex(r"^(who are you|what are you|who is lib|are you (a |an )?(bear|bot|ai|robot|real|human)|what is your name|whats your name|your name)\b", "").test(t):
            return R(["I am %bingo.C(Lib), a nerdy bear who has read all of ++C}Keydown++! I know every chip style, I can explain the syntax, and I can #C.lacquer(write documents) like plans, notes, guides and letters. I am a ++O}small helper++ that runs right here in your browser, not a giant AI!", "%bingo.C(Lib) the bear, at your service! I live in your browser, I have studied Keydown from top to bottom, and I never invent facts when I write a document. I leave a ++Y##yellow chip++ instead!"], MORE)
        if regex(r"^(bye|goodbye|good bye|see you|see ya|cya|good night|goodnight|gtg|later|take care)\b", "").test(t):
            return R(["See you #C.lacquer(soon)! I will be here with my books whenever you need me!", "Goodbye for now! Come back any time, I do not mind being asked the ++C}same thing twice++!", "Take care! Press #C#Ctrl J# when you want me again!"])
        if regex(r"^(sorry|my bad|oops|whoops|excuse me|pardon)\b", "").test(t):
            return R(["No worries at all! Ask me anything, there are #C.lacquer(no bad questions) on my shelves!", "Nothing to be sorry about! Shall we ++C}try again++?"])
        if regex(r"^(lol|haha|hehe|lmao|rofl|funny)\b", "").test(t):
            return R(["Hehe! Bears are funny, it is the ++O}fur++!", "Glad that made you ++Y##smile++!"])
        if regex(r"^(ok|okay|k|alright|sure|yes|yeah|yep|no|nope|nah)$", "").test(t):
            return R(["Alright! Ask me whenever you are ready, I will be right here!", "Okay! Tell me a chip, a syntax or a document to write and I will get going!"], MORE)
        return None
    def reply(qRaw):
        q = String(qRaw or "").trim()
        seed = hash(q.toLowerCase())
        lq = " " + words(q).join(" ") + " "
        if not q:
            return {"md": "Ask me anything about Keydown!", "actions": []}
        if q[0] == "/":
            m = regex(r"^\/(\w+)\s*(.*)$", "").exec(q)
            cmd = m[1].toLowerCase() if m else ""
            arg = m[2].trim() if m else ""
            if cmd == "guide" or cmd == "browse" or cmd == "styles":
                return {"md": "Here is my guide! Pick a shelf, then tap a style to hear all about it.", "guide": arg or "", "actions": []}
            if cmd == "surprise" or cmd == "random":
                return surprise(seed)
            if cmd == "cheatsheet" or cmd == "sheet" or cmd == "favorites":
                return sheetReply()
            if cmd == "save":
                return saveReply(arg)
            if cmd == "help" or cmd == "commands":
                return {"md": "**My commands:**\n\n- `/guide` browse every style by category\n- `/guide jelly` jump to one category\n- `/surprise` a random style\n- `/cheatsheet` open **My Cheatsheet**, your notebook of favorite styles\n- `/save` keep something in it, like `/save %bingo.C(text)`\n- `/summarize` a short summary of your page, your selected text or text you paste\n- `/write` write a document (try *write a project plan for a school garden*)\n- `/help` this list\n\nOr just ask: *what is a Gel Bubble Chip*, `#C#text#` or *how do I make a table*!", "actions": []}
            return {"md": "I do not know the command `/" + cmd + "`! Try `/guide`, `/surprise` or `/help`!", "actions": []}
        if regex(r"^(hi|hello|hey|yo|hiya|good (morning|afternoon|evening))\b", "i").test(q) and q.length < 30:
            return {"md": pick(["Hello there! I am %bingo.C(Lib), the bear who reads ++C}Keydown++ for fun. Ask me about a chip, a syntax like `#C#text#`, or ask me to ++Y##write a document++!", "Hi! %bingo.C(Lib) here, ready to talk ++C}Keydown++. Try *what is a Jelly chip* or paste a syntax!"], seed), "actions": []}
        soc = social(q, seed)
        if soc:
            return soc
        sm = smart(q)
        if sm:
            return sm
        if regex(r"^(thanks|thank you|thx|cool|nice|great|awesome)\b", "i").test(q):
            return {"md": pick(["Anytime! Nerding out about ++C}Keydown++ is my #Y.papercut(favorite hobby)!", "You are welcome! Ask me another one whenever you like, I #C#love# it!"], seed), "actions": []}
        if regex(r"\b(surprise|random|anything)\b", "").test(lq):
            return surprise(seed)
        if regex(r"\b(what (can|do) you|help|categories|shelves|list (all|everything)|everything you know|topics)\b", "").test(lq):
            return overview()
        syn = bySyntax(q)
        if syn and not syn.near:
            return styleAnswer(syn, q, seed)
        res = search(q)
        top = res[0]
        if top and top.sc >= 2:
            main = topicAnswer(top.e.topic, seed) if top.e.kind == "topic" else styleAnswer({"e": top.e}, q, seed)
            def keep_r(r):
                return r.sc >= top.sc * 0.62 and r.e != top.e and r.e.kind == "style"
            more = res.slice(1, 6).filter(keep_r)
            if more.length:
                def map_r(r):
                    return "- " + r.e.codes[0].replace(regex(r"text", ""), "Aa") + " " + r.e.name + " `" + fmtSyntax(r.e) + "`"
                main.md += "\n\n**You might also like:**\n" + more.slice(0, 4).map(map_r).join("\n")
            return main
        if syn and syn.near:
            r = styleAnswer({"e": syn.e}, q, seed)
            r.md = "I do not know that exact syntax, but this is the closest one I have studied:\n\n" + r.md
            return r
        def map_r_2(r):
            return "- " + r.e.name
        close = res.slice(0, 4).map(map_r_2).join("\n")
        return {"md": pick(["Hmm, my shelves are quiet on that one!", "I could not find that in ++C}Keydown++!", "That one ++Y##stumped this bear++!"], seed) + " Try the name of a chip (like *Aero chip*), a syntax (like `++R+text++`) or a topic (like *tables*)." + ("\n\nMaybe:\n" + close if close else ""), "actions": [{"label": "What do you know?", "icon": "lightbulb", "kind": "ask", "text": "what can you do"}]}
    Lib.reply = reply
    Lib.SUGGEST = ["What can you do?", "Create a glossy red pill style", "Write a debounce function", "Write a project plan for a school garden", "What is a Gel Bubble Chip?", "Tell me a joke", "/guide", "Can I train my own AI?"]
    # ---------- writing documents ----------
    # A small trained model (libwrite-model.json, ~240 KB) picks the kind of document, plans it and fills it with what you said, using Keydown carefully.
    # It never invents facts: whatever it cannot know is a yellow placeholder chip. See flowbin/libwrite.js and scripts/train_lib_writer.mjs.
    def MODEL_URL():
        return root.__LIBBASE + "libwrite-model.json" if root.__LIBBASE else "libwrite-model.json?v=20261214b"
    PRE_WRITE = regex(r"^\s*(\/write\b|(?:please |kindly |can you |could you |would you |help me |i need |i want |i would like |i'd like |let's |lets )?(?:write|draft|create|make|prepare|compose|generate|put together|build|produce|give me|plan|outline|summari[sz]e|compare)\b|(?:a|an|my|the)\s+(?:readme|changelog|cover letter|press release|faq)\b)", "i")
    AGAIN = regex(r"^\s*(?:make it |try |do it |write it |give me )?(shorter|longer|more formal|formal|friendlier|more casual|casual|another|again|a different|different|redo|rewrite)\b", "i")
    lastWrite = None
    def ensure_writer():
        return root.LibWrite.load(MODEL_URL()) if root.LibWrite else Promise.reject(Error("The writer is not here."))
    Lib.ensureWriter = ensure_writer
    # ---------- small helpers: arithmetic, unit conversion, dates ----------
    def smart(q):
        LW = root.LibWrite
        if not LW or not LW.calc:
            return None
        seed = hash(q.toLowerCase())
        c = LW.calc(q)
        if c:
            return {"md": pick(["The answer is ++Y##" + c.text + "++!", "That works out to ++Y##" + c.text + "++!", "Easy! " + c.expr + " = ++Y##" + c.text + "++!"], seed) + "\n\n-# " + c.expr + " = " + c.text, "actions": [{"kind": "copy", "label": "Copy answer", "icon": "copy", "text": c.text}]}
        v = LW.convert(q)
        if v:
            return {"md": "Converting! " + v.line.replace(regex(r" is (.+)$", ""), " is ++Y##$1++") + "!", "actions": [{"kind": "copy", "label": "Copy answer", "icon": "copy", "text": v.text}]}
        d = LW.dateQ(q)
        if d:
            def replace_x(x):
                return x.toUpperCase()
            return {"md": "#C#" + d.name.replace(regex(r"^.", ""), replace_x) + "#: ++Y##" + d.text + "++!" if d.name else "It is ++Y##" + d.text + "++!", "actions": []}
        return None
    # ---------- summaries of your document (only your own sentences are used) ----------
    lastSelText = ""
    def on_selectionchange():
        s = getSelection()
        if not s or s.isCollapsed:
            return
        n = s.anchorNode
        if n and n.parentElement and n.parentElement.closest and n.parentElement.closest(".libquick, .libchat"):
            return
        t = String(s)
        if t.length >= 60:
            lastSelText = t
    document.addEventListener("selectionchange", on_selectionchange)
    SUM_RE = regex(r"^\s*(\/summari[sz]e\b|(?:please |can you |could you |kindly )?(?:summari[sz]e|sum up|give me (?:a |the )?(?:summary|tl;?dr)|tl;?dr|shorten)\b|what(?:'s| is) (?:this|the|my) (?:document|page|doc|note|text|file) about)", "i")
    def wants_summary(q):
        return SUM_RE.test(q)
    Lib.wantsSummary = wants_summary
    def currentDocText(inline):
        if inline and inline.length >= 160:
            return {"text": inline, "from": "what you pasted"}
        if lastSelText and lastSelText.length >= 60:
            return {"text": lastSelText, "from": "your selected text"}
        try:
            m = regex(r"^#\/p\/([\w-]+)", "").exec(location.hash or "")
            if m and FB.get:
                p = FB.get(m[1])
                if p and p.body:
                    return {"text": p.body, "from": "the page \"" + (p.title or "Untitled") + "\""}
        except Exception as e:
            # no page
            pass
        try:
            if root.KdModes and root.KdModes.sourceText:
                const t = root.KdModes.sourceText()
                if t and t.trim().length > 20:
                    return {"text": t, "from": "your document"}
        except Exception as e:
            # no doc
            pass
        try:
            c = document.getElementById("wysiwyg-canvas")
            if c and root.kdDoc and root.kdDoc.sourceOf:
                const t = root.kdDoc.sourceOf(c)
                if t and t.trim().length > 20:
                    return {"text": t, "from": "your document"}
        except Exception as e:
            # no doc
            pass
        ta = document.querySelector("textarea.editor, textarea.filein, #composer textarea")
        if ta and ta.value and ta.value.length > 40:
            return {"text": ta.value, "from": "the text you are writing"}
        return None
    lastSum = None
    def summary_flow(text, opts):
        LW = root.LibWrite
        if not LW or not LW.summarize:
            return None
        opts = Object.assign({}, opts or {})
        low = text.toLowerCase()
        if not opts.length:
            opts.length = "short" if regex(r"\b(short|brief|quick|one line|tiny|tl;?dr)\b", "").test(low) else ("long" if regex(r"\b(long|detailed|full|thorough)\b", "").test(low) else "medium")
        inline = text.replace(SUM_RE, "").replace(regex(r"^[\s:,-]+", ""), "").trim()
        src = opts.source or currentDocText(inline)
        if not src:
            return {"md": "I would love to, but I need a document to read! Open a page, ++Y##select some text++ or paste it after " + "`/summarize`" + " and I will pick out the key sentences!", "actions": []}
        r = LW.summarize(src.text, opts)
        if r.empty:
            return {"md": "That is a bit short to summarize, there are not enough full sentences yet! Write a little more and ask me again!", "actions": []}
        lastSum = {"source": src, "opts": opts}
        st = r.stats
        lines = ["Here is a " + "#C#" + opts.length + "# summary of " + src.from + (" (++C}" + r.title.replace(regex(r"[+#]", "g"), "") + "++)" if r.title and src.from.indexOf(r.title) < 0 else "") + "! I only used ++Y##your own sentences++, so nothing in it is made up.", ""]
        lines.push("**In short:** " + r.sentences[0], "")
        def each_x(x):
            return lines.push("- " + x)
        r.sentences.slice(1).forEach(each_x)
        if r.terms.length:
            def map_t(t):
                return "++C}" + t + "++"
            lines.push("", "**Key terms:** " + r.terms.map(map_t).join(" "))
        if r.heads.length > 1:
            lines.push("", "**Sections:** " + r.heads.slice(1, 9).join(", "))
        lines.push("", "-# " + st.words + " words, about " + st.minutes + " min to read, " + st.sections + " section" + ("" if st.sections == 1 else "s") + (", " + st.tasks + " open task" + ("" if st.tasks == 1 else "s") if st.tasks else "") + (", " + st.placeholders + " yellow chip" + ("" if st.placeholders == 1 else "s") + " still to fill in" if st.placeholders else ""))
        def map_x(x):
            return "- " + x
        plain = "## Summary\n\n" + r.sentences.map(map_x).join("\n") + ("\n\nKey terms: " + r.terms.join(", ") if r.terms.length else "") + "\n"
        return {"md": lines.join("\n"), "actions": [{"kind": "insert", "label": "Insert", "icon": "plus", "text": plain}, {"kind": "copy", "label": "Copy", "icon": "copy", "text": plain}, {"kind": "sum", "label": "Shorter", "icon": "minus", "len": "short"}, {"kind": "sum", "label": "Longer", "icon": "plus", "len": "long"}]}
    Lib.summaryFlow = summary_flow
    # ---------- general facts: only from his small checked shelf, otherwise he says he does not know ----------
    def FACTS_URL():
        return root.__LIBBASE + "libfacts.json" if root.__LIBBASE else "libfacts.json?v=20261214b"
    def ensure_facts():
        return root.LibWrite.loadFacts(FACTS_URL()) if root.LibWrite else Promise.reject(Error("no writer"))
    Lib.ensureFacts = ensure_facts
    def is_social(q):
        return not not social(q, 0)
    Lib.isSocial = is_social
    lastFact = None
    def doc_flow(text):
        LW = root.LibWrite
        if not LW or not LW.askDoc:
            return None
        src = currentDocText("")
        if not src or src.text.length < 60:
            return None
        r = LW.askDoc(src.text, text)
        if not r or not r.length:
            return None
        seed = hash(text.toLowerCase())
        def map_x_2(x):
            return "> " + x
        return {"md": pick(["Here is what I found in ", "From ", "Looking through "], seed) + "#C#" + src.from + "#" + (", the closest sentences:" if r.length > 1 else ", the closest sentence:") + "\n\n" + r.map(map_x_2).join("\n\n") + "\n\nI only quote your own words, so nothing is made up!", "actions": [{"kind": "ask", "label": "Summarize it", "icon": "sparkle", "text": "summarize this"}]}
    Lib.docFlow = doc_flow
    def fact_flow(text):
        LW = root.LibWrite
        if not LW or not LW.factsReady():
            return None
        seed = hash(text.toLowerCase())
        more = regex(r"^\s*(tell me more|more( please)?|what else|anything else|another one|go on|and\??|another)\s*[?!.]*$", "i").test(text)
        if more and lastFact:
            n = LW.factNear(lastFact.q, lastFact.shown)[0]
            if n:
                lastFact.shown.push(n.i)
                return {"md": pick(["Here is something close to that! %bingo.C(Fact) ", "There is more! %bingo.C(Fact) ", "Related, from my shelf: %bingo.C(Fact) "], seed) + n.a, "actions": [{"kind": "ask", "label": "Tell me more", "icon": "sparkle", "text": "tell me more"}]}
            return {"md": "That is everything I know about that one! Try another question, or ask for a ++Y##fun fact++!", "actions": [{"kind": "ask", "label": "A fun fact", "icon": "sparkle", "text": "Tell me a fun fact"}]}
        if LW.kdish(text):
            return None
        if regex(r"^\s*(tell me|give me|got|do you have|share)\s+(a |an |some |another )?(fun |random |cool |interesting )?(bear |animal |science |space )?(fact|facts|trivia)\b|^\s*(another|one more) fact\b|^\s*fun fact", "i").test(text):
            bear = regex(r"bear", "i").test(text)
            a = LW.randomFact(seed % 20 if bear else seed + Date.now() % 1000)
            return {"md": "Here is a #C#fun fact#! " + a, "actions": [{"kind": "ask", "label": "Another fact", "icon": "sparkle", "text": "Tell me a fun fact"}, {"kind": "ask", "label": "A bear fact", "icon": "sparkle", "text": "Tell me a bear fact"}]}
        f = LW.fact(text)
        if f:
            lastFact = {"q": text, "shown": [f.i]}
            return {"md": pick(["Good question! %bingo.C(Fact) ", "Ooh, I know this one! %bingo.C(Fact) ", "Let me check my shelf... %bingo.C(Fact) "], seed) + f.a, "actions": [{"kind": "ask", "label": "Tell me more", "icon": "sparkle", "text": "tell me more"}]}
        if LW.generalQuestion(text):
            def keep_x_2(x):
                return x.score >= 0.34
            near = LW.factNear(LW.fixTypos(text)).filter(keep_x_2).slice(0, 2)
            if near.length:
                def map_x_3(x):
                    return {"kind": "ask", "label": LW.factQuestion(x.i) if LW.factQuestion else "This one", "icon": "help", "text": LW.factQuestion(x.i) if LW.factQuestion else text}
                return {"md": "I am not sure I understood that one! " + "Did you mean one of these?", "actions": near.map(map_x_3)}
            return {"md": pick(["Hmm, that one is not on my shelves!", "I do not know that one, and I would rather say so than guess!"], seed) + " I mostly know ++C}Keydown++, the Radii Office apps and ++Y##writing documents++, plus a shelf of facts about bears, animals, space, the body, science, history and computers. I can also ++Y##calculate++, ++Y##convert units++ and ++Y##summarize your document++. For anything else, a search engine will do better than a small bear!", "actions": [{"kind": "ask", "label": "What do you know?", "icon": "help", "text": "What can you do?"}, {"kind": "ask", "label": "A bear fact", "icon": "sparkle", "text": "Tell me a bear fact"}]}
        return None
    Lib.factFlow = fact_flow
    # ---------- skills: the style maker, the code helper and the chatty side (see libskills.js) ----------
    def esc2(t):
        def replace_c(c):
            return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c]
        return String(t).replace(regex(r'[&<>"]', "g"), replace_c)
    def skill_flow(text, kind):
        SK = root.LibSkills
        if not SK:
            return None
        seed = hash(text.toLowerCase())
        if kind == "style":
            const r = SK.style(text)
            if r.ask:
                def map_t_2(t):
                    return {"kind": "ask", "label": t.replace(regex(r"^(Create|Make|Design) an? ", ""), ""), "icon": "sparkle", "text": t}
                return {"md": "I would love to design a style with you! Describe it in your own words, with a ++C}color++, a ++C}finish++ (glossy, flat, glass, neon, outline, striped, dotted, rainbow, gradient, paper, 3D, sunken) and a ++C}shape++ (pill, square, leaf, blob). For example:", "actions": ["Create a glossy red pill style", "Make a neon cyan chip called night owl", "Design a striped orange badge", "Create a frosted glass lavender label", "Make a paper sticker style in yellow"].map(map_t_2)}
            const md = pick(["Ooh, fun! Here is your new style: ", "Done! Meet your new style: ", "I designed it for you! "], seed) + "++C}" + r.name.replace(regex(r"-", "g"), " ") + "++\n\n" + "This is a real Keydown `@style` definition. Put the line below **once** on a page, then wrap your words in `{!" + r.name + "}` and `{/" + r.name + "}` anywhere on that page:\n\n```\n" + r.def + "\n```\n\n**Use it:** `" + r.use + "`\n\n-# Tweak it by saying \"bigger\", \"rounder\", \"darker\", \"more glow\", \"another color\" or \"flatter\"!"
            full = r.def + "\n\n" + r.use.replace("Your words", "Your words here") + "\n"
            def node_2():
                wrap = h("div", {"class": "libstyleprev"})
                def each_2([bg, fg]):
                    box = h("div", {"style": "flex:1;padding:14px 10px;border-radius:10px;text-align:center;background:" + bg + ";color:" + fg})
                    box.append(h("span", {"style": r.decls.join(";") + ";display:inline-block;margin:2px"}, "Your words"), h("span", {"style": r.decls.join(";") + ";display:inline-block;margin:2px;font-size:.8em"}, "small one"))
                    wrap.append(box)
                [["#f4f7f9", "#1c2733"], ["#0f1a1f", "#e6f1f4"]].forEach(each_2)
                wrap.style.cssText = "display:flex;gap:8px;margin:8px 0"
                return wrap
            def map_t_3(t):
                return {"kind": "ask", "label": t, "icon": "sparkle", "text": t}
            return {"md": md, "node": node_2, "actions": [{"kind": "insert", "label": "Insert", "icon": "plus", "text": full}, {"kind": "copy", "label": "Copy definition", "icon": "copy", "text": r.def}, {"kind": "copy", "label": "Copy as CSS", "icon": "copy", "text": r.css}].concat(["Make it bigger", "Make it rounder", "More glow", "Flatter", "Another color"].map(map_t_3))}
        if kind == "code":
            const r = SK.code(text)
            if not r:
                def compare_2():
                    return Math.random() - 0.5
                ts = SK.codeTitles().sort(compare_2).slice(0, 8)
                def map_t_4(t):
                    return {"kind": "ask", "label": t, "icon": "file", "text": "Write " + t.toLowerCase()}
                return {"md": "I write code from a shelf of **" + SK.codeCount() + " patterns** that I know well (JavaScript, Python, HTML and CSS), and that one is not on it yet! I would rather say so than write something broken. Here are a few I can do:", "actions": ts.map(map_t_4)}
            fl = {"js": "javascript", "py": "python", "html": "html"}[r.lang]
            nice = {"js": "JavaScript", "py": "Python", "html": "HTML"}[r.lang]
            let md = pick(["Here you go! ", "Easy one! ", "Coming right up! "], seed) + "**" + r.title + "** in " + nice + ". " + r.note + ("\n\n-# I only write JavaScript, Python and HTML, so here is the " + nice + " version of the same idea!" if r.other else "") + "\n\n```" + fl + "\n" + r.src + "\n```"
            def map_l2(l2):
                return {"kind": "ask", "label": "In " + {"js": "JavaScript", "py": "Python", "html": "HTML"}[l2], "icon": "file", "text": "now in " + {"js": "javascript", "py": "python", "html": "html"}[l2]}
            acts = [{"kind": "copy", "label": "Copy code", "icon": "copy", "text": r.src}, {"kind": "insert", "label": "Insert", "icon": "plus", "text": "```" + fl + "\n" + r.src + "\n```\n"}].concat(r.langs.map(map_l2))
            out = {"md": md, "actions": acts}
            if r.lang == "html":
                def node_3():
                    f = h("iframe", {"sandbox": "allow-scripts", "style": "width:100%;height:170px;border:1px solid var(--line,#25343b);border-radius:10px;background:#fff;margin:6px 0"})
                    f.srcdoc = "<!doctype html><meta charset=\"utf-8\"><body style=\"margin:12px\">" + r.src + "</body>"
                    return f
                out.node = node_3
            return out
        if kind == "chat":
            const r = SK.chat(text)
            return r or None
        return None
    Lib.skillFlow = skill_flow
    def wants_write(q):
        return PRE_WRITE.test(q) or lastWrite and AGAIN.test(q)
    Lib.wantsWrite = wants_write
    def writeDoc(request, opts):
        LW = root.LibWrite
        opts = Object.assign({}, opts or {})
        if regex(r"^\s*\/write\b", "i").test(request) and not regex(r"^\s*\/write\s+\S", "i").test(request):
            return typePicker("", "I can write many kinds of documents. Which one do you want?")
        req = request.replace(regex(r"^\s*\/write\s*", "i"), "write ")
        r = LW.write(req, opts)
        if r.ask:
            return typePicker(r.parsed.topicRaw, "I am not sure which kind of document you want. Pick one and I will write it!", r.guesses)
        lastWrite = {"request": req, "opts": Object.assign({}, opts)}
        topic = " about **" + r.topic + "**" if r.topic else ""
        md = "Here is a #C#" + r.typeName + "# draft" + (" about ++C}" + r.topic + "++" if r.topic else "") + "! I used everything you told me. Wherever I would have had to guess a fact, a name or a number, I left a ++Y##yellow chip++ for you to fill in."
        if r.facts:
            md += " I also pulled ++Y##real facts++ from the Radii Office docs!"
        if not r.lint.ok:
            md += "\n\n*Heads up: my own check found something odd (" + r.lint.problems.join(", ") + ").*"
        doc = {"md": r.md, "type": r.type, "typeName": r.typeName, "words": r.words, "placeholders": r.placeholders, "request": req, "opts": Object.assign({}, opts, {"type": r.type}), "title": regex(r"^#\s+(.+)$", "m").exec(r.md)[1].replace(regex(r"#Y#([^#]*)#", "g"), "$1") if (regex(r"^#\s+(.+)$", "m").exec(r.md) or [])[1] else "Untitled"}
        return {"md": md, "doc": doc, "actions": []}
    def typePicker(topic, msg, guesses):
        list = root.LibWrite.types()
        g = guesses or []
        def map_id(id):
            def find_t(t):
                return t.id == id
            return list.find(find_t)
        def keep_t(t):
            return g.indexOf(t.id) < 0
        sorted = g.map(map_id).filter(Boolean).concat(list.filter(keep_t))
        def map_t_5(t):
            return {"kind": "write", "label": t.name, "icon": "file", "request": "write " + ("about " + topic if topic else "a document"), "opts": {"type": t.id}}
        return {"md": msg, "actions": sorted.slice(0, 12).map(map_t_5)}
    def write_flow(text, extra):
        LW = root.LibWrite
        if not LW or not LW.ready():
            return None
        m = AGAIN.exec(text)
        if lastWrite and m and not (LW.looksLikeWrite(text) and not regex(r"^\s*(another|again|redo|rewrite|different|a different)\b", "i").test(text)):
            w = m[1].toLowerCase()
            o = Object.assign({}, lastWrite.opts, {"seed": (lastWrite.opts.seed or 0) + 1})
            if w == "shorter":
                o.length = "short"
            elif w == "longer":
                o.length = "long"
            elif regex(r"formal", "").test(w) and not regex(r"in", "").test(w):
                o.tone = "formal"
            elif regex(r"friendlier|casual", "").test(w):
                o.tone = "friendly"
            return writeDoc(lastWrite.request, o)
        if LW.looksLikeWrite(text):
            return writeDoc(text, extra)
        return None
    Lib.writeFlow = write_flow
    # ---------- My Cheatsheet: favorite styles in a notebook ----------
    def sheetReply(md):
        return {"md": md or "I opened **My Cheatsheet** for you!", "sheet": True, "actions": [{"kind": "sheet", "label": "Open it again", "icon": "book"}]}
    def saveReply(arg):
        code = String(arg or "").replace(regex(r"^`+|`+$", "g"), "").trim()
        if not code:
            return {"md": "Tell me what to save, like `/save %bingo.C(text)`! You can also press **Save to Cheatsheet** under any style I show you.", "actions": [{"kind": "sheet", "label": "Open My Cheatsheet", "icon": "book"}]}
        return {"md": "Saving `" + code.replace(regex(r"`", "g"), "") + "` to **My Cheatsheet**!", "save": {"code": code, "name": ""}, "actions": [{"kind": "sheet", "label": "Open My Cheatsheet", "icon": "book"}]}
    SHEET_ASK = regex(r"^\s*(show|open|see|view)?\s*(me\s+)?(my\s+)?cheat\s?sheet\s*[?!.]*$|^\s*(show|open|see|view)\s+(me\s+)?my\s+(favorites|saved styles)\s*[?!.]*$", "i")
    def shown(code):
        return code.replace(regex(r"\btext\b", ""), "Aa")
    def sheetEl(act, close):
        box = h("div", {"class": "libsheet"})
        list = h("div", {"class": "libs-list"})
        note = h("small", {"class": "libs-note", "text": "Opening your notebook..."})
        empty = h("div", {"class": "libs-empty"})
        find = h("input", {"class": "libs-find", "type": "search", "placeholder": "Search...", "aria-label": "Search My Cheatsheet"})
        own = h("input", {"class": "libs-own", "placeholder": "Add your own, like %bingo.C(text)", "aria-label": "Add to My Cheatsheet"})
        items = []
        stop = None
        first = True
        rows = Map()
        # id -> row. Rows are kept and updated, so typing is never interrupted and nothing flashes
        def fail(e):
            note.textContent = e.message or "That did not work!"
        def tool(icon, label, onclick, cls):
            return h("button", {"class": "libs-tool" + (" " + cls if cls else ""), "type": "button", "title": label, "aria-label": label, "onclick": onclick}, ico(icon))
        def make(x):
            pv = h("div", {"class": "libs-pv kd-doc"})
            UI.kd(pv, shown(x.code))
            nm = h("input", {"class": "libs-name", "placeholder": "Name it", "aria-label": "Name"})
            def on_change():
                return root.LibSheet.update(x.id, {"name": nm.value}).catch(fail)
            nm.addEventListener("change", on_change)
            nt = h("input", {"class": "libs-memo", "placeholder": "Add a note...", "aria-label": "Note"})
            def on_change_2():
                return root.LibSheet.update(x.id, {"note": nt.value}).catch(fail)
            nt.addEventListener("change", on_change_2)
            def tool_fn():
                return act({"kind": "insert", "text": x.code})
            def tool_fn_2():
                return act({"kind": "copy", "text": x.code})
            def tool_fn_3():
                el.classList.add("out")
                def later_2():
                    def on_error(e):
                        el.classList.remove("out")
                        fail(e)
                    return root.LibSheet.remove(x.id).catch(on_error)
                setTimeout(later_2, 190)
            def onclick_2():
                return act({"kind": "copy", "text": x.code})
            el = h("div", {"class": "libs-row"}, h("div", {"class": "libs-top"}, pv, nm, h("div", {"class": "libs-btns"}, tool("plus", "Insert", tool_fn), tool("copy", "Copy", tool_fn_2), tool("trash", "Remove", tool_fn_3, "del"))), h("button", {"class": "libs-code", "type": "button", "title": "Copy", "onclick": onclick_2}, x.code), nt)
            return {"el": el, "nm": nm, "nt": nt}
        def draw():
            q = find.value.trim().toLowerCase()
            shownCount = 0
            at = 0
            note.textContent = items.length + " saved" if items.length else ""
            def map_x_4(x):
                return x.id
            ids = Set(items.map(map_x_4))
            def each_r(r, id):
                if not ids.has(id):
                    r.el.remove()
                    rows.delete(id)
            rows.forEach(each_r)
            def each_x_2(x):
                r = rows.get(x.id)
                if not r:
                    r = make(x)
                    rows.set(x.id, r)
                    r.el.style.setProperty("--i", Math.min(at, 8) if first else 0)
                if document.activeElement != r.nm:
                    r.nm.value = x.name or ""
                if document.activeElement != r.nt:
                    r.nt.value = x.note or ""
                if list.children[at] != r.el:
                    list.insertBefore(r.el, list.children[at] or None)
                at += 1
                hit = not q or (x.name + " " + x.code + " " + x.note).toLowerCase().includes(q)
                r.el.hidden = not hit
                if hit:
                    shownCount += 1
            items.forEach(each_x_2)
            empty.textContent = "Nothing saved yet! Press Save to Cheatsheet under a style, or tap the stars in /guide." if not items.length else ("Nothing matches that!" if not shownCount else "")
            empty.hidden = not empty.textContent
            find.hidden = items.length < 2 and not q
            foot.hidden = not items.length
            if items.length:
                first = False
        def addOwn():
            code = own.value.trim()
            if not code:
                return
            own.value = ""
            root.LibSheet.add({"code": code, "name": ""}).catch(fail)
        def on_keydown(e):
            if e.key == "Enter":
                e.preventDefault()
                addOwn()
        own.addEventListener("keydown", on_keydown)
        find.addEventListener("input", draw)
        def page():
            def map_x_5(x):
                return "- " + ("**" + x.name.replace(regex(r"\*", "g"), "") + "** " if x.name else "") + shown(x.code) + " `" + x.code.replace(regex(r"`", "g"), "") + "`" + (" " + x.note if x.note else "")
            return "# My Cheatsheet\n\n" + items.map(map_x_5).join("\n")
        def onclick_3():
            return act({"kind": "copy", "text": page()})
        def onclick_4():
            return act({"kind": "insert", "text": page()})
        foot = h("div", {"class": "libs-foot"}, h("button", {"class": "libs-link", "type": "button", "onclick": onclick_3}, ico("copy"), "Copy as a page"), h("button", {"class": "libs-link", "type": "button", "onclick": onclick_4}, ico("plus"), "Insert as a page"))
        foot.hidden = True
        find.hidden = True
        empty.hidden = True
        box.append(h("div", {"class": "libs-head"}, tool("back", "Back to Lib", close, "libs-back") if close else None, h("b", {}, "My Cheatsheet"), note), find, h("div", {"class": "libs-scroll"}, list, empty, foot), h("div", {"class": "libs-add"}, own, tool("plus", "Add", addOwn, "go")))
        def show(l):
            if stop and not box.isConnected:
                stop()
                return
            items = l
            draw()
        stop = root.LibSheet.watch(show)
        def then_l(l):
            items = l
            draw()
        root.LibSheet.list().then(then_l).catch(fail)
        return box
    def keep(code, name):
        def then_2():
            return UI.toast("Saved to My Cheatsheet!")
        def on_error_2(e):
            return UI.toast(e.message or "That did not save!", {"bad": True})
        return root.LibSheet.add({"code": code, "name": name or ""}).then(then_2).catch(on_error_2)
    # ---------- /guide: browse the styles by category ----------
    guideCache = Map()
    def sample(code):
        k = code
        if guideCache.has(k):
            return guideCache.get(k)
        el = h("span")
        try:
            UI.kd(el, code.replace(regex(r"text", ""), "Aa"))
        except Exception as e:
            el.textContent = "Aa"
        guideCache.set(k, el.innerHTML)
        return el.innerHTML
    def guideEl(ask, start):
        def keep_e_2(e):
            return e.kind == "style" and e.core
        cats = [["Core", index.entries.filter(keep_e_2)]].concat([*index.cats.entries()])
        box = h("div", {"class": "libguide"})
        tabs = h("div", {"class": "libg-tabs"})
        grid = h("div", {"class": "libg-grid"})
        more = h("div", {"class": "libg-more"})
        def find_index([n]):
            return start and n.toLowerCase().includes(String(start).toLowerCase())
        cur = Math.max(0, cats.findIndex(find_index))
        limit = 48
        def draw():
            tabs.textContent = ""
            def each_3([n, l], i):
                def onclick_5():
                    cur = i
                    limit = 48
                    draw()
                return tabs.append(h("button", {"class": "libg-tab" + (" on" if i == cur else ""), "onclick": onclick_5}, n, h("small", {"text": String(l.length)})))
            cats.forEach(each_3)
            grid.textContent = ""
            more.textContent = ""
            name, list = cats[cur]
            box.dataset.cat = name
            def each_e_2(e, i):
                def onclick_6():
                    return ask(e.name)
                b = h("button", {"class": "libg-item", "title": e.name + "  " + (tagForm(e)[0] if e.tag else fmtSyntax(e)), "style": "--i:" + i % 24, "onclick": onclick_6})
                s = h("span", {"class": "libg-s"})
                s.innerHTML = sample(tagForm(e)[0] if e.tag else e.codes[0])
                b.append(s, h("small", {"text": e.name.replace(regex(r" Chips?$", ""), "")}))
                code = tagForm(e)[0] if e.tag else e.codes[0]
                def onclick_7():
                    return keep(code, e.name.replace(regex(r" Chips?$", ""), ""))
                star = h("button", {"class": "libg-star", "type": "button", "title": "Save " + e.name + " to My Cheatsheet", "aria-label": "Save to My Cheatsheet", "onclick": onclick_7}, ico("star"))
                grid.append(h("div", {"class": "libg-cell"}, b, star))
            list.slice(0, limit).forEach(each_e_2)
            if list.length > limit:
                def onclick_8():
                    limit += 60
                    draw()
                more.append(h("button", {"class": "btn sm", "onclick": onclick_8}, "Show more (" + (list.length - limit) + " left)"))
        box.append(tabs, grid, more)
        draw()
        return box
    # ---------- the chat window ----------
    def lib_chat(o):
        o = o or {}
        el = h("div", {"class": "libchat cy"})
        log = h("div", {"class": "liblog", "aria-live": "polite"})
        sug = h("div", {"class": "libsug"})
        inp = h("input", {"class": "inp", "placeholder": "Ask Lib about Keydown, or type /guide...", "aria-label": "Ask Lib", "autocomplete": "off"})
        def avatar():
            return h("span", {"class": "libav"}, h("img", {"src": "brand/assets/lib-cyan.svg", "alt": "Lib"}))
        def add(who, node):
            b = h("div", {"class": "libb " + who}, avatar() if who == "lib" else None, node)
            log.append(b)
            log.scrollTop = log.scrollHeight
            return b
        def act(a):
            if a.kind == "copy":
                try:
                    navigator.clipboard.writeText(a.text)
                    UI.toast("Copied!")
                except Exception as e:
                    UI.toast("Could not copy.", {"bad": True})
            elif a.kind == "insert":
                if o.insert:
                    o.insert(a.text)
                    UI.toast("Inserted!")
                else:
                    try:
                        navigator.clipboard.writeText(a.text)
                        UI.toast("Copied! Paste it in a page.")
                    except Exception as e:
                        # no clipboard
                        pass
            elif a.kind == "chips":
                if o.chips:
                    o.chips(a.style)
                else:
                    UI.toast("Open a page in edit mode and press Chips.")
            elif a.kind == "ask":
                send(a.text)
            elif a.kind == "save":
                keep(a.text, a.name)
            elif a.kind == "sheet":
                openSheet()
            elif a.kind == "sum":
                if not lastSum:
                    return
                add("me", h("div", {"class": "libmsg", "text": a.label}))
                say(Lib.summaryFlow("summarize", Object.assign({}, lastSum.opts, {"length": a.len, "source": lastSum.source})))
            elif a.kind == "write":
                add("me", h("div", {"class": "libmsg", "text": a.label}))
                say(writeDoc(a.request, a.opts))
            elif a.kind == "page":
                if not FB.createPage:
                    UI.toast("Open Flowbin to make a page.")
                    return
                p = FB.createPage({"title": a.title, "body": a.text})
                UI.toast("Made a page!")
                if UI.go:
                    UI.go("#/p/" + p.id)
        menu = None
        def closeSheet():
            if not menu:
                return
            m = menu
            menu = None
            m.classList.add("out")
            def later_3():
                m.remove()
                inp.focus()
            setTimeout(later_3, 200)
        def openSheet():
            if menu:
                return
            menu = h("div", {"class": "libsheet-menu", "role": "dialog", "aria-label": "My Cheatsheet"}, sheetEl(act, closeSheet))
            def on_keydown_2(e):
                if e.key == "Escape":
                    e.stopPropagation()
                    e.preventDefault()
                    closeSheet()
            menu.addEventListener("keydown", on_keydown_2)
            el.append(menu)
        def docCard(d):
            prev = h("div", {"class": "libdoc-b kd-doc"})
            UI.kd(prev, d.md)
            refine = [["Shorter", {"length": "short"}], ["Longer", {"length": "long"}], ["More formal", {"tone": "formal"}], ["Friendlier", {"tone": "friendly"}], ["Another take", {"seed": (d.opts.seed or 0) + 1}]]
            def map_t_6(t):
                return h("option", {"value": t.id}, t.name)
            types = h("select", {"class": "libtype", "aria-label": "Change the kind of document", "title": "Change the kind of document"}, h("option", {"value": ""}, "Change type..."), root.LibWrite.types().map(map_t_6))
            def on_change_3():
                if types.value:
                    id = types.value
                    def find_t_2(t):
                        return t.id == id
                    nm = root.LibWrite.types().find(find_t_2).name
                    add("me", h("div", {"class": "libmsg", "text": "As a " + nm.toLowerCase()}))
                    say(writeDoc(d.request, Object.assign({}, d.opts, {"type": id})))
            types.addEventListener("change", on_change_3)
            def onclick_9():
                return act({"kind": "insert", "text": d.md})
            def onclick_10():
                return act({"kind": "copy", "text": d.md})
            def onclick_11():
                return act({"kind": "page", "title": d.title, "text": d.md})
            bar = h("div", {"class": "libact libdoc-act"}, h("button", {"class": "btn sm", "onclick": onclick_9}, ico("plus"), "Insert"), h("button", {"class": "btn sm", "onclick": onclick_10}, ico("copy"), "Copy Keydown"), h("button", {"class": "btn sm", "onclick": onclick_11}, ico("file-plus"), "Make a page") if FB.createPage else None)
            def map_2([l, ex]):
                def onclick_12():
                    add("me", h("div", {"class": "libmsg", "text": l}))
                    say(writeDoc(d.request, Object.assign({}, d.opts, ex, {} if ex.seed else {"seed": (d.opts.seed or 0) + 1})))
                return h("button", {"class": "libchip", "onclick": onclick_12}, l)
            bar2 = h("div", {"class": "libact libdoc-act"}, refine.map(map_2), types)
            return h("div", {"class": "libdoc"}, h("div", {"class": "libdoc-h"}, h("b", {"text": d.typeName}), h("small", {"text": d.words + " words, " + d.placeholders + " yellow chips to fill in"})), prev, bar, bar2)
        def say(r):
            body = h("div", {"class": "libmsg kd-doc"})
            UI.kd(body, r.md)
            if r.node:
                try:
                    body.append(r.node())
                except Exception as e:
                    # preview not available
                    pass
            if r.guide != None:
                def guide_el_fn_n(n):
                    return send(n)
                body.append(guideEl(guide_el_fn_n, r.guide))
            if r.sheet:
                openSheet()
            if r.save:
                keep(r.save.code, r.save.name)
            def keep_a(a):
                return a.kind != "chips" or o.chips
            def map_a(a):
                def onclick_13():
                    return act(a)
                return h("button", {"class": "btn sm", "onclick": onclick_13}, ico(a.icon or "check"), a.label)
            acts = h("div", {"class": "libact"}, r.actions.filter(keep_a).map(map_a)) if r.actions and r.actions.length else None
            card = docCard(r.doc) if r.doc else None
            bub = add("lib", h("div", {"class": "libcol"}, body, card, acts))
            bub.classList.add("in")
            if r.guide != None:
                def later_4():
                    log.scrollTop = bub.offsetTop - 6
                setTimeout(later_4, 30)
        async def send(text):
            text = String(text or inp.value).trim()
            if not text:
                return
            inp.value = ""
            add("me", h("div", {"class": "libmsg", "text": text}))
            sug.style.display = "none"
            dots = add("lib", h("div", {"class": "libdots", "aria-label": "Lib is thinking"}, h("i"), h("i"), h("i")))
            await Lib.train()
            wr = sheetReply() if SHEET_ASK.test(text) else None
            sheetAsk = not not wr
            skill = root.LibSkills and root.LibSkills.intent(text) if not sheetAsk and root.LibSkills and text[0] != "/" or regex(r"^\/(style|code)\b", "i").test(text) else None
            if skill:
                wr = Lib.skillFlow(text, skill)
            if wr:
                # the skills or the cheatsheet answered
                pass
            elif Lib.wantsSummary(text):
                try:
                    await Lib.ensureWriter()
                except Exception as e:
                    # the summarizer lives in the same file
                    pass
                wr = Lib.summaryFlow(text)
            elif Lib.wantsWrite(text):
                try:
                    await Lib.ensureWriter()
                    wr = Lib.writeFlow(text)
                except Exception as e:
                    wr = {"md": "I could not load my writing model just now (" + (e and e.message or e) + "). Check your connection and try again!", "actions": []}
            if not wr and regex(r"\b(train|create|build|make|teach|code)\b.{0,30}\b(ai|model|llm|chatbot|language model)\b|\b(the |your )?lab\b\s*[?!.]*$", "i").test(text):
                wr = {"md": "Yes, you can build your own small AI! Open the #C#Lab# ([Open the Lab](lab.html)), paste or add text, pick a size and press Train. It learns in a background worker, so your browser stays smooth, and the model is saved on your computer. You can write with it, ask it about your text, and download it!", "actions": []}
            if not wr and text[0] != "/" and not Lib.isSocial(text):
                wr = smart(text)
            docQ = regex(r"\b(this|my|the|that)\s+(doc|document|page|note|notes|text|file)\b|\b(does|did)\s+(it|this|the (doc|page|document))\s+(say|mention|talk)|according to (this|my|the)|in (this|my|the) (doc|page|document|note)", "i").test(text)
            if not wr and docQ and not Lib.wantsSummary(text) and text[0] != "/":
                try:
                    await Lib.ensureWriter()
                except Exception as e:
                    # the document search lives in the same file
                    pass
                wr = Lib.docFlow(text)
            if not wr and text.length > 3 and text[0] != "/" and not Lib.isSocial(text):
                try:
                    await Lib.ensureFacts()
                    wr = Lib.factFlow(text)
                except Exception as e:
                    wr = None
            if not wr and text.length > 6 and text[0] != "/" and not Lib.isSocial(text) and regex(r"\?\s*$|^(what|why|how|when|where|who|which|does|is|are|can|did)\b", "i").test(text):
                try:
                    await Lib.ensureWriter()
                except Exception as e:
                    # ok
                    pass
                wr = Lib.docFlow(text)
            def fn_r_2(r):
                return setTimeout(r, 380 + Math.min(500, text.length * 8))
            await Promise(fn_r_2)
            dots.remove()
            say(wr or reply(text))
        def on_keydown_3(e):
            if e.key == "Enter":
                send()
        inp.addEventListener("keydown", on_keydown_3)
        def onclick_14():
            return openSheet()
        def onclick_15():
            return send()
        form = h("div", {"class": "libin"}, h("button", {"class": "btn libsheetbtn", "type": "button", "title": "My Cheatsheet", "aria-label": "My Cheatsheet", "onclick": onclick_14}, ico("book")), inp, h("button", {"class": "btn libgo", "onclick": onclick_15}, ico("send"), "Ask"))
        def each_s_2(s):
            def onclick_16():
                return send(s)
            return sug.append(h("button", {"class": "libchip", "onclick": onclick_16}, s))
        Lib.SUGGEST.forEach(each_s_2)
        el.append(log, sug, form)
        # first time: Lib studies Keydown, then says hello
        study = h("div", {"class": "libstudy"}, h("b", {"text": "Lib is studying Keydown..."}), h("div", {"class": "gbar"}, h("i")), h("small", {"class": "muted", "text": "Reading the guide"}))
        if not index:
            sug.style.display = "none"
            add("lib", study)
            done = 0
            total = 22
            def train_fn_t(t):
                done += 1
                study.querySelector("i").style.width = Math.min(100, Math.round(done / total * 100)) + "%"
                study.lastChild.textContent = t
            def then_3():
                study.closest(".libb").remove()
                greet()
            Lib.train(train_fn_t).then(then_3)
        else:
            greet()
        def greet():
            say({"md": "Hi, I am %bingo.C(Lib)! I have studied ++C}" + index.styles + " chip styles++ and ++C}" + index.topics + " Keydown topics++. Ask me by name (*Gel Bubble Chip*), by syntax (`#C#text#`) or by topic (*how do I make a heading*). I can also ++Y##write documents++, ++Y##design new styles++ with you, ++Y##write code++ and ++Y##chat++! Ask me *what can you do*!", "actions": []})
            sug.style.display = ""
            def later_5():
                return inp.focus()
            setTimeout(later_5, 50)
        el.send = send
        return el
    UI.libChat = lib_chat
    def ask_lib(o):
        chat = UI.libChat(o)
        m = UI.modal("Ask Lib", chat, {"wide": True, "nofocus": True})
        m.box.classList.add("libmodal")
        return m
    UI.askLib = ask_lib
    # Ctrl J (or Cmd J) opens Lib in a floating cyan panel anywhere in Flowbin; Esc or Ctrl J closes it, and the chat is kept
    quick = None
    def activeEditor():
        t = document.querySelector("textarea.editor, textarea.filein")
        return t if t and t.isConnected else None
    # where the last text box (or editable page) was, so Insert can write there even after the panel took focus
    lastEd = None
    lastRange = None
    def editable(e):
        return e and (e.tagName == "TEXTAREA" or e.tagName == "INPUT" and regex(r"^(text|search|)$", "").test(e.type) or e.isContentEditable)
    def on_focusin(e):
        if editable(e.target) and not e.target.closest(".libquick, .libchat"):
            lastEd = e.target
    document.addEventListener("focusin", on_focusin, True)
    def on_selectionchange_2():
        s = getSelection()
        if s and s.rangeCount and lastEd and lastEd.isContentEditable and lastEd.contains(s.anchorNode):
            lastRange = s.getRangeAt(0).cloneRange()
    document.addEventListener("selectionchange", on_selectionchange_2)
    def genericInsert(text):
        ta = activeEditor()
        if ta:
            ta.focus()
            ta.setRangeText(text, ta.selectionStart, ta.selectionEnd, "end")
            ta.dispatchEvent(Event("input"))
            return True
        e = lastEd if lastEd and lastEd.isConnected else None
        if not e:
            return False
        e.focus()
        chosen = (lastRange.toString() if lastRange else "") if e.isContentEditable else (e.value or "").slice(e.selectionStart, e.selectionEnd)
        if chosen and regex(r"text", "").test(text):
            text = text.replace(regex(r"text", ""), chosen)
        # wrap the words you had selected
        if e.isContentEditable:
            if lastRange:
                s = getSelection()
                s.removeAllRanges()
                s.addRange(lastRange)
            # in a visual Keydown document the chip is drawn right away (typing the same text would be converted live, but pasted text is not)
            # a whole document (several lines): the visual editor draws it the way a .kd file opens
            if regex(r"\n", "").test(text) and root.kdDoc and root.kdDoc.toEditorHtml:
                rg = lastRange.cloneRange() if lastRange else None
                def then_doc(doc):
                    e.focus()
                    if rg:
                        sel = getSelection()
                        sel.removeAllRanges()
                        sel.addRange(rg)
                    document.execCommand("insertHTML", False, doc)
                    e.dispatchEvent(Event("input", {"bubbles": True}))
                root.kdDoc.toEditorHtml(text).then(then_doc)
                return True
            html = ""
            try:
                if root.kdDoc and root.kdDoc.inlineHtml and not regex(r"\n", "").test(text):
                    html = root.kdDoc.inlineHtml(text)
            except Exception as x:
                html = ""
            if html and regex(r"^<", "").test(html) and html != text:
                document.execCommand("insertHTML", False, html + "​")
            else:
                document.execCommand("insertText", False, text)
            return True
        e.setRangeText(text, e.selectionStart, e.selectionEnd, "end")
        e.dispatchEvent(Event("input", {"bubbles": True}))
        return True
    def lib_quick():
        if quick and quick.el.isConnected:
            quick.close()
            return
        if not quick:
            def insert_2(text):
                if not genericInsert(text):
                    try:
                        navigator.clipboard.writeText(text)
                        UI.toast("Copied! Paste it where you want it!")
                    except Exception as e:
                        # no clipboard
                        pass
            def fn_n(n):
                ta = activeEditor()
                if ta:
                    FB.kdUI.chipPicker(document.body, ta, n)
                else:
                    UI.toast("Open a page in edit mode and press Chips!")
            quick = {"chat": UI.libChat({"insert": insert_2, "chips": (fn_n) if FB.kdUI and FB.kdUI.chipPicker else None})}
        def onclick_17():
            return quick.close()
        el = h("div", {"class": "libquick", "role": "dialog", "aria-label": "Ask Lib"}, h("div", {"class": "libqh"}, h("img", {"class": "libmini", "src": "brand/assets/lib-cyan.svg", "width": 28, "height": 20, "alt": ""}), h("b", {"text": "Ask Lib"}), h("small", {"text": "Ctrl J"}), h("span", {"class": "grow"}), h("button", {"class": "ibtn", "title": "Close", "aria-label": "Close", "onclick": onclick_17}, ico("x"))), quick.chat)
        quick.el = el
        document.body.append(el)
        def frame():
            return el.classList.add("in")
        requestAnimationFrame(frame)
        def later_6():
            i = quick.chat.querySelector(".libin input")
            i and i.focus()
        setTimeout(later_6, 60)
        def fn_e(e):
            if e.key == "Escape":
                e.stopPropagation()
                quick.close()
        const esc = fn_e
        document.addEventListener("keydown", esc, True)
        def close_2():
            document.removeEventListener("keydown", esc, True)
            el.classList.remove("in")
            def later_7():
                return el.remove()
            setTimeout(later_7, 160)
        quick.close = close_2
    UI.libQuick = lib_quick
    def on_keydown_4(e):
        if (e.ctrlKey or e.metaKey) and not e.shiftKey and not e.altKey and String(e.key).toLowerCase() == "j":
            e.preventDefault()
            e.stopImmediatePropagation()
            UI.libQuick()
    window.addEventListener("keydown", on_keydown_4, True)
    def lib_view():
        el = h("div", {"class": "screen libscreen"})
        card = h("div", {"class": "libcard"}, h("div", {"class": "libqh libhero"}, h("span", {"class": "libav big"}, h("img", {"src": "brand/assets/lib-cyan.svg", "alt": "Lib"})), h("div", {}, h("b", {"text": "Ask Lib"}), h("small", {"text": "The nerdy bear who has studied Keydown"}))), UI.libChat({}))
        el.append(card)
        return el
    UI.libView = lib_view
    UI.extraRoutes = Object.assign(UI.extraRoutes or {}, {"lib": UI.libView})
    UI.extraTitles = Object.assign(UI.extraTitles or {}, {"lib": "Ask Lib"})
fn_root_j1oz(window if typeof(window) != "undefined" else globalThis)
