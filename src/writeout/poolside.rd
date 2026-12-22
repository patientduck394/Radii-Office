# radix: js wrap
# =====================================================================
# POOLSIDE KEYDOWN! Waterflow's own way of writing Keydown, with different symbols, formatting and styles.
# Poolside Keydown (PK) is written with lane marks and angle chips, and it is translated to and from
# ordinary Keydown, so the Keydown engine still draws everything (and anything PK has no word for,
# like a table or an equation, is just written the Keydown way inside a PK note).
#
# PK                              Keydown
# / Title   // Sub   /// Small    # Title   ## Sub   ### Small          (lane marks make headings)
# << a quiet quote                > a quiet quote
# <! a callout   <? a question    !> a callout   ?> a question          (<  plus the Keydown quote mark)
# <: a blue note                  %> a blue note                         (a blue question-style note)
# () dash   (+) plus   (.) dot    - dash   + plus   . dot               (rings make bullets)
# <b bold>   <i italic>           **bold**   *italic*
# <ring x> <lap x> <reef x>       !!:O#x#  !!:C#x#  !!:B#x#             (rim chips: orange, cyan, blue)
# <buoy x> <foam x> <deep x>      #O#x#  #C#x#  #B#x#                   (bubble chips)
# <sun x> <lagoon x> <tile x>     ++O~x++  ++C~x++  ++B~x++             (toast chips)
# <drop x>                        ~WD~x~WD~                             (a water drop)
# <halo x> <sunhalo x>            #C.halo(x)  #O.halo(x)                (halo marks)
# <mark x> <flag x>               #C.marker(x)  #O.marker(x)            (highlighter marks)
# <ink x> <fire x>                #B(x)  #O(x)                          (inks)
# <bubble pennant sign hoop beam mist pearl badge pass say capsule banner tab splash split lens
# dots cone frost neon shimmer under strike frame x>   more chips, each on its own Keydown mark
# <blank 8|answer> <box 6>        [__8|answer]  [##6]                   (blanks to write in)
# /~ rope | Title | blue          ::divider{poolside|Title|blue}        (a divider: 24 styles)
# <* <+ <- <= <~ <$ <# <^ <@ <&   *> +> -> => ~> $> #> ^> @> &>          (ten more note styles: marker, tip, stop, lane, whisper, sticky, console, ribbon, bubble, card)
# <cover x>                       *sp(x)                                (a pool cover over a spoiler)
# <link url words>  <pic url alt> [words](url)   ![alt](url)            (links and pictures)
# [= Lane | Time =]  [ 1 | 52 ]   | Lane | Time |  | --- | --- |  | 1 | 52 |   (a table: a header row and plain rows)
# ```js{deep|Title}               ```js{blueprint|Title}                (code styles: deep, foam, buoy, lane, tile, night, glow, drop, diff)
# (_ box|3|Write here _)          ::blank{box|3|Write here}             (room to write)
# =====================================================================
js("'use strict'")
# name, Keydown open, Keydown close, then the Keydown form read back: [regex, which group is the text]
INLINE = [["b", "**", "**", regex("\\*\\*([^*<>\\n]+)\\*\\*", "g")], ["ring", "!!:O#", "#", regex("!!:O#([^#<>\\n]+)#(?![_~=.])", "g")], ["lap", "!!:C#", "#", regex("!!:C#([^#<>\\n]+)#(?![_~=.])", "g")], ["reef", "!!:B#", "#", regex("!!:B#([^#<>\\n]+)#(?![_~=.])", "g")], ["buoy", "#O#", "#", regex("(?<![#:!\\w])#O#([^#<>\\n]+)#(?![_~=.])", "g")], ["foam", "#C#", "#", regex("(?<![#:!\\w])#C#([^#<>\\n]+)#(?![_~=.])", "g")], ["deep", "#B#", "#", regex("(?<![#:!\\w])#B#([^#<>\\n]+)#(?![_~=.])", "g")], ["sun", "++O~", "++", regex("\\+\\+O~([^+<>\\n]+)\\+\\+", "g")], ["lagoon", "++C~", "++", regex("\\+\\+C~([^+<>\\n]+)\\+\\+", "g")], ["tile", "++B~", "++", regex("\\+\\+B~([^+<>\\n]+)\\+\\+", "g")], ["drop", "~WD~", "~WD~", regex("~WD~([^~<>\\n]+)~WD~", "g")], ["halo", "#C.halo(", ")", regex("#C\\.halo\\(([^()<>\\n]+)\\)", "g")], ["sunhalo", "#O.halo(", ")", regex("#O\\.halo\\(([^()<>\\n]+)\\)", "g")], ["mark", "#C.marker(", ")", regex("#C\\.marker\\(([^()<>\\n]+)\\)", "g")], ["flag", "#O.marker(", ")", regex("#O\\.marker\\(([^()<>\\n]+)\\)", "g")], ["ink", "#B(", ")", regex("(?<![.\\w])#B\\(([^()<>\\n]+)\\)", "g")], ["fire", "#O(", ")", regex("(?<![.\\w])#O\\(([^()<>\\n]+)\\)", "g")], ["bubble", "++C!", "++", regex("\\+\\+C!([^+<>\\n]+)\\+\\+", "g")], ["pennant", "++O?", "++", regex("\\+\\+O\\?([^+<>\\n]+)\\+\\+", "g")], ["sign", "++B%", "++", regex("\\+\\+B%([^+<>\\n]+)\\+\\+", "g")], ["hoop", "++O:", "++", regex("\\+\\+O:([^+<>\\n]+)\\+\\+", "g")], ["beam", "++B^", "++", regex("\\+\\+B\\^([^+<>\\n]+)\\+\\+", "g")], ["mist", "++C+", "++", regex("\\+\\+C\\+([^+<>\\n]+)\\+\\+", "g")], ["pearl", "=C=", "=C=", regex("(?<![=\\w])=C=([^=<>\\n]+)=C=", "g")], ["badge", ";;O;", ";;", regex(";;O;([^;<>\\n]+);;", "g")], ["pass", "!!B!", "!!", regex("!!B!([^!<>\\n]+)!!", "g")], ["say", "^^C^", "^^", regex("\\^\\^C\\^([^^<>\\n]+)\\^\\^", "g")], ["capsule", "%C%", "%", regex("(?<![%\\w#])%C%([^%<>\\n]+)%(?![\\w])", "g")], ["banner", "#%O%", "%", regex("#%O%([^%<>\\n]+)%(?![\\w])", "g")], ["tab", "#^B^", "^", regex("#\\^B\\^([^^<>\\n]+)\\^", "g")], ["splash", "#+C+", "+", regex("#\\+C\\+([^+<>\\n]+)\\+", "g")], ["split", "#:O:", ":", regex("#:O:([^:<>\\n]+):", "g")], ["lens", "#;C;", ";", regex("#;C;([^;<>\\n]+);", "g")], ["dots", "!!;C#", "#", regex("!!;C#([^#<>\\n]+)#(?![_~=.])", "g")], ["cone", "!!~O#", "#", regex("!!~O#([^#<>\\n]+)#(?![_~=.])", "g")], ["frost", "!!%C#", "#", regex("!!%C#([^#<>\\n]+)#(?![_~=.])", "g")], ["neon", "!!+B#", "#", regex("!!\\+B#([^#<>\\n]+)#(?![_~=.])", "g")], ["shimmer", "!!/C#", "#", regex("!!\\/C#([^#<>\\n]+)#(?![_~=.])", "g")], ["under", "#C#", "#_", regex("(?<![#:!\\w])#C#([^#<>\\n]+)#_", "g")], ["strike", "#O#", "#~", regex("(?<![#:!\\w])#O#([^#<>\\n]+)#~", "g")], ["frame", "#B#", "#=", regex("(?<![#:!\\w])#B#([^#<>\\n]+)#=", "g")], ["cover", "*sp(", ")", regex("\\*sp\\(([^()<>\\n]+)\\)", "g")], ["i", "*", "*", regex("(?<![*\\w])\\*([^*\\s<>][^*<>\\n]*?)\\*(?![*\\w(])", "g")]]
NAMES = INLINE.map(lambda r: r[0]).concat(["blank", "box", "link", "pic"])
FORWARD = new RegExp(("<(" + NAMES.join("|")) + ")\\s([^<>\\n]+)>(?=(<)?)", "g")
# Poolside styles from the Style Gallery (now found with Poolside Style Lookup): <plripple-2 words> is @plripple-2@words@ in Keydown
PSL_SET = new Set(window.PSL_DATA.fams.map(lambda f: f[0]) if window.PSL_DATA else [])
PSL_FWD = regex("<([a-z][a-z0-9]*)-([1-5])\\s([^<>\\n]+)>(?=(<)?)", "g")
PSL_BACK = regex("@([a-z][a-z0-9]*)-([1-5])@([^@\\n]+)@", "g")
ZW = "​"
# (an invisible separator, so two chips written side by side do not run their # marks together)
DIVIDERS = {"rope": "poolside", "lane": "dual", "tile": "notched", "wave": "swallow", "reef": "triple", "step": "stepped", "crest": "crest", "ticket": "ticket", "buoy": "gel", "glass": "glass", "ring": "rim", "water": "aqua", "ripple": "wavy", "dots": "dotted", "dash": "dashed", "zigzag": "zigzag", "glow": "glow", "ruler": "ruler", "stitch": "stitched", "bubbles": "bubbles", "scallop": "scallop", "beacon": "neon", "arrows": "arrows", "fade": "fade"}
# code block styles: Poolside names for Keydown's nine (```js{deep|Title} is ```js{blueprint|Title})
FENCES = {"deep": "blueprint", "foam": "paper", "buoy": "ember", "lane": "terminal", "tile": "mac", "night": "dark", "glow": "neon", "drop": "gel", "diff": "diff"}
FENCE_BACK = {}
@arrow
def _cbhk8f_1(k):
    FENCE_BACK[FENCES[k]] = k
Object.keys(FENCES).forEach(_cbhk8f_1)
DIV_BACK = {}
@arrow
def _cbhk8f_2(k):
    DIV_BACK[DIVIDERS[k]] = k
Object.keys(DIVIDERS).forEach(_cbhk8f_2)
QUOTE_MARKS = "!?*+\\-=~$#^@&"
# (a quote written < plus one of these; <: has its own line below)
# text outside of code fences, inline code and math is where translating happens
SKIP = regex("(`[^`\\n]+`(?:\\{[^}\\n]*\\})?|\\$\\$[\\s\\S]*?\\$\\$|\\$[^$\\s][^$\\n]*\\$)", "g")
def lines(text, f, g):
    fence = False
    @arrow
    def _cbhk8f_3(l):
        if regex("^\\s*```", "").test(l):
            fence = not fence
            return g(l) if (fence and g) else l
        return l if fence else f(l)
    return String(text).split("\n").map(_cbhk8f_3).join("\n")
fenceStyle = lambda map: lambda l: l.replace(regex("^(\\s*```[\\w+#.-]*)\\{([^}|]*)((?:\\|[^}]*)?)\\}", ""), lambda all, head, st, rest: (((head + "{") + (map[st.trim()] or st)) + rest) + "}")
def outside(line, fn):
    out = ""
    last = 0
    let m
    SKIP.lastIndex = 0
    js(r"""while ((m = SKIP.exec(line))) { out += fn(line.slice(last, m.index)) + m[0]; last = m.index + m[0].length; }""")
    return out + fn(line.slice(last))
# ---------- Poolside Keydown  ->  Keydown ----------
def inlineToKD(s):
    let prev
    do:
        prev = s
        @arrow
        def _cbhk8f_4(all, name, body, next):
            if name == "link":
                const m = regex("^(\\S+)\\s+(.+)$", "").exec(body)
                return ((((("[" + m[2]) + "](") + m[1]) + ")") + (ZW if next else "")) if m else all
            if name == "pic":
                const m = regex("^(\\S+)(?:\\s+(.*))?$", "").exec(body)
                return (((("![" + (m[2] or "")) + "](") + m[1]) + ")") if m else all
            if name == "blank":
                const m = regex("^(\\d+)(?:\\|(.*))?$", "").exec(body)
                return ((("[__" + m[1]) + (("|" + m[2]) if m[2] else "")) + "]") if m else all
            if name == "box":
                const m = regex("^(\\d+)(?:\\|(.*))?$", "").exec(body)
                return ((("[##" + m[1]) + (("|" + m[2]) if m[2] else "")) + "]") if m else all
            r = INLINE.find(lambda x: x[0] == name)
            return ((r[1] + body) + r[2]) + (ZW if next else "")
        s = s.replace(FORWARD, _cbhk8f_4)
        if PSL_SET.size:
            s = s.replace(PSL_FWD, lambda all, id, n, body, next: ((((((("@" + id) + "-") + n) + "@") + body) + "@") + (ZW if next else "")) if PSL_SET.has(id) else all)
    while s != prev
    return s
def blockToKD(l):
    let m
    js(r"""if ((m = /^(\s*)(\/{1,4})\s+(.*)$/.exec(l))) return m[1] + '#'.repeat(m[2].length) + ' ' + m[3];""")
    js(r"""if ((m = /^(\s*)<<\s(.*)$/.exec(l))) return m[1] + '> ' + m[2];""")
    js(r"""if ((m = /^(\s*)<:\s(.*)$/.exec(l))) return m[1] + '%> ' + m[2];""")
    js(r"""if ((m = new RegExp('^(\\s*)<([' + QUOTE_MARKS + '>])\\s(.*)$').exec(l))) return m[1] + m[2] + '> ' + m[3];""")
    js(r"""if ((m = /^(\s*)\(([+.~=*]?)\)\s(.*)$/.exec(l))) return m[1] + (m[2] || '-') + ' ' + m[3];""")
    js(r"""if ((m = /^(\s*)\/~\s+(.*)$/.exec(l))) {
            const p = m[2].split('|').map((x) => x.trim());
            p[0] = DIVIDERS[p[0]] || p[0];
            return m[1] + '::divider{' + p.join('|') + '}';
        }""")
    js(r"""if ((m = /^(\s*)\(_\s+(.*?)\s+_\)\s*$/.exec(l))) return m[1] + '::blank{' + m[2] + '}';""")
    js(r"""if ((m = /^(\s*)<pic\s+(\S+)(?:\s+(.*))?>\s*$/.exec(l))) return m[1] + '![' + (m[3] || '') + '](' + m[2] + ')';""")
    # a table: [= Lane | Time =] is the header row (a separator line follows it), [ 1 | 52 ] is a row
    js(r"""if ((m = /^(\s*)\[=\s(.*)\s=\]\s*$/.exec(l))) { const cells = m[2].split('|'); return m[1] + '| ' + cells.map((c) => c.trim()).join(' | ') + ' |\n' + m[1] + '|' + cells.map(() => ' --- |').join(''); }""")
    js(r"""if ((m = /^(\s*)\[\s(.*\|.*)\s\]\s*$/.exec(l))) return m[1] + '| ' + m[2].split('|').map((c) => c.trim()).join(' | ') + ' |';""")
    return l
def toKD(text):
    return lines(text, lambda l: outside(blockToKD(l), inlineToKD), fenceStyle(FENCES))
# ---------- Keydown  ->  Poolside Keydown ----------
def inlineToPK(s):
    @arrow
    def _cbhk8f_5(r):
        s = s.replace(r[3], lambda all, body: ((("<" + r[0]) + " ") + body) + ">")
    INLINE.forEach(_cbhk8f_5)
    if PSL_SET.size:
        s = s.replace(PSL_BACK, lambda all, id, n, body: (((((("<" + id) + "-") + n) + " ") + body) + ">") if PSL_SET.has(id) else all)
    s = s.replace(regex("(?<!!)\\[([^\\]<>\\n]+)\\]\\((https?:\\/\\/[^)\\s]+)\\)", "g"), lambda a, w, u: ((("<link " + u) + " ") + w) + ">")
    s = s.replace(regex("\\u200b(?=<)", "g"), "")
    return s.replace(regex("\\[__(\\d+)(?:\\|([^\\]<>\\n]*))?\\]", "g"), lambda a, n, ans: (("<blank " + n) + (("|" + ans) if ans else "")) + ">").replace(regex("\\[##(\\d+)(?:\\|([^\\]<>\\n]*))?\\]", "g"), lambda a, n, ans: (("<box " + n) + (("|" + ans) if ans else "")) + ">")
def blockToPK(l):
    let m
    js(r"""if ((m = /^(\s*)(#{1,6})\s+(.*)$/.exec(l))) return m[1] + '/'.repeat(m[2].length) + ' ' + m[3];""")
    js(r"""if ((m = /^(\s*)>>\s(.*)$/.exec(l))) return m[1] + '<> ' + m[2];""")
    js(r"""if ((m = /^(\s*)>\s(.*)$/.exec(l))) return m[1] + '<< ' + m[2];""")
    js(r"""if ((m = /^(\s*)%>\s(.*)$/.exec(l))) return m[1] + '<: ' + m[2];""")
    js(r"""if ((m = new RegExp('^(\\s*)([' + QUOTE_MARKS + '])>\\s(.*)$').exec(l))) return m[1] + '<' + m[2] + ' ' + m[3];""")
    js(r"""if ((m = /^(\s*)([-+.~=*])\s(.*)$/.exec(l))) return m[1] + '(' + (m[2] === '-' ? '' : m[2]) + ') ' + m[3];""")
    js(r"""if ((m = /^(\s*)::divider\{([^}|]*)((?:\|[^}|]*){0,2})\}\s*$/.exec(l)) && DIV_BACK[m[2].trim()]) return m[1] + '/~ ' + DIV_BACK[m[2].trim()] + m[3].split('|').slice(1).map((x) => ' | ' + x.trim()).join('');""")
    js(r"""if ((m = /^(\s*)::blank\{([^}]*)\}\s*$/.exec(l))) return m[1] + '(_ ' + m[2] + ' _)';""")
    js(r"""if ((m = /^(\s*)!\[([^\]\n]*)\]\((https:\/\/[^)\s]+)\)\s*$/.exec(l))) return m[1] + '<pic ' + m[3] + (m[2] ? ' ' + m[2] : '') + '>';""")
    return l
# a Keydown table (a header row, a line of ---, then rows) is written [= header =] and [ row ] in Poolside Keydown
def tablesToPK(text):
    L = String(text).split("\n")
    out = []
    fence = False
    cfor let i = 0; i < L.length; i += 1:
        const l = L[i]
        if regex("^\\s*```", "").test(l):
            fence = not fence
            out.push(l)
            continue
        const row = (not fence) and regex("^(\\s*)\\|(.*)\\|\\s*$", "").exec(l)
        if row and (not regex("^\\s*\\|[\\s:|-]+\\|\\s*$", "").test(l)):
            const cells = row[2].split("|").map(lambda c: c.trim())
            const next = L[i + 1]
            if (next and regex("^\\s*\\|[\\s:|-]+\\|\\s*$", "").test(next)) and regex("---", "").test(next):
                out.push(((row[1] + "[= ") + cells.join(" | ")) + " =]")
                i += 1
                continue
            out.push(((row[1] + "[ ") + cells.join(" | ")) + " ]")
            continue
        out.push(l)
    return out.join("\n")
def toPK(text):
    return lines(tablesToPK(text), lambda l: inlineToPK0(blockToPK(l)), fenceStyle(FENCE_BACK))
def inlineToPK0(l):
    return outside(l, inlineToPK)
# ---------- the reference, drawn live from the same translator ----------
GUIDE = [["Headings", [["/ A big title", ""], ["// A section", ""], ["/// A small heading", ""]]], ["Quotes and callouts", [["<< A quiet quote", ""], ["<! Heads up, a callout", ""], ["<? A question to think about", ""], ["<: A note in blue", ""], ["<> A pulled quote", ""]]], ["More notes", [["<* A marker note, highlighted", ""], ["<+ A tip", ""], ["<- A stop note", ""], ["<= A lane box", ""], ["<~ A whisper", ""], ["<$ A sticky note", ""], ["<# A console note", ""], ["<^ A ribbon note", ""], ["<@ A speech bubble", ""], ["<& A tile card", ""]]], ["Lists", [["() First lane", ""], ["() Second lane", ""], ["(+) A plus item", ""]]], ["Bold, italic and drops", [["Some <b bold> and <i italic> and a <drop water drop>", ""]]], ["Chips", [["<ring orange ring> <lap cyan ring> <reef blue ring>", ""], ["<buoy buoy> <foam foam> <deep deep>", ""], ["<sun sun> <lagoon lagoon> <tile tile>", ""]]], ["More chips: signs and flags", [["<bubble bubble> <pennant pennant> <sign sign> <banner banner> <tab tab> <pass pass>", ""]]], ["More chips: water and light", [["<pearl pearl> <hoop hoop> <beam beam> <mist mist> <lens lens> <splash splash> <say say>", ""]]], ["More chips: badges and frames", [["<badge badge> <capsule capsule> <split split> <dots dots> <cone cone> <frost frost> <neon neon> <shimmer shimmer>", ""]]], ["Underline, strike and frame", [["<under underlined> <strike struck> <frame framed>", ""]]], ["Marks and inks", [["<halo halo> <sunhalo sunhalo> <mark marker> <flag flag> <ink ink> <fire fire>", ""]]], ["Every Poolside style (find them with Styles)", [["<plripple-2 Pool Ripples> <plclear-3 Clear> <pvdotlead-5 Dot Leader>", ""]]], ["Blanks to write in", [["Water is <blank 8|wet> and a box is <box 6>", ""], ["(_ box|2|Write here _)", ""]]], ["Dividers", [["/~ rope | Lane one | blue", ""], ["/~ ring | Lane two | orange", ""], ["/~ glass | Lane three | cyan", ""], ["/~ ripple | Ripple | blue", ""], ["/~ dots | Dots | cyan", ""], ["/~ dash | Dash | orange", ""], ["/~ zigzag | Zigzag | blue", ""], ["/~ glow | Glow | cyan", ""], ["/~ ruler | Ruler | blue", ""], ["/~ stitch | Stitch | orange", ""], ["/~ bubbles | Bubbles | cyan", ""], ["/~ scallop | Scallop | blue", ""], ["/~ beacon | Beacon | orange", ""], ["/~ arrows | Arrows | blue", ""], ["/~ fade | Fade | cyan", ""], ["/~ crest | Crest | orange", ""], ["/~ ticket | Ticket | blue", ""]]], ["Code styles", [["```js{deep|Deep}\nlet a = 1;\n```", ""], ["```js{foam|Foam}\nlet a = 1;\n```", ""], ["```js{buoy|Buoy}\nlet a = 1;\n```", ""], ["```js{lane|Lane}\nls -la\n```", ""], ["```js{tile|Tile}\nlet a = 1;\n```", ""], ["```js{night|Night}\nlet a = 1;\n```", ""], ["```js{glow|Glow}\nlet a = 1;\n```", ""], ["```js{drop|Drop}\nlet a = 1;\n```", ""]]], ["Covers, links and pictures", [["A <cover pool cover> hides a secret until you click it", ""], ["Visit <link https://radii-office.com the Radii Office site>", ""], ["<pic https://radii-office.com/logo.png the logo>", ""]]], ["Tables", [["[= Lane | Swimmer | Time =]\n[ 1 | Ada | 52.3 ]\n[ 2 | Bo | 53.0 ]", ""]]]]
ESC = lambda t: String(t).replace(regex("[&<>]", "g"), lambda c: {"&": "&amp;", "<": "&lt;", ">": "&gt;"}[c])
def guide(render):
    return ("<div class=\"pk-guide\"><p class=\"pk-lead\">Poolside Keydown has its own marks. Anything it has no mark for (tables, equations, code fences) is written the Keydown way inside it.</p>" + GUIDE.map(lambda g: (("<h4>" + g[0]) + "</h4>") + g[1].map(lambda r: ((("<div class=\"pk-row\"><code>" + ESC(r[0])) + "</code><div class=\"pk-draw keydown-doc\">") + render(toKD(r[0]))) + "</div></div>").join("")).join("")) + "</div>"
# what the toolbar menus list
NOTES = [["Quiet quote", "<<"], ["Alert", "<!"], ["Question", "<?"], ["Blue note", "<:"], ["Pulled quote", "<>"], ["Marker note", "<*"], ["Tip", "<+"], ["Stop note", "<-"], ["Lane box", "<="], ["Whisper", "<~"], ["Sticky note", "<$"], ["Console note", "<#"], ["Ribbon note", "<^"], ["Speech bubble", "<@"], ["Tile card", "<&"]]
window.PK = {"PSL_SET": PSL_SET, "toKD": toKD, "toPK": toPK, "guide": guide, "NAMES": NAMES, "DIVIDERS": DIVIDERS, "FENCES": FENCES, "NOTES": NOTES, "QUOTE_MARKS": QUOTE_MARKS}
