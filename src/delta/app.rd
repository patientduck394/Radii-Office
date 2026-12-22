# radix: js
# ==========================================
# STATE MANAGEMENT & COLOR PALETTE
# ==========================================
plotColors = ["#EE0058", "#0284c7", "#059669", "#d97706", "#7e22ce", "#dc2626"]
expressions = [{"id": 1, "fn": "a * x^2", "latex": "a\\cdot x^2", "color": plotColors[0], "fillEnabled": False, "fillOpacity": 0.3, "strokeWidth": 4, "strokeOpacity": 1, "lineStyle": "solid"}, {"id": 2, "fn": "sin(x)", "latex": "\\sin\\left(x\\right)", "color": plotColors[1], "fillEnabled": False, "fillOpacity": 0.3, "strokeWidth": 2, "strokeOpacity": 1, "lineStyle": "solid"}, {"id": 3, "fn": "a=1", "latex": "a=1", "color": plotColors[2], "fillEnabled": False, "fillOpacity": 0.3, "strokeWidth": 2, "strokeOpacity": 1, "lineStyle": "solid"}]
# Rebuilt from the rows on every render:
numberVars = {}
# a = 3        -> { a: 3 }
listStore = {}
# A = [(1,1)]  -> { A: { kind: 'list', items: [[1,1]], points: true } }
rowInfo = {}
# expression id -> what the row shows under it (slider, list chip, error...)
activeExprIdForStyle = None
gridOn = True
focusedExprId = None
# the row you last clicked into
currentMode = "home"
DEFAULT_LATEX = "\\int_{0}^{\\infty} x^2 e^{-x} dx = 2"
SAVE_KEY = "delta_workspace_v1"
# ==========================================
# SAVED WORKSPACE (this browser remembers your functions, formula and mode!)
# ==========================================
def workspaceData():
    latexEl = document.getElementById("latex-input")
    return {"format": "delta", "version": 1, "expressions": expressions, "latex": latexEl.value if latexEl else DEFAULT_LATEX, "grid": gridOn, "mode": currentMode}
def applyWorkspace(d):
    if not d or not Array.isArray(d.expressions) or not d.expressions.length:
        return False
    def map_e(e, i):
        return {"id": e.id if typeof(e.id) == "number" else Date.now() + i, "fn": String(e.fn or ""), "latex": String(e.latex if e.latex != undefined else e.fn or ""), "color": e.color or plotColors[i % plotColors.length], "fillEnabled": not not e.fillEnabled, "fillOpacity": +e.fillOpacity or 0.3, "strokeWidth": +e.strokeWidth or 2, "strokeOpacity": 1 if e.strokeOpacity == undefined else +e.strokeOpacity, "lineStyle": e.lineStyle if ["solid", "dashed", "dotted"].includes(e.lineStyle) else "solid", "slider": {"min": e.slider.min, "max": e.slider.max} if e.slider and typeof(e.slider.min) == "number" else undefined}
    expressions = d.expressions.map(map_e)
    gridOn = d.grid != False
    latexEl = document.getElementById("latex-input")
    if latexEl and typeof(d.latex) == "string":
        latexEl.value = d.latex
    return True
saveTimer = 0
def persist():
    clearTimeout(saveTimer)
    def later():
        try:
            localStorage.setItem(SAVE_KEY, JSON.stringify(workspaceData()))
        except Exception as e:
            pass
        if window.OfficeShell:
            OfficeShell.flashSaved and OfficeShell.flashSaved("Saved!")
    saveTimer = setTimeout(later, 350)
js(r"""(function loadSaved() {
    try {
        const raw = localStorage.getItem(SAVE_KEY);
        if (!raw) return;
        const d = JSON.parse(raw);
        if (applyWorkspace(d) || d) { /* mode is restored after the page loads */ window.__deltaMode = d.mode; window.__deltaLatex = d.latex; }
    } catch (e) {}
})();""")
# ==========================================
# NAVIGATION & MODE SWITCHER
# ==========================================
def switchMode(modeId):
    currentMode = modeId
    persist()
    if window.OfficeShell:
        OfficeShell.sync()
    def each_panel(panel):
        return panel.classList.remove("active")
    document.querySelectorAll(".view-panel").forEach(each_panel)
    def each_btn(btn):
        return btn.classList.remove("active")
    document.querySelectorAll(".nav-btn").forEach(each_btn)
    selectedPanel = document.getElementById(f"panel-{modeId}")
    if selectedPanel:
        selectedPanel.classList.add("active")
    navButtons = document.querySelectorAll(".nav-btn")
    modeIndex = ["home", "graph", "latex", "calc"].indexOf(modeId)
    if modeIndex != -1 and navButtons[modeIndex]:
        navButtons[modeIndex].classList.add("active")
    if modeId == "graph":
        setTimeout(renderGraph, 50)
    elif modeId == "latex":
        renderLaTeX()
def updateExpression(id, value, latex):
    def find_e(e):
        return e.id == id
    target = expressions.find(find_e)
    if target:
        target.fn = value
        if latex != undefined:
            target.latex = latex
        renderGraph()
def addExpressionRow():
    newId = Date.now()
    nextColor = plotColors[expressions.length % plotColors.length]
    expressions.push({"id": newId, "fn": "", "latex": "", "color": nextColor, "fillEnabled": False, "fillOpacity": 0.3, "strokeWidth": 2, "strokeOpacity": 1, "lineStyle": "solid"})
    renderExpressionRows()
    renderGraph()
    focusedExprId = newId
    # the new function is the one the symbol keyboard types into
    if mathFields[newId]:
        mathFields[newId].focus()
def removeExpressionRow(id):
    if expressions.length <= 1:
        return
    def keep_e(e):
        return e.id != id
    expressions = expressions.filter(keep_e)
    renderExpressionRows()
    renderGraph()
# ==========================================
# DEFINITIONS: NUMBERS (SLIDERS), LISTS & SETS
# ==========================================
PLAIN_NUMBER_RE = regex(r"^-?(\d+\.?\d*|\.\d+)$", "")
# "a = 3", "b = 3 + a", "A = [1,2]", "S = {0,1}" -> { name, rhs }. x and y are kept for functions.
def definitionOf(fn):
    match = (fn or "").match(regex(r"^\s*([a-zA-Z])\s*=\s*(.*)$", ""))
    if not match or match[1] == "x" or match[1] == "y":
        return None
    return {"name": match[1], "rhs": match[2].trim()}
# Split "1,(2,3),[4,5]" at top-level commas only
def splitTopLevel(str):
    parts = []
    depth = 0
    start = 0
    cfor let i = 0; i < str.length; i += 1:
        c = str[i]
        if "([{".includes(c):
            depth += 1
        elif ")]}".includes(c):
            depth -= 1
        elif c == "," and depth == 0:
            parts.push(str.slice(start, i))
            start = i + 1
    parts.push(str.slice(start))
    def map_p(p):
        return p.trim()
    return parts.map(map_p)
def evalNumber(expr, scope):
    if not expr.trim():
        raise Error("empty")
    value = functionPlot.$eval.builtIn({"fn": normalizeMathNames(expr)}, "fn", {**scope})
    if typeof(value) != "number" or not isFinite(value):
        raise Error("not a number")
    return value
# "[1,2,3]", "[(1,1),(2,1)]" or "{0,1,2}" -> { kind, items, points }
def evalCollection(rhs, scope):
    isSet = rhs[0] == "{"
    close = "}" if isSet else "]"
    if rhs[rhs.length - 1] != close:
        raise Error("Close the set with }" if isSet else "Close the list with ]")
    inner = rhs.slice(1, -1).trim()
    def map_part(part):
        point = part.match(regex(r"^\((.*)\)$", ""))
        if point:
            xy = splitTopLevel(point[1])
            if xy.length == 2:
                return [evalNumber(xy[0], scope), evalNumber(xy[1], scope)]
        return evalNumber(part, scope)
    items = (splitTopLevel(inner) if inner else []).map(map_part)
    pointCount = items.filter(Array.isArray).length
    if pointCount and pointCount != items.length:
        raise Error("Use all numbers or all points, not both")
    if isSet:
        # Sets keep each element once
        seen = Set()
        def keep_item(item):
            key = JSON.stringify(item)
            if seen.has(key):
                return False
            seen.add(key)
            return True
        items = items.filter(keep_item)
    return {"kind": "set" if isSet else "list", "items": items, "points": pointCount > 0}
def undefinedSymbol(err):
    return ((err and err.message or "").match(regex(r'symbol "([^"]+)" is undefined', "")) or [])[1]
def explainDefinitionError(err, name, defs, pendingErrors):
    sym = undefinedSymbol(err)
    if not sym:
        return err.message if err and regex(r"^Close|^Use all", "").test(err.message) else f"{name} isn't a number yet"
    if sym == name:
        return f"{name} can't be defined using itself"
    if sym == "x" or sym == "y":
        return f"{name} must be a number, so it can't use {sym}"
    def find_d(d):
        return d.name == sym
    other = defs.find(find_d)
    if not other:
        return f"{sym} is not defined"
    if regex(r"^[\[{]", "").test(other.rhs):
        return ("" + String(sym) + " is a " + String("list" if other.rhs[0] == "[" else "set") + ", not a number")
    if undefinedSymbol(pendingErrors[sym]) == name:
        return f"{name} and {sym} depend on each other"
    return f"{sym} can't be worked out yet"
# Work out every definition row, in whatever order they depend on each other
def evaluateDefinitions():
    numberVars = {}
    listStore = {}
    rowInfo = {}
    defs = []
    def each_e(e):
        def_ = definitionOf(e.fn)
        if not def_:
            return
        if not def_.rhs:
            return
        # still typing
        def any_d(d):
            return d.name == def_.name
        if defs.some(any_d):
            rowInfo[e.id] = {"kind": "error", "msg": f"{def_.name} is already defined above"}
            return
        defs.push({"expr": e, **def_})
    expressions.forEach(each_e)
    def isCollection(d):
        return regex(r"^[\[{]", "").test(d.rhs)
    def keep_d(d):
        return not isCollection(d)
    pending = defs.filter(keep_d)
    errors = {}
    progressed = True
    while pending.length and progressed:
        progressed = False
        def keep_d_2(d):
            try:
                value = evalNumber(d.rhs, numberVars)
                numberVars[d.name] = value
                rowInfo[d.expr.id] = {"kind": "number", "name": d.name, "value": value, "literal": PLAIN_NUMBER_RE.test(d.rhs)}
                progressed = True
                return False
            except Exception as err:
                errors[d.name] = err
                return True
        pending = pending.filter(keep_d_2)
    def each_d(d):
        rowInfo[d.expr.id] = {"kind": "error", "msg": explainDefinitionError(errors[d.name], d.name, defs, errors)}
    pending.forEach(each_d)
    def each_d_2(d):
        try:
            listStore[d.name] = evalCollection(d.rhs, numberVars)
            rowInfo[d.expr.id] = {"kind": "collection", "name": d.name, "coll": listStore[d.name]}
        except Exception as err:
            rowInfo[d.expr.id] = {"kind": "error", "msg": explainDefinitionError(err, d.name, defs, errors)}
    defs.filter(isCollection).forEach(each_d_2)
def formatNumber(v):
    return String(parseFloat(v.toPrecision(6)))
def formatItem(item):
    return ("(" + String(item.map(formatNumber).join(", ")) + ")") if Array.isArray(item) else formatNumber(item)
# Slider range grows to fit the value (e.g. a = 37 -> -100..100)
def sliderRangeFor(expr, value):
    range = expr.slider or (expr.slider := {"min": -10, "max": 10})
    while value > range.max:
        range.max *= 10
    while value < range.min:
        range.min *= 10
    range.min = Math.min(range.min, -range.max)
    range.max = Math.max(range.max, -range.min)
    return {**range, "step": Math.pow(10, Math.floor(Math.log10(range.max - range.min)) - 2)}
# Draw the slider / value / list chip / error under each row
def updateRowExtras():
    def each_expr(expr):
        el = document.getElementById(f"expr-extra-{expr.id}")
        if not el:
            return
        info = rowInfo[expr.id]
        kind = "none" if not info else (("slider" if info.literal else "value") if info.kind == "number" else info.kind)
        el.hidden = kind == "none"
        if kind == "slider" or kind == "value":
            range = sliderRangeFor(expr, info.value)
            if el.dataset.kind != kind:
                el.innerHTML = f"\n                    <div class=\"expr-slider-row\">\n                        <span class=\"expr-slider-bound\" data-bound=\"min\"></span>\n                        <input type=\"range\" class=\"expr-slider\" aria-label=\"{info.name} slider\">\n                        <span class=\"expr-slider-bound\" data-bound=\"max\"></span>\n                    </div>\n                    <div class=\"expr-computed\"></div>"
                const slider = el.querySelector(".expr-slider")
                def on_input():
                    return onRowSliderInput(expr.id, slider.value)
                slider.addEventListener("input", on_input)
            const slider = el.querySelector(".expr-slider")
            slider.min = range.min
            slider.max = range.max
            slider.step = range.step
            slider.disabled = kind == "value"
            if parseFloat(slider.value) != info.value:
                slider.value = info.value
            el.querySelector("[data-bound=\"min\"]").textContent = formatNumber(range.min)
            el.querySelector("[data-bound=\"max\"]").textContent = formatNumber(range.max)
            el.querySelector(".expr-computed").textContent = f"{info.name} = {formatNumber(info.value)}" if kind == "value" else ""
            el.querySelector(".expr-computed").hidden = kind != "value"
        elif kind == "collection":
            js(r"""const { coll } = info;""")
            declare coll
            count = coll.items.length
            what = ("Set · " + String(count) + " element" + String("" if count == 1 else "s")) if coll.kind == "set" else ("List · " + String(count) + " " + String("point" if coll.points else "number") + String("" if count == 1 else "s"))
            open = "{" if coll.kind == "set" else "["
            close = "}" if coll.kind == "set" else "]"
            preview = coll.items.slice(0, 8).map(formatItem).join(", ")
            if count > 8:
                preview += ", …"
            el.innerHTML = f"<span class=\"expr-chip expr-chip-{coll.kind}\"></span><span class=\"expr-chip-preview\"></span>"
            el.firstChild.textContent = what
            el.lastChild.textContent = f"{info.name} = {open}{preview}{close}"
        elif kind == "polygon":
            el.innerHTML = "<span class=\"expr-chip expr-chip-polygon\"></span>"
            el.firstChild.textContent = f"Polygon · {info.n} vertices"
        elif kind == "error":
            el.innerHTML = "<span class=\"expr-error\"><svg viewBox=\"0 0 24 24\"><path d=\"M12 3l10 18H2z\"/><path d=\"M12 10v5M12 18v.01\"/></svg><span></span></span>"
            el.firstChild.lastChild.textContent = info.msg
            if info.addVar:
                btn = document.createElement("button")
                btn.className = "expr-add-slider-btn"
                btn.textContent = f"+ slider for {info.addVar}"
                def on_click():
                    return addSliderRow(info.addVar)
                btn.addEventListener("click", on_click)
                el.appendChild(btn)
        else:
            el.innerHTML = ""
        el.dataset.kind = kind
    expressions.forEach(each_expr)
# Dragging a row's slider rewrites that row, e.g. "a=1" -> "a=2.4"
def onRowSliderInput(id, rawValue):
    def find_e_2(e):
        return e.id == id
    expr = expressions.find(find_e_2)
    info = rowInfo[id]
    if not expr or not info or info.kind != "number":
        return
    text = f"{info.name}={formatNumber(parseFloat(rawValue))}"
    expr.fn = text
    expr.latex = text
    mathField = mathFields[id]
    if mathField:
        suppressMathEdit = True
        mathField.latex(text)
        suppressMathEdit = False
    renderGraph()
def addSliderRow(name):
    addExpressionRow()
    expr = expressions[expressions.length - 1]
    expr.fn = f"{name}=1"
    expr.latex = f"{name}=1"
    renderExpressionRows()
    renderGraph()
# ==========================================
# STYLE POPOVER & MUTATION HANDLERS
# ==========================================
def openStylePopover(event, id):
    event.stopPropagation()
    activeExprIdForStyle = id
    def find_e_3(e):
        return e.id == id
    targetExpr = expressions.find(find_e_3)
    if not targetExpr:
        return
    popover = document.getElementById("expr-style-popover")
    badgeRect = event.target.getBoundingClientRect()
    parentRect = document.querySelector(".graph-workspace").getBoundingClientRect()
    popover.style.top = f"{badgeRect.bottom - parentRect.top + 8}px"
    popover.style.left = f"{badgeRect.left - parentRect.left}px"
    document.getElementById("popover-color-input").value = targetExpr.color
    document.getElementById("popover-fill-enable").checked = targetExpr.fillEnabled
    document.getElementById("popover-opacity-input").value = targetExpr.fillOpacity
    document.getElementById("popover-stroke-width").value = targetExpr.strokeWidth
    document.getElementById("popover-stroke-opacity").value = targetExpr.strokeOpacity
    document.getElementById("popover-line-style").value = targetExpr.lineStyle
    popover.classList.remove("hidden")
def updateActiveExprColor(color):
    if not activeExprIdForStyle:
        return
    def find_e_4(e):
        return e.id == activeExprIdForStyle
    expr = expressions.find(find_e_4)
    if expr:
        expr.color = color
        renderExpressionRows()
        renderGraph()
def applyPresetColor(color):
    colorInput = document.getElementById("popover-color-input")
    if colorInput:
        colorInput.value = color
    updateActiveExprColor(color)
def toggleActiveExprFill(enabled):
    if not activeExprIdForStyle:
        return
    def find_e_5(e):
        return e.id == activeExprIdForStyle
    expr = expressions.find(find_e_5)
    if expr:
        expr.fillEnabled = enabled
        renderGraph()
def updateActiveExprFillOpacity(opacity):
    if not activeExprIdForStyle:
        return
    def find_e_6(e):
        return e.id == activeExprIdForStyle
    expr = expressions.find(find_e_6)
    if expr:
        expr.fillOpacity = parseFloat(opacity)
        if expr.fillOpacity > 0 and not expr.fillEnabled:
            expr.fillEnabled = True
            fillCheckbox = document.getElementById("popover-fill-enable")
            if fillCheckbox:
                fillCheckbox.checked = True
        renderGraph()
def updateActiveExprStrokeWidth(width):
    if not activeExprIdForStyle:
        return
    def find_e_7(e):
        return e.id == activeExprIdForStyle
    expr = expressions.find(find_e_7)
    if expr:
        expr.strokeWidth = parseInt(width)
        renderGraph()
def updateActiveExprStrokeOpacity(opacity):
    if not activeExprIdForStyle:
        return
    def find_e_8(e):
        return e.id == activeExprIdForStyle
    expr = expressions.find(find_e_8)
    if expr:
        expr.strokeOpacity = parseFloat(opacity)
        renderGraph()
def updateActiveExprLineStyle(style):
    if not activeExprIdForStyle:
        return
    def find_e_9(e):
        return e.id == activeExprIdForStyle
    expr = expressions.find(find_e_9)
    if expr:
        expr.lineStyle = style
        renderGraph()
# Dismiss style popover when clicking outside
def on_click_kvi0(e):
    popover = document.getElementById("expr-style-popover")
    if popover and not popover.contains(e.target) and not e.target.classList.contains("expr-color-badge"):
        popover.classList.add("hidden")
document.addEventListener("click", on_click_kvi0)
# ==========================================
# NATIVE FUNCTION-PLOT POLYGON & STYLING ENGINE
# ==========================================
instance = None
# Expression shown by each entry in the plot's data array (function-plot draws entry N as path.line-N)
plottedExprs = []
def applyCustomStyles():
    svg = d3.select("#plotter svg")
    if svg.empty() or not instance:
        return
    def each_expr_2(expr, index):
        dashArray = "none"
        if expr.lineStyle == "dashed":
            dashArray = f"{expr.strokeWidth * 4},{expr.strokeWidth * 2}"
        if expr.lineStyle == "dotted":
            dashArray = f"0,{expr.strokeWidth * 2}"
        svg.selectAll(f"path.line-{index}").style("stroke", expr.color).style("stroke-width", f"{expr.strokeWidth}px").style("stroke-opacity", expr.strokeOpacity).style("stroke-dasharray", dashArray).style("stroke-linecap", "round" if expr.lineStyle == "dotted" else "butt").style("fill", expr.color if expr.fillEnabled else "none").style("fill-opacity", expr.fillOpacity if expr.fillEnabled else 0)
    plottedExprs.forEach(each_expr_2)
# Flipped functions are sampled over y, so after a zoom or pan, re-sample them over what's visible
def refitFlippedRanges():
    if not instance:
        return
    lo, hi = instance.meta.yScale.domain()
    span = hi - lo
    def each_datum(datum):
        if datum.fnType != "parametric":
            return
        rLo, rHi = datum.range
        covers = rLo <= lo and rHi >= hi
        tooCoarse = rHi - rLo > span * 6
        # zoomed far in: sample more densely
        if not covers or tooCoarse:
            datum.range = [lo - span, hi + span]
    instance.options.data.forEach(each_datum)
# "y = ..." and "f(x) = ..." define the function on the right-hand side
def functionBody(raw):
    match = raw.match(regex(r"^\s*(?:y|[a-zA-Z]\s*\(\s*x\s*\))\s*=\s*(.+)$", ""))
    return match[1] if match else None
# "x = ..." and "g(y) = ..." are flipped functions of y
def flippedFunctionBody(raw):
    match = raw.match(regex(r"^\s*(?:x|[a-zA-Z]\s*\(\s*y\s*\))\s*=\s*(.+)$", ""))
    return match[1] if match else None
# Can function-plot draw this? true, or a message for the row (null = still typing, say nothing).
# (Half-typed input like "sin()" doesn't throw, it just returns NaN everywhere and breaks the plot.)
# input is the variable the function uses: x normally, y for flipped functions.
def checkPlottableFn(fn, input="x"):
    try:
        def any_v(v):
            out = functionPlot.$eval.builtIn({"fn": fn}, "fn", {[input]: v})
            return typeof(out) == "number" and isFinite(out)
        ok = [-2.3, -0.7, 0.5, 1.7, 3.1].some(any_v)
        return ok or None
    except Exception as err:
        sym = undefinedSymbol(err)
        if not sym:
            return None
        if sym == "x" and input == "y":
            return {"msg": "x = … can only use y (it's a flipped function)"}
        if sym == "y" and input == "x":
            return {"msg": "y = … can only use x (try x = … for a function of y)"}
        if listStore[sym]:
            return {"msg": f"{sym} is a {listStore[sym].kind}; use polygon({sym}) to draw points"}
        if regex(r"^[a-zA-Z]$", "").test(sym):
            return {"msg": f"{sym} is not defined", "addVar": sym}
        return {"msg": f"{sym} is not defined"}
def polygonPoints(inner):
    name = inner.trim()
    if regex(r"^[a-zA-Z]$", "").test(name):
        const coll = listStore[name]
        if not coll:
            raise Error(f"{name} is not defined")
        if not coll.points:
            raise Error(f"polygon needs points, like {name} = [(0,0),(1,0),(1,1)]")
        def map_p_2(p):
            return [*p]
        return coll.items.map(map_p_2)
    # polygon((0,0),(1,0),(1,1)) or polygon([(0,0),...])
    body = name if regex(r"^[\[{].*[\]}]$", "").test(name) else f"[{name}]"
    const coll = evalCollection(body, numberVars)
    if not coll.points:
        raise Error("polygon needs points, like polygon((0,0),(1,0),(1,1))")
    return coll.items
def renderGraph():
    plotterEl = document.getElementById("plotter")
    if not plotterEl:
        return
    funcData = []
    plottedExprs = []
    persist()
    evaluateDefinitions()
    def each_e_2(e):
        if not e.fn or definitionOf(e.fn):
            return
        # definitions don't draw anything themselves
        src = e.fn.trim()
        flipped = False
        if src.includes("="):
            body = functionBody(src)
            flippedBody = None if body else flippedFunctionBody(src)
            if not body and not flippedBody:
                rowInfo[e.id] = {"kind": "error", "msg": "Try y = …, f(x) = … or x = … to graph this"}
                return
            flipped = not not flippedBody
            src = (body or flippedBody).trim()
        polygon = src.match(regex(r"^polygon\s*\((.*)\)$", "i"))
        if polygon:
            try:
                points = polygonPoints(polygon[1])
                if points.length < 2:
                    raise Error("polygon needs at least 2 points")
                rowInfo[e.id] = {"kind": "polygon", "n": points.length}
                points.push([*points[0]])
                funcData.push({"points": points, "fnType": "points", "graphType": "polyline", "color": e.color})
                plottedExprs.push(e)
            except Exception as err:
                sym = undefinedSymbol(err)
                rowInfo[e.id] = {"kind": "error", "msg": f"{sym} is not defined" if sym else err.message}
        elif flipped and not regex(r"[\[{]", "").test(src):
            # x = f(y): drawn as the curve (f(t), t), sampled over the visible y range
            const fn = normalizeMathNames(substituteVariables(src))
            const check = checkPlottableFn(fn, "y")
            if check != True:
                if check:
                    rowInfo[e.id] = {"kind": "error", **check}
                return
            funcData.push({"fnType": "parametric", "x": fn.replace(regex(r"\by\b", "g"), "t"), "y": "t", "range": [-10, 10], "sampler": "builtIn", "graphType": "polyline", "nSamples": 1000, "color": e.color})
            plottedExprs.push(e)
        elif not regex(r"^polygon", "i").test(src) and not regex(r"[\[{]", "").test(src):
            # Drawn as real lines (not interval boxes) so width, opacity and dashes apply.
            const fn = normalizeMathNames(substituteVariables(src))
            const check = checkPlottableFn(fn)
            if check != True:
                if check:
                    rowInfo[e.id] = {"kind": "error", **check}
                return
                # Unfinished or unknown: skip it, keep the rest
            funcData.push({"fn": fn, "sampler": "builtIn", "graphType": "polyline", "nSamples": 1000, "color": e.color})
            plottedExprs.push(e)
    expressions.forEach(each_e_2)
    # function-plot draws entry 0 first (at the bottom), so reverse them: the function at the top of the list is drawn on top!
    funcData.reverse()
    plottedExprs.reverse()
    updateRowExtras()
    if not plotterEl.offsetWidth:
        return
    # Graph mode isn't open yet
    try:
        instance = functionPlot({"target": "#plotter", "width": plotterEl.offsetWidth, "height": plotterEl.offsetHeight or 450, "grid": gridOn, **({"xAxis": {"domain": viewDomain.x}, "yAxis": {"domain": viewDomain.y}} if viewDomain else {}), "data": funcData if funcData.length > 0 else [{"fn": "0", "sampler": "builtIn", "graphType": "polyline", "color": "transparent"}]})
        # Zooming and panning redraw the plot: re-sample flipped functions first, then restyle
        instance.on("before:draw", refitFlippedRanges)
        instance.on("after:draw", applyCustomStyles)
        refitFlippedRanges()
        instance.draw()
    except Exception as e:
        console.error("Function Plot Error:", e)
# ==========================================
# LATEX LIVE RENDERER
# ==========================================
def renderLaTeX():
    inputEl = document.getElementById("latex-input")
    target = document.getElementById("latex-render-target")
    if not inputEl or not target:
        return
    try:
        katex.render(inputEl.value, target, {"throwOnError": False, "displayMode": True})
    except Exception as e:
        target.innerText = "LaTeX Rendering Error"
# ==========================================
# CALCULATOR LOGIC
# ==========================================
calcExpr = "0"
def updateCalcDisplay():
    display = document.getElementById("calc-display")
    if display:
        display.value = calcExpr
def appendCalc(val):
    if calcExpr == "0" and val != ".":
        calcExpr = val
    else:
        calcExpr += val
    updateCalcDisplay()
def clearCalc():
    calcExpr = "0"
    updateCalcDisplay()
def backCalc():
    calcExpr = calcExpr.slice(0, -1) if calcExpr.length > 1 and calcExpr != "Error" else "0"
    updateCalcDisplay()
def calcKey(e):
    if currentMode != "calc" or e.ctrlKey or e.metaKey or e.altKey:
        return
    if regex(r"^(INPUT|TEXTAREA|SELECT)$", "").test(e.target.tagName or "") and e.target.id != "calc-display":
        return
    k = e.key
    if regex(r"^[0-9.()+\-*\/]$", "").test(k):
        appendCalc(k)
    elif k == "Enter" or k == "=":
        e.preventDefault()
        solveCalc()
    elif k == "Backspace":
        backCalc()
    elif k == "Escape" or k == "c" or k == "C":
        clearCalc()
    else:
        return
def solveCalc():
    try:
        sanitized = calcExpr.replace(regex(r"[^0-9+\-*/().]", "g"), "")
        calcExpr = String(Function(f"'use strict'; return ({sanitized})")())
    except Exception as e:
        calcExpr = "Error"
    updateCalcDisplay()
# ==========================================
# INITIALIZATION ON DOM LOAD
# ==========================================
def on_domcontentloaded_kvi0():
    latexInput0 = document.getElementById("latex-input")
    if latexInput0 and typeof(window.__deltaLatex) == "string":
        latexInput0.value = window.__deltaLatex
    renderExpressionRows()
    renderGraph()
    latexInput = document.getElementById("latex-input")
    if latexInput:
        def on_input_2():
            renderLaTeX()
            persist()
            if window.OfficeShell:
                OfficeShell.sync()
        latexInput.addEventListener("input", on_input_2)
    if window.__deltaMode and window.__deltaMode != "home":
        switchMode(window.__deltaMode)
    resizeT = 0
    def on_resize():
        clearTimeout(resizeT)
        def later_2():
            if currentMode == "graph":
                renderGraph()
        resizeT = setTimeout(later_2, 150)
    window.addEventListener("resize", on_resize)
    document.addEventListener("keydown", calcKey)
    listEl = document.getElementById("expressions-list")
    if listEl:
        def on_focusin(ev):
            row = ev.target.closest(".expr-row")
            if row:
                focusedExprId = +row.dataset.id
        listEl.addEventListener("focusin", on_focusin)
        def on_keydown(ev):
            if not ev.altKey or ev.key != "ArrowUp" and ev.key != "ArrowDown":
                return
            row = ev.target.closest(".expr-row")
            if not row:
                return
            ev.preventDefault()
            id = +row.dataset.id
            def find_index_e(e):
                return e.id == id
            moveExpression(id, expressions.findIndex(find_index_e) + (-1 if ev.key == "ArrowUp" else 1))
            def later_3():
                if mathFields[id]:
                    mathFields[id].focus()
            setTimeout(later_3, 0)
        listEl.addEventListener("keydown", on_keydown)
document.addEventListener("DOMContentLoaded", on_domcontentloaded_kvi0)
MQ = MathQuill.getInterface(2)
# Function names MathQuill turns into \name as you type them
MQ_FN_NAMES = "sin cos tan sec csc cot arcsin arccos arctan sinh cosh tanh ln log exp abs floor ceil sign min max polygon"
mathFields = {}
# expression id -> MathQuill field
suppressMathEdit = False
# true while code (not the user) rewrites a field
def renderExpressionRows():
    listEl = document.getElementById("expressions-list")
    if not listEl:
        return
    listEl.innerHTML = ""
    def each_expr_3(expr):
        row = document.createElement("div")
        row.className = "expr-row"
        row.dataset.id = expr.id
        row.innerHTML = ("\n            <span class=\"expr-grip\" title=\"Drag to reorder (the top function is drawn on top!)\"><svg viewBox=\"0 0 24 24\"><path d=\"M9 6h.01M15 6h.01M9 12h.01M15 12h.01M9 18h.01M15 18h.01\"/></svg></span>\n            <span class=\"expr-color-badge\" style=\"background: " + String(expr.color) + "\" onclick=\"openStylePopover(event, " + String(expr.id) + ")\"></span>\n            <span id=\"mq-input-" + String(expr.id) + "\" class=\"mq-math-field\" style=\"flex: 1; border: none; padding: 4px;\"></span>\n            " + String(f"<button class=\"expr-remove-btn\" title=\"Remove\" onclick=\"removeExpressionRow({expr.id})\"><svg viewBox=\"0 0 24 24\"><path d=\"M6 6l12 12M18 6L6 18\"/></svg></button>" if expressions.length > 1 else "") + "\n            <div id=\"expr-extra-" + String(expr.id) + "\" class=\"expr-extra\" hidden></div>\n        ")
        listEl.appendChild(row)
        def on_pointerdown(ev):
            return startRowDrag(ev, row)
        row.querySelector(".expr-grip").addEventListener("pointerdown", on_pointerdown)
        mathFieldEl = document.getElementById(f"mq-input-{expr.id}")
        mathField = MQ.MathField(mathFieldEl, {"autoCommands": "pi sqrt", "autoOperatorNames": MQ_FN_NAMES})
        mathField.latex(expr.latex if expr.latex != undefined else expr.fn)
        mathFields[expr.id] = mathField
        # Attach the edit handler after filling the field so loading it doesn't count as an edit
        def edit_2(mf):
            if suppressMathEdit:
                return
            rawLatex = mf.latex()
            updateExpression(expr.id, convertLatexToMath(rawLatex), rawLatex)
        mathField.config({"handlers": {"edit": edit_2}})
    expressions.forEach(each_expr_3)
# LaTeX command -> function name the plotter knows
LATEX_FN_MAP = {"sin": "sin", "cos": "cos", "tan": "tan", "arcsin": "asin", "arccos": "acos", "arctan": "atan", "sinh": "sinh", "cosh": "cosh", "tanh": "tanh", "ln": "log", "log": "log10", "exp": "exp", "abs": "abs", "floor": "floor", "ceil": "ceil", "sign": "sign", "min": "min", "max": "max"}
# Reciprocal trig functions the plotter lacks
LATEX_RECIP_MAP = {"sec": "cos", "csc": "sin", "cot": "tan"}
# Turn MathQuill LaTeX (e.g. "\sin\left(2x\right)+\frac{1}{x}") into plain math ("sin(2x)+((1)/(x))")
def convertLatexToMath(latex):
    src = (latex or "").replace(regex(r"\$", "g"), "").replace(regex(r"\\operatorname\{([a-zA-Z]+)\}", "g"), "\\$1")
    i = 0
    def skipSpaces():
        while src[i] == " ":
            i += 1
    # A {braced group} or a single token
    def readGroup():
        skipSpaces()
        if src[i] == "{":
            i += 1
            out = parse("}")
            i += 1
            return out
        if src[i] == "\\":
            m = regex(r"^\\([a-zA-Z]+|.)", "").exec(src.slice(i))
            i += m[0].length
            return command(m[1])
        return src[(i++)] or ""
    # Argument of "\sin": "(...)" or a bare term like "2x" / "\pi"
    def readFnArg():
        skipSpaces()
        if src.startsWith("\\left(", i):
            i += 6
            const out = parse(")")
            i += 1
            return out
        if src[i] == "(":
            i += 1
            const out = parse(")")
            i += 1
            return out
        let out = ""
        while i < src.length and regex(r"[0-9.]", "").test(src[i]):
            out += src[(i++)]
        if src[i] == "\\":
            out += readGroup()
        elif regex(r"[a-zA-Z]", "").test(src[i] or ""):
            out += src[(i++)]
        return out
    def command(name):
        if name == "frac" or name == "dfrac" or name == "tfrac":
            num = readGroup()
            den = readGroup()
            return f"(({num})/({den}))"
        if name == "sqrt":
            index = None
            if src[i] == "[":
                i += 1
                index = parse("]")
                i += 1
            radicand = readGroup()
            return f"nthRoot({radicand},{index})" if index else f"sqrt({radicand})"
        if name == "left":
            if src[i] == "|":
                i += 1
                out = parse("|")
                i += 1
                return f"abs({out})"
            if src.startsWith("\\{", i):
                i += 2
                return "{"
            return ""
            # the delimiter itself follows
        if name == "right":
            if src.startsWith("\\}", i):
                i += 2
                return "}"
            return ""
        if LATEX_FN_MAP[name] or LATEX_RECIP_MAP[name]:
            # "\sin^2 x" means (sin(x))^2
            power = None
            skipSpaces()
            if src[i] == "^":
                i += 1
                power = readGroup()
            arg = readFnArg()
            call = f"(1/{LATEX_RECIP_MAP[name]}({arg}))" if LATEX_RECIP_MAP[name] else f"{LATEX_FN_MAP[name]}({arg})"
            return " " + (f"({call})^({power})" if power else call) + " "
        if name == "cdot" or name == "times" or name == "ast":
            return "*"
        if name == "div":
            return "/"
        if name == "pi":
            return " PI "
        if name == "{":
            return "{"
        # \{ \} are set braces
        if name == "}":
            return "}"
        if name == " " or name == "," or name == ";" or name == ":" or name == "!":
            return " "
        return name
    def parse(end):
        out = ""
        while i < src.length and src[i] != end:
            c = src[i]
            if c == "\\":
                m = regex(r"^\\([a-zA-Z]+|.)", "").exec(src.slice(i))
                i += m[0].length
                out += command(m[1])
            elif c == "^":
                i += 1
                out += f"^({readGroup()})"
            elif c == "{":
                i += 1
                out += ("(" + String(parse("}")) + ")")
                i += 1
            elif c == "(":
                i += 1
                out += ("(" + String(parse(")")) + ")")
                i += 1
            elif c == "|":
                i += 1
                out += ("abs(" + String(parse("|")) + ")")
                i += 1
            else:
                out += c
                i += 1
                # MathQuill letters are single-letter variables: "ax" means a·x
                if regex(r"[a-zA-Z]", "").test(c) and regex(r"[a-zA-Z]", "").test(src[i] or ""):
                    out += " "
        return out
    return parse(None).replace(regex(r"\s+", "g"), " ").replace(regex(r"\s*([()+\-*/^,=])\s*", "g"), "$1").trim()
# Spell constants and functions the way the plotter expects
def normalizeMathNames(fnStr):
    return fnStr.replace(regex(r"(?<![a-zA-Z_])pi(?![a-zA-Z_(])", "g"), "PI").replace(regex(r"(?<![a-zA-Z_])e(?![a-zA-Z_(])", "g"), "E").replace(regex(r"(?<![a-zA-Z_])ln(?=\s*\()", "g"), "log").replace(regex(r"(?<![a-zA-Z_])arc(sin|cos|tan)(?=\s*\()", "g"), "a$1")
def preprocessFractionalExponents(fnStr):
    if not fnStr:
        return ""
    cleaned = fnStr
    cleaned = cleaned.replace(regex(r"\^{?([0-9.]+)\/([0-9.]+)}?", "g"), "^($1/$2)")
    def replace_match(match, base, num, den):
        n = parseFloat(num)
        d = parseFloat(den)
        if not isNaN(n) and not isNaN(d):
            return f"((abs({base}))^(1/{d}))^{n}"
        return match
    cleaned = cleaned.replace(regex(r"([a-zA-Z0-9_()]+)\^\(\(?([0-9.]+)\)?\/\(?([0-9.]+)\)?\)", "g"), replace_match)
    return cleaned
def substituteVariables(fnStr):
    if not fnStr:
        return ""
    substituted = fnStr.replace(regex(r"\$", "g"), "").trim()
    def each_2([name, value]):
        regex_ = RegExp(f"\\b{name}\\b", "g")
        substituted = substituted.replace(regex_, f"({value})")
    Object.entries(numberVars).forEach(each_2)
    substituted = preprocessFractionalExponents(substituted)
    return substituted
# ==========================================
# THE DELTA API (the ribbon in office.js uses these!)
# ==========================================
viewDomain = None
# { x: [lo, hi], y: [lo, hi] } while zoomed by the ribbon, null = the default view
def zoomGraph(factor):
    if not instance:
        return
    xs = instance.meta.xScale.domain()
    ys = instance.meta.yScale.domain()
    cx = (xs[0] + xs[1]) / 2
    cy = (ys[0] + ys[1]) / 2
    hx = (xs[1] - xs[0]) / 2 * factor
    hy = (ys[1] - ys[0]) / 2 * factor
    viewDomain = {"x": [cx - hx, cx + hx], "y": [cy - hy, cy + hy]}
    renderGraph()
def resetView():
    viewDomain = None
    renderGraph()
def toggleGrid():
    gridOn = not gridOn
    renderGraph()
def nextFreeLetter():
    def map_e_2(e):
        return (definitionOf(e.fn) or {}).name
    used = Set(expressions.map(map_e_2).filter(Boolean))
    def find_c(c):
        return not used.has(c)
    return "abcdefghijklmnopqrstuvw".split("").find(find_c) or "a"
# Draw the graph as a picture: SVG text with the colors written into every shape
def graphSvgText():
    svg = document.querySelector("#plotter svg")
    if not svg:
        return None
    clone = svg.cloneNode(True)
    a = svg.querySelectorAll("*")
    b = clone.querySelectorAll("*")
    keys = ["fill", "fill-opacity", "stroke", "stroke-width", "stroke-opacity", "stroke-dasharray", "stroke-linecap", "font-size", "font-family", "opacity", "shape-rendering"]
    def each_el(el, i):
        cs = getComputedStyle(el)
        def each_k(k):
            v = cs.getPropertyValue(k)
            if v:
                b[i].style.setProperty(k, v)
        keys.forEach(each_k)
    a.forEach(each_el)
    w = svg.clientWidth or svg.getBoundingClientRect().width
    h = svg.clientHeight or svg.getBoundingClientRect().height
    clone.setAttribute("xmlns", "http://www.w3.org/2000/svg")
    clone.setAttribute("width", w)
    clone.setAttribute("height", h)
    clone.setAttribute("viewBox", "0 0 " + w + " " + h)
    bg = document.createElementNS("http://www.w3.org/2000/svg", "rect")
    bg.setAttribute("width", w)
    bg.setAttribute("height", h)
    bg.setAttribute("fill", "#ffffff")
    clone.insertBefore(bg, clone.firstChild)
    return {"text": XMLSerializer().serializeToString(clone), "w": w, "h": h}
def saveBlob(blob, name):
    a = document.createElement("a")
    a.href = URL.createObjectURL(blob)
    a.download = name
    document.body.appendChild(a)
    a.click()
    a.remove()
    def later_4():
        return URL.revokeObjectURL(a.href)
    setTimeout(later_4, 4000)
def exportGraph(kind):
    g = graphSvgText()
    if not g:
        return False
    if kind == "svg":
        saveBlob(Blob([g.text], {"type": "image/svg+xml"}), "delta-graph.svg")
        return True
    img = Image()
    def onload_2():
        c = document.createElement("canvas")
        c.width = g.w * 2
        c.height = g.h * 2
        ctx = c.getContext("2d")
        ctx.fillStyle = "#fff"
        ctx.fillRect(0, 0, c.width, c.height)
        ctx.drawImage(img, 0, 0, c.width, c.height)
        def to_blob_fn_bl(bl):
            return bl and saveBlob(bl, "delta-graph.png")
        c.toBlob(to_blob_fn_bl, "image/png")
    img.onload = onload_2
    img.src = "data:image/svg+xml;charset=utf-8," + encodeURIComponent(g.text)
    return True
# Files: a .delta file is the whole workspace as JSON
def exportWorkspace():
    saveBlob(Blob([JSON.stringify(workspaceData(), None, 2)], {"type": "application/json"}), "workspace.delta")
def importWorkspaceText(text):
    try:
        d = JSON.parse(text)
        if not applyWorkspace(d):
            return False
        renderExpressionRows()
        renderGraph()
        renderLaTeX()
        if d.mode:
            switchMode(d.mode)
        persist()
        return True
    except Exception as e:
        return False
def newWorkspace():
    expressions = [{"id": Date.now(), "fn": "", "latex": "", "color": plotColors[0], "fillEnabled": False, "fillOpacity": 0.3, "strokeWidth": 2, "strokeOpacity": 1, "lineStyle": "solid"}]
    gridOn = True
    latexEl = document.getElementById("latex-input")
    if latexEl:
        latexEl.value = DEFAULT_LATEX
    clearCalc()
    renderExpressionRows()
    renderGraph()
    renderLaTeX()
    persist()
# LaTeX helpers
def insertLatex(snippet):
    t = document.getElementById("latex-input")
    if not t:
        return
    a = t.selectionStart
    b = t.selectionEnd
    chosen = t.value.slice(a, b)
    text = snippet.replace("@", chosen or "")
    t.value = t.value.slice(0, a) + text + t.value.slice(b)
    at = a + (snippet.indexOf("@") if snippet.indexOf("@") >= 0 and not chosen else text.length)
    t.focus()
    t.setSelectionRange(at, at)
    renderLaTeX()
    persist()
def setLatex(text):
    t = document.getElementById("latex-input")
    if t:
        t.value = text
        renderLaTeX()
        persist()
def latexText():
    t = document.getElementById("latex-input")
    return t.value if t else ""
def mode_kvi0():
    return currentMode
def expressions_kvi0():
    return expressions
def grid_kvi0():
    return gridOn
def calc_kvi0():
    return calcExpr
def focused_id_kvi0():
    return focusedExprId
def instance_kvi0():
    return instance
window.Delta = {"mode": mode_kvi0, "switchMode": switchMode, "addExpressionRow": addExpressionRow, "addSliderRow": addSliderRow, "nextFreeLetter": nextFreeLetter, "removeExpressionRow": removeExpressionRow, "expressions": expressions_kvi0, "renderGraph": renderGraph, "zoomGraph": zoomGraph, "resetView": resetView, "toggleGrid": toggleGrid, "grid": grid_kvi0, "exportGraph": exportGraph, "exportWorkspace": exportWorkspace, "importWorkspaceText": importWorkspaceText, "newWorkspace": newWorkspace, "insertLatex": insertLatex, "setLatex": setLatex, "latexText": latexText, "clearCalc": clearCalc, "backCalc": backCalc, "appendCalc": appendCalc, "solveCalc": solveCalc, "calc": calc_kvi0, "moveExpression": moveExpression, "focusedId": focused_id_kvi0, "workspaceData": workspaceData, "instance": instance_kvi0}
# ==========================================
# REORDERING (the function at the top of the list is drawn on top of the others!)
# ==========================================
def moveExpression(id, to):
    def find_index_e_2(e):
        return e.id == id
    from_ = expressions.findIndex(find_index_e_2)
    if from_ < 0:
        return False
    to = Math.max(0, Math.min(expressions.length - 1, to))
    if to == from_:
        return False
    const [item] = expressions.splice(from_, 1)
    expressions.splice(to, 0, item)
    renderExpressionRows()
    renderGraph()
    return True
# Drag a row by its grip: the row follows the pointer through the list, and the graph redraws when it lands
def startRowDrag(ev, row):
    if ev.button > 0:
        return
    ev.preventDefault()
    list = row.parentNode
    row.classList.add("dragging")
    list.classList.add("dragging-list")
    def move(e):
        def keep_r(r):
            return r != row
        others = Array.from(list.children).filter(keep_r)
        before = None
        for r in others:
            b = r.getBoundingClientRect()
            if e.clientY < b.top + b.height / 2:
                before = r
                break
        if before != row.nextSibling:
            list.insertBefore(row, before)
        # scroll the list when the pointer nears its edge
        box = list.parentNode.getBoundingClientRect()
        if e.clientY < box.top + 24:
            list.parentNode.scrollTop -= 12
        elif e.clientY > box.bottom - 24:
            list.parentNode.scrollTop += 12
    def end():
        document.removeEventListener("pointermove", move)
        document.removeEventListener("pointerup", end)
        document.removeEventListener("pointercancel", end)
        row.classList.remove("dragging")
        list.classList.remove("dragging-list")
        def map_e_3(e):
            return [e.id, e]
        byId = Map(expressions.map(map_e_3))
        def map_r(r):
            return byId.get(+r.dataset.id)
        next = Array.from(list.children).map(map_r).filter(Boolean)
        def any_e(e, i):
            return e != expressions[i]
        if next.length == expressions.length and next.some(any_e):
            expressions = next
            renderExpressionRows()
            renderGraph()
    document.addEventListener("pointermove", move)
    document.addEventListener("pointerup", end)
    document.addEventListener("pointercancel", end)
