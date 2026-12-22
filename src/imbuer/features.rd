# radix: js
# features.js — Imbuer's bigger features: conditional formatting, charts,
# sparklines, sorting & filtering, notes, data tools, style galleries,
# freeze panes and templates! (Loaded after app.js and ribbon.js.)
# ==========================================
# CONDITIONAL FORMATTING
# ==========================================
CF_PRESETS = {"red": {"label": "Light Red Fill with Dark Red Text", "fill": "#ffc7ce", "color": "#9c0006"}, "yellow": {"label": "Yellow Fill with Dark Yellow Text", "fill": "#ffeb9c", "color": "#9c5700"}, "green": {"label": "Green Fill with Dark Green Text", "fill": "#c6efce", "color": "#006100"}, "lightRed": {"label": "Light Red Fill", "fill": "#ffc7ce"}, "redText": {"label": "Red Text", "color": "#c00000"}, "boldBlue": {"label": "Bold Blue Text", "color": "#1f4e9a", "b": True}}
CF_BARS = {"Blue": "#638ec6", "Green": "#63be7b", "Red": "#f8696b", "Orange": "#ffb628", "Light Blue": "#5a8ac6", "Purple": "#b17ed8"}
CF_SCALES = {"Green - Yellow - Red": ["#63be7b", "#ffeb84", "#f8696b"], "Red - Yellow - Green": ["#f8696b", "#ffeb84", "#63be7b"], "Green - White": ["#ffffff", "#63be7b"], "White - Red": ["#ffffff", "#f8696b"], "Blue - White - Red": ["#5a8ac6", "#fcfcff", "#f8696b"], "Yellow - Green": ["#ffef9c", "#63be7b"]}
CF_ICONS = {"Arrows": [{"ch": "▲", "color": "#21a366"}, {"ch": "▶", "color": "#e6a100"}, {"ch": "▼", "color": "#d13438"}], "Traffic Lights": [{"ch": "●", "color": "#21a366"}, {"ch": "●", "color": "#f2b600"}, {"ch": "●", "color": "#d13438"}], "Stars": [{"ch": "★", "color": "#f2b600"}, {"ch": "★", "color": "#c9c9c9"}, {"ch": "☆", "color": "#b0b0b0"}], "Flags": [{"ch": "⚑", "color": "#21a366"}, {"ch": "⚑", "color": "#f2b600"}, {"ch": "⚑", "color": "#d13438"}], "Ratings": [{"ch": "▰▰▰", "color": "#2f6fcf"}, {"ch": "▰▰▱", "color": "#2f6fcf"}, {"ch": "▰▱▱", "color": "#2f6fcf"}]}
cfStats = new Map()
def cfPrepare():
    cfStats = new Map()
    @arrow
    def _cbds1m_1(s, si):
        for rule in s.cf or []:
            const nums = []
            const texts = new Map()
            cfor let r = rule.r0; r <= Math.min(rule.r1, s.rows); r += 1:
                cfor let c = rule.c0; c <= Math.min(rule.c1, s.cols - 1); c += 1:
                    const v = (calc.values[si] or {})[idOf(r, c)]
                    if ((v == undefined) or (v is null)) or (v == ""):
                        continue
                    if (typeof(v)) == "number":
                        nums.push(v)
                    const key = String(v.code if isErrVal(v) else v).toLowerCase()
                    texts.set(key, (texts.get(key) or 0) + 1)
            const sorted = nums.slice().sort(lambda a, b: a - b)
            const st = {"min": sorted[0] if sorted.length else 0, "max": sorted[sorted.length - 1] if sorted.length else 0, "avg": (nums.reduce(lambda a, b: a + b, 0) / nums.length) if nums.length else 0, "sorted": sorted, "texts": texts}
            if (rule.type == "top") or (rule.type == "bottom"):
                const n = Math.max(1, Math.round((sorted.length * rule.n) / 100)) if rule.pct else rule.n
                st.cut = sorted[Math.max(0, sorted.length - n)] if (rule.type == "top") else sorted[Math.min(sorted.length - 1, n - 1)]
            cfStats.set(rule.id, st)
    book.sheets.forEach(_cbds1m_1)
def cfMatch(rule, st, v):
    num = v if ((typeof(v)) == "number") else None
    txt = "" if ((v is null) or (v == undefined)) else String(v.code if isErrVal(v) else v)
    switch rule.type:
        case "cell":
            js(r"""{
            const a = parseFloat(rule.a), b = parseFloat(rule.b);
            if (rule.op === 'contains') return txt !== '' && txt.toLowerCase().includes(String(rule.a).toLowerCase());
            if (rule.op === 'eq') return isFinite(a) && num !== null ? num === a : txt !== '' && txt.toLowerCase() === String(rule.a).toLowerCase();
            if (num === null) return false;
            if (rule.op === 'gt') return num > a;
            if (rule.op === 'lt') return num < a;
            if (rule.op === 'between') return num >= Math.min(a, b) && num <= Math.max(a, b);
            return false;
        }""")
        case "dup":
            return (txt != "") and ((st.texts.get(txt.toLowerCase()) or 0) > 1)
        case "unique":
            return (txt != "") and ((st.texts.get(txt.toLowerCase()) or 0) == 1)
        case "top":
            return ((num is not null) and (st.cut != undefined)) and (num >= st.cut)
        case "bottom":
            return ((num is not null) and (st.cut != undefined)) and (num <= st.cut)
        case "above":
            return (num is not null) and (num > st.avg)
        case "below":
            return (num is not null) and (num < st.avg)
    return False
# What every rule covering a cell adds (earlier rules win, like Excel)!
def cfFor(r, c, v):
    s = sh()
    if (not s.cf) or (not s.cf.length):
        return None
    out = None
    cfor let i = s.cf.length - 1; i >= 0; i -= 1:
        const rule = s.cf[i]
        if (((r < rule.r0) or (r > rule.r1)) or (c < rule.c0)) or (c > rule.c1):
            continue
        const st = cfStats.get(rule.id)
        if not st:
            continue
        out = out or {}
        if rule.type == "bar":
            if (typeof(v)) != "number":
                continue
            const lo = Math.min(0, st.min)
            const hi = st.max
            const frac = Math.max(0, (v - lo) / (hi - lo)) if (hi > lo) else (1 if (v > 0) else 0)
            out.bar = ("linear-gradient(90deg, " + String(rule.color) + ", " + String(mixHex(rule.color, "#ffffff", 0.72)) + ")")
            out.barSize = f"calc((100% - 4px) * {frac.toFixed(4)})"
        elif rule.type == "scale":
            if (typeof(v)) != "number":
                continue
            const t = ((v - st.min) / (st.max - st.min)) if (st.max > st.min) else 0.5
            const cs = rule.colors
            out.fill = (mixHex(cs[0], cs[1], t * 2) if (t < 0.5) else mixHex(cs[1], cs[2], (t - 0.5) * 2)) if (cs.length == 3) else mixHex(cs[0], cs[1], t)
        elif rule.type == "icons":
            if (typeof(v)) != "number":
                continue
            const t = ((v - st.min) / (st.max - st.min)) if (st.max > st.min) else 1
            const set = CF_ICONS[rule.set] or CF_ICONS.Arrows
            out.icon = set[0] if (t >= (2 / 3)) else (set[1] if (t >= (1 / 3)) else set[2])
        elif cfMatch(rule, st, v):
            const p = CF_PRESETS[rule.preset] or CF_PRESETS.red
            if p.fill:
                out.fill = p.fill
            if p.color:
                out.color = p.color
            if p.b:
                out.b = True
    return out
def cfTargetRange():
    R = rng()
    if rangeSize(R) > 1:
        return R
    if hasData(R.r0, R.c0):
        return currentRegion(R.r0, R.c0)
    return R
def addCfRule(rule):
    R = cfTargetRange()
    rule = Object.assign({"id": uid()}, R, rule)
    @arrow
    def _cbds1m_2():
        sh().cf.push(rule)
    change(_cbds1m_2)
    # Sweep the new rule across its cells!
    n = 0
    cfor let r = R.r0; r <= R.r1; r += 1:
        cfor let c = R.c0; c <= R.c1; c += 1:
            js(r"""if (n++ < 400) animCell(r, c, 'pop', Math.min(600, ((r - R.r0) + (c - R.c0)) * 18));""")
    toast(("Conditional formatting added to " + rangeText(R)) + "!")
async def cfRuleDialog(op):
    titles = {"gt": "Greater Than", "lt": "Less Than", "between": "Between", "eq": "Equal To", "contains": "Text that Contains", "dup": "Duplicate Values", "top": "Top 10 Items", "bottom": "Bottom 10 Items"}
    v = valueAt(sel.act.r, sel.act.c)
    def_ = v if ((typeof(v)) == "number") else ("" if cfStats.size else "")
    fields = ""
    if op == "between":
        fields = f"<div class=\"dlg-row\"><input class=\"dlg-input\" id=\"cf-a\" value=\"{escapeHtml(String(def_))}\" placeholder=\"From\"><span>and</span><input class=\"dlg-input\" id=\"cf-b\" placeholder=\"To\"></div>"
    elif (op == "top") or (op == "bottom"):
        fields = "<div class=\"dlg-row\"><input class=\"dlg-input\" id=\"cf-a\" type=\"number\" value=\"10\" min=\"1\" style=\"width:90px\"><label class=\"dlg-check\"><input type=\"checkbox\" id=\"cf-pct\"> %</label></div>"
    elif op != "dup":
        fields = f"<input class=\"dlg-input\" id=\"cf-a\" value=\"{escapeHtml(String(def_))}\">"
    presets = Object.keys(CF_PRESETS).map(lambda k: f"<option value=\"{k}\">{CF_PRESETS[k].label}</option>").join("")
    @arrow
    def _cbds1m_3(d):
        sel2 = d.querySelector("#cf-preset")
        @arrow
        def _cbds1m_4():
            p = CF_PRESETS[sel2.value]
            pv = d.querySelector("#cf-prev")
            pv.style.background = p.fill or ""
            pv.style.color = p.color or ""
            pv.style.fontWeight = 700 if p.b else 400
        upd = _cbds1m_4
        sel2.addEventListener("change", upd)
        upd()
    r = await openDialog({"title": titles[op], "width": 420, "body": ("<p class=\"dlg-text\">Format cells that " + String("are <b>duplicates</b>" if (op == "dup") else ("contain the text" if (op == "contains") else ("rank in the <b>top</b>" if (op == "top") else ("rank in the <b>bottom</b>" if (op == "bottom") else (("are <b>" + titles[op].toUpperCase()) + "</b>"))))) + ":</p>" + String(fields) + "\n            <label class=\"dlg-field\"><span>with</span><select id=\"cf-preset\">" + String(presets) + "</select></label>\n            <div class=\"cf-preview\" id=\"cf-prev\">AaBbCc 123</div>"), "onOpen": _cbds1m_3})
    if r.value != "ok":
        return
    d = r.el
    a = d.querySelector("#cf-a").value if d.querySelector("#cf-a") else ""
    b = d.querySelector("#cf-b").value if d.querySelector("#cf-b") else ""
    preset = d.querySelector("#cf-preset").value
    if op == "dup":
        addCfRule({"type": "dup", "preset": preset})
    elif (op == "top") or (op == "bottom"):
        addCfRule({"type": op, "n": Math.max(1, parseInt(a, 10) or 10), "pct": d.querySelector("#cf-pct").checked, "preset": preset})
    else:
        addCfRule({"type": "cell", "op": op, "a": a, "b": b, "preset": preset})
def cfDescribe(rule):
    R = rangeText(rule)
    switch rule.type:
        case "bar":
            return ["Data Bar", R, f"<span class=\"cf-sw\" style=\"background:linear-gradient(90deg,{rule.color},#fff)\"></span>"]
        case "scale":
            return ["Color Scale", R, ("<span class=\"cf-sw\" style=\"background:linear-gradient(90deg," + String(rule.colors.join(",")) + ")\"></span>")]
        case "icons":
            return ["Icon Set: " + rule.set, R, (CF_ICONS[rule.set] or []).map(lambda i: f"<b style=\"color:{i.color}\">{i.ch}</b>").join("")]
        case "cell":
            return [(({"gt": "Value > ", "lt": "Value < ", "eq": "Value = ", "between": "Between ", "contains": "Contains "}[rule.op] or "") + rule.a) + ((" and " + rule.b) if (rule.op == "between") else ""), R, presetSwatch(rule.preset)]
        case "dup":
            return ["Duplicate values", R, presetSwatch(rule.preset)]
        case "unique":
            return ["Unique values", R, presetSwatch(rule.preset)]
        case "top":
            return [("Top " + rule.n) + ("%" if rule.pct else ""), R, presetSwatch(rule.preset)]
        case "bottom":
            return [("Bottom " + rule.n) + ("%" if rule.pct else ""), R, presetSwatch(rule.preset)]
        case "above":
            return ["Above average", R, presetSwatch(rule.preset)]
        case "below":
            return ["Below average", R, presetSwatch(rule.preset)]
    return [rule.type, R, ""]
def presetSwatch(k):
    p = CF_PRESETS[k] or CF_PRESETS.red
    return ("<span class=\"cf-sw txt\" style=\"background:" + String(p.fill or "transparent") + ";color:" + String(p.color or "inherit") + ";font-weight:" + String(700 if p.b else 400) + "\">Aa</span>")
async def cfManage():
    s = sh()
    @arrow
    def _cbds1m_5(d):
        list = d.querySelector("#cf-list")
        @arrow
        def _cbds1m_6(rule, i):
            a, b, c = cfDescribe(rule)
            return ("<div class=\"cf-row\"><span class=\"cf-prev\">" + String(c) + "</span><b>" + String(escapeHtml(a)) + "</b><em>" + String(b) + "</em><button data-up=\"" + String(i) + "\" title=\"Higher priority\"" + String(" disabled" if (i == 0) else "") + ">▲</button><button data-del=\"" + String(i) + "\" title=\"Delete rule\">" + String(ico("trash")) + "</button></div>")
        list.innerHTML = s.cf.map(_cbds1m_6).join("") if s.cf.length else "<p class=\"dlg-hint\">This sheet has no rules yet! Try Home → Conditional Formatting!</p>"
    draw = _cbds1m_5
    @arrow
    def _cbds1m_7(d):
        draw(d)
        @arrow
        def _cbds1m_8(e):
            del_ = e.target.closest("[data-del]")
            up = e.target.closest("[data-up]")
            if del_:
                change(lambda: s.cf.splice(+del_.dataset.del, 1))
                draw(d)
            if up:
                const i = +up.dataset.up
                @arrow
                def _cbds1m_9():
                    const [x] = s.cf.splice(i, 1)
                    s.cf.splice(i - 1, 0, x)
                change(_cbds1m_9)
                draw(d)
        d.querySelector("#cf-list").addEventListener("click", _cbds1m_8)
    await openDialog({"title": "Conditional Formatting Rules", "width": 520, "body": "<div id=\"cf-list\" class=\"cf-list\"></div>", "buttons": [{"label": "Done", "value": "ok", "primary": True}], "onOpen": _cbds1m_7})
def cfClear(all):
    s = sh()
    R = rng()
    @arrow
    def _cbds1m_10():
        if all:
            s.cf = []
        else:
            s.cf = s.cf.filter(lambda rule: (((rule.r1 < R.r0) or (rule.r0 > R.r1)) or (rule.c1 < R.c0)) or (rule.c0 > R.c1))
    change(_cbds1m_10)
    toast("Cleared every rule on this sheet!" if all else "Cleared rules from the selection!")
# ==========================================
# CELL STYLES & TABLE STYLES
# ==========================================
CELL_STYLES = [{"group": "Good, Bad and Neutral", "items": [["Normal", {}], ["Good", {"fill": "#c6efce", "color": "#006100"}], ["Bad", {"fill": "#ffc7ce", "color": "#9c0006"}], ["Neutral", {"fill": "#ffeb9c", "color": "#9c5700"}]]}, {"group": "Data and Model", "items": [["Calculation", {"fill": "#f2f2f2", "color": "#fa7d00", "b": True, "bt": "thin #7f7f7f", "bb": "thin #7f7f7f", "bl": "thin #7f7f7f", "br": "thin #7f7f7f"}], ["Check Cell", {"fill": "#a5a5a5", "color": "#ffffff", "b": True, "bt": "thick #3f3f3f", "bb": "thick #3f3f3f", "bl": "thick #3f3f3f", "br": "thick #3f3f3f"}], ["Explanatory", {"color": "#7f7f7f", "i": True}], ["Input", {"fill": "#ffcc99", "color": "#3f3f76", "bt": "thin #7f7f7f", "bb": "thin #7f7f7f", "bl": "thin #7f7f7f", "br": "thin #7f7f7f"}], ["Linked Cell", {"color": "#fa7d00", "bb": "double #ff8001"}], ["Note", {"fill": "#ffffcc", "bt": "thin #b2b2b2", "bb": "thin #b2b2b2", "bl": "thin #b2b2b2", "br": "thin #b2b2b2"}], ["Output", {"fill": "#f2f2f2", "color": "#3f3f3f", "b": True, "bt": "thin #3f3f3f", "bb": "thin #3f3f3f", "bl": "thin #3f3f3f", "br": "thin #3f3f3f"}], ["Warning Text", {"color": "#ff0000"}]]}, {"group": "Titles and Headings", "items": [["Title", {"size": 20, "b": True, "color": "#44546a"}], ["Heading 1", {"size": 16, "b": True, "color": "#44546a", "bb": "thick #4472c4"}], ["Heading 2", {"size": 14, "b": True, "color": "#44546a", "bb": "thick #a2b8e1"}], ["Heading 3", {"b": True, "color": "#44546a", "bb": "thin #8ea9db"}], ["Total", {"b": True, "bt": "thin #4472c4", "bb": "double #4472c4"}]]}, {"group": "Themed Cell Styles", "items": ["#4472c4", "#ed7d31", "#a5a5a5", "#ffc000", "#5b9bd5", "#70ad47"].map(lambda c, i: [f"Accent {i + 1}", {"fill": c, "color": "#ffffff"}]).concat(["#4472c4", "#ed7d31", "#a5a5a5", "#ffc000", "#5b9bd5", "#70ad47"].map(lambda c, i: [f"20% - Accent {i + 1}", {"fill": mixHex(c, "#ffffff", 0.8)}]))}, {"group": "Imbuer Gel", "items": [["Gel Lime", {"fill": GEL_COLORS[0], "color": "#1f4d00", "b": True}], ["Gel Sky", {"fill": GEL_COLORS[1], "color": "#073b66", "b": True}], ["Gel Rose", {"fill": GEL_COLORS[2], "color": "#6b0f2f", "b": True}], ["Gel Amber", {"fill": GEL_COLORS[3], "color": "#5a3d00", "b": True}], ["Gel Grape", {"fill": GEL_COLORS[4], "color": "#3a1670", "b": True}], ["Gel Mint", {"fill": GEL_COLORS[5], "color": "#0b4a3c", "b": True}], ["Gel Tangerine", {"fill": GEL_COLORS[6], "color": "#5c2600", "b": True}], ["Gel Glass", {"fill": GEL_COLORS[7], "color": "#2d3a4a", "b": True}]]}]
def previewStyle(st):
    css = ""
    if st.fill:
        css += f"background:{st.fill};"
    if st.color:
        css += f"color:{st.color};"
    if st.b:
        css += "font-weight:700;"
    if st.i:
        css += "font-style:italic;"
    if st.size:
        css += f"font-size:{Math.min(16, st.size)}px;"
    @arrow
    def _cbds1m_11(k, side):
        if st[k]:
            const [kind, col] = st[k].split(" ")
            css += ("border-" + String(side) + ":" + String(2 if (kind == "thick") else (3 if (kind == "double") else 1)) + "px " + String("double" if (kind == "double") else "solid") + " " + String(col) + ";")
    edge = _cbds1m_11
    edge("bt", "top")
    edge("bb", "bottom")
    edge("bl", "left")
    edge("br", "right")
    return css
def applyCellStyle(st):
    s = sh()
    @arrow
    def _cbds1m_12():
        @arrow
        def _cbds1m_13(r, c):
            id = idOf(r, c)
            cur = s.styles[id] or {}
            keep = {}
            @arrow
            def _cbds1m_14(k):
                if cur[k] != undefined:
                    keep[k] = cur[k]
            ["fmt", "dec", "sep", "check", "wrap", "align", "valign", "indent"].forEach(_cbds1m_14)
            next = Object.assign(keep, JSON.parse(JSON.stringify(st)))
            if Object.keys(next).length:
                s.styles[id] = next
            else:
                del s.styles[id]
        forEachSelected(_cbds1m_13)
    change(_cbds1m_12)
    pulseSelection()
def galleryHtml(groups, cls):
    return ("<div class=\"gal " + String(cls or "") + "\">" + String(groups.map(lambda g, gi: ("<div class=\"gal-head\">" + String(escapeHtml(g.group)) + "</div><div class=\"gal-grid\">" + String(g.items.map(lambda it, ii: f"<button class=\"gal-item\" data-g=\"{gi}\" data-i=\"{ii}\" style=\"{previewStyle(it[1])}\" title=\"{escapeHtml(it[0])}\">{escapeHtml(it[0])}</button>").join("")) + "</div>")).join("")) + "</div>")
TABLE_STYLES = [["Blue", "#4472c4"], ["Orange", "#ed7d31"], ["Gray", "#7f7f7f"], ["Gold", "#bf8f00"], ["Sky", "#2e86c1"], ["Green", "#548235"], ["Lime", "#5fa700"], ["Purple", "#7030a0"], ["Rose", "#c2185b"], ["Teal", "#00897b"]]
def tableThumb(color, light):
    h = f"<span class=\"tt\" style=\"--tc:{color}\">"
    cfor let r = 0; r < 5; r += 1:
        h += "<i>"
        cfor let c = 0; c < 4; c += 1:
            h += ("<b style=\"background:" + String((mixHex(color, "#ffffff", 0.55) if light else color) if (r == 0) else (mixHex(color, "#ffffff", 0.92 if light else 0.8) if (r % 2) else "#fff")) + "\"></b>")
        h += "</i>"
    return h + "</span>"
def applyTableStyle(color, light):
    R = cfTargetRange()
    if R.r0 == R.r1:
        toast("Select a block of data with a header row first!")
        return
    s = sh()
    band = mixHex(color, "#ffffff", 0.92 if light else 0.8)
    line = mixHex(color, "#ffffff", 0.45)
    @arrow
    def _cbds1m_15():
        cfor let r = R.r0; r <= R.r1; r += 1:
            cfor let c = R.c0; c <= R.c1; c += 1:
                const id = idOf(r, c)
                const st = Object.assign({}, s.styles[id] or {})
                del st.fill
                del st.color
                del st.bt
                del st.bb
                del st.bl
                del st.br
                if r == R.r0:
                    st.fill = mixHex(color, "#ffffff", 0.55) if light else color
                    st.color = "#1f1f1f" if light else "#ffffff"
                    st.b = True
                    st.bb = "thin " + color
                else:
                    if ((r - R.r0) % 2) == 1:
                        st.fill = band
                    st.bb = "thin " + line
                if r == R.r1:
                    st.bb = "thin " + color
                s.styles[id] = st
        s.filter = {"r0": R.r0, "c0": R.c0, "r1": R.r1, "c1": R.c1, "cols": {}}
        sel.anchor = {"r": R.r0, "c": R.c0}
        sel.focus = {"r": R.r1, "c": R.c1}
    change(_cbds1m_15, {"rebuild": True})
    cfor let r = R.r0; r <= R.r1; r += 1:
        cfor let c = R.c0; c <= R.c1; c += 1:
            animCell(r, c, "pop", ((r - R.r0) * 30) + ((c - R.c0) * 12))
    drawSel({"shine": True})
    toast(("Formatted " + rangeText(R)) + " as a table, with filters!")
# ==========================================
# CHARTS (SVG, animated, draggable)
# ==========================================
selectedChart = None
animateChartIds = new Set()
def chartSheetIndex(ch):
    i = book.sheets.findIndex(lambda s: s.charts.includes(ch))
    return book.active if (i < 0) else i
def chartData(ch):
    si = chartSheetIndex(ch)
    R = ch.src
    vals = calc.values[si] or {}
    @arrow
    def _cbds1m_16(r, c):
        v = vals[idOf(r, c)]
        return None if (v == undefined) else v
    val = _cbds1m_16
    isText = lambda v: ((typeof(v)) == "string") and (v != "")
    num = lambda v: v if ((typeof(v)) == "number") else ((+v) if ((typeof(v)) == "boolean") else None)
    rows = (R.r1 - R.r0) + 1
    cols = (R.c1 - R.c0) + 1
    headRow = False
    if rows > 1:
        cfor let c = R.c0; c <= R.c1; c += 1:
            if isText(val(R.r0, c)):
                headRow = True
    catCol = False
    if cols > 1:
        cfor let r = R.r0 + (1 if headRow else 0); r <= R.r1; r += 1:
            if isText(val(r, R.c0)):
                catCol = True
    if ((cols > 1) and headRow) and (val(R.r0, R.c0) is null):
        catCol = True
    dr0 = R.r0 + (1 if headRow else 0)
    dc0 = R.c0 + (1 if catCol else 0)
    nR = (R.r1 - dr0) + 1
    nC = (R.c1 - dc0) + 1
    @arrow
    def _cbds1m_17(r, c):
        v = val(r, c)
        return "" if (v is null) else (displayText(r, c) if (si == book.active) else String(plainValue(v)))
    label = _cbds1m_17
    byCol = (ch.type == "scatter") or (nR >= nC)
    cats = []
    series = []
    if byCol:
        cfor let r = dr0; r <= R.r1; r += 1:
            cats.push(label(r, R.c0) if catCol else String((r - dr0) + 1))
        cfor let c = dc0; c <= R.c1; c += 1:
            const vs = []
            cfor let r = dr0; r <= R.r1; r += 1:
                vs.push(num(val(r, c)))
            series.push({"name": label(R.r0, c) if headRow else ("Series " + ((c - dc0) + 1)), "vals": vs})
    else:
        cfor let c = dc0; c <= R.c1; c += 1:
            cats.push(label(R.r0, c) if headRow else String((c - dc0) + 1))
        cfor let r = dr0; r <= R.r1; r += 1:
            const vs = []
            cfor let c = dc0; c <= R.c1; c += 1:
                vs.push(num(val(r, c)))
            series.push({"name": label(r, R.c0) if catCol else ("Series " + ((r - dr0) + 1)), "vals": vs})
    return {"cats": cats, "series": series.slice(0, 12)}
def niceScale(lo, hi, ticks):
    if lo == hi:
        if lo == 0:
            hi = 1
        elif lo > 0:
            lo = 0
        else:
            hi = 0
    span = hi - lo
    raw = span / Math.max(1, ticks)
    mag = Math.pow(10, Math.floor(Math.log10(raw)))
    step = [1, 2, 2.5, 5, 10].map(lambda m: m * mag).find(lambda s: s >= raw) or (10 * mag)
    min = Math.floor(lo / step) * step
    max = Math.ceil(hi / step) * step
    out = []
    cfor let v = min; v <= (max + (step / 2)); v += step:
        out.push(Math.round(v / step) * step)
    return {"min": min, "max": max, "step": step, "ticks": out}
def shortNum(v):
    a = Math.abs(v)
    if a >= 1e9:
        return parseFloat((v / 1e9).toFixed(1)) + "B"
    if a >= 1e6:
        return parseFloat((v / 1e6).toFixed(1)) + "M"
    if a >= 1e4:
        return parseFloat((v / 1e3).toFixed(1)) + "K"
    return fmtGeneral(Math.round(v * 1000) / 1000)
def arcPath(cx, cy, r0, r1, a0, a1):
    big = 1 if ((a1 - a0) > Math.PI) else 0
    p = lambda r, a: f"{(cx + (r * Math.cos(a))).toFixed(2)} {(cy + (r * Math.sin(a))).toFixed(2)}"
    if (a1 - a0) >= ((Math.PI * 2) - 1e-6):
        a1 = (a0 + (Math.PI * 2)) - 1e-4
    if r0 <= 0:
        return f"M{cx} {cy} L{p(r1, a0)} A{r1} {r1} 0 {big} 1 {p(r1, a1)} Z"
    return f"M{p(r1, a0)} A{r1} {r1} 0 {big} 1 {p(r1, a1)} L{p(r0, a1)} A{r0} {r0} 0 {big} 0 {p(r0, a0)} Z"
def chartSvg(ch, W, H):
    if ch.type == "image":
        return ("<svg viewBox=\"0 0 " + String(W) + " " + String(H) + "\" width=\"" + String(W) + "\" height=\"" + String(H) + "\"><image href=\"" + String(escapeHtml(ch.img or "")) + "\" x=\"0\" y=\"0\" width=\"" + String(W) + "\" height=\"" + String(H) + "\" preserveAspectRatio=\"xMidYMid meet\"/></svg>")
    js(r"""const { cats, series } = chartData(ch);""")
    declare cats, series
    esc = escapeHtml
    dark = document.body.classList.contains("dark")
    ink = "#c8c8c8" if dark else "#595959"
    grid = "#3a3a3a" if dark else "#e4e4e4"
    if (not series.length) or (not cats.length):
        return f"<svg viewBox=\"0 0 {W} {H}\"><text x=\"{W / 2}\" y=\"{H / 2}\" text-anchor=\"middle\" fill=\"{ink}\" font-size=\"12\">No data to chart!</text></svg>"
    color = lambda i: CHART_COLORS[i % CHART_COLORS.length]
    svg = f"<svg viewBox=\"0 0 {W} {H}\" width=\"{W}\" height=\"{H}\" font-size=\"11\" fill=\"{ink}\">"
    pie = (ch.type == "pie") or (ch.type == "doughnut")
    # Legend: centered rows that wrap to fit the card!
    legendItems = (cats.map(lambda c, i: {"name": c, "color": color(i)}) if pie else series.map(lambda s, i: {"name": s.name, "color": color(i)})).slice(0, 16)
    rowsL = [[]]
    lx = 0
    @arrow
    def _cbds1m_18(it):
        name = (it.name.slice(0, 15) + "…") if (it.name.length > 16) else it.name
        w = 18 + (name.length * 6.1)
        if ((lx + w) > (W - 16)) and rowsL[rowsL.length - 1].length:
            rowsL.push([])
            lx = 0
        rowsL[rowsL.length - 1].push({**it, "name": name, "x": lx, "w": w})
        lx += w + 10
    legendItems.forEach(_cbds1m_18)
    showLegend = pie or (series.length > 1)
    legendH = ((rowsL.length * 16) + 8) if showLegend else 0
    @arrow
    def _cbds1m_19(row, ri):
        width = row.reduce(lambda a, it: (a + it.w) + 10, -10)
        x0 = Math.max(4, (W - width) / 2)
        y = ((H - legendH) + 14) + (ri * 16)
        return row.map(lambda it: f"<rect x=\"{(x0 + it.x).toFixed(1)}\" y=\"{y - 8}\" width=\"9\" height=\"9\" rx=\"2\" fill=\"{it.color}\"/><text x=\"{((x0 + it.x) + 13).toFixed(1)}\" y=\"{y}\">{esc(it.name)}</text>").join("")
    legendSvg = ("<g class=\"legend\">" + String(rowsL.map(_cbds1m_19).join("")) + "</g>")
    bottom = legendH
    if pie:
        const vals = series[0].vals.map(lambda v: v if (v and (v > 0)) else 0)
        const total = vals.reduce(lambda a, b: a + b, 0)
        const cx = W / 2
        const cy = ((H - bottom) / 2) + 2
        const R = Math.max(10, (Math.min(W, H - bottom) / 2) - 12)
        const inner = (R * 0.55) if (ch.type == "doughnut") else 0
        const mid = f"m{ch.id}{Math.random().toString(36).slice(2, 6)}"
        svg += f"<defs><mask id=\"{mid}\"><circle class=\"sweep\" cx=\"{cx}\" cy=\"{cy}\" r=\"{(R / 2) + 4}\" fill=\"none\" stroke=\"#fff\" stroke-width=\"{R + 10}\" pathLength=\"1\" transform=\"rotate(-90 {cx} {cy})\"/></mask></defs><g mask=\"url(#{mid})\">"
        let a = (-Math.PI) / 2
        @arrow
        def _cbds1m_20(v, i):
            if (not total) or (not v):
                return
            a1 = a + (((v / total) * Math.PI) * 2)
            svg += ("<path class=\"slice\" d=\"" + String(arcPath(cx, cy, inner, R, a, a1)) + "\" fill=\"" + String(color(i)) + "\" stroke=\"" + String("#262626" if dark else "#fff") + "\" stroke-width=\"1.5\"><title>" + String(esc(cats[i])) + ": " + String(esc(shortNum(v))) + " (" + String(((v / total) * 100).toFixed(1)) + "%)</title></path>")
            am = (a + a1) / 2
            lr = ((inner + R) / 2) if inner else (R * 0.64)
            if (v / total) > 0.06:
                svg += f"<text class=\"slice-lbl\" x=\"{(cx + (lr * Math.cos(am))).toFixed(1)}\" y=\"{((cy + (lr * Math.sin(am))) + 4).toFixed(1)}\" text-anchor=\"middle\" fill=\"#fff\" font-weight=\"700\">{Math.round((v / total) * 100)}%</text>"
            a = a1
        vals.forEach(_cbds1m_20)
        svg += "</g>"
        if not total:
            svg += f"<text x=\"{cx}\" y=\"{cy}\" text-anchor=\"middle\">No positive values!</text>"
        return (svg + legendSvg) + "</svg>"
    all = []
    @arrow
    def _cbds1m_22(s):
        @arrow
        def _cbds1m_23(v):
            if v is not null:
                all.push(v)
        return s.vals.forEach(_cbds1m_23)
    series.forEach(_cbds1m_22)
    lo = Math.min(0, *all)
    hi = Math.max(0, *all)
    if ch.type == "scatter":
        lo = Math.min(*all)
        hi = Math.max(*all)
    sc = niceScale(lo, hi, 5)
    labW = Math.max(26, *sc.ticks.map(lambda t: shortNum(t).length * 6.4)) + 10
    horiz = ch.type == "bar"
    catLabW = Math.min(110, Math.max(30, *cats.map(lambda c: c.length * 6.2)) + 8) if horiz else 0
    L = catLabW if horiz else labW
    T = 10
    Rm = 14
    B = 24 + bottom
    pw = Math.max(10, (W - L) - Rm)
    ph = Math.max(10, (H - T) - B)
    vy = lambda v: (T + ph) - (((v - sc.min) / (sc.max - sc.min)) * ph)
    vx = lambda v: L + (((v - sc.min) / (sc.max - sc.min)) * pw)
    # Gridlines + value axis!
    @arrow
    def _cbds1m_24(t):
        if horiz:
            svg += f"<line x1=\"{vx(t)}\" x2=\"{vx(t)}\" y1=\"{T}\" y2=\"{T + ph}\" stroke=\"{grid}\"/><text x=\"{vx(t)}\" y=\"{(T + ph) + 15}\" text-anchor=\"middle\">{esc(shortNum(t))}</text>"
        else:
            svg += f"<line x1=\"{L}\" x2=\"{L + pw}\" y1=\"{vy(t)}\" y2=\"{vy(t)}\" stroke=\"{grid}\"/><text x=\"{L - 6}\" y=\"{vy(t) + 4}\" text-anchor=\"end\">{esc(shortNum(t))}</text>"
    sc.ticks.forEach(_cbds1m_24)
    n = cats.length
    every = Math.max(1, Math.ceil(n / Math.max(1, Math.floor((ph if horiz else pw) / (16 if horiz else 54)))))
    if ch.type == "scatter":
        # x = first series, y = the rest!
        const xs = series[0].vals
        const xsN = xs.filter(lambda v: v is not null)
        const xsc = niceScale(Math.min(*xsN), Math.max(*xsN), 5)
        const sx = lambda v: L + (((v - xsc.min) / (xsc.max - xsc.min)) * pw)
        @arrow
        def _cbds1m_25(t):
            svg += f"<text x=\"{sx(t)}\" y=\"{(T + ph) + 15}\" text-anchor=\"middle\">{esc(shortNum(t))}</text>"
        xsc.ticks.forEach(_cbds1m_25)
        const ys = series.slice(1) if (series.length > 1) else [{"name": series[0].name, "vals": xs.map(lambda v, i: i + 1)}]
        let k = 0
        @arrow
        def _cbds1m_27(s, si):
            @arrow
            def _cbds1m_28(v, i):
                if (v is null) or (xs[i] is null):
                    return
                js(r"""svg += `<circle class="dot" style="--i:${k++}" cx="${sx(xs[i]).toFixed(1)}" cy="${vy(v).toFixed(1)}" r="4.5" fill="${color(si)}" fill-opacity=".85"><title>(${esc(shortNum(xs[i]))}, ${esc(shortNum(v))})</title></circle>`;""")
            return s.vals.forEach(_cbds1m_28)
        ys.forEach(_cbds1m_27)
    elif (ch.type == "column") or (ch.type == "bar"):
        const groupW = (ph if horiz else pw) / n
        const bw = Math.max(1, (groupW * 0.72) / series.length)
        let k = 0
        @arrow
        def _cbds1m_29(cat, i):
            g0 = ((T if horiz else L) + (i * groupW)) + (groupW * 0.14)
            @arrow
            def _cbds1m_30(s, j):
                v = s.vals[i]
                if v is null:
                    return
                neg = v < 0
                if horiz:
                    const x0 = vx(0)
                    const x1 = vx(v)
                    js(r"""svg += `<rect class="bar h${neg ? ' neg' : ''}" style="--i:${k++}" x="${Math.min(x0, x1).toFixed(1)}" y="${(g0 + j * bw).toFixed(1)}" width="${Math.abs(x1 - x0).toFixed(1)}" height="${(bw - 1).toFixed(1)}" rx="1.5" fill="${color(j)}"><title>${esc(s.name)} · ${esc(cat)}: ${esc(shortNum(v))}</title></rect>`;""")
                else:
                    const y0 = vy(0)
                    const y1 = vy(v)
                    js(r"""svg += `<rect class="bar${neg ? ' neg' : ''}" style="--i:${k++}" x="${(g0 + j * bw).toFixed(1)}" y="${Math.min(y0, y1).toFixed(1)}" width="${(bw - 1).toFixed(1)}" height="${Math.abs(y1 - y0).toFixed(1)}" rx="1.5" fill="${color(j)}"><title>${esc(s.name)} · ${esc(cat)}: ${esc(shortNum(v))}</title></rect>`;""")
            series.forEach(_cbds1m_30)
            if (i % every) == 0:
                const lbl = (cat.slice(0, 11) + "…") if (cat.length > 12) else cat
                if horiz:
                    svg += f"<text x=\"{L - 6}\" y=\"{(((T + (i * groupW)) + (groupW / 2)) + 4).toFixed(1)}\" text-anchor=\"end\">{esc(lbl)}</text>"
                else:
                    svg += f"<text x=\"{((L + (i * groupW)) + (groupW / 2)).toFixed(1)}\" y=\"{(T + ph) + 15}\" text-anchor=\"middle\">{esc(lbl)}</text>"
        cats.forEach(_cbds1m_29)
        if horiz:
            svg += f"<line x1=\"{vx(0)}\" x2=\"{vx(0)}\" y1=\"{T}\" y2=\"{T + ph}\" stroke=\"{ink}\" stroke-opacity=\".5\"/>"
        else:
            svg += f"<line x1=\"{L}\" x2=\"{L + pw}\" y1=\"{vy(0)}\" y2=\"{vy(0)}\" stroke=\"{ink}\" stroke-opacity=\".5\"/>"
    else:
        # line & area
        const step = (pw / (n - 1)) if (n > 1) else 0
        const px = lambda i: (L + (i * step)) if (n > 1) else (L + (pw / 2))
        @arrow
        def _cbds1m_31(cat, i):
            if (i % every) == 0:
                svg += ("<text x=\"" + String(px(i).toFixed(1)) + "\" y=\"" + String((T + ph) + 15) + "\" text-anchor=\"middle\">" + String(esc((cat.slice(0, 11) + "…") if (cat.length > 12) else cat)) + "</text>")
        cats.forEach(_cbds1m_31)
        const order = series.map(lambda s, j: j).reverse() if (ch.type == "area") else series.map(lambda s, j: j)
        @arrow
        def _cbds1m_32(j):
            s = series[j]
            pts = s.vals.map(lambda v, i: None if (v is null) else [px(i), vy(v)])
            segs = []
            cur = []
            @arrow
            def _cbds1m_33(p):
                if p:
                    cur.push(p)
                elif cur.length:
                    segs.push(cur)
                    cur = []
            pts.forEach(_cbds1m_33)
            if cur.length:
                segs.push(cur)
            @arrow
            def _cbds1m_34(seg):
                d = seg.map(lambda p, i: ((("L" if i else "M") + p[0].toFixed(1)) + " ") + p[1].toFixed(1)).join(" ")
                if ch.type == "area":
                    svg += f"<path class=\"area\" d=\"{d} L{seg[seg.length - 1][0].toFixed(1)} {vy(Math.max(sc.min, 0)).toFixed(1)} L{seg[0][0].toFixed(1)} {vy(Math.max(sc.min, 0)).toFixed(1)} Z\" fill=\"{color(j)}\" fill-opacity=\".55\"/>"
                svg += f"<path class=\"ln\" d=\"{d}\" pathLength=\"1\" fill=\"none\" stroke=\"{color(j)}\" stroke-width=\"2.4\" stroke-linejoin=\"round\" stroke-linecap=\"round\"/>"
            segs.forEach(_cbds1m_34)
            if ch.type == "line":
                @arrow
                def _cbds1m_35(p, i):
                    if p:
                        svg += ("<circle class=\"dot\" style=\"--i:" + String(i) + "\" cx=\"" + String(p[0].toFixed(1)) + "\" cy=\"" + String(p[1].toFixed(1)) + "\" r=\"3.4\" fill=\"" + String("#262626" if dark else "#fff") + "\" stroke=\"" + String(color(j)) + "\" stroke-width=\"2\"><title>" + String(esc(s.name)) + " · " + String(esc(cats[i])) + ": " + String(esc(shortNum(s.vals[i]))) + "</title></circle>")
                pts.forEach(_cbds1m_35)
        order.forEach(_cbds1m_32)
    return (svg + (legendSvg if showLegend else "")) + "</svg>"
CHART_TYPES = [["column", "chartColumn", "Column"], ["bar", "chartBar", "Bar"], ["line", "chartLine", "Line"], ["area", "chartArea", "Area"], ["pie", "chartPie", "Pie"], ["doughnut", "chartDoughnut", "Doughnut"], ["scatter", "chartScatter", "Scatter"]]
def renderCharts():
    layer = document.getElementById("charts-layer")
    if not layer:
        return
    s = sh()
    z = zf()
    keep = new Set(s.charts.map(lambda c: c.id))
    @arrow
    def _cbds1m_36(el):
        if not keep.has(el.dataset.id):
            el.remove()
    layer.querySelectorAll(".chart-obj").forEach(_cbds1m_36)
    @arrow
    def _cbds1m_37(ch):
        el = layer.querySelector(f".chart-obj[data-id=\"{ch.id}\"]")
        if not el:
            el = document.createElement("div")
            el.className = "chart-obj"
            el.dataset.id = ch.id
            el.innerHTML = ("<div class=\"chart-head\"><span class=\"chart-title\"></span></div><div class=\"chart-body\"></div><div class=\"chart-stats\" hidden></div>\n                <div class=\"chart-tools\">" + String(CHART_TYPES.map(lambda t: f"<button data-ct=\"{t[0]}\" title=\"{t[2]}\">{ico(t[1])}</button>").join("")) + "<span class=\"ct-sep\"></span><button data-ca=\"data\" title=\"Use the selected cells as data\">" + String(ico("table")) + "</button><button data-ca=\"title\" title=\"Edit title\">" + String(ico("pencil")) + "</button><button data-ca=\"del\" title=\"Delete chart\">" + String(ico("trash")) + "</button></div>\n                <i class=\"chart-rz\"></i>")
            layer.appendChild(el)
        el.style.left = (ch.x * z) + "px"
        el.style.top = (ch.y * z) + "px"
        el.style.width = (ch.w * z) + "px"
        el.style.height = (ch.h * z) + "px"
        el.classList.toggle("sel", selectedChart == ch)
        el.dataset.kind = ch.type
        el.querySelectorAll("[data-ct]").forEach(lambda b: b.classList.toggle("on", b.dataset.ct == ch.type))
        el.querySelector(".chart-title").textContent = ch.title
        animate = animateChartIds.has(ch.id) and prefs.anim
        animateChartIds.delete(ch.id)
        el.classList.toggle("animate", animate)
        body = el.querySelector(".chart-body")
        statsEl = el.querySelector(".chart-stats")
        statsEl.hidden = not ch.stats
        if ch.stats:
            renderChartStats(ch, statsEl)
        W = Math.max(60, ch.w - 16)
        H = Math.max(40, (ch.h - 44) - (20 if ch.stats else 0))
        # the drawing is made at the chart's own size, then shown at the sheet's zoom (so a chart grows and shrinks with its cells)
        el.style.setProperty("--cz", z)
        svg = chartSvg(ch, W, H).replace(regex("^<svg ", ""), f"<svg style=\"width:{W * z}px;height:{H * z}px\" ")
        if (body._svg != svg) or animate:
            body.innerHTML = svg
            body._svg = svg
        if animate:
            el.classList.remove("animate")
            js(r"""void el.offsetWidth;""")
            el.classList.add("animate")
    s.charts.forEach(_cbds1m_37)
def insertChart(type):
    R = rng()
    if rangeSize(R) == 1:
        if not hasData(R.r0, R.c0):
            toast("Select some numbers to chart first!")
            return
        R = currentRegion(R.r0, R.c0)
    s = sh()
    z = zf()
    x = Math.round((layout.colX[Math.min(s.cols, R.c1 + 1)] / z) + 24)
    y = Math.round(layout.rowY[R.r0] / z)
    ch = {"id": uid(), "type": type, "src": {"r0": R.r0, "c0": R.c0, "r1": R.r1, "c1": R.c1}, "x": x, "y": y, "w": 460, "h": 290, "title": ""}
    data = chartData(ch)
    if not data.series.some(lambda se: se.vals.some(lambda v: v is not null)):
        toast("That range has no numbers to chart!")
        return
    ch.title = data.series[0].name if (data.series.length == 1) else (data.series[0].name if ((type == "pie") or (type == "doughnut")) else "Chart Title")
    animateChartIds.add(ch.id)
    @arrow
    def _cbds1m_38():
        s.charts.push(ch)
    change(_cbds1m_38)
    selectedChart = ch
    renderCharts()
    sc = scroller()
    if ((x * z) + (470 * z)) > (sc.scrollLeft + sc.clientWidth):
        sc.scrollTo({"left": Math.max(0, (x * z) - 60), "behavior": "smooth" if prefs.anim else "auto"})
    toast("Chart added! Drag it around, or pick another type from its toolbar!")
def deleteChart(ch):
    s = book.sheets[chartSheetIndex(ch)]
    if not s:
        return
    el = document.querySelector(f".chart-obj[data-id=\"{ch.id}\"]")
    @arrow
    def _cbds1m_39():
        @arrow
        def _cbds1m_40():
            s.charts = s.charts.filter(lambda c: c != ch)
        change(_cbds1m_40)
        selectedChart = None
    run = _cbds1m_39
    if el and prefs.anim:
        el.classList.add("leaving")
        setTimeout(run, 200)
    else:
        run()
def selectChart(ch):
    selectedChart = ch
    document.querySelectorAll(".chart-obj").forEach(lambda el: el.classList.toggle("sel", (not (not ch)) and (el.dataset.id == ch.id)))
def wireCharts():
    layer = document.getElementById("charts-layer")
    @arrow
    def _cbds1m_41(e):
        el = e.target.closest(".chart-obj")
        if not el:
            return
        e.preventDefault()
        e.stopPropagation()
        if isEditing():
            commitEdit(0, 0)
        ch = sh().charts.find(lambda c: c.id == el.dataset.id)
        if not ch:
            return
        selectChart(ch)
        tb = e.target.closest("[data-ct], [data-ca]")
        if tb:
            if tb.dataset.ct:
                @arrow
                def _cbds1m_42():
                    ch.type = tb.dataset.ct
                change(_cbds1m_42)
                animateChartIds.add(ch.id)
                renderCharts()
                playAeroClickSound(700, 0.06)
            elif tb.dataset.ca == "del":
                deleteChart(ch)
            elif tb.dataset.ca == "title":
                editChartTitle(ch)
            elif tb.dataset.ca == "data":
                const R = rng()
                if rangeSize(R) < 2:
                    toast("Select the new data on the sheet first!")
                    return
                @arrow
                def _cbds1m_43():
                    ch.src = {"r0": R.r0, "c0": R.c0, "r1": R.r1, "c1": R.c1}
                change(_cbds1m_43)
                animateChartIds.add(ch.id)
                renderCharts()
            return
        resize = e.target.closest(".chart-rz")
        z = zf()
        start = {"x": e.clientX, "y": e.clientY, "cx": ch.x, "cy": ch.y, "w": ch.w, "h": ch.h}
        moved = False
        el.classList.add("resizing" if resize else "dragging")
        @arrow
        def _cbds1m_44(ev):
            dx = (ev.clientX - start.x) / z
            dy = (ev.clientY - start.y) / z
            if (Math.abs(dx) + Math.abs(dy)) > 2:
                moved = True
            if resize:
                el.style.width = (Math.max(180, start.w + dx) * z) + "px"
                el.style.height = (Math.max(140, start.h + dy) * z) + "px"
            else:
                el.style.left = (Math.max(0, start.cx + dx) * z) + "px"
                el.style.top = (Math.max(0, start.cy + dy) * z) + "px"
        move = _cbds1m_44
        @arrow
        def _cbds1m_45(ev):
            document.removeEventListener("mousemove", move)
            el.classList.remove("resizing", "dragging")
            if not moved:
                return
            dx = (ev.clientX - start.x) / z
            dy = (ev.clientY - start.y) / z
            @arrow
            def _cbds1m_46():
                if resize:
                    ch.w = Math.round(Math.max(180, start.w + dx))
                    ch.h = Math.round(Math.max(140, start.h + dy))
                else:
                    ch.x = Math.round(Math.max(0, start.cx + dx))
                    ch.y = Math.round(Math.max(0, start.cy + dy))
            change(_cbds1m_46, {"animate": False})
        up = _cbds1m_45
        document.addEventListener("mousemove", move)
        document.addEventListener("mouseup", up, {"once": True})
    layer.addEventListener("mousedown", _cbds1m_41)
    @arrow
    def _cbds1m_47(e):
        el = e.target.closest(".chart-obj")
        if (not el) or (not e.target.closest(".chart-head")):
            return
        ch = sh().charts.find(lambda c: c.id == el.dataset.id)
        if ch:
            editChartTitle(ch)
    layer.addEventListener("dblclick", _cbds1m_47)
    @arrow
    def _cbds1m_48(e):
        el = e.target.closest(".chart-obj")
        if not el:
            return
        e.preventDefault()
        ch = sh().charts.find(lambda c: c.id == el.dataset.id)
        if not ch:
            return
        selectChart(ch)
        @arrow
        def _cbds1m_54():
            @arrow
            def _cbds1m_57(t):
                @arrow
                def _cbds1m_58():
                    @arrow
                    def _cbds1m_59():
                        ch.type = t[0]
                    change(_cbds1m_59)
                    animateChartIds.add(ch.id)
                    renderCharts()
                return {"label": t[2], "icon": t[1], "checked": ch.type == t[0], "run": _cbds1m_58}
            return CHART_TYPES.map(_cbds1m_57)
        @arrow
        def _cbds1m_61():
            @arrow
            def _cbds1m_62():
                ch.stats = not ch.stats
            return change(_cbds1m_62)
        @arrow
        def _cbds1m_63():
            animateChartIds.add(ch.id)
            renderCharts()
        openMenu(None, [{"label": "Change Chart Type", "icon": "chartColumn", "sub": _cbds1m_54}, {"label": "Edit Title", "icon": "pencil", "run": lambda: editChartTitle(ch)}, {"label": "Select Source Data", "icon": "table", "run": lambda: selectRange(ch.src, {"shine": True})}, {"label": "Show Statistics", "icon": "calc", "checked": not (not ch.stats), "title": "Median, standard deviation and trend of the first series!", "run": _cbds1m_61}, {"label": "Replay Animation", "icon": "sparkle", "run": _cbds1m_63}, {"sep": True}, {"label": "Delete Chart", "icon": "trash", "run": lambda: deleteChart(ch)}], {"point": {"x": e.clientX, "y": e.clientY}})
    layer.addEventListener("contextmenu", _cbds1m_48)
    @arrow
    def _cbds1m_64(e):
        if (selectedChart and (not e.target.closest(".chart-obj"))) and (not e.target.closest(".menu")):
            selectChart(None)
    document.addEventListener("mousedown", _cbds1m_64)
# Median, stdev and trend of the first series!
def renderChartStats(ch, el):
    if (typeof(RadiiStats)) == "undefined":
        el.hidden = True
        return
    data = chartData(ch)
    nums = (data.series[0].vals if data.series[0] else []).filter(lambda v: v is not null)
    sig = nums.join(",")
    if el._sig == sig:
        return
    el._sig = sig
    fmt = lambda v: "n/a" if ((v is null) or (v == undefined)) else shortNum(Math.round(v * 10000) / 10000)
    r = RadiiStats.summary(nums)
    el.textContent = f"median {fmt(r.median)} · stdev {fmt(r.stdev)} · trend {fmt(r.slope)}/pt + {fmt(r.intercept)}"
async def editChartTitle(ch):
    v = await promptDialog("Chart Title", "Title", ch.title)
    if v is null:
        return
    @arrow
    def _cbds1m_65():
        ch.title = v
    change(_cbds1m_65)
# ==========================================
# SPARKLINES (tiny charts inside cells)
# ==========================================
def sparkValues(spec):
    refs = FormulaEngine.refsIn("=" + spec.src)
    if not refs.length:
        return []
    x = refs[0].ref
    s = sh()
    out = []
    cfor let r = x.r0; r <= Math.min(x.r1, s.rows); r += 1:
        cfor let c = x.c0; c <= Math.min(x.c1, s.cols - 1); c += 1:
            const v = valueAt(r, c)
            out.push(v if ((typeof(v)) == "number") else None)
    return out
def sparkSvg(spec, r, c):
    vals = sparkValues(spec)
    nums = vals.filter(lambda v: v is not null)
    w = Math.max(10, Math.round(colWidth(c) * zf()) - 8)
    h = Math.max(8, Math.round(rowHeight(r) * zf()) - 7)
    if not nums.length:
        return ""
    lo = Math.min(*nums)
    hi = Math.max(*nums)
    color = spec.color or "#2f6fcf"
    body = ""
    if spec.type == "line":
        const n = vals.length
        const y = lambda v: (h / 2) if (hi == lo) else (2 + ((h - 4) * (1 - ((v - lo) / (hi - lo)))))
        const x = lambda i: (2 + (((w - 4) * i) / (n - 1))) if (n > 1) else (w / 2)
        const pts = vals.map(lambda v, i: None if (v is null) else [x(i), y(v)]).filter(Boolean)
        body = ("<polyline class=\"spk-ln\" pathLength=\"1\" points=\"" + String(pts.map(lambda p: (p[0].toFixed(1) + ",") + p[1].toFixed(1)).join(" ")) + "\" fill=\"none\" stroke=\"" + String(color) + "\" stroke-width=\"1.6\" stroke-linejoin=\"round\"/>")
        const last = pts[pts.length - 1]
        if last:
            body += f"<circle cx=\"{last[0].toFixed(1)}\" cy=\"{last[1].toFixed(1)}\" r=\"2.2\" fill=\"#d13438\"/>"
    else:
        const n = vals.length
        const bw = (w - 2) / n
        const base = (h / 2) if (spec.type == "winloss") else (((h * hi) / (hi - lo)) if (lo < 0) else h)
        @arrow
        def _cbds1m_66(v, i):
            if v is null:
                return
            let y
            let hh
            if spec.type == "winloss":
                hh = (h / 2) - 1
                y = 1 if (v >= 0) else (h / 2)
                if v == 0:
                    return
            else:
                const span = (Math.max(hi, 0) - Math.min(lo, 0)) or 1
                hh = Math.max(1, (Math.abs(v) / span) * (h - 1))
                y = (base - hh) if (v >= 0) else base
            body += ("<rect x=\"" + String(((1 + (i * bw)) + (bw * 0.12)).toFixed(1)) + "\" y=\"" + String(y.toFixed(1)) + "\" width=\"" + String((bw * 0.76).toFixed(1)) + "\" height=\"" + String(hh.toFixed(1)) + "\" fill=\"" + String("#d13438" if (v < 0) else color) + "\"/>")
        vals.forEach(_cbds1m_66)
    return f"<svg class=\"spark\" width=\"{w}\" height=\"{h}\" viewBox=\"0 0 {w} {h}\">{body}</svg>"
async def insertSparkline(type):
    R = rng()
    multi = rangeSize(R) > 1
    dataDef = rangeText(R) if multi else ""
    s = sh()
    locDef = (idOf(R.r0, Math.min(s.cols - 1, R.c1 + 1)) if (R.r0 == R.r1) else rangeText({"r0": R.r0, "r1": R.r1, "c0": Math.min(s.cols - 1, R.c1 + 1), "c1": Math.min(s.cols - 1, R.c1 + 1)})) if multi else idOf(R.r0, R.c0)
    r = await openDialog({"title": "Create Sparklines", "width": 400, "body": f"<label class=\"dlg-field\"><span>Data Range</span><input class=\"dlg-input\" id=\"sp-data\" value=\"{dataDef}\" placeholder=\"like B2:G2\"></label>\n            <label class=\"dlg-field\"><span>Location Range</span><input class=\"dlg-input\" id=\"sp-loc\" value=\"{locDef}\"></label>\n            <p class=\"dlg-hint\">Several rows of data with a matching column of locations makes one sparkline per row!</p>"})
    if r.value != "ok":
        return
    dataTxt = r.el.querySelector("#sp-data").value.trim().toUpperCase()
    locTxt = r.el.querySelector("#sp-loc").value.trim().toUpperCase()
    D = FormulaEngine.refsIn("=" + dataTxt)[0]
    Lc = FormulaEngine.refsIn("=" + locTxt)[0]
    if (not D) or (not Lc):
        toast("Those ranges don't look right!")
        return
    d = D.ref
    l = Lc.ref
    locCells = []
    cfor let rr = l.r0; rr <= l.r1; rr += 1:
        cfor let cc = l.c0; cc <= l.c1; cc += 1:
            locCells.push({"r": rr, "c": cc})
    rowsData = (d.r1 - d.r0) + 1
    @arrow
    def _cbds1m_67():
        if (locCells.length > 1) and (locCells.length == rowsData):
            @arrow
            def _cbds1m_68(p, i):
                s.sparks[idOf(p.r, p.c)] = {"type": type, "src": rangeText({"r0": d.r0 + i, "r1": d.r0 + i, "c0": d.c0, "c1": d.c1})}
            locCells.forEach(_cbds1m_68)
        else:
            s.sparks[idOf(locCells[0].r, locCells[0].c)] = {"type": type, "src": rangeText({"r0": d.r0, "r1": d.r1, "c0": d.c0, "c1": d.c1})}
    change(_cbds1m_67)
    locCells.forEach(lambda p, i: animCell(p.r, p.c, "pop", i * 40))
# ==========================================
# SORT
# ==========================================
def sortTarget():
    R = rng()
    if rangeSize(R) > 1:
        return R
    if not hasData(R.r0, R.c0):
        return None
    return currentRegion(R.r0, R.c0)
def guessHeader(R):
    if R.r1 == R.r0:
        return False
    cfor let c = R.c0; c <= R.c1; c += 1:
        const v = valueAt(R.r0, c)
        if (v is not null) and ((typeof(v)) != "string"):
            return False
    cfor let c = R.c0; c <= R.c1; c += 1:
        const v = valueAt(R.r0 + 1, c)
        if (typeof(v)) == "number":
            return True
    st = sh().styles[idOf(R.r0, R.c0)]
    return not (not (st and (st.b or st.fill)))
def sortCompare(a, b):
    blank = lambda v: ((v is null) or (v == undefined)) or (v == "")
    if blank(a) and blank(b):
        return 0
    if blank(a):
        return 1
    if blank(b):
        return -1
    rank = lambda v: 0 if ((typeof(v)) == "number") else (1 if ((typeof(v)) == "string") else (2 if ((typeof(v)) == "boolean") else 3))
    ra = rank(a)
    rb = rank(b)
    if ra != rb:
        return ra - rb
    if ra == 0:
        return a - b
    if ra == 1:
        return a.localeCompare(b, undefined, {"numeric": True, "sensitivity": "base"})
    if ra == 2:
        return (1 if a else 0) - (1 if b else 0)
    return 0
# Sorts rows of a block; rows fly to their new spots!
def sortRows(R, keys, header):
    s = sh()
    top = R.r0 + (1 if header else 0)
    if top >= (R.r1 + 1):
        return
    rows = []
    cfor let r = top; r <= R.r1; r += 1:
        const cells = []
        cfor let c = R.c0; c <= R.c1; c += 1:
            const id = idOf(r, c)
            cells.push({"raw": s.data[id], "st": s.styles[id], "note": s.notes[id], "spark": s.sparks[id]})
        rows.push({"r": r, "cells": cells, "keys": keys.map(lambda k: valueAt(r, k.c))})
    @arrow
    def _cbds1m_69(a, b):
        cfor let i = 0; i < keys.length; i += 1:
            const bothBlankish = [a.keys[i], b.keys[i]].some(lambda v: (v is null) or (v == ""))
            let d = sortCompare(a.keys[i], b.keys[i])
            if keys[i].desc and (not bothBlankish):
                d = -d
            if d:
                return d
        return a.r - b.r
    sorted = rows.slice().sort(_cbds1m_69)
    moves = sorted.map(lambda row, i: {"from": row.r, "to": top + i}).filter(lambda m: m.from != m.to)
    if not moves.length:
        toast("Already sorted!")
        return
    ghosts = captureRows(R, moves) if prefs.anim else None
    @arrow
    def _cbds1m_70():
        @arrow
        def _cbds1m_71(row, i):
            const r = top + i
            @arrow
            def _cbds1m_72(cell, j):
                const c = R.c0 + j
                const id = idOf(r, c)
                raw = cell.raw
                if (raw and (raw[0] == "=")) and (row.r != r):
                    raw = FormulaEngine.shiftFormula(raw, r - row.r, 0)
                setRaw(s, r, c, raw)
                if cell.st:
                    s.styles[id] = cell.st
                else:
                    del s.styles[id]
                if cell.note:
                    s.notes[id] = cell.note
                else:
                    del s.notes[id]
                if cell.spark:
                    s.sparks[id] = cell.spark
                else:
                    del s.sparks[id]
            row.cells.forEach(_cbds1m_72)
        sorted.forEach(_cbds1m_71)
    change(_cbds1m_70)
    if ghosts:
        flyRows(R, ghosts)
    playAeroClickSound(680, 0.08)
def captureRows(R, moves):
    @arrow
    def _cbds1m_73(m):
        html = ""
        cfor let c = R.c0; c <= Math.min(R.c1, R.c0 + 30); c += 1:
            const td = cellEls[m.from][c]
            const left = layout.colX[c] - layout.colX[R.c0]
            html += ("<div class=\"fly-cell\" style=\"left:" + String(left) + "px;top:0;width:" + String(layout.colX[c + 1] - layout.colX[c]) + "px;height:" + String(layout.rowY[m.from + 1] - layout.rowY[m.from]) + "px;" + String(td.style.cssText.replace(regex("position:\\s*sticky;?|top:[^;]+;|left:[^;]+;|z-index:[^;]+;", "g"), "")) + "\">" + String(td.innerHTML) + "</div>")
        return {"from": m.from, "to": m.to, "html": html}
    return moves.slice(0, 160).map(_cbds1m_73)
def flyRows(R, ghosts):
    ov = document.getElementById("ov")
    w = layout.colX[R.c1 + 1] - layout.colX[R.c0]
    @arrow
    def _cbds1m_74(g, i):
        el = document.createElement("div")
        el.className = "fly-block row"
        el.style.left = layout.colX[R.c0] + "px"
        el.style.top = layout.rowY[g.from] + "px"
        el.style.width = w + "px"
        el.style.height = (layout.rowY[g.from + 1] - layout.rowY[g.from]) + "px"
        el.innerHTML = g.html
        ov.appendChild(el)
        cells = cellEls[g.to].slice(R.c0, R.c1 + 1)
        cells.forEach(lambda td: td.classList.add("ghosted"))
        @arrow
        def _cbds1m_75():
            el.style.transitionDelay = Math.min(240, i * 6) + "ms"
            el.style.transform = f"translateY({layout.rowY[g.to] - layout.rowY[g.from]}px)"
            el.classList.add("go")
        requestAnimationFrame(_cbds1m_75)
        @arrow
        def _cbds1m_76():
            el.remove()
            cells.forEach(lambda td: td.classList.remove("ghosted"))
        setTimeout(_cbds1m_76, 560 + Math.min(240, i * 6))
    ghosts.forEach(_cbds1m_74)
def quickSort(desc):
    R = sortTarget()
    if not R:
        toast("Pick a cell inside your data first!")
        return
    header = guessHeader(R)
    c = Math.max(R.c0, Math.min(R.c1, sel.act.c))
    sortRows(R, [{"c": c, "desc": desc}], header)
async def customSortDialog():
    R = sortTarget()
    if not R:
        toast("Pick a cell inside your data first!")
        return
    header = guessHeader(R)
    colOpts = lambda hdr: range(R.c0, R.c1).map(lambda c: ("<option value=\"" + String(c) + "\">" + String(escapeHtml(displayText(R.r0, c) if (hdr and displayText(R.r0, c)) else ("Column " + getColumnName(c)))) + "</option>")).join("")
    @arrow
    def _cbds1m_77(d):
        d.querySelector("#cs-c1").value = Math.max(R.c0, Math.min(R.c1, sel.act.c))
        @arrow
        def _cbds1m_78(e):
            v1 = d.querySelector("#cs-c1").value
            v2 = d.querySelector("#cs-c2").value
            d.querySelector("#cs-c1").innerHTML = colOpts(e.target.checked)
            d.querySelector("#cs-c2").innerHTML = "<option value=\"-1\">(none)</option>" + colOpts(e.target.checked)
            d.querySelector("#cs-c1").value = v1
            d.querySelector("#cs-c2").value = v2
        d.querySelector("#cs-head").addEventListener("change", _cbds1m_78)
    r = await openDialog({"title": "Sort", "width": 440, "body": ("<label class=\"dlg-check\"><input type=\"checkbox\" id=\"cs-head\"" + String(" checked" if header else "") + "> My data has headers</label>\n            <div class=\"sort-row\"><span>Sort by</span><select id=\"cs-c1\">" + String(colOpts(header)) + "</select><select id=\"cs-o1\"><option value=\"0\">A → Z (smallest first)</option><option value=\"1\">Z → A (largest first)</option></select></div>\n            <div class=\"sort-row\"><span>Then by</span><select id=\"cs-c2\"><option value=\"-1\">(none)</option>" + String(colOpts(header)) + "</select><select id=\"cs-o2\"><option value=\"0\">A → Z</option><option value=\"1\">Z → A</option></select></div>\n            <p class=\"dlg-hint\">Sorting " + String(rangeText(R)) + "!</p>"), "onOpen": _cbds1m_77})
    if r.value != "ok":
        return
    d = r.el
    keys = [{"c": +d.querySelector("#cs-c1").value, "desc": d.querySelector("#cs-o1").value == "1"}]
    c2 = +d.querySelector("#cs-c2").value
    if c2 >= 0:
        keys.push({"c": c2, "desc": d.querySelector("#cs-o2").value == "1"})
    sortRows(R, keys, d.querySelector("#cs-head").checked)
# ==========================================
# FILTER
# ==========================================
def computeFilterHidden():
    global filterHidden
    filterHidden = {}
    f = sh().filter
    if (not f) or (not f.cols):
        return
    cols = Object.keys(f.cols).filter(lambda k: f.cols[k] and f.cols[k].length)
    if not cols.length:
        return
    cfor let r = f.r0 + 1; r <= f.r1; r += 1:
        for k in cols:
            if f.cols[k].includes(displayText(r, +k)):
                filterHidden[r] = 1
                break
def toggleFilter():
    s = sh()
    if s.filter:
        @arrow
        def _cbds1m_79():
            s.filter = None
        change(_cbds1m_79, {"rebuild": True})
        toast("Filter removed!")
        return
    R = rng()
    if rangeSize(R) == 1:
        if not hasData(R.r0, R.c0):
            toast("Pick a cell inside your data first!")
            return
        R = currentRegion(R.r0, R.c0)
    if R.r0 == R.r1:
        const u = usedBounds()
        R = Object.assign({}, R, {"r1": Math.max(R.r1, u.r1)})
    @arrow
    def _cbds1m_80():
        s.filter = {"r0": R.r0, "c0": R.c0, "r1": R.r1, "c1": R.c1, "cols": {}}
    change(_cbds1m_80, {"rebuild": True})
    cfor let c = R.c0; c <= R.c1; c += 1:
        animCell(R.r0, c, "pop", (c - R.c0) * 40)
    toast("Filter on! Use the arrows in the header row!")
def applyFilterCol(c, excluded):
    s = sh()
    before = Object.assign({}, filterHidden)
    @arrow
    def _cbds1m_81():
        if not s.filter.cols:
            s.filter.cols = {}
        if excluded and excluded.length:
            s.filter.cols[c] = excluded
        else:
            del s.filter.cols[c]
    change(_cbds1m_81, {"rebuild": True})
    # Rows coming back slide in!
    n = 0
    for k in Object.keys(before):
        if (not filterHidden[k]) and (n < 60):
            const r = +k
            cfor let cc = s.filter.c0; cc <= s.filter.c1; cc += 1:
                animCell(r, cc, "in", n * 20)
            n += 1
def openFilterMenu(c, btn):
    s = sh()
    f = s.filter
    if not f:
        return
    if isEditing():
        commitEdit(0, 0)
    # Values visible under the other columns' filters!
    others = Object.keys(f.cols or {}).filter(lambda k: (((+k) != c) and f.cols[k]) and f.cols[k].length)
    counts = new Map()
    cfor let r = f.r0 + 1; r <= f.r1; r += 1:
        if others.some(lambda k: f.cols[k].includes(displayText(r, +k))):
            continue
        const t = displayText(r, c)
        counts.set(t, (counts.get(t) or 0) + 1)
    vals = [*counts.keys()].sort(lambda a, b: 1 if (a == "") else ((-1) if (b == "") else a.localeCompare(b, undefined, {"numeric": True})))
    excluded = new Set((f.cols and f.cols[c]) or [])
    head = displayText(f.r0, c) or ("Column " + getColumnName(c))
    node = document.createElement("div")
    node.className = "flt-menu"
    node.innerHTML = ("<button class=\"m-item\" data-fs=\"asc\"><span class=\"m-ico\">" + String(ico("sortAsc")) + "</span><span class=\"m-label\">Sort A to Z</span></button>\n        <button class=\"m-item\" data-fs=\"desc\"><span class=\"m-ico\">" + String(ico("sortDesc")) + "</span><span class=\"m-label\">Sort Z to A</span></button>\n        <div class=\"m-sep\"></div>\n        <button class=\"m-item\" data-fs=\"clear\"" + String("" if excluded.size else " disabled") + "><span class=\"m-ico\">" + String(ico("funnelX")) + "</span><span class=\"m-label\">Clear Filter From \"" + String(escapeHtml(head.slice(0, 24))) + "\"</span></button>\n        <div class=\"m-sep\"></div>\n        <input class=\"flt-search\" placeholder=\"Search\" spellcheck=\"false\">\n        <div class=\"flt-list\"><label class=\"flt-all\"><input type=\"checkbox\" data-all=\"1\"> <b>(Select All)</b></label>" + String(vals.map(lambda v, i: ("<label><input type=\"checkbox\" data-v=\"" + String(i) + "\"" + String("" if excluded.has(v) else " checked") + "> " + String("<em>(Blanks)</em>" if (v == "") else escapeHtml(v)) + " <small>" + String(counts.get(v)) + "</small></label>")).join("")) + "</div>\n        <div class=\"flt-foot\"><button class=\"dlg-btn primary\" data-fs=\"ok\">OK</button><button class=\"dlg-btn\" data-fs=\"cancel\">Cancel</button></div>")
    @arrow
    def _cbds1m_82():
        boxes = [*node.querySelectorAll("[data-v]")].filter(lambda b: b.closest("label").style.display != "none")
        all = node.querySelector("[data-all]")
        all.checked = boxes.every(lambda b: b.checked)
        all.indeterminate = (not all.checked) and boxes.some(lambda b: b.checked)
    syncAll = _cbds1m_82
    @arrow
    def _cbds1m_83(e):
        if not e.target.closest("input"):
            e.preventDefault()
    node.addEventListener("mousedown", _cbds1m_83)
    @arrow
    def _cbds1m_84(e):
        if e.target.dataset.all:
            @arrow
            def _cbds1m_85(b):
                if b.closest("label").style.display != "none":
                    b.checked = e.target.checked
            node.querySelectorAll("[data-v]").forEach(_cbds1m_85)
        syncAll()
    node.addEventListener("change", _cbds1m_84)
    @arrow
    def _cbds1m_86(e):
        q = e.target.value.toLowerCase()
        @arrow
        def _cbds1m_87(b):
            v = vals[+b.dataset.v]
            b.closest("label").style.display = "" if ((not q) or v.toLowerCase().includes(q)) else "none"
        node.querySelectorAll("[data-v]").forEach(_cbds1m_87)
        syncAll()
    node.querySelector(".flt-search").addEventListener("input", _cbds1m_86)
    @arrow
    def _cbds1m_88(e):
        b = e.target.closest("[data-fs]")
        if not b:
            return
        act = b.dataset.fs
        closeMenus(0)
        if (act == "asc") or (act == "desc"):
            sortRows({"r0": f.r0, "r1": f.r1, "c0": f.c0, "c1": f.c1}, [{"c": c, "desc": act == "desc"}], True)
        if act == "clear":
            applyFilterCol(c, None)
        if act == "ok":
            const q = node.querySelector(".flt-search").value
            const ex = []
            @arrow
            def _cbds1m_89(cb):
                hiddenBySearch = q and (cb.closest("label").style.display == "none")
                if (not cb.checked) or hiddenBySearch:
                    ex.push(vals[+cb.dataset.v])
            node.querySelectorAll("[data-v]").forEach(_cbds1m_89)
            if ex.length == vals.length:
                toast("Keep at least one value!")
                return
            applyFilterCol(c, ex)
        focusGrid()
    node.addEventListener("click", _cbds1m_88)
    syncAll()
    openMenu(btn, [{"node": node}], {"cls": "flt-pop"})
    setTimeout(lambda: node.querySelector(".flt-search").focus(), 30)
def filterByValue():
    s = sh()
    js(r"""const { r, c } = sel.act;""")
    declare r, c
    if not s.filter:
        if not hasData(r, c):
            toast("Pick a cell with a value first!")
            return
        const R = currentRegion(r, c)
        if R.r0 == r:
            toast("Pick a value below the header row!")
            return
        s.filter = {"r0": R.r0, "c0": R.c0, "r1": R.r1, "c1": R.c1, "cols": {}}
    f = s.filter
    if (((c < f.c0) or (c > f.c1)) or (r <= f.r0)) or (r > f.r1):
        toast("That cell is outside the filtered data!")
        return
    keep = displayText(r, c)
    ex = new Set()
    cfor let rr = f.r0 + 1; rr <= f.r1; rr += 1:
        const t = displayText(rr, c)
        if t != keep:
            ex.add(t)
    applyFilterCol(c, [*ex])
    toast(((("Showing rows where " + (displayText(f.r0, c) or getColumnName(c))) + " is \"") + keep) + "\"!")
# ==========================================
# NOTES
# ==========================================
noteEdit = None
def notePop():
    return document.getElementById("note-pop")
def placeNote(r, c):
    pop = notePop()
    td = cellEls[r] and cellEls[r][c]
    if not td:
        return
    rect = td.getBoundingClientRect()
    x = rect.right + 14
    y = rect.top - 4
    if (x + 230) > window.innerWidth:
        x = rect.left - 244
    pop.style.left = Math.max(6, x) + "px"
    pop.style.top = Math.max(6, Math.min(window.innerHeight - 150, y)) + "px"
def editNote(r, c):
    if isEditing():
        commitEdit(0, 0)
    selectCell(r, c, {"scroll": True})
    pop = notePop()
    ta = document.getElementById("note-text")
    noteEdit = {"r": r, "c": c, "sheet": sh().id}
    ta.value = sh().notes[idOf(r, c)] or ""
    ta.readOnly = False
    pop.hidden = False
    pop.classList.add("editing")
    placeNote(r, c)
    restartAnim(pop, "pop")
    setTimeout(lambda: ta.focus(), 20)
def closeNoteEdit():
    if not noteEdit:
        return
    pop = notePop()
    js(r"""const { r, c, sheet } = noteEdit;""")
    declare r, c, sheet
    noteEdit = None
    pop.hidden = True
    pop.classList.remove("editing")
    s = book.sheets.find(lambda x: x.id == sheet)
    if not s:
        return
    id = idOf(r, c)
    text = document.getElementById("note-text").value.trim()
    if (s.notes[id] or "") == text:
        focusGrid()
        return
    @arrow
    def _cbds1m_90():
        if text:
            s.notes[id] = text
        else:
            del s.notes[id]
    change(_cbds1m_90)
    focusGrid()
def wireNotes():
    ta = document.getElementById("note-text")
    ta.addEventListener("blur", lambda: setTimeout(closeNoteEdit, 0))
    @arrow
    def _cbds1m_91(e):
        e.stopPropagation()
        if e.key == "Escape":
            e.preventDefault()
            ta.blur()
    ta.addEventListener("keydown", _cbds1m_91)
    hoverT = None
    hoverCell = None
    inner = document.getElementById("grid-inner")
    @arrow
    def _cbds1m_92(e):
        if noteEdit or drag:
            return
        td = e.target.closest("td.has-note")
        key = ((td.dataset.r + ":") + td.dataset.c) if td else None
        if key == hoverCell:
            return
        hoverCell = key
        clearTimeout(hoverT)
        pop = notePop()
        if not td:
            pop.hidden = True
            return
        @arrow
        def _cbds1m_93():
            r = +td.dataset.r
            c = +td.dataset.c
            ta.value = sh().notes[idOf(r, c)] or ""
            ta.readOnly = True
            pop.hidden = False
            placeNote(r, c)
            restartAnim(pop, "pop")
        hoverT = setTimeout(_cbds1m_93, 280)
    inner.addEventListener("mousemove", _cbds1m_92)
    @arrow
    def _cbds1m_94():
        clearTimeout(hoverT)
        hoverCell = None
        if not noteEdit:
            notePop().hidden = True
    inner.addEventListener("mouseleave", _cbds1m_94)
# ==========================================
# FREEZE PANES
# ==========================================
def setFreeze(r, c, table):
    @arrow
    def _cbds1m_95():
        sh().freeze = {"r": r, "c": c, "table": True} if table else {"r": r, "c": c}
    change(_cbds1m_95, {"rebuild": True})
    toast("Panes frozen! Scroll to see them stay put!" if (r or c) else "Panes unfrozen!")
# ==========================================
# DATA TOOLS
# ==========================================
async def textToColumns():
    R = rng()
    if R.c0 != R.c1:
        toast("Select cells in just one column!")
        return
    r = await openDialog({"title": "Text to Columns", "width": 380, "body": f"<p class=\"dlg-text\">Split each cell of {rangeText(R)} at:</p>\n            <div class=\"radio-col\">\n                <label><input type=\"radio\" name=\"ttc\" value=\",\" checked> Comma</label>\n                <label><input type=\"radio\" name=\"ttc\" value=\"&#9;\"> Tab</label>\n                <label><input type=\"radio\" name=\"ttc\" value=\";\"> Semicolon</label>\n                <label><input type=\"radio\" name=\"ttc\" value=\" \"> Space</label>\n                <label><input type=\"radio\" name=\"ttc\" value=\"other\"> Other: <input class=\"dlg-input tiny\" id=\"ttc-other\" maxlength=\"3\"></label>\n            </div>"})
    if r.value != "ok":
        return
    d = r.el.querySelector("input[name=ttc]:checked").value
    if d == "other":
        d = r.el.querySelector("#ttc-other").value or ","
    s = sh()
    maxParts = 1
    splits = []
    cfor let rr = R.r0; rr <= R.r1; rr += 1:
        const raw = s.data[idOf(rr, R.c0)]
        const parts = None if ((raw == undefined) or (raw[0] == "=")) else (raw.trim().split(regex("\\s+", "")) if (d == " ") else raw.split(d)).map(lambda x: x.trim())
        splits.push(parts)
        if parts:
            maxParts = Math.max(maxParts, parts.length)
    if maxParts < 2:
        toast("Nothing to split with that separator!")
        return
    covers = False
    cfor let rr = R.r0; rr <= R.r1; rr += 1:
        cfor let cc = R.c0 + 1; cc < (R.c0 + maxParts); cc += 1:
            if hasData(rr, cc):
                covers = True
    if covers and (not (await confirmDialog("Replace Data?", "There is already data in the columns to the right! Replace it?", "Replace"))):
        return
    grew = False
    @arrow
    def _cbds1m_96():
        grew = ensureSize(s, R.r1, R.c0 + maxParts)
        @arrow
        def _cbds1m_97(parts, i):
            if parts:
                @arrow
                def _cbds1m_98(p, j):
                    setRaw(s, R.r0 + i, R.c0 + j, p)
                    autoFormat(s, R.r0 + i, R.c0 + j, p)
                parts.forEach(_cbds1m_98)
        splits.forEach(_cbds1m_97)
    change(_cbds1m_96, {"rebuild": grew})
    cascadeIn({"r0": R.r0, "r1": R.r1, "c0": R.c0, "c1": (R.c0 + maxParts) - 1})
async def removeDuplicates():
    R = sortTarget()
    if not R:
        toast("Pick a cell inside your data first!")
        return
    header = guessHeader(R)
    r = await openDialog({"title": "Remove Duplicates", "width": 380, "body": ("<label class=\"dlg-check\"><input type=\"checkbox\" id=\"rd-head\"" + String(" checked" if header else "") + "> My data has headers</label><p class=\"dlg-text\">Columns to compare:</p>\n            <div class=\"radio-col\">" + String(range(R.c0, R.c1).map(lambda c: ("<label><input type=\"checkbox\" data-rc=\"" + String(c) + "\" checked> " + String(escapeHtml((header and displayText(R.r0, c)) or ("Column " + getColumnName(c)))) + "</label>")).join("")) + "</div>")})
    if r.value != "ok":
        return
    cols = [*r.el.querySelectorAll("[data-rc]:checked")].map(lambda b: +b.dataset.rc)
    if not cols.length:
        return
    hasHead = r.el.querySelector("#rd-head").checked
    s = sh()
    top = R.r0 + (1 if hasHead else 0)
    seen = new Set()
    keepRows = []
    cfor let rr = top; rr <= R.r1; rr += 1:
        const key = cols.map(lambda c: displayText(rr, c).toLowerCase()).join("\u0001")
        if seen.has(key):
            continue
        seen.add(key)
        keepRows.push(rr)
    removed = ((R.r1 - top) + 1) - keepRows.length
    if not removed:
        toast("No duplicates found!")
        return
    @arrow
    def _cbds1m_99():
        rows = keepRows.map(lambda rr: range(R.c0, R.c1).map(lambda c: {"raw": s.data[idOf(rr, c)], "st": s.styles[idOf(rr, c)], "from": rr}))
        cfor let rr = top; rr <= R.r1; rr += 1:
            cfor let c = R.c0; c <= R.c1; c += 1:
                del s.data[idOf(rr, c)]
                del s.styles[idOf(rr, c)]
        @arrow
        def _cbds1m_101(row, i):
            @arrow
            def _cbds1m_102(cell, j):
                raw = FormulaEngine.shiftFormula(cell.raw, (top + i) - cell.from, 0) if (cell.raw and (cell.raw[0] == "=")) else cell.raw
                setRaw(s, top + i, R.c0 + j, raw)
                if cell.st:
                    s.styles[idOf(top + i, R.c0 + j)] = cell.st
            return row.forEach(_cbds1m_102)
        rows.forEach(_cbds1m_101)
    change(_cbds1m_99)
    poof({"r0": top + keepRows.length, "r1": R.r1, "c0": R.c0, "c1": R.c1})
    toast(("Removed " + String(removed) + " duplicate row" + String("" if (removed == 1) else "s") + "! " + String(keepRows.length) + " unique row" + String("" if (keepRows.length == 1) else "s") + " left!"))
def trimSpaces():
    s = sh()
    n = 0
    @arrow
    def _cbds1m_103():
        @arrow
        def _cbds1m_104(r, c):
            id = idOf(r, c)
            v = s.data[id]
            if (not v) or (v[0] == "="):
                return
            t = v.replace(regex("\\s+", "g"), " ").trim()
            if t != v:
                setRaw(s, r, c, t)
                n += 1
        forEachSelected(_cbds1m_104)
    change(_cbds1m_103)
    toast(("Trimmed " + String(n) + " cell" + String("" if (n == 1) else "s") + "!") if n else "Nothing needed trimming!")
async def fillSeriesDialog():
    R = rng()
    startV = valueAt(sel.act.r, sel.act.c)
    r = await openDialog({"title": "Series", "width": 360, "body": ("<div class=\"radio-row\"><label><input type=\"radio\" name=\"sd\" value=\"col\"" + String(" checked" if ((R.r1 > R.r0) or (R.c0 == R.c1)) else "") + "> Columns (down)</label><label><input type=\"radio\" name=\"sd\" value=\"row\"" + String(" checked" if ((R.r1 == R.r0) and (R.c1 > R.c0)) else "") + "> Rows (across)</label></div>\n            <div class=\"radio-row\"><label><input type=\"radio\" name=\"st\" value=\"lin\" checked> Linear</label><label><input type=\"radio\" name=\"st\" value=\"grow\"> Growth</label></div>\n            <label class=\"dlg-field inline\"><span>Start value</span><input class=\"dlg-input\" id=\"sr-start\" value=\"" + String(startV if ((typeof(startV)) == "number") else 1) + "\"></label>\n            <label class=\"dlg-field inline\"><span>Step value</span><input class=\"dlg-input\" id=\"sr-step\" value=\"1\"></label>\n            <label class=\"dlg-field inline\"><span>Stop value</span><input class=\"dlg-input\" id=\"sr-stop\" placeholder=\"(fill the selection)\"></label>")})
    if r.value != "ok":
        return
    d = r.el
    down = d.querySelector("input[name=sd]:checked").value == "col"
    growth = d.querySelector("input[name=st]:checked").value == "grow"
    start = parseFloat(d.querySelector("#sr-start").value) or 0
    step = parseFloat(d.querySelector("#sr-step").value) or 1
    stopTxt = d.querySelector("#sr-stop").value.trim()
    stop = None if (stopTxt == "") else parseFloat(stopTxt)
    s = sh()
    cells = []
    if stop is not null:
        let v = start
        let i = 0
        while ((v <= stop) if ((step > 0) or growth) else (v >= stop)) and (i < 5000):
            cells.push({"r": R.r0 + i, "c": R.c0} if down else {"r": R.r0, "c": R.c0 + i})
            i += 1
            v = (v * step) if growth else (v + step)
            if growth and ((step <= 1) and (step >= (-1))):
                break
    else:
        const n = ((R.r1 - R.r0) + 1) if down else ((R.c1 - R.c0) + 1)
        cfor let i = 0; i < Math.max(n, 2); i += 1:
            cells.push({"r": R.r0 + i, "c": R.c0} if down else {"r": R.r0, "c": R.c0 + i})
    grew = False
    @arrow
    def _cbds1m_105():
        last = cells[cells.length - 1]
        grew = ensureSize(s, last.r, last.c + 1)
        let v = start
        @arrow
        def _cbds1m_106(p):
            setRaw(s, p.r, p.c, String(parseFloat(v.toPrecision(12))))
            v = (v * step) if growth else (v + step)
        cells.forEach(_cbds1m_106)
    change(_cbds1m_105, {"rebuild": grew})
    cells.slice(0, 300).forEach(lambda p, i: animCell(p.r, p.c, "in", i * 18))
async def randomFill():
    r = await openDialog({"title": "Random Numbers", "width": 340, "body": "<label class=\"dlg-field inline\"><span>Smallest</span><input class=\"dlg-input\" id=\"rn-lo\" value=\"1\"></label>\n            <label class=\"dlg-field inline\"><span>Largest</span><input class=\"dlg-input\" id=\"rn-hi\" value=\"100\"></label>\n            <label class=\"dlg-check\"><input type=\"checkbox\" id=\"rn-int\" checked> Whole numbers only</label>\n            <p class=\"dlg-hint\">Fills every selected cell with a fixed random value!</p>"})
    if r.value != "ok":
        return
    lo = parseFloat(r.el.querySelector("#rn-lo").value) or 0
    hi = parseFloat(r.el.querySelector("#rn-hi").value) or 0
    ints = r.el.querySelector("#rn-int").checked
    s = sh()
    @arrow
    def _cbds1m_108():
        @arrow
        def _cbds1m_109(rr, c):
            v = Math.floor(Math.min(lo, hi) + (Math.random() * (Math.abs(hi - lo) + 1))) if ints else (Math.min(lo, hi) + (Math.random() * Math.abs(hi - lo)))
            setRaw(s, rr, c, String(v if ints else (Math.round(v * 100) / 100)))
        return forEachSelected(_cbds1m_109)
    change(_cbds1m_108)
    forEachSelected(lambda rr, c: animCell(rr, c, "in", Math.random() * 300))
# ==========================================
# TEMPLATES
# ==========================================
def put(s, ref, val, st):
    if ((val is not null) and (val != undefined)) and (val != ""):
        s.data[ref] = String(val)
    if st:
        s.styles[ref] = Object.assign({}, s.styles[ref] or {}, st)
def putRow(s, ref, vals, st):
    p = rcOf(ref)
    vals.forEach(lambda v, i: put(s, idOf(p.r, p.c + i), v, st(i) if ((typeof(st)) == "function") else st))
def styleRange(s, R, st):
    cfor let r = R.r0; r <= R.r1; r += 1:
        cfor let c = R.c0; c <= R.c1; c += 1:
            s.styles[idOf(r, c)] = Object.assign({}, s.styles[idOf(r, c)] or {}, st)
def tableLook(s, R, color):
    band = mixHex(color, "#ffffff", 0.85)
    line = mixHex(color, "#ffffff", 0.5)
    cfor let r = R.r0; r <= R.r1; r += 1:
        cfor let c = R.c0; c <= R.c1; c += 1:
            const id = idOf(r, c)
            const st = Object.assign({}, s.styles[id] or {})
            if r == R.r0:
                Object.assign(st, {"fill": color, "color": "#ffffff", "b": True})
            else:
                if ((r - R.r0) % 2) == 0:
                    st.fill = band
                st.bb = "thin " + line
            s.styles[id] = st
TITLE = {"size": 20, "b": True, "color": "#1e5631"}
def tplBudget():
    s = newSheet("Budget", 60, 14)
    put(s, "A1", "Monthly Budget", TITLE)
    put(s, "A2", "Change the blue numbers and everything else updates!", {"color": "#7f7f7f", "i": True})
    putRow(s, "A4", ["Income", "Amount"])
    [["Salary", 4200], ["Side gig", 650], ["Other", 120]].forEach(lambda x, i: putRow(s, idOf(5 + i, 0), x))
    putRow(s, "A8", ["Total Income", "=SUM(B5:B7)"], {"b": True})
    tableLook(s, {"r0": 4, "r1": 7, "c0": 0, "c1": 1}, "#548235")
    styleRange(s, {"r0": 8, "r1": 8, "c0": 0, "c1": 1}, {"bt": "thin #548235", "bb": "double #548235"})
    putRow(s, "D4", ["Category", "Budget", "Actual", "Difference", "% of Income"])
    rows = [["Rent", 1400, 1400], ["Groceries", 450, 512], ["Utilities", 180, 164], ["Transport", 220, 198], ["Fun", 250, 310], ["Savings", 800, 800], ["Health", 120, 95], ["Subscriptions", 60, 72]]
    @arrow
    def _cbds1m_110(x, i):
        r = 5 + i
        putRow(s, idOf(r, 3), [x[0], x[1], x[2], f"=E{r}-F{r}", f"=F{r}/$B$8"])
    rows.forEach(_cbds1m_110)
    putRow(s, "D13", ["Total", "=SUM(E5:E12)", "=SUM(F5:F12)", "=SUM(G5:G12)", "=SUM(H5:H12)"], {"b": True})
    tableLook(s, {"r0": 4, "r1": 12, "c0": 3, "c1": 7}, "#2e75b6")
    styleRange(s, {"r0": 13, "r1": 13, "c0": 3, "c1": 7}, {"bt": "thin #2e75b6", "bb": "double #2e75b6"})
    styleRange(s, {"r0": 5, "r1": 7, "c0": 1, "c1": 1}, {"color": "#1f4e9a"})
    styleRange(s, {"r0": 5, "r1": 12, "c0": 4, "c1": 5}, {"color": "#1f4e9a"})
    styleRange(s, {"r0": 5, "r1": 8, "c0": 1, "c1": 1}, {"fmt": "currency", "dec": 0})
    styleRange(s, {"r0": 5, "r1": 13, "c0": 4, "c1": 6}, {"fmt": "currency", "dec": 0})
    styleRange(s, {"r0": 5, "r1": 13, "c0": 7, "c1": 7}, {"fmt": "percent", "dec": 1})
    put(s, "A10", "Left Over", {"b": True, "size": 14})
    put(s, "B10", "=B8-F13", {"b": True, "size": 14, "fmt": "currency", "dec": 0, "fill": GEL_COLORS[0]})
    put(s, "A11", "=IF(B10>=0,\"=G=On track!=G=\",\"=R=Over budget!=R=\")")
    s.colW = {0: 120, 1: 96, 2: 24, 3: 120, 4: 90, 5: 90, 6: 96, 7: 96}
    s.rowH = {1: 34, 10: 28}
    s.cf.push({"id": uid(), "r0": 5, "r1": 12, "c0": 5, "c1": 5, "type": "bar", "color": CF_BARS.Blue})
    s.cf.push({"id": uid(), "r0": 5, "r1": 12, "c0": 6, "c1": 6, "type": "cell", "op": "lt", "a": "0", "preset": "red"})
    s.cf.push({"id": uid(), "r0": 5, "r1": 12, "c0": 6, "c1": 6, "type": "cell", "op": "gt", "a": "0", "preset": "green"})
    s.charts.push({"id": uid(), "type": "doughnut", "src": {"r0": 4, "r1": 12, "c0": 3, "c1": 5}, "x": 800, "y": 60, "w": 380, "h": 300, "title": "Where the money goes"})
    return s
def tplSales():
    s = newSheet("Sales", 60, 16)
    put(s, "A1", "Sales Tracker", TITLE)
    put(s, "A2", "First half of the year, by region!", {"color": "#7f7f7f", "i": True})
    putRow(s, "A4", ["Region", "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Total", "Trend", "Best Month"])
    data = [["North", 18, 22, 25, 24, 29, 33], ["South", 26, 24, 21, 23, 27, 25], ["East", 12, 15, 19, 22, 21, 28], ["West", 30, 28, 33, 35, 38, 41], ["Central", 9, 14, 13, 17, 16, 20]]
    @arrow
    def _cbds1m_111(x, i):
        r = 5 + i
        putRow(s, idOf(r, 0), x.map(lambda v: (v * 1000) if ((typeof(v)) == "number") else v).concat([f"=SUM(B{r}:G{r})", "", f"=INDEX($B$4:$G$4,MATCH(MAX(B{r}:G{r}),B{r}:G{r},0))"]))
        s.sparks[idOf(r, 8)] = {"type": "line", "src": f"B{r}:G{r}"}
    data.forEach(_cbds1m_111)
    putRow(s, "A10", ["Total", "=SUM(B5:B9)", "=SUM(C5:C9)", "=SUM(D5:D9)", "=SUM(E5:E9)", "=SUM(F5:F9)", "=SUM(G5:G9)", "=SUM(H5:H9)"], {"b": True})
    tableLook(s, {"r0": 4, "r1": 9, "c0": 0, "c1": 9}, "#c55a11")
    styleRange(s, {"r0": 10, "r1": 10, "c0": 0, "c1": 9}, {"bt": "thin #c55a11", "bb": "double #c55a11"})
    styleRange(s, {"r0": 5, "r1": 10, "c0": 1, "c1": 7}, {"fmt": "currency", "dec": 0})
    styleRange(s, {"r0": 4, "r1": 10, "c0": 9, "c1": 9}, {"align": "center"})
    put(s, "A12", "Top region", {"b": True})
    put(s, "B12", "=INDEX(A5:A9,MATCH(MAX(H5:H9),H5:H9,0))", {"b": True, "color": "#c55a11"})
    put(s, "A13", "Growth Jan→Jun", {"b": True})
    put(s, "B13", "=G10/B10-1", {"fmt": "percent", "dec": 1, "b": True})
    s.colW = {0: 110, 8: 110, 9: 96}
    s.rowH = {1: 34}
    s.cf.push({"id": uid(), "r0": 5, "r1": 9, "c0": 1, "c1": 6, "type": "scale", "colors": CF_SCALES["Red - Yellow - Green"]})
    s.cf.push({"id": uid(), "r0": 5, "r1": 9, "c0": 7, "c1": 7, "type": "icons", "set": "Arrows"})
    s.freeze = {"r": 4, "c": 1, "table": True}
    s.charts.push({"id": uid(), "type": "column", "src": {"r0": 4, "r1": 9, "c0": 0, "c1": 6}, "x": 40, "y": 360, "w": 560, "h": 300, "title": "Monthly sales by region"})
    return s
def tplGrades():
    s = newSheet("Grades", 60, 14)
    put(s, "A1", "Gradebook", TITLE)
    put(s, "A2", "Averages, letter grades and class stats fill themselves in!", {"color": "#7f7f7f", "i": True})
    putRow(s, "A4", ["Student", "Quiz 1", "Quiz 2", "Midterm", "Project", "Final", "Average", "Grade", "Submitted"])
    names = ["Avery", "Blake", "Casey", "Devon", "Emerson", "Finley", "Harper", "Jordan", "Kai", "Logan"]
    scores = [[92, 88, 95, 90, 94], [78, 82, 74, 88, 80], [65, 70, 58, 72, 68], [88, 91, 85, 93, 90], [55, 62, 60, 70, 58], [97, 99, 94, 98, 96], [82, 79, 88, 84, 86], [71, 68, 75, 80, 73], [90, 85, 89, 87, 92], [60, 74, 66, 65, 71]]
    @arrow
    def _cbds1m_112(n, i):
        r = 5 + i
        putRow(s, idOf(r, 0), [n].concat(scores[i], [f"=ROUND(AVERAGE(B{r}:F{r}),1)", f"=IFS(G{r}>=90,\"A\",G{r}>=80,\"B\",G{r}>=70,\"C\",G{r}>=60,\"D\",TRUE,\"F\")", "FALSE" if ((i % 4) == 3) else "TRUE"]))
        s.styles[idOf(r, 8)] = {"check": True}
    names.forEach(_cbds1m_112)
    tableLook(s, {"r0": 4, "r1": 14, "c0": 0, "c1": 8}, "#7030a0")
    styleRange(s, {"r0": 4, "r1": 14, "c0": 7, "c1": 8}, {"align": "center"})
    styleRange(s, {"r0": 5, "r1": 14, "c0": 7, "c1": 7}, {"b": True})
    putRow(s, "A16", ["Class average", "=AVERAGE(B5:B14)", "=AVERAGE(C5:C14)", "=AVERAGE(D5:D14)", "=AVERAGE(E5:E14)", "=AVERAGE(F5:F14)", "=AVERAGE(G5:G14)"], {"b": True, "fmt": "number", "dec": 1})
    put(s, "A16", "Class average", {"b": True})
    put(s, "A17", "Highest", {"b": True})
    put(s, "G17", "=MAX(G5:G14)")
    put(s, "A18", "Lowest", {"b": True})
    put(s, "G18", "=MIN(G5:G14)")
    put(s, "A19", "A's", {"b": True})
    put(s, "G19", "=COUNTIF(H5:H14,\"A\")")
    put(s, "A20", "Submitted", {"b": True})
    put(s, "G20", "=COUNTIF(I5:I14,TRUE)&\" of \"&ROWS(I5:I14)")
    s.colW = {0: 110, 6: 90}
    s.rowH = {1: 34}
    s.cf.push({"id": uid(), "r0": 5, "r1": 14, "c0": 1, "c1": 5, "type": "cell", "op": "lt", "a": "70", "preset": "red"})
    s.cf.push({"id": uid(), "r0": 5, "r1": 14, "c0": 6, "c1": 6, "type": "icons", "set": "Traffic Lights"})
    s.cf.push({"id": uid(), "r0": 5, "r1": 14, "c0": 6, "c1": 6, "type": "bar", "color": CF_BARS.Purple})
    s.filter = {"r0": 4, "c0": 0, "r1": 14, "c1": 8, "cols": {}}
    # Chart data lives in K:L so the chart gets names and averages side by side!
    putRow(s, "K4", ["Student", "Average"], {"b": True, "color": "#7f7f7f"})
    names.forEach(lambda n, i: putRow(s, idOf(5 + i, 10), [f"=A{5 + i}", f"=G{5 + i}"], {"color": "#7f7f7f"}))
    s.charts.push({"id": uid(), "type": "bar", "src": {"r0": 4, "r1": 14, "c0": 10, "c1": 11}, "x": 60, "y": 560, "w": 520, "h": 320, "title": "Average by student"})
    return s
def tplTasks():
    s = newSheet("Tasks", 60, 12)
    put(s, "A1", "To-Do List", TITLE)
    put(s, "A2", "Tick the boxes as you go! Due dates count down from today!", {"color": "#7f7f7f", "i": True})
    putRow(s, "A4", ["Done", "Task", "Priority", "Due", "Days Left", "Status"])
    tasks = [["TRUE", "Plan the week", "#G#Low#", 0], ["FALSE", "Finish the report", "#R#High#", 1], ["FALSE", "Call the bank", "#Y#Medium#", 3], ["FALSE", "Book flights", "#R#High#", -1], ["TRUE", "Water the plants", "#G#Low#", 2], ["FALSE", "Update the budget", "#Y#Medium#", 6], ["FALSE", "Gym session", "#G#Low#", 1]]
    @arrow
    def _cbds1m_113(t, i):
        r = 5 + i
        putRow(s, idOf(r, 0), [t[0], t[1], t[2], ("=TODAY()" + String("+" if (t[3] >= 0) else "-") + String(Math.abs(t[3]))), f"=D{r}-TODAY()", f"=IF(A{r},\"Done\",IF(E{r}<0,\"Overdue\",IF(E{r}<=2,\"Due soon\",\"On track\")))"])
        s.styles[idOf(r, 0)] = {"check": True}
        s.styles[idOf(r, 3)] = {"fmt": "date"}
    tasks.forEach(_cbds1m_113)
    tableLook(s, {"r0": 4, "r1": 11, "c0": 0, "c1": 5}, "#00897b")
    styleRange(s, {"r0": 4, "r1": 11, "c0": 0, "c1": 0}, {"align": "center"})
    styleRange(s, {"r0": 4, "r1": 11, "c0": 2, "c1": 2}, {"align": "center"})
    put(s, "H4", "Done", {"b": True})
    put(s, "I4", "=COUNTIF(A5:A11,TRUE)&\" / \"&COUNTA(B5:B11)", {"b": True})
    put(s, "H5", "Progress", {"b": True})
    put(s, "I5", "=COUNTIF(A5:A11,TRUE)/COUNTA(B5:B11)", {"fmt": "percent", "b": True})
    s.colW = {0: 56, 1: 170, 2: 96, 3: 96, 7: 80, 8: 90}
    s.rowH = {1: 34, 5: 28, 6: 28, 7: 28, 8: 28, 9: 28, 10: 28, 11: 28}
    s.cf.push({"id": uid(), "r0": 5, "r1": 11, "c0": 5, "c1": 5, "type": "cell", "op": "contains", "a": "Overdue", "preset": "red"})
    s.cf.push({"id": uid(), "r0": 5, "r1": 11, "c0": 5, "c1": 5, "type": "cell", "op": "contains", "a": "Due soon", "preset": "yellow"})
    s.cf.push({"id": uid(), "r0": 5, "r1": 11, "c0": 5, "c1": 5, "type": "cell", "op": "contains", "a": "Done", "preset": "green"})
    s.cf.push({"id": uid(), "r0": 5, "r1": 5, "c0": 8, "c1": 8, "type": "bar", "color": CF_BARS.Green})
    s.filter = {"r0": 4, "c0": 0, "r1": 11, "c1": 5, "cols": {}}
    return s
THUMB_COL = "<svg viewBox=\"0 0 60 36\"><rect x=\"6\" y=\"18\" width=\"8\" height=\"14\" fill=\"#fff\" opacity=\".9\"/><rect x=\"18\" y=\"10\" width=\"8\" height=\"22\" fill=\"#fff\" opacity=\".9\"/><rect x=\"30\" y=\"14\" width=\"8\" height=\"18\" fill=\"#fff\" opacity=\".9\"/><rect x=\"42\" y=\"6\" width=\"8\" height=\"26\" fill=\"#fff\" opacity=\".9\"/></svg>"
TEMPLATES = [{"name": "Monthly Budget", "desc": "Income, spending, data bars and a doughnut chart!", "color": "#2e75b6", "thumb": "<svg viewBox=\"0 0 60 36\"><circle cx=\"30\" cy=\"18\" r=\"12\" fill=\"none\" stroke=\"#fff\" stroke-width=\"7\" stroke-dasharray=\"40 36\"/><circle cx=\"30\" cy=\"18\" r=\"12\" fill=\"none\" stroke=\"#fff\" stroke-opacity=\".55\" stroke-width=\"7\" stroke-dasharray=\"36 40\" stroke-dashoffset=\"-40\"/></svg>", "build": lambda: [tplBudget()]}, {"name": "Sales Tracker", "desc": "Color scales, sparklines and a column chart!", "color": "#c55a11", "thumb": THUMB_COL, "build": lambda: [tplSales()]}, {"name": "Gradebook", "desc": "Averages, letter grades, icons and checkboxes!", "color": "#7030a0", "thumb": "<svg viewBox=\"0 0 60 36\"><text x=\"30\" y=\"27\" font-size=\"22\" font-weight=\"800\" text-anchor=\"middle\" fill=\"#fff\">A+</text></svg>", "build": lambda: [tplGrades()]}, {"name": "To-Do List", "desc": "Checkboxes, due dates and Keydown chips!", "color": "#00897b", "thumb": "<svg viewBox=\"0 0 60 36\" fill=\"none\" stroke=\"#fff\" stroke-width=\"3\" stroke-linecap=\"round\"><path d=\"M10 12l3 3 6-6M26 12h24M10 25l3 3 6-6M26 25h18\"/></svg>", "build": lambda: [tplTasks()]}]
async def loadTemplate(i, asShowcase):
    global book
    t = TEMPLATES[i]
    sheets = TEMPLATES.flatMap(lambda x: x.build()) if asShowcase else t.build()
    hasData = book.sheets.some(lambda s: Object.keys(s.data).length)
    if hasData:
        const r = await openDialog({"title": "Sample Workbook" if asShowcase else t.name, "body": ("<p class=\"dlg-text\">Where should " + String("the samples" if asShowcase else "this template") + " go?</p>"), "buttons": [{"label": "Add as New Sheets", "value": "add", "primary": True}, {"label": "Replace Workbook", "value": "replace"}, {"label": "Cancel", "value": None}]})
        if not r.value:
            return
        if r.value == "add":
            @arrow
            def _cbds1m_114(s):
                s.name = uniqueSheetName(s.name)
            sheets.forEach(_cbds1m_114)
            pushUndo()
            const at = book.sheets.length
            book.sheets.push(*sheets)
            recalc()
            animateTemplate(sheets)
            switchSheet(at)
            drawSheetTabs()
            persistSheets()
            return
    pushUndo()
    book = {"name": "Imbuer Samples" if asShowcase else t.name, "sheets": sheets, "active": 0}
    resetTransient()
    recalc()
    animateTemplate(sheets)
    initGrid()
    drawSheetTabs()
    syncBookName()
    persistSheets()
    cascadeIn({"r0": 1, "r1": 20, "c0": 0, "c1": 9})
def animateTemplate(sheets):
    sheets.forEach(lambda s: s.charts.forEach(lambda ch: animateChartIds.add(ch.id)))
# ==========================================
# COMMANDS & MENUS
# ==========================================
# OpenDB pictures live on the sheet as chart-style objects (drag, resize, delete)!
def insertPicture(r):
    s = sh()
    z = zf()
    sc = scroller()
    w = 360
    h = Math.round(w * ((r.height or 3) / (r.width or 4))) + 44
    ch = {"id": uid(), "type": "image", "img": r.loaded, "x": Math.round((sc.scrollLeft / z) + 60), "y": Math.round((sc.scrollTop / z) + 50), "w": w, "h": h, "title": r.credit if r.withCredit else (r.title or "")}
    animateChartIds.add(ch.id)
    @arrow
    def _cbds1m_115():
        s.charts.push(ch)
    change(_cbds1m_115)
    selectedChart = ch
    renderCharts()
    toast("Picture added, with its source as the title! Edit the title any time!" if r.withCredit else "Picture added!")
def openOnlinePictures():
    if not window.RadiiImages:
        return
    RadiiImages.open({"title": "OpenDB Images", "accent": "#6bc702", "accent2": "#a3e635", "glow": "rgba(107,199,2,.3)", "onPick": insertPicture})
@arrow
def _cbds1m_116():
    s = sh()
    if not s.filter:
        return
    @arrow
    def _cbds1m_117():
        s.filter.cols = {}
    change(_cbds1m_117, {"rebuild": True})
    toast("Every row is showing again!")
@arrow
def _cbds1m_118():
    initGrid()
    toast("Filter reapplied!")
registerCommands({"onlinePicture": {"label": "OpenDB Images", "icon": "search", "run": lambda: openOnlinePictures()}, "chartColumn": {"label": "Insert Column Chart", "icon": "chartColumn", "run": lambda: insertChart("column")}, "chartBar": {"label": "Insert Bar Chart", "icon": "chartBar", "run": lambda: insertChart("bar")}, "chartLine": {"label": "Insert Line Chart", "icon": "chartLine", "run": lambda: insertChart("line")}, "chartArea": {"label": "Insert Area Chart", "icon": "chartArea", "run": lambda: insertChart("area")}, "chartPie": {"label": "Insert Pie Chart", "icon": "chartPie", "run": lambda: insertChart("pie")}, "chartDoughnut": {"label": "Insert Doughnut Chart", "icon": "chartDoughnut", "run": lambda: insertChart("doughnut")}, "chartScatter": {"label": "Insert Scatter Chart", "icon": "chartScatter", "run": lambda: insertChart("scatter")}, "sparkLine": {"label": "Line Sparkline", "icon": "sparkLine", "run": lambda: insertSparkline("line")}, "sparkColumn": {"label": "Column Sparkline", "icon": "sparkColumn", "run": lambda: insertSparkline("column")}, "sparkWinLoss": {"label": "Win/Loss Sparkline", "icon": "sparkWin", "run": lambda: insertSparkline("winloss")}, "sortAsc": {"label": "Sort A to Z", "icon": "sortAsc", "run": lambda: quickSort(False)}, "sortDesc": {"label": "Sort Z to A", "icon": "sortDesc", "run": lambda: quickSort(True)}, "customSort": {"label": "Custom Sort", "icon": "sortFilter", "run": customSortDialog}, "filter": {"label": "Filter", "icon": "funnel", "run": toggleFilter}, "clearFilter": {"label": "Clear Filters", "icon": "funnelX", "run": _cbds1m_116}, "reapplyFilter": {"label": "Reapply Filter", "icon": "refresh", "run": _cbds1m_118}, "filterByValue": {"label": "Filter by Selected Value", "icon": "funnel", "run": filterByValue}, "textToColumns": {"label": "Text to Columns", "icon": "split", "run": textToColumns}, "removeDupes": {"label": "Remove Duplicates", "icon": "dedupe", "run": removeDuplicates}, "trimSpaces": {"label": "Trim Spaces", "icon": "eraser", "run": trimSpaces}, "fillSeries": {"label": "Fill Series", "icon": "fillDown", "run": fillSeriesDialog}, "randomFill": {"label": "Random Numbers", "icon": "dice", "run": randomFill}, "importCsv": {"label": "Import CSV", "icon": "import", "run": lambda: document.getElementById("file-loader-gate").click()}, "exportCsv": {"label": "Export CSV", "icon": "export", "run": lambda: exportDelimited(",")}, "tour": {"label": "Sample Workbook", "icon": "sparkle", "run": lambda: loadTemplate(0, True)}, "manageRules": {"label": "Manage Conditional Formatting Rules", "icon": "condFormat", "run": cfManage}, "freezePanes": {"label": "Freeze Panes", "icon": "freeze", "run": lambda: setFreeze(sel.act.r - 1, sel.act.c)}, "freezeTable": {"label": "Freeze Table Header", "icon": "freeze", "run": lambda: setFreeze(sel.act.r - 1, sel.act.c, True)}, "freezeTop": {"label": "Freeze Top Row", "icon": "freeze", "run": lambda: setFreeze(1, 0)}, "freezeFirst": {"label": "Freeze First Column", "icon": "freeze", "run": lambda: setFreeze(0, 1)}, "unfreeze": {"label": "Unfreeze Panes", "icon": "freeze", "run": lambda: setFreeze(0, 0)}, "newBlank": {"label": "New Workbook", "icon": "newDoc", "run": lambda: openBackstage("new")}, "openFile": {"label": "Open", "icon": "folder", "run": lambda: openBackstage("open")}, "saveCopy": {"label": "Save a Copy", "icon": "save", "run": exportSheetsFile}})
@arrow
def _cbds1m_119(el):
    @arrow
    def _cbds1m_120(d):
        d.addEventListener("mousedown", lambda e: e.preventDefault())
        @arrow
        def _cbds1m_121(e):
            b = e.target.closest(".gal-item")
            if not b:
                return
            closeMenus(0)
            applyCellStyle(CELL_STYLES[+b.dataset.g].items[+b.dataset.i][1])
        d.addEventListener("click", _cbds1m_121)
    openMenu(el, [{"html": galleryHtml(CELL_STYLES), "wire": _cbds1m_120}], {"cls": "gal-menu"})
@arrow
def _cbds1m_122(el):
    html = ("<div class=\"gal\"><div class=\"gal-head\">Medium</div><div class=\"gal-grid tbl\">" + String(TABLE_STYLES.map(lambda t, i: f"<button class=\"tbl-item\" data-t=\"{i}\" title=\"{t[0]}\">{tableThumb(t[1], False)}</button>").join("")) + "</div>\n            <div class=\"gal-head\">Light</div><div class=\"gal-grid tbl\">" + String(TABLE_STYLES.map(lambda t, i: f"<button class=\"tbl-item\" data-t=\"{i}\" data-light=\"1\" title=\"{t[0]} Light\">{tableThumb(t[1], True)}</button>").join("")) + "</div></div>")
    @arrow
    def _cbds1m_123(d):
        d.addEventListener("mousedown", lambda e: e.preventDefault())
        @arrow
        def _cbds1m_124(e):
            b = e.target.closest(".tbl-item")
            if not b:
                return
            closeMenus(0)
            applyTableStyle(TABLE_STYLES[+b.dataset.t][1], not (not b.dataset.light))
        d.addEventListener("click", _cbds1m_124)
    openMenu(el, [{"html": html, "wire": _cbds1m_123}], {"cls": "gal-menu"})
@arrow
def _cbds1m_125():
    f = sh().freeze
    return [{"label": "Freeze Panes", "icon": "freeze", "title": "Keep rows above and columns left of the active cell visible!", "run": lambda: runCmd("freezePanes")}, {"label": "Freeze Table Header", "icon": "freeze", "title": "Keeps the rows above the active cell visible while its table is on screen, and lets them scroll away when the table ends!", "checked": not (not f.table), "run": lambda: runCmd("freezeTable")}, {"label": "Freeze Top Row", "icon": "freeze", "checked": ((f.r == 1) and (not f.c)) and (not f.table), "run": lambda: runCmd("freezeTop")}, {"label": "Freeze First Column", "icon": "freeze", "checked": (f.c == 1) and (not f.r), "run": lambda: runCmd("freezeFirst")}, {"sep": True}, {"label": "Unfreeze Panes", "icon": "freeze", "disabled": (not f.r) and (not f.c), "run": lambda: runCmd("unfreeze")}]
registerMenus({"condFormat": lambda: [{"label": "Highlight Cells Rules", "icon": "condFormat", "sub": lambda: [{"label": "Greater Than…", "run": lambda: cfRuleDialog("gt")}, {"label": "Less Than…", "run": lambda: cfRuleDialog("lt")}, {"label": "Between…", "run": lambda: cfRuleDialog("between")}, {"label": "Equal To…", "run": lambda: cfRuleDialog("eq")}, {"label": "Text that Contains…", "run": lambda: cfRuleDialog("contains")}, {"label": "Duplicate Values…", "run": lambda: cfRuleDialog("dup")}]}, {"label": "Top/Bottom Rules", "icon": "sortDesc", "sub": lambda: [{"label": "Top 10 Items…", "run": lambda: cfRuleDialog("top")}, {"label": "Bottom 10 Items…", "run": lambda: cfRuleDialog("bottom")}, {"label": "Above Average", "run": lambda: addCfRule({"type": "above", "preset": "green"})}, {"label": "Below Average", "run": lambda: addCfRule({"type": "below", "preset": "red"})}]}, {"sep": True}, {"label": "Data Bars", "icon": "chartBar", "sub": lambda: Object.keys(CF_BARS).map(lambda k: {"html": f"<span class=\"cf-sw wide\" style=\"background:linear-gradient(90deg,{CF_BARS[k]},#fff)\"></span>{k}", "label": k, "run": lambda: addCfRule({"type": "bar", "color": CF_BARS[k]})})}, {"label": "Color Scales", "icon": "cellStyles", "sub": lambda: Object.keys(CF_SCALES).map(lambda k: {"html": ("<span class=\"cf-sw wide\" style=\"background:linear-gradient(90deg," + String(CF_SCALES[k].join(",")) + ")\"></span>" + String(k)), "label": k, "run": lambda: addCfRule({"type": "scale", "colors": CF_SCALES[k]})})}, {"label": "Icon Sets", "icon": "sparkle", "sub": lambda: Object.keys(CF_ICONS).map(lambda k: {"html": ("<span class=\"cf-icons\">" + String(CF_ICONS[k].map(lambda i: f"<b style=\"color:{i.color}\">{i.ch}</b>").join("")) + "</span>" + String(k)), "label": k, "run": lambda: addCfRule({"type": "icons", "set": k})})}, {"sep": True}, {"label": "Clear Rules", "icon": "eraser", "sub": lambda: [{"label": "Clear Rules from Selected Cells", "run": lambda: cfClear(False)}, {"label": "Clear Rules from Entire Sheet", "run": lambda: cfClear(True)}]}, {"label": "Manage Rules…", "icon": "format", "run": cfManage}], "cellStyles": _cbds1m_119, "tableStyles": _cbds1m_122, "freeze": _cbds1m_125})
def wireFeatures():
    wireCharts()
    wireNotes()
