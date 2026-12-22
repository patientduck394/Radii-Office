# radix: js wrap
# Delta's New layout! A pink ribbon (Home, Graph, LaTeX, Calculator, Share, Help), a File screen for
# opening and saving workspaces, a mode switcher in the status bar and the same graphing engine,
# LaTeX renderer and calculator underneath. Delta Classic stays one click away! (The ribbon itself is office-shell.js!)
js("'use strict'")
D = window.Delta
OS = window.OfficeShell
if (not D) or (not OS):
    return
# Delta's own line drawings
OS.icons["dl-graph"] = "<path d=\"M3 3v18h18\"/><path d=\"M6 16c3-9 6-9 8-4s4 3 6-5\"/>"
OS.icons["dl-calc"] = "<rect x=\"4\" y=\"2.5\" width=\"16\" height=\"19\" rx=\"2.5\"/><path d=\"M8 7h8M8 12h.01M12 12h.01M16 12h.01M8 16h.01M12 16h.01M16 16h.01\"/>"
OS.icons["dl-grid"] = "<rect x=\"3\" y=\"3\" width=\"18\" height=\"18\" rx=\"1.5\"/><path d=\"M9 3v18M15 3v18M3 9h18M3 15h18\"/>"
OS.icons["dl-slider"] = "<path d=\"M3 12h18\"/><circle cx=\"9\" cy=\"12\" r=\"3\" fill=\"var(--os-ribbon, #fff)\"/>"
OS.icons["dl-fraction"] = "<path d=\"M5 12h14\"/><path d=\"M10 5h4M10 19h4\"/>"
OS.icons["dl-root"] = "<path d=\"M3 13l3 -1 3 7 5-15h7\"/>"
OS.icons["dl-integral"] = "<path d=\"M14 4c-2 0-3 1-3 3l-1 10c0 2-1 3-3 3\"/>"
OS.icons["dl-matrix"] = "<path d=\"M7 4H4v16h3M17 4h3v16h-3\"/><path d=\"M9 9h.01M15 9h.01M9 15h.01M15 15h.01\"/>"
OS.icons["dl-pi"] = "<path d=\"M4 7h16M9 7v11M15 7v9c0 2 1 2 3 2\"/>"
OS.icons["dl-backspace"] = "<path d=\"M21 5H9l-6 7 6 7h12z\"/><path d=\"M13 9.5l5 5M18 9.5l-5 5\"/>"
MODES = [{"id": "home", "label": "Home", "icon": "home"}, {"id": "graph", "label": "Graph", "icon": "dl-graph"}, {"id": "latex", "label": "LaTeX", "icon": "sigma"}, {"id": "calc", "label": "Calculator", "icon": "dl-calc"}]
modeIs = lambda m: D.mode() == m
@arrow
def _cbyuyh_1(m):
    D.switchMode(m)
    OS.sync()
goTo = _cbyuyh_1
sync = lambda: OS.sync()
cards = lambda items: OS.bsCards(items)
plural = lambda n, w: ((n + " ") + w) + ("s" if (n != 1) else "")
@arrow
def _cbyuyh_2():
    h = new Date().getHours()
    return "Good morning" if (h < 12) else ("Good afternoon" if (h < 18) else "Good evening")
greet = _cbyuyh_2
fileInput = document.getElementById("delta-file")
def openFile():
    if fileInput:
        fileInput.click()
if fileInput:
    @arrow
    def _cbyuyh_3():
        f = fileInput.files and fileInput.files[0]
        if not f:
            return
        r = new FileReader()
        @arrow
        def _cbyuyh_4():
            if D.importWorkspaceText(String(r.result)):
                OS.toast(("Opened " + f.name) + "!")
            else:
                OS.toast("That is not a Delta file!")
            fileInput.value = ""
            sync()
        r.onload = _cbyuyh_4
        r.readAsText(f)
    fileInput.addEventListener("change", _cbyuyh_3)
def saveFile():
    D.exportWorkspace()
    OS.flashSaved("Saved!")
    OS.toast("Saved workspace.delta!")
@arrow
def _cbyuyh_6():
    @arrow
    def _cbyuyh_7(ok):
        if ok:
            D.newWorkspace()
            sync()
            OS.toast("Fresh workspace!")
    return OS.confirm("New Workspace", "Clear the functions, the formula and the calculator?", "Start fresh", True).then(_cbyuyh_7)
newOne = _cbyuyh_6
def copyText(text, msg):
    done = lambda: OS.toast(msg)
    if navigator.clipboard and navigator.clipboard.writeText:
        navigator.clipboard.writeText(text).then(done, done)
    else:
        done()
@arrow
def _cbyuyh_8(kind):
    if not D.exportGraph(kind):
        goTo("graph")
        setTimeout(lambda: D.exportGraph(kind), 250)
exportImage = _cbyuyh_8
@arrow
def _cbyuyh_16(list):
    @arrow
    def _cbyuyh_20():
        @arrow
        def _cbyuyh_22(x):
            @arrow
            def _cbyuyh_23():
                goTo("latex")
                D.insertLatex(x[1])
            return {"label": x[0], "run": _cbyuyh_23}
        return list.map(_cbyuyh_22)
    return _cbyuyh_20
latexMenu = _cbyuyh_16
GREEK = [["alpha", "\\alpha "], ["beta", "\\beta "], ["gamma", "\\gamma "], ["delta", "\\delta "], ["theta", "\\theta "], ["lambda", "\\lambda "], ["mu", "\\mu "], ["pi", "\\pi "], ["sigma", "\\sigma "], ["phi", "\\phi "], ["omega", "\\omega "]]
EXAMPLES = [["Quadratic formula", "x = \\frac{-b \\pm \\sqrt{b^2 - 4ac}}{2a}"], ["Euler's identity", "e^{i\\pi} + 1 = 0"], ["Gaussian integral", "\\int_{-\\infty}^{\\infty} e^{-x^2}\\,dx = \\sqrt{\\pi}"], ["Basel problem", "\\sum_{n=1}^{\\infty} \\frac{1}{n^2} = \\frac{\\pi^2}{6}"], ["Schrödinger equation", "i\\hbar \\frac{\\partial}{\\partial t}\\Psi = \\hat{H}\\Psi"]]
SAMPLE_FUNCS = [["Parabola", "y=x^2"], ["Sine wave", "y=sin(x)"], ["Cubic", "y=x^3-3x"], ["Absolute value", "y=abs(x)"], ["Circle-ish curve", "y=sqrt(9-x^2)"]]
def addFunction(text):
    goTo("graph")
    D.addExpressionRow()
    list = D.expressions()
    e = list[list.length - 1]
    e.fn = text
    e.latex = text
    window.renderExpressionRows()
    D.renderGraph()
    sync()
@arrow
def _cbyuyh_24(b):
    b.innerHTML = ("<h1>" + greet()) + "!</h1>"
    @arrow
    def _cbyuyh_25():
        OS.closeBackstage()
        goTo("graph")
    @arrow
    def _cbyuyh_26():
        OS.closeBackstage()
        goTo("latex")
    @arrow
    def _cbyuyh_27():
        OS.closeBackstage()
        goTo("calc")
    @arrow
    def _cbyuyh_28():
        OS.closeBackstage()
        openFile()
    b.appendChild(cards([{"label": "Graph", "hint": "Plot functions, sliders and lists!", "icon": "dl-graph", "run": _cbyuyh_25}, {"label": "LaTeX", "hint": "Type a formula, see it typeset!", "icon": "sigma", "run": _cbyuyh_26}, {"label": "Calculator", "hint": "Quick arithmetic with the keyboard!", "icon": "dl-calc", "run": _cbyuyh_27}, {"label": "Open a .delta file", "hint": "A saved Delta workspace!", "icon": "folder", "run": _cbyuyh_28}]))
    b.insertAdjacentHTML("beforeend", ("<h2>This workspace</h2><div class=\"bb-bs-doc dl-bs-doc\"><img src=\"favicon-96.png\" alt=\"\"><div><b>" + plural(D.expressions().length, "function")) + "</b><span>Saved automatically in this browser!</span></div></div>")
@arrow
def _cbyuyh_29(b):
    b.innerHTML = "<h1>Open</h1>"
    @arrow
    def _cbyuyh_30():
        OS.closeBackstage()
        openFile()
    b.appendChild(cards([{"label": "Open a .delta file", "hint": "Bring a workspace back!", "icon": "folder", "run": _cbyuyh_30}]))
@arrow
def _cbyuyh_31(b):
    b.innerHTML = "<h1>Save</h1>"
    b.appendChild(cards([{"label": "Save as .delta", "hint": "Functions, formula and graph settings!", "icon": "save", "run": saveFile}]))
@arrow
def _cbyuyh_32(b):
    b.innerHTML = "<h1>Export</h1>"
    b.appendChild(cards([{"label": "Graph as PNG", "hint": "A sharp picture of the graph!", "icon": "image", "run": lambda: exportImage("png")}, {"label": "Graph as SVG", "hint": "Vector graphics for papers and slides!", "icon": "dl-graph", "run": lambda: exportImage("svg")}, {"label": "Copy LaTeX", "hint": "The formula text, ready to paste!", "icon": "copy", "run": lambda: copyText(D.latexText(), "LaTeX copied!")}]))
backstage = [{"id": "home", "label": "Home", "icon": "home", "render": _cbyuyh_24}, {"id": "open", "label": "Open", "icon": "folder", "render": _cbyuyh_29}, {"id": "save", "label": "Save", "icon": "save", "render": _cbyuyh_31}, {"id": "export", "label": "Export", "icon": "export", "render": _cbyuyh_32}, {"id": "new", "label": "New Workspace", "icon": "newDoc", "action": newOne}]
@arrow
def _cbyuyh_33():
    goTo("graph")
    D.addExpressionRow()
    sync()
@arrow
def _cbyuyh_34():
    goTo("graph")
    D.addSliderRow(D.nextFreeLetter())
    sync()
@arrow
def _cbyuyh_35():
    id = D.focusedId()
    if id is not null:
        D.moveExpression(id, D.expressions().findIndex(lambda e: e.id == id) - 1)
        sync()
    else:
        OS.toast("Click a function first!")
@arrow
def _cbyuyh_36():
    id = D.focusedId()
    if id is not null:
        D.moveExpression(id, D.expressions().findIndex(lambda e: e.id == id) + 1)
        sync()
    else:
        OS.toast("Click a function first!")
@arrow
def _cbyuyh_37():
    D.toggleGrid()
    sync()
@arrow
def _cbyuyh_38():
    goTo("graph")
    D.keyboard.toggle()
@arrow
def _cbyuyh_39():
    goTo("latex")
    D.insertLatex("\\frac{@}{}")
@arrow
def _cbyuyh_40():
    goTo("latex")
    D.insertLatex("\\sqrt{@}")
@arrow
def _cbyuyh_41():
    goTo("latex")
    D.insertLatex("\\int_{a}^{b} @\\,dx")
@arrow
def _cbyuyh_42():
    goTo("latex")
    D.insertLatex("\\sum_{n=1}^{\\infty} @")
@arrow
def _cbyuyh_43():
    goTo("latex")
    D.insertLatex("\\begin{pmatrix} a & b \\\\ c & d \\end{pmatrix}")
@arrow
def _cbyuyh_47():
    @arrow
    def _cbyuyh_49(x):
        @arrow
        def _cbyuyh_50():
            goTo("latex")
            D.setLatex(x[1])
            sync()
        return {"label": x[0], "run": _cbyuyh_50}
    return EXAMPLES.map(_cbyuyh_49)
@arrow
def _cbyuyh_51():
    goTo("latex")
    D.keyboard.toggle()
@arrow
def _cbyuyh_52():
    goTo("latex")
    D.setLatex("")
    sync()
@arrow
def _cbyuyh_53():
    goTo("calc")
    D.backCalc()
    sync()
@arrow
def _cbyuyh_54():
    goTo("calc")
    D.clearCalc()
    sync()
@arrow
def _cbyuyh_55():
    goTo("calc")
    D.solveCalc()
    sync()
tabs = [{"id": "home", "label": "Home", "groups": [{"label": "Workspace", "items": MODES.map(lambda m: {"big": True, "icon": m.icon, "label": m.label, "run": lambda: goTo(m.id), "checked": lambda: modeIs(m.id)})}, {"label": "File", "items": [{"big": True, "icon": "newDoc", "label": "New", "run": newOne}, {"big": True, "icon": "folder", "label": "Open", "run": openFile}, {"big": True, "icon": "save", "label": "Save", "run": saveFile}]}, {"label": "Layout", "items": [{"big": True, "icon": "layout", "label": "Layout", "menu": lambda: [{"label": "New", "checked": True, "icon": "layout", "run": lambda: OS.setLayout("office")}, {"label": "Delta Classic", "icon": "sparkle", "run": lambda: OS.setLayout("classic")}]}]}]}, {"id": "graph", "label": "Graph", "groups": [{"label": "Functions", "items": [{"big": True, "icon": "plus", "label": "Add\nFunction", "run": _cbyuyh_33}, {"big": True, "icon": "dl-slider", "label": "Add\nSlider", "title": "Adds a number you can drag, like a = 1", "run": _cbyuyh_34}, {"big": True, "icon": "arrowUp", "label": "Move\nUp", "title": "Move the selected function up: the top function is drawn on top!", "run": _cbyuyh_35}, {"big": True, "icon": "arrowDown", "label": "Move\nDown", "title": "Move the selected function down", "run": _cbyuyh_36}, {"big": True, "icon": "dl-graph", "label": "Samples", "menu": lambda: SAMPLE_FUNCS.map(lambda x: {"label": ((x[0] + "  (") + x[1]) + ")", "run": lambda: addFunction(x[1])})}]}, {"label": "View", "items": [{"big": True, "icon": "zoom", "label": "Zoom\nIn", "run": lambda: D.zoomGraph(0.6)}, {"big": True, "icon": "zoomOut", "label": "Zoom\nOut", "run": lambda: D.zoomGraph(1.6)}, {"big": True, "icon": "reset", "label": "Reset\nView", "run": lambda: D.resetView()}, {"big": True, "icon": "dl-grid", "label": "Grid", "run": _cbyuyh_37, "checked": lambda: D.grid()}, {"big": True, "icon": "keyboard", "label": "Keyboard", "title": "Symbol keyboard", "run": _cbyuyh_38, "checked": lambda: D.keyboard.isOpen()}]}, {"label": "Export", "items": [{"big": True, "icon": "image", "label": "PNG", "title": "Save the graph as a picture", "run": lambda: exportImage("png")}, {"big": True, "icon": "dl-graph", "label": "SVG", "title": "Save the graph as vector art", "run": lambda: exportImage("svg")}]}]}, {"id": "latex", "label": "LaTeX", "groups": [{"label": "Insert", "items": [{"big": True, "icon": "dl-fraction", "label": "Fraction", "run": _cbyuyh_39}, {"big": True, "icon": "dl-root", "label": "Root", "run": _cbyuyh_40}, {"big": True, "icon": "dl-integral", "label": "Integral", "run": _cbyuyh_41}, {"big": True, "icon": "sigma", "label": "Sum", "run": _cbyuyh_42}, {"big": True, "icon": "dl-matrix", "label": "Matrix", "run": _cbyuyh_43}, {"big": True, "icon": "dl-pi", "label": "Greek", "menu": latexMenu(GREEK)}]}, {"label": "Formula", "items": [{"big": True, "icon": "sparkle", "label": "Examples", "menu": _cbyuyh_47}, {"big": True, "icon": "keyboard", "label": "Keyboard", "title": "Symbol keyboard", "run": _cbyuyh_51, "checked": lambda: D.keyboard.isOpen()}, {"big": True, "icon": "copy", "label": "Copy\nLaTeX", "run": lambda: copyText(D.latexText(), "LaTeX copied!")}, {"big": True, "icon": "trash", "label": "Clear", "run": _cbyuyh_52}]}]}, {"id": "calc", "label": "Calculator", "groups": [{"label": "Keys", "items": [{"big": True, "icon": "dl-calc", "label": "Open", "run": lambda: goTo("calc")}, {"big": True, "icon": "dl-backspace", "label": "Backspace", "run": _cbyuyh_53}, {"big": True, "icon": "x", "label": "Clear", "run": _cbyuyh_54}, {"big": True, "icon": "check", "label": "Equals", "run": _cbyuyh_55}]}, {"label": "Result", "items": [{"big": True, "icon": "copy", "label": "Copy\nResult", "run": lambda: copyText(D.calc(), "Result copied!")}]}]}, {"id": "share", "label": "Share", "groups": [{"label": "File", "items": [{"big": True, "icon": "save", "label": "Save\n.delta", "run": saveFile}, {"big": True, "icon": "folder", "label": "Open\n.delta", "run": openFile}]}, {"label": "Export", "items": [{"big": True, "icon": "image", "label": "Graph\nPNG", "run": lambda: exportImage("png")}, {"big": True, "icon": "dl-graph", "label": "Graph\nSVG", "run": lambda: exportImage("svg")}]}]}, {"id": "help", "label": "Help", "groups": [{"label": "Tips", "items": [{"big": True, "icon": "help", "label": "Quick\nTips", "run": lambda: OS.dialog("Delta tips", "<p class=\"os-dlg-text\">In Graph, write <b>y = x^2</b> or just <b>sin(x)</b>! Type <b>a = 1</b> to get a slider, <b>A = [(0,0),(1,0),(1,1)]</b> for a list of points and <b>polygon(A)</b> to draw it. In LaTeX, type a formula and watch it typeset. The calculator works with your keyboard too!</p>", [{"label": "Got it!", "primary": True, "value": True}])}]}]}]
@arrow
def _cbyuyh_56():
    if modeIs("graph"):
        const n = D.expressions().filter(lambda e: e.fn).length
        return [(("<b>" + n) + "</b> ") + ("function" if (n == 1) else "functions"), "Graph"]
    if modeIs("latex"):
        return [("<b>" + D.latexText().length) + "</b> characters", "LaTeX"]
    if modeIs("calc"):
        return [("<b>" + OS.esc(D.calc())) + "</b>", "Calculator"]
    return ["Delta", "Pick a mode!"]
statusFor = _cbyuyh_56
@arrow
def _cbyuyh_58():
    @arrow
    def _cbyuyh_59():
        if D.mode() == "graph":
            D.renderGraph()
    return setTimeout(_cbyuyh_59, 120)
OS.init({"app": "Delta", "officeName": "Delta", "kind": "word", "key": "delta", "icon": "favicon-96.png", "officeHint": "A pink ribbon with Graph, LaTeX and Calculator tabs, a File screen and a status bar!", "classicHint": "The original Delta: pink glass sidebar and gel buttons!", "classicToast": "Delta Classic: pink glass and gel!", "nova": True, "theme": {"accent": "#ee0058", "accent-d": "#bf0047", "accent-l": "#ffe0ea", "title": "#e00054", "gel1": "#ff6f9f", "gel2": "#ee0058", "gel-border": "#ff9fbf", "gel-glow": "rgba(238, 0, 88, 0.45)", "glow": "rgba(255, 224, 234, 0.9)", "thumb-bg": "#3a0016"}, "editor": lambda: None, "title": lambda: "My Workspace", "onLayout": _cbyuyh_58, "qat": [{"icon": "save", "title": "Save .delta", "run": saveFile}, {"icon": "dl-graph", "title": "Graph", "run": lambda: goTo("graph")}, {"icon": "sigma", "title": "LaTeX", "run": lambda: goTo("latex")}], "tabs": tabs, "backstage": backstage, "status": statusFor, "views": MODES.map(lambda m: {"icon": m.icon, "title": m.label, "run": lambda: goTo(m.id), "active": lambda: modeIs(m.id)}), "searchExtra": lambda q: D.expressions().filter(lambda e: (e.fn or "").toLowerCase().includes(q)).slice(0, 6).map(lambda e: {"label": ("Function \"" + e.fn) + "\"", "icon": "dl-graph", "where": "Graph", "it": {"run": lambda: goTo("graph")}})})
# The Classic sidebar's Layout button opens this
@arrow
def _cbyuyh_60():
    box = document.createElement("div")
    box.innerHTML = "<p class=\"os-dlg-text\">Pick a layout! Your workspace stays exactly the same!</p>"
    box.appendChild(OS.layoutCards())
    OS.dialog("Layout: New or Delta Classic", box, [{"label": "Done", "primary": True, "value": True}], {"cls": "dl-layout-dlg"})
    setTimeout(OS.syncLayoutCards, 0)
D.layoutDialog = _cbyuyh_60
# The graph needs a redraw once the window's size is known
@arrow
def _cbyuyh_61():
    if D.mode() == "graph":
        D.renderGraph()
setTimeout(_cbyuyh_61, 200)
