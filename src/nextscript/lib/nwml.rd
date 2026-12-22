# radix: js
# NWML: the page language of Nextweb. It looks like YAML but needs less: no dashes in front of components, the same key can repeat,
# "if" and "for" are real blocks, and a bare word on a line is a switch that turns something on. Example:
#
# title: Counter
# state:
# count: 0
# script: counter.wy
# body:
# heading: Count is {count}
# row:
# button: Add one
# on click: count += 1
# if count > 5:
# text: That is a lot!
#
# NWML.parse(text) gives the same page object the renderer has always drawn (title, state, body, ...).
# NWML.tree(text) is the shared line reader that NWSS (styles) uses as well. Uncopyright.
def _cbjnnj_1(root):
    js("'use strict'")
    def Err(msg, line):
        e = new Error(msg)
        e.line = line
        return e
    def _cbjnnj_2():
        return root.NextYAML
    Y = _cbjnnj_2
    # ----- one node per line, children by indentation -----
    def tree(text):
        raw = String("" if (text == None) else text).replace(regex("\\r\\n?", "g"), "\n").split("\n")
        lines = []
        def _cbjnnj_3(ln, i):
            if regex("\\t", "").test(ln.match(regex("^\\s*", ""))[0]):
                raise Err("Use spaces to indent, not tabs", i + 1)
            trimmed = ln.trim()
            if not trimmed:
                lines.push({"blank": True, "line": i + 1, "indent": 0, "raw": ""})
                return
            lines.push({"line": i + 1, "indent": ln.length - ln.replace(regex("^ +", ""), "").length, "text": trimmed, "raw": ln, "comment": trimmed.charAt(0) == "#"})
        raw.forEach(_cbjnnj_3)
        def _cbjnnj_4(l):
            return (not l.blank) and (not l.comment)
        real = lines.filter(_cbjnnj_4)
        # the raw lines under each node (code blocks and "|" text are read from these)
        def _cbjnnj_5(l, i):
            if l.blank or l.comment:
                return
            sub = []
            last = -1
            cfor var j = i + 1; j < lines.length; j += 1:
                var m = lines[j]
                if m.blank:
                    sub.push(m)
                    continue
                if m.indent <= l.indent:
                    break
                sub.push(m)
                last = sub.length
            l.rawLines = sub.slice(0, 0 if (last < 0) else last)
        lines.forEach(_cbjnnj_5)
        root0 = {"children": [], "indent": -1}
        stack = [root0]
        def _cbjnnj_6(l):
            n = {"line": l.line, "indent": l.indent, "text": l.text, "rawLines": l.rawLines, "children": []}
            parseKV(n)
            while (stack.length > 1) and (stack[stack.length - 1].indent >= n.indent):
                stack.pop()
            parent = stack[stack.length - 1]
            if (parent != root0) and parent.block:
                return
            # inside a "|" block: the parent reads its own raw lines
            parent.children.push(n)
            stack.push(n)
        real.forEach(_cbjnnj_6)
        return root0.children
    # "key: value" | "key:" | "- item" | "word" (a switch) | "if x:" | "for a in b:" | "else:"
    def stripComment(s):
        return s.replace(regex("\\s+#(\\s.*)?$", ""), "")
    def parseKV(n):
        t = n.text
        var m
        js(r"""if ((m = /^-\s+(.*)$/.exec(t)) || t === '-') { n.dash = true; n.valText = m ? stripComment(m[1]) : ''; n.val = n.valText; return; }""")
        js(r"""if ((m = /^(if|elif)\s+(.+?)\s*:$/.exec(t))) { n.directive = m[1]; n.cond = stripComment(m[2]); return; }""")
        js(r"""if ((m = /^for\s+(.+?)\s*:$/.exec(t))) { n.directive = 'for'; n.cond = m[1]; return; }""")
        if regex("^else\\s*:$", "").test(t):
            n.directive = "else"
            return
        m = regex("^([A-Za-z_][A-Za-z0-9_ ]*?)\\s*:(?:\\s+(.*))?$", "").exec(t)
        if m:
            n.key = m[1].trim()
            var v = None if (m[2] == None) else m[2]
            if (v is not null) and regex("^[|>][+-]?\\s*(#.*)?$", "").test(v):
                n.block = v.charAt(0)
                n.val = None
                n.valText = None
                return
            n.valText = None if (v is null) else stripComment(v)
            n.val = n.valText
            return
        if regex(":$", "").test(t):
            n.key = t.slice(0, -1).trim()
            n.valText = None
            n.val = None
            return
        n.key = t
        n.flag = True
    # the lines of a block, with the extra indent taken off
    def blockText(n, fold):
        ls = n.rawLines or []
        if not ls.length:
            return ""
        min = 1e9
        def _cbjnnj_7(l):
            if (not l.blank) and (l.indent < min):
                min = l.indent
        ls.forEach(_cbjnnj_7)
        def _cbjnnj_8(l):
            return "" if l.blank else l.raw.slice(min)
        out = ls.map(_cbjnnj_8)
        return out.join(" ").replace(regex("\\s+", "g"), " ").trim() if fold else out.join("\n")
    def _cbjnnj_9(k):
        return String(k).trim().toLowerCase().replace(regex("\\s+", "g"), "_")
    norm = _cbjnnj_9
    # ----- plain values -----
    def scalar(text, line):
        s = String(text).trim()
        if s == "":
            return ""
        Yaml = Y()
        if not Yaml:
            return s
        try:
            var o = Yaml.parse("v: " + s)
            return o.v if (o and (o.v != undefined)) else s
        except Exception as e:
            return s
    def data(n):
        # a node read as data: list, map or single value
        if n.block:
            return blockText(n, n.block == ">")
        kids = n.children
        def _cbjnnj_10(k):
            return k.dash
        if kids.length and kids.every(_cbjnnj_10):
            def _cbjnnj_11(k):
                return dashData(k)
            return kids.map(_cbjnnj_11)
        if kids.length:
            var o = {}
            def _cbjnnj_12(k):
                if k.dash:
                    raise Err("A list item here does not fit: put \"- \" items together under one name", k.line)
                o[norm(k.key or k.text)] = True if k.flag else data(k)
            kids.forEach(_cbjnnj_12)
            return o
        return None if (n.valText == None) else scalar(n.valText)
    def dashData(k):
        m = regex("^([A-Za-z_][A-Za-z0-9_ ]*?)\\s*:(?:\\s+(.*))?$", "").exec(k.valText or "")
        if m and (not regex("^[\\[{\"']", "").test(k.valText)):
            var o = {}
            o[norm(m[1])] = (data({"children": k.children, "rawLines": []}) if k.children.length else None) if (m[2] == None) else scalar(stripComment(m[2]))
            def _cbjnnj_13(c):
                o[norm(c.key or c.text)] = True if c.flag else data(c)
            k.children.forEach(_cbjnnj_13)
            return o
        return scalar(k.valText or "")
    # ----- components -----
    COMP = {"heading": "text", "text": "text", "button": "text", "link": "text", "image": "src", "icon": "name", "input": "label", "textarea": "label", "checkbox": "label", "select": "label", "slider": "label", "row": None, "column": None, "card": "title", "grid": None, "box": None, "group": None, "list": None, "table": None, "divider": None, "spacer": "size", "badge": "text", "chip": "text", "keydown": "text", "code": "text", "quote": "text", "progress": "value"}
    CONTAINER = {"row": 1, "column": 1, "card": 1, "grid": 1, "box": 1, "group": 1}
    TEXTY = {"id": 1, "class": 1, "text": 1, "label": 1, "title": 1, "placeholder": 1, "alt": 1, "to": 1, "src": 1}
    def _cbjnnj_14(k):
        return regex("^on_", "").test(k) or (k == "script_code")
    CODE = _cbjnnj_14
    RAWEXPR = {"if": 1, "for": 1, "bind": 1, "value": 1, "items": 1, "rows": 1, "options": 1}
    def kidText(n):
        return blockText(n, n.block == ">") if n.block else n.valText
    def propValue(n, key):
        if n.flag:
            return True
        if CODE(key):
            return blockText(n, False) if (n.block or ((n.valText == None) and n.children.length)) else (n.valText or "")
        if key == "style":
            var st = {}
            def _cbjnnj_15(k):
                st[norm(k.key or k.text)] = True if k.flag else scalar(k.valText)
            n.children.forEach(_cbjnnj_15)
            return st
        if n.block:
            return blockText(n, n.block == ">")
        if n.children.length:
            return data(n)
        if n.valText == None:
            return None
        if TEXTY[key] or RAWEXPR[key]:
            return n.valText
        return scalar(n.valText)
    def rowOf(k):
        t = k.valText or ""
        if regex("^\\[", "").test(t):
            var v = scalar(t)
            if Array.isArray(v):
                return v
        def _cbjnnj_16(x):
            return scalar(x)
        return t.split(",").map(_cbjnnj_16)
    def compOne(n):
        type = n.key
        props = {}
        if (((n.val != None) and (not n.flag)) and (n.valText != "")) and (COMP[type] is not null):
            props[COMP[type]] = scalar(n.valText) if (type == "spacer") else n.valText
        elif ((((((n.val != None) and (n.valText != "")) and (COMP[type] is null)) and (type != "divider")) and (type != "table")) and (type != "list")) and (not CONTAINER[type]):
            props.text = n.valText
        if n.block and COMP[type]:
            props[COMP[type] or "text"] = blockText(n, n.block == ">")
        kids = []
        dashes = []
        def _cbjnnj_17(c):
            if c.dash:
                dashes.push(c)
                return
            if CONTAINER[type] and (c.directive or ((c.key and (COMP[c.key] != undefined)) and (not c.flag))):
                kids.push(c)
                return
            if c.directive:
                raise Err(("\"" + c.text) + "\" can only be used inside body or inside a row, column, card, grid, box or group", c.line)
            if ((c.flag and (not CODE(norm(c.key)))) and (COMP[c.key] != undefined)) and CONTAINER[type]:
                kids.push(c)
                return
            key = norm(c.key)
            if CODE(key) or (key == "on_load"):
                props[key] = propValue(c, key)
                return
            props[key] = propValue(c, key)
        n.children.forEach(_cbjnnj_17)
        if dashes.length:
            var prop = "items" if (type == "list") else ("options" if (type == "select") else ("rows" if (type == "table") else None))
            if not prop:
                raise Err("\"- \" items belong to a list, a table or a select", dashes[0].line)
            def _cbjnnj_18(d):
                return dashData(d) if (d.children.length or regex("^[A-Za-z_][\\w ]*:\\s", "").test(d.valText)) else scalar(d.valText)
            props[prop] = dashes.map(rowOf) if (type == "table") else dashes.map(_cbjnnj_18)
        if CONTAINER[type]:
            props.children = comps(kids, True)
        o = {}
        o[type] = props
        return o
    def andc(a, b):
        return (((("(" + a) + ") and (") + b) + ")") if a else b
    def comps(nodes, inContainer):
        out = []
        lastIf = None
        cfor var i = 0; i < nodes.length; i += 1:
            var n = nodes[i]
            if n.dash:
                raise Err("A line starting with \"-\" is a list item, but this is a place for components", n.line)
            if ((n.directive == "if") or (n.directive == "elif")) or (n.directive == "else"):
                var cond
                var nots = ""
                if n.directive == "if":
                    cond = n.cond
                    lastIf = [n.cond]
                else:
                    if not lastIf:
                        raise Err(("\"" + n.directive) + "\" needs an \"if\" block right before it", n.line)
                    def _cbjnnj_19(c):
                        return ("not (" + c) + ")"
                    nots = lastIf.map(_cbjnnj_19).join(" and ")
                    if n.directive == "elif":
                        cond = (("(" + n.cond) + ") and ") + nots
                        lastIf.push(n.cond)
                    else:
                        cond = nots
                        lastIf = None
                def _cbjnnj_20(k):
                    t = Object.keys(k)[0]
                    k[t]["if"] = andc(k[t]["if"], cond)
                    out.push(k)
                comps(n.children, True).forEach(_cbjnnj_20)
                continue
            lastIf = None
            if n.directive == "for":
                var kids = comps(n.children, True)
                if (kids.length == 1) and (not kids[0][Object.keys(kids[0])[0]]["for"]):
                    kids[0][Object.keys(kids[0])[0]]["for"] = n.cond
                    out.push(kids[0])
                else:
                    out.push({"group": {"for": n.cond, "children": kids}})
                continue
            if COMP[n.key] == undefined:
                raise Err((("I do not know the component \"" + n.key) + "\". Try one of: ") + Object.keys(COMP).join(", "), n.line)
            out.push(compOne(n))
        return out
    # ----- keydown: custom styles. Each "style:" is an opener, optional closer and a class; "for" and "if" blocks can make them from lists -----
    def kdStyle(n):
        o = {"opener": "" if (n.valText == None) else n.valText}
        def _cbjnnj_21(c):
            k = norm(c.key or c.text)
            if ((k == "closer") or (k == "class")) or (k == "opener"):
                o[k] = "" if (c.valText == None) else c.valText
            elif k == "cls":
                o["class"] = "" if (c.valText == None) else c.valText
            else:
                raise Err(("A style has an opener, a closer and a class, not \"" + c.key) + "\"", c.line)
        n.children.forEach(_cbjnnj_21)
        if o.opener == "":
            raise Err("A style needs an opener, like: style: ==", n.line)
        if not o["class"]:
            raise Err("A style needs a class, like:   class: highlight", n.line)
        return {"style": o}
    def kdItems(nodes):
        out = []
        lastIf = None
        def _cbjnnj_22(n):
            if n.dash:
                raise Err("Write styles as \"style: opener\" with the closer and class under it", n.line)
            if ((n.directive == "if") or (n.directive == "elif")) or (n.directive == "else"):
                var cond
                var nots = ""
                if n.directive == "if":
                    cond = n.cond
                    lastIf = [n.cond]
                else:
                    if not lastIf:
                        raise Err(("\"" + n.directive) + "\" needs an \"if\" block right before it", n.line)
                    def _cbjnnj_23(c):
                        return ("not (" + c) + ")"
                    nots = lastIf.map(_cbjnnj_23).join(" and ")
                    if n.directive == "elif":
                        cond = (("(" + n.cond) + ") and ") + nots
                        lastIf.push(n.cond)
                    else:
                        cond = nots
                        lastIf = None
                out.push({"if": cond, "children": kdItems(n.children)})
                return
            lastIf = None
            if n.directive == "for":
                out.push({"for": n.cond, "children": kdItems(n.children)})
                return
            if norm(n.key) != "style":
                raise Err("Inside \"keydown:\" write \"style: opener\" lines (and for or if blocks around them)", n.line)
            out.push(kdStyle(n))
        nodes.forEach(_cbjnnj_22)
        return out
    # ----- a whole file -----
    def parse(text):
        nodes = tree(text)
        page = {}
        def _cbjnnj_24(n):
            if n.dash:
                raise Err("A page starts with names like \"title:\" and \"body:\", not \"-\"", n.line)
            if n.directive:
                raise Err(("\"" + n.text) + "\" must be inside body:", n.line)
            key = norm(n.key)
            switch key:
                case "body":
                    page.body = comps(n.children, True)
                    break
                case "state":
                    page.state = data(n) or {}
                    if ((typeof(page.state)) != "object") or Array.isArray(page.state):
                        raise Err("\"state:\" must be followed by indented lines like \"count: 0\"", n.line)
                    break
                case "script", "style":
                    js(r"""{
          var inline = n.block || (n.valText == null && n.children.length), arr = page[key + '_list'] = page[key + '_list'] || [];
          if (inline) arr.push({ inline: blockText(n, false), line: n.line });
          else String(n.valText || '').split(',').forEach(function (f) { f = f.trim(); if (f) arr.push({ file: f, line: n.line }); });
          break;
        }""")
                    declare inline, arr
                case "keydown":
                    page.keydown = kdItems(n.children)
                    break
                case "on_load":
                    page.on_load = blockText(n, False) if (n.block or ((n.valText == None) and n.children.length)) else n.valText
                    break
                case "nav":
                    def _cbjnnj_25(k):
                        if k.dash:
                            var d = dashData(k)
                            return {"text": d.text, "to": d.to} if (d and ((typeof(d)) == "object")) else {"text": String(d), "to": String(d).toLowerCase()}
                        return {"text": k.key, "to": String(k.key).toLowerCase() if (k.valText == None) else k.valText}
                    page.nav = n.children.map(_cbjnnj_25)
                    break
                case "chrome":
                    page.chrome = True if n.flag else (((scalar(n.valText) != False) and (scalar(n.valText) != "off")) and (scalar(n.valText) != "no"))
                    break
                case "title", "icon", "accent", "footer", "description":
                    page[key] = "" if (n.valText == None) else n.valText
                    break
                default:
                    raise Err(("I do not know \"" + n.key) + "\" at the top of a page. Pages can have: title, icon, state, script, style, keydown, on load, body", n.line)
        nodes.forEach(_cbjnnj_24)
        return page
    root.NWML = {"parse": parse, "tree": tree, "comps": COMP, "blockText": blockText, "norm": norm, "scalar": scalar}
_cbjnnj_1(window if ((typeof(window)) != "undefined") else globalThis)
