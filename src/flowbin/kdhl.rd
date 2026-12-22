# radix: js
# Flowbin Keydown source highlighter (Unlicense / CC0): turns Keydown text into colored HTML spans (m-h headings, m-k marks, m-n chips, m-s strings...).
# Copied from the Writeout Source mode highlighter so every chip family, tag and block is colored by its shape. Exposes Flowbin.kdhl.highlight(text).
def fn_root_x2hl(root):
    use strict
    def escH(t):
        def replace_c(c):
            return {"&": "&amp;", "<": "&lt;", ">": "&gt;"}[c]
        return String(t).replace(regex(r"[&<>]", "g"), replace_c)
    def sp(cls, t):
        return "<span class=\"" + cls + "\">" + escH(t) + "</span>"
    # chip and tag marks: ++R+ ++ ;;R; !!#R# #R# ##  ~X~ =R= ^^R^ %R% &&  *sp(  @family-1@  and friends
    MARKS = "\\{badge\\b[^{}\\n]*\\}|\\{(?:bar|mark|tip)(?:\\s+[#\\w-]+)*(?:\\|[^{}\\n]*)?\\}|\\{/?(?:sc|dots|dim|tip)\\}|\\+\\+[A-Z]{1,2}(?:==|~~|\\^\\^|!!|%%|\\?\\?|##|\\.\\.|--|,,|\\|\\||<<|>>|\\(\\(|\\)\\)|\"\"|\\x27\\x27|\\]\\]|\\}\\}|::|//|;;|\\*\\*|__|&&|@@|[=~^!%?*#\\-/:.,;<>|_+$)}@(&\"\\x27{\\[0-9]\\]|[=~^!%?*#\\-/:.,;&+$@_0-9]\\)|[=~^!%?*#\\-/:.,;&+$@_0-9][}:]|[=~^!%?*#\\-/:.,;&+$@_0-9]\\(|[+~!%?*:^=/\\-@;#&.,_$|<>()\\[\\]{}\"\\x271234567890])|;;[A-Z]{1,2}[;:~]|(?:~~|==|//|\\(\\()[A-Z]{1,2}[~=./(^]|!!?[#^~=+%:;\\-?/*@!&<>()\\[\\]{}|_,.\"\\x270-9]\\]?[A-Z]{1,2}[#!]?|[!?]{2}[A-Z]{1,2}[!?]|#\\/[A-Z]{1,2}[\\/=~+^%!?#.\\-*@&$|<>_()\\[\\]{}\"1-4]|#[A-Z]{1,2}#(?:[_~=.][a-z]*)?|~[A-Z][A-Z0-9-]*~|=[A-Z]{1,2}=|\\^\\^[A-Z]{1,2}\\^|%[A-Z]{1,2}%|%\\d{1,2}%[A-Z]{1,2}%|&&|@[a-z0-9]+(?:-[1-5])?@|##|#_|#~|#=|#\\]|#-|#\\[\\[|#\\[|#>|\\+\\+|;;|\\^\\^|!!|\\?\\?|\\*>|\\+>"
    INLINE = new RegExp("(`[^`\\n]+`(?:\\{[A-Za-z0-9|-]+\\})?)|(\\$\\$[^$\\n]+\\$\\$|\\$[^$\\n]+\\$)|(\\[\\[[^\\]\\n]+\\]\\]|\\[[^\\]\\n]+\\]\\([^)\\n]+\\))|(\\*\\*[^*\\n]+\\*\\*)|(\\{\\{[^{}\\n]*\\}\\}|\\[\\^[^\\]\\n]+\\]|\\{align=[a-z]+\\})|(#[A-Z]{1,2}(?:\\.[a-z]+)?\\(|\\*sp\\(|#[%^+:;][A-Z]{1,2}[%^+:;]|!!?[#^~=+%:;\\-?/*@!&<>()\\[\\]{}|_,.\"\\x270-9]\\]?[A-Z]{1,2}#)|(" + MARKS + ")|(\\*[^*\\s][^*\\n]*\\*)|(⟪…[^⟫\\n]*⟫)|(\\[(?:__|##)\\d+(?:\\|[^\\]\\n]*)?\\])", "g")
    # every chip family that is written as an opener, the words and a closer (the many #<mark>C<mark>text<mark> families, ,,R,text,, __R_text__ %%R%text%% ((R(text)) =+R+=text=+R+= %1%name%text%## {tag}text{/tag} [R]__text__):
    # one rule finds them all by their shape, so a new family is colored without anyone touching this list
    SHAPE = new RegExp(["#(?<m>[^\\sA-Za-z0-9#]{1,2})[A-Z]{1,2}\\k<m>(?:(?!\\k<m>)[^\\n])+\\k<m>", "(?<![\\w:/])(?<p>==|~~|\\/\\/|;;|!!|\\?\\?|,,|__|%%)[A-Z]{1,2}[^A-Za-z0-9\\s](?:(?!\\k<p>)[^\\n])+\\k<p>", "\\(\\([A-Z]{1,2}[^A-Za-z0-9\\s](?:(?!\\)\\))[^\\n])+\\)\\)", "=\\+[A-Z]{1,2}\\+=[^\\n]+?=\\+[A-Z]{1,2}\\+=", "%\\d{1,2}%[A-Za-z]+%[^%\\n]+%##", "\\{(?<t>[a-z][\\w-]*)\\}(?:(?!\\{\\/\\k<t>\\})[^\\n])*\\{\\/\\k<t>\\}", "(?<![\\w;]);(?<st>[A-Z]{2});(?:(?!;\\k<st>;)[^\\n])+;\\k<st>;", "\\[(?:[A-Z]{1,2}|#[0-9a-fA-F]{3,8})\\](?:__|~_|-_)[^\\n]+?(?:__|_~|_-)"].join("|"), "g")
    SHAPE_OPEN = regex(r"^(?:#(?<m>[^\sA-Za-z0-9#]{1,2})[A-Z]{1,2}\k<m>|(?<p>==|~~|\/\/|;;|!!|\?\?|,,|__|%%)[A-Z]{1,2}[^A-Za-z0-9\s]|(?<pp>\(\()[A-Z]{1,2}[^A-Za-z0-9\s]|(?<eq>=\+[A-Z]{1,2}\+=)|(?<pc>%\d{1,2}%[A-Za-z]+%)|(?<tag>\{[a-z][\w-]*\})|(?<stn>;[A-Z]{2};)|(?<ul>\[(?:[A-Z]{1,2}|#[0-9a-fA-F]{3,8})\](?:__|~_|-_)))", "")
    def shapeParts(c):
        # { op, cl } of a chip written in one of the shapes above (null when it is not one of them)
        o = SHAPE_OPEN.exec(c)
        if not o:
            return None
        g = o.groups
        op = o[0]
        cl = g.m or g.p or ("))" if g.pp else (op if g.eq else ("%##" if g.pc else (op if g.stn else ("{/" + op.slice(1) if g.tag else ({"__": "__", "~_": "_~", "-_": "_-"}[op.slice(-2)] if g.ul else ""))))))
        return {"op": op, "cl": cl}
    def hlShape(c):
        sh = shapeParts(c)
        if not sh:
            return escH(c)
        return sp("m-n", sh.op) + hlInline(c.slice(sh.op.length, c.length - sh.cl.length)) + sp("m-n", sh.cl)
    def hlInline(t):
        out = ""
        last = 0
        let m
        re = new RegExp(SHAPE.source, "g")
        while (m := re.exec(t)):
            if m.index > last:
                out += hlInline0(t.slice(last, m.index))
            out += hlShape(m[0])
            last = m.index + m[0].length
            if m[0].length == 0:
                re.lastIndex += 1
        return out + hlInline0(t.slice(last)) if last else hlInline0(t)
    # (bold, italic and the (...) forms hold more Keydown inside them, so their insides are colored too)
    def hlInline0(t):
        out = ""
        last = 0
        let m
        re = new RegExp(INLINE.source, "g")
        # (its own copy: the insides are colored by calling this again)
        while (m := re.exec(t)):
            if m.index > last:
                out += escH(t.slice(last, m.index))
            let end = m.index + m[0].length
            if m[4]:
                out += "<span class=\"m-b\"><span class=\"m-x\">**</span>" + hlInline(m[0].slice(2, -2)) + "<span class=\"m-x\">**</span></span>"
            elif m[8]:
                out += "<span class=\"m-i\"><span class=\"m-x\">*</span>" + hlInline(m[0].slice(1, -1)) + "<span class=\"m-x\">*</span></span>"
            elif m[6]:
                # a name( ... ): the closing ) is the one that matches, counting any ( ) inside
                let depth = 1
                let i = end
                const paren = m[0].charAt(m[0].length - 1) == "("
                const closer = ")" if paren else m[0].charAt(m[0].length - 1)
                # (#:G:text: and its cousins end with the same mark that opened them)
                if paren:
                    while i < t.length and depth > 0:
                        if t.charAt(i) == "(":
                            depth += 1
                        elif t.charAt(i) == ")":
                            depth -= 1
                        i += 1
                else:
                    depth = 1
                    while i < t.length:
                        const ch = t.charAt(i)
                        if ch == "$":
                            const z = t.indexOf("$", i + 1)
                            if z > 0:
                                i = z + 1
                                continue
                        # (math inside can hold the mark)
                        if ch == closer:
                            depth = 0
                            i += 1
                            break
                        i += 1
                if depth == 0 and regex(r"^#[A-Z]{1,2}\($", "").test(m[0]):
                    # #R(words): Color Ink. The words are bold and in the ink's color (the color follows the chip-colors setting), the #R( and ) are dimmed like the ** of bold
                    const hex = CHIP_HEX[m[0].charAt(1)] or ""
                    out += "<span class=\"m-ink\"" + (" style=\"--chipc:" + hex + "\"" if hex else "") + "><span class=\"m-x\">" + escH(m[0]) + "</span>" + hlInline(t.slice(end, i - 1)) + "<span class=\"m-x\">" + escH(closer) + "</span></span>"
                    end = i
                    re.lastIndex = i
                elif depth == 0:
                    out += sp("m-n", m[0]) + hlInline(t.slice(end, i - 1)) + sp("m-n", closer)
                    end = i
                    re.lastIndex = i
                else:
                    out += sp("m-n", m[0])
            else:
                out += sp("m-p" if m[10] else ("m-f" if m[9] else ("m-s" if m[1] else ("m-m" if m[2] else ("m-l" if m[3] else ("m-p" if m[5] else "m-n"))))), m[0])
            last = end
            if m[0].length == 0:
                re.lastIndex += 1
            elif end != m.index + m[0].length:
                re.lastIndex = end
        return out + escH(t.slice(last))
    CODE_RE = regex("(#.*$)|(\"(?:[^\"\\\\]|\\\\.)*\"|'(?:[^'\\\\]|\\\\.)*')|\\b(\\d+(?:\\.\\d+)?)\\b|\\b(fn|var|temp|if|elif|else|while|for|in|return|break|continue|and|or|not|true|false|null)\\b|\\b([A-Za-z_]\\w*)(?=\\()", "g")
    def hlCode(t):
        out = ""
        last = 0
        let m
        CODE_RE.lastIndex = 0
        while (m := CODE_RE.exec(t)):
            if m.index > last:
                out += escH(t.slice(last, m.index))
            out += sp("m-c" if m[1] else ("m-s" if m[2] else ("m-n" if m[3] else ("m-k" if m[4] else "m-h"))), m[0])
            last = m.index + m[0].length
        return out + escH(t.slice(last))
    CHIP_HEX = {"R": "#ef4444", "O": "#f97316", "Y": "#eab308", "G": "#22c55e", "L": "#84cc16", "T": "#14b8a6", "C": "#06b6d4", "B": "#3b82f6", "I": "#6366f1", "P": "#a855f7", "K": "#ec4899", "M": "#d946ef", "W": "#94a3b8", "F": "#94a3b8", "D": "#475569"}
    def hlLines(text):
        fence = False
        def map_line(line):
            let m
            if regex(r"^\s*⟪…[^⟫\n]*⟫\s*$", "").test(line):
                return sp("m-f", line)
            if not fence and (m := regex(r'^(@@[a-z]+)(=?)("[^"]*")?(```)\s*$', "").exec(line.trim())):
                fence = True
                return sp("m-k", m[1]) + escH(m[2]) + (sp("m-s", m[3]) if m[3] else "") + sp("m-p", m[4])
            if (m := regex(r"^(\s*```)([A-Za-z0-9_+#.-]*)(\{[^}]*\})?\s*$", "").exec(line)) and not fence and (m[2] or m[3]):
                fence = True
                return sp("m-p", m[1]) + (sp("m-k", m[2]) if m[2] else "") + (sp("m-s", m[3]) if m[3] else "")
            if regex(r"^\s*```", "").test(line):
                fence = not fence
                return sp("m-p", line)
            if fence:
                return hlCode(line)
            if (m := regex(r"^(\|+)(.*)$", "").exec(line)) and not regex(r"^\|.*\|(\{[a-z]+\})?\s*$", "").test(line):
                return sp("m-d", m[1]) + highlight(m[2])
            if regex(r"^\s*([-*_=])\1{2,}\s*$", "").test(line):
                return sp("m-d", line)
            if (m := regex(r"^(\s*)(#{1,6}|#=)(\s+)(.*)$", "").exec(line)):
                return escH(m[1]) + sp("m-h", m[2] + m[3]) + "<span class=\"m-h\">" + hlInline(m[4]) + "</span>"
            if (m := regex(r"^(\s*)(!>|\?>|>>|%>|\*>|\+>|->|=>|~>|\$>|#>|\^>|@>|&>|>)(\s+)(.*)$", "").exec(line)):
                return escH(m[1]) + sp("m-k", m[2]) + escH(m[3]) + hlInline(m[4])
            if (m := regex(r"^(\s*)(-#)(\s+)(.*)$", "").exec(line)):
                return escH(m[1]) + sp("m-k", m[2]) + escH(m[3]) + "<span class=\"m-dim\">" + hlInline(m[4]) + "</span>"
            if (m := regex(r"^(\s*)([*+\-.~=])(\s+)(.*)$", "").exec(line)):
                return escH(m[1]) + sp("m-k", m[2]) + escH(m[3]) + hlInline(m[4])
            if (m := regex(r"^(::[a-z]+)(\{[^}]*\})?(.*)$", "").exec(line)):
                return sp("m-k", m[1]) + (sp("m-p", m[2]) if m[2] else "") + hlInline(m[3])
            if (m := regex(r'^(@@[a-z]+)(=")(.*)(")\s*$', "").exec(line)):
                return sp("m-k", m[1]) + escH(m[2]) + sp("m-s", m[3]) + escH(m[4])
            if regex(r"^\|.*\|(\{[a-z]+\})?\s*$", "").test(line):
                def map_c(c, i, a):
                    return hlInline(c)
                return line.split("|").map(map_c).join(sp("m-k", "|"))
            return hlInline(line)
        return String(text).split("\n").map(map_line)
    def highlight(text):
        return hlLines(text).join("\n")
    root.Flowbin = root.Flowbin or {}
    root.Flowbin.kdhl = {"highlight": highlight, "hlInline": hlInline, "escH": escH}
fn_root_x2hl(window if typeof(window) != "undefined" else globalThis)
