# radix: js
# Flowbin Keydown source highlighter (Unlicense / CC0): turns Keydown text into colored HTML spans (m-h headings, m-k marks, m-n chips, m-s strings...).
# Copied from the Writeout Source mode highlighter so every chip family, tag and block is colored by its shape. Exposes Flowbin.kdhl.highlight(text).
def _cbx2hl_1(root):
    js("'use strict'")
    def _cbx2hl_2(t):
        def _cbx2hl_3(c):
            return {"&": "&amp;", "<": "&lt;", ">": "&gt;"}[c]
        return String(t).replace(regex("[&<>]", "g"), _cbx2hl_3)
    escH = _cbx2hl_2
    def _cbx2hl_4(cls, t):
        return ((("<span class=\"" + cls) + "\">") + escH(t)) + "</span>"
    sp = _cbx2hl_4
    # chip and tag marks: ++R+ ++ ;;R; !!#R# #R# ##  ~X~ =R= ^^R^ %R% &&  *sp(  @family-1@  and friends
    MARKS = "\\{badge\\b[^{}\\n]*\\}|\\{(?:bar|mark|tip)(?:\\s+[#\\w-]+)*(?:\\|[^{}\\n]*)?\\}|\\{/?(?:sc|dots|dim|tip)\\}|\\+\\+[A-Z]{1,2}(?:==|~~|\\^\\^|!!|%%|\\?\\?|##|\\.\\.|--|,,|\\|\\||<<|>>|\\(\\(|\\)\\)|\"\"|\\x27\\x27|\\]\\]|\\}\\}|::|//|;;|\\*\\*|__|&&|@@|[=~^!%?*#\\-/:.,;<>|_+$)}@(&\"\\x27{\\[0-9]\\]|[=~^!%?*#\\-/:.,;&+$@_0-9]\\)|[=~^!%?*#\\-/:.,;&+$@_0-9][}:]|[=~^!%?*#\\-/:.,;&+$@_0-9]\\(|[+~!%?*:^=/\\-@;#&.,_$|<>()\\[\\]{}\"\\x271234567890])|;;[A-Z]{1,2}[;:~]|(?:~~|==|//|\\(\\()[A-Z]{1,2}[~=./(^]|!!?[#^~=+%:;\\-?/*@!&<>()\\[\\]{}|_,.\"\\x270-9]\\]?[A-Z]{1,2}[#!]?|[!?]{2}[A-Z]{1,2}[!?]|#\\/[A-Z]{1,2}[\\/=~+^%!?#.\\-*@&$|<>_()\\[\\]{}\"1-4]|#[A-Z]{1,2}#(?:[_~=.][a-z]*)?|~[A-Z][A-Z0-9-]*~|=[A-Z]{1,2}=|\\^\\^[A-Z]{1,2}\\^|%[A-Z]{1,2}%|%\\d{1,2}%[A-Z]{1,2}%|&&|@[a-z0-9]+(?:-[1-5])?@|##|#_|#~|#=|#\\]|#-|#\\[\\[|#\\[|#>|\\+\\+|;;|\\^\\^|!!|\\?\\?|\\*>|\\+>"
    INLINE = new RegExp(("(`[^`\\n]+`(?:\\{[A-Za-z0-9|-]+\\})?)|(\\$\\$[^$\\n]+\\$\\$|\\$[^$\\n]+\\$)|(\\[\\[[^\\]\\n]+\\]\\]|\\[[^\\]\\n]+\\]\\([^)\\n]+\\))|(\\*\\*[^*\\n]+\\*\\*)|(\\{\\{[^{}\\n]*\\}\\}|\\[\\^[^\\]\\n]+\\]|\\{align=[a-z]+\\})|(#[A-Z]{1,2}(?:\\.[a-z]+)?\\(|\\*sp\\(|#[%^+:;][A-Z]{1,2}[%^+:;]|!!?[#^~=+%:;\\-?/*@!&<>()\\[\\]{}|_,.\"\\x270-9]\\]?[A-Z]{1,2}#)|(" + MARKS) + ")|(\\*[^*\\s][^*\\n]*\\*)|(⟪…[^⟫\\n]*⟫)|(\\[(?:__|##)\\d+(?:\\|[^\\]\\n]*)?\\])", "g")
    # every chip family that is written as an opener, the words and a closer (the many #<mark>C<mark>text<mark> families, ,,R,text,, __R_text__ %%R%text%% ((R(text)) =+R+=text=+R+= %1%name%text%## {tag}text{/tag} [R]__text__):
    # one rule finds them all by their shape, so a new family is colored without anyone touching this list
    SHAPE = new RegExp(["#(?<m>[^\\sA-Za-z0-9#]{1,2})[A-Z]{1,2}\\k<m>(?:(?!\\k<m>)[^\\n])+\\k<m>", "(?<![\\w:/])(?<p>==|~~|\\/\\/|;;|!!|\\?\\?|,,|__|%%)[A-Z]{1,2}[^A-Za-z0-9\\s](?:(?!\\k<p>)[^\\n])+\\k<p>", "\\(\\([A-Z]{1,2}[^A-Za-z0-9\\s](?:(?!\\)\\))[^\\n])+\\)\\)", "=\\+[A-Z]{1,2}\\+=[^\\n]+?=\\+[A-Z]{1,2}\\+=", "%\\d{1,2}%[A-Za-z]+%[^%\\n]+%##", "\\{(?<t>[a-z][\\w-]*)\\}(?:(?!\\{\\/\\k<t>\\})[^\\n])*\\{\\/\\k<t>\\}", "(?<![\\w;]);(?<st>[A-Z]{2});(?:(?!;\\k<st>;)[^\\n])+;\\k<st>;", "\\[(?:[A-Z]{1,2}|#[0-9a-fA-F]{3,8})\\](?:__|~_|-_)[^\\n]+?(?:__|_~|_-)"].join("|"), "g")
    SHAPE_OPEN = regex("^(?:#(?<m>[^\\sA-Za-z0-9#]{1,2})[A-Z]{1,2}\\k<m>|(?<p>==|~~|\\/\\/|;;|!!|\\?\\?|,,|__|%%)[A-Z]{1,2}[^A-Za-z0-9\\s]|(?<pp>\\(\\()[A-Z]{1,2}[^A-Za-z0-9\\s]|(?<eq>=\\+[A-Z]{1,2}\\+=)|(?<pc>%\\d{1,2}%[A-Za-z]+%)|(?<tag>\\{[a-z][\\w-]*\\})|(?<stn>;[A-Z]{2};)|(?<ul>\\[(?:[A-Z]{1,2}|#[0-9a-fA-F]{3,8})\\](?:__|~_|-_)))", "")
    def shapeParts(c):
        # { op, cl } of a chip written in one of the shapes above (null when it is not one of them)
        o = SHAPE_OPEN.exec(c)
        if not o:
            return None
        g = o.groups
        op = o[0]
        cl = (g.m or g.p) or ("))" if g.pp else (op if g.eq else ("%##" if g.pc else (op if g.stn else (("{/" + op.slice(1)) if g.tag else ({"__": "__", "~_": "_~", "-_": "_-"}[op.slice(-2)] if g.ul else ""))))))
        return {"op": op, "cl": cl}
    def hlShape(c):
        sh = shapeParts(c)
        if not sh:
            return escH(c)
        return (sp("m-n", sh.op) + hlInline(c.slice(sh.op.length, c.length - sh.cl.length))) + sp("m-n", sh.cl)
    def hlInline(t):
        out = ""
        last = 0
        let m
        re = new RegExp(SHAPE.source, "g")
        js(r"""while ((m = re.exec(t))) {
            if (m.index > last) out += hlInline0(t.slice(last, m.index));
            out += hlShape(m[0]); last = m.index + m[0].length;
            if (m[0].length === 0) re.lastIndex++;
        }""")
        return (out + hlInline0(t.slice(last))) if last else hlInline0(t)
    # (bold, italic and the (...) forms hold more Keydown inside them, so their insides are colored too)
    def hlInline0(t):
        out = ""
        last = 0
        let m
        re = new RegExp(INLINE.source, "g")
        # (its own copy: the insides are colored by calling this again)
        js(r"""while ((m = re.exec(t))) {
            if (m.index > last) out += escH(t.slice(last, m.index));
            let end = m.index + m[0].length;
            if (m[4]) out += '<span class="m-b"><span class="m-x">**</span>' + hlInline(m[0].slice(2, -2)) + '<span class="m-x">**</span></span>';
            else if (m[8]) out += '<span class="m-i"><span class="m-x">*</span>' + hlInline(m[0].slice(1, -1)) + '<span class="m-x">*</span></span>';
            else if (m[6]) {
                // a name( ... ): the closing ) is the one that matches, counting any ( ) inside
                let depth = 1, i = end;
                const paren = m[0].charAt(m[0].length - 1) === '(';
                const closer = paren ? ')' : m[0].charAt(m[0].length - 1);   // (#:G:text: and its cousins end with the same mark that opened them)
                if (paren) { while (i < t.length && depth > 0) { if (t.charAt(i) === '(') depth++; else if (t.charAt(i) === ')') depth--; i++; } }
                else {
                    depth = 1;
                    while (i < t.length) {
                        const ch = t.charAt(i);
                        if (ch === '$') { const z = t.indexOf('$', i + 1); if (z > 0) { i = z + 1; continue; } }   // (math inside can hold the mark)
                        if (ch === closer) { depth = 0; i++; break; }
                        i++;
                    }
                }
                if (depth === 0 && /^#[A-Z]{1,2}\($/.test(m[0])) {
                    // #R(words): Color Ink. The words are bold and in the ink's color (the color follows the chip-colors setting), the #R( and ) are dimmed like the ** of bold
                    const hex = CHIP_HEX[m[0].charAt(1)] || '';
                    out += '<span class="m-ink"' + (hex ? ' style="--chipc:' + hex + '"' : '') + '><span class="m-x">' + escH(m[0]) + '</span>' + hlInline(t.slice(end, i - 1)) + '<span class="m-x">' + escH(closer) + '</span></span>'; end = i; re.lastIndex = i;
                }
                else if (depth === 0) { out += sp('m-n', m[0]) + hlInline(t.slice(end, i - 1)) + sp('m-n', closer); end = i; re.lastIndex = i; }
                else out += sp('m-n', m[0]);
            } else out += sp(m[10] ? 'm-p' : m[9] ? 'm-f' : m[1] ? 'm-s' : m[2] ? 'm-m' : m[3] ? 'm-l' : m[5] ? 'm-p' : 'm-n', m[0]);
            last = end;
            if (m[0].length === 0) re.lastIndex++;
            else if (end !== m.index + m[0].length) re.lastIndex = end;
        }""")
        return out + escH(t.slice(last))
    CODE_RE = regex("(#.*$)|(\"(?:[^\"\\\\]|\\\\.)*\"|'(?:[^'\\\\]|\\\\.)*')|\\b(\\d+(?:\\.\\d+)?)\\b|\\b(fn|var|temp|if|elif|else|while|for|in|return|break|continue|and|or|not|true|false|null)\\b|\\b([A-Za-z_]\\w*)(?=\\()", "g")
    def hlCode(t):
        out = ""
        last = 0
        let m
        CODE_RE.lastIndex = 0
        js(r"""while ((m = CODE_RE.exec(t))) {
            if (m.index > last) out += escH(t.slice(last, m.index));
            out += sp(m[1] ? 'm-c' : m[2] ? 'm-s' : m[3] ? 'm-n' : m[4] ? 'm-k' : 'm-h', m[0]);
            last = m.index + m[0].length;
        }""")
        return out + escH(t.slice(last))
    CHIP_HEX = {"R": "#ef4444", "O": "#f97316", "Y": "#eab308", "G": "#22c55e", "L": "#84cc16", "T": "#14b8a6", "C": "#06b6d4", "B": "#3b82f6", "I": "#6366f1", "P": "#a855f7", "K": "#ec4899", "M": "#d946ef", "W": "#94a3b8", "F": "#94a3b8", "D": "#475569"}
    def hlLines(text):
        fence = False
        def _cbx2hl_5(line):
            let m
            if regex("^\\s*⟪…[^⟫\\n]*⟫\\s*$", "").test(line):
                return sp("m-f", line)
            js(r"""if (!fence && (m = /^(@@[a-z]+)(=?)("[^"]*")?(```)\s*$/.exec(line.trim()))) { fence = true; return sp('m-k', m[1]) + escH(m[2]) + (m[3] ? sp('m-s', m[3]) : '') + sp('m-p', m[4]); }""")
            js(r"""if ((m = /^(\s*```)([A-Za-z0-9_+#.-]*)(\{[^}]*\})?\s*$/.exec(line)) && !fence && (m[2] || m[3])) { fence = true; return sp('m-p', m[1]) + (m[2] ? sp('m-k', m[2]) : '') + (m[3] ? sp('m-s', m[3]) : ''); }""")
            if regex("^\\s*```", "").test(line):
                fence = not fence
                return sp("m-p", line)
            if fence:
                return hlCode(line)
            js(r"""if ((m = /^(\|+)(.*)$/.exec(line)) && !/^\|.*\|(\{[a-z]+\})?\s*$/.test(line)) return sp('m-d', m[1]) + highlight(m[2]);""")
            if regex("^\\s*([-*_=])\\1{2,}\\s*$", "").test(line):
                return sp("m-d", line)
            js(r"""if ((m = /^(\s*)(#{1,6}|#=)(\s+)(.*)$/.exec(line))) return escH(m[1]) + sp('m-h', m[2] + m[3]) + '<span class="m-h">' + hlInline(m[4]) + '</span>';""")
            js(r"""if ((m = /^(\s*)(!>|\?>|>>|%>|\*>|\+>|->|=>|~>|\$>|#>|\^>|@>|&>|>)(\s+)(.*)$/.exec(line))) return escH(m[1]) + sp('m-k', m[2]) + escH(m[3]) + hlInline(m[4]);""")
            js(r"""if ((m = /^(\s*)(-#)(\s+)(.*)$/.exec(line))) return escH(m[1]) + sp('m-k', m[2]) + escH(m[3]) + '<span class="m-dim">' + hlInline(m[4]) + '</span>';""")
            js(r"""if ((m = /^(\s*)([*+\-.~=])(\s+)(.*)$/.exec(line))) return escH(m[1]) + sp('m-k', m[2]) + escH(m[3]) + hlInline(m[4]);""")
            js(r"""if ((m = /^(::[a-z]+)(\{[^}]*\})?(.*)$/.exec(line))) return sp('m-k', m[1]) + (m[2] ? sp('m-p', m[2]) : '') + hlInline(m[3]);""")
            js(r"""if ((m = /^(@@[a-z]+)(=")(.*)(")\s*$/.exec(line))) return sp('m-k', m[1]) + escH(m[2]) + sp('m-s', m[3]) + escH(m[4]);""")
            if regex("^\\|.*\\|(\\{[a-z]+\\})?\\s*$", "").test(line):
                def _cbx2hl_6(c, i, a):
                    return hlInline(c)
                return line.split("|").map(_cbx2hl_6).join(sp("m-k", "|"))
            return hlInline(line)
        return String(text).split("\n").map(_cbx2hl_5)
    def highlight(text):
        return hlLines(text).join("\n")
    root.Flowbin = root.Flowbin or {}
    root.Flowbin.kdhl = {"highlight": highlight, "hlInline": hlInline, "escH": escH}
_cbx2hl_1(window if ((typeof(window)) != "undefined") else globalThis)
