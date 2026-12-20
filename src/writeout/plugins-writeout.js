/* Writeout plugins: the Writeout side of Radii Plugins (../radii-plugins.js). Plugins get api.writeout to read and change the document,
   plus the shared api.command / api.on / api.storage. Uncopyright. */
(function () {
  'use strict';
  var R = window.RadiiPlugins; if (!R) return;
  var ed = function () { return document.getElementById('wysiwyg-canvas'); };
  var toastT = 0;
  function toast(m) { var t = document.getElementById('os-toast'); if (!t) return; t.textContent = m; t.classList.add('show'); clearTimeout(toastT); toastT = setTimeout(function () { t.classList.remove('show'); }, 2600); }
  function text() { try { if (window.KdModes && KdModes.sourceText) return KdModes.sourceText(); } catch (e) { /* fall back */ } try { return window.kdDoc.sourceOf(ed()); } catch (e) { return ed().innerText; } }
  var EX = [
    { name: 'Word counter', about: 'A command that tells you the words and characters of your document or your selection.', code: '// ==Plugin==\n// @name Word counter\n// @description Words and characters of the document or the selection\n// @version 1.0\n// @license = Unlicense\n// ==/Plugin==\napi.command({ label: "Count words", run: function () {\n  var t = api.writeout.selection() || api.writeout.text();\n  var words = (t.trim().match(/\\S+/g) || []).length;\n  api.toast(words + " words, " + t.length + " characters" + (api.writeout.selection() ? " (selection)" : ""));\n} });' },
    { name: 'Insert date', about: 'Types today\'s date where the cursor is.', code: '// ==Plugin==\n// @name Insert date\n// @description Types today\'s date at the cursor\n// @version 1.0\n// @license = Unlicense\n// ==/Plugin==\napi.command({ label: "Insert today\'s date", run: function () {\n  api.writeout.insert(new Date().toLocaleDateString(undefined, { weekday: "long", year: "numeric", month: "long", day: "numeric" }));\n} });' },
    { name: 'Shout', about: 'Turns the selected text into CAPITALS.', code: '// ==Plugin==\n// @name Shout\n// @description Makes the selected text UPPERCASE\n// @version 1.0\n// @license = Unlicense\n// ==/Plugin==\napi.command({ label: "SHOUT the selection", run: function () {\n  var s = api.writeout.selection();\n  if (!s) return api.toast("Select some text first!");\n  api.writeout.insert(s.toUpperCase());\n} });' }
  ];

  /* presets: ready-made plugins written in PluginScript */
  var PRESETS = [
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
  ];
  R.init('writeout', {
    presets: function () { return PRESETS; },
    script: function (api, p) {
      var text0 = function () { return text(); };
      var undo = []; p._off.push(function () { undo.reverse().forEach(function (f) { try { f(); } catch (e) { /* the page changed */ } }); undo = []; });
      var plain = function (o) { return o && typeof o === 'object' && !Array.isArray(o) && Object.getPrototypeOf(o) === Object.prototype; };
      var split = function (args) { var a = Array.prototype.slice.call(args), kw = a.length && plain(a[a.length - 1]) ? a.pop() : {}; return { a: a, kw: kw }; };   // trailing name=value options
      var bad = function (m) { throw new Error(m); };

      /* ----- the document: put things in and move the cursor ----- */
      var sel = function () { return window.getSelection(); };
      var inDoc = function () { var s = sel(), e = ed(); return !!(s && s.rangeCount && e && e.contains(s.anchorNode)); };
      var caret = function (where) {   // "start" or "end" of the document
        var e = ed(); if (!e) return; e.focus(); var r = document.createRange(); r.selectNodeContents(e); r.collapse(where === 'start'); var s = sel(); s.removeAllRanges(); s.addRange(r);
      };
      var back = function (n) { var s = sel(); n = Math.max(0, Math.min(5000, Math.round(n || 0))); for (var i = 0; i < n; i++) s.modify('move', 'backward', 'character'); };
      var forward = function (n) { var s = sel(); n = Math.max(0, Math.min(5000, Math.round(n || 0))); for (var i = 0; i < n; i++) s.modify('move', 'forward', 'character'); };
      var place = function (at) { var e = ed(); if (!e) return; e.focus(); if (at === 'start' || at === 'end') caret(at); else if (!inDoc()) caret('end'); };
      var put = function (t, keydown, at, backN) {
        var e = ed(); if (!e) return null; place(at);
        if (keydown && window.kdDoc) { var h = kdDoc.textToHtml(String(t)), m = /^<div>([\s\S]*)<\/div>$/.exec(h); if (m && m[1].indexOf('<div') < 0) h = m[1]; document.execCommand('insertHTML', false, h); } else document.execCommand('insertText', false, String(t));
        if (backN) back(backN); return null;
      };
      var findNode = function (find, after) {   // the first place the words appear in the page, as {node, at}
        var e = ed(), w = document.createTreeWalker(e, NodeFilter.SHOW_TEXT), n, f = String(find); while ((n = w.nextNode())) { var k = n.nodeValue.indexOf(f); if (k >= 0) return { node: n, at: after ? k + f.length : k, len: f.length }; } return null;
      };
      var doc = {
        text: text0, selection: function () { return String(sel() || ''); }, html: function () { return ed().innerHTML; }, lines: function () { return text().split('\n'); },
        set_text: function (t) { var e = ed(); if (!e || !window.kdDoc) return null; e.innerHTML = kdDoc.textToHtml(String(t)); e.dispatchEvent(new Event('input', { bubbles: true })); return null; },
        /* insert("{box}{/box}", back=6) types the words at the cursor and leaves the cursor 6 characters before the end, so between the two tags */
        insert: function () { var x = split(arguments); return put(x.a[0], false, x.kw.at, x.kw.back); },
        insert_keydown: function () { var x = split(arguments); return put(x.a[0], true, x.kw.at, x.kw.back); },
        /* inject("words", at="start" | "end" | "cursor", back=0, keydown=False) */
        inject: function () { var x = split(arguments); return put(x.a[0], !!x.kw.keydown, x.kw.at || 'cursor', x.kw.back); },
        /* inject_around("{box}", "{/box}") wraps the selection, or (with nothing selected) types both and leaves the cursor between them */
        inject_around: function () {
          var x = split(arguments), o = String(x.a[0] == null ? '' : x.a[0]), c = String(x.a[1] == null ? '' : x.a[1]), chosen = String(sel() || ''), kd = !!x.kw.keydown;
          put(o + chosen + c, kd, 'cursor', chosen ? 0 : c.length); return null;
        },
        replace_selection: function (t) { return put(t, false, 'cursor', 0); },
        cursor_to: function (where) {   // "start", "end", or words in the page: cursor_to("after:Dear")  cursor_to("before:Dear")
          var w = String(where), m = /^(after|before):([\s\S]+)$/.exec(w);
          if (m) { var f = findNode(m[2], m[1] === 'after'); if (!f) return false; var r = document.createRange(); r.setStart(f.node, f.at); r.collapse(true); ed().focus(); var s = sel(); s.removeAllRanges(); s.addRange(r); return true; }
          if (w !== 'start' && w !== 'end') bad('cursor_to wants "start", "end", "after:words" or "before:words"'); caret(w); return true;
        },
        cursor_move: function (n) { var e = ed(); if (!e) return null; e.focus(); if (!inDoc()) caret('end'); n < 0 ? back(-n) : forward(n); return null; },
        select_text: function (find) { var f = findNode(find, false); if (!f) return false; var r = document.createRange(); r.setStart(f.node, f.at); r.setEnd(f.node, f.at + f.len); ed().focus(); var s = sel(); s.removeAllRanges(); s.addRange(r); return true; },
        select_all: function () { var e = ed(); if (!e) return null; e.focus(); document.execCommand('selectAll'); return null; },
        word_count: function (s) { var t = s == null ? text() : String(s); return (t.trim().match(/\S+/g) || []).length; }
      };

      /* ----- the app itself: panes in the side bar, and changes to any part of the screen (all of it is undone when the plugin is turned off) ----- */
      var cssAll = function (selector) { var l; try { l = document.querySelectorAll(String(selector)); } catch (e) { bad('"' + selector + '" is not a good selector'); } return Array.prototype.slice.call(l, 0, 200); };
      var clean = function (html) {   // plain, safe markup only: no scripts, frames, forms, event handlers or javascript: links
        var t = document.createElement('template'); t.innerHTML = String(html);
        t.content.querySelectorAll('script,iframe,object,embed,link,meta,style,base,form,input,textarea,select,button,svg,math').forEach(function (n) { n.remove(); });
        t.content.querySelectorAll('*').forEach(function (n) { Array.prototype.slice.call(n.attributes).forEach(function (at) { var k = at.name.toLowerCase(), v = at.value; if (k.indexOf('on') === 0 || /^\s*(javascript|data|vbscript):/i.test(v) && (k === 'href' || k === 'src' || k === 'xlink:href' || k === 'action')) n.removeAttribute(at.name); }); });
        return t.content;
      };
      var panes = {}, paneN = 0;
      var paneOf = function (id) { var q = panes[id]; if (!q) bad('There is no pane called "' + id + '"'); return q; };
      var plug = function (name) { return String(name || '').replace(/[^a-z0-9_-]/gi, ''); };
      var mkBtn = function (label, fn, cls) { var b = document.createElement('button'); b.type = 'button'; b.className = cls || 'pad-toggle-btn'; b.textContent = String(label); b.addEventListener('click', function (ev) { ev.stopPropagation(); try { fn && fn(); } catch (e) { toast('The plugin ' + p.name + ' hit a problem: ' + ((e && e.message) || e)); } }); return b; };
      var ui = {
        /* add_pane("Word stats", "Nothing yet") puts a new section in the side bar (under Pages and Outline) and gives back its id.  add_pane("Notes", "", at="top") puts it first. */
        add_pane: function () {
          var x = split(arguments), box = document.querySelector('.side-scroll-box'); if (!box) bad('The side bar is not on screen in this layout');
          var id = 'pane' + (++paneN) + '-' + plug(p.id), sec = document.createElement('div'); sec.className = 'side-section plugin-pane'; sec.dataset.plugin = p.id; sec.dataset.pane = id;
          var head = document.createElement('div'); head.className = 'outline-head-row'; var h = document.createElement('h3'); h.className = 'outline-heading'; h.textContent = String(x.a[0] == null ? 'Plugin' : x.a[0]); head.appendChild(h);
          var body = document.createElement('div'); body.className = 'plugin-pane-body'; body.style.cssText = 'white-space:pre-wrap;padding:4px 2px;font-size:13px;line-height:1.45'; body.textContent = x.a[1] == null ? '' : String(x.a[1]);
          sec.appendChild(head); sec.appendChild(body); if (x.kw.at === 'top') box.insertBefore(sec, box.firstChild); else box.appendChild(sec);
          panes[id] = { sec: sec, body: body, head: h }; undo.push(function () { sec.remove(); delete panes[id]; }); return id;
        },
        pane_set: function (id, t) { var q = paneOf(id); q.body.firstChild && q.body.firstChild.nodeType === 3 ? q.body.firstChild.nodeValue = String(t == null ? '' : t) : q.body.insertBefore(document.createTextNode(String(t == null ? '' : t)), q.body.firstChild); return null; },
        pane_title: function (id, t) { paneOf(id).head.textContent = String(t); return null; },
        pane_button: function (id, label, fn) { var q = paneOf(id), b = mkBtn(label, fn); b.classList.add('plugin-pane-extra'); b.style.margin = '6px 6px 0 0'; q.body.appendChild(b); return null; },
        pane_item: function (id, label, fn) {   // one clickable line
          var q = paneOf(id), d = document.createElement('div'); d.className = 'plugin-pane-extra'; d.textContent = String(label); d.style.cssText = 'padding:4px 6px;border-radius:6px;' + (typeof fn === 'function' ? 'cursor:pointer' : '');
          if (typeof fn === 'function') { d.addEventListener('mouseenter', function () { d.style.background = 'rgba(128,128,128,.18)'; }); d.addEventListener('mouseleave', function () { d.style.background = ''; }); d.addEventListener('click', function () { try { fn(); } catch (e) { toast('The plugin ' + p.name + ' hit a problem: ' + ((e && e.message) || e)); } }); }
          q.body.appendChild(d); return null;
        },
        pane_clear: function (id) { var q = paneOf(id); q.body.textContent = ''; return null; },
        remove_pane: function (id) { var q = paneOf(id); q.sec.remove(); delete panes[id]; return null; },
        /* look around: ui_list("button") tells you the first 50 matching things on screen (what they are, their id and their words) */
        ui_list: function (selector) { return cssAll(selector).slice(0, 50).map(function (n) { var d = Object.create(null); d.tag = n.tagName.toLowerCase(); d.id = n.id || ''; d.cls = String(n.className && n.className.baseVal !== undefined ? n.className.baseVal : n.className || ''); d.text = (n.textContent || '').trim().slice(0, 60); return d; }); },
        ui_count: function (selector) { return cssAll(selector).length; },
        ui_text: function (selector, t) { cssAll(selector).forEach(function (n) { var old = n.innerHTML; n.textContent = String(t); undo.push(function () { n.innerHTML = old; }); }); return null; },
        ui_hide: function (selector) { cssAll(selector).forEach(function (n) { var old = n.style.display; n.style.display = 'none'; undo.push(function () { n.style.display = old; }); }); return null; },
        ui_show: function (selector) { cssAll(selector).forEach(function (n) { var old = n.style.display; n.style.display = ''; undo.push(function () { n.style.display = old; }); }); return null; },
        ui_style: function (selector, css) { cssAll(selector).forEach(function (n) { var old = n.getAttribute('style'); n.style.cssText += ';' + String(css); undo.push(function () { old == null ? n.removeAttribute('style') : n.setAttribute('style', old); }); }); return null; },
        ui_class: function () { var x = split(arguments), on = x.kw.on === undefined ? true : !!x.kw.on, name = String(x.a[1]).replace(/[^\w -]/g, ''); cssAll(x.a[0]).forEach(function (n) { var had = n.classList.contains(name); name.split(' ').filter(Boolean).forEach(function (c) { n.classList.toggle(c, on); }); undo.push(function () { n.classList.toggle(name, had); }); }); return null; },
        ui_attr: function (selector, name, value) {
          var k = String(name).toLowerCase(); if (!/^(title|placeholder|aria-label|aria-hidden|alt|lang|dir|tabindex|class|hidden|data-[\w-]+)$/.test(k)) bad('You can change title, placeholder, aria-label, alt, lang, hidden, class and data-... on screen');
          cssAll(selector).forEach(function (n) { var old = n.getAttribute(k); n.setAttribute(k, String(value)); undo.push(function () { old == null ? n.removeAttribute(k) : n.setAttribute(k, old); }); }); return null;
        },
        /* ui_add("#some-bar", "<b>Hi</b>", where="end") adds plain markup inside (or "start", "before", "after" the thing) */
        ui_add: function () {
          var x = split(arguments), where = x.kw.where || 'end', added = [];
          cssAll(x.a[0]).forEach(function (n) { var f = clean(x.a[1]), kids = Array.prototype.slice.call(f.childNodes); if (where === 'start') n.insertBefore(f, n.firstChild); else if (where === 'before') n.parentNode.insertBefore(f, n); else if (where === 'after') n.parentNode.insertBefore(f, n.nextSibling); else n.appendChild(f); added = added.concat(kids); });
          undo.push(function () { added.forEach(function (k) { k.remove(); }); }); return null;
        },
        /* ui_button(".toolbar", "Shout", shout_fn)  puts a real button into any part of the app */
        ui_button: function () {
          var x = split(arguments), where = x.kw.where || 'end', added = [];
          cssAll(x.a[0]).forEach(function (n) { var b = mkBtn(x.a[1], x.a[2], x.kw.cls && /^[\w -]+$/.test(x.kw.cls) ? x.kw.cls : null); b.dataset.plugin = p.id; if (where === 'start') n.insertBefore(b, n.firstChild); else if (where === 'before') n.parentNode.insertBefore(b, n); else if (where === 'after') n.parentNode.insertBefore(b, n.nextSibling); else n.appendChild(b); added.push(b); });
          undo.push(function () { added.forEach(function (b) { b.remove(); }); }); return added.length;
        },
        ui_on: function (selector, ev, fn) {
          ev = String(ev); if (!/^(click|dblclick|input|change|focus|blur|keydown|keyup|mouseenter|mouseleave|contextmenu)$/.test(ev)) bad('ui_on can listen for click, dblclick, input, change, focus, blur, keydown, keyup, mouseenter, mouseleave and contextmenu');
          cssAll(selector).forEach(function (n) { var h = function (e) { var d = Object.create(null); d.type = e.type; d.key = e.key || ''; d.text = (n.value != null ? n.value : n.textContent) || ''; try { fn(d); } catch (er) { toast('The plugin ' + p.name + ' hit a problem: ' + ((er && er.message) || er)); } }; n.addEventListener(ev, h); undo.push(function () { n.removeEventListener(ev, h); }); }); return null;
        },
        ui_click: function (selector) { var n = cssAll(selector)[0]; if (n && n.click) n.click(); return !!n; }
      };
      var out = {}; Object.keys(doc).forEach(function (k) { out[k] = doc[k]; }); Object.keys(ui).forEach(function (k) { out[k] = ui[k]; });
      return out;
    },
    toast: toast,
    examples: function () { return EX; },
    docs: function () { return 'PluginScript for Writeout starts with the line  helping Writeout .  Document: text(), selection(), insert(words, back=0), insert_keydown(words, back=0), inject(words, at="start"|"end"|"cursor"), inject_around(open, close), cursor_to("start"|"end"|"after:words"|"before:words"), cursor_move(n), select_text(words). App: add_pane(title, text), pane_set, pane_button, pane_item, ui_list, ui_text, ui_hide, ui_show, ui_style, ui_add, ui_button, ui_on, ui_click. JavaScript plugins: api.writeout (text, html, selection, insert, replaceAll) and api.on("ready"|"change").'; },
    api: function () {
      return {
        writeout: {
          text: text, html: function () { return ed().innerHTML; }, selection: function () { return String(window.getSelection ? window.getSelection() : ''); },
          insert: function (t) { var e = ed(); if (!e) return; e.focus(); document.execCommand('insertText', false, String(t)); },
          replaceAll: function (t) { var e = ed(); if (!e || !window.kdDoc || !kdDoc.textToHtml) return; e.innerHTML = kdDoc.textToHtml(String(t)); e.dispatchEvent(new Event('input', { bubbles: true })); }
        }
      };
    }
  });
  /* events: the page changed (debounced), and everything is ready */
  var ct = 0, e0 = ed();
  if (e0) { e0.addEventListener('input', function () { clearTimeout(ct); ct = setTimeout(function () { R.emit('writeout', 'change', { text: text() }); }, 500); }); }
  setTimeout(function () { R.emit('writeout', 'ready', {}); }, 300);
  window.WriteoutPlugins = { open: function () { R.openManager('writeout'); }, menu: function () { return R.commandMenu('writeout'); } };
})();
