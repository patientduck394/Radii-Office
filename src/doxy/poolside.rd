# radix: js strict wrap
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
# name, Keydown open, Keydown close, then the Keydown form read back: [regex, which group is the text]
INLINE = [["b", "**", "**", regex(r"\*\*([^*<>\n]+)\*\*", "g")], ["ring", "!!:O#", "#", regex(r"!!:O#([^#<>\n]+)#(?![_~=.])", "g")], ["lap", "!!:C#", "#", regex(r"!!:C#([^#<>\n]+)#(?![_~=.])", "g")], ["reef", "!!:B#", "#", regex(r"!!:B#([^#<>\n]+)#(?![_~=.])", "g")], ["buoy", "#O#", "#", regex(r"(?<![#:!\w])#O#([^#<>\n]+)#(?![_~=.])", "g")], ["foam", "#C#", "#", regex(r"(?<![#:!\w])#C#([^#<>\n]+)#(?![_~=.])", "g")], ["deep", "#B#", "#", regex(r"(?<![#:!\w])#B#([^#<>\n]+)#(?![_~=.])", "g")], ["sun", "++O~", "++", regex(r"\+\+O~([^+<>\n]+)\+\+", "g")], ["lagoon", "++C~", "++", regex(r"\+\+C~([^+<>\n]+)\+\+", "g")], ["tile", "++B~", "++", regex(r"\+\+B~([^+<>\n]+)\+\+", "g")], ["drop", "~WD~", "~WD~", regex(r"~WD~([^~<>\n]+)~WD~", "g")], ["halo", "#C.halo(", ")", regex(r"#C\.halo\(([^()<>\n]+)\)", "g")], ["sunhalo", "#O.halo(", ")", regex(r"#O\.halo\(([^()<>\n]+)\)", "g")], ["mark", "#C.marker(", ")", regex(r"#C\.marker\(([^()<>\n]+)\)", "g")], ["flag", "#O.marker(", ")", regex(r"#O\.marker\(([^()<>\n]+)\)", "g")], ["ink", "#B(", ")", regex(r"(?<![.\w])#B\(([^()<>\n]+)\)", "g")], ["fire", "#O(", ")", regex(r"(?<![.\w])#O\(([^()<>\n]+)\)", "g")], ["bubble", "++C!", "++", regex(r"\+\+C!([^+<>\n]+)\+\+", "g")], ["pennant", "++O?", "++", regex(r"\+\+O\?([^+<>\n]+)\+\+", "g")], ["sign", "++B%", "++", regex(r"\+\+B%([^+<>\n]+)\+\+", "g")], ["hoop", "++O:", "++", regex(r"\+\+O:([^+<>\n]+)\+\+", "g")], ["beam", "++B^", "++", regex(r"\+\+B\^([^+<>\n]+)\+\+", "g")], ["mist", "++C+", "++", regex(r"\+\+C\+([^+<>\n]+)\+\+", "g")], ["pearl", "=C=", "=C=", regex(r"(?<![=\w])=C=([^=<>\n]+)=C=", "g")], ["badge", ";;O;", ";;", regex(r";;O;([^;<>\n]+);;", "g")], ["pass", "!!B!", "!!", regex(r"!!B!([^!<>\n]+)!!", "g")], ["say", "^^C^", "^^", regex(r"\^\^C\^([^^<>\n]+)\^\^", "g")], ["capsule", "%C%", "%", regex(r"(?<![%\w#])%C%([^%<>\n]+)%(?![\w])", "g")], ["banner", "#%O%", "%", regex(r"#%O%([^%<>\n]+)%(?![\w])", "g")], ["tab", "#^B^", "^", regex(r"#\^B\^([^^<>\n]+)\^", "g")], ["splash", "#+C+", "+", regex(r"#\+C\+([^+<>\n]+)\+", "g")], ["split", "#:O:", ":", regex(r"#:O:([^:<>\n]+):", "g")], ["lens", "#;C;", ";", regex(r"#;C;([^;<>\n]+);", "g")], ["dots", "!!;C#", "#", regex(r"!!;C#([^#<>\n]+)#(?![_~=.])", "g")], ["cone", "!!~O#", "#", regex(r"!!~O#([^#<>\n]+)#(?![_~=.])", "g")], ["frost", "!!%C#", "#", regex(r"!!%C#([^#<>\n]+)#(?![_~=.])", "g")], ["neon", "!!+B#", "#", regex(r"!!\+B#([^#<>\n]+)#(?![_~=.])", "g")], ["shimmer", "!!/C#", "#", regex(r"!!\/C#([^#<>\n]+)#(?![_~=.])", "g")], ["under", "#C#", "#_", regex(r"(?<![#:!\w])#C#([^#<>\n]+)#_", "g")], ["strike", "#O#", "#~", regex(r"(?<![#:!\w])#O#([^#<>\n]+)#~", "g")], ["frame", "#B#", "#=", regex(r"(?<![#:!\w])#B#([^#<>\n]+)#=", "g")], ["cover", "*sp(", ")", regex(r"\*sp\(([^()<>\n]+)\)", "g")], ["i", "*", "*", regex(r"(?<![*\w])\*([^*\s<>][^*<>\n]*?)\*(?![*\w(])", "g")]]
def map_r(r):
    return r[0]
NAMES = INLINE.map(map_r).concat(["blank", "box", "link", "pic"])
FORWARD = RegExp("<(" + NAMES.join("|") + ")\\s([^<>\\n]+)>(?=(<)?)", "g")
# Poolside styles from the Style Gallery (now found with Poolside Style Lookup): <plripple-2 words> is @plripple-2@words@ in Keydown
def map_f(f):
    return f[0]
PSL_SET = Set(window.PSL_DATA.fams.map(map_f) if window.PSL_DATA else [])
PSL_FWD = regex(r"<([a-z][a-z0-9]*)-([1-5])\s([^<>\n]+)>(?=(<)?)", "g")
PSL_BACK = regex(r"@([a-z][a-z0-9]*)-([1-5])@([^@\n]+)@", "g")
ZW = "​"
# (an invisible separator, so two chips written side by side do not run their # marks together)
DIVIDERS = {"rope": "poolside", "lane": "dual", "tile": "notched", "wave": "swallow", "reef": "triple", "step": "stepped", "crest": "crest", "ticket": "ticket", "buoy": "gel", "glass": "glass", "ring": "rim", "water": "aqua", "ripple": "wavy", "dots": "dotted", "dash": "dashed", "zigzag": "zigzag", "glow": "glow", "ruler": "ruler", "stitch": "stitched", "bubbles": "bubbles", "scallop": "scallop", "beacon": "neon", "arrows": "arrows", "fade": "fade"}
# code block styles: Poolside names for Keydown's nine (```js{deep|Title} is ```js{blueprint|Title})
FENCES = {"deep": "blueprint", "foam": "paper", "buoy": "ember", "lane": "terminal", "tile": "mac", "night": "dark", "glow": "neon", "drop": "gel", "diff": "diff"}
FENCE_BACK = {}
def each_k(k):
    FENCE_BACK[FENCES[k]] = k
Object.keys(FENCES).forEach(each_k)
DIV_BACK = {}
def each_k_2(k):
    DIV_BACK[DIVIDERS[k]] = k
Object.keys(DIVIDERS).forEach(each_k_2)
QUOTE_MARKS = "!?*+\\-=~$#^@&"
# (a quote written < plus one of these; <: has its own line below)
# text outside of code fences, inline code and math is where translating happens
SKIP = regex(r"(`[^`\n]+`(?:\{[^}\n]*\})?|\$\$[\s\S]*?\$\$|\$[^$\s][^$\n]*\$)", "g")
def lines(text, f, g):
    fence = False
    def map_l(l):
        if regex(r"^\s*```", "").test(l):
            fence = not fence
            return g(l) if fence and g else l
        return l if fence else f(l)
    return String(text).split("\n").map(map_l).join("\n")
def fenceStyle(map):
    def fn_l(l):
        def replace_all(all, head, st, rest):
            return head + "{" + (map[st.trim()] or st) + rest + "}"
        return l.replace(regex(r"^(\s*```[\w+#.-]*)\{([^}|]*)((?:\|[^}]*)?)\}", ""), replace_all)
    return fn_l
def outside(line, fn):
    out = ""
    last = 0
    let m
    SKIP.lastIndex = 0
    while (m := SKIP.exec(line)):
        out += fn(line.slice(last, m.index)) + m[0]
        last = m.index + m[0].length
    return out + fn(line.slice(last))
# ---------- Poolside Keydown  ->  Keydown ----------
def inlineToKD(s):
    let prev
    do:
        prev = s
        def replace_all_2(all, name, body, next):
            if name == "link":
                const m = regex(r"^(\S+)\s+(.+)$", "").exec(body)
                return "[" + m[2] + "](" + m[1] + ")" + (ZW if next else "") if m else all
            if name == "pic":
                const m = regex(r"^(\S+)(?:\s+(.*))?$", "").exec(body)
                return "![" + (m[2] or "") + "](" + m[1] + ")" if m else all
            if name == "blank":
                const m = regex(r"^(\d+)(?:\|(.*))?$", "").exec(body)
                return "[__" + m[1] + ("|" + m[2] if m[2] else "") + "]" if m else all
            if name == "box":
                const m = regex(r"^(\d+)(?:\|(.*))?$", "").exec(body)
                return "[##" + m[1] + ("|" + m[2] if m[2] else "") + "]" if m else all
            def find_x(x):
                return x[0] == name
            r = INLINE.find(find_x)
            return r[1] + body + r[2] + (ZW if next else "")
        s = s.replace(FORWARD, replace_all_2)
        if PSL_SET.size:
            def replace_all_3(all, id, n, body, next):
                return "@" + id + "-" + n + "@" + body + "@" + (ZW if next else "") if PSL_SET.has(id) else all
            s = s.replace(PSL_FWD, replace_all_3)
    while s != prev
    return s
def blockToKD(l):
    let m
    if (m := regex(r"^(\s*)(\/{1,4})\s+(.*)$", "").exec(l)):
        return m[1] + "#".repeat(m[2].length) + " " + m[3]
    if (m := regex(r"^(\s*)<<\s(.*)$", "").exec(l)):
        return m[1] + "> " + m[2]
    if (m := regex(r"^(\s*)<:\s(.*)$", "").exec(l)):
        return m[1] + "%> " + m[2]
    if (m := RegExp("^(\\s*)<([" + QUOTE_MARKS + ">])\\s(.*)$").exec(l)):
        return m[1] + m[2] + "> " + m[3]
    if (m := regex(r"^(\s*)\(([+.~=*]?)\)\s(.*)$", "").exec(l)):
        return m[1] + (m[2] or "-") + " " + m[3]
    if (m := regex(r"^(\s*)\/~\s+(.*)$", "").exec(l)):
        def map_x(x):
            return x.trim()
        p = m[2].split("|").map(map_x)
        p[0] = DIVIDERS[p[0]] or p[0]
        return m[1] + "::divider{" + p.join("|") + "}"
    if (m := regex(r"^(\s*)\(_\s+(.*?)\s+_\)\s*$", "").exec(l)):
        return m[1] + "::blank{" + m[2] + "}"
    if (m := regex(r"^(\s*)<pic\s+(\S+)(?:\s+(.*))?>\s*$", "").exec(l)):
        return m[1] + "![" + (m[3] or "") + "](" + m[2] + ")"
    # a table: [= Lane | Time =] is the header row (a separator line follows it), [ 1 | 52 ] is a row
    if (m := regex(r"^(\s*)\[=\s(.*)\s=\]\s*$", "").exec(l)):
        cells = m[2].split("|")
        def map_c(c):
            return c.trim()
        def map_2():
            return " --- |"
        return m[1] + "| " + cells.map(map_c).join(" | ") + " |\n" + m[1] + "|" + cells.map(map_2).join("")
    if (m := regex(r"^(\s*)\[\s(.*\|.*)\s\]\s*$", "").exec(l)):
        def map_c_2(c):
            return c.trim()
        return m[1] + "| " + m[2].split("|").map(map_c_2).join(" | ") + " |"
    return l
def toKD(text):
    def lines_fn_l(l):
        return outside(blockToKD(l), inlineToKD)
    return lines(text, lines_fn_l, fenceStyle(FENCES))
# ---------- Keydown  ->  Poolside Keydown ----------
def inlineToPK(s):
    def each_r(r):
        def replace_all_4(all, body):
            return "<" + r[0] + " " + body + ">"
        s = s.replace(r[3], replace_all_4)
    INLINE.forEach(each_r)
    if PSL_SET.size:
        def replace_all_5(all, id, n, body):
            return "<" + id + "-" + n + " " + body + ">" if PSL_SET.has(id) else all
        s = s.replace(PSL_BACK, replace_all_5)
    def replace_a(a, w, u):
        return "<link " + u + " " + w + ">"
    s = s.replace(regex(r"(?<!!)\[([^\]<>\n]+)\]\((https?:\/\/[^)\s]+)\)", "g"), replace_a)
    s = s.replace(regex(r"\u200b(?=<)", "g"), "")
    def replace_a_2(a, n, ans):
        return "<blank " + n + ("|" + ans if ans else "") + ">"
    def replace_a_3(a, n, ans):
        return "<box " + n + ("|" + ans if ans else "") + ">"
    return s.replace(regex(r"\[__(\d+)(?:\|([^\]<>\n]*))?\]", "g"), replace_a_2).replace(regex(r"\[##(\d+)(?:\|([^\]<>\n]*))?\]", "g"), replace_a_3)
def blockToPK(l):
    let m
    if (m := regex(r"^(\s*)(#{1,6})\s+(.*)$", "").exec(l)):
        return m[1] + "/".repeat(m[2].length) + " " + m[3]
    if (m := regex(r"^(\s*)>>\s(.*)$", "").exec(l)):
        return m[1] + "<> " + m[2]
    if (m := regex(r"^(\s*)>\s(.*)$", "").exec(l)):
        return m[1] + "<< " + m[2]
    if (m := regex(r"^(\s*)%>\s(.*)$", "").exec(l)):
        return m[1] + "<: " + m[2]
    if (m := RegExp("^(\\s*)([" + QUOTE_MARKS + "])>\\s(.*)$").exec(l)):
        return m[1] + "<" + m[2] + " " + m[3]
    if (m := regex(r"^(\s*)([-+.~=*])\s(.*)$", "").exec(l)):
        return m[1] + "(" + ("" if m[2] == "-" else m[2]) + ") " + m[3]
    if (m := regex(r"^(\s*)::divider\{([^}|]*)((?:\|[^}|]*){0,2})\}\s*$", "").exec(l)) and DIV_BACK[m[2].trim()]:
        def map_x_2(x):
            return " | " + x.trim()
        return m[1] + "/~ " + DIV_BACK[m[2].trim()] + m[3].split("|").slice(1).map(map_x_2).join("")
    if (m := regex(r"^(\s*)::blank\{([^}]*)\}\s*$", "").exec(l)):
        return m[1] + "(_ " + m[2] + " _)"
    if (m := regex(r"^(\s*)!\[([^\]\n]*)\]\((https:\/\/[^)\s]+)\)\s*$", "").exec(l)):
        return m[1] + "<pic " + m[3] + (" " + m[2] if m[2] else "") + ">"
    return l
# a Keydown table (a header row, a line of ---, then rows) is written [= header =] and [ row ] in Poolside Keydown
def tablesToPK(text):
    L = String(text).split("\n")
    out = []
    fence = False
    cfor let i = 0; i < L.length; i += 1:
        l = L[i]
        if regex(r"^\s*```", "").test(l):
            fence = not fence
            out.push(l)
            continue
        row = not fence and regex(r"^(\s*)\|(.*)\|\s*$", "").exec(l)
        if row and not regex(r"^\s*\|[\s:|-]+\|\s*$", "").test(l):
            def map_c_3(c):
                return c.trim()
            cells = row[2].split("|").map(map_c_3)
            next = L[i + 1]
            if next and regex(r"^\s*\|[\s:|-]+\|\s*$", "").test(next) and regex(r"---", "").test(next):
                out.push(row[1] + "[= " + cells.join(" | ") + " =]")
                i += 1
                continue
            out.push(row[1] + "[ " + cells.join(" | ") + " ]")
            continue
        out.push(l)
    return out.join("\n")
def toPK(text):
    def lines_fn_l_2(l):
        return inlineToPK0(blockToPK(l))
    return lines(tablesToPK(text), lines_fn_l_2, fenceStyle(FENCE_BACK))
def inlineToPK0(l):
    return outside(l, inlineToPK)
# ---------- the reference, drawn live from the same translator ----------
GUIDE = [["Headings", [["/ A big title", ""], ["// A section", ""], ["/// A small heading", ""]]], ["Quotes and callouts", [["<< A quiet quote", ""], ["<! Heads up, a callout", ""], ["<? A question to think about", ""], ["<: A note in blue", ""], ["<> A pulled quote", ""]]], ["More notes", [["<* A marker note, highlighted", ""], ["<+ A tip", ""], ["<- A stop note", ""], ["<= A lane box", ""], ["<~ A whisper", ""], ["<$ A sticky note", ""], ["<# A console note", ""], ["<^ A ribbon note", ""], ["<@ A speech bubble", ""], ["<& A tile card", ""]]], ["Lists", [["() First lane", ""], ["() Second lane", ""], ["(+) A plus item", ""]]], ["Bold, italic and drops", [["Some <b bold> and <i italic> and a <drop water drop>", ""]]], ["Chips", [["<ring orange ring> <lap cyan ring> <reef blue ring>", ""], ["<buoy buoy> <foam foam> <deep deep>", ""], ["<sun sun> <lagoon lagoon> <tile tile>", ""]]], ["More chips: signs and flags", [["<bubble bubble> <pennant pennant> <sign sign> <banner banner> <tab tab> <pass pass>", ""]]], ["More chips: water and light", [["<pearl pearl> <hoop hoop> <beam beam> <mist mist> <lens lens> <splash splash> <say say>", ""]]], ["More chips: badges and frames", [["<badge badge> <capsule capsule> <split split> <dots dots> <cone cone> <frost frost> <neon neon> <shimmer shimmer>", ""]]], ["Underline, strike and frame", [["<under underlined> <strike struck> <frame framed>", ""]]], ["Marks and inks", [["<halo halo> <sunhalo sunhalo> <mark marker> <flag flag> <ink ink> <fire fire>", ""]]], ["Every Poolside style (find them with Styles)", [["<plripple-2 Pool Ripples> <plclear-3 Clear> <pvdotlead-5 Dot Leader>", ""]]], ["Blanks to write in", [["Water is <blank 8|wet> and a box is <box 6>", ""], ["(_ box|2|Write here _)", ""]]], ["Dividers", [["/~ rope | Lane one | blue", ""], ["/~ ring | Lane two | orange", ""], ["/~ glass | Lane three | cyan", ""], ["/~ ripple | Ripple | blue", ""], ["/~ dots | Dots | cyan", ""], ["/~ dash | Dash | orange", ""], ["/~ zigzag | Zigzag | blue", ""], ["/~ glow | Glow | cyan", ""], ["/~ ruler | Ruler | blue", ""], ["/~ stitch | Stitch | orange", ""], ["/~ bubbles | Bubbles | cyan", ""], ["/~ scallop | Scallop | blue", ""], ["/~ beacon | Beacon | orange", ""], ["/~ arrows | Arrows | blue", ""], ["/~ fade | Fade | cyan", ""], ["/~ crest | Crest | orange", ""], ["/~ ticket | Ticket | blue", ""]]], ["Code styles", [["```js{deep|Deep}\nlet a = 1;\n```", ""], ["```js{foam|Foam}\nlet a = 1;\n```", ""], ["```js{buoy|Buoy}\nlet a = 1;\n```", ""], ["```js{lane|Lane}\nls -la\n```", ""], ["```js{tile|Tile}\nlet a = 1;\n```", ""], ["```js{night|Night}\nlet a = 1;\n```", ""], ["```js{glow|Glow}\nlet a = 1;\n```", ""], ["```js{drop|Drop}\nlet a = 1;\n```", ""]]], ["Covers, links and pictures", [["A <cover pool cover> hides a secret until you click it", ""], ["Visit <link https://radii-office.com the Radii Office site>", ""], ["<pic https://radii-office.com/logo.png the logo>", ""]]], ["Tables", [["[= Lane | Swimmer | Time =]\n[ 1 | Ada | 52.3 ]\n[ 2 | Bo | 53.0 ]", ""]]]]
def ESC(t):
    def replace_c(c):
        return {"&": "&amp;", "<": "&lt;", ">": "&gt;"}[c]
    return String(t).replace(regex(r"[&<>]", "g"), replace_c)
def guide(render):
    def map_g(g):
        def map_r_2(r):
            return "<div class=\"pk-row\"><code>" + ESC(r[0]) + "</code><div class=\"pk-draw keydown-doc\">" + render(toKD(r[0])) + "</div></div>"
        return "<h4>" + g[0] + "</h4>" + g[1].map(map_r_2).join("")
    return "<div class=\"pk-guide\"><p class=\"pk-lead\">Poolside Keydown has its own marks. Anything it has no mark for (tables, equations, code fences) is written the Keydown way inside it.</p>" + GUIDE.map(map_g).join("") + "</div>"
# what the toolbar menus list
NOTES = [["Quiet quote", "<<"], ["Alert", "<!"], ["Question", "<?"], ["Blue note", "<:"], ["Pulled quote", "<>"], ["Marker note", "<*"], ["Tip", "<+"], ["Stop note", "<-"], ["Lane box", "<="], ["Whisper", "<~"], ["Sticky note", "<$"], ["Console note", "<#"], ["Ribbon note", "<^"], ["Speech bubble", "<@"], ["Tile card", "<&"]]
window.PK = {"PSL_SET": PSL_SET, "toKD": toKD, "toPK": toPK, "guide": guide, "NAMES": NAMES, "DIVIDERS": DIVIDERS, "FENCES": FENCES, "NOTES": NOTES, "QUOTE_MARKS": QUOTE_MARKS}
