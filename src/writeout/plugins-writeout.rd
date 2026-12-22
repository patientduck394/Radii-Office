# radix: js
# Writeout plugins: the Writeout side of Radii Plugins (../radii-plugins.js). Plugins get api.writeout to read and change the document,
# plus the shared api.command / api.on / api.storage. Uncopyright.
def _cb4fs6_1():
    js("'use strict'")
    R = window.RadiiPlugins
    if not R:
        return
    def _cb4fs6_2():
        return document.getElementById("wysiwyg-canvas")
    ed = _cb4fs6_2
    toastT = 0
    def toast(m):
        t = document.getElementById("os-toast")
        if not t:
            return
        t.textContent = m
        t.classList.add("show")
        clearTimeout(toastT)
        def _cb4fs6_3():
            t.classList.remove("show")
        toastT = setTimeout(_cb4fs6_3, 2600)
    def text():
        try:
            if window.KdModes and KdModes.sourceText:
                return KdModes.sourceText()
        except Exception as e:
            # fall back
            pass
        try:
            return window.kdDoc.sourceOf(ed())
        except Exception as e:
            return ed().innerText
    EX = [{"name": "Word counter", "about": "A command that tells you the words and characters of your document or your selection.", "code": "// ==Plugin==\n// @name Word counter\n// @description Words and characters of the document or the selection\n// @version 1.0\n// @license = Unlicense\n// ==/Plugin==\napi.command({ label: \"Count words\", run: function () {\n  var t = api.writeout.selection() || api.writeout.text();\n  var words = (t.trim().match(/\\S+/g) || []).length;\n  api.toast(words + \" words, \" + t.length + \" characters\" + (api.writeout.selection() ? \" (selection)\" : \"\"));\n} });"}, {"name": "Insert date", "about": "Types today's date where the cursor is.", "code": "// ==Plugin==\n// @name Insert date\n// @description Types today's date at the cursor\n// @version 1.0\n// @license = Unlicense\n// ==/Plugin==\napi.command({ label: \"Insert today's date\", run: function () {\n  api.writeout.insert(new Date().toLocaleDateString(undefined, { weekday: \"long\", year: \"numeric\", month: \"long\", day: \"numeric\" }));\n} });"}, {"name": "Shout", "about": "Turns the selected text into CAPITALS.", "code": "// ==Plugin==\n// @name Shout\n// @description Makes the selected text UPPERCASE\n// @version 1.0\n// @license = Unlicense\n// ==/Plugin==\napi.command({ label: \"SHOUT the selection\", run: function () {\n  var s = api.writeout.selection();\n  if (!s) return api.toast(\"Select some text first!\");\n  api.writeout.insert(s.toUpperCase());\n} });"}]
    # presets: ready-made plugins written in PluginScript
    js(r"""var PRESETS = [
    { name: 'More Keydown', tag: 'more Keydown', about: 'Style the selected text with Keydown highlights, underlines, boxes, bubble chips, Aero chips and double rules or markers in any color, and add dividers.', code: String.raw`# ==Plugin==
# @name More Keydown
# @description Keydown styles for the selected text
# @version 1.0
# @license = Unlicense
# ==/Plugin==

helping Writeout

COLORS = ["R", "O", "Y", "L", "B", "C", "PR", "PK"]

def pick_color():
    answer = ask("Color: R red, O orange, Y yellow, L lime, B blue, C cyan, PR purple, PK pink", "R")
    if answer is None:
        return None
    code = answer.strip().upper()
    if code not in COLORS:
        toast("Use one of: " + ", ".join(COLORS))
        return None
    return code

def style(opening, closing):
    chosen = selection()
    if chosen == "":
        toast("Select some text first!")
        return
    color = pick_color()
    if color is None:
        return
    insert_keydown(opening.replace("{c}", color) + chosen + closing.replace("{c}", color))

@command("Highlight")
def highlight():
    style("#{c}#", "##")

@command("Underline in a color")
def underline():
    style("#{c}#", "#_")

@command("Strike through in a color")
def strike():
    style("#{c}#", "#~")

@command("Box")
def box():
    style("#{c}#", "#=")

@command("Bubble chip")
def bubble():
    style("#{c}#", "#")

@command("Aero chip")
def aero():
    style("++{c}+", "++")

@command("Double rule chip")
def double_rule():
    style("++{c}5", "++")

@command("Double marker chip")
def double_marker():
    style("++{c}##", "++")

@command("Insert a divider with a title")
def divider():
    title = ask("Title for the divider", "Section")
    if title is not None:
        insert_keydown("::divider{poolside|" + title + "|cyan}")
` },
    { name: 'Style maker', tag: 'custom Keydown', about: 'Make your own Keydown styles from plain CSS, like {hot}text{/hot}. They work everywhere in the app and are remembered.', code: `# ==Plugin==
# @name Style maker
# @description Your own Keydown styles from CSS
# @version 1.0
# @license = Unlicense
# ==/Plugin==

helping Writeout

# every style you made comes back when the app starts
saved = storage_get("styles", {})
for name in saved:
    keydown_style(name, saved[name])

@command("New style from CSS")
def new_style():
    name = ask("Name for the style (letters and numbers), used as {name}text{/name}", "hot")
    if name is None or name.strip() == "":
        return
    name = name.strip()
    css = ask("CSS for it. You can add &::before{...} and &::after{...} effects.", "background:#ff4400; color:#fff; padding:0 .3em; border-radius:.3em; &::before{content:'* '}")
    if css is None:
        return
    keydown_style(name, css)
    saved[name] = css
    storage_set("styles", saved)
    toast("Made {" + name + "}text{/" + name + "}!")

@command("Wrap selection in CSS")
def wrap_css():
    chosen = selection()
    if chosen == "":
        toast("Select some text first!")
        return
    css = ask("CSS for the selected text", "background:#ffe066; border-radius:.3em; padding:0 .2em")
    if css is not None:
        insert_keydown(keydown_css(chosen, css))

@command("List my styles")
def list_styles():
    names = [("{" + n + "}") for n in saved]
    dialog("My styles", ", ".join(names) if len(names) > 0 else "None yet. Use New style from CSS!")

@command("Forget a style")
def forget():
    name = ask("Which style should be forgotten?", "")
    if name is not None and name in saved:
        keydown_unstyle("{" + name + "}")
        saved.pop(name)
        storage_set("styles", saved)
        toast("Forgotten!")
` },
    { name: 'Writing tools', tag: 'more tools', about: 'Word count and reading time, change case, sort and number lines, find and replace, insert the date.', code: String.raw`# ==Plugin==
# @name Writing tools
# @description Counting, case, lines, find and replace
# @version 1.0
# @license = Unlicense
# ==/Plugin==

helping Writeout

def change(fn):
    chosen = selection()
    if chosen != "":
        insert(fn(chosen))
    else:
        set_text(fn(text()))

def sentence_case(s):
    parts = s.split(". ")
    return ". ".join([p[:1].upper() + p[1:].lower() for p in parts])

@command("Count words and reading time")
def count():
    t = selection()
    if t == "":
        t = text()
    words = word_count(t)
    minutes = max(1, round(words / 220))
    toast(str(words) + " words, " + str(len(t)) + " characters, about " + str(minutes) + " min to read")

@command("UPPERCASE")
def upper_case():
    change(lambda s: s.upper())

@command("lowercase")
def lower_case():
    change(lambda s: s.lower())

@command("Title Case")
def title_case():
    change(lambda s: s.title())

@command("Sentence case")
def to_sentence():
    change(sentence_case)

@command("Sort lines A to Z")
def sort_lines():
    change(lambda s: "\n".join(sorted(s.split("\n"))))

@command("Reverse the order of lines")
def reverse_lines():
    change(lambda s: "\n".join(reversed(s.split("\n"))))

@command("Remove empty lines")
def no_blank():
    change(lambda s: "\n".join([l for l in s.split("\n") if l.strip() != ""]))

@command("Number the lines")
def number_lines():
    change(lambda s: "\n".join([str(i + 1) + ". " + l for i, l in enumerate(s.split("\n"))]))

@command("Squeeze double spaces")
def squeeze():
    def fix(s):
        while "  " in s:
            s = s.replace("  ", " ")
        return s
    change(fix)

@command("Find and replace...")
def find_replace():
    old = ask("Find this text")
    if old is None or old == "":
        return
    new = ask("Replace it with", "")
    if new is None:
        return
    t = text()
    toast("Replaced " + str(t.count(old)) + " place(s)")
    set_text(t.replace(old, new))

@command("Insert today's date")
def put_date():
    insert(today())
` },
    { name: 'Tag pairs', tag: 'cursor', about: 'Types an opening and a closing tag and leaves your cursor between them, or wraps your selection. Shows how a plugin puts things in the document and moves the cursor.', code: String.raw`# ==Plugin==
# @name Tag pairs
# @description Type a tag pair and land the cursor inside it
# @version 1.0
# @license = Unlicense
# ==/Plugin==

helping Writeout

@command("Tag pair around my words")
def tag_pair():
    name = ask("Tag name", "hot")
    if name is None or name.strip() == "":
        return
    name = name.strip()
    # with words selected they are wrapped; with nothing selected the cursor lands between the two tags
    inject_around("{" + name + "}", "{/" + name + "}")

@command("Three notes and cursor in the middle one")
def three_notes():
    inject("{note}{/note}\n{note}{/note}\n{note}{/note}", back=len("{/note}\n{note}{/note}"))

@command("Cursor to the end of the document")
def to_end():
    cursor_to("end")
` },
    { name: 'Word stats pane', tag: 'pane', about: 'Adds a pane to the side bar that counts your words as you type, with a button that jumps to the end. Shows how a plugin changes the app itself.', code: String.raw`# ==Plugin==
# @name Word stats pane
# @description A live word count in the side bar
# @version 1.0
# @license = Unlicense
# ==/Plugin==

helping Writeout

pane = add_pane("Word stats", "Counting...")

def refresh(data):
    t = text()
    pane_set(pane, str(word_count()) + " words, " + str(len(t)) + " characters")

def jump():
    cursor_to("end")

pane_button(pane, "Jump to the end", jump)
refresh(None)
on("change", refresh)
` }
  ];""")
    declare PRESETS
    def _cb4fs6_4():
        return PRESETS
    def _cb4fs6_5(api, p):
        def _cb4fs6_6():
            return text()
        text0 = _cb4fs6_6
        undo = []
        def _cb4fs6_7():
            def _cb4fs6_8(f):
                try:
                    f()
                except Exception as e:
                    # the page changed
                    pass
            undo.reverse().forEach(_cb4fs6_8)
            undo = []
        p._off.push(_cb4fs6_7)
        def _cb4fs6_9(o):
            return ((o and ((typeof(o)) == "object")) and (not Array.isArray(o))) and (Object.getPrototypeOf(o) == Object.prototype)
        plain = _cb4fs6_9
        def _cb4fs6_10(args):
            a = Array.prototype.slice.call(args)
            kw = a.pop() if (a.length and plain(a[a.length - 1])) else {}
            return {"a": a, "kw": kw}
        split = _cb4fs6_10
        # trailing name=value options
        def _cb4fs6_11(m):
            raise new Error(m)
        bad = _cb4fs6_11
        # ----- the document: put things in and move the cursor -----
        def _cb4fs6_12():
            return window.getSelection()
        sel = _cb4fs6_12
        def _cb4fs6_13():
            s = sel()
            e = ed()
            return not (not (((s and s.rangeCount) and e) and e.contains(s.anchorNode)))
        inDoc = _cb4fs6_13
        def _cb4fs6_14(where):
            # "start" or "end" of the document
            e = ed()
            if not e:
                return
            e.focus()
            r = document.createRange()
            r.selectNodeContents(e)
            r.collapse(where == "start")
            s = sel()
            s.removeAllRanges()
            s.addRange(r)
        caret = _cb4fs6_14
        def _cb4fs6_15(n):
            s = sel()
            n = Math.max(0, Math.min(5000, Math.round(n or 0)))
            cfor var i = 0; i < n; i += 1:
                s.modify("move", "backward", "character")
        back = _cb4fs6_15
        def _cb4fs6_16(n):
            s = sel()
            n = Math.max(0, Math.min(5000, Math.round(n or 0)))
            cfor var i = 0; i < n; i += 1:
                s.modify("move", "forward", "character")
        forward = _cb4fs6_16
        def _cb4fs6_17(at):
            e = ed()
            if not e:
                return
            e.focus()
            if (at == "start") or (at == "end"):
                caret(at)
            elif not inDoc():
                caret("end")
        place = _cb4fs6_17
        def _cb4fs6_18(t, keydown, at, backN):
            e = ed()
            if not e:
                return None
            place(at)
            if keydown and window.kdDoc:
                var h = kdDoc.textToHtml(String(t))
                var m = regex("^<div>([\\s\\S]*)<\\/div>$", "").exec(h)
                if m and (m[1].indexOf("<div") < 0):
                    h = m[1]
                document.execCommand("insertHTML", False, h)
            else:
                document.execCommand("insertText", False, String(t))
            if backN:
                back(backN)
            return None
        put = _cb4fs6_18
        def _cb4fs6_19(find, after):
            # the first place the words appear in the page, as {node, at}
            e = ed()
            w = document.createTreeWalker(e, NodeFilter.SHOW_TEXT)
            var n
            f = String(find)
            js(r"""while ((n = w.nextNode())) { var k = n.nodeValue.indexOf(f); if (k >= 0) return { node: n, at: after ? k + f.length : k, len: f.length }; }""")
            declare k
            return None
        findNode = _cb4fs6_19
        def _cb4fs6_20():
            return String(sel() or "")
        def _cb4fs6_21():
            return ed().innerHTML
        def _cb4fs6_22():
            return text().split("\n")
        def _cb4fs6_23(t):
            e = ed()
            if (not e) or (not window.kdDoc):
                return None
            e.innerHTML = kdDoc.textToHtml(String(t))
            e.dispatchEvent(new Event("input", {"bubbles": True}))
            return None
        def _cb4fs6_24():
            # insert("{box}{/box}", back=6) types the words at the cursor and leaves the cursor 6 characters before the end, so between the two tags
            x = split(arguments)
            return put(x.a[0], False, x.kw.at, x.kw.back)
        def _cb4fs6_25():
            x = split(arguments)
            return put(x.a[0], True, x.kw.at, x.kw.back)
        def _cb4fs6_26():
            # inject("words", at="start" | "end" | "cursor", back=0, keydown=False)
            x = split(arguments)
            return put(x.a[0], not (not x.kw.keydown), x.kw.at or "cursor", x.kw.back)
        def _cb4fs6_27():
            # inject_around("{box}", "{/box}") wraps the selection, or (with nothing selected) types both and leaves the cursor between them
            x = split(arguments)
            o = String("" if (x.a[0] == None) else x.a[0])
            c = String("" if (x.a[1] == None) else x.a[1])
            chosen = String(sel() or "")
            kd = not (not x.kw.keydown)
            put((o + chosen) + c, kd, "cursor", 0 if chosen else c.length)
            return None
        def _cb4fs6_28(t):
            return put(t, False, "cursor", 0)
        def _cb4fs6_29(where):
            # "start", "end", or words in the page: cursor_to("after:Dear")  cursor_to("before:Dear")
            w = String(where)
            m = regex("^(after|before):([\\s\\S]+)$", "").exec(w)
            if m:
                var f = findNode(m[2], m[1] == "after")
                if not f:
                    return False
                var r = document.createRange()
                r.setStart(f.node, f.at)
                r.collapse(True)
                ed().focus()
                var s = sel()
                s.removeAllRanges()
                s.addRange(r)
                return True
            if (w != "start") and (w != "end"):
                bad("cursor_to wants \"start\", \"end\", \"after:words\" or \"before:words\"")
            caret(w)
            return True
        def _cb4fs6_30(n):
            e = ed()
            if not e:
                return None
            e.focus()
            if not inDoc():
                caret("end")
            back(-n) if (n < 0) else forward(n)
            return None
        def _cb4fs6_31(find):
            f = findNode(find, False)
            if not f:
                return False
            r = document.createRange()
            r.setStart(f.node, f.at)
            r.setEnd(f.node, f.at + f.len)
            ed().focus()
            s = sel()
            s.removeAllRanges()
            s.addRange(r)
            return True
        def _cb4fs6_32():
            e = ed()
            if not e:
                return None
            e.focus()
            document.execCommand("selectAll")
            return None
        def _cb4fs6_33(s):
            t = text() if (s == None) else String(s)
            return (t.trim().match(regex("\\S+", "g")) or []).length
        doc = {"text": text0, "selection": _cb4fs6_20, "html": _cb4fs6_21, "lines": _cb4fs6_22, "set_text": _cb4fs6_23, "insert": _cb4fs6_24, "insert_keydown": _cb4fs6_25, "inject": _cb4fs6_26, "inject_around": _cb4fs6_27, "replace_selection": _cb4fs6_28, "cursor_to": _cb4fs6_29, "cursor_move": _cb4fs6_30, "select_text": _cb4fs6_31, "select_all": _cb4fs6_32, "word_count": _cb4fs6_33}
        # ----- the app itself: panes in the side bar, and changes to any part of the screen (all of it is undone when the plugin is turned off) -----
        def _cb4fs6_34(selector):
            var l
            try:
                l = document.querySelectorAll(String(selector))
            except Exception as e:
                bad(("\"" + selector) + "\" is not a good selector")
            return Array.prototype.slice.call(l, 0, 200)
        cssAll = _cb4fs6_34
        def _cb4fs6_35(html):
            # plain, safe markup only: no scripts, frames, forms, event handlers or javascript: links
            t = document.createElement("template")
            t.innerHTML = String(html)
            def _cb4fs6_36(n):
                n.remove()
            t.content.querySelectorAll("script,iframe,object,embed,link,meta,style,base,form,input,textarea,select,button,svg,math").forEach(_cb4fs6_36)
            def _cb4fs6_37(n):
                def _cb4fs6_38(at):
                    k = at.name.toLowerCase()
                    v = at.value
                    if (k.indexOf("on") == 0) or (regex("^\\s*(javascript|data|vbscript):", "i").test(v) and ((((k == "href") or (k == "src")) or (k == "xlink:href")) or (k == "action"))):
                        n.removeAttribute(at.name)
                Array.prototype.slice.call(n.attributes).forEach(_cb4fs6_38)
            t.content.querySelectorAll("*").forEach(_cb4fs6_37)
            return t.content
        clean = _cb4fs6_35
        panes = {}
        paneN = 0
        def _cb4fs6_39(id):
            q = panes[id]
            if not q:
                bad(("There is no pane called \"" + id) + "\"")
            return q
        paneOf = _cb4fs6_39
        def _cb4fs6_40(name):
            return String(name or "").replace(regex("[^a-z0-9_-]", "gi"), "")
        plug = _cb4fs6_40
        def _cb4fs6_41(label, fn, cls):
            b = document.createElement("button")
            b.type = "button"
            b.className = cls or "pad-toggle-btn"
            b.textContent = String(label)
            def _cb4fs6_42(ev):
                ev.stopPropagation()
                try:
                    fn and fn()
                except Exception as e:
                    toast((("The plugin " + p.name) + " hit a problem: ") + ((e and e.message) or e))
            b.addEventListener("click", _cb4fs6_42)
            return b
        mkBtn = _cb4fs6_41
        def _cb4fs6_43():
            # add_pane("Word stats", "Nothing yet") puts a new section in the side bar (under Pages and Outline) and gives back its id.  add_pane("Notes", "", at="top") puts it first.
            x = split(arguments)
            box = document.querySelector(".side-scroll-box")
            if not box:
                bad("The side bar is not on screen in this layout")
            js(r"""var id = 'pane' + (++paneN) + '-' + plug(p.id), sec = document.createElement('div');""")
            declare id, sec
            sec.className = "side-section plugin-pane"
            sec.dataset.plugin = p.id
            sec.dataset.pane = id
            head = document.createElement("div")
            head.className = "outline-head-row"
            h = document.createElement("h3")
            h.className = "outline-heading"
            h.textContent = String("Plugin" if (x.a[0] == None) else x.a[0])
            head.appendChild(h)
            body = document.createElement("div")
            body.className = "plugin-pane-body"
            body.style.cssText = "white-space:pre-wrap;padding:4px 2px;font-size:13px;line-height:1.45"
            body.textContent = "" if (x.a[1] == None) else String(x.a[1])
            sec.appendChild(head)
            sec.appendChild(body)
            if x.kw.at == "top":
                box.insertBefore(sec, box.firstChild)
            else:
                box.appendChild(sec)
            panes[id] = {"sec": sec, "body": body, "head": h}
            def _cb4fs6_44():
                sec.remove()
                del panes[id]
            undo.push(_cb4fs6_44)
            return id
        def _cb4fs6_45(id, t):
            q = paneOf(id)
            js(r"""q.body.firstChild && q.body.firstChild.nodeType === 3 ? q.body.firstChild.nodeValue = String(t == null ? '' : t) : q.body.insertBefore(document.createTextNode(String(t == null ? '' : t)), q.body.firstChild);""")
            return None
        def _cb4fs6_46(id, t):
            paneOf(id).head.textContent = String(t)
            return None
        def _cb4fs6_47(id, label, fn):
            q = paneOf(id)
            b = mkBtn(label, fn)
            b.classList.add("plugin-pane-extra")
            b.style.margin = "6px 6px 0 0"
            q.body.appendChild(b)
            return None
        def _cb4fs6_48(id, label, fn):
            # one clickable line
            q = paneOf(id)
            d = document.createElement("div")
            d.className = "plugin-pane-extra"
            d.textContent = String(label)
            d.style.cssText = "padding:4px 6px;border-radius:6px;" + ("cursor:pointer" if ((typeof(fn)) == "function") else "")
            if (typeof(fn)) == "function":
                def _cb4fs6_49():
                    d.style.background = "rgba(128,128,128,.18)"
                d.addEventListener("mouseenter", _cb4fs6_49)
                def _cb4fs6_50():
                    d.style.background = ""
                d.addEventListener("mouseleave", _cb4fs6_50)
                def _cb4fs6_51():
                    try:
                        fn()
                    except Exception as e:
                        toast((("The plugin " + p.name) + " hit a problem: ") + ((e and e.message) or e))
                d.addEventListener("click", _cb4fs6_51)
            q.body.appendChild(d)
            return None
        def _cb4fs6_52(id):
            q = paneOf(id)
            q.body.textContent = ""
            return None
        def _cb4fs6_53(id):
            q = paneOf(id)
            q.sec.remove()
            del panes[id]
            return None
        def _cb4fs6_54(selector):
            # look around: ui_list("button") tells you the first 50 matching things on screen (what they are, their id and their words)
            def _cb4fs6_55(n):
                d = Object.create(None)
                d.tag = n.tagName.toLowerCase()
                d.id = n.id or ""
                d.cls = String(n.className.baseVal if (n.className and (n.className.baseVal != undefined)) else (n.className or ""))
                d.text = (n.textContent or "").trim().slice(0, 60)
                return d
            return cssAll(selector).slice(0, 50).map(_cb4fs6_55)
        def _cb4fs6_56(selector):
            return cssAll(selector).length
        def _cb4fs6_57(selector, t):
            def _cb4fs6_58(n):
                old = n.innerHTML
                n.textContent = String(t)
                def _cb4fs6_59():
                    n.innerHTML = old
                undo.push(_cb4fs6_59)
            cssAll(selector).forEach(_cb4fs6_58)
            return None
        def _cb4fs6_60(selector):
            def _cb4fs6_61(n):
                old = n.style.display
                n.style.display = "none"
                def _cb4fs6_62():
                    n.style.display = old
                undo.push(_cb4fs6_62)
            cssAll(selector).forEach(_cb4fs6_61)
            return None
        def _cb4fs6_63(selector):
            def _cb4fs6_64(n):
                old = n.style.display
                n.style.display = ""
                def _cb4fs6_65():
                    n.style.display = old
                undo.push(_cb4fs6_65)
            cssAll(selector).forEach(_cb4fs6_64)
            return None
        def _cb4fs6_66(selector, css):
            def _cb4fs6_67(n):
                old = n.getAttribute("style")
                n.style.cssText += ";" + String(css)
                def _cb4fs6_68():
                    n.removeAttribute("style") if (old == None) else n.setAttribute("style", old)
                undo.push(_cb4fs6_68)
            cssAll(selector).forEach(_cb4fs6_67)
            return None
        def _cb4fs6_69():
            x = split(arguments)
            on = True if (x.kw.on == undefined) else (not (not x.kw.on))
            name = String(x.a[1]).replace(regex("[^\\w -]", "g"), "")
            def _cb4fs6_70(n):
                had = n.classList.contains(name)
                def _cb4fs6_71(c):
                    n.classList.toggle(c, on)
                name.split(" ").filter(Boolean).forEach(_cb4fs6_71)
                def _cb4fs6_72():
                    n.classList.toggle(name, had)
                undo.push(_cb4fs6_72)
            cssAll(x.a[0]).forEach(_cb4fs6_70)
            return None
        def _cb4fs6_73(selector, name, value):
            k = String(name).toLowerCase()
            if not regex("^(title|placeholder|aria-label|aria-hidden|alt|lang|dir|tabindex|class|hidden|data-[\\w-]+)$", "").test(k):
                bad("You can change title, placeholder, aria-label, alt, lang, hidden, class and data-... on screen")
            def _cb4fs6_74(n):
                old = n.getAttribute(k)
                n.setAttribute(k, String(value))
                def _cb4fs6_75():
                    n.removeAttribute(k) if (old == None) else n.setAttribute(k, old)
                undo.push(_cb4fs6_75)
            cssAll(selector).forEach(_cb4fs6_74)
            return None
        def _cb4fs6_76():
            # ui_add("#some-bar", "<b>Hi</b>", where="end") adds plain markup inside (or "start", "before", "after" the thing)
            x = split(arguments)
            where = x.kw.where or "end"
            added = []
            def _cb4fs6_77(n):
                f = clean(x.a[1])
                kids = Array.prototype.slice.call(f.childNodes)
                if where == "start":
                    n.insertBefore(f, n.firstChild)
                elif where == "before":
                    n.parentNode.insertBefore(f, n)
                elif where == "after":
                    n.parentNode.insertBefore(f, n.nextSibling)
                else:
                    n.appendChild(f)
                added = added.concat(kids)
            cssAll(x.a[0]).forEach(_cb4fs6_77)
            def _cb4fs6_78():
                def _cb4fs6_79(k):
                    k.remove()
                added.forEach(_cb4fs6_79)
            undo.push(_cb4fs6_78)
            return None
        def _cb4fs6_80():
            # ui_button(".toolbar", "Shout", shout_fn)  puts a real button into any part of the app
            x = split(arguments)
            where = x.kw.where or "end"
            added = []
            def _cb4fs6_81(n):
                b = mkBtn(x.a[1], x.a[2], x.kw.cls if (x.kw.cls and regex("^[\\w -]+$", "").test(x.kw.cls)) else None)
                b.dataset.plugin = p.id
                if where == "start":
                    n.insertBefore(b, n.firstChild)
                elif where == "before":
                    n.parentNode.insertBefore(b, n)
                elif where == "after":
                    n.parentNode.insertBefore(b, n.nextSibling)
                else:
                    n.appendChild(b)
                added.push(b)
            cssAll(x.a[0]).forEach(_cb4fs6_81)
            def _cb4fs6_82():
                def _cb4fs6_83(b):
                    b.remove()
                added.forEach(_cb4fs6_83)
            undo.push(_cb4fs6_82)
            return added.length
        def _cb4fs6_84(selector, ev, fn):
            ev = String(ev)
            if not regex("^(click|dblclick|input|change|focus|blur|keydown|keyup|mouseenter|mouseleave|contextmenu)$", "").test(ev):
                bad("ui_on can listen for click, dblclick, input, change, focus, blur, keydown, keyup, mouseenter, mouseleave and contextmenu")
            def _cb4fs6_85(n):
                def _cb4fs6_86(e):
                    d = Object.create(None)
                    d.type = e.type
                    d.key = e.key or ""
                    d.text = (n.value if (n.value != None) else n.textContent) or ""
                    try:
                        fn(d)
                    except Exception as er:
                        toast((("The plugin " + p.name) + " hit a problem: ") + ((er and er.message) or er))
                h = _cb4fs6_86
                n.addEventListener(ev, h)
                def _cb4fs6_87():
                    n.removeEventListener(ev, h)
                undo.push(_cb4fs6_87)
            cssAll(selector).forEach(_cb4fs6_85)
            return None
        def _cb4fs6_88(selector):
            n = cssAll(selector)[0]
            if n and n.click:
                n.click()
            return not (not n)
        ui = {"add_pane": _cb4fs6_43, "pane_set": _cb4fs6_45, "pane_title": _cb4fs6_46, "pane_button": _cb4fs6_47, "pane_item": _cb4fs6_48, "pane_clear": _cb4fs6_52, "remove_pane": _cb4fs6_53, "ui_list": _cb4fs6_54, "ui_count": _cb4fs6_56, "ui_text": _cb4fs6_57, "ui_hide": _cb4fs6_60, "ui_show": _cb4fs6_63, "ui_style": _cb4fs6_66, "ui_class": _cb4fs6_69, "ui_attr": _cb4fs6_73, "ui_add": _cb4fs6_76, "ui_button": _cb4fs6_80, "ui_on": _cb4fs6_84, "ui_click": _cb4fs6_88}
        out = {}
        def _cb4fs6_89(k):
            out[k] = doc[k]
        Object.keys(doc).forEach(_cb4fs6_89)
        def _cb4fs6_90(k):
            out[k] = ui[k]
        Object.keys(ui).forEach(_cb4fs6_90)
        return out
    def _cb4fs6_91():
        return EX
    def _cb4fs6_92():
        return "PluginScript for Writeout starts with the line  helping Writeout .  Document: text(), selection(), insert(words, back=0), insert_keydown(words, back=0), inject(words, at=\"start\"|\"end\"|\"cursor\"), inject_around(open, close), cursor_to(\"start\"|\"end\"|\"after:words\"|\"before:words\"), cursor_move(n), select_text(words). App: add_pane(title, text), pane_set, pane_button, pane_item, ui_list, ui_text, ui_hide, ui_show, ui_style, ui_add, ui_button, ui_on, ui_click. JavaScript plugins: api.writeout (text, html, selection, insert, replaceAll) and api.on(\"ready\"|\"change\")."
    def _cb4fs6_93():
        def _cb4fs6_94():
            return ed().innerHTML
        def _cb4fs6_95():
            return String(window.getSelection() if window.getSelection else "")
        def _cb4fs6_96(t):
            e = ed()
            if not e:
                return
            e.focus()
            document.execCommand("insertText", False, String(t))
        def _cb4fs6_97(t):
            e = ed()
            if ((not e) or (not window.kdDoc)) or (not kdDoc.textToHtml):
                return
            e.innerHTML = kdDoc.textToHtml(String(t))
            e.dispatchEvent(new Event("input", {"bubbles": True}))
        return {"writeout": {"text": text, "html": _cb4fs6_94, "selection": _cb4fs6_95, "insert": _cb4fs6_96, "replaceAll": _cb4fs6_97}}
    R.init("writeout", {"presets": _cb4fs6_4, "script": _cb4fs6_5, "toast": toast, "examples": _cb4fs6_91, "docs": _cb4fs6_92, "api": _cb4fs6_93})
    # events: the page changed (debounced), and everything is ready
    ct = 0
    e0 = ed()
    if e0:
        def _cb4fs6_98():
            clearTimeout(ct)
            def _cb4fs6_99():
                R.emit("writeout", "change", {"text": text()})
            ct = setTimeout(_cb4fs6_99, 500)
        e0.addEventListener("input", _cb4fs6_98)
    def _cb4fs6_100():
        R.emit("writeout", "ready", {})
    setTimeout(_cb4fs6_100, 300)
    def _cb4fs6_101():
        R.openManager("writeout")
    def _cb4fs6_102():
        return R.commandMenu("writeout")
    window.WriteoutPlugins = {"open": _cb4fs6_101, "menu": _cb4fs6_102}
_cb4fs6_1()
