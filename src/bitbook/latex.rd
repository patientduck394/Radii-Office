# radix: js wrap
# =====================================================================
# LaTeX math for Writeout, Bitbook and OpenDB! (Same file in each.)
# - No LaTeX needed: Insert > Equation opens a friendly box with buttons
# for fractions, powers, roots, Greek letters, ℝ ℕ ℤ, integrals and
# more (every Greek letter, Cyrillic, Hebrew, Arabic, LaTeX's own
# letterlike symbols and fonts), plus a live preview. Click, fill in, done!
# - Know LaTeX already? Type $x^2$ then Space for inline math, or
# $$...$$ then Space for a centered equation.
# - Double-click an equation to edit it in the same box.
# Equations are protected chips that remember their LaTeX (data-tex), so
# they save, export and reopen like any other part of the document!
# Drawn by KaTeX.
# =====================================================================
js("'use strict'")
style = document.createElement("style")
style.textContent = (((((((((((((((((((".kd-math{display:inline-block;padding:0 3px;border-radius:6px;cursor:pointer;vertical-align:middle;user-select:none}" + ".kd-math:hover{background:rgba(56,189,248,.15);outline:1px dashed #38bdf8}") + ".kd-math-display{display:block;text-align:center;margin:10px 0;padding:6px 4px;overflow-x:auto}") + ".kd-math-src{color:#7c3aed;font-family:ui-monospace,Menlo,monospace}") + ".kdm-back{position:fixed;inset:0;z-index:2147483000;display:grid;place-items:center;padding:16px;background:rgba(8,30,52,.45);backdrop-filter:blur(4px)}") + ".kdm-card{width:min(640px,100%);max-height:92vh;display:flex;flex-direction:column;gap:10px;padding:16px 18px;border-radius:18px;background:linear-gradient(180deg,#f7fbff,#e6f2fc);border:1px solid #fff;box-shadow:0 24px 60px rgba(0,0,0,.35);font:14px \"Segoe UI\",system-ui,sans-serif;color:#10243a;overflow:auto}") + ".kdm-head{display:flex;align-items:center;justify-content:space-between;gap:8px}.kdm-head b{font-size:17px}") + ".kdm-hint{font-size:12.5px;color:#3c5670;margin:0}") + ".kdm-seg{display:inline-flex;padding:3px;border-radius:999px;background:#dcecf9;gap:2px}") + ".kdm-seg button,.kdm-tabs button{font:700 12.5px \"Segoe UI\",system-ui,sans-serif;border:0;background:none;padding:5px 12px;border-radius:999px;cursor:pointer;color:#3c5670}") + ".kdm-seg button.on,.kdm-tabs button.on{color:#fff;background:linear-gradient(180deg,#8fd0ff,#1e8fe0 55%,#0b66b5)}") + ".kdm-tabs{display:flex;flex-wrap:wrap;gap:4px}") + ".kdm-pad{display:grid;grid-template-columns:repeat(auto-fill,minmax(54px,1fr));gap:6px;max-height:232px;overflow-y:auto;padding:2px 4px 2px 0;align-content:start}") + ".kdm-pad button{min-height:42px;border-radius:10px;border:1px solid #b9d5ec;background:linear-gradient(180deg,#fff,#eaf4fc);cursor:pointer;font-size:15px;color:#10243a;box-shadow:inset 0 1px 0 #fff}") + ".kdm-pad button:hover{border-color:#1e8fe0;background:#fff}") + ".kdm-tex{width:100%;box-sizing:border-box;min-height:58px;resize:vertical;font:14px ui-monospace,Menlo,monospace;padding:8px 10px;border-radius:10px;border:1px solid #9cc9ec;background:#fff;color:#10243a}") + ".kdm-prev{min-height:64px;display:grid;place-items:center;padding:10px;border-radius:12px;background:#fff;border:1px dashed #9cc9ec;overflow-x:auto;font-size:18px}") + ".kdm-prev .kdm-empty{color:#7a93aa;font-size:13px}") + ".kdm-foot{display:flex;justify-content:flex-end;gap:8px}") + ".kdm-foot button{font:700 13.5px \"Segoe UI\",system-ui,sans-serif;padding:8px 18px;border-radius:999px;cursor:pointer;border:1px solid #b9d5ec;background:linear-gradient(180deg,#fff,#e8f3fc);color:#10243a}") + ".kdm-foot .go{color:#fff;border-color:#0b5a99;background:linear-gradient(180deg,#8fd0ff,#1e8fe0 50%,#0b66b5)}"
document.head.appendChild(style)
def esc(s):
    def _cbr9q2_1(c):
        return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c]
    return String(s).replace(regex("[&<>\"]", "g"), _cbr9q2_1)
# KaTeX HTML for some LaTeX (or the source itself until KaTeX has loaded)!
def mathHTML(tex, display):
    if window.katex:
        try:
            return window.katex.renderToString(tex, {"displayMode": not (not display), "throwOnError": False, "output": "html"})
        except Exception as e:
            # show the source below
            pass
    return ("<code class=\"kd-math-src\">" + esc((("$$" if display else "$") + tex) + ("$$" if display else "$"))) + "</code>"
def paint(el):
    el.innerHTML = mathHTML(el.getAttribute("data-tex") or "", el.getAttribute("data-display") == "1")
def makeMath(tex, display):
    el = document.createElement("div" if display else "span")
    el.className = "kd-math" + (" kd-math-display" if display else "")
    el.setAttribute("contenteditable", "false")
    el.setAttribute("data-tex", tex)
    el.setAttribute("data-display", "1" if display else "0")
    el.setAttribute("title", "Double-click to edit this equation!")
    paint(el)
    return el
def changed():
    try:
        if (typeof(autoSaveCanvasContent)) == "function":
            autoSaveCanvasContent()
    except Exception as e:
        pass
    try:
        document.dispatchEvent(new CustomEvent("kd-math-changed"))
    except Exception as e:
        pass
def sound(f, d):
    try:
        if (typeof(playAeroClickSound)) == "function":
            playAeroClickSound(f, d)
    except Exception as e:
        pass
# ---------- The equation box: buttons for everything, so no LaTeX is needed ----------
# Every Greek letter: lowercase, uppercase and the variant forms mathematicians use!
def _cbr9q2_2(n):
    return ["\\" + n, ("\\" + n) + " ", n]
GREEK = ["alpha", "beta", "gamma", "delta", "epsilon", "varepsilon", "zeta", "eta", "theta", "vartheta", "iota", "kappa", "varkappa", "lambda", "mu", "nu", "xi", "omicron", "pi", "varpi", "rho", "varrho", "sigma", "varsigma", "tau", "upsilon", "phi", "varphi", "chi", "psi", "omega", "digamma", "Alpha", "Beta", "Gamma", "Delta", "Epsilon", "Zeta", "Eta", "Theta", "Iota", "Kappa", "Lambda", "Mu", "Nu", "Xi", "Omicron", "Pi", "Rho", "Sigma", "Tau", "Upsilon", "Phi", "Chi", "Psi", "Omega"].map(_cbr9q2_2)
# Whole alphabets from Unicode ranges, so no letter is missed! (Written as \text{…} so any font can draw them.)
def alphabet(ranges):
    out = []
    def _cbr9q2_3(r):
        cfor let c = r[0]; c <= r[1]; c += 1:
            const ch = String.fromCodePoint(c)
            if not regex("\\p{L}|\\p{N}", "u").test(ch):
                continue
            out.push([("\\text{" + ch) + "}", ("\\text{" + ch) + "}", "U+" + c.toString(16).toUpperCase().padStart(4, "0")])
    ranges.forEach(_cbr9q2_3)
    return out
# [what the button shows (LaTeX), what it writes ("|" is where the cursor lands), tooltip]
PAD = {"Basics": [["x^{2}", "^{|}", "Power (to the power of)"], ["x_{n}", "_{|}", "Subscript"], ["\\frac{a}{b}", "\\frac{|}{}", "Fraction"], ["\\sqrt{x}", "\\sqrt{|}", "Square root"], ["\\sqrt[3]{x}", "\\sqrt[3]{|}", "Cube root"], ["\\left(x\\right)", "\\left(|\\right)", "Brackets that grow"], ["\\pm", "\\pm ", "Plus or minus"], ["\\times", "\\times ", "Times"], ["\\div", "\\div ", "Divided by"], ["\\cdot", "\\cdot ", "Dot (times)"], ["\\neq", "\\neq ", "Not equal"], ["\\approx", "\\approx ", "About equal"], ["\\le", "\\le ", "Less than or equal"], ["\\ge", "\\ge ", "Greater than or equal"], ["\\infty", "\\infty ", "Infinity"], ["\\%", "\\% ", "Percent"], ["\\degree", "^{\\circ}", "Degrees"], ["|x|", "\\left|{|}\\right|", "Absolute value"]], "Fonts": [["\\mathbb{A}", "\\mathbb{|}", "Blackboard bold (select R first to make the real numbers!)"], ["\\mathfrak{A}", "\\mathfrak{|}", "Fraktur"], ["\\mathrm{A}", "\\mathrm{|}", "Roman (upright)"], ["\\mathcal{A}", "\\mathcal{|}", "Calligraphic"], ["\\mathscr{A}", "\\mathscr{|}", "Script"], ["\\text{Aa}", "\\text{|}", "Plain text"], ["\\mathbf{A}", "\\mathbf{|}", "Bold"]], "Greek": GREEK, "Cyrillic": alphabet([[0x0410, 0x0415], [0x0401, 0x0401], [0x0416, 0x042F], [0x0430, 0x0435], [0x0451, 0x0451], [0x0436, 0x044F]]), "Hebrew": [["\\aleph", "\\aleph ", "Aleph (infinite sizes)"], ["\\beth", "\\beth ", "Beth"], ["\\gimel", "\\gimel ", "Gimel"], ["\\daleth", "\\daleth ", "Daleth"]].concat(alphabet([[0x05D0, 0x05EA]])), "Arabic": alphabet([[0x0621, 0x063A], [0x0641, 0x064A]]), "Letterlike": [["\\ell", "\\ell ", "Script l (\\ell)"], ["\\hbar", "\\hbar ", "Reduced Planck constant (\\hbar)"], ["\\hslash", "\\hslash ", "h-slash (\\hslash)"], ["\\wp", "\\wp ", "Weierstrass p (\\wp)"], ["\\eth", "\\eth ", "Eth (\\eth)"], ["\\mho", "\\mho ", "Mho, the unit siemens (\\mho)"], ["\\Bbbk", "\\Bbbk ", "Blackboard k, a field (\\Bbbk)"], ["\\imath", "\\imath ", "Dotless i (\\imath)"], ["\\jmath", "\\jmath ", "Dotless j (\\jmath)"], ["\\Re", "\\Re ", "Real part (\\Re)"], ["\\Im", "\\Im ", "Imaginary part (\\Im)"], ["\\complement", "\\complement ", "Complement (\\complement)"], ["\\Finv", "\\Finv ", "Turned F (\\Finv)"], ["\\Game", "\\Game ", "Turned G (\\Game)"], ["\\partial", "\\partial ", "Partial (\\partial)"], ["\\nabla", "\\nabla ", "Nabla (\\nabla)"], ["\\backprime", "\\backprime ", "Back prime (\\backprime)"]], "Latin extras": [["\\text{\\ss}", "\\text{\\ss}", "Sharp s (\\ss)"], ["\\text{\\ae}", "\\text{\\ae}", "ae (\\ae)"], ["\\text{\\AE}", "\\text{\\AE}", "AE (\\AE)"], ["\\text{\\oe}", "\\text{\\oe}", "oe (\\oe)"], ["\\text{\\OE}", "\\text{\\OE}", "OE (\\OE)"], ["\\text{\\o}", "\\text{\\o}", "Slashed o (\\o)"], ["\\text{\\O}", "\\text{\\O}", "Slashed O (\\O)"], ["\\text{\\aa}", "\\text{\\aa}", "Ring a (\\aa)"], ["\\text{\\AA}", "\\text{\\AA}", "Ring A, angstrom (\\AA)"], ["\\text{\\i}", "\\text{\\i}", "Dotless i in text (\\i)"], ["\\text{\\j}", "\\text{\\j}", "Dotless j in text (\\j)"]], "Sets": [["\\mathbb{R}", "\\mathbb{R}", "Real numbers"], ["\\mathbb{N}", "\\mathbb{N}", "Natural numbers"], ["\\mathbb{Z}", "\\mathbb{Z}", "Integers"], ["\\mathbb{Q}", "\\mathbb{Q}", "Rational numbers"], ["\\mathbb{C}", "\\mathbb{C}", "Complex numbers"], ["\\{x\\}", "\\{|\\}", "A set"], ["\\in", "\\in ", "Is in"], ["\\notin", "\\notin ", "Is not in"], ["\\subset", "\\subset ", "Subset"], ["\\subseteq", "\\subseteq ", "Subset or equal"], ["\\cup", "\\cup ", "Union"], ["\\cap", "\\cap ", "Intersection"], ["\\emptyset", "\\emptyset ", "Empty set"], ["\\setminus", "\\setminus ", "Minus (sets)"]], "Calculus": [["\\int", "\\int ", "Integral"], ["\\int_a^b", "\\int_{|}^{} ", "Integral from a to b"], ["\\sum_{i=1}^{n}", "\\sum_{|}^{} ", "Sum"], ["\\prod", "\\prod_{|}^{} ", "Product"], ["\\lim_{x\\to a}", "\\lim_{| \\to } ", "Limit"], ["\\frac{d}{dx}", "\\frac{d}{dx}", "Derivative"], ["\\frac{\\partial}{\\partial x}", "\\frac{\\partial |}{\\partial }", "Partial derivative"], ["\\partial", "\\partial ", "Partial"], ["\\nabla", "\\nabla ", "Nabla"], ["\\to", "\\to ", "Goes to"], ["\\log", "\\log ", "Logarithm"], ["\\sin", "\\sin ", "Sine"], ["\\cos", "\\cos ", "Cosine"], ["\\tan", "\\tan ", "Tangent"]], "Logic": [["\\Rightarrow", "\\Rightarrow ", "Implies"], ["\\Leftrightarrow", "\\Leftrightarrow ", "If and only if"], ["\\rightarrow", "\\rightarrow ", "Arrow"], ["\\forall", "\\forall ", "For all"], ["\\exists", "\\exists ", "There exists"], ["\\neg", "\\neg ", "Not"], ["\\land", "\\land ", "And"], ["\\lor", "\\lor ", "Or"], ["\\therefore", "\\therefore ", "Therefore"], ["\\because", "\\because ", "Because"]], "Matrices": [["\\begin{pmatrix}a&b\\\\c&d\\end{pmatrix}", "\\begin{pmatrix} | & \\\\  & \\end{pmatrix}", "2 by 2 matrix"], ["\\begin{bmatrix}a\\\\b\\end{bmatrix}", "\\begin{bmatrix} | \\\\  \\end{bmatrix}", "Column"], ["\\begin{vmatrix}a&b\\\\c&d\\end{vmatrix}", "\\begin{vmatrix} | & \\\\  & \\end{vmatrix}", "Determinant"], ["\\begin{cases}a\\\\b\\end{cases}", "\\begin{cases} | & \\text{if } \\\\  & \\text{otherwise} \\end{cases}", "Cases"]]}
# opts: { tex, display, onDone(tex, display) }
def openBox(opts):
    back = document.createElement("div")
    back.className = "kdm-back"
    display = not (not opts.display)
    tab = "Basics"
    def _cbr9q2_4(t):
        return ((("<button type=\"button\" data-tab=\"" + t) + "\">") + t) + "</button>"
    back.innerHTML = (((((((((("<div class=\"kdm-card\" role=\"dialog\" aria-label=\"Equation\">" + "<div class=\"kdm-head\"><b>Σ Equation</b><div class=\"kdm-seg\"><button type=\"button\" data-d=\"0\">Inline</button><button type=\"button\" data-d=\"1\">Centered</button></div></div>") + "<p class=\"kdm-hint\">Click the buttons to build your math, no LaTeX needed! Or type LaTeX in the box if you know it!</p>") + "<div class=\"kdm-tabs\">") + Object.keys(PAD).map(_cbr9q2_4).join("")) + "</div>") + "<div class=\"kdm-pad\"></div>") + "<textarea class=\"kdm-tex\" spellcheck=\"false\" placeholder=\"Build it with the buttons above, or type here, like  x^2 + y^2 = r^2\"></textarea>") + "<div class=\"kdm-prev\"></div>") + "<div class=\"kdm-foot\"><button type=\"button\" class=\"no\">Cancel</button><button type=\"button\" class=\"go\">") + ("Update" if opts.tex else "Insert")) + "</button></div></div>"
    document.body.appendChild(back)
    box = back.querySelector(".kdm-tex")
    prev = back.querySelector(".kdm-prev")
    pad = back.querySelector(".kdm-pad")
    box.value = opts.tex or ""
    def preview():
        t = box.value.trim()
        prev.innerHTML = mathHTML(t, display) if t else "<span class=\"kdm-empty\">Your math shows up here!</span>"
        def _cbr9q2_5(b):
            b.classList.toggle("on", (b.getAttribute("data-d") == "1") == display)
        back.querySelectorAll("[data-d]").forEach(_cbr9q2_5)
    def drawPad():
        def _cbr9q2_6(b):
            b.classList.toggle("on", b.getAttribute("data-tab") == tab)
        back.querySelectorAll("[data-tab]").forEach(_cbr9q2_6)
        def _cbr9q2_7(k, i):
            return ((((("<button type=\"button\" data-i=\"" + i) + "\" title=\"") + esc(k[2] or k[0])) + "\">") + (mathHTML(k[0], False) if window.katex else esc(k[0]))) + "</button>"
        pad.innerHTML = PAD[tab].map(_cbr9q2_7).join("")
    def put(snippet):
        at = snippet.indexOf("|")
        text = snippet.replace("|", "")
        s = box.selectionStart
        e = box.selectionEnd
        # a selection goes inside the new piece (select "x", press Fraction: \frac{x}{})
        chosen = box.value.slice(s, e)
        filled = ((text.slice(0, at) + chosen) + text.slice(at)) if ((at >= 0) and chosen) else text
        box.setRangeText(filled, s, e, "end")
        caret = s + ((at + chosen.length) if (at >= 0) else filled.length)
        box.focus()
        box.setSelectionRange(caret, caret)
        preview()
        sound(700, 0.05)
    def close():
        back.remove()
        document.removeEventListener("keydown", onKey, True)
    def done():
        t = box.value.trim()
        close()
        if t and opts.onDone:
            opts.onDone(t, display)
    def onKey(e):
        if e.key == "Escape":
            e.stopPropagation()
            close()
        elif (e.key == "Enter") and (e.ctrlKey or e.metaKey):
            e.preventDefault()
            done()
    document.addEventListener("keydown", onKey, True)
    def _cbr9q2_8(e):
        if e.target == back:
            close()
    back.addEventListener("mousedown", _cbr9q2_8)
    def _cbr9q2_9(e):
        b = e.target.closest("[data-tab]")
        if b:
            tab = b.getAttribute("data-tab")
            drawPad()
    back.querySelector(".kdm-tabs").addEventListener("click", _cbr9q2_9)
    def _cbr9q2_10(e):
        b = e.target.closest("[data-d]")
        if b:
            display = b.getAttribute("data-d") == "1"
            preview()
    back.querySelector(".kdm-seg").addEventListener("click", _cbr9q2_10)
    def _cbr9q2_11(e):
        e.preventDefault()
    pad.addEventListener("mousedown", _cbr9q2_11)
    # keep the box's cursor where it is
    def _cbr9q2_12(e):
        b = e.target.closest("[data-i]")
        if b:
            put(PAD[tab][+b.getAttribute("data-i")][1])
    pad.addEventListener("click", _cbr9q2_12)
    box.addEventListener("input", preview)
    back.querySelector(".no").addEventListener("click", close)
    back.querySelector(".go").addEventListener("click", done)
    drawPad()
    preview()
    box.focus()
    box.setSelectionRange(box.value.length, box.value.length)
# ---------- In the document editor ----------
# Called by the typing engine on Space: "$...$" or "$$...$$" right before the caret becomes math!
def tryConvert(e, lineText, textNode, range, selection):
    m = regex("\\$\\$([^$]+)\\$\\$$", "").exec(lineText)
    display = True
    if not m:
        m = regex("(?:^|[^$\\\\\\w])\\$([^$\\s](?:[^$]*[^$\\s])?)\\$$", "").exec(lineText)
        display = False
        if not m:
            return False
    tex = m[1].trim()
    if not tex:
        return False
    # a plain price like "$5 and $6" is not math: inline math needs a letter, \ or ^_{}=+
    if (not display) and (not regex("[a-zA-Z\\\\^_{}=+<>]", "").test(tex)):
        return False
    e.preventDefault()
    # where the opening $ sits (the inline pattern may also match one character before it)
    start = m.index + (0 if (m[0][0] == "$") else 1)
    full = textNode.nodeValue
    mathEl = makeMath(tex, display)
    tail = document.createTextNode(" " + full.substring(lineText.length))
    textNode.nodeValue = full.substring(0, start)
    textNode.parentNode.insertBefore(tail, textNode.nextSibling)
    textNode.parentNode.insertBefore(mathEl, tail)
    r = document.createRange()
    r.setStart(tail, 1)
    r.collapse(True)
    selection.removeAllRanges()
    selection.addRange(r)
    sound(820, 0.1)
    changed()
    return True
saved = None
def _cbr9q2_13():
    sel = window.getSelection()
    host = document.getElementById("wysiwyg-canvas")
    if ((host and sel) and sel.rangeCount) and host.contains(sel.getRangeAt(0).startContainer):
        saved = sel.getRangeAt(0).cloneRange()
document.addEventListener("selectionchange", _cbr9q2_13)
# Insert > Equation: the equation box, then the math goes where the cursor was!
def insert(display):
    host = document.getElementById("wysiwyg-canvas")
    if not host:
        return
    where = saved.cloneRange() if (saved and host.contains(saved.startContainer)) else None
    def _cbr9q2_14(tex, disp):
        el = makeMath(tex, disp)
        r = where
        if not r:
            r = document.createRange()
            r.selectNodeContents(host)
            r.collapse(False)
        r.deleteContents()
        r.insertNode(el)
        after = document.createTextNode(" ")
        el.parentNode.insertBefore(after, el.nextSibling)
        cr = document.createRange()
        cr.setStart(after, 1)
        cr.collapse(True)
        sel = window.getSelection()
        sel.removeAllRanges()
        sel.addRange(cr)
        sound(820, 0.1)
        changed()
    openBox({"display": display, "onDone": _cbr9q2_14})
# An edited equation tells whoever is listening (a Svelte component, a Plume piece, an editor): "kd-math-edited" bubbles up
# with { tex, display, el }, and editors outside Writeout's own page also get an "input" so they save the new text!
def announce(target, tex, display):
    try:
        target.dispatchEvent(new CustomEvent("kd-math-edited", {"bubbles": True, "detail": {"tex": tex, "display": not (not display), "el": target}}))
    except Exception as e:
        pass
    own = document.getElementById("wysiwyg-canvas")
    if own and own.contains(target):
        return
    try:
        target.dispatchEvent(new Event("input", {"bubbles": True}))
    except Exception as e:
        pass
# Where each equation sits in a piece of Keydown text, in the order they are drawn (code spans and fences are skipped)!
def mathTokens(src):
    src = String("" if (src == None) else src)
    def _cbr9q2_15(m):
        return m.replace(regex("[^\\n]", "g"), " ")
    def _cbr9q2_16(m):
        return " ".repeat(m.length)
    masked = src.replace(regex("```[\\s\\S]*?```", "g"), _cbr9q2_15).replace(regex("`[^`\\n]*`", "g"), _cbr9q2_16)
    out = []
    re = regex("\\$\\$([\\s\\S]+?)\\$\\$|(^|[^\\w$])\\$(?=\\S)([^$\\n]*?\\S)\\$(?![\\w$])", "g")
    let m
    js(r"""while ((m = re.exec(masked))) {
            if (m[1] !== undefined) out.push({ start: m.index, end: m.index + m[0].length, display: true, tex: m[1].trim() });
            else out.push({ start: m.index + m[2].length, end: m.index + m[0].length, display: false, tex: m[3] });
        }""")
    return out
# The text with its Nth equation swapped for new LaTeX (the text itself when there is no such equation)!
def replaceMath(src, index, tex, display):
    src = String("" if (src == None) else src)
    t = mathTokens(src)[index]
    if not t:
        return src
    clean = String(tex).trim()
    return (src.slice(0, t.start) + ((("$$" + clean) + "$$") if display else (("$" + clean.replace(regex("\\n+", "g"), " ")) + "$"))) + src.slice(t.end)
# Double-click an equation to edit it in the same box!
def _cbr9q2_17(e):
    el = e.target.closest and e.target.closest(".kd-math")
    if not el:
        return
    e.preventDefault()
    def _cbr9q2_18(tex, disp):
        target = el
        if (el.getAttribute("data-display") == "1") != disp:
            const fresh = makeMath(tex, disp)
            el.replaceWith(fresh)
            target = fresh
        else:
            el.setAttribute("data-tex", tex)
            paint(el)
        changed()
        announce(target, tex, disp)
    openBox({"tex": el.getAttribute("data-tex") or "", "display": el.getAttribute("data-display") == "1", "onDone": _cbr9q2_18})
document.addEventListener("dblclick", _cbr9q2_17)
# Equations saved before KaTeX loaded (or pasted in) get drawn once it is ready!
def refreshAll(root):
    def _cbr9q2_19(el):
        if (not el.querySelector(".katex")) and window.katex:
            paint(el)
    (root or document).querySelectorAll(".kd-math").forEach(_cbr9q2_19)
def _cbr9q2_20():
    refreshAll()
window.addEventListener("load", _cbr9q2_20)
setTimeout(refreshAll, 1500)
window.kdMathTryConvert = tryConvert
window.kdMathInsert = insert
window.kdMathBox = openBox
window.kdMathRefresh = refreshAll
window.kdMathHTML = mathHTML
window.kdMathTokens = mathTokens
window.kdMathReplace = replaceMath
