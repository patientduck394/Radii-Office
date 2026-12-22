# radix: js wrap
# Delta's symbol keyboard! In Graph it types into the equation box you last clicked (numbers, powers, roots,
# pi, functions, lists), and in LaTeX it inserts commands at the cursor (math, Greek letters, logic and sets).
# Pressing a key never steals focus from the box you are typing in!
js("'use strict'")
D = window.Delta
kb = document.getElementById("dl-kb")
if (not D) or (not kb):
    return
ICON = {"left": "<svg viewBox=\"0 0 24 24\"><path d=\"M15 6l-6 6 6 6\"/></svg>", "right": "<svg viewBox=\"0 0 24 24\"><path d=\"M9 6l6 6-6 6\"/></svg>", "back": "<svg viewBox=\"0 0 24 24\"><path d=\"M21 5H9l-6 7 6 7h12z\"/><path d=\"M13 9.5l5 5M18 9.5l-5 5\"/></svg>"}
# [label, action]. In Graph the action is typed into the MathQuill box: a string, or a list of strings
# and {k:'Key'} keystrokes. In LaTeX the action is the text to insert ('@' marks where the cursor goes).
key = lambda label, act, extra: Object.assign({"label": label, "act": act}, extra or {})
T = lambda txt: key(txt, txt)
# types its own label
FN = lambda name: key(name, name + "(", {"fn": True})
SEQ = lambda label, list, extra: key(label, list, extra or {})
K = lambda name: {"k": name}
GRAPH_TABS = [{"id": "num", "label": "123", "cols": 10, "keys": [T("x"), T("y"), T("a"), T("b"), T("7"), T("8"), T("9"), key("÷", "/"), T("("), T(")"), SEQ("x²", ["^", "2", K("Right")], {"tex": "x^2"}), SEQ("xⁿ", ["^"], {"tex": "x^n"}), key("√", "sqrt", {"tex": "\\sqrt{x}"}), key("π", "pi", {"tex": "\\pi"}), T("e"), T("4"), T("5"), T("6"), key("×", "*"), key("|x|", "|"), T("["), T("]"), T("{"), T("}"), T(","), T("1"), T("2"), T("3"), key("−", "-"), T("="), key(ICON.left, [K("Left")], {"html": True, "title": "Move left"}), key(ICON.right, [K("Right")], {"html": True, "title": "Move right"}), key(ICON.back, [K("Backspace")], {"html": True, "title": "Delete"}), key("C", "CLEAR", {"title": "Clear this function"}), T("0"), T("."), T("+"), key("a⁄b", "/", {"tex": "\\frac{a}{b}"}), FN("polygon"), FN("abs")]}, {"id": "fn", "label": "f(x)", "cols": 8, "keys": [FN("sin"), FN("cos"), FN("tan"), FN("sec"), FN("csc"), FN("cot"), FN("sinh"), FN("cosh"), FN("arcsin"), FN("arccos"), FN("arctan"), FN("tanh"), FN("ln"), FN("log"), FN("exp"), FN("abs"), FN("floor"), FN("ceil"), FN("sign"), FN("min"), FN("max"), FN("polygon"), key(ICON.back, [K("Backspace")], {"html": True, "title": "Delete"}), key("C", "CLEAR", {"title": "Clear this function"})]}]
GREEK_LOWER = ["alpha", "beta", "gamma", "delta", "epsilon", "zeta", "eta", "theta", "iota", "kappa", "lambda", "mu", "nu", "xi", "pi", "rho", "sigma", "tau", "upsilon", "phi", "chi", "psi", "omega"]
GREEK_UPPER = ["Gamma", "Delta", "Theta", "Lambda", "Xi", "Pi", "Sigma", "Upsilon", "Phi", "Psi", "Omega"]
tex = lambda cmd, ins: key("\\" + cmd, ins or (("\\" + cmd) + " "), {"tex": "\\" + cmd})
texOf = lambda shown, ins: key(shown, ins, {"tex": shown.replace("@", "\\square")})
LATEX_TABS = [{"id": "math", "label": "Math", "cols": 10, "keys": [texOf("\\frac{@}{\\square}", "\\frac{@}{}"), texOf("\\sqrt{@}", "\\sqrt{@}"), texOf("x^{@}", "^{@}"), texOf("x_{@}", "_{@}"), texOf("\\sum_{n}^{@}", "\\sum_{n=1}^{@}"), texOf("\\int_a^b", "\\int_{a}^{b} @\\,dx"), texOf("\\lim_{x\\to a}", "\\lim_{x \\to a} @"), texOf("\\prod", "\\prod_{n=1}^{@}"), tex("infty"), tex("partial"), tex("nabla"), tex("pm"), tex("times"), tex("div"), tex("cdot"), tex("le"), tex("ge"), tex("ne"), tex("approx"), tex("equiv"), tex("to"), tex("Rightarrow"), tex("Leftrightarrow"), tex("mapsto"), tex("degree", "^\\circ "), texOf("\\vec{@}", "\\vec{@}"), texOf("\\hat{@}", "\\hat{@}"), texOf("\\bar{@}", "\\bar{@}"), texOf("\\dot{@}", "\\dot{@}"), texOf("|@|", "\\left| @ \\right|"), texOf("(@)", "\\left( @ \\right)"), texOf("[@]", "\\left[ @ \\right]"), texOf("\\{@\\}", "\\left\\{ @ \\right\\}"), texOf("\\langle @\\rangle", "\\langle @ \\rangle"), key("M", "\\begin{pmatrix} a & b \\\\ c & d \\end{pmatrix}", {"tex": "\\begin{pmatrix}a&b\\\\c&d\\end{pmatrix}"}), texOf("\\sin", "\\sin "), texOf("\\cos", "\\cos "), texOf("\\ln", "\\ln "), texOf("\\log", "\\log "), texOf("\\exp", "\\exp ")]}, {"id": "greek", "label": "αβγ", "cols": 12, "keys": GREEK_LOWER.map(lambda g: tex(g)).concat(GREEK_UPPER.map(lambda g: tex(g)), [tex("hbar"), tex("ell"), tex("varepsilon"), tex("varphi")])}, {"id": "logic", "label": "Sets", "cols": 10, "keys": [tex("in"), tex("notin"), tex("subset"), tex("subseteq"), tex("supset"), tex("cup"), tex("cap"), tex("emptyset"), tex("setminus"), tex("forall"), tex("exists"), tex("nexists"), tex("neg"), tex("land"), tex("lor"), tex("implies"), tex("iff"), tex("therefore"), tex("because"), tex("top"), texOf("\\mathbb{R}", "\\mathbb{R}"), texOf("\\mathbb{N}", "\\mathbb{N}"), texOf("\\mathbb{Z}", "\\mathbb{Z}"), texOf("\\mathbb{Q}", "\\mathbb{Q}"), texOf("\\mathbb{C}", "\\mathbb{C}"), tex("perp"), tex("parallel"), tex("angle"), tex("triangle"), tex("propto"), tex("sim"), tex("cong"), tex("oplus"), tex("otimes"), tex("ldots")]}]
open = False
tab = {"graph": "num", "latex": "math"}
try:
    open = localStorage.getItem("delta_keyboard") == "1"
except Exception as e:
    pass
mode = lambda: D.mode()
tabsFor = lambda: LATEX_TABS if (mode() == "latex") else GRAPH_TABS
keyboardMode = lambda: (mode() == "graph") or (mode() == "latex")
# The equation box keys go into: the one you last clicked, or else the last function in the list
def targetField():
    id = D.focusedId()
    rows = D.expressions()
    chosen = rows.find(lambda e: e.id == id) or rows[rows.length - 1]
    return {"id": chosen.id, "mf": mathFields[chosen.id]} if chosen else None
def press(def_):
    if mode() == "latex":
        D.insertLatex(def_.act)
        return
    t = targetField()
    if (not t) or (not t.mf):
        return
    if def_.act == "CLEAR":
        t.mf.latex("")
        window.updateExpression(t.id, "", "")
        t.mf.focus()
        return
    @arrow
    def _cbfw6m_1(p):
        if (typeof(p)) == "string":
            t.mf.typedText(p)
        else:
            t.mf.keystroke(p.k)
    (def_.act if Array.isArray(def_.act) else [def_.act]).forEach(_cbfw6m_1)
    t.mf.focus()
def label(def_):
    if def_.html:
        return def_.label
    if def_.tex and window.katex:
        try:
            return window.katex.renderToString(def_.tex, {"throwOnError": False})
        except Exception as e:
            # plain text below
            pass
    return None
def build():
    tabs = tabsFor()
    cur = tabs.find(lambda t: t.id == tab[mode()]) or tabs[0]
    kb.innerHTML = ""
    head = document.createElement("div")
    head.className = "dl-kb-head"
    @arrow
    def _cbfw6m_2(t):
        b = document.createElement("button")
        b.type = "button"
        b.className = "dl-kb-tab" + (" active" if (t == cur) else "")
        b.textContent = t.label
        @arrow
        def _cbfw6m_3():
            tab[mode()] = t.id
            build()
        b.addEventListener("click", _cbfw6m_3)
        head.appendChild(b)
    tabs.forEach(_cbfw6m_2)
    hint = document.createElement("span")
    hint.className = "dl-kb-hint"
    hint.textContent = "Inserts at the cursor" if (mode() == "latex") else "Types into the selected function"
    head.appendChild(hint)
    close = document.createElement("button")
    close.type = "button"
    close.className = "dl-kb-close"
    close.title = "Hide the keyboard"
    close.innerHTML = "<svg viewBox=\"0 0 24 24\"><path d=\"M6 6l12 12M18 6L6 18\"/></svg>"
    close.addEventListener("click", lambda: api.show(False))
    head.appendChild(close)
    kb.appendChild(head)
    grid = document.createElement("div")
    grid.className = "dl-kb-grid" + (" dl-kb-tex" if (mode() == "latex") else "")
    grid.style.setProperty("--cols", cur.cols)
    @arrow
    def _cbfw6m_4(def_):
        b = document.createElement("button")
        b.type = "button"
        b.className = "dl-key" + (" dl-key-fn" if def_.fn else "")
        if def_.title:
            b.title = def_.title
        b.dataset.key = (def_.title or "") if def_.html else def_.label
        html = label(def_)
        if html is not null:
            b.innerHTML = html
        else:
            b.textContent = def_.label
        b.addEventListener("click", lambda: press(def_))
        grid.appendChild(b)
    cur.keys.forEach(_cbfw6m_4)
    kb.appendChild(grid)
# The keyboard lives under the graph or the formula, whichever mode is open
def place():
    want = document.querySelector("#panel-latex .panel-card") if (mode() == "latex") else (document.querySelector("#panel-graph .panel-card") if (mode() == "graph") else None)
    show = open and (not (not want))
    kb.hidden = not show
    document.body.classList.toggle("dl-kb-on", show)
    if not want:
        return
    if kb.parentNode != want:
        want.appendChild(kb)
    if show:
        build()
    document.querySelectorAll(".dl-kb-toggle").forEach(lambda b: b.classList.toggle("active", show))
# Keys must not take focus away from the box being typed in
@arrow
def _cbfw6m_5(ev):
    if ev.target.closest("button"):
        ev.preventDefault()
kb.addEventListener("pointerdown", _cbfw6m_5)
@arrow
def _cbfw6m_6(ev):
    if ev.target.closest("button"):
        ev.preventDefault()
kb.addEventListener("mousedown", _cbfw6m_6)
document.querySelectorAll(".dl-kb-toggle").forEach(lambda b: b.addEventListener("click", lambda: api.toggle()))
def _cbfw6m_7(v):
    open = not (not v)
    try:
        localStorage.setItem("delta_keyboard", "1" if open else "0")
    except Exception as e:
        pass
    place()
    if window.OfficeShell:
        OfficeShell.sync()
    # the graph got shorter or taller: redraw it to fit
    if mode() == "graph":
        setTimeout(lambda: D.renderGraph(), 30)
def _cbfw6m_8():
    if not keyboardMode():
        D.switchMode("graph")
    api.show(not open)
api = {"isOpen": lambda: open and keyboardMode(), "show": _cbfw6m_7, "toggle": _cbfw6m_8, "place": place}
D.keyboard = api
# follow mode changes
origSwitch = window.switchMode
def _cbfw6m_9(m):
    origSwitch(m)
    place()
window.switchMode = _cbfw6m_9
D.switchMode = window.switchMode
place()
