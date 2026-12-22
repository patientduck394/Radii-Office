# radix: js strict wrap
# Delta's New layout! A pink ribbon (Home, Graph, LaTeX, Calculator, Share, Help), a File screen for
# opening and saving workspaces, a mode switcher in the status bar and the same graphing engine,
# LaTeX renderer and calculator underneath. Delta Classic stays one click away! (The ribbon itself is office-shell.js!)
D = window.Delta
OS = window.OfficeShell
if not D or not OS:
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
def modeIs(m):
    return D.mode() == m
def goTo(m):
    D.switchMode(m)
    OS.sync()
def sync():
    return OS.sync()
def cards(items):
    return OS.bsCards(items)
def plural(n, w):
    return n + " " + w + ("s" if n != 1 else "")
def greet():
    h = Date().getHours()
    return "Good morning" if h < 12 else ("Good afternoon" if h < 18 else "Good evening")
fileInput = document.getElementById("delta-file")
def openFile():
    if fileInput:
        fileInput.click()
if fileInput:
    def on_change():
        f = fileInput.files and fileInput.files[0]
        if not f:
            return
        r = FileReader()
        def onload_2():
            if D.importWorkspaceText(String(r.result)):
                OS.toast("Opened " + f.name + "!")
            else:
                OS.toast("That is not a Delta file!")
            fileInput.value = ""
            sync()
        r.onload = onload_2
        r.readAsText(f)
    fileInput.addEventListener("change", on_change)
def saveFile():
    D.exportWorkspace()
    OS.flashSaved("Saved!")
    OS.toast("Saved workspace.delta!")
def newOne():
    def then_ok(ok):
        if ok:
            D.newWorkspace()
            sync()
            OS.toast("Fresh workspace!")
    return OS.confirm("New Workspace", "Clear the functions, the formula and the calculator?", "Start fresh", True).then(then_ok)
def copyText(text, msg):
    def done():
        return OS.toast(msg)
    if navigator.clipboard and navigator.clipboard.writeText:
        navigator.clipboard.writeText(text).then(done, done)
    else:
        done()
def exportImage(kind):
    if not D.exportGraph(kind):
        goTo("graph")
        def later():
            return D.exportGraph(kind)
        setTimeout(later, 250)
def latexMenu(list):
    def fn_2():
        def map_x(x):
            def run_2():
                goTo("latex")
                D.insertLatex(x[1])
            return {"label": x[0], "run": run_2}
        return list.map(map_x)
    return fn_2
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
def render_2(b):
    b.innerHTML = "<h1>" + greet() + "!</h1>"
    def run_3():
        OS.closeBackstage()
        goTo("graph")
    def run_4():
        OS.closeBackstage()
        goTo("latex")
    def run_5():
        OS.closeBackstage()
        goTo("calc")
    def run_6():
        OS.closeBackstage()
        openFile()
    b.appendChild(cards([{"label": "Graph", "hint": "Plot functions, sliders and lists!", "icon": "dl-graph", "run": run_3}, {"label": "LaTeX", "hint": "Type a formula, see it typeset!", "icon": "sigma", "run": run_4}, {"label": "Calculator", "hint": "Quick arithmetic with the keyboard!", "icon": "dl-calc", "run": run_5}, {"label": "Open a .delta file", "hint": "A saved Delta workspace!", "icon": "folder", "run": run_6}]))
    b.insertAdjacentHTML("beforeend", "<h2>This workspace</h2><div class=\"bb-bs-doc dl-bs-doc\"><img src=\"favicon-96.png\" alt=\"\"><div><b>" + plural(D.expressions().length, "function") + "</b><span>Saved automatically in this browser!</span></div></div>")
def render_3(b):
    b.innerHTML = "<h1>Open</h1>"
    def run_7():
        OS.closeBackstage()
        openFile()
    b.appendChild(cards([{"label": "Open a .delta file", "hint": "Bring a workspace back!", "icon": "folder", "run": run_7}]))
def render_4(b):
    b.innerHTML = "<h1>Save</h1>"
    b.appendChild(cards([{"label": "Save as .delta", "hint": "Functions, formula and graph settings!", "icon": "save", "run": saveFile}]))
def render_5(b):
    b.innerHTML = "<h1>Export</h1>"
    def run_8():
        return exportImage("png")
    def run_9():
        return exportImage("svg")
    def run_10():
        return copyText(D.latexText(), "LaTeX copied!")
    b.appendChild(cards([{"label": "Graph as PNG", "hint": "A sharp picture of the graph!", "icon": "image", "run": run_8}, {"label": "Graph as SVG", "hint": "Vector graphics for papers and slides!", "icon": "dl-graph", "run": run_9}, {"label": "Copy LaTeX", "hint": "The formula text, ready to paste!", "icon": "copy", "run": run_10}]))
backstage = [{"id": "home", "label": "Home", "icon": "home", "render": render_2}, {"id": "open", "label": "Open", "icon": "folder", "render": render_3}, {"id": "save", "label": "Save", "icon": "save", "render": render_4}, {"id": "export", "label": "Export", "icon": "export", "render": render_5}, {"id": "new", "label": "New Workspace", "icon": "newDoc", "action": newOne}]
def map_m(m):
    def run_11():
        return goTo(m.id)
    def checked_2():
        return modeIs(m.id)
    return {"big": True, "icon": m.icon, "label": m.label, "run": run_11, "checked": checked_2}
def menu_2():
    def run_12():
        return OS.setLayout("office")
    def run_13():
        return OS.setLayout("classic")
    return [{"label": "New", "checked": True, "icon": "layout", "run": run_12}, {"label": "Delta Classic", "icon": "sparkle", "run": run_13}]
def run_14():
    goTo("graph")
    D.addExpressionRow()
    sync()
def run_15():
    goTo("graph")
    D.addSliderRow(D.nextFreeLetter())
    sync()
def run_16():
    id = D.focusedId()
    if id is not null:
        def find_index_e(e):
            return e.id == id
        D.moveExpression(id, D.expressions().findIndex(find_index_e) - 1)
        sync()
    else:
        OS.toast("Click a function first!")
def run_17():
    id = D.focusedId()
    if id is not null:
        def find_index_e_2(e):
            return e.id == id
        D.moveExpression(id, D.expressions().findIndex(find_index_e_2) + 1)
        sync()
    else:
        OS.toast("Click a function first!")
def menu_3():
    def map_x_2(x):
        def run_18():
            return addFunction(x[1])
        return {"label": x[0] + "  (" + x[1] + ")", "run": run_18}
    return SAMPLE_FUNCS.map(map_x_2)
def run_19():
    return D.zoomGraph(0.6)
def run_20():
    return D.zoomGraph(1.6)
def run_21():
    return D.resetView()
def run_22():
    D.toggleGrid()
    sync()
def checked_3():
    return D.grid()
def run_23():
    goTo("graph")
    D.keyboard.toggle()
def checked_4():
    return D.keyboard.isOpen()
def run_24():
    return exportImage("png")
def run_25():
    return exportImage("svg")
def run_26():
    goTo("latex")
    D.insertLatex("\\frac{@}{}")
def run_27():
    goTo("latex")
    D.insertLatex("\\sqrt{@}")
def run_28():
    goTo("latex")
    D.insertLatex("\\int_{a}^{b} @\\,dx")
def run_29():
    goTo("latex")
    D.insertLatex("\\sum_{n=1}^{\\infty} @")
def run_30():
    goTo("latex")
    D.insertLatex("\\begin{pmatrix} a & b \\\\ c & d \\end{pmatrix}")
def menu_4():
    def map_x_3(x):
        def run_31():
            goTo("latex")
            D.setLatex(x[1])
            sync()
        return {"label": x[0], "run": run_31}
    return EXAMPLES.map(map_x_3)
def run_32():
    goTo("latex")
    D.keyboard.toggle()
def checked_5():
    return D.keyboard.isOpen()
def run_33():
    return copyText(D.latexText(), "LaTeX copied!")
def run_34():
    goTo("latex")
    D.setLatex("")
    sync()
def run_35():
    return goTo("calc")
def run_36():
    goTo("calc")
    D.backCalc()
    sync()
def run_37():
    goTo("calc")
    D.clearCalc()
    sync()
def run_38():
    goTo("calc")
    D.solveCalc()
    sync()
def run_39():
    return copyText(D.calc(), "Result copied!")
def run_40():
    return exportImage("png")
def run_41():
    return exportImage("svg")
def run_42():
    return OS.dialog("Delta tips", "<p class=\"os-dlg-text\">In Graph, write <b>y = x^2</b> or just <b>sin(x)</b>! Type <b>a = 1</b> to get a slider, <b>A = [(0,0),(1,0),(1,1)]</b> for a list of points and <b>polygon(A)</b> to draw it. In LaTeX, type a formula and watch it typeset. The calculator works with your keyboard too!</p>", [{"label": "Got it!", "primary": True, "value": True}])
tabs = [{"id": "home", "label": "Home", "groups": [{"label": "Workspace", "items": MODES.map(map_m)}, {"label": "File", "items": [{"big": True, "icon": "newDoc", "label": "New", "run": newOne}, {"big": True, "icon": "folder", "label": "Open", "run": openFile}, {"big": True, "icon": "save", "label": "Save", "run": saveFile}]}, {"label": "Layout", "items": [{"big": True, "icon": "layout", "label": "Layout", "menu": menu_2}]}]}, {"id": "graph", "label": "Graph", "groups": [{"label": "Functions", "items": [{"big": True, "icon": "plus", "label": "Add\nFunction", "run": run_14}, {"big": True, "icon": "dl-slider", "label": "Add\nSlider", "title": "Adds a number you can drag, like a = 1", "run": run_15}, {"big": True, "icon": "arrowUp", "label": "Move\nUp", "title": "Move the selected function up: the top function is drawn on top!", "run": run_16}, {"big": True, "icon": "arrowDown", "label": "Move\nDown", "title": "Move the selected function down", "run": run_17}, {"big": True, "icon": "dl-graph", "label": "Samples", "menu": menu_3}]}, {"label": "View", "items": [{"big": True, "icon": "zoom", "label": "Zoom\nIn", "run": run_19}, {"big": True, "icon": "zoomOut", "label": "Zoom\nOut", "run": run_20}, {"big": True, "icon": "reset", "label": "Reset\nView", "run": run_21}, {"big": True, "icon": "dl-grid", "label": "Grid", "run": run_22, "checked": checked_3}, {"big": True, "icon": "keyboard", "label": "Keyboard", "title": "Symbol keyboard", "run": run_23, "checked": checked_4}]}, {"label": "Export", "items": [{"big": True, "icon": "image", "label": "PNG", "title": "Save the graph as a picture", "run": run_24}, {"big": True, "icon": "dl-graph", "label": "SVG", "title": "Save the graph as vector art", "run": run_25}]}]}, {"id": "latex", "label": "LaTeX", "groups": [{"label": "Insert", "items": [{"big": True, "icon": "dl-fraction", "label": "Fraction", "run": run_26}, {"big": True, "icon": "dl-root", "label": "Root", "run": run_27}, {"big": True, "icon": "dl-integral", "label": "Integral", "run": run_28}, {"big": True, "icon": "sigma", "label": "Sum", "run": run_29}, {"big": True, "icon": "dl-matrix", "label": "Matrix", "run": run_30}, {"big": True, "icon": "dl-pi", "label": "Greek", "menu": latexMenu(GREEK)}]}, {"label": "Formula", "items": [{"big": True, "icon": "sparkle", "label": "Examples", "menu": menu_4}, {"big": True, "icon": "keyboard", "label": "Keyboard", "title": "Symbol keyboard", "run": run_32, "checked": checked_5}, {"big": True, "icon": "copy", "label": "Copy\nLaTeX", "run": run_33}, {"big": True, "icon": "trash", "label": "Clear", "run": run_34}]}]}, {"id": "calc", "label": "Calculator", "groups": [{"label": "Keys", "items": [{"big": True, "icon": "dl-calc", "label": "Open", "run": run_35}, {"big": True, "icon": "dl-backspace", "label": "Backspace", "run": run_36}, {"big": True, "icon": "x", "label": "Clear", "run": run_37}, {"big": True, "icon": "check", "label": "Equals", "run": run_38}]}, {"label": "Result", "items": [{"big": True, "icon": "copy", "label": "Copy\nResult", "run": run_39}]}]}, {"id": "share", "label": "Share", "groups": [{"label": "File", "items": [{"big": True, "icon": "save", "label": "Save\n.delta", "run": saveFile}, {"big": True, "icon": "folder", "label": "Open\n.delta", "run": openFile}]}, {"label": "Export", "items": [{"big": True, "icon": "image", "label": "Graph\nPNG", "run": run_40}, {"big": True, "icon": "dl-graph", "label": "Graph\nSVG", "run": run_41}]}]}, {"id": "help", "label": "Help", "groups": [{"label": "Tips", "items": [{"big": True, "icon": "help", "label": "Quick\nTips", "run": run_42}]}]}]
def statusFor():
    if modeIs("graph"):
        def keep_e(e):
            return e.fn
        n = D.expressions().filter(keep_e).length
        return ["<b>" + n + "</b> " + ("function" if n == 1 else "functions"), "Graph"]
    if modeIs("latex"):
        return ["<b>" + D.latexText().length + "</b> characters", "LaTeX"]
    if modeIs("calc"):
        return ["<b>" + OS.esc(D.calc()) + "</b>", "Calculator"]
    return ["Delta", "Pick a mode!"]
def editor_2():
    return None
def title_2():
    return "My Workspace"
def on_layout():
    def later_2():
        if D.mode() == "graph":
            D.renderGraph()
    return setTimeout(later_2, 120)
def run_43():
    return goTo("graph")
def run_44():
    return goTo("latex")
def map_m_2(m):
    def run_45():
        return goTo(m.id)
    def active_2():
        return modeIs(m.id)
    return {"icon": m.icon, "title": m.label, "run": run_45, "active": active_2}
def search_extra(q):
    def keep_e_2(e):
        return (e.fn or "").toLowerCase().includes(q)
    def map_e(e):
        def run_46():
            return goTo("graph")
        return {"label": "Function \"" + e.fn + "\"", "icon": "dl-graph", "where": "Graph", "it": {"run": run_46}}
    return D.expressions().filter(keep_e_2).slice(0, 6).map(map_e)
OS.init({"app": "Delta", "officeName": "Delta", "kind": "word", "key": "delta", "icon": "favicon-96.png", "officeHint": "A pink ribbon with Graph, LaTeX and Calculator tabs, a File screen and a status bar!", "classicHint": "The original Delta: pink glass sidebar and gel buttons!", "classicToast": "Delta Classic: pink glass and gel!", "nova": True, "theme": {"accent": "#ee0058", "accent-d": "#bf0047", "accent-l": "#ffe0ea", "title": "#e00054", "gel1": "#ff6f9f", "gel2": "#ee0058", "gel-border": "#ff9fbf", "gel-glow": "rgba(238, 0, 88, 0.45)", "glow": "rgba(255, 224, 234, 0.9)", "thumb-bg": "#3a0016"}, "editor": editor_2, "title": title_2, "onLayout": on_layout, "qat": [{"icon": "save", "title": "Save .delta", "run": saveFile}, {"icon": "dl-graph", "title": "Graph", "run": run_43}, {"icon": "sigma", "title": "LaTeX", "run": run_44}], "tabs": tabs, "backstage": backstage, "status": statusFor, "views": MODES.map(map_m_2), "searchExtra": search_extra})
# The Classic sidebar's Layout button opens this
def layout_dialog():
    box = document.createElement("div")
    box.innerHTML = "<p class=\"os-dlg-text\">Pick a layout! Your workspace stays exactly the same!</p>"
    box.appendChild(OS.layoutCards())
    OS.dialog("Layout: New or Delta Classic", box, [{"label": "Done", "primary": True, "value": True}], {"cls": "dl-layout-dlg"})
    setTimeout(OS.syncLayoutCards, 0)
D.layoutDialog = layout_dialog
# The graph needs a redraw once the window's size is known
def later_3():
    if D.mode() == "graph":
        D.renderGraph()
setTimeout(later_3, 200)
