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
` }
  ];
  R.init('writeout', {
    presets: function () { return PRESETS; },
    script: function () {
      var text0 = function () { return text(); };
      return {
        text: text0, selection: function () { return String(window.getSelection ? window.getSelection() : ''); }, html: function () { return ed().innerHTML; }, lines: function () { return text().split('\n'); },
        set_text: function (t) { var e = ed(); if (!e || !window.kdDoc) return null; e.innerHTML = kdDoc.textToHtml(String(t)); e.dispatchEvent(new Event('input', { bubbles: true })); return null; },
        insert: function (t) { var e = ed(); if (!e) return null; e.focus(); document.execCommand('insertText', false, String(t)); return null; },
        insert_keydown: function (t) { var e = ed(); if (!e || !window.kdDoc) return null; e.focus(); var h = kdDoc.textToHtml(String(t)), m = /^<div>([\s\S]*)<\/div>$/.exec(h); if (m && m[1].indexOf('<div') < 0) h = m[1]; document.execCommand('insertHTML', false, h); return null; },
        word_count: function (s) { var t = s == null ? text() : String(s); return (t.trim().match(/\S+/g) || []).length; }
      };
    },
    toast: toast,
    examples: function () { return EX; },
    docs: function () { return 'api.writeout: text() (the document as Keydown text), html(), selection(), insert(text), replaceAll(keydownText). Events (api.on): "ready" and "change".'; },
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
