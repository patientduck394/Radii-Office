# radix: js
# Imbuer, extras from the GitHub issues (part 1): insert many rows or columns at once (#6), "Pull to…" (#8) and a graphical F4 button for fixed references (#11).
# Everything here sits beside the existing code: it uses the app's own globals (rng, sh, change, structuralChange, applyFill, openMenu, promptDialog) and never changes how a sheet is saved.
def _cbnp5v_1():
    js("'use strict'")
    js(r"""const X = (window.ImbuerXL = window.ImbuerXL || {});""")
    declare X
    @arrow
    def _cbnp5v_2(t):
        m = regex("^\\$?([A-Za-z]{1,3})\\$?(\\d+)$", "").exec(String(t).trim())
        return {"r": +m[2], "c": colIdx(m[1].toUpperCase())} if m else None
    parseA1 = _cbnp5v_2
    # ---------- #6: insert a number of rows or columns ----------
    async def askCount(title, label):
        v = await promptDialog(title, label, "1", "Type a number from 1 to 1000.")
        if v is null:
            return 0
        n = Math.round(+v)
        if not ((n >= 1) and (n <= 1000)):
            toast("Type a number from 1 to 1000!")
            return 0
        return n
    @arrow
    async def _cbnp5v_3(where):
        R = rng()
        s = sh()
        n = await askCount("Insert rows " + where, "How many rows?")
        if not n:
            return
        if (s.rows + n) > MAX_ROWS:
            toast(("That would go past " + MAX_ROWS) + " rows!")
            return
        at = (lastRow() + 1) if (where == "end") else (R.r0 if (where == "above") else (R.r1 + 1))
        @arrow
        def _cbnp5v_4():
            structuralChange("row", at, n)
            if (where == "end") and limitedOn():
                sh().limR = Math.min(sh().rows, (at - 1) + n)
        change(_cbnp5v_4, {"rebuild": True})
        toast(((("Inserted " + n) + " row") + ("s" if (n > 1) else "")) + (" at the end!" if (where == "end") else ((" " + where) + "!")))
    X.insertRows = _cbnp5v_3
    @arrow
    async def _cbnp5v_5(where):
        R = rng()
        s = sh()
        n = await askCount("Add columns" if (where == "end") else ("Insert columns " + where), "How many columns?")
        if not n:
            return
        if (s.cols + n) > MAX_COLS:
            toast(("That would go past " + MAX_COLS) + " columns!")
            return
        at = (lastCol() + 1) if (where == "end") else (R.c0 if (where == "left") else (R.c1 + 1))
        @arrow
        def _cbnp5v_6():
            structuralChange("col", at, n)
            if (where == "end") and limitedOn():
                sh().limC = Math.min(sh().cols, at + n)
        change(_cbnp5v_6, {"rebuild": True})
        toast((((("Added " if (where == "end") else "Inserted ") + n) + " column") + ("s" if (n > 1) else "")) + "!")
    X.insertCols = _cbnp5v_5
    # right-click the + at the end of the columns or rows
    @arrow
    def _cbnp5v_7(e):
        t = e.target.closest and e.target.closest(".addc, .addr")
        if not t:
            return
        e.preventDefault()
        e.stopPropagation()
        col = t.classList.contains("addc")
        openMenu(None, [{"label": "Add Several Columns…" if col else "Add Several Rows…", "icon": "insertRow", "run": lambda: X.insertCols("end") if col else X.insertRows("end")}], {"point": {"x": e.clientX, "y": e.clientY}})
    document.addEventListener("contextmenu", _cbnp5v_7, True)
    # ---------- #8: pull the selection to a cell you type ----------
    @arrow
    async def _cbnp5v_8():
        S = rng()
        s = sh()
        v = await promptDialog("Pull to…", "Pull the selection to which cell? (like B20)", "", "Formulas move with it, just like dragging the corner dot. Pull down, up, left or right.")
        if not v:
            return
        t = parseA1(v)
        if not t:
            toast("Type a cell like B20!")
            return
        below = t.r - S.r1
        above = S.r0 - t.r
        right = t.c - S.c1
        left = S.c0 - t.c
        best = Math.max(below, above, right, left)
        if best <= 0:
            toast("Pick a cell below, above, left or right of the selection!")
            return
        T = {**S}
        if best == below:
            T.r1 = Math.min(t.r, s.rows)
        elif best == above:
            T.r0 = Math.max(1, t.r)
        elif best == right:
            T.c1 = Math.min(t.c, s.cols - 1)
        else:
            T.c0 = Math.max(0, t.c)
        applyFill(S, T)
        toast((("Pulled to " + getColumnName(T.c1)) + T.r1) + "!")
    X.pullTo = _cbnp5v_8
    @arrow
    def _cbnp5v_9(e):
        if not (e.target.closest and e.target.closest("#fill-handle")):
            return
        e.preventDefault()
        e.stopPropagation()
        openMenu(None, [{"label": "Pull to…", "icon": "fillDown", "run": X.pullTo}], {"point": {"x": e.clientX, "y": e.clientY}})
    document.addEventListener("contextmenu", _cbnp5v_9, True)
    # ---------- #11: a button for F4 ----------
    # Lock on = the reference under the caret (and the ones you point at with the mouse) are fixed, in the chosen way. Lock off = back to a moving (relative) reference.
    js(r"""const fix = (X.fix = { on: false, mode: 'both' });""")
    declare fix
    @arrow
    def _cbnp5v_10(inp, pos):
        refs = FormulaEngine.refsIn(inp.value)
        return refs.find(lambda x: ((pos >= x.s) and (pos <= x.e)) and (x.ref.kind == "cell"))
    refAt = _cbnp5v_10
    def restyle(inp, hit, on):
        bang = hit.text.lastIndexOf("!")
        pre = hit.text.slice(0, bang + 1) if (bang >= 0) else ""
        m = regex("^\\$?([A-Za-z]+)\\$?(\\d+)$", "").exec(hit.text.slice(pre.length))
        if not m:
            return None
        nb = ((("$" if (on and (fix.mode != "row")) else "") + m[1]) + ("$" if (on and (fix.mode != "col")) else "")) + m[2]
        inp.value = ((inp.value.slice(0, hit.s) + pre) + nb) + inp.value.slice(hit.e)
        end = (hit.s + pre.length) + nb.length
        inp.setSelectionRange(end, end)
        edInput(inp.id == "formula-input")
        return end
    def paintFix():
        b = document.getElementById("fx-fix")
        m = document.getElementById("fx-fixmode")
        if b:
            b.classList.toggle("on", fix.on)
            b.title = "Fixed reference mode is on: references stay put when you copy or drag. Click to go back to moving references." if fix.on else "Click to fix the reference you are typing (like F4), then use the button beside it to choose what to fix."
        if m:
            m.textContent = "$A$1" if (fix.mode == "both") else ("$A1" if (fix.mode == "col") else "A$1")
            m.title = ("What gets fixed: " + ("column and row" if (fix.mode == "both") else ("the column only" if (fix.mode == "col") else "the row only"))) + " (click to change)"
    def toggleFix():
        if not isEditing():
            toast("Type a formula first, then click the lock to fix a reference!")
            return
        fix.on = not fix.on
        paintFix()
        inp = activeInput()
        hit = refAt(inp, inp.selectionStart)
        if hit:
            restyle(inp, hit, fix.on)
        inp.focus()
    def cycleMode():
        fix.mode = "col" if (fix.mode == "both") else ("row" if (fix.mode == "col") else "both")
        paintFix()
        if fix.on and isEditing():
            const inp = activeInput()
            const hit = refAt(inp, inp.selectionStart)
            if hit:
                restyle(inp, hit, True)
            inp.focus()
    def init():
        b = document.getElementById("fx-fix")
        m = document.getElementById("fx-fixmode")
        if (not b) or (not m):
            return
        [b, m].forEach(lambda x: x.addEventListener("mousedown", lambda e: e.preventDefault()))
        # keep the caret where it is in the formula
        b.addEventListener("click", toggleFix)
        m.addEventListener("click", cycleMode)
        paintFix()
        # references you point at with the mouse come in fixed when the lock is on
        orig = window.insertPointRef
        if (typeof(orig)) == "function":
            def _cbnp5v_11(R, si):
                global pointRef
                orig.apply(this, arguments)
                if fix.on and pointRef:
                    const inp = activeInput()
                    const hit = refAt(inp, pointRef.e - 1)
                    if hit and (hit.s >= pointRef.s):
                        const end = restyle(inp, hit, True)
                        if end != None:
                            pointRef = {"s": pointRef.s, "e": end, "R": R, "si": si}
            window.insertPointRef = _cbnp5v_11
    if document.readyState == "loading":
        document.addEventListener("DOMContentLoaded", init)
    else:
        init()
_cbnp5v_1()
# ---------- #13: the new way to write references ----------
# C@(row+1)       column C, the row of this cell plus one (moves when copied)
# column_C        the whole column C       row_2   the whole row 2
# sheet_name.A1   a cell on another sheet  (one-word sheet names, underscores instead of spaces)
# These are turned into the normal syntax (C5, C:C, sheet_name!A1) just before the sheet is worked out, so nothing saved changes.
def _cbnp5v_12():
    js("'use strict'")
    FE = window.FormulaEngine
    if (not FE) or FE.__xl:
        return
    FE.__xl = True
    colName = lambda i: FE.indexToCol(i)
    def translate(f, row, col, names):
        if (((typeof(f)) != "string") or (f[0] != "=")) or (not regex("[@_.]", "").test(f)):
            return f
        # keep text in "quotes" as it is
        @arrow
        def _cbnp5v_13(part, i):
            if i % 2:
                return part
            @arrow
            def _cbnp5v_14(m, c, ex):
                # C@(row+1)
                e = ex.replace(regex("\\brow\\b", "gi"), String(row)).replace(regex("\\bcol(?:umn)?\\b", "gi"), String(col + 1))
                if not regex("^[\\d+\\-*\\s]+$", "").test(e):
                    return m
                let v
                try:
                    v = Function(("\"use strict\";return (" + e) + ")")()
                except Exception as x:
                    return m
                return (c + Math.round(v)) if (Number.isFinite(v) and (v >= 1)) else "#REF!"
            part = part.replace(regex("(\\$?[A-Za-z]{1,3})@\\(\\s*([^()]*?)\\s*\\)", "g"), _cbnp5v_14)
            part = part.replace(regex("(\\$?[A-Za-z]{1,3})@(row)\\b", "gi"), lambda m, c: c + row)
            # C@row
            part = part.replace(regex("\\bcolumn_([A-Za-z]{1,3})\\b", "gi"), lambda m, c: (c.toUpperCase() + ":") + c.toUpperCase())
            part = part.replace(regex("\\brow_(\\d+)\\b", "gi"), lambda m, n: (n + ":") + n)
            part = part.replace(regex("\\b([A-Za-z_][A-Za-z0-9_]*)\\.(\\$?[A-Za-z]{1,3}\\$?\\d+)\\b", "g"), lambda m, sn, ref: ((names.get(sn.toLowerCase()) + "!") + ref) if names.has(sn.toLowerCase()) else m)
            # sheet_name.A1
            return part
        return f.split(regex("(\"(?:[^\"]|\"\")*\")", "")).map(_cbnp5v_13).join("")
    orig = FE.evaluateWorkbook
    def _cbnp5v_15(sheets):
        names = new Map()
        @arrow
        def _cbnp5v_16(s):
            if regex("^[A-Za-z_][A-Za-z0-9_]*$", "").test(s.name):
                names.set(s.name.toLowerCase(), s.name)
        sheets.forEach(_cbnp5v_16)
        @arrow
        def _cbnp5v_17(s):
            data = s.data
            changed = False
            for id in Object.keys(s.data):
                const v = s.data[id]
                if (((typeof(v)) == "string") and (v[0] == "=")) and regex("[@_.]", "").test(v):
                    const p = FE.parseCellRef(id)
                    if not p:
                        continue
                    const t = translate(v, p.row, p.col, names)
                    if t != v:
                        if not changed:
                            data = Object.assign({}, s.data)
                            changed = True
                        data[id] = t
            return Object.assign({}, s, {"data": data}) if changed else s
        fixed = sheets.map(_cbnp5v_17)
        return orig.call(this, fixed)
    FE.evaluateWorkbook = _cbnp5v_15
    FE.translateRefs = translate
_cbnp5v_12()
