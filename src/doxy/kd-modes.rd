# radix: js
# =====================================================================
# Three ways to work on a page, in Writeout and Bitbook (like a wiki's Read / Edit / Edit source):
# View    no editing: the whole page is read from its Keydown text again, so everything is formatted
# Visual  the normal editor (type, Enter formats a line, the ribbon works)
# Source  the page as Keydown text in a plain text box; going back to View or Visual formats ALL of it
# Source mode is the sure way to fix anything that did not format (a $$ equation over several lines,
# tags cut apart by colors...): the page is built again from its text, as a whole.
# =====================================================================
def _cbhj2e_1():
    js("'use strict'")
    ed = document.getElementById("wysiwyg-canvas")
    if (((not ed) or (not window.kdDoc)) or ((typeof(kdDoc.sourceOf)) != "function")) or ((typeof(kdDoc.toEditorHtml)) != "function"):
        return
    APP = "bitbook" if regex("\\/bitbook\\/", "i").test(location.pathname) else "writeout"
    KEY = APP + "_edit_mode"
    OS = window.OfficeShell or None
    def _cbhj2e_2(m):
        try:
            if OS:
                OS.toast(m)
        except Exception as e:
            pass
    toast = _cbhj2e_2
    mode = "visual"
    src = None
    applying = False
    srcTimer = 0
    viewTimer = 0
    lastText = ""
    touched = False
    lastSel = None
    css = document.createElement("style")
    css.textContent = [":root{--kc-bg:#06323d;--kc-line:#0f6a7d;--kc-fg:#d6f4fa;--kc-caret:#ffa94d;--kc-sel:#0f7a90;--kc-gut:rgba(255,255,255,.05);--kc-fold:#4f93a3;--kc-h:#2ee6ff;--kc-k:#ff9b3d;--kc-s:#a8f1ff;--kc-n:#5aa9ff;--kc-c:#4f93a3;--kc-t:#6fe7ff;--kc-p:#7cc0ff;--kc-b:#ffb066;--kc-i:#ffb066;--kc-l:#6fe7ff;--kc-d:#4f93a3;--kc-f:#ff9b3d;--kc-fbg:rgba(255,155,61,.16);--kc-chip:#06b6d4;--kc-badge:#f97316}", "body[data-kd-code=\"poolside-light\"]{--kc-op:55%;--kc-oc:#fff;--kc-tp:82%;--kc-tpo:90%;--kc-tc:#000;--kc-bg:#f2fcff;--kc-line:#36cdee;--kc-fg:#0b2a44;--kc-caret:#f97316;--kc-sel:#b9ecf7;--kc-gut:rgba(14,165,233,.08);--kc-fold:#6b8fa0;--kc-h:#0a93b2;--kc-k:#c85f00;--kc-s:#0e7490;--kc-n:#1b6fe0;--kc-c:#6b8fa0;--kc-t:#0a93b2;--kc-p:#1b6fe0;--kc-b:#c85f00;--kc-i:#c85f00;--kc-l:#0a93b2;--kc-d:#6b8fa0;--kc-f:#c85f00;--kc-fbg:rgba(249,115,22,.14);--kc-chip:#06b6d4;--kc-badge:#f97316}", "body[data-kd-code=\"monokai\"]{--kc-bg:#272822;--kc-line:#3e3d32;--kc-fg:#f8f8f2;--kc-caret:#f8f8f0;--kc-sel:#49483e;--kc-gut:rgba(255,255,255,.04);--kc-fold:#90908a;--kc-h:#a6e22e;--kc-k:#f92672;--kc-s:#e6db74;--kc-n:#ae81ff;--kc-c:#75715e;--kc-t:#66d9ef;--kc-p:#fd971f;--kc-b:#fd971f;--kc-i:#fd971f;--kc-l:#66d9ef;--kc-d:#75715e;--kc-f:#fd971f;--kc-fbg:rgba(253,151,31,.14);--kc-chip:#a6e22e;--kc-badge:#f92672}", "body[data-kd-code=\"dracula\"]{--kc-bg:#282a36;--kc-line:#44475a;--kc-fg:#f8f8f2;--kc-caret:#f8f8f0;--kc-sel:#44475a;--kc-gut:rgba(255,255,255,.04);--kc-fold:#6272a4;--kc-h:#50fa7b;--kc-k:#ff79c6;--kc-s:#f1fa8c;--kc-n:#bd93f9;--kc-c:#6272a4;--kc-t:#8be9fd;--kc-p:#ffb86c;--kc-b:#ffb86c;--kc-i:#ffb86c;--kc-l:#8be9fd;--kc-d:#6272a4;--kc-f:#ffb86c;--kc-fbg:rgba(255,184,108,.16);--kc-chip:#bd93f9;--kc-badge:#ff79c6}", "body[data-kd-code=\"solarized\"]{--kc-bg:#002b36;--kc-line:#0b4350;--kc-fg:#93a1a1;--kc-caret:#b58900;--kc-sel:#0b4350;--kc-gut:rgba(255,255,255,.04);--kc-fold:#586e75;--kc-h:#268bd2;--kc-k:#cb4b16;--kc-s:#2aa198;--kc-n:#6c71c4;--kc-c:#586e75;--kc-t:#2aa198;--kc-p:#268bd2;--kc-b:#b58900;--kc-i:#b58900;--kc-l:#2aa198;--kc-d:#586e75;--kc-f:#cb4b16;--kc-fbg:rgba(203,75,22,.16);--kc-chip:#2aa198;--kc-badge:#cb4b16}", "body[data-kd-code=\"nord\"]{--kc-bg:#2e3440;--kc-line:#434c5e;--kc-fg:#d8dee9;--kc-caret:#88c0d0;--kc-sel:#434c5e;--kc-gut:rgba(255,255,255,.04);--kc-fold:#616e88;--kc-h:#88c0d0;--kc-k:#81a1c1;--kc-s:#a3be8c;--kc-n:#b48ead;--kc-c:#616e88;--kc-t:#8fbcbb;--kc-p:#81a1c1;--kc-b:#ebcb8b;--kc-i:#ebcb8b;--kc-l:#88c0d0;--kc-d:#616e88;--kc-f:#d08770;--kc-fbg:rgba(208,135,112,.16);--kc-chip:#88c0d0;--kc-badge:#d08770}", ".kd-modes{position:fixed;right:16px;bottom:46px;z-index:70;display:flex;gap:2px;padding:3px;border-radius:999px;background:linear-gradient(180deg,rgba(255,255,255,.96),rgba(224,242,254,.94));border:1px solid rgba(2,132,199,.45);box-shadow:0 6px 18px rgba(3,105,161,.22);font:700 12px system-ui,sans-serif}", ".kd-modes button{font:inherit;border:0;background:none;color:#0369a1;padding:5px 12px;border-radius:999px;cursor:pointer}", ".kd-modes button[aria-pressed=\"true\"]{background:linear-gradient(180deg,#38bdf8,#0284c7);color:#fff;box-shadow:inset 0 1px 0 rgba(255,255,255,.5)}", ".kd-srcwrap{display:none;position:relative;box-sizing:border-box;width:100%;min-height:60vh;border:1px solid var(--kc-line);border-radius:10px;background:var(--kc-bg);box-shadow:0 6px 18px rgba(0,0,0,.25);z-index:8;overflow:hidden}", "body.kd-mode-source .kd-srcwrap{display:block}", ".kd-hl,.kd-src{box-sizing:border-box;width:100%;margin:0;padding:22px 26px 22px 40px;border:0;font:14px/1.6 ui-monospace,SFMono-Regular,Menlo,\"JetBrains Mono\",monospace;letter-spacing:0;white-space:pre-wrap;overflow-wrap:break-word;word-break:normal;tab-size:4;font-variant-ligatures:none}", ".kd-hl{position:absolute;left:0;top:0;right:0;min-height:100%;color:var(--kc-fg);pointer-events:none;overflow:hidden}", ".kd-src{display:block;position:relative;min-height:60vh;background:transparent;color:transparent;-webkit-text-fill-color:transparent;caret-color:var(--kc-caret);resize:none;overflow:hidden;outline:none}", ".kd-src::selection{background:var(--kc-sel);-webkit-text-fill-color:transparent}", ".kd-hl .m-h{color:var(--kc-h);font-weight:700}.kd-hl .m-k{color:var(--kc-k)}.kd-hl .m-s{color:var(--kc-s)}.kd-hl .m-n{color:var(--kc-n)}.kd-hl .m-c{color:var(--kc-c)}", ".kd-l{min-height:1.6em}", ".kd-hl mark{--chip:var(--kc-chip,#06b6d4)}.kd-hl mark[data-k=\"badge\"]{--chip:var(--kc-badge,#f97316)}body[data-kd-chipcolor] .kd-hl mark{--chip:var(--chipc,var(--kc-chip,#06b6d4))}body[data-kd-chipcolor] .kd-hl mark[data-k=\"badge\"]{--chip:var(--chipc,var(--kc-badge,#f97316))}", ".kd-hl .m-dim{opacity:.72}.kd-hl .m-x{color:var(--kc-d);font-weight:400}.kd-hl .m-ink{--ink:var(--kc-chip,#06b6d4);color:color-mix(in srgb,var(--ink) 80%,var(--kc-tc,#fff));font-weight:700}body[data-kd-chipcolor] .kd-hl .m-ink{--ink:var(--chipc,var(--kc-chip,#06b6d4))}", ".kd-hlfg{color:transparent}.kd-hlfg mark{background:none;color:inherit}.kd-hlfg mark .o{color:color-mix(in srgb,var(--chip,var(--kc-n)) var(--kc-op,72%),var(--kc-oc,#fff))}.kd-hlfg mark .t{color:color-mix(in srgb,var(--chip,var(--kc-n)) var(--kc-tpo,14%),var(--kc-tc,#fff))}body[data-kd-chipcolor] .kd-hlfg mark .t{color:color-mix(in srgb,var(--chip,var(--kc-n)) var(--kc-tp,36%),var(--kc-tc,#fff))}", ".kd-hlbg{color:transparent}.kd-hlbg mark{color:transparent;background:color-mix(in srgb,var(--chip,var(--kc-n)) 22%,transparent);border-radius:4px;box-shadow:0 0 0 2px color-mix(in srgb,var(--chip,var(--kc-n)) 22%,transparent)}", ".kd-gutter{position:absolute;left:0;top:0;bottom:0;width:32px;z-index:2;pointer-events:none;background:linear-gradient(90deg,var(--kc-gut),rgba(255,255,255,0));border-right:1px solid var(--kc-line)}", ".kd-fold{position:absolute;left:6px;width:20px;height:22px;padding:0;border:0;background:none;color:var(--kc-fold);font:14px/22px system-ui,sans-serif;cursor:pointer;pointer-events:auto;border-radius:4px;opacity:.7;transition:opacity .15s,background .15s}", ".kd-fold:hover,.kd-srcwrap:hover .kd-fold{opacity:1}.kd-fold:hover{background:var(--kc-line);color:var(--kc-fg)}.kd-fold.on{opacity:1;color:var(--kc-k)}", ".kd-hl .m-f{color:var(--kc-f);background:var(--kc-fbg);border-radius:4px;padding:0 4px;font-style:italic}", ".kd-hl .m-t{color:var(--kc-t)}.kd-hl .m-m{color:var(--kc-d)}.kd-hlfg mark .t .mm{color:var(--kc-d)}.kd-hl .m-p{color:var(--kc-p)}.kd-hl .m-b{color:var(--kc-b);font-weight:700}.kd-hl .m-i{color:var(--kc-i);font-style:italic}.kd-hl .m-l{color:var(--kc-l);text-decoration:underline}.kd-hl .m-d{color:var(--kc-d)}", "body.kd-mode-source #wysiwyg-canvas,body.kd-mode-source #wo-sheets,body.kd-mode-source #bb-sheets{display:none!important}", "body.kd-mode-view #wysiwyg-canvas,body.kd-mode-view #wysiwyg-canvas *{caret-color:transparent}", "body.kd-mode-view #wysiwyg-canvas [contenteditable=\"true\"]{cursor:default}", "@media print{.kd-modes{display:none}}"].join("\n")
    document.head.appendChild(css)
    # ---------- the switch ----------
    bar = document.createElement("div")
    bar.className = "kd-modes"
    bar.setAttribute("role", "group")
    bar.setAttribute("aria-label", "Editing mode")
    bar.innerHTML = "<button type=\"button\" data-m=\"visual\" title=\"Visual: edit the formatted page\">✏️ Visual</button>" + "<button type=\"button\" data-m=\"source\" title=\"Source: edit the page as Keydown text\">&lt;/&gt; Source</button>"
    def _cbhj2e_3(e):
        e.preventDefault()
    bar.addEventListener("mousedown", _cbhj2e_3)
    def _cbhj2e_4(e):
        b = e.target.closest("[data-m]")
        if b:
            set(b.dataset.m)
    bar.addEventListener("click", _cbhj2e_4)
    document.body.appendChild(bar)
    def paintBar():
        def _cbhj2e_5(b):
            b.setAttribute("aria-pressed", String(b.dataset.m == mode))
        bar.querySelectorAll("[data-m]").forEach(_cbhj2e_5)
        def _cbhj2e_6(m):
            document.body.classList.toggle("kd-mode-" + m, m == mode)
        ["view", "visual", "source"].forEach(_cbhj2e_6)
        try:
            if OS:
                OS.sync()
        except Exception as e:
            pass
    # ---------- page <-> Keydown text ----------
    def save():
        try:
            if (typeof(autoSaveCanvasContent)) == "function":
                autoSaveCanvasContent()
        except Exception as e:
            pass
    def hydrate():
        # Keydown Next (::chart, ::timer, {{values}}, ;;pk{ Poolside Keydown }) is drawn again for the rebuilt page
        try:
            if window.KeydownNext:
                window.KeydownNext.apply(ed, {"editing": mode != "view"})
        except Exception as e:
            pass
        try:
            if (typeof(kdHydrateInteractions)) == "function":
                kdHydrateInteractions()
        except Exception as e:
            pass
        try:
            if window.BitLang and window.BitLang.hydrate:
                window.BitLang.hydrate(ed)
        except Exception as e:
            pass
        try:
            if (typeof(kdRenderOutline)) == "function":
                kdRenderOutline()
        except Exception as e:
            pass
    # builds the page again from Keydown text, as a whole (the same way a .kd file opens)
    def build(text):
        def _cbhj2e_7(html):
            applying = True
            try:
                ed.innerHTML = html if (html and html.trim()) else "<div><br></div>"
                # every line is its own editable box in these editors
                if ed.getAttribute("contenteditable") == "false":
                    def _cbhj2e_8(c):
                        if (not c.hasAttribute("contenteditable")) and (not c.hidden):
                            c.setAttribute("contenteditable", "true")
                    Array.from(ed.children).forEach(_cbhj2e_8)
                hydrate()
                save()
                if mode == "source":
                    lastText = textNow()
            finally:
                def _cbhj2e_9():
                    applying = False
                setTimeout(_cbhj2e_9, 0)
        return kdDoc.toEditorHtml(String(text or "")).then(_cbhj2e_7)
    def textNow():
        return kdDoc.sourceOf(ed)
    # ---------- Monokai colors for the Keydown text ----------
    def _cbhj2e_10(t):
        def _cbhj2e_11(c):
            return {"&": "&amp;", "<": "&lt;", ">": "&gt;"}[c]
        return String(t).replace(regex("[&<>]", "g"), _cbhj2e_11)
    escH = _cbhj2e_10
    def _cbhj2e_12(cls, t):
        return ((("<span class=\"" + cls) + "\">") + escH(t)) + "</span>"
    sp = _cbhj2e_12
    # chip and tag marks: ++R+ ++ ;;R; !!#R# #R# ##  ~X~ =R= ^^R^ %R% &&  *sp(  @family-1@  and friends
    MARKS = "\\{(?:bar|mark|tip)(?:\\s+[#\\w-]+)*(?:\\|[^{}\\n]*)?\\}|\\{/?(?:sc|dots|dim|tip)\\}|\\+\\+[A-Z]{1,2}(?:==|~~|\\^\\^|!!|%%|\\?\\?|##|\\.\\.|--|,,|\\|\\||<<|>>|\\(\\(|\\)\\)|\"\"|\\x27\\x27|\\]\\]|\\}\\}|::|//|;;|\\*\\*|__|&&|@@|[=~^!%?*#\\-/:.,;<>|_+$)}@(&\"\\x27{\\[0-9]\\]|[=~^!%?*#\\-/:.,;&+$@_0-9]\\)|[=~^!%?*#\\-/:.,;&+$@_0-9][}:]|[=~^!%?*#\\-/:.,;&+$@_0-9]\\(|[+~!%?*:^=/\\-@;#&.,_$|<>()\\[\\]{}\"\\x271234567890])|;;[A-Z]{1,2}[;:~]|(?:~~|==|//|\\(\\()[A-Z]{1,2}[~=./(^]|!!?[#^~=+%:;\\-?/*@!&<>()\\[\\]{}|_,.\"\\x270-9]\\]?[A-Z]{1,2}[#!]?|[!?]{2}[A-Z]{1,2}[!?]|#\\/[A-Z]{1,2}[\\/=~+^%!?#.\\-*@&$|<>_()\\[\\]{}\"1-4]|#[A-Z]{1,2}#(?:[_~=.][a-z]*)?|~[A-Z][A-Z0-9-]*~|=[A-Z]{1,2}=|\\^\\^[A-Z]{1,2}\\^|%[A-Z]{1,2}%|%\\d{1,2}%[A-Z]{1,2}%|&&|@[a-z0-9]+(?:-[1-5])?@|##|#_|#~|#=|#\\]|#-|#\\[\\[|#\\[|#>|\\+\\+|;;|\\^\\^|!!|\\?\\?|\\*>|\\+>"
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
    # a slight colored glow behind every chip (#C#a chip#, !!#R#text#, ++R!text++ and friends): a second layer under the colored text, same text and same font,
    # so nothing moves. (A glow, not padding: padding would push the words out of line with the real text box.)
    CHIP_BG = new RegExp(["!{1,3}[^A-Z\\s]{0,2}([A-Z]{1,2})#[^#\\n]+#", "\\+\\+([A-Z]{1,2})[!~%:^+?]?[^+\\n]+?\\+\\+", "#([A-Z]{1,2})#[^#\\n]+#[#_~=\\]\\[>-]?", "=([A-Z]{1,2})=[^=\\n]+=(?:[A-Z]{1,2}=)?", "\\^\\^([A-Z]{1,2})\\^[^^\\n]+\\^\\^", "%([A-Z]{1,2})%[^%\\n]+%", "\\{badge\\b[^{}\\n]*\\}", "#([%^+:;&@?])([A-Z]{1,2})\\7(?:\\$[^$\\n]*\\$|(?!\\7)[^\\n])+\\7", "#\\/([A-Z]{1,2})([\\/=~+^%!?#.\\-*@&$|<>_()\\[\\]{}\"1-4])(?:(?!\\10)[^\\n])+\\10", "(?<![\\w:/])(==|~~|\\/\\/|;;|!!|\\?\\?|,,|__|%%)([A-Z]{1,2})[^A-Za-z0-9\\s](?:(?!\\11)[^\\n])+\\11", "\\(\\(([A-Z]{1,2})[^A-Za-z0-9\\s](?:(?!\\)\\))[^\\n])+\\)\\)", "%\\d{1,2}%([A-Z]{1,2})%[^%\\n]+%##", "=\\+([A-Z]{1,2})\\+=[^\\n]+?=\\+[A-Z]{1,2}\\+=", "~[A-Z][A-Z0-9-]*~[^~\\n]+~(?:[A-Z][A-Z0-9-]*~)?", "#(?<gm>[^\\sA-Za-z0-9#]{1,2})[A-Z]{1,2}\\k<gm>(?:(?!\\k<gm>)[^\\n])+\\k<gm>"].join("|"), "g")
    BADGE_HEX = {"blue": "#2563eb", "sky": "#0ea5e9", "teal": "#0d9488", "green": "#16a34a", "lime": "#84cc16", "yellow": "#eab308", "orange": "#f97316", "red": "#dc2626", "pink": "#ec4899", "purple": "#9333ea", "indigo": "#4f46e5", "gray": "#64748b"}
    CHIP_HEX = {"R": "#ef4444", "O": "#f97316", "Y": "#eab308", "G": "#22c55e", "L": "#84cc16", "T": "#14b8a6", "C": "#06b6d4", "B": "#3b82f6", "I": "#6366f1", "P": "#a855f7", "K": "#ec4899", "M": "#d946ef", "W": "#94a3b8", "F": "#94a3b8", "D": "#475569"}
    CHIP_OPEN = regex("^(?:!{1,2}[#^~=+%:;?\\/-]?[A-Z]{1,2}#|\\+\\+[A-Z]{1,2}[!~%:^+?]?|#[A-Z]{1,2}#|=[A-Z]{1,2}=|\\^\\^[A-Z]{1,2}\\^|%[A-Z]{1,2}%|#[%^+:;][A-Z]{1,2}[%^+:;]|\\{badge\\b ?)", "")
    CHIP_CLOSE = regex("(?:\\+\\+|\\^\\^|#[#_~=\\]\\[>-]|[#=%}:;+^])$", "")
    # a chip is its opener (#C#), its text and its closer (#): the text gets its own span so it can be lighter than the marks around it
    # (chips that CHIP_OPEN and CHIP_CLOSE do not know by name still get their marks and their words apart: marks first, then the color letters, then the words)
    GEN_OPEN = regex("^(?:[^A-Za-z0-9\\s]+(?:\\d{1,2}[^A-Za-z0-9\\s]+)?[A-Z]{1,2}[^A-Za-z0-9\\s]?|~[A-Z][A-Z0-9-]*~)", "")
    GEN_CLOSE = regex("(?:[^A-Za-z0-9\\s]+(?:[A-Z]{1,2}[^A-Za-z0-9\\s]*)?|~[A-Z][A-Z0-9-]*~)$", "")
    def chipHtml(c):
        sh = shapeParts(c)
        o = sh.op if sh else ((CHIP_OPEN.exec(c) or GEN_OPEN.exec(c)) or [""])[0]
        rest = c.slice(o.length)
        cl = sh.cl if sh else ((CHIP_CLOSE.exec(rest) or GEN_CLOSE.exec(rest)) or [""])[0]
        mid = rest.slice(0, rest.length - cl.length)
        return ((((("<span class=\"o\">" + escH(o)) + "</span><span class=\"t\">") + escH(mid).replace(regex("\\$\\$[^$\\n]+\\$\\$|\\$[^$\\n]+\\$", "g"), "<span class=\"mm\">$&</span>")) + "</span><span class=\"o\">") + escH(cl)) + "</span>"
    def chipLines(text):
        fence = False
        def _cbhj2e_13(line):
            if regex("^\\s*```", "").test(line):
                fence = not fence
                return escH(line)
            if fence:
                return escH(line)
            out = ""
            last = 0
            let m
            CHIP_BG.lastIndex = 0
            js(r"""while ((m = CHIP_BG.exec(line))) {
                const letter = m[1] || m[2] || m[3] || m[4] || m[5] || m[6] || m[8] || m[9] || m[12] || m[13] || m[14] || m[15] || ((/^[^A-Za-z]*([A-Z])/.exec(m[0]) || [])[1]) || '', isBadge = /^\{badge/.test(m[0]);
                // (what color a chip or badge really gets is decided by CSS: one color for all, or its own when the chip-colors setting is on)
                const hex = isBadge ? (BADGE_HEX[((m[0].match(/\|\s*([a-z]+|#[0-9a-f]{3,6})\s*(?=\||\})/i) || [])[1] || '').toLowerCase()] || (/^#/.test((m[0].match(/\|\s*(#[0-9a-f]{3,6})/i) || [])[1] || '') ? m[0].match(/\|\s*(#[0-9a-f]{3,6})/i)[1] : '')) : (CHIP_HEX[letter.charAt(0)] || '');
                out += escH(line.slice(last, m.index)) + '<mark data-k="' + (isBadge ? 'badge' : 'chip') + '"' + (hex ? ' style="--chipc:' + hex + '"' : '') + '>' + chipHtml(m[0]) + '</mark>';
                last = m.index + m[0].length;
                if (m[0].length === 0) CHIP_BG.lastIndex++;
            }""")
            return out + escH(line.slice(last))
        return String(text).split("\n").map(_cbhj2e_13)
    PH = regex("⟪…[^⟫\\n]*⟫", "")
    def hlLines(text):
        fence = False
        def _cbhj2e_14(line):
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
                def _cbhj2e_15(c, i, a):
                    return hlInline(c)
                return line.split("|").map(_cbhj2e_15).join(sp("m-k", "|"))
            return hlInline(line)
        return String(text).split("\n").map(_cbhj2e_14)
    def highlight(text):
        return hlLines(text).join("\n")
    # the colored copy sits under the box (whose own letters are see-through); the box grows with its text so both always line up
    hlPre = None
    bgPre = None
    fgPre = None
    gutter = None
    folds = {}
    nextFold = 1
    # ---------- folding: images and skills with long data, and code or math blocks, fold up from a little arrow on their first line ----------
    # (a folded part is swapped for a short ⟪…note #n⟫ mark in the box; the real text is kept and put back whenever the page is read)
    PH_G = regex("⟪…[^⟫\\n]*#(\\d+)⟫", "g")
    def expand(v):
        t = String(v)
        cfor let k = 0; k < 6; k += 1:
            def _cbhj2e_16(all, id):
                return folds[id] if (folds[id] != undefined) else all
            const n = t.replace(PH_G, _cbhj2e_16)
            if n == t:
                break
            t = n
        return t
    def _cbhj2e_17():
        return expand(src.value) if src else ""
    fullText = _cbhj2e_17
    OPEN_FENCE = regex("^(\\s*```\\S*|@@[a-z]+(?:=\"(?:[^\"\\\\]|\\\\.)*\")?=```)\\s*$", "")
    IMG = regex("^(\\s*!\\[[^\\]\\n]*\\]\\()([^)\\n]{40,})(\\).*)$", "")
    SKILL = regex("^(@@[a-z]+=\")((?:[^\"\\\\]|\\\\.){40,})(\")\\s*$", "")
    IMG_F = regex("^\\s*!\\[[^\\]\\n]*\\]\\(⟪…[^⟫\\n]*⟫\\)", "")
    SKILL_F = regex("^@@[a-z]+=\"⟪…[^⟫\\n]*⟫\"\\s*$", "")
    WHOLE_F = regex("^\\s*⟪…[^⟫\\n]*⟫\\s*$", "")
    def foldInfo(lines):
        out = []
        cfor let i = 0; i < lines.length; i += 1:
            const l = lines[i]
            if OPEN_FENCE.test(l) or regex("^\\s*\\$\\$\\s*$", "").test(l):
                const dollar = regex("^\\s*\\$\\$\\s*$", "").test(l)
                let j = i + 1
                while (j < lines.length) and (not (regex("^\\s*\\$\\$\\s*$", "").test(lines[j]) if dollar else regex("^\\s*```\\s*$", "").test(lines[j]))):
                    j += 1
                if (j < lines.length) and ((j - i) >= 2):
                    out.push({"i": i, "j": j, "kind": "block", "folded": (j == (i + 2)) and WHOLE_F.test(lines[i + 1])})
                    i = j
            elif IMG_F.test(l) or SKILL_F.test(l):
                out.push({"i": i, "kind": "line", "folded": True})
            elif IMG.test(l) or SKILL.test(l):
                out.push({"i": i, "kind": "line", "folded": False})
        return out
    # Folded parts are remembered (by their own text), so they are folded again whenever Source mode is opened!
    FOLD_KEY = "writeout_source_folds_v1"
    def _cbhj2e_18(t):
        h = 5381
        cfor let i = 0; i < t.length; i += 1:
            js(r"""h = ((h << 5) + h + t.charCodeAt(i)) >>> 0;""")
        return (h.toString(36) + ":") + t.length
    foldHash = _cbhj2e_18
    def foldMem():
        try:
            const a = JSON.parse(localStorage.getItem(FOLD_KEY) or "[]")
            return new Set(a if Array.isArray(a) else [])
        except Exception as e:
            return new Set()
    def foldRemember(key, on):
        m = foldMem()
        if on:
            m.delete(key)
            m.add(key)
        else:
            m.delete(key)
        try:
            localStorage.setItem(FOLD_KEY, JSON.stringify(Array.from(m).slice(-300)))
        except Exception as e:
            pass
    def _cbhj2e_19(n):
        return (Math.round(n / 1024) + " KB") if (n > 1024) else (n + " characters")
    foldSize = _cbhj2e_19
    def autoFold():
        if not src:
            return
        mem = foldMem()
        if not mem.size:
            return
        lines = src.value.split("\n")
        changed = False
        # (bottom up, so the line numbers of the parts still to fold stay right)
        def _cbhj2e_20(f):
            return not f.folded
        def _cbhj2e_21(f):
            if f.kind == "block":
                const inner = lines.slice(f.i + 1, f.j)
                if not mem.has("b" + foldHash(inner.join("\n"))):
                    return
                js(r"""const id = nextFold++;""")
                declare id
                folds[id] = inner.join("\n")
                lines.splice(f.i + 1, inner.length, ((("⟪…" + inner.length) + (" line #" if (inner.length == 1) else " lines #")) + id) + "⟫")
                changed = True
            else:
                const m = IMG.exec(lines[f.i]) or SKILL.exec(lines[f.i])
                if (not m) or (not mem.has("l" + foldHash(m[2]))):
                    return
                js(r"""const id = nextFold++;""")
                declare id
                folds[id] = m[2]
                lines[f.i] = (((((m[1] + "⟪…") + foldSize(m[2].length)) + " #") + id) + "⟫") + m[3]
                changed = True
        foldInfo(lines).filter(_cbhj2e_20).reverse().forEach(_cbhj2e_21)
        if changed:
            src.value = lines.join("\n")
            refresh()
    def toggleFold(i):
        sc0 = scroller()
        top0 = sc0.scrollTop
        def _cbhj2e_22(f):
            return f.i == i
        lines = src.value.split("\n")
        info = foldInfo(lines).find(_cbhj2e_22)
        if not info:
            return
        let caret
        if info.kind == "block":
            if info.folded:
                const id = (PH_G.exec(lines[i + 1]) or [])[1]
                PH_G.lastIndex = 0
                if folds[id] != undefined:
                    foldRemember("b" + foldHash(folds[id]), False)
                    lines[i + 1] = folds[id]
                    del folds[id]
            else:
                js(r"""const id = nextFold++;""")
                declare id
                const inner = lines.slice(i + 1, info.j)
                folds[id] = inner.join("\n")
                foldRemember("b" + foldHash(folds[id]), True)
                lines.splice(i + 1, inner.length, ((("⟪…" + inner.length) + (" line #" if (inner.length == 1) else " lines #")) + id) + "⟫")
        elif info.folded:
            def _cbhj2e_23(all, id):
                o = folds[id] if (folds[id] != undefined) else all
                if folds[id] != undefined:
                    foldRemember("l" + foldHash(folds[id]), False)
                del folds[id]
                return o
            lines[i] = lines[i].replace(PH_G, _cbhj2e_23)
        else:
            js(r"""const id = nextFold++, m = IMG.exec(lines[i]) || SKILL.exec(lines[i]);""")
            declare id, m
            folds[id] = m[2]
            foldRemember("l" + foldHash(m[2]), True)
            lines[i] = (((((m[1] + "⟪…") + ((Math.round(m[2].length / 1024) + " KB") if (m[2].length > 1024) else (m[2].length + " characters"))) + " #") + id) + "⟫") + m[3]
        caret = lines.slice(0, i).join("\n").length + (1 if i else 0)
        src.value = lines.join("\n")
        src.setSelectionRange(caret, caret)
        lastSel = [caret, caret]
        touched = True
        refresh()
        # (setting the caret and the new height can both move the page: put it back where it was)
        sc0.scrollTop = top0
        def _cbhj2e_24():
            sc0.scrollTop = top0
        requestAnimationFrame(_cbhj2e_24)
    def buildGutter():
        if (not gutter) or (not hlPre):
            return
        kids = hlPre.children
        info = foldInfo(src.value.split("\n"))
        gutter.innerHTML = ""
        def _cbhj2e_25(f):
            row = kids[f.i]
            if not row:
                return
            b = document.createElement("button")
            b.type = "button"
            b.className = "kd-fold" + (" on" if f.folded else "")
            b.textContent = "▸" if f.folded else "▾"
            b.title = "Unfold" if f.folded else ("Fold (hide) this " + ("block" if (f.kind == "block") else "long part"))
            b.style.top = row.offsetTop + "px"
            def _cbhj2e_26(e):
                e.preventDefault()
            b.addEventListener("mousedown", _cbhj2e_26)
            def _cbhj2e_27(e):
                e.preventDefault()
                toggleFold(f.i)
            b.addEventListener("click", _cbhj2e_27)
            gutter.appendChild(b)
        info.forEach(_cbhj2e_25)
    # the page area that scrolls (the box itself grows, so the area around it does the scrolling)
    def scroller():
        cfor let e = src and src.parentElement; e; e = e.parentElement:
            if regex("(auto|scroll)", "").test(getComputedStyle(e).overflowY) and (e.scrollHeight > e.clientHeight):
                return e
        return document.scrollingElement or document.documentElement
    # runs something that resizes the box without the page jumping (the box is briefly measured at its own height, which would clamp the scroll)
    def keepScroll(fn):
        sc = scroller()
        top = sc.scrollTop
        fn()
        sc.scrollTop = top
        def _cbhj2e_28():
            sc.scrollTop = top
        requestAnimationFrame(_cbhj2e_28)
    # after typing, scroll only as much as needed to keep the line you are on in view
    def caretInView():
        if (not src) or (not hlPre):
            return
        line = src.value.slice(0, src.selectionStart).split("\n").length - 1
        row = hlPre.children[line]
        if not row:
            return
        sc = scroller()
        box = {"top": 0, "bottom": window.innerHeight} if ((sc == document.scrollingElement) or (sc == document.documentElement)) else sc.getBoundingClientRect()
        top = hlPre.getBoundingClientRect().top + row.offsetTop
        bottom = top + row.offsetHeight
        if top < (box.top + 12):
            sc.scrollTop -= (box.top + 12) - top
        elif bottom > (box.bottom - 12):
            sc.scrollTop += bottom - (box.bottom - 12)
    # the colored copy sits under the box (whose own letters are see-through); the box grows with its text so both always line up
    def refresh(typing):
        if (not src) or (not hlPre):
            return
        def _cbhj2e_29():
            def _cbhj2e_30(l):
                return ("<div class=\"kd-l\">" + (l or "​")) + "</div>"
            hlPre.innerHTML = hlLines(src.value).map(_cbhj2e_30).join("")
            if bgPre:
                def _cbhj2e_31(l):
                    return ("<div class=\"kd-l\">" + (l or "​")) + "</div>"
                const cl = chipLines(src.value).map(_cbhj2e_31).join("")
                bgPre.innerHTML = cl
                if fgPre:
                    fgPre.innerHTML = cl
            src.style.height = "auto"
            src.style.height = Math.max(src.scrollHeight, 1) + "px"
            buildGutter()
        keepScroll(_cbhj2e_29)
        if typing == True:
            caretInView()
    def setSrc(v):
        folds = {}
        nextFold = 1
        ensureSrc().value = v
        refresh()
        autoFold()
    # ---------- Source ----------
    def ensureSrc():
        if src:
            return src
        src = document.createElement("textarea")
        src.className = "kd-src"
        src.spellcheck = False
        src.setAttribute("aria-label", "Page source (Keydown text)")
        wrap = document.createElement("div")
        wrap.className = "kd-srcwrap"
        hlPre = document.createElement("pre")
        hlPre.className = "kd-hl"
        hlPre.setAttribute("aria-hidden", "true")
        gutter = document.createElement("div")
        gutter.className = "kd-gutter"
        bgPre = document.createElement("pre")
        bgPre.className = "kd-hl kd-hlbg"
        bgPre.setAttribute("aria-hidden", "true")
        fgPre = document.createElement("pre")
        fgPre.className = "kd-hl kd-hlfg"
        fgPre.setAttribute("aria-hidden", "true")
        wrap.appendChild(bgPre)
        wrap.appendChild(hlPre)
        wrap.appendChild(fgPre)
        wrap.appendChild(gutter)
        wrap.appendChild(src)
        ed.parentNode.insertBefore(wrap, ed.nextSibling)
        def _cbhj2e_32():
            refresh(True)
        src.addEventListener("input", _cbhj2e_32)
        window.addEventListener("resize", refresh)
        def _cbhj2e_33(t):
            def _cbhj2e_34():
                touched = True
            src.addEventListener(t, _cbhj2e_34)
        ["pointerdown", "keydown", "focus"].forEach(_cbhj2e_33)
        # where the caret is, as the box last said (the page may move it when a ribbon button takes the focus)
        def _cbhj2e_35(t):
            def _cbhj2e_36():
                lastSel = [src.selectionStart, src.selectionEnd]
            src.addEventListener(t, _cbhj2e_36)
        ["select", "keyup", "mouseup", "input", "blur", "click"].forEach(_cbhj2e_35)
        # typing keeps the page (and its save) up to date, a moment after you stop
        def _cbhj2e_37():
            clearTimeout(srcTimer)
            def _cbhj2e_38():
                build(fullText())
            srcTimer = setTimeout(_cbhj2e_38, 700)
        src.addEventListener("input", _cbhj2e_37)
        # leaving the box (for another page tab, the ribbon...) saves what you typed right away
        def _cbhj2e_39():
            if srcTimer:
                clearTimeout(srcTimer)
                srcTimer = 0
                build(fullText())
        src.addEventListener("blur", _cbhj2e_39)
        def _cbhj2e_40(e):
            if (((e.key == "Tab") and (not e.metaKey)) and (not e.ctrlKey)) and (not e.altKey):
                # Tab puts one | at the start of each picked line (one | is one indent step), and Shift+Tab takes one away!
                e.preventDefault()
                const v = src.value
                const a = src.selectionStart
                const z = src.selectionEnd
                const from_ = v.lastIndexOf("\n", a - 1) + 1
                let to = v.indexOf("\n", (z - 1) if ((z > a) and (v.charAt(z - 1) == "\n")) else z)
                if to < 0:
                    to = v.length
                let moved = 0
                let first = 0
                def _cbhj2e_41(ln, k):
                    if not e.shiftKey:
                        if k == 0:
                            first = 1
                        moved += 1
                        return "|" + ln
                    m = regex("^[\\t|]", "").test(ln)
                    if m:
                        if k == 0:
                            first = -1
                        moved -= 1
                        return ln.slice(1)
                    return ln
                const out = v.slice(from_, to).split("\n").map(_cbhj2e_41).join("\n")
                src.setRangeText(out, from_, to, "preserve")
                const na = Math.max(from_, a + first)
                const nz = Math.max(na, z + moved)
                src.setSelectionRange(na, nz)
                src.dispatchEvent(new Event("input"))
        src.addEventListener("keydown", _cbhj2e_40)
        return src
    # ---------- things added while in Source (Skills, Insert, emoji...) are written into the text box, where the caret is ----------
    INLINE_TAGS = regex("^(SPAN|A|B|I|U|S|EM|STRONG|CODE|SUB|SUP|MARK|IMG|FONT|BR|SMALL|KBD|ABBR)$", "")
    def srcInsert(text, block):
        s = ensureSrc()
        v = s.value
        a = v.length
        z = v.length
        # (the caret stays where you left it when you click a ribbon button; before you touch the box, things go at the end)
        if touched:
            const sel = lastSel or [s.selectionStart, s.selectionEnd]
            a = Math.min(v.length, sel[0] or 0)
            z = Math.min(v.length, sel[1] or 0)
        ins = String(text)
        if block:
            if (a > 0) and (v.charAt(a - 1) != "\n"):
                ins = "\n" + ins
            if (not regex("\\n$", "").test(ins)) and (v.charAt(z) != "\n"):
                ins += "\n"
        s.setRangeText(ins, a, z, "end")
        touched = True
        lastSel = [s.selectionStart, s.selectionEnd]
        lastText = textNow()
        s.dispatchEvent(new Event("input"))
        try:
            s.scrollTop = Math.max(s.scrollTop, 0)
        except Exception as e:
            pass
    def nodeToText(node):
        if node.nodeType == 3:
            return {"text": node.nodeValue, "block": False}
        if node.nodeType != 1:
            return {"text": "", "block": False}
        w = document.createElement("div")
        w.appendChild(node.cloneNode(True))
        text = ""
        try:
            text = kdDoc.sourceOf(w).replace(regex("\\n+$", ""), "")
        except Exception as e:
            text = w.textContent or ""
        return {"text": text, "block": (not INLINE_TAGS.test(node.tagName)) or (text.indexOf("\n") != (-1))}
    # the editors' "put this at the caret" helper: in Source it types the node's Keydown text into the box instead
    def _cbhj2e_42(name):
        orig = window[name]
        if (typeof(orig)) != "function":
            return
        def _cbhj2e_43(node):
            if (mode == "source") and node:
                const t = nodeToText(node)
                if t.text:
                    srcInsert(t.text, t.block)
                    return True
            return orig.apply(this, arguments)
        window[name] = _cbhj2e_43
    ["fmtInsertNodeAtCaret"].forEach(_cbhj2e_42)
    # anything else that changes the page while Source is open (a plugin, a dialog) is added to the box the same way:
    # the new text is compared with the old, and what is new goes in at the caret
    diffTimer = 0
    def followPage():
        if ((mode != "source") or (not src)) or applying:
            return
        now = textNow()
        if now == lastText:
            return
        if fullText() == now:
            lastText = now
            return
        old = lastText
        pre = 0
        while ((pre < old.length) and (pre < now.length)) and (old.charAt(pre) == now.charAt(pre)):
            pre += 1
        suf = 0
        while ((suf < (old.length - pre)) and (suf < (now.length - pre))) and (old.charAt((old.length - 1) - suf) == now.charAt((now.length - 1) - suf)):
            suf += 1
        added = now.slice(pre, now.length - suf)
        removed = (old.length - pre) - suf
        lastText = now
        # (a different page opened, or text was replaced: show that page; plain additions go in at the caret)
        if (not added) or removed:
            setSrc(now)
            return
        srcInsert(added, regex("\\n", "").test(added) or regex("^\\s*$", "").test(old.charAt(pre - 1) or "\n"))
    # Formatting buttons in Source work on the text: Bold and Italic wrap the picked text in ** and *, the list buttons put "* " in front of the lines
    def srcRange():
        s = ensureSrc()
        v = s.value
        sel = (lastSel or [s.selectionStart, s.selectionEnd]) if touched else [v.length, v.length]
        return [Math.min(v.length, sel[0] or 0), Math.min(v.length, sel[1] or 0)]
    def srcDone(a, z):
        s = src
        s.setSelectionRange(a, z)
        touched = True
        lastSel = [a, z]
        s.dispatchEvent(new Event("input"))
    def srcWrap(mark):
        s = ensureSrc()
        r = srcRange()
        v = s.value
        picked = v.slice(r[0], r[1])
        m = mark.length
        if (((picked.length >= (2 * m)) and (picked.slice(0, m) == mark)) and (picked.slice(-m) == mark)) and (not ((mark == "*") and (picked.slice(0, 2) == "**"))):
            s.setRangeText(picked.slice(m, picked.length - m), r[0], r[1], "select")
        else:
            s.setRangeText((mark + picked) + mark, r[0], r[1], "select")
        srcDone(s.selectionStart, s.selectionEnd)
    def srcBullets():
        s = ensureSrc()
        r = srcRange()
        v = s.value
        from_ = v.lastIndexOf("\n", r[0] - 1) + 1
        to = v.indexOf("\n", r[1])
        if to < 0:
            to = v.length
        def _cbhj2e_44(l):
            return regex("^\\*\\s", "").test(l) or (not l.trim())
        lines = v.slice(from_, to).split("\n")
        all = lines.every(_cbhj2e_44)
        def _cbhj2e_45(l):
            return l if (not l.trim()) else (l.replace(regex("^\\*\\s+", ""), "") if all else (l if regex("^\\*\\s", "").test(l) else ("* " + l)))
        out = lines.map(_cbhj2e_45).join("\n")
        s.setRangeText(out, from_, to, "select")
        srcDone(s.selectionStart, s.selectionEnd)
    shimmed = False
    def installShims():
        if shimmed:
            return
        shimmed = True
        exec = document.execCommand.bind(document)
        def _cbhj2e_46(cmd):
            if mode == "source":
                if cmd == "bold":
                    srcWrap("**")
                    return True
                if cmd == "italic":
                    srcWrap("*")
                    return True
                if (cmd == "insertUnorderedList") or (cmd == "insertOrderedList"):
                    srcBullets()
                    return True
            return exec.apply(document, arguments)
        document.execCommand = _cbhj2e_46
        if window.KdBlockEditor and ((typeof(window.KdBlockEditor.toggleList)) == "function"):
            const tl = window.KdBlockEditor.toggleList
            def _cbhj2e_47():
                if mode == "source":
                    srcBullets()
                    return True
                return tl.apply(this, arguments)
            window.KdBlockEditor.toggleList = _cbhj2e_47
        # Annotate draws on the page itself, so it needs the page showing
        if window.AnnotateInk and ((typeof(window.AnnotateInk.start)) == "function"):
            const st = window.AnnotateInk.start
            def _cbhj2e_48(el, opts):
                if mode != "source":
                    return st.apply(this, arguments)
                # Source: show the page to draw on, then come back to Source, where the drawing is now an @@ink line
                set("visual")
                self = this
                back = opts.onStop if (opts and ((typeof(opts.onStop)) == "function")) else None
                def _cbhj2e_49():
                    def _cbhj2e_50():
                        if back:
                            back()
                        set("source")
                        toast("Your drawing is in the Source as @@ink!")
                    st.call(self, el, Object.assign({}, opts, {"onStop": _cbhj2e_50}))
                setTimeout(_cbhj2e_49, 60)
            window.AnnotateInk.start = _cbhj2e_48
    # ---------- View: no editing ----------
    NAV = regex("^(Arrow|Page|Home|End|Escape|Tab|F\\d+)", "")
    def blockKeys(e):
        if (mode != "view") or (not ed.contains(e.target)):
            return
        if NAV.test(e.key):
            return
        # moving
        # every browser shortcut still works here (copy, find, print, reload with Ctrl+Shift+R...): only the ones that would change the page are blocked
        if (e.metaKey or e.ctrlKey) and (not regex("^([xvzybiuke]|Enter|Backspace|Delete)$", "i").test(e.key)):
            return
        e.preventDefault()
        e.stopImmediatePropagation()
    def blockInput(e):
        if (mode == "view") and ed.contains(e.target):
            e.preventDefault()
            e.stopImmediatePropagation()
    document.addEventListener("keydown", blockKeys, True)
    def _cbhj2e_51(t):
        document.addEventListener(t, blockInput, True)
    ["beforeinput", "paste", "drop", "cut"].forEach(_cbhj2e_51)
    # ---------- switching ----------
    # Each mode remembers how far down you had scrolled: Visual and View are linked (one shared spot), Source has its own,
    # so going back to either lands where you left it, not at some random page!
    scrollAt = {"page": 0, "source": 0}
    scrollToken = 0
    def _cbhj2e_52(m):
        return "source" if (m == "source") else "page"
    grpOf = _cbhj2e_52
    def scrollBoxOf(el):
        cfor let e = el and el.parentElement; e; e = e.parentElement:
            if regex("(auto|scroll)", "").test(getComputedStyle(e).overflowY) and (e.scrollHeight > e.clientHeight):
                return e
        return document.scrollingElement or document.documentElement
    def rememberScroll(m):
        try:
            scrollAt[grpOf(m)] = scrollBoxOf(src if (m == "source") else ed).scrollTop
        except Exception as e:
            pass
    # puts the remembered spot back once the new mode is laid out (a few tries while fonts and formulas settle; scrolling yourself cancels the rest)
    def restoreScroll(m):
        js(r"""const top = scrollAt[grpOf(m)] || 0, tok = ++scrollToken;""")
        declare top, tok
        def _cbhj2e_53():
            if (tok != scrollToken) or (mode != m):
                return
            try:
                scrollBoxOf(src if (m == "source") else ed).scrollTop = top
            except Exception as e:
                pass
        go = _cbhj2e_53
        go()
        requestAnimationFrame(go)
        setTimeout(go, 120)
        setTimeout(go, 450)
    def _cbhj2e_54(t):
        def _cbhj2e_55():
            scrollToken += 1
        document.addEventListener(t, _cbhj2e_55, True)
    ["wheel", "touchstart", "pointerdown", "keydown"].forEach(_cbhj2e_54)
    busy = Promise.resolve()
    def set(m):
        if m == "view":
            m = "visual"
        # View mode was removed (it only blocked editing): old links and saved choices open Visual
        if (not regex("^(view|visual|source)$", "").test(m)) or (m == mode):
            return busy
        from_ = mode
        def _cbhj2e_56():
            clearTimeout(srcTimer)
            rememberScroll(from_)
            # leaving Source: the text becomes the page (all of it formatted)
            fromSource = build(fullText()) if ((from_ == "source") and src) else Promise.resolve()
            def _cbhj2e_57():
                mode = m
                try:
                    localStorage.setItem(KEY, m)
                except Exception as e:
                    pass
                if m == "source":
                    installShims()
                    setSrc(textNow())
                    lastText = fullText()
                    touched = False
                    lastSel = None
                    paintBar()
                    # (the box could only be measured once it showed: size it to its text now, and again when fonts arrive)
                    refresh()
                    requestAnimationFrame(refresh)
                    try:
                        if document.fonts and document.fonts.ready:
                            document.fonts.ready.then(refresh)
                    except Exception as e:
                        pass
                    def _cbhj2e_58():
                        try:
                            src.focus({"preventScroll": True})
                            src.setSelectionRange(0, 0)
                            src.scrollTop = 0
                        except Exception as e:
                            pass
                        touched = False
                        restoreScroll("source")
                    setTimeout(_cbhj2e_58, 0)
                    return
                if m == "view":
                    # read the page again from its text, so everything on it is formatted
                    def _cbhj2e_59():
                        paintBar()
                        try:
                            ed.blur()
                        except Exception as e:
                            pass
                        restoreScroll("view")
                    return build(textNow()).then(_cbhj2e_59)
                paintBar()
                restoreScroll("visual")
            return fromSource.then(_cbhj2e_57)
        def _cbhj2e_60(e):
            try:
                console.error("[Keydown] mode switch failed", e)
            except Exception as x:
                pass
            toast("Could not switch modes: " + ((e and e.message) or e))
            paintBar()
        busy = busy.then(_cbhj2e_56).catch(_cbhj2e_60)
        return busy
    # another page tab (or a file) opened while in Source or View: show that page the same way
    def _cbhj2e_61():
        if applying:
            return
        # a BitLang program starting or stopping rearranges the page by itself: rebuilding it now would end the program 120 ms after it starts
        if window.BitLang and (((performance.now() - (window.BitLang.lastChange or (-1e9))) < 600) or ed.querySelector(":scope > .bl-view")):
            return
        if mode == "view":
            clearTimeout(viewTimer)
            def _cbhj2e_62():
                if ((mode == "view") and (not applying)) and (not (window.BitLang and ed.querySelector(":scope > .bl-view"))):
                    build(textNow())
            viewTimer = setTimeout(_cbhj2e_62, 120)
    new MutationObserver(_cbhj2e_61).observe(ed, {"childList": True})
    def _cbhj2e_63():
        if ((mode == "source") and src) and (not applying):
            clearTimeout(diffTimer)
            diffTimer = setTimeout(followPage, 40)
    new MutationObserver(_cbhj2e_63).observe(ed, {"childList": True, "subtree": True, "characterData": True})
    # Code themes
    CODE_THEMES = [["monokai", "Monokai"], ["poolside", "Poolside"], ["poolside-light", "Poolside Light"], ["dracula", "Dracula"], ["solarized", "Solarized Dark"], ["nord", "Nord"]]
    THEME_KEY = "writeout_code_theme"
    def codeTheme():
        t = "poolside"
        try:
            t = localStorage.getItem(THEME_KEY) or "poolside"
        except Exception as e:
            pass
        def _cbhj2e_64(x):
            return x[0] == t
        return t if CODE_THEMES.some(_cbhj2e_64) else "poolside"
    def setCodeTheme(t):
        def _cbhj2e_65(x):
            return x[0] == t
        if not CODE_THEMES.some(_cbhj2e_65):
            t = "poolside"
        document.body.setAttribute("data-kd-code", t)
        try:
            localStorage.setItem(THEME_KEY, t)
        except Exception as e:
            pass
        try:
            if OS:
                OS.sync()
        except Exception as e:
            pass
    # "Color chips by their own color": off = every chip is one color (cyan) and every badge orange; on = each follows its own color
    CHIPCOLOR_KEY = "writeout_chip_colors"
    def chipColors():
        try:
            return localStorage.getItem(CHIPCOLOR_KEY) == "1"
        except Exception as e:
            return False
    def setChipColors(on):
        if on:
            document.body.setAttribute("data-kd-chipcolor", "")
        else:
            document.body.removeAttribute("data-kd-chipcolor")
        try:
            localStorage.setItem(CHIPCOLOR_KEY, "1" if on else "0")
        except Exception as e:
            pass
        try:
            if OS:
                OS.sync()
        except Exception as e:
            pass
    if chipColors():
        document.body.setAttribute("data-kd-chipcolor", "")
    document.body.setAttribute("data-kd-code", codeTheme())
    def _cbhj2e_66():
        return mode
    def _cbhj2e_67(text):
        def _cbhj2e_68(l):
            return ("<div class=\"kd-l\">" + (l or "​")) + "</div>"
        return hlLines(text).map(_cbhj2e_68).join("")
    window.KdModes = {"set": set, "get": _cbhj2e_66, "sourceText": textNow, "highlight": _cbhj2e_67, "themes": CODE_THEMES, "codeTheme": codeTheme, "setCodeTheme": setCodeTheme, "chipColors": chipColors, "setChipColors": setChipColors}
    paintBar()
    # the mode you used last comes back (once the page has loaded)
    def _cbhj2e_69():
        m = "visual"
        try:
            m = localStorage.getItem(KEY) or "visual"
        except Exception as e:
            pass
        if m == "view":
            m = "visual"
        if m != "visual":
            set(m)
    setTimeout(_cbhj2e_69, 900)
_cbhj2e_1()
