# radix: js
# Imbuer, extras from the GitHub issues (part 1): insert many rows or columns at once (#6), "Pull to…" (#8) and a graphical F4 button for fixed references (#11).
# Everything here sits beside the existing code: it uses the app's own globals (rng, sh, change, structuralChange, applyFill, openMenu, promptDialog) and never changes how a sheet is saved.
def fn_np5v():
    use strict
    X = (window.ImbuerXL := window.ImbuerXL or {})
    def parseA1(t):
        m = regex(r"^\$?([A-Za-z]{1,3})\$?(\d+)$", "").exec(String(t).trim())
        return {"r": +m[2], "c": colIdx(m[1].toUpperCase())} if m else None
    # ---------- #6: insert a number of rows or columns ----------
    async def askCount(title, label):
        v = await promptDialog(title, label, "1", "Type a number from 1 to 1000.")
        if v is null:
            return 0
        n = Math.round(+v)
        if not (n >= 1 and n <= 1000):
            toast("Type a number from 1 to 1000!")
            return 0
        return n
    async def insert_rows(where):
        R = rng()
        s = sh()
        n = await askCount("Insert rows " + where, "How many rows?")
        if not n:
            return
        if s.rows + n > MAX_ROWS:
            toast("That would go past " + MAX_ROWS + " rows!")
            return
        at = lastRow() + 1 if where == "end" else (R.r0 if where == "above" else R.r1 + 1)
        def change_fn():
            structuralChange("row", at, n)
            if where == "end" and limitedOn():
                sh().limR = Math.min(sh().rows, at - 1 + n)
        change(change_fn, {"rebuild": True})
        toast("Inserted " + n + " row" + ("s" if n > 1 else "") + (" at the end!" if where == "end" else " " + where + "!"))
    X.insertRows = insert_rows
    async def insert_cols(where):
        R = rng()
        s = sh()
        n = await askCount("Add columns" if where == "end" else "Insert columns " + where, "How many columns?")
        if not n:
            return
        if s.cols + n > MAX_COLS:
            toast("That would go past " + MAX_COLS + " columns!")
            return
        at = lastCol() + 1 if where == "end" else (R.c0 if where == "left" else R.c1 + 1)
        def change_fn_2():
            structuralChange("col", at, n)
            if where == "end" and limitedOn():
                sh().limC = Math.min(sh().cols, at + n)
        change(change_fn_2, {"rebuild": True})
        toast(("Added " if where == "end" else "Inserted ") + n + " column" + ("s" if n > 1 else "") + "!")
    X.insertCols = insert_cols
    # right-click the + at the end of the columns or rows
    def on_contextmenu(e):
        t = e.target.closest and e.target.closest(".addc, .addr")
        if not t:
            return
        e.preventDefault()
        e.stopPropagation()
        col = t.classList.contains("addc")
        def run_2():
            return X.insertCols("end") if col else X.insertRows("end")
        openMenu(None, [{"label": "Add Several Columns…" if col else "Add Several Rows…", "icon": "insertRow", "run": run_2}], {"point": {"x": e.clientX, "y": e.clientY}})
    document.addEventListener("contextmenu", on_contextmenu, True)
    # ---------- #8: pull the selection to a cell you type ----------
    async def pull_to():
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
        toast("Pulled to " + getColumnName(T.c1) + T.r1 + "!")
    X.pullTo = pull_to
    def on_contextmenu_2(e):
        if not (e.target.closest and e.target.closest("#fill-handle")):
            return
        e.preventDefault()
        e.stopPropagation()
        openMenu(None, [{"label": "Pull to…", "icon": "fillDown", "run": X.pullTo}], {"point": {"x": e.clientX, "y": e.clientY}})
    document.addEventListener("contextmenu", on_contextmenu_2, True)
    # ---------- #11: a button for F4 ----------
    # Lock on = the reference under the caret (and the ones you point at with the mouse) are fixed, in the chosen way. Lock off = back to a moving (relative) reference.
    fix = (X.fix := {"on": False, "mode": "both"})
    def refAt(inp, pos):
        refs = FormulaEngine.refsIn(inp.value)
        def find_x(x):
            return pos >= x.s and pos <= x.e and x.ref.kind == "cell"
        return refs.find(find_x)
    def restyle(inp, hit, on):
        bang = hit.text.lastIndexOf("!")
        pre = hit.text.slice(0, bang + 1) if bang >= 0 else ""
        m = regex(r"^\$?([A-Za-z]+)\$?(\d+)$", "").exec(hit.text.slice(pre.length))
        if not m:
            return None
        nb = ("$" if on and fix.mode != "row" else "") + m[1] + ("$" if on and fix.mode != "col" else "") + m[2]
        inp.value = inp.value.slice(0, hit.s) + pre + nb + inp.value.slice(hit.e)
        end = hit.s + pre.length + nb.length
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
            m.textContent = "$A$1" if fix.mode == "both" else ("$A1" if fix.mode == "col" else "A$1")
            m.title = "What gets fixed: " + ("column and row" if fix.mode == "both" else ("the column only" if fix.mode == "col" else "the row only")) + " (click to change)"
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
        fix.mode = "col" if fix.mode == "both" else ("row" if fix.mode == "col" else "both")
        paintFix()
        if fix.on and isEditing():
            inp = activeInput()
            hit = refAt(inp, inp.selectionStart)
            if hit:
                restyle(inp, hit, True)
            inp.focus()
    def init():
        b = document.getElementById("fx-fix")
        m = document.getElementById("fx-fixmode")
        if not b or not m:
            return
        def each_x(x):
            def on_mousedown(e):
                return e.preventDefault()
            return x.addEventListener("mousedown", on_mousedown)
        [b, m].forEach(each_x)
        # keep the caret where it is in the formula
        b.addEventListener("click", toggleFix)
        m.addEventListener("click", cycleMode)
        paintFix()
        # references you point at with the mouse come in fixed when the lock is on
        orig = window.insertPointRef
        if typeof(orig) == "function":
            @function
            def insert_point_ref(R, si):
                global pointRef
                orig.apply(this, arguments)
                if fix.on and pointRef:
                    inp = activeInput()
                    hit = refAt(inp, pointRef.e - 1)
                    if hit and hit.s >= pointRef.s:
                        end = restyle(inp, hit, True)
                        if end != None:
                            pointRef = {"s": pointRef.s, "e": end, "R": R, "si": si}
            window.insertPointRef = insert_point_ref
    if document.readyState == "loading":
        document.addEventListener("DOMContentLoaded", init)
    else:
        init()
fn_np5v()
# ---------- #13: the new way to write references ----------
# C@(row+1)       column C, the row of this cell plus one (moves when copied)
# column_C        the whole column C       row_2   the whole row 2
# sheet_name.A1   a cell on another sheet  (one-word sheet names, underscores instead of spaces)
# These are turned into the normal syntax (C5, C:C, sheet_name!A1) just before the sheet is worked out, so nothing saved changes.
def fn_np5v_2():
    use strict
    FE = window.FormulaEngine
    if not FE or FE.__xl:
        return
    FE.__xl = True
    def colName(i):
        return FE.indexToCol(i)
    def translate(f, row, col, names):
        if typeof(f) != "string" or f[0] != "=" or not regex(r"[@_.]", "").test(f):
            return f
        # keep text in "quotes" as it is
        def map_part(part, i):
            if i % 2:
                return part
            def replace_m(m, c, ex):
                # C@(row+1)
                e = ex.replace(regex(r"\brow\b", "gi"), String(row)).replace(regex(r"\bcol(?:umn)?\b", "gi"), String(col + 1))
                if not regex(r"^[\d+\-*\s]+$", "").test(e):
                    return m
                let v
                try:
                    v = Function("\"use strict\";return (" + e + ")")()
                except Exception as x:
                    return m
                return c + Math.round(v) if Number.isFinite(v) and v >= 1 else "#REF!"
            part = part.replace(regex(r"(\$?[A-Za-z]{1,3})@\(\s*([^()]*?)\s*\)", "g"), replace_m)
            def replace_m_2(m, c):
                return c + row
            part = part.replace(regex(r"(\$?[A-Za-z]{1,3})@(row)\b", "gi"), replace_m_2)
            # C@row
            def replace_m_3(m, c):
                return c.toUpperCase() + ":" + c.toUpperCase()
            part = part.replace(regex(r"\bcolumn_([A-Za-z]{1,3})\b", "gi"), replace_m_3)
            def replace_m_4(m, n):
                return n + ":" + n
            part = part.replace(regex(r"\brow_(\d+)\b", "gi"), replace_m_4)
            def replace_m_5(m, sn, ref):
                return names.get(sn.toLowerCase()) + "!" + ref if names.has(sn.toLowerCase()) else m
            part = part.replace(regex(r"\b([A-Za-z_][A-Za-z0-9_]*)\.(\$?[A-Za-z]{1,3}\$?\d+)\b", "g"), replace_m_5)
            # sheet_name.A1
            return part
        return f.split(regex(r'("(?:[^"]|"")*")', "")).map(map_part).join("")
    orig = FE.evaluateWorkbook
    @function
    def evaluate_workbook(sheets):
        names = Map()
        def each_s(s):
            if regex(r"^[A-Za-z_][A-Za-z0-9_]*$", "").test(s.name):
                names.set(s.name.toLowerCase(), s.name)
        sheets.forEach(each_s)
        def map_s(s):
            data = s.data
            changed = False
            for id in Object.keys(s.data):
                v = s.data[id]
                if typeof(v) == "string" and v[0] == "=" and regex(r"[@_.]", "").test(v):
                    p = FE.parseCellRef(id)
                    if not p:
                        continue
                    t = translate(v, p.row, p.col, names)
                    if t != v:
                        if not changed:
                            data = Object.assign({}, s.data)
                            changed = True
                        data[id] = t
            return Object.assign({}, s, {"data": data}) if changed else s
        fixed = sheets.map(map_s)
        return orig.call(this, fixed)
    FE.evaluateWorkbook = evaluate_workbook
    FE.translateRefs = translate
fn_np5v_2()
