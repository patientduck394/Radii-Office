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
    if ((not d) or (not Array.isArray(d.expressions))) or (not d.expressions.length):
        return False
    expressions = d.expressions.map(lambda e, i: {"id": e.id if ((typeof(e.id)) == "number") else (Date.now() + i), "fn": String(e.fn or ""), "latex": String(e.latex if (e.latex != undefined) else (e.fn or "")), "color": e.color or plotColors[i % plotColors.length], "fillEnabled": not (not e.fillEnabled), "fillOpacity": (+e.fillOpacity) or 0.3, "strokeWidth": (+e.strokeWidth) or 2, "strokeOpacity": 1 if (e.strokeOpacity == undefined) else (+e.strokeOpacity), "lineStyle": e.lineStyle if ["solid", "dashed", "dotted"].includes(e.lineStyle) else "solid", "slider": {"min": e.slider.min, "max": e.slider.max} if (e.slider and ((typeof(e.slider.min)) == "number")) else undefined})
    gridOn = d.grid != False
    latexEl = document.getElementById("latex-input")
    if latexEl and ((typeof(d.latex)) == "string"):
        latexEl.value = d.latex
    return True
saveTimer = 0
def persist():
    clearTimeout(saveTimer)
    @arrow
    def _cbkvi0_1():
        try:
            localStorage.setItem(SAVE_KEY, JSON.stringify(workspaceData()))
        except Exception as e:
            pass
        if window.OfficeShell:
            OfficeShell.flashSaved and OfficeShell.flashSaved("Saved!")
    saveTimer = setTimeout(_cbkvi0_1, 350)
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
    document.querySelectorAll(".view-panel").forEach(lambda panel: panel.classList.remove("active"))
    document.querySelectorAll(".nav-btn").forEach(lambda btn: btn.classList.remove("active"))
    selectedPanel = document.getElementById(f"panel-{modeId}")
    if selectedPanel:
        selectedPanel.classList.add("active")
    navButtons = document.querySelectorAll(".nav-btn")
    modeIndex = ["home", "graph", "latex", "calc"].indexOf(modeId)
    if (modeIndex != (-1)) and navButtons[modeIndex]:
        navButtons[modeIndex].classList.add("active")
    if modeId == "graph":
        setTimeout(renderGraph, 50)
    elif modeId == "latex":
        renderLaTeX()
def updateExpression(id, value, latex):
    target = expressions.find(lambda e: e.id == id)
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
    expressions = expressions.filter(lambda e: e.id != id)
    renderExpressionRows()
    renderGraph()
# ==========================================
# DEFINITIONS: NUMBERS (SLIDERS), LISTS & SETS
# ==========================================
PLAIN_NUMBER_RE = regex("^-?(\\d+\\.?\\d*|\\.\\d+)$", "")
# "a = 3", "b = 3 + a", "A = [1,2]", "S = {0,1}" -> { name, rhs }. x and y are kept for functions.
def definitionOf(fn):
    match = (fn or "").match(regex("^\\s*([a-zA-Z])\\s*=\\s*(.*)$", ""))
    if ((not match) or (match[1] == "x")) or (match[1] == "y"):
        return None
    return {"name": match[1], "rhs": match[2].trim()}
# Split "1,(2,3),[4,5]" at top-level commas only
def splitTopLevel(str):
    parts = []
    depth = 0
    start = 0
    cfor let i = 0; i < str.length; i += 1:
        const c = str[i]
        if "([{".includes(c):
            depth += 1
        elif ")]}".includes(c):
            depth -= 1
        elif (c == ",") and (depth == 0):
            parts.push(str.slice(start, i))
            start = i + 1
    parts.push(str.slice(start))
    return parts.map(lambda p: p.trim())
def evalNumber(expr, scope):
    if not expr.trim():
        raise new Error("empty")
    value = functionPlot.$eval.builtIn({"fn": normalizeMathNames(expr)}, "fn", {**scope})
    if ((typeof(value)) != "number") or (not isFinite(value)):
        raise new Error("not a number")
    return value
# "[1,2,3]", "[(1,1),(2,1)]" or "{0,1,2}" -> { kind, items, points }
def evalCollection(rhs, scope):
    isSet = rhs[0] == "{"
    close = "}" if isSet else "]"
    if rhs[rhs.length - 1] != close:
        raise new Error("Close the set with }" if isSet else "Close the list with ]")
    inner = rhs.slice(1, -1).trim()
    @arrow
    def _cbkvi0_2(part):
        point = part.match(regex("^\\((.*)\\)$", ""))
        if point:
            const xy = splitTopLevel(point[1])
            if xy.length == 2:
                return [evalNumber(xy[0], scope), evalNumber(xy[1], scope)]
        return evalNumber(part, scope)
    items = (splitTopLevel(inner) if inner else []).map(_cbkvi0_2)
    pointCount = items.filter(Array.isArray).length
    if pointCount and (pointCount != items.length):
        raise new Error("Use all numbers or all points, not both")
    if isSet:
        # Sets keep each element once
        const seen = new Set()
        @arrow
        def _cbkvi0_3(item):
            key = JSON.stringify(item)
            if seen.has(key):
                return False
            seen.add(key)
            return True
        items = items.filter(_cbkvi0_3)
    return {"kind": "set" if isSet else "list", "items": items, "points": pointCount > 0}
undefinedSymbol = lambda err: (((err and err.message) or "").match(regex("symbol \"([^\"]+)\" is undefined", "")) or [])[1]
def explainDefinitionError(err, name, defs, pendingErrors):
    sym = undefinedSymbol(err)
    if not sym:
        return err.message if (err and regex("^Close|^Use all", "").test(err.message)) else f"{name} isn't a number yet"
    if sym == name:
        return f"{name} can't be defined using itself"
    if (sym == "x") or (sym == "y"):
        return f"{name} must be a number, so it can't use {sym}"
    other = defs.find(lambda d: d.name == sym)
    if not other:
        return f"{sym} is not defined"
    if regex("^[\\[{]", "").test(other.rhs):
        return ("" + String(sym) + " is a " + String("list" if (other.rhs[0] == "[") else "set") + ", not a number")
    if undefinedSymbol(pendingErrors[sym]) == name:
        return f"{name} and {sym} depend on each other"
    return f"{sym} can't be worked out yet"
# Work out every definition row, in whatever order they depend on each other
def evaluateDefinitions():
    numberVars = {}
    listStore = {}
    rowInfo = {}
    defs = []
    @arrow
    def _cbkvi0_4(e):
        def_ = definitionOf(e.fn)
        if not def_:
            return
        if not def_.rhs:
            return
        # still typing
        if defs.some(lambda d: d.name == def_.name):
            rowInfo[e.id] = {"kind": "error", "msg": f"{def_.name} is already defined above"}
            return
        defs.push({"expr": e, **def_})
    expressions.forEach(_cbkvi0_4)
    isCollection = lambda d: regex("^[\\[{]", "").test(d.rhs)
    pending = defs.filter(lambda d: not isCollection(d))
    errors = {}
    progressed = True
    while pending.length and progressed:
        progressed = False
        @arrow
        def _cbkvi0_5(d):
            try:
                const value = evalNumber(d.rhs, numberVars)
                numberVars[d.name] = value
                rowInfo[d.expr.id] = {"kind": "number", "name": d.name, "value": value, "literal": PLAIN_NUMBER_RE.test(d.rhs)}
                progressed = True
                return False
            except Exception as err:
                errors[d.name] = err
                return True
        pending = pending.filter(_cbkvi0_5)
    @arrow
    def _cbkvi0_6(d):
        rowInfo[d.expr.id] = {"kind": "error", "msg": explainDefinitionError(errors[d.name], d.name, defs, errors)}
    pending.forEach(_cbkvi0_6)
    @arrow
    def _cbkvi0_7(d):
        try:
            listStore[d.name] = evalCollection(d.rhs, numberVars)
            rowInfo[d.expr.id] = {"kind": "collection", "name": d.name, "coll": listStore[d.name]}
        except Exception as err:
            rowInfo[d.expr.id] = {"kind": "error", "msg": explainDefinitionError(err, d.name, defs, errors)}
    defs.filter(isCollection).forEach(_cbkvi0_7)
formatNumber = lambda v: String(parseFloat(v.toPrecision(6)))
formatItem = lambda item: ("(" + String(item.map(formatNumber).join(", ")) + ")") if Array.isArray(item) else formatNumber(item)
# Slider range grows to fit the value (e.g. a = 37 -> -100..100)
def sliderRangeFor(expr, value):
    js(r"""const range = expr.slider || (expr.slider = { min: -10, max: 10 });""")
    declare range
    while value > range.max:
        range.max *= 10
    while value < range.min:
        range.min *= 10
    range.min = Math.min(range.min, -range.max)
    range.max = Math.max(range.max, -range.min)
    return {**range, "step": Math.pow(10, Math.floor(Math.log10(range.max - range.min)) - 2)}
# Draw the slider / value / list chip / error under each row
def updateRowExtras():
    @arrow
    def _cbkvi0_8(expr):
        el = document.getElementById(f"expr-extra-{expr.id}")
        if not el:
            return
        info = rowInfo[expr.id]
        kind = "none" if (not info) else (("slider" if info.literal else "value") if (info.kind == "number") else info.kind)
        el.hidden = kind == "none"
        if (kind == "slider") or (kind == "value"):
            const range = sliderRangeFor(expr, info.value)
            if el.dataset.kind != kind:
                el.innerHTML = f"\n                    <div class=\"expr-slider-row\">\n                        <span class=\"expr-slider-bound\" data-bound=\"min\"></span>\n                        <input type=\"range\" class=\"expr-slider\" aria-label=\"{info.name} slider\">\n                        <span class=\"expr-slider-bound\" data-bound=\"max\"></span>\n                    </div>\n                    <div class=\"expr-computed\"></div>"
                const slider = el.querySelector(".expr-slider")
                slider.addEventListener("input", lambda: onRowSliderInput(expr.id, slider.value))
            const slider = el.querySelector(".expr-slider")
            slider.min = range.min
            slider.max = range.max
            slider.step = range.step
            slider.disabled = kind == "value"
            if parseFloat(slider.value) != info.value:
                slider.value = info.value
            el.querySelector("[data-bound=\"min\"]").textContent = formatNumber(range.min)
            el.querySelector("[data-bound=\"max\"]").textContent = formatNumber(range.max)
            el.querySelector(".expr-computed").textContent = f"{info.name} = {formatNumber(info.value)}" if (kind == "value") else ""
            el.querySelector(".expr-computed").hidden = kind != "value"
        elif kind == "collection":
            js(r"""const { coll } = info;""")
            declare coll
            const count = coll.items.length
            const what = ("Set · " + String(count) + " element" + String("" if (count == 1) else "s")) if (coll.kind == "set") else ("List · " + String(count) + " " + String("point" if coll.points else "number") + String("" if (count == 1) else "s"))
            const open = "{" if (coll.kind == "set") else "["
            const close = "}" if (coll.kind == "set") else "]"
            let preview = coll.items.slice(0, 8).map(formatItem).join(", ")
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
                const btn = document.createElement("button")
                btn.className = "expr-add-slider-btn"
                btn.textContent = f"+ slider for {info.addVar}"
                btn.addEventListener("click", lambda: addSliderRow(info.addVar))
                el.appendChild(btn)
        else:
            el.innerHTML = ""
        el.dataset.kind = kind
    expressions.forEach(_cbkvi0_8)
# Dragging a row's slider rewrites that row, e.g. "a=1" -> "a=2.4"
def onRowSliderInput(id, rawValue):
    expr = expressions.find(lambda e: e.id == id)
    info = rowInfo[id]
    if ((not expr) or (not info)) or (info.kind != "number"):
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
    targetExpr = expressions.find(lambda e: e.id == id)
    if not targetExpr:
        return
    popover = document.getElementById("expr-style-popover")
    badgeRect = event.target.getBoundingClientRect()
    parentRect = document.querySelector(".graph-workspace").getBoundingClientRect()
    popover.style.top = f"{(badgeRect.bottom - parentRect.top) + 8}px"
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
    expr = expressions.find(lambda e: e.id == activeExprIdForStyle)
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
    expr = expressions.find(lambda e: e.id == activeExprIdForStyle)
    if expr:
        expr.fillEnabled = enabled
        renderGraph()
def updateActiveExprFillOpacity(opacity):
    if not activeExprIdForStyle:
        return
    expr = expressions.find(lambda e: e.id == activeExprIdForStyle)
    if expr:
        expr.fillOpacity = parseFloat(opacity)
        if (expr.fillOpacity > 0) and (not expr.fillEnabled):
            expr.fillEnabled = True
            const fillCheckbox = document.getElementById("popover-fill-enable")
            if fillCheckbox:
                fillCheckbox.checked = True
        renderGraph()
def updateActiveExprStrokeWidth(width):
    if not activeExprIdForStyle:
        return
    expr = expressions.find(lambda e: e.id == activeExprIdForStyle)
    if expr:
        expr.strokeWidth = parseInt(width)
        renderGraph()
def updateActiveExprStrokeOpacity(opacity):
    if not activeExprIdForStyle:
        return
    expr = expressions.find(lambda e: e.id == activeExprIdForStyle)
    if expr:
        expr.strokeOpacity = parseFloat(opacity)
        renderGraph()
def updateActiveExprLineStyle(style):
    if not activeExprIdForStyle:
        return
    expr = expressions.find(lambda e: e.id == activeExprIdForStyle)
    if expr:
        expr.lineStyle = style
        renderGraph()
# Dismiss style popover when clicking outside
@arrow
def _cbkvi0_9(e):
    popover = document.getElementById("expr-style-popover")
    if (popover and (not popover.contains(e.target))) and (not e.target.classList.contains("expr-color-badge")):
        popover.classList.add("hidden")
document.addEventListener("click", _cbkvi0_9)
# ==========================================
# NATIVE FUNCTION-PLOT POLYGON & STYLING ENGINE
# ==========================================
instance = None
# Expression shown by each entry in the plot's data array (function-plot draws entry N as path.line-N)
plottedExprs = []
def applyCustomStyles():
    svg = d3.select("#plotter svg")
    if svg.empty() or (not instance):
        return
    @arrow
    def _cbkvi0_10(expr, index):
        dashArray = "none"
        if expr.lineStyle == "dashed":
            dashArray = f"{expr.strokeWidth * 4},{expr.strokeWidth * 2}"
        if expr.lineStyle == "dotted":
            dashArray = f"0,{expr.strokeWidth * 2}"
        svg.selectAll(f"path.line-{index}").style("stroke", expr.color).style("stroke-width", f"{expr.strokeWidth}px").style("stroke-opacity", expr.strokeOpacity).style("stroke-dasharray", dashArray).style("stroke-linecap", "round" if (expr.lineStyle == "dotted") else "butt").style("fill", expr.color if expr.fillEnabled else "none").style("fill-opacity", expr.fillOpacity if expr.fillEnabled else 0)
    plottedExprs.forEach(_cbkvi0_10)
# Flipped functions are sampled over y, so after a zoom or pan, re-sample them over what's visible
def refitFlippedRanges():
    if not instance:
        return
    lo, hi = instance.meta.yScale.domain()
    span = hi - lo
    @arrow
    def _cbkvi0_11(datum):
        if datum.fnType != "parametric":
            return
        rLo, rHi = datum.range
        covers = (rLo <= lo) and (rHi >= hi)
        tooCoarse = (rHi - rLo) > (span * 6)
        # zoomed far in: sample more densely
        if (not covers) or tooCoarse:
            datum.range = [lo - span, hi + span]
    instance.options.data.forEach(_cbkvi0_11)
# "y = ..." and "f(x) = ..." define the function on the right-hand side
def functionBody(raw):
    match = raw.match(regex("^\\s*(?:y|[a-zA-Z]\\s*\\(\\s*x\\s*\\))\\s*=\\s*(.+)$", ""))
    return match[1] if match else None
# "x = ..." and "g(y) = ..." are flipped functions of y
def flippedFunctionBody(raw):
    match = raw.match(regex("^\\s*(?:x|[a-zA-Z]\\s*\\(\\s*y\\s*\\))\\s*=\\s*(.+)$", ""))
    return match[1] if match else None
# Can function-plot draw this? true, or a message for the row (null = still typing, say nothing).
# (Half-typed input like "sin()" doesn't throw, it just returns NaN everywhere and breaks the plot.)
# input is the variable the function uses: x normally, y for flipped functions.
def checkPlottableFn(fn, input="x"):
    try:
        @arrow
        def _cbkvi0_12(v):
            out = functionPlot.$eval.builtIn({"fn": fn}, "fn", {[input]: v})
            return ((typeof(out)) == "number") and isFinite(out)
        const ok = [-2.3, -0.7, 0.5, 1.7, 3.1].some(_cbkvi0_12)
        return ok or None
    except Exception as err:
        const sym = undefinedSymbol(err)
        if not sym:
            return None
        if (sym == "x") and (input == "y"):
            return {"msg": "x = … can only use y (it's a flipped function)"}
        if (sym == "y") and (input == "x"):
            return {"msg": "y = … can only use x (try x = … for a function of y)"}
        if listStore[sym]:
            return {"msg": f"{sym} is a {listStore[sym].kind}; use polygon({sym}) to draw points"}
        if regex("^[a-zA-Z]$", "").test(sym):
            return {"msg": f"{sym} is not defined", "addVar": sym}
        return {"msg": f"{sym} is not defined"}
def polygonPoints(inner):
    name = inner.trim()
    if regex("^[a-zA-Z]$", "").test(name):
        const coll = listStore[name]
        if not coll:
            raise new Error(f"{name} is not defined")
        if not coll.points:
            raise new Error(f"polygon needs points, like {name} = [(0,0),(1,0),(1,1)]")
        return coll.items.map(lambda p: [*p])
    # polygon((0,0),(1,0),(1,1)) or polygon([(0,0),...])
    body = name if regex("^[\\[{].*[\\]}]$", "").test(name) else f"[{name}]"
    const coll = evalCollection(body, numberVars)
    if not coll.points:
        raise new Error("polygon needs points, like polygon((0,0),(1,0),(1,1))")
    return coll.items
def renderGraph():
    plotterEl = document.getElementById("plotter")
    if not plotterEl:
        return
    funcData = []
    plottedExprs = []
    persist()
    evaluateDefinitions()
    @arrow
    def _cbkvi0_13(e):
        if (not e.fn) or definitionOf(e.fn):
            return
        # definitions don't draw anything themselves
        src = e.fn.trim()
        flipped = False
        if src.includes("="):
            const body = functionBody(src)
            const flippedBody = None if body else flippedFunctionBody(src)
            if (not body) and (not flippedBody):
                rowInfo[e.id] = {"kind": "error", "msg": "Try y = …, f(x) = … or x = … to graph this"}
                return
            flipped = not (not flippedBody)
            src = (body or flippedBody).trim()
        polygon = src.match(regex("^polygon\\s*\\((.*)\\)$", "i"))
        if polygon:
            try:
                const points = polygonPoints(polygon[1])
                if points.length < 2:
                    raise new Error("polygon needs at least 2 points")
                rowInfo[e.id] = {"kind": "polygon", "n": points.length}
                points.push([*points[0]])
                funcData.push({"points": points, "fnType": "points", "graphType": "polyline", "color": e.color})
                plottedExprs.push(e)
            except Exception as err:
                const sym = undefinedSymbol(err)
                rowInfo[e.id] = {"kind": "error", "msg": f"{sym} is not defined" if sym else err.message}
        elif flipped and (not regex("[\\[{]", "").test(src)):
            # x = f(y): drawn as the curve (f(t), t), sampled over the visible y range
            const fn = normalizeMathNames(substituteVariables(src))
            const check = checkPlottableFn(fn, "y")
            if check != True:
                if check:
                    rowInfo[e.id] = {"kind": "error", **check}
                return
            funcData.push({"fnType": "parametric", "x": fn.replace(regex("\\by\\b", "g"), "t"), "y": "t", "range": [-10, 10], "sampler": "builtIn", "graphType": "polyline", "nSamples": 1000, "color": e.color})
            plottedExprs.push(e)
        elif (not regex("^polygon", "i").test(src)) and (not regex("[\\[{]", "").test(src)):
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
    expressions.forEach(_cbkvi0_13)
    # function-plot draws entry 0 first (at the bottom), so reverse them: the function at the top of the list is drawn on top!
    funcData.reverse()
    plottedExprs.reverse()
    updateRowExtras()
    if not plotterEl.offsetWidth:
        return
    # Graph mode isn't open yet
    try:
        instance = functionPlot({"target": "#plotter", "width": plotterEl.offsetWidth, "height": plotterEl.offsetHeight or 450, "grid": gridOn, **({"xAxis": {"domain": viewDomain.x}, "yAxis": {"domain": viewDomain.y}} if viewDomain else {}), "data": funcData if (funcData.length > 0) else [{"fn": "0", "sampler": "builtIn", "graphType": "polyline", "color": "transparent"}]})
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
    if (not inputEl) or (not target):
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
    if (calcExpr == "0") and (val != "."):
        calcExpr = val
    else:
        calcExpr += val
    updateCalcDisplay()
def clearCalc():
    calcExpr = "0"
    updateCalcDisplay()
def backCalc():
    calcExpr = calcExpr.slice(0, -1) if ((calcExpr.length > 1) and (calcExpr != "Error")) else "0"
    updateCalcDisplay()
def calcKey(e):
    if (((currentMode != "calc") or e.ctrlKey) or e.metaKey) or e.altKey:
        return
    if regex("^(INPUT|TEXTAREA|SELECT)$", "").test(e.target.tagName or "") and (e.target.id != "calc-display"):
        return
    k = e.key
    if regex("^[0-9.()+\\-*\\/]$", "").test(k):
        appendCalc(k)
    elif (k == "Enter") or (k == "="):
        e.preventDefault()
        solveCalc()
    elif k == "Backspace":
        backCalc()
    elif ((k == "Escape") or (k == "c")) or (k == "C"):
        clearCalc()
    else:
        return
def solveCalc():
    try:
        const sanitized = calcExpr.replace(regex("[^0-9+\\-*/().]", "g"), "")
        calcExpr = String(Function(f"'use strict'; return ({sanitized})")())
    except Exception as e:
        calcExpr = "Error"
    updateCalcDisplay()
# ==========================================
# INITIALIZATION ON DOM LOAD
# ==========================================
@arrow
def _cbkvi0_14():
    latexInput0 = document.getElementById("latex-input")
    if latexInput0 and ((typeof(window.__deltaLatex)) == "string"):
        latexInput0.value = window.__deltaLatex
    renderExpressionRows()
    renderGraph()
    latexInput = document.getElementById("latex-input")
    if latexInput:
        @arrow
        def _cbkvi0_15():
            renderLaTeX()
            persist()
            if window.OfficeShell:
                OfficeShell.sync()
        latexInput.addEventListener("input", _cbkvi0_15)
    if window.__deltaMode and (window.__deltaMode != "home"):
        switchMode(window.__deltaMode)
    resizeT = 0
    @arrow
    def _cbkvi0_16():
        clearTimeout(resizeT)
        @arrow
        def _cbkvi0_17():
            if currentMode == "graph":
                renderGraph()
        resizeT = setTimeout(_cbkvi0_17, 150)
    window.addEventListener("resize", _cbkvi0_16)
    document.addEventListener("keydown", calcKey)
    listEl = document.getElementById("expressions-list")
    if listEl:
        @arrow
        def _cbkvi0_18(ev):
            row = ev.target.closest(".expr-row")
            if row:
                focusedExprId = +row.dataset.id
        listEl.addEventListener("focusin", _cbkvi0_18)
        @arrow
        def _cbkvi0_19(ev):
            if (not ev.altKey) or ((ev.key != "ArrowUp") and (ev.key != "ArrowDown")):
                return
            row = ev.target.closest(".expr-row")
            if not row:
                return
            ev.preventDefault()
            id = +row.dataset.id
            moveExpression(id, expressions.findIndex(lambda e: e.id == id) + ((-1) if (ev.key == "ArrowUp") else 1))
            @arrow
            def _cbkvi0_20():
                if mathFields[id]:
                    mathFields[id].focus()
            setTimeout(_cbkvi0_20, 0)
        listEl.addEventListener("keydown", _cbkvi0_19)
document.addEventListener("DOMContentLoaded", _cbkvi0_14)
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
    @arrow
    def _cbkvi0_21(expr):
        row = document.createElement("div")
        row.className = "expr-row"
        row.dataset.id = expr.id
        row.innerHTML = ("\n            <span class=\"expr-grip\" title=\"Drag to reorder (the top function is drawn on top!)\"><svg viewBox=\"0 0 24 24\"><path d=\"M9 6h.01M15 6h.01M9 12h.01M15 12h.01M9 18h.01M15 18h.01\"/></svg></span>\n            <span class=\"expr-color-badge\" style=\"background: " + String(expr.color) + "\" onclick=\"openStylePopover(event, " + String(expr.id) + ")\"></span>\n            <span id=\"mq-input-" + String(expr.id) + "\" class=\"mq-math-field\" style=\"flex: 1; border: none; padding: 4px;\"></span>\n            " + String(f"<button class=\"expr-remove-btn\" title=\"Remove\" onclick=\"removeExpressionRow({expr.id})\"><svg viewBox=\"0 0 24 24\"><path d=\"M6 6l12 12M18 6L6 18\"/></svg></button>" if (expressions.length > 1) else "") + "\n            <div id=\"expr-extra-" + String(expr.id) + "\" class=\"expr-extra\" hidden></div>\n        ")
        listEl.appendChild(row)
        row.querySelector(".expr-grip").addEventListener("pointerdown", lambda ev: startRowDrag(ev, row))
        mathFieldEl = document.getElementById(f"mq-input-{expr.id}")
        mathField = MQ.MathField(mathFieldEl, {"autoCommands": "pi sqrt", "autoOperatorNames": MQ_FN_NAMES})
        mathField.latex(expr.latex if (expr.latex != undefined) else expr.fn)
        mathFields[expr.id] = mathField
        # Attach the edit handler after filling the field so loading it doesn't count as an edit
        def _cbkvi0_22(mf):
            if suppressMathEdit:
                return
            rawLatex = mf.latex()
            updateExpression(expr.id, convertLatexToMath(rawLatex), rawLatex)
        mathField.config({"handlers": {"edit": _cbkvi0_22}})
    expressions.forEach(_cbkvi0_21)
# LaTeX command -> function name the plotter knows
LATEX_FN_MAP = {"sin": "sin", "cos": "cos", "tan": "tan", "arcsin": "asin", "arccos": "acos", "arctan": "atan", "sinh": "sinh", "cosh": "cosh", "tanh": "tanh", "ln": "log", "log": "log10", "exp": "exp", "abs": "abs", "floor": "floor", "ceil": "ceil", "sign": "sign", "min": "min", "max": "max"}
# Reciprocal trig functions the plotter lacks
LATEX_RECIP_MAP = {"sec": "cos", "csc": "sin", "cot": "tan"}
# Turn MathQuill LaTeX (e.g. "\sin\left(2x\right)+\frac{1}{x}") into plain math ("sin(2x)+((1)/(x))")
def convertLatexToMath(latex):
    src = (latex or "").replace(regex("\\$", "g"), "").replace(regex("\\\\operatorname\\{([a-zA-Z]+)\\}", "g"), "\\$1")
    i = 0
    @arrow
    def _cbkvi0_23():
        while src[i] == " ":
            i += 1
    skipSpaces = _cbkvi0_23
    # A {braced group} or a single token
    @arrow
    def _cbkvi0_24():
        skipSpaces()
        if src[i] == "{":
            i += 1
            const out = parse("}")
            i += 1
            return out
        if src[i] == "\\":
            const m = regex("^\\\\([a-zA-Z]+|.)", "").exec(src.slice(i))
            i += m[0].length
            return command(m[1])
        js(r"""return src[i++] || '';""")
    readGroup = _cbkvi0_24
    # Argument of "\sin": "(...)" or a bare term like "2x" / "\pi"
    @arrow
    def _cbkvi0_25():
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
        while (i < src.length) and regex("[0-9.]", "").test(src[i]):
            js(r"""out += src[i++];""")
        if src[i] == "\\":
            out += readGroup()
        elif regex("[a-zA-Z]", "").test(src[i] or ""):
            js(r"""out += src[i++];""")
        return out
    readFnArg = _cbkvi0_25
    def command(name):
        if ((name == "frac") or (name == "dfrac")) or (name == "tfrac"):
            const num = readGroup()
            const den = readGroup()
            return f"(({num})/({den}))"
        if name == "sqrt":
            let index = None
            if src[i] == "[":
                i += 1
                index = parse("]")
                i += 1
            const radicand = readGroup()
            return f"nthRoot({radicand},{index})" if index else f"sqrt({radicand})"
        if name == "left":
            if src[i] == "|":
                i += 1
                const out = parse("|")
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
            let power = None
            skipSpaces()
            if src[i] == "^":
                i += 1
                power = readGroup()
            const arg = readFnArg()
            const call = f"(1/{LATEX_RECIP_MAP[name]}({arg}))" if LATEX_RECIP_MAP[name] else f"{LATEX_FN_MAP[name]}({arg})"
            return (" " + (f"({call})^({power})" if power else call)) + " "
        if ((name == "cdot") or (name == "times")) or (name == "ast"):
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
        if ((((name == " ") or (name == ",")) or (name == ";")) or (name == ":")) or (name == "!"):
            return " "
        return name
    def parse(end):
        out = ""
        while (i < src.length) and (src[i] != end):
            const c = src[i]
            if c == "\\":
                const m = regex("^\\\\([a-zA-Z]+|.)", "").exec(src.slice(i))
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
                if regex("[a-zA-Z]", "").test(c) and regex("[a-zA-Z]", "").test(src[i] or ""):
                    out += " "
        return out
    return parse(None).replace(regex("\\s+", "g"), " ").replace(regex("\\s*([()+\\-*/^,=])\\s*", "g"), "$1").trim()
# Spell constants and functions the way the plotter expects
def normalizeMathNames(fnStr):
    return fnStr.replace(regex("(?<![a-zA-Z_])pi(?![a-zA-Z_(])", "g"), "PI").replace(regex("(?<![a-zA-Z_])e(?![a-zA-Z_(])", "g"), "E").replace(regex("(?<![a-zA-Z_])ln(?=\\s*\\()", "g"), "log").replace(regex("(?<![a-zA-Z_])arc(sin|cos|tan)(?=\\s*\\()", "g"), "a$1")
def preprocessFractionalExponents(fnStr):
    if not fnStr:
        return ""
    cleaned = fnStr
    cleaned = cleaned.replace(regex("\\^{?([0-9.]+)\\/([0-9.]+)}?", "g"), "^($1/$2)")
    @arrow
    def _cbkvi0_26(match, base, num, den):
        n = parseFloat(num)
        d = parseFloat(den)
        if (not isNaN(n)) and (not isNaN(d)):
            return f"((abs({base}))^(1/{d}))^{n}"
        return match
    cleaned = cleaned.replace(regex("([a-zA-Z0-9_()]+)\\^\\(\\(?([0-9.]+)\\)?\\/\\(?([0-9.]+)\\)?\\)", "g"), _cbkvi0_26)
    return cleaned
def substituteVariables(fnStr):
    if not fnStr:
        return ""
    substituted = fnStr.replace(regex("\\$", "g"), "").trim()
    js(r"""Object.entries(numberVars).forEach(([name, value]) => {
        const regex_ = new RegExp(`\\b${name}\\b`, 'g');
        substituted = substituted.replace(regex_, `(${value})`);
    });""")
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
    hx = ((xs[1] - xs[0]) / 2) * factor
    hy = ((ys[1] - ys[0]) / 2) * factor
    viewDomain = {"x": [cx - hx, cx + hx], "y": [cy - hy, cy + hy]}
    renderGraph()
def resetView():
    viewDomain = None
    renderGraph()
def toggleGrid():
    gridOn = not gridOn
    renderGraph()
def nextFreeLetter():
    used = new Set(expressions.map(lambda e: (definitionOf(e.fn) or {}).name).filter(Boolean))
    return "abcdefghijklmnopqrstuvw".split("").find(lambda c: not used.has(c)) or "a"
# Draw the graph as a picture: SVG text with the colors written into every shape
def graphSvgText():
    svg = document.querySelector("#plotter svg")
    if not svg:
        return None
    clone = svg.cloneNode(True)
    a = svg.querySelectorAll("*")
    b = clone.querySelectorAll("*")
    keys = ["fill", "fill-opacity", "stroke", "stroke-width", "stroke-opacity", "stroke-dasharray", "stroke-linecap", "font-size", "font-family", "opacity", "shape-rendering"]
    @arrow
    def _cbkvi0_27(el, i):
        cs = getComputedStyle(el)
        @arrow
        def _cbkvi0_28(k):
            v = cs.getPropertyValue(k)
            if v:
                b[i].style.setProperty(k, v)
        keys.forEach(_cbkvi0_28)
    a.forEach(_cbkvi0_27)
    w = svg.clientWidth or svg.getBoundingClientRect().width
    h = svg.clientHeight or svg.getBoundingClientRect().height
    clone.setAttribute("xmlns", "http://www.w3.org/2000/svg")
    clone.setAttribute("width", w)
    clone.setAttribute("height", h)
    clone.setAttribute("viewBox", (("0 0 " + w) + " ") + h)
    bg = document.createElementNS("http://www.w3.org/2000/svg", "rect")
    bg.setAttribute("width", w)
    bg.setAttribute("height", h)
    bg.setAttribute("fill", "#ffffff")
    clone.insertBefore(bg, clone.firstChild)
    return {"text": new XMLSerializer().serializeToString(clone), "w": w, "h": h}
def saveBlob(blob, name):
    a = document.createElement("a")
    a.href = URL.createObjectURL(blob)
    a.download = name
    document.body.appendChild(a)
    a.click()
    a.remove()
    setTimeout(lambda: URL.revokeObjectURL(a.href), 4000)
def exportGraph(kind):
    g = graphSvgText()
    if not g:
        return False
    if kind == "svg":
        saveBlob(new Blob([g.text], {"type": "image/svg+xml"}), "delta-graph.svg")
        return True
    img = new Image()
    @arrow
    def _cbkvi0_29():
        c = document.createElement("canvas")
        c.width = g.w * 2
        c.height = g.h * 2
        ctx = c.getContext("2d")
        ctx.fillStyle = "#fff"
        ctx.fillRect(0, 0, c.width, c.height)
        ctx.drawImage(img, 0, 0, c.width, c.height)
        c.toBlob(lambda bl: bl and saveBlob(bl, "delta-graph.png"), "image/png")
    img.onload = _cbkvi0_29
    img.src = "data:image/svg+xml;charset=utf-8," + encodeURIComponent(g.text)
    return True
# Files: a .delta file is the whole workspace as JSON
def exportWorkspace():
    saveBlob(new Blob([JSON.stringify(workspaceData(), None, 2)], {"type": "application/json"}), "workspace.delta")
def importWorkspaceText(text):
    try:
        const d = JSON.parse(text)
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
    t.value = (t.value.slice(0, a) + text) + t.value.slice(b)
    at = a + (snippet.indexOf("@") if ((snippet.indexOf("@") >= 0) and (not chosen)) else text.length)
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
window.Delta = {"mode": lambda: currentMode, "switchMode": switchMode, "addExpressionRow": addExpressionRow, "addSliderRow": addSliderRow, "nextFreeLetter": nextFreeLetter, "removeExpressionRow": removeExpressionRow, "expressions": lambda: expressions, "renderGraph": renderGraph, "zoomGraph": zoomGraph, "resetView": resetView, "toggleGrid": toggleGrid, "grid": lambda: gridOn, "exportGraph": exportGraph, "exportWorkspace": exportWorkspace, "importWorkspaceText": importWorkspaceText, "newWorkspace": newWorkspace, "insertLatex": insertLatex, "setLatex": setLatex, "latexText": latexText, "clearCalc": clearCalc, "backCalc": backCalc, "appendCalc": appendCalc, "solveCalc": solveCalc, "calc": lambda: calcExpr, "moveExpression": moveExpression, "focusedId": lambda: focusedExprId, "workspaceData": workspaceData, "instance": lambda: instance}
# ==========================================
# REORDERING (the function at the top of the list is drawn on top of the others!)
# ==========================================
def moveExpression(id, to):
    from_ = expressions.findIndex(lambda e: e.id == id)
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
    @arrow
    def _cbkvi0_30(e):
        others = Array.from(list.children).filter(lambda r: r != row)
        before = None
        for r in others:
            const b = r.getBoundingClientRect()
            if e.clientY < (b.top + (b.height / 2)):
                before = r
                break
        if before != row.nextSibling:
            list.insertBefore(row, before)
        # scroll the list when the pointer nears its edge
        box = list.parentNode.getBoundingClientRect()
        if e.clientY < (box.top + 24):
            list.parentNode.scrollTop -= 12
        elif e.clientY > (box.bottom - 24):
            list.parentNode.scrollTop += 12
    move = _cbkvi0_30
    @arrow
    def _cbkvi0_31():
        document.removeEventListener("pointermove", move)
        document.removeEventListener("pointerup", end)
        document.removeEventListener("pointercancel", end)
        row.classList.remove("dragging")
        list.classList.remove("dragging-list")
        byId = new Map(expressions.map(lambda e: [e.id, e]))
        next = Array.from(list.children).map(lambda r: byId.get(+r.dataset.id)).filter(Boolean)
        if (next.length == expressions.length) and next.some(lambda e, i: e != expressions[i]):
            expressions = next
            renderExpressionRows()
            renderGraph()
    end = _cbkvi0_31
    document.addEventListener("pointermove", move)
    document.addEventListener("pointerup", end)
    document.addEventListener("pointercancel", end)
