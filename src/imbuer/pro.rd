# radix: js
# pro.js: what Excel, Numbers and LibreOffice Calc have that Imbuer didn't!
#   Data Validation   dropdown lists, number / date / text-length / custom rules, input messages, error alerts, Circle Invalid Data
#   Hyperlinks        links on any cell (web, email, or a place in this workbook), Ctrl/Cmd+K, Ctrl/Cmd+click to follow, HYPERLINK()
#   Pivot Tables      summarize a table by rows (and columns) into a new sheet, and refresh it
#   Goal Seek         find the input that makes a formula give the answer you want
#   Merge Cells       Merge & Center, Merge Across, Unmerge
# (Loaded after features.js: everything lives in the sheet, so undo, save and sharing all keep it!)
def _cbnclm_1():
    js("'use strict'")
    if ((typeof(book)) == "undefined") or ((typeof(registerCommands)) != "function"):
        return
    $ = lambda id: document.getElementById(id)
    esc = lambda s: escapeHtml(String("" if (s == None) else s))
    @arrow
    def _cbnclm_2(s):
        if not s.validation:
            s.validation = []
        if not s.merges:
            s.merges = []
        if not s.links:
            s.links = {}
        return s
    ensure = _cbnclm_2
    inR = lambda R, r, c: (((r >= R.r0) and (r <= R.r1)) and (c >= R.c0)) and (c <= R.c1)
    # ======================================================================
    # ICONS
    # ======================================================================
    Object.assign(ICONS, {"validation": "<rect x=\"3\" y=\"4\" width=\"14\" height=\"6\" rx=\"1.5\"/><path d=\"M6 7h6\"/><path d=\"M5 14l3 3 6-7\"/><path d=\"M13.5 6.5l1.3 1.3 2.2-2.6\"/>", "link": "<path d=\"M10 14a4 4 0 005.7 0l3-3a4 4 0 00-5.7-5.7l-1 1\"/><path d=\"M14 10a4 4 0 00-5.7 0l-3 3a4 4 0 005.7 5.7l1-1\"/>", "pivot": "<rect x=\"3\" y=\"3\" width=\"18\" height=\"18\" rx=\"2\"/><path d=\"M3 9h18M9 3v18\"/><path d=\"M12.5 13h5M12.5 17h5\"/>", "goalseek": "<circle cx=\"12\" cy=\"12\" r=\"8\"/><circle cx=\"12\" cy=\"12\" r=\"4\"/><circle cx=\"12\" cy=\"12\" r=\"0.8\" fill=\"currentColor\"/><path d=\"M20 4l-6 6\"/>", "merge": "<rect x=\"3\" y=\"6\" width=\"18\" height=\"12\" rx=\"1.5\"/><path d=\"M8 12h8M8 12l2-2M8 12l2 2M16 12l-2-2M16 12l-2 2\"/>", "circleBad": "<ellipse cx=\"12\" cy=\"12\" rx=\"9\" ry=\"6\"/><path d=\"M9.5 10l5 4M14.5 10l-5 4\"/>"})
    # ======================================================================
    # DATA VALIDATION
    # ======================================================================
    OPS = [["between", "between"], ["notBetween", "not between"], ["eq", "equal to"], ["ne", "not equal to"], ["gt", "greater than"], ["lt", "less than"], ["gte", "greater than or equal to"], ["lte", "less than or equal to"]]
    TYPES = [["any", "Any value"], ["list", "List"], ["whole", "Whole number"], ["decimal", "Decimal"], ["date", "Date"], ["length", "Text length"], ["custom", "Custom formula"]]
    bypass = False
    circles = False
    def ruleAt(r, c, s):
        s = ensure(s or sh())
        cfor let i = s.validation.length - 1; i >= 0; i -= 1:
            if inR(s.validation[i].range, r, c):
                return s.validation[i]
        return None
    # the items of a list rule: "Yes,No,Maybe" typed in, or a range like =$A$1:$A$5 / =Sheet2!A1:A9
    def listItems(rule):
        src = String(rule.list or "").trim()
        if not src:
            return []
        if ((src[0] == "@") and window.ImbuerXL) and ImbuerXL.listItemsOf:
            return ImbuerXL.listItemsOf(src)
        # named lists (xl-lists.js)
        if src[0] != "=":
            return src.split(",").map(lambda x: x.trim()).filter(lambda x: x != "")
        body = src.slice(1).trim()
        sheetName = None
        ref = body
        bang = body.lastIndexOf("!")
        if bang >= 0:
            sheetName = body.slice(0, bang).replace(regex("^'|'$", "g"), "")
            ref = body.slice(bang + 1)
        parts = ref.replace(regex("\\$", "g"), "").split(":")
        a = parseCellId(parts[0])
        b = parseCellId(parts[1] or parts[0])
        if ((not a) or (not b)) or isNaN(a.row):
            return []
        si = book.sheets.findIndex(lambda x: x.name == sheetName) if sheetName else book.active
        if si < 0:
            return []
        out = []
        cfor let r = Math.min(a.row, b.row); r <= Math.max(a.row, b.row); r += 1:
            cfor let c = Math.min(a.col, b.col); c <= Math.max(a.col, b.col); c += 1:
                const v = valueAt(r, c, si)
                const t = "" if ((v is null) or (v == undefined)) else ("" if ((typeof(v)) == "object") else String(v))
                if (t != "") and (not out.includes(t)):
                    out.push(t)
        return out
    def litNum(text, type):
        lit = FormulaEngine.parseLiteral(String(text))
        if type == "date":
            return lit.value if (((typeof(lit.value)) == "number") and (lit.fmt == "date")) else None
        return lit.value if ((typeof(lit.value)) == "number") else None
    # the rule's number limits, which may be numbers, dates or formulas (=B1)
    def limitOf(txt, type, r, c):
        txt = String("" if (txt == None) else txt).trim()
        if txt == "":
            return None
        if txt[0] == "=":
            const v = FormulaEngine.computeFormula(txt, sh().data)
            return v if ((typeof(v)) == "number") else None
        return litNum(txt, "date" if (type == "date") else "num")
    # null when the typed text is fine, otherwise the reason it isn't
    def invalidReason(rule, text, r, c, s):
        s = s or sh()
        text = String("" if (text == None) else text)
        if text == "":
            return "This cell cannot be left empty." if (rule.blank == False) else None
        if rule.type == "any":
            return None
        if rule.type == "list":
            const items = listItems(rule)
            return None if items.some(lambda x: x.toLowerCase() == text.trim().toLowerCase()) else ((("The value must be one of: " + items.slice(0, 8).join(", ")) + ("…" if (items.length > 8) else "")) + ".")
        if rule.type == "custom":
            const first = {"r": rule.range.r0, "c": rule.range.c0}
            let f = String(rule.v1 or "").trim()
            if f[0] != "=":
                f = "=" + f
            const shifted = FormulaEngine.shiftFormula(f, r - first.r, c - first.c)
            const data = Object.assign({}, s.data)
            data[idOf(r, c)] = text
            const v = FormulaEngine.computeFormula(shifted, data)
            return None if (((v == True) or (v == "TRUE")) or (((typeof(v)) == "number") and (v != 0))) else "The value does not meet the rule."
        let x
        if rule.type == "length":
            x = text.length
        else:
            x = litNum(text, rule.type)
            if x is null:
                return "Enter a date." if (rule.type == "date") else "Enter a number."
            if (rule.type == "whole") and (not Number.isInteger(x)):
                return "Enter a whole number."
        a = limitOf(rule.v1, rule.type, r, c)
        b = limitOf(rule.v2, rule.type, r, c)
        if a is null:
            return None
        label = lambda v: FormulaEngine.formatPattern(v, "yyyy-mm-dd") if (rule.type == "date") else String(v)
        switch rule.op:
            case "between":
                return None if ((b is null) or ((x >= Math.min(a, b)) and (x <= Math.max(a, b)))) else (((("Enter a value between " + label(a)) + " and ") + label(b)) + ".")
            case "notBetween":
                return None if (((b is null) or (x < Math.min(a, b))) or (x > Math.max(a, b))) else (((("Enter a value outside " + label(a)) + " to ") + label(b)) + ".")
            case "eq":
                return None if (x == a) else (("The value must equal " + label(a)) + ".")
            case "ne":
                return None if (x != a) else (("The value must not equal " + label(a)) + ".")
            case "gt":
                return None if (x > a) else (("The value must be greater than " + label(a)) + ".")
            case "lt":
                return None if (x < a) else (("The value must be less than " + label(a)) + ".")
            case "gte":
                return None if (x >= a) else (("The value must be at least " + label(a)) + ".")
            case "lte":
                return None if (x <= a) else (("The value must be at most " + label(a)) + ".")
        return None
    def isInvalid(r, c, s):
        s = s or sh()
        rule = ruleAt(r, c, s)
        if (not rule) or (rule.type == "any"):
            return False
        raw = s.data[idOf(r, c)]
        if (raw == undefined) or (raw == ""):
            return False
        v = valueAt(r, c, book.sheets.indexOf(s))
        text = ("" if ((v is null) or ((typeof(v)) == "object")) else String(v)) if (((typeof(raw)) == "string") and (raw[0] == "=")) else String(raw)
        return invalidReason(rule, text, r, c, s) is not null
    # typing a value that breaks a rule: Stop blocks it, Warning and Information ask first
    def guardCommit():
        global commitEdit
        _commit = commitEdit
        def _cbnclm_3(dr, dc, allCells):
            if (((not bypass) and ((typeof(isEditing)) == "function")) and isEditing()) and edit:
                const E = edit
                const s = book.sheets[E.si]
                const rule = s and ruleAt(E.r, E.c, s)
                let val = activeInput().value
                if (rule and (rule.type != "any")) and (val[0] != "="):
                    const why = invalidReason(rule, val, E.r, E.c, s)
                    if why:
                        @arrow
                        def _cbnclm_4():
                            bypass = True
                            try:
                                _commit.call(None, dr, dc, allCells)
                            finally:
                                bypass = False
                        showAlert(rule, why, _cbnclm_4)
                        return
            return _commit.apply(this, arguments)
        commitEdit = _cbnclm_3
    async def showAlert(rule, why, proceed):
        style = rule.alert or "stop"
        icon = "⛔" if (style == "stop") else ("⚠️" if (style == "warning") else "ℹ️")
        title = rule.errTitle or ("Invalid entry" if (style == "stop") else ("Check this entry" if (style == "warning") else "Entry notice"))
        msg = rule.errMsg or why
        body = ("<p class=\"dlg-text\"><span style=\"font-size:22px;margin-right:8px\">" + String(icon) + "</span>" + String(esc(msg)) + "</p>" + String("" if rule.errMsg else ""))
        if style == "stop":
            const r = await openDialog({"title": title, "body": body, "width": 380, "buttons": [{"label": "Retry", "value": "retry", "primary": True}, {"label": "Cancel entry", "value": "cancel"}]})
            if (r.value == "cancel") or (r.value is null):
                cancelEdit()
            else:
                const ed = activeInput()
                if ed:
                    ed.focus()
                    if ed.select:
                        ed.select()
            return
        const r = await openDialog({"title": title, "body": body + ("<p class=\"dlg-text\">Do you want to keep the entry anyway?</p>" if (style == "warning") else "<p class=\"dlg-text\">Keep the entry?</p>"), "width": 400, "buttons": [{"label": "Yes", "value": "yes", "primary": True}, {"label": "No", "value": "no"}]})
        if r.value == "yes":
            proceed()
        else:
            const ed = activeInput()
            if ed:
                ed.focus()
                if ed.select:
                    ed.select()
    # the dropdown arrow and the input message next to the active cell
    dvArrow = None
    dvMenu = None
    dvTip = None
    def ensureDvEls():
        inner = $("grid-inner")
        if (not inner) or dvArrow:
            return
        dvArrow = document.createElement("button")
        dvArrow.id = "dv-arrow"
        dvArrow.type = "button"
        dvArrow.tabIndex = -1
        dvArrow.title = "Choose from the list (Alt+↓)"
        dvArrow.innerHTML = "<svg viewBox=\"0 0 12 12\"><path d=\"M2.5 4.5L6 8l3.5-3.5\"/></svg>"
        @arrow
        def _cbnclm_5(e):
            e.preventDefault()
            e.stopPropagation()
            toggleDvMenu()
        dvArrow.addEventListener("mousedown", _cbnclm_5)
        inner.appendChild(dvArrow)
        dvTip = document.createElement("div")
        dvTip.id = "dv-tip"
        inner.appendChild(dvTip)
    def closeDvMenu():
        if dvMenu:
            dvMenu.remove()
            dvMenu = None
    def toggleDvMenu():
        if dvMenu:
            closeDvMenu()
            return
        rule = ruleAt(sel.act.r, sel.act.c)
        if (not rule) or (rule.type != "list"):
            return
        if ((String(rule.list or "")[0] == "@") and window.ImbuerXL) and ImbuerXL.pickList:
            ImbuerXL.pickList(rule, cellRect(sel.act.r, sel.act.c))
            return
        items = listItems(rule)
        inner = $("grid-inner")
        rc = cellRect(sel.act.r, sel.act.c)
        dvMenu = document.createElement("div")
        dvMenu.id = "dv-menu"
        s = sh()
        id = idOf(sel.act.r, sel.act.c)
        cur = String("" if (s.data[id] == undefined) else s.data[id])
        dvMenu.innerHTML = items.map(lambda it, i: ("<button type=\"button\" class=\"dv-item" + String(" on" if (it == cur) else "") + "\" data-i=\"" + String(i) + "\">" + String(esc(it)) + "</button>")).join("") if items.length else "<div class=\"dv-empty\">The list is empty!</div>"
        dvMenu.style.left = rc.x + "px"
        dvMenu.style.top = ((rc.y + rc.h) + 1) + "px"
        dvMenu.style.minWidth = Math.max(rc.w, 90) + "px"
        dvMenu.addEventListener("mousedown", lambda e: e.preventDefault())
        @arrow
        def _cbnclm_6(e):
            b = e.target.closest(".dv-item")
            if not b:
                return
            val = items[+b.dataset.i]
            r = sel.act.r
            c = sel.act.c
            closeDvMenu()
            @arrow
            def _cbnclm_7():
                setRaw(sh(), r, c, val)
                autoFormat(sh(), r, c, val)
            change(_cbnclm_7, {"skipFlash": id})
            animCell(r, c, "in")
            updateDvUi()
        dvMenu.addEventListener("click", _cbnclm_6)
        inner.appendChild(dvMenu)
        js(r"""setTimeout(() => document.addEventListener('mousedown', function off(e) { if (!dvMenu || dvMenu.contains(e.target) || e.target === dvArrow || (dvArrow && dvArrow.contains(e.target))) return; closeDvMenu(); document.removeEventListener('mousedown', off, true); }, true), 0);""")
    def updateDvUi():
        ensureDvEls()
        if not dvArrow:
            return
        closeDvMenu()
        s = sh()
        r = sel.act.r
        c = sel.act.c
        rule = ruleAt(r, c, s) if ((r >= 1) and (r <= s.rows)) else None
        if (rule and (rule.type == "list")) and (rule.dropdown != False):
            const rc = cellRect(r, c)
            dvArrow.style.display = "flex"
            dvArrow.style.left = ((rc.x + rc.w) - 18) + "px"
            dvArrow.style.top = (rc.y + Math.max(0, (rc.h - 18) / 2)) + "px"
        else:
            dvArrow.style.display = "none"
        if (rule and (rule.inMsg or rule.inTitle)) and (not isEditingNow()):
            const rc = cellRect(r, c)
            dvTip.innerHTML = (f"<b>{esc(rule.inTitle)}</b>" if rule.inTitle else "") + esc(rule.inMsg or "")
            dvTip.style.left = (rc.x + 6) + "px"
            dvTip.style.top = ((rc.y + rc.h) + 6) + "px"
            dvTip.style.display = "block"
        elif dvTip:
            dvTip.style.display = "none"
        drawCircles()
    @arrow
    def _cbnclm_8():
        try:
            return isEditing()
        except Exception as e:
            return False
    isEditingNow = _cbnclm_8
    circleEls = []
    def drawCircles():
        circleEls.forEach(lambda e: e.remove())
        circleEls = []
        if not circles:
            return
        inner = $("grid-inner")
        s = sh()
        ensure(s)
        n = 0
        for rule in s.validation:
            const R = rule.range
            cfor let r = R.r0; r <= Math.min(R.r1, s.rows); r += 1:
                cfor let c = R.c0; c <= Math.min(R.c1, s.cols - 1); c += 1:
                    if n > 800:
                        return
                    if (ruleAt(r, c, s) != rule) or (not isInvalid(r, c, s)):
                        continue
                    const rc = cellRect(r, c)
                    const d = document.createElement("div")
                    d.className = "dv-circle"
                    d.style.cssText = f"left:{rc.x - 3}px;top:{rc.y - 2}px;width:{rc.w + 6}px;height:{rc.h + 4}px"
                    inner.appendChild(d)
                    circleEls.push(d)
                    n += 1
    # the Data Validation dialog
    def selectedRange():
        R = rng()
        return {"r0": R.r0, "r1": R.r1, "c0": R.c0, "c1": R.c1}
    async def validationDialog():
        s = ensure(sh())
        R = selectedRange()
        old = ruleAt(sel.act.r, sel.act.c, s)
        v = old or {"type": "any", "op": "between", "v1": "", "v2": "", "list": "", "blank": True, "dropdown": True, "alert": "stop", "errTitle": "", "errMsg": "", "inTitle": "", "inMsg": ""}
        js(r"""const opts = (arr, cur) => arr.map(([k, l]) => `<option value="${k}"${k === cur ? ' selected' : ''}>${l}</option>`).join('');""")
        declare opts
        body = ("<div class=\"dv-dlg\">\n            <div class=\"dv-tabs\"><button type=\"button\" class=\"on\" data-t=\"0\">Settings</button><button type=\"button\" data-t=\"1\">Input Message</button><button type=\"button\" data-t=\"2\">Error Alert</button></div>\n            <div class=\"dv-pane\" data-p=\"0\">\n                <label class=\"dlg-field\"><span>Allow</span><select id=\"dv-type\" class=\"dlg-input\">" + String(opts(TYPES, v.type)) + "</select></label>\n                <div id=\"dv-op-row\"><label class=\"dlg-field\"><span>Data</span><select id=\"dv-op\" class=\"dlg-input\">" + String(opts(OPS, v.op)) + "</select></label></div>\n                <div id=\"dv-list-row\"><label class=\"dlg-field\"><span>Source (items separated by commas, or a range like =$A$1:$A$5)</span><input id=\"dv-list\" class=\"dlg-input\" value=\"" + String(esc(v.list)) + "\" spellcheck=\"false\" placeholder=\"Yes, No, Maybe\"></label>\n                    <label class=\"dlg-check\"><input type=\"checkbox\" id=\"dv-dd\" " + String("checked" if (v.dropdown != False) else "") + "> In-cell dropdown</label></div>\n                <div id=\"dv-v1-row\"><label class=\"dlg-field\"><span id=\"dv-v1-lbl\">Minimum</span><input id=\"dv-v1\" class=\"dlg-input\" value=\"" + String(esc(v.v1)) + "\" spellcheck=\"false\"></label></div>\n                <div id=\"dv-v2-row\"><label class=\"dlg-field\"><span>Maximum</span><input id=\"dv-v2\" class=\"dlg-input\" value=\"" + String(esc(v.v2)) + "\" spellcheck=\"false\"></label></div>\n                <label class=\"dlg-check\"><input type=\"checkbox\" id=\"dv-blank\" " + String("checked" if (v.blank != False) else "") + "> Ignore blank</label>\n                <p class=\"dlg-text small\" id=\"dv-range-note\">Applies to " + String(rangeText(R)) + String(" (this changes the rule on these cells)" if old else "") + ".</p>\n            </div>\n            <div class=\"dv-pane\" data-p=\"1\" hidden>\n                <label class=\"dlg-field\"><span>Title</span><input id=\"dv-intitle\" class=\"dlg-input\" maxlength=\"40\" value=\"" + String(esc(v.inTitle)) + "\"></label>\n                <label class=\"dlg-field\"><span>Message shown when the cell is selected</span><textarea id=\"dv-inmsg\" class=\"dlg-input\" rows=\"3\">" + String(esc(v.inMsg)) + "</textarea></label>\n            </div>\n            <div class=\"dv-pane\" data-p=\"2\" hidden>\n                <label class=\"dlg-field\"><span>Style</span><select id=\"dv-alert\" class=\"dlg-input\">" + String(opts([["stop", "Stop (blocks the entry)"], ["warning", "Warning (asks first)"], ["info", "Information (asks first)"]], v.alert)) + "</select></label>\n                <label class=\"dlg-field\"><span>Title</span><input id=\"dv-errtitle\" class=\"dlg-input\" maxlength=\"40\" value=\"" + String(esc(v.errTitle)) + "\"></label>\n                <label class=\"dlg-field\"><span>Message (leave empty for a standard one)</span><textarea id=\"dv-errmsg\" class=\"dlg-input\" rows=\"3\">" + String(esc(v.errMsg)) + "</textarea></label>\n            </div></div>")
        @arrow
        def _cbnclm_9(dlg):
            const q = lambda id: dlg.querySelector("#" + id)
            @arrow
            def _cbnclm_10():
                t = q("dv-type").value
                op = q("dv-op").value
                q("dv-op-row").style.display = "" if ["whole", "decimal", "date", "length"].includes(t) else "none"
                q("dv-list-row").style.display = "" if (t == "list") else "none"
                num = ["whole", "decimal", "date", "length"].includes(t) or (t == "custom")
                q("dv-v1-row").style.display = "" if num else "none"
                q("dv-v2-row").style.display = "" if (["whole", "decimal", "date", "length"].includes(t) and ((op == "between") or (op == "notBetween"))) else "none"
                q("dv-v1-lbl").textContent = "Formula (true means the entry is allowed)" if (t == "custom") else ("Minimum" if ((op == "between") or (op == "notBetween")) else "Value")
                q("dv-v1").placeholder = "=COUNTIF($A:$A,A1)=1" if (t == "custom") else ("e.g. 2026-01-01" if (t == "date") else "e.g. 10")
            upd = _cbnclm_10
            q("dv-type").addEventListener("change", upd)
            q("dv-op").addEventListener("change", upd)
            upd()
            @arrow
            def _cbnclm_13(b):
                @arrow
                def _cbnclm_14():
                    dlg.querySelectorAll(".dv-tabs button").forEach(lambda x: x.classList.toggle("on", x == b))
                    @arrow
                    def _cbnclm_15(p):
                        p.hidden = p.dataset.p != b.dataset.t
                    dlg.querySelectorAll(".dv-pane").forEach(_cbnclm_15)
                return b.addEventListener("click", _cbnclm_14)
            dlg.querySelectorAll(".dv-tabs button").forEach(_cbnclm_13)
        r = await openDialog({"title": "Data Validation", "width": 440, "body": body, "buttons": [{"label": "Clear All", "value": "clear", "danger": True}, {"label": "OK", "value": "ok", "primary": True}, {"label": "Cancel", "value": None}], "onOpen": _cbnclm_9})
        if r.value is null:
            return
        if r.value == "clear":
            clearValidation()
            return
        q = lambda id: r.el.querySelector("#" + id)
        rule = {"range": R, "type": q("dv-type").value, "op": q("dv-op").value, "v1": q("dv-v1").value.trim(), "v2": q("dv-v2").value.trim(), "list": q("dv-list").value.trim(), "blank": q("dv-blank").checked, "dropdown": q("dv-dd").checked, "alert": q("dv-alert").value, "errTitle": q("dv-errtitle").value.trim(), "errMsg": q("dv-errmsg").value.trim(), "inTitle": q("dv-intitle").value.trim(), "inMsg": q("dv-inmsg").value.trim()}
        @arrow
        def _cbnclm_16():
            # the new rule replaces what it covers
            s.validation = s.validation.filter(lambda x: not ((((x.range.r0 >= R.r0) and (x.range.r1 <= R.r1)) and (x.range.c0 >= R.c0)) and (x.range.c1 <= R.c1)))
            if ((rule.type != "any") or rule.inMsg) or rule.inTitle:
                s.validation.push(rule)
        change(_cbnclm_16)
        toast("Validation removed!" if (((rule.type == "any") and (not rule.inMsg)) and (not rule.inTitle)) else (("Data validation set for " + rangeText(R)) + "!"))
        updateDvUi()
    def clearValidation():
        s = ensure(sh())
        R = selectedRange()
        before = s.validation.length
        @arrow
        def _cbnclm_17():
            s.validation = s.validation.filter(lambda x: not ((((x.range.r1 >= R.r0) and (x.range.r0 <= R.r1)) and (x.range.c1 >= R.c0)) and (x.range.c0 <= R.c1)))
        change(_cbnclm_17)
        toast("No validation here!" if (before == s.validation.length) else "Validation cleared!")
        updateDvUi()
    def toggleCircles():
        circles = not circles
        s = ensure(sh())
        bad = 0
        if circles:
            for rule in s.validation:
                cfor let r = rule.range.r0; r <= Math.min(rule.range.r1, s.rows); r += 1:
                    cfor let c = rule.range.c0; c <= Math.min(rule.range.c1, s.cols - 1); c += 1:
                        if (ruleAt(r, c, s) == rule) and isInvalid(r, c, s):
                            bad += 1
        drawCircles()
        toast(((((("Circled " + bad) + " invalid ") + ("cell" if (bad == 1) else "cells")) + "!") if bad else "Every cell passes its rule!") if circles else "Circles cleared!")
    # ======================================================================
    # HYPERLINKS
    # ======================================================================
    def linkOf(r, c, s):
        s = ensure(s or sh())
        id = idOf(r, c)
        if s.links[id]:
            return s.links[id]
        raw = s.data[id]
        if ((typeof(raw)) == "string") and regex("^=\\s*HYPERLINK\\s*\\(", "i").test(raw):
            const inner = raw.replace(regex("^=\\s*HYPERLINK\\s*\\(", "i"), "").replace(regex("\\)\\s*$", ""), "")
            # the first argument: a "quoted address" or any formula
            let depth = 0
            let q = False
            let cut = inner.length
            cfor let i = 0; i < inner.length; i += 1:
                const ch = inner[i]
                if ch == "\"":
                    q = not q
                elif not q:
                    if ch == "(":
                        depth += 1
                    elif ch == ")":
                        depth -= 1
                    elif (ch == ",") and (depth == 0):
                        cut = i
                        break
            const arg = inner.slice(0, cut).trim()
            const v = FormulaEngine.computeFormula("=" + arg, s.data)
            if ((typeof(v)) == "string") and v:
                return {"url": v, "fromFormula": True}
        return None
    def followLink(link):
        url = String(link.url or "").trim()
        if not url:
            return
        if url[0] == "#":
            const m = regex("^#(?:'([^']+)'|([^!]+))?!?\\$?([A-Z]+)\\$?(\\d+)", "i").exec(url.replace(regex("^#", ""), "#"))
            const body = url.slice(1)
            let sheetName = None
            let ref = body
            const bang = body.lastIndexOf("!")
            if bang >= 0:
                sheetName = body.slice(0, bang).replace(regex("^'|'$", "g"), "")
                ref = body.slice(bang + 1)
            const si = book.sheets.findIndex(lambda x: x.name == sheetName) if sheetName else book.active
            if si < 0:
                toast("That sheet is not in this workbook!")
                return
            const p = parseCellId(ref.replace(regex("\\$", "g"), "").split(":")[0])
            if si != book.active:
                switchSheet(si)
            if p and (not isNaN(p.row)):
                selectCell(p.row, p.col)
                scrollIntoView(p.row, p.col)
            toast(("Jumped to " + body) + "!")
            return
        if regex("^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$", "").test(url):
            url = "mailto:" + url
        elif not regex("^[a-z][a-z0-9+.-]*:", "i").test(url):
            url = "https://" + url
        if regex("^\\s*(javascript|data|vbscript):", "i").test(url):
            toast("That link type is not allowed!")
            return
        window.open(url, "_blank", "noopener")
    async def linkDialog():
        s = ensure(sh())
        r = sel.act.r
        c = sel.act.c
        id = idOf(r, c)
        cur = s.links[id]
        raw = s.data[id]
        text = raw if (((typeof(raw)) == "string") and (raw[0] != "=")) else ""
        isDoc = (cur and cur.url) and (cur.url[0] == "#")
        sheetOpts = book.sheets.map(lambda x, i: ("<option value=\"" + String(esc(x.name)) + "\"" + String(" selected" if (isDoc and cur.url.slice(1).startsWith(x.name + "!")) else (" selected" if ((not isDoc) and (i == book.active)) else "")) + ">" + String(esc(x.name)) + "</option>")).join("")
        body = ("<div class=\"dv-dlg\">\n            <div class=\"dv-tabs\"><button type=\"button\" class=\"" + String("" if isDoc else "on") + "\" data-t=\"0\">Web page or email</button><button type=\"button\" class=\"" + String("on" if isDoc else "") + "\" data-t=\"1\">Place in this workbook</button></div>\n            <label class=\"dlg-field\"><span>Text to display</span><input id=\"lk-text\" class=\"dlg-input\" value=\"" + String(esc((cur and cur.text) or text)) + "\"></label>\n            <div class=\"dv-pane\" data-p=\"0\" " + String("hidden" if isDoc else "") + "><label class=\"dlg-field\"><span>Address</span><input id=\"lk-url\" class=\"dlg-input\" value=\"" + String(esc(cur.url if (cur and (not isDoc)) else "")) + "\" spellcheck=\"false\" placeholder=\"https://example.com or name@example.com\"></label></div>\n            <div class=\"dv-pane\" data-p=\"1\" " + String("" if isDoc else "hidden") + ">\n                <label class=\"dlg-field\"><span>Sheet</span><select id=\"lk-sheet\" class=\"dlg-input\">" + String(sheetOpts) + "</select></label>\n                <label class=\"dlg-field\"><span>Cell</span><input id=\"lk-cell\" class=\"dlg-input\" value=\"" + String(esc(cur.url.slice(1).split("!").pop() if isDoc else "A1")) + "\" spellcheck=\"false\"></label></div></div>")
        @arrow
        def _cbnclm_23(dlg):
            @arrow
            def _cbnclm_26(b):
                @arrow
                def _cbnclm_27():
                    dlg.querySelectorAll(".dv-tabs button").forEach(lambda x: x.classList.toggle("on", x == b))
                    @arrow
                    def _cbnclm_28(p):
                        p.hidden = p.dataset.p != b.dataset.t
                    dlg.querySelectorAll(".dv-pane").forEach(_cbnclm_28)
                return b.addEventListener("click", _cbnclm_27)
            return dlg.querySelectorAll(".dv-tabs button").forEach(_cbnclm_26)
        @arrow
        def _cbnclm_29(dlg, v):
            if v != "ok":
                return True
            const onDoc = not dlg.querySelector(".dv-pane[data-p=\"1\"]").hidden
            val = dlg.querySelector("#lk-cell").value if onDoc else dlg.querySelector("#lk-url").value
            if not val.trim():
                toast("Type an address first!")
                return False
            return True
        res = await openDialog({"title": "Link", "width": 430, "body": body, "buttons": [{"label": "Remove Link", "value": "rm", "danger": True}, {"label": "OK", "value": "ok", "primary": True}, {"label": "Cancel", "value": None}] if cur else [{"label": "OK", "value": "ok", "primary": True}, {"label": "Cancel", "value": None}], "onOpen": _cbnclm_23, "validate": _cbnclm_29})
        if res.value is null:
            return
        if res.value == "rm":
            removeLink()
            return
        q = lambda i: res.el.querySelector("#" + i)
        onDoc = not res.el.querySelector(".dv-pane[data-p=\"1\"]").hidden
        url = ((("#" + q("lk-sheet").value) + "!") + q("lk-cell").value.trim().toUpperCase().replace(regex("\\$", "g"), "")) if onDoc else q("lk-url").value.trim()
        disp = q("lk-text").value
        @arrow
        def _cbnclm_30():
            s.links[id] = {"url": url}
            shown = disp or (raw if ((((typeof(raw)) == "string") and raw) and (raw[0] != "=")) else url.replace(regex("^#", ""), "").replace(regex("^mailto:", ""), ""))
            if not ((((typeof(raw)) == "string") and (raw[0] == "=")) and (not disp)):
                setRaw(s, r, c, shown)
        change(_cbnclm_30)
        toast(("Link added! Hold " + ("⌘" if isMac() else "Ctrl")) + " and click it to follow it!")
    def removeLink():
        s = ensure(sh())
        R = selectedRange()
        n = 0
        @arrow
        def _cbnclm_31():
            cfor let r = R.r0; r <= R.r1; r += 1:
                cfor let c = R.c0; c <= R.c1; c += 1:
                    const id = idOf(r, c)
                    if s.links[id]:
                        del s.links[id]
                        n += 1
        change(_cbnclm_31)
        toast("Link removed!" if n else "No link here!")
    # ======================================================================
    # PIVOT TABLES
    # ======================================================================
    AGG = {"sum": "Sum", "count": "Count", "average": "Average", "max": "Maximum", "min": "Minimum", "counta": "Count (not empty)"}
    def readTable(srcSheet, R):
        si = book.sheets.indexOf(srcSheet)
        head = []
        cfor let c = R.c0; c <= R.c1; c += 1:
            const v = valueAt(R.r0, c, si)
            head.push(("Column " + getColumnName(c)) if (((v is null) or (v == undefined)) or (v == "")) else String(plainValue(v)))
        rows = []
        cfor let r = R.r0 + 1; r <= R.r1; r += 1:
            const row = []
            let any = False
            cfor let c = R.c0; c <= R.c1; c += 1:
                let v = valueAt(r, c, si)
                v = None if isErrVal(v) else plainValue(v)
                if ((v is not null) and (v != undefined)) and (v != ""):
                    any = True
                row.push(None if (v == undefined) else v)
            if any:
                rows.push(row)
        return {"head": head, "rows": rows}
    def aggregate(vals, fn):
        n = vals.filter(lambda v: (typeof(v)) == "number")
        switch fn:
            case "count":
                return n.length
            case "counta":
                return vals.filter(lambda v: (v is not null) and (v != "")).length
            case "average":
                return (n.reduce(lambda a, b: a + b, 0) / n.length) if n.length else ""
            case "max":
                return Math.max(*n) if n.length else ""
            case "min":
                return Math.min(*n) if n.length else ""
            default:
                return n.reduce(lambda a, b: a + b, 0)
    keyOf = lambda v: "(blank)" if (((v is null) or (v == undefined)) or (v == "")) else String(v)
    def buildPivot(def_):
        src = book.sheets.find(lambda x: x.id == def_.src)
        if not src:
            return None
        t = readTable(src, def_.range)
        hi = lambda n: t.head.indexOf(n)
        ri = hi(def_.rows)
        ci = hi(def_.cols) if def_.cols else (-1)
        vi = hi(def_.val)
        if (ri < 0) or (vi < 0):
            return None
        @arrow
        def _cbnclm_33(arr):
            @arrow
            def _cbnclm_34(a, b):
                na = Number(a)
                nb = Number(b)
                return (na - nb) if ((not isNaN(na)) and (not isNaN(nb))) else String(a).localeCompare(String(b), undefined, {"numeric": True})
            return arr.slice().sort(_cbnclm_34)
        order = _cbnclm_33
        rKeys = order([*new Set(t.rows.map(lambda r: keyOf(r[ri])))])
        cKeys = order([*new Set(t.rows.map(lambda r: keyOf(r[ci])))]) if (ci >= 0) else []
        cell = lambda rk, ck: aggregate(t.rows.filter(lambda r: (keyOf(r[ri]) == rk) and ((ck is null) or (keyOf(r[ci]) == ck))).map(lambda r: r[vi]), def_.fn)
        label = (AGG[def_.fn] + " of ") + def_.val
        out = []
        R = []
        if ci >= 0:
            out.push([label, *cKeys.map(lambda: ""), "" if def_.totals else undefined].filter(lambda x: x != undefined))
            out[0][1] = def_.cols
            out.push([def_.rows, *cKeys, *(["Grand Total"] if def_.totals else [])])
            rKeys.forEach(lambda rk: out.push([rk, *cKeys.map(lambda ck: cell(rk, ck)), *([cell(rk, None)] if def_.totals else [])]))
            if def_.totals:
                out.push(["Grand Total", *cKeys.map(lambda ck: aggregate(t.rows.filter(lambda r: keyOf(r[ci]) == ck).map(lambda r: r[vi]), def_.fn)), aggregate(t.rows.map(lambda r: r[vi]), def_.fn)])
        else:
            out.push([def_.rows, label])
            rKeys.forEach(lambda rk: out.push([rk, cell(rk, None)]))
            if def_.totals:
                out.push(["Grand Total", aggregate(t.rows.map(lambda r: r[vi]), def_.fn)])
        return {"grid": out, "header": 1 if (ci >= 0) else 0, "total": def_.totals, "hasCols": ci >= 0, "cols": out[0].length}
    def fillPivot(ns, def_):
        P = buildPivot(def_)
        if not P:
            return False
        ns.data = {}
        ns.styles = {}
        head = {"b": True, "fill": "#dbeafe", "color": "#1e3a8a"}
        tot = {"b": True, "fill": "#f1f5f9"}
        @arrow
        def _cbnclm_36(row, ri):
            @arrow
            def _cbnclm_37(v, ci):
                if ((v == "") or (v == undefined)) or (v is null):
                    return
                id = idOf(ri + 1, ci)
                ns.data[id] = String(Math.round(v * 1e9) / 1e9) if ((typeof(v)) == "number") else String(v)
                isHead = ri <= P.header
                isTot = (P.total and ((ri == (P.grid.length - 1)) or (P.hasCols and (ci == (row.length - 1))))) and (not isHead)
                if isHead:
                    ns.styles[id] = Object.assign({}, head)
                elif isTot:
                    ns.styles[id] = Object.assign({}, tot)
                elif ci == 0:
                    ns.styles[id] = {"b": True}
            return row.forEach(_cbnclm_37)
        P.grid.forEach(_cbnclm_36)
        ns.rows = Math.max(ns.rows, P.grid.length + 5)
        ns.cols = Math.max(ns.cols, P.cols + 2)
        ns.colW = {0: 130}
        ns.pivot = def_
        return True
    async def pivotDialog():
        s = sh()
        R0 = rng()
        R = R0 if (rangeSize(R0) > 1) else currentRegion(sel.act.r, sel.act.c)
        if ((not R) or (R.r1 <= R.r0)) or (R.c1 <= R.c0):
            toast("Click inside a table with a header row first!")
            return
        T = readTable(s, R)
        opts = lambda list, none: ("<option value=\"\">(none)</option>" if none else "") + list.map(lambda n: f"<option>{esc(n)}</option>").join("")
        numericCols = T.head.filter(lambda h, i: T.rows.some(lambda r: (typeof(r[i])) == "number"))
        body = ("<p class=\"dlg-text\">Summarize <b>" + String(rangeText(R)) + "</b> (" + String(T.rows.length) + " rows) into a new sheet!</p>\n            <label class=\"dlg-field\"><span>Rows (the groups down the side)</span><select id=\"pv-rows\" class=\"dlg-input\">" + String(opts(T.head)) + "</select></label>\n            <label class=\"dlg-field\"><span>Columns (optional, groups across the top)</span><select id=\"pv-cols\" class=\"dlg-input\">" + String(opts(T.head, True)) + "</select></label>\n            <label class=\"dlg-field\"><span>Values (what to calculate)</span><select id=\"pv-val\" class=\"dlg-input\">" + String(opts(numericCols.concat(T.head.filter(lambda h: not numericCols.includes(h))) if numericCols.length else T.head)) + "</select></label>\n            <label class=\"dlg-field\"><span>Calculate with</span><select id=\"pv-fn\" class=\"dlg-input\">" + String(Object.keys(AGG).map(lambda k: f"<option value=\"{k}\">{AGG[k]}</option>").join("")) + "</select></label>\n            <label class=\"dlg-check\"><input type=\"checkbox\" id=\"pv-tot\" checked> Show grand totals</label>")
        @arrow
        def _cbnclm_38(dlg):
            first = dlg.querySelector("#pv-rows")
            val = dlg.querySelector("#pv-val")
            if first.value == val.value:
                cfor let i = 0; i < val.options.length; i += 1:
                    if val.options[i].value != first.value:
                        val.selectedIndex = i
                        break
        r = await openDialog({"title": "PivotTable", "width": 420, "body": body, "buttons": [{"label": "Create", "value": "ok", "primary": True}, {"label": "Cancel", "value": None}], "onOpen": _cbnclm_38})
        if r.value != "ok":
            return
        q = lambda i: r.el.querySelector("#" + i)
        def_ = {"src": s.id, "range": {"r0": R.r0, "r1": R.r1, "c0": R.c0, "c1": R.c1}, "rows": q("pv-rows").value, "cols": q("pv-cols").value, "val": q("pv-val").value, "fn": q("pv-fn").value, "totals": q("pv-tot").checked}
        if def_.cols and (def_.cols == def_.rows):
            def_.cols = ""
        n = 1
        names = new Set(book.sheets.map(lambda x: x.name))
        while names.has("PivotTable" + n):
            n += 1
        ns = newSheet("PivotTable" + n)
        if not fillPivot(ns, def_):
            toast("Pick different fields!")
            return
        @arrow
        def _cbnclm_39():
            book.sheets.push(ns)
        change(_cbnclm_39, {"rebuild": True})
        switchSheet(book.sheets.length - 1)
        renderSheetTabs()
        toast("PivotTable made! Change the source data, then press Refresh PivotTable!")
    def refreshPivot():
        s = sh()
        if not s.pivot:
            toast("Open a PivotTable sheet first!")
            return
        @arrow
        def _cbnclm_40():
            fillPivot(s, s.pivot)
        change(_cbnclm_40, {"rebuild": True})
        toast("PivotTable refreshed!")
    # ======================================================================
    # GOAL SEEK
    # ======================================================================
    async def goalSeek():
        s = sh()
        body = f"<p class=\"dlg-text\">Find the number to put in one cell so that a formula gives the answer you want!</p>\n            <label class=\"dlg-field\"><span>Set cell (a cell with a formula)</span><input id=\"gs-set\" class=\"dlg-input\" value=\"{esc(idOf(sel.act.r, sel.act.c))}\" spellcheck=\"false\"></label>\n            <label class=\"dlg-field\"><span>To value</span><input id=\"gs-val\" class=\"dlg-input\" value=\"\" placeholder=\"e.g. 1000\"></label>\n            <label class=\"dlg-field\"><span>By changing cell (a cell with a number)</span><input id=\"gs-by\" class=\"dlg-input\" value=\"\" spellcheck=\"false\" placeholder=\"e.g. B1\"></label>"
        r = await openDialog({"title": "Goal Seek", "width": 420, "body": body, "buttons": [{"label": "Solve", "value": "ok", "primary": True}, {"label": "Cancel", "value": None}]})
        if r.value != "ok":
            return
        q = lambda i: r.el.querySelector("#" + i).value.trim()
        setP = parseCellId(q("gs-set").toUpperCase().replace(regex("\\$", "g"), ""))
        byP = parseCellId(q("gs-by").toUpperCase().replace(regex("\\$", "g"), ""))
        target = Number(q("gs-val"))
        if (((((not setP) or (not byP)) or isNaN(setP.row)) or isNaN(byP.row)) or (q("gs-val") == "")) or (not isFinite(target)):
            toast("Fill in all three boxes (the value must be a number)!")
            return
        setId = idOf(setP.row, setP.col)
        byId = idOf(byP.row, byP.col)
        if not (((typeof(s.data[setId])) == "string") and (s.data[setId][0] == "=")):
            toast("The Set cell must contain a formula!")
            return
        sheetsCopy = lambda: book.sheets.map(lambda x: {"name": x.name, "data": Object.assign({}, x.data), "rows": x.rows, "cols": x.cols})
        @arrow
        def _cbnclm_41(x):
            sc = sheetsCopy()
            sc[book.active].data[byId] = String(x)
            v = FormulaEngine.evaluateWorkbook(sc).values[book.active][setId]
            n = NaN if FormulaEngine.isErr(v) else (v if ((typeof(v)) == "number") else Number(v))
            return n - target
        f = _cbnclm_41
        start = Number(s.data[byId])
        x0 = start if isFinite(start) else 0
        best = None
        # secant, then bisection if that stalls
        f0 = f(x0)
        x1 = x0 + ((Math.abs(x0) * 0.1) if (Math.abs(x0) > 1e-6) else 1)
        f1 = f(x1)
        cfor let i = 0; (i < 80) and isFinite(f1); i += 1:
            if Math.abs(f1) < 1e-9:
                best = x1
                break
            if f1 == f0:
                break
            const x2 = x1 - ((f1 * (x1 - x0)) / (f1 - f0))
            x0 = x1
            f0 = f1
            x1 = x2
            f1 = f(x1)
        if ((best is null) and isFinite(f1)) and (Math.abs(f1) < 1e-6):
            best = x1
        if best is null:
            let lo = -1e6
            let hi = 1e6
            let flo = f(lo)
            let fhi = f(hi)
            if (isFinite(flo) and isFinite(fhi)) and ((flo * fhi) <= 0):
                cfor let i = 0; i < 200; i += 1:
                    const mid = (lo + hi) / 2
                    const fm = f(mid)
                    if not isFinite(fm):
                        break
                    if Math.abs(fm) < 1e-9:
                        best = mid
                        break
                    if (flo * fm) <= 0:
                        hi = mid
                        fhi = fm
                    else:
                        lo = mid
                        flo = fm
                    best = mid
        if ((best is null) or (not isFinite(best))) or (Math.abs(f(best)) > (1e-4 * Math.max(1, Math.abs(target)))):
            await openDialog({"title": "Goal Seek", "body": "<p class=\"dlg-text\">Goal Seek could not find a solution. Try a starting number closer to the answer in the changing cell, or check that the formula really depends on it!</p>", "buttons": [{"label": "OK", "value": "ok", "primary": True}]})
            return
        nice = String(Math.round(best * 1e9) / 1e9) if (Math.abs(best) < 1e12) else String(best)
        ans = await openDialog({"title": "Goal Seek", "width": 400, "body": f"<p class=\"dlg-text\">Found a solution! Setting <b>{esc(byId)}</b> to <b>{esc(nice)}</b> makes <b>{esc(setId)}</b> equal {esc(String(target))}.</p>", "buttons": [{"label": "Keep it", "value": "ok", "primary": True}, {"label": "Cancel", "value": None}]})
        if ans.value != "ok":
            return
        @arrow
        def _cbnclm_42():
            setRaw(s, byP.row, byP.col, nice)
        change(_cbnclm_42)
        toast(((("Goal reached! " + byId) + " is now ") + nice) + "!")
    # ======================================================================
    # MERGE CELLS
    # ======================================================================
    def mergeAt(r, c, s):
        s = ensure(s or sh())
        for m in s.merges:
            if inR(m, r, c):
                return m
        return None
    @arrow
    def _cbnclm_43(r, c, s):
        m = mergeAt(r, c, s)
        return (not (not m)) and (not ((m.r0 == r) and (m.c0 == c)))
    isCovered = _cbnclm_43
    def mergeCells(mode):
        s = ensure(sh())
        R = selectedRange()
        if rangeSize(R) < 2:
            toast("Select two or more cells to merge!")
            return
        pieces = Array.from({"length": (R.r1 - R.r0) + 1}, lambda _, i: {"r0": R.r0 + i, "r1": R.r0 + i, "c0": R.c0, "c1": R.c1}) if (mode == "across") else [R]
        @arrow
        def _cbnclm_44(P):
            n = 0
            cfor let r = P.r0; r <= P.r1; r += 1:
                cfor let c = P.c0; c <= P.c1; c += 1:
                    if (((r != P.r0) or (c != P.c0)) and (s.data[idOf(r, c)] != undefined)) and (s.data[idOf(r, c)] != ""):
                        n += 1
            return n > 0
        lost = pieces.some(_cbnclm_44)
        @arrow
        def _cbnclm_45():
            @arrow
            def _cbnclm_46():
                for P in pieces:
                    if (P.c1 == P.c0) and (P.r1 == P.r0):
                        continue
                    s.merges = s.merges.filter(lambda m: not ((((m.r1 >= P.r0) and (m.r0 <= P.r1)) and (m.c1 >= P.c0)) and (m.c0 <= P.c1)))
                    cfor let r = P.r0; r <= P.r1; r += 1:
                        cfor let c = P.c0; c <= P.c1; c += 1:
                            if (r != P.r0) or (c != P.c0):
                                del s.data[idOf(r, c)]
                                del s.styles[idOf(r, c)]
                    s.merges.push({"r0": P.r0, "r1": P.r1, "c0": P.c0, "c1": P.c1})
                    if mode == "center":
                        const id = idOf(P.r0, P.c0)
                        s.styles[id] = Object.assign({}, s.styles[id] or {}, {"align": "center", "valign": "middle"})
            change(_cbnclm_46, {"rebuild": True})
            selectCell(R.r0, R.c0)
            toast("Cells merged!")
        go = _cbnclm_45
        if lost:
            @arrow
            def _cbnclm_47(ok):
                if ok:
                    go()
            confirmDialog("Merge Cells", "Merging keeps only the top-left value and throws away the rest. Merge anyway?", "Merge").then(_cbnclm_47)
        else:
            go()
    def unmergeCells():
        s = ensure(sh())
        R = selectedRange()
        hit = s.merges.filter(lambda m: (((m.r1 >= R.r0) and (m.r0 <= R.r1)) and (m.c1 >= R.c0)) and (m.c0 <= R.c1))
        if not hit.length:
            toast("No merged cells here!")
            return
        @arrow
        def _cbnclm_48():
            s.merges = s.merges.filter(lambda m: not hit.includes(m))
        change(_cbnclm_48, {"rebuild": True})
        toast("Cells unmerged!")
    # the grid: the top-left cell spans the whole merged block, the cells it covers stay out of the way
    def wireMergeRender():
        global renderCell, cellRect, selectCell
        _render = renderCell
        def _cbnclm_49(r, c):
            out = _render.apply(this, arguments)
            row = cellEls[r]
            td = row and row[c]
            if td:
                const s = sh()
                const m = mergeAt(r, c, s) if (s.merges and s.merges.length) else None
                if (m and (m.r0 == r)) and (m.c0 == c):
                    td.colSpan = (m.c1 - m.c0) + 1
                    td.rowSpan = (m.r1 - m.r0) + 1
                    td.classList.add("merged")
                    td.style.display = ""
                elif m:
                    td.colSpan = 1
                    td.rowSpan = 1
                    td.style.display = "none"
                    td.classList.add("mcov")
                elif (((td.colSpan > 1) or (td.rowSpan > 1)) or td.classList.contains("merged")) or td.classList.contains("mcov"):
                    td.colSpan = 1
                    td.rowSpan = 1
                    td.classList.remove("merged", "mcov")
            return out
        renderCell = _cbnclm_49
        # selecting a covered cell means selecting the merged cell; the selection box grows to the whole block
        _cellRect = cellRect
        def _cbnclm_50(r, c):
            m = mergeAt(r, c)
            if ((m and (m.r0 == r)) and (m.c0 == c)) and ((m.r1 > r) or (m.c1 > c)):
                const a = _cellRect(m.r0, m.c0)
                const b = _cellRect(m.r1, m.c1)
                return {"x": a.x, "y": a.y, "w": Math.max(0, (b.x + b.w) - a.x), "h": Math.max(0, (b.y + b.h) - a.y)}
            return _cellRect(r, c)
        cellRect = _cbnclm_50
        _select = selectCell
        def _cbnclm_51(r, c, opts):
            m = mergeAt(r, c)
            if m:
                r = m.r0
                c = m.c0
            return _select.call(this, r, c, opts)
        selectCell = _cbnclm_51
    # ======================================================================
    # SHELL: commands, ribbon buttons, shortcuts, styles
    # ======================================================================
    registerCommands({"dataValidation": {"label": "Data Validation", "icon": "validation", "run": validationDialog}, "circleInvalid": {"label": "Circle Invalid Data", "icon": "circleBad", "run": toggleCircles}, "clearValidation": {"label": "Clear Data Validation", "icon": "eraser", "run": clearValidation}, "insertLink": {"label": "Link", "icon": "link", "run": linkDialog}, "removeLink": {"label": "Remove Link", "icon": "link", "run": removeLink}, "pivotTable": {"label": "PivotTable", "icon": "pivot", "run": pivotDialog}, "refreshPivot": {"label": "Refresh PivotTable", "icon": "refresh", "run": refreshPivot}, "goalSeek": {"label": "Goal Seek", "icon": "goalseek", "run": goalSeek}, "mergeCenter": {"label": "Merge & Center", "icon": "merge", "run": lambda: mergeCells("center")}, "mergeAll": {"label": "Merge Cells", "icon": "merge", "run": lambda: mergeCells("all")}, "mergeAcross": {"label": "Merge Across", "icon": "merge", "run": lambda: mergeCells("across")}, "unmerge": {"label": "Unmerge Cells", "icon": "merge", "run": unmergeCells}})
    def btn(cmd, title, icon, lines, size):
        b = document.createElement("button")
        b.className = "rb " + (size or "big")
        b.dataset.cmd = cmd
        b.title = title
        b.innerHTML = ((ico(icon) + "<span>") + lines) + "</span>"
        return b
    def group(label, kids):
        g = document.createElement("div")
        g.className = "rgroup"
        body = document.createElement("div")
        body.className = "rg-body"
        kids.forEach(lambda k: body.appendChild(k))
        lab = document.createElement("div")
        lab.className = "rg-label"
        lab.textContent = label
        g.appendChild(body)
        g.appendChild(lab)
        return g
    @arrow
    def _cbnclm_52(kids):
        d = document.createElement("div")
        d.className = "stack"
        kids.forEach(lambda k: d.appendChild(k))
        return d
    stack = _cbnclm_52
    def buildRibbon():
        data = document.querySelector(".rpanel[data-panel=\"data\"]")
        if data and (not data.querySelector("[data-cmd=\"dataValidation\"]")):
            data.appendChild(group("Validation", [btn("dataValidation", "Data Validation: dropdown lists and limits for what can be typed", "validation", "Data<br>Validation"), stack([btn("circleInvalid", "Circle the cells that break their rules", "circleBad", "Circle Invalid", "sm"), btn("clearValidation", "Clear data validation from the selection", "eraser", "Clear Rules", "sm")])]))
            data.appendChild(group("Analyze", [btn("pivotTable", "PivotTable: summarize a table by groups", "pivot", "PivotTable"), btn("refreshPivot", "Refresh this PivotTable from its source data", "refresh", "Refresh<br>PivotTable"), btn("goalSeek", "Goal Seek: find the input that gives the answer you want", "goalseek", "Goal<br>Seek")]))
        ins = document.querySelector(".rpanel[data-panel=\"insert\"]")
        if ins and (not ins.querySelector("[data-cmd=\"insertLink\"]")):
            ins.appendChild(group("Links", [btn("insertLink", ("Add a link to this cell (" + ("⌘" if isMac() else "Ctrl")) + "+K)", "link", "Link"), btn("removeLink", "Remove the link from the selected cells", "link", "Remove<br>Link")]))
        home = document.querySelector(".rpanel[data-panel=\"home\"]")
        wrap = home and home.querySelector("[data-cmd=\"wrap\"]")
        if home and (not home.querySelector("[data-cmd=\"mergeCenter\"]")):
            const g = group("Merge", [btn("mergeCenter", "Merge & Center the selected cells", "merge", "Merge &amp;<br>Center"), stack([btn("mergeAll", "Merge cells into one", "merge", "Merge Cells", "sm"), btn("mergeAcross", "Merge each row of the selection", "merge", "Merge Across", "sm"), btn("unmerge", "Split merged cells back apart", "merge", "Unmerge", "sm")])])
            const anchor = wrap.closest(".rgroup") if wrap else None
            if anchor and anchor.parentNode:
                anchor.parentNode.insertBefore(g, anchor.nextSibling)
            else:
                home.appendChild(g)
    css = document.createElement("style")
    css.textContent = "\n#dv-arrow { position: absolute; z-index: 6; width: 18px; height: 18px; display: none; align-items: center; justify-content: center; padding: 0; border: 1px solid #8aa6c8; border-radius: 3px; background: linear-gradient(180deg, #ffffff, #dbe9f8); cursor: pointer; }\n#dv-arrow svg { width: 11px; height: 11px; fill: none; stroke: #2a4f86; stroke-width: 1.8; stroke-linecap: round; stroke-linejoin: round; }\n#dv-arrow:hover { background: linear-gradient(180deg, #ffffff, #c4dcf6); }\n#dv-menu { position: absolute; z-index: 40; max-height: 220px; overflow: auto; background: #ffffff; border: 1px solid #8aa6c8; border-radius: 6px; box-shadow: 0 6px 18px rgba(0,0,0,0.25); padding: 3px; display: flex; flex-direction: column; }\n#dv-menu .dv-item { text-align: left; border: 0; background: transparent; padding: 5px 10px; border-radius: 4px; font: inherit; color: #1b1b1b; cursor: pointer; white-space: nowrap; }\n#dv-menu .dv-item:hover { background: #dbe9f8; } #dv-menu .dv-item.on { background: #bcd7f5; font-weight: 700; } #dv-menu .dv-empty { padding: 8px 12px; color: #667; }\n#dv-tip { position: absolute; z-index: 5; display: none; max-width: 240px; padding: 6px 9px; border: 1px solid #c8b24a; background: #fff8cc; color: #4a3d00; border-radius: 4px; font-size: 12px; line-height: 1.35; box-shadow: 0 3px 8px rgba(0,0,0,0.2); pointer-events: none; }\n#dv-tip b { display: block; }\n.dv-circle { position: absolute; z-index: 5; border: 2px solid #e03131; border-radius: 50%; pointer-events: none; box-shadow: 0 0 4px rgba(224,49,49,0.5); }\n.dv-dlg .dv-tabs { display: flex; gap: 4px; border-bottom: 2px solid #8aa6c8; margin-bottom: 10px; }\n.dv-dlg .dv-tabs button { border: 1px solid #8aa6c8; border-bottom: 0; border-radius: 7px 7px 0 0; padding: 5px 12px; background: linear-gradient(180deg, #fff, #e4eefa); cursor: pointer; font: 700 12px inherit; color: #274a7a; }\n.dv-dlg .dv-tabs button.on { background: linear-gradient(180deg, #5da4ee, #2f6fcf); color: #fff; }\n.dv-dlg .dlg-field { margin-bottom: 8px; } .dv-dlg textarea.dlg-input { width: 100%; box-sizing: border-box; resize: vertical; font: inherit; }\n.dlg-check { display: flex; gap: 6px; align-items: center; margin: 4px 0 8px; font-size: 13px; } .dlg-text.small { font-size: 12px; color: #667; }\ntd.has-link .ct { color: #0563c1; text-decoration: underline; }\ntd.merged { background-clip: padding-box; }\n"
    document.head.appendChild(css)
    # keep everything in step with the app
    def init():
        global cellView, drawSel
        ensure(sh())
        book.sheets.forEach(ensure)
        guardCommit()
        wireMergeRender()
        # links: colored and underlined, a tooltip, Ctrl/Cmd+click follows
        _cv = cellView
        def _cbnclm_53(r, c):
            v = _cv.apply(this, arguments)
            s = sh()
            L = linkOf(r, c, s)
            if L:
                v.cls += " has-link"
                v.style += "cursor:pointer;"
            return v
        cellView = _cbnclm_53
        @arrow
        def _cbnclm_54(e):
            td = e.target.closest and e.target.closest("#table-body td")
            if (not td) or (not (e.metaKey or e.ctrlKey)):
                return
            L = linkOf(+td.dataset.r, +td.dataset.c)
            if L:
                e.preventDefault()
                e.stopPropagation()
                followLink(L)
        document.addEventListener("click", _cbnclm_54, True)
        @arrow
        def _cbnclm_55(e):
            td = e.target.closest and e.target.closest("#table-body td.has-link")
            if td and (not td.title):
                const L = linkOf(+td.dataset.r, +td.dataset.c)
                if L:
                    td.title = (((L.url or "") + "\n") + ("⌘" if isMac() else "Ctrl")) + "+click to follow"
        document.addEventListener("mouseover", _cbnclm_55)
        # after anything moves the selection or redraws it, the dropdown arrow and message follow
        _draw = drawSel
        def _cbnclm_56():
            out = _draw.apply(this, arguments)
            try:
                updateDvUi()
            except Exception as e:
                pass
            return out
        drawSel = _cbnclm_56
        sc = scroller()
        if sc:
            @arrow
            def _cbnclm_57():
                if dvMenu:
                    closeDvMenu()
                drawCircles()
            sc.addEventListener("scroll", _cbnclm_57, {"passive": True})
        # keys: Alt+Down opens the list, Ctrl/Cmd+K makes a link
        @arrow
        def _cbnclm_58(e):
            if (e.altKey and (e.key == "ArrowDown")) and (not isEditingNow()):
                const rule = ruleAt(sel.act.r, sel.act.c)
                if rule and (rule.type == "list"):
                    e.preventDefault()
                    toggleDvMenu()
            if ((((e.metaKey or e.ctrlKey) and (not e.shiftKey)) and (not e.altKey)) and (e.key.toLowerCase() == "k")) and (not document.querySelector(".dlg")):
                const t = e.target
                const typing = (t and (((t.tagName == "INPUT") or (t.tagName == "TEXTAREA")) or t.isContentEditable)) and (t.id != "cell-editor")
                if typing:
                    return
                e.preventDefault()
                if isEditingNow():
                    commitEdit(0, 0)
                linkDialog()
        document.addEventListener("keydown", _cbnclm_58, True)
        buildRibbon()
        if (typeof(initGrid)) == "function":
            try:
                initGrid()
            except Exception as e:
                pass
        updateDvUi()
    window.ImbuerPro = {"ruleAt": ruleAt, "invalidReason": invalidReason, "listItems": listItems, "isInvalid": isInvalid, "linkOf": linkOf, "followLink": followLink, "buildPivot": buildPivot, "fillPivot": fillPivot, "mergeAt": mergeAt, "mergeCells": mergeCells, "unmergeCells": unmergeCells, "goalSeek": goalSeek, "pivotDialog": pivotDialog, "validationDialog": validationDialog, "linkDialog": linkDialog, "toggleCircles": toggleCircles}
    if document.readyState == "loading":
        document.addEventListener("DOMContentLoaded", lambda: setTimeout(init, 0))
    else:
        setTimeout(init, 0)
_cbnclm_1()
