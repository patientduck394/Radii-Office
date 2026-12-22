# radix: js
# NextScript: a Python-like language for making websites. Uncopyright.
# One .ns file holds the page, its styles (NWSS), its custom Keydown styles and its logic.
# NS.compile(source) -> { ok, errors, title, program, css }, and NS.page(result, libs) -> a whole single-file website.
# How it works: the page: blocks are rewritten into Wython functions that build the screen, and everything is translated to JavaScript by WY.
def _cbcybw_1(root):
    js("'use strict'")
    CONTAINERS = {"box": 1, "row": 1, "column": 1, "card": 1, "grid": 1, "header": 1, "footer": 1, "nav": 1, "list": 1, "group": 1}
    LEAVES = {"title": 1, "heading": 1, "text": 1, "button": 1, "link": 1, "image": 1, "input": 1, "textarea": 1, "checkbox": 1, "slider": 1, "select": 1, "keydown": 1, "divider": 1, "spacer": 1, "badge": 1, "progress": 1, "quote": 1, "code": 1, "item": 1}
    BOUND = {"input": 1, "textarea": 1, "checkbox": 1, "slider": 1, "select": 1}
    def _cbcybw_2(line, msg):
        e = new Error(msg)
        e.line = line
        raise e
    fail = _cbcybw_2
    # ----- reading: lines with their indent; strings and brackets may run over several lines; style, keystyle and keydown blocks stay raw -----
    def scan(text, st):
        cfor var i = 0; i < text.length; i += 1:
            var c = text[i]
            if st.q:
                if c == "\\":
                    i += 1
                    continue
                if (text.substr(i, 3) == ((st.q + st.q) + st.q)) if st.triple else (c == st.q):
                    if st.triple:
                        i += 2
                    st.q = ""
                continue
            if c == "#":
                return text.slice(0, i)
            if (c == "\"") or (c == "'"):
                st.q = c
                st.triple = text.substr(i, 3) == ((c + c) + c)
                if st.triple:
                    i += 2
                continue
            if ((c == "(") or (c == "[")) or (c == "{"):
                st.depth += 1
            elif ((c == ")") or (c == "]")) or (c == "}"):
                st.depth -= 1
        if st.q and (not st.triple):
            st.q = ""
        return text
    def _cbcybw_3(l):
        m = regex("^[ \\t]*", "").exec(l)[0]
        return m.replace(regex("\\t", "g"), "    ").length
    indentOf = _cbcybw_3
    def read(src):
        lines = String(src).replace(regex("\\r\\n?", "g"), "\n").split("\n")
        top = {"indent": -1, "kids": []}
        stack = [top]
        cfor var i = 0; i < lines.length; i += 1:
            var first = lines[i]
            if (not first.trim()) or (first.trim()[0] == "#"):
                continue
            var ind = indentOf(first)
            var st = {"q": "", "triple": False, "depth": 0}
            var start = i
            var parts = [scan(first.replace(regex("^[ \\t]+", ""), ""), st)]
            while (st.q or (st.depth > 0)) and ((i + 1) < lines.length):
                js(r"""parts.push(scan(lines[++i], st));""")
            if st.q:
                fail(start + 1, "A string is never closed")
            var node = {"indent": ind, "text": parts.join("\n").replace(regex("\\s+$", ""), ""), "line": start + 1, "kids": []}
            if regex("^(style:|keystyle\\s.*:|keydown(\\.[\\w-]+)*\\s*:)$", "").test(node.text):
                var raw = []
                var min = 1e9
                while ((i + 1) < lines.length) and ((not lines[i + 1].trim()) or (indentOf(lines[i + 1]) > ind)):
                    js(r"""var l = lines[++i].replace(/\t/g, '    ');""")
                    declare l
                    raw.push(l)
                    if l.trim():
                        min = Math.min(min, indentOf(l))
                while raw.length and (not raw[raw.length - 1].trim()):
                    raw.pop()
                def _cbcybw_4(l):
                    return l.slice(0 if (min == 1e9) else min)
                node.raw = raw.map(_cbcybw_4).join("\n")
            while stack[stack.length - 1].indent >= ind:
                stack.pop()
            stack[stack.length - 1].kids.push(node)
            stack.push(node)
        return top.kids
    def splitArgs(s, line):
        out = []
        cur = ""
        depth = 0
        q = ""
        triple = False
        cfor var i = 0; i < s.length; i += 1:
            var c = s[i]
            if q:
                cur += c
                if c == "\\":
                    js(r"""cur += s[++i] || '';""")
                    continue
                if (s.substr(i, 3) == ((q + q) + q)) if triple else (c == q):
                    if triple:
                        cur += q + q
                        i += 2
                    q = ""
                continue
            if (c == "\"") or (c == "'"):
                q = c
                triple = s.substr(i, 3) == ((c + c) + c)
                cur += ((c + c) + c) if triple else c
                if triple:
                    i += 2
                continue
            if "([{".indexOf(c) >= 0:
                depth += 1
            if ")]}".indexOf(c) >= 0:
                depth -= 1
            if (c == ",") and (not depth):
                out.push(cur.trim())
                cur = ""
                continue
            cur += c
        if cur.trim():
            out.push(cur.trim())
        return out
    def element(text):
        m = regex("^([a-z]+)((?:\\.[A-Za-z0-9_-]+)*)([\\s\\S]*)$", "").exec(text)
        if (not m) or (not (CONTAINERS[m[1]] or LEAVES[m[1]])):
            return None
        rest = m[3]
        block = regex(":\\s*$", "").test(rest)
        if rest and (not regex("^[\\s:]", "").test(rest)):
            return None
        # list(x), text+=1 and friends are code
        if block:
            rest = rest.replace(regex(":\\s*$", ""), "")
        rest = rest.trim()
        if regex("^([-+*\\/%]?=)(?!=)|^\\(|^\\[\\s*[\\w'\"]*\\s*\\]\\s*=", "").test(rest):
            return None
        return {"kind": m[1], "cls": m[2].slice(1).split(".") if m[2] else [], "rest": rest, "block": block}
    # ----- writing Wython -----
    def compile(src):
        res = {"ok": False, "errors": [], "title": "My NextScript site", "program": None, "css": ""}
        try:
            var nodes = read(src)
            var py = []
            var map = []
            var styleText = ""
            var keys = []
            var pages = []
            var saved = []
            var handlers = 0
            def _cbcybw_5(ind, text, line):
                def _cbcybw_6(t, k):
                    py.push(("" if k else new Array(ind + 1).join("    ")) + t)
                    map.push(line + k)
                String(text).split("\n").forEach(_cbcybw_6)
            var put = _cbcybw_5
            def _cbcybw_7(node, ind):
                put(ind, node.text, node.line)
                def _cbcybw_8(k):
                    plain(k, ind + 1)
                node.kids.forEach(_cbcybw_8)
            var plain = _cbcybw_7
            def _cbcybw_9(list, ind, loops):
                def _cbcybw_10(n):
                    t = n.text
                    ctl = regex("^(if|elif|for|while)\\s[\\s\\S]*:$|^else\\s*:$", "").exec(t)
                    if ctl:
                        put(ind, t, n.line)
                        var f = regex("^for\\s+([\\s\\S]+?)\\s+in\\s", "").exec(t)
                        var more = f[1].replace(regex("[()\\s]", "g"), "").split(",") if f else []
                        if n.kids.length:
                            ui(n.kids, ind + 1, loops.concat(more))
                        else:
                            put(ind + 1, "pass", n.line)
                        return
                    el = element(t)
                    if not el:
                        if ((not n.kids.length) and regex("^[A-Za-z_]\\w*(\\s+[\"'\\d]|\\s*$)", "").test(t)) and (not regex("^(pass|break|continue|return)\\b", "").test(t)):
                            fail(n.line, ("I do not know \"" + t.split(regex("\\s", ""))[0]) + "\" as something to show")
                        if n.kids.length:
                            fail(n.line, ("I do not know \"" + t.split(regex("[\\s(:.]", ""))[0]) + "\" as something to show")
                        put(ind, t, n.line)
                        return
                    pos = []
                    kw = []
                    bind = "None"
                    rest = el.rest
                    named = BOUND[el.kind] and regex("^([A-Za-z_]\\w*)(?:\\s*,\\s*|\\s+(?![=(\\[.])|$)([\\s\\S]*)$", "").exec(rest)
                    if named:
                        pos.push(named[1])
                        rest = named[2]
                    def _cbcybw_11(a):
                        k = regex("^([A-Za-z_]\\w*)\\s*=(?!=)\\s*([\\s\\S]+)$", "").exec(a)
                        if k:
                            kw.push((("\"" + k[1]) + "\": ") + k[2])
                        else:
                            pos.push(a)
                    splitArgs(rest, n.line).forEach(_cbcybw_11)
                    if BOUND[el.kind]:
                        var v = pos.shift()
                        if (not v) or (not regex("^[A-Za-z_]\\w*$", "").test(v)):
                            fail(n.line, ((el.kind + " needs the name of a value first, like: ") + el.kind) + " name")
                        bind = ("\"" + v) + "\""
                    cls = JSON.stringify(el.cls)
                    args = ("[" + pos.join(", ")) + "]"
                    opts = ("{" + kw.join(", ")) + "}"
                    if n.raw != undefined:
                        put(ind, ((("__el(\"keydown\", " + cls) + ", [") + JSON.stringify(n.raw)) + "], {\"fill\": True}, None, None)", n.line)
                        return
                    if CONTAINERS[el.kind]:
                        put(ind, ((((((("__open(\"" + el.kind) + "\", ") + cls) + ", ") + args) + ", ") + opts) + ")", n.line)
                        ui(n.kids, ind, loops)
                        put(ind, "__close()", n.line)
                        return
                    handler = "None"
                    if (el.kind == "button") and n.kids.length:
                        js(r"""var mk = '__mk' + (++handlers), params = loops.join(', ');""")
                        declare mk, params
                        put(ind, ((("def " + mk) + "(") + params) + "):", n.line)
                        put(ind + 1, "async def __h():", n.line)
                        def _cbcybw_12(k):
                            plain(k, ind + 2)
                        n.kids.forEach(_cbcybw_12)
                        put(ind + 1, "return __h", n.line)
                        handler = ((mk + "(") + params) + ")"
                    elif n.kids.length:
                        fail(n.line, el.kind + " cannot have things inside it")
                    put(ind, ((((((((((("__el(\"" + el.kind) + "\", ") + cls) + ", ") + args) + ", ") + opts) + ", ") + handler) + ", ") + bind) + ")", n.line)
                list.forEach(_cbcybw_10)
            var ui = _cbcybw_9
            var after = []
            var timers = 0
            def _cbcybw_13(n):
                t = n.text
                var m
                js(r"""if ((m = /^app\s+(["'])(.*)\1$/.exec(t))) { res.title = m[2]; return; }""")
                if t == "style:":
                    styleText += n.raw + "\n"
                    return
                js(r"""if ((m = /^keystyle\s+([A-Za-z][\w-]*)\s+(["'])([^"'\n]{1,12})\2(?:\s+(["'])([^"'\n]{1,12})\4)?\s*:$/.exec(t))) {
          var name = m[1].toLowerCase(); keys.push({ opener: m[3], closer: m[5] || m[3], cls: name });
          styleText += '.' + name + ':\n' + n.raw.split('\n').map(function (l) { return '    ' + l; }).join('\n') + '\n'; return;
        }""")
                declare name
                if regex("^keystyle\\b", "").test(t):
                    fail(n.line, "A custom Keydown style looks like: keystyle fire \"!!\":")
                js(r"""if ((m = /^page(?:\s+(["'])([\w-]+)\1)?\s*:$/.exec(t))) {
          var pn = m[2] || 'home', fnName = '__page_' + pages.length;
          put(0, 'def ' + fnName + '():', n.line);
          if (n.kids.length) ui(n.kids, 1, []); else put(1, 'pass', n.line);
          pages.push(pn); after.push(['__route(' + JSON.stringify(pn) + ', ' + fnName + ')', n.line]); return;
        }""")
                declare pn, fnName
                js(r"""if ((m = /^every\s+(\d+(?:\.\d+)?)\s*(ms|s)\s*:$/.exec(t)) || /^on\s+start\s*:$/.test(t)) {
          var tn = '__t' + (++timers);
          put(0, 'async def ' + tn + '():', n.line); n.kids.forEach(function (k) { plain(k, 1); }); if (!n.kids.length) put(1, 'pass', n.line);
          after.push([m ? '__every(' + (m[2] === 's' ? m[1] * 1000 : +m[1]) + ', ' + tn + ')' : '__start(' + tn + ')', n.line]); return;
        }""")
                declare tn
                js(r"""if ((m = /^(state|saved)\s+([A-Za-z_]\w*)\s*=\s*([\s\S]+)$/.exec(t))) {
          if (/^(new|delete|var|let|const|function|this|typeof|void|switch|case|default|catch|finally|throw|return|class|extends|super|export|import|in|of|instanceof|yield|await|static|enum|S|B)$/.test(m[2])) fail(n.line, '"' + m[2] + '" is a word the browser keeps for itself, so pick another name');
          put(0, m[1] === 'saved' ? m[2] + ' = __load("' + m[2] + '", ' + m[3] + ')' : m[2] + ' = ' + m[3], n.line);
          if (m[1] === 'saved') saved.push(m[2]); return;
        }""")
                plain(n, 0)
            nodes.forEach(_cbcybw_13)
            if not pages.length:
                fail(1, "Your site needs a \"page:\" block")
            def _cbcybw_14(a):
                put(0, a[0], a[1])
            after.forEach(_cbcybw_14)
            var sheet = root.NWSS.compile(styleText)
            def _cbcybw_15(p):
                res.errors.push("Style: " + p.replace(regex("^Line \\d+: ", ""), ""))
            sheet.problems.forEach(_cbcybw_15)
            var js_
            try:
                js_ = root.WY.compile(py.join("\n"), {}).js
            except Exception as e:
                e.line = map[(e.line or 1) - 1]
                raise e
            res.css = sheet.css
            res.program = {"js": js_, "pages": pages, "saved": saved, "keys": keys, "title": res.title}
            res.python = py.join("\n")
            res.ok = True
        except Exception as e:
            res.errors.push(((("Line " + e.line) + ": ") if e.line else "") + e.message)
        return res
    BASE = ["html,body{margin:0;background:#101418;color:#e8eef2;font:16px/1.55 system-ui,-apple-system,Segoe UI,Roboto,sans-serif}", ".nw-site{min-height:100vh}.nw-page{max-width:760px;margin:0 auto;padding:28px 20px 60px;display:flex;flex-direction:column;gap:12px}", ".nw-site .c-row{display:flex;gap:10px;flex-wrap:wrap;align-items:center}.nw-site .c-column,.nw-site .c-box,.nw-site .c-group{display:flex;flex-direction:column;gap:10px}", ".nw-site .c-grid{display:grid;gap:12px;grid-template-columns:repeat(auto-fit,minmax(200px,1fr))}.nw-site .c-card{background:#182028;border:1px solid #26323d;border-radius:14px;padding:16px;display:flex;flex-direction:column;gap:10px}", ".nw-site .c-title{font-size:2.2em;margin:0}.nw-site .c-heading{font-size:1.35em;margin:6px 0 0}.nw-site .c-text{margin:0}", ".nw-site .c-button{font:inherit;font-weight:600;background:#4f9cf9;color:#06121f;border:0;border-radius:10px;padding:8px 16px;cursor:pointer;align-self:flex-start}.nw-site .c-button:active{transform:scale(.97)}", ".nw-site .c-input,.nw-site .c-textarea,.nw-site .c-select{font:inherit;background:#0b0f13;color:inherit;border:1px solid #2d3a46;border-radius:10px;padding:8px 12px}.nw-site .c-checkbox{display:flex;gap:8px;align-items:center}", ".nw-site .c-badge{display:inline-block;background:#26323d;border-radius:99px;padding:2px 10px;font-size:.85em;align-self:flex-start}.nw-site .c-divider{border:0;border-top:1px solid #2d3a46;width:100%}.nw-site .c-spacer{height:20px}", ".nw-site .c-image{max-width:100%;border-radius:12px}.nw-site .c-link{color:#7cc4ff}.nw-site .c-quote{border-left:4px solid #4f9cf9;margin:0;padding:2px 14px}.nw-site .c-code{background:#0b0f13;border-radius:10px;padding:12px;overflow:auto}", ".nw-site .c-keydown blockquote{color:inherit!important}.nw-site .nw-head{display:flex;gap:14px;align-items:center}.ns-error{background:#3a1417;border:1px solid #a33;color:#ffd7d7;border-radius:10px;padding:10px 14px;white-space:pre-wrap}"].join("\n")
    def _cbcybw_16(s):
        return String(s).replace(regex("<\\/(script)", "gi"), "<\\/$1").replace(regex("<!--", "g"), "<\\!--")
    safeJs = _cbcybw_16
    def _cbcybw_17(s):
        def _cbcybw_18(c):
            return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c]
        return String(s).replace(regex("[&<>\"]", "g"), _cbcybw_18)
    html = _cbcybw_17
    # libs: { wyruntime, keydown, run } as source text
    def page(res, libs):
        def _cbcybw_19(s):
            return ("<script>\n" + safeJs(s)) + "\n</script>"
        return ((((((("<!doctype html>\n<html lang=\"en\"><head><meta charset=\"utf-8\"><meta name=\"viewport\" content=\"width=device-width,initial-scale=1\">\n<title>" + html(res.title)) + "</title>\n<!-- Made with NextScript -->\n<style>\n") + BASE) + "\n") + res.css.replace(regex("<\\/style", "gi"), "")) + "</style></head>\n<body><div class=\"nw-site\"><main class=\"nw-page\" id=\"ns\"></main></div>\n") + [libs.wyruntime, libs.keydown, libs.run, ("NSRUN(" + JSON.stringify(res.program)) + ");"].map(_cbcybw_19).join("\n")) + "\n</body></html>\n"
    root.NS = {"compile": compile, "page": page, "version": 1}
_cbcybw_1(window if ((typeof(window)) != "undefined") else globalThis)
